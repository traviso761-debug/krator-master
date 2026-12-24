extends SceneTree
## The outlaw bands' data (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, Part 1; godot/data/characters/outlaw_bands.json):
## every band's built tiers are in `bandits` with the band's region and body_from, both sexes, all six slots resolving to
## kit items, hold props that exist for their hand; a tier with `body_from` draws its body (hair styles, skin) from the
## home people (KChar.home_people), one without draws as before; and a region draws only that band's tiers.
##   godot --headless --path godot --script res://tests/character/outlaw_bands_test.gd
## Exits 0 when every check passes.

var fails := 0
var checks := 0


func ok(c: bool, msg: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", msg)


func _initialize() -> void:
	var reg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/outlaw_bands.json"))
	var nat_kits: GDScript = load("res://krator/character/kchar_native_kits.gd")
	var peoples := {}
	for p_v: Variant in nat_kits.call("load_merged_peoples_array", "res://data/characters"):
		if p_v is Dictionary:
			peoples[String((p_v as Dictionary).get("id", ""))] = p_v
	var B: Dictionary = peoples.get("bandits", {})
	ok(not B.is_empty(), "bandits people present")
	var props := {}
	for f in ["res://data/characters/props.json", "res://data/characters/godot_native_props.json"]:
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
		if d is Dictionary:
			for pr_v: Variant in (d as Dictionary).get("props", []):
				props[String((pr_v as Dictionary)["id"])] = pr_v
	var tier_ids := {}
	for tw_v: Variant in B.get("tiers", []):
		tier_ids[String((tw_v as Array)[0])] = float((tw_v as Array)[1])
	var kits := {}
	for body in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.load_body("res://data/characters", body)
		kits[body] = fig.get("kit")
		fig.free()
	var built := 0
	for band_v: Variant in reg.get("bands", []):
		var band: Dictionary = band_v
		var st := String(band.get("status", ""))
		if st == "excluded" or st == "held":
			for tid in tier_ids:
				ok(not String(tid).begins_with(String(band["id"]).substr(0, 4) + "_"), "%s (%s) has no tier: %s" % [band["code"], st, tid])
			continue
		# "ranks": the rank tiers are built and the leader is still to come (W3); "built": the leader too
		if st != "built" and st != "ranks":
			continue
		built += 1
		var ranks: Dictionary = band.get("ranks", {})
		for rank in ranks:
			if rank == "boss" and st == "ranks":
				continue
			for tid_v: Variant in ranks[rank]:
				var tid := String(tid_v)
				ok(tier_ids.has(tid), "%s %s tier %s in bandits" % [band["code"], rank, tid])
				if rank == "boss":
					ok(float(tier_ids.get(tid, 1.0)) == 0.0, "%s boss %s has share 0" % [band["code"], tid])
				for body in ["mpfb_male", "mpfb_female"]:
					var sex: String = body.trim_prefix("mpfb_")
					# a leader at the hero bar is built in the one sex the lore gives (plan 2.2); W8's bosses in both
					# (a second boss, BF-12's Laughs-at-Walls, has no registry sex: built in one sex, it is skipped in the
					# other; the registry leader must still be in the sex the registry gives)
					var leader: Dictionary = band.get("leader", {})
					var lsex = leader.get("sex")
					var o: Dictionary = (B.get("outfits", {}) as Dictionary).get(sex, {}).get(tid, {})
					var other_sex := "female" if sex == "male" else "male"
					var o_other: Dictionary = (B.get("outfits", {}) as Dictionary).get(other_sex, {}).get(tid, {})
					if rank == "boss" and o.is_empty() and not o_other.is_empty():
						if not (tid == String(leader.get("tier", "")) and lsex is String and String(lsex) == sex):
							continue
					ok(not o.is_empty(), "%s %s.%s outfit" % [band["code"], sex, tid])
					if o.is_empty():
						continue
					if rank != "boss":
						ok(String(o.get("region", "")) == String(band["id"]), "%s.%s region %s == %s" % [sex, tid, o.get("region"), band["id"]])
						ok(o.get("body_from") == band.get("body_from"), "%s.%s body_from matches the registry" % [sex, tid])
					for sl in ["head", "torso", "gloves", "legs", "feet", "back"]:
						var gid = o.get(sl)
						if gid == null:
							continue
						var found := false
						for it_v: Variant in (kits[body] as Dictionary)["items"]:
							if String((it_v as Dictionary)["id"]) == String(gid):
								found = ((it_v as Dictionary)["slot"] == sl)
								break
						ok(found, "%s.%s.%s = %s is a %s item of the kit" % [sex, tid, sl, gid, sl])
					var hold: Dictionary = o.get("hold", {}) if o.get("hold") is Dictionary else {}
					for hk in hold:
						var pid := String(hold[hk])
						# a prop's `hand` is its default, not a lock: the left hand also takes shields, bows, lanterns,
						# tools, drink and food (character_lab/studio_helpers.gd, KItems.equip_slots)
						var pd: Dictionary = props.get(pid, {})
						var fits := String(pd.get("hand", "R")) == String(hk) or (String(hk) == "L" and String(pd.get("kind", "")) in ["shield", "bow", "lantern", "tool", "drink", "food"])
						ok(props.has(pid) and fits, "%s.%s hold %s %s exists for that hand" % [sex, tid, hk, pid])
	ok(built > 0, "at least one band built")
	# body_from: the home people's styles and skin, against the bandits' own
	for body in ["mpfb_male", "mpfb_female"]:
		var sex: String = body.trim_prefix("mpfb_")
		var kit: Dictionary = kits[body]
		for tid in tier_ids:
			var o: Dictionary = (B.get("outfits", {}) as Dictionary).get(sex, {}).get(tid, {})
			if o.get("body_from") == null:
				continue
			var homes: Array = []
			if o["body_from"] is Array:
				for e_v: Variant in o["body_from"]:
					homes.append(String((e_v as Array)[0]))
			else:
				homes.append(String(o["body_from"]))
			var ok_styles := {}
			for h in homes:
				ok(peoples.has(h), "%s body_from %s is a people" % [tid, h])
				for st_v: Variant in ((peoples.get(h, {}) as Dictionary).get("styles", {}) as Dictionary).get(sex, []):
					ok_styles[String(st_v)] = true
			var own_style := 0
			var n := 0
			for s in 40:
				var rec := KratorSimCrowd.build_cultural_record(9100 + 13 * s, kit, "bandits", tid)
				ok(String(rec.get("tier", tid)) == tid, "%s draws its own tier" % tid)
				var hair = rec.get("hair")
				if hair != null:
					n += 1
					if ok_styles.has(String(hair)):
						own_style += 1
			if n > 0 and not ok_styles.is_empty():
				ok(float(own_style) / float(n) > 0.4, "%s.%s: %d of %d hair styles from %s" % [sex, tid, own_style, n, homes])
	# a region draws only its band
	var kit_m: Dictionary = kits["mpfb_male"]
	for band_v: Variant in reg.get("bands", []):
		var band: Dictionary = band_v
		if String(band.get("status", "")) != "built" and String(band.get("status", "")) != "ranks":
			continue
		var mine := {}
		for rank in band.get("ranks", {}):
			if rank != "boss":
				for t_v: Variant in band["ranks"][rank]:
					mine[String(t_v)] = true
		for s in 30:
			var rec2 := KChar.stranger(7700 + s, kit_m, B, 0.45, String(band["id"]))
			ok(mine.has(String(rec2.get("tier", ""))), "region %s drew %s" % [band["id"], rec2.get("tier")])
	print("outlaw_bands_test: %d checks, %d fails" % [checks, fails])
	quit(1 if fails > 0 else 0)
