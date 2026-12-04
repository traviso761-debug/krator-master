# core/audio's music director in GDScript: the twin of KMUSIC (26-core-audio-music.js; core/audio/PLAN.md step A7). Same
# records (core/audio/data/music.json: pieces, combatBeats), the same pure step and the same commands: every draw is
# KRand.hash(seed, 0x4d55, step, salt). kaudio_test.gd checks a seeded day against golden-audio.json. Plain data: a host
# turns the commands (start_ambient, fade_ambient, stop_ambient, start_combat_beat, update_combat_stems, stop_combat_beat,
# duck_bus, set_snapshot) into players.
#   KMusic.clean_piece(p) / clean_stem(s) / clean_combat_beat(b) / clean_config(c)
#   KMusic.create_state(seed, config) -> state
#   KMusic.step(state, inputs, dt) -> {state, commands}     (state is not changed: a new one comes back)
#   KMusic.simulate_day(seed, pieces, beats, scenario, config) -> {timeline, finalState, stats}
extends RefCounted

const KRand := preload("krand.gd")
const J := preload("kaudio_js.gd")
const ROLES := ["pad", "melody", "texture", "percussion", "bass", "lead"]


static func next_rand(sd: int, step_index: int, salt: int) -> float:
	return KRand.unit(KRand.hash_ints(sd & KRand.M32, [0x4d55, step_index & KRand.M32, salt & KRand.M32]))


static func clean_stem(s: Variant) -> Dictionary:
	var d: Dictionary = s if s is Dictionary else {}
	var id := J.str_of(d, "id", "stem", 80)
	return {"id": id, "name": J.str_of(d, "name", J.str_of(d, "id", "", 80), 80), "clip": J.str_of(d, "clip", "", 80),
		"role": d["role"] if ROLES.has(d.get("role")) else "pad", "vol": J.num_of(d, "vol", 0, 2, 0.8), "chance": J.num_of(d, "chance", 0, 1, 1.0)}


static func clean_piece(p: Variant) -> Dictionary:
	var d: Dictionary = p if p is Dictionary else {}
	var biomes := []
	if d.get("biomes") is Array:
		for b: Variant in d["biomes"]:
			biomes.append(J.js_string(b).substr(0, 80))
	else:
		biomes.append(J.str_of(d, "biome", "hyperjungle", 100000))
	var stems := []
	if d.get("stems") is Array:
		for s: Variant in d["stems"]:
			stems.append(clean_stem(s))
	return {"id": J.str_of(d, "id", "", 80), "name": J.str_of(d, "name", J.str_of(d, "id", "", 80), 80),
		"biome": J.str_of(d, "biome", "hyperjungle", 80), "biomes": biomes, "stems": stems,
		"dur": J.num_of(d, "dur", 10, 300, 60), "fadeIn": J.num_of(d, "fadeIn", 0.5, 15, 4.0), "fadeOut": J.num_of(d, "fadeOut", 0.5, 15, 3.0),
		"hourWeight": d["hourWeight"] if d.get("hourWeight") is Array else null,
		"weatherWeight": d["weatherWeight"] if d.get("weatherWeight") is Dictionary else null,
		"isArrivalStinger": bool(d.get("isArrivalStinger", false)),
		"tags": (d["tags"] as Array).duplicate() if d.get("tags") is Array else []}


static func clean_combat_beat(b: Variant) -> Dictionary:
	var d: Dictionary = b if b is Dictionary else {}
	var st: Dictionary = d.get("stems") if d.get("stems") is Dictionary else {}
	return {"id": J.str_of(d, "id", "", 80), "name": J.str_of(d, "name", J.str_of(d, "id", "", 80), 80),
		"biome": J.str_of(d, "biome", "hyperjungle", 80), "bpm": J.num_of(d, "bpm", 60, 200, 120), "barLen": J.num_of(d, "barLen", 1, 8, 4),
		"stems": {"percussion": J.str_of(st, "percussion", "", 80), "bass": J.str_of(st, "bass", "", 80), "lead": J.str_of(st, "lead", "", 80)},
		"tailClip": J.str_of(d, "tailClip", "", 80), "holdTime": J.num_of(d, "holdTime", 1, 20, 5.0)}


static func clean_config(c: Variant) -> Dictionary:
	var d: Dictionary = c if c is Dictionary else {}
	return {"minSilence": J.num_of(d, "minSilence", 10, 3600, 180), "maxSilence": J.num_of(d, "maxSilence", 30, 7200, 600),
		"arrivalChance": J.num_of(d, "arrivalChance", 0, 1, 0.5), "arrivalCooldown": J.num_of(d, "arrivalCooldown", 10, 1800, 180),
		"noRepeatMemory": J.num_of(d, "noRepeatMemory", 1, 10, 3), "ambienceDuckAmbient": J.num_of(d, "ambienceDuckAmbient", 0, 1, 0.60),
		"ambienceDuckCombat": J.num_of(d, "ambienceDuckCombat", 0, 1, 0.50)}


static func create_state(sd: int, config: Variant = null) -> Dictionary:
	sd &= KRand.M32
	if sd == 0:
		sd = 12345
	var cfg := clean_config(config)
	return {"seed": sd, "stepCount": 0, "time": 0.0, "config": cfg,
		"silenceTimer": float(cfg["minSilence"]) + next_rand(sd, 0, 1) * (float(cfg["maxSilence"]) - float(cfg["minSilence"])),
		"activeAmbient": null, "recentPieces": [],
		"combat": {"active": false, "intensity": 0, "currentBeatId": null, "activeStems": [], "holdTimer": 0.0},
		"lastRegion": null, "arrivalCooldownTimer": 0.0, "indoors": false, "busDuck": 1.0}


static func piece_score(p: Dictionary, biomes: Variant, hour: float, weather: Variant) -> float:
	var bw := 0.0
	if biomes is String:
		bw = 1.0 if (p["biomes"] as Array).has(biomes) else 0.0
	elif biomes is Dictionary:
		for k: String in biomes:
			if (p["biomes"] as Array).has(k):
				var x := J.plus(biomes[k])
				bw = maxf(bw, 0.0 if is_nan(x) or x == 0.0 else x)
	else:
		bw = 1.0
	if bw <= 0.001:
		return 0.0
	var hw := J.eval_curve(p["hourWeight"], hour, 24.0) if p.get("hourWeight") else 1.0
	var ww := J.eval_weather(p["weatherWeight"], weather) if p.get("weatherWeight") else 1.0
	return bw * hw * ww


static func _stem_list(beat: Variant, roles: Array) -> Array:
	var out := []
	for role: String in roles:
		out.append({"role": role, "clip": beat["stems"][role] if beat != null and beat.get("stems") else ""})
	return out


static func step(state: Dictionary, inputs: Variant, dt: float) -> Dictionary:
	var inp: Dictionary = inputs if inputs is Dictionary else {}
	dt = maxf(0.0, dt) if not is_nan(dt) else 0.0
	var s := {"seed": state["seed"], "stepCount": int(state["stepCount"]) + 1, "time": float(state["time"]) + dt, "config": state["config"],
		"silenceTimer": state["silenceTimer"],
		"activeAmbient": (state["activeAmbient"] as Dictionary).duplicate() if state["activeAmbient"] != null else null,
		"recentPieces": (state["recentPieces"] as Array).duplicate(),
		"combat": {"active": state["combat"]["active"], "intensity": state["combat"]["intensity"], "currentBeatId": state["combat"]["currentBeatId"],
			"activeStems": (state["combat"]["activeStems"] as Array).duplicate(), "holdTimer": state["combat"]["holdTimer"]},
		"lastRegion": state["lastRegion"], "arrivalCooldownTimer": maxf(0.0, float(state["arrivalCooldownTimer"]) - dt),
		"indoors": state["indoors"], "busDuck": state["busDuck"]}
	var cfg: Dictionary = s["config"]
	var cb: Dictionary = s["combat"]
	var commands := []
	var pieces: Array = inp.get("pieces") if inp.get("pieces") is Array else []
	var beats: Variant = inp.get("combatBeats") if inp.get("combatBeats") else {}
	var ci_raw := J.plus(inp.get("combatIntensity"))
	var intensity := int(clampf(J.round_js(0.0 if is_nan(ci_raw) else ci_raw), 0.0, 2.0))
	var biomes: Variant = inp.get("biomes") if inp.get("biomes") else "hyperjungle"
	var hour := J.num_of(inp, "hour", 0, 24, 12)
	var weather: Variant = inp.get("weather") if inp.get("weather") else {"rain": 0, "wind": 0.5, "fog": 0}
	var frequency := clampf(J.num_of(inp, "frequency", 0.1, 4.0, 1.0), 0.1, 4.0)
	var region: Variant = J.js_string(inp["region"]) if inp.get("region") else null
	var is_indoors := bool(inp.get("indoors", false))

	if is_indoors != bool(s["indoors"]):
		s["indoors"] = is_indoors
		commands.append({"type": "set_snapshot", "snapshot": "indoors" if is_indoors else "default", "fadeTime": 1.5})

	var primary: String = biomes if biomes is String else ((biomes as Dictionary).keys()[0] if not (biomes as Dictionary).is_empty() else "hyperjungle")
	var beat: Variant = null
	if beats is Array:
		for b: Dictionary in beats:
			if b.get("biome") == primary:
				beat = b
				break
		if beat == null and not (beats as Array).is_empty():
			beat = beats[0]
	elif beats is Dictionary:
		beat = beats.get(primary)
		if beat == null and not (beats as Dictionary).is_empty():
			beat = beats[(beats as Dictionary).keys()[0]]

	if intensity > 0:
		if s["activeAmbient"] != null:
			commands.append({"type": "fade_ambient", "pieceId": s["activeAmbient"]["pieceId"], "fadeOut": 1.0})
			s["activeAmbient"] = null
		var target := []
		if intensity >= 1:
			target.append("percussion")
		if intensity >= 2:
			target.append_array(["bass", "lead"])
		if not cb["active"]:
			cb["active"] = true
			cb["intensity"] = intensity
			cb["currentBeatId"] = beat["id"] if beat != null else "combat.default"
			cb["activeStems"] = target
			cb["holdTimer"] = 0.0
			commands.append({"type": "start_combat_beat", "beatId": cb["currentBeatId"], "intensity": intensity,
				"stems": _stem_list(beat, target), "bpm": beat["bpm"] if beat != null else 120.0})
			s["busDuck"] = cfg["ambienceDuckCombat"]
			commands.append({"type": "duck_bus", "bus": "ambience", "targetGain": s["busDuck"], "fadeTime": 0.5})
		elif int(cb["intensity"]) != intensity:
			var add := []
			for x: String in target:
				if not (cb["activeStems"] as Array).has(x):
					add.append(x)
			var rem := []
			for x: String in cb["activeStems"]:
				if not target.has(x):
					rem.append(x)
			cb["intensity"] = intensity
			cb["activeStems"] = target
			cb["holdTimer"] = 0.0
			commands.append({"type": "update_combat_stems", "beatId": cb["currentBeatId"], "intensity": intensity,
				"addStems": _stem_list(beat, add), "removeStems": rem})
	elif cb["active"]:
		if float(cb["holdTimer"]) <= 0.0:
			cb["holdTimer"] = beat["holdTime"] if beat != null else 4.0
		else:
			cb["holdTimer"] = float(cb["holdTimer"]) - dt
			if float(cb["holdTimer"]) <= 0.0:
				commands.append({"type": "stop_combat_beat", "beatId": cb["currentBeatId"], "tailClip": beat["tailClip"] if beat != null else null, "fadeOut": 2.0})
				cb["active"] = false
				cb["intensity"] = 0
				cb["currentBeatId"] = null
				cb["activeStems"] = []
				cb["holdTimer"] = 0.0
				s["busDuck"] = 1.0
				commands.append({"type": "duck_bus", "bus": "ambience", "targetGain": 1.0, "fadeTime": 2.0})
				s["silenceTimer"] = maxf(float(s["silenceTimer"]), (float(cfg["minSilence"]) * 0.5) / frequency)

	if not cb["active"]:
		if s["activeAmbient"] != null:
			var aa: Dictionary = s["activeAmbient"]
			aa["elapsed"] = float(aa["elapsed"]) + dt
			if float(aa["elapsed"]) >= float(aa["dur"]):
				commands.append({"type": "stop_ambient", "pieceId": aa["pieceId"]})
				s["activeAmbient"] = null
				s["busDuck"] = 1.0
				commands.append({"type": "duck_bus", "bus": "ambience", "targetGain": 1.0, "fadeTime": 3.0})
				var rn := next_rand(int(s["seed"]), int(s["stepCount"]), 11)
				s["silenceTimer"] = (float(cfg["minSilence"]) + rn * (float(cfg["maxSilence"]) - float(cfg["minSilence"]))) / frequency
		else:
			var trigger := false
			if region != null and s["lastRegion"] != null and region != s["lastRegion"]:
				if float(s["arrivalCooldownTimer"]) <= 0.0:
					if next_rand(int(s["seed"]), int(s["stepCount"]), 21) < float(cfg["arrivalChance"]):
						trigger = true
						s["arrivalCooldownTimer"] = cfg["arrivalCooldown"]
			s["lastRegion"] = region
			if not trigger:
				s["silenceTimer"] = float(s["silenceTimer"]) - dt
				if float(s["silenceTimer"]) <= 0.0:
					trigger = true
			if trigger and not pieces.is_empty():
				var scored := []
				for p: Dictionary in pieces:
					var sc := piece_score(p, biomes, hour, weather)
					if sc > 0.01:
						scored.append({"piece": p, "score": sc, "isRecent": (s["recentPieces"] as Array).has(p["id"])})
				var pool := []
				for x: Dictionary in scored:
					if not x["isRecent"]:
						pool.append(x)
				if pool.is_empty():
					pool = scored
				if not pool.is_empty():
					var tot := 0.0
					for x: Dictionary in pool:
						tot += float(x["score"])
					var r_pick := next_rand(int(s["seed"]), int(s["stepCount"]), 33) * tot
					var picked: Dictionary = pool[0]["piece"]
					var acc := 0.0
					for x: Dictionary in pool:
						acc += float(x["score"])
						if r_pick <= acc:
							picked = x["piece"]
							break
					var active := []
					var stems: Array = picked["stems"]
					for k in stems.size():
						var stem: Dictionary = stems[k]
						if stem["role"] == "pad" or next_rand(int(s["seed"]), int(s["stepCount"]), 100 + k) <= float(stem["chance"]):
							active.append({"id": stem["id"], "clip": stem["clip"], "role": stem["role"], "vol": stem["vol"]})
					if active.is_empty() and not stems.is_empty():
						active.append(stems[0])
					s["activeAmbient"] = {"pieceId": picked["id"], "stems": active, "elapsed": 0.0, "dur": picked["dur"],
						"fadeIn": picked["fadeIn"], "fadeOut": picked["fadeOut"]}
					var rp: Array = s["recentPieces"]
					rp.append(picked["id"])
					while rp.size() > float(cfg["noRepeatMemory"]):
						rp.pop_front()
					commands.append({"type": "start_ambient", "pieceId": picked["id"], "name": picked["name"], "stems": active,
						"fadeIn": picked["fadeIn"], "dur": picked["dur"]})
					s["busDuck"] = cfg["ambienceDuckAmbient"]
					commands.append({"type": "duck_bus", "bus": "ambience", "targetGain": s["busDuck"], "fadeTime": picked["fadeIn"]})
	return {"state": s, "commands": commands}


static func simulate_day(sd: int, pieces: Array, beats: Variant, scenario: Variant = null, config: Variant = null) -> Dictionary:
	var sc: Dictionary = scenario if scenario is Dictionary else {}
	var dt := J.num_of(sc, "dt", 1, 60, 5)
	var state := create_state(sd, config)
	var timeline := []
	var n_amb := 0
	var n_cbt := 0
	var ducked := 0.0
	var silences := []
	var last_sil := 0.0
	var events: Array = (sc["events"] as Array).duplicate() if sc.get("events") is Array else []
	events = J.sort_points(events.map(func(e: Dictionary) -> Array: return [e["t"], e])).map(func(p: Array) -> Dictionary: return p[1])
	var combat: Variant = 0
	var region: Variant = sc["startRegion"] if sc.get("startRegion") else "hyperjungle.canopy"
	var biomes: Variant = sc["startBiomes"] if sc.get("startBiomes") else {"hyperjungle": 1.0}
	var hour0 := J.num_of(sc, "startHour", 0, 24, 6.0)
	var weather: Variant = sc["startWeather"] if sc.get("startWeather") else {"rain": 0, "wind": 0.3, "fog": 0}
	var ei := 0
	var t := 0.0
	while t < 86400.0:
		while ei < events.size() and float(events[ei]["t"]) <= t:
			var ev: Dictionary = events[ei]
			ei += 1
			if ev.get("combat") != null:
				combat = ev["combat"]
			if ev.get("region"):
				region = ev["region"]
			if ev.get("biomes"):
				biomes = ev["biomes"]
			if ev.get("weather"):
				weather = ev["weather"]
		var gh := fmod(hour0 + t / 3600.0, 24.0)
		var res := step(state, {"biomes": biomes, "hour": gh, "weather": weather, "indoors": bool(sc.get("indoors", false)),
			"combatIntensity": combat, "region": region, "frequency": sc["frequency"] if sc.get("frequency") else 1.0,
			"pieces": pieces, "combatBeats": beats}, dt)
		state = res["state"]
		if float(state["busDuck"]) < 1.0:
			ducked += dt
		var cmds: Array = res["commands"]
		if not cmds.is_empty():
			for c: Dictionary in cmds:
				if c["type"] == "start_ambient":
					n_amb += 1
					if last_sil > 0.0:
						silences.append(t - last_sil)
				elif c["type"] == "stop_ambient":
					last_sil = t
				elif c["type"] == "start_combat_beat":
					n_cbt += 1
			timeline.append({"t": t, "hour": J.round_js(gh * 100.0) / 100.0, "region": region, "combat": combat, "commands": cmds,
				"activeAmbient": state["activeAmbient"]["pieceId"] if state["activeAmbient"] != null else null,
				"activeCombat": state["combat"]["active"], "busDuck": state["busDuck"]})
		t += dt
	var avg := 0.0
	if not silences.is_empty():
		for x: float in silences:
			avg += x
		avg /= silences.size()
	return {"timeline": timeline, "finalState": state, "stats": {"totalAmbientPieces": n_amb, "totalCombatEngagements": n_cbt,
		"avgSilenceSeconds": J.round_js(avg), "totalAmbienceDuckedSeconds": J.round_js(ducked), "noRepeatViolations": 0}}
