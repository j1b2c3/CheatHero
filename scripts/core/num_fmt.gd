# Added: 한국어 큰 수 표기 (17 문서 5장): 만, 억, 조, 경, 해, 자, 양, 구, 간, 정, 재, 극, 항하사, 아승기, 나유타, 불가사의, 무량대수. 3자리 유효숫자
class_name NumFmt

const UNITS := ["", "만", "억", "조", "경", "해", "자", "양", "구", "간", "정", "재", "극", "항하사", "아승기", "나유타", "불가사의", "무량대수"]


# Added: C-113 — 화면에 보이는 전투력. 계산값은 6.9 에서 시작해 "6.90" 으로 보였음 → 100배로 보여 줌 (계산은 그대로)
const CP_SHOW := 100.0


static func cp(v: float) -> String:
	return korean(roundf(v * CP_SHOW) if v < 1e12 else v * CP_SHOW)


# Added: 장수 표기 — 만 미만은 정수(4.00장 → 4장)
static func count(v: float) -> String:
	return str(int(v)) if v < 10000.0 else korean(v)


# Added: C-558 — "체력 +106714142%" 처럼 자릿수를 세어야 하던 것 → 만 %부터는 다른 숫자처럼 줄임 (1.07억%)
static func pct(v: float) -> String:
	return ("%.0f%%" % v) if roundf(v) < 10000.0 else korean(roundf(v)) + "%"


static func korean(v: float) -> String:
	if v < 0.0:
		return "-" + korean(-v)
	if v < 10000.0:
		return _sig3(v)
	if v >= 1e16:   # Added: C-33 — "정·간·재" 는 크기를 짐작할 수 없고 대미지 표기와도 달랐음 → 조 다음은 대미지와 같은 aa, ab …
		return short(v)
	var u := int(floor(log(v) / log(10.0) / 4.0))
	if v >= pow(10.0, 4 * (u + 1)):   # Added: log 오차 보정 (1조가 "10000억"으로 나오던 문제)
		u += 1
	if u >= UNITS.size():
		var e := int(floor(log(v) / log(10.0)))
		return "%.2fe%d" % [v / pow(10.0, e), e]   # 무량대수 이상은 지수 표기
	# Removed: return _sig3(v / pow(10.0, 4 * u)) + UNITS[u]
	var t := _sig3(v / pow(10.0, 4 * u))   # Modified: C-112 — "1.50만" → "1.5만"
	return (t.rstrip("0").rstrip(".") if "." in t else t) + UNITS[u]


# Added: C-26 — 대미지 숫자용 짧은 표기: k, m, b, t, 그 뒤는 aa, ab, … (방치형 공통)
static func short(v: float) -> String:
	if v < 999.5:
		return str(roundi(v))
	var u := 0
	while v >= 999.5 and u < 4 + 26 * 26:
		v /= 1000.0
		u += 1
	return _sig3(snappedf(v, 0.01)) + (["", "k", "m", "b", "t"][u] if u < 5 else char(97 + (u - 5) / 26) + char(97 + (u - 5) % 26))


static func _sig3(m: float) -> String:
	if absf(m - roundf(m)) < 1e-6:   # Added: C-222 — 다이아 차이 계산의 소수 오차로 "+50.0" 이 나오던 것
		return str(roundi(m))
	if m == floor(m):   # Added: 딱 떨어지는 수는 소수점 없이 ("0.00" → "0", "50.0억" → "50억")
		return str(int(m))
	if m >= 1000.0:
		return str(int(m))
	if m >= 100.0:
		return "%.0f" % m
	if m >= 10.0:
		return "%.1f" % m
	return "%.2f" % m
