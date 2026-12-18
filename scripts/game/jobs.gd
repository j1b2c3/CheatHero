# Added: 직업 선택 (방치형 공통) — 시작할 때 1회 고르는 영구 보너스 하나. 치트 경로(batch_cheat)에서도 같은 값(전사만 전투력)이라 기준선은 job=-1 로 유지.
class_name Jobs
extends RefCounted

const NAMES := ["전사", "궁수", "마법사"]
const DESC := ["전투력 +3%", "골드 획득 +10%", "재료 획득 +10%"]


static func cp_mult(p) -> float:
	return 1.03 if p.job == 0 else 1.0


static func gold_mult(p) -> float:
	return 1.10 if p.job == 1 else 1.0


static func mat_mult(p) -> float:
	return 1.10 if p.job == 2 else 1.0


static func choose(p, i: int) -> bool:
	if p.job >= 0 or i < 0 or i >= NAMES.size():
		return false
	p.job = i
	p._cp = -1.0
	return true
