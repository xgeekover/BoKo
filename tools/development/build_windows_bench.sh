#!/bin/bash
# BoKo Windows x86_64 측정(벤치) 빌드 만들기 — Phase 2 사용자 결정 D-050(기준 저사양 PC = Windows), PERFORMANCE_PLAN §2.2·§7,
# ARCHITECTURE §10.2(프리셋 bench_windows = 릴리스 템플릿 + custom_features="bench" + tests/performance/* 포함).
#
# 하는 일(단계 — 앞 단계가 실패하면 멈춘다):
#   1) fetch   공식 Godot 4.7.2 내보내기 템플릿(godotengine 공식 GitHub 릴리스 4.7.2-stable)과 공식 체크섬 파일 SHA512-SUMS.txt를
#              격리 폴더 build/godot_templates/4.7.2-stable/download/ 에 내려받는다(이미 있으면 다시 받지 않는다 — 크기 약 1.2 GB).
#   2) verify  공식 SHA512-SUMS.txt의 그 파일 줄과 SHA-512를 대조한다(다르면 FAIL — 템플릿을 쓰지 않는다). SHA-256도 계산해 기록한다.
#              결과 = build/godot_templates/4.7.2-stable/verify.json
#   3) install 필요한 파일만(windows_release_x86_64.exe · windows_debug_x86_64.exe · version.txt) 이름을 지정해 꺼내
#              **격리 HOME**(build/godot_templates/home/) 아래 Godot 템플릿 자리에 둔다. 사용자 전역 Godot 폴더는 읽지도 쓰지도 않는다.
#   4) export  격리 HOME으로 `godot --headless --path <repo> --export-release bench_windows build/windows_bench/BoKo_bench.exe`
#              (외부 시간 제한 tools/ci/to). 앞서 같은 HOME에서 `--import`를 한 번 한다(가져오기 전에는 class_name이 풀리지 않는다 — BRIEF §8).
#   5) report  만든 파일 이름·크기·SHA-256 → build/windows_bench/build_info.json, 마지막 줄 표식
#              `WINDOWS_BENCH_BUILD RESULT: PASS|FAIL <이유>`
#
# 사용: tools/development/build_windows_bench.sh [--step fetch|verify|install|export|all] [--godot <godot 실행 파일>]
#   기본 --step all. 게임은 오프라인 그대로다 — 내려받기는 이 빌드 도구만 한다(D-050). 네트워크는 1)에서만 쓴다.
#   macOS·Linux용(bash·curl·unzip·shasum 또는 sha*sum). Windows 기기에서 실행하는 방법 = docs/release/perf/WINDOWS_BENCH_HOWTO.md
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
STEP="all"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
while [ $# -gt 0 ]; do
  case "$1" in
    --step) STEP="$2"; shift 2 ;;
    --godot) GODOT_BIN="$2"; shift 2 ;;
    *) echo "usage: build_windows_bench.sh [--step fetch|verify|install|export|all] [--godot BIN]" >&2; exit 2 ;;
  esac
done

TAG="4.7.2-stable"
ENGINE_VERSION="4.7.2.stable.official.ed1daf0bf"
TEMPLATE_DIR_NAME="4.7.2.stable"          # export_templates/<버전> — 엔진이 찾는 폴더 이름(version.txt 내용과 같아야 한다)
BASE_URL="https://github.com/godotengine/godot/releases/download/$TAG"
TPZ="Godot_v${TAG}_export_templates.tpz"
SUMS="SHA512-SUMS.txt"
ROOT="$REPO/build/godot_templates/$TAG"
DL="$ROOT/download"
VERIFY_JSON="$ROOT/verify.json"
ISO_HOME="$REPO/build/godot_templates/home"
OUT_DIR="$REPO/build/windows_bench"
OUT_EXE="$OUT_DIR/BoKo_bench.exe"
PRESET="bench_windows"
TO="$REPO/tools/ci/to"
NEEDED=("windows_release_x86_64.exe" "windows_debug_x86_64.exe" "version.txt")

say() { echo "[windows_bench] $*"; }
finish() {  # $1 = PASS|FAIL, $2 = 이유
  echo "WINDOWS_BENCH_BUILD RESULT: $1 $2"
  [ "$1" = "PASS" ] && exit 0 || exit 1
}
sha512_of() { if command -v sha512sum >/dev/null 2>&1; then sha512sum "$1" | cut -d' ' -f1; else shasum -a 512 "$1" | cut -d' ' -f1; fi; }
sha256_of() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
size_of() { wc -c < "$1" | tr -d ' '; }
template_home_dir() {  # 엔진이 내보내기 템플릿을 찾는 자리(격리 HOME 기준)
  case "$(uname -s)" in
    Darwin) echo "$ISO_HOME/Library/Application Support/Godot/export_templates/$TEMPLATE_DIR_NAME" ;;
    *) echo "$ISO_HOME/.local/share/godot/export_templates/$TEMPLATE_DIR_NAME" ;;
  esac
}

step_fetch() {
  mkdir -p "$DL"
  for f in "$SUMS" "$TPZ"; do
    if [ -s "$DL/$f" ] && [ ! -e "$DL/$f.part" ]; then
      say "fetch: $f already present ($(size_of "$DL/$f") bytes) — not downloading again"
      continue
    fi
    say "fetch: $BASE_URL/$f"
    # -f: HTTP 오류면 실패 · -L: GitHub 릴리스 자산 리디렉션 따라가기 · 이어받기(-C -) · 사용자 정보·인증 머리 없음
    if ! curl -fL --retry 3 --connect-timeout 30 -C - -o "$DL/$f.part" "$BASE_URL/$f"; then
      finish FAIL "download_failed:$f"
    fi
    mv "$DL/$f.part" "$DL/$f"
  done
}

step_verify() {
  [ -s "$DL/$TPZ" ] && [ -s "$DL/$SUMS" ] || finish FAIL "not_downloaded(run --step fetch)"
  local official
  official="$(awk -v n="$TPZ" '$2 == n { print $1 }' "$DL/$SUMS")"
  [ -n "$official" ] || finish FAIL "checksum_line_missing:$TPZ in $SUMS"
  say "verify: computing SHA-512 / SHA-256 of $TPZ ($(size_of "$DL/$TPZ") bytes)"
  local got512 got256 sums256
  got512="$(sha512_of "$DL/$TPZ")"
  got256="$(sha256_of "$DL/$TPZ")"
  sums256="$(sha256_of "$DL/$SUMS")"
  local match="false"
  [ "$got512" = "$official" ] && match="true"
  cat > "$VERIFY_JSON" <<EOF
{
 "format": "boko.template_verification",
 "source": "$BASE_URL/$TPZ",
 "checksum_source": "$BASE_URL/$SUMS",
 "checksum_file_sha256": "$sums256",
 "file": "$TPZ",
 "size_bytes": $(size_of "$DL/$TPZ"),
 "sha512_official": "$official",
 "sha512_computed": "$got512",
 "sha512_match": $match,
 "sha256_computed": "$got256",
 "note": "the official release publishes SHA-512 sums only (SHA512-SUMS.txt); SHA-256 is computed here for the record",
 "verified_at_utc": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  say "verify: sha512 official=${official:0:16}… computed=${got512:0:16}… match=$match · sha256=$got256"
  [ "$match" = "true" ] || finish FAIL "sha512_mismatch"
}

step_install() {
  [ -f "$VERIFY_JSON" ] && grep -q '"sha512_match": true' "$VERIFY_JSON" || finish FAIL "not_verified(run --step verify)"
  local dest
  dest="$(template_home_dir)"
  mkdir -p "$dest"
  for f in "${NEEDED[@]}"; do
    # 이름을 지정해 한 파일씩(-j: 폴더 구조 버림 — 압축 안 경로가 밖으로 나가지 않게) · -o 덮어쓰기
    if ! unzip -o -j -q "$DL/$TPZ" "templates/$f" -d "$dest"; then
      finish FAIL "extract_failed:$f"
    fi
  done
  local ver
  ver="$(tr -d '[:space:]' < "$dest/version.txt")"
  say "install: $(ls "$dest" | tr '\n' ' ')(version.txt = $ver) → isolated HOME"
  [ "$ver" = "$TEMPLATE_DIR_NAME" ] || finish FAIL "template_version_mismatch:$ver"
}

step_export() {
  local dest
  dest="$(template_home_dir)"
  [ -f "$dest/windows_release_x86_64.exe" ] || finish FAIL "template_not_installed(run --step install)"
  local v
  v="$(HOME="$ISO_HOME" "$TO" 30 "$GODOT_BIN" --version < /dev/null 2>/dev/null | tail -n 1 | tr -d '[:space:]')"
  [ "$v" = "$ENGINE_VERSION" ] || finish FAIL "engine_version_mismatch:$v"
  grep -q "^name=\"$PRESET\"" "$REPO/export_presets.cfg" || finish FAIL "preset_missing:$PRESET"
  mkdir -p "$OUT_DIR" "$ISO_HOME/.local/share" "$ISO_HOME/.config"
  rm -f "$OUT_DIR/BoKo_bench.exe" "$OUT_DIR/BoKo_bench.pck" "$OUT_DIR/BoKo_bench.console.exe"
  local env_iso=(env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config")
  say "export: --import (isolated HOME)"
  "${env_iso[@]}" "$TO" 600 "$GODOT_BIN" --headless --path "$REPO" --import < /dev/null > "$OUT_DIR/import.log" 2>&1
  say "export: --export-release $PRESET → build/windows_bench/BoKo_bench.exe"
  "${env_iso[@]}" "$TO" 600 "$GODOT_BIN" --headless --path "$REPO" --export-release "$PRESET" "$OUT_EXE" < /dev/null \
    > "$OUT_DIR/export.log" 2>&1
  local code=$?
  say "export: exit=$code (log: build/windows_bench/export.log)"
  [ $code -eq 0 ] || finish FAIL "export_exit_$code"
  [ -s "$OUT_EXE" ] || finish FAIL "exe_missing"
  # PE 머리('MZ') 확인 — 다른 플랫폼 템플릿이 잘못 들어가지 않았는지
  [ "$(head -c 2 "$OUT_EXE")" = "MZ" ] || finish FAIL "not_a_windows_executable"
  if grep -E "ERROR:|SCRIPT ERROR|Parse Error" "$OUT_DIR/export.log" >/dev/null; then
    say "export: log has error lines — see build/windows_bench/export.log"
    grep -E "ERROR:|SCRIPT ERROR|Parse Error" "$OUT_DIR/export.log" | head -n 20
    finish FAIL "export_log_errors"
  fi
  local files=()
  for f in "$OUT_DIR"/BoKo_bench*; do files+=("$f"); done
  {
    echo "{"
    echo " \"format\": \"boko.windows_bench_build\","
    echo " \"preset\": \"$PRESET\","
    echo " \"godot\": \"$v\","
    echo " \"template\": \"$TPZ\","
    echo " \"template_sha256\": \"$(sed -n 's/.*"sha256_computed": "\([0-9a-f]*\)".*/\1/p' "$VERIFY_JSON")\","
    echo " \"git_commit\": \"$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo nogit)\","
    echo " \"git_dirty\": $([ -n "$(git -C "$REPO" status --porcelain 2>/dev/null)" ] && echo true || echo false),"
    echo " \"built_at_utc\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
    echo " \"files\": ["
    local first=1
    for f in "${files[@]}"; do
      [ $first -eq 1 ] || echo "  ,"
      first=0
      echo "  {\"name\": \"$(basename "$f")\", \"size_bytes\": $(size_of "$f"), \"sha256\": \"$(sha256_of "$f")\"}"
    done
    echo " ]"
    echo "}"
  } > "$OUT_DIR/build_info.json"
  for f in "${files[@]}"; do say "built: $(basename "$f") $(size_of "$f") bytes"; done
}

case "$STEP" in
  fetch) step_fetch; finish PASS "fetched" ;;
  verify) step_verify; finish PASS "verified" ;;
  install) step_install; finish PASS "installed" ;;
  export) step_export; finish PASS "exported" ;;
  all) step_fetch; step_verify; step_install; step_export; finish PASS "exported" ;;
  *) echo "unknown step: $STEP" >&2; exit 2 ;;
esac
