"""새 효과음 방향 들어 보기 — 음악과 같은 악기 · 같은 가락."""
import numpy as np, soundfile as sf, sys
from engine import *
rng = np.random.default_rng(3)
def mix(parts, sec, wet=0.22, rs=0.9, seed=9):
    y = np.zeros((2, int(sec*SR)))
    for at, s, pan, g in parts:
        i = int(at*SR); n = min(len(s), y.shape[1]-i)
        y[0, i:i+n] += s[:n]*np.cos(pan*np.pi/2)*g*1.2; y[1, i:i+n] += s[:n]*np.sin(pan*np.pi/2)*g*1.2
    ir = room(rs, 9000, seed, 0.008)
    w = np.stack([fftconvolve(y[c], ir[c])[:y.shape[1]] for c in (0, 1)])
    out = y + wet*w; out = np.stack([fade(out[c], 0.001, 0.08) for c in (0, 1)])
    return out/np.abs(out).max()*10**(-8/20)
def pop(f0, f1, sec=0.09, g=1.0):
    t = t_(sec); ph = TAU*np.cumsum(f1+(f0-f1)*np.exp(-t/0.016))/SR
    return fade(np.sin(ph)*np.exp(-t/(sec*0.28)), 0.002, 0.03)*g
def wood(f=620, g=1.0):
    t = t_(0.12); return fade((np.sin(TAU*f*t)*np.exp(-t/0.018)+0.35*np.sin(TAU*f*2.7*t)*np.exp(-t/0.007)+0.25*lp(noise(len(t),5)*np.exp(-t/0.004),2500)), 0.001, 0.03)*g
def air(sec, a, b, seed=1):
    t = t_(sec); return fade(bp(noise(len(t), seed), a, b)*np.sin(np.pi*np.clip(t/sec,0,1))**2, 0.01, 0.05)*0.12
G,C,D,E_,A,Hi = (midi(x) for x in ("G5","C6","D6","E6","A5","G6"))
S = [
 ("단추 누르기", mix([(0, pop(520, 340), .5, .8), (0, wood(760, .35), .5, .6)], .35, .10)),
 ("뒤로", mix([(0, pop(420, 250), .5, .8), (0, wood(560, .35), .5, .6)], .35, .10)),
 ("블록 끼우기", mix([(0, wood(540, .8), .5, .9), (.045, wood(810, .7), .5, .8), (.05, kalimba(C, .4, .3), .5, .5)], .7, .16)),
 ("실행", mix([(0, air(.28, 900, 4200), .5, 1.2), (.05, marimba(G-12, .3, .5), .45, .9), (.17, marimba(C-12, .4, .6), .55, 1)], 1.0, .2)),
 ("점프", mix([(0, pop(260, 620, .20), .5, .9), (.02, air(.16, 1200, 5000, 4), .5, .8)], .5, .14)),
 ("동전", mix([(0, kalimba(E_, .3, .6), .45, .9), (.09, kalimba(A+12, .6, .55), .55, .9)], 1.2, .25)),
 ("보석", mix([(.0, celesta(G, .4, .5), .4, .8), (.08, celesta(C, .4, .5), .5, .8), (.16, celesta(E_, .4, .55), .55, .8), (.25, glock(Hi, .9, .5), .6, .8)], 1.8, .35, 1.4)),
 ("힌트", mix([(0, celesta(D, .4, .4), .45, .8), (.16, celesta(A, .8, .45), .55, .8)], 1.4, .35, 1.4)),
 ("아깝다(실패)", mix([(0, marimba(E_-12, .4, .4), .5, .9), (.20, marimba(D-12, .4, .36), .5, .85), (.42, marimba(A-12, .8, .34), .5, .85)], 1.6, .25)),
 ("해냈어!(성공)", mix([(0, marimba(G-12, .3, .55), .4, .8), (.0, kalimba(G, .3, .5), .5, .7), (.15, kalimba(C, .3, .55), .5, .8), (.30, kalimba(D, .3, .58), .55, .85), (.45, kalimba(E_, 1., .65), .55, .95),
     (.45, felt_piano(C-24, 1.4, .5), .45, .8), (.45, felt_piano(G-12, 1.4, .42), .5, .7), (.45, felt_piano(E_-12, 1.4, .42), .5, .7), (.62, glock(Hi, 1., .4), .65, .6)], 2.6, .35, 1.6)),
 ("새 섬이 열림", mix([(0, harp(C-12, .4, .5), .3, .8), (.10, harp(E_-12, .4, .5), .4, .8), (.20, harp(G, .4, .5), .5, .8), (.30, harp(C, .4, .55), .55, .8), (.40, harp(E_, .4, .55), .6, .8),
     (.62, kalimba(G, .3, .5), .45, .8), (.77, kalimba(C, .3, .55), .5, .85), (.92, kalimba(D, .3, .58), .55, .9), (1.07, kalimba(E_, 1.2, .65), .55, 1), (1.07, felt_piano(C-24, 1.8, .55), .45, .9), (1.07, felt_piano(G-12, 1.8, .45), .5, .8), (1.07, glock(E_+12, 1.2, .4), .65, .6)], 3.6, .42, 2.0)),
 ("바람방울", mix([(0, glock(A, 1.2, .5), .4, .8), (.12, glock(E_, 1.2, .42), .6, .7), (.31, glock(D, 1.4, .36), .5, .6)], 2.4, .5, 2.2)),
]
gap = np.zeros((2, int(.75*SR))); out = [np.zeros((2, SR//3))]; at = 1/3
for n, y in S:
    print("%5.1f s  %s" % (at, n)); out += [y, gap]; at += y.shape[1]/SR+.75
sf.write("sfx_demo.wav", np.concatenate(out, 1).T, SR, subtype="PCM_24")
