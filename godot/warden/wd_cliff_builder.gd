extends RefCounted
## Shared Multi-Bench Cliff Terrain, Gravity Hydrology, Kit & Cave-Hall Builder for the 5 Warden Cliff Towns
## (`godot/warden/wd_cliff_builder.gd`, `03-WARDEN-CLIFF-TOWNS-GODOT.md` §1-§4):
##   - Builds 2- or 3-bench stepped South-Rim scarp relief (`riftrim` 6-layer PBR ground + `KBuild` stratified
##     sandstone/basalt cliff overhangs, rock-cut `wd-chaitya` vaults, and walkable switchback stair-streets).
##   - Gravity-fed meltwater cascades (`water_flow.gdshader`) & mid-wall bedding-plane spring cisterns (`water_still.gdshader`).
##   - Places `warden-cliff.glb` (`wd-octagon` shingle `#0,#3` vs glazed ochre `#1,#2`, `wd-chaitya`, `wd-alcove`,
##     `wd-gallery`, `wd-bridge`, `wd-hoist`), shared `KmArch.build_round_kiva`, and `WdRopeHoist` basket-hoists.
##   - Strictly `0` `ConcavePolygonShape3D` trimesh colliders and `0` English `Label3D`s.

const KBuild := preload("res://krator/kbuild.gd")
const KmArch := preload("res://kimr/km_arch.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const KitLighting := preload("res://krator/kit_lighting.gd")
const WdRopeHoist := preload("res://warden/wd_rope_hoist.gd")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

## Canonical site specs — note local relief uses walkable `1:1` architectural riser heights anchored at the
## true lower-bench datum (`+950 m`, `+920 m`, `+1,250 m`, `+1,050 m`, `+1,180 m`) while HUD/metadata records
## both local bench elevations and macro Scale Model `5.1e45` rim elevations, keeping stair-streets continuously
## walkable (`slope <= 29 deg`, `step <= 0.18 m`) alongside fast `WdRopeHoist` counterweight derricks!
const SITES := {
	"high_eave": {
		"key": "high_eave",
		"pin_id": "swardheave01",
		"name": "High-Eave",
		"subtitle": "Western Warden Capital & Draco-Wall Bench (+950 -> +1,460 -> +1,750 m · 2,200 pop)",
		"px": Vector2(568.0, 1572.0),
		"pressure": 0.92,
		"pop": 2200,
		"benches": [950.0, 992.0, 1034.0],
		"canon_bands_m": [950, 1460, 1750],
		"gorge_half_w": 15.0,
		"twin_falls": true,
		"hoist_xs": [-44.0, 44.0, -76.0],
		"extra_bridges": 2,
		"loj_cable": false,
		"ley_eyestone": false,
	},
	"sun_shelf": {
		"key": "sun_shelf",
		"pin_id": "swardsunsh01",
		"name": "Sun-Shelf",
		"subtitle": "Eastern Warden Capital, Mist-Tea Galleries & Gila-Wall Bench (+920 -> +1,440 -> +1,720 m · 2,600 pop)",
		"px": Vector2(674.0, 1602.0),
		"pressure": 0.93,
		"pop": 2600,
		"benches": [920.0, 962.0, 1004.0],
		"canon_bands_m": [920, 1440, 1720],
		"gorge_half_w": 12.0,
		"twin_falls": false,
		"hoist_xs": [-48.0, 48.0, 82.0],
		"extra_bridges": 1,
		"loj_cable": false,
		"ley_eyestone": false,
	},
	"cleft_town": {
		"key": "cleft_town",
		"pin_id": "swardcleft01",
		"name": "Cleft-Town",
		"subtitle": "Waterfall Fissure-Town & Criss-Crossing Suspension Bridges (+1,250 -> +1,720 m · 1,100 pop)",
		"px": Vector2(524.0, 1556.0),
		"pressure": 0.88,
		"pop": 1100,
		"benches": [1250.0, 1294.0, 1332.0],
		"canon_bands_m": [1250, 1510, 1720],
		"gorge_half_w": 21.0,
		"twin_falls": true,
		"hoist_xs": [-46.0, 46.0],
		"extra_bridges": 3,
		"loj_cable": false,
		"ley_eyestone": false,
	},
	"spire_ledge": {
		"key": "spire_ledge",
		"pin_id": "swardspire01",
		"name": "Spire-Ledge",
		"subtitle": "Easternmost Hoist-Market & Loj Nahn Cable-Head (+1,050 -> +1,640 m · 900 pop)",
		"px": Vector2(708.0, 1598.0),
		"pressure": 0.90,
		"pop": 900,
		"benches": [1050.0, 1092.0, 1130.0],
		"canon_bands_m": [1050, 1380, 1640],
		"gorge_half_w": 11.0,
		"twin_falls": false,
		"hoist_xs": [-42.0, 46.0],
		"extra_bridges": 1,
		"loj_cable": true,
		"ley_eyestone": false,
	},
	"vent_gallery": {
		"key": "vent_gallery",
		"pin_id": "swardvent001",
		"name": "Vent-Gallery",
		"subtitle": "Two-Bench Stair-Town & LEY-5 Bore-Lip Watchpost above The Tubes (+1,180 -> +1,580 m · 750 pop)",
		"px": Vector2(612.0, 1584.0),
		"pressure": 0.89,
		"pop": 750,
		"benches": [1180.0, 1224.0],
		"canon_bands_m": [1180, 1580],
		"gorge_half_w": 10.5,
		"twin_falls": false,
		"hoist_xs": [-42.0],
		"extra_bridges": 1,
		"loj_cable": false,
		"ley_eyestone": true,
	},
}

var current_spec: Dictionary = {}
var bench_ys: Array = []
var hoists: Array = []
var primary_hoist: Node3D = null
var light_rig: Dictionary = {}
var beacon_lights: Array[OmniLight3D] = []
var chaitya_interior_pos := Vector3.ZERO
var kiva_center_pos := Vector3.ZERO
var climb_waypoints: Array[Vector3] = []
var metrics := {
	"hoists": 0,
	"octagons": 0,
	"chaityas": 0,
	"alcoves": 0,
	"kivas": 0,
	"bridges": 0,
	"waterfalls": 0,
	"cisterns": 0,
}


static func compute_cliff_height(spec: Dictionary, x: float, z: float) -> float:
	var bs: Array = spec.get("benches", [950.0, 992.0, 1034.0])
	var y0 := float(bs[0])
	var y1 := float(bs[1])
	var has_b2 := bs.size() >= 3
	var y2 := float(bs[2]) if has_b2 else y1

	# Profile along Z:
	#   z >= +36           : Lower Warm Bench (Draco-Wall / Gila-Wall terraced orchards & fields)
	#   z in [+8 .. +36]   : Lower Cliff Riser (y0 -> y1)
	#   z in [-72 .. +8]   : Mid-Wall Spring-Seep Bench (y1: market octagons, alcoves, chaitya hall, kiva)
	#   z in [-102 .. -72] : Upper Cliff Riser (y1 -> y2)
	#   z <= -102          : Upper Cool Pasture Ledge & South-Rim Cliff Road (y2)
	var h := y0
	if z >= 36.0:
		var gentle := clampf((z - 36.0) / 220.0, 0.0, 1.0) * -4.5
		var terr := floorf((z - 36.0) / 28.0) * -0.35
		h = y0 + gentle + clampf(terr, -3.5, 0.0)
	elif z > 8.0:
		var t01 := clampf((36.0 - z) / 28.0, 0.0, 1.0)
		h = lerpf(y0, y1, smoothstep(0.0, 1.0, t01))
	elif z >= -72.0 or not has_b2:
		h = y1
		if not has_b2 and z < -72.0:
			h = y1 + clampf((-72.0 - z) * 0.08, 0.0, 18.0)
	elif z > -102.0:
		var t12 := clampf((-72.0 - z) / 30.0, 0.0, 1.0)
		h = lerpf(y1, y2, smoothstep(0.0, 1.0, t12))
	else:
		h = y2 + clampf((-165.0 - z) * 0.06, 0.0, 16.0)

	# Carve smooth recessed stair-street channels along West Flight 1 (`x = -26`) & East Flight 2 (`x = +26`)
	# so HeightMapShape3D stays strictly beneath `B.ramp_solid` along both switchback ramps!
	if absf(x - (-26.0)) < 5.2 and z >= 1.0 and z <= 57.0:
		var tr1 := clampf((z - 4.0) / 50.0, 0.0, 1.0)
		h = minf(h, lerpf(y1, y0, tr1) - 0.45)
	if has_b2 and absf(x - 26.0) < 5.2 and z >= -113.0 and z <= -15.0:
		var tr2 := clampf((z - (-110.0)) / 92.0, 0.0, 1.0)
		h = minf(h, lerpf(y2, y1, tr2) - 0.45)

	# Central meltwater waterfall gorge cut cleanly along x ~ 0 from upper lip down into lower plunge pool
	var gw := float(spec.get("gorge_half_w", 14.0))
	if z > -135.0 and z < 72.0:
		var gx := absf(x)
		if gx < gw + 6.0:
			var g_fac := 1.0 - smoothstep(gw * 0.55, gw + 6.0, gx)
			var z_fade := smoothstep(-135.0, -108.0, z) * (1.0 - smoothstep(48.0, 72.0, z))
			h -= g_fac * z_fade * 7.5
	return h


func _add_waterfall_ribbon(water_root: Node3D, nm: String, x: float, _y_top: float, z_top: float, _y_bot: float, z_bot: float, width: float) -> void:
	var segs := 14
	var hw := width * 0.5
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	for si: int in range(segs + 1):
		var t := float(si) / float(segs)
		var zi := lerpf(z_top, z_bot, t)
		var yi := compute_cliff_height(current_spec, x, zi) + 0.42
		var zi_next := lerpf(z_top, z_bot, minf(1.0, t + 0.05))
		var yi_next := compute_cliff_height(current_spec, x, zi_next) + 0.42
		var tang := Vector3(0.0, yi_next - yi, zi_next - zi).normalized()
		var nrm := Vector3(0.0, tang.z, -tang.y).normalized()
		V.append(Vector3(x - hw, yi, zi))
		V.append(Vector3(x + hw, yi, zi))
		N.append(nrm)
		N.append(nrm)
		UV.append(Vector2(0.0, t * 4.0))
		UV.append(Vector2(1.0, t * 4.0))
	for si2: int in range(segs):
		var b0 := si2 * 2
		I.append_array([b0, b0 + 1, b0 + 2, b0 + 1, b0 + 3, b0 + 2])
		I.append_array([b0, b0 + 2, b0 + 1, b0 + 1, b0 + 2, b0 + 3])
	# the cascade's current down the wall and its white water, baked (krator/water_bake.gd: a steep reach runs fast and white;
	# --no-water-bake: drawn as before, no current); without the bake the strip as it was
	var am: ArrayMesh = KWaterBake.ribbon_mesh(V, I, 2, width, Callable(), 2.0) if KWaterBake.on() else null
	if am == null:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_TEX_UV] = UV
		arr[Mesh.ARRAY_INDEX] = I
		am = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var fmat := ShaderMaterial.new()
	fmat.shader = FLOW_SHADER
	fmat.set_shader_parameter("shallow", Vector3(0.46, 0.68, 0.78))
	fmat.set_shader_parameter("deep", Vector3(0.10, 0.20, 0.26))
	fmat.set_shader_parameter("use_bake", KWaterBake.on())
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = fmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(mi)
	metrics["waterfalls"] += 1


func build(host: Node3D, site_key: String) -> Dictionary:
	current_spec = SITES.get(site_key, SITES["high_eave"]) as Dictionary
	bench_ys = (current_spec["benches"] as Array).duplicate()
	hoists.clear()
	primary_hoist = null
	beacon_lights.clear()
	climb_waypoints.clear()
	metrics = {"hoists": 0, "octagons": 0, "chaityas": 0, "alcoves": 0, "kivas": 0, "bridges": 0, "waterfalls": 0, "cisterns": 0}

	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mats := KmMaterials.build_all(repo_root)
	if bool(current_spec.get("ley_eyestone", false)):
		KMegalith.build_materials(repo_root, mats)

	var town_root: Node3D = host.get("town_root")
	var water_root: Node3D = host.get("water_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")

	var y0 := float(bench_ys[0])
	var y1 := float(bench_ys[1])
	var has_b2 := bench_ys.size() >= 3
	var y2 := float(bench_ys[2]) if has_b2 else y1
	var gw := float(current_spec.get("gorge_half_w", 14.0))

	# 1. Stratified Cliff Riser Masonry, Overhang Hoods, Walkable Switchback Stair-Streets & Chaitya Cave Vault (`0` trimesh!)
	var B := KBuild.new()

	# Lower riser stratified sandstone/basalt retaining walls left & right of central waterfall gorge (`z = 10..35`),
	# leaving an open rock-cut stair-street slot around West Ramp Flight 1 (`x = -26.0`)!
	for side: float in [-1.0, 1.0]:
		var x_in := (-31.0 if side < 0.0 else (gw + 4.0))
		var x_out := side * 128.0
		var cx := (x_in + x_out) * 0.5
		var w_seg := absf(x_out - x_in)
		B.box("stone_course", Vector3(cx, (y0 + y1) * 0.5 - 1.0, 21.5), Vector3(w_seg, (y1 - y0) + 2.0, 25.0), 0.0, true)
		# Stratified horizontal sandstone bedding ledges
		for bi: int in range(4):
			var by := lerpf(y0 + 5.0, y1 - 3.0, float(bi) / 3.0)
			B.box("adobe_pale", Vector3(cx, by, 34.3), Vector3(w_seg, 1.2, 1.4), 0.0, false)

	# Upper riser cliff backing + Mesa-Verde overhang hoods (`z = -100..-70`) sheltering mid-bench `wd-alcove` & `wd-chaitya`,
	# leaving an open rock-cut stair-street slot around East Ramp Flight 2 (`x = +26.0`)!
	var back_top := (y2 if has_b2 else (y1 + 38.0))
	for side2: float in [-1.0, 1.0]:
		var x_in2 := (31.0 if (has_b2 and side2 > 0.0) else (side2 * (gw + 4.0)))
		var x_out2 := side2 * 132.0
		var cx2 := (x_in2 + x_out2) * 0.5
		var w_seg2 := absf(x_out2 - x_in2)
		B.box("basalt_rock", Vector3(cx2, (y1 + back_top) * 0.5 - 1.0, -86.0), Vector3(w_seg2, (back_top - y1) + 2.0, 28.0), 0.0, true)
		# Projecting sandstone overhang hood (`y = y1 + 22.0 m`, clear of `x = +26.0` ramp!)
		var hood_x := cx2 + (4.0 if (has_b2 and side2 > 0.0) else 0.0)
		var hood_w := w_seg2 * (0.82 if (has_b2 and side2 > 0.0) else 0.86)
		B.box("stone_course", Vector3(hood_x, y1 + 22.0, -64.0), Vector3(hood_w, 3.2, 18.0), 0.0, true)

	# Continuous walkable stone stair-ramps (`slope ~ 24.5 deg <= 52 deg floor_max_angle`, `0` snags!)
	# Ramp Flight 1 (West Spine): Lower Warm Bench `(x=-26, y0, z=54)` -> Mid-Bench Landing `(x=-26, y1, z=4)`
	B.box("stone_course", Vector3(-26.0, y0 - 1.0, 58.0), Vector3(7.4, 2.0, 8.0), 0.0, true)
	B.ramp_solid("stone_course", Vector3(-26.0, y0 + 0.02, 54.0), Vector3(-26.0, y1 + 0.05, 4.0), 6.8, y0 - 3.0, 0.45, "adobe_pale", true)
	B.box("stone_course", Vector3(-26.0, y1 - 0.98, -5.0), Vector3(8.0, 2.0, 18.0), 0.0, true)

	# Ramp Flight 2 (East Spine): Mid-Bench East `(x=26, y1, z=-18)` -> Upper Pasture Ledge `(x=26, y2, z=-110)` (when 3 benches)
	if has_b2:
		B.box("stone_course", Vector3(26.0, y1 - 0.98, -14.0), Vector3(8.0, 2.0, 8.0), 0.0, true)
		B.ramp_solid("stone_course", Vector3(26.0, y1 + 0.02, -18.0), Vector3(26.0, y2 + 0.05, -110.0), 6.8, y1 - 3.0, 0.45, "adobe_pale", true)
		B.box("stone_course", Vector3(26.0, y2 - 0.98, -114.0), Vector3(8.2, 2.0, 8.0), 0.0, true)

	climb_waypoints = [
		Vector3(-26.0, y0 + 0.25, 58.0),
		Vector3(-26.0, y1 + 0.25, 0.0),
		Vector3(-26.0, y1 + 0.25, -14.0),
		Vector3(26.0, y1 + 0.25, -14.0),
	]
	if has_b2:
		climb_waypoints.append(Vector3(26.0, y2 + 0.25, -114.0))

	# Mid-bench stone cistern rims (`WATER.still` fed by bedding-plane contact springs — gravity-fed!)
	for c_side: float in [-1.0, 1.0]:
		var cx_c := c_side * 86.0
		var cz_c := -18.0
		B.wall("stone_course", Vector2(cx_c - 6.5, cz_c - 4.5), Vector2(cx_c + 6.5, cz_c - 4.5), y1 - 0.4, y1 + 0.85, 0.55, true)
		B.wall("stone_course", Vector2(cx_c - 6.5, cz_c + 4.5), Vector2(cx_c + 6.5, cz_c + 4.5), y1 - 0.4, y1 + 0.85, 0.55, true)
		B.wall("stone_course", Vector2(cx_c - 6.5, cz_c - 4.5), Vector2(cx_c - 6.5, cz_c + 4.5), y1 - 0.4, y1 + 0.85, 0.55, true)
		B.wall("stone_course", Vector2(cx_c + 6.5, cz_c - 4.5), Vector2(cx_c + 6.5, cz_c + 4.5), y1 - 0.4, y1 + 0.85, 0.55, true)
		host.call("add_water_plane", "SpringCistern_%.0f" % c_side, Vector3(cx_c, y1 + 0.55, cz_c), Vector2(12.2, 8.2), Vector3(0.05, 0.19, 0.22), 0.04)
		metrics["cisterns"] += 1

	# Lower plunge pool at waterfall foot (`z = 50`) + gravity irrigation canal feeding lower warm-bench orchards
	host.call("add_water_plane", "CascadePlungePool", Vector3(0.0, y0 - 1.2, 50.0), Vector2(gw * 1.8, 18.0), Vector3(0.06, 0.22, 0.25), 0.05)
	host.call("add_water_plane", "BenchIrrigationCanal", Vector3(0.0, y0 - 0.35, 108.0), Vector2(4.2, 98.0), Vector3(0.06, 0.20, 0.22), 0.06)
	if has_b2:
		host.call("add_water_plane", "UpperGlacierMeltChannel", Vector3(0.0, y2 - 1.4, -120.0), Vector2(gw * 1.2, 34.0), Vector3(0.08, 0.25, 0.28), 0.05)

	# Gravity-fed waterfalls cascading down the central fissure (`0` pumped hilltop fountains!)
	if bool(current_spec.get("twin_falls", false)):
		for f_s: float in [-4.8, 4.8]:
			if has_b2:
				_add_waterfall_ribbon(water_root, "UpperFall_%.1f" % f_s, f_s, y2 - 1.2, -101.0, y1 - 1.5, -71.0, 3.6)
			_add_waterfall_ribbon(water_root, "LowerFall_%.1f" % f_s, f_s, y1 - 1.2, 9.0, y0 - 1.0, 38.0, 4.2)
	else:
		if has_b2:
			_add_waterfall_ribbon(water_root, "UpperFall", 0.0, y2 - 1.2, -101.0, y1 - 1.5, -71.0, 5.4)
		_add_waterfall_ribbon(water_root, "LowerFall", 0.0, y1 - 1.2, 9.0, y0 - 1.0, 38.0, 6.2)

	# Spire-Ledge high trade cableway aimed east toward `The Pile / Loj Nahn` (`720, 1567`)
	if bool(current_spec.get("loj_cable", false)):
		B.box("stone_course", Vector3(98.0, y2 + 1.8, -122.0), Vector3(8.0, 4.2, 8.0), 0.0, true)
		B.box("timber", Vector3(98.0, y2 + 6.5, -122.0), Vector3(0.65, 6.2, 5.4), 0.0, true)
		B.box("timber", Vector3(155.0, y2 + 18.0, -122.0), Vector3(118.0, 0.14, 0.14), 0.0, false)

	# Vent-Gallery `LEY-5` wayside eye-stone perched on upper shelf watching `The Tubes` (`608, 1547`)
	if bool(current_spec.get("ley_eyestone", false)):
		KMegalith.draw_into({
			"id": "es_vent_gallery_lip",
			"formation": "solo",
			"sil": "oculus_dish",
			"design_seed": 6121584,
			"state": "standing",
			"glow": "amber",
			"revered": true,
			"scale": 0.55,
			"x": -52.0,
			"z": -42.0,
			"yaw": deg_to_rad(-8.5),
		}, mats, town_root, func(_x: float, _z: float) -> float: return y1, B, Vector3.ZERO)

	var cliff_node := B.commit(town_root, mats, "WardenCliffWorks", true)
	cliff_node.name = "WardenCliffWorks"

	# 2. Rock-cut Chaitya Hall of Civic Names interior vault (`layers = 3`, stupa + Hall-derived memorial tablets, `>= 2.2 m` portal!)
	var ch_x := -54.0
	var ch_z := -56.0
	chaitya_interior_pos = Vector3(ch_x, y1 + 0.15, ch_z - 9.0)
	_build_chaitya_cave_vault(interiors_root, static_body, mats, Vector3(ch_x, y1, ch_z))

	# 3. Shared Hall-of-Heroes Round Kiva (`KmArch.build_round_kiva`, `0` trimesh, `layers = 3` indoor warm hearth, open `0.95 m` roof hatch!)
	kiva_center_pos = Vector3(62.0, y1, -34.0)
	var kiva_node := KmArch.build_round_kiva({"x": kiva_center_pos.x, "z": kiva_center_pos.z, "r": 5.2}, mats, town_root, func(_x: float, _z: float) -> float: return y1)
	for mi_k: Node in kiva_node.find_children("*", "MeshInstance3D", true, false):
		(mi_k as MeshInstance3D).layers = 3
	var kiva_hearth := OmniLight3D.new()
	kiva_hearth.name = "KivaHearthLight"
	kiva_hearth.light_cull_mask = 3
	kiva_hearth.light_color = Color(1.0, 0.66, 0.30)
	kiva_hearth.light_energy = 2.4
	kiva_hearth.omni_range = 14.0
	kiva_hearth.position = kiva_center_pos + Vector3(0.0, 2.1, 0.0)
	town_root.add_child(kiva_hearth)
	metrics["kivas"] = 1

	# 4. Place `warden-cliff.glb` architectural lots + walkable volumetric colliders (`0` trimesh!)
	var lots := _compose_warden_lots(current_spec, y0, y1, y2, has_b2, ch_x, ch_z)
	_place_warden_kit_lots(town_root, static_body, lots)

	# 5. Mount kinematic `WdRopeHoist` counterweight willow-basket hoists (`2.4 x 2.4 m`, `1.05 m` parapet)
	var hoist_xs: Array = current_spec.get("hoist_xs", [-44.0, 44.0])
	for hi: int in range(hoist_xs.size()):
		var hx := float(hoist_xs[hi])
		var h_stops: Array = [
			{"y": y0 + 0.22, "label": "Lower Warm Bench"},
			{"y": y1 + 0.22, "label": "Mid Spring Bench"},
		]
		var hz := 37.2
		if hi == 2 and has_b2:
			h_stops = [
				{"y": y1 + 0.22, "label": "Mid Spring Bench"},
				{"y": y2 + 0.22, "label": "Upper Cliff Road"},
			]
			hz = -70.8
		var hoist := WdRopeHoist.new()
		hoist.name = "WardenHoist_%d" % hi
		hoist.position = Vector3(hx, 0.0, hz)
		town_root.add_child(hoist)
		hoist.setup({
			"id": "WH%d" % (hi + 1),
			"stops": h_stops,
			"speed_mps": 16.0,
			"dwell_s": 2.6,
			"gate_side": -1,
			"start_stop": 0,
			"safe_stop": 1,
		}, mats)
		hoists.append(hoist)
		if primary_hoist == null:
			primary_hoist = hoist
	metrics["hoists"] = hoists.size()

	# 6. Terraced Mist-Tea, Fig, Whorl-Olive, Saffron & Mountain-Cedar Flora
	var trees: Array = []
	for ti: int in range(36):
		var tx := -110.0 + float(ti % 9) * 27.5
		var tz := 72.0 + float(int(ti / 9)) * 26.0
		if absf(tx) > 12.0:
			trees.append({"pos": Vector3(tx, float(host.call("height_at", tx, tz)), tz), "scale": 0.92 + float(ti % 3) * 0.14, "ry": float(ti) * 0.7})
	for mi2: int in range(18):
		var mx2 := -98.0 + float(mi2) * 11.2
		if absf(mx2) > gw + 18.0:
			trees.append({"pos": Vector3(mx2, y1, -6.0 - float(mi2 % 2) * 8.0), "scale": 0.68, "ry": float(mi2) * 1.1})
	if has_b2:
		for ui2: int in range(16):
			var ux2 := -105.0 + float(ui2) * 14.0
			if absf(ux2) > gw + 8.0:
				trees.append({"pos": Vector3(ux2, y2, -138.0 - float(ui2 % 2) * 16.0), "scale": 1.15, "ry": float(ui2) * 0.9})
	host.call("build_simple_trees", trees)

	return metrics


func _build_chaitya_cave_vault(interiors_root: Node3D, static_body: StaticBody3D, mats: Dictionary, entrance_pos: Vector3) -> void:
	# Walkable rock-cut horseshoe-vaulted sanctuary behind `wd-chaitya` (`2.4 m` wide x `3.0 m` tall clear threshold -> `14 x 18 x 7.5 m` cave hall)
	var VB := KBuild.new()
	var vx := entrance_pos.x
	var vy := entrance_pos.y
	var vz := entrance_pos.z - 10.5
	var hw := 7.2
	var hd := 8.5
	var vh := 7.4

	VB.push(Transform3D(Basis.IDENTITY, Vector3(vx, vy, vz)))
	# Floor, ceiling vault & rear/side walls (`layers = 3` set on committed meshes below so indoor lights illuminate it!)
	VB.box("stone_course", Vector3(0.0, -0.25, 0.0), Vector3(hw * 2.0 + 1.2, 0.5, hd * 2.0 + 4.0), 0.0, true)
	VB.box("basalt_rock", Vector3(0.0, vh + 0.35, 0.0), Vector3(hw * 2.0 + 1.2, 0.7, hd * 2.0 + 4.0), 0.0, true)
	VB.wall("stone_course", Vector2(-hw, -hd), Vector2(hw, -hd), 0.0, vh, 0.65, true)
	VB.wall("stone_course", Vector2(-hw, -hd), Vector2(-hw, hd), 0.0, vh, 0.65, true)
	VB.wall("stone_course", Vector2(hw, -hd), Vector2(hw, hd), 0.0, vh, 0.65, true)
	# Front cave wall with generous `3.2 m` wide x `3.4 m` tall central portal (`>= 2.2 m` chaitya clearance!)
	VB.wall_openings("stone_course", Vector2(-hw, hd), Vector2(hw, hd), 0.0, vh, 0.65, [[hw - 1.6, hw + 1.6, 0.0, 3.4]], true)

	# Rock-cut ribs, central apsidal stupa & carved Warden/Kimr civic-hero memorial stelae (`0` English Label3D!)
	for ri: int in range(5):
		var rz := lerpf(-hd + 2.2, hd - 2.2, float(ri) / 4.0)
		for sx: float in [-hw + 0.9, hw - 0.9]:
			VB.box("adobe_pale", Vector3(sx, vh * 0.5, rz), Vector3(0.42, vh, 0.42), 0.0, true)
		VB.box("timber", Vector3(0.0, vh - 0.35, rz), Vector3(hw * 2.0 - 1.4, 0.32, 0.32), 0.0, false)

	# Central drum & dome stupa honoring master bridge-wrights & cistern-engineers
	VB.frustum("kaolin", 0.0, -3.6, 0.0, 1.8, 3.4, 3.4, 3.0, 3.0, true, true, false)
	VB.frustum("adobe_pale", 0.0, -3.6, 1.8, 3.5, 2.8, 2.8, 1.4, 1.4, true, true, false)
	VB.box("bone_ivory", Vector3(0.0, 4.1, -3.6), Vector3(0.45, 1.2, 0.45), 0.0, false)
	for ti: int in range(4):
		var tx := -4.2 + float(ti) * 2.8
		VB.box("kaolin", Vector3(tx, 1.15, -hd + 0.95), Vector3(0.85, 2.1, 0.22), 0.0, true)
		VB.box("hearth_ember", Vector3(tx, 0.55, -hd + 1.35), Vector3(0.26, 0.18, 0.26), 0.0, false)
	VB.pop()

	var vnode := VB.commit(interiors_root, mats, "ChaityaCivicVault", true)
	for mi_v: Node in vnode.find_children("*", "MeshInstance3D", true, false):
		(mi_v as MeshInstance3D).layers = 3

	for lz_off: float in [-4.2, 3.2]:
		var ol := OmniLight3D.new()
		ol.name = "ChaityaLamp_%.0f" % lz_off
		ol.light_cull_mask = 3
		ol.light_color = Color(1.0, 0.72, 0.36)
		ol.light_energy = 2.65
		ol.omni_range = 18.0
		ol.position = Vector3(vx, vy + 4.4, vz + lz_off)
		interiors_root.add_child(ol)
	var _unused := static_body


func _compose_warden_lots(spec: Dictionary, y0: float, y1: float, y2: float, has_b2: bool, ch_x: float, ch_z: float) -> Array:
	var lots: Array = []

	# 1. Signature `wd-octagon` 8-sided covered platforms:
	#    - Glazed ochre clay tile (`v=2`, `v=1`) on civic/market & bridgehead platforms
	#    - Lightweight ochre-slipped cedar shingles (`v=0`, `v=3`) on cantilevered cliff-pier & everyday watch decks
	var oct_placements := [
		[-22.0, y1, -26.0, 0.0, 2, true],     # Mid-bench civic market octagon (2-tier ochre glazed + kalasha)
		[13.0, y1, -28.0, 0.0, 1, false],     # Mid-bench east bridgehead octagon (glazed ochre, clear of Flight 2 ramp)
		[-68.0, y1, 4.0, 0.0, 0, true],       # Cantilevered west watch-pier octagon (cedar shingle + raid beacon)
		[72.0, y1, 4.0, 0.0, 3, true],        # Cantilevered east watch-pier octagon (cedar shingle + raid beacon)
		[-52.0, y0, 56.0, 0.0, 0, false],     # Lower warm-bench orchard muster octagon (cedar shingle)
		[52.0, y0, 56.0, 0.0, 1, false],      # Lower warm-bench market gate octagon (glazed ochre)
	]
	if has_b2:
		oct_placements.append([-34.0, y2, -124.0, 0.0, 2, true])  # Upper cliff-road cortege pavilion
		oct_placements.append([48.0, y2, -124.0, 0.0, 0, false])
	for op: Array in oct_placements:
		lots.append({
			"kit": "warden-cliff", "key": "wd-octagon", "v": int(op[4]),
			"x": float(op[0]), "y": float(op[1]), "z": float(op[2]), "ry": float(op[3]),
			"w": 13.6, "d": 15.61, "h": 11.5, "walkable_pavilion": true, "beacon": bool(op[5]),
		})
		metrics["octagons"] += 1

	# 2. Rock-cut `wd-chaitya` portals (West = Chaitya Hall of Civic Names backed by walkable cave vault; East = Moon-Cap Vault)
	lots.append({
		"kit": "warden-cliff", "key": "wd-chaitya", "v": 1,
		"x": ch_x, "y": y1, "z": ch_z, "ry": 0.0,
		"w": 24.4, "d": 12.4, "h": 18.3, "open_portal": true,
	})
	lots.append({
		"kit": "warden-cliff", "key": "wd-chaitya", "v": 0,
		"x": 96.0, "y": y1, "z": -56.0, "ry": 0.0,
		"w": 24.4, "d": 12.4, "h": 18.3, "open_portal": false,
	})
	metrics["chaityas"] = 2

	# 3. Mesa-Verde `wd-alcove` 3-storey cliff pueblos tucked under sandstone overhangs (clear of x=+26 stair ramp!)
	var alcove_xs := [-96.0, 50.0]
	if str(spec.get("key", "")) == "sun_shelf":
		alcove_xs.append(-16.0)
	for ai: int in range(alcove_xs.size()):
		var ax := float(alcove_xs[ai])
		var az := -54.0 if absf(ax) > 25.0 else -58.0
		lots.append({
			"kit": "warden-cliff", "key": "wd-alcove", "v": ai % 2,
			"x": ax, "y": y1, "z": az, "ry": 0.0,
			"w": 32.0, "d": 21.2, "h": 19.8, "walkable_forecourt": true,
		})
		metrics["alcoves"] += 1
	if has_b2:
		lots.append({
			"kit": "warden-cliff", "key": "wd-alcove", "v": 1,
			"x": -78.0, "y": y2, "z": -152.0, "ry": 0.0,
			"w": 32.0, "d": 21.2, "h": 19.8, "walkable_forecourt": true,
		})
		metrics["alcoves"] += 1

	# 4. `wd-kiva` cliff kiva on lower warm bench complementing `KmArch.round_kiva` on mid-bench
	lots.append({
		"kit": "warden-cliff", "key": "wd-kiva", "v": 1,
		"x": -88.0, "y": y0, "z": 62.0, "ry": 0.0,
		"w": 21.8, "d": 21.35, "h": 10.7, "walkable_forecourt": true,
	})
	metrics["kivas"] += 1

	# 5. `wd-gallery` cantilevered cedar stilt galleries along cliff risers
	var gal_xs := [-62.0, 62.0, -96.0, 96.0]
	for gi: int in range(gal_xs.size()):
		lots.append({
			"kit": "warden-cliff", "key": "wd-gallery", "v": gi % 2,
			"x": float(gal_xs[gi]), "y": y0, "z": 36.5, "ry": 0.0,
			"w": 26.4, "d": 7.3, "h": 15.8, "walkable_forecourt": true,
		})

	# 6. `wd-bridge` plank suspension bridges spanning the central waterfall gorge (`0` snags, walkable deck!)
	var n_br := maxi(1, int(spec.get("extra_bridges", 2)))
	var br_zs := [-14.0, -38.0, -56.0]
	for bi: int in range(mini(n_br, br_zs.size())):
		var bz := float(br_zs[bi])
		var br_yaw := 0.0 if bi == 0 else (0.12 if bi == 1 else -0.12)
		lots.append({
			"kit": "warden-cliff", "key": "wd-bridge", "v": bi % 2,
			"x": 0.0, "y": y1 - 3.2, "z": bz, "ry": br_yaw,
			"w": 48.8, "d": 4.6, "h": 7.5, "walkable_bridge": true, "deck_y": y1 + 0.05,
		})
		metrics["bridges"] += 1
	if has_b2:
		lots.append({
			"kit": "warden-cliff", "key": "wd-bridge", "v": 0,
			"x": 0.0, "y": y2 - 3.2, "z": -118.0, "ry": 0.0,
			"w": 48.8, "d": 4.6, "h": 7.5, "walkable_bridge": true, "deck_y": y2 + 0.05,
		})
		metrics["bridges"] += 1

	return lots


func _place_warden_kit_lots(town_root: Node3D, static_body: StaticBody3D, lots: Array) -> void:
	var city := KratorMultikitCity.new("res://data/kits", "warden-cliff")
	city.enable_lighting = false
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		city.only_protos["warden-cliff:%s#%d" % [str(L["key"]), int(L.get("v", 0))]] = true
	city.ensure_kit("warden-cliff")
	var built := city.build_plan({"lots": lots}, {})
	built.name = "WardenKitBuildings"
	town_root.add_child(built)

	light_rig = KitLighting.create_rig(town_root, "WardenLights")

	for i: int in range(lots.size()):
		var L: Dictionary = lots[i]
		var px := float(L["x"])
		var py := float(L["y"])
		var pz := float(L["z"])
		var ry := float(L.get("ry", 0.0))
		var lw := float(L.get("w", 12.0))
		var ld := float(L.get("d", 12.0))
		var lh := float(L.get("h", 10.0))
		var pkey := "warden-cliff:%s#%d" % [str(L["key"]), int(L.get("v", 0))]
		if city.protos.has(pkey):
			var lmeta: Dictionary = ((city.protos[pkey] as Dictionary).get("meta", {}) as Dictionary).get("lighting", {})
			if not lmeta.is_empty():
				KitLighting.add_building_lights(light_rig, {
					"id": "wd_%d" % i,
					"kit_id": "warden-cliff",
					"culture": "kimr",
					"piece_key": str(L["key"]),
					"transform": Transform3D(Basis(Vector3.UP, ry), Vector3(px, py, pz)),
					"lighting": lmeta,
				})

		if bool(L.get("beacon", false)):
			var bl := OmniLight3D.new()
			bl.name = "WatchBeacon_%d" % i
			bl.light_color = Color(1.0, 0.72, 0.36)
			bl.light_energy = 1.35
			bl.omni_range = 24.0
			bl.position = Vector3(px, py + 3.4, pz)
			town_root.add_child(bl)
			beacon_lights.append(bl)

		# Volumetric colliders (`0` trimesh!) tailored so pavilions, bridges, and chaitya portals are 100% passable!
		if bool(L.get("walkable_pavilion", false)):
			# Octagon plinth floor + approach step (`>= 3.4 m` clear roof headroom above plinth)
			_box_col(static_body, Vector3(px, py + 0.45, pz), Vector3(lw * 0.78, 0.90, ld * 0.72), ry)
			_box_col(static_body, Vector3(px, py + 0.22, pz + ld * 0.42), Vector3(3.4, 0.44, 2.8), ry)
		elif bool(L.get("walkable_bridge", false)):
			var dy_b := float(L.get("deck_y", py + 3.2))
			_box_col(static_body, Vector3(px, dy_b - 0.20, pz), Vector3(lw * 0.96, 0.40, 3.8), ry)
			for rz_s: float in [-1.95, 1.95]:
				var off := Basis(Vector3.UP, ry) * Vector3(0.0, 0.55, rz_s)
				_box_col(static_body, Vector3(px, dy_b, pz) + off, Vector3(lw * 0.92, 1.10, 0.18), ry)
		elif bool(L.get("open_portal", false)):
			# Chaitya facade flanking piers leaving central `3.4 m` wide portal open into the rock-cut cave hall
			for sx_p: float in [-1.0, 1.0]:
				var off_p := Basis(Vector3.UP, ry) * Vector3(sx_p * (lw * 0.28 + 1.7), lh * 0.5, 0.0)
				_box_col(static_body, Vector3(px, py, pz) + off_p, Vector3(lw * 0.40, lh, ld * 0.65), ry)
		elif bool(L.get("walkable_forecourt", false)):
			# Rear mass solid while front terrace/forecourt stays walkable
			var off_r := Basis(Vector3.UP, ry) * Vector3(0.0, lh * 0.45, -ld * 0.18)
			_box_col(static_body, Vector3(px, py, pz) + off_r, Vector3(lw * 0.85, lh * 0.9, ld * 0.52), ry)
		else:
			_box_col(static_body, Vector3(px, py + lh * 0.5, pz), Vector3(lw * 0.84, lh, ld * 0.84), ry)


func _box_col(body: StaticBody3D, pos: Vector3, sz: Vector3, ry: float) -> void:
	if body == null:
		return
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, ry), pos)
	body.add_child(cs)


func update_lighting(sky: Node3D, cam_pos: Vector3, elapsed: float) -> void:
	if light_rig.is_empty():
		return
	var sun_alt := 0.45
	if sky != null and sky.get("state") is Dictionary and (sky.get("state") as Dictionary).has("sunDir"):
		var sdir: Vector3 = (sky.get("state") as Dictionary)["sunDir"]
		sun_alt = asin(clampf(sdir.y, -1.0, 1.0))
	KitLighting.update_rig(light_rig, cam_pos, sun_alt, KitLighting.MODE_AUTO, elapsed)
