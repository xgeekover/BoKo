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
# 사용: tools/development/build_windows_bench.sh [--step fetch|verify|install|export|all|macos-local|build-info] [--godot <godot 실행 파일>]
#   export 결과 = build/windows_bench/: BoKo_bench.exe · BoKo_bench.pck · override.cfg(시작 씬 = 벤치 실행기 · 사용자 폴더 이름 BoKo_bench — D-134) · run_bench.cmd·.ps1 · run_bench_p5.cmd(P5 계획) ·
#   run_bench_smoke.cmd · run_bench_p7.cmd · run_bench_soak.cmd · run_bench_compat.cmd(P7 계획 — PERFORMANCE_PLAN §2.4, P7-K) ·
#   읽어주세요.txt · build_info.json + 이것을 묶은 BoKo_bench_windows_<커밋>.zip(사용자에게 건넬 파일 하나).
#   macos-local(선택) = 이 Mac에서 돌릴 벤치 빌드 build/macos_bench_local/(M4 측정용 — 판정 불가 꼬리표): BoKo_bench · BoKo_bench.pck ·
#   override.cfg · run_bench.sh · run_matrix.sh · **build_info.json**(Phase 2 수정 라운드 B-08 — export와 같은 형식).
#   build_info.json(커밋 · git_dirty(추적 파일 변경) · git_untracked · 파일별 크기·SHA-256)은 **벤치 실행기가 실행 파일 옆에서 직접 읽어**
#   결과 `build`(source "build_info.json", pck_sha256)에 싣는다 — 측정자가 커밋·dirty를 손으로 넘기지 않는다(MC-6).
#   build-info(시험·점검용) = --out-dir <폴더>의 BoKo_bench* · override.cfg · run_bench.* · run_matrix.sh를 적은 build_info.json만 쓴다
#   [--preset <이름>](기본 bench_macos). 템플릿·내려받기 필요 없음.
#   check-log(시험·점검용) = --log <내보내기 로그> 하나를 export·macos-local과 같은 규칙(check_export_log)으로 본다 — 오류 줄이면 FAIL,
#   아니면 PASS + 알려진 무해 줄 수(`export_log_ok benign=<n>`). P2-M N-M-03: 전에는 macos-local이 오류 줄을 보지 않고 무해 줄 수를 0으로 적었다.
#   기본 --step all. 게임은 오프라인 그대로다 — 내려받기는 이 빌드 도구만 한다(D-050). 네트워크는 1)에서만 쓴다.
#   macOS·Linux용(bash·curl·unzip·shasum 또는 sha*sum). Windows 기기에서 실행하는 방법 = docs/release/perf/WINDOWS_BENCH_HOWTO.md
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
STEP="all"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
INFO_DIR=""; INFO_PRESET="bench_macos"; CHECK_LOG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --step) STEP="$2"; shift 2 ;;
    --godot) GODOT_BIN="$2"; shift 2 ;;
    --out-dir) INFO_DIR="$2"; shift 2 ;;
    --preset) INFO_PRESET="$2"; shift 2 ;;
    --log) CHECK_LOG="$2"; shift 2 ;;
    *) echo "usage: build_windows_bench.sh [--step fetch|verify|install|export|all|macos-local|build-info|check-log] [--godot BIN] [--out-dir DIR --preset P] [--log FILE]" >&2; exit 2 ;;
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
BENCH_SCENE="res://tests/performance/bench/bench_runner.tscn"
MAC_DIR="$REPO/build/macos_bench_local"
# 공식 릴리스 템플릿은 명령줄 씬 경로·--main-pack·--path를 거부한다(disable_path_overrides — P2-C 실측, PHASE2_NOTES_C N-C03).
# 그래서 시작 씬을 실행 파일 옆 override.cfg로 정한다(엔진이 실행 파일 폴더의 override.cfg를 프로젝트 설정 위에 덮는다 — 실측 확인).
# 사용자 폴더도 여기서 가른다(D-134 Q-K-1): 제품 = project.godot custom_user_dir_name "BoKo", 벤치 빌드 = "BoKo_bench" — 아이 저장 폴더를 건드리지 않는다.
write_override() {  # $1 = 폴더
  printf '; BoKo bench build only - start scene = bench runner (PERFORMANCE_PLAN 7). Without --bench=... it hands off to the game.\n; User data folder = BoKo_bench (the game uses BoKo) so bench runs never touch the real save.\n[application]\n\nrun/main_scene="%s"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="BoKo_bench"\n' \
    "$BENCH_SCENE" > "$1/override.cfg"
}
# build_info.json 쓰기(export·macos-local·build-info 공용 — B-08). $1 = 폴더, $2 = 프리셋, $3 = godot 버전 줄, $4 = 알려진 무해 줄 수,
# 나머지 = 적을 파일들. 커밋·dirty는 이 저장소 git에서 지금 읽는다(손으로 넘기지 않는다).
write_build_info() {
  local dir="$1" preset="$2" godot="$3" benign="$4"
  shift 4
  {
    echo "{"
    echo " \"format\": \"boko.windows_bench_build\","
    echo " \"preset\": \"$preset\","
    echo " \"godot\": \"$godot\","
    echo " \"template\": \"$TPZ\","
    echo " \"template_sha256\": \"$([ -f "$VERIFY_JSON" ] && sed -n 's/.*"sha256_computed": "\([0-9a-f]*\)".*/\1/p' "$VERIFY_JSON")\","
    echo " \"git_commit\": \"$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo nogit)\","
    # git_dirty = 추적 파일 변경(커밋과 다른 내용). 추적 안 되는 파일은 따로 이름만(예: --import가 만든 남의 .uid) — 숨기지 않는다
    echo " \"git_dirty\": $([ -n "$(git -C "$REPO" status --porcelain --untracked-files=no 2>/dev/null)" ] && echo true || echo false),"
    echo " \"git_untracked\": [$(git -C "$REPO" ls-files --others --exclude-standard 2>/dev/null | sed 's/.*/"&"/' | paste -sd, -)],"
    echo " \"built_at_utc\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
    echo " \"export_log_known_harmless_lines\": $benign,"
    echo " \"files\": ["
    local first=1 f
    for f in "$@"; do
      [ $first -eq 1 ] || echo "  ,"
      first=0
      echo "  {\"name\": \"$(basename "$f")\", \"size_bytes\": $(size_of "$f"), \"sha256\": \"$(sha256_of "$f")\"}"
    done
    echo " ]"
    echo "}"
  } > "$dir/build_info.json"
}

# 내보내기 로그 검사(export·macos-local·check-log 공용 — N-M-03). 오류 줄(ERROR: · SCRIPT ERROR · Parse Error)이 있으면 FAIL로 끝낸다.
# 알려진 무해 줄 하나만 따로 센다: 옵션이 비어 있는 **릴리스** 프리셋(preset.0~2 — 이 스크립트 소유 밖, P8)의
# `Cannot get keys from nonexistent section "preset.N.options"`(빈 섹션은 ConfigFile에서 사라진다 — 내보내기 결과와 무관).
# $1 = 로그 파일, $2 = 표시용 이름(build/… 상대). 통과하면 BENIGN = 무해 줄 수.
BENIGN_RE='Cannot get keys from nonexistent section "preset\.[012]\.options"'
check_export_log() {
  local log="$1" label="$2"
  [ -f "$log" ] || finish FAIL "export_log_missing:$label"
  BENIGN="$(grep -cE "$BENIGN_RE" "$log")"
  if grep -E "ERROR:|SCRIPT ERROR|Parse Error" "$log" | grep -vE "$BENIGN_RE" | grep -q .; then
    say "export: log has error lines — see $label"
    grep -E "ERROR:|SCRIPT ERROR|Parse Error" "$log" | grep -vE "$BENIGN_RE" | head -n 20
    finish FAIL "export_log_errors"
  fi
  [ "$BENIGN" -gt 0 ] && say "export: $BENIGN known harmless line(s) about empty release-preset options (preset.0-2, owner P8) — $label"
  return 0
}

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
  rm -f "$OUT_DIR/BoKo_bench.exe" "$OUT_DIR/BoKo_bench.pck" "$OUT_DIR/BoKo_bench.console.exe" "$OUT_DIR/run_bench.ps1" "$OUT_DIR/run_bench.cmd" "$OUT_DIR/run_bench_p5.cmd" "$OUT_DIR/build_info.json" "$OUT_DIR/override.cfg"
  rm -f "$OUT_DIR/run_bench_smoke.cmd" "$OUT_DIR/run_bench_p7.cmd" "$OUT_DIR/run_bench_soak.cmd" "$OUT_DIR/run_bench_compat.cmd"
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
  # 오류 줄 검사 + 알려진 무해 줄 셈(check_export_log — macos-local과 같은 규칙)
  check_export_log "$OUT_DIR/export.log" "build/windows_bench/export.log"
  local benign="$BENIGN"
  # 사용자 실행 도구(tests/performance/launcher/)를 실행 파일 옆에 — Windows 줄 끝(CRLF)으로 바꿔 둔다. .ps1의 UTF-8 BOM은 그대로
  local launcher="$REPO/tests/performance/launcher"
  for f in run_bench.ps1 run_bench.cmd run_bench_p5.cmd run_bench_smoke.cmd run_bench_p7.cmd run_bench_soak.cmd run_bench_compat.cmd; do
    [ -f "$launcher/$f" ] || finish FAIL "launcher_missing:$f"
    perl -pe 's/\r?\n/\r\n/' "$launcher/$f" > "$OUT_DIR/$f"
  done
  write_override "$OUT_DIR"
  printf '\xef\xbb\xbf' > "$OUT_DIR/읽어주세요.txt"
  perl -pe 's/\r?\n/\r\n/' >> "$OUT_DIR/읽어주세요.txt" <<'TXT'
BoKo 성능 측정용 프로그램 (Windows) — Phase 7

순서(개발자가 부탁한 것만 하세요):
1. run_bench_smoke.cmd 를 두 번 클릭하세요(약 10~15분 — 짧은 연기 시험).
   ("Windows의 PC 보호" 창이 뜨면: "추가 정보" → "실행")
   화면이 여러 번 바뀝니다(메뉴 · 섬 · 블록 코딩 화면 · 지도). 마우스와 키보드를 만지지 말고 기다려 주세요.
   BoKo 게임이 켜져 있으면 먼저 닫아 주세요.
2. 끝나면 검은 창 맨 아래에 RD_RESULT: 로 시작하는 줄이 나옵니다. 그 줄 끝이 check=ok 가 아니면 멈추고 개발자에게 알려 주세요.
3. run_bench_p7.cmd 를 두 번 클릭하세요(약 3~4시간 — 본 측정). 그동안 컴퓨터를 쓰지 말고 전원선을 꽂아 두세요.
4. (부탁받은 때만) run_bench_soak.cmd — 약 2시간 10분. 시작 전에 절전 · 화면 보호기 · 화면 잠금을 끄고 Windows 업데이트를 잠시 멈춰 주세요.
   (부탁받은 때만) run_bench_compat.cmd — 약 20분.
5. 결과는 results 폴더 안에 <날짜>_<기기>_P7_<계획>_<커밋>.zip 으로 생깁니다(같은 이름의 폴더도). 이 zip 파일을 개발자에게 보내 주세요.

옛 측정(개발자가 따로 부탁할 때만): run_bench.cmd(약 80분) · run_bench_p5.cmd(약 40분) — 결과 results\BoKo_bench_results_....zip

이 프로그램은 인터넷에 연결하지 않고, 아이의 저장 파일(%APPDATA%\BoKo)을 건드리지 않습니다(벤치는 이름이 다른 BoKo_bench 폴더를 씁니다).
측정용 사용자 폴더는 이 폴더 안 bench_home 에 잠깐 만들었다가 끝나면 지웁니다.
자세한 안내: 저장소의 docs/release/perf/WINDOWS_BENCH_HOWTO.md · docs/release/perf/RD_SESSION_GUIDE.md
TXT
  local files=()
  for f in "$OUT_DIR"/BoKo_bench.exe "$OUT_DIR"/BoKo_bench.pck "$OUT_DIR"/BoKo_bench.console.exe "$OUT_DIR"/override.cfg \
      "$OUT_DIR"/run_bench.ps1 "$OUT_DIR"/run_bench.cmd "$OUT_DIR"/run_bench_p5.cmd "$OUT_DIR"/run_bench_smoke.cmd "$OUT_DIR"/run_bench_p7.cmd \
      "$OUT_DIR"/run_bench_soak.cmd "$OUT_DIR"/run_bench_compat.cmd "$OUT_DIR"/읽어주세요.txt; do
    [ -f "$f" ] && files+=("$f")
  done
  write_build_info "$OUT_DIR" "$PRESET" "$v" "$benign" "${files[@]}"
  for f in "${files[@]}"; do say "built: $(basename "$f") $(size_of "$f") bytes"; done
  # 사용자에게 건넬 zip 하나(폴더 BoKo_bench/ 아래 전부 + build_info.json). 파이썬 표준 라이브러리만(python3 -I)
  local commit
  commit="$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo nogit)"
  ZIP="$OUT_DIR/BoKo_bench_windows_$commit.zip"
  rm -f "$OUT_DIR"/BoKo_bench_windows_*.zip
  python3 -I - "$ZIP" "${files[@]}" "$OUT_DIR/build_info.json" <<'PY' || finish FAIL "zip_failed"
import os, sys, zipfile
out = sys.argv[1]
with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for p in sys.argv[2:]:
        z.write(p, arcname="BoKo_bench/" + os.path.basename(p))
PY
  say "package: $(basename "$ZIP") $(size_of "$ZIP") bytes sha256=$(sha256_of "$ZIP")"
}

# 선택: 이 Mac에서 돌리는 벤치 빌드(M4 측정용 — 판정은 언제나 "판정 불가(실측 M4)"). 같은 공식 템플릿의 macOS **릴리스** 실행 파일 +
# `--export-pack bench_macos`로 만든 PCK + override.cfg + run_bench.sh. 앱 번들·서명·공증 없음(로컬 실행만 — 배포용 아님, P8).
step_macos_local() {
  [ "$(uname -s)" = "Darwin" ] || finish FAIL "macos_local_needs_macos"
  [ -f "$VERIFY_JSON" ] && grep -q '"sha512_match": true' "$VERIFY_JSON" || finish FAIL "not_verified(run --step verify)"
  local tmp="$ROOT/macos_extract"
  mkdir -p "$tmp" "$MAC_DIR"
  rm -f "$MAC_DIR/BoKo_bench" "$MAC_DIR/BoKo_bench.pck" "$MAC_DIR/override.cfg" "$MAC_DIR/run_bench.sh" "$MAC_DIR/run_matrix.sh" \
    "$MAC_DIR/build_info.json"
  unzip -o -j -q "$DL/$TPZ" "templates/macos.zip" -d "$tmp" || finish FAIL "extract_failed:macos.zip"
  unzip -o -j -q "$tmp/macos.zip" "macos_template.app/Contents/MacOS/godot_macos_release.universal" -d "$tmp" \
    || finish FAIL "extract_failed:godot_macos_release.universal"
  cp "$tmp/godot_macos_release.universal" "$MAC_DIR/BoKo_bench"
  chmod +x "$MAC_DIR/BoKo_bench"
  local env_iso=(env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config")
  "${env_iso[@]}" "$TO" 600 "$GODOT_BIN" --headless --path "$REPO" --import < /dev/null > "$MAC_DIR/import.log" 2>&1
  "${env_iso[@]}" "$TO" 600 "$GODOT_BIN" --headless --path "$REPO" --export-pack bench_macos "$MAC_DIR/BoKo_bench.pck" < /dev/null \
    > "$MAC_DIR/export.log" 2>&1 || finish FAIL "export_pack_failed"
  [ -s "$MAC_DIR/BoKo_bench.pck" ] || finish FAIL "pck_missing"
  # 오류 줄 검사 + 알려진 무해 줄 셈(export와 같은 규칙 — N-M-03)
  check_export_log "$MAC_DIR/export.log" "build/macos_bench_local/export.log"
  local benign="$BENIGN"
  write_override "$MAC_DIR"
  for f in run_bench.sh run_matrix.sh; do
    cp "$REPO/tests/performance/launcher/$f" "$MAC_DIR/$f"
    chmod +x "$MAC_DIR/$f"
  done
  local v
  v="$(HOME="$ISO_HOME" "$TO" 30 "$GODOT_BIN" --version < /dev/null 2>/dev/null | tail -n 1 | tr -d '[:space:]')"
  write_build_info "$MAC_DIR" "bench_macos" "$v" "$benign" "$MAC_DIR/BoKo_bench" "$MAC_DIR/BoKo_bench.pck" "$MAC_DIR/override.cfg" \
    "$MAC_DIR/run_bench.sh" "$MAC_DIR/run_matrix.sh"
  say "macos-local: build/macos_bench_local/BoKo_bench ($(size_of "$MAC_DIR/BoKo_bench") bytes) + BoKo_bench.pck ($(size_of "$MAC_DIR/BoKo_bench.pck") bytes)"
  say "macos-local: build_info.json commit=$(sed -n 's/.*"git_commit": "\([^"]*\)".*/\1/p' "$MAC_DIR/build_info.json") dirty=$(sed -n 's/.*"git_dirty": \([a-z]*\),.*/\1/p' "$MAC_DIR/build_info.json")"
  say "macos-local: run e.g. build/macos_bench_local/run_matrix.sh --exe build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev"
  say "macos-local: W1 short transition cycle (BENCH-05 x5, P4): add --plan p4 — then python3 -I tools/performance/judge_perf.py pt01 <session>"
  say "macos-local: P5 four worlds + rehearsal, discover/boot, world map (BENCH-05/08/03): add --plan p5 — then python3 -I tools/performance/p5_tables.py <session> --out <dir>"
}

# 시험·점검용: --out-dir의 벤치 빌드 파일을 적은 build_info.json만(템플릿 필요 없음)
step_build_info() {
  [ -n "$INFO_DIR" ] && [ -d "$INFO_DIR" ] || finish FAIL "build_info_needs_out_dir"
  local files=() f
  for f in "$INFO_DIR"/BoKo_bench* "$INFO_DIR"/override.cfg "$INFO_DIR"/run_bench.* "$INFO_DIR"/run_matrix.sh; do
    [ -f "$f" ] && files+=("$f")
  done
  [ ${#files[@]} -gt 0 ] || finish FAIL "no_bench_files_in_out_dir"
  local v
  v="$("$TO" 30 "$GODOT_BIN" --version < /dev/null 2>/dev/null | tail -n 1 | tr -d '[:space:]')"
  write_build_info "$INFO_DIR" "$INFO_PRESET" "$v" 0 "${files[@]}"
  say "build-info: ${#files[@]} file(s) → $(basename "$INFO_DIR")/build_info.json"
}

# 시험·점검용: 내보내기 로그 하나를 export·macos-local과 같은 규칙으로(템플릿 필요 없음)
step_check_log() {
  [ -n "$CHECK_LOG" ] || finish FAIL "check_log_needs_log"
  check_export_log "$CHECK_LOG" "$(basename "$CHECK_LOG")"
}

case "$STEP" in
  check-log) step_check_log; finish PASS "export_log_ok benign=$BENIGN" ;;
  fetch) step_fetch; finish PASS "fetched" ;;
  verify) step_verify; finish PASS "verified" ;;
  install) step_install; finish PASS "installed" ;;
  export) step_export; finish PASS "exported" ;;
  macos-local) step_macos_local; finish PASS "macos_local_ready" ;;
  build-info) step_build_info; finish PASS "build_info_written" ;;
  all) step_fetch; step_verify; step_install; step_export; finish PASS "exported" ;;
  *) echo "unknown step: $STEP" >&2; exit 2 ;;
esac
