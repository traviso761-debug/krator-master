extends RefCounted
## SHARED LANDMARK GEOMETRY, PBR-SAFE FOLK RENDERER & SYNTHESIZED 3D AUDIO (2026-12-30).
## Used by Qiblai Concession (`godot/qiblai_concession/`), Brotherhood of the Two Horns HQ
## (`godot/two_horns/`), and House of the Rare Devisers HQ (`godot/rare_devisers/`).
## Guarantees:
##   - 100% volumetric Convex/Box/Cylinder colliders (`0` ConcavePolygonShape3D trimeshes)
##   - 100% PBR library materials via `SnMats` (`0` untextured opaque StandardMaterial3D)
##   - Smooth inclined `sol_hull` stair colliders so `CharacterBody3D` climbs every flight snag-free
##   - Canonical Krator script plaques (`0` English Label3D nodes; UNIV. 27-letter Gate-Capital block
##     relief strictly on Yuni Mission civic signage).


class KitAdapter extends RefCounted:
	var k: RefCounted = null

	func _init(sn_kit: RefCounted) -> void:
		k = sn_kit

	func bx(key: String, center: Vector3, size: Vector3, solid := false) -> void:
		var h := size * 0.5
		var x0 := center.x - h.x; var y0 := center.y - h.y; var z0 := center.z - h.z
		var x1 := center.x + h.x; var y1 := center.y + h.y; var z1 := center.z + h.z
		if solid:
			k.call("sb", key, x0, y0, z0, x1, y1, z1)
		else:
			k.call("bx", key, x0, y0, z0, x1, y1, z1)

	func cyl(key: String, center: Vector3, r: float, h: float, segs := 12, solid := false) -> void:
		var y0 := center.y - h * 0.5
		var y1 := center.y + h * 0.5
		var prof := PackedVector2Array([
			Vector2(0.0, y0), Vector2(r, y0), Vector2(r, y0),
			Vector2(r, y1), Vector2(r, y1), Vector2(0.0, y1),
		])
		k.call("lathe_at", key, Vector2(center.x, center.z), prof, maxi(segs, 6))
		if solid:
			k.call("sol_cyl", center, r, h)

	func cone_frustum(key: String, center: Vector3, r_bot: float, r_top: float, h: float, segs := 14, solid := false) -> void:
		var y0 := center.y - h * 0.5
		var y1 := center.y + h * 0.5
		var prof := PackedVector2Array([
			Vector2(0.0, y0), Vector2(r_bot, y0), Vector2(r_bot, y0),
			Vector2(r_top, y1), Vector2(r_top, y1), Vector2(0.0, y1),
		])
		k.call("lathe_at", key, Vector2(center.x, center.z), prof, maxi(segs, 6))
		if solid:
			k.call("sol_cyl", center, maxf(r_bot, r_top), h)

	func dome(key: String, base_center: Vector3, r_outer: float, r_oculus: float, h: float, segs := 20) -> void:
		var prof := PackedVector2Array()
		var rings := 7
		var r_in := maxf(0.25, r_outer - 0.45)
		var h_in := maxf(0.5, h - 0.42)
		for i in range(rings + 1):
			var t := float(i) / float(rings)
			var ang := t * PI * 0.5
			var rr := lerpf(r_outer, maxf(r_oculus + 0.35, 0.35), 1.0 - cos(ang))
			var yy := base_center.y + sin(ang) * h
			prof.append(Vector2(rr, yy))
		for i in range(rings, -1, -1):
			var t2 := float(i) / float(rings)
			var ang2 := t2 * PI * 0.5
			var rr2 := lerpf(r_in, maxf(r_oculus, 0.05), 1.0 - cos(ang2))
			var yy2 := base_center.y + sin(ang2) * h_in
			prof.append(Vector2(rr2, yy2))
		k.call("lathe_at", key, Vector2(base_center.x, base_center.z), prof, maxi(segs, 10))

	func stair_flight(key: String, p_start: Vector3, p_end: Vector3, width: float, risers: int) -> void:
		var dv := p_end - p_start
		var horiz := Vector2(dv.x, dv.z)
		var L := horiz.length()
		if L < 0.05 or risers < 1:
			return
		var dir2 := horiz / L
		var side2 := Vector2(-dir2.y, dir2.x) * (width * 0.5)
		var step_len := L / float(risers)
		var step_h := dv.y / float(risers)
		var along_x := absf(dir2.x) >= absf(dir2.y)
		for i in risers:
			var t := (float(i) + 0.5) / float(risers)
			var px := lerpf(p_start.x, p_end.x, t)
			var pz := lerpf(p_start.z, p_end.z, t)
			var top_y := p_start.y + step_h * float(i + 1)
			var tread_th := maxf(0.20, absf(step_h) + 0.08)
			var sz := Vector3(step_len + 0.05, tread_th, width) if along_x else Vector3(width, tread_th, step_len + 0.05)
			bx(key, Vector3(px, top_y - tread_th * 0.5, pz), sz, false)
		var p0_l := Vector3(p_start.x - side2.x, p_start.y, p_start.z - side2.y)
		var p0_r := Vector3(p_start.x + side2.x, p_start.y, p_start.z + side2.y)
		var p1_l := Vector3(p_end.x - side2.x,   p_end.y,   p_end.z - side2.y)
		var p1_r := Vector3(p_end.x + side2.x,   p_end.y,   p_end.z + side2.y)
		var drop := Vector3(0.0, -0.36, 0.0)
		k.call("sol_hull", PackedVector3Array([
			p0_l, p0_r, p1_r, p1_l,
			p0_l + drop, p0_r + drop, p1_r + drop, p1_l + drop,
		]))

	func wall(key: String, p0: Vector3, p1: Vector3, h: float, thick: float, ops: Array = []) -> void:
		var a2 := Vector2(p0.x, p0.z)
		var b2 := Vector2(p1.x, p1.z)
		var dv := b2 - a2
		var L := dv.length()
		if L < 0.01:
			return
		var d := dv / L
		var nn := Vector2(-d.y, d.x)
		var mid := (a2 + b2) * 0.5
		var a_off := a2 + nn * (thick * 0.5)
		var b_off := b2 + nn * (thick * 0.5)
		var at_pt := mid + nn * (thick + 4.0)
		var y0 := p0.y
		var y1 := p0.y + h
		var fixed_ops: Array = []
		var max_orders := 0
		for op_v: Variant in ops:
			var op: Dictionary = (op_v as Dictionary).duplicate()
			if op.has("u") and not op.has("s"):
				op["s"] = float(op["u"])
			var rel_y := float(op.get("y", 0.0))
			op["y"] = y0 + rel_y
			op["nosill"] = true
			if str(op.get("head", "flat")) == "point" and not op.has("rise"):
				op["rise"] = minf(0.45, float(op.get("w", 1.8)) * 0.28)
			max_orders = maxi(max_orders, int(op.get("orders", 0)))
			fixed_ops.append(op)
		var opt := {
			"at": at_pt,
			"back": true,
			"solid": true,
			"orders": mini(max_orders, 1),
			"od": minf(0.14, thick * 0.25),
			"os": 0.12,
		}
		k.call("wall", key, a_off, b_off, thick, y0, y1, fixed_ops, opt)
		var n3 := Vector3(nn.x, 0.0, nn.y)
		var p_a0 := Vector3(a_off.x, y1, a_off.y)
		var p_b0 := Vector3(b_off.x, y1, b_off.y)
		var p_b1 := p_b0 - n3 * thick
		var p_a1 := p_a0 - n3 * thick
		k.call("quad", key, p_a0, p_b0, p_b1, p_a1, Vector3.UP)

	## Gaudí parabolic arch rib (strictly for Yuni civic architecture) — continuous voussoir ring with solid pier bases.
	func parabolic_arch(key: String, trim_key: String, center: Vector3, span: float, rise: float, depth: float, along_x := true) -> void:
		var segs := 16
		var half := span * 0.5
		var arch_th := 0.58
		var prof := PackedVector2Array()
		for i in range(segs + 1):
			var u := -1.0 + 2.0 * float(i) / float(segs)
			prof.append(Vector2(u * half, rise * (1.0 - u * u)))
		for i in range(segs, -1, -1):
			var u2 := -1.0 + 2.0 * float(i) / float(segs)
			var inner_w := maxf(0.35, half - arch_th)
			var inner_h := maxf(0.45, rise - arch_th * 0.85)
			prof.append(Vector2(u2 * inner_w, maxf(0.0, inner_h * (1.0 - u2 * u2))))
		for i in range(segs):
			var p0 := prof[i]
			var p1 := prof[i + 1]
			var q1 := prof[2 * segs + 1 - (i + 1)]
			var q0 := prof[2 * segs + 1 - i]
			var hd := depth * 0.5
			if along_x:
				var a0 := center + Vector3(p0.x, p0.y,  hd)
				var b0 := center + Vector3(p1.x, p1.y,  hd)
				var c0 := center + Vector3(q1.x, q1.y,  hd)
				var d0 := center + Vector3(q0.x, q0.y,  hd)
				var a1 := center + Vector3(p0.x, p0.y, -hd)
				var b1 := center + Vector3(p1.x, p1.y, -hd)
				var c1 := center + Vector3(q1.x, q1.y, -hd)
				var d1 := center + Vector3(q0.x, q0.y, -hd)
				k.call("quad", key, d0, c0, b0, a0, Vector3(0, 0, 1))
				k.call("quad", key, a1, b1, c1, d1, Vector3(0, 0, -1))
				var n_out := Vector3(-(p1.y - p0.y), p1.x - p0.x, 0.0).normalized()
				var n_in := Vector3(q1.y - q0.y, -(q1.x - q0.x), 0.0).normalized()
				k.call("quad", key, a0, b0, b1, a1, n_out)
				k.call("quad", key, d1, c1, c0, d0, n_in)
			else:
				var a0z := center + Vector3( hd, p0.y, p0.x)
				var b0z := center + Vector3( hd, p1.y, p1.x)
				var c0z := center + Vector3( hd, q1.y, q1.x)
				var d0z := center + Vector3( hd, q0.y, q0.x)
				var a1z := center + Vector3(-hd, p0.y, p0.x)
				var b1z := center + Vector3(-hd, p1.y, p1.x)
				var c1z := center + Vector3(-hd, q1.y, q1.x)
				var d1z := center + Vector3(-hd, q0.y, q0.x)
				k.call("quad", key, a0z, b0z, c0z, d0z, Vector3(1, 0, 0))
				k.call("quad", key, d1z, c1z, b1z, a1z, Vector3(-1, 0, 0))
				var n_outz := Vector3(0.0, p1.x - p0.x, -(p1.y - p0.y)).normalized()
				var n_inz := Vector3(0.0, -(q1.x - q0.x), q1.y - q0.y).normalized()
				k.call("quad", key, a1z, b1z, b0z, a0z, n_outz)
				k.call("quad", key, d0z, c0z, c1z, d1z, n_inz)
		# Solid pier bases at both feet
		for sg: float in [-1.0, 1.0]:
			if along_x:
				bx(key, center + Vector3(sg * (half - arch_th * 0.5), 0.85, 0.0), Vector3(arch_th, 1.70, depth), true)
			else:
				bx(key, center + Vector3(0.0, 0.85, sg * (half - arch_th * 0.5)), Vector3(depth, 1.70, arch_th), true)
		# Keystone mosaic crest
		if along_x:
			bx(trim_key, Vector3(center.x, center.y + rise + 0.16, center.z), Vector3(0.78, 0.44, depth + 0.12), false)
		else:
			bx(trim_key, Vector3(center.x, center.y + rise + 0.16, center.z), Vector3(depth + 0.12, 0.44, 0.78), false)

	##Segmented circular/barrel tunnel vault along X or Z (used for Pre-Cataclysm Bore-to-Stair & Basalt Dark-Tube Mockup).
	func barrel_tunnel(wall_key: String, rib_key: String, p0: Vector3, length: float, radius: float, along_x := true, rib_step := 4.0) -> void:
		var arch_segs := 10
		for i in range(arch_segs):
			var a0 := PI * float(i) / float(arch_segs)
			var a1 := PI * float(i + 1) / float(arch_segs)
			var am := (a0 + a1) * 0.5
			var off_h := cos(am) * radius
			var off_y := sin(am) * radius
			var chord := 2.0 * radius * sin(PI / float(2 * arch_segs)) + 0.28
			if along_x:
				bx(wall_key, Vector3(p0.x + length * 0.5, p0.y + off_y, p0.z + off_h), Vector3(length, maxf(0.55, absf(sin(a1) - sin(a0)) * radius + 0.45), maxf(0.55, chord * 0.65)), true)
			else:
				bx(wall_key, Vector3(p0.x + off_h, p0.y + off_y, p0.z + length * 0.5), Vector3(maxf(0.55, chord * 0.65), maxf(0.55, absf(sin(a1) - sin(a0)) * radius + 0.45), length), true)
		var n_ribs := maxi(2, int(floor(length / rib_step)) + 1)
		for ri in range(n_ribs):
			var t := float(ri) / float(maxi(1, n_ribs - 1))
			for i in range(arch_segs):
				var am2 := PI * (float(i) + 0.5) / float(arch_segs)
				var oh := cos(am2) * (radius - 0.14)
				var oy := sin(am2) * (radius - 0.14)
				if along_x:
					bx(rib_key, Vector3(p0.x + t * length, p0.y + oy, p0.z + oh), Vector3(0.32, 0.34, 0.34), false)
				else:
					bx(rib_key, Vector3(p0.x + oh, p0.y + oy, p0.z + t * length), Vector3(0.34, 0.34, 0.32), false)

	## Canonical non-English script stele (Xanadui abugida / Qiblai Tocharian sound-grid relief).
	func script_stele(stone_key: String, inlay_key: String, base_pos: Vector3, along_x := true) -> void:
		bx(stone_key, base_pos + Vector3(0, 0.22, 0), Vector3(1.30, 0.44, 0.90) if along_x else Vector3(0.90, 0.44, 1.30), true)
		bx(stone_key, base_pos + Vector3(0, 1.38, 0), Vector3(0.98, 1.92, 0.34) if along_x else Vector3(0.34, 1.92, 0.98), true)
		for row in range(5):
			var ry := base_pos.y + 0.72 + float(row) * 0.28
			for col in range(4):
				var u := -0.30 + float(col) * 0.20
				var w_bar := 0.13 if (row + col) % 2 == 0 else 0.08
				if along_x:
					bx(inlay_key, Vector3(base_pos.x + u, ry, base_pos.z + 0.18), Vector3(w_bar, 0.05, 0.03), false)
					bx(inlay_key, Vector3(base_pos.x + u, ry, base_pos.z - 0.18), Vector3(w_bar, 0.05, 0.03), false)
				else:
					bx(inlay_key, Vector3(base_pos.x + 0.18, ry, base_pos.z + u), Vector3(0.03, 0.05, w_bar), false)
					bx(inlay_key, Vector3(base_pos.x - 0.18, ry, base_pos.z + u), Vector3(0.03, 0.05, w_bar), false)

	## Qiblai Kora gilt prayer-wheel row.
	func kora_wheel_row(frame_key: String, wheel_key: String, base_pos: Vector3, count: int, spacing: float, along_x := true) -> void:
		var span := float(maxi(1, count - 1)) * spacing + 0.8
		if along_x:
			bx(frame_key, base_pos + Vector3(0, 0.55, 0), Vector3(span, 0.12, 0.42), true)
			bx(frame_key, base_pos + Vector3(0, 1.55, 0), Vector3(span, 0.14, 0.46), false)
		else:
			bx(frame_key, base_pos + Vector3(0, 0.55, 0), Vector3(0.42, 0.12, span), true)
			bx(frame_key, base_pos + Vector3(0, 1.55, 0), Vector3(0.46, 0.14, span), false)
		for i in range(count):
			var off := (float(i) - float(count - 1) * 0.5) * spacing
			var wp := base_pos + (Vector3(off, 1.05, 0) if along_x else Vector3(0, 1.05, off))
			cyl(wheel_key, wp, 0.19, 0.72, 12, false)
			cyl(frame_key, wp, 0.035, 0.96, 8, false)

	## Gaudí wavy *trencadís* mosaic bench (strictly for Yuni civic courtyard).
	func trencadis_bench(base_key: String, mosaic_key: String, pos: Vector3, length: float, along_x := true) -> void:
		var segs := maxi(3, int(round(length / 1.2)))
		var ds := length / float(segs)
		for i in range(segs):
			var u := (float(i) + 0.5) * ds - length * 0.5
			var wave := sin(float(i) * 1.15) * 0.18
			var p := pos + (Vector3(u, 0, wave) if along_x else Vector3(wave, 0, u))
			bx(base_key, p + Vector3(0, 0.24, 0), Vector3(ds + 0.06, 0.48, 0.68) if along_x else Vector3(0.68, 0.48, ds + 0.06), true)
			bx(mosaic_key, p + Vector3(0, 0.49, 0), Vector3(ds + 0.04, 0.05, 0.70) if along_x else Vector3(0.70, 0.05, ds + 0.04), false)
			var bk_off := Vector3(0, 0.74, -0.26) if along_x else Vector3(-0.26, 0.74, 0)
			bx(mosaic_key, p + bk_off, Vector3(ds + 0.04, 0.46, 0.16) if along_x else Vector3(0.16, 0.46, ds + 0.04), false)

	## Sculpted Two-Horns Pack-Glyptodont (armored dome carapace, head, 4 pillar legs, Two-Horns tack pack).
	func pack_glyptodont(shell_key: String, hide_key: String, tack_key: String, base_pos: Vector3, facing_x := true) -> void:
		var sx := 2.45 if facing_x else 1.55
		var sz := 1.55 if facing_x else 2.45
		dome(shell_key, base_pos + Vector3(0, 0.52, 0), 1.05, 0.08, 1.05, 16)
		bx(tack_key, base_pos + Vector3(0, 1.48, 0), Vector3(1.10, 0.46, 1.38) if facing_x else Vector3(1.38, 0.46, 1.10), true)
		var hd_off := Vector3(1.28, 0.62, 0) if facing_x else Vector3(0, 0.62, 1.28)
		cyl(hide_key, base_pos + hd_off, 0.34, 0.52, 10, false)
		for lx: float in [-0.65, 0.65]:
			for lz: float in [-0.48, 0.48]:
				var lp := Vector3(lx, 0.28, lz) if facing_x else Vector3(lz, 0.28, lx)
				cyl(hide_key, base_pos + lp, 0.20, 0.56, 8, false)
		bx(shell_key, base_pos + Vector3(0, 0.75, 0), Vector3(sx, 1.4, sz) * 0.01, true)


class FolkRenderer extends Node3D:
	var sim: Node3D = null
	var host: Node3D = null
	var crowd: Node = null
	var mats: RefCounted = null
	var bodies_helper: GDScript = null
	var _st := {}
	var _puppets := {}
	var _crowd_pool := {}
	var _layers := 1 << 19
	var _sim_t := 0.0

	func setup(p_sim: Node3D, p_host: Node3D, p_mats: RefCounted, p_bodies: GDScript, p_crowd: Node = null) -> void:
		sim = p_sim
		host = p_host
		mats = p_mats
		bodies_helper = p_bodies
		crowd = p_crowd
		for c: Dictionary in (sim.get("citizens") as Array):
			var id := str(c["id"])
			_puppets[id] = _build_puppet(c)
			_st[id] = {"at": c["pos"], "yaw": float(c["yaw"]), "on": true, "sit": 0.0}

	func figure_root(id: String) -> Node3D:
		if _crowd_pool.has(id) and is_instance_valid(_crowd_pool[id]):
			return _crowd_pool[id] as Node3D
		return (_puppets.get(id, {}) as Dictionary).get("root", null) as Node3D

	func facing(eye: Vector3, fwd: Vector3) -> Dictionary:
		if sim == null:
			return {}
		var best := {}
		var best_score := 999.0
		var dir := fwd.normalized()
		for c_v: Variant in (sim.get("citizens") as Array):
			var c: Dictionary = c_v
			var id := str(c["id"])
			var s: Dictionary = _st.get(id, {})
			if not bool(s.get("on", false)):
				continue
			var chest: Vector3 = (s["at"] as Vector3) + Vector3(0.0, 1.25, 0.0)
			var dv := chest - eye
			var dist := dv.length()
			if dist < 0.25 or dist > 2.9:
				continue
			var dot := dir.dot(dv / dist)
			if dot < 0.78:
				continue
			var score := dist + (1.0 - dot) * 2.5
			if score < best_score:
				best_score = score
				var desc: Array = sim.call("describe", c) if sim.has_method("describe") else [str(c.get("person_name", id)), ""]
				best = {
					"id": id,
					"says": str(desc[0]),
					"body": str(desc[1]) if desc.size() > 1 else "",
				}
		return best

	func _m(key: String) -> Material:
		if mats != null:
			mats.set("who", "folk")
			var res: Variant = mats.call("mat", key)
			if res is Material:
				return res as Material
		return null

	func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = pos
		mi.rotation = rot
		mi.layers = _layers
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		parent.add_child(mi)
		return mi

	func _build_puppet(c: Dictionary) -> Dictionary:
		var style: Dictionary = bodies_helper.call("puppet_mats_for", c)
		var m_coat := _m(str(style.get("coat", "velv")))
		var m_trim := _m(str(style.get("trim", "gilt")))
		var m_skin := _m(str(style.get("skin", "ashd")))
		var m_boot := _m(str(style.get("boot", "blkc")))
		var m_metal := _m(str(style.get("metal", "brass")))
		var hat := str(style.get("hat", "turban"))
		var prop := str(style.get("prop", "none"))
		var h := float((int(c.get("i", 0)) * 733) % 1000) / 1000.0

		var root := Node3D.new()
		root.name = "Folk_" + str(c["id"])
		add_child(root)

		var body := Node3D.new()
		body.position.y = 0.86
		root.add_child(body)

		var cm_torso := CylinderMesh.new()
		cm_torso.top_radius = 0.178; cm_torso.bottom_radius = 0.155; cm_torso.height = 0.52; cm_torso.radial_segments = 12
		_part(body, cm_torso, m_coat, Vector3(0, 0.26, 0))

		var cm_mantle := CylinderMesh.new()
		cm_mantle.top_radius = 0.12; cm_mantle.bottom_radius = 0.205; cm_mantle.height = 0.16; cm_mantle.radial_segments = 12
		_part(body, cm_mantle, m_trim, Vector3(0, 0.48, 0))

		var cm_sash := CylinderMesh.new()
		cm_sash.top_radius = 0.164; cm_sash.bottom_radius = 0.168; cm_sash.height = 0.10; cm_sash.radial_segments = 12
		_part(body, cm_sash, m_trim, Vector3(0, 0.03, 0))

		var skirt_n := Node3D.new()
		skirt_n.position = Vector3(0, 0.02, 0)
		body.add_child(skirt_n)
		var cm_skirt := CylinderMesh.new()
		cm_skirt.top_radius = 0.158; cm_skirt.bottom_radius = 0.228; cm_skirt.height = 0.48; cm_skirt.radial_segments = 14
		_part(skirt_n, cm_skirt, m_coat, Vector3(0, -0.22, 0))

		var cm_neck := CylinderMesh.new(); cm_neck.top_radius = 0.055; cm_neck.bottom_radius = 0.068; cm_neck.height = 0.11; cm_neck.radial_segments = 10
		_part(body, cm_neck, m_skin, Vector3(0, 0.58, 0))
		var sm_head := CapsuleMesh.new(); sm_head.radius = 0.105; sm_head.height = 0.24; sm_head.radial_segments = 12; sm_head.rings = 6
		_part(body, sm_head, m_skin, Vector3(0, 0.72, 0.01))

		if hat == "turban" or hat == "cork":
			var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.138; cm_t.bottom_radius = 0.146; cm_t.height = 0.12; cm_t.radial_segments = 12
			_part(body, cm_t, m_trim if hat == "turban" else m_coat, Vector3(0, 0.82, 0))
			if hat == "cork":
				var cm_br := CylinderMesh.new(); cm_br.top_radius = 0.21; cm_br.bottom_radius = 0.22; cm_br.height = 0.025; cm_br.radial_segments = 14
				_part(body, cm_br, m_trim, Vector3(0, 0.78, 0))
		elif hat == "horns":
			var cm_h := CylinderMesh.new(); cm_h.top_radius = 0.118; cm_h.bottom_radius = 0.132; cm_h.height = 0.13; cm_h.radial_segments = 12
			_part(body, cm_h, m_boot, Vector3(0, 0.83, 0))
			for sx: float in [-1.0, 1.0]:
				var hm := CylinderMesh.new(); hm.top_radius = 0.014; hm.bottom_radius = 0.032; hm.height = 0.20; hm.radial_segments = 8
				_part(body, hm, m_metal, Vector3(sx * 0.13, 0.90, 0.0), Vector3(0, 0, -sx * 0.45))
		elif hat == "goggles":
			var cm_g := CylinderMesh.new(); cm_g.top_radius = 0.122; cm_g.bottom_radius = 0.126; cm_g.height = 0.08; cm_g.radial_segments = 12
			_part(body, cm_g, m_metal, Vector3(0, 0.81, 0))

		var leg_l := Node3D.new(); leg_l.position = Vector3(-0.095, 0.80, 0); root.add_child(leg_l)
		var leg_r := Node3D.new(); leg_r.position = Vector3( 0.095, 0.80, 0); root.add_child(leg_r)
		var knee_l := Node3D.new(); knee_l.position = Vector3(0, -0.38, 0); leg_l.add_child(knee_l)
		var knee_r := Node3D.new(); knee_r.position = Vector3(0, -0.38, 0); leg_r.add_child(knee_r)
		var cm_th := CylinderMesh.new(); cm_th.top_radius = 0.068; cm_th.bottom_radius = 0.054; cm_th.height = 0.39; cm_th.radial_segments = 10
		var cm_sh := CylinderMesh.new(); cm_sh.top_radius = 0.054; cm_sh.bottom_radius = 0.044; cm_sh.height = 0.42; cm_sh.radial_segments = 10
		var sm_ft := CapsuleMesh.new(); sm_ft.radius = 0.046; sm_ft.height = 0.16; sm_ft.radial_segments = 8
		_part(leg_l, cm_th, m_coat, Vector3(0, -0.19, 0))
		_part(leg_r, cm_th, m_coat, Vector3(0, -0.19, 0))
		_part(knee_l, cm_sh, m_boot, Vector3(0, -0.21, 0))
		_part(knee_r, cm_sh, m_boot, Vector3(0, -0.21, 0))
		_part(knee_l, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))
		_part(knee_r, sm_ft, m_boot, Vector3(0, -0.39, 0.04), Vector3(PI * 0.5, 0, 0))

		var arm_l := Node3D.new(); arm_l.position = Vector3(-0.195, 0.47, 0); body.add_child(arm_l)
		var arm_r := Node3D.new(); arm_r.position = Vector3( 0.195, 0.47, 0); body.add_child(arm_r)
		var sm_sh := SphereMesh.new(); sm_sh.radius = 0.058; sm_sh.height = 0.12; sm_sh.radial_segments = 8; sm_sh.rings = 4
		var cm_arm := CylinderMesh.new(); cm_arm.top_radius = 0.046; cm_arm.bottom_radius = 0.036; cm_arm.height = 0.50; cm_arm.radial_segments = 10
		var sm_hand := SphereMesh.new(); sm_hand.radius = 0.040; sm_hand.height = 0.08; sm_hand.radial_segments = 8; sm_hand.rings = 4
		_part(arm_l, sm_sh, m_trim, Vector3.ZERO)
		_part(arm_r, sm_sh, m_trim, Vector3.ZERO)
		_part(arm_l, cm_arm, m_coat, Vector3(0, -0.24, 0))
		_part(arm_r, cm_arm, m_coat, Vector3(0, -0.24, 0))
		_part(arm_l, sm_hand, m_skin, Vector3(0, -0.50, 0))
		_part(arm_r, sm_hand, m_skin, Vector3(0, -0.50, 0))

		var prop_n := Node3D.new(); arm_r.add_child(prop_n)
		if prop == "staff" or prop == "spear" or prop == "gauge":
			var cm_st := CylinderMesh.new(); cm_st.top_radius = 0.020; cm_st.bottom_radius = 0.020; cm_st.height = 1.56; cm_st.radial_segments = 8
			_part(prop_n, cm_st, m_metal, Vector3(0, -0.10, 0.10))
		elif prop == "ledger":
			var bm_tb := BoxMesh.new(); bm_tb.size = Vector3(0.18, 0.24, 0.035)
			_part(prop_n, bm_tb, m_trim, Vector3(0, -0.46, 0.10), Vector3(-0.5, 0, 0))
		elif prop == "wrench":
			var cm_wr := CylinderMesh.new(); cm_wr.top_radius = 0.024; cm_wr.bottom_radius = 0.020; cm_wr.height = 0.44; cm_wr.radial_segments = 8
			_part(prop_n, cm_wr, m_metal, Vector3(0, -0.48, 0.10), Vector3(0.7, 0, 0))

		return {
			"root": root, "body": body, "skirt": skirt_n, "prop": prop_n,
			"leg_l": leg_l, "leg_r": leg_r, "knee_l": knee_l, "knee_r": knee_r,
			"arm_l": arm_l, "arm_r": arm_r, "phase": h * TAU,
		}

	func draw(dt: float, viewer: Vector3, _vis_zones: Dictionary = {}) -> void:
		if sim == null:
			return
		_sim_t += dt
		var use_crowd := crowd != null and bool(bodies_helper.call("pieces_present"))
		var npcs: Array = (crowd.get("npcs") as Array) if use_crowd else []
		var bound_slots := {}
		var cits: Array = sim.get("citizens")

		for ci in cits.size():
			var c: Dictionary = cits[ci]
			var id := str(c["id"])
			var cp: Dictionary = sim.call("citizen_pos", id)
			var at: Vector3 = cp["at"]
			var yaw := float(cp["yaw"])
			var moving := bool(cp["moving"])
			var sitting := (not moving) and (cp.has("seat") or (str(c.get("seat_id", "")) != "" and bool(c.get("seated", false))))

			var s: Dictionary = _st[id]
			s["at"] = at
			s["yaw"] = yaw
			s["on"] = at.distance_to(viewer) < 135.0
			s["sit"] = lerpf(float(s["sit"]), 1.0 if sitting else 0.0, minf(1.0, dt * 8.0))
			var sit_k := float(s["sit"])

			var mpfb_bound := false
			if use_crowd and bool(s["on"]) and ci < npcs.size():
				var act_spec: Dictionary = bodies_helper.call("build_crowd_actor", c, at, yaw, sitting, _sim_t)
				var e: Dictionary = npcs[ci]
				e["exact_y"] = true
				e["world_pos"] = act_spec["pos"]
				e["yaw"] = yaw
				e["moving"] = moving
				if moving:
					e["move_clip"] = "walk"
				else:
					e["idle_clip"] = str(act_spec["clip"])
				bound_slots[ci] = true
				var act_node: Variant = e.get("actor")
				if act_node is Node3D:
					_crowd_pool[id] = act_node
					mpfb_bound = true

			var p: Dictionary = _puppets[id]
			var root: Node3D = p["root"]
			root.visible = bool(s["on"]) and not mpfb_bound
			root.position = at
			root.rotation.y = yaw
			if not root.visible:
				continue

			var body: Node3D = p["body"]
			var skirt_n: Node3D = p["skirt"]
			var prop_n: Node3D = p["prop"]
			var leg_l: Node3D = p["leg_l"]; var leg_r: Node3D = p["leg_r"]
			var knee_l: Node3D = p["knee_l"]; var knee_r: Node3D = p["knee_r"]
			var arm_l: Node3D = p["arm_l"]; var arm_r: Node3D = p["arm_r"]
			prop_n.visible = (sit_k < 0.35)

			if moving:
				p["phase"] = float(p["phase"]) + dt * 7.0
				var sw := sin(float(p["phase"])) * 0.38
				body.position.z = 0.0
				skirt_n.rotation.x = 0.0; skirt_n.scale.y = 1.0
				leg_l.position.y = 0.80; leg_r.position.y = 0.80
				leg_l.position.z = 0.0; leg_r.position.z = 0.0
				leg_l.rotation.x = sw; leg_r.rotation.x = -sw
				knee_l.rotation.x = maxf(0.0, -sw * 0.65)
				knee_r.rotation.x = maxf(0.0,  sw * 0.65)
				arm_l.rotation.x = -sw * 0.65; arm_r.rotation.x = sw * 0.65
				body.position.y = 0.86 + absf(sin(float(p["phase"]))) * 0.028
			else:
				p["phase"] = float(p["phase"]) + dt * 1.4
				var idle := sin(float(p["phase"])) * 0.045
				body.position.y = lerpf(0.86, 0.62, sit_k)
				body.position.z = lerpf(0.0, 0.04, sit_k)
				skirt_n.rotation.x = lerpf(0.0, -1.42, sit_k)
				skirt_n.scale.y = lerpf(1.0, 0.56, sit_k)
				leg_l.position.y = lerpf(0.80, 0.56, sit_k)
				leg_r.position.y = lerpf(0.80, 0.56, sit_k)
				leg_l.rotation.x = lerpf(0.0, -1.50, sit_k)
				leg_r.rotation.x = lerpf(0.0, -1.50, sit_k)
				knee_l.rotation.x = lerpf(0.0,  1.50, sit_k)
				knee_r.rotation.x = lerpf(0.0,  1.50, sit_k)
				arm_l.rotation.x = lerpf(idle, -0.56, sit_k)
				arm_r.rotation.x = lerpf(-idle, -0.56, sit_k)

		if use_crowd and crowd.has_method("step_external_pool"):
			crowd.call("step_external_pool", dt, viewer, bound_slots)


class SynthAudio extends Node:
	const RATE := 22050
	var _cache := {}
	var _pool: Array[AudioStreamPlayer3D] = []
	var _idx := 0

	func _ready() -> void:
		for _i in 8:
			var p := AudioStreamPlayer3D.new()
			p.max_distance = 75.0
			p.unit_size = 6.5
			add_child(p)
			_pool.append(p)

	func play(kind: String, pos: Vector3, vol := 1.0) -> void:
		if _pool.is_empty() or DisplayServer.get_name() == "headless":
			return
		var stream := _get_wav(kind)
		var p := _pool[_idx % _pool.size()]
		_idx += 1
		p.stop()
		p.stream = stream
		p.global_position = pos
		p.volume_db = linear_to_db(clampf(vol, 0.05, 1.4))
		p.play()

	func _get_wav(kind: String) -> AudioStreamWAV:
		if _cache.has(kind):
			return _cache[kind] as AudioStreamWAV
		var dur := 1.2
		if kind in ["horn", "gong", "bell"]:
			dur = 1.8
		var n := int(dur * RATE)
		var data := PackedByteArray()
		data.resize(n * 2)
		var seed_v: int = kind.hash() & 0x7fffffff
		for i in n:
			var t := float(i) / float(RATE)
			seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
			var noise := (float(seed_v % 2000) / 1000.0) - 1.0
			var s := 0.0
			match kind:
				"bell":
					s = (0.48 * sin(TAU * 784.0 * t) + 0.28 * sin(TAU * 1572.0 * t) + 0.14 * sin(TAU * 2350.0 * t)) * exp(-t * 2.8)
				"gong":
					s = (0.52 * sin(TAU * 196.0 * t) + 0.30 * sin(TAU * 294.5 * t) + 0.18 * sin(TAU * 468.0 * t)) * exp(-t * 2.1)
				"horn":
					s = (0.50 * sin(TAU * 130.8 * t) + 0.34 * sin(TAU * 196.0 * t) + 0.20 * sin(TAU * 261.6 * t)) * sin(PI * minf(t / dur, 1.0))
				"coin", "chute":
					s = (0.44 * sin(TAU * 2480.0 * t) + 0.26 * sin(TAU * 3720.0 * t)) * exp(-t * 5.8)
				"arc":
					s = (0.35 * sin(TAU * 120.0 * t) + 0.30 * sin(TAU * 240.0 * t) + 0.22 * noise) * exp(-t * 2.4)
				"valve", "steam":
					s = 0.32 * sin(TAU * 175.0 * t) * exp(-t * 16.0) + 0.32 * noise * sin(PI * minf(t / dur, 1.0))
				"gate", "stone":
					s = (0.58 * sin(TAU * 62.0 * t) + 0.26 * noise) * exp(-t * 4.2)
				_:
					s = (0.36 * sin(TAU * 340.0 * t) + 0.16 * noise) * exp(-t * 3.0)
			var iv := clampi(int(s * 24000.0), -32767, 32767)
			data[i * 2] = iv & 0xff
			data[i * 2 + 1] = (iv >> 8) & 0xff
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = RATE
		wav.stereo = false
		wav.data = data
		_cache[kind] = wav
		return wav
