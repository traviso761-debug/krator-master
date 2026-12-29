extends SceneTree
## How many people are where, hour by hour, on every day of a week: a page of numbers to see by which rooms stand empty (headless, without the building):
##   python3 tools/harness.py lock --desc "longsong: a page of numbers" --priority --lane auto --stall 20 -- godot --headless --path godot --script res://longsong/tools/sim_day.gd -- --out=/tmp/longsong_week.txt
##   -- --from=7         the first day of the week it walks (0 is the week of the Gifts and of the tithe one plays; 7, an ordinary one, is what it takes if nothing is said)
##   -- --who=scribe-10  the week of one person, thing by thing, after it (as often as one likes; if nobody is named, one day of each of TWENTY)
## A number is the average of the hour (looked at every five minutes). "." is nobody at all.
const House := preload("res://longsong/ls_plan.gd")
const NAMES := ["Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē", "Sanḍē"]
const KEY := 2
const TWENTY := ["scribe-10", "printer-34", "lens-grinder-3", "cook-9", "lamplighter-4", "novice-31", "operative-17", "keeper-3", "warden-22", "elder-8", "abbot-1", "porter-12", "launderer-2", "healer-5", "day-bearer-7", "clerk-15",
	"scholar-6", "pilgrim-40", "child-5", "headman-2"]
const EVERY := 5

var page := PackedStringArray()
var out := ""


func _initialize() -> void:
	var from := 7
	var who := PackedStringArray()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--from="):
			from = int(a.get_slice("=", 1))
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--who="):
			who.append(a.trim_prefix("--who="))
	var plan: RefCounted = (load("res://longsong/ls_sim_plan.gd") as GDScript).call("make")
	var sim: Node3D = (load("res://longsong/ls_sim_layer.gd") as GDScript).new()
	sim.call("setup_simulation", plan, maxf(0.0, from - 1.0), 21.0 if from > 0 else 0.0, null)
	if from > 0:      # (the evening before is walked, so that the night is as it is and not as a skip leaves it)
		sim.call("step_minutes", 180.0)
	var W: RefCounted = sim.get("W")
	var walk: RefCounted = sim.get("walk")
	var rooms: Dictionary = plan.get("rooms")
	var people: Array = sim.get("citizens")
	var few := who.is_empty()
	if few:
		who = PackedStringArray(TWENTY)
	for id: String in who:
		(sim.get("follow") as Dictionary)[(sim.call("_cit", id) as Dictionary).get("i", 0)] = []
	var zones: Array = House.ZONES.keys()
	var room_sum := {}      # room -> 24 hours x 7 days
	_say("WHO IS WHERE in Longsong, by the hour, from day %d. %d people live here; %d more come and go." % [from, people.filter(func(c: Dictionary) -> bool: return not c["guest"] and c["role"] != "caravan").size(), people.filter(func(c: Dictionary) -> bool: return c["guest"] or c["role"] == "caravan").size()])
	for e in 7:
		var d := from + e
		var sum := {}
		for m in 1440:
			sim.call("step_minutes", 1.0)
			if m % EVERY != 0:
				continue
			var h := m / 60
			for c: Dictionary in people:
				var z := ""
				if c["away"]:
					continue
				if int(c["st"]) == 1 or c["act"] == "KORA":
					sim.call("_pose", c, false)
				if c["ward"] and c["hid"]:
					z = "ward"
				elif c["hid"]:
					z = "behind their doors"
				else:
					z = str(c["side"])
				_add(sum, z, h)
				if int(c["st"]) == 1 and not c["hid"]:
					_add(sum, "on the way", h)
				elif not c["hid"] and int(c["node"]) >= 0:
					var r: String = (walk.get("room") as PackedStringArray)[int(c["node"])]
					var row: PackedFloat32Array = room_sum.get(r, PackedFloat32Array())
					if row.is_empty():
						row.resize(168)
					row[e * 24 + h] += EVERY / 60.0
					room_sum[r] = row
		var T: Dictionary = W.call("says", d)
		_say("")
		_say("%s, day %d%s%s%s" % [NAMES[posmod(d, 7)], d, ", the Great Stillness" if T["still"] else "", ", the first week of a season" if T["gifts"] else "", ", the Dark from ten to ten until ten to twelve" if T["dark"] else ""])
		var head := "%-20s" % ""
		for h in 24:
			head += "%5d" % h
		_say(head)
		var order: Array = ["behind their doors", "ward"]
		order.append_array(zones)
		order.append("on the way")
		for z: String in order:
			var l := "%-20s" % z
			var row: Array = sum.get(z, [])
			for h in 24:
				var x: float = row[h] * EVERY / 60.0 if not row.is_empty() else 0.0
				l += "%5s" % ("." if x <= 0.0 else ("%.1f" % x if x < 0.95 else "%d" % roundi(x)))
			_say(l)
	# ---- which rooms stand empty
	_say("")
	_say("ROOMS, the average over the hours of five ordinary days (Tarsḍē and Sanḍē left out): early 5 to 7, morning 7 to 11, noon 11 to 14, afternoon 14 to 18, evening 18 to 21, night 21 to 5; and on Tarsḍē and Sanḍē from 7 to 18")
	_say("%-18s %-44s %7s %7s %7s %7s %7s %7s %8s %8s" % ["", "", "early", "morning", "noon", "after", "evening", "night", "Tarsḍē", "Sanḍē"])
	var never := PackedStringArray()
	for r: Dictionary in House.rooms():
		var row: PackedFloat32Array = room_sum.get(r["id"], PackedFloat32Array())
		if row.is_empty():
			never.append("%s (%s)" % [r["id"], r["name"]])
			continue
		var part := [_mean(row, from, [5, 6]), _mean(row, from, range(7, 11)), _mean(row, from, range(11, 14)), _mean(row, from, range(14, 18)), _mean(row, from, range(18, 21)), _mean(row, from, [21, 22, 23, 0, 1, 2, 3, 4])]
		var l := "%-18s %-44s" % [r["id"], r["name"]]
		for x: float in part:
			l += " %7s" % ("." if x < 0.005 else ("%.1f" % x))
		for wd: int in [3, 6]:
			var x := 0.0
			for h in range(7, 18):
				x += row[posmod(wd - from, 7) * 24 + h] / 11.0
			l += " %8s" % ("." if x < 0.005 else ("%.1f" % x))
		_say(l)
	_say("")
	_say("Where nobody stays all week (they are walked through, or nobody goes): %s" % ", ".join(never))
	# ---- one after another
	if few:
		_say("")
		_say("TWENTY PEOPLE, a day each: when they set out, when they were there, how far it was, where, and what for")
	var turn := 0
	for i: int in sim.get("follow"):
		var c: Dictionary = people[i]
		var d := from + turn % 7      # (one after another through the week)
		if c["role"] == "carter":
			d = from + posmod(-from, 7)
		elif c["role"] in ["child", "villager"]:
			d = from + posmod(2 - from, 7)
		elif c["role"] == "operative" and few and int((W.call("day", d)["home"] as Dictionary).get(i, -1)) < 0:
			d = from + posmod(d - from + 3, 7)
		turn += 1
		_say("")
		_say("%s, %s%s" % [c["name"], c["says"], ", on a " + NAMES[posmod(d, 7)] if few else ". %.0f minutes on the way in the week" % float(c["walk"])])
		for q: Array in (sim.get("follow") as Dictionary)[i]:
			if few and int(q[1]) / 1440 != d:
				continue
			var what: String = str(q[3]).to_lower()
			_say("   %s%02d:%02d %02d:%02d %5d m   %-46s %-9s %s" % ["" if few else "day %d " % (int(q[1]) / 1440), (int(q[0]) / 60) % 24, int(q[0]) % 60, (int(q[1]) / 60) % 24, int(q[1]) % 60, int(q[4]), _upper(str(sim.call("_named", q))), what, q[7]])
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		if f == null:
			print("cannot write ", out)
		else:
			f.store_string("\n".join(page) + "\n")
			f.close()
			print("written: ", out)
	print("KTEST-END code=0")
	quit(0)


func _add(sum: Dictionary, z: String, h: int) -> void:
	if not sum.has(z):
		var row: Array = []
		row.resize(24)
		row.fill(0.0)
		sum[z] = row
	(sum[z] as Array)[h] += 1.0


## the average of some hours over the ordinary days
func _mean(row: PackedFloat32Array, from: int, hours: Array) -> float:
	var x := 0.0
	var n := 0
	for e in 7:
		if posmod(from + e, 7) in [3, 6]:
			continue
		for h: int in hours:
			x += row[e * 24 + h]
			n += 1
	return x / maxi(1, n)


static func _upper(l: String) -> String:
	return l.left(1).to_upper() + l.substr(1)


func _say(l: String) -> void:
	page.append(l)
	print(l)
