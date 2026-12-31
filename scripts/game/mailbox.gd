# 우편함 (방치형 공통 — 접속 선물·보상·공지가 우편으로 오고 [모두 받기]). 문서/지난기록/CheatHero_장르비교_보완.md
# 상태 p.inbox = [[제목, 내용, 다이아, 골드, 그 밖의 것 [[그림, 양], …]]] (받으면 지움, 최대 50통). 운영팀 해명 메일(mails_seen)과는 별개.
class_name Mailbox
extends RefCounted

const MAX := 50
const DAILY_GEMS := 50.0
const BACK_GEMS := 1000.0   # 쉰 하루마다
const BACK_MAX := 10000.0
const WORLD_GEMS := 300.0   # x 월드 번호


static func send(p, title: String, body: String, gems := 0.0, gold := 0.0) -> void:
	if p.batch_cheat:   # 치트(봇) 경로 기준선 유지
		return
	p.inbox.append([title, body, gems, gold])
	if p.inbox.size() > MAX:
		claim(p, 0)


# 못 받은 보상을 우편으로: fn 이 받는 것을 가로채 한 통에 담음
static func keep(p, title: String, fn: Callable) -> void:
	var had := [p.gems, p.gold, p.stones, p.runes, p.bonus_tickets, p.mats.duplicate(), p.tk]
	p.gems = 0.0
	p.gold = 0.0
	p.runes = 0.0   # 승급석은 비우지 않음 (남으면 다이아로 바꿔 주므로)
	p.bonus_tickets = 0
	p.mats.fill(0.0)
	p.tk = [0, 0, 0, 0, 0]
	fn.call()
	var its := [["tab_패스", p.bonus_tickets], ["cur_stone", p.stones - had[2]], ["rune", p.runes]]
	for k in range(p.mats.size()):
		its.append(["mat_%d" % k, p.mats[k]])
	for k in range(p.tk.size()):
		its.append(["tk_%d" % k, p.tk[k]])
	its = its.filter(func(x): return x[1] > 0)
	var g: float = p.gems
	var o: float = p.gold
	p.gems = had[0]
	p.gold = had[1]
	p.stones = had[2]
	p.runes = had[3]
	p.bonus_tickets = had[4]
	p.mats = had[5]
	p.tk = had[6]
	if g > 0.0 or o > 0.0 or not its.is_empty():
		for m in p.inbox:   # 안 받은 것이 있으면 그 우편에 더함 (날마다 같은 줄이 쌓이지 않게)
			if m[0] == title and m.size() > 4:
				m[2] += g
				m[3] += o
				for it in its:
					var same: Array = m[4].filter(func(x): return x[0] == it[0])
					if same.is_empty():
						m[4].append(it)
					else:
						same[0][1] += it[1]
				return
		send(p, title, "", g, o)
		p.inbox[-1].append(its)


static func items(m: Array) -> Array:   # 우편 한 통에 든 것 [[[그림], 양], …]
	var out := [[["cur_gem"], float(m[2])], [["cur_gold"], float(m[3])]].filter(func(x): return x[1] > 0.0)
	for it in (m[4] if m.size() > 4 else []):
		out.append([[it[0]], float(it[1])])
	return out


static func claim(p, i: int) -> String:
	if i < 0 or i >= p.inbox.size():
		return ""
	var m: Array = p.inbox[i]
	p.gems += float(m[2])
	p.gold += float(m[3])
	for it in (m[4] if m.size() > 4 else []):
		Passes._give(p, it)
	p.inbox.remove_at(i)
	return _reward_text(m)


static func claim_all(p) -> int:
	var n: int = p.inbox.size()
	while not p.inbox.is_empty():
		claim(p, 0)
	return n


static func take_subs(p) -> Array:   # 안 받은 월정액 하루 몫을 받음 [[이름, 다이아, 남은 날], …] (방치 보상 창에 따로 보임)
	var out := []
	for id in Packages.SUB:
		var nm: String = p.products[id]["name"]
		for i in range(p.inbox.size() - 1, -1, -1):
			if p.inbox[i][0] == nm or str(p.inbox[i][0]).begins_with(nm + " "):
				out.append([nm, float(p.inbox[i][2]), int(p.subs.get(id, 0))])
				claim(p, i)
	return out


static func _reward_text(m: Array) -> String:
	var t: Array = []
	if float(m[2]) > 0.0:
		t.append("다이아 %s" % NumFmt.korean(float(m[2])))
	if float(m[3]) > 0.0:
		t.append("골드 %s" % NumFmt.korean(float(m[3])))
	return ", ".join(t) if not t.is_empty() else "보상 없음"


static func reward_text(p, i: int) -> String:
	return _reward_text(p.inbox[i])


static func _daily(p, title: String, gems: float, gold := 0.0) -> void:   # 날마다 오는 우편은 안 받은 것에 이어 쌓음
	for m in p.inbox:
		if m[0] == title or m[0] == "%s %s일분" % [title, m[1]]:
			m[1] = str(maxi(int(m[1]), 1) + 1)   # 며칠분인지
			m[0] = "%s %s일분" % [title, m[1]]
			m[2] += gems
			m[3] += gold
			return
	send(p, title, "", gems, gold)


# 하루가 바뀔 때 (PlayerGame._day_pass)
static func on_new_day(p) -> void:
	_daily(p, "매일 선물", DAILY_GEMS, 0.0 if p.batch_cheat else Daily.gold_hours(p, 1.0))
	for id in Packages.SUB:   # 월정액 하루 몫
		if int(p.subs.get(id, 0)) > 0:
			p.subs[id] = int(p.subs[id]) - 1
			_daily(p, p.products[id]["name"], Packages.SUB[id])


# 새 월드에 처음 들어갔을 때 (PlayerGame._auto). 저장되는 p.inbox_world 로 한 번씩만
static func on_world(p, w: int) -> void:
	if p.batch_cheat:
		return
	if p.inbox_world == 0:
		send(p, "시작 선물", "", 500.0)
	for x in range(maxi(p.inbox_world, 1) + 1, w + 1):
		send(p, "월드 %d 도달 축하" % x, "새 월드 도착을 축하합니다.", WORLD_GEMS * x)
	p.inbox_world = maxi(p.inbox_world, w)
