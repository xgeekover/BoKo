#!/usr/bin/env python3
"""자동 대리 점검 분석기 (PHASE2_AUTO_CHECK_BRIEF — Queen D-052). 파이썬 표준 라이브러리만(python3 -I).

입력: run_playcheck.sh가 만든 실행 폴더 <run>/ — run.json · <모드>/{frames.jsonl, events.jsonl, meta.json, launch.json[, movie.avi]}.
출력: <run>/summary.json · <run>/summary.md(한국어 표) · 오디오 모드는 <모드>/audio.wav(AVI에서 꺼낸 PCM — 사람이 나중에 들어 볼 것).

판정(행별 — 통과 / 문제 / 자동 불가):
  * 프레임 검출기(틱마다 pc_probe.gd가 남긴 값): pen(캡슐 겹침) · hv(집 부피) · fx(울타리 너머) · vm(보이는 나무·바위·집 꾸밈 메시) ·
    nm(NPC 메시) · ci/cn(카메라가 충돌체 안 / 근평면 구 겹침) · offscreen(보코 점이 화면 밖·카메라 뒤) · margin(화면 가장자리 여백 MARGIN 안) ·
    occlusion(카메라→보코 세 점 시선이 모두 막힌 연속 시간 > OCCLUSION_MAX_S) · teleport(한 틱 이동 > TELEPORT_M, 낙하 복귀 제외) ·
    spike(속도 상한 넘음) · nan · cam_snap(한 틱 카메라 방향 변화 > CAM_SNAP_DEG, 복귀 스냅 제외) ·
    cam_close(카메라 ↔ 보코 가슴(발밑 + 0.6 m) 거리 < 1.0 m — GAME_DESIGN §4.1.3 v0.4.1 ②, 낙하 복귀 중·카메라 멈춤(hold)·복귀 스냅 틱 제외 —
    P3 착수 묶음 Q-FX3-2, 고장 시험 M14_camera_on_chest) ·
    bvis(**기록 전용** — 보코 보이는 메시가 정적 충돌체에 들어간 깊이 bd > 0. 행 판정·기준선 오탐에 쓰지 않는다 — Phase 2 수정 라운드 2 F-9)
  * 끼임 = events의 stuck_probe 결과 escaped=false(이동 키 2 s 동안 0.05 m 미만 + 반대 키 2 s로도 못 빠짐)
  * 대본 check 사건(그 자리에서 잰 값과 기대) · 고장 시험(mutation 구간 안에서 기대 검출기가 울렸는가 — 못 울리면 그 검출기 결과를 쓰지 않음)
  * fixed-fps 확인: 고정 실행에서 물리 틱이 프레임마다 정확히 1번·물리 간격 = 실시간 실행과 같음·같은 대본의 위치가 같음
  * 오디오(Movie Maker AVI): 효과음 요청(sfx 사건)마다 시작 순간·지연(입력 → 소리)·피크 dBFS·클리핑·발소리 간격
실행: python3 -I tools/development/auto_playcheck/analyze_playcheck.py <run 폴더>
"""
import json
import math
import os
import statistics
import struct
import sys
import wave
from array import array

# ---------------------------------------------------------------------------------------------- 정본·임시 기준
CANON = {
    "walk_speed": 3.0, "run_speed": 5.5, "jump_height": 1.1, "gravity": 20.0, "max_fall_speed": 30.0,  # GAME_DESIGN 4.1.2 (+ P2 구현 값)
    "fall_recover_s": 1.0, "cloud_pop_s": 1.0, "cam_max_yaw_speed_rad": 2.5, "cam_align_delay_s": 1.5,  # 4.1.2·4.1.3
    "sfx_peak_target_dbfs": -6.0,  # GAME_DESIGN §10 "효과음 피크 −6 dBFS"(추정)
    "foot_walk_interval_s": 0.9 / 3.0, "foot_run_interval_s": 1.4 / 5.5,  # GAME_DESIGN §10.2 v0.4 보폭 0.9 m · 1.4 m
    "cam_chest_min_m": 1.0, "chest_height_m": 0.6,  # GAME_DESIGN §4.1.3 v0.4.1 ② "카메라 ↔ 보코 가슴(발밑 + 0.6 m) 거리는 어떤 경우에도 1.0 m 이상"
}
TEMP = {  # 정본 수치 없음 → 임시 기준(메모 PHASE2_NOTES_AUTO에 적는다)
    "teleport_m": 0.5, "spike_h_extra": 0.25, "spike_up_extra": 0.5, "spike_down_extra": 0.5, "margin": 0.02,
    "occlusion_max_s": 0.5, "cam_snap_deg": 6.0, "sound_latency_ms": 100.0, "audible_dbfs": -40.0, "clip_dbfs": -1.0,
    "foot_interval_tol_s": 0.05,
}
TICK_HZ = 60.0
FX_FALL_Y = -0.3            # 그보다 낮은 데서 울타리 평면을 넘음 = 섬 밖으로 떨어지는 중(모서리 근처 열린 가장자리)
ISLAND_HALF = 20.0          # 시험 허브 섬 반 폭(meta probe.island_half와 같음 — 울타리는 북쪽 |x| ≤ 20 · 동쪽 |z| ≤ 20)
FX_JUMP_Y = 0.5             # 울타리 너머로 처음 나간 틱의 발 높이가 이보다 높으면 점프로 넘은 것(울타리 1.0 m · 점프 1.1 m)
OVERLAP_FRAMES = 9          # 효과음 요청 앞 0.15 s 안에 다른 요청이 있으면 '겹침'(앞 소리 꼬리가 시작을 가린다 — 지연 판정에서 뺀다)
JUMP_V = math.sqrt(2.0 * CANON["gravity"] * CANON["jump_height"])
FRAME_DETECTORS = ["pen", "hv", "fx", "fx_jump", "vm", "vm_house", "nm", "ci", "cn", "offscreen", "margin", "occlusion", "occlusion_vis",
                   "teleport", "spike", "nan", "cam_snap", "cam_close", "bvis"]
RECORD_ONLY = {"bvis"}      # 재서 기록만 — 행 판정·기준선 오탐에 넣지 않는다(정본 GAME_DESIGN §4.1.2 v0.4.1: 보코 팔이 벽에 묻혀 보이는 것은 관례로 수용)
BVIS_BANDS = [0.05, 0.10, 0.163]   # 기록 표의 깊이 구간(m) — 0.163 = 팔 끝 0.463 − 캡슐 반지름 0.30
SEVERITY_HINT = {"stuck": "상", "pen": "중", "hv": "상", "fx": "중", "fx_jump": "중", "vm": "하", "vm_house": "하", "nm": "하", "ci": "중", "cn": "하", "offscreen": "중",
                 "margin": "하", "occlusion": "중", "occlusion_vis": "하", "teleport": "중", "spike": "중", "nan": "상", "cam_snap": "하",
                 "cam_close": "중", "bvis": ""}


# ---------------------------------------------------------------------------------------------- 읽기
def read_jsonl(path):
    out = []
    if not os.path.isfile(path):
        return out
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                out.append(json.loads(line))
            except ValueError:
                out.append({"type": "unparsable"})
    return out


def read_json(path, default=None):
    if not os.path.isfile(path):
        return default if default is not None else {}
    with open(path, encoding="utf-8") as f:
        try:
            return json.load(f)
        except ValueError:
            return default if default is not None else {}


def load_mode(path):
    return {"name": os.path.basename(path.rstrip("/")), "dir": path, "frames": read_jsonl(os.path.join(path, "frames.jsonl")),
            "events": read_jsonl(os.path.join(path, "events.jsonl")), "meta": read_json(os.path.join(path, "meta.json")),
            "launch": read_json(os.path.join(path, "launch.json"))}


# ---------------------------------------------------------------------------------------------- 프레임 검출기
def _vec(v):
    if not isinstance(v, list) or len(v) != 3:
        return None
    if any(x is None or (isinstance(x, float) and (math.isnan(x) or math.isinf(x))) for x in v):
        return None
    return v


def is_bad(f):
    return bool(f.get("bad")) or _vec(f.get("p")) is None or _vec(f.get("v")) is None or _vec(f.get("c")) is None


def _angle_deg(a, b):
    if a is None or b is None:
        return 0.0
    la = math.sqrt(sum(x * x for x in a))
    lb = math.sqrt(sum(x * x for x in b))
    if la < 1e-9 or lb < 1e-9:
        return 0.0
    d = sum(x * y for x, y in zip(a, b)) / (la * lb)
    return math.degrees(math.acos(max(-1.0, min(1.0, d))))


def recovery_ticks(events):
    """낙하 복귀·끼임 감시 2단계(복귀 지점)·대본 밖 순간 이동이 일어난 틱 — 순간 이동·카메라 스냅 판정에서 뺀다"""
    out = set()
    for e in events:
        if e.get("type") == "signal" and (e.get("name") == "recovered" or (e.get("name") == "unstuck" and e.get("arg") is True)):
            i = int(e.get("i", -1))
            out.update({i - 1, i, i + 1, i + 2})
    return out


def frame_hits(frames, events, judge_restore=False):
    """검출기 → [{"i", "seg", "mut", "pos", "value"}]. restore:* 구간(고장 되돌리기)은 judge_restore가 아니면 뺀다"""
    hits = {d: [] for d in FRAME_DETECTORS}
    skip_ticks = recovery_ticks(events)
    prev = None
    occl = {"occlusion": [], "occlusion_vis": []}
    run_start = {"occlusion": None, "occlusion_vis": None}
    fx_start_y = None          # 울타리 너머 구간이 시작될 때 발 높이(> FX_JUMP_Y = 점프로 넘음 — 13행 관찰, 아니면 뚫고 나감)

    def add(det, f, value):
        hits[det].append({"i": f.get("i"), "seg": f.get("seg", ""), "mut": f.get("mut", ""), "pos": f.get("p"), "value": value})

    for f in frames:
        mut = str(f.get("mut", ""))
        restoring = mut.startswith("restore:")
        if restoring and not judge_restore:
            for k in run_start:
                if run_start[k] is not None and prev is not None:
                    occl[k].append((run_start[k], prev))      # 되돌리기 직전까지의 가림은 센다
                run_start[k] = None
            prev = f
            continue
        if is_bad(f):
            add("nan", f, "non-finite position/velocity/camera")
            prev = None
            continue
        if f.get("pen"):
            add("pen", f, f["pen"])
        if f.get("hv"):
            add("hv", f, 1)
        px, pz = f["p"][0], f["p"][2]
        in_span = (pz < -ISLAND_HALF and abs(px) <= ISLAND_HALF) or (px > ISLAND_HALF and abs(pz) <= ISLAND_HALF)
        if f.get("fx") and in_span:
            if fx_start_y is None:
                fx_start_y = f["p"][1]
            if fx_start_y < FX_FALL_Y:
                pass                       # 열린 가장자리로 먼저 떨어진 뒤 울타리 평면 아래를 지남 — 울타리와 무관
            else:
                add("fx_jump" if fx_start_y > FX_JUMP_Y else "fx", f, round(fx_start_y, 3))
        else:
            fx_start_y = None
        if f.get("vm"):
            add("vm_house" if str(f["vm"]).startswith("house_trim") else "vm", f, f["vm"])
        if f.get("nm"):
            add("nm", f, f["nm"])
        if f.get("bd"):
            add("bvis", f, f["bd"])
        if f.get("ci"):
            add("ci", f, 1)
        if f.get("cn"):
            add("cn", f, 1)
        os_v = f.get("os")
        if f.get("ob") or (os_v is not None and os_v < 0.0):
            add("offscreen", f, os_v)
        elif os_v is not None and os_v < TEMP["margin"]:
            add("margin", f, os_v)
        v = f["v"]
        hs = math.hypot(v[0], v[2])
        if hs > CANON["run_speed"] + TEMP["spike_h_extra"] or v[1] > JUMP_V + TEMP["spike_up_extra"] \
                or v[1] < -(CANON["max_fall_speed"] + TEMP["spike_down_extra"]):
            add("spike", f, [round(hs, 3), v[1]])
        i = int(f.get("i", 0))
        if not f.get("rc") and not f.get("ch") and i not in skip_ticks:   # ② 측정 제외 = 낙하 복귀 중·카메라 멈춤·복귀 스냅(D-053)
            c, p = f["c"], f["p"]
            chest_d = math.sqrt((c[0] - p[0]) ** 2 + (c[1] - p[1] - CANON["chest_height_m"]) ** 2 + (c[2] - p[2]) ** 2)
            if chest_d < CANON["cam_chest_min_m"]:
                add("cam_close", f, round(chest_d, 3))
        if prev is not None and not is_bad(prev) and int(prev.get("i", -9)) == i - 1 and i not in skip_ticks:
            p0, p1 = prev["p"], f["p"]
            dist = math.sqrt(sum((a - b) ** 2 for a, b in zip(p0, p1)))
            if dist > TEMP["teleport_m"]:
                add("teleport", f, round(dist, 3))
            ang = _angle_deg(prev.get("cf"), f.get("cf"))
            if ang > TEMP["cam_snap_deg"]:
                add("cam_snap", f, round(ang, 2))
        for key, field in (("occlusion", "lp"), ("occlusion_vis", "lv")):
            blocked = f.get(field) == 0 and not f.get("rc")      # 낙하 복귀 중(섬 아래로 떨어짐)은 03-3에서 따로 센다
            if blocked and run_start[key] is None:
                run_start[key] = f
            elif not blocked and run_start[key] is not None:
                occl[key].append((run_start[key], prev))
                run_start[key] = None
        prev = f
    for key in run_start:
        if run_start[key] is not None and prev is not None:
            occl[key].append((run_start[key], prev))
    for key in occl:
        for a, b in occl[key]:
            n = int(b.get("i", 0)) - int(a.get("i", 0)) + 1
            if n / TICK_HZ > TEMP["occlusion_max_s"]:
                hits[key].append({"i": a.get("i"), "seg": a.get("seg", ""), "mut": a.get("mut", ""), "pos": a.get("p"),
                                  "value": round(n / TICK_HZ, 3), "end_i": b.get("i")})
    return hits


def occlusion_runs(frames, field="lp"):
    """시선이 모두 막힌 연속 구간 [(시작 틱, 길이 s, 구간 이름)]"""
    runs = []
    start = None
    last = None
    for f in frames:
        if str(f.get("mut", "")).startswith("restore:"):
            continue
        blocked = f.get(field) == 0
        if blocked and start is None:
            start = f
        elif not blocked and start is not None:
            runs.append((start.get("i"), (int(last.get("i")) - int(start.get("i")) + 1) / TICK_HZ, start.get("seg", "")))
            start = None
        last = f
    if start is not None and last is not None:
        runs.append((start.get("i"), (int(last.get("i")) - int(start.get("i")) + 1) / TICK_HZ, start.get("seg", "")))
    return runs


def camera_metrics(frames, events, seg_prefix=""):
    """카메라 대리 지표(멀미 — 사람 확인 대기): 방향 각속도·각가속도·한 틱 최대 각 변화·yaw 속도·위치 튐(복귀 스냅 제외)"""
    skip = recovery_ticks(events)
    prev = None
    prev_w = None
    out = {"frames": 0, "max_ang_speed_dps": 0.0, "max_ang_accel_dps2": 0.0, "max_step_deg": 0.0, "max_yaw_speed_dps": 0.0,
           "max_pitch_speed_dps": 0.0, "max_pos_step_m": 0.0, "yaw_over_canon_frames": 0, "worst_at": None}
    for f in frames:
        if seg_prefix and not str(f.get("seg", "")).startswith(seg_prefix):
            prev = None
            prev_w = None
            continue
        if f.get("mut") or is_bad(f):
            prev = None
            prev_w = None
            continue
        i = int(f.get("i", 0))
        if prev is not None and int(prev.get("i", -9)) == i - 1 and i not in skip:
            step = _angle_deg(prev.get("cf"), f.get("cf"))
            w = step * TICK_HZ
            out["frames"] += 1
            if step > out["max_step_deg"]:
                out["max_step_deg"] = step
                out["worst_at"] = {"i": i, "seg": f.get("seg"), "pos": f.get("p")}
            out["max_ang_speed_dps"] = max(out["max_ang_speed_dps"], w)
            if prev_w is not None:
                out["max_ang_accel_dps2"] = max(out["max_ang_accel_dps2"], abs(w - prev_w) * TICK_HZ)
            prev_w = w
            if f.get("cy") is not None and prev.get("cy") is not None:
                dy = (f["cy"] - prev["cy"] + math.pi) % (2.0 * math.pi) - math.pi
                ys = abs(math.degrees(dy)) * TICK_HZ
                out["max_yaw_speed_dps"] = max(out["max_yaw_speed_dps"], ys)
                if ys > math.degrees(CANON["cam_max_yaw_speed_rad"]) * 1.01:
                    out["yaw_over_canon_frames"] += 1
            if f.get("cpt") is not None and prev.get("cpt") is not None:
                out["max_pitch_speed_dps"] = max(out["max_pitch_speed_dps"], abs(math.degrees(f["cpt"] - prev["cpt"])) * TICK_HZ)
            pc, cc_ = prev.get("c"), f.get("c")
            out["max_pos_step_m"] = max(out["max_pos_step_m"], math.sqrt(sum((a - b) ** 2 for a, b in zip(pc, cc_))))
        else:
            prev_w = None
        prev = f
    for k in ("max_ang_speed_dps", "max_ang_accel_dps2", "max_step_deg", "max_yaw_speed_dps", "max_pitch_speed_dps", "max_pos_step_m"):
        out[k] = round(out[k], 3)
    return out


def stuck_events(events):
    probes = [e for e in events if e.get("type") == "stuck_probe" and e.get("phase") == "result"]
    stuck = [e for e in probes if not e.get("escaped")]
    nudges = [e for e in events if e.get("type") == "signal" and e.get("name") == "unstuck"]
    return {"probes": len(probes), "stuck": stuck, "watchdog_nudge": [e for e in nudges if e.get("arg") is False],
            "watchdog_to_point": [e for e in nudges if e.get("arg") is True]}


# ---------------------------------------------------------------------------------------------- 고장 시험
def mutation_windows(events):
    wins = []
    open_ = {}
    for e in events:
        if e.get("type") != "mut":
            continue
        name = e.get("name", "")
        if e.get("phase") == "start":
            open_[name] = (int(e.get("i", 0)), e.get("expect", []))
        elif e.get("phase") == "end" and name in open_:
            s, exp = open_.pop(name)
            wins.append({"name": name, "start": s, "end": int(e.get("i", 0)), "expect": list(exp)})
    for name, (s, exp) in open_.items():
        wins.append({"name": name, "start": s, "end": None, "expect": list(exp)})
    return wins


def judge_mutations(frames, events):
    """고장 구간마다 기대 검출기가 그 구간(끝 + 2틱 여유) 안에서 울렸는가. 고장 밖(되돌리기 구간 제외)에서 울린 검출기 = 기준선 오탐"""
    hits = frame_hits(frames, events)
    st = stuck_events(events)
    wins = [w for w in mutation_windows(events) if not w["name"].startswith("A")]
    results = []
    for w in wins:
        lo, hi = w["start"], (w["end"] if w["end"] is not None else 10 ** 9) + 2
        fired = set()
        for det, lst in hits.items():
            if any(h["i"] is not None and lo <= int(h["i"]) <= hi for h in lst):
                fired.add(det)
        if any(lo <= int(e.get("i", -1)) <= hi + 10 for e in st["stuck"]):
            fired.add("stuck")
        exp = w["expect"]
        results.append({"name": w["name"], "expect": exp, "fired": sorted(fired),
                        "pass": (all(d in fired for d in exp) if exp else len(fired) == 0)})
    outside = {}
    for det, lst in hits.items():
        if det in RECORD_ONLY:
            continue                       # 기록 전용 — 고장 밖 값은 오탐이 아니라 잰 값(boko_visual_penetration)
        for h in lst:
            if not h.get("mut"):
                outside.setdefault(det, []).append(h)
    for e in st["stuck"]:
        if not e.get("mut"):
            outside.setdefault("stuck", []).append({"i": e.get("i"), "seg": e.get("seg"), "pos": e.get("pos")})
    return {"windows": results, "baseline_false_positives": {k: len(v) for k, v in outside.items()},
            "baseline_examples": {k: v[:3] for k, v in outside.items()}}


# ---------------------------------------------------------------------------------------------- fixed-fps 확인
def steps_per_frame(frames):
    """같은 프로세스 프레임(pr) 안 물리 틱 수 분포. 고정 실행은 모두 1이어야 한다"""
    dist = {}
    by_pr = {}
    order = []
    for f in frames:
        pr = f.get("pr")
        if pr is None:
            continue
        if pr not in by_pr:
            order.append(pr)
            by_pr[pr] = 0
        by_pr[pr] += 1
    gaps = 0
    for a, b in zip(order, order[1:]):
        if b - a > 1:
            gaps += b - a - 1          # 물리 틱이 없던 프레임 수
    for pr in order:
        dist[by_pr[pr]] = dist.get(by_pr[pr], 0) + 1
    if gaps:
        dist[0] = gaps
    return {str(k): v for k, v in sorted(dist.items())}


def judge_fps(fixed, realtime):
    out = {"fixed": None, "realtime": None, "same_trajectory": None}
    for key, m in (("fixed", fixed), ("realtime", realtime)):
        if not m or not m["frames"]:
            continue
        dts = sorted({f.get("dt") for f in m["frames"] if f.get("dt") is not None})
        out[key] = {"steps_per_frame": steps_per_frame(m["frames"]), "physics_dt_values": dts,
                    "physics_ticks_per_second": m["meta"].get("physics_ticks_per_second")}
    if out["fixed"]:
        d = out["fixed"]["steps_per_frame"]
        out["fixed"]["exactly_one_step_per_frame"] = set(d.keys()) == {"1"}
    if fixed and realtime and fixed["frames"] and realtime["frames"]:
        a = _segment_track(fixed, "fps:walk")
        b = _segment_track(realtime, "fps:walk")
        n = min(len(a), len(b))
        worst = 0.0
        for k in range(n):
            worst = max(worst, math.sqrt(sum((x - y) ** 2 for x, y in zip(a[k], b[k]))))
        fa = [e for e in fixed["events"] if e.get("type") == "fps_final"]
        fb = [e for e in realtime["events"] if e.get("type") == "fps_final"]
        out["same_trajectory"] = {"compared_ticks": n, "max_position_diff_m": round(worst, 6),
                                  "final_fixed": fa[-1]["pos"] if fa else None, "final_realtime": fb[-1]["pos"] if fb else None}
    if out["fixed"] and out["realtime"]:
        out["same_physics_dt"] = out["fixed"]["physics_dt_values"] == out["realtime"]["physics_dt_values"]
    return out


def _segment_track(m, first_seg):
    started = False
    track = []
    for f in m["frames"]:
        if f.get("seg") == first_seg:
            started = True
        if started and str(f.get("seg", "")).startswith("fps:") and _vec(f.get("p")):
            track.append(f["p"])
    return track


# ---------------------------------------------------------------------------------------------- 오디오(Movie Maker AVI)
def parse_avi_audio(path):
    """AVI(RIFF) → {"rate", "channels", "bits", "format", "data"(bytes, 인터리브 PCM), "chunks"(덩어리별 바이트 수)}"""
    with open(path, "rb") as f:
        blob = f.read()
    if blob[:4] != b"RIFF" or blob[8:12] != b"AVI ":
        raise ValueError("not an AVI file")
    streams = []          # [fccType]
    fmt = None
    audio_idx = None
    movi = None

    def walk(start, end, depth):
        nonlocal fmt, audio_idx, movi
        pos = start
        cur_type = None
        while pos + 8 <= end:
            cid = blob[pos:pos + 4]
            size = struct.unpack("<I", blob[pos + 4:pos + 8])[0]
            body = pos + 8
            if cid == b"LIST":
                ltype = blob[body:body + 4]
                lend = min(body + size, len(blob)) if size else len(blob)
                if ltype == b"movi":
                    movi = (body + 4, lend)
                elif ltype in (b"hdrl", b"strl"):
                    walk(body + 4, lend, depth + 1)
                pos = body + size + (size & 1)
                if size == 0:
                    break
                continue
            if cid == b"strh":
                cur_type = blob[body:body + 4]
                streams.append(cur_type)
            elif cid == b"strf" and streams and streams[-1] == b"auds":
                tag, ch, rate, _avg, align, bits = struct.unpack("<HHIIHH", blob[body:body + 16])
                fmt = {"format": tag, "channels": ch, "rate": rate, "align": align, "bits": bits}
                audio_idx = len(streams) - 1
            pos = body + size + (size & 1)

    walk(12, len(blob), 0)
    if fmt is None or movi is None:
        raise ValueError("AVI has no audio stream or no movi list")
    tag = b"%02dwb" % audio_idx
    data = bytearray()
    chunks = []
    pos, end = movi
    while pos + 8 <= len(blob):
        cid = blob[pos:pos + 4]
        size = struct.unpack("<I", blob[pos + 4:pos + 8])[0]
        if cid == b"LIST":
            pos += 12
            continue
        if cid == b"idx1" or cid == b"\x00\x00\x00\x00":
            break
        if cid == tag:
            data += blob[pos + 8:pos + 8 + size]
            chunks.append(size)
        pos += 8 + size + (size & 1)
    out = dict(fmt)
    out["data"] = bytes(data)
    out["chunks"] = chunks
    return out


def pcm_to_peaks(fmt, block):
    """인터리브 PCM → 블록(block 샘플 프레임)마다 채널 통틀어 |값| 최대(0~1). (값 배열도 함께 — 정밀 측정용, 채널 최대 절대값 모노)"""
    bits, ch, tag = fmt["bits"], fmt["channels"], fmt["format"]
    raw = fmt["data"]
    if tag == 3 and bits == 32:
        arr = array("f")
        arr.frombytes(raw[: len(raw) // 4 * 4])
        scale = 1.0
    elif bits == 16:
        arr = array("h")
        arr.frombytes(raw[: len(raw) // 2 * 2])
        scale = 32768.0
    elif bits == 32:
        arr = array("i")
        arr.frombytes(raw[: len(raw) // 4 * 4])
        scale = 2147483648.0
    elif bits == 24:
        vals = [int.from_bytes(raw[k:k + 3], "little", signed=True) for k in range(0, len(raw) - 2, 3)]
        arr = array("i", vals)
        scale = 8388608.0
    else:
        raise ValueError("unsupported PCM %d bit tag %d" % (bits, tag))
    if sys.byteorder != "little" and arr.itemsize > 1:
        arr.byteswap()
    n_frames = len(arr) // ch
    step = block * ch
    peaks = []
    for k in range(0, n_frames * ch, step):
        seg = arr[k:k + step]
        if not seg:
            break
        peaks.append(max(max(seg), -min(seg)) / scale)
    return peaks, arr, scale


def db(x):
    return 20.0 * math.log10(x) if x > 1e-12 else -240.0


def find_onset(env, at_block, pre_blocks=25, post_blocks=250, floor_dbfs=-60.0, rise_db=6.0):
    """기대 블록(at_block) 근처에서 소리가 시작한 첫 블록. 기준 = 앞 pre_blocks 블록 최대. 없으면 None"""
    lo = max(0, at_block - pre_blocks)
    base = max(env[lo:max(lo + 1, at_block - 3)]) if at_block - 3 > lo else 0.0
    floor = 10 ** (floor_dbfs / 20.0)
    need = max(base * (10 ** (rise_db / 20.0)), floor)
    for k in range(max(0, at_block - 3), min(len(env), at_block + post_blocks)):
        if env[k] >= need:
            return k
    return None


def audible_onset(env, start, peak, below_peak_db=20.0, max_blocks=400):
    """들리는 시작 = 시작(start)부터 그 소리 피크보다 below_peak_db dB 낮은 수준에 처음 닿는 블록(작게 시작하는 소리 — 앞부분이 −40 dBFS 아래로
    길게 끄는 효과음 — 의 체감 시작). 시작 블록 자체가 이미 그 수준이면 start"""
    th = peak * (10 ** (-below_peak_db / 20.0))
    for k in range(start, min(len(env), start + max_blocks)):
        if env[k] >= th:
            return k
    return start


def analyze_audio(mode, write_wav=True):
    path = os.path.join(mode["dir"], "movie.avi")
    res = {"mode": mode["name"], "ok": False}
    if not os.path.isfile(path):
        res["error"] = "movie.avi missing"
        return res
    try:
        fmt = parse_avi_audio(path)
    except (ValueError, OSError, struct.error) as ex:
        res["error"] = "avi parse failed: %s" % ex
        return res
    rate, ch = fmt["rate"], fmt["channels"]
    block = max(1, rate // 1000)                      # 1 ms 블록
    env, arr, scale = pcm_to_peaks(fmt, block)
    spf = rate / TICK_HZ
    if write_wav and fmt["bits"] in (16,) and fmt["format"] == 1:
        with wave.open(os.path.join(mode["dir"], "audio.wav"), "wb") as w:
            w.setnchannels(ch)
            w.setsampwidth(2)
            w.setframerate(rate)
            w.writeframes(fmt["data"])
    res.update({"ok": True, "rate": rate, "channels": ch, "bits": fmt["bits"], "frames_of_audio": len(fmt["chunks"]),
                "samples_per_frame": spf, "duration_s": round(len(env) * block / rate, 3),
                "overall_peak_dbfs": round(db(max(env) if env else 0.0), 2)})
    events = mode["events"]

    def blk(df):
        return int(round(df * spf / block))

    def peak_after(onset_blk, ms=300):
        seg = env[onset_blk:onset_blk + ms]
        return max(seg) if seg else 0.0

    def rms_after(onset_blk, ms=100):
        s0 = onset_blk * block * ch
        s1 = min(len(arr), s0 + int(ms * rate / 1000) * ch)
        if s1 <= s0:
            return 0.0
        acc = 0.0
        for x in arr[s0:s1]:
            acc += float(x) * float(x)
        return math.sqrt(acc / (s1 - s0)) / scale

    # 맞춤 신호음(프레임 ↔ 샘플 정렬 확인)
    beeps = [e for e in events if e.get("type") == "beep"]
    if beeps:
        b0 = blk(int(beeps[0]["df"]))
        on = find_onset(env, b0)
        res["sync_beep"] = {"df": beeps[0]["df"], "onset_offset_ms": (on - b0) * block * 1000.0 / rate if on is not None else None,
                            "peak_dbfs": round(db(peak_after(on, 40)), 2) if on is not None else None}
    # 효과음 요청마다
    sounds = []
    sfx_events = [e for e in events if e.get("type") == "signal" and e.get("name") == "sfx"]
    inputs = [e for e in events if e.get("type") in ("key", "mouse") and e.get("down") is not None]
    muted = [e for e in events if e.get("type") == "mut" and e.get("name") == "A2_jump_sound_off"]
    for e in events:
        if not (e.get("type") == "signal" and e.get("name") == "sfx"):
            continue
        ref = str(e.get("arg"))
        df = int(e["df"])
        seg = e.get("seg", "")
        kind = _sound_kind(ref, seg)
        trig = _trigger(kind, df, inputs, events)
        on = find_onset(env, blk(df))
        item = {"ref": ref, "kind": kind, "seg": seg, "df": df, "i": e.get("i"), "trigger": trig.get("what"),
                "found": on is not None,
                "overlap": any(0 < df - int(o["df"]) <= OVERLAP_FRAMES for o in sfx_events if o is not e)}
        if on is not None:
            pk = peak_after(on)
            aud = audible_onset(env, on, pk)
            item["onset_s"] = round(aud * block / rate, 4)
            item["start_s"] = round(on * block / rate, 4)
            item["mix_latency_ms"] = round((aud - blk(df)) * block * 1000.0 / rate, 1)
            item["start_mix_latency_ms"] = round((on - blk(df)) * block * 1000.0 / rate, 1)
            if trig.get("df") is not None:
                item["latency_ms"] = round((aud - blk(int(trig["df"]))) * block * 1000.0 / rate, 1)
                item["start_latency_ms"] = round((on - blk(int(trig["df"]))) * block * 1000.0 / rate, 1)
            item["peak_dbfs"] = round(db(pk), 2)
            item["rms100_dbfs"] = round(db(rms_after(on)), 2)
            item["clip"] = db(pk) > TEMP["clip_dbfs"]
            item["audible"] = db(pk) >= TEMP["audible_dbfs"]
        item["muted_by_mutation"] = any(abs(int(m.get("df", -99)) - df) <= 1 for m in muted)
        sounds.append(item)
    res["sounds"] = sounds
    res["by_kind"] = _sound_table(sounds)
    res["footsteps"] = {"walk": _intervals(sounds, "foot_walk"), "run": _intervals(sounds, "foot_run")}
    return res


def _sound_kind(ref, seg):
    if ref.endswith("foot_grass"):
        return "foot_run" if seg == "snd:run" else ("foot_walk" if seg == "snd:walk" else "foot_other")
    if ref.endswith("ui_tap"):
        return "button"
    if ref.endswith("jump"):
        return "jump"
    if ref.endswith("interact"):
        return "interact"
    if ref.endswith("land"):
        return "cloud_pop" if seg == "snd:fall" else "land"
    return ref


def _trigger(kind, df, inputs, events):
    """입력 → 소리 지연의 기준 순간: 단추 = 마우스 뗌, 점프 = Space 누름, 말 걸기 = E 누름, 착지·구름 퐁 = 그 신호(입력 없음)"""
    want = {"button": ("mouse", None), "jump": ("key", "SPACE"), "interact": ("key", "E")}.get(kind)
    if want:
        best = None
        for e in inputs:
            if e.get("type") != want[0] or int(e.get("df", -1)) > df or df - int(e.get("df", -1)) > 30:
                continue
            if want[0] == "mouse" and (e.get("button") != 1 or e.get("down") is not False):
                continue
            if want[0] == "key" and (e.get("key") != want[1] or e.get("down") is not True):
                continue
            best = e
        if best is not None:
            return {"what": "%s %s" % (want[0], want[1] or "left release"), "df": best["df"]}
        return {"what": "input not found"}
    sig = {"land": "landed", "cloud_pop": "cloud_popped"}.get(kind)
    if sig:
        for e in events:
            if e.get("type") == "signal" and e.get("name") == sig and abs(int(e.get("df", -99)) - df) <= 1:
                return {"what": "signal %s" % sig, "df": e["df"]}
    return {"what": "none (distance-based)"}


def _sound_table(sounds):
    table = {}
    for s in sounds:
        t = table.setdefault(s["kind"], {"count": 0, "found": 0, "peaks": [], "rms": [], "latency": [], "mix": [], "clip": 0, "inaudible": 0})
        t["count"] += 1
        if not s["found"]:
            continue
        t["found"] += 1
        t["peaks"].append(s["peak_dbfs"])
        t["rms"].append(s["rms100_dbfs"])
        if "latency_ms" in s and not s.get("overlap"):
            t["latency"].append(s["latency_ms"])
        if "start_latency_ms" in s and not s.get("overlap"):
            t.setdefault("start_latency", []).append(s["start_latency_ms"])
        t["mix"].append(s["mix_latency_ms"])
        t["clip"] += 1 if s.get("clip") else 0
        t["inaudible"] += 0 if s.get("audible") else 1
    out = {}
    for k, t in table.items():
        out[k] = {"count": t["count"], "found": t["found"], "missing": t["count"] - t["found"], "clip": t["clip"], "inaudible": t["inaudible"],
                  "peak_dbfs_max": max(t["peaks"]) if t["peaks"] else None,
                  "peak_dbfs_median": round(statistics.median(t["peaks"]), 2) if t["peaks"] else None,
                  "rms100_dbfs_median": round(statistics.median(t["rms"]), 2) if t["rms"] else None,
                  "latency_ms_max": max(t["latency"]) if t["latency"] else None,
                  "latency_ms_median": round(statistics.median(t["latency"]), 1) if t["latency"] else None,
                  "start_latency_ms_max": max(t["start_latency"]) if t.get("start_latency") else None,
                  "overlapped": sum(1 for s in sounds if s["kind"] == k and s.get("overlap")),
                  "mix_latency_ms_max": max(t["mix"]) if t["mix"] else None,
                  "vs_target_db": round(statistics.median(t["peaks"]) - CANON["sfx_peak_target_dbfs"], 2) if t["peaks"] else None}
    return out


def _intervals(sounds, kind):
    on = [s["onset_s"] for s in sounds if s["kind"] == kind and s["found"]]
    gaps = [round(b - a, 4) for a, b in zip(on, on[1:])]
    req = [s["df"] for s in sounds if s["kind"] == kind]
    req_gaps = [round((b - a) / TICK_HZ, 4) for a, b in zip(req, req[1:])]
    return {"n": len(on), "intervals_s": gaps, "median_s": round(statistics.median(gaps), 4) if gaps else None,
            "request_intervals_median_s": round(statistics.median(req_gaps), 4) if req_gaps else None}


def judge_audio(res, mutation=False):
    """소리 행 판정. mutation = 고장 시험 실행(클리핑·안 들림이 **검출돼야** 통과)"""
    rows = {}
    if not res.get("ok"):
        for r in ("snd-1", "snd-2", "snd-3", "snd-4", "snd-5", "snd-5a", "snd-6"):
            rows[r] = {"status": "자동 불가", "reason": res.get("error", "no audio")}
        return rows
    bk = res["by_kind"]
    lat_max = TEMP["sound_latency_ms"]

    def basic(kind, need_latency):
        t = bk.get(kind)
        if not t:
            return {"status": "문제", "reason": "no %s sound request recorded" % kind}
        probs = []
        if t["missing"]:
            probs.append("%d/%d not heard" % (t["missing"], t["count"]))
        if t["inaudible"]:
            probs.append("%d below %.0f dBFS" % (t["inaudible"], TEMP["audible_dbfs"]))
        if t["clip"]:
            probs.append("%d clipping (> %.0f dBFS)" % (t["clip"], TEMP["clip_dbfs"]))
        if need_latency and t["latency_ms_max"] is not None and t["latency_ms_max"] > lat_max:
            probs.append("latency %.0f ms > %.0f ms" % (t["latency_ms_max"], lat_max))
        return {"status": "문제" if probs else "통과", "reason": "; ".join(probs), "table": t}

    rows["snd-1"] = basic("foot_walk", False)
    rows["snd-2"] = basic("foot_run", False)
    fw, fr = res["footsteps"]["walk"], res["footsteps"]["run"]
    tol = TEMP["foot_interval_tol_s"]
    if fw["median_s"] is not None and abs(fw["median_s"] - CANON["foot_walk_interval_s"]) > tol:
        rows["snd-1"]["status"] = "문제"
        rows["snd-1"]["reason"] += "; walk interval %.3f s vs %.3f s" % (fw["median_s"], CANON["foot_walk_interval_s"])
    if fr["median_s"] is not None and (abs(fr["median_s"] - CANON["foot_run_interval_s"]) > tol
                                       or (fw["median_s"] is not None and fr["median_s"] >= fw["median_s"])):
        rows["snd-2"]["status"] = "문제"
        rows["snd-2"]["reason"] += "; run interval %.3f s vs %.3f s" % (fr["median_s"], CANON["foot_run_interval_s"])
    rows["snd-3"] = basic("jump", True)
    rows["snd-4"] = basic("land", True)
    rows["snd-5"] = basic("interact", True)
    rows["snd-5a"] = basic("cloud_pop", True)
    rows["snd-6"] = basic("button", True)
    if mutation:
        clip_detected = sum(t["clip"] for t in bk.values())
        muted = [s for s in res["sounds"] if s.get("muted_by_mutation")]
        missing_detected = [s for s in muted if not s["found"]]
        return {"clip_detector": {"pass": clip_detected > 0, "clipped_sounds": clip_detected},
                "missing_detector": {"pass": bool(muted) and len(missing_detected) == len(muted), "muted": len(muted),
                                     "detected_missing": len(missing_detected)}}
    return rows


# ---------------------------------------------------------------------------------------------- 행 판정
ROW_SEGS = {
    "02-1": ["02-1:"], "02-2": ["02-2:"], "02-3": ["02-3:"], "02-4": ["02-4:"], "02-8": ["02-8:"], "02-9": ["02-9:"], "02-10": ["02-10:"],
    "02-11": ["02-11:"], "02-12a": ["02-12a:"], "02-13": ["02-13:"], "02-6": ["02-6:"], "02-7": ["02-7:"], "03-2": ["03-2:", "02-8:", "02-9:", "02-11:"],
    "03-3": ["02-6:", "02-7:"],
    "03-4": ["03-4:"], "03-5": ["03-5:"], "03-6": ["03-6:"], "03-7": ["03-7:"],
}
ROW_DETECTORS = {
    "02-1": ["pen", "fx"], "02-2": ["pen", "fx"], "02-3": ["pen", "hv", "vm_house"], "02-4": ["pen", "vm"], "02-8": ["pen"], "02-9": ["pen"],
    "02-10": ["pen"], "02-11": ["pen"], "02-12a": [], "02-13": ["fx", "fx_jump"], "02-6": ["offscreen"], "02-7": ["offscreen"],
    "03-2": ["offscreen", "ci", "cn"], "03-4": ["ci", "cn", "occlusion", "offscreen"], "03-5": ["ci", "cn", "occlusion", "offscreen"],
    "03-6": [], "03-7": ["ci", "cn"], "03-3": ["offscreen", "ci", "cn"],
}


def _in_segs(seg, prefixes):
    return any(str(seg).startswith(p) for p in prefixes) and not str(seg).endswith(":move")


def judge_rows(modes, trusted):
    """modes = {이름: 모드 자료}. trusted = 고장 시험을 통과한 검출기 집합(아니면 그 검출기 결과를 쓰지 않는다)"""
    rows = {}
    scripts = modes.get("scripts")
    bots = [m for k, m in sorted(modes.items()) if k.startswith("bot_s")]
    all_judged = [m for m in [scripts] + bots if m]
    hits_by_mode = {m["name"]: frame_hits(m["frames"], m["events"]) for m in all_judged}
    checks = {}
    if scripts:
        for e in scripts["events"]:
            if e.get("type") == "check":
                checks.setdefault(e.get("row"), []).append(e)
    for row, prefixes in ROW_SEGS.items():
        r = {"row": row, "checks": checks.get(row, []), "detector_hits": {}, "untrusted": []}
        if scripts:
            hits = hits_by_mode[scripts["name"]]
            for det in ROW_DETECTORS.get(row, []):
                if det not in trusted:
                    r["untrusted"].append(det)
                    continue
                lst = [h for h in hits[det] if _in_segs(h["seg"], prefixes)]
                if det == "fx" and row != "02-13":
                    lst = [h for h in lst if not str(h["seg"]).startswith("02-13")]
                r["detector_hits"][det] = {"count": len(lst), "examples": lst[:3]}
        if row in ("02-6", "02-7"):
            r["checks"] = r["checks"] + [c for c in checks.get("03-3", []) if str(c.get("name", "")).startswith(row)]
        rows[row] = r
    # 02-5 끼임 · 02-12 자유 이동(봇 + 대본 전체)
    stuck_all, nudge, to_point, probes = [], [], [], 0
    for m in all_judged:
        st = stuck_events(m["events"])
        probes += st["probes"]
        for e in st["stuck"]:
            stuck_all.append(dict(e, mode=m["name"]))
        nudge += [dict(e, mode=m["name"]) for e in st["watchdog_nudge"]]
        to_point += [dict(e, mode=m["name"]) for e in st["watchdog_to_point"]]
    rows["02-5"] = {"row": "02-5", "stuck": stuck_all, "stuck_probes": probes, "watchdog_nudge": len(nudge), "watchdog_to_point": len(to_point),
                    "watchdog_examples": (nudge + to_point)[:5], "checks": [], "detector_hits": {}, "untrusted": [] if "stuck" in trusted else ["stuck"]}
    free = {"row": "02-12", "checks": checks.get("02-12", []), "detector_hits": {}, "untrusted": [], "per_seed": {}}
    for det in ("teleport", "spike", "nan", "nm", "pen", "hv", "fx", "vm", "vm_house"):
        if det not in trusted:
            free["untrusted"].append(det)
            continue
        tot = []
        for m in bots:
            tot += [dict(h, mode=m["name"]) for h in hits_by_mode[m["name"]][det]]
        if scripts and det in ("nm", "pen", "teleport", "spike", "nan"):
            tot += [dict(h, mode=scripts["name"]) for h in hits_by_mode[scripts["name"]][det] if str(h["seg"]).startswith("02-12:")]
        free["detector_hits"][det] = {"count": len(tot), "examples": tot[:3], "episodes": _episodes(tot)}
    for m in bots:
        npc = (m["meta"].get("counters") or {}).get("npc_interacted", {})
        free["per_seed"][m["name"]] = {"npc_interacted": npc, "ticks": m["meta"].get("ticks"), "minutes": round(len(m["frames"]) / TICK_HZ / 60.0, 2),
                                       "recoveries": (m["meta"].get("counters") or {}).get("recoveries"),
                                       "key_reasserts": m["meta"].get("key_reasserts")}
    rows["02-12"] = free
    # 03-1 화면 이탈(모든 대본·봇 매 프레임) · 카메라 안 · 카메라 ↔ 가슴 1.0 m(cam_close — GAME_DESIGN §4.1.3 ②, Q-FX3-2)
    scr = {"row": "03-1", "checks": [], "detector_hits": {}, "untrusted": []}
    for det in ("offscreen", "margin", "ci", "cn", "cam_close"):
        if det not in trusted and det != "margin":
            scr["untrusted"].append(det)
            continue
        tot = []
        for m in all_judged:
            tot += [dict(h, mode=m["name"]) for h in hits_by_mode[m["name"]][det]]
        scr["detector_hits"][det] = {"count": len(tot), "examples": tot[:3]}
    scr["frames_judged"] = sum(len(m["frames"]) for m in all_judged)
    rows["03-1"] = scr
    # 02-13: 봇이 울타리 앞에서 뛰다 넘은 일 — 정본 v0.4.1(D-053) "울타리는 넘을 수 없는 경계" → 한 번이라도 있으면 문제
    jumps = []
    for m in bots:
        jumps += [dict(h, mode=m["name"]) for h in hits_by_mode[m["name"]]["fx_jump"]]
    rows["02-13"]["bot_jump_over_episodes"] = _episodes(jumps)
    # 03-3 떨어지는 동안 시선: 섬 아래로 떨어지면 섬 몸통이 가린다(설계상 카메라는 위에 멈춤) — 관찰로 센다
    fall_frames = [f for m in all_judged for f in m["frames"] if f.get("rc")]
    rows["03-3"]["fall_frames"] = len(fall_frames)
    rows["03-3"]["fall_frames_fully_blocked"] = sum(1 for f in fall_frames if f.get("lp") == 0)
    rows["03-3"]["fall_frames_offscreen"] = sum(1 for f in fall_frames if f.get("ob") or (f.get("os") is not None and f["os"] < 0.0))
    # 03-4·03-5 가림 연속 시간
    for row in ("03-4", "03-5"):
        if scripts:
            fr = [f for f in scripts["frames"] if _in_segs(f.get("seg", ""), ROW_SEGS[row])]
            runs = occlusion_runs(fr, "lp")
            runs_v = occlusion_runs(fr, "lv")
            rows[row]["occlusion_longest_s"] = max([r[1] for r in runs], default=0.0)
            rows[row]["occlusion_vis_longest_s"] = max([r[1] for r in runs_v], default=0.0)
            rows[row]["occlusion_runs"] = [r for r in runs if r[1] >= 0.1][:10]
            rows[row]["occlusion_vis_runs"] = [r for r in runs_v if r[1] >= 0.1][:10]
            rows[row]["blocked_frames"] = sum(1 for f in fr if f.get("lp") == 0)
            rows[row]["frames"] = len(fr)
    # 03-6·03-7 대리 지표
    for row in ("03-6", "03-7"):
        if scripts:
            rows[row]["camera_metrics"] = {p: camera_metrics(scripts["frames"], scripts["events"], p) for p in
                                           sorted({str(f.get("seg")) for f in scripts["frames"] if str(f.get("seg", "")).startswith(row + ":")
                                                   and not str(f.get("seg")).endswith(":move")})}
    allcam = {}
    for m in all_judged:
        allcam[m["name"]] = camera_metrics(m["frames"], m["events"])
    rows["03-6"]["camera_metrics_all_runs"] = allcam
    snaps = []
    for m in all_judged:
        snaps += [dict(h, mode=m["name"]) for h in hits_by_mode[m["name"]]["cam_snap"]]
    rows["03-6"]["cam_snaps"] = {"count": len(snaps), "max_deg": max([h["value"] for h in snaps], default=0.0),
                                 "episodes": _episodes(snaps), "examples": sorted(snaps, key=lambda h: -h["value"])[:5]}
    for row, r in rows.items():
        r["status"], r["reason"], r["severity_hint"] = _row_status(row, r)
    return rows


def boko_visual_penetration(modes):
    """F-9 기록 전용: 모드마다 보코 보이는 메시 침투 깊이(bd) — 틱 수(깊이 > 0 · 구간별)·최대·가장 깊은 예. 고장 구간(mut)은 따로"""
    out = {}
    for name, m in sorted(modes.items()):
        if not m["frames"]:
            continue
        normal, mutated = [], []
        for f in m["frames"]:
            d = f.get("bd")
            if not d:
                continue
            item = (float(d), f.get("i"), f.get("seg", ""), f.get("p"))
            (mutated if f.get("mut") else normal).append(item)
        rec = {"frames": len(m["frames"]), "ticks": len(normal), "max_m": round(max([x[0] for x in normal], default=0.0), 3),
               "bands": {">%.3f" % b: sum(1 for x in normal if x[0] > b) for b in BVIS_BANDS},
               "deepest": [{"depth": x[0], "i": x[1], "seg": x[2], "pos": x[3]} for x in sorted(normal, key=lambda x: -x[0])[:5]]}
        if mutated:
            rec["mutation_ticks"] = len(mutated)
            rec["mutation_max_m"] = round(max(x[0] for x in mutated), 3)
        out[name] = rec
    return out


def _episodes(hits):
    """연속 틱 묶음 수·가장 긴 묶음(틱)"""
    eps = []
    last = None
    for h in sorted(hits, key=lambda x: (x.get("mode", ""), int(x.get("i") or 0))):
        key = (h.get("mode", ""), int(h.get("i") or 0))
        if last is not None and key[0] == last[0] and key[1] == last[1] + 1:
            eps[-1]["n"] += 1
        else:
            eps.append({"mode": key[0], "i": key[1], "n": 1, "seg": h.get("seg"), "pos": h.get("pos"), "value": h.get("value")})
        last = key
    return {"count": len(eps), "longest_ticks": max([e["n"] for e in eps], default=0), "first": eps[:5]}


def _row_status(row, r):
    if row in ("03-6", "03-7"):
        bad = [c for c in r.get("checks", []) if not c.get("pass")]
        if bad:
            return "문제", "; ".join("%s=%s" % (c.get("name"), c.get("value")) for c in bad), "하"
        return "대리 지표만(사람 확인 대기)", "angular-speed proxies recorded", ""
    probs = []
    sev = []
    for c in r.get("checks", []):
        if not c.get("pass"):
            probs.append("check %s=%s (expect %s)" % (c.get("name"), c.get("value"), c.get("expect")))
            sev.append("중")
    for det, d in r.get("detector_hits", {}).items():
        if d["count"]:
            probs.append("%s %d" % (det, d["count"]))
            sev.append(SEVERITY_HINT.get(det, "중"))
    if row == "02-13" and (r.get("bot_jump_over_episodes") or {}).get("count"):
        probs.append("bot jumped over the fence %d times" % r["bot_jump_over_episodes"]["count"])
        sev.append("중")
    if row == "02-5" and r.get("stuck"):
        probs.append("stuck %d" % len(r["stuck"]))
        sev.append("상")
    if row in ("03-4", "03-5") and r.get("occlusion_longest_s", 0.0) > TEMP["occlusion_max_s"]:
        probs.append("longest full occlusion %.2f s" % r["occlusion_longest_s"])
        sev.append("중")
    if row == "02-12":
        for name, ps in r.get("per_seed", {}).items():
            npc = ps.get("npc_interacted") or {}
            if not (npc.get("test_guide") and npc.get("test_builder")):
                probs.append("%s: not both NPCs opened (%s)" % (name, npc))
                sev.append("중")
    if r.get("untrusted"):
        probs.append("detector not trusted (mutation failed): %s" % ",".join(r["untrusted"]))
    order = {"상": 0, "중": 1, "하": 2}
    if not probs:
        return "통과", "", ""
    return "문제", "; ".join(probs), (sorted(sev, key=lambda s: order.get(s, 3))[0] if sev else "")


# ---------------------------------------------------------------------------------------------- 요약
def analyze(run_dir):
    run = read_json(os.path.join(run_dir, "run.json"))
    modes = {}
    for name in sorted(os.listdir(run_dir)):
        p = os.path.join(run_dir, name)
        if os.path.isdir(p) and os.path.isfile(os.path.join(p, "events.jsonl")):
            modes[name] = load_mode(p)
    summary = {"run": run, "modes": {}, "thresholds": {"canon": CANON, "temporary": TEMP}}
    for name, m in modes.items():
        summary["modes"][name] = {"frames": len(m["frames"]), "events": len(m["events"]), "launch": m["launch"],
                                  "ok": m["meta"].get("ok"), "game_minutes": round(len(m["frames"]) / TICK_HZ / 60.0, 2),
                                  "wall_ms": m["meta"].get("wall_ms"), "shots": m["meta"].get("shots"), "window": m["meta"].get("window"),
                                  "key_reasserts": m["meta"].get("key_reasserts"), "probe": m["meta"].get("probe")}
    # 고장 시험 → 믿을 수 있는 검출기
    trusted = set()
    mut = modes.get("mutation")
    if mut:
        jm = judge_mutations(mut["frames"], mut["events"])
        summary["mutation"] = jm
        det_ok = {}
        for w in jm["windows"]:
            for d in w["expect"]:
                det_ok.setdefault(d, True)
                det_ok[d] = det_ok[d] and (d in w["fired"])
        trusted = {d for d, ok in det_ok.items() if ok}
        if "offscreen" in trusted:
            trusted.add("margin")          # 같은 화면 좌표 값(os)의 더 엄한 문턱 — offscreen 고장 시험으로 함께 확인
        if "vm" in trusted:
            trusted.add("vm_house")        # 같은 보이는 메시 세계(집 꾸밈 몸 — M1에서 문을 지나며 울림)
        if "fx" in trusted:
            trusted.add("fx_jump")         # 같은 울타리 평면 값(시작 높이로만 나눔)

    summary["trusted_detectors"] = sorted(trusted)
    summary["boko_visual_penetration"] = boko_visual_penetration(modes)
    summary["fps_check"] = judge_fps(modes.get("fps"), modes.get("fps_rt"))
    summary["rows"] = judge_rows(modes, trusted)
    if "audio" in modes:
        a = analyze_audio(modes["audio"])
        summary["audio"] = a
        summary["audio_rows"] = judge_audio(a)
    if "audio_mutation" in modes:
        am = analyze_audio(modes["audio_mutation"])
        summary["audio_mutation"] = {"analysis": am, "detectors": judge_audio(am, mutation=True)}
    summary["shots"] = {name: [e for e in m["events"] if e.get("type") == "shot"] for name, m in modes.items()}
    with open(os.path.join(run_dir, "summary.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=1, default=str)
    with open(os.path.join(run_dir, "summary.md"), "w", encoding="utf-8") as f:
        f.write(render_md(summary))
    return summary


def render_md(s):
    L = []
    run = s.get("run", {})
    L.append("# 자동 대리 점검 요약 — %s" % run.get("run_id", "?"))
    L.append("")
    L.append("커밋 `%s`(dirty=%s) · %s · 창 %s · 모드 %s" % (run.get("commit"), run.get("dirty"), run.get("godot"), run.get("size"), run.get("modes")))
    L.append("")
    L.append("## 실행")
    L.append("")
    L.append("| 모드 | 끝남 | 게임 분 | 벽시계 s | 프레임 | 스크린샷 | 다시 누른 키 |")
    L.append("|---|---|---|---|---|---|---|")
    for name, m in s.get("modes", {}).items():
        L.append("| %s | %s | %s | %s | %s | %s | %s |" % (name, m.get("ok"), m.get("game_minutes"), round((m.get("wall_ms") or 0) / 1000.0, 1),
                                                       m.get("frames"), m.get("shots"), m.get("key_reasserts")))
    L.append("")
    fps = s.get("fps_check", {})
    L.append("## fixed-fps 확인")
    L.append("")
    L.append("```")
    L.append(json.dumps(fps, ensure_ascii=False, indent=1))
    L.append("```")
    if "mutation" in s:
        L.append("")
        L.append("## 검출기 고장 시험")
        L.append("")
        L.append("| 고장 | 기대 검출기 | 울린 검출기 | 결과 |")
        L.append("|---|---|---|---|")
        for w in s["mutation"]["windows"]:
            L.append("| %s | %s | %s | %s |" % (w["name"], ",".join(w["expect"]) or "(없음)", ",".join(w["fired"]) or "-", "통과" if w["pass"] else "실패"))
        L.append("")
        L.append("기준선 오탐(고장 밖에서 울림): %s" % json.dumps(s["mutation"]["baseline_false_positives"], ensure_ascii=False))
        L.append("")
        L.append("믿을 수 있는 검출기: %s" % ", ".join(s.get("trusted_detectors", [])))
    if "audio_mutation" in s:
        L.append("")
        L.append("오디오 고장 시험: %s" % json.dumps(s["audio_mutation"]["detectors"], ensure_ascii=False))
    if s.get("boko_visual_penetration"):
        L.append("")
        L.append("## 보코 보이는 메시 침투 깊이(기록 전용 — 판정에 쓰지 않음, F-9)")
        L.append("")
        L.append("| 모드 | 틱 | 침투 틱(> 0.005 m) | %s | 최대 m | 가장 깊은 곳 | 고장 구간 틱 · 최대 m |" % " | ".join("> %.3f m" % b for b in BVIS_BANDS))
        L.append("|---|---|---|%s---|---|---|" % ("---|" * len(BVIS_BANDS)))
        for name, b in s["boko_visual_penetration"].items():
            deep = b["deepest"][0] if b["deepest"] else None
            L.append("| %s | %s | %s | %s | %s | %s | %s |" % (name, b["frames"], b["ticks"], " | ".join(str(v) for v in b["bands"].values()),
                                                         b["max_m"], ("%s @%s %s" % (deep["seg"], deep["i"], deep["pos"])) if deep else "-",
                                                         ("%s · %s" % (b.get("mutation_ticks"), b.get("mutation_max_m"))) if "mutation_ticks" in b else "-"))
    L.append("")
    L.append("## 행별")
    L.append("")
    L.append("| 행 | 결과 | 심각도 제안 | 사유 |")
    L.append("|---|---|---|---|")
    for row in sorted(s.get("rows", {})):
        r = s["rows"][row]
        L.append("| %s | %s | %s | %s |" % (row, r.get("status"), r.get("severity_hint", ""), str(r.get("reason", "")).replace("|", "/")[:400]))
    if "audio_rows" in s:
        L.append("")
        L.append("## 소리")
        L.append("")
        L.append("| 행 | 결과 | 사유 |")
        L.append("|---|---|---|")
        for row in sorted(s["audio_rows"]):
            r = s["audio_rows"][row]
            L.append("| %s | %s | %s |" % (row, r.get("status"), r.get("reason", "")))
        a = s.get("audio", {})
        L.append("")
        L.append("| 종류 | 요청 | 들림 | 피크 최대 dBFS | 피크 중앙 dBFS | −6 dBFS와 차이 | RMS100 중앙 | 지연 최대 ms | 섞임 지연 최대 ms | 클리핑 |")
        L.append("|---|---|---|---|---|---|---|---|---|---|")
        for k, t in sorted(a.get("by_kind", {}).items()):
            L.append("| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (k, t["count"], t["found"], t["peak_dbfs_max"], t["peak_dbfs_median"],
                                                                           t["vs_target_db"], t["rms100_dbfs_median"], t["latency_ms_max"],
                                                                           t["mix_latency_ms_max"], t["clip"]))
        L.append("")
        L.append("발소리 간격: %s · 맞춤 신호음: %s" % (json.dumps(a.get("footsteps"), ensure_ascii=False), json.dumps(a.get("sync_beep"), ensure_ascii=False)))
    L.append("")
    return "\n".join(L) + "\n"


def main(argv):
    if len(argv) != 2 or not os.path.isdir(argv[1]):
        print("usage: analyze_playcheck.py <run dir>", file=sys.stderr)
        return 2
    s = analyze(argv[1])
    bad = [r for r, v in s["rows"].items() if v.get("status") == "문제"]
    print("AUTO_PLAYCHECK_ANALYSIS rows=%d problems=%d trusted=%s" % (len(s["rows"]), len(bad), ",".join(s.get("trusted_detectors", []))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
