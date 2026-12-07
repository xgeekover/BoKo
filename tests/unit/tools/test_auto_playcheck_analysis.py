#!/usr/bin/env python3
"""자동 대리 점검 분석기(tools/development/auto_playcheck/analyze_playcheck.py) 단위 시험 — Godot 없이(파이썬 표준 라이브러리 unittest).
실행: python3 -I -m unittest discover -s tests/unit/tools -p 'test_auto_playcheck*.py'
견본은 이 파일이 손으로 만든다(합성 AVI·합성 프레임 기록) — 검출기가 **넣은 고장을 잡는지**(판별력)와 정상 견본에서 울리지 않는지를 함께 본다.
"""
import json
import math
import os
import struct
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.normpath(os.path.join(HERE, "..", "..", "..", "tools", "development", "auto_playcheck")))
import analyze_playcheck as ap  # noqa: E402

RATE = 48000
SPF = RATE // 60


def _chunk(cid, data):
    return cid + struct.pack("<I", len(data)) + data + (b"\0" if len(data) & 1 else b"")


def _list(kind, body):
    return b"LIST" + struct.pack("<I", len(body) + 4) + kind + body


def make_avi(path, frames_audio, ch=2):
    """Godot MovieWriterMJPEG 모양(hdrl/strl 두 개 — vids·auds, movi 안 00dc·01wb 번갈아)의 최소 AVI"""
    avih = _chunk(b"avih", b"\0" * 56)
    strl_v = _list(b"strl", _chunk(b"strh", b"vids" + b"MJPG" + b"\0" * 48) + _chunk(b"strf", b"\0" * 40))
    strl_a = _list(b"strl", _chunk(b"strh", b"auds" + b"\0" * 52) + _chunk(b"strf", struct.pack("<HHIIHH", 1, ch, RATE, RATE * ch * 2, ch * 2, 16)))
    hdrl = _list(b"hdrl", avih + strl_v + strl_a)
    movi = _list(b"movi", b"".join(_chunk(b"00dc", b"\xff\xd8\xff\xd9") + _chunk(b"01wb", a) for a in frames_audio))
    body = b"AVI " + hdrl + movi + _chunk(b"idx1", b"")
    with open(path, "wb") as f:
        f.write(b"RIFF" + struct.pack("<I", len(body)) + body)


def synth_frames(n_frames, bursts, ch=2):
    """bursts = [(프레임, 프레임 안 오프셋 샘플, 진폭 0~, 길이 s)] → 프레임마다 16비트 PCM 바이트(SPF 샘플)"""
    total = n_frames * SPF
    buf = [0.0] * total
    for fr, off, amp, dur in bursts:
        s0 = fr * SPF + off
        for k in range(int(dur * RATE)):
            if s0 + k >= total:
                break
            env = min(1.0, k / 48.0)
            buf[s0 + k] += amp * env * math.sin(2 * math.pi * 700.0 * k / RATE)
    frames = []
    for fr in range(n_frames):
        b = bytearray()
        for k in range(SPF):
            v = max(-1.0, min(1.0, buf[fr * SPF + k]))
            iv = max(-32768, min(32767, int(round(v * 32767))))
            b += struct.pack("<h", iv) * ch
        frames.append(bytes(b))
    return frames


def write_mode(dirpath, frames=None, events=None, meta=None):
    os.makedirs(dirpath, exist_ok=True)
    with open(os.path.join(dirpath, "frames.jsonl"), "w", encoding="utf-8") as f:
        for r in frames or []:
            f.write(json.dumps(r) + "\n")
    with open(os.path.join(dirpath, "events.jsonl"), "w", encoding="utf-8") as f:
        for r in events or []:
            f.write(json.dumps(r) + "\n")
    with open(os.path.join(dirpath, "meta.json"), "w", encoding="utf-8") as f:
        json.dump(meta or {"ok": True, "physics_ticks_per_second": 60}, f)


def frame(i, p=(0.0, 0.0, 0.0), v=(0.0, 0.0, 0.0), seg="x", **kw):
    r = {"i": i, "pf": 100 + i, "pr": 50 + i, "df": 50 + i, "dt": 0.016667, "seg": seg, "p": list(p), "v": list(v), "c": [0.0, 4.9, 5.7],
         "cf": [0.0, -0.574, -0.819], "cy": 0.0, "cpt": 0.61, "pen": "", "hv": 0, "fx": 0, "vm": "", "nm": "", "ci": 0, "cn": 0, "os": 0.3,
         "ob": 0, "lp": 3, "lv": 3}
    r.update(kw)
    return r


class AviAndOnsetTests(unittest.TestCase):
    def test_parse_avi_audio_reads_format_and_concatenates_audio_chunks(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "movie.avi")
            make_avi(p, [b"\x01\x00\x02\x00" * SPF, b"\x03\x00\x04\x00" * SPF])
            fmt = ap.parse_avi_audio(p)
            self.assertEqual((fmt["rate"], fmt["channels"], fmt["bits"], fmt["format"]), (RATE, 2, 16, 1))
            self.assertEqual(len(fmt["chunks"]), 2)
            self.assertEqual(len(fmt["data"]), 2 * SPF * 4)
            self.assertEqual(fmt["data"][:4], b"\x01\x00\x02\x00")

    def test_parse_rejects_non_avi(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "x.avi")
            with open(p, "wb") as f:
                f.write(b"RIFF\x04\x00\x00\x00WAVE")
            with self.assertRaises(ValueError):
                ap.parse_avi_audio(p)

    def test_find_onset_finds_burst_and_reports_missing(self):
        env = [0.0] * 400
        for k in range(120, 200):
            env[k] = 0.3
        self.assertEqual(ap.find_onset(env, 110), 120)
        self.assertIsNone(ap.find_onset(env, 300))                 # 기대 순간 뒤 250 블록 안에 새 소리 없음(꼬리만)
        quiet = [0.0] * 400
        self.assertIsNone(ap.find_onset(quiet, 100))

    def test_audible_onset_skips_a_quiet_lead_in(self):
        env = [0.0] * 400
        for k in range(100, 220):
            env[k] = 10 ** (-55 / 20.0)                             # −55 dBFS 앞부분(거의 안 들림) 120 ms
        for k in range(220, 300):
            env[k] = 0.5                                            # 본소리 −6 dBFS
        start = ap.find_onset(env, 98)
        self.assertEqual(start, 100)
        self.assertEqual(ap.audible_onset(env, start, max(env[start:start + 300])), 220)

    def test_find_onset_needs_a_rise_over_an_ongoing_sound(self):
        env = [0.1] * 400                                           # 계속 나는 소리(−20 dBFS)
        for k in range(150, 180):
            env[k] = 0.5                                            # +14 dB 솟음
        self.assertEqual(ap.find_onset(env, 145), 150)


class AudioAnalysisTests(unittest.TestCase):
    def _run(self, amp_scale=1.0, mute_jump=False):
        d = tempfile.mkdtemp()
        mode = os.path.join(d, "audio")
        os.makedirs(mode)
        bursts = [(30, 0, 0.25, 0.04)]                               # 맞춤 신호음 df 30
        bursts.append((60, 200, 0.2 * amp_scale, 0.15))              # 단추 소리(뗌 df 59 → 소리 df 60)
        walk = [100, 118, 136, 154]                                  # 0.30 s 간격 발소리
        run = [200, 215, 230, 245]                                   # 0.25 s
        for fr in walk + run:
            bursts.append((fr, 100, 0.1 * amp_scale, 0.12))
        if not mute_jump:
            bursts.append((300, 300, 0.3 * amp_scale, 0.2))          # 점프(Space df 300)
        bursts.append((340, 100, 0.25 * amp_scale, 0.2))             # 착지(landed df 340)
        bursts.append((400, 50, 0.2 * amp_scale, 0.3))               # 말 걸기(E df 399)
        bursts.append((460, 80, 0.25 * amp_scale, 0.3))              # 구름 퐁(cloud_popped df 460)
        make_avi(os.path.join(mode, "movie.avi"), synth_frames(520, bursts))
        ev = [{"type": "beep", "df": 30}, {"type": "mouse", "button": 1, "down": True, "df": 57},
              {"type": "mouse", "button": 1, "down": False, "df": 59},
              {"type": "signal", "name": "sfx", "arg": "core.sfx.ui_tap", "df": 60, "seg": "boot"}]
        ev += [{"type": "signal", "name": "sfx", "arg": "core.sfx.foot_grass", "df": fr, "seg": "snd:walk"} for fr in walk]
        ev += [{"type": "signal", "name": "sfx", "arg": "core.sfx.foot_grass", "df": fr, "seg": "snd:run"} for fr in run]
        ev += [{"type": "key", "key": "SPACE", "down": True, "df": 300}, {"type": "signal", "name": "jumped", "df": 300},
               {"type": "signal", "name": "sfx", "arg": "core.sfx.jump", "df": 300, "seg": "snd:jump"}]
        if mute_jump:
            ev.append({"type": "mut", "phase": "start", "name": "A2_jump_sound_off", "df": 300})
        ev += [{"type": "signal", "name": "landed", "df": 340}, {"type": "signal", "name": "sfx", "arg": "core.sfx.land", "df": 340, "seg": "snd:jump"},
               {"type": "key", "key": "E", "down": True, "df": 399},
               {"type": "signal", "name": "sfx", "arg": "core.sfx.interact", "df": 400, "seg": "snd:interact"},
               {"type": "signal", "name": "cloud_popped", "df": 460},
               {"type": "signal", "name": "sfx", "arg": "core.sfx.land", "df": 460, "seg": "snd:fall"}]
        write_mode(mode, [], ev)
        return ap.analyze_audio(ap.load_mode(mode), write_wav=True), mode

    def test_normal_run_all_sounds_found_with_latency_and_levels(self):
        res, mode = self._run()
        self.assertTrue(res["ok"], res.get("error"))
        self.assertTrue(os.path.isfile(os.path.join(mode, "audio.wav")))
        bk = res["by_kind"]
        for k in ("button", "foot_walk", "foot_run", "jump", "land", "interact", "cloud_pop"):
            self.assertEqual(bk[k]["missing"], 0, k)
            self.assertEqual(bk[k]["clip"], 0, k)
        jump = [s for s in res["sounds"] if s["kind"] == "jump"][0]
        self.assertAlmostEqual(jump["latency_ms"], 300 / RATE * 1000.0, delta=1.5)     # 프레임 안 300 샘플 = 6.25 ms
        self.assertAlmostEqual(jump["peak_dbfs"], 20 * math.log10(0.3), delta=0.5)
        button = [s for s in res["sounds"] if s["kind"] == "button"][0]
        self.assertAlmostEqual(button["latency_ms"], (SPF + 200) / RATE * 1000.0, delta=1.5)   # 뗌 df 59 → 소리 df 60 + 200 샘플
        self.assertAlmostEqual(res["footsteps"]["walk"]["median_s"], 0.30, delta=0.01)
        self.assertAlmostEqual(res["footsteps"]["run"]["median_s"], 0.25, delta=0.01)
        rows = ap.judge_audio(res)
        for r in ("snd-1", "snd-2", "snd-3", "snd-4", "snd-5", "snd-5a", "snd-6"):
            self.assertEqual(rows[r]["status"], "통과", (r, rows[r]))
        self.assertAlmostEqual(res["sync_beep"]["onset_offset_ms"], 0.0, delta=1.5)

    def test_mutation_plus_20db_clips_and_muted_jump_is_reported_missing(self):
        res, _ = self._run(amp_scale=10.0, mute_jump=True)
        det = ap.judge_audio(res, mutation=True)
        self.assertTrue(det["clip_detector"]["pass"], det)
        self.assertTrue(det["missing_detector"]["pass"], det)
        rows = ap.judge_audio(res)
        self.assertEqual(rows["snd-3"]["status"], "문제")         # 점프 안 들림
        self.assertIn("not heard", rows["snd-3"]["reason"])
        self.assertIn("clipping", rows["snd-6"]["reason"])        # 단추 클리핑

    def test_quiet_sound_is_inaudible_and_interval_mismatch_is_flagged(self):
        res, _ = self._run(amp_scale=0.005)
        rows = ap.judge_audio(res)
        self.assertEqual(rows["snd-5"]["status"], "문제")
        res["footsteps"]["walk"]["median_s"] = 0.45
        rows = ap.judge_audio(res)
        self.assertIn("walk interval", rows["snd-1"]["reason"])


class FrameDetectorTests(unittest.TestCase):
    def test_clean_track_has_no_hits(self):
        fr = [frame(i, p=(0.0, 0.0, -i * 0.05), v=(0.0, 0.0, -3.0)) for i in range(1, 200)]
        hits = ap.frame_hits(fr, [])
        self.assertEqual({k: len(v) for k, v in hits.items() if v}, {})

    def test_teleport_spike_nan_camsnap_detected_and_recovery_excluded(self):
        fr = [frame(i, p=(0.0, 0.0, 0.0)) for i in range(1, 60)]
        for k in range(10, 30):
            fr[k]["p"] = [2.0, 0.0, 0.0]                                 # 순간 이동 2 m(틱 11) — 그 자리에 머문다
        fr[30]["p"] = [0.0, 0.0, 9.0]                                    # 복귀(틱 31) — 제외
        for k in range(31, 59):
            fr[k]["p"] = [0.0, 0.0, 9.0]
        fr[20]["v"] = [8.0, 0.0, 0.0]                                    # 속도 튐
        fr[40]["p"] = [None, 0.0, 9.0]                                   # NaN
        fr[50]["cf"] = [0.17, -0.574, -0.80]                             # 카메라 약 10° 튐
        ev = [{"type": "signal", "name": "recovered", "i": 31}]
        hits = ap.frame_hits(fr, ev)
        self.assertEqual([h["i"] for h in hits["teleport"]], [11])
        self.assertEqual([h["i"] for h in hits["spike"]], [21])
        self.assertEqual([h["i"] for h in hits["nan"]], [41])
        self.assertIn(51, [h["i"] for h in hits["cam_snap"]])

    def test_occlusion_needs_more_than_half_a_second(self):
        fr = [frame(i) for i in range(1, 200)]
        for k in range(10, 30):
            fr[k]["lp"] = 0                                              # 20틱 = 0.33 s → 통과
        for k in range(100, 140):
            fr[k]["lp"] = 0                                              # 40틱 = 0.67 s → 가림
            fr[k]["lv"] = 0
        hits = ap.frame_hits(fr, [])
        self.assertEqual(len(hits["occlusion"]), 1)
        self.assertEqual(hits["occlusion"][0]["i"], 101)
        self.assertAlmostEqual(hits["occlusion"][0]["value"], 40 / 60.0, places=2)
        runs = ap.occlusion_runs(fr, "lp")
        self.assertEqual(len(runs), 2)

    def test_offscreen_and_margin_and_volume_flags(self):
        fr = [frame(i) for i in range(1, 10)]
        fr[1]["os"] = -0.05
        fr[2]["ob"] = 1
        fr[2]["os"] = -1.0
        fr[3]["os"] = 0.01
        fr[4]["hv"] = 1
        fr[5]["pen"] = "House"
        fr[6]["vm"] = "tree:tree_round@(17.2,0.5)"
        hits = ap.frame_hits(fr, [])
        self.assertEqual(len(hits["offscreen"]), 2)
        self.assertEqual(len(hits["margin"]), 1)
        self.assertEqual(len(hits["hv"]), 1)
        self.assertEqual(hits["pen"][0]["value"], "House")
        self.assertEqual(len(hits["vm"]), 1)

    def test_fence_crossing_split_by_jump_height_and_fall_occlusion_excluded(self):
        fr = [frame(i) for i in range(1, 80)]
        for k in range(10, 14):
            fr[k]["fx"] = 1
            fr[k]["p"] = [0.0, 1.15 - 0.05 * (k - 10), -20.2]          # 발 1.15 m에서 넘음 = 점프(13행 관찰)
        for k in range(30, 33):
            fr[k]["fx"] = 1
            fr[k]["p"] = [0.0, 0.0, -20.2]                             # 땅 높이로 넘음 = 뚫고 나감
        for k in range(20, 24):
            fr[k]["fx"] = 1
            fr[k]["p"] = [20.1, -0.7 - 0.1 * k, 20.9]                    # 남쪽 열린 가장자리로 떨어지며 동쪽 평면 바깥 — 울타리 길이 밖·낙하 중
        for k in range(40, 79):
            fr[k]["lp"] = 0
            fr[k]["rc"] = 1                                            # 낙하 복귀 중 가림 — 03-3에서 따로
        hits = ap.frame_hits(fr, [])
        self.assertEqual(len(hits["fx_jump"]), 4)
        self.assertEqual(len(hits["fx"]), 3)
        self.assertEqual(hits["occlusion"], [])

    def test_restore_frames_are_not_judged(self):
        fr = [frame(i) for i in range(1, 20)]
        fr[5]["p"] = [5.0, 0.0, 0.0]
        fr[5]["mut"] = "restore:M2_boko_in_house"
        fr[6]["mut"] = "restore:M2_boko_in_house"
        fr[6]["p"] = [5.0, 0.0, 0.0]
        for k in range(7, 19):
            fr[k]["p"] = [5.0, 0.0, 0.0]
        hits = ap.frame_hits(fr, [])
        self.assertEqual(hits["teleport"], [])


class MutationAndFpsTests(unittest.TestCase):
    def test_judge_mutations_pass_fail_and_baseline(self):
        fr = [frame(i) for i in range(1, 120)]
        for k in range(20, 26):
            fr[k]["mut"] = "M2_boko_in_house"
            fr[k]["hv"] = 1
            fr[k]["pen"] = "House"
        for k in range(40, 46):
            fr[k]["mut"] = "M4_camera_in_wall"
            fr[k]["ci"] = 1                                              # cn은 안 울림 → 실패
        fr[90]["pen"] = "FenceNorth1"                                    # 고장 밖 → 기준선 오탐
        ev = [{"type": "mut", "phase": "start", "name": "M2_boko_in_house", "i": 21, "expect": ["hv", "pen"]},
              {"type": "mut", "phase": "end", "name": "M2_boko_in_house", "i": 26},
              {"type": "mut", "phase": "start", "name": "M4_camera_in_wall", "i": 41, "expect": ["ci", "cn"]},
              {"type": "mut", "phase": "end", "name": "M4_camera_in_wall", "i": 46},
              {"type": "mut", "phase": "start", "name": "M3_block_movement", "i": 60, "expect": ["stuck"]},
              {"type": "stuck_probe", "phase": "result", "escaped": False, "i": 75, "mut": "M3_block_movement"},
              {"type": "mut", "phase": "end", "name": "M3_block_movement", "i": 80}]
        for k in range(59, 80):
            fr[k]["mut"] = "M3_block_movement"
        jm = ap.judge_mutations(fr, ev)
        res = {w["name"]: w["pass"] for w in jm["windows"]}
        self.assertEqual(res, {"M2_boko_in_house": True, "M4_camera_in_wall": False, "M3_block_movement": True})
        self.assertEqual(jm["baseline_false_positives"].get("pen"), 1)

    def test_steps_per_frame_and_fps_judgement(self):
        fixed = [frame(i, seg="fps:walk" if i < 50 else "fps:run", p=(0.0, 0.0, -0.05 * i)) for i in range(1, 100)]
        rt = [dict(f) for f in fixed]
        rt[30]["pr"] = rt[29]["pr"]                                      # 한 프레임에 물리 2틱
        for k in range(31, len(rt)):
            rt[k]["pr"] = rt[k]["pr"] - 1
        rt[60]["pr"] = rt[59]["pr"] + 2                                  # 물리 틱 없는 프레임 1
        for k in range(61, len(rt)):
            rt[k]["pr"] = rt[k]["pr"] + 1
        self.assertEqual(ap.steps_per_frame(fixed), {"1": 99})
        dist = ap.steps_per_frame(rt)
        self.assertEqual(dist.get("2"), 1)
        self.assertEqual(dist.get("0"), 1)
        mf = {"frames": fixed, "events": [{"type": "fps_final", "pos": [0, 0, -4.95]}], "meta": {"physics_ticks_per_second": 60}}
        mr = {"frames": rt, "events": [{"type": "fps_final", "pos": [0, 0, -4.95]}], "meta": {"physics_ticks_per_second": 60}}
        j = ap.judge_fps(mf, mr)
        self.assertTrue(j["fixed"]["exactly_one_step_per_frame"])
        self.assertTrue(j["same_physics_dt"])
        self.assertEqual(j["same_trajectory"]["max_position_diff_m"], 0.0)

    def test_camera_metrics_rate_and_canon_cap(self):
        fr = []
        for i in range(1, 60):
            a = math.radians(2.0 * i)                                    # 틱마다 2° = 120°/s
            fr.append(frame(i, cf=[-math.sin(a) * 0.819, -0.574, -math.cos(a) * 0.819], cy=a))
        m = ap.camera_metrics(fr, [])
        self.assertAlmostEqual(m["max_yaw_speed_dps"], 120.0, delta=0.5)
        self.assertEqual(m["yaw_over_canon_frames"], 0)
        for i, f in enumerate(fr):
            f["cy"] = math.radians(3.0 * (i + 1))                        # 180°/s > 정본 상한 143°/s
        m2 = ap.camera_metrics(fr, [])
        self.assertGreater(m2["yaw_over_canon_frames"], 50)


class EndToEndTests(unittest.TestCase):
    def test_analyze_run_folder_writes_summary_and_uses_only_trusted_detectors(self):
        with tempfile.TemporaryDirectory() as d:
            with open(os.path.join(d, "run.json"), "w") as f:
                json.dump({"run_id": "t", "commit": "abc1234"}, f)
            mut_fr = [frame(i, seg="mut:x") for i in range(1, 60)]
            for k in range(10, 16):
                mut_fr[k]["mut"] = "M2_boko_in_house"
                mut_fr[k]["hv"] = 1
                mut_fr[k]["pen"] = "House"
            mut_ev = [{"type": "mut", "phase": "start", "name": "M2_boko_in_house", "i": 11, "expect": ["hv", "pen"]},
                      {"type": "mut", "phase": "end", "name": "M2_boko_in_house", "i": 16}]
            write_mode(os.path.join(d, "mutation"), mut_fr, mut_ev)
            sc = [frame(i, seg="02-3:west:walk") for i in range(1, 100)]
            sc[50]["pen"] = "House"
            sc[51]["vm"] = "tree:x"                                       # vm은 고장 시험이 없음 → 믿지 않음
            sev = [{"type": "check", "row": "02-3", "name": "west_walk_pushed", "value": 0.31, "pass": True, "expect": "<=0.42"}]
            write_mode(os.path.join(d, "scripts"), sc, sev)
            s = ap.analyze(d)
            self.assertTrue(os.path.isfile(os.path.join(d, "summary.md")))
            self.assertIn("pen", s["trusted_detectors"])
            self.assertEqual(s["rows"]["02-3"]["status"], "문제")
            self.assertEqual(s["rows"]["02-3"]["detector_hits"]["pen"]["count"], 1)
            self.assertNotIn("vm", s["trusted_detectors"])
            self.assertEqual(s["rows"]["02-4"]["untrusted"], ["vm"])


class FixRound2Tests(unittest.TestCase):
    """Phase 2 수정 라운드 2: F-9 기록 전용 보이는 메시 침투(bvis) · 13행 '울타리를 넘지 못함' 판정(D-053)"""

    def test_boko_visual_depth_is_recorded_but_never_judged(self):
        fr = [frame(i, seg="02-3:west:walk") for i in range(1, 60)]
        for k in range(10, 20):
            fr[k]["bd"] = 0.02 + 0.01 * (k - 10)                       # 벽을 따라 미끄러지며 팔이 묻힘 2~11 cm
        hits = ap.frame_hits(fr, [])
        self.assertEqual(len(hits["bvis"]), 10)
        mut = [frame(i) for i in range(1, 40)]
        for k in range(5, 12):
            mut[k]["mut"] = "M13_boko_mesh_in_wall"
            mut[k]["bd"] = 0.4
        mut[30]["bd"] = 0.05                                             # 고장 밖 — 잰 값이지 오탐이 아님
        ev = [{"type": "mut", "phase": "start", "name": "M13_boko_mesh_in_wall", "i": 6, "expect": ["bvis"]},
              {"type": "mut", "phase": "end", "name": "M13_boko_mesh_in_wall", "i": 12}]
        jm = ap.judge_mutations(mut, ev)
        self.assertTrue(jm["windows"][0]["pass"])
        self.assertNotIn("bvis", jm["baseline_false_positives"])
        modes = {"scripts": {"name": "scripts", "frames": fr, "events": [], "meta": {}}, "mutation": {"name": "mutation", "frames": mut, "events": ev, "meta": {}}}
        pen = ap.boko_visual_penetration(modes)
        self.assertEqual(pen["scripts"]["ticks"], 10)
        self.assertAlmostEqual(pen["scripts"]["max_m"], 0.11, places=3)
        self.assertEqual(pen["scripts"]["bands"][">0.050"], 6)
        self.assertEqual(pen["scripts"]["bands"][">0.100"], 1)
        self.assertEqual(pen["mutation"]["mutation_ticks"], 7)
        self.assertEqual(pen["mutation"]["ticks"], 1)
        rows = ap.judge_rows({"scripts": modes["scripts"]}, set(ap.FRAME_DETECTORS))
        self.assertEqual(rows["02-3"]["status"], "통과")                  # 행 판정에 bvis를 쓰지 않는다

    def test_fence_row_13_fails_when_crossed_by_script_or_bot(self):
        trusted = set(ap.FRAME_DETECTORS) | {"stuck"}
        ok_ev = [{"type": "check", "row": "02-13", "name": "north_walk_jump_blocked", "value": True, "pass": True, "expect": "blocked"}]
        sc = [frame(i, seg="02-13:north_walk_jump") for i in range(1, 40)]
        rows = ap.judge_rows({"scripts": {"name": "scripts", "frames": sc, "events": ok_ev, "meta": {}}}, trusted)
        self.assertEqual(rows["02-13"]["status"], "통과")
        bad_ev = [dict(ok_ev[0], value=False, **{"pass": False})]
        rows = ap.judge_rows({"scripts": {"name": "scripts", "frames": sc, "events": bad_ev, "meta": {}}}, trusted)
        self.assertEqual(rows["02-13"]["status"], "문제")
        sc2 = [dict(f) for f in sc]
        for k in range(10, 14):
            sc2[k]["fx"] = 1
            sc2[k]["p"] = [0.0, 1.15 - 0.05 * (k - 10), -20.2]           # 점프로 넘음 = fx_jump
        rows = ap.judge_rows({"scripts": {"name": "scripts", "frames": sc2, "events": ok_ev, "meta": {}}}, trusted)
        self.assertEqual(rows["02-13"]["status"], "문제")
        self.assertEqual(rows["02-13"]["detector_hits"]["fx_jump"]["count"], 4)
        bot = [frame(i, seg="bot:fence_north:rub") for i in range(1, 40)]
        for k in range(20, 23):
            bot[k]["fx"] = 1
            bot[k]["p"] = [3.0, 1.1, -20.3]
        rows = ap.judge_rows({"scripts": {"name": "scripts", "frames": sc, "events": ok_ev, "meta": {}},
                              "bot_s11": {"name": "bot_s11", "frames": bot, "events": [], "meta": {}}}, trusted)
        self.assertEqual(rows["02-13"]["status"], "문제")
        self.assertIn("bot jumped over the fence 1 times", rows["02-13"]["reason"])


class CamCloseTests(unittest.TestCase):
    """P3 착수 묶음 Q-FX3-2: 카메라 ↔ 보코 가슴(발밑 + 0.6 m) < 1.0 m 검출기 cam_close(GAME_DESIGN §4.1.3 v0.4.1 ②) · 고장 시험 M14 · 03-1 행"""

    @staticmethod
    def _at(i, chest_dist, seg="bot:rub", **kw):
        """보코 발 (3, 0, -2), 카메라 = 가슴 뒤(+z) chest_dist m"""
        return frame(i, p=(3.0, 0.0, -2.0), seg=seg, c=[3.0, 0.6, -2.0 + chest_dist], **kw)

    def test_cam_close_boundary_and_exclusions(self):
        fr = [self._at(i, 2.5) for i in range(1, 40)]
        fr[5] = self._at(6, 0.5)                                         # 0.5 m → 검출
        fr[6] = self._at(7, 0.999)                                       # 경계 바로 안
        fr[7] = self._at(8, 1.0)                                         # 정확히 1.0 m = 정본 "1.0 m 이상" → 검출 아님
        fr[10] = self._at(11, 0.3, rc=1)                                 # 낙하 복귀 중 — 제외
        fr[12] = self._at(13, 0.3, ch=1)                                 # 카메라 멈춤(hold) — 제외
        fr[20] = self._at(21, 0.4)                                       # 복귀 스냅 틱(아래 recovered i=21) — 제외
        fr[25] = frame(26, p=(0.0, 0.0, 0.0), c=[0.0, 1.4, 0.0])          # 카메라가 머리 위 0.8 m(가슴에서 수직으로) → 검출
        ev = [{"type": "signal", "name": "recovered", "i": 21}]
        hits = ap.frame_hits(fr, ev)["cam_close"]
        self.assertEqual([h["i"] for h in hits], [6, 7, 26])
        self.assertEqual([h["value"] for h in hits], [0.5, 0.999, 0.8])

    def test_m14_mutation_window_judges_cam_close(self):
        fr = [self._at(i, 2.5, seg="mut:x") for i in range(1, 80)]
        for k in range(20, 27):
            fr[k] = self._at(k + 1, 0.5, seg="mut:M14_camera_on_chest", mut="M14_camera_on_chest", os=-0.2)   # 화면 밖도 함께 울림 — 허용
        for k in range(27, 35):
            fr[k] = self._at(k + 1, 0.7, seg="mut:restore", mut="restore:M14_camera_on_chest")              # 되돌리는 구간 — 판정 안 함
        ev = [{"type": "mut", "phase": "start", "name": "M14_camera_on_chest", "i": 21, "expect": ["cam_close"]},
              {"type": "mut", "phase": "end", "name": "M14_camera_on_chest", "i": 27}]
        jm = ap.judge_mutations(fr, ev)
        self.assertTrue(jm["windows"][0]["pass"])
        self.assertIn("cam_close", jm["windows"][0]["fired"])
        self.assertNotIn("cam_close", jm["baseline_false_positives"])
        # 고장 시험이 울리지 않으면(검출기 고장) 창 실패 → analyze가 cam_close를 믿지 않는다
        broken = [dict(f, c=[3.0, 0.6, 0.5]) for f in fr]                # 카메라를 늘 가슴 2.5 m에 — M14 구간에서도
        self.assertFalse(ap.judge_mutations(broken, ev)["windows"][0]["pass"])
        # 고장 밖에서 울리면 기준선 오탐
        fr2 = [dict(f) for f in fr]
        fr2[60] = self._at(61, 0.6, seg="mut:between")
        self.assertEqual(ap.judge_mutations(fr2, ev)["baseline_false_positives"].get("cam_close"), 1)

    def test_row_03_1_uses_cam_close_only_when_trusted(self):
        bot = [self._at(i, 2.5) for i in range(1, 60)]
        for k in range(30, 33):
            bot[k] = self._at(k + 1, 0.6)
        modes = {"bot_s11": {"name": "bot_s11", "frames": bot, "events": [], "meta": {}}}
        trusted = set(ap.FRAME_DETECTORS) | {"stuck"}
        rows = ap.judge_rows(modes, trusted)
        self.assertEqual(rows["03-1"]["detector_hits"]["cam_close"]["count"], 3)
        self.assertEqual(rows["03-1"]["status"], "문제")
        self.assertIn("cam_close 3", rows["03-1"]["reason"])
        self.assertEqual(rows["03-1"]["severity_hint"], "중")
        rows = ap.judge_rows(modes, trusted - {"cam_close"})
        self.assertEqual(rows["03-1"]["untrusted"], ["cam_close"])
        self.assertIn("detector not trusted (mutation failed): cam_close", rows["03-1"]["reason"])
        clean = {"bot_s11": {"name": "bot_s11", "frames": [self._at(i, 1.08) for i in range(1, 60)], "events": [], "meta": {}}}
        self.assertEqual(ap.judge_rows(clean, trusted)["03-1"]["status"], "통과")

    def test_analyze_trusts_cam_close_after_m14(self):
        with tempfile.TemporaryDirectory() as d:
            with open(os.path.join(d, "run.json"), "w") as f:
                json.dump({"run_id": "t", "commit": "abc1234"}, f)
            mut = [self._at(i, 2.5, seg="mut:x") for i in range(1, 40)]
            for k in range(10, 16):
                mut[k] = self._at(k + 1, 0.5, seg="mut:M14", mut="M14_camera_on_chest")
            mev = [{"type": "mut", "phase": "start", "name": "M14_camera_on_chest", "i": 11, "expect": ["cam_close"]},
                   {"type": "mut", "phase": "end", "name": "M14_camera_on_chest", "i": 16}]
            write_mode(os.path.join(d, "mutation"), mut, mev)
            bot = [self._at(i, 2.5) for i in range(1, 50)]
            bot[20] = self._at(21, 0.9)
            write_mode(os.path.join(d, "bot_s11"), bot, [])
            s = ap.analyze(d)
            self.assertIn("cam_close", s["trusted_detectors"])
            self.assertEqual(s["rows"]["03-1"]["detector_hits"]["cam_close"]["count"], 1)
            self.assertEqual(s["rows"]["03-1"]["status"], "문제")


if __name__ == "__main__":
    unittest.main()
