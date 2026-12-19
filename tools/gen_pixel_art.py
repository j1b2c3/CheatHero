# Added: 임시 픽셀 아트 생성기 — python tools/gen_pixel_art.py  → assets/pixel/*.png (용사·몬스터 4종·보스·월드 10종 배경). 그림이 생기면 이 폴더 PNG 만 교체.
import math, os
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "pixel")
os.makedirs(OUT, exist_ok=True)

HERO = """
....KKKKK.....
...KHHHHHK....
..KHHHHHHHK...
..KHSSSSSHK...
..KSSKSSKSK...
..KSSSSSSSK...
...KSSSSSK....
..KKBBBBBKK...
.KRKBBYBBKWK..
.KRKBBBBBKWK..
.KRKBBBBBKWK..
.KRRKBBBKSKWK.
..KRKDDDKK.W..
...KDDKDDK.W..
...KDDKDDK.K..
...KKKKKKK....
"""
SLIME = """
....KKKKKK....
..KKMMMMMMKK..
.KMMMMMMMMMMK.
.KMMWMMMMWMMK.
KMMMKMMMMKMMMK
KMMMMMMMMMMMMK
KMMMMMMMMMMMMK
.KMMMMMMMMMMK.
..KKKKKKKKKK..
"""
# Added: 풍뎅이 몬스터 (14x10, 오른쪽을 보게 그림. 사막 제국 전용 — 버섯 자리. 등껍질 M·줄무늬 L·뿔 K)
SCARAB = """
...........K..
....KKKKK..KK.
..KKMMLMMKKKMK
.KMMMMLMMMKMMK
KMMMMMLMMMKYMK
KMMMMMLMMMKMMK
.KMMMMLMMKKKK.
..KKKKKKKK....
..K.K..K.K....
.K..K..K..K...
"""
# Added: 펭귄 몬스터 (11x13, 오른쪽을 보게 그림. 얼음 왕관 전용 — 뱀 자리. 등 L·흰 배 W·부리/발 Y)
PENGUIN = """
...KKKKK...
..KLLLLLK..
.KLLLLWKWK.
.KLLLLWWYYK
.KLLLWWWKK.
KLKLWWWWWK.
KLKLWWWWWK.
KLKLWWWWWK.
.KLLWWWWWK.
.KLLWWWWK..
..KLLLLLK..
..KYYKYYK..
..KKKKKKK..
"""
# Added: 구름 정령 몬스터 (15x10, 오른쪽을 보게 그림. 천공 도시 전용 — 버섯 자리, 떠 있음. 흰 몸 W·그림자 L·눈 K·볼 R)
CLOUD = """
.....KKK.......
...KKWWWKKK....
..KWWWWWWWWK...
.KWWWWWWWKWKK..
KWWWWWWWWKWWWK.
KWWWWWWWWWWRWWK
KLWWWWWWWWWWWWK
.KLLWWWWWWWWLK.
..KKLLLLLLLLK..
....KKKKKKKK...
"""
# Added: 임프 몬스터 (13x13, 오른쪽을 보게 그림. 마계 관문 전용 — 버섯 자리. 몸 M·날개 L·눈 Y·뿔 W·꼬리)
IMP = """
....K...K....
...KWK.KWK...
...KMKKKMK...
..KMMMMMMMK..
KKKMMMKYMYK..
KLLKMMMMMMK..
KLLLKMKWWK...
.KLLKMMKKMK..
..KKMMMMMMMK.
.K..KMMMMK.K.
KMK.KMKKMK...
.KMKKMK.KMK..
..KK.KK..KK..
"""
# Added: 좀비 몬스터 (14x14, 오른쪽을 보게 그림. 망자의 땅 전용 — 고블린 자리. 피부 M·누더기 옷 L·눈 Y·앞으로 뻗은 팔)
ZOMBIE = """
...KKKKK......
..KMMMMMK.....
..KMMKYMK.....
..KMMMMMK.....
..KMMKKKK.....
...KMMMK......
..KLLLLLKKKKKK
.KLLLLLKMMMMMK
.KLLLLLKKKKKKK
.KLLLLLKMMMMMK
.KLLKLLKKKKKK.
..KLKKLK......
..KMK.KMK.....
..KKK.KKKK....
"""
# Added: 불꽃 정령 몬스터 (12x13, 오른쪽을 보게 그림. 화산 요새 전용 — 슬라임 자리, 떠 있음. 바깥 불 R·안쪽 불 Y·심지 W·눈 K)
FLAME = """
......K.....
.....KRK....
..K..KRK.K..
.KRK.KRRKRK.
.KRRKRYRRRK.
KRRRRYYRRRRK
KRRYYYYYYRRK
KRYYYWKYKYRK
KRYYWWKYKYRK
KRYYWWWWWYRK
.KRYYWWWYRK.
..KRRYYYRK..
...KKKKKK...
"""
# Added: 마왕군 기사 몬스터 (13x15, 오른쪽을 보게 그림. 마왕성 전용 — 슬라임 자리. 갑옷 M·이음새 L·눈 R·뿔 W·검날 W)
DKNIGHT = """
..K.....K....
.KWK.KKKWK...
..KKKMMMKK...
...KMMMMMK..K
...KMKRKRK.KW
...KMMMMMK.KW
..KKKMMMKK.KW
.KMLKMMMKMKKW
.KMLKLLLKMMKK
.KMLKMMMKKMK.
..KKKLLLK.KK.
...KMMKMMK...
...KMK.KMK...
...KLK.KLK...
..KKKK.KKKK..
"""
# Added: 용암 도롱뇽 몬스터 (15x9, 오른쪽을 보게 그림 — 머리 오른쪽. 화산 요새 전용 — 고블린 자리. 몸 M·등 무늬 Y·배 L·눈 W/K)
SALAMANDER = """
.........KKKK..
.......KKMMWKK.
KK...KKMYMMMKMK
KMKKKMMYMYMMMMK
.KMMMMYMMMMMMK.
..KMMMMMMMLLK..
...KMLLLLLLK...
...KMK.KMK.KMK.
...KK..KK..KK..
"""
# Added: 눈사람 몬스터 (11x14, 오른쪽을 보게 그림 — 당근 코 오른쪽. 얼음 왕관 전용 — 해골 자리. 눈 W·그림자 L·모자 M·코 Y·목도리 R·팔 T)
SNOWMAN = """
...KKKKK...
...KMMMK...
..KKKKKKK..
...KWWWK...
..KWWKWKK..
..KWWWWYYK.
..KLWWWWK..
.KRRRRRRK..
TKWWWKWWKT.
.TKWWWWWKT.
.KWWWKWWWWK
.KLWWWWWWWK
.KLLWWWWWLK
..KKKKKKKK.
"""
# Added: 해파리 몬스터 (12x12, 오른쪽을 보게 그림 — 눈이 오른쪽. 심해 왕국 전용 — 슬라임 자리, 떠 있음. 갓 M·광택 W·안쪽 L·촉수 L)
JELLY = """
...KKKKKK...
..KMMMMMMK..
.KMWWMMMMMK.
.KMWMMMMMMK.
KMMMMMMKMKMK
KMMLLLLLLMMK
.KKKKKKKKKK.
..KLKLKLKLK.
..KLKLKLKL..
...KLK.KLK..
...KL..KL...
....K...K...
"""
# Added: 하늘새 몬스터 (13x10, 오른쪽을 보게 그림. 천공 도시 전용 — 고블린 자리, 떠 있음. 몸 M·날개 L·배 W·부리 Y·눈 K)
SKYBIRD = """
....KKK......
...KLLLK.....
..KLLLLLK.KK.
.KLLLLLKKMMK.
KLLLLKMMMKMYY
.KKKKMMMMMMYK
...KMMWWWMMK.
..KMMWWWWMK..
..KKMMMMMKK..
...KYK.KYK...
"""
# Added: 꿀벌 몬스터 (13x10, 오른쪽을 보게 그림. 초원 왕국 전용 — 박쥐 자리, 떠 있음. 노랑 Y·검은 줄 K·날개 W·침 K)
BEE = """
...KKK.KKK...
..KWWWKWWWK..
..KWWWKWWWK..
...KKKKKKK...
..KYYKYYKYYK.
.KYKYYKYYKWKK
KKYKYYKYYKKKK
.KYKYYKYYKYK.
..KYYKYYKYYK.
...KKKKKKKK..
"""
# Added: 개구리 몬스터 (13x10, 오른쪽을 보게 그림. 고블린 밀림 전용 — 해골 자리. 몸 M·배 P·눈 W/K·혀 R)
FROG = """
.......KK.KK.
......KWWKWWK
......KWKKWKK
..KKKKMMMMMMK
.KMMMMMMMMMMK
KMMMMMMMMRRRK
KMMMPPPPPMMK.
KMMKPPPPPKMK.
.KMMKKKKKMMK.
.KKKK...KKKK.
"""
# Added: 선인장 몬스터 (13x14, 오른쪽을 보게 그림 — 눈·입이 오른쪽. 모래 사막 전용 — 해골 자리. 몸 M·그늘 L·가시 W·꽃 R/P/Y·화분 T)
# Modified: CACTUS 는 배경 소품 이름과 겹쳐 MON 붙임
CACTUS_MON = """
....KKKKK....
...KRPYPRK...
...KWMMMMK...
...KMKMKMK...
KK.KMMMRMK.KK
KMKKMMMMLKKMK
KMMMMWMMLMMMK
.KKKMMMMLKKK.
...KMWMMLK...
...KMMMMLK...
...KMMWMLK...
...KMMMMLK...
..KTTTTTTTK..
..KKKKKKKKK..
"""
# Added: 지옥견 몬스터 (15x10, 오른쪽을 보게 그림 — 머리가 오른쪽. 마계 관문 전용 — 뱀 자리. 몸 M·그늘 L·눈 R·이빨 W·불꽃 꼬리 Y)
# Modified: 여우처럼 보여 뿔(H)·등 불꽃(Y) 추가
HELLHOUND = """
..........K.K..
.........KHKHK.
KK......KMMMMK.
KYK.Y.Y.KMMRMKK
.KYK.YKYKMMMMMK
..KKMMMMMMMWWK.
...KMMMMMMMMK..
...KMLMMMLMMK..
...KLK..KLKKLK.
...KKK..KKKKKK.
"""
# Added: 가고일 몬스터 (13x12, 오른쪽을 보게 그림 — 얼굴이 오른쪽. 마왕성 전용 — 뱀 자리, 떠 있음. 돌 몸 M·날개 L·붉은 눈 R·송곳니 W)
GARGOYLE = """
.......K..K..
KK....KMKKMK.
KLK...KMMMMK.
KLLK..KMRMRK.
KLLLKKMMMWWMK
KLLLLKMMMMMK.
.KLLLKMMLMMK.
..KLLKMMLMMK.
...KKKMMMMK..
....KMMKMMK..
....KMK.KMK..
...KKK..KKK..
"""
# Added: 식인초 몬스터 (13x13, 오른쪽을 보게 그림 — 입이 오른쪽. 고블린 밀림 전용 — 버섯 자리. 머리 R·점·이빨 W·줄기 M·잎 그늘 L)
MANEATER = """
......KKKK...
.....KRRRRK..
....KRRWRWRK.
....KRKRRRRRK
....KRRRKKKKK
....KRRKWKWK.
.....KRRRRK..
......KMMK...
..KK..KMK....
.KMMK.KMK.KK.
..KMMKKMKKMMK
...KKKMMMKKK.
...KLLLLLLK..
"""
# Added: 물범 몬스터 (14x9, 오른쪽을 보게 그림 — 머리가 오른쪽. 얼음 왕관 전용 — 슬라임 자리. 몸 M·배 그늘 L·코 W)
# Modified: 장화처럼 보여 머리를 둥글게·등 점(L)·밝은 배(P)·앞지느러미
SEAL = """
..........KKK..
.........KMMMK.
........KMMKMMK
........KMMMMWK
...KKKKKMMMMMK.
..KMMLMMMMLMK..
.KMMMMMMLMMMK..
KKMMPPPPPKMMK..
K.KKKKKKKKLLK..
"""
# Added: 토끼 몬스터 (12x12, 오른쪽을 보게 그림 — 얼굴이 오른쪽. 초원 왕국 전용 — 버섯 자리. 털 W·그늘 L·귀 안 P·코 R)
RABBIT = """
.......K.K..
......KWKWK.
......KWKWK.
......KPKPK.
.....KWWWWWK
.....KWWKWRK
..KK.KWWWWWK
.KWWKKWWWWK.
.KWWWWWWWWK.
..KWWLWWWLK.
..KWWKKWWKK.
...KKK.KKK..
"""
# Added: 악마의 눈 몬스터 (13x8, 오른쪽을 보게 그림 — 눈동자가 오른쪽. 마계 관문 전용 — 해골 자리, 떠 있음. 흰자 W·홍채·핏줄 R·날개 L)
DEYE = """
K...KKKKK...K
LK.KWWWWWK.KL
LLKWWWWRRWKLL
LLKWWWRKKRKLL
LKKWWWWRRWKKL
.K.KWRWWWWK.K
....KWWWWK...
.....KKKK....
"""
# Added: 미믹 몬스터 (12x10, 오른쪽을 보게 그림 — 눈이 오른쪽. 마왕성 전용 — 해골 자리. 나무 T·금테·자물쇠 Y·눈·입속 R·이빨 W)
MIMIC = """
..KKKKKKKK..
.KTTTTTTTTK.
KTTYTTTTRKTK
KKKKKKKKKKKK
KWKWKWKWKWRK
KRRRRRRRRRRK
KWKWKWKWKWKK
KTTTTYYTTTTK
KTTTTTTTTTTK
KKKKKKKKKKKK
"""
# Added: 물고기 몬스터 (14x9, 오른쪽을 보게 그림. 심해 왕국 전용 — 박쥐 자리)
FISH = """
.....KKKK.....
...KKMMMMKK...
K.KMMMMMMMMK..
KKMMLMMMMKYMK.
KMMMLMMMMKKMMK
KKMMLMMMMMMMK.
K.KMMMMMMMMK..
...KKMMMMKK...
.....KKKK.....
"""
BAT = """
K..............K
KK....KKKK....KK
KKK..KMMMMK..KKK
KMMKKMMMMMMKKMMK
KMMMMMKMMKMMMMMK
.KMMMMMMMMMMMMK.
..KKMMMKKMMMKK..
....KKK..KKK....
"""
GOBLIN = """
.K........K.
KMK.KKKK.KMK
.KMKMMMMKMK.
..KMMMMMMK..
..KMKMMKMK..
..KMMMMMMK..
...KMKKMK...
..KKLLLLKK..
.KMKLLLLKMK.
.KMKLLLLKMK.
..KKLLLLKK..
...KLKKLK...
...KLKKLK...
..KKKKKKKK..
"""
MUSH = """
....KKKKKK....
..KKMMMMMMKK..
.KMMWWMMMWWMK.
KMMWWWMMMWWWMK
KMMMWWMMMMWMMK
KKKKKKKKKKKKKK
..KSSSSSSSSK..
..KSKSSSSKSK..
..KSSSSSSSSK..
...KSSSSSSK...
....KKKKKK....
"""
# Added: 다섯 번째 일반 몬스터 — 해골 병사 (뼈는 흰색, 투구·방패는 월드 색)
SKULL = """
...KKKKKK...
..KMMMMMMK..
..KWWWWWWK..
..KWKKWKKW..
..KWKKWKKW..
..KWWWKWWWK.
...KWKWKWK..
..KKKKKKKK..
.KMKWKWWKWK.
.KMKKWWWKWK.
.KMK.KWK.K..
..K..KWK....
....KWKWK...
...KWK.KWK..
...KK...KK..
"""
BOSS = """
.Y..Y..Y..Y..Y..Y.
.YYYYYYYYYYYYYYYY.
..KKKKKKKKKKKKKK..
.KMMMMMMMMMMMMMMK.
KMMMMMMMMMMMMMMMMK
KMMKMMMMMMMMMMKMMK
KMMKKMMMMMMMMKKMMK
KMMMMMMMMMMMMMMMMK
KMMMMKWMWMWMKMMMMK
.KMMMMKWWWWKMMMMK.
.KMMMMMKKKKMMMMMK.
KKMMMMMMMMMMMMMMKK
KMKMMMMMMMMMMMMKMK
KMKMMMMLLLLMMMMKMK
.KKMMMMLLLLMMMMKK.
..KMMMMMKKMMMMMK..
..KMMMMK..KMMMMK..
..KKKKKK..KKKKKK..
"""
# Added: 월드 3 보스 — 거대 전갈 (18x18, 오른쪽을 보게 그림 — 전투에서 뒤집혀 용사 쪽. 꼬리 독침 R, 눈 Y)
SCORPION = """
..................
...KKK............
..KMMMK...........
..KMRRK...........
...KMMK...........
....KMK...........
....KMK...........
....KMMK.....KK.KK
.....KMMK...KMMKMMK
......KMMK..KMMMMMK
.......KMMKKKKMMMK.
......KMMMMMMMKKK..
.....KMLLLLLMMYMK..
....KMMLLLLLMMMMMK.
....KMMMMMMMMMMMMK.
.....KKKKKKKKKKKK..
.....K.K.K.K.K.K...
....K.K.K.K.K.K.K..
"""
# Added: 월드 7 보스 — 거대 독수리 (18x18, 오른쪽을 보게 그림 — 전투에서 뒤집혀 용사 쪽. 흰 머리 W, 노란 부리·발 Y)
EAGLE = """
KK................
KLKK..............
.KLLKK......KKK...
.KLLLLKK...KWWWK..
..KLLLLLK.KWWKWWK.
..KLLLLLLKWWWWWYYK
...KLLLLLKWWWWKYK.
...KKLLLLMMWWK.K..
..KLLKLLMMMMMK....
.KLLLLLMMMMMMMK...
KLLLLKKMMMMMMMK...
KKKKK..KMMMMMMK...
.......KMMMMMK....
......KMKMMMK.....
.....KMK.KMK......
.....KMK.KYK......
.....KYK.KYYK.....
....KYYK..KK......
"""
# Added: 월드 9 보스 — 마족 (18x18, 오른쪽을 보게 그림. 박쥐 날개 L·흰 뿔 W·노란 눈 Y·꼬리)
DEMON = """
K............W..W.
LK...........KW.WK
LLK.........KMMMMK
LLLK........KMMYMY
LLLLK.......KMMMMK
LLKLLK.......KWKWK
LK.KLLK....KKMMMK.
K...KLLK..KMMMMMMK
.....KLLKKMMMMMMMK
......KLLMMMMKMMMK
.......KMMMMMKKMK.
...KK..KMMMMMK.K..
..KMK..KMMMMMK....
..KMK..KMMKMMK....
...KMKKMMK.KMMK...
....KMMMK..KMMK...
.....KKK...KYYK...
...........KKKK...
"""
# Added: 월드 8 보스 — 거대 유령 (18x18, 오른쪽을 보게 그림. 흰 몸 W·그림자 L·빛나는 눈 Y, 아래는 떠 있는 꼬리)
GHOST = """
......KKKKKK......
....KKWWWWWWKK....
...KWWWWWWWWWWK...
..KWWWWWWWWWWWWK..
..KWWWWWWKKWWKKWK.
.KWWWWWWWKYWWKYWK.
.KWWWWWWWKKWWKKWK.
.KWWWWWWWWWWWWWWK.
KWKWWWWWWWKKKWWWK.
KWWKWWWWWKLLLKWWK.
.KWWWWWWWWKKKWWWWK
..KLWWWWWWWWWWWWWK
..KLLWWWWWWWWWWWK.
...KLLWWWWWWWWLK..
...KLLLWWLWWLLLK..
....KLKLLKLLKLK...
.....K.KK.KK.K....
..................
"""
# Added: 월드 2 보스 — 고블린 왕 (18x18, 오른쪽을 보게 그림. 금 왕관 Y·뾰족 귀·가죽 옷 H·나무 몽둥이 T)
GOBKING = """
.....K.K.K........
.....KYKYK........
.K...KYYYK...K....
KMK.KKKKKKK.KMK...
.KMKMMMMMMMKMK..KK
..KMMMMMMMMMK..KTTK
..KMMKRMMKRMK..KTTK
..KMMMMMMMMMK.KTTK.
...KMMWKWKMK..KTK..
...KKMMMMMKK.KTK...
..KHHKKKKKHHKKMK...
.KMHHHHHHHHHMMK....
.KMKHHHHHHHKKK.....
..KKHHHHHHHK.......
...KHHHKHHHK.......
...KMMK.KMMK.......
...KMMK.KMMK.......
..KKKKK.KKKKK......
"""
# Added: 월드 10 보스 — 마왕 (18x18, 오른쪽을 보게 그림. 검은 뿔 왕관 Y·창백한 얼굴 S·붉은 눈 R·망토 M(안감 L)·지팡이 T 끝 보석 R)
MAOU = """
....K.KKK.K.......
...KYKYYYKYK...KK.
...KYYYYYYYK..KRRK
..KKKKKKKKKKK.KRRK
..KSSSSSSSSK...KK.
..KSRSSSSRSK...KT.
..KSSSSSSSSK...KT.
...KSSKKSSK...KTK.
..KKKSSSSKKK..KTK.
.KMMMKKKKMMMKKTK..
KMMLLMMMMMMMMKTK..
KMMLLMMMMMMMMKK...
KMMLLMMMYMMMMMK...
KMMLLMMMMMMMMMK...
KMMLLMMMMMMMMMK...
.KMMLLMMMMMMMMK...
.KMMLLLMMMMMMMMK..
.KKKKKKKKKKKKKKK..
"""
# Added: 레이드 보스 — 심연의 레비아탄 (18x18, 오른쪽을 보게 그림. 물 위로 솟은 바다뱀, 지느러미 L·배 P·눈 Y)
LEVIATHAN = """
..........KKKK....
.........KMMMMK...
........KMMMYMMK..
....K...KMMMMMWKK.
...KLK..KMMMMKWKWK
..KLLLK.KMMMK.KK..
..KLLLLKKMMMK.....
...KLLKMMMPK......
....KKMMMPPK......
.....KMMMPK.......
....KMMMPPK.......
...KMMMPPK...KK...
..KMMMPPK...KMMK..
..KMMPPK...KMMMMK.
.KMMMPKK..KMMKKMK.
.KMMMMMKKKMMK..KK.
KMMMMMMMMMMK......
KKKKKKKKKKK.......
"""
# Added: 월드 4 보스 — 설인 (18x18, 오른쪽을 보게 그림. 흰 털 W·털 그림자 L·푸른 얼굴 M·눈 Y·송곳니 W)
YETI = """
.....KKKKKKK......
....KWWWWWWWKK....
...KWWWWWWWWWWK...
..KWWWWWKKKKKWWK..
..KWWWWKMMMMMKWK..
.KWWWWWKMYMMYMK...
.KWWWWWKMMMMMMK...
.KWWWWWKMKWKWMK...
KWWLWWWWKKMMKKWK..
KWLLWWWWWWKKWWWWK.
KWLLWWWWWWWWWLWWWK
KWLLWWWWWWWWWLKMMK
.KLLWWWWWWWWWLKMMK
.KKLLWWWWWWWLLK.K.
..KLLLWWWWWLLLK...
..KLLWWK.KWWLLK...
..KWWWWK.KWWWWK...
..KKKKKK.KKKKKK...
"""
# Added: 월드 1 보스 — 왕관 슬라임 킹 (18x18, 오른쪽을 보게 그림 — 눈이 오른쪽. 왕관 Y·보석 R, 광택 W, 그림자 L)
SLIMEKING = """
.......Y..Y..Y....
.......YYYYYYY....
.......YRYYRYY....
......KKKKKKKKK...
....KKMMMMMMMMMKK.
...KMMWWMMMMMMMMMK
..KMMWWMMMMMMMMMMK
..KMMWMMMMMKMMMKMK
.KMMMMMMMMMKMMMKMK
.KMMMMMMMMMMMMMMMK
KMMMMMMMMMMMKKKMMK
KMMMMMMMMMMMMMMMMK
KMMMMMMMMMMMMMMMMK
KMLMMMMMMMMMMMMMLK
KMLLMMMMMMMMMMMLLK
.KLLLLLLLLLLLLLLK.
..KKKKKKKKKKKKKK..
..................
"""
# Added: 레이드 보스 "파괴의 거인" — 외눈 거인 (18x18, 오른쪽을 보게 그림. 피부 M·그림자 L·외눈 W/Y·뿔 W·허리띠 H·몽둥이 T)
TITAN = """
.......KK.........
......KWWK........
....KKKKKKKK......
...KMMMMMMMMK.....
...KMMKKKKMMK.....
...KMKWWYWKMK.....
...KMKWWWWKMK..KK.
...KMMKKKKMMK.KTTK
....KMMKKMMK..KTTK
..KKKMMMMMMKKKTTK.
.KMMMMMMMMMMMMMK..
KMLMMMMMMMMMMKMK..
KMLKMMMMMMMMMKK...
KLLKHHHHHHHHK.....
.KK.KMMMKMMMK.....
....KMMLKLMMK.....
...KMMMLKLMMMK....
...KKKKKK.KKKKK...
"""
# Added: 레이드 보스 "마왕군 총사령관" — 뿔 투구 갑옷 장군 (18x18, 오른쪽을 보게 그림. 갑옷 M·망토 L·뿔·장식 Y·눈 R·대검 W)
GENERAL = """
..KK......KK....K.
.KYK......KYK..KWK
.KYYKKKKKKYYK..KWK
..KYMMMMMMYK...KWK
...KMMKKKKMK...KWK
...KMKRKKRMK...KWK
...KMMMMMMMK...KWK
.KKKKMMMMMKKKK.KWK
KLLKMMYYYMMKMMKKWK
KLLKMMMYMMMKMMKYYK
KLLKMMMMMMMKKMMKKK
KLLKMMMMMMMK.KK...
KLLLKYYYYYKL......
KLLLKMMKMMKLK.....
.KLLKMMKMMKLLK....
.KLKMMMKMMMKLK....
..KKMMMKMMMKK.....
...KKKKKKKKKK.....
"""
# Added: 월드 5·10 보스 — 날개 달린 드래곤 (18x18, 오른쪽을 보게 그림 — 전투에서 뒤집혀 용사 쪽, 노란 눈·흰 이빨)
DRAGON = """
..K.......K.......
.KLK.....KLK......
KLLLK...KLLLK.....
KLLLLK.KLLLLKKKK..
.KLLLLKLLLLKMMMMK.
..KLLLLLLLKMMMKYMK
...KLLLLLKMMMMMMMK
....KKKKKMMMMMWKWK
.....KMMMMMMKKKKK.
....KMMMMMMMMK....
...KMMMMPPPPMMK...
..KKMMMMPPPPMMK...
.KMKMMMMPPPPMMK...
KMK.KMMMMMMMMK....
KK..KMMKKKKMMK....
...KMMK....KMMK...
...KKKK....KKKK...
..................
"""
# Added: 짝수 월드 보스 — 뿔 달린 골렘 (같은 18x18, 노란 눈·금 간 바위 몸 — 붉은 월드에서도 눈이 보이게)
GOLEM = """
.KK............KK.
.KWK..........KWK.
..KWK.KKKKKK.KWK..
...KWKMMMMMMKWK...
...KMMMMMMMMMMK...
..KMMYYMMMMYYMMK..
..KMMYYMMMMYYMMK..
..KMMMMMLLMMMMMK..
...KMMKWWWWKMMK...
.KKKKMMKKKKMMKKKK.
KLLMKMMMLMMMMKMLLK
KLLMKMMMMLMMMKMLLK
KLLKKMMMLMMMMKKLLK
.KK.KMMMMMLMMK.KK.
....KMMMMMMMMK....
....KLLLKKLLLK....
...KLLLLK.KLLLLK..
...KKKKKK.KKKKKK..
"""
BASE = dict(K=(24, 18, 32), S=(240, 200, 165), H=(110, 70, 35), B=(70, 130, 235), D=(40, 70, 150), R=(210, 40, 55),
            W=(240, 240, 250), Y=(250, 210, 60))
# 월드 1~10 : [하늘 위, 하늘 아래, 몬스터 주색]
# Removed: 예전 색 표 (월드 이름과 안 맞음 — 심해가 노을 주황, 화산이 모래색, 천공이 밤 보라 등)
# WORLDS = [((90, 165, 240), (190, 230, 255), (80, 200, 90)), ((40, 25, 90), (130, 90, 180), (150, 80, 200)),
#           ((50, 180, 215), (240, 230, 180), (60, 170, 220)), ((75, 100, 115), (150, 180, 180), (130, 150, 160)),
#           ((240, 130, 75), (255, 215, 130), (230, 100, 50)), ((230, 150, 50), (240, 215, 150), (210, 170, 60)),
#           ((30, 20, 50), (100, 50, 100), (120, 60, 160)), ((215, 100, 40), (240, 190, 90), (220, 70, 30)),
#           ((130, 180, 230), (240, 245, 255), (180, 220, 245)), ((50, 12, 25), (140, 25, 40), (200, 30, 50))]
# Modified: data/zone_bosses.csv 의 월드 이름에 맞춘 색 (초원·고블린 밀림·사막 제국·얼음 왕관·심해 왕국·화산 요새·천공 도시·망자의 땅·마계 관문·마왕성)
WORLDS = [((90, 165, 240), (190, 230, 255), (80, 200, 90)),     # 1 초원 왕국: 파란 하늘 · 초록
          ((40, 110, 70), (150, 200, 120), (120, 170, 50)),     # 2 고블린 밀림: 짙은 숲 초록
          ((50, 180, 215), (240, 230, 180), (200, 150, 70)),    # 3 사막 제국: 맑은 하늘 · 모래
          ((130, 180, 230), (240, 245, 255), (150, 210, 245)),  # 4 얼음 왕관: 하늘색 · 눈
          ((15, 40, 90), (40, 120, 165), (40, 190, 180)),       # 5 심해 왕국: 깊은 파랑 · 청록
          ((55, 20, 20), (190, 80, 40), (230, 90, 30)),         # 6 화산 요새: 검붉은 하늘 · 용암 주황
          ((110, 170, 250), (250, 240, 220), (240, 200, 80)),   # 7 천공 도시: 밝은 하늘 · 금빛
          ((30, 20, 50), (100, 50, 100), (120, 60, 160)),       # 8 망자의 땅: 밤 보라
          ((60, 15, 60), (150, 40, 90), (190, 50, 140)),        # 9 마계 관문: 자줏빛 마계
          ((50, 12, 25), (140, 25, 40), (200, 30, 50))]         # 10 마왕성: 검붉은


def sprite(art, pal, name, scale=1):
    rows = art.strip("\n").split("\n")
    w = max(len(r) for r in rows)
    im = Image.new("RGBA", (w, len(rows)), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c in pal:
                im.putpixel((x, y), pal[c] + (255,))
    im.save(os.path.join(OUT, name))


def lighten(c, t):
    return tuple(int(v + (255 - v) * t) for v in c)


def mul(c, t):
    return tuple(int(v * t) for v in c)


sprite(HERO, BASE, "hero.png")
# Added: 걷기 2번째 프레임 (다리 벌림)
rows = HERO.strip("\n").split("\n")
rows[13:16] = [".KDDK..KDDK.W.", ".KDDK..KDDK.K.", ".KKKK..KKKK..."]
sprite("\n".join(rows), BASE, "hero_2.png")
# Added: 공격 프레임 — 세워 든 검을 앞으로 내지름 (폭 14 → 19)
ATK = """
....KKKKK..........
...KHHHHHK.........
..KHHHHHHHK........
..KHSSSSSHK........
..KSSKSSKSK........
..KSSSSSSSK........
...KSSSSSK.........
..KKBBBBBKK........
.KRKBBYBBKK........
.KRKBBBBBKSKKKKKKK.
.KRKBBBBBKSKWWWWWWK
.KRRKBBBKKKKKKKKKK.
..KRKDDDKK.........
...KDDKDDK.........
...KDDKDDK.........
...KKKKKKK.........
"""
sprite(ATK, BASE, "hero_atk.png")
TREE = """
....KKKK....
..KKLLMMKK..
.KLLMMMMMMK.
KLMMMMMMLMMK
KMMMLMMMMMMK
KMMMMMMMMMMK
.KMMMMMMLMK.
..KKMMMMKK..
....KTTK....
....KTTK....
....KTTK....
...KKKKKK...
"""
# Added: 월드별 나무 대체 그림 (같은 12x12 틀) — 사막 선인장 · 얼음 눈 덮인 침엽수 · 심해 산호
CACTUS = """
.....KK.....
....KLMK....
.KK.KLMK....
KLMKKLMK.KK.
KLMKKLMKKLMK
KLMMMLMKKLMK
.KMMMLMMMLMK
....KLMKKKK.
....KLMK....
....KLMK....
....KLMK....
...KKKKKK...
"""
PINE = """
.....KK.....
....KWWK....
...KWMMWK...
...KMMMMK...
..KWWMMWWK..
..KMMMMMMK..
.KWWMMMMWWK.
.KMMMMMMMMK.
KKKKKKKKKKKK
....KTTK....
....KTTK....
...KKKKKK...
"""
CORAL = """
.KK.....KK..
KLMK...KLMK.
KLMK.KKKLMK.
.KLMKLMKMK..
.KLMKLMKMK..
..KLMLMMK.KK
..KLMMMK.KLM
...KLMMKKLMK
...KLMMMMMK.
....KLMMK...
....KLMK....
...KKKKKK...
"""
# Added: 잎 없는 죽은 나무 (12x12) — 화산·망자의 땅·마계 관문·마왕성
DEADTREE = """
.K.......K..
KTK..K..KTK.
.KTKKTK.KTK.
..KTKTKKTK..
K..KTTKTK..K
TK..KTTK..KT
KTKKKTTKKKTK
.KTTTTTTTTK.
...KKTTKK...
....KTTK....
....KTTK....
...KKKKKK...
"""
# Added: 천공 도시 대리석 기둥 (12x12, 금 장식 띠)
PILLAR = """
KKKKKKKKKKKK
KYYYYYYYYYYK
.KKKKKKKKKK.
..KWLWWLWK..
..KWLWWLWK..
..KWLWWLWK..
..KWLWWLWK..
..KWLWWLWK..
..KWLWWLWK..
.KKKKKKKKKK.
KYYYYYYYYYYK
KKKKKKKKKKKK
"""
ROCK = """
...KKKK...
..KLLMMK..
.KLMMMMMK.
KLMMMMMMMK
KMMMMMMMMK
.KKKKKKKK.
"""
# Added: 뱀 몬스터 (12x13) — 머리를 든 똬리 (오른쪽을 보게 그림 — 전투 화면에서 좌우 뒤집혀 용사 쪽을 봄)
SNAKE = """
....KKKK....
...KMMMMK...
..KMYMKYMK..
..KMMMMMMK..
...KMMMMK...
...KKKKRK...
...KMMK.RK..
...KLMK.....
..KMLMKKK...
.KMLMMMMMK..
KMMLLLLLLMK.
KMMMMMMMMMK.
.KKKKKKKKK..
"""
BUSH = """
..KKK.KKK..
.KLMMKLMMK.
KLMMMMMMMMK
KMMMMMMMMMK
.KKKKKKKKK.
"""
for i, (top, bot, mon) in enumerate(WORLDS, 1):
    pal = dict(BASE, M=mon, L=mul(mon, 0.7))
    # Removed: for nm, art in (("slime", SLIME), ("bat", BAT), ("goblin", GOBLIN), ("mush", MUSH)):
    # Removed: for nm, art in (("slime", SLIME), ("bat", BAT), ("goblin", GOBLIN), ("mush", MUSH), ("skull", SKULL)):
    for nm, art in (("slime", SLIME), ("bat", BAT), ("goblin", GOBLIN), ("mush", MUSH), ("skull", SKULL), ("snake", SNAKE)):   # Modified: 해골·뱀 추가
        sprite(art, pal, f"mon_{nm}_{i}.png")
    if i == 5:   # Added: 심해 왕국 물고기 (배경 battle_view 에서 박쥐 대신)
        sprite(FISH, pal, f"mon_fish_{i}.png")
    if i == 3:   # Added: 사막 제국 풍뎅이 (battle_view 에서 버섯 대신)
        sprite(SCARAB, pal, f"mon_scarab_{i}.png")
    if i == 10:   # Added: 마왕성 마왕군 기사 (battle_view 에서 슬라임 대신, 검은 갑옷·월드색 이음새)
        sprite(DKNIGHT, dict(pal, M=(60, 55, 75), L=mul(mon, 0.8), W=(220, 220, 235)), f"mon_dknight_{i}.png")
    if i == 6:   # Added: 화산 요새 불꽃 정령 (battle_view 에서 슬라임 대신, 고정 불꽃색)
        sprite(FLAME, dict(pal, R=(230, 70, 30), Y=(255, 190, 50), W=(255, 245, 200)), f"mon_flame_{i}.png")
    if i == 8:   # Added: 망자의 땅 도깨비불 (battle_view 에서 버섯 대신 — 불꽃 정령 그림을 푸른 보랏빛으로)
        sprite(FLAME, dict(pal, R=(110, 80, 200), Y=(120, 200, 255), W=(225, 245, 255)), f"mon_flame_{i}.png")
    if i == 8:   # Added: 망자의 땅 좀비 (battle_view 에서 고블린 대신, 회녹색 피부·월드색 누더기)
        sprite(ZOMBIE, dict(pal, M=(140, 170, 120), L=mul(mon, 0.75)), f"mon_zombie_{i}.png")
    if i == 9:   # Added: 마계 관문 임프 (battle_view 에서 버섯 대신, 붉은 몸·어두운 날개)
        sprite(IMP, dict(pal, M=(200, 50, 60), L=(90, 25, 60)), f"mon_imp_{i}.png")
    if i == 7:   # Added: 천공 도시 구름 정령 (battle_view 에서 버섯 대신, 그림자는 하늘색)
        sprite(CLOUD, dict(pal, W=(250, 250, 255), L=lighten(mon, 0.35), R=(255, 150, 170)), f"mon_cloud_{i}.png")
    if i == 6:   # Added: 화산 요새 용암 도롱뇽 (battle_view 에서 고블린 대신, 검붉은 몸·빛나는 노란 무늬·주황 배)
        sprite(SALAMANDER, dict(pal, M=(200, 65, 40), Y=(255, 220, 80), L=(255, 160, 60)), f"mon_salamander_{i}.png")   # Modified: 검붉은 땅에 묻히지 않게 밝은 주홍 몸
    if i == 3:   # Added: 모래 사막 선인장 (battle_view 에서 해골 대신, 초록 몸·흰 가시·분홍 꽃·갈색 화분)
        sprite(CACTUS_MON, dict(pal, M=(170, 225, 90), L=(105, 170, 60), W=(245, 245, 210), R=(230, 70, 90), P=(255, 150, 190), Y=(255, 220, 80), T=(170, 100, 60)), f"mon_cactus_{i}.png")   # Modified: 배경 선인장(짙은 초록)과 구분되게 밝은 연두
    if i == 9:   # Added: 마계 관문 지옥견 (battle_view 에서 뱀 대신, 붉은 갈색 몸·빛나는 노란 눈·불꽃 꼬리)
        sprite(HELLHOUND, dict(pal, M=(165, 55, 45), L=(105, 30, 35), R=(255, 230, 80), W=(250, 250, 240), Y=(255, 150, 40), H=(240, 230, 200)), f"mon_hellhound_{i}.png")   # Modified: 뿔 색 H
    if i == 10:   # Added: 마왕성 가고일 (battle_view 에서 뱀 대신, 회색 돌 몸·짙은 날개·붉은 눈)
        sprite(GARGOYLE, dict(pal, M=(160, 160, 175), L=(95, 95, 115), R=(255, 60, 60), W=(240, 240, 230)), f"mon_gargoyle_{i}.png")
    if i == 2:   # Added: 고블린 밀림 식인초 (battle_view 에서 버섯 대신, 붉은 머리·흰 점과 이빨·초록 줄기)
        sprite(MANEATER, dict(pal, R=(225, 50, 70), W=(255, 235, 240), M=(95, 175, 60), L=(55, 115, 45)), f"mon_maneater_{i}.png")
    if i == 1:   # Added: 초원 왕국 토끼 (battle_view 에서 버섯 대신, 흰 털·분홍 귀)
        sprite(RABBIT, dict(pal, W=(245, 240, 230), L=(200, 190, 175), P=(255, 170, 190), R=(230, 90, 110)), f"mon_rabbit_{i}.png")
    if i == 9:   # Added: 마계 관문 악마의 눈 (battle_view 에서 해골 대신, 흰 눈알·붉은 홍채·검붉은 날개)
        sprite(DEYE, dict(pal, W=(245, 240, 235), R=(220, 40, 50), L=(110, 40, 70)), f"mon_deye_{i}.png")
    if i == 10:   # Added: 마왕성 미믹 (battle_view 에서 해골 대신, 나무 상자·금테·붉은 입)
        sprite(MIMIC, dict(pal, T=(165, 100, 50), Y=(245, 195, 60), R=(205, 40, 50), W=(250, 245, 230)), f"mon_mimic_{i}.png")
    if i == 4:   # Added: 얼음 왕관 물범 (battle_view 에서 슬라임 대신, 푸른 회색 몸·흰 코)
        sprite(SEAL, dict(pal, M=(130, 150, 178), L=(88, 104, 135), W=(250, 250, 250), P=(205, 218, 232)), f"mon_seal_{i}.png")   # Modified: 배 P
    if i == 4:   # Added: 얼음 왕관 눈사람 (battle_view 에서 해골 대신, 그림자 L = 얼음빛, 모자 M = 짙은 남색, 팔 T = 나뭇가지)
        sprite(SNOWMAN, dict(pal, W=(245, 250, 255), L=(170, 200, 230), M=(45, 55, 90), Y=(245, 140, 40), R=(210, 50, 60), T=(110, 75, 45)), f"mon_snowman_{i}.png")
    if i == 5:   # Added: 심해 해파리 (battle_view 에서 슬라임 대신, 반투명 느낌의 분홍 갓·보라 촉수)
        # Removed: sprite(JELLY, dict(pal, M=(240, 140, 200), L=(170, 90, 200), W=(255, 235, 250)), f"mon_jelly_{i}.png")
        sprite(JELLY, dict(pal, M=(170, 230, 255), L=(100, 140, 235), W=(255, 255, 255)), f"mon_jelly_{i}.png")   # Modified: 분홍 산호와 겹쳐 안 보이던 것 — 옅게 빛나는 하늘색 갓·파란 촉수
    if i == 7:   # Added: 천공 하늘새 (battle_view 에서 고블린 대신, 몸 = 밝은 하늘색, 날개 = 흰빛, 부리·발 Y = 금색)
        sprite(SKYBIRD, dict(pal, M=(120, 180, 240), L=(235, 240, 250), W=(255, 250, 235), Y=(240, 190, 60)), f"mon_skybird_{i}.png")
    if i == 1:   # Added: 초원 꿀벌 (battle_view 에서 박쥐 대신, 날개 W 는 옅은 하늘빛)
        sprite(BEE, dict(pal, Y=(250, 205, 50), W=(215, 240, 255)), f"mon_bee_{i}.png")
    if i == 2:   # Added: 고블린 밀림 개구리 (battle_view 에서 해골 대신, 배 P = 밝은 연두)
        sprite(FROG, dict(pal, P=lighten(mon, 0.5)), f"mon_frog_{i}.png")
    if i == 4:   # Added: 얼음 왕관 펭귄 (battle_view 에서 뱀 대신, 등은 짙은 남색)
        sprite(PENGUIN, dict(pal, L=(45, 60, 95)), f"mon_penguin_{i}.png")
    # Removed: sprite(BOSS, dict(BASE, M=mul(mon, 0.85), L=lighten(mon, 0.3)), f"boss_{i}.png")
    if i == 4:   # Added: 월드 4(얼음 왕관)는 설인 (털 그림자 L = 얼음색, 얼굴 M = 짙은 푸른색)
        sprite(YETI, dict(BASE, W=(240, 245, 255), L=lighten(mul(mon, 0.8), 0.25), M=(70, 110, 170)), f"boss_{i}.png")
    elif i == 10:   # Modified: if → elif (월드 10 마왕성은 마왕) (검보라 망토, 붉은 안감)
        sprite(MAOU, dict(BASE, M=(55, 25, 70), L=(170, 30, 45), T=(90, 70, 50), S=(160, 175, 200)), f"boss_{i}.png")   # S = 창백한 푸른 얼굴
    elif i == 2:   # Modified: if → elif (월드 2 밀림은 고블린 왕) (몸은 월드 초록, 몽둥이 T = 나무색)
        sprite(GOBKING, dict(BASE, M=mul(mon, 0.85), T=(120, 80, 40)), f"boss_{i}.png")
    elif i == 8:   # Modified: if → elif (월드 8 망자는 거대 유령) (흰 몸, 그림자는 월드 보라)
        sprite(GHOST, dict(BASE, W=(235, 230, 250), L=lighten(mul(mon, 0.8), 0.35)), f"boss_{i}.png")
    elif i == 9:   # Modified: if → elif (월드 9 마계는 마족)
        sprite(DEMON, dict(BASE, M=(205, 45, 55), L=(100, 20, 45)), f"boss_{i}.png")   # 붉은 마족 — 보랏빛 마계 하늘과 구분
    elif i == 7:   # Modified: if → elif (월드 7 천공은 거대 독수리)
        sprite(EAGLE, dict(BASE, M=mul(mon, 0.75), L=mul(mon, 0.5)), f"boss_{i}.png")
    elif i == 3:   # Modified: if → elif (월드 3 사막은 거대 전갈)
        sprite(SCORPION, dict(BASE, M=mul(mon, 0.85), L=mul(mon, 0.6)), f"boss_{i}.png")
    elif i == 6:   # Added: 월드 6 화산 요새는 용암 골렘 (검은 바위 몸 M, 빛나는 용암 균열·팔다리 L, 뿔·입 W 노랑빛)
        sprite(GOLEM, dict(BASE, M=(70, 45, 45), L=(255, 130, 35), W=(255, 225, 120), Y=(255, 240, 90)), f"boss_{i}.png")
    elif i == 1:   # Added: 월드 1 초원은 왕관 슬라임 킹 (몸은 월드 몬스터색, 바닥 그림자 L 어둡게)
        sprite(SLIMEKING, dict(BASE, M=mon, L=mul(mon, 0.6)), f"boss_{i}.png")
    elif i in (5, 10):   # Modified: if → elif (월드 5·10 은 드래곤, 날개 L = 어두운 몸색)
        sprite(DRAGON, dict(BASE, M=mul(mon, 0.85), L=mul(mon, 0.55), P=lighten(mon, 0.45)), f"boss_{i}.png")   # P = 밝은 배
    else:   # Modified: 아래 줄을 else 안으로
        sprite(GOLEM if i % 2 == 0 else BOSS, dict(BASE, M=mul(mon, 0.85), L=lighten(mon, 0.3) if i % 2 else mul(mon, 0.55)), f"boss_{i}.png")   # Modified: 짝수 월드는 골렘
    # 하늘: 8단 띠 + 해/달 + 별(밤 월드)
    sky = Image.new("RGB", (64, 64))
    for y in range(64):
        t = (y // 8) / 7.0
        for x in range(64):
            sky.putpixel((x, y), tuple(int(top[k] + (bot[k] - top[k]) * t) for k in range(3)))
    for dx in range(-4, 5):
        for dy in range(-4, 5):
            if dx * dx + dy * dy <= 16:
                sky.putpixel((50 + dx, 14 + dy), (255, 250, 215))
    if i in (5, 8, 9, 10):   # Modified: (2, 7, 10) → 어두운 월드 (심해는 물방울처럼 보임)
        for sx, sy in ((6, 6), (20, 12), (34, 4), (12, 26), (40, 22), (58, 40), (28, 34)):
            sky.putpixel((sx, sy), (255, 255, 220))
    sky.save(os.path.join(OUT, f"sky_{i}.png"))
    # 먼 산·가까운 산: 가로 반복(주기 정수) 실루엣
    for nm, h, amp, shade in (("far", 36, 14, 0.55), ("near", 24, 9, 0.4)):
        im = Image.new("RGBA", (128, h), (0, 0, 0, 0))
        col = mul(bot, shade) + (255,)
        for x in range(128):
            top_y = int(h - 8 - amp * (0.6 + 0.4 * math.sin(2 * math.pi * x / 128 * 2 + i)) - amp * 0.3 * math.sin(2 * math.pi * x / 128 * 5))
            for y in range(max(top_y, 0), h):
                im.putpixel((x, y), col)
        im.save(os.path.join(OUT, f"{nm}_{i}.png"))
    gr = Image.new("RGB", (16, 16))
    g0 = mul(mon, 0.8) if i not in (3, 4, 5) else mul(bot, 0.7)   # Modified: 땅은 사막·눈·바다 밑만 하늘 아래색 (3, 5, 6 → 3, 4, 5)
    for y in range(16):
        for x in range(16):
            gr.putpixel((x, y), lighten(g0, 0.25) if y < 3 else (mul(g0, 0.7) if (x * 7 + y * 13) % 11 == 0 else mul(g0, 0.85)))
    gr.save(os.path.join(OUT, f"ground_{i}.png"))
    # Added: 배경 소품 3종 (나무·바위·덤불) — 땅 위 중간 시차 층에 배치. 색은 월드 땅·몬스터 색에서
    leaf, trunk, stone = mul(mon, 0.75), (90, 60, 40), lighten(mul(bot, 0.6), 0.1)
    # Removed: sprite(TREE, dict(BASE, M=leaf, L=lighten(leaf, 0.25), T=trunk), f"prop_tree_{i}.png")
    if i == 3:   # Modified: 사막은 선인장 (초록)
        sprite(CACTUS, dict(BASE, M=(70, 150, 70), L=(110, 190, 100)), f"prop_tree_{i}.png")
    elif i == 4:   # 얼음은 눈 덮인 침엽수
        sprite(PINE, dict(BASE, M=(40, 110, 90), T=trunk), f"prop_tree_{i}.png")
    elif i == 5:   # 심해는 산호 (분홍)
        sprite(CORAL, dict(BASE, M=(240, 110, 130), L=(255, 170, 180)), f"prop_tree_{i}.png")
    elif i == 7:   # Added: 천공 도시는 대리석 기둥
        sprite(PILLAR, dict(BASE, L=(200, 205, 220)), f"prop_tree_{i}.png")
    elif i in (6, 8, 9, 10):   # Added: 어두운·불타는 월드는 죽은 나무 (줄기색은 땅색 쪽으로 어둡게)
        sprite(DEADTREE, dict(BASE, T=mul(lighten(bot, 0.1), 0.45)), f"prop_tree_{i}.png")
    else:
        sprite(TREE, dict(BASE, M=leaf, L=lighten(leaf, 0.25), T=trunk), f"prop_tree_{i}.png")
    sprite(ROCK, dict(BASE, M=stone, L=lighten(stone, 0.3)), f"prop_rock_{i}.png")
    sprite(BUSH, dict(BASE, M=mul(leaf, 0.9), L=lighten(leaf, 0.2)), f"prop_bush_{i}.png")
# Added: 레이드 보스 그림 3종 raid_boss_0..2 — 파괴의 거인(회색 골렘) · 심연의 레비아탄(새 그림) · 마왕군 총사령관(검은·금 마족)
# Removed: sprite(GOLEM, dict(BASE, M=(120, 115, 110), L=(70, 65, 65), Y=(255, 90, 40)), "raid_boss_0.png")
sprite(TITAN, dict(BASE, M=(150, 120, 100), L=(95, 70, 60), Y=(230, 40, 40), T=(110, 75, 40), H=(70, 45, 30)), "raid_boss_0.png")   # Modified: 월드 6 용암 골렘과 겹치지 않게 외눈 거인 (붉은 눈동자·나무 몽둥이)
sprite(LEVIATHAN, dict(BASE, M=(40, 110, 160), L=(25, 70, 110), P=(150, 220, 230)), "raid_boss_1.png")
# Removed: sprite(DEMON, dict(BASE, M=(45, 40, 55), L=(150, 110, 30), Y=(255, 60, 60)), "raid_boss_2.png")
sprite(GENERAL, dict(BASE, M=(55, 50, 70), L=(150, 25, 40), Y=(225, 180, 60), R=(255, 60, 60), W=(210, 215, 230)), "raid_boss_2.png")   # Modified: 월드 9 마족과 겹치지 않게 갑옷 사령관 (검은 갑옷·붉은 망토·금 장식)
# Added: 상점 외형 스프라이트 (코스튬 왕관·날개·탈것 늑대) — 전투 화면 용사에 겹쳐 그림
CROWN = """
.Y..Y..Y.
.YY.Y.YY.
KYYYYYYYK
KYRYYYBYK
KKKKKKKKK
"""
WINGS = """
..........KK
........KKWK
......KKWWWK
....KKWWWWK.
..KKWWWWWWK.
.KWWWWWWWK..
KWWWWWWKK...
KWWWWKK.....
.KWWK.......
..KK........
"""
WOLF = """
...................KK.K.
..................KHHKHK
.................KHHHHHK
..KK.............KHKHHHHK
.KHHKKKKKKKKKKKKKHHHHHKKK
KHHHHHHHHHHHHHHHHHHHHK..
.KHHHHHHHHHHHHHHHHHHHK..
..KHHHHHWWWWWWWHHHHHK...
..KHHHKKKKKKKKKKHHHHK...
..KHHK.KHK...KHK.KHHK...
..KHK..KHK...KHK..KHK...
..KKK..KKK...KKK..KKK...
"""
# Added: 보스 처치 보물상자 (닫힘·열림)
CHEST = """
............
..KKKKKKKK..
.KHHHHHHHHK.
KHHHYYYYHHHK
KKKKKYYKKKKK
KHHHHYYHHHHK
KHHHHKKHHHHK
KHHHHHHHHHHK
KYHHHHHHHHYK
KKKKKKKKKKKK
"""
CHEST_OPEN = """
.KKKKKKKKKK.
KHHHHHHHHHHK
KKKKKKKKKKKK
KWYWYWYWYWYK
KYYWYYWYYWYK
KHHHHYYHHHHK
KHHHHKKHHHHK
KHHHHHHHHHHK
KYHHHHHHHHYK
KKKKKKKKKKKK
"""
sprite(CHEST, BASE, "chest.png")
sprite(CHEST_OPEN, BASE, "chest_open.png")
# Added: 함께 싸우는 동료(마법사)·펫(여우) — 전투 화면에 가장 높은 등급 것을 그림
COMP = """
.....KK.....
....KPPK....
...KPPPPK...
..KPPYPPPK..
.KKKKKKKKKK.
...KSSSSK...
...KSKSKK...
...KSSSSK..Y
..KPPPPPPK.T
.KPPPPPPPPKT
.KPPYPPPPPKT
..KPPPPPPK.T
..KDDKKDDK.T
..KKK..KKK..
"""
PET = """
K.....K.....
KOK..KOK....
KOOKKOOK....
KOOOOOOK....
KOKOOKOK..KK
KOOOOOOK.KOK
.KWWOOOKKOOK
..KOOOOOOOK.
..KOOOOOOK..
..KOK..KOK..
..KK...KK...
"""
sprite(COMP, dict(BASE, P=(120, 80, 200), T=(140, 100, 60)), "ally_comp.png")
sprite(PET, dict(BASE, O=(240, 140, 50)), "ally_pet.png")
sprite(CROWN, BASE, "cos_crown.png")
sprite(WINGS, dict(BASE, W=(225, 235, 255)), "cos_wings.png")
sprite(WOLF, dict(BASE, H=(120, 85, 55), W=(200, 180, 150)), "cos_mount.png")
print("ok", len(os.listdir(OUT)), "files")
