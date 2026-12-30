extends SceneTree
## ONE NAME, TWO STUFFS, where nobody would find it: a builder of this house asks `BnMats.again` whether somebody has given a name already, and if so takes what is there. So two
## zones that mean two things by one name never clash in the shared table (../../sanctum/tools/key_clash.gd finds nothing): whichever is loaded first decides, and a picture of
## the other one by itself is right. (The white room's disc of ink would have been drawn as the school's ink blots, once the whole house stood.) Here every zone gives its
## stuffs to a table of its own, and then the tables are laid beside each other, name by name.
##
##   godot --headless --path godot --script res://black_ninth/tools/name_clash.gd
##
## The walk test asks it as well (`--part=names`, and in the reach part).
const Mats := preload("res://sanctum/sn_mats.gd")
const Clash := preload("res://sanctum/tools/key_clash.gd")


## [["name", {recipe: [zones]}], ...], and how many names there are
static func hidden(order: Array) -> Array:
	var all := {}
	for id: String in order:
		var p := "res://black_ninth/bn_z_%s.gd" % id
		if not ResourceLoader.exists(p):
			continue
		var m: Object = Mats.new()
		m.call("common")
		m.set("who", "")
		(load("res://black_ninth/bn_mats.gd") as Script).call("materials", m)
		m.set("who", id)
		(load(p) as Script).call("materials", m)
		var gave: Dictionary = m.get("gave")
		for k: String in gave:
			for w: String in gave[k]:
				var t := Clash.say(gave[k][w])
				if not all.has(k):
					all[k] = {}
				var by: Dictionary = all[k]
				if not by.has(t):
					by[t] = []
				var who := id if w != "" else "common"
				if not (by[t] as Array).has(who):
					(by[t] as Array).append(who)
	var out: Array = []
	for k: String in all:
		if (all[k] as Dictionary).size() > 1:
			out.append([k, all[k]])
	return [out, all.size()]


func _initialize() -> void:
	var got := hidden(["gorge", "court", "temple", "kora", "mouth", "under", "deep", "quarters", "dojo", "course", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "shell"])
	for q: Array in got[0]:
		print("CLASH ", q[0])
		for t: String in q[1]:
			print("     ", q[1][t], ": ", t.left(260))
	print("%d names, %d of them with two recipes" % [got[1], (got[0] as Array).size()])
	quit()
