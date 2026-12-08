extends RefCounted
## Kōlḍ-Lōḍ, the Cold Lode (`smgxtultfq`, px 911,1665, ~4,800 m high tundra): the scene's layout as plain records
## (settlements/xanadu/WORKS-PLAN.md section 1; settlements/xanadu/GOLD-PROPS-SCOPE.md, the owner's answer 4).
##
## The record is one work camp of 950 laid as two camps: the adit camp (500) on the lode's outcrop and the mill camp (450)
## down the valley at the stream. The plan puts them 2-3 km apart; this scene brings them to about 0.95 km along the ore
## road (the adit camp's lane at z +495, the mill camp's at z -430) so both fit one 2.3 km heightfield and stay walkable.
## The valley falls north (-z), toward Strongwall (px 912,1640, 25 px north on the map, the scarp's flank between): the ore
## road leaves the mill camp by the north edge. The snowmelt stream rises in a tarn under the cirque (south-east) and runs
## down the valley's east side; the camps stand on its west bank.
##
## Everything here is data (no nodes): the heightfield (`height`), the stream's line, the road, the kit lots, the native
## pieces, the stations' places and the scatter (snow, dung-cake stacks, heaps), each placed by an integer hash of
## (world, index, salt), never from a draw order.

const WORLD_SALT := 911_1665
const CELL := 8.0
const GRID_N := 289
const HALF := 1152.0   # (GRID_N - 1) * CELL / 2

## the two camps' centres (for tests, POIs and the census)
const ADIT_CAMP := Vector2(-90.0, 510.0)
const MILL_CAMP := Vector2(30.0, -440.0)

## kit lots: [kit, key, x, z, ry, camp, role]; their footprints from the pack's json (w, d, h), the pad under each
const LOTS := [
	# the adit camp: three adits cut into the outcrop's foot, each its xa_mine_head (front north). Each pad is a cut: its back
	# edge (the kit's hill, local -z) on the heightfield's grid line z 600, the scarp rising straight from it (CUT_BACK), so
	# the kit's hill and the adit mouth in it read as the face of the outcrop, not a block standing out on the flat
	["xanadu", "xa_mine_head", -210.0, 590.0, PI, "adit", "adit_1"],
	["xanadu", "xa_mine_head", -120.0, 590.0, PI, "adit", "adit_2"],
	["xanadu", "xa_mine_head", -30.0, 590.0, PI, "adit", "adit_3"],
	["xanadu", "xa_sorting_shed", -120.0, 535.0, 0.0, "adit", "ore_shed"],
	["xanadu", "xa_mine_bunkhouse", -215.0, 460.0, 0.0, "adit", "bunkhouse"],
	["xanadu", "xa_mine_bunkhouse", -175.0, 456.0, 0.0, "adit", "bunkhouse"],
	["xanadu", "xa_mine_bunkhouse", -135.0, 460.0, 0.0, "adit", "bunkhouse"],
	["xanadu", "xa_poor_a", -85.0, 458.0, 0.0, "adit", "cookhouse"],
	["xanadu", "xa_wayside_shrine", -30.0, 470.0, 0.0, "adit", "miners_shrine"],
	# the mill camp, either side of its lane (x 40): the stamp mill on the stream (its wheel east), the works and stores west
	["xanadu", "xa_stamp_mill", 104.0, -430.0, 0.0, "mill", "stamp_mill"],
	["xanadu", "xa_smithy", 10.0, -360.0, PI * 0.5, "mill", "smithy"],
	["xanadu", "xa_granary", 10.0, -400.0, PI * 0.5, "mill", "stores"],
	["xanadu", "xa_workshop", 8.0, -440.0, PI * 0.5, "mill", "workshop"],
	["xanadu", "xa_warehouse", 2.0, -492.0, PI * 0.5, "mill", "stores"],
	["xanadu", "xa_mine_bunkhouse", -45.0, -375.0, PI * 0.5, "mill", "bunkhouse"],
	["xanadu", "xa_mine_bunkhouse", -45.0, -420.0, PI * 0.5, "mill", "bunkhouse"],
	["xanadu", "xa_poor_a", -45.0, -465.0, PI * 0.5, "mill", "cookhouse"],
	["xanadu", "xa_rich_a", -62.0, -318.0, PI * 0.5, "mill", "overseer"],
	["xanadu", "xa_wayside_shrine", 14.0, -318.0, PI * 0.5, "mill", "shrine"],
	["xanadu", "xa_corral", 72.0, -560.0, 0.0, "mill", "muleteers_corral"],
	["xanadu-citadel", "xa_fort_post", 8.0, -562.0, PI * 0.5, "mill", "tears_watch"],
	# the stream below the mill camp washes the tailings (head upstream, south)
	["xanadu", "xa_placer_sluice", 117.0, -640.0, PI, "mill", "placer_sluice"],
]

## the pack's footprints (godot/data/koldlod/kits/xanadu.glb.json; the citadel's from xanadu-marches)
const DIMS := {
	"xa_mine_head": Vector3(22.0, 9.0, 20.0), "xa_sorting_shed": Vector3(30.0, 5.5, 11.0), "xa_mine_bunkhouse": Vector3(22.0, 5.0, 9.0),
	"xa_poor_a": Vector3(18.0, 8.0, 16.0), "xa_wayside_shrine": Vector3(6.0, 4.0, 6.0), "xa_stamp_mill": Vector3(24.0, 13.0, 22.0),
	"xa_smithy": Vector3(20.0, 8.0, 16.0), "xa_granary": Vector3(16.0, 8.0, 16.0), "xa_workshop": Vector3(22.0, 8.0, 18.0),
	"xa_warehouse": Vector3(30.0, 11.0, 20.0), "xa_rich_a": Vector3(26.0, 19.0, 30.0), "xa_corral": Vector3(20.0, 1.4, 20.0),
	"xa_fort_post": Vector3(18.0, 12.0, 17.0), "xa_placer_sluice": Vector3(12.0, 3.0, 32.0),
}

## the kit pieces whose pad is cut into a slope: flat to the footprint's back edge (local -z) and no further, the raw slope
## rising over `CUT_BACK_M` behind it; the pad's level the front's (a cut, not a fill built up to the slope's middle)
const CUT_BACK := ["xa_mine_head"]
const CUT_BACK_M := 2.0
## the stamp mill's head race: a launder (flume) on trestles from an intake on the stream upstream (south) of the mill,
## down the stream's west bank and round the back of the mill onto the kit's own flume over its overshot wheel (the kit's
## flume: local x 8.5, its head at local z -11.0, its water's top 8.19 m over the lot). Fall 1:200
const LAUNDER_FALL := 0.005
const LAUNDER_BANK := 4.2          # the launder's line, m west of the stream's centre (the stream ribbon is at most 3 m)
const MILL_FLUME := Vector3(8.5, 8.19, -11.0)
const MILL_TAILRACE := [Vector2(8.5, -3.3), Vector2(8.5, 7.9)]   # the kit's tail race (local), out to its front edge

## native rubble huts (koldlod/kl_props.gd): [name, x, z, ry, w, d, camp]
const HUTS := [
	["TallyHouse", -62.0, 540.0, 0.0, 7.0, 5.6, "adit"],
	["SearchingHouse", 12.0, 548.0, 0.0, 6.0, 5.0, "adit"],
]

## the drainage adit (native: its portal in the outcrop, the bellows and the pump at its mouth)
const DRAIN_ADIT := Vector3(48.0, 0.0, 591.0)

## the stations (godot/data/stations/xanadu_gold/): id -> [x, z, ry, camp]
const STATIONS := {
	"xau_horse_whim_hoist": [96.0, 546.0, 0.0, "adit"],
	"xau_adit_ventilation_bellows": [39.0, 584.0, PI, "adit"],
	"xau_rag_and_chain_pump": [58.0, 584.0, PI, "adit"],
	"xau_stamp_battery_rig": [72.0, -474.0, 0.0, "mill"],
	"xau_arrastra": [74.0, -504.0, 0.0, "mill"],
	"xau_rocker_cradle": [100.0, -630.0, PI * 0.5, "mill"],
	"xau_long_tom": [100.0, -652.0, PI, "mill"],
}

## the ore road: the adit camp's lane, down the valley's west side, through the mill camp's lane, out north toward Strongwall
## (kept off the heightfield's grid lines, x a multiple of 8 m: a capsule walking exactly along a HeightMapShape3D's cell
## edge snags on it)
const ROAD := [
	Vector2(-235.0, 497.0), Vector2(-150.0, 495.0), Vector2(-60.0, 497.0), Vector2(10.0, 500.0), Vector2(42.0, 470.0),
	Vector2(46.0, 380.0), Vector2(52.0, 250.0), Vector2(46.0, 110.0), Vector2(42.0, -40.0), Vector2(38.0, -190.0),
	Vector2(42.0, -300.0), Vector2(42.0, -430.0), Vector2(42.0, -540.0), Vector2(36.0, -620.0), Vector2(28.0, -760.0),
	Vector2(14.0, -900.0), Vector2(4.0, -1020.0), Vector2(2.0, -1140.0),
]
## the adits' spur: from the lane up to the adits' mouths and the drainage adit
const ADIT_SPUR := [Vector2(-50.0, 497.0), Vector2(-41.0, 525.0), Vector2(-20.0, 558.0), Vector2(20.0, 566.0), Vector2(49.0, 578.0)]

var pads: Array = []      # {x, z, hw, hd, ry, y, m}
var _pads_ready := false


static func hash01(i: int, salt: int) -> float:
	var n: int = (i * 374761393 + salt * 668265263 + WORLD_SALT * 1442695041) & 0x7FFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
	return float((n ^ (n >> 16)) & 0xFFFFFF) / float(0x1000000)


static func _lat(ix: int, iz: int, salt: int) -> float:
	return hash01(ix * 7919 + iz * 104729, salt)


static func vnoise(x: float, z: float, salt: int) -> float:
	var ix := int(floor(x))
	var iz := int(floor(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := _lat(ix, iz, salt)
	var b := _lat(ix + 1, iz, salt)
	var c := _lat(ix, iz + 1, salt)
	var d := _lat(ix + 1, iz + 1, salt)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


## the stream's centre line (east side of the valley)
static func stream_x(z: float) -> float:
	return 150.0 + 30.0 * sin(z / 260.0)


static func tarn_centre() -> Vector2:
	return Vector2(stream_x(720.0) + 10.0, 720.0)


## the valley floor's level along the valley (falls north, 0.14)
static func floor_y(z: float) -> float:
	return 4750.0 + z * 0.14


## the lode's outcrop: a scarp across the valley's west half, its foot at scarp_z(x)
static func scarp_z(x: float) -> float:
	return 592.0 + 4.0 * sin(x / 60.0)


static func raw_h(x: float, z: float) -> float:
	var xs := stream_x(z)
	var d := absf(x - (xs - 110.0))
	var y := floor_y(z)
	# the valley's sides: a gentle cross slope over the floor, then the walls (the west wall the higher)
	y += d * 0.035
	var wall := smoothstep(240.0, 980.0, d)
	y += pow(wall, 1.25) * (430.0 if x < xs else 360.0)
	# crags and gullies on the walls (ridged noise, only where the wall rises)
	var rid := 1.0 - absf(vnoise(x / 70.0, z / 55.0, 16) * 2.0 - 1.0)
	y += wall * (rid * rid * 34.0 + (vnoise(x / 23.0, z / 19.0, 17) - 0.5) * 14.0)
	# the cirque at the head (south)
	y += pow(smoothstep(640.0, 1150.0, z), 1.4) * 300.0
	# the lode's outcrop (west of the stream, ending in a ramp east)
	var mask := smoothstep(-430.0, -340.0, x) * (1.0 - smoothstep(40.0, 110.0, x))
	var rise := smoothstep(scarp_z(x), scarp_z(x) + 26.0 + 10.0 * vnoise(x / 45.0, 3.0, 13), z)
	y += rise * (34.0 + 18.0 * vnoise(x / 80.0, 7.0, 14)) * mask
	# the outcrop's face broken into ribs and gullies
	y += (vnoise(x / 11.0, z / 9.0, 15) - 0.5) * 5.0 * rise * (1.0 - rise) * 4.0 * mask
	# the tundra's swells and hummocks
	y += (vnoise(x / 140.0, z / 140.0, 11) - 0.5) * 9.0
	y += (vnoise(x / 34.0, z / 34.0, 12) - 0.5) * 1.6
	# the tarn's bowl
	var tc := tarn_centre()
	var td := Vector2(x, z).distance_to(tc)
	y -= (1.0 - smoothstep(26.0, 60.0, td)) * 5.0
	return y


## the stream's bed: cut after the pads, so a pad's edge can stand on the bank
static func channel(x: float, z: float) -> float:
	if z > 700.0:
		return 0.0
	var d := absf(x - stream_x(z))
	return (1.0 - smoothstep(3.0, 8.5, d)) * 1.6


func _add_pad(x: float, z: float, w: float, d: float, ry: float, margin: float = 6.0, cut_back := false) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var c := cos(ry)
	var s := sin(ry)
	var acc := 0.0
	var pts := [Vector2.ZERO, Vector2(hw, hd), Vector2(-hw, hd), Vector2(hw, -hd), Vector2(-hw, -hd)]
	if cut_back:
		pts = [Vector2(0.0, hd), Vector2(hw, hd), Vector2(-hw, hd)]
	for p: Vector2 in pts:
		acc += raw_h(x + p.x * c + p.y * s, z - p.x * s + p.y * c)
	# the flat reaches a heightfield cell past the footprint, so the drawn (bilinear) ground is flat under all of it; a cut
	# pad's back stops at the footprint's back edge (`hb`, put on a grid line), the slope rising over `mb` behind it
	pads.append({"x": x, "z": z, "hw": hw + 0.6 + CELL, "hd": hd + 0.6 + CELL, "ry": ry, "y": acc / float(pts.size()), "m": margin,
		"hb": (hd + 0.05) if cut_back else (hd + 0.6 + CELL), "mb": CUT_BACK_M if cut_back else margin})


func build_pads() -> void:
	if _pads_ready:
		return
	_pads_ready = true
	pads.clear()
	for L_v: Variant in LOTS:
		var L: Array = L_v
		var dm: Vector3 = DIMS[str(L[1])]
		_add_pad(float(L[2]), float(L[3]), dm.x, dm.z, float(L[4]), 6.0, CUT_BACK.has(str(L[1])))
	for h_v: Variant in HUTS:
		var h: Array = h_v
		_add_pad(float(h[1]), float(h[2]), float(h[4]) + 2.0, float(h[5]) + 2.0, float(h[3]))
	_add_pad(DRAIN_ADIT.x, DRAIN_ADIT.z - 9.0, 34.0, 14.0, 0.0, 4.0)
	_add_pad(96.0, 546.0, 16.0, 16.0, 0.0)
	# the ore yard (the battery and the arrastra) and the stream-side diggings (the rocker and the long tom by the sluice)
	_add_pad(73.0, -488.0, 26.0, 40.0, 0.0)
	_add_pad(100.0, -641.0, 14.0, 34.0, 0.0)
	# the diggings at the sluice's level: one flat bank (two levels side by side would leave a ramp under the rocker)
	for p_v: Variant in pads:
		if is_equal_approx(float((p_v as Dictionary)["x"]), 117.0) and is_equal_approx(float((p_v as Dictionary)["z"]), -640.0):
			(pads[pads.size() - 1] as Dictionary)["y"] = float((p_v as Dictionary)["y"])


## a pad's weight at (x, z): 1 inside its footprint, falling to 0 over its margin (behind a cut pad's back, over `mb`)
static func pad_weight(p: Dictionary, x: float, z: float) -> float:
	var c := cos(float(p["ry"]))
	var s := sin(float(p["ry"]))
	var dx := x - float(p["x"])
	var dz := z - float(p["z"])
	var lx := dx * c - dz * s
	var lz := dx * s + dz * c
	var ox := maxf(0.0, absf(lx) - float(p["hw"]))
	var back := lz < 0.0
	var oz := maxf(0.0, absf(lz) - float(p["hb"] if back else p["hd"]))
	var o := Vector2(ox, oz).length()
	return 1.0 - smoothstep(0.0, float(p["mb"] if back and oz > 0.0 else p["m"]), o)


func height(x: float, z: float) -> float:
	if not _pads_ready:
		build_pads()
	var y := raw_h(x, z)
	var best := 0.0
	var by := y
	for p_v: Variant in pads:
		var p: Dictionary = p_v
		if absf(x - float(p["x"])) > float(p["hw"]) + float(p["hd"]) + float(p["m"]) + 1.0:
			continue
		if absf(z - float(p["z"])) > float(p["hw"]) + float(p["hd"]) + float(p["m"]) + 1.0:
			continue
		var w := pad_weight(p, x, z)
		if w > best:
			best = w
			by = float(p["y"])
	y = lerpf(y, by, best)
	return y - channel(x, z)


## the stream's line, [x, z, level] every `step` m from the tarn to the north edge (the level the bed's under the bank)
func stream_line(step: float = 6.0) -> Array:
	var out: Array = []
	var z := tarn_centre().y - 30.0
	while z > -HALF + 4.0:
		var x := stream_x(z)
		out.append([x, z, height(x, z) + 0.45])
		z -= step
	# a stream only runs down: each level no higher than the one before
	for i in range(1, out.size()):
		var a: Array = out[i - 1]
		var b: Array = out[i]
		b[2] = minf(float(b[2]), float(a[2]) - 0.02)
	return out


## the stream's water level at z (interpolated on stream_line's points)
static func stream_level_at(line: Array, z: float) -> float:
	for i in range(line.size() - 1):
		var a: Array = line[i]
		var b: Array = line[i + 1]
		if z <= float(a[1]) and z >= float(b[1]):
			return lerpf(float(a[2]), float(b[2]), (float(a[1]) - z) / maxf(1e-4, float(a[1]) - float(b[1])))
	return float((line[0] as Array)[2]) if z > float((line[0] as Array)[1]) else float((line[line.size() - 1] as Array)[2])


func _lot(role: String) -> Array:
	for L_v: Variant in LOTS:
		if str((L_v as Array)[6]) == role:
			return L_v
	return []


## the stamp mill's launder: [x, z, level] from its intake on the stream to the head of the kit's flume over the wheel. Built
## back from the flume's head: round the mill's back, then up the stream's west bank, rising 1:200, until the stream stands
## above the launder's water (there the intake takes it)
func launder_line(sline: Array, step: float = 4.0) -> Array:
	var L: Array = _lot("stamp_mill")
	var o := Vector3(float(L[2]), 0.0, float(L[3]))
	var b := Basis(Vector3.UP, float(L[4]))
	var lot_y := height(o.x, o.z) - 0.1
	var head := o + b * Vector3(MILL_FLUME.x, 0.0, MILL_FLUME.z + 0.15)
	var corner := o + b * Vector3(MILL_FLUME.x, 0.0, MILL_FLUME.z - 2.5)
	var lvl := lot_y + MILL_FLUME.y + 0.02
	var out: Array = [[head.x, head.z, lvl]]
	var pts: Array = [Vector2(corner.x, corner.z), Vector2(stream_x(corner.z) - LAUNDER_BANK, corner.z)]
	var prev := Vector2(head.x, head.z)
	for q: Vector2 in pts:
		lvl += prev.distance_to(q) * LAUNDER_FALL
		out.append([q.x, q.y, lvl])
		prev = q
	var z := corner.z
	while z < corner.z + 400.0:
		z += step
		var q := Vector2(stream_x(z) - LAUNDER_BANK, z)
		lvl += prev.distance_to(q) * LAUNDER_FALL
		out.append([q.x, q.y, lvl])
		prev = q
		if stream_level_at(sline, z) >= lvl + 0.12:
			break
	out.reverse()
	return out


## the mill's tail race: [x, z, level] from the wheel's foot along the kit's race, out of its front and down into the stream
func tailrace_line(sline: Array) -> Array:
	var L: Array = _lot("stamp_mill")
	var o := Vector3(float(L[2]), 0.0, float(L[3]))
	var b := Basis(Vector3.UP, float(L[4]))
	var lot_y := height(o.x, o.z) - 0.1
	var out: Array = []
	var a: Vector3 = o + b * Vector3((MILL_TAILRACE[0] as Vector2).x, 0.0, (MILL_TAILRACE[0] as Vector2).y)
	var e: Vector3 = o + b * Vector3((MILL_TAILRACE[1] as Vector2).x, 0.0, (MILL_TAILRACE[1] as Vector2).y)
	for k in range(5):
		var p := a.lerp(e, float(k) / 4.0)
		out.append([p.x, p.z, lot_y + 0.12])
	# out of the front: a bend east and down the bank to the stream's edge
	var zs := e.z + 3.0
	var mid := Vector2(lerpf(e.x, stream_x(zs) - 2.0, 0.5), e.z + 2.2)
	out.append([mid.x, mid.y, lot_y + 0.08])
	var ws := stream_level_at(sline, zs)
	out.append([stream_x(zs) - 2.4, zs, ws + 0.25])
	out.append([stream_x(zs) - 1.2, zs + 0.3, ws + 0.02])
	return out


## the road's centre polyline resampled every `step` m, ground points
func road_points(line: Array, step: float = 4.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var n := maxi(1, int(ceil(a.distance_to(b) / step)))
		for k in range(n):
			var p := a.lerp(b, float(k) / float(n))
			out.append(Vector3(p.x, height(p.x, p.y), p.y))
	var e: Vector2 = line[line.size() - 1]
	out.append(Vector3(e.x, height(e.x, e.y), e.y))
	return out


## lots as KratorMultikitCity records (y the pad's level less a hand, as every Xanadu scene seats them)
func kit_lots() -> Array:
	var out: Array = []
	for i in range(LOTS.size()):
		var L: Array = LOTS[i]
		var dm: Vector3 = DIMS[str(L[1])]
		var x := float(L[2])
		var z := float(L[3])
		out.append({
			"id": "kl.%s.%d" % [str(L[5]), i], "kit": str(L[0]), "key": str(L[1]), "v": 0,
			"x": x, "y": height(x, z) - 0.1, "z": z, "ry": float(L[4]), "w": dm.x, "d": dm.z, "h": dm.y,
			"camp": str(L[5]), "role": str(L[6]),
		})
	return out


## is (x, z) clear of every pad, the road and the stream (for the scatter)
func clear_ground(x: float, z: float, pad_m: float = 4.0, road_m: float = 5.0) -> bool:
	for p_v: Variant in pads:
		var p: Dictionary = p_v
		var c := cos(float(p["ry"]))
		var s := sin(float(p["ry"]))
		var dx := x - float(p["x"])
		var dz := z - float(p["z"])
		if absf(dx * c - dz * s) < float(p["hw"]) + pad_m and absf(dx * s + dz * c) < float(p["hd"]) + pad_m:
			return false
	if absf(x - stream_x(z)) < 12.0:
		return false
	for line: Array in [ROAD, ADIT_SPUR]:
		for i in range(line.size() - 1):
			if Geometry2D.get_closest_point_to_segment(Vector2(x, z), line[i], line[i + 1]).distance_to(Vector2(x, z)) < road_m:
				return false
	return true
