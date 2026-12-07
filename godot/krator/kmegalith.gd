extends RefCounted
## Krator Procedural Ancient Megaliths (LORE.md §4; kits/hill-talei/PLAN.md §3):
## Compositional generator for mixed metal-stone monuments scattered spottily across Krator and
## concentrated in the Hill Talei upland. No two sets are ever alike: every design_seed rolls a distinct
## sculptural anatomy (8 brutalist/Ancient families, continuous proportions, base flares, metal ribs/gold
## inlays/flanges/comb teeth) that renders either solo, as identical twins or triplets, or (very rarely)
## as an identical stone circle (including the partially excavated buried circle beneath Tiguantin Viejo).
## Built via KBuild: 100% volumetric collision (0 trimesh, 0 Label3D, clockwise winding verified).

const KBuild := preload("res://krator/kbuild.gd")
const KRand := preload("res://tests/rand/krand.gd")
const HtPatterns := preload("res://hill_talei/ht_patterns.gd")
const MEGA_SHADER := preload("res://krator/kmegalith.gdshader")
const MEGA_SLIT_SHADER := preload("res://krator/kmegalith_slit.gdshader")
const KTexWire := preload("res://krator/ktex_wire.gd")

const FAMILIES := [
	"spomenik_fin",
	"organ_pipes",
	"flared_beacon",
	"winged_totem",
	"louvred_cutout",
	"oculus_dish",
	"stacked_core",
	"cast_pillar",
]

const SILHOUETTES := [
	"spomenik_fin",
	"organ_pipes",
	"flared_beacon",
	"winged_totem",
	"louvred_cutout",
	"oculus_dish",
	"stacked_core",
	"cast_pillar",
	"crown_halo",
	"wafer_caged",
	"tuning_fork",
	"circuit_spire",
	"gouged_chevron",
	"helical_shell",
	"cycladic_idol",
	"star_spindle",
	"helical_flute",
	"poem_stack",
	"reliquary_lantern",
	"labyrinth_cubes",
	"kerf_grid",
]


## the spiral relief's tints (linear), and which of them stand off each metal trim
const RELIEF_TINT := {"bone": Vector3(0.74, 0.70, 0.62), "slate": Vector3(0.15, 0.23, 0.36), "oxblood": Vector3(0.36, 0.09, 0.07),
	"jade": Vector3(0.12, 0.30, 0.22)}
const RELIEF_AGAINST := {"mega_bronze": ["bone", "oxblood"], "mega_iron": ["bone", "slate", "oxblood", "jade"],
	"mega_copper": ["bone", "slate"]}


static func build_materials(repo_root: String, into: Dictionary) -> Dictionary:
	var inlay := HtPatterns.megalith_inlay_tex()
	var rock_alb: Texture2D = null
	var rock_nrm: Texture2D = null
	var ht_dir := repo_root + "/kits/hill-talei/tex"
	var doc: Variant = KData.read_json(ht_dir + "/pack.json")
	if doc is Dictionary:
		var fams: Dictionary = (doc as Dictionary).get("families", {}) as Dictionary
		var fe: Dictionary = fams.get("cyclopean", fams.get("drystone", {})) as Dictionary
		var files: Dictionary = fe.get("files", {}) as Dictionary
		var cache := {}
		var ap := ht_dir + "/" + str(files.get("map", ""))
		var np := ht_dir + "/" + str(files.get("normalMap", ""))
		if FileAccess.file_exists(ap):
			rock_alb = KratorKmat._tex(ap, cache)
		if FileAccess.file_exists(np):
			rock_nrm = KratorKmat._tex(np, cache)

	var make_mega := func(
		tint: Vector3, inlay_k: float, mbase: float, gcol: Vector3, gstr: float,
		duty := 0.24, rate := 0.09, flk := 0.36, lunar := 0.0
	) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = MEGA_SHADER
		if rock_alb != null:
			sm.set_shader_parameter("rock_albedo", rock_alb)
		if rock_nrm != null:
			sm.set_shader_parameter("rock_normal", rock_nrm)
		sm.set_shader_parameter("inlay_tex", inlay)
		sm.set_shader_parameter("stone_tint", tint)
		sm.set_shader_parameter("inlay_strength", inlay_k)
		sm.set_shader_parameter("metallic_base", mbase)
		sm.set_shader_parameter("glow_col", gcol)
		sm.set_shader_parameter("glow_strength", gstr)
		sm.set_shader_parameter("activity_duty", duty)
		sm.set_shader_parameter("cycle_rate", rate)
		sm.set_shader_parameter("flicker_amt", flk)
		sm.set_shader_parameter("lunar_mode", lunar)
		sm.set_shader_parameter("lunar_phase", 0.65)
		return sm

	into["mega_inert"] = make_mega.call(Vector3(0.20, 0.21, 0.23), 0.55, 0.08, Vector3(0.18, 0.90, 0.84), 0.0)
	into["mega_dark"] = into["mega_inert"]
	into["mega_pale"] = make_mega.call(Vector3(0.60, 0.58, 0.55), 0.22, 0.04, Vector3(0.18, 0.90, 0.84), 0.0)
	into["mega_cast"] = make_mega.call(Vector3(0.11, 0.12, 0.13), 0.40, 0.36, Vector3(0.96, 0.52, 0.14), 0.0)
	into["mega_glow_cyan"] = make_mega.call(Vector3(0.18, 0.20, 0.22), 0.72, 0.12, Vector3(0.20, 0.92, 0.86), 0.78, 0.24, 0.09, 0.36, 0.0)
	into["mega_glow_amber"] = make_mega.call(Vector3(0.18, 0.17, 0.16), 0.72, 0.12, Vector3(0.96, 0.52, 0.14), 0.78, 0.24, 0.09, 0.36, 0.0)
	into["mega_ruined_cyan"] = make_mega.call(Vector3(0.18, 0.20, 0.22), 0.66, 0.10, Vector3(0.20, 0.92, 0.86), 0.52, 0.66, 0.14, 0.86, 0.0)
	into["mega_ruined_amber"] = make_mega.call(Vector3(0.18, 0.17, 0.16), 0.66, 0.10, Vector3(0.96, 0.52, 0.14), 0.52, 0.66, 0.14, 0.86, 0.0)
	into["mega_lunar_cyan"] = make_mega.call(Vector3(0.18, 0.20, 0.23), 0.78, 0.14, Vector3(0.26, 0.94, 0.90), 0.88, 0.0, 0.05, 0.18, 1.0)

	# the carved body: pale glyph-cut sandstone, no inlay of its own (the carving is the ornament)
	var carved_dir := repo_root + "/core/materials/library/stone.carved.glyph.sandstone/"
	if FileAccess.file_exists(carved_dir + "albedo.jpg"):
		var carved: ShaderMaterial = make_mega.call(Vector3(0.72, 0.70, 0.66), 0.0, 0.0, Vector3(0.18, 0.90, 0.84), 0.0)
		var carved_cache := {}
		carved.set_shader_parameter("rock_albedo", KratorKmat._tex(carved_dir + "albedo.jpg", carved_cache))
		carved.set_shader_parameter("rock_normal", KratorKmat._tex(carved_dir + "normal.jpg", carved_cache, "normal"))
		carved.set_shader_parameter("rock_tile_m", Vector2(5.0, 5.0))
		into["mega_carved"] = carved

	# the relief body: pale spiral-and-circuit carving, one material per tint
	var relief_dir := repo_root + "/core/materials/library/stone.carved.spiral.circuit/"
	if FileAccess.file_exists(relief_dir + "albedo.jpg"):
		var relief_cache := {}
		for tint: String in RELIEF_TINT:
			var relief: ShaderMaterial = make_mega.call(RELIEF_TINT[tint], 0.0, 0.0, Vector3(0.18, 0.90, 0.84), 0.0)
			relief.set_shader_parameter("rock_albedo", KratorKmat._tex(relief_dir + "albedo.jpg", relief_cache))
			relief.set_shader_parameter("rock_normal", KratorKmat._tex(relief_dir + "normal.jpg", relief_cache, "normal"))
			relief.set_shader_parameter("rock_tile_m", Vector2(6.0, 6.0))
			into["mega_relief_" + tint] = relief

	var br := StandardMaterial3D.new()
	br.albedo_color = Color(0.14, 0.25, 0.21)
	br.metallic = 0.72
	br.roughness = 0.36
	into["mega_bronze"] = br

	var fe_m := StandardMaterial3D.new()
	fe_m.albedo_color = Color(0.10, 0.10, 0.11)
	fe_m.metallic = 0.82
	fe_m.roughness = 0.52
	into["mega_iron"] = fe_m

	var gd := StandardMaterial3D.new()
	gd.albedo_color = Color(0.56, 0.41, 0.14)
	gd.metallic = 0.88
	gd.roughness = 0.30
	into["mega_gold"] = gd
	var cu := StandardMaterial3D.new()
	cu.albedo_color = Color(0.30, 0.15, 0.09)
	cu.metallic = 0.70
	cu.roughness = 0.48
	into["mega_copper"] = cu
	# texture wiring (tests/texture_wiring_audit.gd): the bands, crowns and caps on the megaliths' own metal sets (material
	# library: black inlaid bronze, meteoric iron, tarnished electrum, streaked copper); the flat colours above stay only if
	# a set is missing
	KTexWire.put_library(into, "mega_bronze", repo_root, "metal.bronze.black.inlaid", Vector3.ONE, {"tile": Vector2(2.4, 2.4), "metal": 0.60, "normal": 0.9})
	KTexWire.put_library(into, "mega_iron", repo_root, "metal.iron.meteoric", Vector3.ONE, {"tile": Vector2(1.8, 1.8), "metal": 0.60, "normal": 1.0})
	KTexWire.put_library(into, "mega_gold", repo_root, "metal.electrum.tarnished", Vector3.ONE, {"tile": Vector2(1.6, 1.6), "metal": 0.82, "normal": 0.8})
	KTexWire.put_library(into, "mega_copper", repo_root, "metal.copper.weathered.streaked", Vector3.ONE, {"tile": Vector2(2.6, 2.6), "metal": 0.55, "normal": 0.8})

	var make_slit := func(bcol: Vector3, gcol: Vector3, gstr: float, duty: float, rate: float, flk: float, lunar := 0.0) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = MEGA_SLIT_SHADER
		sm.set_shader_parameter("base_col", bcol)
		sm.set_shader_parameter("glow_col", gcol)
		sm.set_shader_parameter("glow_strength", gstr)
		sm.set_shader_parameter("activity_duty", duty)
		sm.set_shader_parameter("cycle_rate", rate)
		sm.set_shader_parameter("flicker_amt", flk)
		sm.set_shader_parameter("lunar_mode", lunar)
		sm.set_shader_parameter("lunar_phase", 0.65)
		return sm

	into["mega_slit_cyan"] = make_slit.call(Vector3(0.04, 0.12, 0.12), Vector3(0.16, 0.82, 0.78), 1.45, 0.24, 0.09, 0.36, 0.0)
	into["mega_slit_amber"] = make_slit.call(Vector3(0.14, 0.07, 0.03), Vector3(0.95, 0.48, 0.12), 1.45, 0.24, 0.09, 0.36, 0.0)
	into["mega_slit_ruined_cyan"] = make_slit.call(Vector3(0.04, 0.10, 0.10), Vector3(0.16, 0.82, 0.78), 0.95, 0.66, 0.14, 0.86, 0.0)
	into["mega_slit_ruined_amber"] = make_slit.call(Vector3(0.12, 0.06, 0.02), Vector3(0.95, 0.48, 0.12), 0.95, 0.66, 0.14, 0.86, 0.0)
	into["mega_slit_lunar"] = make_slit.call(Vector3(0.04, 0.12, 0.13), Vector3(0.24, 0.90, 0.86), 1.55, 0.0, 0.05, 0.18, 1.0)
	return into


## Syncs moon-locked Megalith materials (e.g. Silkhead singleton, Tiguantin lunar circle) to KratorSky's moon lit fraction.
static func update_lunar_phase(mats: Dictionary, sky: Node, moon_name := "thirteen") -> float:
	var phase := 0.65
	if sky != null:
		var st_v: Variant = sky.get("state")
		if st_v is Dictionary:
			var moons: Array = (st_v as Dictionary).get("moons", []) as Array
			if moon_name == "double":
				var w := 1.0
				var th := 1.0
				for mv: Variant in moons:
					if mv is Dictionary:
						var mn := str((mv as Dictionary).get("name", "")).to_lower()
						if mn == "week":
							w = float((mv as Dictionary).get("lit", 0.65))
						elif mn == "thirteen":
							th = float((mv as Dictionary).get("lit", 0.65))
				phase = clampf(w * th, 0.0, 1.0)
			else:
				for mv: Variant in moons:
					if mv is Dictionary and str((mv as Dictionary).get("name", "")).to_lower() == moon_name.to_lower():
						phase = clampf(float((mv as Dictionary).get("lit", 0.65)), 0.0, 1.0)
						break
	for k: String in ["mega_lunar_cyan", "mega_slit_lunar"]:
		if mats.has(k) and mats[k] is ShaderMaterial:
			(mats[k] as ShaderMaterial).set_shader_parameter("lunar_phase", phase)
	return phase


## Deterministically rolls a complete sculptural DNA profile from design_seed so no two sets match.
static func design_dna(design_seed: int, force_family := "") -> Dictionary:
	var h := KRand.hash_ints(4177, [design_seed])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 131))
	var fam: String = force_family if SILHOUETTES.has(force_family) else FAMILIES[absi(KRand.mix32(h + 7)) % FAMILIES.size()]
	var body_styles := ["dark", "pale", "cast", "dark"]
	var metal_styles := ["mega_bronze", "mega_iron", "mega_gold"]
	var base_styles := ["saucer", "flared_roots", "stepped", "twin_feet", "plinth"]
	var metal: String = metal_styles[absi(KRand.mix32(h + 29)) % metal_styles.size()]
	# half the bronze designs are copper (a second roll, so no other design changes)
	if metal == "mega_bronze" and u.call(13) > 0.5:
		metal = "mega_copper"
	var body: String = body_styles[absi(KRand.mix32(h + 23)) % body_styles.size()]
	if u.call(14) > 0.7:
		body = "carved"
	elif u.call(15) > 0.7:
		body = "relief"
	# gold, glyph stone and spiral relief are never side by side: the two carved bodies take a darker metal
	if (body == "carved" or body == "relief") and metal == "mega_gold":
		var dark := ["mega_bronze", "mega_iron", "mega_copper"]
		metal = dark[absi(KRand.mix32(h + 37)) % dark.size()]
	var tints: Array = RELIEF_AGAINST.get(metal, ["bone"])
	return {
		"seed": design_seed,
		"family": fam,
		"h": lerpf(13.0, 23.0, u.call(1)),
		"w": lerpf(3.2, 6.2, u.call(2)),
		"d": lerpf(2.0, 4.4, u.call(3)),
		"taper": lerpf(0.54, 0.94, u.call(4)),
		"asym": lerpf(-0.9, 0.9, u.call(5)),
		"cant": lerpf(0.08, 0.22, u.call(6)) if u.call(7) > 0.62 else 0.0,
		"pipes": 8 + (absi(KRand.mix32(h + 19)) % 5),
		"body_style": body,
		"metal_style": metal,
		"tint": tints[absi(KRand.mix32(h + 41)) % tints.size()],
		"base_style": base_styles[absi(KRand.mix32(h + 31)) % base_styles.size()],
		"comb_teeth": u.call(8) > 0.45,
		"flange_rings": u.call(9) > 0.42,
		"gold_inlays": u.call(10) > 0.50,
		"crown_spurs": u.call(11) > 0.45,
		"base_portal": u.call(12) > 0.35,
	}


static func _stone_mat(mats: Dictionary, dna: Dictionary, glow: String, state := "intact", cycle := "random") -> String:
	if cycle.begins_with("lunar") and mats.has("mega_lunar_cyan"):
		return "mega_lunar_cyan"
	if state == "ruined" or state == "semi":
		if glow == "amber" and mats.has("mega_ruined_amber"):
			return "mega_ruined_amber"
		if glow == "cyan" and mats.has("mega_ruined_cyan"):
			return "mega_ruined_cyan"
		if state == "ruined" and glow == "none" and absi(int(dna.get("seed", 0))) % 3 == 0 and mats.has("mega_ruined_cyan"):
			return "mega_ruined_cyan"
	if glow == "cyan" and mats.has("mega_glow_cyan"):
		return "mega_glow_cyan"
	if glow == "amber" and mats.has("mega_glow_amber"):
		return "mega_glow_amber"
	var bs := str(dna.get("body_style", "dark"))
	var k := "mega_" + bs
	if bs == "relief":
		k += "_" + str(dna.get("tint", "bone"))
	if mats.has(k):
		return k
	return "mega_inert" if mats.has("mega_inert") else "cyclopean"


static func _metal_mat(mats: Dictionary, key: String) -> String:
	if mats.has(key):
		return key
	return "mega_bronze" if mats.has("mega_bronze") else "timber_black"


static func draw_into(rec: Dictionary, mats: Dictionary, _chunk: Node3D, ground: Callable, B: KBuild, origin: Vector3) -> void:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var formation := str(rec.get("formation", "solo"))
	if formation.begins_with("circle"):
		formation = "circle"
	var state := str(rec.get("state", "intact"))
	var glow := str(rec.get("glow", "none"))
	var cycle := str(rec.get("cycle", "random"))
	var sc := clampf(float(rec.get("scale", 1.0)), 0.35, 2.2)
	var revered := bool(rec.get("revered", false))
	var dseed := int(rec.get("design_seed", KRand.hash_ints(8821, [int(round(x * 10.0)), int(round(z * 10.0))])))
	var sil := str(rec.get("sil", rec.get("arch", "")))
	var dna := design_dna(dseed, sil)
	if rec.has("tint"):   # the relief's colour, chosen by whoever places the stone beside others
		dna["tint"] = str(rec["tint"])

	var positions: Array = []   # [[local_x, local_z, local_yaw, tilt_roll, member_idx]]
	if formation == "twins":
		var sp := float(rec.get("spacing", 15.0)) * sc
		var cant := float(dna["cant"])
		positions.append([Vector3(-sp * 0.5, 0.0, 0.0), 0.0, -cant, 0])
		positions.append([Vector3(sp * 0.5, 0.0, 0.0), 0.0, cant, 1])
	elif formation == "triplets":
		var sp := float(rec.get("spacing", 16.0)) * sc
		positions.append([Vector3(-sp, 0.0, -2.5 * sc), 0.0, 0.0, 0])
		positions.append([Vector3(0.0, 0.0, 2.0 * sc), 0.0, 0.0, 1])
		positions.append([Vector3(sp, 0.0, -2.5 * sc), 0.0, 0.0, 2])
	elif formation == "circle":
		var cnt := maxi(4, int(rec.get("count", 7)))
		var rad := float(rec.get("radius", 19.0)) * (1.0 if rec.has("radius") else sc)
		for k in range(cnt):
			var a := TAU * float(k) / float(cnt)
			var lx := cos(a) * rad
			var lz := sin(a) * rad
			positions.append([Vector3(lx, 0.0, lz), atan2(-lx, -lz), -float(dna["cant"]), k])
	else:
		positions.append([Vector3.ZERO, 0.0, 0.0, 0])

	var rot_root := Basis(Vector3.UP, yaw)
	for entry: Array in positions:
		var lpos: Vector3 = entry[0]
		var lyaw: float = entry[1]
		var lcant: float = entry[2]
		var midx: int = entry[3]
		var wpos := Vector3(x, 0.0, z) + rot_root * lpos
		var m_yaw := yaw + lyaw
		var m_state := state
		# In twin/triplet groups, vary partial damage naturally if state == "semi"
		if state == "semi" and positions.size() >= 2 and midx % 2 == 1:
			m_state = "intact"
		_place_member(B, dna, mats, ground, wpos.x, wpos.z, m_yaw, lcant, midx, m_state, glow, cycle, sc, origin)

	if revered:
		var cy := float(ground.call(x, z))
		var hgt_span := KBuild.ground_span(ground, x, z, yaw, 7.0, 7.0)
		var foot_c := cy - hgt_span.x + 1.0
		var p_rad := (float(rec.get("radius", 19.0)) + 4.5) if formation == "circle" else (float(rec.get("spacing", 15.0)) * sc + 5.5 if formation != "solo" else 6.8 * sc)
		B.push(Transform3D(rot_root, Vector3(x, cy + 0.05, z) - origin))
		_keeper_precinct(B, mats, _stone_mat(mats, dna, glow, state, cycle), foot_c, p_rad)
		B.pop()


static func build(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var B := KBuild.new()
	draw_into(rec, mats, parent, ground, B, Vector3.ZERO)
	return B.commit(parent, mats, "Megalith_Proc")


static func _place_member(
	B: KBuild, dna: Dictionary, mats: Dictionary, ground: Callable,
	wx: float, wz: float, yaw: float, cant: float, midx: int,
	state: String, glow: String, cycle: String, sc: float, origin: Vector3
) -> void:
	var sm := _stone_mat(mats, dna, glow, state, cycle)
	var bm := _metal_mat(mats, str(dna["metal_style"]))
	var gm := bm if str(dna["body_style"]) in ["carved", "relief"] else _metal_mat(mats, "mega_gold")
	var w := float(dna["w"]) * sc
	var d := float(dna["d"]) * sc
	var hgt_span := KBuild.ground_span(ground, wx, wz, yaw, w * 1.35 + 1.5, d * 1.35 + 1.5)
	var gy := hgt_span.y + 0.05
	var foot := gy - hgt_span.x + 1.2

	if state == "buried":
		# Partially excavated: sink lower ~48-70% below terrain/vault floor + surround with excavation berm & shoring
		var bury := (0.46 + float((midx * 37 + int(dna["seed"])) % 5) * 0.06) * float(dna["h"]) * sc
		var r_dir := -1.0 if midx % 2 == 0 else 1.0
		var lean := 0.06 * r_dir + cant * 0.5
		B.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, lean), Vector3(wx, gy - bury, wz) - origin))
		_build_anatomy(B, dna, sm, bm, gm, mats, glow, state, cycle, sc, 0.2, 1.0, false)
		B.pop()
		# Spoil mound collar & occasional timber excavation prop frame around emergent shaft
		B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(wx, gy, wz) - origin))
		B.cone("drystone" if mats.has("drystone") else sm, 0.0, 0.0, -foot - 0.6, 0.42, w * 1.25, w * 0.78, 14, true, false, true)
		if midx % 3 == 0:
			var tm := "beam" if mats.has("beam") else bm
			for side: float in [-1.0, 1.0]:
				B.box(tm, Vector3(side * w * 0.62, 0.85, 0.0), Vector3(0.22, 1.9, 0.22), 0.0, true)
			B.box(tm, Vector3(0.0, 1.75, 0.0), Vector3(w * 1.35, 0.24, 0.28), 0.0, true)
		B.pop()
		return

	if state == "ruined":
		var h_stub := float(dna["h"]) * sc * (0.20 + float(midx % 3) * 0.05)
		B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(wx, gy, wz) - origin))
		B.frustum(sm, 0.0, 0.0, -foot, h_stub, w, d, w * 0.8, d * 0.8, true, true, false, bm)
		# Fallen fractured upper monolith half-buried in the soil
		var fall_yaw := 0.35 + float(midx) * 1.1
		B.push(_toppled(B, ground, origin, fall_yaw, 1.32, Vector3(w * 0.6, -0.35, d * 0.4), float(dna["h"]) * sc * 0.54))
		_build_anatomy(B, dna, sm, bm, gm, mats, "none", "ruined", cycle, sc * 0.72, 0.5, 0.75)
		B.pop()
		_fallen_blocks(B, sm, bm, int(dna["seed"]) + midx * 31, 4, w * 0.95, sc, ground, origin)
		B.pop()
		return

	var h_frac := 1.0 if state == "intact" else 0.68
	B.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, cant), Vector3(wx, gy, wz) - origin))
	_build_anatomy(B, dna, sm, bm, gm, mats, glow, state, cycle, sc, foot, h_frac)
	if state == "semi":
		B.push(_toppled(B, ground, origin, 0.75, 1.34, Vector3(-w * 0.9, -0.25, d * 0.7), float(dna["h"]) * sc * 0.36))
		B.frustum(sm, 0.0, 0.0, 0.0, float(dna["h"]) * sc * 0.36, w * 0.55, d * 0.55, w * 0.32, d * 0.32, true, true, false)
		B.pop()
		_fallen_blocks(B, sm, bm, int(dna["seed"]) + 17, 3, w * 0.85, sc, ground, origin)
	B.pop()


## Dispatches one of the 8 compositional procedural sculptural families plus modular appendages.
static func _build_anatomy(
	B: KBuild, dna: Dictionary, sm: String, bm: String, gm: String, mats: Dictionary,
	glow: String, state: String, cycle: String, sc: float, foot: float, h_frac: float, with_base := true
) -> void:
	var fam := str(dna["family"])
	var h := float(dna["h"]) * sc * h_frac
	var w := float(dna["w"]) * sc
	var d := float(dna["d"]) * sc
	var tap := float(dna["taper"])
	var asym := float(dna["asym"])

	if with_base:
		_add_base(B, dna, sm, bm, sc, foot, w, d)
	var body0 := _marks(B)

	match fam:
		"spomenik_fin":
			# Central recessed dark metallic spine + 4 bold cruciform concrete/stone fins & angled wings (ref 91a9cb0b)
			B.box(bm, Vector3(0.0, h * 0.5, 0.0), Vector3(w * 0.30, h, d * 0.36), 0.0, true)
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.30, 0.0, 0.0, h * 0.82, w * 0.28, d * 0.55, w * 0.16, d * 0.42, true, true, false)
				B.frustum(sm, 0.0, sgn * d * 0.32, 0.0, h * 0.92, w * 0.34, d * 0.30, w * 0.22, d * 0.18, true, true, false)
				# Angled upper wing blades
				B.push(Transform3D(Basis(Vector3.FORWARD, sgn * 0.20), Vector3(sgn * w * 0.32, h * 0.58, 0.0)))
				B.box(sm, Vector3.ZERO, Vector3(w * 0.22, h * 0.36, d * 0.38), 0.0, false)
				B.pop()
		"organ_pipes":
			# 8-12 closely bundled vertical basalt/iron shafts of varying heights with splayed root struts (ref 618a7f7f)
			var np := int(dna["pipes"])
			var step_w := w * 0.85 / float(np)
			for i in range(np):
				var t := float(i) / maxf(1.0, float(np - 1)) - 0.5
				var u := KRand.unit(KRand.hash_ints(int(dna["seed"]), [i * 19]))
				var ph := h * (0.62 + 0.38 * (1.0 - absf(t)) + 0.14 * u)
				var px := t * w * 0.82
				var pz := (u - 0.5) * d * 0.45
				B.frustum(sm, px, pz, 0.0, ph, step_w * 0.92, step_w * 0.92, step_w * 0.62, step_w * 0.62, i % 2 == 0, true, false)
				if i % 2 == 0:
					var sgn := -1.0 if px < 0.0 else 1.0
					B.ramp(sm, Vector3(px + sgn * step_w * 2.2, 0.2, pz), Vector3(px, ph * 0.18, pz), step_w * 0.8, 0.55 * sc, 0.0, "", true)
		"flared_beacon":
			# Four tall separated pylons with deep vertical light-cleft & flared base collar (refs fbdb490f, 28160fd2)
			for gx: float in [-1.0, 1.0]:
				for gz: float in [-1.0, 1.0]:
					B.frustum(sm, gx * w * 0.26, gz * d * 0.24, 0.0, h, w * 0.34, d * 0.34, w * 0.24 * tap, d * 0.24 * tap, true, true, false)
			B.cone(sm, 0.0, 0.0, -foot * 0.5, h * 0.18, w * 0.98, w * 0.48, 16, true, true, true)
		"winged_totem":
			# Central stepped pier + connected cantilevered wing brackets enclosing tall vertical voids + upper portal (ref f429a3d3)
			B.frustum(sm, 0.0, 0.0, 0.0, h, w * 0.42, d * 0.65, w * 0.34, d * 0.54, true, true, false)
			for sgn: float in [-1.0, 1.0]:
				B.box(sm, Vector3(sgn * w * 0.36, h * 0.22, 0.0), Vector3(w * 0.46, h * 0.14, d * 0.34), 0.0, true)
				B.box(sm, Vector3(sgn * w * 0.44, h * 0.72, 0.0), Vector3(w * 0.42, h * 0.26, d * 0.38), 0.0, true)
				B.box(sm, Vector3(sgn * w * 0.54, h * 0.48, 0.0), Vector3(w * 0.16, h * 0.64, d * 0.34), 0.0, true)
				B.box(bm, Vector3(sgn * w * 0.42, h * 0.85, 0.0), Vector3(w * 0.46, 0.28 * sc, d * 0.42), 0.0, false)
			# Upper square recessed portal frame
			B.box(bm, Vector3(0.0, h * 0.86, d * 0.30), Vector3(w * 0.24, w * 0.24, 0.32 * sc), 0.0, false)
		"louvred_cutout":
			# Stepped asymmetric brutalist monolith with large open bay void & side comb louvers (ref 9481bde6)
			B.box(sm, Vector3(asym * w * 0.15, h * 0.16, 0.0), Vector3(w * 0.92, h * 0.32, d * 0.75), 0.0, true)
			B.box(sm, Vector3(w * 0.26, h * 0.58, 0.0), Vector3(w * 0.36, h * 0.68, d * 0.68), 0.0, true)
			B.box(sm, Vector3(-w * 0.04, h * 0.92, 0.0), Vector3(w * 0.96, h * 0.14, d * 0.68), 0.0, true)
			# Vertical louvre mullions inside cutout bay
			for k in range(3):
				var lx := lerpf(-w * 0.32, w * 0.04, float(k) / 2.0)
				B.box(bm, Vector3(lx, h * 0.58, 0.0), Vector3(0.24 * sc, h * 0.56, d * 0.54), 0.0, false)
			for step_i in range(6):
				var sy := lerpf(h * 0.38, h * 0.84, float(step_i) / 5.0)
				B.box(sm, Vector3(-w * 0.44, sy, 0.0), Vector3(w * 0.28, 0.42 * sc, d * 0.62), 0.0, false)
		"oculus_dish":
			# Pierced oculus portal or concentric stepped bronze ring-dish + notched crown spurs (refs ac04542e, 2e344525)
			B.frustum(sm, 0.0, 0.0, 0.0, h * 0.42, w, d * 0.62, w * 0.90, d * 0.54, true, true, false)
			var cy := h * 0.64
			B.box(sm, Vector3(-w * 0.34, cy, 0.0), Vector3(w * 0.24, h * 0.44, d * 0.52), 0.0, true)
			B.box(sm, Vector3(w * 0.34, cy, 0.0), Vector3(w * 0.24, h * 0.44, d * 0.52), 0.0, true)
			B.box(sm, Vector3(0.0, h * 0.90, 0.0), Vector3(w * 0.88, h * 0.16, d * 0.52), 0.0, true)
			for k in range(10):
				var a := TAU * float(k) / 10.0
				B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), Vector3(cos(a) * w * 0.24, cy + sin(a) * w * 0.24, 0.0)))
				B.box(bm, Vector3.ZERO, Vector3(w * 0.16, 0.28 * sc, d * 0.64), 0.0, false)
				B.pop()
		"stacked_core":
			# Irregular brutalist stacked pillar clusters anchored smoothly around a glowing central split (refs 9b8a830a, d545efe4)
			var cleft := (asym * 0.25 + 0.1) * w * 0.12
			B.box(bm, Vector3(0.0, h * 0.35, 0.0), Vector3(w * 0.45, h * 0.70, d * 0.45), 0.0, true)
			for i in range(6):
				var hk := KRand.hash_ints(int(dna["seed"]), [i * 41 + 5])
				var ang := float(i) * (TAU / 6.0) + KRand.unit(hk) * 0.4
				var r := w * (0.16 + KRand.unit(KRand.mix32(hk + 1)) * 0.12)
				var bh := h * (0.58 + KRand.unit(KRand.mix32(hk + 2)) * 0.42)
				var bw := w * (0.30 + KRand.unit(KRand.mix32(hk + 3)) * 0.14)
				B.box(sm, Vector3(cos(ang) * r + cleft, bh * 0.5, sin(ang) * r * 0.7), Vector3(bw, bh, bw * 0.85), 0.0, true)
		"crown_halo":
			# Twin bronze-ribbed piers cradling a concentric overhead halo ring + inner sight-bore
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.34, 0.0, 0.0, maxf(h * 0.66, h * 0.74 - w * 0.19), w * 0.30, d * 0.48, w * 0.24, d * 0.40, true, true, false)
				B.box(bm, Vector3(sgn * w * 0.34, h * 0.46, 0.0), Vector3(w * 0.34, 0.30 * sc, d * 0.52), 0.0, false)
			var halo_cy := h * 0.74
			var hr := w * 0.42
			for k in range(12):
				var a := TAU * float(k) / 12.0
				B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), Vector3(cos(a) * hr, halo_cy + sin(a) * hr, 0.0)))
				B.box(bm, Vector3.ZERO, Vector3(hr * 0.58, 0.34 * sc, d * 0.42), 0.0, false)
				B.box(sm, Vector3(0.0, -0.24 * sc, 0.0), Vector3(hr * 0.54, 0.24 * sc, d * 0.34), 0.0, false)
				B.pop()
		"wafer_caged":
			# Stratified notched capacitor wafer stack clamped inside dark flanking piers
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.36, 0.0, 0.0, h, w * 0.26, d * 0.54, w * 0.22, d * 0.46, true, true, false)
			for wi in range(8):
				var wy := h * (0.14 + float(wi) * 0.095)
				var wm := bm if wi % 2 == 0 else sm
				B.box(wm, Vector3(0.0, wy, 0.0), Vector3(w * 0.54, h * 0.055, d * 0.62), 0.0, wi < 2)
		"tuning_fork":
			# Tapered twin alloy-stone blades rising cleanly on splayed root legs around an acoustic cleft
			B.box(bm, Vector3(0.0, h * 0.16, 0.0), Vector3(w * 0.78, h * 0.28, d * 0.52), 0.0, true)
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.24, 0.0, h * 0.24, h * 1.02, w * 0.28, d * 0.46, w * 0.12, d * 0.26, true, true, false)
				B.box(gm if bool(dna["gold_inlays"]) else bm, Vector3(sgn * w * 0.16, h * 0.66, 0.0), Vector3(0.14 * sc, h * 0.54, d * 0.30), 0.0, false)
		"circuit_spire":
			# Planar alloy blade spire with concentric target oculus rings & louver vanes
			B.frustum(sm, 0.0, 0.0, 0.0, h * 1.06, w * 0.56, d * 0.34, w * 0.22, d * 0.20, true, true, false)
			for sgn: float in [-1.0, 1.0]:
				B.box(bm, Vector3(sgn * w * 0.30, h * 0.48, 0.0), Vector3(w * 0.22, h * 0.62, 0.24 * sc), 0.0, false)
			for k in range(8):
				var a := TAU * float(k) / 8.0
				B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), Vector3(cos(a) * w * 0.24, h * 0.62 + sin(a) * w * 0.24, d * 0.16)))
				B.box(bm, Vector3.ZERO, Vector3(w * 0.22, 0.22 * sc, 0.26 * sc), 0.0, false)
				B.pop()
		"gouged_chevron":
			# Dark gouged monolith bitten by diagonal pale structural chevron ribs
			B.frustum(sm, 0.0, 0.0, 0.0, h, w * 0.74, d * 0.66, w * 0.48, d * 0.44, true, true, false)
			for ci in range(4):
				var cy := h * (0.24 + float(ci) * 0.17)
				for sgn: float in [-1.0, 1.0]:
					B.push(Transform3D(Basis(Vector3.BACK, sgn * 0.52), Vector3(sgn * w * 0.18, cy, 0.0)))
					B.box(bm, Vector3.ZERO, Vector3(w * 0.42, 0.32 * sc, d * 0.72), 0.0, false)
					B.pop()
		"helical_shell":
			# Spiraling twisted double-ribbon shell enclosing an interior luminous helix void
			for k in range(10):
				var t := float(k) / 9.0
				var a := t * TAU * 0.85
				var ry := t * h * 0.92
				for arm: float in [0.0, PI]:
					var pa := a + arm
					B.push(Transform3D(Basis(Vector3.UP, pa), Vector3(cos(pa) * w * 0.26, ry + h * 0.06, sin(pa) * d * 0.26)))
					B.box(sm if k % 2 == 0 else bm, Vector3.ZERO, Vector3(w * 0.28, h * 0.14, d * 0.22), 0.0, k < 3)
					B.pop()
		"cycladic_idol":
			# Faceted geometric torso + angular shoulder shelf + tall flat Cycladic head crest
			B.frustum(sm, 0.0, 0.0, 0.0, h * 0.58, w * 0.82, d * 0.58, w * 0.66, d * 0.46, true, true, false)
			B.box(sm, Vector3(0.0, h * 0.64, 0.0), Vector3(w * 0.28, h * 0.14, d * 0.36), 0.0, true)
			B.frustum(sm, 0.0, 0.0, h * 0.68, h * 1.02, w * 0.46, d * 0.40, w * 0.36, d * 0.30, true, true, false)
			B.box(bm, Vector3(0.0, h * 0.86, d * 0.18), Vector3(0.26 * sc, h * 0.20, 0.22 * sc), 0.0, false)
		"star_spindle":
			# 6-fin tapered biconical bronze-core star spindle balanced on slender root struts
			B.cone(bm, 0.0, 0.0, 0.0, h * 0.48, w * 0.14, w * 0.46, 12, true, true, true)
			B.cone(sm, 0.0, 0.0, h * 0.48, h * 1.02, w * 0.46, w * 0.10, 12, true, true, true)
			for fi in range(6):
				var fa := TAU * float(fi) / 6.0
				B.push(Transform3D(Basis(Vector3.UP, fa), Vector3(cos(fa) * w * 0.24, h * 0.48, sin(fa) * w * 0.24)))
				B.box(bm, Vector3.ZERO, Vector3(w * 0.34, h * 0.72, 0.20 * sc), 0.0, fi < 2)
				B.pop()
		"helical_flute":
			# Serrated twisted scalloped column rotating up its full height
			for fi in range(11):
				var fy := h * float(fi) / 11.0
				var fa := float(fi) * 0.42
				var r_sc := lerpf(1.0, tap, float(fi) / 11.0)
				B.push(Transform3D(Basis(Vector3.UP, fa), Vector3(0.0, fy + h * 0.045, 0.0)))
				B.box(sm if fi % 3 != 0 else bm, Vector3.ZERO, Vector3(w * 0.54 * r_sc, h * 0.11, d * 0.40 * r_sc), 0.0, fi < 4)
				B.pop()
		"poem_stack":
			# Interlocking dovetailed stepped blocks pierced by geometric keyhole windows
			for bi in range(5):
				var by := h * (0.10 + float(bi) * 0.18)
				var sx := -w * 0.12 if bi % 2 == 0 else w * 0.12
				B.box(sm if bi % 2 == 0 else bm, Vector3(sx, by, 0.0), Vector3(w * 0.70, h * 0.19, d * 0.54), 0.0, bi < 2)
		"reliquary_lantern":
			# Blued-iron lantern housing with bowed bronze eave awning, disc bosses, and roof needle finial
			B.frustum(sm, 0.0, 0.0, 0.0, h * 0.62, w * 0.68, d * 0.68, w * 0.58, d * 0.58, true, true, false)
			B.cone(bm, 0.0, 0.0, h * 0.60, h * 0.78, w * 0.96, w * 0.54, 14, true, true, true)
			B.cone(bm, 0.0, 0.0, h * 0.76, h * 1.04, w * 0.22, w * 0.06, 10, true, true, true)
		"labyrinth_cubes":
			# Stacked offset brutalist basalt relief cubes joined on a central core
			B.box(bm, Vector3(0.0, h * 0.45, 0.0), Vector3(w * 0.34, h * 0.88, d * 0.34), 0.0, true)
			for ci in range(4):
				var hk := KRand.hash_ints(int(dna["seed"]), [ci * 29 + 3])
				var ox := (KRand.unit(hk) - 0.5) * w * 0.48
				var oz := (KRand.unit(KRand.mix32(hk + 1)) - 0.5) * d * 0.42
				var cw := w * lerpf(0.46, 0.72, KRand.unit(KRand.mix32(hk + 2)))
				B.box(sm, Vector3(ox, h * (0.18 + float(ci) * 0.21), oz), Vector3(cw, h * 0.22, cw * 0.9), 0.0, ci < 2)
		"kerf_grid":
			# Massive saw-cut monolith incised with deep horizontal & vertical glowing kerf trenches
			B.frustum(sm, 0.0, 0.0, 0.0, h, w * 0.82, d * 0.56, w * 0.68, d * 0.46, true, true, false)
			for ki in range(4):
				B.box(bm, Vector3(0.0, h * (0.24 + float(ki) * 0.18), 0.0), Vector3(w * 0.86, 0.22 * sc, d * 0.60), 0.0, false)
			for kv: float in [-w * 0.18, 0.0, w * 0.18]:
				B.box(bm, Vector3(kv, h * 0.52, 0.0), Vector3(0.20 * sc, h * 0.76, d * 0.60), 0.0, false)
		_:
			# "cast_pillar": Cylindrical/chamfered dark cast column with horizontal flange collars & gold plates (refs 9839473b, 495c0d5f, 39a1e71f)
			B.cone(sm, 0.0, 0.0, 0.0, h, w * 0.34, w * 0.31 * tap, 14, true, true, true)
			for r_i in range(4):
				var ry := h * (0.24 + float(r_i) * 0.10)
				B.cone(bm, 0.0, 0.0, ry, ry + 0.26 * sc, w * 0.42, w * 0.40, 14, false, true, true)
			for k in range(3):
				B.box(gm if bool(dna["gold_inlays"]) else bm, Vector3(w * 0.18, h * (0.35 + k * 0.22), w * 0.22), Vector3(w * 0.28, h * 0.12, 0.26 * sc), 0.0, false)

	_cleft(B, mats, glow, state, cycle, str(fam), h, w, sc, body0)

	# Modular secondary Ancient embellishments, each seated on the surface the kind actually has (kmegalith_check.gd)
	if bool(dna["flange_rings"]) and fam != "cast_pillar":
		B.box(bm, Vector3(0.0, h * 0.46, 0.0), Vector3(w * 0.98, 0.34 * sc, d * 0.78), 0.0, false)
	if bool(dna["gold_inlays"]) and fam == "oculus_dish":
		# across the lintel: a bar up one pier, beside the ring, read as a letter of the Latin alphabet
		var lz := _face_z(B, body0, _marks(B), 0.0, h * 0.90, 1.0)
		if lz != -INF:
			B.box(gm, Vector3(0.0, h * 0.90, lz + 0.04 * sc), Vector3(w * 0.56, h * 0.07, 0.18 * sc), 0.0, false)
	elif bool(dna["gold_inlays"]):
		var all := _marks(B)
		# beside the cleft when it glows, so the plate does not cover it
		var first := w * 0.22 if glow != "none" else 0.0
		for px: float in [first, w * 0.26, -w * 0.26, w * 0.12, -w * 0.12]:
			var front := -INF
			var hits := 0
			var low := 4
			var high := 0
			for k in range(5):
				var z := _face_z(B, body0, all, px, h * (0.62 + 0.06 * float(k)), 1.0)
				if z != -INF:
					hits += 1
					front = maxf(front, z)
					low = mini(low, k)
					high = maxi(high, k)
			if hits >= 3:
				# only as tall as the stone behind it, so it does not stand up past a shorter pillar
				var y0 := h * (0.60 + 0.06 * float(low))
				var y1 := h * (0.64 + 0.06 * float(high))
				B.box(gm, Vector3(px, (y0 + y1) * 0.5, front + 0.04 * sc), Vector3(w * 0.16, y1 - y0, 0.18 * sc), 0.0, false)
				break
	if bool(dna["comb_teeth"]):
		var all := _marks(B)
		for ti in range(5):
			var ty := h * (0.32 + float(ti) * 0.12)
			for tz: float in [0.0, d * 0.24, -d * 0.24, d * 0.12]:
				var reach := _hit(B, body0, all, Vector3(-w * 3.0, ty, tz), Vector3.RIGHT)
				if reach != INF:
					B.box(bm, Vector3(-w * 3.0 + reach - 0.15 * sc, ty, tz), Vector3(0.45 * sc, 0.28 * sc, 0.45 * sc), 0.0, false)
					break
	if bool(dna["crown_spurs"]) and h_frac > 0.85 and fam != "stacked_core" and fam != "organ_pipes":
		var all := _marks(B)
		for sgn: float in [-1.0, 1.0]:
			var top := -INF
			var at := Vector2.ZERO
			for fx: float in [0.24, 0.34, 0.14, 0.42, 0.06]:
				for tz: float in [0.0, d * 0.24, -d * 0.24]:
					var reach := _hit(B, body0, all, Vector3(sgn * w * fx, h * 2.0, tz), Vector3.DOWN)
					if reach != INF and h * 2.0 - reach > top + 0.05:
						top = h * 2.0 - reach
						at = Vector2(sgn * w * fx, tz)
			if top >= h * 0.5:
				B.box(sm, Vector3(at.x, top + 0.75 * sc, at.y), Vector3(0.52 * sc, 1.8 * sc, 0.52 * sc), 0.0, false)
	if bool(dna["base_portal"]):
		var all := _marks(B)
		var front := -INF
		for py: float in [0.9, 1.45, 2.2]:
			front = maxf(front, _face_z(B, body0, all, 0.0, py * sc, 1.0))
		var pz := front + 0.12 * sc if front > 0.0 else d * 0.40
		B.box(bm, Vector3(0.0, 1.45 * sc, pz), Vector3(1.6 * sc, 2.7 * sc, 0.45 * sc), 0.0, true)


## where each material's triangle list ends now: the bounds of a surface search
static func _marks(B: KBuild) -> Dictionary:
	var out := {}
	for k: String in B.parts.keys():
		out[k] = (B.parts[k]["v"] as Array).size()
	return out


## distance along a ray (current frame) to the first triangle added between two marks, or INF
static func _hit(B: KBuild, from_mark: Dictionary, to_mark: Dictionary, from: Vector3, dir: Vector3) -> float:
	var t := B.xf()
	var o := t * from
	var u := (t.basis * dir).normalized()
	var best := INF
	for k: String in to_mark.keys():
		var v: Array = B.parts[k]["v"]
		for i in range(int(from_mark.get(k, 0)), int(to_mark[k]), 3):
			var p: Variant = Geometry3D.ray_intersects_triangle(o, u, v[i], v[i + 1], v[i + 2])
			if p != null:
				best = minf(best, o.distance_to(p))
	return best


## the z of the outermost face at (x, y), looking in from the front (side 1) or the back (side -1), as side * z; -INF if none
static func _face_z(B: KBuild, from_mark: Dictionary, to_mark: Dictionary, x: float, y: float, side: float) -> float:
	var far := 200.0
	var reach := _hit(B, from_mark, to_mark, Vector3(x, y, side * far), Vector3(0.0, 0.0, -side))
	return -INF if reach == INF else far - reach


static func _add_base(B: KBuild, dna: Dictionary, sm: String, bm: String, sc: float, foot: float, w: float, d: float) -> void:
	var bs := str(dna["base_style"])
	if bs == "saucer":
		B.cone(bm, 0.0, 0.0, -foot, 0.55 * sc, w * 1.15, w * 0.92, 16, true, true, true)
	elif bs == "flared_roots":
		B.frustum(bm, 0.0, 0.0, -foot, 0.45 * sc, w * 1.35, d * 1.25, w * 1.05, d * 0.98, true, true, false)
	elif bs == "twin_feet":
		B.frustum(bm, -w * 0.28, 0.0, -foot, 0.55 * sc, w * 0.42, d * 0.95, w * 0.36, d * 0.85, true, true, false)
		B.frustum(bm, w * 0.28, 0.0, -foot, 0.55 * sc, w * 0.42, d * 0.95, w * 0.36, d * 0.85, true, true, false)
	elif bs == "stepped":
		B.frustum(sm, 0.0, 0.0, -foot, 0.35 * sc, w * 1.45, d * 1.35, w * 1.38, d * 1.28, true, true, false)
		B.frustum(bm, 0.0, 0.0, 0.35 * sc, 0.72 * sc, w * 1.18, d * 1.10, w * 1.12, d * 1.04, true, true, false)
	else:
		B.frustum(bm, 0.0, 0.0, -foot, 0.4 * sc, w * 1.18, d * 1.12, w * 1.08, d * 1.02, true, true, false)


## the glowing cleft: a core down the middle where the kind has an open split, and strips on both faces wherever stone
## closes over it (or the kind has no split), so every glowing megalith shows it
static func _cleft(B: KBuild, mats: Dictionary, glow: String, state: String, cycle: String, fam: String, h: float, w: float,
		sc: float, body0: Dictionary) -> void:
	if glow == "none":
		return
	var slit_k := "mega_slit_amber" if glow == "amber" else "mega_slit_cyan"
	if cycle.begins_with("lunar"):
		slit_k = "mega_slit_lunar"
	elif state == "ruined" or state == "semi":
		slit_k = "mega_slit_ruined_amber" if glow == "amber" else "mega_slit_ruined_cyan"
	if not mats.has(slit_k):
		return
	var split := {"flared_beacon": 0.82, "stacked_core": 0.72, "crown_halo": 0.64, "wafer_caged": 0.88, "tuning_fork": 0.90, "circuit_spire": 0.92, "helical_shell": 0.86, "star_spindle": 0.85, "helical_flute": 0.78, "poem_stack": 0.82, "reliquary_lantern": 0.58, "labyrinth_cubes": 0.78, "kerf_grid": 0.86}
	var body := _marks(B)
	var hc := h * float(split.get(fam, 0.82))
	if split.has(fam):
		B.box(slit_k, Vector3(0.0, hc * 0.44 - 0.1, 0.0), Vector3(0.28 * sc, hc * 0.88 + 0.2, 0.42 * sc), 0.0, false)
	var seg := hc * 0.72 / 10.0
	for i in range(10):
		var y0 := hc * 0.16 + seg * float(i)
		for side: float in [-1.0, 1.0]:
			var face := -INF
			for f: float in [0.15, 0.5, 0.85]:
				face = maxf(face, _face_z(B, body0, body, 0.0, y0 + seg * f, side))
			if face > 0.23 * sc:
				B.box(slit_k, Vector3(0.0, y0 + seg * 0.5, side * (face - 0.07 * sc)), Vector3(0.28 * sc, seg, 0.22 * sc), 0.0, false)


## Draws a Wayside Eye-Stone milestone (standing carved basalt stele, concentric eye-boss, glowing pupil slit,
## ribbon-offering notch, and volumetric collider) from ley_lines_scope.json.
static func draw_eye_stone(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin := Vector3.ZERO) -> void:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var glow := str(rec.get("glow", "none"))
	var sc := clampf(float(rec.get("scale", 1.0)), 0.5, 2.5)
	var dseed := int(rec.get("design_seed", KRand.hash_ints(9913, [int(round(x * 10.0)), int(round(z * 10.0))])))
	var h := KRand.hash_ints(9917, [dseed])
	var dna := {"seed": dseed, "body_style": "dark"}
	var sm := _stone_mat(mats, dna, glow, "semi", "random")
	var bm := _metal_mat(mats, "mega_bronze")
	var gm := _metal_mat(mats, "mega_gold")
	var w := 1.45 * sc
	var d := 0.85 * sc
	var ht := (3.1 + KRand.unit(h) * 0.9) * sc
	var span := KBuild.ground_span(ground, x, z, yaw, w * 1.1, d * 1.1)
	var gy := span.y + 0.04
	var foot := gy - span.x + 0.8
	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, gy, z) - origin))
	B.frustum(sm, 0.0, 0.0, -foot, ht + foot, w, d, w * 0.72, d * 0.68, true, true, false, bm)
	# Concentric eye-boss framing + glowing pupil slit
	B.box(bm, Vector3(0.0, ht * 0.68, 0.0), Vector3(w * 0.78, w * 0.44, d * 0.78), 0.0, false)
	B.box(gm, Vector3(0.0, ht * 0.68, d * 0.36), Vector3(w * 0.42, w * 0.24, 0.14 * sc), 0.0, false)
	if glow != "none":
		var sk := "mega_slit_amber" if glow == "amber" else "mega_slit_cyan"
		if mats.has(sk):
			B.box(sk, Vector3(0.0, ht * 0.68, d * 0.39), Vector3(0.16 * sc, w * 0.18, 0.12 * sc), 0.0, false)
	# Offering lip for wool ribbons
	B.box(sm, Vector3(0.0, ht * 0.42, d * 0.36), Vector3(w * 0.72, 0.22 * sc, 0.34 * sc), 0.0, false)
	B.pop()


## how far the ground under a point of the current frame lies from where the flat-ground layout assumes it
static func _drop(B: KBuild, ground: Callable, origin: Vector3, at: Vector3) -> float:
	var wp := B.xf() * Vector3(at.x, 0.0, at.z) + origin
	return float(ground.call(wp.x, wp.z)) + 0.05 - wp.y


## the frame of a toppled shaft of length len: yawed, laid over by roll, set on the ground and tipped with its slope
static func _toppled(B: KBuild, ground: Callable, origin: Vector3, yaw: float, roll: float, at: Vector3, length: float) -> Transform3D:
	var y0 := _drop(B, ground, origin, at)
	var y1 := _drop(B, ground, origin, at + Basis(Vector3.UP, yaw) * Vector3(-length, 0.0, 0.0))
	return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll - atan2(y1 - y0, length)), at + Vector3(0.0, y0, 0.0))


static func _fallen_blocks(B: KBuild, sm: String, bm: String, seed: int, count: int, rad: float, sc: float,
		ground: Callable, origin: Vector3) -> void:
	for k in range(count):
		var hk := KRand.hash_ints(seed, [k + 91])
		var a := float(k) * (TAU / maxf(1.0, float(count))) + KRand.unit(hk) * 0.5
		var r := rad + KRand.unit(KRand.mix32(hk + 1)) * 2.5 * sc
		var sz := (1.0 + KRand.unit(KRand.mix32(hk + 2)) * 1.3) * sc
		var yaw2 := KRand.unit(KRand.mix32(hk + 3)) * TAU
		B.push(Transform3D(Basis(Vector3.UP, yaw2) * Basis(Vector3.RIGHT, 0.35), Vector3(cos(a) * r, -0.18 + _drop(B, ground, origin, Vector3(cos(a) * r, 0.0, sin(a) * r)), sin(a) * r)))
		B.box(sm, Vector3(0.0, sz * 0.35, 0.0), Vector3(sz * 1.4, sz * 0.8, sz), 0.0, true)
		if k % 2 == 0:
			B.box(bm, Vector3(0.0, sz * 0.76, 0.0), Vector3(sz * 0.9, 0.25 * sc, sz * 0.9), 0.0, false)
		B.pop()


# Hill Talei keeper precinct around revered capital Megalith sets (works for solo, twins, triplets, or rare circle)
static func _keeper_precinct(B: KBuild, mats: Dictionary, sm: String, foot: float, r: float) -> void:
	var fl := "flags" if mats.has("flags") else sm
	var dr := "drystone" if mats.has("drystone") else sm
	var tr := "tombrock" if mats.has("tombrock") else sm
	var ash := "ashlar" if mats.has("ashlar") else sm
	var cap_mat := "drystone_teal" if mats.has("drystone_teal") else sm
	if r <= 12.0:
		B.cone(fl, 0.0, 0.0, -foot, 0.16, r + 1.4, r + 1.0, 28, true, false, true)
	else:
		# For wide circles, build an annular flagstone walk around the perimeter rather than spanning the whole hill slope
		B.shell(fl, 0.0, 0.0, -foot, 0.16, r + 1.8, r + 1.6, r - 2.2, r - 2.0, 32, 0.0, 0.0, true, false)
	B.shell(dr, 0.0, 0.0, 0.12, 0.82, r + 1.0, r + 0.95, r + 0.45, r + 0.40, 28, PI * 0.5, 0.20, true, true)
	B.box(tr, Vector3(0.0, 0.62, r + 2.0), Vector3(1.8, 0.9, 1.1), 0.0, true)
	for sgn: float in [-1.0, 1.0]:
		B.box(ash, Vector3(sgn * 2.4, 1.25, r + 1.5), Vector3(0.75, 2.2, 0.35), 0.0, true)
		B.box(cap_mat, Vector3(sgn * 2.4, 2.25, r + 1.5), Vector3(0.82, 0.35, 0.40), 0.0, false)
