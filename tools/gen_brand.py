# Added: 출시 폴리싱 R-1·R-2 — 앱 아이콘(icon.png·icon.ico)과 시작 화면(splash.png)을 용사 도트로 만든다.
# 실행: python tools/gen_brand.py  (다시 실행하면 같은 그림을 덮어씀)
from PIL import Image, ImageDraw, ImageFont

BG = (20, 23, 42)
GOLD = (255, 200, 61)
hero = Image.open("assets/pixel/hero_px.png").convert("RGBA")


def icon(size=256):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([4, 4, size - 5, size - 5], radius=40, fill=BG, outline=GOLD, width=10)
    s = 5   # 도트 배율 (25x38 → 125x190)
    h = hero.resize((hero.width * s, hero.height * s), Image.NEAREST)
    im.alpha_composite(h, ((size - h.width) // 2, (size - h.height) // 2 + 6))
    return im


ic = icon()
ic.save("assets/icon.png")
ic.save("assets/icon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])

# 시작 화면: 720x1280 세로, 가운데 용사 + 제목
sp = Image.new("RGBA", (720, 1280), BG + (255,))
d = ImageDraw.Draw(sp)
h = hero.resize((hero.width * 10, hero.height * 10), Image.NEAREST)
sp.alpha_composite(h, ((720 - h.width) // 2, 380))
font = ImageFont.truetype("assets/fonts/Galmuri11-Bold.ttf", 88)
t = "용사 키우기"
w = d.textlength(t, font=font)
d.text(((720 - w) / 2 + 4, 824), t, font=font, fill=(0, 0, 0))
d.text(((720 - w) / 2, 820), t, font=font, fill=GOLD)
sp.save("assets/splash.png")
print("icon.png icon.ico splash.png")
