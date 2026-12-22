# Added: 픽셀아트 UI 틀 생성기 — python tools/gen_ui.py → assets/ui/*.png (12x12 도트를 2배 확대한 24x24, 9-슬라이스 여백 8px)
# 테두리: 검은 외곽선 + 위·왼쪽 밝은 빛 + 아래·오른쪽 그림자 (고전 RPG 창 느낌). 그림이 생기면 PNG 만 교체
import os
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "ui")
os.makedirs(OUT, exist_ok=True)
K = (12, 10, 24, 255)


def frame(name, fill, light, dark, outline=K, size=12):
    im = Image.new("RGBA", (size, size), fill)
    px = im.load()
    for i in range(size):
        for j in range(size):
            edge = i == 0 or j == 0 or i == size - 1 or j == size - 1
            if edge:
                px[i, j] = outline
            elif i == 1 or j == 1:
                px[i, j] = light
            elif i == size - 2 or j == size - 2:
                px[i, j] = dark
    for c in [(0, 0), (0, size - 1), (size - 1, 0), (size - 1, size - 1)]:   # 모서리 한 칸 깎기 (둥근 도트 느낌)
        px[c] = (0, 0, 0, 0)
    im.resize((size * 2, size * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"))


# Removed: frame("panel", (30, 35, 64, 255), (74, 84, 143, 255), (18, 20, 40, 255))
# Removed: frame("panel_light", (42, 49, 96, 255), (96, 108, 180, 255), (24, 28, 56, 255))
# Removed: frame("btn", (52, 62, 120, 255), (110, 124, 200, 255), (28, 32, 70, 255))
# Removed: frame("btn_hover", (66, 78, 150, 255), (255, 214, 90, 255), (34, 40, 86, 255))
# Removed: frame("btn_pressed", (138, 106, 20, 255), (90, 70, 10, 255), (255, 214, 90, 255))   # 눌림: 빛·그림자 반전
# Removed: frame("btn_disabled", (26, 30, 56, 255), (44, 50, 90, 255), (20, 22, 42, 255), outline=(30, 30, 44, 255))
# Removed: frame("chip", (14, 17, 34, 255), (60, 68, 120, 255), (8, 10, 20, 255))
# Removed: frame("tab_on", (57, 67, 138, 255), (255, 214, 90, 255), (30, 36, 80, 255))
# Removed: frame("tab_off", (35, 42, 82, 255), (74, 84, 143, 255), (20, 24, 48, 255))
# Removed: frame("card_white", (150, 150, 160, 255), (235, 235, 240, 255), (90, 90, 100, 255))   # 등급 색을 곱해 쓰는 무채색 카드


# Modified: 도트 틀 → 매끈한 틀 (요즘 방치형 RPG 느낌: 둥근 모서리, 위에서 아래로 어두워지는 색, 위쪽 광택, 아래 두께). 48x48, 9-슬라이스 여백 16px
from PIL import ImageChops, ImageDraw

SS = 4   # 4배로 그려 줄임 (매끈한 가장자리)


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def smooth(name, top, bottom, rim, outline=(10, 12, 30), lip=0, gloss=0.0, r=11, size=48, rim_w=2):
    n = size * SS

    def mask(inset, b=0):
        m = Image.new("L", (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([inset * SS, inset * SS, n - 1 - inset * SS, n - 1 - (inset + b) * SS], max(1, r - inset) * SS, fill=255)
        return m

    def grad(a, b):
        g = Image.new("RGB", (1, n))
        for y in range(n):
            g.putpixel((0, y), mix(a, b, y / (n - 1)))
        return g.resize((n, n))

    im = Image.new("RGBA", (n, n), outline + (0,))
    im.paste(Image.new("RGB", (n, n), outline), (0, 0), mask(0))
    if lip:   # 버튼 아래 두께
        im.paste(Image.new("RGB", (n, n), mix(bottom, (0, 0, 0), 0.45)), (0, 0), mask(1.5))
    im.paste(grad(mix(rim, (255, 255, 255), 0.15), rim), (0, 0), mask(1.5, lip))
    inner = mask(1.5 + rim_w, lip)
    im.paste(grad(top, bottom), (0, 0), inner)
    if gloss:   # 위쪽 광택
        half = Image.new("L", (n, n), 0)
        ImageDraw.Draw(half).rectangle([0, 0, n, n * 0.42], fill=round(255 * gloss))
        im.paste(Image.new("RGB", (n, n), (255, 255, 255)), (0, 0), ImageChops.multiply(inner, half))
    im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


smooth("panel", (44, 52, 98), (30, 35, 70), (92, 108, 176))
smooth("panel_light", (62, 74, 134), (46, 54, 104), (122, 140, 214))
smooth("btn", (92, 136, 240), (56, 88, 196), (150, 188, 255), lip=3, gloss=0.14)
smooth("btn_hover", (112, 156, 255), (70, 104, 216), (255, 224, 120), lip=3, gloss=0.16)
smooth("btn_pressed", (255, 196, 60), (232, 146, 24), (255, 236, 150), outline=(70, 36, 6), lip=1, gloss=0.16)
smooth("btn_gold", (255, 206, 84), (226, 142, 28), (255, 240, 170), outline=(70, 36, 6), lip=3, gloss=0.18)   # Added: C-28 — 지금 누를 만한 버튼
smooth("btn_disabled", (62, 68, 100), (50, 55, 84), (84, 92, 128), lip=3)
smooth("chip", (16, 19, 42), (24, 28, 58), (70, 82, 140), r=14, rim_w=1.5)
smooth("tab_on", (96, 116, 220), (60, 74, 164), (255, 220, 110), gloss=0.12)
smooth("tab_off", (50, 58, 110), (38, 44, 86), (84, 98, 164))
smooth("card_white", (214, 214, 222), (150, 150, 162), (255, 255, 255), outline=(40, 40, 50))
print("ok")
