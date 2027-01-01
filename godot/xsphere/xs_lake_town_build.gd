extends RefCounted
## A lake town's buildings, colliders, plinths and ways built into a node, on any thread: the one builder the lake towns' scene
## (godot/xanadu_lake_town.gd) and the open world's mount (xsphere/xs_lake_towns_mount.gd) both run (godot/CLAUDE.md rule 8: a
## biome in the open world runs its own builders). Everything is in the town's frame, towns.json's (the page's turned a
## half-turn, heights the page's over the lake's level); the ground is a Callable on that frame: the scene's own grid, or the
## open world's ground carried into the town's frame.

const KWorkers := preload("res://krator/kworkers.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaGovernorCourt := preload("res://xanadu/xa_governor_court.gd")
const EsTown := preload("res://esper/es_town.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")

const LAKE_LVL := -520.0
const KIT_DIR := "res://data/erewhon/kits"
const LAKE_KIT_DIR := "res://data/xanadu-lake/kits"
const GLOBAL_KIT_DIR := "res://data/kits"
const LIGHTWALL_KIT_DIR := "res://data/lightwall/kits"


## the lake towns' own pack (the fixed pieces they use, the modular menu with its option entries, the Orders' temples:
## tools/kit_pack.py --export-glb ... --out godot/data/xanadu-lake/kits, git-ignored) when it is there, else Erewhon's
static func kit_dir() -> String:
	return LAKE_KIT_DIR if FileAccess.file_exists(LAKE_KIT_DIR + "/xanadu.glb.json") else KIT_DIR


## the page's lots (export_godot_lake_towns.js), their floors and bases from over the lake to the frame's heights
static func page_lots(town: Dictionary) -> Array:
	var out: Array = []
	for L_v: Variant in (town.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = LAKE_LVL + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = LAKE_LVL + float(L["base"])
		out.append(L)
	return out


## THE SHARED CITY (perf pass 2026-12-11): every settlement mount in the open world (the 20 lake towns, the south sites,
## Erehwon City, Pher, Thalaba, the Caves of Ice) used to build its own KratorMultikitCity, so each parsed the same kit packs
## (xanadu.glb alone is ~950 MB) into its own copies: up to six of them in RAM and VRAM, 7+ GB on a 16 GB machine, and the
## OS paging the game to 2 fps standing in Erehwon. Registered once with the union of every mount's lots, new_city() hands
## the one city to every caller, so each pack is parsed and prepared once. The mounts' builds are serialized (xanadu_open.gd
## runs one mount task at a time), so the city is never used by two threads at once.
static var _shared_city: KratorMultikitCity = null
static var _shared_dir := ""


static func _proto_key(L: Dictionary) -> String:
	return "%s:%s#%d" % [str(L.get("kit", "xanadu")), str(L.get("key", "")), int(L.get("v", 0))]


## register the province-wide city (not loaded yet: its packs parse on the first mount's worker). `lots` the union of every
## mount's lots (only kit, key and v are read)
static func set_shared_city(kdir: String, lots: Array) -> KratorMultikitCity:
	var city := KratorMultikitCity.new(kdir, "xanadu")
	city.extra_kit_dirs = [GLOBAL_KIT_DIR, LIGHTWALL_KIT_DIR]
	city.keep_arrays = false   # the open world never slices a lot under construction: its surfaces live on the GPU only
	city.lazy_lighting = true  # each building's fixture lights made only as the eye comes near (KitLighting lazy rig)
	city.light_full_m = 80.0
	city.light_fade_m = 110.0
	city.lazy_doors = true     # door leaves and colliders only within 60 m (KratorKitDoors.stream)
	city.chunk_m = 96.0        # building MultiMeshes in 96 m cells: frustum, distance and shadow culling per cell
	city.small_vis_m = 0.0     # no visibility range on building chunks: Godot checks every ranged instance every frame
	# past 150 m from the eye a chunk casts its sun shadow by one box a building (THE SHADOW STAND-INS, multikit_city.gd);
	# --no-shadow-stand-ins: every surface casts (A/B)
	city.shadow_near_m = 0.0 if OS.get_cmdline_user_args().has("--no-shadow-stand-ins") else 150.0
	city.shadow_min_h = 1.0    # surfaces under 1 m (paving, beds, rills, steps) cast no sun shadow (multikit_city.gd)
	city.mesh_lods = true      # meshoptimizer LODs a surface: far chunks draw a third of the triangles or less
	for L_v: Variant in lots:
		if L_v is Dictionary and str((L_v as Dictionary).get("key", "")) != "":
			city.only_protos[_proto_key(L_v)] = true
	_shared_city = city
	_shared_dir = kdir
	KratorMultikitCity._ensure_keep_ext()   # the parse preflight registered on the main thread, before any worker parses
	return city


static func shared_city() -> KratorMultikitCity:
	return _shared_city


## THE PREWARM (2026-12-21: "greater xanadu buildings take a remarkably long time to fully load"): the shared city's packs
## were parsed by the first mount's warm, which the open world's chain started only after the world's load (~3 min of it
## the ground's first settle), then ran alone: Erehwon City, at the start, waited 83-185 s for it. prewarm_shared_city()
## parses them on a worker from the moment the city is registered, under the rest of the load. Set and cleared on the main
## thread only: the chain starts no mount while prewarm_busy(), and new_city() on the main thread (a shot's mount_now, the
## mount-all queue) waits for it, so the city is still never used by two threads at once
static var _prewarm_task := -1
static var _prewarm_t0 := 0
static var prewarm_stats := {}


static func prewarm_shared_city() -> int:
	if _shared_city == null or _prewarm_task >= 0:
		return 0
	var kits := {}
	for pk: String in _shared_city.only_protos.keys():
		kits[pk.get_slice(":", 0)] = true
	var order: Array = kits.keys()
	order.sort()
	_prewarm_t0 = Time.get_ticks_msec()
	prewarm_stats = {"kits": order.size()}
	_prewarm_task = KWorkers.track(WorkerThreadPool.add_task(_prewarm_worker.bind(_shared_city, order), false, "shared city prewarm"), "shared city prewarm")
	return order.size()


static func _prewarm_worker(city: KratorMultikitCity, kits: Array) -> void:
	for k_v: Variant in kits:
		if KWorkers.cancelled():
			break
		city.ensure_kit(str(k_v))


## the prewarm still parsing (main thread; false once it is done or when there is none)
static func prewarm_busy() -> bool:
	if _prewarm_task < 0:
		return false
	if not WorkerThreadPool.is_task_completed(_prewarm_task):
		return true
	prewarm_wait()
	return false


## wait for the prewarm, on the main thread (a worker never waits: the chain holds its mounts back while it runs)
static func prewarm_wait() -> void:
	if _prewarm_task < 0 or OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	KWorkers.join(_prewarm_task)
	_prewarm_task = -1
	prewarm_stats["ms"] = Time.get_ticks_msec() - _prewarm_t0


static func clear_shared_city() -> void:
	prewarm_wait()
	_shared_city = null
	_shared_dir = ""


## a city holding the protos of every lot given (one for many towns: the lake pack is 0.5 GB, parsed once)
static func new_city(kdir: String, lots: Array) -> KratorMultikitCity:
	if _shared_city != null and _shared_dir == kdir:
		prewarm_wait()
		var kits_s := {}
		var late := 0
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			var pk := _proto_key(L)
			var kid := str(L.get("kit", "xanadu"))
			if not _shared_city.only_protos.has(pk):
				_shared_city.only_protos[pk] = true
				if _shared_city.loaded_kits.has(kid):
					late += 1
			kits_s[kid] = true
		if late > 0:
			push_warning("xs_lake_town_build: %d protos asked of the shared city after their pack loaded (drawn as variant 0 or massing)" % late)
		for k_v: Variant in kits_s.keys():
			if KWorkers.cancelled():
				break
			_shared_city.ensure_kit(str(k_v))
		return _shared_city
	var city := KratorMultikitCity.new(kdir, "xanadu")
	city.extra_kit_dirs = [GLOBAL_KIT_DIR, LIGHTWALL_KIT_DIR]
	var kits := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		city.only_protos["%s:%s#%d" % [str(L["kit"]), str(L["key"]), int(L["v"])]] = true
		kits[str(L["kit"])] = true
	for k_v: Variant in kits.keys():
		city.ensure_kit(str(k_v))
	return city


## the buildings (the city's plan), a box collider each, and the plinths down to `height` (the frame's ground): the stats
static func build_buildings(parent: Node3D, lots: Array, city: KratorMultikitCity, height: Callable, ways: Array = [], p_chunk_m: float = -1.0) -> Dictionary:
	var st := {}
	var tb := Time.get_ticks_msec()
	# the quays to their berths on this ground, before anything is drawn or laid round them (a variant the pack lacks is drawn as
	# the first: its colliders and landing are the first's too)
	for L_v: Variant in lots:
		var Lq: Dictionary = L_v
		if XaShore.is_quay(Lq) and not city.protos.has(_proto_key(Lq)):
			Lq["v"] = 0
	st["quay_slides"] = XaShore.seat_quays(lots, height)
	var plan_d := {"lots": lots}
	if p_chunk_m >= 0.0:
		plan_d["chunk_m"] = p_chunk_m
	var city_root := city.build_plan(plan_d, {})
	city_root.name = "Buildings"
	parent.add_child(city_root)
	var rep: Dictionary = city_root.get_meta("report", {})
	st["lots_placed"] = int(rep.get("standing_lots", 0))
	st["massing_lots"] = int(rep.get("massing_lots", 0))
	st["kit_lots"] = int(st["lots_placed"]) - int(st["massing_lots"])
	var ms := {"plan": Time.get_ticks_msec() - tb}
	tb = Time.get_ticks_msec()
	# volumetric BoxShape3D colliders per building (XaShapeBody: the hollow rooms' thousands of walls go straight onto the
	# physics server as the town enters the tree, not as CollisionShape3D nodes)
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "TownColliders"
	parent.add_child(body)
	var nb := 0
	var nb_at := 0
	var solid := 0                # lots holding at least one shape (a hollow room's walls, a bridge's deck, a garden's court, a box)
	for L_v: Variant in lots:
		if nb > nb_at:
			solid += 1
		nb_at = nb
		var L: Dictionary = L_v
		var y0 := float(L.get("base", L["y"]))
		var y1 := float(L["y"]) + float(L["h"])
		var basis := Basis(Vector3.UP, float(L["ry"]))
		var pos0 := Vector3(float(L["x"]), 0.0, float(L["z"]))
		if bool(L.get("bridge", false)):
			var widths := [6.0, 10.0, 13.0]
			var bw := float(widths[clampi(int(L.get("v", 1)), 0, 2)])
			var bd := float(L["d"])
			var deck_cs := CollisionShape3D.new()
			var deck_bs := BoxShape3D.new()
			deck_bs.size = Vector3(bw, 0.85, bd)
			deck_cs.shape = deck_bs
			deck_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, float(L["y"]) - 0.425, 0.0))
			body.add_child(deck_cs)
			var ramp_len := 3.2
			var ramp_th := 0.60
			var ramp_ang := deg_to_rad(20.0)
			for s_end: float in [-1.0, 1.0]:
				var rb := Basis(Vector3.RIGHT, s_end * ramp_ang)
				var r_local := Vector3(0.0, float(L["y"]), s_end * (bd * 0.5 - 0.15)) + rb * Vector3(0.0, -ramp_th * 0.5, s_end * ramp_len * 0.5)
				var rp_cs := CollisionShape3D.new()
				var rp_bs := BoxShape3D.new()
				rp_bs.size = Vector3(bw, ramp_th, ramp_len)
				rp_cs.shape = rp_bs
				rp_cs.transform = Transform3D(basis * rb, pos0 + basis * r_local)
				body.add_child(rp_cs)
			for s_rail: float in [-1.0, 1.0]:
				var r_cs := CollisionShape3D.new()
				var r_bs := BoxShape3D.new()
				r_bs.size = Vector3(0.55, 1.15, bd)
				r_cs.shape = r_bs
				r_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_rail * (bw * 0.5 - 0.25), float(L["y"]) + 0.575, 0.0))
				body.add_child(r_cs)
			nb += 1
			continue
		if bool(L.get("gate", false)):
			# Flanking gatehouse tower colliders + overhead lintel; central portal stays open down to the road/terrain surface
			var gw := float(L["w"])
			var gd := float(L["d"])
			var gh := maxf(1.0, y1 - y0)
			var open_w := clampf(gw * 0.36, 4.4, 8.8)
			var portal_h := clampf(gh * 0.48, 5.6, 8.4)
			var tw_w := maxf(1.2, (gw - open_w) * 0.5)
			var tw_x := open_w * 0.5 + tw_w * 0.5
			for s_tw: float in [-1.0, 1.0]:
				var tw_cs := CollisionShape3D.new()
				var tw_bs := BoxShape3D.new()
				tw_bs.size = Vector3(tw_w, gh, gd * 0.92)
				tw_cs.shape = tw_bs
				tw_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_tw * tw_x, y0 + gh * 0.5, 0.0))
				body.add_child(tw_cs)
				nb += 1
			var lh := maxf(1.0, gh - portal_h)
			var ln_cs := CollisionShape3D.new()
			var ln_bs := BoxShape3D.new()
			ln_bs.size = Vector3(open_w + 0.4, lh, gd * 0.90)
			ln_cs.shape = ln_bs
			ln_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, y0 + portal_h + lh * 0.5, 0.0))
			body.add_child(ln_cs)
			nb += 1
			continue
		if bool(L.get("hollow_cave", false)):
			# Walkable cavern floor + U-shaped side & rear rock-wall colliders leaving +z cavern mouth open
			var fl_cs := CollisionShape3D.new()
			var fl_bs := BoxShape3D.new()
			fl_bs.size = Vector3(16.0, 0.44, 24.0)
			fl_cs.shape = fl_bs
			fl_cs.transform = Transform3D(basis, pos0 + basis * Vector3(0.0, y0 - 0.18, 2.0))
			body.add_child(fl_cs)
			nb += 1
			for wall_spec: Array in [
				[Vector3(-9.5, y0 + 5.0, 0.0), Vector3(3.0, 10.0, 22.0)],
				[Vector3(9.5, y0 + 5.0, 0.0), Vector3(3.0, 10.0, 22.0)],
				[Vector3(0.0, y0 + 5.0, -10.5), Vector3(18.0, 10.0, 3.0)],
			]:
				var w_cs := CollisionShape3D.new()
				var w_bs := BoxShape3D.new()
				w_bs.size = wall_spec[1] as Vector3
				w_cs.shape = w_bs
				w_cs.transform = Transform3D(basis, pos0 + basis * (wall_spec[0] as Vector3))
				body.add_child(w_cs)
				nb += 1
			continue
		if bool(L.get("garden", false)):
			var gkey := str(L.get("key", ""))
			if gkey == "xa_screen_wall":
				var sw_cs := CollisionShape3D.new()
				var sw_bs := BoxShape3D.new()
				sw_bs.size = Vector3(float(L["w"]), 2.4, 0.55)
				sw_cs.shape = sw_bs
				sw_cs.transform = Transform3D(basis, Vector3(float(L["x"]), y0 + 1.2, float(L["z"])))
				body.add_child(sw_cs)
				nb += 1
			elif gkey == "xa_garden_gate":
				for s_jg: float in [-1.0, 1.0]:
					var jg_cs := CollisionShape3D.new()
					var jg_bs := BoxShape3D.new()
					jg_bs.size = Vector3(2.1, 5.4, 2.8)
					jg_cs.shape = jg_bs
					jg_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_jg * 2.95, y0 + 2.7, 0.0))
					body.add_child(jg_cs)
					nb += 1
			else:
				# Walkable 8x8 garden court / walk / baradari / pergola paving deck
				var gd_cs := CollisionShape3D.new()
				var gd_bs := BoxShape3D.new()
				gd_bs.size = Vector3(float(L["w"]), 0.28, float(L["d"]))
				gd_cs.shape = gd_bs
				gd_cs.transform = Transform3D(basis, Vector3(float(L["x"]), y0 - 0.12, float(L["z"])))
				body.add_child(gd_cs)
				nb += 1
			continue
		if XaShore.is_quay(L):
			nb += XaShore.add_quay_colliders(L, body)
			continue
		if str(L.get("key", "")) == "xa_governor":
			# the house and its office solid, the forecourt before them walked
			for part: Array in XaGovernorCourt.boxes():
				var gc_cs := CollisionShape3D.new()
				var gc_bs := BoxShape3D.new()
				gc_bs.size = part[1] as Vector3
				gc_cs.shape = gc_bs
				gc_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, float(L["y"]), 0.0) + basis * (part[0] as Vector3))
				body.add_child(gc_cs)
				nb += 1
			continue
		if bool(L.get("corral", false)):
			# Enterable paddock fence colliders on 3 sides + flanking front gateposts (leaving +z entrance open)
			var cw := float(L["w"])
			var cd := float(L["d"])
			var ch := maxf(1.4, minf(2.4, y1 - y0))
			var f_th := 0.55
			var f_specs: Array = [
				[Vector3(0.0, y0 + ch * 0.5, -cd * 0.5 + f_th * 0.5), Vector3(cw, ch, f_th)],
				[Vector3(-cw * 0.5 + f_th * 0.5, y0 + ch * 0.5, 0.0), Vector3(f_th, ch, cd)],
				[Vector3(cw * 0.5 - f_th * 0.5, y0 + ch * 0.5, 0.0), Vector3(f_th, ch, cd)],
				[Vector3(-(cw * 0.25 + 1.5), y0 + ch * 0.5, cd * 0.5 - f_th * 0.5), Vector3(maxf(1.0, cw * 0.5 - 3.0), ch, f_th)],
				[Vector3(cw * 0.25 + 1.5, y0 + ch * 0.5, cd * 0.5 - f_th * 0.5), Vector3(maxf(1.0, cw * 0.5 - 3.0), ch, f_th)],
			]
			for fs_v: Variant in f_specs:
				var fs: Array = fs_v
				var fc := CollisionShape3D.new()
				var fb := BoxShape3D.new()
				fb.size = fs[1] as Vector3
				fc.shape = fb
				fc.transform = Transform3D(basis, pos0 + basis * (fs[0] as Vector3))
				body.add_child(fc)
				nb += 1
			continue
		if bool(L.get("walk_through", false)) and not XaRooms.walkable(str(L.get("key", "")), int(L.get("v", 0))):
			continue
		var nr := XaRooms.add_colliders(L, body)
		if nr > 0 and str(L.get("key", "")) == "xa_caravanserai":
			nb += _serai_colliders(L, body)
		if nr > 0:
			nb += nr
			st["hollow_lots"] = int(st.get("hollow_lots", 0)) + 1
			continue
		var lt_col := XaFurnish.kit_lighting(str(L.get("kit", "xanadu")), str(L.get("key", "")), int(L.get("v", 0)))
		var n_synth := XaModularInteriors.add_lighting_box_colliders(L, body, lt_col)
		if n_synth > 0:
			nb += n_synth
			st["hollow_lots"] = int(st.get("hollow_lots", 0)) + 1
			st["synth_hollow_lots"] = int(st.get("synth_hollow_lots", 0)) + 1
			continue
		if bool(L.get("walk_through", false)):
			continue
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		var lkey := str(L.get("key", ""))
		if lkey.begins_with("xa_atl_wall"):
			bs.size = Vector3(maxf(0.5, float(L["w"])), maxf(0.8, y1 - y0), 0.65)
			cs.transform = Transform3D(basis, Vector3(float(L["x"]), (y0 + y1) * 0.5, float(L["z"])))
		else:
			bs.size = Vector3(float(L["w"]) * 0.9, maxf(1.0, y1 - y0), float(L["d"]) * 0.9)
			cs.transform = Transform3D(basis, Vector3(float(L["x"]), (y0 + y1) * 0.5, float(L["z"])))
		cs.shape = bs
		body.add_child(cs)
		nb += 1
	if nb > nb_at:
		solid += 1
	st["box_colliders"] = nb
	st["solid_lots"] = solid
	ms["colliders"] = Time.get_ticks_msec() - tb
	tb = Time.get_ticks_msec()
	# furnish hollow rooms & ground-floor shops/halls from the Xanadu furniture catalog (skipped only in lightweight bird's-eye mode)
	var lot_roles := {}
	for L_r: Variant in lots:
		var Lrd: Dictionary = L_r
		var lid_r := str(Lrd.get("id", ""))
		if lid_r != "":
			lot_roles[lid_r] = XaModularInteriors.classify_lot(Lrd, ways)
	parent.set_meta("lot_roles", lot_roles)
	if not city.birdseye_lightweight:
		var furn_recs: Array = []
		for L_f: Variant in lots:
			var Lf: Dictionary = L_f
			if bool(Lf.get("bridge", false)) or bool(Lf.get("gate", false)) or bool(Lf.get("garden", false)):
				continue
			var Lf_plan := Lf
			if not ways.is_empty():
				Lf_plan = Lf.duplicate()
				Lf_plan["_ways"] = ways
			furn_recs.append_array(XaFurnish.plan_lot(Lf_plan)["records"])
		if not furn_recs.is_empty():
			var fz := XaFurnish.new()
			fz.draw(parent, furn_recs, "TownFurniture", false, 58.0)
			st["furniture_pieces"] = int(fz.stats.get("pieces", 0))
			st["contact_ao"] = int(fz.stats.get("contact_ao", 0))
		var j_st := XaModularInteriors.build_room_joinery(parent, lots, ways)
		st["joinery_rooms"] = int(j_st.get("rooms", 0))
	ms["furniture"] = Time.get_ticks_msec() - tb
	tb = Time.get_ticks_msec()
	# the plinths and terraces: regular rows share continuous stepped lake-stone retaining walls crowned with flagstone coping,
	# paved terrace decks, inter-bay connecting steps and wall-hugging access stairs (xs_lake_plinths.gd)
	var pal := XaPbrMaterials.get_palette()
	var pl: Dictionary = XsLakePlinths.build(lots, height, pal["terrace_stone"] as Material, pal["flagstone"] as Material, ways)
	if pl["mesh"] != null:
		parent.add_child(pl["mesh"] as Node)
		parent.add_child(pl["body"] as Node)
	if pl.has("walk"):
		parent.set_meta("terrace_walk", pl["walk"])
	st["plinths"] = int(pl["n"])
	st["terrace_stairs"] = int(pl.get("stairs", 0))
	st["plinth_max_drop"] = snappedf(float(pl["max_drop"]), 0.1)
	ms["plinths"] = Time.get_ticks_msec() - tb
	st["quay_landings"] = XaShore.build_landings(parent, lots, height)
	st["build_ms"] = ms
	return st


## THE CARAVANSERAI'S COURT (2026-12-29: the caravaneer's game starts in it): its ranges are rooms (xa_rooms.gd); what they
## leave out is here, by the kit's plan (kits/xanadu/src/88c-xa-caravanserai.js: 48 m square on a 0.6 m plinth): the court's
## floor, the corner towers, the gate's piers and what is over its passage, the fountain and trough. [centre, size], lot's frame
const SERAI := [
	[Vector3(0.0, 0.2, 0.0), Vector3(48.8, 0.8, 48.8)],
	[Vector3(-19.3, 5.4, -19.3), Vector3(9.4, 9.8, 9.4)], [Vector3(19.3, 5.4, -19.3), Vector3(9.4, 9.8, 9.4)],
	[Vector3(-20.2, 5.4, 19.3), Vector3(7.6, 9.8, 9.4)], [Vector3(20.2, 5.4, 19.3), Vector3(7.6, 9.8, 9.4)],
	[Vector3(-5.1, 5.7, 20.5), Vector3(3.2, 10.2, 7.9)], [Vector3(5.1, 5.7, 20.5), Vector3(3.2, 10.2, 7.9)], [Vector3(0.0, 10.3, 20.5), Vector3(7.4, 1.4, 7.9)],
	[Vector3(0.0, 1.0, 2.0), Vector3(3.4, 0.9, 3.4)], [Vector3(0.0, 0.9, 7.2), Vector3(6.0, 0.6, 1.0)], [Vector3(12.4, 1.1, -8.4), Vector3(4.0, 1.0, 2.2)],
]


static func _serai_colliders(L: Dictionary, body: Node) -> int:
	var xf := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	for r: Array in SERAI:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = r[1]
		cs.shape = bs
		cs.transform = xf * Transform3D(Basis.IDENTITY, r[0] as Vector3)
		body.add_child(cs)
	# the flight before the gate, a ramp under the foot
	var rs := CollisionShape3D.new()
	var rb := BoxShape3D.new()
	rb.size = Vector3(7.0, 0.4, 1.9)
	rs.shape = rb
	var tilt := Basis(Vector3.RIGHT, atan2(0.6, 1.7))
	rs.transform = xf * Transform3D(tilt, Vector3(0.0, 0.3, 25.2) - tilt.y * 0.2)
	body.add_child(rs)
	return SERAI.size() + 1


## the page's ways (the shore road, the side roads up the slope, the lanes along each bench, the tracks) draped on `height` in
## packed earth (EsTown.build_streets, the library's earth.floor.packed, triplanar): the strips drawn
## (out, if given, takes EsTown's street stats: street_ways, the ways drawn, beside the strips returned: a way cut at its
## junctions is drawn in several strips)
static func build_ways(parent: Node3D, ways: Array, height: Callable, lots: Array = [], out: Dictionary = {}) -> int:
	if ways.is_empty():
		return 0
	var bridges: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("bridge", false)):
			var widths := [6.0, 10.0, 13.0]
			var bw := float(widths[clampi(int(L.get("v", 1)), 0, 2)])
			var ry := float(L.get("ry", 0.0))
			bridges.append({
				"c": Vector2(float(L["x"]), float(L["z"])),
				"u": Vector2(cos(ry), -sin(ry)),
				"v": Vector2(sin(ry), cos(ry)),
				"hw": bw * 0.5 + 0.6,
				"hd": float(L["d"]) * 0.5,
				"y": float(L["y"]) + 0.02,
			})
	var g := Ground.new()
	if bridges.is_empty():
		g.height = height
	else:
		g.height = func(x: float, z: float) -> float:
			var h0 := float(height.call(x, z))
			var p := Vector2(x, z)
			for B_v: Variant in bridges:
				var B: Dictionary = B_v
				var d := p - (B["c"] as Vector2)
				var du := absf(d.dot(B["u"] as Vector2))
				var dv := absf(d.dot(B["v"] as Vector2))
				var hd := float(B["hd"])
				if du <= float(B["hw"]) and dv <= hd + 2.2:
					var k := clampf((hd + 2.2 - dv) / 2.2, 0.0, 1.0)
					h0 = maxf(h0, lerpf(h0, float(B["y"]), k))
			return h0
	var es: RefCounted = EsTown.new()
	es.set("repo_root", ProjectSettings.globalize_path("res://").path_join("..").simplify_path())
	es.set("ground", g)
	es.set("laid", {"ways": ways})
	es.call("build_streets", parent)
	var est: Dictionary = es.get("stats")
	out["street_ways"] = int(est.get("street_ways", 0))
	out["junction_patches"] = int(est.get("junction_patches", 0))
	return int(est.get("street_strips", 0))


## the ground EsTown asks (height_at, meta) on a Callable
class Ground extends RefCounted:
	var height: Callable
	var meta := {}

	func height_at(x: float, z: float) -> float:
		return float(height.call(x, z))
