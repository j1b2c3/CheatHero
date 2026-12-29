# 픽셀아트 UI 틀 생성기 — python tools/gen_ui.py → assets/ui/*.png (12x12 도트를 2배 확대한 24x24, 9-슬라이스 여백 8px)
# 테두리: 검은 외곽선 + 위·왼쪽 밝은 빛 + 아래·오른쪽 그림자 (고전 RPG 창 느낌). 그림이 생기면 PNG 만 교체
import os
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "ui")
os.makedirs(OUT, exist_ok=True)
K = (12, 10, 24, 255)


def frame(name, fill, light, dark, outline=K, size=12):
    im = Image.new("RGBA", (size, size), fill)
    px = im.load()
    for i in range(size):
        for j in range(size):
            edge = i == 0 or j == 0 or i == size - 1 or j == size - 1
            if edge:
                px[i, j] = outline
            elif i == 1 or j == 1:
                px[i, j] = light
            elif i == size - 2 or j == size - 2:
                px[i, j] = dark
    for c in [(0, 0), (0, size - 1), (size - 1, 0), (size - 1, size - 1)]:   # 모서리 한 칸 깎기 (둥근 도트 느낌)
        px[c] = (0, 0, 0, 0)
    im.resize((size * 2, size * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"))


from PIL import ImageChops, ImageDraw

SS = 4   # 4배로 그려 줄임 (매끈한 가장자리)


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def smooth(name, top, bottom, rim, outline=(10, 12, 30), lip=0, gloss=0.0, r=11, size=48, rim_w=2):
    n = size * SS

    def mask(inset, b=0):
        m = Image.new("L", (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([inset * SS, inset * SS, n - 1 - inset * SS, n - 1 - (inset + b) * SS], max(1, r - inset) * SS, fill=255)
        return m

    def grad(a, b):
        g = Image.new("RGB", (1, n))
        for y in range(n):
            g.putpixel((0, y), mix(a, b, y / (n - 1)))
        return g.resize((n, n))

    im = Image.new("RGBA", (n, n), outline + (0,))
    im.paste(Image.new("RGB", (n, n), outline), (0, 0), mask(0))
    if lip:   # 버튼 아래 두께
        im.paste(Image.new("RGB", (n, n), mix(bottom, (0, 0, 0), 0.45)), (0, 0), mask(1.5))
    im.paste(grad(mix(rim, (255, 255, 255), 0.15), rim), (0, 0), mask(1.5, lip))
    inner = mask(1.5 + rim_w, lip)
    im.paste(grad(top, bottom), (0, 0), inner)
    if gloss:   # 위쪽 광택
        half = Image.new("L", (n, n), 0)
        ImageDraw.Draw(half).rectangle([0, 0, n, n * 0.42], fill=round(255 * gloss))
        im.paste(Image.new("RGB", (n, n), (255, 255, 255)), (0, 0), ImageChops.multiply(inner, half))
    im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


def card(name, top, bottom, lit, edge, shadow=3, r=8, size=48, spec=1.0):   # 안쪽 칸: 네 변을 두르는 테 대신 윗선의 빛과 아래 그림자로 떠 보이게
    n = size * SS

    def mask(x0, y0, x1, y1, rr):
        m = Image.new("L", (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([x0 * SS, y0 * SS, n - 1 - x1 * SS, n - 1 - y1 * SS], rr * SS, fill=255)
        return m

    im = Image.new("RGBA", (n, n), (6, 7, 20, 0))
    if shadow:
        im.paste(Image.new("RGBA", (n, n), (6, 7, 20, 150)), (0, 0), mask(0, shadow, 0, 0, r))
    im.paste(Image.new("RGB", (n, n), edge), (0, 0), mask(0, 0, 0, shadow, r))
    body = mask(1, 1, 1, shadow + 1, r - 1)
    g = Image.new("RGB", (1, n))
    for y in range(n):
        g.putpixel((0, y), mix(top, bottom, y / (n - 1)))
    im.paste(g.resize((n, n)), (0, 0), body)
    line = ImageChops.subtract(body, ImageChops.offset(body, 0, round(1.5 * SS)))
    ImageDraw.Draw(line).rectangle([0, n // 2, n, n], fill=0)
    im.paste(Image.new("RGB", (n, n), lit), (0, 0), line.point(lambda v: round(v * spec)))
    im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


def rich(name, top, bottom, rim, outline=(8, 9, 24), lip=0, gloss=0.0, glow=0.0, corner=None, r=11, size=48, rim_w=2.0, shine=0.55):
    n = size * SS

    def mask(inset, b=0.0):
        m = Image.new("L", (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([inset * SS, inset * SS, n - 1 - inset * SS, n - 1 - (inset + b) * SS], max(1, r - inset) * SS, fill=255)
        return m

    def ramp(fn):   # 세로로 변하는 0~255
        g = Image.new("L", (1, n))
        for y in range(n):
            g.putpixel((0, y), max(0, min(255, round(255 * fn(y / (n - 1))))))
        return g.resize((n, n))

    def grad(stops):
        g = Image.new("RGB", (1, n))
        for y in range(n):
            u = y / (n - 1) * (len(stops) - 1)
            k = min(int(u), len(stops) - 2)
            g.putpixel((0, y), mix(stops[k], stops[k + 1], u - k))
        return g.resize((n, n))

    flat = lambda col: Image.new("RGB", (n, n), col)
    white, black = (255, 255, 255), (0, 0, 0)
    im = Image.new("RGBA", (n, n), outline + (0,))
    im.paste(flat(outline), (0, 0), mask(0))
    if lip:
        im.paste(flat(mix(bottom, black, 0.5)), (0, 0), mask(1.5))
    im.paste(grad([mix(rim, white, shine), rim, mix(rim, black, 0.45), mix(rim, black, 0.2)]), (0, 0), mask(1.5, lip))
    im.paste(flat(mix(bottom, black, 0.6)), (0, 0), mask(1.5 + rim_w, lip))   # 음각 선
    inner = mask(2.5 + rim_w, lip)
    im.paste(grad([top, bottom]), (0, 0), inner)
    if gloss:
        im.paste(flat(white), (0, 0), ImageChops.multiply(inner, ramp(lambda y: gloss * (1 - y / 0.5) if y < 0.5 else 0)))
        edge = ImageChops.subtract(inner, ImageChops.offset(inner, 0, SS))   # 안쪽 윗선의 하이라이트
        im.paste(flat(white), (0, 0), edge.point(lambda v: round(v * min(1, gloss * 2))))
    if glow:   # 아래쪽 반사광
        im.paste(flat(mix(top, white, 0.35)), (0, 0), ImageChops.multiply(inner, ramp(lambda y: glow * (y - 0.6) / 0.4 if y > 0.6 else 0)))
    if corner:   # 네 모서리 덧쇠와 못 (9-슬라이스 여백 16px 안이라 늘어나지 않음)
        def brace(g):   # g = 어두운 외곽선만큼 부풀림
            z = Image.new("L", (n, n), 0)
            d = ImageDraw.Draw(z)
            pt = lambda *q: [(x * SS, y * SS) for x, y in q]
            d.polygon(pt((0, 0), (15 + g, 0), (13 + g, 5 + g), (9.5 + g, 5 + g), (9.5 + g, 9.5 + g), (5 + g, 9.5 + g), (5 + g, 13 + g), (0, 15 + g)), fill=255)
            if not g:   # 못 자리
                d.ellipse([4.6 * SS, 4.6 * SS, 7.6 * SS, 7.6 * SS], fill=70)
            z = ImageChops.lighter(z, z.transpose(Image.FLIP_LEFT_RIGHT))
            return ImageChops.multiply(ImageChops.lighter(z, z.transpose(Image.FLIP_TOP_BOTTOM)), mask(1.5, lip))
        im.paste(flat(mix(bottom, black, 0.6)), (0, 0), brace(1))
        im.paste(grad([mix(corner, white, 0.6), corner, mix(corner, black, 0.2), mix(corner, black, 0.4), corner]), (0, 0), brace(0))
    im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


METAL = (226, 178, 92)
rich("panel", (31, 38, 80), (22, 27, 60), METAL, corner=METAL, rim_w=2.4, shine=0.25)
rich("panel_bar", (36, 44, 92), (20, 24, 54), (96, 110, 178), rim_w=1.2)   # 아래 메뉴 판 (금테는 본문 판에만)
rich("panel_in", (33, 40, 84), (22, 27, 60), (33, 40, 84), rim_w=1.0, shine=0.0)   # 본문 판의 안쪽 (메뉴마다 색조를 곱함)
_p = Image.open(os.path.join(OUT, "panel.png"))   # 금테만 남긴 틀 (색조를 곱하지 않음)
_m = Image.new("L", (48 * SS, 48 * SS), 255)
ImageDraw.Draw(_m).rounded_rectangle([5 * SS, 5 * SS, 43 * SS - 1, 43 * SS - 1], 6 * SS, fill=0)
_d = ImageDraw.Draw(_m)
for _x in (0, 1):   # 모서리 덧쇠는 남김
    for _y in (0, 1):
        for _w, _h in ((15, 6), (10.5, 10.5), (6, 15)):
            _d.rectangle([(48 - _w if _x else 0) * SS, (48 - _h if _y else 0) * SS, (48 if _x else _w) * SS, (48 if _y else _h) * SS], fill=255)
_p.putalpha(ImageChops.multiply(_p.getchannel("A"), _m.resize((48, 48), Image.LANCZOS)))
_p.save(os.path.join(OUT, "panel_rim.png"))
card("panel_light", (66, 75, 126), (46, 53, 94), (143, 155, 216), (30, 35, 68))
rich("btn", (74, 124, 236), (30, 56, 156), (156, 190, 250), lip=3, gloss=0.3, glow=0.35)
rich("btn_hover", (98, 146, 250), (44, 74, 180), (255, 220, 120), lip=3, gloss=0.32, glow=0.35)
rich("btn_pressed", (240, 164, 40), (214, 124, 20), (255, 232, 150), outline=(60, 30, 6), lip=1, gloss=0.12)
rich("btn_gold", (255, 196, 66), (196, 92, 8), (255, 238, 176), outline=(60, 30, 6), lip=3, gloss=0.4, glow=0.15)
rich("btn_pay", (88, 206, 104), (30, 124, 58), (196, 246, 190), outline=(8, 40, 20), lip=3, gloss=0.3, glow=0.25)   # 원화 결제
rich("btn_sub", (92, 104, 166), (62, 72, 128), (160, 172, 222), lip=3, gloss=0.12)
card("btn_disabled", (32, 38, 74), (36, 42, 80), (20, 24, 50), (26, 31, 62), shadow=0, r=9)   # 조건 때문에 막힘: 얕게 파인 자리
card("panel_head", (88, 100, 164), (60, 70, 128), (176, 188, 240), (36, 42, 82))   # 화면마다 하나뿐인 머리 카드
card("btn_poor", (44, 49, 86), (40, 45, 80), (96, 108, 176), (96, 108, 176), shadow=0, r=9)   # 재화가 모자람: 두께도 광택도 없음
rich("chip", (12, 14, 34), (28, 33, 68), (150, 132, 96), r=14, rim_w=1.2)
rich("tab_on", (94, 108, 224), (42, 48, 136), METAL, gloss=0.25, glow=0.35)
rich("tab_off", (40, 47, 96), (25, 30, 66), (78, 90, 148))
rich("slot", (13, 16, 38), (24, 29, 62), (150, 132, 96), r=10, rim_w=1.4)   # 아이콘 칸
rich("card_white", (226, 226, 234), (128, 128, 142), (255, 255, 255), outline=(36, 36, 46), gloss=0.2)


def tile(name, **kw):   # 등급 칸 (흰색 → 화면에서 등급 색을 곱함): 어두운 바탕, 그림 뒤만 밝은 둥근 빛, 굵은 테두리
    rich(name, (58, 58, 64), (34, 34, 40), (255, 255, 255), outline=(14, 14, 20), r=10, size=128, rim_w=3.0, **kw)
    p = os.path.join(OUT, name + ".png")
    im = Image.open(p)
    glow = Image.radial_gradient("L").resize((150, 140)).point(lambda v: round(max(0, 1 - v / 150) ** 1.4 * 150))
    m = Image.new("L", im.size, 0)
    m.paste(glow, (-11, -20))
    inner = Image.new("L", im.size, 0)
    ImageDraw.Draw(inner).rounded_rectangle([6, 6, 121, 121], 6, fill=255)
    if kw:   # 높은 등급: 안쪽에 가는 테를 하나 더. 모서리 장식은 빛으로 덮지 않음
        ImageDraw.Draw(im).rounded_rectangle([7, 7, 120, 120], 5, outline=(190, 190, 200, 255))
        d = ImageDraw.Draw(inner)
        for x in (0, 113):
            for y in (0, 113):
                d.rectangle([x, y, x + 14, y + 14], fill=0)
    im.paste(Image.new("RGB", im.size, (235, 235, 240)), (0, 0), ImageChops.multiply(m, inner))
    im.save(p)


tile("tile")
tile("tile_hi", corner=(255, 255, 255))


def pill(name, stops, inset=0):   # 16x16 막대 조각. stops = 16줄의 색
    n = 16 * SS
    m = Image.new("L", (n, n), 0)
    ImageDraw.Draw(m).rounded_rectangle([inset * SS, inset * SS, n - 1 - inset * SS, n - 1 - inset * SS], (3 - inset) * SS, fill=255)
    im = Image.new("RGBA", (n, n), stops[8] + (0,))
    g = Image.new("RGB", (1, 16))
    for y in range(16):
        g.putpixel((0, y), stops[y])
    im.paste(g.resize((n, n), Image.NEAREST), (0, 0), m)
    im.resize((16, 16), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))


def bar():   # 진행 막대. 채움은 흰색이라 화면에서 색을 곱하고, 둘레 1px 을 비워 홈 안에 들어감
    v = [round(240 - y) if y < 8 else round(196 - 5 * (y - 8)) for y in range(16)]   # 위 절반은 밝은 유리면, 아래는 어둡게
    v[1] = v[2] = 255
    pill("bar_fill", [(q, q, q) for q in v], 1)
    pill("bar_bg", [(3, 4, 10), (4, 5, 13), (6, 8, 18)] + [(10, 12, 26)] * 12 + [(52, 60, 104)])   # 위는 그림자, 아래 끝은 빛 받는 턱


bar()
print("ok")
