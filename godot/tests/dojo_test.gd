extends SceneTree
## The dojo (krator/kdojo.gd; data/game/dojo.json: Longsong's, the White Palace's drill hall) on a stand-in host whose
## monastery frame is the page's own, headless:
##   <godot> --headless --path godot --script res://tests/dojo_test.gd
## The record: every station in the gym, inside the drill hall, none on another or on the floor, the door and the archery
## line clear; the floor and the signs drawn (the Order's tablet, no English); the bout's rule; the contest run (winner
## stays on, the loser to the back, the skills used grow); the player joins the line, is stood on the floor at her turn,
## her choice taken, a yield ends it and gives her back her feet; E at a station trains, E again stops; the road's
## teaching (KProgress.travel). PASS or FAIL per check; any FAIL exits 1.

const KDojo := preload("res://krator/kdojo.gd")
const KTraining := preload("res://krator/ktraining.gd")
const KProgress := preload("res://krator/kprogress.gd")
const KParty := preload("res://krator/party/kparty.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const ROOM := [-79.2, 21.8, -42.8, 29.2]          # wp.k0.drill: x0, z0, x1, z1 (interiors.json)
const DRUM := Vector2(-46.6, 25.0)                 # the Lower Gate's west drum, inside the hall's east end
const DRUM_R := 3.6

var fails := 0
var passes := 0
var f := 0
var host: Host = null
var dj: CanvasLayer = null


class Frame extends RefCounted:
	func to_world(p: Vector3) -> Vector3:
		return p

	func to_page(p: Vector3) -> Vector3:
		return p


class Host extends Node3D:
	var party: Node3D = null
	var party_hud: Node = null
	var yaw := 0.0

	func height_at(_x: float, _z: float) -> float:
		return 40.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	host = Host.new()
	root.add_child(host)
	host.party = KParty.new()
	host.party.set("ground_y", Callable(host, "height_at"))
	host.party.set_meta("stepped_by_host", true)
	host.add_child(host.party)
	var pre: Dictionary = {}
	for p_v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		if str((p_v as Dictionary).get("id", "")) == "pc_kira":
			pre = (p_v as Dictionary).duplicate(true)
	pre["stats"] = {"martial_arts": 30, "melee_def": 30, "dodge": 34, "toughness": 32, "dexterity": 36, "strength": 38, "athletics": 40, "stealth": 30}
	var me: Node3D = host.party.call("add_member", pre, Vector3(-57.0, 40.0, 31.6), 0.0)
	me.set("manual", true)


func steps(seconds: float) -> void:
	for i in range(int(ceil(seconds / 0.05))):
		host.party.call("step", 0.05, Vector3.ZERO)
		dj.call("_process", 0.05)


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	_checks()
	print("dojo_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a station's footprint on the page (x0, z0, x1, z1), turned by its yaw (quarter turns)
func _rect(n: Node3D) -> Array:
	var h: Vector3 = n.get_meta("half", Vector3(0.5, 0.5, 0.5))
	var turned := absf(sin(n.rotation.y)) > 0.7
	var hx := h.z if turned else h.x
	var hz := h.x if turned else h.z
	return [n.position.x - hx, n.position.z - hz, n.position.x + hx, n.position.z + hz]


func _overlap(a: Array, b: Array) -> bool:
	return a[0] < b[2] - 0.02 and b[0] < a[2] - 0.02 and a[1] < b[3] - 0.02 and b[1] < a[3] - 0.02


func _checks() -> void:
	var me: Node3D = (host.party.get("members") as Array)[0]
	dj = KDojo.new()
	host.add_child(dj)
	ok("the dojo set up in Longsong's drill hall", bool(dj.call("setup", host, me, Frame.new(), "longsong")))
	var tr: Node = dj.get("training")
	# the gym: a station for every skill, inside the hall, none on another, on the floor or in the door
	var things: Dictionary = tr.get("things")
	var skills: Array = []
	var rects := {}
	for id: String in things:
		skills.append(str(KTraining.station(str(things[id]["station"]))["skill"]))
		rects[str(things[id]["station"])] = _rect(things[id]["node"])
	var missing: Array = []
	for k: String in KProgress.SKILLS:
		if not skills.has(k) and not KProgress.NO_STATION.has(k):
			missing.append(k)
	ok("the gym has a station for every skill but those use alone teaches", missing.is_empty(), ", ".join(missing))
	# NEG: medicine is not a gym skill (the owner, 2026-12-13)
	ok("NEG: the gym teaches no medicine", not skills.has("medicine"), ", ".join(skills))
	var out: Array = []
	var on_floor: Array = []
	var clash: Array = []
	var mat: Dictionary = (dj.get("D") as Dictionary)["mat"]
	var mc: Array = mat["centre"]
	var ms: Array = mat["size"]
	var mat_r := [float(mc[0]) - float(ms[0]) * 0.5, float(mc[2]) - float(ms[1]) * 0.5, float(mc[0]) + float(ms[0]) * 0.5, float(mc[2]) + float(ms[1]) * 0.5]
	var door_r := [-58.2, 27.6, -55.8, 29.2]   # the door into the School's west corridor (x -57, 2 m)
	var keys := rects.keys()
	for i: int in keys.size():
		var r: Array = rects[keys[i]]
		if r[0] < ROOM[0] + 0.1 or r[2] > ROOM[2] - 0.1 or r[1] < ROOM[1] + 0.1 or r[3] > ROOM[3] - 0.1:
			out.append(keys[i])
		if _overlap(r, mat_r) or _overlap(r, door_r):
			on_floor.append(keys[i])
		for j: int in range(i + 1, keys.size()):
			if _overlap(r, rects[keys[j]]):
				clash.append("%s/%s" % [keys[i], keys[j]])
	ok("every station inside the hall", out.is_empty(), ", ".join(out))
	ok("none on the floor or in the doorway", on_floor.is_empty(), ", ".join(on_floor))
	ok("no station on another", clash.is_empty(), ", ".join(clash))
	var mat_in: bool = mat_r[0] > ROOM[0] and mat_r[2] < ROOM[2] and mat_r[1] > ROOM[1] and mat_r[3] < ROOM[3]
	ok("the floor inside the hall", mat_in)
	var stands_ok := true
	for id: String in things:
		var sw: Array = tr.call("stand_of", id)
		var p: Vector3 = sw[0]
		stands_ok = stands_ok and p.x > ROOM[0] + 0.3 and p.x < ROOM[2] - 0.3 and p.z > ROOM[1] + 0.3 and p.z < ROOM[3] - 0.3
	ok("every stand inside the hall", stands_ok)
	# the Lower Gate's west drum stands inside the hall's east end (64-ls-monastery.js: x -30 + -(20 - 3.4), R 3.6)
	var in_drum: Array = []
	for k_v: Variant in keys:
		var r: Array = rects[k_v]
		var cx := clampf(DRUM.x, r[0], r[2])
		var cz := clampf(DRUM.y, r[1], r[3])
		if Vector2(cx, cz).distance_to(DRUM) < DRUM_R + 0.2:
			in_drum.append(str(k_v))
	for id: String in things:
		var sp: Vector3 = (tr.call("stand_of", id) as Array)[0]
		if Vector2(sp.x, sp.z).distance_to(DRUM) < DRUM_R + 0.4:
			in_drum.append("stand of " + str(things[id]["station"]))
	ok("none in the gate's drum, nor any stand", in_drum.is_empty(), ", ".join(in_drum))
	var fake_r := [-47.0, 24.5, -46.0, 25.5]
	ok("NEG: a piece set in the drum is caught", Vector2(clampf(DRUM.x, fake_r[0], fake_r[2]), clampf(DRUM.y, fake_r[1], fake_r[3])).distance_to(DRUM) < DRUM_R)
	# the archery line: from the mark to the butt, through no station
	var aid := ""
	for id: String in things:
		if str(things[id]["station"]) == "archery_butt":
			aid = id
	var mark: Vector3 = (tr.call("stand_of", aid) as Array)[0]
	var butt: Vector3 = (things[aid]["node"] as Node3D).position
	var in_line: Array = []
	for k_v: Variant in keys:
		if str(k_v) == "archery_butt":
			continue
		var r: Array = rects[k_v]
		for s: int in 21:
			var q := mark.lerp(butt, float(s) / 20.0)
			if q.x > r[0] and q.x < r[2] and q.z > r[1] and q.z < r[3]:
				in_line.append(str(k_v))
				break
	ok("the archery line clear", in_line.is_empty(), ", ".join(in_line))
	# the floor and the signs, and no English in the world
	var root3: Node3D = dj.get("root")
	ok("the sparring floor drawn", root3.get_node_or_null("SparringFloor") != null)
	var signs := root3.find_children("Sign*", "Node3D", false, false)
	var tex_ok := signs.size() == 2
	for s_v: Variant in signs:
		var q := (s_v as Node3D).find_children("*", "MeshInstance3D", true, false)
		var has_tab := false
		for mi_v: Variant in q:
			var sm := (mi_v as MeshInstance3D).material_override as StandardMaterial3D
			has_tab = has_tab or (sm != null and sm.albedo_texture != null and sm.normal_texture != null)
		tex_ok = tex_ok and has_tab
	ok("the Order's tablet over the door, outside and in", tex_ok, "%d signs" % signs.size())
	ok("NEG: no English written in the world (no Label3D)", root3.find_children("*", "Label3D", true, false).is_empty())
	var lay := true
	for v in root3.find_children("*", "VisualInstance3D", true, false):
		lay = lay and ((v as VisualInstance3D).layers & 2) != 0
	ok("lit by the room's own light (indoor layer)", lay)
	var lamps: Array = root3.find_children("Lamp*", "Node3D", true, false)
	var warm := lamps.size() >= 3
	for l_v: Variant in lamps:
		for o_v: Variant in (l_v as Node).find_children("*", "OmniLight3D", true, false):
			var o: OmniLight3D = o_v
			warm = warm and (o.light_cull_mask & 2) != 0 and o.light_color.r > o.light_color.b
	ok("warm oil lamps hung in the hall, lighting the indoor layer", warm, "%d lamps" % lamps.size())
	# the rule
	var P: Dictionary = dj.get("B")
	var strong := {"martial_arts": 70.0, "dexterity": 60.0, "melee_def": 60.0, "dodge": 60.0}
	var weak := {"martial_arts": 30.0, "dexterity": 30.0, "melee_def": 30.0, "dodge": 30.0}
	var even := {"martial_arts": 45.0, "dexterity": 45.0, "melee_def": 45.0, "dodge": 45.0}
	ok("rule: the strong strike breaks a weak guard", int(KDojo.resolve("strike", "guard", strong, weak, 0.0, 0.0, P)["pa"]) == 1)
	ok("rule: a guard holds an even strike (its bonus)", str(KDojo.resolve("strike", "guard", even, even, 0.0, 0.0, P)["kind"]) == "held_guard")
	ok("rule: a far quicker evader counters", int(KDojo.resolve("strike", "evade", weak, strong, 0.0, 0.0, P)["pb"]) == 1)
	ok("rule: the same from the other side", int(KDojo.resolve("evade", "strike", strong, weak, 0.0, 0.0, P)["pa"]) == 1)
	ok("rule: the stronger strikes first", int(KDojo.resolve("strike", "strike", strong, weak, 0.0, 0.0, P)["pa"]) == 1)
	ok("NEG rule: nobody striking, nobody scores", int(KDojo.resolve("guard", "evade", strong, weak, 0.0, 0.0, P)["pa"]) + int(KDojo.resolve("guard", "evade", strong, weak, 0.0, 0.0, P)["pb"]) == 0)
	# the contest
	var fighters: Array = dj.get("fighters")
	var ma0 := 0.0
	for fv: Variant in fighters:
		ma0 += float(((fv as Dictionary)["prog"] as RefCounted).call("skill", "martial_arts"))
	var karma: RefCounted = null
	for fv: Variant in fighters:
		if str((fv as Dictionary)["id"]) == "karma":
			karma = (fv as Dictionary)["prog"]
	var k_ma0 := float(karma.call("skill", "martial_arts"))
	steps(80.0)
	var nb := int(dj.get("n_bouts"))
	ok("the contest runs on its own", nb >= 2, "%d bouts" % nb)
	var w := 0
	var l := 0
	for fv: Variant in fighters:
		w += int((fv as Dictionary)["wins"])
		l += int((fv as Dictionary)["losses"])
	ok("every bout a win and a loss", w == l and w >= nb, "%d wins, %d losses, %d bouts" % [w, l, nb])
	var ma1 := 0.0
	for fv: Variant in fighters:
		ma1 += float(((fv as Dictionary)["prog"] as RefCounted).call("skill", "martial_arts"))
	ok("the floor teaches (the fighters' martial arts grows)", ma1 > ma0, "%.2f -> %.2f" % [ma0, ma1])
	ok("NEG: sparring is training: past its cap (50) Brother Karma learns nothing", k_ma0 > 50.0 and float(karma.call("skill", "martial_arts")) == k_ma0, "%.2f" % k_ma0)
	var q: Array = dj.get("queue")
	var champ: Dictionary = fighters[int(q[0])]
	ok("the winner stays on (head of the line, undefeated in her last)", int(champ["wins"]) >= 1)
	# the player
	ok("NEG: no choice taken outside a bout", not bool(dj.call("choose", "guard")))
	var pi := int(dj.call("player_index"))
	dj.call("toggle_join")
	ok("E by the floor joins the line", (dj.get("queue") as Array).has(pi))
	var on_floor_t := -1.0
	for i: int in 2400:
		steps(0.05)
		if bool(dj.call("player_in_bout")) and str((dj.get("bout") as Dictionary).get("phase", "")) == "ex":
			on_floor_t = float(i) * 0.05
			break
	ok("her turn comes: she is stood on the floor", on_floor_t >= 0.0 and not bool(me.get("manual")), "after %.0f s" % on_floor_t)
	var mp: Vector3 = me.call("feet")
	ok("on the floor's mark", absf(mp.z - float(mc[2])) < 0.3 and absf(absf(mp.x - float(mc[0])) - 0.95) < 0.3, str(mp))
	var waited := 0
	while not bool(dj.call("waiting_for_player")) and waited < 200:
		steps(0.05)
		waited += 1
	ok("an exchange waits for her choice", bool(dj.call("waiting_for_player")))
	var prog: RefCounted = KProgress.of(me)
	var tot0 := float(prog.get("total"))
	ok("her choice taken (2: guard)", bool(dj.call("choose", "guard")))
	steps(0.1)
	ok("her choice played: the exchange called", not (dj.get("lines") as Array).is_empty())
	for i: int in 6:
		while bool(dj.call("player_in_bout")) and not bool(dj.call("waiting_for_player")):
			steps(0.05)
		if not bool(dj.call("player_in_bout")):
			break
		dj.call("choose", "strike")
		steps(0.1)
	ok("she grows by it", float(prog.get("total")) > tot0, "%.2f -> %.2f" % [tot0, float(prog.get("total"))])
	if not bool(dj.call("player_in_bout")):
		if not (dj.get("queue") as Array).has(pi):
			dj.call("toggle_join")
		for i: int in 3000:
			steps(0.05)
			if bool(dj.call("player_in_bout")):
				break
	var losses0 := int((fighters[pi] as Dictionary)["losses"])
	ok("E in a bout yields it", str(dj.call("toggle_join")) == "yield" and int((fighters[pi] as Dictionary)["losses"]) == losses0 + 1)
	steps(3.0)
	ok("off the floor she has her feet back", bool(me.get("manual")) and not bool(dj.call("player_in_bout")))
	# E at a station
	var wm := ""
	for id: String in things:
		if str(things[id]["station"]) == "wooden_man":
			wm = id
	var stand: Vector3 = (tr.call("stand_of", wm) as Array)[0]
	(prog.get("skills") as Dictionary)["martial_arts"] = 20.0
	var cand_wm: Dictionary = dj.call("candidate", {"viewer": stand})
	ok("on the interaction contract: the wooden man is a candidate with the prompt E shows (%s)" % str(cand_wm.get("prompt", "")),
		str(cand_wm.get("kind", "")) == "dojo_station" and str(cand_wm.get("prompt", "")).begins_with("Train: ") and (dj.call("candidate", {"viewer": Vector3(0.0, 40.0, 200.0)}) as Dictionary).is_empty())
	ok("E at the wooden man trains", bool(dj.call("interact", stand)) and (tr.get("trainees") as Dictionary).has(me))
	var ma_a := float(prog.call("skill", "martial_arts"))
	steps(10.0)
	ok("martial arts grows at it", float(prog.call("skill", "martial_arts")) > ma_a)
	ok("E again stops", bool(dj.call("interact", stand)) and not (tr.get("trainees") as Dictionary).has(me))
	ok("NEG: E far from the hall does nothing", not bool(dj.call("interact", Vector3(0.0, 40.0, 200.0))))
	(prog.get("skills") as Dictionary)["martial_arts"] = 55.0
	var said: Array = []
	dj.connect("said", func(t: String) -> void: said.append(t))
	dj.call("interact", stand)
	ok("NEG: past what it teaches, E only says so", not (tr.get("trainees") as Dictionary).has(me) and said.any(func(t: Variant) -> bool: return str(t).contains("Nothing more")))
	# the switch: no bout starts
	(dj.get("B") as Dictionary)["on"] = false
	var nb0 := int(dj.get("n_bouts"))
	dj.set("bout", {})
	steps(30.0)
	ok("NEG: dojo.on off, no bout", int(dj.get("n_bouts")) == nb0 and (dj.get("bout") as Dictionary).is_empty())
	# the road's teaching
	var r: RefCounted = KProgress.new()
	r.call("from_preset", {})
	var sk: Dictionary = r.get("skills")
	sk["athletics"] = 30.0
	sk["strength"] = 30.0
	sk["stealth"] = 30.0
	for i: int in 400:
		r.call("travel", 1.0, false, false, 0.2)
	var walk_g := float(sk["athletics"]) - 30.0
	ok("walking teaches athletics", walk_g > 0.0, "%.3f" % walk_g)
	ok("NEG: a light load teaches no strength", float(sk["strength"]) == 30.0)
	sk["athletics"] = 30.0
	for i: int in 400:
		r.call("travel", 1.0, true, false, 0.8)
	ok("running teaches more", float(sk["athletics"]) - 30.0 > walk_g * 1.5, "%.3f" % (float(sk["athletics"]) - 30.0))
	ok("a heavy load teaches strength", float(sk["strength"]) > 30.0)
	for i: int in 60:
		r.call("travel", 1.0, false, true, 0.0)
	ok("sneaking teaches stealth", float(sk["stealth"]) > 30.0)
	KProgress.P["on"] = false
	var t0 := float(r.get("total"))
	for i: int in 200:
		r.call("travel", 1.0, true, true, 0.9)
	KProgress.P["on"] = true
	ok("NEG: progress.on off, the road teaches nothing", float(r.get("total")) == t0)
	var r2: RefCounted = KProgress.new()
	r2.call("from_preset", {})
	r2.call("from_dict", r.call("to_dict"))
	ok("the road's metres kept in the save", absf(float((r2.get("road") as Dictionary)["m"]) - float((r.get("road") as Dictionary)["m"])) < 1e-4)
