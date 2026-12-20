# Added: 동료 임시 2D 일러스트 + 코스튬 + 전투 도트 — python tools/gen_comp_illust.py
#   data/companions.csv 의 머리·갑옷·피부 색, 무기 모양(weapon_shape), 머리 장식(head), 직업(로브 직업은 긴 옷)으로 그림.
#   → assets/comp/<id>.png (일러스트 360x480), <id>_cos.png (코스튬: 옷 색 교체), <id>_px.png·<id>_cos_px.png (전투 도트, illust_to_pixel.pixelate)
#   진짜 일러스트가 생기면 <id>.png / <id>_cos.png 를 바꾸고 이 도구를 --pixel-only 로 실행하면 도트만 다시 만듦.
import colorsys, csv, os, sys
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(__file__))
from illust_to_pixel import pixelate

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "comp")
os.makedirs(OUT, exist_ok=True)
S, W, H = 4, 360, 480
OUTL = (40, 30, 45)
WOOD, GOLD, METAL, METAL2 = (130, 85, 50), (245, 195, 60), (230, 236, 248), (150, 160, 182)


def hx(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c)


def hue(c, dh):
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in c])
    return tuple(int(v * 255) for v in colorsys.hls_to_rgb((h + dh) % 1.0, l, max(s, 0.45)))


def draw(c, costume=False):
    hair, armor, skin = hx(c["hair"]), hx(c["armor"]), hx(c["skin"])
    cape = hue(armor, 0.5)
    if costume:   # 코스튬: 옷·망토 색을 바꾸고 금장식
        armor, cape = hue(armor, 0.33), hue(cape, 0.4)
    robe = c["class"] in ("마법사", "성직자")
    long_hair = c["head"] in ("ribbon", "hat", "hood") or c["class"] == "성직자"
    im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    def P(pts):
        return [(x * S, y * S) for x, y in pts]

    def poly(pts, fill, line=OUTL, w=3):
        d.polygon(P(pts), fill=fill)
        if line:
            d.line(P(pts + [pts[0]]), fill=line, width=w * S, joint="curve")

    def ell(x0, y0, x1, y1, fill, line=OUTL, w=3):
        d.ellipse([x0 * S, y0 * S, x1 * S, y1 * S], fill=fill, outline=line, width=w * S if line else 0)

    A, A2, A3 = armor, shade(armor, 0.7), shade(armor, 1.25)
    # 뒤: 망토 · 긴 머리
    poly([(138, 200), (252, 205), (240, 300), (215, 420), (150, 432), (78, 418), (102, 320)], cape)
    if long_hair:
        poly([(116, 110), (268, 110), (282, 300), (100, 300)], shade(hair, 0.85))
    # 다리 또는 로브
    if robe:
        poly([(140, 300), (248, 300), (276, 438), (112, 438)], A)
        poly([(194, 300), (248, 300), (276, 438), (210, 438)], A2, None)
        poly([(112, 426), (276, 426), (276, 438), (112, 438)], GOLD if costume else shade(A, 0.5), None)
    else:
        poly([(150, 318), (184, 318), (182, 398), (152, 398)], A2)
        poly([(198, 318), (232, 318), (236, 398), (204, 398)], A)
        poly([(146, 392), (186, 392), (190, 440), (136, 440), (138, 420)], (110, 70, 42))
        poly([(200, 392), (240, 392), (252, 420), (254, 440), (198, 440)], (110, 70, 42))
    # 몸통
    poly([(140, 205), (248, 205), (256, 260), (244, 325), (144, 325), (134, 260)], A)
    poly([(166, 215), (224, 215), (232, 330), (158, 330)], A3)
    poly([(196, 215), (224, 215), (232, 330), (206, 330)], A, None)
    poly([(140, 300), (248, 300), (248, 316), (140, 316)], GOLD if costume else (110, 70, 42))
    ell(184, 240, 204, 260, GOLD)
    ell(118, 192, 172, 238, A3)
    ell(216, 192, 270, 238, A3)
    # 왼팔
    poly([(128, 232), (156, 236), (150, 292), (124, 290)], A2)
    ell(118, 282, 150, 310, skin)
    # 무기 (오른손)
    ws = c["weapon_shape"]
    if ws == "sword":
        poly([(300, 246), (312, 252), (352, 58), (340, 40), (330, 56)], METAL)
        poly([(282, 236), (330, 258), (326, 268), (278, 246)], GOLD)
    elif ws == "lance":
        poly([(270, 300), (280, 304), (340, 70), (330, 66)], WOOD)
        poly([(326, 74), (346, 80), (350, 20)], METAL)
    elif ws == "bow":
        d.arc([270 * S, 90 * S, 350 * S, 330 * S], 270, 90, fill=WOOD, width=9 * S)
        d.line(P([(310, 92), (310, 328)]), fill=(240, 240, 240), width=2 * S)
    elif ws == "staff":
        poly([(282, 300), (292, 302), (318, 80), (308, 78)], WOOD)
        ell(292, 44, 340, 92, hue(armor, 0.15))
        ell(304, 56, 318, 70, (255, 255, 255), None)
    elif ws == "dagger":
        poly([(298, 250), (306, 256), (334, 170), (326, 160)], METAL)
        poly([(286, 244), (316, 258), (312, 266), (282, 252)], GOLD)
    elif ws == "hammer":
        poly([(286, 300), (296, 302), (318, 120), (308, 118)], WOOD)
        poly([(276, 80), (350, 90), (344, 140), (272, 130)], METAL2)
    poly([(236, 220), (262, 214), (304, 252), (288, 270)], A)
    ell(280, 236, 312, 266, skin)
    # 머리
    ell(118, 52, 262, 196, skin)
    ell(132, 150, 168, 176, (255, 170, 170), None)
    ell(212, 150, 248, 176, (255, 170, 170), None)
    eye = hue(hair, 0.55)
    for ex in (162, 214):
        ell(ex, 112, ex + 30, 156, (255, 255, 255), OUTL, 2)
        ell(ex + 8, 118, ex + 30, 154, eye, None)
        ell(ex + 14, 126, ex + 28, 150, shade(eye, 0.35), None)
        ell(ex + 12, 120, ex + 20, 130, (255, 255, 255), None)
    d.line(P([(206, 170), (214, 174), (222, 170)]), fill=OUTL, width=3 * S)
    poly([(110, 120), (106, 70), (130, 56), (128, 26), (162, 44), (176, 10), (204, 40), (232, 14), (240, 50), (272, 44), (266, 84), (276, 118),
          (252, 96), (244, 116), (226, 88), (206, 112), (190, 86), (168, 114), (154, 88), (132, 124)], hair)
    poly([(130, 56), (128, 26), (162, 44), (176, 10), (204, 40), (186, 52), (160, 62)], shade(hair, 1.3), None)
    hd = c["head"]
    if hd == "circlet":
        poly([(122, 92), (262, 80), (264, 92), (124, 104)], GOLD)
        ell(184, 80, 202, 98, hue(armor, 0.5))
    elif hd == "hood":
        poly([(104, 120), (110, 40), (190, 8), (270, 40), (280, 120), (262, 90), (190, 50), (124, 90)], cape)
    elif hd == "hat":
        poly([(80, 78), (300, 66), (296, 84), (84, 96)], A2)
        poly([(130, 76), (250, 70), (220, 2), (180, -6)], A2)
        poly([(132, 70), (248, 64), (246, 76), (134, 80)], GOLD, None)
    elif hd == "helmet":
        poly([(108, 110), (112, 46), (190, 16), (270, 46), (274, 110), (256, 104), (254, 72), (128, 72), (126, 104)], METAL2)
        poly([(186, 20), (196, 20), (194, 0)], hue(armor, 0.5))
    elif hd == "ribbon":
        poly([(226, 40), (262, 20), (270, 52)], hue(armor, 0.5))
        poly([(226, 40), (236, 66), (262, 66)], hue(armor, 0.5))
    if costume:   # 코스튬 표시: 망토 금테
        d.line(P([(78, 418), (150, 432), (215, 420)]), fill=GOLD, width=5 * S)
    return im.resize((W, H), Image.LANCZOS)


def main():
    pixel_only = "--pixel-only" in sys.argv
    with open(os.path.join(ROOT, "data", "companions.csv"), encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    for c in rows:
        for cos in (False, True):
            name = c["id"] + ("_cos" if cos else "")
            path = os.path.join(OUT, name + ".png")
            if not pixel_only:
                draw(c, cos).save(path)
            pixelate(Image.open(path).convert("RGBA")).save(os.path.join(OUT, name + "_px.png"))
    print(len(rows), "companions")


if __name__ == "__main__":
    main()
