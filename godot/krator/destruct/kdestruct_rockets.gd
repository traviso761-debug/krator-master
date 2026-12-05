class_name KDestructRockets
extends Node3D
## Rockets that hole buildings (krator/destruct/PLAN.md). Each flies from its launcher toward its mark and on past it, and
## every step of its flight is tested against the buildings' standing pieces (KDestructible.ray, their own triangles) and
## the ground. Where it strikes, its warhead is a blast on the KDestructWorld (FORCE kPa over RADIUS m, the same
## KDestructible.blast every cause uses), so the hole follows from the material: stone loses the piece struck and the
## pieces touching it, earth and timber more. A rocket aimed into a hole flies through it to what stands behind.
##
##   var rk := KDestructRockets.new(); add_child(rk); rk.dw = dw; rk.fx = fx
##   rk.fire(from, mark)                 a rocket off the rail at `from`, toward `mark`
##   rk.step(dt)                         each tick (its flight, its strike, its smoke)
##   KDestructRockets.make_launcher(at, mark) -> Node3D   the Ancients' launcher (KAncientLauncher) aimed at `mark` (meta "muzzle": world point)
##   signal struck(at, building_id, broke)   building_id "" for the ground or a burst in the air

signal struck(at: Vector3, building_id: String, broke: Array)

const V0 := 18.0         # m/s off the rail
const ACC := 90.0        # its motor, m/s2, up to
const VMAX := 70.0
const RANGE := 160.0     # it bursts in the air this far out
const FORCE := 320.0     # kPa at the burst (a shaped warhead's, on the face it strikes)
const RADIUS := 1.2      # m: stone breaks within ~0.47 m of the strike, earth ~0.68 m, timber ~0.86 m
const FX_RADIUS := 1.8   # the fireball's (its look, wider than its reach)
const BACK := 0.25       # the burst sits this far back out of the face along its flight
const PUFF_M := 0.22     # a smoke puff every this many metres of flight (by distance, so a long step leaves no gaps)
const PUFF_LIFE := 2.6
const PUFFS := 1600
## the warheads (fire's `kind`): "hole" is the shaped charge above (FORCE over RADIUS, burst BACK out of the face); "heavy"
## is a demolition round, twice the size, on a delay fuse: it goes FUSE m on into what it strikes before it bursts, so
## the blast is inside the house, and its 2.4 MPa over 11 m breaks stone within ~7 m of it outright (the falloff is
## (1 - d/r)^2) and the support pass brings down what is left standing over nothing. `scale` is the rocket's look
const WARHEADS := {
	"hole": {"force": FORCE, "radius": RADIUS, "fx": FX_RADIUS, "fuse": -BACK, "scale": 1.0, "smoke": 14},
	"heavy": {"force": 2400.0, "radius": 11.0, "fx": 6.5, "fuse": 1.6, "scale": 2.0, "smoke": 90},
}

var dw: KDestructWorld = null
var fx: KCombatFx = null
var ground_y := 0.0
var back := 1.9          # m behind the mouth the backblast starts (the tripod's breech; a shooter in first person: behind her)
var clear := 3.0         # m off the tube before the trail starts (a shooter in first person: more, so the trail seen down
                         # its own axis does not sit over the crosshair)
var looks := DisplayServer.get_name() != "headless"
var flying: Array = []   # [{p, dir, v, run, node, puff_t}]
var fired := 0
var strikes: Array = []  # [{at, building, broke}] in order (tests read it)
var _mm: MultiMesh = null
var _puffs: Array = []   # [{p, age}] a ring of PUFFS
var _pi := 0


func _ready() -> void:
	if not looks:
		return
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	# soft round billboards (a radial falloff), not lit spheres: a lit sphere's rim shows as a hard disc
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	_mm.mesh = qm
	_mm.instance_count = PUFFS
	var zero := Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO)
	for k in PUFFS:
		_mm.set_instance_transform(k, zero)
		_mm.set_instance_color(k, Color(0, 0, 0, 0))
		_puffs.append({"p": Vector3.ZERO, "age": PUFF_LIFE})
	var mi := MultiMeshInstance3D.new()
	mi.name = "Smoke"
	mi.multimesh = _mm
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	gr.add_point(0.45, Color(1, 1, 1, 0.7))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	m.albedo_texture = gt
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## a rocket off the rail at `from` toward `mark`, with warhead `kind` (WARHEADS); false for an unknown kind or no direction
func fire(from: Vector3, mark: Vector3, kind: String = "hole") -> bool:
	var dir := (mark - from).normalized()
	if dir.length() < 0.5 or not WARHEADS.has(kind):
		return false
	var r := {"p": from, "dir": dir, "v": V0, "run": 0.0, "node": null, "puff_t": 0.0, "kind": kind, "from": from}
	if looks:
		r["node"] = _body(from, dir, float(WARHEADS[kind]["scale"]))
		# the backblast: a short spurt of smoke out of the tube's back
		for k in 10:
			_puff(from - dir * (back + 0.25 * k) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.25)
	flying.append(r)
	fired += 1
	return true


func step(dt: float) -> void:
	var gone: Array = []
	for r: Dictionary in flying:
		var p: Vector3 = r["p"]
		var dir: Vector3 = r["dir"]
		r["v"] = minf(VMAX, float(r["v"]) + ACC * dt)
		var p1 := p + dir * float(r["v"]) * dt
		# what it meets first this step: a standing piece of any building, else the ground
		var best_t := INF
		var best_at := Vector3.ZERO
		var best_b: KDestructible = null
		if dw != null:
			for b: KDestructible in dw.buildings:
				var h := b.ray(p, p1)
				if bool(h["hit"]) and float(h["t"]) < best_t:
					best_t = float(h["t"])
					best_at = h["at"]
					best_b = b
		if p1.y <= ground_y and p.y > ground_y:
			var tg := (p.y - ground_y) / (p.y - p1.y)
			if tg < best_t:
				best_t = tg
				best_at = p.lerp(p1, tg)
				best_b = null
		var end := p1 if best_t == INF else best_at
		_trail(r, p, end)
		r["run"] = float(r["run"]) + p.distance_to(end)
		if best_t < INF or float(r["run"]) >= RANGE:
			_burst(end, dir, best_b, String(r["kind"]))
			gone.append(r)
			continue
		r["p"] = p1
		if r["node"] != null:
			(r["node"] as Node3D).global_position = p1
	for r: Dictionary in gone:
		flying.erase(r)
		if r["node"] != null:
			(r["node"] as Node3D).queue_free()
	_step_puffs(dt)


func _burst(at: Vector3, dir: Vector3, b: KDestructible, kind: String = "hole") -> void:
	var W: Dictionary = WARHEADS[kind]
	# a delay fuse goes on into a building it strikes; on the ground or in the air it bursts where it is
	var fuse := float(W["fuse"]) if b != null or float(W["fuse"]) < 0.0 else 0.0
	var c := at + dir * fuse
	c.y = maxf(c.y, ground_y + 0.3)
	var broke: Array = dw.blast(c, float(W["radius"]), float(W["force"])) if dw != null else []
	if fx != null:
		fx.blast(c, float(W["fx"]), 3.0 if kind == "hole" else 6.0, "explosive")
	var spread := float(W["fx"]) * 0.9
	for k in int(W["smoke"]):
		_puff(c + Vector3(randf() - 0.5, randf() * 0.6, randf() - 0.5) * spread)
	var bid := b.id if b != null else ""
	strikes.append({"at": at, "burst": c, "building": bid, "broke": broke, "kind": kind})
	struck.emit(at, bid, broke)


func _trail(r: Dictionary, a: Vector3, b: Vector3) -> void:
	if not looks:
		return
	var L := a.distance_to(b)
	var s0 := float(r["puff_t"])            # metres since the last puff
	var s := PUFF_M - s0
	var from: Vector3 = r.get("from", Vector3.INF)
	while s <= L:
		var q := a.lerp(b, s / L)
		# (none in the first clear m off the tube: the motor lights past it, and a shooter's eye stays clear)
		if q.distance_to(from) >= clear:
			_puff(q + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.06)
		s += PUFF_M
	r["puff_t"] = L - (s - PUFF_M)


func _puff(at: Vector3) -> void:
	if _mm == null:
		return
	_puffs[_pi] = {"p": at, "age": 0.0}
	_pi = (_pi + 1) % PUFFS


func _step_puffs(dt: float) -> void:
	if _mm == null:
		return
	for k in PUFFS:
		var pf: Dictionary = _puffs[k]
		var age := float(pf["age"])
		if age >= PUFF_LIFE:
			continue
		age += dt
		pf["age"] = age
		var a := clampf(age / PUFF_LIFE, 0.0, 1.0)
		if a >= 1.0:
			_mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ZERO), pf["p"]))
			continue
		var s := lerpf(0.3, 1.9, sqrt(a))
		var p: Vector3 = pf["p"] + Vector3(0.0, 0.35 * age, 0.0)
		_mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(s, s, s)), p))
		var g := lerpf(0.78, 0.6, a)
		_mm.set_instance_color(k, Color(g, g * 0.98, g * 0.95, 0.42 * pow(1.0 - a, 1.6)))


## the rocket: the Ancients' (KAncientLauncher.rocket: white, a glass seeker, folded fins), and its motor's flame and light
## at its Exhaust
func _body(at: Vector3, dir: Vector3, scale_k: float = 1.0) -> Node3D:
	var n := Node3D.new()
	n.name = "Rocket%d" % fired
	add_child(n)
	n.global_position = at
	n.look_at(at + dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT)
	n.scale = Vector3.ONE * scale_k
	var body := KAncientLauncher.rocket()
	n.add_child(body)
	var ex := body.get_node_or_null("Exhaust") as Node3D
	var tail := ex.position.z if ex != null else KAncientLauncher.ROCKET_LEN * 0.5
	var flame := MeshInstance3D.new()
	var fs := SphereMesh.new()
	fs.radius = 0.07
	fs.height = 0.3
	flame.mesh = fs
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(1.0, 0.75, 0.35)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.6, 0.2)
	fm.emission_energy_multiplier = 6.0
	flame.material_override = fm
	flame.rotation.x = PI * 0.5
	flame.position.z = tail + 0.13
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(flame)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.65, 0.3)
	l.light_energy = 3.0
	l.omni_range = 5.0
	l.position.z = tail + 0.2
	n.add_child(l)
	return n


## the Ancients' crew-served launcher (KAncientLauncher.launcher) at `at` on the ground, its Aim turned at `mark`; meta
## "muzzle" is its mouth (world)
static func make_launcher(at: Vector3, mark: Vector3) -> Node3D:
	var root := KAncientLauncher.launcher()
	root.name = "Launcher"
	root.position = at
	var aim := root.get_node("Aim") as Node3D
	var pivot := at + aim.position
	var dir := (mark - pivot).normalized()
	aim.basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT)
	var mz := aim.get_node("Muzzle") as Node3D
	root.set_meta("muzzle", pivot + aim.basis * mz.position)
	return root