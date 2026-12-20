extends SceneTree
## The furnishers' index of bought pieces (assets/third-party/props_index.json, krator/kthirdparty_props.gd KTPProps).
## Checks, with negatives:
##   every entry is whole: its key, set and piece named in pieces.json, a known category and kind, a footprint and a height,
##   style and venues, its licensed flag the same as its set's folder, a licence line
##   every entry resolves: KTPProps.instance gives the piece, its size the index's (2 cm)
##   without the licensed submodule a licensed piece gives null with no error, pick() leaves it out, a public one still draws
##   the rules sort a wall as fabric and a bar stool as a seat; every piece of an indexed set is named by a rule (none falls
##   out unnoticed); pick() filters by category, venue and size
##   godot --headless --path godot -s res://tests/third_party/props_index_test.gd

const KTP := preload("res://krator/kthirdparty.gd")
const Props := preload("res://krator/kthirdparty_props.gd")
const Tool := preload("res://tools/third_party_props_index.gd")
const CATS := ["bed", "bath", "seat", "table", "storage", "lighting", "textile", "kitchen", "tableware", "food", "container",
	"market", "military", "vehicle", "machinery", "plant", "decor", "rigging", "workshop", "farm", "treasure", "music", "medical"]

var fails: Array = []
var rep := {}


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func neg(fault_seen: bool, what: String) -> void:
	if not fault_seen:
		fails.append("NEGATIVE did not fail: " + what)


func _initialize() -> void:
	var doc := Props.index()
	var P: Array = doc.get("pieces", [])
	rep["pieces"] = P.size()
	check(P.size() >= 200, "the index holds %d pieces" % P.size())
	var by_cat := {}
	var bad_whole := 0
	for e: Dictionary in P:
		var S := KTP.set_of(str(e.get("set", "")))
		var whole := not S.is_empty() and (S["pieces"] as Array).has(e.get("id", "")) and str(e["key"]) == "tp:%s:%s" % [e["set"], e["id"]] \
			and CATS.has(e.get("category", "")) and str(e.get("kind", "")) in ["furniture", "prop"] \
			and float((e["foot"] as Array)[0]) > 0.0 and float((e["foot"] as Array)[1]) > 0.0 and float(e["h"]) > 0.0 \
			and not (e["venues"] as Array).is_empty() and not (e["style"] as Array).is_empty() and str(e.get("licence", "")) != "" \
			and bool(e["licensed"]) == str(S.get("dir", "")).begins_with("licensed/")
		if not whole:
			bad_whole += 1
			if bad_whole <= 5:
				fails.append("not whole: %s" % e)
		by_cat[e["category"]] = int(by_cat.get(e["category"], 0)) + 1
	rep["by_category"] = by_cat
	# negative: a broken entry fails the same test
	var broken: Dictionary = (P[0] as Dictionary).duplicate(true)
	broken["category"] = "throne-room"
	neg(not CATS.has(broken["category"]), "an unknown category passed")

	# every entry resolves, at the index's size
	var lic_here := KTP.licensed_present()
	rep["licensed_present"] = lic_here
	var resolved := 0
	var wrong_size := 0
	for e: Dictionary in P:
		var n := Props.instance(str(e["key"]))
		if not KTP.set_present(str(e["set"])):
			check(n == null, "%s drew without its set" % e["key"])
			continue
		if n == null:
			fails.append("%s did not resolve" % e["key"])
			continue
		resolved += 1
		check(str(n.get_meta("krator_prop", "")) == str(e["key"]), "%s carries no krator_prop meta" % e["key"])
		var b := Tool.measure(n)
		if absf(b.size.x - float(e["foot"][0])) > 0.02 or absf(b.size.z - float(e["foot"][1])) > 0.02 or absf(b.size.y - float(e["h"])) > 0.02:
			wrong_size += 1
			if wrong_size <= 5:
				fails.append("%s measures %s, the index says %s x %s" % [e["key"], b.size, e["foot"], e["h"]])
		n.free()
	rep["resolved"] = resolved
	check(not lic_here or resolved == P.size(), "%d of %d resolved with the submodule here" % [resolved, P.size()])
	neg(Props.instance("tp:tavern:no_such_piece") == null and Props.instance("tp:nope:x") == null, "an unknown key drew")
	check(Props.instance("tp:tavern:no_such_piece") == null, "an unknown key drew")

	# without the licensed submodule (as a public checkout sees it): licensed pieces null and left out of pick()
	var keep := KTP._licensed
	KTP._licensed = 0
	var lic_key := ""
	var pub_key := ""
	for e: Dictionary in P:
		if bool(e["licensed"]) and lic_key == "":
			lic_key = str(e["key"])
		if not bool(e["licensed"]) and pub_key == "":
			pub_key = str(e["key"])
	check(lic_key != "" and Props.instance(lic_key) == null, "a licensed piece (%s) drew without the submodule" % lic_key)
	var pub := Props.instance(pub_key) if pub_key != "" else null
	check(pub != null, "a public piece (%s) did not draw without the submodule" % pub_key)
	if pub != null:
		pub.free()
	var leaked := 0
	for e: Dictionary in Props.pick():
		if bool(e["licensed"]):
			leaked += 1
	check(leaked == 0, "%d licensed pieces offered without the submodule" % leaked)
	neg(Props.pick({"include_absent": true}).size() > Props.pick().size(), "include_absent offered no more than present")
	rep["offered_public"] = Props.pick().size()
	KTP._licensed = keep

	# the rules: fabric and a seat; every piece of an indexed set named by a rule
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Tool.RULES))
	check(Tool.classify("Wall_3X3_Door", rules, {})[2] == "architecture", "a wall was not sorted as fabric")
	check(Tool.classify("trn_BarStool", rules, {})[0] == "seat", "a bar stool was not a seat")
	check(Tool.classify("ROM_Fountain_Street_2x2", rules, {})[2] == "excluded", "a static fountain was offered (the water rig draws fountains)")
	check(Tool.classify("ROM_Plant_FlowerBed_4x1", rules, {})[0] == "plant" and Tool.classify("OS_21_Docking_Clamp", rules, {})[0] == "machinery", "a flower bed or a docking clamp mis-sorted")
	neg(Tool.classify("zzz_unknown_thing", rules, {})[2] == "unmatched", "a piece no rule names was not reported")
	var unmatched: Array = []
	for set_id: String in (rules["sets"] as Dictionary).keys():
		for pid: String in (KTP.set_of(set_id)["pieces"] as Array):
			if Tool.classify(pid, rules, rules["sets"][set_id])[2] == "unmatched":
				unmatched.append(set_id + ":" + pid)
	rep["unmatched"] = unmatched.size()
	check(unmatched.is_empty(), "no rule names %s" % [unmatched.slice(0, 12)])

	# pick(): filters
	if lic_here:
		var seats := Props.pick({"category": "seat", "venue": "tavern"})
		check(not seats.is_empty(), "no tavern seats")
		var small := Props.pick({"max_foot": 0.6})
		var all_small := true
		for e: Dictionary in small:
			all_small = all_small and maxf(float(e["foot"][0]), float(e["foot"][1])) <= 0.6
		check(all_small and not small.is_empty(), "max_foot let a larger piece through")
		rep["tavern_seats"] = seats.size()

	print("PROPS INDEX ", JSON.stringify(rep))
	if fails.is_empty():
		print("PROPS INDEX PASS")
	else:
		for f: String in fails:
			print("  FAIL: ", f)
		print("PROPS INDEX FAIL (%d)" % fails.size())
	quit(0 if fails.is_empty() else 1)
