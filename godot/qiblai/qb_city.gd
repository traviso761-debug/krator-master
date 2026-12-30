extends RefCounted
## Qiblai — Holy Mandala City of the Decree, Citadel-Grade Sacred Precinct (Rainbow Temple &
## Grand Prismatic Council Chamber, Kora Square & Electrified Prayer-Wheel Arcades, Cardinal &
## Diagonal Avenues, 4 Corner Meditation Gardens, All 8 Equal-Area Monasteries), Outer Lay
## Mandala Quarters, Qiblai Oilfield & Nahr ash-Shalalat Riverfront (`godot/qiblai/qb_city.gd`).
## Canonical `settlements/qiblai/PLAN.md` (`px 922, 1595`, `-1,900 m` Vale flat).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const QbPrecinct := preload("res://qiblai/qb_precinct.gd")

const BASE_Y := -1900.0
const RIVER_Y := -1904.5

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


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Nahr ash-Shalalat River & Cataracts along east bank (x = 560..820)
	host.call("add_water_plane", "NahrAshShalalat", Vector3(680.0, RIVER_Y, 0.0), Vector2(280.0, 2000.0), Vector3(0.025, 0.085, 0.125), 0.04)

	# 2. Citadel-Grade Sacred Precinct (Central Rainbow Temple & Grand Prismatic Council Chamber,
	#    Kora Square & Prayer-Wheel Arcades, Cardinal/Diagonal Avenues, 4 Corner Meditation Gardens,
	#    and All 8 Equal-Area Monasteries with Electrified Night Lighting)
	var ibody := StaticBody3D.new()
	ibody.name = "QiblaiInteriorColliders"
	interiors_root.add_child(ibody)

	precinct = QbPrecinct.new()
	var pm: Dictionary = precinct.build(interiors_root, ibody)
	metrics["prayer_wheels"] = int(pm.get("prayer_wheels", 0))
	metrics["interiors"] = 10   # Rainbow Temple Grand Council Chamber + 8 Monasteries + 4 Gardens
	metrics["precinct"] = pm

	# 3. Outer Nested Lay Mandala Squares (Rich / Mid / Poor Quarters outside the ±218 m Sacred Precinct)
	#    plus Outer Mandala Wall & 4 Cardinal Gate Markets (half-width 365 m)
	var lots: Array = []
	var kit_dirs := {
		"qiblai": "res://data/qiblai/kits",
		"xanadu": "res://data/erewhon/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		lots.append({
			"id": "qb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})

	# Exclusion zones for systemic venues & cardinal avenues so zero lots overlap
	var keep_clear := [
		Vector3(-310.0, -32.0, 34.0),   # transshipment_caravanserai
		Vector3(60.0, 290.0, 36.0),     # magistrate_court
		Vector3(-290.0, 50.0, 30.0),    # mercenary_bourse
	]
	var sq_rings := [
		{"half": 248.0, "step": 26.0, "keys": ["qb_row_rich", "xa_rich_a", "qb_great_wheel", "qb_row_rich"]},
		{"half": 286.0, "step": 28.0, "keys": ["qb_row_mid", "xa_mid_a", "xa_mid_b", "qb_row_mid"]},
		{"half": 322.0, "step": 30.0, "keys": ["qb_row_poor", "xa_poor_a", "xa_poor_b", "qb_row_poor"]},
	]
	var lot_counter := 0
	for rd_v: Variant in sq_rings:
		var rd: Dictionary = rd_v
		var half := float(rd["half"])
		var step := float(rd["step"])
		var keys: Array = rd["keys"] as Array
		for side_i in range(4):
			var a := float(side_i) * PI * 0.5
			var nrm := Vector2(sin(a), cos(a))
			var tan_v := Vector2(cos(a), -sin(a))
			# Trim corners on E/W sides so perpendicular rows never collide at square corners
			var u_lim := half - (16.0 if side_i % 2 == 0 else 36.0)
			var u := -u_lim
			while u <= u_lim + 0.1:
				if absf(u) >= 24.0:
					var p2 := nrm * half + tan_v * u
					var ok_spot := true
					for kc: Vector3 in keep_clear:
						if Vector2(p2.x - kc.x, p2.y - kc.y).length() < kc.z:
							ok_spot = false
							break
					if ok_spot:
						var k := str(keys[lot_counter % keys.size()])
						var kit := "xanadu" if k.begins_with("xa_") else "qiblai"
						add_lot.call(kit, k, p2.x, p2.y, a + PI, 13.0, 11.0, 8.0)
						lot_counter += 1
				u += step

	# Outer Mandala Wall & 4 Cardinal Gate Markets (half-width ~ 365 m)
	var wall_r := 365.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		add_lot.call("qiblai", "qb_wall_gate", sin(a) * wall_r, cos(a) * wall_r, a + PI, 22.0, 14.0, 14.0)
		add_lot.call("qiblai", "qb_gate_market", sin(a) * (wall_r - 24.0), cos(a) * (wall_r - 24.0), a, 24.0, 18.0, 9.0)
		for wi: float in [-260.0, -170.0, -85.0, 85.0, 170.0, 260.0]:
			var wx := (sin(a) * wall_r) + cos(a) * wi
			var wz := (cos(a) * wall_r) - sin(a) * wi
			add_lot.call("qiblai", "qb_wall", wx, wz, a, 38.0, 6.0, 9.0)
		var ca := a + PI * 0.25
		add_lot.call("qiblai", "qb_wall_corner", sin(ca) * wall_r * 1.414, cos(ca) * wall_r * 1.414, a, 16.0, 16.0, 12.0)

	add_lot.call("xanadu", "xa_caravanserai", -310.0, -32.0, PI * 0.5, 28.0, 22.0, 9.0)
	lots[lots.size() - 1]["venue"] = "transshipment_caravanserai"

	# Systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3)
	var venue_lots: Array = []
	var add_venue := func(venue: String, kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		add_lot.call(kit, key, x, z, ry, w, d, h)
		var L: Dictionary = lots.pop_back()
		L["id"] = "qb.venue.%s" % venue
		L["venue"] = venue
		venue_lots.append(L)
	add_venue.call("magistrate_court", "qiblai", "qb_court_house", 60.0, 290.0, -PI * 0.5, 26.0, 30.0, 17.0)
	add_venue.call("mercenary_bourse", "highlands-rustic", "hl_rus_mercenary_bourse", -290.0, 50.0, PI, 19.0, 16.0, 23.0)

	host.call("place_multidir_kit_lots", kit_dirs, lots, "QiblaiMandala")
	host.call("place_multidir_kit_lots", {"qiblai": "res://data/kits", "highlands-rustic": "res://data/kits"}, venue_lots, "QiblaiVenues")

	# Register our bespoke Saffron History Monks Monastery (Order of Longsong, HM-03) at (+116, -116)
	# in placed_lots so qb_sim.gd & qiblai_test.gd anchor order_chapterhouse right at its Parabolic Gate!
	var saf_x := 116.0
	var saf_z := -116.0
	var saf_lot := {
		"id": "qb.monastery.saffron",
		"venue": "order_chapterhouse",
		"kit": "qiblai", "key": "qb_monastery", "v": 0,
		"x": saf_x, "y": float(host.call("height_at", saf_x, saf_z)) - 0.1, "z": saf_z,
		"ry": atan2(-saf_x, -saf_z),   # faces SW toward the Rainbow Temple down the NE Diagonal Avenue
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
