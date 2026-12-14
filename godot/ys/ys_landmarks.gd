extends RefCounted
## Ys Authentic Original Hykkousoi Landmarks, Pharos Beacon Rig & Ring Sea Fleet Builder (`godot/ys/ys_landmarks.gd`).
##
## Instantiates the 11 named civic & strategic landmarks from `ys-laid.json` (`landmarks`) using the authentic high-craft
## original Hykkousoi building sets (`ys-landmarks.glb`, `hykkousoi.glb`, `ys-hyk-extra.glb`, and `ys-ruins.glb`'s
## `skyH_pharos` with `hyk_pharos_crown`), upgraded through our organic `hyk_shell.gdshader` calcareous/nacre/barnacle/tidal
## materials and framed on organic shell-walled coral moles & SDF karst-fusion podiums:
##   1. `lm_amphitriton`       — Original `hyk_amphitriton` (108 x 110 x 108 m monumental shell palace) + council colliders.
##   2. `lm_temple_tides`      — Original `hyk_temple_tides` on its organic shell-walled mole + glowing pearl `AreaLight3D`.
##   3. `lm_library_ys`        — Original `hyk_library` on its shell-walled mole + Longsong `books.*` scroll niches.
##   4. `lm_grown_plaza`       — Acropora `table_coral_canopy` market umbrellas + original `hyk_market_nbhd_1` market hall.
##   5. `lm_temple_winds`      — Original `hyk_temple_winds` fused via `KHykSdf` rock-to-coral podium onto `stack_winds`.
##   6. `lm_citadel`           — Original `hyk_citadel` + `hyk_treasury` fused onto `stack_sentinel`.
##   7. `lm_pharos`            — Blazing beacon pearl & rotating `SpotLight3D` beam atop `skyH_pharos`'s `hyk_pharos_crown`.
##   8. `lm_market_main`       — Original `hyk_market_main` (84 x 46 m grand waterfront market hall).
##   9. `lm_arena`             — Original `hyk_arena` (84 x 92 x 62 m monumental Hykkousoi Marine Arena).
##  10. `lm_pearlmonger_guild` — Original `hyk_pearlmongers_guild` + `hyk_navigators_guild` overlooking Civilian Harbour.
##  11. `lm_wet_cells`         — Original `hyk_wet_cells` on an isolated barnacle-crusted sea rock at `stack_needle` (unlit, boat-only).

const KHyk := preload("res://krator/khykkousoi.gd")
const KHykSdf := preload("res://krator/khyk_sdf.gd")

var mats := {}
var pharos_beacon: Node3D = null
var loader: KratorVehiclesLoader = null
var vessel_nodes: Array = []

var stats := {
	"landmarks": 0,
	"original_kit_landmarks": 0,
	"vessels": 0,
	"boom_balks": 0,
	"area_lights": 0,
}


func build(town_root: Node3D, town: RefCounted, flora: Node, repo_root: String) -> void:
	mats = town.get("mats")
	if mats.is_empty():
		KHyk.build_materials(repo_root, mats)

	var laid: Dictionary = town.get("laid")
	var multikit: KratorMultikitCity = town.get("multikit")
	var lm_root := Node3D.new()
	lm_root.name = "YsCivicLandmarks"
	town_root.add_child(lm_root)

	var body := StaticBody3D.new()
	body.name = "LandmarkColliders"
	lm_root.add_child(body)

	for l_v: Variant in (laid.get("landmarks", []) as Array):
		var L: Dictionary = l_v
		var lid := str(L["id"])
		var lkit := str(L.get("kit", ""))
		var lkey := str(L.get("key", ""))
		var lx := float(L["x"])
		var ly := float(L["y"])
		var lz := float(L["z"])
		var lry := float(L.get("ry", 0.0))
		var lw := float(L.get("w", 48.0))
		var ld := float(L.get("d", 48.0))
		var lh := float(L.get("h", 32.0))

		if flora != null and flora.has_method("mark_occupied_rect"):
			flora.call("mark_occupied_rect", lx, lz, lry, lw * 0.6 + 6.0, ld * 0.6 + 6.0, 4.0)

		var node := Node3D.new()
		node.name = lid
		node.position = Vector3(lx, ly, lz)
		node.rotation.y = lry
		lm_root.add_child(node)

		# Build organic shell-walled coral mole pedestal for lagoon mole landmarks (`mole_r`)
		if L.has("mole_r"):
			var mr := float(L["mole_r"])
			_build_shell_mole(node, body, Vector3(lx, ly, lz), mr)

		if lid == "lm_pharos":
			# `host_pharos` in `ys_town.gd` places `ys-ruins:skyH_pharos#0` (ruined Warden + `hyk_pharos_crown`);
			# attach the glowing beacon core & rotating night `SpotLight3D` at the Pharos crown lantern height!
			_build_pharos_beacon_rig(node, L)
		elif lid == "lm_grown_plaza":
			_build_grown_plaza(node, town, multikit)
		else:
			# Instantiate the authentic original `ys-landmarks` / `hykkousoi` / `ys-hyk-extra` landmark mesh!
			var placed := _place_kit_landmark(node, town, multikit, lkit, lkey)
			if placed:
				stats["original_kit_landmarks"] = int(stats["original_kit_landmarks"]) + 1

			# Optional companion building in the landmark's precinct (`hyk_treasury` at Citadel, `hyk_navigators_guild` at Harbour)
			if L.get("sub_piece") is Dictionary:
				var sp: Dictionary = L["sub_piece"]
				var sub_n := Node3D.new()
				sub_n.name = str(sp["key"])
				sub_n.position = Vector3(float(sp.get("dx", 0.0)), float(sp.get("dy", 0.0)), float(sp.get("dz", 0.0)))
				sub_n.rotation.y = float(sp.get("ry", 0.0))
				node.add_child(sub_n)
				_place_kit_landmark(sub_n, town, multikit, str(sp["kit"]), str(sp["key"]))

			# Site-specific organic SDF rock-fusion collars, sea-rock pedestals, walkable colliders & AreaLight3D pearls!
			if lid == "lm_amphitriton":
				_dress_amphitriton(node, body, Vector3(lx, ly, lz))
			elif lid == "lm_temple_tides":
				_add_area_pearl(node, Vector3(0.0, 8.5, 0.0), 3.6, false)
			elif lid == "lm_library_ys":
				_dress_library_scrolls(node, repo_root)
			elif lid == "lm_temple_winds":
				_dress_stack_fusion_podium(node, body, Vector3(lx, ly, lz), 28.0, 71.0, false)
			elif lid == "lm_citadel":
				_dress_stack_fusion_podium(node, body, Vector3(lx, ly, lz), 42.0, 89.0, true)
			elif lid == "lm_wet_cells":
				_dress_wet_cells_rock(node, body, Vector3(lx, ly, lz), float(L.get("seabed_y", -11.0)))
			else:
				# Landward landmarks (`lm_market_main`, `lm_arena`, `lm_pearlmonger_guild`): seated masonry/shell plinth + collider
				var pl := BoxMesh.new()
				pl.size = Vector3(lw * 0.94, 4.0, ld * 0.94)
				var pl_mi := MeshInstance3D.new()
				pl_mi.mesh = pl
				pl_mi.position = Vector3(0.0, -2.02, 0.0)
				pl_mi.material_override = mats["hyk_travertine"]
				node.add_child(pl_mi)
				_add_cyl_col(body, Vector3(lx, ly + lh * 0.35, lz), maxf(lw, ld) * 0.44, maxf(6.0, lh * 0.7))
				if bool(L.get("lit", true)):
					_add_area_pearl(node, Vector3(0.0, 6.5, 0.0), 2.8, true)

		stats["landmarks"] = int(stats["landmarks"]) + 1

	_build_fleet_and_boom(town_root, laid)


func _place_kit_landmark(parent: Node3D, town: RefCounted, multikit: KratorMultikitCity, kit_id: String, piece_key: String) -> bool:
	if multikit == null or kit_id == "":
		return false
	var pkey := "%s:%s#0" % [kit_id, piece_key]
	if not multikit.protos.has(pkey):
		push_warning("ys_landmarks: missing prototype " + pkey)
		return false
	var P: Dictionary = multikit.protos[pkey]
	var s_i := 0
	for s_v: Variant in (P.get("surfaces", []) as Array):
		var S: Dictionary = s_v
		var fam := str(S.get("fam", ""))
		var mat_use: Material = town.call("resolve_ys_surface_mat", fam, S.get("material") as Material, false)
		var mi := MeshInstance3D.new()
		mi.name = ("%s_s%d" % [piece_key, s_i]).validate_node_name()
		mi.mesh = KratorMultikitCity._surface_mesh(S)
		mi.material_override = mat_use
		parent.add_child(mi)
		s_i += 1
	return s_i > 0


func _build_shell_mole(parent: Node3D, body: StaticBody3D, wpos: Vector3, mr: float) -> void:
	var deck := CylinderMesh.new()
	deck.top_radius = mr
	deck.bottom_radius = mr * 1.22
	deck.height = 9.5
	deck.radial_segments = 28
	var d_mi := MeshInstance3D.new()
	d_mi.name = "ShellQuayMole"
	d_mi.mesh = deck
	d_mi.position = Vector3(0.0, -4.85, 0.0)
	d_mi.material_override = mats["hyk_barnacle"]
	parent.add_child(d_mi)

	var pave := CylinderMesh.new()
	pave.top_radius = mr - 0.6
	pave.bottom_radius = mr - 0.2
	pave.height = 0.26
	pave.radial_segments = 28
	var p_mi := MeshInstance3D.new()
	p_mi.name = "ShellMolePaving"
	p_mi.mesh = pave
	p_mi.position = Vector3(0.0, -0.14, 0.0)
	p_mi.material_override = mats["hyk_floor"]
	parent.add_child(p_mi)

	_add_cyl_col(body, wpos - Vector3(0.0, 0.35, 0.0), mr, 0.7)


func _add_cyl_col(body: StaticBody3D, pos: Vector3, rad: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = rad
	sh.height = h
	cs.shape = sh
	cs.position = pos
	body.add_child(cs)


func _add_area_pearl(parent: Node3D, pos: Vector3, energy: float, warm := true) -> void:
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.55; sm.height = 1.1; sm.radial_segments = 14; sm.rings = 8
	orb.mesh = sm
	orb.position = pos
	orb.material_override = mats["hyk_pearl_lamp"]
	parent.add_child(orb)

	var al := AreaLight3D.new()
	al.position = pos
	al.area_size = Vector2(1.4, 1.4)
	al.light_color = Color(1.0, 0.76, 0.44) if warm else Color(0.30, 0.90, 0.84)
	al.light_energy = energy
	al.area_range = 28.0
	al.area_attenuation = 1.2
	al.shadow_enabled = false
	parent.add_child(al)
	stats["area_lights"] = int(stats["area_lights"]) + 1


func _dress_amphitriton(root: Node3D, body: StaticBody3D, wpos: Vector3) -> void:
	# Submerged reef-skirt apron seating the Amphitriton's grand shell plinth into the lagoon + walkable council floor
	var apron := CylinderMesh.new()
	apron.top_radius = 58.0
	apron.bottom_radius = 68.0
	apron.height = 7.0
	apron.radial_segments = 36
	var a_mi := MeshInstance3D.new()
	a_mi.name = "AmphitritonReefFoundation"
	a_mi.mesh = apron
	a_mi.position = Vector3(0.0, -3.6, 0.0)
	a_mi.material_override = mats["hyk_barnacle"]
	root.add_child(a_mi)

	_add_cyl_col(body, wpos + Vector3(0.0, 1.8, 0.0), 46.0, 4.0)
	_add_area_pearl(root, Vector3(0.0, 16.0, 0.0), 4.4, true)
	for ai in range(4):
		var ang := float(ai) * (PI * 0.5)
		_add_area_pearl(root, Vector3(sin(ang) * 24.0, 8.5, cos(ang) * 24.0), 2.1, true)


func _dress_library_scrolls(root: Node3D, repo_root: String) -> void:
	var books_p := repo_root.path_join("settlements/xanadu/tex/books.albedo.webp")
	var shelf_mat: Material = mats["hyk_floor"]
	if FileAccess.file_exists(books_p):
		var sm := StandardMaterial3D.new()
		sm.albedo_texture = KratorCook.texture_file(books_p, "albedo")
		sm.uv1_scale = Vector3(2.0, 2.0, 2.0)
		shelf_mat = sm
	for si in range(6):
		var ang := float(si) / 6.0 * PI * 1.4 - PI * 0.7 + PI
		var bm := BoxMesh.new()
		bm.size = Vector3(2.2, 2.8, 0.55)
		var bmi := MeshInstance3D.new()
		bmi.mesh = bm
		bmi.position = Vector3(sin(ang) * 6.5, 3.2, cos(ang) * 6.5)
		bmi.rotation.y = ang + PI
		bmi.material_override = shelf_mat
		root.add_child(bmi)
	_add_area_pearl(root, Vector3(0.0, 6.2, 0.0), 2.5, true)


func _build_grown_plaza(root: Node3D, town: RefCounted, multikit: KratorMultikitCity) -> void:
	_place_kit_landmark(root, town, multikit, "hykkousoi", "hyk_market_nbhd_1")
	var offsets := [
		Vector3(-19.0, -0.4, 15.0),
		Vector3(19.0, -0.4, -14.0),
		Vector3(16.0, -0.4, 17.0),
	]
	for idx in range(offsets.size()):
		var can := KHyk.build({"kind": "table_coral_canopy", "seed": 30960 + idx * 17, "encrust": 1.1, "sea_y": -2.4}, mats, root)
		can.position = offsets[idx]
		can.scale = Vector3.ONE * 1.12
	_add_area_pearl(root, Vector3(0.0, 5.5, 0.0), 2.6, true)


func _dress_stack_fusion_podium(root: Node3D, body: StaticBody3D, wpos: Vector3, rad: float, seed_v: float, warm_light: bool) -> void:
	# Organic `KHykSdf` limestone-to-coral root collar fusing the original landmark seamlessly into its karst summit!
	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.22; sdf.noise_freq = 0.28; sdf.noise_seed = seed_v
	sdf.add_host_cylinder(Vector3(0.0, -3.5, 0.0), rad * 0.96, 3.5, 0.6)
	sdf.add_coral_ellipsoid(Vector3(0.0, -0.8, 0.0), Vector3(rad * 1.06, 3.6, rad * 1.06), 2.4)
	var r_base: Dictionary = sdf.build_mesh(
		AABB(Vector3(-rad * 1.2, -7.5, -rad * 1.2), Vector3(rad * 2.4, 9.5, rad * 2.4)),
		1.25,
		mats["hyk_fused"]
	)
	var b_mi := MeshInstance3D.new()
	b_mi.name = "KarstCoralFusionCollar"
	b_mi.mesh = r_base["mesh"]
	root.add_child(b_mi)

	_add_cyl_col(body, wpos + Vector3(0.0, 1.5, 0.0), rad, 4.0)
	_add_area_pearl(root, Vector3(0.0, 11.0, 0.0), 3.2, warm_light)


func _dress_wet_cells_rock(root: Node3D, body: StaticBody3D, wpos: Vector3, seabed_y: float) -> void:
	# Barnacle-encrusted sea rock rising from `seabed_y` up to `y = 0.2 m` beneath `hyk_wet_cells` (strictly unlit, zero bridges!)
	var rock_h := maxf(4.0, 0.4 - seabed_y)
	var rm := CylinderMesh.new()
	rm.top_radius = 20.5
	rm.bottom_radius = 26.0
	rm.height = rock_h
	rm.radial_segments = 20
	var r_mi := MeshInstance3D.new()
	r_mi.name = "WetCellsSeaRock"
	r_mi.mesh = rm
	r_mi.position = Vector3(0.0, -rock_h * 0.5 + 0.15, 0.0)
	r_mi.material_override = mats["hyk_barnacle"]
	root.add_child(r_mi)
	_add_cyl_col(body, wpos + Vector3(0.0, 5.0, 0.0), 19.5, 14.0)


func _build_pharos_beacon_rig(root: Node3D, L: Dictionary) -> void:
	# `skyH_pharos` (`scale = 0.92`, `cutY = 228`, `sink = -18`) seats `hyk_pharos_crown` directly onto its
	# upper parapet (`y ~ 185..202.6 m`, with its native `hkGlow` pearl inside the nacre lens drum);
	# attach the turning `SpotLight3D` & warm `OmniLight3D` right at the crown lantern gallery!
	var beacon_y := float(L.get("h", 202.6)) - 6.5
	pharos_beacon = Node3D.new()
	pharos_beacon.name = "PharosRotatingBeam"
	pharos_beacon.position = Vector3(-18.0, beacon_y, 0.0)
	root.add_child(pharos_beacon)

	var omni := OmniLight3D.new()
	omni.light_color = Color(1.0, 0.80, 0.44)
	omni.light_energy = 6.5
	omni.omni_range = 120.0
	omni.shadow_enabled = false
	pharos_beacon.add_child(omni)

	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.84, 0.48)
	spot.light_energy = 16.0
	spot.spot_range = 1250.0
	spot.spot_angle = 16.0
	spot.rotation.x = deg_to_rad(-7.0)
	pharos_beacon.add_child(spot)


func _build_fleet_and_boom(town_root: Node3D, laid: Dictionary) -> void:
	var fleet_root := Node3D.new()
	fleet_root.name = "RingSeaFleetAndBoom"
	town_root.add_child(fleet_root)

	var berths: Array = laid.get("berths", [])
	if not berths.is_empty() and FileAccess.file_exists("res://data/vehicles/ringsea.glb"):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vehicles/ringsea.glb.json"))
		var protos_meta: Dictionary = (doc as Dictionary).get("prototypes", {}) if doc is Dictionary else {}
		loader = KratorVehiclesLoader.new("res://data/vehicles")
		for b_v: Variant in berths:
			var B: Dictionary = b_v
			var V: Dictionary = B.get("vessel", {})
			var rsk := str(V.get("rsKey", "hykTrireme"))
			loader.only_protos["ringsea:%s#0" % rsk] = true

		if loader.ensure_collection("ringsea"):
			var hull_body := StaticBody3D.new()
			hull_body.name = "VesselHullColliders"
			fleet_root.add_child(hull_body)

			for b_v: Variant in berths:
				var B: Dictionary = b_v
				var V: Dictionary = B.get("vessel", {})
				var rsk := str(V.get("rsKey", "hykTrireme"))
				var P: Dictionary = loader.get_proto("ringsea", rsk, 0)
				if P.is_empty():
					continue
				var pm: Dictionary = protos_meta.get(rsk + "#0", {})
				var ref_l := float(pm.get("d", V.get("L", 24.0)))
				var sc := clampf(float(V.get("L", 24.0)) / maxf(ref_l, 1.0), 0.65, 1.25)
				var ship_n := Node3D.new()
				ship_n.name = str(B["id"])
				ship_n.position = Vector3(float(B["x"]), float(B.get("y", 0.0)), float(B["z"]))
				ship_n.rotation.y = float(B.get("ry", 0.0))
				ship_n.scale = Vector3.ONE * sc
				fleet_root.add_child(ship_n)

				for s_v: Variant in (P.get("surfaces", []) as Array):
					var mi := MeshInstance3D.new()
					mi.mesh = (s_v as Dictionary)["array_mesh"]
					ship_n.add_child(mi)

				var cs := CollisionShape3D.new()
				var bx := BoxShape3D.new()
				bx.size = Vector3(5.5 * sc, 3.2 * sc, float(V.get("L", 24.0)) * 0.85)
				cs.shape = bx
				cs.transform = Transform3D(Basis(Vector3.UP, ship_n.rotation.y), ship_n.position + Vector3(0.0, 1.1, 0.0))
				hull_body.add_child(cs)

				vessel_nodes.append(ship_n)
				stats["vessels"] = int(stats["vessels"]) + 1

	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	if ex.get("boom") is Dictionary:
		var Bm: Dictionary = ex["boom"]
		var a2: Array = Bm["a"]
		var b2: Array = Bm["b"]
		var pa := Vector3(float(a2[0]), 0.15, float(a2[1]))
		var pb := Vector3(float(b2[0]), 0.15, float(b2[1]))
		var n_balks := maxi(4, int(pa.distance_to(pb) / 7.5))
		var balk_m := CylinderMesh.new()
		balk_m.top_radius = 0.42; balk_m.bottom_radius = 0.42; balk_m.height = 3.8; balk_m.radial_segments = 10
		var mm_b := MultiMesh.new()
		mm_b.transform_format = MultiMesh.TRANSFORM_3D
		mm_b.mesh = balk_m
		mm_b.instance_count = n_balks
		var dir := (pb - pa).normalized()
		var yaw_b := atan2(dir.x, dir.z)
		for i in range(n_balks):
			var p := pa.lerp(pb, (float(i) + 0.5) / float(n_balks))
			var bas := Basis(Vector3.UP, yaw_b) * Basis(Vector3.FORWARD, PI * 0.5)
			mm_b.set_instance_transform(i, Transform3D(bas, p))
		var mmi_b := MultiMeshInstance3D.new()
		mmi_b.name = "NavalBoomFloats"
		mmi_b.multimesh = mm_b
		mmi_b.material_override = mats["hyk_barnacle"]
		fleet_root.add_child(mmi_b)
		stats["boom_balks"] = n_balks
