extends RefCounted
## WHAT THE REGION MAP SHOWS (krator/region_map.gd, the full-screen map on M), and what a click on it does. This base is any
## KratorHostUI scene's own minimap at full size: its frame, its picture and its records (every building sharp at every zoom), a
## click handed to the host as a click on the minimap is. A scene with more to show gives its own from
##   func region_map_source() -> RefCounted
## (krator/region_map_ground.gd: a ground painted at every level; xanadu/xa_region_map.gd: the open world;
## xsphere/xs_region_map.gd: the sphere and its party).
##
## TWO MODES. In dev mode a click moves the camera, as on the minimap. In game (party) mode the map is only looked at, and a click
## sends the party there: nothing here moves the camera, drops a pin or changes the world.

const TILE := 128                        # a painted tile's pixels a side

var title := "MAP"
var bounds := Rect2()                    # the whole region, world metres (x, z): the widest view
var cells: Array = []                    # the painted levels, metres a pixel, finest first ([]: nothing is painted, backdrop only)
var min_mpp := 0.1                       # the nearest view, metres a screen pixel
var ui: Node = null                      # the KratorHostUI, when there is one
var game_fn := Callable()                # () -> bool: the scene is in game (party) mode; none: always dev
var go_fn := Callable()                  # (Vector2) -> String: game mode's click, the party sent there; what to say of it
var viewer_fn := Callable()              # () -> [Vector2 at, Vector2 heading]: who the map's marker is
var route_fn := Callable()               # () -> PackedVector2Array: the way the party is on, from it to its end


## a KratorHostUI's minimap as a source, or null when it has nothing on it
static func from_ui(p_ui: Node) -> RefCounted:
	var mm: KratorMinimap = p_ui.get("minimap") if p_ui != null else null
	if mm == null or (mm.relief_tex == null and mm.relief_img == null and mm.records.is_empty()):
		return null
	var s: RefCounted = (load("res://krator/region_map_source.gd") as GDScript).new()
	s.set("ui", p_ui)
	return s


func minimap() -> KratorMinimap:
	return ui.get("minimap") if ui != null and is_instance_valid(ui) else null


## read once each time the map opens, on the main thread
func prepare() -> void:
	var mm := minimap()
	if mm == null:
		return
	var f: Array = mm.base_frame
	bounds = Rect2(float(f[0]), float(f[2]), float(f[1]) - float(f[0]), float(f[3]) - float(f[2]))
	if ui.get("minimap_title") != null:
		title = str((ui.get("minimap_title") as Label).text)


func is_game() -> bool:
	return bool(game_fn.call()) if game_fn.is_valid() else false


func viewer() -> Array:
	if viewer_fn.is_valid():
		return viewer_fn.call()
	var mm := minimap()
	return [mm.viewer_xz, mm.viewer_dir] if mm != null and mm.has_viewer else []


func route() -> PackedVector2Array:
	return route_fn.call() if route_fn.is_valid() else PackedVector2Array()


## a picture under everything: [Texture2D, [x0, x1, z0, z1]] or []
func backdrop() -> Array:
	var mm := minimap()
	return [mm.relief_tex, mm.relief_frame] if mm != null and mm.relief_tex != null else []


## the minimap's records, in its order (KratorMinimap.ordered_records)
func records() -> Array:
	var mm := minimap()
	return mm.ordered_records() if mm != null else []


## [{x, z, col, r}]: what moves (caravans, raiders)
func dots() -> Array:
	var mm := minimap()
	return mm.dynamic_dots if mm != null else []


## named places: [{p: Vector2, name, rank (0 the first named, from the widest view), col, view (the host's own, or {})}]
func places() -> Array:
	return []


## rivers and roads: [{name, col, w (pixels), from (mpp it is drawn under), box: Rect2, lods: [[mpp from, PackedVector2Array]]}]
func lines() -> Array:
	return []


## towns' plans: [{name, box: Rect2, make: Callable -> {lots: [[x, z, w, d, yaw]], ways: [[w, PackedVector2Array]]}}], world metres
func plans() -> Array:
	return []


## a tile of level lv (cells[lv]) at (i, j): TILE x TILE pixels from (i, j) * cells[lv] * TILE. Called on a worker: read only
func paint(_lv: int, _i: int, _j: int) -> Image:
	return null


## the mode's words under the title
func hint() -> String:
	if is_game():
		return "PARTY   Click: send the party there   ·   Drag: look about   ·   Wheel: zoom"
	return "DEV   Click: move the camera there   ·   Shift+click: walk there   ·   Drag: look about   ·   Wheel: zoom"


## a click at xz (on `place`, a places() row, or {}) -> {say, close}: what to tell, and whether the map is done with
func click(xz: Vector2, shift: bool, place: Dictionary) -> Dictionary:
	if is_game():
		return {"say": str(go_fn.call(place.get("p", xz))) if go_fn.is_valid() else "The party cannot be sent from here", "close": false}
	return dev_click(xz, shift, place)


func dev_click(xz: Vector2, shift: bool, _place: Dictionary) -> Dictionary:
	if ui == null:
		return {"say": "", "close": false}
	ui.emit_signal("minimap_picked", xz, shift, {})
	return {"say": "", "close": true}


# ------------------------------------------------------------------------------------------------------------- the painter
## the land's colours by how high it stands between the region's low and high ground (t 0..1)
const RAMP := [Color(0.30, 0.42, 0.25), Color(0.47, 0.53, 0.32), Color(0.68, 0.61, 0.43), Color(0.56, 0.48, 0.41), Color(0.82, 0.81, 0.80)]
const WATER := Color(0.17, 0.35, 0.49)


static func ramp(t: float) -> Color:
	var f := clampf(t, 0.0, 1.0) * 4.0
	var k := mini(int(f), 3)
	return (RAMP[k] as Color).lerp(RAMP[k + 1], f - k)


## a tile's picture from its heights: H is (TILE + 2) a side, a sample past each edge; W 1 where water lies. Lit from the
## north-west, contour lines at the nearer levels. Pure
static func shade(H: PackedFloat32Array, W: PackedByteArray, cell: float, lo: float, hi: float) -> Image:
	var n := TILE
	var nb := n + 2
	var bytes := PackedByteArray()
	bytes.resize(n * n * 3)
	var k := 1.0 / maxf(hi - lo, 1.0)
	var lit := 0.55 * (1.0 + 0.35 * maxf(0.0, log(cell / 16.0) / log(2.0))) / (2.0 * cell)
	var gap := 0.0
	for c: Array in [[2.0, 5.0], [8.0, 20.0], [32.0, 100.0], [64.0, 250.0]]:
		if cell <= float(c[0]):
			gap = c[1]
			break
	var wr := int(WATER.r * 255.0)
	var wg := int(WATER.g * 255.0)
	var wb := int(WATER.b * 255.0)
	# the ramp read from a table: a Color made a pixel is most of a tile's time
	var tab := PackedFloat32Array()
	for q in 257:
		var rc := ramp(float(q) / 256.0)
		tab.append_array([rc.r * 255.0, rc.g * 255.0, rc.b * 255.0])
	for j in n:
		for i in n:
			var o := (j + 1) * nb + i + 1
			var b := (j * n + i) * 3
			if W[j * n + i] == 1:
				bytes[b] = wr
				bytes[b + 1] = wg
				bytes[b + 2] = wb
				continue
			var h := H[o]
			var s := clampf(1.0 + (H[o + 1] - H[o - 1] + H[o + nb] - H[o - nb]) * lit, 0.5, 1.32)
			if gap > 0.0:
				var f := floori(h / gap)
				if f != floori(H[o + 1] / gap) or f != floori(H[o + nb] / gap):
					s *= 0.84
			var q := clampi(int((h - lo) * k * 256.0), 0, 256) * 3
			bytes[b] = mini(int(tab[q] * s), 255)
			bytes[b + 1] = mini(int(tab[q + 1] * s), 255)
			bytes[b + 2] = mini(int(tab[q + 2] * s), 255)
	return Image.create_from_data(n, n, false, Image.FORMAT_RGB8, bytes)


## a line's points thinned to one every `step` metres (its ends kept)
static func thin(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var out := PackedVector2Array([pts[0]])
	var last := pts[0]
	var s2 := step * step
	for k in range(1, pts.size() - 1):
		if pts[k].distance_squared_to(last) >= s2:
			last = pts[k]
			out.append(last)
	out.append(pts[pts.size() - 1])
	return out


## a lines() row: the whole line, and thinner ones for the wider views
static func line_row(nm: String, pts: PackedVector2Array, col: Color, w: float, from: float) -> Dictionary:
	var box := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		box = box.expand(p)
	var a := thin(pts, 60.0)
	var b := thin(a, 400.0)
	return {"name": nm, "col": col, "w": w, "from": from, "box": box, "lods": [[0.0, pts], [8.0, a], [50.0, b]]}


## a laid town (its lots and ways, town metres) carried by xf into the world, for a plans() row's `make`
static func laid_plan(laid: Dictionary, xf: Transform3D) -> Dictionary:
	var turn := atan2(-xf.basis.x.z, xf.basis.x.x)
	var lots: Array = []
	for l_v: Variant in (laid.get("lots", []) as Array):
		var l: Dictionary = l_v
		var p := xf * Vector3(float(l["x"]), 0.0, float(l["z"]))
		lots.append([p.x, p.z, float(l.get("w", 8.0)), float(l.get("d", 8.0)), float(l.get("ry", 0.0)) + turn])
	var ways: Array = []
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts := PackedVector2Array()
		for q_v: Variant in (w.get("pts", []) as Array):
			var q := xf * Vector3(float((q_v as Array)[0]), 0.0, float((q_v as Array)[1]))
			pts.append(Vector2(q.x, q.z))
		if pts.size() >= 2:
			ways.append([float(w.get("w", 4.0)), thin(pts, 5.0)])
	return {"lots": lots, "ways": ways}


## a name up to its first bracket, dash or colon
static func short_name(s: String) -> String:
	for sep: String in [" (", " — ", ":"]:
		s = s.get_slice(sep, 0)
	return s.strip_edges()
