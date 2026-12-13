#!/usr/bin/env python3
"""BoKo 자체 합성 효과음 31개(GAME_DESIGN §9.9 표 `core.sfx.*` — P6-SN, Queen D-110 OD-10 "자체 합성 효과음").

Python **표준 라이브러리만** 쓴다(numpy·ffmpeg·sox 없음). 소리마다 고정 시드·고정 매개변수 → 16비트 모노 44.1 kHz PCM WAV
(`assets/audio/sfx/boko_synth/<키 마지막 마디>.wav` — GAME_DESIGN §9.9 "소리 파일 규칙"). Godot 가져오기는 기본(QOA 압축 —
PHASE6_NOTES_S 7.1절)에 맡긴다.

**같은 바이트 보장**: 몇 번을 돌려도, 어느 기계에서 돌려도 같은 파일이 나오게 libm(`math.sin`·`math.exp`·`math.log`·`pow` — 구현마다 마지막 자리가
다를 수 있다)을 쓰지 않는다. 사인·지수·로그는 이 파일의 급수(사칙 연산은 IEEE 754가 결과를 정확히 정한다 — 반올림까지 같다)으로,
범위 줄이기는 `math.fmod`·`math.ldexp`·`math.frexp`(모두 정확한 연산)로 한다. 잡음은 `random.Random(시드).random()`(메르센 트위스터 — 판과 무관).

어린이 귀 기준(GAME_DESIGN §10.1): 짧고 부드럽게 · 부저·사이렌·비명 없음 · 날카로운 시작 없음(시작 2~6 ms 경사) · 높은 잡음은 저역
통과로 누그러뜨림. 파일 피크 = PEAK_DBFS(−4 dBFS) — 기본 설정 음량(Master·Sfx 0.8 = −3.9 dB)에서 출력 피크 ≈ −7.9 dBFS
(정본 ≤ −6 dBFS, `tests/unit/presentation/audio/test_sfx_levels.gd`가 QOA로 풀어 다시 잰다). 앞 무음(−40 dBFS 아래) ≤ 20 ms도 같은 시험.
귀로 듣는 확인은 사람 몫(사람 확인 대기 — 이 도구가 대신하지 않는다).

쓰임(저장소 뿌리에서):
  python3 -I tools/development/audio/synth_sfx.py            # assets/audio/sfx/boko_synth/ 에 31개 쓰기 + 표 출력
  python3 -I tools/development/audio/synth_sfx.py --check    # 다시 합성해 저장된 파일과 바이트 비교만(쓰지 않음)
  python3 -I tools/development/audio/synth_sfx.py --out <폴더> [--only a,b]
출력 줄: 소리마다 `SFX <이름> dur_s=… peak_dbfs=… lead_ms=… bytes=… sha256=…`, 끝 줄
  `SYNTH_SFX RESULT: PASS|FAIL count=<n> mismatched=<n> violations=<n>` → 종료 0 PASS · 1 FAIL · 2 사용법.
검사(합성 직후, 파일 기준): 피크 ≤ PEAK_DBFS + 0.01 · 앞 무음(파일 −36 dBFS 아래) ≤ 10 ms · 길이 ≤ 그 소리의 상한(진행 소리 2 s, 그 밖 3 s).
"""
from __future__ import annotations

import argparse
import hashlib
import io
import math
import os
import random
import struct
import sys
import wave

SR = 44100
PEAK_DBFS = -4.0
OUT_DIR = os.path.join("assets", "audio", "sfx", "boko_synth")

PI = 3.141592653589793
TWO_PI = 6.283185307179586
HALF_PI = 1.5707963267948966
LN2 = 0.6931471805599453


# ------------------------------------------------------------------ 결정적 수학(사칙 연산 + fmod·ldexp만)

def dsin(x: float) -> float:
    """사인 — [-π/2, π/2]로 줄인 뒤 테일러 17차(오차 < 1e-11)."""
    x = math.fmod(x, TWO_PI)
    if x > PI:
        x -= TWO_PI
    elif x < -PI:
        x += TWO_PI
    if x > HALF_PI:
        x = PI - x
    elif x < -HALF_PI:
        x = -PI - x
    x2 = x * x
    return x * (1.0 - x2 / 6.0 * (1.0 - x2 / 20.0 * (1.0 - x2 / 42.0 * (1.0 - x2 / 72.0 * (1.0 - x2 / 110.0 * (
        1.0 - x2 / 156.0 * (1.0 - x2 / 210.0 * (1.0 - x2 / 272.0))))))))


def dexp(x: float) -> float:
    """e^x — x = k·ln2 + r(|r| ≤ ln2/2)로 나눠 r은 테일러 14차, 2^k는 ldexp(정확)."""
    if x < -700.0:
        return 0.0
    k = int(round(x / LN2))
    r = x - k * LN2
    term = 1.0
    total = 1.0
    for i in range(1, 15):
        term = term * r / i
        total += term
    return math.ldexp(total, k)


def dlog(x: float) -> float:
    """자연로그 — frexp(정확)로 x = m·2^e(m ∈ [0.5, 1)), ln m = 2·atanh((m−1)/(m+1)) 급수 30항."""
    if x <= 0.0:
        raise ValueError("dlog of non-positive")
    m, e = math.frexp(x)
    z = (m - 1.0) / (m + 1.0)
    z2 = z * z
    term = z
    total = 0.0
    for k in range(30):
        total += term / (2 * k + 1)
        term *= z2
    return e * LN2 + 2.0 * total


def semis(n: float) -> float:
    """반음 n개 비율 2^(n/12)."""
    return dexp(n / 12.0 * LN2)


def note(name: str) -> float:
    """음 이름(C4 = 261.63 Hz, A4 = 440) → 주파수. 예: 'E5', 'F#4', 'Bb3'."""
    steps = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    base = steps[name[0]]
    rest = name[1:]
    if rest.startswith("#"):
        base += 1
        rest = rest[1:]
    elif rest.startswith("b"):
        base -= 1
        rest = rest[1:]
    octave = int(rest)
    return 440.0 * semis(base + (octave - 4) * 12)


# ------------------------------------------------------------------ 버퍼·봉투·발진기

def n_of(sec: float) -> int:
    return int(round(sec * SR))


def zeros(sec: float) -> list[float]:
    return [0.0] * n_of(sec)


def mix(dst: list[float], src: list[float], at_sec: float = 0.0, gain: float = 1.0) -> list[float]:
    """src를 dst의 at_sec 자리에 더한다(dst가 짧으면 늘린다)."""
    off = n_of(at_sec)
    need = off + len(src)
    if need > len(dst):
        dst.extend([0.0] * (need - len(dst)))
    for i, s in enumerate(src):
        dst[off + i] += s * gain
    return dst


def env(n: int, attack: float, tau: float | None, release: float = 0.015, hold: float = 0.0) -> list[float]:
    """선형 시작(attack s) → 유지(hold s) → 지수 감쇠(시간 상수 tau s, None이면 평평) → 끝 release s 선형 사라짐."""
    out = [0.0] * n
    a = max(1, n_of(attack))
    h = n_of(hold)
    r = max(1, n_of(release))
    for i in range(n):
        if i < a:
            g = i / a
        elif i < a + h or tau is None:
            g = 1.0
        else:
            g = dexp(-(i - a - h) / (tau * SR))
        if i >= n - r:
            g *= (n - i) / r
        out[i] = g
    return out


def glide(f0: float, f1: float, n: int, curve: str = "exp") -> list[float]:
    """주파수 길: f0 → f1(exp = 음정으로 고르게 · lin = Hz로 고르게)."""
    if n <= 1 or f0 == f1:
        return [f0] * n
    out = [0.0] * n
    if curve == "exp":
        ratio_log = dlog(f1 / f0)
        for i in range(n):
            out[i] = f0 * dexp(ratio_log * i / (n - 1))
    else:
        for i in range(n):
            out[i] = f0 + (f1 - f0) * i / (n - 1)
    return out


def sine(freqs: list[float], amp: list[float] | float = 1.0, phase: float = 0.0,
         vib_rate: float = 0.0, vib_semi: float = 0.0, shape: str = "sine") -> list[float]:
    """주파수 목록대로 위상을 쌓는 발진기. shape = sine · tri(부드러운 세모) · soft(사인 + 약한 3·5배음)."""
    n = len(freqs)
    out = [0.0] * n
    ph = phase
    vib_ph = 0.0
    vib_ratio_cache = vib_semi != 0.0 and vib_rate > 0.0
    for i in range(n):
        f = freqs[i]
        if vib_ratio_cache:
            f *= semis(vib_semi * dsin(vib_ph))
            vib_ph += TWO_PI * vib_rate / SR
            if vib_ph >= TWO_PI:
                vib_ph -= TWO_PI
        if shape == "sine":
            v = dsin(ph)
        elif shape == "tri":
            p = ph / TWO_PI
            v = 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p
        else:   # soft
            v = dsin(ph) + 0.18 * dsin(3.0 * ph) + 0.06 * dsin(5.0 * ph)
        a = amp[i] if isinstance(amp, list) else amp
        out[i] = v * a
        ph += TWO_PI * f / SR
        if ph >= TWO_PI:
            ph -= TWO_PI
    return out


def noise(n: int, rng: random.Random) -> list[float]:
    return [rng.random() * 2.0 - 1.0 for _ in range(n)]


def lowpass(x: list[float], cutoff: float | list[float]) -> list[float]:
    """한 극 저역 통과(차단 Hz — 목록이면 샘플마다)."""
    out = [0.0] * len(x)
    y = 0.0
    fixed = not isinstance(cutoff, list)
    a_fixed = 1.0 - dexp(-TWO_PI * cutoff / SR) if fixed else 0.0
    for i, v in enumerate(x):
        a = a_fixed if fixed else 1.0 - dexp(-TWO_PI * cutoff[i] / SR)
        y += a * (v - y)
        out[i] = y
    return out


def highpass(x: list[float], cutoff: float) -> list[float]:
    lp = lowpass(x, cutoff)
    return [v - l for v, l in zip(x, lp)]


def bandpass(x: list[float], center: float | list[float], q: float = 2.0) -> list[float]:
    """상태 변수 필터(Chamberlin) 대역 통과 — 중심 Hz(목록이면 쓸어 가기), q 클수록 좁다."""
    out = [0.0] * len(x)
    low = 0.0
    band = 0.0
    damp = 1.0 / q
    fixed = not isinstance(center, list)
    f_fixed = 2.0 * dsin(PI * min(center, SR / 6.0) / SR) if fixed else 0.0
    for i, v in enumerate(x):
        f = f_fixed if fixed else 2.0 * dsin(PI * min(center[i], SR / 6.0) / SR)
        low += f * band
        high = v - low - damp * band
        band += f * high
        out[i] = band
    return out


def mul(x: list[float], g: list[float]) -> list[float]:
    return [a * b for a, b in zip(x, g)]


# ------------------------------------------------------------------ 악기 조각

def bell(freq: float, dur: float, tau: float = 0.35, ratio: float = 3.5, index: float = 2.2, attack: float = 0.003) -> list[float]:
    """FM 종(수정·방울) — 변조 지수가 빨리 줄어 맑게 남는다."""
    n = n_of(dur)
    amp = env(n, attack, tau)
    out = [0.0] * n
    pc = 0.0
    pm = 0.0
    wc = TWO_PI * freq / SR
    wm = TWO_PI * freq * ratio / SR
    idx_tau = tau * 0.35 * SR
    for i in range(n):
        idx = index * dexp(-i / idx_tau)
        out[i] = dsin(pc + idx * dsin(pm)) * amp[i]
        pc += wc
        pm += wm
        if pc >= TWO_PI:
            pc -= TWO_PI
        if pm >= TWO_PI:
            pm -= TWO_PI
    return out


def marimba(freq: float, dur: float, tau: float = 0.18, attack: float = 0.003) -> list[float]:
    """마림바·실로폰 — 기본음 + 4배·10배 부분음(빨리 사라짐)."""
    n = n_of(dur)
    out = sine([freq] * n, env(n, attack, tau))
    mix(out, sine([freq * 4.0] * n, env(n, attack, tau * 0.25)), 0.0, 0.28)
    mix(out, sine([freq * 10.0] * n, env(n, attack, tau * 0.08)), 0.0, 0.08)
    return out


def knock(freq: float, rng: random.Random, dur: float = 0.09, tau: float = 0.022, click: float = 0.35) -> list[float]:
    """나무 두드림 — 짧은 사인 + 걸러진 잡음 딸깍."""
    n = n_of(dur)
    out = sine(glide(freq * 1.15, freq, n), env(n, 0.002, tau))
    mix(out, sine([freq * 2.7] * n, env(n, 0.002, tau * 0.5)), 0.0, 0.3)
    nz = bandpass(noise(n, rng), freq * 3.0, 1.5)
    mix(out, mul(nz, env(n, 0.001, 0.006)), 0.0, click)
    return out


def puff(dur: float, rng: random.Random, cutoff: float = 900.0, tau: float = 0.08, attack: float = 0.006) -> list[float]:
    """부드러운 공기 소리(걸러진 잡음)."""
    n = n_of(dur)
    return mul(lowpass(lowpass(noise(n, rng), cutoff), cutoff), env(n, attack, tau))


def sparkle(rng: random.Random, dur: float, count: int, lo: float = 2000.0, hi: float = 4200.0, gain: float = 0.25) -> list[float]:
    """작은 반짝임 — 높은 종 조각을 시드대로 흩뿌림."""
    out = zeros(dur)
    for _ in range(count):
        t = rng.random() * dur * 0.7
        f = lo + (hi - lo) * rng.random()
        mix(out, bell(f, 0.18, tau=0.05, ratio=2.0, index=0.8), t, gain * (0.6 + 0.4 * rng.random()))
    return out


# ------------------------------------------------------------------ 소리 31개(GAME_DESIGN §9.9 표 — 키 마지막 마디 = 파일 이름)

def s_run_start(rng: random.Random) -> list[float]:
    """「실행」 — 올라가는 3음 "출발!"(C5·E5·G5 마림바)."""
    out = zeros(0.5)
    for k, nm in enumerate(["C5", "E5", "G5"]):
        mix(out, marimba(note(nm), 0.32, tau=0.12), k * 0.085, 0.8 + 0.1 * k)
    return out


def s_step(rng: random.Random) -> list[float]:
    """「한 단계」 — 시계 "째깍"(높은 나무 딸깍 두 겹)."""
    out = knock(1700.0, rng, dur=0.07, tau=0.012, click=0.5)
    mix(out, knock(2300.0, rng, dur=0.06, tau=0.008, click=0.3), 0.045, 0.55)
    return out


def s_stop(rng: random.Random) -> list[float]:
    """「멈춤」 — 부드러운 "슉"(내려가는 공기)."""
    n = n_of(0.26)
    sweep = glide(2400.0, 500.0, n)
    out = mul(bandpass(noise(n, rng), sweep, 1.4), env(n, 0.006, 0.07, release=0.03))
    mix(out, sine(glide(520.0, 330.0, n), env(n, 0.004, 0.05)), 0.0, 0.25)
    return out


def s_reset(rng: random.Random) -> list[float]:
    """「처음 자리로」 — 되감기 "휘릭"(떨리며 내려갔다 올라오는 휘파람)."""
    n1 = n_of(0.18)
    n2 = n_of(0.14)
    f = glide(950.0, 420.0, n1) + glide(420.0, 760.0, n2)
    n = len(f)
    out = sine(f, env(n, 0.004, None, release=0.05), vib_rate=22.0, vib_semi=0.5)
    nz = mul(bandpass(noise(n, rng), [x * 2.0 for x in f], 2.0), env(n, 0.01, 0.12))
    mix(out, nz, 0.0, 0.35)
    return out


def s_foot_metal(rng: random.Random) -> list[float]:
    """발소리 — 쇠판 "통"(부드러운 금속 두드림, 비조화 부분음)."""
    n = n_of(0.16)
    out = mul(lowpass(noise(n, rng), 3000.0), env(n, 0.002, 0.012))
    for f, g, t in [(520.0, 0.5, 0.05), (1340.0, 0.3, 0.035), (2410.0, 0.15, 0.02)]:
        mix(out, sine([f] * n, env(n, 0.002, t)), 0.0, g)
    return out


def s_foot_moss(rng: random.Random) -> list[float]:
    """발소리 — 이끼 "폭"(말랑한 낮은 쿵 + 바스락)."""
    n = n_of(0.17)
    out = sine(glide(170.0, 95.0, n), env(n, 0.004, 0.035), 0.0)
    mix(out, mul(lowpass(lowpass(noise(n, rng), 1300.0), 1300.0), env(n, 0.005, 0.03)), 0.0, 0.9)
    return out


def s_foot_panel(rng: random.Random) -> list[float]:
    """발소리 — 우주 패널 "똑"(속 빈 판 + 작은 전자음)."""
    n = n_of(0.14)
    out = sine(glide(340.0, 290.0, n), env(n, 0.002, 0.03))
    mix(out, sine([910.0] * n, env(n, 0.002, 0.018)), 0.0, 0.35)
    mix(out, mul(bandpass(noise(n, rng), 2500.0, 2.0), env(n, 0.001, 0.006)), 0.0, 0.3)
    mix(out, sine([1760.0] * n_of(0.05), env(n_of(0.05), 0.003, 0.012)), 0.012, 0.12)
    return out


def s_turn(rng: random.Random) -> list[float]:
    """회전 — 바람 "휙"(부풀었다 지는 공기, 위로 쓸기)."""
    n = n_of(0.26)
    sweep = glide(700.0, 2100.0, n)
    a = env(n, 0.09, 0.05, release=0.04)
    return mul(bandpass(noise(n, rng), sweep, 2.5), a)


def s_bump(rng: random.Random) -> list[float]:
    """부딪힘(경고) — 만화 "콩" + 작은 별 반짝(꾸짖지 않음)."""
    n = n_of(0.22)
    out = sine(glide(430.0, 190.0, n), env(n, 0.003, 0.06), shape="soft")
    mix(out, mul(lowpass(noise(n, rng), 1200.0), env(n, 0.001, 0.01)), 0.0, 0.4)
    mix(out, bell(note("E7"), 0.2, tau=0.05, ratio=2.0, index=0.6), 0.07, 0.16)
    mix(out, bell(note("B6"), 0.2, tau=0.05, ratio=2.0, index=0.6), 0.12, 0.12)
    return out


def s_fall(rng: random.Random) -> list[float]:
    """떨어짐 — 내려가는 슬라이드 휘슬(웃기게)."""
    n = n_of(0.78)
    f = glide(1150.0, 260.0, n)
    return sine(f, env(n, 0.006, None, release=0.16), vib_rate=6.0, vib_semi=0.25, shape="soft")


def s_cloud_puff(rng: random.Random) -> list[float]:
    """구름 "퐁"(부풀기) — 둥근 음 + 폭신한 공기."""
    n = n_of(0.3)
    out = sine(glide(260.0, 520.0, n_of(0.06)) + [520.0] * (n - n_of(0.06)), env(n, 0.005, 0.07))
    mix(out, puff(0.3, rng, cutoff=700.0, tau=0.06), 0.0, 0.9)
    return out


def s_splash(rng: random.Random) -> list[float]:
    """물 — "첨벙"(걸러진 물보라 + 물방울 몇 개)."""
    n = n_of(0.6)
    body = mul(lowpass(highpass(noise(n, rng), 300.0), [2600.0 - 1900.0 * i / n for i in range(n)]), env(n, 0.006, 0.12))
    out = list(body)
    for _ in range(6):
        t = 0.03 + rng.random() * 0.35
        f0 = 600.0 + rng.random() * 700.0
        m = n_of(0.07)
        mix(out, sine(glide(f0, f0 * 2.2, m), env(m, 0.003, 0.02)), t, 0.22)
    return out


def s_pickup_gem(rng: random.Random) -> list[float]:
    """보석 — 수정 "띵~"(맑은 종 + 5도 위 작게)."""
    out = bell(note("E6"), 0.9, tau=0.28, ratio=3.01, index=1.6)
    mix(out, bell(note("B6"), 0.7, tau=0.2, ratio=3.01, index=1.2), 0.05, 0.45)
    return out


def s_coin(rng: random.Random) -> list[float]:
    """코인 — 동전 "팅"(두 음 B5 → E6, 부드러운 네모 대신 배음 사인)."""
    out = zeros(0.42)
    m1 = n_of(0.08)
    mix(out, sine([note("B5")] * m1, env(m1, 0.002, None, release=0.01), shape="soft"), 0.0, 0.7)
    m2 = n_of(0.36)
    mix(out, sine([note("E6")] * m2, env(m2, 0.002, 0.1), shape="soft"), 0.07, 0.8)
    return out


def s_pickup_item(rng: random.Random) -> list[float]:
    """열쇠·소포·연료 — 가방 "쏙"(올라가는 짧은 음 + 퐁)."""
    n = n_of(0.22)
    out = sine(glide(320.0, 980.0, n_of(0.11)) + [980.0] * (n - n_of(0.11)), env(n, 0.003, 0.06))
    mix(out, puff(0.12, rng, cutoff=1500.0, tau=0.02), 0.0, 0.5)
    mix(out, marimba(note("C6"), 0.18, tau=0.06), 0.09, 0.35)
    return out


def s_switch(rng: random.Random) -> list[float]:
    """스위치 — "철컥"(두 번 딸깍, 두 번째가 낮게)."""
    out = knock(1250.0, rng, dur=0.07, tau=0.01, click=0.6)
    mix(out, knock(820.0, rng, dur=0.1, tau=0.018, click=0.5), 0.06, 0.9)
    return out


def s_bridge_extend(rng: random.Random) -> list[float]:
    """다리 펼침 — 나무 판자 "따다닥"(빨라지는 두드림 5번)."""
    out = zeros(0.55)
    t = 0.0
    gap = 0.1
    for k in range(5):
        f = 420.0 + 35.0 * k + 20.0 * rng.random()
        mix(out, knock(f, rng, dur=0.1, tau=0.025, click=0.4), t, 0.75)
        t += gap
        gap *= 0.85
    return out


def s_door_open(rng: random.Random) -> list[float]:
    """문 열림 — 덩굴 "스르륵"(천천히 열리는 바스락 + 올라가는 부드러운 음)."""
    n = n_of(0.7)
    nz = bandpass(noise(n, rng), glide(500.0, 1800.0, n), 1.6)
    out = mul(nz, env(n, 0.03, None, release=0.2))
    mix(out, sine(glide(note("G4"), note("D5"), n), env(n, 0.04, None, release=0.25), shape="tri"), 0.0, 0.25)
    return out


def s_door_locked(rng: random.Random) -> list[float]:
    """잠긴 문 — "똑똑"(낮은 나무 두 번)."""
    out = knock(380.0, rng, dur=0.12, tau=0.03, click=0.4)
    mix(out, knock(360.0, rng, dur=0.14, tau=0.035, click=0.4), 0.16, 0.95)
    return out


def s_device_on(rng: random.Random) -> list[float]:
    """장치 켜짐 — 전원 "위잉~♪"(올라가는 윙 + 밝은 한 음)."""
    n = n_of(0.42)
    out = sine(glide(180.0, 620.0, n), env(n, 0.01, None, release=0.08), vib_rate=14.0, vib_semi=0.2, shape="soft")
    mix(out, marimba(note("C6"), 0.32, tau=0.12), 0.36, 0.7)
    mix(out, marimba(note("G6"), 0.25, tau=0.08), 0.42, 0.35)
    return out


def s_conveyor(rng: random.Random) -> list[float]:
    """컨베이어 — 벨트 "드르르"(낮은 떨림, 걷기 한 박자 0.45 s)."""
    n = n_of(0.45)
    trem = [0.55 + 0.45 * dsin(TWO_PI * 28.0 * i / SR) for i in range(n)]
    body = mul(lowpass(lowpass(noise(n, rng), 650.0), 650.0), trem)
    out = mul(body, env(n, 0.012, None, release=0.08))
    mix(out, sine([110.0] * n, mul(trem, env(n, 0.012, None, release=0.08)), shape="soft"), 0.0, 0.3)
    return out


def s_deliver(rng: random.Random) -> list[float]:
    """전달 — 두 음 "짠!"(G5 → C6, 종 + 마림바)."""
    out = marimba(note("G5"), 0.3, tau=0.1)
    mix(out, marimba(note("C6"), 0.45, tau=0.2), 0.12, 1.0)
    mix(out, bell(note("C7"), 0.4, tau=0.12, ratio=2.0, index=0.7), 0.12, 0.2)
    return out


def s_nothing(rng: random.Random) -> list[float]:
    """빈손 상호작용 — 갸웃 "응?"(끝이 올라가는 부드러운 목소리 같은 음)."""
    n = n_of(0.36)
    f = [note("A4")] * n_of(0.16) + glide(note("A4"), note("E5"), n - n_of(0.16))
    out = sine(f, env(n, 0.012, None, release=0.08), vib_rate=5.0, vib_semi=0.15, shape="tri")
    out = lowpass(out, 1800.0)
    mix(out, sine([x * 2.0 for x in f], env(n, 0.012, None, release=0.08)), 0.0, 0.12)
    return out


def s_goal(rng: random.Random) -> list[float]:
    """목표 하나 이룸 — 짧은 팡파르(C5 E5 G5 → C6 화음)."""
    out = zeros(0.95)
    for k, nm in enumerate(["C5", "E5", "G5"]):
        mix(out, marimba(note(nm), 0.22, tau=0.08), k * 0.075, 0.7)
    for nm, g in [("C6", 0.6), ("E6", 0.35), ("G5", 0.35)]:
        mix(out, bell(note(nm), 0.7, tau=0.22, ratio=2.0, index=0.9), 0.225, g)
    return out


def s_level_up(rng: random.Random) -> list[float]:
    """레벨 업 — 오르는 아르페지오 + 반짝임(≤ 2 s)."""
    out = zeros(1.45)
    seq = ["C5", "E5", "G5", "C6", "E6"]
    for k, nm in enumerate(seq):
        mix(out, marimba(note(nm), 0.3, tau=0.1), k * 0.08, 0.6)
    for nm, g in [("C6", 0.5), ("E6", 0.35), ("G6", 0.3), ("C7", 0.18)]:
        mix(out, bell(note(nm), 1.0, tau=0.3, ratio=2.0, index=1.0), 0.42, g)
    mix(out, sparkle(rng, 1.0, 7), 0.42, 0.8)
    return out


def s_achievement(rng: random.Random) -> list[float]:
    """업적 알림 — 밝은 종 화음 + 반짝 꼬리(≤ 2 s)."""
    out = zeros(1.3)
    mix(out, bell(note("G5"), 0.9, tau=0.25, ratio=2.0, index=1.2), 0.0, 0.5)
    mix(out, bell(note("D6"), 0.9, tau=0.25, ratio=2.0, index=1.2), 0.09, 0.45)
    for nm, g in [("G6", 0.45), ("B6", 0.3), ("D7", 0.2)]:
        mix(out, bell(note(nm), 1.0, tau=0.3, ratio=3.01, index=1.4), 0.2, g)
    mix(out, sparkle(rng, 1.0, 6, lo=2500.0, hi=5000.0), 0.25, 0.7)
    return out


def s_unlock_world(rng: random.Random) -> list[float]:
    """새 섬 열림 — 신비하게 올라가는 하프 같은 글리산도 + 큰 화음(≤ 2 s)."""
    out = zeros(1.7)
    scale = ["C4", "D4", "E4", "G4", "A4", "C5", "D5", "E5", "G5", "A5", "C6"]
    for k, nm in enumerate(scale):
        mix(out, bell(note(nm), 0.5, tau=0.15, ratio=2.0, index=0.6), k * 0.045, 0.32)
    for nm, g in [("C5", 0.4), ("E5", 0.35), ("G5", 0.35), ("C6", 0.3), ("E6", 0.2)]:
        mix(out, bell(note(nm), 1.15, tau=0.35, ratio=2.0, index=0.8), 0.5, g)
    mix(out, sparkle(rng, 1.1, 8), 0.5, 0.6)
    return out


def s_equip(rng: random.Random) -> list[float]:
    """꾸미기 입기 — "샤랄라"(빠르게 내려오는 반짝 줄 + 올라가는 마무리)."""
    out = zeros(0.85)
    run = ["E7", "C7", "A6", "G6", "E6", "D6", "C6"]
    for k, nm in enumerate(run):
        mix(out, bell(note(nm), 0.3, tau=0.08, ratio=2.0, index=0.7), k * 0.04, 0.35)
    mix(out, bell(note("G6"), 0.5, tau=0.15, ratio=3.01, index=1.0), 0.32, 0.4)
    mix(out, bell(note("C7"), 0.5, tau=0.15, ratio=3.01, index=1.0), 0.38, 0.35)
    return out


def s_hint_open(rng: random.Random) -> list[float]:
    """힌트 열기 — 반짝 차임(세 음 부드럽게)."""
    out = zeros(0.65)
    for k, (nm, g) in enumerate([("A5", 0.5), ("E6", 0.45), ("A6", 0.35)]):
        mix(out, bell(note(nm), 0.45, tau=0.13, ratio=2.0, index=0.9), k * 0.07, g)
    return out


def s_wind_bell(rng: random.Random) -> list[float]:
    """바람방울 줍기 — 맑은 풍경(5음 음계에서 시드대로 고른 방울 여러 번)."""
    out = zeros(1.5)
    pent = ["C6", "D6", "E6", "G6", "A6", "C7"]
    t = 0.0
    for k in range(5):
        nm = pent[int(rng.random() * len(pent))] if k else "E6"
        mix(out, bell(note(nm), 1.0 - t, tau=0.28, ratio=2.76, index=1.3), t, 0.55 - 0.06 * k)
        t += 0.07 + rng.random() * 0.06
    return out


def s_npc_voice(rng: random.Random) -> list[float]:
    """NPC 옹알이 — 알아들을 수 없는 귀여운 음절 4개(모음 같은 음색 — 실제 말 없음). 게임이 NPC마다 0.85~1.25배 음높이로 튼다."""
    out = zeros(0.5)
    t = 0.0
    base = note("A4")
    contour = [0.0, 3.0, -2.0, 5.0]
    for k in range(4):
        dur = 0.085 + 0.03 * rng.random()
        n = n_of(dur)
        f0 = base * semis(contour[k])
        f = glide(f0, f0 * semis(1.5 if k % 2 == 0 else -1.0), n)
        syl = sine(f, env(n, 0.008, None, release=0.03), vib_rate=7.0, vib_semi=0.2, shape="tri")
        syl = bandpass(syl, 900.0 + 500.0 * rng.random(), 1.2)
        mix(syl, sine(f, env(n, 0.008, None, release=0.03)), 0.0, 0.5)
        mix(out, syl, t, 0.9)
        t += dur + 0.025
    return out


# 이름(키 마지막 마디) · 시드 · 합성 함수 · 길이 상한(s). 순서 = GAME_DESIGN §9.9 표 순서.
SOUNDS: list[tuple[str, int, object, float]] = [
    ("run_start", 1001, s_run_start, 3.0),
    ("step", 1002, s_step, 3.0),
    ("stop", 1003, s_stop, 3.0),
    ("reset", 1004, s_reset, 3.0),
    ("foot_metal", 1101, s_foot_metal, 3.0),
    ("foot_moss", 1102, s_foot_moss, 3.0),
    ("foot_panel", 1103, s_foot_panel, 3.0),
    ("turn", 1201, s_turn, 3.0),
    ("bump", 1202, s_bump, 3.0),
    ("fall", 1203, s_fall, 3.0),
    ("cloud_puff", 1204, s_cloud_puff, 3.0),
    ("splash", 1205, s_splash, 3.0),
    ("pickup_gem", 1206, s_pickup_gem, 3.0),
    ("coin", 1207, s_coin, 3.0),
    ("pickup_item", 1208, s_pickup_item, 3.0),
    ("switch", 1209, s_switch, 3.0),
    ("bridge_extend", 1210, s_bridge_extend, 3.0),
    ("door_open", 1211, s_door_open, 3.0),
    ("door_locked", 1212, s_door_locked, 3.0),
    ("device_on", 1213, s_device_on, 3.0),
    ("conveyor", 1214, s_conveyor, 3.0),
    ("deliver", 1215, s_deliver, 3.0),
    ("nothing", 1216, s_nothing, 3.0),
    ("goal", 1217, s_goal, 3.0),
    ("level_up", 1301, s_level_up, 2.0),
    ("achievement", 1302, s_achievement, 2.0),
    ("unlock_world", 1303, s_unlock_world, 2.0),
    ("equip", 1304, s_equip, 3.0),
    ("hint_open", 1305, s_hint_open, 3.0),
    ("wind_bell", 1306, s_wind_bell, 3.0),
    ("npc_voice", 1401, s_npc_voice, 3.0),
]


# ------------------------------------------------------------------ 마무리·WAV

def finish(buf: list[float]) -> list[int]:
    """끝 꼬리 자르기(피크 대비 −66 dB 아래가 이어지면) → 10 ms 사라짐 → 피크 PEAK_DBFS로 맞춤(겹친 소리도 찌그러뜨리지 않고 줄이기만) → 16비트 정수."""
    x = list(buf)
    peak = max(abs(v) for v in x)
    if peak <= 0.0:
        raise ValueError("silent sound")
    floor = peak * 0.0005   # ≈ −66 dB(피크 대비)
    end = len(x)
    while end > 1 and abs(x[end - 1]) < floor:
        end -= 1
    end = min(len(x), end + n_of(0.01))
    x = x[:end]
    fade = min(n_of(0.01), len(x))
    for i in range(fade):
        x[len(x) - fade + i] *= (fade - i) / fade
    peak = max(abs(v) for v in x)
    g = _db_to_lin(PEAK_DBFS) / peak
    out = []
    for v in x:
        q = int(round(v * g * 32767.0))
        out.append(max(-32767, min(32767, q)))
    return out


def _db_to_lin(db: float) -> float:
    # 10^(db/20) = e^(db/20·ln10) — ln10은 상수로(결정성)
    return dexp(db / 20.0 * 2.302585092994046)


def wav_bytes(samples: list[int]) -> bytes:
    bio = io.BytesIO()
    with wave.open(bio, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(struct.pack("<%dh" % len(samples), *samples))
    return bio.getvalue()


def measure(samples: list[int]) -> dict:
    peak = max(abs(s) for s in samples) / 32767.0
    th = _db_to_lin(-36.0) * 32767.0     # 기본 음량(−3.9 dB)에서 출력 −40 dBFS ≈ 파일 −36 dBFS
    lead = 0
    while lead < len(samples) and abs(samples[lead]) < th:
        lead += 1
    return {"dur_s": len(samples) / SR, "peak_dbfs": 20.0 * math.log10(peak), "lead_ms": lead * 1000.0 / SR}


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description="BoKo 자체 합성 효과음(표준 라이브러리만, 결정적)")
    ap.add_argument("--out", default=OUT_DIR, help="쓸 폴더(기본 assets/audio/sfx/boko_synth)")
    ap.add_argument("--check", action="store_true", help="쓰지 않고 저장된 파일과 바이트 비교")
    ap.add_argument("--only", default="", help="쉼표로 고른 이름만")
    try:
        args = ap.parse_args(argv)
    except SystemExit:
        return 2
    only = [s for s in args.only.split(",") if s]
    known = [s[0] for s in SOUNDS]
    for s in only:
        if s not in known:
            print("unknown sound: %s" % s, file=sys.stderr)
            return 2
    if not args.check:
        os.makedirs(args.out, exist_ok=True)
    mismatched = 0
    violations = 0
    count = 0
    for name, seed, fn, max_dur in SOUNDS:
        if only and name not in only:
            continue
        rng = random.Random(seed)
        samples = finish(fn(rng))
        data = wav_bytes(samples)
        m = measure(samples)
        path = os.path.join(args.out, name + ".wav")
        bad = []
        if m["peak_dbfs"] > PEAK_DBFS + 0.01:
            bad.append("peak")
        if m["lead_ms"] > 10.0:
            bad.append("lead")
        if m["dur_s"] > max_dur:
            bad.append("long")
        violations += len(bad)
        status = ""
        if args.check:
            try:
                with open(path, "rb") as f:
                    same = f.read() == data
            except OSError:
                same = False
            if not same:
                mismatched += 1
                status = " MISMATCH"
        else:
            with open(path, "wb") as f:
                f.write(data)
        count += 1
        print("SFX %s dur_s=%.3f peak_dbfs=%.2f lead_ms=%.1f bytes=%d sha256=%s%s%s" % (
            name, m["dur_s"], m["peak_dbfs"], m["lead_ms"], len(data), hashlib.sha256(data).hexdigest(), status,
            (" VIOLATION=" + ",".join(bad)) if bad else ""))
    ok = mismatched == 0 and violations == 0
    print("SYNTH_SFX RESULT: %s count=%d mismatched=%d violations=%d" % ("PASS" if ok else "FAIL", count, mismatched, violations))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
