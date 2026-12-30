extends SceneTree
## ONE ZONE BY ITSELF (2026-12-29): a zone of the Black Ninth with its own lamps, its own bounced light, its own air and exposure, and nothing of the house round it: a picture in
## minutes and in half the memory. And the place to try what a room's bounced light does with other lamps, another strength or another bake, without touching the builder.
##
##   python3 tools/harness.py lock --desc "<session>: studio, the library" --priority --lane rtx -- \
##     godot --path godot --resolution 1280x720 --script res://black_ninth/tools/studio.gd -- --views=41,42
##
##   --views=41,42,107b     standard views (black_ninth/views.json), by the beginnings of their names; all of one zone
##   --zone=s2 --eyes=[[x,y,z, ax,ay,az, fov], ..]      or any other eyes, in the zone's own axes
##   --out=<folder>         where the pictures go (user://studio): <name>_<view>_<pass>.png. Each line that says so gives the share under 12 of 255 and the mean, as tools/dark.py has them
##   --name=<word>          the first word of the pictures' names (the zone's)
##   --builder=<path>       another builder than black_ninth/bn_z_<zone>.gd: a copy in which something is tried (res:// or a full path)
##   '--passes=now;once;once*1.35;once*1.35!;now:-WestWall,Paper*4'      every eye once for every pass (now). A pass is
##                            now | once | white    the bake as the builder has it | no repeated part in white (`"once": true`) | every repeated part in white as well (without it)
##                            *1.35                 the boxes' "energy" times so much
##                            :A,B or :-A,B         only the lamps whose names begin so are in the bake, or all but those; A*4: A's share in it times 4
##                            ! or ? or # (last)    not the room but its volume: the light in the cells, their colours, what they give of themselves
##   --lamps                 says which lamps are in the bake, how strong and how far, and ends (this one runs --headless too)
##   --frames=24             how long each picture is waited for (the air and the mirrors need some twenty; a software renderer takes a second for each)
##   --small                 every scan at half its size: for a machine that is short of memory
##   --quick                 no bake at all, a flat light instead: is it built, does it stand right
##
## WHAT IT DOES NOT SHOW, so that nobody cures it in the builder:
##   - the neighbours: a well, a doorway, a window to another zone is black (the garden's well alone is 11 % of view 49), and so is the sky; the outer zones (gorge, court, shell) are of no
##     use here. Their lamps that reach in are missing too, and their bounced light;
##   - people, and whatever a visitor or the hour sets going: traps, the travelling lantern of view 102; it is always night, and every flag of the game is unset;
##   - the last word on brightness: it was never laid beside the whole house like for like. Good for "which of two", not for "how much".
## What it bakes it takes out of the store (user://sanctum) again when it ends; what the house had baked before, it uses and leaves.

const Kit := preload("res://sanctum/sn_kit.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const DIR := "res://black_ninth/"
const Plan := preload("res://black_ninth/bn_plan.gd")
const Grade := preload("res://black_ninth/bn_grade.gd")
const Bounce := preload("res://black_ninth/bn_bounce.gd")


## what the builders ask of the house while they build and in their ticks: nobody is there, nothing has happened, it is night
class Host extends Node:
	var active := ""
	var walk_mode := false
	var haul_now := {}
	var its_layer := {}
	var its_order: Array = []
	var its_builders := {}
	var cam: Camera3D = null
	var walker: Node3D = null
	var touch: Object = null
	var sky: Object = null
	var town_root: Node3D = null
	var zones := {}
	var frames := {}
	var flags := {}
	var inv := {}
	var by_sun: Array = []
	var mats: RefCounted = null
	var yaw := 0.0
	var pitch := 0.0
	var dark := 0.0
	var sim_hour := 23.0
	var sim_day := 183
	func hour() -> float: return sim_hour
	func day_k() -> float: return 0.0
	func dawn_k() -> float: return 0.0
	func eye_feet() -> Vector3: return Vector3(0.0, 500.0, 0.0)      # (far from every trap)
	func zone_of(_a = null) -> String: return active
	func has(_a = null, _b = null) -> bool: return false
	func flag(_a = null, _b = null) -> bool: return false
	func carries(_a = null, _b = null) -> bool: return false
	func paid(_a = null, _b = null) -> bool: return false
	func bowed(_a = null, _b = null) -> bool: return false
	func someone_near(_a = null, _b = null, _c = null, _d = null) -> bool: return false
	func give(_a = null, _b = null, _c = null, _d = null) -> bool: return false
	func pay(_a = null, _b = null, _c = null) -> bool: return false
	func set_flag(_a = null, _b = null) -> void: pass
	func sound(_a = null, _b = null, _c = null, _d = null) -> void: pass
	func toast(_a = null, _b = null, _c = null) -> void: pass
	func haul(_a = null, _b = null, _c = null, _d = null) -> void: pass
	func haul_in(_a = null, _b = null, _c = null, _d = null) -> void: pass
	func hand_over(_a = null, _b = null, _c = null) -> void: pass
	func pass_time(_a = null, _b = null, _c = null) -> void: pass
	func stand(_a = null, _b = null, _c = null) -> void: pass
	func lean(_a = null, _b = null, _c = null) -> void: pass
	func bow(_a = null, _b = null) -> void: pass
	func take(_a = null, _b = null) -> void: pass
	func wear_mask(_a = null, _b = null) -> void: pass


class Small extends Mats:
	func _read(p: String, kind: String) -> Image:
		var im := super(p, kind)
		if im != null and im.get_width() > 1024:
			im.clear_mipmaps()
			im.resize(im.get_width() / 2, im.get_height() / 2, Image.INTERPOLATE_BILINEAR)
			im.generate_mipmaps(kind == "normal")
		return im


var o := {"out": "user://studio", "passes": "now", "frames": "24"}
var zone := ""
var zz: Node3D
var host: Host
var at := Transform3D.IDENTITY
var cam: Camera3D
var env: Environment
var eyes: Array = []                      # [[name, eye, at, fov], ..] in the world
var passes: PackedStringArray = []
var bounce: RefCounted = null
var chosen: Array = []                    # the lamps in the bake, as the house chooses them
var had := {}                             # what lay in the store before
var mine := {}                            # ... and what was put there from here
var asked: Array = []                     # of each box: what its builder says of "once"
var baked := ""                           # which bake lies in the boxes now
var fresh := 0
var i := 0
var p := 0
var wait := 0
var frame := 0
var t0 := 0


func _initialize() -> void:
	t0 = Time.get_ticks_msec()
	for a: String in OS.get_cmdline_user_args():
		var q := a.trim_prefix("--").split("=", true, 1)
		o[q[0]] = q[1] if q.size() > 1 else "1"
	var all: Array = JSON.parse_string(FileAccess.get_file_as_string(DIR + "views.json"))
	zone = o.get("zone", "")
	var frames: Dictionary = Plan.frames()
	for n: String in str(o.get("views", "")).split(",", false):
		for v: Dictionary in all:
			if str(v["name"]).get_slice("_", 0) == n or str(v["name"]) == n:
				if zone == "":
					zone = v["zone"]
				if v["zone"] == zone:
					eyes.append([str(v["name"]), Vector3(v["eye"][0], v["eye"][1], v["eye"][2]), Vector3(v["at"][0], v["at"][1], v["at"][2]), float(v["fov"])])
				else:
					printerr("STUDIO %s stands in %s, not in %s: left out" % [v["name"], v["zone"], zone])
	if not frames.has(zone):
		printerr("STUDIO no such zone: '%s'" % zone)
		quit(1)
		return
	at = frames[zone]
	for e: Array in (JSON.parse_string(str(o.get("eyes", "[]"))) as Array):
		eyes.append(["eye%d" % eyes.size(), at * Vector3(e[0], e[1], e[2]), at * Vector3(e[3], e[4], e[5]), float(e[6]) if e.size() > 6 else 70.0])
	if eyes.is_empty() and not o.has("lamps"):
		printerr("STUDIO no eye: --views=<numbers> or --eyes=[[x,y,z,ax,ay,az,fov],..]")
		quit(1)
		return
	passes = str(o["passes"]).split(";", false)
	Kit.coarse_from = 1500
	Light.clear_of = 0.45
	Light.strongest = true
	_build(frames)
	_air()
	if not eyes.is_empty():
		_look()


func _build(frames: Dictionary) -> void:
	var world := Node3D.new()
	root.add_child(world)
	var mats: RefCounted = Small.new() if o.has("small") else Mats.new()
	mats.call("common")
	(load(DIR + "bn_mats.gd") as Script).call("materials", mats)
	var made: Script = load(str(o.get("builder", DIR + "bn_z_%s.gd" % zone)))
	made.call("materials", mats)
	host = Host.new()
	host.mats = mats
	host.active = zone
	host.frames = frames
	host.its_layer[zone] = 1
	host.its_order = [zone]
	for id: String in frames:
		if id != zone:
			host.its_layer[id] = 2
			host.its_order.append(id)
	host.walker = Node3D.new()
	host.add_child(host.walker)
	cam = Camera3D.new()
	cam.far = 400.0
	host.cam = cam
	world.add_child(host)
	world.add_child(cam)
	zz = (load(DIR + "bn_zone.gd") as Script).new()
	zz.call("setup", zone, at, mats, host, 1)      # (in its own place in the world: some shaders reckon in the world's heights)
	host.zones[zone] = zz
	world.add_child(zz)
	made.call("build", zz)
	zz.call("finish", world)
	print("STUDIO %s built in %d ms: %s, %d lamps" % [zone, Time.get_ticks_msec() - t0, str(zz.get("stats")), (zz.get("lamps") as Array).size()])


## as sanctum.gd `_setup_environment` and black_ninth.gd over it have it
func _air() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.010)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 8.0
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 1.8
	env.ssao_power = 1.4
	env.ssao_light_affect = 0.1
	env.ssr_enabled = true
	env.ssr_max_steps = 96
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.4
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.volumetric_fog_enabled = true
	env.volumetric_fog_length = 90.0
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = 0.85
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.04
	env.adjustment_saturation = 1.05
	RenderingServer.environment_set_volumetric_fog_volume_size(112, 112)
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50.0, 300.0)
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)


## the eye, and the air of the room it stands in (the zone's own, and over it what the zone's meta `airs` says of the room)
func _look() -> void:
	var e: Array = eyes[i]
	cam.look_at_from_position(e[1], e[2])
	cam.fov = e[3]
	var sp: Dictionary = Plan.ZONES[zone]
	for q: Dictionary in zz.get_meta("airs", []):
		if (q["box"] as AABB).has_point(at.affine_inverse() * (e[1] as Vector3)) and not bool(q.get("sky", false)):
			sp = sp.merged(q, true)
			break
	env.tonemap_exposure = float(sp.get("exp", 1.0)) * float(sp.get("eye", 1.0))
	env.ambient_light_color = sp.get("ambc", Color(0.75, 0.8, 0.9))
	env.ambient_light_energy = 0.35 if o.has("quick") else (0.05 if bool(sp.get("sky", false)) else float(sp.get("amb", 0.0)))
	env.volumetric_fog_density = float(sp.get("fog", 5.0)) * 0.001
	env.volumetric_fog_albedo = sp.get("fogc", Color(0.92, 0.90, 0.86))
	env.volumetric_fog_gi_inject = float(sp.get("gif", 0.6))
	env.adjustment_color_correction = Grade.lut(float(sp.get("amber", Grade.AMBER)))
	wait = maxi(int(o["frames"]), 2) * (2 if i == 0 else 1)      # (the first of a pass: the volume's light and the mirrors are new)


func _specs() -> Array:
	return [zz.get("gi_spec")] + (zz.get("gi_more") as Array)


func _box(j: int) -> VoxelGI:
	return zz.get_node_or_null("GI" if j == 0 else "GI%d" % (j + 1))


## one pass: its bake, how strong its boxes are, which lamps they take in
func _pass(t: String) -> void:
	root.debug_draw = {"!": Viewport.DEBUG_DRAW_VOXEL_GI_LIGHTING, "?": Viewport.DEBUG_DRAW_VOXEL_GI_ALBEDO, "#": Viewport.DEBUG_DRAW_VOXEL_GI_EMISSION}.get(t.right(1), Viewport.DEBUG_DRAW_DISABLED)
	t = t.rstrip("!?#")
	var first := t.get_slice(":", 0)
	var how := first.get_slice("*", 0)
	var times := float(first.get_slice("*", 1)) if first.contains("*") else 1.0
	var specs := _specs()
	if asked.is_empty():
		for g: Dictionary in specs:
			asked.append(g.get("once"))
	if how != baked:
		for j in specs.size():
			var g: Dictionary = specs[j]
			if g.is_empty():
				continue
			if how != "now":
				g["once"] = how == "once"
			elif asked[j] == null:
				g.erase("once")
			else:
				g["once"] = asked[j]
			mine[Light.key_of(zz, g, j) + ".res"] = true
			if _box(j) != null:
				_box(j).data = null
		print("STUDIO pass %d, %s: %s" % [p, t, Light.bake(zz, false)])
		baked = how
	for j in specs.size():
		if _box(j) != null and _box(j).data != null:
			_box(j).data.energy = float((specs[j] as Dictionary).get("energy", 1.0)) * times
	_shares(t.get_slice(":", 1) if t.contains(":") else "")
	fresh = 6


func _shares(t: String) -> void:
	var but := t.begins_with("-")
	var names: Array = []
	var times := {}
	for w: String in t.trim_prefix("-").split(",", false):
		if w.contains("*"):
			times[w.get_slice("*", 0)] = float(w.get_slice("*", 1))
		else:
			names.append(w)
	if not but and not names.is_empty():
		names += times.keys()
	var n := 0
	for l: Light3D in chosen:
		var named := names.any(func(b: String) -> bool: return str(l.name).begins_with(b))
		var there: bool = names.is_empty() or named != but
		l.light_bake_mode = l.get_meta("own_mode") if there else Light3D.BAKE_DISABLED
		l.light_indirect_energy = l.get_meta("own_share")
		for w: String in times:
			if str(l.name).begins_with(w):
				l.light_indirect_energy *= float(times[w])
		n += 1 if there else 0
	if t != "":
		print("STUDIO pass %d, %s: %d of %d lamps in the bake" % [p, t, n, chosen.size()])


func _process(_dt: float) -> bool:
	if eyes.is_empty() and not o.has("lamps"):
		return true
	frame += 1
	if frame == 1:      # (in the tree now: before that every global transform is the identity)
		Light.choose(zz)
		chosen = (zz.get("lamps") as Array).filter(func(l: Light3D) -> bool: return l.light_bake_mode != Light3D.BAKE_DISABLED)
		for l: Light3D in chosen:
			l.set_meta("own_mode", l.light_bake_mode)
			l.set_meta("own_share", l.light_indirect_energy)
		if o.has("lamps"):
			for l: Light3D in chosen:
				var b: AABB = l.global_transform * l.get_aabb()
				print("LAMP %-16s %-12s energy %.2f, share %.2f, colour %s, from %s to %s" % [l.name, l.get_class(), l.light_energy, l.light_indirect_energy, l.light_color.to_html(false), b.position.snappedf(0.1), b.end.snappedf(0.1)])
			return true
		if not o.has("quick"):
			for q: String in DirAccess.get_files_at(Light.DIR):
				had[q] = true
			_pass(passes[0])
			bounce = Bounce.new({zone: zz}, _rooms())
	if bounce != null:
		bounce.call("tick", cam.global_position, -cam.global_basis.z, zone)      # (which of the zone's boxes are lit, as in the house)
	fresh -= 1
	if fresh == 0:      # (what the polished things show is taken again, now that the bounced light is there)
		for q: ReflectionProbe in (zz.get("probes") as Array):
			q.origin_offset += Vector3(0.0, 0.002 if q.origin_offset.y < 0.0 else -0.002, 0.0)
	wait -= 1
	if wait > 0:
		return false
	_picture()
	i += 1
	if i >= eyes.size():
		i = 0
		p += 1
		if p >= passes.size() or o.has("quick"):
			for q: String in mine:
				if not had.has(q) and FileAccess.file_exists(Light.DIR + q):
					DirAccess.remove_absolute(ProjectSettings.globalize_path(Light.DIR + q))
			return true
		_pass(passes[p])
	_look()
	return false


func _rooms() -> Array:
	var out: Array = Plan.rooms()
	for r: Dictionary in out:
		var f: Transform3D = host.frames[r["zone"]]
		r["wp"] = Plan.world_poly(r, host.frames)
		r["y0"] = f.origin.y + float(r["y"]) - float(r.get("low", 0.0))
		r["y1"] = f.origin.y + float(r["y"]) + float(r["h"])
	return out


func _picture() -> void:
	var dir := ProjectSettings.globalize_path(str(o["out"]))
	DirAccess.make_dir_recursive_absolute(dir)
	var f := dir.path_join("%s_%s%s.png" % [o.get("name", zone), eyes[i][0], "_%d" % p if passes.size() > 1 else ""])
	var im := root.get_texture().get_image()
	im.save_png(f)
	im.convert(Image.FORMAT_RGB8)
	var d := im.get_data()
	var w := im.get_width()
	var black := 0
	var sum := 0
	var n := 0
	for y in range(0, im.get_height(), 2):
		for x in range(0, w, 2):
			var k := (y * w + x) * 3
			var v := maxi(d[k], maxi(d[k + 1], d[k + 2]))
			black += 1 if v < 12 else 0
			sum += v
			n += 1
	var lit := PackedStringArray()
	for j in _specs().size():
		if _box(j) != null and _box(j).visible:
			lit.append(str(j))
	print("STUDIO %s: black %.1f %%, mean %.0f; box %s lit; %d s" % [f, 100.0 * black / n, float(sum) / n, "none" if lit.is_empty() else ", ".join(lit), (Time.get_ticks_msec() - t0) / 1000])
