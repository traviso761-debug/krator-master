extends Node3D
## Tiguantin Viejo V3 (the 16 m skylight & History Monks' winch camp) and V4 (lava tube `tube_lesser_06`,
## buried First Monastery archive `cav_monks_archive`, and Station 7 cloud-terrace cisterns/walls).
## Mounts KCavern Surface-Nets rock geometry (cavern.json + cavern.bin) with 100% volumetric colliders,
## bridges the HeightMapShape3D NAN hole with a solid stone rim & walkable spiral shaft stair,
## and builds ruins, chronicle racks, winches, lanterns, cisterns, and cloud-terrace masonry.

const KCavern := preload("res://krator/kcavern.gd")
const KBuild := preload("res://krator/kbuild.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const KTexWire := preload("res://krator/ktex_wire.gd")

const BASALT_TEX_RES := "res://data/biome-testbed/ehighlands/tiguantin/tex/stone.basalt.albedo.webp"

var stats: Dictionary = {
	"chunks": 0, "tris": 0, "shapes": 0,
	"lanterns": 0, "cells": 0, "racks": 0, "winches": 0, "cisterns": 0, "terraces": 0, "megaliths": 0,
	"built": false,
}
var skylight_pos := Vector3.ZERO
var skylight_r := 8.0
var vault_pos := Vector3.ZERO
var vault_floor_y := 0.0
var cavern: KCavern = null


func build(cavern_json_path: String, tig: Dictionary, mats_in: Dictionary, _repo_root: String, height_fn: Callable) -> void:
	if tig.is_empty():
		return
	var sky_t: Dictionary = tig.get("skylight", {})
	var vlt_t: Dictionary = tig.get("vault", {})
	if sky_t.is_empty() or vlt_t.is_empty():
		return

	var sx := float(sky_t.get("x", 140.0))
	var sz := float(sky_t.get("z", -152.0))
	var sy := float(height_fn.call(sx, sz))
	skylight_r = float(sky_t.get("r", 8.0))
	var srim := float(sky_t.get("rim", 3.0))
	skylight_pos = Vector3(sx, sy, sz)

	var vx := float(vlt_t.get("x", 110.0))
	var vz := float(vlt_t.get("z", -176.0))
	vault_floor_y = float(vlt_t.get("floor_y", sy - 33.0))
	vault_pos = Vector3(vx, vault_floor_y, vz)
	var datum_shift := float(tig.get("datum_shift_m", 235.83))

	# 1. KCavern (Surface-Nets basalt/tuff lava tube, vault, skylight well & volumetric collision)
	var basalt_tex: Texture2D = _load_webp_texture(BASALT_TEX_RES)
	cavern = KCavern.new()
	cavern.name = "Station7Cavern"
	add_child(cavern)
	var cav_ok := cavern.build_from_files(cavern_json_path, datum_shift, basalt_tex)
	if not cav_ok:
		return

	var works: Dictionary = cavern.doc.get("works", {}) as Dictionary
	var cone_top := float(works.get("cone_top", vault_floor_y + 7.8))
	var mats := _prepare_materials(mats_in, _repo_root)
	var B := KBuild.new()

	# 2. Rim collar bridging the HeightMapShape3D NAN square opening -> solid circular lip + safety rail
	_build_rim_collar(B, sx, sz, sy, skylight_r, srim, height_fn)

	# 3. Walkable spiral shaft stair down inside the 8 m skylight onto the breakdown cone -> vault floor
	_build_shaft_stair(B, sx, sz, sy, vault_floor_y, cone_top)

	# 4. Three History Monks' shear-leg rope-winches + expedition tents & cargo crates
	var winches: Array = works.get("winches", []) as Array
	_build_winch_camp(B, winches, sx, sz, sy, height_fn)

	# 5. Volumetric colliders for ruined First Monastery cells + 6 Chronicle Archive racks
	var cells: Array = works.get("cells", []) as Array
	_collide_cells(B, cells)
	var racks: Array = works.get("racks", []) as Array
	var leaf_xfs: Array = []
	var roll_xfs: Array = []
	_build_racks(B, racks, leaf_xfs, roll_xfs)

	# 6. Water basins inside the 4 contact-spring cisterns
	var cisterns: Array = works.get("cisterns", []) as Array
	_build_cistern_water(B, cisterns)

	# 6b. Partially excavated Ancient Megalith Stone Circle inside the buried First Monastery vault
	# Aligned to LEY-1 sightline az 176.1 deg -> Qoripata (openworld/LEY-LINES-SCOPE.md §1)
	var circle_cnt := 7
	KMegalith.draw_into({
		"id": "tv.megalith.monastery_circle",
		"formation": "circle",
		"sil": "wafer_caged",
		"count": circle_cnt,
		"radius": 8.5,
		"design_seed": 70717,
		"state": "buried",
		"glow": "cyan",
		"revered": false,
		"scale": 0.45,
		"x": vx - 22.0,
		"z": vz,
		"yaw": deg_to_rad(176.1),
	}, mats, self, func(_x: float, _z: float) -> float: return vault_floor_y, B, Vector3.ZERO)
	stats["megaliths"] = circle_cnt

	var built_node := B.commit(self, mats, "ArchiveWorks", true)
	built_node.name = "ArchiveWorks"

	# 7. Instanced masonry & vault artifacts (ashlar cell stones, leaves, rolls, lanterns, kerbs, terraces)
	var cell_stones: Array = works.get("cell_stones", []) as Array
	_add_box_multimesh(self, "CellMasonry", cell_stones, mats.get("ashlar"), Color(0.68, 0.64, 0.56))
	_add_xform_multimesh(self, "BrassLeaves", leaf_xfs, Vector3(0.035, 0.34, 0.42), mats.get("brass"))
	_add_xform_multimesh(self, "VellumRolls", roll_xfs, Vector3(0.42, 0.12, 0.12), mats.get("vellum"))

	var lamps: Array = works.get("lamps", []) as Array
	_build_lanterns(lamps, works.get("top_lamps", []) as Array, mats.get("flame"), sx, sz, vx, vz, sy, vault_floor_y)

	var kerbs: Array = works.get("kerbs", []) as Array
	_add_box_multimesh(self, "CisternKerbs", kerbs, mats.get("drystone"), Color(0.76, 0.72, 0.63))

	var t_blocks: Array = works.get("terrace_blocks", []) as Array
	_add_box_multimesh(self, "CloudTerraceWalls", t_blocks, mats.get("drystone"), Color(0.72, 0.68, 0.58))

	var cav_st: Dictionary = cavern.stats
	stats["chunks"] = int(cav_st.get("chunks", 0))
	stats["tris"] = int(cav_st.get("tris", 0)) + int(B.stats.get("tris", 0))
	stats["shapes"] = int(cav_st.get("shapes", 0)) + int(B.stats.get("shapes", 0))
	stats["lanterns"] = lamps.size()
	stats["cells"] = cells.size()
	stats["racks"] = racks.size()
	stats["winches"] = winches.size()
	stats["cisterns"] = cisterns.size()
	stats["terraces"] = t_blocks.size()
	stats["built"] = true


func update_env(sky_node: Node, cam: Camera3D) -> void:
	if cavern != null:
		cavern.update_lighting(sky_node, cam, skylight_pos.y)


func _load_webp_texture(res_path: String) -> Texture2D:
	var gpath := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(gpath):
		return null
	var img := Image.load_from_file(gpath)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _prepare_materials(mats_in: Dictionary, repo_root: String) -> Dictionary:
	var out: Dictionary = mats_in.duplicate()
	KMegalith.build_materials(repo_root, out)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.58, 0.34, 0.08)
	brass.metallic = 0.85
	brass.roughness = 0.34
	brass.emission_enabled = true
	brass.emission = Color(0.18, 0.10, 0.02)
	out["brass"] = brass

	var vellum := StandardMaterial3D.new()
	vellum.albedo_color = Color(0.72, 0.62, 0.42)
	vellum.roughness = 0.84
	out["vellum"] = vellum

	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color(0.42, 0.32, 0.16)
	rope.roughness = 0.92
	out["rope"] = rope

	var flame := StandardMaterial3D.new()
	flame.albedo_color = Color(0.75, 0.48, 0.14)
	flame.metallic = 0.65
	flame.roughness = 0.38
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.56, 0.16)
	flame.emission_energy_multiplier = 2.6
	out["flame"] = flame
	# texture wiring (tests/texture_wiring_audit.gd): parchment rolls on the tents kit's patched `hide`, winch ropes on `rope`
	KTexWire.put(out, "vellum", repo_root, "kits/tents/tex", "hide", Vector3(0.72, 0.62, 0.42), true, {"tile": Vector2(0.9, 0.9), "normal": 0.6})
	KTexWire.put(out, "rope", repo_root, "kits/tents/tex", "rope", Vector3(0.62, 0.50, 0.30), true, {"tile": Vector2(0.5, 0.5), "normal": 0.9})
	return out


func _build_rim_collar(B: KBuild, sx: float, sz: float, sy: float, sr: float, _srim: float, height_fn: Callable) -> void:
	var n_seg := 24
	# Invisible volumetric collision bridge spanning the 24 x 24 m square cutout corners (sr+9.8 = 17.8 m > 12*sqrt(2))
	var r_col_in := sr + 0.15
	var r_col_out := sr + 9.8
	var r_col_mid := (r_col_in + r_col_out) * 0.5
	var col_thick := r_col_out - r_col_in
	var entry_ang := PI   # west entry facing town & camp

	for k in range(n_seg):
		var ang := (float(k) + 0.5) / float(n_seg) * TAU
		var chord := 2.0 * r_col_mid * sin(PI / float(n_seg)) + 0.65
		var cx := sx + cos(ang) * r_col_mid
		var cz := sz + sin(ang) * r_col_mid
		var gy := float(height_fn.call(cx, cz))
		var bx := BoxShape3D.new()
		bx.size = Vector3(col_thick, 2.0, chord)
		B.add_shape(bx, Transform3D(Basis(Vector3.UP, -ang), Vector3(cx, gy - 1.0, cz)))

		# Visible ashlar lip & timber safety parapet tight around r = sr + 0.55 m (leave entry gap on west rim)
		var rx := sx + cos(ang) * (sr + 0.55)
		var rz := sz + sin(ang) * (sr + 0.55)
		var rgy := float(height_fn.call(rx, rz))
		var rim_top := lerpf(rgy, sy, 0.35)
		var rim_chord := 2.0 * (sr + 0.55) * sin(PI / float(n_seg)) + 0.18
		var da := absf(wrapf(ang - entry_ang, -PI, PI))
		if da > 0.28:
			B.box("drystone", Vector3(rx, rim_top + 0.16, rz), Vector3(0.55, 0.56, rim_chord), -ang, true)
			if k % 2 == 0:
				B.box("wood_beam", Vector3(rx, rim_top + 0.62, rz), Vector3(0.14, 0.72, 0.14), -ang, false)


func _build_shaft_stair(B: KBuild, sx: float, sz: float, sy: float, vf: float, cone_top: float) -> void:
	# Spiral steps hugging r = 6.7 m inside the r = 8.0 m skylight shaft wall
	var land_y := cone_top - 0.35
	var drop := maxf(sy - 0.15 - land_y, 8.0)
	var step_dy := 0.30
	var n_steps := maxi(16, int(ceil(drop / step_dy)))
	var actual_dy := drop / float(n_steps)
	var r_st := skylight_r - 1.35
	var a0 := PI
	var total_sweep := TAU * 1.18

	for i in range(n_steps):
		var t := float(i) / float(n_steps)
		var ang := a0 + total_sweep * t
		var ty := (sy - 0.15) - actual_dy * (float(i) + 0.5)
		var px := sx + cos(ang) * r_st
		var pz := sz + sin(ang) * r_st
		B.box("wood_beam", Vector3(px, ty - 0.12, pz), Vector3(2.1, 0.24, 1.15), -ang, true)
		B.box("wood_carved", Vector3(sx + cos(ang) * (r_st + 0.85), ty - 0.48, sz + sin(ang) * (r_st + 0.85)), Vector3(0.28, 0.55, 0.28), -ang, false)
		if i % 4 == 0:
			B.box("wood_beam", Vector3(sx + cos(ang) * (r_st - 0.92), ty + 0.45, sz + sin(ang) * (r_st - 0.92)), Vector3(0.11, 1.05, 0.11), -ang, false)

	# Bridge from bottom of shaft spiral across breakdown cone shoulder down to vault_floor_y
	var end_ang := a0 + total_sweep
	var bx := sx + cos(end_ang) * r_st
	var bz := sz + sin(end_ang) * r_st
	var vx := vault_pos.x
	var vz := vault_pos.z
	var to_vault := Vector2(vx - bx, vz - bz)
	var span := minf(22.0, maxf(to_vault.length() * 0.65, 10.0))
	var dir2 := to_vault.normalized()
	var ramp_dy := maxf(land_y - vf, 1.0)
	var n_ramp := maxi(6, int(ceil(ramp_dy / 0.30)))
	var r_dy := ramp_dy / float(n_ramp)
	var r_yaw := atan2(dir2.x, dir2.y)
	for k in range(n_ramp):
		var f := float(k + 1) / float(n_ramp)
		var tx := bx + dir2.x * (span * f)
		var tz := bz + dir2.y * (span * f)
		var ty := land_y - r_dy * float(k + 1)
		B.box("ashlar", Vector3(tx, ty - 0.18, tz), Vector3(2.4, 0.36, span / float(n_ramp) + 0.28), r_yaw, true)


func _build_winch_camp(B: KBuild, winches: Array, sx: float, sz: float, sy: float, height_fn: Callable) -> void:
	for w_v: Variant in winches:
		var w: Dictionary = w_v
		var c_ang := float(w.get("c", 1.0))
		var s_ang := float(w.get("s", 0.0))
		var foot_a: Array = w.get("foot", [sx + 11.2, sz]) as Array
		var apex_a: Array = w.get("apex", [sx + 6.4, sz]) as Array
		var top_y := float(w.get("top", sy + 6.8))
		var rope_to := float(w.get("ropeTo", vault_floor_y + 4.0))
		var fx := float(foot_a[0])
		var fz := float(foot_a[1])
		var apex := Vector3(float(apex_a[0]), top_y, float(apex_a[1]))
		var lat := Vector2(-s_ang, c_ang)

		for sd: float in [-1.6, 1.6]:
			var lx := fx + lat.x * sd
			var lz := fz + lat.y * sd
			var ly := float(height_fn.call(lx, lz)) - 0.35
			_beam_box(B, "wood_beam", Vector3(lx, ly, lz), apex, 0.24, true)

		var back_x := fx + c_ang * 6.5
		var back_z := fz + s_ang * 6.5
		var back_y := float(height_fn.call(back_x, back_z)) - 0.25
		_beam_box(B, "wood_beam", Vector3(back_x, back_y, back_z), apex, 0.14, false)

		var wd_x := fx + c_ang * 2.4
		var wd_z := fz + s_ang * 2.4
		var wd_y := float(height_fn.call(wd_x, wd_z))
		var wd_yaw := atan2(c_ang, s_ang)
		B.box("wood_carved", Vector3(wd_x, wd_y + 0.92, wd_z), Vector3(2.3, 0.38, 0.38), wd_yaw, true)
		for sd: float in [-1.05, 1.05]:
			B.box("wood_beam", Vector3(wd_x + lat.x * sd, wd_y + 0.45, wd_z + lat.y * sd), Vector3(0.22, 1.35, 0.22), wd_yaw, true)

		_beam_box(B, "rope", Vector3(wd_x, wd_y + 0.95, wd_z), apex, 0.055, false)
		_beam_box(B, "rope", Vector3(apex.x, rope_to, apex.z), apex, 0.055, false)

	# Pitched expedition canvas/thatch tents & crate stacks on the flat bench west of the skylight
	for t_off: Array in [[-18.5, -10.5, 0.35], [-21.0, 9.5, -0.25]]:
		var tx := sx + float(t_off[0])
		var tz := sz + float(t_off[1])
		var ty := float(height_fn.call(tx, tz))
		var tyaw := float(t_off[2])
		B.push(Transform3D(Basis(Vector3.UP, tyaw), Vector3(tx, ty, tz)))
		for pz_t: float in [-1.8, 1.8]:
			B.box("wood_beam", Vector3(0.0, 1.15, pz_t), Vector3(0.16, 2.5, 0.16), 0.0, false)
		B.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
		B.gable_roof("thatch", "wood_carved", 0.0, 0.0, 0.55, 4.0, 3.6, 1.85, 0.35, 0.14)
		B.pop()
		B.pop()
		var tbx := BoxShape3D.new()
		tbx.size = Vector3(3.6, 2.3, 4.0)
		B.add_shape(tbx, Transform3D(Basis(Vector3.UP, tyaw), Vector3(tx, ty + 1.15, tz)))
	for cr_off: Array in [[-15.2, 4.2, 0.9], [-14.0, 5.1, 0.7]]:
		var cx := sx + float(cr_off[0])
		var cz := sz + float(cr_off[1])
		var cy := float(height_fn.call(cx, cz))
		var cs := float(cr_off[2])
		B.box("wood_carved", Vector3(cx, cy + cs * 0.5, cz), Vector3(cs, cs, cs), 0.2, true)


func _collide_cells(B: KBuild, cells: Array) -> void:
	for c_v: Variant in cells:
		var c: Dictionary = c_v
		var cx := float(c.get("x", 0.0))
		var cy := float(c.get("y", vault_floor_y))
		var cz := float(c.get("z", 0.0))
		var hw := float(c.get("w", 7.0)) * 0.5
		var hd := float(c.get("d", 5.5)) * 0.5
		var door := int(c.get("door", 1))
		var bx := BoxShape3D.new()
		bx.size = Vector3(hw * 2.0, 1.4, 0.65)
		if door > 0:
			B.add_shape(bx, Transform3D(Basis.IDENTITY, Vector3(cx, cy + 0.7, cz + hd)))
		else:
			B.add_shape(bx, Transform3D(Basis.IDENTITY, Vector3(cx, cy + 0.7, cz - hd)))
		var side_bx := BoxShape3D.new()
		side_bx.size = Vector3(0.65, 1.4, hd * 2.0)
		B.add_shape(side_bx, Transform3D(Basis.IDENTITY, Vector3(cx - hw, cy + 0.7, cz)))
		B.add_shape(side_bx, Transform3D(Basis.IDENTITY, Vector3(cx + hw, cy + 0.7, cz)))


func _build_racks(B: KBuild, racks: Array, leaf_xfs: Array, roll_xfs: Array) -> void:
	for ri in range(racks.size()):
		var r: Dictionary = racks[ri]
		var rx := float(r.get("x", 0.0))
		var ry := float(r.get("y", vault_floor_y))
		var rz := float(r.get("z", 0.0))
		var side := int(r.get("side", 1))
		var yaw := PI if side > 0 else 0.0
		B.box("ashlar", Vector3(rx, ry + 1.15, rz), Vector3(3.4, 2.3, 0.8), yaw, true)
		for sh in range(3):
			var sy_sh := ry + 0.45 + float(sh) * 0.7
			for i in range(9):
				var u := -1.5 + float(i) * 0.37
				var x := rx + u
				var z := rz - float(side) * 0.25
				var h := ((ri * 131 + sh * 37 + i * 17) * 2654435761) & 255
				if h < 142:
					var lyaw := yaw + ((h & 31) / 31.0 - 0.5) * 0.3
					leaf_xfs.append(Transform3D(Basis(Vector3.UP, lyaw), Vector3(x, sy_sh + 0.17, z)))
				else:
					roll_xfs.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, sy_sh + 0.06, z)))


func _build_cistern_water(B: KBuild, cisterns: Array) -> void:
	for c_v: Variant in cisterns:
		var c: Dictionary = c_v
		var cx := float(c.get("x", 0.0))
		var cz := float(c.get("z", 0.0))
		var lvl := float(c.get("level", 2700.0))
		var hw := float(c.get("w", 4.2)) * 0.48
		var hd := float(c.get("d", 2.4)) * 0.48
		var ang := -float(c.get("a", 0.0))
		var ca := cos(ang)
		var sa := sin(ang)
		var corners: Array = []
		for uv: Array in [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]]:
			corners.append(Vector3(cx + ca * float(uv[0]) - sa * float(uv[1]), lvl, cz + sa * float(uv[0]) + ca * float(uv[1])))
		B.quad_uv("water", corners[0], corners[1], corners[2], corners[3], Vector3.UP)


func _build_lanterns(lamps: Array, top_lamps: Array, flame_mat: Material, sx: float, sz: float, vx: float, vz: float, sy: float, vf: float) -> void:
	var lxfs: Array = []
	for p_v: Variant in lamps:
		var p: Array = p_v
		lxfs.append(Transform3D(Basis.IDENTITY, Vector3(float(p[0]), float(p[1]), float(p[2]))))
	_add_xform_multimesh(self, "SurveyLanterns", lxfs, Vector3(0.32, 0.42, 0.32), flame_mat)

	# Six warm shadowless OmniLight3Ds illuminating 3D vault masonry, spiral stair, & chronicle racks
	var light_pts: Array[Vector3] = [
		Vector3(sx, sy - 9.0, sz),
		Vector3(sx, vf + 9.0, sz),
		Vector3(vx - 18.0, vf + 4.5, vz),
		Vector3(vx + 6.0, vf + 5.5, vz),
		Vector3(vx + 28.0, vf + 4.5, vz),
		Vector3(vx - 36.0, vf + 4.2, vz),
	]
	if light_pts.size() < 6 and not top_lamps.is_empty():
		var tl: Array = top_lamps[0]
		light_pts.append(Vector3(float(tl[0]), float(tl[1]), float(tl[2])))
	for i in range(light_pts.size()):
		var om := OmniLight3D.new()
		om.name = "VaultLanternLight_%d" % i
		om.position = light_pts[i]
		om.light_color = Color(1.0, 0.68, 0.34)
		om.light_energy = 3.2
		om.omni_range = 34.0
		om.omni_attenuation = 1.25
		om.shadow_enabled = false
		add_child(om)


func _beam_box(B: KBuild, key: String, a: Vector3, b: Vector3, thick: float, collide: bool) -> void:
	var d := b - a
	var length := d.length()
	if length < 0.05:
		return
	var dir := d / length
	var ref := Vector3.FORWARD if absf(dir.y) > 0.92 else Vector3.UP
	var right := ref.cross(dir).normalized()
	var up := dir.cross(right).normalized()
	var rot := Basis(right, dir, up)
	if collide:
		var bx := BoxShape3D.new()
		bx.size = Vector3(thick, length, thick)
		B.add_shape(bx, Transform3D(rot, (a + b) * 0.5))
	var old := B.xf()
	B.push(Transform3D(rot, (a + b) * 0.5))
	B.box(key, Vector3.ZERO, Vector3(thick, length, thick), 0.0, false)
	B.pop()
	var _unused := old


func _add_box_multimesh(parent: Node3D, node_name: String, recs: Array, mat: Variant, tint: Color) -> void:
	if recs.is_empty():
		return
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = bm
	mm.instance_count = recs.size()
	for i in range(recs.size()):
		var b: Array = recs[i]
		var basis := Basis(Vector3.UP, float(b[6])).scaled(Vector3(float(b[3]), float(b[4]), float(b[5])))
		mm.set_instance_transform(i, Transform3D(basis, Vector3(float(b[0]), float(b[1]), float(b[2]))))
		mm.set_instance_color(i, tint)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	if mat is Material:
		mmi.material_override = mat
	parent.add_child(mmi)


func _add_xform_multimesh(parent: Node3D, node_name: String, xfs: Array, size: Vector3, mat: Variant) -> void:
	if xfs.is_empty():
		return
	var bm := BoxMesh.new()
	bm.size = size
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bm
	mm.instance_count = xfs.size()
	for i in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	if mat is Material:
		mmi.material_override = mat
	parent.add_child(mmi)
