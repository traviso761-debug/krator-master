extends RefCounted
## ZONE I: knoll_ghat — WEAVERS' KNOLL OVERLOOK, TOWN GHAT PIER (BERTH A), BELL TOWER & PUNT FERRY!
## Also constructs the continuous shallow Lake Erehwon turquoise bay (y = 0.0 m), sculpted silt bed
## (y = -2.20 m) with submerged ancient stone pier footings & gliding koi, shoreline totora reed-beds,
## marsh willows, distant lakeside hills, and the articulated Berth A Mooring Gate!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func _make_gate(z: Node3D, name_s: String, pos: Vector3, yaw: float, lmask: int) -> AnimatableBody3D:
	var ab := AnimatableBody3D.new()
	ab.name = name_s
	ab.position = pos
	ab.rotation.y = yaw
	ab.sync_to_physics = false
	z.add_child(ab)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = Vector3(3.10, 1.40, 0.36)
	cs.shape = bs; cs.position = Vector3(0.0, 0.70, 0.0)
	ab.add_child(cs)
	var m_cedar := StandardMaterial3D.new(); m_cedar.albedo_color = Color(0.50, 0.30, 0.16); m_cedar.roughness = 0.74
	var m_rope := StandardMaterial3D.new(); m_rope.albedo_color = Color(0.16, 0.30, 0.62); m_rope.roughness = 0.80
	for ry: float in [0.46, 0.88]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(2.90, 0.10, 0.12)
		mi.mesh = bm; mi.material_override = m_cedar if ry > 0.7 else m_rope
		mi.position = Vector3(0.0, ry, 0.0); mi.layers = lmask; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		ab.add_child(mi)
	return ab


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y
	var ky := SrPlan.KNOLL_Y

	# ---- 1. Continuous Shallow Lake Erehwon Lagoon Water, Split Silt Bed, Deep Section Poché & Submerged Ancient Footings!
	# Silt bed (y = -2.90..-2.20 m) AND deep architectural section poché bedrock (y = -18.0..-2.92 m)
	# BOTH cleanly split into 4 quadrants at x = 0.0 AND z = 11.70 -> airtight solid earth in Shots 19 & 20 (ZERO stray seam pin!)
	for qx: Array in [[-42.0, 84.0], [42.0, 84.0]]:
		for qz: Array in [[-26.65, 76.70], [38.35, 53.30]]:
			k.call("bx", "sr.silt",  Vector3(float(qx[0]), -2.55, float(qz[0])), Vector3(float(qx[1]),  0.70, float(qz[1])), false)
			k.call("bx", "sr.poche", Vector3(float(qx[0]), -10.46, float(qz[0])), Vector3(float(qx[1]), 15.08, float(qz[1])), false)
	# Submerged pre-Cataclysm mossy stone footings, kept out on the lagoon floor clear of every berth, so that no section
	# reads the floating shrine as standing on them.
	for fp: Vector3 in [Vector3(-16.5, -1.90, 16.0), Vector3(17.0, -1.92, 15.0), Vector3(-15.0, -1.90, -16.0)]:
		k.call("bx", "sr.stone.anc", fp, Vector3(1.85, 0.50, 1.85), false)
	# Swimming golden & pearl lotus_koi_carp across the shallow turquoise lagoon!
	for koi_d: Array in [
		[Vector3(-4.2, -0.32, 18.0), 0.6, true],  [Vector3(3.8, -0.28, 19.5), -0.9, false],
		[Vector3(-12.5, -0.30, 12.0), 1.4, true], [Vector3(13.0, -0.32, 10.0), -1.8, true],
		[Vector3(-16.0, -0.28, -5.0), 0.3, false],[Vector3(15.0, -0.30, -8.0), 2.1, true],
		[Vector3(-1.8, -0.35, 11.6), 0.4, true],  [Vector3(1.2, -0.32, 12.1), -2.4, false],
		[Vector3(0.4, -0.34, 11.2), 1.8, true],   [Vector3(-0.8, -0.30, 12.4), -0.7, true],
	]:
		Parts.koi_fish(k, koi_d[0] as Vector3, float(koi_d[1]), bool(koi_d[2]))

	# Shimmering Lake Erehwon water surface (y = 0.0 m) using dynamic hull-cutout organic ripple shader:
	# Discards inside the moving vessel's watertight bilge cavity; 3-octave hash value-noise ripples (ZERO zebra stripes!)
	var w_sh := Shader.new()
	w_sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform mat4 vessel_inv = mat4(1.0);
uniform float time_s = 0.0;
varying vec3 wpos;
float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 lp = (vessel_inv * vec4(wpos, 1.0)).xyz;
	if (lp.x > -5.75 && lp.x < 7.45 && lp.z > -6.15 && lp.z < 9.15) {
		discard;
	}
	vec2 uv = wpos.xz;
	float n1 = vnoise(uv * 0.22 + vec2(time_s * 0.18, -time_s * 0.14));
	float n2 = vnoise(uv * 0.58 + vec2(-time_s * 0.24, time_s * 0.20));
	float n3 = vnoise(uv * 1.45 + vec2(time_s * 0.35, time_s * 0.28));
	float rip = n1 * 0.50 + n2 * 0.32 + n3 * 0.18;
	float r = length(uv);
	float shallow = clamp(1.0 - smoothstep(14.0, 48.0, r), 0.0, 1.0);
	vec3 deep_c = vec3(0.03, 0.21, 0.30);
	vec3 shal_c = vec3(0.06, 0.38, 0.45);
	vec3 col = mix(deep_c, shal_c, shallow);
	col += vec3(0.03, 0.07, 0.07) * (rip - 0.5);
	ALBEDO = col;
	ROUGHNESS = 0.12 + 0.08 * n2;
	METALLIC = 0.20;
	SPECULAR = 0.78;
	NORMAL_MAP = vec3(0.5 + (n2 - 0.5) * 0.16, 0.5 + (n3 - 0.5) * 0.16, 1.0);
}
"""
	var wmat := ShaderMaterial.new()
	wmat.shader = w_sh
	var wmi := MeshInstance3D.new()
	wmi.name = "LagoonWater"
	var wpm := PlaneMesh.new()
	wpm.size = Vector2(360.0, 360.0)
	wpm.subdivide_width = 4
	wpm.subdivide_depth = 4
	wmi.mesh = wpm
	wmi.material_override = wmat
	wmi.position = Vector3(0.0, 0.0, 0.0)
	wmi.layers = lmask
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(wmi)
	z.set_meta("lagoon_water_mat", wmat)

	# ---- 2. Exterior Scenery Node (grounded lakeside hills & distant marsh headlands anchored BELOW y=0!)
	var sc_node := Node3D.new()
	sc_node.name = "ExteriorScenery"
	z.add_child(sc_node)
	z.set_meta("exterior_scenery", sc_node)
	var m_hill := StandardMaterial3D.new(); m_hill.albedo_color = Color(0.24, 0.38, 0.30); m_hill.roughness = 0.92
	var m_mid  := StandardMaterial3D.new(); m_mid.albedo_color = Color(0.32, 0.45, 0.44); m_mid.roughness = 0.94
	var m_far  := StandardMaterial3D.new(); m_far.albedo_color = Color(0.42, 0.53, 0.62); m_far.roughness = 0.96
	var m_dome := StandardMaterial3D.new(); m_dome.albedo_color = Color(0.92, 0.74, 0.30); m_dome.metallic = 0.78; m_dome.roughness = 0.28
	# Grounded tapered hillside cones & broad marsh ridges (strictly >= 15 m outside bay [-58,+58]x[-54,+54]!)
	for hd: Array in [
		[Vector3(-134.0, -2.5, -114.0), 60.0, 14.0, 15.0, m_hill],
		[Vector3( -52.0, -2.5, -146.0), 68.0, 18.0, 18.0, m_mid],
		[Vector3(  38.0, -2.5, -154.0), 72.0, 22.0, 16.0, m_far],
		[Vector3( 134.0, -2.5, -124.0), 60.0, 16.0, 14.0, m_hill],
		[Vector3( 158.0, -2.5,  -15.0), 72.0, 20.0, 20.0, m_far],
		[Vector3(-156.0, -2.5,    8.0), 68.0, 16.0, 16.0, m_hill],
		[Vector3(   0.0, -2.5,  195.0), 84.0, 22.0, 20.0, m_hill],
		[Vector3(-134.0, -2.5,  122.0), 60.0, 15.0, 14.0, m_mid],
		[Vector3( 134.0, -2.5,  122.0), 60.0, 16.0, 14.0, m_mid],
	]:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.bottom_radius = float(hd[1])
		cm.top_radius = float(hd[2])
		cm.height = float(hd[3])
		cm.radial_segments = 20
		cm.cap_bottom = false
		mi.mesh = cm; mi.material_override = hd[4] as Material
		var pos_h: Vector3 = hd[0] as Vector3
		mi.position = Vector3(pos_h.x, pos_h.y + float(hd[3]) * 0.5, pos_h.z)
		mi.layers = lmask; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		sc_node.add_child(mi)
	# Faint golden glint of distant Erehwon Pleasure-Dome horizon far to the East (+X)!
	var ed := MeshInstance3D.new()
	var es := SphereMesh.new(); es.radius = 5.5; es.height = 8.5
	ed.mesh = es; ed.material_override = m_dome; ed.position = Vector3(172.0, 3.0, -18.0)
	ed.layers = lmask; ed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc_node.add_child(ed)

	# ---- 3. Weavers' Knoll Panoramic Overlook (+4.50 m, X in [-18, +18], Z in [44, 53])
	# Split cleanly at x = 0.0 for airtight N-S longitudinal section cut with dark poché core grounded into silt bed!
	k.call("bx", "sr.stone.ghat", Vector3(-9.0, ky - 0.16, 48.5), Vector3(18.0, 0.32, 9.0), true)
	k.call("bx", "sr.stone.ghat", Vector3( 9.0, ky - 0.16, 48.5), Vector3(18.0, 0.32, 9.0), true)
	# Solid earth & wet-stone bluff foundation extending cleanly down to y = -2.40 m into lakebed (ZERO floating foundation!)
	k.call("bx", "sr.turf",      Vector3(-9.0, 0.88, 48.5), Vector3(18.2, 6.56, 9.2), false)
	k.call("bx", "sr.turf",      Vector3( 9.0, 0.88, 48.5), Vector3(18.2, 6.56, 9.2), false)
	k.call("bx", "sr.stone.wet", Vector3(-9.0, 0.89, 43.9), Vector3(18.0, 6.50, 0.55), true)
	k.call("bx", "sr.stone.wet", Vector3( 9.0, 0.89, 43.9), Vector3(18.0, 6.50, 0.55), true)
	k.call("bx", "sr.poche",     Vector3(-0.08, 0.89, 48.5), Vector3(0.12, 6.46, 8.80), false)
	# Knoll reed-pergola timber columns, eaves, benches & sleek open nautical guardrails!
	for kx: float in [-16.8, -11.2, -5.2, 5.2, 11.2, 16.8]:
		k.call("cyl", "sr.cedar", Vector3(kx, ky + 1.85, 52.0), 0.16, 3.70, 10, true)
		k.call("cyl", "sr.cedar", Vector3(kx, ky + 1.85, 45.2), 0.14, 3.70, 10, true)
	k.call("bx", "sr.cedar.carv", Vector3(-11.0, ky + 3.65, 48.6), Vector3(13.2, 0.24, 7.6), false)
	k.call("bx", "sr.reed.thatch", Vector3(-11.0, ky + 3.92, 48.6), Vector3(13.8, 0.24, 8.2), false)
	k.call("bx", "sr.cedar.carv", Vector3( 11.0, ky + 3.65, 48.6), Vector3(13.2, 0.24, 7.6), false)
	k.call("bx", "sr.reed.thatch", Vector3( 11.0, ky + 3.92, 48.6), Vector3(13.8, 0.24, 8.2), false)
	# Knoll overlook sleek cedar post-and-rail guardrails (leaving x in [-3.4, +3.4] open to stair!)
	k.call("pier_rail", Vector3(-17.8, ky, 44.2), Vector3(-3.4, ky, 44.2), 1.06)
	k.call("pier_rail", Vector3(  3.4, ky, 44.2), Vector3(17.8, ky, 44.2), 1.06)
	k.call("pier_rail", Vector3(-17.8, ky, 52.8), Vector3(17.8, ky, 52.8), 1.06)
	k.call("pier_rail", Vector3(-17.8, ky, 44.2), Vector3(-17.8, ky, 52.8), 1.06)
	k.call("pier_rail", Vector3( 17.8, ky, 44.2), Vector3( 17.8, ky, 52.8), 1.06)
	# Knoll carved cedar overlook benches (aligned cleanly with knoll_1..4 seats in sr_sim_plan.gd!)
	for bx_c: float in [-7.65, 7.65]:
		k.call("bx", "sr.cedar", Vector3(bx_c, ky + 0.26, 47.95), Vector3(3.6, 0.52, 0.56), true)
		k.call("bx", "sr.cedar.carv", Vector3(bx_c, ky + 0.68, 48.20), Vector3(3.6, 0.42, 0.12), true)
	# Fluttering indigo & saffron woven banners framing the overlook (widened to x=±5.8 for clean Shot 01 framing!)
	for bnx: float in [-5.8, 5.8]:
		k.call("cyl", "sr.cedar", Vector3(bnx, ky + 2.95, 44.4), 0.09, 5.90, 10, true)
		k.call("bx", "sr.curt.ind" if bnx < 0.0 else "sr.curt.ochre", Vector3(bnx, ky + 4.45, 44.15), Vector3(0.95, 2.25, 0.06), false)
		k.call("bx", "sr.gilt", Vector3(bnx, ky + 5.95, 44.4), Vector3(0.24, 0.24, 0.24), false)

	# ---- 4. Stepped Ghat Ascent Stair (24 risers @ 15.0 cm from y=+0.90 at z=35.4 up to y=+4.50 at z=42.6!)
	# Lower & upper stair court landings strictly inside x in [-3.18, +3.18] (0 coplanar with cheek walls!)
	k.call("bx", "sr.stone.ghat", Vector3(-1.59, py - 0.18, 35.0), Vector3(3.18, 0.36, 2.0), true)
	k.call("bx", "sr.stone.ghat", Vector3( 1.59, py - 0.18, 35.0), Vector3(3.18, 0.36, 2.0), true)
	k.call("bx", "sr.stone.ghat", Vector3(-1.59, ky - 0.18, 43.3), Vector3(3.18, 0.36, 1.8), true)
	k.call("bx", "sr.stone.ghat", Vector3( 1.59, ky - 0.18, 43.3), Vector3(3.18, 0.36, 1.8), true)
	k.call("stair_flight", "sr.stone.ghat", Vector3(0.0, py, 35.4), Vector3(0.0, ky, 42.6), 6.2, 24)
	# Solid masonry cheek terraces grounded down to -2.36 m, dressed with dry-knoll ornamental marigold shrubs & INNER handrails!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sr.stone.wet",  Vector3(sx * 5.6, 0.89, 39.04), Vector3(4.8, 6.50, 9.84), true)
		k.call("bx", "sr.stone.ghat", Vector3(sx * 5.6, 4.26, 39.04), Vector3(4.92, 0.16, 9.92), false)
		k.call("bx", "sr.turf",       Vector3(sx * 5.8, 4.38, 39.04), Vector3(3.6, 0.14, 8.6), false)
		Parts.knoll_shrub(k, Vector3(sx * 5.6, 4.44, 36.2), 1.05, 90 if sx < 0.0 else 91)
		Parts.knoll_shrub(k, Vector3(sx * 5.6, 4.44, 41.2), 1.15, 92 if sx < 0.0 else 93)
		# Handrails mounted cleanly on the INNER stair faces (x = ±2.90) with vertical newel posts (ZERO parapet clipping!)
		k.call("rod", "sr.cedar.carv", Vector3(sx * 2.90, py + 0.90, 35.4), Vector3(sx * 2.90, ky + 0.90, 42.6), 0.068, 0.068, 8, true)
		k.call("rod", "sr.lash.ind",   Vector3(sx * 2.90, py + 0.50, 35.4), Vector3(sx * 2.90, ky + 0.50, 42.6), 0.032, 0.032, 6, true)
		for ni in 4:
			var tu := float(ni) / 3.0
			var pz_n := lerpf(35.4, 42.6, tu)
			var py_n := lerpf(py, ky, tu)
			k.call("cyl", "sr.cedar", Vector3(sx * 2.90, py_n + 0.45, pz_n), 0.065, 0.92, 8, false)
		k.call("bx", "sr.turf",      Vector3(sx * 14.0, 0.97, 39.0), Vector3(12.0, 6.70, 10.0), true)
		Parts.marsh_willow(k, Vector3(sx * 13.0, 4.35, 39.2), 1.15)
	# Section poché core under the stair grounded down into the lakebed (y = -2.36..+0.72 -> NEVER pokes through stairs!)
	k.call("bx", "sr.poche", Vector3(-0.08, -0.82, 39.0), Vector3(0.12, 3.08, 9.40), false)

	# ---- 5. Berth A — Town Ghat Pier (+0.90 m, X in [-14, +16], Z in [26, 34]) & Channel Bell Tower!
	# Split cleanly at x = 0.0 for airtight N-S section cut!
	k.call("bx", "sr.timber", Vector3(-7.0, py - 0.14, 30.0), Vector3(14.0, 0.28, 8.0), true)
	k.call("bx", "sr.timber", Vector3( 8.0, py - 0.14, 30.0), Vector3(16.0, 0.28, 8.0), true)
	# Wet-stone seawall curb & submerged cedar stilt pilings supporting Berth A Pier down into silt bed (-2.35 m)!
	for px: float in [-13.2, -8.4, -3.6, 3.6, 8.4, 13.2, 15.6]:
		for pz: float in [26.4, 30.0, 33.4]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.22, 3.04, 8, false)
	# Open nautical post-and-rail cedar balustrades along Berth A water edge (leaving exact 3.2 m docking bay!)
	k.call("pier_rail", Vector3(-14.0, py, 26.15), Vector3(-1.6, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(  1.6, py, 26.15), Vector3(16.0, py, 26.15), 1.02)
	# Twin carved mooring bollards flanking Berth A docking apron + live articulated Berth A Mooring Gate!
	for bx_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bx_m, py + 0.58, 26.25), 0.22, 1.16, 12, true)
		k.call("cyl", "sr.rope",        Vector3(bx_m, py + 0.72, 26.25), 0.25, 0.28, 12, false)
	var gate_a := _make_gate(z, "BerthGate_A", Vector3(0.0, py, 26.20), 0.0, lmask)
	z.set_meta("berth_gate_A", gate_a)

	# Carved-Timber Channel-Signalling Bell Tower on Berth A east wing (x = 12.2, z = 31.8) — seated roof cap!
	for sx: float in [-1.45, 1.45]:
		for sz: float in [-1.45, 1.45]:
			k.call("cyl", "sr.cedar", Vector3(12.2 + sx, py + 3.40, 31.8 + sz), 0.16, 6.80, 10, true)
	k.call("bx", "sr.cedar.carv", Vector3(12.2, py + 6.75, 31.8), Vector3(3.6, 0.28, 3.6), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(12.2, py + 6.88, 31.8), 4.6, 4.6, 1.48, true)
	# Seated lacquered-teal ridge saddle & gilt spire finial hugging the thatch peak (ZERO floating cap!)
	k.call("bx", "sr.lacq.teal",  Vector3(12.2, py + 8.32, 31.8), Vector3(4.5, 0.24, 0.64), false)
	k.call("cyl", "sr.gilt",      Vector3(12.2, py + 8.95, 31.8), 0.10, 1.15, 10, false)
	# Stacked woven mat export bales & 1-Ring Indigo Channel Buoy (offset clear of bow corner!) + Berth A Bell!
	Parts.reed_truss_bundle(k, Vector3(-9.5, py + 0.34, 31.8), 0.08, 2.4, 0.32)
	Parts.reed_truss_bundle(k, Vector3(-9.5, py + 0.88, 31.8), -0.05, 2.3, 0.30)
	var bell_a := Parts.berth_bell_stand(k, z, Vector3(3.6, py, 27.2), 0.0, 1, lmask)
	Parts.channel_buoy(k, z, Vector3(-5.8, 0.0, 22.8), 1, lmask)

	# ---- 6. Boatman's Punt Ferry Dock (+0.90 m, X in [-28, -14], Z in [26, 34]) with Open Boarding Landing!
	k.call("bx", "sr.timber", Vector3(-21.0, py - 0.14, 30.0), Vector3(14.0, 0.28, 8.0), true)
	for px: float in [-27.2, -22.4, -17.6]:
		for pz: float in [26.4, 33.4]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.20, 3.04, 8, false)
	# Split Punt Dock lagoon-edge railing to leave a clean 2.8 m passenger boarding gap (x in [-21.6, -18.8])!
	k.call("pier_rail", Vector3(-27.8, py, 26.15), Vector3(-21.6, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(-18.8, py, 26.15), Vector3(-14.2, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(-27.8, py, 33.85), Vector3(-14.2, py, 33.85), 1.02)
	# Twin boarding bollards, low cedar embarkation step & draped indigo ferry chain (invisible collider -> leaks=0!)
	for bxp: float in [-21.6, -18.8]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bxp, py + 0.56, 26.18), 0.18, 1.12, 10, true)
		k.call("cyl", "sr.rope",        Vector3(bxp, py + 0.70, 26.18), 0.21, 0.24, 10, false)
	k.call("bx", "sr.cedar", Vector3(-20.2, py - 0.36, 25.55), Vector3(2.4, 0.20, 0.90), false)
	k.call("tube", "sr.lash.ind", PackedVector3Array([Vector3(-21.55, py + 0.76, 26.18), Vector3(-20.2, py + 0.48, 26.18), Vector3(-18.85, py + 0.76, 26.18)]), 0.035, 8, true)
	k.k.call("sol_box", -21.65, py, 26.02, -18.75, py + 1.06, 26.30)
	# Iconic moored Reed-Canopied Lotus-Punt Ferry (jj_kulam_lotus_punt) floating cleanly off the boarding step (ZERO dock clipping!)
	var punt := Parts.lotus_punt_ferry(k, z, Vector3(-20.2, 0.0, 21.3), 0.34, lmask)
	z.set_meta("punt_ferry", punt)

	# ---- 7. Lush Shoreline Totora Reed-Beds framing all four bay corners (ZERO bare rectangular water corners!)
	var reed_spots := [
		Vector3(-23.5, -0.2, 23.8), Vector3(-24.2, -0.2, 16.5), Vector3(-24.0, -0.2, 11.2),
		Vector3( 23.8, -0.2, 23.5), Vector3( 24.2, -0.2, 15.8), Vector3( 23.8, -0.2, 10.5),
		Vector3(-24.0, -0.2, -11.5),Vector3(-24.2, -0.2, -18.5),Vector3(-22.5, -0.2, -23.8),
		Vector3( 24.0, -0.2, -11.5),Vector3( 24.2, -0.2, -18.5),Vector3( 22.8, -0.2, -23.8),
		Vector3(-12.5, -0.2, 24.2), Vector3( 12.8, -0.2, 24.2), Vector3(-13.5, -0.2, -24.2), Vector3(13.5, -0.2, -24.2),
	]
	for ri in reed_spots.size():
		Parts.reed_clump(k, reed_spots[ri], 1.15, ri + 1, 10)
	Parts.lotus_cluster(k, Vector3(-15.0, 0.0, 22.0), 5, 2.2, 1)
	Parts.lotus_cluster(k, Vector3( 15.5, 0.0, 21.5), 5, 2.2, 2)

	# ---- 8. Zone I Lighting (3 warm beeswax pier & knoll lanterns — moved off center axis for clean vistas!)
	Parts.hanging_wax_lantern(k, z, Vector3( 3.6, py + 3.0, 27.6), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-18.5, py + 3.0, 27.6), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-5.2, ky + 3.1, 45.2), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3( 5.2, ky + 3.1, 45.2), false, lmask)
	var l1: OmniLight3D = z.call("lamp", Vector3( 2.8, py + 3.4, 28.0), Color(1.0, 0.78, 0.42), 2.4, 22.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-18.5, py + 3.4, 28.0), Color(1.0, 0.76, 0.40), 2.0, 20.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3( 0.0, ky + 3.6, 46.0), Color(1.0, 0.80, 0.46), 2.2, 24.0, false)
	z.call("lights_too", l1, ["shrine_mudhif_nave", "shrine_rudder_deck", "rill_mouth_berths"])
	z.call("lights_too", l2, ["mat_weaving_sheds"])

	# ---- 9. Interactive Prompts ([E] & [Alt])
	z.call("u", "weavers_knoll", Vector3(0.0, ky + 1.2, 45.0), "Survey the Sinuous Rills Bay from Weavers' Knoll", func() -> void:
		host.call("note", "weavers_knoll")
	, "look", {"reach": 4.2})
	z.call("u", "berth_bell_a", Vector3(3.6, py + 1.6, 27.2), "Ring the Town Ghat Reed-Ring Bell", func() -> void:
		host.call("action_ring_berth_bell", "A")
	, "use", {"shapes": [bell_a]})
	z.call("u", "punt_ferry", Vector3(-20.2, py + 1.0, 26.8), "Board the Poling Lotus-Punt Ferry", func() -> void:
		host.call("action_board_punt_ferry")
	, "use", {"reach": 4.5, "shapes": [punt]})
