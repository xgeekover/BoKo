#!/usr/bin/env python3
"""패키지 고지 글 만들기 — THIRD_PARTY.txt + licenses/ (ADR-0027 결정 8, P8-P).

들어가는 것: ① BoKo 저작권 줄 ② 엔진 라이선스 원문과 엔진 안 서드파티 구성요소(engine_notices.gd가 뽑은 엔진 자신의 정보 — 고르지 않고 전부)
③ 글꼴 OFL 원문 ④ CC0 소리 목록과 팩 원문(대장 assets/THIRD_PARTY.md). licenses/ 안 원문은 저장소 파일과 **바이트까지 같다**.
빠짐을 PASS로 두지 않는다 — 다음은 FAIL이다: 대장 행의 라이선스를 모름 · 빌드에 드는 행의 파일이 없음 · 글꼴/소리 파일이 대장에 없음 ·
모듈 대장 · 모듈 라이선스 글(modules/<id>/third_party.md · licenses/ — 이 도구가 아직 다루지 않음)이 있음 ·
라이선스 원문 파일이 없음 · 엔진 구성요소가 가리키는 라이선스 글이 엔진 정보에 없음 · 엔진 판이 다름.

사용: python3 -I tools/release/make_notices.py --src <저장소 사본> --engine <engine_notices JSON> --out <폴더> --copyright <저작권 줄>
마지막 줄: `RELEASE_NOTICES RESULT: PASS|FAIL components=<n> engine_licenses=<n> fonts=<n> audio=<n> files=<n> reasons=<…|->`. 종료 0 · 1 · 2.
"""
import json
import os
import re
import shutil
import sys

ENGINE_VERSION = "4.7.2"
COPYRIGHT_MARK = "© 2026 BoKo"            # ADR-0027 결정 7 — 전체 글은 내보낸 앱 정보에서 받는다(--copyright)
RULE = "=" * 78
NOT_IN_BUILD = "게임 빌드에 넣지 않는다"       # 대장 "용도 · 배포" 칸의 문구(빌드 밖 도구)
AUDIO_EXTS, FONT_EXTS = (".ogg", ".wav", ".mp3"), (".ttf", ".otf", ".woff", ".woff2")


def plain(cell):
    """대장 칸의 마크다운 표시를 걷는다."""
    return re.sub(r"\s+", " ", re.sub(r"\*\*|`|<(?=https?:)|(?<=[\w/])>", "", cell)).strip()


def ledger_rows(text):
    """`## ` 첫 제목 앞의 서드파티 표 행 → [{path, name, source, license, holder, use}]"""
    rows = []
    for line in text.splitlines():
        if line.startswith("## "):
            break
        if line.startswith("| `"):
            cells = [c.strip() for c in line.strip().strip("|").split(" | ")]
            if len(cells) != 8:
                raise ValueError("ledger_row_shape:%s" % cells[0][:60])
            rows.append({"path": cells[0].strip("`"), "name": cells[1], "source": cells[2], "license": cells[4], "holder": cells[5], "use": cells[6]})
    return rows


def license_kind(cell):
    if "OFL 1.1" in cell:
        return "OFL"
    if "CC0" in cell:
        return "CC0"
    return ""


def title_of(cell):
    """이름 칸 → 짧은 이름(굵은 글이 이름이면 그것까지, 괄호 설명 앞)."""
    return re.split(r"[(（]| — ", plain(cell))[0].strip()


def first_url(cell):
    m = re.search(r"https?://[^\s>`)]+", cell)
    return m.group(0) if m else "-"


def assets_of(src, exts):
    found = []
    for top, dirs, files in os.walk(os.path.join(src, "assets")):
        dirs.sort()
        found += [os.path.relpath(os.path.join(top, f), src).replace(os.sep, "/") for f in sorted(files) if f.lower().endswith(exts)]
    return found


def licence_name(path):
    """assets/fonts/Jua-OFL.txt → font-Jua-OFL.txt · assets/audio/sfx/<팩>/License.txt → audio-<팩>-License.txt"""
    kind = "font" if path.startswith("assets/fonts/") else "audio"
    base = os.path.basename(path)
    return "%s-%s" % (kind, base) if kind == "font" else "%s-%s-%s" % (kind, os.path.basename(os.path.dirname(path)), base)


def build(src, engine, out, copyright_line):
    """→ (까닭 목록, 셈 dict). 까닭이 하나라도 있으면 THIRD_PARTY.txt를 만들지 않는다."""
    reasons = []
    with open(os.path.join(src, "assets/THIRD_PARTY.md"), encoding="utf-8") as h:
        ledger = h.read()
    rows = ledger_rows(ledger)
    shipped = [r for r in rows if NOT_IN_BUILD not in r["use"]]
    listed = {r["path"] for r in shipped}
    for r in shipped:
        r["kind"] = license_kind(r["license"])
        if not r["kind"]:
            reasons.append("unknown_license:" + r["path"])
        if not os.path.isfile(os.path.join(src, r["path"])):
            reasons.append("ledger_file_missing:" + r["path"])
    fonts, audio = assets_of(src, FONT_EXTS), assets_of(src, AUDIO_EXTS)
    own = tuple(own_paths(ledger))
    for path in fonts + audio:
        if path not in listed and not path.startswith(own):
            reasons.append("asset_not_in_ledger:" + path)
    modules = os.path.join(src, "modules")
    for name in sorted(os.listdir(modules)) if os.path.isdir(modules) else []:
        # 모듈 대장(D-120) · 모듈 라이선스 글(P8-X 포함 목록) — 지금은 없음. 생기면 이 도구를 넓힐 때까지 멈춘다(조용히 빠뜨리지 않는다)
        if os.path.exists(os.path.join(modules, name, "third_party.md")) or os.path.isdir(os.path.join(modules, name, "licenses")):
            reasons.append("module_ledger_not_handled:" + name)
    texts = sorted(p for p in listed if p.endswith(".txt"))
    if not [t for t in texts if t.startswith("assets/fonts/")] or not texts:
        reasons.append("font_licence_text_missing")

    if COPYRIGHT_MARK not in copyright_line:
        reasons.append("copyright_line_unexpected")
    if ENGINE_VERSION not in str(engine.get("engine", "")) or engine.get("format") != "boko.engine_notices":
        reasons.append("engine_info_unexpected")
    infos, parts_licenses = engine.get("license_info") or {}, set()
    components = engine.get("copyright_info") or []
    for c in components:
        for part in c.get("parts", []):
            for name in re.split(r"\s+(?:and|or)\s+|\s*,\s*", part.get("license", "")):
                parts_licenses.add(name)
                if name not in infos:
                    reasons.append("engine_licence_text_missing:%s(%s)" % (name or "-", c.get("name", "-")))
    if len(components) < 2 or not engine.get("license_text"):
        reasons.append("engine_info_empty")
    counts = {"components": len(components), "engine_licenses": len(infos), "fonts": len(fonts), "audio": len(audio), "files": 0}
    if reasons:
        return sorted(set(reasons)), counts

    folder = os.path.join(out, "licenses")
    os.makedirs(folder)
    write(os.path.join(folder, "godot-engine.txt"), engine["license_text"].rstrip() + "\n")
    write(os.path.join(folder, "godot-engine-components.txt"), engine_components(components, infos))
    names = {}
    for t in texts:
        names[t] = licence_name(t)
        if names[t] in list(names.values())[:-1]:
            return ["licence_name_clash:" + t], counts
        shutil.copyfile(os.path.join(src, t), os.path.join(folder, names[t]))
    write(os.path.join(out, "THIRD_PARTY.txt"), third_party(shipped, components, names, copyright_line))
    counts["files"] = len(os.listdir(folder)) + 1
    return [], counts


def own_paths(text):
    """대장 "자체 제작" 절 표의 첫 칸 접두어만(설명 글 속 경로는 세지 않는다 — asset_check_ledger.gd와 같은 읽기)."""
    own, inside = [], False
    for line in text.splitlines():
        if line.startswith("## "):
            inside = line.startswith("## 자체 제작")
        elif inside and line.startswith("| `"):
            own.append(line[3:line.index("`", 3)])
    return own


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as h:
        h.write(text)


def engine_components(components, infos):
    lines = ["Third-party components inside Godot Engine %s" % ENGINE_VERSION,
             "Generated from the engine itself (Engine.get_copyright_info / get_license_info).",
             "File names are paths in the Godot Engine source code.", "", RULE, "COMPONENTS", RULE]
    for c in components:
        lines += ["", c["name"]]
        for part in c["parts"]:
            lines += ["  Files: " + ", ".join(part["files"])]
            lines += ["  Copyright: " + x for x in part["copyright"]]
            lines += ["  License: " + part["license"]]
    lines += ["", RULE, "LICENSE TEXTS", RULE]
    for name in sorted(infos, key=str.lower):
        lines += ["", "--- %s ---" % name, "", infos[name].rstrip()]
    return "\n".join(lines) + "\n"


def third_party(shipped, components, names, copyright_line):
    lines = ["BoKo – Coding Adventure", copyright_line, "",
             "이 프로그램에는 다른 사람들이 만든 것이 함께 들어 있습니다. 아래는 그 이름과 이용 조건입니다.",
             "This program includes work made by other people. Their names and terms are listed below.",
             "이용 조건 원문은 licenses 폴더에 있습니다. / Full license texts are in the \"licenses\" folder.", "",
             RULE, "1. Godot Engine %s — MIT License" % ENGINE_VERSION, RULE,
             "Copyright (c) 2014-present Godot Engine contributors.",
             "Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.",
             "licenses/godot-engine.txt", "",
             "Godot Engine 안의 구성요소 %d개 / components inside the engine:" % len(components),
             "licenses/godot-engine-components.txt"]
    lines += ["  - " + c["name"] for c in components]
    lines += ["", RULE, "2. 글꼴 / Fonts — SIL Open Font License 1.1", RULE]
    for r in shipped:
        if r["kind"] == "OFL" and not r["path"].endswith(".txt"):
            lines += ["  - %s — %s" % (title_of(r["name"]), re.split(r"[(（]이름 표| — ", plain(r["holder"]))[0].strip())]
    lines += ["  " + "licenses/" + names[t] for t in sorted(names) if names[t].startswith("font-")]
    lines += ["", RULE, "3. 소리와 음악 / Sounds and music — CC0 1.0 (public domain)", RULE]
    groups = {}
    for r in shipped:
        if r["kind"] == "CC0" and not r["path"].endswith(".txt"):
            groups.setdefault((title_of(r["name"]), re.split(r" — ", plain(r["holder"]))[0].strip(), first_url(r["source"])), []).append(r["path"])
    for (title, holder, url), files in groups.items():
        lines += ["  - %s — %s" % (title, holder), "      %s" % url, "      %s" % ", ".join(os.path.basename(f) for f in files)]
    lines += ["  " + "licenses/" + names[t] for t in sorted(names) if names[t].startswith("audio-")]
    return "\n".join(lines) + "\n"


def main(argv):
    opts = dict(zip(argv[1::2], argv[2::2]))
    if len(argv) != 9 or set(opts) != {"--src", "--engine", "--out", "--copyright"}:
        print("usage: make_notices.py --src DIR --engine JSON --out DIR --copyright TEXT", file=sys.stderr)
        return 2
    counts = {"components": 0, "engine_licenses": 0, "fonts": 0, "audio": 0, "files": 0}
    try:
        with open(opts["--engine"], encoding="utf-8") as h:
            engine = json.load(h)
        os.makedirs(opts["--out"], exist_ok=True)
        reasons, counts = build(opts["--src"], engine, opts["--out"], opts["--copyright"])
    except (OSError, ValueError, KeyError) as e:
        reasons = ["%s:%s" % (type(e).__name__, str(e)[:120])]
    print("RELEASE_NOTICES RESULT: %s components=%d engine_licenses=%d fonts=%d audio=%d files=%d reasons=%s" % (
        "FAIL" if reasons else "PASS", counts["components"], counts["engine_licenses"], counts["fonts"], counts["audio"], counts["files"],
        ",".join(reasons).replace(" ", "_") or "-"))
    return 1 if reasons else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
