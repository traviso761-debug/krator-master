extends RefCounted
## Up the ladder at the foot of a bunk (sw_beds.gd: LADDER) into its upper bed, and down again: a walk that ends in such a bed
## has two legs more, up the rungs and over the foot of the bed, and one that begins there has them first. Where one is on them,
## what its hands hold, and what its feet are to know (KCharFigure.climbs, kchar_climb.gd). `q` counts the steps: at 1 the left
## foot is on the first rung, at 2 the right on the second, at 3 the left on the third.

const Beds := preload("res://skywatch/sw_beds.gd")
const STAND := 0.34             # metres from the rungs to the middle of one who climbs
const STEP_S := 0.75            # seconds a step takes, and getting over the foot of the bed
const OVER_S := 1.3
const WALK := 1.2               # metres a second people walk (a leg's length is counted in what one walks meanwhile)
const STEPS := 3.0


## a ladder, from where one lies in the upper bed: the bunk's own frame is `frame` (its head at -z, the deck at 0)
static func of_bunk(frame: Transform3D, lies: Vector3, yaw: float) -> Dictionary:
	var L: Dictionary = Beds.LADDER
	var foot := frame * Vector3((float(L["x0"]) + float(L["x1"])) * 0.5, 0.0, float(L["z"]) + STAND)
	var rungs := PackedFloat32Array([0.0])
	for y: float in L["rungs"]:
		rungs.append(y + 0.5 * float(L["thick"]))
	return {"frame": frame, "foot": foot, "rungs": rungs, "bed": lies, "lies": yaw, "heads": yaw + PI}


## its legs put after the points a walk has (`up`), or as its first (`up` false: into empty ones)
static func go_by(L: Dictionary, up: bool, pts: Array[Vector3], snaps: Array[bool], legs: Dictionary) -> void:
	var foot: Vector3 = L["foot"]
	var top := foot + Vector3(0.0, rise(L["rungs"], STEPS), 0.0)
	for p: Array in ([[foot, ""], [top, "rungs"], [L["bed"], "over"]] if up else [[L["bed"], ""], [top, "over"], [foot, "rungs"]]):
		if p[1] == "" and up:
			continue                         # (it is there already)
		if p[1] != "":
			legs[pts.size()] = {"ladder": L, "part": p[1], "to": 1 if up else -1, "long": WALK * (STEP_S * STEPS if p[1] == "rungs" else OVER_S)}
		pts.append(p[0])
		snaps.append(false)


## where one is so much (0 to 1) of the way along such a leg: [the place, the way it faces, the step it is in]
static func at(on: Dictionary, f: float) -> Array:
	var L: Dictionary = on["ladder"]
	var g: float = f if on["to"] > 0 else 1.0 - f
	var foot: Vector3 = L["foot"]
	if on["part"] == "rungs":
		return [foot + Vector3(0.0, rise(L["rungs"], g * STEPS), 0.0), L["heads"], g * STEPS]
	var top := foot + Vector3(0.0, rise(L["rungs"], STEPS), 0.0)
	var k := smoothstep(0.0, 1.0, g)
	return [top.lerp(L["bed"], k) + Vector3(0.0, 0.12 * sin(PI * g), 0.0), lerp_angle(L["heads"], L["lies"] + 0.01, k), STEPS]


## how high one is over the ladder's foot at a step: a foot goes up first, and then it takes the rest up after it
static func rise(rungs: PackedFloat32Array, q: float) -> float:
	if q <= 1.0:
		return 0.0
	var k := mini(floori(q), rungs.size() - 2)
	return lerpf(rungs[k - 1], rungs[k], smoothstep(0.0, 1.0, q - k))


## what is under it (KCharFigure.climbs)
static func climbs(on: Dictionary, q: float) -> Dictionary:
	return {"rungs": on["ladder"]["rungs"], "q": q, "y": rise(on["ladder"]["rungs"], q), "off": STAND} if on["part"] == "rungs" else {}


## where its hands hold on: the left foot's post and the stile, each a little higher as the other side's foot goes up
static func hands(on: Dictionary, q: float) -> Dictionary:
	if on["part"] != "rungs":
		return {}
	var L: Dictionary = Beds.LADDER
	var fr: Transform3D = on["ladder"]["frame"]
	var z: float = float(L["z"]) + 0.07
	var r := 1.22 + 0.33 * smoothstep(0.0, 1.0, q) + 0.33 * smoothstep(2.0, 3.0, q)
	var l := 1.12 + 0.60 * smoothstep(1.0, 2.0, q)
	return {"R": fr * Vector3(float(L["x1"]), r, z), "L": fr * Vector3(float(L["x0"]), l, z)}
