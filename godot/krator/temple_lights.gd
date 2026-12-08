class_name KratorTempleLights
extends RefCounted
## A temple's lights in Godot, from its records (kits/xanadu/extra/88wd-xt-temple-lights.js, XTEMPLE.lights; exported by
## kits/xanadu/tools/godot_chapels.py). One rig a building: every lamp, wheel, wall of lamps, shaft and beacon the record
## names becomes an OmniLight3D (or a SpotLight3D where it has an aim), and every flame the hall's drawing shows a glowing
## point with a halo. Nothing is lit here that the record does not name.
##
##   build(parent, lights, xform, opts) -> rig     lights: {hall, flames, outside}; opts: {floor_y, bounds: AABB (local),
##                                                 indoor_layer, bounce: false}
##   update(rig, sun_alt_rad, hour, t, cam_pos) -> {active, lamps, day, night, noon, gain}
##
## When a light burns ("when"): always (a lamp), day (daylight let in: its strength follows the sun's height), noon (the
## Flashing Eye's flash, an hour either side of noon), night (porch lamps, a crown's lantern, the beacon and its sweep).
## Indoor lights shine on the indoor layer only (KratorKitLighting.INDOOR_LAYER), so a lamp without a shadow does not light
## the street through a wall; the sun and the outside lamps keep to layer 1. A building's lights switch as one by the
## camera's distance to its footprint (full to FULL_DIST_M, gone at FADE_DIST_M), never lamp by lamp. A record's "bounce"
## (a room's light off its own walls) is skipped by default: the interior shader's room ambience stands for it here.

const INDOOR_LAYER := 2
const FULL_DIST_M := 130.0
const FADE_DIST_M := 175.0

## a record's power 1 (one good butter-lamp rack) in Godot's light energy, by what carries it
const OMNI_ENERGY := 1.5
const SPOT_ENERGY := 2.4
const OMNI_ATTEN := 1.3
## the most a flame dims (a record's flicker 1)
const FLICKER_DEPTH := 0.38
## how strongly a beam shows in the air, by the light's kind (0: none)
const BEAM_ALPHA := {"sweep": 0.5, "shaft": 0.7, "well": 0.4, "flash": 0.8, "glass": 0.45}

static var _flame_mesh: SphereMesh = null
static var _halo_mesh: QuadMesh = null
static var _halo_tex: GradientTexture2D = null
static var _beam_shader: Shader = null


static func colour(c: int) -> Color:
	return Color(float((c >> 16) & 255) / 255.0, float((c >> 8) & 255) / 255.0, float(c & 255) / 255.0)


static func _smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _shared() -> void:
	if _flame_mesh != null:
		return
	_flame_mesh = SphereMesh.new()
	_flame_mesh.radius = 1.0
	_flame_mesh.height = 2.6
	_flame_mesh.radial_segments = 8
	_flame_mesh.rings = 4
	_halo_mesh = QuadMesh.new()
	_halo_mesh.size = Vector2(1.0, 1.0)
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	g.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	g.add_point(0.35, Color(1.0, 1.0, 1.0, 0.28))
	_halo_tex = GradientTexture2D.new()
	_halo_tex.gradient = g
	_halo_tex.fill = GradientTexture2D.FILL_RADIAL
	_halo_tex.fill_from = Vector2(0.5, 0.5)
	_halo_tex.fill_to = Vector2(1.0, 0.5)
	_halo_tex.width = 64
	_halo_tex.height = 64


static func build(parent: Node3D, lights: Dictionary, xform: Transform3D, opts: Dictionary = {}) -> Dictionary:
	_shared()
	var floor_y := float(opts.get("floor_y", 0.0))
	var indoor_layer := int(opts.get("indoor_layer", INDOOR_LAYER))
	var want_bounce := bool(opts.get("bounce", false))
	var root := Node3D.new()
	root.name = str(opts.get("name", "TempleLights")).validate_node_name()
	root.transform = xform
	if parent != null:
		parent.add_child(root)
	var rig := {
		"root": root, "lights": [], "flames": 0, "gain": 1.0,
		"bounds": opts.get("bounds", AABB(Vector3(-12.0, 0.0, -30.0), Vector3(24.0, 14.0, 44.0))),
		"flame_mat": null, "halo_mat": null, "counts": {},
	}
	var sets := [[lights.get("hall", []), true], [lights.get("outside", []), false]]
	for pair: Array in sets:
		var indoor := bool(pair[1])
		for l_v: Variant in (pair[0] as Array):
			var L: Dictionary = l_v
			var kind := str(L.get("kind", "lamp"))
			if kind == "bounce" and not want_bounce:
				continue
			var pos := Vector3(float(L["x"]), float(L["y"]) + (floor_y if indoor else 0.0), float(L["z"]))
			var node: Light3D = null
			var base := float(L.get("power", 1.0))
			var aim := Vector3.ZERO
			if L.has("aim"):
				var a: Array = L["aim"]
				aim = Vector3(float(a[0]), float(a[1]) + (floor_y if indoor else 0.0), float(a[2]))
				var sp := SpotLight3D.new()
				sp.spot_range = float(L.get("range", 10.0))
				sp.spot_angle = clampf(float(L.get("angle", 20.0)), 2.0, 80.0)
				sp.spot_angle_attenuation = 0.6
				sp.spot_attenuation = 0.9
				base *= SPOT_ENERGY
				node = sp
			else:
				var om := OmniLight3D.new()
				om.omni_range = float(L.get("range", 6.0))
				om.omni_attenuation = OMNI_ATTEN
				om.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
				base *= OMNI_ENERGY
				node = om
			node.name = str(L.get("id", kind)).get_slice("/light/", 1).validate_node_name()
			node.light_color = colour(int(L.get("colour", 0xffb55a)))
			node.light_specular = 0.15
			node.light_size = 0.12 if L.has("aim") else 0.22
			node.light_cull_mask = indoor_layer if indoor else 1
			node.shadow_enabled = bool(L.get("shadow", false))
			node.shadow_bias = 0.06
			node.shadow_blur = 1.4
			node.light_energy = 0.0
			node.visible = false
			node.position = pos
			root.add_child(node)
			if L.has("aim") and (aim - pos).length() > 0.01:
				_aim(node, pos, aim)
			# a beam seen in the air: the beacon's sweep, a shaft of daylight in a hall's dust, the noon flash
			var beam_mat: ShaderMaterial = null
			var beam_alpha := float(BEAM_ALPHA.get(kind, 0.0))
			if beam_alpha > 0.0 and node is SpotLight3D:
				var blen := minf((node as SpotLight3D).spot_range, 140.0) if kind == "sweep" else maxf(1.0, (aim - pos).length())
				beam_mat = _add_beam(node as SpotLight3D, blen, indoor_layer if indoor else 1)
			(rig["lights"] as Array).append({
				"beam_mat": beam_mat, "beam_alpha": beam_alpha,
				"node": node, "kind": kind, "when": str(L.get("when", "always")), "base": base,
				"flicker": float(L.get("flicker", 0.0)), "phase": float(hash(str(L.get("id", "")))) * 0.0000137,
				"pos": pos, "aim": aim, "sweep": float(L.get("sweep", 0.0)), "indoor": indoor,
				"top": float(L["y"]),
			})
			(rig["counts"] as Dictionary)[kind] = int((rig["counts"] as Dictionary).get(kind, 0)) + 1

	# the flames: one glowing point each, and a soft halo that always faces the camera
	var fl: Array = lights.get("flames", [])
	if not fl.is_empty():
		var warm := Color(1.0, 0.74, 0.36)
		var fm := StandardMaterial3D.new()
		fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fm.albedo_color = Color(warm.r * 2.2, warm.g * 2.0, warm.b * 1.6)
		var hm := StandardMaterial3D.new()
		hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		hm.billboard_keep_scale = true
		hm.albedo_texture = _halo_tex
		hm.albedo_color = Color(warm.r, warm.g, warm.b, 0.5)
		hm.disable_receive_shadows = true
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _flame_mesh
		mm.instance_count = fl.size()
		var hmm := MultiMesh.new()
		hmm.transform_format = MultiMesh.TRANSFORM_3D
		hmm.mesh = _halo_mesh
		hmm.instance_count = fl.size()
		for i in fl.size():
			var f: Array = fl[i]
			var s := float(f[3]) if f.size() > 3 else 0.06
			var p := Vector3(float(f[0]), float(f[1]) + floor_y, float(f[2]))
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s) * 0.62), p + Vector3(0.0, s * 0.8, 0.0)))
			hmm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s * 9.0), p + Vector3(0.0, s * 0.8, 0.0)))
		for spec: Array in [["Flames", mm, fm], ["Halos", hmm, hm]]:
			var mi := MultiMeshInstance3D.new()
			mi.name = str(spec[0])
			mi.multimesh = spec[1]
			mi.material_override = spec[2]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.layers = indoor_layer
			root.add_child(mi)
		rig["flames"] = fl.size()
		rig["flame_mat"] = fm
		rig["halo_mat"] = hm
	# the outside lamps by night: a glow at each porch lantern, crown lantern and beacon, and the beacon's beam in the air
	var glows: Array = []
	for e_v: Variant in (rig["lights"] as Array):
		var e: Dictionary = e_v
		if bool(e["indoor"]):
			continue
		var kind := str(e["kind"])
		if kind == "porch":
			glows.append([e["pos"], 1.1])
		elif kind == "crown":
			glows.append([e["pos"], 3.2])
		elif kind == "beacon":
			glows.append([e["pos"], 7.5])
	if not glows.is_empty():
		var gm := StandardMaterial3D.new()
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		gm.billboard_keep_scale = true
		gm.albedo_texture = _halo_tex
		gm.albedo_color = Color(1.0, 0.76, 0.42, 0.0)
		gm.disable_receive_shadows = true
		var gmm := MultiMesh.new()
		gmm.transform_format = MultiMesh.TRANSFORM_3D
		gmm.mesh = _halo_mesh
		gmm.instance_count = glows.size()
		for i in glows.size():
			gmm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float((glows[i] as Array)[1])), (glows[i] as Array)[0]))
		var gmi := MultiMeshInstance3D.new()
		gmi.name = "NightGlows"
		gmi.multimesh = gmm
		gmi.material_override = gm
		gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(gmi)
		rig["glow_mat"] = gm
	root.set_meta("krator_temple_lights", rig)
	return rig


## A soft cone of lit air along a spot light, its point at the lamp. Returns its material (update sets its strength).
static func _add_beam(sp: SpotLight3D, blen: float, layer: int) -> ShaderMaterial:
	if _beam_shader == null:
		_beam_shader = Shader.new()
		# lit air: strongest at the lamp and fading along the beam, and thin where the cone turns edge-on, so it has no hard rim
		_beam_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;\nuniform vec4 beam : source_color = vec4(1.0, 0.9, 0.7, 0.0);\nvoid fragment() {\n\tfloat along = clamp(UV.y * 2.0, 0.0, 1.0);\n\tfloat face = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6);\n\tALBEDO = beam.rgb;\n\tALPHA = beam.a * pow(1.0 - along, 1.4) * face;\n}\n"
	var beam := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.12
	cone.bottom_radius = maxf(0.2, tan(deg_to_rad(sp.spot_angle)) * blen)
	cone.height = blen
	cone.radial_segments = 28
	cone.rings = 6
	cone.cap_top = false
	cone.cap_bottom = false
	beam.mesh = cone
	var bm := ShaderMaterial.new()
	bm.shader = _beam_shader
	bm.set_shader_parameter("beam", Color(sp.light_color.r, sp.light_color.g, sp.light_color.b, 0.0))
	bm.set_meta("rgb", sp.light_color)
	beam.material_override = bm
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.layers = layer
	beam.name = "Beam"
	# the cone's axis is +Y and its wide end at -Y: laid along the light's -Z, its point at the lamp
	beam.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, -blen * 0.5))
	sp.add_child(beam)
	return bm


static func _aim(node: Node3D, from: Vector3, to: Vector3) -> void:
	var d := (to - from).normalized()
	var up := Vector3.UP if absf(d.y) < 0.98 else Vector3.FORWARD
	node.basis = Basis.looking_at(d, up)


## The camera's distance to a building's footprint, as one gain for every light in it.
static func _gain(rig: Dictionary, cam_pos: Vector3) -> float:
	var root: Node3D = rig["root"]
	var b: AABB = rig["bounds"]
	var p := root.global_transform.affine_inverse() * cam_pos
	var dx := maxf(maxf(b.position.x - p.x, 0.0), p.x - b.end.x)
	var dz := maxf(maxf(b.position.z - p.z, 0.0), p.z - b.end.z)
	var dy := maxf(maxf(b.position.y - p.y, 0.0), p.y - b.end.y)
	return 1.0 - _smooth(FULL_DIST_M, FADE_DIST_M, Vector3(dx, dy, dz).length())


static func update(rig: Dictionary, sun_alt_rad: float, hour: float, t: float, cam_pos: Vector3) -> Dictionary:
	if rig.is_empty():
		return {"active": 0, "lamps": 0, "day": 0.0, "night": 0.0, "noon": 0.0, "gain": 0.0}
	var s := sin(sun_alt_rad)
	var day := _smooth(-0.06, 0.24, s)
	var night := 1.0 - _smooth(-0.08, 0.28, s)
	var high := clampf(s * 1.35, 0.0, 1.0)   # daylight down a shaft: strongest with the sun high
	var noon := exp(-pow((hour - 12.0) / 0.75, 2.0)) * day
	var gain := _gain(rig, cam_pos)
	rig["gain"] = gain
	var active := 0
	var lamps := 0
	for e_v: Variant in (rig["lights"] as Array):
		var e: Dictionary = e_v
		var node: Light3D = e["node"]
		var w := 1.0
		match str(e["when"]):
			"day":
				w = day * (0.35 + 0.65 * high)
			"noon":
				w = noon
			"night":
				w = night
		var fl := float(e["flicker"])
		var k := 1.0
		if fl > 0.0:
			var ph := float(e["phase"])
			var n := 0.5 + 0.5 * sin(t * 9.1 + ph * 5.0) * sin(t * 5.3 + ph * 11.0)
			k = 1.0 - fl * FLICKER_DEPTH * n
		var en := float(e["base"]) * w * k * gain
		node.light_energy = en
		node.visible = en > 0.004
		var bmat: ShaderMaterial = e["beam_mat"]
		if bmat != null:
			var bc: Color = bmat.get_meta("rgb")
			bmat.set_shader_parameter("beam", Color(bc.r, bc.g, bc.b, float(e["beam_alpha"]) * w * gain))
		if node.visible:
			active += 1
			if str(e["when"]) == "always":
				lamps += 1
		var kind := str(e["kind"])
		if kind == "sweep" and float(e["sweep"]) > 0.0:
			var a := TAU * fposmod(t / float(e["sweep"]), 1.0)
			var pos: Vector3 = e["pos"]
			var d0: Vector3 = (e["aim"] as Vector3) - pos
			var r := Vector2(d0.x, d0.z).length()
			_aim(node, pos, pos + Vector3(sin(a) * r, d0.y, cos(a) * r))
		elif kind == "glass" and node.visible:
			# the Light Wall's bands lie further across the floor the lower the sun stands, and creep along it through the day
			var pos2: Vector3 = e["pos"]
			var aim0: Vector3 = e["aim"]
			var face := signf(pos2.x)
			var throw_m := clampf(float(e["top"]) / maxf(tan(maxf(sun_alt_rad, 0.05)), 0.4), 2.5, absf(pos2.x) * 2.0 - 1.5)
			var tgt := Vector3(pos2.x - face * throw_m, aim0.y, aim0.z + (hour - 12.0) * 0.45)
			_aim(node, pos2, tgt)
			(node as SpotLight3D).spot_range = (tgt - pos2).length() + 5.0
	# the flames breathe together, a little
	var fm: StandardMaterial3D = rig.get("flame_mat", null)
	if fm != null:
		var br := 0.92 + 0.08 * sin(t * 6.7)
		fm.albedo_color = Color(2.2 * br, 1.63 * br, 0.58 * br)
		var hm: StandardMaterial3D = rig["halo_mat"]
		hm.albedo_color = Color(1.0, 0.74, 0.36, (0.34 + 0.22 * night) * (0.9 + 0.1 * sin(t * 4.3)) * gain)
	var gm2: StandardMaterial3D = rig.get("glow_mat", null)
	if gm2 != null:
		gm2.albedo_color = Color(1.0, 0.76, 0.42, 0.75 * night * gain)
	return {"active": active, "lamps": lamps, "day": day, "night": night, "noon": noon, "gain": gain}


## What a rig holds, for a test or a HUD line.
static func report(rig: Dictionary) -> Dictionary:
	var on := 0
	var shadows := 0
	var energy := 0.0
	for e_v: Variant in (rig.get("lights", []) as Array):
		var node: Light3D = (e_v as Dictionary)["node"]
		if node.visible:
			on += 1
			energy += node.light_energy
		if node.shadow_enabled:
			shadows += 1
	return {"lights": (rig.get("lights", []) as Array).size(), "on": on, "shadow": shadows, "energy": energy,
		"flames": int(rig.get("flames", 0)), "counts": rig.get("counts", {})}
