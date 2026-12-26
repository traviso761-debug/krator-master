extends MeshInstance3D
## THE RANGES' SHADE FOR WHAT THE ENGINE LIGHTS (2026-12-26; --no-shade-sheet). The sun's shadow map holds what stands within some 320 m, and a mountain
## 5 km off is not in it. The ground, the plants and the rocks work its shade out themselves (lib/klight_horizon). A man, a beast, a wagon, a bridge, water
## and every plain material do not, and stood sunlit on the dark floor of a valley.
## Here a sheet lies some way toward the sun over the land round the eye. It only casts a shadow, and is solid where the ranges' shade is full: so the sun's
## own shadow map tells them all, at whatever height they are (what the ranges hide the sun from on the ground, they hide it from all along that ray).
## Only where the shade is full, asked for some metres over the highest ground round each point: what works its shade out for itself is dark
## there already, so no edge of the sheet ever shows on it.
##   KHorizonSheet.hang(<khorizon_march.gd, set up>, <krator/sky.gd>, <the scene's frame, a Node3D>)

const SHADER := preload("res://shaders/khorizon_sheet.gdshader")
const CELL := 20.0
const MOVE := 60.0           # it is laid again once the eye has gone so far
const TURN := 0.99998        # or the sun has turned some .36 degrees (a cosine)
const OVER := 6.0            # m over the highest ground round a point
const LIFT := 500.0
const MAYBE := 0.12          # a cell is laid where the shade may be full before the next laying (the shader has the last word)

var march: Node = null
var cam: Camera3D = null     # (or the view's own)
var sun: DirectionalLight3D = null
var stats := {}

var _at := Vector2(INF, INF)
var _to := Vector3.ZERO
var _task := -1
var _res := {}
var _land := {}              # [where, its heights, how far over them]: the sun turns more often than the eye goes 60 m


static func wanted() -> bool:
	return not (OS.get_cmdline_user_args().has("--no-shade-sheet") or OS.get_cmdline_user_args().has("--no-horizon"))


static func hang(p_march: Node, sky: Object, anchor: Node3D) -> Node3D:
	if sky == null or anchor == null or not wanted():
		return null
	var s: MeshInstance3D = load("res://krator/khorizon_sheet.gd").new()
	s.set("march", p_march)
	s.set("sun", sky.get("sun"))
	anchor.add_child(s)
	return s


func _ready() -> void:
	name = "ShadeSheet"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("lift", LIFT)
	material_override = m
	visible = false


func _exit_tree() -> void:
	settle()


## the worker joined, and what it laid drawn
func settle() -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
		_apply(_res)


func _process(_dt: float) -> void:
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if march == null or sun == null or not is_inside_tree():
		return
	var c := cam if cam != null else get_viewport().get_camera_3d()
	if c == null:
		return
	var e := (get_parent() as Node3D).to_local(c.global_position) if get_parent() is Node3D else c.global_position
	var at := Vector2(e.x, e.z)
	var to := sun.global_transform.basis.z.normalized()
	if at.distance_to(_at) < MOVE and to.dot(_to) > TURN:
		return
	_at = at
	_to = to
	var r := reach()
	_task = WorkerThreadPool.add_task(func() -> void: _res = lay(at, to, r), false, "shade sheet")


## how far round the eye: as far as the sun's shadow map
func reach() -> float:
	return (sun.directional_shadow_max_distance if sun != null else 320.0) + 2.0 * CELL


func _apply(r: Dictionary) -> void:
	stats = r.get("stats", {})
	var idx: PackedInt32Array = r.get("idx", PackedInt32Array())
	visible = not idx.is_empty()
	if not visible:
		return
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = r["verts"]
	a[Mesh.ARRAY_TEX_UV] = r["over"]
	a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh = m
	custom_aabb = m.get_aabb().grow(LIFT)        # (the shader sets it that far toward the sun)
	position = r["mid"]


## the sheet round a point of the scene frame for a sun that way: {verts, over, idx, mid, stats}. Only reads the region (a worker)
func lay(at: Vector2, to: Vector3, r: float) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var out := {"stats": {"cells": 0, "ms": 0.0}, "idx": PackedInt32Array()}
	var hl := Vector2(to.x, to.z).length()
	if to.y <= 0.0 or hl < 1e-4 or to.y / hl > 1.2:
		return out                   # (night, and a sun too high for any range: lib/klight_horizon)
	var n := ceili(r / CELL)
	var w := 2 * n + 1
	var i0 := roundi(at.x / CELL) - n
	var j0 := roundi(at.y / CELL) - n
	var H := PackedFloat32Array()
	var U := PackedFloat32Array()
	if _land.get("key") == [i0, j0, w]:
		H = _land["H"]
		U = _land["U"]
	else:
		H.resize(w * w)
		U.resize(w * w)
		var ground: Object = march.get("region")
		for j in w:
			for i in w:
				H[j * w + i] = float(ground.call("height_at", (i0 + i) * CELL, (j0 + j) * CELL))
		for j in w:
			for i in w:
				var top := H[j * w + i]
				for q in 9:
					top = maxf(top, H[clampi(j + q / 3 - 1, 0, w - 1) * w + clampi(i + q % 3 - 1, 0, w - 1)])
				U[j * w + i] = top - H[j * w + i] + OVER
		_land = {"key": [i0, j0, w], "H": H, "U": U}
	var mid := Vector3((i0 + n) * CELL, H[n * w + n], (j0 + n) * CELL)
	var verts := PackedVector3Array()
	var over := PackedVector2Array()
	var dark := PackedByteArray()
	verts.resize(w * w)
	over.resize(w * w)
	dark.resize(w * w)
	for j in w:
		for i in w:
			var k := j * w + i
			var p := Vector3((i0 + i) * CELL, H[k], (j0 + j) * CELL)
			verts[k] = p - mid
			over[k] = Vector2(U[k], 0.0)
			dark[k] = 1 if float(march.call("shade_at", p + Vector3(0.0, U[k], 0.0), to)) < MAYBE else 0
	var idx := PackedInt32Array()
	var cells := 0
	for j in w - 1:
		for i in w - 1:
			var k := j * w + i
			if dark[k] + dark[k + 1] + dark[k + w] + dark[k + w + 1] == 0:
				continue
			cells += 1
			idx.append_array(PackedInt32Array([k, k + 1, k + w, k + 1, k + w + 1, k + w]))
	out["verts"] = verts
	out["over"] = over
	out["idx"] = idx
	out["mid"] = mid
	out["stats"] = {"cells": cells, "of": (w - 1) * (w - 1), "ms": (Time.get_ticks_usec() - t0) / 1000.0}
	return out
