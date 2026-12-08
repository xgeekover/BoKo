#!/usr/bin/env python3
"""C0b 가져오기 전 텍스트 검사 (TEST_PLAN §4.1 C0b, ARCHITECTURE §2.4 CI 순서, MODULE_SYSTEM §3.6.2 ②·③·§9.5, AR3-010).

엔진을 띄우기 전에 modules/** 를 텍스트로만 본다 — `--import`(C1)·스크립트 전수 로드(C2 check_scripts)가 여는 순간 도는 코드보다
검사가 먼저여야 한다. 그래서 `.gd`는 **로드 때 코드가 돌 수 있는 꼴**(정적 초기화 `static` · `@tool`)을 토큰으로 찾고, 토큰화가
Godot와 어긋날 수 있는 꼴은 모두 위반으로 거부한다(fail-closed — P4-K: 여러 줄 삼중 따옴표 문자열·문자열 안 줄 이음 `\\`+줄바꿈
뒤의 `static var`가 이전 줄 단위 검사기를 지나 C2에서 실행되던 우회 E-K2).
  ① `.import` 의 `import_script/path`(비어 있지 않음)·`nodes/root_script`(지정됨)·스크립트 경로 참조       → IMPORT_SCRIPT
  ② `.gd` 위치: modules/<id>/scripts/ 밖 · manifest `scripts` 에 선언 안 됨                             → GD_OUTSIDE_SCRIPTS · GD_UNDECLARED
     `.gd` 토큰 `@tool` · `static`                                                                → GD_TOOL · GD_STATIC
     토큰화할 수 없는 꼴(삼중 따옴표·raw/접두 문자열·모르는 이스케이프·문자열 안 줄바꿈·외톨이 CR·제어 문자·ASCII 밖 이름) → GD_LEXICAL
     네이티브 코드(.cs·.gdextension·.dll·.so·.dylib …)                                             → NATIVE_CODE
  ③ 씬·리소스 텍스트(.tscn·.tres) — MODULE_SYSTEM §3.6.2 ②-1~②-6 / §3.6.2a. 코드 이름 = SceneTextScanner 코드에서 `SECURITY_` 를 뗀 것
     (같은 규칙·같은 판정 — tests/unit/tools/test_pre_import_check.gd 가 같은 견본으로 코드 집합을 대조한다, MT-189):
     SCENE_HAS_SCRIPT · SCENE_FORBIDDEN_TYPE · SCENE_METHOD_TRACK · SCENE_EXPRESSION · SCENE_CONNECTION · SCENE_FORBIDDEN_PROPERTY ·
     SCENE_PATH_ESCAPE. 값 안 `Resource("…")`(로드할 때 그 경로를 바로 로드 — E-K1)·`Object(…)`·모르는 생성자도 거부.
  ④ 바이너리 `.scn`·`.res`(U-MS-20 — builtin = 경고, 텍스트 검사 불가): 경고 줄 `PRE_IMPORT_WARNING`. 압축 안 된 바이트에 스크립트
     흔적(`GDScript`·`CSharpScript`·`.gd`/`.gdc`/`.cs` 경로)이 있으면 위반 BINARY_SCRIPT.
  ⑤ (P4-FS — RA-01·RA-09, Queen D-086) 이 검사가 읽는 글과 엔진이 로드하는 글이 달라질 수 있는 파일 — 원본 트리에서는 언제나 위반:
     `*.remap`(대소문자 무관 — 엔진은 `load(p)` 때 `p.remap`의 path로 **다른 파일**을 로드한다) → REMAP_FILE ·
     숨김 이름(`.`으로 시작하는 파일·폴더 — 엔진 표지 `.gdignore` 포함, 예전엔 조용히 건너뜀) → HIDDEN_FILE ·
     심볼릭 링크(파일·폴더 — 이 검사의 os.walk는 링크 폴더를 따라가지 않는데 엔진·C2는 따라간다) → SYMLINK.
     예외는 `modules/.gitkeep`(모듈 루트 자리 표시 — 모듈 안이 아님)와, Queen D-088(Q-FS1)의 **정확히 `.DS_Store`인 파일**(macOS Finder
     폴더 메타데이터 — 엔진에 그 이름을 불러올 로더가 없다. 조용히 건너뜀, 문제·경고 0. 대소문자 변형·`._*`·그 이름의 폴더는 그대로 위반).
     상수 IGNORED_OS_FILE = core/domain/module/schema/module_remap_rules.gd IGNORED_OS_FILE(같은 값 — 대조 시험).
규칙 데이터: core/data/modules/module_script_rules.json 의 `scene_rules`(MODULE_SYSTEM §3.6.2a — 부팅·FULL·이 검사가 같은 파일).
  파일이 없거나 `scene_rules`가 없으면 아래 DEFAULT_SCENE_RULES(같은 값 — 두 값이 같은지는 MT-189 시험이 본다, D-075 N-S11).
출력: 위반마다 `PRE_IMPORT_VIOLATION <path>:<line> <code> <detail>`, 경고마다 `PRE_IMPORT_WARNING <path>:<line> <code> <detail>`,
  마지막 줄 `PRE_IMPORT_CHECK RESULT: PASS|FAIL violations=<n> files=<m> warnings=<w>`.
종료 코드 0(PASS)·1(FAIL)·2(사용법). 실행: python3 -I tools/ci/pre_import_check.py [--root <저장소 루트>] [--print-default-rules]
"""
import json
import os
import sys

IGNORED_OS_FILE = ".DS_Store"   # Queen D-088 — ModuleRemapRules.IGNORED_OS_FILE 과 같은 값(시험이 대조)
NATIVE_EXTS = {".cs", ".gdextension", ".dll", ".so", ".dylib", ".a", ".lib", ".framework", ".xcframework"}
BINARY_EXTS = {".scn", ".res"}
SCRIPT_EXTS = (".gd", ".gdc", ".cs")

# MODULE_SYSTEM §3.6.2a 표 = core/data/modules/module_script_rules.json `scene_rules`(같은 값 — MT-189)
DEFAULT_SCENE_RULES = {
    "allowed_node_types": ["Node3D", "MeshInstance3D", "MultiMeshInstance3D", "Marker3D", "StaticBody3D", "CollisionShape3D",
                           "Path3D", "PathFollow3D", "Sprite3D", "Decal", "GPUParticles3D", "CPUParticles3D", "OmniLight3D",
                           "SpotLight3D", "AudioStreamPlayer3D", "AnimationPlayer", "Skeleton3D", "BoneAttachment3D"],
    "allowed_resource_types": ["ArrayMesh", "BoxMesh", "SphereMesh", "CylinderMesh", "PlaneMesh", "PrismMesh", "CapsuleMesh",
                               "TorusMesh", "StandardMaterial3D", "ORMMaterial3D", "Texture2D", "CompressedTexture2D",
                               "ImageTexture", "Curve3D", "Curve", "Gradient", "GradientTexture1D", "BoxShape3D", "SphereShape3D",
                               "CapsuleShape3D", "CylinderShape3D", "ConvexPolygonShape3D", "ConcavePolygonShape3D",
                               "ParticleProcessMaterial", "MultiMesh", "Animation", "AnimationLibrary", "Skin",
                               "AudioStreamOggVorbis", "AudioStreamWAV", "AudioStreamMP3"],
    "external_only_resource_types": ["PackedScene"],
    "allowed_track_types": ["value", "bezier", "position_3d", "rotation_3d", "scale_3d", "blend_shape", "audio", "animation"],
    "allowed_track_properties": ["visible", "position", "rotation", "rotation_degrees", "scale", "transform", "quaternion",
                                 "transparency", "modulate", "light_energy", "light_color", "emitting", "frame",
                                 "albedo_color", "emission_energy_multiplier"],
    "forbidden_properties": ["advance_expression", "advance_expression_base_node", "expression"],
    "allowed_sections": ["gd_scene", "gd_resource", "ext_resource", "sub_resource", "node", "editable", "resource"],
    "allowed_node_header_keys": ["name", "type", "parent", "instance", "index", "unique_id"],
    "animation_player": {"allow_as_scene_root": False, "allow_root_node_override": False},
}

VALUE_CONSTRUCTORS = {"Vector2", "Vector2i", "Rect2", "Rect2i", "Vector3", "Vector3i", "Vector4", "Vector4i", "Transform2D",
                      "Plane", "Quaternion", "AABB", "Basis", "Transform3D", "Projection", "Color", "NodePath", "SubResource",
                      "ExtResource", "PackedByteArray", "PackedInt32Array", "PackedInt64Array", "PackedFloat32Array",
                      "PackedFloat64Array", "PackedStringArray", "PackedVector2Array", "PackedVector3Array", "PackedColorArray",
                      "PackedVector4Array", "Array", "Dictionary"}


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
    return DEFAULT_SCENE_RULES, "builtin defaults (MODULE_SYSTEM §3.6.2a — data file has no scene_rules)"


# ------------------------------------------------------------------------------------------------
# .gd — ScriptSourceScanner 의 어휘 단계와 같은 규칙(로드 안전에 필요한 몫만: static · @tool · 토큰화 실패)
class GdLexError(Exception):
    def __init__(self, line, detail):
        Exception.__init__(self, detail)
        self.line = line
        self.detail = detail


def _ident_start(c):
    return c == "_" or ("a" <= c <= "z") or ("A" <= c <= "Z")


def _ident_char(c):
    return _ident_start(c) or ("0" <= c <= "9")


def gd_tokens(text):
    """(종류, 글자, 줄) 목록. 종류 = name · annot · other. Godot와 어긋날 수 있는 꼴은 GdLexError."""
    out = []
    i, n, line = 0, len(text), 1
    if text.startswith("\ufeff"):
        raise GdLexError(1, "byte order mark")
    while i < n:
        c = text[i]
        if c == "\n":
            line += 1
            i += 1
        elif c in " \t":
            i += 1
        elif c == "\r":
            if i + 1 >= n or text[i + 1] != "\n":
                raise GdLexError(line, "lone carriage return")
            i += 1
        elif c == "\\":
            if text[i + 1:i + 3] == "\r\n":
                i += 3
            elif text[i + 1:i + 2] == "\n":
                i += 2
            else:
                raise GdLexError(line, "backslash must end the line")
            line += 1
        elif c == "#":
            while i < n and text[i] != "\n":
                cc = text[i]
                if cc == "\r" and text[i + 1:i + 2] == "\n":
                    i += 1
                    continue
                if (ord(cc) < 32 and cc != "\t") or cc == "\ufeff":
                    raise GdLexError(line, "control character in comment")
                i += 1
        elif c in "\"'" or (c in "&^" and i + 1 < n and text[i + 1] in "\"'"):
            q_at = i if c in "\"'" else i + 1
            q = text[q_at]
            if text[q_at:q_at + 3] == q * 3:
                raise GdLexError(line, "triple-quoted string")
            j = q_at + 1
            while True:
                if j >= n:
                    raise GdLexError(line, "unterminated string")
                ch = text[j]
                if ch in "\r\n":
                    raise GdLexError(line, "line break inside string")
                if ch == "\\":
                    if j + 1 < n and text[j + 1] in "\\\"'nt":
                        j += 2
                        continue
                    raise GdLexError(line, "escape sequence outside the grammar")
                if ch == q:
                    j += 1
                    break
                if (ord(ch) < 32 and ch != "\t") or ch == "\ufeff":
                    raise GdLexError(line, "control character in string")
                j += 1
            out.append(("other", text[i:j], line))
            i = j
        elif _ident_start(c):
            s = i
            while i < n and _ident_char(text[i]):
                i += 1
            if i < n and (text[i] in "\"'" or ord(text[i]) >= 128):
                raise GdLexError(line, "prefixed string or non-ASCII identifier")
            out.append(("name", text[s:i], line))
        elif c == "@":
            s = i
            i += 1
            while i < n and _ident_char(text[i]):
                i += 1
            out.append(("annot", text[s:i], line))
        elif ord(c) >= 128 or ord(c) < 32:
            raise GdLexError(line, "character outside the grammar")
        else:
            out.append(("other", c, line))
            i += 1
    return out


def check_gd(rel, text, add):
    try:
        toks = gd_tokens(text)
    except GdLexError as e:
        add(rel, e.line, "GD_LEXICAL", e.detail)
        return
    for kind, tok, ln in toks:
        if kind == "annot" and tok == "@tool":
            add(rel, ln, "GD_TOOL", tok)
        elif kind == "name" and tok == "static":
            add(rel, ln, "GD_STATIC", tok)


# ------------------------------------------------------------------------------------------------
# .tscn·.tres — SceneTextScanner(core/domain/module/schema/scene_text_scanner.gd)와 같은 알고리즘
class SceneSyntax(Exception):
    def __init__(self, line, detail):
        Exception.__init__(self, detail)
        self.line = line
        self.detail = detail


SPECIAL = {"[": "LB", "]": "RB", "(": "LP", ")": "RP", "{": "LC", "}": "RC", "=": "EQ", ",": "COMMA", ":": "COLON"}


def scene_tokens(text):
    out = []
    i, n, line = 0, len(text), 1
    while i < n:
        c = text[i]
        if c == "\n":
            out.append(("NL", "", line, ""))
            line += 1
            i += 1
        elif c in " \t\r":
            i += 1
        elif c == '"' or (c in "&^" and i + 1 < n and text[i + 1] == '"'):
            prefix = ""
            if c != '"':
                prefix = c
                i += 1
            start = line
            j = i + 1
            buf = []
            closed = False
            while j < n:
                ch = text[j]
                if ch == "\\" and j + 1 < n:
                    e = text[j + 1]
                    if e == "\n":
                        line += 1
                    buf.append("\n" if e == "n" else e)
                    j += 2
                    continue
                if ch == '"':
                    closed = True
                    j += 1
                    break
                if ch == "\n":
                    line += 1
                buf.append(ch)
                j += 1
            if not closed:
                raise SceneSyntax(start, "unterminated string")
            out.append(("STR", "".join(buf), start, prefix))
            i = j
        elif c in SPECIAL:
            out.append((SPECIAL[c], c, line, ""))
            i += 1
        else:
            s = i
            while i < n and text[i] not in "\n \t\r\"[](){}=,:":
                i += 1
            out.append(("WORD", text[s:i], line, ""))
    out.append(("EOF", "", line, ""))
    return out


class SceneDoc:
    def __init__(self, text):
        self.toks = scene_tokens(text)
        self.p = 0
        self.sections = []

    def peek(self):
        return self.toks[min(self.p, len(self.toks) - 1)]

    def next(self):
        t = self.peek()
        if self.p < len(self.toks) - 1:
            self.p += 1
        return t

    def parse(self):
        cur = None
        while self.peek()[0] != "EOF":
            t = self.peek()
            if t[0] == "NL":
                self.next()
                continue
            if t[0] == "LB":
                cur = self.header()
                self.sections.append(cur)
                continue
            key_parts = []
            key_line = t[2]
            while self.peek()[0] in ("WORD", "STR", "COLON"):
                kt = self.next()
                key_parts.append(kt[1] if kt[0] != "COLON" else ":")
            if self.peek()[0] != "EQ" or not key_parts:
                raise SceneSyntax(self.peek()[2], "expected key = value")
            self.next()
            vals = []
            if not self.value(vals, 0):
                raise SceneSyntax(key_line, "malformed value")
            if self.peek()[0] not in ("NL", "EOF"):
                raise SceneSyntax(self.peek()[2], "more than one value on a line")
            if cur is None:
                raise SceneSyntax(key_line, "property before any section")
            cur["props"].append({"key": "".join(key_parts), "line": key_line, "toks": vals})
        self.resolve_paths()

    def header(self):
        lb = self.next()
        if self.peek()[0] != "WORD":
            raise SceneSyntax(lb[2], "section without a name")
        sec = {"kind": self.next()[1], "line": lb[2], "attrs": {}, "props": [], "node_path": "", "depth": 0}
        while True:
            while self.peek()[0] == "NL":   # 여러 줄 절 머리(엔진은 공백으로 읽는다 — MT-195 ④)
                self.next()
            if self.peek()[0] == "RB":
                break
            kt = self.peek()
            if kt[0] != "WORD" or not kt[1]:
                raise SceneSyntax(kt[2], "malformed section attribute")
            self.next()
            if self.peek()[0] != "EQ":
                raise SceneSyntax(kt[2], "malformed section attribute")
            self.next()
            vals = []
            if not self.value(vals, 0):
                raise SceneSyntax(kt[2], "malformed section attribute value")
            sec["attrs"][kt[1]] = vals
        self.next()
        if self.peek()[0] not in ("NL", "EOF"):
            raise SceneSyntax(self.peek()[2], "text after a section header")
        return sec

    def value(self, vals, depth):
        if depth > 64:
            return False
        while self.peek()[0] == "NL" and depth > 0:
            self.next()
        t = self.peek()
        if t[0] == "STR":
            vals.append(self.next())
            return True
        if t[0] == "WORD":
            w = self.next()
            vals.append(w)
            if w[1] in ("Array", "Dictionary") and self.peek()[0] == "LB":
                self.next()
                guard = 0
                while self.peek()[0] != "RB":
                    if self.peek()[0] in ("EOF", "NL") or guard > 64:
                        return False
                    self.next()
                    guard += 1
                self.next()
                if self.peek()[0] != "LP":
                    return False
            if self.peek()[0] == "LP":
                return self.parens(vals, depth + 1)
            return True
        if t[0] == "LB":
            self.next()
            return self.listing(vals, "RB", depth + 1, False)
        if t[0] == "LC":
            self.next()
            return self.listing(vals, "RC", depth + 1, True)
        return False

    def parens(self, vals, depth):
        self.next()
        vals.append(("LP", "(", self.peek()[2], ""))
        ok = self.listing(vals, "RP", depth, True)
        vals.append(("RP", ")", self.peek()[2], ""))
        return ok

    def listing(self, vals, close, depth, pairs):
        while True:
            while self.peek()[0] == "NL":
                self.next()
            if self.peek()[0] == close:
                self.next()
                return True
            if not self.value(vals, depth):
                return False
            while self.peek()[0] == "NL":
                self.next()
            if pairs and self.peek()[0] == "COLON":
                self.next()
                if not self.value(vals, depth):
                    return False
                while self.peek()[0] == "NL":
                    self.next()
            if self.peek()[0] == "COMMA":
                self.next()
                continue
            while self.peek()[0] == "NL":
                self.next()
            if self.peek()[0] == close:
                self.next()
                return True
            return False

    def resolve_paths(self):
        for sec in self.sections:
            if sec["kind"] != "node":
                continue
            name = attr_str(sec, "name")
            if "parent" not in sec["attrs"]:
                sec["node_path"], sec["depth"] = ".", 0
                continue
            parent = attr_str(sec, "parent")
            if parent in (".", ""):
                sec["node_path"], sec["depth"] = name, 1
            else:
                sec["node_path"], sec["depth"] = parent + "/" + name, len([s for s in parent.split("/") if s]) + 1


def attr_str(sec, key):
    toks = sec["attrs"].get(key, [])
    if len(toks) == 1 and toks[0][0] == "STR":
        return toks[0][1]
    return ""


def is_script_path(p):
    return p.lower().endswith(SCRIPT_EXTS)


def first_string(toks, start):
    for t in toks[start:]:
        if t[0] == "STR":
            return t[1]
        if t[0] == "RP":
            break
    return ""


def empty_value(toks):
    if not toks:
        return True
    if len(toks) == 1 and toks[0][0] == "STR" and toks[0][1] == "":
        return True
    if len(toks) == 1 and toks[0][0] == "WORD" and toks[0][1] == "null":
        return True
    if len(toks) == 4 and toks[0][1] == "NodePath" and toks[2][0] == "STR" and toks[2][1] == "":
        return True
    return False


def check_scene(rel, text, rules, add):
    try:
        doc = SceneDoc(text)
        doc.parse()
    except SceneSyntax as e:
        add(rel, e.line, "SCENE_FORBIDDEN_PROPERTY", "syntax: " + e.detail)
        return
    nodes = set(rules.get("allowed_node_types", []))
    res_types = set(rules.get("allowed_resource_types", []))
    ext_only = set(rules.get("external_only_resource_types", []))
    track_types = set(rules.get("allowed_track_types", []))
    track_props = set(rules.get("allowed_track_properties", []))
    forbidden_props = set(rules.get("forbidden_properties", []))
    sections_ok = set(rules.get("allowed_sections", []))
    header_keys = set(rules.get("allowed_node_header_keys", []))
    ap = rules.get("animation_player", {}) or {}
    ap_root_ok = bool(ap.get("allow_as_scene_root", False))
    ap_root_node_ok = bool(ap.get("allow_root_node_override", False))
    gd_resource_type = ""
    for sec in doc.sections:
        if sec["kind"] == "gd_resource":
            gd_resource_type = attr_str(sec, "type")

    def node_path_check(p, line, depth, is_track):
        if not p:
            return
        node_part = p.split(":")[0]
        if node_part.startswith("/"):
            add(rel, line, "SCENE_PATH_ESCAPE", "node path " + p)
            return
        if node_part.startswith("%"):
            return
        level = depth
        for seg in [s for s in node_part.split("/") if s]:
            if seg == "..":
                if is_track or depth < 0:
                    add(rel, line, "SCENE_PATH_ESCAPE", "node path " + p)
                    return
                level -= 1
                if level < 0:
                    add(rel, line, "SCENE_PATH_ESCAPE", "node path " + p)
                    return
            elif seg != ".":
                level += 1

    def value_tokens(toks, line, depth):
        for k, t in enumerate(toks):
            if t[0] == "STR" and t[3] == "^":
                node_path_check(t[1], line, depth, False)
                continue
            if t[0] != "WORD":
                continue
            if not (k + 1 < len(toks) and toks[k + 1][0] == "LP"):
                continue
            ctor = t[1]
            if ctor == "Resource":
                target = first_string(toks, k + 1)
                if is_script_path(target):
                    add(rel, line, "SCENE_HAS_SCRIPT", "value Resource(" + target + ")")
                else:
                    add(rel, line, "SCENE_FORBIDDEN_TYPE", "value Resource()")
                continue
            if ctor not in VALUE_CONSTRUCTORS:
                add(rel, line, "SCENE_FORBIDDEN_TYPE", "value " + ctor + "()")
                continue
            if ctor == "NodePath":
                node_path_check(first_string(toks, k + 1), line, depth, False)

    def props(sec, depth, owner_type):
        ttypes = {}
        for prop in sec["props"]:
            key = prop["key"]
            if key.startswith("tracks/") and key.endswith("/type"):
                vt = prop["toks"]
                if len(vt) == 1 and vt[0][0] == "STR":
                    ttypes[key.split("/")[1]] = vt[0][1]
        for prop in sec["props"]:
            key, line, toks = prop["key"], prop["line"], prop["toks"]
            leaf = key.split("/")[-1]
            if key == "script" or leaf == "script":
                add(rel, line, "SCENE_HAS_SCRIPT", "script property")
                continue
            if leaf in forbidden_props and not empty_value(toks):
                add(rel, line, "SCENE_EXPRESSION", leaf)
            if owner_type == "AnimationPlayer" and key == "root_node" and not ap_root_node_ok:
                add(rel, line, "SCENE_PATH_ESCAPE", "root_node")
                continue
            if owner_type == "BoneAttachment3D" and key in ("use_external_skeleton", "external_skeleton"):
                add(rel, line, "SCENE_FORBIDDEN_PROPERTY", key)
                continue
            if key.startswith("tracks/"):
                idx = key.split("/")[1]
                field = key[len("tracks/" + idx + "/"):]
                if field == "type":
                    tt = ttypes.get(idx, "")
                    if tt == "method":
                        add(rel, line, "SCENE_METHOD_TRACK", "method track")
                    elif tt not in track_types:
                        add(rel, line, "SCENE_FORBIDDEN_PROPERTY", "track type " + tt)
                    continue
                if field == "path":
                    p = first_string(toks, 0)
                    tt = ttypes.get(idx, "")
                    node_path_check(p, line, -1, True)
                    if tt in ("value", "bezier"):
                        parts = p.split(":")
                        if len(parts) < 2:
                            add(rel, line, "SCENE_FORBIDDEN_PROPERTY", "value track without a property")
                        elif parts[-1] not in track_props:
                            add(rel, line, "SCENE_FORBIDDEN_PROPERTY", "track property " + parts[-1])
                    continue
            value_tokens(toks, line, depth)

    for sec in doc.sections:
        kind, line = sec["kind"], sec["line"]
        if kind == "connection":
            add(rel, line, "SCENE_CONNECTION", "[connection]")
            continue
        if kind not in sections_ok:
            add(rel, line, "SCENE_FORBIDDEN_PROPERTY", "section " + kind)
            continue
        if kind == "gd_resource":
            ty = attr_str(sec, "type")
            if "script_class" in sec["attrs"]:
                add(rel, line, "SCENE_HAS_SCRIPT", "script_class")
            if ty and ty not in res_types:
                add(rel, line, "SCENE_FORBIDDEN_TYPE", "resource " + ty)
        elif kind == "ext_resource":
            et, ep = attr_str(sec, "type"), attr_str(sec, "path")
            if et in ("Script", "GDScript") or is_script_path(ep):
                add(rel, line, "SCENE_HAS_SCRIPT", "ext_resource Script")
            elif et not in res_types and et not in ext_only:
                add(rel, line, "SCENE_FORBIDDEN_TYPE", "ext_resource " + et)
        elif kind == "sub_resource":
            st = attr_str(sec, "type")
            if st in ("GDScript", "Script", "CSharpScript"):
                add(rel, line, "SCENE_HAS_SCRIPT", "sub_resource " + st)
            elif st not in res_types:
                add(rel, line, "SCENE_FORBIDDEN_TYPE", "sub_resource " + st)
            props(sec, -1, st)
        elif kind == "resource":
            props(sec, -1, gd_resource_type)
        elif kind == "node":
            for key in sec["attrs"]:
                if key not in header_keys:
                    add(rel, line, "SCENE_FORBIDDEN_PROPERTY", "node header " + key)
            ty = attr_str(sec, "type")
            if "instance" not in sec["attrs"] and "instance_placeholder" not in sec["attrs"] and ty not in nodes:
                add(rel, line, "SCENE_FORBIDDEN_TYPE", "node " + ty)
            if ty == "AnimationPlayer" and sec["depth"] == 0 and not ap_root_ok:
                add(rel, line, "SCENE_PATH_ESCAPE", "AnimationPlayer scene root")
            props(sec, sec["depth"], ty)


def mentions_script(value):
    """SceneTextScanner._mentions_script 와 같다 — 공백을 지우고 스크립트 경로 · Resource( · Object( 를 찾는다"""
    v = value.lower().replace(" ", "").replace("\t", "")
    return any(ext + '"' in v for ext in SCRIPT_EXTS) or "resource(" in v or "object(" in v


def check_import(rel, text, add):
    for idx, raw in enumerate(text.split("\n"), start=1):
        raw = raw.strip()
        eq = raw.find("=")
        if eq <= 0:
            # 여러 줄 값의 안쪽 줄(_subresources 사전 등)
            if mentions_script(raw):
                add(rel, idx, "IMPORT_SCRIPT", "script reference")
            continue
        key = raw[:eq].strip().strip('"')
        value = raw[eq + 1:].strip()
        empty = value in ("", '""', "null", '&""')
        if key.endswith("import_script/path") and not empty:
            add(rel, idx, "IMPORT_SCRIPT", "import_script/path")
        elif key.endswith("root_script") and not empty:
            add(rel, idx, "IMPORT_SCRIPT", "nodes/root_script")
        elif mentions_script(value):
            add(rel, idx, "IMPORT_SCRIPT", "script reference " + key)


def check_binary(rel, data, add, warn):
    if data[:4] == b"RSCC":
        warn(rel, 1, "BINARY_RESOURCE", "compressed binary resource cannot be text-checked (U-MS-20)")
        return
    markers = [b"GDScript", b"CSharpScript", b".gd\x00", b".gdc\x00", b".cs\x00"]
    low = data
    for m in markers:
        if m in low:
            add(rel, 1, "BINARY_SCRIPT", "binary resource contains a script marker " + m.decode("ascii").strip("\x00"))
            return
    warn(rel, 1, "BINARY_RESOURCE", "builtin binary resource cannot be text-checked (U-MS-20)")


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


def main(argv):
    root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    i = 1
    while i < len(argv):
        if argv[i] == "--root" and i + 1 < len(argv):
            root = os.path.abspath(argv[i + 1])
            i += 2
        elif argv[i] == "--print-default-rules":
            print(json.dumps(DEFAULT_SCENE_RULES, ensure_ascii=False, sort_keys=True))
            return 0
        else:
            print("usage: pre_import_check.py [--root <dir>] [--print-default-rules]", file=sys.stderr)
            return 2
    rules, source = load_rules(root)
    print("pre_import_check: root=modules/ rules=" + source)
    violations = []
    warnings = []

    def add(rel, ln, code, detail):
        violations.append((rel, ln, code, detail))

    def warn(rel, ln, code, detail):
        warnings.append((rel, ln, code, detail))

    files = 0
    modules_dir = os.path.join(root, "modules")
    if os.path.isdir(modules_dir):
        for dirpath, dirnames, filenames in os.walk(modules_dir):
            # ⑤ 폴더: 링크·숨김은 위반으로 적고 들어가지 않는다(엔진이 따라가는 곳을 조용히 건너뛰지 않는다 — RA-09)
            keep = []
            for d in sorted(dirnames):
                full_d = os.path.join(dirpath, d)
                rel_d = os.path.relpath(full_d, root).replace(os.sep, "/")
                if os.path.islink(full_d):
                    add(rel_d, 1, "SYMLINK", "symbolic link folder (the engine follows it, this check would not)")
                elif d.startswith("."):
                    add(rel_d, 1, "HIDDEN_FILE", "hidden folder (names starting with '.' are not allowed in modules)")
                else:
                    keep.append(d)
            dirnames[:] = keep
            for name in sorted(filenames):
                full = os.path.join(dirpath, name)
                rel = os.path.relpath(full, root).replace(os.sep, "/")
                if rel == "modules/.gitkeep":
                    continue
                if os.path.islink(full):
                    add(rel, 1, "SYMLINK", "symbolic link (modules hold plain files only)")
                    continue
                if name == IGNORED_OS_FILE:
                    continue   # D-088 — 정확히 `.DS_Store`인 보통 파일만 조용히(로더 없는 이름). 링크는 위에서 위반
                if name.startswith("."):
                    add(rel, 1, "HIDDEN_FILE", "hidden file (names starting with '.' are not allowed in modules)")
                    continue
                if name.lower().endswith(".remap"):
                    add(rel, 1, "REMAP_FILE", "path remap (the engine would load another file than the one checked here)")
                    continue
                ext = os.path.splitext(name)[1].lower()
                parts = rel.split("/")
                mod_dir = parts[1] if len(parts) > 2 else ""
                files += 1
                if ext in NATIVE_EXTS:
                    add(rel, 1, "NATIVE_CODE", ext)
                    continue
                if ext in BINARY_EXTS:
                    try:
                        with open(full, "rb") as f:
                            check_binary(rel, f.read(), add, warn)
                    except OSError as e:
                        add(rel, 1, "UNREADABLE", str(e))
                    continue
                try:
                    with open(full, encoding="utf-8", errors="strict", newline="") as f:
                        text = f.read()
                except (OSError, UnicodeDecodeError) as e:
                    if ext in (".gd", ".tscn", ".tres", ".import"):
                        add(rel, 1, "UNREADABLE", str(e))
                    continue
                if ext == ".import":
                    check_import(rel, text, add)
                elif ext == ".gd":
                    if len(parts) < 4 or parts[2] != "scripts":
                        add(rel, 1, "GD_OUTSIDE_SCRIPTS", "modules/<id>/scripts/ only")
                    elif rel not in declared_scripts(root, mod_dir):
                        add(rel, 1, "GD_UNDECLARED", "not in manifest scripts")
                    check_gd(rel, text, add)
                elif ext in (".tscn", ".tres"):
                    check_scene(rel, text, rules, add)
    violations.sort()
    warnings.sort()
    for rel, ln, code, detail in violations:
        print("PRE_IMPORT_VIOLATION %s:%d %s %s" % (rel, ln, code, detail))
    for rel, ln, code, detail in warnings:
        print("PRE_IMPORT_WARNING %s:%d %s %s" % (rel, ln, code, detail))
    res = "PASS" if not violations else "FAIL"
    print("PRE_IMPORT_CHECK RESULT: %s violations=%d files=%d warnings=%d" % (res, len(violations), files, len(warnings)))
    return 0 if not violations else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
