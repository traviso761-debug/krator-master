extends CanvasLayer
## THE DOJO (the owner, 2026-12-04: "add a dojo room to Longsong in the main monastery, close to an exterior entrance and
## marked with a sign: we can have a sparring floor with ongoing sparring contest that player can participate in, and a
## nearby gym with the training equipment"). Longsong's is the White Palace's drill hall (the case's room wp.k0.drill),
## whose door opens on the Debate Court's gallery; data/game/dojo.json places everything in the case's page frame.
##   the sign      the Order's door tablet (krator/kscript_plaques.gd order_sign_mat: its sigil and seal-script glyphs, no
##                 English) over the door, outside and in
##   the floor     a straw mat bordered in red felt; the master of the floor at its edge; the monks waiting their turn
##   the contest   winner stays on: the two at the head of the line spar to `to_win` points; the loser goes to the back.
##                 An exchange every `exchange_s`: each fighter strikes, guards or evades; a strike is matched against the
##                 other's strike, guard (+guard_bonus) or evasion (+evade_bonus), each side's skill (KProgress) and a
##                 seeded roll of +-spread; one beaten by more than counter_margin is countered. Nobody is hurt: a touch
##                 is a point. Every exchange is a use of the skills it used (KProgress.use against the other's: the
##                 Kenshi rule, more from the stronger), tapered and capped like a dummy (growth.dojo, the owner's ruling)
##   the player    E by the floor joins the line (E again leaves it, or yields a bout); her turn comes, she is stood on
##                 the floor facing her opponent, and each exchange waits for 1 strike, 2 guard or 3 evade (strike when
##                 the time runs out)
##   the gym       the training stations (krator/ktraining.gd) along the walls: E at one works it, E again or a step
##                 away stops; a lane walks her along it
## Behind `dojo.on` (the bout's numbers `dojo.*` in the registry, these fallbacks): a PROPOSAL (HANDOFF-06.md).
##   var dj := KDojo.new(); host.add_child(dj); dj.setup(host, member, monastery)   (monastery: to_world, to_page)
##   dj.interact(feet) -> bool (E)       dj.choose("strike"|"guard"|"evade")      KDojo.resolve(...) (the rule, pure)

const KTraining := preload("res://krator/ktraining.gd")
const KProgress := preload("res://krator/kprogress.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const Member := preload("res://krator/party/kparty_member.gd")
const Lab := preload("res://character_lab.gd")
const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const DATA := "res://data/game/dojo.json"
const KI := preload("res://krator/interact/kinteract.gd")
const KInput := preload("res://krator/interact/kinput.gd")

const STRIKE := ["cmu_punch_sequence", "cmu_left_punches", "combo", "cmu_punch_r1", "elbow_strike", "knee_strike"]
const GUARD := ["guard_block_1", "cmu_right_blocks", "cmu_left_blocks", "block"]
const EVADE := ["dodge_step", "cmu_duck_under", "dodge_back", "cmu_ducking"]
const STRUCK := ["hit_body", "hit_head", "stagger"]
const BOW := ["bow_formal", "bow_court", "bow"]
const WIN := ["fist_pump", "cheer_hands_up", "cheer_rally"]
const BG := Color(0.088, 0.076, 0.056, 0.92)
const EDGE := Color(0.86, 0.66, 0.28, 0.95)
const INK := Color(0.95, 0.91, 0.83)
const BRASS := Color(0.92, 0.80, 0.50)

signal said(text: String)

var host: Node = null
var mo: Object = null                    # the monastery's frame: to_world(page), to_page(world)
var party: Node3D = null
var member: Node3D = null                # the player's
var D: Dictionary = {}
var B: Dictionary = {}
var root: Node3D = null
var training: Node = null
var floor_w := 0.0                       # the floor's height in the world
var ry := 0.0                            # the page frame's turn in the world
var fighters: Array = []                 # [{id, name, member, prog, wins, losses, player, home}]
var queue: Array = []                    # indices into fighters: the two at its head spar
var bout: Dictionary = {}
var n_bouts := 0
var lines: Array = []                    # the floor's last calls
var master: Node3D = null
var _rest := 1.0
var _choice := ""
var _held_manual := false
var _t := 0.0
var _layered := false
var panel: PanelContainer = null
var table_lbl: Label = null
var log_lbl: Label = null
var prompt_lbl: Label = null
var choose_lbl: Label = null
var train_lbl: Label = null


static func data(key: String) -> Dictionary:
	if not FileAccess.file_exists(DATA):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return (d as Dictionary).get(key, {}) if d is Dictionary else {}


func setup(p_host: Node, p_member: Node3D, p_mo: Object, key: String = "longsong") -> bool:
	D = data(key)
	if D.is_empty() or p_mo == null:
		return false
	host = p_host
	member = p_member
	mo = p_mo
	party = host.get("party")
	B = KGamePace.read("growth.dojo", (D.get("bout", {}) as Dictionary).duplicate())
	layer = 13
	name = "Dojo"
	var o: Vector3 = mo.call("to_world", Vector3.ZERO)
	var dz: Vector3 = (mo.call("to_world", Vector3(0.0, 0.0, 1.0)) as Vector3) - o
	ry = atan2(dz.x, dz.z)
	floor_w = (mo.call("to_world", Vector3(0.0, float(D.get("floor_y", 40.0)), 0.0)) as Vector3).y
	root = Node3D.new()
	root.name = "DojoWorld"
	host.add_child(root)
	# the gym
	training = KTraining.new()
	add_child(training)
	training.call("setup", party, root)
	training.set("hand_moving", func() -> bool:
		return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D))
	training.connect("said", func(t: String) -> void: _say(t))
	for g_v: Variant in (D.get("gym", []) as Array):
		var g: Array = g_v
		training.call("add", str(g[0]), _w(g[1]), ry + float(g[2]), true)
	# the floor, the signs
	_build_floor()
	for sk: String in ["sign", "sign_in"]:
		if D.get(sk) is Dictionary:
			_build_sign(D[sk], "Sign_" + sk)
	# the master of the floor, the monks
	var M: Dictionary = D.get("master", {})
	if not M.is_empty():
		master = _figure(M["preset"], _w(M["spot"]), _yaw_to(M["spot"], M["face"]))
	var bench: Array = D.get("bench", [])
	var i := 0
	for f_v: Variant in (D.get("fighters", []) as Array):
		var f: Dictionary = f_v
		var home: Array = bench[i % bench.size()]
		var m := _figure(f["preset"], _w(home), _yaw_to(home, (D["mat"] as Dictionary)["centre"]))
		fighters.append({"id": str(f["id"]), "name": str(f["name"]), "member": m, "prog": KProgress.of(m), "wins": 0, "losses": 0, "player": false, "home": home})
		queue.append(fighters.size() - 1)
		i += 1
	if member != null:
		fighters.append({"id": "player", "name": str(member.get("who")), "member": member, "prog": KProgress.of(member), "wins": 0, "losses": 0, "player": true, "home": M.get("spot", [0, 0, 0])})
	_build_lamps()
	_layers(root)
	_build_hud()
	return true


## the hall's oil lamps, hung over the gym and the floor: the pieces here are lit as the baked room is (warm), not by the sky
func _build_lamps() -> void:
	var L: Dictionary = D.get("lamps", {})
	var col: Array = L.get("colour", [1.0, 0.75, 0.43])
	var n := 0
	for p_v: Variant in (L.get("at", []) as Array):
		var at := _w(p_v)
		var lamp := Node3D.new()
		lamp.name = "Lamp%d" % n
		n += 1
		lamp.position = at
		root.add_child(lamp)
		KTraining.rod(lamp, "iron", Vector3(0, 0.12, 0), Vector3(0, float(L.get("chain_m", 1.0)), 0), 0.012)
		KTraining.cyl(lamp, "bronze", Vector3.ZERO, 0.16, 0.1, Vector3.ZERO, 0.09)
		var glow := KTraining.ball(lamp, "bronze", Vector3(0, 0.08, 0), 0.05)
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(1.0, 0.8, 0.5)
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.72, 0.38)
		gm.emission_energy_multiplier = float(L.get("flame_k", 0.55))
		glow.material_override = gm
		var ol := OmniLight3D.new()
		ol.light_color = Color(float(col[0]), float(col[1]), float(col[2]))
		ol.light_energy = float(L.get("energy", 1.4))
		ol.omni_range = float(L.get("range_m", 7.0))
		ol.omni_attenuation = 1.2
		ol.shadow_enabled = false
		ol.light_cull_mask = KInteriorsLight.INDOOR_LAYER | 1
		ol.position = Vector3(0, -0.1, 0)
		lamp.add_child(ol)


## a page point in the world
func _w(p: Variant) -> Vector3:
	var a: Array = p
	return mo.call("to_world", Vector3(float(a[0]), float(a[1]), float(a[2])))


func _page(w: Vector3) -> Vector3:
	return mo.call("to_page", w)


func _yaw_to(from: Variant, to: Variant) -> float:
	var a := _w(from)
	var b := _w(to)
	return atan2(b.x - a.x, b.z - a.z)


func _figure(preset: Dictionary, at: Vector3, yw: float) -> Node3D:
	var m: Node3D = Member.new()
	root.add_child(m)
	var fy := floor_w
	m.call("setup", preset, func(_x: float, _z: float) -> float: return fy)
	m.call("place", at, yw)
	var fig: Variant = m.get("fig")
	if fig is KCharFigure:
		Lab._install_combat_clips_on(fig)
	return m


static func _layers(n: Node) -> void:
	for v in n.find_children("*", "VisualInstance3D", true, false):
		(v as VisualInstance3D).layers = 3


func _build_floor() -> void:
	var mat: Dictionary = D["mat"]
	var c := _w(mat["centre"])
	var sz: Array = mat["size"]
	var fl := Node3D.new()
	fl.name = "SparringFloor"
	fl.position = c
	fl.rotation.y = ry
	root.add_child(fl)
	var w := float(sz[0])
	var d := float(sz[1])
	KTraining.box(fl, "straw", Vector3(0, 0.025, 0), Vector3(w - 0.5, 0.05, d - 0.5))
	for e: Array in [[Vector3(0, 0.03, (d - 0.25) * 0.5), Vector3(w, 0.06, 0.25)], [Vector3(0, 0.03, -(d - 0.25) * 0.5), Vector3(w, 0.06, 0.25)],
			[Vector3((w - 0.25) * 0.5, 0.03, 0), Vector3(0.25, 0.06, d - 0.5)], [Vector3(-(w - 0.25) * 0.5, 0.03, 0), Vector3(0.25, 0.06, d - 0.5)]]:
		KTraining.box(fl, "felt_red", e[0], e[1])
	# the two marks the fighters start from
	for sx: float in [-1.0, 1.0]:
		KTraining.box(fl, "canvas_white", Vector3(sx * 0.95, 0.052, 0), Vector3(0.08, 0.006, 0.5))
	fl.set_meta("half", Vector3(w * 0.5, 0.03, d * 0.5))


func _build_sign(S: Dictionary, nm: String) -> void:
	var at := _w(S["at"])
	var sz: Array = S.get("size", [1.6, 0.8])
	var sg := Node3D.new()
	sg.name = nm
	sg.position = at
	sg.rotation.y = ry + float(S.get("yaw", 0.0))
	root.add_child(sg)
	# the tablet in a red lacquered frame, the glyph face on its +z side
	KTraining.box(sg, "red", Vector3(0, 0, -0.03), Vector3(float(sz[0]) + 0.12, float(sz[1]) + 0.12, 0.06))
	var q := QuadMesh.new()
	q.size = Vector2(float(sz[0]), float(sz[1]))
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = Vector3(0, 0, 0.004)
	mi.material_override = KScript.order_sign_mat(str(S.get("title", "")), str(S.get("line", "")))
	sg.add_child(mi)


# ------------------------------------------------------------------------------------------------------------ the contest
## the rule of one exchange (pure): actions "strike" | "guard" | "evade"; sa, sb the fighters' skills; ra, rb their rolls
## (+-spread). -> {pa, pb (points), struck (0 a, 1 b, -1 none), kind}
static func resolve(act_a: String, act_b: String, sa: Dictionary, sb: Dictionary, ra: float, rb: float, P: Dictionary) -> Dictionary:
	if act_a != "strike" and act_b != "strike":
		return {"pa": 0, "pb": 0, "struck": -1, "kind": "circle"}
	if act_a == "strike" and act_b == "strike":
		var va := _atk(sa) + ra
		var vb := _atk(sb) + rb
		if absf(va - vb) < 3.0:
			return {"pa": 0, "pb": 0, "struck": -1, "kind": "clash"}
		return {"pa": 1, "pb": 0, "struck": 1, "kind": "first"} if va > vb else {"pa": 0, "pb": 1, "struck": 0, "kind": "first"}
	var a_strikes := act_a == "strike"
	var s_sk: Dictionary = sa if a_strikes else sb
	var d_sk: Dictionary = sb if a_strikes else sa
	var d_act := act_b if a_strikes else act_a
	var vs := _atk(s_sk) + (ra if a_strikes else rb)
	var vd := ((_guard(d_sk) + float(P.get("guard_bonus", 10.0))) if d_act == "guard" else (_evade(d_sk) + float(P.get("evade_bonus", 5.0)))) + (rb if a_strikes else ra)
	var r := {"pa": 0, "pb": 0, "struck": -1, "kind": ""}
	if vs > vd:
		r["kind"] = "breaks" if d_act == "guard" else "lands"
		r[("pa" if a_strikes else "pb")] = 1
		r["struck"] = 1 if a_strikes else 0
	elif vd - vs > float(P.get("counter_margin", 12.0)):
		r["kind"] = "counter_" + d_act
		r[("pb" if a_strikes else "pa")] = 1
		r["struck"] = 0 if a_strikes else 1
	else:
		r["kind"] = "held_" + d_act
	return r


static func _atk(s: Dictionary) -> float:
	return float(s.get("martial_arts", 40.0)) * 0.8 + float(s.get("dexterity", 40.0)) * 0.2


static func _guard(s: Dictionary) -> float:
	return float(s.get("melee_def", 40.0))


static func _evade(s: Dictionary) -> float:
	return float(s.get("dodge", 40.0)) * 0.8 + float(s.get("dexterity", 40.0)) * 0.2


static func _u(h: int) -> float:
	return float(h & 0xffffff) / 16777216.0


func _skills(f: Dictionary) -> Dictionary:
	return (f["prog"] as RefCounted).call("combat_stats")


## an NPC's choice: mostly strikes, guards as its guard is good, evades as it is quick (seeded by the bout and exchange)
func npc_pick(f: Dictionary, side: int) -> String:
	var s := _skills(f)
	var wg := 0.5 * float(s.get("melee_def", 40.0)) / 45.0
	var we := 0.5 * float(s.get("dodge", 40.0)) / 45.0
	var r := _u(hash([n_bouts, int(bout.get("ex", 0)), side, 7])) * (1.0 + wg + we)
	return "strike" if r < 1.0 else ("guard" if r < 1.0 + wg else "evade")


func in_bout(i: int) -> bool:
	return not bout.is_empty() and (int(bout["a"]) == i or int(bout["b"]) == i)


func player_index() -> int:
	for i: int in fighters.size():
		if bool((fighters[i] as Dictionary)["player"]):
			return i
	return -1


func _spot(side: int) -> Vector3:
	var c: Array = (D["mat"] as Dictionary)["centre"]
	return _w([float(c[0]) + (-0.95 if side == 0 else 0.95), float(c[1]), float(c[2])])


func _start_bout() -> void:
	bout = {"a": int(queue[0]), "b": int(queue[1]), "pts": [0, 0], "ex": 0, "t": 0.0, "phase": "walk"}
	for side: int in 2:
		var f: Dictionary = fighters[int(queue[side])]
		var m: Node3D = f["member"]
		if bool(f["player"]):
			training.call("stop", m)
			_held_manual = bool(m.get("manual"))
			m.set("manual", false)
			m.call("stop")
			m.call("place", _spot(side), 0.0)
		else:
			m.call("go_to", [_spot(side)], {})
	_call("%s and %s step onto the floor." % [(fighters[int(bout["a"])] as Dictionary)["name"], (fighters[int(bout["b"])] as Dictionary)["name"]])


func _face() -> void:
	var ma: Node3D = (fighters[int(bout["a"])] as Dictionary)["member"]
	var mb: Node3D = (fighters[int(bout["b"])] as Dictionary)["member"]
	var pa: Vector3 = ma.call("feet")
	var pb: Vector3 = mb.call("feet")
	for p: Array in [[ma, pb - pa], [mb, pa - pb]]:
		var yw := atan2((p[1] as Vector3).x, (p[1] as Vector3).z)
		(p[0] as Node3D).set("yaw", yw)
		if (p[0] as Node3D) == member and host != null and "yaw" in host:
			host.set("yaw", yw - PI)


func _play(m: Node3D, list: Array, k: int, secs: float) -> void:
	var fig: Variant = m.get("fig")
	if fig == null or (fig as Object).get("player") == null:
		return
	var pl: AnimationPlayer = (fig as Object).get("player")
	for i: int in list.size():
		var c := str(list[(k + i) % list.size()])
		if pl.has_animation(c):
			m.call("play_once", c, secs)
			return


func _step_bout(dt: float) -> void:
	if not bool(B.get("on", true)):
		return
	if bout.is_empty():
		_rest -= dt
		if _rest <= 0.0 and queue.size() >= 2:
			_start_bout()
		return
	bout["t"] = float(bout["t"]) + dt
	var t := float(bout["t"])
	match str(bout["phase"]):
		"walk":
			var there := true
			for side: int in 2:
				there = there and ((fighters[int(bout["a" if side == 0 else "b"])] as Dictionary)["member"].get("path") as Array).is_empty()
			if there or t > 8.0:
				for side: int in 2:
					var m: Node3D = (fighters[int(bout["a" if side == 0 else "b"])] as Dictionary)["member"]
					m.call("stop")
					m.call("place", _spot(side), 0.0)
				_face()
				for side: int in 2:
					_play((fighters[int(bout["a" if side == 0 else "b"])] as Dictionary)["member"], BOW, 0, 1.4)
				bout["phase"] = "bow"
				bout["t"] = 0.0
		"bow":
			if t > 1.4:
				bout["phase"] = "ex"
				bout["t"] = 0.0
		"ex":
			var ex_s := float(B.get("exchange_s", 1.7))
			if t < ex_s:
				return
			if player_in_bout() and _choice == "" and t < ex_s + float(B.get("choose_s", 3.0)):
				return
			exchange()
			bout["t"] = 0.0
		"over":
			if t > 1.8:
				_end_bout()


func player_in_bout() -> bool:
	var pi := player_index()
	return pi >= 0 and in_bout(pi)


func waiting_for_player() -> bool:
	return player_in_bout() and str(bout.get("phase", "")) == "ex" and float(bout["t"]) >= float(B.get("exchange_s", 1.7))


func choose(act: String) -> bool:
	if not player_in_bout() or not (act in ["strike", "guard", "evade"]):
		return false
	_choice = act
	return true


## one exchange: each side's act, the rule, the points, the skills used, the clips, the call
func exchange() -> Dictionary:
	var ia := int(bout["a"])
	var ib := int(bout["b"])
	var fa: Dictionary = fighters[ia]
	var fb: Dictionary = fighters[ib]
	var acts := []
	for side: int in 2:
		var f: Dictionary = fa if side == 0 else fb
		acts.append((_choice if _choice != "" else "strike") if bool(f["player"]) else npc_pick(f, side))
	_choice = ""
	var sa := _skills(fa)
	var sb := _skills(fb)
	var spread := float(B.get("spread", 22.0))
	var ex := int(bout["ex"])
	var ra := (_u(hash([n_bouts, ex, 0, 13])) * 2.0 - 1.0) * spread
	var rb := (_u(hash([n_bouts, ex, 1, 13])) * 2.0 - 1.0) * spread
	var r := resolve(acts[0], acts[1], sa, sb, ra, rb, B)
	var pts: Array = bout["pts"]
	pts[0] = int(pts[0]) + int(r["pa"])
	pts[1] = int(pts[1]) + int(r["pb"])
	# the skills used, each against the other's
	var base := float(B.get("base", 0.000402))
	var cap := float(B.get("cap", 50.0))   # sparring is training (growth.dojo): tapered, none at or past cap
	for side: int in 2:
		var me: Dictionary = fa if side == 0 else fb
		var th: Dictionary = sb if side == 0 else sa
		var th_act := str(acts[1 - side])
		var prog: RefCounted = me["prog"]
		match str(acts[side]):
			"strike":
				var opp := _atk(th) if th_act == "strike" else (_guard(th) if th_act == "guard" else _evade(th))
				prog.call("train", "martial_arts", base, opp, cap)
				prog.call("train", "dexterity", base * 0.3, opp, cap)
			"guard":
				if th_act == "strike":
					prog.call("train", "melee_def", base, _atk(th), cap)
			"evade":
				if th_act == "strike":
					prog.call("train", "dodge", base, _atk(th), cap)
					prog.call("train", "dexterity", base * 0.3, _atk(th), cap)
		if int(r["struck"]) == side:
			prog.call("train", "toughness", base * 0.6, _atk(th), cap)
		prog.call("apply", me["member"])
	# the bodies
	for side: int in 2:
		var m: Node3D = (fa if side == 0 else fb)["member"]
		var act := str(acts[side])
		_play(m, STRIKE if act == "strike" else (GUARD if act == "guard" else EVADE), ex, 1.2)
		if int(r["struck"]) == side:
			_play(m, STRUCK, ex, 0.7)
	_face()
	_call(_said(fa, fb, acts, r) + "  %d – %d" % [int(pts[0]), int(pts[1])])
	bout["ex"] = ex + 1
	var to_win := int(B.get("to_win", 3))
	if int(pts[0]) >= to_win or int(pts[1]) >= to_win:
		var w := ia if int(pts[0]) >= to_win else ib
		var l := ib if w == ia else ia
		_finish(w, l, false)
	return r


func _said(fa: Dictionary, fb: Dictionary, acts: Array, r: Dictionary) -> String:
	var na := str(fa["name"])
	var nb := str(fb["name"])
	var k := str(r["kind"])
	if k == "circle":
		return "%s and %s circle, neither committing." % [na, nb]
	if k == "clash":
		return "%s and %s strike together; neither lands." % [na, nb]
	if k == "first":
		return "%s strikes first." % (na if int(r["pa"]) > 0 else nb)
	var s_name := na if str(acts[0]) == "strike" else nb
	var d_name := nb if s_name == na else na
	match k:
		"breaks": return "%s breaks %s's guard." % [s_name, d_name]
		"lands": return "%s catches %s mid-step." % [s_name, d_name]
		"counter_guard": return "%s turns the strike and counters." % d_name
		"counter_evade": return "%s slips the strike and counters." % d_name
		"held_guard": return "%s blocks %s." % [d_name, s_name]
		"held_evade": return "%s steps out of %s's reach." % [d_name, s_name]
	return ""


func _finish(w: int, l: int, yielded: bool) -> void:
	var fw: Dictionary = fighters[w]
	var fl: Dictionary = fighters[l]
	fw["wins"] = int(fw["wins"]) + 1
	fl["losses"] = int(fl["losses"]) + 1
	_play(fw["member"], WIN, n_bouts, 1.6)
	_call(("%s yields: %s takes the bout." if yielded else "%s is beaten: %s takes the bout and stays on.") % [fl["name"], fw["name"]])
	if bool(fw["player"]) or bool(fl["player"]):
		_say("%s the bout against %s." % ["You win" if bool(fw["player"]) else "You lose", fl["name"] if bool(fw["player"]) else fw["name"]])
	# the winner at the head of the line, the loser at its back
	queue.erase(w)
	queue.erase(l)
	queue.push_front(w)
	queue.append(l)
	bout["phase"] = "over"
	bout["t"] = 0.0


func _end_bout() -> void:
	for i: int in [int(bout["a"]), int(bout["b"])]:
		var f: Dictionary = fighters[i]
		var m: Node3D = f["member"]
		if bool(f["player"]):
			var to: Vector3 = _w((D.get("master", {}) as Dictionary).get("spot", f["home"])) + Vector3(1.2, 0.0, 0.0).rotated(Vector3.UP, ry)
			m.call("place", to, float(m.get("yaw")))
			m.set("manual", _held_manual)
		elif i != int(queue[0]):
			m.call("go_to", [_w(f["home"])], {})
	n_bouts += 1
	bout = {}
	_rest = float(B.get("rest_s", 4.0))


## E by the floor: join the line, leave it, or yield a bout under way
func toggle_join() -> String:
	var pi := player_index()
	if pi < 0:
		return ""
	if in_bout(pi):
		var other := int(bout["b"]) if int(bout["a"]) == pi else int(bout["a"])
		_finish(other, pi, true)
		return "yield"
	if queue.has(pi):
		queue.erase(pi)
		_say("You leave the line.")
		return "leave"
	queue.append(pi)
	var ahead := queue.size() - 2
	_say("You join the line for the floor%s." % (": your turn is next" if ahead <= 0 else " (%d bout%s before your turn)" % [ahead, "" if ahead == 1 else "s"]))
	return "join"


# ------------------------------------------------------------------------------------------------------------ E, the frame
## what E would do where `at` stands: {kind: floor|station, id, text}
func near(at: Vector3) -> Dictionary:
	var p := _page(at)
	var mat: Dictionary = D["mat"]
	var c: Array = mat["centre"]
	var sz: Array = mat["size"]
	if absf(p.x - float(c[0])) < float(sz[0]) * 0.5 + 1.2 and absf(p.z - float(c[2])) < float(sz[1]) * 0.5 + 1.0 and absf(p.y - float(c[1])) < 2.0:
		var pi := player_index()
		var t := "Yield the bout" if in_bout(pi) else ("Leave the line" if queue.has(pi) else "Join the sparring contest")
		return {"kind": "floor", "id": "", "text": t}
	var best := ""
	var bd := 1.4
	for id: String in (training.get("things") as Dictionary):
		var sw: Array = training.call("stand_of", id)
		var d := Vector2((sw[0] as Vector3).x - at.x, (sw[0] as Vector3).z - at.z).length()
		if d < bd and absf((sw[0] as Vector3).y - at.y) < 1.5:
			bd = d
			best = id
	if best != "":
		var st := KTraining.station(str((training.get("things") as Dictionary)[best]["station"]))
		var on := (training.get("trainees") as Dictionary).has(member) and str(((training.get("trainees") as Dictionary)[member] as Dictionary)["id"]) == best
		return {"kind": "station", "id": best, "text": ("Stop: " if on else "Train: ") + str(st["name"])}
	return {}


## the dojo on the interaction contract (krator/interact/kinteract.gd, 2026-12-17): what is near the actor's feet as a
## candidate for a host's KInteract.Picker (the floor first, then the nearest stand, by its distance)
func candidate(c: Dictionary) -> Dictionary:
	var at: Vector3 = c["viewer"]
	var n := near(at)
	if n.is_empty():
		return {}
	var sc := 0.0
	if str(n["kind"]) == "station":
		var sw: Array = training.call("stand_of", str(n["id"]))
		sc = Vector2((sw[0] as Vector3).x - at.x, (sw[0] as Vector3).z - at.z).length()
	return KI.cand("dojo_" + str(n["kind"]), sc, str(n["text"]), "", func(c2: Dictionary) -> bool: return interact(c2["viewer"]), {"dojo": n})


func interact(at: Vector3) -> bool:
	var n := near(at)
	if n.is_empty():
		return false
	if str(n["kind"]) == "floor":
		toggle_join()
		return true
	var id := str(n["id"])
	var tr: Dictionary = training.get("trainees")
	if tr.has(member) and str((tr[member] as Dictionary)["id"]) == id:
		training.call("stop", member)
		return true
	var st := KTraining.station(str((training.get("things") as Dictionary)[id]["station"]))
	var prog: RefCounted = KProgress.of(member)
	if float(prog.call("skill", str(st["skill"]))) >= KTraining.cap_of(st) - 0.001:
		_say("Nothing more to learn at the %s (%s %.0f): only real use teaches the rest." % [str(st["name"]).to_lower(), str(st["skill"]).replace("_", " "), float(prog.call("skill", str(st["skill"])))])
		return true
	var sw: Array = training.call("stand_of", id)
	member.call("stop")
	member.call("place", sw[0], float(sw[1]))
	if host != null and "yaw" in host:
		host.set("yaw", float(sw[1]) - PI)
	training.call("begin", member, id)
	return true


func _say(t: String) -> void:
	said.emit(t)
	var ph: Node = host.get("party_hud") if host != null else null
	if ph != null and ph.has_method("say"):
		ph.call("say", t)


func _call(t: String) -> void:
	lines.append(t)
	while lines.size() > 4:
		lines.pop_front()


## no one by: neither the player's own nor the eye within REST_M of the mat, and the player neither at its things nor in its
## line. Its class rests then where it stands (they are a dozen dressed figures: 40 ms a frame in Longsong's court, 2026-12-29)
const REST_M := 60.0

func _asleep() -> bool:
	var pi := player_index()   # (the player is in `fighters` from the start; in the contest only when in its line or its bout)
	if member == null or not is_instance_valid(member) or queue.has(pi) or in_bout(pi) or (training.get("trainees") as Dictionary).has(member):
		return false
	var c: Array = (D["mat"] as Dictionary)["centre"]
	var at := _w([float(c[0]), float(c[1]), float(c[2])])
	if (member.call("feet") as Vector3).distance_to(at) < REST_M:
		return false
	var vc := get_viewport().get_camera_3d() if is_inside_tree() else null
	return vc == null or vc.global_position.distance_to(at) >= REST_M


func _process(dt: float) -> void:
	_t += dt
	if not _layered and _t > 1.0:
		_layers(root)
		_layered = true
	if _asleep():
		if panel != null:
			panel.visible = false
		return
	training.call("step", dt)
	if master != null:
		master.call("step", dt)
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		if not bool(f["player"]):
			(f["member"] as Node3D).call("step", dt)
	_step_bout(dt)
	_draw_hud()


func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey) or not ev.pressed or ev.echo or not player_in_bout():
		return
	var k := (ev as InputEventKey).keycode
	var act := {KEY_1: "strike", KEY_2: "guard", KEY_3: "evade"}.get(k, "") as String
	if act != "" and choose(act):
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------------------------------------------------ the HUD
func _sb() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG
	sb.border_color = EDGE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _lbl(size: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _build_hud() -> void:
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb())
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -330
	panel.offset_right = -16
	panel.offset_top = 150
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var vb := VBoxContainer.new()
	panel.add_child(vb)
	var title := _lbl(17, BRASS)
	title.text = str(D.get("name", "The dojo"))
	vb.add_child(title)
	table_lbl = _lbl(14, INK)
	vb.add_child(table_lbl)
	log_lbl = _lbl(13, Color(0.82, 0.78, 0.70))
	log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_lbl.custom_minimum_size = Vector2(290, 0)
	vb.add_child(log_lbl)
	train_lbl = _lbl(14, BRASS)
	vb.add_child(train_lbl)
	prompt_lbl = _lbl(18, INK)
	prompt_lbl.anchor_left = 0.5
	prompt_lbl.anchor_right = 0.5
	prompt_lbl.anchor_top = 1.0
	prompt_lbl.anchor_bottom = 1.0
	prompt_lbl.offset_left = -300
	prompt_lbl.offset_right = 300
	prompt_lbl.offset_top = -190
	prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_lbl.add_theme_constant_override("outline_size", 6)
	prompt_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	add_child(prompt_lbl)
	choose_lbl = _lbl(22, BRASS)
	choose_lbl.anchor_left = 0.5
	choose_lbl.anchor_right = 0.5
	choose_lbl.anchor_top = 1.0
	choose_lbl.anchor_bottom = 1.0
	choose_lbl.offset_left = -360
	choose_lbl.offset_right = 360
	choose_lbl.offset_top = -240
	choose_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choose_lbl.add_theme_constant_override("outline_size", 7)
	choose_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	add_child(choose_lbl)


## the floor's standings and calls, while the player is in the hall; the prompt for E; the choice in a bout
func _draw_hud() -> void:
	if panel == null:
		return
	var at: Vector3 = member.call("feet") if member != null else Vector3(INF, INF, INF)
	var p := _page(at) if at.x != INF else Vector3(INF, INF, INF)
	var c: Array = (D["mat"] as Dictionary)["centre"]
	var inside := absf(p.x - float(c[0])) < 20.0 and absf(p.z - float(c[2])) < 6.0 and absf(p.y - float(c[1])) < 3.0
	panel.visible = inside
	prompt_lbl.visible = false
	choose_lbl.visible = false
	if not inside:
		return
	var rows: Array = []
	for qi: int in queue.size():
		var f: Dictionary = fighters[int(queue[qi])]
		var mark := "◆ " if qi == 0 else ("· " if qi == 1 else "   ")
		rows.append("%s%s  %d–%d" % [mark, str(f["name"]), int(f["wins"]), int(f["losses"])])
	var head := ""
	if not bout.is_empty():
		var pts: Array = bout["pts"]
		head = "%s  %d – %d  %s\n" % [(fighters[int(bout["a"])] as Dictionary)["name"], int(pts[0]), int(pts[1]), (fighters[int(bout["b"])] as Dictionary)["name"]]
	table_lbl.text = head + "\n".join(rows)
	log_lbl.text = "\n".join(lines)
	var tr: Dictionary = training.get("trainees")
	train_lbl.visible = tr.has(member)
	if tr.has(member):
		var st := KTraining.station(str((training.get("things") as Dictionary)[str((tr[member] as Dictionary)["id"])]["station"]))
		train_lbl.text = "%s · %s %.1f (teaches to %.0f)" % [str(st["name"]), str(st["skill"]).replace("_", " "), float(KProgress.of(member).call("skill", str(st["skill"]))), KTraining.cap_of(st)]
	if player_in_bout():
		choose_lbl.visible = true
		choose_lbl.text = "1  Strike      2  Guard      3  Evade" + (("      (%s)" % _choice) if _choice != "" else "")
	var n := near(at)
	if not n.is_empty():
		prompt_lbl.visible = true
		prompt_lbl.text = KInput.glyph("k_interact") + "   " + str(n["text"])
