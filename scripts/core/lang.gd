# 화면 글을 영어로. 규칙과 저장은 한국어 그대로 두고, 엔진이 화면에 내기 직전에 이 사전을 거침 (Label·Button·창 제목·말풍선은 저절로, 직접 그리는 글은 Lang.s)
# 사전: data/lang_en.json. 열쇠는 코드의 형식 문자열 그대로 ("승급 %d단"), 순서가 바뀌면 값에 %2$ 처럼 몇 번째인지 적음
class_name Lang
extends Translation

const LANGS := [["ko", "한국어"], ["en", "English"]]
const UNIT := {"회": "x", "장": "", "개": "", "명": "", "종": "", "초": "s", "분": "m", "시간": "h", "일": "d", "일차": "d", "층": "F", "점": " pts", "단": "", "단계": "", "강": ""}   # 숫자 바로 뒤에서만

static var now := "ko"
static var miss := {}   # 사전에 없던 글 (점검용)
static var _on: Lang
static var _raw := {}
static var _norm := {}   # 숫자를 뺀 글 → 값 조각
static var _tpl: Array = []   # [정규식, 값 조각, 글자 수]
static var _words := {}   # 첫 글자 → 긴 것부터
static var _cache := {}
static var _ko := RegEx.create_from_string("[가-힣]")
static var _num := RegEx.create_from_string("\\d[\\d,]*(?:\\.\\d+)?(?:[kmbt](?![a-zA-Z])|[a-z]{2}(?![a-zA-Z]))?")
static var _krw := RegEx.create_from_string("₩([\\d,.]+)([kmbt]?)")
static var _gaps := ["\\n", " {2,}", " · ", ": "].map(func(p): return RegEx.create_from_string(p))   # 큰 것부터 나눔
const N0 := 0xE000   # 숫자 자리
const OWN := 0xF0000   # 플레이어가 지은 이름의 글자를 옮겨 두는 자리


static func use(code: String) -> void:
	now = code if code == "en" else "ko"
	if now == "en" and _on == null:
		_load()
		_on = Lang.new()
		_on.locale = "en"
		TranslationServer.add_translation(_on)
	elif now == "ko" and _on != null:   # 남겨 두면 한국어에서도 대신 쓰임
		TranslationServer.remove_translation(_on)
		_on = null
	TranslationServer.set_locale(now)


static func first() -> String:   # 고른 적이 없으면 기기 언어
	return "ko" if OS.get_locale_language() == "ko" else "en"


func _get_message(src: StringName, _ctx: StringName) -> StringName:
	return t(src)


static func s(x: String) -> String:   # 직접 그리는 글
	return t(x) if now == "en" else x


static func own(nm: String) -> String:   # 플레이어가 지은 이름은 번역하지 않음 (기본 이름 "후원자" 는 번역)
	if now != "en" or nm == "후원자":
		return nm
	var out := ""
	for ch in nm:
		out += char(OWN + ch.unicode_at(0)) if ch.unicode_at(0) < 0xFFFE else ch
	return out


static func usd(won: float) -> String:   # 1,100원 = $0.99 (앱스토어 가격 단계)
	var d := won / 1100.0
	return "$0" if won <= 0.0 else "$%.2f" % (ceilf(d - 0.001) - 0.01) if d < 200.0 else "$" + NumFmt.short(d)


static func _price(x: String) -> String:   # 글 속의 ₩33,000 · ₩1.65m 를 달러로
	for m in _krw.search_all(x):
		x = x.replace(m.get_string(), usd(float(m.get_string(1).replace(",", "")) * pow(1000.0, "kmbt".find(m.get_string(2)) + 1 if m.get_string(2) != "" else 0)))
	return x


static func t(s: String) -> String:
	var out := _tr(s)
	if "₩" in out:
		out = _price(out)
	for i in range(out.length()):
		var u := out.unicode_at(i)
		if u >= OWN and u < OWN + 0xFFFE:
			out[i] = char(u - OWN)
	return out


static func _tr(s: String) -> String:
	if _ko.search(s) == null:
		return s
	if _raw.has(s):
		return _raw[s]
	var nums := []
	var c := ""
	var at := 0
	for m in _num.search_all(s):
		c += s.substr(at, m.get_start() - at) + char(N0 + nums.size())
		nums.append(m.get_string())
		at = m.get_end()
	c += s.substr(at)
	if not _cache.has(c):
		if _cache.size() > 6000:
			_cache.clear()
		_cache[c] = _go(c)
	var out: String = _cache[c]
	for i in range(nums.size()):
		out = out.replace(char(N0 + i), nums[i])
	return out


static func _go(c: String) -> String:
	if _ko.search(c) == null:
		return c
	var core := c.strip_edges()
	if core != c:
		return c.replace(core, _go(core))
	var marks := []
	var n := ""
	for ch in c:
		if _is_num(ch):
			marks.append(ch)
			ch = char(N0)
		n += ch
	if _norm.has(n):
		return _fill(_norm[n], marks)
	if n.contains("\n") and _norm.has(n.replace("\n", " ")):   # 칸에 맞춰 두 줄로 나눈 이름: 가운데에 가까운 띄어쓰기에서 나눔
		var one := _fill(_norm[n.replace("\n", " ")], marks)
		var a := one.rfind(" ", one.length() / 2)
		var b := one.find(" ", one.length() / 2)
		var cut := b if a < 0 or b >= 0 and b + a < one.length() else a
		return one if cut < 0 else one.left(cut) + "\n" + one.substr(cut + 1)
	for tp in _tpl:
		var m: RegExMatch = tp[0].search(c)
		if m != null:
			var got := []
			for i in range(1, m.get_group_count() + 1):
				got.append(_go(m.get_string(i)))
			return _fill(tp[1], got)
	for gp: RegEx in _gaps:
		var g := gp.search(c)
		if g != null:
			return _go(c.substr(0, g.get_start())) + g.get_string() + _go(c.substr(g.get_end()))
	return _parts(c)


static func _is_num(ch: String) -> bool:
	var u := ch.unicode_at(0)
	return u >= N0 and u < N0 + 256


static func _parts(c: String) -> String:   # 이어 붙인 글: 아는 낱말을 긴 것부터 바꿈
	var out := ""
	var i := 0
	var was := false   # 바로 앞이 바꾼 낱말
	while i < c.length():
		var hit := ""
		var to := ""
		if i > 0 and _is_num(c[i - 1]):
			for u: String in UNIT:
				if u.length() > hit.length() and c.substr(i, u.length()) == u and (i + u.length() >= c.length() or _ko.search(c[i + u.length()]) == null):
					hit = u
					to = UNIT[u]
		if hit == "":
			for w: Array in _words.get(c[i], []):
				if c.substr(i, w[0].length()) == w[0]:
					hit = w[0]
					to = (" " if was else "") + w[1]
					break
		was = hit != ""
		if hit == "":
			if _ko.search(c[i]) != null:
				miss[c] = 1
			out += c[i]
			i += 1
		else:
			out += to
			i += hit.length()
	return out


static func _fill(v: Array, got: Array) -> String:
	var out := ""
	for p in v:
		out += p if p is String else got[p] if p < got.size() else ""
	return out


static func _load() -> void:
	if not _raw.is_empty():
		return
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lang_en.json"))
	var spec := RegEx.create_from_string("%%|%(\\d)\\$|%[+]?[.\\d]*[sdf]|\\d[\\d,]*(?:\\.\\d+)?")
	for k: String in d:
		var v: String = d[k]
		var pat := "^"
		var norm := ""
		var specs := []   # 값의 %s 가 가리킬 자리
		var lits := {}   # 열쇠에 적힌 숫자 → 자리
		var cnt := 0
		var free := false
		var at := 0
		for m in spec.search_all(k):
			var lit := k.substr(at, m.get_start() - at)
			at = m.get_end()
			var q := m.get_string()
			pat += _esc(lit)
			norm += lit
			if q == "%%":
				pat += "%"
				norm += "%"
				continue
			if q.ends_with("s") and not k.substr(at, 1) in ["장", "회", "분", "초"]:   # "%s장" 의 %s 는 늘 숫자
				free = true
				pat += "((?:(?! {2}| · ).)+?)"   # 따로 노는 글까지 삼키지 않게
			else:
				pat += "([\\x{E000}-\\x{E0FF}])"
			norm += char(N0)
			if q.begins_with("%"):
				specs.append(cnt)
			else:
				lits[q] = cnt
			cnt += 1
		pat += _esc(k.substr(at)) + "$"
		norm += k.substr(at)
		var out := []
		var nth := 0
		at = 0
		for m in spec.search_all(v):
			out.append(v.substr(at, m.get_start() - at))
			at = m.get_end()
			var q := m.get_string()
			if q == "%%":
				out.append("%")
			elif q.begins_with("%"):
				var ix := int(m.get_string(1)) - 1 if m.get_string(1) != "" else nth
				nth += 1
				out.append(specs[ix] if ix < specs.size() else "")
			else:
				out.append(lits[q] if lits.has(q) else q)
		out.append(v.substr(at))
		_raw[k] = v
		if free:
			_tpl.append([RegEx.create_from_string(pat), out, k.length() - 2 * specs.size()])
		if lits.is_empty() or not _norm.has(norm):   # "%d단계" 가 "30단계" 보다 먼저
			_norm[norm] = out
		if cnt == 0 and _ko.search(k) != null:
			if not _words.has(k[0]):
				_words[k[0]] = []
			_words[k[0]].append([k, v])
	_tpl.sort_custom(func(a, b): return a[2] > b[2])
	for w in _words:
		_words[w].sort_custom(func(a, b): return a[0].length() > b[0].length())


static func _esc(s: String) -> String:
	for ch in "\\.^$|()[]{}*+?":
		s = s.replace(ch, "\\" + ch)
	return s
