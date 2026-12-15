extends "res://tests/xanadu_open_perf.gd"
## The Xanadu sphere's perf gate (tests/xanadu_open_perf.md) with the new effects placed at each stop (krator/fx/README.md,
## "Cost"): a ring of raymarched fires (KRayFire) and lightning striking every 1.5 s (KLightning) round the stop's target,
## so a stop measures them in view. Run it twice, with and without, on the RTX lane, never headless:
##
##   python <harness> lock --priority --lane rtx --stall 60 -- <godot> --path godot --script res://tests/fx_door_perf.gd '--' --drawn --only=door_transition --hours=22 --fx=fire,lightning --out=<dir>
##   ... '--' --drawn --only=door_transition --hours=22 --fx=none --out=<dir>
##
## --fx=fire,lightning | fire | lightning | none; --fires=<n> (4: braziers and camp fires in an arc 6-9 m in front of the
## target); the gate's own flags pass through (--only, --hours, --jump-settle).

var _fx_kinds: PackedStringArray = []
var _fires := 4
var _fx_holder: Node3D = null
var _bolt_t := 0.0
var _bolt_at := Vector3.ZERO
var _bolt_n := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--fx="):
			_fx_kinds = a.get_slice("=", 1).split(",")
		elif a.begins_with("--fires="):
			_fires = int(a.get_slice("=", 1))
	super._initialize()


func _next() -> void:
	super._next()
	if job >= stops.size() * hours.size():
		return
	if _fx_holder != null:
		_fx_holder.queue_free()
		_fx_holder = null
	if _fx_kinds.is_empty() or _fx_kinds.has("none"):
		print("fx: none")
		return
	var st: Array = stops[job / hours.size()]
	var eye: Vector3 = st[1]
	var at: Vector3 = st[2]
	var o: Vector2 = region.get("origin")
	_fx_holder = Node3D.new()
	_fx_holder.name = "FxDoorPerf"
	scene.add_child(_fx_holder)
	var fwd := Vector2(at.x - eye.x, at.z - eye.z).normalized()
	var side := Vector2(-fwd.y, fwd.x)
	if _fx_kinds.has("fire"):
		for i in _fires:
			var k := (float(i) / maxf(_fires - 1, 1)) * 2.0 - 1.0
			var p := Vector2(eye.x, eye.z) + fwd * (7.0 + 2.0 * absf(k)) + side * k * 4.5
			var f := KRayFire.make(_fx_holder, Vector3(p.x - o.x, _h(p.x, p.y), p.y - o.y))
			f.preset("camp" if i % 2 == 0 else "brazier")
		print("fx: %d fires" % _fires)
	if _fx_kinds.has("lightning"):
		var p := Vector2(eye.x, eye.z) + fwd * 220.0 + side * 60.0
		_bolt_at = Vector3(p.x - o.x, _h(p.x, p.y), p.y - o.y)
		_bolt_t = 0.0
		print("fx: lightning every 1.5 s, 220 m out")


func _process(dt: float) -> bool:
	if _fx_holder != null and _fx_kinds.has("lightning"):
		_bolt_t -= dt
		if _bolt_t <= 0.0:
			_bolt_t = 1.5
			_bolt_n += 1
			KLightning.strike(_fx_holder, _bolt_at + Vector3(30.0, 320.0, 0.0), _bolt_at, {"seed": float(_bolt_n) * 7.3})
	return super._process(dt)
