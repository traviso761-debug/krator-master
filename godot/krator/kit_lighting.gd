# Unified Godot 4.7.2 interior & canopy lighting system for all 51 Krator cultural building kits.
# Provides:
#   1. Culture-appropriate light palettes & Electrified vs Traditional (flame/lantern/butter-lamp/hearth) variants.
#   2. Atomic whole-building light sets (`BuildingLightSet`): every fixture, bulb mesh, and portal fill light in a
#      building activates and distance-fades together by distance to the building footprint (>= 130 m full, 130..175 m
#      smooth fade) — never popping individual lights on/off as you walk across rooms or streets.
#   3. Indoor sun-masking support (`library_interior.gdshader` on Layer 2 + double-sided exterior roof shadow casting
#      + exterior DirectionalLight3D `light_cull_mask = 1`) so interiors aren't blasted by directional sun through roofs.
#   4. Visible emissive fixture housings, bulbs/lumen-panels/flames, and soft halos at fixture positions.
#   5. INDOOR LAYERS (2026-12-16): the lamps are unshadowed, so on both layers a lamp's range lit the outside of whatever
#      it reached through a wall or a roof (warm pools on the roofs of the lower blocks beside a lit taller one). A piece
#      whose faces are split by side (KratorMultikitCity + krator/indoor_split.gd: the faces looking into its rooms on
#      layers 1 + 2, those looking out on layer 1) passes its rooms as info["indoor_rooms"], and its lamps standing in
#      them light INDOOR_LAYER only. Cheaper than shadows (no shadow maps for hundreds of lamps) and exact to the room.
#      The street outside its doors (layer 1) then gets its night spill from a short spot in each of the first two doors.
class_name KratorKitLighting
extends RefCounted

const INTERIOR_SHADER := preload("res://shaders/library_interior.gdshader")

const MODE_AUTO := "auto"
const MODE_ELECTRIFIED := "electrified"
const MODE_TRADITIONAL := "traditional"
const MODE_OFF := "off"
const TOWN_FIRES_MAX := 8   # real fires in kit hearths and braziers at once (KFirePicks brazier, about 0.3 ms GPU each at the lowest quality)

const INDOOR_LAYER := 2
const BOTH_LAYERS := 3

# Whole-building activation distances (measured to building footprint perimeter, never per-bulb)
const FULL_DIST_M := 130.0
const FADE_DIST_M := 175.0

# Kits whose native default lighting is electrified (Ancient grid, arcology power, dynamo, or oil-town generator)
const ELECTRIFIED_DEFAULT_KITS := {
	"ancients": "ancient_lumen",
	"metropolis": "ancient_lumen",
	"port": "ancient_lumen",
	"arcoforte": "ancient_lumen",
	"ancient-transit": "ancient_lumen",
	"sw-arcology": "industrial_electric",
	"cascade": "industrial_electric",
	"iziz-vernacular": "tungsten_electric",
	"pylon": "tungsten_electric",
	"talia": "tungsten_electric",
	"marr": "tungsten_electric",
	"locus": "industrial_electric",
	"eastern-abyssal": "industrial_electric",
	"abyss-salvage": "industrial_electric",
	"post-apoc": "industrial_electric",
	"beast-riders": "industrial_electric",
	"voth": "tungsten_electric",
	"voth-scrap": "industrial_electric",
	"iziz-capital": "ancient_lumen",
	"pylon-ancients": "ancient_lumen",
	"noahs-regret": "ancient_lumen",
	"girder": "industrial_electric",
	"mavs-refuge": "industrial_electric",
	"yusar": "ancient_lumen",
	"iziz-ancient": "ancient_lumen",
	"shell": "tungsten_electric",
}

# Pre-industrial / vernacular / monastic / nomad sub-styles when running in traditional mode
const TRADITIONAL_STYLE_BY_KIT := {
	"qiblai": "butter_lamp",
	"xanadu-temples": "butter_lamp",
	"yonni": "butter_lamp",
	"yeti": "butter_lamp",
	"dzagh-vardzi": "butter_lamp",
	"hayrant": "butter_lamp",
	"zeijani": "butter_lamp",
	"longsong": "butter_lamp",
	"flashing-eye": "butter_lamp",
	"azure-dream": "butter_lamp",
	"viridian": "butter_lamp",
	"opal-ford": "butter_lamp",
	"tempest": "butter_lamp",
	"xanadu": "oil_lantern",
	"xanadu-scrap": "oil_lantern",
	"xanadu-citadel": "oil_lantern",
	"thalaba": "oil_lantern",
	"marches": "oil_lantern",
	"jimjam": "oil_lantern",
	"dalab": "oil_lantern",
	"dilihan-landmarks": "oil_lantern",
	"ys-landmarks": "oil_lantern",
	"tabisti-desert": "oil_lantern",
	"yuni": "oil_lantern",
	"highlands-republican": "oil_lantern",
	"highlands-rustic": "hearth_brazier",
	"dilihan": "oil_lantern",
	"hykkousoi": "oil_lantern",
	"eternian": "oil_lantern",
	"transit": "oil_lantern",
	"tungang": "oil_lantern",
	"dasri": "oil_lantern",
	"ria": "oil_lantern",
	"tabisti": "oil_lantern",
	"hueru-kuran": "hearth_brazier",
	"scyvoi": "hearth_brazier",
	"desert-nomads": "hearth_brazier",
	"ash-nomads": "hearth_brazier",
	"islanders": "hearth_brazier",
	"kulanewa": "hearth_brazier",
	"kimr": "hearth_brazier",
	"warden-cliff": "butter_lamp",
	"coyote": "hearth_brazier",
	"lizardmen": "hearth_brazier",
	"gila": "hearth_brazier",
	"painted-men": "hearth_brazier",
	"molu-che": "hearth_brazier",
	"shumari": "hearth_brazier",
	"spider-lake": "oil_lantern",
	"tents": "hearth_brazier",
	"skywatch": "hearth_brazier",
	"reedlake": "hearth_brazier",
	"screamers": "hearth_brazier",
	"shade": "hearth_brazier",
	"chichani": "hearth_brazier",
	"ringsea-pirates": "oil_lantern",
}

# Pre-industrial urban/civic/vassal kits that naturally support an electrified retrofit variant in addition to flame
const URBAN_ELECTRIFIABLE_KITS := {
	"highlands-republican": true,
	"eternian": true,
	"xanadu": true,
	"xanadu-scrap": true,
	"yuni": true,
	"hykkousoi": true,
	"dilihan": true,
	"tungang": true,
	"zeijani": true,
	"dasri": true,
	"ria": true,
	"transit": true,
	"qiblai": true,
	"tabisti": true,
	"spider-lake": true,
}

static var _mesh_cache := {}


static func _smoothstep(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / maxf(1e-5, b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func kit_profile(kit_id: String, _culture := "") -> Dictionary:
	var is_elec_default := ELECTRIFIED_DEFAULT_KITS.has(kit_id)
	var default_mode := MODE_ELECTRIFIED if is_elec_default else MODE_TRADITIONAL
	var elec_style := str(ELECTRIFIED_DEFAULT_KITS.get(kit_id, "tungsten_electric"))
	var trad_style := str(TRADITIONAL_STYLE_BY_KIT.get(kit_id, "oil_lantern"))
	var supports_elec := is_elec_default or URBAN_ELECTRIFIABLE_KITS.has(kit_id)

	var elec_col := Color(1.00, 0.84, 0.58)
	var elec_energy := 1.85
	var elec_atten := 1.20
	var elec_range_mul := 1.22
	if elec_style == "ancient_lumen":
		elec_col = Color(0.96, 0.95, 0.90) if kit_id != "ancient-transit" else Color(0.90, 0.95, 1.00)
		elec_energy = 2.15
		elec_atten = 1.12
		elec_range_mul = 1.35
	elif elec_style == "industrial_electric":
		elec_col = Color(1.00, 0.79, 0.48)
		elec_energy = 1.90
		elec_atten = 1.18
		elec_range_mul = 1.25

	var trad_col := Color(1.00, 0.72, 0.38)
	var trad_energy := 1.55
	var trad_atten := 1.38
	var trad_range_mul := 1.00
	if trad_style == "butter_lamp":
		trad_col = Color(1.00, 0.71, 0.35)
		trad_energy = 1.50
		trad_atten = 1.35
	elif trad_style == "hearth_brazier":
		trad_col = Color(1.00, 0.64, 0.29)
		trad_energy = 1.62
		trad_atten = 1.42
	else:
		trad_col = Color(1.00, 0.74, 0.40)
		trad_energy = 1.55
		trad_atten = 1.36

	var style_name := elec_style if is_elec_default else trad_style
	return {
		"kit_id": kit_id,
		"default_mode": default_mode,
		"style": style_name,
		"elec_style": elec_style,
		"trad_style": trad_style,
		"supports_electrified": supports_elec,
		"elec_color": elec_col,
		"trad_color": trad_col,
		"elec_energy": elec_energy,
		"trad_energy": trad_energy,
		"elec_atten": elec_atten,
		"trad_atten": trad_atten,
		"elec_range_mul": elec_range_mul,
		"trad_range_mul": trad_range_mul,
	}


static func resolve_mode(kit_id: String, override_mode := MODE_AUTO, culture := "") -> String:
	var m := override_mode.strip_edges().to_lower()
	if m == MODE_OFF:
		return MODE_OFF
	if m == MODE_ELECTRIFIED:
		return MODE_ELECTRIFIED
	if m == MODE_TRADITIONAL:
		return MODE_TRADITIONAL
	var prof := kit_profile(kit_id, culture)
	return str(prof["default_mode"])


static func configure_exterior_sun(sun: DirectionalLight3D, shine: DirectionalLight3D = null) -> void:
	if sun != null:
		sun.light_cull_mask = 1
		sun.shadow_enabled = true
	if shine != null:
		shine.light_cull_mask = 1


static func _get_shared_meshes() -> Dictionary:
	if not _mesh_cache.is_empty():
		return _mesh_cache

	# Electric housing (bezel / industrial shade)
	var bezel := BoxMesh.new()
	bezel.size = Vector3(0.62, 0.05, 0.24)
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.18, 0.20, 0.22)
	bezel_mat.metallic = 0.65
	bezel_mat.roughness = 0.42
	bezel.material = bezel_mat

	var shade := CylinderMesh.new()
	shade.top_radius = 0.08
	shade.bottom_radius = 0.22
	shade.height = 0.11
	shade.radial_segments = 10
	var shade_mat := StandardMaterial3D.new()
	shade_mat.albedo_color = Color(0.20, 0.21, 0.19)
	shade_mat.metallic = 0.55
	shade_mat.roughness = 0.48
	shade.material = shade_mat

	# Lumen panel core & bulb core (material overridden per building so color/emission updates dynamically)
	var lumen_core := BoxMesh.new()
	lumen_core.size = Vector3(0.54, 0.035, 0.18)

	var bulb_core := SphereMesh.new()
	bulb_core.radius = 0.085
	bulb_core.height = 0.17
	bulb_core.radial_segments = 10
	bulb_core.rings = 5

	# Traditional lantern / brazier housing + flame core
	var lantern_cap := CylinderMesh.new()
	lantern_cap.top_radius = 0.05
	lantern_cap.bottom_radius = 0.16
	lantern_cap.height = 0.09
	lantern_cap.radial_segments = 8
	var brass_mat := StandardMaterial3D.new()
	brass_mat.albedo_color = Color(0.36, 0.26, 0.14)
	brass_mat.metallic = 0.60
	brass_mat.roughness = 0.52
	lantern_cap.material = brass_mat

	var brazier_bowl := CylinderMesh.new()
	brazier_bowl.top_radius = 0.24
	brazier_bowl.bottom_radius = 0.16
	brazier_bowl.height = 0.18
	brazier_bowl.radial_segments = 10
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.16, 0.14, 0.13)
	iron_mat.metallic = 0.35
	iron_mat.roughness = 0.78
	brazier_bowl.material = iron_mat

	var flame_core := SphereMesh.new()
	flame_core.radius = 0.068
	flame_core.height = 0.15
	flame_core.radial_segments = 8
	flame_core.rings = 4

	var cord_unit := CylinderMesh.new()
	cord_unit.top_radius = 0.015
	cord_unit.bottom_radius = 0.015
	cord_unit.height = 1.0
	cord_unit.radial_segments = 6
	cord_unit.material = iron_mat

	var brazier_stand := CylinderMesh.new()
	brazier_stand.top_radius = 0.13
	brazier_stand.bottom_radius = 0.21
	brazier_stand.height = 0.18
	brazier_stand.radial_segments = 8
	brazier_stand.material = iron_mat

	_mesh_cache = {
		"bezel": bezel,
		"shade": shade,
		"lumen_core": lumen_core,
		"bulb_core": bulb_core,
		"lantern_cap": lantern_cap,
		"brazier_bowl": brazier_bowl,
		"brazier_stand": brazier_stand,
		"cord_unit": cord_unit,
		"flame_core": flame_core,
	}
	return _mesh_cache


## the lamps' shared meshes, their materials and the brazier's fire made ahead on a town's worker: the first building lit in the
## open world held the frame 0.34 s for them
static func warm() -> void:
	for me_v: Variant in _get_shared_meshes().values():
		var me := me_v as PrimitiveMesh
		me.get_rid()
		if me.material != null:
			me.material.get_rid()
	if KFxSwitch.on("town_fire"):
		KFirePicks.warm("brazier")


static func _build_default_room_tex() -> Dictionary:
	# 3-column room_light_tex: col 0 = electrified room, col 1 = traditional room, col 2 = dim vault
	var img := Image.create_empty(3, 2, false, Image.FORMAT_RGBAF)
	img.set_pixel(0, 0, Color(0.14, 0.16, 0.19, 0.10))
	img.set_pixel(0, 1, Color(0.98, 0.90, 0.74, 0.0))
	img.set_pixel(1, 0, Color(0.14, 0.15, 0.18, 0.09))
	img.set_pixel(1, 1, Color(1.00, 0.72, 0.38, 0.0))
	img.set_pixel(2, 0, Color(0.06, 0.07, 0.09, 0.08))
	img.set_pixel(2, 1, Color(1.00, 0.66, 0.32, 1.0))
	return {
		"tex": ImageTexture.create_from_image(img),
		"u_elec": 0.5 / 3.0,
		"u_trad": 1.5 / 3.0,
		"u_vault": 2.5 / 3.0,
	}


const KAudioRoomZoneS := preload("res://krator/audio/kaudio_room_zone.gd")
const ROOM_ZONE_MIN_AREA := 60.0   # m2 of floor: below this an interior gets no reverb zone
const ROOM_ZONE_MIN_H := 4.0       # m of height
static var room_zones := not OS.get_cmdline_user_args().has("--no-room-zones")


# THE LOOK'S SIDE OF EVERY RIG (krator/look.gd `apply` writes it; empty until a host applies a look): the tier's
# area_portals, interior_probes and voxel_gi. create_rig takes the first two, so a host need not call
# KratorLook.apply_rig after each rig it makes; look_voxel_gi reads the third
static var rig_look := {}


## a fixed, enclosed hero space's VoxelGI where the applied look asks for it (photo, --voxel-gi): bounds
## [x0, y0, z0, x1, y1, z1] in the holder's frame, baked from bake_root. null when the look does not ask
static func look_voxel_gi(holder: Node3D, bounds: Array, bake_root: Node = null) -> VoxelGI:
	if not bool(rig_look.get("voxel_gi", false)):
		return null
	return attach_landmark_voxel_gi(holder, bounds, bake_root)


static func create_rig(parent: Node3D = null, rig_name := "KitLightingRig") -> Dictionary:
	var root := Node3D.new()
	root.name = rig_name
	if parent != null:
		parent.add_child(root)
	var rtex := _build_default_room_tex()
	var rig := {
		"root": root,
		"buildings": [],
		"room_tex": rtex["tex"],
		"u_elec": rtex["u_elec"],
		"u_trad": rtex["u_trad"],
		"indoor_mats": [],
		"mode": MODE_AUTO,
		"sun_alt": 0.65,
		"area_portals": bool(rig_look.get("area_portals", true)),
		"interior_probes": bool(rig_look.get("interior_probes", true)),
		"max_active_probes": 12,
		"probe_dist_m": 42.0,
		"total_fixtures": 0,
		"total_portals": 0,
		"total_probes": 0,
	}
	root.set_meta("krator_lighting_rig", rig)
	return rig


static func is_software_adapter() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	var ad := RenderingServer.get_video_adapter_name().to_lower()
	return ad.contains("llvmpipe") or ad.contains("lavapipe") or ad.contains("swiftshader")


static func attach_landmark_voxel_gi(holder: Node3D, bounds: Array, bake_root: Node = null, subdiv := VoxelGI.SUBDIV_64) -> VoxelGI:
	if holder == null or bounds.size() < 6:
		return null
	var bx0 := float(bounds[0]); var by0 := float(bounds[1]); var bz0 := float(bounds[2])
	var bx1 := float(bounds[3]); var by1 := float(bounds[4]); var bz1 := float(bounds[5])
	var vgi := VoxelGI.new()
	vgi.name = "LandmarkVoxelGI"
	vgi.position = Vector3((bx0 + bx1) * 0.5, (by0 + by1) * 0.5, (bz0 + bz1) * 0.5)
	vgi.size = Vector3(maxf(4.0, bx1 - bx0 + 2.0), maxf(3.0, by1 - by0 + 2.0), maxf(4.0, bz1 - bz0 + 2.0))
	vgi.subdiv = subdiv
	holder.add_child(vgi)
	if is_software_adapter():
		vgi.visible = false
	elif bake_root != null:
		vgi.bake(bake_root)
	return vgi


static func vertex_corner_ao(p: Vector3, n: Vector3, b: PackedFloat32Array, reach := 0.85) -> float:
	if b.size() < 6 or reach <= 0.0:
		return 1.0
	var df := maxf(0.0, p.y - b[1])
	var dc := maxf(0.0, b[4] - p.y)
	var dw := maxf(0.0, p.x - b[0])
	var de := maxf(0.0, b[3] - p.x)
	var dn := maxf(0.0, p.z - b[2])
	var ds := maxf(0.0, b[5] - p.z)
	var f_floor := 1.0 if n.y > 0.65 else (0.62 + 0.38 * _smoothstep(0.0, reach, df))
	var f_ceil := 1.0 if n.y < -0.65 else (0.68 + 0.32 * _smoothstep(0.0, reach, dc))
	var f_w := 1.0 if n.x > 0.65 else (0.68 + 0.32 * _smoothstep(0.0, reach, dw))
	var f_e := 1.0 if n.x < -0.65 else (0.68 + 0.32 * _smoothstep(0.0, reach, de))
	var f_n := 1.0 if n.z > 0.65 else (0.68 + 0.32 * _smoothstep(0.0, reach, dn))
	var f_s := 1.0 if n.z < -0.65 else (0.68 + 0.32 * _smoothstep(0.0, reach, ds))
	return clampf(f_floor * f_ceil * minf(f_w, f_e) * minf(f_n, f_s), 0.44, 1.0)


static func make_indoor_shader_material(src: Material, room_tex: Texture2D, mat_list: Array) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = INTERIOR_SHADER
	sm.set_shader_parameter("room_light_tex", room_tex)
	sm.set_shader_parameter("use_instancing_room", false)
	sm.set_shader_parameter("use_corner_ao", true)
	sm.set_shader_parameter("sun_day_factor", 1.0)
	sm.set_shader_parameter("lamp_amb_scale", 1.0)
	if src is ShaderMaterial:
		var s := src as ShaderMaterial
		for p in [
			"albedo_tex", "normal_tex", "rough_tex", "nrc_tex",
			"has_albedo", "has_normal", "has_rough", "use_nrc", "normal_enc",
			"cavity_k", "mip_var_lo", "mip_var_hi", "tint",
			"uv_scale", "uv_offset", "normal_scale", "roughness_k", "metal", "specular_k",
			"bu_mix", "bu_macro", "bu_cell", "world_uv", "tile_m", "world_uv_offset",
			"colour", "flip_v", "emission", "unlit", "alpha_test",
			"triplanar", "tri_per_m", "tri_gain"
		]:
			var val = s.get_shader_parameter(p)
			if val != null:
				sm.set_shader_parameter(p, val)
	elif src is StandardMaterial3D:
		var st := src as StandardMaterial3D
		var lin_c := st.albedo_color.srgb_to_linear()
		var is_unlit := st.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.set_shader_parameter("colour", Vector3(lin_c.r, lin_c.g, lin_c.b))
		sm.set_shader_parameter("tint", st.vertex_color_use_as_albedo)
		sm.set_shader_parameter("unlit", is_unlit)
		sm.set_shader_parameter("roughness_k", st.roughness)
		sm.set_shader_parameter("metal", st.metallic)
		sm.set_shader_parameter("specular_k", st.metallic_specular)
		sm.set_shader_parameter("uv_scale", st.uv1_scale)
		sm.set_shader_parameter("uv_offset", st.uv1_offset)
		sm.set_shader_parameter("has_albedo", st.albedo_texture != null)
		if st.albedo_texture != null:
			sm.set_shader_parameter("albedo_tex", st.albedo_texture)
		sm.set_shader_parameter("has_normal", st.normal_enabled and st.normal_texture != null)
		if st.normal_enabled and st.normal_texture != null:
			sm.set_shader_parameter("normal_tex", st.normal_texture)
			sm.set_shader_parameter("normal_scale", st.normal_scale)
		sm.set_shader_parameter("has_rough", st.roughness_texture != null)
		if st.roughness_texture != null:
			sm.set_shader_parameter("rough_tex", st.roughness_texture)
	mat_list.append(sm)
	return sm


# Splits strictly indoor ceiling / inner-partition triangles onto Layer 2 (`library_interior.gdshader` with zero sun leak)
# while keeping outer facade & roof shell triangles on Layer 1 (`SHADOW_CASTING_SETTING_DOUBLE_SIDED`).
static func split_indoor_surface(surf: Dictionary, lighting_meta: Dictionary, rig: Dictionary, is_elec_default: bool) -> Dictionary:
	var arrays: Array = surf.get("arrays", [])
	var mat: Material = surf.get("material", null)
	var sfam := str(surf.get("fam", "")).to_lower()
	var is_single_sheet_cloth := sfam.contains("canvas") or sfam.contains("felt") or sfam.contains("goat") or sfam.contains("cloth") or sfam.contains("tent") or sfam.contains("hide") or sfam.contains("velarium") or sfam.contains("shamiyana") or sfam.contains("awning") or sfam.contains("sail") or sfam == "flag"
	if arrays.is_empty() or is_single_sheet_cloth or not bool(lighting_meta.get("enclosed", false)) or bool(surf.get("glass", false)) or bool(surf.get("emissive", false)):
		var full_am := ArrayMesh.new()
		if not arrays.is_empty():
			full_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			if mat != null:
				full_am.surface_set_material(0, mat)
		return {"exterior_mesh": full_am, "indoor_mesh": null, "indoor_tris": 0}

	var b_arr: Array = lighting_meta.get("bounds", [])
	var ib_arr: Array = lighting_meta.get("interiorBox", [])
	if b_arr.size() < 6 or ib_arr.size() < 6:
		var fb_am := ArrayMesh.new()
		fb_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mat != null:
			fb_am.surface_set_material(0, mat)
		return {"exterior_mesh": fb_am, "indoor_mesh": null, "indoor_tris": 0}

	var bx0 := float(b_arr[0]); var by0 := float(b_arr[1]); var bz0 := float(b_arr[2])
	var bx1 := float(b_arr[3]); var by1 := float(b_arr[4]); var bz1 := float(b_arr[5])
	var room_b := PackedFloat32Array([
		float(ib_arr[0]), float(ib_arr[1]), float(ib_arr[2]),
		float(ib_arr[3]), float(ib_arr[4]), float(ib_arr[5])
	])
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var UV0: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var COL: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()

	var n_tri := int(IDX.size() / 3) if IDX.size() > 0 else int(V.size() / 3)
	if n_tri <= 0 or n_tri > 35000:
		var lg_am := ArrayMesh.new()
		lg_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mat != null:
			lg_am.surface_set_material(0, mat)
		return {"exterior_mesh": lg_am, "indoor_mesh": null, "indoor_tris": 0}

	var ext_idx := PackedInt32Array()
	var ind_v := PackedVector3Array()
	var ind_n := PackedVector3Array()
	var ind_uv := PackedVector2Array()
	var ind_uv2 := PackedVector2Array()
	var ind_col := PackedColorArray()
	var room_u := float(rig["u_elec"]) if is_elec_default else float(rig["u_trad"])

	var has_n := N.size() == V.size()
	var has_uv := UV0.size() == V.size()
	var has_col := COL.size() == V.size()

	# Collect verified raycast interior ceiling anchors from `lighting_meta.fixtures` so exterior setbacks,
	# porches, colonnades, towers, and T/L-wings NEVER lose directional sunlight or sky ambient!
	var int_ceils: Array[Vector4] = []
	for f_v in lighting_meta.get("fixtures", []):
		if not (f_v is Dictionary):
			continue
		var fd_c: Dictionary = f_v
		if not bool(fd_c.get("interior", false)):
			continue
		var fp_c: Array = fd_c.get("pos", [])
		var cy_c := float(fd_c.get("ceilY", NAN))
		if fp_c.size() >= 3 and is_finite(cy_c):
			var reach_r := clampf(float(fd_c.get("range", 6.0)) * 0.34, 1.4, 3.6)
			int_ceils.append(Vector4(float(fp_c[0]), cy_c, float(fp_c[2]), reach_r))

	if int_ceils.is_empty():
		var ext_only_am := ArrayMesh.new()
		ext_only_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mat != null:
			ext_only_am.surface_set_material(0, mat)
		return {"exterior_mesh": ext_only_am, "indoor_mesh": null, "indoor_tris": 0}

	# Group connected coplanar downward-facing ceiling triangles so coplanar ceiling quads never split diagonally
	# across Layer 1 (sunlit) and Layer 2 (indoor sun-masked).
	var ceil_uf := PackedInt32Array()
	ceil_uf.resize(n_tri)
	var is_down_ceil := PackedByteArray()
	is_down_ceil.resize(n_tri)
	var tri_direct_ind := PackedByteArray()
	tri_direct_ind.resize(n_tri)
	var edge_owner := {}
	var vert_q := {}
	var next_vq := 0
	for ti in n_tri:
		ceil_uf[ti] = ti
		var i0 := IDX[ti * 3] if IDX.size() > 0 else ti * 3
		var i1 := IDX[ti * 3 + 1] if IDX.size() > 0 else ti * 3 + 1
		var i2 := IDX[ti * 3 + 2] if IDX.size() > 0 else ti * 3 + 2
		var va := V[i0]; var vb := V[i1]; var vc := V[i2]
		var mc := (va + vb + vc) * (1.0 / 3.0)
		var na := N[i0] if has_n else Vector3.UP
		var nb := N[i1] if has_n else Vector3.UP
		var nc := N[i2] if has_n else Vector3.UP
		var mn := (na + nb + nc).normalized()
		if mn.y < -0.82 and mc.y > room_b[1] + 1.2 and mc.y < by1 - 0.12:
			var min_vx := minf(va.x, minf(vb.x, vc.x))
			var max_vx := maxf(va.x, maxf(vb.x, vc.x))
			var min_vz := minf(va.z, minf(vb.z, vc.z))
			var max_vz := maxf(va.z, maxf(vb.z, vc.z))
			# Exclude wide exterior eaves extending outside the room envelope from merging with indoor ceilings
			if min_vx >= room_b[0] - 0.35 and max_vx <= room_b[3] + 0.35 and min_vz >= room_b[2] - 0.35 and max_vz <= room_b[5] + 0.35:
				is_down_ceil[ti] = 1
				var qids: Array[int] = [0, 0, 0]
				var vpts: Array[Vector3] = [va, vb, vc]
				for k in 3:
					var vp: Vector3 = vpts[k]
					var vk := "%d,%d,%d" % [int(round(vp.x * 40.0)), int(round(vp.y * 40.0)), int(round(vp.z * 40.0))]
					if vert_q.has(vk):
						qids[k] = int(vert_q[vk])
					else:
						next_vq += 1
						vert_q[vk] = next_vq
						qids[k] = next_vq
				for e_idx in 3:
					var a_q: int = qids[e_idx]
					var b_q: int = qids[(e_idx + 1) % 3]
					if a_q == b_q:
						continue
					var ek := "%d_%d" % [mini(a_q, b_q), maxi(a_q, b_q)]
					if edge_owner.has(ek):
						var prev_t: int = int(edge_owner[ek])
						var r1 := ti
						while ceil_uf[r1] != r1:
							ceil_uf[r1] = ceil_uf[ceil_uf[r1]]
							r1 = ceil_uf[r1]
						var r2 := prev_t
						while ceil_uf[r2] != r2:
							ceil_uf[r2] = ceil_uf[ceil_uf[r2]]
							r2 = ceil_uf[r2]
						if r1 != r2:
							ceil_uf[r1] = r2
					else:
						edge_owner[ek] = ti
				if mc.x > room_b[0] + 0.55 and mc.x < room_b[3] - 0.55 and mc.z > room_b[2] + 0.55 and mc.z < room_b[5] - 0.55:
					for ic in int_ceils:
						var dx_c := mc.x - ic.x
						var dz_c := mc.z - ic.z
						if absf(mc.y - ic.y) <= 0.38 and (dx_c * dx_c + dz_c * dz_c) <= ic.w * ic.w:
							tri_direct_ind[ti] = 1
							break

	var comp_ind := {}
	for ti in n_tri:
		if tri_direct_ind[ti] == 1:
			var r0 := ti
			while ceil_uf[r0] != r0:
				r0 = ceil_uf[r0]
			comp_ind[r0] = true

	for ti in n_tri:
		var i0 := IDX[ti * 3] if IDX.size() > 0 else ti * 3
		var i1 := IDX[ti * 3 + 1] if IDX.size() > 0 else ti * 3 + 1
		var i2 := IDX[ti * 3 + 2] if IDX.size() > 0 else ti * 3 + 2
		var va := V[i0]; var vb := V[i1]; var vc := V[i2]
		var na := N[i0] if has_n else Vector3.UP
		var nb := N[i1] if has_n else Vector3.UP
		var nc := N[i2] if has_n else Vector3.UP

		var is_indoor_ceil := false
		if is_down_ceil[ti] == 1:
			var r_c := ti
			while ceil_uf[r_c] != r_c:
				r_c = ceil_uf[r_c]
			is_indoor_ceil = comp_ind.has(r_c)

		if is_indoor_ceil:
			var ao0 := vertex_corner_ao(va, na, room_b)
			var ao1 := vertex_corner_ao(vb, nb, room_b)
			var ao2 := vertex_corner_ao(vc, nc, room_b)
			ind_v.append(va); ind_v.append(vb); ind_v.append(vc)
			ind_n.append(na); ind_n.append(nb); ind_n.append(nc)
			ind_uv.append(UV0[i0] if has_uv else Vector2.ZERO)
			ind_uv.append(UV0[i1] if has_uv else Vector2.ZERO)
			ind_uv.append(UV0[i2] if has_uv else Vector2.ZERO)
			ind_uv2.append(Vector2(room_u, ao0))
			ind_uv2.append(Vector2(room_u, ao1))
			ind_uv2.append(Vector2(room_u, ao2))
			var c0 := COL[i0] if has_col else Color.WHITE
			var c1 := COL[i1] if has_col else Color.WHITE
			var c2 := COL[i2] if has_col else Color.WHITE
			ind_col.append(Color(c0.r, c0.g, c0.b, ao0))
			ind_col.append(Color(c1.r, c1.g, c1.b, ao1))
			ind_col.append(Color(c2.r, c2.g, c2.b, ao2))
		else:
			ext_idx.append(i0); ext_idx.append(i1); ext_idx.append(i2)

	if ind_v.is_empty():
		var all_am := ArrayMesh.new()
		all_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mat != null:
			all_am.surface_set_material(0, mat)
		return {"exterior_mesh": all_am, "indoor_mesh": null, "indoor_tris": 0}

	var ext_am: ArrayMesh = null
	if ext_idx.size() >= 3:
		var ext_arrays := arrays.duplicate()
		ext_arrays[Mesh.ARRAY_INDEX] = ext_idx
		ext_am = ArrayMesh.new()
		ext_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ext_arrays)
		if mat != null:
			ext_am.surface_set_material(0, mat)

	var ind_arrays := []
	ind_arrays.resize(Mesh.ARRAY_MAX)
	ind_arrays[Mesh.ARRAY_VERTEX] = ind_v
	ind_arrays[Mesh.ARRAY_NORMAL] = ind_n
	ind_arrays[Mesh.ARRAY_TEX_UV] = ind_uv
	ind_arrays[Mesh.ARRAY_TEX_UV2] = ind_uv2
	ind_arrays[Mesh.ARRAY_COLOR] = ind_col
	var ind_am := ArrayMesh.new()
	ind_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ind_arrays)
	var ind_mat := make_indoor_shader_material(mat, rig["room_tex"], rig["indoor_mats"])
	ind_am.surface_set_material(0, ind_mat)

	return {
		"exterior_mesh": ext_am,
		"indoor_mesh": ind_am,
		"indoor_tris": int(ind_v.size() / 3),
	}


## a point (the piece's frame) in one of the rooms' boxes [x0,y0,z0,x1,y1,z1, ...], 0.35 m wider
static func _in_rooms(rooms: PackedFloat32Array, p: Vector3) -> bool:
	for ri in rooms.size() / 6:
		var o := ri * 6
		if p.x >= rooms[o] - 0.35 and p.x <= rooms[o + 3] + 0.35 and p.y >= rooms[o + 1] - 0.35 and p.y <= rooms[o + 4] + 0.35 \
				and p.z >= rooms[o + 2] - 0.35 and p.z <= rooms[o + 5] + 0.35:
			return true
	return false


static func add_building_lights(rig: Dictionary, info: Dictionary) -> Dictionary:
	if bool(rig.get("lazy", false)):
		return _add_building_lights_lazy(rig, info)
	return _add_building_lights_now(rig, info, true)


## LAZY RIGS (perf pass 2026-12-11; rig["lazy"] = true): a building's record only (its centre, radius and profile); its
## lights and fixture meshes are made by update_rig when the eye first comes within the rig's fade distance, and freed again
## past 1.6 times it. Erehwon City made 57,000 fixture nodes for 1,574 buildings up front, of which the eye lights ~40
static func _add_building_lights_lazy(rig: Dictionary, info: Dictionary) -> Dictionary:
	var kit_id := str(info.get("kit_id", ""))
	var culture := str(info.get("culture", ""))
	var piece_key := str(info.get("piece_key", ""))
	var bldg_id := str(info.get("id", kit_id + ":" + piece_key))
	var xform: Transform3D = info.get("transform", Transform3D.IDENTITY)
	var lmeta: Dictionary = info.get("lighting", {})
	var b_arr: Array = lmeta.get("bounds", [-3.0, 0.0, -3.0, 3.0, 6.0, 3.0])
	var b := [-3.0, 0.0, -3.0, 3.0, 6.0, 3.0]
	if b_arr.size() >= 6:
		b = [float(b_arr[0]), float(b_arr[1]), float(b_arr[2]), float(b_arr[3]), float(b_arr[4]), float(b_arr[5])]
	var local_center := Vector3((b[0] + b[3]) * 0.5, (b[1] + b[4]) * 0.5, (b[2] + b[5]) * 0.5)
	var prof := kit_profile(kit_id, culture)
	var bset := {
		"id": bldg_id,
		"kit_id": kit_id,
		"piece_key": piece_key,
		"profile": prof,
		"holder": null,
		"center_world": xform * local_center,
		"local_bounds": b,
		"radius": maxf(1.5, 0.5 * Vector2(b[3] - b[0], b[5] - b[2]).length()),
		"enclosed": bool(lmeta.get("enclosed", false)),
		"sheltered": bool(lmeta.get("sheltered", false)),
		"artificial_lights": [],
		"portal_lights": [],
		"spill_lights": [],
		"elec_housings": [],
		"trad_housings": [],
		"bulb_mat": null,
		"halo_mat": null,
		"fixtures": [],
		"phase": float((bldg_id.hash() & 0x7fffffff) % 10000) * 0.0017,
		"active_mode": str(prof["default_mode"]),
		"pending_info": info,
	}
	(rig["buildings"] as Array).append(bset)
	rig["total_fixtures"] = int(rig["total_fixtures"]) + (lmeta.get("fixtures", []) as Array).size()
	return bset


## a lazy building's lights and fixtures made now (main thread: update_rig)
static func _materialize(rig: Dictionary, bset: Dictionary) -> void:
	var info: Dictionary = bset.get("pending_info", {})
	if info.is_empty():
		return
	var built := _add_building_lights_now(rig, info, false)
	for k: String in ["holder", "artificial_lights", "portal_lights", "spill_lights", "interior_probe", "elec_housings", "trad_housings", "bulb_mat", "halo_mat", "fixtures"]:
		bset[k] = built[k]


## a lazy building's lights and fixtures freed (it keeps its record)
static func _dematerialize(bset: Dictionary) -> void:
	var holder: Node3D = bset.get("holder", null)
	if holder != null and is_instance_valid(holder):
		holder.queue_free()
	bset["holder"] = null
	bset["interior_probe"] = null   # freed with its holder
	for k: String in ["artificial_lights", "portal_lights", "spill_lights", "elec_housings", "trad_housings", "fixtures"]:
		bset[k] = []


static func _add_building_lights_now(rig: Dictionary, info: Dictionary, register: bool) -> Dictionary:
	var kit_id := str(info.get("kit_id", ""))
	var culture := str(info.get("culture", ""))
	var piece_key := str(info.get("piece_key", ""))
	var bldg_id := str(info.get("id", kit_id + ":" + piece_key))
	var xform: Transform3D = info.get("transform", Transform3D.IDENTITY)
	var lmeta: Dictionary = info.get("lighting", {})
	var parent_node: Node3D = info.get("parent", rig.get("root", null))

	var prof := kit_profile(kit_id, culture)
	var b_arr: Array = lmeta.get("bounds", [-3.0, 0.0, -3.0, 3.0, 6.0, 3.0])
	var bx0 := float(b_arr[0]) if b_arr.size() >= 6 else -3.0
	var by0 := float(b_arr[1]) if b_arr.size() >= 6 else 0.0
	var bz0 := float(b_arr[2]) if b_arr.size() >= 6 else -3.0
	var bx1 := float(b_arr[3]) if b_arr.size() >= 6 else 3.0
	var by1 := float(b_arr[4]) if b_arr.size() >= 6 else 6.0
	var bz1 := float(b_arr[5]) if b_arr.size() >= 6 else 3.0

	var local_center := Vector3((bx0 + bx1) * 0.5, (by0 + by1) * 0.5, (bz0 + bz1) * 0.5)
	var world_center := xform * local_center
	var radius := maxf(1.5, 0.5 * Vector2(bx1 - bx0, bz1 - bz0).length())
	var enclosed := bool(lmeta.get("enclosed", false))
	var sheltered := bool(lmeta.get("sheltered", false))
	var indoor_rooms: PackedFloat32Array = info.get("indoor_rooms", PackedFloat32Array())
	var n_indoor_only := 0

	var holder := Node3D.new()
	holder.name = ("BLight_" + bldg_id).validate_node_name()
	holder.transform = xform
	holder.set_meta("krator_building_id", bldg_id)
	holder.set_meta("krator_kit", kit_id)
	holder.set_meta("krator_piece", piece_key)
	if parent_node != null:
		parent_node.add_child(holder)

	# Per-building shared emissive bulb & halo materials so mode/clock updates touch 2 materials per building
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb_mat.albedo_color = prof["elec_color"] if str(prof["default_mode"]) == MODE_ELECTRIFIED else prof["trad_color"]

	var halo_mat := StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	halo_mat.no_depth_test = false
	halo_mat.albedo_color = Color(bulb_mat.albedo_color.r, bulb_mat.albedo_color.g, bulb_mat.albedo_color.b, 0.22)

	var meshes := _get_shared_meshes()
	var art_lights: Array = []
	var elec_housings: Array = []
	var trad_housings: Array = []
	var fixture_records: Array = []

	var raw_fixtures: Array = lmeta.get("fixtures", [])
	for fi in raw_fixtures.size():
		var fd: Dictionary = raw_fixtures[fi]
		var pa: Array = fd.get("pos", [0.0, 2.2, 0.0])
		if pa.size() < 3:
			continue
		var fpos := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var amp := clampf(float(fd.get("amp", 1.0)), 0.25, 3.0)
		var base_range := clampf(float(fd.get("range", 7.5)), 3.5, 48.0)
		var fkind := str(fd.get("kind", "ceiling"))
		var is_interior := bool(fd.get("interior", true))
		var has_mesh := bool(fd.get("hasMesh", false))
		var floor_y := float(fd.get("floorY", maxf(by0, 0.0)))
		var ceil_y := float(fd.get("ceilY", maxf(fpos.y + 0.25, by1 - 0.15)))
		if ceil_y < floor_y + 0.6:
			ceil_y = maxf(fpos.y + 0.25, floor_y + 1.8)
		var clear_h := ceil_y - floor_y

		var is_anc_lumen := str(prof["elec_style"]) == "ancient_lumen"
		var is_floor_hearth := (fkind == "hearth" or str(prof["trad_style"]) == "hearth_brazier")

		var e_y := (ceil_y - 0.035) if is_anc_lumen else clampf(ceil_y - minf(0.82, clear_h * 0.22), floor_y + 1.80, ceil_y - 0.14)
		var e_omni_y := fpos.y if has_mesh else (maxf(floor_y + 0.65, ceil_y - 0.28) if is_anc_lumen else maxf(floor_y + 0.85, e_y - 0.10))

		var t_y := floor_y if is_floor_hearth else clampf(ceil_y - minf(0.92, clear_h * 0.25), floor_y + 1.80, ceil_y - 0.16)
		var t_omni_y := fpos.y if has_mesh else (minf(ceil_y - 0.25, floor_y + 0.82) if is_floor_hearth else maxf(floor_y + 0.85, t_y - 0.08))

		var init_omni_y := e_omni_y if str(prof["default_mode"]) == MODE_ELECTRIFIED else t_omni_y
		var omni_pos := Vector3(fpos.x, init_omni_y, fpos.z)

		var omni := OmniLight3D.new()
		omni.name = "Omni_%d" % fi
		omni.position = omni_pos
		# INDOOR LAYERS: a lamp standing in an enclosed room of a piece drawn with its faces split by side (info
		# "indoor_rooms", KratorMultikitCity + krator/indoor_split.gd) lights the indoor layer only: unshadowed, on both
		# layers its range reached through walls and roofs onto the outside of lower blocks and neighbours. Anywhere else
		# (an outside lamp, a porch, a piece not split) it lights both layers as before
		var indoor_only := is_interior and not indoor_rooms.is_empty() and (_in_rooms(indoor_rooms, fpos) or _in_rooms(indoor_rooms, omni_pos))
		omni.light_cull_mask = INDOOR_LAYER if indoor_only else BOTH_LAYERS
		omni.set_meta("indoor_only", indoor_only)
		if indoor_only:
			n_indoor_only += 1
		omni.light_specular = 0.12
		omni.light_size = 0.26
		omni.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
		omni.shadow_enabled = false
		omni.set_meta("base_amp", amp)
		omni.set_meta("base_range", base_range)
		omni.set_meta("interior", is_interior)
		omni.set_meta("fixture_kind", fkind)
		omni.set_meta("elec_y", e_omni_y)
		omni.set_meta("trad_y", t_omni_y)
		omni.set_meta("krator_fixture_inspector", {
			"kit": kit_id,
			"piece": piece_key,
			"kind": fkind,
			"local_pos": omni_pos,
			"floor_y": floor_y,
			"ceil_y": ceil_y,
			"amp": amp,
			"range": base_range,
			"interior": is_interior,
		})
		holder.add_child(omni)
		art_lights.append(omni)

		# Visible physical fixture assembly (skipped when the kit's .glb already models a lamp/lantern mesh at fpos)
		if not has_mesh:
			var e_root := Node3D.new()
			e_root.name = "ElecFixture_%d" % fi
			e_root.position = Vector3(fpos.x, e_y, fpos.z)
			holder.add_child(e_root)
			elec_housings.append(e_root)

			var e_house := MeshInstance3D.new()
			e_house.layers = BOTH_LAYERS
			e_house.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if is_anc_lumen:
				e_house.mesh = meshes["bezel"]
				e_house.position = Vector3(0.0, 0.02, 0.0)
			else:
				e_house.mesh = meshes["shade"]
				e_house.position = Vector3(0.0, 0.09, 0.0)
				var rod_e := (ceil_y + 0.02) - (e_y + 0.13)
				if rod_e > 0.03:
					var e_cord := MeshInstance3D.new()
					e_cord.layers = BOTH_LAYERS
					e_cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					e_cord.mesh = meshes["cord_unit"]
					e_cord.scale = Vector3(1.0, rod_e, 1.0)
					e_cord.position = Vector3(0.0, 0.13 + rod_e * 0.5, 0.0)
					e_root.add_child(e_cord)
			e_root.add_child(e_house)

			var e_core := MeshInstance3D.new()
			e_core.layers = BOTH_LAYERS
			e_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			e_core.mesh = meshes["lumen_core"] if is_anc_lumen else meshes["bulb_core"]
			e_core.position = Vector3(0.0, -0.005 if is_anc_lumen else -0.01, 0.0)
			e_core.material_override = bulb_mat
			e_root.add_child(e_core)

			var t_root := Node3D.new()
			t_root.name = "TradFixture_%d" % fi
			t_root.position = Vector3(fpos.x, t_y, fpos.z)
			holder.add_child(t_root)
			trad_housings.append(t_root)

			if is_floor_hearth:
				var t_stand := MeshInstance3D.new()
				t_stand.layers = BOTH_LAYERS
				t_stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				t_stand.mesh = meshes["brazier_stand"]
				t_stand.position = Vector3(0.0, 0.09, 0.0)
				t_root.add_child(t_stand)

				var t_bowl := MeshInstance3D.new()
				t_bowl.layers = BOTH_LAYERS
				t_bowl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				t_bowl.mesh = meshes["brazier_bowl"]
				t_bowl.position = Vector3(0.0, 0.23, 0.0)
				t_root.add_child(t_bowl)

				# a real fire in the bowl (krator/fx/fire_picks.gd; KFxSwitch "town_fire"): at most TOWN_FIRES_MAX at once,
				# the lowest quality, no smoke (it would rise through the roof indoors), no light of its own (this fixture's
				# OmniLight lights it); past the cap, and with the switch off, the flame sphere as before
				var fire: Node3D = null
				if KFxSwitch.on("town_fire") and t_root.is_inside_tree() and t_root.get_tree().get_nodes_in_group("k_town_fire").size() < TOWN_FIRES_MAX:
					fire = KFirePicks.place(t_root, "brazier", Vector3(0.0, 0.27, 0.0), {"scale": 0.45, "quality": 4, "smoke": false, "light": false})
				if fire != null:
					fire.add_to_group("k_town_fire")
				else:
					var t_flame := MeshInstance3D.new()
					t_flame.layers = BOTH_LAYERS
					t_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					t_flame.mesh = meshes["flame_core"]
					t_flame.position = Vector3(0.0, 0.31, 0.0)
					t_flame.material_override = bulb_mat
					t_root.add_child(t_flame)
			else:
				var t_cap := MeshInstance3D.new()
				t_cap.layers = BOTH_LAYERS
				t_cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				t_cap.mesh = meshes["lantern_cap"]
				t_cap.position = Vector3(0.0, 0.10, 0.0)
				t_root.add_child(t_cap)

				var rod_t := (ceil_y + 0.02) - (t_y + 0.14)
				if rod_t > 0.03:
					var t_cord := MeshInstance3D.new()
					t_cord.layers = BOTH_LAYERS
					t_cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					t_cord.mesh = meshes["cord_unit"]
					t_cord.scale = Vector3(1.0, rod_t, 1.0)
					t_cord.position = Vector3(0.0, 0.14 + rod_t * 0.5, 0.0)
					t_root.add_child(t_cord)

				var t_core := MeshInstance3D.new()
				t_core.layers = BOTH_LAYERS
				t_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				t_core.mesh = meshes["flame_core"]
				t_core.position = Vector3(0.0, -0.01, 0.0)
				t_core.material_override = bulb_mat
				t_root.add_child(t_core)

		fixture_records.append({
			"local_pos": omni_pos,
			"world_pos": xform * omni_pos,
			"floor_y": floor_y,
			"ceil_y": ceil_y,
			"has_mesh": has_mesh,
			"kind": fkind,
			"amp": amp,
			"range": base_range,
			"interior": is_interior,
		})

	# Daytime doorway / window portal lights (Godot 4.7 rectangular AreaLight3D portals, max 2 per enclosed building)
	var portal_lights: Array = []
	var raw_portals: Array = lmeta.get("portals", [])
	var use_area_portals := bool(rig.get("area_portals", true))
	if enclosed and not raw_portals.is_empty():
		var p_limit := mini(2, raw_portals.size())
		var p_range := clampf(minf(bx1 - bx0, bz1 - bz0) * 0.65 + 2.5, 3.5, 10.5)
		for pi in p_limit:
			var pd: Dictionary = raw_portals[pi]
			var ppa: Array = pd.get("pos", [])
			if ppa.size() < 3:
				continue
			var ppos := Vector3(float(ppa[0]), float(ppa[1]) + 1.35, float(ppa[2]))
			var to_in := Vector3(local_center.x - ppos.x, 0.0, local_center.z - ppos.z)
			var in_dir := to_in.normalized() if to_in.length() > 0.15 else Vector3.BACK
			if to_in.length() > 0.25:
				ppos += in_dir * minf(0.55 if use_area_portals else 0.85, to_in.length() * 0.40)
			ppos.x = clampf(ppos.x, bx0 + 0.1, bx1 - 0.1)
			ppos.y = clampf(ppos.y, by0 + 0.3, by1 - 0.15)
			ppos.z = clampf(ppos.z, bz0 + 0.1, bz1 - 0.1)

			if use_area_portals:
				var pal := AreaLight3D.new()
				pal.name = "PortalArea_%d" % pi
				var pw := clampf(float(pd.get("w", 1.35)), 0.85, 3.4)
				var ph := clampf(float(pd.get("h", 2.15)), 1.10, 3.6)
				pal.area_size = Vector2(pw, ph)
				pal.area_range = p_range
				pal.area_attenuation = 1.12
				pal.area_normalize_energy = true
				pal.light_color = Color(0.88, 0.93, 1.00)
				pal.light_indirect_energy = 1.35
				pal.light_cull_mask = BOTH_LAYERS
				pal.shadow_enabled = false
				holder.add_child(pal)
				var aim := (in_dir + Vector3(0.0, -0.24, 0.0)).normalized()
				var up_v := Vector3.UP if absf(aim.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
				pal.transform = Transform3D(Basis.looking_at(aim, up_v), ppos)
				portal_lights.append(pal)
			else:
				var pomni := OmniLight3D.new()
				pomni.name = "PortalFill_%d" % pi
				pomni.position = ppos
				pomni.light_color = Color(0.82, 0.90, 1.00)
				pomni.omni_range = p_range
				pomni.omni_attenuation = 1.45
				pomni.light_cull_mask = BOTH_LAYERS
				pomni.shadow_enabled = false
				holder.add_child(pomni)
				portal_lights.append(pomni)

	# A ROOM FOR THE EAR (krator/audio/kaudio_room_zone.gd): a large enclosed interior is a "hall" to the audio host, so
	# steps and voices inside it take the hall's reverb. Small rooms stay dry (ROOM_ZONE_MIN_*). The zone is a child of
	# the building's light holder: made and freed with it, and no cost where no audio host runs
	if enclosed and room_zones:
		var zb: Array = lmeta.get("interiorBox", b_arr) if lmeta.get("interiorBox") is Array and (lmeta.get("interiorBox") as Array).size() >= 6 else b_arr
		var zs := Vector3(float(zb[3]) - float(zb[0]), float(zb[4]) - float(zb[1]), float(zb[5]) - float(zb[2]))
		if zs.x * zs.z >= ROOM_ZONE_MIN_AREA and zs.y >= ROOM_ZONE_MIN_H:
			var zone: Area3D = KAudioRoomZoneS.make("hall", zs)
			zone.name = "RoomZone"
			zone.position = Vector3((float(zb[0]) + float(zb[3])) * 0.5, (float(zb[1]) + float(zb[4])) * 0.5, (float(zb[2]) + float(zb[5])) * 0.5)
			holder.add_child(zone)

	# Box-projected interior ReflectionProbe (`interior = true` prevents sky bleed through roofs; activated only within probe_dist_m)
	var interior_probe: ReflectionProbe = null
	if enclosed and bool(rig.get("interior_probes", true)):
		var ib: Array = lmeta.get("interiorBox", b_arr) if lmeta.get("interiorBox") is Array and (lmeta.get("interiorBox") as Array).size() >= 6 else b_arr
		var ix0 := float(ib[0]); var iy0 := float(ib[1]); var iz0 := float(ib[2])
		var ix1 := float(ib[3]); var iy1 := float(ib[4]); var iz1 := float(ib[5])
		var sx := maxf(2.0, ix1 - ix0 + 0.35)
		var sy := maxf(2.0, iy1 - iy0 + 0.45)
		var sz := maxf(2.0, iz1 - iz0 + 0.35)
		interior_probe = ReflectionProbe.new()
		interior_probe.name = "InteriorProbe"
		interior_probe.position = Vector3((ix0 + ix1) * 0.5, (iy0 + iy1) * 0.5, (iz0 + iz1) * 0.5)
		interior_probe.size = Vector3(sx, sy, sz)
		interior_probe.max_distance = maxf(12.0, maxf(sx, sz) * 1.35)
		interior_probe.box_projection = true
		interior_probe.interior = true
		interior_probe.intensity = 0.88
		interior_probe.blend_distance = 0.75
		interior_probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		var amb_col: Color = (prof["elec_color"] if str(prof["default_mode"]) == MODE_ELECTRIFIED else prof["trad_color"]).lerp(Color(0.75, 0.80, 0.88), 0.35)
		interior_probe.ambient_color = amb_col
		interior_probe.ambient_color_energy = 0.36
		interior_probe.update_mode = ReflectionProbe.UPDATE_ONCE
		# INDOOR LAYERS: the probe's box is the rooms' bounds, so a stepped building's lower roof and the upper storey's
		# outer wall above it sit inside it and took its warm ambient and the lamp-lit room's reflection. Split by side,
		# only the indoor layer takes the probe; the outside layer keeps the sky's
		if not indoor_rooms.is_empty():
			interior_probe.reflection_mask = INDOOR_LAYER
		interior_probe.visible = false
		holder.add_child(interior_probe)
		rig["total_probes"] = int(rig.get("total_probes", 0)) + 1

	# INDOOR LAYERS' door spill: a building whose lamps keep to the indoor layer lights no ground outside its doors (the
	# street is on layer 1), so each of its first two doors gets a short unshadowed spot inside the opening, aimed out and
	# down through it: the warm pool on the threshold and the street at night (update_rig: off by day). The outer wall
	# beside the door faces away from it, so it lights only what faces the doorway
	var spill_lights: Array = []
	if n_indoor_only > 0:
		for pd_v: Variant in raw_portals:
			if spill_lights.size() >= 2:
				break
			var sd: Dictionary = pd_v if pd_v is Dictionary else {}
			if not (str(sd.get("kind", "")) in ["door", "arch", "gate"]):
				continue
			var spa: Array = sd.get("pos", [])
			if spa.size() < 3:
				continue
			var syaw := float(sd.get("yaw", 0.0))
			var sout := Vector3(sin(syaw), 0.0, cos(syaw))
			var sh := clampf(float(sd.get("h", 2.2)), 1.6, 3.6)
			var spot := SpotLight3D.new()
			spot.name = "DoorSpill_%d" % spill_lights.size()
			var spos := Vector3(float(spa[0]), float(spa[1]) + sh * 0.82, float(spa[2])) - sout * 0.45
			var aim := (sout - Vector3(0.0, 0.62, 0.0)).normalized()
			spot.transform = Transform3D(Basis.looking_at(aim, Vector3.UP), spos)
			spot.spot_range = 6.5
			spot.spot_angle = 52.0
			spot.spot_angle_attenuation = 1.6
			spot.spot_attenuation = 1.3
			spot.light_cull_mask = BOTH_LAYERS
			spot.shadow_enabled = false
			spot.light_specular = 0.10
			spot.light_energy = 0.0
			spot.visible = false
			holder.add_child(spot)
			spill_lights.append(spot)

	var phase_seed := float((bldg_id.hash() & 0x7fffffff) % 10000) * 0.0017
	var bset := {
		"spill_lights": spill_lights,
		"id": bldg_id,
		"kit_id": kit_id,
		"piece_key": piece_key,
		"profile": prof,
		"holder": holder,
		"center_world": world_center,
		"local_bounds": [bx0, by0, bz0, bx1, by1, bz1],
		"radius": radius,
		"enclosed": enclosed,
		"sheltered": sheltered,
		"artificial_lights": art_lights,
		"portal_lights": portal_lights,
		"interior_probe": interior_probe,
		"elec_housings": elec_housings,
		"trad_housings": trad_housings,
		"bulb_mat": bulb_mat,
		"halo_mat": halo_mat,
		"fixtures": fixture_records,
		"phase": phase_seed,
		"active_mode": str(prof["default_mode"]),
	}
	if not register:
		return bset
	var b_list: Array = rig["buildings"]
	b_list.append(bset)
	rig["total_fixtures"] = int(rig["total_fixtures"]) + art_lights.size()
	rig["total_portals"] = int(rig["total_portals"]) + portal_lights.size()
	return bset


## a lazy rig's buildings a tick must visit (perf, 2026-12-14: walking every building of Erehwon at the 4 Hz tick was 2 ms
## of the main thread): those in the 3 x 3 grid cells round the eye, the cells as wide as the reach where a built building
## is freed (fade_m x 1.6) plus the widest building, and those built now; in the rig's order. A building outside both did
## nothing in the walk over all (not built, its light faded out). rig["walk_all"] = true walks them all (the A/B)
static func _lazy_near(rig: Dictionary, b_all: Array, cam_pos: Vector3, fade_m: float) -> Array:
	var rmax := 0.0
	if int(rig.get("_bgrid_n", -1)) != b_all.size() or float(rig.get("_bgrid_fade", -1.0)) != fade_m:
		for b0 in b_all:
			rmax = maxf(rmax, float((b0 as Dictionary)["radius"]))
		var cell := fade_m * 1.6 + rmax + 1.0
		var grid := {}
		for i in b_all.size():
			var c0: Vector3 = (b_all[i] as Dictionary)["center_world"]
			(b_all[i] as Dictionary)["_bi"] = i
			(grid.get_or_add(Vector2i(floori(c0.x / cell), floori(c0.z / cell)), []) as Array).append(i)
		rig["_bgrid"] = grid
		rig["_bgrid_n"] = b_all.size()
		rig["_bgrid_fade"] = fade_m
		rig["_bgrid_cell"] = cell
		var built0: Array = []
		for i2 in b_all.size():
			var h0: Variant = (b_all[i2] as Dictionary).get("holder", null)
			if h0 != null and is_instance_valid(h0):
				built0.append(i2)
		rig["_bbuilt"] = built0
	var cellm := float(rig["_bgrid_cell"])
	var G: Dictionary = rig["_bgrid"]
	var pick := {}
	for i3: int in (rig["_bbuilt"] as Array):
		pick[i3] = true
	var cx := floori(cam_pos.x / cellm)
	var cz := floori(cam_pos.z / cellm)
	for gx in range(cx - 1, cx + 2):
		for gz in range(cz - 1, cz + 2):
			for i4: int in (G.get(Vector2i(gx, gz), []) as Array):
				pick[i4] = true
	var idx: Array = pick.keys()
	idx.sort()
	var out: Array = []
	for i5: int in idx:
		out.append(b_all[i5])
	# the built list for the next tick is taken after this one (materialized and freed below): update_rig calls back
	rig["_bnext"] = idx
	return out


## after a tick: the lazy rig's buildings built now (of those it visited; none else can be)
static func _lazy_note_built(rig: Dictionary, b_all: Array) -> void:
	if not rig.has("_bnext"):
		return
	var built: Array = []
	for i: int in (rig["_bnext"] as Array):
		var h: Variant = (b_all[i] as Dictionary).get("holder", null)
		if h != null and is_instance_valid(h):
			built.append(i)
	rig["_bbuilt"] = built
	rig.erase("_bnext")


## `budget_ms` (>= 0): a lazy rig's buildings are lit until it is spent (one at least a call), rig["_waiting"] those left dark for
## the next call: a city's first tick lit every building round the eye in one frame
static func update_rig(rig: Dictionary, cam_pos: Vector3, sun_alt_rad: float, override_mode := MODE_AUTO, time_sec := 0.0, budget_ms := -1.0) -> Dictionary:
	if rig.is_empty():
		return {"active_buildings": 0, "active_artificial_lights": 0, "active_portal_lights": 0, "active_probes": 0, "day_factor": 1.0, "night_factor": 0.0}

	var sin_alt := sin(sun_alt_rad)
	var day_factor := _smoothstep(-0.06, 0.24, sin_alt)
	var night_factor := 1.0 - _smoothstep(-0.08, 0.28, sin_alt)

	rig["mode"] = override_mode
	rig["sun_alt"] = sun_alt_rad

	var t_m0 := Time.get_ticks_usec()
	var indoor_mats: Array = rig.get("indoor_mats", [])
	var amb_scale := 0.35 + 0.85 * night_factor if override_mode != MODE_OFF else 0.0
	for m in indoor_mats:
		if m is ShaderMaterial:
			var sm := m as ShaderMaterial
			sm.set_shader_parameter("sun_day_factor", day_factor)
			sm.set_shader_parameter("lamp_amb_scale", amb_scale)

	var t_m1 := Time.get_ticks_usec()
	var n_mat := 0
	var us_mat := 0
	var waiting := 0
	var active_buildings := 0
	var active_art := 0
	var active_port := 0
	var lazy := bool(rig.get("lazy", false))
	var full_m := float(rig.get("full_m", FULL_DIST_M))
	var fade_m := float(rig.get("fade_m", FADE_DIST_M))
	var probe_candidates: Array = []
	var probe_max_d := float(rig.get("probe_dist_m", 42.0))
	var max_probes := int(rig.get("max_active_probes", 12))
	var probes_on := bool(rig.get("interior_probes", true)) and override_mode != MODE_OFF

	var b_list: Array = rig.get("buildings", [])
	if lazy and not bool(rig.get("walk_all", false)):
		b_list = _lazy_near(rig, b_list, cam_pos, fade_m)
	# the loop's parts timed (--light-prof prints them, multikit_city.gd)
	var pf := {"head": 0, "mats": 0, "art": 0, "portal": 0}
	var pt := Time.get_ticks_usec()
	for b in b_list:
		var pb0 := Time.get_ticks_usec()
		var bset: Dictionary = b
		var c_world: Vector3 = bset["center_world"]
		var rad := float(bset["radius"])
		var edge_dist := maxf(0.0, cam_pos.distance_to(c_world) - rad)
		var dist_gain := 1.0 - _smoothstep(full_m, fade_m, edge_dist)
		var holder: Node3D = bset.get("holder", null)
		if lazy:
			var built := holder != null and is_instance_valid(holder)
			if not built and dist_gain > 0.002:
				if budget_ms >= 0.0 and n_mat > 0 and us_mat > int(budget_ms * 1000.0):
					waiting += 1
					continue
				n_mat += 1
				var t_mat := Time.get_ticks_usec()
				_materialize(rig, bset)
				us_mat += Time.get_ticks_usec() - t_mat
				holder = bset.get("holder", null)
			elif built and edge_dist > fade_m * 1.6:
				_dematerialize(bset)
				continue
		if holder == null or not is_instance_valid(holder):
			continue

		var eff_mode := resolve_mode(str(bset["kit_id"]), override_mode)
		bset["active_mode"] = eff_mode

		var iprobe: ReflectionProbe = bset.get("interior_probe", null)
		if dist_gain <= 0.002 or eff_mode == MODE_OFF:
			holder.visible = false
			if iprobe != null and is_instance_valid(iprobe):
				iprobe.visible = false
			continue

		if not holder.visible:
			holder.visible = true
		active_buildings += 1
		if iprobe != null and is_instance_valid(iprobe):
			if probes_on and edge_dist <= probe_max_d:
				probe_candidates.append([edge_dist, iprobe, day_factor, night_factor])
			else:
				iprobe.visible = false

		var pb1 := Time.get_ticks_usec()
		pf["head"] += pb1 - pb0
		var prof: Dictionary = bset["profile"]
		var is_elec := (eff_mode == MODE_ELECTRIFIED)
		var col: Color = prof["elec_color"] if is_elec else prof["trad_color"]
		var base_e := float(prof["elec_energy"]) if is_elec else float(prof["trad_energy"])
		var atten := float(prof["elec_atten"]) if is_elec else float(prof["trad_atten"])
		var r_mul := float(prof["elec_range_mul"]) if is_elec else float(prof["trad_range_mul"])

		var breath := 1.0
		if not is_elec:
			var ph := float(bset["phase"])
			breath = 1.0 + 0.055 * sin(time_sec * 3.1 + ph) + 0.03 * sin(time_sec * 7.3 + ph * 1.7)

		# Enclosed interiors keep warm/electric fixtures softly active by day (0.32..0.40) and ramp to 1.0 at dusk/night
		var enclosed := bool(bset["enclosed"])
		var day_floor := (0.38 if is_elec else 0.30) if enclosed else 0.04
		var time_gain := lerpf(day_floor, 1.0, night_factor)
		var total_gain := dist_gain * time_gain * breath

		# (a value is set only when it changes: each set is a call to the rendering server)
		for eh in (bset["elec_housings"] as Array):
			if (eh as Node3D).visible != is_elec:
				(eh as Node3D).visible = is_elec
		for th in (bset["trad_housings"] as Array):
			if (th as Node3D).visible == is_elec:
				(th as Node3D).visible = not is_elec

		var bulb_mat: StandardMaterial3D = bset["bulb_mat"]
		var glow := clampf(0.45 + 0.85 * time_gain * breath, 0.25, 1.6)
		var bulb_c := Color(minf(1.0, col.r * glow), minf(1.0, col.g * glow), minf(1.0, col.b * glow), 1.0)
		if bulb_mat.albedo_color != bulb_c:
			bulb_mat.albedo_color = bulb_c
		var halo_mat: StandardMaterial3D = bset["halo_mat"]
		var halo_c := Color(col.r, col.g, col.b, clampf(0.08 + 0.22 * total_gain, 0.0, 0.32))
		if halo_mat.albedo_color != halo_c:
			halo_mat.albedo_color = halo_c

		var pb2 := Time.get_ticks_usec()
		pf["mats"] += pb2 - pb1
		var art_lights: Array = bset["artificial_lights"]
		for l in art_lights:
			var omni := l as OmniLight3D
			var amp := float(omni.get_meta("base_amp", 1.0))
			var brng := float(omni.get_meta("base_range", 7.5))
			var is_int := bool(omni.get_meta("interior", true))
			if omni.has_meta("elec_y") and omni.has_meta("trad_y"):
				var py := float(omni.get_meta("elec_y")) if is_elec else float(omni.get_meta("trad_y"))
				if omni.position.y != py:
					omni.position.y = py
			var local_time_gain := time_gain if is_int else (night_factor * dist_gain * breath)
			if omni.light_color != col:
				omni.light_color = col
			if omni.omni_attenuation != atten:
				omni.omni_attenuation = atten
			if omni.omni_range != brng * r_mul:
				omni.omni_range = brng * r_mul
			var en := base_e * amp * (total_gain if is_int else local_time_gain)
			if omni.light_energy != en:
				omni.light_energy = en
			var on := omni.light_energy > 0.005
			if omni.visible != on:
				omni.visible = on
			if omni.visible:
				active_art += 1

		# the door spill (INDOOR LAYERS): the lamps' colour, at night only
		var spill_e := base_e * 0.75 * dist_gain * night_factor * breath
		for sl_v in (bset.get("spill_lights", []) as Array):
			var sl := sl_v as SpotLight3D
			if sl.light_color != col:
				sl.light_color = col
			if sl.light_energy != spill_e:
				sl.light_energy = spill_e
			if sl.visible != (spill_e > 0.005):
				sl.visible = spill_e > 0.005

		var pb3 := Time.get_ticks_usec()
		pf["art"] += pb3 - pb2
		var portal_gain := dist_gain * day_factor * 0.58
		var p_lights: Array = bset["portal_lights"]
		for pl_v in p_lights:
			var pl := pl_v as Light3D
			if pl == null:
				continue
			var pe := portal_gain * 3.8 if pl is AreaLight3D else portal_gain
			if pl.light_energy != pe:
				pl.light_energy = pe
			if pl.visible != (portal_gain > 0.01):
				pl.visible = portal_gain > 0.01
			if pl.visible:
				active_port += 1
		pf["portal"] += Time.get_ticks_usec() - pb3

	var t_m2 := Time.get_ticks_usec()
	rig["_pf"] = pf
	rig["_waiting"] = waiting
	if lazy:
		_lazy_note_built(rig, rig.get("buildings", []))
	var active_probes := 0
	if not probe_candidates.is_empty():
		probe_candidates.sort_custom(func(a: Array, b2: Array) -> bool: return float(a[0]) < float(b2[0]))
		for pci in probe_candidates.size():
			var pentry: Array = probe_candidates[pci]
			var prb: ReflectionProbe = pentry[1]
			if pci < max_probes:
				prb.visible = true
				prb.ambient_color_energy = lerpf(0.24, 0.44, float(pentry[2]))
				active_probes += 1
			else:
				prb.visible = false

	return {
		"active_buildings": active_buildings,
		"us_mats": t_m1 - t_m0, "us_buildings": t_m2 - t_m1, "materialized": n_mat, "visited": b_list.size(), "indoor_mats": indoor_mats.size(),
		"active_artificial_lights": active_art,
		"active_portal_lights": active_port,
		"active_probes": active_probes,
		"day_factor": day_factor,
		"night_factor": night_factor,
	}
