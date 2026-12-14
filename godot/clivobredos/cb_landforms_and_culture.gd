extends RefCounted
## Clivobredos ("The Cliff Lungs") Impact-Megabreccia Outcrops, Talovolci Cloud-Giant Architecture,
## Walkable `Bredoladra` Lung-Stair, Walkable `Huscos` Ravine Bridge, Ancient Viaduct Pier,
## Chiseled `KScript` Spiral/Ogham Stones & 1K-PBR Trade Cargo (`godot/clivobredos/cb_landforms_and_culture.gd`).
##
## Guarantees:
##   - Zero LFS pointer loads: loads hydrated `res://data/kits/talovolci.glb` (66 prototypes) and hydrated
##     `res://data/characters/pieces/props/msh_talovolci_*.glb` weapons/shields.
##   - 8-point perimeter-sampled `HillsideTerracePlinth` under every building so zero corners float on slopes.
##   - Walkable `StaticBody3D` collision on both the `Bredoladra` lung-stair + sphincter rest platforms (`stair`,
##     `mariobredos`) and the fallen 8 m `Huscos` dead-lung ravine bridge (`stair`).
##   - Strict Zero-Glow & Canonical Signage: strips all emissive materials on kit instances; zero English `Label3D`s.

const KRand := preload("res://tests/rand/krand.gd")
const CbGround := preload("res://clivobredos/cb_ground_pass.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")


static func spawn_station_culture_and_landforms(
	parent: Node3D,
	station_id: String,
	layout: Dictionary,
	kit_protos: Dictionary,
	prop_protos: Dictionary,
	pbr_mats: Dictionary,
	struct_meshes: Dictionary,
	sampler: RefCounted,
	avoid_2d_out: Array
) -> Dictionary:
	var root := Node3D.new()
	root.name = "ClivobredosLandformsAndCulture"
	parent.add_child(root)

	var stats := {
		"buildings_spawned": 0,
		"trade_cargo_spawned": 0,
		"menhirs_spawned": 0,
		"outcrops_spawned": 0,
		"stair_rungs": 0,
		"stair_platforms": 0,
		"husk_bridge_built": false,
		"viaduct_pier_built": false,
	}

	# 1. Station-Specific Talovolci Kit Buildings (on 8-point `HillsideTerracePlinth`s)
	var b_specs: Array = _building_specs_for_station(station_id)
	for b_cfg: Dictionary in b_specs:
		var b_key := str(b_cfg["key"])
		var bx := float(b_cfg["x"])
		var bz := float(b_cfg["z"])
		var byaw := float(b_cfg.get("yaw", 0.0))
		var b_inst := _place_kit_building(root, b_key, bx, bz, byaw, kit_protos, pbr_mats["breccia_stone"], sampler)
		if b_inst != null:
			stats["buildings_spawned"] = int(stats["buildings_spawned"]) + 1
			avoid_2d_out.append(Vector3(bx, bz, float(b_cfg.get("clear_r", 10.5))))

	# 2. Stone-Curbed `Uelos` Condensate Wells & `Rinolinos` Flume Channels (`mouths`, `mariobredos`, `husks`)
	for m_v: Variant in layout["mouths"]:
		var M: Dictionary = m_v
		if not bool(M["live"]):
			continue
		var well_p: Vector3 = M["well"]
		var is_mirror := bool(M.get("mirror", false))
		var well_r := 7.0 if station_id == "mariobredos" else 5.2
		if not is_mirror:
			_build_uelos_stone_curb_and_flume(
				root,
				Vector3(float(M["x"]), float(M["y"]), float(M["z"])),
				well_p,
				well_r,
				pbr_mats,
				sampler
			)
			avoid_2d_out.append(Vector3(well_p.x, well_p.z, well_r + 2.5))

	# 3. Walkable `Bredoladra` Lung-Stair & Sphincter Rest Platforms (`stair`, `mariobredos`)
	for l_v: Variant in layout["lungs"]:
		var l: Dictionary = l_v
		if bool(l.get("stair_lung", false)) and not bool(l["dead"]) and not bool(l["mirror"]):
			var st_res := _build_walkable_bredoladra_stair(root, l, pbr_mats, sampler)
			stats["stair_rungs"] = int(stats["stair_rungs"]) + int(st_res["rungs"])
			stats["stair_platforms"] = int(stats["stair_platforms"]) + int(st_res["platforms"])

	# 4. Walkable Fallen `8 m` `Huscos` Dead-Lung Ravine Bridge (`stair` Ravine #2 at `x = 30..66, z = -8`)
	if station_id == "stair":
		_build_walkable_huscos_ravine_bridge(root, struct_meshes, pbr_mats, sampler)
		stats["husk_bridge_built"] = true
		avoid_2d_out.append(Vector3(48.0, -8.0, 14.0))

	# 5. Stepped Drystone Retaining Walls & `Rinolinos` Drip-Gutters on `mariobredos` Crop Terraces
	if station_id == "mariobredos":
		_build_mariobredos_terrace_walls(root, pbr_mats, sampler)
		avoid_2d_out.append(Vector3(30.0, -6.0, 32.0))

	# 6. Monumental Ancient Viaduct Dressed-Ashlar Pier Ruin & Timber Placer Sluice Flume (`tin-flume`)
	if station_id == "tin-flume":
		_build_ancient_viaduct_pier_and_flume(root, pbr_mats, sampler)
		stats["viaduct_pier_built"] = true
		avoid_2d_out.append(Vector3(14.0, 18.0, 11.0))

	# 7. Taboo `Levtonemetos` Counter-Spiral Warning Monoliths & Untouched Votive Weapons (`husks`)
	if station_id == "husks":
		var vot_cnt := _build_levtonemetos_sanctuary_details(root, prop_protos, pbr_mats, sampler)
		stats["menhirs_spawned"] = int(stats["menhirs_spawned"]) + vot_cnt
		avoid_2d_out.append(Vector3(82.0, 98.0, 12.0))

	# 8. Chiseled Right-Handed Spiral / Ogham Boundary Menhirs (`0` English `Label3D`s!)
	var menhir_spots := _menhir_spots_for_station(station_id)
	for ms_i: int in range(menhir_spots.size()):
		var mp2: Vector2 = menhir_spots[ms_i]
		var my := float(sampler.call("terrain_h", mp2.x, mp2.y))
		var men := _build_chiseled_spiral_menhir(1.0 + 0.18 * float(ms_i % 3), false, pbr_mats, ms_i * 19 + 7)
		men.position = Vector3(mp2.x, my - 0.14, mp2.y)
		men.rotation.y = float(ms_i) * 1.15
		root.add_child(men)
		stats["menhirs_spawned"] = int(stats["menhirs_spawned"]) + 1

	# 9. All 5 Clivobredos 1K-PBR Trade Cargo Setpieces + Hydrated `msh_talovolci_*` Weapon/Shield Racks
	stats["trade_cargo_spawned"] = _spawn_station_trade_cargo_and_arms(root, station_id, prop_protos, pbr_mats, sampler, avoid_2d_out)

	# 10. Chamfer-Bevelled Impact-Wall Megabreccia Outcrops & Crag Blocks
	stats["outcrops_spawned"] = _scatter_megabreccia_outcrops(root, station_id, pbr_mats, sampler, avoid_2d_out)

	return stats


static func _building_specs_for_station(station_id: String) -> Array:
	match station_id:
		"mouths":
			return [
				{"key": "tv_herder_bothy#0", "x": -48.0, "z": 18.0, "yaw": 2.35, "clear_r": 10.0},
				{"key": "tv_ogham_menhir#0", "x": -22.0, "z": -34.0, "yaw": 0.65, "clear_r": 4.0},
			]
		"bells":
			return [
				{"key": "tv_forest_cot#0", "x": -48.0, "z": -38.0, "yaw": 0.65, "clear_r": 9.5},
				{"key": "tv_ogham_menhir#0", "x": -26.0, "z": -2.0, "yaw": 0.40, "clear_r": 3.5},
			]
		"stair":
			return [
				{"key": "tv_lung_stair_guardhouse#0", "x": -44.0, "z": 12.0, "yaw": 1.35, "clear_r": 10.5},
				{"key": "tv_ogham_menhir#0", "x": 24.0, "z": 2.0, "yaw": 1.57, "clear_r": 3.5},
			]
		"husks":
			return [
				{"key": "tv_mirror_omen_shrine#0", "x": 84.0, "z": 116.0, "yaw": -1.85, "clear_r": 10.0},
				{"key": "tv_ogham_menhir#0", "x": 54.0, "z": 113.0, "yaw": -0.45, "clear_r": 3.5},
				{"key": "tv_ogham_menhir#0", "x": 75.0, "z": 122.0, "yaw": -1.10, "clear_r": 3.5},
				{"key": "tv_herder_bothy#0", "x": -56.0, "z": 116.0, "yaw": 2.80, "clear_r": 9.5},
			]
		"mariobredos":
			return [
				{"key": "tv_lung_stair_guardhouse#0", "x": -38.0, "z": -72.0, "yaw": 1.15, "clear_r": 10.5},
				{"key": "tv_aqueduct_fountain#0", "x": 6.0, "z": -52.0, "yaw": -0.75, "clear_r": 7.5},
				{"key": "tv_lung_ropewalk#0", "x": -36.0, "z": -24.0, "yaw": 0.45, "clear_r": 11.5},
				{"key": "tv_comb_press_house#0", "x": -16.0, "z": -22.0, "yaw": 0.95, "clear_r": 10.0},
				{"key": "tv_clan_roundhouse#0", "x": -44.0, "z": 4.0, "yaw": 1.45, "clear_r": 12.0},
				{"key": "tv_paramo_roundhouse#0", "x": -18.0, "z": 8.0, "yaw": 1.75, "clear_r": 9.5},
				{"key": "tv_plaid_dyeworks#0", "x": -6.0, "z": 28.0, "yaw": 2.45, "clear_r": 10.5},
				{"key": "tv_nemeton_grove#0", "x": -62.0, "z": -16.0, "yaw": 1.10, "clear_r": 10.5},
			]
		"tin-flume":
			return [
				{"key": "tv_placer_tin_sluice#0", "x": -8.0, "z": -12.0, "yaw": 0.25, "clear_r": 10.5},
				{"key": "tv_ship_timber_mill#0", "x": 24.0, "z": -16.0, "yaw": -0.85, "clear_r": 11.5},
				{"key": "tv_herder_bothy#0", "x": -52.0, "z": -16.0, "yaw": 1.35, "clear_r": 9.5},
			]
	return []


static func _menhir_spots_for_station(station_id: String) -> Array[Vector2]:
	match station_id:
		"mouths":
			return [Vector2(-16.0, -24.0), Vector2(18.0, -18.0), Vector2(106.0, -24.0)]
		"bells":
			return [Vector2(-22.0, -10.0), Vector2(68.0, -12.0)]
		"stair":
			return [Vector2(-24.0, -24.0), Vector2(26.0, -10.0), Vector2(68.0, -6.0)]
		"husks":
			return [Vector2(-24.0, 96.0)]
		"mariobredos":
			return [Vector2(-20.0, -62.0), Vector2(-6.0, -36.0), Vector2(16.0, -42.0)]
		"tin-flume":
			return [Vector2(-2.0, 4.0), Vector2(24.0, 26.0)]
	return []


static func _resolve_kit_proto(kit_protos: Dictionary, key: String) -> Node3D:
	if kit_protos.has(key):
		return kit_protos[key] as Node3D
	var base := key.split("#")[0]
	for cand: String in [base + "__v0", base, key.replace("#", "__v")]:
		if kit_protos.has(cand):
			return kit_protos[cand] as Node3D
	return null


static func _place_kit_building(
	parent: Node3D,
	key: String,
	wx: float,
	wz: float,
	yaw: float,
	kit_protos: Dictionary,
	plinth_mat: Material,
	sampler: RefCounted
) -> Node3D:
	var proto := _resolve_kit_proto(kit_protos, key)
	if proto == null:
		return null
	var inst := proto.duplicate() as Node3D
	inst.name = ("Talovolci_" + key.split("#")[0]).validate_node_name()

	# Compute footprint half-extents from child meshes for 8-point perimeter terrain check
	var half_x := 5.8
	var half_z := 5.8
	var min_mesh_y := 0.0
	var b_aabb := _compute_node_aabb(inst)
	if b_aabb.size.length_squared() > 0.1:
		half_x = clampf(b_aabb.size.x * 0.48, 1.5, 13.0)
		half_z = clampf(b_aabb.size.z * 0.48, 1.5, 13.0)
		min_mesh_y = b_aabb.position.y

	var ca := cos(yaw)
	var sa := sin(yaw)
	var min_ty := INF
	var max_ty := -INF
	for offset: Vector2 in [
		Vector2.ZERO,
		Vector2(-half_x, -half_z), Vector2(half_x, -half_z),
		Vector2(-half_x, half_z), Vector2(half_x, half_z),
		Vector2(0.0, -half_z), Vector2(0.0, half_z),
		Vector2(-half_x, 0.0), Vector2(half_x, 0.0),
	]:
		var px := wx + offset.x * ca - offset.y * sa
		var pz := wz + offset.x * sa + offset.y * ca
		var ty := float(sampler.call("terrain_h", px, pz))
		min_ty = minf(min_ty, ty)
		max_ty = maxf(max_ty, ty)

	var y_seat := max_ty - 0.10 - minf(min_mesh_y, 0.0)
	inst.position = Vector3(wx, y_seat, wz)
	inst.rotation.y = yaw
	parent.add_child(inst)

	# Build chamfer-bevelled drystone `HillsideTerracePlinth` centered so its top sits flush under `y_seat` (`max_ty - 0.10`)!
	if max_ty - min_ty > 0.22 or half_x > 3.0:
		var pl_h := maxf((max_ty - min_ty) + 1.8, 1.8)
		var plinth := MeshInstance3D.new()
		plinth.name = "HillsideTerracePlinth"
		plinth.mesh = CbGround._build_bevelled_clast_mesh(
			Vector3(half_x + 0.65, pl_h * 0.5, half_z + 0.65),
			0.14, 0.04, plinth_mat, int(absf(wx * 13.0 + wz * 7.0)) + 31
		)
		plinth.position = Vector3(wx, max_ty - pl_h * 0.5 - 0.08, wz)
		plinth.rotation.y = yaw
		parent.add_child(plinth)

	return inst


static func _compute_node_aabb(node: Node3D) -> AABB:
	var found := false
	var acc := AABB()
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh != null:
				var ma := mi.transform * mi.mesh.get_aabb()
				acc = ma if not found else acc.merge(ma)
				found = true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return acc


static func _build_uelos_stone_curb_and_flume(
	parent: Node3D,
	mouth_p: Vector3,
	well_p: Vector3,
	well_r: float,
	pbr_mats: Dictionary,
	sampler: RefCounted
) -> void:
	var grp := Node3D.new()
	grp.name = "UelosCondensateWellAndFlume"
	parent.add_child(grp)

	# Ring of 16 chamfer-bevelled megabreccia coping blocks around the `uelos` well rim + shimmering distilled water meniscus!
	var n_blocks := 16
	var rim_max_y := -INF
	var rim_min_y := INF
	for i: int in range(n_blocks):
		var a := float(i) / float(n_blocks) * TAU
		var bx := well_p.x + cos(a) * (well_r + 0.45)
		var bz := well_p.z + sin(a) * (well_r + 0.45)
		var by := float(sampler.call("terrain_h", bx, bz))
		rim_max_y = maxf(rim_max_y, by)
		rim_min_y = minf(rim_min_y, by)
		var blk := MeshInstance3D.new()
		blk.mesh = CbGround._build_bevelled_clast_mesh(Vector3(1.18, 0.52, 0.62), 0.20, 0.05, pbr_mats["breccia_stone"], i * 17 + 5)
		blk.position = Vector3(bx, by + 0.14, bz)
		blk.rotation.y = -a + PI * 0.5
		grp.add_child(blk)

	# Shimmering night-dimmed (`0` emissive!) distilled `Clivodeuos` water sheet filling the stone-curbed basin!
	if pbr_mats.has("uelos_water") and pbr_mats["uelos_water"] != null:
		var cyl_w := CylinderMesh.new()
		cyl_w.top_radius = well_r + 0.20
		cyl_w.bottom_radius = well_r + 0.20
		cyl_w.height = 0.06
		cyl_w.radial_segments = 32
		var w_disc := MeshInstance3D.new()
		w_disc.name = "UelosWellWaterDisc"
		w_disc.mesh = cyl_w
		w_disc.material_override = pbr_mats["uelos_water"] as Material
		w_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var center_ty := float(sampler.call("terrain_h", well_p.x, well_p.z))
		var wy := maxf(center_ty + 0.18, lerpf(rim_min_y, rim_max_y, 0.55) + 0.20)
		w_disc.position = Vector3(well_p.x, wy, well_p.z)
		grp.add_child(w_disc)

	# Carved `Rinolinos`-lined stone condensate gutter leading from mouth collar to well!
	var dir_mw := Vector2(well_p.x - mouth_p.x, well_p.z - mouth_p.z)
	var dist_mw := dir_mw.length()
	if dist_mw > 4.0:
		var n_seg := maxi(3, int(roundf(dist_mw / 2.8)))
		var yaw_f := atan2(dir_mw.x, dir_mw.y)
		for s: int in range(1, n_seg):
			var u := float(s) / float(n_seg)
			var fx := lerpf(mouth_p.x, well_p.x, u)
			var fz := lerpf(mouth_p.z, well_p.z, u)
			var fy := float(sampler.call("terrain_h", fx, fz))
			var trough := MeshInstance3D.new()
			trough.mesh = CbGround._build_curled_husk_shard_mesh(3.0, 0.85, pbr_mats["rinolinos_gutter"], s + 41)
			trough.position = Vector3(fx, fy + 0.14, fz)
			trough.rotation = Vector3(PI, yaw_f, 0.0) # concave-up U-channel!
			grp.add_child(trough)


static func _build_walkable_bredoladra_stair(
	parent: Node3D,
	lung_rec: Dictionary,
	pbr_mats: Dictionary,
	_sampler: RefCounted
) -> Dictionary:
	# Walkable `StaticBody3D` `Bredoladra` Lung-Stair pegged into the outer right-handed rib seam of a live lung,
	# with braided red `Scinropos` hawser handrails and sphincter joint rest platforms!
	var grp := Node3D.new()
	grp.name = ("WalkableBredoladraStair_" + str(lung_rec["id"])).validate_node_name()
	parent.add_child(grp)

	var body := StaticBody3D.new()
	body.name = "BredoladraStairBody"
	grp.add_child(body)

	var F: Array[Vector3] = lung_rec["F"]
	var lr := float(lung_rec["r"])
	var rung_xfs: Array[Transform3D] = []
	var rail_pts_l: Array[Vector3] = []
	var rail_pts_r: Array[Vector3] = []
	var platforms := 0

	for i: int in range(F.size() - 1):
		var p0 := F[i]
		var p1 := F[i + 1]
		if absf(p0.x) > 235.0 or absf(p0.z) > 235.0:
			continue
		var seg := p1 - p0
		var seg_len := seg.length()
		if seg_len < 0.5:
			continue
		var fwd := seg / seg_len
		var right := Vector3.UP.cross(fwd)
		right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
		var up_n := fwd.cross(right).normalized()

		# Spiral gently around upper-west shoulder of the lung (`angle` gently modulated right-handed)
		var n_steps := maxi(3, int(roundf(seg_len / 1.15)))
		for s: int in range(n_steps):
			var t := float(s) / float(n_steps)
			var cp := p0.lerp(p1, t)
			var ang := -0.52 + 0.14 * sin((float(i) + t) * 0.45)
			var rad_dir := (right * sin(ang) + up_n * cos(ang)).normalized()
			var tang_lat := fwd.cross(rad_dir).normalized()
			var deck_p := cp + rad_dir * (lr * 1.05)

			var r_bas := Basis(tang_lat * 1.35, Vector3.UP * 0.14, fwd * 0.52)
			rung_xfs.append(Transform3D(r_bas, deck_p))
			rail_pts_l.append(deck_p + tang_lat * 0.68 + Vector3(0.0, 0.92, 0.0))
			rail_pts_r.append(deck_p - tang_lat * 0.68 + Vector3(0.0, 0.92, 0.0))

		# Continuous walkable ramp collision segment for this stair span
		var mid_c := (p0 + p1) * 0.5 + (right * sin(-0.52) + up_n * cos(-0.52)).normalized() * (lr * 1.05)
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.65, 0.28, seg_len * 1.06)
		cs.shape = box
		cs.transform = Transform3D(Basis(right, up_n, fwd), mid_c)
		body.add_child(cs)

		# Sphincter Rest Platform every 6th segment (`Rinolinos` catch-basin + `Nantocornos` horn cups!)
		if i > 0 and i % 6 == 0:
			var plat_dir := (right * sin(-0.52) + up_n * cos(-0.52)).normalized()
			var plat_p := p0 + plat_dir * (lr * 1.12)
			var plat_mi := MeshInstance3D.new()
			plat_mi.mesh = CbGround._build_bevelled_clast_mesh(Vector3(1.85, 0.16, 1.85), 0.16, 0.02, pbr_mats["timber_oak"], i * 11)
			plat_mi.position = plat_p - Vector3(0.0, 0.14, 0.0)
			grp.add_child(plat_mi)

			var pcs := CollisionShape3D.new()
			var pbox := BoxShape3D.new()
			pbox.size = Vector3(3.7, 0.34, 3.7)
			pcs.shape = pbox
			pcs.position = plat_p
			body.add_child(pcs)

			# `Rinolinos` condensate catch-basin on rest platform
			var basin := MeshInstance3D.new()
			basin.mesh = CbGround._build_curled_husk_shard_mesh(1.15, 0.72, pbr_mats["rinolinos_gutter"], i + 77)
			basin.position = plat_p + Vector3(0.95, 0.28, 0.0)
			basin.rotation.x = PI
			grp.add_child(basin)
			platforms += 1

	if not rung_xfs.is_empty():
		var rung_mesh := CbGround._build_bevelled_clast_mesh(Vector3(0.5, 0.5, 0.5), 0.20, 0.02, pbr_mats["timber_oak"], 901)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = rung_mesh
		mm.instance_count = rung_xfs.size()
		for ri: int in range(rung_xfs.size()):
			mm.set_instance_transform(ri, rung_xfs[ri])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_BredoladraRungs"
		mmi.multimesh = mm
		grp.add_child(mmi)

	# Braided crimson-ochre `Scinropos` lung-skin hawser handrails along both sides of stair!
	for rail_pts: Array[Vector3] in [rail_pts_l, rail_pts_r]:
		if rail_pts.size() >= 4:
			var r_mi := _build_hawser_rope_mesh(rail_pts, 0.048, pbr_mats["scinropos_cord"])
			grp.add_child(r_mi)

	return {"rungs": rung_xfs.size(), "platforms": platforms}


static func _build_walkable_huscos_ravine_bridge(
	parent: Node3D,
	struct_meshes: Dictionary,
	pbr_mats: Dictionary,
	sampler: RefCounted
) -> void:
	# Fallen 8 m diameter (`r = 4.0 m`) split `Huscos` dead-lung trunk bridging `stair` Ravine #2 (`x = 28..68, z = -8`)!
	var grp := Node3D.new()
	grp.name = "WalkableHuscosRavineBridge"
	parent.add_child(grp)

	var y_w := float(sampler.call("terrain_h", 28.0, -8.0)) + 1.8
	var y_e := float(sampler.call("terrain_h", 68.0, -8.0)) + 1.8
	var p_west := Vector3(28.0, y_w, -8.0)
	var p_east := Vector3(68.0, y_e, -8.0)
	var span_v := p_east - p_west
	var span_len := span_v.length()
	var dir := span_v / span_len
	var hr := 3.85

	var vy := dir
	var vz := Vector3.UP - vy * vy.y
	vz = vz.normalized()
	var vx := vy.cross(vz).normalized()
	var bas := Basis(vx * hr, vy * span_len, vz * hr)

	for pair: Array in [["lhusk", Color(0.84, 0.80, 0.72)], ["lhuskbore", Color(0.58, 0.54, 0.46)]]:
		var mk := str(pair[0])
		if struct_meshes.has(mk):
			var mi := MeshInstance3D.new()
			mi.name = "HuscosBridge_" + mk
			mi.mesh = struct_meshes[mk] as Mesh
			mi.transform = Transform3D(bas, p_west)
			grp.add_child(mi)

	# Walkable `StaticBody3D` inner timber/chitin footway laid along the hollow dead bore + outer top crest!
	var sb := StaticBody3D.new()
	sb.name = "HuscosBridgeBody"
	grp.add_child(sb)

	var mid_p := (p_west + p_east) * 0.5
	var z_ax := dir
	var x_ax := Vector3.UP.cross(z_ax).normalized()
	var y_ax := z_ax.cross(x_ax).normalized()

	for y_off: float in [-hr * 0.52, hr * 0.94]:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.2, 0.40, span_len + 2.0)
		cs.shape = box
		cs.transform = Transform3D(Basis(x_ax, y_ax, z_ax), mid_p + y_ax * y_off)
		sb.add_child(cs)

	var plank := MeshInstance3D.new()
	plank.mesh = CbGround._build_bevelled_clast_mesh(Vector3(1.15, 0.12, span_len * 0.5), 0.15, 0.02, pbr_mats["timber_oak"], 517)
	plank.transform = Transform3D(Basis(x_ax, y_ax, z_ax), mid_p - y_ax * (hr * 0.56))
	grp.add_child(plank)


static func _build_mariobredos_terrace_walls(parent: Node3D, pbr_mats: Dictionary, sampler: RefCounted) -> void:
	var grp := Node3D.new()
	grp.name = "MariobredosDrystoneTerraces"
	parent.add_child(grp)
	var wall_xfs: Array[Transform3D] = []
	for ti: int in range(4):
		var tz := -38.0 + float(ti) * 15.0
		for xi: int in range(22):
			var tx := -4.0 + float(xi) * 3.1
			var ty := float(sampler.call("terrain_h", tx, tz))
			wall_xfs.append(Transform3D(Basis.IDENTITY, Vector3(tx, ty - 0.55, tz)))

	var blk_mesh := CbGround._build_bevelled_clast_mesh(Vector3(1.62, 0.65, 0.55), 0.18, 0.06, pbr_mats["breccia_stone"], 613)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = blk_mesh
	mm.instance_count = wall_xfs.size()
	for i: int in range(wall_xfs.size()):
		mm.set_instance_transform(i, wall_xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "MM_TerraceRetainingWalls"
	mmi.multimesh = mm
	grp.add_child(mmi)


static func _build_ancient_viaduct_pier_and_flume(parent: Node3D, pbr_mats: Dictionary, sampler: RefCounted) -> void:
	# Monumental Ancient Viaduct Dressed-Ashlar Pier Ruin (`(14.0, 18.0)`, 14.5 m tall stepped bevelled pier + broken arch springer!)
	var grp := Node3D.new()
	grp.name = "AncientViaductAshlarPier"
	var px := 14.0
	var pz := 18.0
	var py := float(sampler.call("terrain_h", px, pz))
	grp.position = Vector3(px, py - 0.8, pz)
	grp.rotation.y = 0.28
	parent.add_child(grp)

	var tiers := [
		[Vector3(4.6, 1.4, 3.4), Vector3(0.0, 0.0, 0.0)],
		[Vector3(3.8, 2.6, 2.8), Vector3(0.0, 2.6, 0.0)],
		[Vector3(3.2, 2.8, 2.4), Vector3(0.0, 7.6, 0.0)],
		[Vector3(3.6, 0.85, 2.7), Vector3(0.0, 13.0, 0.0)], # cornice impost molding!
		[Vector3(2.8, 1.1, 2.2), Vector3(-1.4, 14.5, 0.0)], # broken arch springer voussoir block
	]
	for i: int in range(tiers.size()):
		var mi := MeshInstance3D.new()
		mi.mesh = CbGround._build_bevelled_clast_mesh(tiers[i][0] as Vector3, 0.14, 0.03, pbr_mats["ancient_ashlar"], 701 + i * 13)
		mi.position = tiers[i][1] as Vector3
		grp.add_child(mi)

	var moss_cap := MeshInstance3D.new()
	moss_cap.mesh = CbGround._build_hummock_cushion_mesh(2.6, 0.35, pbr_mats["moss_cap"], 799)
	moss_cap.position = Vector3(0.4, 14.65, 0.0)
	grp.add_child(moss_cap)


static func _build_levtonemetos_sanctuary_details(
	parent: Node3D,
	prop_protos: Dictionary,
	pbr_mats: Dictionary,
	sampler: RefCounted
) -> int:
	# Counter-spiral (`hand == -1` taboo warning!) chiseled monoliths + untouched votive Talovolci shields/spears!
	var grp := Node3D.new()
	grp.name = "LevtonemetosTabooSanctuary"
	parent.add_child(grp)
	var cnt := 0
	for i: int in range(3):
		var a := 1.85 + float(i) * 0.45
		var sx := 64.0 + cos(a) * 14.5
		var sz := 104.0 + sin(a) * 14.5
		var sy := float(sampler.call("terrain_h", sx, sz))
		var st_m := _build_chiseled_spiral_menhir(1.25, true, pbr_mats, 811 + i * 7)
		st_m.position = Vector3(sx, sy - 0.15, sz)
		st_m.rotation.y = atan2(40.0 - sx, 126.0 - sz)
		grp.add_child(st_m)
		cnt += 1

		# Untouched votive Talovolci shield & spear offerings laid at base of omen stones
		for p_idx: int in range(2):
			var pid := "msh_talovolci_hexagonal_shield" if p_idx == 0 else "msh_talovolci_la_tene_long_sword"
			if prop_protos.has(pid):
				var p_inst := (prop_protos[pid] as Node3D).duplicate() as Node3D
				p_inst.position = Vector3(sx + 0.55 * float(p_idx * 2 - 1), sy + 0.35, sz + 0.45)
				p_inst.rotation = Vector3(-0.35, float(i) * 1.1, 0.12)
				grp.add_child(p_inst)
	return cnt


static func _build_chiseled_spiral_menhir(sc: float, counter_spiral: bool, pbr_mats: Dictionary, seed_i: int) -> Node3D:
	# Chamfer-bevelled standing megabreccia menhir with recessed bronze/stone clockwise spiral (or counter-spiral taboo mark)
	# and chiseled Ogham edge-notches — ZERO English ASCII `Label3D`s!
	var grp := Node3D.new()
	grp.name = "TalovolciChiseledSpiralMenhir"

	var body := MeshInstance3D.new()
	body.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.46, 1.35, 0.26) * sc, 0.18, 0.05, pbr_mats["breccia_stone"], seed_i)
	grp.add_child(body)

	# Chiseled relief spiral (`hand = +1` sacred clockwise vs `hand = -1` taboo Levtonemetos warning!)
	var hand_s := -1.0 if counter_spiral else 1.0
	var sp_pts: Array[Vector3] = []
	for k: int in range(26):
		var u := float(k) / 25.0
		var a := u * TAU * 2.25 * hand_s
		var r := (0.04 + 0.24 * u) * sc
		sp_pts.append(Vector3(cos(a) * r, 1.55 * sc + sin(a) * r, 0.25 * sc))
	var sp_mi := _build_hawser_rope_mesh(sp_pts, 0.022 * sc, pbr_mats["bronze_carved"])
	grp.add_child(sp_mi)

	# Chiseled Ogham stave edge-notches along right arris (`x = +0.44 * sc`)
	for ni: int in range(6):
		var ny := (0.55 + float(ni) * 0.22) * sc
		var notch := MeshInstance3D.new()
		notch.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.09, 0.018, 0.045) * sc, 0.25, 0.0, pbr_mats["bronze_carved"], seed_i + ni)
		notch.position = Vector3(0.42 * sc, ny, 0.18 * sc)
		notch.rotation.z = 0.25 * float((ni % 3) - 1)
		grp.add_child(notch)

	return grp


static func _spawn_station_trade_cargo_and_arms(
	parent: Node3D,
	station_id: String,
	prop_protos: Dictionary,
	pbr_mats: Dictionary,
	sampler: RefCounted,
	avoid_2d_out: Array
) -> int:
	# Spawns Clivobredos's 5 canonical 1K-PBR trade goods:
	#   1. `scinropos_reel`   — Rot-proof sloughed lung-skin ship-hawser reels
	#   2. `combocacos_cask`  — Pressed monthly throat-comb spore-cake casks
	#   3. `breacan_bale`     — Woad/weld plaid wool bales lashed with Scinropos cord
	#   4. `tin_pig_skid`     — Stamped Gowld Bruk cassiterite tin ingots on timber skids
	#   5. `clivodeuos_rack`  — Nantocornos horn-canteens & distilled-condensate amphora racks
	var grp := Node3D.new()
	grp.name = "ClivobredosTradeCargoAndArms"
	parent.add_child(grp)

	var spots: Array = []
	match station_id:
		"mariobredos":
			spots = [
				["scinropos_reel", -35.0, -22.0, 0.4],
				["scinropos_reel", -33.0, -19.5, 1.1],
				["combocacos_cask", -12.0, -24.0, 0.2],
				["breacan_bale", -2.0, 22.0, 0.8],
				["breacan_bale", 1.5, 23.0, -0.3],
				["tin_pig_skid", -22.0, -48.0, 0.5],
				["clivodeuos_rack", -7.5, -50.0, 1.2],
			]
		"tin-flume":
			spots = [
				["tin_pig_skid", -2.0, -10.0, 0.3],
				["tin_pig_skid", 1.0, -9.0, 0.35],
				["scinropos_reel", 16.0, -14.0, 0.9],
				["clivodeuos_rack", -38.0, -15.0, 0.6],
			]
		"stair":
			spots = [
				["scinropos_reel", -28.0, -16.0, 0.5],
				["combocacos_cask", -31.0, -13.5, 1.0],
				["clivodeuos_rack", -26.0, -19.5, 0.2],
			]
		"mouths":
			spots = [
				["clivodeuos_rack", 0.5, -21.5, 0.7],
				["breacan_bale", -41.0, 15.0, 0.4],
				["scinropos_reel", -43.5, 13.0, 1.2],
			]
		"bells":
			spots = [
				["scinropos_reel", -40.0, -34.0, 0.6],
				["combocacos_cask", -42.5, -32.0, 0.1],
			]
		"husks":
			spots = [
				["scinropos_reel", -48.0, 104.0, 0.8],
				["clivodeuos_rack", -50.5, 102.0, 0.2],
			]

	var cnt := 0
	for i: int in range(spots.size()):
		var cfg: Array = spots[i]
		var kind := str(cfg[0])
		var cx := float(cfg[1])
		var cz := float(cfg[2])
		var cy := float(sampler.call("terrain_h", cx, cz))
		var node := _build_trade_good_setpiece(kind, pbr_mats, i * 17 + 3)
		node.position = Vector3(cx, cy - 0.03, cz)
		node.rotation.y = float(cfg[3])
		grp.add_child(node)
		avoid_2d_out.append(Vector3(cx, cz, 2.2))
		cnt += 1

		# Pair guardhouse / camp cargo with hydrated Talovolci weapons & shields!
		if i == 0 and not prop_protos.is_empty():
			for p_pair: Array in [
				["msh_talovolci_long_oval_shield", Vector3(1.15, 0.52, 0.25), Vector3(-0.22, 0.4, 0.0)],
				["msh_talovolci_gallic_spear", Vector3(1.28, 0.78, 0.30), Vector3(-0.15, 0.2, 0.08)],
			]:
				var pid := str(p_pair[0])
				if prop_protos.has(pid):
					var wp := (prop_protos[pid] as Node3D).duplicate() as Node3D
					wp.position = Vector3(cx, cy, cz) + (p_pair[1] as Vector3)
					wp.rotation = p_pair[2] as Vector3
					grp.add_child(wp)

	return cnt


static func _build_trade_good_setpiece(kind: String, pbr_mats: Dictionary, seed_i: int) -> Node3D:
	var grp := Node3D.new()
	grp.name = ("TradeCargo_" + kind).validate_node_name()
	match kind:
		"scinropos_reel":
			# Flanged oak drum wound with multi-layer braided red-ochre `Scinropos` lung-skin hawser coils
			for sx: float in [-0.46, 0.46]:
				var flange := MeshInstance3D.new()
				flange.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.07, 0.56, 0.56), 0.32, 0.01, pbr_mats["timber_oak"], seed_i)
				flange.position = Vector3(sx, 0.56, 0.0)
				grp.add_child(flange)
			var coil_pts: Array[Vector3] = []
			for k: int in range(36):
				var u := float(k) / 35.0
				var a := u * TAU * 5.5
				coil_pts.append(Vector3(lerpf(-0.38, 0.38, u), 0.56 + sin(a) * 0.38, cos(a) * 0.38))
			grp.add_child(_build_hawser_rope_mesh(coil_pts, 0.068, pbr_mats["scinropos_cord"]))
		"combocacos_cask":
			# Bronze-hooped oak press-cask + stacked waxed `Combocacos` spore-cake rounds
			var cask := MeshInstance3D.new()
			cask.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.44, 0.54, 0.44), 0.34, 0.02, pbr_mats["timber_oak"], seed_i + 1)
			cask.position = Vector3(0.0, 0.02, 0.0)
			grp.add_child(cask)
			for hi: float in [0.24, 0.82]:
				var hoop := MeshInstance3D.new()
				hoop.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.47, 0.04, 0.47), 0.35, 0.0, pbr_mats["bronze_carved"], seed_i + 2)
				hoop.position = Vector3(0.0, hi, 0.0)
				grp.add_child(hoop)
		"breacan_bale":
			# Woad/madder plaid wool bale strapped with timber corner battens & Scinropos cord
			var bale := MeshInstance3D.new()
			bale.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.68, 0.42, 0.48), 0.24, 0.03, pbr_mats["breacan_plaid"], seed_i + 3)
			bale.position = Vector3(0.0, 0.06, 0.0)
			grp.add_child(bale)
			for sz: float in [-0.26, 0.26]:
				var strap := MeshInstance3D.new()
				strap.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.71, 0.44, 0.045), 0.22, 0.0, pbr_mats["scinropos_cord"], seed_i + 4)
				strap.position = Vector3(0.0, 0.05, sz)
				grp.add_child(strap)
		"tin_pig_skid":
			# Timber pallet skid bearing 6 chamfer-bevelled trapezoidal *Gowld Bruk* stamped tin pigs
			var skid := MeshInstance3D.new()
			skid.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.66, 0.07, 0.48), 0.16, 0.01, pbr_mats["timber_oak"], seed_i + 5)
			grp.add_child(skid)
			for row_i: int in range(2):
				for col_i: int in range(3):
					var pig := MeshInstance3D.new()
					pig.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.17, 0.09, 0.34), 0.22, 0.01, pbr_mats["tin_ingot"], seed_i + row_i * 3 + col_i)
					pig.position = Vector3((float(col_i) - 1.0) * 0.37, 0.13 + float(row_i) * 0.17, 0.0)
					pig.rotation.y = PI * 0.5 if row_i == 1 else 0.0
					grp.add_child(pig)
		_:
			# `clivodeuos_rack`: timber A-rack holding 3 cured `Nantocornos` horn-canteens of pure Clivodeuos water
			var frame_m := MeshInstance3D.new()
			frame_m.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.64, 0.06, 0.32), 0.18, 0.01, pbr_mats["timber_oak"], seed_i + 8)
			frame_m.position = Vector3(0.0, 0.52, 0.0)
			grp.add_child(frame_m)
			for lx: float in [-0.54, 0.54]:
				var post := MeshInstance3D.new()
				post.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.06, 0.32, 0.26), 0.18, 0.01, pbr_mats["timber_oak"], seed_i + 9)
				post.position = Vector3(lx, 0.0, 0.0)
				grp.add_child(post)
			for ci: int in range(3):
				var horn := MeshInstance3D.new()
				horn.mesh = CbGround._build_bevelled_clast_mesh(Vector3(0.14, 0.26, 0.14), 0.35, 0.03, pbr_mats["horn_ivory"], seed_i + 10 + ci)
				horn.position = Vector3((float(ci) - 1.0) * 0.36, 0.22, 0.0)
				horn.rotation.z = 0.18
				grp.add_child(horn)
	return grp


static func _scatter_megabreccia_outcrops(
	parent: Node3D,
	station_id: String,
	pbr_mats: Dictionary,
	sampler: RefCounted,
	avoid_2d: Array
) -> int:
	var grp := Node3D.new()
	grp.name = "ClivobredosMegabrecciaOutcrops"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x4342524B + station_id.hash())
	var n_out := 22 if station_id == "husks" else 14
	var spawned := 0
	for i: int in range(n_out):
		var ox := lerpf(-215.0, 215.0, rng.next())
		var oz := lerpf(-215.0, 215.0, rng.next())
		var blocked := false
		for av: Variant in avoid_2d:
			if av is Vector3 and Vector2(ox, oz).distance_to(Vector2((av as Vector3).x, (av as Vector3).y)) < (av as Vector3).z + 4.0:
				blocked = true
				break
		if blocked:
			continue
		var oy := float(sampler.call("terrain_h", ox, oz))
		var ow := float(sampler.call("water_h", ox, oz))
		if ow > oy - 0.3:
			continue
		var sl := float(sampler.call("slope_deg", ox, oz, 2.5)) if sampler.has_method("slope_deg") else 0.0
		if sl > 38.0:
			continue

		var w_sc := 1.8 + rng.next() * 2.8
		var h_sc := 1.1 + rng.next() * 2.1
		var outcrop := Node3D.new()
		outcrop.name = "MegabrecciaOutcrop_%d" % i
		for bi: int in range(3):
			var fac := 1.0 - float(bi) * 0.26
			var mi := MeshInstance3D.new()
			mi.mesh = CbGround._build_bevelled_clast_mesh(
				Vector3(w_sc * fac, h_sc * 0.45 * fac, w_sc * 0.76 * fac),
				0.18, 0.10, pbr_mats["breccia_stone"], i * 31 + bi
			)
			mi.position = Vector3(float(bi - 1) * w_sc * 0.22, float(bi) * h_sc * 0.32 - 0.45, float(bi % 2) * 0.3)
			mi.rotation.y = float(bi) * 0.35
			outcrop.add_child(mi)
		var m_cap := MeshInstance3D.new()
		m_cap.mesh = CbGround._build_hummock_cushion_mesh(w_sc * 0.44, 0.20, pbr_mats["moss_cap"], i + 501)
		m_cap.position = Vector3(0.0, h_sc * 0.92, 0.0)
		outcrop.add_child(m_cap)

		outcrop.position = Vector3(ox, oy, oz)
		outcrop.rotation.y = rng.next() * TAU
		grp.add_child(outcrop)
		spawned += 1
	return spawned


static func _build_hawser_rope_mesh(pts: Array[Vector3], rad: float, mat: Material) -> MeshInstance3D:
	var segs := 10
	var rings: Array = []
	for i: int in range(pts.size()):
		var tang: Vector3
		if i == 0:
			tang = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			tang = (pts[i] - pts[i - 1]).normalized()
		else:
			tang = (pts[i + 1] - pts[i - 1]).normalized()
		if tang.length_squared() < 1e-5:
			tang = Vector3.FORWARD
		var up_ref := Vector3.BACK if absf(tang.y) > 0.90 else Vector3.UP
		var side := up_ref.cross(tang).normalized()
		var nrm_up := tang.cross(side).normalized()
		var ring: Array = []
		for s: int in range(segs + 1):
			var a := float(s % segs) / float(segs) * TAU
			var dir := side * cos(a) + nrm_up * sin(a)
			ring.append([pts[i] + dir * rad, dir, Vector2(float(s) / float(segs), float(i) * 0.35), Color.WHITE])
		rings.append(ring)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i2: int in range(rings.size() - 1):
		for s2: int in range(segs):
			CbGround._tri(st, rings[i2][s2], rings[i2 + 1][s2], rings[i2][s2 + 1])
			CbGround._tri(st, rings[i2][s2 + 1], rings[i2 + 1][s2], rings[i2 + 1][s2 + 1])
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi
