extends "res://xanadu/xa_scene_base.gd"
## THE SANCTUM (2026-12-23): the inside of the Eternian State's central arcology at Fulcrum, walked from the gate where a subject may
## enter to the roof where the light is caught. Godot-native; the plan is data (sanctum/sn_plan.gd, audited), each zone of the
## walk a builder (sanctum/sn_z_*.gd) on a shared mason's kit (sanctum/sn_kit.gd), its light baked on the first visit
## (sanctum/sn_light.gd). Read sanctum/PLAN.md for why it is as it is, sanctum/README.md to run and shoot it.
##   godot --path godot res://sanctum.tscn
##   ... -- --zones=petitions,register     build only these          --no-gi  no baked bounce     --rebake  bake again
##   ... -- --shot-batch=<abs>.json        [{"zone", "eye", "at", "fov", "wait", "out"}]
##   and a drawing instead of a view: {"zone", "cut": "plan"|"long"|"cross", "c": [x, y, z] in the zone's axes, "size": metres high,
##   "deep": metres looked into, "bright": exposure}: the room cut open there and seen square on (sanctum/tools/draw_plan.py)
##   "gi": 0.5 in a line of the batch: that view with the bounced light at half of what its zones ask for (to find the right `energy`)
##   ... -- --fx-off=fog,dust,ssr,glow     an effect left out, for the A/B shot

const Plan := preload("res://sanctum/sn_plan.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Zone := preload("res://sanctum/sn_zone.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Audio := preload("res://sanctum/sn_audio.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")
const SimLayer := preload("res://sanctum/sn_sim_layer.gd")
const Folk := preload("res://sanctum/sn_folk.gd")
const Smooth := preload("res://sanctum/sn_smooth.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const Touch := preload("res://sanctum/sn_touch.gd")
const Chart := preload("res://sanctum/sn_map.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const BUILDERS := {
	"gate": "res://sanctum/sn_z_gate.gd",
	"roof": "res://sanctum/sn_z_roof.gd",
	"petitions": "res://sanctum/sn_z_petitions.gd",
	"register": "res://sanctum/sn_z_register.gd",
	"undercroft": "res://sanctum/sn_z_undercroft.gd",
	"throat": "res://sanctum/sn_z_throat.gd",
	"roll": "res://sanctum/sn_z_roll.gd",
	"well": "res://sanctum/sn_z_well.gd",
	"refuge": "res://sanctum/sn_z_refuge.gd",
	"house": "res://sanctum/sn_z_house.gd",
	"suite_kept": "res://sanctum/sn_z_suite.gd",
	"suite_held": "res://sanctum/sn_z_suite.gd",
	"gallery": "res://sanctum/sn_z_gallery.gd",
	"lastlight": "res://sanctum/sn_z_lastlight.gd",
	"quiet": "res://sanctum/sn_z_quiet.gd",
	"shell": "res://sanctum/sn_z_shell.gd",
}
const ORDER := ["gate", "petitions", "register", "undercroft", "throat", "roll", "well", "refuge", "house", "suite_kept", "suite_held", "gallery", "lastlight", "quiet", "roof", "shell"]

## A SECOND BUILDING ON THIS HOST (black_ninth.gd is the first) extends this script and puts its own in these, in its _init(): a plan like sn_plan.gd, its
## builders and the order of the walk, its kind of zone (sn_zone.gd), what a hand can do there (sn_touch.gd with tables of its own), what is heard
## (sn_audio.gd). The rest it says by overriding: _build_sim, _side_of, _hour_for, _lawful, _known
var its_plan: GDScript = Plan
var its_builders: Dictionary = BUILDERS
var its_order: Array = ORDER
var its_layer := {}                 # zone -> render layer (1..16, 18), for a house with more zones than there are layers: two may share one if they are never shown together
var its_zone: GDScript = Zone
var its_touch: GDScript = Touch
var its_audio: GDScript = Audio
var its_map: GDScript = Chart         # the plans in the corner; null for a house that has none drawn yet
var its_name := "sanctum"
var its_caption := "THE SANCTUM · Fulcrum"
var its_pressure := 1.0          # of the air at the site, in atmospheres

var mats: RefCounted = null
var zones := {}                  # id -> sn_zone node
var active := ""
var rooms: Array = []            # the plan's rooms with their world outlines
var frames := {}
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3.ZERO
var flags := {}                  # what the walker has done: petition, mask, ...
var _opt := {"zones": "", "gi": true, "rebake": false, "try": {}}
var _env := {}                   # the eye's setting now
var _title: Label = null
var _subt: Label = null
var _title_t := 0.0
var _seen := {}
var _fixed_zone := ""
var _bow_t := 0.0                # the bow the key makes: seconds left of it
var _bow_held := 0.0             # how long the head has been down
var _mask_t := 0.0
var _mask_k := 0.0
var _ride := {}
var _lean := {}                 # an eye that has gone out over a rail: {eye, from, yaw0, pitch0, yaw, pitch, t, out}
var sim: Node3D = null           # the residents (sanctum/sn_sim_layer.gd), and who draws them
var folk: Node3D = null
var audio: Node3D = null         # what is heard (sanctum/sn_audio.gd)
var chart: Node = null           # the plan of the storey in the corner of the screen (sanctum/sn_map.gd)
var touch: Node3D = null         # what a hand can do: [E], [Alt], [Ctrl], the bag, what is read (sanctum/sn_touch.gd)
var sim_day := float(Plan.DAY)   # the residents' clock: it runs at the game's pace (KGamePace) from ten in the morning. The LIGHT of
var sim_hour := 10.0             # a zone is the hour the zone was drawn for (Plan.ZONES) and does not move
var _view: ShaderMaterial = null
var _view_rect: ColorRect = null


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	_parse_base_cli()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--zones="):
			_opt["zones"] = a.get_slice("=", 1)
		elif a == "--no-gi":
			_opt["gi"] = false
		elif a == "--rebake":
			_opt["rebake"] = true
		elif a.begins_with("--try="):      # (--try=<zone>=<script>: another builder in that zone's place, to try a room in)
			_opt["try"][a.get_slice("=", 1)] = a.get_slice("=", 2)
	process_priority = 10
	_deep(KFxSwitch.on("sn_depth32"), KFxSwitch.on("sn_calm"), KFxSwitch.on("sn_soft"), KFxSwitch.on("sn_full"))
	_setup_sky_and_roots(its_plan.get("SITE"), its_pressure, 8.6, 260.0)
	sky.day = float(its_plan.get("DAY")) if _cli_day < 0.0 else _cli_day
	_setup_environment()
	frames = its_plan.call("frames")
	rooms = its_plan.call("rooms")
	for r: Dictionary in rooms:
		var f: Transform3D = frames[r["zone"]]
		if str(r["zone"]).begins_with("suite_") and not its_builders.has(r["zone"]):
			r["built"] = "house"
		r["wp"] = its_plan.call("world_poly", r, frames)
		r["y0"] = f.origin.y + float(r["y"]) - float(r.get("low", 0.0))
		r["y1"] = f.origin.y + float(r["y"]) + float(r["h"])
	mats = Mats.new()
	_build_zones()
	_make_blinds()
	_build_sim()
	print("%s built in %d ms" % [its_name.to_upper(), Time.get_ticks_msec() - t0])
	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 70.0
	var pois := _pois()
	_setup_standard_hud(pois)
	hud = PROMPT.new()
	add_child(hud)
	_setup_title()
	_setup_view()
	audio = its_audio.new()
	add_child(audio)
	audio.call("setup", self)
	touch = _hand
	add_child(touch)
	touch.call("setup", self)
	picker.add(its_name, func(c: Dictionary) -> Array: return touch.call("offers", c))
	if its_map != null:
		chart = its_map.new()
		add_child(chart)
		chart.call("setup", self, ui.minimap)
	var first: Array = _start()
	_place_walker((first[0] as Vector3).x, (first[0] as Vector3).z, (first[0] as Vector3).y)
	safe = first[0]
	if _cli_walk.x == INF:
		_cli_walk = Vector2((first[0] as Vector3).x, (first[0] as Vector3).z)
	_apply_cli_view_or_batch(_cli_walk, float(first[1]))
	if not _batch_jobs.is_empty() or _cli_has_eye:
		pass
	else:
		_place_walker((first[0] as Vector3).x, (first[0] as Vector3).z, (first[0] as Vector3).y)
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)
	print("%s ready in %d ms: %s" % [its_name.to_upper(), Time.get_ticks_msec() - t0, str(stats.get("sanctum", {}))])
	if _batch_jobs.is_empty() and _shot_path == "" and DisplayServer.get_name() != "headless":
		mats.call("cook_rest")


func height_at(_x: float, _z: float) -> float:
	return -400.0


func ground_under(p: Vector3) -> float:
	return chart.call("under", p) if chart != null else super(p)


func _drop_walker() -> void:
	if chart == null:
		super()
		return
	var p := cam.global_position
	var y := ground_under(p)
	var at := Vector3(p.x, y, p.z) if is_finite(y) else safe
	_place_walker(at.x, at.z, at.y + 0.25)      # (over the next tread, on a stair)


## a click on the map: on that floor of the storey that is shown, on one's feet (or, when one flies, over it); nowhere, when there is none
func _map_picked(xz: Vector2, shift: bool) -> void:
	if not _ride.is_empty() or not _lean.is_empty():
		return
	if chart == null:
		super(xz, shift)
		return
	var at: Vector3 = chart.call("floor_at", xz)
	if not at.is_finite():
		toast("There is no floor there", "", 2.5)
		return
	if shift or walk_mode:
		walk_mode = true
		_place_walker(at.x, at.z, at.y + 0.25)
		safe = at
	cam.global_position = at + Vector3(0, 1.62, 0)
	_enter(_zone_at(at + Vector3(0, 1.0, 0)), true)


# ------------------------------------------------------------------ the zones
func _want(id: String) -> bool:
	var s: String = _opt["zones"]
	return s == "" or (id in s.split(","))


var _hand: Node3D = null         # what a hand can do, made before the zones are (its tables furnish them) and set to work after
func _build_zones() -> void:
	var scripts := {}
	var keys: Array = []
	_hand = its_touch.new()
	var words: GDScript = _hand.get("words")
	var wares: GDScript = _hand.get("wares")
	var own_keys: Array = wares.get_script_constant_map().get("KEYS", [])      # (with KEYS a table of goods also has `materials`)
	for id: String in its_order:
		if not its_builders.has(id) or not _want(id):
			continue
		var b: Script = load((_opt["try"] as Dictionary).get(id, its_builders[id]))
		scripts[id] = b
		var km: Dictionary = b.get_script_constant_map()
		for key: String in km.get("KEYS", []):
			if not keys.has(key):
				keys.append(key)
	for key: String in own_keys:
		if not keys.has(key):
			keys.append(key)
	var t0 := Time.get_ticks_msec()
	mats.call("load_all", keys)
	mats.call("common")
	if not own_keys.is_empty():
		wares.call("materials", mats)
	for id: String in scripts:
		mats.set("who", id)
		scripts[id].call("materials", mats)
	mats.call("load_all", keys)
	var built := {}
	print("%s %d stones read in %d ms; missing %s" % [its_name.to_upper(), keys.size(), Time.get_ticks_msec() - t0, str(mats.get("missing"))])
	var tot := {"tris": 0, "meshes": 0, "parts": 0, "cols": 0}
	var want_props := {}
	for id: String in scripts:
		var t1 := Time.get_ticks_msec()
		var z: Node3D = its_zone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id], mats, self, int(its_layer.get(id, 1 + its_order.find(id))))
		interiors_root.add_child(z)
		scripts[id].call("build", z)
		_hand.call("furnish", z, words, wares)
		built[id] = [z, Time.get_ticks_msec() - t1]
		for q: Dictionary in (z.get("props") as Array):
			want_props[q["key"]] = true
	_load_props(want_props.keys())
	for id: String in scripts:
		var z: Node3D = built[id][0]
		var t1 := Time.get_ticks_msec() - int(built[id][1])
		var t2 := Time.get_ticks_msec()
		mats.set("who", id)
		z.call("finish", town_root)
		_place_figures(z)
		_place_props(z)
		var how := ""
		if _opt["gi"]:
			Light.choose(z)
			how = Light.bake(z, _opt["rebake"])
		zones[id] = z
		for p: ReflectionProbe in (z.get("probes") as Array):
			p.visible = false
		take(z.get("probes"))
		var st: Dictionary = z.get("stats")
		for q: String in tot:
			tot[q] += int(st.get(q, 0))
		print("  %s: %d ms drawn, %d ms made; %d tris, %d meshes, %d parts, %d colliders, %d lamps; light %s" % [id, t2 - t1, Time.get_ticks_msec() - t2, st["tris"], st["meshes"], st["parts"], st["cols"], (z.get("lamps") as Array).size(), how])
	mats.set("who", "")
	stats["sanctum"] = tot
	for q: String in ["props", "missing_props", "missing_models"]:
		if stats.has(q):
			print("%s %s: %s" % [its_name.to_upper(), q, str(stats[q])])


## the residents: the sim on its plan, the State's robed figures for all of them, and a dressed body for each of some two hundred, his for
## good, where the character pieces are on disk (KratorSimCrowd; who: sn_sim_layer.gd CAST; `--no-crowd` leaves them out)
func _build_sim() -> void:
	var t := Time.get_ticks_msec()
	if _cli_day >= 0.0:
		sim_day = floorf(_cli_day)
	if _cli_hour >= 0.0:
		sim_hour = _cli_hour
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.light_layers = 0xFFFFF & ~(1 << (1 + ORDER.find("shell")))      # (every zone's lamps stand on a layer of its own: on the crowd's usual one its people were black in a lit room)
	sim = SimLayer.new()
	sim.name = "Sim"
	sim.call("setup_simulation", SimPlan.make(), sim_day, sim_hour, crowd)
	if crowd != null:
		town_root.add_child(crowd)
	add_child(sim)
	if not zones.is_empty():
		folk = Folk.new()
		folk.call("setup", sim, self, mats, 0xFFFFF & ~(1 << (1 + ORDER.find("shell"))))      # (never lit by the sun that shines on the star outside)
		add_child(folk)
		if crowd != null:
			# all of them now, and the one mesh each is from afar: made while one walks they would hold up a frame apiece, and a face would turn up in a
			# queue where a hood had stood
			var t1 := Time.get_ticks_msec()
			crowd.flush_spawns()
			var t2 := Time.get_ticks_msec()
			var n: int = crowd.build_far_meshes()
			print("SANCTUM %d dressed bodies in %d ms, %d of them for far off in %d ms" % [crowd.npcs.size(), t2 - t1, n, Time.get_ticks_msec() - t2])
		if KFxSwitch.on("sn_own"):
			_own = Folk.shade("asker2", 0, mats, 0xFFFFF & ~(1 << (1 + ORDER.find("shell"))))
			_own.name = "Own"
			_own_lies = [_own, Transform3D(Basis(), Vector3(0, -9000, 0)), Color()]
			add_child(_own)
	print("SANCTUM %d residents in %d ms%s" % [(sim.get("citizens") as Array).size(), Time.get_ticks_msec() - t, "" if crowd != null else "; robed figures only"])


## the side of the Throat a point is on: the people of the other are not seen from it, and are moved only now and then
func _side_of(p: Vector3) -> String:
	return "near" if p.z > 40.0 else "far"


func _tick_sim(dt: float) -> void:
	if sim == null:
		return
	var eye := cam.global_position
	sim.set("side_seen", _side_of(eye))
	sim.call("set_viewer", eye_feet() if walk_mode else Vector3.INF)
	sim_hour += dt * KGamePace.game_min_per_s() / 60.0
	while sim_hour >= 24.0:
		sim_hour -= 24.0
		sim_day += 1.0
	sim.tick_frame(dt, sim_day, sim_hour, eye)
	if folk != null:
		folk.call("draw", dt, eye, _shown_at)
		_tick_goods(dt)


## one's own shadow: a robed body like the others, never drawn, but every lamp finds it. Two rooms are about it (the near side of the
## screen, and the disc in the Hall of Last Light where one turns), and everywhere else it says that one is there
var _own: MultiMeshInstance3D = null
var _own_lies: Array = []
var _own_at := Vector3.INF
var _own_how := Color(0, 0, 0, 0)
var _own_put: Array = []
func _tick_own(dt: float) -> void:
	if _own == null:
		return
	var at := eye_feet()
	var look := yaw + PI
	if _own_put.size() > 0:      # (a picture's: a batch line's "me", in the axes of its zone)
		at = _own_put[0]
		look = _own_put[1]
	_own.visible = walk_mode or _own_put.size() > 0
	if not _own.visible:
		return
	var go := 0.0 if _own_at == Vector3.INF else Vector2(at.x - _own_at.x, at.z - _own_at.z).length()
	_own_at = at
	if go > 1.0:
		go = 0.0
	_own_how.r = move_toward(_own_how.r, 1.0 if go > 0.004 else 0.0, dt * 3.2)
	_own_how.g = fposmod(_own_how.g + go * TAU / Folk.STRIDE_M, TAU)
	_own_how.b = lerpf(_own_how.b, 0.92 if _bow_t > 0.7 else clampf((-pitch - 0.45) * 0.5, 0.0, 0.35), clampf(dt * 3.0, 0.0, 1.0))
	Folk.lay(_own_lies, Transform3D(Basis(Vector3.UP, look), at), _own_how)


## is the zone a point is in drawn just now
func _shown_at(p: Vector3) -> bool:
	var id := zone_of(p + Vector3(0, 0.8, 0))
	return id == "" or (zones.has(id) and (zones[id] as Node3D).visible)


## is a point in a court, under the sky
func under_sky(p: Vector3) -> bool:
	for r: Dictionary in rooms:
		if p.y > float(r["y0"]) - 0.6 and p.y < float(r["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			return bool(r.get("open", false))
	return true


## the zone a point is in by the plan, whether or not one is there
func zone_of(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if p.y > float(r["y0"]) - 0.6 and p.y < float(r["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			return str(r.get("built", r["zone"]))
	return ""


## statues, stations and servitors: their models at the height the plan gives, on their zone's layer
func _place_figures(z: Node3D) -> void:
	for f: Dictionary in (z.get("figures") as Array):
		var path: String = f["glb"]
		if not FileAccess.file_exists(path) or FileAccess.open(path, FileAccess.READ).get_length() < 2048:
			if not (stats.get_or_add("missing_models", []) as Array).has(path):
				(stats["missing_models"] as Array).append(path)
			continue
		var n := place_runtime_glb(z, path, "F_" + path.get_file().get_basename(), Vector3.ZERO, 0.0, 1.0, Vector3.ZERO)
		if n == null:
			continue
		_lawful(n)
		if f.has("body"):      # a colossus: its own plates, its foot the plinth's stone
			for g: Node in n.find_children("*", "MeshInstance3D", true, false):
				var mi := g as MeshInstance3D
				if KFxSwitch.on("sn_round") and int(f.get("round", 3)) > 1:      # (as it came: 1,900 flat triangles)
					mi.mesh = Smooth.mesh(mi.mesh, int(f.get("round", 3)))
				for si in mi.mesh.get_surface_count():
					var mn := str(mi.get_active_material(si).resource_name) if mi.get_active_material(si) != null else ""
					mi.set_surface_override_material(si, mats.call("mat", f.get("foot", "blk")) if mn.ends_with("_plinth") else mats.call("both", "gilt" if mn.ends_with("_trim") else f["body"]))
		var box := _bounds(n)
		var s := float(f["h"]) / maxf(box.size.y, 0.01) if float(f["h"]) > 0.0 else 1.0        # (h 0: as it was made)
		if path.contains("/stations/"):
			_house(n, s)
		n.transform = Transform3D(Basis(Vector3.UP, float(f["ry"])).scaled(Vector3.ONE * s), (f["p"] as Vector3) - Vector3(0, box.position.y * s, 0))
		for g: Node in n.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).layers = z.call("layers")
			(g as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_STATIC if not f.get("live", false) else GeometryInstance3D.GI_MODE_DISABLED
		if f.get("solid", false):
			var c := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = maxf(box.size.x, box.size.z) * s * 0.42
			cy.height = box.size.y * s
			c.shape = cy
			c.position = (f["p"] as Vector3) + Vector3(0, box.size.y * s * 0.5, 0)
			(z.get("body") as Node).add_child(c)
		f["node"] = n
		if f.has("tag"):
			var cs: CollisionShape3D = null
			if not f.get("solid", false):      # (a bale stands in one's way as long as it stands there)
				cs = CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = box.size * s
				cs.shape = bs
				cs.transform = Transform3D(Basis(Vector3.UP, float(f["ry"])), n.transform * box.get_center())
				(z.get("body") as Node).add_child(cs)
			(_counted.get_or_add(f["tag"], []) as Array).append([n, int(f["n"]), cs])


var shape_of := {}                       # a catalogue piece -> its mesh, a surface each (for the outline of a store's sacks and jars)
## what is drawn as often as the sim has it: "place|piece" -> the MultiMeshes of its pieces, or [node, its number, its solid] one by one
var _counted := {}
var _count_t := 0.0
func _tick_goods(dt: float) -> void:
	_count_t -= dt
	if _count_t > 0.0:
		return
	_count_t = 0.5
	for tag: String in _counted:
		var n: int = sim.call("pieces_at", tag.get_slice("|", 0), tag.get_slice("|", 1))
		for q: Variant in (_counted[tag] as Array):
			if q is MultiMesh:
				(q as MultiMesh).visible_instance_count = mini(n, (q as MultiMesh).instance_count)
			else:
				var there := int(q[1]) < n
				if q[0] != null:
					(q[0] as Node3D).visible = there
				if q[2] != null and (q[2] as CollisionShape3D).disabled == there:
					(q[2] as CollisionShape3D).disabled = not there


## A STATION in the house's own stone and metal: its scans were made to be seen at four metres in daylight, and at one metre under a
## lamp their normal maps glitter like sand. Its plate and its light stay its own
const HOUSE := {"alabaster": "alab", "bronze": "brz", "iron": "iron", "onyx": "blk", "gold": "gilt", "silver": "silv", "celadon": "cel", "porcelain": "hd.w", "urushi_black": "obs", "basalt": "bas", "timber": "wood"}
func _house(n: Node3D, s: float) -> void:
	for g: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		var own: Array = []
		var keep: Array = []
		for si in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(si)
			var nm := str(m.resource_name).trim_prefix("mat_et_") if m != null else ""
			own.append(mats.call("mat", HOUSE[nm]) if HOUSE.has(nm) else m)
			if not HOUSE.has(nm):
				keep.append(si)
		mi.mesh = Smooth.metres(mi.mesh, s, keep)
		for si in own.size():
			mi.set_surface_override_material(si, own[si])


## THE STATE'S COLOURS are gold, black, celadon, ash: no red on anything. A model that came with a red stone or a red seal has
## that texture greyed as it is stood here
var _grey := {}
func _lawful(n: Node3D) -> void:
	for g: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		for si in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(si)
			if not (m is BaseMaterial3D):
				continue
			var b := m as BaseMaterial3D
			if not _grey.has(b):
				_grey[b] = _unred(b)
			if _grey[b] != b:
				mi.set_surface_override_material(si, _grey[b])


func _unred(b: BaseMaterial3D) -> BaseMaterial3D:
	var c := b.albedo_color
	var im: Image = null
	if b.albedo_texture != null:
		im = b.albedo_texture.get_image()
		if im != null and not im.is_empty():
			im = im.duplicate() as Image
			im.clear_mipmaps()
			if im.is_compressed():
				im.decompress()
			var s := im.duplicate() as Image
			s.resize(32, 32, Image.INTERPOLATE_TRILINEAR)
			var t := Vector3.ZERO
			var reds := 0
			for y in 32:
				for x in 32:
					var q := s.get_pixel(x, y)
					t += Vector3(q.r, q.g, q.b) / 1024.0
					reds += 1 if _is_red(q.r, q.g, q.b) else 0
			c = Color(c.r * t.x, c.g * t.y, c.b * t.z)
			if not _is_red(c.r, c.g, c.b) and reds > 12:      # a red panel in a picture of something else
				return _unred_spots(b, im)
	if not (c.r > c.g * 1.75 and c.r > c.b * 1.6 and c.g < 0.42):
		return b
	var o := b.duplicate() as BaseMaterial3D
	if im != null:
		im.adjust_bcs(0.9, 1.0, 0.06)
		im.generate_mipmaps()
		o.albedo_texture = ImageTexture.create_from_image(im)
		o.albedo_color = Color(0.72, 0.84, 0.78)
	else:
		var l := c.get_luminance()
		o.albedo_color = Color(l * 0.8, l * 0.95, l * 0.87)
	return o


static func _is_red(r: float, g: float, b: float) -> bool:
	return r > 0.16 and r > g * 1.7 and r > b * 1.5


## the red of a picture turned to the green of old bronze, pixel by pixel, the rest left as it is
func _unred_spots(b: BaseMaterial3D, im: Image) -> BaseMaterial3D:
	if im.get_width() > 512:
		im.resize(512, 512 * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS)
	im.convert(Image.FORMAT_RGB8)
	var d := im.get_data()
	for i in range(0, d.size(), 3):
		var r := d[i]
		if r > 40 and r * 10 > d[i + 1] * 15 and r * 10 > d[i + 2] * 14:
			var l := (r * 3 + d[i + 1] * 6 + d[i + 2]) / 10
			d[i] = l * 7 / 10
			d[i + 1] = mini(255, l * 9 / 10 + 6)
			d[i + 2] = l * 8 / 10
	var o := b.duplicate() as BaseMaterial3D
	var im2 := Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGB8, d)
	im2.generate_mipmaps()
	o.albedo_texture = ImageTexture.create_from_image(im2)
	return o


# ------------------------------------------------------------------ the catalogue's furniture
var _props: KratorVehiclesLoader = null


func _load_props(keys: Array) -> void:
	if keys.is_empty():
		return
	_props = KratorVehiclesLoader.new("res://data/vehicles")
	for k: String in keys:
		_props.only_protos["catalog-props:%s#0" % k] = true
	if not _props.ensure_collection("catalog-props"):
		_props = null
		stats["props"] = "the catalogue's models are not here (git lfs pull --include=godot/data/vehicles/catalog-props.glb)"


## the building's own stuff for a piece's families: a chair from the catalogue is this house's bronze, this house's silk. A zone may
## have its own ("dress" in its meta); a surface with a picture of its own keeps it
const DRESS := {"wood": "wood", "lacquer": "obs", "bronze": "brass", "gold": "gilt", "metal": "iron", "iron": "iron", "stone": "ash", "marble": "cal", "jade": "neph", "ceramic": "cel",
	"cloth": "velv", "linen": "musl", "silk": "dam", "glow": "g.warm", "paper": "parch", "leather": "wood", "plaster": "cal", "glass": "glass"}
const DRESS_OF := {"generic_sack": {"cloth": "sand", "linen": "sand", "leather": "brz"}, "generic_storage_jar": {"ceramic": "cel", "stone": "cel", "plaster": "cel"}}
var _dressed := {}


func _dress_mesh(key: String, si: int, s: Dictionary, own: Dictionary) -> ArrayMesh:
	var fam := str(s["fam"])
	if s["glass"]:
		fam = "glass"
	elif s["emissive"]:
		fam = "glow"
	var mk: String = (DRESS_OF.get(key, {}) as Dictionary).get(fam, own.get(fam, DRESS.get(fam, "")))
	var id := "%s#%d#%s" % [key, si, mk]
	if _dressed.has(id):
		return _dressed[id]
	var am: ArrayMesh = s["array_mesh"]
	if s["gen_tex"] == null and mk != "" and not (mats.call("spec", mk) as Dictionary).is_empty():
		var st := SurfaceTool.new()
		st.create_from_arrays(s["arrays"])
		st.generate_tangents()
		am = st.commit()
		am.surface_set_material(0, mats.call("mat", mk))
	_dressed[id] = am
	return am


## the catalogue pieces a zone asked for: a MultiMesh a surface, on the zone's layer, a box of the piece's own size to walk round
func _place_props(z: Node3D) -> void:
	if _props == null:
		return
	var own: Dictionary = z.get_meta("dress", {})
	var by := {}
	for q: Dictionary in (z.get("props") as Array):
		(by.get_or_add([q["key"], q.get("tag", "")], []) as Array).append(Transform3D(Basis(Vector3.UP, float(q["ry"])).scaled(Vector3.ONE * float(q["s"])), q["p"]))
	for kt: Array in by:
		var key: String = kt[0]
		var P: Dictionary = _props.get_proto("catalog-props", key, 0)
		if P.is_empty():
			(stats.get_or_add("missing_props", []) as Array).append(key)
			continue
		var xfs: Array = by[kt]
		var surf: Array = P["surfaces"]
		for si in surf.size():
			var s: Dictionary = surf[si]
			if s["gen_tex"] != null and key in (z.get_meta("bare", []) as Array):      # (its own label left off: the zone hangs one that can be read)
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _dress_mesh(key, si, s, own)
			(shape_of.get_or_add(key, {}) as Dictionary)[si] = mm.mesh
			mm.instance_count = xfs.size()
			for i in xfs.size():
				mm.set_instance_transform(i, xfs[i])
			var mi := MultiMeshInstance3D.new()
			mi.name = "C_%s_%d" % [key, z.get_child_count()]      # (a piece is a mesh a stuff, and each has a name of its own: of two alike the engine throws one away, and what looks for the piece finds a part of it)
			mi.set_meta("piece", "C_" + key)
			mi.multimesh = mm
			mi.layers = z.call("layers")
			mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			if s["glass"] or s["emissive"]:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 120.0
			mi.set_meta("key", "brz")
			if DisplayServer.get_name() == "headless":
				mi.set_meta("xfs", xfs)
			z.add_child(mi)
			if str(kt[1]) != "":
				(_counted.get_or_add(kt[1], []) as Array).append(mm)
		var b: Array = (P["meta"] as Dictionary).get("bounds", [-0.4, 0, -0.4, 0.4, 1, 0.4])
		var lo := Vector3(b[0], b[1], b[2])
		var hi := Vector3(b[3], b[4], b[5])
		for i in xfs.size():
			var xf: Transform3D = xfs[i]
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = (hi - lo) * xf.basis.get_scale()
			cs.shape = sh
			cs.transform = Transform3D(xf.basis.orthonormalized(), xf * ((lo + hi) * 0.5))
			(z.get("body") as Node).add_child(cs)
			if str(kt[1]) != "":
				(_counted.get_or_add(kt[1], []) as Array).append([null, i, cs])


static func _bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for g: Node in n.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var p: Node = g
		while p != null and p != n:
			t = (p as Node3D).transform * t if p is Node3D else t
			p = p.get_parent()
		var b := t * (g as MeshInstance3D).get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


## a batch's picture, and what it took to draw: these numbers hold on any card, where a software renderer's seconds do not
func _capture(out: String) -> void:
	super(out)
	print("  %s: %d draw calls, %d objects, %.2f M triangles; %d MB of textures, %d MB of buffers" % [active, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0])


# ------------------------------------------------------------------ the eye, the air and the hour
func _setup_environment() -> void:
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 8.0
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 1.8
	env.ssao_power = 1.4
	env.ssao_light_affect = 0.1
	env.ssil_enabled = false
	env.ssr_enabled = KFxSwitch.on("ssr")
	env.ssr_max_steps = 96
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.4
	env.glow_enabled = KFxSwitch.on("glow")
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.volumetric_fog_enabled = KFxSwitch.on("fog")
	env.volumetric_fog_length = 90.0
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_gi_inject = 0.6
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = FOG_KEEP
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.04
	env.adjustment_saturation = 1.06
	if KFxSwitch.on("sn_grade"):
		env.adjustment_color_correction = (load("res://sanctum/sn_grade.gd") as Script).call("lut")
	RenderingServer.environment_set_volumetric_fog_volume_size(112, 112)
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50.0, 300.0)


## what time it is in a zone: here always the hour it was drawn for
func _hour_for(sp: Dictionary) -> float:
	return float(sp.get("hour", 10.0))


## the settings a zone asks for: the plan's, and what its builder adds in z.spec
var _far0 := -1.0
func _enter(id: String, now := false) -> void:
	if id == "" or not zones.has(id) or id == active:
		return
	active = id
	var z: Node3D = zones[id]
	var sp: Dictionary = z.get("spec")
	_show_neighbours(cam.global_position.y)
	var env: Environment = sky.env
	var open: bool = sp.get("sky", false)
	sky.hour = _hour_for(sp) if _cli_hour < 0.0 else _cli_hour
	sky.set_process(open)
	sky._update()
	env.background_mode = Environment.BG_SKY if open else Environment.BG_COLOR
	env.background_color = Color.BLACK
	# a room with a window onto the sky ("sun_out"): the sun lights the star outside and nothing in here (and no sun at all when the star was not built)
	var out: bool = sp.get("sun_out", false)
	sky.sun.visible = bool(sp.get("sun", open)) and (not out or zones.has("shell"))
	sky.sun.light_cull_mask = int((zones["shell"] as Node3D).call("layers")) if out and zones.has("shell") else 0xFFFFF
	sky.sun.shadow_caster_mask = sky.sun.light_cull_mask      # (else every room is drawn into a shadow map that only the star's outside looks up)
	sky.sun.light_volumetric_fog_energy = 0.0 if out else 1.0
	sky.shine.visible = false
	if _far0 < 0.0:
		_far0 = sky.sun.directional_shadow_max_distance
	sky.sun.directional_shadow_max_distance = float(sp.get("sunfar", _far0))
	if zones.has("shell") and (zones["shell"] as Node3D).has_meta("sea"):
		((zones["shell"] as Node3D).get_meta("sea") as Node3D).visible = bool(sp.get("sea", true))
		((zones["shell"] as Node3D).get_meta("ridges") as Node3D).visible = bool(sp.get("sea", true))
	_set_air(sp, 1.0 if now else 0.0)
	if audio != null:
		audio.call("enter", id)
	if touch != null:
		touch.call("entered", id)
	if not _seen.has(id):
		_seen[id] = true
		_show_title(str(sp.get("title", id)), str(sp.get("sub", "")))


## the rooms that open on the well are drawn only from near by (_show_neighbours), and a room takes its door with it: from the other walks one saw
## the sky through five doorways. What such a room looks like from far off (its door, shut; `blind` in its script) stands there instead, just
## as long as the room itself is away
var _blinds := {}
func _make_blinds() -> void:
	if not zones.has("well"):
		return
	for o: String in ["roll", "refuge", "house", "gallery", "quiet"]:
		var k := Kit.new()
		(load(BUILDERS[o]) as Script).call("blind", k)
		_blinds[o] = (zones["well"] as Node3D).call("mover", "Blind_" + o, k, (frames["well"] as Transform3D).affine_inverse() * (frames[o] as Transform3D))


## what is drawn: the zone one is in, and of those it sees the ones whose floor is near one's own (the well sees seven floors); a room whose
## doorway has no door is drawn from farther off (`far` in sn_plan.gd). And a room behind a lock sees none while its outer door is shut (`shut`, a
## question the zone answers): the first bay of the Refuge drew the whole Well behind two doors, six million triangles that nobody could see
func _show_neighbours(y: float) -> void:
	var own: Node3D = zones[active]
	var sees: Array = (own.get("spec") as Dictionary).get("sees", [])
	if own.has_meta("shut") and bool((own.get_meta("shut") as Callable).call()):
		sees = []
	for o: String in zones:
		var on := o == active
		if not on and o in sees:
			on = active != "well" or absf(y - 1.6 - (frames[o] as Transform3D).origin.y) < float(((zones[o] as Node3D).get("spec") as Dictionary).get("far", 16.0))
		var zn: Node3D = zones[o]
		var was := zn.visible
		zn.visible = on
		if on and not was:
			_sort = SORT_AFTER
	for o: String in _blinds:
		(_blinds[o] as Node3D).visible = not (zones.has(o) and (zones[o] as Node3D).visible)


## A bounce volume that is set up, as each is when its zone is shown, takes every lamp in its reach into its bounce, the neighbours' too and those as
## well that are marked to stay out of it (4.7.2 looks at the mark, BAKE_DISABLED, only when it is the lamp that is set up), and it has room for 32: the
## same hall was brighter or darker by a third with the way one had come. Which lamps are to bounce is chosen once (`choose` in sn_light.gd); some frames
## after a zone is shown, when its volumes have settled, each of the others is told once more what it is
const SORT_AFTER := 3
var _sort := SORT_AFTER * 2      # (also once after the building is made)
func _sort_lamps() -> void:
	if _sort <= 0:
		return
	_sort -= 1
	if _sort > 0 or not KFxSwitch.on("sn_sorted"):
		return
	for id: String in zones:
		if not (zones[id] as Node3D).visible:
			continue
		for l: Light3D in ((zones[id] as Node3D).get("lamps") as Array):
			if l.light_bake_mode == Light3D.BAKE_DISABLED:
				l.light_bake_mode = Light3D.BAKE_DISABLED


## the air of the room one stands in: a zone's own, and over it what meta `airs` says of the room ([{box: AABB in the zone's axes, fog,
## exp, ambe, amb, gif}]). A great hall can carry a beam in thick air; a small dark room off it cannot, and the eye opens in there. (`eye` in a zone's
## own goes over all of its rooms: how far it opens in a house that is asleep)
func _room_air(z: Node3D, eye: Vector3) -> Dictionary:
	var sp: Dictionary = z.get("spec")
	if not z.has_meta("airs") or not KFxSwitch.on("sn_airs"):
		return sp
	var p := z.transform.affine_inverse() * eye
	for a: Dictionary in z.get_meta("airs"):
		if (a["box"] as AABB).has_point(p):
			return sp.merged(a, true)
	return sp


var _air0: Array = []            # the sky's own haze, for the zones that do not bring one
func _set_air(sp: Dictionary, k: float) -> void:
	var want := {"ambe": float(sp.get("ambe", 1.0)), "gif": float(sp.get("gif", 0.6)), "exp": float(sp.get("exp", 1.0)) * float(sp.get("eye", 1.0)), "fog": float(sp.get("fog", 5.0)) * 0.001, "amb": float(sp.get("amb", 0.0)), "skyc": float(sp.get("skyc", 1.0 if sp.get("sky", false) else 0.0))}
	for q: String in want:
		_env[q] = lerpf(float(_env.get(q, want[q])), want[q], k)
	var env: Environment = sky.env
	var open: bool = sp.get("sky", false)
	env.tonemap_exposure = _env["exp"]
	env.volumetric_fog_density = _env["fog"]
	env.volumetric_fog_albedo = sp.get("fogc", Color(0.92, 0.90, 0.86))
	env.volumetric_fog_length = float(sp.get("foglen", 90.0))
	env.volumetric_fog_gi_inject = _env["gif"]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY if open else Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = sp.get("ambc", Color(0.75, 0.8, 0.9))
	env.ambient_light_sky_contribution = _env["skyc"]
	env.ambient_light_energy = _env["ambe"] if open else _env["amb"]
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if open else Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = open
	env.fog_density = float(sp.get("haze", 0.0004))
	if _air0.is_empty():
		_air0 = [env.fog_light_color, env.fog_sun_scatter, env.fog_aerial_perspective]
	env.fog_light_color = sp.get("hazec", _air0[0])
	env.fog_sun_scatter = 0.0 if sp.has("hazec") else float(_air0[1])
	env.fog_aerial_perspective = 0.0 if sp.has("hazec") else float(_air0[2])
	env.fog_height = float(sp.get("hazeh", 0.0))
	env.fog_height_density = float(sp.get("hazek", 0.0)) if open else 0.0


## which zone a point is in: its room by the plan, the present zone kept while it still holds the point
func _zone_at(p: Vector3) -> String:
	if _fixed_zone != "":
		return _fixed_zone
	var best := ""
	var bv := INF
	for r: Dictionary in rooms:
		var id: String = r.get("built", r["zone"])
		if not zones.has(id):
			continue
		if p.y < float(r["y0"]) - 1.2 or p.y > float(r["y1"]) + 1.0:
			continue
		if not Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			continue
		var v := float(its_plan.call("area", r["poly"])) * float(r["h"])
		if id == active:
			return active
		if v < bv:
			bv = v
			best = id
	if best == "" and active == "" and not zones.is_empty():
		best = zones.keys()[0]
	return best


# ------------------------------------------------------------------ the walk
func _start() -> Array:
	for id: String in its_order:
		if zones.has(id):
			var z: Node3D = zones[id]
			var s: Array = z.get_meta("start", [Vector3(0, 0.2, -2), 0.0])
			var g := z.transform * (s[0] as Vector3)
			return [g, float(s[1]) + rad_to_deg(z.transform.basis.get_euler().y)]
	return [Vector3.ZERO, 0.0]


func _pois() -> Array:
	var out: Array = []
	var its_zones: Dictionary = its_plan.get("ZONES")
	for id: String in its_order:
		if not zones.has(id) or not its_zones.has(id):
			continue
		var z: Node3D = zones[id]
		var s: Array = z.get_meta("start", [Vector3(0, 0.2, -2), 0.0])
		out.append({"label": its_zones[id]["title"], "walk": true, "walk_pos": z.transform * (s[0] as Vector3), "yaw_deg": float(s[1]) + rad_to_deg(z.transform.basis.get_euler().y), "pitch_deg": 2.0})
	return out


func _physics_process(dt: float) -> void:
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			for c: Callable in (z.get("pticks") as Array):
				c.call(dt)
	if not _ride.has("t"):
		_physics_step_walker(dt)
	if walk_mode:
		if walker.is_on_floor():
			safe = walker.global_position
		elif walker.global_position.y < safe.y - 60.0:
			walker.global_position = safe + Vector3(0, 0.3, 0)
			walker.velocity = Vector3.ZERO


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_position = _cut["at"]      # (the rooms go on for someone who stands at the cut; the camera that draws them is kilometres off)
	_tick_lean(dt)
	var eye := cam.global_position
	_enter(_zone_at(eye))
	if active != "":
		var z: Node3D = zones[active]
		if active == "well" or z.has_meta("shut"):
			_show_neighbours(eye.y)
		_set_air(_room_air(z, eye), clampf(dt * 1.2, 0.0, 1.0))
		for id: String in zones:
			if (zones[id] as Node3D).visible:
				for c: Callable in ((zones[id] as Node3D).get("ticks") as Array):
					c.call(dt)
	_tick_sim(dt)
	_tick_body(dt)
	_tick_own(dt)
	_tick_prompt(dt)
	_tick_title(dt)
	_tick_probes(eye)
	if _rest > 0:
		_rest -= 1
		_batch_wait += 1
		if _rest == 0:
			get_viewport().scaling_3d_scale = _full
			_fog_n = 0
	var here: Dictionary = (its_plan.get("ZONES") as Dictionary).get(active, {})
	_tick_shots_and_cam(dt, its_caption, "%s\n%s" % [str(here.get("title", "")), str(here.get("sub", ""))])
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
		sky.env.background_mode = Environment.BG_COLOR      # (what is cut through is black, and so is the sky)
		sky.env.tonemap_exposure = float(_env.get("exp", 1.0)) * float(_cut["bright"])
		sky.env.fog_enabled = false
		sky.sun.directional_shadow_max_distance = cam.far      # (counted from the cut on: cam.near)
		sky.sun.directional_shadow_fade_start = 1.0
	_tick_fog()
	_sort_lamps()
	if chart != null and ui != null and ui.minimap_open and ui.chrome_visible:
		chart.call("tick")


## THE REFLECTIONS ARE TAKEN ONE PROBE AT A TIME, eighteen frames each (its six faces, then the blurred ones), and the engine takes them in the
## order its threads came upon them. The stone one stands on may be the tenth in line: for three seconds after one has come in it mirrors
## what the light's grid makes of the room, and then it changes. So a probe waits out of sight for its turn, and the turn goes to the nearest.
## Each is taken once; `take` puts those in line again whose room has changed (a probe draws itself anew when one of its properties moves)
const TAKE := 18
var _line: Array = []
var _take_n := 0
func take(ps: Array) -> void:
	for p: ReflectionProbe in ps:
		if not _line.has(p):
			_line.append(p)


func _tick_probes(eye: Vector3) -> void:
	_take_n -= 1
	if _take_n > 0 or _line.is_empty():
		return
	var next := -1
	var least := INF
	for i in _line.size():
		var p: ReflectionProbe = _line[i]
		if not (p.get_parent() as Node3D).is_visible_in_tree():
			continue
		var out := (p.global_transform.affine_inverse() * eye).abs() - p.size * 0.5
		var d := out.max(Vector3.ZERO).length() + p.size.length() * 0.001
		if d < least:
			least = d
			next = i
	if next < 0:
		return
	var p: ReflectionProbe = _line[next]
	_line.remove_at(next)
	if p.visible:
		p.origin_offset += Vector3(0.0, 0.002 if p.origin_offset.y < 0.0 else -0.002, 0.0)
	else:
		p.visible = true
	_take_n = TAKE


## a picture waits for them: so many frames are drawn at an eighth of the size before those that count (a batch's "rest")
const REST := 60
var _rest := 0
var _full := 1.0


## the fog remembers: nine tenths of every frame is the one before. Walking, that is what keeps it still; after a jump (a lift, a
## capsule, a camera put somewhere else) it hangs the last room's air in this one for a second. So a jump starts it afresh, as a
## running mean of the frames since
var _fog_n := 99
var _fog_eye := Vector3.INF
func _tick_fog() -> void:
	var p := cam.global_position
	if p.distance_to(_fog_eye) > 4.0:
		_fog_n = 0
	_fog_eye = p
	if _fog_n < 14:
		sky.env.volumetric_fog_temporal_reprojection_amount = minf(FOG_KEEP, float(_fog_n) / float(_fog_n + 1))
		_fog_n += 1


const FOG_KEEP := 0.92
var _cut := {}                   # a drawing being made: where the camera stands, square on, and how bright


## one walks to the right on the sheet: a plan has the visitor's left hand at the top, a long section looks to that hand
func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	_cut = {}
	if not j.has("cut"):
		if was:
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = _cam0[0]
			cam.far = _cam0[1]
			sky.sun.directional_shadow_fade_start = _cam0[2]
			sky.sun.directional_shadow_max_distance = float(((zones[active] as Node3D).get("spec") as Dictionary).get("sunfar", _far0)) if zones.has(active) else _far0
			_all_shown(false)
			sky.env.volumetric_fog_enabled = true
			sky.env.ssr_enabled = KFxSwitch.on("ssr")
			sky.env.glow_enabled = KFxSwitch.on("glow")
			_dry(false)
		return
	if not was:
		_cam0 = [cam.near, cam.far, sky.sun.directional_shadow_fade_start]
		_dry(true)
		_all_shown(true)
	var c: Array = j["c"]
	var b: Basis = {"plan": Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), "long": Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))}[j["cut"]]
	var at := (frames[j["zone"]] as Transform3D) * Transform3D(b, Vector3(c[0], c[1], c[2]))
	# Not a parallel camera: under one the engine (4.7.2) mirrors the bounce light about the line of sight, and each room is drawn with the
	# light of its other end. A real one four kilometres off, looking through a gap no wider than the sheet: what lies thirty metres behind
	# the cut is drawn one part in a hundred smaller than what lies in it
	var off := 4000.0 if j["cut"] == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.0))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])      # (measured in the plane of the cut)
	cam.far = off + float(j.get("deep", 60.0))
	cam.near = off
	sky.env.volumetric_fog_enabled = false
	sky.env.ssr_enabled = false      # (seen square on, a wet floor smears every lamp into a streak)
	sky.env.glow_enabled = false


## a drawing shows everything at once, however far off its camera stands: no lamp goes out with the distance, and no small thing
var _shown: Array = []      # [node, property, what it was]
func _all_shown(on: bool) -> void:
	for q: Array in _shown:
		if is_instance_valid(q[0]):
			(q[0] as Node).set(q[1], q[2])
	_shown.clear()
	if not on:
		return
	for n: Node in find_children("*", "VisualInstance3D", true, false):
		if n is Light3D and not n is DirectionalLight3D and (n as Light3D).distance_fade_enabled:
			_shown.append([n, "distance_fade_enabled", true])
			(n as Light3D).distance_fade_enabled = false
		elif n is GeometryInstance3D and (n as GeometryInstance3D).visibility_range_end > 0.0:
			_shown.append([n, "visibility_range_end", (n as GeometryInstance3D).visibility_range_end])
			(n as GeometryInstance3D).visibility_range_end = 0.0


## every polished stone made matt for a drawing: seen square on, a floor mirrors the walls in streaks that fan out from the sheet's middle
func _dry(on: bool) -> void:
	for key: String in (mats.get("_m") as Dictionary):
		var m := (mats.get("_m") as Dictionary)[key] as ShaderMaterial
		if m == null:
			continue
		if on and not m.has_meta("rough_was"):
			m.set_meta("rough_was", [m.get_shader_parameter("rough_add"), m.get_shader_parameter("pools")])
			m.set_shader_parameter("rough_add", 0.6)
			if (m.get_meta("rough_was") as Array)[1] != null:      # (and the puddles are not part of the plan)
				m.set_shader_parameter("pools", 0.0)
		elif not on and m.has_meta("rough_was"):
			m.set_shader_parameter("rough_add", (m.get_meta("rough_was") as Array)[0])
			m.set_shader_parameter("pools", (m.get_meta("rough_was") as Array)[1])
			m.remove_meta("rough_was")


var _cam0 := []
func _on_batch_hook(j: Dictionary) -> void:
	_fixed_zone = str(j.get("zone", ""))
	_rest = int(j.get("rest", REST))
	if get_viewport().scaling_3d_scale > 0.2:
		_full = get_viewport().scaling_3d_scale
	get_viewport().scaling_3d_scale = 0.125 if _rest > 0 else _full
	cam.fov = float(j.get("fov", 70.0))
	_set_cut(j)
	if ui != null:
		ui.visible = not bool(j.get("hide_ui", true))
	if _title != null:
		_title.visible = false
		_subt.visible = false
	_own_put = []
	for id: String in zones:
		var how: Array = [(zones[id] as Node3D).get("gi_spec")] + ((zones[id] as Node3D).get("gi_more") as Array)
		for i in how.size():
			var v := (zones[id] as Node3D).get_node_or_null("GI" if i == 0 else "GI%d" % (i + 1)) as VoxelGI
			if v != null and v.data != null:
				v.data.energy = float(how[i]["energy"]) * float(j.get("gi", 1.0))
	if j.has("me"):      # [zone, x, y, z, which way in degrees]: where the one who looks stands, for the shadow
		var f: Transform3D = frames[j["me"][0]]
		_own_put = [f * Vector3(j["me"][1], j["me"][2], j["me"][3]), f.basis.get_euler().y + deg_to_rad(float(j["me"][4]))]
	if j.has("do"):
		for d: String in (j["do"] as Array):
			var q := d.split("=")      # ("boat=40": with a number)
			if has_method("do_" + q[0]):
				if q.size() > 1:
					call("do_" + q[0], float(q[1]))
				else:
					call("do_" + q[0])
	var hold := _fixed_zone
	if hold != "" and zones.has(hold):
		active = ""
		_enter(hold, true)
	elif j.has("eye"):
		var e: Array = j["eye"]
		active = ""
		_enter(_zone_at(Vector3(e[0], e[1], e[2])), true)
	if j.has("use") and zones.has(active):      # one of the room's own prompts, by its words, as if [E] had been pressed at it
		for u: Dictionary in ((zones[active] as Node3D).get("uses") as Array):
			if str(u["prompt"]) == str(j["use"]):
				(u["act"] as Callable).call({})
				break
	if j.has("until") and sim != null:      # [their trade, zone, x, y, z, how near]: the day goes on until one of them is there, on foot
		var u: Array = j["until"]
		var at: Vector3 = (frames[u[1]] as Transform3D) * Vector3(u[2], u[3], u[4])
		var found := false
		for i in 2400:
			for c: Dictionary in (sim.get("citizens") as Array):
				if str(c["role"]) == str(u[0]):
					var p: Dictionary = sim.call("citizen_pos", c)
					found = found or (bool(p["moving"]) and bool(p["drawn"]) and (p["pos3"] as Vector3).distance_to(at) < float(u[5]))
			if found:
				break
			sim.call("step_minutes", 0.1)
		print("until %s: %s at minute %.1f" % [u[0], "there" if found else "nobody came", float(sim.get("clock_min"))])
	if j.has("run") and zones.has(active):      # so many seconds go by in the room before the shot: doors, lamps, servitors
		var e: Array = j.get("eye", [0, 0, 0])
		cam.global_position = Vector3(e[0], e[1], e[2])
		for i in int(float(j["run"]) / 0.05):
			for q: String in ["ticks", "pticks"]:
				for c: Callable in ((zones[active] as Node3D).get(q) as Array):
					c.call(0.05)
	if touch != null:
		touch.call("batch", j, active)


## (a batch's "do") the Balconies: a paper bird in the air before one, let go so many seconds ago
func do_bird(t: float) -> void:
	if zones.has("well"):
		((zones["well"] as Node3D).get_meta("bird") as Callable).call(t)


## (a batch's "do") ring for the held suite's steward
func do_ring() -> void:
	if zones.has("suite_held"):
		((zones["suite_held"] as Node3D).get_meta("ring") as Callable).call({})


func _exit_tree() -> void:
	_deep(false, false, false, false)
	RenderingServer.environment_set_ssr_half_size(bool(ProjectSettings.get_setting("rendering/environment/screen_space_reflection/half_size", true)))
	RenderingServer.gi_set_use_half_resolution(bool(ProjectSettings.get_setting("rendering/global_illumination/gi/use_half_resolution", false)))
	if mats != null:
		mats.call("stop_cooking")


## how finely the lamps' shadow maps measure depth. A lamp that stands for the sun stands 150 m off, and at that distance one step of the
## engine's 16 bits is several metres: walls shadow themselves in blocks, and a window's light arrives with pieces cut out of it along
## ruled lines. 32 bits end that. And how fine the maps are: a sun covers fourteen metres of window, and in the engine's own atlas its map is
## 1,024 points wide at best, so the edges of every patch of sunlight had teeth. At 8192 it is 2,048, and any other lamp's twice what it was
## (four places of 2048, thirty-two of 1024, sixty-four of 512; 256 MB, against the 32 the engine takes unasked)
func _deep(on: bool, calm: bool, soft: bool, full: bool) -> void:
	var vp := get_viewport()
	if vp != null:
		vp.positional_shadow_atlas_16_bits = not on
		var fine := on and KFxSwitch.on("sn_atlas")
		vp.positional_shadow_atlas_size = 8192 if fine else 4096
		vp.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4
		vp.positional_shadow_atlas_quad_1 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16 if fine else Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4
		vp.positional_shadow_atlas_quad_2 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16
		vp.positional_shadow_atlas_quad_3 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_64
	# (and what of a stone's grain falls between two pixels goes into its roughness, four times as readily as the engine's default: a
	# honed wall seen from thirty metres glittered like foil)
	RenderingServer.screen_space_roughness_limiter_set_active(true, 1.0 if calm else 0.25, 0.40 if calm else 0.18)
	# (a lamp here has a size, and so its shadow an edge that widens: asked for at eight points that edge is a halftone, at twenty-four a blur)
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if soft else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if soft else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	# (what a floor mirrors and what the walls give each other are worked out at half the screen's size unless told otherwise. This is a house of
	# polished floors and of reeds a hand wide: at half size the edge of every reflection has teeth, and a narrow face is striped)
	RenderingServer.environment_set_ssr_half_size(not full)
	RenderingServer.gi_set_use_half_resolution(not full)


## (a batch's "do") the roof: turn the wheel; let oneself be seen at the end of the white way (one has the mask by then)
func do_wheel() -> void:
	if zones.has("roof"):
		((zones["roof"] as Node3D).get_meta("ring") as Callable).call({})


func do_show() -> void:
	set_flag("mask", true)
	_mask_k = 0.12
	if zones.has("roof"):
		((zones["roof"] as Node3D).get_meta("show") as Callable).call({})


## (a batch's "do") one has given up a petition and carries its number
func do_tally() -> void:
	set_flag("petition", 3)
	set_flag("tally", true)


## (a batch's "do") lean on the screen of the suite one is in
func do_push() -> void:
	for id: String in ["suite_kept", "suite_held"]:
		if zones.has(id):
			((zones[id] as Node3D).get_meta("push") as Dictionary)["on"] = true


## (a batch's "do") the boat of the undercroft, so many metres along its round, and there it stays
func do_boat(d: float) -> void:
	if zones.has("undercroft"):
		((zones["undercroft"] as Node3D).get_meta("boat") as Dictionary).merge({"d": d, "hold": 1e9, "v": 0.0}, true)


## where the walker's feet are (the eye less a person's height, when one flies)
func eye_feet() -> Vector3:
	return walker.global_position if walk_mode else cam.global_position - Vector3(0, 1.62, 0)


func sound(what: String, at: Vector3, k: float) -> void:
	if audio != null:
		audio.call("cue", what, at, k)


## is one of the residents at a door: within hw of its middle and dz of its face
func someone_near(t: Transform3D, hw: float, dz: float) -> bool:
	if sim == null:
		return false
	var o := t.origin
	var inv := t.affine_inverse()
	for c: Dictionary in sim.get("citizens"):
		var p: Vector3 = (sim.call("citizen_pos", c) as Dictionary)["pos3"]
		if absf(p.y - o.y) > 2.0 or absf(p.x - o.x) > hw + dz or absf(p.z - o.z) > hw + dz:
			continue
		var l := inv * p
		if absf(l.x) < hw and absf(l.z) < dz:
			return true
	return false


# ------------------------------------------------------------------ what the walker is, has and wears
func has(flag: String) -> bool:
	return bool(flags.get(flag, false))


func set_flag(flag: String, v: Variant = true) -> void:
	flags[flag] = v


func flag(what: String, d: Variant = null) -> Variant:
	return flags.get(what, d)


## (a room's act) something is put into the visitor's hand
func give(item: String, n := 1) -> bool:
	return touch != null and bool(touch.call("receive", item, n))


## is it in the visitor's bag; and out of the bag again, onto a place in a zone, where it can be taken back
func carries(item: String) -> bool:
	return touch != null and bool(touch.call("has", item))


func hand_over(item: String) -> bool:
	return carries(item) and int((touch.get("inv") as RefCounted).call("remove", str((touch.get("wares") as GDScript).get("PRE")) + item, 1)) > 0


func leave(item: String, z: Node3D, at: Vector3, yaw_at: float, sub: String, up := Vector3.UP) -> bool:
	return touch != null and bool(touch.call("leave", item, z, at, yaw_at, sub, up))


## is the head bowed: for half a second, by looking down or by the key. One who flies is not asked
func bowed() -> bool:
	return not walk_mode or _bow_held > 0.45


func bow() -> void:
	_bow_t = 2.6
	sound("cloth", eye_feet() + Vector3(0, 1.0, 0), 0.5)


func wear_mask(on: bool) -> void:
	flags["mask"] = on
	_mask_t = 2.6 if on else 0.0
	sound("mask", eye_feet() + Vector3(0, 1.6, 0), 1.0)
	toast("The mask", "It was warm already. From here on nobody looks at me. I had expected to mind.", 7.0)


## a closed car: the dark, the hum, another floor
func ride(zone: String, lp: Vector3, lyaw: float, text: String) -> void:
	if _ride.has("t"):
		return
	_ride = {"t": 0.0, "zone": zone, "p": lp, "yaw": lyaw, "text": text, "done": false}
	sound("lift", eye_feet(), 1.0)


func _tick_body(dt: float) -> void:
	if _bow_t > 0.0:
		_bow_t -= dt
		pitch = lerpf(pitch, -0.62 if _bow_t > 0.7 else -0.02, clampf(dt * 4.5, 0.0, 1.0))
	_bow_held = minf(1.0, _bow_held + dt) if walk_mode and pitch < -0.30 else maxf(0.0, _bow_held - dt * 0.35)
	_mask_t = maxf(0.0, _mask_t - dt)
	var want := (0.12 + 0.88 * smoothstep(0.0, 1.8, _mask_t)) if has("mask") else 0.0
	_mask_k = move_toward(_mask_k, want, dt * 1.6)
	var fade := 0.0
	if _ride.has("t"):
		_ride["t"] = float(_ride["t"]) + dt
		var t: float = _ride["t"]
		fade = smoothstep(0.0, 0.7, t) * smoothstep(3.4, 2.5, t)
		if t > 1.0 and not bool(_ride["done"]):
			_ride["done"] = true
			if _ride["text"] != "":
				toast("Going up" if _to_world(_ride["zone"], _ride["p"]).y > eye_feet().y else "Going down", _ride["text"], 3.0)
			stand(_ride["zone"], _ride["p"], _ride["yaw"])
		if t > 3.4:
			_ride = {}
	if _view != null:
		_view.set_shader_parameter("k", _mask_k)
		_view.set_shader_parameter("fade", fade)
		var vs := get_viewport().get_visible_rect().size
		_view.set_shader_parameter("aspect", vs.x / maxf(vs.y, 1.0))
		_view_rect.visible = _mask_k > 0.004 or fade > 0.004


## out over the rail, or back if one is out already (sn_zone.gd, lean): is one on the way out
func lean(eye: Vector3, at: Vector3) -> bool:
	if bool(_lean.get("out", false)):
		_lean["out"] = false
		return false
	var d := at - eye
	_lean = {"eye": eye, "from": walker.global_position, "yaw0": yaw, "pitch0": pitch, "yaw": atan2(-d.x, -d.z), "pitch": clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.45, 1.45), "t": float(_lean.get("t", 0.0)), "out": true}
	sound("cloth", eye, 0.5)
	return true


func _tick_lean(dt: float) -> void:
	if _lean.is_empty():
		return
	if not walk_mode or _ride.has("t"):
		_lean = {}
		return
	if walker.global_position.distance_to(_lean["from"]) > 0.06:
		_lean["out"] = false
	var out: bool = _lean["out"]
	var was: float = _lean["t"]
	var t := move_toward(was, 1.0 if out else 0.0, dt / (0.9 if out else 0.45))
	_lean["t"] = t
	var s := smoothstep(0.0, 1.0, t)
	if out and was < 1.0:      # (once out there one looks where one likes)
		yaw = lerp_angle(_lean["yaw0"], _lean["yaw"], s)
		pitch = lerpf(_lean["pitch0"], _lean["pitch"], s)
	var from := walker.global_position + Vector3(0.0, 1.62, 0.0)
	if not first_person:
		from += Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized() * 3.8
	cam.global_position = from.lerp(_lean["eye"], s)
	if t <= 0.0:
		_lean = {}


func lift_arrived(_y: float, nm: String) -> void:
	_show_title(nm, "")


func _to_world(zone: String, p: Vector3) -> Vector3:
	return (frames.get(zone, Transform3D.IDENTITY) as Transform3D) * p


## set the walker down in a zone, at a place and a heading of its own frame
func stand(zone: String, lp: Vector3, lyaw := 0.0) -> void:
	var g := _to_world(zone, lp)
	_place_walker(g.x, g.z, g.y)
	safe = g
	yaw = (frames.get(zone, Transform3D.IDENTITY) as Transform3D).basis.get_euler().y + deg_to_rad(lyaw)
	pitch = 0.0
	cam.global_position = g + Vector3(0, 1.62, 0)
	var at := _zone_at(g + Vector3(0, 1.0, 0))
	_enter(at if at != "" else zone, true)      # (a cell or a niche beside its room lies in none of the plan's rooms: then it is the zone one was put into, or one wakes in the dark)


## what is said. What the key's own act says stays until one has done with it; what happens by itself passes
func toast(a: String, b: String, secs := 6.0) -> void:
	if touch != null and bool(touch.get("acting")):
		(touch.get("rd") as CanvasLayer).call("observe", a, b)
	elif hud != null:
		hud.call("show_toast", a, b, secs)


# ------------------------------------------------------------------ what a hand can do
## nothing is offered through a wall ("Address the Heir", to somebody behind the Heir's screen). What stops the look less than a metre from the
## thing is the thing itself (`wide`: or further, when it is a big one); and the second look, half a metre higher, is over a rail
func sees(v: Vector3, p: Vector3, wide := 1.0) -> bool:
	var space := get_world_3d().direct_space_state
	for up: float in [0.0, 0.55]:
		var q := PhysicsRayQueryParameters3D.create(v, p + Vector3(0, up, 0))
		if walker is CollisionObject3D:
			q.exclude = [(walker as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or (hit["position"] as Vector3).distance_to(p) < wide:
			return true
	return false


## a word with a resident: they turn, they bow, and they say what one says
func _speak(who: Dictionary) -> void:
	who["greet"] = float(sim.get("clock_min")) + 5.0 * KGamePace.game_min_per_s()
	var d: Array = sim.call("describe", who)
	var known := _known(who)
	toast(str(d[0]), known if known != "" else str(d[1]), 6.0)


## One of the proxies is somebody (*proposed*: the petition the visitor carries, sn_goods_text.gd). Which of them it is is settled when one has
## spoken to three at the Exchange: the third. From then on it is she
var _spoken := {}
var _she := ""
func _known(who: Dictionary) -> String:
	var id := str(who["id"])
	if str(who["role"]) != "proxy" or not str(who["act"]) in ["WORK", "SOCIALIZE"] or bool(sim.call("is_still")) or (not has("sister") and id in _spoken):
		return ""
	if not has("sister"):
		_spoken[id] = true
		if _spoken.size() < 3:
			return ""
		set_flag("sister")
		_she = id
		return "“You should eat more,” it says, quietly, and in a voice I have not heard since the small canals froze. The mask is the same as all the others. Then it bows, to the depth laid down for a Second Secretary, and takes the next. A name, I had asked for, or failing that a number. It is No. %s." % str(who["number"])
	return "It is speaking to somebody else, in the voice that they all have. I stood near enough to be sure, and then I was not." if _she == id else ""


func _tick_prompt(dt: float) -> void:
	if hud == null or touch == null:
		return
	hud.set("suppressed", not _batch_jobs.is_empty() or _shot_path != "")
	ctx_now = KInteract.ctx(cam.global_position - Vector3(0, 1.62, 0), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
	touch.call("step", dt, ctx_now, walk_mode and not _ride.has("t"), hud)


func _unhandled_input(ev: InputEvent) -> void:
	if touch != null and bool(touch.call("input", ev, walk_mode and not _ride.has("t"))):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)


func _setup_view() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 15
	add_child(cl)
	_view_rect = ColorRect.new()
	_view_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view = ShaderMaterial.new()
	_view.shader = load("res://sanctum/shaders/sn_view.gdshader")
	_view_rect.material = _view
	_view_rect.visible = false
	cl.add_child(_view_rect)


func _setup_title() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 17
	add_child(cl)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	vb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vb.position.y -= 190.0
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(vb)
	_title = Label.new()
	_subt = Label.new()
	for l: Label in [_title, _subt]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.modulate.a = 0.0
		vb.add_child(l)
	_title.add_theme_font_size_override("font_size", 30)
	_subt.add_theme_font_size_override("font_size", 16)


func _show_title(a: String, b: String) -> void:
	if _title == null:
		return
	_title.text = a.to_upper()
	_subt.text = b
	_title_t = 6.0


func _tick_title(dt: float) -> void:
	if _title == null or _title_t <= 0.0:
		return
	_title_t -= dt
	var a := clampf(minf(6.0 - _title_t, _title_t) / 1.2, 0.0, 1.0)
	_title.modulate.a = a
	_subt.modulate.a = a * 0.8
