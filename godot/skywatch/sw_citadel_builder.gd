extends RefCounted
## Builds the Unified Godot-Native Skywatch Grand Observatory & Astrological Priory:
## 1. Straight Royal Processional Axis: Stream Bridge -> Pilgrim Gate -> Sacred Hearth Court
## 2. Tier I (+14.0 m): Walkable Furnished *Scholars' Residence Cloister* (West) & *Visitor/Envoy Guesthouse* (East)
## 3. Tier II (+34.0 m): Walkable Furnished *Grand Ephemeris Library* (NW) & *Ceremonial Sanctuary of the Six Moons* (South)
## 4. Tier III (+42.4 m): Walkable *Grand Planetarium & Live Synchronized 6-Moon Mechanical Orrery Rotunda*
## 5. Tier IV (+70..132 m): *Raja's Eye* Summit Multi-Dome Observatory & 4 Great Telescopes (CW solid double-shell domes!)
## 6. Smooth Ramp-Collided Spiral Stairways, Clean Carved Waterfall Spillways & 7 Aligned Helical Observation-Minarets.

const SkywatchInteriors := preload("res://skywatch/sw_interiors.gd")

var mat_lib: RefCounted = null
var celestial: RefCounted = null
var terrain: RefCounted = null
var interiors: RefCounted = null
var door_rig: Dictionary = {}

var placed_records: Array = []
var dynamic_fire_lights: Array = []
var interior_lights: Array = []
var sign_plaques: Array = []

# Exact walkable waypoints exposed for the automated CharacterBody3D Walk Audit!
var walk_audit_waypoints: Dictionary = {}

var stats: Dictionary = {
	"wings_and_halls": 0,
	"walkable_chambers": 0,
	"telescopes": 0,
	"minarets": 0,
	"skybridges": 0,
	"doors": 0,
	"lanterns": 0,
	"priests_and_scholars": 0,
}


func build_all(
	citadel_root: Node3D,
	minarets_root: Node3D,
	people_root: Node3D,
	placards_root: Node3D,
	p_mats: RefCounted,
	p_cel: RefCounted,
	p_ter: RefCounted,
	p_doors: Dictionary
) -> void:
	mat_lib = p_mats
	celestial = p_cel
	terrain = p_ter
	door_rig = p_doors
	interiors = SkywatchInteriors.new()
	interiors.setup(mat_lib)

	_build_forecourt_and_bridge(citadel_root, people_root, placards_root)
	_build_tier1_residences_and_piazza(citadel_root, people_root, placards_root)
	_build_tier2_library_and_sanctuary(citadel_root, people_root, placards_root)
	_build_tier3_grand_orrery_rotunda(citadel_root, people_root, placards_root)
	_build_tier4_summit_observatory_crown(citadel_root, people_root, placards_root)
	_build_clean_waterfall_spillways(citadel_root)
	_build_continuous_spire_stairways(citadel_root)
	_build_aligned_helical_minarets(minarets_root, people_root, placards_root)


func update_lighting(sun_alt_rad: float, clock_sec: float, lighting_mode: String) -> int:
	if lighting_mode == "off":
		for dl_v: Variant in dynamic_fire_lights:
			var dl: Dictionary = dl_v as Dictionary
			(dl["light"] as OmniLight3D).visible = false
		for il_v: Variant in interior_lights:
			var il: Dictionary = il_v as Dictionary
			(il["light"] as Light3D).visible = false
		return 0

	var night_k: float = clampf((0.20 - sun_alt_rad) / 0.32, 0.0, 1.0)
	if lighting_mode == "electrified" or lighting_mode == "traditional":
		night_k = maxf(night_k, 0.85)

	var active_cnt: int = 0
	for dl_v2: Variant in dynamic_fire_lights:
		var dl2: Dictionary = dl_v2 as Dictionary
		var lnode2: OmniLight3D = dl2["light"] as OmniLight3D
		var always_on: bool = bool(dl2.get("always_on", false))
		var k_use: float = maxf(night_k, 0.65) if always_on else night_k
		if k_use <= 0.02:
			lnode2.visible = false
		else:
			var ph: float = float(dl2["phase"])
			var flick: float = 0.90 + 0.08 * sin(clock_sec * 5.1 + ph) + 0.04 * cos(clock_sec * 11.7 + ph * 1.7)
			lnode2.visible = true
			lnode2.light_energy = float(dl2["base_energy"]) * k_use * flick
			active_cnt += 1

	for il_v2: Variant in interior_lights:
		var il2: Dictionary = il_v2 as Dictionary
		var inode2: Light3D = il2["light"] as Light3D
		inode2.visible = true
		inode2.light_energy = float(il2["base_energy"]) * lerpf(0.85, 1.15, night_k)
		active_cnt += 1

	return active_cnt


# ---------------------------------------------------------------------------
# Tier 0: Royal Processional Stream Bridge, Pilgrim Gate & Sacred Hearth Court
# ---------------------------------------------------------------------------
func _build_forecourt_and_bridge(root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var grp := _make_record_group(root, "sw_forecourt_plaza", "Pilgrim Forecourt & Sacred Hearth Plaza", "sw_forecourt", Vector3(0.0, 4.5, 78.0), 68.0, 56.0, 12.0, 0, true)

	# 1. Straight Royal Processional Masonry Bridge at x = 0.0, z = 110..154 m (spanning entire stream hollow smoothly!)
	var br_node := Node3D.new()
	br_node.name = "SpringStreamBridge"
	br_node.position = Vector3(0.0, 0.0, 132.0)
	root.add_child(br_node)
	_add_box(br_node, Vector3(0.0, 4.25, 0.0), Vector3(10.2, 0.6, 44.0), "floor_flagstone", true)
	# Smooth approach ramps: South (z = 154..166.5 -> y = 4.55 down to 2.75 Town bench) & North (z = 103.5..110 -> y = 4.46..4.55 Forecourt)
	_add_walk_ramp(br_node, Vector3(0.0, 2.75, 34.5), Vector3(0.0, 4.55, 21.8), 10.2, "floor_flagstone")
	_add_walk_ramp(br_node, Vector3(0.0, 4.46, -28.5), Vector3(0.0, 4.55, -21.8), 10.2, "floor_flagstone")
	_add_box(br_node, Vector3(-4.8, 5.1, 0.0), Vector3(0.6, 1.1, 44.0), "marble", true)
	_add_box(br_node, Vector3(4.8, 5.1, 0.0), Vector3(0.6, 1.1, 44.0), "marble", true)
	for zp: float in [-14.0, 0.0, 14.0]:
		_add_box(br_node, Vector3(-4.0, 1.8, zp), Vector3(1.6, 4.8, 2.8), "band_brick", true)
		_add_box(br_node, Vector3(4.0, 1.8, zp), Vector3(1.6, 4.8, 2.8), "band_brick", true)
		_spawn_lantern(br_node, Vector3(-4.8, 5.7, zp), false)
		_spawn_lantern(br_node, Vector3(4.8, 5.7, zp), false)

	# 2. Triumphal Priory Threshold Gate at z = +103.5 m (wide 9.6 m walkable central arch at the foot of the Mesa!)
	var gate := Node3D.new()
	gate.name = "PrioryThresholdGate"
	gate.position = Vector3(0.0, 4.5, 103.5)
	root.add_child(gate)
	_add_box(gate, Vector3(-7.4, 5.5, 0.0), Vector3(4.8, 11.0, 5.0), "band_brick", true)
	_add_box(gate, Vector3(7.4, 5.5, 0.0), Vector3(4.8, 11.0, 5.0), "band_brick", true)
	_add_box(gate, Vector3(0.0, 9.8, 0.0), Vector3(20.4, 2.6, 5.2), "brick_deep", true)
	_add_box(gate, Vector3(0.0, 11.3, 0.0), Vector3(21.4, 0.65, 5.8), "marble", true)
	_add_box(gate, Vector3(0.0, 8.3, 0.0), Vector3(10.0, 0.55, 5.0), "teal_frieze", false)
	_add_dome(gate, Vector3(-7.4, 11.6, 0.0), 2.1, 2.7, "domeGold")
	_add_dome(gate, Vector3(7.4, 11.6, 0.0), 2.1, 2.7, "domeGold")
	_spawn_sign_board(gate, "Sikai-Vachchu Gerēṭṭu Ṭempal.", Vector3(0.0, 9.2, 2.75), 0.0)
	_spawn_lantern(gate, Vector3(-4.8, 4.2, 2.6), true)
	_spawn_lantern(gate, Vector3(4.8, 4.2, 2.6), false)

	# 3. Paved Forecourt & Cosmo-Canyon Sacred Hearth Fire-Bowl at (0, 4.5, 91.0) right below the southern sandstone cliffs!
	var court := Node3D.new()
	court.name = "SacredHearthCourt"
	court.position = Vector3(0.0, 4.5, 91.0)
	root.add_child(court)
	_add_cyl(court, Vector3(0.0, 0.06, 0.0), 18.0, 18.5, 0.14, 24, "floor_flagstone", true)
	interiors.add_uv_disc(court, Vector3(0.0, 0.14, 0.0), 11.5, 36, "sunray_disc")
	_add_cyl(court, Vector3(0.0, 0.32, 0.0), 4.2, 4.6, 0.50, 8, "marble", true)
	_add_cyl(court, Vector3(0.0, 0.68, 0.0), 2.7, 3.1, 0.55, 8, "basalt_plinth", true)
	_add_cyl(court, Vector3(0.0, 1.04, 0.0), 2.0, 1.5, 0.42, 12, "brass_dark", false)
	_add_dome(court, Vector3(0.0, 1.12, 0.0), 1.35, 0.75, "ember_glow")
	_spawn_bonfire_particles_and_light(court, Vector3(0.0, 1.45, 0.0), 5.5, 42.0)

	for pi: int in range(6):
		var pang: float = TAU * float(pi) / 6.0 + 0.35
		var ppos := Vector3(cos(pang) * 6.4, 4.62, 91.0 + sin(pang) * 6.4)
		_spawn_priest_figure(people_root, ppos, atan2(-cos(pang), -sin(pang)), ["robe_crimson", "robe_saffron", "robe_indigo"][pi % 3], pi % 2 == 0)

	walk_audit_waypoints["forecourt"] = Vector3(9.0, 4.6, 91.0)
	var _keep := grp
	_spawn_placard(placards_root, "Pilgrim Forecourt & Sacred Hearth", "Mesa Foot Threshold (+3,822 m ASL)", Vector3(0.0, 16.0, 91.0))


# ---------------------------------------------------------------------------
# Mesa Crown (`y = +28.0 m`): Natural Red-Rock Mesa Campus + Walkable RESIDENCE HALLS!
# (ZERO constructed cake-stand discs — buildings & cloister courts rest directly on the broad natural Mesa!)
# ---------------------------------------------------------------------------
func _build_tier1_residences_and_piazza(root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var mesa_y: float = 28.0
	var grp := _make_record_group(root, "sw_mesa_cloisters", "Mesa Crown — Cloister Gardens & Residence Halls", "sw_mesa_campus", Vector3(0.0, mesa_y, 0.0), 130.0, 116.0, 11.0, 1, true)

	# South Canyon Stairhead Torana Arch at `(0, 28.0, 50.0)` welcoming pilgrims atop the Rock-Cut Canyon Stair!
	var torana := Node3D.new()
	torana.name = "MesaSouthTorana"
	torana.position = Vector3(0.0, 0.0, 50.0)
	grp.add_child(torana)
	_add_box(torana, Vector3(-4.4, 3.2, 0.0), Vector3(1.8, 6.4, 2.0), "band_brick", true)
	_add_box(torana, Vector3(4.4, 3.2, 0.0), Vector3(1.8, 6.4, 2.0), "band_brick", true)
	_add_box(torana, Vector3(0.0, 6.1, 0.0), Vector3(11.4, 1.1, 2.2), "marble", true)
	_add_box(torana, Vector3(0.0, 6.85, 0.0), Vector3(12.2, 0.42, 2.5), "teal_frieze", false)
	_spawn_lantern(torana, Vector3(-3.4, 3.0, 1.1), true)
	_spawn_lantern(torana, Vector3(3.4, 3.0, 1.1), false)

	# WEST MESA WING (`x = -40.5, y = +28.0, z = +8.0`): WALKABLE *SCHOLARS' RESIDENCE CLOISTER*!
	_build_walkable_residence_wing(
		root, people_root,
		"sw_scholars_residence",
		"Cloister of the Synodical Scholars (Kaunṭavan Hōḷ)",
		"Kaunṭavan Hōḷ.",
		Vector3(-40.5, mesa_y, 8.0),
		PI * 0.5, # Portal faces +X across a 14 m open Mesa courtyard toward the Tower!
		"domeTerracotta",
		true
	)
	_spawn_placard(placards_root, "Kaunṭavan Hōḷ — Scholars' Residence", "Walkable Dormitory & Study Cells", Vector3(-40.5, mesa_y + 13.5, 8.0))

	# EAST MESA WING (`x = +40.5, y = +28.0, z = +8.0`): WALKABLE *VISITOR & ENVOY GUESTHOUSE*!
	_build_walkable_residence_wing(
		root, people_root,
		"sw_visitor_residence",
		"Pilgrim & Envoy Residence Hall (Gesṭu-Van Hōḷ)",
		"Gesṭu-Van Hōḷ.",
		Vector3(40.5, mesa_y, 8.0),
		-PI * 0.5, # Portal faces -X across a 14 m open Mesa courtyard toward the Tower!
		"verdigris",
		false
	)
	_spawn_placard(placards_root, "Gesṭu-Van Hōḷ — Visitor Residence", "Walkable Guesthouse & Refectory", Vector3(40.5, mesa_y + 13.5, 8.0))

	walk_audit_waypoints["tier1_south"] = Vector3(0.0, mesa_y + 0.1, 46.5)
	walk_audit_waypoints["tier1_scholar_hall"] = Vector3(-40.5, mesa_y + 0.2, 8.0)

	# Walk-Up Apprentice Moon Refractor on the ESE Mesa Cliff Brow (`(51.5, 28.05, 22.0)`, facing Az 66° Giant & Moons!)
	_build_walkup_terrace_telescope(
		root,
		"tel_cinder_tier1",
		"Cinder-Splitter — Mesa Rim Apprentice Moon Refractor",
		Vector3(51.5, mesa_y + 0.04, 22.0),
		"visible_moons",
		66.0,
		26.0,
		3.6
	)

	# 2 Spinning Brass Wind-Astrolabes on the Southern Mesa Cliff Shoulders (`SE` & `SW`)
	_build_spinning_wind_astrolabe(grp, Vector3(26.0, 0.05, 44.0), PI * 0.18, 4.0)
	_build_spinning_wind_astrolabe(grp, Vector3(-26.0, 0.05, 44.0), -PI * 0.18, 5.0)


func _build_walkable_residence_wing(
	root: Node3D,
	people_root: Node3D,
	id_s: String,
	full_name: String,
	sign_title: String,
	pos: Vector3,
	portal_yaw: float,
	cupola_mat: String,
	is_scholar: bool
) -> void:
	var grp := _make_record_group(root, id_s, full_name, "sw_residence_hall", pos, 13.0, 19.0, 10.8, 1, true)
	grp.rotation.y = portal_yaw # Local +Z faces inward toward the central Piazza!

	var w: float = 18.4
	var d: float = 12.4
	var h1: float = 5.2
	var h2: float = 3.8
	var wt: float = 0.85

	# Solid stone foundation plinth anchored cleanly into the natural Mesa ground + Polished Floorboards!
	_add_box(grp, Vector3(0.0, -0.35, 0.0), Vector3(w + 0.9, 0.72, d + 0.9), "basalt_plinth", true)
	_add_box(grp, Vector3(0.0, 0.08, 0.0), Vector3(w, 0.2, d), "wood_floor" if is_scholar else "interior_paving", true)
	# Back (`-Z`), Left (`-X`), Right (`+X`) Walls (`h1 + h2 = 9.0 m` — side walls trimmed by `2*wt` for zero corner Z-fight!)
	_add_box(grp, Vector3(0.0, 4.5, -d * 0.5 + wt * 0.5), Vector3(w, h1 + h2, wt), "band_brick", true)
	_add_box(grp, Vector3(-w * 0.5 + wt * 0.5, 4.5, 0.0), Vector3(wt, h1 + h2, d - wt * 2.0), "band_brick", true)
	_add_box(grp, Vector3(w * 0.5 - wt * 0.5, 4.5, 0.0), Vector3(wt, h1 + h2, d - wt * 2.0), "band_brick", true)
	# Front (`+Z`) Arcaded Facade with Wide `4.2 m x 4.2 m` Walk-Through Entrance Portal!
	_add_box(grp, Vector3(-5.65, 4.5, d * 0.5 - wt * 0.5), Vector3(7.1, h1 + h2, wt), "band_brick", true)
	_add_box(grp, Vector3(5.65, 4.5, d * 0.5 - wt * 0.5), Vector3(7.1, h1 + h2, wt), "band_brick", true)
	_add_box(grp, Vector3(0.0, 6.7, d * 0.5 - wt * 0.5), Vector3(4.2, 4.6, wt - 0.02), "marble", true)
	_spawn_sign_board(grp, sign_title, Vector3(0.0, 4.95, d * 0.5 + 0.14), 0.0)
	interiors.add_room_shell_trim(grp, w, d, 8.85, wt, 4.2, 0.0, 5, false)

	# Upper Dormitory Gallery Windows & Timber Sills/Hoods overlooking the Piazza + Roof Cornice & Twin Cupolas!
	for sx: float in [-5.65, 5.65]:
		_add_box(grp, Vector3(sx, 2.4, d * 0.5 + 0.05), Vector3(3.9, 1.95, 0.08), "lit_window", false)
		_add_box(grp, Vector3(sx, 1.38, d * 0.5 + 0.12), Vector3(4.2, 0.12, 0.24), "marble", false)
		_add_box(grp, Vector3(sx, 6.8, d * 0.5 + 0.05), Vector3(4.0, 1.85, 0.08), "lit_window", false)
		_add_box(grp, Vector3(sx, 5.5, d * 0.5 + 0.60), Vector3(4.6, 0.25, 1.1), "timber_dark", false)
	_add_box(grp, Vector3(0.0, 2.5, -d * 0.5 - 0.05), Vector3(12.2, 2.1, 0.08), "lit_window", false)
	_add_box(grp, Vector3(0.0, 6.8, -d * 0.5 - 0.05), Vector3(12.2, 1.9, 0.08), "lit_window", false)

	# Solid Roof Slab + Marble Cornice + Twin Corner Cupolas (`domeTerracotta` / `verdigris`)
	_add_box(grp, Vector3(0.0, 9.15, 0.0), Vector3(w + 0.8, 0.55, d + 0.8), "marble", true)
	_add_dome(grp, Vector3(-5.8, 9.42, 0.0), 2.9, 2.7, cupola_mat)
	_add_dome(grp, Vector3(5.8, 9.42, 0.0), 2.9, 2.7, cupola_mat)

	# Longsong-Grade Articulated Interior: Banded-Brick Tudor Hearth, Canopy Beds, Rugs, Almirahs, Desks/Tables & Chandeliers!
	interiors.add_bordered_rug(grp, Vector3(0.0, 0.18, 0.4), 5.2, 7.6, 0.0, "rug_crimson" if is_scholar else "rug_saffron")
	interiors.build_banded_brick_hearth(grp, Vector3(0.0, 0.18, -d * 0.5 + wt + 0.30), 0.0, 8.6, dynamic_fire_lights)
	interiors.build_five_wick_brass_lamp(grp, Vector3(-1.35, 0.18, -4.4))
	interiors.build_five_wick_brass_lamp(grp, Vector3(1.35, 0.18, -4.4))

	for bx: float in [-6.8, -3.7, 3.7, 6.8]:
		interiors.build_canopy_bed(
			grp,
			Vector3(bx, 0.18, -3.6),
			0.0,
			"robe_indigo" if is_scholar else "robe_saffron",
			"silk_turquoise" if is_scholar else "silk_rose"
		)
	interiors.build_carved_jali_screen(grp, Vector3(-2.15, 0.18, -3.7), 0.12)
	interiors.build_carved_jali_screen(grp, Vector3(2.15, 0.18, -3.7), -0.12)
	interiors.build_teak_almirah(grp, Vector3(-7.95, 0.18, -0.6), PI * 0.5)
	interiors.build_teak_almirah(grp, Vector3(7.95, 0.18, -0.6), -PI * 0.5)

	if is_scholar:
		interiors.build_scholar_reading_table(grp, Vector3(-5.2, 0.18, 1.9), 0.0, 2.8, 1.25, 0)
		interiors.build_scholar_reading_table(grp, Vector3(5.2, 0.18, 1.9), 0.0, 2.8, 1.25, 1)
		interiors.build_palm_almanac_shelf(grp, Vector3(-8.0, 0.18, 3.8), PI * 0.5)
		interiors.build_takht_divan(grp, Vector3(7.4, 0.18, 3.6), -PI * 0.5)
	else:
		interiors.build_refectory_trestle_table(grp, Vector3(-5.1, 0.18, 1.8), 0.0, 3.6, 1.20)
		interiors.build_refectory_trestle_table(grp, Vector3(5.1, 0.18, 1.8), 0.0, 3.6, 1.20)
		interiors.build_water_jars_stand(grp, Vector3(-7.8, 0.18, 3.9), PI * 0.5)
		interiors.build_takht_divan(grp, Vector3(7.4, 0.18, 3.6), -PI * 0.5)

	interiors.build_brass_chandelier(grp, Vector3(-4.2, 8.55, 0.2), 2.45, 0.72, interior_lights, 1.75, true)
	interiors.build_brass_chandelier(grp, Vector3(4.2, 8.55, 0.2), 2.45, 0.72, interior_lights, 1.65, false)

	_spawn_priest_figure(people_root, pos + Basis(Vector3.UP, portal_yaw) * Vector3(-2.6, 0.18, -1.2), portal_yaw, "robe_indigo" if is_scholar else "robe_ivory", is_scholar)
	_spawn_priest_figure(people_root, pos + Basis(Vector3.UP, portal_yaw) * Vector3(2.8, 0.18, 0.8), portal_yaw + PI, "robe_saffron", false)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1


# ---------------------------------------------------------------------------
# Northern Mesa Quadrant (`y = +28.0 m`): GRAND EPHEMERIS LIBRARY (NW) & SANCTUARY OF THE SIX MOONS (NE)!
# (Solidly sited on the natural Red-Rock Mesa with ZERO cake-stand discs!)
# ---------------------------------------------------------------------------
func _build_tier2_library_and_sanctuary(root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var mesa_y: float = 28.0
	var grp := _make_record_group(root, "sw_mesa_sanctuary_court", "Mesa Crown — Library & Sanctuary Cloisters", "sw_mesa_north", Vector3(0.0, mesa_y, -24.0), 120.0, 64.0, 14.0, 2, true)

	# 4 Iconic Spinning Brass Wind-Astrolabes planted directly on natural sandstone Mesa rim overlooks!
	var wa_pts: Array = [
		[Vector3(56.0, 0.05, 24.0), PI * 0.35],
		[Vector3(46.0, 0.05, -18.0), PI * 0.72],
		[Vector3(-48.0, 0.05, -18.0), -PI * 0.72],
		[Vector3(-56.0, 0.05, 24.0), -PI * 0.35],
	]
	for wi: int in range(4):
		var wp_pair: Array = wa_pts[wi] as Array
		_build_spinning_wind_astrolabe(grp, wp_pair[0] as Vector3, float(wp_pair[1]), float(wi))

	# 1. NORTH-WEST MESA GROVE (`(-29.5, 28.0, -27.5)`): WALKABLE *GRAND EPHEMERIS LIBRARY & SCRIPTORIUM*!
	_build_grand_library_wing(root, people_root, Vector3(-29.5, mesa_y, -27.5), 0.68)
	_spawn_placard(placards_root, "Grand Ephemeris Library & Scriptorium", "Walkable Scroll Stacks & Star Globes", Vector3(-29.5, mesa_y + 13.5, -27.5))

	# 2. NORTH-EAST MESA BROW (`(+30.5, 28.0, -26.5)`, rotated 132° so SW portal faces Tower & ENE Altar Iwan faces Ringed Giant!):
	# WALKABLE *CEREMONIAL SANCTUARY OF THE SIX MOONS*!
	_build_ceremonial_sanctuary_wing(root, people_root, Vector3(30.5, mesa_y, -26.5), deg_to_rad(132.0))
	_spawn_placard(placards_root, "Sanctuary of the Six Moons", "Walkable Ceremonial Altar & Ritual Hall", Vector3(30.5, mesa_y + 15.0, -26.5))

	walk_audit_waypoints["tier2_north"] = Vector3(0.0, mesa_y + 0.15, -32.0)
	walk_audit_waypoints["tier2_library"] = Vector3(-29.5, mesa_y + 0.2, -27.5)
	walk_audit_waypoints["tier2_sanctuary"] = Vector3(30.5, mesa_y + 0.2, -26.5)
	walk_audit_waypoints["tier2_lunar_telescope"] = Vector3(42.0, mesa_y + 0.15, -14.0)

	# Walk-Up Lunar Synod Brass Refractor on the Eastern Mesa Rim (`(44.5, 28.04, -14.0)`, clear sightline to Giant & 6 Moons!)
	_build_walkup_terrace_telescope(
		root,
		"tel_lunar_tier2",
		"Lunar Synod — Six-Moons Brass Refractor (East Mesa Rim)",
		Vector3(44.5, mesa_y + 0.04, -14.0),
		"visible_moons",
		74.0,
		26.0,
		4.2
	)
	_spawn_placard(placards_root, "Lunar Synod Six-Moons Refractor", "Walk Up & Press E to Observe Moons", Vector3(44.5, mesa_y + 5.2, -14.0))


func _build_grand_library_wing(root: Node3D, people_root: Node3D, pos: Vector3, yaw_r: float) -> void:
	var grp := _make_record_group(root, "sw_ephemeris_library", "Gerēṭṭu Lōṅ-Kaunṭu Bukku-Hōḷ (Grand Ephemeris Library)", "sw_library", pos, 20.0, 12.6, 10.5, 2, true)
	grp.rotation.y = yaw_r

	var w: float = 19.6
	var d: float = 12.2
	var h: float = 8.0
	var wt: float = 0.9

	# Solid stone foundation plinth anchored into the Mesa + Warm Polished Timber Floorboards!
	_add_box(grp, Vector3(0.0, -0.35, 0.0), Vector3(w + 1.0, 0.72, d + 1.0), "basalt_plinth", true)
	_add_box(grp, Vector3(0.0, 0.08, 0.0), Vector3(w, 0.2, d), "wood_floor", true)
	# Back (`-Z` — true 1.92m world-UV `brick`, 0.24x0.08m courses!), Left (`-X`), Right (`+X`) Walls (side walls trimmed `d - 2*wt` — zero corner Z-fight!)
	_add_box(grp, Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), "brick", true)
	_add_box(grp, Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "brick", true)
	_add_box(grp, Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "brick", true)
	# Front (`+Z`) Triple-Portal Colonnade Facade with Teal Ceramic Frieze & Canonical Jamṭōkku Block-Seal Architrave!
	_add_box(grp, Vector3(-6.8, h * 0.5, d * 0.5 - wt * 0.5), Vector3(6.0, h, wt), "band_brick", true)
	_add_box(grp, Vector3(6.8, h * 0.5, d * 0.5 - wt * 0.5), Vector3(6.0, h, wt), "band_brick", true)
	_add_box(grp, Vector3(0.0, 6.2, d * 0.5 - wt * 0.5), Vector3(7.6, 3.6, wt - 0.02), "marble", true)
	_add_box(grp, Vector3(0.0, 7.2, d * 0.5 + 0.06), Vector3(w + 0.2, 0.65, 0.18), "teal_frieze", false)
	_spawn_sign_board(grp, "Gerēṭṭu Lōṅ-Kaunṭu Bukku-Hōḷ.", Vector3(0.0, 5.15, d * 0.5 + 0.16), 0.0)
	interiors.add_room_shell_trim(grp, w, d, h - 0.08, wt, 4.6, 0.0, 6, true)

	# Seamless World-Metre Articulated Marble Columns flanking the wide `4.6 m` open Library Entrance + Interior Nave!
	interiors.add_articulated_column(grp, Vector3(-2.65, 0.0, d * 0.5 + 0.22), 0.29, 4.45, "marble", true)
	interiors.add_articulated_column(grp, Vector3(2.65, 0.0, d * 0.5 + 0.22), 0.29, 4.45, "marble", true)
	interiors.add_articulated_column(grp, Vector3(-3.35, 0.18, -1.65), 0.26, 7.55, "marble", true)
	interiors.add_articulated_column(grp, Vector3(3.35, 0.18, -1.65), 0.26, 7.55, "marble", true)

	# Roof Cornice + Twin Slate & Gilded Reading Lantern Domes!
	_add_box(grp, Vector3(0.0, h + 0.28, 0.0), Vector3(w + 0.9, 0.56, d + 0.9), "marble", true)
	_add_dome(grp, Vector3(-5.2, h + 0.56, 0.0), 3.4, 3.0, "domeSlate")
	_add_dome(grp, Vector3(5.2, h + 0.56, 0.0), 3.4, 3.0, "domeGold")
	_add_box(grp, Vector3(-w * 0.5 - 0.06, 5.2, 0.0), Vector3(0.14, 2.8, 5.8), "stained_glass", false)
	_add_box(grp, Vector3(w * 0.5 + 0.06, 5.2, 0.0), Vector3(0.14, 2.8, 5.8), "stained_glass", false)

	# Full-Bordered Woven Longsong Carpets (`rug.*` UV 0..1) across Nave & Scholar Reading Bays!
	interiors.add_bordered_rug(grp, Vector3(0.0, 0.18, 0.8), 4.4, 8.2, 0.0, "rug_crimson")
	interiors.add_bordered_rug(grp, Vector3(-5.3, 0.18, 1.5), 4.2, 3.8, PI * 0.5, "rug_indigo")
	interiors.add_bordered_rug(grp, Vector3(5.3, 0.18, 1.5), 4.2, 3.8, PI * 0.5, "rug_indigo")

	# Two-Tier Longsong `books.*` Bookcase Gallery (10 Bookcases + 2 Rolling Ladders + Mezzanine Balustrade!)
	var z_back_bc: float = -d * 0.5 + wt + 0.34
	for bi: int in range(5):
		var sx: float = -7.0 + float(bi) * 3.5
		var has_lad: bool = (bi == 1 or bi == 3)
		interiors.build_longsong_bookcase(grp, Vector3(sx, 0.18, z_back_bc), 0.0, 3.25, 3.56, 0.56, has_lad, -0.22 if bi == 1 else 0.22, true)
		interiors.build_longsong_bookcase(grp, Vector3(sx, 4.02, z_back_bc), 0.0, 3.25, 3.52, 0.50, false, 0.0, false)

	# Carved Teak Mezzanine Gallery Deck & Turned-Spindle Balustrade (`y = 3.90 m`)
	var mez_z: float = -d * 0.5 + wt + 1.35
	_add_box(grp, Vector3(0.0, 3.90, mez_z), Vector3(w - wt * 2.0 - 0.12, 0.20, 1.55), "timber_warm", false)
	_add_box(grp, Vector3(0.0, 3.90, mez_z + 0.78), Vector3(w - wt * 2.0 - 0.12, 0.24, 0.08), "timber_dark", false)
	_add_box(grp, Vector3(0.0, 4.86, mez_z + 0.75), Vector3(w - wt * 2.0 - 0.12, 0.08, 0.11), "timber_teak", false)
	for spi: int in range(29):
		var spx: float = -8.4 + float(spi) * 0.60
		interiors._cyl(grp, Vector3(spx, 4.42, mez_z + 0.75), 0.022, 0.026, 0.84, 8, "timber_warm")

	# Side-Wall Bookcases, Palm-Leaf Almanac Racks & Day-Keeper's Three Interlocking Brass Count-Wheels!
	interiors.build_longsong_bookcase(grp, Vector3(-w * 0.5 + wt + 0.32, 0.18, -2.0), PI * 0.5, 3.1, 4.2, 0.54, false, 0.0, true)
	interiors.build_longsong_bookcase(grp, Vector3(w * 0.5 - wt - 0.32, 0.18, -2.0), -PI * 0.5, 3.1, 4.2, 0.54, false, 0.0, true)
	interiors.build_palm_almanac_shelf(grp, Vector3(-w * 0.5 + wt + 0.28, 0.18, 2.3), PI * 0.5)
	interiors.build_palm_almanac_shelf(grp, Vector3(w * 0.5 - wt - 0.28, 0.18, 2.3), -PI * 0.5)
	interiors.build_count_wheels_stand(grp, Vector3(0.0, 0.18, -3.15), 0.0)
	interiors.build_three_wheels_banner(grp, Vector3(-6.8, 4.6, d * 0.5 - wt - 0.05), PI, 0.92)
	interiors.build_three_wheels_banner(grp, Vector3(6.8, 4.6, d * 0.5 - wt - 0.05), PI, 0.92)

	# Two Articulated Scholar Reading & Scriptorium Tables (Turned Legs, Chairs, Mora Stools, Open Folios & Armillary Globes!)
	interiors.build_scholar_reading_table(grp, Vector3(-5.3, 0.18, 1.5), 0.0, 3.4, 1.40, 0)
	interiors.build_scholar_reading_table(grp, Vector3(5.3, 0.18, 1.5), 0.0, 3.4, 1.40, 1)

	# Warm Layered Lighting: 2 Suspended Multi-Wick Gilt-Bronze Chandeliers + 2 Standing 5-Wick Brass Diya Lamps!
	interiors.build_brass_chandelier(grp, Vector3(-4.2, 7.65, 0.2), 2.15, 0.78, interior_lights, 2.15, true)
	interiors.build_brass_chandelier(grp, Vector3(4.2, 7.65, 0.2), 2.15, 0.78, interior_lights, 2.05, false)
	interiors.build_five_wick_brass_lamp(grp, Vector3(-2.15, 0.18, 3.85))
	interiors.build_five_wick_brass_lamp(grp, Vector3(2.15, 0.18, 3.85))

	_spawn_priest_figure(people_root, pos + Basis(Vector3.UP, yaw_r) * Vector3(-1.85, 0.18, -1.35), yaw_r, "robe_crimson", true)
	_spawn_priest_figure(people_root, pos + Basis(Vector3.UP, yaw_r) * Vector3(1.95, 0.18, -0.75), yaw_r + PI * 0.5, "robe_ivory", true)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1


func _build_ceremonial_sanctuary_wing(root: Node3D, people_root: Node3D, pos: Vector3, yaw_r: float = 0.0) -> void:
	# Grand Gilded-Dome Ceremonial Sanctuary (`Siksu-Mūn Nyū-Faiyar Ṭempal`) sited on the NE Mesa Brow facing the Ringed Sovereign!
	var grp := _make_record_group(root, "sw_ceremonial_sanctuary", "Siksu-Mūn Nyū-Faiyar Ṭempal (Sanctuary of the Six Moons)", "sw_sanctuary", pos, 18.0, 14.0, 14.5, 2, true)
	grp.rotation.y = yaw_r

	var w: float = 17.6
	var d: float = 13.4
	var h: float = 7.8
	var wt: float = 1.0

	_add_box(grp, Vector3(0.0, -0.35, 0.0), Vector3(w + 1.0, 0.72, d + 1.0), "basalt_plinth", true)
	_add_box(grp, Vector3(0.0, 0.08, 0.0), Vector3(w, 0.2, d), "interior_paving", true)
	# Side Walls (`-X`, `+X` — trimmed `d - 2*wt` between front/back facades so corners NEVER Z-fight!)
	_add_box(grp, Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "marble", true)
	_add_box(grp, Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "marble", true)
	_add_box(grp, Vector3(-w * 0.5 - 0.05, 4.9, 0.0), Vector3(0.08, 3.2, 6.4), "stained_glass", false)
	_add_box(grp, Vector3(w * 0.5 + 0.05, 4.9, 0.0), Vector3(0.08, 3.2, 6.4), "stained_glass", false)

	# North (`-Z`, facing Terrace Piazza) Wide Walk-Through Ceremonial Portal (`5.4 m` clear!)
	_add_box(grp, Vector3(-5.9, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(5.8, h, wt), "band_brick", true)
	_add_box(grp, Vector3(5.9, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(5.8, h, wt), "band_brick", true)
	_add_box(grp, Vector3(0.0, 6.1, -d * 0.5 + wt * 0.5), Vector3(6.0, 3.4, wt - 0.02), "marble", true)
	_spawn_sign_board(grp, "Siksu-Mūn Nyū-Faiyar Ṭempal.", Vector3(0.0, 4.95, -d * 0.5 - 0.16), PI)

	# South (`+Z`, overlooking the Forecourt!) Monumental Open Colonnaded Iwan Loggia + Three-Wheels Banners!
	_add_box(grp, Vector3(-6.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.2, h, wt), "marble", true)
	_add_box(grp, Vector3(6.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.2, h, wt), "marble", true)
	_add_box(grp, Vector3(0.0, 6.5, d * 0.5 - wt * 0.5), Vector3(7.2, 2.6, wt - 0.02), "marble", true)
	_add_box(grp, Vector3(0.0, 1.0, d * 0.5 - 0.3), Vector3(7.4, 1.05, 0.45), "marble", true) # Safe overlook balustrade!
	_spawn_sign_board(grp, "Siksu-Mūn Nyū-Faiyar Ṭempal.", Vector3(0.0, 6.2, d * 0.5 + 0.16), 0.0)
	for cx: float in [-2.4, 2.4]:
		interiors.add_articulated_column(grp, Vector3(cx, 0.18, d * 0.5 - 0.3), 0.30, 5.0, "marble", true)
	interiors.build_three_wheels_banner(grp, Vector3(-6.2, 2.8, d * 0.5 + 0.16), 0.0, 1.35)
	interiors.build_three_wheels_banner(grp, Vector3(6.2, 2.8, d * 0.5 + 0.16), 0.0, 1.35)
	interiors.add_room_shell_trim(grp, w, d, h - 0.08, wt, 7.0, 5.4, 5, true)

	# Roof Cornice + Gleaming 6.0 m Gilded Jimjam Sanctuary Dome (`domeGold` + inner `dome_liner`)!
	_add_box(grp, Vector3(0.0, h + 0.3, 0.0), Vector3(w + 1.0, 0.6, d + 1.0), "marble", true)
	_add_cyl(grp, Vector3(0.0, h + 1.4, 0.0), 5.6, 5.8, 1.8, 16, "marble_warm", true)
	_add_dome(grp, Vector3(0.0, h + 2.3, 0.0), 5.5, 5.2, "domeGold")
	_add_cyl(grp, Vector3(0.0, h + 8.1, 0.0), 0.08, 0.22, 1.6, 8, "brass", false)

	# Longsong-Grade Sacred Interior: Mandala Medallion, Bordered Runner, Altar, New Fire Bowl, Gaddi Throne & Choir Stalls!
	interiors.add_uv_disc(grp, Vector3(0.0, 0.19, -0.4), 3.4, 32, "mandala_floor")
	interiors.add_bordered_rug(grp, Vector3(0.0, 0.18, -3.6), 3.8, 4.2, 0.0, "rug_crimson")
	_add_box(grp, Vector3(0.0, 0.32, 2.5), Vector3(5.6, 0.44, 3.0), "marble", true)
	_add_box(grp, Vector3(0.0, 0.62, 2.6), Vector3(4.2, 0.28, 2.1), "marble_warm", true)
	interiors.build_new_fire_bowl(grp, Vector3(0.0, 0.76, 2.6))
	interiors.build_gilded_gaddi(grp, Vector3(-5.8, 0.18, 2.6), PI * 0.5)
	interiors.build_count_wheels_stand(grp, Vector3(5.8, 0.18, 2.6), -PI * 0.5)
	interiors.build_three_wheels_banner(grp, Vector3(-5.6, 4.2, -d * 0.5 + wt + 0.06), 0.0, 1.05)
	interiors.build_three_wheels_banner(grp, Vector3(5.6, 4.2, -d * 0.5 + wt + 0.06), 0.0, 1.05)

	# Six-Moons Wrought-Brass Rood-Beam & Suspension Rods (NO floating orbs — physically hung from a carved rosewood & brass crossbeam!)
	_add_box(grp, Vector3(0.0, 4.18, 2.6), Vector3(5.8, 0.20, 0.24), "timber_dark", false)
	_add_box(grp, Vector3(0.0, 4.06, 2.6), Vector3(5.6, 0.05, 0.26), "brass", false)
	_add_cyl(grp, Vector3(-2.4, 2.15, 2.6), 0.11, 0.14, 3.95, 10, "timber_teak", false)
	_add_cyl(grp, Vector3(2.4, 2.15, 2.6), 0.11, 0.14, 3.95, 10, "timber_teak", false)
	for mi: int in range(6):
		var ma: float = lerpf(-1.05, 1.05, float(mi) / 5.0)
		var ox: float = sin(ma) * 2.05
		var oy: float = 2.45 + cos(ma) * 0.52
		var rod_len: float = 4.06 - (oy + 0.20)
		# Overhead brass ceiling rose + vertical wrought-brass suspension rod + top suspension ring!
		_add_cyl(grp, Vector3(ox, 4.03, 2.6), 0.065, 0.045, 0.06, 10, "brass", false)
		_add_cyl(grp, Vector3(ox, oy + 0.20 + rod_len * 0.5, 2.6), 0.018, 0.018, rod_len, 8, "brass", false)
		interiors._torus(grp, Vector3(ox, oy + 0.21, 2.6), 0.032, 0.048, "brass", Vector3(0.0, PI * 0.5, 0.0))
		var m_sph := SphereMesh.new()
		m_sph.radius = 0.19
		m_sph.height = 0.38
		var mmi := MeshInstance3D.new()
		mmi.mesh = m_sph
		mmi.position = Vector3(ox, oy, 2.6)
		mmi.material_override = mat_lib.get_mat("orrery_sun" if mi == 0 else "gilt_bronze")
		grp.add_child(mmi)

	# Articulated Carved Choir Stalls & Slanted Liturgy Lecterns + 4 Standing 5-Wick Brass Diya Lamps!
	interiors.build_choir_stall_and_lectern(grp, Vector3(-4.9, 0.18, -1.6), 0.0, 4.8)
	interiors.build_choir_stall_and_lectern(grp, Vector3(4.9, 0.18, -1.6), PI, 4.8)
	for lx_s: float in [-2.9, 2.9]:
		interiors.build_five_wick_brass_lamp(grp, Vector3(lx_s, 0.18, 1.4))
		interiors.build_five_wick_brass_lamp(grp, Vector3(lx_s, 0.18, -4.4))

	interiors.build_brass_chandelier(grp, Vector3(0.0, 7.55, -0.4), 2.05, 0.92, interior_lights, 2.65, true)

	var sanc_b := Basis(Vector3.UP, yaw_r)
	_spawn_priest_figure(people_root, pos + sanc_b * Vector3(-2.4, 0.18, 0.8), yaw_r - 0.4, "robe_crimson", true)
	_spawn_priest_figure(people_root, pos + sanc_b * Vector3(2.4, 0.18, 0.8), yaw_r + 0.4, "robe_crimson", true)
	_spawn_priest_figure(people_root, pos + sanc_b * Vector3(0.0, 0.18, -1.8), yaw_r, "robe_saffron", true)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1


func _build_spinning_wind_astrolabe(parent: Node3D, pos: Vector3, yaw_r: float, idx_f: float) -> void:
	var holder := Node3D.new()
	holder.name = "WindAstrolabe_%d" % int(idx_f)
	holder.position = pos
	holder.rotation.y = yaw_r
	parent.add_child(holder)

	_add_cyl(holder, Vector3(0.0, 1.1, 0.0), 0.80, 1.05, 2.2, 8, "band_brick", true)
	_add_cyl(holder, Vector3(0.0, 5.8, 0.0), 0.15, 0.22, 8.8, 8, "brass_dark", false)

	var vane_piv := Node3D.new()
	vane_piv.position = Vector3(0.0, 10.2, 0.0)
	holder.add_child(vane_piv)

	var wheel_a := Node3D.new()
	wheel_a.position = Vector3(0.0, 0.0, 0.42)
	vane_piv.add_child(wheel_a)
	var torus_a := TorusMesh.new()
	torus_a.inner_radius = 3.15
	torus_a.outer_radius = 3.42
	torus_a.rings = 20
	torus_a.ring_segments = 8
	var rmi_a := MeshInstance3D.new()
	rmi_a.mesh = torus_a
	rmi_a.rotation.x = PI * 0.5
	rmi_a.material_override = mat_lib.get_mat("brass")
	wheel_a.add_child(rmi_a)

	for bi: int in range(4):
		var ba: float = PI * 0.5 * float(bi)
		var b_node := Node3D.new()
		b_node.rotation.z = ba
		wheel_a.add_child(b_node)
		_add_box(b_node, Vector3(2.0, 0.0, 0.0), Vector3(3.9, 0.11, 0.11), "brass", false)
		var sail := _add_box(b_node, Vector3(2.3, 0.30, 0.0), Vector3(2.5, 0.50, 0.05), "robe_ivory", false)
		sail.rotation.x = 0.35

	var wheel_b := Node3D.new()
	vane_piv.add_child(wheel_b)
	var torus_b := TorusMesh.new()
	torus_b.inner_radius = 1.75
	torus_b.outer_radius = 1.95
	var rmi_b := MeshInstance3D.new()
	rmi_b.mesh = torus_b
	rmi_b.material_override = mat_lib.get_mat("brass")
	wheel_b.add_child(rmi_b)

	celestial.wind_astrolabes.append({
		"wheel_a": wheel_a,
		"wheel_b": wheel_b,
		"vane_pivot": vane_piv,
		"speed": 0.95 + idx_f * 0.12,
		"phase": idx_f * 1.15,
	})


# ---------------------------------------------------------------------------
# Central Tower Base (`y = +31.2 .. +52.8 m`): Walkable GRAND PLANETARIUM & LIVE ORRERY ROTUNDA!
# (Sits solidly on the Mesa's central rock crown; Meridian Roof-Gallery steps INWARD — ZERO cake-stand overhang!)
# ---------------------------------------------------------------------------
func _build_tier3_grand_orrery_rotunda(root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var base_y: float = 31.2
	var grp := _make_record_group(root, "sw_grand_orrery_rotunda", "Central Tower — Grand Planetarium & Mechanical Orrery Hall", "sw_orrery_rotunda", Vector3(0.0, base_y, 0.0), 46.0, 46.0, 22.5, 3, true)

	# Solid Battered Masonry Plinth anchored into the Mesa's central rock knoll (`R_bot = 23.8 -> R_top = 22.8 m`, `56`-gon exact seam match!)
	_add_cyl(grp, Vector3(0.0, -1.9, 0.0), 22.8, 23.8, 3.8, 56, "band_brick", true)
	_add_annulus_ring(grp, Vector3(0.0, -0.18, 0.0), 0.25, 23.00, 22.80, 0.45, 56, "interior_paving", true)
	interiors.add_uv_disc(grp, Vector3(0.0, 0.065, 0.0), 15.2, 40, "sunray_disc")

	var bays: int = 12
	var r_mid: float = 19.1
	var wall_thick: float = 2.6
	var bay_arc: float = TAU * r_mid / float(bays)

	for bi: int in range(bays):
		var ang: float = TAU * float(bi) / float(bays)
		var dir := Vector3(sin(ang), 0.0, cos(ang))
		var bay_node := Node3D.new()
		bay_node.name = "RotundaBay_%d" % bi
		bay_node.position = dir * r_mid
		bay_node.rotation.y = ang
		grp.add_child(bay_node)

		var is_portal: bool = (bi % 3 == 0)
		if is_portal:
			_add_box(bay_node, Vector3(-3.65, 4.6, 0.0), Vector3(3.30, 9.2, wall_thick), "band_brick", true)
			_add_box(bay_node, Vector3(3.65, 4.6, 0.0), Vector3(3.30, 9.2, wall_thick), "band_brick", true)
			_add_box(bay_node, Vector3(0.0, 6.9, 0.0), Vector3(4.0, 4.6, wall_thick - 0.02), "marble", true)
			# Carved Marble & Dark-Rosewood Rabbeted Portal Architrave sealing the `4.0 x 4.6 m` opening down to an exact `3.34 x 4.16 m` frame!
			var pz_f: float = 0.88
			for sx_j: float in [-1.0, 1.0]:
				_add_box(bay_node, Vector3(sx_j * 1.83, 2.30, pz_f), Vector3(0.34, 4.60, 0.56), "timber_dark", true)
				_add_box(bay_node, Vector3(sx_j * 1.94, 2.30, pz_f + 0.24), Vector3(0.18, 4.60, 0.16), "marble_warm", false)
			_add_box(bay_node, Vector3(0.0, 4.38, pz_f), Vector3(4.00, 0.44, 0.58), "timber_dark", true)
			_add_box(bay_node, Vector3(0.0, 4.18, pz_f + 0.02), Vector3(3.66, 0.08, 0.62), "brass", false)
			_add_box(bay_node, Vector3(0.0, 0.055, pz_f), Vector3(3.98, 0.05, 0.64), "marble_warm", false)
			if bi == 0:
				_spawn_sign_board(bay_node, "Gerēṭṭu Raunḍu Vanḍiraru Hōḷ.", Vector3(0.0, 5.2, wall_thick * 0.5 + 0.14), 0.0)
			# `3.38 x 4.20 m` rabbeted double doors overlap the `0.34 m` jambs & transom by `3 cm` — ZERO air/light gap!
			_register_portal_door(grp, "orrery_door_%d" % bi, "Grand Orrery Portal", dir * (r_mid + pz_f) + Vector3(0.0, 0.05, 0.0), ang, 3.38, 4.16)
		else:
			_add_box(bay_node, Vector3(0.0, 4.6, 0.0), Vector3(bay_arc + 0.4, 9.2, wall_thick), "band_brick", true)
			_build_scholar_bookcase_alcove(bay_node, Vector3(0.0, 0.0, -wall_thick * 0.5 - 0.55), bi)

		_add_box(bay_node, Vector3(0.0, 9.5, 0.0), Vector3(bay_arc + 0.8, 0.7, wall_thick + 0.8), "marble", true)
		_add_box(bay_node, Vector3(-bay_arc * 0.48, 14.8, 0.0), Vector3(1.5, 10.2, wall_thick), "brick_deep", true)
		var sg_pane := _add_box(bay_node, Vector3(0.0, 14.8, 0.0), Vector3(bay_arc - 1.3, 9.4, 0.18), "stained_glass", false)
		sg_pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(bay_node, Vector3(0.0, 20.6, 0.0), Vector3(bay_arc + 0.6, 1.5, wall_thick + 0.5), "marble", true)

	# Setback Meridian Roof-Gallery at `y = +52.8 m` (local `+21.50 m`): `56`-gon Annular ring (`R = 13.85 .. 20.60 m`) for watertight stair-landing seam!
	_add_annulus_ring(grp, Vector3(0.0, 21.50, 0.0), 13.85, 20.60, 20.40, 0.60, 56, "floor_flagstone", true)
	_add_parapet_ring_gated(grp, 21.82, 20.2, 28, 1.05, "marble", [-26.5 / 56.0 * TAU, 25.0 / 56.0 * TAU], 4.2)

	for py_i: int in range(4):
		var py_a: float = PI * 0.25 + PI * 0.5 * float(py_i)
		var py_dir := Vector3(sin(py_a), 0.0, cos(py_a))
		var pyl := Node3D.new()
		pyl.position = py_dir * 18.8 + Vector3(0.0, 21.8, 0.0)
		pyl.rotation.y = py_a
		grp.add_child(pyl)
		_add_box(pyl, Vector3(0.0, 2.0, 0.0), Vector3(1.8, 4.0, 1.8), "marble", true)
		_add_dome(pyl, Vector3(0.0, 4.15, 0.0), 0.72, 0.44, "ember_glow")
		_spawn_bonfire_particles_and_light(pyl, Vector3(0.0, 4.4, 0.0), 2.8, 28.0)

	# 3-Tier Pantheon Coffered Marble & Brass Cornice (`R = 10.32 .. 17.68 m`) + Unobstructed Star-Vault Dome (`R = 10.35 m < 10.55 m` turret inner radius!)
	_add_annulus_ring(grp, Vector3(0.0, 19.92, 0.0), 14.80, 17.68, 17.68, 0.78, 28, "marble", false)
	_add_annulus_ring(grp, Vector3(0.0, 20.52, 0.0), 12.35, 15.05, 15.05, 0.64, 28, "marble_warm", false)
	_add_annulus_ring(grp, Vector3(0.0, 21.02, 0.0), 10.32, 12.60, 12.60, 0.56, 28, "marble", false)
	_add_annulus_ring(grp, Vector3(0.0, 21.24, 0.0), 10.22, 10.52, 10.52, 0.22, 28, "brass", false)
	var sv_mesh: ArrayMesh = _build_hemisphere_mesh(10.36, 5.8, 32, 14, true)
	var sv_mi := MeshInstance3D.new()
	sv_mi.name = "StarVaultInnerCeiling"
	sv_mi.mesh = sv_mesh
	sv_mi.position = Vector3(0.0, 21.22, 0.0)
	sv_mi.material_override = mat_lib.get_mat("star_vault")
	grp.add_child(sv_mi)

	_build_live_mechanical_orrery(grp, Vector3(0.0, 0.05, 0.0))

	for li: int in range(4):
		var la: float = PI * 0.25 + PI * 0.5 * float(li)
		# Star-Vault ceiling at `r = 8.85 m` is at `y = 21.22 + 5.8 * sqrt(1 - (8.85/10.36)^2) = 24.23 m` — hang chains ALL THE WAY from the ceiling!
		interiors.build_brass_chandelier(grp, Vector3(sin(la) * 8.85, 24.22, cos(la) * 8.85), 14.70, 0.96, interior_lights, 1.85, false)

	for pri: int in range(8):
		var pa: float = TAU * float(pri) / 8.0 + 0.18
		var rad_p: float = 7.4 if pri % 2 == 0 else 13.8
		_spawn_priest_figure(people_root, Vector3(sin(pa) * rad_p, base_y + 0.1, cos(pa) * rad_p), atan2(-sin(pa), -cos(pa)), ["robe_crimson", "robe_indigo", "robe_saffron", "robe_ivory"][pri % 4], true)

	walk_audit_waypoints["tier3_orrery_south"] = Vector3(0.0, base_y + 0.15, 21.8)
	walk_audit_waypoints["tier3_orrery_inside"] = Vector3(0.0, base_y + 0.15, 11.0)
	walk_audit_waypoints["tier3_meridian"] = Vector3(0.0, 53.05, 17.6)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1
	_spawn_placard(placards_root, "Grand Planetarium & Live Orrery Rotunda", "Walkable Astrological Heart", Vector3(0.0, base_y + 24.5, 21.0))


func _build_scholar_bookcase_alcove(bay_node: Node3D, local_pos: Vector3, seed_idx: int) -> void:
	# Longsong-grade Orrery Rotunda scholar bay: `books.*` bookcase facing `-Z` (inward toward Orrery),
	# bordered rug, inlaid Marble Sunray Chart Table, carved armchairs, Three-Wheels banner & 5-wick brass lamp!
	var alc := Node3D.new()
	alc.position = local_pos
	bay_node.add_child(alc)
	interiors.build_longsong_bookcase(alc, Vector3(0.0, 0.06, 0.18), PI, 4.6, 4.35, 0.56, seed_idx % 4 == 1, 0.22, true)
	interiors.add_bordered_rug(alc, Vector3(0.0, 0.06, -1.65), 3.4, 2.3, 0.0, "rug_crimson" if seed_idx % 2 == 0 else "rug_saffron")
	interiors.build_sunray_table(alc, Vector3(0.0, 0.06, -1.75))
	interiors.build_scholar_chair(alc, Vector3(-0.98, 0.06, -1.75), PI * 0.5, "robe_crimson" if seed_idx % 2 == 0 else "robe_indigo")
	interiors.build_scholar_chair(alc, Vector3(0.98, 0.06, -1.75), -PI * 0.5, "robe_crimson" if seed_idx % 2 == 0 else "robe_indigo")
	interiors.build_five_wick_brass_lamp(alc, Vector3(2.05, 0.06, -0.75))
	if seed_idx % 2 == 1:
		interiors.build_three_wheels_banner(alc, Vector3(-2.75, 4.5, 0.42), PI, 1.15)


func _build_live_mechanical_orrery(rotunda_grp: Node3D, pos: Vector3) -> void:
	var root_o := Node3D.new()
	root_o.name = "GrandKratorOrrery"
	root_o.position = pos
	rotunda_grp.add_child(root_o)

	_add_cyl(root_o, Vector3(0.0, 0.22, 0.0), 6.2, 6.5, 0.44, 24, "marble", true)
	_add_cyl(root_o, Vector3(0.0, 0.62, 0.0), 4.9, 5.2, 0.40, 24, "marble_warm", true)
	_add_cyl(root_o, Vector3(0.0, 1.02, 0.0), 3.6, 3.9, 0.42, 24, "basalt_plinth", true)
	_add_cyl(root_o, Vector3(0.0, 2.6, 0.0), 0.72, 1.15, 3.2, 12, "brass_dark", true)
	for rail_i: int in range(12):
		var ra: float = TAU * float(rail_i) / 12.0
		_add_cyl(root_o, Vector3(sin(ra) * 5.6, 0.92, cos(ra) * 5.6), 0.10, 0.12, 1.0, 8, "brass", false)

	var center := Vector3(0.0, 6.4, 0.0)
	var outer_ring := Node3D.new()
	outer_ring.position = center
	root_o.add_child(outer_ring)
	var t_out := TorusMesh.new()
	t_out.inner_radius = 4.42
	t_out.outer_radius = 4.68
	var mi_out := MeshInstance3D.new()
	mi_out.mesh = t_out
	mi_out.rotation.x = PI * 0.5
	mi_out.material_override = mat_lib.get_mat("brass_dark")
	outer_ring.add_child(mi_out)

	var eq_ring := Node3D.new()
	eq_ring.position = center
	root_o.add_child(eq_ring)
	var t_eq := TorusMesh.new()
	t_eq.inner_radius = 3.92
	t_eq.outer_radius = 4.16
	var mi_eq := MeshInstance3D.new()
	mi_eq.mesh = t_eq
	mi_eq.material_override = mat_lib.get_mat("brass")
	eq_ring.add_child(mi_eq)

	var sun_orb := Node3D.new()
	sun_orb.position = center
	root_o.add_child(sun_orb)
	var sun_sph := SphereMesh.new()
	sun_sph.radius = 0.92
	sun_sph.height = 1.84
	var sun_mi := MeshInstance3D.new()
	sun_mi.mesh = sun_sph
	sun_mi.material_override = mat_lib.get_mat("orrery_sun")
	sun_orb.add_child(sun_mi)

	var sun_light := OmniLight3D.new()
	sun_light.position = center
	sun_light.light_color = Color(1.0, 0.78, 0.36)
	sun_light.omni_range = 26.0
	sun_light.light_energy = 3.4
	sun_light.shadow_enabled = true
	root_o.add_child(sun_light)
	interior_lights.append({"light": sun_light, "base_energy": 3.4})

	var giant_arm := Node3D.new()
	giant_arm.position = center
	root_o.add_child(giant_arm)
	_add_box(giant_arm, Vector3(1.55, -0.45, 0.0), Vector3(3.1, 0.10, 0.10), "brass", false)

	var giant_sys := Node3D.new()
	giant_sys.position = Vector3(2.95, 0.15, 0.0)
	giant_arm.add_child(giant_sys)

	var giant_body := Node3D.new()
	giant_sys.add_child(giant_body)
	var g_sph := SphereMesh.new()
	g_sph.radius = 0.56
	g_sph.height = 1.12
	var g_mi := MeshInstance3D.new()
	g_mi.mesh = g_sph
	g_mi.material_override = mat_lib.get_mat("orrery_giant")
	giant_body.add_child(g_mi)
	var g_ring := TorusMesh.new()
	g_ring.inner_radius = 0.74
	g_ring.outer_radius = 1.16
	var gr_mi := MeshInstance3D.new()
	gr_mi.mesh = g_ring
	gr_mi.scale = Vector3(1.0, 0.12, 1.0)
	gr_mi.rotation.z = 0.24
	gr_mi.material_override = mat_lib.get_mat("brass")
	giant_body.add_child(gr_mi)

	var krator_arm := Node3D.new()
	giant_sys.add_child(krator_arm)
	_add_box(krator_arm, Vector3(1.42, 0.0, 0.0), Vector3(0.55, 0.04, 0.04), "brass", false)
	var k_sph := SphereMesh.new()
	k_sph.radius = 0.16
	k_sph.height = 0.32
	var k_mi := MeshInstance3D.new()
	k_mi.mesh = k_sph
	k_mi.position = Vector3(1.52, 0.0, 0.0)
	k_mi.material_override = mat_lib.get_mat("verdigris")
	krator_arm.add_child(k_mi)

	var moon_pivots: Array = []
	var moon_radii: Array = [1.28, 1.44, 1.66, 0.92, 1.08, 1.82]
	var moon_mats: Array = ["marble", "domeTerracotta", "domeSlate", "brass", "marble_warm", "brick_ochre"]
	for m_i: int in range(6):
		var mp := Node3D.new()
		giant_sys.add_child(mp)
		var mr: float = float(moon_radii[m_i])
		var ms := SphereMesh.new()
		ms.radius = 0.085 + float(m_i % 3) * 0.025
		ms.height = ms.radius * 2.0
		var mmi := MeshInstance3D.new()
		mmi.mesh = ms
		mmi.position = Vector3(mr, 0.05 * float((m_i % 2) * 2 - 1), 0.0)
		mmi.material_override = mat_lib.get_mat(str(moon_mats[m_i]))
		mp.add_child(mmi)
		moon_pivots.append(mp)

	celestial.orrery_rig = {
		"root": root_o,
		"sun_orb": sun_orb,
		"outer_ring": outer_ring,
		"eq_ring": eq_ring,
		"giant_arm": giant_arm,
		"giant_body": giant_body,
		"krator_arm": krator_arm,
		"moon_pivots": moon_pivots,
	}


# ---------------------------------------------------------------------------
# Upper Observatory Drum, Tambour & Grand Ribbed Dome (`y = +52.8 .. +96.2 m`)!
# (Summit Catwalk sits FLUSH atop the `R = 14.35 m` brick drum; a 5.0 m Banded-Brick & Brass
#  Tambour raises the `R = 11.85 m` Ribbed Raja's Eye Dome boldly into view from every angle!)
# ---------------------------------------------------------------------------
func _build_tier4_summit_observatory_crown(root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var base_y: float = 52.8
	var grp := _make_record_group(root, "sw_summit_observatory", "Raja's Eye — Summit Observatory Tower & Great Telescopes", "sw_summit_crown", Vector3(0.0, base_y, 0.0), 34.0, 34.0, 46.0, 4, true)

	# Tapering Fluted Brick Drum (`R_bot = 14.95 m -> R_top = 14.35 m`, solid `BoxShape3D` ring collision + hollow `R_in = 13.85 m`!)
	var drum_h_t4: float = 22.4
	var drum_r_bot: float = 14.95
	var drum_r_top: float = 14.35
	var drum_batter_x: float = -atan2(drum_r_bot - drum_r_top, drum_h_t4)
	_add_annulus_ring(grp, Vector3(0.0, 11.2, 0.0), 13.85, drum_r_top, drum_r_bot, drum_h_t4, 56, "brick", true)
	_add_cyl(grp, Vector3(0.0, 22.8, 0.0), 14.48, 14.38, 1.5, 28, "teal_frieze", true)
	_add_cyl(grp, Vector3(0.0, 23.68, 0.0), 14.62, 14.48, 0.48, 28, "marble", true)
	for pi: int in range(12):
		var ang: float = TAU * float(pi) / 12.0
		var dir := Vector3(sin(ang), 0.0, cos(ang))
		# Battered solid deep-brick pilasters leaning at exact `drum_batter_x` so they stand 18 cm proud uniformly from y=0 to y=21.2!
		var r_pil_mid: float = lerpf(drum_r_bot, drum_r_top, 10.6 / drum_h_t4)
		var bp := _add_box(grp, dir * (r_pil_mid - 0.06) + Vector3(0.0, 10.6, 0.0), Vector3(1.55, 21.2, 0.48), "brick_deep", true)
		bp.rotation = Vector3(drum_batter_x, ang, 0.0)
		var ma: float = ang + PI / 12.0
		var mdir := Vector3(sin(ma), 0.0, cos(ma))
		var st_a_hi: float = 25.0 / 56.0 * TAU
		var st_a_lo: float = 2.0 / 56.0 * TAU
		for w_spec: Array in [[6.4, 2.10, 4.30], [14.8, 2.00, 4.10]]:
			var wy_d: float = float(w_spec[0])
			var ww_d: float = float(w_spec[1])
			var wh_d: float = float(w_spec[2])
			var blocked_by_stair: bool = false
			if ma + 0.10 >= st_a_lo and ma - 0.10 <= st_a_hi:
				var ca0: float = clampf(ma - 0.10, st_a_lo, st_a_hi)
				var ca1: float = clampf(ma + 0.10, st_a_lo, st_a_hi)
				var ys0: float = lerpf(0.20, 24.325, (st_a_hi - ca1) / (st_a_hi - st_a_lo))
				var ys1: float = lerpf(0.20, 24.325, (st_a_hi - ca0) / (st_a_hi - st_a_lo))
				if wy_d + wh_d * 0.5 + 0.30 > ys0 - 2.15 and wy_d - wh_d * 0.5 - 0.30 < ys1 + 1.45:
					blocked_by_stair = true
			if not blocked_by_stair:
				_add_battered_drum_window(grp, ma, wy_d, ww_d, wh_d, lerpf(drum_r_bot, drum_r_top, wy_d / drum_h_t4), drum_batter_x)
		var ocu := _add_cyl(grp, mdir * 14.52 + Vector3(0.0, 22.8, 0.0), 0.52, 0.52, 0.35, 12, "brass", false)
		ocu.rotation.x = PI * 0.5
		ocu.rotation.y = ma

	# Flush Summit Catwalk at `y = +77.125 m` (local `+24.0 m`, `h = 0.65` -> top `24.325 m`; `56`-gon exact seam match with `Flight 3` landing!)
	_add_annulus_ring(grp, Vector3(0.0, 24.0, 0.0), 0.25, 14.72, 14.40, 0.65, 56, "floor_flagstone", true)
	_add_parapet_ring_gated(grp, 24.325, 14.42, 28, 1.02, "iron_rail", [0.0], 4.2)

	# Walkable Interior Floor of the *Raja's Eye* Summit Observatory Dome Chamber (`R = 10.95 m`, raised `+3.5 cm` to `24.36 m` — zero Z-fight!)
	_add_cyl(grp, Vector3(0.0, 24.345, 0.0), 10.95, 10.95, 0.03, 28, "wood_floor", true)
	interiors.add_uv_disc(grp, Vector3(0.0, 24.375, 0.0), 6.2, 32, "sunray_disc")

	# 16-Bay Segmented Cylindrical Tambour (`R_mid = 11.45 m`, `wall_thick = 0.78 m` -> `R_in = 11.06 m .. R_out = 11.84 m`, `y_local = 24.325 .. 27.95 m`)
	# with CLEAR SIGNED OPERABLE DOUBLE DOORS at Bay 0 (South, facing top of Summit Stairway!) & Bay 8 (North)!
	var tamb_bays: int = 16
	var tamb_rmid: float = 11.45
	var tamb_wt: float = 0.78
	var tamb_h: float = 3.55
	var tamb_arc: float = TAU * tamb_rmid / float(tamb_bays)
	for ti_r: int in range(tamb_bays):
		var ta: float = TAU * float(ti_r) / float(tamb_bays)
		var tdir := Vector3(sin(ta), 0.0, cos(ta))
		var tbay := Node3D.new()
		tbay.position = tdir * tamb_rmid + Vector3(0.0, 24.325, 0.0)
		tbay.rotation.y = ta
		grp.add_child(tbay)

		var is_tamb_door: bool = (ti_r == 0 or ti_r == 8)
		if is_tamb_door:
			# Left & right piers leaving `2.08 m` opening, narrowed by carved rosewood jambs (`±0.98 m, w = 0.18`) to `1.80 m x 2.76 m`!
			_add_box(tbay, Vector3(-1.68, tamb_h * 0.5, 0.0), Vector3(1.32, tamb_h, tamb_wt), "band_brick", true)
			_add_box(tbay, Vector3(1.68, tamb_h * 0.5, 0.0), Vector3(1.32, tamb_h, tamb_wt), "band_brick", true)
			_add_box(tbay, Vector3(0.0, 3.22, 0.0), Vector3(2.12, 0.68, tamb_wt - 0.02), "marble", true)
			for sx_td: float in [-1.0, 1.0]:
				_add_box(tbay, Vector3(sx_td * 0.98, 1.44, 0.14), Vector3(0.18, 2.88, 0.36), "timber_dark", true)
				_add_box(tbay, Vector3(sx_td * 1.06, 1.44, 0.32), Vector3(0.12, 2.92, 0.12), "marble_warm", false)
			_add_box(tbay, Vector3(0.0, 2.86, 0.14), Vector3(2.14, 0.20, 0.38), "timber_dark", true)
			_add_box(tbay, Vector3(0.0, 2.74, 0.16), Vector3(1.94, 0.06, 0.42), "brass", false)
			_add_box(tbay, Vector3(0.0, 0.025, 0.14), Vector3(2.10, 0.05, 0.44), "marble_warm", false)
			if ti_r == 0:
				_spawn_sign_board(tbay, "Raja-Ai Greṭṭu Observaru.", Vector3(0.0, 3.32, tamb_wt * 0.5 + 0.14), 0.0)
				_spawn_lantern(tbay, Vector3(-1.35, 2.15, tamb_wt * 0.5 + 0.18), true)
				_spawn_lantern(tbay, Vector3(1.35, 2.15, tamb_wt * 0.5 + 0.18), false)
			_register_portal_door(grp, "summit_dome_door_%d" % ti_r, "Raja's Eye Summit Observatory Portal", tdir * (tamb_rmid + 0.14) + Vector3(0.0, 24.35, 0.0), ta, 1.84, 2.74, "glazed")
		else:
			_add_box(tbay, Vector3(0.0, tamb_h * 0.5, 0.0), Vector3(tamb_arc + 0.16, tamb_h, tamb_wt), "band_brick", true)
			var twin := _add_box(tbay, Vector3(0.0, 1.98, tamb_wt * 0.5 + 0.04), Vector3(1.22, 1.58, 0.06), "lit_window", false)
			var _k_tw := twin
			_add_box(tbay, Vector3(0.0, 1.15, tamb_wt * 0.5 + 0.10), Vector3(1.42, 0.12, 0.22), "brass", false)
			# Interior teak wainscoting inside the walkable dome chamber
			_add_box(tbay, Vector3(0.0, 0.62, -tamb_wt * 0.5 - 0.045), Vector3(tamb_arc - 0.12, 1.15, 0.07), "timber_teak", false)

		var tpil := _add_box(tbay, Vector3(-tamb_arc * 0.5, tamb_h * 0.5, tamb_wt * 0.5 + 0.08), Vector3(0.50, tamb_h - 0.06, 0.20), "marble", true)
		var _k_tp := tpil

	# Annular Upper Tambour Marble Cornice + Heavy Machined Brass Azimuth Roller Track Ring (100% OPEN in the middle!)
	_add_annulus_ring(grp, Vector3(0.0, 28.02, 0.0), 11.02, 12.04, 11.82, 0.36, 28, "marble", true)
	_add_annulus_ring(grp, Vector3(0.0, 28.32, 0.0), 11.06, 12.08, 12.08, 0.30, 28, "brass", false)
	for ri_w: int in range(24):
		var rwa: float = TAU * float(ri_w) / 24.0
		var rwdir := Vector3(sin(rwa), 0.0, cos(rwa))
		var bogie := _add_cyl(grp, rwdir * 12.06 + Vector3(0.0, 28.32, 0.0), 0.18, 0.18, 0.24, 10, "brass_dark", false)
		bogie.rotation.z = PI * 0.5
		bogie.rotation.y = rwa

	var dome_piv := Node3D.new()
	dome_piv.name = "RajasEyeDomePivot"
	dome_piv.position = Vector3(0.0, 28.45, 0.0)
	grp.add_child(dome_piv)

	# Annular Rotating Upper Copper Tambour Skirt + Moulded Brass Dome Spring-Ring (`dome springs at y_local = 29.60 m` — 100% OPEN overhead!)
	_add_annulus_ring(dome_piv, Vector3(0.0, 0.55, 0.0), 11.12, 11.84, 11.88, 1.10, 28, "verdigris", false)
	_add_annulus_ring(dome_piv, Vector3(0.0, 1.15, 0.0), 11.12, 12.04, 11.90, 0.32, 28, "brass", false)

	var dome_shell_root := Node3D.new()
	dome_shell_root.name = "RajasEyeDomeShell"
	dome_shell_root.position = Vector3(0.0, 1.15, 0.0)
	dome_piv.add_child(dome_shell_root)

	# Grand Double-Walled Ribbed Slotted Observatory Dome (`rad = 11.85 m`, `h = 13.8 m` -> apex `+96.5 m`!)
	_build_slotted_observatory_dome(dome_shell_root, 11.85, 13.8, "verdigris", "brass")

	# Monumental Central Stepped Marble & Cast-Brass Equatorial Telescope Pier rising from the walkable Dome Floor (`24.36 m`) up to `barrel_piv` (`34.85 m`)!
	_add_cyl(grp, Vector3(0.0, 24.62, 0.0), 2.55, 2.85, 0.52, 20, "marble", true)
	_add_cyl(grp, Vector3(0.0, 25.12, 0.0), 1.95, 2.25, 0.50, 20, "basalt_plinth", true)
	_add_cyl(grp, Vector3(0.0, 29.55, 0.0), 0.92, 1.48, 8.40, 16, "brass_dark", true)
	interiors._torus(grp, Vector3(0.0, 28.20, 0.0), 1.18, 1.32, "brass")
	interiors._torus(grp, Vector3(0.0, 31.80, 0.0), 1.02, 1.15, "gilt_bronze")
	# Rotating Equatorial Yoke inside `dome_piv` supporting `barrel_piv`!
	for sx_y: float in [-1.0, 1.0]:
		var yoke_arm := _add_box(dome_piv, Vector3(sx_y * 1.15, 5.65, 0.0), Vector3(0.28, 1.85, 0.55), "brass", false)
		var _k_ya := yoke_arm
	_add_cyl(dome_piv, Vector3(0.0, 4.85, 0.0), 1.35, 1.10, 0.36, 16, "gilt_bronze", false)

	var barrel_piv := Node3D.new()
	barrel_piv.name = "RajasEyeBarrelPivot"
	barrel_piv.position = Vector3(0.0, 6.4, 0.0)
	dome_piv.add_child(barrel_piv)

	var tube := _add_cyl(barrel_piv, Vector3(0.0, 0.0, -8.2), 1.68, 1.26, 21.6, 20, "copper_tube", false)
	tube.rotation.x = PI * 0.5
	for bz: float in [1.8, -2.2, -6.8, -11.5, -16.0, -18.8]:
		var band := _add_cyl(barrel_piv, Vector3(0.0, 0.0, bz), 1.78, 1.78, 0.42, 20, "brass", false)
		band.rotation.x = PI * 0.5
	var hood := _add_cyl(barrel_piv, Vector3(0.0, 0.0, -19.8), 2.10, 1.70, 2.6, 20, "verdigris", false)
	hood.rotation.x = PI * 0.5
	var hood_rim := _add_cyl(barrel_piv, Vector3(0.0, 0.0, -21.1), 2.18, 2.14, 0.38, 20, "brass", false)
	hood_rim.rotation.x = PI * 0.5
	var obj_lens := _add_cyl(barrel_piv, Vector3(0.0, 0.0, -19.0), 1.62, 1.62, 0.14, 20, "lens_glass", false)
	obj_lens.rotation.x = PI * 0.5
	var finder := _add_cyl(barrel_piv, Vector3(1.88, 0.86, -8.8), 0.34, 0.28, 12.2, 12, "brass", false)
	finder.rotation.x = PI * 0.5

	var ep_main := Node3D.new()
	ep_main.name = "Eyepiece_RajasEye"
	ep_main.position = Vector3(0.0, 0.0, -21.6)
	barrel_piv.add_child(ep_main)

	# Walk-Up *Raja's Eye* Coudé Observer Eyepiece Console RIGHT INSIDE THE DOME CHAMBER (`(0, 24.36, 3.85)`)!
	var coude := Node3D.new()
	coude.name = "RajasEyeCoudeConsole"
	coude.position = Vector3(0.0, 24.36, 3.85)
	grp.add_child(coude)
	_add_cyl(coude, Vector3(0.0, 0.52, 0.0), 0.28, 0.38, 1.04, 12, "marble", true)
	_add_cyl(coude, Vector3(0.0, 1.22, 0.0), 0.10, 0.15, 0.42, 12, "brass", false)
	var coude_oc := _add_cyl(coude, Vector3(0.0, 1.48, 0.20), 0.085, 0.065, 0.52, 12, "copper_tube", false)
	coude_oc.rotation.x = -0.62
	# Angled copper Coudé optical relay pipe connecting the central Equatorial Pier down to the observer's ocular!
	var relay_pipe := _add_cyl(coude, Vector3(0.0, 2.75, -1.35), 0.11, 0.11, 3.4, 12, "copper_tube", false)
	relay_pipe.rotation.x = 0.72
	interiors._torus(coude, Vector3(0.26, 1.26, 0.0), 0.16, 0.19, "gilt_bronze", Vector3(0.0, PI * 0.5, 0.0))
	interiors.build_cane_mora(grp, Vector3(0.0, 24.36, 4.65))

	# Longsong-Grade Observatory Chamber Furnishings (Ephemeris Bookcases, Star-Atlas Tables, Brass Diya Lamps & Wall-Davit Chained Chandeliers!)
	for sgn_f: float in [-1.0, 1.0]:
		interiors.build_longsong_bookcase(grp, Vector3(sgn_f * 9.8, 24.36, -1.8), -sgn_f * PI * 0.5, 3.1, 3.3, 0.52, false, 0.0, true)
		interiors.build_scholar_reading_table(grp, Vector3(sgn_f * 6.2, 24.36, 1.6), 0.0, 2.6, 1.2, 0 if sgn_f < 0.0 else 1)
		interiors.build_five_wick_brass_lamp(grp, Vector3(sgn_f * 3.2, 24.36, 3.6))
		interiors.build_five_wick_brass_lamp(grp, Vector3(sgn_f * 3.2, 24.36, -4.2))
		# Stationary wrought-brass davit bracket anchored to the masonry tambour wall (`r = 11.08 m -> 9.20 m`) supporting a chained brass chandelier!
		var dav_a: float = sgn_f * PI * 0.36
		var dav_dir := Vector3(sin(dav_a), 0.0, cos(dav_a))
		var dav_arm := _add_box(grp, dav_dir * 10.12 + Vector3(0.0, 27.82, 0.0), Vector3(0.14, 0.14, 2.05), "brass_dark", false)
		dav_arm.rotation.y = dav_a
		var dav_strut := _add_box(grp, dav_dir * 10.42 + Vector3(0.0, 27.42, 0.0), Vector3(0.09, 0.09, 1.35), "brass", false)
		dav_strut.rotation.y = dav_a
		dav_strut.rotation.x = -0.55
		interiors.build_brass_chandelier(grp, dav_dir * 9.25 + Vector3(0.0, 27.76, 0.0), 1.95, 0.72, interior_lights, 1.75, false)

	celestial.telescopes.append({
		"id": "tel_rajas_eye",
		"name": "Raja's Eye — 22m Summit Great Refractor",
		"dome_pivot": dome_piv,
		"barrel_pivot": barrel_piv,
		"eyepiece_node": ep_main,
		"walk_station_pos": Vector3(0.0, base_y + 24.38, 4.8),
		"target_kind": "visible_moons",
		"default_az": 66.0,
		"default_alt": 28.0,
		"min_alt": 8.0,
		"fov_deg": 16.0,
	})
	stats["telescopes"] = int(stats["telescopes"]) + 1

	# 3 Engaged Secondary Telescope Turrets standing SOLIDLY on the `y = +53.0 m` Meridian Deck (`local y = +0.20 m`),
	# each with a CLEAR OPERABLE OBSERVATORY DOOR & WALK-UP BRASS EYEPIECE PEDESTAL facing the Meridian Gallery Walkway!
	var sec_specs: Array = [
		["tel_heliometer", "Gilded Ring-Micrometer Dome", -PI * 0.26, 3.3, 15.0, "domeGold", "moons", 98.0, 32.0, false],
		["tel_syzygy_solar", "Crescent-Moon Syzygy & Solar Tower", -PI * 0.52, 3.3, 17.5, "verdigris", "eclipse", 205.0, 42.0, true],
		["tel_deep_nebula", "Deep-Sky Cassegrain Reflector Cupola", -PI * 0.76, 3.3, 14.2, "domeTerracotta", "cluster", 304.0, 40.0, false],
	]
	for ss_v: Variant in sec_specs:
		var ss: Array = ss_v as Array
		var sa_t: float = float(ss[2])
		var sdir := Vector3(sin(sa_t), 0.0, cos(sa_t))
		var t_lpos: Vector3 = sdir * 14.0 + Vector3(0.0, 0.20, 0.0)
		var t_wpos: Vector3 = Vector3(0.0, base_y, 0.0) + sdir * 18.65 + Vector3(0.0, 0.22, 0.0)
		_build_secondary_telescope_turret(grp, str(ss[0]), str(ss[1]), t_lpos, float(ss[3]), float(ss[4]), str(ss[5]), str(ss[6]), float(ss[7]), float(ss[8]), bool(ss[9]), t_wpos)

	for sp_i: int in range(4):
		var sa: float = PI * 0.5 * float(sp_i) + 0.55
		_spawn_priest_figure(people_root, Vector3(sin(sa) * 13.25, base_y + 24.4, cos(sa) * 13.25), sa, "robe_crimson", true)
	_spawn_priest_figure(people_root, Vector3(-2.4, base_y + 24.4, 3.4), 0.5, "robe_saffron", true)

	walk_audit_waypoints["tier4_summit_catwalk"] = Vector3(0.0, base_y + 24.38, 4.8)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1
	_spawn_placard(placards_root, "Raja's Eye — Great Refracting Telescope", "Summit Observatory (+3,922 m ASL)", Vector3(0.0, base_y + 45.5, 0.0))


func _build_slotted_observatory_dome(parent: Node3D, rad: float, h: float, dome_mat: String, rib_mat: String) -> void:
	# Builds BOTH outward-wound exterior shell AND inward-wound ceiling liner, PLUS upper-hemisphere-only
	# radial brass meridian ribs, shutter-slot arch girders, latitude purlins & zenith crown (zero geometry below y = 0)!
	var slot_half_u: float = 0.21
	for side_sgn: float in [-1.0, 1.0]:
		var a_start: float = slot_half_u if side_sgn > 0.0 else (PI + slot_half_u)
		var a_end: float = (PI - slot_half_u) if side_sgn > 0.0 else (TAU - slot_half_u)
		var segs_u: int = 16
		var segs_v: int = 12

		for is_inner: bool in [false, true]:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var r_use: float = (rad - 0.28) if is_inner else rad
			var h_use: float = (h - 0.28) if is_inner else h
			for iv: int in range(segs_v):
				var v0: float = float(iv) / float(segs_v) * (PI * 0.488)
				var v1: float = float(iv + 1) / float(segs_v) * (PI * 0.488)
				for iu: int in range(segs_u):
					var u0: float = lerpf(a_start, a_end, float(iu) / float(segs_u))
					var u1: float = lerpf(a_start, a_end, float(iu + 1) / float(segs_u))
					var p00 := Vector3(sin(u0) * cos(v0) * r_use, sin(v0) * h_use, cos(u0) * cos(v0) * r_use)
					var p01 := Vector3(sin(u1) * cos(v0) * r_use, sin(v0) * h_use, cos(u1) * cos(v0) * r_use)
					var p10 := Vector3(sin(u0) * cos(v1) * r_use, sin(v1) * h_use, cos(u0) * cos(v1) * r_use)
					var p11 := Vector3(sin(u1) * cos(v1) * r_use, sin(v1) * h_use, cos(u1) * cos(v1) * r_use)
					var tris: Array = [p00, p01, p11, p00, p11, p10] if is_inner else [p00, p11, p01, p00, p10, p11]
					for pt_v: Variant in tris:
						var pt: Vector3 = pt_v as Vector3
						st.set_normal(-pt.normalized() if is_inner else pt.normalized())
						st.set_uv(Vector2(pt.x * 0.2, pt.y * 0.2))
						st.add_vertex(pt)
			var dmi := MeshInstance3D.new()
			dmi.mesh = st.commit()
			dmi.material_override = mat_lib.get_mat("dome_liner" if is_inner else dome_mat)
			parent.add_child(dmi)

		# Heavy Brass Shutter-Slot Arch Girders along `a_start` & `a_end` + 5 Radial Brass Meridian Ribs per half!
		_add_dome_meridian_rib(parent, a_start, rad, h, 0.34, 0.32, rib_mat)
		_add_dome_meridian_rib(parent, a_end, rad, h, 0.34, 0.32, rib_mat)
		if rad > 6.0:
			# Interior arched brass vault girders inside the walkable *Raja's Eye* Dome (`r = rad - 0.44`, `y >= 0`)!
			_add_dome_meridian_rib(parent, a_start, rad - 0.44, h - 0.44, 0.28, 0.22, rib_mat)
			_add_dome_meridian_rib(parent, a_end, rad - 0.44, h - 0.44, 0.28, 0.22, rib_mat)
		var n_mid_ribs: int = 5 if rad > 6.0 else 3
		for ri: int in range(1, n_mid_ribs + 1):
			var u_rib: float = lerpf(a_start, a_end, float(ri) / float(n_mid_ribs + 1))
			_add_dome_meridian_rib(parent, u_rib, rad, h, 0.24 if rad > 6.0 else 0.14, 0.20 if rad > 6.0 else 0.12, rib_mat)
			if rad > 6.0:
				_add_dome_meridian_rib(parent, u_rib, rad - 0.44, h - 0.44, 0.18, 0.14, rib_mat)

		# Segmented Brass Latitude Purlin Bands across `[a_start .. a_end]` (wrapping each shell without blocking the open slot!)
		for v_lat: float in [PI * 0.16, PI * 0.33]:
			var seg_lat: int = 12
			for li: int in range(seg_lat):
				var lu0: float = lerpf(a_start, a_end, float(li) / float(seg_lat))
				var lu1: float = lerpf(a_start, a_end, float(li + 1) / float(seg_lat))
				var lum: float = (lu0 + lu1) * 0.5
				var lr: float = cos(v_lat) * (rad + 0.08)
				var ly: float = sin(v_lat) * (h + 0.08)
				var p_l0 := Vector3(sin(lu0) * lr, ly, cos(lu0) * lr)
				var p_l1 := Vector3(sin(lu1) * lr, ly, cos(lu1) * lr)
				var l_len: float = (p_l1 - p_l0).length() + 0.06
				var pur := _add_box(parent, Vector3(sin(lum) * lr, ly, cos(lum) * lr), Vector3(l_len, 0.18 if rad > 6.0 else 0.10, 0.18 if rad > 6.0 else 0.10), rib_mat, false)
				pur.rotation.y = lum

	# Gilded Zenith Crown Ring & Retracted Upper Shutter Hood at the apex of the dome!
	_add_cyl(parent, Vector3(0.0, h * 0.985, 0.0), rad * 0.19, rad * 0.23, 0.34 if rad > 6.0 else 0.18, 18, "domeGold", false)


func _add_dome_meridian_rib(parent: Node3D, u_ang: float, rad: float, h: float, rib_w: float, rib_thick: float, mat_name: String) -> void:
	# Extrudes a solid 3D brass arch rib strictly along `v = 0 .. PI * 0.488` (zero geometry below `y = 0`!)
	var segs: int = 12
	for iv: int in range(segs):
		var v0: float = float(iv) / float(segs) * (PI * 0.488)
		var v1: float = float(iv + 1) / float(segs) * (PI * 0.488)
		var p0 := Vector3(sin(u_ang) * cos(v0) * (rad + rib_thick * 0.35), sin(v0) * (h + rib_thick * 0.35), cos(u_ang) * cos(v0) * (rad + rib_thick * 0.35))
		var p1 := Vector3(sin(u_ang) * cos(v1) * (rad + rib_thick * 0.35), sin(v1) * (h + rib_thick * 0.35), cos(u_ang) * cos(v1) * (rad + rib_thick * 0.35))
		var mid: Vector3 = (p0 + p1) * 0.5
		var seg_vec: Vector3 = p1 - p0
		var seg_len: float = seg_vec.length() + 0.06
		var tang: Vector3 = seg_vec.normalized()
		var side := Vector3(cos(u_ang), 0.0, -sin(u_ang))
		var out_n: Vector3 = tang.cross(side).normalized()
		var seg_box := _add_box(parent, mid, Vector3(rib_w, seg_len, rib_thick), mat_name, false)
		seg_box.basis = Basis(side, tang, out_n)


func _build_secondary_telescope_turret(
	parent: Node3D,
	tel_id: String,
	tel_name: String,
	local_pos: Vector3,
	rad: float,
	drum_h: float,
	dome_mat: String,
	target_kind: String,
	def_az: float,
	def_alt: float,
	add_crescent_mast: bool,
	walk_pos: Vector3
) -> void:
	var tur := Node3D.new()
	tur.name = tel_id
	tur.position = local_pos
	parent.add_child(tur)

	var out_yaw: float = atan2(local_pos.x, local_pos.z)
	var tur_r_bot: float = rad * 1.08
	var tur_batter_x: float = -atan2(tur_r_bot - rad, drum_h)
	_add_cyl(tur, Vector3(0.0, drum_h * 0.5, 0.0), rad, tur_r_bot, drum_h, 20, "band_brick", true)
	_add_cyl(tur, Vector3(0.0, drum_h, 0.0), rad + 0.6, rad + 0.3, 0.55, 20, "marble", true)
	for wi: int in range(4):
		var wa: float = out_yaw + PI * 0.5 * float(wi + 1) # `90°, 180°, 270°` away from entrance porch; skip `wi == 3` (`0°` porch)!
		if wi == 3:
			continue
		var wy_tur: float = drum_h * 0.60
		_add_battered_drum_window(tur, wa, wy_tur, 1.38, 2.25, lerpf(tur_r_bot, rad, wy_tur / drum_h), tur_batter_x)

	# Clear Outward-Facing Carved Marble & Rosewood Entrance Porch + Operable Door + Walk-Up Brass Eyepiece on the Meridian Gallery!
	var out_dir := Vector3(sin(out_yaw), 0.0, cos(out_yaw))
	var porch := Node3D.new()
	porch.position = out_dir * (rad * 1.05 + 0.22)
	porch.rotation.y = out_yaw
	tur.add_child(porch)
	_add_box(porch, Vector3(0.0, 1.32, -0.10), Vector3(1.78, 2.64, 0.56), "marble", true)
	_add_box(porch, Vector3(0.0, 1.18, 0.16), Vector3(1.36, 2.36, 0.12), "brick_dark", false) # Shadowed recess behind leaf
	for sx_tp: float in [-1.0, 1.0]:
		_add_box(porch, Vector3(sx_tp * 0.68, 1.22, 0.18), Vector3(0.16, 2.44, 0.22), "timber_dark", true)
	_add_box(porch, Vector3(0.0, 2.40, 0.18), Vector3(1.56, 0.18, 0.24), "timber_dark", false)
	_add_box(porch, Vector3(0.0, 2.68, 0.04), Vector3(1.96, 0.16, 0.68), "marble_warm", false)
	_spawn_lantern(porch, Vector3(-0.92, 2.05, 0.28), false)
	# Walk-Up Brass Coudé Eyepiece Pedestal right beside the turret entrance!
	_add_cyl(porch, Vector3(1.18, 0.50, 0.55), 0.20, 0.28, 1.00, 10, "marble", true)
	var tur_oc := _add_cyl(porch, Vector3(1.18, 1.18, 0.65), 0.07, 0.05, 0.42, 10, "copper_tube", false)
	tur_oc.rotation.x = -0.58
	_register_portal_door(parent, tel_id + "_door", tel_name + " Entrance", local_pos + out_dir * (rad * 1.05 + 0.44), out_yaw, 1.24, 2.32)

	var dpiv := Node3D.new()
	dpiv.position = Vector3(0.0, drum_h + 0.25, 0.0)
	tur.add_child(dpiv)
	_build_slotted_observatory_dome(dpiv, rad * 0.92, rad * 0.98, dome_mat, "brass")

	if add_crescent_mast:
		_add_cyl(tur, Vector3(0.0, drum_h + rad + 3.2, 0.0), 0.10, 0.14, 6.4, 8, "brass", false)
		var cres := TorusMesh.new()
		cres.inner_radius = 0.85
		cres.outer_radius = 1.18
		var cmi := MeshInstance3D.new()
		cmi.mesh = cres
		cmi.position = Vector3(0.0, drum_h + rad + 6.6, 0.0)
		cmi.rotation.x = PI * 0.5
		cmi.rotation.z = 0.45
		cmi.material_override = mat_lib.get_mat("orrery_sun")
		tur.add_child(cmi)

	var bpiv := Node3D.new()
	bpiv.position = Vector3(0.0, rad * 0.48, 0.0)
	dpiv.add_child(bpiv)
	var t_len: float = rad * 2.15
	var tube := _add_cyl(bpiv, Vector3(0.0, 0.0, -t_len * 0.38), rad * 0.22, rad * 0.17, t_len, 14, "brass", false)
	tube.rotation.x = PI * 0.5
	var lens := _add_cyl(bpiv, Vector3(0.0, 0.0, -t_len * 0.86), rad * 0.21, rad * 0.21, 0.10, 14, "lens_glass", false)
	lens.rotation.x = PI * 0.5

	var ep := Node3D.new()
	ep.position = Vector3(0.0, 0.0, -t_len * 0.92)
	bpiv.add_child(ep)

	celestial.telescopes.append({
		"id": tel_id,
		"name": tel_name,
		"dome_pivot": dpiv,
		"barrel_pivot": bpiv,
		"eyepiece_node": ep,
		"walk_station_pos": walk_pos,
		"target_kind": target_kind,
		"default_az": def_az,
		"default_alt": def_alt,
		"min_alt": 8.0,
		"fov_deg": 15.0,
	})
	stats["telescopes"] = int(stats["telescopes"]) + 1


func _build_walkup_terrace_telescope(
	parent: Node3D,
	tel_id: String,
	tel_name: String,
	world_pos: Vector3,
	target_kind: String,
	def_az: float,
	def_alt: float,
	tube_len: float
) -> void:
	# Open-air walk-up Brass & Copper Equatorial Moon Refractor on a stepped white-marble dais!
	var stn: Node3D = _make_record_group(parent, tel_id, tel_name, "sw_terrace_refractor", world_pos, 4.2, 4.2, 3.8, 2, true)
	_add_cyl(stn, Vector3(0.0, 0.14, 0.0), 1.85, 2.05, 0.28, 16, "marble", true)
	interiors.add_uv_disc(stn, Vector3(0.0, 0.29, 0.0), 1.72, 24, "sunray_disc")
	_add_cyl(stn, Vector3(0.0, 1.15, 0.0), 0.22, 0.34, 1.75, 12, "brass_dark", true)
	interiors._torus(stn, Vector3(0.0, 1.98, 0.0), 0.38, 0.44, "gilt_bronze")

	var dpiv := Node3D.new()
	dpiv.position = Vector3(0.0, 2.15, 0.0)
	stn.add_child(dpiv)

	var bpiv := Node3D.new()
	dpiv.add_child(bpiv)
	var main_t := _add_cyl(bpiv, Vector3(0.0, 0.0, -tube_len * 0.22), 0.17, 0.12, tube_len, 16, "copper_tube", false)
	main_t.rotation.x = PI * 0.5
	for bz_k: float in [tube_len * 0.22, -tube_len * 0.18, -tube_len * 0.58]:
		var b_ring := _add_cyl(bpiv, Vector3(0.0, 0.0, bz_k), 0.19, 0.19, 0.10, 16, "brass", false)
		b_ring.rotation.x = PI * 0.5
	var fnd := _add_cyl(bpiv, Vector3(0.22, 0.14, -tube_len * 0.18), 0.055, 0.045, tube_len * 0.55, 10, "brass", false)
	fnd.rotation.x = PI * 0.5
	var lns := _add_cyl(bpiv, Vector3(0.0, 0.0, -tube_len * 0.70), 0.165, 0.165, 0.05, 16, "lens_glass", false)
	lns.rotation.x = PI * 0.5
	# Brass eyepiece drawtube at the observer's eye end (`+Z` local)
	var oc := _add_cyl(bpiv, Vector3(0.0, 0.0, tube_len * 0.32), 0.055, 0.075, 0.36, 12, "brass", false)
	oc.rotation.x = PI * 0.5

	var ep := Node3D.new()
	ep.position = Vector3(0.0, 0.0, -tube_len * 0.85)
	bpiv.add_child(ep)

	celestial.telescopes.append({
		"id": tel_id,
		"name": tel_name,
		"dome_pivot": dpiv,
		"barrel_pivot": bpiv,
		"eyepiece_node": ep,
		"walk_station_pos": world_pos,
		"target_kind": target_kind,
		"default_az": def_az,
		"default_alt": def_alt,
		"min_alt": 5.0,
		"fov_deg": 16.0,
	})
	stats["telescopes"] = int(stats["telescopes"]) + 1


# ---------------------------------------------------------------------------
# Natural Mesa-Foot Contact-Spring Grotto & Carved Jimjam Stepwell Kund (`y = +3.2 m`)!
# (Rainwater/snowmelt percolating through the porous sandstone Mesa emerges naturally at the cliff base!)
# ---------------------------------------------------------------------------
func _build_clean_waterfall_spillways(root: Node3D) -> void:
	var kund := _make_record_group(root, "sw_mesa_spring_kund", "Mesa-Foot Contact-Spring Grotto & Stepwell Kund", "sw_spring_kund", Vector3(38.0, 3.2, 98.5), 11.0, 11.0, 5.2, 0, true)
	# Rock-cut cliff spring niche at the north side (`-Z`) where groundwater emerges from the Mesa base
	_add_box(kund, Vector3(0.0, 1.8, -4.6), Vector3(6.8, 3.8, 1.8), "rubble", true)
	_add_box(kund, Vector3(0.0, 1.4, -3.7), Vector3(4.2, 2.8, 0.65), "marble", true)
	_add_dome(kund, Vector3(0.0, 2.85, -3.7), 1.8, 1.4, "domeSlate")
	# Stepped Jimjam Kund basin curbs around the `+3.32 m` spring water surface
	_add_box(kund, Vector3(-4.6, 0.35, 0.0), Vector3(0.85, 0.85, 9.2), "marble", true)
	_add_box(kund, Vector3(4.6, 0.35, 0.0), Vector3(0.85, 0.85, 9.2), "marble", true)
	_add_box(kund, Vector3(-2.6, 0.35, 4.4), Vector3(3.4, 0.85, 0.85), "marble", true)
	_add_box(kund, Vector3(2.6, 0.35, 4.4), Vector3(3.4, 0.85, 0.85), "marble", true)
	# Carved spillway lip (`z = +4.6 -> world z = 103.1`) where the contact spring spills `2.45 m` into the valley brook!
	_add_box(kund, Vector3(0.0, 0.02, 4.5), Vector3(2.8, 0.24, 1.1), "brass_dark", false)
	_spawn_sign_board(kund, "Sikai-Vachchu Spriṅ Kunḍu.", Vector3(0.0, 2.35, -3.32), 0.0)


# ---------------------------------------------------------------------------
# Rock-Cut Mesa Canyon Stairway + Masonry Wall-Corbelled Tower Stairways!
# ---------------------------------------------------------------------------
func _build_continuous_spire_stairways(root: Node3D) -> void:
	var st_grp := Node3D.new()
	st_grp.name = "SpirePilgrimStairways"
	root.add_child(st_grp)

	# Flight 1 (Rock-Cut South Mesa Canyon Stair): Forecourt `(0, 4.55, 84.5)` -> South Mesa Rim `(0, 28.03, 50.5)` (`34.6°` bedrock cleft!)
	_build_straight_stair_flight(st_grp, Vector3(0.0, 4.55, 84.5), Vector3(0.0, 28.03, 50.5), 6.2, 44)
	_add_box(st_grp, Vector3(0.0, 27.82, 48.8), Vector3(7.2, 0.44, 3.6), "floor_flagstone", true)

	# Four Short Temple Plinth Flights (`y = +28.02 -> +31.25 m`) from the Mesa Cloister Court onto the Central Orrery Plinth (`S, N, E, W`)!
	_build_straight_stair_flight(st_grp, Vector3(0.0, 28.02, 28.2), Vector3(0.0, 31.25, 22.4), 6.0, 9)
	_build_straight_stair_flight(st_grp, Vector3(0.0, 28.02, -28.2), Vector3(0.0, 31.25, -22.4), 6.0, 9)
	_build_straight_stair_flight(st_grp, Vector3(28.2, 28.02, 0.0), Vector3(22.4, 31.25, 0.0), 6.0, 9)
	_build_straight_stair_flight(st_grp, Vector3(-28.2, 28.02, 0.0), Vector3(-22.4, 31.25, 0.0), 6.0, 9)

	# Flight 2 (Lower Tower Masonry Wall-Stair): Orrery Plinth `(-4/56*TAU, y=31.245, R=23.00)` -> Meridian Gallery `(-25..-28/56*TAU, y=53.000, R=20.60)`!
	_build_helical_cliff_stair_smooth(st_grp, 31.245, 53.000, 20.60, 20.60, -4, -25, -28, 46, 3.20, 23.00, 20.60)

	# Flight 3 (Upper Tower Masonry Wall-Stair): Meridian Gallery `(+25/56*TAU, y=53.000, r_in=15.16 clear of pilasters)` -> Summit Catwalk `(+2..-2/56*TAU, y=77.125, r_in=14.72)`!
	_build_helical_cliff_stair_smooth(st_grp, 53.000, 77.125, 15.16, 14.72, 25, 2, -2, 50, 3.12, 20.60, 14.72)


func _build_straight_stair_flight(parent: Node3D, p0: Vector3, p1: Vector3, width: float, steps: int) -> void:
	var horiz := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	var yaw_f: float = atan2(horiz.x, horiz.z)
	var step_d: float = horiz.length() / float(steps)

	# Visual carved marble steps (non-colliding so discrete step corners NEVER snag the walker!)
	for i: int in range(steps):
		var t: float = (float(i) + 0.5) / float(steps)
		var sp: Vector3 = p0.lerp(p1, t)
		var tread := _add_box(parent, Vector3(sp.x, sp.y - 0.18, sp.z), Vector3(width, 0.36, step_d + 0.18), "marble_warm", false)
		tread.rotation.y = yaw_f
		if i % 7 == 0 and steps > 12:
			var side := Vector3(cos(yaw_f), 0.0, -sin(yaw_f)) * (width * 0.5 + 0.32)
			_spawn_lantern(parent, sp + side + Vector3(0.0, 0.25, 0.0), true)
			_spawn_lantern(parent, sp - side + Vector3(0.0, 0.25, 0.0), false)

	# Continuous smooth angled ramp collider + side balustrades!
	_add_walk_ramp(parent, p0, p1, width, "marble_warm", false)
	var side_dir := Vector3(cos(yaw_f), 0.0, -sin(yaw_f))
	_add_walk_ramp(parent, p0 + side_dir * (width * 0.5 + 0.25) + Vector3(0.0, 0.55, 0.0), p1 + side_dir * (width * 0.5 + 0.25) + Vector3(0.0, 0.55, 0.0), 0.42, "marble", true)
	_add_walk_ramp(parent, p0 - side_dir * (width * 0.5 + 0.25) + Vector3(0.0, 0.55, 0.0), p1 - side_dir * (width * 0.5 + 0.25) + Vector3(0.0, 0.55, 0.0), 0.42, "marble", true)


func _build_helical_cliff_stair_smooth(
	parent: Node3D,
	y0: float,
	y1: float,
	r_in_bot: float,
	r_in_top: float,
	k_start: int,
	k_land: int,
	k_end: int,
	steps: int,
	width: float,
	deck_r_start: float,
	deck_r_end: float
) -> void:
	var full_segs: int = 56
	var du: float = TAU / float(full_segs)
	var a0: float = float(k_start) * du
	var a_land: float = float(k_land) * du
	var a_end: float = float(k_end) * du
	var r_out_bot: float = r_in_bot + width
	var r_out_top: float = r_in_top + width

	# 1. Snapped Annular-Sector Landings sharing exact `56`-gon vertices `(sin(k*du)*R, y_deck, cos(k*du)*R)` with the circular decks:
	#    ZERO crescent chord gap AND ZERO coplanar overlap Z-fighting!
	if r_out_bot > deck_r_start + 0.05:
		_add_annulus_sector_snapped(parent, Vector3(0.0, y0 - 0.225, 0.0), deck_r_start, r_out_bot, 0.45, k_start - 1, k_start + 2, full_segs, "interior_paving", true)

	var k_min1: int = mini(k_land, k_end)
	var k_max1: int = maxi(k_land, k_end)
	var h_land: float = 0.60 if y1 < 60.0 else 0.65
	_add_annulus_sector_snapped(parent, Vector3(0.0, y1 - h_land * 0.5, 0.0), deck_r_end, r_out_top, h_land, k_min1, k_max1, full_segs, "floor_flagstone", true)

	# Continuous bridge BoxShape3D across the landing-to-deck threshold so CharacterBody3D glides effortlessly
	var mid_land_a: float = (a_land + a_end) * 0.5
	var d_land := Vector3(sin(mid_land_a), 0.0, cos(mid_land_a))
	var seam_col := Node3D.new()
	seam_col.position = d_land * deck_r_end + Vector3(0.0, y1 - 0.22, 0.0)
	seam_col.rotation.y = mid_land_a
	parent.add_child(seam_col)
	var seam_bs := BoxShape3D.new()
	seam_bs.size = Vector3(absf(a_land - a_end) * deck_r_end + 1.4, 0.44, 3.2)
	_attach_col(parent, seam_col, seam_bs)

	# Outer curved parapet + dead-end radial return parapet around `land1`
	var r_rail_top: float = r_out_top - 0.14
	for k_r: int in range(k_min1, k_max1):
		var ur0: float = float(k_r) * du
		var ur1: float = float(k_r + 1) * du
		var urm: float = (ur0 + ur1) * 0.5
		var chord_r: float = 2.0 * r_rail_top * sin(du * 0.5) + 0.16
		var lrail := _add_box(parent, Vector3(sin(urm) * r_rail_top, y1 + 0.50, cos(urm) * r_rail_top), Vector3(chord_r, 1.00, 0.28), "marble", true)
		lrail.rotation.y = urm
	var d_end := Vector3(sin(a_end), 0.0, cos(a_end))
	var end_len: float = r_out_top - (deck_r_end + 0.10)
	var erail := _add_box(parent, d_end * (deck_r_end + 0.10 + end_len * 0.5) + Vector3(0.0, y1 + 0.50, 0.0), Vector3(0.28, 1.00, end_len), "marble", true)
	erail.rotation.y = a_end

	# 2. Watertight Continuous Curved Helical Stair Ribbon Mesh (`a0 -> a_land`, `y0 -> y1`, sharing exact edge at `a_land` with `land1`!)
	var st_ramp := SurfaceTool.new()
	st_ramp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ramp_thick: float = 0.42
	for i: int in range(steps):
		var t0: float = float(i) / float(steps)
		var t1: float = float(i + 1) / float(steps)
		var ang0: float = lerpf(a0, a_land, t0)
		var ang1: float = lerpf(a0, a_land, t1)
		var sy0: float = lerpf(y0, y1, t0)
		var sy1: float = lerpf(y0, y1, t1)
		var rin0: float = lerpf(r_in_bot, r_in_top, t0)
		var rin1: float = lerpf(r_in_bot, r_in_top, t1)
		var rout0: float = rin0 + width
		var rout1: float = rin1 + width

		# Order `ua < ub` so CW triangle winding matches `_add_annulus_ring` (`N = +Y` top, `-Y` bottom, outward/inward sides)!
		var swap_ab: bool = ang0 > ang1
		var ua: float = ang1 if swap_ab else ang0
		var ub: float = ang0 if swap_ab else ang1
		var ya: float = sy1 if swap_ab else sy0
		var yb: float = sy0 if swap_ab else sy1
		var ria: float = rin1 if swap_ab else rin0
		var rib: float = rin0 if swap_ab else rin1
		var roa: float = rout1 if swap_ab else rout0
		var rob: float = rout0 if swap_ab else rout1
		var sa: float = sin(ua)
		var ca: float = cos(ua)
		var sb_v: float = sin(ub)
		var cb_v: float = cos(ub)

		var ti0 := Vector3(sa * ria, ya, ca * ria)
		var ti1 := Vector3(sb_v * rib, yb, cb_v * rib)
		var to0 := Vector3(sa * roa, ya, ca * roa)
		var to1 := Vector3(sb_v * rob, yb, cb_v * rob)
		var bi0 := ti0 - Vector3(0.0, ramp_thick, 0.0)
		var bi1 := ti1 - Vector3(0.0, ramp_thick, 0.0)
		var bo0 := to0 - Vector3(0.0, ramp_thick, 0.0)
		var bo1 := to1 - Vector3(0.0, ramp_thick, 0.0)

		for pt_top: Vector3 in [ti0, to1, to0, ti0, ti1, to1]:
			st_ramp.set_normal(Vector3.UP)
			st_ramp.set_uv(Vector2(pt_top.x * 0.25, pt_top.z * 0.25))
			st_ramp.add_vertex(pt_top)
		for pt_bot: Vector3 in [bi0, bo0, bo1, bi0, bo1, bi1]:
			st_ramp.set_normal(Vector3.DOWN)
			st_ramp.set_uv(Vector2(pt_bot.x * 0.25, pt_bot.z * 0.25))
			st_ramp.add_vertex(pt_bot)
		var n_o0 := Vector3(sa, 0.0, ca)
		var n_o1 := Vector3(sb_v, 0.0, cb_v)
		for row_ro: Array in [[bo0, n_o0], [to1, n_o1], [bo1, n_o1], [bo0, n_o0], [to0, n_o0], [to1, n_o1]]:
			var vp_o: Vector3 = row_ro[0] as Vector3
			st_ramp.set_normal(row_ro[1] as Vector3)
			st_ramp.set_uv(Vector2(vp_o.x * 0.25, vp_o.y * 0.25))
			st_ramp.add_vertex(vp_o)
		var n_i0 := Vector3(-sa, 0.0, -ca)
		var n_i1 := Vector3(-sb_v, 0.0, -cb_v)
		for row_ri: Array in [[bi0, n_i0], [bi1, n_i1], [ti1, n_i1], [bi0, n_i0], [ti1, n_i1], [ti0, n_i0]]:
			var vp_i: Vector3 = row_ri[0] as Vector3
			st_ramp.set_normal(row_ri[1] as Vector3)
			st_ramp.set_uv(Vector2(vp_i.x * 0.25, vp_i.y * 0.25))
			st_ramp.add_vertex(vp_i)

		var r_mid0: float = rin0 + width * 0.5
		var r_mid1: float = rin1 + width * 0.5
		var p_a := Vector3(sin(ang0) * r_mid0, sy0, cos(ang0) * r_mid0)
		var p_b := Vector3(sin(ang1) * r_mid1, sy1, cos(ang1) * r_mid1)
		_add_walk_ramp(parent, p_a, p_b, width, "floor_flagstone", false)

		var ang_m: float = (ang0 + ang1) * 0.5
		var dir_m := Vector3(sin(ang_m), 0.0, cos(ang_m))
		var arc_len: float = Vector2(p_b.x - p_a.x, p_b.z - p_a.z).length() + 0.18
		var corb_in: float = (rin0 + rin1) * 0.5 + 0.06
		var corb_out: float = (rout0 + rout1) * 0.5 - 0.08
		var corb_top: float = (sy0 + sy1) * 0.5 - 0.36
		var corb_bot: float = maxf(y0 + 0.05, corb_top - 1.65)
		if corb_top - corb_bot > 0.18:
			var corb := _add_box(parent, dir_m * ((corb_in + corb_out) * 0.5) + Vector3(0.0, (corb_top + corb_bot) * 0.5, 0.0), Vector3(arc_len, corb_top - corb_bot, maxf(0.8, corb_out - corb_in)), "band_brick", true)
			corb.rotation.y = ang_m
		var r_rail_m: float = (rout0 + rout1) * 0.5 - 0.14
		var rail := _add_box(parent, dir_m * r_rail_m + Vector3(0.0, (sy0 + sy1) * 0.5 + 0.50, 0.0), Vector3(arc_len, 1.00, 0.28), "marble", true)
		rail.rotation.y = ang_m
		if i % 9 == 0:
			_spawn_lantern(parent, dir_m * r_rail_m + Vector3(0.0, (sy0 + sy1) * 0.5 + 1.05, 0.0), true)

	var ramp_mi := MeshInstance3D.new()
	ramp_mi.name = "HelicalStairRibbon"
	ramp_mi.mesh = st_ramp.commit()
	ramp_mi.material_override = mat_lib.get_mat("floor_flagstone")
	parent.add_child(ramp_mi)


# ---------------------------------------------------------------------------
# 7 Strategically Aligned Helical Observation-Minarets + Walkable Skybridges!
# ---------------------------------------------------------------------------
func _build_aligned_helical_minarets(minarets_root: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	var specs: Array = celestial.get_minaret_blueprint_specs()
	for idx: int in specs.size():
		var ms: Dictionary = specs[idx] as Dictionary
		var sxz: Vector2 = ms["spur_xz"] as Vector2
		var base_y: float = float(ms["base_y"])
		var shaft_h: float = float(ms["shaft_h"])
		var m_id: String = str(ms["id"])
		var m_name: String = str(ms["name"])
		var al: Dictionary = ms["align"] as Dictionary
		var align_dir: Vector3 = al["dir"] as Vector3

		var b_from: Vector3 = ms["bridge_from"] as Vector3
		var b_to := Vector3(sxz.x, base_y + 0.9, sxz.y)
		var dir_to_spire: Vector3 = (Vector3(b_from.x, b_to.y, b_from.z) - b_to).normalized()
		# Connect Skybridge flush from inside the Spire terrace rim right onto the Minaret plinth!
		_build_flying_skybridge(minarets_root, m_id + "_bridge", m_name + " Skybridge", b_from - dir_to_spire * -1.2, b_to + dir_to_spire * 6.6)
		stats["skybridges"] = int(stats["skybridges"]) + 1

		var mgrp := _make_record_group(
			minarets_root, m_id, m_name, "sw_observation_minaret",
			Vector3(sxz.x, base_y, sxz.y), 15.0, 15.0, shaft_h + 9.0, 3, true
		)
		_add_cyl(mgrp, Vector3(0.0, 0.45, 0.0), 8.0, 8.6, 0.9, 16, "basalt_plinth", true)
		var bridge_gate_ang: float = atan2(dir_to_spire.x, dir_to_spire.z)
		_add_parapet_ring_gated(mgrp, 0.9, 7.7, 16, 0.95, "marble", [bridge_gate_ang], 3.6)

		var core_r: float = 2.05
		_add_cyl(mgrp, Vector3(0.0, shaft_h * 0.5 + 0.6, 0.0), core_r * 0.92, core_r * 1.05, shaft_h, 16, str(ms["shaft_pat"]), true)
		for ring_f: float in [0.25, 0.50, 0.75, 1.0]:
			_add_cyl(mgrp, Vector3(0.0, ring_f * shaft_h + 0.6, 0.0), core_r + 0.22, core_r + 0.22, 0.42, 16, "marble", false)

		# Walkable Helical Spiral Staircase (smooth ramp segments + visual Champaner corbels & balustrades!)
		var turns: float = 2.5
		var h_steps: int = 60
		var stair_r_in: float = core_r - 0.02
		var stair_w: float = 1.65
		var mid_r: float = stair_r_in + stair_w * 0.5
		var start_ang: float = bridge_gate_ang + 0.35
		for hs: int in range(h_steps):
			var u0: float = float(hs) / float(h_steps)
			var u1: float = float(hs + 1) / float(h_steps)
			var ang0: float = start_ang + u0 * turns * TAU
			var ang1: float = start_ang + u1 * turns * TAU
			var ang_s: float = (ang0 + ang1) * 0.5
			var sy0: float = 0.9 + u0 * shaft_h
			var sy1: float = 0.9 + u1 * shaft_h
			var pa_s := Vector3(sin(ang0) * mid_r, sy0, cos(ang0) * mid_r)
			var pb_s := Vector3(sin(ang1) * mid_r, sy1, cos(ang1) * mid_r)
			_add_walk_ramp(mgrp, pa_s, pb_s, stair_w, "marble_warm", true)

			var sdir := Vector3(sin(ang_s), 0.0, cos(ang_s))
			if hs % 2 == 0:
				var corb := _add_box(mgrp, sdir * (stair_r_in + 0.45) + Vector3(0.0, sy0 - 0.32, 0.0), Vector3(0.85, 0.42, 0.34), "brick_ochre", false)
				corb.rotation.y = ang_s
				corb.rotation.z = 0.28
			var bal := _add_box(mgrp, sdir * (stair_r_in + stair_w + 0.08) + Vector3(0.0, sy0 + 0.55, 0.0), Vector3(0.95, 0.92, 0.18), "marble", true)
			bal.rotation.y = ang_s
			if hs % 15 == 0:
				_spawn_lantern(mgrp, sdir * (stair_r_in + stair_w + 0.08) + Vector3(0.0, sy0 + 1.08, 0.0), false)

		var top_y_loc: float = shaft_h + 0.9
		var top_gate_ang: float = start_ang + turns * TAU
		_add_cyl(mgrp, Vector3(0.0, top_y_loc - 0.22, 0.0), 3.85, 2.65, 0.55, 16, "marble", true)
		_add_parapet_ring_gated(mgrp, top_y_loc + 0.05, 3.65, 14, 0.92, "marble", [top_gate_ang], 2.2)
		for col_i: int in range(8):
			var ca: float = TAU * float(col_i) / 8.0
			_add_cyl(mgrp, Vector3(sin(ca) * 2.85, top_y_loc + 2.1, cos(ca) * 2.85), 0.18, 0.22, 3.6, 10, "marble", true)
		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 4.05, 0.0), 3.45, 3.15, 0.45, 16, "marble_warm", false)
		_add_dome(mgrp, Vector3(0.0, top_y_loc + 4.30, 0.0), 2.75, 2.80, str(ms["dome_mat"]))
		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 7.55, 0.0), 0.05, 0.16, 1.4, 8, "brass", false)

		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 0.65, 0.0), 0.22, 0.34, 1.1, 10, "brass_dark", true)
		var al_piv := Node3D.new()
		al_piv.position = Vector3(0.0, top_y_loc + 1.45, 0.0)
		mgrp.add_child(al_piv)

		var al_ring := TorusMesh.new()
		al_ring.inner_radius = 0.62
		al_ring.outer_radius = 0.72
		var armi := MeshInstance3D.new()
		armi.mesh = al_ring
		armi.rotation.z = PI * 0.5
		armi.material_override = mat_lib.get_mat("brass")
		al_piv.add_child(armi)

		var al_tube_piv := Node3D.new()
		al_piv.add_child(al_tube_piv)
		var stube := _add_cyl(al_tube_piv, Vector3(0.0, 0.0, -0.55), 0.12, 0.09, 2.5, 12, "brass", false)
		stube.rotation.x = PI * 0.5
		var ep_min := Node3D.new()
		ep_min.position = Vector3(0.0, 0.0, -3.6)
		al_tube_piv.add_child(ep_min)

		var p_world := Vector3(sxz.x, base_y + top_y_loc + 0.12, sxz.y)
		var priest_ang: float = -deg_to_rad(float(al["az_deg"]))
		_spawn_priest_figure(people_root, p_world + Vector3(sin(priest_ang) * 1.25, 0.0, cos(priest_ang) * 1.25), priest_ang + PI, ["robe_crimson", "robe_indigo", "robe_saffron"][idx % 3], true)

		if idx == 2: # Minaret of the Six Moons (`y=34.0` terrace skybridge!)
			walk_audit_waypoints["minaret_moons_plaza"] = Vector3(sxz.x, base_y + 1.0, sxz.y) - dir_to_spire * 4.5

		celestial.minarets.append({
			"id": m_id,
			"name": m_name,
			"subtitle": str(ms["priest_order"]) + " · " + str(al["label"]),
			"target_kind": str(ms["target_kind"]),
			"target_label": str(al["label"]),
			"base_pos": Vector3(sxz.x, base_y, sxz.y),
			"top_pos": Vector3(sxz.x, base_y + top_y_loc + 1.45, sxz.y),
			"walk_station_pos": Vector3(sxz.x, base_y + top_y_loc + 0.15, sxz.y),
			"eyepiece_node": ep_min,
			"alidade_pivot": al_piv,
			"alidade_tube": al_tube_piv,
			"align_dir": align_dir,
			"az_deg": float(al["az_deg"]),
			"alt_deg": float(al["alt_deg"]),
			"preset_day": float(al["day"]),
			"preset_hour": float(al["hour"]),
			"fov_deg": 18.0,
		})
		stats["minarets"] = int(stats["minarets"]) + 1
		_spawn_placard(placards_root, m_name, "%s (Az %.0f°, Alt %+.1f°)" % [str(al["label"]), float(al["az_deg"]), float(al["alt_deg"])], Vector3(sxz.x, base_y + top_y_loc + 9.4, sxz.y))


func _build_flying_skybridge(parent: Node3D, id_s: String, name_s: String, p_from: Vector3, p_to: Vector3) -> void:
	var mid: Vector3 = (p_from + p_to) * 0.5
	var span_vec: Vector3 = p_to - p_from
	var horiz_len: float = Vector2(span_vec.x, span_vec.z).length()
	var yaw_b: float = atan2(span_vec.x, span_vec.z)

	var bgrp := _make_record_group(parent, id_s, name_s, "sw_skybridge", mid, 4.6, horiz_len, 9.0, 2, false)
	bgrp.rotation.y = yaw_b

	var segs: int = 12
	for i: int in range(segs):
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)
		var z0: float = (u0 - 0.5) * horiz_len
		var z1: float = (u1 - 0.5) * horiz_len
		var y0: float = lerpf(p_from.y - mid.y, p_to.y - mid.y, u0) + sin(u0 * PI) * 0.95
		var y1: float = lerpf(p_from.y - mid.y, p_to.y - mid.y, u1) + sin(u1 * PI) * 0.95

		_add_walk_ramp(bgrp, Vector3(0.0, y0, z0), Vector3(0.0, y1, z1), 3.8, "floor_flagstone", true)
		var zm: float = (z0 + z1) * 0.5
		var ym: float = (y0 + y1) * 0.5
		var seg_l: float = (z1 - z0) + 0.15
		_add_box(bgrp, Vector3(-1.78, ym + 0.55, zm), Vector3(0.26, 0.95, seg_l), "marble", true)
		_add_box(bgrp, Vector3(1.78, ym + 0.55, zm), Vector3(0.26, 0.95, seg_l), "marble", true)

		var arch_drop: float = (1.0 - sin(((u0 + u1) * 0.5) * PI)) * 7.2 + 0.9
		_add_box(bgrp, Vector3(0.0, ym - arch_drop * 0.5 - 0.2, zm), Vector3(2.4, arch_drop, seg_l * 0.92), "band_brick", false)
		if i == 3 or i == 8:
			_spawn_lantern(bgrp, Vector3(-1.78, ym + 1.12, zm), false)
			_spawn_lantern(bgrp, Vector3(1.78, ym + 1.12, zm), false)


# ---------------------------------------------------------------------------
# Primitives, Smooth Walk Ramps, Gated Parapets, Carved Signs & Solid CW Domes!
# ---------------------------------------------------------------------------
func _make_record_group(
	parent: Node3D,
	id_s: String,
	name_s: String,
	key_s: String,
	pos: Vector3,
	w: float,
	d: float,
	h: float,
	tier_num: int,
	is_landmark: bool
) -> Node3D:
	var node := Node3D.new()
	node.name = id_s
	node.position = pos
	parent.add_child(node)

	var rec: Dictionary = {
		"id": id_s,
		"name": name_s,
		"kit_id": "jimjam-skywatch-native",
		"key": key_s,
		"variant": 0,
		"family": "Tier %d · Grand Observatory Priory" % tier_num,
		"culture": "jimjam",
		"lineage": "Skywatch Priory",
		"wealth": "landmark" if is_landmark else "civic",
		"trades": "observatory" if is_landmark else "priory",
		"tier": tier_num,
		"quarter": "spire",
		"landmark": is_landmark,
		"wallRun": false,
		"w": w,
		"d": d,
		"h": h,
		"transform": Transform3D(Basis.IDENTITY, pos),
		"node": node,
	}
	node.set_meta("krator_piece_record", rec)
	placed_records.append(rec)
	stats["wings_and_halls"] = int(stats["wings_and_halls"]) + 1
	return node


func _attach_col(target_parent: Node3D, mi: Node3D, shape: Shape3D) -> void:
	if shape is ConcavePolygonShape3D:
		(shape as ConcavePolygonShape3D).backface_collision = true
	var rec_owner: Node = target_parent
	while rec_owner != null and not rec_owner.has_meta("krator_piece_record"):
		rec_owner = rec_owner.get_parent()
	var sb := StaticBody3D.new()
	sb.name = "Col"
	if rec_owner != null:
		sb.set_meta("krator_piece_record", rec_owner.get_meta("krator_piece_record"))
	var cs := CollisionShape3D.new()
	cs.shape = shape
	sb.add_child(cs)
	mi.add_child(sb)


func _add_box(parent: Node3D, pos: Vector3, sz: Vector3, mat_key: String, collide: bool) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	if collide:
		var bs := BoxShape3D.new()
		bs.size = sz
		_attach_col(parent, mi, bs)
	return mi


func _add_walk_ramp(parent: Node3D, p0: Vector3, p1: Vector3, width: float, mat_key: String, draw_mesh: bool = true) -> Node3D:
	# Builds a smooth tilted ramp slab whose top surface runs continuously from `p0` to `p1` (zero step snagging!)
	var diff: Vector3 = p1 - p0
	var len_3d: float = diff.length()
	if len_3d < 0.02:
		return Node3D.new()
	var z_axis: Vector3 = diff / len_3d
	var x_axis: Vector3 = Vector3.UP.cross(z_axis)
	if x_axis.length_squared() < 1e-5:
		x_axis = Vector3.RIGHT
	else:
		x_axis = x_axis.normalized()
	var y_axis: Vector3 = z_axis.cross(x_axis).normalized()
	var thick: float = 0.44
	var mid: Vector3 = (p0 + p1) * 0.5 - y_axis * (thick * 0.5)
	var bas := Basis(x_axis, y_axis, z_axis)

	if draw_mesh:
		var bm := BoxMesh.new()
		bm.size = Vector3(width, thick, len_3d + 0.18)
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.transform = Transform3D(bas, mid)
		mi.material_override = mat_lib.get_mat(mat_key)
		parent.add_child(mi)
		var bs := BoxShape3D.new()
		bs.size = Vector3(width, thick, len_3d + 0.24)
		_attach_col(parent, mi, bs)
		return mi
	else:
		var holder := Node3D.new()
		holder.transform = Transform3D(bas, mid)
		parent.add_child(holder)
		var bs2 := BoxShape3D.new()
		bs2.size = Vector3(width, thick, len_3d + 0.24)
		_attach_col(parent, holder, bs2)
		return holder


func _add_battered_drum_window(parent: Node3D, yaw_r: float, wy: float, w: float, h: float, r_surf: float, batter_x: float) -> void:
	# Tilts the entire window assembly to match the exact conical drum slope `batter_x`, embedding deep carved
	# rosewood side jambs + warm-marble sill/lintel into the curved masonry while holding the casement glass
	# 12 cm proud of `r_surf` uniformly from sill to lintel (ZERO brick intrusion and ZERO side air-gap!).
	var wnode := Node3D.new()
	wnode.position = Vector3(sin(yaw_r) * r_surf, wy, cos(yaw_r) * r_surf)
	wnode.rotation = Vector3(batter_x, yaw_r, 0.0)
	parent.add_child(wnode)

	#Glazed casement pane standing 12 cm proud of the conical brick surface along its full height
	_add_box(wnode, Vector3(0.0, 0.0, 0.11), Vector3(w, h, 0.05), "lit_window", false)
	# Deep carved rosewood side jambs (`z = -0.18 .. +0.20 m`) absorbing cylinder curvature sagitta cleanly
	for sx_w: float in [-1.0, 1.0]:
		_add_box(wnode, Vector3(sx_w * (w * 0.5 + 0.09), 0.0, 0.01), Vector3(0.18, h + 0.08, 0.38), "timber_dark", false)
	# Projecting warm-marble window sill & upper lintel hood
	_add_box(wnode, Vector3(0.0, -h * 0.5 - 0.10, 0.04), Vector3(w + 0.52, 0.20, 0.48), "marble_warm", false)
	_add_box(wnode, Vector3(0.0, h * 0.5 + 0.11, 0.05), Vector3(w + 0.56, 0.22, 0.50), "marble", false)


func _add_cyl(parent: Node3D, pos: Vector3, top_r: float, bot_r: float, h: float, segs: int, mat_key: String, collide: bool) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	if collide:
		if absf(top_r - bot_r) < 0.02:
			var cyl_s := CylinderShape3D.new()
			cyl_s.radius = (top_r + bot_r) * 0.5
			cyl_s.height = h
			_attach_col(parent, mi, cyl_s)
		else:
			_attach_col(parent, mi, cm.create_convex_shape())
	return mi


func _add_annulus_ring(parent: Node3D, pos: Vector3, r_in: float, r_out_top: float, r_out_bot: float, h: float, segs: int, mat_key: String, collide: bool) -> MeshInstance3D:
	return _add_annulus_sector_snapped(parent, pos, r_in, r_out_top, h, 0, segs, segs, mat_key, collide, r_out_bot)


func _add_annulus_sector_snapped(
	parent: Node3D,
	pos: Vector3,
	r_in: float,
	r_out_top: float,
	h: float,
	k_min: int,
	k_max: int,
	full_segs: int,
	mat_key: String,
	collide: bool,
	r_out_bot_override: float = -1.0
) -> MeshInstance3D:
	# Builds either a full 360° hollow annulus (`k_min=0, k_max=full_segs`) or an exact snapped sector (`k_min..k_max`)
	# sharing exact `(sin(k/full_segs*TAU)*R, y, cos(k/full_segs*TAU)*R)` vertices + SOLID volumetric `BoxShape3D` colliders!
	var r_out_bot: float = r_out_bot_override if r_out_bot_override > 0.0 else r_out_top
	var is_full_ring: bool = (k_max - k_min) >= full_segs
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0: float = -h * 0.5
	var y1: float = h * 0.5

	var rec_owner: Node = parent
	while rec_owner != null and not rec_owner.has_meta("krator_piece_record"):
		rec_owner = rec_owner.get_parent()
	var col_sb: StaticBody3D = null
	if collide:
		col_sb = StaticBody3D.new()
		col_sb.name = "Col"
		if rec_owner != null:
			col_sb.set_meta("krator_piece_record", rec_owner.get_meta("krator_piece_record"))

	var r_out_max: float = maxf(r_out_top, r_out_bot)
	var rad_thick: float = maxf(0.16, r_out_max - r_in)
	var r_mid_col: float = r_in + rad_thick * 0.5
	var du: float = TAU / float(full_segs)
	var chord_out: float = 2.0 * r_out_max * sin(du * 0.5) + 0.08

	for k: int in range(k_min, k_max):
		var u0: float = float(k) * du
		var u1: float = float(k + 1) * du
		var s0: float = sin(u0)
		var c0: float = cos(u0)
		var s1: float = sin(u1)
		var c1: float = cos(u1)

		var ti0 := Vector3(s0 * r_in, y1, c0 * r_in)
		var ti1 := Vector3(s1 * r_in, y1, c1 * r_in)
		var to0 := Vector3(s0 * r_out_top, y1, c0 * r_out_top)
		var to1 := Vector3(s1 * r_out_top, y1, c1 * r_out_top)

		var bi0 := Vector3(s0 * r_in, y0, c0 * r_in)
		var bi1 := Vector3(s1 * r_in, y0, c1 * r_in)
		var bo0 := Vector3(s0 * r_out_bot, y0, c0 * r_out_bot)
		var bo1 := Vector3(s1 * r_out_bot, y0, c1 * r_out_bot)

		# 1. Top annular cap (`N = +Y`)
		for pt_t: Vector3 in [ti0, to1, to0, ti0, ti1, to1]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(pt_t.x * 0.25, pt_t.z * 0.25))
			st.add_vertex(pt_t)
		# 2. Bottom annular cap (`N = -Y`)
		for pt_b: Vector3 in [bi0, bo0, bo1, bi0, bo1, bi1]:
			st.set_normal(Vector3.DOWN)
			st.set_uv(Vector2(pt_b.x * 0.25, pt_b.z * 0.25))
			st.add_vertex(pt_b)
		# 3. Outer wall (`N = outward`)
		var n_out0 := Vector3(s0, (r_out_bot - r_out_top) / maxf(h, 0.05), c0).normalized()
		var n_out1 := Vector3(s1, (r_out_bot - r_out_top) / maxf(h, 0.05), c1).normalized()
		var out_tris: Array = [
			[bo0, n_out0, Vector2(u0 * r_out_bot * 0.25, y0 * 0.25)],
			[to1, n_out1, Vector2(u1 * r_out_top * 0.25, y1 * 0.25)],
			[bo1, n_out1, Vector2(u1 * r_out_bot * 0.25, y0 * 0.25)],
			[bo0, n_out0, Vector2(u0 * r_out_bot * 0.25, y0 * 0.25)],
			[to0, n_out0, Vector2(u0 * r_out_top * 0.25, y1 * 0.25)],
			[to1, n_out1, Vector2(u1 * r_out_top * 0.25, y1 * 0.25)],
		]
		for row_o: Array in out_tris:
			st.set_normal(row_o[1] as Vector3)
			st.set_uv(row_o[2] as Vector2)
			st.add_vertex(row_o[0] as Vector3)
		# 4. Inner wall (`N = inward`)
		var n_in0 := Vector3(-s0, 0.0, -c0)
		var n_in1 := Vector3(-s1, 0.0, -c1)
		var in_tris: Array = [
			[bi0, n_in0, Vector2(u0 * r_in * 0.25, y0 * 0.25)],
			[bi1, n_in1, Vector2(u1 * r_in * 0.25, y0 * 0.25)],
			[ti1, n_in1, Vector2(u1 * r_in * 0.25, y1 * 0.25)],
			[bi0, n_in0, Vector2(u0 * r_in * 0.25, y0 * 0.25)],
			[ti1, n_in1, Vector2(u1 * r_in * 0.25, y1 * 0.25)],
			[ti0, n_in0, Vector2(u0 * r_in * 0.25, y1 * 0.25)],
		]
		for row_i: Array in in_tris:
			st.set_normal(row_i[1] as Vector3)
			st.set_uv(row_i[2] as Vector2)
			st.add_vertex(row_i[0] as Vector3)

		if col_sb != null:
			var um: float = (u0 + u1) * 0.5
			var cs_seg := CollisionShape3D.new()
			var bs_seg := BoxShape3D.new()
			bs_seg.size = Vector3(chord_out, h, rad_thick)
			cs_seg.shape = bs_seg
			cs_seg.position = Vector3(sin(um) * r_mid_col, 0.0, cos(um) * r_mid_col)
			cs_seg.rotation.y = um
			col_sb.add_child(cs_seg)

	# 5. Radial end-caps when building a sector (`not is_full_ring`)
	if not is_full_ring:
		var ua_c: float = float(k_min) * du
		var ub_c: float = float(k_max) * du
		var ti_a := Vector3(sin(ua_c) * r_in, y1, cos(ua_c) * r_in)
		var to_a := Vector3(sin(ua_c) * r_out_top, y1, cos(ua_c) * r_out_top)
		var bi_a := Vector3(sin(ua_c) * r_in, y0, cos(ua_c) * r_in)
		var bo_a := Vector3(sin(ua_c) * r_out_bot, y0, cos(ua_c) * r_out_bot)
		var n_cap_a := Vector3(-cos(ua_c), 0.0, sin(ua_c))
		for p_ca: Vector3 in [bi_a, to_a, bo_a, bi_a, ti_a, to_a]:
			st.set_normal(n_cap_a)
			st.set_uv(Vector2(p_ca.x * 0.25, p_ca.y * 0.25))
			st.add_vertex(p_ca)

		var ti_b := Vector3(sin(ub_c) * r_in, y1, cos(ub_c) * r_in)
		var to_b := Vector3(sin(ub_c) * r_out_top, y1, cos(ub_c) * r_out_top)
		var bi_b := Vector3(sin(ub_c) * r_in, y0, cos(ub_c) * r_in)
		var bo_b := Vector3(sin(ub_c) * r_out_bot, y0, cos(ub_c) * r_out_bot)
		var n_cap_b := Vector3(cos(ub_c), 0.0, -sin(ub_c))
		for p_cb: Vector3 in [bi_b, bo_b, to_b, bi_b, to_b, ti_b]:
			st.set_normal(n_cap_b)
			st.set_uv(Vector2(p_cb.x * 0.25, p_cb.y * 0.25))
			st.add_vertex(p_cb)

	var amesh: ArrayMesh = st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = amesh
	mi.position = pos
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	if col_sb != null:
		mi.add_child(col_sb)
	return mi


func _add_dome(parent: Node3D, pos: Vector3, rad: float, h: float, mat_key: String) -> MeshInstance3D:
	# Solid CW outward-wound dome + bottom cap disc so zero light or camera ray ever sees through!
	var mesh: ArrayMesh = _build_hemisphere_mesh(rad, h, 24, 10, false)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	return mi


func _add_parapet_ring_gated(parent: Node3D, y_pos: float, rad: float, segs: int, h: float, mat_key: String, gate_angles: Array[float], gate_half_w: float) -> void:
	var seg_w: float = TAU * rad / float(segs)
	for i: int in range(segs):
		var ang: float = (float(i) + 0.5) * TAU / float(segs)
		var blocked_by_gate: bool = false
		for ga: float in gate_angles:
			var arc_dist: float = absf(wrapf(ang - ga, -PI, PI)) * rad
			if arc_dist < gate_half_w * 0.75 + seg_w * 0.52:
				blocked_by_gate = true
				break
		if blocked_by_gate:
			continue
		var dir := Vector3(sin(ang), 0.0, cos(ang))
		var p := _add_box(parent, dir * rad + Vector3(0.0, y_pos + h * 0.5, 0.0), Vector3(seg_w + 0.14, h, 0.42), mat_key, true)
		p.rotation.y = ang


static func _build_hemisphere_mesh(rad: float, h: float, segs_u: int, segs_v: int, inward: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv: int in range(segs_v):
		var v0: float = float(iv) / float(segs_v)
		var v1: float = float(iv + 1) / float(segs_v)
		var ph0: float = v0 * PI * 0.5
		var ph1: float = v1 * PI * 0.5
		for iu: int in range(segs_u):
			var u0: float = float(iu) / float(segs_u)
			var u1: float = float(iu + 1) / float(segs_u)
			var th0: float = u0 * TAU
			var th1: float = u1 * TAU
			var flare0: float = 1.0 + (0.08 * sin(v0 * PI) if not inward else 0.0)
			var flare1: float = 1.0 + (0.08 * sin(v1 * PI) if not inward else 0.0)
			var p00 := Vector3(sin(th0) * cos(ph0) * rad * flare0, sin(ph0) * h, cos(th0) * cos(ph0) * rad * flare0)
			var p01 := Vector3(sin(th1) * cos(ph0) * rad * flare0, sin(ph0) * h, cos(th1) * cos(ph0) * rad * flare0)
			var p10 := Vector3(sin(th0) * cos(ph1) * rad * flare1, sin(ph1) * h, cos(th0) * cos(ph1) * rad * flare1)
			var p11 := Vector3(sin(th1) * cos(ph1) * rad * flare1, sin(ph1) * h, cos(th1) * cos(ph1) * rad * flare1)
			# Exact Godot Vulkan CW front-face winding (`((v1-v0)x(v2-v0)).dot(N) < 0`):
			# At the top cap (`iv == segs_v - 1`), `p10 == p11 == (0, h, 0)`, so emit a single clean triangle!
			var order: Array = []
			if iv == segs_v - 1:
				order = [
					[p00, Vector2(u0, 1.0 - v0)], [p01, Vector2(u1, 1.0 - v0)], [p11, Vector2(u1, 1.0 - v1)],
				] if inward else [
					[p00, Vector2(u0, 1.0 - v0)], [p11, Vector2(u1, 1.0 - v1)], [p01, Vector2(u1, 1.0 - v0)],
				]
			else:
				order = [
					[p00, Vector2(u0, 1.0 - v0)], [p01, Vector2(u1, 1.0 - v0)], [p11, Vector2(u1, 1.0 - v1)],
					[p00, Vector2(u0, 1.0 - v0)], [p11, Vector2(u1, 1.0 - v1)], [p10, Vector2(u0, 1.0 - v1)],
				] if inward else [
					[p00, Vector2(u0, 1.0 - v0)], [p11, Vector2(u1, 1.0 - v1)], [p01, Vector2(u1, 1.0 - v0)],
					[p00, Vector2(u0, 1.0 - v0)], [p10, Vector2(u0, 1.0 - v1)], [p11, Vector2(u1, 1.0 - v1)],
				]
			for item: Array in order:
				var pv: Vector3 = item[0] as Vector3
				var nm: Vector3 = -pv.normalized() if inward else pv.normalized()
				st.set_normal(nm)
				st.set_uv(item[1] as Vector2)
				st.add_vertex(pv)
	return st.commit()


func _spawn_sign_board(parent: Node3D, jamtokku_text: String, local_pos: Vector3, yaw_r: float) -> void:
	# Carved Rosewood, Brass & Oxblood-Lacquer Jimjam Architrave Frieze Plaque bearing embossed
	# canonical Jamṭōkku stacked syllable block-seals & Three Interlocking Wheels (zero English text in-world!).
	var holder := Node3D.new()
	holder.name = "JamtokkuFriezeSign"
	holder.position = local_pos
	holder.rotation.y = yaw_r
	holder.set_meta("jamtokku_text", jamtokku_text)
	parent.add_child(holder)

	var words_parsed: Array = mat_lib.parse_jamtokku_blocks(jamtokku_text)
	var syl_cnt: int = 0
	for wv: Variant in words_parsed:
		syl_cnt += (wv as Array).size()
	var board_w: float = clampf(2.2 + float(syl_cnt) * 0.46, 4.4, 7.8)
	var board_h: float = 0.86

	_add_box(holder, Vector3.ZERO, Vector3(board_w + 0.18, board_h + 0.14, 0.14), "timber_dark", false)
	_add_box(holder, Vector3(0.0, board_h * 0.5 + 0.08, 0.02), Vector3(board_w + 0.34, 0.09, 0.20), "brass", false)
	_add_box(holder, Vector3(0.0, -board_h * 0.5 - 0.08, 0.02), Vector3(board_w + 0.34, 0.09, 0.20), "brass", false)
	for sx: float in [-1.0, 1.0]:
		_add_box(holder, Vector3(sx * (board_w * 0.5 + 0.11), 0.0, 0.02), Vector3(0.08, board_h + 0.08, 0.18), "brass", false)

	var pmat: Material = mat_lib.get_jamtokku_plaque_mat(jamtokku_text, "oxblood")
	var qm := QuadMesh.new()
	qm.size = Vector2(board_w, board_h)
	var front_mi := MeshInstance3D.new()
	front_mi.mesh = qm
	front_mi.position = Vector3(0.0, 0.0, 0.076)
	front_mi.material_override = pmat
	holder.add_child(front_mi)

	var back_mi := MeshInstance3D.new()
	back_mi.mesh = qm
	back_mi.position = Vector3(0.0, 0.0, -0.076)
	back_mi.rotation.y = PI
	back_mi.material_override = pmat
	holder.add_child(back_mi)

	sign_plaques.append({"node": holder, "jamtokku": jamtokku_text, "width": board_w})


func _register_portal_door(parent_grp: Node3D, door_id: String, bname: String, local_pos: Vector3, yaw_r: float, w: float, h: float, door_style: String = "") -> void:
	if door_rig.is_empty():
		return
	var base_origin: Vector3 = parent_grp.global_position if parent_grp.is_inside_tree() else parent_grp.position
	var world_xf := Transform3D(Basis(Vector3.UP, yaw_r), base_origin + local_pos)
	var p_dict: Dictionary = {
		"kind": "door",
		"pos": [0.0, 0.0, 0.0],
		"normal": [0.0, 0.0, 1.0],
		"w": w,
		"h": h,
		"t": 0.09,
	}
	if door_style != "":
		p_dict["style"] = door_style
	var d_info: Dictionary = {
		"id": door_id,
		"kit_id": "jimjam",
		"culture": "jimjam",
		"piece_key": "sw_orrery_portal",
		"building_name": bname,
		"transform": world_xf,
		"lighting": {
			"portals": [p_dict]
		},
	}
	var spawned: Array = KratorKitDoors.add_building_doors(door_rig, d_info, true)
	stats["doors"] = int(stats["doors"]) + spawned.size()


func upgrade_all_doors_to_jimjam_pbr() -> void:
	# Upgrades every operable door in `door_rig` (Priory portals, Summit Observatory, Turrets & Caravan Town!)
	# from flat untextured `StandardMaterial3D` boxes to Longsong normal-mapped carved teak & rosewood joinery
	# with raised stiles/rails, coffered panels, brass strap hinges, boss studs, astragal & ring-knockers!
	if door_rig.is_empty() or not (door_rig.get("doors") is Array):
		return
	var teak_mat: Material = mat_lib.get_mat("door_teak_uv")
	var rose_mat: Material = mat_lib.get_mat("door_rosewood_uv")
	var panel_mat: Material = mat_lib.get_mat("door_panel_uv")
	var brass_mat: Material = mat_lib.get_mat("brass")
	var gilt_mat: Material = mat_lib.get_mat("gilt_bronze")
	var glass_mat: Material = mat_lib.get_mat("lens_glass")

	var stud_sph := SphereMesh.new()
	stud_sph.radius = 0.024
	stud_sph.height = 0.048
	stud_sph.radial_segments = 8
	stud_sph.rings = 4

	var ring_tor := TorusMesh.new()
	ring_tor.inner_radius = 0.052
	ring_tor.outer_radius = 0.074
	ring_tor.rings = 14
	ring_tor.ring_segments = 6

	for ev: Variant in (door_rig["doors"] as Array):
		if not (ev is Dictionary):
			continue
		var entry: Dictionary = ev as Dictionary
		var rec: Dictionary = entry.get("rec", {}) as Dictionary
		var leaf_nodes: Array = entry.get("leaf_nodes", []) as Array
		if leaf_nodes.is_empty():
			continue
		var sz: Vector3 = KDoor.leaf_size(rec)
		var lw: float = maxf(0.35, sz.x)
		var lh: float = maxf(0.80, sz.y)
		var lt: float = maxf(0.05, sz.z)
		var is_pair: bool = bool(rec.get("pair", false))
		var dsign: float = float(rec.get("sign", 1.0))
		var is_glazed: bool = str(rec.get("style", "")) == "glazed"

		for li: int in leaf_nodes.size():
			var mi: MeshInstance3D = leaf_nodes[li] as MeshInstance3D
			if mi == null:
				continue
			mi.material_override = teak_mat
			# Strip flat untextured default `hardware` / `handle` / `glass` children
			var old_ch: Array[Node] = []
			for ch: Node in mi.get_children():
				old_ch.append(ch)
			for ch2: Node in old_ch:
				mi.remove_child(ch2)
				ch2.free()

			var det := Node3D.new()
			det.name = "JimjamDoorJoinery"
			# Counter-scale `KDoor.leaf_transform`'s `(lw, lh, lt)` so `1.0` inside `det` == `1.0` true world metre!
			det.scale = Vector3(1.0 / lw, 1.0 / lh, 1.0 / lt)
			mi.add_child(det)

			var hinge_sgn: float = -1.0
			if is_pair:
				hinge_sgn = -1.0 if li == 0 else 1.0
			else:
				hinge_sgn = 1.0 if dsign < 0.0 else -1.0
			var latch_sgn: float = -hinge_sgn

			var stile_w: float = clampf(lw * 0.14, 0.08, 0.21)
			var ft: float = lt + 0.028 # Stiles & rails stand 1.4 cm proud on both faces
			var pt: float = lt + 0.012 # Recessed field panels stand 0.6 cm proud of core, 0.8 cm behind stiles

			# 1. Vertical Perimeter Stiles (`-X`, `+X`) & Horizontal Cross-Rails (Top, Upper, Lock, Kick)
			for sx_s: float in [-1.0, 1.0]:
				_door_sub_box(det, Vector3(sx_s * (lw * 0.5 - stile_w * 0.5), 0.0, 0.0), Vector3(stile_w, lh, ft), rose_mat)

			var top_rh: float = stile_w * 1.10
			var bot_rh: float = stile_w * 1.35
			var mid_rh: float = stile_w * 0.86
			var in_w: float = maxf(0.12, lw - stile_w * 2.0 + 0.01)
			var y_top_r: float = lh * 0.5 - top_rh * 0.5
			var y_bot_r: float = -lh * 0.5 + bot_rh * 0.5
			var y_lock_r: float = -lh * 0.08
			var y_up_r: float = lh * 0.20

			_door_sub_box(det, Vector3(0.0, y_top_r, 0.0), Vector3(in_w, top_rh, ft), rose_mat)
			_door_sub_box(det, Vector3(0.0, y_bot_r, 0.0), Vector3(in_w, bot_rh, ft), rose_mat)
			_door_sub_box(det, Vector3(0.0, y_lock_r, 0.0), Vector3(in_w, mid_rh, ft), rose_mat)
			_door_sub_box(det, Vector3(0.0, y_up_r, 0.0), Vector3(in_w, mid_rh * 0.88, ft), rose_mat)

			# 2. Three Coffered Panel Bays (Upper bay glazed with brass muntins on Summit Observatory doors!)
			var bay_ranges: Array = [
				[y_bot_r + bot_rh * 0.5 + 0.03, y_lock_r - mid_rh * 0.5 - 0.03, false],
				[y_lock_r + mid_rh * 0.5 + 0.03, y_up_r - mid_rh * 0.44 - 0.03, false],
				[y_up_r + mid_rh * 0.44 + 0.03, y_top_r - top_rh * 0.5 - 0.03, is_glazed],
			]
			var pw_f: float = maxf(0.08, in_w - 0.07)
			for br_v: Variant in bay_ranges:
				var br: Array = br_v as Array
				var by0: float = float(br[0])
				var by1: float = float(br[1])
				var bh_f: float = by1 - by0
				if bh_f <= 0.08:
					continue
				var bcy: float = (by0 + by1) * 0.5
				if bool(br[2]):
					_door_sub_box(det, Vector3(0.0, bcy, 0.0), Vector3(pw_f, bh_f, lt + 0.010), glass_mat)
					_door_sub_box(det, Vector3(0.0, bcy, 0.0), Vector3(0.026, bh_f, ft + 0.004), brass_mat)
					_door_sub_box(det, Vector3(0.0, bcy, 0.0), Vector3(pw_f, 0.026, ft + 0.004), brass_mat)
				else:
					_door_sub_box(det, Vector3(0.0, bcy, 0.0), Vector3(pw_f, bh_f, pt), panel_mat)
					if lw >= 0.75 and bh_f >= 0.26:
						var med_sz: float = minf(pw_f, bh_f) * 0.28
						var med := _door_sub_box(det, Vector3(0.0, bcy, 0.0), Vector3(med_sz, med_sz, pt + 0.012), gilt_mat)
						med.rotation.z = PI * 0.25

			# 3. Center Meeting Astragal Moulding on Double Doors (`li == 0`) so center seam is 100% sealed!
			if is_pair and li == 0:
				_door_sub_box(det, Vector3(latch_sgn * (lw * 0.5), 0.0, 0.0), Vector3(0.068, lh, ft + 0.014), rose_mat)
				_door_sub_box(det, Vector3(latch_sgn * (lw * 0.5), 0.0, 0.0), Vector3(0.024, lh - 0.12, ft + 0.022), brass_mat)

			# 4. Wrought-Brass Strap Hinges & Rows of Brass Boss Studs
			var strap_len: float = clampf(lw * 0.44, 0.24, 0.78)
			var hinge_ys: Array = [-lh * 0.36, 0.0, lh * 0.36] if lh >= 2.7 else [-lh * 0.33, lh * 0.33]
			for hy_v: Variant in hinge_ys:
				var hy: float = float(hy_v)
				_door_sub_box(det, Vector3(hinge_sgn * (lw * 0.5 - strap_len * 0.5), hy, 0.0), Vector3(strap_len, 0.055, ft + 0.014), brass_mat)
				# Knuckle barrel right on hinge axis
				_door_sub_box(det, Vector3(hinge_sgn * (lw * 0.5 - 0.018), hy, 0.0), Vector3(0.042, 0.14, ft + 0.026), gilt_mat)

			var n_studs: int = 4 if lw >= 1.2 else 3
			for ry_s: float in [y_top_r, y_lock_r]:
				for si_st: int in range(n_studs):
					var st_x: float = lerpf(-lw * 0.34, lw * 0.34, float(si_st) / float(n_studs - 1))
					for fz_s: float in [-1.0, 1.0]:
						var smi := MeshInstance3D.new()
						smi.mesh = stud_sph
						smi.position = Vector3(st_x, ry_s, fz_s * (ft * 0.5 + 0.004))
						smi.scale = Vector3(1.0, 1.0, 0.55)
						smi.material_override = brass_mat
						smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						det.add_child(smi)

			# 5. Ornate Gilt-Bronze Escutcheon Plate + Hanging Brass Ring-Knocker on both faces!
			var hnd_x: float = latch_sgn * (lw * 0.5 - maxf(stile_w * 0.62, 0.11))
			var hnd_y: float = y_lock_r
			_door_sub_box(det, Vector3(hnd_x, hnd_y, 0.0), Vector3(0.095, 0.26, ft + 0.016), gilt_mat)
			var r_sc: float = 1.15 if lh >= 3.2 else 0.78
			for fz_r: float in [-1.0, 1.0]:
				var rmi := MeshInstance3D.new()
				rmi.mesh = ring_tor
				rmi.position = Vector3(hnd_x, hnd_y - 0.035 * r_sc, fz_r * (ft * 0.5 + 0.022))
				rmi.rotation.x = PI * 0.5
				rmi.scale = Vector3.ONE * r_sc
				rmi.material_override = brass_mat
				rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				det.add_child(rmi)


static func _door_sub_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _spawn_lantern(parent: Node3D, pos: Vector3, cast_omni: bool) -> void:
	var ln := Node3D.new()
	ln.position = pos
	parent.add_child(ln)
	_add_cyl(ln, Vector3(0.0, 0.25, 0.0), 0.06, 0.09, 0.5, 6, "brass_dark", false)
	_add_cyl(ln, Vector3(0.0, 0.62, 0.0), 0.18, 0.14, 0.34, 6, "ember_glow", false)
	_add_dome(ln, Vector3(0.0, 0.80, 0.0), 0.22, 0.16, "brass")
	stats["lanterns"] = int(stats["lanterns"]) + 1

	if cast_omni:
		var ol := OmniLight3D.new()
		ol.position = Vector3(0.0, 0.68, 0.0)
		ol.light_color = Color(1.0, 0.62, 0.24)
		ol.omni_range = 19.0
		ol.omni_attenuation = 1.25
		ol.light_energy = 0.0
		ol.visible = false
		ln.add_child(ol)
		dynamic_fire_lights.append({"light": ol, "base_energy": 1.85, "phase": float(dynamic_fire_lights.size()) * 0.9, "always_on": false})


func _spawn_bonfire_particles_and_light(parent: Node3D, pos: Vector3, energy: float, lrange: float) -> void:
	KratorKitFountains._ensure_particle_assets()
	var fire := GPUParticles3D.new()
	fire.position = pos
	fire.amount = 28
	fire.lifetime = 1.6
	fire.visibility_range_end = 280.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.75
	pm.direction = Vector3.UP
	pm.spread = 22.0
	pm.initial_velocity_min = 1.4
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0.25, 1.2, -0.15)
	pm.scale_min = 3.5
	pm.scale_max = 8.5
	pm.color = Color(1.0, 0.56, 0.16, 0.72)
	fire.process_material = pm
	fire.draw_pass_1 = KratorKitFountains._particle_quad
	parent.add_child(fire)

	var fl := OmniLight3D.new()
	fl.position = pos + Vector3(0.0, 0.8, 0.0)
	fl.light_color = Color(1.0, 0.56, 0.20)
	fl.omni_range = lrange
	fl.omni_attenuation = 1.15
	fl.light_energy = energy * 0.65
	fl.visible = true
	parent.add_child(fl)
	dynamic_fire_lights.append({"light": fl, "base_energy": energy, "phase": float(dynamic_fire_lights.size()) * 1.4, "always_on": true})


func _spawn_priest_figure(people_root: Node3D, world_pos: Vector3, yaw_r: float, robe_mat: String, has_astrolabe: bool) -> void:
	var fig := Node3D.new()
	fig.position = world_pos
	fig.rotation.y = yaw_r
	people_root.add_child(fig)

	_add_cyl(fig, Vector3(0.0, 0.66, 0.0), 0.19, 0.31, 1.32, 10, robe_mat, false)
	_add_cyl(fig, Vector3(0.0, 1.05, 0.0), 0.24, 0.21, 0.36, 10, "brass" if has_astrolabe else "robe_ivory", false)
	var head := SphereMesh.new()
	head.radius = 0.13
	head.height = 0.26
	var hmi := MeshInstance3D.new()
	hmi.mesh = head
	hmi.position = Vector3(0.0, 1.48, 0.0)
	hmi.material_override = mat_lib.get_mat("skin_warm")
	fig.add_child(hmi)
	_add_dome(fig, Vector3(0.0, 1.54, 0.0), 0.17, 0.16, "robe_ivory" if robe_mat != "robe_ivory" else "robe_saffron")
	if has_astrolabe:
		var astro := TorusMesh.new()
		astro.inner_radius = 0.10
		astro.outer_radius = 0.13
		var ami := MeshInstance3D.new()
		ami.mesh = astro
		ami.position = Vector3(0.18, 1.18, 0.24)
		ami.rotation.x = PI * 0.5
		ami.material_override = mat_lib.get_mat("brass")
		fig.add_child(ami)

	stats["priests_and_scholars"] = int(stats["priests_and_scholars"]) + 1


func _spawn_placard(placards_root: Node3D, title_s: String, sub_s: String, world_pos: Vector3) -> void:
	var lbl := Label3D.new()
	lbl.position = world_pos
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.pixel_size = 0.018
	lbl.font_size = 38
	lbl.outline_size = 9
	lbl.modulate = Color(0.98, 0.90, 0.66)
	lbl.outline_modulate = Color(0.05, 0.05, 0.06, 0.94)
	lbl.text = "%s\n(%s)" % [title_s, sub_s]
	placards_root.add_child(lbl)
