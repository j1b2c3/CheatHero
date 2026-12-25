# Removed: P-26 — 게임에서 뺌. 아무 데서도 쓰지 않음 (옛 저장의 league_* 값만 그대로 둠)
# Added: 리그 (22 문서 3.3). 봇 99명과 순위 경쟁, 주간 정산(승급·강등·보상). data/league_curves.csv 는 체급별 기준 스테이지 곡선.
# 한계(차기): 치트 5인방 고정 라이벌, 추월·승급 패키지, 정산 카운트다운, 전체 공지 연동, 리그 스킨·테두리는 없음.
class_name League
extends RefCounted

const NAMES := ["브론즈", "실버", "골드", "플래티넘", "다이아", "마스터", "챌린저", "전설 리그"]   # Modified: 치트 리그 → 전설 리그
const UNLOCK_STAGE := 300
const BOTS := 99
const REWARDS := [[1, 60.0, 3000.0], [10, 40.0, 2000.0], [30, 30.0, 1000.0], [70, 20.0, 500.0], [100, 10.0, 0.0]]   # [순위 상한, 소환권, 다이아]
static var _curve := []   # [day, 브론즈..챌린저]


# Added: 치트 5인방 (22 문서 3.3.2.1). 정해진 월드 진입 때 영구 격파되는 고정 라이벌. 한계(차기): 순위표 안의 고정 봇·승급 동행은 없고, 상태 표시(대사·격파 장면)만 함
const RIVALS := [
	# Removed: ["별빛검사", 4, "무과금이라고 주장하던 그가 고백했다: \"사실 월정액은 했습니다.\""],
	["별빛검사", 4, "사실 월정액은 했다고 고백했다."],   # Modified: C-24 — 글 줄임
	["황금고래", 5, "결제 기록 대결, 단위에서 졌다."],
	["새벽출석러", 6, "출석 일수 대결 끝에 무릎을 꿇었다."],   # Modified: 하루 종료(치트) 언급 삭제
	# Removed: ["자동사냥봇3", 8, "설정 > 정보를 열어 보고 자기가 봇임을 알고 충격에 빠졌다."],
	["자동사냥봇3", 8, "자기가 봇이라는 걸 알아 버렸다."],   # Modified: C-24 — 글 줄임
	["마왕군 총사령관", 9, "10월드 마왕전을 예고하고 물러났다."],
]


static func rival_defeated(p, i: int) -> bool:
	return p.pool_world() >= RIVALS[i][1]


static func rival_lines(p) -> Array:
	var out: Array = []
	for i in range(RIVALS.size()):
		var r: Array = RIVALS[i]
		# Removed: out.append("%s [봇] — %s" % [r[0], "영구 격파: " + r[2] if rival_defeated(p, i) else "%d월드에서 격파 예정 (도발 중)" % r[1]])
		out.append("%s [봇]  %s" % [r[0], "영구 격파: " + r[2] if rival_defeated(p, i) else "%d월드에서 격파 예정 (도발 중)" % r[1]])   # Modified: C-24 — 글 줄임
	return out


static func _ensure() -> void:
	if not _curve.is_empty():
		return
	var f := FileAccess.open("res://data/league_curves.csv", FileAccess.READ)
	if f == null:
		return
	f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 8 and r[0] != "":
			_curve.append([int(r[0]), int(r[1]), int(r[2]), int(r[3]), int(r[4]), int(r[5]), int(r[6]), int(r[7])])


static func base_stage(day: int, tier: int) -> float:
	_ensure()
	if _curve.is_empty():
		return 1.0
	var row: Array = _curve[0]
	for r in _curve:
		if r[0] <= day:
			row = r
		else:
			break
	return float(row[1 + mini(tier, 6)])


static func unlocked(p) -> bool:
	return p.best >= UNLOCK_STAGE


static func power(p) -> float:
	# Removed: return p.cp() * p.ad_buff()
	return my_cp(p) * p.ad_buff()   # Modified: C-382


static func my_cp(p) -> float:   # Added: C-382 — 환생하면 전투력이 떨어져 순위도 떨어지고 정산 때 승급을 놓치던 것 → 역대 최고 전투력으로 겨룸
	return maxf(p.cp_best, p.cp())


# 한 주의 봇 99명의 전투력을 새로 만든다 (내림차순)
static func make_bots(p) -> Array:
	var rng: RandomNumberGenerator = p._rng
	var out: Array = []
	for _i in range(BOTS):
		# Removed: if p.league_tier >= 7:   # 치트 리그: 플레이어 역대 최고 전투력 x 0.5~1.2
		# Removed: 	out.append(p.cp_best * rng.randf_range(0.5, 1.2))
		# Removed: else:
			# Removed: var st := clampf(base_stage(p.day, p.league_tier) * rng.randf_range(0.8, 1.2), 1.0, 50000.0)
		# Removed: 	var bs := base_stage(p.day, p.league_tier)
		# Removed: 	if p.league_tier == 0:   # Added: C-163 — 1-300 에 막 참가하면 가장 약한 상대도 못 이기던 것
		# Removed: 		bs = minf(bs, p.best)
		# Removed: 	var st := clampf(bs * rng.randf_range(0.8, 1.2), 1.0, 50000.0)   # Modified: C-163
			# Removed: out.append(Formulas.req_cp(int(st)) * rng.randf_range(1.0, 4.0))
		# Removed: 	# Modified: C-62 — 옛 곡선만 쓰면 후반에 늘 1위(2위와 수천 배 차이) → 한 주를 시작할 때의 내 전투력 근처에도 상대를 둠
		# Removed: 	out.append(maxf(Formulas.req_cp(int(st)) * rng.randf_range(1.0, 4.0), maxf(p.cp_best, p.cp()) * pow(10.0, rng.randf_range(-2.0, 0.4))))
		# Modified: C-382 — 사나흘이면 1위가 되어 4주 내내 1위, 5주째부터는 옛 표 때문에 수천 배 센 상대에 막혀 순위가 멈추던 것 → 늘 내 전투력 둘레에, 리그가 오를수록 센 상대를 섞음
		out.append(my_cp(p) * pow(10.0, rng.randf_range(-2.0, 0.6 + 0.08 * p.league_tier)))
	out.sort()
	out.reverse()
	# Removed: p.league_cp0 = p.cp()   # Added: C-79
	p.league_cp0 = my_cp(p)   # Modified: C-382
	return out


static func start(p) -> void:
	if p.league_tier < 0 and unlocked(p):
		p.league_tier = 0
		p.league_bots = make_bots(p)
		p.say("league_1", true)


# Added: C-79 — 상대도 한 주 동안 함께 강해짐 (내 성장의 90%). 봇이 멈춰 있어 며칠 뒤면 2위와 10^18 배 벌어지던 것
static func pace(p) -> float:
	# Removed: return pow(maxf(1.0, p.cp() / p.league_cp0), 0.9) if p.league_cp0 > 0.0 else 1.0
	return pow(maxf(1.0, my_cp(p) / p.league_cp0), 0.9) if p.league_cp0 > 0.0 else 1.0


static func rank(p) -> int:
	var mine := power(p)
	var r := 1
	var pc := pace(p)   # Added: C-79
	for b in p.league_bots:
		if b * pc > mine:   # Modified: C-79
			r += 1
	return r


# Added: 루프 70회차 — 순위표 (장르 공통): 1~3위 + 내 앞뒤 1명. [순위, 이름, 전투력, 나인지]
# Removed: const BOARD_NAMES := ["검은늑대", "달빛기사", "푸른용", "강철주먹", "별헤는밤", "붉은여우", "은빛날개", "폭풍검", "새벽별", "고요한숲"]
# Removed: const BOARD_NAMES := ["검은늑대", "달빛기사", "푸른용", "강철주먹", "별헤는밤", "붉은여우", "은빛날개", "폭풍검", "새벽별", "고요한숲",
const BOARD_NAMES := ["검은늑대", "서버일짱", "무과금맞음", "옆집아저씨", "별헤는밤", "칼퇴요정", "접속만함", "오늘은쉴래", "별똥별", "고요한숲",   # Modified: C-360 — 그림과 안 맞던 직업·꾸밈말 이름 → 별명
	# Modified: C-325 — 열 개를 돌려 써 "붉은여우86"처럼 번호가 붙던 것 → 99명 모두 다른 이름
	"감자튀김", "새벽두시", "치즈냥이", "월요병환자", "국밥한그릇", "졸린곰", "라면물조절", "딸기우유", "퇴근하자", "집에갈래", "뚱냥이", "콩나물",
	"두부한모", "바다거북", "솜사탕", "구름모자", "민트사탕", "매운만두", "아침노을", "밤도깨비", "잠꾸러기", "느린거북", "찹쌀떡", "호두과자",
	"번개발", "돌주먹", "바람개비", "종이비행기", "작은고래", "하얀여우", "노을빛", "겨울비", "소나기", "무지개떡", "보리차", "단팥빵",
	"군고구마", "눈사람", "왕만두", "도토리묵", "초코범벅", "김치볶음밥", "계란말이", "무명검객", "무쇠팔", "천둥소리", "바위산", "은하수",
	"유성우", "달토끼", "별사탕", "참새떼", "부엉이", "고등어", "문어발", "꽃게탕", "해바라기", "민들레", "선인장", "나무늘보",
	"오소리", "너구리굴", "다람쥐", "코알라", "하마입", "물수제비", "모래성", "등대지기", "뱃사공", "방랑자", "떠돌이검사", "마지막화살",
	"늦잠대장", "야식금지", "내일부터", "한판만더", "지각대장", "용돈부족", "통장텅텅", "과자도둑", "양말한짝", "이불속", "베개싸움", "알람다섯개",
	"커피두잔", "불멍중", "장작패기", "낚시꾼", "텃밭지기"]


static func bot_name(i: int) -> String:   # Added: C-325 — 순위표와 대전 칸이 같은 이름을 씀
	return BOARD_NAMES[i % BOARD_NAMES.size()]


static func board(p) -> Array:
	var rows: Array = []
	var mine := power(p)
	var all: Array = []
	var pc := pace(p)   # Added: C-79
	for i in range(p.league_bots.size()):
		# Removed: all.append([float(p.league_bots[i]), BOARD_NAMES[i % BOARD_NAMES.size()] + str(i % 97 + 1), false])
		# Removed: all.append([float(p.league_bots[i]) * pc, BOARD_NAMES[i % BOARD_NAMES.size()] + (str(i + 1) if i >= BOARD_NAMES.size() else ""), false])   # Modified: C-47 — 이름마다 붙던 번호는 겹칠 때만
		all.append([float(p.league_bots[i]) * pc, bot_name(i), false])   # Modified: C-325
	# Removed: all.append([mine, "나 (용사)", true])
	all.append([mine, p.nick, true])   # Modified: C-155 — 정한 이름으로
	all.sort_custom(func(a, b): return a[0] > b[0])
	var me := 0
	for i in range(all.size()):
		if all[i][2]:
			me = i
	for i in range(all.size()):
		# Removed: if i < 3 or absi(i - me) <= 1:
		# Removed: if i < 3 or absi(i - me) <= 2 or (me < 8 and i < 8):   # Modified: C-33 — 1위면 세 줄뿐이라 화면이 비던 것
		if i < 3 or absi(i - mini(me, all.size() - 3)) <= 2 or (me < 8 and i < 8):   # Modified: C-336 — 꼴찌 근처면 세 줄뿐이라 화면이 비던 것
			rows.append([i + 1, all[i][1], all[i][0], all[i][2]])
	return rows


# 바로 위 순위 봇의 전투력 (1위면 0)
static func rival_power(p) -> float:
	var mine := power(p)
	var lowest_above := INF
	var pc := pace(p)   # Added: C-79
	for b0 in p.league_bots:   # Modified: C-79
		var b: float = b0 * pc
		if b > mine and b < lowest_above:
			lowest_above = b
	return 0.0 if lowest_above == INF else lowest_above


# Added: C-110 — 대전. 순위가 비슷한 상대와 하루 DUEL_N 번 겨룸. 반환 {bot 상대 번호, name, win} (못 하면 빈 것)
const DUEL_N := 3
const DUEL_GEMS := [10.0, 30.0]   # [짐, 이김]


static func duel_left(p) -> int:
	return 0 if p.league_tier < 0 or p.league_bots.is_empty() else maxi(0, DUEL_N - int(p.daily.get("duel", 0)))


# Added: C-155 — 대전 상대 셋: 위쪽·비슷한·아래쪽 순위에서 하나씩, 한 번 겨룰 때마다 다음 사람 [상대 번호, 이름, 전투력, 이기면 받는 다이아]
const FOE_GEMS := [50.0, 30.0, 20.0]


static func foes(p) -> Array:
	var n: int = p.league_bots.size()
	if p.league_tier < 0 or n < 9:
		return []
	var from := clampi(rank(p) - 5, 0, n - 9)
	var d := mini(int(p.daily.get("duel", 0)), 2)
	return range(3).map(func(k):
		var i: int = from + k * 3 + d
		# Removed: return [i, BOARD_NAMES[i % BOARD_NAMES.size()] + (str(i + 1) if i >= BOARD_NAMES.size() else ""), float(p.league_bots[i]) * pace(p), FOE_GEMS[k]])
		return [i, bot_name(i), float(p.league_bots[i]) * pace(p), FOE_GEMS[k]])   # Modified: C-325


static func best_foe(p) -> int:   # Added: C-235 — 권할 상대: 나보다 세지 않은 상대 중 보상이 가장 큰 쪽 (foes 는 보상이 큰 순서, 없으면 -1)
	var fs := foes(p)
	for k in range(fs.size()):
		if fs[k][2] <= power(p):
			return k
	return -1


static func duel(p, pick := -1) -> Dictionary:   # Modified: C-155 — pick: foes 가운데 고른 상대 (-1 은 예전처럼 아무나)
	if duel_left(p) <= 0:
		return {}
	var foe: Array = foes(p)[pick] if pick >= 0 else []   # Added: C-155 — 횟수를 세기 전에 골라야 화면에 보인 상대와 같음
	p.daily["duel"] = int(p.daily.get("duel", 0)) + 1
	var n: int = p.league_bots.size()
	var i := clampi(rank(p) - 1 + p._rng.randi_range(-3, 2), 0, n - 1)
	if not foe.is_empty():
		i = foe[0]
	var win: bool = power(p) * p._rng.randf_range(0.7, 1.6) >= float(p.league_bots[i]) * pace(p)
	# Removed: p.gems += DUEL_GEMS[int(win)]
	p.gems += foe[3] if win and not foe.is_empty() else DUEL_GEMS[int(win)]   # Modified: C-155
	return {"bot": i % BOARD_NAMES.size(), "name": BOARD_NAMES[i % BOARD_NAMES.size()], "win": win}


static func reward_for(rank_: int, tier: int) -> Array:
	var mult := pow(1.25, mini(tier, 6))
	for r in REWARDS:
		if rank_ <= r[0]:
			return [r[1] * mult, (r[2] * mult) if tier < 7 else 0.0]
	return [0.0, 0.0]


# 주간 정산: 보상 지급 → 승급(1~10위)/강등(91~100위) → 새 리그 봇 배정. 반환은 결과 글
static func settle(p) -> String:
	if p.league_tier < 0:
		return ""
	var rk := rank(p)
	var rw := reward_for(rk, p.league_tier)
	p.gems += rw[0] * Unlocks.TICKET_GEMS + rw[1]
	var old: int = p.league_tier
	if rk <= 10 and p.league_tier < 7:
		p.league_tier += 1
		p.league_up += 1
	elif rk >= 91 and p.league_tier > 0 and p.league_tier < 7:
		p.league_tier -= 1
	if rk == 1:
		p.league_firsts += 1
	p.league_best_tier = maxi(p.league_best_tier, p.league_tier)
	p.league_settles += 1
	p.cp_best = maxf(p.cp_best, p.cp())
	p.league_bots = make_bots(p)
	p.league_result = [old, rk, p.league_tier, rw[0] * Unlocks.TICKET_GEMS + rw[1] + (float(p.league_result[3]) if p.league_result.size() == 4 else 0.0)]   # Added: C-213 — 안 본 정산이 있으면 다이아는 합침
	if p.league_tier > old:
		p.say("league_up")
	return "%s %d위 → %s" % [NAMES[old], rk, NAMES[p.league_tier]]
