#!/bin/bash
# U-MS-18 실측 — 내보낸 **릴리스** 빌드(PCK)의 ResourceUID가 모듈 파일 uid를 모두 아는지(MODULE_SYSTEM §14.1 U-MS-18 · §3.6.2 ① ·
# TEST_PLAN MT-191 대조 견본 uid_ok) + 그 빌드의 진짜 릴리스 부팅이 W1 모듈을 격리하지 않는지. P4-I2.
#
# 하는 일(앞 단계가 실패하면 멈춘다):
#   1) list    원본 트리에서 uid 목록을 모은다(python3 -I, 표준 라이브러리만): `.uid` 옆 파일 · `.import` [remap] uid · `.tscn`/`.tres` 머리 uid ·
#              `[ext_resource uid=… path=…]`. 묶음 = w1(modules/<모듈 폴더>/** — 모듈 ID는 manifest.json) · uid_ok(tests/fixtures/modules/scenes_uid/uid_ok) ·
#              uid_disguise(대조 — MT-191 위장 견본: B 단계 SECURITY_SCENE_UID_MISMATCH가 **나와야** 통과 = 점검의 판별력).
#   2) export  ① real = 실제 릴리스 프리셋 `macos`(export_presets.cfg 그대로)로 `--export-pack` — tests/**가 빠지므로 uid_ok·uid_disguise uid는
#              참고(info)로만 본다(내보내기가 uid 표를 통째로 넣는지).
#              ② fixture = 작업 트리를 <out>/fixture_project/로 복사(build·.godot·.git 제외)하고 **그 복사본의** export_presets.cfg에만 점검 프리셋
#              `uidcheck_macos`(= macos 프리셋 + tests/fixtures/modules/scenes_uid/{uid_ok,uid_disguise} 포함)를 더해 `--import`·`--export-pack`.
#              저장소의 export_presets.cfg는 고치지 않는다(소유 P8 — 바꿀 일이 생기면 변경 요청).
#   3) run     공식 macOS **릴리스** 템플릿 실행 파일(build_windows_bench.sh --step fetch·verify가 받은·대조한 tpz 안 macos.zip) + PCK +
#              override.cfg(`[autoload]` = check_export_uids.gd 절대 경로 · `[boko_uid_check]` = 목록·결과 경로 — 내보내기에 tools/**가 없으므로 빌드 밖 파일로 붙인다. 공식 릴리스 템플릿은
#              --script·명령줄 씬 경로를 거부한다 — P2-C N-C03). 시작 씬은 게임 그대로(main.tscn) → 진짜 릴리스 부팅이 함께 돈다. 격리 HOME, --headless.
#   4) 결과    <out>/<variant>/uid_check.json · 마지막 줄 `EXPORT_UID_CHECK RESULT: PASS|FAIL …`(변형마다) · 끝 줄
#              `U_MS_18 RESULT: PASS|FAIL real=<…> fixture=<…>`
# 사용: tools/development/check_export_uids.sh [--out <폴더>(기본 build/uid_check)] [--variant real|fixture|both(기본)] [--godot <godot 편집기 실행 파일>]
# 전제: tools/development/build_windows_bench.sh --step fetch && --step verify(템플릿 tpz — 약 1.2 GB, 격리 폴더 build/godot_templates/).
# macOS 전용(공식 macOS 릴리스 템플릿 실행). 네트워크를 쓰지 않는다. 개발 도구 — 내보내기에 들어가지 않는다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
OUT="$REPO/build/uid_check"
VARIANT="both"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --variant) VARIANT="$2"; shift 2 ;;
    --godot) GODOT_BIN="$2"; shift 2 ;;
    *) echo "usage: check_export_uids.sh [--out DIR] [--variant real|fixture|both] [--godot BIN]" >&2; exit 2 ;;
  esac
done
case "$VARIANT" in real|fixture|both) ;; *) echo "--variant must be real, fixture or both" >&2; exit 2 ;; esac
[ "$(uname -s)" = "Darwin" ] || { echo "U_MS_18 RESULT: FAIL needs_macos"; exit 1; }
TAG="4.7.2-stable"
ROOT="$REPO/build/godot_templates/$TAG"
TPZ="$ROOT/download/Godot_v${TAG}_export_templates.tpz"
ISO_HOME="$REPO/build/godot_templates/home"
TO="$REPO/tools/ci/to"
CHECKER="$HERE/check_export_uids.gd"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
say() { echo "[uid_check] $*"; }
fail() { echo "U_MS_18 RESULT: FAIL $1"; exit 1; }
env_iso=(env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config")
mkdir -p "$ISO_HOME/.local/share" "$ISO_HOME/.config"

# --- 0) 공식 macOS 릴리스 템플릿 실행 파일(대조를 거친 tpz에서만) --------------------------------------------------------------
[ -f "$ROOT/verify.json" ] && grep -q '"sha512_match": true' "$ROOT/verify.json" || fail "template_not_verified(run build_windows_bench.sh --step fetch, --step verify)"
TMPL="$ROOT/macos_extract/godot_macos_release.universal"
if [ ! -x "$TMPL" ]; then
  mkdir -p "$ROOT/macos_extract"
  unzip -o -j -q "$TPZ" "templates/macos.zip" -d "$ROOT/macos_extract" || fail "extract_failed:macos.zip"
  unzip -o -j -q "$ROOT/macos_extract/macos.zip" "macos_template.app/Contents/MacOS/godot_macos_release.universal" -d "$ROOT/macos_extract" \
    || fail "extract_failed:godot_macos_release.universal"
  chmod +x "$TMPL"
fi

# --- 1) uid 목록(원본 트리) --------------------------------------------------------------------------------------------------
# $1 = 원본 트리 루트, $2 = 목록 파일, $3 = 대조 견본을 판정에 넣는가(1 = fixture 빌드 · 0 = real — 참고만)
make_list() {
  python3 -I - "$1" "$2" "$3" <<'PY'
import json, os, re, sys
root, out, with_fx = sys.argv[1], sys.argv[2], sys.argv[3] == "1"
HEAD = re.compile(r'^\[gd_(?:scene|resource)\b[^\]]*\buid="(uid://[a-z0-9]+)"')
EXT = re.compile(r'\[ext_resource\b([^\]]*)\]', re.S)
ATTR = re.compile(r'(\w+)="([^"]*)"')
REMAP_UID = re.compile(r'^uid="(uid://[a-z0-9]+)"', re.M)
def res(p):
    return "res://" + os.path.relpath(p, root).replace(os.sep, "/")
entries, files, scenes, modules = [], [], [], []
def walk(set_name, rel, info, src_root, expect=""):
    base = os.path.join(root, rel)
    for dp, dn, fn in os.walk(base):
        dn.sort()
        for f in sorted(fn):
            p = os.path.join(dp, f)
            if f.endswith(".uid"):
                with open(p, encoding="utf-8") as h:
                    entries.append({"set": set_name, "uid": h.read().strip(), "path": res(p[:-4]), "source": "uid_file", "info": info})
                continue
            if f.endswith(".import"):
                with open(p, encoding="utf-8") as h:
                    m = REMAP_UID.search(h.read())
                if m:
                    entries.append({"set": set_name, "uid": m.group(1), "path": res(p[:-7]), "source": "import", "info": info})
                continue
            if f in (".gitkeep", "readme.md"):   # 모듈 제작 메모 = 소문자 readme.md(MODULE_SYSTEM 2.1절 v0.7.23 — export_presets.cfg exclude_filter와 같은 이름)
                continue
            files.append({"set": set_name, "path": res(p)})
            if f.endswith(".tscn") or f.endswith(".tres"):
                with open(p, encoding="utf-8") as h:
                    text = h.read()
                first = text.split("\n", 1)[0]
                m = HEAD.match(first)
                if m:
                    entries.append({"set": set_name, "uid": m.group(1), "path": res(p), "source": "header", "info": info})
                uid_ext = False
                for e in EXT.finditer(text):
                    a = dict(ATTR.findall(e.group(1)))
                    if a.get("uid") and a.get("path"):
                        uid_ext = True
                        if not expect:
                            entries.append({"set": set_name, "uid": a["uid"], "path": a["path"], "source": "ext_resource", "info": info})
                if not info or with_fx:
                    row = {"set": set_name, "path": res(p), "source_root": src_root}
                    if expect and uid_ext:
                        row["expect_b_contains"] = expect   # 위장 uid가 있는 씬만 — 그 밖 씬은 문제 0이어야
                    scenes.append(row)
mods_dir = os.path.join(root, "modules")
for d in sorted(os.listdir(mods_dir)):
    man = os.path.join(mods_dir, d, "manifest.json")
    if os.path.isfile(man):
        with open(man, encoding="utf-8") as h:
            modules.append({"set": "w1", "module_id": json.load(h).get("module_id", d)})
        walk("w1", os.path.join("modules", d), False, "res://modules")
FX = "tests/fixtures/modules/scenes_uid"
walk("uid_ok", FX + "/uid_ok", not with_fx, "res://" + FX)
walk("uid_disguise", FX + "/uid_disguise", True, "res://" + FX, expect="SECURITY_SCENE_UID_MISMATCH")
files = [f for f in files if f["set"] == "w1" or with_fx]
with open(out, "w", encoding="utf-8") as h:
    json.dump({"entries": entries, "files": files, "scenes": scenes, "modules": modules}, h, ensure_ascii=False, indent=1)
print("list: uids=%d (info %d) files=%d scenes=%d modules=%s" % (sum(1 for e in entries if not e["info"]), sum(1 for e in entries if e["info"]),
      len(files), len(scenes), ",".join(m["module_id"] for m in modules)))
PY
}

# --- 2)+3) 내보내기 · 실행 ------------------------------------------------------------------------------------------------------
# $1 = 변형 이름, $2 = 내보낼 프로젝트 폴더, $3 = 프리셋
export_and_run() {
  local name="$1" proj="$2" preset="$3" dir="$OUT/$1"
  mkdir -p "$dir"
  rm -f "$dir/BoKo" "$dir/BoKo.pck" "$dir/override.cfg" "$dir/uid_check.json"
  say "$name: --import ($(basename "$proj"))"
  "${env_iso[@]}" "$TO" 900 "$GODOT_BIN" --headless --path "$proj" --import < /dev/null > "$dir/import.log" 2>&1
  say "$name: --export-pack $preset"
  "${env_iso[@]}" "$TO" 900 "$GODOT_BIN" --headless --path "$proj" --export-pack "$preset" "$dir/BoKo.pck" < /dev/null > "$dir/export.log" 2>&1 \
    || { say "$name: export failed (see $dir/export.log)"; echo "EXPORT_UID_CHECK RESULT: FAIL reason=export_failed" > "$dir/result.txt"; return; }
  [ -s "$dir/BoKo.pck" ] || { echo "EXPORT_UID_CHECK RESULT: FAIL reason=pck_missing" > "$dir/result.txt"; return; }
  cp "$TMPL" "$dir/BoKo"
  chmod +x "$dir/BoKo"
  # 점검 설정은 같은 파일의 [boko_uid_check] 절(점검 스크립트가 ProjectSettings로 읽는다 — 명령줄 인수를 쓰지 않음, 계층 규칙 R-16)
  printf '; U-MS-18 check only (tools/development/check_export_uids.sh) - not a game build\n[autoload]\n\nExportUidCheck="*%s"\n\n[boko_uid_check]\n\nlist="%s"\nout="%s"\nboot_wait_s=60\n' \
    "$CHECKER" "$dir/uid_list.json" "$dir/uid_check.json" > "$dir/override.cfg"
  local home="$dir/home"
  rm -rf "$home"
  mkdir -p "$home/.local/share" "$home/.config"
  say "$name: run official macOS release template + PCK (headless, isolated HOME)"
  env HOME="$home" XDG_DATA_HOME="$home/.local/share" XDG_CONFIG_HOME="$home/.config" "$TO" 180 "$dir/BoKo" --headless \
    < /dev/null > "$dir/run.log" 2>&1
  say "$name: exit=$?"
  grep '^EXPORT_UID_CHECK RESULT:' "$dir/run.log" | tail -n 1 > "$dir/result.txt"
  [ -s "$dir/result.txt" ] || echo "EXPORT_UID_CHECK RESULT: FAIL reason=no_result_line(see run.log)" > "$dir/result.txt"
  cat "$dir/result.txt"
}

R_REAL="-"; R_FX="-"
if [ "$VARIANT" = "real" ] || [ "$VARIANT" = "both" ]; then
  mkdir -p "$OUT/real"
  make_list "$REPO" "$OUT/real/uid_list.json" 0 || fail "list_failed"
  export_and_run real "$REPO" macos
  R_REAL="$(sed -n 's/^EXPORT_UID_CHECK RESULT: \([A-Z]*\).*/\1/p' "$OUT/real/result.txt")"
fi
if [ "$VARIANT" = "fixture" ] || [ "$VARIANT" = "both" ]; then
  COPY="$OUT/fixture_project"
  mkdir -p "$COPY" "$OUT/fixture"
  say "fixture: copy project (without build/, .godot/, .git) → $(basename "$OUT")/fixture_project"
  rsync -a --delete --exclude '/build' --exclude '/.godot' --exclude '/.git' "$REPO/" "$COPY/" || fail "copy_failed"
  # 점검 프리셋(복사본에만): macos 프리셋과 같고 scenes_uid의 uid_ok·uid_disguise만 더 넣는다(tests/** 나머지는 그대로 뺀다)
  python3 -I - "$COPY" <<'PY' || fail "preset_failed"
import os, re, sys
copy = sys.argv[1]
cfg = os.path.join(copy, "export_presets.cfg")
text = open(cfg, encoding="utf-8").read()
n = len(re.findall(r'^\[preset\.\d+\]$', text, re.M))
keep = ["tests", "tests/fixtures", "tests/fixtures/modules", "tests/fixtures/modules/scenes_uid"]
want = {"tests/fixtures/modules/scenes_uid/uid_ok", "tests/fixtures/modules/scenes_uid/uid_disguise"}
ex = []
for parent in keep:
    for e in sorted(os.listdir(os.path.join(copy, parent))):
        rel = parent + "/" + e
        if rel in keep or rel in want:
            continue
        ex.append(rel + ("/*" if os.path.isdir(os.path.join(copy, rel)) else ""))
ex += ["tools/*", "addons/gdUnit4/*", "modules/*/readme.md"]
m = re.search(r'^\[preset\.\d+\]\n\nname="macos"\n(.*?)(?=^\[preset\.\d+\.options\])', text, re.M | re.S)
assert m, "macos preset not found"
body = m.group(1)
body = re.sub(r'^include_filter="([^"]*)"$', lambda mm: 'include_filter="%s, tests/fixtures/modules/scenes_uid/uid_ok/*, tests/fixtures/modules/scenes_uid/uid_disguise/*"' % mm.group(1), body, flags=re.M)
body = re.sub(r'^exclude_filter="[^"]*"$', 'exclude_filter="%s"' % ", ".join(ex), body, flags=re.M)
body = re.sub(r'^export_path="[^"]*"$', 'export_path=""', body, flags=re.M)
text = text.rstrip("\n") + '\n\n[preset.%d]\n\nname="uidcheck_macos"\n%s[preset.%d.options]\n\nbinary_format/architecture="universal"\n' % (n, body, n)
open(cfg, "w", encoding="utf-8").write(text)
print("preset uidcheck_macos = preset.%d (exclude %d entries)" % (n, len(ex)))
PY
  make_list "$COPY" "$OUT/fixture/uid_list.json" 1 || fail "list_failed"
  export_and_run fixture "$COPY" uidcheck_macos
  R_FX="$(sed -n 's/^EXPORT_UID_CHECK RESULT: \([A-Z]*\).*/\1/p' "$OUT/fixture/result.txt")"
fi
ALL="PASS"
for r in "$R_REAL" "$R_FX"; do [ "$r" = "-" ] || [ "$r" = "PASS" ] || ALL="FAIL"; done
echo "U_MS_18 RESULT: $ALL real=${R_REAL:-FAIL} fixture=${R_FX:-FAIL}"
[ "$ALL" = "PASS" ] && exit 0 || exit 1
