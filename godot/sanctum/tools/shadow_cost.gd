extends SceneTree
## WHICH LAMP DRAWS ITS SHADOW ANEW IN EVERY FRAME, AND WHAT THAT COSTS. A lamp's shadow is kept from frame to frame as long as nothing in
## its reach changes; one leaf that sways there, or one figure that breathes, and everything in its reach is drawn again, six times over for
## a cube. No picture shows it. One view after another, standing still:
##
##   python3 tools/harness.py lock --lane arc --stall 10 --desc "which shadows are drawn anew" -- \
##     godot --path godot --resolution 320x180 --script res://sanctum/tools/shadow_cost.gd -- --zones=<zones> --job=<views>.json [--most=12] [--every]
##
## views: a batch as for pictures ([{zone, eye, at, fov}, ...]). For each it prints the draw calls of what is seen and of the shadows, a frame,
## then the lamps whose shadows are drawn anew, the dearest first: draw calls a frame, how many things in its reach move by their own shader (or
## are somebody's, or lie elsewhere than a few frames ago: a wheel that turns, a balance that never quite stops), and who they are. Only lamps
## with such a thing in reach are tried; `--every`: all of them, when the sum does not come out.
var scene := "res://sanctum.tscn"
var host: Node = null
var views: Array = []
var i := -1
var n := 0
var most := 12
var lamps: Array = []      # [light, draw calls]
var sway: Array = []       # [what moves, its box]
var lay := {}              # where everything lay when the view had come to rest
var every := false
var j := 0
var base := 0.0
var sum := 0.0
var tot := 0
const REST := 40           # frames until a view has settled
const LOOK := 2            # frames a reading is the mean of


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--job="):
			views = JSON.parse_string(FileAccess.get_file_as_string(a.substr(6)))
		if a.begins_with("--most="):
			most = int(a.substr(7))
		if a == "--every":
			every = true
		if a.begins_with("--scene="):      # (another house on this machinery: res://black_ninth.tscn)
			scene = a.substr(8)
	host = (load(scene) as PackedScene).instantiate()
	root.add_child(host)


func _calls(kind: int) -> int:
	return RenderingServer.viewport_get_render_info(root.get_viewport_rid(), kind, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)


func _look(v: Dictionary) -> void:
	host.set("walk_mode", false)
	var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
	var d := (Vector3(v["at"][0], v["at"][1], v["at"][2]) - e).normalized()
	host.set("yaw", atan2(-d.x, -d.z))
	host.set("pitch", asin(d.y))
	(host.get("cam") as Camera3D).global_position = e
	(host.get("cam") as Camera3D).fov = float(v.get("fov", 72.0))
	if v.has("zone") and host.has_method("_enter"):
		host.call("_enter", str(v["zone"]), true)


# the shader moves the thing itself (TIME where the corners are placed): the engine then holds no shadow it falls into
static var _mv := {}
static func moves(m: Material) -> bool:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null:
		return false
	if not _mv.has(sm.shader):
		var s := sm.shader.code
		var a := s.find("void vertex(")
		var hit := false
		if a >= 0:
			var d := 0
			var p := s.find("{", a)
			for q in range(p, s.length()):
				var c := s[q]
				d += 1 if c == "{" else (-1 if c == "}" else 0)
				if d == 0:
					hit = s.substr(p, q - p).contains("TIME")
					break
		_mv[sm.shader] = hit
	return _mv[sm.shader]


# everything that throws a shadow and moves by its own shader, or is somebody's (sn_folk.gd: those move when their bodies do), or is a cloud of
# particles, which counts as moved in every frame, though a mote that is see-through throws no shadow at all
func _find_movers() -> void:
	sway.clear()
	for g: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or not g.is_visible_in_tree():
			continue
		var hit: bool = moves(g.material_override) or String(g.name).begins_with("Shade_") or g is GPUParticles3D or g is CPUParticles3D or (lay.has(g) and lay[g] != g.global_transform)
		if not hit and g.material_override == null:
			var me: Mesh = (g as MeshInstance3D).mesh if g is MeshInstance3D else ((g as MultiMeshInstance3D).multimesh.mesh if g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null else null)
			if me != null:
				for s in me.get_surface_count():
					hit = hit or moves(me.surface_get_material(s))
		if hit:
			sway.append([g, g.global_transform * g.get_aabb()])


func _movers(l: Light3D) -> PackedStringArray:
	var out := PackedStringArray()
	var reach := l.global_transform * l.get_aabb()
	for q: Array in sway:
		if ((q[0] as GeometryInstance3D).layers & l.light_cull_mask) != 0 and reach.intersects(q[1]):      # (the light's own mask wakes it, whatever its shadow leaves out)
			out.append(str((q[0] as Node).name))
	return out


func _process(_dt: float) -> bool:
	n += 1
	if i < 0:
		if n < 4:
			return false
		i = 0
		n = 0
		_look(views[0])
		return false
	if n < REST:
		return false
	if n == REST:
		sum = 0.0
		tot = 0
		lay.clear()
		for g: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
			if g.is_visible_in_tree():
				lay[g] = g.global_transform
		return false
	if j == 0 and lamps.is_empty() and n <= REST + LOOK:
		sum += _calls(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW)
		tot += 1
		if tot == LOOK:
			base = sum / tot
			_find_movers()
			var all := 0
			for l: Light3D in root.find_children("*", "Light3D", true, false):
				if l.shadow_enabled and l.is_visible_in_tree():
					all += 1
					if every or not _movers(l).is_empty():
						lamps.append([l, 0.0])
			print("%s %s: %d draw calls seen, %d for shadows, in every frame; %d lamps with a shadow, something moves in the reach of %d" % [views[i].get("zone", ""), str(views[i].get("out", "")).get_file(),
				_calls(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE), base, all, lamps.size()])
			j = 1
			if lamps.is_empty() or base < 1.0:
				return _next()
			(lamps[0][0] as Light3D).shadow_enabled = false
			n = REST + 100
		return false
	# one lamp after another without its shadow: what is missing then was its own
	var k := n - (REST + 100)
	if k <= 2:
		sum = 0.0
		tot = 0
		return false
	sum += _calls(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW)
	tot += 1
	if tot < LOOK:
		return false
	lamps[j - 1][1] = base - sum / tot
	(lamps[j - 1][0] as Light3D).shadow_enabled = true
	if j == lamps.size():
		return _next()
	(lamps[j][0] as Light3D).shadow_enabled = false
	j += 1
	n = REST + 100
	return false


func _next() -> bool:
	lamps.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	for q: Array in lamps.slice(0, most).filter(func(e: Array) -> bool: return e[1] > 0.5):
		var l: Light3D = q[0]
		var mv := _movers(l)
		var who := {}
		for s: String in mv:
			who[s.get_slice("_h", 0)] = int(who.get(s.get_slice("_h", 0), 0)) + 1
		var reach := (l as OmniLight3D).omni_range if l is OmniLight3D else ((l as SpotLight3D).spot_range if l is SpotLight3D else 0.0)
		var by := PackedStringArray()
		for s: String in who.keys().slice(0, 6):
			by.append("%s x%d" % [s, who[s]])
		print("  %6d  %s (%s, reach %d m, at %s): %d things move in it: %s" % [q[1], l.name, l.get_class(), int(reach), str(l.global_position.snappedf(0.1)), mv.size(), ", ".join(by)])
	lamps.clear()
	j = 0
	i += 1
	n = 0
	if i >= views.size():
		quit()
		return true
	_look(views[i])
	return false
