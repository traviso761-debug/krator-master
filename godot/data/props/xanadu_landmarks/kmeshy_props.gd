extends RefCounted
## Runtime loader & grounded placer for Meshy PBR hero props in Xanadu landmarks.
##
## Usage:
##   const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
##   var node := KMeshyProps.place(z, "meshy_xanadu_brass_armillary", pos, yaw, 1.85, true, false)
##   if node == null:
##       # fallback to procedural geometry
##
## Features:
## - Loads GLBs directly via GLTFDocument + GLTFState (never load("res://...glb")).
## - LFS-pointer safe (requires file_exists, size > 512 bytes, and "glTF" magic header).
## - Caches parsed templates as PackedScene (RefCounted, zero leaked Node3Ds at exit).
## - Automatically grounds min_y == 0 at pos, centers XZ, and scales uniformly to target_h.
## - Respects Sanctum-zone lighting layer masks when parented inside a zone, or layers = 3
##   for generic indoor hosts when indoor_layers == true (layers = 1 when false).
## - Strips accidental emission_enabled on opaque non-luminous materials.

const BASE_DIR := "res://data/props/xanadu_landmarks/"
const MIN_GLB_BYTES := 512

static var _cache: Dictionary = {}  # prop_id -> {"ok": bool, "ps": PackedScene, "aabb": AABB}


static func prop_path(prop_id: String) -> String:
	var clean := prop_id.strip_edges()
	if clean.ends_with(".glb"):
		clean = clean.substr(0, clean.length() - 4)
	return BASE_DIR + clean + ".glb"


static func has_prop(prop_id: String) -> bool:
	var p := prop_path(prop_id)
	if not FileAccess.file_exists(p):
		return false
	var fa := FileAccess.open(p, FileAccess.READ)
	if fa == null:
		return false
	var sz := fa.get_length()
	if sz <= MIN_GLB_BYTES:
		fa.close()
		return false
	var hdr := fa.get_buffer(4)
	fa.close()
	return hdr.size() == 4 and hdr[0] == 0x67 and hdr[1] == 0x6C and hdr[2] == 0x54 and hdr[3] == 0x46


static func clear_cache() -> void:
	_cache.clear()


static func get_bounds(prop_id: String) -> AABB:
	var entry := _load_template(prop_id)
	if not bool(entry.get("ok", false)):
		return AABB()
	return entry["aabb"] as AABB


static func place(
	parent: Node3D,
	prop_id: String,
	pos: Vector3,
	yaw: float = 0.0,
	target_h: float = -1.0,
	indoor_layers: bool = true,
	add_collider: bool = false,
	layer_mask: int = -1
) -> Node3D:
	if parent == null:
		return null
	var entry := _load_template(prop_id)
	if not bool(entry.get("ok", false)):
		return null
	var ps: PackedScene = entry["ps"] as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null

	var aabb: AABB = entry["aabb"] as AABB
	var native_h := maxf(aabb.size.y, 1e-4)
	var scale_k := 1.0 if target_h <= 0.0 else (target_h / native_h)
	var cx := aabb.position.x + aabb.size.x * 0.5
	var cz := aabb.position.z + aabb.size.z * 0.5
	var min_y := aabb.position.y

	var root := Node3D.new()
	root.name = "Meshy_" + prop_id
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)

	inst.scale = Vector3(scale_k, scale_k, scale_k)
	inst.position = Vector3(-cx * scale_k, -min_y * scale_k, -cz * scale_k)
	root.add_child(inst)

	var lmask := _resolve_layer_mask(parent, indoor_layers, layer_mask)
	_apply_layers_recursive(inst, lmask)

	if add_collider:
		var body := StaticBody3D.new()
		body.name = "Collider"
		var shape_node := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var sx := maxf(aabb.size.x * scale_k, 0.16)
		var sy := maxf(aabb.size.y * scale_k, 0.16)
		var sz := maxf(aabb.size.z * scale_k, 0.16)
		box.size = Vector3(sx, sy, sz)
		shape_node.shape = box
		shape_node.position = Vector3(0.0, sy * 0.5, 0.0)
		body.add_child(shape_node)
		root.add_child(body)

	return root


static func _resolve_layer_mask(parent: Node, indoor_layers: bool, explicit_mask: int) -> int:
	if explicit_mask >= 0:
		return explicit_mask
	if not indoor_layers:
		return 1
	var cur: Node = parent
	while cur != null:
		if cur.has_method("layers"):
			var zm := int(cur.call("layers"))
			if zm > 0:
				return zm
		cur = cur.get_parent()
	return 3


static func _load_template(prop_id: String) -> Dictionary:
	if _cache.has(prop_id):
		return _cache[prop_id] as Dictionary

	var p := prop_path(prop_id)
	if not FileAccess.file_exists(p):
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var fa := FileAccess.open(p, FileAccess.READ)
	if fa == null:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]
	var sz := fa.get_length()
	if sz <= MIN_GLB_BYTES:
		fa.close()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]
	var buf := fa.get_buffer(sz)
	fa.close()
	if buf.size() < 4 or buf[0] != 0x67 or buf[1] != 0x6C or buf[2] != 0x54 or buf[3] != 0x46:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_buffer(buf, "", state)
	if err != OK:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var scene := doc.generate_scene(state)
	if scene == null or not (scene is Node3D):
		if scene != null:
			scene.free()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var root3d := scene as Node3D
	_sanitize_materials_recursive(root3d)
	var aabb := _compute_aabb(root3d, Transform3D.IDENTITY)
	if aabb.size.length() < 1e-5:
		root3d.free()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	_set_owner_recursive(root3d, root3d)
	var ps := PackedScene.new()
	var pack_err := ps.pack(root3d)
	root3d.free()
	if pack_err != OK:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var entry := {"ok": true, "ps": ps, "aabb": aabb}
	_cache[prop_id] = entry
	return entry


static func _sanitize_materials_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for si in mi.mesh.get_surface_count():
				_sanitize_mat(mi.mesh.surface_get_material(si))
				_sanitize_mat(mi.get_surface_override_material(si))
		if mi.material_override != null:
			_sanitize_mat(mi.material_override)
	for child in node.get_children():
		_sanitize_materials_recursive(child)


static func _sanitize_mat(mat: Material) -> void:
	if mat == null:
		return
	if mat is BaseMaterial3D:
		var bm := mat as BaseMaterial3D
		if bm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			bm.emission_enabled = false
			bm.emission_energy_multiplier = 0.0
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func _compute_aabb(node: Node, parent_xf: Transform3D) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var acc := AABB()
	var has_any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var ma := mi.mesh.get_aabb()
			if ma.size.length_squared() > 0.0:
				var corners := [
					ma.position,
					ma.position + Vector3(ma.size.x, 0.0, 0.0),
					ma.position + Vector3(0.0, ma.size.y, 0.0),
					ma.position + Vector3(0.0, 0.0, ma.size.z),
					ma.position + Vector3(ma.size.x, ma.size.y, 0.0),
					ma.position + Vector3(ma.size.x, 0.0, ma.size.z),
					ma.position + Vector3(0.0, ma.size.y, ma.size.z),
					ma.position + ma.size,
				]
				for c: Vector3 in corners:
					var wp := xf * c
					if not has_any:
						acc = AABB(wp, Vector3.ZERO)
						has_any = true
					else:
						acc = acc.expand(wp)
	for child in node.get_children():
		var ca := _compute_aabb(child, xf)
		if ca.size.length_squared() > 0.0:
			if not has_any:
				acc = ca
				has_any = true
			else:
				acc = acc.merge(ca)
	return acc


static func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner_recursive(child, owner_root)


static func _apply_layers_recursive(node: Node, lmask: int) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).layers = lmask
	for child in node.get_children():
		_apply_layers_recursive(child, lmask)


# ---------------------------------------------------------------------------
# Articulated Pneumatic Gate-Gun Rig API (meshy_ranger_pneumatic_gategun.glb)
# ---------------------------------------------------------------------------

const GATEGUN_PROP_ID := "meshy_ranger_pneumatic_gategun"
const GATEGUN_PITCH_MIN_DEG := -18.0
const GATEGUN_PITCH_MAX_DEG := 32.0


class GateGunController extends Node:
	var rig: Dictionary = {}
	var _firing: bool = false

	func trigger_fire() -> void:
		_firing = true
		set_process(true)

	func _process(_delta: float) -> void:
		var ap: AnimationPlayer = rig.get("anim_player", null) as AnimationPlayer
		if ap == null or not is_instance_valid(ap):
			set_process(false)
			return
		var cur_anim := ap.current_animation
		if cur_anim == "fire_shot" and ap.is_playing():
			var t := ap.current_animation_position
			# Preserve any non-zero aimed pitch additively on top of fire_shot muzzle climb
			var aim_p := float(rig.get("aim_pitch", 0.0))
			var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
			if pp != null and absf(aim_p) > 1e-4:
				pp.rotation.x += -aim_p
			_update_vfx_static(rig, t)
		elif _firing:
			_firing = false
			_update_vfx_static(rig, -1.0)
			# Restore held aim pose cleanly after shot completes
			var py: Node3D = rig.get("pivot_yaw", null) as Node3D
			var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
			if py != null:
				py.rotation.y = float(rig.get("aim_yaw", 0.0))
			if pp != null:
				pp.rotation.x = -float(rig.get("aim_pitch", 0.0))
			set_process(false)

	static func _update_vfx_static(r: Dictionary, fire_t: float) -> void:
		var steam_root: Node3D = r.get("muzzle_steam", null) as Node3D
		var steam_rings: Array = r.get("steam_rings", [])
		var steam_plumes: Array = r.get("steam_plumes", [])
		var steam_mats: Array = r.get("steam_mats", [])
		var muzzle_light: OmniLight3D = r.get("muzzle_light", null) as OmniLight3D
		var flask_mat: StandardMaterial3D = r.get("flask_glow_mat", null) as StandardMaterial3D
		var cyan_light: OmniLight3D = r.get("cyan_light", null) as OmniLight3D

		var active_blast := (fire_t >= 0.11 and fire_t <= 0.58)
		if steam_root != null:
			steam_root.visible = active_blast
		if active_blast:
			var u := clampf((fire_t - 0.11) / 0.47, 0.0, 1.0)
			var punch := sin(clampf((fire_t - 0.11) / 0.12, 0.0, 1.0) * PI * 0.5)
			var fade := pow(maxf(1.0 - u, 0.0), 1.35)
			for i in range(steam_rings.size()):
				var ring := steam_rings[i] as Node3D
				if ring == null:
					continue
				var frac := float(i) / maxf(float(steam_rings.size() - 1), 1.0)
				var z_off := 0.04 + (0.14 + 0.24 * frac) * (0.35 + 1.45 * u)
				var sc := (0.65 + 0.35 * frac) * (0.55 + 1.75 * u)
				ring.position = Vector3(0.0, 0.0, z_off)
				ring.scale = Vector3(sc, sc, sc)
			for j in range(steam_plumes.size()):
				var pl := steam_plumes[j] as Node3D
				if pl == null:
					continue
				var p_sc := (0.75 + 0.35 * float(j)) * (0.55 + 1.25 * u)
				pl.position = Vector3(0.0, 0.0, 0.12 + 0.36 * u + 0.18 * float(j))
				pl.scale = Vector3(p_sc * 0.72, p_sc * 0.72, p_sc * 1.65)
			for m in steam_mats:
				var sm := m as StandardMaterial3D
				if sm != null:
					sm.albedo_color = Color(0.86, 0.96, 1.0, clampf(0.68 * punch * fade, 0.0, 0.78))
					sm.emission_energy_multiplier = 1.6 * punch * fade
			if muzzle_light != null:
				muzzle_light.light_energy = 3.4 * punch * pow(maxf(1.0 - u * 1.4, 0.0), 1.2)
		else:
			if muzzle_light != null:
				muzzle_light.light_energy = 0.0

		# Cyan pressure-flask pulse: standby hum -> charge ramp -> fire surge -> recharge
		var glow_e := 0.75
		var light_e := 0.42
		if fire_t >= 0.0:
			if fire_t < 0.12:
				var c := fire_t / 0.12
				glow_e = lerpf(0.75, 2.8, c)
				light_e = lerpf(0.42, 1.8, c)
			elif fire_t < 0.42:
				var b := 1.0 - (fire_t - 0.12) / 0.30
				glow_e = lerpf(1.4, 5.2, pow(b, 0.8))
				light_e = lerpf(0.85, 3.6, pow(b, 0.8))
			elif fire_t < 1.35:
				var rec := (fire_t - 0.42) / 0.93
				glow_e = lerpf(1.4, 0.75, rec)
				light_e = lerpf(0.85, 0.42, rec)
		if flask_mat != null:
			flask_mat.emission_energy_multiplier = glow_e
		if cyan_light != null:
			cyan_light.light_energy = light_e


static func place_articulated_gategun(
	parent: Node3D,
	pos: Vector3,
	yaw: float = 0.0,
	target_h: float = 1.65,
	indoor_layers: bool = false,
	add_collider: bool = false,
	layer_mask: int = -1
) -> Dictionary:
	if parent == null:
		return {}
	var entry := _load_template(GATEGUN_PROP_ID)
	if not bool(entry.get("ok", false)):
		return {}
	var ps: PackedScene = entry["ps"] as PackedScene
	if ps == null:
		return {}
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return {}

	var aabb: AABB = entry["aabb"] as AABB
	var native_h := maxf(aabb.size.y, 1e-4)
	var scale_k := 1.0 if target_h <= 0.0 else (target_h / native_h)
	var min_y := aabb.position.y

	var root := Node3D.new()
	root.name = "Articulated_GateGun"
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)

	# Keep Base_Pedestal centered strictly on (0, 0, 0) so Pivot_Yaw spins in place
	inst.scale = Vector3(scale_k, scale_k, scale_k)
	inst.position = Vector3(0.0, -min_y * scale_k, 0.0)
	root.add_child(inst)

	var lmask := _resolve_layer_mask(parent, indoor_layers, layer_mask)
	_apply_layers_recursive(inst, lmask)

	var base_ped := inst.find_child("Base_Pedestal", true, false) as Node3D
	var pivot_yaw := inst.find_child("Pivot_Yaw", true, false) as Node3D
	var pivot_pitch := inst.find_child("Pivot_Pitch", true, false) as Node3D
	var pivot_barrel := inst.find_child("Pivot_RecoilBarrel", true, false) as Node3D
	var pivot_harpoon := inst.find_child("Pivot_Harpoon", true, false) as Node3D
	var muzzle_sock := inst.find_child("Muzzle_Socket", true, false) as Node3D
	var anim_player := _find_anim_player(inst)

	# Procedural VFX #1: Muzzle_Steam (compressed-air burst rings + blast plume + flash)
	var muzzle_parent: Node3D = muzzle_sock if muzzle_sock != null else pivot_barrel
	var muzzle_steam := Node3D.new()
	muzzle_steam.name = "Muzzle_Steam"
	muzzle_steam.visible = false
	var steam_rings: Array = []
	var steam_plumes: Array = []
	var steam_mats: Array = []
	var muzzle_light: OmniLight3D = null
	if muzzle_parent != null:
		muzzle_parent.add_child(muzzle_steam)
		if muzzle_sock == null:
			muzzle_steam.position = Vector3(0.0, 0.216, 0.747)
		for ri in range(3):
			var smat := StandardMaterial3D.new()
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			smat.albedo_color = Color(0.88, 0.97, 1.0, 0.72)
			smat.emission_enabled = true
			smat.emission = Color(0.62, 0.93, 1.0)
			smat.emission_energy_multiplier = 1.6
			smat.cull_mode = BaseMaterial3D.CULL_DISABLED
			steam_mats.append(smat)

			var rmi := MeshInstance3D.new()
			rmi.name = "SteamRing_%d" % ri
			var tor := TorusMesh.new()
			tor.inner_radius = 0.065 + 0.035 * float(ri)
			tor.outer_radius = 0.135 + 0.052 * float(ri)
			tor.rings = 28
			tor.ring_segments = 14
			rmi.mesh = tor
			rmi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			rmi.material_override = smat
			rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rmi.layers = lmask
			muzzle_steam.add_child(rmi)
			steam_rings.append(rmi)

		for pi in range(2):
			var pmat := StandardMaterial3D.new()
			pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			pmat.albedo_color = Color(0.90, 0.98, 1.0, 0.50)
			pmat.emission_enabled = true
			pmat.emission = Color(0.58, 0.92, 1.0)
			pmat.emission_energy_multiplier = 1.25
			steam_mats.append(pmat)

			var pmi := MeshInstance3D.new()
			pmi.name = "SteamPlume_%d" % pi
			var sph := SphereMesh.new()
			sph.radius = 0.13 + 0.05 * float(pi)
			sph.height = 0.26 + 0.10 * float(pi)
			sph.radial_segments = 16
			sph.rings = 10
			pmi.mesh = sph
			pmi.material_override = pmat
			pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pmi.layers = lmask
			muzzle_steam.add_child(pmi)
			steam_plumes.append(pmi)

		muzzle_light = OmniLight3D.new()
		muzzle_light.name = "Muzzle_BurstLight"
		muzzle_light.light_color = Color(0.45, 0.92, 1.0)
		muzzle_light.light_energy = 0.0
		muzzle_light.omni_range = 3.2
		muzzle_light.position = Vector3(0.0, 0.0, 0.20)
		muzzle_light.light_cull_mask = lmask
		muzzle_steam.add_child(muzzle_light)

	# Procedural VFX #2: Cyan_Flask_Glow (flush pressure-gauge sight ports on all 4 copper flasks + OmniLight3D)
	var cyan_glow := Node3D.new()
	cyan_glow.name = "Cyan_Flask_Glow"
	var flask_mat := StandardMaterial3D.new()
	flask_mat.albedo_color = Color(0.24, 0.90, 1.0)
	flask_mat.roughness = 0.14
	flask_mat.metallic = 0.10
	flask_mat.emission_enabled = true
	flask_mat.emission = Color(0.16, 0.88, 1.0)
	flask_mat.emission_energy_multiplier = 0.75
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.32, 0.24, 0.14)
	bezel_mat.metallic = 0.88
	bezel_mat.roughness = 0.36
	var cyan_light: OmniLight3D = null
	if pivot_pitch != null:
		pivot_pitch.add_child(cyan_glow)
		# Flush glowing pressure-indicator sight ports seated right on the 4 copper flask outer end-domes
		var port_specs := [
			[Vector3(-0.462, 0.315, -0.776), 0.056],
			[Vector3(0.462, 0.315, -0.776), 0.056],
			[Vector3(-0.474, 0.012, -0.788), 0.048],
			[Vector3(0.474, 0.012, -0.788), 0.048],
		]
		for ci in range(port_specs.size()):
			var ppos: Vector3 = port_specs[ci][0]
			var prad: float = port_specs[ci][1]

			var bzl := MeshInstance3D.new()
			bzl.name = "FlaskBezel_%d" % ci
			var bcyl := CylinderMesh.new()
			bcyl.top_radius = prad + 0.014
			bcyl.bottom_radius = prad + 0.018
			bcyl.height = 0.026
			bcyl.radial_segments = 20
			bzl.mesh = bcyl
			bzl.position = ppos
			bzl.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			bzl.material_override = bezel_mat
			bzl.layers = lmask
			cyan_glow.add_child(bzl)

			var gls := MeshInstance3D.new()
			gls.name = "FlaskPort_%d" % ci
			var gcyl := CylinderMesh.new()
			gcyl.top_radius = prad
			gcyl.bottom_radius = prad
			gcyl.height = 0.032
			gcyl.radial_segments = 20
			gls.mesh = gcyl
			gls.position = ppos
			gls.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			gls.material_override = flask_mat
			gls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gls.layers = lmask
			cyan_glow.add_child(gls)

		# Twin glowing cyan sight-glass strips seated along the upper-flask pressure bridge
		for side in [-1.0, 1.0]:
			var s_mi := MeshInstance3D.new()
			s_mi.name = "ManifoldTube_%s" % ("L" if side < 0.0 else "R")
			var scyl := CylinderMesh.new()
			scyl.top_radius = 0.020
			scyl.bottom_radius = 0.020
			scyl.height = 0.14
			scyl.radial_segments = 14
			s_mi.mesh = scyl
			s_mi.position = Vector3(side * 0.175, 0.175, -0.68)
			s_mi.rotation_degrees = Vector3(0.0, 0.0, 0.0)
			s_mi.material_override = flask_mat
			s_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			s_mi.layers = lmask
			cyan_glow.add_child(s_mi)

		cyan_light = OmniLight3D.new()
		cyan_light.name = "Cyan_Flask_Light"
		cyan_light.light_color = Color(0.20, 0.88, 1.0)
		cyan_light.light_energy = 0.42
		cyan_light.omni_range = 2.6
		cyan_light.position = Vector3(0.0, 0.24, -0.78)
		cyan_light.light_cull_mask = lmask
		cyan_glow.add_child(cyan_light)

	if add_collider:
		var body := StaticBody3D.new()
		body.name = "Collider"
		var shape_node := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.48 * scale_k
		cyl.height = maxf(aabb.size.y * scale_k, 0.20)
		shape_node.shape = cyl
		shape_node.position = Vector3(0.0, cyl.height * 0.5, 0.0)
		body.add_child(shape_node)
		root.add_child(body)

	var ctrl := GateGunController.new()
	ctrl.name = "GateGunController"
	ctrl.set_process(false)
	root.add_child(ctrl)

	var rig := {
		"root": root,
		"instance": inst,
		"base_pedestal": base_ped,
		"pivot_yaw": pivot_yaw,
		"pivot_pitch": pivot_pitch,
		"pivot_recoil_barrel": pivot_barrel,
		"pivot_harpoon": pivot_harpoon,
		"muzzle_socket": muzzle_sock,
		"anim_player": anim_player,
		"muzzle_steam": muzzle_steam,
		"steam_rings": steam_rings,
		"steam_plumes": steam_plumes,
		"steam_mats": steam_mats,
		"muzzle_light": muzzle_light,
		"cyan_flask_glow": cyan_glow,
		"flask_glow_mat": flask_mat,
		"cyan_light": cyan_light,
		"controller": ctrl,
		"aim_yaw": 0.0,
		"aim_pitch": 0.0,
	}
	ctrl.rig = rig
	return rig


static func set_gategun_aim(rig: Dictionary, yaw_rad: float, pitch_rad: float) -> void:
	if rig.is_empty():
		return
	var clamped_pitch := clampf(
		pitch_rad,
		deg_to_rad(GATEGUN_PITCH_MIN_DEG),
		deg_to_rad(GATEGUN_PITCH_MAX_DEG)
	)
	var ap: AnimationPlayer = rig.get("anim_player", null) as AnimationPlayer
	if ap != null and ap.is_playing() and ap.current_animation != "fire_shot":
		ap.stop()
	var py: Node3D = rig.get("pivot_yaw", null) as Node3D
	var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
	if py != null:
		py.rotation.y = yaw_rad
	if pp != null:
		# Barrel points +Z, so positive elevation (+pitch_rad UP) is negative rotation around +X
		pp.rotation.x = -clamped_pitch
	rig["aim_yaw"] = yaw_rad
	rig["aim_pitch"] = clamped_pitch


static func fire_gategun(rig: Dictionary, seek_sec: float = -1.0) -> void:
	if rig.is_empty():
		return
	var ap: AnimationPlayer = rig.get("anim_player", null) as AnimationPlayer
	if ap == null or not ap.has_animation("fire_shot"):
		return
	ap.stop()
	if seek_sec >= 0.0:
		ap.speed_scale = 0.0
		ap.play("fire_shot")
		ap.seek(seek_sec, true)
		ap.pause()
		var aim_p := float(rig.get("aim_pitch", 0.0))
		var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
		if pp != null and absf(aim_p) > 1e-4:
			pp.rotation.x += -aim_p
		update_gategun_vfx(rig, seek_sec)
	else:
		ap.speed_scale = 1.0
		ap.play("fire_shot")
		var ctrl := rig.get("controller", null) as GateGunController
		if ctrl != null:
			ctrl.trigger_fire()
		update_gategun_vfx(rig, 0.0)


static func update_gategun_vfx(rig: Dictionary, fire_t: float) -> void:
	GateGunController._update_vfx_static(rig, fire_t)


static func spawn_interactive_gategun_turret(
	parent: Node3D,
	pos: Vector3,
	yaw: float = 0.0,
	cfg: Dictionary = {}
) -> KPneumaticGateGunTurret:
	if parent == null:
		return null
	var turret := KPneumaticGateGunTurret.new()
	turret.position = pos
	turret.rotation.y = yaw
	parent.add_child(turret)
	var merged := cfg.duplicate(true)
	if not merged.has("projectile_parent"):
		merged["projectile_parent"] = parent
	turret.setup(merged)
	return turret


static func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


