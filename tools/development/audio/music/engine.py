"""BoKo 음악 엔진: 악기(모형 합성) · 방 울림 · 이음매 없는 반복 · 마무리. numpy · scipy만."""
import numpy as np
from scipy.signal import lfilter, butter, sosfilt, fftconvolve

SR = 44100
TAU = 2 * np.pi


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(s):
    n = NAMES[s[0]]
    i = 1
    while s[i] in "#b":
        n += 1 if s[i] == "#" else -1
        i += 1
    return n + 12 * (int(s[i:]) + 1)


def lp(x, f, order=2):
    return sosfilt(butter(order, min(f, SR * 0.45), "low", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return sosfilt(butter(order, f, "high", fs=SR, output="sos"), x)


def bp(x, a, b, order=2):
    return sosfilt(butter(order, [a, b], "band", fs=SR, output="sos"), x)


def fade(x, a=0.002, r=0.03):
    n = len(x)
    na, nr = max(1, int(a * SR)), max(1, min(n, int(r * SR)))
    x = x.copy()
    x[:na] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(na) / na)
    x[-nr:] *= 0.5 + 0.5 * np.cos(np.pi * np.arange(nr) / nr)
    return x


def t_(sec):
    return np.arange(int(sec * SR)) / SR


def noise(n, seed):
    return np.random.default_rng(seed).standard_normal(n)


# ------------------------------------------------------------------ 악기: (midi, 길이 s, 세기 0~1) → 모노
def felt_piano(m, dur, v):
    f = hz(m)
    ring = np.interp(m, [36, 60, 84, 96], [7.0, 4.6, 2.4, 1.5])
    n_t = min(dur + 0.9, ring)
    t = t_(n_t)
    out = np.zeros(len(t))
    b = 0.00035 * 2 ** ((m - 60) / 14)
    bright = 0.55 + 0.9 * v
    for k in range(1, 15):
        fk = f * k * np.sqrt(1 + b * k * k)
        if fk > 7000:
            break
        a = np.exp(-(k - 1) * (0.52 / bright)) * (1.0 if k > 1 else 0.95)
        a *= np.exp(-(fk / 5200.0) ** 2)
        tau = ring * 0.42 / (1 + 0.32 * (k - 1))
        env = 0.72 * np.exp(-t / (tau * 0.33)) + 0.28 * np.exp(-t / tau)
        for det in (-0.00028, 0.00031):                       # 두 줄이 아주 조금 어긋난 떨림
            out += 0.5 * a * env * np.sin(TAU * fk * (1 + det) * t + 0.3 * k)
    thump = lp(noise(len(t), m) * np.exp(-t / 0.018), 420) * 0.35
    out = out + thump * (0.4 + v)
    a = 0.006 + 0.006 * (1 - v)
    rel = np.where(t > dur, np.exp(-(t - dur) / 0.28), 1.0)
    return fade(out * rel, a, 0.08) * (0.35 + 0.65 * v) * 0.5


def rhodes(m, dur, v):
    f = hz(m)
    t = t_(min(dur + 0.7, 5.0))
    dec = np.interp(m, [40, 60, 84], [3.2, 2.4, 1.3])
    idx = (0.5 + 1.1 * v) * np.exp(-t / 0.55) + 0.12
    body = np.sin(TAU * f * t + idx * np.sin(TAU * f * t))
    tine = 0.13 * v * np.exp(-t / 0.09) * np.sin(TAU * f * 7.0 * t)
    sub = 0.18 * np.sin(TAU * f * 2 * t) * np.exp(-t / (dec * 0.5))
    env = np.exp(-t / dec) * np.where(t > dur, np.exp(-(t - dur) / 0.22), 1.0)
    return fade(lp((body + tine + sub) * env, 4800), 0.005, 0.06) * (0.35 + 0.65 * v) * 0.42


def _pluck(m, sec, v, bright, damp, pick, seed):
    f = hz(m)
    n = int(sec * SR)
    period = SR / f
    N = int(period - 0.5)
    frac = period - 0.5 - N
    ex = noise(N, seed * 131 + m)
    ex = lp(ex - ex.mean(), bright)
    x = np.zeros(n)
    x[:N] = ex / (np.abs(ex).max() + 1e-9)
    d = max(1, int(pick * N))
    x[d:] = x[d:] - 0.92 * x[:-d]                              # 뜯는 자리
    g = np.exp(-1.0 / (f * damp))
    a = np.zeros(N + 3)
    a[0] = 1.0
    s = 0.5
    a[N] -= g * (1 - s) * (1 - frac)
    a[N + 1] -= g * ((1 - s) * frac + s * (1 - frac))
    a[N + 2] -= g * s * frac
    return lfilter([1.0], a, x)


def ukulele(m, dur, v):
    y = _pluck(m, min(dur + 0.5, 2.2), v, 2600 + 2400 * v, 0.55, 0.28, 3)
    y = y + 0.7 * bp(y, 330, 520) + 0.35 * bp(y, 850, 1300)     # 작은 몸통 울림
    t = np.arange(len(y)) / SR
    return fade(lp(y, 7500) * np.where(t > dur, np.exp(-(t - dur) / 0.12), 1.0), 0.0025, 0.06) * (0.3 + 0.7 * v) * 0.33


def harp(m, dur, v):
    y = _pluck(m, 3.6, v, 1700 + 2000 * v, 1.25, 0.36, 7)
    y = y + 0.4 * bp(y, 180, 420)
    return fade(lp(y, 6500), 0.004, 0.5) * (0.3 + 0.7 * v) * 0.30


def _modal(m, v, parts, sec, mallet=0.0, mf=1200.0, seed=1):
    f = hz(m)
    t = t_(sec)
    y = np.zeros(len(t))
    for ratio, amp, tau in parts:
        if f * ratio < 9000:
            y += amp * np.exp(-t / tau) * np.sin(TAU * f * ratio * t)
    if mallet:
        y += mallet * lp(noise(len(t), m + seed) * np.exp(-t / 0.006), mf)
    return y


def marimba(m, dur, v):
    k = 2 ** ((60 - m) / 24)
    y = _modal(m, v, [(1, 1.0, 0.62 * k), (3.93, 0.20 + 0.16 * v, 0.16 * k), (9.2, 0.05 * v, 0.05)], 2.0, 0.30, 900)
    return fade(y, 0.0035, 0.2) * (0.3 + 0.7 * v) * 0.52


def kalimba(m, dur, v):
    k = 2 ** ((72 - m) / 30)
    y = _modal(m, v, [(1, 1.0, 0.95 * k), (2.0, 0.10, 0.5 * k), (5.6, 0.16 * v + 0.05, 0.16), (6.3, 0.09 * v, 0.09)], 2.8, 0.22, 1500, 5)
    return fade(y, 0.003, 0.3) * (0.3 + 0.7 * v) * 0.48


def celesta(m, dur, v):
    y = _modal(m, v, [(1, 1.0, 0.9), (2.0, 0.28, 0.55), (4.0, 0.18 * v + 0.05, 0.28), (6.8, 0.06, 0.12)], 2.6, 0.08, 2500, 9)
    return fade(y, 0.004, 0.3) * (0.3 + 0.7 * v) * 0.38


def music_box(m, dur, v):
    y = _modal(m, v, [(1, 1.0, 1.1), (3.0, 0.10, 0.35), (5.4, 0.18 * v + 0.04, 0.2), (8.9, 0.05 * v, 0.08)], 3.0, 0.06, 3000, 11)
    return fade(y, 0.003, 0.35) * (0.3 + 0.7 * v) * 0.36


def glock(m, dur, v):
    y = _modal(m, v, [(1, 1.0, 1.5), (2.76, 0.20, 0.6), (5.4, 0.09 * v, 0.28)], 3.6, 0.04, 3000, 13)
    return fade(y, 0.005, 0.5) * (0.3 + 0.7 * v) * 0.30


def flute(m, dur, v):
    f = hz(m)
    n = dur + 0.22
    t = t_(n)
    vib = 0.0035 * np.clip((t - 0.35) / 0.6, 0, 1) * np.sin(TAU * 4.7 * t + m)
    ph = TAU * np.cumsum(f * (1 + vib - 0.012 * np.exp(-t / 0.035))) / SR
    y = np.sin(ph) + (0.16 + 0.12 * v) * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    breath = bp(noise(len(t), m * 7 + 1), min(f * 1.6, 5000), min(f * 4.2, 9000)) * (0.035 + 0.05 * np.exp(-t / 0.07))
    env = (1 - np.exp(-t / 0.07)) * np.where(t > dur, np.exp(-(t - dur) / 0.07), 1.0) * (1 - 0.18 * np.clip(t / max(dur, .1), 0, 1))
    return fade(lp((y + breath) * env, 5000), 0.01, 0.06) * (0.35 + 0.65 * v) * 0.30


def bass(m, dur, v):
    f = hz(m)
    t = t_(dur + 0.25)
    y = np.sin(TAU * f * t) + 0.35 * np.exp(-t / 0.5) * np.sin(TAU * 2 * f * t) + 0.12 * np.exp(-t / 0.2) * np.sin(TAU * 3 * f * t)
    env = (0.35 + 0.65 * np.exp(-t / 0.9)) * np.where(t > dur, np.exp(-(t - dur) / 0.08), 1.0)
    return fade(y * env, 0.012, 0.05) * (0.4 + 0.6 * v) * 0.42


def pad(ms, dur, v, bright=1400.0, seed=0, air=0.0):
    """화음 하나(스테레오) — 천천히 열리고 닫힌다."""
    rel = 1.8
    t = t_(dur + rel)
    L = np.zeros(len(t))
    R = np.zeros(len(t))
    rng = np.random.default_rng(seed + int(sum(ms)))
    for m in ms:
        f = hz(m)
        for side in range(4):
            det = 1 + (side - 1.5) * 0.0021 + rng.uniform(-0.0004, 0.0004)
            drift = 0.0009 * np.sin(TAU * rng.uniform(0.08, 0.2) * t + rng.uniform(0, 6))
            ph = TAU * np.cumsum(f * det * (1 + drift)) / SR + rng.uniform(0, 6)
            y = np.zeros(len(t))
            for k in range(1, 9):
                if f * k > 6000:
                    break
                y += np.sin(k * ph) / k * np.exp(-((f * k) / bright) ** 1.2)
            pan = [0.15, 0.85, 0.35, 0.65][side]
            L += y * np.sqrt(1 - pan)
            R += y * np.sqrt(pan)
    if air:
        L += air * bp(noise(len(t), seed + 3), 1800, 5200)
        R += air * bp(noise(len(t), seed + 4), 1800, 5200)
    a = min(1.6, dur * 0.45)
    env = np.clip(t / a, 0, 1) ** 1.3 * np.where(t > dur, np.exp(-(t - dur) / 0.6), 1.0)
    g = v * 0.10 / np.sqrt(len(ms))
    return np.stack([fade(L * env, 0.01, 0.2), fade(R * env, 0.01, 0.2)]) * g


# ------------------------------------------------------------------ 가벼운 타악
def shaker(v, seed=0):
    t = t_(0.16)
    y = bp(noise(len(t), 900 + seed % 7), 4200, 9000)
    return fade(y * (t / 0.03) * np.exp(1 - t / 0.03), 0.004, 0.04) * v * 0.10


def brush(v, seed=0):
    t = t_(0.34)
    y = bp(noise(len(t), 700 + seed % 5), 900, 4600)
    return fade(y * (0.35 + np.exp(-t / 0.05)) * np.exp(-t / 0.13), 0.008, 0.1) * v * 0.12


def soft_kick(v, seed=0):
    t = t_(0.42)
    ph = TAU * np.cumsum(46 + 48 * np.exp(-t / 0.035)) / SR
    return fade(np.sin(ph) * np.exp(-t / 0.14), 0.004, 0.08) * v * 0.55


def tick(v, seed=0):
    f = 1180 if seed % 2 == 0 else 880
    t = t_(0.12)
    y = np.sin(TAU * f * t) * np.exp(-t / 0.014) + 0.4 * np.sin(TAU * f * 2.6 * t) * np.exp(-t / 0.006)
    return fade(lp(y, 3500), 0.0015, 0.03) * v * 0.16


def snap(v, seed=0):
    t = t_(0.2)
    y = bp(noise(len(t), 555 + seed % 4), 1300, 3400) * (np.exp(-t / 0.012) + 0.25 * np.exp(-t / 0.05))
    return fade(y, 0.002, 0.05) * v * 0.16


# ------------------------------------------------------------------ 방 울림
def room(sec, dark, seed, pre=0.018):
    n = int(sec * SR * 1.25)
    t = np.arange(n) / SR
    out = []
    for ch in range(2):
        x = noise(n, seed + ch)
        low = lp(x, 900) * np.exp(-6.9 * t / sec) * 1.5
        mid = bp(x, 900, 3200) * np.exp(-6.9 * t / (sec * 0.72))
        hi = bp(x, 3200, dark) * np.exp(-6.9 * t / (sec * 0.42)) * 0.7
        ir = low + mid + hi
        ir *= np.clip(t / 0.03, 0, 1)
        ir = hp(ir, 180)
        out.append(np.concatenate([np.zeros(int(pre * SR)), ir]) / np.sqrt((ir ** 2).sum()))
    return np.stack(out)


class Song:
    """마디로 쓰는 곡. 끝난 뒤의 꼬리를 처음에 더해 이음매 없이 돈다."""

    def __init__(self, bpm, bars, beats=4, seed=1, swing=0.0, human=0.007):
        self.spb = 60.0 / bpm
        self.beats = beats
        self.n = int(round(bars * beats * self.spb * SR))
        self.dry = np.zeros((2, self.n))
        self.wet = np.zeros((2, self.n))
        self.rng = np.random.default_rng(seed)
        self.swing = swing
        self.human = human
        self.cache = {}
        self.events = []

    def time(self, bar, beat):
        whole = np.floor(beat * 2) / 2
        if self.swing and abs((beat * 2) % 2 - 1) < 1e-6:       # 뒤 8분음표만 조금 늦게
            beat = whole + self.swing
        return (bar * self.beats + beat) * self.spb

    def put(self, y, at, pan=0.5, gain=1.0, send=0.25):
        s = int(round(at * SR)) % self.n
        if y.ndim == 1:
            y = np.stack([y * np.cos(pan * np.pi / 2), y * np.sin(pan * np.pi / 2)]) * 1.2
        y = y * gain
        k = 0
        while k < y.shape[1]:                                   # 끝을 넘으면 처음으로 돌려 더한다
            m = min(self.n - s, y.shape[1] - k)
            self.dry[:, s:s + m] += y[:, k:k + m]
            self.wet[:, s:s + m] += y[:, k:k + m] * send
            k += m
            s = 0

    def note(self, inst, m, bar, beat, dur, v=0.6, pan=0.5, gain=1.0, send=0.25):
        self.events.append((inst.__name__, m, bar * self.beats + beat, dur))
        v = float(np.clip(v + self.rng.uniform(-0.05, 0.05), 0.05, 1))
        q = round(v * 12) / 12
        key = (inst.__name__, m, round(dur * self.spb, 3), q)
        if key not in self.cache:
            self.cache[key] = inst(m, dur * self.spb, q)
        self.put(self.cache[key], self.time(bar, beat) + self.rng.uniform(0, self.human * 2), pan, gain * (v / q), send)

    def line(self, inst, text, bar, v=0.6, pan=0.5, gain=1.0, send=0.25, octave=0, legato=0.96):
        """'G4:1 A4:.5 r:2 | …' — 음:박. 마디 막대는 읽기 쉽게만. 음 뒤 ' = 조금 여리게, ! = 조금 세게."""
        at = 0.0
        for tok in text.replace("|", " ").split():
            p, d = tok.split(":")
            d = float(d)
            if p != "r":
                dv = -0.12 if p.endswith("'") else (0.1 if p.endswith("!") else 0.0)
                m = midi(p.rstrip("'!")) + 12 * octave
                self.note(inst, m, bar, at, d * legato, v + dv, pan, gain, send)
            at += d
        return at

    def hit(self, fn, bar, beat, v=0.6, pan=0.5, gain=1.0, send=0.12, seed=0):
        v = v * self.rng.uniform(0.82, 1.08)
        self.put(fn(v, seed), self.time(bar, beat) + self.rng.uniform(0, self.human * 1.5), pan, gain, send)

    def chord_pad(self, ms, bar, beat, dur, v=0.6, bright=1400.0, gain=1.0, send=0.5, air=0.0):
        for m in ms:
            if v > 0:
                self.events.append(("pad", m, bar * self.beats + beat, dur))
        key = ("pad", tuple(ms), dur, bright, air)
        if key not in self.cache:
            self.cache[key] = pad(ms, dur * self.spb, 1.0, bright, 17, air)
        self.put(self.cache[key], self.time(bar, beat), 0.5, gain * v, send)

    def bed(self, y, gain):
        """바탕 소리(파도 · 바람) — 길이가 곡과 같고 스스로 이어진 것."""
        self.dry += y * gain

    def finish(self, sec=2.4, dark=6500, wet=0.55, lufs=-19.0, seed=5, tilt=0.0, meter=None):
        ir = room(sec, dark, seed)
        out = self.dry.copy()
        for ch in range(2):
            y = fftconvolve(np.concatenate([self.wet[ch], np.zeros(self.n if self.n > ir.shape[1] else ir.shape[1])]), ir[ch])
            acc = np.zeros(self.n)
            for k in range(0, len(y), self.n):                  # 울림의 꼬리도 처음으로 돌린다
                part = y[k:k + self.n]
                acc[:len(part)] += part
            out[ch] += wet * acc
        loop3 = np.concatenate([out, out, out], axis=1)          # 거르개도 반복에 맞게: 가운데 바퀴만 쓴다
        loop3 = hp(loop3, 32)
        loop3 = loop3 - tilt * hp(loop3, 3500, 1)                # 높은 쪽을 살짝 누그러뜨림
        loop3 = loop3 + 0.45 * hp(loop3, 2600, 1)                 # 맑은 기운 조금(+3 dB쯤)
        out = loop3[:, self.n:2 * self.n]
        for _ in range(3):
            g = 10 ** ((lufs - meter(out.T)) / 20)
            out = out * g
            peak = np.abs(out).max()
            lim = 10 ** (-3.2 / 20)
            if peak > lim:                                       # 드문 봉우리만 부드럽게
                knee = lim * 0.7
                a = np.abs(out)
                over = a > knee
                out[over] = np.sign(out[over]) * (knee + (lim - knee) * np.tanh((a[over] - knee) / (lim - knee)))
        return out


def loop_noise(n, seed, lo, hi, mod_hz=(), depth=0.6):
    """길이 n으로 딱 이어지는 거른 잡음(주파수 자리에서 만들어 돌아온다) — 파도 · 바람."""
    out = []
    for ch in range(2):
        rng = np.random.default_rng(seed + ch)
        k = np.fft.rfftfreq(n, 1 / SR)
        mag = np.where((k > lo) & (k < hi), 1.0 / np.maximum(k, 1) ** 0.5, 0)
        s = mag * np.exp(1j * rng.uniform(0, TAU, len(k)))
        y = np.fft.irfft(s, n)
        y /= y.std()
        env = np.ones(n)
        for i, cyc in enumerate(mod_hz):                         # 곡 하나에 정수 번 도는 물결
            env *= 1 - depth * (0.5 + 0.5 * np.cos(TAU * cyc * np.arange(n) / n + i * 1.7 + ch * 0.4))
        out.append(y * env)
    return np.stack(out)
