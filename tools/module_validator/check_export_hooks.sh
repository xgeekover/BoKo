#!/bin/bash
# RA-03 실측 — 내보낸 **릴리스** 빌드(PCK — 모듈 스크립트 원문 없음)에서 첫 월드 오프닝 컷신 훅이 실제 훅으로 도는가(P4-FS · Queen D-086 ·
# MODULE_SYSTEM §3.6.1). U-MS-18(tools/development/check_export_uids.sh — P4-I2)과 같은 길: 실제 릴리스 프리셋 `macos`로 `--export-pack` →
# 공식 macOS 릴리스 템플릿 실행 파일 + PCK + override.cfg(`[autoload]` = check_export_hooks.gd 절대 경로 · `[boko_hook_check]` = 결과 경로) →
# 진짜 릴리스 부팅(main.tscn) 뒤 점검 스크립트가 GameManager로 첫 섬에 들어가 HookHost를 지켜본다. 격리 HOME, --headless.
# 사용: tools/module_validator/check_export_hooks.sh [--out <폴더>(기본 build/hook_check)] [--project <내보낼 프로젝트 폴더>(기본 저장소 —
#        고치기 전 트리와 대조하려면 그 사본)] [--godot <godot 편집기 실행 파일>]
# 전제: tools/development/build_windows_bench.sh --step fetch && --step verify(공식 템플릿 tpz — 격리 폴더 build/godot_templates/).
# 끝 줄: `EXPORT_HOOK_CHECK RESULT: PASS|FAIL …`(종료 0|1). macOS 전용. 네트워크를 쓰지 않는다. 개발 도구 — 내보내기에 들어가지 않는다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
OUT="$REPO/build/hook_check"
PROJECT="$REPO"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    --godot) GODOT_BIN="$2"; shift 2 ;;
    *) echo "usage: check_export_hooks.sh [--out DIR] [--project DIR] [--godot BIN]" >&2; exit 2 ;;
  esac
done
[ "$(uname -s)" = "Darwin" ] || { echo "EXPORT_HOOK_CHECK RESULT: FAIL reason=needs_macos"; exit 1; }
TAG="4.7.2-stable"
ROOT="$REPO/build/godot_templates/$TAG"
TPZ="$ROOT/download/Godot_v${TAG}_export_templates.tpz"
ISO_HOME="$REPO/build/godot_templates/home"
TO="$REPO/tools/ci/to"
CHECKER="$HERE/check_export_hooks.gd"
fail() { echo "EXPORT_HOOK_CHECK RESULT: FAIL reason=$1"; exit 1; }
[ -f "$ROOT/verify.json" ] && grep -q '"sha512_match": true' "$ROOT/verify.json" || fail "template_not_verified(run build_windows_bench.sh --step fetch, --step verify)"
TMPL="$ROOT/macos_extract/godot_macos_release.universal"
if [ ! -x "$TMPL" ]; then
  mkdir -p "$ROOT/macos_extract"
  unzip -o -j -q "$TPZ" "templates/macos.zip" -d "$ROOT/macos_extract" || fail "extract_failed:macos.zip"
  unzip -o -j -q "$ROOT/macos_extract/macos.zip" "macos_template.app/Contents/MacOS/godot_macos_release.universal" -d "$ROOT/macos_extract" \
    || fail "extract_failed:godot_macos_release.universal"
  chmod +x "$TMPL"
fi
mkdir -p "$OUT" "$ISO_HOME/.local/share" "$ISO_HOME/.config"
OUT="$(cd "$OUT" && pwd)"
PROJECT="$(cd "$PROJECT" && pwd)"
env_iso=(env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config")
rm -f "$OUT/BoKo" "$OUT/BoKo.pck" "$OUT/override.cfg" "$OUT/hook_check.json"
echo "[hook_check] --import"
"${env_iso[@]}" "$TO" 900 "$GODOT_BIN" --headless --path "$PROJECT" --import < /dev/null > "$OUT/import.log" 2>&1
echo "[hook_check] --export-pack macos"
"${env_iso[@]}" "$TO" 900 "$GODOT_BIN" --headless --path "$PROJECT" --export-pack macos "$OUT/BoKo.pck" < /dev/null > "$OUT/export.log" 2>&1 \
  || fail "export_failed(see export.log)"
[ -s "$OUT/BoKo.pck" ] || fail "pck_missing"
cp "$TMPL" "$OUT/BoKo"
chmod +x "$OUT/BoKo"
printf '; RA-03 check only (tools/module_validator/check_export_hooks.sh) - not a game build\n[autoload]\n\nExportHookCheck="*%s"\n\n[boko_hook_check]\n\nout="%s"\nboot_wait_s=60\nobserve_s=8\n' \
  "$CHECKER" "$OUT/hook_check.json" > "$OUT/override.cfg"
HOME_RUN="$OUT/home"
rm -rf "$HOME_RUN"
mkdir -p "$HOME_RUN/.local/share" "$HOME_RUN/.config"
echo "[hook_check] run official macOS release template + PCK (headless, isolated HOME)"
env HOME="$HOME_RUN" XDG_DATA_HOME="$HOME_RUN/.local/share" XDG_CONFIG_HOME="$HOME_RUN/.config" "$TO" 180 "$OUT/BoKo" --headless \
  < /dev/null > "$OUT/run.log" 2>&1
echo "[hook_check] exit=$?"
LINE="$(grep '^EXPORT_HOOK_CHECK RESULT:' "$OUT/run.log" | tail -n 1)"
[ -n "$LINE" ] || LINE="EXPORT_HOOK_CHECK RESULT: FAIL reason=no_result_line(see run.log)"
echo "$LINE"
case "$LINE" in *"RESULT: PASS"*) exit 0 ;; *) exit 1 ;; esac
