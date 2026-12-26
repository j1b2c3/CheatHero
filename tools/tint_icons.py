# Added: C-541 — 이름과 색이 어긋난 스킬 그림의 따뜻한 색만 얼음빛·풀빛으로 옮김 (모양은 그대로). 원본에 한 번만 실행
# 사용: python tools/tint_icons.py [저장할 폴더]
import sys
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else "assets/art"
# 그림: (어두운 곳 색상, 밝은 곳 색상, 채도 배율) — 색상은 0~255
JOBS = {"s18": (82, 58, 0.85), "s21": (150, 132, 0.8), "s23": (152, 132, 0.8)}
for name, (dark, light, sat) in JOBS.items():
    im = Image.open(f"assets/art/{name}.png").convert("RGBA")
    a = np.array(im)
    h, s, v = [c.astype(float) for c in np.moveaxis(np.array(im.convert("RGB").convert("HSV")), 2, 0)]
    warm = ((h < 45) | (h > 205)) & (s > 25)   # 빨강~노랑과 분홍
    h[warm] = (dark + (light - dark) * v / 255.0)[warm]
    s[warm] *= sat
    rgb = np.array(Image.fromarray(np.stack([h, s, v], 2).astype("uint8"), "HSV").convert("RGB"))
    a[..., :3] = np.where(warm[..., None], rgb, a[..., :3])
    Image.fromarray(a).save(f"{OUT}/{name}.png")
