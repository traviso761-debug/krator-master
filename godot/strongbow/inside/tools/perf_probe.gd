extends SceneTree
## RTX 5060 Performance Probe for Strongbow Arcology Interior (2026-12-30).
## Measures real FPS, frame ms, draw calls/frame, primitives, and VRAM (MB) across 5 key rooms
## in strongbow_inside.tscn (Vulkan renderer). Run via harness --priority --lane rtx.

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")

const SPOTS := [
	{"name": "t3_hall_device",   "zone": "t3",       "eye": Vector3(4.2, 1.7, 36.8),    "at": Vector3(-0.4, 1.5, 33.5),    "hour": 9.5},
	{"name": "t3_licence_gate",  "zone": "t3",       "eye": Vector3(23.8, 1.7, 25.4),   "at": Vector3(26.8, 1.6, 19.6),    "hour": 16.5},
	{"name": "burned_hoard",     "zone": "burned",   "eye": Vector3(-18.2, -36.6, 0.2), "at": Vector3(-19.2, -37.2, -4.4), "hour": 10.0},
	{"name": "lobby_bazaar",     "zone": "lobby",    "eye": Vector3(0.0, 2.2, 36.5),    "at": Vector3(0.0, 2.8, 9.7),      "hour": 15.5},
	{"name": "terminus_hall",    "zone": "terminus", "eye": Vector3(-12.0, 2.2, 0.0),   "at": Vector3(-65.0, 2.4, 0.0),    "hour": 16.0},
]

var host: Node3D = null
var idx := -1
var sub_frame := 0
var times: Array = []
var draws: Array = []
var prims: Array = []


func _initialize() -> void:
	host = (load("res://strongbow_inside.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(host)


func _place_spot(i: int) -> void:
	var sp: Dictionary = SPOTS[i]
	var zones: Dictionary = host.get("zones")
	var z: Node3D = zones[str(sp["zone"])]
	var cam: Camera3D = host.get("cam")
	host.set("walk_mode", false)
	host.set("sim_hour", float(sp["hour"]))
	var eye_w: Vector3 = z.global_transform * (sp["eye"] as Vector3)
	var at_w: Vector3 = z.global_transform * (sp["at"] as Vector3)
	cam.global_position = eye_w
	cam.look_at(at_w, Vector3.UP)
	host.call("_enter", str(sp["zone"]), true)
	times.clear()
	draws.clear()
	prims.clear()
	sub_frame = 0


func _process(dt: float) -> bool:
	sub_frame += 1
	if idx < 0:
		if sub_frame < 12:
			return false
		idx = 0
		_place_spot(0)
		return false
	if sub_frame <= 18:
		return false
	times.append(dt * 1000.0)
	draws.append(int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
	prims.append(int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))
	if times.size() >= 30:
		times.sort()
		var med_ms := float(times[times.size() / 2])
		var fps := 1000.0 / maxf(med_ms, 0.001)
		var avg_draws := 0.0
		for d: int in draws:
			avg_draws += float(d)
		avg_draws /= float(draws.size())
		var avg_prims := 0.0
		for p: int in prims:
			avg_prims += float(p)
		avg_prims /= float(prims.size())
		var vram_mb := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / (1024.0 * 1024.0)
		print("PERF_SPOT %-18s  fps=%6.1f  med_ms=%5.2f  draws=%4.0f  prims=%7.0f  vram_mb=%6.1f" % [
			SPOTS[idx]["name"], fps, med_ms, avg_draws, avg_prims, vram_mb])
		idx += 1
		if idx >= SPOTS.size():
			print("STRONGBOW_PERF_PROBE DONE")
			quit(0)
			return true
		_place_spot(idx)
	return false
