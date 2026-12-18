class_name KBurnable
extends Node3D
## A kit building a fire can take down (krator/fire/BURN-CYCLE.md, "Buildings"). Its structure is a number: the fire under
## its footprint (KFireFX.state: burning, smouldering) and the radiant heat of a front near it wear it down at its
## material's rate (fabric fast, timber slower, stone hardly). It chars as it goes (a darkening overlay, embers glowing
## while the heat is on, flames off its top while it burns). Below WEAK it is unsafe: collapsible. It is a `collapse`
## hazard record (spotted easily: the charring shows), a load on it (a walker inside for half a second) or a blast brings
## it down, as a weak floor gives way in a ruin. At no structure left it comes down by itself. Coming down: the shell
## slumps and tilts as it sinks, the debris crushes whoever is inside it (`crushed`, as KRuin's), dust and embers, and a
## `rubble` record is left (hard going for paths).
##
##   var b := KBurnable.new(); add_child(b); b.take(node, {material: "fabric" | "timber" | "stone", hp}, hazards)
##   b.step(dt, fire)       each frame (fire: a KFireFX, or null)
##   b.load_at(feet, dt)    a walker's weight inside it; b.damage(at, radius, force) a blast's
##   signal crushed(at, radius, damage), weakened(), collapsed()

signal crushed(at: Vector3, radius: float, damage: float)
signal weakened()
signal collapsed()

const RATE := {"fabric": 9.0, "thatch": 8.0, "timber": 3.2, "hide": 6.0, "mixed": 2.2, "stone": 0.35}
const WEAK := 0.55              # below this share of its structure it is unsafe: it comes down under a load or a knock
const GIVE_S := 0.5             # the page's weak floor: half a second underfoot
const RADIANT_M := 14.0         # a front this near heats it without touching it

var building: Node3D = null
var material_kind := "timber"
var hp := 100.0
var hp_max := 100.0
var state := "standing"         # standing, weak, falling, rubble
var heat := 0.0                 # the heat on it now, 0..1 (for its embers and flames)
var hazards: KHazardSet = null
var foot := Rect2()             # its footprint (world x, z)
var top := 4.0                  # its height
var id := ""
var _load_t := 0.0
var _fall_t := 0.0
var _overlay: ShaderMaterial = null
var _flames: CPUParticles3D = null
var _rest: Transform3D

const CHAR := preload("res://shaders/fire_char_overlay.gdshader")


## take a building node already placed in the world (its meshes are its children)
func take(node: Node3D, o: Dictionary = {}, hz: KHazardSet = null) -> KBurnable:
	building = node
	material_kind = String(o.get("material", "timber"))
	hp_max = float(o.get("hp", 100.0))
	hp = hp_max
	hazards = hz
	id = String(o.get("id", "bld:" + str(node.get_instance_id())))
	var ab := _aabb(node)
	foot = Rect2(ab.position.x, ab.position.z, ab.size.x, ab.size.z)
	top = ab.size.y
	_rest = node.transform
	_overlay = ShaderMaterial.new()
	_overlay.shader = CHAR
	for mi: Node in node.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).material_overlay = _overlay
	_flames = KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": 60, "speed": 0.8, "size": Vector2(1.6, 2.6), "up": 3.0, "life": 0.7,
		"box": Vector3(foot.size.x * 0.4, 0.3, foot.size.y * 0.4), "at": Vector3(foot.get_center().x, ab.position.y + top * 0.8, foot.get_center().y), "spread": 10.0})
	_flames.emitting = false
	_flames.top_level = true
	add_child(_flames)
	_flames.position = Vector3(foot.get_center().x, ab.position.y + top * 0.8, foot.get_center().y)
	return self


## its meshes' box in the world, by the transforms down from the node (it may not be in the tree yet)
static func _aabb(node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for gi_v: Node in node.find_children("*", "VisualInstance3D", true, false):
		var gi := gi_v as VisualInstance3D
		var xf := gi.transform
		var p := gi.get_parent()
		while p != null and p != node:
			if p is Node3D:
				xf = (p as Node3D).transform * xf
			p = p.get_parent()
		var b := node.transform * xf * gi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


func _sample_points() -> Array:
	var c := foot.get_center()
	var h := foot.size * 0.35
	return [Vector2(c.x, c.y), Vector2(c.x - h.x, c.y - h.y), Vector2(c.x + h.x, c.y - h.y), Vector2(c.x - h.x, c.y + h.y), Vector2(c.x + h.x, c.y + h.y)]


## the fire's heat on it now: burning cells under it count 1, smouldering 0.25, a burning front within RADIANT_M by distance
func heat_from(fire: KFireFX) -> float:
	if fire == null or not fire.on:
		return 0.0
	var h := 0.0
	for p: Vector2 in _sample_points():
		var s: String = fire.state(p.x, p.y)["fire"]
		h = maxf(h, 1.0 if s == "burning" else (0.25 if s == "smouldering" else 0.0))
	if h < 1.0:
		# the radiant heat of a front near it: the nearest burning cell round its footprint
		var c := foot.get_center()
		var reach := RADIANT_M + maxf(foot.size.x, foot.size.y) * 0.5
		var n := int(ceil(reach / fire.cs))
		for dj in range(-n, n + 1):
			for di in range(-n, n + 1):
				var x := c.x + di * fire.cs
				var z := c.y + dj * fire.cs
				if fire.state(x, z)["fire"] == "burning":
					var d := maxf(0.0, Vector2(x - c.x, z - c.y).length() - maxf(foot.size.x, foot.size.y) * 0.5)
					h = maxf(h, 0.6 * pow(1.0 - clampf(d / RADIANT_M, 0.0, 1.0), 2.0))
	return h


func step(dt: float, fire: KFireFX = null) -> void:
	if state == "falling":
		_fall(dt)
		return
	if state == "rubble":
		return
	heat = heat_from(fire)
	if heat > 0.0:
		hp -= heat * float(RATE.get(material_kind, 2.0)) * dt
	var charred := 1.0 - clampf(hp / hp_max, 0.0, 1.0)
	_overlay.set_shader_parameter("char_k", clampf(charred * 1.6, 0.0, 1.0))
	_overlay.set_shader_parameter("ember_k", heat)
	_flames.emitting = heat > 0.5 and hp > 0.0
	if state == "standing" and hp < hp_max * WEAK:
		state = "weak"
		_register_weak()
		weakened.emit()
	if hp <= 0.0:
		collapse()


## a walker's weight inside it this step: a weak building gives way after GIVE_S
func load_at(feet: Vector3, dt: float) -> bool:
	if state != "weak" or not foot.has_point(Vector2(feet.x, feet.z)):
		return false
	_load_t += dt
	if _load_t >= GIVE_S:
		collapse()
		return true
	return false


## a blast's force on it: a weak building comes down at a knock, a sound one takes the damage
func damage(at: Vector3, radius: float, force: float) -> void:
	if state == "falling" or state == "rubble":
		return
	var c := foot.get_center()
	var d := maxf(0.0, Vector2(at.x - c.x, at.z - c.y).length() - maxf(foot.size.x, foot.size.y) * 0.5)
	if d >= radius:
		return
	hp -= force * pow(1.0 - d / radius, 2.0)
	if state == "weak" or hp <= 0.0:
		collapse()
	elif hp < hp_max * WEAK:
		state = "weak"
		_register_weak()
		weakened.emit()


func _register_weak() -> void:
	if hazards == null:
		return
	var c := foot.get_center()
	var y := building.global_position.y if building.is_inside_tree() else building.position.y
	hazards.add(KHazard.record(id, Vector3(c.x, y, c.y), {"kind": "collapse", "floor": false,
		"shape": {"type": "box", "w": foot.size.x, "d": foot.size.y, "h": top + 1.0, "y0": -0.3},
		"tell": {"subtle": 0.15, "sign": "charred and leaning: it will not hold anyone"}}))


func collapse() -> void:
	if state == "falling" or state == "rubble":
		return
	state = "falling"
	_fall_t = 0.0
	_flames.emitting = false
	if hazards != null and hazards.by_id.has(id):
		hazards.remove(id)
	var c := foot.get_center()
	var y := building.global_position.y if building.is_inside_tree() else building.position.y
	crushed.emit(Vector3(c.x, y + top, c.y), maxf(foot.size.x, foot.size.y) * 0.55, 18.0 + top * 4.0)
	collapsed.emit()


## the slumped shell burns down to ash (KBurnFx, krator/fx/burn_fx.gd; KFxSwitch "burn"): the char overlay gives way
## to the burn's own char, its glowing cracks and embers dying over a few seconds to grey ash. Look only.
func _to_ash() -> void:
	if not KFxSwitch.on("burn") or not building.is_inside_tree():
		return
	for mi in KBurnFx.meshes(building):
		if mi.material_overlay == _overlay:
			mi.material_overlay = null
	KBurnFx.burn(building, 7.0, {"from": 0.72, "to": 1.0, "crumble": 0.04, "seed": float(abs(hash(id)) % 97)})


## the shell slumps: down to a third of its height, leaning away by a hash of its id, over 1.6 s, the dust thrown up
func _fall(dt: float) -> void:
	_fall_t += dt
	var k := clampf(_fall_t / 1.6, 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	var lean := (float(abs(hash(id)) % 1000) / 1000.0 - 0.5) * 0.6
	var b := _rest.basis.rotated(Vector3(1.0, 0.0, 0.3).normalized(), lean * e)
	b = b.scaled(Vector3(1.0 + 0.15 * e, 1.0 - 0.68 * e, 1.0 + 0.15 * e))
	building.transform = Transform3D(b, _rest.origin - Vector3(0.0, 0.25 * e, 0.0))
	_overlay.set_shader_parameter("char_k", 1.0)
	_overlay.set_shader_parameter("ember_k", 1.0 - e * 0.6)
	if k >= 1.0:
		state = "rubble"
		_to_ash()
		if hazards != null:
			var c := foot.get_center()
			hazards.add(KHazard.record(id + ":rubble", Vector3(c.x, _rest.origin.y, c.y), {"kind": "rubble",
				"shape": {"type": "box", "w": foot.size.x + 2.0, "d": foot.size.y + 2.0, "h": 2.0}}))
