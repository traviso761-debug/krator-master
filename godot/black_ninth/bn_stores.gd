extends RefCounted
## WHAT THE RESIDENTS KEEP THEIR THINGS IN, where no room has a piece of its own for it: a chest by the ronin's stove, the Purse's three, a jar to a mess, the packs
## that have come over the pass and nobody has divided yet, the bricks of the stable. What stands closed (chests, jars, crates of the forge) stands always, and its goods come
## and go inside it; what is itself the goods (packs, kegs, bars, cakes) is there as often as the sim has filled one (bn_sim_goods.gd, `pieces_at`: the host counts
## them every half second, sanctum.gd `_tick_goods`), and stands in one's way as long as it is there. How much each holds is the plan's (bn_sim_plan.gd, `box`).
##
## The other pieces are drawn by their zones, and are always full: the sacks, hides, butts and bricks of the kitchen, the eight bays of the store, the charcoal of the
## forge, the two barley chests of the stable, the nine laid tables of the market.

const Kit := preload("res://sanctum/sn_kit.gd")
const P := preload("res://black_ninth/bn_props.gd")
const B := preload("res://black_ninth/bn_beds.gd")

## place -> [zone, [[the plan's piece, what is drawn, comes and goes, its size (w, h, d), its places [x, y, z, yaw in degrees]] ...]], in the zone's own axes
static func rows() -> Dictionary:
	var out := {
		"ron": ["court", [["chest", "chest", false, Vector3(0.95, 0.48, 0.52), [[-51.60, 0, 9.75, 90], [-51.60, 0, 10.85, 90]]]]],
		"s2": ["s2", [["kist", "kist", false, Vector3(0.62, 0.36, 0.40), [[-10.0, 0, 0.0, 90], [-10.0, 0, -0.75, 90]]]]],
		"s3": ["s3", [["chest", "chest", false, Vector3(0.95, 0.48, 0.52), [[-0.60, 0, 9.80, 180], [0.50, 0, 9.85, 180], [-9.30, 0, -2.0, 90]]]]],
		"s5": ["s5", [["jar", "jar", false, Vector3(0.40, 0.52, 0.40), [[-6.0, 0, 8.90, 180]]]]],
		"s6": ["s6", [["jar", "jar", false, Vector3(0.40, 0.52, 0.40), [[8.38, 0, 5.60, 270]]]]],
		"s7": ["s7", [["jar", "jar", false, Vector3(0.40, 0.52, 0.40), [[5.0, 0, -4.30, 0]]]]],
		"s9": ["s9", [["jar", "pot", false, Vector3(0.30, 0.34, 0.30), [[2.58, 0, -5.0, 90]]]]],
		"bench": ["kora", [["jar", "pot", false, Vector3(0.30, 0.34, 0.30), [[-17.95, 0, 34.56, 0]]]]],
		"charity": ["under", [["jar", "jar", false, Vector3(0.40, 0.52, 0.40), [[19.90, 0, 56.90, 0], [20.40, 0, 56.90, 20]]]]],
		"low.heap": ["court", [["wk_pack", "pack", true, Vector3(0.66, 0.29, 0.52), []]]],
		"low.unload": ["court", [["wk_pack", "pack", true, Vector3(0.66, 0.29, 0.52), [[13.6, 0, 1.5, 6], [13.62, 0, 2.15, 0], [14.3, 0, 1.45, 86], [14.35, 0, 2.15, 94], [13.6, 0.30, 1.8, 3]]],
			["keg", "keg", true, Vector3(0.40, 0.46, 0.40), [[19.45, 0, 1.35, 20], [19.95, 0, 1.25, 80], [19.62, 0, 1.85, 140], [20.15, 0, 1.75, 230]]],
			["crate", "crate", true, Vector3(1.25, 0.42, 0.55), [[12.4, 0, 1.5, 93], [12.42, 0.44, 1.55, 93]]]]],
		"new": ["under", [["pack", "pack", true, Vector3(0.66, 0.29, 0.52), []]]],
		"mules": ["court", [["dung", "cake", true, Vector3(0.23, 0.046, 0.23), []]]],
		"forge": ["under", [["bin", "bars", true, Vector3(0.56, 0.062, 0.125), [[-19.6, 0, 74.33, 0], [-19.6, 0, 74.47, 0], [-19.58, 0.064, 74.34, 1], [-19.61, 0.064, 74.48, -1]]],
			["rack", "open", false, Vector3(0.50, 0.22, 0.36), [[-15.2, 0, 70.72, 90], [-15.2, 0, 71.28, 88]]], ["rack", "made", true, Vector3.ZERO, [[-15.2, 0.05, 70.72, 90], [-15.2, 0.05, 71.28, 88]]]]]}
	# what the raids bring, on the corner of the cloth that nothing else lies on: six stand next to one another, three high
	var on := Transform3D(Basis(Vector3.UP, 0.12), Vector3(20.4, 0.014, 9.6))      # (bn_court_week.gd HEAP, and how the cloth lies)
	for y in 3:
		for j in 6:
			var q := on * Vector3(0.10 + 0.70 * (j % 3) + 0.03 * h(j, y), 0.293 * y, -1.62 + 0.56 * floorf(j / 3.0) + 0.02 * h(j, y + 5))
			(out["low.heap"][1][0][4] as Array).append([q.x, q.y, q.z, rad_to_deg(0.12 + 0.08 * h(j, y + 9))])
	# and what is not in a bay of the store yet, between its pillars: twelve to a heap
	for b: Array in [[13.3, 68.4], [13.3, 73.4], [20.75, 68.4]]:
		for y in 3:
			for j in 4:
				(out["new"][1][0][4] as Array).append([b[0] + 0.04 * h(j, y + b[1]), 0.293 * y, b[1] + 0.62 * j + 0.03 * h(j, y + 3), 4.0 * h(j, y + 7)])
	for y in 6:      # the mules' bricks, drying: fifteen to a course
		for j in 15:
			if y * 15 + j < 80:
				(out["mules"][1][0][4] as Array).append([49.62 + 0.235 * (j % 5) + 0.02 * h(j, y), 0.047 * y, 18.98 + 0.235 * floorf(j / 5.0) + 0.02 * h(j, y + 2), 360.0 * h(j, y + 4)])
	return out


static func h(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233 + 3.7) * 43758.5453, 1.0) - 0.5


# ------------------------------------------------------------------ what they look like
static func piece(k: Kit, what: String) -> String:
	match what:
		"chest": return P.chest(k, 0.95, 0.52, 0.48, "n.plank")
		"kist": return P.chest(k, 0.62, 0.40, 0.36, "n.lacr")
		"jar": return B.jar(k, 0.20, 0.52, "n.bas.b", 1)
		"pot": return B.jar(k, 0.15, 0.34, "n.bas.b", 1)
		"keg": return B.keg(k, 0.20, 0.46)
		"crate": return B.crate(k, 1.25, 0.55, 0.42)
		"open": return B.crate(k, 0.50, 0.36, 0.22)
	if k.has_part("st_" + what):
		return "st_" + what
	var q: Kit = k.part("st_" + what, 0.0)
	match what:
		"pack":      # (what goes over the pass goes in hide: the court has the same)
			q.bx("n.hide", -0.33, 0.0, -0.26, 0.33, 0.29, 0.26, 0.045, "")
			for x: float in [-0.17, 0.17]:
				q.bx("n.ropek", x - 0.012, -0.004, -0.268, x + 0.012, 0.297, 0.268, 0.004, "")
			q.bx("n.ropek", -0.338, 0.13, -0.268, 0.338, 0.153, 0.268, 0.004, "")
		"cake":      # what they burn, as the mules leave it: the kitchen has the yaks'
			q.lathe("n.dung", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.095, 0.0), Vector2(0.115, 0.012), Vector2(0.112, 0.034), Vector2(0.085, 0.046), Vector2(0.0, 0.040)]), 11)
		"bars":      # four short bars and two turns of wire: thirty kilograms
			for x: float in [-0.031, 0.031]:
				for y: float in [0.0, 0.031]:
					q.bx("n.iron", -0.28, y, x - 0.029, 0.28, y + 0.030, x + 0.029, 0.003)
			for x: float in [-0.19, 0.19]:
				q.bx("n.iron2", x - 0.004, -0.001, -0.0625, x + 0.004, 0.0635, 0.0625, 0.001, "")
		"made":      # hooks, shoes for mules, and things that are nobody's business
			for j in 9:
				var a := 2.4 * j
				var at := Vector3(0.16 * h(j, 1), 0.012 + 0.012 * j, 0.10 * h(j, 2))
				q.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.25 * h(j, 3)), at))
				if j % 3 == 0:
					var u := PackedVector3Array()
					for i in 9:
						var t := lerpf(0.5, TAU - 0.5, i / 8.0)
						u.append(Vector3(sin(t) * 0.062, 0.0, cos(t) * 0.062))
					q.tube("n.iron", u, 0.008, 5, true)
				elif j % 3 == 1:
					q.tube("n.iron", PackedVector3Array([Vector3(-0.12, 0, 0), Vector3(0.08, 0, 0), Vector3(0.12, 0.0, 0.03), Vector3(0.10, 0.0, 0.07), Vector3(0.06, 0, 0.07)]), 0.007, 5, true)
				else:
					q.bx("n.iron2", -0.14, -0.004, -0.018, 0.14, 0.006, 0.018, 0.002, "")
				q.pop()
	return "st_" + what


## a zone's share of it. (After the zone has been built, and after the sim: black_ninth.gd `_build_sim`)
static func draw(z: Node3D) -> void:
	var host: Node = z.get("host")
	var counted: Dictionary = host.get("_counted")
	var all := rows()
	for pid: String in all:
		if str(all[pid][0]) != str(z.get("id")):
			continue
		for r: Array in all[pid][1]:
			var k := Kit.new()
			var nm := piece(k, r[1])
			for q: Array in r[4]:
				k.put(nm, Transform3D(Basis(Vector3.UP, deg_to_rad(float(q[3]))), Vector3(q[0], q[1], q[2])))
			var n := Node3D.new()
			n.name = "Kept_%s_%s" % [pid.replace(".", "_"), r[1]]
			z.add_child(n)
			k.build(n, z.get("mats"), null, z.call("layers"))
			var tag := "%s|%s" % [pid, r[0]]
			for c: Node in n.get_children():
				(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				(c as GeometryInstance3D).visibility_range_end = 45.0 if (r[3] as Vector3).y < 0.1 else 90.0
				if bool(r[2]) and c is MultiMeshInstance3D:
					(c as MultiMeshInstance3D).multimesh.visible_instance_count = 0
					(counted.get_or_add(tag, []) as Array).append((c as MultiMeshInstance3D).multimesh)
			if (r[3] as Vector3) == Vector3.ZERO:
				continue
			var body: Node = z.get("body")
			var L: Array = r[4]
			if r[1] == "cake":      # (one box for the heap of them, and that is there while the first course is)
				L = [[50.09, 0.0, 19.215, 0.0]]
			for i in L.size():
				var cs := CollisionShape3D.new()
				var sh := BoxShape3D.new()
				sh.size = r[3] if r[1] != "cake" else Vector3(1.18, 0.28, 0.71)
				cs.shape = sh
				cs.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(L[i][3]))), Vector3(L[i][0], float(L[i][1]) + sh.size.y * 0.5, L[i][2]))
				cs.disabled = bool(r[2])
				body.add_child(cs)
				if bool(r[2]):
					(counted.get_or_add(tag, []) as Array).append([null, i if r[1] != "cake" else 14, cs])
