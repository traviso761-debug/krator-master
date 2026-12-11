extends SceneTree
## Headless lot & way height resolver for `tools/bake_town_lods.py`:
## Boots `xanadu_open.tscn` with `--drawn --no-life` (all `town_cuts` and 6 settlement mounts initialized),
## evaluates every settlement's exact local-frame `lots` and `ways` heights using the settlement's own builder,
## and writes the JSON specification consumed by `tools/bake_town_lods.py`.

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const XaCavesOfIceTown := preload("res://xanadu/xa_caves_of_ice_town.gd")
const XaPherTown := preload("res://xanadu/xa_pher_town.gd")
const XaThalabaTown := preload("res://xanadu/xa_thalaba_town.gd")
const XaSouthSitesTown := preload("res://xanadu/xa_south_sites_town.gd")


func _pack_lots(lots: Array, h_fn: Callable) -> Array:
	var out: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("walk_through", false)):
			continue
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var ly := float(L.get("y", 0.0))
		var lbase := float(L.get("base", ly))
		if h_fn.is_valid():
			lbase = minf(lbase, float(h_fn.call(lx, lz)))
		out.append({
			"kit": str(L.get("kit", "xanadu")),
			"key": str(L.get("key", "")),
			"v": int(L.get("v", 0)),
			"x": snappedf(lx, 0.01),
			"y": snappedf(ly, 0.01),
			"z": snappedf(lz, 0.01),
			"base": snappedf(lbase, 0.01),
			"ry": snappedf(float(L.get("ry", 0.0)), 0.001),
			"w": snappedf(float(L.get("w", 8.0)), 0.01),
			"d": snappedf(float(L.get("d", 8.0)), 0.01),
			"h": snappedf(float(L.get("h", 6.0)), 0.01),
			"mural": str(L.get("mural", "")),
		})
	return out


func _pack_ways(ways: Array, h_fn: Callable) -> Array:
	var out: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var ww := float(w.get("w", 4.5))
		if ww < 3.0:
			continue
		var pts3: Array = []
		for p_v: Variant in (w.get("pts", []) as Array):
			var p: Array = p_v
			var px := float(p[0])
			var pz := float(p[1])
			var py := float(h_fn.call(px, pz)) if h_fn.is_valid() else -515.0
			pts3.append([snappedf(px, 0.05), snappedf(py, 0.05), snappedf(pz, 0.05)])
		if pts3.size() >= 2:
			out.append({"w": snappedf(ww, 0.05), "pts": pts3})
	return out


func _initialize() -> void:
	var out_path := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.substr(6)
	if out_path == "":
		out_path = ProjectSettings.globalize_path("res://../godot/data/xanadu-lods/_resolved_lots.json")
	var scene := (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	scene.set("drawn", true)
	root.add_child(scene)
	await process_frame

	var settlements: Array = []

	# 1. All 20 Lake Towns
	var lt: RefCounted = scene.get("lake_towns")
	if lt != null:
		for T_v: Variant in (lt.get("towns") as Array):
			var T: Dictionary = T_v
			var t_d: Dictionary = T["town"]
			var h_fn: Callable = lt.call("_height_fn", T)
			var lots := XsLakeTownBuild.page_lots(t_d)
			settlements.append({
				"slug": "lake_" + str(T["key"]).replace("-", "_"),
				"kind": "lake",
				"key": str(T["key"]),
				"name": str(T.get("name", T["key"])),
				"mount_r": float(T.get("mount_r", 3500.0)),
				"drop_r": float(T.get("drop_r", 6000.0)),
				"lots": _pack_lots(lots, h_fn),
				"ways": _pack_ways(t_d.get("ways", []) as Array, h_fn),
			})

	# 2. Erehwon City
	var em: RefCounted = scene.get("erehwon_mount")
	if em != null:
		var et := XaErehwonCityTown.new()
		et.load_data()
		var sp := et.split_lots()
		var elots: Array = (sp["buildings"] as Array).duplicate()
		elots.append_array(sp["gardens"] as Array)
		elots.append_array(et.boat_lots())
		var eh_fn := func(x: float, z: float) -> float: return float(em.call("height_in_town_frame", x, z))
		settlements.append({
			"slug": "erehwon_city",
			"kind": "erehwon",
			"key": "erehwon_city",
			"name": "Erehwon City",
			"mount_r": float(em.get("mount_r")),
			"drop_r": float(em.get("drop_r")),
			"lots": _pack_lots(elots, eh_fn),
			"ways": _pack_ways((em.get("laid") as Dictionary).get("ways", []) as Array, eh_fn),
		})

	# 3. Caves of Ice
	var cm: RefCounted = scene.get("caves_of_ice_mount")
	if cm != null:
		var ct := XaCavesOfIceTown.new()
		ct.load_data()
		var ch_fn := func(x: float, z: float) -> float: return float(cm.call("height_in_town_frame", x, z))
		var clots := ct.resolved_lots(ch_fn)
		settlements.append({
			"slug": "caves_of_ice",
			"kind": "caves_of_ice",
			"key": "caves_of_ice",
			"name": "Caves of Ice",
			"mount_r": float(cm.get("mount_r")),
			"drop_r": float(cm.get("drop_r")),
			"lots": _pack_lots(clots, ch_fn),
			"ways": _pack_ways((cm.get("laid") as Dictionary).get("ways", []) as Array, ch_fn),
		})

	# 4. Pher
	var pm: RefCounted = scene.get("pher_mount")
	if pm != null:
		var pt := XaPherTown.new()
		pt.load_data()
		var ph_fn := func(x: float, z: float) -> float: return float(pm.call("height_in_town_frame", x, z))
		var plots := pt.all_proto_lots()
		settlements.append({
			"slug": "pher",
			"kind": "pher",
			"key": "pher",
			"name": "Pher",
			"mount_r": float(pm.get("mount_r")),
			"drop_r": float(pm.get("drop_r")),
			"lots": _pack_lots(plots, ph_fn),
			"ways": _pack_ways((pm.get("laid") as Dictionary).get("ways", []) as Array, ph_fn),
		})

	# 5. Thalaba
	var tm: RefCounted = scene.get("thalaba_mount")
	if tm != null:
		var tt := XaThalabaTown.new()
		tt.load_data()
		var th_fn := func(x: float, z: float) -> float: return float(tm.call("height_in_town_frame", x, z))
		var tlots := tt.page_lots()
		settlements.append({
			"slug": "thalaba",
			"kind": "thalaba",
			"key": "thalaba",
			"name": "Thalaba",
			"mount_r": float(tm.get("mount_r")),
			"drop_r": float(tm.get("drop_r")),
			"lots": _pack_lots(tlots, th_fn),
			"ways": _pack_ways((tm.get("laid") as Dictionary).get("ways", []) as Array, th_fn),
		})

	# 6. All 8 South-Shore & Island Sites
	var sm: RefCounted = scene.get("south_sites_mount")
	if sm != null:
		for S_v: Variant in (sm.get("sites") as Array):
			var S: Dictionary = S_v
			var skey := str(S["key"])
			var st := XaSouthSitesTown.new()
			st.load_site(skey)
			var sh_fn: Callable = sm.call("_height_fn", S)
			var sr := st.split_and_resolve_lots(sh_fn)
			var slots: Array = (sr["buildings"] as Array).duplicate()
			# garden tiles keep their raw (relative / missing) y in split_and_resolve_lots: seat them exactly as
			# XaSouthSitesTown's garden pass does, else a y=0 garden bakes a 515 m plinth skirt (the Bay Isle "tower")
			for G_v: Variant in (sr["gardens"] as Array):
				var GL: Dictionary = (G_v as Dictionary).duplicate()
				var gx := float(GL["x"])
				var gz := float(GL["z"])
				var g_hi := float(sh_fn.call(gx, gz))
				var g_lo := g_hi
				for ox: float in [-3.6, 3.6]:
					for oz: float in [-3.6, 3.6]:
						var gh := float(sh_fn.call(gx + ox, gz + oz))
						g_hi = maxf(g_hi, gh)
						g_lo = minf(g_lo, gh)
				if not (str(GL.get("y_mode", "live")) == "abs" and GL.has("y")):
					GL["y"] = lerpf(g_lo, g_hi, 0.65) + 0.08
				GL["base"] = minf(g_lo, float(GL["y"]))
				slots.append(GL)
			slots.append_array(st.boat_lots(sh_fn))
			settlements.append({
				"slug": "south_" + skey,
				"kind": "south",
				"key": skey,
				"name": str(S.get("name", skey)),
				"mount_r": float(S.get("mount_r", 4500.0)),
				"drop_r": float(S.get("drop_r", 7800.0)),
				"lots": _pack_lots(slots, sh_fn),
				"ways": _pack_ways((S["laid"] as Dictionary).get("ways", []) as Array, sh_fn),
			})

	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"settlements": settlements}))
	f.close()
	print("xs_dump_lod_lots: wrote %d settlements to %s" % [settlements.size(), out_path])
	quit(0)
