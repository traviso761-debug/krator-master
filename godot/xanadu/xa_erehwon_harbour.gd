extends RefCounted
## GRAND IMPERIAL HARBOUR, STONE QUAYS, BREAKWATER MOLES & CARGO PIERS OF EREHWON (`godot/xanadu/xa_erehwon_harbour.gd`)
## Upgrades Erehwon City's Lake Erehwon waterfront (`LAKE_LVL = -520.0 m`) into an imperial capital port:
##   1. 600 m Dressed-Ashlar Harbour Esplanade (`x = -304 .. +296 m`, `z = -21.5 .. -7.5 m`, deck `+2.35 m` above lake)
##      bridging cleanly behind the 6 lower `xa_quay` blocks (`z = -29 m`) and in front of Customs House, Governor's Court,
##      and the Harbour Warehouses (`z = +12..+14 m`), with stepped stone ghats, coping kerbs, and cast-bronze bollards;
##   2. Four Deep-Water Stone Cargo & Ferry Piers (`x = -218, -130, +128, +218 m`, `z = -21.5 .. -88.0 m`, width `14.0 m`)
##      framing the open central Imperial Water-Gate Basin (`x = -115 .. +115 m`) on the exact Golden Way -> Bay Dome axis;
##   3. Twin Sweeping Stone Outer Breakwater Moles (`West Mole` from `x = -300` to `(-158, -126)`, `East Mole` from `x = +292`
##      to `(+152, -126)`) crowned with Twin Octagonal Turquoise-Domed Harbour Beacon Lighthouses (`+16.8 m`);
##   4. Six Heavy Timber-and-Bronze Pivoting Harbour Jib Cranes + Four Open-Arcaded Bonded Transit Sheds stocked with
##      catalog cargo props (`XaFurnish` barrels, crates, silk bale racks, grain bins, weigh scales, tally boards);
##   5. Ten additional moored Lake Erehwon barges, launches, and lighters berthed alongside the deep-water piers, plus
##      walkable `ImperialHarbourColliders` (`FLOORS`) and street `ways` so `PlacedErehwonSim` citizens & porters walk the quays.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

const LAKE_LVL := -520.0
const DECK_H := 2.35          # Esplanade & main stone pier deck height above LAKE_LVL (-517.65 m)
const LOWER_GHAT_H := 0.55    # Waterline barge-loading step height above LAKE_LVL (-519.45 m)
const BED_Y := -6.8           # Masonry foundation depth below LAKE_LVL (-526.8 m)

const PIER_XS := [-218.0, -130.0, 128.0, 218.0]
const PIER_W := 14.0
const PIER_Z0 := -21.5
const PIER_Z1 := -88.0


static func enabled() -> bool:
	return not OS.get_cmdline_user_args().has("--no-grand-quays")


## Injects walkable harbour ways, focal gathering plazas on the four stone piers, and 10 berthed Lake Erehwon vessels
## into `laid` so both `KratorMultikitCity` (`Boats`) and `PlacedErehwonSim` (`ways` & `focal_squares`) include the Grand Quays.
static func augment_erehwon_laid(laid: Dictionary) -> Dictionary:
	if not enabled():
		return laid
	var out := laid.duplicate()

	# 1. Harbour Esplanade, 4 Deep-Water Cargo Piers, and Twin Breakwater Mole walkways for sim navigation
	var ways: Array = (laid.get("ways", []) as Array).duplicate()
	ways.append({"tag": "Imperial Harbour Esplanade", "cls": "avenue", "w": 10.0, "pts": [[-300.0, -14.5], [-218.0, -14.5], [-130.0, -14.5], [0.0, -14.5], [128.0, -14.5], [218.0, -14.5], [292.0, -14.5]]})
	for px: float in PIER_XS:
		ways.append({"tag": "Imperial Cargo Pier %d" % int(px), "cls": "street", "w": 8.0, "pts": [[px, -14.5], [px, -52.0], [px, -84.0]]})
	ways.append({"tag": "West Harbour Breakwater Mole", "cls": "street", "w": 7.0, "pts": [[-296.0, -14.5], [-296.0, -72.0], [-252.0, -112.0], [-162.0, -124.0]]})
	ways.append({"tag": "East Harbour Breakwater Mole", "cls": "street", "w": 7.0, "pts": [[288.0, -14.5], [288.0, -72.0], [244.0, -112.0], [156.0, -124.0]]})
	out["ways"] = ways

	# 2. Focal squares on the piers & esplanade so citizens & merchants gather at the cranes and beacon heads
	var sqs: Array = (laid.get("focal_squares", []) as Array).duplicate()
	sqs.append({"id": "harbour_west_wharf", "name": "West Bonded Cargo Wharf", "cx": -218.0, "cz": -54.0, "r": 12.0})
	sqs.append({"id": "harbour_customs_pier", "name": "Imperial Customs Pier", "cx": -130.0, "cz": -54.0, "r": 12.0})
	sqs.append({"id": "harbour_governor_pier", "name": "Governor's Trade Pier", "cx": 128.0, "cz": -54.0, "r": 12.0})
	sqs.append({"id": "harbour_east_wharf", "name": "East Grain & Timber Wharf", "cx": 218.0, "cz": -54.0, "r": 12.0})
	out["focal_squares"] = sqs

	# 3. Ten additional moored Lake Erehwon barges & launches cleanly berthed alongside the 4 deep-water piers
	# (Each `xa_lake_barge` is ~28 m long x 7 m wide; spaced >= 18 m clear of existing boats at (-175,-46), (85,-46), (-42,-38), (42,-38))
	var boats: Array = (laid.get("boats", []) as Array).duplicate()
	var extra_boats := [
		{"id": "er:boat:imp_barge_w1", "kit": "xanadu", "key": "xa_lake_barge", "v": 0, "x": -231.5, "z": -62.0, "ry": 0.0, "y": 0.12},
		{"id": "er:boat:imp_barge_w2", "kit": "xanadu", "key": "xa_lake_barge", "v": 1, "x": -204.5, "z": -70.0, "ry": PI, "y": 0.12},
		{"id": "er:boat:imp_barge_c1", "kit": "xanadu", "key": "xa_lake_barge", "v": 0, "x": -116.5, "z": -66.0, "ry": 0.0, "y": 0.12},
		{"id": "er:boat:imp_barge_c2", "kit": "xanadu", "key": "xa_barge", "v": 0, "x": 114.0, "z": -68.0, "ry": 0.0, "y": 0.14},
		{"id": "er:boat:imp_barge_e1", "kit": "xanadu", "key": "xa_lake_barge", "v": 1, "x": 204.5, "z": -62.0, "ry": 0.0, "y": 0.12},
		{"id": "er:boat:imp_barge_e2", "kit": "xanadu", "key": "xa_lake_barge", "v": 0, "x": 231.5, "z": -72.0, "ry": PI, "y": 0.12},
		{"id": "er:boat:imp_launch_w", "kit": "xanadu", "key": "xa_launch", "v": 0, "x": -143.0, "z": -76.0, "ry": 0.05, "y": 0.10},
		{"id": "er:boat:imp_launch_e", "kit": "xanadu", "key": "xa_launch", "v": 1, "x": 141.0, "z": -76.0, "ry": -0.05, "y": 0.10},
		{"id": "er:boat:imp_mole_w", "kit": "xanadu", "key": "xa_launch", "v": 1, "x": -278.0, "z": -56.0, "ry": 0.02, "y": 0.10},
		{"id": "er:boat:imp_mole_e", "kit": "xanadu", "key": "xa_launch", "v": 0, "x": 270.0, "z": -56.0, "ry": -0.02, "y": 0.10},
	]
	boats.append_array(extra_boats)
	out["boats"] = boats
	return out


## Keepout rectangles for `KDocks` so wooden finger-piers only spawn outside the stone Imperial Harbour (`x < -310` or `x > +302`).
static func dock_keepouts() -> Array:
	if not enabled():
		return []
	return [
		{"key": "imperial_harbour_quay", "x": -4.0, "z": -68.0, "ry": 0.0, "w": 620.0, "d": 132.0},
	]


class MeshBucket:
	var st := SurfaceTool.new()
	var count := 0
	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func add_box(xf: Transform3D, size: Vector3) -> void:
		var bm := BoxMesh.new()
		bm.size = size
		st.append_from(bm, 0, xf)
		count += 1

	func add_cyl(xf: Transform3D, r_top: float, r_bot: float, h: float, segs: int = 10) -> void:
		var cm := CylinderMesh.new()
		cm.top_radius = r_top
		cm.bottom_radius = r_bot
		cm.height = h
		cm.radial_segments = segs
		cm.rings = 0
		st.append_from(cm, 0, xf)
		count += 1

	func add_dome(xf: Transform3D, radius: float, h: float, segs: int = 14) -> void:
		var sm := SphereMesh.new()
		sm.radius = radius
		sm.height = h
		sm.is_hemisphere = true
		sm.radial_segments = segs
		sm.rings = 6
		st.append_from(sm, 0, xf)
		count += 1


static func _add_col_box(body: StaticBody3D, xf: Transform3D, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = xf
	body.add_child(cs)


static func build(parent: Node3D, h_fn: Callable) -> Dictionary:
	if not enabled():
		return {"enabled": false}
	var t0 := Time.get_ticks_msec()
	var root := Node3D.new()
	root.name = "ImperialHarbour"
	root.set_meta("inspector_building", {
		"name": "Lake Gate Grand Imperial Quays & Customs Harbour",
		"owner": "Imperial Harbourmaster & Fifth Customs Office",
		"nation": "Sultanate of Xanadu",
		"subfaction": "Lake Erehwon Barge Guilds & Bonded Customs",
		"condition": "Sound · Active imperial stone port",
	})
	parent.add_child(root)

	var bodies_root := Node3D.new()
	bodies_root.name = "ImperialHarbourBodies"
	root.add_child(bodies_root)

	var body := StaticBody3D.new()
	body.name = "ImperialHarbourColliders"
	bodies_root.add_child(body)

	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_glass: Material = hlp.call("make_moonglass_material", 1.5, 1.6) as Material if hlp != null else pal["gold_trim"] as Material

	var b_ashlar := MeshBucket.new()      # sandstone_ashlar: quay walls, arches, shed pillars
	var b_basalt := MeshBucket.new()      # slate_wall: submerged wet plinths & breakwater armour
	var b_paving := MeshBucket.new()      # flagstone: main esplanade, pier & mole decks
	var b_coping := MeshBucket.new()      # marble_wall: dressed white/cream kerbs, steps & beacon trim
	var b_timber := MeshBucket.new()      # timber_beam: crane masts/jibs, roof trusses, fenders
	var b_bronze := MeshBucket.new()      # bronze_trim: bollards, mooring rings, crane gears, chains
	var b_turq := MeshBucket.new()        # turquoise_tile: lighthouse & customs shed domes/cornices
	var b_roof := MeshBucket.new()        # celadon_roof: transit shed pitched hip roofs
	var b_glass := MeshBucket.new()       # moonglass: beacon lanterns & pier lamps

	var y_deck := LAKE_LVL + DECK_H
	var y_bed := LAKE_LVL + BED_Y
	var wall_h := y_deck - y_bed

	# ---- 1. 600 m CONTINUOUS ESPLANADE SEAWALL & PROMENADE (x = -304 .. +296, z = -21.5 .. -7.5) ----
	# Segmented cleanly into 12 x 50 m stone bays with coping kerbs, bronze bollards, and landward approach ramps
	var esp_x0 := -304.0
	var esp_x1 := 296.0
	var esp_w := esp_x1 - esp_x0
	var esp_cx := (esp_x0 + esp_x1) * 0.5
	var esp_z_front := -21.5
	var esp_z_back := -7.5
	var esp_d := esp_z_back - esp_z_front
	var esp_cz := (esp_z_front + esp_z_back) * 0.5

	b_basalt.add_box(Transform3D(Basis.IDENTITY, Vector3(esp_cx, LAKE_LVL - 2.2, esp_cz)), Vector3(esp_w, 5.2, esp_d + 0.6))
	b_ashlar.add_box(Transform3D(Basis.IDENTITY, Vector3(esp_cx, LAKE_LVL + 1.15, esp_cz)), Vector3(esp_w, 2.30, esp_d))
	b_paving.add_box(Transform3D(Basis.IDENTITY, Vector3(esp_cx, y_deck - 0.12, esp_cz)), Vector3(esp_w, 0.26, esp_d - 0.3))
	_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(esp_cx, y_deck - 0.45, esp_cz)), Vector3(esp_w, 0.90, esp_d))

	# Front & back dressed marble coping kerbs + cast-bronze bollards every 10 m
	b_coping.add_box(Transform3D(Basis.IDENTITY, Vector3(esp_cx, y_deck + 0.04, esp_z_front + 0.35)), Vector3(esp_w, 0.22, 0.70))
	var bx := esp_x0 + 6.0
	while bx <= esp_x1 - 6.0:
		# Skip pier mouths & quay bridge stairs for bollards
		var near_open := false
		for px: float in PIER_XS:
			if absf(bx - px) < 7.5:
				near_open = true
		for qx: float in [-260.0, -175.0, -85.0, 0.0, 85.0, 170.0]:
			if absf(bx - qx) < 4.5:
				near_open = true
		if not near_open:
			b_bronze.add_cyl(Transform3D(Basis.IDENTITY, Vector3(bx, y_deck + 0.28, esp_z_front + 0.45)), 0.17, 0.22, 0.56, 10)
			b_bronze.add_cyl(Transform3D(Basis.IDENTITY, Vector3(bx, y_deck + 0.54, esp_z_front + 0.45)), 0.24, 0.20, 0.10, 10)
		bx += 10.0

	# Connecting stone step-flights from Esplanade (z = -21.5, y = +2.35) down to the 6 lower `xa_quay` decks (z = -25.4, y = +1.18 / +2.40)
	for qx: float in [-260.0, -175.0, -85.0, 0.0, 85.0, 170.0]:
		var target_h := 2.35 if absf(qx) < 1.0 else 1.18
		_build_stair_flight(b_coping, b_ashlar, body, Vector3(qx, y_deck, esp_z_front), Vector3(qx, LAKE_LVL + target_h, -25.3), 5.6, 7)

	# Landward stone threshold ramps/steps along z = -7.5 -> -2.0 so streets & citizens transition smoothly at every height
	for rx: float in [-285.0, -218.0, -155.0, -105.0, -45.0, 0.0, 45.0, 105.0, 155.0, 218.0, 275.0]:
		var gy := float(h_fn.call(rx, -2.0))
		_build_stair_flight(b_paving, b_ashlar, body, Vector3(rx, y_deck, esp_z_back), Vector3(rx, gy + 0.04, -2.0), 8.4, 6)

	# Central Imperial Water-Gate Grand Ceremonial Ghat (`x = -24 .. +24`, `z = -36 .. -46` clear of `xa_harbour_quay` at `0, -29`)
	# Flanking ceremonial stone belvedere bastions at `x = -34` and `x = +34` framing the view to Bay Dome!
	for sx: float in [-1.0, 1.0]:
		var bx_c := sx * 36.0
		var bz_c := -26.5
		b_basalt.add_box(Transform3D(Basis.IDENTITY, Vector3(bx_c, LAKE_LVL - 2.0, bz_c)), Vector3(11.0, 5.2, 11.0))
		b_ashlar.add_box(Transform3D(Basis.IDENTITY, Vector3(bx_c, LAKE_LVL + 1.45, bz_c)), Vector3(10.4, 2.9, 10.4))
		b_coping.add_box(Transform3D(Basis.IDENTITY, Vector3(bx_c, y_deck + 0.35, bz_c)), Vector3(10.8, 0.45, 10.8))
		_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(bx_c, y_deck, bz_c)), Vector3(10.6, 1.2, 10.6))
		_build_harbour_brazier(b_coping, b_bronze, b_glass, Vector3(bx_c, y_deck + 0.58, bz_c - 3.6))

	# ---- 2. FOUR DEEP-WATER IMPERIAL STONE CARGO & FERRY PIERS (`x = -218, -130, +128, +218`, `z = -21.5 .. -88.0`) ----
	var furn_recs: Array = []
	var crane_n := 0
	var shed_n := 0
	for p_idx in PIER_XS.size():
		var px: float = PIER_XS[p_idx]
		var plen := absf(PIER_Z1 - PIER_Z0)
		var pcz := (PIER_Z0 + PIER_Z1) * 0.5
		b_basalt.add_box(Transform3D(Basis.IDENTITY, Vector3(px, y_bed + wall_h * 0.35, pcz)), Vector3(PIER_W + 0.8, wall_h * 0.72, plen + 0.6))
		b_ashlar.add_box(Transform3D(Basis.IDENTITY, Vector3(px, LAKE_LVL + 1.10, pcz)), Vector3(PIER_W, 2.50, plen))
		b_paving.add_box(Transform3D(Basis.IDENTITY, Vector3(px, y_deck - 0.10, pcz)), Vector3(PIER_W - 0.5, 0.24, plen - 0.4))
		_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(px, y_deck - 0.45, pcz)), Vector3(PIER_W, 0.90, plen))

		# Pierhead rounded/octagonal stone bullnose & harbour lamp standard at z = -88
		b_basalt.add_cyl(Transform3D(Basis.IDENTITY, Vector3(px, LAKE_LVL - 1.5, PIER_Z1)), PIER_W * 0.54, PIER_W * 0.60, 6.2, 12)
		b_ashlar.add_cyl(Transform3D(Basis.IDENTITY, Vector3(px, LAKE_LVL + 1.2, PIER_Z1)), PIER_W * 0.50, PIER_W * 0.52, 2.4, 12)
		b_coping.add_cyl(Transform3D(Basis.IDENTITY, Vector3(px, y_deck - 0.04, PIER_Z1)), PIER_W * 0.52, PIER_W * 0.52, 0.24, 12)
		_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(px, y_deck - 0.45, PIER_Z1 - 2.5)), Vector3(PIER_W * 0.85, 0.90, 6.0))
		_build_harbour_brazier(b_coping, b_bronze, b_glass, Vector3(px, y_deck + 0.08, PIER_Z1 - 1.2))

		# Timber rub-rail fenders & bronze mooring bollards along both pier flanks
		for side: float in [-1.0, 1.0]:
			var fx := px + side * (PIER_W * 0.5 + 0.14)
			b_coping.add_box(Transform3D(Basis.IDENTITY, Vector3(px + side * (PIER_W * 0.5 - 0.30), y_deck + 0.04, pcz)), Vector3(0.60, 0.20, plen))
			var fz := PIER_Z0 - 6.0
			while fz >= PIER_Z1 + 6.0:
				b_timber.add_box(Transform3D(Basis.IDENTITY, Vector3(fx, LAKE_LVL + 0.95, fz)), Vector3(0.26, 2.50, 0.32))
				b_bronze.add_cyl(Transform3D(Basis.IDENTITY, Vector3(px + side * (PIER_W * 0.5 - 0.45), y_deck + 0.26, fz)), 0.15, 0.19, 0.52, 8)
				fz -= 9.5

			# Side stepped barge-loading ghat pockets mid-pier (`z = -56..-64`) descending to `LAKE_LVL + 0.55 m`
			var gz := -60.0
			b_ashlar.add_box(Transform3D(Basis.IDENTITY, Vector3(px + side * (PIER_W * 0.5 + 1.1), LAKE_LVL - 0.5, gz)), Vector3(2.2, 2.2, 9.0))
			b_coping.add_box(Transform3D(Basis.IDENTITY, Vector3(px + side * (PIER_W * 0.5 + 1.1), LAKE_LVL + LOWER_GHAT_H - 0.08, gz)), Vector3(2.3, 0.20, 9.1))
			_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(px + side * (PIER_W * 0.5 + 1.1), LAKE_LVL + LOWER_GHAT_H - 0.25, gz)), Vector3(2.2, 0.50, 9.0))

		# Heavy Pivoting Timber-and-Bronze Harbour Jib Cranes (2 on outer cargo wharves, 1 on inner piers = 6 cranes!)
		var crane_zs := [-46.0, -76.0] if (p_idx == 0 or p_idx == 3) else [-74.0]
		for cz: float in crane_zs:
			var side_dir := -1.0 if px < 0.0 else 1.0
			_build_harbour_crane(b_coping, b_timber, b_bronze, body, Vector3(px + side_dir * 3.6, y_deck, cz), side_dir * 0.65 + float(p_idx) * 0.22)
			crane_n += 1

		# Open-Arcaded Bonded Customs & Cargo Transit Shed near the root of each pier (`z = -28 .. -42`)
		_build_transit_shed(b_ashlar, b_coping, b_timber, b_roof, b_turq, body, Vector3(px, y_deck, -34.5), 10.4, 13.0, 4.4)
		shed_n += 1

		# Authentic Xanadu catalog cargo & customs props inside/beside each transit shed (`XaFurnish` MultiMesh!)
		var sy := y_deck + 0.02
		furn_recs.append_array([
			{"key": "xanadu_works_weigh_scale", "x": px - 2.6, "y": sy, "z": -31.0, "ry": 0.0},
			{"key": "xanadu_works_tally_board", "x": px + 3.6, "y": sy, "z": -29.2, "ry": PI},
			{"key": "xanadu_expat_samsarah_counting_desk", "x": px + 2.2, "y": sy, "z": -31.5, "ry": PI * 0.5},
			{"key": "xanadu_caravan_silk_bale_rack", "x": px - 3.2, "y": sy, "z": -36.0, "ry": PI * 0.5},
			{"key": "xanadu_trade_barrel", "x": px + 3.2, "y": sy, "z": -36.5, "ry": 0.2},
			{"key": "xanadu_trade_barrel", "x": px + 3.4, "y": sy, "z": -38.1, "ry": 1.1},
			{"key": "xanadu_common_relic_crate", "x": px - 3.0, "y": sy, "z": -39.2, "ry": 0.15},
			{"key": "xanadu_trade_bin", "x": px + 2.8, "y": sy, "z": -50.5, "ry": -PI * 0.5},
			{"key": "xanadu_cable_drum", "x": px - 2.9, "y": sy, "z": -52.5, "ry": 0.4},
		])

	# ---- 3. TWIN SWEEPING OUTER STONE BREAKWATER MOLES & HARBOUR BEACON LIGHTHOUSES ----
	var west_mole := [Vector2(-296.0, -18.0), Vector2(-296.0, -74.0), Vector2(-252.0, -114.0), Vector2(-162.0, -125.0)]
	var east_mole := [Vector2(288.0, -18.0), Vector2(288.0, -74.0), Vector2(244.0, -114.0), Vector2(156.0, -125.0)]
	for m_idx in 2:
		var pts: Array = west_mole if m_idx == 0 else east_mole
		var sea_sign := -1.0 if m_idx == 0 else 1.0
		for seg_i in range(pts.size() - 1):
			_build_mole_segment(b_basalt, b_ashlar, b_paving, b_coping, b_bronze, body, pts[seg_i] as Vector2, pts[seg_i + 1] as Vector2, 9.6, y_deck, sea_sign)
		var head: Vector2 = pts[-1]
		_build_beacon_tower(root, b_basalt, b_ashlar, b_coping, b_turq, b_bronze, b_glass, body, Vector3(head.x, y_deck, head.y), m_idx)

	# Commit batched PBR meshes
	var buckets := [
		["HarbourBasaltPlinths", b_basalt, pal["slate_wall"]],
		["HarbourAshlarWalls", b_ashlar, pal["sandstone_ashlar"]],
		["HarbourFlagstoneDecks", b_paving, pal["flagstone"]],
		["HarbourMarbleCoping", b_coping, pal["marble_wall"]],
		["HarbourTimberCranes", b_timber, pal["timber_beam"]],
		["HarbourBronzeHardware", b_bronze, pal["bronze_trim"]],
		["HarbourTurquoiseDomes", b_turq, pal["turquoise_tile"]],
		["HarbourCeladonRoofs", b_roof, pal["celadon_roof"]],
		["HarbourMoonglassLamps", b_glass, mat_glass],
	]
	var mesh_n := 0
	for b_spec: Array in buckets:
		var mb: MeshBucket = b_spec[1]
		if mb.count <= 0:
			continue
		mb.st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.name = str(b_spec[0])
		mi.mesh = mb.st.commit()
		mi.material_override = b_spec[2] as Material
		if str(b_spec[0]) == "HarbourMoonglassLamps":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		mesh_n += 1

	var cargo_pieces := 0
	if not furn_recs.is_empty():
		var fz := XaFurnish.new()
		fz.draw(root, furn_recs, "HarbourCargoFurniture", false, 140.0)
		cargo_pieces = int(fz.stats.get("pieces", 0))

	return {
		"enabled": true,
		"piers": PIER_XS.size(),
		"moles": 2,
		"beacons": 2,
		"cranes": crane_n,
		"transit_sheds": shed_n,
		"cargo_pieces": cargo_pieces,
		"meshes": mesh_n,
		"colliders": body.get_child_count(),
		"ms": Time.get_ticks_msec() - t0,
	}


static func _build_stair_flight(b_tread: MeshBucket, b_cheek: MeshBucket, body: StaticBody3D, from_p: Vector3, to_p: Vector3, width: float, steps: int) -> void:
	var n := maxi(2, steps)
	var d2 := Vector2(to_p.x - from_p.x, to_p.z - from_p.z)
	var run := d2.length()
	if run < 0.25:
		return
	var yaw := atan2(d2.x, d2.y)
	var basis := Basis(Vector3.UP, yaw)
	var step_d := run / float(n)
	for i in n:
		var t := (float(i) + 0.5) / float(n)
		var p := from_p.lerp(to_p, t)
		var y_top := lerpf(from_p.y, to_p.y, float(i + 1) / float(n))
		var h := maxf(0.28, absf(from_p.y - to_p.y) / float(n) + 0.36)
		b_tread.add_box(Transform3D(basis, Vector3(p.x, y_top - h * 0.5, p.z)), Vector3(width, h, step_d + 0.08))
	for sx: float in [-1.0, 1.0]:
		var mid := (from_p + to_p) * 0.5 + basis * Vector3(sx * (width * 0.5 + 0.22), 0.12, 0.0)
		var slope_ang := -atan2(to_p.y - from_p.y, run)
		var r_basis := basis * Basis(Vector3.RIGHT, slope_ang)
		b_cheek.add_box(Transform3D(r_basis, mid), Vector3(0.42, 0.65, sqrt(run * run + pow(to_p.y - from_p.y, 2.0)) + 0.3))
	var slope_a := -atan2(to_p.y - from_p.y, run)
	var ramp_len := sqrt(run * run + pow(to_p.y - from_p.y, 2.0))
	var c_basis := basis * Basis(Vector3.RIGHT, slope_a)
	_add_col_box(body, Transform3D(c_basis, (from_p + to_p) * 0.5 - c_basis.y * 0.22), Vector3(width, 0.44, ramp_len + 0.2))


static func _build_harbour_crane(b_stone: MeshBucket, b_wood: MeshBucket, b_bronze: MeshBucket, body: StaticBody3D, base_p: Vector3, swing_yaw: float) -> void:
	# Dressed octagonal stone pivot plinth + solid collider
	b_stone.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 0.55, 0.0)), 1.35, 1.55, 1.10, 8)
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 1.18, 0.0)), 0.72, 0.78, 0.22, 12)
	_add_col_box(body, Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 2.4, 0.0)), Vector3(2.8, 4.8, 2.8))

	var cb := Basis(Vector3.UP, swing_yaw)
	# King-post timber mast (7.8 m tall) + twin diagonal backstays + treadwheel winch housing
	b_wood.add_cyl(Transform3D(cb, base_p + Vector3(0.0, 4.9, 0.0)), 0.28, 0.36, 7.6, 10)
	b_wood.add_box(Transform3D(cb, base_p + cb * Vector3(0.0, 2.45, -1.35)), Vector3(1.85, 2.30, 2.10))
	# Twin timber treadwheel rims inside housing
	for sx: float in [-0.72, 0.72]:
		b_wood.add_cyl(Transform3D(cb * Basis(Vector3.FORWARD, PI * 0.5), base_p + cb * Vector3(sx, 2.55, -1.35)), 1.35, 1.35, 0.18, 14)
		b_bronze.add_cyl(Transform3D(cb * Basis(Vector3.FORWARD, PI * 0.5), base_p + cb * Vector3(sx, 2.55, -1.35)), 0.26, 0.26, 0.26, 10)

	# Raking 7.4 m heavy timber jib boom + lower compression strut + bronze head-sheave & hanging cargo hook chain
	var jib_ang := deg_to_rad(-38.0)
	var jb := cb * Basis(Vector3.RIGHT, jib_ang)
	b_wood.add_box(Transform3D(jb, base_p + cb * Vector3(0.0, 6.8, 2.55)), Vector3(0.36, 0.42, 7.4))
	var sb := cb * Basis(Vector3.RIGHT, deg_to_rad(-54.0))
	b_wood.add_box(Transform3D(sb, base_p + cb * Vector3(0.0, 4.6, 1.85)), Vector3(0.28, 0.30, 4.6))
	var tip := base_p + cb * Vector3(0.0, 9.05, 5.35)
	b_bronze.add_cyl(Transform3D(cb * Basis(Vector3.FORWARD, PI * 0.5), tip), 0.34, 0.34, 0.24, 12)
	# Hanging bronze hoist chain & suspended bound timber cargo crate above the berth
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, tip - Vector3(0.0, 2.25, 0.0)), 0.045, 0.045, 4.5, 6)
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, tip - Vector3(0.0, 4.55, 0.0)), 0.20, 0.12, 0.28, 8)
	b_wood.add_box(Transform3D(cb, tip - Vector3(0.0, 5.25, 0.0)), Vector3(1.25, 1.10, 1.45))


static func _build_transit_shed(b_wall: MeshBucket, b_trim: MeshBucket, b_wood: MeshBucket, b_roof: MeshBucket, b_turq: MeshBucket, body: StaticBody3D, center: Vector3, w: float, d: float, h: float) -> void:
	# Walkable open-colonnaded customs transit pavilion (4 corner piers + 2 mid-side piers -> fully open 4-way cargo aisles!)
	var hw := w * 0.5 - 0.55
	var hd := d * 0.5 - 0.55
	for px: float in [-hw, hw]:
		for pz: float in [-hd, 0.0, hd]:
			var p := center + Vector3(px, h * 0.5, pz)
			b_wall.add_box(Transform3D(Basis.IDENTITY, p), Vector3(0.88, h, 0.88))
			b_trim.add_box(Transform3D(Basis.IDENTITY, center + Vector3(px, 0.22, pz)), Vector3(1.06, 0.44, 1.06))
			b_trim.add_box(Transform3D(Basis.IDENTITY, center + Vector3(px, h - 0.18, pz)), Vector3(1.08, 0.36, 1.08))
			_add_col_box(body, Transform3D(Basis.IDENTITY, p), Vector3(0.92, h, 0.92))

	# Perimeter stone architrave, turquoise glazed tile frieze, timber tie-beams, and celadon hipped roof
	b_wall.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h + 0.32, 0.0)), Vector3(w + 0.2, 0.64, d + 0.2))
	b_turq.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h + 0.52, 0.0)), Vector3(w + 0.32, 0.26, d + 0.32))
	for pz: float in [-hd, 0.0, hd]:
		b_wood.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h - 0.12, pz)), Vector3(w - 0.4, 0.26, 0.30))
	# Two-tier overhanging celadon tiled roof + gilded/turquoise ridge crest
	b_roof.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h + 0.92, 0.0)), Vector3(w + 1.5, 0.46, d + 1.5))
	b_roof.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h + 1.44, 0.0)), Vector3(w * 0.64, 0.62, d * 0.74))
	b_turq.add_box(Transform3D(Basis.IDENTITY, center + Vector3(0.0, h + 1.88, 0.0)), Vector3(0.55, 0.34, d * 0.62))


static func _build_mole_segment(b_basalt: MeshBucket, b_ashlar: MeshBucket, b_pave: MeshBucket, b_cope: MeshBucket, b_bronze: MeshBucket, body: StaticBody3D, a: Vector2, b: Vector2, w: float, y_deck: float, sea_sign: float) -> void:
	var dir := b - a
	var seg_len := dir.length()
	if seg_len < 0.5:
		return
	var mid := (a + b) * 0.5
	var yaw := atan2(dir.x, dir.y)
	var basis := Basis(Vector3.UP, yaw)
	var c3 := Vector3(mid.x, 0.0, mid.y)

	# Heavy battered basalt wave-armour footing down to -528 m + dressed ashlar mole core + flagstone walkway
	b_basalt.add_box(Transform3D(basis, Vector3(c3.x, LAKE_LVL - 2.6, c3.z)), Vector3(w + 3.4, 6.8, seg_len + 2.4))
	b_ashlar.add_box(Transform3D(basis, Vector3(c3.x, LAKE_LVL + 1.15, c3.z)), Vector3(w + 0.6, 2.55, seg_len + 1.2))
	b_pave.add_box(Transform3D(basis, Vector3(c3.x, y_deck - 0.10, c3.z)), Vector3(w - 0.8, 0.26, seg_len + 0.8))
	_add_col_box(body, Transform3D(basis, Vector3(c3.x, y_deck - 0.45, c3.z)), Vector3(w + 0.4, 0.90, seg_len + 1.0))

	# Raised lakeward storm-parapet wall (`+1.15 m` above mole deck) on outer flank + harbor-side bollards
	var p_pos := Vector3(c3.x, y_deck + 0.58, c3.z) + basis * Vector3(sea_sign * (w * 0.5 - 0.48), 0.0, 0.0)
	b_ashlar.add_box(Transform3D(basis, p_pos), Vector3(0.92, 1.16, seg_len + 0.8))
	b_cope.add_box(Transform3D(basis, p_pos + Vector3(0.0, 0.64, 0.0)), Vector3(1.12, 0.18, seg_len + 0.9))
	_add_col_box(body, Transform3D(basis, p_pos), Vector3(0.96, 1.25, seg_len + 0.8))

	var n_bol := maxi(2, int(seg_len / 11.0))
	for i in n_bol:
		var t := (float(i) + 0.5) / float(n_bol) - 0.5
		var bp := Vector3(c3.x, y_deck + 0.26, c3.z) + basis * Vector3(-sea_sign * (w * 0.5 - 0.55), 0.0, t * seg_len)
		b_bronze.add_cyl(Transform3D(Basis.IDENTITY, bp), 0.16, 0.20, 0.52, 8)


static func _build_beacon_tower(root: Node3D, b_basalt: MeshBucket, b_ashlar: MeshBucket, b_cope: MeshBucket, b_turq: MeshBucket, b_bronze: MeshBucket, b_glass: MeshBucket, body: StaticBody3D, base_p: Vector3, idx: int) -> void:
	# Circular basalt mole-head bastion + octagonal battered limestone/marble beacon tower + turquoise cupola + night OmniLight3D
	b_basalt.add_cyl(Transform3D(Basis.IDENTITY, Vector3(base_p.x, LAKE_LVL - 2.2, base_p.z)), 8.2, 9.8, 7.2, 14)
	b_ashlar.add_cyl(Transform3D(Basis.IDENTITY, Vector3(base_p.x, LAKE_LVL + 1.25, base_p.z)), 7.6, 8.0, 2.5, 14)
	b_cope.add_cyl(Transform3D(Basis.IDENTITY, Vector3(base_p.x, base_p.y + 0.06, base_p.z)), 7.8, 7.8, 0.26, 14)
	_add_col_box(body, Transform3D(Basis.IDENTITY, Vector3(base_p.x, base_p.y - 0.45, base_p.z)), Vector3(13.6, 0.90, 13.6))

	# Tower drum (11.5 m shaft) + corbelled gallery + 6 bronze lantern colonnettes + moonglass beacon core + turquoise dome
	b_ashlar.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 5.2, 0.0)), 2.55, 3.35, 10.2, 8)
	b_cope.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 10.55, 0.0)), 3.15, 2.65, 0.65, 8)
	b_turq.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 9.65, 0.0)), 2.64, 2.70, 0.72, 8)
	_add_col_box(body, Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 6.2, 0.0)), Vector3(5.8, 12.4, 5.8))

	for k in 6:
		var a := TAU * float(k) / 6.0
		b_bronze.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(cos(a) * 2.15, 12.2, sin(a) * 2.15)), 0.14, 0.16, 2.65, 8)
	b_glass.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 12.15, 0.0)), 1.38, 1.38, 2.35, 12)
	b_cope.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 13.65, 0.0)), 2.65, 2.80, 0.36, 8)
	b_turq.add_dome(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 13.82, 0.0)), 2.45, 2.55, 14)
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, base_p + Vector3(0.0, 16.75, 0.0)), 0.05, 0.18, 1.65, 8)

	var om := OmniLight3D.new()
	om.name = "HarbourMoleBeacon_%d" % idx
	om.position = base_p + Vector3(0.0, 12.2, 0.0)
	om.light_color = Color(1.0, 0.78, 0.42)
	om.light_energy = 2.4
	om.omni_range = 64.0
	om.shadow_enabled = false
	root.add_child(om)


static func _build_harbour_brazier(b_stone: MeshBucket, b_bronze: MeshBucket, b_glass: MeshBucket, pos: Vector3) -> void:
	b_stone.add_cyl(Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 0.55, 0.0)), 0.38, 0.48, 1.10, 8)
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 1.95, 0.0)), 0.10, 0.15, 1.75, 8)
	b_bronze.add_cyl(Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 2.90, 0.0)), 0.42, 0.22, 0.34, 10)
	b_glass.add_dome(Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 3.05, 0.0)), 0.32, 0.42, 10)
