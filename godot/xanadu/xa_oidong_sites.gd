extends Node3D
## THE OIDONG ESCARPMENT'S STATION FEATURES IN THE OPEN WORLD (2026-12-09; the owner: "we may have lost the steep
## waterfall+cascade"). The Great Cataract, where Keb Riwā (xd.river.17) leaves Oidong's table for the plain below. The scale
## model's fall is 1,166 m (lip 1,318 m, cauldron 152 m); the drawn world's heights (version c, about Lake Erehwon) make it
## about 260 m (the owner, 2026-12-09: "let's see how 260 m looks"). The drawn bake left a 1.1 km slope there (the table at
## about -95 m, its foot near -780 m), too smooth to hold a fall, so the fall is cut into it:
##   THE CAULDRON  xa_region_ground add_step: from the lip line the ground held FALL_M under the lip (the face sheer), its plunge
##                 hollow deeper against the face, the walls near sheer (flank_k), the floor flat until the slope falls under it
##   THE WATER     oidong/ov_cataract.gd, the station's own builder (curtain, plunge and mist), on the cut ground, and its pool
##                 a laguna at the cauldron's floor
## The lip is the river's own: walked from its source, the first point where its ground (the lowest across its line) falls more
## than LIP_FALL in LIP_RUN.
## Placed before the rivers' beds are carved (xanadu_open.gd), so Keb Riwā's bed goes over the lip and down the face.

const OvCataract := preload("res://oidong/ov_cataract.gd")

const RIVER_ID := "xd.river.17"       # Keb Riwā
const RIVER_NAME := "Keb Riwā"
const FALL_M := 260.0                # the fall, lip to pool (the scale model's 1,166 m in version c)
const HALF := 110.0                  # half the cauldron's width at its floor
const FLANK_K := 0.3                 # its walls' lean (metres out a metre down)
const ROUGH := 16.0                  # the walls' and the face's buttresses and bays, metres in plan
const POOL := 10.0                   # the plunge hollow under the face, deeper than the cauldron's floor
const POOL_RUN := 120.0              # its length out from the face
const RUN := 700.0                   # the cut's length below the lip (the slope falls under the floor about 455 m out)
const LIP_RUN := 600.0               # the scarp: the river's ground falls LIP_FALL within LIP_RUN (a rapid on the table falls
const LIP_FALL := 250.0              # 60 m in 200 m where the line runs along a bank, 590 m short of the scarp)
const ACROSS := 40.0                 # the river's ground: the lowest within ACROSS metres either side of its line

var region: RefCounted = null
var records: Array = []              # [G data]: {id, kind, at: [x, y, z] (scene frame), ...}
var placed := {}
var notes: Array = []


func report() -> Dictionary:
	return {"records": records, "placed": placed, "notes": notes}


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


## the river's ground at a point: the lowest across its line (its drawn line may run along a bank)
func _hr(p: Vector2, side: Vector2) -> float:
	var lo := INF
	for k in range(-4, 5):
		lo = minf(lo, _h(p + side * (float(k) * ACROSS / 4.0)))
	return lo


func _river() -> Array:
	for S: Dictionary in region.get("region_streams"):
		if str(S["id"]) == RIVER_ID or str(S.get("name", "")) == RIVER_NAME:
			return S["pts"]
	return []


func place(p_region: RefCounted) -> void:
	region = p_region
	var t0 := Time.get_ticks_msec()
	var P := _river()
	if P.size() < 10:
		notes.append("no %s in the drawn rivers" % RIVER_ID)
		return
	# the lip: walking down the river, the first point whose ground falls LIP_FALL within LIP_RUN
	var lip := Vector2.INF
	var nxt := Vector2.INF
	for i in range(P.size() - 1):
		var a := Vector2(float(P[i][0]), float(P[i][1]))
		var t := (Vector2(float(P[i + 1][0]), float(P[i + 1][1])) - a).normalized()
		var ha := _hr(a, Vector2(-t.y, t.x))
		var run := 0.0
		for j in range(i + 1, P.size()):
			var b := Vector2(float(P[j][0]), float(P[j][1]))
			run += b.distance_to(Vector2(float(P[j - 1][0]), float(P[j - 1][1])))
			if run > LIP_RUN:
				break
			if ha - _hr(b, Vector2(-t.y, t.x)) > LIP_FALL:
				lip = a
				# the fall's way: the river's own over its next 60 m (the far point's line bends)
				var k := i + 1
				while k < P.size() - 1 and Vector2(float(P[k][0]), float(P[k][1])).distance_to(a) < 60.0:
					k += 1
				nxt = Vector2(float(P[k][0]), float(P[k][1]))
				break
		if lip != Vector2.INF:
			break
	if lip == Vector2.INF:
		notes.append("%s: no lip found (its ground falls nowhere %d m in %d m)" % [RIVER_ID, LIP_FALL, LIP_RUN])
		return
	var lip_h := _hr(lip, Vector2(-(nxt - lip).normalized().y, (nxt - lip).normalized().x))
	var dir := (nxt - lip).normalized()
	region.call("add_step", lip, lip_h, dir, HALF, FALL_M, POOL, POOL_RUN, RUN, FLANK_K, ROUGH)
	var lvl := lip_h - FALL_M - 0.3
	var bx := [INF, INF, -INF, -INF]
	for q: Vector2 in [Vector2(-1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0)]:
		var pq := lip + dir * lerpf(0.0, POOL_RUN + 6.0, 0.5 + 0.5 * q.x) + Vector2(-dir.y, dir.x) * q.y * HALF * 0.85
		bx = [minf(bx[0], pq.x), minf(bx[1], pq.y), maxf(bx[2], pq.x), maxf(bx[3], pq.y)]
	region.call("add_laguna", "xa.oidong.cataract.pool", lvl, bx)
	var lakes: Array = region.get("region_lakes")
	(lakes[lakes.size() - 1] as Dictionary)["colour"] = Vector3(0.05, 0.16, 0.17)
	var out := FALL_M * 0.16
	var foot := lip + dir * out
	var R := {"id": "oidong.great_cataract", "kind": "cataract", "at": [lip.x, lip_h, lip.y], "lip": [lip.x, lip_h + 0.4, lip.y],
		"foot": [foot.x, lvl, foot.y], "dir": [dir.x, dir.y], "drop": lip_h + 0.4 - lvl,
		"tags": {"biome": "oidong", "feature": "the Great Cataract", "river": RIVER_NAME}}
	records.append(R)
	records.append({"id": "oidong.cauldron", "kind": "plunge_pool", "at": [foot.x, lvl, foot.y], "laguna": [lvl, bx],
		"tags": {"biome": "oidong", "feature": "the Great Cataract's cauldron"}})
	var c := OvCataract.new()
	c.name = "GreatCataract"
	add_child(c)
	c.build({"lip": R["lip"], "foot": R["foot"], "dir": R["dir"], "lip_w": 60.0, "foot_w": 100.0, "pool_r": 120.0})
	placed["cataract"] = 1
	print("xa_oidong_sites: the Great Cataract at %.0f, %.0f: lip %.1f, pool %.1f (%d m) in %d ms" % [lip.x, lip.y, lip_h, lvl,
		int(FALL_M), Time.get_ticks_msec() - t0])
