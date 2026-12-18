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
