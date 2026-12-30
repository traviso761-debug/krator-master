extends Node3D
## The band's people at their work (openworld/catch-bowl/PLAN-BANDS.md section 3, stage B2): the rigged Dasri of the shared crowd
## (krator/sim_crowd.gd, its external pool, as Esper drives it) bound each frame to the actors the band's state makes, the
## nearest POOL of them drawn (the whole band: past 22 m a figure is its far mesh, one draw call, and it is drawn to 160 m):
##   STRIKING / PITCHING  each household at its own tent: the men at the poles, the women and the older children carrying the
##                        goods and the cloth between the tent and its camels (walking to and fro on a two-minute round),
##                        the camel's handler at its head; the chief's people at the chief's tent
##   ON THE MARCH         a leader walking at the head of each file of pack camels; the riders on the riding camels
##                        (seated on the saddle, Esper's rule); the herders on foot behind the herd
##   HALTED               round the piled loads and the hobbled camels
##   CAMPED               by day the women at their tents' fronts and the hearth, the herders out with the herd; at night
##                        everyone at their tents
## Every place is a hash of the band, the household and the person, and the time: nothing by draw order.
const POOL := 72                 # the whole band (58-70 people): the far mesh (krator/character/kchar_far.gd) is what lets it be drawn
const FAR_MESH_M := 22.0         # past this a figure is its far mesh
const SEEN_M := 160.0            # and is drawn to here (the pool's 98 m without far meshes)
const SEAT_Y := 2.12             # the riding camel's saddle over the ground (the kit's 2.94 m camel, its saddle at 0.72 of it)
const RIDER_SEAT := 0.48         # the `sit` clip's seat over the figure's feet (Esper's)
const SITS := ["sit_floor", "sit_floor_talk", "sit_crosslegged"]    # on the ground by the tent: no two of a household alike
const SITS_M := 0.4              # half the ground one who sits on it takes up, across

var bands: Node3D = null
var crowd: Node3D = null
var stats := {"actors": 0, "rigged": 0}
var _slots := {}
var _ups := {}                   # a place where one sat (Vector2) -> the ground's way up there


func setup(p_bands: Node3D) -> void:
	bands = p_bands
	if not KratorSimCrowd.has_character_pieces():
		return
	crowd = KratorSimCrowd.new()
	crowd.name = "BandCrowd"
	crowd.ground_fn = Callable(bands.host, "height_at")
	crowd.set("cloth_hero_dist", 0.0)   # Esper's perf rule: no cloth solve at arm's length
	crowd.set("far_mesh_dist", FAR_MESH_M)
	crowd.set("cull_dist", SEEN_M)
	crowd.set("far_share_dist", 38.0)   # past this the far figures of one body and clip share one posed skeleton
	var specs: Array[Dictionary] = []
	for i in range(POOL):
		var tier: String = ["peasant", "town", "peasant", "aquifer_warden"][i % 4]
		specs.append({"id": "Band_%02d" % i, "people": "dasri", "tier": tier, "body": "mpfb_female" if i % 3 == 1 else "mpfb_male",
			"seed": 9100 + 37 * i, "group": "band", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 4)
	add_child(crowd)


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x68E31DA4
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


## the band's actors now: {id, pos (Vector2), yaw, moving, ride}
func actors(b: Dictionary, s: Dictionary, prog: Dictionary) -> Array:
	var out: Array = []
	var o: Dictionary = s["op"]
	var op: String = str(o["op"])
	var bi: int = int(b["i"])
	var t_sec: float = float(s["t"]) * 60.0
	var herd: Dictionary = b["herd"]
	if o.has("camp"):
		var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
		var recs := {}
		for r_v: Variant in (c["records"] as Array):
			recs[(r_v as Dictionary).get("tent", (r_v as Dictionary)["id"])] = r_v
		var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
		var hour: float = fposmod(float(s["t"]), 1440.0) / 60.0
		var working: bool = op == "strike" or op == "pitch"
		var hh_by_tent := {}
		for h_v: Variant in ((b["census"] as Dictionary)["households"] as Array):
			hh_by_tent[(h_v as Dictionary)["tent"]] = h_v
		var ti := 0
		for t_v: Variant in (b["tents"] as Array):
			var t: Dictionary = t_v
			ti += 1
			if not recs.has(t["id"]) or str(t["role"]) in ["stable", "latrine"]:
				continue
			var r: Dictionary = recs[t["id"]]
			var rp := Vector2(float(r["x"]), float(r["z"]))
			var ry: float = float(r["ry"])
			var fwd := Vector2(sin(ry), cos(ry))
			var side := Vector2(fwd.y, -fwd.x)
			var dep: float = float(r["d"]) * 0.5 + 1.2
			var p: float = float(prog.get(t["id"], 1.0))
			var size: int = int((hh_by_tent.get(t["id"], {}) as Dictionary).get("size", 2))
			var n: int = clampi(size / 2, 1, 4)
			for k in range(n):
				var aid := "%d.%s.%d" % [bi, t["id"], k]
				if working and p > 0.0 and p < 1.0:
					# carrying between the tent's front and its camels on a two-minute round
					var ph := fposmod(t_sec / 120.0 + _h(ti, k), 1.0)
					var tri := 1.0 - absf(ph * 2.0 - 1.0)
					var a := rp + fwd * dep + side * ((float(k) - float(n - 1) * 0.5) * 2.0)
					var z := rp + fwd * (dep + 4.4) + side * ((float(k) - float(n - 1) * 0.5) * 2.4)
					var pos := a.lerp(z, tri)
					var dir := (z - a) if ph < 0.5 else (a - z)
					out.append({"id": aid, "pos": pos, "yaw": atan2(dir.x, dir.y), "moving": true})
				elif working:
					# at the camels (loaded, or the tent not yet begun): standing at their heads
					var hpos := rp + fwd * (dep + 5.6) + side * ((float(k) - float(n - 1) * 0.5) * 2.4)
					out.append({"id": aid, "pos": hpos, "yaw": ry + PI, "moving": false})
				elif hour > 6.0 and hour < 20.0 and k == 0:
					# by day: at the tent's front, or at the hearth
					var at_hearth := _h(ti, 99) < 0.3
					var dp := (hc + Vector2(cos(float(ti)), sin(float(ti))) * 4.0) if at_hearth else rp + fwd * (dep + 1.5)
					out.append({"id": aid, "pos": dp, "yaw": ry + PI if not at_hearth else float(ti), "moving": false})
				elif hour > 6.0 and hour < 20.0:
					# the rest of the household by day: sat on the ground in the tent's shade, or stood talking by it
					var sp := rp + fwd * (dep + 0.4 + 1.3 * _h(ti, k + 20)) + side * ((float(k) - float(n - 1) * 0.5) * 1.7)
					var sa := {"id": aid, "pos": sp, "yaw": ry + PI + (_h(ti, k + 30) - 0.5) * 1.6, "moving": false}
					if _h(ti, k + 40) < 0.6:
						sa["clip"] = SITS[(ti + k) % SITS.size()]
						sa["on_ground"] = true
					out.append(sa)
				elif k == 0:
					out.append({"id": aid, "pos": rp + fwd * (dep - 0.6), "yaw": ry + PI, "moving": false})
		# the herders with the herd by day (out on the pasture, where band_loads draws it)
		var out_grazing: bool = op == "camped" and hour > 7.0 and hour < 18.5
		if out_grazing:
			var centre: Vector2 = bands.herd_centre(b, s)
			for k in range(4):
				var a2 := TAU * (float(k) / 4.0) + 0.3 * sin(t_sec / 300.0 + k)
				var hp := centre + Vector2(cos(a2), sin(a2)) * 110.0
				out.append({"id": "%d.herder.%d" % [bi, k], "pos": hp, "yaw": a2 + PI * 0.5, "moving": (int(t_sec / 90.0) + k) % 3 == 0})
		# living off the land (B3, band_living.gd): the water party with the donkeys, the children gathering fuel
		if op == "camped" and bands.living != null:
			var lv: Node3D = bands.living
			var st: Dictionary = lv.water_state(b, c, fposmod(float(s["t"]), 1440.0))
			if bool(st["active"]):
				var nd: int = int(((b["living"] as Dictionary)["water"] as Dictionary)["donkeys"])
				for k in [0, nd + 1]:
					var q: Dictionary = lv.water_place(b, c, st, k)
					var filling: bool = str(st["phase"]) == "fill"
					var wa := {"id": "%d.water.%d" % [bi, k], "pos": q["pos"], "yaw": q["yaw"], "moving": bool(q["moving"])}
					if filling and k == 0:
						wa["clip"] = "draw_water"
					out.append(wa)
			var fk := 0
			for f_v: Variant in lv.fuel_walkers(b, c, fposmod(float(s["t"]), 1440.0), int(float(s["t"]) / 1440.0)):
				var fa: Dictionary = (f_v as Dictionary).duplicate()
				fa["id"] = "%d.fuel.%d" % [bi, fk]
				fk += 1
				out.append(fa)
	else:
		var leg: Dictionary = (b["legs"] as Dictionary)[o["leg"]]
		var km: float = float(o["s"]) if o.has("s") else lerpf(float(o["s0"]), float(o["s1"]), float(s["f"]))
		var head: Vector2 = bands.along(leg, km)
		var ahead: Vector2 = bands.along(leg, km + 0.05)
		var dir2 := (ahead - head).normalized() if ahead.distance_to(head) > 0.01 else Vector2(0, 1)
		var yaw2 := atan2(dir2.x, dir2.y)
		var side2 := Vector2(dir2.y, -dir2.x)
		if op == "halt":
			for k in range(12):
				var a3 := TAU * float(k) / 12.0
				var hp2 := head + Vector2(cos(a3), sin(a3)) * (7.0 + 3.0 * _h(bi, k))
				out.append({"id": "%d.halt.%d" % [bi, k], "pos": hp2, "yaw": a3 + PI, "moving": false})
		else:
			# a leader at the head of each file, walking 2 m ahead of its first camel, the halter in hand
			for f in range(3):
				var lp: Vector2 = bands.along(leg, km + 0.0021) + side2 * ((float(f) - 1.0) * 3.0)
				out.append({"id": "%d.lead.%d" % [bi, f], "pos": lp, "yaw": yaw2, "moving": true})
			# the riders on the riding camels (band_loads' places: six leading, the rest on the flanks behind)
			for q in range(int(herd["riding"])):
				var lead := q < 6
				var off_km := (-0.006 * float(q) + 0.015) if lead else -float(q - 6) * 0.004
				var flank := (float(q % 2) * 2.0 - 1.0) * (6.0 if lead else 9.0)
				var rp2: Vector2 = bands.along(leg, maxf(0.0, km + off_km)) + side2 * flank
				out.append({"id": "%d.rider.%d" % [bi, q], "pos": rp2, "yaw": yaw2, "moving": false, "ride": true})
			# the herders behind the herd
			var pack: int = int(herd["pack"])
			var tail_km := maxf(0.0, km - float(pack / 3 + 4) * 4.2 / 1000.0 - 0.03)
			var tail: Vector2 = bands.along(leg, maxf(0.0, tail_km - 0.035))
			for k in range(4):
				out.append({"id": "%d.herder.%d" % [bi, k], "pos": tail + side2 * ((float(k) - 1.5) * 9.0), "yaw": yaw2, "moving": true})
	return out


## who one of a band is (krator/sim/town/kperson.gd), out of his place in it: one record for good, and the figure he is given is dressed by it
## (KratorSimCrowd.deal and stand_for). The figures used to go to the nearest in their order: with every step of the viewer's they changed people
const KPerson := preload("res://krator/sim/town/kperson.gd")
static func person(id: String) -> Dictionary:
	var body := "mpfb_female" if absi((id + ".sex").hash()) / 7 % 3 == 1 else "mpfb_male"
	return KPerson.of("band", {"id": id, "people": "dasri", "body": body, "tier": KratorSimCrowd.tier_by_lot(id, "dasri", body, ["peasant", "town", "peasant", "aquifer_warden"])})


func _look_of(id: String) -> Dictionary:
	return KPerson.look(person(id))


## bind the nearest actors to the pool's slots and step it (each frame the band is near)
func step(dt: float, viewer: Vector3, b: Dictionary, s: Dictionary, prog: Dictionary) -> void:
	var list := actors(b, s, prog)
	stats["actors"] = list.size()
	if crowd == null:
		return
	var vp := Vector2(viewer.x, viewer.z)
	var npcs: Array = crowd.get("npcs")
	var by_id := {}
	var near: Array = []
	for a: Dictionary in list:
		by_id[str(a["id"])] = a
		near.append([(a["pos"] as Vector2).distance_to(vp), str(a["id"])])
	near.sort_custom(func(a: Array, c: Array) -> bool: return float(a[0]) < float(c[0]))
	_slots = crowd.call("deal", _slots, near, range(npcs.size()))
	for i: int in _slots:
		var a: Dictionary = by_id[_slots[i]]
		var e: Dictionary = npcs[i]
		var p: Vector2 = a["pos"]
		var gy: float = float(bands.host.call("height_at", p.x, p.y))
		if bool(a.get("ride", false)):
			e["exact_y"] = true
			e["idle_clip"] = "sit"
			e["world_pos"] = Vector3(p.x, gy + SEAT_Y - RIDER_SEAT, p.y)
			e["moving"] = false
		else:
			e["exact_y"] = false
			e["idle_clip"] = str(a.get("clip", "idle"))
			e["move_clip"] = str(a.get("clip", "walk"))
			e["world_pos"] = Vector3(p.x, gy, p.y)
			e["moving"] = bool(a["moving"])
		e["yaw"] = float(a["yaw"])
		e["on_ground"] = bool(a.get("on_ground", false))
		if e["on_ground"]:
			e["ground_up"] = _up_at(p)
	stats["rigged"] = _slots.size()
	crowd.call("step_external_pool", dt, viewer, crowd.call("stand_for", _slots, _look_of))


## the ground's way up at a place: one who sits there sits along it (a camp stands on ground of up to 11 degrees)
func _up_at(p: Vector2) -> Vector3:
	if not _ups.has(p):
		if _ups.size() >= 512:           # (the camps they have left)
			_ups.clear()
		var h := func(x: float, z: float) -> float: return float(bands.host.call("height_at", x, z))
		_ups[p] = Vector3(h.call(p.x - SITS_M, p.y) - h.call(p.x + SITS_M, p.y), 2.0 * SITS_M,
			h.call(p.x, p.y - SITS_M) - h.call(p.x, p.y + SITS_M)).normalized()
	return _ups[p]


func clear(dt: float, viewer: Vector3) -> void:
	stats["actors"] = 0
	stats["rigged"] = 0
	_slots = {}
	if crowd != null:
		crowd.call("step_external_pool", dt, viewer, {})
