# 동료 일러스트에서 얼굴 자리를 찾아 data/heads.json 에 씀 (카드에 상반신을 맞춰 자를 때 씀)
# 초상화(face_comp_*.png)가 일러스트의 어디를 몇 배로 자른 것인지 맞춰 봄. 일러스트를 바꾸면 다시 실행: python tools/find_heads.py
import glob, json, os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ART = os.path.join(ROOT, "assets", "art")
PAD = 80


def gray(m):   # 투명한 곳은 회색으로
    bg = Image.new("RGBA", m.size, (128, 128, 128, 255))
    bg.alpha_composite(m)
    return bg.convert("L")


out, low = {}, []
for f in sorted(glob.glob(os.path.join(ART, "comp_c*.png"))):
    name = os.path.basename(f)[5:-4]
    src = Image.open(f).convert("RGBA")
    big = Image.new("RGBA", (src.width + PAD * 2, src.height + PAD * 2))
    big.paste(src, (PAD, PAD))
    img = np.asarray(gray(big).resize((big.width // 2, big.height // 2), Image.BOX), np.float32) - 128.0
    face = gray(Image.open(os.path.join(ART, "face_comp_%s.png" % name)).convert("RGBA"))
    H, W = img.shape
    F, F2 = np.fft.rfft2(img), np.fft.rfft2(img * img)
    best = (1e9, 0, 0, 0)
    for s in range(30, 101):   # 반으로 줄인 그림에서의 한 변
        t = np.asarray(face.resize((s, s), Image.BOX), np.float32) - 128.0
        c = np.fft.irfft2(F * np.conj(np.fft.rfft2(t, (H, W))), (H, W))
        e = np.fft.irfft2(F2 * np.conj(np.fft.rfft2(np.ones_like(t), (H, W))), (H, W))
        d = ((e - 2 * c + (t * t).sum()) / (t * t).sum())[:H - s, :W - s]
        y, x = np.unravel_index(d.argmin(), d.shape)
        best = min(best, (float(d[y, x]), int(x) * 2 - PAD, int(y) * 2 - PAD, s * 2))
    out[name] = list(best[1:])   # x, y, 한 변
    if best[0] > 0.8:   # 초상화는 외곽선과 흰 자리를 따로 손봐서 0.2~0.6 은 맞은 것
        low.append((name, round(best[0], 2)))
json.dump(out, open(os.path.join(ROOT, "data", "heads.json"), "w"), separators=(",", ":"))
print(len(out), "개, 잘 안 맞은 것:", low)
