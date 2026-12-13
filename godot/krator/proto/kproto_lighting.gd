class_name KProtoLighting
extends RefCounted
## Prototype Module 2: Godot 4.7.2 Architectural & Interior Lighting Upgrade (`godot/krator/proto/kproto_lighting.gd`).
## Builds an apples-to-apples side-by-side vaulted Longsong/Jimjam scriptorium pavilion comparison:
##   - Baseline Bay: 5x `OmniLight3D` point emitters + global sky ambient (point-smear specular highlights, dark vault
##     pockets, zero warm rug/sandstone bounce onto coffered ceiling).
##   - Prototype Bay (Godot 4.7 Rig):
##       * Native Godot 4.7 rectangular `AreaLight3D` clerestory window portals + `AreaLight3D` lantern bar (physically
##         shaped rectangular specular reflections across polished marble & gilt bronze, soft area penumbras).
##       * Box-projected `ReflectionProbe` fitted to the interior hall volume for parallax-correct specular environment.
##       * Local `VoxelGI` volume (`SUBDIV_64`) baked dynamically over the hall for true multi-bounce colour bleeding
##         from sunlit ochre masonry and red-gold woven rugs up into shadowed ceiling coffers and bookcases.

const SwMaterials := preload("res://skywatch/sw_materials.gd")


## Builds a single furnished Longsong-grade vaulted scriptorium pavilion at `origin`, then attaches either the legacy
## 5-Omni rig (`use_proto_rig = false`) or the Godot 4.7 `AreaLight3D` + `ReflectionProbe` + `VoxelGI` rig (`true`).
## Returns `{root, lights, area_count, omni_count, reflection_probe, voxel_gi}`.
static func build_pavilion_bay(
	parent: Node3D,
	sw_mats: RefCounted,
	repo_root: String,
	origin: Vector3,
	use_proto_rig: bool,
	bake_voxel_gi := true
) -> Dictionary:
	var root := Node3D.new()
	root.name = "PavilionProto47" if use_proto_rig else "PavilionBaselineOmni"
	root.position = origin
	parent.add_child(root)

	var mats: Dictionary = sw_mats.get("mats")
	var mat_ashlar: Material = mats.get("interior_ashlar")
	var mat_brick: Material = mats.get("band_brick")
	var mat_marble := _build_polished_marble_material(repo_root)
	var mat_wood_dark: Material = mats.get("timber_dark")
	var mat_wood_teak: Material = mats.get("timber_teak")
	var mat_plaster: Material = mats.get("plaster_ochre")
	var mat_redwash: Material = mats.get("redwash")
	var mat_gilt: Material = mats.get("gilt_bronze")
	var mat_rug := _build_rug_material(repo_root)
	var mat_books := _build_books_material(repo_root)

	# Dimensions: 8.8 m wide (X) x 9.6 m deep (Z) x 5.4 m tall (Y)
	var w := 8.8
	var d := 9.6
	var h := 5.2
	var wt := 0.42

	var geom := Node3D.new()
	geom.name = "Geometry"
	root.add_child(geom)

	# 1. Plinth & Polished Marble Floor + Woven Bordered Carpet (strong warm bounce target)
	_add_box(geom, "Plinth", Vector3(0.0, 0.18, 0.0), Vector3(w + 0.6, 0.36, d + 0.6), mat_ashlar)
	_add_box(geom, "MarbleFloor", Vector3(0.0, 0.38, 0.0), Vector3(w - 0.1, 0.08, d - 0.1), mat_marble)
	_add_box(geom, "WovenCarpet", Vector3(0.0, 0.435, -0.4), Vector3(4.2, 0.03, 5.8), mat_rug)

	# 2. Perimeter Walls (orthogonal corners trimmed by d - 2*wt -> zero Z-fighting!)
	# Back wall (-Z): rich terracotta redwash + carved bookcases
	_add_box(geom, "BackWall", Vector3(0.0, 0.42 + h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), mat_redwash)
	# Left wall (-X, sunlit clerestory window wall!): lower dado + 3 piers framing 2 large rectangular clerestory windows
	var x_left := -w * 0.5 + wt * 0.5
	var inner_d := d - 2.0 * wt
	_add_box(geom, "LeftWallDado", Vector3(x_left, 0.42 + 0.75, 0.0), Vector3(wt, 1.50, inner_d), mat_brick)
	_add_box(geom, "LeftWallHeader", Vector3(x_left, 0.42 + h - 0.55, 0.0), Vector3(wt, 1.10, inner_d), mat_brick)
	for pz: float in [-3.45, 0.0, 3.45]:
		_add_box(geom, "LeftPier", Vector3(x_left, 0.42 + 2.80, pz), Vector3(wt + 0.08, 2.60, 1.15), mat_ashlar)
	# Sunlit warm stone bounce sill shelves inside the two clerestory windows (`z = -1.72` and `z = +1.72`)
	for wz: float in [-1.72, 1.72]:
		_add_box(geom, "WindowSill", Vector3(x_left + 0.12, 0.42 + 1.52, wz), Vector3(wt + 0.28, 0.10, 2.30), mat_plaster)

	# Right wall (+X): ochre plaster over ashlar dado with arched niche panels (trimmed by d - 2*wt)
	var x_right := w * 0.5 - wt * 0.5
	_add_box(geom, "RightWall", Vector3(x_right, 0.42 + h * 0.5, 0.0), Vector3(wt, h, inner_d), mat_plaster)
	for pz2: float in [-3.2, 0.0, 3.2]:
		_add_box(geom, "RightPilaster", Vector3(x_right - 0.20, 0.42 + h * 0.5, pz2), Vector3(0.24, h, 0.58), mat_ashlar)

	# Front colonnade (+Z open portal for clear A/B camera sightline into the hall!)
	var z_front := d * 0.5 - wt * 0.5
	_add_box(geom, "FrontArchitrave", Vector3(0.0, 0.42 + h - 0.45, z_front), Vector3(w, 0.90, wt + 0.08), mat_ashlar)
	for cx: float in [-w * 0.5 + 0.45, -1.85, 1.85, w * 0.5 - 0.45]:
		_add_cyl(geom, "ColBase", Vector3(cx, 0.58, z_front), 0.34, 0.32, mat_ashlar)
		_add_cyl(geom, "ColShaft", Vector3(cx, 2.65, z_front), 0.24, 3.82, mat_marble)
		_add_box(geom, "ColCapital", Vector3(cx, 4.66, z_front), Vector3(0.66, 0.22, 0.66), mat_ashlar)

	# 3. Coffered Timber & Plaster Ceiling + Roof Deck (casts real exterior directional sun shadow into hall!)
	_add_box(geom, "CeilingSlab", Vector3(0.0, 0.42 + h + 0.16, 0.0), Vector3(w + 0.5, 0.32, d + 0.5), mat_plaster)
	for bz: float in [-3.6, -1.8, 0.0, 1.8, 3.6]:
		_add_box(geom, "CeilingCrossBeam", Vector3(0.0, 0.42 + h - 0.14, bz), Vector3(w - 2.0 * wt, 0.28, 0.26), mat_wood_dark)
	for bx: float in [-2.6, 0.0, 2.6]:
		_add_box(geom, "CeilingLongBeam", Vector3(bx, 0.42 + h - 0.10, 0.0), Vector3(0.22, 0.20, inner_d), mat_wood_dark)

	# 4. Longsong-Grade Articulated Library Bookcases, Reading Table & Gilt Astrolabe Sphere (specular & GI test targets!)
	for sx: float in [-2.35, 0.0, 2.35]:
		_build_bookcase(geom, Vector3(sx, 0.42, -d * 0.5 + wt + 0.28), mat_wood_teak, mat_books)
	# Right-wall low book credenza
	_build_bookcase(geom, Vector3(x_right - wt * 0.5 - 0.30, 0.42, -0.6), mat_wood_teak, mat_books, PI * 0.5, 1.85)

	# Central reading table + gilt bronze armillary spheres & brass vessels
	_add_box(geom, "TableTop", Vector3(0.0, 1.24, -0.35), Vector3(2.50, 0.09, 1.35), mat_wood_teak)
	for tx: float in [-1.05, 1.05]:
		for tz: float in [-0.85, 0.15]:
			_add_cyl(geom, "TableLeg", Vector3(tx, 0.82, tz), 0.065, 0.78, mat_wood_dark)
	for gx: float in [-0.68, 0.0, 0.68]:
		_add_cyl(geom, "GiltPedestal", Vector3(gx, 1.35, -0.35), 0.14, 0.14, mat_gilt)
		_add_sphere(geom, "GiltOrb", Vector3(gx, 1.58, -0.35), 0.20 if absf(gx) < 0.1 else 0.14, mat_gilt)

	# Hanging bronze lantern bar housing (physical load path: vertical hanger rods from ceiling beams!)
	_add_box(geom, "LanternBeam", Vector3(0.25, 4.15, -0.35), Vector3(0.24, 0.14, 3.80), mat_gilt)
	for hz: float in [-1.8, 0.0, 1.8]:
		_add_cyl(geom, "LanternRod", Vector3(0.25, 4.82, -0.35 + hz * 0.85), 0.025, 1.25, mat_gilt)
	var mat_glass_glow := StandardMaterial3D.new()
	mat_glass_glow.albedo_color = Color(1.0, 0.78, 0.46)
	mat_glass_glow.emission_enabled = true
	mat_glass_glow.emission = Color(1.0, 0.64, 0.26)
	mat_glass_glow.emission_energy_multiplier = 0.55 # AgX-calibrated oil/lumen housing
	mat_glass_glow.roughness = 0.18
	_add_box(geom, "LanternDiffuser", Vector3(0.25, 4.04, -0.35), Vector3(0.18, 0.08, 3.45), mat_glass_glow)

	# 5. Lighting Rig: Baseline (5x OmniLight3D) vs Prototype (Godot 4.7 AreaLight3D + ReflectionProbe + VoxelGI)
	var lights: Array[Light3D] = []
	var area_count := 0
	var omni_count := 0
	var refl_probe: ReflectionProbe = null
	var voxel_gi: VoxelGI = null

	if not use_proto_rig:
		# Baseline: 5 OmniLight3D nodes trying to fake two rectangular windows and an overhead chandelier bar
		var omni_specs := [
			[Vector3(x_left + 0.85, 2.85, -1.72), Color(0.96, 0.90, 0.80), 1.05, 7.5],
			[Vector3(x_left + 0.85, 2.85, 1.72), Color(0.96, 0.90, 0.80), 1.05, 7.5],
			[Vector3(0.25, 3.85, -1.75), Color(1.0, 0.66, 0.30), 0.95, 7.0],
			[Vector3(0.25, 3.85, -0.35), Color(1.0, 0.66, 0.30), 1.05, 7.5],
			[Vector3(0.25, 3.85, 1.05), Color(1.0, 0.66, 0.30), 0.95, 7.0],
		]
		for sp: Array in omni_specs:
			var om := OmniLight3D.new()
			om.name = "BaselineOmni_%d" % omni_count
			om.position = sp[0]
			om.light_color = sp[1]
			om.light_energy = float(sp[2])
			om.omni_range = float(sp[3])
			om.omni_attenuation = 1.35
			om.shadow_enabled = omni_count == 3 # typically only 1 omni per room affords cubemap shadow
			root.add_child(om)
			lights.append(om)
			omni_count += 1
	else:
		var adapter := RenderingServer.get_video_adapter_name().to_lower()
		var is_sw_cpu := adapter.find("llvmpipe") >= 0 or adapter.find("lavapipe") >= 0 or adapter.find("swiftshader") >= 0

		# Prototype: Native Godot 4.7 rectangular AreaLight3D portals + lantern bar!
		# (a) Two rectangular clerestory window AreaLight3D portals facing inward (+X, slightly downward)
		for wi in range(2):
			var wz := -1.72 if wi == 0 else 1.72
			var al_win := AreaLight3D.new()
			al_win.name = "WindowAreaLight_%d" % wi
			al_win.position = Vector3(x_left + 0.36, 2.95, wz)
			# AreaLight3D emits along its -Z local axis: point -Z toward +X and slightly down (-Y) into the hall
			al_win.look_at_from_position(al_win.position, al_win.position + Vector3(1.0, -0.32, 0.0), Vector3.UP)
			al_win.area_size = Vector2(2.20, 1.65)
			al_win.area_range = 10.5
			al_win.area_attenuation = 1.05
			al_win.area_normalize_energy = true
			al_win.light_color = Color(0.98, 0.91, 0.80)
			al_win.light_energy = 3.2
			al_win.light_indirect_energy = 1.45
			al_win.shadow_enabled = not is_sw_cpu
			root.add_child(al_win)
			lights.append(al_win)
			area_count += 1

		# (b) One 3.45 m x 0.36 m overhead rectangular lantern AreaLight3D facing downward (-Y) onto reading table & marble
		var al_bar := AreaLight3D.new()
		al_bar.name = "LanternBarAreaLight"
		al_bar.position = Vector3(0.25, 3.96, -0.35)
		al_bar.rotation_degrees = Vector3(-90.0, 0.0, 0.0) # -Z points straight down (-Y)
		al_bar.area_size = Vector2(0.38, 3.45)
		al_bar.area_range = 9.5
		al_bar.area_attenuation = 1.0
		al_bar.area_normalize_energy = true
		al_bar.light_color = Color(1.0, 0.68, 0.32)
		al_bar.light_energy = 3.6
		al_bar.light_indirect_energy = 1.5
		al_bar.shadow_enabled = not is_sw_cpu
		root.add_child(al_bar)
		lights.append(al_bar)
		area_count += 1

		# (c) Box-projected ReflectionProbe fitted tightly to the pavilion interior (interior=true prevents sky bleed through roof & 6x sky raymarch!)
		refl_probe = ReflectionProbe.new()
		refl_probe.name = "InteriorBoxReflectionProbe"
		refl_probe.position = Vector3(0.0, 2.85, 0.0)
		refl_probe.size = Vector3(w + 0.4, h + 0.6, d + 0.4)
		refl_probe.max_distance = 14.0
		refl_probe.box_projection = true
		refl_probe.interior = true
		refl_probe.intensity = 0.95
		refl_probe.blend_distance = 0.8
		refl_probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		refl_probe.ambient_color = Color(0.88, 0.60, 0.38)
		refl_probe.ambient_color_energy = 0.48
		refl_probe.update_mode = ReflectionProbe.UPDATE_ONCE
		root.add_child(refl_probe)

		# (d) Local VoxelGI volume for real multi-bounce colour bleed on hardware GPUs (skipped on software llvmpipe)
		voxel_gi = VoxelGI.new()
		voxel_gi.name = "PavilionVoxelGI"
		voxel_gi.position = Vector3(0.0, 3.0, 0.0)
		voxel_gi.size = Vector3(w + 2.0, h + 2.2, d + 2.0)
		voxel_gi.subdiv = VoxelGI.SUBDIV_64
		root.add_child(voxel_gi)
		if bake_voxel_gi and DisplayServer.get_name() != "headless" and not is_sw_cpu:
			voxel_gi.bake(geom)
		elif is_sw_cpu:
			voxel_gi.visible = false

	return {
		"root": root,
		"geometry": geom,
		"lights": lights,
		"area_count": area_count,
		"omni_count": omni_count,
		"reflection_probe": refl_probe,
		"voxel_gi": voxel_gi,
	}


static func _build_bookcase(parent: Node3D, pos: Vector3, mat_wood: Material, mat_books: Material, ry := 0.0, height := 3.4) -> void:
	var holder := Node3D.new()
	holder.name = "Bookcase"
	holder.position = pos
	holder.rotation.y = ry
	parent.add_child(holder)

	var bw := 1.95
	var bd := 0.44
	_add_box(holder, "Back", Vector3(0.0, height * 0.5, -bd * 0.42), Vector3(bw, height, 0.06), mat_wood)
	_add_box(holder, "StileL", Vector3(-bw * 0.5 + 0.05, height * 0.5, 0.0), Vector3(0.10, height, bd), mat_wood)
	_add_box(holder, "StileR", Vector3(bw * 0.5 - 0.05, height * 0.5, 0.0), Vector3(0.10, height, bd), mat_wood)
	_add_box(holder, "Cornice", Vector3(0.0, height + 0.06, 0.03), Vector3(bw + 0.14, 0.12, bd + 0.10), mat_wood)
	var tiers := maxi(2, int(round(height / 0.68)))
	var dy := height / float(tiers)
	for t in range(tiers):
		var y0 := float(t) * dy
		_add_box(holder, "Shelf_%d" % t, Vector3(0.0, y0 + 0.04, 0.0), Vector3(bw - 0.12, 0.06, bd - 0.02), mat_wood)
		_add_box(holder, "Books_%d" % t, Vector3(0.0, y0 + 0.07 + (dy - 0.14) * 0.46, -0.03), Vector3(bw - 0.22, (dy - 0.14) * 0.90, bd - 0.12), mat_books)


static func _build_polished_marble_material(repo_root: String) -> StandardMaterial3D:
	var jj := repo_root + "/settlements/jimjam/tex/"
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(jj + "marble.albedo.webp", Color(0.82, 0.79, 0.74), 256))
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(jj + "marble.normal.webp", Color(0.5, 0.5, 1.0), 256))
	m.normal_scale = 0.55
	m.roughness_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(jj + "marble.rough.webp", Color(0.35, 0.35, 0.35), 256))
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	# Polished stone sheen (roughness ~0.22) so AreaLight3D rectangular specular vs Omni point-smear is unmistakable!
	m.roughness = 0.28
	m.metallic_specular = 0.58
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.42, 0.42, 0.42)
	return m


static func _build_rug_material(repo_root: String) -> StandardMaterial3D:
	var ls := repo_root + "/settlements/longsong/tex/"
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "rug.albedo.webp", Color(0.68, 0.20, 0.14), 256))
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "rug.normal.webp", Color(0.5, 0.5, 1.0), 256))
	m.roughness = 0.88
	m.uv1_scale = Vector3(3.0, 2.0, 1.0) # Normalize Godot BoxMesh 3x2 top-face UV
	return m


static func _build_books_material(repo_root: String) -> StandardMaterial3D:
	var ls := repo_root + "/settlements/longsong/tex/"
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "books.albedo.webp", Color(0.48, 0.25, 0.16), 256))
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "books.normal.webp", Color(0.5, 0.5, 1.0), 256))
	m.roughness_texture = ImageTexture.create_from_image(KProtoArch._load_img_safe(ls + "books.rough.webp", Color(0.68, 0.68, 0.68), 256))
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = 0.72
	m.uv1_scale = Vector3(6.0, 2.0, 1.0)
	return m


static func _add_box(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(mi)
	return mi


static func _add_cyl(parent: Node3D, nm: String, pos: Vector3, rad: float, h: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = 24
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(mi)
	return mi


static func _add_sphere(parent: Node3D, nm: String, pos: Vector3, rad: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var sm := SphereMesh.new()
	sm.radius = rad
	sm.height = rad * 2.0
	sm.radial_segments = 24
	sm.rings = 16
	mi.mesh = sm
	mi.position = pos
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(mi)
	return mi
