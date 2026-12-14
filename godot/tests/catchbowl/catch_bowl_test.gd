# The catch-bowl region's Godot host (the owner, 2026-11-25: "pull up the new region in godot and give me a godot
# native host so i can navigate and trigger different weather conditions"). The data is written by
#   python3 openworld/catch-bowl/tools/export_godot.py
# and the host is krator/catch_bowl.gd on catch_bowl.tscn. Each check has a negative.
#   godot --headless --path godot --script res://tests/catchbowl/catch_bowl_test.gd    exits 0 when every check passes
# (a fresh checkout runs godot --headless --path godot --import once first, so the class names register)
extends SceneTree

const KRand := preload("res://tests/rand/krand.gd")

const DATA := "res://data/catch-bowl/"
const CoastScript := preload("res://krator/catch_bowl_coast.gd")
var fails := 0


func ok(name: String, pass_: bool, neg: bool, detail := "") -> void:
	var r := pass_ and neg
	if not r:
		fails += 1
	print(("PASS  " if r else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else "")
		+ ("  [its negative did not fail]" if pass_ and not neg else ""))


func _init() -> void:
	var f := FileAccess.open(DATA + "meta.json", FileAccess.READ)
	if f == null:
		print("FAIL  the export is there at all  (no " + DATA + "meta.json: run openworld/catch-bowl/tools/export_godot.py)")
		quit(1)
		return
	var meta: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()

	# 1: the box is the plan's -- 1,280 x 1,052 km at 2 km a sample (PLAN.md section 2)
	var km: Array = meta.get("km", [0, 0])
	var size: Array = meta.get("size", [0, 0])
	ok("the box is the region's: about 1,280 x 1,052 km at %.0f m a sample" % float(meta.get("m_per_sample", 0)),
		abs(float(km[0]) - 1280.0) <= 12.0 and abs(float(km[1]) - 1052.0) <= 12.0 and int(size[0]) > 600 and int(size[1]) > 500,
		not (abs(float(km[0]) - 500.0) <= 12.0),
		"%s km over %s samples" % [str(km), str(size)])

	# 2: the six polygons, by id AND by name, since region_mask takes the name (the exporter's own note)
	var polys: Array = meta.get("polygons", [])
	var names := []
	for p in polys:
		names.append(String(p.get("name", "")))
	ok("all six biome polygons are named in the export, with their ids beside them",
		polys.size() == 6 and names.has("the catch") and names.has("the bowl") and names.has("SE outer wall")
			and names.has("stalker range") and names.has("Stalker Gate") and names.has("twins")
			and String(polys[0].get("id", "")) != "",
		polys.size() == 6, ", ".join(names))

	# 3: the heights are the model's, and the region's extremes are in them: the Bowl's salt under -1,000 m and the
	#    massifs over 13,000 m (PLAN-TERRAIN.md)
	var h: Dictionary = meta.get("height", {})
	ok("the heights span the region's own extremes, the Bowl's salt to the Godthrone's shoulder",
		float(h.get("lo", 0)) < -1000.0 and float(h.get("hi", 0)) > 13000.0,
		not (float(h.get("lo", 0)) > 0.0), "%.0f to %.0f m" % [float(h.get("lo", 0)), float(h.get("hi", 0))])

	# 4: sixteen sites, their pixels off the MODEL and not off SITES.json (which carries px for only the two
	#    "model": false rows -- reading it alone gave two sites of sixteen)
	var sites: Array = meta.get("sites", [])
	var frommodel := 0
	for s in sites:
		if bool(s.get("from_model", false)):
			frommodel += 1
	var jabal := {}
	for s in sites:
		if String(s.get("id", "")) == "sa5o6dvjdv":
			jabal = s
	ok("all sixteen sites are in, fourteen of them with the model's own pixel",
		sites.size() == 16 and frommodel >= 14 and not jabal.is_empty() and float(jabal.get("m", 0)) < -1000.0,
		sites.size() == 16,
		"%d sites, %d from the model; Jabal at px %s,%s reads %.0f m -- below the sea, on the Bowl's floor"
			% [sites.size(), frommodel, str(jabal.get("px", "?")), str(jabal.get("py", "?")), float(jabal.get("m", 0))])

	# 5: the rasters beside the heights
	var want := ["height.png", "water.png", "inside.png", "temp.png", "rain.png"]
	var missing := []
	for n in want:
		if not FileAccess.file_exists(DATA + n):
			missing.append(n)
	ok("the height, water, mask, temperature and rain rasters are all written",
		missing.is_empty(), not want.is_empty(), "missing: " + (", ".join(missing) if missing.size() else "none"))

	# 6: the image really is the model's ground -- a height sampled out of height.png at Jabal's pixel agrees with the
	#    metre the exporter recorded for it
	var img := Image.new()
	var loaded := img.load(DATA + "height.png") == OK
	var agree := false
	var read := 0.0
	if loaded and not jabal.is_empty():
		var box: Array = meta.get("box_px", [0, 0, 0, 0])
		var px := int(jabal["px"]) - int(box[0])
		var py := int(jabal["py"]) - int(box[1])
		if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height():
			read = float(h["lo"]) + img.get_pixel(px, py).r * (float(h["hi"]) - float(h["lo"]))
			agree = abs(read - float(jabal["m"])) <= 40.0
	ok("height.png is the model's ground: Jabal's pixel in the image agrees with the metre the exporter recorded",
		loaded and agree, loaded, "the image says %.0f m, the record %.0f m" % [read, float(jabal.get("m", 0))])

	# 7: THE WEATHER the host offers is this region's own, and the host's table and the export's list agree, so the
	#    panel and the plans cannot drift apart
	var wl: Array = meta.get("weather", [])
	var ids := []
	for w in wl:
		ids.append(String(w.get("id", "")))
	var fxorder: Array = KratorAtmosFx.order()
	var same := ids.size() == fxorder.size()
	if same:
		for i in ids.size():
			if not fxorder.has(ids[i]):
				same = false
	ok("the export's weather list and the host's own table are the same seven kinds",
		same and ids.has("dust") and ids.has("gale") and ids.has("whiteout") and ids.has("deadheat"),
		ids.size() == 7, ", ".join(ids))

	# 8: and they differ in the way the plans say: the black storm and the whiteout hide a Stalker and the gale does
	#    not, the gale is the windiest, the whiteout the blindest, and the dead heat brightens rather than dims
	var K: Dictionary = KratorAtmosFx.KINDS
	var dust: Dictionary = K["dust"]
	var gale: Dictionary = K["gale"]
	var wo: Dictionary = K["whiteout"]
	var dh: Dictionary = K["deadheat"]
	var cl: Dictionary = K["clear"]
	ok("each kind reads as itself: the storm and the whiteout hide a Stalker, the God-Bore is the windiest, the whiteout the blindest, the dead heat the brightest",
		bool(dust["hides"]) and bool(wo["hides"]) and not bool(gale["hides"])
			and float(gale["wind"]) > float(dust["wind"]) and float(wo["visibility_km"]) < float(dust["visibility_km"])
			and float(dh["sun"]) > float(cl["sun"]) and float(dust["sun"]) < 0.4,
		not bool(gale["hides"]),
		"the storm %.1f km and x%.1f wind; the God-Bore x%.1f; the whiteout %.0f m; the dead heat sun x%.2f"
			% [float(dust["visibility_km"]), float(dust["wind"]), float(gale["wind"]),
			   float(wo["visibility_km"]) * 1000.0, float(dh["sun"])])

	# 9: the water has a LEVEL of its own, not just a mask. Without wlevel.png a host can only lay water on the lake
	#    bed, which draws as a stain on the floor rather than as a lake.
	var wi := Image.new()
	var li := Image.new()
	var lv_ok := wi.load(DATA + "water.png") == OK and li.load(DATA + "wlevel.png") == OK
	var wet := 0
	var levelled := 0
	var above := 0
	if lv_ok:
		var lo2 := float(meta["height"]["lo"])
		var hi2 := float(meta["height"]["hi"])
		for z in mini(wi.get_height(), li.get_height()):
			for x in mini(wi.get_width(), li.get_width()):
				if wi.get_pixel(x, z).r < 0.5:
					continue
				wet += 1
				var r := li.get_pixel(x, z).r
				if r > 0.0:
					levelled += 1
					if lo2 + r * (hi2 - lo2) > -2600.0:
						above += 1
	ok("every water cell has its surface height recorded beside it, on height.png's own scale",
		lv_ok and wet > 0 and levelled == wet and above == wet,
		not (lv_ok and levelled == 0),
		"%d water cells, %d with a level" % [wet, levelled])

	# 10: grit is on for the kinds that carry something and off for the kinds that do not. The monsoon is rain, which
	#     is weather_fx.gd's box, not grit's.
	var G: Dictionary = KratorGritFx.GRIT
	var carries := G.has("dust") and G.has("whiteout") and G.has("gale") and G.has("duststorm_season")
	var bare := not G.has("clear") and not G.has("deadheat") and not G.has("monsoon")
	ok("grit is drawn for the four kinds that carry something and for none of the three that do not",
		carries and bare and float(G["dust"]["amount"]) > float(G["duststorm_season"]["amount"]),
		not G.has("clear"),
		"%d kinds carry grit: %s" % [G.size(), ", ".join(G.keys())])

	# 11: a mote is metres across, not a grain. Grains were invisible: at a third of a metre a quad two hundred
	#     metres off is a fraction of a pixel.
	var smallest := 999.0
	for k in G:
		smallest = minf(smallest, float(G[k]["size"]))
	ok("a mote is metres across, so it is visible at the distance the fog allows",
		smallest >= 1.5 and float(G["dust"]["size"]) >= 5.0,
		not (smallest < 0.5),
		"the smallest mote is %.1f m, the storm's %.1f m" % [smallest, float(G["dust"]["size"])])

	# 12: the vantages point at ground inside the box, and at something other than their own eye
	# catch_bowl.gd has no class_name (it is a scene script), so the vantages are read off its source
	var V: Dictionary = _views()
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	var good := V.size() >= 4
	for k in V:
		var e: Vector3 = V[k]["eye"]
		var t: Vector3 = V[k]["at"]
		# 1 px is 2 km. The threshold was 4 px, written when every vantage was a long view over the region; a
		# close one (kolli, 1.7 px = 3.4 km from the seep it looks at) is a legitimate vantage and not an eye
		# sitting on its own target, which is what this is guarding against.
		if e.distance_to(t) < 1.0:
			good = false
		for q in [e, t]:
			if q.x < float(bx[0]) or q.x > float(bx[2]) or q.y < float(bx[1]) or q.y > float(bx[3]):
				good = false
	ok("every vantage looks from one place in the box at another",
		good, V.size() >= 4, "%d vantages: %s" % [V.size(), ", ".join(V.keys())])

	# 13: the near-field layer takes the core's noise and writes no hash of its own (CLAUDE.md: do not copy
	#     infrastructure into a build -- take the core module)
	var shf := FileAccess.open("res://shaders/catch_bowl_ground.gdshader", FileAccess.READ)
	var sht := shf.get_as_text() if shf else ""
	if shf:
		shf.close()
	var takes_core := sht.find("lib/breakup.gdshaderinc") >= 0 and sht.find("km_n(") >= 0
	# the CODE, not the prose: the shader's own header explains why it does not use fract(sin(large)), and scanning
	# the whole file for that string made the check fail on the comment that exists to say it is not there
	var code := ""
	for ln in sht.split("\n"):
		var t: String = ln.strip_edges()
		if t.begins_with("//"):
			continue
		var c := t.find("//")
		code += (t.substr(0, c) if c >= 0 else t) + "\n"
	var own_hash := code.find("fract(sin") >= 0 or code.find("float hash") >= 0 or code.find("randomSeed") >= 0
	ok("the ground shader takes core/rand's noise through the shader library and writes none of its own",
		takes_core and not own_hash and sht.find("dune_") >= 0,
		not (sht == ""), "%d characters of code, breakup.gdshaderinc %s, no hash of its own: %s" % [code.length(), "included" if takes_core else "MISSING", str(not own_hash)])

	# 14: the dune profile is ASYMMETRIC, which is the whole reason a dune reads as a dune rather than as corrugated
	#     iron: a long windward rise and a short slipface at the angle of repose.
	var wind := 0.0
	var lee := 0.0
	var re2 := RegEx.new()
	re2.compile("f < (0\\.[0-9]+) \\? smoothstep")
	var m2 := re2.search(sht)
	if m2:
		wind = float(m2.get_string(1))
		lee = 1.0 - wind
	ok("the dune profile is asymmetric: a long windward rise and a short slipface",
		wind > 0.6 and lee > 0.05 and wind > lee * 2.0,
		not (absf(wind - 0.5) < 0.01), "windward %.2f of the dune, slipface %.2f" % [wind, lee])

	# 15: a rock is placed by core/rand from its cell, so the same ground gives the same rocks however the camera got
	#     there -- never a draw-order stream (CLAUDE.md: "a tile or cell is seeded from a hash of (world, cell,
	#     index, salt), never from how many draws came before it")
	var RK := load("res://krator/catch_bowl_rocks.gd")
	var rsrc := FileAccess.open("res://krator/catch_bowl_rocks.gd", FileAccess.READ)
	var rtxt := rsrc.get_as_text() if rsrc else ""
	if rsrc:
		rsrc.close()
	var by_cell := rtxt.find("KRand.cell(SEED") >= 0
	var no_rng := rtxt.find("RandomNumberGenerator") < 0 and rtxt.find("randf()") < 0 and rtxt.find("randi()") < 0
	var a1 = KRand.cell(7731, 412, -88)
	var a2 = KRand.cell(7731, 412, -88)
	var a3 = KRand.cell(7731, 413, -88)
	ok("rocks are placed from their cell by core/rand, and the same cell gives the same rock twice",
		by_cell and no_rng and a1 == a2 and a1 != a3 and RK != null,
		not (a1 == a3), "cell(412,-88) gives %d twice; cell(413,-88) gives %d" % [a1, a3])

	# 16: the ground-layer set is packed, six layers in terrain.gdshader's own roles, so it drops into the 1:1
	#     shader when the region is cut rather than being repacked
	var lf := FileAccess.open("res://data/ground_layers/catch-bowl/layers.json", FileAccess.READ)
	var ldoc: Dictionary = JSON.parse_string(lf.get_as_text()) if lf else {}
	if lf:
		lf.close()
	var lrows: Array = ldoc.get("layers", [])
	var all_there := lrows.size() == 6
	var lnames := []
	for r in lrows:
		lnames.append(String(r.get("name", "?")))
		if not FileAccess.file_exists("res://data/ground_layers/catch-bowl/" + String(r.get("albedo", ""))):
			all_there = false
		if not FileAccess.file_exists("res://data/ground_layers/catch-bowl/" + String(r.get("normal_rough", ""))):
			all_there = false
		if float(r.get("tile_m", 0.0)) <= 0.0:
			all_there = false
	ok("the ground-layer set is packed: six desert layers with their maps and tile sizes",
		all_there and String(ldoc.get("set", "")) == "catch-bowl",
		lrows.size() != 0, "%d layers: %s" % [lrows.size(), ", ".join(lnames)])

	# 17: the shader normalises the grain on the texture's OWN mip rather than a passed-in mean. The mean in
	#     layers.json is linear and whether the sampler hands back linear or sRGB is the thing not to assume: with
	#     the wrong one a mid grey divides to 2.4, every clamp saturates and the ground renders blown white.
	var on_mip := sht.find("textureLod(gl_albedo") >= 0 and sht.find("9.0") >= 0
	ok("the grain is normalised on the texture's own top mip, not on a mean in an assumed colour space",
		on_mip and sht.find("layer_mean") < 0 and sht.find("kh_tame") >= 0,
		not (sht.find("layer_mean") >= 0), "textureLod normalisation %s" % ("present" if on_mip else "MISSING"))

	# 18: the flora follows the kit's own rule, not an even scatter. biomes/catch's species header: what grows lives
	#     on GROUNDWATER -- the tugai at the springs, the halophytes on the salt, the broom on the sand -- and the
	#     poplar's harvest note says it "dies standing when the water falls. Its dead stand a century."
	var FL := load("res://krator/catch_bowl_flora.gd")
	var fsrc := FileAccess.open("res://krator/catch_bowl_flora.gd", FileAccess.READ)
	var ftxt := fsrc.get_as_text() if fsrc else ""
	if fsrc:
		fsrc.close()
	var fl = FL.new()
	var at_spring: String = fl._species_for(600.0, 0.01, 2.0, 0.95)       # beside water
	var on_channel: String = fl._species_for(600.0, 0.01, 20.0, 0.95)     # a dead channel, 20 km off
	var on_salt: String = fl._species_for(-1100.0, 0.01, 90.0, 0.99)      # the Bowl's pan
	var on_scarp: String = fl._species_for(600.0, 0.40, 2.0, 0.99)        # a cliff beside the water
	fl.free()
	var right := at_spring == "poplar_live" and on_channel == "poplar_dead" \
		and (on_salt == "brinelamp" or on_salt == "saltbush") and on_scarp == ""
	ok("the flora follows the kit's rule: living tugai at a spring, dead snags on a dead channel, halophytes on the salt, nothing on a scarp",
		right and ftxt.find("KRand.cell(SEED") >= 0,
		not (at_spring == on_channel),
		"at a spring %s, 20 km off %s, on the salt %s, on a scarp %s" % [at_spring, on_channel, on_salt,
			"nothing" if on_scarp == "" else on_scarp])

	# 19: the blown sand is its own layer, on in any wind over sand, not a weather kind
	var gsrc := FileAccess.open("res://krator/grit_fx.gd", FileAccess.READ)
	var gtxt := gsrc.get_as_text() if gsrc else ""
	if gsrc:
		gsrc.close()
	ok("blown sand is a layer of its own, hugging the ground and following the wind in any weather",
		gtxt.find("_salt_tick") >= 0 and gtxt.find("saltation") >= 0 and not KratorGritFx.GRIT.has("clear"),
		not KratorGritFx.GRIT.has("clear"),
		"saltation %s, and it is not a weather kind" % ("present" if gtxt.find("_salt_tick") >= 0 else "MISSING"))

	# 20: the colour grade is a CURVE from black to white, not a multiplier. Setting both ends near 1.0 maps every
	#     input to white, which is exactly what the first pass rendered.
	var gr := Gradient.new()
	var warm := 0.75
	gr.set_color(0, Color(0.0, 0.012 * warm, 0.045 * warm))
	gr.set_color(1, Color(1.0, 1.0 - 0.035 * warm, 1.0 - 0.10 * warm))
	var dark: Color = gr.sample(0.0)
	var light: Color = gr.sample(1.0)
	ok("the grade's colour correction runs black to white, so it is a curve and not a multiplier",
		dark.r < 0.1 and light.r > 0.9 and dark.b > dark.r and light.b < light.r
			and KratorAtmosFx.GRADE.size() == KratorAtmosFx.KINDS.size(),
		not (dark.r > 0.9), "dark %s, light %s, %d kinds graded" % [str(dark), str(light), KratorAtmosFx.GRADE.size()])

	# 21: recorded routes, Stalker Gate graben branches, Twins trails & underground bores/tubes -- and ZERO trail to Hub 01
	var routes: Array = meta.get("routes", [])
	var r_ids := []
	var surf_n := 0
	var under_n := 0
	var hub_road := false
	for r in routes:
		var rid := String(r.get("id", ""))
		var rnm := String(r.get("name", "")).to_lower()
		r_ids.append(rid)
		if bool(r.get("underground", false)):
			under_n += 1
		else:
			surf_n += 1
		if rnm.find("hub 01") >= 0 or rnm.find("sodpa02bfv") >= 0:
			hub_road = true
	ok("routes carry surface highways/trails and underground bores/tubes, the three Stalker Gate branches (no south), and zero trail to Hub 01",
		surf_n >= 12 and under_n >= 3 and r_ids.has("gate.west") and r_ids.has("gate.northeast") and r_ids.has("gate.southeast")
			and not r_ids.has("gate.south") and r_ids.has("twins.route_b") and r_ids.has("twins.route_a") and not hub_road,
		not hub_road and not r_ids.has("gate.south"),
		"%d surface, %d underground; Hub 01 road present: %s" % [surf_n, under_n, str(hub_road)])

	# 22: the Stalker Gate waystation network (10 kept posts + 39 unmanned bothies) and named Twins/Catch setpiece stops
	var stops: Array = meta.get("stops", [])
	var bothies: Array = meta.get("bothies", [])
	var kept_n := 0
	var stop_ids := []
	for sp in stops:
		stop_ids.append(String(sp.get("id", "")))
		if bool(sp.get("kept", false)):
			kept_n += 1
	ok("all 10 kept Stalker Gate wayhouses, 39 unmanned day-march bothies, Twins stops, highland tarns and the Rangers' Last Cairn are exported",
		kept_n == 10 and bothies.size() == 39 and stop_ids.has("twins.brazier") and stop_ids.has("twins.hall")
			and stop_ids.has("godsgate.babalhawa") and stop_ids.has("rangers.last_cairn") and stop_ids.has("tarn.1"),
		bothies.size() != 0 and kept_n == 10,
		"%d kept posts, %d total stops/setpieces, %d bothies" % [kept_n, stops.size(), bothies.size()])

	# 23: moving caravan rounds (`CATCH_TUNE`, `BOWL_TUNE`, `STALKER_TUNE` patrols) advance deterministically along their polylines
	var NET := load("res://krator/catch_bowl_network.gd")
	var net_inst = NET.new()
	net_inst._m = float(meta.get("m_per_sample", 2000.0))
	var bpx: Array = meta.get("box_px", [0, 0, 0, 0])
	net_inst._box_x0 = float(bpx[0])
	net_inst._box_y0 = float(bpx[1])
	net_inst._build_caravans(meta)
	var pos_d0: Vector3 = net_inst.train_pos_at_day(0, 0.0)
	var pos_d5: Vector3 = net_inst.train_pos_at_day(0, 5.0)
	var pos_d5_again: Vector3 = net_inst.train_pos_at_day(0, 5.0)
	var train_cnt: int = net_inst._trains.size()
	net_inst.free()
	ok("all seven caravan & Ranger patrol rounds spawn trains that move deterministically day by day",
		(meta.get("caravans", []) as Array).size() == 7 and train_cnt >= 15
			and pos_d0.distance_to(pos_d5) > 50000.0 and pos_d5.distance_to(pos_d5_again) < 0.01,
		not (pos_d0.distance_to(pos_d5) < 1.0),
		"%d trains across 7 rounds; train 0 moved %.1f km in 5 days" % [train_cnt, pos_d0.distance_to(pos_d5) / 1000.0])

	# 24: outlaw brotherhoods (`BF-05` Salt-Thirsters, `BF-06` Glass-Eaters, `BF-07` Tin-Skulls) carry HQs, sub-camps & bounties,
	#     while Stalkers remain hidden from visible markers and Hub 01 carries `ancient_ruin: true` (no settlement label)
	var outlaws: Array = meta.get("outlaws", [])
	var ol_ids := []
	for ol in outlaws:
		ol_ids.append(String(ol.get("id", "")))
	var hub_site := {}
	for s in sites:
		if String(s.get("id", "")) == "sodpa02bfv":
			hub_site = s
	ok("BF-05, BF-06 and BF-07 outlaw brotherhoods are placed with HQs, sub-camps and bounties, while Hub 01 is an unlabelled ancient ruin",
		ol_ids.has("BF-05") and ol_ids.has("BF-06") and ol_ids.has("BF-07")
			and bool(hub_site.get("ancient_ruin", false)) and String(hub_site.get("name", "")).to_lower().find("hub 01") < 0,
		not ol_ids.has("stalker") and String(hub_site.get("name", "")).to_lower().find("hub 01") < 0,
		"outlaws: %s; ruin marker: '%s'" % [", ".join(ol_ids), String(hub_site.get("name", ""))])

	# 25: live ambient hazard evaluation across the four provinces:
	#     - Bowl floor (-1,206 m, +47 C deadheat) -> ~1.86 atm (no thin-air) + strong `hot`
	#     - SE outer wall crest (+10,500 m, -22 C God-Bore) -> `thin-air` + `death_zone` + wind-amplified `cold`
	#     - Catch floor (+380 m, black storm) -> `caustic-dust` + `dust` (while Bowl storm is non-caustic ochre dust)
	var hz_bowl: Dictionary = KratorCatchBowlNetwork.evaluate_hazards(meta, 1225.0, 1149.0, -1206.0, 47.0, "deadheat", 1.0)
	var hz_wall: Dictionary = KratorCatchBowlNetwork.evaluate_hazards(meta, 1100.0, 1250.0, 10500.0, -22.0, "gale", 2.8)
	var hz_catch_storm: Dictionary = KratorCatchBowlNetwork.evaluate_hazards(meta, 1080.0, 1410.0, 380.0, 26.0, "dust", 2.0)
	var hz_bowl_storm: Dictionary = KratorCatchBowlNetwork.evaluate_hazards(meta, 1250.0, 1150.0, -1150.0, 34.0, "dust", 2.0)
	var dbowl: Dictionary = hz_bowl["doses"]
	var dwall: Dictionary = hz_wall["doses"]
	var dcatch: Dictionary = hz_catch_storm["doses"]
	var dbstorm: Dictionary = hz_bowl_storm["doses"]
	ok("ambient hazards differentiate the provinces: Bowl dead-heat (`hot` at >1.8 atm), Wall crest (`thin-air` + `death_zone` + God-Bore `cold`), and Catch black storm (`caustic-dust` vs Bowl ochre `dust`)",
		float(hz_bowl["atm"]) > 1.80 and not dbowl.has("thin-air") and float(dbowl.get("hot", 0.0)) > 0.5
			and bool(hz_wall["death_zone"]) and float(dwall.get("thin-air", 0.0)) > 0.3 and float(dwall.get("cold", 0.0)) > 0.7
			and dcatch.has("caustic-dust") and not dbstorm.has("caustic-dust") and dbstorm.has("dust"),
		not dcatch.is_empty() and not dbstorm.has("caustic-dust"),
		"Bowl %.2f atm hot=%.2f; Wall %.2f atm thin=%.2f cold=%.2f; Catch caustic=%s"
			% [float(hz_bowl["atm"]), float(dbowl.get("hot", 0.0)), float(hz_wall["atm"]),
			   float(dwall.get("thin-air", 0.0)), float(dwall.get("cold", 0.0)), str(dcatch.get("caustic-dust", 0.0))])

	# 26: Ranger HQ (`sz85a8i5js`) implements its standing Stalker bounty as a high exchange price for salvaged
	#     Stalker pneumatic guns (`stalker_guns`, mounted as gate guns at important places across the Yuni lands) and
	#     Ancient-alloy blades (`stalker_blades`, used by the White-Blade Watch elite Ranger unit)
	var rb: Dictionary = meta.get("ranger_bounties", {})
	var ex_w: Array = rb.get("exchange_warrants", [])
	var eu_rec: Dictionary = rb.get("elite_unit", {})
	var gg_sites: Array = rb.get("gate_gun_sites", [])
	var has_gun := false
	var has_blade := false
	for w in ex_w:
		if String(w.get("trophy_good", "")) == "stalker_guns" and bool(w.get("standing", false)) and int(w.get("exchange_talents", 0)) >= 400:
			has_gun = true
		if String(w.get("trophy_good", "")) == "stalker_blades" and bool(w.get("standing", false)) and int(w.get("exchange_talents", 0)) >= 250:
			has_blade = true
	ok("Ranger HQ's Stalker bounty exchanges pneumatic guns (mounted as gate guns across the Yuni lands) and Ancient-alloy blades (used by the elite Ranger unit)",
		String(rb.get("issuer", "")) == "sz85a8i5js" and has_gun and has_blade
			and String(eu_rec.get("weapon", "")) == "stalker_blades" and gg_sites.size() >= 8 and gg_sites.has("yuni.caravan_gate"),
		not ex_w.is_empty() and not gg_sites.is_empty(),
		"%d weapon warrants, elite unit %s, %d Yuni gate-gun sites" % [ex_w.size(), String(eu_rec.get("id", "?")), gg_sites.size()])

	_twins_relief_checks(meta)

	print("catch_bowl_test: " + ("all passed" if fails == 0 else str(fails) + " failed"))
	quit(1 if fails > 0 else 0)





# the host's vantages, read off the script rather than instanced: the test has no viewport to build terrain in
func _views() -> Dictionary:
	var src := FileAccess.open("res://krator/catch_bowl.gd", FileAccess.READ)
	if src == null:
		return {}
	var txt := src.get_as_text()
	src.close()
	var out := {}
	for line in txt.split("\n"):
		var t := line.strip_edges()
		if not t.begins_with("\"") or t.find("\"eye\":") < 0:
			continue
		var name := t.substr(1, t.find("\"", 1) - 1)
		var nums := []
		var re := RegEx.new()
		re.compile("-?[0-9]+\\.[0-9]+")
		for m in re.search_all(t):
			nums.append(float(m.get_string()))
		if nums.size() >= 6:
			out[name] = {"eye": Vector3(nums[0], nums[1], nums[2]), "at": Vector3(nums[3], nums[4], nums[5])}
	return out


# 27: THE TWINS ARE MOUNTAINS (the owner, 2026-12-14: "It needs to feel like a rugged, mountainous region but currently
#     reads as too flat"). The coast is built as the host builds it, and with it the 500 m relief (catch_bowl_relief.gd).
func _twins_relief_checks(meta: Dictionary) -> void:
	var img := Image.new()
	if img.load(DATA + "height.png") != OK:
		ok("the Twins relief: height.png loads", false, true)
		return
	var nx := img.get_width()
	var nz := img.get_height()
	var lo := float(meta["height"]["lo"])
	var hi := float(meta["height"]["hi"])
	var m := float(meta.get("m_per_sample", 2000.0))
	var wi := Image.new()
	var li := Image.new()
	var pi := Image.new()
	var has_w := wi.load(DATA + "water.png") == OK
	var has_l := li.load(DATA + "wlevel.png") == OK
	var has_p := pi.load(DATA + "polygons.png") == OK
	var n := nx * nz
	var hts := PackedFloat32Array(); hts.resize(n)
	var raw_w := PackedFloat32Array(); raw_w.resize(n)
	var wl := PackedFloat32Array(); wl.resize(n)
	var rain := PackedFloat32Array(); rain.resize(n); rain.fill(35.0)
	var temp := PackedFloat32Array(); temp.resize(n); temp.fill(10.0)
	var geol := PackedByteArray(); geol.resize(n)
	var poly := PackedByteArray(); poly.resize(n)
	for z: int in nz:
		for x: int in nx:
			var i := z * nx + x
			hts[i] = lo + img.get_pixel(x, z).r * (hi - lo)
			raw_w[i] = (1.0 if wi.get_pixel(x, z).r > 0.5 else 0.0) if has_w else 0.0
			wl[i] = (lo + li.get_pixel(x, z).r * (hi - lo)) if (has_l and raw_w[i] > 0.5) else hts[i]
			poly[i] = int(roundf(pi.get_pixel(x, z).r * 255.0)) if has_p else 0
	var coast = CoastScript.new()
	coast.build(hts, raw_w, wl, rain, temp, geol, poly, nx, nz, m, meta)
	var rel = coast.relief
	ok("the Twins relief is built with the coast (catch_bowl_relief.gd)", rel != null and int(rel.rnx) > 100,
		coast != null, str(rel.stats) if rel != null else "none")
	if rel == null:
		return
	var bx := float(meta["box_px"][0])
	var by := float(meta["box_px"][1])

	# 27a: steep. The median slope over the Twins' inner samples at 500 m, with the relief and without it
	var with_r: Array[float] = []
	var without_r: Array[float] = []
	var d := 500.0
	for j: int in range(0, int(rel.rnz), 3):
		for i: int in range(0, int(rel.rnx), 3):
			var wx: float = rel.x0_m + float(i) * 500.0
			var wz: float = rel.z0_m + float(j) * 500.0
			var gi := clampi(int(roundf(wx / m)), 0, nx - 1)
			var gj := clampi(int(roundf(wz / m)), 0, nz - 1)
			if poly[gj * nx + gi] != 6 or float(coast.bio_twins[gj * nx + gi]) < 0.95:
				continue
			var sx: float = (coast.shaped_height_at(wx + d, wz) - coast.shaped_height_at(wx - d, wz)) / (2.0 * d)
			var sz: float = (coast.shaped_height_at(wx, wz + d) - coast.shaped_height_at(wx, wz - d)) / (2.0 * d)
			with_r.append(sqrt(sx * sx + sz * sz))
			var rx: float = (coast._tri_height_raw(wx + d, wz) - coast._tri_height_raw(wx - d, wz)) / (2.0 * d)
			var rz: float = (coast._tri_height_raw(wx, wz + d) - coast._tri_height_raw(wx, wz - d)) / (2.0 * d)
			without_r.append(sqrt(rx * rx + rz * rz))
	with_r.sort()
	without_r.sort()
	var med_w := with_r[with_r.size() / 2] if with_r.size() else 0.0
	var med_o := without_r[without_r.size() / 2] if without_r.size() else 0.0
	var p90_w := with_r[int(with_r.size() * 0.9)] if with_r.size() else 0.0
	ok("the Twins read as mountains: median slope at 500 m over 0.14 and a tenth of the ground over 0.35",
		med_w >= 0.14 and p90_w >= 0.35, med_o < 0.14,
		"median %.3f, p90 %.3f over %d samples; the scale model alone %.3f" % [med_w, p90_w, with_r.size(), med_o])

	# 27b: what is placed does not move -- every stop, site and bothy, and every surface route vertex
	var worst := 0.0
	var worst_name := ""
	for key: String in ["stops", "sites", "bothies"]:
		for s_any in meta.get(key, []):
			var sd: Dictionary = s_any
			var v: float = absf(rel.at((float(sd["px"]) - bx) * m, (float(sd["py"]) - by) * m))
			if v > worst:
				worst = v
				worst_name = String(sd.get("id", ""))
	for r_any in meta.get("routes", []) + meta.get("caravans", []):
		var rd: Dictionary = r_any
		if bool(rd.get("underground", false)):
			continue
		for p_any in rd.get("px", []):
			var pa: Array = p_any
			var v2: float = absf(rel.at((float(pa[0]) - bx) * m, (float(pa[1]) - by) * m))
			if v2 > worst:
				worst = v2
				worst_name = String(rd.get("id", ""))
	var hollow: float = absf(rel.at((1038.0 - bx) * m, (1552.0 - by) * m))
	if hollow > worst:
		worst = hollow
		worst_name = "BF-11 the Dry Hollow"
	ok("every stop, site, bothy, surface route and the Black Ninth's Dry Hollow keeps the scale model's height (under 1 m of relief)",
		worst < 1.0, float(rel.stats.get("max_m", 0.0)) > 300.0,
		"worst %.2f m at %s; the relief reaches %.0f..%.0f m" % [worst, worst_name, float(rel.stats.get("min_m", 0.0)), float(rel.stats.get("max_m", 0.0))])

	# 27c: only the Twins: none on the Catch's floor or the Bowl (Kolli's seep, the Bowl's salt)
	var kolli: float = absf(rel.at((1058.0 - bx) * m, (1367.0 - by) * m)) + absf(rel.at((1206.0 - bx) * m, (1163.0 - by) * m))
	var inside: float = absf(rel.at((1000.0 - bx) * m, (1520.0 - by) * m)) + absf(rel.at((975.0 - bx) * m, (1470.0 - by) * m)) \
		+ absf(rel.at((1060.0 - bx) * m, (1505.0 - by) * m))
	ok("the relief is the Twins' alone: zero on the Catch's floor and the Bowl's salt", kolli < 0.001, inside > 50.0,
		"outside %.3f m, three Twins points %.0f m" % [kolli, inside])

	# 27d: the mesh and the walker agree -- at 500 m vertices the shaped height is the raw height plus the grid's offset
	var mis := 0.0
	for k: int in 40:
		var i2 := 7 + (k * 37) % (int(rel.rnx) - 14)
		var j2 := 7 + (k * 53) % (int(rel.rnz) - 14)
		var wx2: float = rel.x0_m + float(i2) * 500.0
		var wz2: float = rel.z0_m + float(j2) * 500.0
		var c_far: bool = absf(float(coast.f_raw_m[clampi(int(wz2 / m), 0, nz - 1) * nx + clampi(int(wx2 / m), 0, nx - 1)])) > 5800.0
		if c_far:
			mis = maxf(mis, absf(coast.shaped_height_at(wx2, wz2) - (coast._tri_height_raw(wx2, wz2) + float(rel.dh[j2 * int(rel.rnx) + i2]))))
	ok("the terrain mesh, the walker and the grid agree at the 500 m vertices", mis < 0.01, true, "worst %.4f m" % mis)

	# 27e: the two Twins stand as cones: 3..9 km out the ground falls at least 1:5 on average, every way round
	for c_any in [Vector2(988.0, 1458.0), Vector2(1042.0, 1498.0)]:
		var c: Vector2 = c_any
		var cx := (c.x - bx) * m
		var cz := (c.y - by) * m
		var fall := 0.0
		var fall_raw := 0.0
		for a_i: int in 16:
			var a := TAU * float(a_i) / 16.0
			fall += (coast.shaped_height_at(cx + cos(a) * 3000.0, cz + sin(a) * 3000.0) - coast.shaped_height_at(cx + cos(a) * 9000.0, cz + sin(a) * 9000.0)) / 6000.0
			fall_raw += (coast._tri_height_raw(cx + cos(a) * 3000.0, cz + sin(a) * 3000.0) - coast._tri_height_raw(cx + cos(a) * 9000.0, cz + sin(a) * 9000.0)) / 6000.0
		fall /= 16.0
		fall_raw /= 16.0
		ok("the Twin at %s stands as a stratocone: its 3..9 km flank falls 1:7 or steeper" % str(c), fall >= 0.14, fall_raw < 0.14,
			"mean fall %.3f (the scale model alone %.3f)" % [fall, fall_raw])

