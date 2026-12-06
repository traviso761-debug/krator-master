extends Node
## THE LIZARDMAN ALLOTMENT CARGO RUN (2026-12-06): works a Lizardman cargo ferry's hold (lz_cargo_hold.gd) at the
## slips of a KratorWatercraftSpline across Rift lakes and terminal seas (Gila's Lake, Western Terminal Sea Narrows,
## Eastern Terminal Sea). While a served vessel is docked at a stop, LzCargoRun lands and takes on whole Allotment
## packs at the Drovers' pace, redraws the stowed MultiMesh cargo in the open hold (LzCargoFerry.sync_cargo), and
## holds the ferry at the slip (spline.set_busy) until the stop's order finishes or can go no further.
const Ferry := preload("res://krator/lz_cargo_ferry.gd")
const Hold := preload("res://krator/lz_cargo_hold.gd")

@export var auto_step := true

var spline: Node = null
var routes := {}            # vessel_id -> {stops, order, at}
var visits: Array = []      # [{vessel, stop, moved, short}]


func _ready() -> void:
	_bind()


func _bind() -> void:
	if spline == null and get_parent() != null and get_parent().has_method("set_busy"):
		spline = get_parent()
	if spline != null and not spline.cast_off.is_connected(_on_cast_off):
		spline.cast_off.connect(_on_cast_off)


func serve(vessel_id: String, stops: Dictionary) -> void:
	_bind()
	routes[vessel_id] = {"stops": stops, "order": {}, "at": ""}
	var hull := _hull(vessel_id)
	if hull != null:
		Ferry.sync_cargo(hull)


func _hull(vessel_id: String) -> Node3D:
	if spline == null:
		return null
	var v: Dictionary = spline.vessel(vessel_id)
	return v.get("hull") as Node3D if not v.is_empty() else null


func hold(vessel_id: String) -> RefCounted:
	var hull := _hull(vessel_id)
	return Ferry.hold_of(hull) if hull != null else null


func add_to_totals(tot: Dictionary) -> void:
	for id: String in routes.keys():
		var h := hold(id)
		if h != null:
			h.add_to_totals(tot)


func step(dt: float) -> void:
	_bind()
	if spline == null:
		return
	for id: String in routes.keys():
		var r: Dictionary = routes[id]
		var v: Dictionary = spline.vessel(id)
		if v.is_empty() or str(v["state"]) != "DWELLING":
			continue
		var at := str(v.get("at_stop", ""))
		var stops: Dictionary = r["stops"]
		if not stops.has(at):
			continue
		var stop: Dictionary = stops[at]
		if str(r["at"]) != at:
			r["at"] = at
			r["order"] = Hold.order(stop.get("unload", {}), stop.get("load", {}))
		var o: Dictionary = r["order"]
		var hull := v.get("hull") as Node3D
		var h := Ferry.hold_of(hull)
		if h.work(stop["stock"], o, dt) > 0:
			Ferry.sync_cargo(hull)
		spline.set_busy(id, not Hold.order_done(o))


func _on_cast_off(vessel_id: String, stop_name: String) -> void:
	if not routes.has(vessel_id):
		return
	var r: Dictionary = routes[vessel_id]
	if str(r["at"]) == stop_name and not (r["order"] as Dictionary).is_empty():
		var o: Dictionary = r["order"]
		visits.append({"vessel": vessel_id, "stop": stop_name, "moved": int(o["moved"]), "short": (o["short"] as Dictionary).duplicate()})
	r["at"] = ""
	r["order"] = {}


func _physics_process(dt: float) -> void:
	if auto_step:
		step(dt)
