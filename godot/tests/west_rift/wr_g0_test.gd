# Automated Godot 4.7.2 verification suite for Wave WR-G0 (West Rift Data, Kit Pack & Pin Hygiene):
#   godot --headless --path godot -s res://tests/west_rift/wr_g0_test.gd
# Verifies:
#   1. `res://data/west-rift-sphere/west_rift_sites.json` schema, 77 sites across all 5 West Rift domains + Tungang seam,
#      12 Blakhed WR_TUNE hamlets, 4 documented pin offsets, Kimr `metallic_cap == 0.0`, Dalab `min_door_h >= 4.2`,
#      and Raider pueblo `min_door_h >= 4.0`.
#   2. `KratorMultikitCity` full-texture load (`load_textures = true`) across all 5 West Rift building kits, packed with
#      `python tools/kit_pack.py --export-glb warden-cliff kimr lizardmen tungang dalab --variants 4 --out godot/data/kits`:
#      every packed prototype loads (the pack's own `protoCount`: the modular pieces add six variants each), and each kit
#      keeps at least its WR-G0 pieces:
#      `warden-cliff` (>= 7 pieces incl. `wd-octagon#0..#3`, 0 unmatched families, `butter_lamp` lighting),
#      `kimr` (>= 1 piece, `km-house#0..#2`),
#      `lizardmen` (>= 83 pieces incl. Gila `gl-well#0`, `gl-tank#0`, `gl-pans#0`, `gl-saltstore#0`, `lk-greathall#0`),
#      `tungang` (>= 73 pieces incl. `fg-wc-greathouse#0`, `fg-bc-greathouse#0`),
#      `dalab` (>= 47 pieces).
#   3. Native `KmArch` (`res://kimr/km_arch.gd`) + `KmMaterials` (`res://kimr/km_materials.gd`):
#      builds `knob_plinth`, `round_kiva`, `tusk_pen`, and `great_house` with `keep_out` metadata,
#      `0` `ConcavePolygonShape3D` trimesh colliders, and `metal == 0.0` across all Kimr architectural materials.
extends SceneTree

const KitLighting := preload("res://krator/kit_lighting.gd")
const KmArch := preload("res://kimr/km_arch.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")

var fails := 0
var passes := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
		print("FAIL  " + msg)


func _count_meshes(n: Node) -> int:
	var c := 1 if (n is MeshInstance3D and (n as MeshInstance3D).mesh != null) else 0
	for ch in n.get_children():
		c += _count_meshes(ch)
	return c


func _count_concave_colliders(n: Node) -> int:
	var c := 0
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		c += 1
	for ch in n.get_children():
		c += _count_concave_colliders(ch)
	return c


func _count_colliders(n: Node) -> int:
	var c := 1 if (n is CollisionShape3D and (n as CollisionShape3D).shape != null) else 0
	for ch in n.get_children():
		c += _count_colliders(ch)
	return c


func _verify_sites_json() -> void:
	var raw = KData.read_json("res://data/west-rift-sphere/west_rift_sites.json")
	check(raw is Dictionary, "west_rift_sites.json parses as Dictionary")
	if not (raw is Dictionary):
		return
	var doc: Dictionary = raw
	check(str(doc.get("format", "")) == "krator-west-rift-town-table", "format == krator-west-rift-town-table")
	check(str(doc.get("scale_model", "")) == "5.1e45", "scale_model == 5.1e45")

	var towns: Array = doc.get("towns", [])
	check(towns.size() == 77, "west_rift_sites.json contains 77 sites (got %d)" % towns.size())

	var dcounts: Dictionary = doc.get("domain_counts", {})
	var expected_domains := {
		"lizardmen": 14,
		"dalab": 14,
		"warden": 5,
		"kimr": 14,
		"fellgang": 26,
		"tungang-seam": 4,
	}
	for dom: String in expected_domains.keys():
		check(int(dcounts.get(dom, -1)) == int(expected_domains[dom]),
			"domain_counts[%s] == %d (got %d)" % [dom, int(expected_domains[dom]), int(dcounts.get(dom, -1))])

	var seen_ids := {}
	var wr_hamlets := 0
	var by_id := {}
	for r0 in towns:
		var r: Dictionary = r0
		var sid := str(r.get("id", ""))
		check(sid != "" and not seen_ids.has(sid), "unique non-empty site id: %s" % sid)
		seen_ids[sid] = true
		by_id[sid] = r

		for fk in ["x", "z", "sim_x", "sim_z", "seat_m", "mount_r", "drop_r"]:
			check(r.has(fk) and is_finite(float(r[fk])), "%s: finite %s" % [sid, fk])

		if str(r.get("pin_src", "")) == "wr-tune-hamlet":
			wr_hamlets += 1

		var dom := str(r.get("domain", ""))
		if dom == "kimr":
			check(r.has("metallic_cap") and is_equal_approx(float(r["metallic_cap"]), 0.0),
				"%s: Kimr site carries metallic_cap == 0.0" % sid)
		elif dom == "dalab" and str(r.get("kind", "")) in ["city", "arcology", "town", "hamlet", "fort", "outpost"]:
			check(float(r.get("min_door_h", 0.0)) >= 4.2,
				"%s: Dalab built site carries min_door_h >= 4.2 (got %s)" % [sid, str(r.get("min_door_h", 0.0))])

	check(wr_hamlets == 12, "exactly 12 wr-tune-hamlet records folded into west_rift_sites.json (got %d)" % wr_hamlets)

	for r_id in ["syz1ps04fa", "fg.barricade"]:
		check(by_id.has(r_id), "Raider pueblo %s present" % r_id)
		if by_id.has(r_id):
			var rp: Dictionary = by_id[r_id]
			check(float(rp.get("min_door_h", 0.0)) >= 4.0, "%s: Raider pueblo min_door_h >= 4.0" % r_id)

	for off_id in ["slrodrkrls", "s3zzt8dujb", "spbzmhdqqd", "sw96wqyc7j"]:
		check(by_id.has(off_id) and (by_id[off_id] as Dictionary).has("model_pin_px"),
			"%s: documented offset site preserves model_pin_px" % off_id)


func _verify_kits() -> void:
	var expected_kits := {
		"warden-cliff": {
			"pieces": 7,
			"style": "butter_lamp",
			"zero_unmatched": true,
			"must_protos": [
				"wd-octagon#0", "wd-octagon#1", "wd-octagon#2", "wd-octagon#3",
				"wd-chaitya#0", "wd-chaitya#1", "wd-alcove#0", "wd-kiva#0",
				"wd-gallery#0", "wd-bridge#0", "wd-hoist#0",
			],
		},
		"kimr": {
			"pieces": 1,
			"style": "hearth_brazier",
			"zero_unmatched": false,
			"must_protos": ["km-house#0", "km-house#1", "km-house#2"],
		},
		"lizardmen": {
			"pieces": 83,
			"style": "hearth_brazier",
			"zero_unmatched": false,
			"must_protos": ["gl-well#0", "gl-tank#0", "gl-pans#0", "gl-saltstore#0", "lk-greathall#0"],
		},
		"tungang": {
			"pieces": 73,
			"style": "oil_lantern",
			"zero_unmatched": false,
			"must_protos": ["fg-wc-greathouse#0", "fg-bc-greathouse#0"],
		},
		"dalab": {
			"pieces": 47,
			"style": "oil_lantern",
			"zero_unmatched": false,
			"must_protos": [],
		},
	}

	for kid: String in ["warden-cliff", "kimr", "lizardmen", "tungang", "dalab"]:
		var spec: Dictionary = expected_kits[kid]
		var builder := KratorMultikitCity.new("res://data/kits", kid)
		builder.load_textures = true
		var ok := builder.ensure_kit(kid)
		check(ok, "%s: ensure_kit() with load_textures=true succeeded" % kid)
		if not ok:
			continue

		var linfo: Dictionary = builder.loaded_kits.get(kid, {})
		var pcount := int(linfo.get("prototypes", 0))
		# every prototype the pack holds loads (its count rides the export's --variants: the modular pieces add six each)
		var packed = KData.read_json("res://data/kits/%s.glb.json" % kid)
		var want_n: int = int((packed as Dictionary).get("protoCount", -1)) if packed is Dictionary else -1
		check(pcount == want_n, "%s: all %d packed prototypes loaded, got %d" % [kid, want_n, pcount])
		var pieces := {}
		for pkey_n: String in builder.protos.keys():
			if pkey_n.begins_with(kid + ":"):
				pieces[pkey_n.get_slice("#", 0)] = true
		check(pieces.size() >= int(spec["pieces"]), "%s: at least %d pieces (WR-G0's), got %d" % [kid, int(spec["pieces"]), pieces.size()])

		var kmat_rep: Dictionary = linfo.get("kmat", {})
		check(int(kmat_rep.get("replaced", 0)) + int(kmat_rep.get("vertex_colored", 0)) > 0,
			"%s: KMat upgraded > 0 materials" % kid)
		if bool(spec["zero_unmatched"]):
			var unm: Dictionary = kmat_rep.get("unmatched", {})
			var real_unm: Array = []
			for uk: String in unm.keys():
				if uk != "glow":
					real_unm.append(uk)
			check(real_unm.is_empty(), "%s: 0 unmatched opaque/glass KMat material families (got %s)" % [kid, JSON.stringify(real_unm)])

		if kid in ["warden-cliff", "kimr"]:
			for pkey_chk: String in builder.protos.keys():
				if pkey_chk.begins_with(kid + ":"):
					for s_chk in ((builder.protos[pkey_chk] as Dictionary).get("surfaces", []) as Array):
						check(not bool((s_chk as Dictionary).get("glass", false)),
							"%s: zero synthetic modern glass on stone/cliff-pueblo surface" % pkey_chk)

		var prof := KitLighting.kit_profile(kid)
		check(str(prof.get("default_mode", "")) == KitLighting.MODE_TRADITIONAL,
			"%s: traditional lighting mode" % kid)
		check(str(prof.get("trad_style", "")) == str(spec["style"]),
			"%s: expected trad_style=%s, got %s" % [kid, str(spec["style"]), str(prof.get("trad_style", ""))])

		for mp in (spec["must_protos"] as Array):
			var full_k: String = kid + ":" + str(mp)
			check(builder.protos.has(full_k), "%s: prototype %s present" % [kid, full_k])
			if builder.protos.has(full_k):
				var surfs: Array = (builder.protos[full_k] as Dictionary).get("surfaces", [])
				check(not surfs.is_empty(), "%s: %s has non-empty surfaces" % [kid, full_k])

		print("PASS_KIT  %-14s protos=%3d replaced=%3d vcol=%2d style=%s" % [
			kid, pcount, int(kmat_rep.get("replaced", 0)), int(kmat_rep.get("vertex_colored", 0)), str(prof.get("trad_style", ""))
		])

		if kid == "warden-cliff":
			for ap_k: String in ["wd-octagon#0", "wd-alcove#0", "wd-kiva#0", "wd-hoist#0"]:
				var prts: Array = (((builder.protos[kid + ":" + ap_k] as Dictionary)["meta"] as Dictionary)["lighting"] as Dictionary).get("portals", [])
				check(not prts.is_empty() and bool((prts[0] as Dictionary).get("archway", false)),
					"warden-cliff:%s open approach marked archway=true" % ap_k)
			var ch_prts: Array = (((builder.protos["warden-cliff:wd-chaitya#1"] as Dictionary)["meta"] as Dictionary)["lighting"] as Dictionary).get("portals", [])
			check(not ch_prts.is_empty() and not bool((ch_prts[0] as Dictionary).get("archway", true)),
				"warden-cliff:wd-chaitya#1 walled portal marked archway=false")
		elif kid == "lizardmen":
			var tk_prts: Array = (((builder.protos["lizardmen:gl-tank#0"] as Dictionary)["meta"] as Dictionary)["lighting"] as Dictionary).get("portals", [])
			check(not tk_prts.is_empty() and bool((tk_prts[0] as Dictionary).get("archway", false)),
				"lizardmen:gl-tank#0 open stair approach marked archway=true")
			var ss_prts: Array = (((builder.protos["lizardmen:gl-saltstore#0"] as Dictionary)["meta"] as Dictionary)["lighting"] as Dictionary).get("portals", [])
			check(not ss_prts.is_empty() and not bool((ss_prts[0] as Dictionary).get("archway", true)),
				"lizardmen:gl-saltstore#0 walled doorway marked archway=false")


func _verify_kimr_native_arch() -> void:
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mats := KmMaterials.build_all(repo_root)
	check(mats.size() >= 12, "KmMaterials.build_all produced >= 12 materials (got %d)" % mats.size())

	for mk: String in mats.keys():
		var m: Material = mats[mk]
		if m is ShaderMaterial:
			var sm := m as ShaderMaterial
			var mv: Variant = sm.get_shader_parameter("metal")
			check(mv == null or is_equal_approx(float(mv), 0.0),
				"KmMaterials[%s]: stone-age metal == 0.0 (got %s)" % [mk, str(mv)])

	var holder := Node3D.new()
	var n_plinth := KmArch.build_knob_plinth({"x": 0.0, "z": 0.0, "rx": 16.0, "rz": 14.0, "height": 8.5}, mats, holder)
	var n_kiva := KmArch.build_round_kiva({"x": 36.0, "z": 0.0, "r": 5.5}, mats, holder)
	var n_pen := KmArch.build_tusk_pen({"x": 64.0, "z": 0.0, "w": 14.0, "d": 11.0}, mats, holder)
	var n_gh := KmArch.build_great_house({"x": 110.0, "z": 0.0}, mats, holder)

	for pair: Array in [["knob_plinth", n_plinth], ["round_kiva", n_kiva], ["tusk_pen", n_pen], ["great_house", n_gh]]:
		var label := str(pair[0])
		var node: Node3D = pair[1] as Node3D
		check(node != null, "KmArch.%s returned non-null Node3D" % label)
		if node != null:
			check(_count_meshes(node) > 0, "KmArch.%s generated > 0 MeshInstance3D nodes" % label)
			check(_count_colliders(node) > 0, "KmArch.%s generated > 0 volumetric colliders" % label)
			check(_count_concave_colliders(node) == 0, "KmArch.%s has 0 ConcavePolygonShape3D trimesh colliders" % label)
			check(node.has_meta("keep_out"), "KmArch.%s sets keep_out metadata" % label)

	holder.free()


func _init() -> void:
	print("=== WR-G0 HEADLESS VERIFICATION SUITE ===")
	_verify_sites_json()
	_verify_kits()
	_verify_kimr_native_arch()
	print("=========================================")
	print("WR-G0 SUMMARY: %d passed, %d failed" % [passes, fails])
	if fails > 0:
		quit(1)
	else:
		print("ALL WR-G0 GATES PASSED")
		quit(0)
