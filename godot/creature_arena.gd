extends Node3D
## The creature arena: animals and the Mechs kit's walkers fighting on open ground, nobody at the keys
## (krator/combat/kcombat_bestiary.gd, kcombat_creature.gd; kparty_combat.add_creature).
##   <godot> --path godot res://creature_arena.tscn
##   ... '--' --shots=<prefix> --at=2.5,4,6   one PNG a time (<prefix>_<t>.png), then quit
##   ... '--' --bout=<n>                      0: a lynx against a horse, 1: a walker against two mules, 2: a mammoth and an
##                                            aurochs against two Ancient troopers, 3: an Iziz Castra whose pilot is killed
##                                            in the seat (it stops dead) and whose reserve climbs in; default all, side by side
## An Iziz walker works only with a pilot in its seat (krator/combat/kmech_crew.gd): each bout's walker has its crew, real
## people who stand beside it and climb in at the start (a mech entry's 4th item: how many; the first is the pilot).
## Keys: 1-4 frame a bout, Space pauses, R restarts.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")

const BOUTS := [
	{"at": Vector3(-16, 0, 0), "party": [["fauna", "horse", Vector3(0, 0, 0)]], "foe": [["fauna", "suevite_lynx", Vector3(4, 0, 3)]]},
	{"at": Vector3(0, 0, 0), "party": [["fauna", "mule", Vector3(7, 0, 0)], ["fauna", "mule", Vector3(-6, 0, 4)]], "foe": [["mech", "iz_lictor", Vector3(0, 0, -2), 1]]},
	{"at": Vector3(22, 0, 0), "party": [["fauna", "two-snout-mammoth", Vector3(0, 0, -4)], ["fauna", "great-aurochs", Vector3(-5, 0, 2)]], "foe": [["mech", "an_trooper", Vector3(4, 0, 4)], ["mech", "an_trooper", Vector3(6, 0, -1)]]},
	{"at": Vector3(0, 0, 26), "party": [["fauna", "great-aurochs", Vector3(9, 0, 2)]], "foe": [["mech", "iz_castra", Vector3(0, 0, 0), 2]],
		# (the pilot dies as the two close: the Castra's first stomp would end it)
		"reserve": Vector3(-4, 0, -4), "kill_at": 3.0, "relieve_at": 4.5},
]

var combats: Array = []
var cam: Camera3D = null
var spawner: KratorCaravanSpawner = null
var loader: KratorVehiclesLoader = null
var paused := false
var t := 0.0
var shots: Array = []
var shot_prefix := ""
var only := -1
var _cam_at := Vector3(0, 9, 22)
var _events: Array = []         # [{t, kind, combat, mech, who}]
var _cam_look := Vector3(0, 1.2, 0)


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shot_prefix = a.trim_prefix("--shots=")
		elif a.begins_with("--at="):
			for s: String in a.trim_prefix("--at=").split(","):
				shots.append(float(s))
		elif a.begins_with("--bout="):
			only = int(a.trim_prefix("--bout="))
		elif a.begins_with("--cam="):
			var c := a.trim_prefix("--cam=").split(",")
			_cam_at = Vector3(float(c[0]), float(c[1]), float(c[2]))
		elif a.begins_with("--look="):
			var l := a.trim_prefix("--look=").split(",")
			_cam_look = Vector3(float(l[0]), float(l[1]), float(l[2]))
	_stage()
	spawner = KratorCaravanSpawner.new()
	add_child(spawner)
	loader = KratorVehiclesLoader.new()
	_start()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.5, 0.78)
	sm.sky_horizon_color = Color(0.72, 0.76, 0.8)
	sm.ground_horizon_color = Color(0.55, 0.5, 0.42)
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 200)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.46, 0.41, 0.31)
	gm.roughness = 0.95
	g.material_override = gm
	add_child(g)
	cam = Camera3D.new()
	cam.fov = 55.0
	add_child(cam)
	cam.position = _cam_at
	cam.look_at(_cam_look, Vector3.UP)


func _flat(_x: float, _z: float) -> float:
	return 0.0


func _start() -> void:
	for c_v: Variant in combats:
		(c_v as Node).queue_free()
	combats.clear()
	_events.clear()
	t = 0.0
	for i in range(BOUTS.size()):
		if only >= 0 and i != only:
			continue
		var bout: Dictionary = BOUTS[i]
		var combat := PartyCombat.new()
		combat.name = "Bout%d" % i
		add_child(combat)
		combat.setup(null, false)
		var at: Vector3 = bout["at"]
		for side: String in ["party", "foe"]:
			var n := 0
			for e_v: Variant in bout[side]:
				var e: Array = e_v
				var c: KCombatCreature = KCombatCreature.fauna(spawner, String(e[1]), _flat) if e[0] == "fauna" else KCombatCreature.mech(loader, String(e[1]), 0, _flat)
				if c == null:
					push_warning("creature_arena: no %s" % str(e[1]))
					continue
				n += 1
				c.who = "%s %d" % [c.who, n]
				combat.add_child(c)
				c.position = at + (e[2] as Vector3)
				var to := at - c.position
				c.yaw = atan2(to.x, to.z)
				c.rotation.y = c.yaw
				combat.call("add_creature", c, side)
				# its crew: people of its side beside it, who climb in (the first takes the pilot's seat)
				if e.size() > 3 and c.crew != null:
					var crew: Array = []
					for k in range(int(e[3])):
						var spot := c.crew.board_spot() + Vector3(0.9 * k, 0, 1.2 * k)
						crew.append(_person(combat, "%s crew %d" % [c.who, k + 1], spot, side, 900 + 31 * i + k))
					combat.call("order_board", crew, c)
					if bout.has("reserve"):
						var rv := _person(combat, "%s reserve" % c.who, c.position + (bout["reserve"] as Vector3), side, 977 + i)
						rv.set("manual", true)           # (he waits by the walker)
						_events.append({"t": float(bout["kill_at"]), "kind": "kill", "combat": combat, "mech": c})
						_events.append({"t": float(bout["relieve_at"]), "kind": "relieve", "combat": combat, "mech": c, "who": rv})
		combats.append(combat)


## a person of `side` standing at `at`: an Izani figure on a fight body, enlisted
func _person(combat: Node, who: String, at: Vector3, side: String, seed_v: int) -> Node3D:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_male" if seed_v % 3 != 0 else "mpfb_female")
	var rec := KratorSimCrowd.build_cultural_record(seed_v, fig.kit, "izani", "commoner")
	if not rec.is_empty():
		fig.apply(rec)
	var holder := Node3D.new()
	holder.name = (who + "_holder").validate_node_name()
	combat.add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, who, _flat)
	combat.add_child(b)
	combat.call("add_body", b, side, 1.0, {"melee_atk": 50.0, "melee_def": 50.0, "dodge": 45.0, "toughness": 50.0})
	return b


func _run_events() -> void:
	for ev_v: Variant in _events.duplicate():
		var ev: Dictionary = ev_v
		if t < float(ev["t"]):
			continue
		_events.erase(ev)
		var combat := ev["combat"] as Node
		var c := ev["mech"] as KCombatCreature
		if ev["kind"] == "kill":
			# (a bolt through the cab: the pilot dies in the seat)
			var p := c.crew.pilot()
			if p != null:
				var f: Dictionary = combat.call("fighter", p)
				if not f.is_empty():
					(f["stats"] as KCombatStats).blood_pool = 0.0
		elif ev["kind"] == "relieve":
			# the fallen pilot is taken off and the reserve climbs in
			for s_v: Variant in c.crew.seats:
				var s: Dictionary = s_v
				if String(s["role"]) == "pilot" and s["person"] != null:
					combat.call("unboard", s["person"])
			(ev["who"] as Node3D).set("manual", false)
			combat.call("order_board", [ev["who"]], c)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed:
		var k := (ev as InputEventKey).keycode
		if k == KEY_SPACE:
			paused = not paused
		elif k == KEY_R:
			_start()
		elif k >= KEY_1 and k <= KEY_4:
			var at: Vector3 = BOUTS[k - KEY_1]["at"]
			cam.position = at + Vector3(0, 6, 13)
			cam.look_at(at + Vector3(0, 1.2, 0), Vector3.UP)


func _process(dt: float) -> void:
	if paused:
		return
	var step := 1.0 / 30.0 if shot_prefix != "" else minf(dt, 0.05)
	for c_v: Variant in combats:
		(c_v as Node).call("step", step)
	t += step
	_run_events()
	if shot_prefix != "" and not shots.is_empty() and t >= float(shots[0]):
		var at := float(shots.pop_front())
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var p := "%s_%04.1f.png" % [shot_prefix, at]
		img.save_png(p)
		print("WROTE_SHOT ", p)
		var lines := []
		for c_v2: Variant in combats:
			for f_v: Variant in (c_v2 as Node).get("fighters"):
				var f: Dictionary = f_v
				var mm := f["member"] as Node3D
				var extra := ""
				if mm is KCombatCreature and (mm as KCombatCreature).crew != null:
					extra = " powered=%s aboard=%s" % [(mm as KCombatCreature).powered, (mm as KCombatCreature).crew.aboard().map(func(p: Node3D) -> String: return "%s@%s" % [p.get("who"), p.get_parent().name])]
				elif mm.has_meta("krator_aboard"):
					extra = " aboard at %s" % str(mm.global_position)
				lines.append("%s[%s] %s %s%s" % [mm.get("who"), f["side"], (c_v2 as Node).call("condition", mm), (f["brain"] as KCombatBrain).current_clip, extra])
		print("STATE t=%.1f " % at, lines)
		if shots.is_empty():
			get_tree().quit()
