class_name KCombatFx
extends Node3D
## What a fight's statuses and blasts look like (the scene side of kcombat_status.gd and KCombatDirector.explode): on
## each fighter its effects as particles round the body (flames, frost, poison's bubbles, radiation's motes, a phase's
## shimmer, sparks for a shock or an EMP), a light in its effect's colour for the strong ones; a blast as a flash, a
## fireball swelling and fading, smoke and embers, and fire left burning on the ground for a while.
##
##   var fx := KCombatFx.new(); add_child(fx)
##   fx.track(holder, figure, stats)      every frame after: fx.step(dt)
##   fx.blast(at, radius)

const PARTICLE_EFFECTS := {
	"burning": {"colour": Color(1.0, 0.42, 0.06), "amount": 70, "speed": 1.4, "size": 0.12, "up": 2.2, "life": 0.6, "light": 2.6},
	"freezing": {"colour": Color(0.75, 0.92, 1.0), "amount": 40, "speed": 0.4, "size": 0.05, "up": -0.3, "life": 1.2, "light": 0.6},
	"poisoned": {"colour": Color(0.4, 0.95, 0.15), "amount": 24, "speed": 0.3, "size": 0.07, "up": 0.6, "life": 1.4, "light": 0.0},
	"radiation": {"colour": Color(0.55, 1.0, 0.25), "amount": 30, "speed": 0.5, "size": 0.035, "up": 0.3, "life": 1.0, "light": 0.9},
	"phased": {"colour": Color(0.45, 0.95, 1.0), "amount": 60, "speed": 0.2, "size": 0.05, "up": 0.0, "life": 0.8, "light": 1.2},
	"shocked": {"colour": Color(0.75, 0.85, 1.0), "amount": 40, "speed": 3.0, "size": 0.03, "up": 0.0, "life": 0.18, "light": 1.5},
	"emp": {"colour": Color(0.4, 0.7, 1.0), "amount": 30, "speed": 2.5, "size": 0.03, "up": 0.0, "life": 0.2, "light": 1.0},
	"corroding": {"colour": Color(0.85, 0.9, 0.2), "amount": 20, "speed": 0.4, "size": 0.05, "up": 0.5, "life": 1.0, "light": 0.0},
	"tainted": {"colour": Color(0.7, 0.3, 0.8), "amount": 16, "speed": 0.3, "size": 0.05, "up": 0.4, "life": 1.2, "light": 0.0},
	"stasis": {"colour": Color(0.85, 0.85, 1.0), "amount": 40, "speed": 0.05, "size": 0.04, "up": 0.0, "life": 2.0, "light": 0.8},
	"lifted": {"colour": Color(0.75, 0.6, 1.0), "amount": 30, "speed": 0.6, "size": 0.04, "up": 1.0, "life": 0.8, "light": 0.8},
}

var tracked: Array = []        # [{holder, figure, stats, nodes: {effect: [particles, light]}}]
var _blasts: Array = []        # [{node, t, radius, light, fire_t}]


func track(holder: Node3D, figure: Node3D, stats: KCombatStats) -> void:
	for t_v: Variant in tracked:
		if (t_v as Dictionary)["holder"] == holder:
			return
	tracked.append({"holder": holder, "figure": figure, "stats": stats, "nodes": {}})


func untrack(holder: Node3D) -> void:
	for i in range(tracked.size() - 1, -1, -1):
		var t: Dictionary = tracked[i]
		if t["holder"] == holder:
			for e: Variant in t["nodes"]:
				for n_v: Variant in t["nodes"][e]:
					if is_instance_valid(n_v):
						(n_v as Node).queue_free()
			tracked.remove_at(i)


static var _dot: GradientTexture2D = null


## a soft round spot every particle is drawn with (a bare quad is a square)
static func _soft_dot() -> GradientTexture2D:
	if _dot == null:
		var g := Gradient.new()
		g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		g.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		g.add_point(0.45, Color(1.0, 1.0, 1.0, 0.55))
		_dot = GradientTexture2D.new()
		_dot.gradient = g
		_dot.fill = GradientTexture2D.FILL_RADIAL
		_dot.fill_from = Vector2(0.5, 0.5)
		_dot.fill_to = Vector2(1.0, 0.5)
		_dot.width = 64
		_dot.height = 64
	return _dot


static func _particles(spec: Dictionary) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = int(spec["amount"])
	p.lifetime = float(spec["life"])
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.22, 0.6, 0.16)
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 70.0
	p.initial_velocity_min = float(spec["speed"]) * 0.5
	p.initial_velocity_max = float(spec["speed"])
	p.gravity = Vector3(0.0, float(spec["up"]), 0.0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.4))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	var q := QuadMesh.new()
	q.size = Vector2.ONE * float(spec["size"])
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.0, 1.0, 1.0)
	m.albedo_texture = _soft_dot()
	q.material = m
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, spec["colour"])
	g.set_color(1, Color(spec["colour"], 0.0))
	p.color_ramp = g
	p.position = Vector3(0.0, 1.0, 0.0)
	return p


func step(dt: float) -> void:
	for t_v: Variant in tracked:
		var t: Dictionary = t_v
		var holder := t["holder"] as Node3D
		if not is_instance_valid(holder):
			continue
		var st := t["stats"] as KCombatStats
		var nodes: Dictionary = t["nodes"]
		for e: String in PARTICLE_EFFECTS:
			var lv := st.status.level(e) if st != null else 0.0
			var spec: Dictionary = PARTICLE_EFFECTS[e]
			if lv > 0.02 and not nodes.has(e):
				var p := _particles(spec)
				holder.add_child(p)
				var arr: Array = [p]
				if float(spec["light"]) > 0.0:
					var l := OmniLight3D.new()
					l.light_color = spec["colour"]
					l.omni_range = 3.5
					l.position = Vector3(0.0, 1.1, 0.0)
					holder.add_child(l)
					arr.append(l)
				nodes[e] = arr
			if nodes.has(e):
				var arr2: Array = nodes[e]
				var p2 := arr2[0] as CPUParticles3D
				p2.emitting = lv > 0.02
				p2.scale_amount_max = 0.7 + 0.8 * clampf(lv, 0.0, 1.0)
				if arr2.size() > 1:
					(arr2[1] as OmniLight3D).light_energy = float(spec["light"]) * clampf(lv, 0.0, 1.0) * (0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.03))
		# a phased body flickers; one in stasis is still
		var fig := t["figure"] as Node3D
		if fig != null and st != null:
			var ph := st.status.level("phased")
			fig.visible = not (ph > 0.05 and int(Time.get_ticks_msec() / 70) % 5 == 0)
	for i in range(_blasts.size() - 1, -1, -1):
		var b: Dictionary = _blasts[i]
		b["t"] = float(b["t"]) + dt
		var tt := float(b["t"])
		var ball := b["ball"] as MeshInstance3D
		var r := float(b["radius"])
		var grow := clampf(tt / 0.35, 0.0, 1.0)
		ball.scale = Vector3.ONE * lerpf(0.2, r * 0.42, sqrt(grow))
		var tint: Color = b["tint"]
		(ball.material_override as StandardMaterial3D).albedo_color = Color(tint.lerp(Color(1.0, 0.9, 0.7), 1.0 - grow), clampf(1.0 - tt / 0.8, 0.0, 1.0))
		ball.visible = tt < 0.9
		(b["light"] as OmniLight3D).light_energy = 16.0 * clampf(1.0 - tt / 0.6, 0.0, 1.0) + 2.0 * clampf(1.0 - tt / float(b["fire_t"]), 0.0, 1.0)
		if tt > float(b["fire_t"]):
			(b["node"] as Node).queue_free()
			_blasts.remove_at(i)


## a blast's tint by its load (KHazard.MINES): fire's orange, frost's blue, an EMP's white-blue, gas's yellow-green
const BLAST_TINT := {
	"incendiary": Color(1.0, 0.45, 0.1), "frag": Color(1.0, 0.75, 0.45), "cryo": Color(0.55, 0.85, 1.0),
	"emp": Color(0.55, 0.75, 1.0), "stun": Color(0.85, 0.9, 1.0), "gas": Color(0.75, 0.85, 0.25),
}


## a blast's look at `at`: a flash, a fireball, smoke and embers, and what it leaves on the ground for `fire_s`
func blast(at: Vector3, radius: float, fire_s: float = 6.0, load: String = "incendiary") -> void:
	var tint: Color = BLAST_TINT.get(load, BLAST_TINT["frag"])
	fire_s = maxf(fire_s, 1.0)
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var ball := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	ball.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(1.0, 0.8, 0.4, 1.0)
	ball.material_override = m
	ball.position = Vector3(0.0, 0.8, 0.0)
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(ball)
	var l := OmniLight3D.new()
	l.light_color = tint
	l.omni_range = radius * 3.0
	l.position = Vector3(0.0, 1.2, 0.0)
	l.shadow_enabled = true
	n.add_child(l)
	var embers := _particles({"colour": tint, "amount": 160, "speed": 7.0, "size": 0.06, "up": -5.0, "life": 1.4, "light": 0.0})
	embers.one_shot = true
	embers.explosiveness = 0.95
	embers.spread = 180.0
	embers.emission_box_extents = Vector3(0.3, 0.3, 0.3)
	n.add_child(embers)
	embers.emitting = true
	var smoke := _particles({"colour": Color(0.32, 0.3, 0.28, 0.45), "amount": 40, "speed": 2.0, "size": 1.4, "up": 1.3, "life": 3.5, "light": 0.0})
	# (smoke is mixed, not added; its colour on the material, not the vertices: a mixed particle drawn by its vertex
	# colour came out as one opaque black disc)
	var sm2 := smoke.mesh.material as StandardMaterial3D
	sm2.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	sm2.vertex_color_use_as_albedo = false
	sm2.albedo_color = Color(0.36, 0.34, 0.32, 0.32)
	smoke.color_ramp = null
	smoke.emission_box_extents = Vector3(radius * 0.3, 0.3, radius * 0.3)
	n.add_child(smoke)
	var ground := _particles({"colour": tint.darkened(0.2) if load != "incendiary" else Color(1.0, 0.3, 0.04), "amount": 140, "speed": 1.4, "size": 0.14, "up": 2.0, "life": 0.6, "light": 0.0})
	ground.emission_box_extents = Vector3(radius * 0.35, 0.05, radius * 0.35)
	ground.position = Vector3(0.0, 0.05, 0.0)
	n.add_child(ground)
	ground.emitting = load in ["incendiary", "gas", "cryo"]
	_blasts.append({"node": n, "ball": ball, "light": l, "t": 0.0, "radius": radius, "fire_t": fire_s, "tint": tint})
