extends RefCounted
## NE Outer Wall ("Glass-Skarn Bastion") 20-Species 5-Stage Flora, Zoned Mineral Springs & Stepped
## Silica Sinter Terraces, N25E/N05W Basalt Dikes, Pseudotachylite Spires, Monumental Epidote Cave
## Portals, Subterranean Marble Hall Vault + Giant Replacement Selenite Crystals, Hydrated Coyote/Hum
## Kit Architecture & 5 Trade Goods (`godot/neouterwall/nw_flora_and_cave.gd`).
## Strict zero-bioluminescence & matte-organic rules: 0 biological emissives, 0 English Label3Ds.

const KRand := preload("res://tests/rand/krand.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const SPECIES_LIST: Array[String] = [
	"treefern", "skarnpodo", "dikeplum", "furlarch", "stonepine",
	"skarnwillow", "pinemat", "reed", "sintersedge", "cottongrass",
	"wallfern", "steambracken", "steamclubmoss", "cauldronliverwort", "bladderpool",
	"epidotecushion", "garnetlichen", "cloudberry", "marblethyme", "frostcoral",
]

const STAGE_SCALES: Array[float] = [0.24, 0.46, 0.70, 1.00, 1.26]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_w: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-5 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func _min_8pt_y(sampler: RefCounted, cx: float, cz: float, rx: float, rz: float, yaw: float) -> float:
	var cy := float(sampler.call("terrain_h", cx, cz))
	var lo := cy
	var ca := cos(yaw)
	var sa := sin(yaw)
	for i: int in range(8):
		var a := float(i) * TAU / 8.0
		var lx := cos(a) * rx
		var lz := sin(a) * rz
		var wx := cx + lx * ca - lz * sa
		var wz := cz + lx * sa + lz * ca
		lo = minf(lo, float(sampler.call("terrain_h", wx, wz)))
	return lo


static func build_all_species_prototypes(flora_mat: Material) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in SPECIES_LIST:
		var stages: Array[ArrayMesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var salt := sp.hash() + stg * 31

	if sp == "treefern":
		# Warm-ring KTHERM < 22 C hydrothermal tree-fern: fibrous dark trunk + arching frond crown (`0` umbrella sticks!)
		var h := 3.8 * sc
		var c_bk := OrganicLoft.srgb(0.24, 0.16, 0.11)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.15, 0.0), Vector3(0.04 * sc, h * 0.48, -0.02 * sc), Vector3(0.0, h, 0.0)
		], [0.24 * sc, 0.19 * sc, 0.16 * sc], [c_bk, c_bk, c_bk], 10, 2)
		var n_fr := 6 + stg * 2
		var c_fb := OrganicLoft.srgb(0.18, 0.42, 0.15)
		var c_ft := OrganicLoft.srgb(0.36, 0.62, 0.22)
		for fi: int in range(n_fr):
			var a := float(fi) / float(n_fr) * TAU + float(stg) * 0.3
			var d := Vector3(cos(a), 0.0, sin(a))
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, h * 0.96, 0.0), d, 1.95 * sc, 0.46 * sc, 0.68 * sc, 0.52 * sc, c_fb, c_ft)
	elif sp in ["skarnpodo", "furlarch", "stonepine", "dikeplum", "skarnwillow"]:
		var is_larch := (sp == "furlarch")
		var is_pine := (sp == "stonepine")
		var is_plum := (sp == "dikeplum")
		var is_willow := (sp == "skarnwillow")
		var h := (7.2 if sp == "skarnpodo" else (6.6 if is_larch else (6.2 if is_pine else (4.4 if is_plum else 2.8)))) * sc
		var c_bk := OrganicLoft.srgb(0.46, 0.43, 0.39) if is_larch else (OrganicLoft.srgb(0.32, 0.17, 0.16) if is_plum else OrganicLoft.srgb(0.28, 0.22, 0.17))
		var lean := 0.22 * sc if (is_plum or is_willow) else 0.08 * sc
		var top_p := Vector3(lean, h * 0.88, 0.05 * sc)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.22, 0.0),
			Vector3(lean * 0.4, h * 0.44, 0.0),
			top_p,
		], [0.30 * sc, 0.21 * sc, 0.10 * sc], [c_bk, c_bk, c_bk], 10, 2)

		var c_in := OrganicLoft.srgb(0.16, 0.32, 0.18) if sp == "skarnpodo" else (
			OrganicLoft.srgb(0.36, 0.46, 0.28) if is_larch else (
			OrganicLoft.srgb(0.18, 0.34, 0.20) if is_pine else (
			OrganicLoft.srgb(0.28, 0.36, 0.18) if is_plum else OrganicLoft.srgb(0.26, 0.42, 0.24))))
		var c_out := c_in.lerp(OrganicLoft.srgb(0.62, 0.68, 0.42) if is_larch else OrganicLoft.srgb(0.36, 0.56, 0.30), 0.42)
		if is_plum and stg >= 3:
			c_out = c_out.lerp(OrganicLoft.srgb(0.58, 0.24, 0.28), 0.32)

		var n_tiers := 2 + mini(stg, 3)
		for ti: int in range(n_tiers):
			var u := float(ti) / float(maxi(1, n_tiers - 1))
			var by := h * lerpf(0.45 if not is_pine else 0.62, 0.92, u)
			var ba := float(ti) * 2.25 + float(stg) * 0.5
			var br_len := (1.55 if is_pine else 1.15) * sc * (1.12 - 0.38 * u)
			var btip := Vector3(lean * u + cos(ba) * br_len, by + 0.28 * sc, sin(ba) * br_len)
			OrganicLoft.append_tube_to_st(st, [
				Vector3(lean * u * 0.6, by - 0.18 * sc, 0.0), btip
			], [0.11 * sc, 0.045 * sc], [c_bk, c_bk], 7, 1)
			OrganicLoft.append_foliage_cluster_to_st(st, btip, (1.28 if is_pine else 0.92) * sc, (0.48 if is_pine else 0.62) * sc, c_in, c_out, salt + ti * 17, 6)
		OrganicLoft.append_foliage_cluster_to_st(st, top_p + Vector3(0.0, 0.22 * sc, 0.0), (1.42 if is_pine else 0.96) * sc, 0.55 * sc, c_in, c_out, salt + 99, 7)
	elif sp in ["reed", "sintersedge", "cottongrass"]:
		# Tapering arching culms pinching cleanly to 0 at staggered heights (ZERO flat hedge-wall quads!)
		var n_bl := 12 + stg * 3
		var len_b := (1.55 if sp == "reed" else (0.78 if sp == "sintersedge" else 0.66)) * sc
		var c0 := OrganicLoft.srgb(0.24, 0.38, 0.18) if sp != "sintersedge" else OrganicLoft.srgb(0.32, 0.44, 0.20)
		var c1 := OrganicLoft.srgb(0.56, 0.58, 0.34) if sp == "reed" else OrganicLoft.srgb(0.46, 0.58, 0.28)
		for bi: int in range(n_bl):
			var a := float(bi) * 2.39996 + float(stg) * 0.2
			var r0 := 0.04 * sc * float(bi % 4)
			var d := Vector3(cos(a), 0.0, sin(a))
			var stag := 0.78 + 0.38 * float((bi * 7) % 5) / 4.0
			OrganicLoft.append_blade_or_petal_to_st(st, d * r0, d, len_b * stag * 0.52, 0.075 * sc, len_b * stag, 0.22 * len_b, c0, c1)
			if sp == "cottongrass" and stg >= 2 and (bi % 3 == 0):
				var tip := d * (r0 + len_b * stag * 0.46) + Vector3(0.0, len_b * stag * 0.62, 0.0)
				OrganicLoft.append_foliage_cluster_to_st(st, tip, 0.085 * sc, 0.075 * sc, OrganicLoft.srgb(0.84, 0.84, 0.80), Color.WHITE, salt + bi, 3)
	elif sp in ["wallfern", "steambracken", "steamclubmoss"]:
		var n_fr := 7 + stg * 2
		var fl := (0.85 if sp == "steambracken" else 0.58) * sc
		var cb := OrganicLoft.srgb(0.22, 0.36, 0.14) if sp != "steambracken" else OrganicLoft.srgb(0.34, 0.36, 0.14)
		var ct := OrganicLoft.srgb(0.42, 0.58, 0.22) if sp != "steambracken" else OrganicLoft.srgb(0.58, 0.46, 0.18)
		for fi2: int in range(n_fr):
			var a2 := float(fi2) / float(n_fr) * TAU + float(stg) * 0.4
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.02, 0.0), Vector3(cos(a2), 0.0, sin(a2)), fl, 0.18 * sc, 0.34 * sc, 0.18 * sc, cb, ct)
	else:
		# Cushion / mat / prostrate alpine & mineral guilds: `pinemat`, `epidotecushion`, `garnetlichen`, `cauldronliverwort`, `bladderpool`, `cloudberry`, `marblethyme`, `frostcoral`
		var rx := (1.15 if sp == "pinemat" else (0.68 if sp == "epidotecushion" else 0.52)) * sc
		var ry := (0.30 if sp == "pinemat" else (0.28 if sp in ["epidotecushion", "frostcoral"] else 0.14)) * sc
		var c_in := OrganicLoft.srgb(0.20, 0.34, 0.18)
		var c_out := OrganicLoft.srgb(0.34, 0.50, 0.26)
		if sp == "epidotecushion":
			c_in = OrganicLoft.srgb(0.22, 0.44, 0.26)
			c_out = OrganicLoft.srgb(0.42, 0.66, 0.38)
		elif sp == "garnetlichen":
			c_in = OrganicLoft.srgb(0.62, 0.22, 0.07)
			c_out = OrganicLoft.srgb(0.86, 0.42, 0.10)
		elif sp == "marblethyme":
			c_in = OrganicLoft.srgb(0.24, 0.34, 0.22)
			c_out = OrganicLoft.srgb(0.54, 0.36, 0.62) if stg >= 2 else OrganicLoft.srgb(0.36, 0.48, 0.30)
		elif sp == "cloudberry":
			c_in = OrganicLoft.srgb(0.26, 0.38, 0.16)
			c_out = OrganicLoft.srgb(0.76, 0.48, 0.14) if stg >= 3 else OrganicLoft.srgb(0.42, 0.52, 0.22)
		elif sp == "bladderpool":
			c_in = OrganicLoft.srgb(0.18, 0.36, 0.26)
			c_out = OrganicLoft.srgb(0.66, 0.58, 0.18)
		elif sp == "frostcoral":
			c_in = OrganicLoft.srgb(0.58, 0.62, 0.64)
			c_out = OrganicLoft.srgb(0.78, 0.82, 0.84)
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, ry * 0.45, 0.0), rx, ry, c_in, c_out, salt, 6)

	st.generate_tangents()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_springs_cave_and_kits(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	coyote_kit: Dictionary,
	korona_kit: Dictionary
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "NeOuterWallLandformsAndSites"
	parent.add_child(grp)

	var avoid_2d: Array = []
	var hot_vents_2d: Array = []
	var springs_built := 0
	var sinter_treads := 0
	var dikes_or_spires := 0
	var selenite_crystals := 0
	var cupolas_built := 0
	var buildings_placed := 0
	var trade_placed := 0
	var lights_out: Array[OmniLight3D] = []

	# 1. Station-specific hydrothermal springs, stepped sinter stairs, dike fins, pseudotachylite spires, cave portals & subterranean Marble Hall!
	if station_id in ["vitreous", "garnet"]:
		var is_garnet := (station_id == "garnet")
		var sp_specs: Array = [
			[28.0, 54.0, 7.6, "spring_vitreous", 86.0],
			[62.0, 22.0, 5.4, "spring_copper", 54.0],
			[-26.0, 60.0, 5.0, "spring_rust", 48.0],
			[50.0, -18.0, 4.8, "spring_sinter", 72.0],
			[-88.0, 16.0, 5.2, "spring_warm", 34.0],
		] if not is_garnet else [
			[24.0, 48.0, 7.2, "spring_garnet", 82.0],
			[56.0, 14.0, 5.2, "spring_rust", 52.0],
			[-24.0, 52.0, 4.8, "spring_sinter", 68.0],
		]
		for srec: Array in sp_specs:
			var sx := float(srec[0])
			var sz := float(srec[1])
			var sr := float(srec[2])
			var mkey := str(srec[3])
			var temp_c := float(srec[4])
			_add_circular_mineral_spring(grp, sampler, sx, sz, sr, mats[mkey] as Material, mats["sinter_rim"] as Material, temp_c >= 52.0, mats["steam_puff"] as Material)
			springs_built += 1
			avoid_2d.append(Vector3(sx, sz, sr + 4.5))
			hot_vents_2d.append(Vector3(sx, sz, temp_c))

		# Stepped white silica sinter terrace stair discs (`7` treads on vitreous, `5` treads on garnet)
		var n_tr := 7 if not is_garnet else 5
		var p0 := Vector2(28.0, 54.0) if not is_garnet else Vector2(24.0, 48.0)
		var p1 := Vector2(-12.0, -8.0) if not is_garnet else Vector2(-10.0, -6.0)
		for ti: int in range(n_tr):
			var u := float(ti + 1) / float(n_tr + 1)
			var tp := p0.lerp(p1, u)
			var tr_r := lerpf(11.5, 8.2, u)
			_add_sinter_tread_pool(grp, sampler, tp.x, tp.y, tr_r, mats["spring_vitreous" if not is_garnet else "spring_garnet"] as Material, mats["sinter_rim"] as Material)
			sinter_treads += 1
			avoid_2d.append(Vector3(tp.x, tp.y, tr_r + 2.5))

		# Seated polygonal basalt dike fins along N25E (`vitreous`) or N05W (`garnet`)
		var yaw_d := deg_to_rad(25.0 if not is_garnet else -5.0)
		for di: int in range(9):
			var dx := -105.0 + float(di % 3) * 76.0 + float(di / 3) * 14.0
			var dz := -18.0 + float(di / 3) * 54.0
			var ty := float(sampler.call("terrain_h", dx, dz))
			var wy := float(sampler.call("water_h", dx, dz))
			if ty < wy - 1.5:
				continue
			var fh := 7.5 + float(di % 4) * 2.4
			var fw := 3.4
			var fl := 15.0 + float(di % 3) * 4.5
			var lo_y := _min_8pt_y(sampler, dx, dz, fw * 0.5, fl * 0.5, yaw_d)
			var fmi := MeshInstance3D.new()
			fmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(fw, fh + (ty - lo_y) + 6.0, fl), 0.14, mats["basalt_dike"] as Material, 301 + di)
			fmi.position = Vector3(dx, lo_y - 5.5, dz)
			fmi.rotation.y = yaw_d
			grp.add_child(fmi)
			dikes_or_spires += 1
			avoid_2d.append(Vector3(dx, dz, 9.0))

	elif station_id == "badlands":
		# 12 deeply-seated black-rust magnetite ore monolith knobs crowning interfluve ridges
		var knobs := [
			[-118.0, -74.0, 7.5], [-52.0, -64.0, 8.8], [14.0, -78.0, 8.0], [92.0, -68.0, 9.4],
			[-124.0, 42.0, 7.2], [-18.0, 56.0, 8.4], [86.0, 38.0, 9.8], [128.0, 92.0, 7.4],
			[-96.0, 118.0, 8.0], [8.0, 124.0, 7.0], [116.0, -124.0, 8.5], [-36.0, -128.0, 7.6],
		]
		for ki: int in range(knobs.size()):
			var kr: Array = knobs[ki]
			var kx := float(kr[0])
			var kz := float(kr[1])
			var kh := float(kr[2])
			var lo_k := _min_8pt_y(sampler, kx, kz, 4.5, 4.5, float(ki) * 0.5)
			var ty_k := float(sampler.call("terrain_h", kx, kz))
			var kmi := MeshInstance3D.new()
			kmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(8.5, kh + (ty_k - lo_k) + 6.0, 7.2), 0.18, mats["magnetite_ore"] as Material, 411 + ki)
			kmi.position = Vector3(kx, lo_k - 5.5, kz)
			kmi.rotation.y = float(ki) * 0.62
			grp.add_child(kmi)
			dikes_or_spires += 1
			avoid_2d.append(Vector3(kx, kz, 8.0))

	elif station_id == "shoulder":
		# 14 rotational megabreccia landslip spires & polished black pseudotachylite fault-mirror slabs!
		for si: int in range(14):
			var sx2 := -112.0 + float(si % 4) * 72.0 + sin(float(si) * 1.9) * 14.0
			var sz2 := -96.0 + float(si / 4) * 68.0 + cos(float(si) * 1.3) * 12.0
			if Vector2(sx2 + 24.0, sz2 - 46.0).length() < 32.0:
				continue
			var lo_s := _min_8pt_y(sampler, sx2, sz2, 3.8, 5.2, float(si) * 0.4)
			var ty_s := float(sampler.call("terrain_h", sx2, sz2))
			var sh_h := 9.0 + float(si % 5) * 2.8
			var use_mirror := (si % 3 == 0)
			var smi := MeshInstance3D.new()
			smi.mesh = OrganicLoft.build_bevelled_rock_mesh(
				Vector3(3.4 if use_mirror else 6.8, sh_h + (ty_s - lo_s) + 7.0, 13.5 if use_mirror else 6.4),
				0.10 if use_mirror else 0.18,
				mats["pseudotachylite" if use_mirror else "megabreccia"] as Material,
				521 + si
			)
			smi.position = Vector3(sx2, lo_s - 6.5, sz2)
			smi.rotation = Vector3(0.0, 0.08 * sin(float(si)), -0.14 if not use_mirror else -0.06)
			grp.add_child(smi)
			dikes_or_spires += 1
			avoid_2d.append(Vector3(sx2, sz2, 8.5))

	elif station_id == "steam":
		# Monumental 90x30 m `cav_epidote_inner_mouth` marble-skarn portal hood at `(0, -84)` + sulfur & copper springs + 6-tread sinter stair!
		_build_cave_portal_hood(grp, sampler, 0.0, -86.0, 44.0, 26.0, mats["marble_skarn"] as Material, mats["cave_throat_dark"] as Material)
		avoid_2d.append(Vector3(0.0, -84.0, 42.0))
		_add_circular_mineral_spring(grp, sampler, 0.0, -56.0, 7.8, mats["spring_sulfur"] as Material, mats["sinter_rim"] as Material, true, mats["steam_puff"] as Material)
		_add_circular_mineral_spring(grp, sampler, 28.0, -34.0, 5.6, mats["spring_copper"] as Material, mats["sinter_rim"] as Material, true, mats["steam_puff"] as Material)
		springs_built += 2
		hot_vents_2d.append(Vector3(0.0, -56.0, 76.0))
		hot_vents_2d.append(Vector3(28.0, -34.0, 58.0))
		avoid_2d.append(Vector3(0.0, -56.0, 12.0))
		avoid_2d.append(Vector3(28.0, -34.0, 9.5))
		for ti2: int in range(6):
			var u2 := float(ti2 + 1) / 7.0
			var tz2 := lerpf(-54.0, -2.0, u2)
			_add_sinter_tread_pool(grp, sampler, 2.0, tz2, lerpf(10.5, 7.6, u2), mats["spring_sulfur"] as Material, mats["sinter_rim"] as Material)
			sinter_treads += 1
			avoid_2d.append(Vector3(2.0, tz2, 11.0))

	elif station_id == "portal":
		# Glaciated +5,900 m `60x22 m` `cav_epidote_portal` outer cave mouth at `(0, -64)` + calved ice-rimmed blocks!
		_build_cave_portal_hood(grp, sampler, 0.0, -66.0, 31.0, 21.0, mats["marble_skarn"] as Material, mats["cave_throat_dark"] as Material)
		avoid_2d.append(Vector3(0.0, -64.0, 32.0))
		for bi2: int in range(12):
			var bx2 := -88.0 + float(bi2 % 4) * 56.0 + sin(float(bi2) * 2.1) * 10.0
			var bz2 := -32.0 + float(bi2 / 4) * 44.0
			if absf(bx2 + 8.0) < 18.0:
				bx2 += 26.0
			var lo_b := _min_8pt_y(sampler, bx2, bz2, 3.2, 3.2, float(bi2))
			var ty_b := float(sampler.call("terrain_h", bx2, bz2))
			var bmi := MeshInstance3D.new()
			bmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(5.8, 3.6 + (ty_b - lo_b) + 3.5, 4.8), 0.16, mats["firn_ice_rock"] as Material, 631 + bi2)
			bmi.position = Vector3(bx2, lo_b - 3.2, bz2)
			bmi.rotation.y = float(bi2) * 0.85
			grp.add_child(bmi)
			dikes_or_spires += 1
			avoid_2d.append(Vector3(bx2, bz2, 6.0))

	elif station_id == "cave":
		# Subterranean +5,750 m MARBLE HALL: full enclosed overhead vault dome + 5 dissolution cupolas (0 sky leak!),
		# giant angled chisel-tip replacement selenite/gypsum crystal beams (2.5-11.5 m), shark-tooth druses, ceiling chandeliers,
		# steaming -79 m hypogene fault-feeder well plume, and warm Coyote pilgrim brazier lights!
		var c_res := _build_subterranean_marble_hall(grp, sampler, mats)
		selenite_crystals = int(c_res["crystals"])
		cupolas_built = int(c_res["cupolas"])
		for lt: OmniLight3D in (c_res["lights"] as Array):
			lights_out.append(lt)

	# 2. Hydrated Cultural Kit Architecture (`coyote.glb` + `korona.glb`) & 5 1K-PBR Trade Goods (`0` English Label3Ds!)
	var b_specs: Array = []
	if station_id == "vitreous":
		b_specs = [
			[coyote_kit, "cy_stage_house#0", -82.0, 74.0, 0.42],
			[coyote_kit, "cy_runners_post#0", -64.0, 82.0, -0.35],
			[coyote_kit, "cy_larder#0", -94.0, 62.0, 1.15],
			[coyote_kit, "cy_milestone#0", -54.0, 66.0, 0.20],
		]
	elif station_id == "garnet":
		b_specs = [
			[coyote_kit, "cy_adit#0", -82.0, 72.0, 0.55],
			[coyote_kit, "cy_sorting_shed#0", -66.0, 64.0, -0.25],
			[coyote_kit, "cy_stone_store#0", -88.0, 56.0, 0.90],
			[coyote_kit, "cy_cairn#0", -56.0, 76.0, 0.0],
		]
	elif station_id == "badlands":
		b_specs = [
			[coyote_kit, "cy_ore_bench#0", -68.0, 64.0, 0.30],
			[coyote_kit, "cy_tipi_m#0", -80.0, 72.0, -0.50],
			[coyote_kit, "cy_tipi_s#0", -58.0, 74.0, 0.85],
			[coyote_kit, "cy_cairn#0", -52.0, 54.0, 0.10],
		]
	elif station_id == "shoulder":
		b_specs = [
			[coyote_kit, "cy_wall_tower#0", -24.0, 46.0, 0.12],
			[coyote_kit, "cy_wall_run#0", -24.0, 31.0, 0.12],
			[coyote_kit, "cy_stone_house#0", -38.0, 54.0, 0.65],
			[coyote_kit, "cy_ostrich_pen#0", -12.0, 60.0, -0.30],
		]
	elif station_id == "steam":
		b_specs = [
			[coyote_kit, "cy_phoenix_altar#0", 78.0, -22.0, -0.75],
			[korona_kit, "kor_hum_shrine#0", 66.0, -32.0, -0.45],
			[coyote_kit, "cy_carved_band#0", 86.0, -12.0, -1.10],
		]
	elif station_id == "portal":
		# Seven carved stone pilgrim cairns leading up the firn ridge directly into `cav_epidote_portal`!
		for ci: int in range(7):
			var u_c := float(ci) / 6.0
			var cz_c := lerpf(52.0, -40.0, u_c)
			var cx_c := -8.0 + 10.0 * sin(cz_c * 0.025) + (3.2 if (ci % 2 == 0) else -3.2)
			b_specs.append([coyote_kit, "cy_cairn#0" if ci % 3 != 1 else "cy_carved_band#0", cx_c, cz_c, float(ci) * 0.45])
	elif station_id == "cave":
		b_specs = [
			[coyote_kit, "cy_cairn#0", -46.0, 18.0, 0.25],
			[coyote_kit, "cy_carved_band#0", -18.0, 12.0, -0.35],
			[coyote_kit, "cy_cairn#0", 16.0, 22.0, 0.70],
		]

	var camp_anchor := Vector2(-68.0, 66.0)
	for bi_p: int in range(b_specs.size()):
		var br: Array = b_specs[bi_p]
		var kdict: Dictionary = br[0]
		var pid := str(br[1])
		var bx := float(br[2])
		var bz := float(br[3])
		var byaw := float(br[4])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, kdict, pid, "NwKit_%s_%d" % [station_id, bi_p], bx, bz, byaw, 1.0, sampler, mats["sinter_rim"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 9.5))
			if buildings_placed == 1:
				camp_anchor = Vector2(bx, bz)

	# 3. 5 Canonical NE Outer Wall 1K-PBR Trade Goods + Non-ASCII `KScript` Stone Plaque (`0` English Label3Ds!)
	trade_placed = _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 8.0, camp_anchor.y - 6.0, 7.5))

	return {
		"avoid_2d": avoid_2d,
		"hot_vents_2d": hot_vents_2d,
		"springs_built": springs_built,
		"sinter_treads": sinter_treads,
		"dikes_or_spires": dikes_or_spires,
		"selenite_crystals": selenite_crystals,
		"cupolas_built": cupolas_built,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
		"lights": lights_out,
	}


static func _add_circular_mineral_spring(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	rad: float,
	water_mat: Material,
	rim_mat: Material,
	steaming: bool,
	steam_mat: Material
) -> void:
	# Sample 12 perimeter points so the smooth 48-seg water disc & bevelled sinter rim collar sit flush on sloped aprons!
	var hi_y := float(sampler.call("terrain_h", cx, cz))
	var lo_y := hi_y
	for i: int in range(12):
		var a := float(i) * TAU / 12.0
		var py := float(sampler.call("terrain_h", cx + cos(a) * rad, cz + sin(a) * rad))
		hi_y = maxf(hi_y, py)
		lo_y = minf(lo_y, py)
	var surf_y := hi_y + 0.16

	# Bevelled 48-seg sinter/travertine rim annulus grounded to `lo_y - 1.4 m`
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_seg := 48
	var r_in := rad * 0.94
	var r_out := rad + 1.35
	var y_top := surf_y + 0.18
	var y_bot := lo_y - 1.40
	var cw := Color.WHITE
	for si: int in range(n_seg):
		var a0 := float(si) / float(n_seg) * TAU
		var a1 := float(si + 1) / float(n_seg) * TAU
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var pi0 := Vector3(cx, y_top, cz) + d0 * r_in
		var pi1 := Vector3(cx, y_top, cz) + d1 * r_in
		var po0 := Vector3(cx, y_top - 0.08, cz) + d0 * r_out
		var po1 := Vector3(cx, y_top - 0.08, cz) + d1 * r_out
		var pb0 := Vector3(cx, y_bot, cz) + d0 * (r_out + 0.9)
		var pb1 := Vector3(cx, y_bot, cz) + d1 * (r_out + 0.9)
		var pb_in0 := Vector3(cx, y_top - 1.2, cz) + d0 * (r_in * 0.85)
		var pb_in1 := Vector3(cx, y_top - 1.2, cz) + d1 * (r_in * 0.85)
		OrganicLoft._tri(st, [pi0, Vector3.UP, Vector2(0, 0), cw], [po0, Vector3.UP, Vector2(1, 0), cw], [pi1, Vector3.UP, Vector2(0, 1), cw])
		OrganicLoft._tri(st, [pi1, Vector3.UP, Vector2(0, 1), cw], [po0, Vector3.UP, Vector2(1, 0), cw], [po1, Vector3.UP, Vector2(1, 1), cw])
		OrganicLoft._tri(st, [po0, d0, Vector2(0, 0), cw], [pb0, d0, Vector2(0, 1), cw], [po1, d1, Vector2(1, 0), cw])
		OrganicLoft._tri(st, [po1, d1, Vector2(1, 0), cw], [pb0, d0, Vector2(0, 1), cw], [pb1, d1, Vector2(1, 1), cw])
		OrganicLoft._tri(st, [pi0, -d0, Vector2(0, 0), cw], [pi1, -d1, Vector2(1, 0), cw], [pb_in0, -d0, Vector2(0, 1), cw])
		OrganicLoft._tri(st, [pi1, -d1, Vector2(1, 0), cw], [pb_in1, -d1, Vector2(1, 1), cw], [pb_in0, -d0, Vector2(0, 1), cw])
	st.generate_tangents()
	var rim_mi := MeshInstance3D.new()
	rim_mi.mesh = st.commit()
	rim_mi.material_override = rim_mat
	parent.add_child(rim_mi)

	var cyl := CylinderMesh.new()
	cyl.top_radius = r_in + 0.06
	cyl.bottom_radius = r_in + 0.06
	cyl.height = 0.08
	cyl.radial_segments = 48
	cyl.rings = 1
	var w_mi := MeshInstance3D.new()
	w_mi.mesh = cyl
	w_mi.material_override = water_mat
	w_mi.position = Vector3(cx, surf_y, cz)
	parent.add_child(w_mi)

	if steaming and steam_mat != null:
		_add_shaded_steam_emitter(parent, Vector3(cx, surf_y + 0.25, cz), rad * 0.45, steam_mat)


static func _add_sinter_tread_pool(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	rad: float,
	water_mat: Material,
	rim_mat: Material
) -> void:
	_add_circular_mineral_spring(parent, sampler, cx, cz, rad, water_mat, rim_mat, false, null)


static func _add_shaded_steam_emitter(parent: Node3D, pos: Vector3, radius: float, steam_mat: Material) -> void:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = 22
	gp.lifetime = 4.2
	gp.preprocess = 2.0
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.8, radius)
	pm.direction = Vector3(0.18, 1.0, 0.12)
	pm.spread = 18.0
	pm.initial_velocity_min = 0.9
	pm.initial_velocity_max = 1.8
	pm.gravity = Vector3(0.25, 0.35, 0.15)
	pm.scale_min = 2.4
	pm.scale_max = 5.2
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(0.86, 0.88, 0.90, 0.0),
		Color(0.88, 0.90, 0.92, 0.26),
		Color(0.86, 0.88, 0.90, 0.14),
		Color(0.84, 0.86, 0.88, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	qm.material = steam_mat
	gp.draw_pass_1 = qm
	parent.add_child(gp)


static func _build_cave_portal_hood(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	half_span: float,
	arch_h: float,
	rock_mat: Material,
	dark_throat_mat: Material
) -> void:
	var flr_y := float(sampler.call("terrain_h", cx, cz + 6.0))
	# Sculpted multi-block banded-marble & epidote-skarn portal arch embedded deep into the cliff wall
	var n_blocks := 15
	for bi: int in range(n_blocks):
		var u := float(bi) / float(n_blocks - 1)
		var ang := u * PI
		var bx := cx - cos(ang) * half_span
		var by := flr_y + sin(ang) * arch_h
		var bw := (half_span * PI / float(n_blocks)) * 1.42
		var bh := 7.5 + 3.2 * sin(ang)
		var bmi := MeshInstance3D.new()
		bmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(bw, bh, 22.0), 0.16, rock_mat, 701 + bi)
		bmi.position = Vector3(bx, by - bh * 0.42, cz - 4.0)
		bmi.rotation.z = ang - PI * 0.5
		parent.add_child(bmi)

	# Receding pitch-dark subterranean throat chamber backing inside the arch so exterior sky never peeks through!
	var cyl := CylinderMesh.new()
	cyl.top_radius = half_span * 0.92
	cyl.bottom_radius = half_span * 0.96
	cyl.height = 26.0
	cyl.radial_segments = 32
	var throat_mi := MeshInstance3D.new()
	throat_mi.mesh = cyl
	throat_mi.material_override = dark_throat_mat
	throat_mi.position = Vector3(cx, flr_y + arch_h * 0.34, cz - 19.5)
	throat_mi.rotation.x = PI * 0.5
	throat_mi.scale = Vector3(0.88, 1.0, (arch_h / maxf(half_span, 1.0)) * 0.92)
	parent.add_child(throat_mi)


static func _build_subterranean_marble_hall(
	parent: Node3D,
	sampler: RefCounted,
	mats: Dictionary
) -> Dictionary:
	var base_y := float(sampler.call("terrain_h", -20.0, 10.0))

	# 1. Full Enclosed Subterranean Dark Banded-Marble & Epidote-Skarn Vault Dome + 5 Dissolution Cupolas (`0` sky leak!)
	var vault_st := SurfaceTool.new()
	vault_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_az := 56
	var n_el := 22
	var rx_v := 255.0
	var rz_v := 235.0
	var h_v := 62.0
	var cupolas := [
		Vector3(-48.0, 0.0, -18.0),
		Vector3(6.0, 0.0, 16.0),
		Vector3(52.0, 0.0, -10.0),
		Vector3(-12.0, 0.0, -44.0),
		Vector3(24.0, 0.0, 42.0),
	]
	var grid: Array = []
	for ie: int in range(n_el + 1):
		var v := float(ie) / float(n_el)
		var phi := v * PI * 0.5
		var cp := cos(phi)
		var sp := sin(phi)
		var row: Array = []
		for ia: int in range(n_az + 1):
			var u := float(ia % n_az) / float(n_az)
			var th := u * TAU
			var px := cp * cos(th) * rx_v
			var pz := cp * sin(th) * rz_v
			var py := base_y - 12.0 + sp * h_v
			# 5 hypogene upward dissolution cupolas carved into the upper marble vault ceiling + rough rock relief!
			var cup_lift := 0.0
			for cpos: Vector3 in cupolas:
				var d2 := Vector2(px - cpos.x, pz - cpos.z).length()
				if d2 < 28.0:
					cup_lift += 11.5 * pow(1.0 - d2 / 28.0, 1.6) * sp
			var crag := 2.4 * sin(th * 7.0 + phi * 5.0) * sp + 1.5 * cos(th * 11.0 - phi * 4.0) * sp
			var p := Vector3(px, py + cup_lift + crag, pz)
			var n_in := -Vector3(cp * cos(th) / rx_v, sp / h_v, cp * sin(th) / rz_v).normalized()
			var c_band := Color.WHITE.lerp(OrganicLoft.srgb(0.56, 0.64, 0.50), 0.5 + 0.5 * sin((py + crag) * 0.35))
			row.append([p, n_in, Vector2(u * 14.0, v * 8.0), c_band])
		grid.append(row)

	for ie2: int in range(n_el):
		for ia2: int in range(n_az):
			OrganicLoft._tri(vault_st, grid[ie2][ia2], grid[ie2][ia2 + 1], grid[ie2 + 1][ia2])
			OrganicLoft._tri(vault_st, grid[ie2][ia2 + 1], grid[ie2 + 1][ia2 + 1], grid[ie2 + 1][ia2])
	vault_st.generate_tangents()
	var vault_mi := MeshInstance3D.new()
	vault_mi.name = "MarbleHallSubterraneanVaultDome"
	vault_mi.mesh = vault_st.commit()
	vault_mi.material_override = mats["cave_marble_vault"] as Material
	parent.add_child(vault_mi)

	# 2. Giant Flattened-Hexagonal Chisel-Tip Replacement Gypsum/Selenite Crystal Beams (`2.5-11.5 m`),
	#    Shark-Tooth Floor/Wall Druses & Ceiling Hypogene Chandeliers!
	var beam_mesh := _build_selenite_crystal_prism_mesh(1.0, mats["selenite_crystal"] as Material)
	var druse_mesh := _build_selenite_druse_cluster_mesh(mats["selenite_crystal"] as Material)
	var rng := KRand.Stream.new(0x4E454356)
	var beam_xforms: Array[Transform3D] = []
	var druse_xforms: Array[Transform3D] = []

	# Hero crisscrossing Naica/Epidote-Cave replacement selenite megabeams around the Marble Hall & feeder well rim
	for bi: int in range(44):
		var ang := float(bi) * 2.39996
		var rad := 16.0 + 78.0 * sqrt(float(bi + 1) / 45.0)
		var bx := cos(ang) * rad * 1.12
		var bz := sin(ang) * rad * 0.78
		# Keep walking sightline lane `(-68, 26) -> (16, -8)` and feeder-well bore `(44, -8)` clear!
		if Vector2(bx - 44.0, bz + 8.0).length() < 16.5:
			continue
		if absf((bz - 26.0) * 84.0 - (bx + 68.0) * (-34.0)) / 90.6 < 7.5 and bx > -72.0 and bx < 20.0:
			continue
		var by := float(sampler.call("terrain_h", bx, bz))
		var len_c := 3.2 + 8.2 * pow(rng.next(), 1.3)
		var rad_c := 0.24 + 0.065 * len_c
		var tilt := 0.32 + 0.78 * rng.next()
		var yaw := rng.next() * TAU
		var bas := Basis.IDENTITY.rotated(Vector3.RIGHT, tilt).rotated(Vector3.UP, yaw)
		bas = Basis(bas.x * rad_c, bas.y * len_c, bas.z * (rad_c * 0.62))
		beam_xforms.append(Transform3D(bas, Vector3(bx, by - 0.55, bz)))

	# Floor shark-tooth crystal druses + 18 overhead hypogene gypsum chandeliers hanging from the 5 dissolution cupolas!
	for di: int in range(96):
		var dx := (rng.next() * 2.0 - 1.0) * 104.0
		var dz := (rng.next() * 2.0 - 1.0) * 68.0
		if Vector2(dx - 44.0, dz + 8.0).length() < 18.0:
			continue
		var dy := float(sampler.call("terrain_h", dx, dz))
		var sc_d := 0.65 + 1.15 * rng.next()
		druse_xforms.append(_grounded_xform(dx, dy - 0.08, dz, Vector3.UP, rng.next() * TAU, sc_d, 0.0))

	for ci: int in range(cupolas.size()):
		var cp_p: Vector3 = cupolas[ci]
		for chi: int in range(3):
			var ca := float(chi) * TAU / 3.0 + float(ci)
			var chx := cp_p.x + cos(ca) * 7.5
			var chz := cp_p.z + sin(ca) * 7.5
			var r_norm := hypot_2d(chx / rx_v, chz / rz_v)
			var ceil_y := base_y - 12.0 + sqrt(maxf(0.05, 1.0 - r_norm * r_norm)) * h_v + 6.5
			var bas_ch := Basis.IDENTITY.rotated(Vector3.RIGHT, PI).rotated(Vector3.UP, ca) * 1.45
			druse_xforms.append(Transform3D(bas_ch, Vector3(chx, ceil_y, chz)))

	_spawn_mm(parent, "MarbleHallSeleniteMegabeams", beam_mesh, beam_xforms)
	_spawn_mm(parent, "MarbleHallGypsumDrusesAndChandeliers", druse_mesh, druse_xforms)

	# 3. Steaming -79 m Hypogene H2S/CO2 Fault-Feeder Well Plume at `(44, -8)`
	_add_shaded_steam_emitter(parent, Vector3(44.0, base_y - 6.0, -8.0), 6.5, mats["steam_puff"] as Material)

	# 4. Warm Coyote Pilgrim Brazier/Lantern Posts & Localized Soft `OmniLight3D`s (ZERO biological emission!)
	var lights: Array[OmniLight3D] = []
	var brazier_pts := [
		Vector3(-56.0, 0.0, 22.0),
		Vector3(-34.0, 0.0, 12.0),
		Vector3(-10.0, 0.0, 4.0),
		Vector3(16.0, 0.0, 8.0),
		Vector3(26.0, 0.0, -14.0),
		Vector3(-24.0, 0.0, -24.0),
		Vector3(6.0, 0.0, 32.0),
	]
	for bi2: int in range(brazier_pts.size()):
		var bp: Vector3 = brazier_pts[bi2]
		var py_b := float(sampler.call("terrain_h", bp.x, bp.z))
		var post := MeshInstance3D.new()
		post.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.55, 1.45, 0.55), 0.10, mats["basalt_dike"] as Material, 811 + bi2)
		post.position = Vector3(bp.x, py_b - 0.15, bp.z)
		parent.add_child(post)

		var lt := OmniLight3D.new()
		lt.name = "MarbleHallPilgrimLantern_%d" % bi2
		lt.position = Vector3(bp.x, py_b + 2.4, bp.z)
		lt.light_color = Color(1.0, 0.78, 0.48)
		lt.light_energy = 2.65
		lt.omni_range = 48.0
		lt.omni_attenuation = 1.15
		lt.shadow_enabled = false
		parent.add_child(lt)
		lights.append(lt)

	# High fill lantern bounce inside main cupola so crystal facets catch crisp specular highlights without sky leak
	var vault_fill := OmniLight3D.new()
	vault_fill.name = "MarbleHallPilgrimTorchBounce"
	vault_fill.position = Vector3(-8.0, base_y + 24.0, 2.0)
	vault_fill.light_color = Color(0.96, 0.84, 0.66)
	vault_fill.light_energy = 1.85
	vault_fill.omni_range = 135.0
	vault_fill.omni_attenuation = 0.95
	vault_fill.shadow_enabled = false
	parent.add_child(vault_fill)
	lights.append(vault_fill)

	return {
		"crystals": beam_xforms.size() + druse_xforms.size(),
		"cupolas": cupolas.size(),
		"lights": lights,
	}


static func hypot_2d(a: float, b: float) -> float:
	return sqrt(a * a + b * b)


static func _build_selenite_crystal_prism_mesh(unit_h: float, mat: Material) -> ArrayMesh:
	## Flattened monoclinic hexagonal selenite crystal prism with asymmetric chisel-tip termination (`y in [0..1]`).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_sides := 6
	var h_body := unit_h * 0.84
	var apex := Vector3(0.12, unit_h, 0.04)
	var cw := Color.WHITE
	var base_pts: Array[Vector3] = []
	var sh_pts: Array[Vector3] = []
	for i: int in range(n_sides):
		var a := float(i) / float(n_sides) * TAU + 0.26
		base_pts.append(Vector3(cos(a), 0.0, sin(a)))
		sh_pts.append(Vector3(cos(a) * 0.92, h_body, sin(a) * 0.92))
	for i2: int in range(n_sides):
		var j := (i2 + 1) % n_sides
		var b0 := base_pts[i2]
		var b1 := base_pts[j]
		var s0 := sh_pts[i2]
		var s1 := sh_pts[j]
		var fn := (s1 - b0).cross(s0 - b0).normalized()
		if fn.dot(b0 + b1) < 0.0:
			fn = -fn
		OrganicLoft._tri(st, [b0, fn, Vector2(0, 0), cw], [b1, fn, Vector2(1, 0), cw], [s0, fn, Vector2(0, 0.84), cw])
		OrganicLoft._tri(st, [b1, fn, Vector2(1, 0), cw], [s1, fn, Vector2(1, 0.84), cw], [s0, fn, Vector2(0, 0.84), cw])
		var tn := (s1 - s0).cross(apex - s0).normalized()
		if tn.y < 0.0:
			tn = -tn
		OrganicLoft._tri(st, [s0, tn, Vector2(0, 0.84), cw], [s1, tn, Vector2(1, 0.84), cw], [apex, tn, Vector2(0.5, 1.0), cw])
	st.generate_tangents()
	var m := st.commit()
	m.surface_set_material(0, mat)
	return m


static func _build_selenite_druse_cluster_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cw := Color.WHITE
	for ci: int in range(9):
		var a := float(ci) * 2.39996
		var tilt := 0.18 if ci == 0 else (0.38 + 0.18 * float(ci % 3))
		var h := 1.45 if ci == 0 else (0.75 + 0.25 * float(ci % 4))
		var r := 0.18 if ci == 0 else 0.12
		var bas := Basis.IDENTITY.rotated(Vector3.RIGHT, tilt).rotated(Vector3.UP, a)
		var off := Vector3(cos(a), 0.0, sin(a)) * (0.0 if ci == 0 else 0.22)
		var pts_b: Array[Vector3] = []
		var pts_s: Array[Vector3] = []
		var apex := off + bas * Vector3(0.0, h, 0.0)
		for si: int in range(6):
			var sa := float(si) / 6.0 * TAU
			pts_b.append(off + bas * Vector3(cos(sa) * r, -0.1, sin(sa) * r * 0.68))
			pts_s.append(off + bas * Vector3(cos(sa) * r * 0.88, h * 0.80, sin(sa) * r * 0.60))
		for si2: int in range(6):
			var sj := (si2 + 1) % 6
			var fn := (pts_b[sj] - pts_b[si2]).cross(pts_s[si2] - pts_b[si2]).normalized()
			if fn.dot(pts_s[si2] - off) < 0.0:
				fn = -fn
			OrganicLoft._tri(st, [pts_b[si2], fn, Vector2(0, 0), cw], [pts_b[sj], fn, Vector2(1, 0), cw], [pts_s[si2], fn, Vector2(0, 0.8), cw])
			OrganicLoft._tri(st, [pts_b[sj], fn, Vector2(1, 0), cw], [pts_s[sj], fn, Vector2(1, 0.8), cw], [pts_s[si2], fn, Vector2(0, 0.8), cw])
			var tn := (pts_s[sj] - pts_s[si2]).cross(apex - pts_s[si2]).normalized()
			if tn.dot(apex - off) < 0.0:
				tn = -tn
			OrganicLoft._tri(st, [pts_s[si2], tn, Vector2(0, 0.8), cw], [pts_s[sj], tn, Vector2(1, 0.8), cw], [apex, tn, Vector2(0.5, 1.0), cw])
	st.generate_tangents()
	var m := st.commit()
	m.surface_set_material(0, mat)
	return m


static func _spawn_mm(parent: Node3D, node_name: String, mesh: Mesh, xforms: Array[Transform3D]) -> void:
	if xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	parent.add_child(mmi)


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	## 5 Canonical NE Outer Wall Trade Goods:
	##   1. `magnetite_iron_ore`          2. `skarn_copper_ingots`
	##   3. `grossular_garnet_casks`      4. `dressed_epidote_marble_blocks`
	##   5. `medicinal_sulfur_lung_salts`
	var trade_specs := [
		["magnetite_iron_ore", Vector3(1.15, 0.68, 0.95), "magnetite_ore"],
		["skarn_copper_ingots", Vector3(0.95, 0.46, 0.66), "copper_ingot"],
		["grossular_garnet_casks", Vector3(0.76, 0.88, 0.76), "garnet_cask"],
		["dressed_epidote_marble_blocks", Vector3(1.25, 0.72, 0.78), "marble_skarn"],
		["medicinal_sulfur_lung_salts", Vector3(0.84, 0.64, 0.84), "sulfur_sack"],
	]
	var placed := 0
	var cx := anchor.x + 7.5
	var cz := anchor.y - 5.5
	for ti: int in range(trade_specs.size()):
		var ts: Array = trade_specs[ti]
		var px := cx + float(ti % 3) * 1.85
		var pz := cz + float(ti / 3) * 1.75
		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py - 0.15:
			px += 8.0
			py = float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "NwTradeGood_" + str(ts[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(ts[1] as Vector3, 0.06, mats[str(ts[2])] as Material, 901 + ti)
		mi.position = Vector3(px, py - 0.06, pz)
		mi.rotation.y = float(ti) * 0.48
		parent.add_child(mi)
		placed += 1

	# Canonical non-ASCII `KScript` Coyote/Outland carved stone way-marker (`0` English Label3Ds!)
	var sx := cx - 2.2
	var sz := cz - 1.4
	var sy := float(sampler.call("terrain_h", sx, sz))
	var stele := MeshInstance3D.new()
	stele.name = "NwCoyoteWayStele_" + station_id
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 1.65, 0.34), 0.05, mats["marble_skarn"] as Material, 955)
	stele.position = Vector3(sx, sy - 0.12, sz)
	parent.add_child(stele)
	if KScript != null:
		var qm_p := QuadMesh.new()
		qm_p.size = Vector2(0.52, 0.30)
		var pmi := MeshInstance3D.new()
		pmi.mesh = qm_p
		pmi.material_override = KScript.qori_plaque_mat("suku quri " + station_id)
		pmi.position = Vector3(sx, sy + 0.98, sz + 0.19)
		parent.add_child(pmi)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array,
	hot_vents_2d: Array
) -> Dictionary:
	# Strictly 0 surface vascular flora inside subterranean `cave` ("Marble Hall")!
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	if station_id == "cave":
		return {
			"total_flora": 0,
			"species_present": 0,
			"stage_totals": stage_totals,
			"scald_violations": 0,
		}

	var grp := Node3D.new()
	grp.name = "NeOuterWall5StageFlora"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x4E45464C + station_id.hash())
	var xforms_by_sp_stg: Dictionary = {}
	for sp: String in SPECIES_LIST:
		xforms_by_sp_stg[sp] = [[], [], [], [], []]

	var allowed: Array[String] = []
	var target_samples := 1650
	if station_id in ["vitreous", "garnet", "steam"]:
		allowed = [
			"treefern", "skarnpodo", "dikeplum", "stonepine", "skarnwillow",
			"pinemat", "reed", "sintersedge", "cottongrass", "wallfern",
			"steambracken", "steamclubmoss", "cauldronliverwort", "bladderpool",
			"epidotecushion", "garnetlichen", "cloudberry", "marblethyme",
		]
	elif station_id == "shoulder":
		allowed = [
			"furlarch", "stonepine", "dikeplum", "pinemat", "wallfern",
			"epidotecushion", "garnetlichen", "cloudberry", "marblethyme", "sintersedge",
		]
		target_samples = 1450
	elif station_id == "badlands":
		# Treeless +4,784 m ET pistachio epidote-skarn alpine bench (`0` tall trees!)
		allowed = [
			"epidotecushion", "frostcoral", "garnetlichen", "pinemat",
			"marblethyme", "cottongrass", "wallfern", "cauldronliverwort",
		]
		target_samples = 1150
	elif station_id == "portal":
		# Glaciated +5,900 m EF scarp & firn ridge (`0` trees, extremophile crusts & frost-corals on exposed rock margins!)
		allowed = ["frostcoral", "garnetlichen", "epidotecushion"]
		target_samples = 520

	var scald_violations := 0
	for _i: int in range(target_samples):
		var px := (rng.next() * 2.0 - 1.0) * 285.0
		var pz := (rng.next() * 2.0 - 1.0) * 285.0

		var skip := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				skip = true
				break
		if skip:
			continue

		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py + 0.25:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.6)
		if nrm.y < 0.46:
			continue

		# Compute local hydrothermal temperature from boiling vents (`> 60 C` strictly bare white sinter!)
		var local_temp := 9.0
		for hv: Vector3 in hot_vents_2d:
			var dv := Vector2(px - hv.x, pz - hv.y).length()
			local_temp = maxf(local_temp, 9.0 + (hv.z - 9.0) * exp(-dv / 26.0))
		if local_temp >= 60.0:
			continue

		if station_id == "portal" and pz > -48.0 and absf(px) > 42.0 and rng.next() < 0.72:
			continue  # Keep deep perennial snowfields mostly bare white firn

		var near_shore := (wy > py - 1.4)
		var warm_ring := (local_temp >= 14.5 and local_temp < 38.0)

		var sp_pick := ""
		if warm_ring and "treefern" in allowed and rng.next() < 0.42 and local_temp < 26.0:
			sp_pick = "treefern"
		elif warm_ring and rng.next() < 0.48:
			var w_pool := ["steambracken", "steamclubmoss", "sintersedge", "bladderpool", "cauldronliverwort"]
			sp_pick = str(w_pool[int(rng.next() * float(w_pool.size())) % w_pool.size()])
		elif near_shore and "reed" in allowed and rng.next() < 0.52:
			var s_pool := ["reed", "cottongrass", "skarnwillow", "sintersedge"]
			sp_pick = str(s_pool[int(rng.next() * float(s_pool.size())) % s_pool.size()])
		else:
			sp_pick = allowed[int(rng.next() * float(allowed.size())) % allowed.size()]
			if sp_pick in ["reed", "bladderpool"] and not near_shore and not warm_ring:
				sp_pick = allowed[0]

		# Ecological 5-stage (`0..4`) succession weights
		var r_st := rng.next()
		var stg := 0
		if r_st < 0.14:
			stg = 0
		elif r_st < 0.30:
			stg = 1
		elif r_st < 0.54:
			stg = 2
		elif r_st < 0.82:
			stg = 3
		else:
			stg = 4

		var sc_j := 0.86 + 0.30 * rng.next()
		var xf := _grounded_xform(px, py - 0.05, pz, nrm, rng.next() * TAU, sc_j, 0.22 if sp_pick in ["treefern", "skarnpodo", "furlarch", "stonepine"] else 0.55)
		(xforms_by_sp_stg[sp_pick][stg] as Array).append(xf)
		stage_totals[stg] += 1

	var total_flora := 0
	var sp_present := 0
	for sp2: String in SPECIES_LIST:
		var any_sp := false
		for stg2: int in range(5):
			var arr: Array = xforms_by_sp_stg[sp2][stg2]
			if arr.is_empty():
				continue
			any_sp = true
			total_flora += arr.size()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (protos[sp2] as Array)[stg2] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "NwFlora_%s_s%d" % [sp2, stg2]
			mmi.multimesh = mm
			grp.add_child(mmi)
		if any_sp:
			sp_present += 1

	return {
		"total_flora": total_flora,
		"species_present": sp_present,
		"stage_totals": stage_totals,
		"scald_violations": scald_violations,
	}
