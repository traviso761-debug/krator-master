class_name KHazardLook
extends RefCounted
## What a hazard record looks like in the world (core/hazard's `tell`, drawn): its ground (molten crust, embers, rime, a
## stain: hazard_ground.gdshader over the footprint, feathered at its rim), what rises off it (flame tongues, a gas's
## billows, frost mist, motes: KCombatFx.puff), and a light for the hot ones. KHazardSet makes one per record when its
## `looks` is on and moves each with the record's state (a vent between puffs is dark).
##
##   var n := KHazardLook.build(rec)      a Node3D at the record's local origin (the Area3D's child)
##   KHazardLook.update(n, k)             k: the record's state k now (0..1)

const GROUND := preload("res://krator/hazard/hazard_ground.gdshader")

## by kind: ground look (-1 none, 0 molten, 1 embers, 2 frost, 3 stain), what rises (flame, gas, mist, motes, none),
## the tint, and a light's energy
const KIND_LOOK := {
	"lava": {"ground": 0, "rise": "flame", "tint": Color(1.0, 0.4, 0.06), "light": 3.0, "rise_k": 0.25},
	"fire": {"ground": 1, "rise": "flame", "tint": Color(1.0, 0.45, 0.08), "light": 3.0, "rise_k": 1.0},
	"heat": {"ground": 1, "rise": "flame", "tint": Color(1.0, 0.42, 0.06), "light": 2.2, "rise_k": 0.8},
	"gas": {"ground": 3, "rise": "gas", "tint": Color(0.72, 0.8, 0.3), "light": 0.0},
	"cold": {"ground": 2, "rise": "mist", "tint": Color(0.85, 0.93, 1.0), "light": 0.0},
	"slip": {"ground": 2, "rise": "", "tint": Color(0.85, 0.93, 1.0), "light": 0.0},
	"acid": {"ground": 3, "rise": "motes", "tint": Color(0.6, 0.95, 0.2), "light": 0.0},
	"poison": {"ground": 3, "rise": "motes", "tint": Color(0.6, 0.3, 0.75), "light": 0.0},
	"rad": {"ground": -1, "rise": "motes", "tint": Color(0.6, 1.0, 0.3), "light": 0.6},
	"time": {"ground": -1, "rise": "motes", "tint": Color(0.75, 0.6, 1.0), "light": 0.5},
	"phase": {"ground": -1, "rise": "motes", "tint": Color(0.45, 0.95, 1.0), "light": 0.6},
	"taint": {"ground": 3, "rise": "motes", "tint": Color(0.6, 0.25, 0.75), "light": 0.0},
	"gravity": {"ground": -1, "rise": "motes", "tint": Color(0.5, 0.45, 0.8), "light": 0.0},
}


## the footprint's outline in the record's local x, z (a disc for cyl and sphere)
static func outline(s: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	match String(s["type"]):
		"box":
			var w := float(s["w"]) / 2.0
			var d := float(s["d"]) / 2.0
			for c: Vector2 in [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)]:
				out.append(c)
		"poly":
			for p_v: Variant in s["pts"]:
				out.append(Vector2(float(p_v[0]), float(p_v[1])))
		_:
			var r := float(s["r"])
			for i in 48:
				var a := TAU * float(i) / 48.0
				out.append(Vector2(cos(a), sin(a)) * r)
	return out


## a fan over the outline, UV.x the rim fraction (0 the middle .. 1 the edge), with a ring at .8 for the feather.
## `drape` (optional): Callable(x, z) -> the ground's y under the record's local x, z: each vertex is laid 4 cm above
## it, so a footprint on sloped ground is not cut by it into hard straight edges. Without it, flat at y
static func ground_mesh(s: Dictionary, y: float, drape: Callable = Callable()) -> ArrayMesh:
	var P := outline(s)
	var c := Vector2.ZERO
	for p: Vector2 in P:
		c += p
	c /= maxf(1.0, float(P.size()))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := P.size()
	for i in n:
		var a := P[i]
		var b := P[(i + 1) % n]
		var a8 := c + (a - c) * 0.8
		var b8 := c + (b - c) * 0.8
		var tris := [[c, 0.0, b8, 0.8, a8, 0.8], [a8, 0.8, b8, 0.8, b, 1.0], [a8, 0.8, b, 1.0, a, 1.0]]
		for tri: Array in tris:
			for k in 3:
				var v: Vector2 = tri[k * 2]
				st.set_uv(Vector2(float(tri[k * 2 + 1]), 0.0))
				var vy := float(drape.call(v.x, v.y)) + 0.04 if drape.is_valid() else y
				st.add_vertex(Vector3(v.x, vy, v.y))
	return st.commit()


static func _area(s: Dictionary) -> float:
	match String(s["type"]):
		"box":
			return float(s["w"]) * float(s["d"])
		"poly":
			var P := outline(s)
			var a := 0.0
			for i in P.size():
				a += P[i].cross(P[(i + 1) % P.size()])
			return absf(a) * 0.5
		_:
			return PI * float(s["r"]) * float(s["r"])


## a record's look, or null when its kind has none (`drape`: as ground_mesh's)
static func build(rec: Dictionary, drape: Callable = Callable()) -> Node3D:
	var h := KHazard.of(rec)
	var kind := String(h.get("kind", ""))
	if not KIND_LOOK.has(kind):
		return null
	var L: Dictionary = KIND_LOOK[kind]
	var s := KHazard.shape(rec)
	var y0 := float(KHazard._d(s.get("y0"), 0.0))
	var root := Node3D.new()
	root.name = "Look"
	var tint: Color = L["tint"]
	if int(L["ground"]) >= 0 and String(s["type"]) != "sphere":
		var g := MeshInstance3D.new()
		g.name = "Ground"
		g.mesh = ground_mesh(s, maxf(y0, 0.0) + 0.03, drape if y0 <= 0.0 else Callable())   # (a raised record, on a roof or a deck, stays flat)
		var m := ShaderMaterial.new()
		m.shader = GROUND
		m.set_shader_parameter("look", int(L["ground"]))
		m.set_shader_parameter("tint", tint)
		g.material_override = m
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(g)
	var area := _area(s)
	var rr := sqrt(area / PI)
	var box := Vector3(rr * 0.8, 0.05, rr * 0.8) if String(s["type"]) in ["cyl", "sphere"] else Vector3(float(s.get("w", rr * 2.0)) * 0.42, 0.05, float(s.get("d", rr * 2.0)) * 0.42)
	var p: CPUParticles3D = null
	match String(L["rise"]):
		"flame":
			p = KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": clampi(int(area * 7.0 * float(L["rise_k"])), 16, 260), "life": 0.7, "speed": 0.6,
				"up": 2.4, "size": Vector2(0.34, 0.55), "box": box, "at": Vector3(0.0, maxf(y0, 0.0) + 0.25, 0.0), "spread": 12.0})
		"gas":
			var gy := y0 + float(s.get("r", 1.0)) * 0.5 if String(s["type"]) == "sphere" else y0 + 0.6
			p = KCombatFx.puff({"kind": 1, "c": [tint.lightened(0.1), Color(tint, 0.35), tint.lightened(0.25)], "amount": clampi(int(area * 1.6), 10, 90), "life": 5.0,
				"speed": 0.25, "up": 0.03, "size": Vector2(1.5, 1.5), "box": box + Vector3(0.0, 0.5, 0.0), "at": Vector3(0.0, gy, 0.0), "spread": 180.0, "grow": 1.8})
		"mist":
			p = KCombatFx.puff({"kind": 1, "c": [Color(0.92, 0.96, 1.0), Color(0.92, 0.96, 1.0, 0.25), Color(0.95, 0.97, 1.0)], "amount": clampi(int(area * 0.8), 6, 50), "life": 4.0,
				"speed": 0.2, "up": 0.02, "size": Vector2(1.2, 0.6), "box": box, "at": Vector3(0.0, 0.25, 0.0), "spread": 180.0, "grow": 1.5})
		"motes":
			p = KCombatFx.puff({"kind": 3, "c": [tint.lightened(0.2), tint, tint], "amount": clampi(int(area * 3.0), 12, 160), "life": 1.8, "speed": 0.2,
				"up": 0.35, "size": Vector2(0.06, 0.06), "box": box + Vector3(0.0, 0.8, 0.0), "at": Vector3(0.0, 1.0, 0.0), "spread": 180.0})
	if p != null:
		p.name = "Rise"
		root.add_child(p)
	if float(L["light"]) > 0.0:
		var l := OmniLight3D.new()
		l.name = "Light"
		l.light_color = tint
		l.omni_range = rr * 2.2 + 3.0
		l.position = Vector3(0.0, 1.2, 0.0)
		l.light_energy = float(L["light"])
		l.set_meta("energy", float(L["light"]))
		root.add_child(l)
	return root


## move a look with its record's state: k 0 dark and still, 1 at full
static func update(n: Node3D, k: float) -> void:
	if n == null:
		return
	var g := n.get_node_or_null("Ground") as MeshInstance3D
	if g != null:
		(g.material_override as ShaderMaterial).set_shader_parameter("heat", k)
	var p := n.get_node_or_null("Rise") as CPUParticles3D
	if p != null:
		p.emitting = k > 0.02
		KCombatFx.set_strength(p, clampf(0.25 + k, 0.0, 1.0))
	var l := n.get_node_or_null("Light") as OmniLight3D
	if l != null:
		l.light_energy = float(l.get_meta("energy")) * k * (0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.023))
