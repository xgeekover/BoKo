"""BoKo 여섯 곡. 모두 같은 짧은 가락("보코의 걸음" = 솔 도 레 미)을 섬마다 다른 악기 · 조 · 박자로 부른다."""
import sys
import numpy as np
import pyloudnorm
from engine import *

METER = pyloudnorm.Meter(SR).integrated_loudness


def ch(*names):
    return [midi(n) for n in names]


# ---------------------------------------------------------------- 1. 첫 화면 · 월드맵 — 구름 위의 아침 (다장조 · 74)
def title():
    s = Song(74, 32, seed=11, human=0.009)
    C9, A9, F9, G9, E7, CE, D9, C6 = (("C2", ch("G3", "D4", "E4", "G4")), ("A1", ch("G3", "C4", "E4", "G4")), ("F1", ch("A3", "C4", "E4", "G4")),
        ("G1", ch("A3", "C4", "D4", "F4")), ("E2", ch("G3", "B3", "D4", "E4")), ("E2", ch("G3", "C4", "D4", "G4")), ("D2", ch("F3", "A3", "C4", "D4")), ("C2", ch("G3", "A3", "C4", "E4")))
    A = [C9, A9, F9, G9, C9, E7, F9, G9]
    B = [A9, E7, F9, CE, D9, G9, C9, C6]
    form = A + A + B + A
    for b, (root, v) in enumerate(form):
        sec = b // 8
        r = midi(root)
        s.note(felt_piano, r + 12, b, 0, 3.6, 0.46, 0.42, 0.9, 0.22)
        order = [(0.5, 0), (1, 1), (1.5, 2), (2, 3), (3, 2), (3.5, 1)] if b % 2 == 0 else [(0.5, 0), (1, 2), (1.5, 1), (2, 3), (2.5, 2)]
        for at, i in order:
            s.note(felt_piano, v[i], b, at, 1.6, 0.34 if sec != 2 else 0.28, 0.40 + 0.06 * i, 0.85, 0.28)
        s.chord_pad([r + 24 if r + 24 < 60 else r + 12] + v, b, 0, 4, [0.55, 0.75, 1.0, 0.8][sec], 1050, 0.95, 0.5)
        if sec:
            s.note(bass, r + 12 if r < 33 else r, b, 0, 2.2, 0.5, 0.5, 0.62, 0.05)
            s.note(bass, r + 12 if r < 33 else r, b, 2.5, 1.2, 0.36, 0.5, 0.5, 0.05)
        if sec in (1, 3):
            for q in (1, 3):
                s.hit(brush, b, q, 0.42, 0.58, 0.7, 0.2, b)
        if sec == 3:
            s.hit(soft_kick, b, 0, 0.36, 0.5, 0.6, 0.04)
    mel = "r:1 G4:.5 C5:.5 D5:1 E5:1 | E5':1.5 D5:.5 C5:2 | r:1 A4:.5 C5:.5 D5:1 C5:1 | D5:3 r:1 |" \
          "r:1 G4:.5 C5:.5 D5:1 E5:1 | G5!:1.5 E5:.5 D5:2 | r:1 C5:.5 D5:.5 E5:1 C5:1 | D5:1.5 C5':.5 A4:2"
    s.line(kalimba, mel, 0, 0.42, 0.62, 0.85, 0.42, 0)
    s.line(kalimba, mel, 8, 0.54, 0.62, 1.0, 0.42, 0)
    s.line(felt_piano, mel, 8, 0.34, 0.45, 0.8, 0.3, 1)
    s.line(flute, "E5:2 r:.5 C5':.5 D5:1 | B4:3 r:1 | A4:1 C5:1 E5:1 G5:1 | E5:3 r:1 | F5:1.5 E5:.5 D5:1 C5:1 | D5:2 A4':1 C5:1 | G4:3 r:1 | r:4", 16, 0.5, 0.45, 0.9, 0.5)
    s.line(glock, "r:4 | r:2 G5:.5 B5:.5 E6':1 | r:4 | r:2 G5:.5 C6:.5 E6':1 | r:4 | r:2 A5:.5 D6:.5 F6':1 | r:1 G5:.5 B5:.5 D6:.5 G6':1.5 | r:4", 16, 0.34, 0.68, 0.7, 0.6)
    s.line(kalimba, mel, 24, 0.5, 0.62, 0.95, 0.42)
    s.line(flute, "r:4 | r:2 G4':2 | A4:4 | A4:2 F4':2 | r:4 | B4:4 | A4:4 | C5:2 A4':2", 24, 0.34, 0.38, 0.75, 0.55)
    return s.finish(2.6, 9000, 0.55, -19.5, 21, 0.0, METER)


# ---------------------------------------------------------------- 2. 모험섬 — 산들바람 언덕 (사장조 · 80, 살짝 통통)
def island():
    s = Song(80, 32, seed=22, swing=0.58, human=0.008)
    G, Em, C, D6, Bm, Ds, Am, G6 = (("G2", ch("D4", "A4", "B4", "D5")), ("E2", ch("D4", "G4", "B4", "E5")), ("C2", ch("E4", "G4", "B4", "E5")),
        ("D2", ch("D4", "F#4", "A4", "B4")), ("B1", ch("D4", "F#4", "A4", "D5")), ("D2", ch("D4", "G4", "A4", "C5")), ("A1", ch("C4", "E4", "G4", "C5")), ("G2", ch("D4", "G4", "B4", "E5")))
    A = [G, Em, C, D6, G, Bm, C, Ds]
    B = [Em, Bm, C, G, Am, Ds, G, G6]
    for b, (root, v) in enumerate(A + A + B + A):
        sec = b // 8
        r = midi(root)
        pat = [(0, 0, .5), (.5, 2, .3), (1, 3, .42), (1.5, 1, .28), (2, 0, .4), (2.5, 2, .3), (3, 3, .38), (3.5, 1, .24)]
        if b % 4 == 3:
            pat = pat[:6]
        for at, i, vel in pat:
            s.note(ukulele, v[i], b, at, 1.3, vel, 0.36 + 0.05 * i, 0.95, 0.2)
        s.note(bass, r + 12 if r < 38 else r, b, 0, 1.5, 0.52, 0.5, 0.7, 0.05)
        s.note(bass, (r + 12 if r < 38 else r) + 7 - (12 if r > 40 else 0), b, 2.5, 1.1, 0.36, 0.5, 0.6, 0.05)
        s.chord_pad([x for x in v[:3]], b, 0, 4, [0.4, 0.55, 0.8, 0.6][sec], 1100, 0.7, 0.5)
        if sec:
            for q in range(4):
                s.hit(shaker, b, q + 0.5, 0.42 if q % 2 else 0.3, 0.66, 0.8, 0.12, b * 4 + q)
        if sec in (1, 3):
            s.hit(snap, b, 1, 0.4, 0.42, 0.6, 0.3, b)
            s.hit(snap, b, 3, 0.44, 0.42, 0.6, 0.3, b + 1)
            s.hit(soft_kick, b, 0, 0.4, 0.5, 0.6, 0.03)
    mel = "r:1 D5:.5 G5:.5 A5:1 B5:1 | A5':.5 G5:.5 E5:1 r:2 | r:1 E5:.5 G5:.5 A5:1 G5:1 | F#5:1.5 E5':.5 D5:2 |" \
          "r:1 D5:.5 G5:.5 A5:1 B5:1 | D6!:1.5 B5:.5 A5:2 | r:1 G5:.5 A5:.5 B5:1 G5:1 | A5:3 r:1"
    s.line(marimba, mel, 0, 0.44, 0.6, 0.95, 0.3)
    s.line(marimba, mel, 8, 0.56, 0.6, 1.05, 0.3)
    s.line(kalimba, "r:4 | r:2 B5:.5 G5':.5 E5':1 | r:4 | r:2 D6':.5 A5':.5 F#5':1 | r:4 | r:3 F#5':.5 A5':.5 | r:4 | r:2 C6':.5 A5':.5 G5':1", 8, 0.36, 0.72, 0.7, 0.45)
    s.line(flute, "B4:1.5 A4:.5 G4:2 | F#4:1 A4:1 D5:2 | E5:1 D5:1 B4:1 A4:1 | G4:3 r:1 | C5:1.5 B4:.5 A4:1 G4:1 | A4:2 G4':1 E4:1 | G4:3 r:1 | r:2 D5':.5 E5':.5 G5':1", 16, 0.52, 0.44, 0.95, 0.42)
    s.line(marimba, mel, 24, 0.52, 0.6, 1.0, 0.3)
    s.line(flute, "D4:4 | r:2 G4':2 | E4:4 | r:2 F#4':2 | D4:4 | F#4:4 | E4:4 | G4:2 F#4':2", 24, 0.3, 0.38, 0.7, 0.5)
    s.bed(loop_noise(s.n, 40, 220, 2600, (11, 5), 0.8), 0.0055)            # 먼 파도 같은 바람
    return s.finish(1.7, 9500, 0.42, -19.5, 22, 0.0, METER)


# ---------------------------------------------------------------- 3. 로보 공장섬 — 느긋한 톱니바퀴 (바장조 · 76)
def factory():
    s = Song(76, 32, seed=33, human=0.005)
    F, Dm, Bb, Cs, Am, FA, Gm, F6 = (("F2", ch("A3", "C4", "G4", "C5")), ("D2", ch("A3", "C4", "F4", "A4")), ("Bb1", ch("A3", "D4", "F4", "A4")), ("C2", ch("Bb3", "D4", "F4", "G4")),
        ("A1", ch("G3", "C4", "E4", "G4")), ("A1", ch("A3", "C4", "F4", "A4")), ("G1", ch("Bb3", "D4", "F4", "A4")), ("F2", ch("A3", "C4", "D4", "G4")))
    A = [F, Dm, Bb, Cs, F, Am, Bb, Cs]
    B = [Dm, Am, Bb, FA, Gm, Cs, F, F6]
    for b, (root, v) in enumerate(A + A + B + A):
        sec = b // 8
        r = midi(root)
        lo = r + 12 if r < 36 else r
        gear = [v[1], v[2], v[3], v[1], v[2], v[3], v[2], v[1]]                 # 3 + 3 + 2로 도는 톱니
        for i, m in enumerate(gear):
            if sec == 2 and i % 2:
                continue
            s.note(music_box, m + 12, b, i * 0.5, 1.0, 0.40 if i in (0, 3, 6) else 0.26, 0.66 if i % 2 else 0.58, 0.62, 0.32)
        for m in v[:3]:
            s.note(rhodes, m, b, 0, 1.9, 0.36, 0.42, 0.62, 0.25)
            s.note(rhodes, m, b, 2.5, 1.2, 0.27, 0.42, 0.56, 0.25)
        s.note(bass, lo, b, 0, 1.2, 0.54, 0.5, 0.72, 0.04)
        s.note(bass, lo + 7 if lo < 41 else lo - 5, b, 1.5, 0.6, 0.32, 0.5, 0.6, 0.04)
        s.note(bass, lo, b, 2.5, 1.0, 0.4, 0.5, 0.65, 0.04)
        s.chord_pad(v[:3], b, 0, 4, [0.35, 0.5, 0.9, 0.55][sec], 950, 0.7, 0.5)
        for q in range(4):
            s.hit(tick, b, q, 0.55 if q % 2 == 0 else 0.42, 0.36, 0.75, 0.3, q)     # 똑 · 딱
        if sec in (1, 3):
            s.hit(brush, b, 1, 0.45, 0.6, 0.6, 0.15, b)
            s.hit(brush, b, 3, 0.5, 0.6, 0.6, 0.15, b + 2)
            s.hit(soft_kick, b, 0, 0.42, 0.5, 0.6, 0.03)
            s.hit(soft_kick, b, 2.5, 0.28, 0.5, 0.5, 0.03)
    mel = "A5:.75 G5:.75 F5':.5 C5:1 r:1 | D5:.75 F5:.75 A5':.5 G5:1 r:1 | F5:.75 G5:.75 A5:.5 C6:1 A5':1 | G5:2.5 r:1.5 |" \
          "A5:.75 G5:.75 F5':.5 C5:1 r:1 | C5:.75 E5:.75 G5:.5 A5:1 r:1 | C6:.75 A5:.75 F5':.5 G5:1 F5':1 | D5:1 C5:2 r:1"
    s.line(marimba, mel, 0, 0.42, 0.55, 0.9, 0.26, -1)
    s.line(marimba, mel, 8, 0.54, 0.55, 1.0, 0.26, -1)
    s.line(celesta, mel, 8, 0.3, 0.62, 0.6, 0.4, 0)
    s.line(flute, "F5:2 E5':1 D5:1 | C5:3 r:1 | D5:1 F5:1 A5:2 | C5:3 r:1 | Bb4:1 D5:1 F5:1 A5':1 | G5:2 F5':1 D5:1 | C5:3 r:1 | r:4", 16, 0.42, 0.42, 0.75, 0.48)
    s.line(marimba, mel, 24, 0.5, 0.55, 0.95, 0.26, -1)
    s.line(celesta, "r:3 C6':.5 F6':.5 | r:4 | r:3 D6':.5 F6':.5 | r:4 | r:3 C6':.5 A6':.5 | r:4 | r:4 | r:2 G6':.5 F6':.5 D6':1", 24, 0.3, 0.7, 0.6, 0.55)
    return s.finish(1.5, 8000, 0.42, -19.5, 23, 0.05, METER)


# ---------------------------------------------------------------- 4. 신비의 숲섬 — 이슬 맺힌 숲 (내림마장조 · 세 박자 · 70)
def forest():
    s = Song(70, 40, beats=3, seed=44, human=0.012)
    E9, C9, A9, Bs, G7, F9 = (("Eb2", ch("Bb3", "F4", "G4", "Bb4")), ("C2", ch("Bb3", "Eb4", "G4", "Bb4")), ("Ab1", ch("C4", "Eb4", "G4", "Bb4")), ("Bb1", ch("C4", "Eb4", "F4", "Ab4")),
        ("G1", ch("Bb3", "D4", "F4", "G4")), ("F1", ch("Ab3", "C4", "Eb4", "Bb4")))
    A = [E9, C9, A9, Bs, E9, G7, A9, Bs]
    B = [F9, Bs, G7, C9, A9, G7, F9, Bs]
    for b, (root, v) in enumerate(A + A + B + A + B):
        sec = b // 8
        r = midi(root) + 12
        seq = [r, v[0], v[1], v[2], v[3], v[2]] if b % 2 == 0 else [r, v[1], v[2], v[3], v[2] + 12, v[3]]
        for i, m in enumerate(seq):
            s.note(harp, m, b, i * 0.5, 2.0, 0.46 if i == 0 else 0.32, 0.34 + 0.07 * i, 0.95, 0.42)
        s.chord_pad([r] + v, b, 0, 3, [0.6, 0.75, 1.0, 0.7, 0.9][sec], 900, 1.0, 0.6)
        s.note(bass, r if r < 40 else r - 12, b, 0, 2.4, 0.34, 0.5, 0.55, 0.05)
    mel = "r:1 Bb4:.5 Eb5:.5 F5:1 | G5:2 F5':1 | Eb5:2 C5':1 | F5:2.6 r:.4 | r:1 Bb4:.5 Eb5:.5 F5:1 | G5:1.5 Bb5':.5 G5:1 | Eb5:2 C5':1 | F5:2.6 r:.4"
    bridge = "Ab5:2 G5':1 | F5:2.6 r:.4 | D5:1 F5:1 Bb5:1 | G5:2.6 r:.4 | Eb5:1 G5:1 C6:1 | Bb5:2 G5':1 | Ab5:1.5 G5':.5 F5:1 | F5:2 r:1"
    s.line(celesta, "r:3 | r:1 G5:.5 Bb5':.5 D6':1 | r:3 | r:1.5 F5:.5 Ab5':.5 C6':.5 | r:3 | r:1 D6:.5 Bb5':.5 G5':1 | r:3 | r:1 C6':.5 Bb5':.5 F5':1", 0, 0.42, 0.66, 0.8, 0.6)
    s.line(flute, mel, 8, 0.52, 0.45, 1.0, 0.55)
    s.line(flute, bridge, 16, 0.55, 0.45, 1.0, 0.55)
    s.line(celesta, "r:3 | r:1.5 Bb5':.5 C6':.5 F6':.5 | r:3 | r:1.5 D6':.5 Eb6':.5 G6':.5 | r:3 | r:3 | r:3 | r:1 F6':.5 Eb6':.5 C6':1", 16, 0.32, 0.7, 0.65, 0.65)
    s.line(celesta, mel, 24, 0.46, 0.6, 0.95, 0.55)
    s.line(flute, "r:3 | Bb4:3 | C5:3 | F4:3 | r:3 | D5:3 | C5:3 | F4:2 r:1", 24, 0.3, 0.4, 0.8, 0.6)
    s.line(harp, bridge, 32, 0.52, 0.6, 1.1, 0.5)
    s.line(flute, "C5:3 | F4:3 | Bb4:3 | G4:3 | C5:3 | Bb4:3 | C5:3 | r:3", 32, 0.3, 0.4, 0.8, 0.6)
    s.bed(loop_noise(s.n, 60, 500, 3800, (7, 3), 0.85), 0.0045)             # 잎 사이 바람
    return s.finish(3.0, 8500, 0.62, -20.0, 24, 0.05, METER)


# ---------------------------------------------------------------- 5. 별항구 — 별빛 항해 (라장조 · 60)
def space():
    s = Song(60, 24, seed=55, human=0.012)
    D9, B11, G9, As, Fm, E9, DF, D69 = (("D2", ch("A3", "E4", "F#4", "A4")), ("B1", ch("A3", "D4", "E4", "F#4")), ("G1", ch("B3", "D4", "F#4", "A4")), ("A1", ch("B3", "D4", "E4", "F#4")),
        ("F#1", ch("A3", "C#4", "E4", "A4")), ("E2", ch("G3", "B3", "D4", "E4")), ("F#1", ch("A3", "D4", "E4", "A4")), ("D2", ch("A3", "B3", "E4", "F#4")))
    A = [D9, B11, G9, As, D9, Fm, G9, E9]
    B = [B11, G9, DF, As, E9, G9, D9, D69]
    for b, (root, v) in enumerate(A + A + B):
        sec = b // 8
        r = midi(root) + 12
        s.chord_pad([r] + v, b, 0, 4, [0.85, 0.95, 1.1][sec], 1500, 1.15, 0.7, 0.02)
        for i, m in enumerate(v):
            s.note(rhodes, m, b, 0.04 * i, 3.2, 0.38 - 0.03 * i, 0.38 + 0.07 * i, 0.75, 0.45)
        s.note(bass, r if r < 40 else r - 12, b, 0, 3.4, 0.4, 0.5, 0.62, 0.05)
        arp = [v[0] + 12, v[1] + 12, v[3] + 12, v[2] + 12] if b % 2 == 0 else [v[3] + 12, v[2] + 12, v[1] + 12]
        for i, m in enumerate(arp):
            at = 1.5 + 0.5 * i
            for e, g in enumerate((1.0, 0.42, 0.18)):                            # 별빛의 메아리
                s.note(glock, m, b, at + 0.75 * e, 1.0, 0.34 * g + 0.03, [0.7, 0.3, 0.6][e], 0.62 * g, 0.6)
    mel = "r:1 A4:1 D5:1 E5:1 | F#5:3 r:1 | r:1 E5:1 D5:1 B4':1 | B4:3 r:1 | r:1 A4:1 D5:1 E5:1 | A5:2.5 F#5':1.5 | E5:1 F#5:1 D5:2 | E5:3 r:1"
    s.line(celesta, mel, 0, 0.4, 0.58, 0.85, 0.6)
    s.line(flute, mel, 8, 0.44, 0.44, 0.9, 0.62)
    s.line(celesta, mel, 8, 0.26, 0.6, 0.6, 0.65, 1)
    s.line(flute, "D5:2 E5:1 F#5:1 | B4:3 r:1 | A4:1 D5:1 F#5:2 | E5:3 r:1 | G5:1.5 F#5':.5 E5:1 D5:1 | B4:2 D5:2 | F#4:3 r:1 | r:4", 16, 0.46, 0.44, 0.9, 0.62)
    s.line(celesta, "r:4 | r:2 D6':.5 F#6':.5 A6':1 | r:4 | r:2 B5':.5 E6':.5 F#6':1 | r:4 | r:2 D6':.5 A5':.5 F#5':1 | r:1 A5':.5 D6':.5 E6':.5 F#6':1.5 | r:4", 16, 0.3, 0.68, 0.65, 0.7)
    return s.finish(3.8, 9500, 0.7, -20.0, 25, 0.0, METER)


# ---------------------------------------------------------------- 6. 끝 — 돌아오는 길 (다장조 · 70)
def ending():
    s = Song(70, 32, seed=66, human=0.010)
    C9, A9, F9, G9, E7, CE, D9, C6 = (("C2", ch("G3", "D4", "E4", "G4")), ("A1", ch("G3", "C4", "E4", "G4")), ("F1", ch("A3", "C4", "E4", "G4")),
        ("G1", ch("A3", "C4", "D4", "F4")), ("E2", ch("G3", "B3", "D4", "E4")), ("E2", ch("G3", "C4", "D4", "G4")), ("D2", ch("F3", "A3", "C4", "D4")), ("C2", ch("G3", "A3", "C4", "E4")))
    A = [F9, G9, E7, A9, D9, G9, C9, C6]
    B = [A9, E7, F9, CE, D9, E7, F9, G9]
    for b, (root, v) in enumerate(A + A + B + A):
        sec = b // 8
        r = midi(root)
        s.note(felt_piano, r + 12, b, 0, 3.6, 0.5, 0.42, 0.95, 0.24)
        for at, i in [(0.5, 0), (1, 1), (1.5, 2), (2, 3), (2.5, 2), (3, 1), (3.5, 2)][: 7 if b % 4 != 3 else 5]:
            s.note(felt_piano, v[i], b, at, 1.6, 0.36, 0.40 + 0.06 * i, 0.85, 0.28)
        s.chord_pad([r + 24 if r + 24 < 60 else r + 12] + v, b, 0, 4, [0.6, 0.9, 1.1, 1.15][sec], 1250, 1.05, 0.5)
        s.chord_pad([v[-1] + 12, v[1] + 12], b, 0, 4, [0.0, 0.3, 0.5, 0.6][sec], 1600, 0.6, 0.6)
        if sec:
            lo = r + 12 if r < 33 else r
            s.note(bass, lo, b, 0, 2.2, 0.5, 0.5, 0.66, 0.05)
            s.note(bass, lo, b, 2.5, 1.2, 0.36, 0.5, 0.55, 0.05)
        if sec in (1, 3):
            for q in range(4):
                s.hit(shaker, b, q + 0.5, 0.3, 0.66, 0.6, 0.15, b + q)
            s.hit(soft_kick, b, 0, 0.42, 0.5, 0.6, 0.04)
            s.hit(brush, b, 2, 0.42, 0.58, 0.6, 0.2, b)
    mel = "r:1 G4:.5 C5:.5 D5:1 E5:1 | D5:2 B4':2 | r:1 B4:.5 D5:.5 E5:1 G5:1 | E5:3 r:1 | r:1 D5:.5 E5:.5 F5:1 A5:1 | G5!:1.5 F5':.5 D5:2 | E5:1 D5:1 C5:2 | r:4"
    s.line(felt_piano, mel, 0, 0.5, 0.56, 1.0, 0.32)
    s.line(kalimba, mel, 8, 0.52, 0.62, 0.95, 0.42)
    s.line(flute, "r:4 | G4:4 | r:4 | C5:2 B4':2 | A4:4 | B4:4 | G4:4 | r:4", 8, 0.32, 0.38, 0.8, 0.55)
    s.line(flute, "E5:2 r:.5 C5':.5 D5:1 | B4:3 r:1 | A4:1 C5:1 E5:1 G5:1 | E5:3 r:1 | F5:1.5 E5:.5 D5:1 C5:1 | G5:2 E5':1 D5:1 | C5:2 A4:1 C5:1 | D5:3 r:1", 16, 0.54, 0.45, 1.0, 0.5)
    s.line(harp, "r:4 | r:2 G5:.5 B5:.5 E6':1 | r:4 | r:2 G5:.5 C6:.5 E6':1 | r:4 | r:2 G5:.5 B5:.5 D6':1 | r:4 | r:2 A5:.5 C6:.5 D6':1", 16, 0.42, 0.66, 0.8, 0.5)
    s.line(marimba, mel, 24, 0.44, 0.6, 0.85, 0.35)
    s.line(kalimba, mel, 24, 0.44, 0.64, 0.8, 0.42)
    s.line(flute, mel, 24, 0.38, 0.4, 0.8, 0.55)
    s.line(glock, "r:4 | r:3 B5':.5 D6':.5 | r:4 | r:2 C6':.5 E6':.5 G6':1 | r:4 | r:3 D6':.5 F6':.5 | r:4 | r:1 G5':.5 C6':.5 D6':.5 E6':1.5", 24, 0.34, 0.7, 0.7, 0.6)
    return s.finish(2.8, 9000, 0.55, -19.0, 26, 0.0, METER)


ALL = {"title": title, "island": island, "factory": factory, "forest": forest, "space": space, "ending": ending}

SONGS_SEEN = {}

if __name__ == "__main__":
    import soundfile as sf, os, time
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for n in (sys.argv[2:] or ALL):
        t0 = time.time()
        y = ALL[n]()
        sf.write(f"{out}/{n}.wav", y.T, SR, subtype="PCM_24")
        print(n, "%.1f s" % (y.shape[1] / SR), "LUFS %.1f" % METER(y.T), "peak %.1f dB" % (20 * np.log10(np.abs(y).max())), "made in %.0f s" % (time.time() - t0), flush=True)
