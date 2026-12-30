class_name KCombatFx
extends Node3D
## What a fight's statuses and blasts look like (the scene side of kcombat_status.gd and KCombatDirector.explode).
## On each fighter its effects as particles round the body: flame tongues licking up a burning one, frost motes, poison's
## bubbles, radiation's motes, a phase's shimmer, sparks for a shock or an EMP, and a light in the effect's colour for the
## strong ones. A blast is a flash and a shockwave ring on the ground, a fireball that billows, cools to soot and rises,
## embers and sparks thrown out, a dust skirt rolling out along the ground, a smoke column, and a scorch (or frost) left
## on the ground. The particles draw on fx/puff_*.gdshader (shaped and coloured by their own age).
##
##   var fx := KCombatFx.new(); add_child(fx)
##   fx.track(holder, figure, stats)      every frame after: fx.step(dt)
##   fx.blast(at, radius, linger_s, load)
##   KCombatFx.puff(spec)                 a particle system in the same look, for a hazard's own (khazard_look.gd)

const PUFF_ADD := preload("res://krator/combat/fx/puff_add.gdshader")
const PUFF_MIX := preload("res://krator/combat/fx/puff_mix.gdshader")
const FIREBALL := preload("res://krator/combat/fx/fireball.gdshader")

const FLAME := [Color(1.0, 0.72, 0.28), Color(1.0, 0.34, 0.04), Color(0.45, 0.05, 0.02)]

## each effect's particles: kind (0 flame, 1 smoke, 2 spark, 3 mote), its three colours (birth, middle, death),
## how many, how long each lives, how fast and which way it drifts, its size, and its light
const PARTICLE_EFFECTS := {
	"burning": {"kind": 0, "c": FLAME, "amount": 46, "speed": 0.7, "size": Vector2(0.22, 0.34), "up": 2.6, "life": 0.55, "light": 2.6, "box": Vector3(0.2, 0.55, 0.14)},
	"freezing": {"kind": 3, "c": [Color(0.85, 0.95, 1.0), Color(0.6, 0.85, 1.0), Color(0.6, 0.85, 1.0)], "amount": 36, "speed": 0.15, "size": Vector2(0.06, 0.06), "up": -0.25, "life": 1.6, "light": 0.6},
	"chilled": {"kind": 1, "c": [Color(0.95, 0.97, 1.0, 0.0), Color(0.9, 0.95, 1.0, 0.35), Color(0.9, 0.95, 1.0)], "amount": 6, "speed": 0.25, "size": Vector2(0.18, 0.18), "up": 0.1, "life": 1.4, "light": 0.0, "box": Vector3(0.05, 0.05, 0.05), "at": Vector3(0.0, 1.62, 0.18)},
	"overheated": {"kind": 3, "c": [Color(1.0, 0.85, 0.55), Color(1.0, 0.6, 0.3), Color(1.0, 0.6, 0.3)], "amount": 8, "speed": 0.1, "size": Vector2(0.03, 0.03), "up": -1.5, "life": 0.9, "light": 0.0, "box": Vector3(0.1, 0.12, 0.1), "at": Vector3(0.0, 1.65, 0.0)},
	"breathless": {"kind": 1, "c": [Color(0.7, 0.65, 0.55), Color(0.7, 0.65, 0.55, 0.25), Color(0.6, 0.55, 0.5)], "amount": 4, "speed": 0.3, "size": Vector2(0.16, 0.16), "up": 0.1, "life": 1.0, "light": 0.0, "box": Vector3(0.04, 0.04, 0.04), "at": Vector3(0.0, 1.6, 0.18)},
	"poisoned": {"kind": 3, "c": [Color(0.5, 1.0, 0.2), Color(0.3, 0.8, 0.1), Color(0.3, 0.8, 0.1)], "amount": 22, "speed": 0.25, "size": Vector2(0.08, 0.08), "up": 0.5, "life": 1.4, "light": 0.0},
	"radiation": {"kind": 3, "c": [Color(0.7, 1.0, 0.35), Color(0.5, 1.0, 0.2), Color(0.5, 1.0, 0.2)], "amount": 30, "speed": 0.4, "size": Vector2(0.04, 0.04), "up": 0.3, "life": 1.0, "light": 0.9},
	"phased": {"kind": 3, "c": [Color(0.6, 1.0, 1.0), Color(0.4, 0.9, 1.0), Color(0.4, 0.9, 1.0)], "amount": 60, "speed": 0.2, "size": Vector2(0.06, 0.06), "up": 0.0, "life": 0.8, "light": 1.2},
	"shocked": {"kind": 2, "c": [Color(1.0, 1.0, 1.0), Color(0.7, 0.8, 1.0), Color(0.4, 0.5, 1.0)], "amount": 40, "speed": 3.0, "size": Vector2(0.03, 0.03), "up": 0.0, "life": 0.18, "light": 1.5},
	"emp": {"kind": 2, "c": [Color(0.9, 0.95, 1.0), Color(0.4, 0.7, 1.0), Color(0.2, 0.3, 1.0)], "amount": 30, "speed": 2.5, "size": Vector2(0.03, 0.03), "up": 0.0, "life": 0.2, "light": 1.0},
	"corroding": {"kind": 3, "c": [Color(0.95, 1.0, 0.3), Color(0.8, 0.9, 0.2), Color(0.8, 0.9, 0.2)], "amount": 20, "speed": 0.4, "size": Vector2(0.05, 0.05), "up": 0.5, "life": 1.0, "light": 0.0},
	"tainted": {"kind": 3, "c": [Color(0.85, 0.4, 1.0), Color(0.6, 0.25, 0.8), Color(0.6, 0.25, 0.8)], "amount": 16, "speed": 0.3, "size": Vector2(0.05, 0.05), "up": 0.4, "life": 1.2, "light": 0.0},
	"stasis": {"kind": 3, "c": [Color(0.9, 0.9, 1.0), Color(0.8, 0.8, 1.0), Color(0.8, 0.8, 1.0)], "amount": 40, "speed": 0.05, "size": Vector2(0.04, 0.04), "up": 0.0, "life": 2.0, "light": 0.8},
	"lifted": {"kind": 3, "c": [Color(0.85, 0.7, 1.0), Color(0.7, 0.55, 1.0), Color(0.7, 0.55, 1.0)], "amount": 30, "speed": 0.6, "size": Vector2(0.04, 0.04), "up": 1.0, "life": 0.8, "light": 0.8},
}

## a blast by its load (KHazard.MINES): its tint, whether it has a fireball (and how big, of the radius), sparks, a
## smoke column (and its colour), and what it leaves on the ground (a scorch or a frost)
const BLAST_LOOK := {
	"incendiary": {"tint": Color(1.0, 0.45, 0.1), "ball": 0.36, "sparks": 160, "smoke": Color(0.2, 0.18, 0.16), "mark": "scorch"},
	"frag": {"tint": Color(1.0, 0.7, 0.35), "ball": 0.3, "sparks": 220, "smoke": Color(0.42, 0.38, 0.33), "mark": "scorch"},
	"cryo": {"tint": Color(0.55, 0.85, 1.0), "ball": 0.45, "sparks": 120, "smoke": Color(0.85, 0.92, 1.0), "mark": "frost"},
	"emp": {"tint": Color(0.5, 0.75, 1.0), "ball": 0.0, "sparks": 200, "smoke": null, "mark": ""},
	"stun": {"tint": Color(0.9, 0.92, 1.0), "ball": 0.15, "sparks": 160, "smoke": Color(0.6, 0.6, 0.62), "mark": ""},
	"gas": {"tint": Color(0.7, 0.85, 0.25), "ball": 0.0, "sparks": 0, "smoke": Color(0.62, 0.7, 0.3), "mark": ""},
	"toxic": {"tint": Color(0.55, 0.9, 0.2), "ball": 0.0, "sparks": 40, "smoke": Color(0.42, 0.62, 0.18), "mark": ""},
	"gravity": {"tint": Color(0.6, 0.35, 1.0), "ball": 0.22, "sparks": 120, "smoke": null, "mark": "", "implode": true},
	"explosive": {"tint": Color(1.0, 0.7, 0.35), "ball": 0.3, "sparks": 220, "smoke": Color(0.42, 0.38, 0.33), "mark": "scorch"},
	"freeze": {"tint": Color(0.55, 0.85, 1.0), "ball": 0.45, "sparks": 120, "smoke": Color(0.85, 0.92, 1.0), "mark": "frost"},
}

var tracked: Array = []        # [{holder, figure, stats, nodes: {effect: [particles, light]}}]
var _blasts: Array = []        # [{node, t, ball, light, ring, mark, life, look}]
var _flashes: Array = []       # [{node, t, life, kind, ...}] tracers, beams, sparks, lobs, blinks: short-lived
var _shields: Array = []       # [{holder, stats, node, mat, flash}]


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


## a particle system in the fight's look: spec {kind, c: [birth, mid, death], amount, life, speed, up, size (Vector2,
## the quad), box (emission half-extents), at (local position), spread, damping, grow (end scale), mix (blend mixed)}
static func puff(spec: Dictionary) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = int(spec["amount"])
	p.lifetime = float(spec["life"])
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = spec.get("box", Vector3(0.22, 0.6, 0.16))
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = float(spec.get("spread", 25.0))
	p.initial_velocity_min = float(spec["speed"]) * 0.5
	p.initial_velocity_max = float(spec["speed"])
	p.gravity = Vector3(0.0, float(spec["up"]), 0.0)
	p.damping_min = float(spec.get("damping", 0.0))
	p.damping_max = float(spec.get("damping", 0.0))
	var kind0 := int(spec["kind"])
	# (a flame stands up; smoke and motes turn any way)
	p.angle_min = -8.0 if kind0 == 0 else -180.0
	p.angle_max = 8.0 if kind0 == 0 else 180.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	var kind := int(spec["kind"])
	var curve := Curve.new()
	curve.max_value = 4.0
	if kind == 1:
		curve.add_point(Vector2(0.0, 0.35))
		curve.add_point(Vector2(1.0, float(spec.get("grow", 1.6))))
	elif kind == 0:
		curve.add_point(Vector2(0.0, 0.6))
		curve.add_point(Vector2(0.25, 1.0))
		curve.add_point(Vector2(1.0, 0.35))
	else:
		curve.add_point(Vector2(0.0, 1.0))
		curve.add_point(Vector2(1.0, 0.5))
	p.scale_amount_curve = curve
	var q := QuadMesh.new()
	q.size = spec["size"]
	var m := ShaderMaterial.new()
	m.shader = PUFF_MIX if bool(spec.get("mix", kind == 1)) else PUFF_ADD
	var c: Array = spec["c"]
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("c_birth", c[0])
	m.set_shader_parameter("c_mid", c[1])
	m.set_shader_parameter("c_death", c[2])
	m.set_shader_parameter("energy", float(spec.get("energy", 1.0 if kind == 0 else 1.6)))
	q.material = m
	p.mesh = q
	p.position = spec.get("at", Vector3(0.0, 1.0, 0.0))
	return p


static func set_strength(p: CPUParticles3D, k: float) -> void:
	((p.mesh as QuadMesh).material as ShaderMaterial).set_shader_parameter("strength", k)


var hold_flashes := false        # (a picture's moment: the short-lived flashes stay as they are)


func step(dt: float) -> void:
	if not hold_flashes:
		_step_flashes(dt)
	_step_shields(dt)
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
				var p := puff(spec)
				holder.add_child(p)
				var arr: Array = [p]
				if float(spec["light"]) > 0.0:
					var l := OmniLight3D.new()
					l.light_color = (spec["c"] as Array)[1]
					l.omni_range = 3.5
					l.position = Vector3(0.0, 1.1, 0.0)
					holder.add_child(l)
					arr.append(l)
				nodes[e] = arr
			if nodes.has(e):
				var arr2: Array = nodes[e]
				var p2 := arr2[0] as CPUParticles3D
				p2.emitting = lv > 0.02
				set_strength(p2, clampf(0.35 + lv, 0.0, 1.0))
				if arr2.size() > 1:
					(arr2[1] as OmniLight3D).light_energy = float(spec["light"]) * clampf(lv, 0.0, 1.0) * (0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.031) * sin(Time.get_ticks_msec() * 0.017))
		# a phased body flickers
		var fig := t["figure"] as Node3D
		# the statuses' body looks over the puffs (krator/fx/status_fx.gd; KFxSwitch "status_fx")
		if fig != null and st != null and KFxSwitch.on("status_fx"):
			KStatusFx.sync(fig, st)
		if fig != null and st != null:
			var ph := st.status.level("phased")
			fig.visible = not (ph > 0.05 and int(Time.get_ticks_msec() / 70) % 5 == 0)
	for i in range(_blasts.size() - 1, -1, -1):
		var b: Dictionary = _blasts[i]
		b["t"] = float(b["t"]) + dt
		var tt := float(b["t"])
		var r := float(b["radius"])
		var ball := b["ball"] as MeshInstance3D
		if ball != null:
			# swells fast, then slows and rises as it cools to soot
			var size := r * float(b["look"]["ball"])
			ball.scale = Vector3.ONE * size * (0.2 + 0.8 * (1.0 - exp(-tt * 10.0)) + 0.35 * tt)
			ball.position.y = size * 0.55 + tt * tt * 2.2
			var sm := ball.material_override as ShaderMaterial
			sm.set_shader_parameter("heat", clampf(1.0 - tt / 0.55, 0.0, 1.0))
			sm.set_shader_parameter("fade", clampf(1.0 - (tt - 0.3) / 0.9, 0.0, 1.0))
			ball.visible = tt < 1.2
		var ring := b["ring"] as MeshInstance3D
		var grow := 1.0 - exp(-tt * 7.0)
		if bool(b["look"].get("implode", false)):
			grow = 1.0 - grow                                   # (an implosion: the ring races in)
		ring.scale = Vector3.ONE * (0.3 + r * 1.6 * grow)
		(ring.material_override as StandardMaterial3D).albedo_color.a = clampf(1.0 - tt / 0.35, 0.0, 1.0) * 0.8
		ring.visible = tt < 0.36
		(b["light"] as OmniLight3D).light_energy = 18.0 * exp(-tt * 7.0)
		if b.get("smoke") != null and tt > 2.6:
			(b["smoke"] as CPUParticles3D).emitting = false
		var mark := b["mark"] as Decal
		if mark != null:
			mark.modulate.a = clampf(1.0 - (tt - float(b["life"]) * 0.6) / (float(b["life"]) * 0.4), 0.0, 1.0)
		if tt > float(b["life"]):
			(b["node"] as Node).queue_free()
			_blasts.remove_at(i)


static var _scorch: GradientTexture2D = null
static var _ringtex: GradientTexture2D = null


static func _radial(stops: Array) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array()
	g.colors = PackedColorArray()
	for s: Array in stops:
		g.add_point(float(s[0]), s[1])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t


## dust thrown up where debris lands (a floor piece, a column): a low billow, rolling out and settling
func dust(at: Vector3, radius: float) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var c := Color(0.6, 0.55, 0.48)
	var p := puff({"kind": 1, "c": [c, Color(c, 0.6), c.lightened(0.15)], "amount": int(clampf(radius * 10.0, 10.0, 60.0)), "life": 2.6,
		"speed": radius * 1.6, "up": 0.3, "size": Vector2(1.3, 1.3), "box": Vector3(radius * 0.4, 0.1, radius * 0.4), "at": Vector3(0.0, 0.3, 0.0),
		"spread": 180.0, "damping": radius * 1.2, "grow": 2.2})
	p.flatness = 0.85
	p.one_shot = true
	p.explosiveness = 0.85
	n.add_child(p)
	p.emitting = true
	get_tree().create_timer(3.5).timeout.connect(n.queue_free)


## a blast's look at `at`: radius its reach, linger_s how long its marks stay, load its kind (BLAST_LOOK)
func blast(at: Vector3, radius: float, linger_s: float = 6.0, load: String = "incendiary") -> void:
	var look: Dictionary = BLAST_LOOK.get(load, BLAST_LOOK["frag"])
	var tint: Color = look["tint"]
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var rec := {"node": n, "t": 0.0, "radius": radius, "look": look, "life": maxf(linger_s, 8.0), "ball": null, "mark": null}
	# the ground cracks out from it (krator/fx/ground_crack.gd; KFxSwitch "impact_crack"): glowing for fire, pale blue for
	# cold, plain stone for the rest; it holds while the blast's marks linger, then fades
	# (only a blast that marks the ground: scorch or frost, not gas, EMP or a stun)
	if KFxSwitch.on("impact_crack") and String(look.get("mark", "")) != "":
		var glow := Color(1.0, 0.42, 0.1) if load in ["incendiary", "thermite", "napalm"] else (Color(0.45, 0.8, 1.0) if String(look["mark"]) == "frost" else Color(0, 0, 0))
		KGroundCrack.spawn(self, at, clampf(radius * 0.8, 1.0, 9.0), {"glow": glow, "hold_s": clampf(linger_s * 0.5, 1.5, 6.0)})
	# the fireball
	if float(look["ball"]) > 0.0:
		var ball := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		sm.radial_segments = 48
		sm.rings = 24
		ball.mesh = sm
		var m := ShaderMaterial.new()
		m.shader = FIREBALL
		m.set_shader_parameter("tint", tint)
		m.set_shader_parameter("seed", fmod(at.x * 3.1 + at.z * 1.7, 50.0))
		ball.material_override = m
		ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(ball)
		rec["ball"] = ball
	# the flash
	var l := OmniLight3D.new()
	l.light_color = tint
	l.omni_range = radius * 3.5
	l.position = Vector3(0.0, 1.4, 0.0)
	l.shadow_enabled = true
	n.add_child(l)
	rec["light"] = l
	# the shockwave: a bright ring racing out along the ground
	if _ringtex == null:
		_ringtex = _radial([[0.0, Color(1, 1, 1, 0)], [0.72, Color(1, 1, 1, 0)], [0.88, Color(1, 1, 1, 1)], [1.0, Color(1, 1, 1, 0)]])
	var ring := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.0, 2.0)
	ring.mesh = pm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	rm.albedo_texture = _ringtex
	rm.albedo_color = Color(tint.lerp(Color.WHITE, 0.5), 0.8)
	ring.material_override = rm
	ring.position.y = 0.08
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(ring)
	rec["ring"] = ring
	# embers and sparks, thrown out and falling
	if int(look["sparks"]) > 0:
		var sp := puff({"kind": 2, "c": [Color(1.0, 0.95, 0.8), tint, tint.darkened(0.6)], "amount": int(look["sparks"]), "life": 1.3, "speed": 9.0,
			"up": -7.0, "size": Vector2(0.07, 0.07), "box": Vector3(0.3, 0.3, 0.3), "at": Vector3(0.0, 0.6, 0.0), "spread": 80.0, "damping": 2.0, "energy": 2.2})
		sp.one_shot = true
		sp.explosiveness = 0.95
		n.add_child(sp)
		sp.emitting = true
	# the dust skirt: low billows rolling out along the ground
	var smoke_c: Variant = look["smoke"]
	var skirt_c: Color = (smoke_c as Color).lerp(Color(0.55, 0.5, 0.44), 0.5) if smoke_c != null else Color(0.55, 0.5, 0.44)
	var skirt := puff({"kind": 1, "c": [skirt_c, Color(skirt_c, 0.55), skirt_c.lightened(0.15)], "amount": 36, "life": 2.4, "speed": radius * 2.4,
		"up": 0.4, "size": Vector2(1.1, 1.1), "box": Vector3(0.4, 0.05, 0.4), "at": Vector3(0.0, 0.25, 0.0), "spread": 88.0, "damping": radius * 1.6, "grow": 2.6})
	skirt.direction = Vector3(1.0, 0.05, 0.0)
	skirt.spread = 180.0
	skirt.flatness = 0.92
	skirt.one_shot = true
	skirt.explosiveness = 0.9
	n.add_child(skirt)
	skirt.emitting = true
	# the column: smoke (or gas, or frost mist) rising after the fireball
	if smoke_c != null:
		var sc: Color = smoke_c
		var col := puff({"kind": 1, "c": [sc.lightened(0.1), Color(sc, 0.7 if load != "gas" else 0.5), sc.lightened(0.35)], "amount": 44,
			"life": 4.5, "speed": 1.6, "up": 1.6 if load != "gas" else 0.15, "size": Vector2(1.6, 1.6), "box": Vector3(radius * 0.25, 0.4, radius * 0.25),
			"at": Vector3(0.0, 1.2, 0.0), "spread": 30.0, "damping": 0.3, "grow": 2.4 if load != "gas" else 3.2})
		n.add_child(col)
		rec["smoke"] = col
	# what it leaves on the ground: a scorch, or a frost
	if String(look["mark"]) != "":
		if _scorch == null:
			_scorch = _radial([[0.0, Color(1, 1, 1, 0.92)], [0.45, Color(1, 1, 1, 0.75)], [0.8, Color(1, 1, 1, 0.25)], [1.0, Color(1, 1, 1, 0)]])
		var d := Decal.new()
		d.size = Vector3(radius * 1.4, 2.0, radius * 1.4)
		d.texture_albedo = _scorch
		if String(look["mark"]) == "scorch":
			d.modulate = Color(0.06, 0.05, 0.04, 1.0)
		else:
			# (frost: blue-white and faintly lit, so it reads on pale ground as well as dark)
			d.modulate = Color(0.62, 0.8, 1.0, 1.0)
			d.texture_emission = _scorch
			d.emission_energy = 0.8
		d.position.y = 0.4
		n.add_child(d)
		rec["mark"] = d
	_blasts.append(rec)



# ---- arms: tracers, sparks, grenades in the air, beams, blinks, shields (krator/combat/kcombat_arms.gd) ----

static func _glow_mat(c: Color, a: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(c, a)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## a thin glowing rod from a to b (a tracer's streak, a beam's core)
func _rod(a: Vector3, b: Vector3, width: float, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = width
	cm.bottom_radius = width
	cm.height = maxf(0.01, a.distance_to(b))
	cm.radial_segments = 8
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = _glow_mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = (a + b) * 0.5
	var d := (b - a).normalized()
	if absf(d.dot(Vector3.UP)) < 0.999:
		mi.global_basis = Basis(Quaternion(Vector3.UP, d))
	return mi


## a round's streak, quick and short, from the muzzle to where it went
func tracer(a: Vector3, b: Vector3, c: Color) -> void:
	var L := a.distance_to(b)
	var seg := minf(2.5, L * 0.4)
	var mi := _rod(a, a + (b - a).normalized() * seg, 0.018, c.lightened(0.3))
	_flashes.append({"node": mi, "t": 0.0, "life": maxf(0.06, L / 260.0), "kind": "tracer", "a": a, "b": b, "seg": seg})


## a gun's flash at its mouth, from Binbun's Muzzle Flash VFX (CC0, vendored at res://addons/binbun_vfx, LICENSES.md):
## a family by the weapon (MUZZLE: the pack's folder, a scale, and whether a supporter flare goes with it); one of its
## six variants each shot. `dir` is the way the round goes. Gives the flash's node, or null when the "muzzle" switch is
## off. Only MUZZLE_LIGHTS flashes at once light their surroundings (the light is most of a flash's cost).
const MUZZLE_ROOT := "res://addons/binbun_vfx/muzzle_flash/effects/"
const MUZZLE := {
	"pistol": ["short_flash", 0.45, false], "rifle": ["muzzle_flash", 0.6, false], "flintlock": ["big_flash", 0.75, true],
	"cannon": ["big_flash", 1.7, true], "launcher": ["wide_flash", 1.0, false],
}
const MUZZLE_LIGHTS := 4
const MUZZLE_FLARES := ["res://addons/binbun_vfx/flare/flare_01.png", "res://addons/binbun_vfx/flare/flare_02.png",
	"res://addons/binbun_vfx/flare/flare_03.png", "res://addons/binbun_vfx/flare/flare_04.png"]
static var _muzzle_scenes := {}   # path -> PackedScene
var _muzzle_n := 0


## the family a weapon's flash is drawn from (a weapon not listed fires a rifle's)
static func muzzle_family(weapon_id: String) -> String:
	for k: String in MUZZLE:
		if weapon_id.contains(k):
			return k
	return "rifle"


func muzzle(at: Vector3, dir: Vector3, family := "rifle", variant := -1) -> Node3D:
	if not KFxSwitch.on("muzzle") or dir.length_squared() < 1e-8:
		return null
	var row: Array = MUZZLE.get(family, MUZZLE["rifle"])
	_muzzle_n += 1
	var v := (variant if variant >= 0 else _muzzle_n) % 6 + 1
	var path := "%s%s/%s_%02d.tscn" % [MUZZLE_ROOT, row[0], row[0], v]
	if not _muzzle_scenes.has(path):
		_muzzle_scenes[path] = load(path) if ResourceLoader.exists(path) else null
	var ps: PackedScene = _muzzle_scenes[path]
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	n.set("one_shot", true)       # (the pack's controller loops its flash unless it is told it is one shot)
	var lit := 0
	for f: Dictionary in _flashes:
		if String(f["kind"]) == "muzzle" and bool(f["lit"]):
			lit += 1
	n.set("light_enable", lit < MUZZLE_LIGHTS)
	add_child(n)
	# the pack's flash points along its +X
	var d := dir.normalized()
	var up := Vector3.UP if absf(d.dot(Vector3.UP)) < 0.98 else Vector3.FORWARD
	var y := (up - d * up.dot(d)).normalized()
	n.global_transform = Transform3D(Basis(d, y, d.cross(y)).scaled(Vector3.ONE * float(row[1])), at)
	var flare: MeshInstance3D = null
	if bool(row[2]):
		flare = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * 2.4 * float(row[1])
		flare.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.no_depth_test = false
		m.albedo_texture = load(MUZZLE_FLARES[v % MUZZLE_FLARES.size()])
		m.albedo_color = Color(1.0, 0.78, 0.45)
		flare.material_override = m
		flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(flare)
		flare.global_position = at + d * 0.25 * float(row[1])
	_flashes.append({"node": n, "t": 0.0, "life": 0.35, "kind": "muzzle", "lit": lit < MUZZLE_LIGHTS, "flare": flare})
	return n


## where a round strikes: a spray of sparks
func spark(at: Vector3, c: Color) -> void:
	var p := puff({"kind": 2, "c": [Color(1, 1, 1), c, c.darkened(0.5)], "amount": 18, "life": 0.35, "speed": 4.0, "up": -6.0, "size": Vector2(0.04, 0.04),
		"box": Vector3(0.05, 0.05, 0.05), "at": Vector3.ZERO, "spread": 180.0, "energy": 2.5})
	p.one_shot = true
	p.explosiveness = 1.0
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	n.add_child(p)
	p.emitting = true
	_flashes.append({"node": n, "t": 0.0, "life": 0.6, "kind": "spark"})


## a grenade in the air: a small dark ball on its arc, for its flight
func lob(a: Vector3, b: Vector3, flight: float) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.18, 0.2, 0.16)
	mi.material_override = m
	add_child(mi)
	mi.global_position = a
	_flashes.append({"node": mi, "t": 0.0, "life": flight, "kind": "lob", "a": a, "b": b})


## an artifact's ray: a core and a softer sheath, flickering, and a glow at both ends
func beam(a: Vector3, b: Vector3, c: Color, width: float, dur: float) -> void:
	var n := Node3D.new()
	add_child(n)
	var core := _rod(a, b, width * 0.35, c.lightened(0.6))
	var sheath := _rod(a, b, width, c)
	core.reparent(n)
	sheath.reparent(n)
	for at: Vector3 in [a, b]:
		var l := OmniLight3D.new()
		l.light_color = c
		l.omni_range = 3.0
		l.light_energy = 3.0
		n.add_child(l)
		l.global_position = at
	var hit := puff({"kind": 3, "c": [c.lightened(0.5), c, c], "amount": 24, "life": 0.4, "speed": 1.5, "up": 0.5, "size": Vector2(0.08, 0.08),
		"box": Vector3(0.15, 0.25, 0.15), "at": Vector3.ZERO, "spread": 180.0, "energy": 2.0})
	n.add_child(hit)
	hit.global_position = b
	_flashes.append({"node": n, "t": 0.0, "life": dur, "kind": "beam", "sheath": sheath, "core": core})


## a teleport's flash: a column of light and motes, gone in a moment
func blink(at: Vector3, c: Color) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var col := _rod(at, at + Vector3(0.0, 2.2, 0.0), 0.45, c)
	col.reparent(n)
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 6.0
	l.omni_range = 5.0
	l.position = Vector3(0.0, 1.1, 0.0)
	n.add_child(l)
	var p := puff({"kind": 3, "c": [c.lightened(0.5), c, c], "amount": 60, "life": 0.7, "speed": 2.5, "up": 1.0, "size": Vector2(0.07, 0.07),
		"box": Vector3(0.3, 0.9, 0.3), "at": Vector3(0.0, 1.0, 0.0), "spread": 180.0, "energy": 2.2})
	p.one_shot = true
	p.explosiveness = 0.9
	n.add_child(p)
	p.emitting = true
	_flashes.append({"node": n, "t": 0.0, "life": 0.8, "kind": "blink", "col": col, "light": l})


## an arc caster's lightning: a jagged bolt through each struck body in turn, re-forking as it flickers, a glow on each
func bolt(points: Array, c: Color, dur: float = 0.35) -> void:
	var n := Node3D.new()
	add_child(n)
	var rods := Node3D.new()
	n.add_child(rods)
	for k in range(1, points.size()):
		var l := OmniLight3D.new()
		l.light_color = c
		l.light_energy = 5.0
		l.omni_range = 3.5
		n.add_child(l)
		l.global_position = points[k]
		var p := puff({"kind": 2, "c": [Color(1, 1, 1), c, c.darkened(0.4)], "amount": 20, "life": 0.3, "speed": 3.5, "up": -4.0, "size": Vector2(0.04, 0.04),
			"box": Vector3(0.1, 0.3, 0.1), "at": Vector3.ZERO, "spread": 180.0, "energy": 3.0})
		p.one_shot = true
		p.explosiveness = 1.0
		n.add_child(p)
		p.global_position = points[k]
		p.emitting = true
	var f := {"node": n, "t": 0.0, "life": dur, "kind": "bolt", "points": points.duplicate(), "rods": rods, "c": c, "next": 0.0}
	_jag(f)
	_flashes.append(f)


func _jag(f: Dictionary) -> void:
	var rods := f["rods"] as Node3D
	for ch in rods.get_children():
		ch.queue_free()
	var pts: Array = f["points"]
	var c: Color = f["c"]
	for k in range(1, pts.size()):
		var a: Vector3 = pts[k - 1]
		var b: Vector3 = pts[k]
		var segs := clampi(int(a.distance_to(b) / 0.4), 4, 24)
		var prev := a
		for s in segs:
			var u := float(s + 1) / float(segs)
			var q := a.lerp(b, u)
			if s < segs - 1:
				q += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.32
			var core := _rod(prev, q, 0.014, c.lightened(0.8))
			core.reparent(rods)
			var glow := _rod(prev, q, 0.045, c)
			(glow.material_override as StandardMaterial3D).albedo_color.a = 0.5
			glow.material_override.set_meta("a0", 0.5)
			glow.reparent(rods)
			# (now and then a short fork off the line)
			if randf() < 0.25:
				var fk := _rod(q, q + Vector3(randf_range(-1, 1), randf_range(-0.6, 0.4), randf_range(-1, 1)) * 0.6, 0.015, c.lightened(0.4))
				fk.reparent(rods)
			prev = q


## a grappling claw: a line from the thrower's hand to its mark, flying out, biting, and following both as it reels
func cable(a: Vector3, b: Vector3, dur: float, c: Color, from_node: Node3D = null, to_node: Node3D = null) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.012
	cm.bottom_radius = 0.012
	cm.height = 1.0
	cm.radial_segments = 6
	cm.rings = 1
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = c.darkened(0.3)
	m.metallic = 0.8
	m.roughness = 0.35
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := Node3D.new()
	add_child(n)
	n.add_child(mi)
	var claw := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(0.16, 0.2, 0.16)
	claw.mesh = pm
	claw.material_override = m
	n.add_child(claw)
	_flashes.append({"node": n, "t": 0.0, "life": dur, "kind": "cable", "a": a, "b": b, "from": from_node, "to": to_node, "claw": claw, "line": mi})


func _span(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var L := maxf(0.01, d.length())
	var bas := Basis(Quaternion(Vector3.UP, d / L)) if absf((d / L).dot(Vector3.UP)) < 0.999 else Basis()
	mi.global_transform = Transform3D(bas * Basis.from_scale(Vector3(1.0, L, 1.0)), (a + b) * 0.5)


func _step_flashes(dt: float) -> void:
	for i in range(_flashes.size() - 1, -1, -1):
		var f: Dictionary = _flashes[i]
		f["t"] = float(f["t"]) + dt
		var u := clampf(float(f["t"]) / float(f["life"]), 0.0, 1.0)
		var n := f["node"] as Node3D
		if not is_instance_valid(n):
			_flashes.remove_at(i)
			continue
		match String(f["kind"]):
			"tracer":
				var a: Vector3 = f["a"]
				var b: Vector3 = f["b"]
				var d := (b - a).normalized()
				n.global_position = a.lerp(b, u) - d * float(f["seg"]) * 0.5
			"lob":
				var a2: Vector3 = f["a"]
				var b2: Vector3 = f["b"]
				n.global_position = a2.lerp(b2, u) + Vector3(0.0, 4.0 * u * (1.0 - u) * maxf(2.0, a2.distance_to(b2) * 0.25), 0.0)
			"beam":
				var fl := 0.7 + 0.3 * sin(float(f["t"]) * 80.0)
				((f["sheath"] as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = (1.0 - u) * 0.55 * fl
				((f["core"] as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = (1.0 - u * u) * fl
			"reveal":
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 0.5 * (1.0 - u) * (0.6 + 0.4 * sin(float(f["t"]) * 6.0))
			"blink":
				((f["col"] as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 1.0 - u
				(f["light"] as OmniLight3D).light_energy = 6.0 * (1.0 - u)
			"bolt":
				if float(f["t"]) >= float(f["next"]) and u < 0.85:
					f["next"] = float(f["t"]) + 0.05
					_jag(f)
				# (it flickers in brightness, never out)
				var fl2 := (0.65 + 0.35 * sin(float(f["t"]) * 90.0)) * (1.0 - u * u)
				for r2 in (f["rods"] as Node3D).get_children():
					var mt := (r2 as MeshInstance3D).material_override as StandardMaterial3D
					mt.albedo_color.a = fl2 * float(mt.get_meta("a0", 1.0))
				for ch in n.get_children():
					if ch is OmniLight3D:
						(ch as OmniLight3D).light_energy = 5.0 * (1.0 - u)
			"cable":
				var fa: Vector3 = f["a"]
				var fb: Vector3 = f["b"]
				if is_instance_valid(f["from"]):
					fa = ((f["from"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0)
				if is_instance_valid(f["to"]):
					fb = ((f["to"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.1, 0.0)
				# out in the first eighth of a second, then taut between the two as it reels
				var tip := fa.lerp(fb, clampf(float(f["t"]) / 0.12, 0.0, 1.0))
				_span(f["line"] as MeshInstance3D, fa, tip)
				(f["claw"] as Node3D).global_position = tip
			"muzzle":
				var fm = f["flare"]
				if fm != null and is_instance_valid(fm):
					((fm as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = clampf(1.0 - u * 2.5, 0.0, 1.0)
		if u >= 1.0:
			if String(f["kind"]) == "muzzle" and f["flare"] != null and is_instance_valid(f["flare"]):
				(f["flare"] as Node3D).queue_free()
			n.queue_free()
			_flashes.remove_at(i)


## a fighter's shield: a bubble round it, faint while whole, flaring where it is struck, gone when down
func shield(holder: Node3D, st: KCombatStats, c: Color) -> void:
	for sh: Dictionary in _shields:
		if sh["holder"] == holder:
			return
	if KFxSwitch.on("shield"):
		# KShield (krator/fx/shield.gd): the hex bubble, rising when raised, rippling where a blow meets it. The blow's
		# origin is the stats' meta `k_threat_from`, set by whoever struck (kparty_combat._use, the director's contact)
		var ks := KShield.make(holder, 1.15, {"color": c, "center_y": 1.0})
		ks.raise(0.35)
		var rec_k := {"holder": holder, "stats": st, "node": ks, "mat": null, "flash": 0.0, "c": c, "k": true, "up": true}
		st.shield_hit.connect(func(_a: float, _l: float) -> void:
			if is_instance_valid(ks):
				ks.hit_from(st.get_meta("k_threat_from", ks.global_position + Vector3(0.0, 0.0, 1.0)) as Vector3))
		_shields.append(rec_k)
		return
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.2
	mi.mesh = sm
	var m := _glow_mat(c, 0.08)
	m.rim_enabled = true
	mi.material_override = m
	mi.position = Vector3(0.0, 1.0, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)
	var rec := {"holder": holder, "stats": st, "node": mi, "mat": m, "flash": 0.0, "c": c}
	st.shield_hit.connect(func(_a: float, _l: float) -> void: rec["flash"] = 1.0)
	_shields.append(rec)


func _step_shields(dt: float) -> void:
	for i in range(_shields.size() - 1, -1, -1):
		var sh: Dictionary = _shields[i]
		var mi := sh["node"] as MeshInstance3D
		if not is_instance_valid(mi):
			_shields.remove_at(i)
			continue
		var st := sh["stats"] as KCombatStats
		var frac := st.shield / maxf(1.0, st.shield_max)
		if sh.get("k", false):
			# the KShield: lowered when the shield is spent, raised again as it comes back
			var ks := mi as KShield
			var up := frac > 0.01
			if up != bool(sh["up"]):
				sh["up"] = up
				if up:
					ks.visible = true
					ks.raise(0.35)
				else:
					ks.lower(0.25).tween_callback(func() -> void: ks.visible = false)
			ks.mat.set_shader_parameter("energy", 0.6 + 0.6 * frac)
			continue
		sh["flash"] = maxf(0.0, float(sh["flash"]) - dt * 3.0)
		mi.visible = frac > 0.01
		var c: Color = sh["c"]
		(sh["mat"] as StandardMaterial3D).albedo_color = Color(c.lerp(Color.WHITE, float(sh["flash"]) * 0.5), 0.05 + 0.08 * frac + 0.45 * float(sh["flash"]))
		mi.scale = Vector3.ONE * (1.0 + 0.04 * sin(Time.get_ticks_msec() * 0.006))



## a hidden thing spotted: a faint ring pulsing on the ground where it lies (a buried Stalker's sand)
func reveal(at: Vector3, radius: float) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = radius - 0.12
	tm.outer_radius = radius
	mi.mesh = tm
	mi.material_override = _glow_mat(Color(1.0, 0.25, 0.15), 0.5)
	add_child(mi)
	mi.global_position = at + Vector3(0.0, 0.05, 0.0)
	_flashes.append({"node": mi, "t": 0.0, "life": 6.0, "kind": "reveal"})
