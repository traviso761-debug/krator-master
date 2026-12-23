extends SceneTree
## The outlaw band leaders at the hero bar (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.2, W3): every leader tier the
## registry (data/characters/outlaw_bands.json) names, and every named lieutenant's hero-lite tier, that has an outfit in
## `bandits` is loaded on its body with its own
## face (the outfit's ancestry, skin, hair, morph, as a spawn must apply them), at the short, neutral and tall ends of
## the height slider. Checks: a 0.0-share tier with the band's region; every slot's piece in the figure with its blend
## shapes (a piece without them ignores every body slider); the hold as the outfit gives it; the idle and walk clips
## step without errors; a leader's signature clip is on their outfit, is what the crowd plays them idle, is in the
## body's clips and moves the figure at mid-cycle. Headless, on the arc lane:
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
		# each leader's signature clip (plan 2.2): on their outfits, and what the crowd plays for them standing idle
		# (a re-applied hero manifest drops it: run godot_native_garments/outlaw_signature_clips.py)
		for role in ["leader", "war_leader"]:
			var L: Variant = band.get(role)
			if not L is Dictionary or String((L as Dictionary).get("signature_clip", "")) == "":
				continue
			var lt := String((L as Dictionary)["tier"])
			if not only.is_empty() and not only.has(lt):
				continue
			var sig := String((L as Dictionary)["signature_clip"])
			for sex in ["male", "female", "giant"]:
				var lo: Dictionary = (B.get("outfits", {}) as Dictionary).get(sex, {}).get(lt, {})
				if lo.is_empty():
					continue
				ok(String(lo.get("signature_clip", "")) == sig, "%s.%s signature_clip %s (got %s)" % [sex, lt, sig, lo.get("signature_clip")])
				ok(KratorSimCrowd.signature_clip({"people": "bandits", "body": "mpfb_" + sex, "tier": lt}) == sig,
					"%s.%s: the crowd plays %s" % [sex, lt, sig])
		# the leaders, and the named lieutenants at hero-lite (`hero_lite_tiers`; one with no tier is not built)
		var tids: Array = ((band.get("ranks", {}) as Dictionary).get("boss", []) as Array).duplicate()
		for hl_v: Variant in band.get("hero_lite_tiers", []):
			if (hl_v as Dictionary).get("tier") != null:
				tids.append((hl_v as Dictionary)["tier"])
		for tid_v: Variant in tids:
			var tid := String(tid_v)
			if not only.is_empty() and not only.has(tid):
				continue
			var found_sexes := 0
			for sex in ["male", "female", "giant"]:
				var o: Dictionary = (B.get("outfits", {}) as Dictionary).get(sex, {}).get(tid, {})
				if o.is_empty():
					continue
				found_sexes += 1
				ok(shares.has(tid) and float(shares[tid]) == 0.0, "%s is a 0.0-share tier" % tid)
				ok(String(o.get("region", "")) == String(band["id"]), "%s.%s region %s" % [sex, tid, o.get("region")])
				for h in [-1.0, 0.0, 1.0]:
					cases.append({"tid": tid, "sex": sex, "h": h, "outfit": o, "single_sex": false})
			if found_sexes == 1:
				for idx in range(cases.size() - 3, cases.size()):
					(cases[idx] as Dictionary)["single_sex"] = true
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
	elif not (o.get("incarnation_seeds") is Array) and float(c["h"]) == 0.0:
		# W7 fixed leader faces: build_cultural_record produces identical face morphs, skin/hair/eye tint, ancestry,
		# hair/beard, and body resolution across arbitrary crowd slot seeds without randomizing per crowd slot
		var rec_b := KratorSimCrowd.build_cultural_record(98765, fg.get("kit"), "bandits", c["tid"])
		ok(rec.get("skin") == rec_b.get("skin"), "%s fixed skin across crowd seeds" % c["tid"])
		if o.get("skin") is Array and not (o["skin"] as Array).is_empty():
			ok(rec.get("skin") == (o["skin"] as Array)[0], "%s wears fixed leader skin %s" % [c["tid"], (o["skin"] as Array)[0]])
		ok(rec.get("hair_color") == rec_b.get("hair_color"), "%s fixed hair_color across crowd seeds" % c["tid"])
		if o.get("hair_colors") is Array and not (o["hair_colors"] as Array).is_empty():
			ok(rec.get("hair_color") == (o["hair_colors"] as Array)[0], "%s wears fixed leader hair_color %s" % [c["tid"], (o["hair_colors"] as Array)[0]])
		ok(rec.get("eye_color") == rec_b.get("eye_color"), "%s fixed eye_color across crowd seeds" % c["tid"])
		ok(rec.get("hair") == rec_b.get("hair") and rec.get("beard") == rec_b.get("beard"), "%s fixed hair/beard across crowd seeds" % c["tid"])
		ok(JSON.stringify(rec.get("morph", {})) == JSON.stringify(rec_b.get("morph", {})), "%s fixed morph across crowd seeds" % c["tid"])
		ok(JSON.stringify(rec.get("ancestry", {})) == JSON.stringify(rec_b.get("ancestry", {})), "%s fixed ancestry across crowd seeds" % c["tid"])
		if bool(c.get("single_sex", false)):
			var alt_fb := "mpfb_female" if String(c["sex"]) != "female" else "mpfb_male"
			ok(KratorSimCrowd.resolve_tier_body("bandits", c["tid"], alt_fb) == "mpfb_" + String(c["sex"]),
				"%s resolves deterministic leader body mpfb_%s" % [c["tid"], c["sex"]])
	if o.has("skin_metallic"):
		ok(is_equal_approx(float(rec.get("skin_metallic", 0.0)), float(o["skin_metallic"])) and KCharFigure._is_true_heir(rec),
			"%s reads as a True Heir (metallic skin)" % c["tid"])
	if not (rec.get("morph") is Dictionary):
		rec["morph"] = {}
	(rec["morph"] as Dictionary)["height"] = float(c["h"])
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


var _sig_pose: Array = []


func _bone_rots(fg: KCharFigure) -> Array:
	var out: Array = []
	for sk_v in fg.find_children("*", "Skeleton3D", true, false):
		var sk: Skeleton3D = sk_v
		for i in sk.get_bone_count():
			out.append(sk.get_bone_pose_rotation(i))
		break
	return out


## the signature clip is in the body's clips and plays: its pose at the middle of the cycle is not its first (every clip
## here starts in the idle's own pose and gestures in the middle)
func _sig_start(c: Dictionary) -> void:
	_sig_pose = []
	var sig := String((c["outfit"] as Dictionary).get("signature_clip", ""))
	if sig == "" or float(c["h"]) != 0.0:
		return
	var fg := _fig(c["sex"])
	ok(fg.player.has_animation(sig), "%s.%s: %s is in the body's clips" % [c["sex"], c["tid"], sig])
	if not fg.player.has_animation(sig):
		return
	fg.play(sig)
	# play() crossfades from the last clip over 0.25 s, and a seek inside that blend still shows mostly the idle
	fg.player.stop()
	fg.player.play(sig, 0.0)
	fg.player.seek(0.0, true)
	_sig_pose = _bone_rots(fg)


func _sig_mid(c: Dictionary) -> void:
	if _sig_pose.is_empty():
		return
	var fg := _fig(c["sex"])
	var sig := String((c["outfit"] as Dictionary).get("signature_clip", ""))
	fg.player.seek(fg.player.get_animation(sig).length * 0.5, true)
	var now := _bone_rots(fg)
	var most := 0.0
	for i in mini(now.size(), _sig_pose.size()):
		most = maxf(most, rad_to_deg((now[i] as Quaternion).angle_to(_sig_pose[i] as Quaternion)))
	ok(most > 10.0, "%s.%s: %s moves the figure (%.0f deg at mid-cycle)" % [c["sex"], c["tid"], sig, most])
	_sig_pose = []
	fg.play("idle")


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
		_sig_start(cases[ci])
	elif f == 5:
		_sig_mid(cases[ci])
	elif f == 14:
		_fig(cases[ci]["sex"]).play("walk")
	return false
