extends RefCounted
## Builds the Unified Godot-Native Skywatch Grand Observatory & Astrological Priory:
## 1. Straight Royal Processional Axis: Stream Bridge -> Pilgrim Gate -> Sacred Hearth Court
## 2. Tier I (+14.0 m): Walkable Furnished *Scholars' Residence Cloister* (West) & *Visitor/Envoy Guesthouse* (East)
## 3. Tier II (+34.0 m): Walkable Furnished *Grand Ephemeris Library* (NW) & *Ceremonial Sanctuary of the Six Moons* (South)
## 4. Tier III (+42.4 m): Walkable *Grand Planetarium & Live Synchronized 6-Moon Mechanical Orrery Rotunda*
## 5. Tier IV (+70..132 m): *Raja's Eye* Summit Multi-Dome Observatory & 4 Great Telescopes (CW solid double-shell domes!)
## 6. Smooth Ramp-Collided Spiral Stairways, Clean Carved Waterfall Spillways & 7 Aligned Helical Observation-Minarets.

const SkywatchInteriors := preload("res://skywatch/sw_interiors.gd")
const SkywatchTerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")
const SkywatchBeds := preload("res://skywatch/sw_beds.gd")
const KratorVehiclesLoaderScript := preload("res://krator/vehicles_loader.gd")
const KratorHeroStationRigScript := preload("res://krator/hero_station_rig.gd")

var mat_lib: RefCounted = null
var celestial: RefCounted = null
var terrain: RefCounted = null
var interiors: RefCounted = null
var door_rig: Dictionary = {}

var placed_records: Array = []
var dynamic_fire_lights: Array = []
var interior_lights: Array = []
var sign_plaques: Array = []
var hero_stations: Array = []
var _catalog_loader: RefCounted = null

# Exact walkable waypoints exposed for the automated CharacterBody3D Walk Audit!
var walk_audit_waypoints: Dictionary = {}

# The stairs and bridges as they stand, for the town's people to go by (sw_ways.gd): {pts: the middle of each
# from its foot up, in the town's own space, width, treads: how many are drawn on it, their tops at half a tread's height (0: it
# is smooth)}
var walkways: Array[Dictionary] = []

const LAMPS_APART := 4.6         # metres between the lanterns by a long flight of steps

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
	_build_mesa_basement_undercroft(citadel_root, people_root, placards_root)
	_build_hillside_live_work_terraces(citadel_root, people_root, placards_root)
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

	# 1b. The northern trail's bridge over the same stream, north-west of the cedar camp (SkywatchTerrainFlora.N_TRAIL)
	var tb_node := Node3D.new()
	tb_node.name = "NorthTrailBridge"
	tb_node.position = Vector3(SkywatchTerrainFlora.N_BRIDGE_X, 0.0, 0.0)
	root.add_child(tb_node)
	var tz: Array[float] = SkywatchTerrainFlora.N_BRIDGE_Z
	var ty: float = SkywatchTerrainFlora.N_BRIDGE_Y
	var tw: float = SkywatchTerrainFlora.N_BRIDGE_HALF_M * 2.0
	var t_mid: float = (tz[1] + tz[2]) * 0.5
	var t_len: float = tz[2] - tz[1]
	_add_box(tb_node, Vector3(0.0, ty - 0.3, t_mid), Vector3(tw, 0.6, t_len), "floor_flagstone", true)
	for t_end: Array in [[tz[0], tz[1]], [tz[3], tz[2]]]:
		var foot := Vector3(0.0, terrain.height_at(SkywatchTerrainFlora.N_BRIDGE_X, t_end[0]), t_end[0])
		var head := Vector3(0.0, ty, t_end[1])
		_add_walk_ramp(tb_node, foot, head, tw, "floor_flagstone")
		for t_side: float in [-1.0, 1.0]:
			var out := Vector3(t_side * (tw * 0.5 - 0.25), 0.85, 0.0)
			_add_walk_ramp(tb_node, foot + out, head + out, 0.5, "marble")
			_add_walk_ramp(tb_node, foot + out - Vector3(0.0, 0.42, 0.0), head + out - Vector3(0.0, 0.42, 0.0), 0.5, "marble")
			_spawn_lantern(tb_node, head + out, false)
	for t_side: float in [-1.0, 1.0]:
		_add_box(tb_node, Vector3(t_side * (tw * 0.5 - 0.25), ty + 0.35, t_mid), Vector3(0.5, 1.0, t_len), "marble", true)
		for zp: float in [-9.5, 0.0, 9.5]:
			_add_box(tb_node, Vector3(t_side * 2.9, 0.6, t_mid + zp), Vector3(1.6, 4.2, 2.4), "band_brick", true)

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
	_spawn_sign_board(gate, "Sikai-Vachchu Gerēttu Tempal.", Vector3(0.0, 9.2, 2.75), 0.0)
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
		var ppos := Vector3(cos(pang) * 5.6, 4.62, 91.0 + sin(pang) * 5.6)      # (between the bowl and the carts' way)
		_spawn_priest_figure(people_root, ppos, atan2(-cos(pang), -sin(pang)), ["robe_crimson", "robe_saffron", "robe_indigo"][pi % 3], pi % 2 == 0)

	walk_audit_waypoints["forecourt"] = Vector3(9.0, 4.6, 91.0)
	var _keep := grp
	_spawn_placard(placards_root, "Pilgrim Forecourt & Sacred Hearth", "Mesa Foot Threshold (+3,822 m ASL)", Vector3(0.0, 16.0, 91.0))


# ---------------------------------------------------------------------------
# Sub-Mesa Level (`y = +4.52 m` Cliff-Foot Freight Dock -> `y = +16.52 m` Under-Observatory Vaults -> `y = +28.02 m` Mesa Stair):
# Walkable Rock-Cut Basement Warehouses & Precision Workshops dug into the Mesa beneath the Observatory!
# ---------------------------------------------------------------------------
func _build_mesa_basement_undercroft(root: Node3D, _people_root: Node3D, placards_root: Node3D) -> void:
	var bgrp := _make_record_group(
		root, "sw_mesa_basement_undercroft",
		"Mēsa Andar-Hōlh — Sub-Observatory Rock-Cut Vaults & Freight Dock",
		"sw_mesa_undercroft", Vector3.ZERO, 62.0, 102.0, 24.0, 0, true
	)

	# --- 1. Coherent Observatory Vault Gatehouse, Deep Vaulted Arch & Multi-Bay Freight Forecourt (`x = -20.0, y = +4.52, z = 78.0`) ---
	# Broad flagstone freight forecourt (`x = -32.6..-7.4, z = 43.5..98.5`, top = `+4.52 m`) joining Hearth Plaza seamlessly!
	_add_box(bgrp, Vector3(-20.0, 4.30, 71.0), Vector3(25.2, 0.44, 55.0), "floor_flagstone", true)
	# Subtle inlaid warm-marble lane & echelon waiting-bay strips (`+2.5 cm` proud above `4.52 m` flagstone, stopping clear of `r = 18.5 m` Hearth Court!)
	_add_box(bgrp, Vector3(-23.4, 4.530, 89.5), Vector3(0.26, 0.03, 16.0), "marble_warm", false)
	for bay_z: float in [85.0, 91.8, 98.4]:
		_add_box(bgrp, Vector3(-27.6, 4.530, bay_z), Vector3(7.6, 0.03, 0.24), "marble_warm", false)
	# Western forecourt wheel-kerb, brass-capped stone bollards & lantern piers (`x = -32.1`)
	_add_box(bgrp, Vector3(-32.1, 4.78, 90.0), Vector3(0.70, 0.52, 16.4), "marble", true)
	for bz_k: float in [82.6, 88.0, 93.4, 98.2]:
		_add_cyl(bgrp, Vector3(-32.1, 5.26, bz_k), 0.20, 0.26, 0.46, 10, "basalt_plinth", true)
		_add_dome(bgrp, Vector3(-32.1, 5.49, bz_k), 0.21, 0.16, "brass")
	_spawn_lantern(bgrp, Vector3(-32.1, 5.55, 82.6), true)
	_spawn_lantern(bgrp, Vector3(-32.1, 5.55, 98.2), false)

	# Monumental Jimjam Banded-Brick & White-Marble Observatory Freight Gatehouse (`x = -31.2..-10.4, z = 77.6..82.8, y = 4.52..11.52 m`, leaving `x > -10.2` Lower East Stair 100% clear!)
	# Left (`x = -31.2..-22.6`) & Right (`x = -17.4..-10.4`) battered masonry wings sealing the Mesa portal cutout cleanly!
	for wing_spec: Array in [[-26.9, 8.6], [-13.9, 7.0]]:
		var wx_g: float = float(wing_spec[0])
		var ww_g: float = float(wing_spec[1])
		_add_box(bgrp, Vector3(wx_g, 5.06, 77.8), Vector3(ww_g + 0.4, 1.12, 10.6), "basalt_plinth", true)
		_add_box(bgrp, Vector3(wx_g, 8.20, 77.8), Vector3(ww_g, 5.56, 10.2), "band_brick", true)
		_add_box(bgrp, Vector3(wx_g, 5.66, 82.96), Vector3(ww_g + 0.3, 0.22, 0.36), "marble_warm", false)
		_add_box(bgrp, Vector3(wx_g, 8.35, 82.96), Vector3(ww_g + 0.24, 0.18, 0.30), "marble", false)
		# Gatehouse tally-clerk casement windows + carved rosewood jambs + Three-Wheels silk court banners
		_add_box(bgrp, Vector3(wx_g, 7.25, 82.95), Vector3(2.35, 1.85, 0.08), "lit_window", false)
		_add_box(bgrp, Vector3(wx_g, 6.24, 83.04), Vector3(2.75, 0.16, 0.34), "marble_warm", false)
		_add_box(bgrp, Vector3(wx_g, 8.28, 83.08), Vector3(2.85, 0.22, 0.44), "timber_dark", false)
		interiors.build_three_wheels_banner(bgrp, Vector3(wx_g + (2.4 if wx_g < -20.0 else -2.4), 6.10, 82.98), 0.0, 0.88)

	# Four Articulated Relief-Carved Marble Columns (`shaft_spiral` & `shaft_chevron`) framing the Grand Vault Arch!
	var col_xs: Array = [[-30.4, "shaft_chevron"], [-23.15, "shaft_spiral"], [-16.85, "shaft_spiral"], [-10.75, "shaft_chevron"]]
	for cs_v: Variant in col_xs:
		var csa: Array = cs_v as Array
		interiors.add_articulated_column(bgrp, Vector3(float(csa[0]), 4.52, 83.05), 0.36, 5.86, str(csa[1]), true)
	_spawn_lantern(bgrp, Vector3(-23.15, 7.65, 83.55), true)
	_spawn_lantern(bgrp, Vector3(-16.85, 7.65, 83.55), true)

	# Smooth 20-Segment Curved Parabolic Marble & Banded-Brick Barrel Vault (`5.20 m` clear width x `5.35 m` crown height at `y = 9.87 m`!)
	var v_arch := Node3D.new()
	v_arch.name = "VaultPortalBarrelArch"
	v_arch.position = Vector3(-20.0, 4.52, 80.35)
	v_arch.rotation.y = PI * 0.5
	bgrp.add_child(v_arch)
	var st_vb := SurfaceTool.new()
	st_vb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_vm := SurfaceTool.new()
	st_vm.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a_segs: int = 20
	var span_w: float = 5.20
	for ai: int in range(a_segs):
		var u0: float = float(ai) / float(a_segs)
		var u1: float = float(ai + 1) / float(a_segs)
		var lz0: float = (u0 - 0.5) * span_w
		var lz1: float = (u1 - 0.5) * span_w
		var arch_y0: float = 2.75 + pow(sin(u0 * PI), 0.78) * 2.60
		var arch_y1: float = 2.75 + pow(sin(u1 * PI), 0.78) * 2.60
		_emit_bridge_arch_slice(st_vb, 2.55, 6.46, arch_y0 + 0.34, lz0, 6.46, arch_y1 + 0.34, lz1, ai == 0, ai == a_segs - 1)
		_emit_bridge_arch_slice(st_vm, 2.68, arch_y0 + 0.38, arch_y0, lz0, arch_y1 + 0.38, arch_y1, lz1, ai == 0, ai == a_segs - 1)
	var mi_vb := MeshInstance3D.new()
	mi_vb.name = "VaultPortalSpandrel"
	mi_vb.mesh = st_vb.commit()
	mi_vb.material_override = mat_lib.get_mat("band_brick")
	v_arch.add_child(mi_vb)
	var mi_vm := MeshInstance3D.new()
	mi_vm.name = "VaultPortalArchivolt"
	mi_vm.mesh = st_vm.commit()
	mi_vm.material_override = mat_lib.get_mat("marble")
	v_arch.add_child(mi_vm)

	# Continuous Entablature, Teal Ceramic Frieze & Proud Front Fascia (`y = 10.25..11.52 m`, `x = -31.5..-10.3` clear of East Stair;
	# soffit sits at `y <= 11.06 m` strictly underneath Terrace I's `11.08..11.52 m` flagstone deck so `y = 11.52 m` NEVER Z-fights!)
	_add_box(bgrp, Vector3(-20.9, 10.46, 80.35), Vector3(20.8, 0.42, 5.55), "marble", true)
	_add_box(bgrp, Vector3(-20.9, 10.87, 80.35), Vector3(21.0, 0.38, 5.75), "marble_warm", true)
	_add_box(bgrp, Vector3(-20.9, 10.94, 83.14), Vector3(21.1, 0.34, 0.32), "teal_frieze", false)
	_add_box(bgrp, Vector3(-20.9, 11.30, 83.06), Vector3(21.2, 0.44, 0.50), "marble_warm", true)
	_spawn_sign_board(bgrp, "Mēsa Andar-Vōlhtu.", Vector3(-20.0, 10.58, 83.24), 0.0)
	_register_portal_door(bgrp, "mesa_basement_cart_door", "Mesa Basement Freight Portal", Vector3(-20.0, 4.54, 78.0), 0.0, 4.80, 4.35)

	# --- 2. Lower Cliff-Foot Bonded Freight Vault (`sw_mesa_cliff_vault`, `x = -30..-10, z = 44..78, y = 4.52..10.80`) ---
	_add_box(bgrp, Vector3(-30.4, 7.75, 61.0), Vector3(0.9, 6.6, 35.0), "brick", true)
	_add_box(bgrp, Vector3(-9.6, 7.75, 61.0), Vector3(0.9, 6.6, 35.0), "brick", true)
	_add_box(bgrp, Vector3(-27.2, 7.75, 77.6), Vector3(5.6, 6.6, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(-12.8, 7.75, 77.6), Vector3(5.6, 6.6, 0.9), "band_brick", true)
	# North wall (`z = 44.0`) with `4.8 m`-wide arched opening (`x = -22.4..-17.6`) onto the Internal Porter Ramp
	_add_box(bgrp, Vector3(-26.4, 7.75, 44.0), Vector3(8.0, 6.6, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(-13.6, 7.75, 44.0), Vector3(8.0, 6.6, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(-20.0, 9.95, 44.0), Vector3(5.0, 2.2, 0.9), "marble", true)
	_add_box(bgrp, Vector3(-20.0, 11.10, 61.0), Vector3(21.8, 0.60, 35.2), "rubble", true)
	for pz_v: float in [52.0, 61.0, 70.0]:
		_add_cyl(bgrp, Vector3(-25.4, 7.66, pz_v), 0.56, 0.64, 6.28, 8, "basalt_plinth", true)
		_add_cyl(bgrp, Vector3(-14.6, 7.66, pz_v), 0.56, 0.64, 6.28, 8, "basalt_plinth", true)
	interiors.build_brass_chandelier(bgrp, Vector3(-20.0, 10.72, 68.0), 3.1, 0.72, interior_lights, 1.85, true)
	interiors.build_brass_chandelier(bgrp, Vector3(-20.0, 10.72, 53.0), 3.1, 0.72, interior_lights, 1.75, false)
	interiors.add_bordered_rug(bgrp, Vector3(-12.8, 4.54, 72.0), 3.2, 4.2, PI * 0.5, "rug_saffron")
	interiors.build_scholar_reading_table(bgrp, Vector3(-12.8, 4.54, 72.0), PI * 0.5, 2.6, 1.15, 0)
	interiors.build_five_wick_brass_lamp(bgrp, Vector3(-12.8, 4.54, 69.2))
	# Bonded Salt-Bond & Relic Assay Alcove (`sw_mesa_salt_relic_vault`) along West Lower Vault Wall
	_spawn_sign_board(bgrp, "Uppu-Rēlikku Vōlhtu.", Vector3(-29.82, 8.35, 61.0), PI * 0.5)
	interiors.build_scholar_reading_table(bgrp, Vector3(-27.4, 4.54, 61.0), PI * 0.5, 2.6, 1.15, 1)
	interiors.build_teak_almirah(bgrp, Vector3(-29.1, 4.54, 56.2), PI * 0.5)
	interiors.build_teak_almirah(bgrp, Vector3(-29.1, 4.54, 65.8), PI * 0.5)

	# --- 3. Internal Rock-Cut Porter Ramp-Stair (`x = -20.0, z = 44.0 -> 20.90, y = +4.52 -> +16.52 m`, flush with Vault slab!) ---
	_build_straight_stair_flight(bgrp, Vector3(-20.0, 4.52, 44.0), Vector3(-20.0, 16.52, 20.90), 4.4, 68)
	_add_box(bgrp, Vector3(-22.85, 14.0, 32.4), Vector3(0.85, 19.6, 24.4), "band_brick", true)
	_add_box(bgrp, Vector3(-17.15, 14.0, 32.4), Vector3(0.85, 19.6, 24.4), "band_brick", true)
	_add_walk_ramp(bgrp, Vector3(-20.0, 11.20, 44.0), Vector3(-20.0, 23.20, 20.90), 5.8, "rubble", true)

	# --- 4. Main Under-Observatory Vault & Precision Workshop Hall (`x = -30..+30, z = -20..+20, y = +16.52..+23.60 m`) ---
	_add_box(bgrp, Vector3(0.0, 16.30, 0.0), Vector3(61.8, 0.44, 41.8), "interior_paving", true)
	_add_box(bgrp, Vector3(26.0, 16.30, 21.0), Vector3(6.0, 0.44, 4.0), "interior_paving", true)
	# Ceiling stops at `z = +20.0` so the `[24..28] x [20..40]` East Mesa Stairwell Shaft has 100% open sky clearance!
	_add_box(bgrp, Vector3(0.0, 23.90, -0.4), Vector3(61.8, 0.60, 40.8), "rubble", true)
	_add_box(bgrp, Vector3(0.0, 20.10, -20.4), Vector3(61.6, 7.4, 0.9), "brick", true)
	_add_box(bgrp, Vector3(-30.4, 20.10, 0.0), Vector3(0.9, 7.4, 40.8), "brick", true)
	_add_box(bgrp, Vector3(30.4, 20.10, 0.0), Vector3(0.9, 7.4, 40.8), "brick", true)
	# South wall (`z = +20.4`) with `5.0 m` openings at `x = -20.0` (Lower Freight Ramp) & `x = +26.0` (East Mesa Stair foot!)
	_add_box(bgrp, Vector3(-26.3, 20.10, 20.4), Vector3(7.6, 7.4, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(3.15, 20.10, 20.4), Vector3(41.3, 7.4, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(29.3, 20.10, 20.4), Vector3(2.2, 7.4, 0.9), "band_brick", true)
	_add_box(bgrp, Vector3(-20.0, 22.85, 20.4), Vector3(5.2, 1.9, 0.9), "marble", true)

	# Central Great Observatory Bedrock Foundation Pier & Seismic Plumb-Bob (`(0, 16.52, 0)`)
	_add_cyl(bgrp, Vector3(0.0, 20.06, 0.0), 3.10, 3.75, 7.08, 8, "basalt_plinth", true)
	_add_cyl(bgrp, Vector3(0.0, 16.72, 0.0), 4.35, 4.55, 0.40, 16, "marble", true)
	interiors.add_uv_disc(bgrp, Vector3(0.0, 16.54, 0.0), 6.8, 32, "sunray_disc")
	_add_orrery_rod(bgrp, Vector3(0.0, 23.58, 0.0), Vector3(0.0, 18.25, 0.0), 0.028, "brass", 8)
	interiors._sphere(bgrp, Vector3(0.0, 18.10, 0.0), 0.22, "gilt_bronze")
	for px_u: float in [-22.5, -11.5, 11.5, 22.5]:
		for pz_u: float in [-9.5, 9.5]:
			_add_cyl(bgrp, Vector3(px_u, 20.06, pz_u), 0.52, 0.62, 7.08, 8, "band_brick", true)

	# West Wing Furnishings (`sw_mesa_optics_cellar` — Undercroft Lens-Annealing & Clockwork Workshop)
	_spawn_sign_board(bgrp, "Andar-Hōlh Gilhāsu-Vōrk.", Vector3(-29.82, 20.8, 0.0), PI * 0.5)
	interiors.add_bordered_rug(bgrp, Vector3(-18.5, 16.54, -4.5), 4.2, 5.4, 0.0, "rug_indigo")
	interiors.add_bordered_rug(bgrp, Vector3(-18.5, 16.54, 4.5), 4.2, 5.4, 0.0, "rug_saffron")
	interiors.build_sunray_table(bgrp, Vector3(-17.2, 16.54, -4.5))
	interiors.build_sunray_table(bgrp, Vector3(-17.2, 16.54, 4.5))
	interiors.build_scholar_reading_table(bgrp, Vector3(-24.8, 16.54, -4.5), PI * 0.5, 2.8, 1.2, 0)
	interiors.build_scholar_reading_table(bgrp, Vector3(-24.8, 16.54, 4.5), PI * 0.5, 2.8, 1.2, 1)
	interiors.build_teak_almirah(bgrp, Vector3(-29.2, 16.54, -12.0), PI * 0.5)
	interiors.build_teak_almirah(bgrp, Vector3(-29.2, 16.54, 12.0), PI * 0.5)
	interiors.build_five_wick_brass_lamp(bgrp, Vector3(-15.0, 16.54, 0.0))
	interiors.build_brass_chandelier(bgrp, Vector3(-18.0, 23.45, -5.0), 3.6, 0.80, interior_lights, 1.85, true)
	interiors.build_brass_chandelier(bgrp, Vector3(-18.0, 23.45, 5.0), 3.6, 0.80, interior_lights, 1.75, false)

	# North Wing Furnishings (`sw_mesa_almanac_depository` — Subterranean Almanac Scriptorium & Bullion Vault)
	_spawn_sign_board(bgrp, "Lōng-Kauntu Vōlhtu.", Vector3(0.0, 20.8, -19.82), 0.0)
	interiors.add_bordered_rug(bgrp, Vector3(0.0, 16.54, -13.2), 7.6, 4.4, 0.0, "rug_crimson")
	for bi_u: int in range(2):
		var bx_u: float = -2.4 + float(bi_u) * 4.8
		interiors.build_longsong_bookcase(bgrp, Vector3(bx_u, 16.54, -19.5), 0.0, 3.35, 3.52, 0.54, bi_u == 0, 0.0, true)
	interiors.build_scholar_reading_table(bgrp, Vector3(-3.2, 16.54, -13.0), 0.0, 2.8, 1.2, 0)
	interiors.build_scholar_reading_table(bgrp, Vector3(3.2, 16.54, -13.0), 0.0, 2.8, 1.2, 1)
	interiors.build_palm_almanac_shelf(bgrp, Vector3(-8.2, 16.54, -16.5), PI * 0.5)
	interiors.build_palm_almanac_shelf(bgrp, Vector3(8.2, 16.54, -16.5), -PI * 0.5)
	interiors.build_brass_chandelier(bgrp, Vector3(0.0, 23.45, -13.0), 3.6, 0.82, interior_lights, 1.85, true)
	interiors.build_brass_chandelier(bgrp, Vector3(0.0, 23.45, 13.0), 3.6, 0.78, interior_lights, 1.65, false)

	# East Wing Furnishings (`sw_mesa_provisions_cellar` — Priory Deep Reserve Granary & Cold Cellar)
	_spawn_sign_board(bgrp, "Mēsa Dippu Stōr.", Vector3(29.82, 20.8, 0.0), -PI * 0.5)
	interiors.build_refectory_trestle_table(bgrp, Vector3(16.8, 16.54, -4.5), PI * 0.5, 3.4, 1.2)
	interiors.build_refectory_trestle_table(bgrp, Vector3(16.8, 16.54, 4.5), PI * 0.5, 3.4, 1.2)
	interiors.build_water_jars_stand(bgrp, Vector3(28.8, 16.54, -15.5), -PI * 0.5)
	interiors.build_brass_chandelier(bgrp, Vector3(18.0, 23.45, -5.0), 3.6, 0.80, interior_lights, 1.80, true)
	interiors.build_brass_chandelier(bgrp, Vector3(18.0, 23.45, 5.0), 3.6, 0.80, interior_lights, 1.75, false)

	# --- 5. East Mesa Cloister Stairwell (`x = +26.0, z = +21.0 -> +39.42, y = +16.52 -> +28.02 m`, flush with Mesa landing!) ---
	_build_straight_stair_flight(bgrp, Vector3(26.0, 16.52, 21.0), Vector3(26.0, 28.02, 39.42), 3.3, 64)
	_add_box(bgrp, Vector3(26.0, 27.80, 40.3), Vector3(4.6, 0.44, 1.8), "floor_flagstone", true)
	# Retaining shaft walls (`x = 23.80`, `x = 28.20`, flush with `y = 28.00 m` Mesa rim + side parapets stopping north of Torana!)
	_add_box(bgrp, Vector3(23.80, 21.80, 29.8), Vector3(0.50, 12.4, 19.8), "band_brick", true)
	_add_box(bgrp, Vector3(28.20, 21.80, 29.8), Vector3(0.50, 12.4, 19.8), "band_brick", true)
	_add_box(bgrp, Vector3(23.80, 28.45, 29.6), Vector3(0.46, 0.90, 19.2), "marble", true)
	_add_box(bgrp, Vector3(28.20, 28.45, 29.6), Vector3(0.46, 0.90, 19.2), "marble", true)
	_add_box(bgrp, Vector3(26.0, 26.38, 19.85), Vector3(4.90, 5.56, 0.55), "band_brick", true)
	_add_box(bgrp, Vector3(26.0, 28.95, 19.85), Vector3(5.05, 0.45, 0.65), "marble", true)
	# Mesa-Crown Stairhead Torana Arch at `(26.0, 28.02, 40.0)`
	_add_box(bgrp, Vector3(23.95, 30.2, 40.0), Vector3(0.75, 4.4, 0.85), "marble", true)
	_add_box(bgrp, Vector3(28.05, 30.2, 40.0), Vector3(0.75, 4.4, 0.85), "marble", true)
	_add_box(bgrp, Vector3(26.0, 32.55, 40.0), Vector3(5.2, 0.72, 1.05), "marble", true)
	_add_box(bgrp, Vector3(26.0, 33.05, 40.0), Vector3(5.5, 0.34, 1.15), "teal_frieze", false)
	_spawn_sign_board(bgrp, "Mēsa Andar-Hōlh.", Vector3(26.0, 32.55, 40.62), 0.0)
	_spawn_lantern(bgrp, Vector3(23.95, 30.1, 40.55), true)
	_spawn_lantern(bgrp, Vector3(28.05, 30.1, 40.55), false)

	walk_audit_waypoints["mesa_basement_dock"] = Vector3(-20.0, 4.56, 81.5)
	walk_audit_waypoints["mesa_basement_lower_vault"] = Vector3(-20.0, 4.56, 60.0)
	walk_audit_waypoints["mesa_basement_upper_vault"] = Vector3(-14.0, 16.56, 0.0)
	walk_audit_waypoints["mesa_basement_top_stair"] = Vector3(22.5, 28.06, 40.6)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 2
	_spawn_placard(placards_root, "Mēsa Andar-Hōlh · Undercroft Vaults & Freight Dock", "Ground-Level Cart Dock (+4.5 m) & Sub-Observatory Vaults (+16.5 m)", Vector3(-20.0, 14.5, 84.0))


# ---------------------------------------------------------------------------
# Stepped Hillside Live/Work Terraces Above the Vault Gatehouse (`y = +11.52 m` & `y = +19.12 m`):
# Ties the Ground-Level Observatory Freight Portal organically up the SW sandstone cliff into the `+28 m` Mesa!
# ---------------------------------------------------------------------------
func _build_hillside_live_work_terraces(root: Node3D, _people_root: Node3D, placards_root: Node3D) -> void:
	# --- TIER I (`y = +11.52 m`): `sw_hillside_porter_lodge` (Aṇḍar-Kāval Hōḷ — Factors' & Porters' Live/Work Terrace) ---
	var y1: float = 11.52
	var t1_grp := _make_record_group(
		root, "sw_hillside_porter_lodge",
		"Andar-Kāval Hōlh — Hillside Vault-Factors' & Porters' Live/Work Lodge",
		"sw_hillside_lodge", Vector3.ZERO, 26.0, 22.0, 8.2, 1, true
	)
	# Continuous Terrace I stone deck (`x = -32.8..-9.8, z = 62.2..82.8`, top = `11.52 m`) + East Stair Landing + East Bridge (non-overlapping X seams!)
	_add_box(t1_grp, Vector3(-21.3, y1 - 0.22, 72.5), Vector3(23.0, 0.44, 20.6), "floor_flagstone", true)
	_add_box(t1_grp, Vector3(-8.29, y1 - 0.22, 69.1), Vector3(2.98, 0.44, 13.8), "floor_flagstone", true)
	_add_box(t1_grp, Vector3(-4.90, y1 - 0.22, 74.5), Vector3(3.76, 0.44, 3.4), "floor_flagstone", true)
	# Retaining battered banded-brick cheek walls anchoring Terrace I cleanly to the cliff & Forecourt (`x = -32.6` & `x = -6.9`)
	_add_box(t1_grp, Vector3(-32.4, 7.90, 72.5), Vector3(0.85, 7.24, 20.4), "band_brick", true)
	_add_box(t1_grp, Vector3(-7.1, 7.90, 68.7), Vector3(0.85, 7.24, 12.8), "band_brick", true)

	# Carved White-Marble Terrace I Balustrade (`z = 82.62` south overlook + non-overlapping side guards stopping at `z = 82.43`)
	_add_box(t1_grp, Vector3(-21.3, y1 + 0.48, 82.62), Vector3(23.0, 0.96, 0.34), "marble", true)
	_add_box(t1_grp, Vector3(-21.3, y1 + 1.00, 82.62), Vector3(23.1, 0.08, 0.44), "marble_warm", false)
	_add_box(t1_grp, Vector3(-9.85, y1 + 0.48, 79.31), Vector3(0.30, 0.96, 6.22), "marble", true)
	_add_box(t1_grp, Vector3(-9.85, y1 + 1.00, 79.31), Vector3(0.38, 0.08, 6.20), "marble_warm", false)
	_add_box(t1_grp, Vector3(-32.62, y1 + 0.48, 79.26), Vector3(0.34, 0.96, 6.32), "marble", true)
	_add_box(t1_grp, Vector3(-32.62, y1 + 1.00, 79.26), Vector3(0.42, 0.08, 6.30), "marble_warm", false)
	# Twin Corner Domed Chhatri Pavilions (`(-27.4, 11.52, 80.6)` & `(-12.2, 11.52, 80.6)`) framing the Vault Portal Crown while keeping West Stair approach clear!
	for ch_spec: Array in [[-27.4, "domeGold"], [-12.2, "domeTerracotta"]]:
		var chx: float = float(ch_spec[0])
		var dmat: String = str(ch_spec[1])
		for cx_p: float in [-1.15, 1.15]:
			for cz_p: float in [-1.15, 1.15]:
				interiors.add_articulated_column(t1_grp, Vector3(chx + cx_p, y1, 80.6 + cz_p), 0.16, 3.10, "marble", false)
		_add_box(t1_grp, Vector3(chx, y1 + 3.22, 80.6), Vector3(2.95, 0.28, 2.95), "marble", false)
		_add_dome(t1_grp, Vector3(chx, y1 + 3.36, 80.6), 1.38, 1.45, dmat)
		_spawn_lantern(t1_grp, Vector3(chx, y1 + 2.45, 80.6), chx < -20.0)

	# Outdoor Manifest & Assay Work-Loggia on Terrace I Promenade (`z = 77.6..80.4`)
	interiors.build_scholar_reading_table(t1_grp, Vector3(-25.2, y1 + 0.02, 78.6), 0.0, 2.5, 1.15, 1)
	interiors.build_palm_almanac_shelf(t1_grp, Vector3(-15.2, y1 + 0.02, 79.2), PI)
	interiors.build_water_jars_stand(t1_grp, Vector3(-13.2, y1 + 0.02, 79.2), PI)

	# Walkable Terrace I Live/Work Hall (`pos = (-20.5, 11.52, 68.4)`, `w = 17.6, d = 11.6, h = 7.16` -> roof deck at `y = +19.12 m`!)
	var p1_c := Vector3(-20.5, y1, 68.4)
	var w1: float = 17.6
	var d1: float = 11.6
	var h1: float = 7.16
	var wt1: float = 0.80
	var lodge := Node3D.new()
	lodge.name = "PorterLodgeShell"
	lodge.position = p1_c
	t1_grp.add_child(lodge)
	_add_box(lodge, Vector3(0.0, 0.07, 0.0), Vector3(w1, 0.14, d1), "wood_floor", true)
	_add_box(lodge, Vector3(0.0, h1 * 0.5, -d1 * 0.5 + wt1 * 0.5), Vector3(w1, h1, wt1), "brick", true)
	_add_box(lodge, Vector3(-w1 * 0.5 + wt1 * 0.5, h1 * 0.5, 0.0), Vector3(wt1, h1, d1 - wt1 * 2.0), "band_brick", true)
	_add_box(lodge, Vector3(w1 * 0.5 - wt1 * 0.5, h1 * 0.5, 0.0), Vector3(wt1, h1, d1 - wt1 * 2.0), "band_brick", true)
	# South Front Wall (`+Z`) with `3.8 m x 4.0 m` Arched Portal (`x_loc = -1.9..+1.9` -> `world x = -22.4..-18.6, z = 74.2`)
	_add_box(lodge, Vector3(-5.35, h1 * 0.5, d1 * 0.5 - wt1 * 0.5), Vector3(6.9, h1, wt1), "band_brick", true)
	_add_box(lodge, Vector3(5.35, h1 * 0.5, d1 * 0.5 - wt1 * 0.5), Vector3(6.9, h1, wt1), "band_brick", true)
	_add_box(lodge, Vector3(0.0, 5.65, d1 * 0.5 - wt1 * 0.5), Vector3(3.8, 3.02, wt1 - 0.02), "marble", true)
	_add_box(lodge, Vector3(0.0, h1 - 0.32, d1 * 0.5 + 0.06), Vector3(w1 + 0.2, 0.42, 0.18), "teal_frieze", false)
	_spawn_sign_board(lodge, "Andar-Kāval Hōlh.", Vector3(0.0, 4.82, d1 * 0.5 + 0.14), 0.0)
	_register_portal_door(t1_grp, "hillside_porter_lodge_door", "Hillside Factors' & Porters' Lodge Door", p1_c + Vector3(0.0, 0.04, d1 * 0.5 - wt1 * 0.5), 0.0, 3.60, 3.85)
	interiors.add_room_shell_trim(lodge, w1, d1, h1 - 0.06, wt1, 3.8, 0.0, 5, false)
	# Projecting Carved Rosewood Jharokha Windows on South Facade + Patterned Jimjam Brick Chimney!
	for sx_j: float in [-5.35, 5.35]:
		_add_box(lodge, Vector3(sx_j, 2.85, d1 * 0.5 + 0.08), Vector3(3.2, 1.95, 0.10), "lit_window", false)
		_add_box(lodge, Vector3(sx_j, 1.78, d1 * 0.5 + 0.20), Vector3(3.6, 0.16, 0.38), "marble_warm", false)
		_add_box(lodge, Vector3(sx_j, 3.98, d1 * 0.5 + 0.34), Vector3(3.8, 0.22, 0.68), "timber_dark", false)
	_add_cyl(lodge, Vector3(-7.2, h1 + 2.1, -4.4), 0.44, 0.58, 3.6, 10, "shaft_diamond", true)
	_add_cyl(lodge, Vector3(-7.2, h1 + 3.98, -4.4), 0.54, 0.46, 0.24, 10, "marble", false)

	# Lodge Interior Furnishings: Hearth, Rugs, Work Table, Wardrobes & 6 Real 3D Beds (`4` Canopy Beds + `2` Takht Divans)!
	interiors.add_bordered_rug(lodge, Vector3(0.0, 0.14, 0.8), 4.8, 6.4, 0.0, "rug_saffron")
	interiors.build_banded_brick_hearth(lodge, Vector3(0.0, 0.14, -d1 * 0.5 + wt1 + 0.28), 0.0, h1 - 0.35, dynamic_fire_lights)
	for bx1: float in [-6.5, -3.5, 3.5, 6.5]:
		interiors.build_canopy_bed(lodge, Vector3(bx1, 0.14, -3.1), 0.0, "robe_saffron" if bx1 < 0.0 else "robe_crimson", "silk_turquoise")
	interiors.build_takht_divan(lodge, Vector3(-6.4, 0.14, 2.4), PI * 0.5)
	interiors.build_takht_divan(lodge, Vector3(6.4, 0.14, 2.4), -PI * 0.5)
	interiors.build_scholar_reading_table(lodge, Vector3(3.4, 0.14, 1.6), 0.0, 2.4, 1.15, 0)
	interiors.build_refectory_trestle_table(lodge, Vector3(-3.4, 0.14, 1.6), 0.0, 2.6, 1.10)
	interiors.build_teak_almirah(lodge, Vector3(-7.5, 0.14, -0.3), PI * 0.5)
	interiors.build_teak_almirah(lodge, Vector3(7.5, 0.14, -0.3), -PI * 0.5)
	interiors.build_brass_chandelier(lodge, Vector3(-3.8, h1 - 0.55, 0.6), 2.3, 0.68, interior_lights, 1.70, true)
	interiors.build_brass_chandelier(lodge, Vector3(3.8, h1 - 0.55, 0.6), 2.3, 0.68, interior_lights, 1.60, false)
	# the factors' and porters' sleeping loft over the back half (the almirah stands under its stair's top)
	_build_sleeping_loft(lodge, "lodge", "robe_saffron", "robe_crimson")

	# --- TIER II (`y = +19.12 m`): `sw_hillside_artisan_ateliers` (Giḷāsu-Śilpi Hōḷ — Opticians' & Ephemeris Artisans' Live/Work Terrace) ---
	var y2: float = 19.12
	var t2_grp := _make_record_group(
		root, "sw_hillside_artisan_ateliers",
		"Gilhāsu-Shilpi Hōlh — Hillside Opticians' & Ephemeris Artisans' Live/Work Terrace",
		"sw_hillside_atelier", Vector3.ZERO, 25.4, 24.0, 9.4, 1, true
	)
	# Continuous Terrace II stone deck (`x = -29.6..-7.4, z = 50.4..74.2`, top = `19.12 m`) + West Stair Landing (non-overlapping X seam!)
	_add_box(t2_grp, Vector3(-18.5, y2 - 0.22, 62.3), Vector3(22.2, 0.44, 23.8), "marble", true)
	_add_box(t2_grp, Vector3(-31.11, y2 - 0.22, 58.0), Vector3(2.98, 0.44, 15.2), "marble", true)
	# Solid masonry sub-plinth under the northern Atelier footprint (`z = 50.6..62.6, y = 11.40..18.90`) + cliff headwall (`x = -29.8..-11.2`, leaving Upper East Stair at `x = -10.3..-7.5` 100% clear!)
	_add_box(t2_grp, Vector3(-20.0, 15.15, 56.6), Vector3(24.8, 7.50, 12.2), "band_brick", true)
	_add_box(t2_grp, Vector3(-20.5, 23.56, 49.6), Vector3(18.6, 8.92, 2.8), "rubble", true)
	# Carved White-Marble Sundial Roof-Terrace Balustrade (`z = 74.02` south edge + non-overlapping stairwell guard stopping at `z = 73.84`)
	_add_box(t2_grp, Vector3(-19.6, y2 + 0.48, 74.02), Vector3(20.1, 0.96, 0.32), "marble", true)
	_add_box(t2_grp, Vector3(-19.6, y2 + 1.00, 74.02), Vector3(20.2, 0.08, 0.42), "marble_warm", false)
	_add_box(t2_grp, Vector3(-29.55, y2 + 0.48, 69.72), Vector3(0.30, 0.96, 8.24), "marble", true)
	_add_box(t2_grp, Vector3(-29.55, y2 + 1.00, 69.72), Vector3(0.38, 0.08, 8.22), "marble_warm", false)
	# Inlaid Radial Sunray Courtyard Disc + Brass Equatorial Calibration Sundial & Terracotta Planters (`(-20.0, 19.13, 68.4)`)
	interiors.add_uv_disc(t2_grp, Vector3(-20.0, y2 + 0.015, 68.4), 3.8, 28, "sunray_disc")
	_add_cyl(t2_grp, Vector3(-20.0, y2 + 0.48, 68.4), 0.34, 0.44, 0.92, 12, "marble_warm", true)
	interiors._torus(t2_grp, Vector3(-20.0, y2 + 1.32, 68.4), 0.36, 0.40, "brass", Vector3(0.42, 0.0, 0.0))
	interiors._torus(t2_grp, Vector3(-20.0, y2 + 1.32, 68.4), 0.32, 0.35, "gilt_bronze", Vector3(0.0, 0.0, PI * 0.5))
	for px_pl: float in [-26.2, -13.8]:
		_add_box(t2_grp, Vector3(px_pl, y2 + 0.28, 72.8), Vector3(1.8, 0.52, 1.2), "terracotta_pot", true)
		_add_dome(t2_grp, Vector3(px_pl, y2 + 0.56, 72.8), 0.72, 0.65, "verdigris")
		_spawn_lantern(t2_grp, Vector3(px_pl, y2 + 1.02, 73.95), px_pl > -20.0)

	# Walkable Twin-Domed Artisan Live/Work Pavilion (`pos = (-20.0, 19.12, 56.5)`, `w = 17.2, d = 11.4, h = 6.6` -> cornice `25.95 m`, domes `28.4 m`!)
	var p2_c := Vector3(-20.0, y2, 56.5)
	var w2: float = 17.2
	var d2: float = 11.4
	var h2: float = 6.60
	var wt2: float = 0.80
	var atel := Node3D.new()
	atel.name = "ArtisanAtelierShell"
	atel.position = p2_c
	t2_grp.add_child(atel)
	_add_box(atel, Vector3(0.0, 0.07, 0.0), Vector3(w2, 0.14, d2), "interior_paving", true)
	_add_box(atel, Vector3(0.0, h2 * 0.5, -d2 * 0.5 + wt2 * 0.5), Vector3(w2, h2, wt2), "brick", true)
	_add_box(atel, Vector3(-w2 * 0.5 + wt2 * 0.5, h2 * 0.5, 0.0), Vector3(wt2, h2, d2 - wt2 * 2.0), "brick_ochre", true)
	_add_box(atel, Vector3(w2 * 0.5 - wt2 * 0.5, h2 * 0.5, 0.0), Vector3(wt2, h2, d2 - wt2 * 2.0), "brick_ochre", true)
	_add_box(atel, Vector3(-5.25, h2 * 0.5, d2 * 0.5 - wt2 * 0.5), Vector3(6.7, h2, wt2), "band_brick", true)
	_add_box(atel, Vector3(5.25, h2 * 0.5, d2 * 0.5 - wt2 * 0.5), Vector3(6.7, h2, wt2), "band_brick", true)
	_add_box(atel, Vector3(0.0, 5.35, d2 * 0.5 - wt2 * 0.5), Vector3(3.8, 2.50, wt2 - 0.02), "marble", true)
	_add_box(atel, Vector3(0.0, h2 + 0.24, 0.0), Vector3(w2 + 0.8, 0.48, d2 + 0.8), "marble", true)
	_add_dome(atel, Vector3(-4.8, h2 + 0.48, 0.0), 2.75, 2.35, "domeSlate")
	_add_dome(atel, Vector3(4.8, h2 + 0.48, 0.0), 2.75, 2.35, "domeGold")
	_spawn_sign_board(atel, "Gilhāsu-Shilpi Hōlh.", Vector3(0.0, 4.65, d2 * 0.5 + 0.14), 0.0)
	_register_portal_door(t2_grp, "hillside_artisan_door", "Hillside Opticians' Atelier Door", p2_c + Vector3(0.0, 0.04, d2 * 0.5 - wt2 * 0.5), 0.0, 3.60, 3.85)
	interiors.add_room_shell_trim(atel, w2, d2, h2 - 0.06, wt2, 3.8, 0.0, 5, true)
	for sx_a: float in [-5.25, 5.25]:
		_add_box(atel, Vector3(sx_a, 2.75, d2 * 0.5 + 0.07), Vector3(3.1, 1.90, 0.09), "lit_window", false)
		_add_box(atel, Vector3(sx_a, 1.70, d2 * 0.5 + 0.18), Vector3(3.5, 0.15, 0.34), "marble", false)

	# Atelier Interior Furnishings: Live-Studio Lens/Ephemeris Worktables + Bookcase + Hearth + 4 Silk Canopy Beds!
	interiors.add_bordered_rug(atel, Vector3(-3.8, 0.14, 1.5), 3.8, 4.2, 0.0, "rug_indigo")
	interiors.add_bordered_rug(atel, Vector3(3.8, 0.14, 1.5), 3.8, 4.2, 0.0, "rug_crimson")
	interiors.build_banded_brick_hearth(atel, Vector3(0.0, 0.14, -d2 * 0.5 + wt2 + 0.28), 0.0, h2 - 0.30, dynamic_fire_lights)
	for bx2: float in [-6.3, -3.4, 3.4, 6.3]:
		interiors.build_canopy_bed(atel, Vector3(bx2, 0.14, -2.9), 0.0, "robe_indigo" if bx2 < 0.0 else "silk_rose", "silk_turquoise")
	interiors.build_carved_jali_screen(atel, Vector3(-2.0, 0.14, -2.6), 0.15)
	interiors.build_carved_jali_screen(atel, Vector3(2.0, 0.14, -2.6), -0.15)
	interiors.build_sunray_table(atel, Vector3(-4.2, 0.14, 1.7))
	interiors.build_scholar_reading_table(atel, Vector3(4.2, 0.14, 1.7), 0.0, 2.4, 1.15, 1)
	interiors.build_longsong_bookcase(atel, Vector3(-7.45, 0.14, 1.8), PI * 0.5, 3.1, 3.35, 0.52, false, 0.0, true)
	interiors.build_teak_almirah(atel, Vector3(7.45, 0.14, -1.6), -PI * 0.5)
	interiors.build_brass_chandelier(atel, Vector3(-4.0, h2 - 0.52, 0.7), 2.2, 0.65, interior_lights, 1.75, true)
	interiors.build_brass_chandelier(atel, Vector3(4.0, h2 - 0.52, 0.7), 2.2, 0.65, interior_lights, 1.65, false)
	_build_sleeping_loft(atel, "atelier", "robe_indigo", "silk_rose")

	# --- CONTINUOUS ZIGZAG HILLSIDE MARBLE STAIRWAYS (`+4.52 m Forecourt -> +11.52 m Terrace I -> +19.12 m Terrace II -> +28.03 m Mesa`) ---
	var hs_grp := Node3D.new()
	hs_grp.name = "HillsideTerraceStairs"
	root.add_child(hs_grp)
	# 1. Lower East Stair (`~30.2 deg`): Forecourt `(-8.3, 4.52, 87.8)` -> Terrace I Landing `(-8.3, 11.52, 75.95)`
	_build_straight_stair_flight(hs_grp, Vector3(-8.3, 4.52, 87.8), Vector3(-8.3, y1, 75.95), 2.8, 40)
	# 2. Middle West Stair (`~29.5 deg`): Terrace I `(-31.1, 11.52, 78.8)` -> Terrace II Sundial Courtyard `(-31.1, 19.12, 65.6)`
	_build_straight_stair_flight(hs_grp, Vector3(-31.1, y1, 78.8), Vector3(-31.1, y2, 65.6), 2.6, 44)
	# 3. Upper East Stair (`~30.0 deg`): Terrace II `(-8.9, 19.12, 65.6)` -> Mesa Crown Plaza `(-8.9, 28.03, 50.55)` + flush Mesa landing!
	_build_straight_stair_flight(hs_grp, Vector3(-8.9, y2, 65.6), Vector3(-8.9, 28.03, 50.55), 2.8, 50)
	_add_box(hs_grp, Vector3(-8.9, 27.81, 48.8), Vector3(4.2, 0.44, 3.6), "floor_flagstone", true)

	walk_audit_waypoints["hillside_terrace_1"] = Vector3(-20.5, y1 + 0.16, 69.5)
	walk_audit_waypoints["hillside_terrace_2"] = Vector3(-20.0, y2 + 0.16, 57.5)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 2
	_spawn_placard(placards_root, "Andar-Kāval & Gilhāsu-Shilpi Terraces", "Stepped Hillside Live/Work Lodges Above the Vault (+11.5 m & +19.1 m)", Vector3(-20.0, 29.8, 66.0))

	# --- MIRROR EAST STEPWELL-SCARP LIVE/WORK TERRACES (`x = +8.3..+32.8`, `+11.52 m` & `+19.12 m`, `HM-13` Historian Cell & `PN-08` Telegraph!) ---
	var et1_grp := _make_record_group(
		root, "sw_east_scribe_terrace",
		"Patti-Ezhutthu Hōlh — East Scarp Folio-Scribes' & Engravers' Live/Work Lodge",
		"sw_hillside_lodge", Vector3.ZERO, 26.0, 22.0, 8.2, 1, true
	)
	_add_box(et1_grp, Vector3(21.3, y1 - 0.22, 72.5), Vector3(23.0, 0.44, 20.6), "floor_flagstone", true)
	_add_box(et1_grp, Vector3(8.29, y1 - 0.22, 69.1), Vector3(2.98, 0.44, 13.8), "floor_flagstone", true)
	_add_box(et1_grp, Vector3(4.90, y1 - 0.22, 74.5), Vector3(3.76, 0.44, 3.4), "floor_flagstone", true)
	_add_box(et1_grp, Vector3(32.4, 7.90, 72.5), Vector3(0.85, 7.24, 20.4), "band_brick", true)
	_add_box(et1_grp, Vector3(7.1, 7.90, 68.7), Vector3(0.85, 7.24, 12.8), "band_brick", true)
	_add_box(et1_grp, Vector3(21.3, y1 + 0.48, 82.62), Vector3(23.0, 0.96, 0.34), "marble", true)
	_add_box(et1_grp, Vector3(21.3, y1 + 1.00, 82.62), Vector3(23.1, 0.08, 0.44), "marble_warm", false)
	_add_box(et1_grp, Vector3(9.85, y1 + 0.48, 79.31), Vector3(0.30, 0.96, 6.22), "marble", true)
	_add_box(et1_grp, Vector3(9.85, y1 + 1.00, 79.31), Vector3(0.38, 0.08, 6.20), "marble_warm", false)
	_add_box(et1_grp, Vector3(32.62, y1 + 0.48, 79.26), Vector3(0.34, 0.96, 6.32), "marble", true)
	_add_box(et1_grp, Vector3(32.62, y1 + 1.00, 79.26), Vector3(0.42, 0.08, 6.30), "marble_warm", false)
	for ech_spec: Array in [[12.2, "domeTerracotta"], [27.4, "verdigris"]]:
		var echx: float = float(ech_spec[0])
		var edmat: String = str(ech_spec[1])
		for ecx_p: float in [-1.15, 1.15]:
			for ecz_p: float in [-1.15, 1.15]:
				interiors.add_articulated_column(et1_grp, Vector3(echx + ecx_p, y1, 80.6 + ecz_p), 0.16, 3.10, "marble", false)
		_add_box(et1_grp, Vector3(echx, y1 + 3.22, 80.6), Vector3(2.95, 0.28, 2.95), "marble", false)
		_add_dome(et1_grp, Vector3(echx, y1 + 3.36, 80.6), 1.38, 1.45, edmat)
		_spawn_lantern(et1_grp, Vector3(echx, y1 + 2.45, 80.6), echx > 20.0)

	var ep1_c := Vector3(20.5, y1, 68.4)
	var elodge := Node3D.new()
	elodge.name = "EastScribeLodgeShell"
	elodge.position = ep1_c
	et1_grp.add_child(elodge)
	_add_box(elodge, Vector3(0.0, 0.07, 0.0), Vector3(w1, 0.14, d1), "wood_floor", true)
	_add_box(elodge, Vector3(0.0, h1 * 0.5, -d1 * 0.5 + wt1 * 0.5), Vector3(w1, h1, wt1), "brick", true)
	_add_box(elodge, Vector3(-w1 * 0.5 + wt1 * 0.5, h1 * 0.5, 0.0), Vector3(wt1, h1, d1 - wt1 * 2.0), "band_brick", true)
	_add_box(elodge, Vector3(w1 * 0.5 - wt1 * 0.5, h1 * 0.5, 0.0), Vector3(wt1, h1, d1 - wt1 * 2.0), "band_brick", true)
	_add_box(elodge, Vector3(-5.35, h1 * 0.5, d1 * 0.5 - wt1 * 0.5), Vector3(6.9, h1, wt1), "band_brick", true)
	_add_box(elodge, Vector3(5.35, h1 * 0.5, d1 * 0.5 - wt1 * 0.5), Vector3(6.9, h1, wt1), "band_brick", true)
	_add_box(elodge, Vector3(0.0, 5.65, d1 * 0.5 - wt1 * 0.5), Vector3(3.8, 3.02, wt1 - 0.02), "marble", true)
	_add_box(elodge, Vector3(0.0, h1 - 0.32, d1 * 0.5 + 0.06), Vector3(w1 + 0.2, 0.42, 0.18), "teal_frieze", false)
	_spawn_sign_board(elodge, "Patti-Ezhutthu Hōlh.", Vector3(0.0, 4.82, d1 * 0.5 + 0.14), 0.0)
	_register_portal_door(et1_grp, "east_scribe_lodge_door", "East Scarp Folio-Scribes' Lodge Door", ep1_c + Vector3(0.0, 0.04, d1 * 0.5 - wt1 * 0.5), 0.0, 3.60, 3.85)
	for esx_j: float in [-5.35, 5.35]:
		_add_box(elodge, Vector3(esx_j, 2.85, d1 * 0.5 + 0.08), Vector3(3.2, 1.95, 0.10), "lit_window", false)
		_add_box(elodge, Vector3(esx_j, 1.78, d1 * 0.5 + 0.20), Vector3(3.6, 0.16, 0.38), "marble_warm", false)
	interiors.add_bordered_rug(elodge, Vector3(0.0, 0.14, 0.8), 4.8, 6.4, 0.0, "rug_crimson")
	interiors.build_banded_brick_hearth(elodge, Vector3(0.0, 0.14, -d1 * 0.5 + wt1 + 0.28), 0.0, h1 - 0.35, dynamic_fire_lights)
	for ebx1: float in [-6.5, -3.5, 3.5, 6.5]:
		interiors.build_canopy_bed(elodge, Vector3(ebx1, 0.14, -3.1), 0.0, "robe_indigo" if ebx1 < 0.0 else "robe_saffron", "silk_turquoise")
	interiors.build_takht_divan(elodge, Vector3(-6.4, 0.14, 2.4), PI * 0.5)
	interiors.build_takht_divan(elodge, Vector3(6.4, 0.14, 2.4), -PI * 0.5)
	interiors.build_scholar_reading_table(elodge, Vector3(-3.4, 0.14, 1.6), 0.0, 2.4, 1.15, 0)
	interiors.build_scholar_reading_table(elodge, Vector3(3.4, 0.14, 1.6), 0.0, 2.4, 1.15, 1)
	interiors.build_palm_almanac_shelf(elodge, Vector3(-7.5, 0.14, -0.3), PI * 0.5)
	interiors.build_palm_almanac_shelf(elodge, Vector3(7.5, 0.14, -0.3), -PI * 0.5)
	interiors.build_brass_chandelier(elodge, Vector3(0.0, h1 - 0.55, 0.6), 2.4, 0.68, interior_lights, 1.70, true)
	_build_sleeping_loft(elodge, "lodge", "robe_indigo", "robe_saffron")

	# Ground-Level Vaulted Royal Almanac Print Shop (`y = +4.52 m`, beneath `sw_east_scribe_terrace` `11.08 m` slab!)
	_build_terrace_ground_print_shop(root, Vector3(21.2, 4.52, 76.2))

	# East Tier II (`y = +19.12 m`): `sw_historian_telegraph_atelier` (`HM-13` Historian Long-Count Cell & `PN-08` Pioneers Telegraph Repeater!)
	var et2_grp := _make_record_group(
		root, "sw_historian_telegraph_atelier",
		"Kāla-Tanti Hōlh — Order of Historians Archive Cell & Pioneers Pass Telegraph Repeater",
		"sw_hillside_atelier", Vector3.ZERO, 25.4, 24.0, 9.4, 1, true
	)
	_add_box(et2_grp, Vector3(18.5, y2 - 0.22, 62.3), Vector3(22.2, 0.44, 23.8), "marble", true)
	_add_box(et2_grp, Vector3(31.11, y2 - 0.22, 58.0), Vector3(2.98, 0.44, 15.2), "marble", true)
	_add_box(et2_grp, Vector3(20.0, 15.15, 56.6), Vector3(24.8, 7.50, 12.2), "band_brick", true)
	_add_box(et2_grp, Vector3(20.5, 23.56, 49.6), Vector3(18.6, 8.92, 2.8), "rubble", true)
	_add_box(et2_grp, Vector3(19.6, y2 + 0.48, 74.02), Vector3(20.1, 0.96, 0.32), "marble", true)
	_add_box(et2_grp, Vector3(19.6, y2 + 1.00, 74.02), Vector3(20.2, 0.08, 0.42), "marble_warm", false)
	_add_box(et2_grp, Vector3(29.55, y2 + 0.48, 69.72), Vector3(0.30, 0.96, 8.24), "marble", true)
	_add_box(et2_grp, Vector3(29.55, y2 + 1.00, 69.72), Vector3(0.38, 0.08, 8.22), "marble_warm", false)

	# `PN-08` Pioneers Pass Brass Telegraph & Heliograph Repeater Station on South Overlook `(20.0, 19.12, 70.2)`!
	_add_box(et2_grp, Vector3(20.0, y2 + 0.32, 70.2), Vector3(2.2, 0.60, 1.8), "basalt_plinth", true)
	_add_cyl(et2_grp, Vector3(20.0, y2 + 3.10, 70.2), 0.12, 0.16, 5.2, 10, "timber_dark", false)
	_add_box(et2_grp, Vector3(20.0, y2 + 5.15, 70.2), Vector3(2.4, 0.12, 0.16), "timber_warm", false)
	for ins_x: float in [-0.95, -0.35, 0.35, 0.95]:
		_add_cyl(et2_grp, Vector3(20.0 + ins_x, y2 + 5.32, 70.2), 0.06, 0.07, 0.22, 8, "marble", false)
	_add_cyl(et2_grp, Vector3(20.0, y2 + 1.15, 69.6), 0.32, 0.32, 0.10, 14, "brass", false)
	_add_orrery_rod(et2_grp, Vector3(20.0, y2 + 5.38, 70.2), Vector3(36.0, 11.2, 148.0), 0.018, "brass_dark", 6)

	var ep2_c := Vector3(20.0, y2, 56.5)
	var eatel := Node3D.new()
	eatel.name = "HistorianTelegraphShell"
	eatel.position = ep2_c
	et2_grp.add_child(eatel)
	_add_box(eatel, Vector3(0.0, 0.07, 0.0), Vector3(w2, 0.14, d2), "interior_paving", true)
	_add_box(eatel, Vector3(0.0, h2 * 0.5, -d2 * 0.5 + wt2 * 0.5), Vector3(w2, h2, wt2), "brick", true)
	_add_box(eatel, Vector3(-w2 * 0.5 + wt2 * 0.5, h2 * 0.5, 0.0), Vector3(wt2, h2, d2 - wt2 * 2.0), "brick_ochre", true)
	_add_box(eatel, Vector3(w2 * 0.5 - wt2 * 0.5, h2 * 0.5, 0.0), Vector3(wt2, h2, d2 - wt2 * 2.0), "brick_ochre", true)
	_add_box(eatel, Vector3(-5.25, h2 * 0.5, d2 * 0.5 - wt2 * 0.5), Vector3(6.7, h2, wt2), "band_brick", true)
	_add_box(eatel, Vector3(5.25, h2 * 0.5, d2 * 0.5 - wt2 * 0.5), Vector3(6.7, h2, wt2), "band_brick", true)
	_add_box(eatel, Vector3(0.0, 5.35, d2 * 0.5 - wt2 * 0.5), Vector3(3.8, 2.50, wt2 - 0.02), "marble", true)
	_add_box(eatel, Vector3(0.0, h2 + 0.24, 0.0), Vector3(w2 + 0.8, 0.48, d2 + 0.8), "marble", true)
	_add_dome(eatel, Vector3(-4.8, h2 + 0.48, 0.0), 2.75, 2.35, "verdigris")
	_add_dome(eatel, Vector3(4.8, h2 + 0.48, 0.0), 2.75, 2.35, "domeGold")
	_spawn_sign_board(eatel, "Kāla-Tanti Hōlh.", Vector3(0.0, 4.65, d2 * 0.5 + 0.14), 0.0)
	_register_portal_door(et2_grp, "east_historian_door", "Historian & Telegraph Atelier Door", ep2_c + Vector3(0.0, 0.04, d2 * 0.5 - wt2 * 0.5), 0.0, 3.60, 3.85)
	for esx_a: float in [-5.25, 5.25]:
		_add_box(eatel, Vector3(esx_a, 2.75, d2 * 0.5 + 0.07), Vector3(3.1, 1.90, 0.09), "lit_window", false)
		_add_box(eatel, Vector3(esx_a, 1.70, d2 * 0.5 + 0.18), Vector3(3.5, 0.15, 0.34), "marble", false)
	interiors.add_bordered_rug(eatel, Vector3(0.0, 0.14, 1.5), 5.6, 4.2, 0.0, "rug_saffron")
	interiors.build_banded_brick_hearth(eatel, Vector3(0.0, 0.14, -d2 * 0.5 + wt2 + 0.28), 0.0, h2 - 0.30, dynamic_fire_lights)
	for ebx2: float in [-6.3, -3.4, 3.4, 6.3]:
		interiors.build_canopy_bed(eatel, Vector3(ebx2, 0.14, -2.9), 0.0, "robe_saffron" if ebx2 < 0.0 else "robe_crimson", "silk_turquoise")
	interiors.build_scholar_reading_table(eatel, Vector3(-4.0, 0.14, 1.7), 0.0, 2.4, 1.15, 0)
	interiors.build_scholar_reading_table(eatel, Vector3(4.0, 0.14, 1.7), 0.0, 2.4, 1.15, 1)
	interiors.build_teak_almirah(eatel, Vector3(-7.45, 0.14, 1.8), PI * 0.5)
	interiors.build_palm_almanac_shelf(eatel, Vector3(7.45, 0.14, -1.6), -PI * 0.5)
	interiors.build_brass_chandelier(eatel, Vector3(0.0, h2 - 0.52, 0.7), 2.3, 0.65, interior_lights, 1.75, true)
	_build_sleeping_loft(eatel, "atelier", "robe_saffron", "robe_crimson")

	var ehs_grp := Node3D.new()
	ehs_grp.name = "EastHillsideTerraceStairs"
	root.add_child(ehs_grp)
	_build_straight_stair_flight(ehs_grp, Vector3(8.3, 4.52, 87.8), Vector3(8.3, y1, 75.95), 2.8, 40)
	_build_straight_stair_flight(ehs_grp, Vector3(31.1, y1, 78.8), Vector3(31.1, y2, 65.6), 2.6, 44)
	_build_straight_stair_flight(ehs_grp, Vector3(8.9, y2, 65.6), Vector3(8.9, 28.03, 50.55), 2.8, 50)
	_add_box(ehs_grp, Vector3(8.9, 27.81, 48.8), Vector3(4.2, 0.44, 3.6), "floor_flagstone", true)

	walk_audit_waypoints["east_terrace_1"] = Vector3(20.5, y1 + 0.16, 69.5)
	walk_audit_waypoints["east_terrace_2"] = Vector3(20.0, y2 + 0.16, 57.5)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 2
	_spawn_placard(placards_root, "Patti-Ezhutthu & Kāla-Tanti Terraces", "East Scarp Scribe Hall, HM-13 Historian Cell & PN-08 Telegraph (+11.5 m & +19.1 m)", Vector3(20.0, 29.8, 66.0))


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
		"Cloister of the Synodical Scholars (Kauntavan Hōlh)",
		"Kauntavan Hōlh.",
		Vector3(-40.5, mesa_y, 8.0),
		PI * 0.5, # Portal faces +X across a 14 m open Mesa courtyard toward the Tower!
		"domeTerracotta",
		true
	)
	_spawn_placard(placards_root, "Kauntavan Hōlh — Scholars' Residence", "Walkable Dormitory & Study Cells", Vector3(-40.5, mesa_y + 13.5, 8.0))

	# EAST MESA WING (`x = +40.5, y = +28.0, z = +8.0`): WALKABLE *VISITOR & ENVOY GUESTHOUSE*!
	_build_walkable_residence_wing(
		root, people_root,
		"sw_visitor_residence",
		"Pilgrim & Envoy Residence Hall (Gestu-Van Hōlh)",
		"Gestu-Van Hōlh.",
		Vector3(40.5, mesa_y, 8.0),
		-PI * 0.5, # Portal faces -X across a 14 m open Mesa courtyard toward the Tower!
		"verdigris",
		false
	)
	_spawn_placard(placards_root, "Gestu-Van Hōlh — Visitor Residence", "Walkable Guesthouse & Refectory", Vector3(40.5, mesa_y + 13.5, 8.0))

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


## a hall's sleeping loft (`sw_beds.gd`): a timber deck across its back half on a front beam and columns, left open
## round the hearth's chimney breast, a rail along its edge, a stair along the right-hand wall, and the bunks. `parent`
## is the hall's own frame (+Z toward its portal)
func _build_sleeping_loft(parent: Node3D, kind: String, quilt_lo: String, quilt_hi: String) -> void:
	var L: Dictionary = SkywatchBeds.LOFTS[kind]
	var ix: float = float(L["in_x"])
	var bz: float = float(L["back_z"])
	var fz: float = float(L["front_z"])
	var top: float = float(L["top"])
	var fl: float = float(L["floor"])
	var dt: float = SkywatchBeds.DECK_T
	var nx: float = SkywatchBeds.NOTCH_X
	var sx0: float = float(L["stair_x0"])
	var s_top_z: float = float(L["stair_top_z"])
	var s_foot_z: float = float(L["stair_foot_z"])
	var well: bool = str(L["stair"]) == "well"
	var lf := Node3D.new()
	lf.name = "SleepingLoft"
	parent.add_child(lf)
	var dy: float = top - dt * 0.5
	# the deck, in pieces: the left wing, the middle in front of the chimney breast, the right wing (round the well)
	_add_box(lf, Vector3((-ix - nx) * 0.5, dy, (bz + fz) * 0.5), Vector3(ix - nx, dt, fz - bz), "wood_floor", true)
	_add_box(lf, Vector3(0.0, dy, (bz + 0.62 + fz) * 0.5), Vector3(nx * 2.0, dt, fz - bz - 0.62), "wood_floor", true)
	if well:
		_add_box(lf, Vector3((nx + sx0) * 0.5, dy, (bz + fz) * 0.5), Vector3(sx0 - nx, dt, fz - bz), "wood_floor", true)
		_add_box(lf, Vector3((sx0 + ix) * 0.5, dy, (bz + s_top_z) * 0.5), Vector3(ix - sx0, dt, s_top_z - bz), "wood_floor", true)
	else:
		_add_box(lf, Vector3((nx + ix) * 0.5, dy, (bz + fz) * 0.5), Vector3(ix - nx, dt, fz - bz), "wood_floor", true)
	# the front beam, the ledgers on the walls, and the columns down to the floor
	var beam_y: float = top - dt - 0.16
	_add_box(lf, Vector3(0.0, beam_y, fz - 0.12), Vector3(ix * 2.0, 0.32, 0.24), "timber_dark", true)
	_add_box(lf, Vector3(0.0, beam_y, bz + 0.08), Vector3(ix * 2.0, 0.32, 0.16), "timber_dark", false)
	for wx: float in [-ix + 0.08, ix - 0.08]:
		_add_box(lf, Vector3(wx, beam_y, (bz + fz) * 0.5), Vector3(0.16, 0.32, fz - bz), "timber_dark", false)
	var col_h: float = top - dt - 0.32 - fl
	var cols: Array = [-7.2, -3.2, 0.0, 3.2, 7.2] if kind == "residence" else [-6.0, -2.0, 2.0, 6.0]
	for cx: float in cols:
		_add_box(lf, Vector3(cx, fl + col_h * 0.5, fz - 0.12), Vector3(0.22, col_h, 0.22), "timber_teak", true)
		_add_box(lf, Vector3(cx, top - dt - 0.40, fz - 0.12), Vector3(0.62, 0.14, 0.30), "timber_warm", false)
	# the rail along the deck's edge (and round the well), open where the stair lands
	var rail_end: float = sx0 - 0.05
	_build_loft_rail(lf, Vector3(-ix, top, fz - 0.04), Vector3(rail_end, top, fz - 0.04))
	if well:
		_build_loft_rail(lf, Vector3(sx0 - 0.04, top, fz), Vector3(sx0 - 0.04, top, s_top_z))
	# the stair along the right-hand wall: open timber treads on two stringers, a smooth ramp to walk on, a handrail
	var sw: float = ix - sx0
	var scx: float = (sx0 + ix) * 0.5
	var rise: float = top - fl
	var n_st: int = SkywatchBeds.treads(kind)
	for i: int in range(n_st):
		var t_i: float = (float(i) + 0.5) / float(n_st)
		var ty: float = fl + rise * float(i + 1) / float(n_st) - 0.03
		var tz: float = lerpf(s_foot_z, s_top_z, t_i)
		_add_box(lf, Vector3(scx, ty, tz), Vector3(sw - 0.06, 0.06, absf(s_top_z - s_foot_z) / float(n_st) + 0.04), "timber_warm", false)
	_add_walk_ramp(lf, Vector3(scx, fl, s_foot_z), Vector3(scx, top, s_top_z), sw - 0.06, "timber_warm", false)
	for strx: float in [sx0 + 0.03, ix - 0.03]:
		_add_slant_bar(lf, Vector3(strx, fl + 0.05, s_foot_z), Vector3(strx, top - 0.05, s_top_z), 0.06, 0.26, "timber_dark")
	_add_slant_bar(lf, Vector3(sx0 - 0.02, fl + 0.95, s_foot_z), Vector3(sx0 - 0.02, top + 0.95, s_top_z), 0.06, 0.07, "timber_dark")
	for k: int in range(0, n_st + 1, 4):
		var u: float = float(k) / float(n_st)
		var py: float = fl + rise * u
		_add_box(lf, Vector3(sx0 - 0.02, py + 0.47, lerpf(s_foot_z, s_top_z, u)), Vector3(0.05, 0.94, 0.05), "timber_teak", false)
	# the bunks
	for b: Array in SkywatchBeds.bunks(kind):
		interiors.build_charpoy_bunk(lf, Vector3(float(b[0]), top, float(b[1])), float(b[2]), quilt_lo, quilt_hi)


## a loft's balustrade between two points on its deck: posts, a mid rail and a hand rail (each a collider)
func _build_loft_rail(parent: Node3D, a: Vector3, b: Vector3) -> void:
	var span: float = a.distance_to(b)
	if span < 0.1:
		return
	var along_x: bool = absf(b.x - a.x) > absf(b.z - a.z)
	var mid: Vector3 = (a + b) * 0.5
	var sz_h := Vector3(span, 0.08, 0.08) if along_x else Vector3(0.08, 0.08, span)
	_add_box(parent, mid + Vector3(0.0, 1.0, 0.0), sz_h, "timber_dark", true)
	_add_box(parent, mid + Vector3(0.0, 0.5, 0.0), sz_h * Vector3(1.0, 0.6, 0.6) if along_x else sz_h * Vector3(0.6, 0.6, 1.0), "timber_warm", true)
	var n_p: int = maxi(1, int(ceilf(span / 1.2)))
	for i: int in range(n_p + 1):
		_add_box(parent, a.lerp(b, float(i) / float(n_p)) + Vector3(0.0, 0.52, 0.0), Vector3(0.07, 1.04, 0.07), "timber_teak", true)


## a straight bar between two points (a stringer or a handrail): its width across, its depth below the line
func _add_slant_bar(parent: Node3D, p0: Vector3, p1: Vector3, w: float, h: float, mat_key: String) -> MeshInstance3D:
	var d: Vector3 = p1 - p0
	var mi := _add_box(parent, (p0 + p1) * 0.5, Vector3(w, h, d.length()), mat_key, false)
	mi.basis = Basis.looking_at(d.normalized(), Vector3.UP)
	return mi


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
		interiors.build_takht_divan(grp, Vector3(6.6, 0.18, 3.6), -PI * 0.5)
	else:
		interiors.build_refectory_trestle_table(grp, Vector3(-5.1, 0.18, 1.8), 0.0, 3.6, 1.20)
		interiors.build_refectory_trestle_table(grp, Vector3(5.1, 0.18, 1.8), 0.0, 3.6, 1.20)
		interiors.build_water_jars_stand(grp, Vector3(-7.8, 0.18, 3.9), PI * 0.5)
		interiors.build_takht_divan(grp, Vector3(6.6, 0.18, 3.6), -PI * 0.5)
	# the upper storey's dormitory: a loft of bunks over the back half, its stair rising through a well by the right wall
	_build_sleeping_loft(grp, "residence", "robe_indigo" if is_scholar else "robe_saffron", "silk_rose" if is_scholar else "robe_crimson")

	interiors.build_brass_chandelier(grp, Vector3(-4.2, 8.55, 3.4), 2.45, 0.72, interior_lights, 1.75, true)
	interiors.build_brass_chandelier(grp, Vector3(4.2, 8.55, 3.4), 2.45, 0.72, interior_lights, 1.65, false)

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

	# 3. NORTHERN MESA CROWN (`(0.0, 28.0, -44.0)`, facing South onto `tier2_north`): CHIEF ASTRONOMER'S OFFICE & CHAMBERS!
	_build_chief_astronomer_office(root, people_root, Vector3(0.0, mesa_y, -44.0))
	_spawn_placard(placards_root, "Mahā-Jyōtisa Kāryālaya", "Chief Astronomer's Office & Private Chambers", Vector3(0.0, mesa_y + 13.8, -44.0))

	walk_audit_waypoints["tier2_north"] = Vector3(0.0, mesa_y + 0.15, -32.0)
	walk_audit_waypoints["chief_astronomer_office"] = Vector3(0.4, mesa_y + 0.20, -43.2)
	walk_audit_waypoints["chief_astronomer_chambers"] = Vector3(1.2, mesa_y + 5.48, -43.8)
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
	var grp := _make_record_group(root, "sw_ephemeris_library", "Gerēttu Lōng-Kauntu Bukku-Hōlh (Grand Ephemeris Library)", "sw_library", pos, 20.0, 12.6, 10.5, 2, true)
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
	_spawn_sign_board(grp, "Gerēttu Lōng-Kauntu Bukku-Hōlh.", Vector3(0.0, 5.15, d * 0.5 + 0.16), 0.0)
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
	var grp := _make_record_group(root, "sw_ceremonial_sanctuary", "Siksu-Mūn Nyū-Faiyar Tempal (Sanctuary of the Six Moons)", "sw_sanctuary", pos, 18.0, 14.0, 14.5, 2, true)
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
	_spawn_sign_board(grp, "Siksu-Mūn Nyū-Faiyar Tempal.", Vector3(0.0, 4.95, -d * 0.5 - 0.16), PI)

	# South (`+Z`, overlooking the Forecourt!) Monumental Open Colonnaded Iwan Loggia + Three-Wheels Banners!
	_add_box(grp, Vector3(-6.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.2, h, wt), "marble", true)
	_add_box(grp, Vector3(6.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.2, h, wt), "marble", true)
	_add_box(grp, Vector3(0.0, 6.5, d * 0.5 - wt * 0.5), Vector3(7.2, 2.6, wt - 0.02), "marble", true)
	_add_box(grp, Vector3(0.0, 1.0, d * 0.5 - 0.3), Vector3(7.4, 1.05, 0.45), "marble", true) # Safe overlook balustrade!
	_spawn_sign_board(grp, "Siksu-Mūn Nyū-Faiyar Tempal.", Vector3(0.0, 6.2, d * 0.5 + 0.16), 0.0)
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
				_spawn_sign_board(bay_node, "Gerēttu Raundu Vandiraru Hōlh.", Vector3(0.0, 5.2, wall_thick * 0.5 + 0.14), 0.0)
			_spawn_lantern(bay_node, Vector3(-2.45, 4.35, wall_thick * 0.5 + 0.32), true)
			_spawn_lantern(bay_node, Vector3(2.45, 4.35, wall_thick * 0.5 + 0.32), false)
			_spawn_spire_wash_light(bay_node, Vector3(0.0, 9.8, wall_thick * 0.5 + 2.4), 2.05, 22.0)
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
	for card_a: float in [0.0, PI * 0.5, -PI * 0.5]:
		_spawn_lantern(grp, Vector3(sin(card_a) * 20.2, 22.88, cos(card_a) * 20.2), true)

	for py_i: int in range(4):
		var py_a: float = PI * 0.25 + PI * 0.5 * float(py_i)
		var py_dir := Vector3(sin(py_a), 0.0, cos(py_a))
		var pyl := Node3D.new()
		pyl.position = py_dir * 18.8 + Vector3(0.0, 21.8, 0.0)
		pyl.rotation.y = py_a
		grp.add_child(pyl)
		_add_box(pyl, Vector3(0.0, 2.0, 0.0), Vector3(1.8, 4.0, 1.8), "marble", true)
		_add_dome(pyl, Vector3(0.0, 4.15, 0.0), 0.72, 0.44, "ember_glow")
		_spawn_bonfire_particles_and_light(pyl, Vector3(0.0, 4.4, 0.0), 3.8, 36.0)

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


func _add_orrery_rod(parent: Node3D, a: Vector3, b: Vector3, rad: float, mat_key: String, segs: int = 10) -> MeshInstance3D:
	var dv: Vector3 = b - a
	var len_m: float = dv.length()
	if len_m < 0.002:
		return null
	var up_v: Vector3 = dv / len_m
	var ref_v: Vector3 = Vector3(1.0, 0.0, 0.0) if absf(up_v.z) > 0.92 else Vector3(0.0, 0.0, 1.0)
	var x_v: Vector3 = up_v.cross(ref_v).normalized()
	var z_v: Vector3 = x_v.cross(up_v).normalized()
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = len_m
	cm.radial_segments = segs
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.transform = Transform3D(Basis(x_v, up_v, z_v), (a + b) * 0.5)
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	return mi


func _build_live_mechanical_orrery(rotunda_grp: Node3D, pos: Vector3) -> void:
	var root_o := Node3D.new()
	root_o.name = "GrandKratorOrrery"
	root_o.position = pos
	rotunda_grp.add_child(root_o)

	# 1. Stepped Marble & Basalt Plinth + Connected Brass Perimeter Guardrail (`r = 5.60 m`)
	_add_cyl(root_o, Vector3(0.0, 0.22, 0.0), 6.2, 6.5, 0.44, 24, "marble", true)
	_add_cyl(root_o, Vector3(0.0, 0.62, 0.0), 4.9, 5.2, 0.40, 24, "marble_warm", true)
	_add_cyl(root_o, Vector3(0.0, 1.02, 0.0), 3.6, 3.9, 0.42, 24, "basalt_plinth", true)
	for rail_i: int in range(12):
		var ra: float = TAU * float(rail_i) / 12.0
		var rx: float = sin(ra) * 5.60
		var rz: float = cos(ra) * 5.60
		_add_cyl(root_o, Vector3(rx, 0.92, rz), 0.065, 0.085, 1.02, 10, "brass", false)
		interiors._sphere(root_o, Vector3(rx, 1.46, rz), 0.082, "gilt_bronze")
	interiors._torus(root_o, Vector3(0.0, 1.38, 0.0), 5.555, 5.645, "brass")
	interiors._torus(root_o, Vector3(0.0, 0.96, 0.0), 5.565, 5.635, "brass_dark")

	# 2. Unbroken Central Drive Pedestal, Clockwork Gear Drum & Full-Height Polar Spindle (`y = 1.20 .. 12.18 m`)
	var center := Vector3(0.0, 6.80, 0.0)
	var mer_r_in: float = 4.82
	var mer_r_out: float = 5.08
	var mer_r_mid: float = 0.5 * (mer_r_in + mer_r_out) # 4.95 m -> South Pole y = 1.85 m, North Pole y = 11.75 m
	_add_cyl(root_o, Vector3(0.0, 1.47, 0.0), 0.86, 1.32, 0.54, 16, "brass_dark", true)
	for fin_i: int in range(4):
		var fa: float = PI * 0.25 + PI * 0.5 * float(fin_i)
		_add_orrery_rod(root_o, Vector3(sin(fa) * 2.05, 1.24, cos(fa) * 2.05), Vector3(sin(fa) * 0.78, 1.72, cos(fa) * 0.78), 0.075, "brass_dark", 10)
	# South Pole rotary thrust bearing (`y = 1.85 m`) + central drive column (`r = 0.34..0.44` stays cleanly inside `outer_ring`!)
	_add_cyl(root_o, Vector3(0.0, 1.85, 0.0), 0.34, 0.42, 0.30, 16, "gilt_bronze", false)
	_add_cyl(root_o, Vector3(0.0, 3.22, 0.0), 0.34, 0.42, 2.48, 14, "brass_dark", true)
	# Clockwork differential gear drum (`y = 4.46 .. 5.10 m`)
	_add_cyl(root_o, Vector3(0.0, 4.78, 0.0), 0.50, 0.52, 0.64, 16, "brass_dark", false)
	interiors._torus(root_o, Vector3(0.0, 4.52, 0.0), 0.46, 0.68, "gilt_bronze")
	interiors._torus(root_o, Vector3(0.0, 4.78, 0.0), 0.48, 0.64, "brass")
	interiors._torus(root_o, Vector3(0.0, 5.04, 0.0), 0.44, 0.66, "gilt_bronze")
	for gp_i: int in range(4):
		var gpa: float = PI * 0.5 * float(gp_i)
		_add_cyl(root_o, Vector3(sin(gpa) * 0.56, 4.78, cos(gpa) * 0.56), 0.032, 0.032, 0.68, 8, "brass", false)
	# Continuous main polar spindle shaft (`y = 5.06 .. 12.12 m`) passing through giant_arm hub, Sun orb, and North Pole crown!
	_add_orrery_rod(root_o, Vector3(0.0, 5.06, 0.0), Vector3(0.0, center.y + mer_r_mid + 0.38, 0.0), 0.082, "brass_dark", 12)
	_add_cyl(root_o, Vector3(0.0, center.y - 0.90, 0.0), 0.24, 0.18, 0.16, 14, "gilt_bronze", false)
	_add_cyl(root_o, Vector3(0.0, center.y + 0.90, 0.0), 0.18, 0.24, 0.16, 14, "gilt_bronze", false)
	_add_cyl(root_o, Vector3(0.0, center.y + mer_r_mid, 0.0), 0.20, 0.26, 0.28, 16, "gilt_bronze", false)
	interiors._sphere(root_o, Vector3(0.0, center.y + mer_r_mid + 0.40, 0.0), 0.15, "gilt_bronze")

	# 3. Outer Meridian Ring (`outer_ring`) + Gimbaled Ecliptic Carrier (`eq_gimbal` -> `eq_ring`) with Solid Brass Trunnions!
	var outer_ring := Node3D.new()
	outer_ring.name = "OuterMeridianRing"
	outer_ring.position = center
	root_o.add_child(outer_ring)
	var t_out := TorusMesh.new()
	t_out.inner_radius = mer_r_in
	t_out.outer_radius = mer_r_out
	t_out.rings = 48
	t_out.ring_segments = 14
	var mi_out := MeshInstance3D.new()
	mi_out.mesh = t_out
	mi_out.rotation.x = PI * 0.5
	mi_out.material_override = mat_lib.get_mat("brass_dark")
	outer_ring.add_child(mi_out)
	# North & South journal bosses on `outer_ring` clasping the central polar spindle + East/West gimbal bearing blocks
	_add_cyl(outer_ring, Vector3(0.0, mer_r_mid, 0.0), 0.20, 0.20, 0.26, 14, "brass", false)
	_add_cyl(outer_ring, Vector3(0.0, -mer_r_mid, 0.0), 0.22, 0.22, 0.26, 14, "brass", false)
	for sgn_x: float in [-1.0, 1.0]:
		_add_box(outer_ring, Vector3(sgn_x * mer_r_in, 0.0, 0.0), Vector3(0.24, 0.28, 0.28), "gilt_bronze", false)

	var eq_gimbal := Node3D.new()
	eq_gimbal.name = "EclipticGimbal"
	outer_ring.add_child(eq_gimbal)
	var eq_in: float = 4.28
	var eq_out: float = 4.50
	# Opposing brass trunnion axles along ±X bridging `outer_ring` (`4.82`) solidly into `eq_gimbal` (`4.50`) at every tilt angle!
	for sgn_gx: float in [-1.0, 1.0]:
		_add_orrery_rod(eq_gimbal, Vector3(sgn_gx * (eq_out - 0.08), 0.0, 0.0), Vector3(sgn_gx * (mer_r_in + 0.14), 0.0, 0.0), 0.072, "gilt_bronze", 12)
	interiors._torus(eq_gimbal, Vector3.ZERO, eq_out - 0.02, eq_out + 0.08, "brass_dark")
	for yc_i: int in range(4):
		var ya: float = PI * 0.5 * float(yc_i)
		_add_orrery_rod(eq_gimbal, Vector3(sin(ya) * (eq_in - 0.04), 0.0, cos(ya) * (eq_in - 0.04)), Vector3(sin(ya) * (eq_out + 0.09), 0.0, cos(ya) * (eq_out + 0.09)), 0.052, "gilt_bronze", 10)

	var eq_ring := Node3D.new()
	eq_ring.name = "EclipticRing"
	eq_gimbal.add_child(eq_ring)
	var t_eq := TorusMesh.new()
	t_eq.inner_radius = eq_in
	t_eq.outer_radius = eq_out
	t_eq.rings = 48
	t_eq.ring_segments = 14
	var mi_eq := MeshInstance3D.new()
	mi_eq.mesh = t_eq
	mi_eq.material_override = mat_lib.get_mat("brass")
	eq_ring.add_child(mi_eq)

	# 4. Radiant Sun Orb (`r = 0.88 m`) seated on the Central Polar Spindle
	var sun_orb := Node3D.new()
	sun_orb.position = center
	root_o.add_child(sun_orb)
	var sun_sph := SphereMesh.new()
	sun_sph.radius = 0.88
	sun_sph.height = 1.76
	var sun_mi := MeshInstance3D.new()
	sun_mi.mesh = sun_sph
	sun_mi.material_override = mat_lib.get_mat("orrery_sun")
	sun_orb.add_child(sun_mi)
	interiors._torus(sun_orb, Vector3.ZERO, 0.87, 0.93, "gilt_bronze")

	var sun_light := OmniLight3D.new()
	sun_light.position = center
	sun_light.light_color = Color(1.0, 0.78, 0.36)
	sun_light.omni_range = 26.0
	sun_light.light_energy = 3.4
	sun_light.shadow_enabled = true
	root_o.add_child(sun_light)
	interior_lights.append({"light": sun_light, "base_energy": 3.4})

	# 5. Counterpoised Giant Planetary Boom (`y_rel = -1.32 m`) + Vertical Planetary Spindle (`x = +2.60 m`)
	var giant_arm := Node3D.new()
	giant_arm.name = "GiantOrbitalArm"
	giant_arm.position = center
	root_o.add_child(giant_arm)
	var arm_y: float = -1.32
	var giant_x: float = 2.60
	var giant_y: float = 0.16
	# Central rotary collar & bevel gear around the main polar spindle
	_add_cyl(giant_arm, Vector3(0.0, arm_y, 0.0), 0.20, 0.22, 0.28, 14, "brass", false)
	interiors._torus(giant_arm, Vector3(0.0, arm_y - 0.10, 0.0), 0.18, 0.34, "gilt_bronze")
	_add_cyl(giant_arm, Vector3(0.0, arm_y - 0.36, 0.0), 0.14, 0.15, 0.18, 12, "brass_dark", false)
	# Counterweight boom (`-X`) + gilt-bronze counterpoise globe
	_add_orrery_rod(giant_arm, Vector3(-1.32, arm_y, 0.0), Vector3(0.0, arm_y, 0.0), 0.052, "brass", 10)
	_add_orrery_rod(giant_arm, Vector3(0.0, arm_y - 0.36, 0.0), Vector3(-0.92, arm_y, 0.0), 0.036, "brass_dark", 8)
	interiors._sphere(giant_arm, Vector3(-1.38, arm_y, 0.0), 0.24, "gilt_bronze")
	# Main horizontal boom (`+X`) + diagonal under-truss + continuous vertical planetary spindle mast up through Giant!
	_add_orrery_rod(giant_arm, Vector3(0.0, arm_y, 0.0), Vector3(giant_x, arm_y, 0.0), 0.058, "brass", 12)
	_add_orrery_rod(giant_arm, Vector3(0.0, arm_y - 0.38, 0.0), Vector3(1.86, arm_y, 0.0), 0.040, "brass_dark", 10)
	_add_cyl(giant_arm, Vector3(giant_x, arm_y, 0.0), 0.16, 0.18, 0.20, 14, "gilt_bronze", false)
	_add_orrery_rod(giant_arm, Vector3(giant_x, arm_y - 0.08, 0.0), Vector3(giant_x, giant_y + 0.62, 0.0), 0.044, "brass_dark", 12)
	interiors._sphere(giant_arm, Vector3(giant_x, giant_y + 0.64, 0.0), 0.068, "gilt_bronze")

	# 6. Giant Planet + Spoked Ring + 7 Nested Concentric Brass Collars, Arms & Riser Stems (Krator + All 6 Moons!)
	var giant_sys := Node3D.new()
	giant_sys.name = "GiantSystem"
	giant_sys.position = Vector3(giant_x, giant_y, 0.0)
	giant_arm.add_child(giant_sys)

	var giant_body := Node3D.new()
	giant_body.name = "GiantBody"
	giant_sys.add_child(giant_body)
	var g_sph := SphereMesh.new()
	g_sph.radius = 0.46
	g_sph.height = 0.92
	var g_mi := MeshInstance3D.new()
	g_mi.mesh = g_sph
	g_mi.material_override = mat_lib.get_mat("orrery_giant")
	giant_body.add_child(g_mi)
	_add_cyl(giant_body, Vector3(0.0, 0.47, 0.0), 0.085, 0.11, 0.08, 12, "gilt_bronze", false)
	_add_cyl(giant_body, Vector3(0.0, -0.47, 0.0), 0.11, 0.085, 0.08, 12, "gilt_bronze", false)

	var ring_carrier := Node3D.new()
	ring_carrier.rotation.z = 0.22
	giant_body.add_child(ring_carrier)
	var g_ring := TorusMesh.new()
	g_ring.inner_radius = 0.60
	g_ring.outer_radius = 0.84
	var gr_mi := MeshInstance3D.new()
	gr_mi.mesh = g_ring
	gr_mi.scale = Vector3(1.0, 0.14, 1.0)
	gr_mi.material_override = mat_lib.get_mat("brass")
	ring_carrier.add_child(gr_mi)
	# 4 radial brass spokes connecting `g_sph` (`r = 0.46`) solidly to `g_ring` (`r = 0.60..0.84`)
	for sp_i: int in range(4):
		var spa: float = PI * 0.5 * float(sp_i)
		_add_orrery_rod(ring_carrier, Vector3(sin(spa) * 0.42, 0.0, cos(spa) * 0.42), Vector3(sin(spa) * 0.72, 0.0, cos(spa) * 0.72), 0.016, "gilt_bronze", 8)

	# 7 Nested Concentric Clockwork Collars along the vertical spindle (`y = -0.60 .. -1.32 m`):
	# Shortest orbital radius sits at the TOP collar and longest at the BOTTOM collar so horizontal arms
	# and vertical riser stems NEVER intersect across 360° of independent live rotation!
	# Ranks 0..6: [moon3(0.90), moon4(0.99), moon0(1.09), Krator(1.26), moon1(1.43), moon2(1.53), moon5(1.62)]
	var krator_arm := Node3D.new()
	krator_arm.name = "KratorArm"
	giant_sys.add_child(krator_arm)
	var k_r: float = 1.26
	var k_y_col: float = -0.60 - 0.115 * 3.0 # rank 3 -> -0.945 m
	var k_y_orb: float = 0.04
	var k_rad: float = 0.112
	_add_cyl(krator_arm, Vector3(0.0, k_y_col, 0.0), 0.095, 0.095, 0.085, 12, "brass", false)
	interiors._torus(krator_arm, Vector3(0.0, k_y_col, 0.0), 0.085, 0.155, "gilt_bronze")
	_add_orrery_rod(krator_arm, Vector3(0.0, k_y_col, 0.0), Vector3(k_r, k_y_col, 0.0), 0.022, "brass", 8)
	interiors._sphere(krator_arm, Vector3(k_r, k_y_col, 0.0), 0.032, "gilt_bronze")
	_add_orrery_rod(krator_arm, Vector3(k_r, k_y_col, 0.0), Vector3(k_r, k_y_orb - k_rad * 0.82, 0.0), 0.018, "brass", 8)
	_add_cyl(krator_arm, Vector3(k_r, k_y_orb - k_rad * 0.90, 0.0), 0.048, 0.024, 0.036, 10, "gilt_bronze", false)
	var k_sph := SphereMesh.new()
	k_sph.radius = k_rad
	k_sph.height = k_rad * 2.0
	var k_mi := MeshInstance3D.new()
	k_mi.mesh = k_sph
	k_mi.position = Vector3(k_r, k_y_orb, 0.0)
	k_mi.material_override = mat_lib.get_mat("verdigris")
	krator_arm.add_child(k_mi)

	var moon_pivots: Array = []
	var moon_radii: Array = [1.09, 1.43, 1.53, 0.90, 0.99, 1.62]
	var moon_ranks: Array = [2, 4, 5, 0, 1, 6]
	var moon_orb_rads: Array = [0.050, 0.050, 0.046, 0.044, 0.046, 0.044]
	var moon_mats: Array = ["marble", "domeTerracotta", "domeSlate", "brass", "marble_warm", "brick_ochre"]
	for m_i: int in range(6):
		var mp := Node3D.new()
		mp.name = "MoonPivot_%d" % m_i
		giant_sys.add_child(mp)
		var mr: float = float(moon_radii[m_i])
		var m_rank: int = int(moon_ranks[m_i])
		var my_col: float = -0.60 - 0.115 * float(m_rank)
		var my_orb: float = 0.03 * float((m_i % 2) * 2 - 1)
		var m_rad: float = float(moon_orb_rads[m_i])
		# Rotary collar + toothed gear flange on central Giant spindle
		_add_cyl(mp, Vector3(0.0, my_col, 0.0), 0.086, 0.086, 0.075, 12, "brass_dark", false)
		interiors._torus(mp, Vector3(0.0, my_col, 0.0), 0.078, 0.135, "brass")
		# Horizontal radial arm + elbow boss + vertical riser stem + moon cup!
		_add_orrery_rod(mp, Vector3(0.0, my_col, 0.0), Vector3(mr, my_col, 0.0), 0.017, "brass", 8)
		interiors._sphere(mp, Vector3(mr, my_col, 0.0), 0.025, "gilt_bronze")
		_add_orrery_rod(mp, Vector3(mr, my_col, 0.0), Vector3(mr, my_orb - m_rad * 0.80, 0.0), 0.014, "brass", 8)
		_add_cyl(mp, Vector3(mr, my_orb - m_rad * 0.88, 0.0), m_rad * 0.55, 0.018, 0.026, 10, "gilt_bronze", false)
		var ms := SphereMesh.new()
		ms.radius = m_rad
		ms.height = m_rad * 2.0
		var mmi := MeshInstance3D.new()
		mmi.mesh = ms
		mmi.position = Vector3(mr, my_orb, 0.0)
		mmi.material_override = mat_lib.get_mat(str(moon_mats[m_i]))
		mp.add_child(mmi)
		moon_pivots.append(mp)

	celestial.orrery_rig = {
		"root": root_o,
		"sun_orb": sun_orb,
		"outer_ring": outer_ring,
		"eq_gimbal": eq_gimbal,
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

	for dw_i: int in range(6):
		var dw_a: float = TAU * float(dw_i) / 6.0
		_spawn_spire_wash_light(grp, Vector3(sin(dw_a) * 17.6, 11.2, cos(dw_a) * 17.6), 2.35, 26.0)

	# Flush Summit Catwalk at `y = +77.125 m` (local `+24.0 m`, `h = 0.65` -> top `24.325 m`; `56`-gon exact seam match with `Flight 3` landing!)
	_add_annulus_ring(grp, Vector3(0.0, 24.0, 0.0), 0.25, 14.72, 14.40, 0.65, 56, "floor_flagstone", true)
	_add_parapet_ring_gated(grp, 24.325, 14.42, 28, 1.02, "marble", [0.0], 4.2)
	for kp_l: int in range(8):
		var ap_l: float = (float(kp_l) + 0.5) * TAU / 8.0
		_spawn_lantern(grp, Vector3(sin(ap_l) * 14.42, 25.38, cos(ap_l) * 14.42), true)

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
				_spawn_sign_board(tbay, "Raja-Ai Grettu Observaru.", Vector3(0.0, 3.32, tamb_wt * 0.5 + 0.14), 0.0)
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
	for dc_i: int in range(6):
		var dc_a: float = TAU * float(dc_i) / 6.0
		_spawn_lantern(grp, Vector3(sin(dc_a) * 11.98, 28.22, cos(dc_a) * 11.98), false)
		_spawn_spire_wash_light(grp, Vector3(sin(dc_a) * 14.2, 33.4, cos(dc_a) * 14.2), 2.65, 26.0, Color(1.0, 0.70, 0.32))
	_spawn_spire_wash_light(grp, Vector3(0.0, 44.2, 0.0), 2.15, 18.0, Color(1.0, 0.76, 0.36))

	# Slot the bespoke 2048x2048 PBR `rajas_eye_telescope.glb` (`RajasEyeTelescopeRoot`) onto the Dome Floor (`y_local = 24.36 m`),
	# reparenting its `AzimuthPivot` (`+4.09 m` = `28.45 m`) into `dome_piv` and binding `AltitudePivot` + `ObjectiveTipMarker`!
	var barrel_piv: Node3D = null
	var ep_main: Node3D = null
	var tel_glb_path := "res://data/skywatch/rajas_eye_telescope.glb"
	var loaded_rajas_glb := false
	if FileAccess.file_exists(tel_glb_path) and not KratorGalleryNav.is_lfs_pointer(tel_glb_path):
		var tel_doc := GLTFDocument.new()
		var tel_st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(tel_st)
		if tel_doc.append_from_file(ProjectSettings.globalize_path(tel_glb_path), tel_st) == OK:
			var tel_scene := tel_doc.generate_scene(tel_st) as Node3D
			if tel_scene != null:
				tel_scene.name = "RajasEyeGreatRefractor"
				# Sink `0.18 m` into the `0.56 m` masonry dome slab (`y_local = 24.18 m`) so the Coudé ocular (`~1.44 m` above floor)
				# aligns dead-on with `mpfb` `peer_eyepiece` eye height while keeping `AzimuthPivot` (`-0.18 m` in `dome_piv`) seated on the pier!
				tel_scene.position = Vector3(0.0, 24.18, 0.0)
				grp.add_child(tel_scene)
				var tel_rec := {
					"id": "tel_rajas_eye",
					"name": "Raja's Eye — 20m Great Equatorial Refractor & Coudé Relay",
					"key": "rajas_eye_telescope",
					"family": "Crown Astronomical Refractor",
					"culture": "jimjam",
				}
				tel_scene.set_meta("krator_piece_record", tel_rec)
				var col_nodes_to_strip: Array[Node] = []
				for ch_n: Node in tel_scene.find_children("*", "Node3D", true, false):
					var nm_low: String = ch_n.name.to_lower()
					if nm_low.contains("collider") or nm_low.contains("colonly"):
						(ch_n as Node3D).visible = false
						col_nodes_to_strip.append(ch_n)
					else:
						ch_n.set_meta("krator_piece_record", tel_rec)
				for strip_n: Node in col_nodes_to_strip:
					if strip_n.get_parent() != null:
						strip_n.get_parent().remove_child(strip_n)
					strip_n.free()
				for tel_mi_n: Node in tel_scene.find_children("*", "MeshInstance3D", true, false):
					var tel_mi := tel_mi_n as MeshInstance3D
					tel_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					var diag_t: float = tel_mi.mesh.get_aabb().size.length() if tel_mi.mesh != null else 0.0
					tel_mi.visibility_range_end = 42.0 if diag_t < 0.90 else 260.0
					tel_mi.visibility_range_end_margin = 5.0 if diag_t < 0.90 else 20.0
				# Invisible physics colliders matching the carved Makrana marble pier plinth (`R=2.55, h=2.58`) & Coudé console (`R=0.31, h=1.28`)
				for c_spec: Array in [[Vector3(0.0, 24.36 + 1.29, 0.0), 2.55, 2.58], [Vector3(0.0, 24.36 + 0.64, 3.85), 0.31, 1.28]]:
					var sb_p := StaticBody3D.new()
					sb_p.position = c_spec[0] as Vector3
					sb_p.set_meta("krator_piece_record", tel_rec)
					var cs_p := CollisionShape3D.new()
					var cyl_s := CylinderShape3D.new()
					cyl_s.radius = float(c_spec[1])
					cyl_s.height = float(c_spec[2])
					cs_p.shape = cyl_s
					sb_p.add_child(cs_p)
					grp.add_child(sb_p)
				var az_piv := tel_scene.find_child("AzimuthPivot", true, false) as Node3D
				var alt_piv := tel_scene.find_child("AltitudePivot", true, false) as Node3D
				var obj_tip := tel_scene.find_child("ObjectiveTipMarker", true, false) as Node3D
				if az_piv != null and alt_piv != null:
					if az_piv.get_parent() != null:
						az_piv.get_parent().remove_child(az_piv)
					dome_piv.add_child(az_piv)
					az_piv.position = Vector3(0.0, -0.18, 0.0)
					barrel_piv = alt_piv
					if obj_tip != null:
						ep_main = obj_tip
					else:
						ep_main = Node3D.new()
						ep_main.name = "Eyepiece_RajasEye"
						ep_main.position = Vector3(0.0, 0.0, -15.4)
						barrel_piv.add_child(ep_main)
					# Place cane mora stool cleanly to the side (`x = -0.95`) so observers step right up to `(0.0, 77.16, 4.26)`!
					interiors.build_cane_mora(grp, Vector3(-0.95, 24.36, 4.52))
					loaded_rajas_glb = true

	var coude_m: Node3D = grp.find_child("CoudeEyepieceMarker", true, false) as Node3D if loaded_rajas_glb else null
	if not loaded_rajas_glb:
		# Fallback procedural pier, barrel & Coudé console if GLB is unavailable
		_add_cyl(grp, Vector3(0.0, 24.62, 0.0), 2.55, 2.85, 0.52, 20, "marble", true)
		_add_cyl(grp, Vector3(0.0, 25.12, 0.0), 1.95, 2.25, 0.50, 20, "basalt_plinth", true)
		_add_cyl(grp, Vector3(0.0, 29.55, 0.0), 0.92, 1.48, 8.40, 16, "brass_dark", true)
		for sx_y: float in [-1.0, 1.0]:
			_add_box(dome_piv, Vector3(sx_y * 1.15, 5.65, 0.0), Vector3(0.28, 1.85, 0.55), "brass", false)
		_add_cyl(dome_piv, Vector3(0.0, 4.85, 0.0), 1.35, 1.10, 0.36, 16, "gilt_bronze", false)
		barrel_piv = Node3D.new()
		barrel_piv.name = "RajasEyeBarrelPivot"
		barrel_piv.position = Vector3(0.0, 6.4, 0.0)
		dome_piv.add_child(barrel_piv)
		var tube := _add_cyl(barrel_piv, Vector3(0.0, 0.0, -8.2), 1.68, 1.26, 21.6, 20, "copper_tube", false)
		tube.rotation.x = PI * 0.5
		ep_main = Node3D.new()
		ep_main.name = "Eyepiece_RajasEye"
		ep_main.position = Vector3(0.0, 0.0, -21.6)
		barrel_piv.add_child(ep_main)
		var coude := Node3D.new()
		coude.name = "RajasEyeCoudeConsole"
		coude.position = Vector3(0.0, 24.36, 3.85)
		grp.add_child(coude)
		_add_cyl(coude, Vector3(0.0, 0.52, 0.0), 0.28, 0.38, 1.04, 12, "marble", true)
		interiors.build_cane_mora(grp, Vector3(0.0, 24.36, 4.65))
	if coude_m == null:
		coude_m = Node3D.new()
		coude_m.name = "CoudeEyepieceMarker"
		coude_m.position = Vector3(0.0, 24.36 + 1.44, 4.05)
		grp.add_child(coude_m)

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
		"coude_marker": coude_m,
		"walk_station_pos": Vector3(0.0, base_y + 24.38, 4.28),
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
	_spawn_lantern(porch, Vector3(-0.92, 2.05, 0.28), true)
	_spawn_spire_wash_light(tur, out_dir * (rad + 1.8) + Vector3(0.0, drum_h + rad * 0.6, 0.0), 1.85, 16.0)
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
	_spawn_sign_board(kund, "Sikai-Vachchu Spring Kundu.", Vector3(0.0, 2.35, -3.32), 0.0)


# ---------------------------------------------------------------------------
# Rock-Cut Mesa Canyon Stairway + Masonry Wall-Corbelled Tower Stairways!
# ---------------------------------------------------------------------------
func _build_continuous_spire_stairways(root: Node3D) -> void:
	var st_grp := Node3D.new()
	st_grp.name = "SpirePilgrimStairways"
	root.add_child(st_grp)

	# Flight 1 (Rock-Cut South Mesa Canyon Stair): Forecourt `(0, 4.55, 84.5)` -> South Mesa Rim `(0, 28.04, 50.6)` (`34.6°` bedrock cleft!)
	_build_straight_stair_flight(st_grp, Vector3(0.0, 4.55, 84.5), Vector3(0.0, 28.04, 50.6), 6.2, 132)
	_add_box(st_grp, Vector3(0.0, 27.82, 48.8), Vector3(7.2, 0.44, 3.6), "floor_flagstone", true)

	# Four Short Temple Plinth Flights (`y = +28.02 -> +31.25 m`) from the Mesa Cloister Court onto the Central Orrery Plinth (`S, N, E, W`)!
	_build_straight_stair_flight(st_grp, Vector3(0.0, 28.02, 28.2), Vector3(0.0, 31.25, 22.95), 6.0, 18)
	_build_straight_stair_flight(st_grp, Vector3(0.0, 28.02, -28.2), Vector3(0.0, 31.25, -22.95), 6.0, 18)
	_build_straight_stair_flight(st_grp, Vector3(28.2, 28.02, 0.0), Vector3(22.95, 31.25, 0.0), 6.0, 18)
	_build_straight_stair_flight(st_grp, Vector3(-28.2, 28.02, 0.0), Vector3(-22.95, 31.25, 0.0), 6.0, 18)

	# Flight 2 (Lower Tower Masonry Wall-Stair): Orrery Plinth `(-4/56*TAU, y=31.245, R=23.00)` -> Meridian Gallery `(-25..-28/56*TAU, y=53.000, R=20.60)`!
	_build_helical_cliff_stair_smooth(st_grp, 31.245, 53.000, 20.60, 20.60, -4, -25, -28, 46, 3.20, 23.00, 20.60)

	# Flight 3 (Upper Tower Masonry Wall-Stair): Meridian Gallery `(+25/56*TAU, y=53.000, r_in=15.16 clear of pilasters)` -> Summit Catwalk `(+2..-2/56*TAU, y=77.125, r_in=14.72)`!
	_build_helical_cliff_stair_smooth(st_grp, 53.000, 77.125, 15.16, 14.72, 25, 2, -2, 50, 3.12, 20.60, 14.72)


func _note_walkway(parent: Node3D, pts: PackedVector3Array, width: float, treads: int = 0) -> void:
	var to_town := Transform3D()
	var n: Node = parent
	while n is Node3D:                   # (nothing is in the tree yet)
		to_town = (n as Node3D).transform * to_town
		n = n.get_parent()
	walkways.append({"pts": to_town * pts, "width": width, "treads": treads})


## p1: at the edge of the landing, or it reaches over the last treads. An even count, for the town's people take these two at a
## time (sw_ways.gd); a step 16 to 18 cm high
func _build_straight_stair_flight(parent: Node3D, p0: Vector3, p1: Vector3, width: float, steps: int) -> void:
	_note_walkway(parent, PackedVector3Array([p0, p1]), width, steps)
	var horiz := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	var yaw_f: float = atan2(horiz.x, horiz.z)
	var step_d: float = horiz.length() / float(steps)
	var lamp_every: int = maxi(1, roundi(LAMPS_APART / step_d))

	# Visual carved marble steps (non-colliding so discrete step corners NEVER snag the walker!)
	for i: int in range(steps):
		var t: float = (float(i) + 0.5) / float(steps)
		var sp: Vector3 = p0.lerp(p1, t)
		var tread := _add_box(parent, Vector3(sp.x, sp.y - 0.03, sp.z), Vector3(width, 0.06, step_d + 0.18), "marble_warm", false)
		tread.rotation.y = yaw_f
		# (its riser stands back under it, of a darker stone: from below, where no tread shows, the steps can still be told apart)
		var riser := _add_box(parent, Vector3(sp.x, sp.y - 0.21, sp.z) + horiz.normalized() * 0.02, Vector3(width, 0.30, step_d + 0.14), "floor_flagstone", false)
		riser.rotation.y = yaw_f
		if i % lamp_every == 0 and horiz.length() > 2.0 * LAMPS_APART:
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
	var way := PackedVector3Array()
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
		if i == 0:
			way.append(p_a)
		way.append(p_b)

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
	_note_walkway(parent, way, width)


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
			Vector3(sxz.x, base_y, sxz.y), 16.8, 16.8, shaft_h + 9.0, 3, true
		)
		_add_cyl(mgrp, Vector3(0.0, 0.45, 0.0), 8.2, 8.8, 0.9, 24, "basalt_plinth", true)
		var bridge_gate_ang: float = atan2(dir_to_spire.x, dir_to_spire.z)
		_add_parapet_ring_gated(mgrp, 0.9, 7.85, 20, 0.95, "marble", [bridge_gate_ang], 3.8)

		var core_bot_r: float = 2.66
		var core_top_r: float = 2.52
		_add_cyl(mgrp, Vector3(0.0, (shaft_h - 0.10) * 0.5 + 0.55, 0.0), core_top_r - 0.04, core_bot_r, shaft_h - 0.10, 24, str(ms["shaft_pat"]), true)
		for ring_f: float in [0.25, 0.50, 0.75]:
			var rr_b: float = lerpf(core_bot_r, core_top_r, ring_f) + 0.04
			_add_cyl(mgrp, Vector3(0.0, ring_f * shaft_h + 0.6, 0.0), rr_b, rr_b, 0.36, 24, "marble", false)

		# Walkable Watertight Helical Spiral Staircase (`56`-gon `HelicalStairRibbon` winding OUTSIDE `r = 2.52 m`
		# so zero upper floor slab ever overhangs the ascending stair — 100% unobstructed headroom to the summit!)
		var top_y_loc: float = shaft_h + 0.9
		var du_m: float = TAU / 56.0
		var k_start_m: int = int(round((bridge_gate_ang + 0.55) / du_m))
		var k_land_m: int = k_start_m + 140 # 2.50 turns (<30° gentle slope even on 32 m Giant Minaret!)
		var k_end_m: int = k_land_m + 6
		var stair_w: float = 1.92
		_build_helical_cliff_stair_smooth(
			mgrp, 0.90, top_y_loc, core_bot_r - 0.04, core_top_r - 0.06,
			k_start_m, k_land_m, k_end_m, 72, stair_w, 8.25, core_top_r
		)
		# Smooth threshold bridge at the foot of the helical stair (`y = 0.90 m`) so CharacterBody3D glides on cleanly
		var a0_m: float = float(k_start_m) * du_m
		var r_mid_bot: float = (core_bot_r - 0.04) + stair_w * 0.5
		_add_walk_ramp(
			mgrp,
			Vector3(sin(a0_m - 0.22) * r_mid_bot, 0.89, cos(a0_m - 0.22) * r_mid_bot),
			Vector3(sin(a0_m + 0.04) * r_mid_bot, 0.92, cos(a0_m + 0.04) * r_mid_bot),
			stair_w + 0.2, "floor_flagstone", false
		)

		var a_land_m: float = float(k_land_m) * du_m
		var a_end_m: float = float(k_end_m) * du_m
		var top_gate_ang: float = (a_land_m + a_end_m) * 0.5
		# Snapped `56`-gon central summit observation deck (`R = 2.52 m`) sharing exact vertices with `k_land_m..k_end_m`!
		_add_annulus_ring(mgrp, Vector3(0.0, top_y_loc - 0.30, 0.0), 0.02, core_top_r, core_top_r - 0.12, 0.60, 56, "floor_flagstone", true)
		_add_parapet_ring_gated(mgrp, top_y_loc, core_top_r - 0.14, 24, 0.92, "marble", [top_gate_ang], 2.15)
		for col_i: int in range(8):
			var ca: float = top_gate_ang + (float(col_i) + 0.5) * TAU / 8.0
			if absf(wrapf(ca - top_gate_ang, -PI, PI)) < 0.52:
				continue
			_add_cyl(mgrp, Vector3(sin(ca) * (core_top_r - 0.24), top_y_loc + 1.95, cos(ca) * (core_top_r - 0.24)), 0.16, 0.20, 3.9, 10, "marble", true)
		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 4.05, 0.0), 3.15, 2.85, 0.45, 20, "marble_warm", false)
		_add_dome(mgrp, Vector3(0.0, top_y_loc + 4.30, 0.0), 2.65, 2.75, str(ms["dome_mat"]))
		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 7.50, 0.0), 0.05, 0.16, 1.4, 8, "brass", false)
		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 3.68, 0.0), 0.19, 0.15, 0.34, 8, "ember_glow", false)
		_spawn_spire_wash_light(mgrp, Vector3(0.0, top_y_loc + 3.50, 0.0), 2.45, 22.0)

		_add_cyl(mgrp, Vector3(0.0, top_y_loc + 0.55, 0.0), 0.20, 0.30, 1.1, 10, "brass_dark", true)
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

		var p_world := Vector3(sxz.x, base_y + top_y_loc + 0.04, sxz.y)
		var priest_ang: float = top_gate_ang + PI
		_spawn_priest_figure(people_root, p_world + Vector3(sin(priest_ang) * 1.35, 0.0, cos(priest_ang) * 1.35), -deg_to_rad(float(al["az_deg"])) + PI, ["robe_crimson", "robe_indigo", "robe_saffron"][idx % 3], false)

		var top_walk_spot := Vector3(sxz.x + sin(top_gate_ang) * 1.18, base_y + top_y_loc + 0.08, sxz.y + cos(top_gate_ang) * 1.18)
		if idx == 2: # Minaret of the Six Moons
			walk_audit_waypoints["minaret_moons_plaza"] = Vector3(sxz.x, base_y + 1.0, sxz.y) - dir_to_spire * 4.5
			walk_audit_waypoints["minaret_moons_top"] = top_walk_spot

		celestial.minarets.append({
			"id": m_id,
			"name": m_name,
			"subtitle": str(ms["priest_order"]) + " · " + str(al["label"]),
			"target_kind": str(ms["target_kind"]),
			"target_label": str(al["label"]),
			"base_pos": Vector3(sxz.x, base_y, sxz.y),
			"top_pos": Vector3(sxz.x, base_y + top_y_loc + 1.45, sxz.y),
			"walk_station_pos": top_walk_spot,
			"stair_start_ang": a0_m,
			"stair_land_ang": a_land_m,
			"stair_mid_r": ((core_bot_r - 0.04 + core_top_r - 0.06) * 0.5) + stair_w * 0.5,
			"top_y_loc": top_y_loc,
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

	# Smooth, gap-free vaulted masonry skybridge: continuous 28-segment `band_brick` arch spandrel,
	# proud carved `marble` intrados archivolt & deck stringcourse, continuous `floor_flagstone` deck,
	# and sloped `marble` balustrades (zero stair-stepped blocks and zero brick gaps!).
	var segs: int = 28
	var y_a: float = p_from.y - mid.y
	var y_b: float = p_to.y - mid.y
	var st_brick := SurfaceTool.new()
	st_brick.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_trim := SurfaceTool.new()
	st_trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_deck := SurfaceTool.new()
	st_deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	var way := PackedVector3Array([Vector3(0.0, y_a, -0.5 * horiz_len)])

	for i: int in range(segs):
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)
		var z0: float = (u0 - 0.5) * horiz_len
		var z1: float = (u1 - 0.5) * horiz_len
		var yd0: float = lerpf(y_a, y_b, u0) + sin(u0 * PI) * 1.15
		var yd1: float = lerpf(y_a, y_b, u1) + sin(u1 * PI) * 1.15

		# Smooth parabolic/sinusoidal arch intrados (deep springings at piers -> sleek keystone at mid-span)
		var s0: float = pow(sin(u0 * PI), 0.78)
		var s1: float = pow(sin(u1 * PI), 0.78)
		var yb0: float = yd0 - ((1.0 - s0) * 6.85 + 1.05)
		var yb1: float = yd1 - ((1.0 - s1) * 6.85 + 1.05)

		_emit_bridge_arch_slice(st_deck, 1.92, yd0, yd0 - 0.24, z0, yd1, yd1 - 0.24, z1, i == 0, i == segs - 1)
		_emit_bridge_arch_slice(st_trim, 1.98, yd0 - 0.22, yd0 - 0.44, z0, yd1 - 0.22, yd1 - 0.44, z1, i == 0, i == segs - 1)
		_emit_bridge_arch_slice(st_brick, 1.24, yd0 - 0.42, yb0 + 0.36, z0, yd1 - 0.42, yb1 + 0.36, z1, i == 0, i == segs - 1)
		_emit_bridge_arch_slice(st_trim, 1.38, yb0 + 0.40, yb0, z0, yb1 + 0.40, yb1, z1, i == 0, i == segs - 1)

		# Smooth continuous physics ramp collider along walkway
		_add_walk_ramp(bgrp, Vector3(0.0, yd0, z0), Vector3(0.0, yd1, z1), 3.8, "floor_flagstone", false)
		way.append(Vector3(0.0, yd1, z1))

		# Pitched seamless marble balustrades + brass coping following the deck slope
		var dz: float = z1 - z0
		var dy: float = yd1 - yd0
		var rail_len: float = sqrt(dz * dz + dy * dy) + 0.05
		var pitch_x: float = -atan2(dy, dz)
		var zm: float = (z0 + z1) * 0.5
		var ym: float = (yd0 + yd1) * 0.5
		for sx_r: float in [-1.78, 1.78]:
			var r_mi := _add_box(bgrp, Vector3(sx_r, ym + 0.48, zm), Vector3(0.26, 0.96, rail_len), "marble", i % 2 == 0)
			r_mi.rotation.x = pitch_x
			var c_mi := _add_box(bgrp, Vector3(sx_r, ym + 0.98, zm), Vector3(0.32, 0.08, rail_len + 0.02), "marble_warm", false)
			c_mi.rotation.x = pitch_x

		if i == 6 or i == 21:
			_spawn_lantern(bgrp, Vector3(-1.78, ym + 1.04, zm), i == 6)
			_spawn_lantern(bgrp, Vector3(1.78, ym + 1.04, zm), i == 21)

	var mi_deck := MeshInstance3D.new()
	_note_walkway(bgrp, way, 3.5)         # (between its balustrades)
	mi_deck.name = "SkybridgeDeck"
	mi_deck.mesh = st_deck.commit()
	mi_deck.material_override = mat_lib.get_mat("floor_flagstone")
	bgrp.add_child(mi_deck)

	var mi_brick := MeshInstance3D.new()
	mi_brick.name = "SkybridgeSpandrel"
	mi_brick.mesh = st_brick.commit()
	mi_brick.material_override = mat_lib.get_mat("band_brick")
	bgrp.add_child(mi_brick)

	var mi_trim := MeshInstance3D.new()
	mi_trim.name = "SkybridgeArchivolt"
	mi_trim.mesh = st_trim.commit()
	mi_trim.material_override = mat_lib.get_mat("marble")
	bgrp.add_child(mi_trim)


static func _emit_bridge_arch_slice(
	st: SurfaceTool,
	hw: float,
	yt0: float,
	yb0: float,
	z0: float,
	yt1: float,
	yb1: float,
	z1: float,
	cap_start: bool,
	cap_end: bool
) -> void:
	var lt0 := Vector3(-hw, yt0, z0)
	var rt0 := Vector3(hw, yt0, z0)
	var lb0 := Vector3(-hw, yb0, z0)
	var rb0 := Vector3(hw, yb0, z0)
	var lt1 := Vector3(-hw, yt1, z1)
	var rt1 := Vector3(hw, yt1, z1)
	var lb1 := Vector3(-hw, yb1, z1)
	var rb1 := Vector3(hw, yb1, z1)
	var dz: float = maxf(0.01, z1 - z0)
	var n_top := Vector3(0.0, dz, -(yt1 - yt0)).normalized()
	var n_bot := Vector3(0.0, -dz, (yb1 - yb0)).normalized()

	# +X side (CW)
	for p_r: Vector3 in [rb0, rt1, rt0, rb0, rb1, rt1]:
		st.set_normal(Vector3.RIGHT)
		st.set_uv(Vector2(p_r.z * 0.25, p_r.y * 0.25))
		st.add_vertex(p_r)
	# -X side (CW)
	for p_l: Vector3 in [lb0, lt0, lt1, lb0, lt1, lb1]:
		st.set_normal(Vector3.LEFT)
		st.set_uv(Vector2(p_l.z * 0.25, p_l.y * 0.25))
		st.add_vertex(p_l)
	# Top cap (CW)
	for p_t: Vector3 in [lt0, rt0, rt1, lt0, rt1, lt1]:
		st.set_normal(n_top)
		st.set_uv(Vector2(p_t.x * 0.25, p_t.z * 0.25))
		st.add_vertex(p_t)
	# Bottom curved soffit (CW)
	for p_b: Vector3 in [lb0, rb1, rb0, lb0, lb1, rb1]:
		st.set_normal(n_bot)
		st.set_uv(Vector2(p_b.x * 0.25, p_b.z * 0.25))
		st.add_vertex(p_b)
	if cap_start:
		for p_s: Vector3 in [lb0, rb0, rt0, lb0, rt0, lt0]:
			st.set_normal(Vector3.FORWARD)
			st.set_uv(Vector2(p_s.x * 0.25, p_s.y * 0.25))
			st.add_vertex(p_s)
	if cap_end:
		for p_e: Vector3 in [lb1, rt1, rb1, lb1, lt1, rt1]:
			st.set_normal(Vector3.BACK)
			st.set_uv(Vector2(p_e.x * 0.25, p_e.y * 0.25))
			st.add_vertex(p_e)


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
	mi.set_meta("dome_rad_h", Vector2(rad, h))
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
		var cap := _add_box(parent, dir * rad + Vector3(0.0, y_pos + h + 0.045, 0.0), Vector3(seg_w + 0.20, 0.09, 0.50), "marble_warm", false)
		cap.rotation.y = ang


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

	var joinery_cache: Dictionary = {}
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
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 185.0
			mi.visibility_range_end_margin = 16.0
			# Strip flat untextured default `hardware` / `handle` / `glass` children
			var old_ch: Array[Node] = []
			for ch: Node in mi.get_children():
				old_ch.append(ch)
			for ch2: Node in old_ch:
				mi.remove_child(ch2)
				ch2.free()

			var hinge_sgn: float = -1.0
			if is_pair:
				hinge_sgn = -1.0 if li == 0 else 1.0
			else:
				hinge_sgn = 1.0 if dsign < 0.0 else -1.0
			var latch_sgn: float = -hinge_sgn

			var jkey: String = "%.2f|%.2f|%.2f|%d|%d|%d" % [
				lw, lh, lt, 1 if hinge_sgn > 0.0 else 0, 1 if (is_pair and li == 0) else 0, 1 if is_glazed else 0
			]
			if not joinery_cache.has(jkey):
				var tmp := Node3D.new()
				var stile_w: float = clampf(lw * 0.14, 0.08, 0.21)
				var ft: float = lt + 0.028
				var pt: float = lt + 0.012

				for sx_s: float in [-1.0, 1.0]:
					_door_sub_box(tmp, Vector3(sx_s * (lw * 0.5 - stile_w * 0.5), 0.0, 0.0), Vector3(stile_w, lh, ft), rose_mat)

				var top_rh: float = stile_w * 1.10
				var bot_rh: float = stile_w * 1.35
				var mid_rh: float = stile_w * 0.86
				var in_w: float = maxf(0.12, lw - stile_w * 2.0 + 0.01)
				var y_top_r: float = lh * 0.5 - top_rh * 0.5
				var y_bot_r: float = -lh * 0.5 + bot_rh * 0.5
				var y_lock_r: float = -lh * 0.08
				var y_up_r: float = lh * 0.20

				_door_sub_box(tmp, Vector3(0.0, y_top_r, 0.0), Vector3(in_w, top_rh, ft), rose_mat)
				_door_sub_box(tmp, Vector3(0.0, y_bot_r, 0.0), Vector3(in_w, bot_rh, ft), rose_mat)
				_door_sub_box(tmp, Vector3(0.0, y_lock_r, 0.0), Vector3(in_w, mid_rh, ft), rose_mat)
				_door_sub_box(tmp, Vector3(0.0, y_up_r, 0.0), Vector3(in_w, mid_rh * 0.88, ft), rose_mat)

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
						_door_sub_box(tmp, Vector3(0.0, bcy, 0.0), Vector3(pw_f, bh_f, lt + 0.010), glass_mat)
						_door_sub_box(tmp, Vector3(0.0, bcy, 0.0), Vector3(0.026, bh_f, ft + 0.004), brass_mat)
						_door_sub_box(tmp, Vector3(0.0, bcy, 0.0), Vector3(pw_f, 0.026, ft + 0.004), brass_mat)
					else:
						_door_sub_box(tmp, Vector3(0.0, bcy, 0.0), Vector3(pw_f, bh_f, pt), panel_mat)
						if lw >= 0.75 and bh_f >= 0.26:
							var med_sz: float = minf(pw_f, bh_f) * 0.28
							var med := _door_sub_box(tmp, Vector3(0.0, bcy, 0.0), Vector3(med_sz, med_sz, pt + 0.012), gilt_mat)
							med.rotation.z = PI * 0.25

				if is_pair and li == 0:
					_door_sub_box(tmp, Vector3(latch_sgn * (lw * 0.5), 0.0, 0.0), Vector3(0.068, lh, ft + 0.014), rose_mat)
					_door_sub_box(tmp, Vector3(latch_sgn * (lw * 0.5), 0.0, 0.0), Vector3(0.024, lh - 0.12, ft + 0.022), brass_mat)

				var strap_len: float = clampf(lw * 0.44, 0.24, 0.78)
				var hinge_ys: Array = [-lh * 0.36, 0.0, lh * 0.36] if lh >= 2.7 else [-lh * 0.33, lh * 0.33]
				for hy_v: Variant in hinge_ys:
					var hy: float = float(hy_v)
					_door_sub_box(tmp, Vector3(hinge_sgn * (lw * 0.5 - strap_len * 0.5), hy, 0.0), Vector3(strap_len, 0.055, ft + 0.014), brass_mat)
					_door_sub_box(tmp, Vector3(hinge_sgn * (lw * 0.5 - 0.018), hy, 0.0), Vector3(0.042, 0.14, ft + 0.026), gilt_mat)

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
							tmp.add_child(smi)

				var hnd_x: float = latch_sgn * (lw * 0.5 - maxf(stile_w * 0.62, 0.11))
				var hnd_y: float = y_lock_r
				_door_sub_box(tmp, Vector3(hnd_x, hnd_y, 0.0), Vector3(0.095, 0.26, ft + 0.016), gilt_mat)
				var r_sc: float = 1.15 if lh >= 3.2 else 0.78
				for fz_r: float in [-1.0, 1.0]:
					var rmi := MeshInstance3D.new()
					rmi.mesh = ring_tor
					rmi.position = Vector3(hnd_x, hnd_y - 0.035 * r_sc, fz_r * (ft * 0.5 + 0.022))
					rmi.rotation.x = PI * 0.5
					rmi.scale = Vector3.ONE * r_sc
					rmi.material_override = brass_mat
					tmp.add_child(rmi)

				_batch_node_child_meshes(tmp, 82.0)
				var built_mi := tmp.get_node_or_null("CombinedJoinery") as MeshInstance3D
				joinery_cache[jkey] = built_mi.mesh if built_mi != null else null
				tmp.free()

			var det := Node3D.new()
			det.name = "JimjamDoorJoinery"
			det.scale = Vector3(1.0 / lw, 1.0 / lh, 1.0 / lt)
			var j_mesh: ArrayMesh = joinery_cache[jkey] as ArrayMesh
			if j_mesh != null:
				var j_mi := MeshInstance3D.new()
				j_mi.name = "CombinedJoinery"
				j_mi.mesh = j_mesh
				j_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				j_mi.visibility_range_end = 82.0
				j_mi.visibility_range_end_margin = 10.0
				det.add_child(j_mi)
			mi.add_child(det)


static func _batch_node_child_meshes(container: Node3D, vis_end: float = 0.0) -> void:
	var by_mat: Dictionary = {}
	var mats_order: Array[Material] = []
	var old_kids: Array[MeshInstance3D] = []
	for ch in container.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		old_kids.append(mi)
		for si in mi.mesh.get_surface_count():
			var mat: Material = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(si)
			var key := mat.get_instance_id() if mat != null else 0
			if not by_mat.has(key):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				by_mat[key] = {"st": st, "mat": mat}
				mats_order.append(mat)
			(by_mat[key]["st"] as SurfaceTool).append_from(mi.mesh, si, mi.transform)
	if old_kids.is_empty():
		return
	var combined := ArrayMesh.new()
	for mat_ref in mats_order:
		var k := mat_ref.get_instance_id() if mat_ref != null else 0
		var st_done: SurfaceTool = by_mat[k]["st"]
		st_done.commit(combined)
		if mat_ref != null and combined.get_surface_count() > 0:
			combined.surface_set_material(combined.get_surface_count() - 1, mat_ref)
	for ok_mi in old_kids:
		container.remove_child(ok_mi)
		ok_mi.free()
	var merged_mi := MeshInstance3D.new()
	merged_mi.name = "CombinedJoinery"
	merged_mi.mesh = combined
	merged_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0:
		merged_mi.visibility_range_end = vis_end
		merged_mi.visibility_range_end_margin = 12.0
	container.add_child(merged_mi)


func batch_static_architecture(citadel_root: Node3D, minarets_root: Node3D) -> void:
	var skip_roots: Dictionary = {}
	if celestial != null:
		for k_o in ["sun_orb", "outer_ring", "giant_arm"]:
			if celestial.orrery_rig.get(k_o) is Node:
				skip_roots[(celestial.orrery_rig[k_o] as Node).get_instance_id()] = true
		for tel_v in celestial.telescopes:
			var tel := tel_v as Dictionary
			for k_t in ["dome_pivot", "barrel_pivot"]:
				if tel.get(k_t) is Node:
					skip_roots[(tel[k_t] as Node).get_instance_id()] = true
		for min_v in celestial.minarets:
			var mn := min_v as Dictionary
			for k_m in ["alidade_pivot", "alidade_tube"]:
				if mn.get(k_m) is Node:
					skip_roots[(mn[k_m] as Node).get_instance_id()] = true
		for wa_v in celestial.wind_astrolabes:
			var wa := wa_v as Dictionary
			for k_w in ["wheel_a", "wheel_b", "vane_pivot"]:
				if wa.get(k_w) is Node:
					skip_roots[(wa[k_w] as Node).get_instance_id()] = true
	var dome_sh := citadel_root.find_child("RajasEyeDomeShell", true, false)
	if dome_sh != null:
		skip_roots[dome_sh.get_instance_id()] = true
	for hs_v: Variant in hero_stations:
		if hs_v is Node and is_instance_valid(hs_v as Node):
			skip_roots[(hs_v as Node).get_instance_id()] = true
	# the fire picks (krator/fx/fire_picks.gd) keep their own flame meshes: batching them frees what the fire still drives
	for root_v: Node in [citadel_root, minarets_root]:
		if root_v != null:
			for fp: Node in root_v.find_children("Fire_*", "", true, false):
				if fp.is_in_group(KFirePicks.GROUP):
					skip_roots[fp.get_instance_id()] = true

	var unit_box := BoxMesh.new()
	unit_box.size = Vector3.ONE
	var unit_sphere := SphereMesh.new()
	unit_sphere.radius = 0.5
	unit_sphere.height = 1.0
	unit_sphere.radial_segments = 16
	unit_sphere.rings = 8
	var unit_dome: ArrayMesh = _build_hemisphere_mesh(1.0, 1.0, 24, 10, false)
	var unit_plane := PlaneMesh.new()
	unit_plane.size = Vector2.ONE
	var unit_quad := QuadMesh.new()
	unit_quad.size = Vector2.ONE
	var unit_cyls: Dictionary = {
		"sphere": unit_sphere,
		"dome": unit_dome,
		"plane": unit_plane,
		"quad": unit_quad,
	}

	for top_root: Node3D in [citadel_root, minarets_root]:
		if top_root == null:
			continue
		for lt_n: Node in top_root.find_children("*", "OmniLight3D", true, false):
			var olt := lt_n as OmniLight3D
			olt.shadow_enabled = false
			olt.distance_fade_enabled = true
			olt.distance_fade_begin = 420.0
			olt.distance_fade_length = 140.0
		for grp_node in top_root.get_children():
			if grp_node is Node3D:
				_batch_static_group(grp_node as Node3D, skip_roots, unit_box, unit_cyls)


static func _rel_xf_to_ancestor(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _has_skipped_ancestor(node: Node, stop_at: Node, skip_roots: Dictionary) -> bool:
	var cur: Node = node
	while cur != null and cur != stop_at:
		if skip_roots.has(cur.get_instance_id()):
			return true
		cur = cur.get_parent()
	return false


static func _batch_static_group(grp: Node3D, skip_roots: Dictionary, unit_box: BoxMesh, unit_cyls: Dictionary) -> void:
	# Batches static `BoxMesh` & straight `CylinderMesh` nodes into GPU `MultiMeshInstance3D`s per
	# `(shadow_mode, layers, vis_end, shape_kind, material)` — preserving 100% of custom `ArrayMesh`es
	# (stair landings, helical stair ribbons, annulus rings, domes, rugs, UV discs, Jamtokku plaques)
	# AND preserving exact per-instance `MODEL_MATRIX` UVs & normals!
	if skip_roots.has(grp.get_instance_id()):
		return
	var all_mis := grp.find_children("*", "MeshInstance3D", true, false)
	if all_mis.size() < 4:
		return
	var buckets: Dictionary = {}
	var bucket_keys: Array[String] = []
	var to_remove: Array[MeshInstance3D] = []

	for m_raw in all_mis:
		var mi := m_raw as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible or mi.skin != null:
			continue
		if _has_skipped_ancestor(mi, grp, skip_roots):
			continue
		# Preserve the 20 battered drum window panes explicitly audited as `BoxMesh` by `skywatch_test.gd`
		if mi.mesh is BoxMesh and absf((mi.mesh as BoxMesh).size.z - 0.05) < 0.01 and (mi.mesh as BoxMesh).size.y > 3.5:
			continue

		var shape_key := ""
		var proto_mesh: Mesh = null
		var local_scale := Vector3.ONE
		if mi.mesh is BoxMesh:
			var bm := mi.mesh as BoxMesh
			shape_key = "box"
			proto_mesh = unit_box
			local_scale = bm.size
		elif mi.mesh is CylinderMesh:
			var cm := mi.mesh as CylinderMesh
			if cm.bottom_radius <= 1e-5 or cm.top_radius < 0.0:
				continue
			var r_segs := maxi(6, cm.radial_segments)
			var ratio_k := int(round((cm.top_radius / cm.bottom_radius) * 100.0))
			shape_key = "cyl_%d_%d" % [r_segs, ratio_k]
			if not unit_cyls.has(shape_key):
				var ucm := CylinderMesh.new()
				ucm.top_radius = 0.5 * (float(ratio_k) / 100.0)
				ucm.bottom_radius = 0.5
				ucm.height = 1.0
				ucm.radial_segments = r_segs
				ucm.rings = 1
				unit_cyls[shape_key] = ucm
			proto_mesh = unit_cyls[shape_key] as CylinderMesh
			local_scale = Vector3(cm.bottom_radius * 2.0, cm.height, cm.bottom_radius * 2.0)
		elif mi.mesh is SphereMesh and not (mi.mesh as SphereMesh).is_hemisphere:
			var sm_s := mi.mesh as SphereMesh
			if sm_s.radius <= 1e-5 or sm_s.height <= 1e-5:
				continue
			shape_key = "sphere"
			proto_mesh = unit_cyls["sphere"] as SphereMesh
			local_scale = Vector3(sm_s.radius * 2.0, sm_s.height, sm_s.radius * 2.0)
		elif mi.mesh is TorusMesh:
			var tm_s := mi.mesh as TorusMesh
			if tm_s.outer_radius <= 1e-5 or tm_s.inner_radius <= 1e-5 or tm_s.outer_radius <= tm_s.inner_radius:
				continue
			var tr_k := int(round((tm_s.inner_radius / tm_s.outer_radius) * 100.0))
			shape_key = "torus_%d" % tr_k
			if not unit_cyls.has(shape_key):
				var utm := TorusMesh.new()
				utm.inner_radius = float(tr_k) / 100.0
				utm.outer_radius = 1.0
				utm.rings = 20
				utm.ring_segments = 8
				unit_cyls[shape_key] = utm
			proto_mesh = unit_cyls[shape_key] as TorusMesh
			local_scale = Vector3(tm_s.outer_radius, tm_s.outer_radius, tm_s.outer_radius)
		elif mi.has_meta("dome_rad_h"):
			var drh: Vector2 = mi.get_meta("dome_rad_h") as Vector2
			if drh.x <= 1e-5 or drh.y <= 1e-5:
				continue
			shape_key = "dome"
			proto_mesh = unit_cyls["dome"] as ArrayMesh
			local_scale = Vector3(drh.x, drh.y, drh.x)
		elif mi.mesh is PlaneMesh and (mi.mesh as PlaneMesh).orientation == PlaneMesh.FACE_Y and (mi.mesh as PlaneMesh).subdivide_width == 0 and (mi.mesh as PlaneMesh).subdivide_depth == 0:
			var pm_s := mi.mesh as PlaneMesh
			if pm_s.size.x <= 1e-4 or pm_s.size.y <= 1e-4:
				continue
			shape_key = "plane"
			proto_mesh = unit_cyls["plane"] as PlaneMesh
			local_scale = Vector3(pm_s.size.x, 1.0, pm_s.size.y)
		elif mi.mesh is QuadMesh and (mi.mesh as QuadMesh).orientation == QuadMesh.FACE_Z and (mi.mesh as QuadMesh).subdivide_width == 0 and (mi.mesh as QuadMesh).subdivide_depth == 0:
			var qm_s := mi.mesh as QuadMesh
			if qm_s.size.x <= 1e-4 or qm_s.size.y <= 1e-4:
				continue
			shape_key = "quad"
			proto_mesh = unit_cyls["quad"] as QuadMesh
			local_scale = Vector3(qm_s.size.x, qm_s.size.y, 1.0)
		else:
			# Cull small unbatched indoor details (rugs, cups, plaques) at distance while keeping stairs/vaults untouched!
			if grp.name != "SpirePilgrimStairways" and mi.visibility_range_end <= 0.0 and not (mi.mesh is QuadMesh):
				var long_d: float = (mi.transform * mi.mesh.get_aabb()).get_longest_axis_size()
				if long_d <= 1.65:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 72.0
					mi.visibility_range_end_margin = 8.0
				elif long_d <= 5.2:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 135.0
					mi.visibility_range_end_margin = 12.0
			continue

		var rel_mi := _rel_xf_to_ancestor(mi, grp)
		if rel_mi.basis.determinant() <= 0.0:
			continue
		var can_merge := true
		for ch in mi.get_children():
			if not (ch is StaticBody3D or ch is Node3D):
				can_merge = false
				break
		if not can_merge:
			continue

		var mi_kids := mi.get_children().duplicate()
		for ch2 in mi_kids:
			var ch3 := ch2 as Node3D
			var ch_xf := rel_mi * ch3.transform
			mi.remove_child(ch3)
			grp.add_child(ch3)
			ch3.transform = ch_xf

		var mat: Material = mi.get_surface_override_material(0)
		if mat == null:
			mat = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		var sh_mode: int = int(mi.cast_shadow)
		var lay: int = mi.layers
		var vis_i: int = int(round(mi.visibility_range_end))
		var mid := mat.get_instance_id() if mat != null else 0
		var mdim: float = maxf(local_scale.x, maxf(local_scale.y, local_scale.z))
		var size_tier: int = 0 if mdim <= 0.72 else (1 if mdim <= 2.25 else 2)
		var bkey := "%d|%d|%d|%d|%s|%d" % [sh_mode, lay, vis_i, size_tier, shape_key, mid]
		if not buckets.has(bkey):
			buckets[bkey] = {
				"mesh": proto_mesh,
				"mat": mat,
				"sh": sh_mode,
				"lay": lay,
				"vis_end": mi.visibility_range_end,
				"vis_margin": mi.visibility_range_end_margin,
				"size_tier": size_tier,
				"xfs": [],
			}
			bucket_keys.append(bkey)
		var inst_xf := rel_mi * Transform3D(Basis.from_scale(local_scale), Vector3.ZERO)
		(buckets[bkey]["xfs"] as Array).append(inst_xf)
		to_remove.append(mi)

	for bkey2 in bucket_keys:
		var b: Dictionary = buckets[bkey2]
		var xfs: Array = b["xfs"]
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = b["mesh"] as Mesh
		mm.instance_count = xfs.size()
		for i_xf in xfs.size():
			mm.set_instance_transform(i_xf, xfs[i_xf] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "InstancedArch_" + bkey2.replace("|", "_")
		mmi.multimesh = mm
		var b_mat: Material = b["mat"] as Material
		mmi.material_override = b_mat
		var stier: int = int(b["size_tier"])
		var is_ornament: bool = bkey2.contains("|torus_") or bkey2.contains("|sphere|")
		var is_emissive: bool = (b_mat is StandardMaterial3D and (b_mat as StandardMaterial3D).emission_enabled) or b_mat is ShaderMaterial and (b_mat == _lit_or_stained_check(b_mat))
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (is_ornament or stier < 2 or is_emissive) else (b["sh"] as GeometryInstance3D.ShadowCastingSetting)
		mmi.layers = int(b["lay"])
		var ve: float = float(b["vis_end"])
		if ve > 0.0:
			mmi.visibility_range_end = ve
			mmi.visibility_range_end_margin = float(b["vis_margin"])
		elif not is_emissive:
			if stier == 0:
				mmi.visibility_range_end = 56.0
				mmi.visibility_range_end_margin = 6.0
			elif is_ornament or stier == 1:
				mmi.visibility_range_end = 115.0
				mmi.visibility_range_end_margin = 10.0
		grp.add_child(mmi)

	for old_mi in to_remove:
		if old_mi.get_parent() != null:
			old_mi.get_parent().remove_child(old_mi)
		old_mi.free()


static func _lit_or_stained_check(m: Material) -> Material:
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		if sm.get_shader_parameter("night_glow") != null or sm.get_shader_parameter("back_glow") != null:
			return m
	return null


static func _door_sub_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	mi.visibility_range_end_margin = 8.0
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


func _spawn_spire_wash_light(parent: Node3D, pos: Vector3, energy: float, lrange: float, col: Color = Color(1.0, 0.65, 0.27)) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.omni_range = lrange
	ol.omni_attenuation = 1.18
	ol.light_energy = 0.0
	ol.visible = false
	parent.add_child(ol)
	dynamic_fire_lights.append({"light": ol, "base_energy": energy, "phase": float(dynamic_fire_lights.size()) * 0.85, "always_on": false})


func _spawn_bonfire_particles_and_light(parent: Node3D, pos: Vector3, energy: float, lrange: float) -> void:
	# the fire picks (krator/fx/fire_picks.gd; KFxSwitch "bonfire"): the court's great fire a bonfire with heat haze over it
	# (krator/fx/heat_haze.gd), the pylons' a brazier; their light stays this builder's flickering one below. With the
	# switch off, or the pack missing, the sprite fire as before
	if KFxSwitch.on("bonfire"):
		var big := energy >= 5.0
		var foot := pos - Vector3(0.0, 0.75, 0.0)
		var pick := KFirePicks.place(parent, "bonfire" if big else "brazier", foot, {"light": false, "scale": 1.0 if big else 1.3})
		if pick != null:
			if big:
				KHeatHaze.make(parent, foot, 2.0, 3.0)
			_add_bonfire_light(parent, pos, energy, lrange)
			return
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
	_add_bonfire_light(parent, pos, energy, lrange)


func _add_bonfire_light(parent: Node3D, pos: Vector3, energy: float, lrange: float) -> void:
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
	stats["priests_and_scholars"] = int(stats["priests_and_scholars"]) + 1
	if DirAccess.dir_exists_absolute("res://data/characters/pieces/mpfb_male"):
		return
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


func _ensure_catalog_loader() -> void:
	if _catalog_loader != null:
		return
	var vl := KratorVehiclesLoaderScript.new()
	var needed_keys: Array[String] = [
		"jimjam_court_map_table",
		"jimjam_court_armillary",
		"jimjam_court_chronograph",
		"jimjam_court_gaddi",
		"jimjam_court_strongbox",
		"jimjam_common_desk",
		"jimjam_common_brass_lamp",
		"jimjam_common_almanac_press",
		"jimjam_common_paper_vat",
		"jimjam_common_almanac_shelf",
		"jimjam_common_almirah",
		"jimjam_common_table",
	]
	var only_map: Dictionary = {}
	for k_p: String in needed_keys:
		only_map["catalog-props:%s#0" % k_p] = true
	vl.set("only_protos", only_map)
	vl.call("ensure_collection", "catalog-props")
	_catalog_loader = vl


func _place_catalog_prop(
	parent: Node3D,
	prop_key: String,
	pos: Vector3,
	yaw_rad: float,
	rec: Dictionary,
	col_size: Vector3 = Vector3.ZERO
) -> Node3D:
	_ensure_catalog_loader()
	var cat_batch := parent.get_node_or_null("CatalogPropsBatch") as Node3D
	if cat_batch == null:
		cat_batch = Node3D.new()
		cat_batch.name = "CatalogPropsBatch"
		parent.add_child(cat_batch)

	var xform := Transform3D(Basis(Vector3.UP, yaw_rad), pos)
	var proto: Dictionary = _catalog_loader.call("get_proto", "catalog-props", prop_key, 0) as Dictionary
	var surfs: Array = proto.get("surfaces", []) as Array
	for si: int in range(surfs.size()):
		var sf: Dictionary = surfs[si] as Dictionary
		var am := sf.get("array_mesh") as ArrayMesh
		if am == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.transform = xform
		mi.material_override = sf.get("material") as Material
		mi.set_meta("krator_piece_record", rec)
		mi.visibility_range_end = 90.0
		mi.visibility_range_end_margin = 10.0
		cat_batch.add_child(mi)

	if col_size != Vector3.ZERO:
		var sb := StaticBody3D.new()
		sb.name = "Col_" + prop_key
		sb.transform = Transform3D(Basis(Vector3.UP, yaw_rad), pos + Vector3(0.0, col_size.y * 0.5, 0.0))
		sb.set_meta("krator_piece_record", rec)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = col_size
		cs.shape = bs
		sb.add_child(cs)
		parent.add_child(sb)
	return cat_batch


func _finish_catalog_props_batch(parent: Node3D, rec: Dictionary) -> void:
	var cat_batch := parent.get_node_or_null("CatalogPropsBatch") as Node3D
	if cat_batch == null:
		return
	_batch_node_child_meshes(cat_batch, 90.0)
	var comb := cat_batch.get_node_or_null("CombinedJoinery")
	if comb != null:
		comb.set_meta("krator_piece_record", rec)


func _spawn_hero_station(
	parent: Node3D,
	station_id: String,
	local_pos: Vector3,
	yaw_rad: float,
	landmark_label: String
) -> Node3D:
	var rig := KratorHeroStationRigScript.make(station_id, Transform3D(Basis(Vector3.UP, yaw_rad), local_pos))
	if rig != null:
		rig.set_meta("landmark", landmark_label)
		parent.add_child(rig)
		hero_stations.append(rig)
	return rig


func _build_chief_astronomer_office(root: Node3D, people_root: Node3D, pos: Vector3) -> void:
	var w: float = 15.6
	var d: float = 11.6
	var wt: float = 0.72
	var fy1: float = 0.16
	var fy2: float = 5.44
	var h_tot: float = 9.64
	var in_w: float = w - wt * 2.0
	var in_d: float = d - wt * 2.0
	var z_f: float = d * 0.5 - wt * 0.5
	var grp := _make_record_group(
		root,
		"sw_chief_astronomer_office",
		"Mahā-Jyōtisa Kāryālaya — Chief Astronomer's Office & Chambers",
		"sw_chief_office",
		pos,
		w,
		d,
		h_tot + 3.0,
		2,
		true
	)
	var rec: Dictionary = grp.get_meta("krator_piece_record") as Dictionary

	# Solid stone foundation plinth, warm wood ground floor, and smooth threshold walk ramp
	_add_box(grp, Vector3(0.0, -0.35, 0.0), Vector3(w + 0.8, 0.72, d + 0.8), "basalt_plinth", true)
	_add_box(grp, Vector3(0.0, 0.08, 0.0), Vector3(w, fy1, d), "wood_floor", true)
	_add_box(grp, Vector3(0.0, 0.06, d * 0.5 + 0.65), Vector3(5.6, 0.12, 1.4), "floor_flagstone", true)
	_add_walk_ramp(grp, Vector3(0.0, 0.02, d * 0.5 + 1.40), Vector3(0.0, fy1, d * 0.5 - 0.10), 3.4, "floor_flagstone", true)

	# 2-Story Exterior Masonry Shell (`d - 2 * wt` side walls -> zero corner Z-fighting!)
	_add_box(grp, Vector3(0.0, h_tot * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h_tot, wt), "brick", true)
	_add_box(grp, Vector3(-w * 0.5 + wt * 0.5, h_tot * 0.5, 0.0), Vector3(wt, h_tot, in_d), "band_brick", true)
	_add_box(grp, Vector3(w * 0.5 - wt * 0.5, h_tot * 0.5, 0.0), Vector3(wt, h_tot, in_d), "band_brick", true)
	# South (`+Z`) facade piers, Story-1 lintel spandrel, Story-2 balcony jambs & lintel
	_add_box(grp, Vector3(-4.70, h_tot * 0.5, z_f), Vector3(6.20, h_tot, wt), "band_brick", true)
	_add_box(grp, Vector3(4.70, h_tot * 0.5, z_f), Vector3(6.20, h_tot, wt), "band_brick", true)
	_add_box(grp, Vector3(0.0, 4.575, z_f), Vector3(3.20, 1.73, wt - 0.02), "marble", true)
	_add_box(grp, Vector3(-1.40, 6.99, z_f), Vector3(0.40, 3.10, wt - 0.02), "band_brick", true)
	_add_box(grp, Vector3(1.40, 6.99, z_f), Vector3(0.40, 3.10, wt - 0.02), "band_brick", true)
	_add_box(grp, Vector3(0.0, 9.09, z_f), Vector3(3.20, 1.10, wt - 0.02), "marble", true)

	# Operable Ground-Floor Entrance & Story-2 Glazed Balcony Double Door
	_register_portal_door(grp, "chief_astronomer_office_door", "Chief Astronomer's Ephemeris Office", Vector3(0.0, fy1, z_f), 0.0, 3.20, 3.55)
	_register_portal_door(grp, "chief_chambers_balcony_door", "Chief Astronomer's Star Balcony", Vector3(0.0, fy2, z_f), 0.0, 2.40, 3.10, "glazed")

	# Second-Floor Deck (`y = 5.20..5.44`, split cleanly around West stairwell `x in -7.08..-4.75, z in -2.85..+5.08`)
	_add_box(grp, Vector3(1.165, 5.32, 0.0), Vector3(11.83, 0.24, 10.16), "wood_floor", true)
	_add_box(grp, Vector3(1.165, 5.18, 0.0), Vector3(11.80, 0.04, 10.12), "plaster_cream", false)
	for bz_c: float in [-3.4, -1.1, 1.2, 3.5]:
		_add_box(grp, Vector3(1.165, 5.08, bz_c), Vector3(11.80, 0.18, 0.22), "timber_dark", false)
	# North-West Upper Stair Landing (`x in -7.08..-4.75, z in -5.08..-2.85`)
	_add_box(grp, Vector3(-5.915, 5.32, -3.965), Vector3(2.33, 0.24, 2.23), "wood_floor", true)

	# Smooth Physics Stair Ramp (`37.0 deg` slope, `normal.y = 0.798`, `2.04 m` wide) + Stepped Teak Treads & Guardrail
	_add_walk_ramp(grp, Vector3(-5.90, fy1, 4.10), Vector3(-5.90, fy2, -2.90), 2.04, "timber_teak", false)
	for si: int in range(22):
		var t0: float = float(si) / 22.0
		var t1: float = float(si + 1) / 22.0
		var sz_s: float = lerpf(4.10, -2.90, (t0 + t1) * 0.5)
		var sy_s: float = lerpf(fy1, fy2, t1)
		_add_box(grp, Vector3(-5.90, sy_s - 0.04, sz_s), Vector3(2.02, 0.08, 0.34), "timber_teak", false)
		_add_box(grp, Vector3(-5.90, sy_s - 0.14, sz_s + 0.15), Vector3(2.00, 0.20, 0.04), "timber_dark", false)
	_add_box(grp, Vector3(-4.70, fy2 + 0.48, 1.085), Vector3(0.10, 0.96, 7.87), "timber_teak", true)
	_add_box(grp, Vector3(-4.70, fy2 + 0.98, 1.085), Vector3(0.14, 0.07, 7.92), "timber_dark", false)
	_add_box(grp, Vector3(-4.82, 1.65, 0.60), Vector3(0.12, 2.98, 7.10), "timber_dark", false)

	# South Story-2 Projecting Star-Jharokha Balcony, Supporting Columns, Parapet & Sighting Astrolabe
	_add_box(grp, Vector3(0.0, 5.32, 6.625), Vector3(5.40, 0.24, 1.65), "marble_warm", true)
	interiors.add_articulated_column(grp, Vector3(-2.35, 0.0, 6.45), 0.23, 5.20, "marble", true)
	interiors.add_articulated_column(grp, Vector3(2.35, 0.0, 6.45), 0.23, 5.20, "marble", true)
	_add_box(grp, Vector3(0.0, fy2 + 0.51, 7.36), Vector3(5.40, 1.02, 0.18), "marble", true)
	_add_box(grp, Vector3(-2.61, fy2 + 0.51, 6.58), Vector3(0.18, 1.02, 1.56), "marble", true)
	_add_box(grp, Vector3(2.61, fy2 + 0.51, 6.58), Vector3(0.18, 1.02, 1.56), "marble", true)
	_add_box(grp, Vector3(0.0, fy2 + 1.04, 7.36), Vector3(5.48, 0.06, 0.24), "brass", false)
	_add_box(grp, Vector3(-2.61, fy2 + 1.04, 6.58), Vector3(0.24, 0.06, 1.62), "brass", false)
	_add_box(grp, Vector3(2.61, fy2 + 1.04, 6.58), Vector3(0.24, 0.06, 1.62), "brass", false)
	_add_cyl(grp, Vector3(1.75, fy2 + 0.55, 6.85), 0.06, 0.14, 1.10, 10, "brass_dark", false)
	interiors._torus(grp, Vector3(1.75, fy2 + 1.24, 6.85), 0.16, 0.20, "brass", Vector3(0.35, 0.0, 0.0))

	# Canonical Jamtokku Architrave Plaque mounted on sunlit Balcony Fascia (`z = 7.56`)
	_spawn_sign_board(grp, "Mahā-Jyōtisa Kāryālaya.", Vector3(0.0, 5.32, 7.56), 0.0)

	# Exterior Corner Quoins, Mid-Story Belt Course, Teal Ceramic Friezes & 2-Story Windows
	for qx: float in [-1.0, 1.0]:
		for qz: float in [-1.0, 1.0]:
			_add_box(grp, Vector3(qx * (w * 0.5 + 0.04), h_tot * 0.5, qz * (d * 0.5 + 0.04)), Vector3(0.42, h_tot, 0.42), "marble_warm", false)
	_add_box(grp, Vector3(0.0, 5.32, 0.0), Vector3(w + 0.28, 0.26, d + 0.28), "marble", false)
	_add_box(grp, Vector3(0.0, 5.02, 0.0), Vector3(w + 0.16, 0.28, d + 0.16), "teal_frieze", false)
	_add_box(grp, Vector3(0.0, h_tot - 0.28, 0.0), Vector3(w + 0.16, 0.34, d + 0.16), "teal_frieze", false)
	for wy_f: float in [2.55, 7.35]:
		for fx: float in [-4.95, 4.95]:
			_add_box(grp, Vector3(fx, wy_f, d * 0.5 + 0.05), Vector3(2.4, 1.65, 0.08), "lit_window", false)
			_add_box(grp, Vector3(fx, wy_f - 0.89, d * 0.5 + 0.14), Vector3(2.7, 0.14, 0.28), "marble_warm", false)
			_add_box(grp, Vector3(fx, wy_f + 0.90, d * 0.5 + 0.16), Vector3(2.8, 0.16, 0.32), "timber_dark", false)
		for bx: float in [-4.50, 4.50]:
			_add_box(grp, Vector3(bx, wy_f, -d * 0.5 - 0.05), Vector3(2.5, 1.65, 0.08), "lit_window", false)
			_add_box(grp, Vector3(bx, wy_f - 0.89, -d * 0.5 - 0.14), Vector3(2.8, 0.14, 0.28), "marble_warm", false)
			_add_box(grp, Vector3(bx, wy_f + 0.90, -d * 0.5 - 0.16), Vector3(2.9, 0.16, 0.32), "timber_dark", false)
		for sx: float in [-1.0, 1.0]:
			for sz_w: float in [-2.40, 2.40]:
				_add_box(grp, Vector3(sx * (w * 0.5 + 0.05), wy_f, sz_w), Vector3(0.08, 1.65, 2.6), "lit_window", false)
				_add_box(grp, Vector3(sx * (w * 0.5 + 0.14), wy_f - 0.89, sz_w), Vector3(0.26, 0.14, 2.9), "marble_warm", false)
				_add_box(grp, Vector3(sx * (w * 0.5 + 0.16), wy_f + 0.90, sz_w), Vector3(0.30, 0.16, 3.0), "timber_dark", false)

	# Ground-floor Dado Wainscoting along East/North/South walls (keeping West stair wall open)
	_add_box(grp, Vector3(in_w * 0.5 - 0.046, fy1 + 0.62, 0.0), Vector3(0.08, 1.18, in_d - 0.18), "timber_teak", false)
	_add_box(grp, Vector3(in_w * 0.5 - 0.076, fy1 + 1.24, 0.0), Vector3(0.14, 0.08, in_d - 0.18), "timber_dark", false)
	_add_box(grp, Vector3(1.10, fy1 + 0.62, -in_d * 0.5 + 0.046), Vector3(in_w - 2.35, 1.18, 0.08), "timber_teak", false)
	_add_box(grp, Vector3(1.10, fy1 + 1.24, -in_d * 0.5 + 0.076), Vector3(in_w - 2.35, 0.08, 0.14), "timber_dark", false)
	for s_sx: float in [-1.0, 1.0]:
		var sx_w: float = -4.25 if s_sx < 0.0 else 4.30
		var s_len: float = 2.60 if s_sx < 0.0 else 5.20
		_add_box(grp, Vector3(sx_w, fy1 + 0.62, in_d * 0.5 - 0.046), Vector3(s_len, 1.18, 0.08), "timber_teak", false)
		_add_box(grp, Vector3(sx_w, fy1 + 1.24, in_d * 0.5 - 0.076), Vector3(s_len, 0.08, 0.14), "timber_dark", false)

	# Story-2 Room Shell Trim, Ceiling Coffer Beams, Roof Cornice, Domes & Chimney
	var upper_trim := Node3D.new()
	upper_trim.name = "UpperChambersTrim"
	upper_trim.position = Vector3(0.0, fy2 - 0.185, 0.0)
	grp.add_child(upper_trim)
	interiors.add_room_shell_trim(upper_trim, w, d, h_tot - fy2 + 0.10, wt, 2.4, 0.0, 5, true)

	_add_box(grp, Vector3(0.0, h_tot + 0.24, 0.0), Vector3(w + 0.8, 0.48, d + 0.8), "marble", true)
	_add_dome(grp, Vector3(0.4, h_tot + 0.48, -0.2), 3.1, 2.45, "domeGold")
	_add_dome(grp, Vector3(-5.4, h_tot + 0.48, 0.0), 1.55, 1.35, "verdigris")
	_add_dome(grp, Vector3(5.6, h_tot + 0.48, 0.0), 1.55, 1.35, "verdigris")
	_add_box(grp, Vector3(1.40, h_tot + 1.15, -4.90), Vector3(0.92, 1.60, 0.82), "band_brick", false)
	_add_box(grp, Vector3(1.40, h_tot + 2.02, -4.90), Vector3(1.08, 0.14, 0.98), "marble", false)

	# Story-1 Ephemeris Office Furnishings (`y = fy1 = 0.16`, keeping `x < -4.6` stair lane & `x = 0` door aisle clear)
	interiors.add_bordered_rug(grp, Vector3(1.10, fy1, 0.35), 4.8, 5.4, 0.0, "rug_indigo")
	_place_catalog_prop(grp, "jimjam_court_map_table", Vector3(0.90, fy1, -1.75), 0.0, rec, Vector3(2.2, 0.88, 1.35))
	# Star charts & brass sighting astrolabe resting directly on map table top (`y = fy1 + 0.882`)
	_add_box(grp, Vector3(0.52, fy1 + 0.902, -1.75), Vector3(0.54, 0.04, 0.40), "palm_paper", false)
	_add_box(grp, Vector3(1.32, fy1 + 0.912, -1.87), Vector3(0.38, 0.06, 0.28), "brass_dark", false)
	_add_cyl(grp, Vector3(1.32, fy1 + 0.96, -1.87), 0.14, 0.14, 0.04, 12, "brass", false)

	_place_catalog_prop(grp, "jimjam_court_gaddi", Vector3(0.90, fy1, -3.60), 0.0, rec, Vector3(2.0, 1.58, 1.41))
	_place_catalog_prop(grp, "jimjam_common_desk", Vector3(-2.45, fy1, 1.15), PI * 0.5, rec, Vector3(0.62, 0.82, 1.14))
	_place_catalog_prop(grp, "jimjam_common_desk", Vector3(4.25, fy1, 1.15), -PI * 0.5, rec, Vector3(0.62, 0.82, 1.14))
	_place_catalog_prop(grp, "jimjam_court_chronograph", Vector3(-3.20, fy1, -4.15), 0.25, rec, Vector3(0.96, 1.98, 0.52))
	_place_catalog_prop(grp, "jimjam_common_almanac_shelf", Vector3(-1.35, fy1, -4.35), 0.0, rec, Vector3(1.40, 1.80, 0.40))
	_place_catalog_prop(grp, "jimjam_common_almirah", Vector3(3.35, fy1, -4.30), 0.0, rec, Vector3(1.22, 2.00, 0.56))
	_place_catalog_prop(grp, "jimjam_court_strongbox", Vector3(5.85, fy1, 1.45), -PI * 0.5, rec, Vector3(0.65, 0.71, 1.16))
	_place_catalog_prop(grp, "jimjam_common_brass_lamp", Vector3(-1.35, fy1, -2.55), 0.0, rec, Vector3(0.44, 1.39, 0.44))
	_place_catalog_prop(grp, "jimjam_common_brass_lamp", Vector3(3.15, fy1, -2.55), 0.0, rec, Vector3(0.44, 1.39, 0.44))
	_spawn_hero_station(grp, "jj_companion_bell_escapement_rig", Vector3(5.25, fy1, -1.75), -PI * 0.5, "Chief Astronomer's Office Bell Escapement")
	interiors.build_brass_chandelier(grp, Vector3(0.90, 4.98, 0.0), 1.35, 0.68, interior_lights, 1.95, true)

	# Story-2 Private Chambers Furnishings (`y = fy2 = 5.44`, keeping stair landing & balcony doorway aisle clear)
	interiors.add_bordered_rug(grp, Vector3(0.80, fy2, 0.35), 5.2, 6.0, 0.0, "rug_crimson")
	interiors.build_banded_brick_hearth(grp, Vector3(1.40, fy2, -d * 0.5 + wt + 0.32), 0.0, 4.0, dynamic_fire_lights)
	interiors.build_canopy_bed(grp, Vector3(5.20, fy2, -2.60), -PI * 0.5, "robe_crimson", "silk_turquoise")
	interiors.build_carved_jali_screen(grp, Vector3(3.35, fy2, -2.60), PI * 0.5)
	interiors.build_teak_almirah(grp, Vector3(6.45, fy2, 0.65), -PI * 0.5)
	interiors.build_longsong_bookcase(grp, Vector3(-1.60, fy2, -4.45), 0.0, 2.8, 3.3, 0.52, false, 0.0, true)
	interiors.build_takht_divan(grp, Vector3(-2.20, fy2, 1.80), PI * 0.5)
	_place_catalog_prop(grp, "jimjam_common_table", Vector3(1.20, fy2, -1.35), 0.0, rec, Vector3(1.91, 0.79, 0.97))
	interiors.build_scholar_chair(grp, Vector3(1.20, fy2, -2.05), 0.0, "robe_crimson")
	_place_catalog_prop(grp, "jimjam_court_armillary", Vector3(5.10, fy2, 3.10), -0.4, rec, Vector3(0.98, 1.84, 0.98))
	interiors.build_five_wick_brass_lamp(grp, Vector3(-0.15, fy2, -4.25))
	interiors.build_five_wick_brass_lamp(grp, Vector3(2.95, fy2, -4.25))
	interiors.build_brass_chandelier(grp, Vector3(0.80, h_tot - 0.42, 0.20), 1.55, 0.70, interior_lights, 1.95, true)

	_finish_catalog_props_batch(grp, rec)
	_spawn_priest_figure(people_root, pos + Vector3(0.90, fy1, -2.85), 0.0, "robe_crimson", true)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 2


func _build_terrace_ground_print_shop(root: Node3D, pos: Vector3) -> void:
	# Tucked cleanly beneath `sw_east_scribe_terrace` (`y1 = 11.52`, slab bottom `11.08 m`), keeping top <= `10.88 m` (`h = 6.36 m`)
	# and clearing East Lower Stair (`x <= 9.7 m`) and East retaining wall (`x >= 31.975 m`).
	var w: float = 19.6
	var d: float = 12.4
	var h: float = 6.36
	var wt: float = 0.72
	var fy: float = 0.08
	var grp := _make_record_group(
		root,
		"sw_almanac_print_shop",
		"Raja-Panycāngga Mudhrana-Shālā — Royal Almanac Print Shop",
		"sw_print_shop",
		pos,
		w,
		d,
		h,
		1,
		true
	)
	var rec: Dictionary = grp.get_meta("krator_piece_record") as Dictionary

	# Solid stone floor slab + exterior East Forecourt flagstone apron + smooth entrance ramp (`4.52 -> 4.60 m`)
	_add_box(grp, Vector3(0.0, -0.30, 0.0), Vector3(w + 0.6, 0.60, d + 0.6), "basalt_plinth", true)
	_add_box(grp, Vector3(0.0, fy * 0.5, 0.0), Vector3(w, fy, d), "floor_flagstone", true)
	_add_box(grp, Vector3(0.0, -0.06, d * 0.5 + 1.8), Vector3(20.4, 0.12, 3.8), "floor_flagstone", true)
	_add_walk_ramp(grp, Vector3(0.0, -0.02, d * 0.5 + 1.05), Vector3(0.0, fy, d * 0.5 - 0.10), 3.4, "floor_flagstone", true)

	# Retaining Arcade Walls (`d - 2 * wt` side walls -> zero corner Z-fighting!)
	_add_box(grp, Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), "brick", true)
	_add_box(grp, Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "band_brick", true)
	_add_box(grp, Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "band_brick", true)
	# South Facade piers + lintel (`3.40 m` wide South portal centered at `x = 0`)
	_add_box(grp, Vector3(-5.75, h * 0.5, d * 0.5 - wt * 0.5), Vector3(8.1, h, wt), "band_brick", true)
	_add_box(grp, Vector3(5.75, h * 0.5, d * 0.5 - wt * 0.5), Vector3(8.1, h, wt), "band_brick", true)
	_add_box(grp, Vector3(0.0, 5.12, d * 0.5 - wt * 0.5), Vector3(3.4, 2.48, wt - 0.02), "marble", true)

	# Structural Arcade Pilasters + Flat Roof Cornice Slab (`top = 4.52 + 6.36 = 10.88 m < 11.08 m`)
	for px_p: float in [-8.8, -3.6, 3.6, 8.8]:
		_add_box(grp, Vector3(px_p, h * 0.5, d * 0.5 + 0.08), Vector3(0.68, h - 0.36, 0.24), "interior_ashlar", false)
	_add_box(grp, Vector3(0.0, h - 0.20, 0.0), Vector3(w + 0.4, 0.40, d + 0.4), "marble", true)

	# Windows, frieze, Jamtokku architrave sign & operable carved teak door
	for wx_p: float in [-5.8, 5.8]:
		_add_box(grp, Vector3(wx_p, 2.85, d * 0.5 + 0.05), Vector3(3.0, 1.95, 0.08), "lit_window", false)
		_add_box(grp, Vector3(wx_p, 1.82, d * 0.5 + 0.16), Vector3(3.4, 0.14, 0.30), "marble_warm", false)
	_add_box(grp, Vector3(0.0, h - 0.56, d * 0.5 + 0.05), Vector3(w + 0.16, 0.36, 0.14), "teal_frieze", false)
	_spawn_sign_board(grp, "Raja-Panycāngga Mudhrana-Shālā.", Vector3(0.0, 4.78, d * 0.5 + 0.16), 0.0)
	_register_portal_door(grp, "almanac_print_shop_door", "Royal Almanac Print Shop", Vector3(0.0, fy, d * 0.5 - wt * 0.5), 0.0, 3.40, 3.80)
	interiors.add_room_shell_trim(grp, w, d, h - 0.40, wt, 3.4, 0.0, 5, true)

	# Furnishings: Hero Animated Kauntavan Block Press + Catalog Press, Pulp Vat, Shelves, Binding Table & Drying Lines
	interiors.add_bordered_rug(grp, Vector3(0.0, fy, 1.2), 5.0, 5.4, 0.0, "rug_crimson")
	_spawn_hero_station(grp, "jj_kauntavan_block_press_rig", Vector3(-3.8, fy, -1.6), 0.0, "Kauntavan Almanac & Kalamkari Press")
	_place_catalog_prop(grp, "jimjam_common_almanac_press", Vector3(3.4, fy, -2.0), 0.0, rec, Vector3(1.38, 1.91, 0.99))
	_place_catalog_prop(grp, "jimjam_common_paper_vat", Vector3(6.6, fy, 0.4), PI * 0.5, rec, Vector3(1.06, 0.96, 1.65))
	_place_catalog_prop(grp, "jimjam_common_almanac_shelf", Vector3(-7.4, fy, -4.75), 0.0, rec, Vector3(1.40, 1.80, 0.40))
	_place_catalog_prop(grp, "jimjam_common_almanac_shelf", Vector3(0.0, fy, -4.75), 0.0, rec, Vector3(1.40, 1.80, 0.40))
	_place_catalog_prop(grp, "jimjam_common_table", Vector3(3.6, fy, 1.8), 0.0, rec, Vector3(1.91, 0.79, 0.97))
	_place_catalog_prop(grp, "jimjam_common_desk", Vector3(-6.8, fy, 2.2), PI * 0.5, rec, Vector3(0.62, 0.82, 1.14))
	_place_catalog_prop(grp, "jimjam_court_strongbox", Vector3(-7.6, fy, -2.2), PI * 0.5, rec, Vector3(0.65, 0.71, 1.16))
	_place_catalog_prop(grp, "jimjam_common_brass_lamp", Vector3(-2.6, fy, 4.4), 0.0, rec, Vector3(0.44, 1.39, 0.44))
	_place_catalog_prop(grp, "jimjam_common_brass_lamp", Vector3(2.6, fy, 4.4), 0.0, rec, Vector3(0.44, 1.39, 0.44))
	_finish_catalog_props_batch(grp, rec)

	# Bound almanac stacks & unprinted palm-paper reams resting physically on the collation table (`y = fy + 0.786`)
	_add_box(grp, Vector3(3.25, fy + 0.92, 1.80), Vector3(0.48, 0.26, 0.36), "palm_paper", false)
	_add_box(grp, Vector3(3.95, fy + 0.90, 1.80), Vector3(0.42, 0.22, 0.34), "books_default", false)

	# Overhead twin brass drying lines with fresh broadsheet folio sheets hanging safely at `y = 3.25 m`
	for line_z: float in [-0.4, 2.8]:
		_add_box(grp, Vector3(0.0, 3.65, line_z), Vector3(14.8, 0.03, 0.03), "brass_dark", false)
		for sh_i: int in range(6):
			var sx_l: float = -6.0 + float(sh_i) * 2.4
			_add_box(grp, Vector3(sx_l, 3.28, line_z), Vector3(0.56, 0.72, 0.018), "palm_paper", false)

	interiors.build_brass_chandelier(grp, Vector3(-3.8, h - 0.55, 0.2), 1.9, 0.65, interior_lights, 1.90, true)
	interiors.build_brass_chandelier(grp, Vector3(3.8, h - 0.55, 0.2), 1.9, 0.65, interior_lights, 1.90, false)
	walk_audit_waypoints["almanac_print_shop"] = pos + Vector3(0.0, fy + 0.04, 0.6)
	stats["walkable_chambers"] = int(stats["walkable_chambers"]) + 1
