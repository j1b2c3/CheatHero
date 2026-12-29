# 소환 티켓 다섯 가지 — 종류마다 모양이 다른 종이에 그 종류의 문장(assets/art/sys_*.png)을 찍음
#   실행: python tools/gen_ticket.py  → assets/art/tk_0~4.png, tk_all.png (128px)
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as nd
from gen_symbol import N, INK, GOLD, paint, rrect, disc, poly, soft, star

CREAM = ((255, 247, 222), (226, 196, 146))


def frame(a, m, gap, w, col=GOLD):   # 가장자리에서 gap 만큼 안쪽의 금테
    d = nd.distance_transform_edt(m)
    paint(a, (d > gap) & (d < gap + w), *col, 0, False)


def order(a):   # 장비 의뢰서: 위아래가 말린 양피지와 붉은 봉랍
    paint(a, soft(rrect(92, 52, 420, 460, 12)), *CREAM)
    for y in (24, 424):
        paint(a, rrect(58, y, 454, y + 64, 30), (246, 214, 160), (168, 116, 66), 12)
    for y in (330, 362, 394):
        paint(a, rrect(136, y, 300, y + 12, 6), (176, 136, 92), (156, 116, 76), 0, False)
    paint(a, soft(star(364, 376, 62, 12, 0.84)), (244, 86, 74), (150, 22, 34), 10)
    paint(a, disc(364, 376, 28), (190, 40, 46), (228, 74, 66), 0, False)


def scroll(a):   # 스킬 전수서: 옆으로 펼친 붉은 두루마리
    m = soft(rrect(64, 118, 448, 394, 10))
    paint(a, m, (236, 78, 58), (120, 20, 40))
    frame(a, m, 24, 9)
    for x in (18, 430):
        paint(a, rrect(x + 8, 62, x + 56, 450, 20), *GOLD, 12)
        paint(a, rrect(x, 112, x + 64, 400, 24), *CREAM, 12)


def poster(a):   # 동료 모집권: 못으로 박은 푸른 깃발 모양 공고
    m = soft(poly([(72, 40), (440, 40), (440, 404), (256, 484), (72, 404)]), 7)
    paint(a, m, (92, 156, 255), (28, 52, 150))
    frame(a, m, 22, 10)
    paint(a, rrect(44, 18, 468, 78, 26), *GOLD, 12)


def pet(a):   # 펫 소환권: 양옆이 파인 초록 표
    m = rrect(18, 102, 494, 410, 60)
    for x in (18, 494):
        m &= ~disc(x, 256, 52)
    paint(a, m, (150, 236, 120), (26, 128, 84))
    frame(a, m, 24, 9, ((255, 255, 236), (222, 244, 200)))


def relic(a):   # 유물 소환권: 톱니 가장자리의 보랏빛 금표
    m = rrect(26, 92, 486, 420, 10)
    for x in range(56, 487, 50):
        m &= ~disc(x, 92, 15) & ~disc(x, 420, 15)
    paint(a, m, *GOLD)
    paint(a, rrect(66, 136, 446, 376, 26), (176, 104, 240), (74, 26, 138), 7)


SPEC = [(order, 238, (256, 208)), (scroll, 252, (256, 256)), (poster, 290, (256, 254)), (pet, 262, (256, 256)), (relic, 250, (256, 254))]


def make(i):
    fn, z, (cx, cy) = SPEC[i]
    a = np.zeros((N, N, 4), np.uint8)
    a[..., :3] = INK
    fn(a)
    im = Image.fromarray(a, "RGBA")
    e = Image.open(f"assets/art/sys_{i}.png").convert("RGBA")
    e = e.crop(e.getbbox())
    e = e.resize((round(e.width * z / max(e.size)), round(e.height * z / max(e.size))), Image.LANCZOS)
    at = (cx - e.width // 2, cy - e.height // 2)
    sh = Image.new("RGBA", im.size)   # 문장 아래 그림자
    sh.paste((20, 12, 36, 150), (at[0] + 6, at[1] + 12), e.getchannel("A"))
    sh = sh.filter(ImageFilter.GaussianBlur(8))
    body = im.getchannel("A")
    im = Image.alpha_composite(im, sh)
    im.putalpha(body)
    im.alpha_composite(e, at)
    return im


if __name__ == "__main__":
    ims = [make(i) for i in range(5)]
    for i, im in enumerate(ims):
        im.resize((128, 128), Image.LANCZOS).save(f"assets/art/tk_{i}.png", optimize=True)
    fan = Image.new("RGBA", (N, N), (*INK, 0))   # 다섯 종 묶음: 세 장을 부채꼴로
    for i, deg, x, y in ((3, 22, -10, 70), (4, -22, 180, 70), (2, 0, 86, 60)):
        c = ims[i].resize((340, 340), Image.LANCZOS).rotate(deg, Image.BICUBIC, expand=False)
        fan.alpha_composite(c, (max(x, 0), y))
    fan.resize((128, 128), Image.LANCZOS).save("assets/art/tk_all.png", optimize=True)
    print("ok")
