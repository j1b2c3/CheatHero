# Added: 장비·유물 도감 픽셀아트 — python tools/gen_codex_icons.py → assets/codex/<id>.png (16x16 도트를 2배 확대한 32x32).
# data/codex_items.csv 의 shape(모양) + 등급 재질 색(금속) + 효과 색(보석) + 등급 테두리. 아이템을 CSV 에 추가하면 다시 실행.
import csv, os
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "codex")
os.makedirs(OUT, exist_ok=True)

# 등급별 금속 [어두움, 기본, 밝음] · 테두리
METAL = {
    "N": [(90, 70, 55), (140, 115, 90), (185, 165, 140)],
    "R": [(80, 95, 120), (150, 170, 200), (220, 230, 245)],
    "SR": [(95, 70, 140), (170, 140, 220), (230, 215, 255)],
    "SSR": [(150, 100, 20), (240, 190, 50), (255, 245, 170)],
    "UR": [(130, 25, 35), (225, 70, 70), (255, 190, 170)],
    "EX": [(20, 110, 120), (70, 230, 210), (220, 255, 250)],
}
FRAME = {"N": (110, 110, 120), "R": (70, 140, 255), "SR": (170, 100, 240), "SSR": (255, 200, 60), "UR": (255, 80, 80), "EX": (90, 255, 225)}
GEM = [(255, 70, 60), (90, 220, 90), (255, 150, 40), (255, 230, 60), (200, 90, 255), (80, 170, 255)]   # 효과: 공격·체력·치명·골드·보스·오프라인
WOOD = (130, 85, 50)
OUTL = (25, 20, 30)


def shape(name, px, M, gem):
    D, B, L = M
    def p(x, y, c):
        if 0 <= x < 16 and 0 <= y < 16:
            px[(x, y)] = c
    def rect(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                p(x, y, c)
    if name == "sword":
        for i in range(9):
            p(4 + i, 11 - i, B); p(5 + i, 11 - i, L)
        p(13, 2, L)
        rect(2, 10, 6, 10, D); rect(3, 9, 3, 11, D)
        p(2, 12, WOOD); p(1, 13, WOOD); p(3, 12, WOOD)
        p(4, 10, gem)
    elif name == "axe":
        for i in range(11):
            p(4 + i // 2, 14 - i, WOOD)
        rect(7, 2, 11, 6, B); rect(8, 3, 12, 5, L); p(11, 1, B); p(11, 7, B)
        p(9, 4, gem)
    elif name == "spear":
        for i in range(11):
            p(2 + i, 14 - i, WOOD)
        rect(11, 2, 13, 4, B); p(14, 1, L); p(12, 3, L); p(13, 1, B)
        p(10, 5, gem)
    elif name == "bow":
        for y in range(2, 14):
            x = 4 + int(abs(y - 8) ** 2 / 9)
            p(x, y, WOOD); p(x + 1, y, B if y % 3 else L)
        for y in range(2, 14):
            p(10, y, (230, 230, 230))
        p(5, 8, gem)
    elif name == "staff":
        for i in range(11):
            p(3 + i // 2, 15 - i, WOOD)
        rect(8, 1, 12, 5, B); rect(9, 2, 11, 4, gem); p(10, 3, L)
    elif name == "shield":
        rect(3, 2, 12, 9, B)
        for y in range(10, 14):
            rect(3 + (y - 9), y, 12 - (y - 9), y, B)
        rect(7, 3, 8, 12, L); rect(4, 6, 11, 7, L)
        rect(7, 6, 8, 7, gem)
    elif name == "helmet":
        rect(4, 3, 11, 11, B); rect(3, 6, 12, 12, B)
        rect(5, 3, 10, 4, L); rect(4, 8, 11, 9, D); p(6, 8, OUTL); p(9, 8, OUTL)
        p(7, 2, gem); p(8, 2, gem)
    elif name == "armor":
        rect(4, 3, 11, 13, B); rect(2, 3, 4, 7, B); rect(11, 3, 13, 7, B)
        rect(6, 3, 9, 4, D); rect(5, 5, 6, 12, L)
        rect(7, 7, 8, 8, gem)
    elif name == "boots":
        rect(3, 3, 7, 11, B); rect(3, 11, 11, 13, B); rect(4, 4, 5, 10, L)
        rect(3, 13, 11, 13, D); p(6, 7, gem)
    elif name == "gloves":
        rect(4, 6, 11, 13, B); rect(4, 3, 5, 6, B); rect(6, 2, 7, 6, B); rect(8, 2, 9, 6, B); rect(10, 4, 11, 6, B)
        rect(4, 11, 11, 13, D); rect(5, 7, 6, 10, L); p(8, 9, gem)
    elif name == "ring":
        for y in range(16):
            for x in range(16):
                d = ((x - 7.5) ** 2 + (y - 9) ** 2) ** 0.5
                if 3 <= d <= 5:
                    p(x, y, L if x < 7 and y < 9 else B)
        rect(6, 2, 9, 5, gem); p(7, 3, (255, 255, 255))
    elif name == "amulet":
        for i in range(6):
            p(2 + i, 2 + i, D); p(13 - i, 2 + i, D)
        for y in range(16):
            for x in range(16):
                if ((x - 7.5) ** 2 + (y - 10.5) ** 2) ** 0.5 <= 3.6:
                    p(x, y, B)
        rect(7, 9, 8, 11, gem); p(6, 9, L)
    elif name == "compass":
        for y in range(16):
            for x in range(16):
                d = ((x - 7.5) ** 2 + (y - 8.5) ** 2) ** 0.5
                if d <= 6:
                    p(x, y, B if d > 4.8 else (235, 225, 200))
        for i in range(4):
            p(7, 5 + i, gem); p(8, 8 + i, (60, 60, 70))
        p(7, 1, L); p(8, 1, L)
    elif name == "hourglass":
        rect(3, 1, 12, 2, WOOD); rect(3, 14, 12, 15, WOOD)
        for y in range(3, 14):
            w = abs(y - 8) // 1
            rect(8 - max(1, w // 1 * 4 // 5), y, 7 + max(1, w * 4 // 5), y, (210, 235, 255))
        for y in range(3, 7):
            rect(8 - (7 - y) // 2, y, 7 + (7 - y) // 2, y, gem)
        rect(6, 11, 9, 13, gem); rect(2, 1, 2, 15, B); rect(13, 1, 13, 15, B)
    elif name == "feather":
        for i in range(12):
            p(3 + i, 14 - i, B)
            p(4 + i, 14 - i, L if i % 2 else B)
            p(3 + i, 13 - i, gem if i in (5, 6) else B)
        p(2, 15, D)
    elif name == "orb":
        for y in range(16):
            for x in range(16):
                d = ((x - 7.5) ** 2 + (y - 7) ** 2) ** 0.5
                if d <= 5.5:
                    p(x, y, gem)
        rect(5, 4, 6, 5, (255, 255, 255)); rect(4, 12, 11, 14, B); rect(5, 12, 10, 12, L)
    elif name.startswith("sk_"):   # Added: 스킬 — 네모 판(등급 금속) 위 문양(효과 색)
        rect(1, 1, 14, 14, D); rect(2, 2, 13, 13, (30, 26, 40)); rect(1, 1, 14, 1, B); rect(1, 1, 1, 14, B)
        W = (255, 255, 255)
        if name == "sk_slash":   # 베기: 대각선 초승달 궤적
            for i in range(9):
                p(3 + i, 12 - i, gem); p(4 + i, 12 - i, L)
            p(12, 3, W); p(3, 12, W); p(5, 9, W)
        elif name == "sk_pierce":   # 찌르기: 가로 창끝
            rect(3, 7, 10, 8, B); rect(3, 7, 10, 7, L)
            for i in range(3):
                rect(11 + i, 6 + i // 2, 11 + i, 9 - i // 2, gem)
            p(13, 7, W); p(13, 8, W)
        elif name == "sk_blast":   # 폭발: 별 모양 불꽃
            for (x, y) in ((7, 3), (8, 3), (4, 5), (11, 5), (3, 8), (12, 8), (5, 11), (10, 11), (7, 12), (8, 12)):
                p(x, y, gem)
            rect(5, 5, 10, 10, gem); rect(6, 6, 9, 9, L); rect(7, 7, 8, 8, W)
        elif name == "sk_bolt":   # 낙뢰: 번개
            for (x, y) in ((9, 2), (8, 3), (8, 4), (7, 5), (7, 6), (6, 7), (7, 7), (8, 7), (9, 7), (8, 8), (8, 9), (7, 10), (7, 11), (6, 12), (6, 13)):
                p(x, y, gem)
            p(9, 3, L); p(8, 5, L); p(9, 8, W); p(7, 12, L)
        elif name == "sk_whirl":   # 회오리: 소용돌이
            for (x, y) in ((5, 4), (6, 3), (7, 3), (8, 3), (9, 3), (10, 4), (11, 5), (11, 6), (11, 7), (10, 8), (9, 9), (8, 9), (7, 9), (6, 8), (6, 7), (7, 6), (8, 6), (9, 7), (4, 5), (3, 6), (3, 7), (3, 8), (4, 10), (5, 11), (6, 12), (7, 12), (8, 12)):
                p(x, y, gem)
            p(8, 7, W); p(9, 3, L); p(3, 7, L)
    elif name == "book":
        rect(3, 2, 12, 13, B); rect(4, 2, 12, 2, L); rect(11, 3, 12, 13, (235, 225, 200))
        rect(3, 2, 3, 13, D); rect(6, 6, 9, 9, gem); p(7, 7, L)
    elif name == "chalice":
        rect(3, 2, 12, 6, B); rect(4, 7, 11, 7, B); rect(6, 8, 9, 8, B); rect(7, 9, 8, 11, D); rect(4, 12, 11, 13, B)
        rect(4, 2, 11, 2, L); rect(4, 3, 5, 5, L); rect(7, 4, 8, 5, gem)
    elif name == "coin":
        for y in range(16):
            for x in range(16):
                d = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
                if d <= 6:
                    p(x, y, B if d > 4.6 else L)
        rect(7, 4, 8, 11, D); rect(6, 5, 9, 5, D); rect(6, 10, 9, 10, D); p(5, 4, gem); p(10, 11, gem)
    elif name == "crown":
        rect(2, 8, 13, 12, B); rect(2, 12, 13, 13, D)
        for x0 in (2, 7, 12):
            rect(x0, 4, x0 + 1, 8, B); p(x0, 3, L)
        rect(4, 6, 5, 8, B); rect(10, 6, 11, 8, B)
        rect(7, 9, 8, 10, gem); p(4, 10, gem); p(11, 10, gem); rect(3, 8, 12, 8, L)
    elif name == "gem":
        for y in range(3, 14):
            w = 6 - abs(y - 6) if y <= 6 else max(0, 13 - y)
            rect(8 - w, y, 7 + w, y, gem)
        rect(5, 4, 6, 5, (255, 255, 255)); rect(2, 6, 13, 6, B)
    else:
        raise SystemExit("unknown shape " + name)


PET_GRADE = {"N": 0, "R": 2, "SR": 4, "SSR": 6, "UR": 8, "EX": 11}   # Added: 펫 — 기존 펫 그림(item_3_종류_g등급)을 32x32 도감 아이콘으로


def make_pet(it):
    src = os.path.join(ROOT, "assets", "icons", "item_3_%s_g%d.png" % (it["shape"][3:], PET_GRADE[it["rarity"]]))
    return Image.open(src).convert("RGBA").resize((32, 32), Image.NEAREST)


def make(it):
    if it["shape"].startswith("pet"):   # Added
        make_pet(it).save(os.path.join(OUT, "%s.png" % it["id"]))
        return
    r = it["rarity"]
    px = {}
    shape(it["shape"], px, METAL[r], GEM[int(it["effect"]) % len(GEM)])
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for (x, y), c in px.items():
        im.putpixel((x, y), c + (255,))
    out = im.copy()
    for y in range(16):   # 바깥 테두리
        for x in range(16):
            if im.getpixel((x, y))[3] == 0 and any(0 <= x + dx < 16 and 0 <= y + dy < 16 and im.getpixel((x + dx, y + dy))[3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), OUTL + (255,))
    big = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    big.paste(out.resize((32, 32), Image.NEAREST), (0, 0))
    fc = FRAME[r] + (255,)
    tier = list(METAL).index(r)
    if tier >= 3:   # SSR 이상: 모서리 반짝임
        for (x, y) in ((1, 1), (30, 1), (1, 30), (30, 30)):
            big.putpixel((x, y), fc)
    if tier >= 5:   # EX: 무지개 점
        for i, c in enumerate(((255, 90, 90), (255, 220, 80), (90, 255, 140), (90, 170, 255), (220, 110, 255))):
            big.putpixel((4 + i * 6, 0), c + (255,))
    big.save(os.path.join(OUT, "%s.png" % it["id"]))


with open(os.path.join(ROOT, "data", "codex_items.csv"), encoding="utf-8") as f:
    rows = list(csv.DictReader(f))
for it in rows:
    make(it)
# 한눈에 보기 (검토용, 게임에선 안 씀)
sheet = Image.new("RGBA", (32 * 8 * 2, 32 * ((len(rows) + 7) // 8) * 2), (40, 36, 50, 255))
for i, it in enumerate(rows):
    sheet.paste(Image.open(os.path.join(OUT, it["id"] + ".png")).resize((64, 64), Image.NEAREST), ((i % 8) * 64, (i // 8) * 64), Image.open(os.path.join(OUT, it["id"] + ".png")).resize((64, 64), Image.NEAREST))
sheet.save(os.path.join(os.environ.get("CODEX_SHEET_DIR", OUT), "_sheet.png"))
print(len(rows), "icons")
