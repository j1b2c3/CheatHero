# Added: 도트 → 매끈한 일러스트 그림체. 이 컴퓨터의 ComfyUI(기본 http://127.0.0.1:8189)로 그리고, 배경을 지워 원본을 raw 폴더에 둔다.
# 사용: python tools/gen_art.py <raw 폴더> [이름 일부 ...]   (이미 있는 그림은 건너뜀, 다시 그리려면 파일을 지우거나 SEED 를 바꿈)
import io, json, os, subprocess, sys, time, urllib.parse, urllib.request, zlib
from PIL import Image, ImageDraw, ImageFilter

URL = os.environ.get("COMFY_URL", "http://127.0.0.1:8189")
CKPT = "novaAnimeXL_ilV160.safetensors"
Q = "masterpiece, best quality, amazing quality, very aesthetic, "
STYLE = "mobile idle rpg game asset, casual fantasy, cel shading, thick clean outline, vibrant colors, soft rim light, "
SOLO = "full body, from side, facing right, looking to the right, simple background, plain white background, centered, "
NEG = "black background, dark background, gun, rifle, lowres, worst quality, bad quality, bad anatomy, bad hands, extra limbs, text, watermark, signature, logo, pixel art, jpeg artifacts, blurry, cropped, out of frame, nsfw, multiple views, reference sheet, shadow, drop shadow, ground, grass, floor, motion lines, sparkle, effects, emphasis lines, anger vein, "
NEG_CREATURE = NEG + "1girl, 1boy, human, person, "
NEG_BG = "lowres, worst quality, bad quality, text, watermark, signature, logo, pixel art, jpeg artifacts, blurry, nsfw, 1girl, 1boy, people, character, animal, monster, frame, border, large building in the foreground, torii, japanese text, signboard, "

HERO = "solo, chibi, 1boy, young adult knight hero, spiky brown hair, gold headband, blue tunic, silver breastplate, red cape, "


def mon(desc):
    return (Q + STYLE + "no humans, chibi, cute monster, solo creature, " + desc + ", " + SOLO, NEG_CREATURE, 1024, 1024)


def boss(desc):
    return (Q + STYLE + "no humans, huge fearsome boss monster, big bulky body, solo creature, intimidating, " + desc + ", " + SOLO, NEG_CREATURE, 1024, 1024)


def bg(desc):
    return (Q + "mobile idle rpg battle background, side scrolling game background, scenery, no humans, casual fantasy, painterly, soft cel shading, vibrant colors, depth, " + desc + ", wide flat empty path across the bottom of the image, horizon in the middle, eye level view, very wide shot", NEG_BG, 1536, 640)


JOBS = {
    "hero": (Q + STYLE + HERO + "holding large sword and round shield, confident smile, standing, " + SOLO, NEG, 832, 1024),
    "hero_atk": (Q + STYLE + HERO + "thrusting large sword forward to the right, lunge, dynamic attack pose, open mouth, " + SOLO, NEG, 1024, 1024),
    # 월드별 일반 몬스터 (battle_view.gd world_mons 와 같은 조합)
    "mon_bee_1": mon("round fat honey bee, flying, small transparent wings, big eyes, stinger, yellow and black stripes"),
    "mon_goblin_1": mon("green goblin, pointy ears, wooden club, leather loincloth, mischievous grin"),
    "mon_rabbit_1": mon("fluffy white horned rabbit, small golden horn, angry eyebrows, pink ears"),
    "mon_goblin_2": mon("jungle goblin warrior, dark green skin, tribal feather headdress, bone necklace, stone spear"),
    "mon_maneater_2": mon("carnivorous plant monster, venus flytrap head with teeth, leafy arms, purple and green, root feet"),
    "mon_frog_2": mon("fat poison dart frog, orange belly, blue spots, puffed cheeks, big eyes"),
    "mon_scarab_3": mon("golden scarab beetle, shiny shell with blue gem, egyptian ornament, six legs"),
    "mon_cactus_3": mon("walking cactus monster, pink flower on head, spikes, grumpy face, arms raised"),
    "mon_snake_3": mon("desert cobra snake, sand colored scales, wide hood with pattern, coiled body, forked tongue"),
    "mon_snowman_4": mon("evil snowman, blue scarf, carrot nose, icicle arms, frosty"),
    "mon_penguin_4": mon("chubby penguin warrior, tiny ice helmet, fish shaped sword, blue scarf"),
    "mon_seal_4": mon("round white baby seal, ice crown, small tusks, icy blue markings"),
    "mon_snake_5": mon("sea serpent, turquoise scales, fins on head, coiled body, bubbles pattern"),
    "mon_jelly_5": mon("glowing pink jellyfish, translucent bell, frilly tentacles, big eyes, floating"),
    "mon_fish_5": mon("angry anglerfish, deep sea blue, glowing lure, big teeth, round body"),
    "mon_flame_6": mon("living flame spirit, orange and red fire body, cute angry face, floating"),
    "mon_bat_6": mon("lava bat, dark red body, glowing orange cracks on wings, fangs, flying"),
    "mon_salamander_6": mon("lava salamander lizard, black rocky skin with glowing magma cracks, flame on tail"),
    "mon_bat_7": mon("sky bat, light blue and white fur, feathery wings, small lightning horn, flying"),
    "mon_skybird_7": mon("round fluffy sky bird, white and gold feathers, small armor helmet, spread wings, flying"),
    "mon_cloud_7": mon("living storm cloud, fluffy white and grey, angry face, small lightning bolts, floating"),
    "mon_zombie_8": mon("cute zombie, green grey skin, torn clothes, stitches, arms stretched forward"),
    "mon_flame_8": mon("ghost fire spirit, blue and purple will o wisp, spooky cute face, floating"),
    "mon_skull_8": mon("skeleton soldier, big skull, rusty sword, tattered purple scarf, glowing blue eyes"),
    "mon_imp_9": mon("red imp devil, small bat wings, horns, trident, mischievous grin"),
    "mon_deye_9": mon("floating demon eyeball, big single red eye, small bat wings, tentacles, purple flesh"),
    "mon_hellhound_9": mon("hellhound puppy, black fur, flaming mane, spiked collar, glowing red eyes"),
    "mon_mimic_10": mon("mimic, living treasure chest monster, the wooden chest itself is the monster, gold trim, two glowing yellow eyes inside the dark open lid, sharp teeth on the rim, long purple tongue, single chest, no dinosaur"),
    "mon_gargoyle_10": mon("stone gargoyle, grey stone skin, bat wings, horns, glowing yellow eyes, crouching"),
    # Removed: "mon_dknight_10": mon("dark knight armor, empty black armor with purple glow, great sword, torn cape"),
    "mon_dknight_10": mon("haunted armor knight, (indigo violet armor:1.3), big helmet with two horns, single glowing pink visor slit, large round shoulder pads, wide glowing greatsword, simple shapes, flat colors"),   # Modified: C-638 — 검은 갑옷은 도트에서 뭉개짐 (seed 9105, 좌우 뒤집음, 바닥 얼룩 지움)
    # 구역·월드 보스
    "boss_1": boss("giant king slime, big round green jelly body, golden crown with rubies, red royal cape, wide evil grin, big round eyes"),
    "boss_2": boss("giant goblin chieftain, very muscular green body, bone crown, fur cape, huge spiked club, tusks, war paint"),
    "boss_3": boss("sphinx, golden lion body, egyptian pharaoh headdress, blue and gold ornaments, wings, gem on forehead"),
    "boss_4": boss("frost giant king, blue ice skin, white beard, crown of ice, huge ice hammer, fur armor"),
    "boss_5": boss("kraken, giant purple octopus, many thick tentacles, glowing yellow eyes, barnacles, pirate anchor"),
    "boss_6": boss("fire dragon king, red scales, huge wings, golden horns, magma chest, flames from mouth"),
    "boss_7": boss("storm griffin, white and gold eagle head, lion body, huge spread wings, lightning crackling, golden armor"),
    "boss_8": boss("lich emperor, skeletal sorcerer in purple and gold robes, golden crown, glowing green eyes, skull staff, floating"),
    "boss_9": boss("demon archduke, dark red skin, large curved horns, black wings, spiked black armor, flaming great sword"),
    "boss_10": boss("demon king, black and crimson armor, huge horns, golden crown, long torn cape, purple aura, giant demonic sword"),
    # 배경 (좌우로 뒤집어 이어 붙임)
    # Added: C-111 — 시즌 패스 배너 (passes.gd THEMES 순서)
    "season_0": bg("spring park, pink cherry trees in full bloom on both sides, falling petals, small lake, yellow forsythia flowers, spring sky"),
    "season_1": bg("outer space picnic, purple nebula sky, big ringed planet, stars, small rocket, moon surface with craters, picnic blanket"),
    "season_2": bg("sunny tropical beach, turquoise sea, palm trees, parasol, surfboard, sandcastle, white clouds"),
    "season_3": bg("rainy season pond, giant lotus leaves, lily pads, raindrops, puddles, rainbow in cloudy sky, hydrangea flowers"),
    "season_4": bg("summer night festival by a lake, strings of plain round glowing lanterns, striped tents in the distance, big colorful fireworks in the sky, reflections"),
    "season_5": bg("korean chuseok harvest festival at night, huge full moon, hanok tiled roofs in the distance, persimmon trees, golden rice field"),
    "season_6": bg("halloween night, carved glowing pumpkins, crooked trees, purple sky, bats, candy, spooky moon"),
    "season_7": bg("autumn mountain, red and orange maple trees, falling leaves, misty mountain peaks, hiking trail"),
    "season_8": bg("christmas village, snowy pine trees with ornaments and lights, giant christmas tree, gift boxes, falling snow, night"),
    "season_9": bg("korean lunar new year morning, sunrise over snowy mountains, hanok tiled roofs, red and blue silk lanterns, kites in the sky"),
    "season_10": bg("haunted mansion garden, foggy blue night, old mansion in the distance, iron fence, candles, dead trees, eerie green glow"),
    "season_11": bg("graduation day at magic academy, clock tower in the distance, flower bouquets, balloons, confetti, blue sky, green lawn"),
    "bg_1": bg("green grassland kingdom, rolling hills, small distant white castle, blue sky, fluffy clouds, trees and flowers on the sides, dirt path"),
    "bg_2": bg("dense tropical jungle, giant trees, vines, goblin totems and huts in the distance, sunbeams, mossy path"),
    "bg_3": bg("golden desert empire, sand dunes, distant pyramids and palace, warm orange sky, palm trees, sandy path"),
    "bg_4": bg("frozen snow field, ice crystals, distant ice castle, aurora in the sky, snowy pine trees, snowy path"),
    "bg_5": bg("underwater kingdom, coral reefs, distant sunken palace, light rays from the surface, bubbles, blue and turquoise, sandy sea floor path"),
    # Removed: "bg_6": bg("volcanic fortress, erupting volcano in the distance, lava rivers, black rocks, red sky, embers, rocky path"),
    "bg_6": bg("volcanic land, side view, empty wide flat dark basalt rock floor filling the lower half, distant erupting volcanoes far behind the floor, thin lava river far away, black fortress in the distance, red sky, embers"),   # Modified: C-348 — 용암 절벽 위에 떠서 싸우던 것 (시드 62)
    # Removed: "bg_7": bg("greek temple terrace, wide stone tile floor in the foreground, white marble columns, marble balustrade, flower pots, white palace towers in the distance, clouds, bright blue sky, sunny day"),
    "bg_7": bg("sky palace terrace, side view, empty wide white marble tile floor filling the lower third, low marble balustrade far behind the floor, distant white towers and domes, big clouds, bright blue sky, sunny day"),   # Modified: C-213 — 앞쪽 화분 위에 서서 싸우던 것
    "bg_11": bg("ancient roman arena, colosseum interior, side view, empty wide sand floor filling the lower third, curved stone wall far behind, spectator stands with crowd silhouettes, red and gold banners, warm sunset sky"),   # Added: C-213 — 리그 대전
    "bg_8": bg("land of the dead, graveyard, dead trees, purple fog, green ghost lights, distant ruined cathedral, full moon, muddy path"),
    "bg_9": bg("demon realm gate, huge glowing red portal in the distance, jagged black spires, crimson sky, bone arches, cracked path"),
    "bg_10": bg("demon king castle throne hall exterior, dark gothic castle, purple flames, red moon, black banners, obsidian path"),
}


# 동료 25명 (data/companions.csv). [성별, 생김새, 기본 옷, 무기, 코스튬] — 코스튬은 옷만 바꿈
COMP = {
    "c01": ["boy", "short brown hair", "leather armor, brown scarf", "wooden sword", "korean village festival clothes, straw hat"],
    "c02": ["girl", "long blonde hair, purple ribbon", "green tunic, brown boots", "short bow", "long floral dress, flower crown"],
    "c03": ["girl", "cream colored hair", "white hooded priest robe, prayer beads", "wooden staff", "white nun habit"],
    "c04": ["boy", "black hair, green eyes", "dark grey thief clothes, green hood", "dagger", "black hat, black cloak"],
    "c11": ["man", "auburn hair, sturdy", "steel armor, blue crest, open helmet", "lance and large shield", "silver ceremonial armor, white cape"],
    "c12": ["girl", "red twintails", "red wizard robe, red witch hat", "ruby staff with flame", "red summer yukata, folding fan"],
    "c13": ["man", "dark green hair", "brown fur hunter clothes, green hood", "large wooden bow and arrow, archery", "white winter fur coat"],
    "c14": ["woman", "orange short hair, ribbon", "blacksmith leather apron, gloves", "large blacksmith hammer", "elegant orange long gown"],
    "c21": ["man", "silver hair, silver circlet", "shining silver plate armor, blue cape", "silver longsword", "black knight armor, dark red cape"],
    "c22": ["girl", "mint green long hair, gold circlet", "flowing green robe", "wind staff with swirling breeze", "blue sundress, straw hat"],
    "c23": ["man", "dark navy hair", "black ninja outfit, scarf over mouth", "two daggers", "festival clothes, white fox mask on side of head"],
    "c24": ["girl", "light pink hair, ribbon", "white healer robe, small angel wing ornament", "holy water staff", "modest long white nurse uniform with cape"],
    "c25": ["man", "wild dark red hair, muscular, scar", "barbarian fur armor", "huge axe hammer", "pirate captain coat, tricorn hat"],
    "c31": ["woman", "fiery orange long ponytail", "red and gold samurai armor", "flaming red sword", "red and white korean hanbok"],
    "c32": ["man", "long purple hair, glasses", "starry indigo archmage robe, wizard hat", "star staff", "navy academy uniform with cape"],
    "c33": ["woman", "golden long hair, circlet", "white and gold holy knight armor", "shining white lance", "white wedding dress, veil, long skirt"],
    "c34": ["girl", "pale blue long hair, star ribbon", "blue and white archer outfit, moon earrings", "glowing starlight bow", "sparkling blue idol stage costume, long skirt"],
    "c35": ["man", "golden hair, sly smile", "rich merchant coat, big hat, gold coin necklace", "golden dagger", "casino dealer vest, bow tie"],
    "c41": ["woman", "bright yellow short hair, circlet", "dark blue armor with lightning patterns", "huge electric greatsword", "futuristic white and yellow battle suit armor"],
    "c42": ["woman", "ice blue very long hair, ice crown", "light blue ice queen gown, fur collar", "ice scepter", "white winter ball gown"],
    "c43": ["man", "dark red hair, dragon horn helmet", "crimson dragon scale armor", "dragon fang spear", "jet black dragon armor"],
    "c44": ["woman", "pale gold hair, white veil", "white and gold high priestess robe", "golden goddess scepter", "angel robe, white feather wings, halo"],
    "c51": ["woman", "lavender long hair, witch hat", "black and purple time witch dress, hourglass pendant", "clock staff", "black gothic lolita long dress"],
    "c52": ["man", "radiant short golden hair, sun crown", "golden sun king armor, red cape, plain white background", "blazing sun sword", "royal white hawaiian shirt, gold ornaments, long pants"],
    "c53": ["man", "white hair, black top hat", "black gambler suit, solo, one person", "card shaped dagger", "white tuxedo, red bow tie"],
    # Added: C-25 — 역할군 확장 15명
    "c05": ["man", "short dark brown hair, big sturdy build, round face", "simple padded leather armor", "large round wooden shield", "brown bear hoodie costume, bear ears hood"],
    "c15": ["woman", "olive green braided hair, headscarf", "herbalist apron dress, basket of herbs", "wooden staff with green leaves", "white floral apron, yellow long dress"],
    "c16": ["man", "black short spiky hair, muscular", "red martial arts uniform, black belt", "huge steel gauntlets on fists", "orange tiger pattern martial arts uniform, long pants"],
    "c17": ["man", "light brown wavy hair, feathered beret", "teal bard tunic, short cape", "wooden lute", "royal court musician outfit, white ruffle collar"],
    "c26": ["woman", "black hair, white nun veil", "silver plate armor over long nun habit", "huge silver cross tower shield", "pure white ceremonial long robe"],
    "c27": ["woman", "long blue hair, white ribbon", "white and blue shrine maiden outfit, long hakama", "water wave folding fan", "light blue summer shrine maiden outfit, long hakama"],
    "c28": ["man", "messy orange hair, brass goggles on head", "brown alchemist coat, potion belt", "glowing golden potion flask", "white laboratory coat, gloves"],
    "c36": ["woman", "silver white long hair, crescent moon circlet", "dark blue moon priestess robe with silver stars, plain white background", "crescent moon staff", "midnight blue long evening gown, shawl"],
    "c37": ["man", "human face, ash blue short hair, handsome", "icy blue heavy plate armor with fur collar", "huge ice crystal tower shield", "white winter fur long coat"],
    "c38": ["woman", "pink wavy long hair, music note hairpin", "cream and gold musician long dress", "golden harp", "black orchestra suit with long skirt"],
    "c45": ["woman", "mint long hair, flower crown, pointed ears, butterfly wings", "leaf green long royal dress", "flower bud scepter", "pink cherry blossom long dress"],
    "c46": ["man", "dark skin, brown long hair, huge muscular build", "bronze stone titan armor with glowing orange runes", "gigantic stone shield", "golden stone armor"],
    "c47": ["woman", "deep green very long hair, sprout crown", "white and green sacred priestess robe, plain white background", "wooden branch staff with glowing leaves", "white winter robe with snowflake pattern"],
    "c54": ["woman", "platinum white long hair, winged helmet", "sky blue and white celestial plate armor, white wings", "huge radiant golden winged shield", "white and gold military dress uniform, long pants"],
    "c55": ["woman", "peach golden very long hair, glowing halo, flower crown", "elegant white and rose goddess long robe", "blooming life scepter with golden light", "dawn colored long gown, shawl"],
}
for _id, (_who, _look, _wear, _arm, _cos) in COMP.items():
    for _suf, _w in (("", _wear), ("_cos", _cos)):
        _tag = "1girl" if _who in ("girl", "woman") else "1boy"
        JOBS[f"comp_{_id}{_suf}"] = (Q + STYLE + f"solo, chibi, {_tag}, young adult {_who}, {_look}, {_w}, fully clothed, holding {_arm}, confident pose, standing, " + SOLO, NEG + "revealing clothes, cleavage, swimsuit, ", 832, 1024)
# 용사 외형·보물상자
JOBS["cos_crown"] = (Q + STYLE + "no humans, golden royal crown with red and blue gems, single object, item, simple background, plain white background, centered", NEG_CREATURE, 1024, 1024)
# Removed: JOBS["cos_wings"] — 두 번 다 새·옷이 나와 tools/gen_symbol.py 가 깃털을 직접 그림
JOBS["cos_mount"] = (Q + STYLE + "no humans, chibi, big friendly grey wolf mount with red saddle, standing, solo creature, " + SOLO, NEG_CREATURE, 1024, 1024)
JOBS["chest"] = ("(closed wooden trunk with rounded lid, closed lid, latch, padlock:1.3), gold metal bands, no humans, still life, front view, clean lineart, vibrant colors, simple background, white background, centered, " + Q, NEG_CREATURE + "open lid, open, treasure, balls, gems, coins, pavement, ", 1024, 1024)
JOBS["chest_open"] = (Q + STYLE + "no humans, open wooden treasure chest full of gold coins and gems, gold trim, single object, item, simple background, plain white background, centered", NEG_CREATURE, 1024, 1024)
for _i, _d in enumerate(["giant ancient stone golem titan, moss, glowing blue runes, huge fists", "giant abyssal leviathan sea serpent, dark blue scales, glowing teal fins, huge fangs", "demon army commander, massive dark armor, horned helmet, giant axe, red cape"]):
    JOBS[f"raid_boss_{_i}"] = boss(_d)
JOBS["npc_shop"] = mon("fox merchant shopkeeper, orange fur, standing upright on two legs, green apron over brown vest, small round glasses, waving one hand, huge backpack full of potions and scrolls and gems, happy smile")   # Added: C-143 — 상점 주인
# Added: C-141 — 구역 보스 9종 (zone_bosses.csv 의 구역 1~9 순서). 월드마다 색을 입히므로 은색·회색 위주
for _i, _d in enumerate([
        "gargoyle warrior guard, grey skin, bat wings, silver armor, holding big tower shield and spear, walking, glowing eyes",
        "werewolf hunter, grey fur, leather hood, holding big crossbow, sharp claws",
        "giant armored rhinoceros behemoth, silver grey hide, huge horn, spiked back",
        "ghost sorcerer, floating hooded white robe, empty black face with glowing eyes, big staff with crystal orb",
        "living armor knight commander, empty silver plate armor, plumed helmet, long lance and shield, cape",
        "executioner, hulking masked ogre, dark grey hood, giant guillotine axe, chains",
        "guardian dragon, silver white scales, ivory horns, wide wings, standing",
        "minotaur war general, steel armor, big curved horns, giant double axe, tattered banner on back",
        "skeleton king lord, standing, tall silver crown, fur trimmed white cloak, huge sword"]):
    JOBS[f"zone_boss_{_i}"] = boss(_d)


# 아이콘 (도감 장비 e·유물 r·펫 p·스킬 s, 메뉴 tab_ 등). 배경을 지워 정사각형으로 저장
def item(desc):
    return (Q + "mobile rpg item icon, game asset, casual fantasy, cel shading, thick clean outline, vibrant colors, glossy, no humans, no animals, single object, " + desc + ", simple background, plain white background, centered", NEG_CREATURE + "animal, creature, character, face, hand, many objects, ", 896, 896)


ITEMS = {
    "e01": "rusty old iron sword, diagonal", "e02": "round wooden shield with iron rim", "e03": "simple brown leather cap", "e04": "worn old hand axe, diagonal", "e05": "plain beige cloth gloves, pair", "e06": "straw sandals, pair",
    "e11": "polished steel longsword, diagonal", "e12": "iron kite shield", "e13": "steel knight helmet with visor", "e14": "wooden hunter bow with arrow", "e15": "chainmail armor torso", "e16": "brown leather traveler boots, pair",
    "e21": "silver spear with blue ribbon, diagonal", "e22": "heraldic shield with golden lion crest", "e23": "wizard staff with blue crystal, diagonal", "e24": "double bladed battle axe, diagonal", "e25": "shining mithril chest armor, light blue", "e26": "black leather thief gloves, pair",
    "e31": "flaming sword, burning red blade, diagonal", "e32": "ice staff with frozen crystal, diagonal", "e33": "red dragon scale chest armor", "e34": "storm bow with lightning string, blue", "e35": "golden guardian helmet with wings",
    "e41": "thunder spear with yellow lightning, diagonal", "e42": "holy paladin shield, white and gold, glowing cross", "e43": "shadow dagger, purple dark aura, diagonal", "e44": "giant stone gauntlets, pair, glowing runes", "e45": "winged green wind boots, pair",
    "e51": "legendary cosmic sword, blade made of starry galaxy, diagonal", "e52": "radiant sun armor, golden chest armor with sun emblem", "e53": "world tree staff, living branch with glowing green leaves, diagonal", "e54": "dragon king helmet, black and gold with dragon horns",
    "r01": "simple copper ring", "r02": "pebble stone amulet on string", "r03": "old worn brass compass", "r04": "small wooden hourglass", "r05": "white feather ornament with bead", "r06": "clear glass marble orb",
    "r11": "silver ring with small gem", "r12": "traveler brass compass with leather strap", "r13": "crystal ball on stand", "r14": "white prayer book with gold cross", "r15": "bronze chalice", "r16": "lucky gold coin with four leaf clover",
    "r21": "golden royal crown", "r22": "ruby necklace", "r23": "purple magic grimoire book with lock", "r24": "silver ornate hourglass with blue sand", "r25": "big blue sapphire gem", "r26": "brown owl feather with gold tip",
    "r31": "philosopher stone, glowing red crystal", "r32": "holy grail, shining golden chalice with light", "r33": "golden ornate compass with jewels", "r34": "burning phoenix feather, orange flames", "r35": "dragon eye orb, yellow slit pupil gem in gold claw",
    "r41": "magical time hourglass, golden frame, glowing purple sand", "r42": "crown of stars, silver crown with glowing star gems", "r43": "golden coin with key emblem", "r44": "abyss orb, dark blue swirling sphere, tentacle stand", "r45": "ancient grimoire, glowing runes, dark leather and gold",
    "r51": "gem of creation, rainbow glowing diamond", "r52": "eternal grail, platinum chalice with blue flame", "r53": "ring of fate, golden ring with glowing red eye gem", "r54": "golden king coin, large ornate gold medallion with crown",
    "tab_강화": "blacksmith hammer striking glowing anvil", "tab_길드": "blue guild banner flag with golden lion crest", "tab_던전": "stone dungeon gate with glowing purple portal", "tab_도감": "open magic encyclopedia book", "tab_리그": "winner podium with golden laurel wreath",
    "tab_리포트": "parchment scroll with quill pen", "tab_보유": "brown leather adventurer backpack", "tab_상점": "shopping bag overflowing with gold coins", "tab_설정": "silver gear cog", "tab_성장": "glowing green upward arrow, thick 3d arrow", "tab_소환": "glowing golden summoning star crystal",
    "tab_업적": "golden trophy cup", "tab_옵션": "three colorful magic rune stones", "tab_이벤트": "red gift box with golden ribbon", "tab_일일": "calendar page with red header and check mark", "tab_정보": "magnifying glass with golden handle", "tab_콘텐츠": "treasure map with red cross mark",
    "tab_특성": "yellow lightning bolt emblem", "tab_패스": "golden ticket with star", "tab_사냥": "golden hourglass with small white wings", "tab_훈련소": "wooden training dummy with target",
    "cur_gem": "big light blue diamond gem", "cur_gold": "single shiny gold coin with crown", "cur_stone": "purple magic upgrade stone crystal", "cur_won": "stack of green banknotes",
    "dg_0": "pile of gold coins", "dg_1": "blacksmith anvil with sparks", "dg_2": "red potion in round flask", "dg_3": "spotted monster egg in a nest", "dg_4": "ancient coffin with golden cross",
    "stat_0": "steel sword with red glow, diagonal", "stat_1": "glossy red heart", "stat_2": "red and white target with arrow in the center", "stat_3": "orange explosion burst star",
    "sys_0": "crossed sword and shield", "sys_1": "flaming fireball", "sys_2": "knight helmet with blue plume", "sys_3": "golden paw print emblem", "sys_4": "ancient golden crown with red gem",
    "ct_expe": "pickaxe with blue ore crystal", "ct_raid": "two crossed swords with red gem", "ct_tower": "tall stone wizard tower",
    "skill_0": "heavy hammer smashing with yellow impact shockwave", "skill_1": "sword slash with blue wind arc", "skill_2": "glowing golden magic barrier shield",
}
for _n, _d in ITEMS.items():
    JOBS[_n] = item(_d)
PET = ["fox", "owl", "wolf puppy", "baby dragon", "cat"]
PET_LOOK = ["natural brown fur, green scarf, grassland", "blue water themed, water droplet markings, aqua", "yellow electric themed, lightning markings, small sparks", "dark purple shadow themed, glowing eyes, smoky tail", "sunset orange and pink gradient, golden ornaments, glowing", "legendary storm themed, white and cyan, swirling wind, golden crown"]
for _i in range(30):
    JOBS["p%02d" % (_i + 1)] = mon("baby " + PET[_i % 5] + " pet, adorable, sitting, " + PET_LOOK[_i // 5])
SK = ["one curved sword slash arc", "piercing spear thrust of light", "round fiery explosion", "big lightning bolt strike", "spinning whirlwind tornado"]
SK_LOOK = ["simple white and grey", "blue steel", "red and orange heroic", "green poison jungle", "icy light blue frost", "golden and violet storm, divine"]
for _i in range(30):
    JOBS["s%02d" % (_i + 1)] = item("skill effect, " + SK[_i % 5] + ", " + SK_LOOK[_i // 5] + " energy, magic effect")



# Added: 첫 묶음에서 이름과 다르게 나온 아이콘 — 물건을 맨 앞에 태그로 강조, "cel/mobile" 처럼 글자로 새는 낱말은 뺌
def item2(tags):
    return (f"({tags}:1.3), no humans, still life, fantasy item, clean lineart, vibrant colors, glossy, simple background, white background, centered, " + Q,
            NEG_CREATURE + "animal, creature, character, face, hand, bottle, bag, box, picture frame, pedestal, stand, figurine, letters, english text, label, ", 896, 896)


ITEMS2 = {
    "e05": "pair of beige cloth gloves, gloves", "e06": "pair of straw sandals, waraji, sandals", "e13": "steel knight helmet, helmet, closed visor", "e14": "wooden hunting bow, bow \\(weapon\\), bowstring", "e22": "kite shield with golden lion emblem, shield, heraldry",
    "e23": "wooden wizard staff topped with a blue crystal, staff, diagonal", "e24": "double-bladed battle axe, axe, diagonal", "e34": "ornate blue magic bow, bow \\(weapon\\), glowing bowstring, lightning", "e44": "pair of giant stone gauntlets, gauntlets, glowing runes",
    "e45": "pair of green boots with small white wings, boots, winged footwear", "e53": "wooden druid staff with green leaves and glowing green gem, staff, vines, diagonal",
    "r02": "round grey stone pendant with carved rune, rope cord, amulet", "r05": "white feather ornament, single feather, red beads, tassel", "r12": "brass pocket compass, compass, compass rose", "r16": "gold coin with four-leaf clover engraving, coin", "r21": "golden royal crown, crown, red gems",
    "r22": "ruby necklace, necklace, gold chain, red gem pendant, jewelry", "r26": "single brown striped feather, gold tip, feather", "r34": "single burning feather, feather, orange fire, flame", "r43": "large gold coin with key engraving, coin",
    "cur_won": "bundle of green banknotes, money, paper money", "skill_0": "giant war hammer, hammer, yellow impact shockwave, diagonal", "sys_1": "fireball, ball of fire, flame, orange fire", "sys_2": "silver knight helmet with blue plume, helmet",
    "ct_raid": "two crossed swords, crossed swords, red gems", "tab_강화": "hammer on an anvil, blacksmith anvil, sparks", "tab_리그": "gold medal with laurel wreath, medal, red ribbon", "tab_상점": "open brown pouch full of gold coins, coin pouch, gold", "tab_업적": "golden trophy cup, trophy, two handles", "tab_훈련소": "straw training dummy on a wooden post, target",
}
ITEMS2.update({   # Added: C-491 — EX 에 없던 장갑·신발·방패
    "e55": "pair of ornate golden gauntlets, armor gloves, gauntlets only, wrist length, red ruby on the back of the hand, flame shaped engraving",
    "e56": "pair of ornate armored boots, boots, starry night blue leather, gold trim, small golden stars",
    "e57": "ornate round shield, shield, front view, white enamel, gold rim, gold filigree, large aqua gem in the center",
})
for _n, _d in ITEMS2.items():
    JOBS[_n] = item2(_d)
# Added: C-25 — 동료 전용 장비 [전용 무기 gw_, 전용 장신구 ga_] (data/companions.csv 의 이름대로)
GEAR = {
    # C-25: 전용 장비는 SSR 부터라 c0x~c2x 는 게임에서 안 씀
    "c01": ["wooden training sword, bokken, diagonal", "worn leather wristband, bracelet"],
    "c02": ["small wooden short bow, bow \\(weapon\\), bowstring", "pair of feather earrings, jewelry"],
    "c03": ["simple gnarled wooden staff, diagonal", "wooden prayer beads, bead bracelet"],
    "c04": ["rusty dagger, diagonal", "plain copper ring, jewelry"],
    "c05": ["round wooden shield with short spear crossed behind it", "single bear claw on leather cord, necklace"],
    "c11": ["steel jousting lance, diagonal", "small blue shield shaped badge, brooch"],
    "c12": ["magic staff topped with red ruby, staff, diagonal", "flame shaped ruby brooch, jewelry"],
    "c13": ["large oak longbow, bow \\(weapon\\), bowstring", "wolf fang necklace, fang on cord"],
    "c14": ["heavy blacksmith hammer, diagonal", "brass buckle on brown leather strap"],
    "c15": ["wooden staff wrapped with green herbs and leaves, diagonal", "bracelet of small dried flowers"],
    "c16": ["pair of heavy steel gauntlets", "black martial arts belt, tied cloth belt"],
    "c17": ["wooden lute, stringed instrument", "small silver flute pendant, necklace"],
    "c21": ["silver longsword, ornate guard, diagonal", "silver knight medal with blue ribbon, medal"],
    "c22": ["green wind staff with swirling crystal, diagonal", "green feather hair pin with gold clasp"],
    "c23": ["two crossed black daggers", "single silver bell with red string"],
    "c24": ["white and gold holy staff with blue water orb, diagonal", "pair of angel wing earrings, jewelry"],
    "c25": ["huge two-handed axe hammer, diagonal", "bracelet with small bone skull charms"],
    "c26": ["large silver tower shield with cross", "silver cross pendant, necklace"],
    "c27": ["blue folding fan with water wave pattern", "seashell with small golden bell, charm"],
    "c28": ["round glass flask with glowing golden liquid, potion", "brass goggles, steampunk goggles"],
    "c31": ["crimson katana with flames, diagonal", "phoenix feather hair ornament, red and gold"],
    "c32": ["indigo staff topped with golden star, diagonal", "round golden glasses, eyewear"],
    "c33": ["shining white and gold holy lance, diagonal", "golden rosary with white pearls, cross"],
    "c34": ["glowing starlight bow, blue bow \\(weapon\\), bowstring", "pair of crescent moon earrings, jewelry"],
    "c35": ["golden jeweled dagger, diagonal", "necklace of gold coins, jewelry"],
    "c36": ["silver staff topped with crescent moon, diagonal", "pair of moonstone drop earrings, jewelry"],
    "c37": ["kite shield made of blue ice, shield, frost", "silver pauldron with grey fur trim, single shoulder armor plate"],
    "c38": ["golden harp, stringed instrument", "golden music note hair pin, eighth note"],
    "c41": ["giant electric greatsword, yellow lightning, diagonal", "pair of yellow lightning bolt earrings, jewelry"],
    "c42": ["ice scepter with snowflake crystal, diagonal", "tiara made of ice flowers, crown"],
    "c43": ["spear with dragon fang blade, dark red, diagonal", "single red pauldron with dragon scales, shoulder armor plate, spikes"],
    "c44": ["golden goddess scepter with white wings, diagonal", "golden tiara with white lace ribbon, tiara, jewelry"],
    "c45": ["wand topped with pink flower bud, diagonal", "butterfly wing hair pin, green and pink"],
    "c46": ["gigantic stone shield with glowing orange runes", "brown stone seal medallion with glowing rune"],
    "c47": ["glowing world tree branch with green leaves, diagonal", "crown woven of green sprouts and leaves"],
    "c51": ["staff topped with golden clock face, diagonal", "small hourglass pendant, necklace"],
    "c52": ["blazing golden sun greatsword, diagonal", "golden sun crown with red gems"],
    "c53": ["dagger with playing card blade, ace of spades, diagonal", "pair of golden dice"],
    "c54": ["radiant golden winged shield, sky blue gem", "sky blue and gold winged emblem, badge"],
    "c55": ["golden life scepter with blooming rose and light, diagonal", "eternal white flower with golden glow, single flower"],
}
for _id, _pair in GEAR.items():
    for _k, _d in zip(("gw_", "ga_"), _pair):
        JOBS[_k + _id] = item2(_d)
        if "flask" in _d:   # 플라스크는 bottle 금지어를 뺌
            JOBS[_k + _id] = (JOBS[_k + _id][0], JOBS[_k + _id][1].replace("bottle, ", ""), 896, 896)
for _n in ("tab_상점",):   # 주머니는 bag 금지어를 뺌
    JOBS[_n] = (JOBS[_n][0], JOBS[_n][1].replace("bag, ", ""), 896, 896)
for _n in ("p04", "p24"):
    JOBS[_n] = mon("baby dragon pet, small wings, horns, dragon tail, scales, adorable, sitting, " + ("green scales, green scarf" if _n == "p04" else "orange and pink sunset gradient scales, golden ornaments"))
SK2 = {2: "fiery explosion, fireball burst, blast", 3: "lightning bolt, electricity, lightning strike from above"}
for _i in (3, 4, 8, 9, 18, 19, 23, 24):
    JOBS["s%02d" % _i] = (f"({SK2[(_i - 1) % 5]}:1.3), {SK_LOOK[(_i - 1) // 5]} energy, no humans, spell effect only, game vfx, clean lineart, vibrant colors, simple background, white background, centered, " + Q, NEG_CREATURE + "animal, sword, weapon, bottle, candle, torch, battery, object, ", 896, 896)

for _n in ("tab_상점", "cur_gold", "stat_1", "stat_3", "tab_설정", "tab_성장", "tab_특성", "tab_일일", "tab_패스"):   # 우편 봉투·날개도 gen_symbol.py
    del JOBS[_n]   # 단순한 기호는 tools/gen_symbol.py 가 코드로 그림


# Added: C-211 — 그림체 통일. 동료는 모두 같은 몸 틀(2.5등신)에서 그리고, 보스도 몬스터와 같은 굵은 외곽선·단순한 모양으로. 결과는 <raw 폴더>/통일 에 저장 (옛 원본은 그대로 둠)
STYLE2 = "mobile idle rpg game asset, casual fantasy, clean cel shading, bold dark outline, thick lineart, vibrant colors, "
NEG2 = NEG + "(realistic proportions, tall, long legs, mature:1.2), (ground, grass, floor, dirt, rock, shadow, drop shadow, pedestal, water puddle:1.3), painterly, "
COLORS = {"brown": (120, 80, 56), "blonde": (236, 206, 130), "golden": (232, 190, 96), "gold": (232, 190, 96), "yellow": (240, 210, 90), "cream": (240, 226, 200), "black": (52, 50, 62), "auburn": (150, 74, 46), "orange": (232, 130, 56),
          "red": (190, 50, 50), "crimson": (160, 36, 44), "green": (80, 140, 90), "olive": (120, 130, 80), "mint": (160, 226, 200), "silver": (206, 212, 224), "platinum": (236, 236, 240), "white": (240, 240, 244), "navy": (50, 60, 100),
          "pink": (240, 170, 190), "purple": (130, 90, 170), "lavender": (190, 170, 220), "blue": (110, 160, 220), "sky": (150, 200, 240), "indigo": (70, 70, 140), "peach": (244, 200, 160), "teal": (50, 140, 140), "steel": (170, 180, 196),
          "bronze": (170, 120, 70), "grey": (120, 120, 130), "leather": (130, 90, 60)}


def tone(text, d):   # 설명에 처음 나오는 색
    return next((COLORS[w] for w in text.replace(",", " ").split() if w in COLORS), d)


def dummy(hair, cloth):   # 모든 동료가 같은 비율로 서게 하는 몸 틀
    im = Image.new("RGB", (832, 1024), "white")
    d = ImageDraw.Draw(im)
    skin, dark = (240, 212, 196), tuple(v * 6 // 10 for v in cloth)
    d.rounded_rectangle((345, 520, 520, 760), 50, fill=cloth)
    for x in (350, 445):
        d.rounded_rectangle((x, 720, x + 75, 930), 26, fill=dark)
        d.rounded_rectangle((x - 5, 870, x + 100, 950), 24, fill=(100, 84, 84))
    d.rounded_rectangle((300, 540, 365, 740), 30, fill=cloth)
    d.rounded_rectangle((500, 540, 640, 600), 30, fill=cloth)
    d.ellipse((610, 535, 680, 610), fill=skin)
    d.ellipse((235, 110, 625, 540), fill=hair)
    d.ellipse((350, 230, 615, 535), fill=skin)
    return im.filter(ImageFilter.GaussianBlur(6))


INIT = {}   # 이름 → (밑그림을 만드는 함수, 다시 그리는 정도)
for _id, (_who, _look, _wear, _arm, _cos) in COMP.items():
    for _suf, _w in (("", _wear), ("_cos", _cos)):
        _tag = "1girl" if _who in ("girl", "woman") else "1boy"
        JOBS[f"comp_{_id}{_suf}"] = (Q + STYLE2 + f"solo, (chibi:1.3), (super deformed:1.1), big head, small body, short legs, {_tag}, young adult {_who}, ({_look}:1.15), {_w}, fully clothed, holding {_arm}, confident pose, standing, " + SOLO, NEG2 + "revealing clothes, cleavage, swimsuit, ", 832, 1024)
        INIT[f"comp_{_id}{_suf}"] = (lambda a=tone(_look, (150, 130, 120)), b=tone(_w, (150, 160, 190)): dummy(a, b), 0.9)


def hero_init(name, y0, x=()):   # 원본의 발밑(y0 아래에서 신발이 아닌 곳)을 흰색으로
    im = Image.open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[1])), name + ".png")).convert("RGB")
    w = Image.new("RGB", im.size, (253, 253, 253))
    keep = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(keep)
    d.rectangle((0, 0, im.width, y0), fill=255)
    for q in x:
        d.rounded_rectangle(q, 24, fill=255)
    w.paste(im, (0, 0), keep)
    return w


for _n, _d in {   # 비율이 어긋났던 동료: 설명을 단순하게
    # Removed: "comp_c46_cos": "1boy, young man, brown hair, tan skin, (white and grey stone knight armor, long pants, long cape:1.2), holding big round stone shield",
    "comp_c46_cos": "1boy, young man, (very long brown hair, long hair past shoulders:1.4), dark skin, muscular, (shiny golden armor, gold armor:1.4), long pants, golden boots, holding huge golden shield",   # Modified: C-338 — 이름은 황금 석갑인데 회색 갑옷에 다른 사람이던 것
    "comp_c21_cos": "1boy, young man, silver short hair, silver circlet, (black armor, black knight armor, dark knight:1.5), dark red cape, holding longsword",   # Added: C-338 — 흑기사 갑주가 은빛이던 것
    "comp_c43_cos": "1boy, young man, dark red hair, (black dragon horned helmet:1.2), (black armor, black dragon scale armor:1.5), (black long pants, black leg armor:1.4), black gauntlets, black boots, holding one black spear",   # Added: C-338 — 칠흑 용갑이 붉던 것
    "comp_c54_cos": "1girl, young adult woman, platinum white long hair, golden winged headpiece, (white military uniform, white coat, gold epaulettes, gold buttons:1.4), (white long pants:1.2), white boots, holding golden winged shield",   # Added: C-338 — 순백 의장복이 황토색이던 것
    "comp_c55": "1girl, young adult woman, long blonde hair, pink flower crown, (long white and gold priestess robe:1.2), holding golden scepter with rose",
}.items():
    JOBS[_n] = (Q + STYLE2 + "solo, (chibi:1.3), (super deformed:1.1), big head, small body, short legs, " + _d + ", fully clothed, confident pose, standing, " + SOLO, NEG2 + "revealing clothes, bare legs, topless male, halo, sun, circle, magic circle, food, dish, tray, bare thighs, ", 832, 1024)


def boss2(desc):
    return (Q + STYLE2 + "no humans, (chibi:1.2), giant boss monster, big head, stocky body, solo creature, intimidating glare, simple shapes, " + desc + ", " + SOLO, NEG2 + NEG_CREATURE, 1024, 1024)


for _n, _d in {
    "boss_1": "king slime, big round green jelly body, golden crown with rubies, red royal cape, wide evil grin, big round eyes",
    "boss_2": "goblin chieftain, muscular green body, bone crown, fur cape, spiked club, tusks",
    "boss_3": "sphinx, golden lion body, egyptian pharaoh headdress, blue and gold ornaments, golden wings",
    "boss_4": "frost giant king, blue ice skin, white beard, crown of ice, big ice hammer, fur armor",
    "boss_5": "kraken, purple octopus, thick tentacles, glowing yellow eyes, pirate hat",
    "boss_6": "fire dragon king, red scales, wings, golden horns, orange belly, small flames",
    "boss_7": "(griffin, eagle head, yellow beak, white feathers:1.3), golden lion body, spread wings, golden armor, small lightning",
    "boss_8": "lich emperor, skeleton sorcerer, purple and gold robe, golden crown, glowing green eyes, skull staff",
    "boss_9": "demon archduke, dark red skin, large curved horns, black wings, black armor, flaming sword",
    "boss_10": "demon king, black and crimson armor, huge horns, golden crown, long torn cape, purple aura, demonic sword",
    "raid_boss_0": "ancient stone golem, grey stone body, green moss, glowing blue runes, huge fists",
    "raid_boss_1": "leviathan sea serpent dragon, dark blue scales, glowing teal fins, fangs",
    "raid_boss_2": "demon army commander, massive black armor, horned helmet, big axe, red cape",
    "zone_boss_0": "gargoyle warrior guard, grey stone skin, bat wings, silver armor, tower shield, spear",
    "zone_boss_1": "werewolf hunter, grey fur, leather hood, crossbow, sharp claws",
    "zone_boss_2": "armored rhinoceros, silver grey hide, huge horn, spiked armor back",
    "zone_boss_3": "ghost sorcerer, hooded white robe, black face with glowing eyes, staff with blue crystal orb",
    "zone_boss_4": "living armor knight commander, silver plate armor, blue plume helmet, lance, shield, cape",
    "zone_boss_5": "executioner ogre, grey hood mask, big axe, chains",
    "zone_boss_6": "guardian dragon, silver white scales, ivory horns, wings, blue eyes",
    "zone_boss_7": "minotaur general, steel armor, big curved horns, double axe, standing on two legs",
    "zone_boss_8": "skeleton king, silver crown, fur trimmed grey cloak, big sword, blue eyes",
}.items():
    JOBS[_n] = boss2(_d)


# Added: C-211 — 엉뚱하게 나왔거나 가장자리가 잘린 아이콘
for _n, _d in {
    "e02": "round wooden shield, iron rim, shield", "e04": "hand axe, axe, wooden handle, diagonal", "e05": "pair of beige knit gloves, gloves, mittens", "e06": "waraji, straw sandals, flat, pair", "e12": "steel kite shield, plain, blue cross, shield",
    "e23": "wizard staff, wooden, blue crystal on top, diagonal", "e26": "pair of black leather gloves, gloves", "e32": "ice staff, blue ice crystal on top, silver shaft, diagonal", "e33": "red breastplate, dragon scales, armor, cuirass",
    "sys_0": "sword crossed over round shield, emblem", "ga_c03": "prayer beads, wooden bead bracelet", "ga_c05": "claw necklace, single claw pendant, leather cord", "ga_c11": "small blue shield brooch, gold trim, badge",
    "ga_c13": "fang necklace, single white fang pendant, leather cord", "ga_c21": "silver star medal, blue ribbon, medal", "ga_c32": "round glasses, golden frame, eyewear", "gw_c13": "longbow, wooden bow \\(weapon\\), bowstring",
    "gw_c24": "white and gold holy staff, blue orb on top, diagonal", "gw_c26": "silver kite shield, golden cross, shield", "gw_c37": "blue ice shield, crystal, shield",
}.items():
    JOBS[_n] = (f"({_d}:1.3), no humans, single object, simple game icon, " + STYLE2 + "glossy, no background, white background, centered, full view, " + Q,
                NEG2 + NEG_CREATURE + "animal, creature, character, face, hand, letters, cropped, close-up, realistic, ", 896, 896)


# Added: C-340 — 머리가 큰 치비 그림체가 너무 어려 보여서 → 어른 비율의 용사 일행 그림체 (용사·동료·코스튬). 하지 말라는 것을 본문에 적으면 오히려 그려지므로 NEG3 에만 적음
STYLE3 = "korean webtoon style, manhwa, fantasy webtoon character illustration, elegant detailed costume design, young adult, tall slender body, long legs, small head, sharp beautiful eyes, defined jawline, glossy hair, dignified heroic expression, natural skin color, balanced colors, crisp clean lineart, cel shading, hard edged shadows, "   # 웹툰 그림체
POSE3 = "solo, fully clothed, dynamic heroic standing pose, three-quarter view, body turned to the right, looking to the right, visible face, full body, head to toe, simple background, plain white background, centered, "
NEG3 = "painterly, oil painting, 3d, photorealistic, moe, round face, speech bubble, text, cast shadow, limited color, color tint, dual wielding, two weapons, chibi, child, loli, shota, young girl, big head, multiple heads, extra faces, old, " + NEG + "revealing clothes, cleavage, (side slit, bare legs, thighs, barefoot, feet, short skirt:1.3), miniskirt, bodysuit, wooden floor, midriff, swimsuit, topless male, 2girls, 2boys, monochrome, limited palette, oversaturated, back view, pedestal, platform, stone circle, magic circle, fire on ground, face covered, copyright text, "
HERO3 = "1boy, male focus, handsome young man, legendary hero swordsman, (short hair:1.2), messy brown hair, golden circlet, royal blue tunic, silver plate armor with gold trim, long flowing red cape, brown boots, "
W3, M3 = "1girl, beautiful young woman, mature female, ", "1boy, male focus, handsome young man, "
LS = "(long skirt, long dress:1.3), petticoat, "   # 치마가 있는 옷
COMP3 = {   # [성별, 생김새, 기본 옷, 무기, 코스튬]
    "c01": [M3, "swordsman, short brown hair, brown scarf", "brown leather armor, long pants, boots", "steel sword", "korean traditional festival clothes, white jeogori, blue vest, long pants, straw hat on back"],
    "c02": [W3, "archer, long blonde hair, purple ribbon", "green tunic, brown leather corset, brown cape, long pants, boots", "longbow", LS + "long white dress with wildflower embroidery, flower crown, green shawl"],
    "c03": [W3, "priestess, cream colored hair, prayer beads", LS + "white and gold hooded priest robe", "wooden staff with white crystal", LS + "white nun habit, white veil, gold cross necklace"],
    "c04": [M3, "rogue, black hair, green eyes", "dark grey assassin leather outfit, green hood, belts, long pants", "dagger", "black wide brim hat, long black cloak, black outfit with silver buckles"],
    "c05": [M3, "warrior, short dark brown hair, broad shoulders, muscular", "padded leather and iron armor, long pants", "large round wooden shield", "brown bear fur armor, bear head hood, fur cloak, long pants"],
    "c11": [M3, "knight, auburn hair, sturdy", "steel plate armor, blue tabard with crest", "large kite shield and lance", "ornate silver ceremonial armor, white cape, medals"],
    "c12": [W3, "fire mage, wavy long red hair, large red witch hat", LS + "long red and black wizard robe with gold trim", "ruby staff with flame", LS + "red summer yukata with firework pattern, wide obi, long kimono"],
    "c13": [M3, "hunter, dark green hair, green hood", "brown ranger leather armor with fur, quiver, long pants", "large longbow", "white winter fur hunting coat, white fur hood, long pants, boots"],
    "c14": [W3, "blacksmith, orange ponytail, goggles on head", "leather apron over brown work shirt, thick gloves, long pants, boots", "large blacksmith war hammer", LS + "elegant orange evening ball gown, gold jewelry"],
    "c15": [W3, "herbalist, olive green braided hair, headscarf", LS + "green and beige herbalist dress, satchel of herbs", "wooden staff with green leaves", LS + "yellow long dress, white apron with flower pattern"],
    "c16": [M3, "martial artist, black short spiky hair, muscular", "red martial arts uniform, black belt, long pants", "huge steel gauntlets on fists", "orange tiger stripe pattern martial arts uniform, long sleeves, tiger fur collar, long pants"],
    "c17": [M3, "bard, light brown wavy hair, feathered beret", "teal bard doublet, short cape, long pants, boots", "wooden lute", "royal court musician outfit, white ruffle collar, navy and gold coat"],
    "c21": [M3, "knight, short silver hair, silver circlet", "shining silver plate armor, long blue cape", "silver longsword", "(black plate armor, dark knight:1.4), narrow short dark red cape"],
    "c22": [W3, "wind mage, mint green long hair, gold circlet", LS + "flowing green and white robe", "wind staff with green crystal", LS + "long light blue summer dress, straw hat, white shawl"],
    "c23": [M3, "ninja, dark navy hair", "black ninja outfit, long dark scarf, armor plates, long pants", "two short swords", "dark blue festival kimono, white fox mask on side of head, long hakama"],
    "c24": [W3, "healer, light pink long hair, ribbon", LS + "white and gold healer robe, small angel wing ornament", "golden staff with blue crystal", LS + "white long nurse uniform with cape, white nurse cap, red cross emblem"],
    "c25": [M3, "berserker, wild dark red hair, muscular, scar on face", "barbarian fur and iron armor, long pants", "huge battle axe", "pirate captain long coat, tricorn hat, long pants, boots"],
    "c26": [W3, "battle nun, black hair, white nun veil", LS + "silver plate armor over long nun habit", "large silver kite shield with cross", LS + "pure white ceremonial robe with gold trim, white veil"],
    "c27": [W3, "water shrine maiden, long blue hair, white ribbon", "white and blue shrine maiden outfit, long hakama", "blue folding fan with water", "light blue summer shrine maiden outfit with flower pattern, long hakama"],
    "c28": [M3, "alchemist, (short messy orange hair:1.2), brass goggles on head", "brown alchemist long coat, potion belt, long pants", "glowing golden potion flask", "long white laboratory coat, gloves, dark shirt, long pants"],
    "c31": [W3, "swordmaster, fiery orange long ponytail", "red and gold samurai armor, long hakama", "flaming katana", LS + "red and white korean hanbok, long chima"],
    "c32": [M3, "archmage, long purple hair, glasses", "starry indigo archmage coat, wizard hat, dark long pants, boots", "star staff", "navy royal academy uniform, long coat with cape, long pants"],
    "c33": [W3, "holy knight, golden long hair, circlet", LS + "white and gold holy knight plate armor, white cape", "long white and gold spear", LS + "white wedding gown, bridal veil, wide ball gown"],
    "c34": [W3, "star archer, pale blue long hair, star hair ornament", LS + "navy and white archer outfit with silver star embroidery", "large silver longbow, archery", LS + "sparkling blue and silver stage gown, layered long dress"],
    "c35": [M3, "merchant prince, golden hair, sly smile", "luxurious dark green and gold merchant coat, feathered hat, gold necklace, long pants", "golden dagger", "casino dealer, black vest, white shirt, bow tie, long pants"],
    "c36": [W3, "moon priestess, silver white long hair, crescent moon circlet", LS + "dark blue robe with silver stars", "crescent moon staff", LS + "midnight blue evening gown with silver embroidery, shawl"],
    "c37": [M3, "ice knight, ash blue short hair", "icy blue heavy plate armor with white fur collar", "huge ice crystal shield", "white winter patrol long coat with fur, gloves, long pants, boots"],
    "c38": [W3, "musician, pink wavy long hair, music note hairpin", LS + "cream and gold long dress", "golden harp", "black orchestra suit, tailcoat, white shirt, long black pants"],
    "c41": [W3, "lightning knight, bright yellow short hair, silver circlet", "dark navy and silver plate armor with gold trim, white cape, dark blue long pants, armored boots", "huge greatsword", "heavy white knight plate armor with yellow lightning emblem, yellow cape, white long pants, armored boots"],
    "c42": [W3, "ice queen, ice blue very long hair, ice crystal crown", "(victorian ball gown, wide hoop skirt, long skirt:1.3), light blue and white dress with silver embroidery, white fur cape, high collar, long sleeves", "ice scepter", "(victorian ball gown, wide hoop skirt, long skirt:1.3), pure white winter gown with snowflake lace, white gloves, long sleeves"],
    "c43": [M3, "dragon knight, dark red hair, crimson dragon horns headgear", "crimson dragon scale full armor, dark cape", "red dragon fang spear", "(black dragon scale full armor, black armor:1.3), short black cape"],
    "c44": [W3, "high priestess, pale gold long hair, white veil, golden tiara", LS + "white and gold high priestess robe", "golden goddess scepter", LS + "white angel robe, large white feather wings, golden halo"],
    "c45": [W3, "fairy queen, mint long hair, flower crown, pointed ears, butterfly wings", LS + "leaf green royal gown", "flower scepter", LS + "pink cherry blossom royal gown"],
    "c46": [M3, "heavy knight guardian, dark skin, brown long hair, muscular", "bronze stone titan armor with glowing orange runes, long pants", "gigantic stone shield", "(full golden plate armor:1.2), red sash, golden armored boots"],
    "c47": [W3, "world tree priestess, deep green very long hair, sprout crown", LS + "white and green sacred robe", "wooden branch staff with glowing leaves", LS + "white winter robe with snowflake pattern, white fur shawl"],
    "c51": [W3, "time witch, lavender long hair, black witch hat", LS + "black and purple witch dress with gold clockwork, hourglass pendant", "clock staff", LS + "black gothic long dress with lace and roses"],
    "c52": [M3, "sun king, radiant golden hair, sun crown", "golden sun king armor, red cape", "blazing golden sword", "royal white open coat over shirt with gold ornaments, sash, long white pants, sandals"],
    "c53": [M3, "gambler, white hair, black top hat", "black gambler suit with long coat, red vest", "playing cards", "white tuxedo, red bow tie, white long pants"],
    "c54": [W3, "celestial valkyrie, platinum white long hair, winged helmet", LS + "sky blue and white celestial plate armor", "huge radiant golden winged shield", "white military dress uniform, long white coat, gold epaulettes, long white pants, white boots"],
    "c55": [W3, "goddess of life, peach golden very long hair, golden halo, flower crown", LS + "elegant white and rose goddess gown", "golden scepter with rose", LS + "dawn colored pink and orange gradient gown, shawl"],
}
# 여자 동료 의상: 서브컬처 게임풍 (비대칭·분리형 소매·겹치마에 불투명 타이츠와 롱부츠). 모두 성인, 다리는 옷으로 덮음
SK, BT = "asymmetrical layered knee-length skirt, ", "opaque %s tights, %s knee-high boots, "
STYLISH = "intricate asymmetrical fantasy gacha outfit, layered fabric, gold filigree ornaments, ribbons and belts, jewel accents"
WEAR3 = {   # [기본 옷, 코스튬] — None 이면 COMP3 그대로
    "c02": ["emerald green and white archer coat, detached sleeves, leather corset belt, short feathered cape, " + SK + BT % ("brown", "tan leather"), "white off-shoulder long dress with wildflower embroidery, flower crown, green shawl, " + LS],
    "c12": ["black and crimson mage dress with choker and v-neckline, wide sleeves with flame embroidery, corset belt, asymmetrical ruffled skirt above knee, long open overskirt, black knee-high laced boots", "red and white festival kimono with firework pattern, wide obi, long wide kimono skirt, " + LS],
    "c26": ["black and silver battle nun dress with breastplate and white veil, armored gauntlets, long split coat, " + SK + BT % ("black", "silver armored"), None],
    "c27": ["blue and white modern shrine maiden outfit, detached wide sleeves with water pattern, blue long hakama, sash", "navy and light blue festival kimono with flower pattern, detached sleeves, wide obi, blue long hakama"],
    "c31": ["red samurai coat worn open with single gold pauldron, black high collar cropped top, bare midriff, wide belt, black long hakama, armored boots", None],
    "c33": [None, "(victorian ball gown, wide hoop skirt:1.2), white wedding gown with lace long sleeves, bridal veil, flowers, " + LS],
    "c34": ["navy and white long archer coat with silver star embroidery, short cape, white long pants, silver armored boots", "sparkling blue and silver idol stage suit, star ornaments, ribbons, long coat tails, white long pants, silver boots"],
    "c36": ["dark blue priestess dress with silver stars, crescent ornaments, detached wide sleeves, sheer shawl, " + LS, "(victorian ball gown, wide hoop skirt:1.3), midnight blue gown with silver embroidery, high collar, long gloves, shawl"],
    "c38": ["cream and gold musician dress with treble clef ornaments, frilled capelet, " + SK + BT % ("black", "white"), None],
    "c41": ["navy and white armored long coat with glowing yellow lightning lines, single large pauldron, armored gauntlets, asymmetrical coat tails, dark long pants, silver armored boots", "heavy white knight plate armor with yellow lightning emblem, long white tabard, yellow cape, armored boots"],
    "c42": ["pale blue royal ice gown with chest cutout, translucent sleeves, fur trimmed long cape, crystal ornaments, asymmetrical long skirt, silver knee-high boots", None],
    "c44": [None, "(victorian ball gown, wide hoop skirt:1.3), white angel gown with gold ornaments, large white feather wings, golden halo"],
    "c45": ["leaf green and white royal dress with leaf shaped layers, puffy sleeves, flower ornaments, " + LS, None],
    "c54": ["sky blue and white armor dress with breastplate, armored pleated skirt above knee, long blue tabard, silver armored thigh-high boots", None],
    "c55": ["white and rose goddess dress, golden rose ornaments, long wide sleeves, " + LS, "dawn colored pink and orange gradient dress, golden sun ornaments, shawl, long sleeves, " + LS],
    "c14": ["cropped brown leather work jacket with rolled sleeves, cropped top, bare midriff, tool belts, thick gloves, dark work pants, heavy boots", None],
    "c51": ["black and purple witch dress with gold clockwork gears, high collar with chest cutout, detached sleeves, layered ruffled skirt above knee, long open overskirt, black knee-high laced boots", None],
}
for _id, _w in WEAR3.items():
    _c = COMP3[_id]
    COMP3[_id] = [_c[0], _c[1], _w[0] + ", " + STYLISH if _w[0] else _c[2], _c[3], _w[1] or _c[4]]
for _id, (_g, _look, _wear, _arm, _cos) in COMP3.items():
    for _suf, _w in (("", _wear), ("_cos", _cos)):
        JOBS[f"comp_{_id}{_suf}"] = (Q + STYLE3 + f"{_g}{_look}, {_w}, holding {_arm}, " + POSE3, NEG3, 832, 1216)
        INIT.pop(f"comp_{_id}{_suf}", None)
for _n, _d in {"hero": "holding holy longsword and round shield", "hero_atk": "swinging holy longsword forward, lunging attack, dynamic action pose"}.items():
    JOBS[_n] = (Q + STYLE3 + HERO3 + _d + ", " + POSE3, NEG3, 832, 1216)
    INIT.pop(_n, None)


JOBS["cos_wings"] = (Q + "fantasy game asset, (two large white feathered angel wings:1.2), gold feather tips, spread open, wings only, no humans, clean lineart, delicate shading, simple background, plain white background, centered", NEG_CREATURE + "bird, animal, emblem, ornament, staff, sword, crest, gem, metal, ", 1024, 1024)


# Added: C-427 — 메뉴·능력치·재화 아이콘을 한 그림체로 (금장식·보석·묵직한 질감). 결과는 <raw 폴더>/아이콘2
NEG4 = NEG2 + NEG_CREATURE + "flat color, simple, minimalist, vector, monochrome, dull, animal, creature, character, face, hand, letters, english text, cropped, close-up, frame, border, multiple objects, icon set, sparkle, banner, name plate, "


def icon2(tags):
    return (f"({tags}:1.35), no humans, single object, (fantasy mmorpg game icon:1.2), ornate, intricate details, gold filigree trim, polished metal, gemstone inlay, rich saturated colors, strong highlights, rim light, volumetric shading, bold silhouette, dark outline, simple background, white background, centered, full view, " + Q, NEG4, 896, 896)


ICONS2 = {
    "tab_성장": "bright green emerald crystal, faceted green gem, thick gold trim", "sys_0": "sword in front of ornate blue kite shield, sword and shield, gold trim", "sys_1": "swirling fireball, blazing fire, flame tongues, orange and yellow flame, burning", "sys_2": "silver knight helmet with red plume, helmet, gold trim",
    "tab_소환": "purple magic orb, crystal ball, four-pointed golden star in the center, gold studs", "tab_던전": "stone dungeon gate, stone arch, glowing purple portal, gold trim", "tab_상점": "fantasy market stall, small shop, red and white striped awning, wooden door, glass window, gold trim", "tab_더보기": "four square gemstone tiles, two by two, yellow blue green pink gems, gold frames",
    "sys_3": "golden bronze paw print, paw pads, amber gems, gold trim", "sys_4": "golden royal crown, crown, red ruby, blue gems",
    "stat_0": "ornate steel greatsword, sword, red gem, gold guard, diagonal", "stat_1": "red heart shaped ruby, heart gem, gold trim", "stat_2": "archery target with golden arrow in the bullseye, target, red and white rings", "stat_3": "explosive orange crystal burst, spiked star explosion, fiery shards",
    "skill_0": "giant ornate war hammer, hammer, yellow lightning impact, diagonal", "skill_1": "ornate blue sword with crescent wind slash, sword, cyan energy arc, diagonal", "skill_2": "round blue magic barrier with golden shield in the center, white star emblem",
    "cur_gold": "single thick gold coin, coin, embossed crown, shiny", "cur_gem": "blue diamond crystal, blue gemstone, faceted", "cur_stone": "purple crystal cluster, amethyst, gold base, glowing",
    "tab_강화": "blacksmith anvil with hammer on top, anvil, glowing hot sparks, gold trim", "tab_콘텐츠": "folded treasure map, aged brown parchment, painted green islands and blue sea, red x mark", "tab_업적": "golden trophy cup, trophy, two handles, blue star gem, plain dark wooden base", "tab_이벤트": "red gift box, golden ribbon bow, ornate gift", "tab_사냥": "golden hourglass with white feather wings, hourglass, blue sand",
    "tab_일일": "desk calendar, red leather header, gold rings, green check mark, parchment page", "tab_우편": "sealed envelope, letter, red wax seal, gold trim", "tab_설정": "ornate silver and gold gear, cogwheel, blue gem center", "tab_특성": "golden lightning bolt emblem, thunderbolt, blue gem", "tab_패스": "purple and gold ticket, golden star in the center, notched sides", "tab_도감": "open magic book, spellbook, golden corners, glowing pages", "tab_정보": "magnifying glass, golden ornate handle",
    "ct_raid": "two crossed ornate swords, crossed swords, red gems", "ct_tower": "stone castle tower, battlements, wooden door, red flag, gold trim", "ct_expe": "golden ornate pocket compass, navy blue dial, red and blue compass needle, compass rose, no clock",
    "mat_0": "rough grey boulder, raw ore rock, cracked stone, glowing orange crystal core", "mat_1": "purple grimoire, closed spellbook, golden star emblem, gold corners, blank cover", "mat_2": "purple soul crystal, floating crystal, swirling energy", "mat_3": "ivory bone, single bone, gold bands", "mat_4": "pink heart cut gem, pink gemstone, faceted, gold setting",
    "rune": "dark rune stone, stone slab, glowing cyan letter R rune, carved symbol", "frag": "shattered blue crystal shards, three crystal fragments", "moon": "crescent moon ornament, silver blue crescent, gold trim, stars", "fast": "two blue crystal arrowheads pointing right, fast forward symbol, gold trim",
    "role_0": "ornate blue tower shield, shield, gold trim", "role_1": "ornate red sword, sword, gold guard, diagonal", "role_2": "green cross shaped emerald, healing cross, gold trim", "role_buff": "golden double chevron pointing up, ornate gold insignia",
    "chest": "closed treasure chest, wooden chest, gold trim, gold lock, closed lid", "chest_open": "open treasure chest overflowing with gold coins, gold trim, gems",
    "coin_raid": "red medallion coin, embossed white four-pointed star, gold rim", "coin_exp": "green medallion coin, embossed white arrowhead, gold rim", "ev_dice": "ornate white dice, single die, red pips, gold trim", "ev_wheel": "fortune wheel, roulette wheel, gold rim, red and blue segments", "ev_bingo": "ornate board of nine square gems, gold frame, blue and yellow tiles",
}
def symbol(name):   # 밑그림 — gen_symbol.py 의 기호 (모양은 이대로 두고 질감만 입힘)
    import numpy as np
    import gen_symbol as gs
    a = np.zeros((gs.N, gs.N, 4), np.uint8)
    gs.SYMBOLS[name](a)
    s = Image.fromarray(a, "RGBA").resize((760, 760), Image.LANCZOS)
    im = Image.new("RGB", (896, 896), "white")
    im.paste(s, (68, 68), s)
    return im.filter(ImageFilter.GaussianBlur(2))


for _n, _d in ICONS2.items():
    JOBS[_n] = icon2(_d)
    INIT[_n] = (lambda n=_n: symbol(n), float(os.environ.get("DN", "0.76")))


def graph(pos, neg, w, h, seed, init="", dn=1.0):   # Modified: C-211 — init: 밑그림 파일 이름
    g = {
        "1": {"class_type": "CheckpointLoaderSimple", "inputs": {"ckpt_name": CKPT}},
        "2": {"class_type": "CLIPTextEncode", "inputs": {"text": pos, "clip": ["1", 1]}},
        "3": {"class_type": "CLIPTextEncode", "inputs": {"text": neg, "clip": ["1", 1]}},
        "4": {"class_type": "EmptyLatentImage", "inputs": {"width": w, "height": h, "batch_size": 1}},
        "5": {"class_type": "KSampler", "inputs": {"model": ["1", 0], "positive": ["2", 0], "negative": ["3", 0], "latent_image": ["4", 0], "seed": seed, "steps": 24, "cfg": 5.0, "sampler_name": "euler_ancestral", "scheduler": "normal", "denoise": 1.0}},
        "6": {"class_type": "VAEDecode", "inputs": {"samples": ["5", 0], "vae": ["1", 2]}},
        "7": {"class_type": "SaveImage", "inputs": {"images": ["6", 0], "filename_prefix": "art"}},
    }
    if init:   # Added: C-211
        g["8"] = {"class_type": "LoadImage", "inputs": {"image": init}}
        g["9"] = {"class_type": "VAEEncode", "inputs": {"pixels": ["8", 0], "vae": ["1", 2]}}
        g["5"]["inputs"].update(latent_image=["9", 0], denoise=dn)
    return g


def post(path, data):
    r = urllib.request.Request(URL + path, json.dumps(data).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(r) as a:
        return json.loads(a.read() or b"{}")


GAMES = ("AzurPromilia.exe", "LOSTARK.exe", "Overwatch.exe", "SC2_x64.exe", "HeroesOfTheStorm_x64.exe", "League of Legends.exe", "VALORANT-Win64-Shipping.exe", "SlayTheSpire2.exe", "EternalReturn.exe", "TFTClient-Win64-Shipping.exe")   # Modified: C-491 — TFT / C-295 / C-141


def game_running():   # 게임과 그래픽카드를 나눠 쓰면 게임이 끊기고 드라이버 오류(153)가 났음 → 게임 중에는 쉼
    if os.environ.get("GPU_SHARE"):
        return False
    t = subprocess.run(["tasklist", "/FO", "CSV", "/NH"], capture_output=True).stdout.decode("cp949", "ignore").lower()
    return any(g.lower() in t for g in GAMES)


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    pick = sys.argv[2:]
    salt = int(os.environ.get("SEED", "0"))
    todo = [n for n in JOBS if (not pick or any(p in n if not p.startswith("=") else p[1:] == n for p in pick)) and not os.path.exists(f"{out}/{n}.png")]
    t0 = time.time()
    for n in todo:   # 한 장씩 보냄 (중간에 게임이 켜지면 모델을 내리고 기다림)
        if game_running():
            post("/free", {"unload_models": True, "free_memory": True})
            print("게임 실행 중 — 대기", flush=True)
            while game_running():
                time.sleep(20)
        pos, neg, w, h = JOBS[n]
        init = ""   # Added: C-211 — COMFY_IN: ComfyUI 입력 폴더
        if n in INIT:
            init = n + ".png"
            INIT[n][0]().save(os.path.join(os.environ["COMFY_IN"], init))
        # Removed: pid = post("/prompt", {"prompt": graph(pos, neg, w, h, zlib.crc32(n.encode()) + salt)})["prompt_id"]
        pid = post("/prompt", {"prompt": graph(pos, neg, w, h, zlib.crc32(n.encode()) + salt, init, INIT[n][1] if init else 1.0)})["prompt_id"]
        hist = None
        while not hist:
            time.sleep(0.5)
            with urllib.request.urlopen(f"{URL}/history/{pid}") as r:
                hist = json.load(r).get(pid)
        if hist["status"]["status_str"] != "success":
            print("ERROR", n, str(hist["status"]["messages"])[-300:], flush=True)
            continue
        im = hist["outputs"]["7"]["images"][0]
        with urllib.request.urlopen(f"{URL}/view?" + urllib.parse.urlencode(im)) as r:
            Image.open(io.BytesIO(r.read())).convert("RGB").save(f"{out}/{n}.png")
        print(f"{n} {time.time() - t0:.0f}s", flush=True)
    print("DONE", len(todo), flush=True)


# Added: C-639 — 이름과 다르거나 투박하던 장비 아이콘 (item2, seed: e03 6126·아래 벨트 잘라 냄, e05·e45 6113)
GEAR_639 = {
    "e03": "brown leather hat, adventurer hat, wide brim, stitched leather, belt band with buckle, single small feather",
    "e05": "pair of brown leather gloves, gloves, stitched, buckle strap, fur cuff",
    "e45": "pair of emerald green and gold armored boots, boots, large white feathered wings on heels, winged footwear, green gem, gold trim",
}
for _n, _d in GEAR_639.items():
    JOBS[_n] = item2(_d)


if __name__ == "__main__":
    main()
