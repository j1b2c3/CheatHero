# Added: 그래픽 개편 — 단순한 기호 아이콘(동전·하트·톱니·화살표·번개·달력·입장권·폭발)은 그림 모델이 자주 틀려서 코드로 그림
#   실행: python tools/gen_symbol.py  → assets/art/*.png (128px). 두꺼운 남색 외곽선 + 위아래 그라데이션 + 윗면 광택
import math
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

N = 512
INK = (38, 28, 56)


def mask(draw):
    m = Image.new("L", (N, N))
    draw(ImageDraw.Draw(m))
    return np.asarray(m) > 128


def paint(img, m, top, bot, ink=14, gloss=True):   # 모양 m 을 외곽선·그라데이션·안쪽 밝은 테두리·광택으로 칠함
    if ink:
        img[nd.binary_dilation(m, iterations=ink)] = (*INK, 255)
    ys = np.where(m.any(axis=1))[0]
    t = np.clip((np.arange(N) - ys[0]) / max(1, ys[-1] - ys[0]), 0, 1)[:, None, None]
    fill = np.array(top) * (1 - t) + np.array(bot) * t
    fill = np.repeat(fill, N, axis=1)
    d = nd.distance_transform_edt(m)
    rim = (d > 0) & (d < 12)
    fill[rim] = fill[rim] * 0.55 + 255 * 0.45
    low = rim & (np.arange(N)[:, None] > (ys[0] + ys[-1]) / 2)
    fill[low] = fill[low] * 0.72                      # 아래쪽 테두리는 어둡게
    if gloss:
        g = (d > 22) & (np.arange(N)[:, None] < ys[0] + (ys[-1] - ys[0]) * 0.42)
        fill[g] = fill[g] * 0.8 + 255 * 0.2
    img[m] = np.dstack([fill, np.full((N, N), 255)])[m]


def poly(p):
    return mask(lambda d: d.polygon([(x, y) for x, y in p], fill=255))


def rrect(x0, y0, x1, y1, r):
    return mask(lambda d: d.rounded_rectangle((x0, y0, x1, y1), r, fill=255))


def disc(cx, cy, r):
    return mask(lambda d: d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255))


def star(cx, cy, r, n=5, k=0.45, rot=-90):
    return poly([(cx + (r if i % 2 == 0 else r * k) * math.cos(math.radians(rot + i * 180 / n)), cy + (r if i % 2 == 0 else r * k) * math.sin(math.radians(rot + i * 180 / n))) for i in range(2 * n)])


def soft(m, r=9):   # 모서리 둥글게
    return nd.gaussian_filter(m.astype(np.float32), r) > 0.5


GOLD = ((255, 226, 96), (240, 150, 24))


def coin(a):
    paint(a, disc(256, 256, 226), *GOLD)
    paint(a, disc(256, 256, 166), (250, 190, 50), (255, 214, 90), 6, False)
    crown = soft(poly([(150, 330), (140, 200), (205, 255), (256, 165), (307, 255), (372, 200), (362, 330)]), 5)
    paint(a, crown, (255, 246, 190), (255, 214, 90), 8, False)


def heart(a):
    t = np.linspace(0, 2 * math.pi, 200)
    paint(a, poly(list(zip(256 + 14.2 * 16 * np.sin(t) ** 3, 236 - 14.2 * (13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t))))), (255, 110, 120), (214, 24, 60))


def gear(a):
    m = disc(256, 256, 160)
    for i in range(8):
        w = math.radians(i * 45)
        c, s = math.cos(w), math.sin(w)
        m |= poly([(256 + c * r - s * o, 256 + s * r + c * o) for r, o in ((120, -52), (226, -38), (226, 38), (120, 52))])
    paint(a, soft(m, 7) & ~disc(256, 256, 74), (226, 234, 246), (120, 136, 170))


def arrow(a):
    paint(a, soft(poly([(256, 34), (470, 260), (346, 260), (346, 474), (166, 474), (166, 260), (42, 260)]), 12), (170, 250, 110), (30, 168, 64))


def bolt(a):
    paint(a, soft(poly([(318, 24), (92, 292), (236, 292), (186, 488), (424, 204), (276, 204)]), 6), (255, 244, 130), (250, 164, 20))


def calendar(a):
    paint(a, rrect(48, 76, 464, 474, 48), (255, 255, 255), (214, 222, 240), gloss=False)
    paint(a, rrect(48, 76, 464, 196, 48) | rrect(48, 140, 464, 196, 1), (255, 112, 104), (222, 44, 60), 8, False)
    for x in (150, 362):
        paint(a, rrect(x - 20, 34, x + 20, 128, 18), (240, 244, 252), (150, 162, 190), 10, False)
    m = mask(lambda d: d.line([(158, 330), (232, 402), (362, 262)], fill=255, width=52, joint="curve")) | disc(158, 330, 26) | disc(362, 262, 26)
    paint(a, m, (120, 226, 110), (30, 160, 70), 8, False)


def ticket(a):
    m = rrect(26, 120, 486, 392, 36) & ~disc(26, 256, 46) & ~disc(486, 256, 46)
    paint(a, m, (255, 196, 250), (170, 70, 220))
    paint(a, soft(star(256, 256, 104), 4), *GOLD, 8, False)


def burst(a):
    paint(a, soft(star(256, 256, 236, 10, 0.62, -80), 4), (255, 150, 60), (222, 40, 30))
    paint(a, soft(star(256, 256, 150, 8, 0.6, -90), 4), (255, 246, 150), (255, 186, 40), 0, False)


def wings(a):   # 용사 외형 날개 한 쌍 — 깃털을 바깥(긴 것)부터 안쪽으로 겹쳐 그림
    def feather(ang, ln, wd, root):
        t = np.linspace(0, 1, 40)
        w = wd * np.sin(math.pi * t ** 0.75) ** 0.8
        c, s = math.cos(ang), math.sin(ang)
        up = [(root[0] + c * ln * x - s * y, root[1] + s * ln * x + c * y) for x, y in zip(t, w)]
        dn = [(root[0] + c * ln * x + s * y, root[1] + s * ln * x - c * y) for x, y in zip(t[::-1], w[::-1])]
        return poly(up + dn)
    for row, (n, ln, wd, top, bot) in enumerate([(8, 226, 25, (236, 244, 255), (150, 186, 236)), (7, 160, 22, (255, 255, 255), (190, 214, 246)), (5, 100, 20, (255, 240, 180), (246, 186, 70))]):
        for i in range(n):
            f = i / (n - 1)
            ang = math.radians(62 - 118 * f)              # 아래(짧음) → 위(긺)
            m = feather(ang, ln * (0.55 + 0.45 * f), wd, (262 + 8 * f, 300 - 60 * f))
            for q in (m, m[:, ::-1]):
                paint(a, q, top, bot, 7, False)


def mail(a):
    paint(a, rrect(30, 104, 482, 420, 34), (255, 252, 240), (226, 208, 176), gloss=False)
    paint(a, soft(poly([(44, 112), (468, 112), (256, 292)]), 8), (255, 255, 250), (244, 226, 190), 8, False)
    paint(a, disc(256, 276, 52), (255, 120, 110), (206, 30, 50), 8)


def check_off(a):   # 설정 체크 칸
    paint(a, rrect(60, 60, 452, 452, 90), (92, 104, 150), (60, 70, 112), 18, False)
    paint(a, rrect(104, 104, 408, 408, 60), (24, 28, 52), (34, 40, 70), 0, False)


def check_on(a):
    paint(a, rrect(60, 60, 452, 452, 90), (130, 236, 120), (34, 170, 78), 18)
    m = mask(lambda d: d.line([(150, 262), (226, 340), (366, 180)], fill=255, width=60, joint="curve")) | disc(150, 262, 30) | disc(366, 180, 30)
    paint(a, m, (255, 255, 255), (232, 246, 236), 8, False)


SYMBOLS = {"cur_gold": coin, "stat_1": heart, "stat_3": burst, "tab_설정": gear, "tab_성장": arrow, "tab_특성": bolt, "tab_일일": calendar, "tab_패스": ticket, "cos_wings": wings, "tab_우편": mail, "check_off": check_off, "check_on": check_on}


if __name__ == "__main__":
    for name, fn in SYMBOLS.items():
        a = np.zeros((N, N, 4), np.uint8)
        a[..., :3] = INK                                  # 투명한 곳도 외곽선 색 (줄일 때 흰 번짐 방지)
        fn(a)
        px = 190 if name == "cos_wings" else 128
        im = Image.fromarray(a, "RGBA").resize((px, px), Image.LANCZOS)
        assert np.asarray(im)[..., 3].mean() > 30, name   # 빈 그림이 아닌지
        im.save(f"assets/art/{name}.png", optimize=True)
    print("ok", len(SYMBOLS))
