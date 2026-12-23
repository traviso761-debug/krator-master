extends RefCounted
# The hero rim's light: Krator's own sky (krator/sky.gd, so the Giant and its ring stand where they stand), a low warm sun
# with soft shadows, shade lit by the sky it sees and the sunlit land it faces, and haze the colour of the sky behind it.
#
#   const HeroLight := preload("res://krator/hero/hero_light.gd")
#   var L := HeroLight.setup(self, {"hour": 17.25})     # {env, sun, sky, world_env, camera_attributes, look}
#   HeroLight.bind(material, L)                          # any shader that includes shaders/hero/ground_light.gdshaderinc
#   HeroLight.read_sky(L)                                # once the sky has drawn a few frames: haze and shade from the sky itself
#
# setup() options: hour (17.25), day (22), cover (0.5), clouds ("volumes", "layers", "off"), tier ("high": a KratorLook tier),
# base_y (metres of the ground, 40), haze (1.0), grade (true).

const SKY := preload("res://krator/sky.gd")
const GRADE_PATH := "res://krator/hero/hero_grade.gd"
const SITE := Vector2(-609984.0, -53200.0)
const BEARINGS := [225.0, 255.0, 285.0, 315.0]     # of the horizons baked into the land (tools/hero_ground/trace.py AZ)


static func setup(parent: Node3D, opts := {}) -> Dictionary:
	var L := {"opts": opts, "bound": [], "look": {}}
	# the map's own weather and clock stand still here
	var atmos := parent.get_tree().root.get_node_or_null("Atmos") if parent.is_inside_tree() else null
	if atmos != null and "paused" in atmos:
		atmos.paused = true
	var s: Node = SKY.new()
	s.name = "Sky"
	s.site_px = Vector2(1306.0, 1634.0) + SITE / 2000.0
	s.day = float(opts.get("day", 22.0))
	s.hour = float(opts.get("hour", 17.25))
	s.cover = float(opts.get("cover", 0.5))
	s.cloud_quality = str(opts.get("clouds", "volumes"))
	parent.add_child(s)
	s.set_process(false)
	var by := float(opts.get("base_y", 40.0))
	s.preset["clouds"]["height"] = by + 1650.0
	s.preset["clouds"]["cirrusHeight"] = maxf(by + 7200.0, 9000.0)
	s._update()
	L["sky"] = s
	L["env"] = s.env
	L["sun"] = s.sun
	for c in s.get_children():
		if c is WorldEnvironment:
			L["world_env"] = c
	var cam := CameraAttributesPractical.new()
	L["camera_attributes"] = cam
	L["world_env"].camera_attributes = cam
	var spec: Dictionary = KratorLook.tier(str(opts.get("tier", "high")))
	for k: String in opts.get("look", {}):
		spec[k] = opts["look"][k]
	L["spec"] = spec
	KratorLook.apply(spec, L["env"], L["sun"], parent.get_viewport() if parent.is_inside_tree() else null)
	refresh(L)
	if opts.get("grade", true) and ResourceLoader.exists(GRADE_PATH):
		L["grade"] = load(GRADE_PATH).attach(L["world_env"], L)
	return L


# after a change of hour, day or cover (or every frame for drifting clouds)
static func refresh(L: Dictionary, dt := 0.0) -> void:
	var s = L["sky"]
	s._t += dt
	s._update()
	var env: Environment = L["env"]
	var sun: DirectionalLight3D = L["sun"]
	var N: Dictionary = s.look_now
	var o: Dictionary = L["opts"]
	# the engine's distance fog is off: the hero shaders carry the haze, and every other material takes a thin one
	env.fog_enabled = true
	env.fog_density = 0.00006 * float(o.get("haze", 1.0))
	env.fog_aerial_perspective = 0.9
	env.fog_sun_scatter = 0.12
	env.fog_sky_affect = 0.0
	env.volumetric_fog_enabled = false
	env.volumetric_fog_emission_energy = 0.0
	env.ambient_light_energy = 1.0
	env.ambient_light_sky_contribution = 0.95
	sun.light_energy *= float(o.get("sun", 1.55))
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.80, 0.58), float(o.get("warm", 0.22)))
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.0
	sun.light_angular_distance = float(o.get("sun_size", 0.45))
	var d: Vector3 = s.state["sunDir"]
	var K: Dictionary = L["look"]
	K["hl_sun"] = d
	K["hl_sun_alt"] = rad_to_deg(asin(clampf(d.y, -1.0, 1.0)))
	K["hl_sun_w"] = _bearing_mix(fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0))
	var e := sun.light_energy
	var sc := Vector3(sun.light_color.r, sun.light_color.g, sun.light_color.b).lerp(Vector3.ONE, 0.0)
	sc = _lin(sun.light_color) * e
	K["hl_sun_col"] = sc
	if not L.has("read"):
		var z := _lin(s._c(N["zen"])); var h := _lin(s._c(N["hor"])); var w := _lin(s._c(N["sunHor"]))
		_shade(L, z, w, h)
	_push(L)


static func _lin(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


# the two baked bearings either side of the sun's
static func _bearing_mix(az: float) -> Vector4:
	var w := [0.0, 0.0, 0.0, 0.0]
	var u := clampf((az - float(BEARINGS[0])) / 30.0, 0.0, 3.0)
	var i := mini(int(u), 2)
	w[i] = 1.0 - (u - i)
	w[i + 1] = u - i
	return Vector4(w[0], w[1], w[2], w[3])


# shade and haze from three sky colours: overhead, low toward the sun, low away from it
static func _shade(L: Dictionary, zen: Vector3, west: Vector3, east: Vector3) -> void:
	var K: Dictionary = L["look"]
	var o: Dictionary = L["opts"]
	var warm := func(c: Vector3, k: float) -> Vector3:
		var l := c.dot(Vector3(0.2126, 0.7152, 0.0722))
		return c.lerp(Vector3(1.09, 0.99, 0.88) * l, k)
	var a := float(o.get("ambient", 1.0))
	var k := float(o.get("shade_warm", 0.55))
	K["hl_zen"] = warm.call(zen, k) * a
	K["hl_west"] = warm.call(west, k * 0.6) * a
	K["hl_east"] = warm.call(east, k) * a
	# light off the lit rock and grass round about: the sun's colour on a pale straw land
	K["hl_bounce"] = (K["hl_sun_col"] as Vector3) * Vector3(0.40, 0.32, 0.22) * float(o.get("bounce", 1.0))
	K["hl_air_sun"] = west * 1.0
	K["hl_air_away"] = east * 0.98
	K["hl_air"] = Vector4(1.35, 15000.0, 2100.0, float(o.get("haze", 1.0)))


# the shade's and the haze's colours read off the sky itself, once it has drawn (a few frames after setup)
static func read_sky(L: Dictionary) -> bool:
	var img: Image = RenderingServer.environment_bake_panorama((L["env"] as Environment).get_rid(), false, Vector2i(128, 64))
	if img == null or img.is_empty():
		return false
	var d: Vector3 = L["sky"].state["sunDir"]
	var zen := Vector3.ZERO; var west := Vector3.ZERO; var east := Vector3.ZERO
	var nz := 0; var nw := 0; var ne := 0
	for y in 32:
		var el := (0.5 - (y + 0.5) / 64.0) * PI
		for x in 128:
			var az := ((x + 0.5) / 128.0 - 0.5) * TAU
			var v := Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))
			var c := img.get_pixel(x, y)
			var q := Vector3(minf(c.r, 4.0), minf(c.g, 4.0), minf(c.b, 4.0))
			if is_nan(q.x + q.y + q.z):
				continue
			if v.y > 0.55:
				zen += q; nz += 1
			elif v.y > 0.02 and v.y < 0.16:
				var m := Vector2(v.x, v.z).normalized().dot(Vector2(d.x, d.z).normalized())
				if m > 0.75 and m < 0.985:
					west += q; nw += 1
				elif m < -0.2:
					east += q; ne += 1
	if nz * nw * ne == 0 or zen.length() < 1e-4:
		return false
	L["read"] = {"zen": zen / nz, "west": west / nw, "east": east / ne}
	_shade(L, zen / nz, west / nw, east / ne)
	_push(L)
	return true


static func bind(m: ShaderMaterial, L: Dictionary) -> void:
	if not (L["bound"] as Array).has(m):
		L["bound"].append(m)
	for k: String in L["look"]:
		m.set_shader_parameter(k, L["look"][k])


static func _push(L: Dictionary) -> void:
	for m: ShaderMaterial in L["bound"]:
		for k: String in L["look"]:
			m.set_shader_parameter(k, L["look"][k])
