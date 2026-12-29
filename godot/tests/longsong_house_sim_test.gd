extends SceneTree
## The people of Longsong tried (headless, without the building: their ways are data, longsong/data/walk.json):
##   python3 tools/harness.py lock --desc "longsong: the test of its people" --priority --lane auto --stall 20 -- godot --headless --path godot --script res://tests/longsong_house_sim_test.gd
## It walks the first eight days of a season a minute at a time (day 0 is the Mande of the tithe, days 4 to 7 the Gifts), skips to the next season's Gifts and walks
## those, skips to the end of a month, and goes through a year in weeks. What it says is read off the people and the stores, not off what ls_sim_week.gd meant.
##   -- --days=30        walks thirty days instead of eight
##   -- --week           the first part only
##   -- --bad=<fault>    puts one fault in (FAULTS), or several (a+b), and must then see it: the lines named beside it have to fail. --bad=list names them, --bad=all takes
##                       all of them in three walks (TOGETHER: those that do not get in each other's way go together)
const KResult := preload("res://tests/kresult.gd")
const House := preload("res://longsong/ls_plan.gd")
const Week := preload("res://longsong/ls_sim_week.gd")
const Goods := preload("res://longsong/ls_sim_goods.gd")
const Plan := preload("res://longsong/ls_sim_plan.gd")
const D := "res://longsong/"
const DAY := 1440
const NAMES := ["Mande", "Tyusde", "Vensde", "Tarsde", "Firaide", "Saarde", "Sande"]
const SEATED := ["table", "table.g"]
const CUSHIONS := ["cushion", "cushion.n", "cushion.g", "bench.e"]

## a room's ring, and who may be in it, said again here: the walk web has its own
const RING_OF := {"monk": 3, "novice": 2, "elder": 4, "operative": 4, "master": 4, "keeper": 5, "warden": 3, "servant": 2, "artisan": 2, "scholar": 1, "trader": 1,
	"pilgrim": 1, "guest": 1, "envoy": 1, "carter": 1, "villager": 1, "child": 1, "caravan": 1}
## ... and who may be higher by what they do there: the attendants of the treasury, the still sitters, three clerks who read what is not read out, the Clerk from the Pile
const BY_CALLING := {"attendant": 4, "still sitter": 4, "clerk": 4}
## ... and the rooms the lay go through with a load though they lie behind the third ropes
const LAY_ROOMS := ["run.red", "abb.pantry"]

## the shops of the house, each with the hours it is open; none of them on a Tarsde
const SHOPS := {"read": 40, "mend": 8, "grind": 1, "bind": 5, "seals": 1, "kiln": 1, "press": 8, "looms": 2, "smith": 2, "wood": 2, "blocks": 3, "wash": 2, "sort": 3, "cook": 6, "han.cook": 1, "lamp.room": 2}
const OPEN_HOURS := [[450, 660], [885, 945]]

## fault -> the lines that must see it
const FAULTS := {
	"no third sitting": ["the Table on an ordinary day"],
	"no evening bowl": ["everybody is fed"],
	"tired feet": ["on their feet"],
	"a pilgrim among the tribes": ["nobody behind a rope that is not theirs"],
	"a keeper asleep": ["two keepers at the wheel"],
	"an open gate": ["a warden at the gate"],
	"late sleepers": ["the cushions at the Opening", "the cushions at the Closing"],
	"arms on a Firaide": ["arms on Vensde and on no other day"],
	"a word on Tarsde": ["no word on Tarsde"],
	"a shop on Tarsde": ["no shop on Tarsde"],
	"a lost sack": ["the tithe", "the ledger over a month"],
	"a false coin": ["the accounts over a month"],
	"a Gift on a Vensde": ["the Gifts of the first week"],
	"seventeen packs": ["eighteen packs at the crown"],
	"two on one spot": ["nobody stands on another"],
	"a leap": ["nobody jumps"],
	"a poor harvest": ["the barn through a year"],
	"cold shops": ["no shop stands empty"],
	"an empty line": ["a hundred at the brass line"],
	"no Council": ["ten of eleven at the Council"],
}

## what can be walked in one go: [the faults, how many days, all of it or the first part only]
const TOGETHER := [
	[["a pilgrim among the tribes", "a keeper asleep", "an open gate", "late sleepers", "arms on a Firaide", "a word on Tarsde", "a shop on Tarsde", "a Gift on a Vensde", "seventeen packs", "two on one spot", "a leap",
		"cold shops", "an empty line", "no Council"], 8, false],
	[["no third sitting", "tired feet"], 3, false],
	[["a lost sack", "a false coin", "a poor harvest", "no evening bowl"], 8, true]]

var R: KResult
var args := PackedStringArray()
var bad := PackedStringArray()     # the faults of this walk
var walks := 8                     # days
var whole := true                  # ... and the season, the month and the year after them
var sim: Node3D
var P: RefCounted
var W: RefCounted
var G: RefCounted
var people: Array = []
var ring := {}                     # room -> its ring
var ms_worst := 0.0
var ms_all := 0.0
var ms_slow := 0
var ms_n := 0
var O := {}                        # what was seen: see _nothing_yet


## a week with a fault in it
class Spoiled extends "res://longsong/ls_sim_week.gd":
	var faults := PackedStringArray()

	func blocks(i: int, d: int) -> Array:
		var L: Array = super.blocks(i, d)
		var c: Dictionary = people[i]
		var out: Array = []
		for q: Array in L:
			var b := q.duplicate()
			var h := posmod(int(b[AT]), DAY)
			var gone := false
			for fault: String in faults:
				match fault:
					"no third sitting":
						if b[KEY] == "table" and h >= 800 and h < 860:
							b[KEY] = "han.eat"
							b[SEAT] = -1
					"no evening bowl":
						if c["role"] == "elder" and int(b[HOW]) & EATS and h > 900:
							b[HOW] = 0
							b[ACT] = "SIT"
					"a pilgrim among the tribes":
						if c["role"] == "pilgrim" and int(c["k"]) < 4 and b[KEY] == "wheels":
							b[KEY] = "peoples"
							b[ACT] = "STUDY"
							b[SEAT] = -1
					"a keeper asleep":
						if b[KEY] == "wheel" and int(c["k"]) % 3 == 1 and posmod(d, 7) == 1:
							gone = true
					"an open gate":
						if b[KEY] == "gate" and posmod(d, 7) == 1:
							gone = true
					"late sleepers":
						if b[KEY] in ["cushion", "cushion.n", "cushion.g", "bench.e"] and i % 3 == 0:
							gone = true
					"arms on a Firaide":
						if posmod(d, 7) == 4 and b[KEY] == "floor":
							b[KEY] = "ring"
							b[SEAT] = -1
					"a word on Tarsde":
						if posmod(d, 7) == 3 and c["role"] == "warden" and b[KEY] == "gate":
							b[ACT] = "TALK"
					"a shop on Tarsde":
						if posmod(d, 7) == 3 and c["calling"] == "printer" and h > 390 and h < 660:
							b[KEY] = "press"
							b[ACT] = "WORK"
							b[SEAT] = -1
					"seventeen packs":
						if b[WHY] == "the Putting Back" and b[KEY] == "crown" and int(c["k"]) % 18 == 4:
							gone = true
					"cold shops":
						if b[KEY] in ["press", "bind"] and posmod(d, 7) == 1:
							gone = true
					"an empty line":
						if b[KEY] == "brass" and i % 2 == 0:
							gone = true
					"no Council":
						if b[KEY] == "council" and i % 2 == 0:
							gone = true
			if not gone:
				out.append(b)
		return out


func _initialize() -> void:
	args = OS.get_cmdline_user_args()
	var asked := ""
	for a: String in args:
		if a.begins_with("--bad="):
			asked = a.trim_prefix("--bad=")
		if a.begins_with("--days="):
			walks = int(a.trim_prefix("--days="))
	whole = not args.has("--week")
	if asked == "list":
		for f: String in FAULTS:
			print("%s: %s" % [f, ", ".join(PackedStringArray(FAULTS[f] as Array))])
		quit(0)
		return
	for r: Dictionary in House.rooms():
		ring[r["id"]] = int(r["ring"])
	if asked == "":
		R = KResult.new("longsong_house_sim_test")
		if not R.need_file(D + "data/walk.json", "godot/longsong/tools/sim_export.gd makes it"):
			R.finish(self)
			return
		_try()
		R.finish(self)
		return
	# the test of the test: a fault goes in, and the line it is meant for has to see it
	var T := KResult.new("longsong_house_sim_test, faults")
	for g: Array in (TOGETHER if asked == "all" else [[Array(asked.split("+")), walks, whole]]):
		bad = PackedStringArray()
		for f: String in g[0]:
			if T.need(FAULTS.has(f), "there is no fault called %s (--bad=list)" % f):
				bad.append(f)
		if bad.is_empty():
			continue
		walks = g[1]
		whole = g[2]
		R = KResult.new("with " + ", ".join(bad))
		R.quiet_passes = true
		_try()
		for f: String in bad:
			var missed := PackedStringArray()
			for l: String in FAULTS[f]:
				if not R.failures.has(l) and (whole or not l.contains("over a month")):
					missed.append(l)
			T.ok("seen, " + f, missed.is_empty(), "%s failed%s" % [", ".join(PackedStringArray(FAULTS[f] as Array)), "" if missed.is_empty() else ", or should have: " + ", ".join(missed)])
	T.finish(self)


func _days() -> int:
	return walks


func _try() -> void:
	_nothing_yet()
	P = (load(D + "ls_sim_plan.gd") as GDScript).call("make")
	if not bad.is_empty():
		var w := Spoiled.new()
		w.faults = bad
		P.set_meta("week", w)
	sim = (load(D + "ls_sim_layer.gd") as GDScript).new()
	sim.call("setup_simulation", P, 0.0, 8.4, null)
	W = sim.get("W")
	G = sim.get("G")
	people = sim.get("citizens")
	if not R.need(G != null, "the goods did not load"):
		return
	if bad.has("a pilgrim among the tribes"):
		for c: Dictionary in people:
			if c["role"] == "pilgrim" and int(c["k"]) < 4:
				c["trust"] = 4
	if bad.has("tired feet"):
		sim.set("_mpm", 2.4)
	if bad.has("no evening bowl"):      # (... and nobody notices how long it has been: else they find a handful in the sleeve)
		(sim.get("_pol") as Dictionary)["hungry_min"] = 99999.0
	var barley0 := _barley()
	_walk(0, 504, _days())
	_judge_week(barley0)
	if whole:
		_the_next_season()
		_judge_month()
		_judge_year()
	sim.free()


func _nothing_yet() -> void:
	O = {"table": {}, "wheel": [9, ""], "wheel_gaps": 0, "gate": [9, ""], "gate_gaps": 0, "open": {}, "close": {}, "brass": {}, "show": {}, "ring_else": {}, "talk": [0, ""], "shop": [0, ""], "still": {}, "council": {}, "debate": {},
		"jumps": [0, ""], "stack": [0, {}], "rings": [0, {}], "unfed": [0, ""], "meals": {}, "shops": {}, "beds": [0, ""], "stall": {}, "home": {}, "barley": {}, "seats": [0, ""], "observers": {}, "read": [0, 0], "read_still": 0, "horns": {}, "shut": {}}
	ms_worst = 0.0
	ms_all = 0.0
	ms_slow = 0
	ms_n = 0


# ================================================================================================================ walking, and looking
var _at := PackedVector3Array()    # where everybody was a minute ago
var _seen := PackedByteArray()     # ... and whether they were to be seen
var _fed := PackedInt32Array()     # the end of the last bowl, or of the last sleep
var _ate := PackedInt32Array()     # bowls so far, when the day began
var _full := PackedByteArray()     # in the house since the day began
var _t0 := PackedFloat32Array()    # when the way they are on began


func _walk(d0: int, m0: int, days: int) -> void:
	var n := people.size()
	_at.resize(n)
	_seen.resize(n)
	_fed.resize(n)
	_ate.resize(n)
	_full.resize(n)
	_t0.resize(n)
	for i in n:
		var c: Dictionary = people[i]
		_seen[i] = 0
		_fed[i] = d0 * DAY + m0
		_ate[i] = c["meals"]
		_full[i] = 1 if m0 < 200 else 0
		_t0[i] = -1.0
		(sim.get("follow") as Dictionary)[i] = []
	for m in range(d0 * DAY + m0 + 1, (d0 + days) * DAY + 1):
		_harm(m)
		var a := int((sim.get("metrics") as Dictionary)["tick_us"])      # (the minute itself. What is looked for in the forty frames between two minutes is timed a frame at a time, below)
		sim.call("step_minutes", 1.0)
		var ms := (int((sim.get("metrics") as Dictionary)["tick_us"]) - a) / 1000.0
		ms_worst = maxf(ms_worst, ms)
		ms_all += ms
		ms_n += 1
		if ms > 12.0:
			ms_slow += 1
		_look(m)
		if m % DAY == 0:      # (what everybody did today is kept until tomorrow, for the lines below that ask who)
			for i in n:
				var f: Array = (sim.get("follow") as Dictionary)[i]
				if f.size() > 10:
					(sim.get("follow") as Dictionary)[i] = f.slice(f.size() - 10)


## the last things somebody did: when they set out, when they were there, where, what
func _story(i: int) -> String:
	var f: Array = (sim.get("follow") as Dictionary).get(i, [])
	var out := PackedStringArray()
	for q: Array in f.slice(maxi(0, f.size() - 7)):
		out.append("%s to %s %s %s" % [_stamp(int(q[0])), _stamp(int(q[1])), q[2], q[3]])
	return " / ".join(out)


## the faults that are not the week's
func _harm(m: int) -> void:
	for f: String in bad:
		_harmed(f, m)


func _harmed(f: String, m: int) -> void:
	match f:
		"a lost sack":
			if m == (7 if walks > 7 else 0) * DAY + 700:
				(G.get("stores")["tit.bin"]["stock"] as Dictionary)["barley"] = float(G.call("_stock", "tit.bin", "barley")) - 50.0
		"a false coin":
			if m == 700:
				var a: Dictionary = (G.get("km") as RefCounted).call("acct", Goods.TREASURY)
				a["balance"] = int(a["balance"]) + 100
		"a Gift on a Vensde":
			if m == 2 * DAY + 700:
				G.call("_gift", "in", "gold", 1.0)
		"two on one spot":
			if m % DAY == 600:
				var last: Dictionary = {}
				for c: Dictionary in people:
					if int(c["st"]) == 0 and not c["hid"] and int(c["seat"]) >= 0:
						if not last.is_empty() and last["cur"][2] == c["cur"][2]:
							c["at"] = last["at"]
							c["mv_at"] = last["at"]
							break
						last = c
		"a leap":
			if m == DAY + 600:
				for c: Dictionary in people:
					if int(c["st"]) == 0 and not c["hid"]:
						c["mv_at"] = (c["mv_at"] as Vector3) + Vector3(60, 0, 0)
						c["pose"]["pos3"] = c["mv_at"]
						break
		"a poor harvest":
			if m == 700:
				var had: float = G.call("_stock", "tit.bin", "barley")
				G.call("_take", "tit.bin", "barley", had * 0.8)
				G.call("_book", "stolen", "barley", had * 0.8)


func _stamp(m: int) -> String:
	return "day %d %02d:%02d" % [floori(m / float(DAY)), (m / 60) % 24, m % 60]


func _look(m: int) -> void:
	var d := floori(m / float(DAY))
	var h := m % DAY
	var wd := posmod(d, 7)
	var at := {}
	var mpm: float = sim.get("_mpm")
	var talk := 0
	var works := 0
	var who := ""
	var kids := 0
	for c: Dictionary in people:
		var i: int = c["i"]
		if c["away"]:
			_seen[i] = 0
			_full[i] = 0
			_fed[i] = m
			continue
		var st: int = c["st"]
		var cur: Array = c["cur"]
		var act: String = c["act"]
		var key: String = cur[2]
		var p: Vector3 = (sim.call("citizen_pos", c) as Dictionary)["pos3"]
		if st == 0:
			at[key] = int(at.get(key, 0)) + 1
			if act == "EAT" and key in SEATED and h >= 680 and h <= 880 and not c["guest"]:
				if not (O["table"] as Dictionary).has(d):
					O["table"][d] = {}
				O["table"][d][i] = true
			if wd == 3 and h > 372 and h < 1140 and not c["ward"]:
				if act in ["TALK", "DEBATE"]:
					talk += 1
					who = "%s at %s" % [c["id"], key]
				elif act == "WORK" and SHOPS.has(key) and key not in ["cook", "han.cook", "lamp.room"]:
					works += 1
					who = "%s at %s" % [c["id"], key]
			if key in ["tiers", "paving"] and c["role"] == "child":
				kids += 1
			if act == "SLEEP" and not c["hid"] and p.distance_to(c["bed"]) > 1.5 and key != "sickbed":
				O["beds"] = [int(O["beds"][0]) + 1, "%s, %s" % [c["id"], _stamp(m)]]
		# a bowl, and how long since
		if act == "SLEEP" or c["guest"]:
			_fed[i] = m
		elif int(c["meals"]) != _ate[i] + int(c.get("t_ate", 0)):
			c["t_ate"] = int(c["meals"]) - _ate[i]
			_fed[i] = m
		elif m - _fed[i] > int(O["unfed"][0]):
			O["unfed"] = [m - _fed[i], "%s, %s, at %s%s" % [c["id"], _stamp(m), key if st == 0 else "the way to " + str((c["nx"] as Array)[2] if c["nx"] is Array else "?"), "" if m - _fed[i] < 421 else "; " + _story(i)]]
		# where one was a minute ago
		var here := not bool(c["hid"])
		if here and _seen[i] == 1:
			var far := p.distance_to(_at[i])
			if far > maxf(mpm, float(c.get("pace", 0.0))) * 1.25 + 3.0:
				O["jumps"] = [int(O["jumps"][0]) + 1, "%s %.0f m to %s, %s" % [c["id"], far, key, _stamp(m)]]
		_at[i] = p
		_seen[i] = 1 if here else 0
		# whose ropes one is behind
		if st == 1 and float(c["t0"]) != _t0[i]:
			_t0[i] = c["t0"]
			_on_the_way(c, m)
		elif st == 0 and (m + i) % 15 == 0 and int(c["node"]) >= 0:
			_in_a_room(c, (sim.get("walk").get("room") as PackedStringArray)[int(c["node"])], m)
	# the posts: whoever stands within a few steps and is there for it (two who take over from one another are both there)
	var w := _at_post("wheel", ["keeper", "elder"])
	if m > 510 and w < 2:
		O["wheel_gaps"] += 1
	if m > 510 and w < int(O["wheel"][0]):
		O["wheel"] = [w, _stamp(m)]
	var g := _at_post("gate", ["warden"])
	if m > 510 and g < 1:
		O["gate_gaps"] += 1
	if m > 510 and g < int(O["gate"][0]):
		O["gate"] = [g, _stamp(m)]
	var on_cushions := 0
	for k: String in CUSHIONS:
		on_cushions += int(at.get(k, 0))
	if h == 330:
		O["open"][d] = on_cushions
	elif h == 1165:
		O["close"][d] = on_cushions
	elif h == 722:
		O["brass"][d] = int(at.get("brass", 0))
	if h == 900 and wd == 1:
		O["debate"][d] = [int(at.get("pairs", 0)) + int(at.get("circles", 0)), int(at.get("undecided", 0)), int(at.get("deb.bench", 0))]
	if h == 900 and wd == 2:
		O["show"][d] = [int(at.get("ring", 0)), int(at.get("masters", 0)), int(at.get("tiers", 0)) + int(at.get("paving", 0)), kids]
	elif wd != 2 and int(at.get("ring", 0)) > 4:
		O["ring_else"][d] = maxi(int(O["ring_else"].get(d, 0)), int(at["ring"]))
	if wd == 4:
		O["council"][d] = maxi(int(O["council"].get(d, 0)), int(at.get("council", 0)))
	if h == 640:
		O["observers"][d] = int(at.get("watch.east", 0))
	if h == 600 or h == 930:
		O["stall"][d] = bool(O["stall"].get(d, false)) or not (sim.call("shop_record") as Dictionary).is_empty()
	if talk > 0:
		O["talk"] = [int(O["talk"][0]) + talk, "%s, %s" % [who, _stamp(m)] if O["talk"][1] == "" else O["talk"][1]]
	if works > 0:
		O["shop"] = [int(O["shop"][0]) + works, "%s, %s" % [who, _stamp(m)] if O["shop"][1] == "" else O["shop"][1]]
	if wd == 3 and h > 380 and h < 1130 and h % 60 == 0:
		O["still"][h] = int(at.get("sit", 0)) + on_cushions
	if wd != 3:
		for q: Array in OPEN_HOURS:
			if h >= int(q[0]) and h < int(q[1]):
				for k: String in SHOPS:
					var r: Array = (O["shops"] as Dictionary).get(k, [0, 0, 999])
					r[0] = int(r[0]) + (1 if int(at.get(k, 0)) > 0 else 0)
					r[1] = int(r[1]) + 1
					r[2] = mini(int(r[2]), int(at.get(k, 0)))
					O["shops"][k] = r
					if int(at.get(k, 0)) == 0:
						var sk := "%s %s %s" % [k, NAMES[wd], "in the morning" if h < 700 else "in the afternoon"]
						var sq: Array = O["shut"].get(sk, [0, _stamp(m), ""])
						O["shut"][sk] = [int(sq[0]) + 1, sq[1], _stamp(m)]
	if h >= 694 and h <= 842 and (h - 690) % 60 >= 6 and (h - 690) % 60 <= 28:
		if wd != 3:
			O["read"] = [int(O["read"][0]) + (1 if int(at.get("table.read", 0)) > 0 else 0), int(O["read"][1]) + 1]
		elif int(at.get("table.read", 0)) > 0:
			O["read_still"] += 1
	if m % 30 == 0:
		for q: Array in sim.call("stacked"):
			var k := "%s %s and %s" % [_stamp(m), q[1], q[4]]
			O["stack"][0] += 1
			O["stack"][1][k] = int((O["stack"][1] as Dictionary).get(k, 0)) + 1
		var wrong: Array = (sim.call("seat_report") as Dictionary)["wrong"]
		if not wrong.is_empty():
			O["seats"] = [int(O["seats"][0]) + wrong.size(), str(wrong[0])]
	if h == 240 or h == 1200:
		if not (O["barley"] as Dictionary).has(d):
			O["barley"][d] = [-1.0, 0.0, 0.0, 0.0]
		var q: Array = O["barley"][d]
		if h == 240 or float(q[0]) < 0.0:
			q[0] = _barley()
			q[1] = _of(d, "consumed|barley") + _of(d, "spoiled|barley")
		if h == 1200:
			q[2] = _barley()
			q[3] = _of(d, "consumed|barley") + _of(d, "spoiled|barley")
	if h == 1200:
		var home := 0
		for c: Dictionary in people:
			if c["role"] == "operative" and not c["away"]:
				home += 1
		O["home"][d] = home
	if h == 0:      # (a day is over)
		var few := {}
		for c: Dictionary in people:
			var i: int = c["i"]
			if _full[i] == 1 and not c["guest"] and c["role"] != "caravan":
				var e := int(c["meals"]) - _ate[i]
				few[mini(e, 3)] = int(few.get(mini(e, 3), 0)) + 1
				if e < 3 and not few.has("who"):
					few["who"] = "%s ate %d times" % [c["id"], e]
			_ate[i] = c["meals"]
			c["t_ate"] = 0
			_full[i] = 0 if c["away"] else 1
		O["meals"][d - 1] = few


var _posts := {}
func _at_post(key: String, roles: Array) -> int:
	if not _posts.has(key):
		var ps := PackedVector3Array()
		for s: int in (P.get("places")[key]["seats"] as PackedInt32Array):
			ps.append((P.get("s_at") as PackedVector3Array)[s])
		_posts[key] = ps
	var n := 0
	for c: Dictionary in people:
		if not c["role"] in roles or c["hid"] or c["away"] or c["act"] == "SLEEP":
			continue
		var cur: Array = c["cur"]
		var on_the_way: bool = int(c["st"]) == 1 and (c["nx"] as Array)[2] == key
		if not (cur[2] == key or cur[2] == "room:aside" or on_the_way):
			continue
		# (whoever comes after somebody has a few steps yet to the place itself: they are there when they stand in the same room, and see it)
		var near := 14.0 if cur[2] == key or on_the_way else 6.0
		for p: Vector3 in _posts[key]:
			if p.distance_to(c["mv_at"]) < near and absf(p.y - (c["mv_at"] as Vector3).y) < 2.0:
				n += 1
				break
	return n


func _allowed(c: Dictionary, h: int) -> int:
	if c["calling"] == "clerk" and int(c["k"]) == 14:      # (the Clerk from the Pile lives in the Closed Ward)
		return 5
	if c["calling"] == "day bearer" and (h >= 1200 or h < 260 or (h >= 945 and h < 1200 and (c["why"] == "the keepers' food" or (c["cur"] as Array)[8] == "the keepers' food"))):      # (down for the day's sand and up with it, and home again; and two of them in the afternoon with what the keepers eat)
		return 5
	if c["calling"] == "abbot" and (h >= 1200 or h < 330) and (c["why"] == "one night in nine" or (c["cur"] as Array)[8] == "one night in nine"):      # (one night in nine beside the wheel)
		return 5
	return maxi(int(RING_OF.get(c["role"], 1)), int(BY_CALLING.get(c["calling"], 0)))


func _in_a_room(c: Dictionary, room: String, m: int) -> void:
	if int(ring.get(room, 0)) > _allowed(c, m % DAY) and not (room in LAY_ROOMS and c["role"] in ["servant", "artisan"]):
		var k := "%s in %s" % [c["calling"], room]
		O["rings"][0] += 1
		if not (O["rings"][1] as Dictionary).has(k):
			O["rings"][1][k] = "%s, %s" % [c["id"], _stamp(m)]


func _on_the_way(c: Dictionary, m: int) -> void:
	var rooms: PackedStringArray = sim.get("walk").get("room")
	var last := ""
	for q: Array in c["way"]:
		var ids: PackedInt32Array = (q[0] as RefCounted).get("ids")
		for k in range(int(q[1]), int(q[2]) + 1):
			var r := rooms[ids[k]]
			if r != last:
				last = r
				_in_a_room(c, r, m)


## the barley of the house: not what still lies on a cart, or on the floor beside the scales
func _barley() -> float:
	var kg := float((G.call("holdings") as Dictionary).get("barley", 0.0))
	for id: String in G.get("stores"):
		if id.begins_with("cart:") or id == "tit.floor":
			kg -= float(G.call("_stock", id, "barley"))
	return kg


# ================================================================================================================ what there is to say
func _by_day(q: Dictionary) -> String:
	var l := PackedStringArray()
	for d: int in q:
		l.append("%s %s" % [NAMES[posmod(d, 7)], str(q[d])])
	return ", ".join(l)


func _low(q: Dictionary, but := []) -> int:
	var low := 1 << 30
	for d: int in q:
		if not posmod(d, 7) in but:
			low = mini(low, int(q[d]))
	return low


func _of(d: int, k: String) -> float:
	for q: Dictionary in G.get("days"):
		if int(q.get("day", -1)) == d:
			return float(q.get(k, 0.0))
	return float((G.get("sums") as Dictionary).get(k, 0.0)) if d == int(sim.get("_m")) / DAY else 0.0


func _judge_week(_barley0: float) -> void:
	var house := 0
	for c: Dictionary in people:
		if not c["guest"] and c["role"] != "caravan":
			house += 1
	R.ok("the house is complete", house == 1270, "%d live here, %d in the list" % [house, people.size()])
	# ---- the Table
	var share := {}
	var plain := 1.0
	var other := 1.0
	for d: int in O["table"]:
		var s := (O["table"][d] as Dictionary).size() / float(house)
		share[d] = "%.1f" % (s * 100.0)
		if posmod(d, 7) in [2, 3]:
			other = minf(other, s)
		else:
			plain = minf(plain, s)
	R.ok("the Table on an ordinary day", plain >= 0.78, "of a hundred who live here, by day, %s" % _by_day(share))
	R.ok("the Table on Vensde and Tarsde", other >= 0.70, "%.1f at the least" % (other * 100.0))
	# ---- fed
	var mt: Dictionary = G.get("metrics")
	var short := 0
	var first := ""
	for d: int in O["meals"]:
		if d == 0:
			continue      # (it began at 8:24)
		for k: Variant in O["meals"][d]:
			if k is int and int(k) < 3:
				short += int(O["meals"][d][k])
				first = "%s on day %d" % [O["meals"][d].get("who", ""), d]
	R.ok("everybody is fed", int(O["unfed"][0]) <= 420, "the longest without a bowl %d minutes (%s)" % [int(O["unfed"][0]), O["unfed"][1]])
	R.ok("three bowls a day", short == 0, "%d days of somebody with fewer%s" % [short, "" if short == 0 else ": " + first])
	R.ok("no ark is empty", int(mt["hungry"]) == 0, "%d sat down to nothing" % int(mt["hungry"]))
	R.ok("tea to it", int(mt.get("dry", 0)) <= 60, "%d of some %d bowls were tsampa and water" % [int(mt.get("dry", 0)), _days() * 5400])
	# ---- on their feet
	var sm: Dictionary = sim.get("metrics")
	R.ok("on their feet", float(sim.call("walk_share")) <= 0.15, "%.2f of a hundred minutes; of those who live here %.2f" % [float(sim.call("walk_share")) * 100.0, float(sim.call("walk_share_of_the_house")) * 100.0])
	R.ok("no way is lost", int(sm["lost"]) == 0, "%d ways not found %s" % [int(sm["lost"]), str((sim.get("walk") as RefCounted).get("lost")).left(300)])
	R.ok("nobody jumps", int(O["jumps"][0]) == 0, "%d times, the last %s" % [int(O["jumps"][0]), O["jumps"][1]])
	R.ok("nobody stands on another", int(O["stack"][0]) == 0, "%d pairs within 0.6 m %s" % [int(O["stack"][0]), str(O["stack"][1]).left(400)])
	R.ok("one person a seat", int(O["seats"][0]) == 0, "%d, %s" % [int(O["seats"][0]), O["seats"][1]])
	R.ok("everybody sleeps in a bed", int(O["beds"][0]) == 0, "%d minutes, %s" % [int(O["beds"][0]), O["beds"][1]])
	R.ok("nobody behind a rope that is not theirs", int(O["rings"][0]) == 0, "%d times %s" % [int(O["rings"][0]), str(O["rings"][1]).left(1500)])
	# ---- the posts
	R.ok("two keepers at the wheel", int(O["wheel_gaps"]) == 0, "%d minutes with fewer, the least %d at %s" % [int(O["wheel_gaps"]), int(O["wheel"][0]), O["wheel"][1]])
	R.ok("a warden at the gate", int(O["gate_gaps"]) == 0, "%d minutes without, the least %d at %s" % [int(O["gate_gaps"]), int(O["gate"][0]), O["gate"][1]])
	var empty := PackedStringArray()
	for k: String in O["shops"]:
		var r: Array = O["shops"][k]
		if int(r[0]) < int(r[1]):
			empty.append("%s %d of %d minutes" % [k, int(r[1]) - int(r[0]), int(r[1])])
	R.ok("no shop stands empty", empty.is_empty(), "from 7:30 to 11:00 and 14:45 to 15:45; %s" % ("the fewest in each %s" % str(_fewest()) if empty.is_empty() else ", ".join(empty) + "; " + str(O["shut"])))
	R.ok("somebody reads while they eat", int(O["read"][0]) >= int(O["read"][1]) * 0.95 and int(O["read_still"]) == 0, "%d of %d minutes, and on Tarsde nobody (%d)" % [int(O["read"][0]), int(O["read"][1]), int(O["read_still"])])
	# ---- the offices
	R.ok("the cushions at the Opening", _low(O["open"]) >= 620, "of 740 at 5:30, %s" % _by_day(O["open"]))
	R.ok("the cushions at the Closing", _low(O["close"]) >= 560, "of 740 at 19:25, %s" % _by_day(O["close"]))
	R.ok("a hundred at the brass line", _low(O["brass"], [3]) >= 90, "at noon, %s" % _by_day(O["brass"]))
	# ---- the week
	var ok_show: bool = not (O["show"] as Dictionary).is_empty() and (O["ring_else"] as Dictionary).is_empty()
	for d: int in O["show"]:
		var q: Array = O["show"][d]
		ok_show = ok_show and int(q[0]) >= 32 and int(q[1]) == 8 and int(q[2]) >= 290 and int(q[3]) >= 20
	R.ok("arms on Vensde and on no other day", ok_show, "at 15:00 in the ring, masters, looking on, of them children %s; else %s" % [str(O["show"]), str(O["ring_else"])])
	var deb := true
	for d: int in O["debate"]:
		deb = deb and int(O["debate"][d][0]) >= 90 and int(O["debate"][d][1]) >= 80 and int(O["debate"][d][2]) >= 14
	R.ok("the great debate on Tyusde", deb, "in the court, in the gallery and on the benches at 15:00 %s" % str(O["debate"]))
	R.ok("no word on Tarsde", int(O["talk"][0]) == 0, "%d minutes, first %s" % [int(O["talk"][0]), O["talk"][1]])
	R.ok("no shop on Tarsde", int(O["shop"][0]) == 0, "%d minutes, first %s" % [int(O["shop"][0]), O["shop"][1]])
	var least := 1 << 30
	for h: int in O["still"]:
		if (h < 680 or h > 860) and h < 1040:      # (not while a third eats and a third goes there)
			least = mini(least, int(O["still"][h]))
	R.ok("the Great Stillness", least >= 250, "sitting, by the hour %s" % str(O["still"]))
	R.ok("ten of eleven at the Council", _low(O["council"]) == 10, "on Firaide %s" % _by_day(O["council"]))
	var stalls: Dictionary = O["stall"]
	var fair := true
	for d: int in stalls:
		fair = fair and bool(stalls[d]) == (posmod(d, 7) == 5)
	R.ok("the market is on Saarde", fair, _by_day(stalls))
	var home: Dictionary = O["home"]
	R.ok("thirty of the road are away", _low(home) >= 44 and _low(home) <= 56, "at home of eighty, %s" % _by_day(home))
	# ---- what comes, and what goes
	# (the walk begins at 8:24 on day 0, when half the carts have been: the whole of a Mande is day 7)
	var tithes := PackedStringArray()
	var paid := true
	for d: int in O["barley"]:
		if posmod(d, 7) != 0 or d == 0 and _days() > 7:
			continue
		var q: Array = O["barley"][d]
		var t := _of(d, "tithe|barley")
		var into := float(q[2]) - float(q[0]) + float(q[3]) - float(q[1])      # (what has gone into the bins, whatever has been roasted since)
		paid = paid and absf(t - 4800.0) < 0.5 and (d == 0 or absf(into - 4800.0) < 1.0) and absf(_of(d, "weighed|barley") - 4800.0) < 0.5
		tithes.append("day %d booked %.1f kg, weighed %.1f, more in the bins at eight in the evening than at four in the morning %.1f (and roasted in between %.1f)" % [d, t, _of(d, "weighed|barley"), into, float(q[3]) - float(q[1])])
	R.ok("the tithe", paid and not tithes.is_empty(), "; ".join(tithes))
	var packs := {}
	for q: Dictionary in G.get("days"):
		if int(q.get("day", -1)) > 0:      # (those of the night after day 0 are up at one in the morning of day 1)
			packs[int(q.get("day", -1))] = int(q.get("packs", 0))
	R.ok("eighteen packs at the crown", _low(packs) == 18, _by_day(packs))
	R.ok("the Gifts of the first week", _gifts_hold(0), _gifts_line(0))
	# ---- speed
	R.ok("a minute is short", ms_all / ms_n < 4.0 and ms_slow <= ms_n / 1000 + 1, "%.2f ms on average, %.1f at the most, %d of %d over 12; in the frames between, %.1f ms at the most and %.2f a minute" % [ms_all / ms_n, ms_worst, ms_slow, ms_n, float((sim.get("metrics") as Dictionary).get("frame_ms", 0.0)), float((sim.get("metrics") as Dictionary).get("frames_us", 0)) / 1000.0 / maxf(1.0, float((sim.get("metrics") as Dictionary)["ticks"]))])


func _fewest() -> Dictionary:
	var out := {}
	for k: String in O["shops"]:
		out[k] = int(O["shops"][k][2])
	return out


## a season's Gifts: every weight in and out, and nothing between the seasons
func _gifts(q0: int) -> Dictionary:
	var sum := {}
	for r: Array in G.get("gifts_log"):
		var x := posmod(int(r[0]), 91)
		if int(r[0]) / 91 == q0 and x >= 4 and x <= 7:
			var k := "%s %s" % [r[1], r[2]]
			sum[k] = float(sum.get(k, 0.0)) + float(r[3])
		elif x < 4 or x > 7:
			sum["else"] = float(sum.get("else", 0.0)) + float(r[3])
	return sum


func _gifts_hold(q0: int) -> bool:
	var s := _gifts(q0)
	var good := not s.has("else")
	for g: String in Goods.ESTEEM:
		good = good and absf(float(s.get("in " + g, 0.0)) - float(Goods.ESTEEM[g])) < 0.5
	for g: String in Goods.FEALTY:
		good = good and absf(float(s.get("out " + g, 0.0)) - float(Goods.FEALTY[g])) < 0.5
	return good


func _gifts_line(q0: int) -> String:
	var l := PackedStringArray()
	var s := _gifts(q0)
	for k: String in s:
		l.append("%s %.1f" % [k, float(s[k])])
	return "kg %s" % ", ".join(l)


func _the_next_season() -> void:
	var a := Time.get_ticks_usec()
	sim.call("jump_to", 95.0, 3.0)
	var ms := (Time.get_ticks_usec() - a) / 1000.0
	var skipped := 95.0 - _days()
	var hidden := 0
	for c: Dictionary in people:
		if not c["cur"] is Array:
			hidden += 1
	R.ok("a skip is short", ms < 1000.0 and hidden == 0, "%.0f days in %.0f ms" % [skipped, ms])
	_nothing_yet()
	_walk(95, 180, 5)
	R.ok("the Gifts of the second season", _gifts_hold(1), _gifts_line(1))
	R.ok("two keepers at the wheel, also then", int(O["wheel_gaps"]) == 0, "the least %d at %s" % [int(O["wheel"][0]), O["wheel"][1]])


## which goods do not come out even
func _leaks(r: Dictionary) -> String:
	var l := PackedStringArray()
	for g: String in r["rows"]:
		var q: Dictionary = r["rows"][g]
		if absf(float(q["residual"])) > 1e-3:
			l.append("%s %.3f" % [g, float(q["residual"])])
	return "" if l.is_empty() else " in " + ", ".join(l)


func _judge_month() -> void:
	var r: Dictionary = G.call("ledger_report")
	R.ok("the ledger over a month", float(r["max_abs_residual"]) < 1e-3, "%.6f kg after day %d%s" % [float(r["max_abs_residual"]), int(sim.get("_m")) / DAY, _leaks(r)])
	var m: Dictionary = G.call("money_report")
	R.ok("the accounts over a month", (m["check"] as Array).is_empty(), "%s; in the treasury %.0f T" % [str(m["check"]).left(300), float(m["treasury"])])


func _judge_year() -> void:
	var a := Time.get_ticks_usec()
	var low := {}
	var barn := PackedStringArray()
	for w in range(15, 69):
		sim.call("jump_to", w * 7.0 + 0.3, 0.0)
		var h: Dictionary = G.call("holdings")
		for g: String in ["barley", "tsampa", "butter", "tea_bricks", "salt", "fuelwood", "vegetables", "lamp_oil", "dried_fruit"]:
			if float(h.get(g, 0.0)) < float((low.get(g, [1e9, 0]) as Array)[0]):
				low[g] = [float(h.get(g, 0.0)), w]
		if w % 6 == 0:
			barn.append("week %d %.0f t" % [w, float(G.call("_stock", "tit.bin", "barley")) / 1000.0])
	var bare := PackedStringArray()
	var line := PackedStringArray()
	for g: String in low:
		line.append("%s %.0f kg in week %d" % [g, low[g][0], low[g][1]])
		if g != "dried_fruit" and float(low[g][0]) < (8000.0 if g == "barley" else 20.0):      # (what fruit there was is eaten and sold by the summer)
			bare.append(g)
	R.ok("the barn through a year", bare.is_empty(), "%s; the least of each %s; %.1f s" % [", ".join(barn), ", ".join(line), (Time.get_ticks_usec() - a) / 1e6])
	var r: Dictionary = G.call("ledger_report")
	R.ok("the ledger over a year", float(r["max_abs_residual"]) < 1e-3, "%.6f kg%s" % [float(r["max_abs_residual"]), _leaks(r)])
	R.ok("the accounts over a year", ((G.call("money_report") as Dictionary)["check"] as Array).is_empty(), "treasury %.0f T" % float((G.call("money_report") as Dictionary)["treasury"]))
