# Added: 해금 콘텐츠 (26 문서): 레이드 3단계, 무한의 탑 3구간, 원정대 팀/채굴. 상태는 PlayerGame 변수, 규칙은 여기.
# 한계(차기): 콘텐츠 코인·전용 상점, 광고 추가 입장, 입장권·즉시 완료권 상품, 월드 오픈 이벤트, 순위표는 없음.
class_name Unlocks
extends RefCounted

const TICKET_GEMS := 100.0        # 소환권 1장 = 소환 1회 = 다이아 100
const RAID_FREE := 2
const RAID_PAID := 2
const RAID_PAID_GEMS := 500.0
const TOWER_RUNS := 5
# Modified: P-20 — 200층에서 7-1까지 멈추던 세 구간 → 1-3000부터 끝까지 한 구간. 한 층이 50스테이지(보스 하나)만큼 어려워짐
const TOWER_UNLOCK := [3000]
const TOWER_CAP := [100000]
const TOWER_STEP := 50
const RAID_NAMES := ["파괴의 거인", "심연의 레비아탄", "마왕군 총사령관"]
# Removed: const RAID_UNLOCK := [1000, 20001, 45001]          # 1-1000, 5-1, 10-1 (전역 스테이지)
const RAID_UNLOCK := [1000, 20001, 37501]          # 1-1000, 5-1, 8-2501 (전역 스테이지) / Modified: 평가 점검 — 무과금이 366일 뒤 새 해금 0개라 레이드 3을 월드 8 중반으로
# Removed: const TOWER_G0 := [3000, 7500, 30001]               # 1-3000, 2-2500, 7-1
# Removed: const TOWER_UNLOCK := [3000, 7500, 30001]
# Removed: const TOWER_CAP := [100, 100, 100000]               # 구간별 층 수 (3구간은 사실상 무제한)
const TEAMS := {   # id → [이름, 해금 스테이지, 인원, 시스템(2 동료, 3 펫)]
	"t1": ["원정대 1팀", 2000, 3, 2],
	"t2": ["원정대 2팀", 5001, 3, 2],   # Modified: C-442 — 2일차부터 18일차까지 새로 열리는 것이 없어서 앞당김 (10001)
	"pet": ["원정대 펫 팀", 25001, 2, 3],
	"t3": ["원정대 3팀", 35001, 3, 2],
}
const MINE_UNLOCK := 5001                            # 2-1 채굴 지역
const HOUR_OPTIONS := [4, 8, 12]
const HOUR_MULT := {4: 0.55, 8: 1.0, 12: 1.4}


static func raid_unlocked(p) -> Array:
	var out: Array = []
	for i in range(3):
		if p.best >= RAID_UNLOCK[i] or (i > 0 and p.max_g >= RAID_UNLOCK[i]):
			out.append(i)
	return out


const RAID_STEP := 4.5   # Added: C-429 — 피해가 4.5배 늘 때마다 1단계
# 피해 배수 → 단계 (0.1배 = 1단계, 1배 = 6단계). 0.1배 미만은 0
static func raid_level(mult: float) -> int:
	if mult < 0.1:
		return 0
	# Removed: return int(floor(log(mult * 10.0) / log(10.0) * 5.0 + 1e-9)) + 1
	return int(floor(log(mult * 10.0) / log(RAID_STEP) + 1e-9)) + 1   # Modified: C-429


# 1단계 보스 기준 보상표(소환권). 뒤 단계는 x1.5
static func raid_tickets(level: int) -> float:
	if level <= 5:
		return level * 1.0
	if level <= 10:
		return 5.0 + (level - 5) * 0.6
	if level <= 15:
		return 8.0 + (level - 10) * 0.8
	if level <= 20:
		return 12.0 + (level - 15) * 0.6
	return 15.0 + (level - 20) * 0.1   # Modified: C-429 — 20단계 뒤에도 조금씩 늘어남


# Added: C-429 — 보스 체력을 그 보스가 열린 스테이지로 고정. 전에는 최고 기록의 보스 체력이라 강해져도 25일 내내 5단계였음
static func raid_hp(p) -> float:
	var open := raid_unlocked(p)
	return Formulas.boss_hp(RAID_UNLOCK[0 if open.is_empty() else open[-1]])


static func raid_damage_mult(p) -> float:
	var dmg: float = p.cp() * p.ad_buff() * p.event_cp_mult() * Formulas.T_BOSS
	return dmg / raid_hp(p) * Codex.eff(p, 12)   # Modified: C-429


static func raid_lv(p) -> int:   # Added: C-74 — 지금 받을 단계. 스테이지를 깰수록 단계가 떨어지던 것 → 한 번 깬 단계는 유지
	var open := raid_unlocked(p)
	# Removed: return maxi(raid_level(raid_damage_mult(p)), 0 if open.is_empty() else int(p.raid_best[open[-1]]))
	# Modified: C-93 — 깨기 전에도 한 번 도달한 단계는 유지 (스테이지가 오르는 동안 25 → 24단계로 내려가던 것)
	var lv := maxi(raid_level(raid_damage_mult(p)), 0 if open.is_empty() else int(p.raid_best[open[-1]]))
	if open.is_empty():
		return lv
	if int(p.raid_peak[0]) != open[-1]:   # 새 보스는 처음부터
		p.raid_peak = [open[-1], 0]
	p.raid_peak[1] = maxi(int(p.raid_peak[1]), lv)
	return p.raid_peak[1]


static func raid_runes(level: int) -> float:   # Added: C-573 — 단계와 상관없이 늘 1개라 후반에는 던전 하루치의 0.3% 뿐이던 것 → 다섯 단계마다 1개씩
	return maxf(1.0, ceilf(level * 0.2))


static func raid_cost(p) -> float:
	if p.raid_runs < RAID_FREE:
		return 0.0
	return RAID_PAID_GEMS if p.raid_runs < RAID_FREE + RAID_PAID else -1.0


# 레이드 1회: 가장 높은 열린 보스, 단계에 따른 소환권, 새 단계마다 첫 돌파 다이아 100
static func run_raid(p) -> Dictionary:
	var open := raid_unlocked(p)
	var cost := raid_cost(p)
	if open.is_empty() or cost < 0.0 or p.gems < cost:
		return {}
	p.gems -= cost
	p.raid_runs += 1
	var boss: int = open[open.size() - 1]
	# Removed: var level := raid_level(raid_damage_mult(p))
	var level := raid_lv(p)   # Modified: C-74
	var tickets := raid_tickets(level) * pow(1.5, boss)
	var first := 0
	while p.raid_best[boss] < level:
		p.raid_best[boss] += 1
		first += 1
	p.gems += tickets * TICKET_GEMS + first * 100.0
	p.raid_total += 1
	Daily.add(p, "raid")
	p.say("raid")
	# Removed: p.raid_coins += Exchange.raid_coins(level, boss)   # P-27 — 코인 없앰
	# Removed: p.runes += 1.0   # Added: 룬
	p.runes += raid_runes(level)   # Modified: C-573
	Options.add_mat(p, 0, level + 1)   # Added: 단조석 (장비 초월)
	return {"boss": boss, "level": level, "tickets": tickets, "first": first}


static func tower_sections(p) -> int:
	var n := 0
	for i in range(TOWER_UNLOCK.size()):   # Modified: P-20
		if p.best >= TOWER_UNLOCK[i]:
			n += 1
	return n


static func tower_max_floor(p) -> int:
	var sec := tower_sections(p)
	var cap := 0
	for i in range(sec):
		cap += TOWER_CAP[i]
	return cap


# Removed: # 층 f(1부터)가 속한 구간과 구간 안 층 번호
# Removed: static func tower_floor_info(f: int) -> Vector2i:
# Removed: 	var rest := f - 1
# Removed: 	for i in range(3):
# Removed: 		if rest < TOWER_CAP[i] or i == 2:
# Removed: 			return Vector2i(i, rest + 1)
# Removed: 		rest -= TOWER_CAP[i]
# Removed: 	return Vector2i(2, rest + 1)


static func tower_floor_req(f: int) -> float:
	# Removed: var info := tower_floor_info(f)
	# Removed: return Formulas.boss_hp(TOWER_G0[info.x]) * pow(1.05, info.y) / Formulas.T_BOSS
	return Formulas.boss_hp(TOWER_UNLOCK[0] + TOWER_STEP * (f - 1)) / Formulas.T_BOSS   # Modified: P-20


# 탑 도전 1회: 이긴 층까지 한 번에 올라감 (지고 나면 끝), 새 층마다 다이아 30, 10층마다 소환권 10
static func run_tower(p) -> Dictionary:
	if tower_sections(p) == 0 or p.tower_runs >= TOWER_RUNS:
		return {}
	p.tower_runs += 1
	var power: float = p.cp() * p.ad_buff() * p.event_cp_mult()
	power *= Codex.eff(p, 13)   # Added: C-455
	var cap := tower_max_floor(p)
	var f: int = p.tower_floor
	var gained := 0
	while f < cap and power >= tower_floor_req(f + 1):
		f += 1
		gained += 1
		p.gems += 30.0
		if f % 10 == 0:
			p.gems += 10.0 * TICKET_GEMS
	p.tower_floor = f
	Options.add_mat(p, 1, gained * 1.5)   # Added: 비전서 (스킬 초월)
	p.tower_total += gained
	Daily.add(p, "tower", gained)
	p.say("tower")
	return {"floors": gained, "floor": f}


# Added: C-27 — 다음 층을 이길 수 있을 때만 도전 (못 이길 도전으로 횟수만 쓰지 않게)
static func tower_can(p) -> bool:
	return tower_sections(p) > 0 and p.tower_floor < tower_max_floor(p) and p.cp() * p.ad_buff() * p.event_cp_mult() * Codex.eff(p, 13) >= tower_floor_req(p.tower_floor + 1)   # Modified: C-455


static func tower_reach(p) -> int:   # Added: C-231 — 지금 도전하면 닿는 층
	var power: float = p.cp() * p.ad_buff() * p.event_cp_mult() * Codex.eff(p, 13)   # Modified: C-455
	var f: int = p.tower_floor
	while f < tower_max_floor(p) and power >= tower_floor_req(f + 1):
		f += 1
	return f


static func raid_req(p) -> float:   # 1단계(보스 체력의 0.1배)에 필요한 전투력
	return 0.1 * raid_hp(p) / Formulas.T_BOSS / Codex.eff(p, 12)   # Modified: C-429


static func raid_ready(p) -> bool:   # Added: C-27 — 무료 입장이 남았고 1단계라도 받을 수 있음 (환생 직후 0단계로 횟수만 쓰지 않게 권하지 않음)
	# Removed: return raid_cost(p) == 0.0 and not raid_unlocked(p).is_empty() and raid_level(raid_damage_mult(p)) > 0
	# Removed: return raid_cost(p) == 0.0 and not raid_unlocked(p).is_empty() and raid_lv(p) > 0   # Modified: C-74
	var cost := raid_cost(p)   # Modified: C-353 — 다이아 500 을 내도 그보다 많이 받는 입장은 권함 (파란 단추라 손해처럼 보이던 것)
	if cost < 0.0 or p.gems < cost or raid_unlocked(p).is_empty() or raid_lv(p) <= 0:
		return false
	return cost == 0.0 or rewards(p, "raid")[0][1] > cost


static func raid_batch(p) -> int:   # Added: C-386 — 한 번 눌러 이어서 들어갈 횟수: 무료끼리, 유료끼리 (유료는 낸 것보다 많이 받을 때만 묶음)
	var cost := raid_cost(p)
	if cost < 0.0 or raid_unlocked(p).is_empty():
		return 1
	if cost == 0.0:
		return RAID_FREE - p.raid_runs
	var base := raid_tickets(raid_lv(p)) * pow(1.5, raid_unlocked(p)[-1]) * TICKET_GEMS
	return clampi(int(p.gems / cost), 1, RAID_FREE + RAID_PAID - p.raid_runs) if base > cost else 1


static func idle_teams(p) -> Array:   # Added: C-27 — 지금 보낼 수 있는 원정 팀
	return TEAMS.keys().filter(func(id): return team_open(p, id) and not p.exp_teams.has(id))


# Removed: static func rewards(p, kind: String) -> Array:
static func rewards(p, kind: String, n := 1) -> Array:   # Modified: C-386 — n: 레이드를 이어서 들어가는 횟수
# Added: C-27 — 카드에 그림으로 보여 줄 1회 보상 (탑은 한 층, 원정은 쉬는 팀 모두 8시간)
	var mg := Options.mat_gain(p)
	match kind:
		"raid":
			var open := raid_unlocked(p)
			var boss: int = open[-1] if not open.is_empty() else 0
			# Removed: var lv := maxi(raid_level(raid_damage_mult(p)), 1)   # 아직 못 이기면 1단계 보상을 보여 줌
			var lv := maxi(raid_lv(p), 1)   # Modified: C-74   # 아직 못 이기면 1단계 보상을 보여 줌
			# Removed: return [[["cur_gem"], raid_tickets(lv) * pow(1.5, boss) * TICKET_GEMS], [["mat_0"], (lv + 1) * mg], [["coin_raid"], Exchange.raid_coins(lv, boss)], [["rune"], 1.0]]
			var fresh := maxi(lv - int(p.raid_best[boss]), 0) * 100.0   # Modified: C-231 — 새 단계 첫 돌파 다이아가 카드에 빠져 있던 것 (2250 → 실제 2450)
			# Removed: return [[["cur_gem"], raid_tickets(lv) * pow(1.5, boss) * TICKET_GEMS + fresh], [["mat_0"], (lv + 1) * mg], [["coin_raid"], Exchange.raid_coins(lv, boss)], [["rune"], 1.0]]
			return [[["cur_gem"], raid_tickets(lv) * pow(1.5, boss) * TICKET_GEMS * n + fresh], [["mat_0"], (lv + 1) * mg * n], [["rune"], raid_runes(lv) * n]]   # Modified: C-386
		"tower":
			# Removed: return [[["cur_gem"], 30.0], [["mat_1"], 1.5 * mg]]
			var top := maxi(tower_reach(p), int(p.tower_floor) + 1)   # Modified: C-231 — 한 층 몫만 보이던 것 → 이번 도전에서 받을 만큼 (못 오르면 다음 한 층)
			var tens: int = top / 10 - int(p.tower_floor) / 10
			var ups: int = top - int(p.tower_floor)
			return [[["cur_gem"], ups * 30.0 + tens * 10.0 * TICKET_GEMS], [["mat_1"], ups * 1.5 * mg]]
		# Removed: "mine":   # P-26
			# return [[["cur_gem"], 100.0], [["mat_4"], 10.0 * mg]]
	var ids: Array = TEAMS.keys().filter(func(id): return team_open(p, id))
	var gem := 0.0
	var mul := 0.0   # Added: C-397
	for id in ids:
		# Removed: gem += exp_reward(p, id, 8) * TICKET_GEMS
		var hrs: int = p.exp_teams[id]["hours"] if p.exp_teams.has(id) else 8   # Modified: C-397 — 12분을 보내도 8분 몫이 보이던 것
		gem += exp_reward(p, id, hrs) * TICKET_GEMS
		mul += HOUR_MULT[hrs]
	# Removed: return [[["cur_gem"], gem], [["mat_2"], 3.0 * ids.size() * mg], [["coin_exp"], Exchange.EXP_COIN * ids.size()]]
	return [[["cur_gem"], gem], [["mat_2"], 3.0 * mul * mg]]   # Modified: P-27


static func team_open(p, id: String) -> bool:
	return p.best >= TEAMS[id][1]


# 팀 평균 등급 (해당 시스템에서 가장 높은 등급 순으로 인원수만큼)
static func team_grade(p, id: String) -> float:
	var sys: int = TEAMS[id][3]
	var need: int = TEAMS[id][2]
	var sum := 0.0
	var left := need
	for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
		var have := mini(left, p.holdings[sys][k])
		sum += have * (k + 1)
		left -= have
		if left == 0:
			break
	return sum / need


static func exp_reward(p, id: String, hours: int) -> float:
	return (3.0 + team_grade(p, id) * 0.3) * HOUR_MULT[hours] * Codex.eff(p, 27)   # Modified: C-455


static func dispatch(p, id: String, hours: int) -> bool:
	if not team_open(p, id) or not HOUR_MULT.has(hours) or p.exp_teams.has(id):
		return false
	p.exp_teams[id] = {"hours": hours, "left": float(hours)}
	return true


# Added: 광고 즉시 완료 대상 — TEAMS 의 s번째 팀이 파견 중이면 그 팀, 아니면 파견 중인 첫 팀. 없으면 ""
static func ad_finish_target(p, s: int) -> String:
	var ids: Array = TEAMS.keys()
	if s >= 0 and s < ids.size() and p.exp_teams.has(ids[s]):
		return ids[s]
	return p.exp_teams.keys()[0] if p.exp_teams.size() > 0 else ""


static func _collect(p, id: String) -> float:
	# Removed: var tk := exp_reward(p, id, p.exp_teams[id]["hours"])
	var hrs := int(p.exp_teams[id]["hours"])   # Modified: C-397 — 저장을 불러오면 12.0 이 되어 HOUR_MULT 에서 못 찾음 → 다이아만 주고 팀이 안 돌아와 끝없이 받던 것
	var tk := exp_reward(p, id, hrs)
	p.gems += tk * TICKET_GEMS
	p.exp_news += tk * TICKET_GEMS   # Added: C-182
	p.exp_total += 1
	# Removed: p.exp_coins += Exchange.EXP_COIN * HOUR_MULT[p.exp_teams[id]["hours"]]
	# Removed: Options.add_mat(p, 2, 3.0 * HOUR_MULT[p.exp_teams[id]["hours"]])
	# Removed: p.exp_coins += Exchange.EXP_COIN * HOUR_MULT[hrs]   # Modified: C-397   # P-27 — 코인 없앰
	Options.add_mat(p, 2, 3.0 * HOUR_MULT[hrs])   # Modified: C-397 / Added: 영혼석 (동료 초월)
	p.say("expedition_done")
	Daily.add(p, "exp")   # 일일 미션 집계
	p.exp_teams.erase(id)
	return tk


# 게임 시계를 hours 만큼 진행: 끝난 파견은 보상을 받고, 채굴은 8시간마다 보석 100 (= 다이아 100)
static func advance(p, hours: float) -> void:
	p.exp_clock += hours
	# Removed: if p.best >= MINE_UNLOCK:   # P-26
		# var cycles: int = int(p.exp_clock / 8.0) - int(p.mine_cycles)
		# if cycles > 0:
			# p.mine_cycles += cycles
			# p.gems += 100.0 * cycles
			# Options.add_mat(p, 4, 10.0 * cycles)   # Added: 보석 (유물 초월)
	# else:
		# p.mine_cycles = int(p.exp_clock / 8.0)   # Added: 루프 46회차 — 해금 전 시간은 채굴에 안 쌓임 (해금 순간 몰아 받기 방지)
	exp_pass(p, hours)   # Modified: C-397 — 아래 함수로 옮김


static func exp_pass(p, hours: float) -> void:   # Added: C-397 — 게임을 끈 동안에도 원정이 흐르게 따로 뺌 (채굴은 방치 다이아가 대신함)
	for id in p.exp_teams.keys():
		p.exp_teams[id]["left"] -= hours
		if p.exp_teams[id]["left"] <= 0.0:
			_collect(p, id)


# 하루 종료 한 번 (14 문서 하루 종료 + 26 문서 7장): 레이드·탑 자동 소탕   # Modified: P-16 — 원정은 보낸 만큼만
static func end_day(p) -> void:
	# Removed: p.raid_runs = 0   # C-408 — 아래로 옮김 (오늘 몫이 아니라 어제 남은 몫)
	# Removed: p.tower_runs = 0
	while raid_cost(p) == 0.0 and not run_raid(p).is_empty():
		pass
	while not run_tower(p).is_empty():
		pass
	p.raid_runs = 0   # Modified: C-408
	p.tower_runs = 0
	# Removed: for id in TEAMS:   # P-16 — 보내지 않은 원정대가 하루 3회 몫을 받던 것. 나가 있는 팀은 자기 시간대로 돌아옴
		# if team_open(p, id):
			# if p.exp_teams.has(id):
				# _collect(p, id)
			# for _t in range(3):
				# p.gems += exp_reward(p, id, 8) * TICKET_GEMS
				# p.exp_total += 1
				# # Removed: p.exp_coins += Exchange.EXP_COIN   # P-27 — 코인 없앰
				# Options.add_mat(p, 2, 3.0)   # Added: 영혼석
	# Removed: if p.best >= MINE_UNLOCK:   # P-26
		# p.gems += 100.0 * 3.0
		# Options.add_mat(p, 4, 30.0)   # Added: 보석
	p.exp_clock = 0.0
	p.mine_cycles = 0
	# Removed: Exchange.buy_all(p)   # 치트 하루 종료: 코인을 주간 한도까지 자동 교환   # P-25
