extends Node3D
## KYRENE'S FALL ON THE OPEN-WORLD MAP (openworld/kyrene-fall/PLAN.md K6; the owner, 2026-12-23: "layout the debris field, setpieces and
## settlement ... on the world map", at TRUE scale). Under the scene's anchor (the scene frame). It mounts:
##   - the ten pieces (kf_sites.gd IDS: the wreck, the north cap, the spear, the dock, the valley slab, Darling with its tube and terrace,
##     the three lattices), each Kyrene's own builder in place (sb_kyrene_host.gd) at its drawn point (godot/se_basins/places.json),
##     built at load: the big ones read from tens of kilometres. What lies round each is put up once the eye is within FIELD_NEAR;
##   - the long trail along the whole track, one host ("trail-open") that follows the eye and moves its own origin every RECENTRE
##     metres, so nothing it draws is far from its node (sb_kyrene_trail.gd reads the trail on the drawn map).
## A piece that would stand on a station's page or on a settlement's ground is moved clear of it, the least way (CLEAR_PAD); the wreck,
## which at true scale is longer than its whole drawn shelf, slides back down its groove until its nose clears the east wall (_slide).
##
## --no-kyrene: none of it. --kyrene-only=<id,...>: those pieces (tests, shots); the trail too unless "no-trail" is among them.

const Host := preload("res://se_basins/sb_kyrene_host.gd")
const PLACES := "res://se_basins/places.json"
const IDS := ["kf-wreck", "kf-north-cap", "kf-suntube-2", "kf-dock", "kf-valley", "kf-darling", "kf-lattice-3", "kf-lattice-2", "kf-lattice-1"]
const FIELD_NEAR := 14000.0                 # metres: a piece's own field is put up within this of its middle (plus its size)
const BUILD_NEAR := 16000.0                 # metres: when defer is on, a far landmark builds once the eye comes within this (wreck: 28 km)
const RECENTRE := 4000.0                    # the trail host moves its origin once the eye is this far from it
const CLEAR_PAD := 60.0
const WALL_RISE := 160.0                    # the wreck's nose may stand at most this far over its seat
const SLIDE_STEP := 250.0
const SLIDE_MAX := 9000.0

var region: RefCounted = null
var defer := false
var places: Dictionary = {}
var hosts := {}                             # id -> its host
var trail: Node3D = null
var moved := {}                             # id -> metres it was moved, and why: {"by": m, "why": text}
var report := {}                            # [G data] {id: {at (scene), size_m, built_ms, kept, ...}}
var notes: Array = []


func setup(p_region: RefCounted, keep_rects: Array, only: Array = []) -> void:
	region = p_region
	places = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
	var settle_rects := _settlement_rects()
	for id: String in IDS:
		if not only.is_empty() and not only.has(id):
			continue
		var p: Dictionary = places.kyrene[id]
		var o: Vector2 = region.call("sphere_to_scene", float(p.drawn[0]), float(p.drawn[1]))
		var size := float(p.size_m)
		if id == "kf-wreck":
			o = _slide(o)
		var avoid: Array = keep_rects.duplicate()
		if id != "kf-darling":
			avoid.append_array(settle_rects)
		o = _clear(id, o, _reach_of(id, size), avoid)
		var h := Host.new()
		h.name = id
		h.region = region
		h.places = places
		h.origin = o
		h.position = Vector3(o.x, 0.0, o.y)
		add_child(h)
		hosts[id] = h
		report[id] = {"at": [o.x, o.y], "size_m": size, "built_ms": 0, "moved": moved.get(id, {})}
		if not defer:
			ensure_built(id)
	if only.is_empty() or not only.has("no-trail"):
		var t := Host.new()
		t.name = "trail-open"
		t.region = region
		t.places = places
		add_child(t)
		t.site = "trail-open"
		trail = t


## each piece's footprint, for the plants and boulders to keep off (scene-frame Rect2s)
func keep_rects() -> Array:
	var out: Array = []
	for id: String in hosts:
		var o: Vector2 = hosts[id].get("origin")
		var r := _reach_of(id, float(places.kyrene[id].size_m))
		out.append(Rect2(o.x - r, o.y - r, 2.0 * r, 2.0 * r))
	return out


## how far a piece reaches from its middle (its own plate; what lies round it is scatter, which plants may stand among)
func _reach_of(id: String, size: float) -> float:
	match id:
		"kf-wreck": return 4200.0
		"kf-darling": return 900.0
	return maxf(200.0, size * 0.55)


## the settlements' ground (godot/se_basins/places.json), but Darling's own, which is a piece of Kyrene here
func _settlement_rects() -> Array:
	var out: Array = []
	for sid: String in places.settlements:
		if sid == "darling":
			continue
		var d: Array = places.settlements[sid].drawn
		var o: Vector2 = region.call("sphere_to_scene", float(d[0]), float(d[1]))
		var r := 700.0 if int(places.settlements[sid].people) >= 250 else 350.0
		out.append(Rect2(o.x - r, o.y - r, 2.0 * r, 2.0 * r))
	return out


## move a piece of reach r at o off every rect it overlaps, the least way out, a few rounds (it may be pushed into another)
func _clear(id: String, o: Vector2, r: float, rects: Array) -> Vector2:
	var start := o
	for round_i in 6:
		var hit := false
		for rc: Rect2 in rects:
			var mine := Rect2(o.x - r, o.y - r, 2.0 * r, 2.0 * r)
			if not mine.intersects(rc):
				continue
			hit = true
			var outs := [rc.position.x - CLEAR_PAD - (o.x + r), rc.end.x + CLEAR_PAD - (o.x - r), rc.position.y - CLEAR_PAD - (o.y + r), rc.end.y + CLEAR_PAD - (o.y - r)]
			var best := 0
			for k in 4:
				if absf(outs[k]) < absf(outs[best]):
					best = k
			if best < 2:
				o.x += outs[best]
			else:
				o.y += outs[best]
		if not hit:
			break
	if o.distance_to(start) > 0.5:
		moved[id] = {"by": snappedf(o.distance_to(start), 0.1), "why": "clear of a station's page or a settlement"}
		notes.append("%s moved %.0f m clear of a station or settlement" % [id, o.distance_to(start)])
	return o


## the wreck back down its groove until the ground under its nose stands no more than WALL_RISE over its seat
func _slide(o: Vector2) -> Vector2:
	var t: Array = places.kyrene["kf-wreck"].track
	var ax := Vector2(float(t[0]), float(t[1]))
	var side := Vector2(-ax.y, ax.x)
	var nose_s := Host.NOSE + Host.CAP * 0.6
	var start := o
	var shift := 0.0
	while shift <= SLIDE_MAX:
		var p := start - ax * shift
		var seat := float(region.call("height_at", p.x, p.y))
		var top := -INF
		for sk: float in [Host.NOSE - 500.0, Host.NOSE, nose_s]:
			for ck: float in [-0.8, -0.4, 0.0, 0.4, 0.8]:
				var q := p + ax * sk + side * (ck * Host.RX)
				top = maxf(top, float(region.call("height_at", q.x, q.y)))
		if top - seat <= WALL_RISE:
			if shift > 0.0:
				moved["kf-wreck"] = {"by": shift, "why": "slid back down its groove: its nose clears the east wall (rise %.0f m)" % (top - seat)}
				notes.append("kf-wreck slid %.0f m back down its groove (nose %.0f m over its seat)" % [shift, top - seat])
			return p
		shift += SLIDE_STEP
	notes.append("kf-wreck: no seat within %.0f m clears the wall; left where it fell" % SLIDE_MAX)
	return start


func ensure_built(id: String) -> void:
	if not hosts.has(id):
		return
	var h: Node3D = hosts[id]
	if bool(h.get("shown")):
		return
	h.call("build", id)
	if report.has(id):
		(report[id] as Dictionary)["built_ms"] = h.get("built_ms")
	_haze_t = -INF


## keep up with the eye (scene frame): the trail round it, each piece's own field near enough
func follow(eye: Vector3, now := false) -> void:
	var e := Vector2(eye.x, eye.z)
	for id: String in hosts:
		var h: Node3D = hosts[id]
		var o: Vector2 = h.get("origin")
		var sz := float(places.kyrene[id].size_m)
		var d := e.distance_to(o)
		if not bool(h.get("shown")) and d < (28000.0 if id == "kf-wreck" else BUILD_NEAR) + sz:
			ensure_built(id)
		if bool(h.get("shown")) and d < FIELD_NEAR + sz:
			h.call("keep_up", e - o, now)
	if trail == null:
		return
	var to: Vector2 = trail.get("origin")
	if trail.get("eye_local") == Vector2.INF or e.distance_to(to) > RECENTRE:
		_recentre(e)
		trail.call("keep_up", e - trail.get("origin"), true)
	else:
		trail.call("keep_up", e - to, now)


## the trail host's origin to the eye (snapped to 500 m): its field cleared and its towers laid again round it
func _recentre(e: Vector2) -> void:
	var o := e.snapped(Vector2(500.0, 500.0))
	trail.call("drop_field")
	trail.set("origin", o)
	trail.position = Vector3(o.x, 0.0, o.y)
	var sp: Vector2 = region.call("scene_to_sphere", o.x, o.y)
	trail.set("_px", sp / 2000.0)                    # kf_field.gd gather: _px x 2000 is the drawn sphere point of the origin
	var tr: RefCounted = trail.get("_trail")
	for t: Array in tr.call("towers", sp.x, sp.y, 9000.0 + RECENTRE):
		trail.get("field").call("lay", trail.get("field").base, Vector2(t[0], t[1]) - sp, t[2], t[3], t[4])


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null and is_inside_tree():
		follow(to_local(cam.global_position))
	_haze_by_hour()


func ensure_sim_ready(id: String, cam_global: Vector3 = Vector3.ZERO) -> void:
	ensure_built(id)
	if hosts.has(id) and (hosts[id] as Node3D).has_method("ensure_sim_ready"):
		(hosts[id] as Node3D).call("ensure_sim_ready", cam_global)


func tick_sim(dt: float, day: float, hour: float, cam_global: Vector3) -> void:
	if hosts.has("kf-darling"):
		(hosts["kf-darling"] as Node3D).call("tick_sim", dt, day, hour, cam_global)


func darling_sim() -> Node:
	if not hosts.has("kf-darling"):
		return null
	var d: Variant = (hosts["kf-darling"] as Node3D).get("_darling")
	return (d as RefCounted).get("sim") if d != null else null


func is_darling_crowd_dressing() -> bool:
	if not hosts.has("kf-darling"):
		return false
	var d: Variant = (hosts["kf-darling"] as Node3D).get("_darling")
	if d == null:
		return false
	var cr: Variant = (d as RefCounted).get("sim_crowd")
	return cr != null and is_instance_valid(cr) and int((cr as Node).get("_spawn_cursor")) < ((cr as Node).get("spawn_specs") as Array).size()


var _haze_t := -INF
var haze_day := 1.0                         # [G data] the daylight the pieces' haze was last set to (tests)


## Kyrene's steel and ground shaders add their distance haze as emission (kf_steel / kf_ground `haze_col`); kf_sites dims it only by
## Darling's own clock, so in the open world the far wreck glowed daylight-white at night and under the giant's eclipse (shots
## fog_polynya_*_32, 2026-12-24). Dimmed here from the region's sky: the sun's altitude and the eclipse, as kf_sites._light does
func _haze_by_hour(force := false) -> void:
	var sky: Object = null
	var host := get_parent()
	while host != null and sky == null:
		var v: Variant = host.get("sky") if "sky" in host else null
		sky = v as Object if v is Object else null
		host = host.get_parent()
	if sky == null or sky.get("model") == null:
		return
	var t := float(sky.get("day")) * 24.0 + float(sky.get("hour"))
	if not force and absf(t - _haze_t) < 0.02:
		return
	_haze_t = t
	var model: Object = sky.get("model")
	var spx: Vector2 = sky.get("site_px")
	var st: Dictionary = model.call("sky_state", model.call("site_at", spx.x, spx.y), float(sky.get("hour")), float(sky.get("day")))
	var up := sin(deg_to_rad(float(st.get("sunAlt", 30.0))))
	haze_day = smoothstep(-0.16, 0.14, up) * (1.0 - clampf(float(st.get("eclipse", 0.0)), 0.0, 1.0))   # the sky cuts the sun by (1 - eclipse) too
	var c := (preload("res://kyrene_fall/kf_sites.gd").HAZE_COL as Color) * lerpf(0.02, 1.0, haze_day)
	var hz := [] + hosts.values()
	if trail != null:
		hz.append(trail)
	for h: Variant in hz:
		if not (h is Node) or not is_instance_valid(h):
			continue
		for m: Variant in [h.get("_earth"), h.get("_steel")]:
			if m is ShaderMaterial:
				(m as ShaderMaterial).set_shader_parameter("haze_col", Vector3(c.r, c.g, c.b))
