# 출시 폴리싱 R-1·R-2 — 앱 아이콘(icon.png·icon.ico)과 시작 화면(splash.png)을 만든다.
# 실행: python tools/gen_brand.py  (다시 실행하면 같은 그림을 덮어씀)
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont

GOLD = (255, 214, 84)
INK = (38, 28, 56)
hero = Image.open("assets/art/hero_big.png").convert("RGBA")
FONT = "assets/fonts/NotoSansKR-ExtraBold.ttf"


def glow(im, rad, col):   # 그림 둘레에 두꺼운 외곽선
    a = im.getchannel("A").filter(ImageFilter.MaxFilter(rad * 2 + 1)).filter(ImageFilter.GaussianBlur(1))
    out = Image.new("RGBA", im.size, col + (0,))
    out.putalpha(a)
    out.alpha_composite(im)
    return out


def icon(size=256, k=4):
    n = size * k
    im = Image.new("RGBA", (n, n))
    d = ImageDraw.Draw(im)
    for y in range(n):   # 하늘색 → 파랑 배경
        t = y / n
        d.line([(0, y), (n, y)], fill=(int(120 - 80 * t), int(206 - 110 * t), int(255 - 35 * t), 255))
    for i in range(12):   # 뒤에서 퍼지는 빛살
        a = math.radians(i * 30 + 6)
        d.polygon([(n / 2, n * 0.55), (n / 2 + n * math.cos(a), n * 0.55 + n * math.sin(a)), (n / 2 + n * math.cos(a + 0.24), n * 0.55 + n * math.sin(a + 0.24))], fill=(150, 222, 255, 255))
    q = round(n * 0.93)   # 얼굴과 어깨만 크게
    pad = Image.new("RGBA", (n, n))
    pad.alpha_composite(hero.crop((165, 20, 495, 350)).resize((n, n), Image.LANCZOS).crop((0, 0, n, q)), (0, n - q))
    im.alpha_composite(glow(pad, 8, INK))
    m = Image.new("L", (n, n))
    ImageDraw.Draw(m).rounded_rectangle([4 * k, 4 * k, n - 4 * k, n - 4 * k], radius=44 * k, fill=255)
    out = Image.new("RGBA", (n, n))
    out.paste(im, (0, 0), m)
    ImageDraw.Draw(out).rounded_rectangle([4 * k, 4 * k, n - 4 * k, n - 4 * k], radius=44 * k, outline=GOLD, width=9 * k)
    return out.resize((size, size), Image.LANCZOS)


ic = icon()
ic.save("assets/icon.png")
ic.save("assets/icon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])

# 시작 화면: 720x1280 세로, 초원 왕국 배경 + 모험단 + 제목
bg = Image.open("assets/art/bg_1.jpg").convert("RGBA")
bg = bg.resize((round(bg.width * 1280 / bg.height), 1280), Image.LANCZOS)
x = round(bg.width * 0.58)
sp = bg.crop((x, 0, x + 720, 1280))
sh = Image.new("RGBA", sp.size)
d = ImageDraw.Draw(sh)
for y in range(1280):   # 위(제목)·아래를 어둡게
    d.line([(0, y), (720, y)], fill=(16, 18, 40, int(150 * max(0, 1 - y / 460) + 170 * max(0, (y - 940) / 340))))
sp.alpha_composite(sh)
d = ImageDraw.Draw(sp)   # 발밑 그림자는 용사 그림에 이미 있음
h = hero.resize((round(hero.width * 660 / hero.height), 660), Image.LANCZOS)
for c, mx, ph in [("c33", 150, 560), ("c32", 575, 560)]:   # 뒤에 선 영웅 둘
    m = Image.open(f"assets/art/comp_{c}.png").convert("RGBA")
    m = m.resize((round(m.width * ph / m.height), ph), Image.LANCZOS)
    sp.alpha_composite(m, (max(0, min(720 - m.width, mx - m.width // 2)), 1050 - ph))
sp.alpha_composite(h, ((720 - h.width) // 2, 440))
for t, fs, y in [("돈무한", 150, 60), ("모험단 키우기", 98, 236)]:
    font = ImageFont.truetype(FONT, fs)
    w = d.textlength(t, font=font)
    d.text(((720 - w) / 2, y + 8), t, font=font, fill=(150, 78, 10), stroke_width=16, stroke_fill=INK)
    d.text(((720 - w) / 2, y), t, font=font, fill=GOLD, stroke_width=5, stroke_fill=(255, 250, 220))
sp.convert("RGB").save("assets/splash.png", optimize=True)
print("icon.png icon.ico splash.png")
