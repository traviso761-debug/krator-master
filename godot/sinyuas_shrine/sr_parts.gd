extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, NAUTICAL, BOTANICAL & LITURGICAL PROPS FOR SINYUAS-RILZ (2026-12-30).
## Zero plain boxes: curving totora reed-beds, marsh willows, sculptural multi-petal blue-lotus
## blossoms, swimming koi carp, painted 1/2/3/4-ring indigo channel buoys (ZERO English in 3D!),
## reed-canopied lotus-punt ferry, rotating submerged Wave-Wheel prayer drums, Stern Capstan &
## Helm-Pin, Reed Wind-Organ Choir Pipes, Damsel of the Rills niche, vertical mat-weaving looms,
## dye & wax-lantern vats, Triple-Gold Scales, Azure Dream lotus-mortar hearth & Lantern Spire!
## INVARIANT: kit.cyl() is ALWAYS vertical Y-axis; horizontal/curved bundles use kit.tube() or oriented meshes!


static func _make_mat(col: Color, rough := 0.55, metal := 0.0, emit := Color.BLACK, emit_e := 0.0, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit_e > 0.001:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m


static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, lmask := 1, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(mi)
	return mi


## Sculpted Curving Shoreline Totora Reed Clump with Cattail Plumes (organic bent tubes, ZERO boxy bushes!)
static func reed_clump(k: RefCounted, pos: Vector3, scale_k := 1.0, seed_i := 0, count := 11) -> void:
	var s := seed_i * 73 + 19
	for i in count:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := float(i) * TAU / float(count) + float(s % 100) * 0.004
		var r_off := (0.14 + float((s >> 8) % 100) * 0.007) * scale_k
		var h := (2.2 + float((s >> 14) % 100) * 0.022) * scale_k
		var lean := (0.35 + float((s >> 20) % 100) * 0.006) * scale_k
		var base := pos + Vector3(cos(a) * r_off, 0.0, sin(a) * r_off)
		var mid := base + Vector3(cos(a) * lean * 0.35, h * 0.56, sin(a) * lean * 0.35)
		var tip := base + Vector3(cos(a) * lean, h, sin(a) * lean)
		var key := "sr.reed.green" if (i % 3 != 0) else "sr.reed.dry"
		k.call("tube", key, PackedVector3Array([base, mid, tip]), [0.048 * scale_k, 0.032 * scale_k, 0.014 * scale_k], 6, true)
		if i % 3 == 1:
			var p0 := mid.lerp(tip, 0.55)
			var p1 := mid.lerp(tip, 0.85)
			k.call("tube", "sr.reed.plume", PackedVector3Array([p0, (p0 + p1) * 0.5, p1]), [0.032 * scale_k, 0.056 * scale_k, 0.030 * scale_k], 7, true)


## Sculpted Lakeside Marsh Willow (flared trunk + graceful arching weeping boughs + layered canopy!)
static func marsh_willow(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	var tprof: Array[Vector2] = [
		Vector2(0.42 * scale_k, 0.0), Vector2(0.28 * scale_k, 0.48 * scale_k),
		Vector2(0.21 * scale_k, 1.35 * scale_k), Vector2(0.24 * scale_k, 2.25 * scale_k),
		Vector2(0.14 * scale_k, 2.65 * scale_k),
	]
	k.call("lathe_at", "sr.bark", Vector2(pos.x, pos.z), tprof, 12, pos.y)
	k.call("cyl", "sr.bark", pos + Vector3(0, 1.15 * scale_k, 0), 0.21 * scale_k, 2.2 * scale_k, 8, true)
	# Layered weeping emerald willow crown domes
	for d: Array in [
		[Vector3(0.0, 3.25, 0.0), 1.85, 1.55],
		[Vector3(1.15, 2.75, 0.45), 1.30, 1.35],
		[Vector3(-1.10, 2.80, -0.40), 1.35, 1.30],
		[Vector3(0.35, 2.70, -1.10), 1.25, 1.30],
		[Vector3(-0.40, 2.72, 1.05), 1.25, 1.28],
		[Vector3(0.0, 4.10, 0.0), 1.10, 0.95],
	]:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r := float(d[1]) * scale_k
		var h := float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.45, 0.0), Vector2(r * 0.95, h * 0.16), Vector2(r * 1.0, h * 0.46),
			Vector2(r * 0.80, h * 0.78), Vector2(r * 0.34, h * 0.96), Vector2(0.05 * scale_k, h),
		]
		k.call("lathe_at", "sr.willow", Vector2(pos.x + off.x, pos.z + off.z), prof, 12, pos.y + off.y - h * 0.42)
	# Draping willow tendril curtains descending softly around the crown
	for wi in 8:
		var a := float(wi) * TAU / 8.0 + 0.25
		var rr := 1.45 * scale_k
		var top_p := pos + Vector3(cos(a) * rr, 2.85 * scale_k, sin(a) * rr)
		var mid_p := pos + Vector3(cos(a) * (rr + 0.22 * scale_k), 2.05 * scale_k, sin(a) * (rr + 0.22 * scale_k))
		var bot_p := pos + Vector3(cos(a) * (rr + 0.14 * scale_k), 1.25 * scale_k, sin(a) * (rr + 0.14 * scale_k))
		k.call("tube", "sr.reed.green", PackedVector3Array([top_p, mid_p, bot_p]), [0.055 * scale_k, 0.042 * scale_k, 0.018 * scale_k], 6, true)


## Sculpted Floating Blue-Lotus Pads & Glowing Cobalt-Indigo Lotus Blossoms!
static func lotus_cluster(k: RefCounted, center: Vector3, count := 6, spread := 2.4, seed_i := 0) -> void:
	var s := seed_i * 97 + 11
	for i in count:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := float(i) * TAU / float(maxi(count, 1)) + float(s % 100) * 0.008
		var dist := (0.28 + float((s >> 9) % 100) * 0.0072) * spread
		var p := Vector3(center.x + cos(a) * dist, center.y + 0.025 + float(i % 4) * 0.009, center.z + sin(a) * dist)
		var pr := 0.26 + float((s >> 15) % 100) * 0.0018
		# Scalloped emerald lily pad (staggered y -> ZERO coplanar!)
		var pad_p: Array[Vector2] = [Vector2(pr, 0.0), Vector2(pr, 0.026), Vector2(pr * 0.85, 0.032)]
		k.call("lathe_at", "sr.lotus.pad", Vector2(p.x, p.z), pad_p, 12, p.y)
		if i % 2 == 0:
			# Multi-tier sculptural cobalt-indigo Blue Lotus cup + golden center!
			var bp := p + Vector3(0.0, 0.03, 0.0)
			var cup: Array[Vector2] = [
				Vector2(0.03, 0.0), Vector2(0.11, 0.04), Vector2(0.21, 0.14),
				Vector2(0.18, 0.22), Vector2(0.11, 0.16), Vector2(0.05, 0.11),
			]
			k.call("lathe_at", "sr.lotus.blue", Vector2(bp.x, bp.z), cup, 10, bp.y)
			var core: Array[Vector2] = [Vector2(0.02, 0.0), Vector2(0.06, 0.07), Vector2(0.02, 0.12)]
			k.call("lathe_at", "sr.gilt", Vector2(bp.x, bp.z), core, 8, bp.y + 0.06)


## Sleek Sculpted Swimming lotus_koi_carp beneath clear turquoise water!
static func koi_fish(k: RefCounted, pos: Vector3, yaw := 0.0, is_gold := true) -> void:
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var pts := PackedVector3Array([
		pos - fwd * 0.34 + side * 0.04,
		pos - fwd * 0.16,
		pos + fwd * 0.04 - side * 0.02,
		pos + fwd * 0.24,
	])
	var mat := "sr.koi.gold" if is_gold else "sr.koi.white"
	k.call("tube", mat, pts, [0.016, 0.052, 0.088, 0.042], 8, true)


## Floating Lashed-Reed Channel Marker Buoy with 1, 2, 3, or 4 Painted Indigo Rings (ZERO English in 3D!)
static func channel_buoy(k: RefCounted, z: Node3D, pos: Vector3, rings: int, lmask := 1) -> Node3D:
	# Buoyant lashed reed cone float at waterline
	var bprof: Array[Vector2] = [
		Vector2(0.42, -0.35), Vector2(0.56, 0.02), Vector2(0.50, 0.34),
		Vector2(0.32, 0.56), Vector2(0.18, 0.72),
	]
	k.call("lathe_at", "sr.reed.gold", Vector2(pos.x, pos.z), bprof, 14, pos.y)
	# Vertical cedar mast carrying 1..4 distinct indigo Xanadu berth-knot rings!
	k.call("cyl", "sr.cedar", pos + Vector3(0.0, 1.55, 0.0), 0.09, 2.25, 10, false)
	for ri in clampi(rings, 1, 4):
		var ry := pos.y + 0.92 + float(ri) * 0.28
		var rprof: Array[Vector2] = [Vector2(0.11, 0.0), Vector2(0.24, 0.05), Vector2(0.24, 0.14), Vector2(0.11, 0.19)]
		k.call("lathe_at", "sr.lacq.ind", Vector2(pos.x, pos.z), rprof, 12, ry)
	# Oiled amber beacon lantern hanging from curved cross-arm
	var arm_p := PackedVector3Array([
		pos + Vector3(0.0, 2.48, 0.0),
		pos + Vector3(0.28, 2.62, 0.0),
		pos + Vector3(0.52, 2.52, 0.0),
	])
	k.call("tube", "sr.cedar", arm_p, [0.055, 0.045, 0.036], 8, true)
	var lan := hanging_wax_lantern(k, z, pos + Vector3(0.52, 2.20, 0.0), rings == 4, lmask)
	return lan


## Carved Cedar Berth Reed-Ring Summon Bell Stand (1..4 indigo rings matching berth!)
static func berth_bell_stand(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, rings: int, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "BerthBell_%d" % rings
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	var m_cedar := _make_mat(Color(0.48, 0.28, 0.16), 0.72)
	var m_ind := _make_mat(Color(0.12, 0.26, 0.56), 0.42)
	var m_brz := _make_mat(Color(0.74, 0.56, 0.24), 0.34, 0.80)
	var m_reed := _make_mat(Color(0.82, 0.68, 0.36), 0.82)
	# Twin carved posts + crossbeam + thatched mini-hood
	for sx: float in [-0.58, 0.58]:
		var pm := CylinderMesh.new(); pm.top_radius = 0.075; pm.bottom_radius = 0.095; pm.height = 2.35; pm.radial_segments = 10
		_add_mesh(root, pm, m_cedar, Vector3(sx, 1.18, 0.0), Vector3.ZERO, lmask)
		for ri in clampi(rings, 1, 4):
			var rm := CylinderMesh.new(); rm.top_radius = 0.115; rm.bottom_radius = 0.115; rm.height = 0.09; rm.radial_segments = 10
			_add_mesh(root, rm, m_ind, Vector3(sx, 0.55 + float(ri) * 0.20, 0.0), Vector3.ZERO, lmask)
	var bm := BoxMesh.new(); bm.size = Vector3(1.56, 0.14, 0.18)
	_add_mesh(root, bm, m_cedar, Vector3(0.0, 2.32, 0.0), Vector3.ZERO, lmask)
	var hood := BoxMesh.new(); hood.size = Vector3(1.76, 0.12, 0.72)
	_add_mesh(root, hood, m_reed, Vector3(0.0, 2.48, 0.0), Vector3.ZERO, lmask)
	# Suspended flared bronze temple bell
	var bell_m := CylinderMesh.new(); bell_m.top_radius = 0.14; bell_m.bottom_radius = 0.28; bell_m.height = 0.54; bell_m.radial_segments = 16
	_add_mesh(root, bell_m, m_brz, Vector3(0.0, 1.80, 0.0), Vector3.ZERO, lmask)
	var clp := SphereMesh.new(); clp.radius = 0.07; clp.height = 0.14
	_add_mesh(root, clp, m_brz, Vector3(0.0, 1.48, 0.0), Vector3.ZERO, lmask)
	# Solid post collider
	k.call("bx", "sr.cedar", pos + Vector3(0.0, 0.09, 0.0), Vector3(1.36, 0.18, 0.44), true)
	return root


## Iconic Reed-Canopied Lotus-Punt Ferry (jj_kulam_lotus_punt) moored at the landing!
static func lotus_punt_ferry(k: RefCounted, z: Node3D, pos: Vector3, yaw := 0.0, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "LotusPuntFerry"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	var m_hull := _make_mat(Color(0.32, 0.21, 0.13), 0.70)
	var m_reed := _make_mat(Color(0.84, 0.69, 0.36), 0.80)
	var m_teal := _make_mat(Color(0.12, 0.48, 0.56), 0.42)
	var m_ind := _make_mat(Color(0.14, 0.26, 0.58), 0.72)
	var m_glow := _make_mat(Color(1.0, 0.78, 0.32), 0.35, 0.0, Color(1.0, 0.68, 0.22), 2.4)
	# Curved tapered cedar-and-reed dugout hull (6.4 m long x 1.7 m beam)
	for si in 5:
		var zf := -2.4 + float(si) * 1.2
		var taper := 1.0 - pow(absf(zf) / 3.3, 1.8)
		var bm := BoxMesh.new(); bm.size = Vector3(1.65 * taper, 0.42, 1.26)
		_add_mesh(root, bm, m_hull, Vector3(0.0, 0.18 + (1.0 - taper) * 0.28, zf), Vector3.ZERO, lmask)
		# Lashed reed flotation gunwales along port & starboard sides
		for sx: float in [-1.0, 1.0]:
			var gm := CylinderMesh.new(); gm.top_radius = 0.14 * taper + 0.06; gm.bottom_radius = 0.14 * taper + 0.06; gm.height = 1.28; gm.radial_segments = 10
			_add_mesh(root, gm, m_reed, Vector3(sx * (0.82 * taper + 0.06), 0.38 + (1.0 - taper) * 0.26, zf), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Upturned graceful reed prow & stern horns
	for end_z: float in [-1.0, 1.0]:
		var prow := CylinderMesh.new(); prow.top_radius = 0.06; prow.bottom_radius = 0.20; prow.height = 1.25; prow.radial_segments = 10
		_add_mesh(root, prow, m_reed, Vector3(0.0, 0.72, end_z * 3.15), Vector3(end_z * 0.58, 0.0, 0.0), lmask)
	# Arched woven-reed shade canopy midships
	for ci in 7:
		var a := -PI * 0.44 + PI * 0.88 * float(ci) / 6.0
		var sl := BoxMesh.new(); sl.size = Vector3(0.42, 0.08, 2.55)
		_add_mesh(root, sl, m_reed if ci % 2 == 0 else m_teal, Vector3(sin(a) * 0.82, 0.65 + cos(a) * 0.92, -0.1), Vector3(0.0, 0.0, -a), lmask)
	# Cushioned passenger thwart + bamboo poling oar + prow lantern!
	var seat := BoxMesh.new(); seat.size = Vector3(1.25, 0.14, 0.52)
	_add_mesh(root, seat, m_ind, Vector3(0.0, 0.46, 0.2), Vector3.ZERO, lmask)
	var pole := CylinderMesh.new(); pole.top_radius = 0.028; pole.bottom_radius = 0.032; pole.height = 4.2; pole.radial_segments = 8
	_add_mesh(root, pole, m_reed, Vector3(0.48, 0.85, -1.35), Vector3(1.18, 0.18, 0.0), lmask)
	var lan := SphereMesh.new(); lan.radius = 0.14; lan.height = 0.28
	_add_mesh(root, lan, m_glow, Vector3(0.0, 1.30, 3.35), Vector3.ZERO, lmask, false)
	return root


## Dark Indigo Grēṭ-Āil Night-Fishermonk Skiff moored inside Azure Hermit Cove
static func azure_skiff(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var pts := PackedVector3Array([
		pos - fwd * 2.4 + Vector3(0, 0.48, 0),
		pos - fwd * 1.4 + Vector3(0, 0.20, 0),
		pos + Vector3(0, 0.14, 0),
		pos + fwd * 1.4 + Vector3(0, 0.20, 0),
		pos + fwd * 2.4 + Vector3(0, 0.52, 0),
	])
	k.call("tube", "sr.cedar.pitch", pts, [0.10, 0.46, 0.56, 0.46, 0.10], 10, true)
	# Indigo gunwale lashings + thwart plank + hooded prow lantern post
	for sx: float in [-1.0, 1.0]:
		var gpts := PackedVector3Array([
			pos - fwd * 1.9 + side * (sx * 0.24) + Vector3(0, 0.46, 0),
			pos + side * (sx * 0.52) + Vector3(0, 0.42, 0),
			pos + fwd * 1.9 + side * (sx * 0.24) + Vector3(0, 0.46, 0),
		])
		k.call("tube", "sr.lacq.ind", gpts, [0.05, 0.07, 0.05], 8, true)
	k.call("cyl", "sr.cedar", pos + fwd * 1.7 + Vector3(0, 0.72, 0), 0.04, 0.95, 8, false)
	k.call("lathe_at", "sr.glow.indigo", Vector2((pos + fwd * 1.7).x, (pos + fwd * 1.7).z),
		[Vector2(0.05, 0.0), Vector2(0.13, 0.10), Vector2(0.11, 0.24), Vector2(0.04, 0.28)], 10, pos.y + 1.15)


## Hanging Oiled Beeswax Lantern OR Hooded Azure Dream Night-Fishing Lamp
static func hanging_wax_lantern(k: RefCounted, z: Node3D, pos: Vector3, indigo := false, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	z.add_child(root)
	var m_cap := _make_mat(Color(0.16, 0.26, 0.48) if indigo else Color(0.76, 0.58, 0.24), 0.36, 0.65)
	var m_gl := _make_mat(
		Color(0.32, 0.66, 1.0) if indigo else Color(1.0, 0.76, 0.30), 0.28, 0.0,
		Color(0.24, 0.58, 1.0) if indigo else Color(1.0, 0.68, 0.22), 2.5 if indigo else 2.8
	)
	var cord := CylinderMesh.new(); cord.top_radius = 0.015; cord.bottom_radius = 0.015; cord.height = 0.44; cord.radial_segments = 6
	_add_mesh(root, cord, m_cap, Vector3(0.0, 0.34, 0.0), Vector3.ZERO, lmask, false)
	var hood := CylinderMesh.new(); hood.top_radius = 0.06; hood.bottom_radius = 0.28 if indigo else 0.22; hood.height = 0.18; hood.radial_segments = 12
	_add_mesh(root, hood, m_cap, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, lmask, false)
	var globe := CylinderMesh.new(); globe.top_radius = 0.14; globe.bottom_radius = 0.11; globe.height = 0.30; globe.radial_segments = 12
	_add_mesh(root, globe, m_gl, Vector3(0.0, -0.08, 0.0), Vector3.ZERO, lmask, false)
	var foot := CylinderMesh.new(); foot.top_radius = 0.13; foot.bottom_radius = 0.04; foot.height = 0.10; foot.radial_segments = 12
	_add_mesh(root, foot, m_cap, Vector3(0.0, -0.26, 0.0), Vector3.ZERO, lmask, false)
	return root


## Floating Night-Vigil Candle-Lotus Raft (Berth D Sa'arḍē Nocturnal Vigil!)
static func candle_lotus_raft(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	var root := Node3D.new()
	root.position = pos
	z.add_child(root)
	var m_raft := _make_mat(Color(0.76, 0.62, 0.32), 0.82)
	var m_petal := _make_mat(Color(0.24, 0.50, 0.96), 0.48, 0.0, Color(0.20, 0.46, 0.95), 0.70)
	var m_flame := _make_mat(Color(1.0, 0.76, 0.28), 0.20, 0.0, Color(1.0, 0.60, 0.12), 4.2)
	var disc := CylinderMesh.new(); disc.top_radius = 0.34; disc.bottom_radius = 0.38; disc.height = 0.09; disc.radial_segments = 12
	_add_mesh(root, disc, m_raft, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, lmask, false)
	var cup := CylinderMesh.new(); cup.top_radius = 0.24; cup.bottom_radius = 0.12; cup.height = 0.16; cup.radial_segments = 10
	_add_mesh(root, cup, m_petal, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, lmask, false)
	var wax := CylinderMesh.new(); wax.top_radius = 0.055; wax.bottom_radius = 0.062; wax.height = 0.18; wax.radial_segments = 8
	_add_mesh(root, wax, _make_mat(Color(0.95, 0.88, 0.68), 0.65), Vector3(0.0, 0.20, 0.0), Vector3.ZERO, lmask, false)
	var fl := SphereMesh.new(); fl.radius = 0.065; fl.height = 0.18; fl.radial_segments = 8; fl.rings = 4
	var fl_mi := _add_mesh(root, fl, m_flame, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, lmask, false)
	return {"root": root, "flame": fl_mi, "flame_mat": m_flame}


## Rotating Submerged Twin Wave-Wheel Prayer Drum (xanadu_common_wave_wheel) — spins around X axle!
static func wave_wheel_drum(z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var wheel := Node3D.new()
	wheel.name = "WaveWheelDrum"
	wheel.position = pos
	z.add_child(wheel)
	var m_cedar := _make_mat(Color(0.46, 0.26, 0.14), 0.72)
	var m_teal := _make_mat(Color(0.12, 0.54, 0.62), 0.38, 0.15)
	var m_cop := _make_mat(Color(0.84, 0.48, 0.24), 0.36, 0.82)
	var m_gilt := _make_mat(Color(0.92, 0.74, 0.28), 0.30, 0.86)
	# Horizontal axle along X (rotated 90 deg around Z!)
	var ax := CylinderMesh.new(); ax.top_radius = 0.11; ax.bottom_radius = 0.11; ax.height = 2.05; ax.radial_segments = 12
	_add_mesh(wheel, ax, m_cedar, Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.5), lmask)
	# Central lacquered-teal & hammered-copper prayer drum barrel
	var drm := CylinderMesh.new(); drm.top_radius = 0.56; drm.bottom_radius = 0.56; drm.height = 1.25; drm.radial_segments = 16
	_add_mesh(wheel, drm, m_teal, Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.5), lmask)
	for sx: float in [-0.46, 0.0, 0.46]:
		var band := CylinderMesh.new(); band.top_radius = 0.60; band.bottom_radius = 0.60; band.height = 0.14; band.radial_segments = 16
		_add_mesh(wheel, band, m_cop if sx != 0.0 else m_gilt, Vector3(sx, 0.0, 0.0), Vector3(0.0, 0.0, PI * 0.5), lmask)
	# 8 Radial cedar & teal water-paddles dipping straight down into Lake Erehwon!
	for pi in 8:
		var a := float(pi) * TAU / 8.0
		var py := cos(a) * 0.96
		var pz := sin(a) * 0.96
		var pad := BoxMesh.new(); pad.size = Vector3(1.52, 0.58, 0.09)
		_add_mesh(wheel, pad, m_cedar, Vector3(0.0, py, pz), Vector3(a, 0.0, 0.0), lmask)
		var rim := BoxMesh.new(); rim.size = Vector3(1.56, 0.10, 0.11)
		_add_mesh(wheel, rim, m_gilt, Vector3(0.0, cos(a) * 1.22, sin(a) * 1.22), Vector3(a, 0.0, 0.0), lmask)
	return wheel


## Pole-Wardens' Stern Steering Capstan, Carved Helm-Pin (prop:shrine_helm_pin) & Departure Bell Arch!
static func steering_capstan_helm(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	# Solid octagonal cedar base plinth
	k.call("cyl", "sr.cedar.pitch", pos + Vector3(0.0, 0.14, 0.0), 0.92, 0.28, 12, true)
	k.call("cyl", "sr.bronze", pos + Vector3(0.0, 0.32, 0.0), 0.72, 0.10, 16, false)
	# Rotating capstan drum & 6 angled spoke bars
	var capstan := Node3D.new()
	capstan.name = "SteeringCapstan"
	capstan.position = pos + Vector3(0.0, 0.36, 0.0)
	z.add_child(capstan)
	var m_cedar := _make_mat(Color(0.54, 0.32, 0.18), 0.64)
	var m_brz := _make_mat(Color(0.80, 0.60, 0.26), 0.34, 0.82)
	var m_teal := _make_mat(Color(0.14, 0.56, 0.64), 0.38)
	var m_gilt := _make_mat(Color(0.95, 0.78, 0.28), 0.26, 0.88, Color(0.95, 0.72, 0.22), 0.35)
	var drum := CylinderMesh.new(); drum.top_radius = 0.44; drum.bottom_radius = 0.52; drum.height = 0.92; drum.radial_segments = 16
	_add_mesh(capstan, drum, m_cedar, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, lmask)
	var head := CylinderMesh.new(); head.top_radius = 0.56; head.bottom_radius = 0.48; head.height = 0.26; head.radial_segments = 16
	_add_mesh(capstan, head, m_teal, Vector3(0.0, 1.02, 0.0), Vector3.ZERO, lmask)
	for si in 6:
		var a := float(si) * TAU / 6.0
		var bar := CylinderMesh.new(); bar.top_radius = 0.042; bar.bottom_radius = 0.048; bar.height = 1.05; bar.radial_segments = 8
		_add_mesh(capstan, bar, m_cedar, Vector3(sin(a) * 0.78, 1.02, cos(a) * 0.78), Vector3(PI * 0.5, a, 0.0), lmask)
		var knob := SphereMesh.new(); knob.radius = 0.068; knob.height = 0.14
		_add_mesh(capstan, knob, m_brz, Vector3(sin(a) * 1.30, 1.02, cos(a) * 1.30), Vector3.ZERO, lmask)
	# Iconic removable gilt-topped Helm-Pin locked straight through the capstan crown!
	var pin_m := CylinderMesh.new(); pin_m.top_radius = 0.055; pin_m.bottom_radius = 0.065; pin_m.height = 0.52; pin_m.radial_segments = 12
	var pin_n := _add_mesh(capstan, pin_m, m_gilt, Vector3(0.0, 1.34, 0.0), Vector3.ZERO, lmask)
	var orb := SphereMesh.new(); orb.radius = 0.12; orb.height = 0.24
	_add_mesh(capstan, orb, m_gilt, Vector3(0.0, 1.62, 0.0), Vector3.ZERO, lmask)
	# Overhead Departure Bell timber portal & heavy bronze departure bell
	for sx: float in [-1.65, 1.65]:
		k.call("cyl", "sr.cedar", pos + Vector3(sx, 1.85, -1.65), 0.13, 3.70, 10, true)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 3.68, -1.65), Vector3(3.85, 0.26, 0.34), false)
	k.call("bx", "sr.lacq.teal", pos + Vector3(0.0, 3.92, -1.65), Vector3(4.15, 0.16, 0.52), false)
	var bell := Node3D.new()
	bell.name = "DepartureBell"
	bell.position = pos + Vector3(0.0, 3.55, -1.65)
	z.add_child(bell)
	var bcone := CylinderMesh.new(); bcone.top_radius = 0.18; bcone.bottom_radius = 0.42; bcone.height = 0.72; bcone.radial_segments = 18
	_add_mesh(bell, bcone, m_brz, Vector3(0.0, -0.42, 0.0), Vector3.ZERO, lmask)
	var btrim := CylinderMesh.new(); btrim.top_radius = 0.44; btrim.bottom_radius = 0.44; btrim.height = 0.08; btrim.radial_segments = 18
	_add_mesh(bell, btrim, m_gilt, Vector3(0.0, -0.76, 0.0), Vector3.ZERO, lmask)
	return {"capstan": capstan, "helm_pin": pin_n, "bell": bell}


## Towering Ranked Reed Wind-Organ Choir Pipes & Twin Leather Bellows (+4.3 m Choir Loft!)
static func wind_organ_pipes(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	# Carved cedar wind-chest plinth
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.55, 0.0), Vector3(4.80, 1.10, 1.15), true)
	k.call("bx", "sr.lacq.teal",  pos + Vector3(0.0, 1.14, 0.0), Vector3(4.96, 0.12, 1.24), false)
	# 15 graduated golden reed organ pipes in symmetric V-wing cathedral rank!
	var glow_mat := _make_mat(Color(0.95, 0.78, 0.34), 0.36, 0.20, Color(0.98, 0.74, 0.24), 0.15)
	var glow_nodes: Array[MeshInstance3D] = []
	for pi in 15:
		var u := (float(pi) - 7.0) / 7.0
		var px := pos.x + u * 2.15
		var ph := 2.30 - absf(u) * 0.75 + (0.20 if pi % 2 == 0 else 0.0)   # tallest top stays under the loft canopy
		var pr := 0.105 - absf(u) * 0.025
		k.call("cyl", "sr.reed.gold" if pi % 2 == 0 else "sr.brass", Vector3(px, pos.y + 1.18 + ph * 0.5, pos.z), pr, ph, 10, false)
		# Resonator mouth ring near top of each reed pipe
		var rm := CylinderMesh.new(); rm.top_radius = pr + 0.018; rm.bottom_radius = pr + 0.018; rm.height = 0.14; rm.radial_segments = 10
		glow_nodes.append(_add_mesh(z, rm, glow_mat, Vector3(px, pos.y + 1.18 + ph - 0.18, pos.z), Vector3.ZERO, lmask, false))
	# Horizontal indigo-lashed tie-rail holding the pipe rank
	k.call("rod", "sr.lash.ind", pos + Vector3(-2.30, 2.55, 0.12), pos + Vector3(2.30, 2.55, 0.12), 0.055, 0.055, 8, true)
	# Twin hand-pumped leather-and-cedar choir bellows flanking the wind-chest
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sr.cedar", pos + Vector3(sx * 1.45, 0.36, 0.92), Vector3(0.95, 0.24, 0.72), true)
		k.call("bx", "sr.broc.crim", pos + Vector3(sx * 1.45, 0.58, 0.92), Vector3(0.84, 0.26, 0.62), false)
		k.call("rod", "sr.cedar", pos + Vector3(sx * 1.45, 0.72, 0.92), pos + Vector3(sx * 1.45, 1.05, 1.48), 0.04, 0.035, 8, true)
	return {"glow_mat": glow_mat, "pipes": glow_nodes}


## Floating Damsel of the Rills Sanctuary Niche (lacquered-teal & gilt arch + sculpted river-deity figure!)
static func damsel_rills_niche(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "DamselRillsNiche"
	root.position = pos
	z.add_child(root)
	# Carved cedar & teal lotus pedestal
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.45, 0.0), Vector3(2.80, 0.90, 1.45), true)
	k.call("bx", "sr.lacq.teal",  pos + Vector3(0.0, 0.94, 0.0), Vector3(2.96, 0.12, 1.56), false)
	# Curved parabolic gilt-and-teal shrine halo arch behind the figure
	k.call("parabolic_rib", "sr.lacq.teal", "sr.gilt", pos.z - 0.32, pos.y + 0.95, 1.25, 2.85, 0.15, 0.10, 14)
	# Sculpted celadon & gilt Damsel of the Rills holding an overflowing turquoise water-urn
	var m_cel := _make_mat(Color(0.56, 0.84, 0.80), 0.34, 0.14)
	var m_gilt := _make_mat(Color(0.95, 0.77, 0.28), 0.26, 0.88)
	var m_water := _make_mat(Color(0.16, 0.82, 0.92), 0.16, 0.0, Color(0.12, 0.78, 0.90), 1.75)
	var lotus_b := CylinderMesh.new(); lotus_b.top_radius = 0.52; lotus_b.bottom_radius = 0.62; lotus_b.height = 0.18; lotus_b.radial_segments = 16
	_add_mesh(root, lotus_b, m_gilt, Vector3(0.0, 1.08, 0.0), Vector3.ZERO, lmask)
	var robe := CylinderMesh.new(); robe.top_radius = 0.20; robe.bottom_radius = 0.44; robe.height = 1.18; robe.radial_segments = 16
	_add_mesh(root, robe, m_cel, Vector3(0.0, 1.70, 0.0), Vector3.ZERO, lmask)
	var sash := CylinderMesh.new(); sash.top_radius = 0.28; sash.bottom_radius = 0.35; sash.height = 0.22; sash.radial_segments = 14
	_add_mesh(root, sash, m_gilt, Vector3(0.0, 1.82, 0.0), Vector3.ZERO, lmask)
	var shld := SphereMesh.new(); shld.radius = 0.24; shld.height = 0.34; shld.radial_segments = 12
	_add_mesh(root, shld, m_cel, Vector3(0.0, 2.32, 0.0), Vector3.ZERO, lmask)
	for sx: float in [-1.0, 1.0]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.065; arm.bottom_radius = 0.055; arm.height = 0.54; arm.radial_segments = 8
		_add_mesh(root, arm, m_cel, Vector3(sx * 0.24, 2.08, 0.16), Vector3(0.75, 0.0, sx * 0.34), lmask)
	var head := SphereMesh.new(); head.radius = 0.15; head.height = 0.32; head.radial_segments = 12
	_add_mesh(root, head, m_gilt, Vector3(0.0, 2.60, 0.0), Vector3.ZERO, lmask)
	var crown := CylinderMesh.new(); crown.top_radius = 0.06; crown.bottom_radius = 0.18; crown.height = 0.30; crown.radial_segments = 12
	_add_mesh(root, crown, m_gilt, Vector3(0.0, 2.84, 0.0), Vector3.ZERO, lmask)
	var halo := TorusMesh.new(); halo.inner_radius = 0.34; halo.outer_radius = 0.42; halo.rings = 18; halo.ring_segments = 8
	_add_mesh(root, halo, m_gilt, Vector3(0.0, 2.62, -0.14), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Overflowing turquoise water-urn cradled in front
	var urn := SphereMesh.new(); urn.radius = 0.20; urn.height = 0.28; urn.radial_segments = 12
	_add_mesh(root, urn, m_gilt, Vector3(0.0, 1.98, 0.30), Vector3.ZERO, lmask)
	var stream := CylinderMesh.new(); stream.top_radius = 0.06; stream.bottom_radius = 0.16; stream.height = 0.88; stream.radial_segments = 10
	_add_mesh(root, stream, m_water, Vector3(0.0, 1.50, 0.38), Vector3(0.14, 0.0, 0.0), lmask, false)
	return root


## Sacramental Honey or Milk Altar beside the Lake-Water Reflection Well!
static func honey_milk_altar(k: RefCounted, pos: Vector3, is_milk := false) -> void:
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.44, 0.0), Vector3(1.48, 0.88, 0.88), true)
	k.call("bx", "sr.lacq.teal" if is_milk else "sr.band", pos + Vector3(0.0, 0.91, 0.0), Vector3(1.56, 0.08, 0.94), false)
	var jar_mat := "sr.milk" if is_milk else "sr.honey"
	var jprof: Array[Vector2] = [
		Vector2(0.14, 0.0), Vector2(0.24, 0.18), Vector2(0.22, 0.38),
		Vector2(0.12, 0.50), Vector2(0.15, 0.58),
	]
	k.call("lathe_at", jar_mat, Vector2(pos.x, pos.z), jprof, 14, pos.y + 0.95)
	for sx: float in [-0.46, 0.46]:
		var cprof: Array[Vector2] = [Vector2(0.05, 0.0), Vector2(0.09, 0.12), Vector2(0.10, 0.18)]
		k.call("lathe_at", "sr.brass" if not is_milk else "sr.celadon", Vector2(pos.x + sx, pos.z + 0.14), cprof, 10, pos.y + 0.95)


## Tall Vertical Mat-Weaving Loom stretched with Checkerboard Ochre-and-Indigo Reed Cloth, Warp Cords, Loom Weights & Weaver Stool!
static func vertical_mat_loom(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var along_x := absf(cos(yaw)) > 0.7
	# Refined timber uprights with slim notched feet & diagonal bracing
	for sx: float in [-1.15, 1.15]:
		var p_b := pos + side * sx
		k.call("cyl", "sr.timber", p_b + Vector3(0.0, 1.48, 0.0), 0.068, 2.96, 8, true)
		var fsz := Vector3(0.20, 0.14, 0.88) if along_x else Vector3(0.88, 0.14, 0.20)
		k.call("bx", "sr.cedar.carv", p_b + Vector3(0.0, 0.07, 0.0), fsz, true)
		k.call("rod", "sr.cedar", p_b + fwd * 0.34 + Vector3(0.0, 0.12, 0.0), p_b + Vector3(0.0, 0.56, 0.0), 0.036, 0.036, 6, true)
		k.call("rod", "sr.cedar", p_b - fwd * 0.34 + Vector3(0.0, 0.12, 0.0), p_b + Vector3(0.0, 0.56, 0.0), 0.036, 0.036, 6, true)
	k.call("rod", "sr.cedar", pos - side * 1.32 + Vector3(0, 2.75, 0), pos + side * 1.32 + Vector3(0, 2.75, 0), 0.070, 0.070, 8, true)
	k.call("rod", "sr.cedar", pos - side * 1.32 + Vector3(0, 0.54, 0), pos + side * 1.32 + Vector3(0, 0.54, 0), 0.065, 0.065, 8, true)
	# Taut vertical warp threads & terracotta hanging clay loom-weights below lower beam!
	for wi in 7:
		var u := -0.88 + 1.76 * float(wi) / 6.0
		var wp := pos + side * u
		k.call("rod", "sr.rope", wp + Vector3(0, 0.28, 0), wp + Vector3(0, 2.72, 0), 0.012, 0.012, 5, false)
		k.call("cyl", "sr.terra", wp + Vector3(0, 0.24, 0), 0.042, 0.12, 7, false)
	# Stretched alternating ochre-and-indigo woven Sinyuas mat bands (closed 6-sided boxes -> 0 backfaces!)
	for bi in 5:
		var by := 0.84 + float(bi) * 0.39
		var bkey := "sr.reed.indmat" if bi % 2 == 1 else "sr.reed.check"
		var bsz := Vector3(2.04, 0.37, 0.06) if along_x else Vector3(0.06, 0.37, 2.04)
		k.call("bx", bkey, pos + Vector3(0.0, by, 0.0), bsz, false)
	# Horizontal wooden beater comb & carved mahogany weaver's shuttle resting across warp
	k.call("rod", "sr.brass", pos - side * 1.18 + fwd * 0.06 + Vector3(0, 1.54, 0), pos + side * 1.18 + fwd * 0.06 + Vector3(0, 1.54, 0), 0.028, 0.028, 6, true)
	k.call("rod", "sr.cedar.carv", pos - side * 0.24 + fwd * 0.08 + Vector3(0, 1.62, 0), pos + side * 0.24 + fwd * 0.08 + Vector3(0, 1.62, 0), 0.028, 0.014, 6, true)
	# Weaver's low cedar stool set cleanly in front of the loom
	var sp := pos + fwd * 0.86
	k.call("bx", "sr.cedar", sp + Vector3(0, 0.42, 0), Vector3(0.68, 0.08, 0.36) if along_x else Vector3(0.36, 0.08, 0.68), false)
	for lx: float in [-0.24, 0.24]:
		k.call("cyl", "sr.timber", sp + side * lx + Vector3(0, 0.20, 0), 0.036, 0.40, 6, false)
	# Solid frame collider across stretched loom cloth & shuttle bar so walkers route around looms!
	var hx := absf(side.x) * 1.16 + absf(fwd.x) * 0.24
	var hz := absf(side.z) * 1.16 + absf(fwd.z) * 0.24
	k.k.call("sol_box", pos.x - hx, pos.y, pos.z - hz, pos.x + hx, pos.y + 2.86, pos.z + hz)


## Open Brimming Coopered Cedar Dye Vat or Heated Molten Beeswax Lantern-Dipping Vat!
static func dye_or_wax_vat(k: RefCounted, pos: Vector3, liquid_mat: String, radius := 0.92, heated := false) -> void:
	# Clean smooth coopered oak stave profile (bottom starts flush at y=0 -> ZERO jagged triangles!)
	var vprof: Array[Vector2] = [
		Vector2(radius * 0.86, 0.00), Vector2(radius * 0.92, 0.05),
		Vector2(radius * 1.00, 0.46), Vector2(radius * 0.98, 0.90),
		Vector2(radius * 0.88, 0.90), Vector2(radius * 0.85, 0.76),
	]
	k.call("lathe_at", "sr.timber", Vector2(pos.x, pos.z), vprof, 18, pos.y)
	# Solid inner collider strictly BELOW liquid surface (top y = 0.62 -> NEVER buries the dye or molten wax!)
	k.call("cyl", "sr.cedar.pitch", pos + Vector3(0, 0.31, 0), radius * 0.85, 0.58, 12, true)
	# Brimming glossy indigo dye, mud-ochre dye, or glowing molten golden beeswax surface!
	k.call("cyl", liquid_mat, pos + Vector3(0, 0.80, 0), radius * 0.86, 0.08, 16, false)
	# Iron barrel hoops
	for hy: float in [0.22, 0.65]:
		var hprof: Array[Vector2] = [Vector2(radius * 0.99, 0.0), Vector2(radius * 1.03, 0.02), Vector2(radius * 1.03, 0.06), Vector2(radius * 0.99, 0.08)]
		k.call("lathe_at", "sr.iron", Vector2(pos.x, pos.z), hprof, 18, pos.y + hy)
	# Leaning cedar stirring paddle dipping into the dye/wax vat
	k.call("rod", "sr.cedar.carv", pos + Vector3(radius * 0.25, 0.74, 0.05), pos + Vector3(radius * 0.78, 1.62, 0.16), 0.045, 0.026, 8, true)
	if heated:
		# Glowing terracotta-brick firebox skirt heating the molten beeswax vat!
		k.call("cyl", "sr.terra", pos + Vector3(0, 0.14, 0), radius * 1.06, 0.22, 14, false)
		k.call("bx",  "sr.ember", pos + Vector3(0, 0.10, radius * 1.02), Vector3(0.46, 0.14, 0.12), false)


## Sculpted Low Lakeside Ornamental Shrub with Golden Marigolds (for dry elevated stone planters on Weavers' Knoll!)
static func knoll_shrub(k: RefCounted, pos: Vector3, scale_k := 1.0, seed_i := 0) -> void:
	var s := seed_i * 61 + 17
	for ci in 4:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := float(ci) * TAU / 4.0 + float(s % 50) * 0.02
		var d := (0.0 if ci == 0 else 0.34) * scale_k
		var r := (0.58 if ci == 0 else 0.42) * scale_k
		var h := (0.78 if ci == 0 else 0.56) * scale_k
		var cx := pos.x + cos(a) * d
		var cz := pos.z + sin(a) * d
		var prof: Array[Vector2] = [
			Vector2(r * 0.45, 0.0), Vector2(r * 0.96, h * 0.25), Vector2(r * 1.0, h * 0.55),
			Vector2(r * 0.72, h * 0.85), Vector2(0.08 * scale_k, h),
		]
		k.call("lathe_at", "sr.willow" if ci % 2 == 0 else "sr.moss", Vector2(cx, cz), prof, 10, pos.y)
		# Bright golden-marigold blossom tufts crowning the shrub
		var bp := [Vector2(0.02, 0.0), Vector2(0.09 * scale_k, 0.06 * scale_k), Vector2(0.03, 0.11 * scale_k)]
		k.call("lathe_at", "sr.curt.ochre", Vector2(cx + 0.10 * scale_k, cz - 0.08 * scale_k), bp, 7, pos.y + h * 0.88)


## Pleasure-Dome Steward's Ornate Triple-Gold Balance Scales, Ledger & Silver Bullion Counter!
static func triple_gold_scales(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "TripleGoldScales"
	root.position = pos
	z.add_child(root)
	# Crimson-lacquered merchant counter with dark carved cedar pilasters & stepped gilt plinth
	k.call("bx", "sr.lacq.crim", pos + Vector3(0.0, 0.48, 0.0), Vector3(2.60, 0.96, 1.18), true)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.99, 0.0), Vector3(2.70, 0.08, 1.26), false)
	k.call("bx", "sr.gilt",      pos + Vector3(0.0, 0.94, 0.0), Vector3(2.66, 0.05, 1.22), false)
	k.call("bx", "sr.gilt",      pos + Vector3(0.0, 0.12, 0.0), Vector3(2.66, 0.08, 1.24), false)
	for px: float in [-1.24, 0.0, 1.24]:
		for pz: float in [-0.56, 0.56]:
			k.call("bx", "sr.cedar.carv", pos + Vector3(px, 0.52, pz), Vector3(0.14, 0.86, 0.10), false)
	var m_gilt := _make_mat(Color(0.96, 0.78, 0.28), 0.24, 0.88)
	var m_brz  := _make_mat(Color(0.76, 0.56, 0.24), 0.34, 0.82)
	var m_silv := _make_mat(Color(0.90, 0.93, 0.97), 0.20, 0.92)
	var m_lot  := _make_mat(Color(0.14, 0.36, 0.98), 0.38, 0.0, Color(0.12, 0.34, 0.94), 0.55)
	var m_parch := _make_mat(Color(0.92, 0.85, 0.68), 0.82)
	var m_wax  := _make_mat(Color(0.78, 0.14, 0.14), 0.38)
	# Ornate stepped lotus pedestal + triple-collared balance standard!
	var ped := CylinderMesh.new(); ped.top_radius = 0.20; ped.bottom_radius = 0.28; ped.height = 0.14; ped.radial_segments = 14
	_add_mesh(root, ped, m_brz, Vector3(0.0, 1.10, 0.0), Vector3.ZERO, lmask)
	var stem := CylinderMesh.new(); stem.top_radius = 0.042; stem.bottom_radius = 0.095; stem.height = 1.26; stem.radial_segments = 12
	_add_mesh(root, stem, m_gilt, Vector3(0.0, 1.72, 0.0), Vector3.ZERO, lmask)
	for cy_c: float in [1.32, 1.72, 2.12]:
		var col := TorusMesh.new(); col.inner_radius = 0.05; col.outer_radius = 0.11; col.rings = 14; col.ring_segments = 8
		_add_mesh(root, col, m_gilt, Vector3(0.0, cy_c, 0.0), Vector3.ZERO, lmask)
	var finial := SphereMesh.new(); finial.radius = 0.09; finial.height = 0.20
	_add_mesh(root, finial, m_gilt, Vector3(0.0, 2.40, 0.0), Vector3.ZERO, lmask)
	# Tilted balance beam + 3 fine brass chains per pan + dished weighing pans!
	var tilt := 0.12
	var beam := BoxMesh.new(); beam.size = Vector3(1.56, 0.065, 0.065)
	_add_mesh(root, beam, m_gilt, Vector3(0.0, 2.22, 0.0), Vector3(0.0, 0.0, tilt), lmask)
	for side_i: Array in [[-0.68, 1.56, m_silv], [0.68, 1.72, m_lot]]:
		var sx := float(side_i[0])
		var py_p := float(side_i[1])
		var top_y := 2.22 + sx * sin(tilt)
		# Three brass suspension chains joining crossbar eye down to weighing pan rim
		for ci in 3:
			var a := float(ci) * TAU / 3.0
			var p0 := Vector3(sx, top_y, 0.0)
			var p1 := Vector3(sx + cos(a) * 0.24, py_p + 0.04, sin(a) * 0.24)
			var mid := (p0 + p1) * 0.5
			var dv := p1 - p0
			var ch := CylinderMesh.new(); ch.top_radius = 0.010; ch.bottom_radius = 0.010; ch.height = dv.length(); ch.radial_segments = 6
			var ch_mi := _add_mesh(root, ch, m_brz, mid, Vector3.ZERO, lmask)
			ch_mi.basis = Basis(Quaternion(Vector3.UP, dv.normalized()))
		var pan := CylinderMesh.new(); pan.top_radius = 0.29; pan.bottom_radius = 0.18; pan.height = 0.09; pan.radial_segments = 16
		_add_mesh(root, pan, m_gilt, Vector3(sx, py_p, 0.0), Vector3.ZERO, lmask)
		var load_m := SphereMesh.new(); load_m.radius = 0.16; load_m.height = 0.20
		_add_mesh(root, load_m, side_i[2] as Material, Vector3(sx, py_p + 0.12, 0.0), Vector3.ZERO, lmask)
	# Stacked silver qud ingots on left + open tribute contract ledger & crimson wax seal on right!
	for bi in 4:
		var bar := BoxMesh.new(); bar.size = Vector3(0.24, 0.075, 0.13)
		_add_mesh(root, bar, m_silv, Vector3(-0.96 + float(bi % 2) * 0.15, 1.07 + float(bi / 2) * 0.075, 0.26), Vector3(0.0, 0.18, 0.0), lmask)
	var led := BoxMesh.new(); led.size = Vector3(0.56, 0.04, 0.42)
	_add_mesh(root, led, m_parch, Vector3(0.92, 1.05, 0.22), Vector3(0.0, -0.14, 0.0), lmask)
	var seal := CylinderMesh.new(); seal.top_radius = 0.045; seal.bottom_radius = 0.048; seal.height = 0.025; seal.radial_segments = 10
	_add_mesh(root, seal, m_wax, Vector3(1.06, 1.08, 0.30), Vector3.ZERO, lmask)
	return root


## Azure Dream Lotus-Mortar & Dream-Cup Steeping Hearth (ord_azure_lotus_mortar + azure_lotus_dream_cup!)
static func lotus_mortar_hearth(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "LotusMortarHearth"
	root.position = pos
	z.add_child(root)
	# Low wet-stone circular tea-hearth with glowing charcoal embers & suspended copper kettle
	k.call("cyl", "sr.stone.wet", pos + Vector3(0.0, 0.26, 0.0), 0.96, 0.52, 16, true)
	k.call("cyl", "sr.ember", pos + Vector3(0.0, 0.54, 0.0), 0.52, 0.08, 12, false)
	# Tripod bronze kettle hanger
	for ti in 3:
		var a := float(ti) * TAU / 3.0
		k.call("rod", "sr.iron", pos + Vector3(cos(a) * 0.72, 0.50, sin(a) * 0.72), pos + Vector3(0.0, 1.62, 0.0), 0.028, 0.024, 6, true)
	var kprof: Array[Vector2] = [Vector2(0.18, 0.0), Vector2(0.28, 0.12), Vector2(0.24, 0.28), Vector2(0.14, 0.36)]
	k.call("lathe_at", "sr.copper", Vector2(pos.x, pos.z), kprof, 14, pos.y + 0.74)
	# Beside hearth: low cedar mortar bench with carved stone Lotus-Mortar & Celadon Dream Cups!
	var mp := pos + Vector3(1.55, 0.0, 0.25)
	k.call("bx", "sr.cedar", mp + Vector3(0.0, 0.34, 0.0), Vector3(1.25, 0.68, 0.78), true)
	var mprof: Array[Vector2] = [Vector2(0.16, 0.0), Vector2(0.24, 0.18), Vector2(0.26, 0.30), Vector2(0.20, 0.32), Vector2(0.16, 0.20)]
	k.call("lathe_at", "sr.stone.anc", Vector2(mp.x - 0.18, mp.z), mprof, 14, mp.y + 0.68)
	k.call("rod", "sr.cedar.carv", mp + Vector3(-0.18, 0.88, 0.0), mp + Vector3(0.06, 1.18, 0.06), 0.045, 0.032, 8, true)
	for ci in 3:
		k.call("lathe_at", "sr.celadon", Vector2(mp.x + 0.28 + float(ci % 2) * 0.22, mp.z - 0.14 + float(ci / 2) * 0.26),
			[Vector2(0.04, 0.0), Vector2(0.08, 0.09), Vector2(0.09, 0.14)], 10, mp.y + 0.68)
	var cup_glow := SphereMesh.new(); cup_glow.radius = 0.07; cup_glow.height = 0.05
	_add_mesh(root, cup_glow, _make_mat(Color(0.26, 0.62, 1.0), 0.2, 0.0, Color(0.24, 0.58, 1.0), 1.8), Vector3(1.83, 0.82, 0.11), Vector3.ZERO, lmask, false)
	return root


## Horizontal Lashed Golden Totora Reed Truss Bundle (buoyancy repair & curing stacks!)
static func reed_truss_bundle(k: RefCounted, pos: Vector3, yaw := 0.0, length := 2.4, radius := 0.32) -> void:
	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	var p0 := pos - dir * (length * 0.5)
	var p1 := pos + dir * (length * 0.5)
	k.call("tube", "sr.reed.gold", PackedVector3Array([p0, pos, p1]), [radius * 0.86, radius, radius * 0.86], 10, true)
	for u: float in [-0.34, 0.0, 0.34]:
		var lp := pos + dir * (u * length)
		k.call("tube", "sr.lash.ind", PackedVector3Array([lp - dir * 0.06, lp, lp + dir * 0.06]), [radius * 1.04, radius * 1.08, radius * 1.04], 10, true)
	var hx := absf(dir.x) * (length * 0.5) + absf(dir.z) * (radius * 0.96)
	var hz := absf(dir.z) * (length * 0.5) + absf(dir.x) * (radius * 0.96)
	k.k.call("sol_box", pos.x - hx, pos.y - radius, pos.z - hz, pos.x + hx, pos.y + radius, pos.z + hz)


## Perforated Basalt Anchor-Stone wrapped with Coiled Hemp Hawser (under-deck bilge crawl!)
static func anchor_stone(k: RefCounted, pos: Vector3) -> void:
	var aprof: Array[Vector2] = [
		Vector2(0.46, 0.0), Vector2(0.52, 0.28), Vector2(0.36, 0.62), Vector2(0.18, 0.78),
	]
	k.call("lathe_at", "sr.stone.wet", Vector2(pos.x, pos.z), aprof, 10, pos.y)
	k.call("cyl", "sr.stone.wet", pos + Vector3(0.0, 0.38, 0.0), 0.44, 0.74, 8, true)
	var rprof: Array[Vector2] = [Vector2(0.28, 0.0), Vector2(0.40, 0.08), Vector2(0.36, 0.20), Vector2(0.24, 0.24)]
	k.call("lathe_at", "sr.rope", Vector2(pos.x, pos.z), rprof, 12, pos.y + 0.52)


## Woven Reed & Cedar Storage Chest (Mat-Bale & Skiff Lockers!)
static func woven_chest(k: RefCounted, pos: Vector3, yaw := 0.0, gilt := false) -> void:
	var sz := Vector3(1.26, 0.64, 0.74) if absf(cos(yaw)) > 0.7 else Vector3(0.74, 0.64, 1.26)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.32, 0.0), sz, true)
	k.call("bx", "sr.reed.check", pos + Vector3(0.0, 0.67, 0.0), Vector3(sz.x + 0.04, 0.12, sz.z + 0.04), false)
	k.call("bx", "sr.gilt" if gilt else "sr.brass", pos + Vector3(0.0, 0.62, 0.0), Vector3(sz.x + 0.07, 0.05, sz.z + 0.07), false)


## Bespoke Hero Reliquary: The Sealed Blue-Lotus Seed Ark (curved gilt-and-teal cedar ark + sapphire lotus crest!)
static func seed_ark_hero(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "BlueLotusSeedArk"
	root.position = pos
	z.add_child(root)
	# Carved cedar plinth & lacquered-teal body bound in hammered gilt straps
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.10, 0.0), Vector3(0.92, 0.20, 1.48), true)
	k.call("bx", "sr.lacq.teal",  pos + Vector3(0.0, 0.44, 0.0), Vector3(0.84, 0.50, 1.38), true)
	k.call("bx", "sr.gilt",       pos + Vector3(0.0, 0.68, 0.0), Vector3(0.90, 0.06, 1.44), false)
	# Arched barrel-vaulted gilt-banded lid & radiant sapphire Blue-Lotus crest medallion!
	var m_cedar := _make_mat(Color(0.42, 0.22, 0.14), 0.54)
	var m_gilt  := _make_mat(Color(0.96, 0.78, 0.28), 0.24, 0.88)
	var m_sapph := _make_mat(Color(0.16, 0.48, 0.98), 0.24, 0.15, Color(0.14, 0.46, 0.96), 1.25)
	var lid := CylinderMesh.new(); lid.top_radius = 0.42; lid.bottom_radius = 0.42; lid.height = 1.38; lid.radial_segments = 14
	_add_mesh(root, lid, m_cedar, Vector3(0.0, 0.72, 0.0), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	for sz: float in [-0.46, 0.0, 0.46]:
		var strap := CylinderMesh.new(); strap.top_radius = 0.44; strap.bottom_radius = 0.44; strap.height = 0.08; strap.radial_segments = 14
		_add_mesh(root, strap, m_gilt, Vector3(0.0, 0.72, sz), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	var med := CylinderMesh.new(); med.top_radius = 0.16; med.bottom_radius = 0.18; med.height = 0.06; med.radial_segments = 12
	_add_mesh(root, med, m_gilt,  Vector3(-0.44, 0.46, 0.0), Vector3(0.0, 0.0, PI * 0.5), lmask)
	var gem := SphereMesh.new(); gem.radius = 0.11; gem.height = 0.14
	_add_mesh(root, gem, m_sapph, Vector3(-0.47, 0.46, 0.0), Vector3.ZERO, lmask, false)
	return root


## Soaring +12.8 m Lacquered-Teal & Gilt Wave-Wheel Lantern Spire crowning the Moving Reed Shrine!
static func spire_lantern_mast(k: RefCounted, z: Node3D, base_pos: Vector3, lmask := 1) -> Node3D:
	var spire := Node3D.new()
	spire.name = "WaveWheelLanternSpire"
	spire.position = base_pos
	z.add_child(spire)
	var m_teal := _make_mat(Color(0.12, 0.56, 0.64), 0.34, 0.18)
	var m_gilt := _make_mat(Color(0.96, 0.78, 0.28), 0.24, 0.88)
	var m_glow := _make_mat(Color(1.0, 0.80, 0.34), 0.22, 0.0, Color(1.0, 0.70, 0.20), 3.4)
	# Reinforced tapered mast rising 4.6 m above roof crest (crisp visibility in orthographic section cuts!)
	var mast := CylinderMesh.new(); mast.top_radius = 0.12; mast.bottom_radius = 0.26; mast.height = 4.65; mast.radial_segments = 14
	_add_mesh(spire, mast, m_teal, Vector3(0.0, 2.32, 0.0), Vector3.ZERO, lmask)
	# Glowing golden lantern chamber
	var lan := CylinderMesh.new(); lan.top_radius = 0.42; lan.bottom_radius = 0.36; lan.height = 0.96; lan.radial_segments = 12
	_add_mesh(spire, lan, m_glow, Vector3(0.0, 1.35, 0.0), Vector3.ZERO, lmask, false)
	# Three stacked scalloped Xanadu lotus-umbrella canopies + crisp gilt wheel crown
	for ui in 3:
		var uy := 2.08 + float(ui) * 0.76
		var ur := 1.12 - float(ui) * 0.26
		var umb := CylinderMesh.new(); umb.top_radius = ur * 0.28; umb.bottom_radius = ur; umb.height = 0.38; umb.radial_segments = 14
		_add_mesh(spire, umb, m_teal if ui % 2 == 0 else m_gilt, Vector3(0.0, uy, 0.0), Vector3.ZERO, lmask)
	var crown := TorusMesh.new(); crown.inner_radius = 0.24; crown.outer_radius = 0.46; crown.rings = 16; crown.ring_segments = 10
	_add_mesh(spire, crown, m_gilt, Vector3(0.0, 4.62, 0.0), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	return spire
