extends "res://sanctum/sn_zone.gd"
## A ZONE OF THE HOUSE OF THE NINTH SPOKE: the Sanctum's (its lamps, bakes, probes, doors, movers and uses), with the plan of this house, lamps that keep
## the hours, and the hands a trap has. In a builder:
##   z.call("lit", lamp, "day" | "night" | "dawn" | "dusk")     the lamp is at its full strength then, and out when it is not
##   z.call("snare", at, r, act, {when, again})                  whoever sets foot there (a trap: `act` is called once)

const BnPlan := preload("res://black_ninth/bn_plan.gd")

var hours: Array = []                  # [Light3D, energy, when, floor]
var snares: Array = []                 # [centre, radius or half sizes, act, when, armed, again, inside]


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (BnPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	pticks.append(_tick_snares)


func finish(static_root: Node3D) -> void:
	super.finish(static_root)
	at_hour(float(host.call("day_k")) if host.has_method("day_k") else 0.0, 0.0, 18.0)


func lit(l: Light3D, when: String, least := 0.0) -> Light3D:
	hours.append([l, l.light_energy, when, least])
	return l


func at_hour(day: float, dawn: float, _h: float) -> void:
	for q: Array in hours:
		var l: Light3D = q[0]
		if not is_instance_valid(l):
			continue
		var k := day
		match str(q[2]):
			"night": k = 1.0 - day
			"dawn": k = dawn
			"dusk": k = 4.0 * day * (1.0 - day)
		k = lerpf(float(q[3]), 1.0, k)
		l.light_energy = float(q[1]) * k
		l.visible = k > 0.004


## r: a radius, or half sizes across the zone's axes (Vector3)
func snare(at: Vector3, r: Variant, act: Callable, o := {}) -> void:
	snares.append({"at": at, "r": r, "act": act, "when": o.get("when", Callable()), "again": o.get("again", false), "armed": true, "in": false, "out": o.get("out", Callable())})


func _tick_snares(_dt: float) -> void:
	if snares.is_empty() or host == null or not bool(host.get("walk_mode")) or not (host.get("haul_now") as Dictionary).is_empty():
		return
	var p := transform.affine_inverse() * ((host.get("walker") as Node3D).global_position)
	for q: Dictionary in snares:
		var d := p - (q["at"] as Vector3)
		var is_in: bool
		if q["r"] is Vector3:
			var h: Vector3 = q["r"]
			is_in = absf(d.x) < h.x and absf(d.y) < h.y and absf(d.z) < h.z
		else:
			is_in = Vector2(d.x, d.z).length() < float(q["r"]) and absf(d.y) < 1.2
		if is_in and not bool(q["in"]) and bool(q["armed"]) and (not (q["when"] as Callable).is_valid() or bool((q["when"] as Callable).call())):
			q["armed"] = bool(q["again"])
			(q["act"] as Callable).call()
		elif not is_in and bool(q["in"]) and (q["out"] as Callable).is_valid():
			(q["out"] as Callable).call()
		q["in"] = is_in


## (the Sanctum's stores and hangings are its own plan's: this house draws its stores where its rooms are drawn)
func stores() -> void:
	if ResourceLoader.exists("res://black_ninth/bn_stores.gd"):
		(load("res://black_ninth/bn_stores.gd") as Script).call("draw", self)


func portieres(_kit: Kit, _o: Dictionary) -> void:
	pass
