extends SceneTree
## Animals and machines in the fight (krator/combat/kcombat_bestiary.gd, kcombat_creature.gd; kparty_combat.add_creature),
## headless:   <godot> --headless --path godot --script res://tests/creature_fight_test.gd
## Every fauna rig the bestiary knows and the Mechs kit's walkers get stats and strikes, and the clips those strikes
## play; the bestiary's measure of each body is held against the rig as drawn, and whoever strikes a beast stands outside
## it on every side (until 2026-12-26 a strike's distance was measured to its middle, and a man fought the tiger from in
## its head: the NEG checks make that again); then fights with nobody at the keys: a lynx against a horse, two pairs whose reaches do not meet, a walker against
## two mules. PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const BINS := 72                 # directions round a body
const SHORT_BLOW := 0.82         # metres: the shortest strike a person has (combat-links' dist_m) ...
const BLOW := 1.3                # ... and what most of them want
const HALF_DEEP := 0.2           # half a person's depth
const TALL := 1.75               # ... and his height
const NEAR := 0.2                # metres a size may be off the rig: a tenth at either end
# sizes that are not the rig's whole outline, as the bestiary once had them: one its rig has in no pose, one with its
# saddlebags on
const NOT_ITS_SIZE := {"br_arena_tiger": Vector3(0.95, 1.84, 2.65), "horse": Vector3(1.19, 2.04, 2.46)}

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func flat0(_x: float, _z: float) -> float:
	return 0.0


func new_fight() -> Node:
	var c := PartyCombat.new()
	c.name = "Combat"
	root.add_child(c)
	c.setup(null, false)
	return c


## steps the fight until it is over (or `seconds` pass); returns the winner ("" if none)
func run(combat: Node, seconds: float) -> String:
	var won := [""]
	combat.fight_over.connect(func(w: String) -> void: won[0] = w)
	var t := 0.0
	while t < seconds and won[0] == "":
		combat.call("step", 0.05)
		t += 0.05
	return won[0]


## a rig as it stands (skinned here: headless there is no renderer to ask): how far it goes [ahead, behind, to a side] from
## the place a fight measures to (up to `up`), how high from its feet to its top, and how far out in each of BINS
## directions, up to a person's height (a flyer's head and wings are over his)
func outline(c: KCombatCreature, up: float = INF) -> Dictionary:
	var box := [0.0, 0.0, 0.0]
	var low := INF
	var top := -INF
	var rad := PackedFloat32Array()
	rad.resize(BINS)
	c.ap.play(c.idle_clip)
	c.ap.advance(0.3)
	var inv := c.global_transform.affine_inverse()
	for n: Node in c.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var sk: Skeleton3D = null
		if mi.skin != null and not mi.skeleton.is_empty():
			sk = mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var mats: Array[Transform3D] = []
		if sk != null:
			sk.force_update_all_bone_transforms()
			for i in mi.skin.get_bind_count():
				var b := mi.skin.get_bind_bone(i)
				if b < 0:
					b = sk.find_bone(mi.skin.get_bind_name(i))
				mats.append(sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(i) if b >= 0 else Transform3D.IDENTITY)
		var to := inv * mi.global_transform
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var skinned: bool = sk != null and arr[Mesh.ARRAY_BONES] != null and arr[Mesh.ARRAY_WEIGHTS] != null
			var per: int = (arr[Mesh.ARRAY_WEIGHTS].size() / vs.size()) if skinned else 0
			for i in range(0, vs.size(), maxi(1, vs.size() / 9000)):
				var v := vs[i]
				if skinned:
					var q := Vector3.ZERO
					var sum := 0.0
					for k in per:
						var w := float(arr[Mesh.ARRAY_WEIGHTS][i * per + k])
						if w > 0.0:
							q += (mats[int(arr[Mesh.ARRAY_BONES][i * per + k])] * v) * w
							sum += w
					if sum > 0.0:
						v = q / sum
				v = to * v
				low = minf(low, v.y)
				top = maxf(top, v.y)
				if v.y < up:
					box = [maxf(box[0], v.z), maxf(box[1], -v.z), maxf(box[2], absf(v.x))]
				if v.y < TALL:
					var at := posmod(roundi(atan2(v.x, v.z) / TAU * BINS), BINS)
					rad[at] = maxf(rad[at], Vector2(v.x, v.z).length())
	return {"box": box, "tall": top - low, "rad": rad}


## how far a size (width, height, length) is off the whole outline of the rig as drawn, where it is furthest off
func off_size(size: Vector3, drawn: Dictionary) -> float:
	var b: Array = drawn["box"]
	var d := (size - Vector3(2.0 * float(b[2]), float(drawn["tall"]), float(b[0]) + float(b[1]))).abs()
	return maxf(d.x, maxf(d.y, d.z))


## how near the middle of somebody `d` metres off, in direction `a` off its nose, is to that body
func clear_of(rad: PackedFloat32Array, a: float, d: float) -> float:
	var least := d
	for i in BINS:
		var off := absf(wrapf(TAU * i / BINS - a, -PI, PI))
		if off >= PI * 0.5:
			continue
		# (all of the body from its middle out to rad[i] is flesh: the nearest of that line to him)
		var on := minf(rad[i], d * cos(off))
		least = minf(least, sqrt(maxf(0.0, d * d + on * on - 2.0 * d * on * cos(off))))
	return least


## a person, no clothes to load: what is measured is where he stands
func _man(combat: Node, at: Vector3, floor_y: float = 0.0) -> KFightBody:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_male")
	var holder := Node3D.new()
	combat.add_child(holder)
	holder.position = at + Vector3(0.0, floor_y, 0.0)
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, "man", func(_x: float, _z: float) -> float: return floor_y)
	combat.add_child(b)
	return b


## how near the middle of `man` is to a beast's skin as it stands and is turned now (0: in it)
func _off_skin(rad: PackedFloat32Array, c: KCombatCreature, man: Node3D) -> float:
	var d := Vector2(man.position.x - c.position.x, man.position.z - c.position.z)
	return clear_of(rad, angle_difference(c.yaw, atan2(d.x, d.y)), d.length())


## somebody `from` metres before a beast is brought up to it by `how` (an arm of KCombatArms, or "harpoon": the Stalker he is then),
## or it to him; neither does anything else. {ok, came (how far off its middle he was brought), least (the nearest he was to
## its skin on the way and after)}. `old`: his distance taken from its middle
func _brought(how: String, c: KCombatCreature, from: float, old: bool) -> Dictionary:
	var cb := new_fight()
	cb.add_child(c)
	var skin := outline(c)["rad"] as PackedFloat32Array
	if old:
		c.spec["body"] = [HALF_DEEP, HALF_DEEP, HALF_DEEP]
	var man: Node3D = null
	var f := {}
	var fc: Dictionary = cb.call("add_creature", c, "foe")
	if how == "harpoon":
		man = KMechBody.new().take(KCombatStalker.make("st_harpooner", cb.get("director"), cb.get("links")), "Stalker", flat0)
		cb.add_child(man)
		man.position.z = from
		f = cb.call("enlist_mech", man, "party")
	else:
		man = _man(cb, Vector3(0.0, 0.0, from))
		f = cb.call("add_body", man, "party")
	for b: Node3D in [c, man]:
		b.set("manual", true)
	if c.crew != null:
		var driver := Node3D.new()
		cb.add_child(driver)
		c.crew.board(driver)
	cb.call("step", 0.05)
	var out := {"ok": true, "came": INF, "least": INF}
	if how == "harpoon":
		out["ok"] = not ((cb.get("director") as KCombatDirector).begin_exchange(f["brain"], fc["brain"], "stalker_harpoon_reel", "hit") as Dictionary).is_empty()
	else:
		cb.call("arm", man, how)
		out["ok"] = bool((cb.call("fire_arm", man, how) as Dictionary)["ok"])
	for i in 50:
		cb.call("step", 0.05)
		out["least"] = minf(float(out["least"]), _off_skin(skin, c, man))
		out["came"] = minf(float(out["came"]), Vector2(man.position.x - c.position.x, man.position.z - c.position.z).length())
	cb.queue_free()
	return out


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame                            # (until the tree lives a hidden cage's mesh says it is seen)
	# ---- the bestiary ----
	var bad := []
	for k: String in KCombatBestiary.FAUNA.keys():
		var sp := KCombatBestiary.fauna(k)
		var rows := KCombatBestiary.links_for(sp)
		if float(sp["hp"]) <= 0.0 or rows.is_empty() or float(sp["reach"]) < 0.7:
			bad.append(k)
	ok("every fauna species has hit points, a reach and its strikes", bad.is_empty(), str(bad))
	var sp_horse := KCombatBestiary.fauna("horse")
	var sp_mam := KCombatBestiary.fauna("two-snout-mammoth")
	var sp_moth := KCombatBestiary.fauna("lodestar_moth")
	ok("hit points follow bulk: a moth, a horse, a mammoth", float(sp_moth["hp"]) < float(sp_horse["hp"]) and float(sp_horse["hp"]) < float(sp_mam["hp"]),
		"%.0f < %.0f < %.0f" % [sp_moth["hp"], sp_horse["hp"], sp_mam["hp"]])
	var low := KCombatBestiary.links_for(KCombatBestiary.fauna("rust_crab"))[0] as Dictionary
	ok("a low animal goes for the legs", String(low["target_zone"]).ends_with("_leg"), String(low["target_zone"]))
	var blows := {}
	for k3: String in KCombatBestiary.FAUNA.keys():
		var sp3 := KCombatBestiary.fauna(k3)
		var mine := KCombatBestiary.links_for(sp3)
		sp3.erase("hit")                                  # (what its own line in FAUNA adds)
		var kin := KCombatBestiary.links_for(sp3)
		if mine != kin:
			blows[k3] = float(mine[0]["base_dmg"]) / float(kin[0]["base_dmg"])
	ok("a species' blows are what its family and its bulk make them; the shell beetle's alone are a little lighter",
		blows.size() == 1 and float(blows.get("br_staghorn_beetle", 1.0)) < 1.0 and float(blows.get("br_staghorn_beetle", 0.0)) > 0.9, str(blows))
	var m_small := KCombatBestiary.mech("x", {"w": 1.0, "d": 1.0, "h": 1.6})
	var m_large := KCombatBestiary.mech("y", {"w": 4.0, "d": 4.0, "h": 9.0})
	ok("a walker's family by its height", m_small["family"] == "mech_small" and m_large["family"] == "mech_large")
	var st_m := KCombatBestiary.stats_for(m_large)
	st_m.apply_limb_damage("chest", 30.0, "cut", true)
	ok("a machine is plate: it does not bleed, and an EMP reaches it", float(st_m.limbs["chest"]["bleed_rate"]) == 0.0 and st_m.status.is_machine)
	var st_h := KCombatBestiary.stats_for(sp_horse)
	st_h.apply_limb_damage("chest", 30.0, "cut", true)
	ok("an animal bleeds", float(st_h.limbs["chest"]["bleed_rate"]) > 0.0)

	# ---- the bodies: every fauna rig, with its strikes' clips ----
	var spawner := KratorCaravanSpawner.new()
	root.add_child(spawner)
	var missing := []
	var built := 0
	var unlike := []                               # rigs whose body is not where the bestiary has it
	var sizes := []                                # ... and whose size, which their hit points come from, is not theirs
	var caught := []                               # ... and that would be told from the sizes in NOT_ITS_SIZE
	var tight := []                                # rigs that somebody who strikes them stands in, or against
	var least := INF
	var in_it := []                                # ... and that he stood in while his distance was taken from the middle
	for k2: String in KCombatBestiary.FAUNA.keys():
		var c := KCombatCreature.fauna(spawner, k2, flat0)
		if c == null:
			missing.append(k2 + " (no rig)")
			continue
		built += 1
		root.add_child(c)
		var drawn := outline(c)
		var body: Array = c.spec["body"]
		for i in 3:
			if absf(float(drawn["box"][i]) - float(body[i])) > 0.1:
				unlike.append("%s %s: %.2f, drawn %.2f" % [k2, ["ahead", "behind", "side"][i], body[i], drawn["box"][i]])
		if off_size(c.spec["size"], drawn) > NEAR:
			sizes.append("%s %s, drawn %.2f wide, %.2f high, %.2f long" % [k2, c.spec["size"], 2.0 * float(drawn["box"][2]), drawn["tall"], float(drawn["box"][0]) + float(drawn["box"][1])])
		if NOT_ITS_SIZE.has(k2) and off_size(NOT_ITS_SIZE[k2], drawn) > NEAR:
			caught.append("%s off by %.2f m" % [k2, off_size(NOT_ITS_SIZE[k2], drawn)])
		var worst := INF
		var was := INF
		for i in BINS:
			var a := TAU * i / BINS
			worst = minf(worst, clear_of(drawn["rad"], a, SHORT_BLOW + KCombatAI.girth_toward(c, Vector3(sin(a), 0.0, cos(a)))))
			was = minf(was, clear_of(drawn["rad"], a, SHORT_BLOW))
		least = minf(least, worst)
		if worst < HALF_DEEP:
			tight.append("%s %.2f m" % [k2, worst])
		if was < HALF_DEEP:
			in_it.append(k2)
		for mv: String in c.spec["moves"]:
			if not c.ap.has_animation("kc_" + mv):
				missing.append("%s kc_%s" % [k2, mv])
		for nm: String in ["knock_down", "ual_get_up", "hit_body", c.idle_clip, c.move_clip]:
			if not c.ap.has_animation(nm):
				missing.append("%s %s" % [k2, nm])
		c.free()
	ok("every fauna rig is a fighter with its clips", missing.is_empty() and built == KCombatBestiary.FAUNA.size(), "%d built; %s" % [built, str(missing)])
	ok("each body goes as far ahead, behind and to a side as the bestiary has it", unlike.is_empty(), str(unlike))
	ok("the size its hit points come from is its whole outline, for every one of them", sizes.is_empty(), str(sizes))
	ok("NEG: a size its rig never has, and one with its tack on, would be caught", caught.size() == NOT_ITS_SIZE.size(), str(caught))
	ok("whoever strikes a beast, from any side, stands outside it", tight.is_empty(), "at the least %.2f m from his middle to its skin; %s" % [least, str(tight)])
	ok("NEG: his distance taken from its middle, he stands in it", in_it.size() > built / 2, "in %d of %d" % [in_it.size(), built])

	# ---- the Mechs kit's walkers ----
	var loader := KratorVehiclesLoader.new()
	loader.load_textures = false
	var mech_keys := ["an_trooper", "iz_catulus", "iz_lictor", "iz_castra", "st_blade"]
	var mbad := []
	var fams := {}
	for mk: String in mech_keys:
		var mc := KCombatCreature.mech(loader, mk, 0, flat0)
		if mc == null:
			mbad.append(mk)
			continue
		fams[mk] = mc.spec["family"]
		for mv2: String in mc.spec["moves"]:
			if not mc.ap.has_animation("kc_" + mv2):
				mbad.append("%s kc_%s" % [mk, mv2])
		mc.free()
	ok("the Mechs kit's walkers are fighters with their clips", mbad.is_empty(), "%s %s" % [str(mbad), str(fams)])
	var walkers := {}
	for id: String in ((JSON.parse_string(FileAccess.get_file_as_string("res://data/vehicles/mechs.glb.json")) as Dictionary)["prototypes"] as Dictionary):
		walkers[id.get_slice("#", 0)] = true
	unlike = []
	tight = []
	in_it = []
	least = INF
	var most := 0.0                                # ... and how far off its legs he stands at the widest, all round
	var most_at := ""
	for wk: String in walkers:
		var wc := KCombatCreature.mech(loader, wk, 0, flat0)
		root.add_child(wc)
		var drawn := outline(wc, KCombatBestiary.MECH_UP)
		for i in 3:
			if absf(float(drawn["box"][i]) - float(wc.spec["body"][i])) > 0.1:
				unlike.append("%s %s: %.2f, drawn %.2f" % [wk, ["ahead", "behind", "side"][i], wc.spec["body"][i], drawn["box"][i]])
		var worst := INF
		var was := INF
		var mean := 0.0
		for i in BINS:
			var a := TAU * i / BINS
			var off := clear_of(drawn["rad"], a, BLOW + KCombatAI.girth_toward(wc, Vector3(sin(a), 0.0, cos(a))))
			worst = minf(worst, off)
			mean += off / BINS
			was = minf(was, clear_of(drawn["rad"], a, BLOW))
		least = minf(least, worst)
		if mean > most and wk != "an_lifter":          # (that one hangs in the air: he stands under it)
			most = mean
			most_at = wk
		if worst < HALF_DEEP:
			tight.append("%s %.2f m" % [wk, worst])
		if was < HALF_DEEP:
			in_it.append(wk)
		wc.free()
	ok("each walker's body, up to a beast's head, is as the bestiary has it", walkers.size() >= 25 and unlike.is_empty(), "%d walkers; %s" % [walkers.size(), str(unlike)])
	ok("whoever strikes a walker, from any side, stands outside its legs and not far off", tight.is_empty() and most < 2.3, "at the least %.2f m from his middle to them; at the most, all round, %.2f m (%s); %s" % [least, most, most_at, str(tight)])
	ok("NEG: his distance taken from its middle, he stands in them", in_it.size() > walkers.size() / 2, "in %d of %d" % [in_it.size(), walkers.size()])

	# ---- a blow begun in its body is struck from outside it ----
	for old: bool in [false, true]:
		var cl := new_fight()
		var tiger := KCombatCreature.fauna(spawner, "br_arena_tiger", flat0)
		var cat := KCombatCreature.fauna(spawner, "suevite_lynx", flat0)
		cl.add_child(tiger)
		cl.add_child(cat)
		cat.position = Vector3(0.0, 0.0, 1.0)      # (between its shoulders)
		if old:
			tiger.spec["body"] = [HALF_DEEP, HALF_DEEP, HALF_DEEP]
		for b2: KCombatCreature in [tiger, cat]:
			cl.call("add_creature", b2, "foe" if b2 == tiger else "party")
			b2.manual = true                       # (it does nothing of itself)
		var at_blow := [-1.0]
		(cl.get("director") as KCombatDirector).exchange_contact.connect(func(_e: Dictionary, _r: Dictionary) -> void: at_blow[0] = cat.position.z)
		var began: Dictionary = cl.call("use_move", cat, "suevite_lynx:bite")
		for i in 40:
			if at_blow[0] < 0.0:
				cl.call("step", 0.05)
		var nose := float(KCombatBestiary.BODY["br_arena_tiger"][0])
		if old:
			ok("NEG: ... and from within, the distance taken from its middle", bool(began["ok"]) and at_blow[0] > 0.0 and at_blow[0] < nose, "%.2f m from its middle, its nose at %.2f" % [at_blow[0], nose])
		else:
			ok("a blow begun in its body is struck from outside it", bool(began["ok"]) and at_blow[0] > nose + HALF_DEEP, "%.2f m from its middle, its nose at %.2f" % [at_blow[0], nose])
		cl.queue_free()

	# ---- it comes round onto a man at its flank: its head shoves him out of its way ----
	for how: String in ["standing", "lying", "over it"]:
		var cs := new_fight()
		var tig := KCombatCreature.fauna(spawner, "br_arena_tiger", flat0)
		cs.add_child(tig)
		var man := _man(cs, Vector3(1.5, 0.0, 0.0), 3.0 if how == "over it" else 0.0)
		var skin := outline(tig)["rad"] as PackedFloat32Array
		cs.call("add_creature", tig, "foe")
		cs.call("add_body", man, "party")
		tig.manual = true
		man.manual = true                          # (neither does anything of itself: what moves him is the beast)
		if how == "lying":
			((cs.get("by_member") as Dictionary)[man]["brain"] as KCombatBrain).enter_downed("knock_down", "ual_get_up", 60.0)
		for i in 10:
			cs.call("step", 0.05)
		var stood := man.position.x
		tig.yaw = PI * 0.5
		tig.rotation.y = tig.yaw
		var in_way := _off_skin(skin, tig, man)
		for i in 10:
			cs.call("step", 0.05)
		if how != "standing":
			ok("NEG: ... one %s it does not" % ("lying there" if how == "lying" else "on a floor 3 m up"), absf(man.position.x - 1.5) < 0.05 and _off_skin(skin, tig, man) == 0.0, "%.2f m from its middle" % man.position.x)
		else:
			ok("one at its flank stands where he stood", absf(stood - 1.5) < 0.01, "%.2f m from its middle" % stood)
			ok("... and as it turns to him its head shoves him out of its way", in_way == 0.0 and _off_skin(skin, tig, man) > 0.1 and tig.position.length() < 0.01,
				"%.2f m from its skin as it came round, %.2f half a second on; it moved %.2f m" % [in_way, _off_skin(skin, tig, man), tig.position.length()])
		cs.queue_free()

	# ---- brought up to a beast, or it to him, nobody ends in its body ----
	for row: Array in [["teleporter", "br_arena_tiger", 10.0, "one who steps out of the air beside a beast"],
			["grapple", "br_arena_tiger", 10.0, "one who reels a beast in on a claw"], ["grapple", "iz_scorpio", 10.0, "one whom the claw reels in to a walker"],
			["harpoon", "br_arena_tiger", 5.0, "a Stalker who harpoons a beast"]]:
		var got: Array = []
		var ahead := 0.0                           # (how far its body goes his way: a walker's feet)
		for old: bool in [false, true]:
			var bc := KCombatCreature.fauna(spawner, row[1], flat0) if KCombatBestiary.FAUNA.has(row[1]) else KCombatCreature.mech(loader, row[1], 0, flat0)
			ahead = bc.spec["body"][0]
			got.append(_brought(row[0], bc, row[2], old))
		var say := func(g: Dictionary) -> String: return "%.2f m from its middle, which goes %.2f his way; %.2f from its skin" % [g["came"], ahead, g["least"]]
		ok("%s stands outside it" % row[3], bool(got[0]["ok"]) and float(got[0]["came"]) < float(row[2]) - 0.5 and float(got[0]["came"]) > ahead and float(got[0]["least"]) >= HALF_DEEP, say.call(got[0]))
		ok("NEG: ... and in it, his distance taken from its middle", bool(got[1]["ok"]) and float(got[1]["came"]) < ahead, say.call(got[1]))

	# ---- an arm's distance is to its near side too: 6 m from the tiger's middle he has it before him ----
	var cm := new_fight()
	var tg := KCombatCreature.fauna(spawner, "br_arena_tiger", flat0)
	cm.add_child(tg)
	var layer := _man(cm, Vector3(0.0, 0.0, 6.0))
	cm.call("add_creature", tg, "foe")
	cm.call("add_body", layer, "party")
	cm.call("arm", layer, "mines")
	var close: Dictionary = cm.call("fire_arm", layer, "mines")
	layer.position.z = 6.0 + float(KCombatBestiary.BODY["br_arena_tiger"][0])
	var clear: Dictionary = cm.call("fire_arm", layer, "mines")
	ok("a mine wants 5 m from him to its nose, not to its middle", not bool(close["ok"]) and String(close["why"]).begins_with("Too close") and bool(clear["ok"]), "%s; from as far as its nose goes further, %s" % [close["why"], "he lays it" if clear["ok"] else clear["why"]])
	cm.queue_free()

	# ---- one of its own side, walked by hand, comes up to it: it does not slide away from him, nor he into it ----
	var cw := new_fight()
	var own := KCombatCreature.fauna(spawner, "two-snout-mammoth", flat0)
	cw.add_child(own)
	var keeper := _man(cw, Vector3(0.0, 0.0, 9.0))
	cw.call("add_creature", own, "party")
	cw.call("add_body", keeper, "party")
	keeper.manual = true
	var jerk := 0.0
	for i in 100:
		var was_z := keeper.position.z
		keeper.position.z -= 1.6 * 0.05            # (on his way through it)
		cw.call("step", 0.05)
		jerk = maxf(jerk, keeper.position.z - was_z)
	var nose_m := float(KCombatBestiary.BODY["two-snout-mammoth"][0])
	ok("a beast gives no way to one of its own who walks up to it, and he does not walk into it", own.position.length() < 0.01 and absf(keeper.position.z - nose_m) < 0.25 and jerk < 0.02,
		"it moved %.2f m; he came to %.2f m from its middle, its nose at %.2f, thrown back %.2f m at the most" % [own.position.length(), keeper.position.z, nose_m, jerk])
	cw.queue_free()

	# ---- a lynx against a horse ----
	var combat := new_fight()
	var horse := KCombatCreature.fauna(spawner, "horse", flat0)
	var lynx := KCombatCreature.fauna(spawner, "suevite_lynx", flat0)
	combat.add_child(horse)
	combat.add_child(lynx)
	horse.position = Vector3(0, 0, 0)
	lynx.position = Vector3(6, 0, 3)
	var fh: Dictionary = combat.call("add_creature", horse, "party")
	var fl: Dictionary = combat.call("add_creature", lynx, "foe")
	ok("each is enlisted with its own strikes", not fh.is_empty() and not fl.is_empty() and (fl["ai"] as KCombatAI).moves().size() == 2 and String(((fl["ai"] as KCombatAI).moves()[0] as Dictionary)["attack"]).begins_with("suevite_lynx:"))
	var start := Vector2(lynx.position.x, lynx.position.z).distance_to(Vector2.ZERO)
	var played := {}
	var t := 0.0
	var winner := [""]
	combat.fight_over.connect(func(w: String) -> void: winner[0] = w)
	while t < 120.0 and winner[0] == "":
		combat.call("step", 0.05)
		t += 0.05
		for c2: KCombatCreature in [horse, lynx]:
			if c2.ap.current_animation.begins_with("kc_"):
				played[c2.ap.current_animation] = true
		if t > 1.0 and t < 1.1:
			start = minf(start, 99.0)
	ok("they close and strike: strikes are exchanged and their clips play", int(combat.get("exchanges")) > 0 and played.size() >= 2, "%d exchanges; %s" % [combat.get("exchanges"), str(played.keys())])
	ok("the fight ends with one of them down", winner[0] != "", "winner %s after %.1f s" % [winner[0], t])
	var loser: KCombatCreature = lynx if winner[0] == "party" else horse
	# its fall plays, and it lies on its side
	for i in 30:
		combat.call("step", 0.05)
	ok("the one down falls onto its side and lies there", absf(loser.pose.rotation.z) > 1.2, "roll %.2f" % loser.pose.rotation.z)
	combat.queue_free()

	# ---- one that has got inside the other's reach, and is after it as fast as it backs off: they do not walk away so for good ----
	var two_met := func(pair: Array, off_m: float) -> Array:
		var c0 := new_fight()
		var both: Array = pair.map(func(key: String) -> KCombatCreature: return KCombatCreature.fauna(spawner, key, flat0))
		for i2 in 2:
			c0.add_child(both[i2])
			both[i2].position = Vector3(off_m * (i2 - 0.5), 0, 0)
			c0.call("add_creature", both[i2], ["party", "foe"][i2])
		return [c0] + both
	for pair: Array in [["mule", "great-aurochs"], ["suevite_lynx", "br_staghorn_beetle"]]:
		var two: Array = two_met.call(pair, 6.0)
		var c1: Node = two.pop_front()
		var over := [false]
		c1.connect("fight_over", func(_w: String) -> void: over[0] = true)
		var t1 := 0.0
		var off := 0.0
		while t1 < 60.0 and not over[0]:
			c1.call("step", 0.05)
			t1 += 0.05
			off = maxf(off, maxf(two[0].position.length(), two[1].position.length()))
		ok("a %s and a %s, whose reaches do not meet, do not walk off but fight it out" % pair, over[0] and off < 40.0, "%.0f m off after %.0f s, %d blows" % [off, t1, c1.get("exchanges")])
		c1.queue_free()
	# (nose to nose, as near as two bodies come, and a blow that wants three metres more)
	var nose := func(key: String) -> float: return float(KCombatBestiary.BODY[key][0])
	var stands: float = nose.call("mule") + nose.call("great-aurochs")
	var near_two: Array = two_met.call(["mule", "great-aurochs"], stands)
	var c1n: Node = near_two.pop_front()
	for i2 in 2:
		near_two[i2].yaw = PI * (0.5 - i2)
	var big: Dictionary = c1n.get("by_member")[near_two[1]]
	var blow: Dictionary = ((big["ai"] as KCombatAI).moves()[0] as Dictionary).duplicate()
	blow["dist_m"] = nose.call("great-aurochs") + 3.0
	(c1n.get("director") as KCombatDirector).begin_exchange(big["brain"], c1n.get("by_member")[near_two[0]]["brain"], blow)
	var stood: Vector3 = near_two[1].position
	var hit := [false]
	(c1n.get("director") as KCombatDirector).exchange_contact.connect(func(_e: Dictionary, _r: Dictionary) -> void: hit[0] = true)
	for i3 in 60:
		if not hit[0]:
			c1n.call("step", 0.05)
	var drew: float = (near_two[1].position - stood).length()
	ok("one that strikes from metres too near draws back for its blow by a stride, no more", hit[0] and drew > 0.3 and drew <= KCombatDirector.BACK_M + 0.01, "%.2f m; it strikes from %.1f m and stood at %.1f" % [drew, blow["dist_m"], stands - float(nose.call("mule"))])
	c1n.queue_free()

	# ---- a walker against two mules ----
	var c2f := new_fight()
	var walker := KCombatCreature.mech(loader, "iz_lictor", 0, flat0)
	var mule_a := KCombatCreature.fauna(spawner, "mule", flat0)
	var mule_b := KCombatCreature.fauna(spawner, "mule", flat0)
	for b: Node3D in [walker, mule_a, mule_b]:
		c2f.add_child(b)
	walker.position = Vector3(0, 0, 0)
	mule_a.position = Vector3(7, 0, 0)
	mule_b.position = Vector3(-6, 0, 4)
	mule_b.who = "Mule 2"
	# (a walker works only with a pilot in its seat, kmech_crew.gd: a driver who is not in the fight sits in it)
	var driver := Node3D.new()
	driver.name = "Driver"
	c2f.add_child(driver)
	walker.crew.board(driver)
	c2f.call("add_creature", walker, "foe")
	c2f.call("add_creature", mule_a, "party")
	c2f.call("add_creature", mule_b, "party")
	var w2 := run(c2f, 180.0)
	var ws := (c2f.call("fighter", walker) as Dictionary)["stats"] as KCombatStats
	ok("the walker beats two mules", w2 == "foe", "winner %s; walker %s" % [w2, c2f.call("condition", walker)])
	ok("... and its plate took their blows without bleeding", ws.blood_pool >= ws.max_blood_pool - 0.01)

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
