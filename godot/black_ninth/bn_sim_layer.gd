extends "res://black_ninth/bn_sim_goods.gd"
## THE PEOPLE OF THE BLACK NINTH (PLAN.md, sections 6 and 7): a hundred and eighteen who live here and thirty-three who come and go, each in the place his hour has for
## him. The week is bn_sim_week.gd's, the places bn_sim_plan.gd's, the counting bn_sim_goods.gd's; what they say is in bn_sim_says.gd and how they look in bn_folk.gd.
## Movement is KMover's and nobody else's, as in the Sanctum (sn_sim_layer.gd), whose calls these are: setup_simulation, step_minutes, jump_to, tick_frame, citizen_pos ...
##
## A PERSON'S DAY is his agenda: rows {t, act, at, o} for yesterday, today and tomorrow. He goes on to the next one early enough to be there when it begins ("go": he sets
## out then). Between two rows he may have errands (`plan`): a load from one holder to another, a tray to three doors. Whoever finds his place taken waits, and asks again.
## NOBODY IS TAKEN OUT OF THE WORLD. Who is on a raid has walked to it: down the stair of the eight and round the last bend of the road (`road.gone`, out of sight), or
## to the west window of the sixth storey and over the sill: "he is simply gone". Whoever comes from outside comes the same way.
## A BEAST follows whoever leads it, two metres and a half behind him or behind the beast before it, and has its load on.

const Says := "res://black_ninth/bn_sim_says.gd"
const Bodies := preload("res://black_ninth/bn_sim_bodies.gd")
const PEOPLE := 1 << 19
const STANDS := 1 << 17                      # (Kit.STANDS: what casts a shadow in the dojo)
const BODY_M := 30.0                         # nearer than this somebody is a dressed figure, if there is one of his kind to spare
const BODY_FAR_M := 17.0                     # and past this he is one mesh
const CLOTH := 3            # so many of the nearest have clothes that hang (one costs from 2.4 ms, a Shadow dressed as a pilgrim, to 7.3, the Abbot, on a 2.3 GHz core)
const BODIES_MAX := 78
const EMBODY_EVERY := 0.45                   # seconds between two looks at who is near enough to be dressed
const BODY_SHADES := 10
const STAY := {"EAT": 18.0, "RATION": 4.0, "WASH": 8.0, "DRESS": 9.0, "GIVE": 3.0, "FETCH": 2.6, "DELIVER": 2.0, "RANSOM": 34.0}      # minutes a thing takes that is done once
const SEEN_M := 72.0                         # people as near as this are posed every frame
const ND_EVERY := 4.0                        # game minutes between two looks at what a person lacks
const MASKED := ["DRESS", "PRESIDE", "MARCH"]      # what one does with a mask on. For anything else it comes off, and he is an old man again
const BEAT_K := 0.45                         # how fast one goes who looks at a wall for a living
const STROKE := Vector2(2.1, 1.3)            # whoever sweeps: so many minutes on one spot, and then so many metres on
const GAP_M := 2.45                          # from a man to his beast, and from a beast to the next
const SILL := Vector3(-7.9, 0.0, 0.0)        # the west window of the sixth storey
const WANTS := {
	"list": ["eat", "drink", "sleep", "company", "still"],
	"rate": {"eat": 4.5, "drink": 3.6, "sleep": 4.2, "company": 1.5, "still": 1.2},
	"fill": {"SLEEP": {"sleep": 14.0, "eat": 1.0, "still": 3.0}, "REST": {"sleep": 5.0, "still": 8.0}, "EAT": {"company": 6.0}, "TALK": {"company": 14.0, "still": 2.0}, "DICE": {"company": 16.0}, "PLAY": {"company": 18.0, "still": 6.0},
		"DRINK": {"company": 14.0, "drink": 8.0}, "SING": {"company": 7.0, "still": 6.0}, "PRAY": {"still": 14.0}, "PRESIDE": {"still": 6.0}, "TRAIN": {"company": 4.0}, "READ": {"still": 16.0}, "WATCH": {"company": 8.0, "still": 4.0},
		"SIT": {"still": 14.0}, "COUNT": {"still": 9.0}, "FILE": {"still": 7.0}, "WORK": {"company": 1.6, "still": 1.4}, "BUY": {"company": 9.0}, "SELL": {"company": 6.0}, "MARCH": {"company": 2.0}},
	"work": {"eat": 1.5, "sleep": 0.6},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 0.9, "still": 0.8},
	"traits": {"talker": {"company": 1.3}, "quiet": {"company": 0.6}, "hungry": {"eat": 1.12}, "lean": {"eat": 0.86}},
	"meal": {"full": {"eat": 100.0, "drink": 100.0}, "single": {"eat": 60.0, "drink": 60.0}, "drink": {"drink": 80.0}},
	"init": {"eat": [8.0, 30.0], "drink": [8.0, 26.0], "sleep": [0.0, 24.0], "company": [8.0, 36.0], "still": [6.0, 30.0]},
}
## whose names they have (KSimNames). The house takes whom the Sultanate has no use for
const PEOPLE_OF := {"undyed": ["hillmen", "matok"], "novice": ["xanadu", "hillmen", "xanadu", "dilihan", "xanadu", "qiblai", "matok"], "ronin": ["xanadu", "xanadu", "dilihan", "xanadu", "hillmen"], "sworn": ["xanadu", "qiblai", "xanadu", "dilihan"], "shadow": ["xanadu", "kimr", "qiblai"],
	"captive": ["qiblai", "xanadu", "xanadu", "xanadu", "catch_twins_caravaneers", "republic"], "stranger": ["xanadu", "catch_twins_caravaneers", "bandits", "matok", "hillmen", "xanadu", "xanadu", "xanadu"], "spy": ["xanadu"], "pilgrim": ["qiblai", "xanadu"]}
const CELL_OF := ["cell3", "cell2", "cell4", "cell6", "cell5", "cell7"]

var S := {}                              # a spot by its name -> [place, its number] (the plan's)
var posts := {}                          # where a beast stands: id -> {at, yaw, zone, node}
var asked: Array = []                    # who has just asked the visitor to let them by: the host says it for them, and empties it
var told := {}                           # who has said what they know to the visitor: "undyed3|guest.gone"
var deal := {}                           # the price that has just been named (bn_sim_deal.gd)
var _acc_embody := 0.0
var _pool_groups := {}                   # a body's number -> the kind of person it was made as
var _dealt := {}                         # a body's number -> who has it, and in what: "bn.undyed3|bandits|bf11_undyed|mpfb_male" (_slot_to_cit: only those who are dressed)
var folk: Node3D = null                 # who draws the others (bn_folk.gd), and says where everybody is drawn
var pool_shades := 0                     # how many of the dressed cast a shadow
var _narrow := {}
var _kinds := {}
var _setting := false
var _here_day := 0
var _node_name := {}
var _coarse := false


# ================================================================================================================ setting it up
func setup_simulation(p_plan: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	plan = p_plan if p_plan != null else BnSimPlan.make()
	walk = plan.get("walk")
	S = plan.get("S")
	_narrow = plan.get("narrow")
	crowd = p_crowd
	eye = Vector3.INF
	walk_m_min = KMover.m_min("walk")
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	places = plan.get("places")
	place_ids = plan.get("order")
	for q: Dictionary in plan.get("posts"):
		posts[str(q["id"])] = {"at": q["at"], "yaw": float(q["yaw"]), "zone": str(q["zone"]), "node": int(plan.call("_near", str(q["zone"]), q["at"])),
			"sides": [0, 1].map(func(j: int) -> int: return int(plan.call("_near", str(q["zone"]), _flank(q["at"], float(q["yaw"]), j))))}      # (where the way to each of its sides begins)
	seats = KSeats.new()
	_open_accounts()
	needs = KTownNeeds.new(WANTS)
	_populate()
	_make_beasts()
	_seed_stocks()
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_start_day("setup")
	reset_ledger()
	_configure_pool()


## who sleeps where. The Comb is filled from the west, the newest first; two of its holes are kept for the two who are awake when nobody is
func _berths() -> Dictionary:
	var by := {}
	var comb: Array = []
	for b: Dictionary in (plan.get("beds") as Array):
		by[str(b["id"])] = b
		if str(b["id"]).begins_with("comb.bed") and not str(b["id"]) in ["comb.bed0", "comb.bed32"]:
			comb.append(str(b["id"]))
	var at := {}
	for k in 12:
		at["undyed%d" % k] = "loft%d" % k if k < 10 else ["comb.bed0", "comb.bed32"][k - 10]
		at["shadow%d" % k] = "net%d" % k
	at["novice0"] = "gate.bed"
	for k in 8:
		at["ronin%d" % k] = "ron.bed%d" % k
	for k in 16:
		at["sworn%d" % k] = "s2.bed%d" % (k % 8)
	for q: Array in [["purse", "s3.bed"], ["tongue", "s5.bed"], ["hand", "s7.bed"], ["abbot", "s9.bed"], ["keeper", "s2.keeper"], ["maskmaker", "bench.bed"], ["smith", "loft10"], ["host", "cell8"]]:
		at[str(q[0]) + "0"] = q[1]
	for k in 6:
		at["captive%d" % k] = CELL_OF[k]
	var rest: Array = []
	for k in range(1, 36):
		rest.append("novice%d" % k)
	for k in range(8, 24):
		rest.append("ronin%d" % k)
	rest.append_array(["dyer0", "cook0", "cooksman0", "smithsman0"])
	for i in mini(rest.size(), comb.size()):
		at[rest[i]] = comb[i]
	var o := {}
	for who: String in at:
		if by.has(at[who]):
			o[who] = by[at[who]]
	return o


func _populate() -> void:
	var bed := _berths()
	households.append({"id": "hh.house", "home": "comb", "pantry": {}, "members": [], "purse": SLEEVES, "side": "house", "cap_kg": 0.0, "cap_m3": 0.0, "runner": "", "runner_due": 0.0})
	var ci := 0
	var homeless := 0
	for R: Dictionary in (Week.census() as Array) + (Week.strangers() as Array):
		var here: bool = R.has("mess")
		for k in int(R["n"]):
			var b: Dictionary = bed.get("%s%d" % [R["role"], k], {})
			if here and b.is_empty():
				homeless += 1
				b = {"home": "road.gone", "id": "", "at": (walk.get("pos") as PackedVector3Array)[_node_of("road.gone")], "head": 0.0, "node": _node_of("road.gone"), "drawn": "none"}
			elif not here:
				var q: Array = S["gone%d" % (ci % 80)]
				b = {"home": "road.gone", "id": "", "at": (places["road.gone"]["spots"] as Array)[q[1]], "head": 0.0, "node": _node_of("road.gone"), "drawn": "none"}
			var c := _new_person(ci, k, R, b, here)
			citizens.append(c)
			_cit_by_id[str(c["id"])] = c
			if here:
				(households[0]["members"] as Array).append(c["id"])
				var mess := str(R["mess"])
				if mess != "kitchen":
					_eaters[mess] = int(_eaters.get(mess, 0)) + 1
			ci += 1
	metrics["population"] = citizens.size()
	metrics["homeless"] = homeless


func _new_person(ci: int, k: int, R: Dictionary, b: Dictionary, here: bool) -> Dictionary:
	var role := str(R["role"])
	var worn: Array = Week.dress(role, k)
	var c := {"id": "bn.%s%d" % [role, k], "i": ci, "k": k, "role": role, "age": str(R.get("age", "adult")), "resident": here, "side": "", "work": "", "home": str(b["home"]), "berth": str(b["id"]), "bed": b["at"], "bed_yaw": float(b["head"]), "bed_node": int(b["node"]),
		"bed_drawn": str(b["drawn"]), "slot": "N", "cls": role, "people": str(worn[0]) if worn.size() else str(R.get("people", "bandits")), "tier": str(worn[1]) if worn.size() else str(R["tier"]), "look": "bn" + Week.look_of(role, k, str(R["look"])), "wears": "bn" + Week.look_of(role, k, str(R["look"])), "labour": float(R.get("labour", 0.2)), "rate": {},
		"seed": 9000 + ci * 37, "bag": {}, "load": {}, "tray": {}, "carry_kg": float(R["carry"]) + 5.0, "hand_kg": float(R["carry"]), "mess": str(R.get("mess", "")), "act": "AWAY", "place": str(b["home"]), "path": [], "path_in": [], "path_m": 0.0, "t0": clock_min, "t1": clock_min,
		"task_end": clock_min, "spot": b["at"], "spot_yaw": float(b["head"]), "plan": [], "last_done": [], "cart": -1, "job": {}, "called": "", "at_node": int(b["node"]), "speed": walk_m_min, "says": role, "seg": 0, "seg_m": 0.0, "last_meal": clock_min - 240.0, "lane": 0.30 + 0.26 * _h(ci, 77),
		"lane_k": 1.0, "agenda": [], "aday": -1, "ai": 0, "did": {}, "row": {}, "on": "", "what": {}, "hand": "", "waited": 0, "away": not here, "back_t": -1.0e9, "lead": [], "hurt": -1.0, "hid": false, "on_foot": false}
	c["cp"] = {"pos": Vector2(c["spot"].x, c["spot"].z), "pos3": c["spot"], "yaw": 0.0, "moving": false, "outdoor": true, "drawn": here}
	var sx := str(R.get("sex", ""))
	if sx == "":
		sx = "f" if _h(ci, 5) < 0.4 else "m"
	if role == "spy":
		sx = "f" if k == 0 else "m"
	var from: Array = PEOPLE_OF.get(role, [str(R.get("culture", "xanadu"))])
	var nm: Dictionary = KSimNames.draw_person("black_ninth", str(c["id"]), str(from[k % from.size()]), sx, "common", {}, seed)
	c["person_name"] = str(nm.get("typed", c["id"]))
	c["given"] = str(nm.get("given", c["person_name"]))
	c["name"] = c["person_name"]
	c["name_key"] = str(nm.get("key", ""))
	c["name_gloss"] = str(nm.get("gloss", ""))
	c["name_culture"] = str(nm.get("culture", ""))
	c["sex"] = str(nm.get("sex", sx))
	c["body"] = KSimNames.body_from_sex(str(c["sex"]), ci)
	c["sched"] = []
	needs.call("init_person", c, int(c["seed"]))
	return c


func _make_beasts() -> void:
	beasts = []
	for q: Dictionary in Week.beasts():
		var b := {"id": str(q["id"]), "i": beasts.size(), "kind": str(q["kind"]), "own": str(q["own"]), "tack": str(q["tack"]), "cap_kg": float(q["kg"]), "cap_m3": float(q["m3"]), "stand": str(q["stand"]), "load": {}, "bound": "", "by": ["", ""], "t0": 0.0, "speed": 3.9, "lag": 0.0, "len": 0.0,
			"path": [], "path_in": [], "seg": 0, "seg_m": 0.0, "led": ""}
		_stand(b, str(q["stand"]))
		beasts.append(b)
		_beast[b["id"]] = b


## a beast put where it stands: at one of the plan's posts, or out of sight
func _stand(b: Dictionary, post: String) -> void:
	b["post"] = post
	b["led"] = ""
	if post == "":
		b["state"] = "away"
		b["zone"] = ""
		b["at"] = (walk.get("pos") as PackedVector3Array)[_node_of("road.gone")] + Vector3(1.4 * float(int(b["i"]) % 5) - 2.8, 0, 2.6 * floorf(int(b["i"]) / 5.0))
		b["yaw"] = -PI * 0.5
		b["hid"] = true
		return
	b["state"] = "stands"
	b["zone"] = str(posts[post]["zone"])
	b["at"] = posts[post]["at"]
	b["yaw"] = float(posts[post]["yaw"])
	b["hid"] = false


## everybody where the hour has them, and every beast: at set-up, and whenever the clock is set. Whoever is on his way is on his way
func _start_day(why: String) -> void:
	_setting = true
	jobs.clear()
	var day := int(floorf(clock_min / 1440.0))
	var led: Array = []
	for c: Dictionary in citizens:
		c["plan"] = []
		c["job"] = {}
		c["tray"] = {}
		c["lead"] = []
		c["waited"] = 0
		c["did"] = {}
		c.erase("masked")
		c.erase("as")
		_wear(c)
		_release(c)
		c["agenda"] = Week.agenda(str(c["role"]), int(c["k"]), day - 2, day + 1)
		c["aday"] = day
		for r: Dictionary in c["agenda"]:
			if float(r["t"]) <= clock_min and (r["o"] as Dictionary).has("lead") and not ((r["o"] as Dictionary)["lead"] as Array).is_empty():
				led.append([float(r["t"]), c, r])
	led.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for b: Dictionary in beasts:
		b["by"] = ["", ""]
		b["bound"] = ""
		_stand(b, str(b["stand"]))
	for q: Array in led:      # (where each was last left. Whoever leads one now takes it on from there himself)
		var o: Dictionary = q[2]["o"]
		if int(q[1]["agenda"][Week.at_minute(q[1]["agenda"], clock_min)]["id"]) == int(q[2]["id"]):
			continue
		for j in (o["lead"] as Array).size():
			_stand(_beast[str(o["lead"][j])], str(o["posts"][j]) if j < (o["posts"] as Array).size() else "")
	out = Week.out_at(clock_min)
	for c: Dictionary in citizens:
		var A: Array = c["agenda"]
		var i := maxi(Week.at_minute(A, clock_min), 0)
		c["ai"] = i
		for j in i:
			(c["did"] as Dictionary)[int(A[j]["id"])] = true
			if str(A[j]["act"]) == "DRESS":
				c["masked"] = true
			elif not str(A[j]["act"]) in MASKED:
				c.erase("masked")
		if not str(A[i]["act"]) in MASKED:
			c.erase("masked")
		_wear(c)
		var r: Dictionary = A[i]
		if bool((r["o"] as Dictionary).get("go", false)) and i > 0:      # (on his way, or there since then)
			_set_down(c, _anywhere(c, A[i - 1]["at"]), why)
			_do_row(c, r)
			if clock_min >= float(c["t1"]):
				_arrived(c)
				_do_row(c, r)
		else:
			_set_down(c, _anywhere(c, r["at"]), why)
			_do_row(c, r)
			_there(c)
	_catch_up()
	_setting = false
	_plan_jobs()
	_jobs_t = clock_min
	_move_beasts()
	_pose_pass(true)


func _anywhere(c: Dictionary, where: Variant) -> Dictionary:
	var s := _find(c, where)
	if s.is_empty():      # (somebody has it: beside it, then)
		s = _find(c, where, true)
		s = _beside(c, s) if not s.is_empty() else _find(c, "bed", true)
	return s


## a person set down somewhere without a step: what he does next begins there
func _set_down(c: Dictionary, s: Dictionary, why: String) -> void:
	_release(c)
	c["place"] = s["place"]
	c["spot"] = s["at"]
	c["spot_yaw"] = s["yaw"]
	c["at_node"] = s["node"]
	c["on"] = s["name"]
	c["what"] = s["what"]
	c["act"] = "REST"
	c["away"] = str((places[s["place"]] as Dictionary)["kind"]) == "home"
	c["path"] = [s["at"], s["at"]]
	c["path_in"] = [false, false]
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = clock_min
	c["posed"] = false
	c.erase("mv_at")
	KMover.warp(c, why)


## whoever is on his way to a place in the house when the clock is set is there already
func _there(c: Dictionary) -> void:
	if clock_min >= float(c["t1"]):
		return
	c["task_end"] = maxf(clock_min + 0.5, float(c["task_end"]) - (float(c["t1"]) - clock_min))
	c["path"] = [c["spot"], c["spot"]]
	c["path_in"] = [false, false]
	c["t0"] = clock_min
	c["t1"] = clock_min
	c.erase("mv_at")
	KMover.warp(c, "setup" if _setting else "there")


## what came in with somebody who is still here, or who has been home for less than a day: if it was a short while ago it is on their beasts yet, or on their tables;
## if it was longer it has been carried down. (Only when the clock is set. Otherwise it comes on somebody's back, a step at a time)
func _catch_up() -> void:
	for c: Dictionary in citizens:
		if bool(c["away"]):
			continue
		var A: Array = c["agenda"]
		for j in range(int(c["ai"]), -1, -1):
			var o: Dictionary = A[j]["o"]
			if bool(o.get("leave", false)):
				break
			if not bool(o.get("come", false)):
				continue
			var ago := clock_min - float(A[j]["t"])
			if ago > 1200.0 or clock_min < float(c["t1"]) and int(c["ai"]) == j:
				break
			var D := int(floorf(float(A[j]["t"]) / 1440.0))
			var which := _which(c, o)
			if which == "stall":
				_come_laden(c, which, D, [])
				_lay_out(c)
			elif which != "" and ago < 100.0:
				_come_laden(c, which, D, o.get("lead", []))
			elif which != "":
				var L := _lot(which, D)
				var kept: Dictionary = THEIRS.duplicate() if which == "smugglers" else {}      # (what they have at their feet still)
				for id: Variant in (o.get("lead", []) as Array) if which != "small" else [0]:
					var part: Dictionary = L.get(id, {}) if which != "small" else L
					for g: String in part:
						var left := float(part[g])
						if float(kept.get(g, 0.0)) > 0.0:
							var q := _import("low.unload", g, minf(left, float(kept[g])), which)
							kept[g] = float(kept[g]) - q
							left -= q
						for h: String in ["s3" if g == "gold" else ("kitchen" if g in ["barley", "butter", "dung"] else ("forge" if g == "charcoal" else "new")), "new", "store"]:
							left -= _import(h, g, left, which)
			break


# ================================================================================================================ places to be
func _names(w: String) -> Array:
	if not w.ends_with("*"):
		return [w]
	if not _kinds.has(w):
		var pre := w.left(-1)
		var L: Array = []
		for n: String in S:
			if n.length() > pre.length() and n.begins_with(pre) and n[pre.length()].is_valid_int() and not n.begins_with("buy8"):      # (nobody strolls to the ninth table: it is where people are paid for)
				L.append(n)
		_kinds[w] = L
	return _kinds[w]


## one of the spots a row names that nobody has: {place, i, name, at, yaw, node, what}, or {}. loose: whether somebody has it or not
func _find(c: Dictionary, where: Variant, loose := false) -> Dictionary:
	for w: Variant in (where if where is Array else [where]):
		if str(w) == "bed":
			return {"place": c["home"], "i": -1, "name": "bed", "at": c["bed"], "yaw": c["bed_yaw"], "node": c["bed_node"], "what": {"name": "bed", "do": "sleep", "pose": "lie", "h": 0.0}}
		var L := _names("gone*" if str(w) == "gone" else str(w))
		var best := ""
		var bd := INF
		for n: String in L:
			var q: Array = S[n]
			var p: Dictionary = places[q[0]]
			var by := str((p["taken"] as Dictionary).get(q[1], ""))
			if by != "" and by != str(c["id"]) and not loose:
				continue
			var d := 0.0
			if L.size() > 1:
				d = 7.0 * _h(int(c["i"]) * 7 + int(q[1]), int(clock_min / 30.0), 12)
				if c.get("mv_at") is Vector3:
					d += 0.7 * minf(60.0, (c["mv_at"] as Vector3).distance_to((p["spots"] as Array)[q[1]]))
				if str(c["on"]) == n:
					d += 12.0
			if d < bd:
				bd = d
				best = n
		if best != "":
			return _spot(best)
	return {}


## the same place, an arm's length and a half to one side of it, if somebody has it
func _beside(c: Dictionary, s: Dictionary) -> Dictionary:
	s["loose"] = true
	if int(s["i"]) < 0 or str((places[s["place"]]["taken"] as Dictionary).get(s["i"], "")) in ["", str(c["id"])]:
		s["loose"] = false
		return s
	var y := float(s["yaw"])
	var on: Vector3 = s["at"]
	var side := Vector3(cos(y), 0, -sin(y)) * (1.0 if int(c["k"]) % 2 == 0 else -1.0)
	var back := Vector3(-sin(y), 0, -cos(y))
	var bd := -1.0
	for q: Vector2 in ROUND_IT:      # (the first of these that is nobody's, and that nobody is standing at)
		var at := on + side * q.x + back * q.y
		var d := INF
		for p: Vector3 in (places[s["place"]] as Dictionary)["spots"]:
			d = minf(d, p.distance_to(at))
		for o: Dictionary in citizens:
			if o != c and not bool(o["away"]):
				d = minf(d, (o["spot"] as Vector3).distance_to(at))
		if d > bd:
			bd = d
			s["at"] = at
		if d >= 0.8:
			break
	s["what"] = {"name": s["name"], "do": s["what"]["do"], "pose": "stand", "h": 0.0, "who": ""}
	return s


const ROUND_IT := [Vector2(0.84, 0.3), Vector2(-0.84, 0.3), Vector2(0.5, 1.0), Vector2(-0.5, 1.0), Vector2(1.7, 0.4), Vector2(-1.7, 0.4), Vector2(0.0, 1.8), Vector2(1.2, 1.8), Vector2(-1.2, 1.8)]


func _spot(n: String) -> Dictionary:
	var q: Array = S[n]
	var p: Dictionary = places[q[0]]
	var i := int(q[1])
	return {"place": str(q[0]), "i": i, "name": n, "at": (p["spots"] as Array)[i], "yaw": float((p["yaws"] as Array)[i]), "node": int((p["spot_node"] as Array)[i]), "what": (p["whats"] as Array)[i]}


## the node of the first place a row names (what the walk to it is reckoned by)
func _node_for(c: Dictionary, where: Variant) -> int:
	var w := str(where[0] if where is Array else where)
	if w == "bed":
		return int(c["bed_node"])
	if not _node_name.has(w):
		_node_name[w] = int(_spot(str(_names("gone*" if w == "gone" else w)[0]))["node"])
	return _node_name[w]


func _release(c: Dictionary) -> void:
	super._release(c)
	if c.has("beside"):
		var b: Dictionary = _beast[c["beside"][0]]
		if str((b["by"] as Array)[c["beside"][1]]) == str(c["id"]):
			(b["by"] as Array)[c["beside"][1]] = ""
		c.erase("beside")


## where one stands to take something from a holder, or to give it: at a place, one of the spots for that; at a beast, one of its two sides
func _by_holder(c: Dictionary, h: String) -> Dictionary:
	if not h.begins_with("beast:"):
		return _find(c, HANDS[h])
	var b: Dictionary = _beast[h.substr(6)]
	if str(b["state"]) != "stands" or str(b["post"]) == "":
		return {}
	for s in 2:
		var j := (s + int(c["i"])) % 2
		if str((b["by"] as Array)[j]) in ["", str(c["id"])] and not _elbows(b, j):
			var y := float(b["yaw"])
			var right := Vector3(cos(y), 0, -sin(y)) * (0.86 if j == 0 else -0.86)
			return {"place": "low" if str(b["zone"]) == "court" else "road.bar", "i": -1, "name": "beast", "at": _side_at(b, j), "yaw": atan2(-right.x, -right.z), "node": int(posts[b["post"]]["sides"][j]),
				"what": {"name": "beast", "do": "lift", "pose": "stand", "h": 0.0}, "side": [str(b["id"]), j]}
	return {}


## where one stands at a beast's side: 0 its right, 1 its left
func _side_at(b: Dictionary, j: int) -> Vector3:
	return _flank(b["at"], float(b["yaw"]), j)


static func _flank(p: Vector3, y: float, j: int) -> Vector3:
	return p + Vector3(cos(y), 0, -sin(y)) * (0.86 if j == 0 else -0.86) - Vector3(sin(y), 0, cos(y)) * 0.25


## is somebody at the next beast's side already, and in the way
func _elbows(b: Dictionary, j: int) -> bool:
	var q := _side_at(b, j)
	for o: Dictionary in beasts:
		if str(o["id"]) == str(b["id"]) or str(o["state"]) != "stands" or (o["at"] as Vector3).distance_squared_to(b["at"]) > 12.0:
			continue
		for i in 2:
			if str((o["by"] as Array)[i]) != "" and _side_at(o, i).distance_to(q) < 0.72:
				return true
	return false


## somebody sent to a spot, which is his from now on
func _walk_to(c: Dictionary, s: Dictionary, act: String, wait := 0.0, pace := "") -> void:
	_release(c)
	if s.has("side"):
		(_beast[s["side"][0]]["by"] as Array)[s["side"][1]] = str(c["id"])
		c["beside"] = s["side"]
	elif int(s["i"]) >= 0 and not bool(s.get("loose", false)):
		(places[s["place"]]["taken"] as Dictionary)[s["i"]] = str(c["id"])
		c["stand"] = [s["place"], s["i"]]
	c["speed"] = KMover.m_min(pace) if pace != "" else (KMover.m_min("porter") if _m3(c["load"]).x > 7.0 else (walk_m_min * 0.72 if clock_min < float(c["hurt"]) else walk_m_min))
	c["lane_k"] = 0.0 if pace == "caravan" else 1.0
	c["on"] = s["name"]
	c["what"] = s["what"]
	c["waited"] = 0
	c["posed"] = false
	c["mv_t"] = clock_min
	_go(c, str(s["place"]), act, 0.0, s, wait)
	metrics["walk_max"] = maxf(float(metrics.get("walk_max", 0.0)), float(c["path_m"]) / float(c["speed"]))


func _lane_at(c: Dictionary, node: int) -> float:
	return float(c["lane"]) * float(c["lane_k"]) * float(_narrow.get(node, 1.0))


# ================================================================================================================ what he does next
## when the walk to the row after this one has to begin, from a node (-1: from where he is)
func _leave_by(c: Dictionary, i: int, node := -1) -> float:
	var A: Array = c["agenda"]
	if i + 1 >= A.size():
		return float(A[i]["t"]) + 1440.0
	var n: Dictionary = A[i + 1]
	var a := int(c["at_node"]) if node < 0 else node
	if bool((n["o"] as Dictionary).get("go", false)):
		return float(n["t"]) - _to_beast(n["o"], a)
	var b := _node_for(c, n["at"])
	return maxf(float((A[i]["o"] as Dictionary).get("till", -INF)), float(n["t"]) - (route_m(a, b) / walk_m_min + 1.0 if a != b else 0.4))


## how long he is on his way to what he is to lead off (at the row's own time he is with it)
func _to_beast(o: Dictionary, from: int) -> float:
	var led: Array = o.get("lead", [])
	if led.is_empty() or bool(o.get("come", false)):
		return 0.0
	var b: Dictionary = _beast[str(led[0])]
	if str(b["state"]) != "stands" or str(b["post"]) == "":
		return 0.0
	var m := route_m(from, int(posts[b["post"]]["node"]))
	return (m + 5.0) / KMover.m_min("caravan") if m > 0.0 else 0.4


func _choose_task(c: Dictionary) -> void:
	var day := int(floorf(clock_min / 1440.0))
	if int(c["aday"]) != day:
		_new_day(c, day)
	while not (c["plan"] as Array).is_empty():
		if _errand(c):
			return
	var A: Array = c["agenda"]
	var i := int(c["ai"])
	while i + 1 < A.size() and clock_min >= _leave_by(c, i) - 1e-3 and not _owing(c, A[i]):
		i += 1
		if bool((A[i]["o"] as Dictionary).get("go", false)):      # (a setting-out is never left out, however late it is)
			break
	c["ai"] = i
	_do_row(c, A[i])


## what is not left out for being late, or for the way to what comes after it: a setting-out; and a meal, or gold for the Sixth, until it is three quarters of an hour past
func _owing(c: Dictionary, r: Dictionary) -> bool:
	if (c["did"] as Dictionary).has(int(r["id"])):
		return false
	return bool((r["o"] as Dictionary).get("go", false)) or str(r["act"]) in ["EAT", "GIVE"] and clock_min < float(r["t"]) + 45.0


## the rows of yesterday, today and tomorrow written new, and he goes on with the one he was at
func _new_day(c: Dictionary, day: int) -> void:
	var was := int((c["agenda"] as Array)[int(c["ai"])]["id"])
	c["agenda"] = Week.agenda(str(c["role"]), int(c["k"]), day - 1, day + 1)
	c["aday"] = day
	var A: Array = c["agenda"]
	c["ai"] = maxi(0, Week.at_minute(A, clock_min))
	var ids := {}
	for j in A.size():
		var id := int(A[j]["id"])
		ids[id] = true
		if id == was:
			c["ai"] = j
	for id: int in (c["did"] as Dictionary).keys():
		if not ids.has(id):
			(c["did"] as Dictionary).erase(id)


func _do_row(c: Dictionary, r: Dictionary) -> void:
	c["row"] = r
	var act := str(r["act"])
	var o: Dictionary = r["o"]
	var where: Variant = r["at"]
	var did: Dictionary = c["did"]
	if c.has("masked") and not act in MASKED:
		c.erase("masked")
		_wear(c)
	var id := int(r["id"])
	if act in ["MARCH", "ROPE"] and not did.has(id):
		_set_out(c, r)
		return
	if act == "HAUL" and _take_job(c, str(o["who"])):
		return
	if act == "PAGE":
		if not did.has(id):
			did[id] = true
			_page(c, o["drops"])
			if _errand(c):
				return
		act = "WORK"
		where = o["then"]
	if did.has(id) and (act in Week.ONCE or act in ["MARCH", "ROPE", "AWAY"]):      # (done: he stays where he is until it is time for something else)
		c["act"] = "AWAY" if bool(c["away"]) else "REST"
		c["task_end"] = maxf(clock_min + 0.25, _leave_by(c, int(c["ai"])))
		c["posed"] = false
		return
	var s := _find(c, where)
	if s.is_empty():
		_wait(c, 3.0)
		return
	var way := route_m(int(c["at_node"]), int(s["node"])) / walk_m_min
	if way > 12.0 and not act in ["EAT", "SLEEP"] and clock_min + way + 10.0 > _leave_by(c, int(c["ai"]), int(s["node"])):      # (he would have to turn round at the door)
		c["act"] = "REST"
		c["task_end"] = maxf(clock_min + 0.25, _leave_by(c, int(c["ai"])))
		c["posed"] = false
		return
	_walk_to(c, s, act)
	var t1 := float(c["t1"])
	var until := _leave_by(c, int(c["ai"]))
	var end := until
	if act in Week.ONCE:
		end = t1 + STAY[act]
	elif act == "HAUL":
		end = minf(until, t1 + 5.0 + 4.0 * _h(int(c["i"]), int(clock_min), 3))
	elif o.has("round"):
		end = minf(until, t1 + float(o["round"]) * (0.8 + 0.4 * _h(int(c["i"]), int(clock_min), 4)))
	elif act == "BUY":
		end = minf(until, t1 + 20.0)
	c["task_end"] = maxf(t1 + 0.4, end)


## his place is taken: he stands where he is, and tries again
func _wait(c: Dictionary, minutes: float) -> void:
	c["waited"] = int(c["waited"]) + 1
	metrics["waits"] = int(metrics.get("waits", 0)) + 1
	if not str(c["act"]) in ["SLEEP"]:
		c["act"] = "WAIT" if not bool(c["away"]) else "AWAY"
	c["path"] = [c["spot"], c["spot"]]
	c["path_in"] = [false, false]
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = clock_min + minutes


## what he has on, for whoever sees him from far off (bn_sim_person.gd's kinds): a Shadow dressed as a pilgrim, an old man in black
func _wear(c: Dictionary) -> void:
	c["look"] = "bnpilgrim" if c.has("as") else ("bnabbot" if c.has("masked") else str(c["wears"]))


# ---------------------------------------------------------------------------------------------- setting out, coming home
func _set_out(c: Dictionary, r: Dictionary) -> void:
	var o: Dictionary = r["o"]
	var act := str(r["act"])
	var D := int(floorf(float(r["t"]) / 1440.0))
	var come := bool(o.get("come", false))
	var led: Array = o.get("lead", [])
	if not _setting and not come and not led.is_empty() and int(c["waited"]) < 22 and _laden(led, not bool(o.get("leave", false))):      # (nobody leads a beast off while it is being unloaded)
		if not _take_job(c, "raid"):
			_wait(c, 2.0)
		return
	if o.has("as"):
		c["as"] = o["as"]
	_wear(c)
	var wait := float(r["t"]) - clock_min
	if not _setting:
		wait = maxf(wait, -0.24)      # (as far as he would have got in a quarter of a minute: no further than one step of the mover's)
	if come:
		c["away"] = false
		c["back_t"] = clock_min
		if not _setting or clock_min < float(r["t"]) + 90.0:
			var which := _which(c, o)
			if which != "":
				_come_laden(c, which, D, led)
			if int(c["k"]) == 0:
				match str(c["role"]):
					"smuggler":
						_purse("road:smugglers", 2500.0)
					"fence":
						_purse("road:fence", 26000.0)
					"drover":
						_purse("road:market", 30000.0)
					"bashi":
						_purse("road:bashi", 4000.0)
		var raid := str(o.get("raid", ""))
		if raid in ["great", "small"] and (Week.raid(raid, Week.week_of(D))["hurt"] as Array).has(Week.rider_no(str(c["role"]), int(c["k"])) if raid == "great" else int(c["k"])):
			c["hurt"] = float(r["t"]) + 2880.0
	if act == "ROPE":
		var here := {"place": "s6", "i": -1, "name": "sill", "at": plan.call("at", "s6", SILL), "yaw": -PI * 0.5, "node": _node_of("s6"), "what": {"name": "sill", "do": "rope", "pose": "stand", "h": 0.0}}
		if come:      # (over the sill, one after another; and then to wherever there is room)
			_set_down(c, here, "rope")
			c["away"] = false
			var s := _find(c, r["at"])
			_walk_to(c, s if not s.is_empty() else here, act, wait + 0.5 * int(c["k"]))
		else:
			_walk_to(c, here, act, wait + 0.5 * int(c["k"]))
		c["task_end"] = float(c["t1"]) + 0.05
		if not _setting:
			_tell(c, r, "sets out")
		return
	if bool(o.get("leave", false)) and str(c["place"]) == "low.market":
		_pack_up(c)
	var s := _find(c, r["at"], bool(o.get("loose", false)))
	if s.is_empty():      # (somebody is still there: he sets out all the same, and stands beside)
		s = _beside(c, _find(c, r["at"], true))
	if bool(o.get("loose", false)):
		s = _beside(c, s)
	var was := int(c["at_node"])
	_walk_to(c, s, act, wait, "walk" if str(c["role"]) in ["pilgrim", "abbot", "spy"] or led.is_empty() and not o.has("raid") and not o.has("leave") and not come else "caravan")
	c["task_end"] = float(c["t1"]) + (2.4 if come and bool(c["resident"]) else 0.05)      # (whoever has come a long way stands there for a moment)
	if not led.is_empty():
		_by_way_of(c, was, led, o.get("posts", []), float(r["t"]))
		c["task_end"] = float(c["t1"]) + (2.4 if come and bool(c["resident"]) else 0.05)
	_lead(c, led, o.get("posts", []))
	if not _setting:
		_tell(c, r, "sets out")


## whoever leads something goes to where it stands first, and at the other end sees it to its place before he goes to his own: `via` and `till` are the two points of his
## way where that is, and at the row's own minute he is at the first
func _by_way_of(c: Dictionary, from: int, ids: Array, stands: Array, t: float) -> void:
	var P: Array = c["path"]
	var H: Array = c["path_in"]
	var to: Vector3 = P[P.size() - 1]
	var dest := int(c["at_node"])
	var a := from
	var path: Array = [P[0]]
	var hid: Array = [H[0]]
	var b: Dictionary = _beast[str(ids[0])]
	var here := str(b["post"]) if str(b["state"]) == "stands" else ""
	var there := str(stands[0]) if not stands.is_empty() else ""
	c["via"] = 0
	c["till"] = -1
	if here != "" and (P[0] as Vector3).distance_to(b["at"]) > 2.4:
		var n := int(posts[here]["node"])
		if a != n or (P[0] as Vector3).distance_to(b["at"]) > 5.0:
			_nodes(path, hid, a, n)
		var q := _by_post(here)
		path.append_array([q[0], q[1], q[0]])
		hid.append_array([false, false, false])
		c["via"] = path.size() - 2
		a = n
	if there != "" and to.distance_to(posts[there]["at"]) > 4.0:
		var n := int(posts[there]["node"])
		var q := _by_post(there)
		_nodes(path, hid, a, n)
		path.append_array([q[0], q[1], q[0]])
		hid.append_array([false, false, false])
		c["till"] = path.size() - 2
		a = n
	_nodes(path, hid, a, dest)
	path.append(to)
	hid.append(H[H.size() - 1])
	var L := 0.0
	var first := 0.0
	for i in path.size() - 1:
		if i == int(c["via"]):
			first = L
		L += (path[i] as Vector3).distance_to(path[i + 1])
	var v := float(c["speed"])
	c["via_m"] = first
	c["path"] = path
	c["path_in"] = hid
	c["path_m"] = L
	c["t0"] = t - first / v if _setting else maxf(t - first / v, clock_min - 0.24)
	c["t1"] = float(c["t0"]) + L / v
	metrics["walk_max"] = maxf(float(metrics.get("walk_max", 0.0)), L / v)


## the nodes of the way from one to another, put on the end of a path (down the middle: nobody keeps to the side with a beast behind him)
func _nodes(path: Array, hid: Array, a: int, b: int) -> void:
	var P: PackedVector3Array = walk.get("pos")
	var T: PackedStringArray = walk.get("tag")
	for i: int in route(a, b):
		path.append(P[i])
		hid.append(T[i] == "in")


## how one comes to a beast where it stands, and where one stands to untie it: between it and the next one, from the end of it that is nearer the way
func _by_post(post: String) -> Array:
	var q: Dictionary = posts[post]
	var y := float(q["yaw"])
	var at: Vector3 = q["at"]
	var fwd := Vector3(sin(y), 0, cos(y))
	var right := Vector3(cos(y), 0, -sin(y)) * 0.82
	var way: Vector3 = (walk.get("pos") as PackedVector3Array)[int(q["node"])] - at
	return [at + right + fwd * (1.7 if way.dot(fwd) > 0.0 else -1.7), at + right + fwd * 0.5]


## is there somebody at the side of one of these beasts, or (if it is to go to its stall) something on its back yet
func _laden(ids: Array, home: bool) -> bool:
	for id: String in ids:
		var b: Dictionary = _beast[id]
		if str((b["by"] as Array)[0]) + str((b["by"] as Array)[1]) != "" or home and _m3(b["load"]).x > 0.5:
			return true
	return false


## what somebody who comes in has with him: the name of its lot (_lot)
func _which(c: Dictionary, o: Dictionary) -> String:
	match str(c["role"]):
		"smuggler":
			return "smugglers"
		"fence":
			return "fence" if int(c["k"]) == 1 else ""
		"drover":
			return "drovers"
		"stranger":
			return "coal" if int(c["k"]) == 6 else "stall"
		"undyed":
			return "pasture" if not (o.get("lead", []) as Array).is_empty() else ""
	return str(o.get("raid", "")) if str(o.get("raid", "")) in ["great", "small"] else ""


## what has just been done by somebody who was on his way: he is there
func _arrived(c: Dictionary) -> void:
	var r: Dictionary = c["row"]
	var o: Dictionary = r["o"]
	(c["did"] as Dictionary)[int(r["id"])] = true
	if str(r["act"]) == "ROPE" and not bool(o.get("come", false)):
		var g := _find(c, "gone")
		_set_down(c, g if not g.is_empty() else _find(c, "gone", true), "rope")
		if not g.is_empty():
			(places["road.gone"]["taken"] as Dictionary)[g["i"]] = str(c["id"])
			c["stand"] = ["road.gone", g["i"]]
	if str((places[c["place"]] as Dictionary)["kind"]) == "home":
		c["away"] = true
		c["back_t"] = clock_min
		if not bool(c["resident"]):
			_gone_laden(c, o.get("lead", []))
	elif str(c["place"]) == "low.market" and not bool(c["resident"]) and not _setting:
		_lay_out(c)
	if bool(o.get("come", false)):
		c.erase("as")
		_wear(c)
	_tell(c, r, "is there")


## what happens in the week, written down when the first of them does it (`events`: the test's, and whoever wants to ring a bell)
func _tell(c: Dictionary, r: Dictionary, what: String) -> void:
	var o: Dictionary = r["o"]
	var raid := str(o.get("raid", ""))
	if _setting:
		return
	var first := raid == "" and int(c["k"]) == 0 or raid == "great" and Week.rider_no(str(c["role"]), int(c["k"])) == 0 or raid == "small" and int(c["k"]) == 0 or raid == "scouts" and int(c["k"]) == 10 or raid == "toll" and int(c["k"]) == 12
	if not first or not (bool(o.get("come", false)) or bool(o.get("leave", false))):
		return
	events.append({"t": clock_min, "kind": "%s %s %s" % [raid if raid != "" else str(c["role"]), "home" if bool(o.get("come", false)) else "away", what]})
	if events.size() > 200:
		events.pop_front()


# ---------------------------------------------------------------------------------------------- the beasts
## the beasts somebody takes with him: the same way as his, each from where it stands to where it is to stand
func _lead(c: Dictionary, ids: Array, stands: Array) -> void:
	c["lead"] = ids
	var P: Array = c["path"]
	if ids.is_empty() or P.size() < 2:
		return
	var i0 := int(c["via"])
	var i1 := P.size() - 1 if int(c["till"]) < 0 else int(c["till"]) - 1
	var a := float(c["via_m"]) + (P[i0] as Vector3).distance_to(P[i0 + 1])
	for j in ids.size():
		var b: Dictionary = _beast[str(ids[j])]
		var path: Array = [b["at"]]
		var hid: Array = [bool(b["hid"])]
		for i in range(i0 + 1, i1):
			path.append(P[i])
			hid.append(c["path_in"][i])
		var post := str(stands[j]) if j < stands.size() else ""
		path.append(posts[post]["at"] if post != "" else (P[P.size() - 1] as Vector3) + Vector3(1.4 * (j % 5) - 2.8, 0, 2.6 * floorf(j / 5.0)))
		hid.append(post == "")
		var L := 0.0
		for i in path.size() - 1:
			L += (path[i] as Vector3).distance_to(path[i + 1])
		b["path"] = path
		b["path_in"] = hid
		b["len"] = L
		b["seg"] = 0
		b["seg_m"] = 0.0
		b["speed"] = float(c["speed"])
		b["t0"] = float(c["t0"])
		var ahead := (path[0] as Vector3).distance_to(path[1]) - a - GAP_M * (j + 1)
		b["lag"] = maxf(0.0, -ahead)
		b["owe"] = maxf(0.0, ahead)      # (it stood further off than the rope is long: it steps out till it has come up)
		b["state"] = "goes"
		b["post"] = post
		b["led"] = str(c["id"])
		b["ry"] = float(b["yaw"])


func _move_beasts() -> void:
	for b: Dictionary in beasts:
		if str(b["state"]) != "goes":
			continue
		var s := (clock_min - float(b["t0"])) * float(b["speed"]) - float(b["lag"])
		s += clampf(0.3 * s, 0.0, float(b["owe"]))
		if s >= float(b["len"]):
			_stand(b, str(b["post"]))
			_jobs_t = -1.0e9      # (whoever is waiting to unload it need not wait for the list)
			continue
		if s <= 0.0:
			continue
		b["zone"] = ""
		var w := _on_way(b, s)
		b["seg"] = w["i"]
		b["seg_m"] = w["acc"]
		b["at"] = w["at"]
		b["yaw"] = float(w["yaw"])
		b["ry"] = float(w["yaw"])
		b["hid"] = bool(b["path_in"][w["i"]]) and bool(b["path_in"][int(w["i"]) + 1])


# ---------------------------------------------------------------------------------------------- errands: loads and trays
## a way that is on the list, and that can be done before he is wanted elsewhere
func _take_job(c: Dictionary, who: String) -> bool:
	if _setting:
		return false
	if not (c["load"] as Dictionary).is_empty():      # (first what he has already)
		c["plan"] = [["DELIVER", "new", {}]]
		return _errand(c)
	var i := int(c["ai"])
	if who == "water":
		var room := room_for("kitchen", "water")
		for j: Dictionary in jobs:
			if str(j["from"]) == "cistern":
				room -= float(j["load"]["water"])
		var nk := _node_at("kitchen")
		if room < 26.0 or clock_min + (route_m(int(c["at_node"]), _node_at("cistern")) + route_m(_node_at("cistern"), nk)) / walk_m_min * 1.12 + 6.0 > _leave_by(c, i, nk):
			return false
		_job_seq += 1
		var j2 := {"id": _job_seq, "from": "cistern", "to": "kitchen", "load": {"water": 26.0}, "who": ["water"], "role": "", "by": str(c["id"]), "up": false, "t": clock_min}
		jobs.append(j2)
		c["job"] = j2
	else:
		var best := {}
		var bs := INF
		for j: Dictionary in jobs:
			if str(j["by"]) != "" or not who in (j["who"] as Array) or str(j["role"]) != "" and str(j["role"]) != str(c["role"]):
				continue
			var kg := 0.0
			for g: String in j["load"]:
				kg += float(j["load"][g])
			if kg > float(c["hand_kg"]) + 0.01:
				continue
			var na := _node_at(str(j["from"]))
			var nb := _node_at(str(j["to"]))
			var go := (route_m(int(c["at_node"]), na) + route_m(na, nb)) / walk_m_min * 1.12 + 6.0
			if clock_min + go > _leave_by(c, i, nb) + 8.0:
				continue
			var s := float(int(j["id"])) * 0.2 + go * 0.4
			if str(j["from"]).begins_with("beast:"):
				s += -400.0 if (c["lead"] as Array).has(str(j["from"]).substr(6)) else 60.0
			if s < bs:
				bs = s
				best = j
		if best.is_empty():
			return false
		best["by"] = str(c["id"])
		c["job"] = best
	c["plan"] = [["FETCH", str(c["job"]["from"]), {}], ["DELIVER", str(c["job"]["to"]), {}]]
	return _errand(c)


func _node_at(h: String) -> int:
	if h.begins_with("beast:"):
		var b: Dictionary = _beast[h.substr(6)]
		return int(posts[b["post"]]["node"]) if str(b["post"]) != "" else _node_of("road.gone")
	return int(_spot(str(_names(str(HANDS[h][0]))[0]))["node"])


## the next step of an errand. False when there is none he can do
func _errand(c: Dictionary) -> bool:
	var st: Array = (c["plan"] as Array).pop_front()
	var h := str(st[1])
	var s := _by_holder(c, h)
	if s.is_empty():
		if int(c["waited"]) >= 14 or h.begins_with("beast:") and str(_beast[h.substr(6)]["state"]) != "stands":
			_give_up(c, st)
			return false
		(c["plan"] as Array).push_front(st)
		_wait(c, 2.0)
		return true
	c["hand"] = h
	c["step"] = st[2]
	_walk_to(c, s, str(st[0]))
	c["task_end"] = float(c["t1"]) + STAY[str(st[0])]
	return true


## it cannot be done: what he has in his arms goes to the pile of what came in lately; and if there is no getting at that, to the bays, and so on by turns: nobody
## ever puts a load down in a passage
func _give_up(c: Dictionary, st: Array) -> void:
	metrics["given_up"] = int(metrics.get("given_up", 0)) + 1
	jobs.erase(c["job"])
	c["job"] = {}
	c["plan"] = []
	c["waited"] = 0
	if str(st[0]) == "DELIVER" and not (c["load"] as Dictionary).is_empty():
		c["plan"] = [["DELIVER", "new" if str(st[1]) != "new" else "store", {}]]


func _fetch(c: Dictionary) -> void:
	var h := str(c["hand"])
	var st: Dictionary = c["step"]
	if st.has("tray"):
		_lay_tray(c, st["tray"])
		return
	if st.has("down"):      # (nobody goes down empty)
		for g: String in ["gunlocks", "cloth", "powder", "tea"]:
			var over := float(_of(h).get(g, 0.0)) - (4.0 if g == "tea" else 0.0)
			var q := _take(_of(h), g, minf(over, float(c["hand_kg"]) - _m3(c["load"]).x))
			_load_add(c, g, q)
		if (c["load"] as Dictionary).is_empty():
			c["plan"] = []
		return
	var j: Dictionary = c["job"]
	if j.is_empty():
		return
	if h.begins_with("beast:") and str(_beast[h.substr(6)]["state"]) != "stands":      # (it has been led off under his hands)
		_give_up(c, ["FETCH", h, {}])
		return
	var got := 0.0
	var part := {}
	for g: String in j["load"]:
		var q := float(j["load"][g])
		if h == "cistern":
			_book("made", g, q)
		else:
			q = _take(_of(h), g, q)
		_load_add(c, g, q)
		part[g] = q
		got += q
	if got <= 0.0:
		jobs.erase(j)
		c["job"] = {}
		c["plan"] = []
		return
	j["up"] = true
	j["load"] = part
	if h.begins_with("beast:"):
		var b: Dictionary = _beast[h.substr(6)]
		if (b["load"] as Dictionary).is_empty():
			b["bound"] = ""
		_settle(h, "", part)


func _deliver(c: Dictionary) -> void:
	var h := str(c["hand"])
	var st: Dictionary = c["step"]
	if st.has("drop"):
		var T: Dictionary = (c["tray"] as Dictionary).get(h, {})
		for g: String in T:
			var q := _lay(h, g, minf(float(T[g]), float((c["load"] as Dictionary).get(g, 0.0))))
			_take(c["load"], g, q)
			metrics["carried_kg"] = float(metrics["carried_kg"]) + q
		(c["tray"] as Dictionary).erase(h)
		metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
		if (c["tray"] as Dictionary).is_empty():      # (what nobody had room for he eats himself)
			for g: String in (c["load"] as Dictionary).keys():
				_bag_add(c, g, _take(c["load"], g, INF))
		return
	var put := {}
	for g: String in (c["load"] as Dictionary).keys():
		var q := _lay(h, g, float(c["load"][g]))
		_take(c["load"], g, q)
		if q > 0.0:
			put[g] = q
		metrics["carried_kg"] = float(metrics["carried_kg"]) + q
		if float((c["load"] as Dictionary).get(g, 0.0)) < 0.01 and (c["load"] as Dictionary).has(g):
			_bag_add(c, g, _take(c["load"], g, INF))
	metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
	if h.begins_with("beast:"):
		_settle("", h, put)
	jobs.erase(c["job"])
	c["job"] = {}
	if not (c["load"] as Dictionary).is_empty():      # (no room for all of it: on to where there is)
		metrics["turned_away"] = int(metrics.get("turned_away", 0)) + 1
		c["plan"] = [["DELIVER", "new" if h != "new" else "store", {}]] if int(c.get("turned", 0)) < 3 else []
		c["turned"] = int(c.get("turned", 0)) + 1
	else:
		c["turned"] = 0


## a tray: up from the kitchen, one door after another, and at the Purse's something to take down again
func _page(c: Dictionary, drops: Array) -> void:
	c["plan"] = [["FETCH", "kitchen", {"tray": drops}]]
	for d: String in drops:
		(c["plan"] as Array).append(["DELIVER", d, {"drop": true}])
	if drops.has("s3"):
		(c["plan"] as Array).append_array([["FETCH", "s3", {"down": true}], ["DELIVER", "new", {}]])


func _lay_tray(c: Dictionary, drops: Array) -> void:
	var want := {}
	var all := 0.0
	for d: String in drops:
		want[d] = {}
		for g: String in DISH:
			if g == "water":
				continue
			var keep: float = float(DISH[g]) * 3.0 * 3.3 * float(_eaters.get(d, 0)) if d != "mules" else (30.0 if g == "barley" else 0.0)
			var q := clampf(keep - float(_of(d).get(g, 0.0)), 0.0, room_for(d, g))
			want[d][g] = q
			all += q
	var k := minf(1.0, minf(TRAY_KG, float(c["hand_kg"])) / maxf(all, 0.01))
	c["tray"] = {}
	for d: String in drops:
		c["tray"][d] = {}
		for g: String in want[d]:
			var q := _take(_of("kitchen"), g, float(want[d][g]) * k)
			if q > 0.0:
				c["tray"][d][g] = q
				_load_add(c, g, q)


# ---------------------------------------------------------------------------------------------- what is done at a spot, when it is done
func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	match act:
		"EAT":
			_dine(c)
		"RATION":
			_ration(c)
		"FETCH":
			_fetch(c)
		"DELIVER":
			_deliver(c)
		"GIVE":
			for g: String in (c["load"] as Dictionary).keys():
				_take(c["load"], g, _lay("s3", g, float(c["load"][g])))
		"BUY":
			_trinket(c)
		"RANSOM":
			_pay("road:bashi", STRONGBOX, 420.0, "by the month")
		"DRESS":
			c["masked"] = true
			_wear(c)
		"PRAY":
			if str(c["role"]) == "pilgrim" and str(c["on"]).begins_with("kneel"):
				_pay("road:pilgrims", STRONGBOX, 3.0, "in the bowl")
		"MARCH", "ROPE":
			_arrived(c)
	if act in Week.ONCE:
		(c["did"] as Dictionary)[int(c["row"]["id"])] = true
	c["last_done"] = [act, str(c["place"]), clock_min]
	_choose_task(c)


## a meal: out of his own bag, then out of what is kept where he is; in the hall out of the kitchen's pots
func _dine(c: Dictionary) -> void:
	var pid := str(c["place"])
	var feast := bool((c["row"]["o"] as Dictionary).get("feast", false))
	var from: Array = []
	if _eaters.has(pid):
		from.append(_of(pid))
	elif str(places[pid]["zone"]) == "quarters":
		from.append(_of("kitchen"))
	elif pid == "dojo" or pid == "bones" or str(c["role"]) == "ronin":      # (whoever lies there is brought what the wardens have; and a warden takes his bowl where there is room)
		from.append(_of("ron"))
	elif pid == "road.bar":
		for b: Dictionary in beasts:
			if str(b["zone"]) == "gorge" and str(b["state"]) == "stands":
				from.append(b["load"])
	var got := 0.0
	for g: String in DISH:
		var want: float = float(DISH[g]) * (1.8 if feast else 1.0)
		var q := 0.0 if feast else _take(c["bag"], g, want)
		for st: Dictionary in from:
			if q < want - 1e-6 and not (g == "water" and not st.has("water")):
				q += _take(st, g, want - q)
		if g == "water" and q < want - 1e-6:      # (snow, in a pot)
			_book("made", g, want - q)
			q = want
		if q > 0.0:
			_book("consumed", g, q)
		_short(g, want - q)
		if g == "barley":
			got = q
	if got >= 0.08:
		c["last_meal"] = clock_min
		_pack_lunch(c, from)
		needs.call("meal", c, "full")
		metrics["meals"] = int(metrics["meals"]) + 1
	else:
		needs.call("meal", c, "drink")
		metrics["hungry"] = int(metrics["hungry"]) + 1
		(metrics.get_or_add("hungry_at", {}) as Dictionary)[pid] = "%s, day %.2f" % [c["id"], clock_min / 1440.0]


## whoever will sit at his next meals where there is nothing to be had takes them with him
func _pack_lunch(c: Dictionary, from: Array) -> void:
	if from.is_empty() or not bool(c["resident"]):
		return
	var A: Array = c["agenda"]
	var n := 0
	for j in range(int(c["ai"]) + 1, A.size()):
		if str(A[j]["act"]) != "EAT":
			continue
		var w := str(A[j]["at"][0] if A[j]["at"] is Array else A[j]["at"])
		if w == "bed":
			break
		var pid := str(S[_names(w)[0]][0])
		if _eaters.has(pid) or str(places[pid]["zone"]) == "quarters" or pid in ["dojo", "bones"] or n >= 4:
			break
		n += 1
	if n == 0 or float((c["bag"] as Dictionary).get("barley", 0.0)) >= DISH["barley"] * n * 0.98:
		return
	for g: String in DISH:
		if g != "water":
			_bag_add(c, g, _take(from[0], g, float(DISH[g]) * n - float((c["bag"] as Dictionary).get(g, 0.0))))


## what he is given for two days, at the kitchen's hatch; or at the wardens' chest for one
func _ration(c: Dictionary) -> void:
	var pid := "kitchen" if str(places[c["place"]]["zone"]) == "quarters" else "ron"
	var meals := 6.6 if pid == "kitchen" else 3.2
	for g: String in DISH:
		if g == "water" and pid != "kitchen":
			continue
		var q := _take(_of(pid), g, float(DISH[g]) * meals - float((c["bag"] as Dictionary).get(g, 0.0)))
		_bag_add(c, g, q)


## whoever is out of the house eats three times a day as the others do: out of his bag, and when there is nothing in it, out of somebody else's
func _on_the_road(c: Dictionary) -> void:
	var h := _hour_of(clock_min)
	var n := 0 if h < 7.5 else (1 if h < 12.2 else (2 if h < 18.2 else 3))
	var no := int(floorf(clock_min / 1440.0)) * 4 + n
	if n == 0 or int(c.get("ate_no", -1)) == no:
		return
	c["ate_no"] = no
	if clock_min - float(c.get("last_meal", -1.0e9)) < 100.0:
		return
	for g: String in DISH:
		var q := _take(c["bag"], g, float(DISH[g]))
		if q > 0.0:
			_book("consumed", g, q)
	c["last_meal"] = clock_min
	needs.call("meal", c, "full")
	metrics["meals"] = int(metrics["meals"]) + 1


## something small, from a table on Firaiḍē
func _trinket(c: Dictionary) -> void:
	var q := _take(_of("low.market"), "wares", 0.25 + 0.3 * _h(int(c["i"]), int(clock_min), 9))
	if q <= 0.0:
		return
	_book("consumed", "wares", q)
	if bool(c["resident"]):
		_pay(SLEEVES, "road:market", q * float(WORTH["wares"]), "wares")
	metrics["purchases"] = int(metrics["purchases"]) + 1


## a stranger's bundle opened on his table, and what is left of it tied up again
func _lay_out(c: Dictionary) -> void:
	c["mine"] = {}
	for g: String in (c["load"] as Dictionary).keys():
		var q := _lay("low.market", g, float(c["load"][g]))
		_take(c["load"], g, q)
		c["mine"][g] = q


func _pack_up(c: Dictionary) -> void:
	for g: String in (c.get("mine", {}) as Dictionary):
		_load_add(c, g, _take(_of("low.market"), g, float(c["mine"][g])))
	c["mine"] = {}


# ================================================================================================================ the clock
func _slice(dtm: float) -> void:
	clock_min += dtm
	_used_now = false
	_coarse = dtm > 0.4
	_give_way(dtm)
	_nd_acc += dtm
	if _nd_acc >= ND_EVERY:
		var n := 0
		for c: Dictionary in citizens:
			if not bool(c["resident"]):
				continue
			if bool(c["away"]):
				needs.call("advance", c, _nd_acc, "WALK", 0.3, c["rate"])
				_on_the_road(c)
				continue
			n += 1
			var on_way := clock_min < float(c["t1"])
			needs.call("advance", c, _nd_acc, "WALK" if on_way else str(c["act"]), float(c["labour"]) if str(c["act"]) in ["WORK", "TRAIN", "FETCH", "DELIVER"] and not on_way else 0.0, c["rate"])
			if on_way:
				metrics["walk_min"] = float(metrics["walk_min"]) + _nd_acc
		metrics["person_min"] = float(metrics["person_min"]) + _nd_acc * n
		_nd_acc = 0.0
	for c: Dictionary in citizens:
		if clock_min >= float(c["task_end"]):
			_complete(c)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
		_jobs_t = clock_min
	elif clock_min - _jobs_t > 10.0:
		_plan_jobs()
		_jobs_t = clock_min
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_spoil_due = true
		_end_of_day()
	if _spoil_due and not _used_now:
		_spoil_due = false
		_night()
	out = Week.out_at(clock_min)
	_move_beasts()
	_pose_acc += dtm
	_pose_pass(_pose_acc >= POSE_EVERY)


var _jobs_t := -1.0e9


func _give_way(dtm: float) -> void:
	if viewer == Vector3.INF:
		return
	for c: Dictionary in citizens:
		if clock_min >= float(c["t1"]) or bool(c["hid"]) or not (c.get("mv_at") is Vector3):
			continue
		var to: Vector3 = viewer - (c["mv_at"] as Vector3)
		if absf(to.y) > 1.6 or to.length_squared() > 2.0:
			if c.has("gave"):
				c["gave"] = maxf(0.0, float(c["gave"]) - 0.25 * dtm)
				if float(c["gave"]) <= 0.0:
					c.erase("gave")
			continue
		var y := float(c.get("ry", 0.0))
		if to.normalized().dot(Vector3(sin(y), 0, cos(y))) < 0.35 or float(c.get("gave", 0.0)) > 3.6:
			continue
		var was := float(c.get("gave", 0.0))
		c["gave"] = was + dtm
		if was < 1.1 and was + dtm >= 1.1:      # (three seconds and a half: then they say something)
			asked.append(c)
		c["t0"] = float(c["t0"]) + dtm
		c["t1"] = float(c["t1"]) + dtm
		c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 0.05)
		c["waits"] = clock_min
		for id: Variant in c["lead"]:
			if str(_beast[str(id)]["led"]) == str(c["id"]):
				_beast[str(id)]["t0"] = float(_beast[str(id)]["t0"]) + dtm


func is_still() -> bool:
	return false


## the clock set. As far as a day and a quarter ahead everything that happens in between happens; further, or back, everybody is put where the hour has them, and
## what was in somebody's arms is put down
func jump_to(day: float, hour: float) -> void:
	var to := floorf(day) * 1440.0 + hour * 60.0
	if to >= clock_min and to - clock_min < 1800.0:
		step_minutes(to - clock_min)
		return
	for c: Dictionary in citizens:
		for g: String in (c["load"] as Dictionary).keys():
			_put_by(c["load"], g, bool(c["resident"]))
	for b: Dictionary in beasts:
		for g: String in (b["load"] as Dictionary).keys():
			_put_by(b["load"], g, str(b["own"]) == "house")
	clock_min = to
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_jobs_t = clock_min
	_start_day("jump")


func _put_by(from: Dictionary, g: String, ours: bool) -> void:
	var kg := _take(from, g, INF)
	if ours:
		for h: String in ["new", "store", "kitchen"]:
			kg -= _lay(h, g, kg)
	if kg > 0.0:
		_book("exported", g, kg)


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	if eye == Vector3.INF and viewer_pos != Vector3.INF:      # (as long as nobody looks, whoever sweeps or keeps watch is held to be at the one end of his beat)
		for c: Dictionary in citizens:
			if (c["what"] as Dictionary).has("path"):
				c["mv_warp"] = "eye"
	eye = viewer_pos
	var target: float = day * 1440.0 + hour * 60.0
	var was := clock_min
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - was) > 1e-7
	if time_moves and dt > 1e-4 and clock_min - was < 5.0:
		_mps = lerpf(_mps, (clock_min - was) / dt, 0.1)
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0


# ================================================================================================================ where they are drawn
func _want_pos(c: Dictionary) -> Dictionary:
	if clock_min < float(c["t1"]) and (c["path"] as Array).size() >= 2:
		return super._want_pos(c)
	var w := {"at": c["spot"] if not (c["what"] as Dictionary).has("at") or str(c["act"]) == "WAIT" else c["what"]["at"], "yaw": float(c["spot_yaw"]), "moving": false, "hid": bool(c["away"])}
	if (c["what"] as Dictionary).has("path") and eye != Vector3.INF and str(c["act"]) != "WAIT":
		_beat(c, w)
	return w


## up and down his beat, with a rest at each end of it; or, for the eight at the wheel, once round at dusk and all together
func _beat(c: Dictionary, w: Dictionary) -> void:
	var P: PackedVector3Array = c["what"]["path"]
	var L := 0.0
	for i in P.size() - 1:
		L += P[i].distance_to(P[i + 1])
	var s := 0.0
	var back := false
	var sweeps: bool = str(c["what"].get("do", "")) == "sweep"
	if bool(c["what"].get("loop", false)):
		var f := clampf((_hour_of(clock_min) - 18.75) / 0.33, 0.0, 1.0)
		w["moving"] = f > 0.0 and f < 1.0
		s = f * L
	elif int(c["what"].get("rounds", 0)) > 0:      # (so many times round it, and then he stands where he began)
		s = (clock_min - float(c["t1"])) * walk_m_min
		w["moving"] = s < L * int(c["what"]["rounds"])
		s = fposmod(s, L) if bool(w["moving"]) else 0.0
	elif sweeps:
		var go := STROKE.y / (walk_m_min * 0.8)
		var n := ceili(L / STROKE.y)
		var T := n * (STROKE.x + go) + 2.2
		var u := fposmod(clock_min - float(c["t1"]), 2.0 * T)
		back = u > T
		u = u - T if back else u
		var k := floorf(u / (STROKE.x + go))
		var f := clampf((u - k * (STROKE.x + go) - STROKE.x) / go, 0.0, 1.0)
		w["moving"] = k < n and f > 0.0
		s = clampf((k + f) * STROKE.y, 0.02, L - 0.02)
		if back:
			s = L - s
	else:
		var v := walk_m_min * BEAT_K
		var T := L / v + 2.2
		var u := fposmod(clock_min - float(c["t1"]), 2.0 * T)
		back = u > T
		u = u - T if back else u
		w["moving"] = u < L / v
		s = minf(u * v, L)
		if back:
			s = L - s
	var acc := 0.0
	for i in P.size() - 1:
		var l := P[i].distance_to(P[i + 1])
		if acc + l >= s or i == P.size() - 2:
			w["at"] = P[i].lerp(P[i + 1], clampf((s - acc) / maxf(l, 1e-6), 0.0, 1.0))
			if bool(w["moving"]) or sweeps:
				var d := (P[i + 1] - P[i]) * (-1.0 if back else 1.0)
				w["yaw"] = atan2(d.x, d.z)
			elif s > 0.01 or back:
				w["yaw"] = float(c.get("ry", w["yaw"]))
			return
		acc += l


## the one place a drawn position is written. Whoever stands still is not written again until he moves; near ones each frame, the others four times a minute
func _pose_pass(all: bool) -> void:
	if all:
		_pose_acc = 0.0
	for c: Dictionary in citizens:
		if bool(c.get("posed", false)):
			continue
		if not all and c.get("mv_at") is Vector3 and not c.has("mv_warp") and (eye == Vector3.INF or eye.distance_squared_to(c["mv_at"]) > SEEN_M * SEEN_M):
			continue
		var w := _want_pos(c)
		var r: Dictionary = KMover.follow(c, w["at"], clock_min, float(c["speed"]), mover_book)
		var q: Vector3 = c["mv_at"]
		var foot := bool(w["moving"]) or float(r["short_m"]) > 0.05
		c["ry"] = float(w["yaw"])
		c["hid"] = bool(w["hid"])
		c["on_foot"] = foot
		var cp: Dictionary = c["cp"]
		cp["pos"] = Vector2(q.x, q.z)
		cp["pos3"] = q
		cp["yaw"] = float(w["yaw"])
		cp["moving"] = foot
		cp["drawn"] = not bool(w["hid"])
		c["posed"] = not foot and clock_min >= float(c["t1"]) and not (c["what"] as Dictionary).has("path")
	if all:
		metrics["mover"] = KMover.report(mover_book)


## where somebody is drawn. (The same record each time: a dozen doors ask after everybody, five times a second)
func citizen_pos(c: Dictionary) -> Dictionary:
	return c["cp"]


# ================================================================================================================ what is asked of it
## whoever of a role is in the house or on its road just now
func here(role: String) -> Array:
	return citizens.filter(func(c: Dictionary) -> bool: return str(c["role"]) == role and not bool(c["away"]))


## the longest way anybody has in his week: from the last bend of the road to the Hand's door, at a guest's pace
func longest_walk() -> float:
	var m := 0.0
	for q: Array in [["road.gone", "s7", 1.0], ["road.gone", "s5", 1.0], ["road.gone", "low.heap", 1.12], ["road.gone", "low.unload", 1.12], ["deep", "s9", 1.0], ["road.gone", "kora", 1.0], ["road.gone", "mules", 1.12]]:
		m = maxf(m, walk_min(q[0], q[1]) * float(q[2]))
	return m + 12.0


func seat_report() -> Dictionary:
	var wrong: Array = []
	var sat := 0
	for c: Dictionary in citizens:
		if c.has("stand"):
			sat += 1
			if str((places[c["stand"][0]]["taken"] as Dictionary).get(c["stand"][1], "")) != str(c["id"]):
				wrong.append(str(c["id"]))
	return {"wrong": wrong, "sat": sat, "audit": []}


func describe(c: Dictionary) -> Array:
	var key := "%d %s %s %s" % [int(clock_min), c["act"], c["on"], bool((c["cp"] as Dictionary).get("moving", false))]
	if str(c.get("said_at", "")) != key:      # (the outlines ask for it every frame)
		c["said_at"] = key
		c["said"] = (load(Says) as GDScript).call("describe", self, c)
	return c["said"]


func known(who: Dictionary, host: Node) -> String:
	return str((load(Says) as GDScript).call("known", self, who, host))


func hud_line() -> String:
	var hap := 0.0
	var n := 0
	for c: Dictionary in citizens:
		if bool(c["resident"]) and not bool(c["away"]):
			hap += float(needs.call("happiness", c, clock_min))
			n += 1
	return "%d in the house, %d strangers; %.0f%% of their time on foot; %d loads carried, %.0f kg; content %.0f" % [n, citizens.filter(func(c: Dictionary) -> bool: return not bool(c["resident"]) and not bool(c["away"])).size(),
		100.0 * float(metrics["walk_min"]) / maxf(1.0, float(metrics["person_min"])), int(metrics["carried_loads"]), float(metrics["carried_kg"]), hap / maxf(1.0, n)]


# ================================================================================================================ dressed bodies out of the shared pool
func _tier_of(c: Dictionary) -> String:
	if c.has("as"):
		return "bf11_shadow_pilgrim"
	if c.has("masked"):
		return "boss_shadow_abbot_bf11"
	return str(c["tier"])


## what he would hang in the pool as. (The clothes are looked up once, and again when he changes them)
func _group_of(c: Dictionary) -> String:
	var tier := _tier_of(c)
	if str(c.get("g_tier", "")) != tier:
		c["g_tier"] = tier
		c["g"] = Bodies.group("bandits" if tier.begins_with("bf11") or tier.begins_with("boss_") else str(c["people"]), tier, str(c["body"]))
	return c["g"]


func _configure_pool() -> void:
	if crowd == null:
		return
	KCharFigure.mips = true      # (his mask is lacquer, and by the fire at the Turning it was a cloud of sparks instead of a face: smaller copies of its textures,
	KCharFigure.coat = 0.0       # and no clear coat, which the engine draws as a mirror whatever one asks for)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("carry_props", true)
	crowd.set("far_mesh_dist", BODY_FAR_M)
	crowd.set("cull_dist", BODY_M * 2.0)
	crowd.set("cloth_max", CLOTH)
	crowd.set("near_ik_max", 10)
	while _grow():
		pass


## one more body for whichever kind of person is shortest of them, of those who are in the house or on its road: so whoever comes up the gorge is dressed while he is
## still a long way down it, and nobody pays for the clothes of people who come on another day. -> whether there was anybody to dress
func _grow() -> bool:
	var specs: Array = crowd.get("spawn_specs")
	if specs.size() >= BODIES_MAX:
		return false
	var n := {}
	for c: Dictionary in citizens:
		if bool(c["away"]):
			continue
		var g := _group_of(c)
		if g != "":
			n[g] = int(n.get(g, 0)) + 1
		if str(c["role"]) == "abbot":      # (his other clothes)
			var m := Bodies.group("bandits", "boss_shadow_abbot_bf11", str(c["body"]))
			if m != "":
				n[m] = 1
	var have := {}
	for i: int in _pool_groups:
		have[_pool_groups[i]] = int(have.get(_pool_groups[i], 0)) + 1
	var best := ""
	var lack := 0.0
	for g: String in n:
		var l := 1.0 - float(have.get(g, 0)) / float(clampi(ceili(float(n[g]) * 0.45), 1, 5))
		if l > lack + 1e-6:
			best = g
			lack = l
	if best == "":
		return false
	_pool_groups[specs.size()] = best
	specs.append(Bodies.spec(best, specs.size(), 7100 + specs.size() * 37))
	return true


## WHO SOMEBODY IS (krator/sim/town/kperson.gd): one record for good, out of his id. Whichever body he is given is dressed by it, in what he wears just now (the lord's
## mask is another set of clothes, and he the same man under it). The bodies used to keep the face of their number, and whoever came back came back as another
const KPerson := preload("res://krator/sim/town/kperson.gd")
func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	return KPerson.of("black_ninth", {"id": str(c["id"]), "name": str(c["name"]), "people": str(c["people"]), "tier": str(c["tier"]), "body": str(c["body"]), "age": str(c["age"])})


func _look_of(who: String) -> Dictionary:
	var c := _cit(who.get_slice("|", 0))
	if c.is_empty():
		return {}
	var out := KPerson.look(person(int(c["i"])))
	out["people"] = who.get_slice("|", 1)
	out["tier"] = who.get_slice("|", 2)
	out["body"] = who.get_slice("|", 3)
	out["hold"] = Bodies.in_hand(str(out["tier"]))
	return out


## who has a body just now, and what each of them does with it. The nearest get one, and keep it for as long as they are among the nearest
func _update_embodiment(viewer_at: Vector3, dt: float, reassign := false) -> void:
	pool_shades = 0
	if crowd == null:
		return
	var npcs: Array = crowd.get("npcs")
	var st: Dictionary = folk.get("_st") if folk != null else {}
	if reassign:
		_grow()
		_who_is_dressed(viewer_at, npcs.size(), st)
	_slot_to_cit = {}
	var shown: Dictionary = crowd.call("stand_for", _dealt, _look_of)
	for i: int in shown:
		_slot_to_cit[i] = str(shown[i]).get_slice("|", 0)      # (whoever is not dressed yet is drawn by bn_folk.gd for as long)
	var near: Array = []
	for i: int in _slot_to_cit.keys():
		var id := str(_slot_to_cit[i])
		if i >= npcs.size() or not st.has(id):
			_slot_to_cit.erase(i)      # (he has lain down, or gone into a room that is not drawn)
			_dealt.erase(i)
			continue
		var e: Dictionary = npcs[i]
		var c := _cit(id)
		var s: Dictionary = st[id]
		var up: Dictionary = (folk.get("beasts") as Object).call("saddle", c) if folk.get("beasts") != null and not (c["lead"] as Array).is_empty() else {}
		var q := Bodies.pose(c, s, clock_min, 0 if up.is_empty() else (2 if time_moves else 1))
		e["exact_y"] = true
		e["world_pos"] = q[2]
		e["yaw"] = float(s["yaw"])
		e["moving"] = bool((c["cp"] as Dictionary)["moving"]) and time_moves and up.is_empty() and absf(float(s["pose"])) < 0.5
		var pl: AnimationPlayer = (e["fig"] as Object).get("player")      # (a clip that is not in this checkout: he stands still, and does not walk on the spot)
		e["idle_clip"] = q[0] if pl == null or pl.has_animation(q[0]) else "idle"
		var go: String = q[1] if clock_min >= float(c["hurt"]) or q[1] != "walk" else "walk_limp"
		e["move_clip"] = go if pl == null or pl.has_animation(go) else "walk"
		e["walk_speed"] = clampf(float(c["speed"]) * _mps, 0.7, 2.6)
		e["carry"] = q[3]
		near.append([(q[2] as Vector3).distance_to(viewer_at), e, str(s["zone"])])
	near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for j in near.size():
		_lit(near[j][1], j < BODY_SHADES and float(near[j][0]) < 28.0 and (folk == null or bool(folk.call("same_floor", str(near[j][2])))), float(near[j][0]) <= 28.0, int(folk.call("round_him", str(near[j][2]))) if folk != null else PEOPLE)
	pool_shades = mini(near.size(), BODY_SHADES)
	crowd.call("step_external_pool", dt, viewer_at, _slot_to_cit)


func _who_is_dressed(viewer_at: Vector3, made: int, st: Dictionary) -> void:
	var was := {}
	for i: int in _dealt:
		was[_dealt[i]] = true
	var near: Array = []
	for c: Dictionary in citizens:
		if not bool((c["cp"] as Dictionary)["drawn"]) or not st.has(c["id"]):
			continue
		var d := ((c["cp"] as Dictionary)["pos3"] as Vector3).distance_to(viewer_at)
		if d >= BODY_M + 4.0:
			continue
		var g := _group_of(c)
		var who := "%s|%s" % [c["id"], g]
		if g != "" and (d < BODY_M or was.has(who)):
			near.append([d, who])
	near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	_dealt = crowd.call("deal", _dealt, near, range(made))
	metrics["rigged"] = _dealt.size()


## on the people's own layer, and with a shadow only if he is one of the nearest: a shadow that moves has every lamp in reach drawn again. (The crowd gives one to
## everybody within twenty-eight metres; it is told that it has done so already)
func _lit(e: Dictionary, shade: bool, theirs: bool, on: int) -> void:
	if not e.has("bn_free"):      # (the crowd gives each of them a capsule to be spoken to by, which stands on where they were when they are put away. This house's people have bodies already: bn_folk.gd)
		e["bn_free"] = true
		var hit := (e["actor"] as Node).get_node_or_null("TalkHitbox") as CollisionObject3D
		if hit != null:
			hit.collision_layer = 0
			hit.collision_mask = 0
	var fig: Object = e["fig"]
	var key := "%s %d %s %s %s %s" % [shade, on, e.get("carry_shown", ""), e.get("far_on", false), e.get("mid_on", false), e.get("who", "")]
	if str(e.get("bn_lit", "")) != key:
		e["bn_lit"] = key
		fig.set("_shadow_casting", not shade)
		fig.call("set_shadow_casting", shade)
		for m: Node in (e["actor"] as Node3D).find_children("*", "GeometryInstance3D", true, false):
			(m as GeometryInstance3D).layers = on
			if not shade:
				(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fig.set("_shadow_casting", theirs)
