#!/bin/bash
# 내보낸 PCK에 대장(assets/THIRD_PARTY.md)의 라이선스 글이 **실제로** 들어갔는지 센다 — P6-F3 BUG-0084(리뷰 RA-04·RA-05 실측과 같은 길).
# 정적 검사(asset_check.gd LICENSE_NOT_EXPORTED — include_filter 맞춤)를 실제 내보내기로 확인하는 개발 도구다. CI 단계가 아니다(내보내기 ~1분).
#
# 하는 일(앞 단계가 실패하면 멈춘다):
#   1) export  격리 HOME(tools/ci/g)으로 `godot --headless --path <저장소> --export-pack <프리셋> <out>/BoKo.pck`(기본 linux — export_presets.cfg 그대로)
#   2) list    내보내기 로그의 "Storing File" 줄 → <out>/files.txt(경로 목록). 파일 수 · `.txt` 목록
#   3) probe   빈 프로젝트(<out>/probe/)에서 그 PCK를 ProjectSettings.load_resource_pack으로 붙이고, 대장 서드파티 표의 `.txt` 행마다
#              res:// 경로로 읽어 저장소 파일과 SHA-256을 견준다(게임이 설정 ℹ 정보 탭에서 읽는 길과 같은 FileAccess) + 글꼴 OFL 글에
#              "SIL OPEN FONT LICENSE" 문장이 있는지.
# 끝 줄: `EXPORT_LICENSE_CHECK RESULT: PASS|FAIL preset=<p> files=<n> txt=<k> licenses=<맞음>/<대장 .txt 행>`
# 사용: tools/development/asset_check_export.sh [--preset linux|windows|macos|…] [--out <폴더>(기본 build/scratch/export_license)]
# 환경: BOKO_GODOT_HOME(없으면 <out>/home), GODOT_BIN. 네트워크를 쓰지 않는다. 내보내기에 들어가지 않는다(tools/*).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
PRESET="linux"
OUT="$REPO/build/scratch/export_license"
while [ $# -gt 0 ]; do
  case "$1" in
    --preset) PRESET="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    *) echo "usage: asset_check_export.sh [--preset NAME] [--out DIR]" >&2; exit 2 ;;
  esac
done
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
export BOKO_GODOT_HOME="${BOKO_GODOT_HOME:-$OUT/home}"
G="$REPO/tools/ci/g"
TO="$REPO/tools/ci/to"
fail() { echo "EXPORT_LICENSE_CHECK RESULT: FAIL preset=$PRESET $1"; exit 1; }

# --- 1) export --------------------------------------------------------------------------------------------------------------------
rm -f "$OUT/BoKo.pck" "$OUT/export.log" "$OUT/files.txt"
"$TO" 900 "$G" --headless --path "$REPO" --export-pack "$PRESET" "$OUT/BoKo.pck" < /dev/null > "$OUT/export.log" 2>&1
rc=$?
[ "$rc" = "0" ] && [ -s "$OUT/BoKo.pck" ] || fail "export_rc=$rc(see $OUT/export.log)"

# --- 2) list ----------------------------------------------------------------------------------------------------------------------
sed -n 's/.*Storing File: \(res:\/\/[^[:cntrl:]]*\).*/\1/p' "$OUT/export.log" | sed 's/\x1b\[[0-9;]*m//g' | sort -u > "$OUT/files.txt"
FILES=$(wc -l < "$OUT/files.txt" | tr -d ' ')
TXT=$(grep -ci '\.txt$' "$OUT/files.txt")
echo "[export_license] files=$FILES txt=$TXT"
grep -i '\.txt$' "$OUT/files.txt" | sed 's/^/[export_license]   /'

# --- 3) probe ---------------------------------------------------------------------------------------------------------------------
WANT=$(python3 -I - "$REPO/assets/THIRD_PARTY.md" <<'EOF'
import sys
sec = "third"
for raw in open(sys.argv[1], encoding="utf-8"):
    l = raw.strip()
    if l.startswith("## "):
        sec = "own" if l.startswith("## 자체 제작") else "other"
        continue
    if sec == "third" and l.startswith("| `"):
        cell = l[3:l.index("`", 3)]
        if cell.lower().endswith(".txt"):
            print(cell)
EOF
)
[ -n "$WANT" ] || fail "no_license_rows_in_ledger"
PROBE="$OUT/probe"
rm -rf "$PROBE" && mkdir -p "$PROBE"
printf 'config_version=5\n\n[application]\n\nconfig/name="license_probe"\n' > "$PROBE/project.godot"
cat > "$PROBE/probe.gd" <<'EOF'
extends SceneTree
# 인수: <PCK 절대 경로> <저장소 절대 경로> <대장 .txt 행…>. 줄마다 `LICENSE <행> ok|missing|differs` → 끝 `PROBE ok=<n> want=<m>`
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 3 or not ProjectSettings.load_resource_pack(a[0], true):
		print("PROBE load_failed")
		quit(1)
		return
	var ok := 0
	for i in range(2, a.size()):
		var rel: String = a[i]
		var inside := "res://" + rel
		var state := "missing"
		if FileAccess.file_exists(inside):
			var mine := FileAccess.get_sha256(inside)
			var repo := FileAccess.get_sha256(a[1].path_join(rel))
			state = "ok" if mine == repo and not mine.is_empty() else "differs"
			var low := rel.get_file().to_lower()
			if state == "ok" and rel.begins_with("assets/fonts/") and (low.contains("ofl") or low.contains("license")):
				if not FileAccess.get_file_as_string(inside).contains("SIL OPEN FONT LICENSE"):
					state = "no_ofl_text"
		if state == "ok":
			ok += 1
		print("LICENSE %s %s" % [rel, state])
	print("PROBE ok=%d want=%d" % [ok, a.size() - 2])
	quit(0 if ok == a.size() - 2 else 1)
EOF
# shellcheck disable=SC2086
"$TO" 300 "$G" --headless --path "$PROBE" --script res://probe.gd -- "$OUT/BoKo.pck" "$REPO" $WANT < /dev/null > "$OUT/probe.log" 2>&1
prc=$?
grep -E '^(LICENSE|PROBE) ' "$OUT/probe.log" | sed 's/^/[export_license] /'
LINE=$(grep -E '^PROBE ok=' "$OUT/probe.log" | tail -1)
OK=$(echo "$LINE" | sed -n 's/^PROBE ok=\([0-9]*\) want=\([0-9]*\)$/\1/p')
N=$(echo "$LINE" | sed -n 's/^PROBE ok=\([0-9]*\) want=\([0-9]*\)$/\2/p')
[ -n "$OK" ] || fail "probe_failed(rc=$prc, see $OUT/probe.log)"
if [ "$prc" = "0" ] && [ "$OK" = "$N" ]; then
  echo "EXPORT_LICENSE_CHECK RESULT: PASS preset=$PRESET files=$FILES txt=$TXT licenses=$OK/$N"
  exit 0
fi
echo "EXPORT_LICENSE_CHECK RESULT: FAIL preset=$PRESET files=$FILES txt=$TXT licenses=$OK/$N"
exit 1
