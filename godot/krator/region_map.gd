extends CanvasLayer
## THE REGION MAP (the owner, 2026-12-28: "a map mode ... activated by pressing 'm' - this pulls up the whole region zoomable at
## every level. in dev mode you can click to move camera like on the minimap, but this will be limited to just browsing and
## clicking for movement in party/game mode"). M opens it over the whole screen and M or Esc closes it. The wheel zooms at the
## cursor from the whole region down to one street; any button's drag moves the map; a click is the source's to answer
## (krator/region_map_source.gd: dev mode moves the camera, party mode sends the party).
##
## It takes M in both modes before any scene's own M (_unhandled_key_input runs before _unhandled_input). Shift+M is left to the
## scene: the minimap in dev mode, mount and dismount in the party's.
##
## THE GROUND is painted in tiles of 128 pixels on worker threads (TASKS at once), the coarsest level first, so there is a
## picture at once and it sharpens; the finest level drawn is the one a screen pixel is as big as. CAP tiles are kept.
##
## A KratorHostUI makes one for its scene (host_ui.gd); a scene without one calls attach().

const Source := preload("res://krator/region_map_source.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const TASKS := 4
const CAP := 340
const UPLOADS := 6                        # tiles made textures a frame
const CLICK_PX := 6.0                    # a press that moves less than this is a click
const PLAN_MPP := 9.0                    # the towns' buildings are drawn from here in
const RANK_MPP := [1.0e9, 340.0, 240.0, 95.0, 32.0]   # the widest view (metres a pixel) each rank of place is named at
const GOLD := Color(0.94, 0.83, 0.55)
const INK := Color(0.05, 0.05, 0.06, 0.88)

signal opened
signal closed

var src: RefCounted = null
var host_ui: Node = null                 # the KratorHostUI it was made for (its source is found when it opens)
var source_fn := Callable()              # or: () -> the source, asked each time it opens
var is_open := false
var centre := Vector2.ZERO
var mpp := 100.0                         # metres a screen pixel
var last_say := ""

var view: Control = null                 # the ground, lines, plans and names: drawn when the view or what it shows changes
var over: Control = null                 # the party or the eye, what moves, the scale, the cursor's words
var _title: Label = null
var _hint: Label = null
var _say: Label = null
var _tiles := {}                         # Vector3i(level, i, j) -> [ImageTexture, the last draw that wanted it]
var _busy := {}                          # Vector3i -> task id
var _done: Array = []
var _mx := Mutex.new()
var _want: Array = []                    # the tiles this view lacks, nearest and coarsest first
var _draw_n := 0
var _lines: Array = []
var _places: Array = []
var _plans: Array = []
var _meshes := {}                        # plan index -> [ArrayMesh, its origin]
var _seen_src: RefCounted = null
var _press := Vector2.INF
var _press_btn := 0
var _dragged := false
var _mouse := Vector2.INF
var _over_place: Dictionary = {}
var _acc := 0.0
var _mouse_mode := Input.MOUSE_MODE_VISIBLE
var _been_open := false
var _had_3d := true


static func attach(parent: Node, p_source: Callable) -> CanvasLayer:
	var m: CanvasLayer = (load("res://krator/region_map.gd") as GDScript).new()
	m.name = "RegionMap"
	m.set("source_fn", p_source)
	parent.add_child(m)
	return m


func _init() -> void:
	layer = 60                              # over every scene's own panels, under the load screen and the note box
	visible = false


## the source for the scene as it is now: the scene's own, else the host UI's minimap; null when there is no map to show
func find_source() -> RefCounted:
	if source_fn.is_valid():
		return source_fn.call()
	if host_ui == null or not is_instance_valid(host_ui):
		return null
	var n: Node = host_ui.get_parent()
	while n != null:
		if n.has_method("region_map_source"):
			var s: RefCounted = n.call("region_map_source")
			if s != null:
				return s
		n = n.get_parent()
	return Source.from_ui(host_ui)


func toggle() -> void:
	if is_open:
		close_map()
	else:
		open_map()


func open_map() -> bool:
	if is_open:
		return true
	var s := find_source()
	if s == null:
		return false
	s.call("prepare")
	if (s.get("bounds") as Rect2).size.x < 1.0:
		return false
	src = s
	if view == null:
		_build()
	if _seen_src != s:
		_seen_src = s
		_meshes.clear()
		_drop_tiles()
	_lines = src.call("lines")
	_places = src.call("places")
	_places.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["rank"]) < int(b["rank"]))
	_plans = src.call("plans")
	is_open = true
	visible = true
	last_say = ""
	_say.text = ""
	_title.text = str(src.get("title"))
	_hint.text = str(src.call("hint"))
	# the map covers the window: the world behind it is not drawn while it is open (its sim runs on)
	_had_3d = not get_viewport().disable_3d
	get_viewport().disable_3d = true
	_mouse_mode = Input.mouse_mode
	if _mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not _been_open or not _bounds().has_point(centre):
		_been_open = true
		whole()
	_refresh()
	opened.emit()
	return true


func close_map() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	if _had_3d:
		get_viewport().disable_3d = false
	_want.clear()
	_press = Vector2.INF
	if _mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = _mouse_mode
	closed.emit()


func _exit_tree() -> void:
	if is_open and _had_3d:
		get_viewport().disable_3d = false
	for id: int in _busy.values():
		KWorkers.join(id, "region map tile")
	_busy.clear()


# ------------------------------------------------------------------------------------------------------------- the view
func _bounds() -> Rect2:
	return src.get("bounds") if src != null else Rect2()


func _size() -> Vector2:
	var s := view.size if view != null else Vector2.ZERO
	return s if s.x > 8.0 and s.y > 8.0 else Vector2(1600.0, 900.0)


## the widest zoom: the whole region in the window, a little margin round it
func fit_mpp() -> float:
	var b := _bounds()
	var s := _size()
	return maxf(b.size.x / (s.x * 0.96), b.size.y / (s.y * 0.88))


func whole() -> void:
	centre = _bounds().get_center()
	mpp = fit_mpp()
	_refresh()


## the map on whoever its marker is, near enough to see the streets round them
func here() -> void:
	var v: Array = src.call("viewer")
	if v.is_empty():
		return
	look_at_point(v[0], minf(mpp, clampf(fit_mpp() / 20.0, float(src.get("min_mpp")), 12.0)))


func look_at_point(p: Vector2, at_mpp: float) -> void:
	centre = p
	mpp = clampf(at_mpp, float(src.get("min_mpp")), fit_mpp())
	_hold()
	_refresh()


func to_screen(w: Vector2) -> Vector2:
	return (w - centre) / mpp + _size() * 0.5


func to_world(p: Vector2) -> Vector2:
	return centre + (p - _size() * 0.5) * mpp


## zoomed by k (over 1: nearer), the ground under screen point `at` staying under it
func zoom_at(at: Vector2, k: float) -> void:
	var w := to_world(at)
	mpp = clampf(mpp / k, float(src.get("min_mpp")), fit_mpp())
	centre = w - (at - _size() * 0.5) * mpp
	_hold()
	_refresh()


func pan_px(d: Vector2) -> void:
	centre -= d * mpp
	_hold()
	_refresh()


## the region kept in the window: the centre inside it, and centred on an axis the window holds whole
func _hold() -> void:
	var b := _bounds()
	var half := _size() * 0.5 * mpp
	for ax in 2:
		if b.size[ax] <= half[ax] * 2.0:
			centre[ax] = b.get_center()[ax]
		else:
			var give := half[ax] * 0.5
			centre[ax] = clampf(centre[ax], b.position[ax] + half[ax] - give, b.end[ax] - half[ax] + give)


func _refresh() -> void:
	_list_tiles()
	if view != null:
		view.queue_redraw()
		over.queue_redraw()


# ------------------------------------------------------------------------------------------------------------- the tiles
## the painted level for this zoom: the coarsest whose pixel is no bigger than a screen pixel and a half
func level_now() -> int:
	var cells: Array = src.get("cells")
	var lv := 0
	for k in cells.size():
		if float(cells[k]) <= mpp * 1.5:
			lv = k
	return lv


## the tiles of a level the window shows, inside the region
func _in_view(lv: int) -> Array:
	var out: Array = []
	var span := float((src.get("cells") as Array)[lv]) * Source.TILE
	var half := _size() * 0.5 * mpp
	var r := Rect2(centre - half, half * 2.0).intersection(_bounds())
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return out
	for j in range(floori(r.position.y / span), floori((r.end.y - 0.01) / span) + 1):
		for i in range(floori(r.position.x / span), floori((r.end.x - 0.01) / span) + 1):
			out.append(Vector3i(lv, i, j))
	return out


func _list_tiles() -> void:
	_want.clear()
	if src == null or (src.get("cells") as Array).is_empty():
		return
	_draw_n += 1
	var top := (src.get("cells") as Array).size() - 1
	var now := level_now()
	var c := centre
	for lv: int in ([top, now + 2, now] if now + 2 < top else [top, now] if now < top else [top]):
		var span := float((src.get("cells") as Array)[lv]) * Source.TILE
		var ks := _in_view(lv)
		ks.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
			return (Vector2(a.y + 0.5, a.z + 0.5) * span).distance_squared_to(c) < (Vector2(b.y + 0.5, b.z + 0.5) * span).distance_squared_to(c))
		for k: Vector3i in ks:
			if _tiles.has(k):
				(_tiles[k] as Array)[1] = _draw_n
			else:
				_want.append(k)


func _work(k: Vector3i, s: RefCounted) -> void:
	var img: Image = null
	if not KWorkers.cancelled():
		img = s.paint(k.x, k.y, k.z)
	_mx.lock()
	_done.append([k, img, s])
	_mx.unlock()


func _process(dt: float) -> void:
	if not _busy.is_empty():
		_take_done()
	if not is_open:
		return
	while _busy.size() < TASKS and not _want.is_empty():
		var k: Vector3i = _want.pop_front()
		if not _tiles.has(k) and not _busy.has(k):
			_busy[k] = KWorkers.track(WorkerThreadPool.add_task(_work.bind(k, src), false, "region map tile"), "region map tile")
	_acc += dt
	if _acc >= 0.1:
		_acc = 0.0
		over.queue_redraw()


func _take_done() -> void:
	_mx.lock()
	var got := _done.slice(0, UPLOADS)
	_done = _done.slice(UPLOADS)
	_mx.unlock()
	for d: Array in got:
		KWorkers.join(int(_busy[d[0]]), "region map tile")
		_busy.erase(d[0])
		if d[1] != null and d[2] == src:
			_tiles[d[0]] = [ImageTexture.create_from_image(d[1]), _draw_n]
	if got.is_empty():
		return
	if _tiles.size() > CAP:
		var ks := _tiles.keys()
		ks.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return int((_tiles[a] as Array)[1]) < int((_tiles[b] as Array)[1]))
		for q in ks.size() - CAP:
			if int((_tiles[ks[q]] as Array)[1]) != _draw_n:
				_tiles.erase(ks[q])
	if view != null:
		view.queue_redraw()


func _drop_tiles() -> void:
	_tiles.clear()
	_want.clear()


## whether the view has every tile it asks for (a test, a picture)
func settled() -> bool:
	return is_open and _want.is_empty() and _busy.is_empty()


# ------------------------------------------------------------------------------------------------------------- drawing
func _draw_view() -> void:
	if src == null:
		return
	var s := _size()
	view.draw_rect(Rect2(Vector2.ZERO, s), Color(0.055, 0.065, 0.075), true)
	var bd: Array = src.call("backdrop")
	if not bd.is_empty():
		var f: Array = bd[1]
		var a := to_screen(Vector2(float(f[0]), float(f[2])))
		view.draw_texture_rect(bd[0], Rect2(a, to_screen(Vector2(float(f[1]), float(f[3]))) - a), false)
	var cells: Array = src.get("cells")
	if not cells.is_empty():
		var now := level_now()
		for lv in range(cells.size() - 1, now - 1, -1):
			var span := float(cells[lv]) * Source.TILE
			for k: Vector3i in _in_view(lv):
				if _tiles.has(k):
					# to whole pixels: no seam between neighbours
					var p0 := to_screen(Vector2(k.y, k.z) * span).round()
					var p1 := to_screen(Vector2(k.y + 1, k.z + 1) * span).round()
					view.draw_texture_rect((_tiles[k] as Array)[0], Rect2(p0, p1 - p0), false)
		# the tiles run past the region's edge
		var b0 := to_screen(_bounds().position)
		var b1 := to_screen(_bounds().end)
		var dark := Color(0.055, 0.065, 0.075)
		for r: Rect2 in [Rect2(0, 0, s.x, b0.y), Rect2(0, b1.y, s.x, s.y - b1.y), Rect2(0, 0, b0.x, s.y), Rect2(b1.x, 0, s.x - b1.x, s.y)]:
			if r.size.x > 0.0 and r.size.y > 0.0:
				view.draw_rect(r, dark, true)
	_draw_plans()
	_draw_lines()
	_draw_records()
	_draw_names()


func _window() -> Rect2:
	var half := _size() * 0.5 * mpp
	return Rect2(centre - half, half * 2.0)


## lines and plans are drawn in metres about the view's centre (32-bit points 300 km out step by 3 cm)
func _draw_lines() -> void:
	var win := _window().grow(20.0 * mpp)
	for L: Dictionary in _lines:
		if mpp > float(L["from"]) or not win.intersects((L["box"] as Rect2).grow(1.0)):
			continue
		var pts: PackedVector2Array
		for q: Array in L["lods"]:
			if mpp >= float(q[0]):
				pts = q[1]
		view.draw_set_transform(_size() * 0.5 - centre / mpp, 0.0, Vector2.ONE / mpp)
		view.draw_polyline(pts, L["col"], float(L["w"]) * mpp)
	view.draw_set_transform(Vector2.ZERO)


func _draw_plans() -> void:
	if mpp > PLAN_MPP:
		return
	var win := _window()
	for k in _plans.size():
		if not win.intersects((_plans[k] as Dictionary)["box"]):
			continue
		if not _meshes.has(k):
			_meshes[k] = _plan_mesh(_plans[k])
		var m: Array = _meshes[k]
		if m[0] != null:
			view.draw_set_transform(to_screen(m[1]), 0.0, Vector2.ONE / mpp)
			view.draw_mesh(m[0], null)
	view.draw_set_transform(Vector2.ZERO)


## a town's ways and its buildings' footprints (an edge round each) as one flat mesh about its box's middle
func _plan_mesh(row: Dictionary) -> Array:
	var P: Dictionary = (row["make"] as Callable).call()
	var o := (row["box"] as Rect2).get_center()
	var V := PackedVector2Array()
	var C := PackedColorArray()
	var quad := func(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
		V.append_array([a, b, c, a, c, d])
		C.append_array([col, col, col, col, col, col])
	for w: Array in P["ways"]:
		var pts: PackedVector2Array = w[1]
		for i in pts.size() - 1:
			var a := pts[i] - o
			var b := pts[i + 1] - o
			var side := (b - a).orthogonal().normalized() * maxf(float(w[0]), 2.0) * 0.5
			var on := (b - a).normalized() * minf(1.0, side.length())
			quad.call(a + side - on, b + side + on, b - side + on, a - side - on, Color(0.83, 0.75, 0.58))
	for grow: Array in [[0.6, Color(0.24, 0.17, 0.12)], [0.0, Color(0.72, 0.50, 0.36)]]:
		for l: Array in P["lots"]:
			var c := cos(float(l[4]))
			var s := sin(float(l[4]))
			var ux := Vector2(c, -s) * (float(l[2]) * 0.5 + float(grow[0]))
			var uz := Vector2(s, c) * (float(l[3]) * 0.5 + float(grow[0]))
			var p := Vector2(float(l[0]), float(l[1])) - o
			quad.call(p - ux - uz, p + ux - uz, p + ux + uz, p - ux + uz, grow[1])
	if V.is_empty():
		return [null, o]
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_COLOR] = C
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return [mesh, o]


## a minimap's own records at this zoom (KratorMinimap._draw's kinds)
func _draw_records() -> void:
	var win := _window()
	for r_v: Variant in src.call("records"):
		var r: Dictionary = r_v
		var col: Color = r.get("col", Color(0.604, 0.565, 0.502, 0.9))
		match str(r.get("kind", "")):
			"rect":
				var rc: Array = r["rect"]
				var a := to_screen(Vector2(float(rc[0]), float(rc[2])))
				view.draw_rect(Rect2(a, (to_screen(Vector2(float(rc[1]), float(rc[3]))) - a).max(Vector2(1.5, 1.5))), col, true)
			"disc":
				if win.grow(float(r["r"])).has_point(Vector2(float(r["x"]), float(r["z"]))):
					view.draw_circle(to_screen(Vector2(float(r["x"]), float(r["z"]))), maxf(float(r["r"]) / mpp, 2.2), col)
			"strip":
				view.draw_line(to_screen(Vector2(float(r["a"][0]), float(r["a"][1]))), to_screen(Vector2(float(r["b"][0]), float(r["b"][1]))), col, maxf(float(r["w"]) / mpp, 1.2))
			"obb":
				var at := Vector2(float(r["x"]), float(r["z"]))
				var hx := float(r["hx"])
				var hz := float(r["hz"])
				if win.grow(hx + hz).has_point(at):
					var ux := Vector2(cos(float(r["ry"])), -sin(float(r["ry"]))) * maxf(hx, mpp * 0.7)
					var uz := Vector2(sin(float(r["ry"])), cos(float(r["ry"]))) * maxf(hz, mpp * 0.7)
					view.draw_colored_polygon(PackedVector2Array([to_screen(at - ux - uz), to_screen(at + ux - uz), to_screen(at + ux + uz), to_screen(at - ux + uz)]), col)
			"poly":
				var pl := PackedVector2Array()
				for q: Variant in r["pts"]:
					pl.append(to_screen(Vector2(float(q[0]), float(q[1]))))
				if pl.size() >= 3 and not Geometry2D.triangulate_polygon(pl).is_empty():
					view.draw_colored_polygon(pl, col)
			"label":
				_word(str(r.get("text", "")), to_screen(Vector2(float(r["x"]), float(r["z"]))), 13, r.get("text_col", Color(0.96, 0.92, 0.82)))


func _word(t: String, at: Vector2, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := at - Vector2(w * 0.5, 0.0)
	view.draw_string_outline(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0.04, 0.04, 0.05, 0.85))
	view.draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## the places' dots and names, the greater first; a name that would lie on another is left out until the map is nearer
func _draw_names() -> void:
	var font := ThemeDB.fallback_font
	var taken: Array[Rect2] = [Rect2(0.0, 0.0, _size().x, 58.0)]
	var scr := Rect2(Vector2.ZERO, _size()).grow(40.0)
	for P: Dictionary in _places:
		var rank := clampi(int(P["rank"]), 0, RANK_MPP.size() - 1)
		var at := to_screen(P["p"])
		if mpp > float(RANK_MPP[rank]) or not scr.has_point(at):
			continue
		var r := 5.0 - rank * 0.7
		view.draw_circle(at, r + 1.5, Color(0.05, 0.04, 0.04, 0.9))
		view.draw_circle(at, r, P["col"])
		var fs := 17 - rank * 2
		var w := font.get_string_size(str(P["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		for dy: float in [-r - 6.0, r + fs + 2.0]:
			var box := Rect2(at.x - w * 0.5 - 3.0, at.y + dy - fs, w + 6.0, fs + 5.0)
			if not taken.any(func(o: Rect2) -> bool: return o.intersects(box)):
				taken.append(box)
				_word(str(P["name"]), at + Vector2(0.0, dy), fs, (P["col"] as Color).lerp(Color(1.0, 0.97, 0.9), 0.55))
				break
	# the rivers' names, each once, where its line passes nearest the middle of the view
	if mpp > 60.0:
		return
	var win := _window().grow(-30.0 * mpp)
	for L: Dictionary in _lines:
		if str(L["name"]) == "" or mpp > float(L["from"]) or not win.intersects((L["box"] as Rect2).grow(1.0)):
			continue
		var best := Vector2.INF
		var bd := INF
		for q: Vector2 in ((L["lods"] as Array)[2] as Array)[1] if mpp > 6.0 else ((L["lods"] as Array)[1] as Array)[1]:
			if win.has_point(q) and q.distance_squared_to(centre) < bd:
				bd = q.distance_squared_to(centre)
				best = q
		if best.x == INF:
			continue
		var s := to_screen(best) + Vector2(0.0, -5.0)
		var lw := font.get_string_size(str(L["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var lb := Rect2(s.x - lw * 0.5 - 4.0, s.y - 12.0, lw + 8.0, 16.0)
		if not taken.any(func(o: Rect2) -> bool: return o.intersects(lb)):
			taken.append(lb)
			_word(str(L["name"]), s, 12, (L["col"] as Color).lerp(Color.WHITE, 0.45))


static func nice_m(raw: float) -> float:
	var e := pow(10.0, floorf(log(maxf(raw, 1.0)) / log(10.0)))
	return e * (5.0 if raw / e >= 5.0 else (2.0 if raw / e >= 2.0 else 1.0))


func _draw_over() -> void:
	if src == null:
		return
	var font := ThemeDB.fallback_font
	var way: PackedVector2Array = src.call("route")
	if way.size() >= 2:
		var sp := PackedVector2Array()
		for p in way:
			sp.append(to_screen(p))
		over.draw_polyline(sp, Color(0.05, 0.04, 0.03, 0.7), 5.0)
		over.draw_polyline(sp, Color(1.0, 0.86, 0.38), 2.4)
		var e := sp[sp.size() - 1]
		over.draw_circle(e, 7.0, Color(0.05, 0.04, 0.03, 0.8))
		over.draw_arc(e, 5.0, 0.0, TAU, 20, Color(1.0, 0.86, 0.38), 2.5)
	for d_v: Variant in src.call("dots"):
		var d: Dictionary = d_v
		over.draw_circle(to_screen(Vector2(float(d.get("x", 0.0)), float(d.get("z", 0.0)))), float(d.get("r", 2.6)) + 1.0, d.get("col", GOLD))
	var v: Array = src.call("viewer")
	if not v.is_empty():
		var at := to_screen(v[0])
		var f: Vector2 = (v[1] as Vector2).normalized()
		if f.length() > 0.5:
			over.draw_colored_polygon(PackedVector2Array([at, at + f.rotated(-0.45) * 30.0, at + f * 34.0, at + f.rotated(0.45) * 30.0]), Color(0.42, 0.86, 1.0, 0.35))
		over.draw_circle(at, 7.0, Color(0.05, 0.07, 0.09, 0.95))
		over.draw_circle(at, 5.0, Color(0.48, 0.92, 1.0))
	# the scale, and what is under the cursor
	var s := _size()
	var bar := nice_m(mpp * 220.0)
	var bw := bar / mpp
	var bx := s.x - bw - 24.0
	var by := s.y - 22.0
	over.draw_rect(Rect2(bx - 10.0, by - 22.0, bw + 20.0, 32.0), INK, true)
	over.draw_line(Vector2(bx, by), Vector2(bx + bw, by), GOLD, 2.0)
	over.draw_line(Vector2(bx, by - 5.0), Vector2(bx, by + 1.0), GOLD, 2.0)
	over.draw_line(Vector2(bx + bw, by - 5.0), Vector2(bx + bw, by + 1.0), GOLD, 2.0)
	over.draw_string(font, Vector2(bx, by - 7.0), "%d km" % int(bar / 1000.0) if bar >= 1000.0 else "%d m" % int(bar), HORIZONTAL_ALIGNMENT_CENTER, bw, 12, GOLD)
	if _mouse.x != INF:
		var w := to_world(_mouse)
		var t := str(_over_place.get("name", "")) if not _over_place.is_empty() else "x %.0f, z %.0f" % [w.x, w.y]
		over.draw_rect(Rect2(14.0, s.y - 38.0, font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20.0, 26.0), INK, true)
		over.draw_string(font, Vector2(24.0, s.y - 20.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.91, 0.80))


# ------------------------------------------------------------------------------------------------------------- input
func _unhandled_key_input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo or is_open:
		return
	if _is_map_key(k) and open_map():
		get_viewport().set_input_as_handled()


## open, M and Esc close it before anything else reads them (a scene's Esc shuts its own panels)
func _input(ev: InputEvent) -> void:
	if not is_open:
		return
	var k := ev as InputEventKey
	if k != null and k.pressed and not k.echo and (_is_map_key(k) or k.keycode == KEY_ESCAPE):
		close_map()
		get_viewport().set_input_as_handled()


## M, plain (the player's own key where kinput.gd's k_map is bound to another)
static func _is_map_key(k: InputEventKey) -> bool:
	if k.shift_pressed or k.ctrl_pressed or k.alt_pressed or k.meta_pressed:
		return false
	if InputMap.has_action("k_map"):
		return k.is_action("k_map")
	return k.keycode == KEY_M


func place_at(p: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd := 13.0
	for P: Dictionary in _places:
		if mpp <= float(RANK_MPP[clampi(int(P["rank"]), 0, RANK_MPP.size() - 1)]):
			var d := to_screen(P["p"]).distance_to(p)
			if d < bd:
				bd = d
				best = P
	return best


func click_at(p: Vector2, shift := false) -> void:
	var w := to_world(p)
	if not _bounds().has_point(w):
		return
	var r: Dictionary = src.call("click", w, shift, place_at(p))
	last_say = str(r.get("say", ""))
	_say.text = last_say
	if bool(r.get("close", false)):
		close_map()
		return
	_places = src.call("places")       # (a pin may have been dropped)
	_places.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["rank"]) < int(b["rank"]))
	_refresh()


func _on_gui(ev: InputEvent) -> void:
	var mb := ev as InputEventMouseButton
	if mb != null:
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if mb.pressed:
				zoom_at(mb.position, 1.25 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8)
		elif mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if mb.pressed and _press_btn == 0:
				_press_btn = mb.button_index
				_press = mb.position
				_dragged = false
			elif not mb.pressed and mb.button_index == _press_btn:
				var was_click := not _dragged and _press.x != INF
				_press_btn = 0
				_press = Vector2.INF
				# the party's own "go there" is the right button on the ground, so either sends it
				if was_click and (mb.button_index == MOUSE_BUTTON_LEFT or (mb.button_index == MOUSE_BUTTON_RIGHT and bool(src.call("is_game")))):
					click_at(mb.position, mb.shift_pressed)
		view.accept_event()
		return
	var mm := ev as InputEventMouseMotion
	if mm != null:
		_mouse = mm.position
		if _press.x != INF:
			if not _dragged and mm.position.distance_to(_press) > CLICK_PX:
				_dragged = true
				pan_px(mm.position - _press)
			elif _dragged:
				pan_px(mm.relative)
		_over_place = place_at(mm.position)
		over.queue_redraw()
		view.accept_event()


# ------------------------------------------------------------------------------------------------------------- the frame
func _build() -> void:
	view = Control.new()
	view.name = "Map"
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_STOP
	view.clip_contents = true
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.draw.connect(_draw_view)
	view.gui_input.connect(_on_gui)
	view.resized.connect(func() -> void:
		if is_open:
			mpp = minf(mpp, fit_mpp())
			_hold()
			_refresh())
	view.mouse_exited.connect(func() -> void:
		_mouse = Vector2.INF
		over.queue_redraw())
	add_child(view)
	over = Control.new()
	over.name = "Over"
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.draw.connect(_draw_over)
	add_child(over)
	var bar := PanelContainer.new()
	bar.name = "Bar"
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = INK
	sb.border_color = Color(0.44, 0.31, 0.21, 0.9)
	sb.border_width_bottom = 1
	sb.content_margin_left = 16.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 7.0
	sb.content_margin_bottom = 7.0
	bar.add_theme_stylebox_override("panel", sb)
	add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	bar.add_child(row)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	_title = _label(words, 16, GOLD)
	_hint = _label(words, 12, Color(0.80, 0.75, 0.64))
	_say = _label(row, 14, Color(1.0, 0.90, 0.55))
	for b: Array in [["Whole region", "The widest view", whole], ["Find me", "The map on the camera or the party", here],
			["−", "Zoom out (wheel)", func() -> void: zoom_at(_size() * 0.5, 0.64)], ["+", "Zoom in (wheel)", func() -> void: zoom_at(_size() * 0.5, 1.5625)],
			["Close (M)", "Close the map (M or Esc)", close_map]]:
		var bt := Button.new()
		bt.text = b[0]
		bt.tooltip_text = b[1]
		bt.focus_mode = Control.FOCUS_NONE
		bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bt.custom_minimum_size.x = 34.0
		bt.pressed.connect(b[2])
		row.add_child(bt)


func _label(parent: Control, size: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(l)
	return l
