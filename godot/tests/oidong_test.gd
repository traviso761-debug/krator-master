extends SceneTree
## The Oidong Valley's headless test (godot/oidong.gd; Guari's harness shape, godot/tests/guari_test.gd):
##   & <godot> --headless --path godot --script res://tests/oidong_test.gd
## Each station in turn (longsong, cataract, and mirror in the High Rift): the data, the scene, the ground (its three rings on the valley's eroded land, the
## valley's far land at 500 m, the valley's texture set, the climate pass and the snow line), the walls standing over the seat,
## the river falling all the way and its water, the lakes, the plants by their belts (none in the river, none on a face, the
## lotus alone in water; each with a negative), the meadow's sward, the Cataract's table, cauldron, pool and curtain, no text
## in the world, and the real walker on the seat. Every check prints PASS or FAIL; any FAIL exits 1.

const STATIONS := ["longsong", "cataract", "mirror"]
const SHARED := ["res://data/oidong-valley/region/height.f32", "res://data/oidong-valley/region/meta.json",
	"res://data/ground_layers/oidong/layers.json", "res://oidong.tscn", "res://data/world-oidong-highrift/flora/protos.json"]
const RING_FILES := ["ground.json", "near.bin", "mid.bin", "wide.bin", "near_wet.bin", "mid_wet.bin", "near_clim.bin", "mid_clim.bin", "wide_clim.bin"]

var scene: Node3D = null
var si := -1
var frame := 0
var fails := 0
var passes := 0
var _t0 := 0
var _t_sward := 0
var _portals := {}
var _mon_rooms := {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in SHARED:
		if not FileAccess.file_exists(f):
			missing.append(f)
	for s: String in STATIONS:
		for f: String in RING_FILES:
			if not FileAccess.file_exists("res://data/oidong-valley/%s/%s" % [s, f]):
				missing.append(s + "/" + f)
	ok("the valley's region, its stations, its texture set, the flora library and the scene are present (valley_land.py --region; bake_valley.py; pack_ground_layers.py --set oidong)",
		missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	_next_station()


func _next_station() -> void:
	if scene != null:
		var fl: Node = scene.get("flora")
		if fl != null:
			fl.call("settle")
		scene.queue_free()
		scene = null
	si += 1
	frame = 0
	_t0 = Time.get_ticks_msec()
	_t_sward = 0
	if si >= STATIONS.size():
		print("oidong_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://oidong.tscn") as PackedScene).instantiate() as Node3D
	scene.set("station", STATIONS[si])
	root.add_child(scene)
	print("-- %s: scene ready in %d ms" % [STATIONS[si], Time.get_ticks_msec() - t0])


func _physics_process(_dt: float) -> bool:
	if scene == null:
		return false
	frame += 1
	if frame == 3:
		_check_ground()
		_check_water()
		_check_flora()
		_check_no_text()
		_check_shrines()
		_check_hamlets()
		_check_monastery()
		if STATIONS[si] == "cataract":
			_check_cataract()
		# the walker on the seat's meadow: at Longsong the seat is in the monastery's grounds, so on the meadow before its gate
		var mo: RefCounted = scene.get("monastery")
		var sp: Vector3 = mo.call("to_world", Vector3(0.0, 0.0, -420.0)) if mo != null else Vector3.ZERO
		scene.call("_place_walker", sp.x, sp.z)
	elif frame > 3 and frame < 44:
		var w: CharacterBody3D = scene.get("walker")
		w.velocity = Vector3(0, -3.0, 0)
		w.move_and_slide()
	elif frame == 44:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("%s: the walker stands on the seat's ground" % STATIONS[si], absf(w.global_position.y - gy) < 0.6, "walker %.2f, ground %.2f" % [w.global_position.y, gy])
	elif frame >= 70:
		# the sward uploads over its first frames (its rings are built on workers): polled for up to four minutes of wall
		# clock from the scene's seventieth frame (headless frames pass in microseconds: a count of them is no measure on
		# a busy machine; and the clock starts once the scene is up: a station that loads two kit packs on a machine short
		# of memory can take the old two minutes from the station's start to load)
		if _t_sward == 0:
			_t_sward = Time.get_ticks_msec()
		var gr: Node = scene.get("grass")
		var gc: Dictionary = gr.get("last_counts") if gr != null else {}
		if int(gc.get("near", 0)) + int(gc.get("mid", 0)) <= 1000 and Time.get_ticks_msec() - _t_sward < 240000:
			return false
		ok("%s: the meadow's sward round the eye (krator/biome_testbed_grass.gd, valley lush: %s)" % [STATIONS[si], str(gc)],
			gr != null and int(gc.get("near", 0)) + int(gc.get("mid", 0)) > 1000)
		_next_station()
	return false


func _check_ground() -> void:
	var s: String = STATIONS[si]
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = g.get("meta")
	ok("%s: the ground loads" % s, bool((scene.get("metrics") as Dictionary).get("ground_loaded", false)))
	var fw := int(g.get("far_w"))
	var fh := int(g.get("far_h"))
	ok("%s: the far land is the valley's own, 500 m a sample to 120 km" % s,
		(g.get("far_f32") as PackedFloat32Array).size() == fw * fh and fw > 3000 and is_equal_approx(float(g.get("far_step")), 4.0)
		and is_equal_approx(float(g.get("far_cell")), 500.0) and is_equal_approx(float(g.get("far_half")), 120000.0), "%d x %d" % [fw, fh])
	var y0: float = g.call("height_at", 0.0, 0.0)
	ok("%s: the seat stands where ground.json says" % s, absf(y0 - float(m["datum_m"])) < 0.5, "%.2f against %.2f" % [y0, float(m["datum_m"])])
	# the rings agree at their seams: on each finer ring's edge its own height is the coarser ring's there (the bake eases
	# each ring's outer band into the next one's surface), to the precision of a bilinear read
	var bad := 0
	var worst := 0.0
	for ring: Array in [["_near_at", "_mid_at", float(g.get("h_near")), 0.5], ["_mid_at", "_wide_at", float(g.get("h_mid")), 2.0], ["_wide_at", "far_at", float(g.get("h_wide")), 8.0]]:
		for k in range(16):
			var a := TAU * (float(k) + 0.37) / 16.0
			var r: float = float(ring[2]) / maxf(absf(cos(a)), absf(sin(a))) - 0.01
			var d := absf(float(g.call(str(ring[0]), cos(a) * r, sin(a) * r)) - float(g.call(str(ring[1]), cos(a) * r, sin(a) * r)))
			worst = maxf(worst, d / float(ring[3]))
			if d > float(ring[3]):
				bad += 1
	ok("%s: no step at a ring's seam (48 points: within 0.5 m, 2 m and 8 m)" % s, bad == 0, "worst %.2f of its allowance, %d over" % [worst, bad])
	# THE WALLS: both stand over the seat's horizon (the bake's own measure, and read again off the drawn rings)
	var wd: Array = (m["ground"] as Dictionary).get("wall_deg", [0, 0])
	var top_n := -90.0
	var top_s := -90.0
	for k in range(1, 240):
		var r := 500.0 * float(k)
		for off: float in [-0.5, -0.25, 0.0, 0.25, 0.5]:
			top_n = maxf(top_n, rad_to_deg(atan2(float(scene.call("height_at", r * off, -r)) - y0, r)))
			top_s = maxf(top_s, rad_to_deg(atan2(float(scene.call("height_at", r * off, r)) - y0, r)))
	if s == "mirror":
		ok("mirror: the High Rift lies under the Ricochet's wall: over 5 degrees above the seat's horizon to the north (its far side is 60 km off)", top_n > 5.0,
			"north %.1f, south %.1f; the bake %s" % [top_n, top_s, str(wd)])
	else:
		ok("%s: the valley is walled: the land stands over 5 degrees above the seat's horizon both ways" % s, top_n > 5.0 and top_s > 5.0,
			"north %.1f, south %.1f; the bake %s" % [top_n, top_s, str(wd)])
	ok("%s: a wall-less ground would fail that check (the floor alone stands %.2f degrees)" % [s, rad_to_deg(atan2(float(m["floor_m"]) + 120.0 - y0, 20000.0))],
		rad_to_deg(atan2(float(m["floor_m"]) + 120.0 - y0, 20000.0)) < 5.0)
	# the climate pass and the meadow
	var mat: ShaderMaterial = g.get("mat_ground")
	var clim: Dictionary = m["climate"]
	ok("%s: the climate pass is on, the snow line the permanent one, the meadow's greens in the cover" % s,
		float(mat.get_shader_parameter("climate_on")) > 0.5 and is_equal_approx(float(mat.get_shader_parameter("snow_line")), float(clim["snowline_permanent_m"]))
		and ((mat.get_shader_parameter("puna_gold") as Vector3).y > (mat.get_shader_parameter("puna_gold") as Vector3).x * 1.5) == (s != "mirror"),
		"snow %d m" % int(float(clim["snowline_permanent_m"])))
	var c0: Vector3 = g.call("clim_at", 0.0, 0.0)
	if s == "mirror":
		ok("mirror: the High Rift's climate is the model's, a dry steppe (250-650 mm)", c0.x > 250.0 and c0.x < 650.0, "%d mm, %.1f C" % [int(c0.x), c0.y])
	else:
		ok("%s: the seat's climate is a meadow's (over 700 mm, over 8 C)" % s, c0.x > 700.0 and c0.y > 8.0, "%d mm, %.1f C" % [int(c0.x), c0.y])
	ok("%s: the valley's texture set is on the ground" % s, str(g.get("layers_dir")).ends_with("ground_layers/oidong/"))


func _check_water() -> void:
	var s: String = STATIONS[si]
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = g.get("meta")
	var rivers := 0
	var falls := true
	for S_v: Variant in (m["streams_lines"] as Array):
		var S: Dictionary = S_v
		if not str(S["id"]).begins_with("ov.river."):
			continue
		rivers += 1
		var pts: Array = S["pts"]
		var up := 0
		var down := 0
		for k in range(pts.size() - 1):
			var d: float = float((pts[k + 1] as Array)[2]) - float((pts[k] as Array)[2])
			if d > 1e-4:
				up += 1
			elif d < -1e-4:
				down += 1
		falls = falls and (up == 0 or down == 0)
	ok("%s: the river is drawn and falls all the way (%d lines)" % [s, rivers], rivers >= 1 and falls)
	ok("%s: its water and the becks' are ribbons (%d), the lakes and tarns still water (%d)" % [s, int((g.get("stats") as Dictionary).get("water_ribbons", 0)), int((g.get("stats") as Dictionary).get("lakes", 0))],
		int((g.get("stats") as Dictionary).get("water_ribbons", 0)) >= rivers and int((g.get("stats") as Dictionary).get("lakes", 0)) >= 1)


## a plant's place judged: "" if it may stand there, else why not
func _misplaced(g: RefCounted, sp: String, x: float, y: float, z: float) -> String:
	var in_lake := not (g.call("lake_at", x, z) as Dictionary).is_empty()
	if in_lake:
		return "" if sp == "giantlotus" else "in a lake"
	if float(g.call("wet_at", x, z)) > 0.985:
		return "in the river"
	var e := 4.0
	var sl := Vector2(float(g.call("height_at", x + e, z)) - y, float(g.call("height_at", x, z + e)) - y).length() / e
	if sl > 0.75:
		return "on a face"
	return ""


func _check_flora() -> void:
	var s: String = STATIONS[si]
	var fl: Node = scene.get("flora")
	ok("%s: the flora library loads (the streamed world's prototypes)" % s, fl != null and bool((scene.get("metrics") as Dictionary).get("flora_loaded", false)),
		"%d prototypes" % ((fl.get("protos") as Dictionary).size() if fl != null else 0))
	if fl == null:
		return
	fl.call("settle")
	var g: RefCounted = scene.get("ground")
	var cn: Dictionary = fl.get("counts")
	var by_species := {}
	var wrong := {}
	var total := 0
	var pools: Dictionary = fl.get("pools")
	var key_species := {}
	for sp: String in (fl.get("by_species") as Dictionary).keys():
		for band: String in ["hero", "mid", "ug"]:
			for k_v: Variant in ((fl.get("by_species") as Dictionary)[sp][band] as Array):
				key_species[str(k_v)] = sp
	for pkey: String in pools.keys():
		var nodes: Array = pools[pkey]
		if nodes.is_empty() or not (nodes[0] as MultiMeshInstance3D).visible:
			continue
		var mm := (nodes[0] as MultiMeshInstance3D).multimesh
		var buf := mm.buffer
		var stride := 16 if mm.use_colors else 12
		var sp: String = key_species.get(pkey, "?")
		for k in range(mm.instance_count):
			var x := buf[k * stride + 3]
			var y := buf[k * stride + 7]
			var z := buf[k * stride + 11]
			total += 1
			by_species[sp] = int(by_species.get(sp, 0)) + 1
			var why := _misplaced(g, sp, x, y + 0.12, z)
			if why != "":
				wrong[why] = int(wrong.get(why, 0)) + 1
	ok("%s: plants stand round the eye (%d trees, %d ground clusters; %d species)" % [s, int(cn["trees"]), int(cn["clusters"]), by_species.size()],
		total > 300 and by_species.size() >= (3 if s == "mirror" else 5), str(by_species))
	if s == "mirror":
		var trees := 0
		for sp: String in by_species.keys():
			if not sp.begins_with("hr_") and not sp.begins_with("oid_"):
				trees += int(by_species[sp])
		ok("mirror: the High Rift is a steppe: tussock and heath, hardly a tree (%d trees in %d plants)" % [trees, total], int(by_species.get("hr_tussock", 0)) > 100 and trees < total / 20)
	ok("%s: none in the river, none in a lake but the lotus, none on a face" % s, wrong.is_empty(), str(wrong))
	# the negative: the same judge on a tree put in the river's channel and on the steepest ground near
	var rv: Vector3 = scene.call("river_near")
	var neg_river := rv.x != INF and _misplaced(g, "cherry", rv.x, float(scene.call("height_at", rv.x, rv.z)), rv.z) == "in the river"
	ok("%s: a tree put in the river's channel is caught" % s, neg_river)


func _check_no_text() -> void:
	var n := 0
	var stack: Array = [scene.get("world_root")]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is Label3D:
			n += 1
		for c in nd.get_children():
			stack.append(c)
	ok("%s: no text in the world" % STATIONS[si], n == 0, "%d Label3D" % n)


## the shrines: a chorten that stands on its ground, and every flag line tied at both ends to something drawn
func _check_shrines() -> void:
	var s: String = STATIONS[si]
	var sh: Array = scene.get("shrines")
	ok("%s: a shrine stands (%d)" % [s, sh.size()], sh.size() >= 1)
	var flags := 0
	var loose := 0
	var floating := 0
	for g_v: Variant in sh:
		var g: Node3D = g_v
		var at: Vector3 = g.get_meta("at")
		flags += int(g.get_meta("flags"))
		if absf(at.y - float(scene.call("height_at", at.x, at.z))) > 0.05:
			floating += 1
		var heads: Array = g.get_meta("poles")
		var tie: Vector3 = g.get_meta("tie")
		var k := 0
		for c in g.get_children():
			if c.name.begins_with("PrayerFlags"):
				var ends: Array = c.get_meta("ends")
				var head: Vector3 = heads[k]
				# one end within half a metre of the harmika's axis at the tie's height, the other on its pole's head, and the
				# pole's head 3.4 m over the ground under it
				if Vector2((ends[0] as Vector3).x - tie.x, (ends[0] as Vector3).z - tie.z).length() > 0.5 or absf((ends[0] as Vector3).y - tie.y) > 0.01 						or (ends[1] as Vector3).distance_to(head) > 0.01 or absf(head.y - 3.4 - float(scene.call("height_at", head.x, head.z))) > 0.05:
					loose += 1
				k += 1
	ok("%s: its chorten stands on the ground, its flag lines tied at both ends (%d flags)" % [s, flags], floating == 0 and loose == 0 and flags >= 60,
		"%d floating, %d loose" % [floating, loose])
	# the negative: a line run to a point in the air is caught by the same rule
	var bad_head := Vector3(30.0, float(scene.call("height_at", 30.0, 30.0)) + 9.0, 30.0)
	ok("%s: a pole's head 9 m in the air would be caught" % s, absf(bad_head.y - 3.4 - float(scene.call("height_at", bad_head.x, bad_head.z))) > 0.05)


## the hamlets: every village of the station's file planned on its site, each piece on its ground and out of the water (a
## lake hamlet's dugouts on it), the fields on gentle dry ground, no plant in a house or a field (with a negative), and the
## kit's pack drawing them where the checkout has one (godot/data/kits/*.glb is git-ignored: with none, nothing is drawn)
func _check_hamlets() -> void:
	var s: String = STATIONS[si]
	var hs: Array = scene.get("hamlets")
	if s != "longsong":
		ok("%s: no hamlet is laid at this station" % s, hs.is_empty())
		return
	var g: RefCounted = scene.get("ground")
	var V = load("res://oidong/ov_village.gd")
	var lots := 0
	var bad := 0
	var afloat := 0
	var afloat_bad := 0
	var thin: Array = []
	var kinds := {}
	var plots := 0
	var plots_bad := 0
	var boxes: Array = []
	var layouts := {}
	var buildings := 0
	var qb := 0
	var lopsided: Array = []
	for P_v: Variant in hs:
		var P: Dictionary = P_v
		boxes.append_array(P["boxes"] as Array)
		boxes.append_array(V.plot_boxes(P["plots"] as Array))
		kinds[P["kind"]] = int(kinds.get(P["kind"], 0)) + 1
		if (P["lots"] as Array).size() < 4:
			thin.append("%s (%d)" % [str(P["name"]), (P["lots"] as Array).size()])
		var sig := ""
		var h_b := 0
		var h_qb := 0
		for L_v: Variant in (P["lots"] as Array):
			var L: Dictionary = L_v
			lots += 1
			if V.is_building(str(L["key"])):
				h_b += 1
				h_qb += 1 if str(L["kit"]) == "qiblai" else 0
			# a layout is its pieces in their order and where each stands from the hamlet's centre, to the metre
			sig += "%s@%d," % [str(L["key"]), int(Vector2(float(L["x"]), float(L["z"])).distance_to(P["centre"]))]
			var gy: float = scene.call("height_at", float(L["x"]), float(L["z"]))
			var in_water := not (g.call("lake_at", float(L["x"]), float(L["z"])) as Dictionary).is_empty()
			if bool(L.get("afloat", false)):
				afloat += 1
				if not in_water:
					afloat_bad += 1
			elif bool(L.get("shore", false)):
				pass
			elif KratorHamletRooms.has_room(str(L["key"])):
				# a house with a room: its floor over the highest ground under the room, its footing no deeper than a fall allows
				var S: Dictionary = KratorHamletRooms.seat(L, Callable(scene, "height_at"))
				if float(L["y"]) < float(S["y"]) - 0.01 or float(L["y"]) - float(L.get("foot", gy)) > 3.2 or in_water or float(g.call("wet_at", float(L["x"]), float(L["z"]))) > 0.9:
					bad += 1
			elif float(L["y"]) > gy + 0.01 or float(L["y"]) < gy - 2.7 or in_water or float(g.call("wet_at", float(L["x"]), float(L["z"]))) > 0.9:
				bad += 1
		layouts[sig] = true
		buildings += h_b
		qb += h_qb
		if h_qb == 0 or h_qb == h_b or float(h_qb) / float(maxi(1, h_b)) < 0.45:
			lopsided.append("%s (%d of %d)" % [str(P["name"]), h_qb, h_b])
		for p_v: Variant in (P["plots"] as Array):
			var p: Array = p_v
			plots += 1
			if not (g.call("lake_at", float(p[0]), float(p[1])) as Dictionary).is_empty() or float(g.call("wet_at", float(p[0]), float(p[1]))) > 0.8:
				plots_bad += 1
	ok("longsong: fifteen hamlets are planned, of every kind of site (%s)" % str(kinds), hs.size() == 15 and kinds.size() >= 5)
	ok("longsong: %d pieces, each on its ground (its foot at or under the ground at its centre, by no more than its footprint may fall) and out of the water" % lots,
		lots >= 110 and bad == 0, "%d wrong" % bad)
	ok("longsong: no hamlet is left with fewer than four pieces standing", thin.is_empty(), ", ".join(thin))
	# THE MIX: two buildings in three the Qiblai kit's, one in three the Xanadu kit's (the yards apart), in the valley and
	# near it in every hamlet
	var share := float(qb) / float(maxi(1, buildings))
	ok("longsong: two buildings in three are the Qiblai kit's (%d of %d, %.0f %%)" % [qb, buildings, share * 100.0], _two_thirds(share))
	ok("longsong: every hamlet is a mix of the two kits", lopsided.is_empty(), ", ".join(lopsided))
	_check_kit(hs)
	ok("longsong: a valley drawn from one kit would fail that check", not _two_thirds(0.0) and not _two_thirds(1.0))
	ok("longsong: no two hamlets are laid out alike (%d layouts for %d hamlets)" % [layouts.size(), hs.size()], layouts.size() == hs.size())
	ok("longsong: a lake hamlet's dugouts float (%d on the water)" % afloat, afloat >= 2 and afloat_bad == 0, "%d not on water" % afloat_bad)
	ok("longsong: the fields lie on dry ground (%d plots)" % plots, plots >= 25 and plots_bad == 0 and scene.get("fields") != null, "%d in water or bog" % plots_bad)
	var fl: Node = scene.get("flora")
	var in_house := 0
	var planted_at := {}
	var planted_drawn := 0
	var kinds_p := {}
	for e_v: Variant in ((fl.get("planted") as Array) if fl != null else []):
		planted_at[Vector2i(int(round(float((e_v as Array)[0]) * 4.0)), int(round(float((e_v as Array)[2]) * 4.0)))] = true
		kinds_p[(e_v as Array)[3]] = int(kinds_p.get((e_v as Array)[3], 0)) + 1
	if fl != null:
		var pools: Dictionary = fl.get("pools")
		for pkey: String in pools.keys():
			var nodes: Array = pools[pkey]
			if nodes.is_empty() or not (nodes[0] as MultiMeshInstance3D).visible:
				continue
			var mm := (nodes[0] as MultiMeshInstance3D).multimesh
			var buf := mm.buffer
			var stride := 16 if mm.use_colors else 12
			for k in range(mm.instance_count):
				# the planted (a kit's stand-in swapped for a real plant) stand in their yards by design: only the wild are judged
				if V.inside(boxes, buf[k * stride + 3], buf[k * stride + 11]) and not planted_at.has(Vector2i(int(round(buf[k * stride + 3] * 4.0)), int(round(buf[k * stride + 11] * 4.0)))):
					in_house += 1
				elif planted_at.has(Vector2i(int(round(buf[k * stride + 3] * 4.0)), int(round(buf[k * stride + 11] * 4.0)))):
					planted_drawn += 1
	ok("longsong: no wild plant stands in a house or a field", in_house == 0, "%d inside" % in_house)
	# THE KITS' STAND-IN PLANTS: none is drawn, and the valley's own species stand where they stood
	if V.pack_present():
		var hn: Node3D = scene.get_meta("hamlets_node")
		var shown := 0
		var hid := 0
		for c: Node in hn.get_node("Buildings").get_children():
			var key := str(c.get_meta("krator_proto", "")).get_slice(":", 1).get_slice("#", 0)
			var si := int(str(c.name).get_slice("_s", str(c.name).get_slice_count("_s") - 1))
			var standin: bool = (key == "xa_orchard_plot" and si in [0, 1]) or (c.has_meta("standin"))
			if standin and (c as MultiMeshInstance3D).visible:
				shown += 1
			elif standin:
				hid += 1
		ok("longsong: no stand-in plant of the kits is drawn (%d surfaces hidden)" % hid, shown == 0 and hid >= 6 and hid == int(hn.get_meta("standins", 0)), "%d shown" % shown)
		ok("longsong: the valley's own plants stand where they stood (%d planted: %s; %d of them drawn round the eye)" % [planted_at.size(), str(kinds_p), planted_drawn],
			int(kinds_p.get("orchard", 0)) >= 90 and int(kinds_p.get("shade", 0)) >= 50 and int(kinds_p.get("tree", 0)) >= 3 and planted_drawn >= 20)
		var cl: Array = V.clumps(PackedVector3Array([Vector3(0, 0.2, 0), Vector3(0.5, 3.0, 0.4), Vector3(0.2, 2.0, 0.6), Vector3(0.4, 3.2, 0.1), Vector3(0.9, 3.6, 0.3), Vector3(0.1, 3.9, 0.5),
			Vector3(9, 0.1, 9), Vector3(9.4, 0.6, 9.2), Vector3(9.1, 0.5, 9.5)]), PackedInt32Array([0, 1, 2, 3, 4, 5, 6, 7, 8]))
		ok("longsong: a plant's pieces are one plant, and two plants apart are two (a stand-in's clumps)", cl.size() == 2)
	var b0: Array = boxes[0]
	ok("longsong: a plant at a house's centre would be caught", V.inside(boxes, float(b0[0]), float(b0[1])))
	var drawn := int((scene.get("metrics") as Dictionary).get("hamlets_drawn", 0))
	if V.pack_present():
		var node: Node3D = scene.get_meta("hamlets_node") if scene.has_meta("hamlets_node") else null
		var batches := node.get_node("Buildings").get_child_count() if node != null and node.get_node_or_null("Buildings") != null else 0
		ok("longsong: the two kits draw the hamlets in one build (%d surface batches, none missing)" % batches, drawn == hs.size() and batches > 100 and (node.get_meta("missing") as Array).is_empty())
		# THE ORDER'S SAFFRON: every Order building drawn has trim batches on a saffron material, and no other building has one
		var saffron_protos := {}
		var stray := 0
		var not_saffron := 0
		for c: Node in node.get_node("Buildings").get_children():
			if not c.has_meta("saffron"):
				continue
			var key := str(c.get_meta("krator_proto", "")).get_slice(":", 1).get_slice("#", 0)
			saffron_protos[key] = true
			if not V.ORDER.has(key):
				stray += 1
			var mo: Material = (c as MultiMeshInstance3D).material_override
			var col: Vector3 = (mo as ShaderMaterial).get_shader_parameter("colour") if mo is ShaderMaterial else Vector3.ZERO
			if mo == null or (mo is ShaderMaterial and not (col.x > col.y * 2.0 and col.y > col.z * 5.0)):
				not_saffron += 1
		ok("longsong: the Order's buildings carry saffron trim (%d trim batches on %d kinds of building: %s)" % [int(node.get_meta("order_trim", 0)), saffron_protos.size(), ", ".join(saffron_protos.keys())],
			int(node.get_meta("order_trim", 0)) >= 4 and saffron_protos.size() >= 3 and not_saffron == 0, "%d not saffron" % not_saffron)
		ok("longsong: no house or works carries the Order's trim", stray == 0, "%d" % stray)
		_check_rooms(hs, node)
	else:
		ok("longsong: no kit packs in this checkout (godot/data/kits/qiblai.glb, xanadu.glb): the hamlets are planned, not drawn", drawn == 0)


## THE HOUSES' ROOMS (krator/hamlet_rooms.gd, core/hamlet/rooms): every house with a room is furnished, lit and walled;
## THE FLOOR: no ground comes up through a room's floor (the old seat, on the lowest ground, would bury some: the negative);
## THE WALK, on the physics a walker meets: every baked route from the street door stands on the room's floor (no piece
## under it, no gap), runs clear at knee height (no wall, no piece, no door leaf across it), and the door is reached from
## the ground outside up its flight; a ray through a side wall is stopped (the negative)
func _check_rooms(hs: Array, node: Node3D) -> void:
	var rl: Array = []
	for P_v: Variant in hs:
		for L_v: Variant in ((P_v as Dictionary)["lots"] as Array):
			if KratorHamletRooms.has_room(str((L_v as Dictionary)["key"])):
				rl.append(L_v)
	var rn: Node3D = node.get_meta("rooms") if node.has_meta("rooms") else null
	ok("longsong: every house with a room is furnished, lit and walled (%d rooms: %s pieces, %s colliders, %s lamps, %s doors open, %s steps and footings)" % [rl.size(),
		str(rn.get_meta("pieces", 0)) if rn else "-", str(rn.get_meta("colliders", 0)) if rn else "-", str(rn.get_meta("lights", 0)) if rn else "-",
		str(rn.get_meta("doors_open", 0)) if rn else "-", str(rn.get_meta("steps", 0)) if rn else "-"],
		rn != null and rl.size() >= 40 and int(rn.get_meta("rooms", 0)) == rl.size() and int(rn.get_meta("pieces", 0)) >= rl.size() * 3
		and (rn.get_meta("missing", ["?"]) as Array).is_empty() and int(rn.get_meta("lights", 0)) == rl.size() and int(rn.get_meta("doors_open", 0)) >= rl.size() / 2,
		("missing " + str(rn.get_meta("missing", []))) if rn else "no Rooms node")
	# THE FLOOR, on a half-metre grid over every room's box
	var buried := 0
	var old_buried := 0
	for L_v: Variant in rl:
		var L: Dictionary = L_v
		var R := KratorHamletRooms.room_of(str(L["key"]))
		var b: Array = R["box"]
		var xf := KratorHamletRooms.xf_of(L)
		var fy := float(L["y"]) + float(R["floor"])
		var old := float(L.get("foot", float(L["y"]))) - 0.05 + float(R["floor"])
		var top := -INF
		for j in range(int(ceil((float(b[3]) - float(b[1])) / 0.5)) + 1):
			for i in range(int(ceil((float(b[2]) - float(b[0])) / 0.5)) + 1):
				var p := xf * Vector3(minf(float(b[0]) + 0.5 * i, float(b[2])), 0.0, minf(float(b[1]) + 0.5 * j, float(b[3])))
				top = maxf(top, float(scene.call("height_at", p.x, p.z)))
		buried += 1 if top > fy + 0.005 else 0
		old_buried += 1 if top > old + 0.05 else 0
	ok("longsong: THE FLOOR: no ground comes up through a room's floor (%d rooms; seated on their lowest ground as before, %d would be buried)" % [rl.size(), old_buried],
		buried == 0 and old_buried >= 5, "%d buried" % buried)
	# THE WALK, by rays on the physics
	var space := scene.get_world_3d().direct_space_state
	var ray := func(a: Vector3, b2: Vector3) -> Dictionary:
		return space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b2))
	var routes: Array = KratorHamletRooms.routes(rl)
	var off_floor: Array = []
	var blocked: Array = []
	var pts := 0
	for rt_v: Variant in routes:
		var rt: Dictionary = rt_v
		var P: PackedVector3Array = rt["pts"]
		for i in range(P.size()):
			pts += 1
			var h: Dictionary = ray.call(P[i] + Vector3(0, 1.2, 0), P[i] - Vector3(0, 0.4, 0))
			if h.is_empty() or absf((h["position"] as Vector3).y - P[i].y) > 0.05:
				off_floor.append("%s %s>%s #%d (%s)" % [rt["lot"], str(rt.get("key", "")), rt["to"], i, "nothing" if h.is_empty() else "%s at %+.2f" % [str((h["collider"] as Node).name) if h["collider"] is Node else "?", (h["position"] as Vector3).y - P[i].y]])
				break
			if i > 0:
				var k: Dictionary = ray.call(P[i - 1] + Vector3(0, 0.35, 0), P[i] + Vector3(0, 0.35, 0))
				if not k.is_empty():
					blocked.append("%s>%s #%d (%s)" % [rt["lot"], rt["to"], i, str((k["collider"] as Node).name) if k["collider"] is Node else "?"])
					break
	ok("longsong: THE WALK: %d routes (%d points) stand on their room's floor" % [routes.size(), pts], routes.size() >= rl.size() * 2 and off_floor.is_empty(),
		", ".join(off_floor.slice(0, 5)))
	ok("longsong: THE WALK: every route runs clear at knee height (no wall, no piece across it)", blocked.is_empty(), ", ".join(blocked.slice(0, 5)))
	# the door from outside: from the ground 1.5 m out of the kit's door up its flight to the room's door, and a side wall
	var shut: Array = []
	var walls_hit := 0
	for L_v: Variant in rl:
		var L: Dictionary = L_v
		var R := KratorHamletRooms.room_of(str(L["key"]))
		if bool(R.get("open", false)):
			continue
		var D: Dictionary = R["door"]
		var o: Array = D["out"]
		var n: Vector2 = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(D["side"])]
		var xf := KratorHamletRooms.xf_of(L)
		var fy := float(R["floor"])
		var inside := xf * Vector3(float(D["x"]) - n.x * 0.6, fy + 0.35, float(D["z"]) - n.y * 0.6)
		var outside := xf * Vector3(float(o[0]) + n.x * 1.5, fy + 0.35, float(o[1]) + n.y * 1.5)
		var k2: Dictionary = ray.call(outside, inside)
		if not k2.is_empty():
			shut.append("%s %s (%s)" % [str(L["id"]), str(L["key"]), str((k2["collider"] as Node).name) if k2["collider"] is Node else "?"])
		# the negative: the same ray turned to cross the side wall a quarter turn round
		var b: Array = R["box"]
		var c := Vector2((float(b[0]) + float(b[2])) * 0.5, (float(b[1]) + float(b[3])) * 0.5)
		var sw := Vector2(n.y, -n.x)
		var far := c + sw * (absf(sw.x) * (float(b[2]) - float(b[0])) + absf(sw.y) * (float(b[3]) - float(b[1])) + 2.0)
		if not (ray.call(xf * Vector3(c.x, fy + 0.35, c.y), xf * Vector3(far.x, fy + 0.35, far.y)) as Dictionary).is_empty():
			walls_hit += 1
	var closed := rl.size() - rl.filter(func(L): return bool(KratorHamletRooms.room_of(str(L["key"])).get("open", false))).size()
	ok("longsong: THE WALK: every walled room's door is reached from the ground outside (%d doors)" % closed, shut.is_empty(), ", ".join(shut.slice(0, 5)))
	ok("longsong: a walk through a room's side wall is stopped (%d of %d)" % [walls_hit, closed], walls_hit == closed)
	# THE DAIRIES' YAKS: two by each dairy, on the ground, and no yard animal inside a walled room
	var yard: Node = scene.find_child("HamletYardFauna", true, false)
	var beasts: Array = yard.get_children() if yard != null else []
	var indoors: Array = []
	var unkept: Array = []
	var dairies := 0
	for L_v: Variant in rl:
		var L: Dictionary = L_v
		var R := KratorHamletRooms.room_of(str(L["key"]))
		var b: Array = R["box"]
		var inv := KratorHamletRooms.xf_of(L).affine_inverse()
		var by := 0
		for a_v: Variant in beasts:
			var a := a_v as Node3D
			var q := inv * a.global_position
			if str((a.get_meta("krator", {}) as Dictionary).get("kind", "")) == "yak" and Vector2(q.x, q.z).length() < 11.0:
				by += 1
			if not bool(R.get("open", false)) and q.x > float(b[0]) - 0.7 and q.x < float(b[2]) + 0.7 and q.z > float(b[1]) - 0.7 and q.z < float(b[3]) + 0.7:
				indoors.append(str(L["id"]))
		if str(L["key"]) == "xa_dairy":
			dairies += 1
			if by < 2:
				unkept.append("%s (%d)" % [str(L["id"]), by])
			print("dairy %s x %.2f y %.2f z %.2f ry %.4f yaks %d" % [str(L["id"]), float(L["x"]), float(L["y"]), float(L["z"]), float(L["ry"]), by])
	ok("longsong: no yard animal stands in a walled room, and every dairy has its two yaks outside (%d dairies)" % dairies,
		dairies > 0 and indoors.is_empty() and unkept.is_empty(), "indoors %s; short of yaks %s" % [str(indoors), str(unkept)])


## THE OIDONG VILLAGE KIT (oidong/kit/ov_kit.gd): every piece whole (no face wound against its normal, its foot in the
## ground, every material a library set that loads), the Order's pieces saffron and no other, its pieces in every hamlet
## beside the two kits', drawn with or without the packs; and the hill hamlets' fields cut into terraces
func _check_kit(hs: Array) -> void:
	var K = load("res://oidong/kit/ov_kit.gd")
	var bad: Array = []
	var tris := 0
	for key: String in K.DEFS.keys():
		var e: Dictionary = K.extent(key)
		tris += int(e["tris"])
		var saffron := (e["materials"] as Array).has("saffron")
		if K.inverted(key) != 0 or (e["lo"] as Vector3).y > -0.15 or int(e["tris"]) < 100 or saffron != bool((K.DEFS[key] as Dictionary)["order"]):
			bad.append(key)
		var lo: Vector3 = e["lo"]
		var hi: Vector3 = e["hi"]
		var D: Dictionary = K.DEFS[key]
		if hi.x - lo.x > float(D["w"]) + 0.6 or hi.z - lo.z > float(D["d"]) + 0.6:
			bad.append(key + " (past its lot)")
	ok("the kit: %d pieces, %d triangles, each whole, on its footing and inside its lot; the Order's alone carry saffron" % [K.DEFS.size(), tris], bad.is_empty() and K.DEFS.size() >= 12, ", ".join(bad))
	var g := {}
	K.face(g, "rubble", [Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0)], Vector3(0.3, 0.3, -1.0))
	var S = g["rubble"]
	var flipped := {"rubble": S}
	var was: int = K.inverted_in(g)
	S.i = PackedInt32Array([S.i[0], S.i[2], S.i[1]])
	ok("the kit: a face wound the wrong way would be caught", was == 0 and K.inverted_in(flipped) == 1)
	var dead: Array = []
	for name: String in K.MATS.keys():
		var m: ShaderMaterial = K.material(name)
		if m.get_shader_parameter("albedo_tex") == null or m.get_shader_parameter("normal_tex") == null or m.get_shader_parameter("rough_tex") == null:
			dead.append(name)
	ok("the kit: every material is a library set (albedo, normal, roughness): %d" % K.MATS.size(), dead.is_empty(), ", ".join(dead))
	var thin: Array = []
	var n := 0
	var kinds := {}
	for P_v: Variant in hs:
		var c := 0
		for L_v: Variant in ((P_v as Dictionary)["lots"] as Array):
			if str((L_v as Dictionary)["kit"]) == "oidong":
				c += 1
				kinds[(L_v as Dictionary)["key"]] = true
		n += c
		if c < 3:
			thin.append("%s (%d)" % [str((P_v as Dictionary)["name"]), c])
	ok("longsong: the valley's own kit stands in every hamlet (%d pieces of %d kinds)" % [n, kinds.size()], thin.is_empty() and kinds.size() >= 9, ", ".join(thin))
	var node: Node3D = scene.get_meta("hamlets_node") if scene.has_meta("hamlets_node") else null
	var kn := node.get_node_or_null("OidongKit") if node != null else null
	ok("longsong: the kit's pieces are drawn (with or without the kit packs), one batch a kind, a body of solids under them",
		kn != null and int(kn.get_meta("pieces", 0)) == n and kn.get_child_count() == kinds.size() + 1 and kn.get_node("Solids").get_child_count() > 15)
	var f: Node = scene.get("fields")
	ok("longsong: the hill hamlets' fields are cut into terraces (%d plots, %d steps on dry-stone risers)" % [int(f.get_meta("terraced", 0)), int(f.get_meta("steps", 0))],
		f != null and int(f.get_meta("terraced", 0)) >= 4 and int(f.get_meta("steps", 0)) >= 2 * int(f.get_meta("terraced", 0)) and f.get_node_or_null("Terraces") != null)


## THE MONASTERY (oidong/ov_monastery.gd): Longsong's house seated at the seat. Its case is 213 MB and not in every
## checkout: with none, the scene draws none and says so. With it: the 700 rooms, the terrain opened over the Deep Stair,
## the valley's ground under the case's own everywhere in its box and meeting it at the edge, no wild plant in its
## grounds, and A REAL WALKER WALKING ITS OWN WALK GRAPH (settlements/longsong's, exported to monastery-sim.json): from
## the Great Gate up the Great Stair into the hall of pillars, to the highest room, to a room of the ward, and down the
## Deep Stair to the Procrastinator's hall. A route that stops names the link it stopped on.
func _check_monastery() -> void:
	var s: String = STATIONS[si]
	var m: RefCounted = scene.get("monastery")
	var gm: Dictionary = (scene.get("ground") as RefCounted).get("meta")
	if s != "longsong":
		ok("%s: no monastery stands at this station" % s, m == null)
		return
	ok("longsong: the station's ground carries the monastery's site (ground.json monastery)", gm.get("monastery") is Dictionary)
	# the monastery's own room records, as door portals (a door link is walked square through its door)
	var portals := {}
	if m != null:
		for r_v: Variant in ((m.get("imeta") as Dictionary).get("rooms", []) as Array):
			var r: Dictionary = r_v
			var rb: Array = r["box"]
			var dk := 0
			for d_v: Variant in (r["doors"] as Array):
				var d: Dictionary = d_v
				var ax := absf(float(d["x"]) - float(rb[0])) < 0.6 or absf(float(d["x"]) - float(rb[3])) < 0.6
				var pt := {"p": Vector3(float(d["x"]), float(rb[1]), float(d["z"])), "n": Vector3(1, 0, 0) if ax else Vector3(0, 0, 1)}
				portals["O:%s#%d" % [str(r["id"]), dk]] = pt
				portals["D:%s>%s" % [str(r["id"]), str(d["to"])]] = pt
				portals["D:%s>%s" % [str(d["to"]), str(r["id"])]] = pt
				dk += 1
	_portals = portals
	if m == null:
		ok("longsong: the monastery's case is not in this checkout (213 MB, godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery): none is drawn",
			not bool((scene.get("metrics") as Dictionary).get("monastery", false)))
		return
	var st: Dictionary = m.get("stats")
	ok("longsong: the monastery is seated (%d rooms, %d item batches, %d terrain triangles opened over the Deep Stair and the base; %d ms)" % [int(st["rooms"]), int(st["items"]), int(st["shaft_tris"]), int(st["ms"])],
		int(st["rooms"]) >= 690 and int(st["items"]) > 500 and int(st["shaft_tris"]) > 100)
	# the valley's ground under the case's own in the box, and meeting it at the edge
	var g: RefCounted = scene.get("ground")
	var b: Array = (m.get("M") as Dictionary)["box"]
	var over := 0
	var worst := -INF
	var edge := 0.0
	for j in range(0, 29):
		for i in range(0, 36):
			var px := lerpf(float(b[0]), float(b[2]), float(i) / 35.0)
			var pz := lerpf(float(b[1]), float(b[3]), float(j) / 28.0)
			var w: Vector3 = m.call("to_world", Vector3(px, 0.0, pz))
			var hc: float = m.call("terrain_h", w.x, w.z)
			var hv: float = g.call("height_at", w.x, w.z)
			if is_nan(hc):
				continue
			if i == 0 or j == 0 or i == 35 or j == 28:
				edge = maxf(edge, absf(hv - hc))
			elif hv > hc - 0.15:
				over += 1
				worst = maxf(worst, hv - hc)
	ok("longsong: the valley's ground lies under the monastery's own inside its box (%d of 918 points over it) and meets it at the edge (within %.2f m)" % [over, edge], over == 0 and edge < 1.2, "worst %.2f m over" % worst)
	var fl: Node = scene.get("flora")
	var wild := 0
	if fl != null:
		var pools: Dictionary = fl.get("pools")
		for pkey: String in pools.keys():
			var nodes: Array = pools[pkey]
			if nodes.is_empty() or not (nodes[0] as MultiMeshInstance3D).visible:
				continue
			var mm := (nodes[0] as MultiMeshInstance3D).multimesh
			var buf := mm.buffer
			var stride := 16 if mm.use_colors else 12
			for k in range(mm.instance_count):
				if float(m.call("inside", buf[k * stride + 3], buf[k * stride + 11])) > 3.0:
					wild += 1
	ok("longsong: no plant of the valley's stands in the monastery's grounds", wild == 0, "%d inside" % wild)
	ok("longsong: a point in the hall of pillars is known as that room", str((m.call("room_at", m.call("to_world", Vector3(0.0, 37.0, 15.0))) as Dictionary).get("id", "")) == "base.k-1.pillars")
	# THE WALK
	var path := "res://data/oidong-valley/longsong/monastery-sim.json"
	if not FileAccess.file_exists(path):
		ok("longsong: the monastery's walk graph is exported (settlements/longsong/tools/export-godot-sim.js)", false)
		return
	var D: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var N: Array = D["nodes"]
	var E: Array = D["edges"]
	ok("longsong: the monastery's own walk graph is whole (%d nodes, %d links, every node reached from the Great Gate, no room cut off)" % [N.size(), E.size()],
		int((D["stats"] as Dictionary)["reached_from_gate"]) == N.size() and ((D["stats"] as Dictionary)["rooms_cut_off"] as Array).is_empty() and N.size() > 5000)
	var adj: Array = []
	adj.resize(N.size())
	for k in range(N.size()):
		adj[k] = []
	for e_v: Variant in E:
		var e: Array = e_v
		(adj[int(e[0])] as Array).append([int(e[1]), float(e[3]), str(e[2])])
		(adj[int(e[1])] as Array).append([int(e[0]), float(e[3]), str(e[2])])
	var idx := {}
	for k in range(N.size()):
		idx[str((N[k] as Array)[0])] = k
	# THE GREAT GATE: the ward's cell nearest the gate in the north wall (page x 0, z -200)
	var gate := -1
	var top := -1
	var ward := -1
	for k in range(N.size()):
		var n: Array = N[k]
		var id := str(n[0])
		if id.begins_with("w") and (gate < 0 or Vector2(float(n[1]), float(n[3]) + 196.0).length() < Vector2(float((N[gate] as Array)[1]), float((N[gate] as Array)[3]) + 196.0).length()):
			gate = k
		if id.begins_with("R:") and (top < 0 or float(n[2]) > float((N[top] as Array)[2])):
			top = k
		if ward < 0 and id.begins_with("R:ward.") and absf(float(n[2]) + 4.5) < 0.6:
			ward = k
	var w: CharacterBody3D = scene.get("walker")
	for T: Array in [["up the avenue and the Great Stair into the hall of pillars", int(idx.get("R:base.k-1.pillars", -1))], ["to the highest room (%s)" % str((N[top] as Array)[0]), top],
			["to a room of the ward (%s)" % str((N[ward] as Array)[0]) if ward >= 0 else "to a room of the ward", ward],
			["down the Deep Stair into the vault", int(idx.get("in-vault", -1))]]:
		var R: Dictionary = _walk_route(m, w, N, adj, gate, int(T[1]))
		# the first route is asserted; the rest follow the page's sim graph, whose straight links run through masonry in places
		# (a gatehouse door, long links over the rock's top): reported, not asserted, until the walker steers on the navmesh
		# (openworld/oidong-highrift/HANDOFF-MONASTERY.md)
		if str(T[0]).begins_with("up the avenue"):
			ok("longsong: a walker walks from the Great Gate %s (%d links, %.0f m)" % [str(T[0]), int(R.get("links", 0)), float(R.get("m", 0.0))], bool(R.get("ok", false)), str(R.get("why", "")))
		else:
			print("INFO  longsong: on the sim graph, a walker from the Great Gate %s: %s" % [str(T[0]), "arrives" if bool(R.get("ok", false)) else str(R.get("why", ""))])
	# THE ROOMS: one room in every twelve (by its name's hash, so the same ones each run), on every storey, walked to
	var rooms: Array = []
	for k in range(N.size()):
		var id := str((N[k] as Array)[0])
		if id.begins_with("R:") and (id.hash() & 0xFFFF) % 12 == 0:
			rooms.append(k)
	var got := 0
	var miss: Array = []
	for k: int in rooms:
		var R: Dictionary = _walk_route(m, w, N, adj, gate, k)
		if bool(R.get("ok", false)):
			got += 1
		else:
			miss.append("%s: %s" % [str((N[k] as Array)[0]), str(R.get("why", ""))])
	_mon_rooms = {"tried": rooms.size(), "reached": got, "missed": miss}
	print("INFO  longsong: on the sim graph, a walker reaches %d of %d sampled rooms from the Great Gate (%.0f %%)" % [got, rooms.size(), 100.0 * got / maxf(1.0, float(rooms.size()))])
	for k in range(mini(miss.size(), 12)):
		print("      not reached: ", miss[k])
	var meadow: Vector3 = m.call("to_world", Vector3(0.0, 0.0, -420.0))
	scene.call("_place_walker", meadow.x, meadow.z)


## Dijkstra over the walk graph from a to b, then a real walker walked along it (esper.gd's own step: 4 m/s, a 0.42 m
## step up where the way is blocked low and clear above). {ok, links, m, why}
func _walk_route(m: RefCounted, w: CharacterBody3D, N: Array, adj: Array, a: int, b: int) -> Dictionary:
	if a < 0 or b < 0:
		return {"ok": false, "why": "no such node"}
	var dist := PackedFloat32Array()
	dist.resize(N.size())
	dist.fill(INF)
	var prev := PackedInt32Array()
	prev.resize(N.size())
	prev.fill(-1)
	var kind := []
	kind.resize(N.size())
	dist[a] = 0.0
	var open: Array = [a]
	while not open.is_empty():
		var bi := 0
		for q in range(1, open.size()):
			if dist[int(open[q])] < dist[int(open[bi])]:
				bi = q
		var u := int(open[bi])
		open.remove_at(bi)
		if u == b:
			break
		for nb_v: Variant in (adj[u] as Array):
			var nb: Array = nb_v
			var nd := dist[u] + float(nb[1])
			if nd < dist[int(nb[0])]:
				if dist[int(nb[0])] == INF:
					open.append(int(nb[0]))
				dist[int(nb[0])] = nd
				prev[int(nb[0])] = u
				kind[int(nb[0])] = nb[2]
	if dist[b] == INF:
		return {"ok": false, "why": "no route in the graph"}
	var route: Array = []
	var c := b
	while c >= 0:
		route.push_front(c)
		c = prev[c]
	# the way points: every node at its place, a door node as two points square through its door, 0.8 m either side
	var pts: Array = []
	for k in range(route.size()):
		var n: Array = N[int(route[k])]
		var p := Vector3(float(n[1]), float(n[2]), float(n[3]))
		var pt: Variant = _portals.get(str(n[0]))
		# a landing link (the Great Stair's turn: its flights stand in their own bands, the landing 8 m long beyond their
		# ends, LS.LANDING): walked through the landing's middle, 4 m on past the flight's end, then across
		if k >= 2 and str(kind[int(route[k])]) == "landing":
			var pa: Array = N[int(route[k - 1])]
			var pb: Array = N[int(route[k - 2])]
			var dd := Vector3(float(pa[1]) - float(pb[1]), 0.0, float(pa[3]) - float(pb[3])).normalized()
			pts.append([Vector3(float(pa[1]), float(pa[2]), float(pa[3])) + dd * 4.0, "landing"])
			pts.append([p + dd * 4.0, "landing"])
		if pt is Dictionary and k > 0 and k < route.size() - 1:
			var pv: Array = N[int(route[k - 1])]
			var cc: Vector3 = (pt as Dictionary)["p"]
			cc.y = p.y
			var nn: Vector3 = (pt as Dictionary)["n"]
			var s := signf(nn.dot(cc - Vector3(float(pv[1]), float(pv[2]), float(pv[3]))))
			if s == 0.0:
				s = 1.0
			pts.append([cc - nn * s * 0.8, n[0]])
			pts.append([cc + nn * s * 0.8, n[0]])
		else:
			pts.append([p, n[0]])
	var p0: Vector3 = m.call("to_world", (pts[0] as Array)[0])
	w.global_position = p0 + Vector3(0, 0.95, 0)
	w.velocity = Vector3.ZERO
	var vy := 0.0
	var dt := 1.0 / 60.0
	for k in range(1, pts.size()):
		var t: Vector3 = m.call("to_world", (pts[k] as Array)[0])
		var budget := int(Vector2(t.x - w.global_position.x, t.z - w.global_position.z).length() / 4.0 * 60.0 * 3.0) + 300
		var got := false
		for f in range(budget):
			var d := Vector3(t.x - w.global_position.x, 0.0, t.z - w.global_position.z)
			# arrived: over the point, on its storey (a node's height is its terrace's or its floor's; the ground under it may be a ramp)
			if d.length() < 0.7 and absf(w.global_position.y - t.y) < 1.8:
				got = true
				break
			var wish := d.normalized()
			vy = -0.5 if w.is_on_floor() else maxf(vy - 20.0 * dt, -42.0)
			var horiz := wish * 4.0 * dt
			if w.is_on_floor():
				var kc := w.move_and_collide(horiz, true)
				if kc != null and not w.test_move(w.global_transform.translated(Vector3(0.0, 0.65, 0.0)), horiz):
					w.global_position.y += 0.42
			w.velocity = Vector3(wish.x * 4.0, vy, wish.z * 4.0)
			w.move_and_slide()
		if not got:
			return {"ok": false, "links": k, "m": dist[b], "why": "stopped going %s -> %s (walker at %s of page, wanted %s)" % [str((pts[k - 1] as Array)[1]), str((pts[k] as Array)[1]),
				str((m.call("to_page", w.global_position) as Vector3).snapped(Vector3(0.1, 0.1, 0.1))), str(((pts[k] as Array)[0] as Vector3).snapped(Vector3(0.1, 0.1, 0.1)))]}
	return {"ok": true, "links": route.size() - 1, "m": dist[b]}


func _two_thirds(share: float) -> bool:
	return share > 0.60 and share < 0.73


func _check_cataract() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = g.get("meta")
	var C: Dictionary = m.get("cataract", {})
	var cat: Node = scene.get("cataract")
	ok("cataract: the fall is drawn (the curtain, the plunge, the mist)", cat != null and int((cat.get("stats") as Dictionary)["curtain_tris"]) > 2000
		and cat.get_node_or_null("Plunge") != null and int((cat.get("stats") as Dictionary)["mist"]) > 100)
	if C.is_empty():
		return
	var lip: Array = C["lip"]
	var foot: Array = C["foot"]
	var pool: Array = C["pool"]
	var d := Vector2(float((C["dir"] as Array)[0]), float((C["dir"] as Array)[1]))
	ok("cataract: the water falls over a kilometre (%.0f m)" % (float(lip[1]) - float(foot[1])), float(lip[1]) - float(foot[1]) > 1000.0)
	# the table up the valley from the lip, the cauldron under it, the pool's bed under its water
	var tx := float(lip[0]) - d.x * 300.0
	var tz := float(lip[2]) - d.y * 300.0
	var th: float = scene.call("height_at", tx + 200.0 * d.y, tz - 200.0 * d.x)
	ok("cataract: the table stands at the lip (300 m up the river, 200 m off it)", absf(th - float(C["table_m"])) < 25.0, "%.1f against the table's %.1f" % [th, float(C["table_m"])])
	var ph: float = scene.call("height_at", float(pool[0]), float(pool[2]))
	ok("cataract: the cauldron's floor is under the pool's water", ph < float(pool[1]) - 10.0, "bed %.1f, water %.1f" % [ph, float(pool[1])])
	var L: Dictionary = g.call("lake_at", float(pool[0]), float(pool[2]))
	ok("cataract: the pool is still water at its level", not L.is_empty() and absf(float(L["level"]) - float(pool[1])) < 0.1)
	# the cauldron's wall: within 250 m back from the rim the ground drops most of the fall
	var back: float = scene.call("height_at", float(lip[0]) - d.x * 60.0, float(lip[2]) - d.y * 60.0)
	var under: float = scene.call("height_at", float(lip[0]) + d.x * 190.0, float(lip[2]) + d.y * 190.0)
	ok("cataract: the lip is a cliff (%.0f m down within 250 m)" % (back - under), back - under > 900.0)
	ok("cataract: the table is not (%.0f m over 250 m, 600 m up the river)" % absf(float(scene.call("height_at", float(lip[0]) - d.x * 600.0, float(lip[2]) - d.y * 600.0)) - float(scene.call("height_at", float(lip[0]) - d.x * 850.0, float(lip[2]) - d.y * 850.0))),
		absf(float(scene.call("height_at", float(lip[0]) - d.x * 600.0, float(lip[2]) - d.y * 600.0)) - float(scene.call("height_at", float(lip[0]) - d.x * 850.0, float(lip[2]) - d.y * 850.0))) < 60.0)
