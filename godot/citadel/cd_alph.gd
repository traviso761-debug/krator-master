extends RefCounted
## THE RIVER ALPH ON THE WALLS OF THE LONG PASSAGE (2026-12-27; the critic: "No mural, painted garden, heaven or beast"; and of the passage: "the inside of a clay pot, 120 m long"). Both
## walls are painted from the tiles up to where the vault springs, for all of the hundred and twenty-two metres, each wall one bank: whoever walks from the garden to the Chasm goes down the
## river of the Decree, line by line, from where it rises, past gardens bright with rills and walls and towers girdled round, through forests ancient as the hills, by the place where the
## woman wails, into the caverns, and to the sea that has no sun. By then there is so little light that one sees of the picture what is silver.
##
## The ground (sky, hills, meadow, river, rock) is worked out by shaders/cd_alph.gdshader, and `river` here is the same line. What stands on it comes off one sheet
## (tools/make_mural.py -> data/art/tr_mural.webp and .json): what must be where is written down (SOUTH, NORTH); between, by lot, the trees and flowers of the country one is passing.
## Nobody shows a face. Where a door or a hollow has been broken through later, the picture stops at its frame.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")

const FOOT := 1.42              # the head of the tiles
const TOP := 4.2                # the foot of the vault
const X0 := -61.0
const X1 := 61.0
const LIST := "res://citadel/data/art/tr_mural.json"

## figure, how far along, where it stands (a height; or "far" beyond the water, "near" on this side, "on" it, "back" at the meadow's end, "roof" from above; and so much higher),
## how large, and whether it goes with the river (1) or against it (-1)
const SOUTH := [
	["spring", -59.0, "on", -0.03, 1.12, 1], ["azure", -60.4, "back", 0.0, 0.86, 1], ["grazing", -57.4, "far", 0.10, 0.80, 1], ["cloud2", -57.9, "", 3.86, 1.0, 1], ["great", -54.6, "far", 0.04, 1.05, 1], ["tent", -53.6, "far", 0.16, 0.92, 1],
	["wound", -51.4, "back", -0.08, 1.0, 1], ["kiosk", -49.9, "far", 0.10, 1.02, 1], ["wound", -48.5, "back", -0.06, 0.96, -1], ["lady2", -49.0, "near", 0.0, 0.94, 1], ["duck", -48.2, "on", 0.02, 1.0, 1], ["duck", -47.85, "on", -0.03, 0.8, 1],
	["lotus", -47.0, "on", -0.05, 1.0, 1], ["almond2", -46.2, "far", 0.06, 0.98, 1], ["damsel", -46.9, "far", 0.0, 1.06, 1], ["cloud", -47.6, "", 3.92, 1.0, 1], ["lotus", -45.2, "on", 0.03, 0.8, -1], ["incense", -44.2, "far", 0.10, 1.05, 1],
	["gardener", -43.2, "far", 0.04, 1.0, 1], ["peach", -42.4, "far", 0.12, 1.0, 1], ["fisher", -41.6, "near", 0.0, 1.0, 1], ["dome", -39.7, "back", 0.0, 1.06, -1], ["cypress", -40.8, "far", 0.10, 0.92, 1], ["cypress", -38.6, "far", 0.12, 0.94, 1],
	["walkers", -39.6, "far", 0.02, 1.0, 1], ["mother", -43.95, "near", 0.0, 1.0, -1], ["cloud2", -40.9, "", 3.90, 0.9, 1], ["almond", -37.3, "far", 0.10, 1.0, -1], ["players", -36.4, "far", 0.03, 1.0, 1], ["plane", -35.4, "far", 0.10, 1.05, 1], ["howdah", -34.0, "far", 0.02, 0.98, 1],
	["city", -27.55, "back", -0.08, 1.0, -1], ["caravan", -28.2, "far", -0.02, 1.0, 1], ["porter", -26.7, "far", 0.00, 1.0, -1], ["rider", -26.1, "far", 0.0, 0.94, -1],
	["cloud", -27.0, "", 3.98, 1.1, 1], ["willow", -24.8, "far", 0.06, 1.0, 1], ["bridge", -23.3, "far", -0.02, 1.0, 1], ["yak", -23.6, "far", 0.27, 0.72, 1], ["porter2", -23.0, "far", 0.275, 0.86, 1], ["goats", -21.6, "far", 0.05, 1.0, -1], ["goats", -21.3, "far", 0.0, 0.8, 1],
	["tent2", -12.6, "far", 0.14, 0.92, 1], ["grazing2", -11.7, "far", 0.04, 0.84, -1], ["dragonfly", -13.6, "", 2.95, 0.95, 1], ["stag", -9.2, "near", 0.02, 0.92, 1], ["dragonfly2", -7.4, "", 2.70, 0.74, -1], ["duck", -5.2, "on", 0.0, 0.8, 1],
	["great", -4.6, "far", 0.05, 1.0, -1], ["gliding", 3.9, "", 3.35, 0.95, 1],
	["cliff", 8.3, "on", -0.10, 0.98, 1], ["burst", 9.75, "on", -0.02, 1.10, 1], ["cliff", 11.2, "on", -0.10, 0.98, -1], ["cedar2", 7.75, "", 3.02, 0.62, 1], ["cedarb", 11.9, "", 2.88, 0.72, -1], ["moon", 13.7, "", 3.42, 0.95, 1], ["wailing", 13.15, "far", 0.10, 1.22, 1],
	["cloud3", 15.0, "", 3.72, 1.0, 1], ["dragonfly", 16.3, "", 2.72, 0.74, 1],
	["hang", 24.2, "roof", 0.0, 1.0, 1], ["stand", 25.4, "far", 0.05, 1.0, 1], ["bats", 26.3, "", 3.10, 1.0, 1], ["hang2", 26.9, "roof", 0.0, 1.1, 1], ["boat", 28.4, "on", -0.05, 1.05, 1], ["hang", 30.2, "roof", 0.0, 1.1, -1], ["stand", 31.5, "far", 0.05, 0.9, -1],
	["fish", 32.6, "on", -0.08, 0.9, 1], ["hang2", 34.0, "roof", 0.0, 1.2, -1], ["bats", 35.2, "", 3.0, 0.9, -1], ["hang", 36.4, "roof", 0.0, 1.15, 1], ["boat", 37.4, "on", -0.05, 0.92, 1], ["stand", 38.4, "far", 0.05, 1.0, 1], ["hang2", 39.3, "roof", 0.0, 1.0, 1],
	["hang", 45.6, "roof", 0.0, 1.0, 1], ["boatd", 52.4, "", 2.16, 1.15, 1],
	["riderd2", 54.9, "", 2.50, 0.80, 1], ["riderd", 55.5, "", 2.52, 0.80, 1], ["riderd2", 56.1, "", 2.49, 0.80, 1], ["riderd2", 56.65, "", 2.52, 0.80, 1], ["riderd", 57.3, "", 2.50, 0.80, 1], ["riderd2", 57.85, "", 2.52, 0.80, 1], ["riderd2", 58.4, "", 2.49, 0.80, 1]]
const NORTH := [
	["almond2", -60.0, "back", 0.0, 0.9, 1], ["grazing", -58.4, "far", 0.12, 0.84, -1], ["grazing2", -57.7, "far", 0.03, 0.84, 1], ["cloud", -57.0, "", 3.88, 1.0, 1], ["tent", -56.2, "far", 0.14, 0.94, 1], ["fisher", -54.9, "near", 0.0, 0.96, 1], ["willow", -54.6, "far", 0.10, 1.0, 1],
	["apple", -49.5, "far", 0.08, 1.05, 1], ["lady", -49.0, "far", 0.02, 1.0, 1], ["almond", -47.9, "far", 0.12, 1.0, 1], ["duck", -48.3, "on", 0.0, 1.0, -1], ["lotus", -47.3, "on", 0.04, 1.0, 1], ["cloud2", -46.8, "", 3.92, 1.0, 1], ["players", -46.5, "far", 0.03, 1.0, 1], ["plane", -45.6, "far", 0.10, 1.05, -1],
	["porter2", -44.5, "far", 0.02, 1.0, 1], ["wound", -43.6, "far", 0.12, 0.98, 1], ["incense", -42.3, "far", 0.10, 1.0, -1],
	["cypress", -38.7, "far", 0.10, 0.94, 1], ["kiosk", -37.4, "far", 0.10, 1.0, 1], ["cypress", -36.1, "far", 0.10, 0.94, 1], ["walkers2", -36.9, "near", 0.0, 1.0, -1], ["lotus", -35.6, "on", 0.03, 1.0, 1], ["peach", -34.9, "far", 0.12, 1.0, -1], ["gardener", -34.1, "far", 0.02, 1.0, -1], ["almond2", -33.0, "far", 0.10, 1.0, 1], ["cloud", -34.2, "", 3.95, 1.1, 1],
	["wall2", -26.9, "back", -0.04, 1.0, 1], ["wall", -25.6, "back", -0.04, 1.0, 1], ["rider2", -26.8, "far", 0.0, 0.94, 1], ["rider", -26.2, "far", 0.05, 0.94, 1], ["howdah", -25.0, "far", -0.02, 1.0, 1], ["willow", -24.1, "far", 0.06, 0.96, -1], ["yak", -23.2, "far", 0.03, 0.92, 1], ["yak", -22.6, "far", -0.02, 0.92, 1], ["cloud2", -24.6, "", 3.95, 1.1, 1], ["tent2", -21.6, "far", 0.14, 0.94, 1],
	["great", -14.9, "far", 0.05, 1.05, 1], ["dragonfly2", -13.4, "", 2.92, 0.95, 1], ["goats", -10.6, "far", 0.06, 1.0, 1], ["goats", -10.2, "far", 0.0, 1.0, -1], ["goats", -9.9, "far", 0.08, 0.8, 1], ["dragonfly", -8.4, "", 2.66, 0.80, -1], ["stag", -6.9, "near", 0.02, 0.92, -1], ["duck", -4.8, "on", 0.0, 0.9, 1],
	["cliff", 7.4, "on", -0.10, 0.96, 1], ["cedarb", 6.8, "", 2.95, 0.70, 1], ["burst", 8.8, "on", -0.02, 1.04, 1], ["cliff", 10.2, "on", -0.10, 0.96, -1], ["cedar2", 10.8, "", 2.92, 0.70, 1], ["gliding", 11.7, "", 3.35, 0.9, 1], ["cloud3", 13.6, "", 3.90, 0.9, 1], ["cloud3", 16.0, "", 3.76, 1.0, 1],
	["hang2", 24.0, "roof", 0.0, 1.1, 1], ["boat", 24.9, "on", -0.05, 1.0, 1], ["hang", 26.0, "roof", 0.0, 1.0, 1], ["stand", 27.6, "far", 0.05, 1.0, 1], ["bats", 28.6, "", 3.05, 1.0, 1], ["hang", 29.7, "roof", 0.0, 1.15, -1], ["fish", 30.2, "on", -0.08, 1.0, 1], ["hang2", 32.2, "roof", 0.0, 1.2, 1], ["stand", 33.0, "far", 0.05, 0.9, -1],
	["boat", 34.6, "on", -0.05, 0.92, 1], ["hang", 35.6, "roof", 0.0, 1.1, 1], ["hang2", 41.6, "roof", 0.0, 1.1, 1], ["stand", 42.4, "far", 0.05, 1.0, 1], ["hang", 43.6, "roof", 0.0, 1.0, -1],
	["boatd", 49.6, "", 2.08, 1.10, 1], ["riderd", 53.0, "", 2.50, 0.78, 1], ["riderd2", 53.6, "", 2.52, 0.78, 1], ["riderd2", 54.2, "", 2.49, 0.78, 1], ["riderd", 54.8, "", 2.52, 0.78, 1], ["riderd2", 55.35, "", 2.50, 0.78, 1], ["riderd2", 55.9, "", 2.52, 0.78, 1]]
## the country one is passing: up to here; what grows; how far from tree to tree; how large
const LAND := [
	[0.10, ["azure", "almond2", "willow", "cypress2", "birch"], 1.5, 0.86], [0.235, ["cypress", "wound", "almond", "apple", "almond2", "peach", "incense", "plane", "cypress2", "ginkgo", "azure"], 0.82, 0.96], [0.355, ["cypress", "willow", "plane", "apple", "cypress2", "cane", "ginkgo", "maple"], 1.0, 0.92],
	[0.545, ["giant", "giant3", "giant2", "maple", "giant", "larch", "cedar", "giant2", "birch"], 0.66, 1.0], [0.695, ["cedar", "cedar2", "cedarb", "maple", "cedar", "larch"], 0.86, 0.96]]
const LOW := ["lupin", "penst", "aster", "daisy", "reeds", "poppy", "salvia", "treelily", "fireweed", "snow", "reeds"]
## (over these nothing is planted: how far to either side)
const BARE := {"kiosk": 0.62, "city": 1.95, "wall": 0.56, "wall2": 0.56, "dome": 0.62, "tent": 0.42, "tent2": 0.40, "damsel": 0.40, "bridge": 0.72, "spring": 0.62, "cliff": 0.48, "burst": 0.62, "wailing": 0.70, "howdah": 0.36, "caravan": 0.60, "great": 0.26, "rider": 0.28, "rider2": 0.28, "players": 0.34,
	"yak": 0.28, "walkers": 0.20, "walkers2": 0.20, "mother": 0.22, "lady2": 0.14, "moon": 0.30, "goats": 0.16, "grazing": 0.26, "grazing2": 0.26, "lady": 0.14, "gardener": 0.16}

static var _figs := {}
static var _walls := {}


static func figs() -> Dictionary:
	if _figs.is_empty():
		_figs = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	return _figs


## the same line as in the shader: the middle of the water, and half its breadth
static func river(x: float, north: bool) -> float:
	var s := (1.0 if north else 5.0) * 1.9
	return 1.90 + 0.22 * sin(x * 0.27 + s) + 0.12 * sin(x * 0.71 + s * 2.3) + 0.05 * sin(x * 1.63 + 1.0)


static func broad(x: float) -> float:
	return lerpf(0.050, 0.165, smoothstep(0.02, 0.62, far(x))) * smoothstep(0.012, 0.030, far(x))


static func far(x: float) -> float:
	return clampf((x - X0) / (X1 - X0), 0.0, 1.0)


static func _where(x: float, at: String, more: float, s: float, north: bool) -> float:
	match at:
		"far":
			return minf(river(x, north) + broad(x) * 1.2 + 0.045, 2.50) + more
		"near":
			return maxf(FOOT + 0.02, river(x, north) - broad(x) * 1.2 - 0.12) + more
		"on":
			return river(x, north) + more
		"back":
			return 2.42 + more
		"roof":
			return TOP - 0.79 * s + more
	return more


## how far x is past the nearest rib of the vault (they stand as cd_z_spine.gd has them)
static func _past_rib(x: float) -> float:
	if absf(x) < 19.5:
		var a := absf(x)
		var n := clampf(roundf((a - 2.5) / 4.125), 0.0, 4.0)
		return (a - 2.5 - 4.125 * n) * signf(x)
	var from := -61.0 if x < 0.0 else 20.2
	return x - from - 4.08 * clampf(roundf((x - from) / 4.08), 0.0, 10.0)


## everything on one wall: [figure, along, up, size, with the river or against it], those farthest off first
static func wall(north: bool) -> Array:
	if _walls.has(north):
		return _walls[north]
	var L: Array = []
	var bare: Array = []
	for q: Array in (NORTH if north else SOUTH):
		L.append([q[0], float(q[1]), _where(q[1], q[2], q[3], q[4], north), float(q[4]), float(q[5])])
		if BARE.has(q[0]):
			bare.append(Vector2(float(q[1]) - float(BARE[q[0]]) * float(q[4]), float(q[1]) + float(BARE[q[0]]) * float(q[4])))
	var r := RandomNumberGenerator.new()
	r.seed = 7201 if north else 7307
	var x := X0 + 0.8
	var last := ""
	while x < 24.0:
		var t := far(x)
		var land: Array = LAND[-1]
		for q: Array in LAND:
			if t < float(q[0]):
				land = q
				break
		if t > float(LAND[-1][0]):
			break
		for row in 2:      # (behind each a smaller one, farther up)
			var px := x + r.randf_range(-0.18, 0.18) + row * float(land[2]) * 0.5
			var kinds: Array = land[1]
			var nm: String = kinds[r.randi() % kinds.size()]
			if nm == last:
				nm = kinds[r.randi() % kinds.size()]
			last = nm
			var open := true
			for b: Vector2 in bare:
				if px > b.x and px < b.y:
					open = false
			if row == 0 and open:
				L.append([nm, px, r.randf_range(2.28, 2.50) if river(px, north) + broad(px) < 2.16 else 2.52, float(land[3]) * r.randf_range(0.84, 1.10), 1.0 if r.randf() < 0.5 else -1.0])
			elif row == 1 and r.randf() < 0.75:
				L.append([nm, px, r.randf_range(2.62, 2.92), float(land[3]) * r.randf_range(0.34, 0.50), 1.0 if r.randf() < 0.5 else -1.0])
		x += float(land[2]) * r.randf_range(0.8, 1.3)
	x = X0 + 1.4
	while x < 15.0:      # at the water's edge, on this side and on the other
		var y := river(x, north) - broad(x) * 1.2 - 0.10
		if y > FOOT - 0.05 and far(x) > 0.02:
			L.append([LOW[r.randi() % LOW.size()], x, r.randf_range(FOOT - 0.04, maxf(FOOT, y - 0.06)), r.randf_range(0.66, 1.06), 1.0 if r.randf() < 0.5 else -1.0])
		var over := river(x, north) + broad(x) * 1.2
		if over < 2.26 and r.randf() < 0.55:
			L.append([LOW[r.randi() % LOW.size()], x + r.randf_range(-0.2, 0.2), r.randf_range(over + 0.05, over + 0.30), r.randf_range(0.42, 0.70), 1.0 if r.randf() < 0.5 else -1.0])
		x += r.randf_range(0.20, 0.52)
	for q: Array in L:      # (no tree stands so that the foot of a rib sits on its top)
		if str(q[0]).begins_with("cypress") or str(q[0]) in ["plane", "great"]:
			var d := _past_rib(float(q[1]))
			if absf(d) < 0.44:
				q[1] = float(q[1]) - d + (0.46 if d >= 0.0 else -0.46)
	L.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) > float(b[2]))
	_walls[north] = L
	return L


## a stretch of it, from x0 to x1, put up in the frame of its wall. at: the frame's x of the zone's x 0 is -from * way; holes: what has been cut into the wall, in its frame
static func paint(k: Cd, key: String, from: float, way: float, x0: float, x1: float, holes: Array) -> int:
	var lo := minf((x0 - from) * way, (x1 - from) * way)
	var hi := maxf((x0 - from) * way, (x1 - from) * way)
	var boxes: Array = []
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for p in h:
			b = b.expand(p)
		boxes.append(b)
	var n := 0
	for q: Array in wall(way > 0.0):
		var f: Dictionary = figs()[q[0]]
		var s: float = q[3]
		var w := float(f["w"]) * s
		var h := float(f["h"]) * s
		var turned: bool = float(q[4]) * way < 0.0
		var left := (float(q[1]) - from) * way - (w - float(f["x"]) * s if turned else float(f["x"]) * s)
		var foot := float(q[2]) - float(f["y"]) * s
		var r := Rect2(left, foot, w, h).intersection(Rect2(lo, FOOT, hi - lo, TOP - FOOT))
		if r.size.x < 0.01 or r.size.y < 0.01:
			continue
		var u: Array = f["uv"]
		var W := w / float(u[2]) * (-1.0 if turned else 1.0)
		var H := h / float(u[3])
		var box := Rect2(Vector2((left + w if turned else left) - float(u[0]) * W, (float(u[1]) - 1.0) * H + foot + h), Vector2(W, H))
		var cuts: Array = []
		for i in holes.size():
			if (boxes[i] as Rect2).intersects(r):
				cuts.append(holes[i])
		for p: PackedVector2Array in Rooms.cut(Cd.rect2(r.position.x, r.position.y, r.end.x, r.end.y), cuts):
			k.plate(key, p, 0.0016, {"pic": true, "box": box})
			n += 1
	return n
