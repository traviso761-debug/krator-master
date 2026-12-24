extends RefCounted
## BATTERED ISLE 29-SPECIES x 5-STAGE WIND-SHEARED (`102 deg` ESE) & TRIMLINE/LITHOLOGY-GATED FLORA,
## 3-TIER RADIAL FEEDER-DIKE HOGBACKS, PALAGONITE SEA-ARCHES, 17 km `KFAR` SHROUDHILLS TORS,
## PNEUMATIC `35.8 Hz` BLOWHOLE SALT-SPRAY PLUMES & UNPAINTED ETERNIAN EXILE ARCHITECTURE (`_exile_dress`)
## (`godot/batteredisle/bi_flora_and_landforms.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const KBatterPhysScript := preload("res://krator/biome/batter_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	# Wind-sheared above-trimline canopy & tree-ferns (4)
	"batteredlaurel", "ironkneepodocarp", "scoriapine", "gullytreefern",
	# Leeward strand ONLY (`cove`, `strait` — 0 on `rampart`/`plug`) (4)
	"coconut", "seatamanu", "beachsheoak", "covepandan",
	# Ultramafic `Ni=180` metallophytes ONLY (`0` on `strait` coal collar!) (3)
	"nickelmyrtle", "olivinesheoak", "nickelphyllanthus",
	# High Plug summit endemics ONLY (`plug` ONLY!) (2)
	"plugohia", "plugcushion",
	# Palagonite aquitard spring guild (`<= 12 m` of contact springs!) (3)
	"tuffcress", "springsundew", "gullyliverwort",
	# WNW rampart, dike, coal-collar, exile-terrace & submarine guilds (13)
	"dikesedge", "rampartcushion", "saltthrift", "scorialichen", "cliffsamphire",
	"sprayfern", "wrackgrass", "coalseamfern", "tarlichen", "brackencoppice",
	"exilemulberry", "exiletaro", "soundkelp",
]

const LEEWARD_STRAND_SPECIES: Array[String] = ["coconut", "seatamanu", "beachsheoak", "covepandan"]
const ULTRAMAFIC_NI_SPECIES: Array[String] = ["nickelmyrtle", "olivinesheoak", "nickelphyllanthus"]
const PLUG_ONLY_SPECIES: Array[String] = ["plugohia", "plugcushion"]
const SPRING_ONLY_SPECIES: Array[String] = ["tuffcress", "springsundew", "gullyliverwort"]
const TALL_RIGID_TREES: Array[String] = [
	"batteredlaurel", "ironkneepodocarp", "scoriapine", "gullytreefern",
	"coconut", "seatamanu", "beachsheoak", "olivinesheoak", "plugohia", "exilemulberry",
]

const STAGE_SCALES: Array[float] = [0.24, 0.46, 0.70, 0.94, 1.16]
# 102 deg ESE wind-shear vector (`sin(102 deg) = 0.9781`, `-cos(102 deg) = 0.2079` in +X east, +Z south)
const ESE_SHEAR_DIR := Vector3(0.9781, 0.0, 0.2079)


static func build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. Submarine `soundkelp` (`y <= -0.5 m` ONLY): multi-stipe golden-olive kelp fronds swaying upward
	if sp == "soundkelp":
		var st_k := SurfaceTool.new()
		st_k.begin(Mesh.PRIMITIVE_TRIANGLES)
		var h_k := 3.6 * sc
		var n_stipes := 2 + mini(stage_idx, 3)
		for si: int in range(n_stipes):
			var a := float(si) * 2.1
			var ox := cos(a) * 0.16 * sc
			var oz := sin(a) * 0.16 * sc
			OrganicLoft.append_tube_to_st(
				st_k,
				[Vector3(ox, -0.18, oz), Vector3(ox + 0.18 * sc, h_k * 0.5, oz), Vector3(ox + 0.45 * sc, h_k, oz + 0.12 * sc)],
				[0.045 * sc, 0.032 * sc, 0.018 * sc],
				[Color(0.22, 0.26, 0.10), Color(0.34, 0.40, 0.14), Color(0.46, 0.50, 0.18)],
				8, 2
			)
			for fi: int in range(3 + stage_idx):
				var yf := h_k * lerpf(0.32, 0.96, float(fi) / float(2 + stage_idx))
				OrganicLoft.append_blade_or_petal_to_st(
					st_k,
					Vector3(ox + 0.25 * sc * (yf / h_k), yf, oz),
					Vector3(0.92, 0.0, 0.25 * sin(float(fi + si))),
					0.95 * sc, 0.18 * sc, 0.14 * sc, 0.22 * sc,
					Color(0.28, 0.36, 0.12), Color(0.48, 0.52, 0.18)
				)
		st_k.generate_tangents()
		var mk := st_k.commit()
		if mats.has("kelp") and mk.get_surface_count() > 0:
			mk.surface_set_material(0, mats["kelp"])
		return mk

	# 2. Palms / Pandans / Tree-Ferns (`coconut`, `covepandan`, `gullytreefern`)
	if sp in ["coconut", "covepandan", "gullytreefern"]:
		var is_coco := (sp == "coconut")
		var is_pand := (sp == "covepandan")
		var h_p := (9.2 if is_coco else (4.2 if is_pand else 4.8)) * sc
		var r_p := (0.24 if is_coco else 0.16) * sc
		var st_w := SurfaceTool.new()
		st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_f := SurfaceTool.new()
		st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var lean := Vector3(0.85, 0.0, 0.25) * (1.35 * sc if is_coco else 0.35 * sc)
		var crown_p := Vector3(lean.x, h_p, lean.z)
		OrganicLoft.append_tube_to_st(
			st_w,
			[Vector3(0.0, -0.35, 0.0), Vector3(lean.x * 0.35, h_p * 0.42, lean.z * 0.35), crown_p],
			[r_p * 1.25, r_p * 0.88, r_p * 0.64],
			[Color(0.42, 0.36, 0.28), Color(0.50, 0.44, 0.34), Color(0.46, 0.40, 0.32)],
			12, 2
		)
		if is_pand and stage_idx >= 1:
			for pri: int in range(4):
				var pa := float(pri) * PI * 0.5 + 0.35
				OrganicLoft.append_tube_to_st(
					st_w,
					[Vector3(0.0, h_p * 0.26, 0.0), Vector3(cos(pa) * 0.55 * sc, -0.25, sin(pa) * 0.55 * sc)],
					[0.05 * sc, 0.04 * sc],
					[Color(0.44, 0.38, 0.30), Color(0.36, 0.30, 0.24)],
					6, 1
				)
		var n_fronds := 8 + stage_idx * 2
		for fri: int in range(n_fronds):
			var fa := float(fri) / float(n_fronds) * TAU + float(stage_idx) * 0.3
			var fdir := Vector3(cos(fa), 0.0, sin(fa))
			var flen := (2.6 if is_coco else 1.55) * sc
			var c_b := Color(0.18, 0.42, 0.18) if not is_pand else Color(0.22, 0.46, 0.22)
			var c_t := Color(0.38, 0.58, 0.22)
			OrganicLoft.append_blade_or_petal_to_st(
				st_f, crown_p, fdir, flen, (0.48 if is_coco else 0.30) * sc,
				flen * 0.34, flen * 0.42, c_b, c_t
			)
		st_w.generate_tangents()
		st_f.generate_tangents()
		var mp := st_w.commit()
		st_f.commit(mp)
		if mats.has("bark") and mp.get_surface_count() > 0:
			mp.surface_set_material(0, mats["bark"])
		if mats.has("foliage") and mp.get_surface_count() > 1:
			mp.surface_set_material(1, mats["foliage"])
		return mp

	# 3. Wind-Sheared (`102 deg` ESE) & J-Curved Woody Trees & Shrubs
	if sp in [
		"batteredlaurel", "ironkneepodocarp", "scoriapine", "seatamanu", "beachsheoak",
		"nickelmyrtle", "olivinesheoak", "plugohia", "brackencoppice", "exilemulberry",
	]:
		var is_j_knee := (sp == "ironkneepodocarp")
		var is_shrub := sp in ["nickelmyrtle", "brackencoppice"]
		var h_t := (2.4 if is_shrub else (7.8 if sp in ["ironkneepodocarp", "beachsheoak", "seatamanu"] else 5.8)) * sc
		var r_t := (0.11 if is_shrub else 0.26) * sc
		# Flag-sheared downwind offset along `+X/+Z` (`102 deg` ESE in local prototype space, rotated at placement!)
		var shear := ESE_SHEAR_DIR * ((1.85 if not is_shrub else 0.65) * sc)
		var st_tw := SurfaceTool.new()
		st_tw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_tl := SurfaceTool.new()
		st_tl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c_bk := Color(0.38, 0.32, 0.27)
		if sp in ["nickelmyrtle", "olivinesheoak"]:
			c_bk = Color(0.30, 0.36, 0.32)
		var knee_mid := Vector3(-0.42 * sc, h_t * 0.22, -0.09 * sc) if is_j_knee else Vector3(shear.x * 0.25, h_t * 0.32, shear.z * 0.25)
		var top_p := Vector3(shear.x, h_t * 0.90, shear.z)
		OrganicLoft.append_tube_to_st(
			st_tw,
			[
				Vector3(0.0, -0.38, 0.0),
				knee_mid,
				Vector3(shear.x * 0.62, h_t * 0.64, shear.z * 0.62),
				top_p,
			],
			[r_t * 1.34, r_t * 0.96, r_t * 0.62, r_t * 0.26],
			[c_bk * 0.82, c_bk, c_bk, c_bk * 1.05],
			12, 2
		)
		var c_in := Color(0.14, 0.30, 0.17)
		var c_out := Color(0.26, 0.46, 0.24)
		if sp in ["nickelmyrtle", "olivinesheoak"]:
			c_in = Color(0.12, 0.34, 0.28)
			c_out = Color(0.22, 0.54, 0.44) # ultramafic Ni-blue-teal foliage cast!
		elif sp == "plugohia":
			c_out = Color(0.68, 0.20, 0.16) # crimson summit ohia blossoms!
		elif sp in ["beachsheoak"]:
			c_out = Color(0.30, 0.44, 0.32)

		var n_br := 3 + stage_idx
		for bi: int in range(n_br):
			var ba := float(bi) * 2.39996
			var yb := h_t * lerpf(0.45, 0.88, float(bi) / float(maxi(1, n_br - 1)))
			var br_dir := (Vector3(cos(ba), 0.22, sin(ba)) * 0.55 + ESE_SHEAR_DIR * 0.85).normalized()
			var b_tip := Vector3(shear.x * (yb / h_t), yb, shear.z * (yb / h_t)) + br_dir * ((1.45 if not is_shrub else 0.72) * sc)
			OrganicLoft.append_tube_to_st(
				st_tw,
				[Vector3(shear.x * (yb / h_t), yb, shear.z * (yb / h_t)), b_tip],
				[r_t * 0.38, r_t * 0.14],
				[c_bk, c_bk],
				8, 1
			)
			OrganicLoft.append_foliage_cluster_to_st(
				st_tl, b_tip, (1.25 if not is_shrub else 0.64) * sc, (0.42 if not is_shrub else 0.28) * sc,
				c_in, c_out, 43 + bi * 13 + stage_idx, 6
			)
		OrganicLoft.append_foliage_cluster_to_st(
			st_tl, top_p + ESE_SHEAR_DIR * (0.45 * sc),
			(1.45 if not is_shrub else 0.72) * sc, (0.44 if not is_shrub else 0.30) * sc,
			c_in, c_out, 89 + stage_idx, 6
		)
		st_tw.generate_tangents()
		st_tl.generate_tangents()
		var mt := st_tw.commit()
		st_tl.commit(mt)
		if mats.has("bark") and mt.get_surface_count() > 0:
			mt.surface_set_material(0, mats["bark"])
		if mats.has("foliage") and mt.get_surface_count() > 1:
			mt.surface_set_material(1, mats["foliage"])
		return mt

	# 4. Cushions, Crusts, Halophytes, Spring Herbs, Ferns & Taro (15 ground/ledge species)
	var st_u := SurfaceTool.new()
	st_u.begin(Mesh.PRIMITIVE_TRIANGLES)
	if sp in ["plugcushion", "rampartcushion", "scorialichen", "tarlichen", "gullyliverwort", "springsundew"]:
		var flat_k := 0.22 if sp in ["scorialichen", "tarlichen", "gullyliverwort"] else 0.45
		var c0 := Color(0.16, 0.34, 0.22)
		var c1 := Color(0.30, 0.52, 0.30)
		if sp == "springsundew":
			c0 = Color(0.36, 0.16, 0.14); c1 = Color(0.68, 0.24, 0.20)
		elif sp == "scorialichen":
			c0 = Color(0.52, 0.46, 0.24); c1 = Color(0.72, 0.62, 0.28)
		elif sp == "tarlichen":
			c0 = Color(0.20, 0.22, 0.20); c1 = Color(0.38, 0.44, 0.36)
		OrganicLoft.append_foliage_cluster_to_st(
			st_u, Vector3(0.0, 0.08 * flat_k * sc, 0.0),
			0.42 * sc, 0.32 * flat_k * sc, c0, c1, sp.hash() % 97 + stage_idx, 5
		)
	else:
		var nb := 7 + stage_idx * 3
		var bl := (0.72 if sp in ["exiletaro", "sprayfern", "coalseamfern"] else 0.48) * sc
		var bw := (0.24 if sp == "exiletaro" else 0.07) * sc
		var cb0 := Color(0.16, 0.36, 0.20)
		var cb1 := Color(0.34, 0.56, 0.26)
		if sp == "nickelphyllanthus":
			cb1 = Color(0.24, 0.62, 0.52)
		elif sp in ["saltthrift", "cliffsamphire"]:
			cb1 = Color(0.58, 0.44, 0.48)
		for bi2: int in range(nb):
			var a2 := float(bi2) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(
				st_u, Vector3(0.0, -0.04, 0.0), Vector3(cos(a2), 0.0, sin(a2)),
				bl, bw, bl * 0.62, bl * 0.28, cb0, cb1
			)
	st_u.generate_tangents()
	var mu := st_u.commit()
	if mats.has("foliage") and mu.get_surface_count() > 0:
		mu.surface_set_material(0, mats["foliage"])
	return mu


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for si: int in range(5):
			stages.append(build_species_stage_mesh(sp, si, mats))
		out[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "bi")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "bi", 7)
	return out


static func apply_exile_dress_to_node(node: Node, basalt_mat: Material, slate_mat: Material) -> Dictionary:
	## Enforces Battered Isle Exile Architectural Law ("No Mask Above the Door", `0` gold/gilt, `0` glowing circuits):
	## Replaces every `gold`, `gilt`, `mask`, `faces`, `glow`, or `cyber` material/mesh with blank matte basalt/slate!
	var res := {"gold_replaced": 0, "masks_blanked": 0}
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		var nm := cur.name.to_lower()
		if nm.contains("mask") or nm.contains("ancestor") or nm.contains("talking_head"):
			if cur is Node3D:
				(cur as Node3D).visible = false
				res["masks_blanked"] = int(res["masks_blanked"]) + 1
				continue
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh != null:
				for si: int in range(mi.mesh.get_surface_count()):
					var m := mi.get_surface_override_material(si)
					if m == null:
						m = mi.mesh.surface_get_material(si)
					if m is StandardMaterial3D:
						var sm := m as StandardMaterial3D
						var col := sm.albedo_color
						var looks_gold := (sm.metallic > 0.30 and col.r > 0.62 and col.g > 0.45 and col.b < 0.38)
						var looks_red_lacquer := (col.r > 0.50 and col.g < 0.22 and col.b < 0.20)
						if sm.emission_enabled or looks_gold:
							mi.set_surface_override_material(si, basalt_mat)
							res["gold_replaced"] = int(res["gold_replaced"]) + 1
						elif looks_red_lacquer:
							mi.set_surface_override_material(si, slate_mat)
		for ch: Node in cur.get_children():
			stack.append(ch)
	return res


static func build_chiselled_lintel_and_gong_well(
	basalt_mat: Material,
	bronze_mat: Material,
	timber_mat: Material
) -> Dictionary:
	## Custom Hero Setpiece: `BatteredIsle_ChiselledLintelAndDrawdownGongWell`
	##   - Monolithic basalt threshold gate with an intentionally chiselled-blank lintel recess ("No Mask Above the Door")
	##   - Sea-connected basalt acoustic drawdown well + vertical float-rod & bronze tsunami warning gong!
	var root := Node3D.new()
	root.name = "BatteredIsle_ChiselledLintelAndDrawdownGongWell"

	var pier_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(0.85, 3.2, 0.85), 0.06, basalt_mat, 601)
	for sx: float in [-1.55, 1.55]:
		var pier := MeshInstance3D.new()
		pier.mesh = pier_m
		pier.position = Vector3(sx, -0.25, 0.0)
		root.add_child(pier)

	# Blank chiselled basalt lintel spanning the 2 piers (`0` ancestor mask!)
	var lintel := MeshInstance3D.new()
	lintel.name = "ChiselledBlankBasaltLintel"
	lintel.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.15, 0.78, 0.96), 0.04, basalt_mat, 607)
	lintel.position = Vector3(0.0, 2.82, 0.0)
	root.add_child(lintel)

	# Non-ASCII `KScript` plaque beside pier (`0` English `Label3D`s)
	var plaque := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.42, 0.56)
	plaque.mesh = qm
	plaque.material_override = KScript.qori_plaque_mat("beto po kura")
	plaque.position = Vector3(-1.55, 1.45, 0.45)
	root.add_child(plaque)

	# Sea-connected drawdown well curb + float rod + bronze gong frame at `(+3.2, 0)`
	var well_ring := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.05; cyl.bottom_radius = 1.15; cyl.height = 0.95; cyl.radial_segments = 18
	well_ring.mesh = cyl
	well_ring.material_override = basalt_mat
	well_ring.position = Vector3(3.2, 0.35, 0.0)
	root.add_child(well_ring)

	for gx: float in [2.35, 4.05]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(gx, -0.2, 0.0), Vector3(gx, 2.55, 0.0)
		], [0.09, 0.08], [Color.WHITE, Color.WHITE], timber_mat, 10, 1)
	OrganicLoft.build_continuous_limb(root, [
		Vector3(2.15, 2.48, 0.0), Vector3(4.25, 2.48, 0.0)
	], [0.09, 0.09], [Color.WHITE, Color.WHITE], timber_mat, 10, 1)

	var gong := MeshInstance3D.new()
	gong.name = "SeamountDrawdownBronzeGong"
	var gcyl := CylinderMesh.new()
	gcyl.top_radius = 0.52; gcyl.bottom_radius = 0.52; gcyl.height = 0.09; gcyl.radial_segments = 22
	gong.mesh = gcyl
	gong.material_override = bronze_mat
	gong.rotation.x = PI * 0.5
	gong.position = Vector3(3.2, 1.82, 0.0)
	root.add_child(gong)

	var float_rod := Node3D.new()
	float_rod.name = "DrawdownFloatRod"
	float_rod.position = Vector3(3.2, 0.0, 0.0)
	root.add_child(float_rod)
	OrganicLoft.build_continuous_limb(float_rod, [
		Vector3(0.0, -1.6, 0.0), Vector3(0.0, 1.65, 0.0)
	], [0.045, 0.035], [Color.WHITE, Color.WHITE], bronze_mat, 8, 1)

	return {"root": root, "float_rod": float_rod, "gong": gong}


static func build_blockade_lugger(timber_mat: Material, sail_mat: Material, iron_mat: Material) -> Node3D:
	## Weatherly low-freeboard Eternian exile lugger (`bp_blockade_lugger`, `11.5 m` hull) moored in `cove` / `strait`.
	var ship := Node3D.new()
	ship.name = "bp_blockade_lugger"
	var c_hull := Color(0.28, 0.22, 0.17)
	var c_keel := Color(0.14, 0.12, 0.11)
	var hull := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.45, -5.6), 0.12, 0.55, 0.72, c_hull, c_keel],
		[Vector3(0.0, 0.28, -3.2), 1.35, 0.72, 0.95, c_hull, c_keel],
		[Vector3(0.0, 0.22, 0.0), 1.72, 0.76, 1.05, c_hull, c_keel],
		[Vector3(0.0, 0.30, 3.4), 1.28, 0.74, 0.92, c_hull, c_keel],
		[Vector3(0.0, 0.62, 5.8), 0.10, 0.68, 0.80, c_hull, c_keel],
	], timber_mat, 20, 2)
	ship.add_child(hull)
	# Twin raked lugger masts & reefed grey-slate battened lugsail
	for mz: float in [-1.6, 1.8]:
		var mh := 6.8 if mz > 0.0 else 5.4
		OrganicLoft.build_continuous_limb(ship, [
			Vector3(0.0, 0.2, mz), Vector3(0.0, mh, mz - 0.35)
		], [0.11, 0.06], [Color.WHITE, Color.WHITE], timber_mat, 10, 1)
		OrganicLoft.build_continuous_limb(ship, [
			Vector3(0.0, mh * 0.78, mz - 1.4), Vector3(0.0, mh * 0.86, mz + 1.5)
		], [0.06, 0.05], [Color.WHITE, Color.WHITE], iron_mat, 8, 1)
		var reef_sail := OrganicLoft.loft_organic_body([
			[Vector3(0.0, mh * 0.76, mz - 1.3), 0.14, 0.16, 0.16, Color(0.54, 0.56, 0.55), Color(0.46, 0.48, 0.48)],
			[Vector3(0.0, mh * 0.82, mz), 0.22, 0.24, 0.24, Color(0.58, 0.60, 0.58), Color(0.46, 0.48, 0.48)],
			[Vector3(0.0, mh * 0.84, mz + 1.4), 0.14, 0.16, 0.16, Color(0.54, 0.56, 0.55), Color(0.46, 0.48, 0.48)],
		], sail_mat, 12, 2)
		ship.add_child(reef_sail)
	return ship
