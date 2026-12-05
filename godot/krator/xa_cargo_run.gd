extends Node
## THE CARGO RUN (2026-12-05): a cargo ferry's work at the quays of a KratorWatercraftSpline. Put it under the spline (or
## anywhere, with `spline` set), name each vessel's stops and what is done at each, and it works the hold while the vessel
## is docked: the stop's order (land these goods, then take on those) at the porters' pace (XaCargoHold.work), the packs
## redrawn as they move (XaCargoFerry.sync_cargo), the vessel held at the quay (set_busy) until the order is worked or can
## go no further. Goods leave one stock and arrive in another, whole packs, exactly: a host's ledger counts what is aboard
## with add_to_totals.
##
##   var run := XaCargoRun.new()
##   spline.add_child(run)                     # (setup the spline first: the vessels' hulls must exist)
##   run.serve("cargo_0", {
##       "Harbour Quays": {"stock": places["xa_harbour_quay"]["stock"], "unload": {"tea": 20}, "load": {"grain": 60}},
##       "Bay Islet":     {"stock": places["xa_islet_store"]["stock"], "unload": {"grain": 60}, "load": {"tea": 20}},
##   })
##   run.hold("cargo_0")                       # its XaCargoHold
##   run.add_to_totals(tot)                    # every served hold's goods into a ledger's totals
## The stocks are the host's own Dictionaries (good -> units), changed in place. Each visit starts a fresh order from the
## stop's lines; what could not be done is kept in run.visits (the last order of each visit, its "short" lines).
const Ferry := preload("res://krator/xa_cargo_ferry.gd")
const Hold := preload("res://krator/xa_cargo_hold.gd")

@export var auto_step := true

var spline: Node = null
var routes := {}            # vessel id -> {stops, order, at}
var visits: Array = []      # [{vessel, stop, moved, short}] one a finished visit


func _ready() -> void:
	_bind()


## the spline: the one set, or the parent if it is one; its cast_off signal heard once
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


## the vessel's hold (null when the vessel has no hull)
func hold(vessel_id: String) -> RefCounted:
	var hull := _hull(vessel_id)
	return Ferry.hold_of(hull) if hull != null else null


func add_to_totals(tot: Dictionary) -> void:
	for id: String in routes.keys():
		var h := hold(id)
		if h != null:
			h.add_to_totals(tot)


## the work of dt seconds at every quay where a served vessel lies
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
		if str(r["at"]) != at:   # a new visit: a fresh order from the stop's lines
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
