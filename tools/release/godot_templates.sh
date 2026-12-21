#!/bin/bash
# 공식 Godot 4.7.2 내보내기 템플릿 — 이름 · 대조 · 설치 함수(P8-P, ADR-0027 결정 6). 두 도구가 나눠 쓴다:
#   tools/development/build_windows_bench.sh(벤치 빌드 — source) · tools/release/package_release.py(릴리스 포장 — 아래 명령 꼴).
# 네트워크를 쓰지 않는다(내려받기는 build_windows_bench.sh --step fetch만). 내려받은 폴더는 읽기만 한다. 사용자 전역 Godot 폴더를 쓰지 않는다 —
# 설치 자리는 언제나 넘겨받은 격리 HOME 아래다.
#
# 명령 꼴(릴리스 도구용):
#   godot_templates.sh verify  --dir <download 폴더>                      공식 SHA512-SUMS.txt 줄과 SHA-512 대조(매번 다시 계산)
#   godot_templates.sh install --dir <download 폴더> --home <격리 HOME>   대조한 뒤 세 OS 템플릿(GT_RELEASE_SET)을 꺼냄
# 마지막 줄: `GODOT_TEMPLATES RESULT: PASS|FAIL <까닭> sha512=<128자|->`. 종료 0 · 1 · 2(사용법).
GT_TAG="4.7.2-stable"
GT_ENGINE_VERSION="4.7.2.stable.official.ed1daf0bf"
GT_DIR_NAME="4.7.2.stable"                # export_templates/<버전> — 엔진이 찾는 폴더 이름(version.txt 내용과 같아야 한다)
GT_BASE_URL="https://github.com/godotengine/godot/releases/download/$GT_TAG"
GT_TPZ="Godot_v${GT_TAG}_export_templates.tpz"
GT_SUMS="SHA512-SUMS.txt"
GT_RELEASE_SET=(windows_release_x86_64.exe windows_debug_x86_64.exe linux_release.x86_64 linux_debug.x86_64 macos.zip version.txt)

gt_sha512() { if command -v sha512sum >/dev/null 2>&1; then sha512sum "$1" | cut -d' ' -f1; else shasum -a 512 "$1" | cut -d' ' -f1; fi; }
gt_sha256() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
gt_size() { wc -c < "$1" | tr -d ' '; }

# $1 = download 폴더 → GT_OFFICIAL(공식 줄의 SHA-512, 없으면 빈 값)
gt_official_sha512() { GT_OFFICIAL="$(awk -v n="$GT_TPZ" '$2 == n { print $1 }' "$1/$GT_SUMS")"; }

# $1 = 격리 HOME → 엔진이 내보내기 템플릿을 찾는 자리
gt_home_dir() {
  case "$(uname -s)" in
    Darwin) echo "$1/Library/Application Support/Godot/export_templates/$GT_DIR_NAME" ;;
    *) echo "$1/.local/share/godot/export_templates/$GT_DIR_NAME" ;;
  esac
}

# $1 = download 폴더, $2 = 격리 HOME, 나머지 = 꺼낼 파일. 돌려줌 0 · 1 꺼내기 실패(GT_FAILED = 파일) · 2 판 다름. GT_VERSION = version.txt 내용
gt_install() {
  local dl="$1" dest f
  dest="$(gt_home_dir "$2")"
  shift 2
  mkdir -p "$dest"
  GT_FAILED=""
  for f in "$@"; do
    # 이름을 지정해 한 파일씩(-j: 폴더 구조 버림 — 압축 안 경로가 밖으로 나가지 않게) · -o 덮어쓰기
    if ! unzip -o -j -q "$dl/$GT_TPZ" "templates/$f" -d "$dest"; then
      GT_FAILED="$f"
      return 1
    fi
  done
  GT_VERSION="$(tr -d '[:space:]' < "$dest/version.txt")"
  [ "$GT_VERSION" = "$GT_DIR_NAME" ] || return 2
}

gt_main() {
  local cmd="${1:-}" dl="" home="" got="-"
  local usage="usage: godot_templates.sh verify --dir DIR | install --dir DIR --home DIR"
  [ $# -gt 0 ] && shift
  while [ $# -gt 0 ]; do
    case "$1" in
      --dir) dl="${2:-}"; shift 2 || shift ;;
      --home) home="${2:-}"; shift 2 || shift ;;
      *) echo "$usage" >&2; return 2 ;;
    esac
  done
  case "$cmd" in verify) ;; install) [ -n "$home" ] || { echo "$usage" >&2; return 2; } ;; *) echo "$usage" >&2; return 2 ;; esac
  [ -n "$dl" ] || { echo "$usage" >&2; return 2; }
  if [ ! -s "$dl/$GT_TPZ" ] || [ ! -s "$dl/$GT_SUMS" ]; then echo "GODOT_TEMPLATES RESULT: FAIL not_downloaded sha512=-"; return 1; fi
  gt_official_sha512 "$dl"
  [ -n "$GT_OFFICIAL" ] || { echo "GODOT_TEMPLATES RESULT: FAIL checksum_line_missing sha512=-"; return 1; }
  got="$(gt_sha512 "$dl/$GT_TPZ")"
  [ "$got" = "$GT_OFFICIAL" ] || { echo "GODOT_TEMPLATES RESULT: FAIL sha512_mismatch sha512=$got"; return 1; }
  if [ "$cmd" = "install" ]; then
    gt_install "$dl" "$home" "${GT_RELEASE_SET[@]}"
    case $? in
      0) ;;
      1) echo "GODOT_TEMPLATES RESULT: FAIL extract_failed:$GT_FAILED sha512=$got"; return 1 ;;
      *) echo "GODOT_TEMPLATES RESULT: FAIL template_version_mismatch:$GT_VERSION sha512=$got"; return 1 ;;
    esac
  fi
  echo "GODOT_TEMPLATES RESULT: PASS ${cmd} sha512=$got"
}

# source하면 함수만, 직접 부르면 명령 꼴
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  set -u
  gt_main "$@"
  exit $?
fi
