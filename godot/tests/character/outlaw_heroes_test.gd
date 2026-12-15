extends SceneTree
## The outlaw band leaders at the hero bar (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.2, W3): every leader tier the
## registry (data/characters/outlaw_bands.json) names, and every named lieutenant's hero-lite tier, that has an outfit in
## `bandits` is loaded on its body with its own
## face (the outfit's ancestry, skin, hair, morph, as a spawn must apply them), at the short, neutral and tall ends of
## the height slider. Checks: a 0.0-share tier with the band's region; every slot's piece in the figure with its blend
## shapes (a piece without them ignores every body slider); the hold as the outfit gives it; the idle and walk clips
## step without errors. Headless, on the arc lane:
##   python tools/harness.py lock --lane arc --stall 60 -- <godot> --headless --path godot --script res://tests/character/outlaw_heroes_test.gd
## OH_TIERS: comma-separated tier ids to limit the run.

var checks := 0
var fails := 0
var cases: Array = []
var ci := -1
var f := 0
var figs: Dictionary = {}
var B: Dictionary = {}


func ok(c: bool, msg: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", msg)


func _initialize() -> void:
	var reg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/outlaw_bands.json"))
	for p_v: Variant in (JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/godot_native_peoples.json")) as Dictionary).get("peoples", []):
		if (p_v as Dictionary).get("id") == "bandits":
			B = p_v
	var shares := {}
	for tw: Variant in B.get("tiers", []):
		shares[String((tw as Array)[0])] = float((tw as Array)[1])
	var only := OS.get_environment("OH_TIERS").split(",", false)
	for band_v: Variant in reg.get("bands", []):
		var band: Dictionary = band_v
		# the leaders, and the named lieutenants at hero-lite (`hero_lite_tiers`; one with no tier is not built)
		var tids: Array = ((band.get("ranks", {}) as Dictionary).get("boss", []) as Array).duplicate()
		for hl_v: Variant in band.get("hero_lite_tiers", []):
			if (hl_v as Dictionary).get("tier") != null:
				tids.append((hl_v as Dictionary)["tier"])
		for tid_v: Variant in tids:
			var tid := String(tid_v)
			if not only.is_empty() and not only.has(tid):
				continue
			for sex in ["male", "female"]:
				var o: Dictionary = (B.get("outfits", {}) as Dictionary).get(sex, {}).get(tid, {})
				if o.is_empty():
					continue
				ok(shares.has(tid) and float(shares[tid]) == 0.0, "%s is a 0.0-share tier" % tid)
				ok(String(o.get("region", "")) == String(band["id"]), "%s.%s region %s" % [sex, tid, o.get("region")])
				for h in [-1.0, 0.0, 1.0]:
					cases.append({"tid": tid, "sex": sex, "h": h, "outfit": o})
	print("outlaw_heroes_test: %d cases" % cases.size())
	ok(not cases.is_empty(), "at least one leader built")


func _fig(sex: String) -> KCharFigure:
	var body := "mpfb_" + sex
	if not figs.has(body):
		var fg := KCharFigure.new()
		fg.load_body("res://data/characters", body)
		root.add_child(fg)
		figs[body] = fg
	for b in figs:
		(figs[b] as Node3D).visible = (b == body)
	return figs[body]


func _apply(c: Dictionary) -> void:
	var fg := _fig(c["sex"])
	var o: Dictionary = c["outfit"]
	var rec := KratorSimCrowd.build_cultural_record(4242, fg.get("kit"), "bandits", c["tid"])
	ok(String(rec.get("tier", "")) == String(c["tid"]), "%s draws its own tier" % c["tid"])
	for sl in ["head", "torso", "gloves", "legs", "feet", "back"]:
		ok((rec.get("armour", {}) as Dictionary).get(sl) == o.get(sl), "%s.%s %s is worn (got %s)" % [c["tid"], sl, o.get(sl), (rec.get("armour", {}) as Dictionary).get(sl)])
	# a leader bodied from a people (the Recurrent Interdictor): that people's mods; each incarnation seed draws the
	# same tier in the same pieces, a different body
	if o.get("body_from") is String:
		var hp := KChar.home_people(o["body_from"], null)
		for md_v: Variant in hp.get("mods", []):
			ok((rec.get("mods", []) as Array).has(md_v), "%s wears %s's %s" % [c["tid"], o["body_from"], md_v])
	if o.get("incarnation_seeds") is Array and float(c["h"]) == 0.0:
		ok((o["incarnation_seeds"] as Array).size() == 3, "%s has three incarnations" % c["tid"])
		var morphs := {}
		for sd_v: Variant in o["incarnation_seeds"]:
			var r2 := KratorSimCrowd.build_cultural_record(int(sd_v), fg.get("kit"), "bandits", c["tid"])
			ok(String(r2.get("tier", "")) == String(c["tid"]), "%s seed %s draws its tier" % [c["tid"], sd_v])
			for sl2 in ["head", "torso", "gloves", "legs", "feet", "back"]:
				ok((r2.get("armour", {}) as Dictionary).get(sl2) == o.get(sl2), "%s seed %s wears %s" % [c["tid"], sd_v, o.get(sl2)])
			morphs[JSON.stringify(r2.get("morph", {}))] = true
		ok(morphs.size() == 3, "%s: three incarnations, three bodies (%d)" % [c["tid"], morphs.size()])
	# the leader's own face, as the spawn applies it
	if o.get("skin") is Array and not (o["skin"] as Array).is_empty():
		rec["skin"] = o["skin"][0]
	if o.get("hair_colors") is Array and not (o["hair_colors"] as Array).is_empty():
		rec["hair_color"] = o["hair_colors"][0]
	if o.get("ancestry") is Dictionary:
		rec["ancestry"] = (o["ancestry"] as Dictionary).duplicate()
	if o.has("skin_metallic"):
		rec["skin_metallic"] = float(o["skin_metallic"])
		ok(KCharFigure._is_true_heir(rec), "%s reads as a True Heir (metallic skin)" % c["tid"])
	var m: Dictionary = {}
	for k in ["age", "muscle", "weight", "height", "proportions", "cupsize", "firmness"]:
		m[k] = 0.0
	if o.get("morph") is Dictionary:
		for k2 in (o["morph"] as Dictionary):
			m[k2] = (o["morph"] as Dictionary)[k2]
	m["height"] = float(c["h"])
	rec["morph"] = m
	ok(rec.get("hold") == o.get("hold"), "%s hold %s" % [c["tid"], o.get("hold")])
	fg.apply(rec)


func _check(c: Dictionary) -> void:
	var fg := _fig(c["sex"])
	var o: Dictionary = c["outfit"]
	var names := {}
	for mi_v in fg.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = mi_v
		if mi.mesh != null and mi.is_visible_in_tree():
			names[String(mi.name)] = mi
	for sl in ["head", "torso", "gloves", "legs", "feet", "back"]:
		var gid := String(o.get(sl))
		var found: MeshInstance3D = null
		for nm in names:
			if String(nm).contains(gid):
				found = names[nm]
				break
		ok(found != null, "%s h%s: %s in the figure" % [c["tid"], c["h"], gid])
		if found != null:
			var bs: int = found.mesh.get_blend_shape_count() if found.mesh is ArrayMesh else 0
			ok(bs > 0, "%s h%s: %s has its blend shapes (%d)" % [c["tid"], c["h"], gid, bs])


func _process(_dt: float) -> bool:
	f += 1
	if ci < 0 or f > 24:
		ci += 1
		f = 0
		if ci >= cases.size():
			print("outlaw_heroes_test: %d checks, %d fails" % [checks, fails])
			quit(1 if fails > 0 else 0)
			return true
		_apply(cases[ci])
	elif f == 4:
		_check(cases[ci])
		_fig(cases[ci]["sex"]).play("idle")
	elif f == 14:
		_fig(cases[ci]["sex"]).play("walk")
	return false
