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


# Removed: smooth("panel", (44, 52, 98), (30, 35, 70), (92, 108, 176))
# Removed: smooth("panel_light", (62, 74, 134), (46, 54, 104), (122, 140, 214))
# Removed: smooth("btn", (92, 136, 240), (56, 88, 196), (150, 188, 255), lip=3, gloss=0.14)
# Removed: smooth("btn_hover", (112, 156, 255), (70, 104, 216), (255, 224, 120), lip=3, gloss=0.16)
# Removed: smooth("btn_pressed", (255, 196, 60), (232, 146, 24), (255, 236, 150), outline=(70, 36, 6), lip=1, gloss=0.16)
# Removed: smooth("btn_gold", (255, 206, 84), (226, 142, 28), (255, 240, 170), outline=(70, 36, 6), lip=3, gloss=0.18)   # Added: C-28 — 지금 누를 만한 버튼
# Removed: smooth("btn_disabled", (62, 68, 100), (50, 55, 84), (84, 92, 128), lip=3)
# Removed: smooth("chip", (16, 19, 42), (24, 28, 58), (70, 82, 140), r=14, rim_w=1.5)
# Removed: smooth("tab_on", (96, 116, 220), (60, 74, 164), (255, 220, 110), gloss=0.12)
# Removed: smooth("tab_off", (50, 58, 110), (38, 44, 86), (84, 98, 164))
# Removed: smooth("card_white", (214, 214, 222), (150, 150, 162), (255, 255, 255), outline=(40, 40, 50))


# Modified: C-427 — 납작하고 싸 보이던 틀 → 금속 테두리(위 밝음·아래 어두움), 안쪽 음각 선, 부드러운 광택, 아래 반사광, 금 모서리
def rich(name, top, bottom, rim, outline=(8, 9, 24), lip=0, gloss=0.0, glow=0.0, corner=None, r=11, size=48, rim_w=2.0):
    n = size * SS

    def mask(inset, b=0.0):
        m = Image.new("L", (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([inset * SS, inset * SS, n - 1 - inset * SS, n - 1 - (inset + b) * SS], max(1, r - inset) * SS, fill=255)
        return m

    def ramp(fn):   # 세로로 변하는 0~255
        g = Image.new("L", (1, n))
        for y in range(n):
            g.putpixel((0, y), max(0, min(255, round(255 * fn(y / (n - 1))))))
        return g.resize((n, n))

    def grad(stops):
        g = Image.new("RGB", (1, n))
        for y in range(n):
            u = y / (n - 1) * (len(stops) - 1)
            k = min(int(u), len(stops) - 2)
            g.putpixel((0, y), mix(stops[k], stops[k + 1], u - k))
        return g.resize((n, n))

    flat = lambda col: Image.new("RGB", (n, n), col)
    white, black = (255, 255, 255), (0, 0, 0)
    im = Image.new("RGBA", (n, n), outline + (0,))
    im.paste(flat(outline), (0, 0), mask(0))
    if lip:
        im.paste(flat(mix(bottom, black, 0.5)), (0, 0), mask(1.5))
    im.paste(grad([mix(rim, white, 0.55), rim, mix(rim, black, 0.45), mix(rim, black, 0.2)]), (0, 0), mask(1.5, lip))
    if corner:   # 네 모서리만 금색 (9-슬라이스 여백 16px 안이라 늘어나지 않음)
        z = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(z)
        for x in (0, n):
            for y in (0, n):
                d.regular_polygon((x, y, 14 * SS), 4, rotation=45, fill=255)
        im.paste(grad([mix(corner, white, 0.5), corner, mix(corner, black, 0.35), corner]), (0, 0), ImageChops.multiply(z, mask(1.5, lip)))
    im.paste(flat(mix(bottom, black, 0.6)), (0, 0), mask(1.5 + rim_w, lip))   # 음각 선
    inner = mask(2.5 + rim_w, lip)
    im.paste(grad([top, bottom]), (0, 0), inner)
    if gloss:
        im.paste(flat(white), (0, 0), ImageChops.multiply(inner, ramp(lambda y: gloss * (1 - y / 0.5) if y < 0.5 else 0)))
        edge = ImageChops.subtract(inner, ImageChops.offset(inner, 0, SS))   # 안쪽 윗선의 하이라이트
        im.paste(flat(white), (0, 0), edge.point(lambda v: round(v * min(1, gloss * 2))))
    if glow:   # 아래쪽 반사광
        im.paste(flat(mix(top, white, 0.35)), (0, 0), ImageChops.multiply(inner, ramp(lambda y: glow * (y - 0.6) / 0.4 if y > 0.6 else 0)))
    im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


METAL = (226, 178, 92)
rich("panel", (40, 46, 92), (22, 26, 58), (98, 112, 172), corner=METAL)
rich("panel_light", (60, 70, 134), (36, 42, 90), (128, 144, 210), corner=METAL, gloss=0.08)
rich("btn", (74, 124, 236), (30, 56, 156), (156, 190, 250), lip=3, gloss=0.3, glow=0.35)
rich("btn_hover", (98, 146, 250), (44, 74, 180), (255, 220, 120), lip=3, gloss=0.32, glow=0.35)
rich("btn_pressed", (240, 164, 40), (214, 124, 20), (255, 232, 150), outline=(60, 30, 6), lip=1, gloss=0.12)
rich("btn_gold", (255, 196, 66), (206, 108, 14), (255, 238, 176), outline=(60, 30, 6), lip=3, gloss=0.4, glow=0.4)
rich("btn_disabled", (60, 66, 98), (44, 49, 78), (92, 100, 138), lip=3)
rich("chip", (12, 14, 34), (28, 33, 68), (150, 132, 96), r=14, rim_w=1.2)
rich("tab_on", (94, 108, 224), (42, 48, 136), METAL, gloss=0.25, glow=0.35)
rich("tab_off", (44, 51, 100), (28, 33, 70), (82, 94, 150))
rich("slot", (18, 20, 46), (44, 50, 98), (150, 132, 96), r=10, rim_w=1.4)   # 아이콘 칸
rich("card_white", (226, 226, 234), (128, 128, 142), (255, 255, 255), outline=(36, 36, 46), gloss=0.2)


def bar():   # 진행 막대 채움 (흰색 → 화면에서 색을 곱함): 위 하이라이트, 가운데 아래로 어두워짐
    n = 16 * SS
    m = Image.new("L", (n, n), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, n - 1, n - 1], 5 * SS, fill=255)
    im = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    g = Image.new("RGB", (1, n))
    for y in range(n):
        u = y / (n - 1)
        g.putpixel((0, y), (round(255 - 105 * max(0, (u - 0.38) / 0.62)),) * 3)
    im.paste(g.resize((n, n)), (0, 0), m)
    im.resize((16, 16), Image.LANCZOS).save(os.path.join(OUT, "bar_fill.png"))


bar()
print("ok")
