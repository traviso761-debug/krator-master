extends "res://kyrene_fall/kf_trail.gd"
## KYRENE'S TRAIL ON THE DRAWN MAP (openworld/kyrene-fall/PLAN.md section 4, K6): kf_trail.gd asked in the drawn world's own metres (the
## sphere frame, godot/se_basins/places.json). A drawn point is carried back to the model's px by the places' lattice, and the trail's
## density there is read as it is in the scene, per km2 as walked: a drawn km2 looks as thick as a real one, the 963 km track is 48 km.
## The cells are hashed in drawn metres, so the field is the same whichever way one comes, and in any order.
##
## Kept clear in the drawn world (the scene's keep and picked radii are real kilometres, which the 1:20 map shrinks to nothing round a
## 1:1 town): KEEP_SETT metres round a settlement, KEEP_STATION round a station's pin; thinner within PICKED of a settlement.

const KEEP_SETT := 1500.0
const KEEP_STATION := 500.0
const PICKED := 6000.0

var _map := {}
var _towers: Array = []
var _sett: Array[Vector2] = []
var _stations: Array[Vector2] = []


func _init(fall: Dictionary, places: Dictionary = {}, region: RefCounted = null) -> void:
	super(fall)
	_map = places.get("trail_map", {})
	_towers = places.get("towers", [])
	for s: Dictionary in (places.get("settlements", {}) as Dictionary).values():
		_sett.append(Vector2(s.drawn[0], s.drawn[1]))
	if region != null:
		for st: Dictionary in ((region.call("se") as Dictionary).get("stations", {}) as Dictionary).values():
			_stations.append(Vector2(st.drawn[0], st.drawn[1]))


## the model px under a drawn point (sphere frame), or INF off the lattice
func px_at(x: float, z: float) -> Vector2:
	if _map.is_empty():
		return Vector2.INF
	var fu := (x - float(_map.u0)) / float(_map.step)
	var fv := (z - float(_map.v0)) / float(_map.step)
	var nu := int(_map.nu)
	var nv := int(_map.nv)
	if fu < 0.0 or fv < 0.0 or fu >= nu - 1 or fv >= nv - 1:
		return Vector2.INF
	var i := int(fu)
	var j := int(fv)
	var a := fu - i
	var b := fv - j
	var P: Array = _map.px
	var Q: Array = _map.py
	var k := j * nu + i
	return Vector2(lerpf(lerpf(P[k], P[k + 1], a), lerpf(P[k + nu], P[k + nu + 1], a), b),
		lerpf(lerpf(Q[k], Q[k + 1], a), lerpf(Q[k + nu], Q[k + nu + 1], a), b))


## pieces a km2 of a class at a drawn place (sphere frame)
func density(kind: String, x: float, z: float) -> float:
	var p := px_at(x, z)
	if p.x == INF:
		return 0.0
	var w := Vector2(x, z)
	var thin := 1.0
	for s in _sett:
		var r := w.distance_to(s)
		if r < KEEP_SETT:
			return 0.0
		if r < PICKED:
			thin *= 0.15 + 0.85 * (r - KEEP_SETT) / (PICKED - KEEP_SETT)
	for s in _stations:
		if w.distance_to(s) < KEEP_STATION:
			return 0.0
	return super.density(kind, p.x * 2000.0, p.y * 2000.0) * thin


## the tower-sized pieces within r of a drawn place: [x, z, size m, shape 0-1, yaw]
func towers(x: float, z: float, r: float) -> Array:
	var out := []
	for i in _towers.size():
		var t: Array = _towers[i]
		if Vector2(t[0] - x, t[1] - z).length() < r and _clear_of_towns(t):
			out.append([float(t[0]), float(t[1]), float(t[2]), KRand.unit(KRand.hash_ints(74, [i, 0])), atan2(-TRACK.y, TRACK.x) + 1.2 * (KRand.unit(KRand.hash_ints(74, [i, 1])) - 0.5)])
	return out


func _clear_of_towns(t: Array) -> bool:
	var w := Vector2(t[0], t[1])
	for s in _sett:
		if w.distance_to(s) < KEEP_SETT + float(t[2]):
			return false
	for s in _stations:
		if w.distance_to(s) < KEEP_STATION + float(t[2]):
			return false
	return true
