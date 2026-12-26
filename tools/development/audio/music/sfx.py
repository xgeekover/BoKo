#!/usr/bin/env python3
"""BoKo 효과음 47 — 음악과 같은 악기 · 같은 가락(0.6.0 — ADR-0032, 사용자 요청 2026-12-26 "최신 트렌드 · 시끄럽지 않게").

방향: 둥글고 짧은 소리(칼림바 · 마림바 · 첼레스타 · 나무) · 날카로운 시작 없음 · 작은 방 울림. 성공 · 섬 열림 = 음악의 공통 가락(솔 도 레 미).
가락이 있는 소리(TUNED)는 마장조(E)로 만든다 — AudioManager가 지금 음악의 조로 옮겨 튼다(가장 멀어야 반음 넷).
크기: 가장 큰 120 ms의 RMS를 종류별 목표로 맞추고 피크는 PEAK_DBFS 아래로(자주 나는 소리일수록 작게).
쓰임: uv run --with numpy --with scipy --with pyloudnorm --with soundfile python tools/development/audio/music/sfx.py <폴더>
"""
import os
import sys

import numpy as np
import soundfile as sf

from engine import *

PEAK_DBFS = -5.0
LEVEL = {"ui": -21.0, "step": -27.0, "move": -22.0, "event": -19.0, "reward": -18.0}


def n(name):
    return midi(name)


def mix(parts, sec, wet=0.2, tail=0.9, seed=9):
    y = np.zeros(int(sec * SR))
    for at, s, g in parts:
        i = int(at * SR)
        k = min(len(s), len(y) - i)
        y[i:i + k] += s[:k] * g
    if wet:
        ir = room(tail, 9000, seed, 0.006)
        y = y + wet * fftconvolve(y, 0.5 * (ir[0] + ir[1]))[:len(y)]
    return fade(y, 0.0008, min(0.12, sec * 0.25))


def pop(f0, f1, sec=0.09, sharp=0.016):
    t = t_(sec)
    ph = TAU * np.cumsum(f1 + (f0 - f1) * np.exp(-t / sharp)) / SR
    return fade((np.sin(ph) + 0.12 * np.sin(2 * ph)) * np.exp(-t / (sec * 0.30)), 0.0022, 0.02)


def wood(f=620, ring=0.018):
    t = t_(0.14)
    return fade(np.sin(TAU * f * t) * np.exp(-t / ring) + 0.35 * np.sin(TAU * f * 2.7 * t) * np.exp(-t / (ring * 0.4)) + 0.22 * lp(noise(len(t), int(f)) * np.exp(-t / 0.004), 2500), 0.0015, 0.03)


def air(sec, a, b, seed=1, shape=0.5):
    t = t_(sec)
    x = np.clip(t / sec, 0, 1)
    env = np.where(x < shape, np.sin(np.pi * x / (2 * shape)), np.cos(np.pi * (x - shape) / (2 * (1 - shape)))) ** 2
    return bp(noise(len(t), seed), a, b) * env * 0.12


def glide(f0, f1, sec, vib=0.0):
    t = t_(sec)
    f = f0 * (f1 / f0) ** (t / sec) * (1 + vib * np.sin(TAU * 7 * t))
    ph = TAU * np.cumsum(f) / SR
    return fade((np.sin(ph) + 0.10 * np.sin(2 * ph)) * (1 - 0.5 * t / sec), 0.02, 0.10) * 0.5


def thud(f=95, sec=0.16):
    t = t_(sec)
    ph = TAU * np.cumsum(f * (0.65 + 0.35 * np.exp(-t / 0.02))) / SR
    return fade(np.sin(ph) * np.exp(-t / 0.045), 0.003, 0.03)


def step(a, b, body, seed, sec=0.13, tone=0.0):
    t = t_(sec)
    y = bp(noise(len(t), seed), a, b) * np.exp(-t / 0.028) * np.clip(t / 0.006, 0, 1) * 0.6 + 0.5 * thud(body, sec)[:len(t)]
    if tone:
        y = y + 0.16 * np.sin(TAU * tone * t) * np.exp(-t / 0.03)
    return fade(y, 0.003, 0.03)


def babble(seed=4):
    """알아들을 수 없는 귀여운 옹알이 — 세 마디. 실제 말 없음."""
    out = np.zeros(int(0.52 * SR))
    for i, (at, f, v1, v2, d) in enumerate([(0.0, 300, (500, 1300), (750, 1200), 0.13), (0.15, 345, (380, 2000), (520, 1700), 0.12), (0.29, 320, (700, 1150), (430, 900), 0.17)]):
        t = t_(d)
        x = t / d
        ph = TAU * np.cumsum(f * (1 + 0.05 * np.sin(np.pi * x))) / SR
        y = np.zeros(len(t))
        for k in range(1, 13):
            fk = f * k
            g = sum(np.exp(-((fk - (a + (b - a) * x)) / 190.0) ** 2) for a, b in zip(v1, v2)) + 0.12 / k
            y += g * np.sin(k * ph) / np.sqrt(k)
        y = y * np.sin(np.pi * np.clip(x, 0, 1)) ** 0.7
        s = int(at * SR)
        out[s:s + len(y)] += lp(y, 3200)
    return fade(out, 0.004, 0.04)


K, M, C, G, H, P, R = kalimba, marimba, celesta, glock, harp, felt_piano, rhodes
MOTIF = ("B4", "E5", "F#5", "G#5")


def motif(inst, at, gap, last, v=0.55, octave=0):
    return [(at + gap * i, inst(n(m) + 12 * octave, last if i == 3 else 0.3, v + 0.03 * i), 0.8 + 0.05 * i) for i, m in enumerate(MOTIF)]


def chord(at, names, sec, v=0.42, inst=P):
    return [(at + 0.012 * i, inst(n(m), sec, v), 0.72) for i, m in enumerate(names)]


def table():
    s = {}
    # 단추 · 블록
    s["ui_tap"] = ("ui", mix([(0, pop(560, 380), .8), (0, wood(780), .22)], .16, .08))
    s["block_pick"] = ("ui", mix([(0, pop(420, 640, .08), .8)], .16, .08))
    s["block_snap"] = ("ui", mix([(0, wood(540, .022), .7), (.038, wood(810, .02), .6), (.04, K(n("B5"), .3, .3), .28)], .42, .14))
    s["block_reject"] = ("ui", mix([(0, pop(330, 210, .16, .03), .8), (.0, M(n("E4"), .2, .3), .35)], .36, .12))
    s["block_delete"] = ("ui", mix([(0, air(.20, 500, 2600, 3, .2), 1.4), (.0, pop(380, 190, .13, .04), .7)], .30, .10))
    s["param_change"] = ("ui", mix([(0, wood(980, .010), .7)], .10, .05))
    s["rewind"] = ("ui", mix([(0, K(n("C#6"), .15, .35), .5), (.055, K(n("B5"), .15, .35), .55), (.11, K(n("G#5"), .3, .4), .6), (0, air(.22, 900, 4200, 5, .3), .6)], .55, .16))
    s["star"] = ("event", mix([(0, G(n("E6"), .9, .5), .7), (0, K(n("E6"), .5, .45), .5)], 1.1, .28, 1.3))
    # 실행 단추
    s["run_start"] = ("event", mix([(0, air(.24, 900, 4200, 7, .7), .9), (0, M(n("B4"), .3, .5), .9), (.11, M(n("E5"), .5, .58), 1.0), (.11, K(n("E5"), .4, .4), .4)], .85, .18))
    s["step"] = ("ui", mix([(0, wood(1100, .010), .6), (.0, wood(760, .012), .3)], .12, .06))
    s["stop"] = ("ui", mix([(0, air(.20, 500, 2400, 9, .15), 1.0), (.01, M(n("E4"), .3, .42), .8)], .50, .14))
    s["reset"] = ("ui", mix([(.045 * i, H(n(m), .3, .42), .7) for i, m in enumerate(("E6", "C#6", "B5", "G#5", "F#5", "E5"))], .85, .18))
    # 걷기
    for i, (a, b, th) in enumerate([(700, 3600, 88), (850, 4000, 94), (620, 3300, 84), (780, 3800, 91)]):
        s["foot_grass_%d" % (i + 1)] = ("step", step(a, b, th, 40 + i))
    s["foot_metal"] = ("step", step(900, 3200, 120, 51, .14, 430))
    s["foot_moss"] = ("step", step(260, 1500, 78, 52, .15))
    s["foot_panel"] = ("step", step(1200, 4200, 130, 53, .12, 640))
    s["turn"] = ("move", mix([(0, air(.20, 700, 3600, 11, .45), 1.0)], .24, .08))
    s["jump"] = ("move", mix([(0, pop(270, 600, .20, .07), .8), (.02, air(.16, 1200, 5000, 4), .6)], .34, .12))
    s["land"] = ("move", mix([(0, thud(105, .18), .9), (.0, step(400, 2400, 80, 56), .7)], .28, .10))
    s["interact"] = ("move", mix([(0, K(n("E5"), .4, .5), .9)], .7, .2))
    s["bump"] = ("event", mix([(0, thud(120, .16), .8), (0, M(n("E4"), .25, .45), .7), (.10, G(n("C#7"), .3, .25), .22), (.17, G(n("G#6"), .4, .22), .2)], .75, .2))
    s["fall"] = ("event", mix([(0, glide(820, 270, .60, .012), .8)], .72, .18))
    s["cloud_puff"] = ("move", mix([(0, air(.34, 350, 2600, 13, .18), 1.3), (.0, pop(300, 170, .16, .05), .45)], .46, .16))
    s["splash"] = ("event", mix([(0, air(.42, 500, 5200, 15, .10), 1.3), (.07, pop(520, 860, .07), .45), (.15, pop(680, 1050, .06), .35), (.24, pop(460, 760, .07), .3)], .72, .2))
    # 물건 · 장치
    s["pickup_gem"] = ("event", mix([(0, C(n("E5"), .4, .5), .7), (.075, C(n("G#5"), .4, .5), .72), (.15, C(n("B5"), .4, .55), .75), (.235, G(n("E6"), .9, .5), .8)], 1.5, .3, 1.4))
    s["coin"] = ("event", mix([(0, K(n("B5"), .3, .55), .8), (.085, K(n("E6"), .6, .52), .85)], .95, .22))
    s["pickup_item"] = ("event", mix([(0, pop(360, 620, .10), .7), (.05, K(n("F#5"), .3, .45), .6), (.12, K(n("B5"), .4, .45), .6)], .75, .2))
    s["switch"] = ("event", mix([(0, wood(430, .026), .8), (.075, wood(650, .022), .8)], .34, .14))
    s["bridge_extend"] = ("event", mix([(.085 * i, wood(f, .024), .75) for i, f in enumerate((420, 480, 540, 610, 690))], .66, .16))
    s["door_open"] = ("event", mix([(.055 * i, H(n(m), .5, .42), .65) for i, m in enumerate(("E4", "G#4", "B4", "E5", "G#5"))] + [(0, air(.45, 500, 2600, 17, .5), .6)], 1.2, .24))
    s["door_locked"] = ("event", mix([(0, wood(330, .03), .8), (.15, wood(330, .03), .75)], .42, .14))
    s["device_on"] = ("event", mix([(0, glide(165, 330, .34), .30), (.10, R(n("B3"), .5, .4), .6), (.24, R(n("E4"), .7, .46), .7), (.36, C(n("B5"), .4, .3), .4)], 1.15, .22))
    s["conveyor"] = ("move", mix([(.09 * i, wood(300 + 24 * (i % 2), .016), .55) for i in range(6)] + [(0, air(.56, 200, 900, 19, .5), .9)], .66, .08))
    s["deliver"] = ("event", mix([(0, M(n("B4"), .3, .52), .85), (.0, K(n("B5"), .3, .4), .4), (.15, M(n("E5"), .6, .56), .95), (.15, K(n("G#5"), .5, .45), .5)], 1.05, .24))
    s["nothing"] = ("move", mix([(0, flute(n("F#4"), .10, .4), .8), (.13, flute(n("B4"), .15, .42), .85)], .5, .16))
    # 이룸 · 결과
    s["goal"] = ("event", mix([(0, K(n("E5"), .3, .5), .75), (.09, K(n("G#5"), .3, .52), .78), (.18, K(n("B5"), .6, .56), .85), (.18, M(n("E5"), .5, .42), .5)], 1.05, .24))
    s["success_1"] = ("reward", mix(motif(K, 0, .14, .9) + motif(M, 0, .14, .7, .42), 1.55, .28, 1.3))
    s["success_2"] = ("reward", mix(motif(K, 0, .14, 1.0) + motif(M, 0, .14, .7, .42) + chord(.42, ("E3", "B3", "G#4"), 1.1), 1.95, .3, 1.5))
    s["success_3"] = ("reward", mix(motif(K, 0, .14, 1.1) + motif(M, 0, .14, .8, .42) + chord(.42, ("E3", "B3", "E4", "G#4"), 1.4) + [(.60, G(n("B5"), .6, .4), .5), (.72, G(n("E6"), .7, .42), .55), (.86, G(n("G#6"), 1.0, .4), .5)], 2.5, .34, 1.7))
    s["fail"] = ("event", mix([(0, M(n("F#4"), .35, .42), .85), (0, flute(n("F#4"), .20, .3), .35), (.27, M(n("C#4"), .7, .40), .9), (.27, flute(n("C#4"), .32, .3), .35)], 1.15, .24))
    s["level_up"] = ("reward", mix([(.07 * i, H(n(m), .6, .48), .7) for i, m in enumerate(("E4", "G#4", "B4", "E5", "G#5", "B5"))] + chord(.46, ("E3", "B3", "G#4"), 1.3) + [(.46, K(n("E6"), .9, .5), .7), (.60, G(n("G#6"), .9, .38), .5)], 1.95, .32, 1.5))
    s["achievement"] = ("reward", mix([(0, C(n("G#5"), .3, .48), .7), (.13, C(n("B5"), .3, .5), .72), (.26, C(n("E6"), .9, .55), .8), (.26, K(n("E5"), .7, .45), .6)] + chord(.26, ("E3", "B3", "G#4"), 1.0, .38), 1.7, .3, 1.5))
    s["unlock_world"] = ("reward", mix([(.065 * i, H(n(m), .6, .5), .7) for i, m in enumerate(("E4", "B4", "E5", "G#5", "B5"))] + motif(K, .34, .12, 1.1) + motif(C, .34, .12, .9, .36, 1) + chord(.70, ("E3", "B3", "E4", "G#4"), 1.2, .46) + [(.86, G(n("E6"), .8, .4), .5)], 2.0, .32, 1.4))
    s["equip"] = ("event", mix([(.06 * i, G(n(m), .5, .36), .55) for i, m in enumerate(("B6", "G#6", "F#6", "E6"))] + [(.26, K(n("E5"), .5, .42), .6)], 1.15, .3, 1.3))
    s["hint_open"] = ("event", mix([(0, C(n("F#5"), .4, .42), .75), (.15, C(n("C#6"), .8, .46), .8)], 1.25, .3, 1.4))
    s["wind_bell"] = ("event", mix([(0, G(n("C#6"), 1.1, .5), .75), (.12, G(n("G#6"), 1.0, .4), .5), (.30, G(n("F#6"), 1.2, .34), .45)], 1.9, .4, 1.9))
    s["npc_voice"] = ("move", babble())
    return s


def level(y, kind):
    x = hp(y, 90)
    w = int(0.12 * SR)
    e = np.convolve(x ** 2, np.ones(w) / w, "full")
    g = 10 ** (LEVEL[kind] / 20) / (np.sqrt(e.max()) + 1e-12)
    y = y * g
    top = 10 ** (PEAK_DBFS / 20)
    if np.abs(y).max() > top:
        y = y * top / np.abs(y).max()
    first = int(np.argmax(np.abs(y) > 10 ** (-36 / 20)))          # 들리기 전의 빈 앞머리를 덜어 낸다(누름 → 소리가 바로)
    y = y[max(0, first - int(0.003 * SR)):]
    return fade(y, 0.001, 0.004)


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    rows = []
    for name, (kind, y) in table().items():
        y = level(y, kind)
        first = np.argmax(np.abs(y) > 10 ** (-36 / 20)) / SR * 1000
        assert first <= 10.0, (name, "starts late", first)
        assert len(y) / SR <= 3.0, name
        sf.write(os.path.join(out, name + ".wav"), y, SR, subtype="PCM_16")
        rows.append("%-14s %-6s %4.2f s peak %5.1f dBFS first %3.0f ms" % (name, kind, len(y) / SR, 20 * np.log10(np.abs(y).max()), first))
    print("\n".join(rows))
    print("SFX files=%d" % len(rows))
