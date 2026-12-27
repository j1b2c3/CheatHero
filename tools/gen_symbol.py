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


# 동료 역할(탱커·딜러·힐러·지원)과 강화 재료(단조석·비전서·영혼석·보석)
def shield(a):
    m = soft(poly([(256, 34), (452, 100), (440, 290), (256, 480), (72, 290), (60, 100)]), 14)
    paint(a, m, (130, 196, 255), (32, 92, 206))
    paint(a, m & rrect(0, 0, 256, 512, 0) & (nd.distance_transform_edt(m) > 34), (214, 236, 255), (120, 176, 240), 0, False)


def sword(a):
    def bar(x0, x1, o0, o1):   # 왼쪽 아래 → 오른쪽 위 대각선 위의 띠
        k = math.sqrt(0.5)
        return [(x * k - o * k, 512 - (x * k + o * k)) for x, o in ((x0, o0), (x1, o0), (x1, o1), (x0, o1))]
    k = math.sqrt(0.5)
    blade = [(230, -44), (590, -44), (668, 0), (590, 44), (230, 44)]
    paint(a, poly([(x * k - o * k, 512 - (x * k + o * k)) for x, o in blade]), (255, 255, 255), (190, 206, 232))
    paint(a, soft(poly(bar(60, 210, -26, 26)), 6), (190, 110, 70), (120, 60, 40), 12)
    paint(a, soft(poly(bar(186, 246, -118, 118)), 10), (255, 130, 110), (214, 36, 48))


def cross(a):
    paint(a, rrect(176, 40, 336, 472, 40) | rrect(40, 176, 472, 336, 40), (150, 246, 150), (24, 170, 84))


def support(a):
    paint(a, soft(star(256, 270, 236), 12), *GOLD)


def ore(a):   # 단조석
    paint(a, soft(poly([(80, 400), (50, 250), (150, 110), (300, 60), (430, 160), (468, 320), (390, 430)]), 8), (200, 210, 228), (92, 104, 134))
    paint(a, soft(poly([(170, 280), (240, 170), (330, 190), (350, 300), (250, 350)]), 5), (255, 206, 120), (236, 112, 40), 8)


def book(a):   # 비전서
    paint(a, soft(rrect(84, 44, 430, 468, 30), 6), (150, 150, 255), (74, 60, 196))
    paint(a, rrect(110, 404, 430, 446, 10), (255, 250, 230), (226, 210, 180), 6, False)
    paint(a, soft(star(262, 220, 104, 4, 0.36), 4), (255, 246, 170), (255, 196, 60), 8)


def soul(a):   # 영혼석
    paint(a, poly([(256, 30), (400, 190), (350, 440), (256, 486), (162, 440), (112, 190)]), (236, 180, 255), (126, 40, 206))
    paint(a, poly([(256, 70), (316, 200), (256, 420), (196, 200)]), (255, 236, 255), (206, 130, 250), 0, False)


def jewel(a):   # 보석
    paint(a, poly([(130, 80), (382, 80), (480, 212), (256, 464), (32, 212)]), (255, 170, 190), (226, 30, 90))
    paint(a, poly([(180, 206), (332, 206), (256, 420)]), (255, 214, 226), (250, 110, 150), 0, False)


# 모험 보상 그림: 펫 먹이·룬·조각·레이드/원정 코인
def bone(a):
    k = math.sqrt(0.5)
    ends = [(256 + x * k - y * k, 256 + x * k + y * k) for x, y in ((-150, -52), (-150, 52), (150, -52), (150, 52))]
    bar = poly([(256 + x * k - y * k, 256 + x * k + y * k) for x, y in ((-160, -44), (160, -44), (160, 44), (-160, 44))])
    paint(a, soft(bar | disc(*ends[0], 70) | disc(*ends[1], 70) | disc(*ends[2], 70) | disc(*ends[3], 70), 6), (255, 250, 232), (232, 196, 140))


def rune(a):
    paint(a, soft(rrect(96, 36, 416, 476, 110), 6), (150, 164, 190), (70, 80, 112))
    m = mask(lambda d: d.line([(200, 392), (200, 130), (316, 220), (200, 300), (322, 392)], fill=255, width=40, joint="curve"))
    paint(a, soft(m, 4), (170, 250, 255), (40, 190, 240), 8, False)


def frag(a):
    paint(a, soft(poly([(60, 250), (190, 60), (300, 190), (220, 330)]), 4), (180, 240, 255), (60, 140, 230))
    paint(a, soft(poly([(290, 330), (400, 130), (470, 290), (380, 420)]), 4), (180, 240, 255), (60, 140, 230))
    paint(a, soft(poly([(130, 420), (230, 350), (320, 440), (200, 486)]), 4), (180, 240, 255), (60, 140, 230))


def medal(top, bot, mark):
    def f(a):
        paint(a, disc(256, 256, 226), top, bot)
        paint(a, disc(256, 256, 166), bot, top, 6, False)
        paint(a, mark, (255, 250, 236), (236, 214, 190), 8, False)
    return f


coin_raid = medal((255, 140, 110), (176, 36, 44), soft(star(256, 256, 120, 4, 0.34), 4))
# 길드 코인 (방패)
coin_guild = medal((150, 190, 255), (44, 72, 190), soft(poly([(150, 160), (256, 130), (362, 160), (354, 280), (256, 384), (158, 280)]), 6))
coin_exp = medal((130, 226, 160), (24, 128, 96), soft(poly([(256, 130), (370, 370), (256, 310), (142, 370)]), 6))


def wheel(a):   # 이벤트 룰렛
    paint(a, disc(256, 270, 214), (255, 214, 90), (214, 130, 24))
    yy, xx = np.mgrid[0:N, 0:N]
    ang = np.floor((np.arctan2(yy - 270, xx - 256) + math.pi) / (math.pi / 4)).astype(int) % 2
    inner = disc(256, 270, 172)
    paint(a, inner & (ang == 0), (255, 120, 120), (206, 44, 70), 0, False)
    paint(a, inner & (ang == 1), (250, 250, 255), (206, 214, 240), 0, False)
    paint(a, disc(256, 270, 46), (255, 236, 150), (236, 160, 30), 10)
    paint(a, soft(poly([(206, 22), (306, 22), (256, 128)]), 4), (120, 200, 255), (30, 100, 220))


def dice(a):   # 이벤트 주사위
    paint(a, soft(rrect(62, 62, 450, 450, 74), 6), (255, 255, 255), (196, 208, 236))
    for x, y in ((160, 160), (352, 160), (256, 256), (160, 352), (352, 352)):
        paint(a, disc(x, y, 38), (240, 70, 90), (180, 24, 60), 0, False)


def shop(a):   # 줄무늬 차양 가게 (금화 자루는 작게 보면 무엇인지 안 읽힘)
    paint(a, rrect(76, 220, 436, 470, 24), (255, 236, 200), (226, 182, 128), gloss=False)
    paint(a, rrect(112, 290, 232, 470, 14), (150, 98, 66), (104, 62, 44), 8, False)
    paint(a, rrect(268, 290, 400, 400, 14), (170, 226, 255), (92, 168, 232), 8, False)
    roof = poly([(92, 52), (420, 52), (484, 214), (28, 214)])
    bumps = [disc(28 + 45.6 * (2 * i + 1), 214, 46) for i in range(5)]
    whole = roof | bumps[0] | bumps[1] | bumps[2] | bumps[3] | bumps[4]
    paint(a, whole, (255, 104, 96), (214, 44, 62), gloss=False)
    for i in (1, 3):
        x = lambda y, k: 92 + 328 * k / 5 + (28 + 456 * k / 5 - 92 - 328 * k / 5) * (y - 52) / 162
        paint(a, (poly([(x(52, i), 52), (x(52, i + 1), 52), (x(214, i + 1), 214), (x(214, i), 214)]) | bumps[i]) & whole, (255, 255, 255), (226, 226, 240), 0, False)


def more(a):   # 더보기: 네모 넷 (돋보기는 찾기로 읽힘)
    for x, y, t, b in ((56, 56, (255, 226, 96), (240, 150, 24)), (276, 56, (150, 210, 255), (50, 120, 226)), (56, 276, (170, 240, 140), (48, 172, 84)), (276, 276, (255, 160, 170), (222, 60, 96))):
        paint(a, rrect(x, y, x + 180, y + 180, 44), t, b)


def bingo(a):   # 빙고 판: 흰 판에 3x3 칸, 대각선이 금색
    paint(a, rrect(48, 48, 464, 464, 60), (255, 250, 236), (232, 214, 190))
    for r in range(3):
        for k in range(3):
            x, y = 88 + k * 118, 88 + r * 118
            paint(a, rrect(x, y, x + 100, y + 100, 20), *(((255, 214, 80), (240, 140, 24)) if r == k else ((130, 176, 255), (64, 104, 220))), 8, False)


def hand(a):   # 누를 곳을 가리키는 흰 장갑 (손가락 끝 = 위쪽 가운데 왼쪽)
    w = ((255, 255, 255), (214, 220, 244))
    paint(a, soft(poly([(150, 330), (70, 250), (100, 210), (190, 270), (230, 380), (180, 400)]), 10), *w, 14, False)   # 엄지
    for x, y in ((372, 236), (312, 214), (252, 200)):
        paint(a, rrect(x, y, x + 74, 380, 36), *w, 14, False)
    paint(a, rrect(176, 30, 254, 330, 39), *w, 14, False)      # 검지
    body = rrect(176, 290, 446, 430, 50)
    paint(a, body, (240, 243, 255), (206, 212, 240), 0, False)
    paint(a, rrect(196, 414, 426, 484, 24), (120, 170, 255), (52, 96, 214))   # 소매



# 설정 화면: 스위치·음량 손잡이·음표·스피커·저장·불러오기·새로 시작
def switch(on):
    def d(a):
        paint(a, rrect(20, 136, 492, 376, 120), *(((150, 240, 130), (38, 176, 84)) if on else ((92, 104, 150), (52, 60, 100))), 14, False)
        paint(a, disc(372 if on else 140, 256, 96), (255, 255, 255), (214, 222, 240), 8, False)
    return d


def knob(a):
    paint(a, disc(256, 256, 190), (255, 255, 255), (206, 216, 240), 26, False)
    paint(a, disc(256, 256, 84), *GOLD, 0, False)


def note(a):
    m = rrect(176, 70, 226, 380, 10) | rrect(390, 40, 440, 340, 10) | poly([(176, 70), (440, 30), (440, 140), (176, 180)]) | disc(152, 386, 78) | disc(366, 346, 78)
    paint(a, soft(m, 4), (150, 220, 255), (52, 116, 230))


def speaker(a):
    paint(a, soft(poly([(50, 180), (140, 180), (270, 70), (270, 442), (140, 332), (50, 332)]), 8), (255, 226, 96), (240, 150, 24))
    for r in (110, 190):
        m = disc(280, 256, r + 24) & ~disc(280, 256, r - 24) & poly([(300, 256), (560, 40), (560, 472)])
        paint(a, soft(m, 4), (255, 255, 255), (214, 222, 240), 12, False)


def save(a):
    paint(a, soft(poly([(50, 50), (390, 50), (462, 122), (462, 462), (50, 462)]), 12), (130, 190, 255), (44, 96, 216))
    paint(a, rrect(140, 50, 350, 190, 14), (240, 244, 252), (190, 200, 224), 8, False)
    paint(a, rrect(280, 72, 324, 166, 8), (52, 96, 200), (52, 96, 200), 0, False)
    paint(a, rrect(116, 270, 396, 450, 18), (255, 250, 236), (232, 220, 196), 8, False)


def loadg(a):
    paint(a, rrect(40, 110, 270, 260, 34) | rrect(40, 150, 472, 440, 34), (255, 214, 90), (226, 140, 24))
    m = poly([(206, 210), (306, 210), (306, 290), (372, 290), (256, 404), (140, 290), (206, 290)])
    paint(a, soft(m, 5), (255, 255, 255), (232, 238, 250), 10, False)


def again(a):
    m = disc(256, 266, 190) & ~disc(256, 266, 104) & ~poly([(256, 266), (300, 20), (512, 20), (512, 200)])
    m = soft(m, 5) | poly([(236, 176), (300, 16), (440, 150)])
    paint(a, soft(m, 4), (255, 150, 140), (214, 44, 60))


def moon(a):
    paint(a, soft(disc(236, 266, 200) & ~disc(340, 196, 168), 6), (214, 226, 255), (120, 146, 236))


def fast(a):   # 배속: 겹친 삼각형 둘
    paint(a, soft(poly([(50, 90), (270, 256), (50, 422)]) | poly([(250, 90), (470, 256), (250, 422)]), 10), (170, 240, 255), (40, 140, 236))


def chev(up):   # 메뉴 크게/작게
    def d(a):
        k = -1 if up else 1
        paint(a, soft(poly([(70, 256 - 110 * k), (256, 256 + 70 * k), (442, 256 - 110 * k), (442, 256 + 10 * k), (256, 256 + 190 * k), (70, 256 + 10 * k)]), 8), (255, 255, 255), (206, 220, 250), 20, False)
    return d


def close(a):
    m = poly([(90, 150), (150, 90), (422, 362), (362, 422)]) | poly([(362, 90), (422, 150), (150, 422), (90, 362)])
    paint(a, soft(m, 8), (255, 255, 255), (206, 220, 250), 20, False)


def buff(a):   # 지원 역할 (별 등급과 헷갈리지 않게 금색 겹화살표)
    for y in (200, 40):
        paint(a, soft(poly([(256, y), (456, y + 170), (456, y + 270), (256, y + 110), (56, y + 270), (56, y + 170)]), 9), *GOLD, 20)


# 메뉴·능력치·재화 아이콘의 밑그림 (그대로 쓰면 단순해 보여서 gen_art.py ICONS2 가 이 위에 질감을 입힘)
WHITE, STEEL, BROWN = ((255, 255, 255), (214, 222, 240)), ((244, 248, 255), (140, 156, 190)), ((206, 140, 88), (124, 72, 44))
RED, BLUE, PURPLE = ((255, 128, 112), (212, 34, 54)), ((130, 196, 255), (32, 92, 206)), ((214, 160, 255), (92, 40, 196))


def rot(m, deg):
    return nd.rotate(m.astype(np.float32), deg, reshape=False, order=1) > 0.5


def ell(cx, cy, rx, ry):
    return mask(lambda d: d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=255))


def blade(a, deg, col=STEEL, hilt=GOLD, grip=BROWN):   # 위를 보는 칼을 deg 만큼 돌림
    paint(a, rot(rrect(234, 372, 278, 478, 16), deg), *grip, 12, False)
    paint(a, rot(poly([(212, 370), (212, 90), (256, 20), (300, 90), (300, 370)]), deg), *col)
    paint(a, rot(rrect(248, 100, 264, 350, 6), deg), col[1], col[1], 0, False)
    paint(a, rot(rrect(150, 348, 362, 398, 22), deg), *hilt, 12)
    paint(a, rot(disc(256, 482, 28), deg), *hilt, 10, False)


def summon(a):   # 소환 — 마법진 위의 반짝임
    paint(a, disc(256, 256, 226), *PURPLE)
    paint(a, disc(256, 256, 176) & ~disc(256, 256, 156), (246, 226, 255), (206, 160, 255), 0, False)
    for i in range(6):
        w = math.radians(30 + i * 60)
        paint(a, disc(256 + 166 * math.cos(w), 256 + 166 * math.sin(w), 22), *GOLD, 7, False)
    paint(a, soft(star(256, 256, 168, 4, 0.3), 4), (255, 252, 214), (255, 200, 64), 12, False)


def gate(a):   # 모험 — 빛나는 문
    arch = rrect(66, 40, 446, 700, 190) & rrect(0, 0, 512, 440, 0)
    paint(a, arch, (206, 214, 234), (104, 114, 150))
    hole = rrect(136, 112, 376, 700, 120) & rrect(0, 0, 512, 440, 0)
    paint(a, hole, (240, 190, 255), (96, 40, 210), 12, False)
    paint(a, soft(star(256, 276, 96, 4, 0.3), 3), (255, 255, 255), (240, 214, 255), 0, False)
    paint(a, rrect(214, 28, 298, 116, 16), *GOLD, 10)
    paint(a, rrect(30, 420, 482, 480, 18), (190, 198, 222), (96, 106, 142), 14, False)


def gear_set(a):   # 장비 — 방패 앞의 칼
    m = soft(poly([(256, 60), (446, 112), (436, 290), (256, 476), (76, 290), (66, 112)]), 14)
    paint(a, m, *BLUE)
    paint(a, m & ~(nd.distance_transform_edt(m) > 34), *GOLD, 0, False)
    blade(a, 0)


def flame(a):   # 스킬 — 불꽃
    o = poly([(270, 18), (330, 120), (424, 210), (452, 330), (400, 440), (256, 490), (112, 440), (60, 330), (92, 220), (142, 160), (176, 230), (216, 150)])
    paint(a, soft(o, 14), (255, 170, 60), (222, 40, 34))
    i = poly([(268, 210), (330, 300), (356, 370), (320, 440), (256, 464), (192, 440), (156, 370), (196, 300), (222, 330)])
    paint(a, soft(i, 10), (255, 250, 170), (255, 190, 50), 0, False)


def helm(a):   # 동료 — 투구
    paint(a, soft(poly([(250, 130), (196, 60), (240, 18), (380, 24), (470, 96), (484, 240), (420, 180), (340, 120)]), 12), *RED)
    m = rrect(90, 90, 422, 640, 160) & rrect(0, 0, 512, 400, 0) | soft(poly([(90, 380), (422, 380), (390, 470), (256, 494), (122, 470)]), 8)
    paint(a, m, *STEEL)
    paint(a, rrect(232, 90, 280, 484, 10) & m, *GOLD, 8, False)
    for s in (0, 1):
        v = soft(poly([(116, 236), (226, 262), (226, 306), (124, 290)]), 5)
        paint(a, v[:, ::-1] if s else v, (40, 34, 66), (24, 20, 44), 6, False)
        for y in (360, 404):
            h = rrect(150, y, 212, y + 20, 10)
            paint(a, h[:, ::-1] if s else h, (70, 78, 112), (54, 60, 92), 0, False)


def paw(a):   # 펫 — 발바닥
    c = ((255, 206, 140), (226, 120, 50))
    for x, y, d in ((104, 236, 24), (196, 126, 8), (316, 126, -8), (408, 236, -24)):
        paint(a, nd.shift(rot(ell(256, 256, 52, 70), d).astype(np.float32), (y - 256, x - 256), order=1) > 0.5, *c)
    paint(a, soft(poly([(256, 236), (350, 300), (408, 392), (372, 464), (300, 452), (256, 440), (212, 452), (140, 464), (104, 392), (162, 300)]), 22), *c)


def crown(a):   # 유물 — 왕관
    paint(a, soft(poly([(70, 400), (40, 150), (160, 260), (256, 70), (352, 260), (472, 150), (442, 400)]), 7), *GOLD)
    paint(a, rrect(66, 380, 446, 460, 26), (255, 236, 150), (226, 130, 24), 12)
    for x, y in ((44, 146), (256, 66), (468, 146)):
        paint(a, disc(x, y, 30), *RED, 10, False)
    paint(a, poly([(256, 240), (306, 300), (256, 366), (206, 300)]), *RED, 9, False)


def tome(a):   # 도감 — 펼친 책
    paint(a, rrect(24, 110, 488, 448, 30), *BLUE)
    for s in (0, 1):
        p = soft(poly([(58, 92), (170, 72), (256, 112), (256, 420), (170, 384), (58, 402)]), 5)
        paint(a, p[:, ::-1] if s else p, (255, 254, 244), (232, 216, 186), 9, False)
        for y in (170, 226, 282):
            k = poly([(96, y), (212, y + 8), (212, y + 26), (96, y + 18)])
            if not s:
                paint(a, k, (190, 170, 150), (190, 170, 150), 0, False)
    paint(a, soft(star(350, 236, 66), 3), *GOLD, 8, False)


def anvil(a):   # 강화 — 모루와 불꽃
    paint(a, soft(poly([(30, 220), (150, 200), (150, 180), (470, 180), (470, 256), (360, 300), (340, 380), (420, 420), (420, 476), (110, 476), (110, 420), (190, 380), (180, 300), (90, 280)]), 7), (206, 216, 238), (84, 96, 132))
    paint(a, soft(star(300, 110, 104, 4, 0.32), 3), (255, 250, 190), (255, 160, 40), 10, False)


def chart(a):   # 도전 — 지도
    for i, (t, b) in enumerate((((255, 240, 204), (232, 196, 136)), ((236, 212, 164), (206, 160, 102)), ((255, 240, 204), (232, 196, 136)))):
        x = 40 + i * 144
        u, v = (0, 44) if i % 2 == 0 else (44, 0)
        paint(a, poly([(x, 80 + u), (x + 144, 80 + v), (x + 144, 400 + v), (x, 400 + u)]), t, b, 14, False)
    for x, y in ((104, 330), (160, 280), (216, 300), (270, 250)):
        paint(a, disc(x, y, 15), (150, 96, 66), (150, 96, 66), 0, False)
    x = poly([(310, 170), (336, 144), (424, 232), (398, 258)]) | poly([(398, 144), (424, 170), (336, 258), (310, 232)])
    paint(a, soft(x, 4), *RED, 8, False)


def trophy(a):   # 업적
    paint(a, (ell(256, 170, 214, 110) & ~ell(256, 170, 166, 66)), *GOLD, 14, False)
    paint(a, rrect(226, 290, 286, 420, 10), *GOLD, 12, False)
    paint(a, soft(poly([(120, 44), (392, 44), (376, 230), (310, 320), (202, 320), (136, 230)]), 12), *GOLD)
    paint(a, rrect(140, 404, 372, 478, 20), (176, 116, 84), (104, 60, 44), 14)
    paint(a, soft(star(256, 168, 74), 3), *WHITE, 7, False)


def gift(a):   # 이벤트
    paint(a, rrect(76, 210, 436, 476, 26), *RED, 14, False)
    paint(a, rrect(48, 150, 464, 246, 24), (255, 150, 134), (226, 52, 68))
    paint(a, rrect(222, 150, 290, 476, 4), *GOLD, 0, False)
    for s in (0, 1):
        b = soft(poly([(256, 150), (112, 150), (90, 70), (150, 34), (226, 70)]), 12) & ~soft(poly([(214, 124), (146, 122), (132, 84), (160, 70), (200, 90)]), 6)
        paint(a, b[:, ::-1] if s else b, *GOLD, 12, False)
    paint(a, rrect(218, 104, 294, 172, 20), *GOLD, 10, False)


def hourglass(a):   # 빠른 사냥 — 날개 달린 모래시계
    for s in (0, 1):
        for i in range(3):
            w = soft(poly([(190, 170 + i * 62), (20 + i * 26, 110 + i * 70), (34 + i * 26, 190 + i * 62), (190, 236 + i * 56)]), 8)
            paint(a, w[:, ::-1] if s else w, *WHITE, 10, False)
    g = soft(poly([(160, 90), (352, 90), (340, 180), (276, 256), (340, 332), (352, 422), (160, 422), (172, 332), (236, 256), (172, 180)]), 8)
    paint(a, g, (230, 246, 255), (160, 206, 244), 14, False)
    paint(a, g & (poly([(150, 150), (362, 150), (256, 262)]) | poly([(150, 424), (362, 424), (330, 366), (256, 320), (182, 366)])), (255, 220, 100), (240, 150, 30), 0, False)
    for y in (44, 408):
        paint(a, rrect(130, y, 382, y + 60, 22), *GOLD, 14)


def lens(a):   # 정보
    paint(a, rot(rrect(224, 330, 288, 506, 26), 45), *BROWN)
    paint(a, disc(206, 206, 176), *GOLD)
    paint(a, disc(206, 206, 122), (226, 246, 255), (120, 186, 240), 8, False)
    paint(a, rot(ell(256, 256, 20, 60), 0) & disc(206, 206, 122) | nd.shift(rot(ell(256, 256, 18, 50), -45).astype(np.float32), (-104, -104), order=1).astype(bool) & disc(206, 206, 108), (255, 255, 255), (255, 255, 255), 0, False)


def attack(a):   # 공격력
    blade(a, -45, ((255, 216, 150), (236, 80, 40)))


def target(a):   # 치명 확률
    for r, k in ((226, RED), (170, WHITE), (114, RED), (56, GOLD)):
        paint(a, disc(256, 256, r), *k, 14 if r == 226 else 0, False)
    paint(a, soft(poly([(256, 256), (400, 86), (426, 112)]) | poly([(388, 60), (470, 30), (482, 42), (452, 124), (404, 132), (380, 108)]), 3), *BLUE, 12, False)


def smash(a):   # 기본 스킬 1 — 강타
    paint(a, soft(star(200, 200, 196, 9, 0.6, -80), 4), (255, 240, 130), (255, 130, 30))
    paint(a, rot(rrect(228, 200, 284, 506, 22), 45), *BROWN)
    paint(a, rot(rrect(116, 70, 396, 236, 34), 45), *STEEL)


def slash(a):   # 기본 스킬 2 — 폭풍 베기
    paint(a, disc(230, 270, 224) & ~disc(170, 330, 214), (220, 255, 255), (40, 160, 240))
    blade(a, -45)


def ward(a):   # 기본 스킬 3 — 수호 결계
    paint(a, disc(256, 256, 232), (190, 236, 255), (70, 150, 240))
    m = soft(poly([(256, 78), (404, 126), (394, 270), (256, 430), (118, 270), (108, 126)]), 12)
    paint(a, m, *GOLD)
    paint(a, soft(star(256, 240, 92, 4, 0.36), 3), *WHITE, 8, False)


def duel(a):   # 레이드 — 엇갈린 칼
    blade(a, 40, STEEL, GOLD, RED)
    blade(a, -40, STEEL, GOLD, RED)


def tower(a):   # 무한의 탑
    paint(a, soft(poly([(150, 190), (362, 190), (392, 476), (120, 476)]), 6), (222, 228, 244), (116, 126, 162))
    top = rrect(112, 120, 400, 214, 12)
    for x in (112, 218, 324):
        top |= rrect(x, 70, x + 76, 160, 10)
    paint(a, top, (236, 240, 252), (140, 150, 186))
    paint(a, rrect(206, 360, 306, 600, 50) & rrect(0, 0, 512, 476, 0), (92, 62, 60), (52, 34, 44), 10, False)
    paint(a, rrect(230, 250, 282, 322, 24), *GOLD, 9, False)
    paint(a, poly([(256, 14), (344, 40), (256, 70)]) | rrect(248, 10, 264, 80, 4), *RED, 10, False)


def compass(a):   # 원정
    paint(a, disc(256, 256, 226), *GOLD)
    paint(a, disc(256, 256, 170), (250, 252, 255), (204, 220, 244), 8, False)
    n = poly([(256, 96), (300, 256), (212, 256)])
    paint(a, rot(n, -35), *RED, 9, False)
    paint(a, rot(n[::-1], -35), *BLUE, 9, False)
    paint(a, disc(256, 256, 26), *GOLD, 8, False)


def gem(a):   # 다이아
    paint(a, poly([(256, 22), (408, 150), (376, 400), (256, 490), (136, 400), (104, 150)]), (196, 246, 255), (36, 150, 240))
    paint(a, poly([(256, 58), (330, 164), (182, 164)]), (255, 255, 255), (222, 250, 255), 0, False)
    paint(a, poly([(182, 172), (330, 172), (308, 372), (256, 442), (204, 372)]), (170, 236, 255), (84, 190, 252), 0, False)
    paint(a, poly([(130, 164), (174, 172), (196, 370), (156, 384)]), (236, 254, 255), (140, 220, 255), 0, False)


def stone(a):   # 승급석 — 금 받침 위의 결정
    paint(a, poly([(256, 14), (346, 110), (326, 380), (186, 380), (166, 110)]), (250, 200, 255), (112, 44, 214))
    paint(a, poly([(256, 50), (292, 130), (280, 370), (232, 370), (220, 130)]), (255, 240, 255), (190, 130, 250), 0, False)
    for x, d in ((128, 22), (384, -22)):
        k = nd.shift(rot(poly([(256, 150), (292, 200), (284, 350), (228, 350), (220, 200)]), d).astype(np.float32), (60, x - 256), order=1) > 0.5
        paint(a, k, (236, 180, 255), (120, 50, 214), 12, False)
    paint(a, soft(poly([(76, 372), (436, 372), (392, 484), (120, 484)]), 9), *GOLD)


def chest_body(a, y):   # 상자 몸통 (윗선 y)
    paint(a, soft(rrect(40, y, 472, y + 204, 26), 4), *BROWN, gloss=False)
    for x in (84, 384):
        paint(a, rrect(x, y, x + 44, y + 204, 6), *GOLD, 8, False)
    paint(a, rrect(30, y - 12, 482, y + 30, 14), *GOLD, 12, False)
    paint(a, rrect(212, y - 24, 300, y + 84, 20), (255, 240, 170), (236, 150, 36), 12)
    paint(a, disc(256, y + 22, 15) | rrect(249, y + 22, 263, y + 60, 4), INK, INK, 0, False)


def chest(a):   # 보물 상자
    paint(a, rrect(40, 76, 472, 460, 120) & rrect(0, 0, 512, 240, 0), (226, 156, 98), (146, 86, 52))
    for x in (84, 384):
        paint(a, rrect(x, 78, x + 44, 240, 6), *GOLD, 8, False)
    chest_body(a, 236)


def chest_open(a):
    paint(a, soft(poly([(74, 40), (438, 40), (474, 250), (38, 250)]), 14), (206, 140, 88), (124, 72, 44), gloss=False)
    paint(a, soft(poly([(108, 78), (404, 78), (430, 250), (82, 250)]), 10), (96, 54, 46), (60, 34, 36), 6, False)
    for x, y in ((130, 238), (382, 238), (190, 206), (322, 206), (256, 184), (160, 262), (256, 244), (352, 262)):
        paint(a, disc(x, y, 50), *GOLD, 9, False)
        paint(a, disc(x, y, 28), (250, 190, 50), (255, 226, 120), 0, False)
    chest_body(a, 272)


LUX = np.array((-0.52, -0.62, 0.59))   # 빛은 왼쪽 위에서 (x, y, 보는 쪽)
AURUM = ((96, 48, 12), (180, 108, 22), (238, 180, 44), (255, 222, 98), (255, 252, 214))   # 어두움 → 밝음
SILVER = ((52, 58, 88), (112, 124, 160), (176, 190, 218), (226, 234, 250), (255, 255, 255))
EMERALD = ((2, 92, 62), (8, 152, 84), (36, 212, 112), (124, 250, 164), (232, 255, 236))


def relief(img, m, ramp, w, ink=0, cut=False):   # 모양 m 을 가장자리 폭 w 만큼 솟은 금속(cut: 깎은 보석)으로 칠함
    if ink:
        img[nd.binary_dilation(m, iterations=ink)] = (*INK, 255)
    t = np.clip(nd.distance_transform_edt(m) / w, 0, 1)
    h = w * 0.75 * t if cut else w * np.sqrt(1 - (1 - t) ** 2)
    gy, gx = np.gradient(nd.gaussian_filter(h, 2 if cut else 4))
    lit = (LUX[2] - gx * LUX[0] - gy * LUX[1]) / np.sqrt(1 + gx * gx + gy * gy)
    ys = np.where(m.any(axis=1))[0]
    lit = lit + 0.12 - 0.24 * np.clip((np.arange(N) - ys[0]) / (ys[-1] - ys[0]), 0, 1)[:, None]   # 위가 밝고 아래가 어두움
    fill = np.dstack([np.interp(lit, (-0.1, 0.25, 0.55, 0.8, 1.0), [c[i] for c in ramp]) for i in range(3)])
    img[m] = np.dstack([fill, np.full((N, N), 255)])[m]


def got(a):   # 받음 — 금테 두른 에메랄드 체크
    line = [(100, 262), (208, 374), (412, 134)]

    def stroke(w):
        return mask(lambda d: (d.line(line, fill=255, width=w, joint="curve"), [d.ellipse((x - w / 2, y - w / 2, x + w / 2, y + w / 2), fill=255) for x, y in (line[0], line[2])]))
    relief(a, stroke(154), AURUM, 24, 14)
    relief(a, stroke(102), EMERALD, 51, 5, True)
    for x, y, r in ((386, 142, 30), (108, 250, 20)):   # 반짝임
        paint(a, star(x, y, r, 4, 0.3), (255, 255, 255), (255, 255, 255), 0, False)


def lock(a):   # 잠김 — 은 고리가 달린 금 자물쇠
    relief(a, (disc(256, 176, 128) | rrect(128, 176, 384, 300, 0)) & ~(disc(256, 176, 70) | rrect(186, 176, 326, 300, 0)), SILVER, 29, 14)
    body = soft(rrect(74, 214, 438, 440, 40) | poly([(74, 390), (438, 390), (420, 462), (256, 498), (92, 462)]), 10)
    relief(a, body, AURUM, 30, 14)
    face = nd.binary_erosion(body, iterations=40)
    relief(a, face, AURUM, 16, 5)
    x, y = np.meshgrid(np.arange(N), np.arange(N))
    for lo, hi, k in ((318, 372, 0.34), (388, 404, 0.26)):   # 비스듬히 지나가는 윤기
        g = nd.binary_erosion(face, iterations=14) & (x + y * 0.6 > lo) & (x + y * 0.6 < hi)
        a[g, :3] = a[g, :3] * (1 - k) + 255 * k
    for x0 in (100, 412):   # 모서리 못
        relief(a, disc(x0, 240, 11), SILVER, 11, 4)
    paint(a, disc(256, 326, 40) | poly([(238, 330), (274, 330), (292, 416), (220, 416)]), INK, INK, 0, False)


NEW = {"chest": chest, "chest_open": chest_open, "tab_소환": summon, "tab_던전": gate, "sys_0": gear_set, "sys_1": flame, "sys_2": helm, "sys_3": paw, "sys_4": crown, "tab_도감": tome, "tab_강화": anvil, "tab_콘텐츠": chart, "tab_업적": trophy, "tab_이벤트": gift, "tab_사냥": hourglass, "tab_정보": lens,
    "stat_0": attack, "stat_2": target, "skill_0": smash, "skill_1": slash, "skill_2": ward, "ct_raid": duel, "ct_tower": tower, "ct_expe": compass, "cur_gem": gem, "cur_stone": stone}


SYMBOLS = {"role_buff": buff, "ui_up": chev(True), "ui_down": chev(False), "ui_close": close, "ui_ok": got, "ui_lock": lock, "moon": moon, "fast": fast, "switch_on": switch(True), "switch_off": switch(False), "knob": knob, "set_note": note, "set_speaker": speaker, "set_save": save, "set_load": loadg, "set_new": again, "hand": hand, "tab_상점": shop, "tab_더보기": more, "ev_wheel": wheel, "ev_dice": dice, "ev_bingo": bingo, "mat_3": bone, "rune": rune, "frag": frag, "coin_raid": coin_raid, "coin_exp": coin_exp, "coin_guild": coin_guild, "role_0": shield, "role_1": sword, "role_2": cross, "role_3": support, "mat_0": ore, "mat_1": book, "mat_2": soul, "mat_4": jewel, "cur_gold": coin, "stat_1": heart, "stat_3": burst, "tab_설정": gear, "tab_성장": arrow, "tab_특성": bolt, "tab_일일": calendar, "tab_패스": ticket, "cos_wings": wings, "tab_우편": mail, "check_off": check_off, "check_on": check_on, **NEW}


if __name__ == "__main__":
    import sys
    from gen_art import ICONS2   # 이 이름들은 여기 기호를 밑그림으로 다시 칠한 그림을 씀 (gen_art.py 아이콘2 → cut_art.py)
    for name, fn in SYMBOLS.items():
        if name not in sys.argv[1:] if len(sys.argv) > 1 else name in ICONS2:   # 이름을 주면 그것만
            continue
        a = np.zeros((N, N, 4), np.uint8)
        a[..., :3] = INK                                  # 투명한 곳도 외곽선 색 (줄일 때 흰 번짐 방지)
        fn(a)
        px = {"cos_wings": 190, "chest": 180, "chest_open": 154}.get(name, 128)
        im = Image.fromarray(a, "RGBA").resize((px, px), Image.LANCZOS)
        if name.startswith("switch"):   # 위아래 빈 곳을 잘라 2:1 로
            im = im.crop((0, px // 4, px, px * 3 // 4))
        if name.startswith("chest"):
            im = im.crop((0, (px - 140) // 2, px, (px + 140) // 2))
        assert np.asarray(im)[..., 3].mean() > 30, name   # 빈 그림이 아닌지
        im.save(f"assets/art/{name}.png", optimize=True)
    print("ok", len(SYMBOLS))
