# core/names: KNAMES.person's twin (10-names-core.js), on krand.gd. It reads the records from names.json (written by
# core/names/export.js from the 20- and 3x- fragments) and draws the same name for the same (world, culture, id, opt) as the page.
# golden-names.json holds the vectors both are tested against (test-names.js writes them, knames_test.gd checks them).
#   var K := KNames.new(json_dict)             the parsed names.json
#   K.person("izani", 1, "izani:3", {"rank": "noble"}) -> {name, typed, key, given, gloss, sex, rank, pattern}
extends RefCounted

const KRand := preload("krand.gd")

var cultures: Dictionary = {}
var keymap: Dictionary = {}     # each letter's search-key form (JS's NFD strip, computed by export.js: GDScript has no normalisation)
var for_culture: Dictionary = {}   # KNAMES.FOR_CULTURE (36-names-for.js): a kit's, faction's or actor's culture id -> a record id
var for_people: Dictionary = {}    # KNAMES.FOR_PEOPLE: a peoples.json id -> a record id
var mix: Dictionary = {}           # KNAMES.MIX: a mixed people's id -> [[record id, weight]]
var _re_elide: RegEx = null
var _re_nonaz: RegEx = null
var _re_ws: RegEx = null
var _re_quoted: RegEx = null
var _re_plus: RegEx = null
var _re_tok: RegEx = null
var _re_op: RegEx = null
var _mutate_keys_cache: Dictionary = {}
var _typed_keys_cache: Dictionary = {}


func _init(data: Dictionary) -> void:
	cultures = data.get("cultures", {})
	keymap = data.get("keymap", {})
	for_culture = data.get("forCulture", {})
	for_people = data.get("forPeople", {})
	mix = data.get("mix", {})
	_re_elide = RegEx.create_from_string("(?i)[aeiouy]$")
	_re_nonaz = RegEx.create_from_string("[^a-z ]+")
	_re_ws = RegEx.create_from_string("\\s+")
	_re_quoted = RegEx.create_from_string("'[^']*'|[^\\s']+")
	_re_plus = RegEx.create_from_string("(.)\\+")
	_re_tok = RegEx.create_from_string("(?:[+\\-]?'[^']*'|\\S+)")
	_re_op = RegEx.create_from_string("^(.*?):([a-z]+)$")


# KNAMES.forCulture's twin: a record's own id, then the culture table, then the people table; `yuni-court` falls back to `yuni`.
# "" when nothing maps (the Ancients' buildings, generic, scrap): the person goes unnamed.
func naming_culture(id: String) -> String:
	if id == "":
		return ""
	id = id.to_lower()
	if cultures.has(id):
		return id
	if for_culture.has(id) and cultures.has(for_culture[id]):
		return for_culture[id]
	if for_people.has(id):
		return for_people[id]
	var stem := id.get_slice("-", 0).get_slice("_", 0)
	if stem != id:
		return naming_culture(stem)
	return ""


# KNAMES.cultureFor's twin: a mixed people (names.json "mix": pirates, Mantis) draws its record per person by a hash of the id and the
# person's stable id; any other id is naming_culture's.
func culture_for(id: String, person_id: String) -> String:
	var lid := id.to_lower()
	if person_id == "" or not mix.has(lid):
		return naming_culture(id)
	var m: Array = mix[lid]
	var tot := 0.0
	for e in m:
		tot += float(e[1])
	var r := float(id_hash("mix:" + lid + ":" + person_id) % 1000000) / 1000000.0 * tot
	for e in m:
		r -= float(e[1])
		if r < 0.0:
			return String(e[0])
	return String(m[m.size() - 1][0])


static func id_hash(s: String) -> int:
	var h := 0x811c9dc5
	for i in s.length():
		h ^= s.unicode_at(i)
		h = KRand.imul(h, 0x01000193)
	return h & 0xFFFFFFFF


# the no-repeat key of a part's form: JS's String(form).toLowerCase(), where a harmony pair [back, front] reads "back,front"
static func _ukey(f) -> String:
	if f is Array:
		return ",".join(PackedStringArray(f)).to_lower()
	return String(f).to_lower()


static func _cap(w: String) -> String:
	return w.substr(0, 1).to_upper() + w.substr(1) if w != "" else w


func _mutate(w: String, rec: Dictionary) -> String:
	var t: Dictionary = rec.get("mutate", {})
	if t.is_empty():
		return w
	var rid: int = id_hash(str(t.keys()))
	var keys: Array = _mutate_keys_cache.get(rid, [])
	if keys.is_empty():
		keys = t.keys()
		keys.sort_custom(func(a, b): return a.length() > b.length())
		_mutate_keys_cache[rid] = keys
	var lw := w.to_lower()
	for k in keys:
		if k == "V":
			if lw != "" and "aeiouwy".contains(lw.substr(0, 1)):
				return _cap(t["V"] + lw)
			continue
		if lw.begins_with(k):
			return _cap(t[k] + lw.substr(k.length()))
	return w


func _op(op: String, w: String, rec: Dictionary) -> String:
	match op:
		"cap": return _cap(w)
		"lower": return w.to_lower()
		"mutate": return _mutate(w, rec)
		"elide":
			return _re_elide.sub(w, "")
		"def":
			if w == "" or "aeiouyëAEIOUYË".contains(w.substr(w.length() - 1)):
				return w
			if w.ends_with("ër"):
				return w.substr(0, w.length() - 2) + "ri"
			return w + ("u" if "kgh".contains(w.substr(w.length() - 1)) else "i")
	return w


func vclass(w: String, rec: Dictionary) -> String:
	if not rec.has("harmony"):
		return "b"
	var h: Dictionary = rec["harmony"]
	for i in range(w.length() - 1, -1, -1):
		var c := w.substr(i, 1).to_lower()
		if String(h["front"]).contains(c):
			return "f"
		if String(h["back"]).contains(c):
			return "b"
	return h.get("none", "b")


func typed(w: String, rec: Dictionary) -> String:
	if not rec.has("typed"):
		return w
	var t: Dictionary = rec["typed"]
	var tid := id_hash(str(t.keys()))
	var keys: Array = _typed_keys_cache.get(tid, [])
	if keys.is_empty():
		keys = t.keys()
		keys.sort_custom(func(a, b): return a.length() > b.length())
		_typed_keys_cache[tid] = keys
	var out := ""
	var i := 0
	while i < w.length():
		var hit := ""
		var seg := ""
		for k in keys:
			seg = w.substr(i, k.length())
			if seg == k or seg.to_lower() == k:
				hit = k
				break
		if hit == "":
			out += w.substr(i, 1)
			i += 1
			continue
		var r: String = t[hit]
		if seg != hit and seg.substr(0, 1) != seg.substr(0, 1).to_lower() and r != "":
			r = r.substr(0, 1).to_upper() + r.substr(1)
		out += r
		i += hit.length()
	return out


func key(w: String) -> String:
	var s := ""
	for i in w.length():
		var c := w.substr(i, 1)
		if "ʻʼ'’-".contains(c):
			continue
		s += keymap[c] if keymap.has(c) else c.to_lower()
	s = _re_nonaz.sub(s, " ", true)
	return _re_ws.sub(s, " ", true).strip_edges()


func person(culture: String, world: int, id: String, opt: Dictionary = {}) -> Dictionary:
	if not cultures.has(culture):
		return {}
	var rec: Dictionary = cultures[culture]
	var seed := KRand.hash_ints(KRand.child(KRand.child(world & 0xFFFFFFFF, "names"), culture), [id_hash(id)])
	var s := KRand.Stream.new(seed)
	var sex = opt.get("sex", null)
	if sex == null or sex == "":
		sex = null if rec.get("gendered", true) == false else ("f" if s.next() < 0.5 else "m")
	var rank: String = opt.get("rank", "common")
	var pats: Array = []
	for p in rec["patterns"]:
		if p.get("rank", "") == rank and (p.get("sex", "") == "" or p.get("sex") == sex):
			pats.append(p)
	if pats.is_empty():
		for p in rec["patterns"]:
			if p.get("rank", "") == "" and (p.get("sex", "") == "" or p.get("sex") == sex):
				pats.append(p)
	var tot := 0.0
	for p in pats:
		tot += float(p.get("w", 1))
	var r := s.next() * tot
	var pat: Dictionary = pats[pats.size() - 1]
	for p in pats:
		r -= float(p.get("w", 1))
		if r < 0:
			pat = p
			break
	var parts: Array = []
	var used := {}
	# ini: prefer parts whose search key starts with it (the ~ mark: alliteration), after the op aop; "" = no preference
	var draw := func(slot: String, want, ini: String, aop: String) -> Array:
		var L: Array = []
		for e in rec["lists"].get(slot, []):
			var es: String = e[2] if e.size() > 2 and e[2] is String else ""
			if es == "" or want == null or es == want:
				L.append(e)
		if ini != "":
			var L2: Array = []
			for e in L:
				var f0: String = String(e[0]) if aop == "" or aop == "elide" else _op(aop, String(e[0]), rec)
				if key(f0).substr(0, 1) == ini:
					L2.append(e)
			if not L2.is_empty():
				L = L2
		if L.is_empty():
			return ["?" + slot, "(no list " + slot + ")"]
		var i0: int = floori(s.next() * L.size()) % L.size()
		var e: Array = L[i0]
		var k := 0
		while k < L.size() and used.has(_ukey(L[(i0 + k) % L.size()][0])):
			e = L[(i0 + k + 1) % L.size()]
			k += 1
		used[_ukey(e[0])] = true
		return e
	var src := ""
	var last := 0
	var p_str: String = pat["p"]
	for m in _re_quoted.search_all(p_str):
		src += p_str.substr(last, m.get_start() - last)
		var t := m.get_string()
		src += t if t.begins_with("'") else _re_plus.sub(t, "$1 +", true)
		last = m.get_end()
	src += p_str.substr(last)
	var out := ""
	var tout := ""
	var kin: Dictionary = opt.get("kin", {})
	var rkin: Dictionary = rec.get("kin", {})
	var sexed: Array = rec.get("sexed", [])
	for m in _re_tok.search_all(src):
		var tok := m.get_string()
		var glue := " "
		if tok.begins_with("+"):
			glue = ""
			tok = tok.substr(1)
		elif tok.begins_with("-"):
			glue = "-"
			tok = tok.substr(1)
		var allit := false
		if tok.begins_with("~"):
			allit = true
			tok = tok.substr(1)
		var op := ""
		var om := _re_op.search(tok)
		if om and not tok.begins_with("'"):
			tok = om.get_string(1)
			op = om.get_string(2)
		var form := ""
		var gloss = null
		var slot := tok
		var extra = null
		if tok.begins_with("'"):
			form = tok.substr(1, tok.length() - 2)
			slot = "text"
		elif tok.begins_with("="):
			var who := tok.substr(1)
			if kin.has(who):
				var kv = kin[who]
				form = kv if kv is String else String(kv.get("given", kv.get("name", "")))
				gloss = who + "'s name"
			else:
				var want = "f" if who == "mother" else ("m" if who == "father" else null)
				var e: Array = draw.call(String(rkin.get(who, "given")), want, "", "")
				form = e[0]
				gloss = who + ": " + String(e[1])
		elif tok.begins_with("@"):
			slot = tok.substr(1)
			var pv = null
			for q in range(parts.size() - 1, -1, -1):
				if parts[q]["slot"] == slot:
					pv = parts[q]
					break
			if pv != null and pv["extra"] != null:
				form = pv["extra"][0]
				gloss = pv["extra"][1]
			else:
				form = "?" + slot
				gloss = "(no " + slot + " drawn)"
		elif tok.begins_with("^"):
			slot = tok.substr(1)
			var hp: Array = draw.call(slot, null, "", "")
			var prev: String = parts[parts.size() - 1]["form"] if parts.size() > 0 else ""
			form = hp[0][1] if vclass(prev, rec) == "f" else hp[0][0]
			gloss = hp[1]
		else:
			var want2 = sex if (tok == rec.get("givenSlot", "") or sexed.has(tok)) else null
			var ini := ""
			if allit and parts.size() > 0:
				ini = key(String(parts[0]["form"])).substr(0, 1)
			var d: Array = draw.call(tok, want2, ini, op)
			form = d[0]
			gloss = d[1]
			extra = d[3] if d.size() > 3 and d[3] is Array else null
		if op != "":
			form = _op(op, form, rec)
		var plain: bool = slot == "text" or tok.begins_with("@") or Array(rec.get("plain", [])).has(slot)
		tout += (glue if out != "" else "") + (form if plain else typed(form, rec))
		out += (glue if out != "" else "") + form
		parts.append({"slot": slot, "form": form, "gloss": gloss, "extra": extra, "glue": glue if parts.size() > 0 else ""})
	var glosses: Array = []
	for pp in parts:
		if pp["gloss"] != null and String(pp["gloss"]) != "":
			glosses.append(String(pp["gloss"]))
	# the given name: the givenSlot part (else the first) with the parts glued straight onto it (10-names-core.js)
	var gi := 0
	for q in parts.size():
		if rec.get("givenSlot", "") != "" and parts[q]["slot"] == rec["givenSlot"]:
			gi = q
			break
	var given: String = parts[gi]["form"] if parts.size() > 0 else ""
	var q2 := gi + 1
	while q2 < parts.size() and parts[q2]["glue"] == "":
		given += parts[q2]["form"]
		q2 += 1
	return {"name": out, "typed": tout, "key": key(tout), "given": given,
		"gloss": " + ".join(glosses), "sex": sex, "rank": rank, "pattern": pat.get("note", pat["p"])}
