"""곡 WAV → OGG Vorbis(assets/audio/music/). 가져오기 설정(.import — loop=true)은 그대로 둔다. 쓰임: to_ogg.py <wav 폴더> <저장소>/assets/audio/music"""
import os
import sys

import soundfile as sf

for name in ("title", "island", "factory", "forest", "space", "ending"):
    y, sr = sf.read(os.path.join(sys.argv[1], name + ".wav"))
    path = os.path.join(sys.argv[2], name + ".ogg")
    with sf.SoundFile(path, "w", samplerate=sr, channels=2, format="OGG", subtype="VORBIS", compression_level=0.45) as f:
        for i in range(0, len(y), 65536):                      # 한 번에 쓰면 libsndfile이 큰 곡에서 멈춘다
            f.write(y[i:i + 65536])
    back, _ = sf.read(path)
    print("%-8s %7.1f KB  %.2f s  samples %d → %d" % (name, os.path.getsize(path) / 1000, len(y) / sr, len(y), len(back)))
