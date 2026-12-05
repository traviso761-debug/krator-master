## THE XANADU SPHERE'S GROUND, STREAMED ROUND THE EYE, WITH A FLOATING ORIGIN (milestone X1; D10: the Eastern Highlands' ring
## lineage, openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md).
##
## krator/eh_region_ground.gd's rings, chunks, collision, lagunas and streams, fed by the Xanadu sphere's bake
## (openworld/xanadu-sphere/tools/bake_xanadu_ground.py: godot/data/xanadu-ground/, git-ignored), with Erehwon's station bake
## (godot/data/erehwon-vale/erehwon/) blended in round the city as the town's own ground. The scene's frame is Erehwon's seat
## (data_dir names the station, as ehighlands_open.gd names Guari's), so erewhon.gd's coordinates hold here.
##
## THE FLOATING ORIGIN (godot/krator/world_stream.gd's rule: rebase when the eye passes 4 km from it). The sphere is 1,160 x 886
## km, and float32 positions 300 km out step by 3 cm. So two frames:
##   - the SCENE frame (metres east and south of Erehwon's seat): the ground's chunks, its collision, its water and the towns
##     live in it, all under one anchor node placed at -origin;
##   - the LOCAL frame (the scene frame less `origin`): the walker, the camera and whatever the scene builds round them. Their
##     positions stay within REBASE of zero, so their float32 steps stay under a millimetre wherever they are on the sphere.
## `origin` is a whole number of metres (snapped to SNAP), so an anchor at -origin plus a chunk's corner (a multiple of its 256 m
## and larger) is exact in float32: the ground never shifts under the walker at a rebase.
## Calls in the local frame: local_h(), local_to_scene(), scene_to_local(). height_at() and the rest of es_ground's sampler
## stay in the scene frame (the towns' builders, the bake's records and the table use it).
extends "res://krator/eh_region_ground.gd"

const XA_IDX_DIR := "res://data/xanadu-ground/"
## THE DRAWN WORLD (X1-C: world_map's adopted 1:30 world with Abora's lens, no place held; openworld/xanadu-sphere/tools/
## bake_drawn_ground.py, git-ignored). The same format in drawn metres, Erehwon drawn where it is, so `off` and the scene's
## frame are the same; it carries no town's own bake (no town is held 1:1: each is rebuilt on the drawn ground) and gives each
## place's drawn point (idx "towns": id -> [x, z, ground]). use_drawn() before load_data()
const DRAWN_DIR := "res://data/xanadu-drawn/"
const STATION_DIR := "res://data/erehwon-vale/erehwon/"
const REBASE := 4000.0                # world_stream.gd's
const SNAP := 64.0

signal rebased(delta: Vector3)

var origin := Vector2.ZERO            # the local frame's zero in the scene frame (metres; a multiple of SNAP)
var anchor: Node3D = null             # the node holding the scene-frame content (the scene's), placed at -origin
var rebases := 0
var drawn := false                    # the drawn world's bake (use_drawn)


func _init() -> void:
	idx_dir = XA_IDX_DIR
	data_dir = STATION_DIR


func use_drawn() -> void:
	idx_dir = DRAWN_DIR
	drawn = true


## a place's drawn point in the sphere's frame (the drawn bake's table), or (INF, INF) when the bake has none
func drawn_point(id: String) -> Vector2:
	var tw: Variant = idx.get("towns")
	if not (tw is Dictionary) or not (tw as Dictionary).has(id):
		return Vector2(INF, INF)
	var v: Array = (tw as Dictionary)[id]
	return Vector2(float(v[0]), float(v[1]))


## the sphere's frame (the bake's, towns.json's) to the scene's: metres from px 960,1540 to metres from Erehwon's seat
func sphere_to_scene(x: float, z: float) -> Vector2:
	return Vector2(x - off.x, z - off.y)


func scene_to_sphere(x: float, z: float) -> Vector2:
	return Vector2(x + off.x, z + off.y)


func local_to_scene(p: Vector3) -> Vector3:
	return Vector3(p.x + origin.x, p.y, p.z + origin.y)


func scene_to_local(p: Vector3) -> Vector3:
	return Vector3(p.x - origin.x, p.y, p.z - origin.y)


## the ground under a local-frame point
func local_h(x: float, z: float) -> float:
	return height_at(x + origin.x, z + origin.y)


## move the local frame's zero to (a snapped) scene point; the anchor follows. Returns the delta every local-frame node must
## be moved by (the walker, the camera, the scene's local roots): new local = old local + delta
func rebase_to(scene_x: float, scene_z: float) -> Vector3:
	var was := origin
	origin = Vector2(roundf(scene_x / SNAP) * SNAP, roundf(scene_z / SNAP) * SNAP)
	if anchor != null:
		anchor.position = Vector3(-origin.x, 0.0, -origin.y)
	var delta := Vector3(was.x - origin.x, 0.0, was.y - origin.y)
	if delta != Vector3.ZERO:
		rebases += 1
		stats["rebases"] = rebases
		rebased.emit(delta)
	return delta


## the rebase rule: the eye (local frame) more than REBASE from zero on either axis brings the origin to it. Returns the delta
## (zero when nothing moved)
func maybe_rebase(local_eye: Vector3) -> Vector3:
	if absf(local_eye.x) > REBASE or absf(local_eye.z) > REBASE:
		return rebase_to(local_eye.x + origin.x, local_eye.z + origin.y)
	return Vector3.ZERO


## the scene's update, in the local frame: the rings, the collision and the water round the eye
func update_local(local_eye: Vector3, local_walker: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	var w := local_walker if local_walker.x == INF else local_to_scene(local_walker)
	update(local_to_scene(local_eye), w)
