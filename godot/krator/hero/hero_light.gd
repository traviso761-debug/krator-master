extends RefCounted
# The hero rim's light: Krator's own sky (krator/sky.gd, so the Giant and its ring stand where they stand), a low warm sun
# with soft shadows, shade lit by the sky it sees and the sunlit land it faces, and haze the colour of the sky behind it.
#
#   const HeroLight := preload("res://krator/hero/hero_light.gd")
#   var L := HeroLight.setup(self, {"hour": 17.25})     # {env, sun, sky, world_env, camera_attributes, look}
#   HeroLight.bind(material, L)                          # any shader that includes shaders/hero/ground_light.gdshaderinc
#   HeroLight.read_sky(L)                                # once the sky has drawn a few frames: haze and shade from the sky itself
#
# setup() options: hour (17.25), day (22), cover (0.5), clouds ("heaps": the hero sky's own; "layers", "volumes", "off": the
# shared sky's), tier ("high": a KratorLook tier), aa ("smaa", over the tier's MSAA; "none", "fxaa"),
# base_y (metres of the ground, 40), haze (1.0), grade (true); and for trials sun (its strength), warm (0 the shared sky's own
# sun colour, 1 what the air leaves of sunlight at that height), ambient, shade_warm (0 the sky's own blue), bounce, sun_size,
# night (the light dark hours have over their sky's own) and ring (how much of that an eclipse has);
# shadow_near (5.0: metres the first, sharpest shadow map covers), shadow_steps (the next two maps' reach in those metres),
# shadow_max (400: metres the last one reaches), shadow_pancake (1).

const SKY := preload("res://krator/sky.gd")
const PACK := preload("res://krator/hero/hero_pack.gd")
const HEAPS := preload("res://shaders/hero/sky_rim.gdshader")
const NOISE := "res://data/hero/ground/sky.bin"
const GRADE_PATH := "res://krator/hero/hero_grade.gd"
const SITE := Vector2(-609984.0, -53200.0)
const LUM := Vector3(0.2126, 0.7152, 0.0722)
const NIGHT := Color(0.16, 0.22, 0.33)              # the Giant's and its ring's light on a night to walk in: sky.gd's own (giant_hemi_night)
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
	var kind := str(opts.get("clouds", "heaps"))
	s.cloud_quality = "off" if kind == "heaps" else kind
	parent.add_child(s)
	s.set_process(false)
	if kind == "heaps":
		_heaps(s.mat, opts)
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
	spec["aa"] = str(opts.get("aa", "smaa"))              # MSAA averages before the tone curve: hair, and a lit fold against a dark one, still step
	for k: String in opts.get("look", {}):
		spec[k] = opts["look"][k]
	L["spec"] = spec
	dress(L, parent.get_viewport() if parent.is_inside_tree() else null)
	if opts.get("grade", true) and ResourceLoader.exists(GRADE_PATH):
		L["grade"] = load(GRADE_PATH).attach(L["world_env"], L)
	return L


# the tier's settings, with `over` in place of some (krator/hero/hero_pace.gd gives them up one by one)
static func dress(L: Dictionary, vp: Viewport, over := {}) -> void:
	KratorLook.apply((L["spec"] as Dictionary).merged(over, true), L["env"], L["sun"], vp)
	# Here and never in refresh(): whatever quality is asked for, the one that stands too, the engine answers this call by throwing
	# away every pipeline it has finished. Asked for each frame, as it was until 2026-12-24, each frame built them all again
	RenderingServer.directional_soft_shadow_filter_set_quality(int(over.get("shadow_filter", RenderingServer.SHADOW_QUALITY_SOFT_HIGH)))
	refresh(L)


# the hero sky's own clouds on the shared sky's material: every other setting stays krator/sky.gd's
static func _heaps(m: ShaderMaterial, opts: Dictionary) -> void:
	var p: RefCounted = PACK.open(NOISE)
	if p == null:
		return
	m.shader = HEAPS
	for q: Array in [["shape", int(p.head["shape"])], ["detail", int(p.head["detail"])]]:
		var n: int = q[1]
		var b: PackedByteArray = p.raw(q[0])
		var L: Array[Image] = []
		for z in n:
			L.append(Image.create_from_data(n, n, false, Image.FORMAT_R8, b.slice(z * n * n, (z + 1) * n * n)))
		var t := ImageTexture3D.new()
		t.create(Image.FORMAT_R8, n, n, n, false, L)
		m.set_shader_parameter("cl_" + str(q[0]), t)
	var w := int(p.head["weather"])
	m.set_shader_parameter("cl_weather", ImageTexture.create_from_image(Image.create_from_data(w, w, false, Image.FORMAT_RGBA8, p.raw("weather"))))
	for k: String in opts.get("sky", {}):
		m.set_shader_parameter(k, opts["sky"][k])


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
	var d: Vector3 = s.state["sunDir"]
	var alt := rad_to_deg(asin(clampf(d.y, -1.0, 1.0)))
	var was := _lin(sun.light_color)
	var sc := was.lerp(_sunlight(alt), float(o.get("warm", 0.95)))
	sc *= was.dot(LUM) / maxf(sc.dot(LUM), 1e-3)         # as bright as the shared sky has it, times `sun`
	var top := maxf(sc.x, maxf(sc.y, sc.z))
	# the strength is set for a sun some 13 degrees up; from there it eases off, or lit grass bleaches at midday
	var e := sun.light_energy * float(o.get("sun", 3.4)) * lerpf(1.0, 0.55, smoothstep(14.0, 36.0, alt)) * top
	sc = sc / top if top > 1e-4 else Vector3.ONE         # the shared sky's sun is black once it is down, and a shader handed 0 / 0 blacks out the frame
	sun.light_color = Color(sc.x, sc.y, sc.z).linear_to_srgb()
	sun.light_energy = e
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.0
	sun.light_angular_distance = float(o.get("sun_size", 0.9))
	_shadow_maps(sun, o)
	var K: Dictionary = L["look"]
	K["hl_sun"] = d
	K["hl_sun_alt"] = alt
	K["hl_sun_w"] = _bearing_mix(fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0))
	K["hl_sun_col"] = _lin(sun.light_color) * e
	# the sky's own colours are nearly nothing at night, and the shared sky adds this to them. In an eclipse the Giant is dark, but its
	# ring stands in the sun
	L["dark"] = _lin(NIGHT) * 0.8 * maxf(float(N["night"]), float(o.get("ring", 1.2)) * float(s.state["eclipse"])) * float(o.get("night", 1.2))
	if L.has("read"):
		_shade(L, L["read"]["zen"], L["read"]["west"], L["read"]["east"])
	else:
		_shade(L, _lin(s._c(N["zen"])), _lin(s._c(N["sunHor"])), _lin(s._c(N["hor"])))
	_push(L)


# the four shadow maps: the first on the walker's own metres only (he is always in them), the last out to the far wall
static func _shadow_maps(sun: DirectionalLight3D, o: Dictionary) -> void:
	var far := float(o.get("shadow_max", 400.0))
	var near := float(o.get("shadow_near", 5.0))
	var step: Vector2 = o.get("shadow_steps", Vector2(3.0, 9.0))
	sun.directional_shadow_max_distance = far
	if near > 0.0:
		sun.directional_shadow_split_1 = near / far
		sun.directional_shadow_split_2 = near * step.x / far
		sun.directional_shadow_split_3 = near * step.y / far
	# how far toward the sun a map keeps true depths: what stands further off is laid flat on its near side and still casts. The filter
	# looks for what stands before the sun over a disc that grows with that depth, with a few taps, so at the engine's 20 m a finger
	# or a boot falls between them and the shade is full of lit specks
	sun.directional_shadow_pancake_size = float(o.get("shadow_pancake", 1.0))


# a colour as light: the engine turns a lamp's colour to linear itself, a shader's own parameters must come so
static func _lin(c: Color) -> Vector3:
	var q := c.srgb_to_linear()
	return Vector3(q.r, q.g, q.b)


# what is left of white sunlight after the air it has crossed, the strongest channel 1: molecules, ozone and the little haze
# of high dry land at 680, 550 and 440 nm, along Kasten and Young's path length for a sun `alt` degrees up
static func _sunlight(alt: float) -> Vector3:
	var a := maxf(alt, 0.0)
	var m := 1.0 / (sin(deg_to_rad(a)) + 0.50572 * pow(a + 6.07995, -1.6364))
	return Vector3(1.0, exp(-0.075 * m), exp(-0.165 * m))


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
		return c.lerp(Vector3(1.09, 0.99, 0.88) * c.dot(LUM), k)
	var a := float(o.get("ambient", 1.0))
	var k := float(o.get("shade_warm", 0.12))
	# level ground sees the high sky most, and the bright low sky aslant
	var dark: Vector3 = L.get("dark", Vector3.ZERO)
	K["hl_zen"] = warm.call(zen.lerp((west + east) * 0.5, 0.24), k) * a + dark
	K["hl_west"] = warm.call(west, k) * a + dark * 0.6
	K["hl_east"] = warm.call(east, k) * a + dark * 0.6
	# light off the lit rock and grass round about: the sun's colour on a pale straw land
	K["hl_bounce"] = (K["hl_sun_col"] as Vector3) * Vector3(0.40, 0.32, 0.22) * float(o.get("bounce", 0.8))
	# the air: warm toward the sun, bluer than the low sky away from it, as thick at 17 km as one whole depth of haze
	K["hl_air_sun"] = west * float(o.get("air_sun", 1.3))
	K["hl_air_away"] = (east * 0.72 + zen * 0.42) * float(o.get("air_away", 0.92))
	var air: Vector3 = o.get("air", Vector3(2.3, 40000.0, 2100.0))
	K["hl_air"] = Vector4(air.x, air.y, air.z, float(o.get("haze", 1.0)))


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
	# (a material set to what it already holds is written to the card again all the same, and the hour mostly stands still)
	if L["look"] == L.get("pushed"):
		return
	L["pushed"] = (L["look"] as Dictionary).duplicate()
	for m: ShaderMaterial in L["bound"]:
		for k: String in L["look"]:
			m.set_shader_parameter(k, L["look"][k])
