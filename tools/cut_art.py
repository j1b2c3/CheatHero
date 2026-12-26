# Added: gen_art.py 가 그린 원본(흰 배경) → 배경을 지우고 크기를 맞춰 assets/art/<이름>.png 로 저장
# 사용: python tools/cut_art.py <raw 폴더> [이름 일부 ...]
import os, re, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image, ImageOps
from scipy import ndimage as nd

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "art")
# 화면에 그릴 높이(논리 px, 720 폭 기준)의 2배로 저장 — 고해상도 폰에서도 또렷하게. battle_view 는 높이 / 10 을 옛 도트 높이처럼 씀
HEIGHT = {"cos_crown": 64, "cos_wings": 190, "cos_mount": 160, "chest": 140, "mon_": 180, "boss_": 250, "raid_": 250, "zone_": 250, "npc_": 250, "hero_atk": 205, "hero": 240, "comp_": 480, "pet_": 160, "item_": 128, "ic_": 96}
FLIP = {"raid_boss_1", "zone_boss_1", "zone_boss_2", "zone_boss_5", "zone_boss_7", "mon_bee_1", "hero_atk", "mon_goblin_2", "mon_maneater_2", "mon_rabbit_1", "mon_bat_6", "mon_flame_6", "mon_flame_8", "mon_frog_2", "mon_cloud_7", "mon_penguin_4", "mon_scarab_3", "mon_seal_4", "mon_snake_3", "mon_snake_5",
        "mon_gargoyle_10", "mon_dknight_10", "mon_deye_9", "mon_imp_9", "boss_2", "boss_4", "boss_5", "boss_6", "boss_7", "boss_8", "cos_mount", "p24",
        "comp_c01", "comp_c11_cos", "comp_c13", "comp_c02_cos", "comp_c03", "comp_c03_cos", "comp_c04", "comp_c04_cos", "comp_c11", "comp_c12", "comp_c13_cos", "comp_c14", "comp_c21_cos", "comp_c22_cos", "comp_c24", "comp_c24_cos", "comp_c25", "comp_c33", "comp_c33_cos", "comp_c34", "comp_c34_cos", "comp_c35", "comp_c41", "comp_c41_cos", "comp_c42", "comp_c42_cos", "comp_c43_cos", "comp_c51_cos", "comp_c52_cos",
        "comp_c05", "comp_c05_cos", "comp_c15", "comp_c15_cos", "comp_c17_cos", "comp_c26", "comp_c26_cos", "comp_c27_cos", "comp_c28_cos", "comp_c36", "comp_c38", "comp_c38_cos", "comp_c45", "comp_c45_cos", "comp_c46_cos", "comp_c47", "comp_c51", "comp_c55_cos"}   # Modified: C-99 — 둘째 줄부터 왼쪽을 보던 동료 18장
        # 왼쪽을 보고 그려진 그림 (게임은 오른쪽을 보는 원본을 기준으로 함)
BIG_HEAD = {"comp_c23_cos": 0.6, "comp_c26_cos": 0.6, "comp_c54": 0.6, "comp_c53_cos": 0.66}   # Added: C-99 — 머리가 커서 얼굴 칸에서 눈이 잘리던 그림 (그림 높이에 대한 얼굴 칸 비율)
KEEP_WHITE = ("zone_boss_8", "rabbit", "seal", "cloud", "skybird", "bat_7", "snowman", "penguin", "c26_cos", "c33_cos", "c36", "c54_cos", "e57")   # 몸이 흰색이라 안쪽 흰 곳을 배경으로 보지 않음


FLOOR = re.compile(r"(p\d\d|mon_|npc_|cos_mount|(r06|r13|r24|r25|r44|r51|e04|e23|gw_c37|cur_gem)$|comp_(c01_cos|c14|c21_cos|c38_cos|c53_cos)$)")   # Added: C-144 — 바닥 그림자를 지울 그림 (흰 치맛자락이 땅에 닿는 동료는 옷까지 잘려서 뺌)
NEW = "통일"   # Added: C-211 — raw 폴더 안 이 폴더에 같은 이름이 있으면 그것을 씀 (gen_art.py 의 새 그림체)
FLIP2 = {"comp_c24_cos", "boss_7", "raid_boss_0", "raid_boss_1", "raid_boss_2", "zone_boss_1", "zone_boss_2", "zone_boss_5"}
GROUND = {"hero": 0.8, "hero_atk": 0.75, "mon_cactus_3": 0.85, "mon_goblin_1": 0.88, "mon_goblin_2": 0.85, "mon_mimic_10": 0.85, "npc_shop": 0.88, "comp_c15_cos": 0.93, "comp_c17": 0.93, "comp_c27_cos": 0.94, "comp_c36_cos": 0.94, "comp_c47_cos": 0.94, "boss_9": 0.9,
          **{"p%02d" % _i: 0.75 for _i in (4, 5, 6, 7, 8, 9, 10, 12, 17, 18, 22, 27)}}
GRASS = {"p01": 0.72, "p02": 0.72, "p03": 0.72}   # 몸 외곽선이 끊긴 그림: 풀빛과 꽃만 지움
ICON = re.compile(r"([erps]\d\d$|g[wa]_c|tab_|cur_|dg_|stat_|sys_|ct_|skill_)")


# Removed: def cut(im, keep_white=False, hole=700, part=0.12, floor=False):   # hole = 이보다 큰 흰 빈틈만 뚫음
def cut(im, keep_white=False, hole=700, part=0.12, floor=False, ground=0.0, grass=False, keep_head=0.0):   # keep_head = 이 높이(비율)보다 위의 흰 곳은 안 뚫음 (C-338)   # hole = 이보다 큰 흰 빈틈만 뚫음   # Modified: C-211 — ground: 땅을 지우기 시작할 높이 비율
    a = np.asarray(im.convert("RGB")).astype(np.int16)
    rim = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    white = abs(a - np.median(rim, axis=0)).max(axis=2)   # 0 = 배경색 (Modified: 순백만 보던 것 → 가장자리 색. 크림색·회색 배경도 지움)
    near = white < 14
    lab, n = nd.label(near)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    back = np.isin(lab, edge[edge > 0])
    if not keep_white and n:             # 팔·다리 사이에 갇힌 흰 배경
        idx = np.arange(1, n + 1)
        size = nd.sum(near, lab, idx)
        tone = nd.mean(white, lab, idx)
        flat = nd.standard_deviation(white, lab, idx)
        base = white[back].mean() if back.any() else 0.0        # 배경과 같은 색이고 고르게 평평한 곳만 (수염·털 같은 흰 몸은 음영이 있음)
        # Removed: back |= np.isin(lab, idx[(size > hole) & (abs(tone - base) < 2.0) & (flat < 2.2)])
        low = nd.mean(np.arange(a.shape[0])[:, None] * np.ones(a.shape[1]), lab, idx) > a.shape[0] * keep_head   # Added: C-338
        back |= np.isin(lab, idx[(size > hole) & (abs(tone - base) < 2.0) & (flat < 2.2) & low])
    if floor is True:   # Added: C-144 — 원본에 그려진 옅은 회색 바닥 그림자 (배경과 이어진 아래쪽 무채색, 몸은 외곽선이 막아 줌)
        ys = np.where((~back).any(axis=1))[0]
        low = np.arange(a.shape[0])[:, None] > ys[0] + (ys[-1] - ys[0]) * 0.72
        gray = low & (a.max(axis=2) - a.min(axis=2) < 34) & (a.min(axis=2) > 135)
        lab, n = nd.label(back | gray)
        back = back | (gray & np.isin(lab, np.unique(lab[back])))
    if floor == "cool":   # Added: C-340 — 웹툰 그림체의 푸르스름한 발밑 그림자 (외곽선이 몸을 막아 줌)
        ys = np.where((~back).any(axis=1))[0]
        low = np.arange(a.shape[0])[:, None] > ys[0] + (ys[-1] - ys[0]) * 0.86
        cool = a[..., 2] - a[..., 0]
        gray = low & (cool > 1) & (cool < 60) & (a.min(axis=2) > 120)
        lab, n = nd.label(back | gray)
        back = back | (gray & np.isin(lab, np.unique(lab[back])))
        back = back | (low & nd.binary_closing(back, iterations=4))   # 그림자 가장자리의 가는 선
    if ground:   # Added: C-211 — 용사 발밑의 흙·풀·먼지: 신발의 검은 외곽선 바깥에서 이어진 아래쪽은 색이 있어도 모두 배경
        ys = np.where((~back).any(axis=1))[0]
        low = np.arange(a.shape[0])[:, None] > ys[0] + (ys[-1] - ys[0]) * ground
        soil = low & (nd.minimum_filter(a.max(axis=2), 3) > 78)
        if grass:
            soil &= nd.binary_dilation((a[..., 1] > a[..., 2] + 18) & (a[..., 1] >= a[..., 0] - 6), iterations=4)
        lab, n = nd.label(back | soil)
        back = back | (soil & np.isin(lab, np.unique(lab[back & low])))
        back = back | (low & nd.binary_closing(back, iterations=6))   # 남은 가는 선 (풀잎·먼지 테두리)
    fg = nd.binary_opening(~back, iterations=1)
    lab, n = nd.label(fg)
    if n > 1:                            # 떨어져 나온 잎·반짝이 버리고 몸통만
        size = nd.sum(fg, lab, np.arange(1, n + 1))
        fg = np.isin(lab, np.arange(1, n + 1)[size >= size.max() * part])
    fg = nd.binary_erosion(fg, iterations=2)   # 흰 테두리 제거
    al = np.clip(nd.gaussian_filter(fg.astype(np.float32), 0.8), 0, 1)
    rgba = np.dstack([a.astype(np.uint8), (al * 255).astype(np.uint8)])
    ys, xs = np.where(al > 0.05)
    return Image.fromarray(rgba, "RGBA").crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))


INK = (38, 28, 56)   # Added: C-211 — tools/gen_symbol.py 아이콘과 같은 남색


def outline(im, k):   # Added: C-211 — 그림마다 선 굵기가 다르던 것 → 모두 같은 남색 외곽선 k px
    im = ImageOps.expand(im, k + 1, (0, 0, 0, 0))
    p = np.asarray(im).astype(np.float32)
    al = p[..., 3] / 255
    d = nd.distance_transform_edt(al < 0.5)
    ring = np.maximum(np.clip(k + 0.5 - d, 0, 1), al)
    rgb = (p[..., :3] * al[..., None] + np.array(INK) * (1 - al[..., None]))
    return Image.fromarray(np.dstack([rgb, ring * 255]).clip(0, 255).astype(np.uint8), "RGBA")


def main_part(im):   # Added: C-106 — 얼굴 칸 가장자리에 잘린 무기 조각이 따로 떠 있던 것: 얼굴과 이어진 곳만 남김
    p = np.array(im)
    lab, n = nd.label(p[..., 3] > 8, np.ones((3, 3)))
    if n > 1:
        size = nd.sum(p[..., 3] > 128, lab, np.arange(1, n + 1))
        p[lab != int(size.argmax()) + 1] = 0
    return Image.fromarray(p, "RGBA")


def face(im, k=0.46):   # 치비 얼굴 부분만 정사각형으로 — 위쪽 절반에서 가장 두꺼운 세로줄이 머리
    al = np.asarray(im)[..., 3] > 128
    h, w = al.shape
    col = np.convolve(al[: h * 55 // 100].sum(axis=0), np.ones(w // 8) / (w // 8), "same")
    cx = int(col.argmax())
    top = int(np.argmax(al[:, max(0, cx - w // 20): cx + w // 20 + 1].any(axis=1)))
    side = round(h * k)
    # Removed: return im.crop((cx - side // 2, top - side // 20, cx - side // 2 + side, top - side // 20 + side))
    return main_part(im.crop((cx - side // 2, top - side // 20, cx - side // 2 + side, top - side // 20 + side)))   # Modified: C-106


def fade(im, w=26):   # Added: C-263 — 잘려 나간 가장자리(칼로 자른 듯한 면)만 부드럽게 흐림
    p = np.asarray(im).copy()
    for k in range(4):   # 위·오른쪽·아래·왼쪽을 차례로 위로 돌려서
        p = np.rot90(p)
        if (p[0, :, 3] > 128).sum() > 3:
            t = np.linspace(0, 1, w)[:, None]
            p[:w, :, 3] = p[:w, :, 3] * (t * t * (3 - 2 * t))
    return Image.fromarray(p.copy(), "RGBA")


def shrink(im, h):   # 투명한 곳의 흰색이 번지지 않게 알파를 곱해 줄임
    p = np.asarray(im).astype(np.float32)
    p[..., :3] *= p[..., 3:] / 255
    w = max(1, round(im.width * h / im.height))
    q = np.dstack([np.asarray(Image.fromarray(p[..., c]).resize((w, h), Image.LANCZOS)) for c in range(4)])
    q[..., :3] = q[..., :3] * 255 / np.maximum(q[..., 3:], 1)
    return Image.fromarray(np.clip(q, 0, 255).astype(np.uint8), "RGBA")


PARTY = "일행"   # Added: C-340 — raw 폴더 안 이 폴더의 그림은 어른 비율의 용사·동료 (gen_art.py 의 STYLE3)
FLIP3 = set()   # 왼쪽을 보고 그려진 그림
WHITE3 = set()   # 몸이 흰색이라 안쪽 흰 곳이 뚫리는 그림
FLOOR3 = {"comp_c33_cos"}   # 그림자를 지우면 옷자락까지 지워지는 그림
HEAD3 = {"comp_c12": (0.55, 0.18), "comp_c05_cos": (0.42, 0.115), "comp_c47_cos": (0.48, 0.165), "comp_c45": (0.49, 0.09), "comp_c45_cos": (0.47, 0.135), "comp_c46": (0.6, 0.08), "comp_c54": (0.51, 0.18), "comp_c31": (0.51, 0.135), "comp_c54_cos": (0.5, 0.135), "comp_c24": (0.51, 0.12), "comp_c14": (0.49, 0.075), "comp_c46_cos": (0.41, 0.08)}   # 얼굴을 못 찾는 그림: 이름 → (x, y) 자른 그림에 대한 비율


def head(im):   # Added: C-340 — 얼굴 가운데: 위쪽에서 가장 그럴듯한 살색 덩어리
    a = np.asarray(im).astype(int)
    h = a.shape[0]
    r, g, b, al = (a[..., i] for i in range(4))
    m = (al > 200) & (r > 175) & (r - b > 14) & (r - b < 110) & (r >= g) & (g - b > -4) & (g > 120)
    m[int(h * 0.42):] = False
    lab, n = nd.label(nd.binary_closing(nd.binary_opening(m, iterations=2), iterations=3))
    best = (0, im.width / 2, h * 0.12)
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(ys) > h * h * 0.0004 and 0.5 < (np.ptp(xs) + 1) / (np.ptp(ys) + 1) < 1.9:
            best = max(best, (len(ys) * (1.6 - ys.mean() / (h * 0.42)), xs.mean(), ys.mean()))
    return best[1:]


def party(src, name):   # Added: C-340
    im = cut(Image.open(src), name in WHITE3, 700, 0.3 if name.startswith("comp_") else 0.12, floor=False if name in FLOOR3 or name == "cos_wings" else "cool")
    if name in FLIP3:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if name == "hero":
        outline(shrink(im, 900), 6).save(f"{OUT}/hero_big.png", optimize=True)
    if name.startswith("comp_") or name == "hero":
        x, y = (HEAD3[name][0] * im.width, HEAD3[name][1] * im.height) if name in HEAD3 else head(im)
        k, side = im.height // 160, int(im.height * 0.235)
        o = outline(im, k)
        box = (int(x) + k + 1 - side // 2, int(y) + k + 1 - int(side * 0.56))
        fade(shrink(main_part(o.crop((*box, box[0] + side, box[1] + side))), 160)).save(f"{OUT}/face_{name}.png", optimize=True)
    outline(shrink(im, (560 if name.startswith("comp_") else 300 if name == "cos_wings" else 480) - 8), 3).save(f"{OUT}/{name}.png", optimize=True)
    return name


def icon2(src, name):   # Added: C-427 — 메뉴 아이콘: 바깥 흰 배경만 지우고 떨어진 조각을 버린 뒤 정사각형으로
    p = np.asarray(Image.open(src).convert("RGB")).astype(int)
    pale = (p.min(axis=2) > 222) & (np.ptp(p, axis=2) < 18)
    lab, n = nd.label(pale)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    m = ~np.isin(lab, edge[edge > 0])
    if name == "tab_설정":   # 톱니 가운데 구멍
        lab, n = nd.label(pale & m)
        size = nd.sum(m, lab, range(1, n + 1))
        m &= lab != 1 + int(np.argmax(size))
    m = nd.binary_opening(m, iterations=2)
    lum = p[m] @ np.array([0.3, 0.59, 0.11])
    if lum.mean() < 125:   # 어두운 그림은 남색 화면에서 안 보여 밝힘
        p = (255 * (p / 255) ** max(0.62, np.log(125 / 255) / np.log(lum.mean() / 255))).astype(int)
    lab, n = nd.label(m)
    size = nd.sum(m, lab, range(1, n + 1))
    m = np.isin(lab, [i + 1 for i in range(n) if size[i] > size.max() * (0.05 if name in ("frag", "tab_더보기", "role_buff", "tab_강화") else 0.3)])
    al = nd.gaussian_filter(nd.binary_erosion(m, iterations=1).astype(np.float32), 0.8)
    im = Image.fromarray(np.dstack([p, al * 255]).astype(np.uint8), "RGBA")
    im = im.crop(Image.fromarray((m * 255).astype(np.uint8)).getbbox())
    W, H = {"chest": (180, 140), "chest_open": (154, 140)}.get(name, (128, 128))
    k = min((W - 8) / im.width, (H - 8) / im.height)
    im = outline(shrink(im, max(1, round(im.height * k))), 2)
    sq = Image.new("RGBA", (W, H))
    sq.paste(im, ((W - im.width) // 2, H - im.height if name.startswith("chest") else (H - im.height) // 2))
    sq.save(f"{OUT}/{name}.png", optimize=True)
    return name


def one(job):
    src, name = job
    if "아이콘2" in src:   # Added: C-427
        return icon2(src, name)
    if PARTY in src:   # Added: C-340
        return party(src, name)
    im = Image.open(src)
    if name.startswith(("bg_", "season_")):   # Modified: C-111
        im.resize((1536, 640), Image.LANCZOS).save(f"{OUT}/{name}.jpg", quality=90)
        return name
    # Removed: im = cut(im, any(k in name for k in KEEP_WHITE), 9000 if ICON.match(name) and not re.match(r"s\d|skill_|stat_0", name) else 700, 0.3 if name.startswith("comp_") else 0.12, bool(FLOOR.match(name)))   # Modified: C-99 — 동료는 몸통만 (c04 옆의 작은 사람)   # 아이콘은 하얀 광택이 뚫리지 않게 (스킬은 불꽃·바람 사이 빈틈이 많아 제외)
    im = cut(im, any(k in name for k in KEEP_WHITE), 9000 if ICON.match(name) and not re.match(r"s\d|skill_|stat_0", name) else 700, 0.3 if name.startswith("comp_") else 0.12, bool(FLOOR.match(name)) or (NEW in src and name not in ("comp_c33_cos", "comp_c21_cos")), GROUND.get(name, GRASS.get(name, 0.0)), name in GRASS, {"comp_c21_cos": 0.5, "comp_c46_cos": 0.65}.get(name, 0.0))   # Modified: C-99 — 동료는 몸통만 (c04 옆의 작은 사람)   # 아이콘은 하얀 광택이 뚫리지 않게 (스킬은 불꽃·바람 사이 빈틈이 많아 제외)   # Modified: C-211
    # Removed: if name in FLIP:
    if name in (FLIP2 if NEW in src else FLIP):   # Modified: C-211
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if ICON.match(name):   # 아이콘: 정사각형 128px (펫은 바닥에 맞춤)
        if re.match(r"(e|gw_|s\d|stat_|skill_|ct_raid)", name) and im.height > im.width * 1.9:   # 가늘고 긴 검·창은 비스듬히 눕혀 칸을 채움
            im = im.rotate(-42, Image.BICUBIC, expand=True)
            im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox())
        # Removed: k = 124 / max(im.size)
        z = 2 if re.match(r"[er][345]\d$", name) else 1   # Added: C-452 — SSR 이상 장비·유물은 256px (등장 장면·상세 창에서 크게 보임)
        # Removed: k = 118 / max(im.size)
        k = 118 * z / max(im.size)   # Modified: C-452 / C-211 — 외곽선 자리
        # Removed: im = outline(shrink(im, max(1, round(im.height * k))), 3)   # Modified: C-211
        im = outline(shrink(im, max(1, round(im.height * k))), 3 * z)   # Modified: C-452
        # Removed: sq = Image.new("RGBA", (128, 128))
        # Removed: sq.paste(im, ((128 - im.width) // 2, 126 - im.height if name[0] == "p" else (128 - im.height) // 2))
        sq = Image.new("RGBA", (128 * z, 128 * z))   # Modified: C-452
        sq.paste(im, ((128 * z - im.width) // 2, 126 - im.height if name[0] == "p" else (128 * z - im.height) // 2))
        sq.save(f"{OUT}/{name}.png", optimize=True)
        return name
    if name == "hero":
        # Removed: shrink(im, 700).save(f"{OUT}/hero_big.png", optimize=True)   # 앱 아이콘·시작 화면용 (tools/gen_brand.py)
        outline(shrink(im, 700), 8).save(f"{OUT}/hero_big.png", optimize=True)   # 앱 아이콘·시작 화면용 (tools/gen_brand.py)   # Modified: C-211
    if name.startswith("comp_") or name == "hero":
        # Removed: shrink(face(im, BIG_HEAD.get(name, 0.46)), 160).save(f"{OUT}/face_{name}.png", optimize=True)
        # Removed: shrink(face(outline(im, im.height // 75), 0.6 if NEW in src else BIG_HEAD.get(name, 0.46)), 160).save(f"{OUT}/face_{name}.png", optimize=True)   # Modified: C-211
        fade(shrink(face(outline(im, im.height // 75), 0.6 if NEW in src else BIG_HEAD.get(name, 0.46)), 160)).save(f"{OUT}/face_{name}.png", optimize=True)   # Modified: C-263 / C-211
    h = next(v for k, v in HEIGHT.items() if name.startswith(k))
    if im.width > im.height * 1.3:   # 옆으로 긴 그림은 폭 기준으로 (너무 커지지 않게)
        h = round(h * 1.3 * im.height / im.width)
    # Removed: shrink(im, h).save(f"{OUT}/{name}.png", optimize=True)
    k = max(2, round(h / 75))   # Added: C-211
    outline(shrink(im, h - 2 * k - 2), k).save(f"{OUT}/{name}.png", optimize=True)   # Modified: C-211
    return name


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    pick = sys.argv[2:]
    jobs = [(os.path.join(sys.argv[1], f), f[:-4]) for f in sorted(os.listdir(sys.argv[1])) if f.endswith(".png") and (not pick or any(p in f for p in pick))]
    jobs = [(q if os.path.exists(q) else r, n) for r, n in jobs for q in [os.path.join(sys.argv[1], NEW, n + ".png")]]   # Added: C-211
    done = os.path.join(sys.argv[1], PARTY)   # Added: C-340
    if os.path.isdir(done):
        have = {f[:-4] for f in os.listdir(done)}
        jobs = [j for j in jobs if j[1] not in have] + [(os.path.join(done, n + ".png"), n) for n in sorted(have) if not pick or any(p in n for p in pick)]
    with Pool(4) as p:
        print("ok", len(p.map(one, jobs)))
