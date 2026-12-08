extends RefCounted
## Krator Procedural Ancient Megaliths (LORE.md §4; kits/hill-talei/PLAN.md §3):
## Compositional generator for mixed metal-stone monuments scattered spottily across Krator and
## concentrated in the Hill Talei upland. No two sets are ever alike: every design_seed rolls a distinct
## sculptural anatomy (8 brutalist/Ancient families, continuous proportions, base flares, metal ribs/gold
## inlays/flanges/comb teeth) that renders either solo, as identical twins or triplets, or (very rarely)
## as an identical stone circle (including the partially excavated buried circle beneath Tiguantin Viejo).
## Every solid passes through kmega_solids.gd, which wears its corners by the record's "wear" (0..1; the state sets it if
## left out), breaks the semi and ruined states along a jagged line and seats the pieces on a rubble heap.
## Built via KBuild: 100% volumetric collision (0 trimesh, 0 Label3D, clockwise winding verified).

const KBuild := preload("res://krator/kbuild.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KSolids := preload("res://krator/kmega_solids.gd")
const KInlay := preload("res://krator/kmega_inlay.gd")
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


## each kind's own proportions, so no two read alike at a distance: height, width and depth against the seed's roll, then
## the width it covers (x w), and the footprint its base must carry (x = w * [4]; z = w * [5] + d * [6])
const SHAPE := {
	"spomenik_fin": [1.00, 1.10, 1.00, 2.55, 0.70, 0.00, 1.00],
	"organ_pipes": [0.75, 1.90, 0.75, 1.10, 1.05, 0.00, 0.80],
	"flared_beacon": [0.95, 1.15, 1.20, 1.70, 1.45, 1.45, 0.00],
	"winged_totem": [0.92, 1.10, 0.90, 2.75, 0.80, 0.00, 0.75],
	"louvred_cutout": [0.72, 2.00, 0.75, 1.05, 1.02, 0.00, 1.05],
	"oculus_dish": [0.78, 1.45, 0.80, 1.10, 0.85, 0.00, 0.95],
	"stacked_core": [0.68, 1.50, 1.40, 1.40, 1.30, 1.10, 0.00],
	"cast_pillar": [1.25, 1.00, 1.00, 1.45, 0.90, 0.90, 0.00],
	"crown_halo": [1.05, 1.40, 0.90, 1.25, 1.05, 0.00, 0.60],
	"wafer_caged": [0.82, 1.30, 1.20, 1.35, 0.80, 0.00, 0.90],
	"tuning_fork": [1.15, 1.20, 0.90, 1.95, 0.95, 0.00, 0.70],
	"circuit_spire": [1.45, 0.80, 0.70, 1.40, 0.65, 0.00, 0.60],
	"gouged_chevron": [1.05, 1.30, 1.00, 1.50, 0.92, 0.00, 1.10],
	"helical_shell": [0.95, 1.40, 1.40, 1.45, 1.40, 1.40, 0.00],
	"cycladic_idol": [0.95, 1.30, 0.80, 1.40, 0.60, 0.00, 0.80],
	"star_spindle": [0.85, 1.40, 1.40, 2.10, 1.35, 1.35, 0.00],
	"helical_flute": [1.20, 1.25, 1.20, 1.45, 1.40, 1.40, 0.00],
	"poem_stack": [0.85, 1.30, 1.20, 2.00, 1.50, 0.00, 0.85],
	"reliquary_lantern": [0.68, 1.40, 1.40, 1.80, 0.85, 0.85, 0.00],
	"labyrinth_cubes": [0.62, 2.20, 1.00, 1.10, 1.08, 0.00, 1.00],
	"kerf_grid": [0.94, 1.95, 0.95, 1.10, 1.08, 0.00, 1.05],
}
## which kinds take which of the seed's trim (a flange bar or crown horns would spoil most outlines)
const FLANGED := ["crown_halo", "stacked_core"]
const SPURRED := ["kerf_grid", "cast_pillar"]
const NO_PLATE := ["flared_beacon", "star_spindle", "reliquary_lantern", "tuning_fork", "kerf_grid", "gouged_chevron"]


# sizes in metres that do not grow with scale: what makes a big stone read big
const FOOT := 1.25        # how far the body and base reach below the floor
const COURSE := 0.9       # a footing course
const TREAD := 0.8        # how far each footing course stands out past the one above


## the base of a design: its style and its half extents at the ground
static func _base_dims(dna: Dictionary, fp: Vector2) -> Dictionary:
	var w := fp.x
	var d := fp.y
	var bs := str(dna["base_style"])
	if bs == "saucer" and maxf(w, d) > minf(w, d) * 1.9:
		bs = "plinth"   # a disc under a long thin kind would be mostly empty ground
	if bs == "saucer":
		var r := sqrt(w * w + d * d) * 0.5
		return {"style": bs, "half": Vector2(r * 1.28, r * 1.28), "round": true}
	var of: Array = {"flared_roots": [0.675, 0.675], "twin_feet": [0.58, 0.60], "stepped": [0.70, 0.70], "plinth": [0.60, 0.60]}[bs]
	return {"style": bs, "half": Vector2(w * float(of[0]), d * float(of[1])), "round": false}


## courses stepping down and out under the base until the last one meets the ground; none on the flat. Drawn about the
## megalith's floor (world y gy), unleaned. Returns how many
static func _footing(B: KBuild, key: String, ground: Callable, wx: float, wz: float, yaw: float, gy: float, dims: Dictionary) -> int:
	var half: Vector2 = dims["half"]
	var low := KBuild.ground_span(ground, wx, wz, yaw, half.x, half.y).x - gy
	var top := 0.0
	var n := 0
	while top - low > COURSE and n < 14:
		n += 1
		top = -COURSE * float(n)
		var h := half + Vector2.ONE * (TREAD * float(n))
		low = KBuild.ground_span(ground, wx, wz, yaw, h.x, h.y).x - gy
		var bottom := minf(low, top - COURSE) - 0.4
		if bool(dims["round"]):
			B.cone(key, 0.0, 0.0, bottom, top, h.x + 0.1, h.x, 20, true, false, true)
		else:
			B.frustum(key, 0.0, 0.0, bottom, top, h.x * 2.0 + 0.2, h.y * 2.0 + 0.2, h.x * 2.0, h.y * 2.0, true, true, false)
	return n


## the footing's top under a point (builder space), or -INF
static func _footing_y(p: Vector3, flat: Transform3D, dims: Dictionary, courses: int) -> float:
	var l := flat.affine_inverse() * p
	for k in range(1, courses + 1):
		var h: Vector2 = (dims["half"] as Vector2) + Vector2.ONE * (TREAD * float(k))
		# a round course is drawn with 20 sides: inside its flats, not its corners
		if (Vector2(l.x, l.z).length() <= h.x * 0.987) if bool(dims["round"]) else (absf(l.x) <= h.x and absf(l.z) <= h.y):
			return flat.origin.y - COURSE * float(k)
	return -INF


static func _footprint(fam: String, w: float, d: float) -> Vector2:
	var k: Array = SHAPE.get(fam, SHAPE["cast_pillar"])
	return Vector2(w * float(k[4]), w * float(k[5]) + d * float(k[6]))


## the width a megalith covers, m: formations and precincts keep clear of it
static func span_m(dna: Dictionary, sc: float) -> float:
	var fam := str(dna["family"])
	var k: Array = SHAPE.get(fam, SHAPE["cast_pillar"])
	var out := float(dna["w"]) * sc * float(k[3])
	if fam == "oculus_dish":
		out = maxf(out, float(dna["h"]) * sc * 0.98)
	return out


## a bar from a to b in the x-y plane, wa thick across at a and wb at b, deep along z
static func _blade(B: KBuild, key: String, a: Vector2, b: Vector2, wa: float, wb: float, deep: float, collide: bool) -> void:
	var v := b - a
	B.push(Transform3D(Basis(Vector3.BACK, atan2(-v.x, v.y)), Vector3(a.x, a.y, 0.0)))
	B.frustum(key, 0.0, 0.0, 0.0, v.length(), wa, deep, wb, deep, collide, true, true)
	B.pop()


## a bar of even thickness
static func _strut(B: KBuild, key: String, a: Vector2, b: Vector2, thick: float, deep: float, collide: bool) -> void:
	_blade(B, key, a, b, thick, thick, deep, collide)


## a ring standing in the x-y plane: n bars round (0, cy) at radius r, thick across the band
static func _ring(B: KBuild, key: String, cy: float, r: float, thick: float, deep: float, n: int, collide: bool) -> void:
	var seg := 2.0 * (r + thick * 0.5) * tan(PI / float(n))
	for k in range(n):
		var a := TAU * float(k) / float(n)
		B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), Vector3(cos(a) * r, cy + sin(a) * r, 0.0)))
		B.box(key, Vector3.ZERO, Vector3(seg, thick, deep), 0.0, collide)
		B.pop()


static func build_materials(repo_root: String, into: Dictionary) -> Dictionary:
	var inlay := KInlay.textures()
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
		if rock_alb != null:
			sm.set_shader_parameter("fresh_tex", rock_alb)
		sm.set_shader_parameter("inlay_set", inlay)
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
		carved.set_shader_parameter("joint_k", 0.0)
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
			relief.set_shader_parameter("joint_k", 0.0)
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
	# library: black inlaid bronze, meteoric iron, tarnished electrum, streaked copper), drawn by the stone's shader so they
	# weather with it; the flat colours above stay only if a set is missing
	var wear_metal := func(key: String, set_id: String, tile: float, metal: float, normal: float, oxide: Vector3, ox_amt: float) -> void:
		var dir := repo_root + "/core/materials/library/" + set_id + "/"
		if not KTexWire.enabled() or not FileAccess.file_exists(dir + "albedo.jpg"):
			return
		var cache := {}
		var m: ShaderMaterial = make_mega.call(Vector3.ONE, 0.0, metal, Vector3(0.18, 0.90, 0.84), 0.0)
		var alb: Texture2D = KratorKmat._tex(dir + "albedo.jpg", cache)
		m.resource_name = key
		m.set_shader_parameter("rock_albedo", alb)
		m.set_shader_parameter("fresh_tex", alb)
		m.set_shader_parameter("fresh_tint", Vector3(0.85, 0.85, 0.85))
		if FileAccess.file_exists(dir + "normal.jpg"):
			m.set_shader_parameter("rock_normal", KratorKmat._tex(dir + "normal.jpg", cache, "normal"))
		if FileAccess.file_exists(dir + "roughness.png"):
			m.set_shader_parameter("rough_tex", KratorKmat._tex(dir + "roughness.png", cache, "data"))
			m.set_shader_parameter("has_rough", 1.0)
		m.set_shader_parameter("rock_tile_m", Vector2(tile, tile))
		m.set_shader_parameter("normal_k", normal * 0.65)
		m.set_shader_parameter("crack_k", 0.3)
		m.set_shader_parameter("joint_k", 0.0)
		m.set_shader_parameter("oxide_col", oxide)
		m.set_shader_parameter("oxide_amt", ox_amt)
		into[key] = m
	wear_metal.call("mega_bronze", "metal.bronze.black.inlaid", 2.4, 0.60, 0.9, Vector3(0.07, 0.22, 0.17), 0.85)
	wear_metal.call("mega_iron", "metal.iron.meteoric", 1.8, 0.60, 1.0, Vector3(0.15, 0.072, 0.034), 0.68)
	wear_metal.call("mega_gold", "metal.electrum.tarnished", 1.6, 0.82, 0.8, Vector3(0.10, 0.075, 0.030), 0.6)
	wear_metal.call("mega_copper", "metal.copper.weathered.streaked", 2.6, 0.55, 0.8, Vector3(0.11, 0.32, 0.25), 0.85)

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
	var shape: Array = SHAPE.get(fam, SHAPE["cast_pillar"])
	return {
		"seed": design_seed,
		"family": fam,
		"h": lerpf(13.0, 23.0, u.call(1)) * float(shape[0]),
		"w": lerpf(3.2, 6.2, u.call(2)) * float(shape[1]),
		"d": lerpf(2.0, 4.4, u.call(3)) * float(shape[2]),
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
		# the inlay: which pattern, how large, how it is laid out and in what metal (kmega_inlay.gd)
		"inlay": int(float(u.call(16)) * KInlay.NAMES.size()),
		"inlay_size": int(float(u.call(17)) * 3.0),
		"inlay_layout": 0 if u.call(18) < 0.4 else (1 if u.call(18) < 0.7 else 2),
		"inlay_tone": 0 if u.call(19) < 0.55 else (1 if u.call(19) < 0.8 else 2),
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
	if state == "standing":   # worlds say "standing"; it was drawn as a 68% stump with no fallen part
		state = "intact"
	var glow := str(rec.get("glow", "none"))
	var cycle := str(rec.get("cycle", "random"))
	var sc := clampf(float(rec.get("scale", 1.0)), 0.35, 2.2)
	var revered := bool(rec.get("revered", false))
	var wear := wear_of(rec, state)
	var dseed:= int(rec.get("design_seed", KRand.hash_ints(8821, [int(round(x * 10.0)), int(round(z * 10.0))])))
	var sil := str(rec.get("sil", rec.get("arch", "")))
	var dna := design_dna(dseed, sil)
	if rec.has("tint"):   # the relief's colour, chosen by whoever places the stone beside others
		dna["tint"] = str(rec["tint"])
	var code := KInlay.code_of(dna, rec)

	# a wide kind pushes its neighbours out: the record's spacing or radius, or what its width needs, whichever is more
	var clear := span_m(dna, sc)
	var gap := maxf(float(rec.get("spacing", 15.0 if formation == "twins" else 16.0)) * sc, clear * 1.2 + 2.0)
	var ring_r := float(rec.get("radius", 19.0)) * (1.0 if rec.has("radius") else sc)
	ring_r = maxf(ring_r, float(maxi(4, int(rec.get("count", 7)))) * clear * 1.15 / TAU)

	var positions: Array = []   # [[local_x, local_z, local_yaw, tilt_roll, member_idx]]
	if formation == "twins":
		var sp := gap
		var cant := float(dna["cant"])
		positions.append([Vector3(-sp * 0.5, 0.0, 0.0), 0.0, -cant, 0])
		positions.append([Vector3(sp * 0.5, 0.0, 0.0), 0.0, cant, 1])
	elif formation == "triplets":
		var sp := gap
		positions.append([Vector3(-sp, 0.0, -2.5 * sc), 0.0, 0.0, 0])
		positions.append([Vector3(0.0, 0.0, 2.0 * sc), 0.0, 0.0, 1])
		positions.append([Vector3(sp, 0.0, -2.5 * sc), 0.0, 0.0, 2])
	elif formation == "circle":
		var cnt := maxi(4, int(rec.get("count", 7)))
		var rad := ring_r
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
		_place_member(B, dna, mats, ground, wpos.x, wpos.z, m_yaw, lcant, midx, m_state, glow, cycle, sc, origin, wear, code)

	if revered:
		var cy := float(ground.call(x, z))
		var hgt_span := KBuild.ground_span(ground, x, z, yaw, 7.0, 7.0)
		var foot_c := cy - hgt_span.x + 1.0
		var p_rad := (ring_r + 4.5) if formation == "circle" else (gap + 5.5 if formation != "solo" else maxf(6.8 * sc, clear * 0.6 + 2.5))
		B.push(Transform3D(rot_root, Vector3(x, cy + 0.05, z) - origin))
		_keeper_precinct(B, mats, _stone_mat(mats, dna, glow, state, cycle), foot_c, p_rad)
		B.pop()


static func build(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var B := KBuild.new()
	draw_into(rec, mats, parent, ground, B, Vector3.ZERO)
	return B.commit(parent, mats, "Megalith_Proc")


## how weathered a record is, 0..1: its own "wear", else by state; the keepers of a revered set clean it
static func wear_of(rec: Dictionary, state: String) -> float:
	if rec.has("wear"):
		return clampf(float(rec["wear"]), 0.0, 1.0)
	var by_state := {"intact": 0.55, "semi": 0.75, "ruined": 0.90, "buried": 0.80}
	return float(by_state.get(state, 0.55)) * (0.5 if bool(rec.get("revered", false)) else 1.0)


## the height of a point of B's current frame over the ground
static func _height_fn(B: KBuild, ground: Callable, origin: Vector3) -> Callable:
	var base := B.xf()
	return func(p: Vector3) -> float:
		var q := base * p + origin
		return q.y - float(ground.call(q.x, q.z))


static func _emit_all(B: KBuild, solids: Array, wear: float, sc: float, height: Callable, code: int) -> void:
	for s: Dictionary in solids:
		KSolids.emit(B, s, wear, sc, height, code)


static func _place_member(
	B: KBuild, dna: Dictionary, mats: Dictionary, ground: Callable,
	wx: float, wz: float, yaw: float, cant: float, midx: int,
	state: String, glow: String, cycle: String, sc: float, origin: Vector3, wear: float, code: int
) -> void:
	var sm := _stone_mat(mats, dna, glow, state, cycle)
	var bm := _metal_mat(mats, str(dna["metal_style"]))
	var gm := bm if str(dna["body_style"]) in ["carved", "relief"] else _metal_mat(mats, "mega_gold")
	var w := float(dna["w"]) * sc
	var d := float(dna["d"]) * sc
	var fp := _footprint(str(dna["family"]), w, d)
	var dims := _base_dims(dna, fp)
	var half: Vector2 = dims["half"]
	var hgt_span := KBuild.ground_span(ground, wx, wz, yaw, half.x, half.y)
	var gy := hgt_span.y + 0.05
	var foot := FOOT
	var height := _height_fn(B, ground, origin)
	var at := Vector3(wx, gy, wz) - origin
	var S: KBuild = KSolids.new()

	if state == "buried":
		# Partially excavated: sink lower ~48-70% below terrain/vault floor + surround with excavation berm & shoring
		var bury := (0.46 + float((midx * 37 + int(dna["seed"])) % 5) * 0.06) * float(dna["h"]) * sc
		var r_dir := -1.0 if midx % 2 == 0 else 1.0
		var lean := 0.06 * r_dir + cant * 0.5
		S.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, lean), Vector3(wx, gy - bury, wz) - origin))
		_build_anatomy(S, dna, sm, bm, gm, mats, glow, state, cycle, sc, 0.2, 1.0, false)
		S.pop()
		KSolids.keep_joints(S.solids)
		_emit_all(B, S.solids, wear, sc, height, code)
		# Spoil mound collar & occasional timber excavation prop frame around emergent shaft
		B.push(Transform3D(Basis(Vector3.UP, yaw), at))
		var mound := maxf(fp.x, fp.y) * 0.72
		B.cone("drystone" if mats.has("drystone") else sm, 0.0, 0.0, -(gy - hgt_span.x) - 1.8, 0.42, mound * 1.20, mound * 0.82, 14, true, false, true)
		if midx % 3 == 0:
			var tm := "beam" if mats.has("beam") else bm
			for side: float in [-1.0, 1.0]:
				B.box(tm, Vector3(side * mound * 0.68, 0.85, 0.0), Vector3(0.22, 1.9, 0.22), 0.0, true)
			B.box(tm, Vector3(0.0, 1.75, 0.0), Vector3(mound * 1.46, 0.24, 0.28), 0.0, true)
		B.pop()
		return

	# drawn upright about its own foot, then broken and stood where it goes
	_add_base(S, dna, sm, bm, sc, foot, fp.x, fp.y)
	var nbase: int = S.solids.size()
	_build_anatomy(S, dna, sm, bm, gm, mats, glow, state, cycle, sc, foot, 1.0, false)
	var stand := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, cant), at)
	var flat := Transform3D(Basis(Vector3.UP, yaw), at)

	# what stays put whatever happens to the stone: the footing
	var F: KBuild = KSolids.new()
	var courses := _footing(F, sm, ground, wx, wz, yaw, gy, dims)
	var under: Array = []
	for s: Dictionary in F.solids:
		under.append(KSolids.moved(s, flat))
	for s: Dictionary in under:
		s["crisp"] = true   # its edges stay whole (the surface still weathers)
	_emit_all(B, under, wear, sc, height, code)

	if state == "intact":
		KSolids.keep_joints(S.solids)
		for s: Dictionary in S.solids:
			KSolids.emit(B, KSolids.moved(s, stand), wear, sc, height, code)
		return

	var full := float(dna["h"]) * sc
	var seed := KRand.hash_ints(5519, [int(dna["seed"]), midx])
	var parts := _break(S.solids, nbase, state, seed, sc, full, span_m(dna, sc))
	var level := float(parts["level"])
	var side := 1.0 if KRand.unit(KRand.mix32(seed + 7)) < 0.65 else -1.0
	var ground_under := func(p: Vector3) -> float:
		return maxf(p.y - float(height.call(p)), _footing_y(p, flat, dims, courses))
	var over := func(p: Vector3) -> float: return p.y - float(ground_under.call(p))

	var stump: Array = []
	for s: Dictionary in parts["stump"]:
		stump.append(KSolids.moved(s, stand))
	KSolids.keep_joints(stump)
	KSolids.settle(stump, ground_under, wear, sc)
	_emit_all(B, stump, wear, sc, height, code)

	var heap := {"frame": flat, "ox": 0.0, "oz": side * maxf(fp.y, d) * 0.45,
		"rx": maxf(fp.x, w) * 0.80 + 1.2 * sc, "rz": maxf(fp.y, d) * 0.70 + (2.6 if state == "ruined" else 1.8) * sc,
		"h": (1.25 if state == "ruined" else 0.60) * sc, "seed": KRand.mix32(seed + 11)}
	_heap(B, heap, sm, bm, sc, wear, over, 34 if state == "ruined" else 18, code)

	# the fallen part, in the shards it broke into
	var onto := func(p: Vector3) -> float:
		return maxf(float(ground_under.call(p)), _dome_y(heap, p))
	var shards: Array = parts["fallen"]
	for k in range(shards.size()):
		var group: Array = shards[k]
		if group.is_empty():
			continue
		var all: Array = []
		for s: Dictionary in group:
			all.append_array(KSolids.points(s))
		var box := KSolids.bounds(all)
		var c := box.get_center()
		var hk := KRand.hash_ints(seed, [k + 60])
		var r := func(i: int) -> float: return KRand.unit(KRand.mix32(hk + i))
		var to := side * (-1.0 if k == 3 else 1.0)
		var jog := float(r.call(2)) - 0.5
		var tip := Basis(Vector3.RIGHT, to * (PI * 0.5 + jog * 0.3))   # on its face
		if box.size.y <= minf(box.size.x, box.size.z):
			tip = Basis(Vector3.RIGHT, jog * 0.5)   # a slab or disc stays flat
		elif box.size.x < minf(box.size.y, box.size.z):
			tip = Basis(Vector3.BACK, (PI * 0.5 + jog * 0.3) * (1.0 if c.x < 0.0 else -1.0))
		var turn := Basis(Vector3.UP, (float(r.call(1)) - 0.5) * 1.1) * tip * Basis(Vector3.BACK, (float(r.call(3)) - 0.5) * 0.3)
		var lay := Vector3(c.x * 1.7 + (float(r.call(4)) - 0.5) * w * 1.6, 0.0,
			to * (maxf(fp.y, d) * 0.5 + 2.4 * sc + maxf(c.y - level, 0.0) * 0.8 + float(r.call(5)) * 2.4 * sc))
		var t := flat * Transform3D(turn, lay) * Transform3D(Basis.IDENTITY, -c)
		var laid: Array = []
		for s: Dictionary in group:
			laid.append(KSolids.moved(s, t))
		KSolids.keep_joints(laid)
		KSolids.settle(laid, onto, wear, sc, 0.22 * sc, true)
		KSolids.land(laid, heap["core"], ground_under, wear, sc)
		_emit_all(B, laid, wear, sc, height, code)


## breaks the anatomy (solids after the base) along a jagged line: {"level": its mean height, "stump": [solid], "fallen":
## [[solid] x 4 shard groups]}. The line is drawn column by column across the width, each column's face tilted its own way
static func _break(solids: Array, nbase: int, state: String, seed: int, sc: float, full: float, span_w: float) -> Dictionary:
	var r := func(i: int) -> float: return KRand.unit(KRand.mix32(seed + i))
	var level := full * ((0.22 + 0.12 * float(r.call(1))) if state == "ruined" else (0.56 + 0.14 * float(r.call(1))))
	var col := clampf(span_w / 5.0, 0.9 * sc, 2.4 * sc)
	var lean := (float(r.call(2)) - 0.5) * 0.9
	var reach := absf(lean) * span_w * 0.6 + level * 0.22 + col * 0.6
	var stump: Array = solids.slice(0, nbase)
	var upper: Array = []
	for i in range(nbase, solids.size()):
		var s: Dictionary = solids[i]
		var bx := KSolids.bounds(KSolids.points(s))
		if bx.end.y <= level - reach:
			stump.append(s)
			continue
		if bx.position.y >= level + reach:
			upper.append(s)
			continue
		var c0 := int(floor(bx.position.x / col))
		var c1 := int(floor((bx.end.x - 0.001) / col))
		for c in range(c0, c1 + 1):
			var part := s
			if c > c0:
				part = KSolids.clip(part, Vector3.LEFT, -float(c) * col)
			if not part.is_empty() and c < c1:
				part = KSolids.clip(part, Vector3.RIGHT, float(c + 1) * col)
			if part.is_empty():
				continue
			var h := KRand.hash_ints(seed, [c + 40])
			var xm := (float(c) + 0.5) * col
			var y := level * (0.82 + 0.36 * KRand.unit(h)) + lean * xm
			var n := Vector3((KRand.unit(KRand.mix32(h + 1)) - 0.5) * 1.1, 1.0, (KRand.unit(KRand.mix32(h + 2)) - 0.5) * 1.1).normalized()
			var at := n.dot(Vector3(xm, y, 0.0))
			var low := KSolids.clip(part, n, at)
			var high := KSolids.clip(part, -n, -at)
			if not low.is_empty():
				stump.append(low)
			if not high.is_empty():
				upper.append(high)

	var split := Vector2((float(r.call(3)) - 0.5) * span_w * 0.3, level + (full - level) * (0.42 + 0.2 * float(r.call(4))))
	var nx := Vector3(1.0, (float(r.call(5)) - 0.5) * 0.8, 0.0).normalized()
	var ny := Vector3((float(r.call(6)) - 0.5) * 0.8, 1.0, 0.0).normalized()
	var dx := nx.dot(Vector3(split.x, split.y, 0.0))
	var dy := ny.dot(Vector3(split.x, split.y, 0.0))
	var fallen: Array = [[], [], [], []]
	for s: Dictionary in upper:
		if str(s["key"]).begins_with("mega_slit"):
			continue   # the light dies in what has fallen
		for a in range(2):
			var half := KSolids.clip(s, nx if a == 0 else -nx, dx if a == 0 else -dx)
			if half.is_empty():
				continue
			for b in range(2):
				var piece := KSolids.clip(half, ny if b == 0 else -ny, dy if b == 0 else -dy)
				if not piece.is_empty():
					(fallen[b * 2 + a] as Array).append(piece)
	return {"level": level, "stump": stump, "fallen": fallen}


const HEAP_SIDES := 11


## the height of the heap's dome as drawn (builder y) under a point, or -INF off it: HEAP_SIDES flat sides, a shoulder at 0.6
## of the footprint (the shape of core/terrain's KRUBBLE heap, a talus mound). Over stepped ground its straight sides do not
## follow the steps, so what rests on the heap takes the higher of this and what is under it
static func _dome_y(heap: Dictionary, p: Vector3) -> float:
	var local: Vector3 = (heap["frame"] as Transform3D).affine_inverse() * p
	var u := (local.x - float(heap["ox"])) / float(heap["rx"])
	var v := (local.z - float(heap["oz"])) / float(heap["rz"])
	var step := TAU / float(HEAP_SIDES)
	var a := fposmod(atan2(v, u), TAU)
	var k := int(floorf(a / step)) % HEAP_SIDES
	var j := (k + 1) % HEAP_SIDES
	var t := sqrt(u * u + v * v) * cos(a - (float(k) + 0.5) * step) / cos(step * 0.5)
	if t >= 1.0:
		return -INF
	var along := clampf(0.5 + tan(a - (float(k) + 0.5) * step) / (2.0 * tan(step * 0.5)), 0.0, 1.0)
	var knee: Array = heap["knee"]
	var shoulder := lerpf((knee[k] as Vector3).y, (knee[j] as Vector3).y, along)
	if t < 0.6:
		return lerpf((heap["apex"] as Vector3).y, shoulder, t / 0.6)
	var foot: Array = heap["foot"]
	return lerpf(shoulder, lerpf((foot[k] as Vector3).y, (foot[j] as Vector3).y, along), (t - 0.6) / 0.4)


## a point of the heap at fraction q of its footprint, angle a, lift m over the ground
static func _heap_at(heap: Dictionary, q: float, a: float, lift: float, height: Callable) -> Vector3:
	var p: Vector3 = (heap["frame"] as Transform3D) * Vector3(float(heap["ox"]) + cos(a) * q * float(heap["rx"]), 0.0,
		float(heap["oz"]) + sin(a) * q * float(heap["rz"]))
	p.y += lift - float(height.call(p))
	return p


## a heap of broken stone at the foot: a lumpy bed and a cover of broken pieces, the odd one still carrying metal
static func _heap(B: KBuild, heap: Dictionary, sm: String, bm: String, sc: float, wear: float, height: Callable, count: int, code: int) -> void:
	var frame: Transform3D = heap["frame"]
	var seed := int(heap["seed"])
	var segs := HEAP_SIDES * 2
	var qs := [0.0, 0.3, 0.6, 0.8, 1.0]
	var apex := _heap_at(heap, 0.0, 0.0, float(heap["h"]), height)
	var foot: Array = []
	var knee: Array = []
	for k in range(HEAP_SIDES):
		var a := TAU * float(k) / float(HEAP_SIDES)
		foot.append(_heap_at(heap, 1.0, a, -0.02, height))
		knee.append(_heap_at(heap, 0.6, a, 0.68 * float(heap["h"]), height))
	heap["apex"] = apex
	heap["foot"] = foot
	heap["knee"] = knee
	# the drawn bed: the dome's surface with lumps standing proud of it, never under it
	var spot := func(ri: int, sj: int) -> Vector3:
		var a := TAU * float(sj % segs) / float(segs)
		var q: float = qs[ri]
		var p := _heap_at(heap, q, a, 0.0, height)
		if ri == qs.size() - 1:
			p.y -= 0.12
		else:
			p.y = maxf(p.y, _dome_y(heap, p))
			if ri > 0:
				p.y += KRand.unit(KRand.hash_ints(seed, [ri, sj % segs])) * 0.22 * float(heap["h"])
		return p
	var tris: Array = []
	var put := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		var n := (b - a).cross(c - a).normalized()
		if n.y < 0.0:
			n = -n
		var y := wear + 2.0
		tris.append([a, b, c, n, n, n, Vector2(height.call(a), y), Vector2(height.call(b), y), Vector2(height.call(c), y)])
	for ri in range(qs.size() - 1):
		for sj in range(segs):
			var a: Vector3 = spot.call(ri, sj)
			var b: Vector3 = spot.call(ri, sj + 1)
			var c: Vector3 = spot.call(ri + 1, sj + 1)
			var d: Vector3 = spot.call(ri + 1, sj)
			if ri > 0:
				put.call(a, b, c)
			put.call(a, c, d)
	# what the collider and the check see: the dome itself
	var faces: Array = [KSolids.face(foot)]
	for k in range(HEAP_SIDES):
		var j := (k + 1) % HEAP_SIDES
		faces.append(KSolids.face([foot[k], foot[j], knee[j], knee[k]]))
		faces.append(KSolids.face([knee[k], knee[j], apex]))
	var core := {"key": sm, "collide": true, "f": faces}
	heap["core"] = KSolids.sat(core)
	B.hull(sm, tris, PackedVector3Array(KSolids.points(core)), true, heap["core"])

	var bare := func(p: Vector3) -> float: return p.y - float(height.call(p))
	var onto := func(p: Vector3) -> float:
		return maxf(float(bare.call(p)), _dome_y(heap, p))
	for i in range(count):
		var h := KRand.hash_ints(seed, [i + 91])
		var r := func(k: int) -> float: return KRand.unit(KRand.mix32(h + k))
		var a := TAU * float(r.call(1))
		var q := sqrt(float(r.call(2))) * 1.12
		var big := pow(float(r.call(3)), 2.5)
		var size := Vector3(0.45 + 1.7 * big, 0.0, 0.0) * sc
		size.y = size.x * (0.38 + 0.32 * float(r.call(4)))
		size.z = size.x * (0.52 + 0.45 * float(r.call(5)))
		var corners: Array = []
		var n := 0
		for y: float in [-0.5, 0.5]:
			for xz: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
				var j := Vector3(float(r.call(10 + n)), float(r.call(20 + n)), float(r.call(30 + n))) - Vector3(0.5, 0.5, 0.5)
				corners.append(Vector3(xz.x * size.x, y * size.y, xz.y * size.z) + j * size * 0.42)
				n += 1
		var chunk := KSolids.hexa(bm if i % 9 == 4 else sm, corners, size.x > 0.9 * sc)
		for f in range(1, (chunk["f"] as Array).size()):
			chunk["f"][f]["fr"] = true   # face 0 keeps the old surface; the rest broke
		var p := frame * Vector3(float(heap["ox"]) + cos(a) * q * float(heap["rx"]), 0.0, float(heap["oz"]) + sin(a) * q * float(heap["rz"]))
		p.y -= float(height.call(p))
		var turn := Basis(Vector3.UP, TAU * float(r.call(6))) * Basis(Vector3.RIGHT, (float(r.call(7)) - 0.5) * 0.9) \
				* Basis(Vector3.BACK, (float(r.call(8)) - 0.5) * 0.9)
		if float(r.call(9)) < 0.5:
			turn = turn * Basis(Vector3.RIGHT, PI)
		var lie: Array = [KSolids.moved(chunk, Transform3D(turn, p))]
		KSolids.settle(lie, onto, wear * 0.5, sc, size.y * 0.35, true)
		KSolids.land(lie, heap["core"], bare, wear * 0.5, sc)
		KSolids.emit(B, lie[0], wear * 0.5, sc, height, code)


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
		var fp := _footprint(fam, w, d)
		_add_base(B, dna, sm, bm, sc, foot, fp.x, fp.y)
	var body0 := _marks(B)

	match fam:
		"spomenik_fin":
			# two great wedges fanning apart from a narrow root, broadest at the top, a needle between (ref 91a9cb0b)
			B.frustum(sm, 0.0, 0.0, 0.0, h * 0.26, w * 0.56, d * 0.66, w * 0.42, d * 0.54, true, true, false)
			for sgn: float in [-1.0, 1.0]:
				_blade(B, sm, Vector2(sgn * w * 0.12, h * 0.08), Vector2(sgn * w * 0.86, h * 1.02), w * 0.22, w * 0.80, d * 0.40, true)
				B.frustum(sm, 0.0, sgn * d * 0.30, 0.0, h * 0.44, w * 0.30, d * 0.32, w * 0.18, d * 0.16, true, true, false)
			B.box(bm, Vector3(0.0, h * 0.40, 0.0), Vector3(w * 0.13, h * 0.80, d * 0.24), 0.0, false)
		"organ_pipes":
			# a broad palisade of 8-12 round shafts stepping up to an off-centre crest (ref 618a7f7f)
			var np := int(dna["pipes"])
			var step_w := w / float(np)
			B.box(sm, Vector3(0.0, h * 0.05, 0.0), Vector3(w * 1.02, h * 0.10, d * 0.72), 0.0, true)
			for i in range(np):
				var t := float(i) / maxf(1.0, float(np - 1)) - 0.5
				var u := KRand.unit(KRand.hash_ints(int(dna["seed"]), [i * 19]))
				var off := clampf(absf(t - asym * 0.22) * 1.7, 0.0, 1.0)
				var ph := h * (1.0 - 0.66 * off * off + 0.08 * (u - 0.5))
				var px := t * (w - step_w)
				B.cone(sm, px, 0.0, 0.0, ph, step_w * 0.52, step_w * 0.46, 10, true, false, true)
				B.cone(bm, px, 0.0, ph - 0.12 * sc, ph + 0.30 * sc, step_w * 0.56, step_w * 0.56, 10, true, true, false)
			B.box(bm, Vector3(0.0, h * 0.28, 0.0), Vector3(w * 1.02, 0.55 * sc, d * 0.70), 0.0, false)
		"flared_beacon":
			# an hourglass: a spreading foot, a tight waist and an open flared bowl (refs fbdb490f, 28160fd2)
			B.cone(sm, 0.0, 0.0, -foot, h * 0.50, w * 0.84, w * 0.20, 14, true, false, true)
			B.cone(sm, 0.0, 0.0, h * 0.50, h * 0.88, w * 0.20, w * 0.66, 14, true, false, true)
			B.cone(gm if bool(dna["gold_inlays"]) else bm, 0.0, 0.0, h * 0.88, h * 0.93, w * 0.72, w * 0.72, 14, true, true, true)
			B.cone(bm, 0.0, 0.0, h * 0.47, h * 0.53, w * 0.30, w * 0.30, 14, true, true, false)
			for k in range(4):
				var a := TAU * float(k) / 4.0 + PI * 0.25
				B.box(bm, Vector3(cos(a) * w * 0.56, h * 1.00, sin(a) * w * 0.56), Vector3(w * 0.12, h * 0.16, w * 0.12), 0.0, false)
		"winged_totem":
			# a tall pier carrying two pairs of broad swept wings, deep at the root and fine at the tip (ref f429a3d3)
			B.frustum(sm, 0.0, 0.0, 0.0, h * 1.06, w * 0.44, d * 0.68, w * 0.18, d * 0.40, true, true, false)
			for sgn: float in [-1.0, 1.0]:
				_blade(B, sm, Vector2(0.0, h * 0.42), Vector2(sgn * w * 1.34, h * 0.76), h * 0.27, h * 0.06, d * 0.30, true)
				_blade(B, sm, Vector2(0.0, h * 0.72), Vector2(sgn * w * 0.86, h * 0.98), h * 0.16, h * 0.04, d * 0.26, false)
				B.box(bm, Vector3(sgn * w * 0.62, h * 0.575, 0.0), Vector3(w * 0.10, h * 0.20, d * 0.38), 0.0, false)
				B.box(bm, Vector3(sgn * w * 0.28, h * 0.20, 0.0), Vector3(w * 0.22, h * 0.05, d * 0.40), 0.0, false)
		"louvred_cutout":
			# a wide open grate: two end piers (one taller), a sill, a lintel and slats between (ref 9481bde6)
			var tall := 1.0 if asym >= 0.0 else -1.0
			B.box(sm, Vector3(tall * w * 0.43, h * 0.60, 0.0), Vector3(w * 0.14, h * 1.20, d), 0.0, true)
			B.box(sm, Vector3(-tall * w * 0.43, h * 0.50, 0.0), Vector3(w * 0.14, h, d), 0.0, true)
			B.box(sm, Vector3(0.0, h * 0.09, 0.0), Vector3(w * 0.86, h * 0.18, d * 0.90), 0.0, true)
			B.box(sm, Vector3(0.0, h * 0.92, 0.0), Vector3(w * 0.86, h * 0.16, d * 0.90), 0.0, true)
			for si in range(6):
				var sy := h * (0.26 + float(si) * 0.106)
				B.box(bm if si % 2 == 0 else sm, Vector3(0.0, sy, 0.0), Vector3(w * 0.76, h * 0.036, d * 0.62), 0.0, false)
		"oculus_dish":
			# a standing wheel of stone on a stubby pedestal, a bronze ring inside it (refs ac04542e, 2e344525)
			var rr := h * 0.40
			var rt := rr * 0.44
			var cy := h * 0.58
			B.frustum(sm, 0.0, 0.0, 0.0, cy - rr + rt * 0.4, w * 0.78, d * 0.90, w * 0.58, d * 0.72, true, true, false)
			_ring(B, sm, cy, rr, rt, d * 0.62, 16, true)
			_ring(B, bm, cy, rr - rt * 0.55, rt * 0.30, d * 0.74, 16, false)
		"stacked_core":
			# a thick cluster of square shafts of very unequal height (refs 9b8a830a, d545efe4)
			var cleft := (asym * 0.25 + 0.1) * w * 0.12
			B.box(bm, Vector3(0.0, h * 0.35, 0.0), Vector3(w * 0.45, h * 0.70, w * 0.40), 0.0, true)
			for i in range(7):
				var hk := KRand.hash_ints(int(dna["seed"]), [i * 41 + 5])
				var ang := float(i) * (TAU / 7.0) + KRand.unit(hk) * 0.4
				var r := w * (0.22 + KRand.unit(KRand.mix32(hk + 1)) * 0.16)
				var bh := h * (1.45 if i == 0 else 0.28 + KRand.unit(KRand.mix32(hk + 2)) * 0.72)
				var bw := w * (0.34 + KRand.unit(KRand.mix32(hk + 3)) * 0.14)
				var at := Vector3(cos(ang) * r + cleft, bh * 0.5, sin(ang) * r * 0.75)
				B.box(sm, at, Vector3(bw, bh, bw * 0.85), 0.0, true)
				B.box(bm, Vector3(at.x, bh + 0.10 * sc, at.z), Vector3(bw * 1.10, 0.34 * sc, bw * 0.94), 0.0, false)
		"crown_halo":
			# twin piers cradling a great ring high overhead
			var hr := w * 0.54
			var ht := w * 0.17
			var halo_cy := h * 0.80
			var pier := halo_cy - sqrt(maxf(0.0, hr * hr - w * w * 0.1296)) + ht * 0.4
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.36, 0.0, 0.0, pier, w * 0.28, d * 0.52, w * 0.18, d * 0.40, true, true, false)
				B.box(bm, Vector3(sgn * w * 0.36, h * 0.30, 0.0), Vector3(w * 0.32, 0.40 * sc, d * 0.56), 0.0, false)
			_ring(B, sm, halo_cy, hr, ht, d * 0.46, 18, false)
			_ring(B, bm, halo_cy, hr - ht * 0.62, ht * 0.28, d * 0.52, 18, false)
		"wafer_caged":
			# a stack of broad thin plates, wide and narrow by turns, on a core between two thin posts
			B.box(sm, Vector3(0.0, h * 0.50, 0.0), Vector3(w * 0.28, h, d * 0.40), 0.0, true)
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.20, 0.0, 0.0, h * 1.10, w * 0.08, d * 0.20, w * 0.06, d * 0.14, true, true, false)
			for wi in range(7):
				var wy := h * (0.14 + float(wi) * 0.128)
				var wk := (1.34 if wi % 2 == 0 else 0.60) * lerpf(1.0, 0.76, float(wi) / 6.0)
				B.box(bm if wi % 2 == 0 else sm, Vector3(0.0, wy, 0.0), Vector3(w * wk, h * 0.052, d * wk), 0.0, wi < 2)
		"tuning_fork":
			# a lyre: two blades bellying wide of each other and drawing in again at the tips
			B.frustum(bm, 0.0, 0.0, 0.0, h * 0.18, w * 0.86, d * 0.60, w * 0.56, d * 0.46, true, true, false)
			for sgn: float in [-1.0, 1.0]:
				_strut(B, sm, Vector2(sgn * w * 0.14, h * 0.12), Vector2(sgn * w * 0.80, h * 0.46), w * 0.25, d * 0.42, true)
				_strut(B, sm, Vector2(sgn * w * 0.80, h * 0.44), Vector2(sgn * w * 0.56, h * 1.02), w * 0.20, d * 0.32, false)
				B.box(gm if bool(dna["gold_inlays"]) else bm, Vector3(sgn * w * 0.79, h * 0.45, 0.0), Vector3(w * 0.30, h * 0.07, d * 0.48), 0.0, false)
		"circuit_spire":
			# a very tall needle with one ring and two offset vanes
			B.frustum(sm, 0.0, 0.0, 0.0, h * 1.04, w * 0.52, d * 0.46, w * 0.07, d * 0.08, true, true, false)
			var side := 1.0 if asym >= 0.0 else -1.0
			for vane: Array in [[side, 0.16, 0.52], [-side, 0.46, 0.84]]:
				var sx: float = vane[0]
				var y0: float = h * float(vane[1])
				var y1: float = h * float(vane[2])
				B.box(bm, Vector3(sx * w * 0.62, (y0 + y1) * 0.5, 0.0), Vector3(w * 0.12, y1 - y0, d * 0.26), 0.0, false)
				for yy: float in [y0 + h * 0.03, y1 - h * 0.03]:
					B.box(bm, Vector3(sx * w * 0.32, yy, 0.0), Vector3(w * 0.56, 0.30 * sc, d * 0.18), 0.0, false)
			_ring(B, bm, h * 0.66, w * 0.55, w * 0.10, d * 0.30, 14, false)
			B.box(bm, Vector3(0.0, h * 0.66, 0.0), Vector3(w * 1.10, 0.30 * sc, d * 0.16), 0.0, false)
		"gouged_chevron":
			# a tall column folded left and right in chevrons, each elbow gouged and banded
			var kink := w * (0.34 if asym >= 0.0 else -0.34)
			var nodes := [Vector2(0.0, 0.0), Vector2(kink, h * 0.27), Vector2(-kink, h * 0.55), Vector2(kink, h * 0.80),
				Vector2(0.0, h * 1.02)]
			var wide := [0.70, 0.62, 0.54, 0.44, 0.16]
			var thick := [1.00, 0.78, 0.92, 0.68]
			for i in range(4):
				var a: Vector2 = nodes[i]
				var b: Vector2 = nodes[i + 1]
				var wa := w * float(wide[i])
				var wb := w * float(wide[i + 1])
				var half := d * float(thick[i]) * 0.5
				# sheared, so each segment's ends stay level and meet the next in a clean mitre
				B.push(Transform3D(Basis(Vector3.RIGHT, Vector3((b.x - a.x) / (b.y - a.y), 1.0, 0.0), Vector3.BACK), Vector3(a.x, a.y, 0.0)))
				B.frustum(sm, 0.0, 0.0, 0.0, b.y - a.y, wa, half * 2.0, wb, half * 2.0, true, true, true)
				B.pop()
				if i > 0:
					B.box(bm, Vector3(a.x, a.y, 0.0), Vector3(wa * 1.10, 0.42 * sc, d * 1.06), 0.0, false)
				var mid := a.lerp(b, 0.5)
				_strut(B, bm, a.lerp(b, 0.18), a.lerp(b, 0.82), w * 0.07, half * 2.0 + 0.16 * sc, false)
				if i == 2 and bool(dna["gold_inlays"]):
					B.box(gm, Vector3(mid.x, mid.y, half + 0.06 * sc), Vector3(w * 0.22, h * 0.07, 0.18 * sc), 0.0, false)
		"helical_shell":
			# an open corkscrew: one broad ribbon winding up round a thin axis, daylight between the turns
			B.box(bm, Vector3(0.0, h * 0.48, 0.0), Vector3(w * 0.12, h * 0.96, w * 0.12), 0.0, true)
			for k in range(26):
				var t := float(k) / 25.0
				var a := t * TAU * 1.75
				var ry := t * h * 0.90 + h * 0.04
				B.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * w * 0.58, ry, sin(a) * w * 0.58)))
				B.box(sm, Vector3.ZERO, Vector3(w * 0.22, h * 0.075, w * 0.36), 0.0, k < 6)
				B.pop()
				if k % 5 == 0:
					B.push(Transform3D(Basis(Vector3.UP, -a), Vector3(0.0, ry, 0.0)))
					B.box(bm, Vector3(w * 0.28, 0.0, 0.0), Vector3(w * 0.58, 0.34 * sc, 0.34 * sc), 0.0, false)
					B.pop()
		"cycladic_idol":
			# a standing figure: two legs, broad shoulders, arms folded in to the waist, a thin neck and a leaf-shaped head
			for sgn: float in [-1.0, 1.0]:
				B.frustum(sm, sgn * w * 0.20, 0.0, 0.0, h * 0.34, w * 0.20, d * 0.62, w * 0.26, d * 0.56, true, true, false)
				_blade(B, sm, Vector2(sgn * w * 0.60, h * 0.62), Vector2(sgn * w * 0.34, h * 0.30), w * 0.18, w * 0.10, d * 0.38, false)
			B.box(bm, Vector3(0.0, h * 0.34, 0.0), Vector3(w * 0.76, h * 0.05, d * 0.66), 0.0, true)
			B.frustum(sm, 0.0, 0.0, h * 0.35, h * 0.62, w * 0.42, d * 0.60, w * 1.10, d * 0.52, true, true, false)
			B.box(bm, Vector3(0.0, h * 0.625, 0.0), Vector3(w * 1.38, h * 0.035, d * 0.58), 0.0, false)
			B.box(sm, Vector3(0.0, h * 0.68, 0.0), Vector3(w * 0.18, h * 0.10, d * 0.34), 0.0, true)
			B.frustum(sm, 0.0, 0.0, h * 0.72, h * 0.89, w * 0.24, d * 0.40, w * 0.56, d * 0.36, true, true, false)
			B.frustum(sm, 0.0, 0.0, h * 0.89, h * 1.06, w * 0.56, d * 0.36, w * 0.26, d * 0.26, true, true, false)
			B.box(bm, Vector3(0.0, h * 0.89, d * 0.19), Vector3(0.40 * sc, h * 0.18, 0.40 * sc), 0.0, false)
		"star_spindle":
			# a great diamond balanced on its point between root struts, six vanes at the equator
			B.cone(bm, 0.0, 0.0, 0.0, h * 0.52, w * 0.12, w * 0.74, 12, true, true, true)
			B.cone(sm, 0.0, 0.0, h * 0.52, h * 1.06, w * 0.74, w * 0.04, 12, true, true, true)
			for fi in range(6):
				B.push(Transform3D(Basis(Vector3.UP, TAU * float(fi) / 6.0), Vector3.ZERO))
				B.box(bm, Vector3(w * 0.86, h * 0.52, 0.0), Vector3(w * 0.38, h * 0.07, 0.34 * sc), 0.0, false)
				if fi % 2 == 0:
					_strut(B, bm, Vector2(w * 0.62, 0.0), Vector2(w * 0.34, h * 0.28), 0.45 * sc, 0.45 * sc, true)
				B.pop()
		"helical_flute":
			# a twisted square tower drawing in to a point, like a drill
			for fi in range(16):
				var t := float(fi) / 15.0
				var side_len := w * lerpf(1.0, 0.20, t)
				B.push(Transform3D(Basis(Vector3.UP, t * PI * 1.4), Vector3(0.0, h * (float(fi) + 0.5) / 16.0, 0.0)))
				B.box(bm if fi % 5 == 4 else sm, Vector3.ZERO, Vector3(side_len, h / 16.0 * 1.08, side_len), 0.0, fi < 5)
				B.pop()
		"poem_stack":
			# interlocking blocks stepping out to one side, a leaning stair of stone
			var lean := 1.0 if asym >= 0.0 else -1.0
			for bi in range(6):
				var by := h * (0.09 + float(bi) * 0.166)
				var sx := lean * w * (-0.32 + float(bi) * 0.21)
				B.box(sm if bi % 2 == 0 else bm, Vector3(sx, by, 0.0), Vector3(w * 0.72, h * 0.18, d * (0.80 if bi % 2 == 0 else 0.62)), 0.0, bi < 3)
		"reliquary_lantern":
			# a squat house under a deep square roof, a second tier and a needle finial
			B.frustum(sm, 0.0, 0.0, 0.0, h * 0.54, w * 0.80, w * 0.80, w * 0.70, w * 0.70, true, true, false)
			B.push(Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3.ZERO))
			B.cone(gm if bool(dna["gold_inlays"]) else bm, 0.0, 0.0, h * 0.53, h * 0.57, w * 1.26, w * 1.26, 4, true, true, true)
			B.cone(bm, 0.0, 0.0, h * 0.57, h * 0.80, w * 1.22, w * 0.46, 4, true, true, true)
			B.cone(sm, 0.0, 0.0, h * 0.80, h * 0.92, w * 0.40, w * 0.40, 4, true, false, true)
			B.cone(bm, 0.0, 0.0, h * 0.92, h * 1.06, w * 0.66, w * 0.20, 4, true, true, false)
			B.pop()
			B.cone(bm, 0.0, 0.0, h * 1.05, h * 1.30, w * 0.10, w * 0.02, 8, true, false, false)
		"labyrinth_cubes":
			# a gate of piled cubes, wider than it is tall, with a way through
			for leg: float in [-1.0, 1.0]:
				for ci in range(3):
					var hk := KRand.hash_ints(int(dna["seed"]), [ci * 29 + 3 + int(leg) * 7])
					var ox := leg * w * 0.36 + (KRand.unit(hk) - 0.5) * w * 0.08
					var cw := w * lerpf(0.27, 0.34, KRand.unit(KRand.mix32(hk + 1)))
					var cd := d * lerpf(0.70, 1.0, KRand.unit(KRand.mix32(hk + 2)))
					B.box(sm, Vector3(ox, h * (0.13 + float(ci) * 0.25), 0.0), Vector3(cw, h * 0.265, cd), 0.0, true)
			B.box(sm, Vector3(0.0, h * 0.88, 0.0), Vector3(w * 1.04, h * 0.24, d * 0.90), 0.0, true)
			B.box(bm, Vector3(0.0, h * 0.75, 0.0), Vector3(w * 1.08, h * 0.035, d * 0.96), 0.0, false)
			B.box(sm, Vector3(asym * w * 0.2, h * 1.08, 0.0), Vector3(w * 0.36, h * 0.18, d * 0.74), 0.0, true)
		"kerf_grid":
			# a sawn meander: four heavy beds, each joined to the next at alternate ends, with deep kerfs between them
			var way := 1.0 if asym >= 0.0 else -1.0
			# [bottom, top, left, right, depth] as parts of h, w, w, w, d
			var beds := [[0.00, 0.17, -0.54, 0.46, 1.00], [0.27, 0.44, -0.40, 0.52, 0.86], [0.54, 0.71, -0.50, 0.30, 0.96],
				[0.81, 1.00, -0.24, 0.40, 0.74]]
			var joins := [[0.16, 0.28, 0.16, 0.42], [0.43, 0.55, -0.37, -0.10], [0.70, 0.82, 0.02, 0.28]]
			for i in range(4):
				var bed: Array = beds[i]
				var x0 := way * w * float(bed[2])
				var x1 := way * w * float(bed[3])
				var cy := h * (float(bed[0]) + float(bed[1])) * 0.5
				var bh := h * (float(bed[1]) - float(bed[0]))
				var bd := d * float(bed[4])
				B.box(sm, Vector3((x0 + x1) * 0.5, cy, 0.0), Vector3(absf(x1 - x0), bh, bd), 0.0, true)
				for f: float in [0.28, 0.72]:
					B.box(bm, Vector3(lerpf(x0, x1, f), cy, 0.0), Vector3(0.26 * sc, bh * 0.72, bd + 0.14 * sc), 0.0, false)
			for join: Array in joins:
				var x0 := way * w * float(join[2])
				var x1 := way * w * float(join[3])
				B.box(sm, Vector3((x0 + x1) * 0.5, h * (float(join[0]) + float(join[1])) * 0.5, 0.0),
					Vector3(absf(x1 - x0), h * (float(join[1]) - float(join[0])), d * 0.56), 0.0, true)
			if bool(dna["gold_inlays"]):
				B.box(gm, Vector3(way * w * 0.08, h * 0.905, d * 0.37 + 0.04 * sc), Vector3(w * 0.16, h * 0.13, 0.18 * sc), 0.0, false)
		_:
			# "cast_pillar": a tall round column ringed by broad collars under a disc capital (refs 9839473b, 495c0d5f, 39a1e71f)
			B.cone(sm, 0.0, 0.0, 0.0, h, w * 0.34, w * 0.30 * tap, 14, true, true, true)
			for r_i in range(4):
				var ry := h * (0.18 + float(r_i) * 0.17)
				B.cone(bm, 0.0, 0.0, ry, ry + 0.60 * sc, w * 0.62, w * 0.58, 14, true, true, true)
			B.cone(sm, 0.0, 0.0, h * 0.94, h * 0.99, w * 0.34, w * 0.70, 14, false, true, true)
			B.cone(bm, 0.0, 0.0, h * 0.99, h * 1.02, w * 0.72, w * 0.72, 14, true, true, true)
			for k in range(3):
				B.box(gm if bool(dna["gold_inlays"]) else bm, Vector3(w * 0.18, h * (0.27 + k * 0.17), w * 0.24), Vector3(w * 0.28, h * 0.09, 0.26 * sc), 0.0, false)

	_cleft(B, mats, glow, state, cycle, str(fam), h, w, sc, body0)

	# Modular secondary Ancient embellishments, each seated on the surface the kind actually has (kmegalith_check.gd)
	if bool(dna["flange_rings"]) and fam in FLANGED:
		B.box(bm, Vector3(0.0, h * 0.46, 0.0), Vector3(w * 0.98, 0.34 * sc, d * 0.78), 0.0, false)
	if bool(dna["gold_inlays"]) and fam == "oculus_dish":
		# across the top of the wheel
		var lz := _face_z(B, body0, _marks(B), 0.0, h * 0.98, 1.0)
		if lz != -INF:
			B.box(gm, Vector3(0.0, h * 0.98, lz + 0.04 * sc), Vector3(h * 0.22, h * 0.08, 0.18 * sc), 0.0, false)
	elif bool(dna["gold_inlays"]) and not fam in NO_PLATE:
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
	if bool(dna["crown_spurs"]) and h_frac > 0.85 and fam in SPURRED:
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
	# a hair off the asked height: a ray lying in the plane of a flat top face returns a hit that is not there
	var reach := _hit(B, from_mark, to_mark, Vector3(x, y + 0.0071, side * far), Vector3(0.0, 0.0, -side))
	return -INF if reach == INF else far - reach


static func _add_base(B: KBuild, dna: Dictionary, sm: String, bm: String, sc: float, foot: float, w: float, d: float) -> void:
	var bs := str(_base_dims(dna, Vector2(w, d))["style"])
	if bs == "saucer":
		var r := sqrt(w * w + d * d) * 0.5
		B.cone(bm, 0.0, 0.0, -foot, 0.55 * sc, r * 1.28, r * 1.06, 16, true, true, true)
	elif bs == "flared_roots":
		B.frustum(bm, 0.0, 0.0, -foot, 0.45 * sc, w * 1.35, d * 1.35, w * 1.08, d * 1.08, true, true, false)
	elif bs == "twin_feet":
		B.frustum(bm, -w * 0.30, 0.0, -foot, 0.55 * sc, w * 0.56, d * 1.20, w * 0.48, d * 1.08, true, true, false)
		B.frustum(bm, w * 0.30, 0.0, -foot, 0.55 * sc, w * 0.56, d * 1.20, w * 0.48, d * 1.08, true, true, false)
	elif bs == "stepped":
		B.frustum(sm, 0.0, 0.0, -foot, 0.35 * sc, w * 1.40, d * 1.40, w * 1.32, d * 1.32, true, true, false)
		B.frustum(bm, 0.0, 0.0, 0.35 * sc, 0.72 * sc, w * 1.16, d * 1.16, w * 1.10, d * 1.10, true, true, false)
	else:
		B.frustum(bm, 0.0, 0.0, -foot, 0.4 * sc, w * 1.20, d * 1.20, w * 1.10, d * 1.10, true, true, false)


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
	var split := {"spomenik_fin": 0.95, "stacked_core": 0.72, "crown_halo": 0.64, "wafer_caged": 0.88, "tuning_fork": 0.90, "circuit_spire": 0.92, "helical_shell": 0.86, "star_spindle": 0.85, "helical_flute": 0.78, "reliquary_lantern": 0.58}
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
				var z := _face_z(B, body0, body, 0.0, y0 + seg * f, side)
				if z == -INF and fam == "kerf_grid":
					face = -INF   # no stub of light hanging into a kerf
					break
				face = maxf(face, z)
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
	var S: KBuild = KSolids.new()
	S.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, gy, z) - origin))
	S.frustum(sm, 0.0, 0.0, -foot, ht + foot, w, d, w * 0.72, d * 0.68, true, true, false, bm)
	# Concentric eye-boss framing + glowing pupil slit
	S.box(bm, Vector3(0.0, ht * 0.68, 0.0), Vector3(w * 0.78, w * 0.44, d * 0.78), 0.0, false)
	S.box(gm, Vector3(0.0, ht * 0.68, d * 0.36), Vector3(w * 0.42, w * 0.24, 0.14 * sc), 0.0, false)
	if glow != "none":
		var sk := "mega_slit_amber" if glow == "amber" else "mega_slit_cyan"
		if mats.has(sk):
			S.box(sk, Vector3(0.0, ht * 0.68, d * 0.39), Vector3(0.16 * sc, w * 0.18, 0.12 * sc), 0.0, false)
	# Offering lip for wool ribbons
	S.box(sm, Vector3(0.0, ht * 0.42, d * 0.36), Vector3(w * 0.72, 0.22 * sc, 0.34 * sc), 0.0, false)
	KSolids.keep_joints(S.solids)
	# a milestone's own small carving
	var roll := {"inlay": absi(KRand.mix32(h + 71)) % KInlay.NAMES.size(), "inlay_size": 1}
	_emit_all(B, S.solids, clampf(float(rec.get("wear", 0.65)), 0.0, 1.0), sc,_height_fn(B, ground, origin), KInlay.code_of(roll, rec))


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
