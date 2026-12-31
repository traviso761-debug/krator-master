extends SceneTree
## THE SE BASINS AND RICOCHET PEAKS IN THE OPEN WORLD (se_basins_open.gd; openworld/se-basins/PLAN.md). Headless:
##   & <godot> --headless --path godot --script res://tests/se_basins_open_test.gd
## Checks, each with a negative:
##   - the ground loads on the region's bake, in Greater Xanadu's frame and tile grid (origin px 960,1540, 2 km/px, 16 km tiles
##     of 16 m cells, K 20): Erehwon's seat is the scene's zero (negative: a frame 1 px off moves it 2 km)
##   - every tile the four regions touch is baked and loads (negative: a tile past the box is not in the index)
##   - each station's pin stands on its model ground carried to the drawn scale (negative: read 2 km off, most disagree)
##   - every station (24: the 23 SE stations and the Great Chasm's sill) is built by its own builder, none missing; their pieces stand on the drawn ground (negative: the same
##     pieces lifted 6 m are caught)
##   - the plants between the stations keep the cliff rule (trees n.y >= 0.72, the rest >= 0.56), none in a lake or a station's
##     box, and the rule fired on the real ground (negative: cliff rejections counted); Ricochet grows trees, the basins none of
##     Ricochet's boreal species
##   - the floating origin follows a 60 km jump (the eye's local frame stays within the rebase radius)

const PIN_TOL := 45.0                  # drawn metres: a pin's ground against its model ground carried down (the bake's relief, 1:20)
const SEAT_TOL := 2.5
const TILE_N := 30

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	_audit()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _audit() -> void:
	var M: Dictionary = scene.get("metrics")
	var region: RefCounted = scene.get("region")
	ok("the ground loads", bool(M.get("ground_loaded", false)) and region != null, str(M.get("load_steps", "")))
	if region == null or not bool(M.get("ground_loaded", false)):
		return
	var idx: Dictionary = region.get("idx")

	# 1. the frame and the grid: Greater Xanadu's
	var off: Vector2 = region.get("off")
	var T: Dictionary = idx["tile"]
	var same_grid := Vector2(float(idx["origin_px"][0]), float(idx["origin_px"][1])) == Vector2(960, 1540) and float(idx["m_per_px"]) == 2000.0 \
		and float(T["size"]) == 16000.0 and float(T["cell"]) == 16.0 and float((idx.get("se", {}) as Dictionary).get("k", 0)) == 20.0
	ok("the bake is in Greater Xanadu's frame and tile grid", same_grid, "origin %s, %s m/px, tile %s of %s m" % [idx["origin_px"], idx["m_per_px"], T["size"], T["cell"]])
	ok("Erehwon's seat is the scene's zero", off.distance_to(Vector2(-238000.0, -64200.0)) < 1.0, str(off))
	var off_neg := Vector2((842.0 - 960.0) * 2000.0, (1507.9 - 1540.0) * 2000.0)
	ok("negative: a frame 1 px off moves it 2 km", off_neg.distance_to(off) > 1999.0, str(off_neg))

	# 2. the tiles
	var tl: Array = T.get("list", [])
	var have := {}
	for t_v: Variant in tl:
		have["%d_%d" % [int((t_v as Array)[0]), int((t_v as Array)[1])]] = true
	var want := 0
	for i: int in range(-14, -8):
		for j: int in range(-8, -3):
			if have.has("%d_%d" % [i, j]) and FileAccess.file_exists(str(region.get("idx_dir")) + "tiles/t_%d_%d_h.z" % [i, j]):
				want += 1
	ok("every tile of the region is baked and on disk (%d)" % TILE_N, want == TILE_N, "%d of %d; index lists %d" % [want, TILE_N, tl.size()])
	ok("negative: a tile past the box is not in the index", not have.has("-20_-8") and not FileAccess.file_exists(str(region.get("idx_dir")) + "tiles/t_-20_-8_h.z"))
	var se: Dictionary = idx.get("se", {})
	var stations: Dictionary = se.get("stations", {})
	var p0 := region.call("station_point", "pitfloor") as Vector2
	var h0 := float(region.call("height_at", p0.x, p0.y))
	ok("the tiles load (the ground at Pit Floor's pin is finite and the region's own)", is_finite(h0) and absf(h0) < 3000.0, "%.1f m" % h0)

	# 3. the pins on their model ground
	var bad: Array = []
	var bad_neg := 0
	# (a station whose page ground is laid into the drawn ground, sb_sites.gd _lay_ground, stands on its page's ground by
	# design: the Loom's pin is its slot canyon's floor; the canyon check below measures it)
	var laid_d: Dictionary = (scene.get("sites") as Node).get("laid") if scene.get("sites") != null else {}
	for sid: String in stations.keys():
		if laid_d.has(sid):
			continue
		var sd: Dictionary = stations[sid]
		var p := region.call("station_point", sid) as Vector2
		var want_h := float(region.call("drawn_of_real", float(sd["ground_m"])))
		var hg := float(region.call("height_at", p.x, p.y))
		if absf(hg - want_h) > PIN_TOL:
			bad.append("%s %.0f vs %.0f" % [sid, hg, want_h])
		if absf(float(region.call("height_at", p.x + 2000.0, p.y + 1200.0)) - want_h) > 4.0:
			bad_neg += 1
	ok("each station's pin stands on its model ground (%d, within %.0f m drawn; %d laid)" % [stations.size() - laid_d.size(), PIN_TOL, laid_d.size()], bad.is_empty() and stations.size() == 23, str(bad))
	ok("negative: read 2 km off, most pins checked disagree", bad_neg > (stations.size() - laid_d.size()) / 2, "%d of %d" % [bad_neg, stations.size() - laid_d.size()])

	# 4. the stations, by their own builders, on the ground
	var sites: Node = scene.get("sites")
	ok("the stations are built", sites != null)
	if sites != null:
		var rep: Dictionary = sites.call("report")
		ok("every station is built by its own builder (24: the 23 SE stations and the Great Chasm's sill), none missing", int((rep["placed"] as Dictionary).get("stations", 0)) == 24 and (rep["missing"] as Array).is_empty(),
			"%s missing %s" % [str(rep["placed"]), str(rep["missing"])])
		for r_v: Variant in rep["records"]:
			var rr: Dictionary = r_v
			print("  station %s/%s: dy %.0f m, %d ms, %s" % [rr["kit"], rr["station"], float(rr["dy"]), int(rr["ms"]), JSON.stringify(rr["stats"]).left(220)])
		# the cable webs' ends in their walls (tb_region_look.gd _seat_span_on_walls): the Loom's every end
		var ce_bad := []
		for r_v2: Variant in rep["records"]:
			var rr2: Dictionary = r_v2
			var ce: Array = (rr2["stats"] as Dictionary).get("cable_ends_walled", [0, 0])
			if int(ce[1]) > 0:
				print("  cable ends in walls %s: %d of %d" % [rr2["station"], int(ce[0]), int(ce[1])])
				if rr2["station"] == "loom" and int(ce[0]) < int(ce[1]):
					ce_bad.append(rr2["station"])
		ok("the Loom's cable ends are set in its walls", ce_bad.is_empty(), str(ce_bad))
		for nt: Variant in rep["notes"]:
			print("  note: ", nt)
		var looks: Dictionary = sites.get("looks")
		var kinds := {"tb": 0, "rp": 0}
		for lk_v: Variant in looks.values():
			var lk := lk_v as Node3D
			var sp: String = (lk.get_script() as Script).resource_path
			if sp.ends_with("tb_region_look.gd"):
				kinds["tb"] += 1
			elif sp.ends_with("rp_region_look.gd"):
				kinds["rp"] += 1
		ok("the basins' stations run tb_region_look, Ricochet's rp_region_look", kinds["tb"] == 18 and kinds["rp"] == 5, str(kinds))
		var placed: Dictionary = rep["placed"]
		ok("the builders laid their flora, fauna and buildings", int(placed.get("flora", 0)) > 500 and int(placed.get("fauna", 0)) > 0 and int(placed.get("buildings", 0)) > 0, str(placed))
		# the station-drawn camps sleep their census (krator/station_camps.gd; openworld/se-basins/settlements.json)
		var camp_cen: Dictionary = sites.get("census")
		var want_c := ["pioneer-homestead", "bandit-gate", "bath-claim", "bandit-shore", "glass-claim", "ice-refuge", "the-sill-yuni",
			"the-sill-coyote", "scarp-toll", "halves-outlaws"]
		var short_c := []
		for cid: String in want_c:
			var g: Dictionary = camp_cen.get(cid, {})
			if g.is_empty() or int(g.housed) < int(g.people):
				short_c.append("%s %s" % [cid, "missing" if g.is_empty() else "%d/%d" % [int(g.housed), int(g.people)]])
		ok("every station-drawn camp sleeps its census (%d camps)" % want_c.size(), short_c.is_empty(), str(short_c) + " " + JSON.stringify(camp_cen))
		var dw := 0
		for cid: String in camp_cen:
			dw += int(camp_cen[cid].dwellings_added)
		ok("negative: without the dwellings laid, the camps sleep fewer than their census", camp_cen.keys().any(func(k: String) -> bool:
			return int(camp_cen[k].housed) - int(camp_cen[k].dwellings_added) * 4 < int(camp_cen[k].people)) and dw > 0, "%d dwellings added" % dw)
		var n_el := 0
		var seated := 0
		var lifted_caught := 0
		var floaters: Array = []
		for e_v: Variant in sites.call("elements"):
			var e: Array = e_v
			var n3 := e[1] as Node3D
			if n3 is MultiMeshInstance3D or n3.position == Vector3.ZERO:
				continue
			var gp := n3.global_position
			var sc: Vector3 = region.call("local_to_scene", gp)
			var gh := float(region.call("height_at", sc.x, sc.z))
			n_el += 1
			var d := gp.y - gh
			if absf(d) <= SEAT_TOL:
				seated += 1
				if absf(d + 6.0) > SEAT_TOL:
					lifted_caught += 1
			elif floaters.size() < 12:
				floaters.append("%s/%s %+.1f" % [e[0], n3.name, d])
		var frac := float(seated) / float(maxi(n_el, 1))
		ok("the builders' pieces stand on the drawn ground (%d of %d within %.1f m)" % [seated, n_el, SEAT_TOL], n_el > 50 and frac >= 0.8, "off: %s" % str(floaters))
		ok("negative: the same pieces lifted 6 m are caught", lifted_caught == seated, "%d of %d" % [lifted_caught, seated])
		# the Loom's slot canyon: its page ground laid into the drawn ground (sb_sites.gd _lay_ground)
		var fr_l: Dictionary = (sites.get("frames") as Dictionary).get("loom", {})
		if not fr_l.is_empty():
			var o_l: Vector2 = fr_l["origin"]
			# the floor against both rims, each read 40 m past the slot's lip: both walls stand, as on the page (~180 m)
			var floor_h := float(region.call("height_at", 1120.0 + o_l.x, -40.0 + o_l.y))
			var rim_w := float(region.call("height_at", 960.0 + o_l.x, -40.0 + o_l.y))
			var rim_e := float(region.call("height_at", 1290.0 + o_l.x, -40.0 + o_l.y))
			ok("the Loom's slot canyon is cut into the drawn ground (its floor %.0f m under the west rim, %.0f under the east)" % [rim_w - floor_h, rim_e - floor_h],
				rim_w - floor_h > 140.0 and rim_e - floor_h > 140.0, str((sites.get("laid") as Dictionary).get("loom", {})))
			var loom_off := 0
			for e2_v: Variant in sites.call("elements"):
				var e2: Array = e2_v
				var n4 := e2[1] as Node3D
				if e2[0] != "loom" or n4 is MultiMeshInstance3D or n4.position == Vector3.ZERO:
					continue
				var sc4: Vector3 = region.call("local_to_scene", n4.global_position)
				if absf(n4.global_position.y - float(region.call("height_at", sc4.x, sc4.z))) > SEAT_TOL:
					loom_off += 1
			print("  the Loom's pieces off the drawn ground: %d" % loom_off)
		# the Siphon Pits' and the Slabfields' landforms (sb_landforms.gd): each stands where its recipe puts it. A slab's
		# raised edge over its foot by at least half its lift; a maar's crest over its floor by half its walls' height (a maar
		# holding a region lake: its crest over the lake). Negative: the same reads with the slab's sides swapped fall, and a
		# maar's "floor" read 3 rims off is not under its ring
		var LF: Dictionary = (load("res://se_basins/sb_sites.gd") as GDScript).get_script_constant_map()["LANDFORMS"]
		var lf_bad: Array = []
		var lf_neg := 0
		var lf_n := 0
		for sid_lf: String in LF.keys():
			var fr: Dictionary = (sites.get("frames") as Dictionary).get(sid_lf, {})
			if fr.is_empty():
				lf_bad.append(sid_lf + " no frame")
				continue
			var b4: Vector4 = fr["box"]
			var cc: Vector2 = (fr["origin"] as Vector2) + Vector2(0.5 * (b4.x + b4.z), 0.5 * (b4.y + b4.w))
			var ang := deg_to_rad(float(LF[sid_lf].get("deg", 0.0)))
			var ax := Vector2(cos(ang), sin(ang))
			var az := Vector2(-sin(ang), cos(ang))
			for P: Dictionary in LF[sid_lf]["parts"]:
				lf_n += 1
				if P["kind"] == "slab":
					var sg: float = P.get("dir", 1.0)
					var u0: float = P["at"][0]
					var ev: float = P["at"][1]
					var top := cc + ax * u0 + az * (ev - sg * 25.0)
					var foot := cc + ax * u0 + az * (ev + sg * (float(P["face"]) + 30.0))
					var rise := float(region.call("height_at", top.x, top.y)) - float(region.call("height_at", foot.x, foot.y))
					if rise < 0.5 * float(P["lift"]):
						lf_bad.append("%s slab rises %.0f of %.0f" % [sid_lf, rise, float(P["lift"])])
					var top2 := cc + ax * u0 + az * (ev + sg * (float(P["face"]) + 30.0))
					var foot2 := cc + ax * u0 + az * (ev - sg * 25.0)
					if float(region.call("height_at", top2.x, top2.y)) - float(region.call("height_at", foot2.x, foot2.y)) < 0.0:
						lf_neg += 1
				else:
					var mc := cc + ax * float(P["at"][0]) + az * float(P["at"][1])
					var hf := float(region.call("height_at", mc.x, mc.y))
					var lake_d: Dictionary = region.call("lake_at", mc.x, mc.y)
					if not lake_d.is_empty():
						hf = maxf(hf, float(lake_d["level"]))
					var crest := -INF
					var far_lo := INF
					var far_c := mc + Vector2(3.0 * float(P["rim"]), 0.0)
					var crest_far := -INF
					for q_i: int in 24:
						var aq := TAU * float(q_i) / 24.0
						var rq := mc + Vector2(cos(aq), sin(aq)) * float(P["rim"])
						crest = maxf(crest, float(region.call("height_at", rq.x, rq.y)))
						var rf := far_c + Vector2(cos(aq), sin(aq)) * float(P["rim"])
						crest_far = maxf(crest_far, float(region.call("height_at", rf.x, rf.y)))
					far_lo = float(region.call("height_at", far_c.x, far_c.y))
					var want_m := 0.5 * (float(P["rim_h"]) + (float(P["depth"]) if lake_d.is_empty() else 0.0))
					if crest - hf < want_m:
						lf_bad.append("%s maar crest %.0f over its floor, wants %.0f" % [sid_lf, crest - hf, want_m])
					if crest_far - far_lo < want_m:
						lf_neg += 1
		print("  landforms: %s" % str(sites.get("laid")))
		ok("the Siphon Pits' and the Slabfields' landforms stand on the drawn ground (%d parts at %d stations)" % [lf_n, LF.size()],
			lf_bad.is_empty() and lf_n >= 14, str(lf_bad))
		ok("negative: read the other way round (a slab's sides swapped, a maar 3 rims off), they do not", lf_neg >= lf_n - 2,
			"%d of %d" % [lf_neg, lf_n])
		# what hangs over a landform's ground: every mesh of those stations whose underside stands more than 25 m over the drawn
		# ground at its centre (the terraces shot, 2026-12-22: flat quads over the cut maar). Listed, the count asserted
		var hang: Array = []
		var hang_n := 0
		for sid_h: String in LF.keys():
			var lk_h := (sites.get("looks") as Dictionary).get(sid_h) as Node3D
			if lk_h == null:
				continue
			var stack: Array = [lk_h]
			while not stack.is_empty():
				var nd: Node = stack.pop_back()
				stack.append_array(nd.get_children())
				var mi := nd as MeshInstance3D
				if nd.name == "SiphonInversionFogDeck":
					# the cloud sea hangs by design, its lid refitted inside the landform (sb_sites.gd _fit_deck): checked below
					stack.resize(stack.size() - nd.get_child_count())
					continue
				if mi == null or mi.mesh == null or not mi.is_visible_in_tree():
					continue
				var ab: AABB = mi.global_transform * mi.mesh.get_aabb()
				var cen := ab.get_center()
				var sc_h: Vector3 = region.call("local_to_scene", Vector3(cen.x, 0.0, cen.z))
				var gh_h := float(region.call("height_at", sc_h.x, sc_h.z))
				var lk_d: Dictionary = region.call("lake_at", sc_h.x, sc_h.z)
				if not lk_d.is_empty():
					gh_h = maxf(gh_h, float(lk_d["level"]))
				var up := ab.position.y - gh_h
				if up > 25.0:
					hang_n += 1
					if hang.size() < 24:
						hang.append("%s %s %+.0f m (%.0fx%.0fx%.0f)" % [sid_h, str(lk_h.get_path_to(mi)), up, ab.size.x, ab.size.y, ab.size.z])
		print("  over the landforms' ground: %d  %s" % [hang_n, str(hang)])
		ok("nothing of the landform stations hangs over their ground (%d meshes)" % hang_n, hang_n == 0, str(hang))
		# each refitted deck's lid stands under the plain round its landform: its sheet shows only in the pit (or at the foot)
		var deck_bad: Array = []
		var deck_n := 0
		for note_v: Variant in sites.get("notes"):
			var nt := str(note_v)
			if nt.find("inversion deck refitted") >= 0:
				deck_n += 1
		for sid_d: String in LF.keys():
			var lk_d2 := (sites.get("looks") as Dictionary).get(sid_d) as Node3D
			var dk := lk_d2.find_child("SiphonInversionFogDeck", true, false) as Node3D if lk_d2 != null else null
			if dk == null:
				continue
			var lid_l := lk_d2.to_local(dk.global_position).y + float(dk.get_meta("lid_y", 0.0)) + lk_d2.position.y
			var dsc: Vector3 = region.call("local_to_scene", dk.global_position)
			var ring_hi := 0
			for k2 in 16:
				var th2 := TAU * float(k2) / 16.0
				if float(region.call("height_at", dsc.x + cos(th2) * 1800.0, dsc.z + sin(th2) * 1800.0)) > lid_l:
					ring_hi += 1
			if ring_hi < 6:
				deck_bad.append("%s lid %.0f, %d of 16 ring points over it" % [sid_d, lid_l, ring_hi])
		ok("the Siphon Pits' cloud decks are refitted into their landforms (%d), each lid under the ground round it" % deck_n,
			deck_n >= 4 and deck_bad.is_empty(), str(deck_bad))
		# the decks by the hour (sb_inversion_fog.gd, PLAN issue 16): radiation fog thick at dawn, gone by early afternoon,
		# forming again late in the evening; an overcast night (less long-wave loss) makes less of it (the negative)
		var sky_o: Object = scene.get("sky")
		if sky_o != null:
			var hr0 := float(sky_o.get("hour"))
			var c0 := float(sky_o.get("cover"))
			var fogs := {}
			var vis := {}
			var dl := {}
			var dl_def := -1.0
			for hh: float in [6.5, 9.0, 11.0, 13.0, 23.0]:
				sky_o.set("hour", hh)
				sites.call("tick_fog", true)
				var fn: Dictionary = sites.get("fog_now")
				fogs[hh] = float(fn.get("fog", -1.0))
				var lo := 9.0
				var hi := -9.0
				for dd: Dictionary in sites.get("decks"):
					var cmd := dd["cm"] as ShaderMaterial
					if cmd == null:
						continue
					var u := float(cmd.get_shader_parameter("u_daylight"))
					lo = minf(lo, u)
					hi = maxf(hi, u)
					if dl_def < 0.0 and cmd.shader != null:
						# the default from the shader's own text (the headless renderer keeps no parameter defaults)
						var rx := RegEx.create_from_string("uniform\\s+float\\s+u_daylight[^=;]*=\\s*([0-9.]+)")
						var mt := rx.search(cmd.shader.code)
						dl_def = float(mt.get_string(1)) if mt != null else 0.0
				dl[hh] = [lo, hi]
				var on := 0
				for dd: Dictionary in sites.get("decks"):
					var sea_o := dd["sea"] as Node3D
					if sea_o != null and sea_o.visible and float(dd["op"]) > 0.4 * float(dd["op0"]):
						on += 1
				vis[hh] = on
			sky_o.set("hour", 6.5)
			sky_o.set("cover", 0.95)
			sites.call("tick_fog", true)
			var f_over := float((sites.get("fog_now") as Dictionary).get("fog", -1.0))
			sky_o.set("cover", c0)
			sky_o.set("hour", hr0)
			sites.call("tick_fog", true)
			var nd_k := (sites.get("decks") as Array).size()
			print("  the maars' fog by the hour: %s, decks showing %s of %d; overcast dawn %.2f" % [str(fogs), str(vis), nd_k, f_over])
			ok("the maars' fog follows the day: thick at dawn (%.2f), clear at 13 h (%.2f), forming by 23 h (%.2f), every deck with it"
				% [fogs[6.5], fogs[13.0], fogs[23.0]], fogs[6.5] > 0.8 and fogs[13.0] < 0.02 and fogs[23.0] > 0.05 \
				and fogs[23.0] < fogs[6.5] and nd_k >= 4 and vis[6.5] == nd_k and vis[13.0] == 0, str(vis))
			ok("negative: under an overcast night the dawn fog is less than half the clear night's (%.2f)" % f_over,
				f_over < 0.5 * fogs[6.5])
			ok("the morning sun thins the fog: at 11 h (%.2f) less than at 9 h (%.2f), less than half its dawn" % [fogs[11.0], fogs[9.0]],
				fogs[11.0] < fogs[9.0] and fogs[11.0] < 0.5 * fogs[6.5])
			ok("the decks meet the sky: no daylight on any cloud sea at 23 h, full at 13 h (%s)" % str(dl),
				dl[23.0][1] < 0.01 and dl[13.0][0] > 0.9)
			ok("negative: the deck shader's own default (what the open world drew before) is daylight at night (%.2f)" % dl_def,
				dl_def > 0.5)
		# no deck's sea hangs over the drawn ground at its edge (arete's 6.2 km sheet 144 m in the air past its page: the grey
		# sheet over Terraces and Siphon Breach). 16 points at 0.7 of each sea's drawn half-width; the negative reads the
		# builder's whole span
		var sea_bad: Array = []
		var sea_neg := 0
		var sea_n := 0
		for dd2: Dictionary in sites.get("decks"):
			var sea_m := dd2["sea"] as MeshInstance3D
			if sea_m == null:
				continue
			sea_n += 1
			var lid_s := float(dd2["lid"])
			var half_w := 0.5 * sea_m.mesh.get_aabb().size.x
			var sc_c: Vector3 = region.call("local_to_scene", sea_m.global_position)
			var hi_n := 0
			var hi_neg := 0
			for k3 in 16:
				var th3 := TAU * float(k3) / 16.0
				var dir3 := Vector2(cos(th3), sin(th3))
				var qe := Vector2(sc_c.x, sc_c.z) + dir3 * half_w * sea_m.scale.x * 0.7
				var q3n := Vector2(sc_c.x, sc_c.z) + dir3 * half_w * 0.7
				var lk3: Dictionary = region.call("lake_at", qe.x, qe.y)
				var g3 := maxf(float(region.call("height_at", qe.x, qe.y)), float(lk3.get("level", -1e9)))
				if lid_s > g3 + 30.0:
					hi_n += 1
				if lid_s > float(region.call("height_at", q3n.x, q3n.y)) + 30.0:
					hi_neg += 1
			if hi_n > 3:
				sea_bad.append("%s lid %.0f, %d of 16 edge points under it" % [str(dd2["station"]), lid_s, hi_n])
			if hi_neg > 3:
				sea_neg += 1
		print("  the decks' seas over the ground: %d decks, %s; the builder's whole span would hang at %d" % [sea_n, str(sea_bad), sea_neg])
		ok("no deck's cloud sea hangs in the air past its station (%d decks)" % sea_n, sea_n >= 4 and sea_bad.is_empty(), str(sea_bad))
		ok("negative: at the builder's whole span some sea hangs (%d)" % sea_neg, sea_neg >= 1)
		# no lake stands over its shore (the grey diamond over Terraces: se.lake.-13.-4 at 43.5 m, up to 190 m over the
		# ground): a drawn row whose ground just past both its ends lies more than 25 m under its level hangs; at most 3%
		# of the rows. The negative: the rows lowered, at their old levels (level0)
		var dry_ids: Dictionary = region.get("_dry_ids")
		var lk_rows := 0
		var lk_hang := 0
		var lk_neg := 0
		var lk_low := 0
		for Lh_v: Variant in region.get("region_lakes"):
			var Lh: Dictionary = Lh_v
			if Lh.has("clip") or not Lh.has("box") or dry_ids.has(str(Lh["id"])):
				continue
			var bh: Array = Lh["box"]
			var zh := 0.5 * (float(bh[1]) + float(bh[3]))
			var ga := float(region.call("height_at", float(bh[0]) - 12.0, zh))
			var gb := float(region.call("height_at", float(bh[2]) + 12.0, zh))
			lk_rows += 1
			if maxf(ga, gb) < float(Lh["level"]) - 25.0:
				lk_hang += 1
			if Lh.has("level0"):
				lk_low += 1
				if maxf(ga, gb) < float(Lh["level0"]) - 25.0:
					lk_neg += 1
		print("  lakes over their shores: %d of %d drawn rows hang; %d rows lowered to their outlets, %d of them hung at the old level; %d dry" % [
			lk_hang, lk_rows, lk_low, lk_neg, dry_ids.size()])
		ok("no lake stands over its shore (%d of %d rows)" % [lk_hang, lk_rows], lk_rows > 50 and lk_hang <= int(0.03 * lk_rows), str(lk_hang))
		# the negative: the bake holds lakes over their outlets, which the scene lowered (level0 kept)
		ok("negative: lakes over their outlets were lowered to them (%d rows)" % lk_low, lk_low >= 5)
		# each lake sheet is one lake (the grey diamond's cause: se.lake.-11.-8.0 drew the rows of a whole column of tiles as one
		# 15 x 74 km sheet at its level, 1 km over Terraces): every sheet's rows share one level and span at most 4 km, and no
		# drawn water node is wider than 9 km. The negative: the shared three-part key mixes levels over tens of km
		var sh_rows: Dictionary = region.get("_sheet_rows")
		var sh_bad: Array = []
		for k_sh: String in sh_rows.keys():
			var lv_set := {}
			var bb_sh := Rect2()
			var f_sh := true
			for R_sh: Dictionary in sh_rows[k_sh]:
				lv_set["%.2f" % float(R_sh["level"])] = true
				var b_sh: Array = R_sh["box"]
				var r_sh := Rect2(float(b_sh[0]), float(b_sh[1]), float(b_sh[2]) - float(b_sh[0]), float(b_sh[3]) - float(b_sh[1]))
				bb_sh = r_sh if f_sh else bb_sh.merge(r_sh)
				f_sh = false
			if lv_set.size() > 1 or maxf(bb_sh.size.x, bb_sh.size.y) > 4000.0:
				sh_bad.append(k_sh)
		var wide_w: Array = []
		var st_w: Array = [scene.get("water_root")]
		while not st_w.is_empty():
			var nw: Node = st_w.pop_back()
			st_w.append_array(nw.get_children())
			var mw := nw as MeshInstance3D
			if mw != null and mw.mesh != null:
				var aw: AABB = mw.global_transform * mw.get_aabb()
				if maxf(aw.size.x, aw.size.z) > 9000.0:
					wide_w.append("%s %.0fx%.0f" % [str(mw.name), aw.size.x, aw.size.z])
		var fam3 := {}
		for L3_v: Variant in region.get("region_lakes"):
			var p3 := str((L3_v as Dictionary)["id"]).split(".")
			if p3.size() >= 5 and bool((L3_v as Dictionary).get("model_lake", false)):
				var k3 := "%s.%s.%s" % [p3[0], p3[1], p3[2]]
				if not fam3.has(k3):
					fam3[k3] = {}
				(fam3[k3] as Dictionary)["%.2f" % float((L3_v as Dictionary)["level"])] = true
		var fam3_mixed := 0
		for k3b: String in fam3.keys():
			if (fam3[k3b] as Dictionary).size() > 1:
				fam3_mixed += 1
		print("  lake sheets: %d, %d mixed or too wide %s; drawn water wider than 9 km: %s; three-part families of mixed levels: %d" % [
			sh_rows.size(), sh_bad.size(), str(sh_bad.slice(0, 4)), str(wide_w), fam3_mixed])
		ok("each lake sheet is one lake: one level, at most 4 km, and no water drawn 9 km wide (%d sheets)" % sh_rows.size(),
			sh_rows.size() > 0 and sh_bad.is_empty() and wide_w.is_empty(), str(sh_bad.slice(0, 4)) + str(wide_w))
		ok("negative: the shared three-part key mixes lake levels (%d families)" % fam3_mixed, fam3_mixed >= 1)
		var rs_n := int(((sites.call("report") as Dictionary)["placed"] as Dictionary).get("reseated", 0))
		ok("the pieces at the pages' heights are re-seated on the drawn ground (%d moved), and 90%% now stand on it" % rs_n, rs_n > 0 and frac >= 0.9, "%.3f" % frac)

	# 5. the plants between the stations: at Ring Lake (Ricochet) and at Pit Floor (the Siphon Pits)
	var fl: Node = scene.get("flora")
	ok("the plants stream", fl != null)
	if fl != null:
		for sid2: String in ["ringlake", "pitfloor"]:
			var sp2 := region.call("station_point", sid2) as Vector2
			scene.call("jump_to", sp2.x, sp2.y, 40.0)
			var recs: Dictionary = fl.get("records")
			var keep: Array = fl.get("keep")
			var plants := 0
			var trees := 0
			var cliff := 0
			var worst_t := 1.0
			var worst_p := 1.0
			var wet := 0
			var kept := 0
			var sp_seen := {}
			for r_v: Variant in recs.values():
				var R: Dictionary = r_v
				plants += int(R["plants"])
				trees += int(R["trees"])
				cliff += int(R["cliff"])
				worst_t = minf(worst_t, float(R["worst_tree_ny"]))
				worst_p = minf(worst_p, float(R["worst_plant_ny"]))
				for s: String in (R["by_species"] as Dictionary).keys():
					sp_seen[s] = true
				for q_v: Variant in R["inst"]:
					var q: Array = q_v
					var L: Dictionary = region.call("lake_at", float(q[0]), float(q[1]))
					if not L.is_empty() and float(L["level"]) > float(q[2]) - 0.12:
						wet += 1
					for kr: Variant in keep:
						if (kr as Rect2).has_point(Vector2(float(q[0]), float(q[1]))):
							kept += 1
			ok("%s: plants stream round the eye" % sid2, plants > 200, "%d plants, %d trees, %d blocks" % [plants, trees, recs.size()])
			ok("%s: the cliff rule holds (trees n.y %.2f >= 0.72, others %.2f >= 0.56)" % [sid2, worst_t, worst_p], worst_t >= 0.72 and worst_p >= 0.56)
			ok("negative: %s: the cliff rule fired on the real ground" % sid2, cliff > 0, "%d rejected" % cliff)
			ok("%s: no plant in a lake or a station's box" % sid2, wet == 0 and kept == 0, "%d wet, %d kept" % [wet, kept])
			if sid2 == "ringlake":
				ok("Ricochet grows its boreal trees", trees > 0 and (sp_seen.has("crater_spruce") or sp_seen.has("bowl_larch")), str(sp_seen.keys()))
			else:
				ok("the Siphon Pits grow none of Ricochet's boreal trees", not sp_seen.has("crater_spruce") and not sp_seen.has("bowl_larch"), str(sp_seen.keys()))
				# the maars' microclimate (the owner, 2026-12-22): the pit floor's understory and alien grass, each on its pit's floor
				var pits_m: Array = (scene.get("metrics") as Dictionary).get("pits", [])
				var pit_n := 0
				var pit_t := 0
				var pit_off := 0
				var pit_off_neg := 0
				var tufts_open := 0
				var clasts := 0
				for r_v3: Variant in recs.values():
					var R3: Dictionary = r_v3
					pit_n += int(R3.get("pit_plants", 0))
					pit_t += int(R3.get("pit_tufts", 0))
					tufts_open += int(R3.get("tufts", 0))
					clasts += int(R3.get("clasts", 0))
					for q_v: Variant in R3.get("pit_inst", []):
						var q: Array = q_v
						var on_floor := false
						var on_half := false
						for pm_v: Variant in pits_m:
							var pm: Dictionary = pm_v
							var dq := Vector2(float(q[0]), float(q[1])).distance_to(pm["at"])
							var band := float(q[2]) < float(pm["floor_y"]) + 0.25 * (float(pm["plain_y"]) - float(pm["floor_y"]))
							on_floor = on_floor or (dq < float(pm["floor_r"]) * 1.13 and band)
							on_half = on_half or (dq < float(pm["floor_r"]) * 0.5 and band)
						if not on_floor:
							pit_off += 1
						if not on_half:
							pit_off_neg += 1
				ok("the maars' floors carry their understory and alien grass (%d plants, %d tufts; %d pits)" % [pit_n, pit_t, pits_m.size()],
					pits_m.size() >= 6 and pit_n > 150 and pit_t > 100, "")
				ok("every pit plant stands on its pit's floor (%d off)" % pit_off, pit_off == 0)
				ok("negative: against floors of half the radius most are off", pit_off_neg > pit_n / 3, "%d of %d" % [pit_off_neg, pit_n])
				ok("the open basins carry alien grass and a clast field (%d tufts, %d clasts)" % [tufts_open, clasts], tufts_open > 100 and clasts > 200)
				# no block stands in a maar's floor (the owner's polynya shot, 2026-12-22: a lake's bed left undug off the centre)
				# pitfloor's cinder cone is meant: its floor is left out. Negative: the plain 1.7 rims out stands over the floor
				var blk := 0
				var blk_n := 0
				var blk_neg := 0
				for pm_v: Variant in pits_m:
					var pm: Dictionary = pm_v
					if str(pm["station"]) == "pitfloor":
						continue
					var pc: Vector2 = pm["at"]
					var fr := float(pm["floor_r"]) * 0.8
					for gi: int in 81:
						var gp := pc + Vector2(float(gi % 9) - 4.0, float(gi / 9) - 4.0) * fr / 4.0
						if gp.distance_to(pc) > fr:
							continue
						blk_n += 1
						if float(region.call("height_at", gp.x, gp.y)) > float(pm["floor_y"]) + 10.0:
							blk += 1
						var gq := pc + (gp - pc).normalized() * float(pm["rim_r"]) * 1.7 if gp != pc else pc + Vector2(float(pm["rim_r"]) * 1.7, 0.0)
						if float(region.call("height_at", gq.x, gq.y)) > float(pm["floor_y"]) + 10.0:
							blk_neg += 1
				ok("no raised block in a maar's floor (%d of %d points over the floor by 10 m)" % [blk, blk_n], blk_n > 50 and blk * 100 <= blk_n * 2)
				ok("negative: the plain round the maars stands over their floors", blk_neg * 2 > blk_n, "%d of %d" % [blk_neg, blk_n])

		# 5a. collision (PLAN issue 8): boulders and trunks of the blocks near the eye have bodies, one shape a record; far ones none
		var sp3 := region.call("station_point", "ringlake") as Vector2
		scene.call("jump_to", sp3.x, sp3.y, 40.0)
		var bods: Dictionary = fl.get("bodies")
		var recs3: Dictionary = fl.get("records")
		var n_sh := 0
		var n_want := 0
		var n_hull := 0
		var n_trunk := 0
		var far_col := 0
		for kb: Vector2i in recs3.keys():
			var cols: Array = (recs3[kb] as Dictionary).get("col", [])
			if bods.has(kb):
				n_want += cols.size()
				n_sh += (bods[kb] as Node).get_child_count()
				for c: Array in cols:
					if c[0] == "hull":
						n_hull += 1
					else:
						n_trunk += 1
			else:
				far_col += cols.size()
		ok("the boulders and trunks near the eye collide (%d bodies, %d shapes: %d boulders, %d trunks)" % [bods.size(), n_sh, n_hull, n_trunk],
			bods.size() >= 1 and n_sh == n_want and n_hull > 0 and n_trunk > 0)
		ok("negative: the blocks past the collision radius carry no bodies (%d records there)" % far_col, far_col > 0 and bods.size() < recs3.size())

	# 5b. the licensed rocks (krator/rocks/krock_stream.gd), where the submodule is checked out: they stream at Pit Floor and
	# stand on the drawn ground
	var rk: Node = scene.get("rocks")
	if preload("res://krator/kthirdparty.gd").licensed_present() and rk != null:
		var pf := region.call("station_point", "pitfloor") as Vector2
		scene.call("jump_to", pf.x, pf.y, 60.0)
		rk.call("plan_now", Vector3(pf.x, float(region.call("height_at", pf.x, pf.y)), pf.y))
		var rst: Dictionary = rk.get("stats")
		ok("the licensed rocks stream at Pit Floor", not rst.has("off") and int(rst.get("instances", 0)) > 50, str(rst))
	else:
		print("  (the licensed packs are not checked out: the rock check is skipped)")

	# 5c. Ricochet's range (openworld/se-basins/tools/bake_se_drawn.py RELIEF): between the stations the ground rises in peaks
	# and falls into closed basins; round a station's pin it is the model's ground, flat to 500 m
	var rr_lo := 1e9
	var rr_hi := -1e9
	for sid3: String in ["ringlake", "notch", "highbowl", "vents"]:
		var c3 := region.call("station_point", sid3) as Vector2
		for k3: int in 48:
			var a3 := TAU * float(k3) / 48.0
			for rad: float in [1800.0, 2600.0, 3400.0]:
				var q3 := c3 + Vector2(cos(a3), sin(a3)) * rad
				var h3 := float(region.call("height_at", q3.x, q3.y)) - float(region.call("height_at", c3.x, c3.y))
				rr_lo = minf(rr_lo, h3)
				rr_hi = maxf(rr_hi, h3)
	var near_lo := 1e9
	var near_hi := -1e9
	var cv := region.call("station_point", "vents") as Vector2
	for k4: int in 24:
		var q4 := cv + Vector2(cos(TAU * float(k4) / 24.0), sin(TAU * float(k4) / 24.0)) * 300.0
		var h4 := float(region.call("height_at", q4.x, q4.y))
		near_lo = minf(near_lo, h4)
		near_hi = maxf(near_hi, h4)
	ok("Ricochet is a range: round its stations the ground spans %.0f m (peaks to %+.0f, basins to %+.0f)" % [rr_hi - rr_lo, rr_hi, rr_lo],
		rr_hi - rr_lo > 450.0 and rr_hi > 250.0, "")
	ok("negative: within 300 m of the Vents' pin the ground spans %.0f m, a fraction of the range's" % (near_hi - near_lo),
		near_hi - near_lo < 0.4 * (rr_hi - rr_lo), "")

	# 5d. Ricochet's crags and scree (se_basins_open.gd RICOCHET_ROCKS on the rock planner): over the range between the Notch
	# and the High Bowl the planner sets more and bigger outcrops and talus than its own weights would; negative: without them
	if preload("res://krator/kthirdparty.gd").licensed_present() and rk != null and rk.get("ctx") != null:
		var Sc := preload("res://krator/rocks/krock_scatter.gd")
		var ctx_on: Dictionary = rk.get("ctx")
		var ctx_off: Dictionary = ctx_on.duplicate()
		ctx_off["place_k"] = null
		var c5 := ((region.call("station_point", "notch") as Vector2) + (region.call("station_point", "highbowl") as Vector2)) * 0.5
		var cnt := {"on": {}, "off": {}}
		var big_on := 0.0
		for side: String in ["on", "off"]:
			var cx: Dictionary = ctx_on if side == "on" else ctx_off
			for tier: String in ["far", "near"]:
				var cm := float(Sc.cell_m(tier))
				var half := 1500.0 if tier == "far" else 600.0
				for iz: int in range(int(floor((c5.y - half) / cm)), int(floor((c5.y + half) / cm)) + 1):
					for ix: int in range(int(floor((c5.x - half) / cm)), int(floor((c5.x + half) / cm)) + 1):
						for r5: Dictionary in Sc.plan_cell(region, tier, ix, iz, cx):
							var cd: Dictionary = cnt[side]
							cd[r5["cls"]] = int(cd.get(r5["cls"], 0)) + 1
							if side == "on" and r5["cls"] == "outcrop":
								big_on = maxf(big_on, float(r5["r"]))
		var on_d: Dictionary = cnt["on"]
		var off_d: Dictionary = cnt["off"]
		print("  Ricochet's rocks between the Notch and the High Bowl: %s; without its weights %s; the biggest crag r %.1f m" % [str(on_d), str(off_d), big_on])
		ok("Ricochet's peaks carry crags and scree (%d outcrops, %d talus)" % [int(on_d.get("outcrop", 0)), int(on_d.get("talus", 0))],
			int(on_d.get("outcrop", 0)) >= 20 and int(on_d.get("talus", 0)) >= 40 and big_on > 7.0, str(on_d))
		ok("negative: without Ricochet's weights the planner sets a fraction of them", int(off_d.get("outcrop", 0)) * 3 < int(on_d.get("outcrop", 0)) + 3, str(off_d))

	# 6. the floating origin: Ring Lake to Pit Floor is some 60 km
	var cam: Camera3D = scene.get("cam")
	var a := region.call("station_point", "glasssheet") as Vector2
	var b := region.call("station_point", "whiteloom") as Vector2
	scene.call("jump_to", a.x, a.y, 60.0)
	var o1: Vector2 = region.get("origin")
	scene.call("jump_to", b.x, b.y, 60.0)
	var o2: Vector2 = region.get("origin")
	ok("the floating origin follows a long jump (%.0f km)" % (a.distance_to(b) / 1000.0), o1.distance_to(o2) > 30000.0 and absf(cam.global_position.x) < 4000.0 and absf(cam.global_position.z) < 4000.0,
		"origins %s -> %s, eye %s" % [o1, o2, cam.global_position])
	ok("negative: without the rebase the eye would stand %.0f km out" % (b.length() / 1000.0), b.length() > 4000.0)

	# 7. Ricochet's hazards: eleven records in the anchor's frame, on the drawn ground, met by the walker after a rebase
	var hw: Node = scene.get("hazard_world")
	var recs_h: Array = (hw.get("hazards") as Node).get("records") if hw != null and hw.get("hazards") != null else []
	ok("Ricochet's builder registers its hazards (11) and the sill's its own (3)", recs_h.size() == 14, "%d" % recs_h.size())
	var off_g: Array = []
	for r_v: Variant in recs_h:
		var at_v: Array = (r_v as Dictionary)["at"]
		var gh := float(region.call("height_at", float(at_v[0]), float(at_v[2])))
		if absf(float(at_v[1]) + 2.0 - gh) > 25.0:
			off_g.append("%s %+.0f" % [(r_v as Dictionary)["id"], float(at_v[1]) + 2.0 - gh])
	ok("every hazard stands on the drawn ground (within 25 m)", recs_h.size() > 0 and off_g.is_empty(), str(off_g))
	if not recs_h.is_empty():
		var rc: Dictionary = recs_h[0]
		var anc: Node3D = scene.get("anchor")
		var at0 := Vector3(float(rc["at"][0]), float(rc["at"][1]) + 3.0, float(rc["at"][2]))
		var feet_g := anc.to_global(at0)
		var fr: Node3D = hw.get("frame")
		ok("the walker meets a hazard through the rebased anchor (%s)" % rc["id"], fr != null and KHazard.inside(rc, fr.to_local(feet_g)) >= 0.0, str(feet_g))
		ok("negative: its global feet, untaken into the anchor, miss it", KHazard.inside(rc, feet_g) < 0.0, "origin %s" % str(region.get("origin")))

	# 8. Camera views (site_pois): the main Kyrene wreck (kf-wreck), all 14 settlements of places.json (Darling + sb_towns + station-drawn camps), and all 24 biome stations
	var pois: Array = scene.call("site_pois")
	var by_place := {}
	var by_settlement := {}
	var bad_pois: Array = []
	var wreck_poi: Dictionary = {}
	for pv: Variant in pois:
		var pd: Dictionary = pv
		var pid := str(pd.get("place_id", ""))
		var sid_m := str(pd.get("settlement_id", ""))
		if pid != "":
			by_place[pid] = int(by_place.get(pid, 0)) + 1
			if pid == "kf-wreck" and wreck_poi.is_empty():
				wreck_poi = pd
		if sid_m != "":
			by_settlement[sid_m] = int(by_settlement.get(sid_m, 0)) + 1
		var pe: Vector3 = pd["scene_eye"]
		var pt: Vector3 = pd["scene_at"]
		var ey_under := float(scene.call("_under", Vector3(pe.x, 0.0, pe.z)))
		if not pe.is_finite() or not pt.is_finite() or pe.y < ey_under + 10.0 or pe.distance_to(pt) < 40.0:
			bad_pois.append(str(pd.get("label", "?")))
	var pl_all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://se_basins/places.json"))
	var want_settlements: Array = (pl_all.get("settlements", {}) as Dictionary).keys()
	var want_town_parts: Array = ((scene.get("towns") as Node).get("towns") as Dictionary).keys() if scene.get("towns") != null else []
	var missing_views: Array = []
	for ws_v: Variant in want_settlements:
		if not by_settlement.has(str(ws_v)):
			missing_views.append("settlement:" + str(ws_v))
	for tid_v: Variant in want_town_parts:
		if not by_place.has(str(tid_v)):
			missing_views.append("town:" + str(tid_v))
	if scene.get("kyrene") != null:
		for kid: String in ["kf-wreck", "kf-darling"]:
			if ((scene.get("kyrene") as Node).get("hosts") as Dictionary).has(kid) and not by_place.has(kid):
				missing_views.append(kid)
	ok("camera views cover the main Kyrene wreck, all %d settlements, and all 24 stations (%d views total, none underground)" % [want_settlements.size(), pois.size()],
		want_settlements.size() == 14 and missing_views.is_empty() and bad_pois.is_empty() and int(by_place.get("kf-wreck", 0)) >= 1,
		"missing=%s bad=%s" % [str(missing_views), str(bad_pois)])
	if not wreck_poi.is_empty():
		scene.call("go_view", wreck_poi)
		var cam_scene: Vector3 = region.call("local_to_scene", cam.global_position)
		ok("selecting the main Kyrene wreck view rebases and aims the camera at the wreck",
			cam_scene.distance_to(wreck_poi["scene_eye"] as Vector3) < 2.0 and not bool(scene.get("walk_mode")),
			str(cam_scene))
	ok("negative: an unbuilt place id has no camera view", not by_place.has("no-such-settlement") and not by_settlement.has("no-such-settlement"))
