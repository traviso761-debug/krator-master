extends "res://xanadu/xa_scene_base.gd"
## The guild halls and mercenary halls of Xanadu, the Iziz Vernacular and the Iron Republic, lit (`res://guild_halls.tscn`;
## core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md step H5). Three streets, a kit each: every hall's body and beside it its cuts
## at the ground and upper storeys, the rooms holding what their programmes count, every lamp, forge hearth and gate lantern
## lit from the hall's own record and run from the sky's clock (the HUD's slider, or `--hour=`). Built by
## `res://halls/guild_halls_builder.gd` from core/hall/tools/godot_halls.py --packs.
##   godot --path godot res://guild_halls.tscn -- --hour=21 --at=goldsmiths
##   godot --path godot res://guild_halls.tscn -- --at=MC-01-ground          (a hall's cut, from above)
##   godot --path godot res://guild_halls.tscn -- --shot-batch=<jobs.json>     (jobs: eye, at, hour, out)

const GuildHallsBuilder := preload("res://halls/guild_halls_builder.gd")

var halls: RefCounted = null
var light_state := {"lights_on": 0, "lamps_on": 0, "day": 1.0, "night": 0.0, "noon": 0.0}
var _t := 0.0


func _flat(_x: float, _z: float) -> float:
	return 0.0


func _ready() -> void:
	_parse_base_cli()
	if _cli_day < 0.0:
		_cli_day = 12.0
	# (the Giant hides the sun here from about 8:45 to 10:45 that day: 10:24 opened in the dark)
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.0, 11.5, 320.0)
	_setup_player_and_camera()
	enable_crowd = false
	build_heightfield_terrain(81, 16.0, Callable(self, "_flat"), "xanadu", -99999.0, {
		"verdure": 0.45,
		"desert_variety": 0.2,
		"ground_tint": Vector3(0.86, 0.86, 0.78),
	})
	halls = GuildHallsBuilder.new()
	halls.build(self)
	var pois: Array = []
	for h_v: Variant in (halls.get("halls") as Array):
		var h: Dictionary = h_v
		var views: Array = h["views"]
		var b: Array = (h["rec"] as Dictionary)["bounds"]
		var o: Vector3 = (views[0] as Dictionary)["origin"]
		var cx := o.x + (float(b[0]) + float(b[1])) * 0.5
		pois.append({"label": str(h["label"]).capitalize(), "eye": Vector3(cx - 18.0, 14.0, o.z + float(b[3]) + 30.0), "target": Vector3(cx, 4.0, o.z + (float(b[2]) + float(b[3])) * 0.5)})
		for v_v: Variant in views.slice(1):
			var v: Dictionary = v_v
			var vo: Vector3 = v["origin"]
			var vx := vo.x + (float(b[0]) + float(b[1])) * 0.5
			pois.append({"label": "  cut at the %s storey" % str(v["cut"]), "eye": Vector3(vx, 26.0, vo.z + float(b[3]) + 16.0), "target": Vector3(vx, 0.0, vo.z + (float(b[2]) + float(b[3])) * 0.5)})
	for s_v: Variant in (halls.get("streets") as Array):
		var s: Dictionary = s_v
		pois.append({"label": "The street of %s" % str(s["name"]), "eye": Vector3(0.0, 90.0, float(s["z"]) + 120.0), "target": Vector3(0.0, 0.0, float(s["z"]) - 20.0)})
	_setup_standard_hud(pois)
	_apply_named_view()
	var s0: Dictionary = (halls.get("streets") as Array)[0] if not (halls.get("streets") as Array).is_empty() else {"z": 0.0}
	_apply_cli_view_or_batch(Vector2(0.0, float(s0["z"]) + 12.0), 0.0)   # (the halls stand north of the street)
	_update_lights(0.0)


## `--at=<owner>` looks at a hall's body from its street ('goldsmiths', 'MC-03', 'iziz-watch', 'roketstad-kontor', or a def key),
## `--at=<owner>-ground` / `-upper` down into a cut, `--at=<owner>-gate` stands in its gate looking in.
func _apply_named_view() -> void:
	if _cli_at_name == "" or _cli_has_eye:
		return
	var name := _cli_at_name
	var which := ""
	for w: String in ["-ground", "-upper", "-gate"]:
		if name.ends_with(w):
			which = w.substr(1)
			name = name.trim_suffix(w)
	var h: Dictionary = halls.call("find", name)
	if h.is_empty():
		return
	var b: Array = (h["rec"] as Dictionary)["bounds"]
	var mid := Vector2((float(b[0]) + float(b[1])) * 0.5, (float(b[2]) + float(b[3])) * 0.5)
	_cli_has_eye = true
	for v_v: Variant in (h["views"] as Array):
		var v: Dictionary = v_v
		var o: Vector3 = v["origin"]
		var cut := str(v["cut"]) if v["cut"] != null else ""
		if which in ["ground", "upper"] and cut == which:
			_cli_eye = Vector3(o.x + mid.x + 4.0, 24.0 + (5.0 if which == "upper" else 0.0), o.z + float(b[3]) + 14.0)
			_cli_at = Vector3(o.x + mid.x, 1.0, o.z + mid.y)
			return
		if cut == "" and which == "gate":
			var g: Dictionary = (h["rec"] as Dictionary).get("gate", {})
			var gx := o.x + (float(g.get("x0", -1.0)) + float(g.get("x1", 1.0))) * 0.5
			_cli_eye = Vector3(gx, 1.7, o.z + float(g.get("z", b[3])) + 2.5)
			_cli_at = Vector3(gx, 1.6, o.z + mid.y)
			return
		if cut == "" and which == "":
			_cli_eye = Vector3(o.x + mid.x - 22.0, 13.0, o.z + float(b[3]) + 32.0)
			_cli_at = Vector3(o.x + mid.x, 4.0, o.z + mid.y)
			return


func _update_lights(dt: float) -> void:
	_t += dt
	if halls == null or sky == null:
		return
	var sun_alt := 0.45
	if sky.state != null and sky.state.has("sunDir"):
		sun_alt = asin(clampf((sky.state["sunDir"] as Vector3).y, -1.0, 1.0))
	light_state = halls.call("update", sun_alt, float(sky.hour), _t, cam.global_position if cam != null else Vector3.ZERO)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_update_lights(dt)
	var st: Dictionary = halls.get("stats") if halls != null else {}
	var extra := "Guild and mercenary halls · %d halls, %d views\nLights on: %d of %d (%d lamps) · flames %d · pieces %d\nDay %.2f · night %.2f" % [
		int(st.get("halls", 0)), int(st.get("views", 0)), int(light_state["lights_on"]), int(st.get("lights", 0)), int(light_state["lamps_on"]),
		int(st.get("flames", 0)), int(st.get("pieces", 0)), float(light_state["day"]), float(light_state["night"])]
	_tick_shots_and_cam(dt, "GUILD HALLS · Xanadu, Iziz, the Republic", extra)
