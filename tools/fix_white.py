# Added: C-640 — 머리카락 사이에 남은 흰 배경 조각을 테두리 색으로 메움 (흰 옷·은발·칼날은 눈으로 보고 뺌)
#   python tools/fix_white.py   — cut_art.py 로 동료 그림을 다시 자른 뒤 한 번 (두 번 하면 번호가 바뀌므로 git 의 원래 그림에서)
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

ART = os.path.join(os.path.dirname(__file__), "..", "assets", "art")
# 이름: 조각 번호 (cand 가 찾는 순서)
FACE = {"comp_c01": [0], "comp_c02": [1], "comp_c02_cos": [0, 1], "comp_c04_cos": [0], "comp_c05": [0, 1], "comp_c11": [0, 1, 2, 3, 4], "comp_c11_cos": [0], "comp_c12": [0, 1], "comp_c12_cos": [0, 1],
        "comp_c14_cos": [0, 1, 2], "comp_c15_cos": [0, 2, 3], "comp_c17": [0, 1, 2], "comp_c17_cos": [0, 1, 2, 3], "comp_c22": [0, 1], "comp_c22_cos": [0, 1, 3], "comp_c23_cos": [1], "comp_c24_cos": [2],
        "comp_c25": [0, 1, 2, 3, 4], "comp_c27_cos": [0, 2, 3], "comp_c28": [0], "comp_c31": [0, 1, 2, 3], "comp_c35_cos": [0, 1, 2], "comp_c38": [2, 3], "comp_c38_cos": [1], "comp_c41": [0, 1, 2, 3, 4, 5],
        "comp_c41_cos": [0, 2, 3], "comp_c43_cos": [0, 1, 2, 3], "comp_c44_cos": [0], "comp_c45": [0], "comp_c46": [0, 1, 2, 3], "comp_c46_cos": [0, 1, 2], "comp_c47": [0, 1, 2], "comp_c51": [0], "comp_c51_cos": [0],
        "comp_c52": [1, 2], "comp_c52_cos": [0, 1], "comp_c54_cos": [0], "comp_c55_cos": [0, 1], "hero": [0]}
BODY = {"c02": [0, 1, 2, 3, 4], "c02_cos": [0, 1, 2, 4], "c03_cos": [1], "c05": [0, 2, 3, 4], "c11": [1, 2, 3, 4, 5], "c11_cos": [0, 1], "c12_cos": [0, 1], "c13": [0], "c14_cos": [0, 1, 2], "c17": [0],
        "c22": [0, 1, 7, 10], "c22_cos": [0], "c25": [0, 1], "c26": [5, 6, 7, 8], "c26_cos": [6], "c27_cos": [2, 7, 9, 10], "c31": [0, 1], "c31_cos": [0, 1, 2, 3, 11], "c34": [3], "c38": [1, 3, 4, 7, 8, 9],
        "c38_cos": [0, 1], "c41": [0], "c43_cos": [0, 1], "c44_cos": [1], "c46": [0, 1, 3], "c46_cos": [0], "c47": [0, 1, 3, 4, 5, 6], "c47_cos": [5, 6], "c51": [0], "c51_cos": [0, 1], "c52": [0, 2, 3],
        "c52_cos": [1], "c55": [2, 3, 5], "c55_cos": [0, 1, 3, 4]}


def cand(a, smin):   # 가장자리 가까이의 순백 덩어리 [넓이, 둘레의 밝은 비율, 자리, 모양]
    rgb = a[..., :3].astype(int)
    vis = a[..., 3] > 200
    hollow = nd.binary_dilation(a[..., 3] <= 60, iterations=9)
    lab, _ = nd.label(vis & (rgb.min(2) >= 244))
    r = []
    for i, o in enumerate(nd.find_objects(lab), 1):
        s = int((lab[o] == i).sum())
        if s < smin:
            continue
        o = tuple(slice(max(0, q.start - 5), min(n, q.stop + 5)) for q, n in zip(o, lab.shape))
        m = lab[o] == i
        ring = nd.binary_dilation(m, iterations=4) & ~nd.binary_dilation(m, iterations=2) & vis[o]
        if (m & hollow[o]).any() and ring.sum() >= 5:
            r.append((s, (rgb[o][ring].min(1) > 205).mean(), o, m))
    return r


def fix(path, pick, smin, line):
    a = np.asarray(Image.open(path).convert("RGBA")).copy()
    c = cand(a, smin)
    p = a[..., :3].astype(float)
    m = np.zeros(a.shape[:2], bool)
    for k in pick:
        m[c[k][2]] |= c[k][3]
    pale = (p.min(2) >= 232) & (np.ptp(p, axis=2) < 14)
    m = nd.binary_dilation(m, iterations=40, mask=pale)   # 얼굴 칸 끝에서 흐려지는 곳까지
    edge = nd.distance_transform_edt(np.pad(a[..., 3] > 60, 1))[1:-1, 1:-1]
    t = np.clip((p.min(2) - 70) / 60, 0, 1) * np.clip((62 - np.ptp(p, axis=2)) / 30, 0, 1) * nd.binary_dilation(m, iterations=4)   # 흰색이 섞인 가장자리도 같이
    t[m | nd.binary_dilation(m, iterations=4) & (edge < 7)] = 1   # 외곽선과 흰 조각 사이의 얇은 잔선
    t = np.clip(np.maximum(t, nd.gaussian_filter(t, 0.9) * 1.25), 0, 1)   # 톱니 없이
    a[..., :3] = np.round(p * (1 - t[..., None]) + np.array(line) * t[..., None])
    Image.fromarray(a, "RGBA").save(path, optimize=True)


# 발밑에 같이 그려진 바닥 (지울 다각형)
FLOOR = {"c21_cos": [[(25, 514), (66, 516), (57, 527), (57, 532), (25, 532)],
                     [(57, 531), (100, 531), (108, 526), (113, 536), (119, 547), (121, 547), (125, 532), (127, 526), (139, 525), (141, 515), (337, 515), (337, 532), (333, 545), (337, 551), (337, 558), (57, 558)]],
         "c02_cos": [[(299, 484), (303, 499), (313, 503), (316, 509), (309, 520), (299, 533), (291, 537), (287, 534), (280, 538), (270, 544), (262, 543), (262, 552), (356, 552), (356, 484)]]}


def floor(path, polys, line):
    im = Image.open(path).convert("RGBA")
    q = Image.new("L", im.size, 0)
    for g in polys:
        ImageDraw.Draw(q).polygon(g, fill=255)
    a = np.asarray(im).copy()
    cut = np.asarray(q) > 0
    d = nd.distance_transform_edt(cut | (a[..., 3] < 128))
    al = np.clip(3.0 - d, 0, 1)   # 새 가장자리에도 같은 외곽선
    a[cut, :3] = line
    a[..., 3] = np.where(cut, np.round(al * 255), a[..., 3])
    im = Image.fromarray(a, "RGBA")
    im.crop(im.getbbox()).save(path, optimize=True)


if __name__ == "__main__":
    LINE = (38, 28, 58)
    for n, k in FACE.items():
        fix(os.path.join(ART, "face_%s.png" % n), k, 12, LINE)
    for n, k in BODY.items():
        fix(os.path.join(ART, "comp_%s.png" % n), k, 40, LINE)
    for n, g in FLOOR.items():
        floor(os.path.join(ART, "comp_%s.png" % n), g, LINE)
    from cut_art import fade
    for n, x in {"c14": 71, "c24": 80}.items():   # 망치·날개 끝을 머리 꼭대기로 잡아 작게 잘린 얼굴 (x = 얼굴 가운데)
        q = os.path.join(ART, "face_comp_%s.png" % n)
        fade(Image.open(q).convert("RGBA").crop((x - 57, 46, x + 57, 160)).resize((160, 160), Image.LANCZOS)).save(q, optimize=True)
    print("fixed", len(FACE), len(BODY))
