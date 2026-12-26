import sys, numpy as np, soundfile as sf, pyloudnorm, glob, os
from engine import *
from scipy.signal import stft, find_peaks
def cents(inst, m):
    y = inst(m, 1.2, 0.6); y = y[int(.08*SR):int(1.1*SR)]
    n = 1 << 19; S = np.abs(np.fft.rfft(y*np.hanning(len(y)), n)); f = np.fft.rfftfreq(n, 1/SR); t = hz(m)
    w = (f > t*0.94) & (f < t*1.06); return 1200*np.log2(f[w][S[w].argmax()]/t)
if sys.argv[1] == "tune":
    for i in (felt_piano, rhodes, ukulele, harp, marimba, kalimba, celesta, music_box, glock, flute, bass):
        print(i.__name__, ["%+.0f" % cents(i, m) for m in (48, 55, 62, 67, 72, 79, 84)])
    sys.exit()
M = pyloudnorm.Meter(SR)
for p in sys.argv[1:]:
    x, sr = sf.read(p)
    if sr != SR:
        import scipy.signal as ss; x = ss.resample_poly(x, SR, sr)
    if x.ndim == 1: x = np.stack([x, x], 1)
    mono = x.mean(1)
    f, t, Z = stft(mono, SR, nperseg=2048, noverlap=1536); A = np.abs(Z)
    P = A**2; cen = (P*f[:, None]).sum(0)/(P.sum(0)+1e-12)
    hi = P[(f > 4000)].sum()/P.sum(); lo = P[(f < 200)].sum()/P.sum()
    L = np.log1p(200*A); flux = np.maximum(0, np.diff(L, axis=1)).sum(0); flux = flux/ (np.median(flux)+1e-9)
    pk, _ = find_peaks(flux, height=1.6, distance=int(0.07*SR/512))
    st = [M.integrated_loudness(x[i:i+3*SR]) for i in range(0, len(x)-3*SR, SR)]
    seam = np.abs(x[0]-x[-1]).max(); typ = np.percentile(np.abs(np.diff(x, axis=0)).max(1), 99)
    w = np.sqrt((mono[:2048]**2).mean())/ (np.sqrt((mono[-2048:]**2).mean())+1e-9)
    print("%-26s %5.1fs LUFS %6.1f range %4.1f peak %5.1f | bright %5.0f Hz >4k %4.1f%% <200 %4.1f%% | new notes/s %.1f | width %.2f | seam %.4f (typ %.4f) level %.2f" % (
        os.path.basename(p), len(x)/SR, M.integrated_loudness(x), np.percentile(st,95)-np.percentile(st,10), 20*np.log10(np.abs(x).max()), np.median(cen), hi*100, lo*100,
        len(pk)/(len(x)/SR), np.std(x[:,0]-x[:,1])/np.std(x[:,0]+x[:,1]), seam, typ, w))
