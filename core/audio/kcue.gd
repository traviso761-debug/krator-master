# core/audio's cue picker in GDScript: the twin of KCUE (22-core-audio-cues.js; core/audio/PLAN.md step A7). Same records
# (a cue as the Audio Lab saves it, or combat-cues.json), same picks, bit for bit: every draw is
# KRand.hash(seed, idHash(cue.id), play number, salt). kaudio_test.gd checks it against golden-audio.json, which
# core/audio/export-godot.js writes from the JS. Plain data: no AudioServer, no nodes; a host plays what fire() returns.
#   KCue.clean(rec) -> cue            every field present and in range
#   KCue.validate(cue, clips) -> []   problems ([] when usable); clips: catalogue records by id
#   KCue.state() -> {n, recent, last, voices}
#   KCue.fire(cue, st, t, seed) -> {variant, clip, start, end, fx, pitch (semitones), gain (linear)} or {} (cooling, capped)
#   KCue.done(st)                     a voice ended
#   KCue.falloff(cue, dist) -> gain
extends RefCounted

const KRand := preload("krand.gd")
const J := preload("kaudio_js.gd")

const BUSES := ["sfx", "ui", "amb", "voice", "music"]
const FX := {"vol": [0, 1.5], "pan": [-1, 1], "speed": [0.25, 2], "pitch": [-24, 24], "lowcut": [20, 5000], "highcut": [200, 20000],
	"q": [0, 20], "grit": [0, 1], "verb": [0, 1], "fadeIn": [0, 30], "fadeOut": [0, 30]}


static func _pair(a: Variant, lo: float, hi: float, d: Array) -> Array:
	var arr: Array = a if a is Array else d
	var x := J.num(arr[0] if arr.size() > 0 else null, lo, hi, d[0]) if arr.size() > 0 else float(d[0])
	var y := J.num(arr[1] if arr.size() > 1 else null, lo, hi, d[1]) if arr.size() > 1 else float(d[1])
	return [x, y] if x <= y else [y, x]


static func _clean_fx(f: Variant) -> Dictionary:
	var o := {}
	var fd: Dictionary = f if f is Dictionary else {}
	for k: String in FX:
		if fd.get(k) != null:
			var x := J.plus(fd[k])
			if not is_nan(x) and not is_inf(x):
				o[k] = J.num(fd[k], FX[k][0], FX[k][1], 0.0)
	if fd.get("reverse"):
		o["reverse"] = true
	return o


static func clean(r: Variant) -> Dictionary:
	var rd: Dictionary = r if r is Dictionary else {}
	var dist: Dictionary = rd.get("distance") if rd.get("distance") is Dictionary else {}
	var bus := String(rd.get("bus", "")) if rd.get("bus") is String else ""
	var c := {
		"id": J.str_of(rd, "id", "", 80).to_lower(),
		"name": J.str_of(rd, "name", "", 80),
		"category": J.str_of(rd, "category", "sfx.combat", 40),
		"bus": bus if BUSES.has(bus) else "sfx",
		"variants": [],
		"pitch": _pair(rd.get("pitch"), -12.0, 12.0, [-1.0, 1.0]),
		"gainDb": _pair(rd.get("gainDb"), -24.0, 6.0, [-2.0, 0.0]),
		"noRepeat": J.round_js(J.num_of(rd, "noRepeat", 0.0, 8.0, 1.0)),
		"cooldown": J.num_of(rd, "cooldown", 0.0, 10.0, 0.0),
		"maxVoices": J.round_js(J.num_of(rd, "maxVoices", 1.0, 32.0, 4.0)),
		"priority": J.round_js(J.num_of(rd, "priority", 0.0, 10.0, 5.0)),
		"distance": {"min": J.num_of(dist, "min", 0.1, 100.0, 2.0), "max": J.num_of(dist, "max", 1.0, 500.0, 40.0)},
		"notes": J.str_of(rd, "notes", "", 1000),
	}
	if float(c["distance"]["max"]) <= float(c["distance"]["min"]):
		c["distance"]["max"] = float(c["distance"]["min"]) + 1.0
	var raw: Array = rd.get("variants") if rd.get("variants") is Array else []
	for i in mini(raw.size(), 32):
		var v: Dictionary = raw[i] if raw[i] is Dictionary else {}
		var s := J.num_of(v, "start", 0.0, 7200.0, 0.0)
		var e := J.num_of(v, "end", 0.0, 7200.0, 0.0)
		c["variants"].append({"clip": J.str_of(v, "clip", "", 80), "start": s, "end": e if e > s else 0.0,
			"weight": J.num_of(v, "weight", 0.1, 10.0, 1.0), "fx": _clean_fx(v.get("fx")), "name": J.str_of(v, "name", "", 80)})
	return c


static func validate(c: Dictionary, clips: Dictionary) -> Array:
	var p := []
	var re := RegEx.create_from_string("^[a-z0-9]+(\\.[a-z0-9-]+)+$")
	if re.search(String(c["id"])) == null:
		p.append("id: dotted lower-case words, like sfx.combat.hit.metal")
	if (c["variants"] as Array).is_empty():
		p.append("variants: a cue needs at least one")
	var i := 0
	for v: Dictionary in c["variants"]:
		i += 1
		var k: Variant = clips.get(v["clip"])
		if not k:
			p.append("variant %d: clip %s is not in the catalogue" % [i, v["clip"]])
		elif float(v["end"]) and (k as Dictionary).get("duration") and float(v["start"]) >= float(k["duration"]):
			p.append("variant %d: starts after the clip ends" % i)
	return p


## the cue id's FNV-1a over UTF-16 code units (Math.imul), as idHash in the JS
static func id_hash(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h ^= s.unicode_at(i)
		h = KRand.imul(h, 16777619)
	return h & KRand.M32


static func state() -> Dictionary:
	return {"n": 0, "recent": [], "last": -1e9, "voices": 0}


static func fire(c: Dictionary, st: Dictionary, t: float, sd: int) -> Dictionary:
	var V: Array = c["variants"]
	var n_v := V.size()
	if n_v == 0:
		return {}
	if t - float(st["last"]) < float(c["cooldown"]):
		return {}
	if int(st["voices"]) >= int(c["maxVoices"]):
		return {}
	var h := id_hash(String(c["id"]))
	var n := int(st["n"])
	var avoid := mini(int(c["noRepeat"]), n_v - 1)
	var recent: Array = st["recent"]
	var blocked: Array = recent.slice(maxi(0, recent.size() - avoid)) if avoid > 0 else []
	var total := 0.0
	for i in n_v:
		if not blocked.has(i):
			total += float(V[i]["weight"])
	var r := KRand.unit(KRand.hash_ints(sd, [h, n, 1])) * total
	var pick := -1
	for i in n_v:
		if blocked.has(i):
			continue
		r -= float(V[i]["weight"])
		if r < 0.0:
			pick = i
			break
	if pick < 0:
		for i in range(n_v - 1, -1, -1):
			if not blocked.has(i):
				pick = i
				break
	var v: Dictionary = V[pick]
	var fx: Dictionary = v["fx"]
	var pr: Array = c["pitch"]
	var gr: Array = c["gainDb"]
	var pitch := float(pr[0]) + KRand.unit(KRand.hash_ints(sd, [h, n, 2])) * (float(pr[1]) - float(pr[0]))
	var db := float(gr[0]) + KRand.unit(KRand.hash_ints(sd, [h, n, 3])) * (float(gr[1]) - float(gr[0]))
	st["n"] = n + 1
	st["last"] = t
	st["voices"] = int(st["voices"]) + 1
	recent.append(pick)
	if recent.size() > 8:
		recent.pop_front()
	return {"variant": pick, "clip": v["clip"], "start": v["start"], "end": v["end"], "fx": fx,
		"pitch": pitch + (float(fx["pitch"]) if fx.get("pitch") else 0.0),
		"gain": pow(10.0, db / 20.0) * (float(fx["vol"]) if fx.has("vol") else 1.0)}


static func done(st: Dictionary) -> void:
	if int(st["voices"]) > 0:
		st["voices"] = int(st["voices"]) - 1


static func falloff(c: Dictionary, d: float) -> float:
	var a := float(c["distance"]["min"])
	var b := float(c["distance"]["max"])
	if not (d > a):
		return 1.0
	if d >= b:
		return 0.0
	return (a / d) * minf(1.0, (b - d) / (b - a) * 4.0)
