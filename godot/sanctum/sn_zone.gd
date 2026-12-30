extends Node3D
## ONE ZONE OF THE WALK (2026-12-23): its kit (sn_kit.gd) in its own frame, its lights, its light bake, its reflections, what stands
## in it and what moves in it. A builder script (sn_z_<id>.gd, `static func build(z)`) composes it; the host (sanctum.gd) shows it.
## Every zone draws on its OWN RENDER LAYER and its lamps light that layer only, so no unshadowed lamp ever shines through a wall
## into the next room (the leak every multi-room interior in this repo has met); the sun and the people are on every layer.

const Kit := preload("res://sanctum/sn_kit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")
const PARTS := preload("res://sanctum/sn_parts.gd")
const Things := preload("res://sanctum/sn_things.gd")

var id := ""
var spec := {}
var k: Kit = null
var mats: Object = null
var host: Node = null
var body: StaticBody3D = null
var bit := 0                     # the zone's render layer, 1..18
var lamps: Array = []            # its Light3Ds
var probes: Array = []
var gi: VoxelGI = null
var gi_spec := {}                # {c, s, sub, interior, energy, bias, nbias[, yaw]}
var gi_more: Array = []          # ... and further boxes, where a zone's rooms lie on more than one axis
var ticks: Array = []            # Callable(dt), called while the zone is seen
var pticks: Array = []           # ... and on the physics clock, before the walker's step (what carries people)
var props: Array = []            # {key, x, y, z, ry, s}: catalogue pieces, placed by the host
var figures: Array = []          # {glb, pos, ry, h, solid}: statues, stations, servitors
var uses: Array = []             # what a person can do here: {pos, r, prompt, sub, act, title, body}
var leans: Array = []            # where an eye gets to by leaning out over a rail (lean)
var doors: Array = []
var cuts := {}                   # the shapes of what a hand can touch, cut out of the kit before it is spent (sn_things.gd)
var kept: Kit = null             # (the kit itself, when a tool has asked for it: Things.keep)
var stats := {}
var cast_only: Array = []        # [Transform3D, Vector3 size]: walls the sun must not pass, drawn as shadow only
var bake_only: Array = []        # [Transform3D, Vector3 size, key]: solids the bake must know (parts are drawn by MultiMesh)


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	id = p_id
	name = "Z_" + id
	transform = xform
	mats = p_mats
	host = p_host
	bit = p_bit
	spec = Plan.ZONES.get(id, {})
	k = Kit.new()


func layers() -> int:
	return 1 << bit


func finish(static_root: Node3D) -> void:
	body = StaticBody3D.new()
	body.name = "Body_" + id
	body.transform = transform
	static_root.add_child(body)
	var folded: Array = []      # (the lamps whose shadow the engine folds: what stands before one is laid in small pieces. sn_kit.gd, `fit`)
	for l: Light3D in lamps:
		if l.shadow_enabled and KFxSwitch.on("sn_folds"):
			if l is AreaLight3D:
				folded.append([l.position, (l as AreaLight3D).area_range, -l.basis.z])
			elif l is OmniLight3D and (l as OmniLight3D).omni_shadow_mode == OmniLight3D.SHADOW_DUAL_PARABOLOID:
				folded.append([l.position, (l as OmniLight3D).omni_range, Vector3.ZERO])
	Things.cut(self)
	if Things.keep:
		kept = k
	stats = k.build(self, mats, body, layers(), folded)
	for c: Array in cast_only:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = c[1]
		mi.mesh = bm
		mi.transform = c[0]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.layers = layers()
		add_child(mi)
	k = null


# ------------------------------------------------------------------ light
## (most lamps have no shadow, and light what is in their reach whatever stands between: the next room too. tests/sanctum_walk_test.gd --part=lamps finds
## those that shine through a wall: such a one gets `shadow`, or a shorter reach. `stands`: what it stands for, if that is no lamp but a whole lit
## floor or a pool, which has no one place for a shadow to be thrown from: it is listed there and not asked)
func _lamp(l: Light3D, col: Color, e: float, o: Dictionary) -> void:
	l.light_color = col
	l.light_energy = e
	l.shadow_enabled = o.get("shadow", false)
	l.light_cull_mask = layers() | (1 << 19)
	l.shadow_caster_mask = o.get("casts", l.light_cull_mask)      # (the star's own cornices stand in the way of every window's sun; a room has blockers of its own)
	l.light_specular = o.get("spec", 0.5)
	l.light_size = o.get("size", 0.0)
	l.light_volumetric_fog_energy = o.get("fog", 1.0)
	l.light_indirect_energy = o.get("gi", 1.0)
	l.light_bake_mode = Light3D.BAKE_STATIC if not o.get("live", false) else Light3D.BAKE_DYNAMIC
	if o.get("nogi", false):
		l.light_bake_mode = Light3D.BAKE_DISABLED
	l.shadow_bias = o.get("bias", 0.04)
	l.shadow_normal_bias = o.get("nbias", 1.2)
	l.shadow_blur = o.get("blur", 1.0)
	if o.has("far"):
		l.distance_fade_enabled = true
		l.distance_fade_begin = o["far"]
		l.distance_fade_length = float(o["far"]) * 0.3
		l.distance_fade_shadow = float(o["far"]) * 0.8
	l.set_meta("e", e)
	if o.has("stands"):
		l.set_meta("stands", o["stands"])
	if o.has("name"):
		l.name = o["name"]
	add_child(l)
	lamps.append(l)


func omni(p: Vector3, col: Color, e: float, r: float, o := {}) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.omni_range = r
	l.omni_attenuation = o.get("att", 1.4)
	l.omni_shadow_mode = OmniLight3D.SHADOW_CUBE if o.get("cube", false) else OmniLight3D.SHADOW_DUAL_PARABOLOID
	_lamp(l, col, e, o)
	return l


## (`att` 0: a lamp far away that stands for the sun. Three things make it one: the host's shadow atlas keeps 32 bits of depth (sanctum.gd
## `_deep`; at 16 its own wall cuts it off along a ruled line); its cone is no wider than the windows it is for, since a shadow map is
## 2048 across however much it covers; and `soft`: half the width of a shadow's edge where the lamp is aimed, in metres (the sun's: 0.0047 of
## the way from the window's edge to the floor). One cannot give a spot the sun's own `size` and leave the rest to the engine: it means to widen an
## edge with the distance between what throws it and where it falls, but in its spot lamps (4.7.2) a "1 -" was lost when depth was turned round,
## and every edge comes out size x blur x (distance / reach)^3 wide, near its wall as far from it. The sun's size made that a quarter of a metre
## on either side: no window had a shape on any floor, and where the light was to fade it was sown with dots)
## (And the two biases, of any lamp that is far or narrow. The engine looks a surface's shadow up at a point lifted off it by distance x `nbias` /
## 100, as if every cone were a right angle wide, and forgives a blocker that is within 0.4 x distance x `bias` before it. From 150 m, through a
## cone of four degrees, that made 1.2 m of the one and 1.8 m of the other: shadows let go of the chairs that threw them, and the sun came
## through a wall 1.4 m thick to lie as a dotted line on a post behind it. So here `nbias` is measured in the lamp's own cone, and `bias` is
## what it would be from ten metres: 4 x it, in metres)
func spot(p: Vector3, to: Vector3, col: Color, e: float, r: float, ang: float, o := {}) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.spot_range = r
	l.spot_angle = ang
	l.spot_attenuation = o.get("att", 1.0)
	l.spot_angle_attenuation = o.get("edge", 1.0)
	var d := (to - p).normalized()
	l.transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.FORWARD), p)
	_lamp(l, col, e, o)
	if o.has("soft") and KFxSwitch.on("sn_sunedge"):
		l.light_size = float(o["soft"]) / (l.shadow_blur * pow(p.distance_to(to) / r, 3.0))
	if KFxSwitch.on("sn_sunbias"):
		l.shadow_normal_bias *= minf(1.0, tan(deg_to_rad(ang)))
		l.shadow_bias *= minf(1.0, 10.0 / p.distance_to(to))
	return l


## THE SUN IN A ROOM'S AIR (sn_shaft.gdshader). The engine's fog cannot tell a wall from a window when the lamp is 150 m off: a sun with `fog` lit the
## air of every room inside its cone, the shuttered ones too, and they stood in brown soup. So a sun lights nothing in the fog, and what it
## would have lit is drawn here, window by window. `fr`: axes in the windows' own wall (x along it, y up, z out toward the sun; the origin on its
## inner face), in the zone; wins: [middle, width, sill, height, how much of that is a stepped head, in how many steps, (from x, to x: where its
## light may be)]; lo and hi: the room, in the zone. `k`: how thick its air is; `thick`: the wall; `grey`: how much of the sun's colour the dust takes;
## `glass`: how much of it is left in front of the sky outside
func shafts(nm: String, fr: Transform3D, wins: Array, lamp: Light3D, lo: Vector3, hi: Vector3, o := {}) -> MeshInstance3D:
	if not KFxSwitch.on("sn_shafts"):
		return null
	var box := (fr.affine_inverse() * AABB(lo, hi - lo)).abs()
	var cube := BoxMesh.new()
	cube.size = box.size
	var arr := cube.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for j in vs.size():
		vs[j] += box.get_center()
	arr[Mesh.ARRAY_VERTEX] = vs
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	for w: Array in wins:
		a.append(Vector4(w[0], float(w[1]) * 0.5, w[2], float(w[2]) + float(w[3])))
		b.append(Vector4(w[4], w[5], w[6] if w.size() > 6 else -1e4, w[7] if w.size() > 7 else 1e4))
	a.resize(8)
	b.resize(8)
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_shaft.gdshader")
	var c := lamp.light_color.srgb_to_linear()
	c = c.lerp(Color(c.get_luminance(), c.get_luminance(), c.get_luminance()), o.get("grey", 0.3)) * lamp.light_energy      # (dust is grey. In a dark room a thin orange light is brown)
	for q: Array in [["count", wins.size()], ["win", a], ["more", b], ["sun", fr.affine_inverse() * lamp.position], ["lo", box.position], ["hi", box.end],
			["thick", o.get("thick", 1.0)], ["col", Vector3(c.r, c.g, c.b)], ["k", o.get("k", 0.015)], ["fwd", o.get("fwd", 0.35)], ["dust", o.get("dust", 0.55)],
			["glass", o.get("glass", 1.0)]]:
		m.set_shader_parameter(q[0], q[1])
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = m
	mi.transform = fr
	mi.layers = layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	return mi


## THE LIGHT IN A WELL'S AIR (sn_fall.gdshader): a column of it standing at `c`, as wide as `foot` and `head` say ([how high, half its width], from c up),
## in the lamp's colour. (The fog's cells are metres wide at such a distance; this has an edge.)
func fall(nm: String, c: Vector3, foot: Vector2, head: Vector2, lamp: Light3D, o := {}) -> MeshInstance3D:
	if not KFxSwitch.on("sn_shafts"):
		return null
	var cy := CylinderMesh.new()
	cy.radial_segments = 32
	cy.rings = 1
	cy.height = head.x - foot.x
	cy.top_radius = head.y * 1.02
	cy.bottom_radius = foot.y * 1.02
	var arr := cy.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for j in vs.size():
		vs[j].y += (head.x + foot.x) * 0.5
	arr[Mesh.ARRAY_VERTEX] = vs
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_fall.gdshader")
	var cl := lamp.light_color.srgb_to_linear()
	for q: Array in [["foot", foot], ["head", head], ["col", Vector3(cl.r, cl.g, cl.b) * float(o.get("e", 1.0))], ["k", o.get("k", 0.01)], ["fwd", o.get("fwd", 0.35)],
			["dust", o.get("dust", 0.35)], ["streak", o.get("streak", 0.5)], ["edge", o.get("edge", 0.45)]]:
		m.set_shader_parameter(q[0], q[1])
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = m
	mi.transform = o.get("xf", Transform3D(Basis.IDENTITY, c))      # (xf: one that leans)
	mi.layers = layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	return mi


## a panel of light w by h at p, shining along d: a window, a lit screen, a light slot
func area(p: Vector3, d: Vector3, w: float, h: float, col: Color, e: float, r: float, o := {}) -> Light3D:
	var l := AreaLight3D.new()
	l.area_size = Vector2(w, h)
	l.area_range = r
	l.area_attenuation = o.get("att", 1.2)
	l.area_normalize_energy = false
	d = d.normalized()
	l.transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.FORWARD), p)
	_lamp(l, col, e, o)
	return l


func probe(c: Vector3, s: Vector3, o := {}) -> ReflectionProbe:
	var p := ReflectionProbe.new()
	p.position = c
	p.size = s
	p.box_projection = o.get("box", true)
	p.interior = o.get("interior", true)
	p.origin_offset = o.get("off", Vector3.ZERO)
	p.enable_shadows = o.get("shadow", false)
	p.update_mode = ReflectionProbe.UPDATE_ONCE
	p.intensity = o.get("k", 1.0)
	p.ambient_mode = ReflectionProbe.AMBIENT_DISABLED      # (which leaves the surroundings' own; ambc, ambe: this light instead, and instead of any VoxelGI there)
	if o.has("ambc"):
		p.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		p.ambient_color = o["ambc"]
		p.ambient_color_energy = o.get("ambe", 0.2)
	p.cull_mask = int(o.get("mask", layers()))
	p.reflection_mask = layers() | (1 << 19)
	p.max_distance = o.get("far", 120.0)
	p.blend_distance = o.get("blend", 1.0)
	add_child(p)
	probes.append(p)
	return p


## what the polished stone shows is taken once, when the zone is first drawn. A room whose lamps have changed since asks for it again
## (sanctum.gd take(): one probe after another, the nearest first)
func look_again() -> void:
	if host != null and host.has_method("take"):
		host.call("take", probes)


## the zone's bounce: a VoxelGI box, baked from plain-coloured stand-ins (sn_light.gd)
## (o.yaw turns the box; o.more: a second one, for a zone whose rooms lie on two axes)
func bounce(c: Vector3, s: Vector3, o := {}) -> void:
	var g := {"c": c, "s": s, "sub": o.get("sub", VoxelGI.SUBDIV_128), "interior": o.get("interior", true), "energy": o.get("energy", 1.0),
		"prop": o.get("prop", 0.7), "bias": o.get("bias", 1.5), "nbias": o.get("nbias", 1.0), "range": o.get("range", 2.0)}
	if o.has("yaw"):
		g["yaw"] = o["yaw"]
	# "without": the stuffs its bake leaves out, for what is thinner than the grid. A cell is the box's longest side over 128 and always solid: a
	# handrail of brass was a wall of it half a metre thick, and lay in the polished floor beside it as a yellow puddle
	if o.has("without"):
		g["without"] = o["without"]
	if o.has("alone"):      # (a room that nobody looks into from outside: for a host that chooses which boxes are lit)
		g["alone"] = o["alone"]
	if o.has("once"):      # (a repeated part is baked in its own colour and not in white a second time: sn_light.gd `_box`)
		g["once"] = o["once"]
	if o.get("more", false) or not gi_spec.is_empty():      # (a second one is always a further one, whether it says so or not: it used to take the first one's place without a word, and two
		gi_more.append(g)                                        # great rooms of the Black Ninth stood without any light from their own floors until `tools/cut_rooms.gd` asked)
	else:
		gi_spec = g


# ------------------------------------------------------------------ what stands here
func prop(key: String, p: Vector3, yaw := 0.0, s := 1.0) -> void:
	props.append({"key": key, "p": p, "ry": yaw, "s": s})


func figure(glb: String, p: Vector3, yaw: float, h: float, o := {}) -> void:
	var f := {"glb": glb, "p": p, "ry": yaw, "h": h}
	f.merge(o)
	figures.append(f)


func use(p: Vector3, prompt: String, act: Callable, o := {}) -> Dictionary:
	var u := {"p": p, "prompt": prompt, "act": act, "reach": 3.2, "sub": ""}
	u.merge(o, true)
	uses.append(u)
	return u


## a rail one can lean out over. From `p` [E] takes the eye to `eye` (an arm's length past the rail and no farther) and turns it to `at`; the first
## step brings it back. (A rail is as high as it has to be, and what is worth seeing lies straight under it: without this the best view of a shaft
## is one that only a camera ever has. The walk test holds every standard view to the floor, or to one of these)
func lean(p: Vector3, eye: Vector3, at: Vector3, prompt: String, sub: String, title: String, text: String, o := {}) -> void:
	leans.append(eye)
	var u := {"sub": sub, "reach": 2.2}
	u.merge(o, true)
	use(p, prompt, func(_c: Dictionary) -> bool:
		if bool(host.call("lean", transform * eye, transform * at)):
			host.call("toast", title, text, 11.0)
		return true, u)


func tick(c: Callable) -> void:
	ticks.append(c)


## a mesh of its own (something that moves): a kit's build under a node of its own
func mover(p_name: String, kit: Kit, xform := Transform3D.IDENTITY, solid := false) -> Node3D:
	var n: Node3D = AnimatableBody3D.new() if solid else Node3D.new()
	n.name = p_name
	n.transform = xform
	n.set_meta("moves", true)      # (the audits do not hold it to where it stands now)
	if solid:
		(n as AnimatableBody3D).sync_to_physics = false
	add_child(n)
	kit.build(n, mats, n as CollisionObject3D if solid else null, layers())
	for c: Node in n.get_children():
		if c is GeometryInstance3D:
			# (lit by the bake but no part of it: a DYNAMIC piece beside a turned VoxelGI box, inside the box's bounds in the world
			# and outside the box, sends the renderer a negative rectangle, four errors a frame)
			(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return n


## what a place of the residents' plan keeps, drawn where the plan stands it: as many sacks and bales as the sim has filled, the
## crates and the jars always (their goods come and go inside them)
func stores() -> void:
	for pid: String in (sim_plan().get("order") as Array):
		var pl: Dictionary = (sim_plan().get("places") as Dictionary)[pid]
		if str(pl["zone"]) != id:
			continue
		for e: Dictionary in (pl["containers"] as Array):
			if not bool(e["drawn"]):
				continue
			var tag := "%s|%s" % [pid, e["prop"]]
			var inv := transform.affine_inverse()
			var at_: Array = SimPlan.stand_of(e)
			for i in at_.size():
				var t: Transform3D = inv * (at_[i] as Transform3D)
				var y := t.basis.get_euler().y
				match str(e["prop"]):
					"generic_sack", "generic_storage_jar":      # (on a dock the jars come and go too)
						props.append({"key": e["prop"], "p": t.origin, "ry": y, "s": 1.0, "tag": tag if str(e["prop"]) == "generic_sack" or str(pl["kind"]) == "dock" else ""})
					"container_slatted_crate":
						figure("res://data/props/trade/container_slatted_crate.glb", t.origin, y, 0.0, {"solid": true})
					_:
						figure("res://data/props/trade/%s.glb" % e["prop"], t.origin, y, 0.0, {"tag": tag, "n": i})


## the curtained doors the residents' plan puts in this zone. o: by kind, [cloth, frame, deep, panel (w, h), stone, back]
func portieres(kit: Kit, o: Dictionary) -> void:
	var inv := transform.affine_inverse()
	for d: Dictionary in (sim_plan().get("doors") as Array):
		if str(d["zone"]) != id or not o.has(d["kind"]):
			continue
		var q: Array = o[d["kind"]]
		kit.put(PARTS.portiere(kit, float(d["w"]), float(d["h"]), q[0], q[1], q[2], q[3], q[4], q[5]), inv * (d["xf"] as Transform3D))


static var _plan: RefCounted = null
static func sim_plan() -> RefCounted:
	if _plan == null:
		_plan = SimPlan.make()
	return _plan



## a door of two leaves that slide into the walls beside them: ml, mr build the leaves (each in its own frame, the way through
## its middle, x = 0 where they meet). o: near (metres at which it opens), when (Callable -> bool: may it open), y (its foot), out (it asks nothing of
## whoever comes to it from behind, its frame's -z: nobody is ever shut in by a door that wants something)
func door(p_name: String, xform: Transform3D, w: float, h: float, ml: Callable, mr: Callable, o := {}) -> Dictionary:
	var kl := Kit.new()
	var kr := Kit.new()
	ml.call(kl)
	mr.call(kr)
	kl.sol_box(-w * 0.5, 0.0, -0.12, 0.0, h, 0.12)
	kr.sol_box(0.0, 0.0, -0.12, w * 0.5, h, 0.12)
	var root := Node3D.new()
	root.name = p_name
	root.transform = xform
	add_child(root)
	var d := {"name": p_name, "l": mover(p_name + "L", kl, Transform3D.IDENTITY, true), "r": mover(p_name + "R", kr, Transform3D.IDENTITY, true), "w": w, "open": 0.0, "want": 0.0, "held": 0.0,
		"near": o.get("near", 4.2), "when": o.get("when", Callable()), "speed": o.get("speed", 0.9), "xf": xform, "travel": o.get("travel", 0.96), "up": o.get("up", false), "out": o.get("out", false)}
	for q: String in ["l", "r"]:
		remove_child(d[q])
		root.add_child(d[q])
	var step := func(dt: float) -> void:
		var v: Vector3 = host.call("eye_feet")
		var lp: Vector3 = (transform * xform).affine_inverse() * v
		var near: bool = absf(lp.x) < w * 0.5 + 2.0 and absf(lp.z) < float(d["near"]) and absf(lp.y) < 3.0
		var may: bool = near and (not (d["when"] as Callable).is_valid() or (d["out"] and lp.z < 0.0) or bool((d["when"] as Callable).call()))
		# (a door that asks nothing opens for whoever comes to it, not only for the one who is looking)
		if not may and not (d["when"] as Callable).is_valid():
			d["look"] = float(d.get("look", 0.0)) - dt
			if float(d["look"]) <= 0.0:
				d["look"] = 0.25
				d["folk"] = host.call("someone_near", transform * xform, w * 0.5 + 0.6, 2.4)
			may = d["folk"]
		if d.has("force"):
			may = d["force"]
		if may:
			d["held"] = 1.6
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = d["open"]
		d["want"] = 1.0 if float(d["held"]) > 0.0 else 0.0
		d["open"] = move_toward(was, d["want"], dt * float(d["speed"]))
		if was == d["open"]:
			return
		if was == 0.0 or was == 1.0:
			host.call("sound", "door", transform * xform.origin, 1.0)
		var e: float = float(d["open"])
		e = e * e * (3.0 - 2.0 * e)
		if d["up"]:
			(d["l"] as Node3D).position = Vector3(0, h * float(d["travel"]) * e, 0)
			(d["r"] as Node3D).position = Vector3(0, h * float(d["travel"]) * e, 0)
		else:
			(d["l"] as Node3D).position = Vector3(-w * 0.5 * float(d["travel"]) * e, 0, 0)
			(d["r"] as Node3D).position = Vector3(w * 0.5 * float(d["travel"]) * e, 0, 0)
	tick(step)
	doors.append(d)
	return d


## the usual pair of bronze leaves. o, besides a door's own: key, pulls (which side has a bar to take hold of, as Parts.leaf counts them: 1 the +z)
func bronze(p_name: String, xform: Transform3D, w: float, h: float, o := {}) -> Dictionary:
	var P := preload("res://sanctum/sn_parts.gd")
	var key: String = o.get("key", "brz")
	var pulls: int = o.get("pulls", 3)
	return door(p_name, xform, w, h, func(q: Kit) -> void:
		q.push(Transform3D(Basis.IDENTITY, Vector3(-w * 0.5, 0, 0)))
		P.leaf(q, w * 0.5 - 0.004, h, key, false, pulls)
		q.pop(), func(q: Kit) -> void:
		q.push(Transform3D(Basis.IDENTITY, Vector3(w * 0.5, 0, 0)))
		P.leaf(q, w * 0.5 - 0.004, h, key, true, pulls)
		q.pop(), o)


## WHAT A SHUT DOOR SAYS (the owner, 2026-12-25, before the Robing's: "this door is closed and it's not clear how to get thru"). A door that wants
## something has one of these on every side it can be found shut from: a line at the door itself, gone as soon as the door would give, and behind [E]
## what a visitor makes of it, with the way through in it. side: 1 before the frame's +z, -1 behind it. text: a String, or a Callable -> String where
## what is wanting changes. (Not for a door whose key is an act at the door: "Lower the eyes" says it all.) tests/sanctum_walk_test.gd --part=doors walks up to each
func tells(d: Dictionary, side: float, say: String, sub: String, title: String, text: Variant, o := {}) -> Dictionary:
	var u := {"sub": sub, "reach": 2.9, "kind": "look", "name": title, "door": d["name"], "shapes": [d["l"], d["r"]], "until": func() -> bool:
		return float(d["open"]) > 0.3 or bool((d["when"] as Callable).call())}
	u.merge(o, true)
	return use((d["xf"] as Transform3D) * Vector3(0, 1.5, 0.45 * side), say, func(_c: Dictionary) -> bool:
		host.call("toast", title, text if text is String else (text as Callable).call(), 10.0)
		return true, u)


## two leaves on hinges that nobody has quite shut: they stand at their `rest` angles [left, right] and swing away (to the frame's -z) for
## whoever comes, the visitor or a resident. They stop nobody. o: key, near, rest, full, speed, sound
func swing(p_name: String, xform: Transform3D, w: float, h: float, o := {}) -> Dictionary:
	var P := preload("res://sanctum/sn_parts.gd")
	var rest: Array = o.get("rest", [0.0, 0.0])
	var hinge: Array = []
	var leaf: Array = []
	for s in 2:
		var q := Kit.new()
		P.leaf(q, w * 0.5 - 0.004, h, o.get("key", "brz"), s == 1)
		hinge.append(xform * Transform3D(Basis.IDENTITY, Vector3((s - 0.5) * w, 0, 0)))
		leaf.append(mover("%s%s" % [p_name, "LR"[s]], q, hinge[s]))
	var d := {"name": p_name, "open": -1.0, "held": 0.0, "look": 0.0, "folk": false}
	var set_at := func(e: float) -> void:
		for s in 2:
			(leaf[s] as Node3D).transform = (hinge[s] as Transform3D) * Transform3D(Basis(Vector3.UP, (1.0 - 2.0 * s) * lerpf(float(rest[s]), float(o.get("full", 1.5)), e)), Vector3.ZERO)
	set_at.call(0.0)
	tick(func(dt: float) -> void:
		var lp: Vector3 = (transform * xform).affine_inverse() * (host.call("eye_feet") as Vector3)
		var near: float = o.get("near", 2.4)
		d["look"] = float(d["look"]) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.2
			d["folk"] = host.call("someone_near", transform * xform, w * 0.5 + 0.5, near)
		if d["folk"] or absf(lp.x) < w * 0.5 + 0.8 and absf(lp.z) < near and absf(lp.y) < 3.0:
			d["held"] = 0.9
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = maxf(0.0, d["open"])
		var now := move_toward(was, 1.0 if float(d["held"]) > 0.0 else 0.0, dt * float(o.get("speed", 1.1)))
		if now == float(d["open"]):
			return
		if was == 0.0 and now > 0.0:
			host.call("sound", "door", transform * xform.origin, o.get("sound", 0.6))
		d["open"] = now
		set_at.call(now * now * (3.0 - 2.0 * now)))
	return d


func dust(c: Vector3, s: Vector3, n: int, col := Color(1.0, 0.92, 0.8), size := 0.012) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.name = "Dust"
	g.amount = n
	g.lifetime = 14.0
	g.preprocess = 12.0
	g.position = c
	g.visibility_aabb = AABB(-s * 0.6, s * 1.2)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (else every lamp the motes drift through draws its whole room anew, every frame)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = s * 0.5
	pm.gravity = Vector3(0, -0.006, 0)
	pm.initial_velocity_min = 0.01
	pm.initial_velocity_max = 0.05
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.08
	pm.turbulence_noise_scale = 3.0
	pm.scale_min = 0.5
	pm.scale_max = 1.6
	var cr := GradientTexture1D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0))
	gr.set_color(1, Color(1, 1, 1, 0))
	gr.add_point(0.25, Color(1, 1, 1, 1))
	gr.add_point(0.75, Color(1, 1, 1, 1))
	cr.gradient = gr
	pm.color_ramp = cr
	g.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(size, size) * 1.35
	var sm := StandardMaterial3D.new()
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color(col.r * 0.8, col.g * 0.8, col.b * 0.8, 0.24)      # (a mote is a softness in the light, not a spark)
	sm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	sm.distance_fade_min_distance = 0.7
	sm.distance_fade_max_distance = 2.4
	var rt := GradientTexture2D.new()
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(0.5, 0.0)
	rt.width = 32
	rt.height = 32
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 1))
	g2.set_color(1, Color(1, 1, 1, 0))
	g2.add_point(0.45, Color(1, 1, 1, 0.34))
	rt.gradient = g2
	sm.albedo_texture = rt
	q.material = sm
	g.draw_pass_1 = q
	g.layers = layers()
	g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(g)
	return g
