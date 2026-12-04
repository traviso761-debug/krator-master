# core/audio's soundscapes in GDScript: the twin of KSOUNDSCAPE (24-core-audio-soundscape.js; core/audio/PLAN.md step A7).
# Same records (core/audio/data/soundscapes.json), same blend and the same seeded calls: every draw is
# KRand.hash(seed, 0x5055, call index, salt). kaudio_test.gd checks it against golden-audio.json. Plain data.
#   KSoundscape.clean(rec) / clean_track(t) / validate(s, clips)
#   KSoundscape.eval_hour(curve, hour)  eval_weather(curves, {rain, wind, fog})
#   KSoundscape.blend({key: soundscape}, {key: weight}, hour, atmos) -> {hour, atmos, activeBiomes, tracks: [...]}
#   KSoundscape.next_call(track, last_time, seed, call_index) -> {time, skip, pitch, vol, pan}
extends RefCounted

const KRand := preload("krand.gd")
const J := preload("kaudio_js.gd")


static func clean_track(t: Variant) -> Dictionary:
	var td: Dictionary = t if t is Dictionary else {}
	var wc: Variant = td.get("weatherCurve")
	return {
		"id": J.str_of(td, "id", "", 80), "name": J.str_of(td, "name", "", 80), "clip": J.str_of(td, "clip", "", 80),
		"mode": "bed" if td.get("mode") == "bed" else "events",
		"vol": J.num_of(td, "vol", 0, 2, 0.8), "pan": J.num_of(td, "pan", -1, 1, 0), "speed": J.num_of(td, "speed", 0.25, 2, 1),
		"pitch": J.num_of(td, "pitch", -24, 24, 0), "loopXf": J.num_of(td, "loopXf", 0, 10, 0), "reverse": bool(td.get("reverse", false)),
		"start": J.num_of(td, "start", 0, 7200, 0), "end": J.num_of(td, "end", 0, 7200, 0),
		"fadeIn": J.num_of(td, "fadeIn", 0, 30, 0.05), "fadeOut": J.num_of(td, "fadeOut", 0, 30, 0.05),
		"first": J.num_of(td, "first", 0, 300, 1), "every": J.num_of(td, "every", 0.5, 300, 8), "jitter": J.num_of(td, "jitter", 0, 150, 3),
		"chance": J.num_of(td, "chance", 0, 1, 1), "maxLen": J.num_of(td, "maxLen", 0, 600, 0),
		"rPitch": J.num_of(td, "rPitch", 0, 12, 0), "rVol": J.num_of(td, "rVol", 0, 1, 0), "rPan": J.num_of(td, "rPan", 0, 1, 0),
		"biome": J.str_of(td, "biome", "", 80).to_lower(),
		"hourCurve": (td["hourCurve"] as Array).duplicate(true) if td.get("hourCurve") is Array else null,
		"weatherCurve": (wc as Dictionary).duplicate(true) if wc is Dictionary else null,
	}


static func clean(s: Variant) -> Dictionary:
	var sd: Dictionary = s if s is Dictionary else {}
	var out := {"id": J.str_of(sd, "id", "", 80).to_lower(), "name": J.str_of(sd, "name", "", 80),
		"biome": J.str_of(sd, "biome", "", 80).to_lower(), "space": J.num_of(sd, "space", 0.5, 6, 2.5), "tracks": []}
	if sd.get("tracks") is Array:
		for t: Variant in sd["tracks"]:
			out["tracks"].append(clean_track(t))
	return out


static func validate(s: Dictionary, clips: Dictionary) -> Array:
	var errs := []
	if String(s["id"]) == "":
		errs.append("id: missing soundscape id")
	if (s["tracks"] as Array).is_empty():
		errs.append("tracks: soundscape must have at least one track")
	var i := 0
	for t: Dictionary in s["tracks"]:
		i += 1
		if String(t["clip"]) == "":
			errs.append("track %d: missing clip id" % i)
		elif not clips.is_empty() and not clips.get(t["clip"]):
			errs.append("track %d: clip \"%s\" not found in catalogue" % [i, t["clip"]])
	return errs


static func eval_hour(curve: Variant, hour: float) -> float:
	return J.eval_curve(curve, hour, 24.0)


static func eval_weather(curves: Variant, atmos: Variant) -> float:
	return J.eval_weather(curves, atmos)


static func blend(map: Dictionary, weights: Dictionary, hour: Variant, atmos: Variant) -> Dictionary:
	var h := J.num(hour, 0, 24, 12) if hour != null else 12.0
	var a: Dictionary = atmos if atmos is Dictionary else {}
	var active := []
	for b: String in map:
		if J.plus(weights.get(b, 0)) > 0.001:
			active.append(b)
	var total := 0.0
	for b: String in active:
		total += float(weights[b])
	if total <= 0.0:
		total = 1.0
	var tracks := []
	for b: String in active:
		var s: Variant = map[b]
		if not s:
			continue
		var bw := float(weights.get(b, 0)) / total
		for t: Dictionary in (s as Dictionary).get("tracks", []):
			var hw := eval_hour(t.get("hourCurve"), h)
			var ww := eval_weather(t.get("weatherCurve"), a)
			var eff := bw * hw * ww
			if eff > 0.001:
				tracks.append({"biome": b, "track": t, "effectiveGain": float(t["vol"]) * eff,
					"effectiveChance": clampf(float(t["chance"]) * eff, 0.0, 1.0), "hourWeight": hw, "weatherWeight": ww, "biomeWeight": bw})
	return {"hour": h, "atmos": a, "activeBiomes": active, "tracks": tracks}


static func next_call(t: Dictionary, last_time: float, sd: int, call_index: int) -> Dictionary:
	sd &= KRand.M32
	call_index &= KRand.M32
	var u0 := KRand.unit(KRand.hash_ints(sd, [0x5055, call_index, 1]))
	var u1 := KRand.unit(KRand.hash_ints(sd, [0x5055, call_index, 2]))
	var u2 := KRand.unit(KRand.hash_ints(sd, [0x5055, call_index, 3]))
	var u3 := KRand.unit(KRand.hash_ints(sd, [0x5055, call_index, 4]))
	var chance := float(t["chance"]) if t.get("chance") != null else 1.0
	var interval := maxf(0.1, float(t["every"]) + (u1 - 0.5) * 2.0 * float(t["jitter"]))
	var time := float(t["first"]) if last_time < 0.0 else last_time + interval
	return {
		"time": J.round_js(time * 1000.0) / 1000.0,
		"skip": u0 > chance,
		"pitch": clampf(float(t["pitch"]) + (u2 - 0.5) * 2.0 * float(t.get("rPitch", 0.0)), -24.0, 24.0),
		"vol": clampf(float(t["vol"]) * (1.0 + (u3 - 0.5) * 2.0 * float(t.get("rVol", 0.0))), 0.0, 2.0),
		"pan": clampf(float(t["pan"]) + (u0 - 0.5) * 2.0 * float(t.get("rPan", 0.0)), -1.0, 1.0),
	}
