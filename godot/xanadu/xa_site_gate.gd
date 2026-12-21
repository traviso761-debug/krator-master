extends RefCounted
## THE STATIONS' DISTANCE GATE (2026-12-11; the coordinator's render-CPU hunt, xs01-perf-split-2026-12-11.md). A station run
## in place by its own builder (xa_godshearth_sites.gd, xa_oh_sites.gd) is hundreds of nodes, most casting shadows; drawn
## wherever the camera stood, the two groups' 9,300 nodes and 8,600 shadow-casting surfaces took the render CPU from 2.5 ms to
## 22.7 ms at a stop kilometres from any of them. Each station's look registers its box (its page frame, the look's own); the
## open world updates the gate as the camera moves: a station's pieces are shown within SHOW metres of its box's edge and
## hidden past HIDE (the gap keeps a camera on the line from flickering them). The page's water (PageWater) stays: a lake that
## went out at 2.5 km would read from every summit, and it is one mesh.
## [G data] for the pure test (shown_at); update touches nodes.

const SHOW := 2400.0
const HIDE := 2700.0
const KEEP := ["PageWater"]


## a look's box in its own frame (x0, z0, x1, z1), set as it is placed
static func register(look: Node3D, box: Vector4) -> void:
	look.set_meta("gate_box", box)
	look.set_meta("gate_shown", true)


## the horizontal distance from a point (the look's parent's frame) to the look's box, metres (0 inside)
static func distance(look: Node3D, p: Vector3) -> float:
	var b: Vector4 = look.get_meta("gate_box", Vector4.ZERO)
	var q := look.transform.affine_inverse() * p
	var dx := maxf(maxf(b.x - q.x, q.x - b.z), 0.0)
	var dz := maxf(maxf(b.y - q.z, q.z - b.w), 0.0)
	return Vector2(dx, dz).length()


## whether a look is shown with the camera at p, given whether it was (the gap between SHOW and HIDE holds the last state)
static func shown_at(d: float, was: bool) -> bool:
	if d <= SHOW:
		return true
	if d >= HIDE:
		return false
	return was


## THE DEFERRED BUILD (2026-12-21; the load-time pass): a station whose builder registered it with register_deferred is an empty
## look (its box, its page water) until the gate first finds the eye within BUILD metres of its box; update then runs its build
## once. The load runs the gate at the start point, so the stations round the start are built in the load and the far ones
## wait (xanadu_open defer_stations).
const BUILD := 3200.0


## a look whose build waits for the eye: build() runs once, on the main thread, from the first update within BUILD
static func register_deferred(look: Node3D, box: Vector4, build: Callable) -> void:
	register(look, box)
	look.set_meta("gate_build", build)


## whether a look's build still waits
static func deferred(look: Node3D) -> bool:
	return look.has_meta("gate_build")


## the gate over a site root's looks, the camera at p in the root's parent's frame: [shown, hidden, changed, built] (built: the
## deferred builds this call ran)
static func update(root: Node3D, p_parent: Vector3) -> Array:
	var p := root.transform.affine_inverse() * p_parent
	var shown := 0
	var hidden := 0
	var changed := 0
	var built := 0
	for c: Node in root.get_children():
		var look := c as Node3D
		if look == null or not look.has_meta("gate_box"):
			continue
		var d := distance(look, p)
		if look.has_meta("gate_build") and d <= BUILD:
			var b: Callable = look.get_meta("gate_build")
			look.remove_meta("gate_build")
			b.call()
			built += 1
			look.set_meta("gate_shown", true)   # its new pieces are shown: the lines below hide them if the eye is past HIDE
		var was := bool(look.get_meta("gate_shown", true))
		var now := shown_at(d, was)
		if now != was:
			changed += 1
			look.set_meta("gate_shown", now)
			for k: Node in look.get_children():
				if k is Node3D and not KEEP.has(str(k.name)):
					(k as Node3D).visible = now
		if now:
			shown += 1
		else:
			hidden += 1
	return [shown, hidden, changed, built]
