# 해금 콘텐츠 (26 문서): 레이드 3단계, 무한의 탑 3구간, 원정대 팀. 상태는 PlayerGame 변수, 규칙은 여기.
# 한계(차기): 콘텐츠 코인·전용 상점, 광고 추가 입장, 입장권·즉시 완료권 상품, 월드 오픈 이벤트, 순위표는 없음.
class_name Unlocks
extends RefCounted

const TICKET_GEMS := 100.0        # 소환권 1장 = 소환 1회 = 다이아 100
const RAID_FREE := 2
const RAID_PAID := 2
const RAID_PAID_GEMS := 500.0
const TOWER_UNLOCK := [3000]
const TOWER_CAP := [100000]
const TOWER_STEP := 50
const RAID_NAMES := ["파괴의 거인", "심연의 레비아탄", "마왕군 총사령관"]
const RAID_UNLOCK := [1000, 20001, 37501]   # 1-1000, 5-1, 8-2501 (전역 스테이지) / 평가 점검 — 무과금이 366일 뒤 새 해금 0개라 레이드 3을 월드 8 중반으로
const TEAMS := {   # id → [이름, 해금 스테이지, 인원, 시스템(2 영웅, 3 펫)]
	"t1": ["원정대 1팀", 2000, 3, 2],
	"t2": ["원정대 2팀", 5001, 3, 2],
	"pet": ["원정대 펫 팀", 21001, 2, 3],
	"t3": ["원정대 3팀", 27501, 3, 2],
}
const HOUR_OPTIONS := [8, 60, 360]   # 게임 시계 1시간 = 실제 1분. 켜 둔 동안은 짧게, 끌 때는 길게
const HOUR_MULT := {8: 1.0, 60: 1.5, 360: 2.0}


static func raid_unlocked(p) -> Array:
	var out: Array = []
	for i in range(3):
		if p.best >= RAID_UNLOCK[i] or (i > 0 and p.max_g >= RAID_UNLOCK[i]):
			out.append(i)
	return out


const RAID_STEP := 2.2   # 세 팀의 힘이 2.2배 늘 때마다 1단계
# 세 팀의 힘 → 단계
static func raid_level(mult: float) -> int:
	if mult < 0.1:
		return 0
	return int(raid_deep(mult))


static func raid_deep(mult: float) -> float:   # 소수까지 센 단계
	return log(maxf(mult, 0.1) * 10.0) / log(RAID_STEP) + 1e-9 + 1.0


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
	return 15.0 + (level - 20) * 0.1


static func raid_damage_mult(p) -> float:   # 영웅 세 팀의 힘 (HeroParty)
	return exp(HeroParty.total(p, "raid", HeroParty.team(p, "raid"))) * Codex.eff(p, 12)


static func raid_lv(p) -> int:
	var open := raid_unlocked(p)
	# 깨기 전에도 한 번 도달한 단계는 유지
	var lv := maxi(raid_level(raid_damage_mult(p)), 0 if open.is_empty() else int(p.raid_best[open[-1]]))
	if open.is_empty():
		return lv
	if int(p.raid_peak[0]) != open[-1]:   # 새 보스는 처음부터
		p.raid_peak = [open[-1], 0]
	p.raid_peak[1] = maxi(int(p.raid_peak[1]), lv)
	return p.raid_peak[1]


static func raid_rec(p) -> Array:   # 약점마다의 기록. 새 보스는 처음부터, 옛 저장은 지금 기록에서
	var open := raid_unlocked(p)
	var boss: int = 0 if open.is_empty() else open[-1]
	if p.raid_weak.size() != 5 or int(p.raid_weak[0]) != boss:
		var b: int = 0 if p.raid_weak.size() == 5 else int(p.raid_best[boss])
		p.raid_weak = [boss, b, b, b, b]
	return p.raid_weak


static func raid_today(p) -> int:   # 오늘의 약점으로 닿는 단계
	return maxi(raid_level(raid_damage_mult(p)), int(raid_rec(p)[HeroParty.weak(p) + 1]))


static func raid_first(p) -> int:   # 오늘 새로 깨는 단계 수
	return raid_today(p) - int(raid_rec(p)[HeroParty.weak(p) + 1])


static func raid_near(p) -> float:   # 오늘 단계에서 다음 단계까지 얼마나 찼는지
	return clampf(raid_deep(raid_damage_mult(p)) - raid_today(p), 0.0, 1.0)


static func raid_n(p) -> int:   # 카드와 편성 창에 보여 줄 횟수: 다 썼으면 내일의 무료 몫
	return RAID_FREE if raid_cost(p) < 0.0 else raid_batch(p)


static func raid_runes(level: int) -> float:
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
	var level := raid_lv(p)
	var tickets := raid_tickets(level) * pow(1.5, boss)
	var first := raid_first(p)
	var today := raid_today(p)
	p.raid_weak[HeroParty.weak(p) + 1] = today
	p.raid_best[boss] = maxi(int(p.raid_best[boss]), level)
	p.gems += tickets * TICKET_GEMS + first * 100.0
	p.raid_total += 1
	Daily.add(p, "raid")
	p.say("raid")
	p.runes += raid_runes(level)
	Options.add_mat(p, 0, level + 1)   # 단조석 (장비 초월)
	var w := HeroParty.weak(p)
	p.books[w] = float(p.books[w]) + HeroParty.raid_books(p)
	return {"boss": boss, "level": level, "tickets": tickets, "first": first, "today": today}


static func tower_sections(p) -> int:
	var n := 0
	for i in range(TOWER_UNLOCK.size()):
		if p.best >= TOWER_UNLOCK[i]:
			n += 1
	return n


static func tower_max_floor(p) -> int:
	var sec := tower_sections(p)
	var cap := 0
	for i in range(sec):
		cap += TOWER_CAP[i]
	return cap


static func tower_floor_req(f: int) -> float:
	return Formulas.boss_hp(TOWER_UNLOCK[0] + TOWER_STEP * (f - 1)) / Formulas.T_BOSS


static func tower_sweep(p) -> float:   # 하루 첫 도전에 오른 층마다 다이아 1 (치트 경로는 시뮬레이션 대조라 0)
	return float(p.tower_floor) if p.tower_runs == 0 and not p.batch_cheat else 0.0


# 탑 도전 1회: 이긴 층까지 한 번에 올라감 (지고 나면 끝), 새 층마다 다이아 30, 10층마다 장비 의뢰서 10
static func run_tower(p) -> Dictionary:
	if not tower_can(p):
		return {}
	p.gems += tower_sweep(p)
	p.tower_runs += 1
	var power: float = p.cp() * p.ad_buff() * p.event_cp_mult()
	power *= Codex.eff(p, 13)
	var cap := tower_max_floor(p)
	var f: int = p.tower_floor
	var gained := 0
	while f < cap and power >= tower_floor_req(f + 1):
		f += 1
		gained += 1
		p.gems += 30.0
		if f % 10 == 0:
			p.give_tk(0, 10)
	p.tower_floor = f
	Options.add_mat(p, 0, gained * 1.5)   # 단조석
	p.tower_total += gained
	Daily.add(p, "tower", gained)
	p.say("tower")
	return {"floors": gained, "floor": f}


# 다음 층을 이길 수 있거나 오늘 소탕이 남았을 때만 도전. 횟수 제한 없음 (영웅의 탑과 같음)
static func tower_can(p) -> bool:
	return tower_sections(p) > 0 and (tower_sweep(p) > 0.0 or tower_reach(p) > p.tower_floor)


static func tower_need(p) -> float:   # 다음 층에 필요한 전투력. 화면의 전투력에 없는 이벤트와 유물 몫은 미리 나눔
	return tower_floor_req(p.tower_floor + 1) / (p.event_cp_mult() * Codex.eff(p, 13))


static func tower_near(p) -> float:   # 다음 층까지 얼마나 찼는지
	return clampf(p.cp() * p.ad_buff() / tower_need(p), 0.0, 1.0)


static func tower_reach(p) -> int:   # 지금 도전하면 닿는 층
	var power: float = p.cp() * p.ad_buff() * p.event_cp_mult() * Codex.eff(p, 13)
	var f: int = p.tower_floor
	while f < tower_max_floor(p) and power >= tower_floor_req(f + 1):
		f += 1
	return f


static func raid_ready(p) -> bool:   # 무료 입장이 남았고 1단계라도 받을 수 있음 (환생 직후 0단계로 횟수만 쓰지 않게 권하지 않음)
	var cost := raid_cost(p)   # 다이아 500 을 내도 그보다 많이 받는 입장은 권함
	if cost < 0.0 or p.gems < cost or raid_unlocked(p).is_empty() or raid_lv(p) <= 0:
		return false
	return cost == 0.0 or rewards(p, "raid")[0][1] > cost


static func raid_batch(p) -> int:   # 한 번 눌러 이어서 들어갈 횟수: 무료끼리, 유료끼리 (유료는 낸 것보다 많이 받을 때만 묶음)
	var cost := raid_cost(p)
	if cost < 0.0 or raid_unlocked(p).is_empty():
		return 1
	if cost == 0.0:
		return RAID_FREE - p.raid_runs
	var base := raid_tickets(raid_lv(p)) * pow(1.5, raid_unlocked(p)[-1]) * TICKET_GEMS
	return clampi(int(p.gems / cost), 1, RAID_FREE + RAID_PAID - p.raid_runs) if base > cost else 1


static func idle_teams(p) -> Array:   # 지금 보낼 수 있는 원정 팀
	return TEAMS.keys().filter(func(id): return team_open(p, id) and not p.exp_teams.has(id) and not (p.exp_roles.has(id) and exp_heroes(p, id, EXP_RUNE).is_empty()))


static func rewards(p, kind: String, n := 1) -> Array:   # n: 레이드를 이어서 들어가는 횟수
# 카드에 그림으로 보여 줄 1회 보상 (탑은 한 층, 원정은 쉬는 팀 모두 8시간)
	var mg := Options.mat_gain(p)
	match kind:
		"raid":
			var open := raid_unlocked(p)
			var boss: int = open[-1] if not open.is_empty() else 0
			var lv := maxi(raid_lv(p), 1)   # 아직 못 이기면 1단계 보상을 보여 줌
			var fresh := raid_first(p) * 100.0
			return [[["cur_gem"], raid_tickets(lv) * pow(1.5, boss) * TICKET_GEMS * n + fresh], [["mat_0"], (lv + 1) * mg * n], [["rune"], raid_runes(lv) * n], [["book_%d" % HeroParty.weak(p)], HeroParty.raid_books(p) * n]]
		"tower":
			var day_gem := tower_sweep(p)
			var top := maxi(tower_reach(p), int(p.tower_floor) + (0 if day_gem > 0.0 else 1))
			var tens: int = top / 10 - int(p.tower_floor) / 10
			var ups: int = top - int(p.tower_floor)
			var out := [[["cur_gem"], day_gem + ups * 30.0]]
			if tens > 0:
				out.append([["tk_0"], tens * 10.0])
			return out + [[["mat_0"], ups * 1.5 * mg]] if ups > 0 else out
	var ids: Array = TEAMS.keys().filter(func(id): return p.exp_teams.has(id)) + idle_teams(p)
	var gem := 0.0
	var mul := 0.0
	var bk := {}
	for id in ids:
		var hrs: int = p.exp_teams[id]["hours"] if p.exp_teams.has(id) else 8
		gem += exp_reward(p, id, hrs) * TICKET_GEMS
		mul += HOUR_MULT.get(hrs, 1.0)
		if p.exp_roles.has(id):
			bk[exp_role(p, id)] = bk.get(exp_role(p, id), 0.0) + exp_books(p, id, hrs)
	return [[["cur_gem"], gem], [["mat_2"], 3.0 * mul * mg]] + bk.keys().map(func(r): return [[exp_icon(r)], bk[r]])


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
	return (3.0 + team_grade(p, id) * 0.3) * HOUR_MULT.get(hours, 1.0) * Codex.eff(p, 27)   # 옛 저장의 4·12분은 8분과 같게


const EXP_RUNE := 4   # 역할 자리에서 룬을 고른 팀
const EXP_RUNES := 10.0   # SSR 셋이 8분에 가져오는 룬
const EXP_BOOK := 0.25   # 8분 원정이 가져오는 훈련서: SSR 셋이면 레이드 한 번의 이만큼


static func exp_role(p, id: String) -> int:   # 보낼 영웅의 역할. 그 역할의 훈련서를 가져옴. 나가 있으면 떠날 때 고른 것
	return int(p.exp_teams[id].get("role", p.exp_roles[id])) if p.exp_teams.has(id) else int(p.exp_roles[id])


static func exp_icon(r: int) -> String:
	return "rune" if r == EXP_RUNE else "book_%d" % r


static func exp_turn(p, id: String) -> bool:   # 다음 역할로
	if p.exp_teams.has(id) or not p.exp_roles.has(id):
		return false
	for k in range(EXP_RUNE + 1):   # 보낼 영웅이 없는 역할은 건너뜀
		p.exp_roles[id] = (exp_role(p, id) + 1) % (EXP_RUNE + 1)
		if not exp_heroes(p, id).is_empty():
			break
	return true


static func exp_heroes(p, id: String, r := exp_role(p, id)) -> Array:   # 그 역할에서 등급이 높은 셋. 앞 팀이 데려간 영웅은 뺌
	Companions._ensure()
	if p.exp_teams.get(id, {}).has("who"):   # 떠난 뒤에는 다른 팀을 바꿔도 그대로
		return p.exp_teams[id]["who"]
	var used: Array = p.exp_roles.keys().filter(func(t): return t != id and (p.exp_teams.get(t, {}).has("who") or t < id and team_open(p, t))).reduce(func(a, t): return a + exp_heroes(p, t), [])
	var ids: Array = Companions.all.filter(func(c): return not used.has(c["id"]) and (r == EXP_RUNE or Companions.role_i(c["id"]) == r) and Companions.owned(p, c["id"]))
	ids.sort_custom(func(a, b): return [a["rarity"], a["id"]] > [b["rarity"], b["id"]])
	return ids.slice(0, TEAMS[id][2]).map(func(c): return c["id"])


static func exp_books(p, id: String, hours: int) -> float:   # 고른 역할의 훈련서나 룬
	if not p.exp_roles.has(id):
		return 0.0
	var q: float = exp_heroes(p, id).reduce(func(a, x): return a + Companions.info(x)["rarity"] + 1.0, 0.0) / 12.0
	return ceilf((EXP_RUNES if exp_role(p, id) == EXP_RUNE else HeroParty.raid_books(p) * EXP_BOOK) * q * HOUR_MULT.get(hours, 1.0))


static func dispatch(p, id: String, hours: int) -> bool:
	if not team_open(p, id) or not HOUR_MULT.has(hours) or p.exp_teams.has(id):
		return false
	if p.exp_roles.has(id) and exp_heroes(p, id).is_empty():   # 앞 팀이 다 데려갔으면 보낼 수 있는 역할로
		exp_turn(p, id)
	var who := exp_heroes(p, id) if p.exp_roles.has(id) else []
	if p.exp_roles.has(id) and who.is_empty():
		return false
	p.exp_teams[id] = {"hours": hours, "left": float(hours)}
	if p.exp_roles.has(id):
		p.exp_teams[id]["who"] = who
		p.exp_teams[id]["role"] = int(p.exp_roles[id])
	return true


# 광고 즉시 완료 대상 — TEAMS 의 s번째 팀이 파견 중이면 그 팀, 아니면 가장 오래 남은 팀. 없으면 ""
static func ad_finish_target(p, s: int) -> String:
	var ids: Array = TEAMS.keys()
	if s >= 0 and s < ids.size() and p.exp_teams.has(ids[s]):
		return ids[s]
	return p.exp_teams.keys().reduce(func(a, b): return b if a == "" or p.exp_teams[b]["left"] > p.exp_teams[a]["left"] else a, "")


static func _collect(p, id: String) -> float:
	var hrs := int(p.exp_teams[id]["hours"])
	var tk := exp_reward(p, id, hrs)
	p.gems += tk * TICKET_GEMS
	p.exp_news += tk * TICKET_GEMS
	p.exp_total += 1
	var r := exp_role(p, id) if p.exp_roles.has(id) else 0
	var had: float = p.mats[2]
	if r == EXP_RUNE:
		p.runes += exp_books(p, id, hrs)
		p.exp_mats[5] += exp_books(p, id, hrs)
	else:
		p.books[r] = float(p.books[r]) + exp_books(p, id, hrs)
		p.exp_mats[r] += exp_books(p, id, hrs)
	Options.add_mat(p, 2, 3.0 * HOUR_MULT.get(hrs, 1.0))   # 영혼석 (영웅 초월)
	p.exp_mats[4] += p.mats[2] - had
	p.say("expedition_done")
	Daily.add(p, "exp")   # 일일 미션 집계
	p.exp_teams.erase(id)
	return tk


# 게임 시계를 hours 만큼 진행: 끝난 파견은 보상을 받음
static func advance(p, hours: float) -> void:
	p.exp_clock += hours
	exp_pass(p, hours)


static func exp_pass(p, hours: float) -> void:   # 게임을 끈 동안에도 원정이 흐르게 따로 뺌 (채굴은 방치 다이아가 대신함)
	for id in p.exp_teams.keys():
		p.exp_teams[id]["left"] -= hours
		if p.exp_teams[id]["left"] <= 0.0:
			_collect(p, id)


# 하루 종료 한 번 (14 문서 하루 종료 + 26 문서 7장): 레이드·탑 자동 소탕 / 원정은 보낸 만큼만
static func end_day(p) -> void:
	while raid_cost(p) == 0.0 and not run_raid(p).is_empty():
		pass
	while not run_tower(p).is_empty():
		pass
	p.raid_runs = 0
	p.tower_runs = 0
	p.exp_clock = 0.0
	p.mine_cycles = 0
