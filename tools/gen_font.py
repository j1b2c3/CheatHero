# Added: 게임 글꼴 만들기 — Windows 에 들어 있는 Noto Sans KR 가변 글꼴(SIL OFL 1.1)을 굵기 800 으로 고정, 필요한 글자만 남기고 줄 높이를 줄임
# python tools/gen_font.py → assets/fonts/NotoSansKR-ExtraBold.ttf (라이선스: NotoSansKR_LICENSE.txt)
import os
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "fonts", "NotoSansKR-ExtraBold.ttf")
f = TTFont(r"C:/Windows/Fonts/NotoSansKR-VF.ttf")
assert "Open Font License" in f["name"].getDebugName(13)
f = instantiateVariableFont(f, {"wght": 800})
o = subset.Options()
o.layout_features = ["kern", "liga", "calt", "ccmp", "locl"]
o.name_IDs = ["*"]
o.hinting = False
s = subset.Subsetter(o)
R = [(0x20, 0x250), (0x2000, 0x2070), (0x20A0, 0x20C0), (0x2100, 0x2800), (0x3000, 0x3200), (0xAC00, 0xD7A4), (0xFF00, 0xFFEF)]
s.populate(unicodes={c for a, b in R for c in range(a, b)})
s.subset(f)
for r in f["name"].names:
    if r.nameID in (1, 16):
        r.string = "Noto Sans KR Game"
    if r.nameID == 4:
        r.string = "Noto Sans KR Game ExtraBold"
em = f["head"].unitsPerEm
up, down = round(em * 0.98), round(em * 0.24)   # 줄 높이 1.45 → 1.22 배 (Galmuri 에 맞춰 둔 화면이 넘치지 않게)
h, o2 = f["hhea"], f["OS/2"]
h.ascent, h.descent, h.lineGap = up, -down, 0
o2.sTypoAscender, o2.sTypoDescender, o2.sTypoLineGap = up, -down, 0
o2.usWinAscent, o2.usWinDescent = up, down
f.save(OUT)
print("ok", os.path.getsize(OUT))
