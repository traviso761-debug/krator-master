extends CanvasLayer
## A game in its place (krator/kgame.gd): the player made as the party's one member (the host's _make_party(""), Esper's
## party walked by hand), the origin's kit in its inventory (or the saved inventory on a load), the member's meta (a
## waterskin's draughts), the origin's opening text once, the objective in the corner, and F5 to save.
## A host is an esper.gd scene (oidong.gd): it has party, walker, yaw, sky and _make_party.
##   setup(host, rec)   -> true once the player stands in the party with its kit
##   save()             -> true when the record is written (the inventory, where the player stands, the hour and day)
## The origin's people (its `npcs`: Brother Tenzin at Longsong) stand at their spots; E near one talks (the shared talk
## window, krator/npc_talk.gd). A talk keyed to an open objective that is heard to its last line marks it done and opens
## the next; otherwise the talk without a key is said.
##   npc_world(spot_p)  -> a spot's point in the world (through the host's monastery case, else as written)
##   talk_lines_for(n)  -> [talk, lines] the NPC record `n` says now
##   finish_talk(n, t)  -> true when talk `t` moved the objectives on
##   talk_nearest(at)   -> true when E at `at` opened a talk with one of them
## Traveling Phil (krator/kphil.gd, behind its switch): where the host gives towns and highways (game_towns(),
## game_highways()), his record runs here each frame and is saved with the game; his figure is drawn while he is in a
## town or walking out of one, and he talks by his mood (data/game/phil.json).

const KGame := preload("res://krator/kgame.gd")
const KOrigins := preload("res://krator/korigins.gd")
const Member := preload("res://krator/party/kparty_member.gd")
const KratorNpcTalk := preload("res://krator/npc_talk.gd")
const TALK_REACH := 3.5
const KPhil := preload("res://krator/kphil.gd")
const KProgress := preload("res://krator/kprogress.gd")
const KProgressPanel := preload("res://krator/kprogress_panel.gd")
const KDojo := preload("res://krator/kdojo.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const PHIL_FILE := "res://data/game/phil.json"
const BG := Color(0.088, 0.076, 0.056, 0.95)
const EDGE := Color(0.86, 0.66, 0.28, 0.95)
const INK := Color(0.95, 0.91, 0.83)
const BRASS := Color(0.92, 0.80, 0.50)

var host: Node = null
var rec: Dictionary = {}
var member: Node3D = null
var intro: PanelContainer = null
var obj_lbl: Label = null
var talk: CanvasLayer = null           # the host's talk window, or one of the session's own
var people: Array = []                 # [{rec, member, entry, talk}] the origin's people standing in the place
var _people_root: Node3D = null
var _hearing: Dictionary = {}          # the person whose talk is open
var phil: RefCounted = null            # KPhil, where the host has towns and the switch is on
var phil_spec: Dictionary = {}
var phil_member: Node3D = null
var phil_entry: Dictionary = {}
var phil_rows: Array = []
var phil_roads: Array = []
var day_fn: Callable = Callable()      # the game day (a test's clock); else the host's sky
var progress: RefCounted = null        # the character's growth (krator/kprogress.gd): kept in the save
var progress_panel: PanelContainer = null
var dojo: CanvasLayer = null           # the place's dojo, where it has one (krator/kdojo.gd: Longsong's drill hall)
var _last_feet := Vector3(INF, INF, INF)


func setup(p_host: Node, p_rec: Dictionary) -> bool:
	host = p_host
	rec = p_rec
	layer = 12
	name = "GameSession"
	KOrigins.ensure_items()
	host.call("_make_party", "", rec.get("preset", {}) as Dictionary)
	var party: Node = host.get("party")
	if party == null or (party.get("members") as Array).is_empty():
		return false
	member = (party.get("members") as Array)[0]
	# from her own eyes, her body not drawn: Esper's eye is feet + 1.62 m, inside her head (the first shots looked out
	# through her lips and lids); KParty.set_first_person hides the figure of the one walked by hand
	# (a host that shows her from outside, `third_person`, keeps her drawn: xanadu/xa_party_mode.gd)
	if host.get("third_person") != true:
		party.set("own_body", false)
		party.call("set_first_person", true)
	var inv: RefCounted = member.get("inv")
	var saved: Dictionary = rec.get("inventory", {}) if rec.get("inventory") is Dictionary else {}
	if saved.is_empty():
		KOrigins.fill_inventory(inv, str(rec.get("origin", "")))
	else:
		inv.call("from_dict", saved)
	var meta: Dictionary = rec.get("meta", {}) if rec.get("meta") is Dictionary else {}
	for k: Variant in meta:
		member.set_meta(str(k), meta[k])
	member.set_meta("origin", str(rec.get("origin", "")))
	# her growth: made from her preset's skills the first time, the save's after; on her for the fight, the carry, the pace
	progress = KProgress.of(member)
	if rec.get("progress") is Dictionary:
		progress.call("from_dict", rec["progress"])
	progress.call("apply", member)
	progress.connect("levelled", _on_levelled)
	progress_panel = KProgressPanel.new()
	progress_panel.name = "ProgressPanel"
	add_child(progress_panel)
	_build_objective()
	_place_people()
	_start_phil()
	_start_dojo()
	if not bool(rec.get("intro_seen", false)):
		_build_intro()
	return true


## the origin's people at their spots, each a figure on the ground with an entry in the talk window
func _place_people() -> void:
	var o := KOrigins.get_origin(str(rec.get("origin", "")))
	var recs: Array = o.get("npcs", []) if o.get("npcs") is Array else []
	if recs.is_empty():
		return
	_ensure_talk()
	for n_v: Variant in recs:
		var n: Dictionary = n_v
		var sp: Dictionary = n.get("spot", {})
		var at := Vector3.ZERO
		var yw := 0.0
		if host.has_method("spot_world"):
			# (a world with several towns finds the spot's own)
			var w: Array = host.call("spot_world", sp)
			if w.is_empty():
				continue
			at = w[0]
			yw = atan2((w[1] as Vector3).x - at.x, (w[1] as Vector3).z - at.z)
		elif sp.get("monastery") is Array:
			at = npc_world(sp["monastery"])
			if sp.get("face") is Array:
				var f := npc_world(sp["face"])
				yw = atan2(f.x - at.x, f.z - at.z)
		else:
			continue
		var m := _figure(n.get("preset", {}) as Dictionary, at, yw)
		var e := {"id": "origin_" + str(n.get("id", "")), "actor": m, "fig": m.get("fig"), "talk_name": str(n.get("name", "")),
			"talk_role": str(n.get("role", "")), "priority": true, "yaw": yw, "talk_lines": []}
		var pp := {"rec": n, "member": m, "entry": e, "talk": {}}
		_refresh_lines(pp)
		people.append(pp)
		(talk.get("extra_npcs") as Array).append(e)


## the talk window the game's people are in: the host's, else one of the session's own
func _ensure_talk() -> void:
	if talk != null:
		return
	talk = host.get("talk") if host.get("talk") is CanvasLayer else null
	if _people_root == null:
		_people_root = Node3D.new()
		_people_root.name = "GamePeople"
		host.add_child(_people_root)
	if talk == null:
		talk = KratorNpcTalk.new()
		talk.name = "GameTalk"
		add_child(talk)
		talk.call("setup", _people_root, host.get("cam"), null)
	talk.set("player_speaker", member)
	talk.connect("closed", _on_talk_closed)


## a talk with one of the origin's people closed: heard to its last line, it moves the objectives on
func _on_talk_closed(e: Dictionary, heard_to_end: bool) -> void:
	if _hearing.is_empty() or e != (_hearing["entry"] as Dictionary):
		return
	if heard_to_end:
		finish_talk(_hearing["rec"], _hearing["talk"])
	_hearing = {}


## a figure of the game's own standing on the host's ground (a KParty member no party steps: the session does)
func _figure(preset: Dictionary, at: Vector3, yw: float) -> Node3D:
	var m: Node3D = Member.new()
	_people_root.add_child(m)
	m.call("setup", preset, Callable(host, "height_at") if host.has_method("height_at") else Callable())
	m.call("place", at, yw)
	return m


## a floating origin moved (xanadu/xa_party_mode.gd): the game's people, its dojo and Phil's record go with the world
func shift(d: Vector3) -> void:
	for r_v: Variant in [_people_root, dojo.get("root") if dojo != null else null]:
		var r := r_v as Node3D
		if r == null:
			continue
		for c: Node in r.get_children():
			if c is Node3D:
				(c as Node3D).position += d
				if c.get("path") is Array:
					var p: Array = c.get("path")
					for i in range(p.size()):
						p[i] = (p[i] as Vector3) + d
	if _last_feet.x != INF:
		_last_feet += d
	if phil != null:
		var d2 := Vector2(d.x, d.z)
		phil_rows = host.call("game_towns")
		if (phil.get("pos") as Vector2) != Vector2.INF:
			phil.set("pos", (phil.get("pos") as Vector2) + d2)
		var rt: Array = phil.get("route")
		for i2 in range(rt.size()):
			rt[i2] = (rt[i2] as Vector2) + d2


## the dojo begun once its monastery is up (a world that streams it in)
func start_dojo() -> void:
	if dojo == null:
		_start_dojo()


## the place's dojo (Longsong's: the White Palace's drill hall), where the host has the monastery it stands in
func _start_dojo() -> void:
	var mo: Variant = host.get("monastery")
	if mo == null or not bool(KGamePace.read("growth.dojo", {"on": true}).get("on", true)) or KDojo.data(str(rec.get("location", {}).get("station", "longsong"))).is_empty():
		return
	dojo = KDojo.new()
	add_child(dojo)
	if not bool(dojo.call("setup", host, member, mo, str(rec.get("location", {}).get("station", "longsong")))):
		dojo.queue_free()
		dojo = null


func _on_levelled(lv: int) -> void:
	var ph: Node = host.get("party_hud")
	if ph == null:
		return
	var fp := int(progress.call("feat_points"))
	ph.call("say", "Level %d%s" % [lv, (": a feat to choose (K)" if fp > 0 else "")])


## the road's teaching: the metres she moved this frame (a jump of more than 6 m is a placing, not a walk)
func _step_progress(dt: float) -> void:
	if progress == null or member == null:
		return
	var f: Vector3 = member.call("feet")
	if _last_feet.x != INF:
		var d := Vector2(f.x - _last_feet.x, f.z - _last_feet.z).length()
		if d > 0.0 and d < 6.0:
			var inv: RefCounted = member.get("inv")
			var cap := float(inv.call("cap_kg")) if inv != null else 0.0
			var ratio := float(inv.call("load_kg")) / cap if cap > 0.0 else 0.0
			var before := float(progress.get("total"))
			progress.call("travel", d, d / maxf(dt, 1e-3) > 3.2, bool(member.get("sneaking")), ratio)
			if float(progress.get("total")) > before:
				progress.call("apply", member)
	_last_feet = f


## the game day: the test's clock, else the host's sky (its day and hour), else 0
func game_day() -> float:
	if day_fn.is_valid():
		return float(day_fn.call())
	var sky: Variant = host.get("sky")
	if sky is Object:
		return float((sky as Object).get("day")) + float((sky as Object).get("hour")) / 24.0
	return 0.0


func _xz(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## Phil's record (the save's, else a new one in the town nearest the player) and his figure, where the host has towns
func _start_phil() -> void:
	if not KPhil.enabled() or not host.has_method("game_towns") or member == null:
		return
	phil_rows = host.call("game_towns")
	phil_roads = host.call("game_highways") if host.has_method("game_highways") else []
	if phil_rows.is_empty():
		return
	if FileAccess.file_exists(PHIL_FILE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PHIL_FILE))
		phil_spec = d if d is Dictionary else {}
	phil = KPhil.new()
	if rec.get("phil") is Dictionary and not (rec["phil"] as Dictionary).is_empty():
		phil.call("from_dict", rec["phil"])
	elif not bool(phil.call("start", phil_rows, _xz(member.call("feet")), game_day(), "phil:" + str(rec.get("slot", "")))):
		phil = null
		return
	_ensure_talk()
	phil_member = _figure(phil_spec.get("preset", {"id": "npc_phil", "name": "Phil"}) as Dictionary, Vector3.ZERO, 0.0)
	phil_entry = {"id": "game_phil", "actor": phil_member, "fig": phil_member.get("fig"), "talk_name": str(phil_spec.get("name", "Phil")),
		"talk_role": str(phil_spec.get("role", "")), "priority": true, "yaw": 0.0, "talk_lines": []}
	(talk.get("extra_npcs") as Array).append(phil_entry)
	_seat_phil()


## his figure where his record has him: at his town's spot (phil.json), near its pin where it has none; hidden while away
func _seat_phil() -> void:
	if phil == null or phil_member == null:
		return
	var on := bool(phil.call("present"))
	phil_member.visible = on
	if not on:
		return
	if str(phil.get("state")) == "leaving":
		var at: Vector2 = phil.get("pos")
		phil_member.call("place", Vector3(at.x, 0.0, at.y))
		_walk_phil()
		return
	var sp: Dictionary = (phil_spec.get("spots", {}) as Dictionary).get(str(phil.get("town")), {})
	var at3: Vector3
	var yw := 0.0
	if sp.get("monastery") is Array and host.get("monastery") is Object:
		at3 = npc_world(sp["monastery"])
		if sp.get("face") is Array:
			var f := npc_world(sp["face"])
			yw = atan2(f.x - at3.x, f.z - at3.z)
	else:
		var pin: Vector2 = phil.get("pos")
		at3 = Vector3(pin.x + 4.0, 0.0, pin.y + 6.0)
	phil_member.call("place", at3, yw)
	phil.set("pos", _xz(at3))
	phil_entry["yaw"] = yw


func _walk_phil() -> void:
	var pts: Array = []
	for q_v: Variant in (phil.get("route") as Array):
		pts.append(Vector3((q_v as Vector2).x, 0.0, (q_v as Vector2).y))
	if not pts.is_empty():
		phil_member.call("go_to", pts)
		phil_member.set("_run", false)        # (he strolls: a member runs any route past movement.run_over)
		phil_member.set("activity", "Walking")


func _step_phil(dt: float) -> void:
	if phil == null or member == null:
		return
	var walked := Vector2.INF
	if str(phil.get("state")) == "leaving" and phil_member.visible:
		walked = _xz(phil_member.position)
	var ev := str(phil.call("tick", phil_rows, phil_roads, _xz(member.call("feet")), game_day(), dt, walked))
	if ev == "set_off" or ev == "spawned":
		_seat_phil()
	elif ev == "despawned":
		if bool(phil_entry.get("talking", false)) and talk != null:
			talk.call("close_talk")
		phil_member.call("stop")
		phil_member.visible = false
	if phil_member.visible:
		var lines: Array = ((phil_spec.get("talks", {}) as Dictionary).get(str(phil.call("mood", game_day())), []) as Array)
		if not bool(phil_entry.get("talking", false)):
			phil_entry["talk_lines"] = lines.duplicate()
		if bool(phil_entry.get("talking", false)) and phil_entry.has("talk_face_yaw") and str(phil.get("state")) != "leaving":
			phil_member.set("yaw", lerp_angle(float(phil_member.get("yaw")), float(phil_entry["talk_face_yaw"]), clampf(dt * 6.0, 0.0, 1.0)))
		if str(phil.get("state")) == "leaving" or _by(phil_member):
			phil_member.call("step", dt)


## a spot's point (the monastery case's page frame where the host has the case; as written where it has none)
func npc_world(a: Array) -> Vector3:
	var v := Vector3(float(a[0]), float(a[1]), float(a[2]))
	var cs: Variant = host.get("monastery")
	if cs is Object and (cs as Object).has_method("to_world"):
		return (cs as Object).call("to_world", v)
	return v


func _open_ids() -> Array:
	var out := []
	for o_v: Variant in (rec.get("objectives", []) as Array):
		if not bool((o_v as Dictionary).get("done", false)):
			out.append(str((o_v as Dictionary).get("id", "")))
	return out


## what NPC record `n` says now: the first talk keyed to an open objective, else the first with no key
func talk_lines_for(n: Dictionary) -> Array:
	var open := _open_ids()
	var plain: Dictionary = {}
	for t_v: Variant in (n.get("talks", []) as Array):
		var t: Dictionary = t_v
		var key := str(t.get("objective", ""))
		if key != "" and open.has(key):
			return [t, t.get("lines", [])]
		if key == "" and plain.is_empty():
			plain = t
	return [plain, plain.get("lines", [])]


func _refresh_lines(pp: Dictionary) -> void:
	var tl := talk_lines_for(pp["rec"])
	pp["talk"] = tl[0]
	(pp["entry"] as Dictionary)["talk_lines"] = (tl[1] as Array).duplicate()


## a talk heard to its last line: its objective done, the next opened, the corner redrawn and the game saved
func finish_talk(_n: Dictionary, t: Dictionary) -> bool:
	var done_id := str(t.get("done", ""))
	if done_id == "" or not _open_ids().has(done_id):
		return false
	var objs: Array = rec.get("objectives", [])
	for o_v: Variant in objs:
		if str((o_v as Dictionary).get("id", "")) == done_id:
			(o_v as Dictionary)["done"] = true
	var nx: Dictionary = t.get("next", {}) if t.get("next") is Dictionary else {}
	if not nx.is_empty():
		objs.append({"id": str(nx.get("id", "")), "text": str(nx.get("text", "")), "done": false})
	rec["objectives"] = objs
	if obj_lbl != null:
		obj_lbl.text = objectives_text()
	for p_v: Variant in people:
		_refresh_lines(p_v)
	var ph: Node = host.get("party_hud")
	if ph != null and nx.has("text"):
		ph.call("say", "New objective: " + str(nx["text"]))
	save()
	return true


## E near one of the origin's people talks (before the host's own E: a monastery door, a hero)
func talk_nearest(at: Vector3) -> bool:
	if talk == null or (people.is_empty() and phil_entry.is_empty()) or bool(talk.call("is_open")):
		return false
	var near: Dictionary = talk.call("find_nearest_talkable", at, TALK_REACH)
	if near.is_empty():
		return false
	if not phil_entry.is_empty() and str(near.get("id", "")) == str(phil_entry.get("id", "")):
		return bool(talk.call("talk_to_id", str(near.get("id", "")), at))
	for p_v: Variant in people:
		if str(((p_v as Dictionary)["entry"] as Dictionary).get("id", "")) == str(near.get("id", "")):
			_refresh_lines(p_v)
			if bool(talk.call("talk_to_id", str(near.get("id", "")), at)):
				_hearing = p_v
				return true
	return false


func _process(dt: float) -> void:
	_step_phil(dt)
	_step_progress(dt)
	for p_v: Variant in people:
		var pp: Dictionary = p_v
		var m: Node3D = pp["member"]
		var e: Dictionary = pp["entry"]
		if bool(e.get("talking", false)) and e.has("talk_face_yaw"):
			m.set("yaw", lerp_angle(float(m.get("yaw")), float(e["talk_face_yaw"]), clampf(dt * 6.0, 0.0, 1.0)))
		if _by(m) or not (m.get("path") as Array).is_empty():
			m.call("step", dt)


## near enough to be seen moving: one who only stands there is not posed for no one
const SEEN_M := 80.0

func _by(m: Node3D) -> bool:
	if member != null and member.position.distance_to(m.position) < SEEN_M:
		return true
	var vc := get_viewport().get_camera_3d() if is_inside_tree() else null
	return vc == null or vc.global_position.distance_to(m.global_position) < SEEN_M


func objectives_text() -> String:
	var out: Array[String] = []
	for o_v: Variant in (rec.get("objectives", []) as Array):
		var o: Dictionary = o_v
		if not bool(o.get("done", false)):
			out.append("◆  " + str(o.get("text", "")))
	return "\n".join(out)


func _sb(px := 16, py := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = BG
	s.border_color = EDGE
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	return s


func _lbl(t: String, size: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _build_objective() -> void:
	var p := PanelContainer.new()
	p.name = "Objective"
	p.add_theme_stylebox_override("panel", _sb(12, 8))
	p.anchor_left = 0.5          # (top, right of centre: clear of a host's left bar and its telemetry on the right)
	p.anchor_right = 0.5
	p.offset_left = 44.0
	p.offset_right = 396.0
	p.offset_top = 12.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	var o := KOrigins.get_origin(str(rec.get("origin", "")))
	v.add_child(_lbl("%s  ·  %s" % [str(rec.get("name", "")), str(o.get("name", ""))], 13, BRASS))
	obj_lbl = _lbl(objectives_text(), 15, INK, true)
	v.add_child(obj_lbl)
	v.add_child(_lbl("F5 saves the game", 11, Color(0.72, 0.65, 0.52)))


func _build_intro() -> void:
	intro = PanelContainer.new()
	intro.name = "Intro"
	intro.add_theme_stylebox_override("panel", _sb(26, 20))
	intro.anchor_left = 0.5
	intro.anchor_right = 0.5
	intro.anchor_top = 0.5
	intro.anchor_bottom = 0.5
	intro.offset_left = -360.0
	intro.offset_right = 360.0
	intro.offset_top = -130.0
	intro.offset_bottom = 130.0
	add_child(intro)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	intro.add_child(v)
	var o := KOrigins.get_origin(str(rec.get("origin", "")))
	v.add_child(_lbl(str(o.get("name", "")).to_upper(), 20, BRASS))
	var tx := _lbl(str(rec.get("intro", o.get("text", ""))), 16, INK, true)
	v.add_child(tx)
	v.add_child(_lbl(objectives_text(), 15, Color(1.0, 0.88, 0.44), true))
	var b := Button.new()
	b.text = "Begin"
	b.custom_minimum_size = Vector2(160.0, 38.0)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(close_intro)
	v.add_child(b)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_intro() -> void:
	if intro != null:
		intro.queue_free()
		intro = null
	rec["intro_seen"] = true
	save()


func save() -> bool:
	if member == null or not is_instance_valid(member):
		return false
	rec["inventory"] = (member.get("inv") as RefCounted).call("to_dict")
	var meta: Dictionary = rec.get("meta", {}) if rec.get("meta") is Dictionary else {}
	if member.has_meta("skin_draughts"):
		meta["skin_draughts"] = int(member.get_meta("skin_draughts"))
	rec["meta"] = meta
	if phil != null:
		rec["phil"] = phil.call("to_dict")
	if progress != null:
		rec["progress"] = progress.call("to_dict")
	var feet: Vector3 = member.call("feet")
	var loc: Dictionary = rec.get("location", {})
	loc["pos"] = [snappedf(feet.x, 0.01), snappedf(feet.y, 0.01), snappedf(feet.z, 0.01)]
	loc["yaw"] = snappedf(float(host.get("yaw")), 0.001)
	rec["location"] = loc
	if host.has_method("game_save"):
		host.call("game_save", rec)          # (a floating frame: its own metres)
	var sky: Variant = host.get("sky")
	if sky != null:
		rec["hour"] = float(sky.get("hour"))
		rec["day"] = float(sky.get("day"))
	var ok := KGame.write(rec)
	KGame.current = rec
	var ph: Node = host.get("party_hud")
	if ph != null:
		ph.call("say", "Game saved" if ok else "The game could not be saved")
	return ok


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F5:
			save()
			get_viewport().set_input_as_handled()
		elif intro != null and k in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			close_intro()
			get_viewport().set_input_as_handled()
		elif k == KEY_E and intro == null and member != null and host.get("walk_mode") != false and _interact_furniture_e():
			get_viewport().set_input_as_handled()
		elif k == KEY_E and intro == null and member != null and host.get("walk_mode") != false and dojo != null and bool(dojo.call("interact", member.call("feet"))):
			get_viewport().set_input_as_handled()
		elif k == KEY_E and intro == null and member != null and host.get("walk_mode") != false and talk_nearest(member.call("feet")):
			get_viewport().set_input_as_handled()
		elif k == KEY_K and intro == null and progress_panel != null:
			if progress_panel.visible:
				progress_panel.visible = false
			else:
				progress_panel.call("show_for", member)
			get_viewport().set_input_as_handled()


func _interact_furniture_e() -> bool:
	if host == null or member == null:
		return false
	var fc: Variant = host.get("furniture_compartments")
	if fc == null or not (fc is Object):
		return false
	var feet: Vector3 = member.call("feet")
	var cam_v: Variant = host.get("camera")
	var ro := Vector3.ZERO
	var rd := Vector3.ZERO
	if cam_v is Camera3D:
		var c3 := cam_v as Camera3D
		ro = c3.global_position
		rd = -c3.global_transform.basis.z
	var res: Dictionary = fc.call("interact_e", feet, member, ro, rd)
	if not bool(res.get("handled", false)):
		return false
	var ph: Node = host.get("party_hud")
	if ph != null:
		if bool(res.get("opened", false)):
			ph.call("open_store", res["comp"], member)
		else:
			ph.call("close_store")
	return true
