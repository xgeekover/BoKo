#!/usr/bin/env python3
"""C0b 가져오기 전 텍스트 검사 (TEST_PLAN §4.1 C0b, ARCHITECTURE §2.4 CI 순서, MODULE_SYSTEM §3.6.2 ②·③·§9.5, AR3-010).

엔진을 띄우기 전에 modules/** 를 텍스트로만 본다 — `--import`·에디터가 여는 순간 도는 코드보다 검사가 먼저여야 한다.
  ① `.import` 의 `import_script/path`(비어 있지 않음)·`nodes/root_script`(지정됨)       → PRE_IMPORT_SCRIPT
  ② `.gd` 위치: modules/<id>/scripts/ 밖 · manifest `scripts` 에 선언 안 됨             → GD_OUTSIDE_SCRIPTS · GD_UNDECLARED
     `.gd` 안 `@tool` · `static`(키워드)                                               → GD_TOOL · GD_STATIC
     네이티브 코드(.cs·.gdextension·.dll·.so·.dylib …)                                → NATIVE_CODE
  ③ 씬·리소스 텍스트(.tscn·.tres) — MODULE_SYSTEM §3.6.2 ②-1~②-6 / §3.6.2a:
     스크립트(`[sub_resource type="GDScript"`·`[ext_resource type="Script"`·`script = `) → SCENE_HAS_SCRIPT
     허용 목록 밖 노드·리소스 타입                                                       → SCENE_FORBIDDEN_TYPE
     `tracks/<n>/type = "method"`                                                    → SCENE_METHOD_TRACK
     식 속성(advance_expression 등) 값이 비어 있지 않음                                  → SCENE_EXPRESSION
     `[connection` 절 · 노드 머리 `groups=`                                           → SCENE_CONNECTION · SCENE_GROUPS
     `NodePath("/…")` 절대 경로                                                       → SCENE_PATH_ESCAPE
규칙 데이터: core/data/modules/module_script_rules.json 의 `scene_rules`(MODULE_SYSTEM §3.6.2a — 부팅·FULL·이 검사가 같은 파일).
  그 파일이 아직 없으면(P4 데이터) §3.6.2a 표의 값을 내장 기본값으로 쓰고 첫 줄에 그 사실을 적는다(PHASE1_NOTES N-13).
출력: 위반마다 `PRE_IMPORT_VIOLATION <path>:<line> <code> <detail>`, 마지막 줄 `PRE_IMPORT_CHECK RESULT: PASS|FAIL violations=<n> files=<m>`.
종료 코드 0(PASS)·1(FAIL)·2(사용법). 실행: python3 -I tools/ci/pre_import_check.py [--root <저장소 루트>]
"""
import json
import os
import re
import sys

NATIVE_EXTS = {".cs", ".gdextension", ".dll", ".so", ".dylib", ".a", ".lib", ".framework", ".xcframework"}

# MODULE_SYSTEM §3.6.2a 표 그대로(데이터 파일이 없을 때의 내장 기본값)
DEFAULT_SCENE_RULES = {
    "allowed_node_types": ["Node3D", "MeshInstance3D", "MultiMeshInstance3D", "Marker3D", "StaticBody3D", "CollisionShape3D",
                           "Path3D", "PathFollow3D", "Sprite3D", "Decal", "GPUParticles3D", "CPUParticles3D", "OmniLight3D",
                           "SpotLight3D", "AudioStreamPlayer3D", "AnimationPlayer", "Skeleton3D", "BoneAttachment3D"],
    "allowed_resource_types": ["ArrayMesh", "BoxMesh", "SphereMesh", "CylinderMesh", "PlaneMesh", "PrismMesh", "CapsuleMesh",
                               "TorusMesh", "StandardMaterial3D", "ORMMaterial3D", "Texture2D", "CompressedTexture2D",
                               "ImageTexture", "Curve3D", "Curve", "Gradient", "GradientTexture1D", "BoxShape3D", "SphereShape3D",
                               "CapsuleShape3D", "CylinderShape3D", "ConvexPolygonShape3D", "ConcavePolygonShape3D",
                               "ParticleProcessMaterial", "MultiMesh", "Animation", "AnimationLibrary", "Skin",
                               "AudioStreamOggVorbis", "AudioStreamWAV", "AudioStreamMP3", "PackedScene"],
    "forbidden_properties": ["advance_expression", "advance_expression_base_node", "expression"],
}

TAG_RE = re.compile(r"^\[(node|sub_resource|ext_resource)\b([^\]]*)\]?", re.M)
TYPE_RE = re.compile(r'\btype\s*=\s*"([^"]*)"')
INSTANCE_RE = re.compile(r"\binstance\s*=")
METHOD_TRACK_RE = re.compile(r'^\s*tracks/\d+/type\s*=\s*"method"', re.M)
SCRIPT_PROP_RE = re.compile(r"^\s*script\s*=", re.M)
NODEPATH_ABS_RE = re.compile(r'NodePath\(\s*"/')
GD_KEYWORD_RE = re.compile(r"(?<![\w.])(@tool|static)\b")


def load_rules(root):
    path = os.path.join(root, "core", "data", "modules", "module_script_rules.json")
    if os.path.isfile(path):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        rules = data.get("scene_rules")
        if isinstance(rules, dict):
            merged = dict(DEFAULT_SCENE_RULES)
            merged.update(rules)
            return merged, "core/data/modules/module_script_rules.json"
    return DEFAULT_SCENE_RULES, "builtin defaults (MODULE_SYSTEM §3.6.2a — data file not present yet)"


def strip_gd_comments_and_strings(text):
    out_lines = []
    for line in text.split("\n"):
        buf = []
        i = 0
        quote = None
        while i < len(line):
            c = line[i]
            if quote:
                if c == "\\":
                    i += 2
                    continue
                if c == quote:
                    quote = None
                i += 1
                continue
            if c in "\"'":
                quote = c
                buf.append('""')
                i += 1
                continue
            if c == "#":
                break
            buf.append(c)
            i += 1
        out_lines.append("".join(buf))
    return out_lines


def declared_scripts(root, mod_dir):
    man = os.path.join(root, "modules", mod_dir, "manifest.json")
    out = set()
    try:
        with open(man, encoding="utf-8") as f:
            data = json.load(f)
        for s in data.get("scripts", []) or []:
            if isinstance(s, dict) and isinstance(s.get("path"), str):
                out.add(os.path.normpath(os.path.join("modules", mod_dir, s["path"])).replace(os.sep, "/"))
    except (OSError, ValueError):
        pass
    return out


def line_of(text, index):
    return text.count("\n", 0, index) + 1


def check_scene(rel, text, rules, add):
    allowed_nodes = set(rules.get("allowed_node_types", []))
    allowed_res = set(rules.get("allowed_resource_types", []))
    for m in TAG_RE.finditer(text):
        kind, attrs = m.group(1), m.group(2)
        ln = line_of(text, m.start())
        tm = TYPE_RE.search(attrs)
        t = tm.group(1) if tm else ""
        if kind == "sub_resource" and t == "GDScript":
            add(rel, ln, "SCENE_HAS_SCRIPT", "sub_resource GDScript")
            continue
        if kind == "ext_resource" and t == "Script":
            add(rel, ln, "SCENE_HAS_SCRIPT", "ext_resource Script")
            continue
        if kind == "node":
            if re.search(r"\bgroups\s*=", attrs):
                add(rel, ln, "SCENE_GROUPS", "node groups")
            if INSTANCE_RE.search(attrs) and not tm:
                continue   # 인스턴스 노드는 대상 ext_resource가 같은 규칙을 받는다(§3.6.2 ②-2)
            if t and t not in allowed_nodes:
                add(rel, ln, "SCENE_FORBIDDEN_TYPE", "node " + t)
        elif kind == "sub_resource":
            if t == "PackedScene":
                add(rel, ln, "SCENE_FORBIDDEN_TYPE", "embedded PackedScene")
            elif t and t not in allowed_res:
                add(rel, ln, "SCENE_FORBIDDEN_TYPE", "sub_resource " + t)
        elif kind == "ext_resource":
            if t and t not in allowed_res:
                add(rel, ln, "SCENE_FORBIDDEN_TYPE", "ext_resource " + t)
    for m in SCRIPT_PROP_RE.finditer(text):
        add(rel, line_of(text, m.start()), "SCENE_HAS_SCRIPT", "script property")
    for m in METHOD_TRACK_RE.finditer(text):
        add(rel, line_of(text, m.start()), "SCENE_METHOD_TRACK", "method track")
    for prop in rules.get("forbidden_properties", []):
        for m in re.finditer(r"^\s*(?:[\w/]+/)?" + re.escape(prop) + r'\s*=\s*(.*)$', text, re.M):
            value = m.group(1).strip()
            if value not in ('""', "", "NodePath(\"\")"):
                add(rel, line_of(text, m.start()), "SCENE_EXPRESSION", prop)
    for m in re.finditer(r"^\[connection\b", text, re.M):
        add(rel, line_of(text, m.start()), "SCENE_CONNECTION", "[connection]")
    for m in NODEPATH_ABS_RE.finditer(text):
        add(rel, line_of(text, m.start()), "SCENE_PATH_ESCAPE", "absolute NodePath")


def main(argv):
    root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    i = 1
    while i < len(argv):
        if argv[i] == "--root" and i + 1 < len(argv):
            root = os.path.abspath(argv[i + 1])
            i += 2
        else:
            print("usage: pre_import_check.py [--root <dir>]", file=sys.stderr)
            return 2
    rules, source = load_rules(root)
    print("pre_import_check: root=modules/ rules=" + source)
    violations = []

    def add(rel, ln, code, detail):
        violations.append((rel, ln, code, detail))

    files = 0
    modules_dir = os.path.join(root, "modules")
    if os.path.isdir(modules_dir):
        for dirpath, dirnames, filenames in os.walk(modules_dir):
            dirnames[:] = sorted(d for d in dirnames if not d.startswith("."))
            for name in sorted(filenames):
                if name.startswith("."):
                    continue
                full = os.path.join(dirpath, name)
                rel = os.path.relpath(full, root).replace(os.sep, "/")
                ext = os.path.splitext(name)[1].lower()
                parts = rel.split("/")
                mod_dir = parts[1] if len(parts) > 2 else ""
                files += 1
                if ext in NATIVE_EXTS:
                    add(rel, 1, "NATIVE_CODE", ext)
                    continue
                try:
                    with open(full, encoding="utf-8", errors="replace") as f:
                        text = f.read()
                except OSError as e:
                    add(rel, 1, "UNREADABLE", str(e))
                    continue
                if ext == ".import":
                    for m in re.finditer(r'^\s*import_script/path\s*=\s*"([^"]*)"', text, re.M):
                        if m.group(1).strip():
                            add(rel, line_of(text, m.start()), "PRE_IMPORT_SCRIPT", "import_script/path")
                    for m in re.finditer(r"^\s*nodes/root_script\s*=\s*(.*)$", text, re.M):
                        if m.group(1).strip() not in ("null", "", '""'):
                            add(rel, line_of(text, m.start()), "PRE_IMPORT_SCRIPT", "nodes/root_script")
                elif ext == ".gd":
                    if len(parts) < 4 or parts[2] != "scripts":
                        add(rel, 1, "GD_OUTSIDE_SCRIPTS", "modules/<id>/scripts/ only")
                    elif rel not in declared_scripts(root, mod_dir):
                        add(rel, 1, "GD_UNDECLARED", "not in manifest scripts")
                    for ln, code in enumerate(strip_gd_comments_and_strings(text), start=1):
                        for m in GD_KEYWORD_RE.finditer(code):
                            add(rel, ln, "GD_TOOL" if m.group(1) == "@tool" else "GD_STATIC", m.group(1))
                elif ext in (".tscn", ".tres"):
                    check_scene(rel, text, rules, add)
    violations.sort()
    for rel, ln, code, detail in violations:
        print("PRE_IMPORT_VIOLATION %s:%d %s %s" % (rel, ln, code, detail))
    res = "PASS" if not violations else "FAIL"
    print("PRE_IMPORT_CHECK RESULT: %s violations=%d files=%d" % (res, len(violations), files))
    return 0 if not violations else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
