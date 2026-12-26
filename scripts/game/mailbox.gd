# Added: 우편함 (방치형 공통 — 접속 선물·보상·공지가 우편으로 오고 [모두 받기]). D:\agent\CheatHero_장르비교_보완.md
# 상태 p.inbox = [[제목, 내용, 다이아, 골드]] (받으면 지움, 최대 50통). 운영팀 해명 메일(mails_seen)과는 별개.
class_name Mailbox
extends RefCounted

const MAX := 50
const DAILY_GEMS := 50.0
const WORLD_GEMS := 300.0   # x 월드 번호


static func send(p, title: String, body: String, gems := 0.0, gold := 0.0) -> void:
	if p.batch_cheat:   # 치트(봇) 경로 기준선 유지
		return
	p.inbox.append([title, body, gems, gold])
	if p.inbox.size() > MAX:
		# Removed: p.inbox.pop_front()
		claim(p, 0)   # Modified: C-326 — 넘친 우편의 다이아가 말없이 사라지던 것 → 오래된 것부터 자동으로 받음


static func claim(p, i: int) -> String:
	if i < 0 or i >= p.inbox.size():
		return ""
	var m: Array = p.inbox[i]
	p.gems += float(m[2])
	p.gold += float(m[3])
	p.inbox.remove_at(i)
	return _reward_text(m)


static func claim_all(p) -> int:
	var n: int = p.inbox.size()
	while not p.inbox.is_empty():
		claim(p, 0)
	return n


static func _reward_text(m: Array) -> String:
	var t: Array = []
	if float(m[2]) > 0.0:
		t.append("다이아 %s" % NumFmt.korean(float(m[2])))
	if float(m[3]) > 0.0:
		t.append("골드 %s" % NumFmt.korean(float(m[3])))
	return ", ".join(t) if not t.is_empty() else "보상 없음"


static func reward_text(p, i: int) -> String:
	return _reward_text(p.inbox[i])


# 하루가 바뀔 때 (PlayerGame._day_pass)
static func on_new_day(p) -> void:
	# Removed: send(p, "접속 선물", "오늘도 와 주셔서 고마워요! (Day %d)" % (p.day + 1), DAILY_GEMS)
	# Removed: send(p, "접속 선물", "%d일차" % (p.day + 1), DAILY_GEMS)   # Modified: C-256 — 글 줄임
	send(p, "%d일차 접속 선물" % (p.day + 1), "", DAILY_GEMS, 0.0 if p.batch_cheat else Daily.gold_hours(p, 1.0))   # Modified: C-463 — 골드 1시간분도 함께   # Modified: C-361 — 여러 날 쌓이면 똑같은 줄이라 겹친 우편처럼 보이던 것
	for id in Packages.SUB:   # Added: P-4 — 월정액 하루 몫
		if int(p.subs.get(id, 0)) > 0:
			p.subs[id] = int(p.subs[id]) - 1
			send(p, "%d일차 %s" % [p.day + 1, p.products[id]["name"]], "", Packages.SUB[id])


# 새 월드에 처음 들어갔을 때 (PlayerGame._auto). 저장되는 p.inbox_world 로 한 번씩만
static func on_world(p, w: int) -> void:
	if p.batch_cheat:
		return
	if p.inbox_world == 0:
		# Modified: 루프 15회차 — 치트 표기 삭제 (Removed: "치트용사 키우기에 …")
		# Removed: send(p, "환영합니다, 용사님!", "용사 키우기에 오신 것을 환영합니다.\n받을 보상은 우편함으로 옵니다.", 500.0)
		send(p, "환영합니다, 용사님!", "시작 선물을 보내 드려요.", 500.0)   # Modified: C-24 — 글 줄임
	for x in range(maxi(p.inbox_world, 1) + 1, w + 1):
		# Removed: send(p, "월드 %d 도달 축하" % x, "새 월드가 열렸습니다. 새 등급이 소환에 등장해요.", WORLD_GEMS * x)
		send(p, "월드 %d 도달 축하" % x, "새 월드 도착을 축하합니다.", WORLD_GEMS * x)   # Modified: C-24 — 글 줄임
	p.inbox_world = maxi(p.inbox_world, w)
