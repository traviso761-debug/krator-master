extends Node3D
## THE PEOPLE OF LONGSONG, walking: everybody the house has (ls_sim_plan.gd) goes through the day the week gives them (ls_sim_week.gd), by the ways there are, a
## game minute at a time. ls_sim_goods.gd carries, cooks and pays; ls_folk.gd draws whoever is in the zone that is shown.
##
## HOW IT GOES. One is in a place or on the way to the next. When a block begins, the way to the next one is looked for (a few a minute: `_ways`), and from its length
## follows when to set out; so nobody is late who could be in time, and nothing is searched for in the minute it is wanted. Where one is on a way is worked out from
## the minute one left, not stepped: a skip costs nothing, and nobody jumps. Whoever has time over has it near by (`_idle`).
##
## THE CHOICE of what is next goes over one chain (KTownTask), in this order: a post that is held until it is relieved, a bowl for whoever has gone too long without
## (KTownNeeds), what is to be carried, and the next thing the week has for one.

const House := preload("res://longsong/ls_plan.gd")
const Week := preload("res://longsong/ls_sim_week.gd")
const Goods := "res://longsong/ls_sim_goods.gd"
const KSeats := preload("res://krator/kseats.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KInventory := preload("res://krator/items/kinventory.gd")

const AT := 0
const TO := 1
const KEY := 2
const ACT := 3
const WORK := 4
const LOAD := 5
const HOW := 6
const SEAT := 7
const WHY := 8

const SEARCH := 130.0              # how much looking for ways there is in a minute (Web.spent), and no more
const SUDDEN := 420.0              # ... with whoever has to go this very minute, and no more: they go a minute later
const FRAMES := 40                 # that many frames there are at the least between two minutes, at one minute in three seconds
const LOT := 34.0                  # how many get up or arrive as a minute begins, and no more: the rest in the frames after it (who has to look about for a place counts for more: `_toil`)
const FEW := 10.0                  # ... and so many in a frame
## posts nobody leaves before enough others are there: whoever is on watch waits for the next watch, an hour if need be, as long as somebody is on the way to it
const POSTS := {"wheel": 2, "kee.warden": 1, "gate": 1, "grille": 1, "heal": 1, "radio": 1, "ropes": 1, "ask.gate": 1, "avenue.watch": 1, "hal.door": 1, "turner": 1}
const KEEPER := 4                  # the trust of whoever carries the day
const MEAL_MIN := 14               # nobody eats faster than that
const LONG := 420.0                # nobody is up for longer than this without having eaten
const GIVE := 0.75                 # metres one keeps from whoever walks about with a torch

## how long before the hour one likes to be there: the offices and the Table fill over a quarter of an hour, not in a minute
const EARLY := {"cushion": 14.0, "cushion.n": 12.0, "cushion.g": 16.0, "bench.e": 15.0, "table": 9.0, "table.g": 8.0, "brass": 9.0, "tiers": 25.0, "paving": 22.0, "ring": 18.0, "undecided": 12.0, "pairs": 9.0}

## there one does what one came for on one's feet, wherever there is room
const ROOMY := ["packs", "crown", "lamp.room", "coppers", "scull", "wash", "unload"]

## what one does near by with a quarter of an hour to spare: by the zone one is in, [place, act]
const NEAR := {
	"assembly": [["wheels", "PRAY"], ["gallery", "SIT"], ["pebbles", "SIT"], ["spout", "STAND"]], "round": [["wheels", "PRAY"], ["spout", "STAND"], ["gallery", "SIT"]],
	"hall": [["hal.bench", "TALK"], ["board", "STAND"], ["hal.wheel", "PRAY"], ["edge", "WATCH"], ["sill", "SIT"]], "chapels": [["founders", "KNEEL"], ["lamps", "KNEEL"], ["hal.bench", "SIT"]],
	"front": [["steps", "SIT"], ["water", "SIT"], ["avenue", "WALK"], ["bridge", "SIT"], ["sill", "SIT"], ["edge", "WATCH"]], "asking": [["ask.bench", "SIT"], ["book", "STAND"], ["edge", "WATCH"]],
	"table": [["lavabo", "WASH"], ["boards", "TALK"], ["wheels", "PRAY"]], "kitchen": [["warm", "SIT"], ["cel.wait", "TALK"], ["lavabo", "WASH"]], "cells": [["cel.bench", "SIT"], ["cel.wait", "TALK"], ["warm", "SIT"], ["dry", "WASH"]],
	"school": [["study", "STUDY"], ["boards", "TALK"], ["cel.bench", "SIT"]], "garden": [["boards", "TALK"], ["gar.cushions", "PRAY"], ["gar.round", "STAND"], ["lavabo", "WASH"]], "debate": [["pairs", "DEBATE"], ["deb.bench", "TALK"], ["deb.arches", "WATCH"], ["hal.bench", "TALK"], ["circles", "DEBATE"]],
	"readers": [["rea.up", "STUDY"], ["desks", "READ_IN"], ["hal.bench", "TALK"]], "testimony": [["witness", "SIT"], ["listeners", "WATCH"], ["hal.bench", "TALK"]], "welcome": [["hal.bench", "SIT"], ["edge", "WATCH"]],
	"restore": [["read", "READ_IN"], ["cel.bench", "SIT"], ["warm", "SIT"]], "run": [["warm", "SIT"], ["cel.wait", "TALK"]], "catalogue": [["read", "READ_IN"], ["cat.drawers", "STAND"]], "stacks": [["peoples", "STUDY"], ["ancients", "STUDY"]],
	"deep": [["orders", "STUDY"], ["rests", "SIT"]], "neck": [["rests", "SIT"]], "dojo": [["floor.edge", "SIT"], ["gar.cushions", "PRAY"], ["boards", "TALK"]], "stillness": [["sit", "PRAY"], ["held", "SIT"], ["gallery", "SIT"]],
	"red": [["lost", "SIT"]], "chronicle": [["chr.read", "WATCH"], ["chr.evening", "WATCH"], ["lost", "SIT"], ["gallery", "SIT"]], "silence": [["lost", "SIT"]], "abbot": [["abb.balcony", "WATCH"]], "hours": [["watch.east", "WATCH"], ["low.roof", "SIT"], ["bees", "SIT"]], "press": [["han.rest", "TALK"]], "hands": [["han.rest", "TALK"]],
	"tithe": [["tit.stand", "TALK"], ["han.rest", "TALK"]], "keepers": [["kee.watches", "STAND"], ["kee.waits", "SIT"], ["kee.eat", "SIT"]], "glass": [["glass.sit", "SIT"]],
}

var P: RefCounted                          # who, where, and the ways (ls_sim_plan.gd)
var W: RefCounted                          # when (ls_sim_week.gd)
var G: RefCounted                          # what is carried, eaten and paid (ls_sim_goods.gd); null: nothing is
var walk: RefCounted
var places := {}
var citizens: Array = []
var seats: RefCounted = KSeats.new()
var crowd: Node3D = null
var player_inv: RefCounted = null          # the walker's own bag (get_player_inv)
var by_id := {}                            # "scribe-10" -> who that is
var clock_min := 0.0
var side_seen := ""
var shown := {}                      # the zones that are drawn beside it, by their ids (ls_sim_stage.gd says which)
var viewer := Vector3.INF
var eye := Vector3.INF
var time_moves := false
var still_day := false                     # it is Tarsḍē: nobody speaks (is_still() is the Sanctum's word for something else)
var events: Array = []
var metrics := {"carry_min": 0.0, "empty": 0, "walk_min": 0.0, "person_min": 0.0, "lost": 0, "late": 0, "no_seat": 0, "idle": 0, "skipped": 0, "bowls": 0, "worst_ms": 0.0, "ticks": 0, "tick_us": 0, "searches": 0}
var late_by := {}                          # place -> [how many came after the hour, by how many minutes at most]
var unseated := {}                         # place -> how often somebody found no seat
var gaps := {"most": 0.0, "who": "", "over": 0}

var _m := 0                                # the minute that has been done
var _due := {}                             # minute -> who does something then
var _ask := {}                             # minute -> whose way must be known by then
var _taken := PackedInt32Array()           # seat -> who has it, or -1
var _busy := {}                            # place -> how many of its seats are taken
var _stands := {}                          # square of 0.7 m -> [[spot, who], ...]: those who are somewhere without a seat
var _sits := {}                            # the same squares -> the seats in them
var _rooms := {}                           # room -> places of the web one can stand at in it
var _loops: Array = []                     # trust -> once round the wheel, or as far as the rope and back
var _spoken := {}                          # seat -> who has asked for it while they are still on the way out (the quarter of an hour between two things)
var _line := {}                            # place -> who stands there for want of a seat, the first first
var _freed: Array = []                     # places where somebody has just got up
var _late := []                            # who did not come up in a minute that was too full (LOT)
var legs := {}                             # "calling: from > to" -> [how often, minutes walked] (put anything in it to have it kept)
var follow := {}                           # i -> what they did, one after another: [from, until, place, act, metres there] (set follow[i] = [] to follow somebody)
var slow: Array = []                       # the slowest minutes: [ms, minute, of it for those due, how many, for the ways, for the goods]
var _turn := 0
var _spent0 := 0.0                         # Web.spent when the minute began
var _toil := 0.0                           # what the minute has cost so far, in people who only get up and go
var slow_frames: Array = []                # ... and frames: [ms, minute, how much looking for ways, how many are still to get up]
var _most := SUDDEN                        # how much looking for ways may still be done now, of whoever has to go at once
var _now := 0.0                            # the clock of whoever gets up now: the minute, or a frame after it
var _owners: Array = []                    # sitting -> whose every place at the Table is, or -1
var _guards := {}                          # post -> who is there {i: true}
var _relief := {}                          # post -> who is to come next {i: when}
var _warm := [-1, 0]                       # the day whose ways are being looked for in good time, and whose turn it is
var _sky: RefCounted
var _site := {}
var _darks := {}
var _dusks := {}
var _here := -1                            # how many are not away (counted every ten minutes)
var _landing := false                      # a skip: everything is looked for at once
var _files := {}                           # "why|where to" -> when the last of that file will be there
var _mpm := 4.29
var _live := false                         # frames are drawn: a pose may be a little old
var _chain := {}
var _pol := {}


# ================================================================================================================ beginning
func setup_simulation(plan: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	P = plan
	crowd = p_crowd
	walk = plan.get("walk")
	places = plan.get("places")
	citizens = plan.get("people")
	W = plan.get_meta("week") if plan.has_meta("week") else Week.new()      # (a test may hand in a week with a fault in it)
	W.call("setup", plan)
	_sky = (load("res://krator/sky_model.gd") as GDScript).new()
	_site = _sky.call("site_at", House.SITE.x, House.SITE.y)
	W.set("dark", _dark_on)
	W.set("dusk", _dusk_on)
	_mpm = KGamePace.town_m_per_min()
	_taken.resize((plan.get("s_at") as PackedVector3Array).size())
	_taken.fill(-1)
	_seat_table()
	_whose()
	_pol = KTownNeeds.meal_policy("fed_time", {"fed_key": "fed_t", "hungry_min": 390.0, "fed_day_min": 840.0, "retry_min": 45.0, "hold_min": 180.0})
	_chain = KTownTask.chain({"post": KTownTask.step(_held, _stay), "carry": KTownTask.step(_carries, _load), "bowl": KTownTask.step(_famished, _bowl_near), "week": KTownTask.step(Callable(), _by_the_week)},
		["post", "carry", "bowl", "week"])
	_round_the_wheel()
	for c: Dictionary in citizens:
		c["pose"] = {"pos3": Vector3.ZERO, "pos": Vector2.ZERO, "yaw": 0.0, "moving": false, "drawn": true, "outdoor": false}
		c["meals"] = 0
		c["drinks"] = 0
		c["walk"] = 0.0
		c["mv_at"] = c["bed"]
		c["pack"] = 0.0
		for k: String in ["ward", "hid", "away", "behind", "in_file"]:
			c[k] = false
		by_id[c["id"]] = c
	if ResourceLoader.exists(Goods) and not plan.has_meta("no_goods"):
		G = (load(Goods) as GDScript).new()
		G.call("setup", self)
	jump_to(day, hour)


## does the giant stand before the sun on this morning (from ten to ten until ten to twelve, ten weeks round either equinox)?
func _dark_on(d: int) -> bool:
	if not _darks.has(d):
		var most := 0.0
		for h: float in [10.2, 10.85, 11.5]:
			var s: Dictionary = _sky.call("sky_state", _site, h, float(d))
			if float(s["sunAlt"]) > 0.0:
				most = maxf(most, float(s["eclipse"]))
		_darks[d] = most > 0.6
	return _darks[d]


## when the lamps are wanted: the sun stands two degrees over the horizon
func _dusk_on(d: int) -> int:
	if not _dusks.has(d):
		var a := 900.0
		var z := 1260.0
		for k in 8:
			var m := (a + z) * 0.5
			if float((_sky.call("sky_state", _site, m / 60.0, float(d)) as Dictionary)["sunAlt"]) > 2.0:
				a = m
			else:
				z = m
		_dusks[d] = clampi(int(z), 990, 1170)
	return _dusks[d]


## the figures ask `seats.by_id` where a seat is and how high (KSeats' record)
func _seat_table() -> void:
	var at: PackedVector3Array = P.get("s_at")
	var hh: PackedFloat32Array = P.get("s_h")
	var yaw: PackedFloat32Array = P.get("s_yaw")
	var key: PackedStringArray = P.get("s_key")
	var pose: PackedStringArray = P.get("s_pose")
	var by: Dictionary = seats.get("by_id")
	for j in at.size():
		var pl: Dictionary = places[key[j]]
		var h := hh[j]
		if h <= 0.0 and pose[j] in ["sit", "cushion"]:
			h = 0.45 if pose[j] == "sit" else 0.1
		var r := {"id": str(j), "piece": j, "key": key[j], "room": pl["room"], "at": at[j] + Vector3(0, h, 0), "floor_y": at[j].y, "h": h, "yaw": yaw[j], "backed": false, "table": "", "hearth": "", "by": "", "pose": pose[j]}
		by[str(j)] = r
		(seats.get("seats") as Array).append(r)
		var k := _square(at[j])
		if not _sits.has(k):
			_sits[k] = []
		(_sits[k] as Array).append(j)
	for room: String in walk.get("in_room"):
		_spots_of(room)


## round the wheel, the way the soles have gone for eight hundred years: monks go all the way round; the first ropes turn guests back, and the second ropes novices
## and the lay, who go from the one rope to the other and back again
func _round_the_wheel() -> void:
	var all: Array = [["rou.n", Vector3(0, 40, 71)], ["rou.e", Vector3(21, 40, 92)], ["rou.s", Vector3(0, 40, 113)], ["rou.w", Vector3(-21, 40, 92)], ["rou.n", Vector3(0, 40, 71)]]
	var half: Array = [["rou.w", Vector3(-20.5, 40, 98)], ["rou.w", Vector3(-21, 40, 90)], ["rou.n", Vector3(0, 40, 71)], ["rou.e", Vector3(21, 40, 90)], ["rou.e", Vector3(20.5, 40, 98)]]
	var part: Array = [["rou.n", Vector3(-17.5, 40, 81)], ["rou.n", Vector3(0, 40, 71)], ["rou.n", Vector3(17.5, 40, 81)]]
	_loops = [_circuit(0, part, true), _circuit(1, half, true), _circuit(2, all, false), _circuit(3, all, false), _circuit(4, all, false), _circuit(5, half, true)]


func _circuit(cls: int, stops: Array, back: bool) -> RefCounted:
	var ids := PackedInt32Array()
	for q: Array in stops:
		ids.append(int(walk.call("near_in", q[1], q[0])))
	var out := PackedInt32Array()
	for k in range(1, ids.size()):
		var li: PackedInt32Array = walk.call("leg", cls, ids[k - 1], ids[k]).get("ids")
		if li.is_empty():
			return null
		for i: int in li:
			if out.is_empty() or out[out.size() - 1] != i:
				out.append(i)
	if back:
		for k in range(out.size() - 2, -1, -1):
			out.append(out[k])
	var pos: PackedVector3Array = walk.get("pos")
	var cum := PackedFloat32Array([0.0])
	for k in range(1, out.size()):
		cum.append(cum[k - 1] + pos[out[k - 1]].distance_to(pos[out[k]]))
	var w: RefCounted = (P.get_script() as GDScript).get_script_constant_map()["Way"].new()
	w.set("ids", out)
	w.set("cum", cum)
	w.set("m", cum[cum.size() - 1])
	return w


func _loop_of(c: Dictionary) -> RefCounted:
	return _loops[int(c["trust"])] if not _loops.is_empty() else null


func _h(a: int, b: int, c: int = 0) -> float:
	return Week.hash01(a, b, c)


# ================================================================================================================ where something is
## [seat or -1, place of the web, where one is there, the floor beside it, yaw, hidden, minutes more inside]
func _target(c: Dictionary, b: Array, seat: int) -> Array:
	var key: String = b[KEY]
	if key == "bed":
		var home: String = c["home"]
		if places.has(home) and bool(places[home]["hid"]):
			return _within(c, places[home], 3.0)
		var s: int = c["bed_seat"]
		if s >= 0 and (_taken[s] < 0 or _taken[s] == int(c["i"])):
			return [s, c["bed_node"], c["bed"], c["bed"], c["bed_yaw"], false, 0.0]
		return [-1, c["bed_node"], c["bed"] if s < 0 else walk.get("pos")[int(c["bed_node"])], c["bed"] if s < 0 else walk.get("pos")[int(c["bed_node"])], c["bed_yaw"], true, 0.0]
	if key.begins_with("store:"):
		var q: Dictionary = (G.get("stores") as Dictionary)[key.substr(6)]
		if bool(q["ward"]):
			return _within(c, q, 1.0)
		var s3 := _beside(q, int(c["i"]))
		var p3: Vector3 = s3[1]
		return [-1, s3[0], p3, p3, atan2((q["at"] as Vector3).x - p3.x, (q["at"] as Vector3).z - p3.z), false, 0.0]
	if key == "room:aside":      # (a few steps off, where one is)
		var s4 := _near_spot(int(c["node"]), int(c["i"]))
		return [-1, s4[0], s4[1], s4[1], float(c["yaw"]), false, 0.0]
	if key.begins_with("room:"):
		var s5 := _spot_in(key.substr(5), int(b[SEAT]), int(c["i"]))
		return [-1, s5[0], s5[1], s5[1], _h(int(c["i"]), int(s5[0])) * TAU, false, 0.0]
	if b[ACT] == "KORA" and _loop_of(c) != null:
		var on := _step_on(c, b, _loop_of(c))
		var p6: Vector3 = walk.get("pos")[on]
		return [-1, on, p6, p6, 0.0, false, 0.0]
	var pl: Dictionary = places[key]
	if bool(pl["hid"]):
		return _within(c, pl, 2.0)
	if seat >= 0:
		return [seat, P.get("s_node")[seat], P.get("s_at")[seat], P.get("s_by")[seat], P.get("s_yaw")[seat], false, 0.0]
	# (no seat is free: one stands about in the room)
	var s2 := _spot_in(pl["room"], int(c["i"]) * 7 + int(b[AT]), int(c["i"]))
	return [-1, s2[0], s2[1], s2[1], _h(int(c["i"]), int(s2[0])) * TAU, false, 0.0]


## where one comes on to the Round: at its nearest, a few steps this way or that
func _step_on(c: Dictionary, b: Array, l: RefCounted) -> int:
	var ids: PackedInt32Array = l.get("ids")
	var pos: PackedVector3Array = walk.get("pos")
	var from: Vector3 = c["mv_at"]
	var best := 0
	var bd := 1e9
	for k in ids.size():
		var p := pos[ids[k]]
		var d := absf(p.x - from.x) + absf(p.z - from.z) + 2.2 * absf(p.y - from.y)
		if d < bd:
			bd = d
			best = k
	return ids[posmod(best + int(_h(int(c["i"]), int(b[AT]), 71) * 9.0) - 4, ids.size() - 1)]


## behind one of the ward's two doors, or down the road. Whoever is in the ward already stays behind the door they went in by: the ward is not built yet, and nobody
## comes out of the one door who went in at the other
func _within(c: Dictionary, w: Dictionary, more: float) -> Array:
	var mins := float(w["min"]) + _h(int(c["i"]), 7) * more
	if bool(c["ward"]) and mins > more and int(c["node"]) >= 0 and absf((w["at"] as Vector3).z - (c["at"] as Vector3).z) < 30.0:
		return [-1, c["node"], c["at"], c["at"], 0.0, true, mins]
	return [-1, w["node"], w["at"], w["at"], 0.0, true, mins]


# ---- nobody stands on anybody
const ARM := 0.62                          # m between two of whom one has no seat

static func _square(p: Vector3, dx := 0, dy := 0, dz := 0) -> int:
	return (floori(p.x / 0.7) + dx + 2048) | ((floori(p.z / 0.7) + dz + 2048) << 12) | ((floori((p.y + 0.3) / 1.5) + dy + 128) << 24)


## is there an arm's length about a spot in which nobody is? `bare`: and no seat either, whoever has it
func _open(p: Vector3, i: int, bare: bool) -> bool:
	var at: PackedVector3Array = P.get("s_at")
	var y := (p.y + 0.3) / 1.5
	for dy: int in [0, -1 if y - floorf(y) < 0.5 else 1]:
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var k := _square(p, dx, dy, dz)
				for q: Array in _stands.get(k, []):
					if int(q[1]) != i and (q[0] as Vector3).distance_to(p) < ARM:
						return false
				for s: int in _sits.get(k, []):
					if (bare or (_taken[s] >= 0 and _taken[s] != i)) and at[s].distance_to(p) < ARM:
						return false
	return true


func _stand(c: Dictionary, p: Vector3) -> void:
	_unstand(c)
	var k := _square(p)
	if not _stands.has(k):
		_stands[k] = []
	(_stands[k] as Array).append([p, int(c["i"])])
	c["stood"] = k


func _unstand(c: Dictionary) -> void:
	if not c.has("stood"):
		return
	var row: Array = _stands.get(c["stood"], [])
	for j in row.size():
		if int((row[j] as Array)[1]) == int(c["i"]):
			row.remove_at(j)
			break
	if row.is_empty():
		_stands.erase(c["stood"])
	c.erase("stood")


## the spots at a place of the web: itself, and six or twelve round it where the floor about it is level and free
func _spots(n: int) -> PackedVector3Array:
	var pos: PackedVector3Array = walk.get("pos")
	var out := PackedVector3Array([pos[n]])
	var cl := (walk.get("clear") as PackedFloat32Array)[n] - 0.4
	if cl < 0.8:
		return out
	for j: int in walk.call("around", pos[n], 1.7):
		var dy := absf(pos[j].y - pos[n].y)
		if dy > 0.05 and dy < 1.6:
			return out
	for r: float in [0.8, 1.6]:
		if r > cl:
			break
		for k in 6:
			out.append(pos[n] + Vector3(r, 0, 0).rotated(Vector3.UP, TAU * (k + float(n % 7) / 7.0) / 6.0))
	return out


## a few steps from a place, where nobody stands: to wait there, or to say to whoever comes after what there was -> [place of the web, spot]
func _near_spot(n: int, i: int, far := 4.5, bare := true) -> Array:
	var pos: PackedVector3Array = walk.get("pos")
	var room: PackedStringArray = walk.get("room")
	var clear: PackedFloat32Array = walk.get("clear")
	var cls: int = citizens[i]["trust"]
	if not P.call("gets_to", cls, n):
		cls = KEEPER
	var row: Array = []
	for j: int in walk.call("around", pos[n], far):
		if absf(pos[j].y - pos[n].y) > 0.7 or clear[j] < 0.3 or not P.call("gets_to", cls, j):
			continue
		row.append([pos[j].distance_to(pos[n]) + (0.0 if room[j] == room[n] else 4.0) + _h(i, j) * 1.5 + (3.0 if j == n else 0.0), j])
	row.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_toil += 0.5
	for q: Array in row:
		var j: int = q[1]
		for p: Vector3 in _spots(j):
			if p.distance_to(pos[n]) < 0.62 or _stands.has(_square(p)) or not _open(p, i, bare):
				continue
			if not _few_steps(cls, n, j):
				break
			return [j, p]
	if far < 9.0:
		return _near_spot(n, i, 11.0, bare)
	return _near_spot(n, i, 18.0, false) if bare else [n, pos[n]]


## is it really near by, on foot, there and back? (a bridge may pass three metres off, and a grille has another side)
func _few_steps(cls: int, a: int, b: int) -> bool:
	if a == b:
		return true
	var pos: PackedVector3Array = walk.get("pos")
	var most := 3.0 + 1.8 * pos[a].distance_to(pos[b])
	for w: RefCounted in [walk.call("leg", cls, a, b), walk.call("leg", cls, b, a)]:
		if (w.get("ids") as PackedInt32Array).is_empty() or float(w.get("m")) > most:
			return false
	return true


## where one stands to fill or to empty a store: the nearest spot nobody stands at, in the same room, a few steps off at the most -> [place of the web, spot]
func _beside(q: Dictionary, i: int) -> Array:
	if not q.has("near"):
		var pos: PackedVector3Array = walk.get("pos")
		var room: PackedStringArray = walk.get("room")
		var o: Vector3 = pos[int(q["node"])]
		var far := 5.0 if q["zone"] in ["front", "road"] else 3.2
		var row: Array = []
		for j: int in walk.call("around", o, far):
			if room[j] == room[int(q["node"])] and absf(pos[j].y - o.y) < 0.6 and int(q["open"]) & ~int(_opens(j)) == 0:
				row.append([pos[j].distance_squared_to(o), j])
		row.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
		var out := PackedInt32Array()
		for r: Array in row.slice(0, 14):
			out.append(r[1])
		if out.is_empty():
			out.append(int(q["node"]))
		q["near"] = out
	var near: PackedInt32Array = q["near"]
	var pos1: PackedVector3Array = walk.get("pos")
	for bare: bool in [true, false]:
		for j: int in near:
			if _open(pos1[j], i, bare):
				return [j, pos1[j]]
		for j: int in near:
			for p: Vector3 in _spots(j):
				if _open(p, i, bare):
					return [j, p]
	return _near_spot(near[posmod(i, near.size())], i)


## whose trust opens the way to a place of the web, a bit each
func _opens(j: int) -> int:
	var m := 0
	for cls in 6:
		if P.call("gets_to", cls, j):
			m |= 1 << cls
	return m


## somewhere to stand in a room: a place of the web with an arm's length of floor round it, that nobody stands at and nobody sits at -> [place of the web, spot]
func _spot_in(room: String, k: int, who: int) -> Array:
	if not _rooms.has(room):
		_spots_of(room)
	var row: PackedInt32Array = _rooms[room][0]
	if row.is_empty():
		return [int(citizens[who]["node"]), citizens[who]["mv_at"]]
	var pos: PackedVector3Array = walk.get("pos")
	_toil += 0.5
	var nb: int = _rooms[room][1]
	for j in mini(nb, 90):
		var i := row[(posmod(k * 31, nb) + j) % nb]
		if not _stands.has(_square(pos[i])) and _open(pos[i], who, false):
			return [i, pos[i]]
	_toil += 1.0
	var from := posmod(k * 31, row.size())
	for j in mini(row.size(), 24):
		var i := row[(from + j) % row.size()]
		for p: Vector3 in _spots(i):
			if not _stands.has(_square(p)) and _open(p, who, true):
				return [i, p]
	for j in mini(row.size() - nb, 16):
		var i := row[nb + (from + j) % (row.size() - nb)]
		if _open(pos[i], who, false):
			return [i, pos[i]]
	return _near_spot(row[from], who)


## the places of the web one can stand at in a room, in an order of their own: first those with no seat within an arm's length, and how many these are
func _spots_of(room: String) -> void:
	var out := PackedInt32Array()
	var clear: PackedFloat32Array = walk.get("clear")
	for i: int in (walk.get("in_room") as Dictionary).get(room, []):
		if clear[i] >= 0.55:
			out.append(i)
	if out.is_empty():
		for i: int in (walk.get("in_room") as Dictionary).get(room, []):
			out.append(i)
	var by: Array = []      # (first those with no seat within an arm's length)
	for i: int in out:
		by.append([_h(i, 77) + (0.0 if _bare((walk.get("pos") as PackedVector3Array)[i]) else 1.0), i])
	by.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var bare := 0
	for j in by.size():
		out[j] = (by[j] as Array)[1]
		bare += 1 if float((by[j] as Array)[0]) < 1.0 else 0
	_rooms[room] = [out, bare]


## no seat within an arm's length, whoever may sit in it
func _bare(p: Vector3) -> bool:
	var at: PackedVector3Array = P.get("s_at")
	for dy in [-1, 0, 1]:
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for s: int in _sits.get(_square(p, dx, dy, dz), []):
					if at[s].distance_to(p) < ARM:
						return false
	return true


## a free seat of a group for somebody: the one the week has for them, or the first one from a place of their own; -1 when there is none
## `b`: the block it is for, when a duty opens ropes that are closed to one otherwise
func _free_seat(c: Dictionary, key: String, want: int, b: Array = []) -> int:
	if key == "bed" or key.begins_with("room:") or key.begins_with("store:"):
		return -1
	if key == "cart.line" and G != null:      # (beside one's own cart, wherever in the line it stands)
		want = int(G.call("beside_cart", c))
	var i: int = c["i"]
	var all: PackedInt32Array = places[key]["seats"]
	if int(_busy.get(key, 0)) >= all.size():
		return -1
	var cls := _trust(c, b) if not b.is_empty() else int(c["trust"])
	if want >= 0 and want < all.size() and _is_free(all[want], i) and P.call("gets_to", cls, (P.get("s_node") as PackedInt32Array)[all[want]]):
		return all[want]
	var ss: PackedInt32Array = P.call("seats_for", key, cls)
	var n := ss.size()
	if n == 0:
		return -1
	var from := want % n if want >= 0 else int(_h(i, hash(key) & 0xFFFF) * n)
	var own := key == "table"
	if key == "pairs":      # (cushion and stand by turns. Nobody claps before an empty cushion: first the place opposite somebody, then a cushion of a pair nobody has)
		var sits: bool = not b.is_empty() and b[ACT] != "DEBATE"
		var bare := -1
		for k in n:
			var s := ss[(from + k) % n]
			var j := s - all[0]
			if not _is_free(s, i) or sits and j % 2 == 1:
				continue
			var o := all[j ^ 1] if (j ^ 1) < all.size() else s
			if not sits and (_taken[o] >= 0 or _spoken.has(o)):
				return s
			if bare < 0 and j % 2 == 0:
				bare = s
		if bare >= 0 or sits:
			return bare
	for k in n:
		var s := ss[(from + k) % n]
		if _is_free(s, i) and not (own and _owned(s, i)):
			return s
	return -1


## will the seat the week has for one be free by the time one is there? -> that seat, or -1
func _soon_free(c: Dictionary, nx: Array) -> int:
	var key: String = nx[KEY]
	var want: int = nx[SEAT]
	if want < 0 or key == "bed" or key == "cart.line" or key.begins_with("room:") or key.begins_with("store:"):
		return -1
	var all: PackedInt32Array = places[key]["seats"]
	if want >= all.size():
		return -1
	var s := all[want]
	var i: int = c["i"]
	if int(_spoken.get(s, i)) != i or not P.call("gets_to", _trust(c, nx), (P.get("s_node") as PackedInt32Array)[s]):
		return -1
	if int(nx[HOW]) & Week.EATS:      # (three have the same one, one after another: whoever sits there now will be gone)
		return s
	var j := _taken[s]
	if j < 0 or j == i:
		return s
	var o: Dictionary = citizens[j]
	var b: Array = o["cur"]
	if int(o["st"]) == 1:      # (on the way there: until when do they want it?)
		if not o["nx"] is Array or (o["nx"] as Array)[KEY] != key:
			return -1
		b = o["nx"]
	var til: int = b[TO]
	if int(b[HOW]) & Week.EATS and not (int(b[HOW]) & Week.PACKED) and int(o["st"]) == 0:
		til = clampi(til, int(o["t1"]) + MEAL_MIN, int(o["t1"]) + 26)
	return s if float(til) <= float(_m) + float(c.get("mins", 0.0)) + (14.0 if int(b[HOW]) & Week.HOLD else 6.0) else -1


## whose the places at the Table are, at each of the three sittings
func _whose() -> void:
	_owners.clear()
	var n := (places["table"]["seats"] as PackedInt32Array).size()
	for s in 3:
		var row := PackedInt32Array()
		row.resize(n)
		row.fill(-1)
		for c: Dictionary in citizens:
			if int(c["sit"]) == s and int(c["tseat"]) >= 0 and int(c["tseat"]) < n:
				row[int(c["tseat"])] = int(c["i"])
		_owners.append(row)


## is it the hour of somebody whose place at the Table this is? (`s`: a seat of it)
func _owned(s: int, i: int) -> bool:
	var h := posmod(_m, 1440)
	for k in 3:
		if h > int(Week.SIT[k]) - 22 and h < int(Week.SIT[k]) + 20:
			var o: int = (_owners[k] as PackedInt32Array)[s - (places["table"]["seats"] as PackedInt32Array)[0]]
			if o < 0 or o == i or bool(citizens[o]["away"]):
				continue
			var b: Variant = citizens[o].get("cur")
			if not b is Array or (b as Array)[KEY] != "sickbed":
				return true
	return false


func _is_free(s: int, i: int) -> bool:
	return (_taken[s] < 0 or _taken[s] == i) and int(_spoken.get(s, i)) == i


## which seat it will probably be: for finding out how long the way is
func _guess_seat(c: Dictionary, b: Array) -> int:
	var key: String = b[KEY]
	if key == "bed" or key.begins_with("room:") or key.begins_with("store:"):
		return -1
	var all: PackedInt32Array = places[key]["seats"]
	var want: int = b[SEAT] if key != "cart.line" or G == null else int(G.call("beside_cart", c))
	if want >= 0 and want < all.size() and P.call("gets_to", _trust(c, b), (P.get("s_node") as PackedInt32Array)[all[want]]):
		return all[want]
	var ss: PackedInt32Array = P.call("seats_for", key, _trust(c, b))
	return ss[int(_h(int(c["i"]), hash(key) & 0xFFFF) * ss.size())] if not ss.is_empty() else -1


func _trust(c: Dictionary, b: Array) -> int:
	if b[WHY] in ["the Putting Back", "one night in nine", "the keepers' food"]:
		return KEEPER
	# (whoever has been below by duty is let out again)
	var at := int(c.get("node", -1))
	return int(c["trust"]) if at < 0 or P.call("gets_to", int(c["trust"]), at) else KEEPER


## about how many minutes a way takes, before anybody has looked for it
func _about(a: Vector3, b: Vector3) -> float:
	return (absf(a.x - b.x) + absf(a.z - b.z) + 2.2 * absf(a.y - b.y)) / _mpm


# ================================================================================================================ the clock
func _at(c: Dictionary, minute: int) -> void:
	minute = maxi(minute, _m + 1)
	c["ev"] = minute
	if not _due.has(minute):
		_due[minute] = []
	(_due[minute] as Array).append(int(c["i"]))


func _wants_way(c: Dictionary, by: int) -> void:
	by = maxi(by, _m + 1)
	c["wq"] = by
	c["ev"] = -1
	if not _ask.has(by):
		_ask[by] = []
	(_ask[by] as Array).append(int(c["i"]))


func step_minutes(m: float) -> void:
	var to := clock_min + m
	while float(_m) + 1.0 <= to + 1e-6:
		clock_min = float(_m + 1)
		_tick(_m + 1)
		if not _live:      # (in the scene the frames between two minutes do this: tick_frame)
			for k in FRAMES:
				if not _ahead():
					break
	clock_min = to


func _tick(m: int) -> void:
	var t0 := Time.get_ticks_usec()
	_m = m
	_spent0 = walk.get("spent")
	_toil = 0.0
	if m % 1440 == 0:
		_midnight(m / 1440)
	_most = SUDDEN
	_now = float(m)
	_late.append_array(_due.get(m, []))
	_due.erase(m)
	var n := _some(LOT)
	_next_please()
	_rings(m)
	var t1 := Time.get_ticks_usec()
	_ways(m)
	var t2 := Time.get_ticks_usec()
	if G != null:
		G.call("tick", m)
	var t3 := Time.get_ticks_usec()
	metrics["ticks"] = int(metrics["ticks"]) + 1
	if m % 10 == 0 or _here < 0:
		_here = 0
		for c: Dictionary in citizens:
			if not bool(c["away"]):
				_here += 1
	metrics["person_min"] = float(metrics["person_min"]) + _here
	metrics["tick_us"] = int(metrics["tick_us"]) + t3 - t0
	metrics["worst_ms"] = maxf(float(metrics["worst_ms"]), (t3 - t0) / 1000.0)
	if t3 - t0 > 6000:
		slow.append([(t3 - t0) / 1000.0, m, (t1 - t0) / 1000.0, n, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0])
		if slow.size() > 24:
			slow.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			slow.resize(12)


## those whose minute it is get up, or have arrived, until it has cost so much -> how many
func _some(lot: float) -> int:
	var k := 0
	var n := 0
	while k < _late.size() and _toil < lot:
		var c: Dictionary = citizens[int(_late[k])]
		k += 1
		if int(c["ev"]) < 0 or int(c["ev"]) > _m:
			continue
		n += 1
		_toil += 1.0
		c["ev"] = -1
		if int(c["st"]) == 1:
			_arrive(c)
		else:
			_leave(c)
	_late = _late.slice(k)
	return n


## a seat has become free: whoever has stood there longest has it
func _next_please() -> void:
	while not _freed.is_empty():
		var keys := {}
		for key: String in _freed:
			keys[key] = true
		_freed.clear()
		for key: String in keys:
			var q: Array = _line.get(key, [])
			var empty: Array = []
			for s: int in places[key]["seats"]:
				if _taken[s] < 0:
					empty.append(s)
			var k := 0
			while k < q.size() and not empty.is_empty():
				var c: Dictionary = citizens[int(q[k])]
				if not c.has("waits") or c["waits"] != key:
					q.remove_at(k)
					continue
				var b: Array = c["nx"]
				var s := _one_of(c, key, b[SEAT], empty)
				if s < 0 or c.has("asked") and s != int(c["asked"]) and _m - int(c.get("since", _m)) < 9:      # (one's own will be free in a moment)
					k += 1
					continue
				q.remove_at(k)
				c.erase("waits")
				_unasked(c)
				_go(c, b, _target(c, b, s))
				empty.erase(s)
			if q.is_empty():
				_line.erase(key)


## one of the empty seats of a place for somebody who stands there: their own, or the first they may have
func _one_of(c: Dictionary, key: String, want: int, empty: Array) -> int:
	if key == "cart.line":
		return _free_seat(c, key, want)
	var i: int = c["i"]
	var node: PackedInt32Array = P.get("s_node")
	var cls := _trust(c, c["nx"]) if c["nx"] is Array else int(c["trust"])
	var all: PackedInt32Array = places[key]["seats"]
	if want >= 0 and want < all.size() and _is_free(all[want], i) and P.call("gets_to", cls, node[all[want]]):
		return all[want]
	for s: int in empty:
		if int(_spoken.get(s, i)) == i and P.call("gets_to", cls, node[s]) and not (key == "table" and _owned(s, i)):
			return s
	return -1


func _midnight(d: int) -> void:
	still_day = posmod(d, 7) == 3
	W.call("day", d + 1)


## the ways that will be wanted soonest are looked for first
func _ways(m: int) -> void:
	for k in range(m, m + 420):
		if not _ask.has(k):
			continue
		var q: Array = _ask[k]
		while not q.is_empty():
			if float(walk.get("spent")) - _spent0 >= (SEARCH if k > m else SUDDEN):
				metrics["searches"] = int(walk.get("asked"))
				if k == m:      # (the rest of those who should go now find out in a minute)
					for i: int in q:
						if int(citizens[i]["wq"]) == m:
							_wants_way(citizens[i], m + 1)
					_ask.erase(m)
				return
			var c: Dictionary = citizens[int(q.pop_back())]
			if int(c["wq"]) != k:
				continue
			c["wq"] = -1
			_look(c)
		_ask.erase(k)
	_in_good_time(_spent0 + SEARCH * 0.7)
	metrics["searches"] = int(walk.get("asked"))


## when nobody has to know a way soon, the ways of the day that comes are looked for, one person after another
func _in_good_time(until: float) -> bool:
	var d := (_m + 1200) / 1440
	if int(_warm[0]) != d:
		_warm = [d, 0]
	if int(_warm[1]) >= citizens.size():
		return false
	var most := int(_warm[1]) + 9      # (their day has to be written out for it, and that costs more than the ways do once most of them are known)
	while int(_warm[1]) < mini(most, citizens.size()) and float(walk.get("spent")) < until:
		var c: Dictionary = citizens[int(_warm[1])]
		_warm[1] = int(_warm[1]) + 1
		if c["away"]:
			continue
		var L: Array = W.call("blocks", c["i"], d)
		var was := -1
		for b: Array in L:
			var key: String = b[KEY]
			var n := -1
			if key == "bed":
				n = int(c["bed_node"])
			elif places.has(key):
				if bool(places[key]["hid"]):
					n = int(places[key]["node"])
				else:
					var s := _guess_seat(c, b)
					n = int((P.get("s_node") as PackedInt32Array)[s]) if s >= 0 else -1
			if was >= 0 and n >= 0 and was != n:
				var cls: int = c["trust"]
				if not P.call("gets_to", cls, was) or not P.call("gets_to", cls, n):
					cls = KEEPER
				walk.call("way", cls, was, n)
			was = n
	return true


# ================================================================================================================ one after another
## the next thing the week has, from tomorrow's list when today's is done; what is over already is left out
func _following(c: Dictionary) -> Array:
	if c.has("rest"):      # (what one broke off for a bowl)
		var r: Array = c["rest"]
		c.erase("rest")
		if int(r[TO]) - _m > 26:
			return [_m, r[TO], r[KEY], r[ACT], r[WORK], r[LOAD], r[HOW], r[SEAT], r[WHY]]
	if c.has("hopes"):      # (the bench one could not have: is it empty now?)
		var h: Array = c["hopes"]
		c.erase("hopes")
		var from := maxi(_m + 10, int((c["cur"] as Array)[TO]))
		if int(h[TO]) - from > 24 and _time_for(c, h[KEY], from, _after_that(c)):
			c["hoping"] = true
			return [from, h[TO], h[KEY], h[ACT], h[WORK], h[LOAD], h[HOW], h[SEAT], h[WHY]]
	c.erase("hoping")
	var L: Array = c["L"]
	var k := int(c["bi"]) + 1
	for guard in 60:
		if k >= L.size():
			c["day"] = int(c["day"]) + 1
			L = W.call("blocks", c["i"], c["day"])
			c["L"] = L
			k = 0
			if L.is_empty():
				continue
		var b: Array = L[k]
		var how: int = b[HOW]
		if how & Week.LATE and _needed(c, L, k):      # (a bowl that may be left out, but not when the next is too far off)
			how &= ~Week.LATE
			b = b.duplicate()
			b[HOW] = how
			L[k] = b
		if (int(b[TO]) <= _m + (18 if how & Week.LATE else 3) and not (how & Week.EATS and int(b[TO]) > _m - 60 and not (how & (Week.PACKED | Week.LATE)))) and int(b[TO]) - int(b[AT]) >= 0 and b[ACT] != "SLEEP" and b[KEY] != "crown":
			metrics["skipped"] = int(metrics["skipped"]) + 1
			k += 1
			continue
		c["bi"] = k
		return b
	return c["cur"]


## is the bowl in row k one that one cannot do without: is it longer than that from the last to the one after it?
func _needed(c: Dictionary, L: Array, k: int) -> bool:
	var last := maxi(int(c["fed"]), int(c["woke"]))
	for j in range(k + 1, L.size()):
		if int((L[j] as Array)[HOW]) & Week.EATS and int((L[j] as Array)[HOW]) & Week.LATE == 0:
			return int((L[j] as Array)[AT]) - last > 390
	return false


## what the week has for one after what it has next, as far as one looks ahead from here
func _after_that(c: Dictionary) -> Array:
	var L: Array = c["L"]
	var k := int(c["bi"]) + 1
	return L[k] if k < L.size() else []


## is it worth while to go to `key`, being on one's way by `from`, before `then` begins? A quarter of an hour there at the least
func _time_for(c: Dictionary, key: String, from: int, then: Array) -> bool:
	if then.is_empty() or key.begins_with("store:") or str(then[KEY]).begins_with("store:"):
		return true
	var p: Vector3 = W.call("_middle", key, c)
	var q: Vector3 = W.call("_middle", then[KEY], c)
	return from + (_about(c["mv_at"], p) + _about(p, q)) * 1.2 + 15.0 < float(then[AT])


## one has come to a place, or something else begins there
func _begin(c: Dictionary, b: Array) -> void:
	var was: String = c["act"]
	c["cur"] = b
	c["st"] = 0
	c["act"] = b[ACT] if not still_day or not (b[ACT] in ["TALK", "DEBATE"]) else "SIT"
	if c["act"] == "WALK" and not c["away"]:      # (one is there now)
		c["act"] = "STAND"
	c["work"] = b[WORK]
	c["load"] = b[LOAD]
	c["why"] = b[WHY]
	c["t1"] = float(_m)
	if was == "SLEEP" and b[ACT] != "SLEEP":
		c["woke"] = _m
	if int(b[HOW]) & Week.EATS:
		_eat(c, b)
	elif b[ACT] == "SLEEP" and was != "SLEEP":
		_measure_gap(c)
	if c["act"] == "KORA" and _loop_of(c) != null:
		_onto_the_round(c)
	_rest_pose(c)
	if G != null:
		G.call("begins", c, b)
	if bool(b[HOW] & Week.LOADS) and G != null:
		return      # (a porter: the goods' own list says what is next, until the hours are over)
	_think(c)


## what comes next, and by when must the way to it be known
func _think(c: Dictionary) -> void:
	var r: Dictionary = KTownTask.choose(_chain, c, {"now": float(_m)})
	if r.is_empty():
		_at(c, _m + 5)


func _held(c: Dictionary, _t: Dictionary) -> bool:
	return c.has("relief")

func _stay(_c: Dictionary, _t: Dictionary) -> Dictionary:
	return {}

func _carries(c: Dictionary, _t: Dictionary) -> bool:
	return G != null and c.has("job")

func _load(_c: Dictionary, _t: Dictionary) -> Dictionary:
	return KTownTask.done()


## what is not broken off for a handful of tsampa
const UNBROKEN := ["SLEEP", "DRILL", "KORA", "KNEEL", "CARRY", "SICK", "BOW"]

## has one been up for longer than one should without a bowl, and does none come in time? Then `bite` is when one stops for it, in the middle of what one is at
func _famished(c: Dictionary, _t: Dictionary) -> bool:
	var b: Array = c["cur"]
	if bool(c["guest"]) or int(b[HOW]) & (Week.EATS | Week.LOADS | Week.FILE) or b[ACT] in UNBROKEN or c["away"] or c.has("rest"):
		return false
	var last := maxi(int(c["fed"]), int(c["woke"]))
	if int(b[TO]) < last + 240 or int(b[TO]) - _m < 20 or _m < int(c.get("tried", -999)) + 120:      # (whatever comes after will be asked again)
		return false
	if not KTownNeeds.hungry(_pol, {"fed_t": float(last)}, float(_next_meal(c))):
		return false
	var when := clampi(last + 325, _m + 1, int(b[TO]) - 12)
	if G != null and not bool(G.call("has_bag", int(c["i"]))) and (int(b[HOW]) & Week.HOLD or b[KEY] in POSTS):
		return false
	c["bite"] = when
	return true


## when one will sit down to a bowl again, or lie down
func _next_meal(c: Dictionary) -> int:
	var L: Array = c["L"]
	for k in range(int(c["bi"]) + 1, L.size()):
		var q: Array = L[k]
		if int(q[HOW]) & Week.EATS:
			return int(q[AT])
		if q[ACT] == "SLEEP":
			return int(q[AT]) - 40
	for q: Array in W.call("blocks", c["i"], int(c["day"]) + 1):
		if int(q[HOW]) & Week.EATS:
			return int(q[AT])
		if q[ACT] == "SLEEP":
			return int(q[AT]) - 40
	return 1 << 40


## out of the fold of one's own robe, where one is: a handful of tsampa. What one was at goes on after it
func _from_the_bag(c: Dictionary, when: int) -> void:
	var b: Array = c["cur"]
	c["rest"] = b
	c["cur"] = [b[AT], when, b[KEY], b[ACT], b[WORK], b[LOAD], b[HOW], b[SEAT], b[WHY]]
	c["nx"] = [when, when + 11, b[KEY], "EAT", "", "bowl", Week.EATS | Week.PACKED | (int(b[HOW]) & Week.HOLD), b[SEAT], b[WHY] if b[WHY] in ["the Putting Back", "one night in nine", "the keepers' food"] else "a bowl between"]
	_queue(c)


func _bowl_near(c: Dictionary, _t: Dictionary) -> Dictionary:
	var when: int = c["bite"]
	c.erase("bite")
	c["tried"] = when
	metrics["bowls"] = int(metrics["bowls"]) + 1
	if G == null or bool(G.call("has_bag", int(c["i"]))):
		_from_the_bag(c, when)
		return KTownTask.done()
	var key: String = {"restore": "res.eat", "run": "res.eat", "cells": "res.eat", "catalogue": "read", "stacks": "read", "school": "mess", "press": "han.eat", "hands": "han.eat", "tithe": "han.eat", "front": "ward.hall.h", "keepers": "kee.eat", "neck": "kee.eat", "glass": "kee.eat", "debate": "deb.bench", "garden": "deb.bench"}.get(c["side"], "table")
	if key == "kee.eat" and int(c["trust"]) != KEEPER or key == "deb.bench" and not bool(P.call("feeds", "deb")):
		key = "table"
	if key in ["res.eat", "read"] and int(c["trust"]) in [0, 1, 5]:      # (behind the third ropes)
		key = "mess" if int(c["trust"]) == 1 else "table"
	if key == "ward.hall.h" and int(c["trust"]) == 5 and _m % 2 == 0:
		key = "ward.hall.m"
	var b: Array = c["cur"]
	c["rest"] = b
	c["cur"] = [b[AT], when, b[KEY], b[ACT], b[WORK], b[LOAD], b[HOW], b[SEAT], b[WHY]]
	c["nx"] = [when + 9, when + 27, key, "EAT", "", "bowl", Week.EATS, -1, "a bowl between"]
	_queue(c)
	return KTownTask.done()


func _by_the_week(c: Dictionary, _t: Dictionary) -> Dictionary:
	c["nx"] = _following(c)
	_queue(c)
	return KTownTask.done()


func _queue(c: Dictionary) -> void:
	var b: Array = c["cur"]
	var nx: Array = c["nx"]
	_expected(c, nx)
	if _stays(c, b, nx):      # (the next thing is done in the same place)
		var at := int(nx[AT])
		if int(b[HOW]) & Week.EATS:
			at = maxi(at, _m + MEAL_MIN)
		_at(c, at)
		c["way"] = []
		return
	# (as a rule an hour ahead; at the latest when one might have to go)
	var tg := _target(c, nx, _guess_seat(c, nx))
	var w := _about(c["mv_at"], tg[2]) * 1.8 + float(tg[6]) + 9.0
	var cls := _trust(c, nx)
	if int(tg[1]) != int(c["node"]) and walk.call("known", cls, c["node"], tg[1]):
		w = maxf(w * 0.6, float(walk.call("metres", walk.call("way", cls, c["node"], tg[1]))) / _mpm + float(tg[6]) + float(EARLY.get(nx[KEY], 4.0)) + 4.0)
	var by := mini(int(b[TO]), int(nx[AT]) - int(w)) - 3
	_wants_way(c, by - int(_h(int(c["i"]), by, 23) * clampf(float(by - _m) * 0.75, 0.0, 34.0)))


## who comes next to a post
func _expected(c: Dictionary, nx: Array) -> void:
	if c.has("due_at"):
		(_relief[c["due_at"]] as Dictionary).erase(int(c["i"]))
		c.erase("due_at")
	if int(nx[HOW]) & Week.HOLD and POSTS.has(nx[KEY]):
		if not _relief.has(nx[KEY]):
			_relief[nx[KEY]] = {}
		_relief[nx[KEY]][int(c["i"])] = int(nx[AT])
		c["due_at"] = nx[KEY]


## may one leave one's post? When enough others are there; or when nobody is to come after one; or after an hour and a quarter all the same
func _relieved(c: Dictionary, b: Array, nx: Array) -> bool:
	var key: String = b[KEY]
	if not (int(b[HOW]) & Week.HOLD) or not POSTS.has(key) or nx[KEY] == key or _m > int(b[TO]) + 75:
		return true
	var i: int = c["i"]
	var there := 0
	for j: int in _guards.get(key, {}):
		there += 1 if j != i and int(citizens[j]["st"]) == 0 else 0
	if there >= int(POSTS[key]):
		return true
	var here: Dictionary = _guards.get(key, {})
	for j: int in _relief.get(key, {}):
		if j == i or here.has(j) or int(_relief[key][j]) > _m + 45 or int(_relief[key][j]) < _m - 90:
			continue
		var o: Dictionary = citizens[j]
		if int(o["st"]) == 0 and o.has("on_post") and int((o["cur"] as Array)[TO]) <= _m and i < j:      # (each waits for the other: one of them goes first)
			continue
		return false
	return true


## a bowl at a table, and not one out of the bag at one's post or bench
static func _at_a_hall(how: int) -> bool:
	return how & Week.EATS != 0 and how & (Week.PACKED | Week.HOLD) == 0


func _stays(c: Dictionary, b: Array, nx: Array) -> bool:
	if b[KEY] != nx[KEY] or b[ACT] == "KORA" or nx[ACT] == "KORA":
		return false
	if int(c["seat"]) < 0 and int(nx[HOW]) & Week.HOLD and not (int(nx[HOW]) & Week.EATS) and _is_bench(nx):      # (one has stood by, and now the post is one's own)
		return false
	if int(c["seat"]) < 0 and int(b[HOW]) & Week.PACKED and not (int(nx[HOW]) & (Week.EATS | Week.LOADS)) and _is_bench(nx):      # (one has eaten standing: is there a place now to work at?)
		return false
	return int(nx[SEAT]) < 0 or int(c["seat"]) < 0 or int(b[SEAT]) == int(nx[SEAT]) or (places.has(nx[KEY]) and (places[nx[KEY]]["seats"] as PackedInt32Array).size() > int(nx[SEAT]) and (places[nx[KEY]]["seats"] as PackedInt32Array)[int(nx[SEAT])] == int(c["seat"]))


## the way is known: when does one set out, and is there time for something else before?
func _look(c: Dictionary) -> void:
	var b: Array = c["cur"]
	var nx: Array = c["nx"]
	var i: int = c["i"]
	var tg := _target(c, nx, _guess_seat(c, nx))
	var w: Array = walk.call("way", _trust(c, nx), c["node"], tg[1])
	var pace := _pace(c, nx)
	var mins := float(walk.call("metres", w)) / pace + float(tg[6]) + float(c["inside"])
	if tg[1] != c["node"] and w.is_empty() and not _both_inside(c, tg):
		_no_way(c, nx)
		return
	if _both_inside(c, tg):
		mins = float(tg[6]) + float(c["inside"])
	var early: float = float(EARLY.get(nx[KEY], 4.0)) * _h(i, int(nx[AT]), 13) + 1.0
	var must := int(floor(float(nx[AT]) - mins - early))
	var to: int = b[TO]
	if int(b[HOW]) & Week.EATS and not (int(b[HOW]) & Week.PACKED):
		to = clampi(to, _m + MEAL_MIN, _m + 26)
	var leave := to
	var how: int = b[HOW]
	if not (how & Week.HOLD) and EARLY.has(b[KEY]) and not (how & Week.EATS and not (how & Week.PACKED)):      # (seven hundred do not get up in one minute)
		to += int(_h(i, to, 19) * 7.0)
		leave = to
	var over: bool = how & Week.HOLD and must > to + 2 and int(c["seat"]) >= 0 and not c.get("idle", false)      # (the watch is over, and there is time)
	if how & Week.HOLD:
		leave = to if over else maxi(to, must)
	elif int(nx[HOW]) & Week.FIRM and must < to:
		leave = maxi(must, _m + (MEAL_MIN if how & Week.EATS else 3))
	elif must > to:
		leave = must
	if int(nx[HOW]) & Week.LATE and leave + mins > float(nx[TO]) - 9.0:      # (no time for it)
		metrics["skipped"] = int(metrics["skipped"]) + 1
		if int(nx[HOW]) & Week.EATS and how & (Week.EATS | Week.LOADS | Week.FILE) == 0 and not (b[ACT] in UNBROKEN) and to > _m + 14 and not c["ward"] and G != null and bool(G.call("has_bag", i)):
			_from_the_bag(c, clampi(int(nx[AT]), _m + 1, to - 12))      # (then out of the bag, where one is)
			return
		c["nx"] = _following(c)
		_queue(c)
		return
	if int(nx[HOW]) & ~Week.WHOLE == 0 and nx[ACT] != "SLEEP" and not c.has("hoping") and not c["away"] and not bool(tg[5]) and nx[KEY] != b[KEY] and _of_the_week(c, nx):
		var then := _after_that(c)      # (it is a long way there, and one would have to get up again at once)
		if not then.is_empty() and int(then[HOW]) & Week.FIRM and not str(then[KEY]).begins_with("store:"):
			var on := _about(tg[2], W.call("_middle", then[KEY], c)) * 1.25 + 3.0
			if float(then[AT]) - on - float(leave) - mins < 9.0 and mins + on > 14.0:
				metrics["skipped"] = int(metrics["skipped"]) + 1
				c["nx"] = _following(c)
				_queue(c)
				return
	if how & Week.WHOLE:      # (one stays to the end of it, and is a little late for the next)
		leave = maxi(leave, int(b[TO]) - 1)
	var beyond: bool = int(c["node"]) >= 0 and not c["ward"] and not P.call("gets_to", int(c["trust"]), int(c["node"]))      # (below by duty: one goes up again when it is done)
	if beyond:
		leave = mini(leave, maxi(to, _m + 1)) if not (how & Week.HOLD) else leave
	elif must - to > 17 and not c["away"] and _idle(c, to, must, tg):
		return
	elif must - to > 24 and b[ACT] == "STAND" and str(b[KEY]).begins_with("room:") and not c["away"] and _idle(c, to, must, tg, true):
		return
	elif _at_a_hall(how) and must > to and not c["away"] and not c["ward"]:      # (the seat is wanted: something not quite so near, or one goes on ahead)
		if must - to > 24 and _idle(c, to, must, tg, true):
			return
		if must - to < 13 or not _at_a_hall(int(nx[HOW])):
			leave = to
	if over:
		var hush_ := posmod(to / 1440, 7) == 3
		c["then"] = nx
		if POSTS.has(b[KEY]):      # (a few steps off, with whoever comes after)
			c["nx"] = [to, must, "room:aside", "STAND" if hush_ else "TALK", "", "", 0, -1, "says what there was"]
		else:                      # (where one sat; three hundred who looked on do not all get up at once)
			c["nx"] = [to, must, b[KEY], "SIT" if hush_ else "TALK", "", "", 0, b[SEAT], "says what there was"]
		c["idle"] = true
		_at(c, to)
		return
	c["mins"] = mins
	_at(c, leave)


## is it the week's own next thing, and not something one has thought of on the way?
static func _of_the_week(c: Dictionary, nx: Array) -> bool:
	var L: Array = c["L"]
	var k: int = c["bi"]
	return k >= 0 and k < L.size() and is_same(L[k], nx)


func _pace(c: Dictionary, b: Array) -> float:
	if int(b[HOW]) & Week.LOADS:
		return KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS) if b[LOAD] != "" else _mpm
	if int(b[HOW]) & Week.FILE:
		return KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS) if c["guest"] else KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS)
	return _mpm


func _both_inside(c: Dictionary, tg: Array) -> bool:
	return bool(c["ward"]) and bool(tg[5]) and float(tg[6]) > 0.0 and int(tg[1]) == int(c["node"])


func _no_way(c: Dictionary, nx: Array) -> void:
	metrics["lost"] = int(metrics["lost"]) + 1
	var k := "%s: %s > %s" % [c["calling"], (c["cur"] as Array)[KEY], nx[KEY]]
	if not unseated.has("no way " + k):
		unseated["no way " + k] = 0
	unseated["no way " + k] = int(unseated["no way " + k]) + 1
	c["nx"] = _following(c)
	_queue(c)


## a quarter of an hour or more over: something near by, on the way if it can be
## `far`: it may be a good way off, for there is no staying here
func _idle(c: Dictionary, to: int, must: int, tg: Array, far := false) -> bool:
	var b: Array = c["cur"]
	var i: int = c["i"]
	if c.get("idle", false) or bool(c["ward"]):
		return false
	if b[KEY] == "bed":      # (one in eight is up a little before they need to be)
		if _h(i, must / 1440, 3) < 0.88:
			return false
		to = maxi(to, must - 24)
	var row: Array = []
	row.append_array(NEAR.get(c["side"], []))
	var z: String = (P.get("zones") as Array)[(walk.get("zone") as PackedInt32Array)[int(tg[1])]]
	if z != c["side"]:
		row.append_array(NEAR.get(z, []))
	if row.is_empty():
		return false
	var best := []
	var bd := 1e9
	var gap := float(must - to)
	var still := posmod(must / 1440, 7) == 3
	for k in (row.size() if far else 4):
		var q: Array = row[(int(_h(i, _m, 17) * row.size()) + k * 7) % row.size()] if far else row[int(_h(i, _m + k, 17) * row.size()) % row.size()]
		if q[0] == b[KEY] or (still and q[1] in ["TALK", "DEBATE"] and q[0] == "circles") or float(_busy.get(q[0], 0)) > 0.6 * (places[q[0]]["seats"] as PackedInt32Array).size():      # (the rest is for those who are to be there)
			continue
		var s := _free_seat(c, q[0], -1)
		if s < 0:
			continue
		var p: Vector3 = P.get("s_at")[s]
		var more := _about(c["mv_at"], p) + _about(p, tg[2]) - _about(c["mv_at"], tg[2])
		if more < bd and more < (minf(gap * 0.4, 16.0) if far else minf(gap * 0.16, 6.0)):
			bd = more
			best = [q[0], q[1], s]
	if best.is_empty():
		if far and gap > 22.0 and _to_the_round(c, c["nx"], tg[2]) < minf(gap * 0.4, 12.0):
			_unasked(c)
			c["then"] = c["nx"]
			c["nx"] = [to, must, "wheels", "KORA", "", "", 0, -1, "has a little time"]
			c["idle"] = true
			_at(c, to)
			return true
		return false
	if far and _longer_by(c, int(P.get("s_node")[best[2]]), int(tg[1])) > minf(gap - 10.0, 18.0):
		return false
	metrics["idle"] = int(metrics["idle"]) + 1
	_unasked(c)
	_spoken[best[2]] = i
	c["asked"] = best[2]
	var act: String = best[1]
	if still and act in ["TALK", "DEBATE"]:
		act = "SIT"
	c["then"] = c["nx"]
	c["nx"] = [to, must, best[0], act, "", "book" if act == "READ_IN" else "", 0, (places[best[0]]["seats"] as PackedInt32Array).find(best[2]), "has a little time"]
	c["idle"] = true
	_at(c, to)
	return true


## how many minutes more it is by way of `n` than straight to `to`, on the ways one may go (in the Neck one does not turn back on a stair)
func _longer_by(c: Dictionary, n: int, to: int) -> float:
	var cls: int = c["trust"]
	var from: int = c["node"]
	var m := 0.0
	for q: Array in [[from, n, 1.0], [n, to, 1.0], [from, to, -1.0]]:
		if int(q[0]) == int(q[1]):
			continue
		var w: Array = walk.call("way", cls, q[0], q[1])
		if w.is_empty():
			return 999.0
		m += float(q[2]) * float(walk.call("metres", w))
	return m / _mpm


# ------------------------------------------------------------------ going and coming
func _leave(c: Dictionary) -> void:
	var b: Array = c["cur"]
	if G != null and int(b[HOW]) & Week.LOADS:
		G.call("calls", c)
		return
	var nx: Array = c["nx"]
	if c.has("waits"):
		_waited(c)
		return
	if _stays(c, b, nx):
		if c.get("idle", false) and c.has("then"):
			c["idle"] = false
			var then: Array = c["then"]
			c.erase("then")
			_begin_idle(c, nx, then)
		else:
			_begin(c, nx)
		return
	if not _relieved(c, b, nx):
		metrics["stood_by"] = int(metrics.get("stood_by", 0)) + 1
		_at(c, _m + 2)
		return
	var s := _soon_free(c, nx)
	if s < 0:
		s = _free_seat(c, nx[KEY], nx[SEAT], nx)
	if s < 0 and (int(nx[HOW]) & Week.HOLD or _ones_own(nx)):      # (a post, or a desk that is one's own today: one goes there all the same, and stands by until whoever has it gets up)
		s = _guess_seat(c, nx)
	_unasked(c)
	if c.has("hoping"):
		if s < 0:      # (not yet: one stays where one is, and thinks of something else in the end)
			if int(nx[TO]) - _m > 36 and _time_for(c, nx[KEY], _m + 11, _after_that(c)):
				_at(c, _m + 11)
			else:
				c["nx"] = _following(c)
				_queue(c)
			return
		c.erase("hoping")
	if s < 0 and not (int(nx[HOW]) & (Week.EATS | Week.HOLD | Week.FIRM | Week.LOADS)) and _is_bench(nx) and not c.get("idle", false):
		var x := _instead(c, nx)      # (every bench is taken: one hears that before one goes there)
		if not x.is_empty():
			metrics["instead"] = int(metrics.get("instead", 0)) + 1
			nx = x
			c["nx"] = nx
			s = _free_seat(c, nx[KEY], nx[SEAT])
	_go(c, nx, _target(c, nx, s))


func _is_bench(nx: Array) -> bool:
	var key: String = nx[KEY]
	return key != "bed" and not key.begins_with("room:") and not key.begins_with("store:") and not (key in ROOMY) and nx[ACT] != "KORA" and not bool(places[key]["hid"])


func _unasked(c: Dictionary) -> void:
	if c.has("asked"):
		if int(_spoken.get(c["asked"], -1)) == int(c["i"]):
			_spoken.erase(c["asked"])
		c.erase("asked")


## is it a place of one or two, and one's own from the hour one came for: the reader's desk, the lectern, the gong?
func _ones_own(nx: Array) -> bool:
	return int(nx[HOW]) & Week.FIRM != 0 and int(nx[HOW]) & Week.EATS == 0 and int(nx[SEAT]) >= 0 and places.has(nx[KEY]) and (places[nx[KEY]]["seats"] as PackedInt32Array).size() <= 4 and _m < int(nx[AT]) + 12


## stands where there is no seat: for a bowl a quarter of an hour, then one tries another hall; for a bench as long; at a post until it is one's own
func _waits(c: Dictionary, nx: Array) -> void:
	var key: String = nx[KEY]
	c["waits"] = key
	c["since"] = _m if not c.has("since") else c["since"]
	c["cur"] = [_m, nx[TO], key, "QUEUE" if _at_a_hall(int(nx[HOW])) else "STAND", "", nx[LOAD], int(nx[HOW]) & ~Week.EATS, -1, nx[WHY]]
	c["nx"] = nx
	c["st"] = 0
	c["act"] = (c["cur"] as Array)[ACT]
	c["work"] = ""
	c["load"] = nx[LOAD]
	c["why"] = nx[WHY]
	c["t1"] = float(_m)
	_rest_pose(c)
	if not _line.has(key):
		_line[key] = []
	(_line[key] as Array).append(int(c["i"]))
	_at(c, _m + (6 if _at_a_hall(int(nx[HOW])) else (4 if int(nx[HOW]) & Week.HOLD or _ones_own(nx) else 15)))


func _waited(c: Dictionary) -> void:
	var nx: Array = c["nx"]
	var key: String = nx[KEY]
	var how: int = nx[HOW]
	var s := _free_seat(c, key, nx[SEAT], nx)
	if s >= 0:
		_no_more_waiting(c)
		_go(c, nx, _target(c, nx, s))
		return
	var since := _m - int(c.get("since", _m))
	if _at_a_hall(how):
		var other := "" if since < 14 or c["guest"] and since < 30 else _other_hall(c, key)
		if other == "" and since < 45:
			_at(c, _m + 5)
			return
		_no_more_waiting(c)
		if other == "":      # (then not at all; a bowl between is found by whoever has been up too long)
			c["nx"] = _following(c)
			_queue(c)
			return
		metrics["turned"] = int(metrics.get("turned", 0)) + 1
		nx = [_m, _m + 18, other, "EAT", "", "bowl", Week.EATS, -1, nx[WHY]]
		c["nx"] = nx
		_go(c, nx, _target(c, nx, _free_seat(c, other, -1)))
		return
	if how & Week.HOLD and _m < int(nx[TO]) or _ones_own(nx):
		if s < 0 and P.call("gets_to", _trust(c, nx), c["node"]):      # (whoever sits there yet, and is done, hears that one has come)
			var g := _guess_seat(c, nx)
			if g >= 0 and _taken[g] >= 0 and _taken[g] != int(c["i"]):
				_makes_room(citizens[_taken[g]])
		_at(c, mini(_m + 5, int(nx[TO])))
		return
	_no_more_waiting(c)
	c["nx"] = _following(c)
	_queue(c)


func _no_more_waiting(c: Dictionary) -> void:
	_unasked(c)
	(_line.get(c["waits"], []) as Array).erase(int(c["i"]))
	c.erase("waits")
	c.erase("since")


## where else is there a bowl, for whoever finds a hall full
func _other_hall(c: Dictionary, key: String) -> String:
	if key.begins_with("ward."):
		return "ward.hall.m" if key != "ward.hall.m" else "ward.hall.h"
	for k: String in ["table", "mess", "table.g", "res.eat", "han.eat", "kit.eat"]:
		if k != key and _free_seat(c, k, -1) >= 0 and _about(c["mv_at"], P.get("s_at")[(places[k]["seats"] as PackedInt32Array)[0]]) < 30.0:
			return k
	return ""


## a bench is taken: something else in the same part of the house, for a while; then one looks again (`hopes`)
func _instead(c: Dictionary, nx: Array) -> Array:
	var i: int = c["i"]
	var row: Array = NEAR.get(places[nx[KEY]]["zone"], [])
	var until: int = nx[TO]
	var early := _m < int(nx[AT]) - 3 and until - int(nx[AT]) > 30      # (come before the hour: whoever has the bench yet gets up at it)
	var why := "the bench is not free yet" if early else "every bench is taken"
	if early:
		until = int(nx[AT]) + 2
	elif until - maxi(_m, int(nx[AT])) > 50:
		until = maxi(_m, int(nx[AT])) + 26
	for k in row.size():
		var q: Array = row[(k + i) % row.size()]
		if q[0] == nx[KEY] or (still_day and q[1] in ["TALK", "DEBATE"]):
			continue
		var s := _free_seat(c, q[0], -1)
		if s >= 0 and _about(c["mv_at"], P.get("s_at")[s]) < 16.0:      # (nobody goes down to the avenue because the step up here is taken)
			if until < int(nx[TO]):
				c["hopes"] = nx
			return [nx[AT], until, q[0], q[1], "", "book" if q[1] in ["READ_IN", "STUDY"] else "", 0, (places[q[0]]["seats"] as PackedInt32Array).find(s), why]
	if until < int(nx[TO]):
		c["hopes"] = nx
	if not early and until - _m > 16 and _to_the_round(c, nx, c["mv_at"]) < 12.0:
		return [nx[AT], until, "wheels", "KORA", "", "", 0, -1, why]
	return [nx[AT], until, "room:" + str(places[nx[KEY]]["room"]), "STAND", "", "", 0, -1, why]


## how many minutes it is to the Upper Round and from there to somewhere (as the crow walks), or a great many
func _to_the_round(c: Dictionary, nx: Array, to: Vector3) -> float:
	var l := _loop_of(c)
	if l == null or c["act"] == "KORA" or nx[KEY] == "wheels":
		return 999.0
	var p: Vector3 = (walk.get("pos") as PackedVector3Array)[_step_on(c, nx, l)]
	return _about(c["mv_at"], p) + _about(p, to) - _about(c["mv_at"], to)


## somebody is done where they are, and the next one stands there: they get up now, and wait for their hour elsewhere
func _makes_room(o: Dictionary) -> void:
	var b: Array = o["cur"]
	if int(o["st"]) != 0 or o.has("waits") or o["nx"] == null or int(b[TO]) > _m + 4 or int(o["ev"]) <= _m + 1 or int(b[HOW]) & (Week.WHOLE | Week.LOADS):
		return
	if not (int(b[HOW]) & Week.HOLD) and int(o["ev"]) - _m > 20:
		var nx: Array = o["nx"]
		if _idle(o, _m + 1, int(o["ev"]), _target(o, nx, _guess_seat(o, nx)), true):
			return
	_at(o, _m + 1)


## sets out: the seat is given back, the next one is taken
func _go(c: Dictionary, nx: Array, tg: Array) -> void:
	var i: int = c["i"]
	var round_: bool = c["act"] == "KORA" and int(c["st"]) == 0 and c.has("lap")
	if round_:      # (one steps off the Round where one has come to)
		_pose(c, false)
		c["node"] = c["on"]
	if not _landing and float(walk.get("spent")) - _spent0 > _most and not walk.call("known", _trust(c, nx), c["node"], tg[1]) and not _both_inside(c, tg):
		c["nx"] = nx
		var q: Array = c["cur"]
		if not (int(q[HOW]) & Week.LOADS):      # (what one was at is over all the same)
			c["cur"] = [q[AT], _m + 1, "", q[ACT], q[WORK], q[LOAD], 0, -1, q[WHY]]
		_at(c, _m + 1)
		return
	var w: Array = walk.call("way", _trust(c, nx), c["node"], tg[1])
	var hidden := _both_inside(c, tg)
	if w.is_empty() and tg[1] != c["node"] and not hidden:
		_no_way(c, nx)
		return
	_let_go(c)
	if round_:
		c["at"] = c["mv_at"]
		c["by"] = c["mv_at"]
		c.erase("lap")
	if c.has("asked") and int(c["asked"]) != int(tg[0]) and (int(tg[0]) >= 0 or (P.get("s_key") as PackedStringArray)[int(c["asked"])] != nx[KEY]):
		_unasked(c)
	if int(tg[0]) >= 0:
		if _at_a_hall(int(nx[HOW])) and float(walk.call("metres", w)) > 20.0:      # (a seat at a meal is nobody's until somebody sits in it)
			pass
		elif _taken[int(tg[0])] >= 0 and _taken[int(tg[0])] != i:      # (whoever sits there will have got up)
			_spoken[int(tg[0])] = i
			c["asked"] = tg[0]
		else:
			_unasked(c)
			_take(int(tg[0]), i)
	elif not bool(tg[5]) and int(tg[1]) >= 0:
		_stand(c, tg[2])
	var from: Vector3 = c["at"]
	c["st"] = 1
	c["way"] = w if not hidden else []
	c["tg"] = tg
	c["nx"] = nx
	c["pace"] = _pace(c, nx)
	c["t0"] = (_now if not _landing else float(_m)) + float(c["inside"])
	# from the seat to the floor beside it and on to the way, and the same at the other end
	var pre := PackedVector3Array([from])
	if int(c["seat"]) >= 0 and (c["by"] as Vector3).distance_to(from) > 0.25:
		pre.append(c["by"])
	var post := PackedVector3Array()
	if (tg[3] as Vector3).distance_to(tg[2]) > 0.25:
		post.append(tg[3])
	post.append(tg[2])
	c["pre"] = pre
	c["post"] = post
	var pos: PackedVector3Array = walk.get("pos")
	var a: Vector3 = pos[int(c["node"])] if int(c["node"]) >= 0 else from
	var e: Vector3 = pos[int(tg[1])] if int(tg[1]) >= 0 else tg[2]
	c["m0"] = _length(pre, a) if not bool(c["behind"]) else 0.0
	c["m1"] = float(walk.call("metres", c["way"]))
	c["m2"] = _length(post, e) if not bool(tg[5]) else 0.0
	c["seat"] = -1
	c["behind"] = false
	var total: float = float(c["m0"]) + float(c["m1"]) + float(c["m2"])
	if hidden:
		total = 0.0
	elif int(nx[HOW]) & Week.FILE:      # (one after the other: each comes to the far end so many metres behind the last)
		var fk := "%s|%s" % [nx[WHY], nx[KEY]]
		var there := float(c["t0"]) + total / float(c["pace"])
		var next: float = float(_files.get(fk, -1e9)) + _headway(c) / float(c["pace"])
		if there < next:
			c["t0"] = float(c["t0"]) + next - there
		_files[fk] = maxf(there, next)
	c["t2"] = float(c["t0"]) + total / float(c["pace"])      # (at the door; inside there may be some minutes more)
	c["t1"] = float(c["t2"]) + float(tg[6])
	c["act"] = "CARRY" if nx[LOAD] in ["pack", "sack", "bale", "tray", "pail", "jar", "basket", "wood"] and int(nx[HOW]) & (Week.FILE | Week.LOADS) else "WALK"
	c["load"] = nx[LOAD] if nx[LOAD] in ["pack", "sack", "bale", "tray", "pail", "jar", "basket", "wood", "broom", "book", "staff", "lamp"] else ""
	c["work"] = "carry" if c["act"] == "CARRY" else ""
	c["why"] = nx[WHY]
	if bool(c["away"]):      # (what one ate on the road nobody has counted)
		c["fed"] = _m
		c["woke"] = _m
	c["away"] = false
	if (c["cur"] as Array)[ACT] == "SLEEP":
		c["woke"] = _m
	if not bool(c["ward"]) or not hidden:
		c["hid"] = float(c["inside"]) > 0.5
	c["in_file"] = bool(int(nx[HOW]) & Week.FILE)
	if G != null:
		G.call("leaves", c, nx)
	_at(c, ceili(float(c["t1"])))


## metres between one and the next in a file: a carrier barefoot on a stair, or somebody with two beasts behind them
static func _headway(c: Dictionary) -> float:
	return 13.0 if c["calling"] in ["drover", "beast leader"] else (4.0 if c["guest"] else 1.6)


static func _length(p: PackedVector3Array, e: Vector3) -> float:
	var m := 0.0
	for k in range(1, p.size()):
		m += p[k - 1].distance_to(p[k])
	return m + (p[p.size() - 1].distance_to(e) if not p.is_empty() else 0.0)


func _take(s: int, i: int) -> void:
	if _taken[s] < 0:
		var key: String = (P.get("s_key") as PackedStringArray)[s]
		_busy[key] = int(_busy.get(key, 0)) + 1
	_taken[s] = i


func _let_go(c: Dictionary) -> void:
	var s: int = c["seat"]
	if s >= 0 and _taken[s] == int(c["i"]):
		_taken[s] = -1
		var key: String = (P.get("s_key") as PackedStringArray)[s]
		_busy[key] = int(_busy.get(key, 1)) - 1
		if _line.has(key):
			_freed.append(key)
	_unstand(c)


func _arrive(c: Dictionary) -> void:
	var nx: Array = c["nx"]
	var tg: Array = c["tg"]
	var i: int = c["i"]
	if int(nx[HOW]) & (Week.LOADS | Week.FILE) and c["load"] != "":      # (thirty kilograms on one's back is work, not a walk)
		metrics["carry_min"] = float(metrics["carry_min"]) + float(c["t2"]) - float(c["t0"])
	else:
		metrics["walk_min"] = float(metrics["walk_min"]) + float(c["t2"]) - float(c["t0"])
		c["walk"] = float(c["walk"]) + float(c["t2"]) - float(c["t0"])
	if int(nx[HOW]) & Week.FIRM and _m > int(nx[AT]) + 1:
		metrics["late"] = int(metrics["late"]) + 1
		var q: Array = late_by.get(nx[KEY], [0, 0, ""])
		if _m - int(nx[AT]) > int(q[1]):
			q = [int(q[0]), _m - int(nx[AT]), "%s from %s, %d m, set out at %02d:%02d for %02d:%02d" % [c["id"], (c["cur"] as Array)[KEY], roundi(float(c["m1"])), (int(c["t0"]) / 60) % 24, int(c["t0"]) % 60, (int(nx[AT]) / 60) % 24, int(nx[AT]) % 60]]
		late_by[nx[KEY]] = [int(q[0]) + 1, q[1], q[2]]
	if not legs.is_empty():
		var lk := "%s: %s > %s" % [c["calling"], (c["cur"] as Array)[KEY], nx[KEY]]
		legs[lk] = [int((legs.get(lk, [0, 0.0]) as Array)[0]) + 1, float((legs.get(lk, [0, 0.0]) as Array)[1]) + float(c["t2"]) - float(c["t0"])]
	var own := -1
	if int(tg[0]) >= 0 and _taken[int(tg[0])] != i:
		if _taken[int(tg[0])] < 0:
			_unasked(c)
		else:      # (somebody sits there still: one waits a few steps off. Whose watch is over gets up now)
			own = tg[0]
			_makes_room(citizens[_taken[own]])
			tg = [-1, tg[1], tg[3], tg[3], float(tg[4]), false, 0.0]      # (one has come as far as the floor beside it)
	if follow.has(i):
		(follow[i] as Array).append([int(c["t0"]), _m, nx[KEY], nx[ACT], roundi(float(c["m0"]) + float(c["m1"]) + float(c["m2"])), nx[AT], nx[TO], nx[WHY]])
	_put(c, nx, tg)
	if own >= 0 and int(nx[HOW]) & Week.LOADS:      # (whoever carried before is there yet: a few steps off, and to the first load from there)
		var sp3 := _near_spot(int(tg[1]), i)
		_go(c, nx, [-1, sp3[0], sp3[1], sp3[1], float(tg[4]), false, 0.0])
		return
	if int(tg[0]) < 0 and not bool(tg[5]) and not str(nx[KEY]).begins_with("room:") and not (int(nx[HOW]) & Week.LOADS) and nx[ACT] != "KORA" and nx[KEY] != "bed":
		if int(nx[HOW]) & Week.PACKED:      # (one has it with one, and sits down where there is room)
			var s3 := _free_seat(c, nx[KEY], nx[SEAT], nx)
			if s3 >= 0:
				_go(c, nx, _target(c, nx, s3))
				return
			if own >= 0:
				var sp2 := _near_spot(int(tg[1]), i)
				_go(c, nx, [-1, sp2[0], sp2[1], sp2[1], float(tg[4]), false, 0.0])
				return
			c.erase("since")
			_begin(c, nx)
			return
		if own >= 0 and _at_a_hall(int(nx[HOW])):      # (any other will do as well)
			var s2 := _free_seat(c, nx[KEY], -1)
			if s2 >= 0:
				_go(c, nx, _target(c, nx, s2))
				return
		if own >= 0:      # (a few steps off, then, and back when it is free)
			_stood_there(nx[KEY])
			var sp := _near_spot(int(tg[1]), i)
			_go(c, nx, [-1, sp[0], sp[1], sp[1], float(tg[4]), false, 0.0])
			return
		# (there was no seat when one left; perhaps there is now)
		var s := _free_seat(c, nx[KEY], nx[SEAT], nx)
		if s >= 0:
			_go(c, nx, _target(c, nx, s))
			return
		if nx[KEY] in ROOMY:
			c.erase("since")
			_begin(c, nx)
			return
		_stood_there(nx[KEY])
		if c.get("idle", false) and c.has("then"):
			c["idle"] = false
			c["nx"] = c["then"]
			c.erase("then")
			c["cur"] = [_m, _m + 1, nx[KEY], "STAND", "", "", 0, -1, nx[WHY]]
			c["act"] = "STAND"
			_rest_pose(c)
			_queue(c)
			return
		if not (int(nx[HOW]) & (Week.EATS | Week.HOLD)) and not _ones_own(nx):
			var x := _instead(c, nx)
			if not x.is_empty():
				c["nx"] = x
				_go(c, x, _target(c, x, _free_seat(c, x[KEY], x[SEAT])))
				return
		_waits(c, nx)
		return
	c.erase("since")
	if c.get("idle", false) and c.has("then"):      # (at the thing near by; what one is really on the way to comes after)
		c["idle"] = false
		var then: Array = c["then"]
		c.erase("then")
		_begin_idle(c, nx, then)
		return
	if _at_a_hall(int(nx[HOW])) and _m < int(nx[AT]) - 12 and not c["guest"]:      # (long before the hour: one sits there, and waits for it)
		c["cur"] = [_m, int(nx[AT]) - 4, nx[KEY], "SIT", "", "", 0, nx[SEAT], nx[WHY]]
		c["act"] = "SIT"
		c["work"] = ""
		c["load"] = ""
		c["why"] = nx[WHY]
		c["t1"] = float(_m)
		_rest_pose(c)
		_at(c, int(nx[AT]) - 4)
		return
	_begin(c, nx)


func _stood_there(key: String) -> void:
	metrics["no_seat"] = int(metrics["no_seat"]) + 1
	var k := "%s %02d h" % [key, (_m / 60) % 24]
	unseated[k] = int(unseated.get(k, 0)) + 1


func _begin_idle(c: Dictionary, b: Array, then: Array) -> void:
	c["cur"] = b
	c["st"] = 0
	c["act"] = b[ACT] if not still_day or not (b[ACT] in ["TALK", "DEBATE"]) else "SIT"
	if c["act"] == "WALK" and not c["away"]:      # (one is there now)
		c["act"] = "STAND"
	c["work"] = ""
	c["load"] = b[LOAD]
	c["why"] = b[WHY]
	c["t1"] = float(_m)
	if c["act"] == "KORA" and _loop_of(c) != null:
		_onto_the_round(c)
	_rest_pose(c)
	c["nx"] = then
	c["idle"] = true      # (once is enough)
	_queue(c)
	c["idle"] = false


## is now at a place: on its seat, in its room, behind its door
func _put(c: Dictionary, b: Array, tg: Array) -> void:
	var i: int = c["i"]
	var s: int = tg[0]
	_unstand(c)
	if c.has("on_post"):
		(_guards[c["on_post"]] as Dictionary).erase(i)
		c.erase("on_post")
	if POSTS.has(b[KEY]):
		if not _guards.has(b[KEY]):
			_guards[b[KEY]] = {}
		_guards[b[KEY]][i] = true
		c["on_post"] = b[KEY]
	if s >= 0:
		_take(s, i)
	elif not bool(tg[5]):
		_stand(c, tg[2])
	c["seat"] = s
	c["node"] = tg[1]
	c["at"] = tg[2]
	c["by"] = tg[3]
	c["yaw"] = tg[4]
	c["hid"] = tg[5]
	c["behind"] = tg[5]
	c["inside"] = tg[6]
	c["way"] = []
	c["st"] = 0
	c["mv_at"] = tg[2]
	c["in_file"] = false
	c["away"] = b[KEY] in ["valley", "abroad"]
	c["ward"] = bool(tg[5]) and float(tg[6]) > 0.0 and not c["away"]
	c["side"] = "ward" if c["ward"] or c["away"] else (P.get("zones") as Array)[(walk.get("zone") as PackedInt32Array)[int(tg[1])]] if int(tg[1]) >= 0 else ""


## on the Upper Round: one does not sit down there, one goes round, from wherever one has come on to it
func _onto_the_round(c: Dictionary) -> void:
	var l := _loop_of(c)
	var ids: PackedInt32Array = l.get("ids")
	var cum: PackedFloat32Array = l.get("cum")
	var pos: PackedVector3Array = walk.get("pos")
	var best := 0
	var bd := 1e9
	for k in ids.size():
		var d := pos[ids[k]].distance_squared_to(c["at"])
		if d < bd:
			bd = d
			best = k
	_let_go(c)
	c["seat"] = -1
	c["lap"] = cum[best]


# ================================================================================================================ eating
func _eat(c: Dictionary, b: Array) -> void:
	if G != null and not bool(G.call("eats", c, b)):      # (the ark is empty: one gets up as hungry as one sat down)
		metrics["empty"] = int(metrics["empty"]) + 1
		return
	_measure_gap(c)
	c["fed"] = _m + 12
	c["fed_t"] = float(_m + 12)
	c["meals"] = int(c["meals"]) + 1
	c["drinks"] = int(c["drinks"]) + 1


func _measure_gap(c: Dictionary) -> void:
	if c["guest"] or not c.has("fed"):
		return
	var g := float(_m - maxi(int(c["fed"]), int(c["woke"])))
	if g > float(gaps["most"]):
		gaps["most"] = g
		gaps["who"] = "%s before %s on day %d at %02d:%02d" % [c["id"], (c["cur"] as Array)[KEY], _m / 1440, (_m / 60) % 24, _m % 60]
	if g > LONG:
		gaps["over"] = int(gaps["over"]) + 1
		var k: String = "%s %s" % [c["calling"], (c["cur"] as Array)[KEY]]
		if not gaps.has("by"):
			gaps["by"] = {}
			gaps["on"] = {}
		(gaps["by"] as Dictionary)[k] = int((gaps["by"] as Dictionary).get(k, 0)) + 1
		(gaps["on"] as Dictionary)[_m / 1440] = int((gaps["on"] as Dictionary).get(_m / 1440, 0)) + 1


# ================================================================================================================ a skip
func jump_to(day: float, hour: float) -> void:
	var t := int(floor(day * 1440.0 + hour * 60.0))
	var was := clock_min
	_due.clear()
	_ask.clear()
	_stands.clear()
	_spoken.clear()
	_line.clear()
	_freed.clear()
	_late.clear()
	_busy.clear()
	_guards.clear()
	_relief.clear()
	_taken.fill(-1)
	_m = t
	clock_min = day * 1440.0 + hour * 60.0
	still_day = posmod(floori(t / 1440.0), 7) == 3
	_landing = true
	if G != null:
		G.call("skip", was, clock_min)
	for c: Dictionary in citizens:
		_land(c, t)
	if G != null:
		G.call("settled")
	for c: Dictionary in citizens:
		if int(c["st"]) == 0 and c["nx"] == null:
			_begin_there(c)
	_landing = false


## where somebody would be at a minute, had the day gone by
func _land(c: Dictionary, t: int) -> void:
	var d := floori(t / 1440.0)
	var L: Array = W.call("blocks", c["i"], d)
	var k := -1
	for j in L.size():
		if int((L[j] as Array)[AT]) <= t:
			k = j
	if k < 0:
		d -= 1
		L = W.call("blocks", c["i"], d)
		k = L.size() - 1
		# (a night's watch may have the day after's first hours)
	c["day"] = d
	c["L"] = L
	c["bi"] = k
	c["seat"] = -1
	c["inside"] = 0.0
	c["behind"] = false
	c["in_file"] = false
	c["st"] = 0
	c["ev"] = -1
	c["wq"] = -1
	c["nx"] = null
	c["way"] = []
	c["idle"] = false
	c["act"] = "SLEEP" if (L[k] as Array)[ACT] == "SLEEP" else "STAND"
	c.erase("then")
	c.erase("asked")
	c.erase("waits")
	c.erase("since")
	c.erase("stood")
	c.erase("lap")
	c.erase("job")
	c.erase("go")
	c.erase("idle_since")
	c.erase("on_post")
	c.erase("due_at")
	c.erase("rest")
	c.erase("hopes")
	c.erase("hoping")
	c.erase("bite")
	c.erase("tried")
	# when did one last eat, and get up?
	c["woke"] = t - 60
	c["fed"] = t - 60
	for j in range(k, -1, -1):
		var q: Array = L[j]
		if int(q[HOW]) & Week.EATS and int(q[AT]) + 14 <= t:
			c["fed"] = mini(t, int(q[TO]))
			break
	c["fed_t"] = float(c["fed"])
	for j in range(k, -1, -1):
		if (L[j] as Array)[ACT] == "SLEEP":
			c["woke"] = mini(t, int((L[j] as Array)[TO]))
			break
	var b: Array = L[k]
	var s := _free_seat(c, b[KEY], b[SEAT], b)
	_put(c, b, _target(c, b, s))
	c["cur"] = b


## goes on from there: is one on the way already?
func _begin_there(c: Dictionary) -> void:
	var b: Array = c["cur"]
	var t := _m
	var act: String = b[ACT]
	c["act"] = act
	c["work"] = b[WORK]
	c["load"] = b[LOAD]
	c["why"] = b[WHY]
	c["t1"] = float(maxi(int(b[AT]), t - 30))
	if act == "KORA" and _loop_of(c) != null:
		_onto_the_round(c)
	_rest_pose(c)
	if bool(int(b[HOW]) & Week.LOADS) and G != null:
		G.call("begins", c, b)
		return
	c["nx"] = _following(c)
	var nx: Array = c["nx"]
	if _stays(c, b, nx):
		_queue(c)
		return
	var tg := _target(c, nx, _guess_seat(c, nx))
	var rough := _about(c["mv_at"], tg[2]) * 1.5 + float(tg[6]) + float(c["inside"]) + 20.0
	if t < int(nx[AT]) - rough and t < int(b[TO]):
		_queue(c)
		return
	# it may be time to go, or one may be half way there
	var w: Array = walk.call("way", _trust(c, nx), c["node"], tg[1])
	var pace := _pace(c, nx)
	var mins := float(walk.call("metres", w)) / pace + float(tg[6]) + float(c["inside"])
	var early: float = float(EARLY.get(nx[KEY], 4.0)) * _h(int(c["i"]), int(nx[AT]), 13) + 1.0
	var must := int(floor(float(nx[AT]) - mins - early))
	var leave: int = b[TO]
	if int(b[HOW]) & Week.HOLD:
		leave = maxi(leave, must)
	elif int(nx[HOW]) & Week.FIRM:
		leave = mini(leave, must) if must < leave else must
	else:
		leave = maxi(leave, must)
	if leave >= t:
		_queue(c)
		return
	# on the way: as if one had left then
	var now := _m
	_m = leave
	c["mins"] = mins
	var s := _soon_free(c, nx)
	if s < 0:
		s = _free_seat(c, nx[KEY], nx[SEAT], nx)
	_go(c, nx, _target(c, nx, s))
	_m = now
	if int(c["st"]) != 1:
		return
	if float(c["t1"]) <= float(now):
		_put(c, nx, c["tg"])
		c["cur"] = nx
		_begin(c, nx)
	else:
		c["ev"] = -1
		_at(c, ceili(float(c["t1"])))


# ================================================================================================================ a frame
func set_viewer(p: Vector3) -> void:
	viewer = p


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	eye = viewer_pos
	_live = true
	var target: float = day * 1440.0 + hour * 60.0
	var was := clock_min
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - was) > 1e-7
	_give_way(clock_min - was)
	_pose_pass(false)
	if dt > 0.0:
		_ahead()


## between two minutes there is time to look for ways that will be wanted later, a little in every frame -> whether there was anything to look for
func _ahead() -> bool:
	var t := Time.get_ticks_usec()
	var from: float = walk.get("spent")
	var did := false
	if not _late.is_empty():      # (first those who were too many as the minute began)
		_spent0 = from
		_most = 60.0
		_now = maxf(float(_m), clock_min)
		_toil = 0.0
		_some(FEW)
		_next_please()
		did = true
	for k in range(_m + 1, _m + (240 if not did else 2)):
		if not _ask.has(k):
			continue
		var q: Array = _ask[k]
		while not q.is_empty() and float(walk.get("spent")) - from < 60.0:
			var c: Dictionary = citizens[int(q.pop_back())]
			if int(c["wq"]) == k:
				c["wq"] = -1
				_look(c)
				did = true
		if q.is_empty():
			_ask.erase(k)
		if float(walk.get("spent")) - from >= 60.0:
			break
		if k > _m + 60:      # (what is wanted in an hour can wait for a frame with nothing to do)
			break
	if not did and float(walk.get("spent")) - from < 30.0 and _in_good_time(from + 30.0):
		did = true
	metrics["frame_ms"] = maxf(float(metrics.get("frame_ms", 0.0)), (Time.get_ticks_usec() - t) / 1000.0)
	if Time.get_ticks_usec() - t > 7000 and slow_frames.size() < 40:
		slow_frames.append([(Time.get_ticks_usec() - t) / 1000.0, _m, float(walk.get("spent")) - from, _late.size()])
	metrics["frames_us"] = int(metrics.get("frames_us", 0)) + Time.get_ticks_usec() - t
	return did


## whoever is about to walk into the walker stops, and after a while goes on, as one does
func _give_way(dtm: float) -> void:
	if viewer == Vector3.INF or dtm <= 0.0 or dtm > 2.0:
		return
	for c: Dictionary in citizens:
		if int(c["st"]) != 1 or c["side"] != side_seen or c["hid"]:
			continue
		var to: Vector3 = viewer - (c["mv_at"] as Vector3)
		if absf(to.y) > 1.6 or to.length_squared() > 2.0:
			if float(c.get("gave", 0.0)) > 0.0:
				c["gave"] = maxf(0.0, float(c["gave"]) - 0.25 * dtm)
			continue
		var y := float((c["pose"] as Dictionary)["yaw"])
		if to.normalized().dot(Vector3(sin(y), 0, cos(y))) < 0.35 or float(c.get("gave", 0.0)) > 3.0:
			continue
		c["gave"] = float(c.get("gave", 0.0)) + dtm
		c["t0"] = float(c["t0"]) + dtm
		c["t2"] = float(c["t2"]) + dtm
		c["t1"] = float(c["t1"]) + dtm
		if ceili(float(c["t1"])) != int(c["ev"]):
			_at(c, ceili(float(c["t1"])))


func _pose_pass(all: bool) -> void:
	_turn = (_turn + 1) % 24
	for c: Dictionary in citizens:
		if int(c["st"]) == 0 and c["act"] != "KORA":
			continue
		var seen: bool = all or c["side"] == side_seen or shown.has(c["side"])
		if not all and int(c["i"]) % 24 != _turn:
			if not seen or (int(c["i"]) - _turn) % 3 != 0 and eye.distance_squared_to(c["mv_at"]) > 1764.0:      # (42 m off a third of them at a time)
				continue
		_pose(c, seen)


# ------------------------------------------------------------------ where one is, just now
func _rest_pose(c: Dictionary) -> void:
	var r: Dictionary = c["pose"]
	var p: Vector3 = c["at"]
	c["mv_at"] = p
	r["pos3"] = p
	r["pos"] = Vector2(p.x, p.z)
	r["yaw"] = c["yaw"]
	r["moving"] = false
	r["drawn"] = not bool(c["hid"])
	r["outdoor"] = c["side"] == "front"
	if int(c["seat"]) >= 0 and (P.get("s_pose") as PackedStringArray)[int(c["seat"])] != "stand":
		r["seat"] = str(c["seat"])
		r["purpose"] = "eat" if c["act"] == "EAT" else "sit"
	else:
		r.erase("seat")


## on the way, or going round the wheel. `fine`: with the step aside that keeps people from walking through one another
func _pose(c: Dictionary, fine: bool) -> void:
	var r: Dictionary = c["pose"]
	var pos: PackedVector3Array = walk.get("pos")
	c["pt"] = clock_min
	if int(c["st"]) == 0:
		if c["act"] != "KORA" or not c.has("lap"):
			return
		var l := _loop_of(c)
		var m := fposmod(float(c["lap"]) + (clock_min - float(c["t1"])) * _mpm * (0.82 + 0.2 * _h(int(c["i"]), 5)), float(l.get("m")))
		_on(c, r, l, 0, (l.get("ids") as PackedInt32Array).size() - 1, m, fine)
		r["moving"] = true
		r["drawn"] = true
		r.erase("seat")
		return
	var t := clock_min - float(c["t0"])
	r.erase("seat")
	if t < 0.0 or clock_min >= float(c["t2"]):      # (still inside or waiting for one's turn in the file, or inside already)
		var here: Vector3 = c["at"] if t < 0.0 else (c["tg"] as Array)[2]
		c["mv_at"] = here
		r["pos3"] = here
		r["pos"] = Vector2(here.x, here.z)
		r["moving"] = false
		if t >= 0.0:
			c["hid"] = bool((c["tg"] as Array)[5])
		r["drawn"] = not bool(c["hid"])
		return
	c["hid"] = false
	r["drawn"] = true
	r["moving"] = true
	var m := t * float(c["pace"])
	var m0: float = c["m0"]
	var m1: float = c["m1"]
	var way: Array = c["way"]
	if m < m0 or way.is_empty():
		var e: Vector3 = pos[int(c["node"])] if int(c["node"]) >= 0 else c["at"]
		if way.is_empty() and m >= m0:
			_poly(c, r, c["post"], e, m - m0, true)
		else:
			_poly(c, r, c["pre"], e, m, false)
		return
	if m >= m0 + m1:
		_poly(c, r, c["post"], pos[int((c["tg"] as Array)[1])], m - m0 - m1, true)
		return
	m -= m0
	for q: Array in way:
		var y: RefCounted = q[0]
		var cum: PackedFloat32Array = y.get("cum")
		var l := cum[int(q[2])] - cum[int(q[1])]
		if m <= l or q == way[-1]:
			_on(c, r, y, q[1], q[2], cum[int(q[1])] + minf(m, l), fine)
			return
		m -= l


## the few steps between a seat and the way
func _poly(c: Dictionary, r: Dictionary, p: PackedVector3Array, e: Vector3, m: float, coming: bool) -> void:
	var row := PackedVector3Array()
	if coming:
		row.append(e)
		row.append_array(p)
	else:
		row.append_array(p)
		row.append(e)
	var at := row[row.size() - 1]
	for k in range(1, row.size()):
		var l := row[k - 1].distance_to(row[k])
		if m <= l and l > 1e-4:
			at = row[k - 1].lerp(row[k], m / l)
			if l > 0.05:
				r["yaw"] = atan2(row[k].x - row[k - 1].x, row[k].z - row[k - 1].z)
			break
		m -= l
	c["mv_at"] = at
	r["pos3"] = at
	r["pos"] = Vector2(at.x, at.z)


func _on(c: Dictionary, r: Dictionary, y: RefCounted, i0: int, i1: int, x: float, fine: bool) -> void:
	var ids: PackedInt32Array = y.get("ids")
	var cum: PackedFloat32Array = y.get("cum")
	var pos: PackedVector3Array = walk.get("pos")
	var k := clampi(cum.bsearch(x), i0 + 1, maxi(i0 + 1, i1))
	if k >= ids.size():
		k = ids.size() - 1
	var a := ids[maxi(k - 1, 0)]
	var b := ids[k]
	var l := cum[k] - cum[maxi(k - 1, 0)]
	var f := clampf((x - cum[maxi(k - 1, 0)]) / l, 0.0, 1.0) if l > 1e-4 else 1.0
	var at := pos[a].lerp(pos[b], f)
	var d := pos[b] - pos[a]
	c["side"] = (P.get("zones") as Array)[(walk.get("zone") as PackedInt32Array)[a if f < 0.5 else b]]
	c["on"] = a if f < 0.5 else b
	r["outdoor"] = c["side"] == "front"
	if fine and (absf(d.x) + absf(d.z)) > 0.01:
		var clear: PackedFloat32Array = walk.get("clear")
		var flat := Vector3(d.x, 0, d.z).normalized()
		var before := flat
		var after := flat
		if k - 2 >= i0:
			var p := pos[a] - pos[ids[k - 2]]
			before = (flat + Vector3(p.x, 0, p.z).normalized()).normalized()
		if k + 1 <= i1:
			var p := pos[ids[k + 1]] - pos[b]
			after = (flat + Vector3(p.x, 0, p.z).normalized()).normalized()
		var want := 0.45 * (0.15 + 0.85 * _h(int(c["i"]), 23)) if not c["in_file"] else 0.0
		var oa := Vector3(before.z, 0, -before.x) * clampf(want, 0.0, maxf(0.0, clear[a] - 0.4))
		var ob := Vector3(after.z, 0, -after.x) * clampf(want, 0.0, maxf(0.0, clear[b] - 0.4))
		at += oa.lerp(ob, f)
		r["yaw"] = atan2(d.x, d.z) if before == flat and after == flat else atan2(before.lerp(after, f).x, before.lerp(after, f).z)
	elif (absf(d.x) + absf(d.z)) > 0.01:
		r["yaw"] = atan2(d.x, d.z)
	c["mv_at"] = at
	r["pos3"] = at
	r["pos"] = Vector2(at.x, at.z)


## where something stands that somebody leads on a rope or drives before them on their way: so many metres behind them. `from`: where it stood as they set out
func trail(c: Dictionary, back: float, from: Vector3) -> Array:
	var r: Dictionary = c["pose"]
	if int(c["st"]) == 0 or (c["way"] as Array).is_empty():
		var u := Vector3(sin(float(r["yaw"])), 0, cos(float(r["yaw"])))
		return [(c["mv_at"] as Vector3) - u * back, float(r["yaw"])]
	var pos: PackedVector3Array = walk.get("pos")
	var m := (clock_min - float(c["t0"])) * float(c["pace"]) - back
	var way: Array = c["way"]
	var first := true
	var last := from
	for q: Array in way:
		var ids: PackedInt32Array = (q[0] as RefCounted).get("ids")
		var cum: PackedFloat32Array = (q[0] as RefCounted).get("cum")
		var a: Vector3 = pos[ids[int(q[1])]]
		if first:
			first = false
			var l0 := from.distance_to(a)
			if m < l0:
				return [from.lerp(a, clampf(m / maxf(l0, 0.01), 0.0, 1.0)), atan2(a.x - from.x, a.z - from.z)]
			m -= l0
		var l := cum[int(q[2])] - cum[int(q[1])]
		if m <= l:
			var k := clampi(cum.bsearch(cum[int(q[1])] + m), int(q[1]) + 1, maxi(int(q[1]) + 1, int(q[2])))
			k = mini(k, ids.size() - 1)
			var p0 := pos[ids[k - 1]]
			var p1 := pos[ids[k]]
			return [p0.lerp(p1, clampf((cum[int(q[1])] + m - cum[k - 1]) / maxf(cum[k] - cum[k - 1], 0.001), 0.0, 1.0)), atan2(p1.x - p0.x, p1.z - p0.z)]
		m -= l
		last = pos[ids[int(q[2])]]
	return [last, float(r["yaw"])]


## {pos3, pos, yaw, moving, drawn, outdoor, seat and purpose when one sits}: always the same Dictionary for one person, so that asking for everybody costs little
func citizen_pos(c: Dictionary) -> Dictionary:
	if (int(c["st"]) == 1 or c["act"] == "KORA") and absf(clock_min - float(c.get("pt", -9.0))) > (0.5 if _live else 0.0):
		_pose(c, not _live or c["side"] == side_seen or shown.has(c["side"]))
	return c["pose"]


# ================================================================================================================ what is asked of a sim
## somebody has rung the small bell at the Table (or done as much elsewhere): whoever is in that part of the house stops where they are, spoon and all, for so many seconds
var _hush := ["", -1.0]
func hush(zone: String, secs: float) -> void:
	_hush = [zone, clock_min + secs * KGamePace.game_min_per_s()]


func is_still() -> bool:      # (the figures' word for a room that holds its breath. `still_day` is Tarsḍē)
	return float(_hush[1]) > clock_min and _hush[0] == side_seen


## ... and the ears' word for it (sanctum/sn_audio.gd: until which minute)
var still_until: float:
	get:
		return float(_hush[1]) if _hush[0] == side_seen else -1.0


## once in every sitting the reader rings, and three hundred and twenty spoons stay where they are for a breath or two
const BELL := [707, 767, 827]
func _rings(m: int) -> void:
	if not (m % 1440 in BELL) or still_day:
		return
	for s: int in (places["table.read"]["seats"] as PackedInt32Array):
		if _taken[s] >= 0 and int(citizens[_taken[s]]["st"]) == 0:
			hush("table", 7.0)
			metrics["bells"] = int(metrics.get("bells", 0)) + 1
			return


func in_pool() -> Dictionary:
	return {}


func _cit(id: String) -> Dictionary:
	return by_id.get(id, {})


## the bag of whoever walks through the house, made when it is first asked for: forty kilograms is what one carries all day
func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


## the market's stall, for the trade screen; {} while nothing is sold
## the market's stall on a Sa'arḍē between nine and four; {} when there is none
func shop_record() -> Dictionary:
	return G.call("shop_record") if G != null else {}


func book_player_trade(kind: String, good: String, n: int) -> void:
	if G != null:
		G.call("book_player_trade", kind, good, n)


## how many of a drawn store's sacks or jars have something in them; without the goods all that are drawn
func pieces_at(place: String, piece: String) -> int:
	return int(G.call("pieces_at", (P.get("alias") as Dictionary).get(place, place), piece)) if G != null else 1 << 20


func find_actors_by_name(q: String) -> Array:
	return KSimNames.find_by_name(citizens, q)


## is somebody at a door: within hw of its middle and dz of its face (sanctum.gd, someone_near: every door asks five times a second, and asking everybody each time costs a
## frame). Here one looks round once in an eighth of a second, and a door then asks only those who stand within a few metres of it
const DOOR_CELL := 4.0
var _by_doors := {}                        # Vector3i -> [where, ...]
var _doors_ms := -1000
func someone_at(t: Transform3D, hw: float, dz: float) -> bool:
	var now := Time.get_ticks_msec()
	if now - _doors_ms > 125:
		_doors_ms = now
		_by_doors.clear()
		for c: Dictionary in citizens:
			if c["hid"]:
				continue
			var p: Vector3 = citizen_pos(c)["pos3"]
			var k := Vector3i(floori(p.x / DOOR_CELL), floori(p.y / DOOR_CELL), floori(p.z / DOOR_CELL))
			if _by_doors.has(k):
				(_by_doors[k] as Array).append(p)
			else:
				_by_doors[k] = [p]
	var o := t.origin
	var r := hw + dz
	var inv := t.affine_inverse()
	for x in range(floori((o.x - r) / DOOR_CELL), floori((o.x + r) / DOOR_CELL) + 1):
		for y in range(floori((o.y - 2.0) / DOOR_CELL), floori((o.y + 2.0) / DOOR_CELL) + 1):
			for z in range(floori((o.z - r) / DOOR_CELL), floori((o.z + r) / DOOR_CELL) + 1):
				for p: Vector3 in _by_doors.get(Vector3i(x, y, z), []):
					var l := inv * p
					if absf(p.y - o.y) <= 2.0 and absf(l.x) < hw and absf(l.z) < dz:
						return true
	return false


## who is near a point (citizen_pos of everybody is fifteen hundred calls)
func people_near(p: Vector3, r: float) -> Array:
	var out: Array = []
	for c: Dictionary in citizens:
		if not c["hid"] and (c["mv_at"] as Vector3).distance_squared_to(p) < r * r:
			out.append(c)
	return out


func on_foot() -> int:
	var n := 0
	for c: Dictionary in citizens:
		if int(c["st"]) == 1 and not c["hid"]:
			n += 1
	return n


## how many are in each zone (whoever is behind a door counts apart)
func census() -> Dictionary:
	var out := {}
	for c: Dictionary in citizens:
		if int(c["st"]) == 1 or c["act"] == "KORA":
			_pose(c, false)
		var z: String = "away" if c["away"] else ("ward" if c["ward"] and c["hid"] else (("behind doors" if c["hid"] else str(c["side"]))))
		out[z] = int(out.get(z, 0)) + 1
	return out


func off_bed_sleepers() -> int:
	var n := 0
	for c: Dictionary in citizens:
		if c["act"] == "SLEEP" and int(c["st"]) == 0 and (c["mv_at"] as Vector3).distance_to(c["bed"]) > 1.5 and not c["hid"] and (c["cur"] as Array)[KEY] != "sickbed":
			n += 1
	return n


## two who stand in one spot: pairs of people at rest nearer to each other than r
func stacked_pairs(r: float = 0.6) -> int:
	return stacked(r).size()


## who is nearer than `r` to whom. Two who both have a seat of their own sit as near as the builder has set the seats (0.58 m on the benches of the Table): they are
## too near only when they would touch, under 0.42 m
func stacked(r: float = 0.6) -> Array:
	var by := {}
	for c: Dictionary in citizens:
		if int(c["st"]) != 0 or c["hid"] or c["act"] == "KORA":
			continue
		var q: Vector3 = c["mv_at"]
		var k := Vector3i(floori(q.x / 2.0), floori(q.y / 2.0), floori(q.z / 2.0))
		if not by.has(k):
			by[k] = []
		(by[k] as Array).append(c)
	var out: Array = []
	for k: Vector3i in by:
		for a: Dictionary in by[k]:
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					for dz in range(-1, 2):
						for b: Dictionary in by.get(k + Vector3i(dx, dy, dz), []):
							if int(a["i"]) < int(b["i"]) and (a["mv_at"] as Vector3).distance_to(b["mv_at"]) < (r if int(a["seat"]) < 0 or int(b["seat"]) < 0 else minf(r, 0.42)):
								out.append([a["id"], (a["cur"] as Array)[KEY], a["act"], b["id"], (b["cur"] as Array)[KEY], b["act"], (a["mv_at"] as Vector3).distance_to(b["mv_at"])])
	return out


func seat_report() -> Dictionary:
	var sat := 0
	var wrong: Array = []
	for c: Dictionary in citizens:
		if int(c["st"]) == 0 and int(c["seat"]) >= 0:
			sat += 1
			if _taken[int(c["seat"])] != int(c["i"]):
				wrong.append("%s in seat %d of %s, which is %d's" % [c["id"], int(c["seat"]), (P.get("s_key") as PackedStringArray)[int(c["seat"])], _taken[int(c["seat"])]])
	return {"sat": sat, "wrong": wrong, "audit": []}


## how much of their time those who are here are on their feet, on the way from one thing to the next
func walk_share() -> float:
	return float(metrics["walk_min"]) / maxf(1.0, float(metrics["person_min"]))


## ... and of those who live here alone, a day
func walk_share_of_the_house() -> float:
	var n := 0
	var q := 0.0
	for c: Dictionary in citizens:
		if not c["guest"]:
			n += 1
			q += float(c["walk"])
	return q / maxf(1.0, float(metrics["ticks"]) * float(n))


func hud_line() -> String:
	return "%d in the house, %d on foot" % [citizens.filter(func(c: Dictionary) -> bool: return not c["away"]).size(), on_foot()]


# ================================================================================================================ a word with somebody
## describe(c) -> [who it is, what they say or do when one bows, what they are about]. There is a new line each time somebody is spoken to (`greet` is when that was),
## and never one of the last sixteen that were heard. What is asked for is looked up from the particular to the general: the affair they are called to, the place, the
## calling, what they are doing. On Tarsḍē between the Opening and the Closing nobody says a word; after nine in the evening hardly anybody.
const WORDS := {
	# ---- no words
	"still": ["Does not answer. It is Tarsḍē.", "Nods. That is all there is today.", "Looks up, and lets it be Tarsḍē.", "Bows, and takes a long time to straighten.", "Has a slate round the neck. Nothing is written on it.", "Lays a hand flat on the chest, and bows over it."],
	"still|walk": ["Bows in passing. The sleeve is the loudest thing about it.", "Goes by on the outsides of the feet.", "Lets one go first, with a hand.", "Has stopped humming a moment ago, by the look of it."],
	"still|rest": ["Closes the eyes. It is not unfriendly.", "Moves aside on the bench without a sound.", "Looks at the same thing as before, and leaves room for one to look too."],
	"still|sit": ["Does not move. A thread on the sleeve does.", "Breathes. There are a hundred others at it.", "Sits as if somebody had just left off speaking.", "One eyelid moves, and is called back."],
	"still|eat": ["Holds up the bowl, which is cold, and seems pleased with it.", "Pushes the salt across. That is a conversation today.", "Puts the spoon down as one puts down a bird.", "Chews, and hears it."],
	"still|bag": ["Has a pinch of tsampa out of the sleeve, and looks for the crumbs.", "Eats out of the fold of the robe, with the eyes shut."],
	"still|kora": ["Turns the wheel, and holds it so that it does not creak.", "Counts on the beads. The lips stay shut.", "Lays the palm on a wheel, and lets it go by itself."],
	"still|work": ["Holds up both hands, and goes on with them.", "Has wrapped a rag round the handle, for today.", "Points at what there is to do. It is quite clear."],
	"still|child": ["Presses both lips together, and points at them.", "Is not talking. One can see how hard it is."],
	"still|rope": ["Shakes the head, and holds the rope open."],
	"still|warden": ["Raises two fingers from the staff. That is the whole greeting today.", "Has written the question on a slate, and holds it out."],
	"still|pilgrim": ["Lays a finger on the lips, for Tarsḍē, and is proud of it.", "Has something to ask, and will ask it tomorrow."],
	"night": ["After nine one speaks with the eyebrows.", "Whispers, and all it is is “tomorrow”.", "Points at the window, and at the dark in it.", "Bows. The lamp bows too.", "Lays a finger on the lips, and then, to be civil, on the heart."],
	"asleep": ["Asleep, on one side, with a hand under the face.", "Asleep. The sandals stand side by side.", "Asleep, and somewhere further down the valley by the look of it.", "Asleep, and has been since the lamp went out, or a little before.",
		"Asleep under both blankets. Only the top of the head is out in the cold.", "Breathes as one does who has carried something up a stair.", "Asleep, with the beads round the wrist and three fingers still on them.", "Asleep on the back, with the mouth open. It is not a bad voice.",
		"Asleep. One foot has got out, and it is cold in here.", "Turns over, and takes the blanket along.", "Asleep, and smiling a little. It is not known at what.", "Asleep. There is a book on the chest, and it goes up and down.", "Asleep, and quite small in all that blanket.",
		"Asleep with the face to the wall, where there will be least of the morning."],
	# ---- what calls people together
	"why|the Opening": ["The tea has not come to this row yet.", "Is singing the low part, which one sees more than hears.", "Holds the bowl up without looking. It is filled without looking.", "“First the tea, and then the day. The other way round has been tried.”", "Has the bowl in both hands, and the eyes still shut.", "Sings on, and makes room with one knee."],
	"why|the Halving": ["“It was a hand further on yesterday. So it is today.”", "Stands with one foot on either side of the brass.", "“One stroke. Then one goes to eat, or has eaten.”"],
	"why|the Hearing": ["Listens with the eyes shut. Somebody is being read out.", "“They stopped in the middle. That is where it stopped.”", "“One voice, and then none. It is the none that one comes for.”", "Has nodded off, and nods."],
	"why|the Closing": ["“Today has been signed. It cannot be helped now.”", "Is looking at the lamps, or at the dark between them.", "“One horn, and then the other. After that one is let off.”", "Sits quite straight. It has been a long day for the back."],
	"why|the Putting Back": ["Does not stop. Whoever stops on the stair stops seventeen others.", "Breathes in on one step and out on two.", "Bare feet, and twenty-four kilograms of today.", "Nods with the pack, and is a landing further up."],
	"why|the Dark": ["“One may finish a thing in the Dark. One does not begin it.”", "“Ten to ten. One hears the wheels more.”", "Writes down a minute, and looks to see that the other does not look."],
	"why|the lamps": ["“One thousand and ninety. Somebody counted them once, and it has been so ever since.”", "Cups a hand round the flame as if it were asleep.", "“The ones nobody passes are the ones that smoke.”", "“With the Dark it is three times a day. The third has to be quick.”"],
	"why|lights the lamps": ["“One thousand and ninety. Somebody counted them once, and it has been so ever since.”", "Cups a hand round the flame as if it were asleep.", "“The ones nobody passes are the ones that smoke.”", "“With the Dark it is three times a day. The third has to be quick.”"],
	"why|the clapper": ["“Three and three, wood on wood. No bell has ever been rung in here.”", "Strikes the wood, waits, and strikes it. Behind the doors somebody sighs."],
	"why|the horns": ["“One begins at eight years old. At ten a sound comes out.”", "“The other horn thinks first. It has always been so with the other horn.”"],
	"why|the tithe": ["“Whoever can carry, carries. That is all there is to Manḍē.”", "“It is weighed twice, once on the beam and once by whoever lifts it.”", "“The farthest come first. They have the longest road, and no patience with it.”"],
	"why|the great debate": ["“Both of them were right until the last sitting. Since then one has been.”", "“One may change one's mind here. One gets up and does it on the other side.”", "Claps, and has thought of the better answer while the hands were still apart."],
	"why|the drum": ["“Not faster when they are faster. That is all there is to it.”", "“They look at the staves. The staves listen to this.”", "“It is new. The old one was struck through, and it is said that it was a good afternoon.”"],
	"why|the demonstration of arms": ["“One should watch the feet. Nobody does.”", "“They step aside. It is all they do, and it is over.”", "“The children sit in front. It is safest there. They catch the staves.”"],
	"why|testimony": ["“I told them what I saw. They asked what I had been standing on.”", "“It is read back. I had not known that I say *and then* so often.”", "“Whoever has come farthest is heard first. I am from Jang. I have brought something to eat.”"],
	"why|the washing": ["“Cold water, and no soap. By three it is dry.”", "“It runs to where people have stood longest. One learns where that is.”", "Pours a pail over SHUT, and waits for it to come to OPEN by itself."],
	"why|heard by the Council": ["“Ten of them listen. One does not know which of the ten will ask.”", "“I was told to say it as I saw it, and to stop where I had not seen.”", "“The eleventh seat asks nothing. One looks at it all the same.”"],
	"why|the sand": ["Walks backwards, and has not been here.", "“Nine teeth, and nine moons. On a good morning it comes out even.”", "“One begins at the wall, and is careful to end at a door.”"],
	"why|the print": ["Lays the rule along it twice, and writes down once.", "“It is a left foot. It is entered, and then it is raked.”"],
	"at|rake": ["Walks backwards, and has not been here.", "“Nobody has ever asked for it to be straight. It is only that one sees it when it is not.”"],
	"at|gar.cushions": ["“By four the shadow has come as far as my knees. Then one gets up.”", "“The mountain has not moved either. It is good company.”"],
	"at|gar.book": ["“So long, so broad, and no second one. It is entered.”", "Counts back through the book with one finger, and does not say to where."],
	"at|deb.bench": ["“I came to hear one question. This is the fourth.”", "“They have changed sides twice. It is allowed. One has to walk.”"],
	"at|deb.arches": ["Has only stopped for a moment. That was some time ago.", "“I have not decided. The stair to the gallery is behind me, in case.”"],
	"at|chroniclers": ["Writes what was said, and leaves a line for what was meant.", "“There are two clocks in here, a minute apart. We enter both.”"],
	"at|chronicle": ["“Today is wet. Nobody leans on today.”", "“It is a long table. By spring one has walked a good way along it.”"],
	"why|the rule": ["“Three fingers. Nobody has ever made it four.”", "Has come to see a day put away.", "“One sits down for it, and it is over before one sits well.”"],
	"at|chr.rule": ["Moves the rule on by three fingers, and wipes them.", "Looks along the brass with one eye shut."],
	"at|chr.evening": ["“This bench was three paces further back when I first sat on it.”", "Sits where the end of today is, and has nothing to add to it."],
	"at|chr.read": ["Reads it standing, a week to a step.", "“I was looking for a day in winter. I seem to have passed it.”"],
	"at|abb.guest": ["“There is a second chair. One stands.”", "Has finished, and has not been told to go, and waits to see which it is."],
	"at|abb.week": ["“Who came, and how long they waited. Nobody has ever asked to see it.”"],
	"at|abb.crates": ["“What is sent up is sent down again. One puts a mark on it each time.”"],
	"why|the fifth door": ["“It goes in full, and it comes out empty. One knocks with two fingers, and then one looks at the ceiling.”", "“Eight portions, says the list. He has been at it for sixty-one years. One would be hungry.”"],
	"at|watch.east": ["“Eight windows, and two of us. One learns to turn one's head.”", "“A cart, by the bridge. It has been by the bridge since the Halving.”", "Has a hand over the eyes, and is counting something a long way off."],
	"at|obs.desk": ["“It was a hand to the left of where I drew it. One of us has moved.”", "Draws a very small circle, and then a smaller one beside it."],
	"at|kee.waits": ["Listens to two thousand watches, and looks up when one of them is wrong.", "“One gets used to it. Then one goes upstairs, and misses it.”"],
	"at|low.roof": ["Has the sun on both knees.", "“One hears them before one sees them. Then one sits quite still.”"],
	"at|bees": ["“They are up before the horns. I have asked them how.”", "Sits quite still, because of the bees."],
	"why|the Council": ["“Ten chairs are sat in. The eleventh is dusted.”", "Has the papers face down, and a hand on them."],
	"why|waits to report": ["“One waits. That is the whole of it.”", "Sits up straight, and looks at the door every time it does not open."],
	"why|the Gifts": ["“Two scales, back to back. It has never come out even, and both of us write it down.”", "“It is not a price. It is a weight.”", "“There is one thing under a cloth. It is always the heaviest for its size.”"],
	"why|the cloth": ["“It takes thirty to carry it, and one to say mind the step.”", "“It is heavier coming up. It has been looked at.”"],
	"why|the register": ["“They dance the part that nobody can read.”", "“It is the same four, in turn. One notices oneself getting older between them.”"],
	"why|reads at the Table": ["Reads on. Three hundred and twenty spoons are being careful.", "Turns a leaf, and the whole room turns a spoon."],
	"why|serves": ["“Full ones out and empty ones back. One is never without something in the hands.”", "“The fourth bench eats fastest. It is always the fourth bench.”"],
	"why|helps the novices": ["“I ask them, and they look out of the window. That is also a way of looking something up.”"],
	"why|the market": ["“It is not dear. It has come a long way, and that is in it.”", "“On Sa'arḍē there is everything, and on Sanḍē there is what was left.”", "“I only came to look. That is what this is for,” and it is a basket."],
	"why|audiences": ["“The Abbot asks one thing, and waits. One hears oneself saying the other thing.”", "“I had it all in order as far as the door.”"],
	"why|a lesson": ["Has written the answer in the sand, and leans over it so that nobody sees.", "“The question was long and the answer was short. We are still at the question.”", "“One counts drops. I am at two hundred, or at three.”"],
	"why|a clean week": ["“One finds what one lost on Manḍē.”", "Has the broom by the wrong end, and has noticed it."],
	"why|helps in the kitchen": ["“It is onions today. Everybody is much moved.”", "Carries the basket as if it were asked for by name."],
	"why|sweeps the Garden of Days": ["“The boards are ours and the sand is not. One learns where the one stops.”", "Sweeps round a leaf, and then takes the leaf, and then puts it back."],
	"why|carries the day tonight": ["“Tonight it is my turn. One eats early and says little.”"],
	"why|carried the day last night": ["“My shoulders say that it was a full day.”"],
	"why|one night in nine": ["Sits beside the wheel with both hands in the sleeves, and asks for nothing."],
	"why|has come home, and writes it down": ["Writes a line, looks at the wall, and writes another. The wall is asked quite often.", "“One writes it down before one has told it to anybody. Told, it gets better.”"],
	"why|is given another name and a coat": ["Walks up and down in the coat until it hangs as if it had been bought."],
	"why|takes leave": ["Looks at the room for rather a long time, for somebody who is only fetching a book."],
	"why|the caravan loads": ["“Two bales a side. Then one looks the beast in the face.”", "“The paper goes on last, and comes off first.”"],
	"why|the caravan goes": ["“We are back when we are back. It says so on the list.”"],
	"why|the caravan has come": ["“They ask whether the road was long. It was as long as it is.”"],
	"why|what goes home": ["“Salt, tea and oil. An empty cart rattles all the way.”", "“Three hundred nails for Lho. They will all be bent by the spring.”"],
	"why|off the watch": ["“Four hours of looking at the dark, and it did nothing.”"],
	"why|the keepers' food": ["“It goes down hot. What it is when it gets there they do not say.”"],
	"why|the sun-turner": ["“It goes with the sun. I go with it. In the evening we both let go.”"],
	"why|has been up since four": ["“When the rest get up, I have had my morning.”"],
	"why|is well again": ["“They let me go. They wanted the pillow.”"],
	# ---- places
	"at|wheel": ["“Two at the wheel. One holds it, and one holds the one.”", "Listens first, and answers after. In between a good deal of sand has gone by.", "“We had a clock down here. It was very proud, and quite wrong.”"],
	"at|turner": ["“It goes with the sun. I go with it. In the evening we both let go.”", "Has a cushion, a rug, and one book, which is about fishing."],
	"at|grille": ["“The book comes up. One does not go down.”", "Sits with the back to the shaft, and turns a page when the wind does."],
	"at|gate": ["“Nothing is asked at the gate. The asking is upstairs.”", "“It has been shut twice. Once was to see whether it shuts.”"],
	"at|ropes": ["“Both hands, please. Ink is all right. Butter is not.”", "“One is expected, or one is not. I only have the hook.”"],
	"at|hal.ropes": ["“The rope is saffron so that one sees it. It would hold nobody.”"],
	"at|head": ["“They sit on the top step and say that they are looking at the view.”", "“It is the same number of steps for everybody. They never believe it.”"],
	"at|ask.gate": ["“They will ask what one has come to remember. Nobody has it ready.”"],
	"at|avenue.watch": ["“One hears a cart from the bridge, and a donkey from Jang.”"],
	"at|porter": ["“And what has one come to remember,” and the pen is already wet.", "“I write it as it is said. Some come back later and add a word.”"],
	"at|coppers": ["“It is never quite cold. We have never quite let it.”", "“The last row is served first. They have the draught.”"],
	"at|read": ["Finishes the line first, and then looks up.", "“Quietly, please. That one is asleep, and it is the best sleep they get.”"],
	"at|boards": ["Moves up on the board. There is room for whoever sits down.", "“We were speaking of soup.”"],
	"at|hal.bench": ["“One sits here until the next thing. The next thing knows where to look.”", "Lets the other one finish."],
	"at|founders": ["Is on the step with the hollow in it, where everybody is."],
	"at|lamps": ["Tips a spoon of butter into a lamp that is not out yet."],
	"at|brass": ["“It was a hand further on yesterday. So it is today.”"],
	"at|sickbed": ["“It is the back. It was the ninth sack.”", "“I am told that I look better. I was not told than what.”", "Turns the face to the warm side of the pillow."],
	"at|gravel": ["“One sweeps toward the sand, and stops a hand before it.”", "Sweeps a petal as far as the edge, picks it up, and puts it into a sleeve."],
	"at|given": ["“That was given by somebody who did not want it in the house either.”"],
	"at|undecided": ["“I came in by the one door, and I shall see by which I go out.”", "“Up here one has not said anything yet. It is very comfortable.”"],
	"at|bridge": ["“One stops in the middle. The river does not.”"],
	"at|stones": ["Lays a flat stone on the others, and takes the hand away slowly."],
	"at|edge": ["“Fifteen smokes, on a clear day. One is late, and it is always the same one.”"],
	"at|sill": ["Has taken off one sandal, and is thinking about the other."],
	"at|kee.watches": ["“They leave them here. We keep them going, in case.”", "“Four of us, from the Hearing to the Closing. They are never all right at once.”"],
	"at|kee.eat": ["“Down here one eats before one is hungry. One does not always know.”"],
	"at|bones": ["“On Vensḍē I wait. They bow so well that nobody sees them limp.”"],
	"at|bones.wait": ["“It was the door. It came at me quite slowly.”"],
	"at|dance": ["“Left, and left, and then one is somebody else.”"],
	"at|fires": ["“Juniper. It says to the valley that somebody is up.”"],
	"at|observe": ["“They were all there last night. One counts them all the same.”"],
	"at|moss": ["Sits where the moss is not, and there is not much of that."],
	"at|table": ["Has the spoon in the air, and is listening to the reader.", "“One sits where there is room. I have sat beside everybody by now, and beside some of them twice.”", "“When the bell goes one holds the spoon where it is. Mine was nearly there.”", "Passes the salt along without looking who wants it.", "“The story is always longer than the soup.”", "“There are three sittings. One hears that the others are quite nice people.”"],
	"at|table.g": ["“They give the guests the bench with a back to it. One sits up all the straighter.”"],
	"at|mess": ["“One eats faster in here. It is the benches. They are lower.”"],
	"at|res.eat": ["“We eat where the glue dries. One learns not to lean.”"],
	"at|han.eat": ["“The presses go on next door. One chews in time.”"],
	"at|kit.eat": ["“Standing up, with one's back to the hearth. It is the best place in the house, and there is no chair in it.”"],
	"at|map": ["“The river has moved again. I have a small knife for it.”"],
	"at|draw": ["“One draws it from memory. The bridge is always longer than it was.”"],
	"at|wardrobe": ["“This coat has been to Voth six times, in six people.”"],
	"at|sand": ["“One writes it, looks at it, and wipes it out. The sand has seen better answers.”"],
	"at|evidence": ["“A thread and a letter. They disagree, and the thread has no reason to.”"],
	"at|slow": ["“We read one line in an hour. Yesterday it was a short one.”"],
	"at|forms": ["“The left foot. The other left foot.”"],
	"at|gallery": ["“From up here one sees who looks round.”"],
	"at|wheels": ["Sets the wheel going, and is gone before it has stopped.", "“This one has been sticking since the thaw. Everybody gives it a little more, so it goes the longest.”"],
	"at|pebbles": ["“A pebble a round. When the left bowl is empty it is time for tea.”"],
	"at|spout": ["“One drinks out of the hand. It is cold as far as the elbow.”"],
	"at|desks": ["“Somebody has written *no* in the margin. It is four hundred years old, and one still feels the pen.”"],
	"at|rea.up": ["“Up here is what nobody has asked for in a year. It is not dusty. It is only patient.”"],
	"at|peoples": ["“They stand side by side in here. They are quieter about it than they were.”"],
	"at|orders": ["“There were more orders once. One can see it from the gaps.”"],
	"at|cages": ["“One reads these through the bars. The bars are for the reader.”"],
	"at|strange": ["“I sit here so that somebody is sitting here.”"],
	"at|cat.drawers": ["“This drawer says *see the other drawer*. I have been to the other drawer.”"],
	"at|kee.loom": ["“One knot at a time, and without a knife.”", "Does not step back to look at the whole of it."],
	"at|kee.register": ["“It is known by heart down here. We read it all the same.”"],
	"at|kee.lamps": ["“One fills them before they ask. They do not ask twice.”"],
	"at|kee.weigh": ["“It ought to be four hundred and thirty-two. It is the hundredths that one lies awake over.”", "“We checked the scale. We have checked the other scale with it.”"],
	"at|kee.sealed": ["“They are behind the glass and I am before it. Neither of us is in a hurry.”"],
	"at|kee.book": ["Rules a line under the night, and blows on it."],
	"at|nets": ["“Nothing in there moves. One looks all the same, and one blinks last.”"],
	"at|glass.sit": ["“One hears it best with the eyes shut. With the eyes open one looks.”"],
	"at|scoops": ["“The last grain is always in the corner of the scoop.”"],
	"at|packs": ["“There are eighteen. Mine is the one that pulls to the left.”"],
	"at|treasury": ["“It is all written down. What is not written down is not here.”"],
	"at|elder.rooms": ["“I trim the lamp and go. They know by the lamp that I was there.”"],
	"at|lost": ["“One sits here to look for one's own. Most of us find somebody else's.”"],
	"at|press": ["“I ink and somebody else pulls. After the bowl we change backs.”"],
	"at|hang": ["“They dry on a line, like shirts. One is not to read them until noon.”"],
	"at|hatch": ["“Out it goes full. How it comes back is somebody else's business.”"],
	"at|larder": ["“It is all here twice, in the jar and in the book.”"],
	"at|pool": ["“One goes in as far as the chin, and after that one stops thinking about the steps.”"],
	"at|basin": ["“The water comes warm off the back of the stoves. It is our one luxury, and it has a queue.”"],
	"at|hal.wheel": ["“It has to go round once, all the way. Then one may let go.”"],
	"at|drums": ["Turns the whole row with a flat hand, the last one too."],
	"at|water": ["“It is the same water as in the valley. Up here it is only earlier.”"],
	"at|steps": ["“One sits down for a moment. I have been at it since the bend.”"],
	"at|sit": ["“One may cough. One does not cough twice.”"],
	"at|held": ["“It is raked so that one has something to leave alone.”"],
	"at|wel.bath": ["“They said that it was warm. They might have said how warm.”"],
	"at|wel.seat": ["“The stairs were explained to us as a view.”"],
	"at|clo.clerk": ["“There is not much to do here. I do it slowly.”"],
	"at|clo.tend": ["“It has one door. The plants do not seem to mind.”"],
	"at|roof": ["“The wind leaves things up here. Yesterday it was a page.”"],
	"at|ask.rail": ["“Everything on the rail has a tag. The tag says whose it is, and the rail says how heavy.”"],
	"at|scale.watch": ["“I watch the scales. The scales watch the sacks.”"],
	"at|listeners": ["“One listens, and does not nod. They begin to say what one nods at.”"],
	"at|letters": ["“Half of these are answers. We have not asked yet.”"],
	"at|pairs": ["Claps, and waits to hear whether it was an answer."],
	"at|floor": ["“The boards know where the feet go. One only has to ask them.”"],
	"at|staves": ["“They are oiled once a week and struck every day. They do not take it to heart.”"],
	"at|warm": ["“It is the warm wall. One sits down for a moment, and then it is evening.”"],
	"at|cel.wait": ["“One waits for the bath, and by and by one waits for one's towel.”"],
	"at|lavabo": ["“Both hands, as far as the wrist. The cook looks.”"],
	"at|book": ["Reads what others have come to remember, and does not turn the page back."],
	"at|board": ["“It says what there is today. One reads it in case it has changed.”"],
	"at|orchard": ["“They were planted by somebody who knew that they would not eat one.”"],
	# ---- callings
	"scribe": ["“Eleven lines an hour. Whoever says twelve has left one out.”", "“This is the fourth copy. The third had an opinion in it.”", "“A goat ate the first one. That is in the note.”", "“One copies the mistakes as well. They are somebody's.”"],
	"scribe@": ["Does not look up. The ink is wet, and the line is not finished.", "Blows on the page, and only then bows.", "Holds the brush quite still while one goes by."],
	"binder": ["“Eight stitches to a book. The ninth is for the next reader.”", "“It came back with a flower in it. The flower stays. We wrote down the page.”", "“Glue takes a night. Nobody has ever talked it out of that.”"],
	"binder@": ["Has the needle between the teeth, and nods past it.", "Presses down with both hands, and stands there a while longer than the glue needs."],
	"lens grinder": ["“It is round when it stops making a sound.”", "“Four hundred strokes, and then one changes hands, or the glass learns one's arm.”", "“I see best what is far away. It is a thing one gets from the work.”"],
	"lens grinder@": ["“One breath of dust, and a week is gone. One does not sneeze in here.”", "Wipes the glass on a sleeve, and looks through it at the sleeve."],
	"clock mender": ["“It had stopped. It was not broken. Most of them are like that.”", "“They bring it when somebody has died. We give it back going.”", "“Every one of these is right somewhere.”"],
	"clock mender@": ["Has a wheel no larger than a lentil on a fingertip, and is not breathing.", "Holds one of them to the ear, and nods, as one does to an old story."],
	"seal cutter": ["“One cuts it backwards and thinks forwards. After nine years one stops noticing.”", "“There is a fault in every one, put there. It is how we know our own.”", "“The wax is the easy part.”"],
	"seal cutter@": ["Blows the dust out of a letter, and looks into it as if into a well."],
	"archivist": ["“Three lines on the slip. The last is last night's dream, and people hurry over it.”", "“Somebody had put it back in the right place. It took us until the thaw to find it.”", "“The drawer that sticks is the one everybody wants.”"],
	"archivist@": ["“It is here. It is a question of where one asks from.”", "Shuts one drawer with a hip while opening another."],
	"reader": ["“One book at a time, and both hands.”", "“It is out. It has been out since the spring. We know who has it, and so do they.”", "“The answer has been here for some time. It is the question that is late.”"],
	"reader@": ["Is reading over somebody's shoulder, and turns red."],
	"printer": ["“A block is good for a thousand. After that the letters begin to agree with one another.”", "Is black to the elbows, and bows with the hands held behind.", "“Thirty years, and I have seen them all backwards.”", "“It goes out on Sa'arḍē. The ink has not been told.”"],
	"printer@": ["Lifts the sheet by two corners, and does not breathe until it hangs.", "Leans on the bar with the whole back. The page is a small sound under it."],
	"weaver": ["“This robe has been here longer than anybody who has worn it.”", "“A patch on a patch. Somewhere under that there is still some of the cloth.”"],
	"weaver@": ["Lifts a finger, so that nobody disturbs the count.", "Bites the thread off, and looks at the place where one cannot see it."],
	"gardener": ["“The pears are for whoever passes. What passes is mostly wind.”", "“One prunes in the cold and is thanked in the autumn, by somebody else.”", "“Moss does not like to be helped. One only takes away the rest.”"],
	"gardener@": ["Has a knife, some string, and earth to the wrists.", "Puts a snail over the wall, quite gently, and quite far."],
	"orchard hand": ["“They were planted by somebody who knew that they would not eat one.”", "“First the prop, and then the pear. The other way round one loses the branch.”"],
	"cook": ["“Seven hearths. The eighth is laid. It has never been lit, and nobody asks before noon.”", "“It is one pot. One only does it often.”", "“The sand it is roasted in comes from downstairs. It goes back again.”"],
	"cook@": ["Tastes it, waits, and salts it as if nobody were looking.", "Stirs with one hand, and with the other keeps one off the stove."],
	"baker": ["“One knows an oven with the back of the hand.”", "“Bread is the only thing here that does not wait for the clapper.”", "Has flour in one eyebrow. It has been there since four."],
	"baker@": ["Knocks on a loaf, and listens."],
	"healer": ["“Sleep, soup, and then we shall see. It is mostly sleep.”", "“On Manḍē it is backs. On Vensḍē it is thumbs.”", "“They always ask what there is at the Table. Then one knows.”"],
	"teacher": ["“The first lesson is one drop, for an hour. There are some who have never left it.”", "“They write in sand, so that nobody needs to be brave.”", "“The one who asks is mostly the one with crumbs.”"],
	"day bearer": ["“Twenty-four kilograms. In the morning it weighs nothing at all.”", "“One counts the landings. Whoever counts the steps stops on one.”", "“It goes up, and then it comes down again. It is steady work.”"],
	"lamplighter": ["“They go out clean and come back black. One would think that they had been somewhere.”", "“One thousand and ninety. Somebody counted them once, and it has been so ever since.”", "Smells of oil, and stands a little away for that reason."],
	"sweeper": ["“Nobody is to hinder whoever is sweeping. So I sweep where I want to be.”", "“It was clean yesterday as well.”", "“It is the same dust. We know each other.”"],
	"sweeper@": ["Sweeps as far as one's feet, and waits for the feet to think of it themselves.", "Leans on the broom, and looks back at how much of it there is."],
	"horn player": ["“One begins at eight years old. At ten a sound comes out.”", "“It is all in the lips. The neighbours think that it is all in the ears.”"],
	"horn player@": ["Rubs butter on the lips, and says nothing until it has gone in.", "Goes over the brass with a cloth. It was bright before.", "Winds new thread round the second joint. There are five joints, and it is always the second.", "Holds the mouthpiece up to the light, and looks at somebody through it."],
	"debater": ["“It is open or it is shut. What one may not do is lean on it.”", "“They were right. I am told that it wears off.”", "“I hold that it cannot be known. I have held it since the spring, and I know it rather well by now.”"],
	"still sitter": ["“One thinks of a great deal. One only does not hold the door for it.”", "Opens one eye, and shuts it again without any hurry.", "“Nine years on one cushion. It has been restuffed.”"],
	"clerk": ["“I write what was said. For what was meant they may come back.”", "“What was seen, what was said, what one supposes. The third column is always the longest.”", "“Forty-nine and a half. The sack says fifty. The sack is wet.”"],
	"guest monk": ["“The good bed is taken. The others are also good. It is a matter of what one is told.”", "“Guests are asked three times. At the third they say what they would like.”"],
	"guest monk@": ["“One bows at the step. The beam is lower than it looks.”"],
	"sacristan": ["“One cuts the wicks while it is light. Otherwise one does it by feel, and it is felt.”", "“Every one of them is somebody's. We do not mix the butter.”"],
	"attendant": ["“I have carried this to that door for six years. I have never seen it opened. The bowl comes back clean.”", "“One learns to walk so that the floor does not answer.”"],
	"attendant@": ["“Shoes here. They will be warm when one comes out.”"],
	"student": ["“I came up for one fact. That was in the autumn.”", "“Three books say so. Two of them have it from the third.”"],
	"student@": ["Has a finger in one book, and is reading another."],
	"novice": ["“Sand until the bell, and then beans.”", "“Somebody left crumbs. It was not our table.”", "“I know it. I am waiting until somebody else does not.”", "“My mother thinks that it is very quiet here.”", "“I am not running. I am walking as fast as one may.”", "“I have grown a hand since the snow. The robe has not.”", "“They say that one stops being hungry at twenty.”"],
	"novice@": ["Bows a little too low, and loses the book."],
	"elder": ["“I was wrong about the bridge. It has taken eleven years to write that sentence.”", "“One remembers better sitting down.”", "“They ask what it was like. It was cold, and nobody knew that it would be written down.”", "Nods, as if at something said the day before."],
	"abbot": ["Looks at one for about a breath. One looks back for about as long.", "“Sit. The tea is not good, but it is hot.”", "“I was asked to wear a robe with fewer patches. I chose one with other patches.”"],
	"operative": ["“Far. And then a little farther.”", "“The road was good. I have written down where it was not.”", "“I was never there. It rained.”", "“One can sleep anywhere. It is only a bed that takes some getting used to.”"],
	"operative@": ["Rolls the sleeves down again."],
	"master of arms": ["“The staff does nothing. It is the feet. The staff gets the blame.”", "“They come to see a blow. We show them how one is not there.”", "“Again,” and it is not said to anybody in particular.", "“Nobody was hurt this year. One of them hurt a door.”"],
	"keeper": ["“One leaves one's watch. It goes on without one.”", "“It is lighter in the book than on the back.”", "Bows late, as if from some way off.", "“It is not dark down there. It is only early.”"],
	"warden": ["“There are a hundred of us, and the wind has never once been stopped.”", "“At night one counts the stars, and then the lamps. There ought to be more stars.”", "“I used to be on the road. Now it comes past.”"],
	"warden@": ["Leans the staff in the crook of the arm, and bows round it.", "Moves one step to the left, and is no longer in the way of the view."],
	"porter": ["“By the Run. The White Stair is for those who have only themselves to carry.”", "“What goes up is barley. What comes down is news.”", "“The hoist takes the sacks. We take what the hoist forgets.”"],
	"scullion": ["“Three hundred and twenty bowls, three times. After the second one thinks about nothing at all.”", "“They lick them nearly clean. It is meant kindly.”"],
	"launderer": ["“Six hundred robes, one colour. Everybody says that this is not theirs.”", "“In winter it dries frozen. One carries it in like a door.”"],
	"lamp hand": ["“Three hundred chimneys, and one brush. The brush is new.”"],
	"lamp hand@": ["Holds a glass against the light, and breathes on it again."],
	"cleaner": ["“It shines where people hold on.”", "“The ninth from the door is the brightest. It stands at the height of a hand.”"],
	"hall cook": ["“Down here they eat to get to the end of it. I take that as praise.”", "“Upstairs they have a reader. We have the presses.”"],
	"barn hand": ["“The sign on the sack goes with the sign on the bin. After that it is all barley.”", "“Mice we have. They are entered.”"],
	"ward cook": ["“Whoever has walked forty days eats for forty days.”"],
	"stable hand": ["“They know the last bend before I do.”"],
	"smith": ["“One nail is nothing. After three hundred one knows what a nail is.”", "“The iron says when. It mostly says not yet.”"],
	"carpenter": ["“A door is open or it is shut. I only see to it that it can be either.”", "“Somebody has oiled this hinge who wished to be asked about it.”"],
	"carpenter@": ["Runs a thumb along the edge, and looks at the thumb.", "Has a nail in the corner of the mouth, and talks round it."],
	"block cutter": ["“A page is nine days. On the tenth somebody finds a better word.”", "“If the knife slips, it has slipped a thousand times.”"],
	"mason": ["“It settles by a finger in a generation. We put the finger back.”", "“The white stone is from Dongkar. They have never done the face.”"],
	"ward craftsman": ["“Everybody in the ward can mend it. I can also find it again.”"],
	"trader": ["“It is not dear. It has come a long way, and that is in it.”", "“Salt goes down the valley and paper goes up it. I stand in between, and there is a draught.”"],
	"scholar": ["“They have given me a desk, a lamp and three weeks. It is the lamp I shall miss.”", "“One may ask for any book. One does not ask why it smells of smoke.”", "“The note is longer by now than the road I came by.”"],
	"scholar@": ["Copies a line, doubts it, and copies the doubt."],
	"drover": ["“Twenty-three days, and the beasts know the last two.”", "“One walks behind. Whoever walks in front has to talk.”", "“They kneel by themselves at the right door. I never taught them that.”"],
	"pilgrim": ["“They asked what I had come to remember. I said the road. They wrote it down.”", "“My mother turned this wheel. It creaked for her too.”", "“I was told not to look up straight away. I looked up straight away.”", "“Forty days on foot, and the last hour is stairs.”", "Has dust to the knees, and new laces."],
	"villager": ["“From down there it looks smaller. From up here so do we.”", "“They mended the clock. It had been telling us a quarter less all my life.”", "“We came to look. Somebody had to come with the children.”"],
	"child": ["“They let go of the stick, and it stays up.”", "Stares, and is drawn on by the sleeve.", "“Nobody talks tomorrow. The whole day. I could do that.”", "“I counted them. There is one who winks.”"],
	"carter": ["“It is a good road, for a road.”", "“We leave in the dark, so that they can see to weigh it.”", "Has one hand on the near beast, which is asleep."],
	"headman": ["“They found that the sack was too large. It was they who said so. We had known for some time.”", "“I speak for the hamlet. It is mostly listening.”", "“One eats at their table today. Next year they eat at ours.”"],
	"envoy": ["Smiles a moment after everybody else.", "“The Sultan sends his esteem. It came on twenty-four beasts.”", "“One does not ask what it weighs. One has brought somebody who does.”"],
	"suite": ["“The envoy says that the air is excellent.”", "“We were told that there would be stairs. We were not told how many.”"],
	"guardsman": ["“They took the sword at the door, and gave me a tag for it.”", "Stands as one stands at home, and looks at the monks' hands."],
	"beast leader": ["“They did not care for the bridge. I said that it had stood. It has not stood under them.”"],
	"guest": ["“We gave a window. I am told that the light was here before.”", "“I have the room with the good bed. The next door says the same.”", "“Nobody has mentioned the sum. I have now mentioned it twice.”"],
	"why|the baths": ["“One is asked to be quick. One is not told how.”", "Has a towel over the arm, and is already there in thought."],
	"why|the day's page": ["Reads the day through once more, and puts the name under it.", "“It is the last line that takes the longest. By then one knows what it was.”"],
	"why|the gong": ["“One strikes it once. The second stroke is the one in the ears.”", "Lays a flat hand on the bronze, and it stops."],
	"why|the stars": ["“One writes down where they are. They have been very steady about it.”", "Has one eye shut, and forgets to open it again."],
	"why|the evening bowl": ["“It is what was left at noon, with more water in it, and a better temper.”"],
	"why|a hundred and eight times round": ["“Forty-one. One says it aloud, and then somebody says good morning.”", "Has a pebble in the hand, and does not say how many there are in the bowl."],
	"why|the watch": ["“Nothing. I have written it down. Nothing when I came, and nothing again since.”"],
	"why|the forty lamps": ["“One on every stone. The wind takes the ninth. One lights it again, and that is between the two of us.”"],
	"why|one breath": ["Has been in there for as long as one breath, and does not say what it was like."],
	"why|airs the rooms": ["“Nobody sleeps in them. They are made up every Sa'arḍē all the same.”", "“The child's bed is done soonest. There is not much of it.”"],
	"why|the eleven lamps": ["“They stand in a ring and look at one another. One only brings the oil.”"],
	"why|the dance of the three wheels": ["Counts under the breath, and turns when the others do."],
	"why|the long round": ["“It is the same round as every day. On Sanḍē one hears the feet.”"],
	"why|reports": ["“I begin with the weather. It gives everybody time to sit down.”"],
	"why|for the demonstration": ["“This afternoon they will look at us. So this morning we look at ourselves.”"],
	"why|was up before the clapper": ["“One wakes before it. Then one lies there and is cross with it.”"],
	"why|fills the can": ["“Three kilograms of oil, and a thousand lamps that all think that they are the first.”"],
	"at|ring": ["Does not hear. The left foot goes first, and the rest of them after it.", "“One is looked at by three hundred. One looks at one staff.”"],
	"at|masters": ["Says one word, and thirty-four feet are somewhere else.", "“They think that we are watching the staves.”"],
	"at|tiers": ["“One sees best from the fourth step. One hears best from the first.”", "“My sister's child is the third from the left, and has not seen me. It is better so.”"],
	"at|paving": ["“It is cold to sit on. One forgets it for minutes at a time.”", "Flinches, and nothing has hit anybody."],
	"at|bouts": ["“Best of three. It has been best of three since the Halving.”"],
	"at|posts": ["“The post does not hit back. It is only always still there.”"],
	"at|lectern": ["Keeps a thumb in the book, and waits for the last cough."],
	"at|hal.door": ["“One bows to the step, and the beam misses one. That is all there is to it.”"],
	"at|study": ["“It is quiet until somebody says that it is quiet.”", "“I have read this page four times. Now I shall read it.”"],
	"at|avenue": ["“The trees were put in by somebody who meant to see them grown.”", "“One can hear the wheels from here, if the wind is from upstairs.”"],
	"at|ancients": ["“They wrote everything down, and nothing about why.”"],
	"at|linen": ["“The left sleeves go first. I could not say why it is always the left sleeves.”"],
	"at|lines": ["“They dry by the evening, or they do not, and then one hangs them up again.”"],
	"at|dryers": ["“Nine hundred and sixty bowls. One of them is chipped, and everybody has had it.”"],
	"at|polish": ["Breathes on the brass, and sees somebody in it."],
	"at|table.lay": ["“The spoon lies on the left. Nobody has ever found out who decided that.”"],
	"at|rea.cart": ["“One puts them back where they were. It is a different place from where they belong.”"],
	"at|stone": ["Has one hand on it, and is not pushing."],
	"at|crown": ["Kneels down under the pack, and lets it run out over the shoulder.", "“That was today.”"],
	"at|held.tend": ["“One rakes it for them, and they leave it alone for one.”"],
	"at|cart.line": ["“One moves up by a cart's length, and then one has time again.”"],
	"at|sacks": ["“One lifts with the knees. One hears it said all day.”"],
	"at|threshold": ["“I said that I would stop here for a moment. There are quite a number of us.”"],
	"at|aisle": ["Goes along the row with the churn on one hip, and never asks.", "“The bowls come up by themselves. One only has to be there.”"],
	"at|council": ["“Ten chairs are sat in. The eleventh is dusted.”"],
	"teacher@": ["Waits for an answer, and lets one more drop fall.", "Walks along the row, and stops behind the one who is not writing."],
	"healer@": ["Counts a pulse against a small clock, and trusts the pulse.", "Tucks the blanket in on both sides, and then once more."],
	"scullion@": ["Is up to the elbows in it, and nods with the chin."],
	"launderer@": ["Wrings one end, and the other end is wrung by somebody behind the steam."],
	"mason@": ["Lays an ear to the wall, and knocks."],
	"smith@": ["Holds it up in the tongs, and waits for the colour to come down to the one that is wanted."],
	"block cutter@": ["Is cutting the letter backwards, and mouths it forwards."],
	"elder@": ["Dips the brush, thinks, and wipes it dry again."],
	"clerk@": ["Writes down that somebody has bowed."],
	"hall cook@": ["Fills the bowl to the brim, and hands it over without looking at either."],
	"still sitter@": ["Has not moved since the last one came by."],
	"sacristan@": ["Pinches a wick, and looks at the black on two fingers."],
	# ---- what one is doing, whoever one is
	"act|EAT": ["Has a mouthful, and raises the bowl a little.", "“It is the same as yesterday. That is what is good about it.”", "Turns the bowl by a quarter before drinking.", "Wipes the bowl out with the last of the tsampa, and looks at it with approval.", "Moves the bowl over, to make room for an elbow.", "Blows on the tea, and watches the butter go to the other side.", "“It is hot. One waits a moment, and then it is not.”", "Eats with the eyes on the bowl, as one is taught to.", "“I had thought that it would be turnip. It is turnip.”"],
	"act|PRAY": ["Does not hear. The lips go on.", "Comes to the end of a line, and lets one wait for it.", "The beads go on by themselves.", "Opens an eye, finds that it is only somebody, and shuts it.", "Breathes in, and is in no hurry about the rest of it."],
	"act|KORA": ["Goes round. One may walk along.", "“A hundred and eight. I have lost count, so it will be a few more.”"],
	"act|WASH": ["Says something friendly into a towel.", "Steam, and a bowed head in it."],
	"act|STUDY": ["Finishes the sentence first.", "Puts a finger on the place, and only then looks up.", "Turns the page back, and reads it again, more slowly.", "“It says the opposite two pages on. I am looking forward to that.”"],
	"act|READ_IN": ["Finishes the sentence first.", "Reads with the lips, and stops when one notices.", "Reads on, with one finger up.", "Turns the page back, and reads it again, more slowly."],
	"act|DRILL": ["Does not stop. A step has to end where it was going to.", "Breathes out, and the staff is somewhere else."],
	"act|QUEUE": ["“One behind the other. It goes faster than it looks.”"],
	"act|KNEEL": ["Is on both knees, and in no hurry to be off them."],
	"act|SIT": ["Moves up a little. It is a wide bench.", "Is doing nothing, and doing it well.", "Has taken off one shoe, to look into it.", "“I am on my way. This is the part where one sits.”"],
	"act|SWEEP": ["Sweeps as far as one's feet, and waits for the feet to think of it themselves.", "“Nobody is to hinder whoever is sweeping.” It is said without looking up."],
	"act|GUARD": ["Looks at one's hands, then at one's shoes, and is satisfied."],
	"act|TALK": ["Lets the other one finish.", "“We were speaking of soup.”", "“As I was saying,” and both of them wait until one has gone.", "Laughs without any sound, which is how one laughs in here.", "“They say that the pears will be late. They have said it every year.”"],
	"act|CARRY": ["Both hands are full. The nod is done with the eyebrows.", "Bows from the knees, because of the load."],
	"act|SICK": ["“I am told that I look better. I was not told than what.”"],
	"act|WALK": ["Bows in passing, and has passed.", "Keeps to the left, as one does here, and bows to the right.", "Walks like somebody who has set out in good time.", "Bows without breaking step, which takes some years.", "“I am expected,” and they are.", "Has somewhere to be, and one look to spare on the way.", "“It is further than it was yesterday. My knees say so.”", "Steps aside, and to the same side.", "“Mind the third step.” There is nothing the matter with the third step.", "“One thinks well on a stair. At the top one has forgotten it.”", "Nods without looking up from the floor, where the thinking is.", "Goes by with both hands in the sleeves.", "“I am early. It is a weakness.”"],
	"act|DEBATE": ["Stamps, claps, and is answered before the echo is.", "“I said that it was shut. I said it only to see.”", "Has lost, by the look of it, and is very pleased.", "“Is it open,” says the one who stands. The one who sits takes a long time over it."],
	"act|WATCH": ["Looks on, with the hands in the sleeves.", "“From here one sees most of it. The rest one hears about.”"],
	"act|STAND": ["Stands there as if one had asked them to.", "Is waiting for something, or has just had it."],
	"act|WORK": ["Does not stop. It is nearly done, and it has been for an hour.", "“It wants finishing. It has wanted finishing since the thaw.”", "Nods, and goes on with the hands."],
	"load|sack": ["Shifts the sack to the other shoulder, which is a kind of bow.", "“It is lighter than it was at the foot.”"],
	"load|pail": ["Walks from the hips, so that the tea does not notice."],
	"load|tray": ["“Mind,” and that is for the tray."],
	"load|jar": ["Has both arms round the jar, like somebody dancing."],
	"load|book": ["Has a book under the arm, and a finger still in it."],
	"load|lamp": ["Cups a hand round the flame as if it were asleep."],
	"load|wood": ["Can be seen from the knees down. The rest is wood."],
}
## what the carts of a Manḍē say of themselves, by hamlet
const HAMLETS := {"serpo": "“Eleven sacks from Serpo. They came out at the foot of the tower, as they always do.”", "jang": "“Nine from Jang. Two got wet, and we say so before the scales do.”", "shingkha": "“Nine from Shingkha. We can see the roof from our field. It is the way round that takes the time.”",
	"dongkar": "“Nine from Dongkar. The white on them is lime. It brushes off.”", "shar": "“Eight from Shar. The stone said stop, so we stopped threshing.”", "lho": "“Eight from Lho, and late. The beck was over the road.”", "ngonpo": "“Eight from Ngonpo. The path is steeper than it was.”",
	"chumig": "“Eight from Chumig. They came down by the water, and so did I.”", "nub": "“Seven from Nub. It was measured before we left. It is the same.”", "nyima": "“Seven from Nyima. We have the sun again. One sends barley.”", "tsomo": "“Six from Tsomo. The eels are for the pond.”", "ribo": "“Six from Ribo, on backs as far as the road. There is no road at Ribo.”"}
const NIGHT := ["WALK", "SIT", "STAND", "TALK", "PRAY", "KORA", "SWEEP", "WASH", "READ_IN", "STUDY"]

var _heard := PackedStringArray()          # the last sixteen things that were said


func describe(c: Dictionary) -> Array:
	var who := str(c["name"]) if c["calling"] == "abbot" else "%s · %s" % [c["name"], c["says"]]
	if not c.has("line") or float(c.get("greet", -1.0)) != float(c.get("line_at", -2.0)):
		c["line_at"] = c.get("greet", -1.0)
		c["line"] = _word(c)
	return [who, c["line"], about(c)]


## Tarsḍē between the Opening and the Closing (who is at the wheel, on watch and in bed says no word either; they are only not asked to sit)
func hushed() -> bool:
	return still_day and posmod(_m, 1440) > 372 and posmod(_m, 1440) < 1184


func _word(c: Dictionary) -> String:
	var act := str(c["act"])
	var key := str((c["cur"] as Array)[KEY]) if c["cur"] is Array else ""
	var moving := int(c["st"]) == 1
	var role := str(c["role"])
	var pools := PackedStringArray()
	if act == "SLEEP" and not moving:
		pools = ["asleep"]
	elif hushed():
		pools = [_unspoken(role, act, key, moving), "still"]
	elif (posmod(_m, 1440) > 1262 or posmod(_m, 1440) < 268) and act in NIGHT and c["why"] != "the Putting Back" and key not in ["wheel", "turner"]:
		pools = ["night"]
	else:
		if role == "carter" and G != null:
			var t: Dictionary = G.call("cart_of", c)
			if not t.is_empty() and HAMLETS.has(t["hamlet"]) and not _heard.has(HAMLETS[t["hamlet"]]):
				return _hear(HAMLETS[t["hamlet"]])
		pools.append("why|" + str(c["why"]))
		if moving:
			pools.append("load|" + str(c["load"]))
			pools.append("act|" + act)
		else:
			pools.append("at|" + key)
			if act != "EAT" and (key in _own_places(str(c["calling"])) or act == "GUARD" or act == "SWEEP" and role != "novice"):      # (at their own work, and what one sees of it)
				pools.append(str(c["calling"]) + "@")
		if moving or not (act in ["PRAY", "KNEEL", "SICK"]):
			pools.append(str(c["calling"]))
		if not moving:
			pools.append("act|" + act)
		if pools.size() > 0 and in_the_dark():
			pools.append("why|the Dark")
	var rows: Array = []
	for k: String in pools:
		if WORDS.has(k):
			rows.append(WORDS[k])
	if rows.is_empty():
		rows.append(WORDS["act|WALK"])
	# the particular first, and now and then the general; and nothing that has just been heard
	var n := int(c.get("asked_n", 0))
	c["asked_n"] = n + 1
	var from := 0 if rows.size() == 1 or _h(int(c["i"]), 61 + n) < 0.62 else 1
	for r in rows.size():
		var row: Array = rows[(from + r) % rows.size()]
		var j := int(_h(int(c["i"]), 67 + n, _m / 60) * row.size())
		for k in row.size():
			var l: String = row[(j + k) % row.size()]
			if not _heard.has(l):
				return _hear(l)
	for l: String in _heard:      # (all of them have been heard: then the one that was longest ago)
		for row: Array in rows:
			if l in row:
				_heard.erase(l)
				return _hear(l)
	return _hear(rows[0][int(_h(int(c["i"]), 71 + n) * (rows[0] as Array).size())])


## which of the silent day's lines are theirs, by what they are at
func _unspoken(role: String, act: String, key: String, moving: bool) -> String:
	if role == "child":
		return "still|child"
	if moving:
		return "still|walk"
	if act == "GUARD":
		return "still|rope" if key == "ropes" else "still|warden"
	if act == "EAT":
		return "still|bag" if key == "sit" or key.begins_with("cushion") else "still|eat"
	if key == "sit" or key.begins_with("cushion"):
		return "still|sit"
	if act == "KORA":
		return "still|kora"
	if role == "pilgrim":
		return "still|pilgrim"
	return "still|rest" if act == "SIT" else ("still|work" if act in ["WORK", "SWEEP", "CARRY", "STUDY"] else "")


func _own_places(calling: String) -> Array:
	return ((P.get("CALLINGS") as Dictionary).get(calling, {}) as Dictionary).get("at", [])


func _hear(l: String) -> String:
	_heard.append(l)
	if _heard.size() > 16:
		_heard.remove_at(0)
	return l


## what has got about of whoever walks through the house, who says so, and how: once, by somebody it concerns, and never at once. There are twelve hundred of them, and it is
## a quiet house. The keys are the flags the rooms set (longsong.gd DEEDS and the zones' own)
const HEARD := {
	"arrived": [["warden", "pilgrim", "villager"], "“There is a twig more on the fire. Then somebody has arrived.”"],
	"stone": [["pilgrim", "warden", "villager"], "“There is a stone on the wall that does not know the others yet.”"],
	"struck": [["warden", "master", "novice"], "“The fourth post was struck today by somebody who had not been told to. It has done it good.”"],
	"opinion": [["clerk", "elder", "guest monk"], "“One's opinion is in the bowl, I hear. It is dry there. Hardly anybody reads them.”"],
	"unsaid": [["clerk", "scholar"], "“Nothing was said at the desk, and it has been written down. It took a line.”"],
	"night_line": [["clerk", "guest monk"], "“There is a line in the porter's book that the porter did not write. It is in the right hand, and it is quite correct.”"],
	"swept": [["sweeper", "novice", "sacristan", "warden"], "“The Hall was swept by a guest. We shall leave it as it is, for as long as it holds.”"],
	"cha.lit": [["sacristan", "pilgrim", "lamplighter"], "“There is one burning that none of us has lit. I have given it butter.”"],
	"widdershins": [["elder", "sacristan", "pilgrim"], "“Somebody has gone round the other way. The wheels did not mind. It was the people.”"],
	"ate": [["novice", "cook", "scullion", "reader"], "“There was one bowl more than there were names. It came back clean.”"],
	"kit_bun": [["cook", "baker", "novice"], "“We are short of a bun. It has been entered as eaten.”"],
	"tab_grain": [["cook", "scullion", "reader", "scribe"], "“There is a grain in one of the cups. It was heard as far as the hatch.”"],
	"answered": [["clerk", "scholar", "archivist"], "“It has been taken down. It was read back to me, and it was shorter than it must have been.”"],
	"novice": [["novice", "teacher"], "“Twenty times, I heard. I was at eleven when I fell over.”"],
	"third_line": [["archivist", "reader", "student"], "“It takes a low lamp to see that line. Most of us hold it too high.”"],
	"res.sherd": [["clock mender", "lens grinder", "seal cutter", "elder"], "“Twenty-one are in. One of them was not put in by us, and it is not the crooked one.”"],
	"res.leaf": [["binder", "scribe", "elder"], "“The sheet for the hole has been found. It was the fifty-fourth. We had got as far as the thirtieth.”"],
	"wrong": [["elder", "attendant", "clerk"], "“It has been said aloud. After that the door is only wood.”"],
	"wrong_hung": [["elder", "attendant", "scribe"], "“There is one more hanging there. I went to look for it, and found my own.”"],
	"tea_up": [["attendant", "scullion", "elder"], "“The pot has come down again, cold and full. So all is as it should be.”"],
	"one_grain": [["day bearer", "keeper"], "“It was short by a grain. We did not look for it. One does not, the first time.”"],
	"carried": [["day bearer", "lamplighter", "elder", "horn player"], "“There were nineteen on the stair. We counted twice, and wrote down eighteen.”"],
	"vouched": [["keeper"], "“Somebody has spoken for one. It is in the book, and I know the hand.”"],
	"kee.watch": [["keeper"], "“It loses a little. It will be right by and by, and after that it will be wrong with the others.”"],
	"kee.slip": [["keeper"], "“The slip is on its hook. It was not a bad guess.”"],
}
var _news := {}                    # flag -> the minute the house first heard of it; -1 when it has been said

## a line that whoever is spoken to says of the walker, or "" (`p_host` is the scene)
func known(c: Dictionary, p_host: Object) -> String:
	var h := posmod(_m, 1440)
	if p_host == null or not p_host.has_method("has") or hushed() or h > 1262 or h < 268 or c["act"] in ["SLEEP", "PRAY", "SICK", "KNEEL"]:
		return ""
	var out := ""
	for f: String in HEARD:
		if not bool(p_host.call("has", f)):
			continue
		if not _news.has(f):
			_news[f] = _m
			continue
		if out != "" or int(_news[f]) < 0 or _m - int(_news[f]) < 4:
			continue
		var q: Array = HEARD[f]
		if c["calling"] in q[0] or c["role"] in q[0]:
			_news[f] = -1
			out = q[1]
	return out


## the giant is before the sun just now
func in_the_dark() -> bool:
	var h := posmod(_m, 1440)
	return h > 588 and h < 712 and _dark_on(_m / 1440)


## rooms one is not "in", by what they are called
const ON := {"fro.road": "On the Bridge", "fro.gate": "At the Great Gate", "fro.avenue": "On the Avenue", "fro.drill": "On the Drill Ground", "fro.stair": "On the Great Stair", "fro.terrace": "At the Threshold", "fro.roof": "On the Terrace over the Hall",
	"ask.porter": "At the Porter's", "hal.stair": "On the White Stair", "cha.founders": "Before the Founders", "deb.lobby": "At the Two Doors", "rea.answers": "Among the Answers", "wel.lobby": "On the Bowing Step", "tes.wait": "On the Bench",
	"tes.secretary": "With the Secretary of the Order", "clo.stair": "On the Masters' Stair", "ass.attic": "Behind the Vault", "rou.se": "On the Stair to the Upper Round", "rou.sw": "On the Stair to the Upper Round", "tab.way": "On the Way to the Table",
	"tab.lavabo": "At the Washing Place", "kit.hatch": "At the Hatch", "kit.round": "At the Eight Fires", "cel.lobby": "By the Clapper", "res.way": "On the Way to the Restoration Halls", "res.fire": "At the Stove", "res.books": "With the Menders of Books",
	"res.tea": "At the Workshops' Table", "red.stair": "On the Red Stair", "cat.way": "On the Way to the Catalogue", "cat.keep": "At the Keepers' Door", "cat.steps": "On the Way Down to the Stacks", "sch.master": "With the Master of Novices",
	"gar.way": "On the Way to the Garden", "doj.arms": "At the Arms Wall", "doj.floor": "On the Floor", "doj.masters": "Among the Masters of Arms", "doj.bones": "At the Bonesetter's", "chr.clerks": "Among the Chroniclers", "sil.brother": "With Brother Silence",
	"sil.draw": "With the Map Makers", "abb.pantry": "At the Attendant's", "abb.balcony": "On the Balcony", "hou.walk": "On the Roof, East", "hou.west": "On the Roof, West", "hou.bridge": "On the Bridge to the Watch", "nec.top": "Under the Floor",
	"nec.e": "On the Long Stair", "kee.gate": "At the Warden's Gate", "kee.table": "At the Keepers' Table", "tit.scales": "On the Weighing Floor", "tit.clerk": "With the Clerk of the Tithe", "pre.smith": "At the Smiths'", "pre.wood": "At the Carpenters'",
	"han.stair": "On the Servants' Stair", "han.low": "On the Way under the Welcome", "han.hoist": "At the Hoist", "run.link": "On the Way to the Red Pantry"}


## what somebody is about, in a sentence: where, until when, and what comes next (for a panel, or for whoever wonders)
func about(c: Dictionary) -> String:
	if bool(c["away"]):
		return "Away."
	var cur: Array = c["cur"]
	var room := ""
	if int(c["node"]) >= 0:
		room = _name_of((walk.get("room") as PackedStringArray)[int(c["node"])], "")
	if int(c["st"]) == 1 and c["nx"] is Array:
		var nx: Array = c["nx"]
		if int(nx[AT]) <= _m:
			return "On the way to %s%s." % [_named(nx), ", and a little late" if _m - int(nx[AT]) > 4 and int(nx[HOW]) & Week.FIRM else ""]
		return "On the way to %s, for %s." % [_named(nx), _hour(int(nx[AT]))]
	if bool(c["ward"]):
		return "In the ward."
	var l: String = ON.get((walk.get("room") as PackedStringArray)[int(c["node"])], "In %s" % room) if room != "" else "Here"
	if c["act"] == "SLEEP":
		l = {"down": "Below the Sleeping House", "school": "In the row over the Long Board"}.get(c["home"], l) if c["hid"] else l
		return l + (", until the clapper." if c["role"] in ["monk", "novice"] and (posmod(_m, 1440) > 1200 or posmod(_m, 1440) < 240) else ".")
	var until := int(cur[TO])
	return "%s until %s." % [l, _hour(until)] if until > _m and until - _m < 720 else l + "."


func _named(b: Array) -> String:
	if b[KEY] == "bed":
		return "bed"
	var q: Dictionary = places.get(b[KEY], {})
	var key: String = b[KEY]
	if key.begins_with("room:") and key != "room:aside":
		return _name_of(key.trim_prefix("room:"), "the next thing")
	if key.begins_with("store:") and G != null:
		var s: Dictionary = (G.get("stores") as Dictionary).get(key.trim_prefix("store:"), {})
		return "the ward" if str(s.get("room", "")).begins_with("ward.") else _name_of(str(s.get("room", "")), "the next thing")
	if q.is_empty():
		return "the next thing"
	if bool(q["hid"]):
		return "the ward"
	return _name_of(q.get("room", ""), "the next thing")


## (what the room behind the map makers is for is not said)
func _name_of(room: String, other: String) -> String:
	var l := "a small room" if room == "sil.radio" else str(((P.get("rooms") as Dictionary).get(room, {}) as Dictionary).get("name", other))
	if l.begins_with("The "):
		return "the " + l.trim_prefix("The ")
	return l if room == "" or l == other or l == "a small room" or l.begins_with("Stack") else "the room called " + l


static func _hour(m: int) -> String:
	return "%d:%02d" % [(m / 60) % 24, m % 60]
