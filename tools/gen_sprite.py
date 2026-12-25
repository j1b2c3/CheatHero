# Added: C-341 — 전투용 도트 캐릭터를 새로 그림 (일러스트는 의상·색만 참고, 그림을 줄이거나 덧그리지 않음)
#   COMFY_IN=<ComfyUI 입력 폴더> [SEED=] python tools/gen_sprite.py <원본 폴더> [이름 일부...]
#   사용자 예시(2026-12-25): 머리가 큰 SD 비율, 얼굴이 보이는 비스듬한 오른쪽 방향, 짙은 테두리, 서 있기와 공격 동작
#     1) 모두 같은 몸 틀(머리끝~발끝 같은 키) 위에서 의상만 바꿔 그림 → <원본 폴더>/<이름>.png, 공격은 <이름>_atk.png (있으면 건너뜀)
#     2) 8px 를 한 칸으로 옮기고 색을 COLORS 개로 줄임 → assets/pixel/px_<이름>.png (칸 수가 모두 같고 발밑·몸 가운데가 같은 자리)
import json, os, re, sys, time, urllib.request
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(__file__))
import gen_art as G

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "pixel")
W, H, CELL, COLORS, LINE = 832, 832, 8, 24, (26, 20, 34)
C = {"white": (238, 238, 242), "cream": (236, 226, 204), "black": (44, 42, 52), "grey": (120, 124, 136), "silver": (188, 196, 210), "gold": (214, 168, 70), "bronze": (170, 120, 60),
     "red": (196, 44, 46), "wine": (120, 28, 40), "crimson": (170, 30, 40), "orange": (232, 120, 40), "peach": (240, 170, 140), "pink": (240, 160, 180), "yellow": (240, 205, 90),
     "blonde": (240, 214, 140), "brown": (112, 72, 44), "tan": (186, 140, 90), "green": (50, 110, 72), "dgreen": (34, 72, 56), "mint": (160, 214, 180), "teal": (40, 120, 116),
     "blue": (52, 92, 180), "navy": (40, 52, 100), "sky": (160, 206, 236), "purple": (92, 62, 140), "lav": (196, 180, 226), "skin": (238, 200, 172), "dark": (150, 100, 66)}
M, F = "1boy, handsome adult man, ", "1girl, beautiful adult woman, "
# 이름: [성별, 머리색, 윗옷, 다리, 신발, 긴 치마?, 의상과 무기]
S = {
    "hero": [M, "brown", "silver", "navy", "brown", 0, "hero knight, short brown hair, gold circlet, silver breastplate, blue sleeves, long blue tabard, dark blue pants, brown boots, red scarf, long flowing red cape, holding longsword"],
    "c01": [M, "brown", "brown", "navy", "brown", 0, "swordsman, short brown hair, tan scarf, brown leather armor, blue pants, brown boots, holding steel sword"],
    "c01_cos": [M, "brown", "blue", "cream", "black", 0, "straw hat, tan scarf, blue vest over white shirt, red sash, white loose pants, black shoes, holding steel sword"],
    "c02": [F, "blonde", "green", "brown", "tan", 0, "archer, long blonde hair, green dress tunic with short white skirt, brown corset, green short cape, brown tights, tan knee boots, holding wooden longbow"],
    "c02_cos": [F, "blonde", "white", "white", "white", 1, "archer, long blonde hair, flower crown, white long dress with sleeves, purple ribbon, pale green shawl, holding wooden longbow"],
    "c03": [F, "cream", "white", "white", "white", 1, "priestess, white hood, long cream hair, long white robe with gold trim, holding staff with blue crystal"],
    "c03_cos": [F, "white", "white", "black", "black", 1, "nun, long white hair, white blouse, long black skirt, holding staff with gold cross and blue gem"],
    "c04": [M, "dgreen", "dgreen", "black", "brown", 0, "rogue, dark green hood and short cape, black leather outfit, brown gloves and boots, holding dagger"],
    "c04_cos": [M, "black", "black", "black", "black", 0, "rogue, black wide brim pointed hat, black long cloak, black outfit with belts, black boots, holding dagger"],
    "c05": [M, "brown", "black", "navy", "black", 0, "warrior, long dark brown hair, muscular, dark plate armor, navy pants, dark boots, holding sword and round wooden shield"],
    "c05_cos": [M, "brown", "brown", "cream", "black", 0, "warrior, bear head fur hood, brown fur cloak, leather armor, white pants, black boots, holding round wooden shield"],
    "c11": [M, "orange", "blue", "silver", "silver", 0, "knight, auburn hair, steel plate armor, blue tabard with white cross, armored legs, holding lance and kite shield"],
    "c11_cos": [M, "orange", "white", "white", "silver", 0, "knight, auburn hair, white and silver ceremonial armor, long white cape, holding sword and white kite shield"],
    "c12": [F, "red", "red", "black", "black", 0, "fire mage, long red hair, large red witch hat, red mage dress with wide sleeves, brown corset, white short skirt, black tights, long red open overskirt, black knee boots, holding wooden staff with red crystal"],
    "c12_cos": [F, "red", "white", "red", "red", 1, "fire mage, long red hair, large red witch hat, white and red kimono, long red skirt, holding staff with flame"],
    "c13": [M, "dgreen", "brown", "dgreen", "brown", 0, "hunter, dark green hood, brown leather armor, dark green coat and pants, brown boots, holding longbow"],
    "c13_cos": [M, "dgreen", "white", "dgreen", "brown", 0, "hunter, white fur hood, long white winter coat, dark green pants, brown boots, holding longbow"],
    "c14": [F, "orange", "brown", "navy", "brown", 0, "blacksmith, orange ponytail, brass goggles on head, cropped brown leather jacket, white top, tool belt, dark blue pants, brown boots, holding large steel war hammer"],
    "c14_cos": [F, "orange", "orange", "cream", "orange", 1, "blacksmith, orange ponytail, goggles on head, orange blouse, long cream dress skirt, holding large steel war hammer"],
    "c15": [F, "mint", "green", "cream", "brown", 1, "herbalist, green braided hair, white headscarf, green bodice, white sleeves, long beige skirt, holding wooden ring staff with leaves"],
    "c15_cos": [F, "mint", "yellow", "cream", "brown", 1, "herbalist, green hair, white headscarf, yellow blouse, long white apron dress, brown shoes, holding wooden ring staff with leaves"],
    "c16": [M, "black", "red", "white", "red", 0, "martial artist, black spiky hair, red martial arts jacket, black belt, white pants, red shoes, black gauntlets, fists raised, fighting stance, unarmed"],
    "c16_cos": [M, "black", "white", "orange", "black", 0, "martial artist, black spiky hair, white martial arts uniform with orange fur collar, black belt, orange tiger stripe pants, black gauntlets, fists raised, fighting stance, unarmed"],
    "c17": [M, "blonde", "teal", "black", "brown", 0, "bard, wavy blonde hair, teal beret, white shirt, teal short cape, dark pants, brown boots, playing wooden lute"],
    "c17_cos": [M, "blonde", "navy", "white", "brown", 0, "bard, wavy blonde hair, navy beret, navy coat with gold trim, navy cape, white pants, playing wooden lute"],
    "c21": [M, "silver", "silver", "silver", "silver", 0, "knight, short silver hair, shining silver plate armor, long blue cape, holding silver longsword"],
    "c21_cos": [M, "silver", "black", "black", "black", 0, "dark knight, short silver hair, black plate armor, dark red cape, holding longsword"],
    "c22": [F, "mint", "white", "cream", "brown", 1, "wind mage, long mint green hair, gold circlet, white blouse, long cream skirt, holding gold staff with green crystal"],
    "c22_cos": [F, "mint", "sky", "sky", "sky", 1, "wind mage, long mint green hair, straw hat, long light blue summer dress, white shawl, holding gold staff with green crystal"],
    "c23": [M, "black", "black", "black", "black", 0, "ninja, black hair, black ninja outfit, long black scarf, holding short sword"],
    "c23_cos": [M, "navy", "navy", "white", "black", 0, "ninja, dark navy hair, white fox mask on side of head, dark blue kimono, white wide hakama pants, sandals, holding katana"],
    "c24": [F, "pink", "white", "cream", "cream", 1, "healer, long pink hair, white angel wings on back, long white and gold robe, holding gold staff with blue crystal"],
    "c24_cos": [F, "pink", "white", "white", "white", 1, "healer, long pink hair, white nurse cap with red cross, long white nurse dress, short white cape, holding red staff with blue crystal"],
    "c25": [M, "wine", "black", "black", "red", 0, "berserker, long dark red hair, muscular, black spiked plate armor with red trim, red loincloth, holding huge red and black battle axe"],
    "c25_cos": [M, "red", "red", "black", "brown", 0, "pirate captain, red hair, black tricorn hat with skull, red and black long coat with gold trim, black pants, brown boots, holding battle axe"],
    "c26": [F, "black", "silver", "white", "silver", 0, "battle nun, long black hair, white nun veil, silver breastplate, long white open skirt, brown tights, silver boots, holding large silver kite shield"],
    "c26_cos": [F, "black", "white", "white", "white", 1, "battle nun, black hair, white nun veil, long white ceremonial robe with gold trim, holding large silver greatsword"],
    "c27": [F, "navy", "white", "blue", "blue", 1, "shrine maiden, long dark blue hair, large white ribbon, white kimono top with wide sleeves, long blue hakama skirt, holding red folding fan"],
    "c27_cos": [F, "navy", "white", "sky", "navy", 1, "shrine maiden, long dark blue hair, white sleeveless kimono, light blue long hakama skirt, holding blue folding fan"],
    "c28": [M, "orange", "brown", "teal", "brown", 0, "alchemist, messy orange hair, brass goggles on head, brown long coat, teal pants, brown boots, holding yellow potion flask"],
    "c28_cos": [M, "orange", "white", "black", "black", 0, "alchemist, messy orange hair, brass goggles on head, long white lab coat, black shirt and pants, black shoes, holding yellow potion flask"],
    "c31": [F, "orange", "red", "black", "gold", 0, "swordmaster, long orange ponytail, red open coat, black high collar top, gold pauldron, black wide hakama pants, gold boots, holding flaming katana"],
    "c31_cos": [F, "orange", "white", "red", "red", 1, "swordmaster, long orange ponytail, white hanbok jacket, long red and white skirt, holding flaming katana"],
    "c32": [M, "purple", "purple", "black", "black", 0, "archmage, purple hair, glasses, purple wizard hat with stars, purple coat with gold trim, black pants, black boots, holding wooden star staff"],
    "c32_cos": [M, "purple", "navy", "navy", "black", 0, "archmage, purple hair, glasses, navy academy uniform with gold trim, dark red cape, holding gold star staff"],
    "c33": [F, "blonde", "gold", "cream", "gold", 1, "holy knight, very long golden hair, circlet, gold breastplate and pauldrons, long white skirt, white cape, holding silver sword"],
    "c33_cos": [F, "blonde", "white", "white", "white", 1, "holy knight, long golden hair, tiara, white wedding ball gown with gold trim, bridal veil, holding long spear"],
    "c34": [F, "silver", "white", "white", "white", 0, "star archer, long pale silver hair, white long coat with gold trim, teal inner cape, brown belts, white pants, white armored boots, holding wooden longbow"],
    "c34_cos": [F, "silver", "blue", "white", "white", 0, "star archer, long pale silver hair, blue vest, white jacket with blue coat tails, white pants, white boots, holding silver blue longbow"],
    "c35": [M, "blonde", "green", "green", "black", 0, "merchant prince, blonde hair, tall black top hat with gold band, green coat with gold trim, green cape, green pants, black shoes, holding golden dagger"],
    "c35_cos": [M, "blonde", "black", "black", "black", 0, "casino dealer, blonde hair, black vest, white shirt, bow tie, black pants, holding golden dagger"],
    "c36": [F, "silver", "navy", "navy", "navy", 1, "moon priestess, long silver hair, circlet, long dark blue robe, white sash, holding crescent moon staff"],
    "c36_cos": [F, "silver", "navy", "navy", "navy", 1, "moon priestess, long silver hair, dark blue ball gown with white front and silver embroidery, holding crescent moon staff with blue orb"],
    "c37": [M, "navy", "silver", "navy", "silver", 0, "ice knight, short dark blue hair, silver plate armor with white fur, blue tabard, holding ice crystal sword and ice crystal shield"],
    "c37_cos": [M, "navy", "white", "black", "white", 0, "ice knight, short dark blue hair, long white military coat, black pants, white boots, holding ice crystal shield"],
    "c38": [F, "pink", "cream", "brown", "white", 0, "musician, long wavy pink hair, white and gold short dress, long white open overskirt, brown tights, white boots, playing golden harp"],
    "c38_cos": [F, "pink", "black", "black", "black", 0, "musician, long wavy pink hair, black tailcoat suit, white shirt, black pants, black shoes, playing golden harp"],
    "c41": [F, "yellow", "silver", "black", "silver", 0, "lightning knight, short yellow bob hair, silver circlet, silver armor, white and navy long coat with yellow lining, black pants, silver armored boots, holding greatsword with red grip"],
    "c41_cos": [F, "yellow", "silver", "silver", "silver", 0, "lightning knight, short yellow bob hair, silver circlet, full silver plate armor with gold trim, yellow cape, holding greatsword"],
    "c42": [F, "silver", "sky", "sky", "white", 1, "ice queen, long silver hair, ice crystal crown, pale blue high collar ball gown, long skirt, blue long cape with white fur collar, white boots, holding ice crystal scepter"],
    "c42_cos": [F, "silver", "white", "white", "white", 1, "ice queen, long silver hair, ice crystal crown, white ball gown with puffy sleeves, white gloves, holding ice crystal scepter"],
    "c43": [M, "wine", "crimson", "black", "crimson", 0, "dragon knight, dark red hair, red dragon horns, crimson plate armor with gold trim, dark cape, black pants, crimson boots, holding red dragon spear"],
    "c43_cos": [M, "red", "black", "black", "black", 0, "dragon knight, long red hair, red dragon horns, black dragon scale armor with red trim, black and red cape, holding red dragon spear"],
    "c44": [F, "blonde", "white", "cream", "cream", 1, "high priestess, long blonde hair, white veil, golden sun halo crown, long white robe with gold trim, holding gold scepter with red gem"],
    "c44_cos": [F, "blonde", "cream", "cream", "cream", 1, "high priestess, long blonde hair, golden halo, small white angel wings on back, cream ball gown, holding gold scepter"],
    "c45": [F, "mint", "green", "mint", "mint", 1, "fairy queen, long mint hair, flower crown, pointed ears, green butterfly wings on back, long green and white gown, holding flower scepter"],
    "c45_cos": [F, "blonde", "pink", "pink", "pink", 1, "fairy queen, long blonde hair, gold crown, pointed ears, pink butterfly wings on back, long pink and white gown, holding gold scepter"],
    "c46": [M, "brown", "bronze", "brown", "bronze", 0, "heavy knight, dark skin, long brown hair, muscular, bronze armor, brown pants, bronze boots, holding huge stone shield and orange sword"],
    "c46_cos": [M, "brown", "gold", "gold", "gold", 0, "heavy knight, dark skin, long brown hair, muscular, full golden plate armor, long red sash, holding huge golden shield"],
    "c47": [F, "dgreen", "white", "green", "green", 1, "world tree priestess, very long dark green hair, leaf crown, white blouse, long green dress, holding wooden branch staff with leaves"],
    "c47_cos": [F, "dgreen", "white", "white", "white", 1, "world tree priestess, very long dark green hair, leaf crown, long white robe, white fur shawl, blue trim, holding wooden branch staff with green gem"],
    "c51": [F, "lav", "purple", "black", "black", 0, "time witch, long lavender hair, large dark purple witch hat, dark purple high collar dress with wide sleeves, black corset, purple ruffled skirt, black tights, long open overskirt, black knee boots, holding staff with gold clock gear"],
    "c51_cos": [F, "lav", "black", "black", "black", 1, "time witch, long lavender hair, large black witch hat with red rose, long black gothic dress, holding staff with purple orb"],
    "c52": [M, "yellow", "gold", "white", "gold", 0, "sun king, long golden hair, sun crown, golden plate armor, red cape, red tabard, white pants, golden boots, holding golden sword"],
    "c52_cos": [M, "yellow", "white", "white", "gold", 0, "sun king, long golden hair, golden sun halo crown, white coat with gold trim, white pants, holding golden sword"],
    "c53": [M, "white", "black", "black", "black", 0, "gambler, white hair, black top hat with red band, black long coat with red lining, red vest, black pants, holding playing cards"],
    "c53_cos": [M, "white", "white", "white", "black", 0, "gambler, white hair, black top hat with red band, white tuxedo with tailcoat, red bow tie, white pants, black shoes, holding playing cards"],
    "c54": [F, "silver", "blue", "white", "silver", 0, "valkyrie, long silver hair, silver winged helmet, golden wings on back, silver and blue armor, white pleated skirt, white leggings, silver armored boots, holding golden round shield"],
    "c54_cos": [F, "silver", "white", "white", "white", 0, "valkyrie, long silver hair, golden winged helmet, golden wings on back, long white military coat with gold trim, white pants, white boots, holding golden shield"],
    "c55": [F, "blonde", "white", "red", "white", 1, "goddess of life, very long blonde hair, golden branch crown, white long gown with long red cape, holding golden rose scepter"],
    "c55_cos": [F, "pink", "white", "peach", "peach", 1, "goddess of life, very long pink hair, branch crown with roses, peach gradient long gown, white shawl, holding golden star scepter"],
}
POS = "(chibi:0.9), (mature, slender body, long legs:1.1), (pixel art:1.2), jrpg gacha game battle sprite, beautiful mature anime face, large detailed colorful eyes, long eyelashes, elegant, cool, highly detailed ornate costume, detailed flowing hair, thick dark outline, clean cel shading, "
POSE = ", solo, three-quarter view, body turned to the side, looking to the side, %s, standing on both feet, legs apart, full body, head to toe, simple background, plain flat grey background, "
ACT = {"": "(dynamic battle stance, wide stance:1.1), confident expression, light smile, holding weapon low, hair and clothes flowing in wind", "_atk": "(attacking, lunging forward, %s, dynamic action pose:1.2), open mouth, determined expression, hair and clothes flowing"}
NEG = "nsfw, cleavage, bare legs, midriff, underwear, swimsuit, child, loli, shota, baby face, toddler, chubby, big head, sharp teeth, fangs, white eyes, blank eyes, angry, bare shoulders, side slit, inset, multiple characters, worst quality, low quality, bad anatomy, bad hands, extra limbs, extra weapon, floating weapon, multiple views, 2girls, 2boys, back view, crouching, sitting, 3d, painterly, ground, floor, shadow, slash effect, sword trail, sparks, motion lines, speech bubble, text, watermark, signature, oversaturated, blurry, cropped"


KEY = (150, 150, 156)   # 바탕: 색을 물들이지 않는 회색 (초록·분홍 바탕은 피부와 갑옷까지 물들임)


def arm(d, t, x, act):   # 손에 든 무기: 앞쪽 아래(공격은 앞쪽 위)로 뻗어 얼굴을 가리지 않게
    w = t[t.rfind("holding") if "holding" in t else len(t):]
    c = C["sky"] if "ice" in w else C["gold"] if "gold" in w else C["red"] if re.search("red dragon|red staff", w) else C["brown"] if re.search("wooden|branch|hammer|axe|flower", w) else C["silver"]
    hx, hy = (x + 161, 461) if act else (x + 104, 531)
    shield = "shield" in w
    if shield and re.search("sword|lance", w):   # 방패를 앞에, 무기는 뒷손에
        d.line((x - 100, 525, x - 280, 430 if act else 620), C["silver"], 24)
    elif re.search("sword|katana", w):
        d.line((hx - 10, hy, x + (350 if act else 290), 410 if act else 650), c, 40 if "great" in w else 24)
    elif "dagger" in w:
        d.line((hx, hy, x + (270 if act else 190), 460 if act else 620), c, 20)
    elif "bow" in w:
        d.arc((hx - 110, hy - 140, hx + 40, hy + 140), -75, 75, c, 16)
        d.line((hx - 60, hy, hx + 90, hy), C["silver"], 8)
    elif re.search("staff|scepter|spear|lance|hammer|axe", w):
        e = (x + 340, 400) if act else (x + 190, 320)
        d.line((x + 40, 520, *e) if act else (x + 70, 730, *e), c, 18)
        n = 46 if re.search("hammer|axe", w) else 28
        d.ellipse((e[0] - n, e[1] - n, e[0] + n, e[1] + n), C["silver"] if n > 30 or "spear" in w else c)
    elif re.search("fan|cards|flask", w):
        d.ellipse((hx - 20, hy - 50, hx + 60, hy + 30), C["yellow"] if "flask" in w else C["red"] if "red" in w else C["sky"] if "blue" in w else C["white"])
    if shield:
        m = 110 if re.search("huge|large|kite", w) else 80
        d.ellipse((hx - m * 0.7, hy - m, hx + m * 0.7, hy + m), C["gold"] if "gold" in w else C["sky"] if "ice" in w else C["brown"] if "wooden" in w else C["silver"])


def body(s, act):   # 모두가 쓰는 SD 몸 틀: 얼굴이 오른쪽 앞을 봄, 머리끝 190 ~ 발끝 780
    im = Image.new("RGB", (W, H), KEY)
    d = ImageDraw.Draw(im)
    hair, top, leg, boot = [C[k] for k in s[1:5]]
    sk = C["dark"] if "dark skin" in s[6] else C["skin"]
    x, q = 400, (24 if act else 0)   # 몸 가운데, 공격할 때 앞으로 기운 만큼
    a, b = (125, 140) if act else (92, 112)
    t = s[6]
    f = 60 if act else 0   # 공격할 때 뒤로 더 날림
    cape = re.search(r"(\w+)(?: \w+)? (?:cape|cloak|coat|overskirt)", t)
    if cape:   # 뒤로 날리는 망토
        c = re.search("|".join(C), cape[0])
        d.polygon([(x - 50, 415), (x + 30, 415), (x - 70, 740), (x - 190 - f, 720 - f)], C[c[0]] if c else top)
    if re.search("wings", t):   # 등 뒤 날개
        d.polygon([(x - 30, 520), (x - 90, 250), (x - 250, 190), (x - 230, 400), (x - 130, 560)], C["gold"] if "golden wings" in t else C["pink"] if "pink butterfly" in t else C["mint"] if "butterfly" in t else C["white"])
    if s[0] == F and not re.search("short yellow|hood", t) or re.search("long (golden|red|dark|brown)[a-z ]*hair", t):   # 뒤로 날리는 긴 머리
        d.polygon([(x - 120 + q, 300), (x - 40 + q, 300), (x - 60, 560), (x - 190 - f, 600 - f), (x - 170 - f, 500 - f)], hair)
    if s[5]:   # 긴 치마
        d.polygon([(x - 46, 540), (x + 46, 540), (x + 100, 770), (x - 120, 770)], leg)
        d.polygon([(x - 50, 762), (x + 60, 762), (x + 76, 780), (x - 60, 780)], boot)
    else:
        d.line((x - 24, 585, x - b, 745), leg, 44)
        d.line((x + 24, 585, x + a, 745), leg, 44)
        d.polygon([(x - b - 30, 715), (x - b + 24, 715), (x - b + 40, 780), (x - b - 34, 780)], boot)
        d.polygon([(x + a - 28, 715), (x + a + 26, 715), (x + a + 52, 780), (x + a - 30, 780)], boot)
    d.polygon([(x - 66, 408), (x + 66, 408), (x + 40, 510), (x + 54, 600), (x - 54, 600), (x - 40, 510)], top)   # 어깨 넓고 허리 잘록
    d.line((x - 50 + q, 430, x - 100, 525), top, 32)
    d.line((x + 50 + q, 430, x + (150 if act else 98), 460 if act else 525), top, 32)
    d.ellipse((x + (142 if act else 86), 443 if act else 513, x + (178 if act else 122), 479 if act else 549), sk)
    arm(d, t, x, act)
    d.ellipse((x - 110 + q, 190, x + 100 + q, 398), hair)
    d.polygon([(x - 42 + q, 275), (x + 90 + q, 275), (x + 88 + q, 350), (x + 52 + q, 404), (x + 26 + q, 400), (x - 34 + q, 350)], sk)
    if re.search("witch hat|wizard hat|pointed hat", t):
        d.polygon([(x - 78 + q, 250), (x + 78 + q, 250), (x - 20 + q, 70), (x - 62 + q, 95)], top)
        d.ellipse((x - 170 + q, 220, x + 160 + q, 288), top)
    elif "top hat" in t:
        d.rectangle((x - 80 + q, 110, x + 70 + q, 250), C["black"])
        d.ellipse((x - 135 + q, 225, x + 125 + q, 275), C["black"])
    elif "straw hat" in t or "tricorn" in t:
        d.ellipse((x - 80 + q, 160, x + 70 + q, 290), C["tan"] if "straw" in t else C["black"])
        d.ellipse((x - 170 + q, 225, x + 160 + q, 295), C["tan"] if "straw" in t else C["black"])
    for e in (x + 12 + q, x + 66 + q):   # 두 눈이 오른쪽으로 치우쳐 얼굴 방향을 정함
        d.ellipse((e - 11, 318, e + 11, 346), (50, 50, 90))
    return im.filter(ImageFilter.GaussianBlur(4))


def draw(name, raw, seed, dn):
    act = "_atk" if name.endswith("_atk") else ""
    s = S[name.removesuffix("_atk")]
    fn = "sp_%s.png" % name
    body(s, act).save(os.path.join(os.environ["COMFY_IN"], fn))
    g = G.graph(G.Q + "absurdres, highres, " + POS + s[0] + s[6] + POSE % (ACT[act] % ("drawing bow, aiming arrow" if "bow" in s[6].split("holding")[-1] else "casting magic, thrusting staff forward" if re.search("staff|scepter|harp|lute|fan|cards|flask", s[6][-45:]) else "punching" if "unarmed" in s[6] else "attacking with weapon forward") if act else ACT[act]) + "intricate details, rich shading", NEG, W, H, seed, fn, dn)
    g["5"]["inputs"]["cfg"] = 4   # 5면 색이 타서 피부가 노랗게 됨
    for n, c in (("6", "VAEDecodeTiled"), ("9", "VAEEncodeTiled")):   # 게임과 그래픽 메모리를 나눠 쓸 때 여기서 1~2분씩 멈추던 것
        g[n]["class_type"] = c
        g[n]["inputs"].update(tile_size=512, overlap=64, temporal_size=64, temporal_overlap=8)
    # 1.5배로 키워 한 번 더 그림 (장식·눈이 또렷해짐)
    g["20"] = {"class_type": "LatentUpscale", "inputs": {"samples": ["5", 0], "upscale_method": "bislerp", "width": 1248, "height": 1248, "crop": "disabled"}}
    g["21"] = {"class_type": "KSampler", "inputs": {**g["5"]["inputs"], "latent_image": ["20", 0], "denoise": 0.5, "cfg": 4, "steps": 14}}
    g["6"]["inputs"]["samples"] = ["21", 0]
    r = G.post("/prompt", {"prompt": g})["prompt_id"]
    while True:
        time.sleep(0.3)
        k = json.loads(urllib.request.urlopen(G.URL + "/history/" + r).read())
        if r in k:
            break
    i = [i for o in k[r]["outputs"].values() for i in o.get("images", [])][0]
    u = "%s/view?filename=%s&subfolder=%s&type=%s" % (G.URL, i["filename"], i["subfolder"], i["type"])
    Image.open(urllib.request.urlopen(u)).convert("RGB").save(raw + ".tmp", "PNG")
    os.replace(raw + ".tmp", raw)   # 중간에 멈춰도 잘린 그림이 남지 않게


N = int(os.environ.get("N", "112"))   # 한 변의 도트 수 (몸 키 약 80칸)


def mask(a):   # 가장자리에서 이어진 회색 바탕과, 팔·다리 사이에 갇힌 바탕을 걷어 냄
    k = np.median(np.concatenate([a[:6].reshape(-1, 3), a[:, :6].reshape(-1, 3), a[:, -6:].reshape(-1, 3)]), axis=0)
    sat = a.max(-1) - a.min(-1)
    near = np.abs(a - k).max(-1)
    lab, _ = nd.label((near < 22) & (sat < 34))
    sz = np.bincount(lab.ravel())
    sz[0] = 0
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    ok = np.zeros(len(sz), bool)
    ok[edge[edge > 0]] = True
    for n in np.nonzero(sz > 700)[0]:   # 갇힌 곳은 바탕과 똑같이 고른 색일 때만 (회색 갑옷은 남김)
        ok[n] |= near[lab == n].mean() < 7
    bg = ok[lab]
    y = np.nonzero((~bg).any(1))[0]
    y = y[-1] - (y[-1] - y[0]) // 8   # 발치: 바탕보다 어두운 회색 바닥 그림자까지
    low = (near < 85) & (sat < 40) | bg
    low[:y] = False
    lab, _ = nd.label(low)
    hit = np.unique(lab[bg & low])
    bg |= np.isin(lab, hit[hit > 0])
    return ~nd.binary_dilation(bg, iterations=2), a


def dots(im, colors=COLORS):   # N×N 칸으로 옮기고 색은 colors 개만
    big = N * CELL
    im = im.convert("RGB").resize((big, big), Image.LANCZOS)
    a = np.asarray(im).astype(int)
    fg, a = mask(a)
    lab, n = nd.label(fg)   # 떨어진 조각 (반짝임·베기 자국): 몸에서 멀거나 아주 작으면 버림
    sz = nd.sum(fg, lab, range(1, n + 1))
    far = nd.minimum(nd.distance_transform_edt(lab != np.argmax(sz) + 1), lab, range(1, n + 1))
    fg = np.isin(lab, [j + 1 for j in range(n) if sz[j] > max(sz) * (0.004 if far[j] < 26 else 0.08)])
    ix = nd.distance_transform_edt(~fg, return_distances=False, return_indices=True)
    a = a[ix[0], ix[1]]   # 빈 곳은 가까운 옷 색으로 채워 가장자리가 바탕색에 물들지 않게
    cell = a.reshape(N, CELL, N, CELL, 3).transpose(0, 2, 1, 3, 4).reshape(N, N, -1, 3).astype(float)
    lum = cell @ np.array([0.3, 0.59, 0.11])
    mid = np.median(lum, axis=2)
    near = nd.uniform_filter(mid, 5)
    # 칸마다 둘레보다 어두우면 가장 어두운 쪽, 밝으면 가장 밝은 쪽 색 (가는 선·눈·반짝임이 뭉개지지 않게)
    lo, hi = np.percentile(lum, 20, axis=2), np.percentile(lum, 85, axis=2)
    want = np.where(near - lo > (hi - near) * 1.25, lo, hi)
    want = np.where((hi - lo) < 24, mid, want * 0.75 + mid * 0.25)
    pick = np.argsort(np.abs(lum - want[..., None]), axis=2)[..., :12]
    o3 = np.take_along_axis(cell, pick[..., None], axis=2).mean(2)
    m = fg.reshape(N, CELL, N, CELL).mean((1, 3)) >= 0.42
    ys = np.nonzero(m.any(1))[0]
    lo_y = ys[-1] - 7   # 발밑 바닥 그림자: 아래 여덟 줄에서 세로로 세 칸이 안 되는 납작한 것
    m[lo_y:] &= nd.binary_opening(np.pad(m, ((0, 3), (0, 0))), np.ones((4, 1)))[lo_y:N]
    q = Image.fromarray(o3[m].clip(0, 255).astype("uint8")[None]).quantize(colors, method=Image.Quantize.MEDIANCUT, kmeans=4, dither=Image.Dither.NONE).convert("RGB")
    o = np.zeros((N + 2, N + 2, 4), "uint8")
    o[1:-1, 1:-1, :3][m] = np.asarray(q)[0]
    m = np.pad(m, 1)
    o[..., 3] = m * 255
    o[nd.binary_dilation(m) & ~m] = (*LINE, 255)
    return Image.fromarray(o, "RGBA")


def main():
    dst, pick = sys.argv[1], sys.argv[2:]
    os.makedirs(dst, exist_ok=True)
    for name in [n + a for a in ACT for n in S]:   # 서 있기를 모두 그린 뒤 공격
        if pick and name not in pick:
            continue
        raw = os.path.join(dst, name + ".png")
        if not os.path.exists(raw):
            while G.game_running():
                time.sleep(30)
            draw(name, raw, int(os.environ.get("SEED", "7")), float(os.environ.get("DN", "0.8")))
        if os.environ.get("RAW"):
            continue
        dots(Image.open(raw)).save(os.path.join(OUT, "px_%s.png" % (name if name.startswith("hero") else "comp_" + name)), optimize=True)
        print(name, flush=True)


if __name__ == "__main__":
    main()
