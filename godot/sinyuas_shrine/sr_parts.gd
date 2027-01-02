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


## Sculpted Curving Shoreline Totora Reed Clump rooted solidly down to Lake Erehwon silt bed (-2.22 m -> ZERO floating discs in sections!)
static func reed_clump(k: RefCounted, pos: Vector3, scale_k := 1.0, seed_i := 0, count := 14) -> void:
	var s := seed_i * 73 + 19
	var lakebed_y := -2.22
	# Submerged mossy root tussock resting solidly ON the lakebed (not floating at waterline!)
	var tprof: Array[Vector2] = [
		Vector2(0.76 * scale_k, 0.0), Vector2(0.68 * scale_k, 0.34),
		Vector2(0.46 * scale_k, 0.56), Vector2(0.18 * scale_k, 0.66),
	]
	k.call("lathe_at", "sr.moss", Vector2(pos.x, pos.z), tprof, 9, lakebed_y)
	for i in count:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := float(i) * TAU / float(count) + float(s % 100) * 0.005
		var r_off := (0.08 + float((s >> 8) % 100) * 0.0072) * scale_k
		var h := (1.85 + float((s >> 14) % 100) * 0.024) * scale_k
		var lean := (0.58 + float((s >> 20) % 100) * 0.011) * scale_k
		var wind_x := 0.22 * scale_k
		var root_p := Vector3(pos.x + cos(a) * r_off * 0.72, lakebed_y + 0.12, pos.z + sin(a) * r_off * 0.72)
		var water_p := Vector3(pos.x + cos(a) * r_off, 0.04, pos.z + sin(a) * r_off)
		var mid := water_p + Vector3(cos(a) * lean * 0.34 + wind_x * 0.35, h * 0.56, sin(a) * lean * 0.34)
		var tip := water_p + Vector3(cos(a) * lean + wind_x, h * 0.96, sin(a) * lean)
		var key := "sr.reed.green" if (i % 3 != 0) else "sr.reed.dry"
		k.call("tube", key, PackedVector3Array([root_p, water_p, mid, tip]), [0.056 * scale_k, 0.050 * scale_k, 0.032 * scale_k, 0.012 * scale_k], 6, true)
		if i % 3 == 1:
			var p0 := mid.lerp(tip, 0.52)
			var p1 := mid.lerp(tip, 0.84)
			k.call("tube", "sr.reed.plume", PackedVector3Array([p0, (p0 + p1) * 0.5, p1]), [0.034 * scale_k, 0.060 * scale_k, 0.032 * scale_k], 7, true)


## Sculpted Lakeside Marsh Willow (gnarled buttressed trunk + forked woody limbs + layered feathery weeping leaf-frond sprays & trailing curtains!)
static func marsh_willow(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	# Gnarled flared lower trunk with root buttresses
	var tprof: Array[Vector2] = [
		Vector2(0.52 * scale_k, 0.0), Vector2(0.34 * scale_k, 0.42 * scale_k),
		Vector2(0.24 * scale_k, 1.25 * scale_k), Vector2(0.26 * scale_k, 2.05 * scale_k),
		Vector2(0.16 * scale_k, 2.55 * scale_k),
	]
	k.call("lathe_at", "sr.bark", Vector2(pos.x, pos.z), tprof, 10, pos.y)
	k.call("cyl", "sr.bark", pos + Vector3(0, 1.15 * scale_k, 0), 0.22 * scale_k, 2.2 * scale_k, 8, true)
	# Five angled organic primary boughs with secondary forked limbs and feathered drooping willow leaf sprays (ZERO smooth clay balls!)
	var boughs: Array = [
		[Vector3( 1.62, 3.25,  0.58), 0.96, "sr.willow"],
		[Vector3(-1.55, 3.42, -0.48), 1.00, "sr.moss"],
		[Vector3( 0.45, 3.12, -1.48), 0.92, "sr.willow"],
		[Vector3(-0.58, 3.32,  1.52), 0.95, "sr.reed.green"],
		[Vector3( 0.10, 4.22, -0.06), 1.05, "sr.willow"],
	]
	var f_mats := ["sr.willow", "sr.moss", "sr.reed.green"]
	for bi in boughs.size():
		var b: Array = boughs[bi]
		var tip: Vector3 = (b[0] as Vector3) * scale_k
		var fork := pos + Vector3(0.0, 1.85 * scale_k, 0.0)
		var mid := fork.lerp(pos + tip, 0.52) + Vector3(0.0, 0.24 * scale_k, 0.0)
		var tip_w := pos + tip
		k.call("tube", "sr.bark", PackedVector3Array([fork, mid, tip_w - Vector3(0.0, 0.20 * scale_k, 0.0)]), [0.14 * scale_k, 0.095 * scale_k, 0.048 * scale_k], 7, true)
		var br := float(b[1]) * scale_k
		var fkey: String = str(b[2])
		# Two secondary woody twig sub-forks radiating from each main bough
		for sub_i in 2:
			var sa := float(bi) * 1.45 + float(sub_i) * 2.4 + 0.5
			var s_tip := tip_w + Vector3(cos(sa) * br * 0.68, (0.28 - float(sub_i) * 0.22) * scale_k, sin(sa) * br * 0.68)
			k.call("tube", "sr.bark", PackedVector3Array([mid.lerp(tip_w, 0.45), s_tip]), [0.055 * scale_k, 0.026 * scale_k], 5, true)
			# Compact dark-leaf inner heart knot tucked inside the fork (small & irregular, never a smooth ball!)
			var cr := br * (0.42 if sub_i == 0 else 0.36)
			var ch := br * 0.52
			var prof: Array[Vector2] = [
				Vector2(cr * 0.35, 0.0), Vector2(cr * 1.0, ch * 0.30),
				Vector2(cr * 0.72, ch * 0.72), Vector2(0.05 * scale_k, ch),
			]
			k.call("lathe_at", fkey if sub_i == 0 else "sr.moss", Vector2(s_tip.x, s_tip.z), prof, 5, s_tip.y - ch * 0.38)
		# Twelve radiating, arching, drooping leafy willow frond sprays fanning organically around each bough tip!
		for fi in 12:
			var fa := float(fi) * TAU / 12.0 + float(bi) * 0.62
			var reach := (0.68 + float((fi * 5 + bi * 3) % 4) * 0.22) * br
			var lift := (0.36 + float((fi + bi) % 3) * 0.18) * scale_k
			var droop := (0.55 + float((fi * 7 + bi) % 5) * 0.18) * scale_k
			var p0 := tip_w + Vector3(cos(fa) * 0.18 * br, (0.12 - float(fi % 3) * 0.12) * scale_k, sin(fa) * 0.18 * br)
			var p1 := p0 + Vector3(cos(fa) * reach * 0.58, lift, sin(fa) * reach * 0.58)
			var p2 := p0 + Vector3(cos(fa) * reach, lift - droop * 0.42, sin(fa) * reach)
			var p3 := p0 + Vector3(cos(fa) * reach * 1.06, lift - droop, sin(fa) * reach * 1.06)
			var fm: String = f_mats[(fi + bi) % 3]
			k.call("tube", fm, PackedVector3Array([p0, p1, p2, p3]),
				[0.14 * scale_k, 0.18 * scale_k, 0.13 * scale_k, 0.032 * scale_k], 5, true)
	# Sixteen graceful asymmetrical drooping weeping-willow vine curtains descending unevenly around outer boughs!
	for wi in 16:
		var a := float(wi) * TAU / 16.0 + 0.28
		var rr := (1.32 + float(wi % 4) * 0.26) * scale_k
		var drop := (1.45 + float((wi * 7) % 5) * 0.26) * scale_k
		var top_p := pos + Vector3(cos(a) * rr, (3.12 + float(wi % 3) * 0.18) * scale_k, sin(a) * rr)
		var mid_p := pos + Vector3(cos(a) * (rr + 0.24 * scale_k), (3.12 - drop * 0.52) * scale_k, sin(a) * (rr + 0.24 * scale_k))
		var bot_p := pos + Vector3(cos(a) * (rr + 0.08 * scale_k), (3.12 - drop) * scale_k, sin(a) * (rr + 0.08 * scale_k))
		k.call("tube", f_mats[wi % 3], PackedVector3Array([top_p, mid_p, bot_p]), [0.052 * scale_k, 0.038 * scale_k, 0.012 * scale_k], 5, true)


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


## Floating Lashed-Timber & Reed-Bundle Channel Marker Beacon with 1..4 Indigo Rings (ZERO cartoon dome bobber & ZERO English!)
static func channel_buoy(k: RefCounted, z: Node3D, pos: Vector3, rings: int, lmask := 1) -> Node3D:
	# Hexagonal lashed cedar-and-wet-reed floating crib raft at waterline (anchored by submerged mooring line!)
	k.call("cyl", "sr.timber.wet", pos + Vector3(0.0, -0.04, 0.0), 0.68, 0.28, 6, false)
	k.call("cyl", "sr.reed.wet",   pos + Vector3(0.0,  0.14, 0.0), 0.62, 0.18, 6, false)
	k.call("cyl", "sr.cedar.carv", pos + Vector3(0.0,  0.26, 0.0), 0.56, 0.10, 6, false)
	# Three angled timber tripod struts bracing the central channel-marker mast!
	for ti in 3:
		var a := float(ti) * TAU / 3.0 + 0.4
		k.call("rod", "sr.cedar", pos + Vector3(cos(a) * 0.48, 0.28, sin(a) * 0.48), pos + Vector3(0.0, 1.38, 0.0), 0.045, 0.036, 6, true)
	# Vertical cedar mast carrying 1..4 crisp painted indigo berth-knot rings!
	k.call("cyl", "sr.cedar", pos + Vector3(0.0, 1.48, 0.0), 0.08, 2.38, 10, false)
	for ri in clampi(rings, 1, 4):
		var ry := pos.y + 0.96 + float(ri) * 0.28
		var rprof: Array[Vector2] = [Vector2(0.10, 0.0), Vector2(0.22, 0.04), Vector2(0.22, 0.13), Vector2(0.10, 0.17)]
		k.call("lathe_at", "sr.lacq.ind", Vector2(pos.x, pos.z), rprof, 12, ry)
	# Oiled amber beacon lantern hanging from curved cross-arm
	var arm_p := PackedVector3Array([
		pos + Vector3(0.0, 2.48, 0.0),
		pos + Vector3(0.28, 2.62, 0.0),
		pos + Vector3(0.52, 2.52, 0.0),
	])
	k.call("tube", "sr.cedar", arm_p, [0.055, 0.045, 0.036], 8, true)
	var lan := hanging_wax_lantern(k, z, pos + Vector3(0.52, 2.18, 0.0), rings == 4, lmask, 0.36)
	return lan


## Carved Cedar Berth Reed-Ring Summon Bell Stand with Pitched Reed-Thatch Gable Hood (1..4 indigo rings matching berth!)
static func berth_bell_stand(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, rings: int, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "BerthBell_%d" % rings
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	var m_cedar := _make_mat(Color(0.42, 0.24, 0.14), 0.72)
	var m_dark  := _make_mat(Color(0.26, 0.16, 0.10), 0.76)
	var m_ind   := _make_mat(Color(0.12, 0.28, 0.62), 0.42)
	var m_brz   := _make_mat(Color(0.58, 0.42, 0.18), 0.38, 0.84)
	var m_pat   := _make_mat(Color(0.28, 0.46, 0.40), 0.52, 0.52)
	var m_gilt  := _make_mat(Color(0.88, 0.68, 0.24), 0.30, 0.86)
	var m_reed  := _make_mat(Color(0.76, 0.60, 0.30), 0.84)
	var m_rope  := _make_mat(Color(0.68, 0.54, 0.32), 0.88)
	# Twin carved posts with base shoes, knee braces, crossbeam & pitched double-sloped reed-thatch canopy!
	for sx: float in [-0.62, 0.62]:
		var shoe := BoxMesh.new(); shoe.size = Vector3(0.24, 0.22, 0.30)
		_add_mesh(root, shoe, m_dark, Vector3(sx, 0.11, 0.0), Vector3.ZERO, lmask)
		var pm := CylinderMesh.new(); pm.top_radius = 0.072; pm.bottom_radius = 0.092; pm.height = 2.38; pm.radial_segments = 10
		_add_mesh(root, pm, m_cedar, Vector3(sx, 1.20, 0.0), Vector3.ZERO, lmask)
		# Diagonal timber knee brace supporting top lintel
		var kb := BoxMesh.new(); kb.size = Vector3(0.08, 0.46, 0.10)
		_add_mesh(root, kb, m_dark, Vector3(sx * 0.76, 2.12, 0.0), Vector3(0.0, 0.0, sx * 0.95), lmask)
		for ri in clampi(rings, 1, 4):
			var rm := CylinderMesh.new(); rm.top_radius = 0.112; rm.bottom_radius = 0.112; rm.height = 0.085; rm.radial_segments = 10
			_add_mesh(root, rm, m_ind, Vector3(sx, 0.52 + float(ri) * 0.20, 0.0), Vector3.ZERO, lmask)
	var bm := BoxMesh.new(); bm.size = Vector3(1.66, 0.16, 0.20)
	_add_mesh(root, bm, m_cedar, Vector3(0.0, 2.34, 0.0), Vector3.ZERO, lmask)
	# Pitched reed-thatch gable canopy with carved cedar eaves, ribbed thatch rafters, ridge pole & gilt cap!
	var m_thatch := _make_mat(Color(0.62, 0.46, 0.22), 0.90)
	for side_z: float in [-1.0, 1.0]:
		var sl := BoxMesh.new(); sl.size = Vector3(1.88, 0.10, 0.64)
		_add_mesh(root, sl, m_thatch, Vector3(0.0, 2.54, side_z * 0.24), Vector3(side_z * 0.52, 0.0, 0.0), lmask)
		var eave := BoxMesh.new(); eave.size = Vector3(1.94, 0.07, 0.09)
		_add_mesh(root, eave, m_dark, Vector3(0.0, 2.38, side_z * 0.50), Vector3.ZERO, lmask)
		for rx_b: float in [-0.75, -0.38, 0.0, 0.38, 0.75]:
			var rib := CylinderMesh.new(); rib.top_radius = 0.028; rib.bottom_radius = 0.032; rib.height = 0.64; rib.radial_segments = 6
			_add_mesh(root, rib, m_reed, Vector3(rx_b, 2.58, side_z * 0.24), Vector3(PI * 0.5 + side_z * 0.52, 0.0, 0.0), lmask)
	var ridge := CylinderMesh.new(); ridge.top_radius = 0.055; ridge.bottom_radius = 0.055; ridge.height = 1.98; ridge.radial_segments = 8
	_add_mesh(root, ridge, m_dark, Vector3(0.0, 2.71, 0.0), Vector3(0.0, 0.0, PI * 0.5), lmask)
	var fin := SphereMesh.new(); fin.radius = 0.08; fin.height = 0.18
	_add_mesh(root, fin, m_gilt, Vector3(0.0, 2.82, 0.0), Vector3.ZERO, lmask)
	# Chased ribbed bronze temple bell with patinated verdigris waist band, gilt crown & lip + knotted rope tassel!
	var yoke := CylinderMesh.new(); yoke.top_radius = 0.055; yoke.bottom_radius = 0.055; yoke.height = 0.24; yoke.radial_segments = 8
	_add_mesh(root, yoke, m_dark, Vector3(0.0, 2.18, 0.0), Vector3.ZERO, lmask)
	var crown_b := CylinderMesh.new(); crown_b.top_radius = 0.12; crown_b.bottom_radius = 0.18; crown_b.height = 0.12; crown_b.radial_segments = 16
	_add_mesh(root, crown_b, m_gilt, Vector3(0.0, 2.04, 0.0), Vector3.ZERO, lmask)
	var bell_u := CylinderMesh.new(); bell_u.top_radius = 0.17; bell_u.bottom_radius = 0.23; bell_u.height = 0.26; bell_u.radial_segments = 16
	_add_mesh(root, bell_u, m_brz, Vector3(0.0, 1.88, 0.0), Vector3.ZERO, lmask)
	var bell_b := CylinderMesh.new(); bell_b.top_radius = 0.23; bell_b.bottom_radius = 0.30; bell_b.height = 0.22; bell_b.radial_segments = 16
	_add_mesh(root, bell_b, m_brz, Vector3(0.0, 1.66, 0.0), Vector3.ZERO, lmask)
	var bband := CylinderMesh.new(); bband.top_radius = 0.242; bband.bottom_radius = 0.242; bband.height = 0.065; bband.radial_segments = 16
	_add_mesh(root, bband, m_pat, Vector3(0.0, 1.77, 0.0), Vector3.ZERO, lmask)
	var rim := CylinderMesh.new(); rim.top_radius = 0.315; rim.bottom_radius = 0.315; rim.height = 0.065; rim.radial_segments = 16
	_add_mesh(root, rim, m_gilt, Vector3(0.0, 1.54, 0.0), Vector3.ZERO, lmask)
	var clp := SphereMesh.new(); clp.radius = 0.065; clp.height = 0.14
	_add_mesh(root, clp, m_brz, Vector3(0.0, 1.48, 0.0), Vector3.ZERO, lmask)
	# Compact knotted striker lanyard terminating cleanly in a crimson-gilt grip knot (never awkwardly dropping across rails!)
	var cord := CylinderMesh.new(); cord.top_radius = 0.018; cord.bottom_radius = 0.022; cord.height = 0.36; cord.radial_segments = 8
	_add_mesh(root, cord, m_rope, Vector3(0.0, 1.28, 0.0), Vector3.ZERO, lmask)
	var knot := SphereMesh.new(); knot.radius = 0.055; knot.height = 0.12
	_add_mesh(root, knot, m_ind, Vector3(0.0, 1.08, 0.0), Vector3.ZERO, lmask)
	# Solid sill collider (sunk 2 cm -> 0 coplanar!)
	k.call("bx", "sr.cedar", pos + Vector3(0.0, 0.08, 0.0), Vector3(1.44, 0.20, 0.44), true)
	return root


## Iconic Reed-Canopied Lotus-Punt Ferry (jj_kulam_lotus_punt) moored at the landing!
static func lotus_punt_ferry(k: RefCounted, z: Node3D, pos: Vector3, yaw := 0.0, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "LotusPuntFerry"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	var m_hull := _make_mat(Color(0.28, 0.18, 0.11), 0.72)
	var m_deck := _make_mat(Color(0.56, 0.40, 0.22), 0.78)
	var m_reed := _make_mat(Color(0.80, 0.64, 0.32), 0.84)
	var m_teal := _make_mat(Color(0.11, 0.44, 0.52), 0.44)
	var m_ind  := _make_mat(Color(0.14, 0.26, 0.58), 0.76)
	var m_brz  := _make_mat(Color(0.78, 0.58, 0.24), 0.34, 0.80)
	var m_glow := _make_mat(Color(1.0, 0.78, 0.32), 0.30, 0.0, Color(1.0, 0.68, 0.22), 2.4)
	# Curved tapered cedar-and-reed dugout hull (6.6 m long x 1.75 m beam) with inner duckboard deck!
	for si in 7:
		var zf := -2.55 + float(si) * 0.85
		var taper := 1.0 - pow(absf(zf) / 3.35, 1.75)
		var bm := BoxMesh.new(); bm.size = Vector3(1.68 * taper, 0.40, 0.90)
		_add_mesh(root, bm, m_hull, Vector3(0.0, 0.16 + (1.0 - taper) * 0.24, zf), Vector3.ZERO, lmask)
		var dm := BoxMesh.new(); dm.size = Vector3(1.42 * taper, 0.05, 0.88)
		_add_mesh(root, dm, m_deck, Vector3(0.0, 0.38 + (1.0 - taper) * 0.22, zf), Vector3.ZERO, lmask)
		# Lashed reed flotation gunwales along port & starboard sides with dark indigo lashing collars
		for sx: float in [-1.0, 1.0]:
			var gm := CylinderMesh.new(); gm.top_radius = 0.14 * taper + 0.06; gm.bottom_radius = 0.14 * taper + 0.06; gm.height = 0.92; gm.radial_segments = 10
			_add_mesh(root, gm, m_reed, Vector3(sx * (0.82 * taper + 0.06), 0.38 + (1.0 - taper) * 0.24, zf), Vector3(PI * 0.5, 0.0, 0.0), lmask)
			if si % 2 == 1:
				var lm := CylinderMesh.new(); lm.top_radius = 0.155 * taper + 0.07; lm.bottom_radius = 0.155 * taper + 0.07; lm.height = 0.10; lm.radial_segments = 10
				_add_mesh(root, lm, m_ind, Vector3(sx * (0.82 * taper + 0.06), 0.38 + (1.0 - taper) * 0.24, zf), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Upturned graceful reed prow & stern horns with brass finial ring
	for end_z: float in [-1.0, 1.0]:
		var prow := CylinderMesh.new(); prow.top_radius = 0.065; prow.bottom_radius = 0.20; prow.height = 1.32; prow.radial_segments = 10
		_add_mesh(root, prow, m_reed, Vector3(0.0, 0.72, end_z * 3.18), Vector3(end_z * 0.54, 0.0, 0.0), lmask)
		var ring := CylinderMesh.new(); ring.top_radius = 0.13; ring.bottom_radius = 0.13; ring.height = 0.09; ring.radial_segments = 10
		_add_mesh(root, ring, m_ind, Vector3(0.0, 0.92, end_z * 3.30), Vector3(end_z * 0.54, 0.0, 0.0), lmask)
	# Arched woven-reed shade canopy midships with curved cedar interior ribs
	for ci in 9:
		var a := -PI * 0.44 + PI * 0.88 * float(ci) / 8.0
		var sl := BoxMesh.new(); sl.size = Vector3(0.32, 0.07, 2.65)
		_add_mesh(root, sl, m_reed if ci % 2 == 0 else m_teal, Vector3(sin(a) * 0.84, 0.66 + cos(a) * 0.94, -0.1), Vector3(0.0, 0.0, -a), lmask)
	for rz: float in [-1.30, -0.10, 1.10]:
		var arch := TorusMesh.new(); arch.inner_radius = 0.76; arch.outer_radius = 0.83; arch.rings = 16; arch.ring_segments = 6
		_add_mesh(root, arch, m_hull, Vector3(0.0, 0.66, rz), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Cushioned passenger thwart + coiled mooring rope + bamboo poling oar + brass prow lantern!
	var seat := BoxMesh.new(); seat.size = Vector3(1.25, 0.14, 0.52)
	_add_mesh(root, seat, m_ind, Vector3(0.0, 0.48, 0.25), Vector3.ZERO, lmask)
	var pole := CylinderMesh.new(); pole.top_radius = 0.028; pole.bottom_radius = 0.032; pole.height = 4.2; pole.radial_segments = 8
	_add_mesh(root, pole, m_reed, Vector3(0.48, 0.85, -1.35), Vector3(1.18, 0.18, 0.0), lmask)
	var coil := TorusMesh.new(); coil.inner_radius = 0.12; coil.outer_radius = 0.24; coil.rings = 12; coil.ring_segments = 8
	_add_mesh(root, coil, m_reed, Vector3(-0.34, 0.46, 1.65), Vector3.ZERO, lmask)
	var lcap := CylinderMesh.new(); lcap.top_radius = 0.04; lcap.bottom_radius = 0.16; lcap.height = 0.10; lcap.radial_segments = 10
	_add_mesh(root, lcap, m_brz, Vector3(0.0, 1.44, 3.38), Vector3.ZERO, lmask, false)
	var lan := CylinderMesh.new(); lan.top_radius = 0.11; lan.bottom_radius = 0.09; lan.height = 0.22; lan.radial_segments = 10
	_add_mesh(root, lan, m_glow, Vector3(0.0, 1.28, 3.38), Vector3.ZERO, lmask, false)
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


## Hanging Oiled Beeswax Lantern OR Hooded Azure Dream Night-Fishing Lamp (configurable cord_len + mounting ring!)
static func hanging_wax_lantern(k: RefCounted, z: Node3D, pos: Vector3, indigo := false, lmask := 1, cord_len := 0.44) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	z.add_child(root)
	var m_cap := _make_mat(Color(0.14, 0.24, 0.46) if indigo else Color(0.68, 0.50, 0.20), 0.38, 0.68)
	var m_rod := _make_mat(Color(0.24, 0.22, 0.20), 0.46, 0.78)
	var m_gl := _make_mat(
		Color(0.32, 0.66, 1.0) if indigo else Color(1.0, 0.78, 0.34), 0.26, 0.0,
		Color(0.24, 0.58, 1.0) if indigo else Color(1.0, 0.68, 0.22), 2.5 if indigo else 2.8
	)
	var cl := maxf(0.20, cord_len)
	var cord := CylinderMesh.new(); cord.top_radius = 0.022; cord.bottom_radius = 0.022; cord.height = cl; cord.radial_segments = 6
	_add_mesh(root, cord, m_rod, Vector3(0.0, 0.18 + cl * 0.5, 0.0), Vector3.ZERO, lmask, false)
	# Top beam mounting collar ring & bottom hood shackle!
	var top_ring := CylinderMesh.new(); top_ring.top_radius = 0.065; top_ring.bottom_radius = 0.065; top_ring.height = 0.05; top_ring.radial_segments = 10
	_add_mesh(root, top_ring, m_cap, Vector3(0.0, 0.18 + cl, 0.0), Vector3.ZERO, lmask, false)
	var hood := CylinderMesh.new(); hood.top_radius = 0.06; hood.bottom_radius = 0.30 if indigo else 0.24; hood.height = 0.18; hood.radial_segments = 12
	_add_mesh(root, hood, m_cap, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, lmask, false)
	var globe := CylinderMesh.new(); globe.top_radius = 0.14; globe.bottom_radius = 0.11; globe.height = 0.30; globe.radial_segments = 12
	_add_mesh(root, globe, m_gl, Vector3(0.0, -0.08, 0.0), Vector3.ZERO, lmask, false)
	# 4 delicate dark-bronze lantern cage ribs framing the beeswax globe!
	for ri in 4:
		var ra := float(ri) * PI * 0.5 + 0.4
		var rib := CylinderMesh.new(); rib.top_radius = 0.011; rib.bottom_radius = 0.011; rib.height = 0.32; rib.radial_segments = 5
		_add_mesh(root, rib, m_rod, Vector3(cos(ra) * 0.135, -0.08, sin(ra) * 0.135), Vector3.ZERO, lmask, false)
	var foot := CylinderMesh.new(); foot.top_radius = 0.13; foot.bottom_radius = 0.04; foot.height = 0.10; foot.radial_segments = 12
	_add_mesh(root, foot, m_cap, Vector3(0.0, -0.26, 0.0), Vector3.ZERO, lmask, false)
	return root


## Floating Night-Vigil Candle-Lotus Raft (6-petal fluted cobalt lotus cradle + tapered golden teardrop flame!)
static func candle_lotus_raft(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	var root := Node3D.new()
	root.position = pos
	z.add_child(root)
	var m_raft := _make_mat(Color(0.58, 0.44, 0.22), 0.86)
	var m_pad  := _make_mat(Color(0.14, 0.36, 0.20), 0.72)
	var m_petal := _make_mat(Color(0.18, 0.44, 0.96), 0.44, 0.0, Color(0.14, 0.38, 0.90), 0.55)
	var m_flame := _make_mat(Color(1.0, 0.62, 0.14), 0.24, 0.0, Color(1.0, 0.52, 0.08), 2.4)
	# Woven reed raft rim & green lotus leaf base
	var disc := CylinderMesh.new(); disc.top_radius = 0.34; disc.bottom_radius = 0.38; disc.height = 0.08; disc.radial_segments = 8
	_add_mesh(root, disc, m_raft, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, lmask, false)
	var pad := CylinderMesh.new(); pad.top_radius = 0.29; pad.bottom_radius = 0.30; pad.height = 0.04; pad.radial_segments = 10
	_add_mesh(root, pad, m_pad, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, lmask, false)
	# Six sculpted flared cobalt-indigo blue-lotus petals cradling the beeswax taper!
	for pi in 6:
		var a := float(pi) * TAU / 6.0
		var pet := CylinderMesh.new(); pet.top_radius = 0.015; pet.bottom_radius = 0.105; pet.height = 0.24; pet.radial_segments = 6
		_add_mesh(root, pet, m_petal, Vector3(cos(a) * 0.14, 0.16, sin(a) * 0.14), Vector3(sin(a) * 0.58, 0.0, -cos(a) * 0.58), lmask, false)
	var wax := CylinderMesh.new(); wax.top_radius = 0.046; wax.bottom_radius = 0.056; wax.height = 0.20; wax.radial_segments = 8
	_add_mesh(root, wax, _make_mat(Color(0.88, 0.74, 0.42), 0.56), Vector3(0.0, 0.20, 0.0), Vector3.ZERO, lmask, false)
	# Tall slender tapered teardrop flame (NOT opaque white egg!)
	var fl := CylinderMesh.new(); fl.top_radius = 0.005; fl.bottom_radius = 0.046; fl.height = 0.22; fl.radial_segments = 8
	var fl_mi := _add_mesh(root, fl, m_flame, Vector3(0.0, 0.40, 0.0), Vector3.ZERO, lmask, false)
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


## Pole-Wardens' Stern Steering Capstan, Carved Helm-Pin (prop:shrine_helm_pin) & Pitched-Hood Departure Bell Arch!
static func steering_capstan_helm(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	# Solid stepped dark pitch-caulked octagonal cedar base & notched bronze pawl ring!
	k.call("cyl", "sr.cedar.pitch", pos + Vector3(0.0, 0.14, 0.0), 0.94, 0.28, 12, true)
	k.call("cyl", "sr.bronze",      pos + Vector3(0.0, 0.32, 0.0), 0.74, 0.10, 16, false)
	# Rotating ribbed dark-cedar capstan barrel, coiled anchor hawser, verdigris-bronze crown & 6 turned bars!
	var capstan := Node3D.new()
	capstan.name = "SteeringCapstan"
	capstan.position = pos + Vector3(0.0, 0.36, 0.0)
	z.add_child(capstan)
	var m_cedar := _make_mat(Color(0.32, 0.19, 0.11), 0.70)
	var m_bar   := _make_mat(Color(0.46, 0.28, 0.16), 0.64)
	var m_brz   := _make_mat(Color(0.62, 0.46, 0.20), 0.36, 0.84)
	var m_verd  := _make_mat(Color(0.16, 0.38, 0.40), 0.46, 0.42)
	var m_rope  := _make_mat(Color(0.62, 0.48, 0.28), 0.88)
	var m_gilt  := _make_mat(Color(0.92, 0.74, 0.26), 0.28, 0.88, Color(0.92, 0.68, 0.20), 0.25)
	var drum := CylinderMesh.new(); drum.top_radius = 0.40; drum.bottom_radius = 0.48; drum.height = 0.92; drum.radial_segments = 16
	_add_mesh(capstan, drum, m_cedar, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, lmask)
	# 8 vertical carved whelp ribs around capstan barrel + twin hammered bronze iron-straps + coiled hemp rope turns!
	for wi in 8:
		var wa := float(wi) * TAU / 8.0
		var whelp := BoxMesh.new(); whelp.size = Vector3(0.08, 0.84, 0.09)
		_add_mesh(capstan, whelp, m_bar, Vector3(sin(wa) * 0.44, 0.46, cos(wa) * 0.44), Vector3(0.0, wa, 0.0), lmask)
	for hy_b: float in [0.16, 0.84]:
		var hoop := CylinderMesh.new(); hoop.top_radius = 0.49; hoop.bottom_radius = 0.49; hoop.height = 0.08; hoop.radial_segments = 16
		_add_mesh(capstan, hoop, m_brz, Vector3(0.0, hy_b, 0.0), Vector3.ZERO, lmask)
	for ry_r: float in [0.34, 0.44, 0.54]:
		var rturn := TorusMesh.new(); rturn.inner_radius = 0.44; rturn.outer_radius = 0.52; rturn.rings = 16; rturn.ring_segments = 8
		_add_mesh(capstan, rturn, m_rope, Vector3(0.0, ry_r, 0.0), Vector3.ZERO, lmask)
	# Patinated verdigris-bronze drumhead with gilt upper rim!
	var head := CylinderMesh.new(); head.top_radius = 0.54; head.bottom_radius = 0.46; head.height = 0.26; head.radial_segments = 16
	_add_mesh(capstan, head, m_verd, Vector3(0.0, 1.02, 0.0), Vector3.ZERO, lmask)
	var hrim := CylinderMesh.new(); hrim.top_radius = 0.56; hrim.bottom_radius = 0.56; hrim.height = 0.055; hrim.radial_segments = 16
	_add_mesh(capstan, hrim, m_brz, Vector3(0.0, 1.15, 0.0), Vector3.ZERO, lmask)
	for si in 6:
		var a := float(si) * TAU / 6.0
		var bar := CylinderMesh.new(); bar.top_radius = 0.040; bar.bottom_radius = 0.046; bar.height = 1.05; bar.radial_segments = 8
		_add_mesh(capstan, bar, m_bar, Vector3(sin(a) * 0.78, 1.02, cos(a) * 0.78), Vector3(PI * 0.5, a, 0.0), lmask)
		var fer := CylinderMesh.new(); fer.top_radius = 0.052; fer.bottom_radius = 0.052; fer.height = 0.14; fer.radial_segments = 8
		_add_mesh(capstan, fer, m_brz, Vector3(sin(a) * 1.24, 1.02, cos(a) * 1.24), Vector3(PI * 0.5, a, 0.0), lmask)
		var knob := SphereMesh.new(); knob.radius = 0.066; knob.height = 0.13
		_add_mesh(capstan, knob, m_gilt, Vector3(sin(a) * 1.32, 1.02, cos(a) * 1.32), Vector3.ZERO, lmask)
	# Iconic removable gilt-topped lotus Helm-Pin locked straight through the capstan crown!
	var pbase := CylinderMesh.new(); pbase.top_radius = 0.15; pbase.bottom_radius = 0.18; pbase.height = 0.08; pbase.radial_segments = 12
	_add_mesh(capstan, pbase, m_brz, Vector3(0.0, 1.20, 0.0), Vector3.ZERO, lmask)
	var pin_m := CylinderMesh.new(); pin_m.top_radius = 0.048; pin_m.bottom_radius = 0.062; pin_m.height = 0.48; pin_m.radial_segments = 12
	var pin_n := _add_mesh(capstan, pin_m, m_gilt, Vector3(0.0, 1.44, 0.0), Vector3.ZERO, lmask)
	var ring_p := TorusMesh.new(); ring_p.inner_radius = 0.09; ring_p.outer_radius = 0.14; ring_p.rings = 14; ring_p.ring_segments = 8
	_add_mesh(capstan, ring_p, m_gilt, Vector3(0.0, 1.74, 0.0), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Overhead Departure Bell timber portal with carved knee-braces & PITCHED REED-THATCH GABLE HOOD (ZERO flat turquoise slab!)
	for sx: float in [-1.65, 1.65]:
		k.call("cyl", "sr.cedar", pos + Vector3(sx, 1.85, -1.65), 0.13, 3.70, 10, true)
		k.call("rod", "sr.cedar.carv", pos + Vector3(sx, 2.85, -1.65), pos + Vector3(sx * 0.62, 3.60, -1.65), 0.065, 0.065, 6, true)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 3.68, -1.65), Vector3(3.85, 0.26, 0.34), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar.carv", pos + Vector3(0.0, 3.80, -1.65), 4.35, 1.45, 0.68, true)
	k.call("cyl", "sr.gilt", pos + Vector3(0.0, 4.62, -1.65), 0.08, 0.32, 10, false)
	var bell := Node3D.new()
	bell.name = "DepartureBell"
	bell.position = pos + Vector3(0.0, 3.55, -1.65)
	z.add_child(bell)
	var bcone := CylinderMesh.new(); bcone.top_radius = 0.18; bcone.bottom_radius = 0.42; bcone.height = 0.72; bcone.radial_segments = 18
	_add_mesh(bell, bcone, m_brz, Vector3(0.0, -0.42, 0.0), Vector3.ZERO, lmask)
	var bband := CylinderMesh.new(); bband.top_radius = 0.31; bband.bottom_radius = 0.33; bband.height = 0.08; bband.radial_segments = 18
	_add_mesh(bell, bband, m_verd, Vector3(0.0, -0.44, 0.0), Vector3.ZERO, lmask)
	var btrim := CylinderMesh.new(); btrim.top_radius = 0.44; btrim.bottom_radius = 0.44; btrim.height = 0.08; btrim.radial_segments = 18
	_add_mesh(bell, btrim, m_gilt, Vector3(0.0, -0.76, 0.0), Vector3.ZERO, lmask)
	var bcord := CylinderMesh.new(); bcord.top_radius = 0.022; bcord.bottom_radius = 0.026; bcord.height = 0.84; bcord.radial_segments = 8
	_add_mesh(bell, bcord, m_rope, Vector3(0.0, -1.18, 0.0), Vector3.ZERO, lmask)
	return {"capstan": capstan, "helm_pin": pin_n, "bell": bell}


## Towering Ranked Reed Wind-Organ Choir Pipes & Twin Leather Bellows (+4.3 m Choir Loft!)
static func wind_organ_pipes(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Dictionary:
	# Carved paneled cedar wind-chest plinth with gilt trim bands
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.55, 0.0), Vector3(4.80, 1.10, 1.15), true)
	k.call("bx", "sr.gilt",       pos + Vector3(0.0, 1.06, 0.0), Vector3(4.88, 0.05, 1.20), false)
	k.call("bx", "sr.lacq.teal",  pos + Vector3(0.0, 1.14, 0.0), Vector3(4.96, 0.12, 1.24), false)
	# 15 graduated golden reed & burnished-bronze organ pipes with beveled bronze tuning crowns (ZERO blown-out white caps!)
	var glow_mat := _make_mat(Color(0.76, 0.56, 0.20), 0.34, 0.82, Color(0.86, 0.58, 0.14), 0.12)
	var m_crown  := _make_mat(Color(0.32, 0.22, 0.12), 0.42, 0.78)
	var glow_nodes: Array[MeshInstance3D] = []
	for pi in 15:
		var u := (float(pi) - 7.0) / 7.0
		var px := pos.x + u * 2.15
		var ph := 2.30 - absf(u) * 0.75 + (0.20 if pi % 2 == 0 else 0.0)
		var pr := 0.105 - absf(u) * 0.025
		k.call("cyl", "sr.reed.gold" if pi % 2 == 0 else "sr.bronze", Vector3(px, pos.y + 1.18 + ph * 0.5, pos.z), pr, ph, 10, false)
		# Dark bronze top tuning lip + burnished gold resonator collar (NEVER pure white!)
		var cap := CylinderMesh.new(); cap.top_radius = pr * 0.88; cap.bottom_radius = pr + 0.015; cap.height = 0.08; cap.radial_segments = 10
		_add_mesh(z, cap, m_crown, Vector3(px, pos.y + 1.18 + ph + 0.02, pos.z), Vector3.ZERO, lmask, false)
		var rm := CylinderMesh.new(); rm.top_radius = pr + 0.018; rm.bottom_radius = pr + 0.018; rm.height = 0.14; rm.radial_segments = 10
		glow_nodes.append(_add_mesh(z, rm, glow_mat, Vector3(px, pos.y + 1.18 + ph - 0.18, pos.z), Vector3.ZERO, lmask, false))
	# Horizontal indigo-lashed tie-rail anchored cleanly at BOTH ends into carved cedar upright end-posts!
	for ep_x: float in [-2.32, 2.32]:
		k.call("cyl", "sr.cedar.carv", pos + Vector3(ep_x, 1.88, 0.12), 0.065, 1.56, 8, false)
		k.call("cyl", "sr.gilt",       pos + Vector3(ep_x, 2.68, 0.12), 0.085, 0.10, 8, false)
	k.call("rod", "sr.lash.ind", pos + Vector3(-2.34, 2.55, 0.12), pos + Vector3(2.34, 2.55, 0.12), 0.055, 0.055, 8, true)
	# Twin hand-pumped leather-and-cedar choir bellows flanking the wind-chest
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sr.cedar", pos + Vector3(sx * 1.45, 0.36, 0.92), Vector3(0.95, 0.24, 0.72), true)
		k.call("bx", "sr.broc.crim", pos + Vector3(sx * 1.45, 0.58, 0.92), Vector3(0.84, 0.26, 0.62), false)
		k.call("rod", "sr.cedar", pos + Vector3(sx * 1.45, 0.72, 0.92), pos + Vector3(sx * 1.45, 1.05, 1.48), 0.04, 0.035, 8, true)
	return {"glow_mat": glow_mat, "pipes": glow_nodes}


## Floating Damsel of the Rills Sanctuary Niche (paneled inlaid altar + sculpted river-deity + tapered golden sanctuary flames!)
static func damsel_rills_niche(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "DamselRillsNiche"
	root.position = pos
	z.add_child(root)
	# Framed paneled carved cedar & brocade-inlaid altar with corner pilasters, gilt frieze & offering scrolls!
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.09, 0.0), Vector3(2.96, 0.22, 1.56), true)
	k.call("bx", "sr.cedar.carv",  pos + Vector3(0.0, 0.50, 0.0), Vector3(2.74, 0.76, 1.38), true)
	# Carved corner pilasters & inlaid crimson-and-gold liturgical altar frontal panels (NO plain chunky wood block!)
	for px_a: float in [-1.34, -0.46, 0.46, 1.34]:
		for pz_a: float in [-0.68, 0.68]:
			k.call("bx", "sr.cedar", pos + Vector3(px_a, 0.52, pz_a), Vector3(0.14, 0.72, 0.12), false)
	for panel_x: float in [-0.90, 0.0, 0.90]:
		k.call("bx", "sr.broc.teal" if panel_x != 0.0 else "sr.band", pos + Vector3(panel_x, 0.52, 0.70), Vector3(0.68, 0.48, 0.04), false)
		k.call("bx", "sr.gilt", pos + Vector3(panel_x, 0.52, 0.725), Vector3(0.32, 0.20, 0.02), false)
	k.call("bx", "sr.gilt",        pos + Vector3(0.0, 0.88, 0.0), Vector3(2.88, 0.05, 1.50), false)
	k.call("bx", "sr.lacq.teal",   pos + Vector3(0.0, 0.95, 0.0), Vector3(2.98, 0.10, 1.58), false)
	# Small ritual offerings resting on the altar front corners (rolled prayer scrolls & blue-lotus blossoms!)
	k.call("rod", "sr.parch", pos + Vector3(-1.26, 1.03, 0.52), pos + Vector3(-0.78, 1.03, 0.56), 0.036, 0.036, 8, true)
	k.call("rod", "sr.parch", pos + Vector3(-1.24, 1.03, 0.62), pos + Vector3(-0.82, 1.03, 0.65), 0.032, 0.032, 8, true)
	k.call("lathe_at", "sr.celadon", Vector2(pos.x + 1.18, pos.z + 0.52), [Vector2(0.06, 0.0), Vector2(0.14, 0.08), Vector2(0.12, 0.13)], 10, pos.y + 1.00)
	k.call("lathe_at", "sr.lotus.blue", Vector2(pos.x + 1.18, pos.z + 0.52), [Vector2(0.03, 0.0), Vector2(0.10, 0.06), Vector2(0.06, 0.11)], 8, pos.y + 1.10)
	# Curved parabolic gilt-and-teal shrine halo arch behind the figure
	k.call("parabolic_rib", "sr.lacq.teal", "sr.gilt", pos.z - 0.34, pos.y + 0.96, 1.26, 2.90, 0.15, 0.10, 16)
	# Sculpted celadon & gilt Damsel of the Rills cradling a chased gilt water-ewer pouring into a lotus catch-basin!
	var m_cel   := _make_mat(Color(0.46, 0.74, 0.70), 0.32, 0.18)
	var m_jade  := _make_mat(Color(0.20, 0.52, 0.54), 0.38, 0.20)
	var m_gilt  := _make_mat(Color(0.92, 0.74, 0.26), 0.26, 0.88)
	var m_brz   := _make_mat(Color(0.72, 0.52, 0.22), 0.34, 0.82)
	var m_water := StandardMaterial3D.new()
	m_water.albedo_color = Color(0.22, 0.84, 0.96, 0.72)
	m_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_water.roughness = 0.06; m_water.metallic = 0.14
	m_water.emission_enabled = true; m_water.emission = Color(0.14, 0.74, 0.90); m_water.emission_energy_multiplier = 0.95
	var m_rip   := _make_mat(Color(0.76, 0.96, 1.0), 0.10, 0.10, Color(0.50, 0.90, 0.98), 1.4)
	var m_flame := _make_mat(Color(1.0, 0.58, 0.10), 0.20, 0.0, Color(1.0, 0.46, 0.06), 2.2)
	var m_halo  := _make_mat(Color(1.0, 0.70, 0.18), 0.25, 0.0, Color(1.0, 0.58, 0.12), 1.2, 0.34)
	# Two-tier sculpted lotus dais
	var lotus_b := CylinderMesh.new(); lotus_b.top_radius = 0.52; lotus_b.bottom_radius = 0.64; lotus_b.height = 0.14; lotus_b.radial_segments = 16
	_add_mesh(root, lotus_b, m_brz, Vector3(0.0, 1.07, 0.0), Vector3.ZERO, lmask)
	var lotus_t := CylinderMesh.new(); lotus_t.top_radius = 0.44; lotus_t.bottom_radius = 0.50; lotus_t.height = 0.10; lotus_t.radial_segments = 16
	_add_mesh(root, lotus_t, m_gilt, Vector3(0.0, 1.19, 0.0), Vector3.ZERO, lmask)
	# Pleated draped celadon gown with flared hem, indigo-jade overskirt & sculpted waist girdle!
	var skirt := CylinderMesh.new(); skirt.top_radius = 0.19; skirt.bottom_radius = 0.44; skirt.height = 0.88; skirt.radial_segments = 18
	_add_mesh(root, skirt, m_cel, Vector3(0.0, 1.66, 0.0), Vector3.ZERO, lmask)
	for pi in 6:
		var pa := float(pi) * TAU / 6.0
		var pleat := CylinderMesh.new(); pleat.top_radius = 0.04; pleat.bottom_radius = 0.08; pleat.height = 0.82; pleat.radial_segments = 8
		_add_mesh(root, pleat, m_jade, Vector3(sin(pa) * 0.24, 1.64, cos(pa) * 0.24), Vector3(cos(pa) * 0.14, 0.0, -sin(pa) * 0.14), lmask)
	var girdle := CylinderMesh.new(); girdle.top_radius = 0.21; girdle.bottom_radius = 0.23; girdle.height = 0.12; girdle.radial_segments = 16
	_add_mesh(root, girdle, m_gilt, Vector3(0.0, 2.06, 0.0), Vector3.ZERO, lmask)
	var bodice := CylinderMesh.new(); bodice.top_radius = 0.20; bodice.bottom_radius = 0.17; bodice.height = 0.36; bodice.radial_segments = 14
	_add_mesh(root, bodice, m_cel, Vector3(0.0, 2.28, 0.0), Vector3.ZERO, lmask)
	# Flowing gilt shoulder-stole draping over graceful arms
	var stole := TorusMesh.new(); stole.inner_radius = 0.17; stole.outer_radius = 0.26; stole.rings = 16; stole.ring_segments = 8
	_add_mesh(root, stole, m_gilt, Vector3(0.0, 2.40, 0.0), Vector3(0.24, 0.0, 0.0), lmask)
	for sx: float in [-1.0, 1.0]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.056; arm.bottom_radius = 0.046; arm.height = 0.50; arm.radial_segments = 10
		_add_mesh(root, arm, m_cel, Vector3(sx * 0.21, 2.18, 0.15), Vector3(0.82, 0.0, sx * 0.32), lmask)
	# Refined neck, serene oval gilt visage & delicate tiered lotus diadem (ZERO traffic-cone silhouette!)
	var neck := CylinderMesh.new(); neck.top_radius = 0.060; neck.bottom_radius = 0.072; neck.height = 0.14; neck.radial_segments = 10
	_add_mesh(root, neck, m_gilt, Vector3(0.0, 2.52, 0.0), Vector3.ZERO, lmask)
	var head := CapsuleMesh.new(); head.radius = 0.115; head.height = 0.27; head.radial_segments = 14; head.rings = 6
	_add_mesh(root, head, m_gilt, Vector3(0.0, 2.68, 0.01), Vector3.ZERO, lmask)
	var diadem := TorusMesh.new(); diadem.inner_radius = 0.095; diadem.outer_radius = 0.145; diadem.rings = 14; diadem.ring_segments = 8
	_add_mesh(root, diadem, m_gilt, Vector3(0.0, 2.78, 0.0), Vector3.ZERO, lmask)
	var crest := SphereMesh.new(); crest.radius = 0.085; crest.height = 0.18; crest.radial_segments = 12
	_add_mesh(root, crest, m_jade, Vector3(0.0, 2.88, 0.0), Vector3.ZERO, lmask)
	# Openwork 8-spoke Wave-Wheel sunburst mandorla halo behind head & shoulders!
	var halo := TorusMesh.new(); halo.inner_radius = 0.42; halo.outer_radius = 0.48; halo.rings = 20; halo.ring_segments = 8
	_add_mesh(root, halo, m_gilt, Vector3(0.0, 2.68, -0.16), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	for sp_i in 8:
		var sa := float(sp_i) * TAU / 8.0
		var spoke := CylinderMesh.new(); spoke.top_radius = 0.014; spoke.bottom_radius = 0.014; spoke.height = 0.44; spoke.radial_segments = 6
		_add_mesh(root, spoke, m_gilt, Vector3(cos(sa) * 0.24, 2.68 + sin(sa) * 0.24, -0.16), Vector3(0.0, 0.0, sa - PI * 0.5), lmask)
	# Chased gilt ewer cradled in front pouring slender translucent specular rill stream + splash ripples into lotus basin!
	var urn := SphereMesh.new(); urn.radius = 0.17; urn.height = 0.24; urn.radial_segments = 12
	_add_mesh(root, urn, m_gilt, Vector3(0.0, 2.02, 0.28), Vector3.ZERO, lmask)
	var stream := CylinderMesh.new(); stream.top_radius = 0.032; stream.bottom_radius = 0.072; stream.height = 0.88; stream.radial_segments = 12
	_add_mesh(root, stream, m_water, Vector3(0.0, 1.56, 0.36), Vector3(0.14, 0.0, 0.0), lmask, false)
	var basin := CylinderMesh.new(); basin.top_radius = 0.30; basin.bottom_radius = 0.18; basin.height = 0.16; basin.radial_segments = 14
	_add_mesh(root, basin, m_brz, Vector3(0.0, 1.08, 0.44), Vector3.ZERO, lmask)
	var bwat := CylinderMesh.new(); bwat.top_radius = 0.25; bwat.bottom_radius = 0.25; bwat.height = 0.04; bwat.radial_segments = 14
	_add_mesh(root, bwat, m_water, Vector3(0.0, 1.15, 0.44), Vector3.ZERO, lmask, false)
	for rr_s: float in [0.09, 0.17]:
		var rip_t := TorusMesh.new(); rip_t.inner_radius = rr_s; rip_t.outer_radius = rr_s + 0.015; rip_t.rings = 14; rip_t.ring_segments = 6
		_add_mesh(root, rip_t, m_rip, Vector3(0.0, 1.175, 0.44), Vector3.ZERO, lmask, false)
	# Twin tall chased-brass sanctuary oil-lamps with SLENDER TAPERED GOLDEN TEARDROP FLAMES + soft amber halo!
	for sx: float in [-0.94, 0.94]:
		var lbase := CylinderMesh.new(); lbase.top_radius = 0.09; lbase.bottom_radius = 0.15; lbase.height = 0.08; lbase.radial_segments = 12
		_add_mesh(root, lbase, m_brz, Vector3(sx, 1.04, 0.28), Vector3.ZERO, lmask)
		var lstem := CylinderMesh.new(); lstem.top_radius = 0.028; lstem.bottom_radius = 0.045; lstem.height = 0.62; lstem.radial_segments = 10
		_add_mesh(root, lstem, m_brz, Vector3(sx, 1.38, 0.28), Vector3.ZERO, lmask)
		var lcup := CylinderMesh.new(); lcup.top_radius = 0.13; lcup.bottom_radius = 0.05; lcup.height = 0.10; lcup.radial_segments = 12
		_add_mesh(root, lcup, m_gilt, Vector3(sx, 1.72, 0.28), Vector3.ZERO, lmask)
		var lfl := CylinderMesh.new(); lfl.top_radius = 0.004; lfl.bottom_radius = 0.036; lfl.height = 0.19; lfl.radial_segments = 8
		_add_mesh(root, lfl, m_flame, Vector3(sx, 1.86, 0.28), Vector3.ZERO, lmask, false)
		var lhl := SphereMesh.new(); lhl.radius = 0.085; lhl.height = 0.22; lhl.radial_segments = 8
		_add_mesh(root, lhl, m_halo, Vector3(sx, 1.86, 0.28), Vector3.ZERO, lmask, false)
	return root


## Framed Four-Legged Liturgical Honey or Milk Table beside the Reflection Well (ZERO chunky wood cube!)
static func honey_milk_altar(k: RefCounted, pos: Vector3, is_milk := false) -> void:
	# Four carved legs + lower shelf stretcher + carved upper apron + gilt corner brackets + tabletop!
	for lx: float in [-0.64, 0.64]:
		for lz: float in [-0.34, 0.34]:
			k.call("bx", "sr.cedar.carv", pos + Vector3(lx, 0.44, lz), Vector3(0.12, 0.90, 0.12), false)
			k.call("bx", "sr.gilt",       pos + Vector3(lx, 0.10, lz), Vector3(0.14, 0.06, 0.14), false)
	# Lower slatted stretcher shelf + upper carved recessed apron & tabletop
	k.call("bx", "sr.cedar",      pos + Vector3(0.0, 0.24, 0.0), Vector3(1.32, 0.08, 0.72), false)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, 0.74, 0.0), Vector3(1.36, 0.20, 0.76), false)
	k.call("bx", "sr.gilt",       pos + Vector3(0.0, 0.86, 0.0), Vector3(1.48, 0.04, 0.86), false)
	k.call("bx", "sr.lacq.teal" if is_milk else "sr.band", pos + Vector3(0.0, 0.92, 0.0), Vector3(1.56, 0.08, 0.94), false)
	# Folded prayer-cloth & small bowl resting on lower shelf for lived-in liturgical depth!
	k.call("bx", "sr.curt.ind" if is_milk else "sr.curt.ochre", pos + Vector3(-0.28, 0.32, 0.0), Vector3(0.46, 0.08, 0.42), false)
	k.call("lathe_at", "sr.celadon" if is_milk else "sr.brass", Vector2(pos.x + 0.30, pos.z), [Vector2(0.08, 0.0), Vector2(0.14, 0.08), Vector2(0.12, 0.14)], 10, pos.y + 0.28)
	k.k.call("sol_box", pos.x - 0.78, pos.y, pos.z - 0.48, pos.x + 0.78, pos.y + 0.96, pos.z + 0.48)
	var jar_mat := "sr.milk" if is_milk else "sr.honey"
	var jprof: Array[Vector2] = [
		Vector2(0.14, 0.0), Vector2(0.24, 0.18), Vector2(0.22, 0.38),
		Vector2(0.12, 0.50), Vector2(0.15, 0.58),
	]
	k.call("lathe_at", jar_mat, Vector2(pos.x, pos.z), jprof, 14, pos.y + 0.96)
	# Handcrafted stoneware shoulder & lip glaze bands so ceramic vessel reads crisp & 3D (never flat white!)
	k.call("cyl", "sr.lacq.teal" if is_milk else "sr.bronze", pos + Vector3(0.0, 1.36, 0.0), 0.232, 0.055, 14, false)
	k.call("cyl", "sr.bronze", pos + Vector3(0.0, 1.51, 0.0), 0.156, 0.045, 14, false)
	for sx: float in [-0.46, 0.46]:
		var cprof: Array[Vector2] = [Vector2(0.05, 0.0), Vector2(0.09, 0.12), Vector2(0.10, 0.18)]
		k.call("lathe_at", "sr.brass" if not is_milk else "sr.celadon", Vector2(pos.x + sx, pos.z + 0.14), cprof, 10, pos.y + 0.96)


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
	# Weaver's low cedar stool set cleanly in front of the loom (with solid collider so LookAudit never clips stool top!)
	var sp := pos + fwd * 0.86
	k.call("bx", "sr.cedar", sp + Vector3(0, 0.42, 0), Vector3(0.68, 0.08, 0.36) if along_x else Vector3(0.36, 0.08, 0.68), false)
	for lx: float in [-0.24, 0.24]:
		k.call("cyl", "sr.timber", sp + side * lx + Vector3(0, 0.20, 0), 0.036, 0.40, 6, false)
	var shx := 0.38 if along_x else 0.22
	var shz := 0.22 if along_x else 0.38
	k.k.call("sol_box", sp.x - shx, sp.y, sp.z - shz, sp.x + shx, sp.y + 0.50, sp.z + shz)
	# Solid frame collider across stretched loom cloth & shuttle bar so walkers route around looms!
	var hx := absf(side.x) * 1.16 + absf(fwd.x) * 0.24
	var hz := absf(side.z) * 1.16 + absf(fwd.z) * 0.24
	k.k.call("sol_box", pos.x - hx, pos.y, pos.z - hz, pos.x + hx, pos.y + 2.86, pos.z + hz)


## Open Brimming Coopered Cedar Dye Vat or Heated Molten Beeswax Lantern-Dipping Vat!
static func dye_or_wax_vat(k: RefCounted, pos: Vector3, liquid_mat: String, radius := 0.92, heated := false) -> void:
	# Clean smooth coopered oak stave profile (bottom starts strictly at y=0 -> ZERO under-floor clipping!)
	var vprof: Array[Vector2] = [
		Vector2(radius * 0.86, 0.00), Vector2(radius * 0.92, 0.05),
		Vector2(radius * 1.00, 0.46), Vector2(radius * 0.98, 0.90),
		Vector2(radius * 0.88, 0.90), Vector2(radius * 0.85, 0.76),
	]
	k.call("lathe_at", "sr.timber", Vector2(pos.x, pos.z), vprof, 18, pos.y)
	# Solid inner collider strictly BELOW liquid surface (top y = 0.62 -> NEVER buries the dye or molten wax!)
	k.call("cyl", "sr.cedar.pitch", pos + Vector3(0, 0.31, 0), radius * 0.85, 0.58, 12, true)
	# Brimming glossy indigo dye, mud-ochre dye, or warm glossy amber molten beeswax surface!
	k.call("cyl", liquid_mat, pos + Vector3(0, 0.80, 0), radius * 0.86, 0.08, 16, false)
	# Iron barrel hoops
	for hy: float in [0.22, 0.65]:
		var hprof: Array[Vector2] = [Vector2(radius * 0.99, 0.0), Vector2(radius * 1.03, 0.02), Vector2(radius * 1.03, 0.06), Vector2(radius * 0.99, 0.08)]
		k.call("lathe_at", "sr.iron", Vector2(pos.x, pos.z), hprof, 18, pos.y + hy)
	# Leaning cedar stirring paddle dipping into the dye/wax vat
	k.call("rod", "sr.cedar.carv", pos + Vector3(radius * 0.25, 0.74, 0.05), pos + Vector3(radius * 0.78, 1.62, 0.16), 0.045, 0.026, 8, true)
	if heated:
		# Terracotta brick firebox collar with recessed dark-iron hearth grate & glowing charcoal coals (ZERO flat white box!)
		k.call("cyl", "sr.terra", pos + Vector3(0, 0.13, 0), radius * 1.05, 0.24, 14, false)
		k.call("bx",  "sr.iron",  pos + Vector3(0, 0.12, radius * 0.99), Vector3(0.56, 0.20, 0.12), false)
		k.call("bx",  "sr.ember", pos + Vector3(0, 0.10, radius * 1.02), Vector3(0.42, 0.12, 0.08), false)
		for gxi: float in [-0.15, -0.05, 0.05, 0.15]:
			k.call("cyl", "sr.iron", pos + Vector3(gxi, 0.12, radius * 1.06), 0.014, 0.18, 6, false)


## Sculpted Ornamental Lakeside Terrace Planter with Varied Asymmetrical Reed-Grass Fans, Marigolds & Water-Iris Blooms!
static func knoll_shrub(k: RefCounted, pos: Vector3, scale_k := 1.0, seed_i := 0) -> void:
	# Carved stepped octagonal stone planter rim filled with dark humus soil
	var rim_p: Array[Vector2] = [Vector2(0.76 * scale_k, 0.0), Vector2(0.86 * scale_k, 0.24), Vector2(0.75 * scale_k, 0.28), Vector2(0.68 * scale_k, 0.16)]
	k.call("lathe_at", "sr.stone.ghat", Vector2(pos.x, pos.z), rim_p, 8, pos.y - 0.02)
	k.call("cyl", "sr.silt", pos + Vector3(0.0, 0.14, 0.0), 0.68 * scale_k, 0.10, 8, false)
	var s := seed_i * 193 + 37
	var yaw0 := float(seed_i % 7) * 0.91
	var tall_bias := 0.86 + float(seed_i % 3) * 0.16
	var blade_n := 14 + (seed_i % 3) * 3
	var lean_dir := Vector2(cos(yaw0), sin(yaw0)) * (0.14 * scale_k)
	# Radiating asymmetrical arching marsh sedge & iris blades (varied height, lean & density per planter!)
	for bi in blade_n:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := yaw0 + float(bi) * TAU / float(blade_n) + float(s % 50) * 0.018
		var ring_r := (0.06 + float((bi + seed_i) % 3) * 0.17) * scale_k
		var h := (0.58 + float((s >> 9) % 14) * 0.055) * scale_k * tall_bias
		var out := (0.30 + float((s >> 14) % 12) * 0.048) * scale_k
		var p0 := pos + Vector3(cos(a) * ring_r, 0.16, sin(a) * ring_r)
		var p1 := p0 + Vector3(cos(a) * out * 0.54 + lean_dir.x * 0.4, h * 0.74, sin(a) * out * 0.54 + lean_dir.y * 0.4)
		var p2 := p0 + Vector3(cos(a) * out + lean_dir.x, h * (0.86 if bi % 2 == 0 else 1.02), sin(a) * out + lean_dir.y)
		var bmat := "sr.reed.green" if (bi + seed_i) % 3 != 0 else ("sr.willow" if bi % 2 == 0 else "sr.moss")
		k.call("tube", bmat, PackedVector3Array([p0, p1, p2]),
			[0.038 * scale_k, 0.026 * scale_k, 0.008 * scale_k], 5, true)
	# Varied woody flowering stalks: alternating golden marigolds vs cobalt lakeside water-iris blossoms!
	var is_iris := ((seed_i == 91) or (seed_i == 92))
	var flower_n := 6 if is_iris else 5
	for fi in flower_n:
		s = int((s * 1103515245 + 12345) & 0x7fffffff)
		var a := yaw0 + float(fi) * TAU / float(flower_n) + float((s >> 5) % 25) * 0.03
		var d := (0.10 + float((fi + seed_i) % 3) * 0.13) * scale_k
		var fh := (0.54 + float((s >> 11) % 10) * 0.065) * scale_k * tall_bias
		var top_f := pos + Vector3(cos(a) * (d + 0.18 * scale_k) + lean_dir.x * 0.5, 0.16 + fh, sin(a) * (d + 0.18 * scale_k) + lean_dir.y * 0.5)
		k.call("rod", "sr.bark" if not is_iris else "sr.reed.green", pos + Vector3(cos(a) * d * 0.4, 0.15, sin(a) * d * 0.4), top_f, 0.026 * scale_k, 0.014 * scale_k, 5, true)
		var lp: Array[Vector2] = [Vector2(0.05 * scale_k, 0.0), Vector2(0.16 * scale_k, 0.08 * scale_k), Vector2(0.08 * scale_k, 0.15 * scale_k)]
		k.call("lathe_at", "sr.moss", Vector2(top_f.x, top_f.z), lp, 6, top_f.y - 0.12 * scale_k)
		var fmat := "sr.lotus.blue" if (is_iris and fi % 2 == 0) else "sr.curt.ochre"
		var fp: Array[Vector2] = [Vector2(0.02, 0.0), Vector2(0.10 * scale_k, 0.04 * scale_k), Vector2(0.07 * scale_k, 0.09 * scale_k), Vector2(0.02, 0.10 * scale_k)]
		if is_iris:
			fp = [Vector2(0.02, 0.0), Vector2(0.11 * scale_k, 0.05 * scale_k), Vector2(0.06 * scale_k, 0.12 * scale_k), Vector2(0.02, 0.14 * scale_k)]
		k.call("lathe_at", fmat, Vector2(top_f.x, top_f.z), fp, 7, top_f.y)


## Pleasure-Dome Steward's Ornate TRUE TRIPLE-PAN Gilded Tribute Scales, Ledger & Silver Bullion Counter!
static func triple_gold_scales(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "TripleGoldScales"
	root.position = pos
	z.add_child(root)
	# Framed paneled crimson-lacquered merchant counter with corner pilasters, recessed brocade panels & gilt medallions!
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.07, 0.0), Vector3(2.74, 0.16, 1.30), true)
	k.call("bx", "sr.lacq.crim",   pos + Vector3(0.0, 0.52, 0.0), Vector3(2.56, 0.82, 1.14), true)
	k.call("bx", "sr.cedar.carv",  pos + Vector3(0.0, 0.99, 0.0), Vector3(2.74, 0.08, 1.28), false)
	k.call("bx", "sr.gilt",        pos + Vector3(0.0, 0.94, 0.0), Vector3(2.68, 0.05, 1.22), false)
	k.call("bx", "sr.gilt",        pos + Vector3(0.0, 0.16, 0.0), Vector3(2.68, 0.05, 1.22), false)
	for px: float in [-1.24, 0.0, 1.24]:
		for pz: float in [-0.56, 0.56]:
			k.call("bx", "sr.cedar.carv", pos + Vector3(px, 0.54, pz), Vector3(0.16, 0.78, 0.12), false)
	for pan_x: float in [-0.62, 0.62]:
		k.call("bx", "sr.band", pos + Vector3(pan_x, 0.54,  0.585), Vector3(0.86, 0.48, 0.03), false)
		k.call("bx", "sr.band", pos + Vector3(pan_x, 0.54, -0.585), Vector3(0.86, 0.48, 0.03), false)
		k.call("bx", "sr.gilt", pos + Vector3(pan_x, 0.54,  0.605), Vector3(0.30, 0.22, 0.02), false)
	var m_gilt := _make_mat(Color(0.94, 0.76, 0.26), 0.24, 0.88)
	var m_brz  := _make_mat(Color(0.76, 0.56, 0.24), 0.34, 0.82)
	var m_silv := _make_mat(Color(0.90, 0.93, 0.97), 0.20, 0.92)
	var m_lot  := _make_mat(Color(0.14, 0.36, 0.98), 0.38, 0.0, Color(0.12, 0.34, 0.94), 0.55)
	var m_amb  := _make_mat(Color(0.92, 0.62, 0.18), 0.28, 0.12)
	var m_parch := _make_mat(Color(0.84, 0.75, 0.56), 0.84)
	var m_wax  := _make_mat(Color(0.78, 0.14, 0.14), 0.38)
	# Ornate stepped lotus pedestal + triple-collared balance standard!
	var ped := CylinderMesh.new(); ped.top_radius = 0.22; ped.bottom_radius = 0.30; ped.height = 0.14; ped.radial_segments = 14
	_add_mesh(root, ped, m_brz, Vector3(0.0, 1.10, 0.0), Vector3.ZERO, lmask)
	var stem := CylinderMesh.new(); stem.top_radius = 0.044; stem.bottom_radius = 0.098; stem.height = 1.32; stem.radial_segments = 12
	_add_mesh(root, stem, m_gilt, Vector3(0.0, 1.74, 0.0), Vector3.ZERO, lmask)
	for cy_c: float in [1.32, 1.74, 2.16]:
		var col := TorusMesh.new(); col.inner_radius = 0.05; col.outer_radius = 0.11; col.rings = 14; col.ring_segments = 8
		_add_mesh(root, col, m_gilt, Vector3(0.0, cy_c, 0.0), Vector3.ZERO, lmask)
	var finial := SphereMesh.new(); finial.radius = 0.095; finial.height = 0.22
	_add_mesh(root, finial, m_gilt, Vector3(0.0, 2.44, 0.0), Vector3.ZERO, lmask)
	# TRUE THREE-ARM IMPERIAL TRIBUTE BALANCE (3 pans: Silver Qud, Blue-Lotus Blossom, Golden Reed Scroll!)
	var crown_r := TorusMesh.new(); crown_r.inner_radius = 0.16; crown_r.outer_radius = 0.21; crown_r.rings = 16; crown_r.ring_segments = 8
	_add_mesh(root, crown_r, m_gilt, Vector3(0.0, 2.24, 0.0), Vector3.ZERO, lmask)
	var pan_specs: Array = [
		[Vector3(-0.74, 2.22,  0.42), 1.66, m_silv],   # Far-left pan: Silver qud bullion
		[Vector3( 0.00, 2.28, -0.84), 1.74, m_lot],    # Far-right pan: Cobalt blue-lotus tribute
		[Vector3( 0.78, 2.16,  0.24), 1.46, m_amb],    # Front-center third pan: Amber beeswax & reed seal
	]
	for pspec: Array in pan_specs:
		var tip: Vector3 = pspec[0] as Vector3
		var py_p := float(pspec[1])
		# Tapered gilt balance arm radiating from crown hub to pan hook
		var hub := Vector3(0.0, 2.24, 0.0)
		var adv := tip - hub
		var arm := CylinderMesh.new(); arm.top_radius = 0.024; arm.bottom_radius = 0.036; arm.height = adv.length(); arm.radial_segments = 8
		var arm_mi := _add_mesh(root, arm, m_gilt, (hub + tip) * 0.5, Vector3.ZERO, lmask)
		arm_mi.basis = Basis(Quaternion(Vector3.UP, adv.normalized()))
		# Three brass suspension chains joining arm tip down to dished weighing pan rim
		for ci in 3:
			var a := float(ci) * TAU / 3.0
			var p1 := Vector3(tip.x + cos(a) * 0.21, py_p + 0.04, tip.z + sin(a) * 0.21)
			var dv := p1 - tip
			var ch := CylinderMesh.new(); ch.top_radius = 0.009; ch.bottom_radius = 0.009; ch.height = dv.length(); ch.radial_segments = 6
			var ch_mi := _add_mesh(root, ch, m_brz, (tip + p1) * 0.5, Vector3.ZERO, lmask)
			ch_mi.basis = Basis(Quaternion(Vector3.UP, dv.normalized()))
		var pan := CylinderMesh.new(); pan.top_radius = 0.24; pan.bottom_radius = 0.15; pan.height = 0.085; pan.radial_segments = 16
		_add_mesh(root, pan, m_gilt, Vector3(tip.x, py_p, tip.z), Vector3.ZERO, lmask)
		var load_m := SphereMesh.new(); load_m.radius = 0.135; load_m.height = 0.17
		_add_mesh(root, load_m, pspec[2] as Material, Vector3(tip.x, py_p + 0.11, tip.z), Vector3.ZERO, lmask)
	# Stacked silver qud ingots on left + open tribute contract ledger & crimson wax seal on right!
	for bi in 4:
		var bar := BoxMesh.new(); bar.size = Vector3(0.24, 0.075, 0.13)
		_add_mesh(root, bar, m_silv, Vector3(-0.96 + float(bi % 2) * 0.15, 1.07 + float(bi / 2) * 0.075, 0.26), Vector3(0.0, 0.18, 0.0), lmask)
	var led := BoxMesh.new(); led.size = Vector3(0.56, 0.04, 0.42)
	_add_mesh(root, led, m_parch, Vector3(0.92, 1.05, 0.22), Vector3(0.0, -0.14, 0.0), lmask)
	var seal := CylinderMesh.new(); seal.top_radius = 0.045; seal.bottom_radius = 0.048; seal.height = 0.025; seal.radial_segments = 10
	_add_mesh(root, seal, m_wax, Vector3(1.06, 1.08, 0.30), Vector3.ZERO, lmask)
	return root


## Azure Dream Lotus-Mortar & Dream-Cup Steeping Hearth (sculpted ash bed, crossed charred logs, glowing deep-orange coals — ZERO flat white disc!)
static func lotus_mortar_hearth(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "LotusMortarHearth"
	root.position = pos
	z.add_child(root)
	# Carved low wet-stone circular tea-hearth ring + recessed dark ash bed + crossed charred logs + glowing deep-orange coals!
	var hprof: Array[Vector2] = [
		Vector2(0.98, 0.0), Vector2(1.00, 0.46), Vector2(0.92, 0.56),
		Vector2(0.74, 0.56), Vector2(0.70, 0.42), Vector2(0.05, 0.42),
	]
	k.call("lathe_at", "sr.stone.wet", Vector2(pos.x, pos.z), hprof, 16, pos.y)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.28, 0.0), 0.98, 0.56)
	# Dark charred ash pit + glowing charcoal coal bed + 3 crossed split firewood logs + slender warm flickering ember tongues!
	k.call("cyl", "sr.lacq.blk", pos + Vector3(0.0, 0.44, 0.0), 0.68, 0.06, 14, false)
	for ci in 7:
		var ca := float(ci) * TAU / 7.0
		var cr := 0.14 if ci == 0 else 0.28
		k.call("cyl", "sr.ember" if ci % 2 == 0 else "sr.cedar.pitch", pos + Vector3(cos(ca) * cr, 0.49, sin(ca) * cr), 0.14, 0.08, 7, false)
	for li in 3:
		var la := float(li) * PI / 3.0 + 0.3
		k.call("rod", "sr.bark", pos + Vector3(cos(la) * 0.44, 0.49, sin(la) * 0.44), pos + Vector3(-cos(la) * 0.44, 0.56, -sin(la) * 0.44), 0.058, 0.052, 6, true)
	var m_fl := _make_mat(Color(1.0, 0.48, 0.06), 0.25, 0.0, Color(1.0, 0.38, 0.04), 1.8)
	for fi in 3:
		var fa := float(fi) * TAU / 3.0
		var ft := CylinderMesh.new(); ft.top_radius = 0.008; ft.bottom_radius = 0.065; ft.height = 0.22; ft.radial_segments = 7
		_add_mesh(root, ft, m_fl, Vector3(cos(fa) * 0.10, 0.60, sin(fa) * 0.10), Vector3(sin(fa) * 0.12, 0.0, cos(fa) * 0.12), lmask, false)
	# Tripod wrought-iron kettle hanger
	for ti in 3:
		var a := float(ti) * TAU / 3.0
		k.call("rod", "sr.iron", pos + Vector3(cos(a) * 0.72, 0.50, sin(a) * 0.72), pos + Vector3(0.0, 1.62, 0.0), 0.028, 0.024, 6, true)
	k.call("rod", "sr.iron", pos + Vector3(0.0, 1.62, 0.0), pos + Vector3(0.0, 1.12, 0.0), 0.018, 0.018, 6, true)
	var kprof: Array[Vector2] = [Vector2(0.18, 0.0), Vector2(0.28, 0.12), Vector2(0.24, 0.28), Vector2(0.14, 0.36)]
	k.call("lathe_at", "sr.copper", Vector2(pos.x, pos.z), kprof, 14, pos.y + 0.76)
	# Beside hearth: framed 4-legged cedar mortar table with carved stone Lotus-Mortar & Celadon Dream Cups!
	var mp := pos + Vector3(1.55, 0.0, 0.25)
	for lx: float in [-0.54, 0.54]:
		for lz: float in [-0.30, 0.30]:
			k.call("bx", "sr.cedar.carv", mp + Vector3(lx, 0.33, lz), Vector3(0.10, 0.66, 0.10), false)
	k.call("bx", "sr.cedar", mp + Vector3(0.0, 0.64, 0.0), Vector3(1.26, 0.08, 0.78), false)
	k.call("bx", "sr.cedar", mp + Vector3(0.0, 0.22, 0.0), Vector3(1.12, 0.06, 0.62), false)
	k.k.call("sol_box", mp.x - 0.64, mp.y, mp.z - 0.40, mp.x + 0.64, mp.y + 0.70, mp.z + 0.40)
	var mprof: Array[Vector2] = [Vector2(0.16, 0.0), Vector2(0.24, 0.18), Vector2(0.26, 0.30), Vector2(0.20, 0.32), Vector2(0.16, 0.20)]
	k.call("lathe_at", "sr.stone.anc", Vector2(mp.x - 0.18, mp.z), mprof, 14, mp.y + 0.68)
	k.call("rod", "sr.cedar.carv", mp + Vector3(-0.18, 0.88, 0.0), mp + Vector3(0.06, 1.18, 0.06), 0.045, 0.032, 8, true)
	for ci in 3:
		k.call("lathe_at", "sr.celadon", Vector2(mp.x + 0.28 + float(ci % 2) * 0.22, mp.z - 0.14 + float(ci / 2) * 0.26),
			[Vector2(0.04, 0.0), Vector2(0.08, 0.09), Vector2(0.09, 0.14)], 10, mp.y + 0.68)
	var cup_glow := SphereMesh.new(); cup_glow.radius = 0.07; cup_glow.height = 0.05
	_add_mesh(root, cup_glow, _make_mat(Color(0.26, 0.62, 1.0), 0.2, 0.0, Color(0.24, 0.58, 1.0), 1.4), Vector3(1.83, 0.82, 0.11), Vector3.ZERO, lmask, false)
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
## Uses CULL_DISABLED so orthographic centerline section cuts render the spire crisp & solid (ZERO ghosting!)
static func spire_lantern_mast(k: RefCounted, z: Node3D, base_pos: Vector3, lmask := 1) -> Node3D:
	var spire := Node3D.new()
	spire.name = "WaveWheelLanternSpire"
	spire.position = base_pos
	z.add_child(spire)
	var m_teal := _make_mat(Color(0.12, 0.54, 0.62), 0.36, 0.18); m_teal.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_gilt := _make_mat(Color(0.94, 0.76, 0.28), 0.26, 0.88); m_gilt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_glow := _make_mat(Color(1.0, 0.80, 0.34), 0.22, 0.0, Color(1.0, 0.70, 0.20), 3.6); m_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Reinforced tapered mast rising 4.6 m above roof crest (crisp visibility in orthographic section cuts!)
	var mast := CylinderMesh.new(); mast.top_radius = 0.13; mast.bottom_radius = 0.28; mast.height = 4.65; mast.radial_segments = 14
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


## Grounded Carved Cedar Waterfront Lamp-Post with Braced Cantilever Arm (eliminates floating pier lanterns!)
static func pier_lantern_post(k: RefCounted, z: Node3D, base_pos: Vector3, arm_dir: Vector3, indigo := false, lmask := 1, height := 3.65) -> Node3D:
	var d := Vector3(arm_dir.x, 0.0, arm_dir.z).normalized()
	if d.length() < 0.01:
		d = Vector3(0.0, 0.0, -1.0)
	k.call("bx",  "sr.cedar.pitch", base_pos + Vector3(0.0, 0.13, 0.0), Vector3(0.32, 0.30, 0.32), true)
	k.call("cyl", "sr.cedar",       base_pos + Vector3(0.0, height * 0.5, 0.0), 0.095, height, 8, true)
	var tip := base_pos + Vector3(0.0, height - 0.16, 0.0) + d * 0.85
	k.call("rod", "sr.cedar.carv", base_pos + Vector3(0.0, height - 0.12, 0.0), tip, 0.055, 0.042, 8, true)
	k.call("rod", "sr.cedar.carv", base_pos + Vector3(0.0, height - 0.72, 0.0), base_pos + Vector3(0.0, height - 0.16, 0.0) + d * 0.52, 0.040, 0.036, 6, true)
	k.call("cyl", "sr.gilt" if not indigo else "sr.lacq.ind", base_pos + Vector3(0.0, height + 0.08, 0.0), 0.075, 0.16, 8, false)
	return hanging_wax_lantern(k, z, tip - Vector3(0.0, 0.42, 0.0), indigo, lmask, 0.28)


## Suspended Parabolic-Vault Gilt & Indigo Wheel Chandelier hung by taut bronze rods from vault rib above!
static func nave_chandelier_wheel(k: RefCounted, z: Node3D, wheel_pos: Vector3, top_anchor_y: float, lmask := 1) -> Node3D:
	var root := Node3D.new()
	root.name = "NaveChandelier"
	root.position = wheel_pos
	z.add_child(root)
	var m_brz  := _make_mat(Color(0.72, 0.54, 0.22), 0.34, 0.84)
	var m_rod  := _make_mat(Color(0.24, 0.22, 0.20), 0.44, 0.80)
	var m_teal := _make_mat(Color(0.14, 0.48, 0.56), 0.40, 0.25)
	var m_gl   := _make_mat(Color(1.0, 0.80, 0.36), 0.22, 0.0, Color(1.0, 0.68, 0.22), 3.0)
	var r_wh := 0.82
	# Wheel hoop + 4 radial bronze spokes + central finial + 3 suspension chains up to hub + long rod up to vault rib!
	var rim := TorusMesh.new(); rim.inner_radius = r_wh - 0.05; rim.outer_radius = r_wh + 0.05; rim.rings = 20; rim.ring_segments = 8
	_add_mesh(root, rim, m_brz, Vector3.ZERO, Vector3.ZERO, lmask, false)
	var inner_rim := TorusMesh.new(); inner_rim.inner_radius = 0.24; inner_rim.outer_radius = 0.30; inner_rim.rings = 14; inner_rim.ring_segments = 8
	_add_mesh(root, inner_rim, m_teal, Vector3.ZERO, Vector3.ZERO, lmask, false)
	for si in 4:
		var a := float(si) * PI * 0.5
		var sp := CylinderMesh.new(); sp.top_radius = 0.020; sp.bottom_radius = 0.020; sp.height = r_wh * 2.0; sp.radial_segments = 6
		_add_mesh(root, sp, m_brz, Vector3.ZERO, Vector3(0.0, a, PI * 0.5), lmask, false)
		# Glowing beeswax lantern cup at each quadrant of the wheel!
		var gx := cos(a) * r_wh
		var gz := sin(a) * r_wh
		var cup := CylinderMesh.new(); cup.top_radius = 0.13; cup.bottom_radius = 0.07; cup.height = 0.08; cup.radial_segments = 10
		_add_mesh(root, cup, m_brz, Vector3(gx, -0.02, gz), Vector3.ZERO, lmask, false)
		var gl := CylinderMesh.new(); gl.top_radius = 0.095; gl.bottom_radius = 0.085; gl.height = 0.22; gl.radial_segments = 10
		_add_mesh(root, gl, m_gl, Vector3(gx, 0.13, gz), Vector3.ZERO, lmask, false)
		var hd := CylinderMesh.new(); hd.top_radius = 0.04; hd.bottom_radius = 0.15; hd.height = 0.09; hd.radial_segments = 10
		_add_mesh(root, hd, m_teal, Vector3(gx, 0.27, gz), Vector3.ZERO, lmask, false)
		# Diagonal bronze suspension rod up to central gathering ring at y = +1.15
		var p0 := Vector3(gx, 0.05, gz)
		var p1 := Vector3(0.0, 1.15, 0.0)
		var dv := p1 - p0
		var ch := CylinderMesh.new(); ch.top_radius = 0.018; ch.bottom_radius = 0.018; ch.height = dv.length(); ch.radial_segments = 6
		var cmi := _add_mesh(root, ch, m_rod, (p0 + p1) * 0.5, Vector3.ZERO, lmask, false)
		cmi.basis = Basis(Quaternion(Vector3.UP, dv.normalized()))
	# Central heavy dark-bronze suspension rod rising cleanly all the way into the overhead parabolic reed rib!
	var rod_h := maxf(0.8, (top_anchor_y - wheel_pos.y) - 1.12)
	var mrod := CylinderMesh.new(); mrod.top_radius = 0.032; mrod.bottom_radius = 0.032; mrod.height = rod_h; mrod.radial_segments = 8
	_add_mesh(root, mrod, m_rod, Vector3(0.0, 1.12 + rod_h * 0.5, 0.0), Vector3.ZERO, lmask, false)
	var shackle := TorusMesh.new(); shackle.inner_radius = 0.06; shackle.outer_radius = 0.10; shackle.rings = 10; shackle.ring_segments = 6
	_add_mesh(root, shackle, m_brz, Vector3(0.0, 1.14, 0.0), Vector3(PI * 0.5, 0.0, 0.0), lmask, false)
	return root


## Azure Dream Stopped "Sleeping-Wheel" Prayer Drum Stand (visibly wedged silent with cedar chock-peg — zero text!)
static func sleeping_wheel_stand(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.12, 0.0), Vector3(1.16, 0.24, 0.64) if absf(cos(yaw)) > 0.7 else Vector3(0.64, 0.24, 1.16), true)
	for sx: float in [-0.46, 0.46]:
		k.call("cyl", "sr.cedar.carv", pos + side * sx + Vector3(0.0, 0.88, 0.0), 0.065, 1.56, 8, true)
	k.call("rod", "sr.cedar.carv", pos - side * 0.56 + Vector3(0.0, 1.68, 0.0), pos + side * 0.56 + Vector3(0.0, 1.68, 0.0), 0.065, 0.065, 8, true)
	# Indigo-and-copper prayer cylinder locked motionless by a bright ochre-cedar chock wedge!
	k.call("cyl", "sr.lacq.ind", pos + Vector3(0.0, 0.96, 0.0), 0.30, 0.92, 16, true)
	k.call("cyl", "sr.copper",   pos + Vector3(0.0, 1.42, 0.0), 0.32, 0.08, 16, false)
	k.call("cyl", "sr.copper",   pos + Vector3(0.0, 0.50, 0.0), 0.32, 0.08, 16, false)
	k.call("rod", "sr.reed.gold", pos + side * 0.22 + fwd * 0.28 + Vector3(0.0, 0.56, 0.0), pos + side * 0.46 + fwd * 0.04 + Vector3(0.0, 0.48, 0.0), 0.045, 0.032, 6, true)


## Solid Coiled Hemp Mooring Hawser resting cleanly on timber docks & decks (solid collider -> 0 LookAudit insides!)
static func coiled_hawser(k: RefCounted, pos: Vector3, r := 0.34) -> void:
	var prof: Array[Vector2] = [
		Vector2(r * 0.96, 0.0), Vector2(r, 0.07), Vector2(r * 0.92, 0.16),
		Vector2(r * 0.78, 0.22), Vector2(r * 0.46, 0.18), Vector2(r * 0.38, 0.06),
	]
	k.call("lathe_at", "sr.rope", Vector2(pos.x, pos.z), prof, 14, pos.y)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.12, 0.0), r * 0.96, 0.24)


## Wooden Boatman's Pole & Oar Rack (leaning bamboo punting poles + cedar oars grounded on solid frame!)
static func pole_rack(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.08, 0.0), Vector3(1.50, 0.16, 0.58) if absf(cos(yaw)) > 0.7 else Vector3(0.58, 0.16, 1.50), true)
	for sx: float in [-0.62, 0.62]:
		k.call("cyl", "sr.cedar", pos + side * sx + Vector3(0.0, 0.68, 0.0), 0.055, 1.24, 8, true)
	k.call("rod", "sr.cedar", pos - side * 0.66 + Vector3(0.0, 1.18, 0.0), pos + side * 0.66 + Vector3(0.0, 1.18, 0.0), 0.045, 0.045, 8, true)
	for pi in 4:
		var ox := -0.45 + float(pi) * 0.30
		var p0 := pos + side * ox - fwd * 0.16 + Vector3(0.0, 0.14, 0.0)
		var p1 := pos + side * ox + fwd * 0.24 + Vector3(0.0, 2.35 + float(pi % 2) * 0.35, 0.0)
		k.call("rod", "sr.reed.dry" if pi % 2 == 0 else "sr.cedar", p0, p1, 0.030, 0.024, 6, true)
	var hx := absf(side.x) * 0.75 + absf(fwd.x) * 0.32
	var hz := absf(side.z) * 0.75 + absf(fwd.z) * 0.32
	k.k.call("sol_box", pos.x - hx, pos.y, pos.z - hz, pos.x + hx, pos.y + 1.32, pos.z + hz)


## Coopered Cedar Utility Bucket / Pitch Keg with Iron Hoops (solid collider -> 0 LookAudit insides!)
static func wooden_bucket(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	var r := 0.24 * scale_k
	var h := 0.42 * scale_k
	var prof: Array[Vector2] = [Vector2(r * 0.82, 0.0), Vector2(r, h), Vector2(r * 0.88, h), Vector2(r * 0.82, h * 0.85)]
	k.call("lathe_at", "sr.timber", Vector2(pos.x, pos.z), prof, 12, pos.y)
	k.call("cyl", "sr.iron", pos + Vector3(0.0, h * 0.28, 0.0), r * 0.96, 0.04 * scale_k, 12, false)
	k.call("cyl", "sr.iron", pos + Vector3(0.0, h * 0.78, 0.0), r * 1.02, 0.04 * scale_k, 12, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, h * 0.5, 0.0), r, h)


## Recessed Carved Cedar Door Frame (proud jambs, corbeled overhanging lintel, subtle threshold -> eliminates raw cutouts!)
static func door_frame(k: RefCounted, pos: Vector3, width: float, height: float, along_x := true) -> void:
	var hw := width * 0.5
	var jamb_t := 0.16
	var depth := 0.50
	for sgn: float in [-1.0, 1.0]:
		var jpos := pos + (Vector3(sgn * (hw + 0.04), height * 0.5, 0.0) if along_x else Vector3(0.0, height * 0.5, sgn * (hw + 0.04)))
		var jsz  := Vector3(jamb_t, height + 0.14, depth) if along_x else Vector3(depth, height + 0.14, jamb_t)
		k.call("bx", "sr.cedar.carv", jpos, jsz, false)
		# Small carved knee corbel tucking under the lintel beam
		var p0 := pos + (Vector3(sgn * (hw - 0.02), height - 0.42, 0.0) if along_x else Vector3(0.0, height - 0.42, sgn * (hw - 0.02)))
		var p1 := pos + (Vector3(sgn * (hw - 0.36), height - 0.04, 0.0) if along_x else Vector3(0.0, height - 0.04, sgn * (hw - 0.36)))
		k.call("rod", "sr.cedar.carv", p0, p1, 0.055, 0.055, 6, true)
	# Overhanging carved lintel beam + subtle gilt/reed frieze cap
	var lsz := Vector3(width + 0.72, 0.24, depth + 0.10) if along_x else Vector3(depth + 0.10, 0.24, width + 0.72)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, height + 0.08, 0.0), lsz, false)
	var fsz := Vector3(width + 0.56, 0.08, depth + 0.14) if along_x else Vector3(depth + 0.14, 0.08, width + 0.56)
	k.call("bx", "sr.band", pos + Vector3(0.0, height + 0.22, 0.0), fsz, false)
	# Low flush timber threshold step (1.6 cm proud -> zero coplanar!)
	var tsz := Vector3(width + 0.22, 0.032, depth + 0.08) if along_x else Vector3(depth + 0.08, 0.032, width + 0.22)
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.016, 0.0), tsz, false)


## Patterned Multi-Banded Woven Wall Tapestry hung from Carved Cedar Dowel Rod (replaces flat single-color wall quads!)
static func woven_tapestry(k: RefCounted, pos: Vector3, width: float, height: float, along_x := true, indigo_primary := true) -> void:
	var hw := width * 0.5
	var p0 := pos + (Vector3(-hw - 0.18, height * 0.5 + 0.04, 0.0) if along_x else Vector3(0.0, height * 0.5 + 0.04, -hw - 0.18))
	var p1 := pos + (Vector3( hw + 0.18, height * 0.5 + 0.04, 0.0) if along_x else Vector3(0.0, height * 0.5 + 0.04,  hw + 0.18))
	k.call("rod", "sr.cedar.carv", p0, p1, 0.042, 0.042, 8, true)
	# Five woven alternating ochre-and-indigo bands (never a flat monochrome square!)
	var bh := height / 5.0
	for bi in 5:
		var by_off := -height * 0.5 + (float(bi) + 0.5) * bh
		var mat_k := ("sr.reed.indmat" if indigo_primary else "sr.reed.check") if (bi % 2 == 0) else ("sr.reed.check" if indigo_primary else "sr.reed.indmat")
		if bi == 2:
			mat_k = "sr.band"
		var bsz := Vector3(width, bh - 0.012, 0.055) if along_x else Vector3(0.055, bh - 0.012, width)
		k.call("bx", mat_k, pos + Vector3(0.0, by_off, 0.0), bsz, false)
	# Gilded lower weighted rod
	var bsz_g := Vector3(width + 0.08, 0.06, 0.08) if along_x else Vector3(0.08, 0.06, width + 0.08)
	k.call("bx", "sr.gilt", pos + Vector3(0.0, -height * 0.5 - 0.03, 0.0), bsz_g, false)


## Solid Coopered Oak Pitch / Brine / Dye Cask with Iron Hoops (solid collider -> 0 LookAudit insides!)
static func barrel_cask(k: RefCounted, pos: Vector3, radius := 0.34, height := 0.78) -> void:
	var prof: Array[Vector2] = [
		Vector2(radius * 0.80, 0.0), Vector2(radius * 0.96, height * 0.25),
		Vector2(radius * 1.00, height * 0.50), Vector2(radius * 0.96, height * 0.75),
		Vector2(radius * 0.80, height), Vector2(radius * 0.74, height - 0.03),
	]
	k.call("lathe_at", "sr.timber", Vector2(pos.x, pos.z), prof, 14, pos.y)
	for hy_f: float in [0.20, 0.50, 0.80]:
		var hr := radius * (1.02 if absf(hy_f - 0.50) < 0.1 else 0.95)
		k.call("cyl", "sr.iron", pos + Vector3(0.0, height * hy_f, 0.0), hr, 0.045, 14, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, height * 0.5, 0.0), radius, height)


## Carved Timber Cradle holding Stacked Rolled Woven Prayer Mats (lived-in Loom Hall & Dock cargo!)
static func mat_roll_stack(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var along_x := absf(cos(yaw)) > 0.7
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	k.call("bx", "sr.cedar.pitch", pos + Vector3(0.0, 0.06, 0.0), Vector3(1.56, 0.14, 0.82) if along_x else Vector3(0.82, 0.14, 1.56), true)
	for mi in 3:
		var mx := (-0.22 if mi == 0 else (0.22 if mi == 1 else 0.0))
		var my := (0.29 if mi < 2 else 0.62)
		var mat_k := "sr.reed.indmat" if mi % 2 == 1 else "sr.reed.check"
		var p0 := pos - side * 0.74 + fwd * mx + Vector3(0.0, my, 0.0)
		var p1 := pos + side * 0.74 + fwd * mx + Vector3(0.0, my, 0.0)
		k.call("rod", mat_k, p0, p1, 0.175, 0.175, 10, true)
		# Tied hemp cord straps around each rolled mat
		for ti: float in [-0.42, 0.42]:
			var tp := pos + side * ti + fwd * mx + Vector3(0.0, my, 0.0)
			k.call("rod", "sr.rope", tp - side * 0.03, tp + side * 0.03, 0.188, 0.188, 10, true)
	var hx := absf(side.x) * 0.78 + absf(fwd.x) * 0.42
	var hz := absf(side.z) * 0.78 + absf(fwd.z) * 0.42
	k.k.call("sol_box", pos.x - hx, pos.y, pos.z - hz, pos.x + hx, pos.y + 0.82, pos.z + hz)


## Chased Bronze/Brass Tripod Incense Brazier with Recessed Dark Ash Bed & Glowing Charcoal Lumps (ZERO black cylinder / flat white top!)
static func brazier_tripod(k: RefCounted, pos: Vector3, brass := false) -> void:
	var mkey := "sr.brass" if brass else "sr.bronze"
	# Carved warm cedar octagonal plinth + 3 curved bronze tripod legs + flared chased incense bowl!
	k.call("cyl", "sr.cedar.carv", pos + Vector3(0.0, 0.05, 0.0), 0.30, 0.12, 8, true)
	for li in 3:
		var a := float(li) * TAU / 3.0 + 0.3
		k.call("rod", mkey, pos + Vector3(cos(a) * 0.22, 0.10, sin(a) * 0.22), pos + Vector3(cos(a) * 0.15, 0.42, sin(a) * 0.15), 0.036, 0.030, 6, true)
	var bprof: Array[Vector2] = [
		Vector2(0.14, 0.0), Vector2(0.28, 0.14), Vector2(0.32, 0.28),
		Vector2(0.26, 0.32), Vector2(0.22, 0.22), Vector2(0.04, 0.22),
	]
	k.call("lathe_at", mkey, Vector2(pos.x, pos.z), bprof, 14, pos.y + 0.36)
	k.call("cyl", "sr.gilt", pos + Vector3(0.0, 0.65, 0.0), 0.31, 0.035, 14, false)
	# Recessed dark charcoal ash + small glowing deep-orange ember lumps (NEVER flat white!)
	k.call("cyl", "sr.lacq.blk", pos + Vector3(0.0, 0.59, 0.0), 0.21, 0.04, 10, false)
	for ci in 5:
		var ca := float(ci) * TAU / 5.0
		var cr := 0.04 if ci == 0 else 0.10
		k.call("cyl", "sr.ember" if ci % 2 == 0 else "sr.cedar.pitch", pos + Vector3(cos(ca) * cr, 0.625, sin(ca) * cr), 0.055, 0.045, 6, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.36, 0.0), 0.32, 0.72)


## Organic Hanging Upside-Down Cinched-Waist Golden Reed Drying Sheaf (splayed stalks, NOT uniform smooth cylinders!)
static func tapered_reed_sheaf(k: RefCounted, pos: Vector3, length := 1.48) -> void:
	# Hourglass cinched profile tied tightly at top waist + flared dry golden stalk skirt below!
	var prof: Array[Vector2] = [
		Vector2(0.24, 0.0), Vector2(0.21, length * 0.28), Vector2(0.14, length * 0.58),
		Vector2(0.085, length * 0.78), Vector2(0.14, length * 0.94), Vector2(0.16, length),
	]
	k.call("lathe_at", "sr.reed.gold", Vector2(pos.x, pos.z), prof, 9, pos.y - length * 0.78)
	# Indigo cord tie cinching the sheaf waist + hanging loop up to wall peg
	k.call("cyl", "sr.lash.ind", pos + Vector3(0.0, 0.0, 0.0), 0.105, 0.10, 10, false)
	k.call("cyl", "sr.rope",     pos + Vector3(0.0, 0.14, 0.0), 0.018, 0.26, 6, false)
	# 6 individual slightly splayed outer golden dry reed stalks breaking the cylinder silhouette!
	for si in 6:
		var a := float(si) * TAU / 6.0 + 0.3
		var p_top := pos + Vector3(cos(a) * 0.11, 0.22, sin(a) * 0.11)
		var p_w   := pos + Vector3(cos(a) * 0.08, 0.00, sin(a) * 0.08)
		var p_bot := pos + Vector3(cos(a) * 0.25, -length * 0.76 - float(si % 2) * 0.08, sin(a) * 0.25)
		k.call("tube", "sr.reed.dry" if si % 2 == 0 else "sr.reed.gold", PackedVector3Array([p_top, p_w, p_bot]), [0.022, 0.024, 0.016], 5, true)


## Woven Reed Harvest Basket brimming with Multi-Petal Blue-Lotus Blossoms & Emerald Leaves (ZERO solid cobalt dome blobs!)
static func lotus_bouquet_basket(k: RefCounted, pos: Vector3) -> void:
	var bprof: Array[Vector2] = [
		Vector2(0.24, 0.0), Vector2(0.36, 0.24), Vector2(0.41, 0.48), Vector2(0.34, 0.50), Vector2(0.30, 0.36),
	]
	k.call("lathe_at", "sr.reed.gold", Vector2(pos.x, pos.z), bprof, 12, pos.y)
	k.call("cyl", "sr.lash.ind", pos + Vector3(0.0, 0.44, 0.0), 0.41, 0.05, 12, false)
	# Layered green lily leaves + 6 individual open multi-petal cobalt-indigo lotus blossoms & golden stamens!
	k.call("cyl", "sr.lotus.pad", pos + Vector3(0.0, 0.44, 0.0), 0.32, 0.06, 10, false)
	for bi in 6:
		var a := float(bi) * TAU / 6.0 + 0.2
		var rr := 0.04 if bi == 0 else 0.17
		var by := pos.y + (0.52 if bi == 0 else 0.46)
		var bx := pos.x + cos(a) * rr
		var bz := pos.z + sin(a) * rr
		k.call("rod", "sr.reed.green", pos + Vector3(0.0, 0.36, 0.0), Vector3(bx, by, bz), 0.022, 0.016, 5, true)
		var cup: Array[Vector2] = [Vector2(0.02, 0.0), Vector2(0.09, 0.05), Vector2(0.12, 0.12), Vector2(0.07, 0.09), Vector2(0.03, 0.06)]
		k.call("lathe_at", "sr.lotus.blue", Vector2(bx, bz), cup, 7, by)
		k.call("cyl", "sr.gilt", Vector3(bx, by + 0.08, bz), 0.032, 0.05, 6, false)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.32, 0.0), 0.41, 0.64)


## Slatted Timber Cargo / Fish / Supply Crate with Corner Battens (lived-in quay & workshop clutter!)
static func wooden_crate(k: RefCounted, pos: Vector3, sz := Vector3(0.76, 0.56, 0.58), yaw := 0.0) -> void:
	var sx := sz.x if absf(cos(yaw)) > 0.7 else sz.z
	var sz_w := sz.z if absf(cos(yaw)) > 0.7 else sz.x
	k.call("bx", "sr.timber", pos + Vector3(0.0, sz.y * 0.5, 0.0), Vector3(sx, sz.y, sz_w), true)
	for cx: float in [-sx * 0.47, sx * 0.47]:
		for cz: float in [-sz_w * 0.47, sz_w * 0.47]:
			k.call("bx", "sr.cedar.carv", pos + Vector3(cx, sz.y * 0.5, cz), Vector3(0.07, sz.y + 0.02, 0.07), false)
	k.call("bx", "sr.cedar.carv", pos + Vector3(0.0, sz.y + 0.02, 0.0), Vector3(sx + 0.04, 0.05, sz_w + 0.04), false)



