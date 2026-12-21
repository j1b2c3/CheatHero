# Added: 탭 아이콘 생성기 — python tools/gen_icons.py → assets/icons/tab_<탭이름>.png (12x12 도트를 2배 확대한 24x24). 그림이 생기면 PNG 만 교체.
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icons")
os.makedirs(OUT, exist_ok=True)
G, Y, W, R, B, P, K, O = (255, 215, 64), (255, 240, 130), (240, 240, 240), (230, 80, 80), (90, 170, 255), (190, 110, 240), (60, 60, 70), (240, 150, 60)


def icon(name, f):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "tab_%s.png" % name))


def star(d, c=Y):   # 소환: 별
    d.polygon([(6, 0), (7, 4), (11, 4), (8, 7), (9, 11), (6, 9), (3, 11), (4, 7), (1, 4), (5, 4)], fill=c)


ICONS = {
    "소환": star,
    "성장": lambda d: (d.polygon([(6, 0), (11, 6), (8, 6), (8, 11), (4, 11), (4, 6), (1, 6)], fill=(90, 220, 110))),
    "상점": lambda d: (d.rectangle([2, 4, 9, 10], fill=O), d.arc([3, 0, 8, 6], 180, 360, fill=W), d.rectangle([5, 6, 6, 7], fill=Y)),
    "특성": lambda d: (d.rectangle([2, 1, 9, 10], fill=B), d.rectangle([3, 2, 4, 9], fill=W), d.line([5, 4, 8, 4], fill=W), d.line([5, 6, 8, 6], fill=W)),
    "치트": lambda d: d.polygon([(7, 0), (2, 6), (5, 6), (4, 11), (10, 4), (6, 4)], fill=Y),
    "일일": lambda d: (d.rectangle([1, 2, 10, 10], fill=W), d.rectangle([1, 2, 10, 4], fill=R), d.rectangle([3, 6, 4, 7], fill=K), d.rectangle([7, 6, 8, 7], fill=K)),
    "업적": lambda d: (d.rectangle([3, 0, 8, 5], fill=G), d.rectangle([5, 5, 6, 8], fill=G), d.rectangle([3, 9, 8, 10], fill=O)),
    "리그": lambda d: (d.rectangle([1, 6, 3, 10], fill=B), d.rectangle([4, 3, 7, 10], fill=G), d.rectangle([8, 7, 10, 10], fill=O)),
    "패스": lambda d: (d.rectangle([1, 3, 10, 9], fill=P), d.ellipse([4, 4, 7, 8], fill=Y)),
    "콘텐츠": lambda d: (d.rectangle([2, 1, 9, 10], fill=K, outline=W), d.rectangle([5, 5, 6, 10], fill=W)),
    "도감": lambda d: (d.rectangle([1, 1, 5, 10], fill=R), d.rectangle([6, 1, 10, 10], fill=B)),
    "정보": lambda d: (d.ellipse([0, 0, 11, 11], fill=B), d.rectangle([5, 5, 6, 9], fill=W), d.rectangle([5, 2, 6, 3], fill=W)),
    "보유": lambda d: (d.rectangle([1, 4, 10, 10], fill=O), d.rectangle([1, 2, 10, 4], fill=G), d.rectangle([5, 5, 6, 7], fill=K)),
    "리포트": lambda d: (d.rectangle([2, 0, 9, 11], fill=W), d.line([4, 3, 7, 3], fill=K), d.line([4, 5, 7, 5], fill=K), d.line([4, 7, 7, 7], fill=K)),
    "설정": lambda d: (d.ellipse([1, 1, 10, 10], fill=(150, 150, 160)), d.ellipse([4, 4, 7, 7], fill=K)),
    "던전": lambda d: (d.rectangle([2, 1, 9, 11], fill=K, outline=(150, 100, 60)), d.rectangle([4, 4, 7, 11], fill=(20, 20, 30)), d.rectangle([6, 7, 6, 7], fill=Y)),
    "강화": lambda d: (d.rectangle([1, 1, 7, 4], fill=(170, 170, 180)), d.rectangle([4, 4, 5, 10], fill=(150, 100, 60))),
    "옵션": lambda d: (d.line([1, 3, 10, 3], fill=W), d.line([1, 8, 10, 8], fill=W), d.rectangle([3, 2, 4, 4], fill=Y), d.rectangle([7, 7, 8, 9], fill=Y)),
    "훈련소": lambda d: d.rectangle([2, 4, 9, 7], fill=(170, 170, 180)),
    "이벤트": lambda d: (d.rectangle([1, 4, 10, 10], fill=R), d.rectangle([1, 3, 10, 5], fill=(250, 110, 110)), d.rectangle([5, 3, 6, 10], fill=Y), d.line([3, 1, 5, 3], fill=Y), d.line([8, 1, 6, 3], fill=Y)),   # Added: G-4 선물 상자
    "길드": lambda d: (d.rectangle([2, 0, 2, 11], fill=(150, 100, 60)), d.polygon([(3, 1), (10, 1), (8, 4), (10, 7), (3, 7)], fill=B), d.rectangle([5, 3, 6, 5], fill=Y)),   # Added: G-15 깃발 (더보기 칸에 아이콘이 없었음)
}
for n, f in ICONS.items():
    icon(n, f)

# Added: 시스템 아이콘 5종 (sys_0 장비 · 1 스킬 · 2 동료 · 3 펫 · 4 유물) — 순서는 PlayerGame.SYSTEM_NAMES
def sysicon(i, f):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "sys_%d.png" % i))


SYS = [
    lambda d: (d.polygon([(9, 0), (11, 2), (4, 9), (2, 7)], fill=(200, 210, 225)), d.rectangle([1, 8, 4, 9], fill=O), d.rectangle([0, 10, 2, 11], fill=(150, 100, 60))),   # 검
    lambda d: (d.polygon([(6, 0), (10, 5), (8, 11), (4, 11), (2, 5)], fill=(255, 120, 40)), d.polygon([(6, 4), (8, 8), (6, 11), (4, 8)], fill=Y)),   # 불꽃
    lambda d: (d.ellipse([2, 1, 9, 8], fill=(250, 210, 170)), d.rectangle([4, 4, 4, 5], fill=K), d.rectangle([7, 4, 7, 5], fill=K), d.rectangle([2, 0, 9, 2], fill=(120, 70, 40)), d.rectangle([3, 9, 8, 11], fill=B)),   # 얼굴
    lambda d: (d.ellipse([3, 6, 8, 11], fill=(230, 170, 120)), d.ellipse([0, 3, 2, 5], fill=(230, 170, 120)), d.ellipse([3, 0, 5, 2], fill=(230, 170, 120)), d.ellipse([6, 0, 8, 2], fill=(230, 170, 120)), d.ellipse([9, 3, 11, 5], fill=(230, 170, 120))),   # 발바닥
    lambda d: (d.polygon([(0, 3), (3, 6), (6, 0), (9, 6), (12, 3), (11, 10), (1, 10)], fill=G), d.rectangle([5, 7, 6, 8], fill=R)),   # 왕관
]
for i, f in enumerate(SYS):
    sysicon(i, f)
# Added: 재화 아이콘 (cur_gold 골드 · cur_gem 다이아 · cur_stone 승급석 · cur_won V₩)
CUR = {
    "gold": lambda d: (d.ellipse([1, 1, 10, 10], fill=G, outline=O), d.rectangle([5, 3, 6, 8], fill=O)),
    "gem": lambda d: (d.polygon([(3, 1), (8, 1), (11, 5), (6, 11), (1, 5)], fill=(90, 200, 255)), d.polygon([(3, 1), (5, 5), (1, 5)], fill=W)),
    "stone": lambda d: (d.polygon([(2, 4), (6, 0), (10, 4), (9, 10), (3, 10)], fill=(170, 120, 230)), d.rectangle([5, 3, 6, 5], fill=W)),
    "won": lambda d: (d.ellipse([1, 1, 10, 10], fill=(90, 210, 120)), d.line([3, 4, 8, 4], fill=W), d.line([3, 7, 8, 7], fill=W), d.line([4, 3, 4, 8], fill=W)),
}
for n, f in CUR.items():
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "cur_%s.png" % n))
print(len(ICONS), "tab icons,", len(SYS), "system icons")


# Added: 개별 아이템 임시 그림 20종 — item_<시스템>_<종류>.png (장비 0 · 동료 2 · 펫 3 · 유물 4, 종류 0~4 = roster csv variant 1~5). 등급 색은 게임에서 카드 색으로
def itemicon(s, v, f):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "item_%d_%d.png" % (s, v)))


ST, WD, SK, HR = (200, 210, 225), (150, 100, 60), (250, 210, 170), (120, 70, 40)
FUR, FUR2 = (230, 150, 70), (200, 200, 210)


def face(d, hair, body):   # 동료 공통: 머리·얼굴·몸
    d.rectangle([3, 0, 8, 2], fill=hair)
    d.rectangle([3, 2, 8, 6], fill=SK)
    d.point([(4, 4), (7, 4)], fill=K)
    d.rectangle([2, 7, 9, 11], fill=body)


ITEMS = {
    (0, 0): lambda d: (d.rectangle([5, 0, 6, 8], fill=ST), d.rectangle([2, 8, 9, 9], fill=O), d.rectangle([5, 10, 6, 11], fill=WD)),   # 대검
    (0, 1): lambda d: (d.rectangle([5, 1, 6, 11], fill=WD), d.polygon([(6, 1), (11, 0), (11, 6), (6, 5)], fill=ST)),   # 도끼
    (0, 2): lambda d: (d.line([1, 11, 9, 3], fill=WD, width=1), d.polygon([(8, 0), (11, 0), (11, 3), (9, 4), (7, 2)], fill=ST)),   # 창
    (0, 3): lambda d: (d.arc([1, 0, 9, 11], 270, 90, fill=WD), d.line([5, 0, 5, 11], fill=W)),   # 활
    (0, 4): lambda d: (d.rectangle([5, 3, 6, 11], fill=WD), d.ellipse([3, 0, 8, 4], fill=P)),   # 지팡이
    (2, 0): lambda d: (face(d, HR, (90, 120, 200)), d.rectangle([10, 3, 10, 10], fill=ST)),   # 검사
    (2, 1): lambda d: (face(d, (90, 60, 30), (70, 150, 80)), d.arc([8, 3, 12, 11], 270, 90, fill=WD)),   # 궁수
    (2, 2): lambda d: (d.polygon([(2, 3), (6, 0), (10, 3)], fill=P), face(d, P, P)),   # 마법사
    (2, 3): lambda d: (face(d, Y, W), d.rectangle([5, 8, 6, 11], fill=Y), d.rectangle([4, 9, 7, 9], fill=Y)),   # 성직자
    (2, 4): lambda d: (face(d, (60, 60, 70), (170, 170, 180)), d.line([10, 0, 10, 11], fill=WD), d.point([(10, 0)], fill=ST)),   # 창기사
    (3, 0): lambda d: (d.polygon([(1, 1), (3, 4), (8, 4), (10, 1), (10, 8), (6, 10), (1, 8)], fill=FUR), d.point([(4, 6), (7, 6)], fill=K)),   # 여우
    (3, 1): lambda d: (d.ellipse([1, 1, 10, 11], fill=(150, 110, 70)), d.ellipse([2, 3, 5, 6], fill=W), d.ellipse([6, 3, 9, 6], fill=W), d.point([(3, 4), (7, 4)], fill=K), d.point([(5, 7)], fill=O)),   # 부엉이
    (3, 2): lambda d: (d.polygon([(1, 0), (3, 3), (8, 3), (10, 0), (10, 8), (5, 11), (1, 8)], fill=FUR2), d.point([(4, 5), (7, 5)], fill=K)),   # 늑대
    (3, 3): lambda d: (d.ellipse([2, 3, 10, 11], fill=(90, 190, 110)), d.polygon([(0, 2), (3, 5), (1, 7)], fill=(60, 150, 80)), d.point([(5, 6), (8, 6)], fill=K), d.polygon([(4, 3), (5, 0), (6, 3)], fill=Y)),   # 드래곤 새끼
    (3, 4): lambda d: (d.polygon([(1, 1), (3, 4), (8, 4), (10, 1), (10, 10), (1, 10)], fill=(120, 120, 130)), d.point([(4, 6), (7, 6)], fill=Y)),   # 고양이
    (4, 0): lambda d: (d.ellipse([2, 4, 9, 11], outline=G), d.ellipse([4, 1, 7, 4], fill=B)),   # 반지
    (4, 1): lambda d: (d.polygon([(0, 3), (3, 6), (6, 0), (9, 6), (12, 3), (11, 10), (1, 10)], fill=G), d.point([(6, 7)], fill=R)),   # 왕관
    (4, 2): lambda d: (d.polygon([(1, 0), (10, 0), (8, 5), (3, 5)], fill=G), d.rectangle([5, 5, 6, 9], fill=G), d.rectangle([3, 10, 8, 11], fill=G), d.rectangle([3, 1, 8, 2], fill=R)),   # 성배
    (4, 3): lambda d: (d.ellipse([1, 1, 10, 10], fill=G), d.ellipse([2, 2, 9, 9], fill=W), d.polygon([(5, 2), (7, 6), (5, 9), (4, 6)], fill=R)),   # 나침반
    (4, 4): lambda d: (d.rectangle([2, 0, 9, 1], fill=WD), d.rectangle([2, 10, 9, 11], fill=WD), d.polygon([(3, 2), (8, 2), (6, 6), (8, 9), (3, 9), (5, 6)], fill=Y)),   # 모래시계
}
for (s, v), f in ITEMS.items():
    pass   # Modified: 예전 아이템 그림(item_<s>_<v>.png)은 쓰지 않아 삭제함 (사용자 확인)
    # Removed: itemicon(s, v, f)


# Added: 등급 단계별 아이템 그림 — item_<시스템>_<종류>_t<단계>.png (14x14 → 28x28). 단계 = 등급 // 3 (0 기본 · 1 초록 테두리 · 2 파랑 테두리
#   · 3 금 테두리+반짝임 · 4 무지개 테두리+후광+반짝임). 같은 종류라도 등급이 오를수록 화려해 보이게.
# Removed: TIER_EDGE = [None, (176, 110, 60), (200, 210, 225), (255, 210, 60), None]
TIER_EDGE = [None, (90, 225, 110), (90, 175, 255), (255, 210, 60), None]   # Modified: 청동·은은 작게 보면 나무색·흰색과 헷갈려 초록·파랑 (흔한 희귀도 색)
RAINBOW = [(255, 90, 90), (255, 180, 60), (255, 240, 90), (90, 220, 120), (90, 170, 255), (190, 110, 240)]


# Added: 같은 단계 안에서도 등급마다 색이 다르게 — 변형 0 기본, 1·2 는 주 색을 바꿈 (피부·검정·흰색·나무는 유지)
import colorsys
KEEP = {SK, K, W, WD}
METAL = [ST, (255, 200, 90), (190, 140, 255)]   # 장비 쇠: 강철 · 황금 · 미스릴
def recolor(base, s, var):
    if var == 0:
        return base
    px = base.load()
    for y in range(base.height):
        for x in range(base.width):
            r, g, b, a = px[x, y]
            if a == 0 or (r, g, b) in KEEP:
                continue
            if s == 0 and (r, g, b) == ST:
                px[x, y] = METAL[var] + (a,)
                continue
            h, l, sat = colorsys.rgb_to_hls(r / 255.0, g / 255.0, b / 255.0)
            if sat < 0.2:
                continue
            h = (h + (0.33 if var == 1 else 0.66)) % 1.0
            nr, ng, nb = colorsys.hls_to_rgb(h, l, sat)
            px[x, y] = (int(nr * 255), int(ng * 255), int(nb * 255), a)
    return base


def tiericon(s, v, f, t, var=0, name=None):   # Modified: var = 등급 색 변형, name = 저장 이름
    base = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(base))
    base = recolor(base, s, var)   # Added
    im = Image.new("RGBA", (14, 14), (0, 0, 0, 0))
    if t == 4:   # 후광: 옅은 분홍 원
        ImageDraw.Draw(im).ellipse([0, 0, 13, 13], fill=(255, 150, 220, 70))
    if t >= 1:   # 테두리: 그림 바깥 1칸
        bp = base.load()
        d = ImageDraw.Draw(im)
        for y in range(-1, 13):
            for x in range(-1, 13):
                inside = 0 <= x < 12 and 0 <= y < 12 and bp[x, y][3] > 0
                if inside:
                    continue
                near = any(0 <= x + dx < 12 and 0 <= y + dy < 12 and bp[x + dx, y + dy][3] > 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if near:
                    c = RAINBOW[(x + y) % len(RAINBOW)] if t == 4 else TIER_EDGE[t]
                    d.point((x + 1, y + 1), fill=c + (255,))
    im.alpha_composite(base, (1, 1))
    if t >= 3 and s in (2, 3):   # Added: 진화 왕관 — 금 단계부터 동료·펫 머리 위 (무지개 단계는 보석 박힘)
        bb = im.getbbox()
        if bb:
            cx = (bb[0] + bb[2]) // 2
            top = bb[1] + 1 if s == 2 else max(bb[1] - 2, 0)   # 동료는 그림이 꽉 차서 머리카락 위에 씌움
            d = ImageDraw.Draw(im)
            gold = (255, 215, 70, 255)
            if t == 4:   # Added: 무지개 테두리 위에서도 보이게 어두운 외곽선 먼저
                ink = (40, 25, 10, 255)
                for x in range(cx - 3, cx + 4):
                    for y in range(top - 1, top + 3):
                        if 0 <= x < im.width and 0 <= y < im.height:
                            d.point((x, y), fill=ink)
            for x in range(cx - 2, cx + 3):
                d.point((x, top + 1), fill=gold)
            for x in (cx - 2, cx, cx + 2):
                d.point((x, top), fill=gold)
            if t == 4:
                d.point((cx, top + 1), fill=(255, 70, 120, 255))
    if (s, v) == (3, 3):   # Added: 보스 피해 펫 표시 — 오른쪽 아래 작은 빨간 칼 (어두운 바탕)
        d = ImageDraw.Draw(im)
        for (x, y) in ((13, 9), (12, 10), (11, 11), (10, 12), (9, 13), (13, 10), (12, 11), (11, 12), (10, 13)):
            d.point((x, y), fill=(40, 10, 10, 255))
        for (x, y) in ((12, 10), (11, 11), (10, 12)):
            d.point((x, y), fill=(240, 60, 50, 255))
        d.point((13, 9), fill=(255, 255, 255, 255))
        d.point((10, 11), fill=(255, 200, 60, 255))
        d.point((11, 12), fill=(255, 200, 60, 255))
    if t >= 3:   # 반짝임: 모서리 별 점
        d = ImageDraw.Draw(im)
        for (x, y) in ((0, 0), (13, 1), (12, 13)) if t == 4 else ((13, 0), (0, 12)):
            d.point((x, y), fill=(255, 255, 255, 255))
    im.resize((28, 28), Image.NEAREST).save(os.path.join(OUT, name or "item_%d_%d_t%d.png" % (s, v, t)))   # Modified: 이름 지정 가능


for (s, v), f in ITEMS.items():
    # Removed: 예전 단계 그림 item_<s>_<v>_t<n>.png 은 쓰지 않아 삭제함 (사용자 확인)
    # for t in range(5):
    #     tiericon(s, v, f, t)
    for k in range(15):   # Added: 등급별 그림 item_<시스템>_<종류>_g<등급>.png (단계 = k // 3, 색 변형 = k % 3)
        tiericon(s, v, f, min(k // 3, 4), k % 3, "item_%d_%d_g%d.png" % (s, v, k))


# Added: 던전 아이콘 5종 — dg_<번호>.png (12x12 → 36x36). 순서는 Dungeons.NAMES (골드 · 강화 · 스탯 · 펫 둥지 · 유물 지하묘지)
DG = [
    lambda d: (d.ellipse([0, 6, 6, 11], fill=G, outline=O), d.ellipse([5, 6, 11, 11], fill=G, outline=O), d.ellipse([2, 2, 9, 8], fill=G, outline=O), d.rectangle([5, 4, 6, 6], fill=O)),   # 금화 더미
    lambda d: (d.rectangle([1, 3, 10, 6], fill=(150, 150, 165)), d.polygon([(0, 3), (3, 3), (3, 5)], fill=(150, 150, 165)), d.rectangle([4, 7, 7, 9], fill=(110, 110, 125)), d.rectangle([2, 10, 9, 11], fill=(90, 90, 105)), d.point([(8, 1), (10, 0), (6, 0)], fill=Y)),   # 모루 + 불꽃
    lambda d: (d.rectangle([5, 0, 6, 2], fill=(150, 100, 60)), d.rectangle([4, 2, 7, 3], fill=W), d.ellipse([1, 3, 10, 11], fill=R, outline=W), d.rectangle([3, 5, 4, 6], fill=W)),   # 힘의 물약
    lambda d: (d.rectangle([0, 8, 11, 11], fill=(150, 100, 60)), d.line([0, 8, 11, 8], fill=(190, 140, 80)), d.ellipse([3, 2, 8, 9], fill=(250, 240, 220), outline=(200, 180, 150)), d.point([(5, 4), (6, 6)], fill=(90, 190, 110))),   # 둥지 속 알
    lambda d: (d.polygon([(4, 0), (7, 0), (10, 3), (8, 11), (3, 11), (1, 3)], fill=(110, 80, 60), outline=K), d.rectangle([5, 2, 6, 8], fill=G), d.rectangle([3, 4, 8, 5], fill=G)),   # 관
]
for i, f in enumerate(DG):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((36, 36), Image.NEAREST).save(os.path.join(OUT, "dg_%d.png" % i))


# Added: 액티브 스킬 아이콘 3종 — skill_<번호>.png (12x12 → 24x24). 순서는 PlayerGame.SKILLS (강타 · 폭풍 베기 · 수호 결계)
SKILL = [
    lambda d: (d.rectangle([1, 1, 7, 5], fill=(170, 170, 185)), d.rectangle([1, 1, 7, 1], fill=W), d.rectangle([4, 5, 5, 11], fill=(150, 100, 60)), d.point([(9, 2), (10, 4), (9, 6)], fill=Y)),   # 망치 + 충격
    # Removed: 회오리 + 검 (작게 보면 숫자 2처럼 보임)
    lambda d: (d.line([0, 2, 4, 2], fill=(140, 220, 255)), d.line([0, 5, 3, 5], fill=(140, 220, 255)), d.line([0, 8, 2, 8], fill=(140, 220, 255)), d.polygon([(11, 0), (11, 2), (6, 7), (5, 6), (10, 0)], fill=(220, 230, 245)), d.line([3, 6, 6, 9], fill=O), d.line([3, 9, 4, 8], fill=(150, 100, 60)), d.point([(2, 10)], fill=(150, 100, 60))),   # Modified: 바람 줄기 + 휘두르는 검
    lambda d: (d.polygon([(1, 1), (10, 1), (10, 6), (6, 11), (5, 11), (1, 6)], fill=(90, 170, 255), outline=W), d.rectangle([5, 3, 6, 8], fill=Y), d.rectangle([3, 4, 8, 5], fill=Y)),   # 방패
]
for i, f in enumerate(SKILL):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "skill_%d.png" % i))


# Added: 콘텐츠 아이콘 — ct_raid.png (교차한 두 검) · ct_tower.png (탑) · ct_expe.png (원정 곡괭이). 12x12 → 24x24
CT = {
    "raid": lambda d: (d.line([1, 1, 9, 9], fill=(220, 230, 245), width=2), d.line([10, 1, 2, 9], fill=(220, 230, 245), width=2), d.line([1, 8, 3, 10], fill=O), d.line([10, 8, 8, 10], fill=O), d.point([(0, 11), (11, 11)], fill=(150, 100, 60))),
    "expe": lambda d: (d.line([1, 11, 7, 5], fill=(170, 115, 65), width=2), d.polygon([(2, 2), (6, 0), (11, 1), (11, 3), (7, 2), (3, 4)], fill=(200, 210, 225)), d.rectangle([6, 2, 8, 5], fill=(110, 110, 125)), d.rectangle([9, 8, 11, 10], fill=(90, 200, 255))),   # Added: 원정 곡괭이 + 광석
    "tower": lambda d: (d.rectangle([3, 3, 8, 11], fill=(150, 150, 170)), d.rectangle([2, 1, 9, 3], fill=(170, 170, 190)), d.point([(2, 0), (4, 0), (7, 0), (9, 0)], fill=(170, 170, 190)), d.rectangle([5, 8, 6, 11], fill=K), d.point([(5, 5), (6, 5)], fill=Y), d.point([(6, 0)], fill=R)),
}
for n, f in CT.items():
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "ct_%s.png" % n))


# Added: 능력치 아이콘 4종 — stat_<번호>.png (12x12 → 24x24). 순서는 성장 화면 (공격력 · 체력 · 치명 확률 · 치명 피해)
STAT = [
    lambda d: (d.polygon([(9, 0), (11, 2), (4, 9), (2, 7)], fill=(220, 230, 245)), d.rectangle([1, 8, 4, 9], fill=O), d.rectangle([0, 10, 2, 11], fill=(150, 100, 60))),   # 검
    lambda d: (d.ellipse([0, 1, 6, 7], fill=R), d.ellipse([5, 1, 11, 7], fill=R), d.polygon([(0, 5), (11, 5), (6, 11), (5, 11)], fill=R), d.point([(3, 3)], fill=W)),   # 하트
    lambda d: (d.ellipse([1, 1, 10, 10], outline=Y), d.ellipse([4, 4, 7, 7], fill=R), d.line([5, 0, 5, 2], fill=Y), d.line([5, 9, 5, 11], fill=Y), d.line([0, 5, 2, 5], fill=Y), d.line([9, 5, 11, 5], fill=Y)),   # 과녁
    lambda d: (d.polygon([(6, 0), (7, 4), (11, 3), (8, 6), (11, 9), (7, 8), (6, 11), (5, 8), (1, 9), (4, 6), (1, 3), (5, 4)], fill=(255, 140, 60)), d.ellipse([4, 4, 7, 7], fill=Y)),   # 폭발
]
for i, f in enumerate(STAT):
    im = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    f(ImageDraw.Draw(im))
    im.resize((24, 24), Image.NEAREST).save(os.path.join(OUT, "stat_%d.png" % i))
