extends Node
## The Xanadu props pack's glowing surfaces (lanterns, lamp flames: the vehicles loader's unlit emissive materials, one
## material shared by every piece that draws it) scaled by the hour: DAY of their colour by day, all of it at night, on the
## Atmos clock's dusk and dawn ramps. The owner, 2026-12-17, on the teahouse's lanterns at 3 pm: "these lights may be a
## little bright considering it's daytime". XaFurnish.draw notes each material it draws and starts one dimmer a tree.

const DAY := 0.04            # the glow's colour runs to 9.4 (unlit HDR): 4% of it reads as a lit flame in daylight, not a lamp
const INTERVAL := 0.5

static var mats := {}       # ShaderMaterial -> its full colour (Vector3)
static var started := {}    # the trees (their root's id) a dimmer was started in

var from: Node = null       # a node under the scene whose `sky` keeps the hour
var _sky: Node = null
var _t := 0.0
var last := -1.0            # the share last set


## one dimmer a tree, under its root, from `parent` (now, or when it enters the tree: Erewhon draws before it is added)
static func start(parent: Node) -> void:
	if not parent.is_inside_tree():
		if not parent.tree_entered.is_connected(start.bind(parent)):
			parent.tree_entered.connect(start.bind(parent), CONNECT_ONE_SHOT)
		return
	var root := parent.get_tree().root
	if started.has(root.get_instance_id()):
		return
	started[root.get_instance_id()] = true
	var dim := (load("res://xanadu/xa_glow_dimmer.gd") as GDScript).new() as Node
	dim.name = "XaGlowDimmer"
	dim.set("from", parent)
	root.add_child.call_deferred(dim)


static func note(m: Variant) -> void:
	if not (m is ShaderMaterial):
		return
	var sm: ShaderMaterial = m
	if mats.has(sm) or not bool((sm.get_meta("krator", {}) as Dictionary).get("emissive", false)):
		return
	var c: Variant = sm.get_shader_parameter("colour")
	if c is Vector3:
		mats[sm] = c


## the glow's share at hour h (atmos: the Atmos autoload, or null: night from 19:00 to 06:00)
static func share(h: float, atmos: Variant) -> float:
	var n: float = float(atmos.call("night", h)) if atmos != null else (1.0 if h >= 19.0 or h < 6.0 else 0.0)
	return DAY + (1.0 - DAY) * clampf(n, 0.0, 1.0)


static func apply(k: float) -> void:
	for m_v: Variant in mats.keys():
		if is_instance_valid(m_v):
			(m_v as ShaderMaterial).set_shader_parameter("colour", (mats[m_v] as Vector3) * k)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = INTERVAL
	var atmos := get_node_or_null("/root/Atmos")
	if _sky == null:
		var n: Node = from if is_instance_valid(from) else null
		while n != null and _sky == null:
			var sk: Variant = n.get("sky")
			if sk is Node:
				_sky = sk
			n = n.get_parent()
	var h := 12.0
	if _sky != null:
		h = float(_sky.get("hour"))
	elif atmos != null and atmos.get("hour") != null:
		h = float(atmos.get("hour"))
	var k := share(h, atmos)
	if absf(k - last) < 0.005:
		return
	last = k
	apply(k)
