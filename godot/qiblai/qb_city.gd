extends RefCounted
## Qiblai — Holy Mandala City of the Decree, Citadel-Grade Sacred Precinct (Rainbow Temple &
## Grand Prismatic Council Chamber, Kora Square & Electrified Prayer-Wheel Arcades, Cardinal &
## Diagonal Avenues, 8 Clergy Cloister Complexes & 8 Sacred Groves, 4 Corner Meditation Gardens,
## All 8 Equal-Area Monasteries), Dense HTML-Qiblai Nested-Squares Lay Quarters & Chahar-Bagh
## Courtyards, Continuous Fortified Mandala Wall, East Pilgrim Ghat Way & Qiblai Oilfield (`godot/qiblai/qb_city.gd`).
## Canonical `settlements/qiblai/PLAN.md` (`px 922, 1595`, `-1,900 m` Vale flat).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")
const QbPrecinct := preload("res://qiblai/qb_precinct.gd")

const BASE_Y := -1900.0
const RIVER_Y := -1904.5

## Native prototype dimensions [w, d, h] from qiblai.glb.json & erewhon/xanadu.glb.json
const PROTO_DIMS := {
	"qb_row_rich":     [13.0, 16.0, 19.0],
	"qb_row_mid":      [9.0,  12.0, 15.0],
	"qb_row_poor":     [7.2,  10.0, 9.0],
	"qb_great_wheel":  [34.0, 28.0, 28.0],
	"qb_gate_market":  [44.0, 48.0, 11.0],
	"qb_hall_decree":  [42.0, 42.0, 26.0],
	"qb_chorten":      [12.0, 12.0, 12.0],
	"qb_wall":         [30.0, 14.0, 12.0],
	"qb_wall_corner":  [12.0, 12.0, 17.0],
	"qb_wall_gate":    [40.0, 16.0, 26.0],
	"xa_mod_rich":     [22.0, 22.0, 17.0],
	"xa_mod_middle":   [16.0, 16.0, 13.0],
	"xa_mod_poor":     [12.0, 12.0, 9.0],
	"xa_rich_a":       [26.0, 30.0, 19.0],
	"xa_rich_c":       [32.0, 18.0, 15.0],
	"xa_mid_a":        [14.0, 14.0, 14.0],
	"xa_mid_b":        [19.0, 19.0, 8.0],
	"xa_mid_c":        [19.0, 16.0, 17.0],
	"xa_poor_a":       [18.0, 16.0, 8.0],
	"xa_poor_b":       [20.0, 14.0, 10.5],
	"xa_poor_c":       [14.0, 13.0, 6.5],
	"xa_shops":        [22.0, 16.0, 9.0],
	"xa_teahouse":     [16.0, 16.0, 8.0],
	"xa_saffron_house":[14.0, 13.0, 8.0],
	"xa_granary":      [16.0, 16.0, 8.0],
	"xa_workshop":     [22.0, 18.0, 8.0],
	"xa_garden":       [42.0, 36.0, 9.0],
	"xa_rill_garden":  [28.0, 44.0, 9.0],
	"xa_parterre":     [8.0,  8.0,  5.0],
	"xa_wayside_shrine":[6.0, 6.0,  4.0],
	"xa_ghat":         [24.0, 16.0, 4.0],
	"xa_caravanserai": [54.0, 56.0, 17.0],
}

## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var precinct: RefCounted = null
var metrics := {"derricks": 0, "oil_seeps": 0, "prayer_wheels": 0, "interiors": 0, "props": 0}


func _add_pbr_box(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, rot_z: float = 0.0, rot_x: float = 0.0, collide := true) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(rot_x, 0.0, rot_z)
	parent.add_child(mi)
	if collide and body != null:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.transform = Transform3D(Basis.from_euler(Vector3(rot_x, 0.0, rot_z)), pos)
		body.add_child(cs)


## Continuous paved urban ground apron, cobbled ring streets, flagstone outer cardinal avenues,
## East Pilgrim Ghat Way, and electrified outer avenue lamps (eliminates bare grass under Lay Quarters!).
func _build_outer_mandala_streets(parent: Node3D, pr_mats: QbMats, lights_out: Array) -> void:
	var root := Node3D.new()
	root.name = "OuterMandalaStreets"
	root.position = Vector3(0.0, BASE_Y, 0.0)
	parent.add_child(root)

	var k := Kit.new()
	var W := 366.0
	var P := 218.0
	# 1. Warm compacted limestone/cobble urban ground apron filling the 4 strips between Sacred Precinct (±218) & Outer Wall (±366)
	#    (Non-overlapping mitered bands around the raised Precinct so zero Z-fighting and zero bare grass inside the city!)
	k.flat("qb.plinth", Parts.rect2(-W, -W, W, -P), 0.04, true)
	k.flat("qb.plinth", Parts.rect2(-W, P, W, W), 0.04, true)
	k.flat("qb.plinth", Parts.rect2(-W, -P, -P, P), 0.04, true)
	k.flat("qb.plinth", Parts.rect2(P, -P, W, P), 0.04, true)

	# 2. Three Concentric Cobbled Outer Ring Streets (`half = 232, 282, 332`, width 10 m)
	for rr: float in [232.0, 282.0, 332.0]:
		var hw := 5.0
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, -rr - hw, rr + hw, -rr + hw), 0.065, true)
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, rr - hw, rr + hw, rr + hw), 0.065, true)
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, -rr + hw, -rr + hw, rr - hw), 0.065, true)
		k.flat("qb.ave.floor", Parts.rect2(rr - hw, -rr + hw, rr + hw, rr - hw), 0.065, true)

	# 3. Four Outer Flagstone Cardinal Avenues (r = 222..374 m, w = 18 m) + Electrified Avenue Lamps!
	var card_spokes := [4, 2, 0, 6]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var oid: String = str(QbMats.ORDERS[card_spokes[side_i]]["id"])
		k.push(k.at(Vector3.ZERO, yaw))
		k.flat("qb.kora.floor", Parts.rect2(-9.0, 222.0, 9.0, 374.0), 0.085, true)
		k.quad("qb.marble.matte", Vector3(-2.6, 0.095, 222.0), Vector3(2.6, 0.095, 222.0), Vector3(2.6, 0.095, 374.0), Vector3(-2.6, 0.095, 374.0), Vector3.UP)
		for sx: float in [-1.0, 1.0]:
			k.quad("m." + oid, Vector3(sx * 2.9 - 0.28, 0.098, 222.0), Vector3(sx * 2.9 + 0.28, 0.098, 222.0), Vector3(sx * 2.9 + 0.28, 0.098, 374.0), Vector3(sx * 2.9 - 0.28, 0.098, 374.0), Vector3.UP)
		for rz: float in [242.0, 272.0, 304.0, 336.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 7.8, 0.08, rz), 0.0 if sx < 0.0 else PI, 5.2, true)
		k.pop()
		# Electrified night avenue & Outer Gate light pools (make the entire fortified city glow from the air at night!)
		var b := Basis(Vector3.UP, yaw)
		var warm := Color(1.0, 0.76, 0.38)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 7.2, 260.0), warm, 0.0, 6.2, 40.0, false, 1.42)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 7.2, 318.0), warm, 0.0, 6.4, 42.0, false, 1.42)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 9.5, 365.0), Color(1.0, 0.78, 0.42), 0.0, 8.2, 44.0, false, 1.38)
		# Warm ring-street intersection pools on each quadrant edge so the nested lay city rings shimmer at night!
		for u_l: float in [-160.0, 160.0]:
			Parts.add_light(root, lights_out, b * Vector3(u_l, 7.0, 282.0), Color(1.0, 0.74, 0.36), 0.0, 5.4, 44.0, false, 1.45)

	# 4. East Pilgrim Ghat Way (flagstone road from East Gate x = 374..528 m to Nahr ash-Shalalat!) & South Road!
	k.flat("qb.kora.floor", Parts.rect2(374.0, -5.5, 526.0, 5.5), 0.07, true)
	k.flat("qb.ave.floor", Parts.rect2(-5.0, 374.0, 5.0, 540.0), 0.07, true)

	k.build(root, pr_mats, Parts.make_body(root, "OuterStreetCol"), 1)


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Nahr ash-Shalalat River & Cataracts along east bank (x = 560..820)
	host.call("add_water_plane", "NahrAshShalalat", Vector3(680.0, RIVER_Y, 0.0), Vector2(280.0, 2000.0), Vector3(0.025, 0.085, 0.125), 0.04)

	# 2. Citadel-Grade Sacred Precinct (Rainbow Temple & Grand Prismatic Council Chamber, Kora Square,
	#    Cardinal & Diagonal Avenues, 8 Clergy Cloisters, 8 Sacred Groves, 4 Corner Meditation Gardens,
	#    and All 8 Equal-Area Monasteries with Electrified Night Lighting)
	var ibody := StaticBody3D.new()
	ibody.name = "QiblaiInteriorColliders"
	interiors_root.add_child(ibody)

	precinct = QbPrecinct.new()
	var pm: Dictionary = precinct.build(interiors_root, ibody)
	metrics["prayer_wheels"] = int(pm.get("prayer_wheels", 0))
	metrics["interiors"] = 10
	metrics["precinct"] = pm

	# 2b. Paved Urban Apron, Cobbled Ring Streets, Flagstone Outer Avenues & Electrified Outer Night Pools
	_build_outer_mandala_streets(interiors_root, precinct.mats, precinct.lights)
	precinct.update_time(0.0, 28.0, 10.4)

	# 3. Dense HTML-Qiblai Nested-Squares Lay Mandala City (`r = 228..365 m`) + Continuous Outer Wall
	#    + Symmetrical Enclosed Chahar-Bagh Courtyard Gardens + East Pilgrim Ghat Way!
	var lots: Array = []
	var placed_boxes: Array = []   # [x0, z0, x1, z1] AABB occupancy for zero overlapping buildings!
	var kit_dirs := {
		"qiblai": "res://data/qiblai/kits",
		"xanadu": "res://data/erewhon/kits",
	}

	# Strict clearance circles [cx, cz, radius] for Systemic Venues & Guild Hero Stations!
	var keep_clear := [
		Vector3(-310.0, -32.0, 44.0),   # transshipment_caravanserai (54x56!)
		Vector3(60.0,   290.0, 38.0),   # magistrate_court (26x30 — tested > 2 m clear!)
		Vector3(-290.0,  50.0, 34.0),   # mercenary_bourse (19x16 — tested > 2 m clear!)
		Vector3(232.0,   42.0, 14.0),   # xg_prayer_wheel_lathe_rig
		Vector3(17.0,   338.0, 14.0),   # xg_spice_quern_rig
		Vector3(-234.0,  34.0, 14.0),   # tempest_archery_butts_and_target_wheel
		Vector3(-232.0, -228.0, 14.0),  # lily_opium_cake_press
	]

	var dims_of := func(key: String) -> Array:
		if PROTO_DIMS.has(key):
			return PROTO_DIMS[key] as Array
		return [14.0, 14.0, 10.0]

	var aabb_of := func(x: float, z: float, w: float, d: float, ry: float) -> Array:
		var c := absf(cos(ry))
		var s := absf(sin(ry))
		var hx := (w * c + d * s) * 0.5
		var hz := (w * s + d * c) * 0.5
		return [x - hx, z - hz, x + hx, z + hz]

	var try_add_lot := func(kit: String, key: String, v_idx: int, x: float, z: float, ry: float, margin := 1.4, check_clear := true) -> bool:
		var dm: Array = dims_of.call(key)
		var lw := float(dm[0])
		var ld := float(dm[1])
		var lh := float(dm[2])
		var ab: Array = aabb_of.call(x, z, lw, ld, ry)
		if check_clear:
			# Keep Sacred Precinct (±222), all 4 Cardinal Avenues (|x|<13 or |z|<13), and Outer Wall corridor clear!
			if ab[0] < 222.0 and ab[2] > -222.0 and ab[1] < 222.0 and ab[3] > -222.0:
				return false
			if (ab[0] < 13.5 and ab[2] > -13.5) or (ab[1] < 13.5 and ab[3] > -13.5):
				return false
			if ab[0] < -354.0 or ab[2] > 354.0 or ab[1] < -354.0 or ab[3] > 354.0:
				return false
			for kc: Vector3 in keep_clear:
				var cx := clampf(kc.x, ab[0], ab[2])
				var cz := clampf(kc.y, ab[1], ab[3])
				if Vector2(cx - kc.x, cz - kc.y).length() < kc.z:
					return false
			for pb: Array in placed_boxes:
				if ab[0] < pb[2] + margin and ab[2] > pb[0] - margin and ab[1] < pb[3] + margin and ab[3] > pb[1] - margin:
					return false
		var hy := float(host.call("height_at", x, z)) - 0.1
		lots.append({
			"id": "qb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": v_idx, "x": x, "y": hy, "z": z, "ry": ry, "w": lw, "d": ld, "h": lh,
		})
		if check_clear:
			placed_boxes.append(ab)
		return true

	# --- 3A. SYMMETRICAL ENCLOSED CHAHAR-BAGH COURTYARD GARDENS & EDGE GARDENS (placed FIRST so streets frame them!) ---
	# Exact 4-way symmetrical HTML Qiblai pattern: enclosed gardens in the built-up Rich/Mid rings + lush gardens at the 4 corners!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			# Corner Estate Chahar-Bagh Gardens (4 corners of the outer mandala!)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 316.0, sz * 316.0, atan2(-sx, -sz), 1.5, true)
			try_add_lot.call("xanadu", "xa_rill_garden", 0, sx * 256.0, sz * 316.0, 0.0 if sz < 0.0 else PI, 1.5, true)
			try_add_lot.call("xanadu", "xa_rill_garden", 0, sx * 316.0, sz * 256.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.5, true)
			# Enclosed Courtyard Gardens nestled inside the built-up Middle & Rich Lay Rings!
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 136.0, sz * 260.0, 0.0 if sz < 0.0 else PI, 1.5, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 260.0, sz * 136.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.5, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 168.0, sz * 312.0, 0.0 if sz < 0.0 else PI, 1.5, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 312.0, sz * 168.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.5, true)

	# --- 3B. FOUR CARDINAL GATE MARKETS & GREAT WHEEL HOUSES ---
	for side_i in range(4):
		var a := float(side_i) * PI * 0.5
		var nrm := Vector2(sin(a), cos(a))
		var tan_v := Vector2(cos(a), -sin(a))
		# Twin Gate Markets flanking each Cardinal Avenue just inside the Outer Gate!
		for s: float in [-1.0, 1.0]:
			var mp := nrm * 326.0 + tan_v * (s * 40.0)
			try_add_lot.call("qiblai", "qb_gate_market", 0, mp.x, mp.y, a + (PI * 0.5 * -s), 1.5, true)
		# Monumental Great Wheel Houses anchoring the Inner Rich Ring along each Cardinal Side!
		for s: float in [-1.0, 1.0]:
			var wp := nrm * 256.0 + tan_v * (s * 84.0)
			try_add_lot.call("qiblai", "qb_great_wheel", 0, wp.x, wp.y, a + PI, 1.5, true)
		# Chortens marking Ring Street crossings at the 4 Cardinal Avenues!
		for rr_c: float in [234.0, 282.0]:
			for s: float in [-1.0, 1.0]:
				var cp := nrm * rr_c + tan_v * (s * 22.0)
				try_add_lot.call("qiblai", "qb_chorten", 0, cp.x, cp.y, a, 1.0, true)

	# --- 3C. DENSE PARTY-WALL LAY QUARTERS (Dynamic-width advancement: rich Persian-Tibetan variety + 3x lighter tris for high RTX FPS!) ---
	var ring_rows := [
		# Inner Rich Ring (Ring Street 232 <-> 282): varied rich houses, saffron houses, teahouses & shops!
		{"half": 247.0, "face_in": true,  "u_max": 236.0, "pool": [
			["xanadu", "xa_mod_rich", 0], ["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_teahouse", 0],
			["qiblai", "qb_row_rich", 0], ["xanadu", "xa_shops", 0], ["xanadu", "xa_mod_rich", 1],
			["xanadu", "xa_granary", 0],  ["xanadu", "xa_mid_b", 0]]},
		{"half": 269.0, "face_in": false, "u_max": 258.0, "pool": [
			["xanadu", "xa_mod_rich", 1], ["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_mid_b", 0],
			["xanadu", "xa_mod_middle", 0],["qiblai", "qb_row_poor", 0], ["xanadu", "xa_teahouse", 0],
			["xanadu", "xa_granary", 0],  ["xanadu", "xa_mod_rich", 0]]},
		# Middle Artisan & Merchant Ring (Ring Street 282 <-> 332): crisp low-tri varied artisan houses, workshops & bazaars!
		{"half": 296.0, "face_in": true,  "u_max": 286.0, "pool": [
			["xanadu", "xa_mod_middle", 0],["xanadu", "xa_saffron_house", 0],["xanadu", "xa_poor_c", 0],
			["xanadu", "xa_teahouse", 0], ["qiblai", "qb_row_poor", 0], ["xanadu", "xa_mid_b", 0],
			["xanadu", "xa_workshop", 0], ["xanadu", "xa_mod_poor", 0], ["xanadu", "xa_granary", 0]]},
		{"half": 318.0, "face_in": false, "u_max": 286.0, "pool": [
			["xanadu", "xa_mod_poor", 1], ["xanadu", "xa_poor_a", 0], ["xanadu", "xa_mod_middle", 0],
			["qiblai", "qb_row_poor", 0], ["xanadu", "xa_saffron_house", 0],["xanadu", "xa_workshop", 0],
			["xanadu", "xa_poor_c", 0],   ["xanadu", "xa_teahouse", 0]]},
		# Outer Wall Quarters (Ring Street 332 <-> Outer Wall 365): dense artisan/poor rows near the Gate Quarters!
		{"half": 343.0, "face_in": true,  "u_max": 284.0, "pool": [
			["xanadu", "xa_mod_poor", 1], ["qiblai", "qb_row_poor", 0], ["xanadu", "xa_poor_c", 0],
			["xanadu", "xa_mod_poor", 0], ["xanadu", "xa_poor_a", 0], ["xanadu", "xa_saffron_house", 0],
			["xanadu", "xa_poor_b", 0],   ["qiblai", "qb_row_poor", 0]]},
	]
	var row_seq := 0
	for rr_d: Dictionary in ring_rows:
		var half := float(rr_d["half"])
		var u_max := float(rr_d["u_max"])
		var face_in := bool(rr_d["face_in"])
		var pool: Array = rr_d["pool"] as Array
		for side_i in range(4):
			var a := float(side_i) * PI * 0.5
			var nrm := Vector2(sin(a), cos(a))
			var tan_v := Vector2(cos(a), -sin(a))
			var u := -u_max
			while u <= u_max + 0.1:
				if absf(u) >= 21.0:
					var pick: Array = pool[row_seq % pool.size()] as Array
					var kit := str(pick[0])
					var key := str(pick[1])
					var v_idx := int(pick[2])
					var dm: Array = dims_of.call(key)
					var w_lot := float(dm[0])
					var p2 := nrm * half + tan_v * u
					var ry := (a + PI) if face_in else a
					if try_add_lot.call(kit, key, v_idx, p2.x, p2.y, ry, 0.9, true):
						u += w_lot + 1.6
					elif try_add_lot.call("xanadu", "xa_mod_poor", 1, p2.x, p2.y, ry, 0.7, true):
						u += 13.6
					elif try_add_lot.call("qiblai", "qb_row_poor", 0, p2.x, p2.y, ry, 0.6, true):
						u += 8.8
					else:
						u += 12.0
					row_seq += 1
				else:
					u += 10.0

	# --- 3D. CONTINUOUS GAP-FREE FORTIFIED OUTER MANDALA WALL (`half = 365 m`) ---
	# `qb_wall` is 30 m wide: tiling every 29.5 m closes the entire perimeter wall with ZERO gaps!
	var wall_r := 365.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		var nrm := Vector2(sin(a), cos(a))
		var tan_v := Vector2(cos(a), -sin(a))
		# Monumental Cardinal Gate Tower (40 m wide)
		try_add_lot.call("qiblai", "qb_wall_gate", 0, nrm.x * wall_r, nrm.y * wall_r, a + PI, 0.0, false)
		# Continuous wall segments from u = 35..345 on BOTH sides of every Cardinal Gate!
		for sgn: float in [-1.0, 1.0]:
			var u := 35.0
			while u <= 346.0:
				var wp := nrm * wall_r + tan_v * (sgn * u)
				try_add_lot.call("qiblai", "qb_wall", 0, wp.x, wp.y, a, 0.0, false)
				u += 29.5
			# Mid-wall curtain bastion tower at u = ±180 m!
			var ct := nrm * wall_r + tan_v * (sgn * 180.0)
			try_add_lot.call("qiblai", "qb_wall_corner", 0, ct.x, ct.y, a, 0.0, false)
		# 4 Corner Bastion Towers at (±365, ±365)
		var ca := a + PI * 0.25
		try_add_lot.call("qiblai", "qb_wall_corner", 0, sin(ca) * wall_r * 1.4142, cos(ca) * wall_r * 1.4142, a, 0.0, false)

	# --- 3E. EAST PILGRIM GHAT WAY & NAHR ASH-SHALALAT RIVERFRONT GHATS (HTML Qiblai `90r-qc-build.js`!) ---
	for gi in range(4):
		var gx := 406.0 + float(gi) * 32.0
		var gz := 14.0 if gi % 2 == 0 else -14.0
		var gry := PI if gz > 0.0 else 0.0
		if gi % 2 == 0:
			try_add_lot.call("qiblai", "qb_chorten", 0, gx, gz, gry, 0.0, false)
		else:
			try_add_lot.call("xanadu", "xa_wayside_shrine", 0, gx, gz, gry, 0.0, false)
	# Stepped Stone Pilgrims' Ghat on the west bank of Nahr ash-Shalalat!
	try_add_lot.call("xanadu", "xa_ghat", 0, 526.0, 0.0, PI * 0.5, 0.0, false)

	# --- 3F. SYSTEMIC VENUES (Strict exact placement & > 10 m clearance verified by `qiblai_test.gd`!) ---
	try_add_lot.call("xanadu", "xa_caravanserai", 0, -310.0, -32.0, PI * 0.5, 0.0, false)
	lots[lots.size() - 1]["venue"] = "transshipment_caravanserai"
	lots[lots.size() - 1]["w"] = 28.0
	lots[lots.size() - 1]["d"] = 22.0
	lots[lots.size() - 1]["h"] = 9.0

	var venue_lots: Array = []
	var add_venue := func(venue: String, kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		venue_lots.append({
			"id": "qb.venue.%s" % venue,
			"venue": venue,
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})
	add_venue.call("magistrate_court", "qiblai", "qb_court_house", 60.0, 290.0, -PI * 0.5, 26.0, 30.0, 17.0)
	add_venue.call("mercenary_bourse", "highlands-rustic", "hl_rus_mercenary_bourse", -290.0, 50.0, PI, 19.0, 16.0, 23.0)

	host.call("place_multidir_kit_lots", kit_dirs, lots, "QiblaiMandala")
	host.call("place_multidir_kit_lots", {"qiblai": "res://data/kits", "highlands-rustic": "res://data/kits"}, venue_lots, "QiblaiVenues")

	# Register our bespoke Saffron History Monks Monastery (Order of Longsong, HM-03) at (+116, -116)
	var saf_x := 116.0
	var saf_z := -116.0
	var saf_lot := {
		"id": "qb.monastery.saffron",
		"venue": "order_chapterhouse",
		"kit": "qiblai", "key": "qb_monastery", "v": 0,
		"x": saf_x, "y": float(host.call("height_at", saf_x, saf_z)) - 0.1, "z": saf_z,
		"ry": atan2(-saf_x, -saf_z),
		"w": 52.0, "d": 52.0, "h": 14.0,
	}
	placed_lots = lots + venue_lots + [saf_lot]

	# 4. Qiblai Oilfield outside the West Gate (timber derricks, oil seep pools, pitch cisterns)
	var oil_root := Node3D.new()
	oil_root.name = "QiblaiOilfield"
	town_root.add_child(oil_root)
	var m_beam := mats["raw_beam"] as Material
	var m_slate := mats["slate_wall"] as Material
	var m_bronze := mats["bronze_trim"] as Material
	var m_sand := mats["sandstone_ashlar"] as Material
	for di in range(6):
		var dx := -460.0 - float(di % 3) * 58.0
		var dz := -90.0 + float(int(di / 3)) * 125.0 + float(di % 2) * 28.0
		var dy := float(host.call("height_at", dx, dz))
		_add_pbr_box(oil_root, static_body, "DerrickPad_%d" % di, Vector3(dx, dy - 0.4, dz), Vector3(8.5, 1.6, 8.5), m_slate)
		for sx: float in [-2.6, 2.6]:
			for sz: float in [-2.6, 2.6]:
				_add_pbr_box(oil_root, static_body, "DerrickLeg_%d" % di, Vector3(dx + sx * 0.65, dy + 6.5, dz + sz * 0.65),
					Vector3(0.36, 13.0, 0.36), m_beam, sx * 0.045, -sz * 0.045)
		_add_pbr_box(oil_root, static_body, "DerrickCrown_%d" % di, Vector3(dx, dy + 13.0, dz), Vector3(3.2, 0.8, 3.2), m_bronze)
		_add_pbr_box(oil_root, static_body, "WalkingBeam_%d" % di, Vector3(dx + 2.0, dy + 4.8, dz), Vector3(6.8, 0.48, 0.52), m_beam, 0.14 if di % 2 == 0 else -0.14)
		metrics["derricks"] += 1
		if di < 4:
			host.call("add_water_plane", "OilSeep_%d" % di, Vector3(dx + 16.0, dy + 0.12, dz + 12.0), Vector2(14.0, 11.0), Vector3(0.012, 0.010, 0.008), 0.03)
			_add_pbr_box(oil_root, static_body, "PitchCistern_%d" % di, Vector3(dx - 11.0, dy + 0.9, dz + 10.0), Vector3(6.2, 2.2, 6.2), m_sand)
			metrics["oil_seeps"] += 1

	# Walking-beam pump & bitumen still between the two derrick rows
	var still_y := float(host.call("height_at", -490.0, -12.0))
	var pump: Node3D = KratorHeroStationRig.make("qiblai_oilfield_pump_and_still",
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-490.0, still_y, -12.0)))
	if pump != null:
		oil_root.add_child(pump)

	# Guild and Order stations placed cleanly outside the Sacred Precinct perimeter (clear of every lot >= 4 m)
	var guild_st := [
		["xg_prayer_wheel_lathe_rig", Vector3(232.0, 0.0, 42.0), -PI * 0.5],
		["xg_spice_quern_rig", Vector3(17.0, 0.0, 338.0), PI],
		["tempest_archery_butts_and_target_wheel", Vector3(-234.0, 0.0, 34.0), PI * 0.5],
		["lily_opium_cake_press", Vector3(-232.0, 0.0, -228.0), PI * 0.25],
	]
	for gs_v: Variant in guild_st:
		var gs: Array = gs_v
		var gp: Vector3 = gs[1]
		gp.y = float(host.call("height_at", gp.x, gp.z)) - 0.02
		var grig: Node3D = KratorHeroStationRig.make(str(gs[0]), Transform3D(Basis(Vector3.UP, float(gs[2])), gp))
		if grig != null:
			town_root.add_child(grig)

	# Ceremonial Decree Palanquin waiting cleanly on South-East Kora Plaza
	host.call("place_runtime_glb", town_root, "res://data/vehicles/xanadu_palanquin.glb",
		"DecreePalanquin", Vector3(24.0, QbPrecinct.Y_KORA, 56.0), 0.35, 1.0, Vector3(2.4, 2.2, 3.4), static_body)

	# Rigged bactrian-camel caravan train arriving at Qiblai West Gate & Caravanserai
	var qb_pts := PackedVector3Array([
		Vector3(-410.0, BASE_Y, -32.0),
		Vector3(-348.0, BASE_Y, -28.0),
		Vector3(-288.0, BASE_Y, -24.0),
		Vector3(-238.0, BASE_Y, -14.0),
	])
	host.call("add_caravan_train", "bactrian-camel", 4, 5.5, qb_pts, 1.35)
