#!/bin/bash
# 강제 종료 하네스(TEST_PLAN §3.7 IT-SL-10 "바깥 하네스 kill_harness.sh — IT-SL-08과 같은 것") — 실제 게임 프로세스. P4-G 단계 3.
# 실제 앱 부팅 경로 그대로(main.tscn → App.boot → CompositionRoot → GodotPlatformAdapter·InstanceLock·FileSaveStorage·FileLogSink),
# 격리 HOME(tools/ci/g — DT-5), headless, 모든 Godot 호출에 외부 시간 제한. 개발용 월드 런처 인수(MODULE_SYSTEM §8.1 — 디버그 빌드):
#   --only-module=adventure_island(→ 개발 저장 user://dev/) --start=stage:adventure_island.s01 + App 개발 인수 --dev-solve[=quit]
#   (퍼즐 화면이 열리면 그 스테이지 기준 해답을 편집 연산으로 넣고 실행 단추를 누른다 — 제품 길).
#   ending : (IT-SL-10, P4) A = 성공 저장 로그 줄(`save` INFO "saved" reason stage_success) 직후·결과 연출 중에 SIGKILL →
#            디스크: 저장 파일이 온전한 boko.save JSON이고 그 스테이지 성공이 있음 →
#            (오래된 잠금 STALE_WAIT 초 뒤) B = 같은 HOME으로 다시 실행 → 불러오기 status = loaded(복구·새로 만듦 아님) · 손상 보관 0 · 성공 기록 있음 →
#            대조 C = 새 HOME에서 같은 실행을 끝까지(--dev-solve=quit — 결과 연출 뒤 T16) → A(죽은 뒤)와 C의 진행(지갑·XP·그 스테이지 기록·미션·
#            꾸미기·업적)이 같다 = 보상 중복 0·누락 0(원자적 저장 ADR-0007 · QD-12 확정·저장이 연출보다 먼저).
#   (P6 IT-SL-08 "플레이 중 강제 종료"는 같은 틀에 모드를 더한다 — 이 파일 공유.)
#   hub · draft · run · mid : (IT-SL-08 입력, P6-T 단계 1a — PHASE6_SURVEY_TESTS Q-PA-9 "허브 · 퍼즐 초안 · 실행 중") "플레이 중" 강제 종료.
#            시작 저장(--seed, 기본 tests/fixtures/saves/v1/p6_optional_fields.json — W1 s01~s10 ★3 · s11 초안 · P6 새 선택 키 셋)을
#            개발 저장 user://dev/saves/slot_1.json에 두고 A를 띄워 **로그 줄로 정한 지점**에서 SIGKILL:
#              hub   = --start=hub → 허브의 디바운스 저장(`save` INFO "saved" reason debounce — 들어온 뒤 30 s) 0.5 s 뒤, 허브에 있는 채로
#              draft = --start=stage:adventure_island.s11 --dev-edit(P6-I0 CR-T-1 — 퍼즐이 열리면 기준 해답 블록을 편집 연산으로 넣기만, 실행 없음 —
#                      `boot` INFO "dev edit" {blocks}) → 그 뒤 첫 디바운스 저장(이번 실행이 편집한 초안 + last_location.stage_id) 0.5 s 뒤
#              run   = 같은 퍼즐 + --dev-solve → 실행 단추(`boot` INFO "dev solve") 1 s 뒤 = 실행 중(s11 실행 ≈ 6 s, 성공 저장 전)
#              mid   = hub → draft → run 차례로(IT-SL-08 시험 함수 하나 = 세 갈래)
#            판정(이름 앞에 `<지점>.`): A가 그 지점에서 죽음 · 남은 파일 = 온전한 boko.save · **마지막 확정 상태가 그 지점의 것**(hub = 이번 실행이 쓴
#            허브 last_location · draft = 이번 실행이 쓴 s11 last_location + **이번 실행이 편집한 초안**(시작 저장 초안과 다르고 블록 수 = dev edit blocks) ·
#            run = 실행 시작 뒤 쓰기 0 → 파일 = 시작 저장 + 부팅 때 불러온 직후 업적 커밋(P6-I0 CR-PR-3 — `save` INFO "achievements unlocked"
#            trigger load → save_now(achievement), 실행 전) 그대로, s11 미완료. 쓰기 표지 둘(updated_at · core_version — SaveManager 쓰기 공통 경로가
#            쓸 때마다 찍는다)은 시작 저장 값으로 되돌려 비교하되, core_version은 이번 실행이 썼으면 지금 Core 판(`project.godot` config/version),
#            안 썼으면 시작 저장 값이어야 한다(P6-I1 — Core 0.3.1이 0.3.0 견본을 부팅 커밋으로 다시 쓰면 판 글자만 바뀐다). 그 밖 칸이 하나라도 다르면 실행이 커밋한 것) ·
#            시작 저장의 P6 키 보존 → (오래된 잠금 STALE_WAIT 초 뒤) B = 같은 HOME으로 다시 실행(--save-probe — 불러온 상태를 그대로 한 번 쓴다) →
#            loaded · 손상 보관 0 · tmp 0 · ERROR 0 · 스테이지·미션·월드·초안·last_location·바람방울 수가 A가 남긴 파일과 같음 →
#            대조 C = A가 남긴 파일을 새 HOME에 두고 B와 같은 실행(= 깨끗이 닫힌 같은 바이트에서 다시 연 것) → B 뒤 문서 = C 뒤 문서
#            (updated_at · 업적 해금 시각 · play_time_sec 제외 — play_time_sec은 줄지 않음만 본다).
#            run은 대조 F = 새 HOME · 같은 시작 저장 · --dev-solve=quit → s11 성공이 저장됨(= A가 죽인 것은 끝까지 가면 성공을 쓰는 실제 실행).
#            (P6-I0 — CR-T-1) draft 초안 = 이번 실행 안의 편집(--dev-edit). 단계 1a 한계 "초안 내용은 시작 저장이 준 것"은 풀렸다.
# 사용: kill_harness.sh ending --home <빈 폴더> --out <로그 폴더> [--stale-wait <초, 기본 20>]
#       kill_harness.sh hub|draft|run|mid --home <빈 폴더> --out <로그 폴더> [--stale-wait <초>] [--seed <저장 JSON>]
# 출력: 줄마다 `KILL_HARNESS CHECK <이름> PASS|FAIL <근거>` · 마지막 `KILL_HARNESS RESULT: PASS|FAIL mode=<m> checks=<n> failed=<f>`
# macOS·Linux(bash·python3). Windows는 P8.
set -u
MODE="${1:-}"; shift || true
HOME_DIR=""; OUT=""; STALE_WAIT=20; SEED=""
while [ $# -gt 0 ]; do
  case "$1" in
    --home) HOME_DIR="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --stale-wait) STALE_WAIT="$2"; shift 2 ;;
    --seed) SEED="$2"; shift 2 ;;
    *) echo "KILL_HARNESS RESULT: FAIL mode=$MODE reason=usage arg=$1"; exit 2 ;;
  esac
done
MODE_OK=0
case "$MODE" in ending|hub|draft|run|mid) MODE_OK=1 ;; esac
if [ -z "$HOME_DIR" ] || [ -z "$OUT" ] || [ "$MODE_OK" != "1" ]; then
  echo "KILL_HARNESS RESULT: FAIL mode=$MODE reason=usage"; exit 2
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
G="$REPO/tools/ci/g"; TO="$REPO/tools/ci/to"
CORE_NOW="$(grep -Eo '^config/version="[^"]+"' "$REPO/project.godot" | head -1 | cut -d'"' -f2)"   # run 지점 쓰기 표지 core_version 기대값
HOME_C="$HOME_DIR/control"
HOME_A="$HOME_DIR/killed"
mkdir -p "$HOME_A" "$HOME_C" "$OUT"
userdir() {   # userdir <HOME> — 그 HOME의 BoKo user://
  if [ "$(uname)" = "Darwin" ]; then echo "$1/Library/Application Support/BoKo"; else echo "$1/.local/share/BoKo"; fi
}
DEV_A="$(userdir "$HOME_A")/dev"
DEV_C="$(userdir "$HOME_C")/dev"
STAGE="adventure_island.s01"
LAUNCH=(--only-module=adventure_island "--start=stage:$STAGE" --dev-save)
SAVE_MARK='\[BoKo INFO\] save: saved .*"reason":"stage_success"'
CHECKS=0; FAILED=0
check() {   # check <name> <0|1 ok> <detail>
  CHECKS=$((CHECKS + 1))
  if [ "$2" = "0" ]; then echo "KILL_HARNESS CHECK $1 PASS $3"; else FAILED=$((FAILED + 1)); echo "KILL_HARNESS CHECK $1 FAIL $3"; fi
}
wait_marker() {   # wait_marker <log> <grep -E 패턴> <초>
  local i=0
  while [ "$i" -lt $(($3 * 20)) ]; do
    grep -Eq "$2" "$1" 2>/dev/null && return 0
    sleep 0.05; i=$((i + 1))
  done
  return 1
}
finish() {
  R=PASS; [ "$FAILED" -gt 0 ] && R=FAIL
  echo "KILL_HARNESS RESULT: $R mode=$MODE checks=$CHECKS failed=$FAILED"
  [ "$R" = "PASS" ]
  exit $?
}
save_probe() {   # save_probe <dev 폴더> — 저장 파일 상태 한 줄(JSON): ok·status·stage 기록·tmp·corrupt 보관 수
  python3 -I - "$1" "$STAGE" <<'PY'
import json, os, sys
d, sid = sys.argv[1], sys.argv[2]
saves = os.path.join(d, "saves")
out = {"exists": False, "json": False, "format": "", "completed": False, "best_stars": 0, "tmp": False, "corrupt": 0}
p = os.path.join(saves, "slot_1.json")
if os.path.isdir(saves):
    names = os.listdir(saves)
    out["tmp"] = "slot_1.json.tmp" in names
    out["corrupt"] = len([n for n in names if "corrupt" in n])
if os.path.exists(p):
    out["exists"] = True
    try:
        doc = json.load(open(p, encoding="utf-8"))
        out["json"] = True
        out["format"] = doc.get("format", "")
        st = doc.get("progress", {}).get("stages", {}).get(sid, {})
        out["completed"] = bool(st.get("completed", False))
        out["best_stars"] = int(st.get("best_stars", 0) or 0)
    except Exception as e:
        out["error"] = str(e)
print(json.dumps(out, sort_keys=True))
PY
}
progress_of() {   # progress_of <dev 폴더> <out.json> — 보상·진행 비교용(시각·초안·위치·통계 제외)
  python3 -I - "$1/saves/slot_1.json" "$STAGE" "$2" <<'PY'
import json, sys
doc = json.load(open(sys.argv[1], encoding="utf-8"))
sid = sys.argv[2]
st = dict(doc.get("progress", {}).get("stages", {}).get(sid, {}))
st.pop("first_cleared_at", None)
missions = {}
for k, v in doc.get("progress", {}).get("missions", {}).items():
    missions[k] = {"state": v.get("state"), "current_stage_id": v.get("current_stage_id")}
out = {"coins": doc.get("wallet", {}).get("coins"), "xp_total": doc.get("xp_total"), "stage": st, "missions": missions,
       "cosmetics": sorted(doc.get("inventory", {}).get("cosmetics_owned", [])), "achievements": sorted(doc.get("achievements", {}).keys())}
json.dump(out, open(sys.argv[3], "w"), sort_keys=True, indent=1)
PY
}

# ================================================================ "플레이 중" 모드 hub · draft · run · mid(머리 주석) — ending은 아래 그대로
PLAY_STAGE="adventure_island.s11"
DEBOUNCE_MARK='\[BoKo INFO\] save: saved .*"reason":"debounce"'
RUN_MARK='\[BoKo INFO\] boot: dev solve \{'
EDIT_MARK='\[BoKo INFO\] boot: dev edit \{'
RELAUNCH=(--only-module=adventure_island --dev-save --save-probe --auto-quit=2)
pq() {   # pq <명령> <인수…> — 저장 파일 질의(python3 표준 라이브러리만). 종료 0 = 참, 1 = 거짓
  python3 -I - "$@" <<'PY'
import json, os, sys
cmd, a = sys.argv[1], sys.argv[2:]
def load(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)
if cmd == "info":                      # info <dev 폴더> — 파일 상태 한 줄
    saves = os.path.join(a[0], "saves")
    names = os.listdir(saves) if os.path.isdir(saves) else []
    out = {"exists": "slot_1.json" in names, "json": False, "format": "", "tmp": "slot_1.json.tmp" in names,
           "corrupt": len([n for n in names if "corrupt" in n])}
    if out["exists"]:
        try:
            out["format"] = load(os.path.join(saves, "slot_1.json")).get("format", "")
            out["json"] = True
        except Exception as e:
            out["error"] = str(e)
    print(json.dumps(out, sort_keys=True))
    sys.exit(0 if out["json"] and out["format"] == "boko.save" else 1)
elif cmd == "proj":                    # proj <파일> <kept|full> <출력> — 비교용 투영
    doc = load(a[0])
    st = doc.get("stats", {})
    if a[1] == "kept":                 # 다시 실행(메인 메뉴까지 + 저장 한 번)이 바꾸지 않는 칸
        p = doc.get("progress", {})
        doc = {"stages": p.get("stages"), "missions": p.get("missions"), "worlds": p.get("worlds"),
               "last_location": p.get("last_location"), "drafts": doc.get("drafts"),
               "hub_collectibles_total": st.get("hub_collectibles_total")}
    else:                              # 문서 전부 — 쓸 때마다·실행 시간마다 바뀌는 칸만 뺀다
        doc.pop("updated_at", None)
        st.pop("play_time_sec", None)
        doc["achievements"] = sorted(doc.get("achievements", {}).keys())
    with open(a[2], "w", encoding="utf-8") as f:
        json.dump(doc, f, sort_keys=True, indent=1)
elif cmd == "point":                   # point <지점> <A가 남긴 파일> <시작 저장> <스테이지> [<dev edit 블록 수> [<불러올 때 풀린 업적 JSON 목록> <업적 카탈로그>]]
    mode, snap, seed, sid = a[0], load(a[1]), load(a[2]), a[3]   # — 마지막 확정 상태가 그 지점의 것인가
    edited = int(a[4]) if len(a) > 4 and a[4].isdigit() else -1
    load_ids = json.loads(a[5]) if len(a) > 5 and a[5] else []
    catalog = load(a[6]).get("achievements", []) if len(a) > 6 and a[6] else []
    core_now = a[7] if len(a) > 7 else ""   # 지금 Core 판(project.godot config/version — PS-T05가 CORE_VERSION과 같음을 본다)
    loc = snap.get("progress", {}).get("last_location") or {}
    done = snap.get("progress", {}).get("stages", {}).get(sid, {}).get("completed", False)
    draft = (snap.get("drafts", {}).get(sid) or {}).get("program")
    seed_draft = (seed.get("drafts", {}).get(sid) or {}).get("program")
    wrote = int(snap.get("updated_at", 0)) > int(seed.get("updated_at", 0))
    if mode == "hub":                  # 이번 실행이 쓴 허브 위치(부팅 때 업적 커밋은 위치를 바꾸지 않는다 — 시작 저장 위치와 달라야 허브 저장이 남은 것)
        ok = wrote and loc.get("world_id") == "adventure_island" and not loc.get("stage_id") \
            and loc != (seed.get("progress", {}).get("last_location") or {})
    elif mode == "draft":              # 이번 실행이 편집한 초안(시작 저장 초안과 다름 · 맨 위 블록 수 = dev edit blocks)
        ok = wrote and loc.get("stage_id") == sid and draft is not None and draft != seed_draft \
            and edited > 0 and len(draft.get("main", [])) == edited
    else:                              # run: 실행 전 커밋(부팅 때 불러온 직후 업적 — CR-PR-3)만 걷어 내면 시작 저장 그대로여야 한다
        rest = json.loads(json.dumps(snap))
        rest["updated_at"] = seed.get("updated_at")
        rest["core_version"] = seed.get("core_version")   # 쓰기 표지 — 아래 stamp가 따로 본다
        defs = {d.get("achievement_id"): d.get("reward") or {} for d in catalog}
        got = rest.setdefault("achievements", {})
        for i in load_ids:
            got.pop(i, None)
            rw = defs.get(i, {})
            w = rest.setdefault("wallet", {})
            w["coins"] = int(w.get("coins", 0)) - int(rw.get("coins", 0) or 0)
            rest["xp_total"] = int(rest.get("xp_total", 0)) - int(rw.get("xp", 0) or 0)
            owned = rest.setdefault("inventory", {}).setdefault("cosmetics_owned", [])
            for it in rw.get("items", []) or []:
                if it in owned and it not in seed.get("inventory", {}).get("cosmetics_owned", []):
                    owned.remove(it)
        if "achievements" not in seed and not got:
            rest.pop("achievements", None)
        stamp = snap.get("core_version") == (core_now if wrote else seed.get("core_version"))
        ok = stamp and rest == seed and not done and set(load_ids) <= set(snap.get("achievements", {}).keys())
    print(json.dumps({"written_this_session": wrote, "last_location": loc, "stage_completed": done,
                      "draft_is_seed": draft == seed_draft, "draft_blocks": len((draft or {}).get("main", [])), "dev_edit_blocks": edited,
                      "same_as_seed": snap == seed, "load_achievements": load_ids,
                      "core_version": snap.get("core_version"), "core_now": core_now}, sort_keys=True))
    sys.exit(0 if ok else 1)
elif cmd == "p6keys":                  # p6keys <파일> <시작 저장> — DATA_MODEL §12.3 새 선택 키 셋이 그대로(play_time_sec은 줄지 않음)
    snap, seed = load(a[0]), load(a[1])
    bad = []
    for wid, rec in seed.get("progress", {}).get("worlds", {}).items():
        if "hub_collectibles" in rec and snap.get("progress", {}).get("worlds", {}).get(wid, {}).get("hub_collectibles") != rec["hub_collectibles"]:
            bad.append("worlds.%s.hub_collectibles" % wid)
    ss, sd = snap.get("stats", {}), seed.get("stats", {})
    if ss.get("hub_collectibles_total") != sd.get("hub_collectibles_total"):
        bad.append("stats.hub_collectibles_total")
    if int(ss.get("play_time_sec", -1)) < int(sd.get("play_time_sec", 0)):
        bad.append("stats.play_time_sec")
    print(json.dumps(bad))
    sys.exit(1 if bad else 0)
elif cmd == "completed":               # completed <파일> <스테이지>
    sys.exit(0 if load(a[0]).get("progress", {}).get("stages", {}).get(a[1], {}).get("completed", False) else 1)
sys.exit(2)
PY
}
play_once() {   # play_once <hub|draft|run> — 지점 하나. 폴더 <home>/<지점>/{killed,control,finish} · 로그 <out>/<지점>/
  local m="$1" kill_delay="0.5" mark="$DEBOUNCE_MARK"
  local HA="$HOME_DIR/$m/killed" HC="$HOME_DIR/$m/control" HF="$HOME_DIR/$m/finish" O="$OUT/$m"
  mkdir -p "$HA" "$HC" "$HF" "$O"
  local DA DC DF
  DA="$(userdir "$HA")/dev"; DC="$(userdir "$HC")/dev"; DF="$(userdir "$HF")/dev"
  mkdir -p "$DA/saves" "$DC/saves" "$DF/saves"
  cp "$SEED" "$DA/saves/slot_1.json"
  local args=(--only-module=adventure_island --dev-save)
  case "$m" in
    hub) args+=(--start=hub) ;;
    draft) args+=("--start=stage:$PLAY_STAGE" --dev-edit) ;;
    run) args+=("--start=stage:$PLAY_STAGE" --dev-solve); mark="$RUN_MARK"; kill_delay="1.0" ;;
  esac
  # ---- A: 시작 저장 → 지점 → SIGKILL(외부 시간 제한 = 감시 150 s)
  BOKO_GODOT_HOME="$HA" "$G" --headless --path "$REPO" -- "${args[@]}" > "$O/a.log" 2>&1 < /dev/null &
  local pid=$!
  ( sleep 150; kill -9 "$pid" 2>/dev/null ) 2>/dev/null &
  local wd=$! reached=1
  if [ "$m" = "draft" ]; then
    # 편집(dev edit) 뒤의 첫 디바운스 저장 — 그 전의 저장(들어올 때 last_location)은 시작 저장 초안을 다시 쓴 것뿐
    if wait_marker "$O/a.log" "$EDIT_MARK" 90; then
      local after; after=$(grep -En "$EDIT_MARK" "$O/a.log" | head -1 | cut -d: -f1)
      local i=0
      while [ "$i" -lt 1800 ]; do
        tail -n "+$((after + 1))" "$O/a.log" | grep -Eq "$mark" && { reached=0; break; }
        sleep 0.05; i=$((i + 1))
      done
      [ "$reached" = "0" ] && sleep "$kill_delay"
    fi
  elif wait_marker "$O/a.log" "$mark" 90; then
    reached=0
    sleep "$kill_delay"
  fi
  kill -9 "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
  pkill -P "$wd" 2>/dev/null; { kill "$wd"; wait "$wd"; } 2>/dev/null
  if [ "$reached" != "0" ]; then
    check "$m.a_reached_point" 1 "point line never appeared in a.log ($(grep -c 'BoKo' "$O/a.log") BoKo lines)"
    return
  fi
  check "$m.a_reached_point" 0 "A SIGKILLed ${kill_delay}s after: $(grep -Eo "$mark" "$O/a.log" | head -1 | cut -c1-80)"
  case "$m" in
    hub) grep -q 'transition finished .*"kind":"hub"' "$O/a.log" && ! grep -Eq 'auto-quit|"kind":"puzzle"|stage opened' "$O/a.log" ;;
    draft) grep -q 'transition finished .*"kind":"puzzle"' "$O/a.log" && grep -Eq "$EDIT_MARK" "$O/a.log" \
             && ! grep -Eq 'auto-quit|dev solve|stage closed' "$O/a.log" ;;
    run) grep -q 'dev solve {' "$O/a.log" && ! grep -Eq 'stage success applied|dev solve finished|stage closed' "$O/a.log" ;;
  esac
  check "$m.a_killed_mid_play" $? "killed while still playing ($m: no quit, no screen change$([ "$m" = run ] && echo ', no stage success yet'))"
  local A_INFO; A_INFO="$(pq info "$DA")"
  check "$m.a_save_intact" $? "file after the kill: $A_INFO"
  if [ ! -f "$DA/saves/slot_1.json" ]; then
    check "$m.a_committed_point" 1 "no save file after the kill"
    return
  fi
  cp -p "$DA/saves/slot_1.json" "$O/snapshot.json"
  local POINT PC
  local EDITED; EDITED="$(grep -Eo "$EDIT_MARK.*" "$O/a.log" | head -1 | grep -Eo '"blocks":[0-9]+' | grep -Eo '[0-9]+')"
  # 불러온 직후 업적(CR-PR-3 — trigger load)의 id 목록(JSON) — run 지점의 "실행 전 커밋"
  local LOAD_IDS; LOAD_IDS="$(grep -Eo 'save: achievements unlocked \{"ids":\[[^]]*\],"trigger":"load"\}' "$O/a.log" | head -1 \
    | grep -Eo '\[[^]]*\]')"
  POINT="$(pq point "$m" "$O/snapshot.json" "$SEED" "$PLAY_STAGE" "${EDITED:-x}" "${LOAD_IDS:-[]}" "$REPO/core/data/progression/achievements.json" "$CORE_NOW")"; PC=$?
  if [ "$m" = "run" ] && [ -n "$(awk '/boot: dev solve \{/{f=1;next} f && /save: saved/{print; exit}' "$O/a.log")" ]; then
    PC=1; POINT="$POINT (a save line after the run started)"
  fi
  check "$m.a_committed_point" "$PC" "last committed state is the $m point: $POINT"
  local K; K="$(pq p6keys "$O/snapshot.json" "$SEED")"
  check "$m.p6_keys_kept" $? "P6 optional keys as in the seed (hub_collectibles · hub_collectibles_total · play_time_sec not lower) — lost: $K"
  # ---- C: A가 남긴 바이트를 새 HOME에 → B와 같은 다시 실행 · run이면 F: 같은 시작 저장으로 끝까지
  cp "$O/snapshot.json" "$DC/saves/slot_1.json"
  BOKO_GODOT_HOME="$HC" "$TO" 90 "$G" --headless --path "$REPO" -- "${RELAUNCH[@]}" > "$O/c.log" 2>&1 < /dev/null &
  local cpid=$! fpid=""
  if [ "$m" = "run" ]; then
    cp "$SEED" "$DF/saves/slot_1.json"
    BOKO_GODOT_HOME="$HF" "$TO" 120 "$G" --headless --path "$REPO" -- --only-module=adventure_island --dev-save \
      "--start=stage:$PLAY_STAGE" --dev-solve=quit > "$O/f.log" 2>&1 < /dev/null &
    fpid=$!
  fi
  # ---- B: A의 잠금이 오래될 때까지 기다린 뒤 같은 HOME으로 다시 실행
  sleep "$STALE_WAIT"
  BOKO_GODOT_HOME="$HA" "$TO" 90 "$G" --headless --path "$REPO" -- "${RELAUNCH[@]}" > "$O/b.log" 2>&1 < /dev/null
  local bx=$?
  [ "$bx" = "0" ]; check "$m.b_exit" $? "B exit=$bx"
  grep -Eq 'boot finished .*"save":"loaded"' "$O/b.log"
  check "$m.b_loaded" $? "B loaded the save as is (status loaded — not recovered, not new): $(grep -o 'boot finished.*' "$O/b.log" | head -1)"
  grep -Eq 'dev save probe .*"result":0,"tag":"boot"' "$O/b.log"
  check "$m.b_rewrote_loaded_state" $? "B wrote the loaded state once (--save-probe boot result 0)"
  local B_INFO; B_INFO="$(pq info "$DA")"
  echo "$B_INFO" | grep -q '"corrupt": 0' && echo "$B_INFO" | grep -q '"tmp": false'
  check "$m.no_corruption" $? "no corrupt-* copy, no leftover .tmp after relaunch: $B_INFO"
  ! grep -q '\[BoKo ERROR\]' "$O/b.log"
  check "$m.b_no_error" $? "B BokoLog ERROR lines: $(grep -c '\[BoKo ERROR\]' "$O/b.log")"
  pq proj "$O/snapshot.json" kept "$O/kept_killed.json"
  pq proj "$DA/saves/slot_1.json" kept "$O/kept_relaunched.json"
  cmp -s "$O/kept_killed.json" "$O/kept_relaunched.json"
  check "$m.b_kept_committed" $? "after relaunch: stages · missions · worlds · drafts · last_location · bell total == the file A left"
  wait "$cpid"; local cx=$?
  [ "$cx" = "0" ] && grep -Eq 'boot finished .*"save":"loaded"' "$O/c.log"
  check "$m.c_control_relaunch" $? "control relaunch from the same bytes: exit=$cx, loaded"
  if [ -f "$DC/saves/slot_1.json" ]; then
    pq proj "$DA/saves/slot_1.json" full "$O/full_killed.json"
    pq proj "$DC/saves/slot_1.json" full "$O/full_control.json"
    cmp -s "$O/full_killed.json" "$O/full_control.json"
    check "$m.relaunch_same_as_clean" $? "killed-then-relaunched save == clean relaunch of the same bytes (whole document but updated_at · unlock times · play_time_sec) $(diff "$O/full_killed.json" "$O/full_control.json" | head -6 | tr '\n' ' ' | cut -c1-300)"
  else
    check "$m.relaunch_same_as_clean" 1 "control left no save file"
  fi
  if [ -n "$fpid" ]; then
    wait "$fpid"; local fx=$?
    [ "$fx" = "0" ] && grep -q 'stage success applied' "$O/f.log" && pq completed "$DF/saves/slot_1.json" "$PLAY_STAGE"
    check "$m.f_run_would_finish" $? "same run left alone (exit=$fx) saves $PLAY_STAGE success — A was killed inside a real run"
  fi
}
if [ "$MODE" != "ending" ]; then
  [ -n "$SEED" ] || SEED="$REPO/tests/fixtures/saves/v1/p6_optional_fields.json"
  if [ ! -f "$SEED" ]; then echo "KILL_HARNESS RESULT: FAIL mode=$MODE reason=seed_missing"; exit 2; fi
  if [ "$MODE" = "mid" ]; then POINTS=(hub draft run); else POINTS=("$MODE"); fi
  for P in "${POINTS[@]}"; do play_once "$P"; done
  finish
fi

# ---------------------------------------------------------------- A: 성공 저장 직후 SIGKILL(결과 연출 중)
BOKO_GODOT_HOME="$HOME_A" "$G" --headless --path "$REPO" -- "${LAUNCH[@]}" --dev-solve > "$OUT/a.log" 2>&1 < /dev/null &
A_PID=$!
( sleep 150; kill -9 "$A_PID" 2>/dev/null ) 2>/dev/null &
WD=$!
if wait_marker "$OUT/a.log" "$SAVE_MARK" 120; then
  kill -9 "$A_PID" 2>/dev/null
  wait "$A_PID" 2>/dev/null
  check a_killed_after_success_save 0 "A SIGKILLed right after the stage_success save line"
else
  kill -9 "$A_PID" 2>/dev/null; wait "$A_PID" 2>/dev/null
  pkill -P "$WD" 2>/dev/null; kill "$WD" 2>/dev/null
  check a_killed_after_success_save 1 "no stage_success save line in a.log (dev solve: $(grep -c 'dev solve' "$OUT/a.log"))"
  finish
fi
pkill -P "$WD" 2>/dev/null; { kill "$WD"; wait "$WD"; } 2>/dev/null
grep -q 'dev solve finished' "$OUT/a.log" && check a_killed_during_ending 1 "the outcome presentation had already finished (run_finished logged)" \
  || check a_killed_during_ending 0 "killed during the outcome presentation (no run_finished yet)"
grep -q '"code":"dev_solve"' "$OUT/a.log" && check a_dev_solve 0 "A ran the reference solution through the run button" || check a_dev_solve 1 "no dev solve line"
A_DISK="$(save_probe "$DEV_A")"
echo "KILL_HARNESS INFO a_disk $A_DISK"
echo "$A_DISK" | grep -q '"exists": true, "format": "boko.save"' && echo "$A_DISK" | grep -q '"json": true' \
  && check a_save_intact 0 "slot_1.json is a whole boko.save JSON after the kill" || check a_save_intact 1 "save after kill: $A_DISK"
echo "$A_DISK" | grep -q '"completed": true' && check a_success_on_disk 0 "stage success already on disk (saved before the presentation — QD-12)" \
  || check a_success_on_disk 1 "stage success not on disk: $A_DISK"

# ---------------------------------------------------------------- C: 대조 — 새 HOME에서 같은 실행을 끝까지(결과 연출 뒤 T16)
BOKO_GODOT_HOME="$HOME_C" "$TO" 150 "$G" --headless --path "$REPO" -- "${LAUNCH[@]}" --dev-solve=quit > "$OUT/c.log" 2>&1 < /dev/null &
C_PID=$!
# ---------------------------------------------------------------- B: A의 잠금이 오래될 때까지 기다린 뒤 같은 HOME으로 다시 실행
sleep "$STALE_WAIT"
BOKO_GODOT_HOME="$HOME_A" "$TO" 90 "$G" --headless --path "$REPO" -- --only-module=adventure_island --dev-save --auto-quit=2 \
  > "$OUT/b.log" 2>&1 < /dev/null
B_EXIT=$?
[ "$B_EXIT" = "0" ] && check b_exit 0 "B exit 0" || check b_exit 1 "B exit=$B_EXIT"
grep -Eq 'boot finished .*"save":"loaded"' "$OUT/b.log" && check b_loaded 0 "B loaded the save as is (status loaded — not recovered, not new)" \
  || check b_loaded 1 "B boot line: $(grep 'boot finished' "$OUT/b.log" | head -1)"
B_DISK="$(save_probe "$DEV_A")"
echo "KILL_HARNESS INFO b_disk $B_DISK"
echo "$B_DISK" | grep -q '"corrupt": 0' && check no_corruption 0 "no corrupt-* copies after relaunch" || check no_corruption 1 "$B_DISK"
echo "$B_DISK" | grep -q '"completed": true' && check b_success_kept 0 "stage success kept after relaunch" || check b_success_kept 1 "$B_DISK"
grep -q '\[BoKo ERROR\]' "$OUT/b.log" && check b_no_error 1 "B logged an ERROR" || check b_no_error 0 "B BokoLog ERROR 0"
wait "$C_PID"; C_EXIT=$?
[ "$C_EXIT" = "0" ] && grep -q 'dev solve finished' "$OUT/c.log" && check c_control_run 0 "control run finished the presentation and quit (T16)" \
  || check c_control_run 1 "control run exit=$C_EXIT"
if [ -f "$DEV_C/saves/slot_1.json" ] && [ -f "$DEV_A/saves/slot_1.json" ]; then
  progress_of "$DEV_A" "$OUT/progress_killed.json"
  progress_of "$DEV_C" "$OUT/progress_control.json"
  if cmp -s "$OUT/progress_killed.json" "$OUT/progress_control.json"; then
    check reward_once 0 "killed-then-relaunched progress == control run (coins·XP·stage·missions·cosmetics·achievements — reward once)"
  else
    check reward_once 1 "progress differs: killed=$(tr -d '\n ' < "$OUT/progress_killed.json") control=$(tr -d '\n ' < "$OUT/progress_control.json")"
  fi
else
  check reward_once 1 "missing save file (killed: $(ls "$DEV_A/saves" 2>/dev/null | tr '\n' ' ') control: $(ls "$DEV_C/saves" 2>/dev/null | tr '\n' ' '))"
fi
finish
