class_name KDestructWorld
extends Node3D
## The destructible buildings of a place, stepped together (krator/destruct/PLAN.md): the fire between them (a burning
## building's radiant heat on its neighbours' chunks, KDestructParams.FIRE), the causes that reach more than one (a
## blast, a body charging), and a settlement's swap: a lot drawn in a MultiMesh batch is taken out of it (its instances
## zero-scaled, as bp_town.burn_lot does) and drawn as a KDestructible from its first hurt.
##
##   var dw := KDestructWorld.new(); add_child(dw); dw.hazards = hz; dw.fire = fire_fx
##   dw.add(b)                 a KDestructible already taken
##   dw.step(dt)               each frame
##   dw.blast(at, r, force), dw.ram(at, dir, mass, speed, r, h), dw.ignite(at, r)
##   dw.state() -> {building id: its state_record}; dw.apply(state)

var buildings: Array = []      # [KDestructible]
var hazards: KHazardSet = null
var fire: KFireFX = null


func add(b: KDestructible) -> KDestructible:
	if b.get_parent() == null:
		add_child(b)
	buildings.append(b)
	return b


func by_id(bid: String) -> KDestructible:
	for b: KDestructible in buildings:
		if b.id == bid:
			return b
	return null


static func _centre(b: KDestructible) -> Vector3:
	return b.global_position if b.is_inside_tree() else b.position


func step(dt: float) -> void:
	var R := float(KDestructParams.FIRE["radiant_m"])
	var burners: Array = []
	for b: KDestructible in buildings:
		b.heat_in.fill(0.0)
		if b.burning_count() > 0:
			burners.append(b)
	for src: KDestructible in burners:
		var sc := _centre(src)
		var s_ext := maxf(src.w, src.d) * 0.5
		for b: KDestructible in buildings:
			if b == src or b.down:
				continue
			var bc := _centre(b)
			if Vector2(bc.x - sc.x, bc.z - sc.z).length() > R + s_ext + maxf(b.w, b.d) * 0.5:
				continue
			var xf := b.global_transform if b.is_inside_tree() else b.transform
			for i in b.chunks.size():
				if String(b.st[i]["state"]) != "standing" or String(b.chunks[i]["burn_cls"]) == "":
					continue
				var h := src.radiant_at(xf * (b.chunks[i]["aabb"] as AABB).get_center())
				if h > b.heat_in[i]:
					b.heat_in[i] = h
	for b: KDestructible in buildings:
		b._by_world = true
		b.advance(dt, fire)


func blast(at: Vector3, radius: float, force: float) -> Array:
	preload("res://krator/feel/kcam_feel.gd").add_trauma(clampf(force / 100.0, 0.2, 0.8), at, radius * 8.0)
	var out: Array = []
	for b: KDestructible in buildings:
		out.append_array(b.blast(at, radius, force))
	return out


## a body charging: every building its box meets this step, nearest first; it goes on with what energy is left
func ram(at: Vector3, dir: Vector3, mass: float, speed: float, r: float, h: float, ahead: float = 0.5) -> Dictionary:
	var res := {"speed": speed, "stopped": false, "broke": [], "hit": false}
	var order := buildings.duplicate()
	order.sort_custom(func(a: KDestructible, b: KDestructible) -> bool: return _centre(a).distance_to(at) < _centre(b).distance_to(at))
	for b: KDestructible in order:
		if float(res["speed"]) <= 0.0:
			break
		var r2 := b.ram(at, dir, mass, float(res["speed"]), r, h, ahead)
		if bool(r2["hit"]):
			res["hit"] = true
			(res["broke"] as Array).append_array(r2["broke"])
			res["speed"] = r2["speed"]
			if bool(r2["stopped"]):
				res["stopped"] = true
				break
	return res


func ignite(at: Vector3, radius: float) -> int:
	var n := 0
	for b: KDestructible in buildings:
		n += b.ignite(at, radius)
	return n


func state() -> Dictionary:
	var out := {}
	for b: KDestructible in buildings:
		out[b.id] = b.state_record()
	return out


func apply(s: Dictionary) -> void:
	for bid: String in s:
		var b := by_id(bid)
		if b != null:
			b.apply_state(s[bid])


## a settlement's lot drawn in its MultiMesh batches (KratorMultikitCity.build_plan's Buildings/<pid>_s<i>), taken out of
## them and drawn as a KDestructible from now: its instances there zero-scaled (found by the lot's transform), the new
## building at the same place. Returns it (null when the proto is not loaded)
func swap_lot(city: KratorMultikitCity, buildings_root: Node, pid: String, lot_xf: Transform3D, bid: String, o: Dictionary = {}) -> KDestructible:
	if not city.protos.has(pid):
		return null
	for mm_v: Node in buildings_root.get_children():
		var mmi := mm_v as MultiMeshInstance3D
		if mmi == null or String(mmi.get_meta("krator_proto", "")) != pid or mmi.multimesh == null:
			continue
		var mm := mmi.multimesh
		for k in mm.instance_count:
			var t := mm.get_instance_transform(k)
			if t.origin.distance_to(lot_xf.origin) < 0.05:
				mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ONE * 0.001), t.origin))
	var b := KDestructible.new()
	b.name = ("Destruct_" + bid).validate_node_name()
	if buildings_root.get_parent() != null:  # the swapped building can fall: it must stop hiding what stands behind it
		KratorOccluders.remove_building_at(buildings_root.get_parent(), lot_xf.origin)
	var oo := o.duplicate()
	oo["id"] = bid
	oo["xf"] = lot_xf
	add_child(b)
	b.take(pid, city.protos[pid], oo, hazards)
	buildings.append(b)
	return b
