extends Node3D
## The Bowl's four Dasri bands on the region host (openworld/catch-bowl/PLAN-BANDS.md; stages B1-B2). The year is baked in node
## (openworld/catch-bowl/tools/bake_bands.js -> res://data/catch-bowl/bands.json) and replayed here: a band's state at any
## minute is a pure function of its op log (camped at a camp; striking; marching along a leg; halted for the night; pitching).
##   THE CLOCK    the host's minute and day (catch_bowl.gd: day 75 + whole days of `minute`) on the tune's year
##                (KratorCatchBowlNetwork.year_day), so the bands and the region's seasons agree
##   THE FAR VIEW every band always somewhere: `band_pos` for the minimap and the inspector
##   THE NEAR VIEW the band within NEAR_M of the camera is drawn: its camp's tents and pens from the kits (KratorMultikitCity,
##                the desert-nomads kit's bayt tents and zaribas), each tent at its stage. Striking runs the kit's build order
##                backwards tent by tent through the 05:00-08:00 window (the chief's last down, first up), pitching runs it
##                forwards; a struck tent is its folded cloth and pole bundle on a couched pack camel (B2: krator/bands/)
## Bound to a host as the rocks and flora are: host.height_at(x, z), host.minute, host.sky_node.day. Off unless the host makes it.
const DATA := "res://data/catch-bowl/bands.json"
const NEAR_M := 3500.0          # a band is drawn within this of the camera
const STAGE_STEPS := 16.0       # a tent's progress is redrawn in sixteenths (a slice rebuild per step, not per frame)
const BandLoads := preload("res://krator/bands/band_loads.gd")
const BandPeople := preload("res://krator/bands/band_people.gd")
const BandLiving := preload("res://krator/bands/band_living.gd")

var host: Node3D = null
var cam: Camera3D = null
var data: Dictionary = {}
var bands: Array = []
var city: KratorMultikitCity = null
var fauna_loader: KratorVehiclesLoader = null
var stats := {"bands": 0, "camps": 0, "built": 0, "rebuilds": 0, "ms_kits": 0}
var forced_minute := -1.0       # tests and shots: the year's minute to show (else the host's clock)

var _near_band := -1
var _view: Node3D = null         # the drawn camp
var _view_sig := ""
var _loads: Node3D = null        # the struck tents' loads and the camels (krator/bands/band_loads.gd)
var people: Node3D = null        # the band's people at their work (krator/bands/band_people.gd)
var living: Node3D = null        # water, fuel and the grazed pasture (krator/bands/band_living.gd, stage B3)
var _grass_acc := 0.0
var _acc := 0.0


func bind(p_host: Node3D, p_cam: Camera3D) -> void:
	host = p_host
	cam = p_cam
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not doc is Dictionary:
		push_warning("bands: %s will not load" % DATA)
		return
	data = doc
	bands = data["bands"]
	stats["bands"] = bands.size()
	for b_v: Variant in bands:
		stats["camps"] += ((b_v as Dictionary)["camps"] as Dictionary).size()
	var t0 := Time.get_ticks_msec()
	city = KratorMultikitCity.new("res://data/kits", "desert-nomads")
	for b_v: Variant in bands:
		for t_v: Variant in ((b_v as Dictionary)["tents"] as Array):
			var t: Dictionary = t_v
			city.only_protos["%s:%s#0" % [t["kit"], t["key"]]] = true
	fauna_loader = KratorVehiclesLoader.new("res://data/vehicles")
	fauna_loader.bevel = false
	for k: String in ["dromedary", "goat", "sheep"]:
		fauna_loader.only_protos["fauna:%s#0" % k] = true
	stats["ms_bind"] = Time.get_ticks_msec() - t0
	_clear_camp_grounds()
	_loads = BandLoads.new()
	_loads.name = "Loads"
	add_child(_loads)
	_loads.setup(self, city, fauna_loader)
	living = BandLiving.new()
	living.name = "Living"
	add_child(living)
	living.setup(self)
	people = BandPeople.new()
	people.name = "People"
	add_child(people)
	people.setup(self)


# ------------------------------------------------------------------------------------------------------------ the clock
## the tune's year minute now (minutes from year day 0)
func year_minute() -> float:
	if forced_minute >= 0.0:
		return forced_minute
	if host == null:
		return 0.0
	var m: float = float(host.get("minute"))
	var day: float = 75.0 + floorf(m / 1440.0)
	var sk: Node = host.get("sky_node")
	if sk != null:
		day = float(sk.get("day"))
	return KratorCatchBowlNetwork.year_day(day) * 1440.0 + fposmod(m, 1440.0)


## the op a band is in at year minute t (the log runs from day 0 to day 370; t wraps on the year)
func op_at(b: Dictionary, t: float) -> Dictionary:
	var ops: Array = b["ops"]
	var tt := fposmod(t, 365.0 * 1440.0)
	if tt < float((ops[0] as Dictionary)["t0"]):
		tt += 365.0 * 1440.0
	var lo := 0
	var hi := ops.size() - 1
	while lo < hi:
		var mid := (lo + hi + 1) / 2
		if float((ops[mid] as Dictionary)["t0"]) <= tt:
			lo = mid
		else:
			hi = mid - 1
	var o: Dictionary = ops[lo]
	var f := clampf((tt - float(o["t0"])) / maxf(1.0, float(o["t1"]) - float(o["t0"])), 0.0, 1.0)
	return {"op": o, "f": f, "t": tt}


## where a band is at year minute t, in the region's metres (its camp's hearth, or its place on the leg it marches)
func band_pos(b: Dictionary, t: float) -> Vector2:
	var s := op_at(b, t)
	var o: Dictionary = s["op"]
	if o.has("camp"):
		var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
		return Vector2(float(c["x"]), float(c["z"]))
	var leg: Dictionary = (b["legs"] as Dictionary)[o["leg"]]
	var km: float = float(o["s"]) if o.has("s") else lerpf(float(o["s0"]), float(o["s1"]), float(s["f"]))
	return along(leg, km)


## the point `km` along a leg's polyline (its points in region metres)
func along(leg: Dictionary, km: float) -> Vector2:
	var pts: Array = leg["pts"]
	var left := km * 1000.0
	for i in range(pts.size() - 1):
		var a := Vector2(float(pts[i][0]), float(pts[i][1]))
		var c := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
		var L := a.distance_to(c)
		if left <= L or i == pts.size() - 2:
			return a.lerp(c, clampf(left / maxf(L, 0.001), 0.0, 1.0))
		left -= L
	return Vector2(float(pts[-1][0]), float(pts[-1][1]))


## the share of a camp's pasture standing at year minute t (stage B3): eaten down while the band is camped there (the op's
## g0 to g1), growing back over `regrow_days` once it has left; 1 for a camp not yet grazed this year
func pasture_at(b: Dictionary, cid: String, t: float) -> float:
	var tt := fposmod(t, 365.0 * 1440.0)
	var last: Dictionary = {}
	for o_v: Variant in (b["ops"] as Array):
		var o: Dictionary = o_v
		if float(o["t0"]) > tt:
			break
		if str(o["op"]) == "camped" and str(o["camp"]) == cid:
			last = o
	if last.is_empty():
		return 1.0
	if tt < float(last["t1"]):
		return lerpf(float(last["g0"]), float(last["g1"]), (tt - float(last["t0"])) / maxf(1.0, float(last["t1"]) - float(last["t0"])))
	var regrow: float = float((b["living"] as Dictionary)["regrow_days"])
	return minf(1.0, float(last["g1"]) + (tt - float(last["t1"])) / 1440.0 / regrow)


## where the herd grazes by day while the band is camped: at the edge of what it has eaten (the eaten disc grows from the
## camp as the standing share falls), in the day's own quarter (a hash of the band and the day), never nearer than the
## camp's edge nor past the day's walk out and back
func herd_centre(b: Dictionary, s: Dictionary) -> Vector2:
	var o: Dictionary = s["op"]
	var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var g := pasture_at(b, str(o["camp"]), float(s["t"]))
	var day := int(float(s["t"]) / 1440.0)
	var hh: int = (int(b["i"]) * 73856093) ^ (day * 19349663)
	hh = ((hh ^ (hh >> 13)) * 1274126177) & 0x7fffffff
	var ang := TAU * float(hh & 0xffff) / 65535.0
	var r := clampf(1500.0 * sqrt(maxf(0.0, 1.0 - g)) + 60.0, float(c["R"]) + 200.0, 1350.0)
	return hc + Vector2(cos(ang), sin(ang)) * r


## each tent's stage at the op: 1 pitched, 0 struck (packed), between: coming down or going up. Tents strike one after another
## through the window, the chief's last down and first up; pens (the zaribas) are left at a strike and cut fresh at a pitch
func tent_progress(b: Dictionary, s: Dictionary) -> Dictionary:
	var o: Dictionary = s["op"]
	var out := {}
	var ts: Array = b["tents"]
	var order: Array = []
	for t_v: Variant in ts:
		order.append(t_v)
	order.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return _rank(x) < _rank(y))
	var n := order.size()
	# each tent's slot is 2/(n+1) of the window, the slots starting in turn so the last ends by 95 % of it
	var w := 2.0 / float(n + 1)
	var k := (0.95 - w) / maxf(1.0, float(n - 1))
	for i in range(n):
		var t: Dictionary = order[i]
		var p := 1.0
		match str(o["op"]):
			"camped":
				p = 1.0
			"march", "halt":
				p = 0.0
			"strike":
				# the zaribas' thorn is left standing where it was cut; every tent comes down in its slot
				p = 1.0 if str(t["role"]) == "stable" else 1.0 - clampf((float(s["f"]) - float(i) * k) / w, 0.0, 1.0)
			"pitch":
				p = clampf((float(s["f"]) - float(n - 1 - i) * k) / w, 0.0, 1.0)
		out[t["id"]] = snappedf(p, 1.0 / STAGE_STEPS)
	return out


## strike order: the guard's, the latrine's, the workshops', the families', the council's, the chief's last
func _rank(t: Dictionary) -> int:
	var r := {"latrine": 0, "guard": 1, "supply": 2, "workshop:smith": 3, "workshop:tanner": 3, "sleeping": 4, "family": 5,
		"stable": 6, "council": 7, "chief": 8}
	return int(r.get(str(t["role"]), 5)) * 100 + int(str(t["id"]).hash() & 63)


# ------------------------------------------------------------------------------------------------------------ the near view
func _process(dt: float) -> void:
	if host != null and cam != null and not bands.is_empty():
		if _near_band >= 0:
			var b: Dictionary = bands[_near_band]
			var s := op_at(b, year_minute())
			people.step(dt, cam.global_position, b, s, tent_progress(b, s) if (s["op"] as Dictionary).has("camp") else {})
			living.step(dt, b, s)
		else:
			people.clear(dt, cam.global_position)
		_grass_acc += dt
		if _grass_acc > 2.0:
			_grass_acc = 0.0
			living.update_grass(year_minute(), cam.global_position)
	_acc += dt
	if _acc < 0.25 or host == null or cam == null or bands.is_empty():
		return
	_acc = 0.0
	refresh()


## every camp ground of every band kept clear of the region's trees and shrubs (a used camp ground is worn bare, its brush cut
## for the zaribas and the fires): a disc over the camp's ring and pens, handed to the flora's snapshot (catch_bowl_flora.gd
## `clear_discs`), then the flora rebuilt round the camera
func _clear_camp_grounds() -> void:
	var fl: Node = host.get("flora") if "flora" in host else null
	if fl == null:
		return
	var discs: Array = []
	for b_v: Variant in bands:
		for c_v: Variant in ((b_v as Dictionary)["camps"] as Dictionary).values():
			var c: Dictionary = c_v
			var r := 0.0
			var h := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
			for r_v: Variant in (c["records"] as Array):
				var rr: Dictionary = r_v
				r = maxf(r, h.distance_to(Vector2(float(rr["x"]), float(rr["z"]))) + maxf(float(rr["w"]), float(rr["d"])) * 0.6)
			discs.append(Vector3(h.x, h.y, r + 35.0))
	var snap: Dictionary = fl.get("_snap_static")
	if snap.is_empty():
		return
	snap["clear_discs"] = discs
	stats["cleared_grounds"] = discs.size()
	if cam != null:
		fl.call("rebuild_now", cam.global_position)


## the kits load the first time a band comes within reach (about 28 s uncached headless, one hitch windowed on the cook cache),
## so the region host starts as fast as it did without the bands
func ensure_kits() -> void:
	if bool(stats.get("kits_ready", false)):
		return
	var t0 := Time.get_ticks_msec()
	city.ensure_kit("desert-nomads")
	city.ensure_kit("tents")
	fauna_loader.ensure_collection("fauna")    # the camels, goats and sheep (res://data/vehicles/fauna.glb) with the kits, not at bind
	stats["ms_kits"] = Time.get_ticks_msec() - t0
	stats["kits_ready"] = true


## pick the band to draw and bring its camp up to date (tests call it directly)
func refresh() -> void:
	var t := year_minute()
	var cp := Vector2(cam.global_position.x, cam.global_position.z)
	var best := -1
	var bd := NEAR_M
	for i in range(bands.size()):
		var d := band_pos(bands[i], t).distance_to(cp)
		if d < bd:
			bd = d
			best = i
	if best < 0:
		if _view != null:
			_view.queue_free()
			_view = null
			_view_sig = ""
		_loads.clear()
		living.clear()
		_near_band = -1
		return
	_near_band = best
	ensure_kits()
	var b: Dictionary = bands[best]
	var s := op_at(b, t)
	var o: Dictionary = s["op"]
	var camp_id: String = str(o["camp"]) if o.has("camp") else ""
	var prog := tent_progress(b, s) if camp_id != "" else {}
	var sig := "%d|%s|%s" % [best, camp_id, JSON.stringify(prog)]
	if sig != _view_sig:
		_view_sig = sig
		_build_camp(b, camp_id, prog)
		stats["rebuilds"] += 1
	_loads.show_band(b, s, prog)
	living.show_band(b, s)


func _build_camp(b: Dictionary, camp_id: String, prog: Dictionary) -> void:
	if _view != null:
		_view.queue_free()
		_view = null
	if camp_id == "":
		return
	var c: Dictionary = (b["camps"] as Dictionary)[camp_id]
	var lots: Array = []
	var lp := {}
	for r_v: Variant in (c["records"] as Array):
		var r: Dictionary = r_v
		var p: float = float(prog.get(r.get("tent", r["id"]), 1.0))
		if p <= 0.0:
			continue   # struck: its load is drawn by band_loads
		lots.append({"id": r["id"], "kit": r["kit"], "key": r["key"], "v": 0, "x": r["x"], "z": r["z"], "ry": r["ry"],
			"y": _foot_y(float(r["x"]), float(r["z"]), float(r["ry"]), float(r["w"]), float(r["d"]))})
		if p < 1.0:
			lp[r["id"]] = p
	_view = city.build_plan({"lots": lots}, lp)
	_view.name = "Camp_%d_%s" % [int(b["i"]), camp_id.replace(".", "_")]
	add_child(_view)
	stats["built"] = lots.size()


## a footprint's foot: the lowest of its corners and middle on the host's ground, less a hand (the cloth meets the ground)
func _foot_y(x: float, z: float, ry: float, w: float, d: float) -> float:
	var lo: float = float(host.call("height_at", x, z))
	var c := cos(ry)
	var s := sin(ry)
	for q: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		var u := q.x * w
		var v := q.y * d
		lo = minf(lo, float(host.call("height_at", x + u * c + v * s, z - u * s + v * c)))
	return lo - 0.05


## for the host's minimap and inspector: every band's name, place and what it is doing now
func summary() -> Array:
	var t := year_minute()
	var out: Array = []
	for b_v: Variant in bands:
		var b: Dictionary = b_v
		var s := op_at(b, t)
		var o: Dictionary = s["op"]
		out.append({"name": b["name"], "pos": band_pos(b, t), "op": o["op"], "camp": o.get("camp", ""), "leg": o.get("leg", ""),
			"why": o.get("why", ""), "people": int((b["census"] as Dictionary)["pop"]),
			"pasture": pasture_at(b, str(o["camp"]), t) if o.has("camp") else -1.0})
	return out
