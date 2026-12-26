extends RefCounted
## A STATION'S CAMPS HOUSED BY THEIR CENSUS. A biome station's builder draws a camp's few set pieces (a tower, a tavern, a pen);
## the settlement it stands for has a census (openworld/<region>/settlements.json). house() lays the rest of its dwellings, from the
## camp's own culture's pack, on rings round the camp's anchor, until its people have beds: each on its camp's side of the station
## (rival halves), dry, its footprint's ground falling at most STEP, clear of every piece already set (avoid_2d, which it extends so
## the flora keeps off them too) and inside the page. Deterministic: the rings' starting angles are hashed from the station and camp.
## Used by ricochetpeaks/rp_flora_and_craters.gd and greatchasm/gc_flora_and_landforms.gd. [G data] for the layout; draws through
## KitPbrHydrator.
##
## camps: [{id, people, at: Vector2, side: -1 | 0 | 1 (x's sign), homes: [[kit name, proto key, sleeps, flag], ...]}], and optionally
## step (the most a footprint's ground may fall: a builder that seats on terrace plinths takes more) and reach (the rings' last radius)
## kits: kit name -> the hydrated protos. b_specs: the builder's set pieces ([kit, key, x, z, ...]): their beds count first (CAP).
## on_home: Callable(inst: Node3D, flag: bool, n: int) -> bool, after each dwelling (a snow over-roof); true counts it in "dressed".
## spawn: Callable(kit name, proto key "key#v", x, z, yaw) -> Node3D, for a builder that seats its pieces its own way (the basins'
## place_yuni_piece); without it the protos in `kits` are seated by KitPbrHydrator.

const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

## what a set piece sleeps (by key without its variant): a dwelling's household, a workshop's hands, a store none
const CAP := {
	"poor_mud_house": 6, "poor_musgum": 5, "poor_shack": 4, "mid_djenne_house": 8, "mid_round_tower_house": 8, "trade_tavern": 6,
	"trade_smithy": 3, "trade_craft_shed": 2, "longhouse": 16, "tn-dress-yuni": 5, "tn-camp-halt": 8, "tn-bell-m": 6, "tn-wedge-m": 4,
	"tn-yurt-m": 6, "dw-box": 5, "dw-bus": 6, "cy_room": 4, "cy_house_poor": 6, "cy_house_mid": 8, "cy_house_head": 10,
}
const STEP := 2.5
const FOOT := 5.2
const RING0 := 16.0
const RING_STEP := 11.0
const REACH := 150.0


static func house(grp: Node3D, station_id: String, camps: Array, kits: Dictionary, b_specs: Array, sampler: RefCounted,
		avoid_2d: Array, plinth_mat: Material, page: float = 290.0, on_home: Callable = Callable(), spawn: Callable = Callable()) -> Dictionary:
	var out := {"placed": 0, "dressed": 0, "groups": {}}
	if camps.is_empty():
		return out
	var housed: Array[int] = []
	for c: Dictionary in camps:
		housed.append(0)
	for br: Array in b_specs:
		var ci := _nearest(camps, float(br[2]), float(br[3]))
		if ci >= 0:
			housed[ci] += int(CAP.get(str(br[1]).get_slice("#", 0), 0))
	for ci: int in camps.size():
		var c: Dictionary = camps[ci]
		var at: Vector2 = c.at
		var homes: Array = c.homes
		var n := 0
		var ring := 0
		var r := RING0
		var step := float(c.get("step", STEP))
		var reach := float(c.get("reach", REACH))
		while housed[ci] < int(c.people) and r < reach:
			var steps := maxi(6, int(TAU * r / 13.0))
			var a0 := float(absi(hash("%s/%d/%d" % [station_id, ci, ring])) % 1000) / 1000.0 * TAU
			for si: int in steps:
				if housed[ci] >= int(c.people):
					break
				var a := a0 + TAU * float(si) / float(steps)
				var x := at.x + cos(a) * r
				var z := at.y + sin(a) * r
				if not spot_ok(x, z, FOOT, int(c.side), sampler, avoid_2d, page, step):
					continue
				var h: Array = homes[(ring + si) % homes.size()]
				var yaw := atan2(at.x - x, at.y - z)
				var inst: Node3D = null
				if spawn.is_valid():
					inst = spawn.call(str(h[0]), str(h[1]), x, z, yaw)
				else:
					inst = KitPbrHydrator.spawn_seated_kit_proto(grp, kits.get(str(h[0]), {}), str(h[1]),
						"Camp_%s_%s_%d" % [station_id, str(c.id), n], x, z, yaw, 1.0, sampler, plinth_mat)
				if inst == null:
					continue
				avoid_2d.append(Vector3(x, z, 6.0))
				housed[ci] += int(h[2])
				n += 1
				out.placed = int(out.placed) + 1
				if on_home.is_valid() and bool(on_home.call(inst, bool(h[3]) if h.size() > 3 else false, n)):
					out.dressed = int(out.dressed) + 1
			ring += 1
			r += RING_STEP
		(out.groups as Dictionary)[str(c.id)] = {"people": int(c.people), "housed": housed[ci], "dwellings_added": n}
	return out


## the camp a set piece at (x, z) belongs to: the nearest on its side
static func _nearest(camps: Array, x: float, z: float) -> int:
	var best := -1
	var bd := INF
	for ci: int in camps.size():
		var c: Dictionary = camps[ci]
		if int(c.side) != 0 and signf(x) != float(c.side):
			continue
		var d := (c.at as Vector2).distance_to(Vector2(x, z))
		if d < bd:
			bd = d
			best = ci
	return best


## a dwelling's spot: on the page, on its camp's side, dry, its footprint's ground falling at most STEP, clear of what is set
static func spot_ok(x: float, z: float, fr: float, side: int, sampler: RefCounted, avoid_2d: Array, page: float, step: float = STEP) -> bool:
	if absf(x) > page or absf(z) > page:
		return false
	if side != 0 and signf(x) != float(side):
		return false
	for av: Variant in avoid_2d:
		var v := av as Vector3
		if Vector2(x - v.x, z - v.y).length() < v.z + fr:
			return false
	var hi := -INF
	var lo := INF
	var wet := sampler.has_method("water_h")
	for q: Vector2 in [Vector2(0, 0), Vector2(fr, 0), Vector2(-fr, 0), Vector2(0, fr), Vector2(0, -fr)]:
		var h := float(sampler.call("terrain_h", x + q.x, z + q.y))
		hi = maxf(hi, h)
		lo = minf(lo, h)
		if wet and float(sampler.call("water_h", x + q.x, z + q.y)) > h - 0.3:
			return false
	return hi - lo <= step
