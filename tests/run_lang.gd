# 영어 사전 검사. 실행: godot --headless --path . --script tests/run_lang.gd
extends SceneTree


func _initialize() -> void:
	Lang.use("en")
	var bad := 0
	for c in [["환생 15회", "Rebirth 15"], ["프리미엄 월정액 2일분", "Premium Monthly Card (2d)"], ["보스전 -28.6%", "Boss -28.6%"], ["도감 [장비] 자동 편성", "Auto-equipped: Gear"], ["NEW [장비]  화염검 외 3종", "NEW [Gear]  Flame Sword +3 more"], ["사막 제국 진입", "Reach Desert Empire"], ["월드 진입 패키지", "World Entry Pack"], ["우주 소풍 시즌 시작", "Space Picnic Season Begins"], ["균열 토벌 시작", "Rift Hunt Begins"], ["60일차 · 환생 52회 · 승급 32단", "Day 60 · Rebirth 52 · Rank 32"], ["월드 4 개방!  UR 등급 등장", "World 4 Unlocked!  UR grade added"], ["영웅 소환 10회 +2", "Hero Summon x10 +2"], ["조각 획득 +80%", "Shard Gain +80%"], ["치명 확률  281.4% (2중 치명)", "Crit Rate  281.4% (2x Crit)"], ["초원 기사단장", "Meadow Knight Commander"], ["20초마다 8초", "8s every 20s"], ["장비 도감 ▶", "Gear Codex ▶"], ["전투력 +0.79%", "Power +0.79%"], ["골드 1.25aa", "Gold 1.25aa"], ["Lv 3", "Lv 3"], ["368.6% (3중)", "368.6% (3x)"], ["작은\n모래시계", "Small\nHourglass"], ["총 소환: 3회\n업적: 2개 달성", "Total Summons: 3\nAchievements: 2"]]:
		if tr(c[0]) != c[1]:
			bad += 1
			print("FAIL %s → %s (바라던 것 %s)" % [c[0], tr(c[0]), c[1]])
	for c in [["%s Lv.7   VIP 3" % Lang.own("흑기사 3세"), "흑기사 3세 Lv.7   VIP 3"], [Lang.own("상점"), "상점"], ["%s Lv.7" % Lang.own("후원자"), "Sponsor Lv.7"], ["%s   3일차   월드 2" % Lang.own("기사"), "기사   Day 3   World 2"]]:   # 직접 지은 이름은 그대로
		if tr(c[0]) != c[1]:
			bad += 1
			print("FAIL 이름 %s (바라던 것 %s)" % [tr(c[0]), c[1]])
	var ko := RegEx.create_from_string("[가-힣]")   # 화면에 나오는 이름과 알림에 한국어가 남지 않는지
	var seen := ["입장권\n₩9,900"]
	for c in Companions.all:
		seen += [c["name"], c["weapon"], c["acc"], c["costume"]]
	Codex._ensure()
	for x in Codex.items:
		seen.append(x["name"])
	for th in Passes.THEMES:
		seen.append(th + " 개막")
	for x in seen:
		if ko.search(tr(x)) != null:
			bad += 1
			print("FAIL 한국어가 남음 %s → %s" % [x, tr(x)])
	for c in [["₩1,100", "$0.99"], ["₩33,000", "$29.99"], ["0원", "$0"], ["입장권\n₩5,500", "Ticket\n$4.99"], ["VIP 3까지 ₩1.65m", "$1.50k to VIP 3"], ["누적 결제   ₩5,500,000   3일 남음", "Total Spent   $5k   3d left"]]:   # 값은 달러로
		if tr(c[0]) != c[1]:
			bad += 1
			print("FAIL 값 %s → %s (바라던 것 %s)" % [c[0], tr(c[0]), c[1]])
	if NumFmt.korean(1234567.0) != "1.23m":
		bad += 1
		print("FAIL 숫자 ", NumFmt.korean(1234567.0))
	Lang.use("ko")
	if tr("환생 15회") != "환생 15회" or NumFmt.korean(1234567.0) != "123만":
		bad += 1
		print("FAIL 한국어로 되돌리기 ", tr("환생 15회"))
	print("run_lang: %d fail" % bad)
	quit(1 if bad else 0)
