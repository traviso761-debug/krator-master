extends RefCounted
## THE CITADEL OF EREWHON, THE PLAN AS DATA (2026-12-24). godot/citadel/PLAN.md says why each thing is as it is; this file says where.
## Nothing here draws: the zone builders (cd_z_*.gd), the residents (cd_sim_plan.gd), the drawings (tools/draw_plan.py) and the audit
## (audit(), tests/citadel_plan_test.gd) all read these records.
##   X east, Z south, Y up, metres: the open-world town's own axes. town x = X, town z = Z + 404, height over the lake = Y + 170.
##   The noon sun stands due NORTH (59 degrees south); the giant hangs in the north-east, 22 to 25 degrees up, for ever.
## All plans are in these axes, whatever the zone; a builder works in its zone's own frame (frame(id)).

const TOWN_Z := 404.0             # what to add to Z for the town's z
const LAKE := -170.0              # the lake's level here: Y 0 is 170 m over it
const SITE_PX := Vector2(841.0, 1507.9)      # the scale model's pixel: the sun, the giant and the eclipse are asked for there
const DAY := 0.0                  # 17 Ceppaṭampar, the game's first day, a Manḍē: petitions
const HOUR := 14.5                # ... when the rest after noon is over and everybody is back at work; the sun has gone round to the north-west and rakes the fronts
const WALL_X := 208.0
const WALL_Z := 244.0

const YC := -1.5                  # the forecourt
const YP := 4.5                   # the palace floor
const YU := -2.5                  # the undercroft under it
const YD := 2.5                   # the Dome's floor
const YI := -9.0                  # the ice pits'
const YS := -8.5                  # the cistern's walk
const Y_BASIN := 19.5             # the water in the tower
const Y_SEA := -9.5               # the cistern's water

const DOME := Vector2(-126.0, 70.0)      # the Pleasure Dome's middle; its plan is turned 45 degrees
const Q := 0.70710678
const DOME_NE := Vector2(Q, -Q)          # toward the giant, down the pool
const DOME_SE := Vector2(Q, Q)           # toward the door, the rotunda and the court
const WHEEL := Vector2(0.0, 193.0)       # the Wheel House's middle
const HUB := 8.0                         # its white octagon, middle to side
const HALL := Rect2(-16.0, 110.0, 32.0, 44.0)      # the Hall of the Decree, wall to wall
const BAY := 8.8                         # its five bays
const NAVE := 10.0                       # half the nave
const CROWN := 24.0                      # the vault's crown over the floor
const WHEEL_WIN := Vector2(17.5, 5.0)    # the wheel window: its middle over the floor, its radius
const FOUNTAIN := Vector2(0.0, 60.0)     # the Threshers' Fountain
const BOWL := Vector2(168.0, 43.0)       # the Bowl of Climates
const BOWL_R := 28.0


## a zone: at (its frame's origin), yaw (degrees), bit (its render layer: two zones may share one if they are far apart), out (open air),
## far: how far off its insides are drawn. `sees`: whose insides stand open to it
const ZONES := {
	"gate": {"at": [0.0, -1.5, 0.0], "bit": 1, "title": "The North Gate", "sub": "the Biwēr's", "sees": ["court"], "far": 4000.0},
	"court": {"at": [0.0, -1.5, 60.0], "bit": 2, "out": true, "title": "The Court of the Thousand", "sub": "five miles, with a mazy motion", "sees": ["gate", "talar"]},
	"talar": {"at": [0.0, 4.5, 102.0], "bit": 3, "out": true, "title": "The Talar", "sub": "eighteen villages, eighteen columns", "sees": ["court", "decree"]},
	"decree": {"at": [0.0, 4.5, 132.0], "bit": 4, "title": "The Hall of the Decree", "sub": "a stately pleasure-dome", "exp": 1.0, "far": 60.0, "sees": ["talar"]},
	"waiting": {"at": [-41.0, 4.5, 136.0], "bit": 5, "title": "The Waiting", "sub": "four rooms, each better than the last", "sees": ["rills", "spine"]},
	"feast": {"at": [41.0, 4.5, 130.0], "bit": 6, "title": "The Hall of the Two Horns", "sub": "feasts of state", "sees": ["chasm", "spine"]},
	"spine": {"at": [0.0, 4.5, 165.5], "bit": 7, "title": "The Long Passage", "sub": "", "sees": ["decree", "waiting", "feast", "wheel", "divan", "cups"]},
	"wheel": {"at": [0.0, 4.5, 193.0], "bit": 8, "title": "The Wheel House", "sub": "eight rooms and a still water", "sees": ["spine", "upper", "sultan"]},
	"sultan": {"at": [0.0, 11.9, 193.0], "bit": 9, "title": "The Sultan's Rooms", "sub": "carried up, and carried down", "sees": ["wheel"]},
	"divan": {"at": [-43.0, 4.5, 193.0], "bit": 10, "title": "The Divan and the Library", "sub": "eight seats and a lattice", "sees": ["spine"]},
	"cups": {"at": [43.0, 4.5, 193.0], "bit": 11, "title": "The Court of Cups", "sub": "", "sees": ["spine", "upper"]},
	"upper": {"at": [0.0, 4.5, 224.5], "bit": 0, "out": true, "title": "The Upper Garden", "sub": "", "sees": ["wheel", "tower", "cups"]},
	"tower": {"at": [0.0, 1.2, 238.0], "bit": 12, "title": "The Water Tower", "sub": "the head of everything", "sees": ["upper"]},
	"kitchen": {"at": [41.0, -2.5, 130.0], "bit": 13, "title": "The Kitchens", "sub": "six fires", "sees": ["chasm", "under", "way"], "amb": 0.075, "ambc": Color(0.68, 0.64, 0.60), "fog": 2.6, "exp": 1.15, "gif": 0.3},
	"under": {"at": [0.0, -2.5, 193.0], "bit": 14, "title": "The Household Below", "sub": "the same people the other way up", "sees": ["kitchen", "way", "chasm"], "amb": 0.075, "ambc": Color(0.68, 0.61, 0.56), "fog": 2.2, "exp": 1.25, "gif": 0.3},
	"way": {"at": [-90.0, -5.5, 120.0], "bit": 15, "title": "The Under-Way", "sub": "nobody told them not to", "sees": ["under", "kitchen"], "amb": 0.075, "ambc": Color(0.68, 0.61, 0.56), "fog": 4.0, "exp": 1.3, "gif": 0.0},
	"dome": {"at": [-126.0, 2.5, 70.0], "yaw": -45.0, "bit": 16, "title": "The Pleasure Dome", "sub": "black, white and gold", "sees": ["night", "way"], "exp": 1.05, "noon": 0.72, "far": 80.0},
	"ice": {"at": [-126.0, -9.0, 70.0], "yaw": -45.0, "bit": 17, "title": "The Caves of Ice", "sub": "", "sees": ["dome"], "exp": 1.1},
	"harem": {"at": [-181.0, 0.9, 72.0], "bit": 4, "title": "The Household of the Dome", "sub": "the Valide's", "sees": ["night"], "far": 40.0},
	"sea": {"at": [0.0, -8.5, 50.0], "bit": 18, "title": "The Sunless Sea", "sub": "measureless to man", "exp": 1.35, "fog": 9.0, "fogc": Color(0.72, 0.84, 1.0), "gif": 0.12, "amb": 0.07, "ambc": Color(0.42, 0.66, 1.0), "sees": []},
	"temple": {"at": [-112.0, 1.5, 204.0], "bit": 6, "title": "The Temple of the Turning", "sub": "it does not call, it sings", "sees": ["forest"], "far": 45.0},
	"envoys": {"at": [-181.0, 0.4, 145.0], "bit": 8, "title": "The Envoys' House", "sub": "as they surely like it", "sees": ["rills"]},
	"guard": {"at": [-181.0, 1.4, 206.0], "bit": 5, "title": "The Guard and the Stable", "sub": "a hundred and ninety years of peace", "sees": ["forest"], "far": 40.0},
	"mint": {"at": [94.0, -1.0, 40.0], "bit": 16, "title": "The Treasury", "sub": "and the court's mint", "sees": []},
	"seals": {"at": [117.0, -0.3, 121.0], "bit": 17, "title": "The Chancellery of Seals", "sub": "", "sees": []},
	"vizier": {"at": [118.0, 1.0, 195.0], "bit": 4, "title": "The Grand Vizier's House", "sub": "no gold", "sees": []},
	"bath": {"at": [172.0, 0.0, 120.0], "bit": 8, "title": "The Grand Bath", "sub": "", "sees": ["bowl"]},
	"yard": {"at": [173.0, 0.4, 190.0], "bit": 7, "out": true, "title": "The Yard", "sub": "the Gate of Loads", "sees": []},
	"night": {"at": [-112.0, -1.2, 60.0], "bit": 0, "out": true, "title": "The Night Garden", "sub": "to be walked before dawn", "sees": ["dome"]},
	"rills": {"at": [-108.0, -0.4, 136.0], "bit": 0, "out": true, "title": "The Garden of the Rills", "sub": "many an incense-bearing tree", "sees": ["waiting", "envoys"]},
	"forest": {"at": [-108.0, 0.8, 200.0], "bit": 0, "out": true, "title": "The Old Forest", "sub": "with sunny spots", "sees": ["temple"]},
	"chasm": {"at": [80.0, 0.0, 166.0], "bit": 0, "out": true, "title": "The Chasm", "sub": "a savage place", "sees": ["kitchen", "feast"]},
	"bowl": {"at": [168.0, -1.2, 43.0], "bit": 0, "out": true, "title": "The Bowl of Climates", "sub": "", "sees": []},
	"street": {"at": [100.0, -1.2, 80.0], "bit": 0, "out": true, "title": "Counting Street", "sub": "", "sees": []},
	"walls": {"at": [0.0, 0.0, 0.0], "bit": 0, "out": true, "title": "", "sub": "", "sees": []},
}


static func v3(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


static func frame(id: String) -> Transform3D:
	var z: Dictionary = ZONES.get(id, {"at": [0.0, 0.0, 0.0]})
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(z.get("yaw", 0.0)))), v3(z["at"]))


## the Dome's own plan (a: metres toward its door, south-east; b: metres toward the dais, south-west) in the citadel's
static func dm(a: float, b: float) -> Vector2:
	return DOME + DOME_SE * a - DOME_NE * b


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func drect(a0: float, b0: float, a1: float, b1: float) -> PackedVector2Array:
	return PackedVector2Array([dm(a0, b0), dm(a1, b0), dm(a1, b1), dm(a0, b1)])


## n sides, `ap` from the middle to a side, the first side facing +x
static func ngon(n: int, ap: float, c := Vector2.ZERO, turn := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var r := ap / cos(PI / n)
	for i in n:
		var a := turn + (i - 0.5) * TAU / n
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out


## a square corner room of the Wheel House, its corner toward the hub cut off
static func corner(sx: float, sz: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in [Vector2(8.5, 10.5), Vector2(10.5, 8.5), Vector2(22, 8.5), Vector2(22, 22), Vector2(8.5, 22)]:
		out.append(WHEEL + Vector2(p.x * sx, p.y * sz))
	if sx * sz < 0.0:
		out.reverse()
	return out


## whether a point of the plan is in a room, or in a bay of it that hangs outside its walls ("bays": more outlines)
static func holds(r: Dictionary, p: Vector2) -> bool:
	if Geometry2D.is_point_in_polygon(p, r["poly"]):
		return true
	for b: PackedVector2Array in r.get("bays", []):
		if Geometry2D.is_point_in_polygon(p, b):
			return true
	return false


## all the corners of a room, those of its bays too
static func corners(r: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array(r["poly"])
	for b: PackedVector2Array in r.get("bays", []):
		out.append_array(b)
	return out


static func _r(id: String, name: String, poly: PackedVector2Array, y: float, h: float, o := {}) -> Dictionary:
	var d := {"id": id, "zone": id.get_slice(".", 0), "name": name, "poly": poly, "y": y, "h": h}
	d.merge(o)
	return d


## every room: id "zone.room", its name, its floor's outline, its floor, its height.
## who: g guests are led here, h the household's own, s servants, w the water's people, o officials. open: under the sky.
## in: it lies inside another room's volume (a gallery). bed: how many sleep here
static func rooms() -> Array:
	var W := WHEEL
	return [
		# the way in
		_r("gate.terrace", "the Balcony of the Lake", PackedVector2Array([Vector2(-30, -26), Vector2(-4.5, -26), Vector2(-4.5, -38), Vector2(4.5, -38), Vector2(4.5, -26), Vector2(30, -26), Vector2(30, -10.6), Vector2(-30, -10.6)]), YC, 30.0, {"who": "g", "open": true}),
		_r("gate.passage", "the Throat", rect(-4, -10, 4, 13.4), YC, 10.0, {"who": "g"}),
		_r("gate.wheel_w", "the Wheel of Going In", rect(-24, -7.5, -10.5, 6), YC, 21.0, {"who": "g"}),
		_r("gate.wheel_e", "the Wheel of Going Out", rect(10.5, -7.5, 24, 6), YC, 21.0, {"who": "g"}),
		_r("gate.ward_w", "the Biwēr's watch room", rect(-9.4, 3.2, -5.2, 12.8), YC, 4.0, {"who": "o"}),
		_r("gate.ward_e", "the book of names", rect(5.2, 3.2, 9.4, 12.8), YC, 9.2, {"who": "o"}),
		_r("court.yard", "the Court of the Thousand", PackedVector2Array([Vector2(-50, 14.4), Vector2(50, 14.4), Vector2(50, 95.4), Vector2(14.8, 95.4), Vector2(14.8, 83.4), Vector2(-14.8, 83.4), Vector2(-14.8, 95.4), Vector2(-50, 95.4)]), YC, 30.0, {"who": "g", "open": true}),
		_r("court.arc_w", "the west arcade", rect(-58, 14.4, -51, 95.4), YC, 6.5, {"who": "g", "open": true}),
		_r("court.arc_e", "the east arcade", rect(51, 14.4, 58, 95.4), YC, 6.5, {"who": "g", "open": true}),
		_r("court.clerks", "the petition clerks", rect(-68, 18, -59, 46), YC, 5.0, {"who": "o"}),
		_r("court.iwan_w", "the west iwan", rect(-68.5, 53, -59, 67), YC, 8.5, {"who": "g"}),
		_r("court.keeper", "the Keeper of Waters' house", rect(-68, 73.4, -59, 83.4), YC, 5.0, {"who": "w", "bed": 1}),
		_r("court.company", "the gate company's room", rect(59, 18, 68, 46), YC, 5.0, {"who": "o", "bed": 8}),
		_r("court.iwan_e", "the east iwan", rect(59, 53, 68.5, 67), YC, 8.5, {"who": "g"}),
		_r("court.lung", "the Lung", rect(-13.6, 91.4, 13.6, 95.2), YC, 2.7, {"who": "w"}),
		_r("talar.loggia", "the Talar", rect(-30, 96, 30, 107.4), YP, 10.0, {"who": "g", "open": true}),
		_r("talar.west", "the west terrace", rect(-62, 96, -30, 109.4), YP, 20.0, {"who": "g", "open": true}),
		_r("talar.east", "the east terrace", rect(30, 96, 62, 109.4), YP, 20.0, {"who": "g", "open": true}),
		# the Hall
		_r("decree.hall", "the Hall of the Decree", rect(-16, 110, 16, 154), YP, CROWN, {"who": "g"}),
		_r("decree.gal_w", "the west gallery", rect(-16, 110, -12.4, 154), YP + 9.0, 5.0, {"who": "h", "in": "decree.hall"}),
		_r("decree.gal_e", "the east gallery", rect(12.4, 110, 16, 154), YP + 9.0, 5.0, {"who": "h", "in": "decree.hall"}),
		_r("decree.dock", "where the litter waits", rect(-5, 156, 5, 162), YP, 4.6, {"who": "h"}),
		_r("decree.robing", "the robing room", rect(-16, 156, -6.2, 162), YP, 4.6, {"who": "h"}),
		_r("decree.closet", "the listening closet", rect(6.2, 156, 10.2, 162), YP, 4.6, {"who": "h"}),
		_r("decree.gongs", "the gong and the hour", rect(11.4, 156, 16, 162), YP, 4.6, {"who": "s"}),
		# the west wing
		_r("waiting.loggia", "the garden loggia", rect(-62, 110.6, -58.8, 162), YP, 6.0, {"who": "g", "open": true}),
		_r("waiting.felt", "the Felt Room", rect(-57.8, 111, -42.8, 126), YP, 7.0, {"who": "g"}),
		_r("waiting.tile", "the Tile Room", rect(-57.8, 127.2, -42.8, 141), YP, 8.0, {"who": "g"}),
		_r("waiting.cabinet", "the Painted Cabinet", rect(-57.8, 142.2, -45.6, 152), YP, 6.6, {"who": "g"}),
		_r("waiting.glass", "the Glass Room", rect(-57.8, 153.2, -45.6, 162), YP, 8.0, {"who": "g"}),
		_r("waiting.back", "the ushers' corridor", rect(-41.6, 111, -38.8, 162), YP, 3.6, {"who": "s"}),
		_r("waiting.ushers", "the ushers' room", rect(-37.6, 111, -20.6, 124), YP, 5.0, {"who": "s"}),
		_r("waiting.stair", "the west back stair", rect(-37.6, 125.2, -20.6, 137), YP, 5.0, {"who": "s"}),
		_r("waiting.silver", "the silver room", rect(-37.6, 138.2, -20.6, 150), YP, 5.0, {"who": "s"}),
		_r("waiting.ledge", "the west gallery's stair", rect(-37.6, 151.2, -20.6, 162), YP, 12.0, {"who": "h"}),
		# the east wing
		_r("feast.hall", "the Hall of the Two Horns", rect(22, 111, 56, 149), YP, 13.0, {"who": "g"}),
		_r("feast.gallery", "the horned gallery", rect(22, 111, 56, 115.4), YP + 6.4, 5.0, {"who": "g", "in": "feast.hall"}),
		_r("feast.balcony", "the balcony of the Chasm", rect(57.4, 111, 62, 149), YP, 9.0, {"who": "g", "open": true}),
		_r("feast.servery", "the servery", rect(22, 150.4, 56, 162), YP, 5.0, {"who": "s"}),
		# the passage behind everything
		_r("spine.west", "the west passage", rect(-61, 163.2, -20.2, 168), YP, 6.0, {"who": "g"}),
		_r("spine.mid", "the middle passage", rect(-19, 163.2, 19, 168), YP, 6.0, {"who": "g"}),
		_r("spine.east", "the east passage", rect(20.2, 163.2, 61, 168), YP, 6.0, {"who": "g"}),
		# the Wheel House, from the north, sunwise as the Xanadui count: gold, saffron, green, turquoise, blue, violet, white, crimson
		_r("wheel.hub", "the Still Water", ngon(8, HUB, W), YP, 27.0, {"who": "g"}),
		_r("wheel.gold", "the Room of Gifts", rect(-7, 171, 7, 183.5), YP, 6.4, {"who": "g"}),
		_r("wheel.saffron", "the Room of Maps", corner(1, -1), YP, 6.4, {"who": "g"}),
		_r("wheel.green", "the Room of Tea", rect(9.5, 186, 22, 200), YP, 6.4, {"who": "g"}),
		_r("wheel.opal", "the Room of Opals", corner(1, 1), YP, 6.4, {"who": "g"}),
		_r("wheel.blue", "the Room of Dreams", rect(-7, 202.5, 7, 215), YP, 6.4, {"who": "g", "bed": 6}),
		_r("wheel.violet", "the Room of Strings and Swords", corner(-1, 1), YP, 6.4, {"who": "g"}),
		_r("wheel.white", "the Physicians' Room", rect(-22, 186, -9.5, 200), YP, 6.4, {"who": "h"}),
		_r("wheel.crimson", "the Room of Robes", corner(-1, -1), YP, 6.4, {"who": "h"}),
		_r("sultan.ring", "the ring", ngon(8, 12.0, W), YP + 7.4, 5.6, {"who": "h", "hole": ngon(8, 9.5, W), "in": "wheel.hub"}),
		_r("sultan.ante", "the antechamber", rect(-12, 171, 12, 180), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.stair", "the stair of state", rect(13.2, 171, 22, 183.8), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.hoist", "the litter hoist", rect(-22, 171, -13.2, 183.8), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.dice", "the Room of the Pair of Dice", rect(13.2, 185, 22, 201), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.robes", "the wardrobe", rect(-22, 185, -13.2, 201), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.bed", "the state bedchamber", rect(-12, 206, 12, 215), YP + 7.4, 6.4, {"who": "h", "bed": 1, "bays": [PackedVector2Array([Vector2(-1.7, 214.9), Vector2(1.7, 214.9), Vector2(1.7, 215.95), Vector2(2.4, 215.95), Vector2(1.94, 217.36), Vector2(0.74, 218.23),
			Vector2(-0.74, 218.23), Vector2(-1.94, 217.36), Vector2(-2.4, 215.95), Vector2(-1.7, 215.95)])]}),      # (its window: cd_bay.gd)
		_r("sultan.bath", "the Sultan's bath", rect(-22, 202.2, -13.2, 215), YP + 7.4, 5.6, {"who": "h"}),
		_r("sultan.plain", "the plain room", rect(13.2, 208.4, 18.4, 215), YP + 7.4, 3.0, {"who": "h", "bed": 1}),
		_r("sultan.linen", "the linen press", rect(13.2, 202.2, 22, 207.2), YP + 7.4, 3.0, {"who": "s"}),
		_r("divan.room", "the Divan", rect(-58, 171, -38, 191), YP, 12.0, {"who": "o"}),
		_r("divan.ante", "the officers' anteroom", rect(-36.6, 171, -26.6, 191), YP, 6.0, {"who": "o"}),
		_r("divan.lattice", "the Sultan's ear", rect(-58, 171, -54, 175), YP + 6.6, 3.0, {"who": "h", "in": "divan.room"}),
		_r("divan.library", "the Library", rect(-58, 192.6, -26.6, 214), YP, 10.0, {"who": "o"}),
		_r("cups.court", "the Court of Cups", rect(27, 171, 58, 194), YP, 20.0, {"who": "h", "open": true}),
		_r("cups.valets", "the valets' room", rect(27, 195.6, 41, 214), YP, 5.0, {"who": "s", "bed": 6}),
		_r("cups.given", "the room of what was given", rect(42.4, 195.6, 58, 214), YP, 5.0, {"who": "h"}),
		_r("upper.garden", "the Upper Garden", rect(-61, 217.6, 61, 229.6), YP, 30.0, {"who": "h", "open": true}),
		# the water tower
		_r("tower.gate", "the Gate of Going Out", rect(-4.5, 231, 4.5, 246.6), 1.2, 7.4, {"who": "h"}),
		_r("tower.steps", "the gate's stairs", rect(5.6, 231.6, 12.4, 244.4), 1.2, 9.0, {"who": "h"}),
		_r("tower.organ", "the Water Organ", rect(-9, 231.6, 9, 244.4), 11.2, 6.4, {"who": "w"}),
		_r("tower.basin", "the basin", rect(-9, 231.6, 9, 244.4), 20.4, 8.0, {"who": "w"}),
		# below
		_r("kitchen.great", "the great kitchen", rect(22, 111, 60, 135), YU, 6.2, {"who": "s"}),
		_r("kitchen.sweet", "the confectioner's", rect(22, 136.2, 38, 149), YU, 6.2, {"who": "s"}),
		_r("kitchen.wash", "the scullery", rect(39.2, 136.2, 60, 149), YU, 6.2, {"who": "s"}),
		_r("kitchen.larder", "the larders", rect(22, 150.2, 60, 162), YU, 6.2, {"who": "s"}),
		_r("under.long", "the long cellar passage", rect(-60, 163.2, 60, 168), YU, 5.0, {"who": "s"}),
		_r("under.winch", "the winch room", rect(-22, 171, -13.2, 183.8), YU, 6.0, {"who": "s"}),
		_r("under.hall", "the servants' hall", rect(27, 171, 60, 190), YU, 6.0, {"who": "s"}),
		_r("under.men", "the men's loft", rect(27, 191.4, 60, 214), YU, 6.0, {"who": "s", "bed": 40}),
		_r("under.linen", "the linen cellar", rect(-60, 171, -27, 190), YU, 6.0, {"who": "s"}),
		_r("under.women", "the women's loft", rect(-60, 191.4, -27, 214), YU, 6.0, {"who": "s", "bed": 40}),
		_r("under.lamps", "the lamp room", rect(-60, 138.2, -20.6, 162), YU, 5.0, {"who": "s"}),
		_r("way.steps", "the steps down", rect(-72, 163.4, -61.2, 167.8), YU - 3.0, 5.6, {"who": "s"}),
		_r("way.south", "the Under-Way's south arm", rect(-75.4, 110.4, -72, 167.8), YU - 3.0, 3.0, {"who": "s"}),
		_r("way.main", "the Under-Way", rect(-141, 106, 29, 109.4), YU - 3.0, 3.0, {"who": "s"}),
		_r("way.lift", "the Dome's back stair", PackedVector2Array([dm(-4, 23.4), dm(4, 23.4), dm(4, 30.4), dm(-4, 30.4)]), YU - 3.0, 7.0, {"who": "s"}),
		# the Dome
		_r("dome.hall", "the Hall of Feasts", drect(-20, -20, 20, 20), YD, 39.0, {"who": "g"}),
		_r("dome.door", "the door of eight orders", drect(21.2, -4.4, 29.4, 4.4), YD, 10.0, {"who": "g"}),
		_r("dome.rotunda", "the rotunda", ngon(24, 7.0, dm(37.5, 0), PI * 0.25), YD, 16.0, {"who": "g"}),
		_r("dome.lattice", "the lattice gallery", drect(-29.0, -12, -21.8, 12), YD, 6.0, {"who": "h"}),
		_r("dome.servery", "the Dome's servery", drect(-12, 21.8, 12, 30.4), YD, 5.0, {"who": "s"}),
		_r("ice.pits", "the Caves of Ice", drect(-16, -16, 16, 16), YI, 8.6, {"who": "g"}),
		_r("ice.neck", "the cold passage", drect(17.2, -1.6, 29.4, 1.6), YI, 3.2, {"who": "g"}),
		_r("ice.foot", "the foot of the black stair", ngon(24, 7.0, dm(37.5, 0), PI * 0.25), YI, 10.6, {"who": "g"}),
		# the household of the Dome
		_r("harem.golden", "the Golden Way", PackedVector2Array([dm(-30.2, -3), dm(-30.2, 1.6), Vector2(-160.4, 55.4), Vector2(-160.4, 50.6)]), 0.9, 5.0, {"who": "h"}),
		_r("harem.lodge", "the chamberlains' lodge", rect(-174.9, 47.4, -161.4, 58.6), 0.9, 5.0, {"who": "h", "bed": 4}),
		_r("harem.court", "the court of the consorts", rect(-192, 60, -172, 84), 0.9, 20.0, {"who": "h", "open": true}),
		_r("harem.school", "the damsels' school", rect(-170.6, 60, -161.4, 84), 0.9, 7.0, {"who": "h", "bed": 10}),
		_r("harem.valide", "the Valide's salon", rect(-192, 85.6, -172, 103), 0.9, 10.0, {"who": "h"}),
		_r("harem.night", "the Valide's night room", rect(-170.6, 85.6, -161.4, 103), 0.9, 6.0, {"who": "h", "bed": 2}),
		_r("harem.vision", "the theatre of the Vision", rect(-202, 85.6, -193.4, 103), 0.9, 10.0, {"who": "h"}),
		_r("harem.first", "the first consort's rooms", rect(-192, 47.4, -183.2, 58.6), 0.9, 5.0, {"who": "h", "bed": 1}),
		_r("harem.second", "the second consort's rooms", rect(-182, 47.4, -176.1, 58.6), 0.9, 5.0, {"who": "h", "bed": 1}),
		_r("harem.princes", "the princes' rooms", rect(-202, 60, -193.4, 84), 0.9, 5.0, {"who": "h", "bed": 3}),
		_r("harem.winter", "the winter garden", rect(-202, 26, -178, 46), 0.9, 11.0, {"who": "h"}),
		# under the court
		_r("sea.water", "the Sunless Sea", rect(-18, 20, 18, 80), YS, 4.6, {"who": "w", "deep": 5.5}),
		_r("sea.shaft", "the Keeper's stair", ngon(16, 2.6, Vector2(-63.5, 78.4)), YS, 5.0, {"who": "w"}),
		_r("sea.adit", "the adit", rect(-59.6, 76.9, -19, 79.9), YS, 3.0, {"who": "w"}),
		_r("sea.cave", "the caverns", PackedVector2Array([Vector2(19.2, 66), Vector2(36, 70), Vector2(52, 82), Vector2(68, 90), Vector2(84, 96), Vector2(84, 106), Vector2(68, 106), Vector2(50, 97), Vector2(34, 82), Vector2(19.2, 78)]), YS - 0.1, 4.0, {"who": "w"}),
		_r("sea.mouth", "the outfall", rect(-15, -15, -8, 18.8), YS - 2.0, 5.2, {"who": "w"}),
		# the west
		_r("envoys.hall", "the Envoys' hall", rect(-202, 138, -163, 152), 0.4, 8.0, {"who": "g"}),
		_r("envoys.porch", "the canal porch", rect(-161.8, 136, -157, 154), 0.4, 7.0, {"who": "g", "open": true}),
		_r("envoys.iron", "the room for the Republic", rect(-202, 124, -186, 136.6), 0.4, 5.0, {"who": "g", "bed": 2}),
		_r("envoys.school", "the room for Yuni", rect(-184.8, 124, -175.4, 136.6), 0.4, 5.0, {"who": "g", "bed": 2}),
		_r("envoys.monk", "the room for the Historians", rect(-171.2, 124, -163, 136.6), 0.4, 5.0, {"who": "g", "bed": 1}),
		_r("envoys.wet", "the room for the Lizardmen", rect(-202, 153.4, -186, 166), 0.4, 5.0, {"who": "g"}),
		_r("envoys.god", "the room for Dalab", rect(-184.8, 153.4, -174, 166), 0.4, 5.0, {"who": "g", "bed": 2}),
		_r("envoys.voth", "the room for Voth", rect(-172.8, 153.4, -163, 166), 0.4, 5.0, {"who": "g", "bed": 2}),
		_r("envoys.back", "the envoys' pantry", rect(-184.8, 111, -163, 122.8), 0.4, 5.0, {"who": "s", "bed": 4}),
		_r("envoys.pass", "the pantry passage", rect(-174.4, 124, -172.2, 136.6), 0.4, 3.0, {"who": "s"}),
		_r("temple.core", "the Turning", ngon(8, 8.0, Vector2(-112, 204)), 1.5, 19.0, {"who": "g"}),
		_r("temple.kora", "the kora", ngon(8, 13.0, Vector2(-112, 204)), 1.5, 5.0, {"who": "g", "hole": ngon(8, 9.4, Vector2(-112, 204))}),
		_r("temple.mill", "the wheel house", rect(-126, 222.4, -98, 234.4), 1.5, 14.0, {"who": "w", "open": true}),
		_r("temple.cells", "the monks' cells", rect(-148, 212, -132, 232), 1.5, 4.0, {"who": "o", "bed": 8}),
		_r("guard.barrack", "the Biwēr's barrack", rect(-199, 176, -186, 200), 1.4, 5.0, {"who": "o", "bed": 24}),
		_r("guard.arms", "the armoury", rect(-184.6, 176, -164, 190), 1.4, 7.4, {"who": "o"}),
		_r("guard.stable", "the glyptodonts", rect(-202, 206, -164, 224), 1.4, 8.0, {"who": "o"}),
		_r("guard.gate", "the hay gate", rect(-211, 192.6, -204, 201), 1.4, 5.0, {"who": "o"}),
		_r("guard.yard", "the drill yard", rect(-184.6, 191.4, -160, 204.6), 1.3, 20.0, {"who": "o", "open": true}),
		_r("guard.hay", "the hay lane", PackedVector2Array([Vector2(-203.4, 192.4), Vector2(-199.9, 192.4), Vector2(-199.9, 201), Vector2(-186, 201), Vector2(-186, 204.6), Vector2(-202.4, 204.6), Vector2(-203.4, 202)]), 1.4, 20.0, {"who": "o", "open": true}),
		# the east
		_r("mint.count", "the counting hall", rect(74, 34, 92, 58), -1.0, 8.0, {"who": "o"}),
		_r("mint.strong", "the strongroom", rect(94, 34, 104, 46), -1.0, 4.5, {"who": "o"}),
		_r("mint.press", "the court mint", rect(94, 47.6, 116, 58), -1.0, 6.0, {"who": "o"}),
		_r("mint.office", "the Treasurer's room", rect(74, 20, 92, 32.6), -1.0, 5.0, {"who": "o", "bed": 1}),
		_r("seals.hall", "the hall of seals", rect(102, 104, 120, 127), -0.3, 8.0, {"who": "o"}),
		_r("seals.maps", "the province tables", rect(121.4, 104, 132, 140), -0.3, 8.0, {"who": "o"}),
		_r("seals.wax", "wax and parchment", rect(102, 128.4, 120, 140), -0.3, 5.0, {"who": "o", "bed": 2}),
		_r("vizier.ante", "the anteroom", rect(100, 160, 112, 172), 1.0, 5.0, {"who": "o"}),
		_r("vizier.court", "the court of one tree", rect(113.4, 160, 127, 186), 1.0, 20.0, {"who": "o", "open": true}),
		_r("vizier.divan", "the small audience", rect(100, 173.4, 112, 189.6), 1.0, 6.0, {"who": "o"}),
		_r("vizier.study", "the study", rect(128.4, 174, 137, 186), 1.0, 5.0, {"who": "o"}),
		_r("vizier.ledgers", "the Ledger Hall", rect(101, 191, 137, 204), 1.0, 9.0, {"who": "o"}),
		_r("vizier.table", "one chair", rect(100, 205.4, 114, 216), 1.0, 4.0, {"who": "o"}),
		_r("vizier.bed", "the Vizier's bedroom", rect(115.4, 205.4, 125, 216), 1.0, 4.0, {"who": "o", "bed": 1}),
		_r("vizier.clerks", "the clerks' house", rect(126.4, 205.4, 137, 230), 1.0, 4.0, {"who": "o", "bed": 12}),
		_r("bath.rest", "the cooling room", rect(144, 99, 158, 111), 0.0, 6.0, {"who": "g"}),
		_r("bath.dress", "the undressing hall", rect(144, 112.4, 158, 128), 0.0, 13.0, {"who": "g"}),
		_r("bath.cold", "the cold pool", rect(159.4, 99, 170, 111), 0.0, 6.0, {"who": "g"}),
		_r("bath.warm", "the warm room", rect(159.4, 113.4, 169.4, 127), 0.0, 6.0, {"who": "g"}),
		_r("bath.hot", "the hot room", ngon(8, 8.0, Vector2(179, 120.2)), 0.0, 14.0, {"who": "g"}),
		_r("bath.pool", "the Sultan's pool", rect(171.4, 98, 188, 110.6), 0.0, 9.0, {"who": "h"}),
		_r("bath.fire", "the furnace", rect(188.6, 112.4, 202, 128), -1.6, 6.0, {"who": "s"}),
		_r("yard.granary", "the granary", rect(188, 150, 201.9, 178), 0.4, 7.0, {"who": "s"}),
		_r("yard.laundry", "the laundry", rect(144, 150, 162, 164), 0.4, 5.0, {"who": "s"}),
		_r("yard.families", "the married servants' houses", rect(144, 200, 162, 234), 0.4, 6.0, {"who": "s", "bed": 24}),
		_r("yard.gate", "the Gate of Loads", rect(170, 237, 178, 246), 0.75, 6.0, {"who": "s"}),
		_r("yard.yard", "the yard", rect(163.4, 146, 186.6, 236), 0.4, 20.0, {"who": "s", "open": true}),
		_r("yard.fuel", "the fuel court", rect(178, 129.6, 202, 145.2), 0.4, 20.0, {"who": "s", "open": true}),
		_r("yard.shells", "the Meadow of Shells", rect(145, 130.4, 177, 141.6), 0.4, 20.0, {"who": "s", "open": true}),
		# the grounds
		_r("night.garden", "the Night Garden", PackedVector2Array([Vector2(-155, 6), Vector2(-69.4, 6), Vector2(-69.4, 104.6), Vector2(-155, 104.6)]), -1.2, 30.0, {"who": "g", "open": true, "ground": true}),
		_r("night.kiosk", "the Mingled Measure", ngon(8, 3.4, dm(0, -73)), -0.2, 5.0, {"who": "g", "open": true, "in": "night.garden"}),
		_r("rills.garden", "the Garden of the Rills", rect(-155, 110.4, -64, 163), -0.4, 30.0, {"who": "g", "open": true, "ground": true}),
		_r("forest.wood", "the Old Forest", rect(-155, 169, -64, 234), 0.8, 30.0, {"who": "g", "open": true, "ground": true}),
		_r("chasm.floor", "the Chasm", PackedVector2Array([Vector2(66, 107), Vector2(84, 107), Vector2(86, 150), Vector2(85, 190), Vector2(88, 228), Vector2(66, 228)]), -8.3, 40.0, {"who": "g", "open": true, "ground": true}),
		_r("chasm.hill", "the green hill", rect(89, 100, 98, 232), 1.0, 30.0, {"who": "g", "open": true, "ground": true}),
		_r("bowl.rings", "the Bowl of Climates", ngon(24, BOWL_R, BOWL), -8.2, 30.0, {"who": "g", "open": true, "ground": true}),
		_r("street.count", "Counting Street", rect(69.6, 60.4, 138, 72), -1.2, 20.0, {"who": "o", "open": true}),
		_r("street.orchard", "the orchard and the kitchen garden", rect(89, 73, 206, 97), -0.9, 20.0, {"who": "s", "open": true, "ground": true}),
		_r("street.smoke", "Smoke Lane", rect(99, 143, 162, 149), 0.0, 20.0, {"who": "s", "open": true}),
		_r("street.baths", "the bath walk", rect(133.6, 98, 143, 142), -0.3, 20.0, {"who": "g", "open": true}),
	]


## what joins them: [a, b, x, z, wide, high, kind, whose, more].
## kind: arch, door, stair, spiral, ramp, hoist, gate, secret, bridge. whose: g guests, h household, s servants, w water's, o officials
## (a way may be used by those above it in the house; the audit walks each net by itself). more: at y; "later" for what is shut; "litter"; "sill": how far each room's own floor runs on
## through the wall, where the two lie at different heights; "own": its zone lays its floor and walls itself (cd_zone.gd _sills)
const LINKS := [
	["gate.terrace", "gate.passage", 0, -10.3, 5.0, 8.0, "gate", "g", {"litter": true}],
	["gate.passage", "court.yard", 0, 13.9, 5.0, 8.0, "arch", "g", {"litter": true}],
	["gate.passage", "gate.wheel_w", -7.2, -1, 3.0, 5.0, "arch", "g", {"deep": 6.6}],
	["gate.passage", "gate.wheel_e", 7.2, -1, 3.0, 5.0, "arch", "g", {"deep": 6.6}],
	["gate.passage", "gate.ward_w", -4.6, 9, 1.0, 2.2, "door", "o", {}],
	["gate.passage", "gate.ward_e", 4.6, 9, 1.0, 2.2, "door", "o", {}],
	["court.yard", "court.arc_w", -50.5, 60, 5.0, 7.0, "arch", "g", {"litter": true}],
	["court.yard", "court.arc_e", 50.5, 60, 5.0, 7.0, "arch", "g", {"litter": true}],
	["court.arc_w", "court.clerks", -58.5, 32, 1.4, 2.4, "door", "o", {}],
	["court.arc_w", "court.iwan_w", -58.5, 60, 5.0, 7.0, "arch", "g", {"litter": true}],
	["court.arc_w", "court.keeper", -58.5, 78, 1.1, 2.2, "door", "w", {}],
	["court.arc_e", "court.company", 58.5, 32, 1.4, 2.4, "door", "o", {}],
	["court.arc_e", "court.iwan_e", 58.5, 60, 5.0, 7.0, "arch", "g", {"litter": true}],
	["court.yard", "talar.loggia", -9, 90, 9.0, 9.0, "stair", "g", {"run": 12.0}],
	["court.yard", "talar.loggia", 9, 90, 9.0, 9.0, "stair", "g", {"run": 12.0}],
	["talar.west", "rills.garden", -114, 109.6, 3.0, 9.0, "ramp", "h", {"litter": true, "run": 52.0}],
	["court.lung", "court.yard", 14.2, 93.4, 1.0, 2.2, "door", "w", {}],
	["talar.loggia", "talar.west", -30, 102, 8.0, 6.0, "arch", "g", {"litter": true}],
	["talar.loggia", "talar.east", 30, 102, 8.0, 6.0, "arch", "g", {"litter": true}],
	["talar.loggia", "decree.hall", 0, 108.7, 4.4, 8.0, "door", "g", {"litter": true, "deep": 2.6}],
	["talar.west", "waiting.loggia", -60.4, 110, 2.6, 3.4, "arch", "g", {"litter": true}],
	["talar.west", "waiting.felt", -50, 110.2, 1.8, 2.8, "door", "g", {}],
	["talar.east", "feast.hall", 39, 110.2, 3.6, 5.0, "door", "g", {"litter": true}],
	["talar.east", "feast.balcony", 59.6, 110.2, 2.0, 3.0, "arch", "g", {}],
	["decree.hall", "decree.dock", 0, 155, 2.8, 3.6, "secret", "h", {"litter": true}],
	["decree.hall", "waiting.ledge", -18.3, 152.4, 1.2, 2.4, "door", "h", {"deep": 4.6}],
	["decree.hall", "feast.servery", 19, 152.4, 1.2, 2.4, "door", "s", {"deep": 6.0}],
	["decree.hall", "decree.gal_e", 14, 111, 1.2, 2.2, "spiral", "h", {}],
	["decree.dock", "decree.robing", -5.6, 159, 1.6, 2.4, "door", "h", {}],
	["decree.dock", "decree.closet", 5.6, 159, 0.9, 2.1, "secret", "h", {}],
	["decree.dock", "spine.mid", 0, 162.6, 2.8, 3.6, "door", "h", {"litter": true}],
	["decree.gongs", "spine.mid", 13.6, 162.6, 1.2, 2.4, "door", "s", {}],
	["waiting.ledge", "decree.gal_w", -18.3, 153.36, 1.2, 2.2, "door", "h", {"at_y": 13.5, "deep": 4.6}],
	["waiting.loggia", "waiting.felt", -58.3, 118, 2.4, 3.4, "arch", "g", {}],
	["waiting.loggia", "waiting.tile", -58.3, 134, 2.6, 3.8, "arch", "g", {}],
	["waiting.loggia", "waiting.glass", -58.3, 157.6, 2.4, 3.4, "arch", "g", {"litter": true}],
	["waiting.felt", "waiting.tile", -50.3, 126.6, 2.0, 3.0, "door", "g", {}],
	["waiting.tile", "waiting.cabinet", -51.7, 141.6, 2.0, 3.0, "door", "g", {}],
	["waiting.cabinet", "waiting.glass", -51.7, 152.6, 2.4, 3.0, "door", "g", {}],
	["waiting.glass", "spine.west", -51.7, 162.6, 2.4, 3.4, "door", "g", {"litter": true}],
	["waiting.back", "waiting.felt", -42.2, 118.5, 0.9, 2.1, "secret", "s", {}],
	["waiting.back", "waiting.tile", -42.2, 139.5, 0.9, 2.1, "secret", "s", {}],
	["waiting.back", "waiting.cabinet", -43.6, 147, 0.9, 2.1, "secret", "s", {"deep": 4.2}],
	["waiting.back", "waiting.glass", -43.6, 157.6, 0.9, 2.1, "secret", "s", {"deep": 4.2}],
	["waiting.back", "waiting.ushers", -38.2, 117, 1.0, 2.2, "door", "s", {}],
	["waiting.back", "waiting.stair", -38.2, 131, 1.2, 2.2, "door", "s", {}],
	["waiting.back", "waiting.silver", -38.2, 144, 1.2, 2.2, "door", "s", {}],
	["waiting.back", "waiting.ledge", -38.2, 156, 1.2, 2.2, "door", "s", {}],
	["waiting.back", "spine.west", -40.2, 162.6, 1.2, 2.4, "door", "s", {}],
	["waiting.ledge", "spine.west", -29, 162.6, 1.4, 2.4, "door", "h", {}],
	["waiting.stair", "under.lamps", -29, 137.6, 1.6, 2.4, "stair", "s", {"run": 12.0}],
	["feast.hall", "feast.balcony", 56.7, 122, 2.4, 4.0, "arch", "g", {}],
	["feast.hall", "feast.balcony", 56.7, 138, 2.4, 4.0, "arch", "g", {}],
	["feast.hall", "feast.gallery", 24, 116, 1.4, 2.4, "stair", "g", {"run": 11.0}],
	["feast.hall", "feast.servery", 30, 149.7, 1.6, 2.4, "door", "s", {}],
	["feast.hall", "feast.servery", 48, 149.7, 1.6, 2.4, "door", "s", {}],
	["feast.servery", "kitchen.larder", 39, 156, 1.8, 2.4, "stair", "s", {"run": 12.0}],
	["feast.servery", "kitchen.larder", 53, 156, 1.6, 1.6, "hoist", "s", {"goods": true}],
	["feast.servery", "spine.east", 39, 162.6, 2.4, 3.0, "door", "g", {"litter": true}],
	["feast.balcony", "spine.east", 59.6, 156, 2.4, 3.0, "arch", "g", {"litter": true, "deep": 14.4}],
	["spine.west", "spine.mid", -19.6, 165.6, 3.6, 5.3, "arch", "g", {"litter": true}],
	["spine.mid", "spine.east", 19.6, 165.6, 3.6, 5.3, "arch", "g", {"litter": true}],
	["spine.mid", "wheel.gold", 0, 169.6, 2.8, 4.0, "door", "g", {"litter": true, "deep": 3.0}],
	["spine.west", "divan.ante", -31.6, 169.6, 2.4, 3.2, "door", "o", {"litter": true, "deep": 3.0}],
	["spine.east", "cups.court", 42, 169.6, 2.8, 4.0, "arch", "h", {"litter": true, "deep": 3.0}],
	["spine.east", "chasm.hill", 61.65, 164.6, 2.6, 3.6, "bridge", "o", {"deep": 2.0, "run": 26.0, "sill": [1.3, 0.0]}],
	["wheel.gold", "wheel.hub", 0, 184.2, 3.6, 5.2, "arch", "g", {"litter": true}],
	["wheel.hub", "wheel.green", 8.8, 193, 3.6, 5.2, "arch", "g", {"litter": true}],
	["wheel.hub", "wheel.blue", 0, 201.8, 3.6, 5.2, "arch", "g", {"litter": true}],
	["wheel.hub", "wheel.white", -8.8, 193, 3.6, 5.2, "arch", "h", {"litter": true}],
	["wheel.hub", "wheel.saffron", 7.6, 185.4, 2.2, 4.0, "arch", "g", {"deep": 5.6}],
	["wheel.hub", "wheel.opal", 7.6, 200.6, 2.2, 4.0, "arch", "g", {"deep": 5.6}],
	["wheel.hub", "wheel.violet", -7.6, 200.6, 2.2, 4.0, "arch", "g", {"deep": 5.6}],
	["wheel.hub", "wheel.crimson", -7.6, 185.4, 2.2, 4.0, "arch", "h", {"deep": 5.6}],
	["wheel.gold", "wheel.saffron", 7.75, 177, 1.6, 2.6, "door", "g", {}],
	["wheel.gold", "wheel.crimson", -7.75, 177, 2.4, 3.0, "door", "h", {"litter": true}],
	["wheel.saffron", "sultan.stair", 18, 177, 3.0, 2.6, "stair", "h", {"run": 14.0}],
	["wheel.crimson", "sultan.hoist", -18, 177, 2.6, 3.0, "hoist", "h", {"litter": true}],
	["wheel.blue", "upper.garden", 0, 216.3, 2.8, 4.0, "door", "h", {"litter": true}],
	["wheel.green", "cups.court", 24.5, 192.6, 2.4, 3.4, "door", "h", {"litter": true, "deep": 5.2}],
	["sultan.stair", "sultan.ante", 12.6, 174.5, 2.4, 3.2, "door", "h", {}],
	["sultan.hoist", "sultan.ante", -12.6, 177.0, 2.4, 3.2, "door", "h", {"litter": true}],
	["sultan.ante", "sultan.ring", 0, 180.6, 2.8, 3.4, "arch", "h", {"litter": true}],
	["sultan.ring", "sultan.bed", 0, 205.5, 2.8, 3.4, "door", "h", {"litter": true}],
	["sultan.ring", "sultan.dice", 12.6, 193, 2.4, 3.2, "door", "h", {"litter": true}],
	["sultan.ring", "sultan.robes", -12.6, 193, 2.4, 3.2, "door", "h", {"litter": true}],
	["sultan.bed", "sultan.bath", -12.6, 210.5, 2.4, 3.0, "door", "h", {"litter": true}],
	["sultan.dice", "sultan.linen", 17.6, 201.6, 0.9, 2.1, "door", "s", {}],
	["sultan.linen", "sultan.plain", 16, 207.8, 0.9, 2.1, "secret", "h", {}],
	["sultan.bed", "sultan.plain", 12.6, 212, 0.9, 2.1, "secret", "h", {}],
	["divan.ante", "divan.room", -37.3, 181, 2.4, 3.4, "door", "o", {}],
	["divan.ante", "divan.library", -31.6, 191.8, 2.0, 3.0, "door", "o", {}],
	["spine.west", "divan.lattice", -56, 169.6, 0.9, 2.1, "secret", "h", {"deep": 3.4, "run": 10.0}],
	["cups.court", "cups.valets", 34, 194.8, 1.2, 2.4, "door", "s", {}],
	["cups.court", "cups.given", 50, 194.8, 1.6, 2.6, "door", "h", {}],
	["cups.valets", "under.hall", 30, 193, 1.4, 2.4, "stair", "s", {"run": 12.0, "deep": 5.0}],
	["upper.garden", "tower.steps", 9, 230.6, 2.6, 3.0, "stair", "h", {"run": 9.0}],
	["tower.steps", "tower.gate", 5.05, 238, 2.6, 3.0, "arch", "h", {}],
	["tower.steps", "tower.organ", 11.6, 238, 1.1, 2.2, "stair", "w", {"run": 16.0}],
	["tower.organ", "tower.basin", 7.9, 243.24, 0.9, 2.1, "spiral", "w", {}],
	["kitchen.great", "kitchen.sweet", 30, 135.6, 1.4, 2.4, "arch", "s", {}],
	["kitchen.great", "kitchen.wash", 50, 135.6, 1.8, 2.6, "arch", "s", {}],
	["kitchen.sweet", "kitchen.larder", 30, 149.6, 1.4, 2.4, "door", "s", {}],
	["kitchen.wash", "kitchen.larder", 50, 149.6, 1.4, 2.4, "door", "s", {}],
	["kitchen.larder", "under.long", 40, 162.6, 2.0, 2.8, "arch", "s", {}],
	["kitchen.wash", "street.smoke", 80, 146, 2.4, 2.6, "bridge", "s", {"deep": 40.0, "run": 38.0}],
	["under.long", "under.hall", 43, 169.6, 2.0, 2.8, "door", "s", {"deep": 3.0}],
	["under.long", "under.winch", -17.6, 169.6, 1.4, 2.4, "door", "s", {"deep": 3.0}],
	["under.winch", "sultan.hoist", -14.32, 182.7, 1.2, 2.2, "spiral", "s", {}],
	["sultan.hoist", "sultan.robes", -17.6, 184.4, 0.9, 2.1, "door", "s", {}],
	["under.hall", "under.men", 43, 190.7, 1.4, 2.4, "door", "s", {}],
	["under.long", "under.linen", -43, 169.6, 1.8, 2.6, "door", "s", {"deep": 3.0}],
	["under.linen", "under.women", -43, 190.7, 1.4, 2.4, "door", "s", {}],
	["under.long", "under.lamps", -40, 162.6, 1.8, 2.6, "arch", "s", {}],
	["under.long", "way.steps", -60.6, 165.6, 2.4, 2.6, "stair", "s", {"run": 8.0}],
	["way.steps", "way.south", -72, 165.6, 2.4, 2.6, "arch", "s", {}],
	["kitchen.great", "way.main", 26, 110.2, 2.4, 2.6, "stair", "s", {"run": 8.0}],
	["way.south", "way.main", -73.7, 109.9, 2.4, 2.6, "arch", "s", {}],
	["way.main", "way.lift", -141, 100, 2.0, 2.6, "arch", "s", {"deep": 14.0, "own": true}],
	["way.lift", "dome.servery", -145, 89, 2.0, 2.6, "stair", "s", {"run": 13.0}],
	["night.garden", "night.kiosk", -77.5, 21.5, 2.4, 3.0, "arch", "g", {}],
	["court.iwan_w", "night.garden", -69, 60, 5.0, 7.0, "arch", "g", {"litter": true, "own": true}],
	["night.garden", "dome.rotunda", -93.9, 90.9, 2.8, 4.0, "stair", "g", {"litter": true, "run": 12.0, "sill": [0.0, 1.22]}],
	["dome.rotunda", "dome.door", -104.8, 91.2, 3.6, 6.0, "arch", "g", {"litter": true}],
	["dome.door", "dome.hall", -111.4, 84.6, 7.0, 9.6, "arch", "g", {"litter": true}],
	["dome.hall", "dome.lattice", -140.8, 55.2, 2.6, 3.4, "door", "h", {"litter": true}],
	["dome.hall", "dome.servery", -146.3, 78.8, 1.6, 2.6, "door", "s", {}],
	["dome.hall", "night.garden", -111.5, 55.5, 9.0, 12.0, "stair", "g", {"run": 14.0, "sill": [1.8, 0.0]}],
	["dome.rotunda", "ice.foot", -99.5, 96.5, 1.6, 2.4, "spiral", "g", {}],
	["ice.foot", "ice.neck", -104.9, 91.1, 1.6, 2.6, "arch", "g", {}],
	["ice.neck", "ice.pits", -114.2, 81.8, 1.6, 2.6, "arch", "g", {}],
	["dome.lattice", "harem.golden", -146.9, 49.1, 2.4, 3.2, "ramp", "h", {"litter": true, "run": 14.6, "sill": [1.4, 0.0]}],
	["harem.golden", "harem.lodge", -160.9, 53, 2.4, 3.2, "door", "h", {"litter": true}],
	["harem.lodge", "harem.school", -166, 59.3, 1.4, 2.4, "door", "h", {}],
	["harem.lodge", "harem.court", -173.4, 59.3, 2.4, 3.2, "arch", "h", {"litter": true}],
	["harem.court", "harem.school", -171.3, 72, 2.0, 3.0, "arch", "h", {}],
	["harem.court", "harem.first", -187.5, 59.3, 1.4, 2.4, "door", "h", {}],
	["harem.court", "harem.second", -178.6, 59.3, 1.4, 2.4, "door", "h", {}],
	["harem.court", "harem.princes", -192.7, 72, 1.2, 2.4, "door", "h", {}],
	["harem.court", "harem.valide", -182, 84.8, 2.6, 4.0, "arch", "h", {"litter": true}],
	["harem.valide", "harem.night", -171.3, 90, 1.6, 2.6, "door", "h", {}],
	["harem.valide", "harem.vision", -192.7, 92.4, 1.6, 2.6, "door", "h", {}],
	["harem.princes", "harem.vision", -198, 84.8, 1.2, 2.4, "door", "h", {}],
	["harem.winter", "harem.first", -187.5, 46.7, 1.6, 2.6, "door", "h", {}],
	["harem.winter", "harem.second", -180, 46.7, 1.6, 2.6, "door", "h", {}],
	["harem.night", "night.garden", -158.2, 92, 1.2, 2.4, "door", "h", {"deep": 7.0, "run": 6.0, "sill": [1.45, 0.0]}],
	["court.keeper", "sea.shaft", -63.5, 78.4, 1.2, 2.2, "spiral", "w", {}],
	["sea.shaft", "sea.adit", -60.3, 78.4, 1.2, 2.2, "arch", "w", {}],
	["sea.adit", "sea.water", -18.5, 78.4, 1.6, 2.4, "arch", "w", {}],
	["sea.water", "sea.cave", 18.6, 72, 3.0, 3.6, "arch", "w", {}],
	["sea.cave", "chasm.floor", 76, 106.5, 6.0, 4.0, "arch", "g", {}],
	["sea.water", "sea.mouth", -11.5, 19.4, 3.0, 2.9, "stair", "w", {"run": 5.0}],
	["rills.garden", "waiting.loggia", -63, 136, 3.0, 4.0, "stair", "g", {"run": 12.0}],
	["rills.garden", "envoys.porch", -156, 145, 6.0, 6.0, "arch", "g", {}],
	["rills.garden", "night.garden", -72, 107.5, 3.0, 3.4, "arch", "g", {"deep": 6.4, "litter": true}],
	["rills.garden", "forest.wood", -80, 166, 3.0, 3.4, "arch", "g", {"deep": 6.4, "litter": true}],
	["envoys.porch", "envoys.hall", -162.4, 145, 3.0, 5.0, "arch", "g", {}],
	["envoys.hall", "envoys.school", -179, 137.3, 1.4, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.monk", -168, 137.3, 1.4, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.god", -179, 152.7, 1.4, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.voth", -168, 152.7, 1.4, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.iron", -194, 137.3, 1.4, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.wet", -194, 152.7, 1.6, 3.2, "door", "g", {}],
	["envoys.hall", "envoys.pass", -173.3, 137.3, 1.2, 2.2, "door", "s", {}],
	["envoys.pass", "envoys.back", -173.3, 123.4, 1.2, 2.2, "door", "s", {}],
	["envoys.back", "rills.garden", -159, 117, 1.4, 2.4, "door", "s", {"deep": 9.0, "sill": [1.0, 0.0]}],
	["forest.wood", "temple.kora", -112, 190.6, 2.8, 4.0, "arch", "g", {"litter": true}],
	["temple.kora", "temple.core", -112, 195.3, 2.4, 4.0, "arch", "g", {"litter": true}],
	["forest.wood", "temple.mill", -97.4, 228, 2.0, 3.0, "arch", "w", {"sill": [0.0, 1.1]}],      # (a ramp goes up to it)
	["forest.wood", "temple.cells", -131.4, 222, 1.2, 2.4, "door", "o", {}],
	["forest.wood", "guard.yard", -157.5, 198, 3.0, 4.0, "gate", "o", {"deep": 5.4}],
	["guard.yard", "guard.barrack", -185.3, 196, 1.6, 2.6, "door", "o", {}],
	["guard.yard", "guard.arms", -172.1, 190.7, 2.0, 3.0, "door", "o", {}],
	["guard.yard", "guard.stable", -172.1, 205.3, 4.0, 5.0, "arch", "o", {}],
	["guard.hay", "guard.gate", -203.7, 196.8, 3.2, 4.2, "gate", "o", {}],
	["guard.hay", "guard.stable", -193.9, 205.3, 3.2, 4.2, "gate", "o", {}],
	["guard.hay", "guard.yard", -185.3, 202.8, 1.6, 2.6, "door", "o", {}],
	["court.iwan_e", "street.count", 69, 64, 5.0, 7.0, "arch", "g", {"litter": true, "own": true}],
	["street.count", "mint.count", 83, 59.2, 2.4, 3.6, "door", "o", {}],
	["mint.count", "mint.office", 83, 33.3, 1.2, 2.4, "door", "o", {}],
	["mint.count", "mint.strong", 93, 40, 1.1, 2.2, "door", "o", {}],
	["mint.count", "mint.press", 93, 53, 1.4, 2.4, "door", "o", {}],
	["street.count", "street.orchard", 100, 72.5, 3.0, 3.0, "gate", "g", {"litter": true}],
	["street.count", "bowl.rings", 145, 63, 3.0, 9.0, "stair", "g", {"deep": 12.0, "run": 20.0}],
	["street.orchard", "chasm.hill", 93.5, 98.5, 3.0, 3.0, "ramp", "g", {"litter": true, "run": 18.0}],
	["street.orchard", "street.baths", 138, 97.5, 3.0, 3.0, "arch", "g", {"litter": true}],
	["street.orchard", "seals.hall", 111, 102.0, 2.0, 3.4, "door", "o", {"deep": 11.0}],
	["seals.hall", "seals.maps", 120.7, 116, 2.0, 3.0, "door", "o", {}],
	["seals.hall", "seals.wax", 111, 127.7, 1.2, 2.4, "door", "o", {}],
	["street.baths", "bath.dress", 143.5, 120, 2.6, 3.4, "door", "g", {"litter": true, "deep": 2.0}],
	["street.baths", "street.smoke", 138, 142.5, 3.0, 3.0, "gate", "s", {}],
	["bath.dress", "bath.rest", 151, 111.7, 1.8, 2.8, "arch", "g", {}],
	["bath.dress", "bath.warm", 158.7, 120, 2.4, 2.8, "door", "g", {"litter": true}],
	["bath.rest", "bath.cold", 158.7, 105, 1.8, 2.8, "arch", "g", {}],
	["bath.warm", "bath.hot", 170.2, 120.2, 2.4, 2.8, "arch", "g", {"litter": true}],
	["bath.warm", "bath.cold", 164.7, 112.2, 1.6, 2.6, "door", "g", {}],
	["bath.hot", "bath.pool", 179, 111.4, 2.4, 2.8, "door", "h", {"litter": true}],
	["bath.cold", "bath.pool", 170.7, 105, 1.4, 2.4, "door", "h", {}],
	["bath.fire", "yard.fuel", 191, 128.8, 1.8, 2.6, "stair", "s", {"deep": 1.6, "run": 6.0}],
	["yard.fuel", "yard.yard", 182.4, 145.6, 3.0, 3.4, "gate", "s", {}],
	["yard.fuel", "yard.shells", 177.5, 136, 2.0, 2.6, "gate", "s", {}],
	["street.smoke", "yard.yard", 162.7, 146.6, 3.0, 4.0, "gate", "s", {}],
	["street.smoke", "chasm.hill", 98.5, 146, 3.0, 3.0, "arch", "s", {"at_y": 0.0}],      # (the hill's walk dips to it)
	["yard.yard", "yard.granary", 187.3, 164, 2.4, 3.4, "door", "s", {}],
	["yard.yard", "yard.laundry", 162.7, 157, 1.8, 2.8, "door", "s", {}],
	["yard.yard", "yard.families", 162.7, 217, 1.4, 2.4, "door", "s", {}],
	["yard.yard", "yard.gate", 174, 236.5, 4.0, 4.6, "gate", "s", {}],
	["chasm.hill", "vizier.ante", 99, 166, 1.6, 2.8, "door", "o", {}],
	["chasm.hill", "chasm.floor", 88, 214, 1.4, 9.0, "stair", "g", {"run": 40.0, "deep": 6.0}],
	["vizier.ante", "vizier.court", 112.7, 166, 1.6, 2.8, "arch", "o", {}],
	["vizier.ante", "vizier.divan", 106, 172.7, 1.4, 2.4, "door", "o", {}],
	["vizier.court", "vizier.study", 127.7, 180, 1.0, 2.2, "door", "o", {}],
	["vizier.court", "vizier.ledgers", 120, 188.5, 2.0, 3.0, "door", "o", {"deep": 5.0}],
	["vizier.divan", "vizier.ledgers", 106, 190.3, 1.4, 2.4, "door", "o", {}],
	["vizier.ledgers", "vizier.table", 107, 204.7, 1.2, 2.4, "door", "o", {}],
	["vizier.ledgers", "vizier.clerks", 131, 204.7, 1.2, 2.4, "door", "o", {}],
	["vizier.table", "vizier.bed", 114.7, 210, 1.0, 2.2, "door", "o", {}],
]


# ------------------------------------------------------------------ the audit
static func area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return absf(s) * 0.5


static func gap(p: Vector2, poly: PackedVector2Array) -> float:
	if Geometry2D.is_point_in_polygon(p, poly):
		return 0.0
	var best := INF
	for i in poly.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
	return best


static func overlap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var s := 0.0
	for q: PackedVector2Array in Geometry2D.intersect_polygons(a, b):
		s += area(q)
	return s


static func by_id(rs: Array) -> Dictionary:
	var out := {}
	for r: Dictionary in rs:
		out[r["id"]] = r
	return out


## the rooms one can walk to from `from`, by links whose `whose` is in `nets` (and, if asked, that a litter can pass)
static func flood(from: String, ls: Array, nets: String, litter := false) -> Dictionary:
	var go := {}
	for l: Array in ls:
		var o: Dictionary = l[8]
		if not nets.contains(l[7]) or bool(o.get("later", false)) or bool(o.get("goods", false)) or (litter and not bool(o.get("litter", false))):
			continue
		(go.get_or_add(l[0], []) as Array).append(l[1])
		(go.get_or_add(l[1], []) as Array).append(l[0])
	var seen := {from: true}
	var q: Array = [from]
	while not q.is_empty():
		for n: String in (go.get(q.pop_back(), []) as Array):
			if not seen.has(n):
				seen[n] = true
				q.append(n)
	return seen


## metres walked from room to room by the links' own places (a straight line across every room)
static func walk(from: String, to: String, ls: Array, nets: String) -> float:
	var at := {}
	var byroom := {}
	for i in ls.size():
		var l: Array = ls[i]
		if not nets.contains(l[7]) or bool((l[8] as Dictionary).get("goods", false)):
			continue
		at[i] = Vector2(l[2], l[3])
		(byroom.get_or_add(l[0], []) as Array).append(i)
		(byroom.get_or_add(l[1], []) as Array).append(i)
	var dist := {}
	var open := {}
	for i: int in byroom.get(from, []):
		open[i] = 0.0
	while not open.is_empty():
		var bi := -1
		var bd := INF
		for i: int in open:
			if open[i] < bd:
				bd = open[i]
				bi = i
		open.erase(bi)
		dist[bi] = bd
		if ls[bi][0] == to or ls[bi][1] == to:
			return bd
		for r: String in [ls[bi][0], ls[bi][1]]:
			for j: int in byroom.get(r, []):
				if not dist.has(j):
					var nd: float = bd + (at[bi] as Vector2).distance_to(at[j]) + float((ls[j][8] as Dictionary).get("run", 0.0)) * 0.3
					if nd < open.get(j, INF):
						open[j] = nd
	return INF


const WINDERS := Vector2(-14.32, -10.30)      # the winders' stair, from the winch room up through the Room of Robes to the litter hoist: its newel (the wheel's axes), how wide it is
const WINDERS_R := 1.02
const WALLS_OUT := ["gate.terrace", "sea.mouth", "yard.gate", "tower.gate", "gate.passage", "gate.wheel_w", "gate.wheel_e", "tower.steps", "tower.organ", "tower.basin", "guard.gate"]
const LITTER_TO := ["decree.hall", "feast.hall", "dome.hall", "harem.court", "temple.core", "bath.pool", "court.yard", "waiting.glass", "upper.garden", "cups.court", "divan.ante", "gate.terrace"]
const SERVED := ["waiting.felt", "waiting.tile", "waiting.cabinet", "waiting.glass", "feast.hall", "dome.hall", "decree.hall", "envoys.hall", "cups.court"]


static func audit(rs := rooms(), ls := LINKS, zs := ZONES) -> Dictionary:
	var faults: Array = []
	var byid := by_id(rs)
	if byid.size() != rs.size():
		faults.append("two rooms have one name")
	for r: Dictionary in rs:
		if not zs.has(r["zone"]):
			faults.append("%s: no such zone" % r["id"])
		if float(r["h"]) < 2.2:
			faults.append("%s: %.1f m high" % [r["id"], r["h"]])
		if not WALLS_OUT.has(r["id"]):
			for p: Vector2 in r["poly"]:
				if absf(p.x) > WALL_X - 2.0 or p.y < 2.0 or p.y > WALL_Z - 2.0:
					faults.append("%s: %.0f, %.0f is in or over the wall" % [r["id"], p.x, p.y])
					break
	# no two rooms in one place
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			var a: Dictionary = rs[i]
			var b: Dictionary = rs[j]
			if a.get("in", "") == b["id"] or b.get("in", "") == a["id"] or (a.has("in") and a.get("in") == b.get("in", "")):
				continue
			if bool(a.get("ground", false)) != bool(b.get("ground", false)):      # (a garden runs round what stands in it; but not over a hole)
				continue
			var ay0: float = float(a["y"]) - float(a.get("deep", 0.0))
			var by0: float = float(b["y"]) - float(b.get("deep", 0.0))
			if minf(float(a["y"]) + float(a["h"]), float(b["y"]) + float(b["h"])) - maxf(ay0, by0) < 0.05:
				continue
			var s := overlap(a["poly"], b["poly"])
			for h: Array in [[a, b], [b, a]]:
				if (h[0] as Dictionary).has("hole"):
					s -= overlap(h[0]["hole"], h[1]["poly"])
			if s > 0.4:
				faults.append("%s and %s share %.1f m2" % [a["id"], b["id"], s])
	# a way lies in the wall between its two rooms, is wide and high enough, and gets up as far as it must
	for l: Array in ls:
		var nm := "%s to %s" % [l[0], l[1]]
		if not byid.has(l[0]) or not byid.has(l[1]):
			faults.append(nm + ": names no room")
			continue
		var o: Dictionary = l[8]
		var p := Vector2(l[2], l[3])
		var reach: float = float(o.get("deep", 2.0)) * 0.5 + 1.0
		if not ["stair", "ramp", "spiral", "hoist"].has(l[6]):
			for id: String in [l[0], l[1]]:
				var d := gap(p, byid[id]["poly"])
				if d > reach + (float(o.get("run", 0.0)) if l[6] == "bridge" and id == l[1] else 0.0):      # (a bridge's mark is its head: its foot lies as far off as it is long)
					faults.append("%s: %.1f m from %s" % [nm, d, id])
		if (float(l[4]) < 0.9 or float(l[5]) < 2.1) and not bool(o.get("goods", false)):
			faults.append("%s: %.1f by %.1f" % [nm, l[4], l[5]])
		var dy := absf(float(byid[l[0]]["y"]) - float(byid[l[1]]["y"]))
		if o.has("at_y"):
			dy = absf(float(o["at_y"]) - float(byid[l[1]]["y"]))
		if ["door", "arch", "gate", "secret"].has(l[6]) and not o.has("run") and dy > 1.3:
			faults.append("%s: %.1f m between the floors, and no stair" % [nm, dy])
		if ["stair", "bridge"].has(l[6]) and dy > 0.3 and float(o.get("run", 0.0)) < dy * 1.4:
			faults.append("%s: a stair of %.1f m in %.1f" % [nm, dy, o.get("run", 0.0)])
		if bool(o.get("litter", false)):
			if float(l[4]) < 2.4:
				faults.append("%s: %.1f m, too narrow for the litter" % [nm, l[4]])
			if dy > 0.35 and l[6] != "hoist" and l[6] != "stair" and float(o.get("run", 0.0)) < dy * 9.0 and dy > 1.3:
				faults.append("%s: %.1f m, and the litter has no ramp" % [nm, dy])
	# the nets
	var g := flood("gate.terrace", ls, "g")
	var h := flood("wheel.hub", ls, "gh")
	var s := flood("kitchen.great", ls, "s")
	var w := flood("court.keeper", ls, "gwh")
	var of := flood("gate.terrace", ls, "go")
	var lit := flood("sultan.bed", ls, "ghso", true)
	for r: Dictionary in rs:
		var id: String = r["id"]
		match str(r["who"]):
			"g":
				if not g.has(id):
					faults.append("%s: no guest can come there" % id)
			"h":
				if not h.has(id):
					faults.append("%s: the household cannot come there" % id)
			"s":
				if not s.has(id) and not flood("kitchen.great", ls, "shg").has(id):
					faults.append("%s: no servant can come there" % id)
			"w":
				if not w.has(id):
					faults.append("%s: the water's people cannot come there" % id)
			"o":
				if not of.has(id):
					faults.append("%s: no clerk can come there" % id)
	for id: String in LITTER_TO:
		if not lit.has(id):
			faults.append("%s: the Sultan cannot be carried there" % id)
	for id: String in SERVED:
		if not ls.any(func(l: Array) -> bool: return l[7] == "s" and (l[0] == id or l[1] == id)) and not s.has(id):
			faults.append("%s: nobody can bring anything in but by the guests' door" % id)
	# two zones on one render layer: their lamps must not reach each other
	for a: String in zs:
		for b: String in zs:
			if a >= b or int(zs[a]["bit"]) == 0 or zs[a]["bit"] != zs[b]["bit"]:
				continue
			var near := INF
			for ra: Dictionary in rs:
				for rb: Dictionary in rs:
					if ra["zone"] == a and rb["zone"] == b:
						for p: Vector2 in ra["poly"]:
							near = minf(near, gap(p, rb["poly"]))
			if near < 40.0:
				faults.append("%s and %s share a layer, %.0f m apart" % [a, b, near])
	var beds := 0
	for r: Dictionary in rs:
		beds += int(r.get("bed", 0))
	return {"rooms": rs.size(), "links": ls.size(), "beds": beds, "faults": faults,
		"kitchen_feast": walk("kitchen.great", "feast.hall", ls, "s"), "kitchen_dome": walk("kitchen.great", "dome.hall", ls, "s"),
		"gate_throne": walk("gate.terrace", "decree.hall", ls, "g"), "gate_still": walk("gate.terrace", "wheel.hub", ls, "g"),
		"gate_dome": walk("gate.terrace", "dome.hall", ls, "g")}


static func dump() -> Dictionary:
	var rs: Array = []
	for r: Dictionary in rooms():
		var o := r.duplicate()
		for q: String in ["poly", "hole"]:
			if o.has(q):
				o[q] = Array(o[q]).map(func(p: Vector2) -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		o["area"] = snappedf(area(r["poly"]) - (area(r["hole"]) if r.has("hole") else 0.0), 0.1)
		rs.append(o)
	return {"rooms": rs, "links": LINKS, "zones": ZONES, "dome": [DOME.x, DOME.y], "fountain": [FOUNTAIN.x, FOUNTAIN.y], "bowl": [BOWL.x, BOWL.y, BOWL_R]}
