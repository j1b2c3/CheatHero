# Added: C-213 — 리그 메달 8색 (브론즈~전설). tab_리그.png 의 금색 부분만 등급 색으로 바꿈, 빨간 리본과 외곽선은 그대로
# 사용: python -X utf8 tools/gen_league.py
import numpy as np
from PIL import Image

TIERS = [((74, 38, 22), (232, 160, 112)), ((66, 74, 98), (240, 246, 255)), ((110, 60, 8), (255, 226, 110)), ((16, 84, 88), (190, 255, 236)),
         ((24, 62, 150), (176, 232, 255)), ((74, 28, 140), (236, 190, 255)), ((130, 20, 40), (255, 176, 120)), ((150, 84, 10), (255, 255, 236))]   # (어두운 색, 밝은 색)

if __name__ == "__main__":
    a = np.asarray(Image.open("assets/art/tab_리그.png").convert("RGBA")).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    hue = np.degrees(np.arctan2(1.732 * (g - b), 2 * r - g - b))
    gold = np.clip((hue - 12) / 8, 0, 1) * np.clip((95 - hue) / 15, 0, 1)   # 노랑·갈색은 1, 빨간 리본(0도 근처)과 남색 외곽선은 0
    lum = (0.3 * r + 0.59 * g + 0.11 * b) / 255
    lo, hi = np.percentile(lum[(gold > 0.5) & (a[..., 3] > 200)], [3, 97])
    t = np.clip((lum - lo) / (hi - lo), 0, 1)[..., None]
    assert (gold > 0.5).mean() > 0.15   # 바꿀 곳이 있는지
    for i, (d, l) in enumerate(TIERS):
        c = np.array(d) * (1 - t) + np.array(l) * t
        o = a.copy()
        o[..., :3] = a[..., :3] * (1 - gold[..., None]) + c * gold[..., None]
        Image.fromarray(o.clip(0, 255).astype(np.uint8), "RGBA").save(f"assets/art/league_{i}.png", optimize=True)
    print("ok", len(TIERS))
