extends RefCounted
## The sleeping lofts of Skywatch's walkable halls: one layout that both the builder (`sw_citadel_builder.gd`, which
## draws the loft, its stair and its bunks) and the sim (`sw_sim_layer.gd`, which adds a bed spot for each deck of each
## bunk) read, so a drawn bed and a sleeper's place can never disagree.
##
## The owner's ruling (2026-12-10): every resident sleeps in a drawn bed; add beds, and homes if needed. The halls are
## tall (the residences 9 m, with their upper gallery windows already drawn; the lodges 7.2 m; the ateliers 6.6 m), so
## each takes a timber loft across its back half on a beam and columns, reached by a stair along its right-hand wall,
## carrying two-tier charpoy bunks. Everything here is in the hall's own frame: +Z toward its portal, y from its origin.

## the halls, their origin and yaw in the world (as the builder places them) and the kind of loft each takes
const HALLS: Dictionary = {
	"sw_scholars_residence": {"o": Vector3(-40.5, 28.0, 8.0), "yaw": PI * 0.5, "k": "residence"},
	"sw_visitor_residence": {"o": Vector3(40.5, 28.0, 8.0), "yaw": -PI * 0.5, "k": "residence"},
	"sw_hillside_porter_lodge": {"o": Vector3(-20.5, 11.52, 68.4), "yaw": 0.0, "k": "lodge"},
	"sw_east_scribe_terrace": {"o": Vector3(20.5, 11.52, 68.4), "yaw": 0.0, "k": "lodge"},
	"sw_hillside_artisan_ateliers": {"o": Vector3(-20.0, 19.12, 56.5), "yaw": 0.0, "k": "atelier"},
	"sw_historian_telegraph_atelier": {"o": Vector3(20.0, 19.12, 56.5), "yaw": 0.0, "k": "atelier"},
}

## the lofts by kind. in_x: half the inner width; back_z, front_z: the inner back wall and the loft's front edge;
## top: the deck's top; floor: the hall floor's top; stair: "front" (a flight in front of the loft, against the right
## wall, landing on its front edge) or "well" (a flight under the deck rising through a well in it, where the room in
## front is too short for the flight); rows: the bunk rows ("back": heads to the back wall; "front": heads to the rail)
const LOFTS: Dictionary = {
	"residence": {"in_x": 8.35, "back_z": -5.35, "front_z": 1.65, "top": 5.20, "floor": 0.18, "ceil": 8.85,
		"stair": "well", "stair_x0": 7.45, "stair_foot_z": 5.0, "stair_top_z": -2.5, "rows": ["back", "front"]},
	"lodge": {"in_x": 8.0, "back_z": -5.0, "front_z": -0.9, "top": 3.40, "floor": 0.14, "ceil": 7.0,
		"stair": "front", "stair_x0": 7.05, "stair_foot_z": 4.0, "stair_top_z": -0.9, "rows": ["back"]},
	"atelier": {"in_x": 7.8, "back_z": -4.9, "front_z": -0.9, "top": 3.20, "floor": 0.14, "ceil": 6.45,
		"stair": "front", "stair_x0": 7.0, "stair_foot_z": 3.5, "stair_top_z": -0.9, "rows": ["back"]},
}

const DECK_T := 0.20            # the deck's thickness (its underside is top - DECK_T)
const NOTCH_X := 0.85           # half the gap left round the hearth's chimney breast at the back wall
const BUNK_L := 2.0             # a bunk's length and width
const BUNK_W := 0.90
const BUNK_PITCH := 1.15        # bunk centres along a row
const BUNK_X0 := 1.6            # the first bunk centre either side of the middle
const LOW_SPOT := 0.50          # a sleeper's height above the deck on the lower bunk and the upper
const HIGH_SPOT := 1.58
const HEAD_SHIFT := 0.15
# the ladder at a bunk's foot, in the bunk's own frame (its head at -z, y from the deck): a stile and the foot post (x0, x1),
# and the rungs between them; the last rung is what one holds on to over the upper bed's frame
const LADDER := {"x0": -0.12, "x1": 0.415, "z": 0.965, "rungs": [0.62, 0.92, 1.22], "last": 1.70, "thick": 0.04}


## how many treads its stair has
static func treads(kind: String) -> int:
	var L: Dictionary = LOFTS[kind]
	return roundi((float(L["top"]) - float(L["floor"])) / 0.18)


## the bunks of a loft: [x, z, yaw] in the hall's frame (yaw 0: head toward -Z)
static func bunks(kind: String) -> Array:
	var L: Dictionary = LOFTS[kind]
	var out: Array = []
	for row: String in (L["rows"] as Array):
		var z: float = float(L["back_z"]) + 0.05 + BUNK_L * 0.5 if row == "back" else float(L["front_z"]) - 0.15 - BUNK_L * 0.5
		var yaw: float = 0.0 if row == "back" else PI
		for side: float in [-1.0, 1.0]:
			var x: float = BUNK_X0
			while x + BUNK_W * 0.5 <= float(L["in_x"]) - 0.45:
				var bx: float = x * side
				# the right-hand end is the stair's: its landing (a front stair) or its well (a well stair) and the way off it
				if side > 0.0 and bx + BUNK_W * 0.5 > float(L["stair_x0"]) - 0.05:
					x += BUNK_PITCH
					continue
				out.append([bx, z, yaw])
				x += BUNK_PITCH
	return out


## the bed spots a hall's loft adds, in the world: [Vector3, yaw], the lower deck then the upper of each bunk
## the beds the jimjam kit draws inside two of its pieces, found by `tests/skywatch_serai_floor_probe.gd` (rays down
## on a 0.1 m grid; a bed is a 1.8-1.9 x 1.0-1.2 m patch standing 0.65-0.70 m over its floor): `[x, mattress top, z,
## yaw]` in the piece's own frame, where yaw 0 lays the sleeper's head toward -z. The ground floor's first, then the
## upper storey's. The caravanserai's cells hold one each (one cell a side is a stair); the tavern's gallery three
const KIT_PIECES := {
	"sw_caravanserai": {"o": Vector3(53.0, 2.8, 234.0), "yaw": -PI * 0.5},
	"sw_chai_tavern": {"o": Vector3(-26.5, 2.8, 215.0), "yaw": PI * 0.5},
}
const KIT_BEDS := {
	"sw_caravanserai": [
		# the west cells, ground floor (heads to the outer wall, -x)
		[-23.55, 0.68, -7.55, PI * 0.5], [-23.55, 0.68, -3.75, PI * 0.5], [-23.55, 0.68, 0.05, PI * 0.5], [-23.55, 0.68, 3.75, PI * 0.5],
		[-23.55, 0.68, 11.35, PI * 0.5], [-23.55, 0.68, 15.15, PI * 0.5], [-23.55, 0.68, 18.95, PI * 0.5], [-23.55, 0.68, 22.65, PI * 0.5],
		# the east cells, ground floor (heads to +x)
		[23.60, 0.68, -9.75, -PI * 0.5], [23.60, 0.68, -5.95, -PI * 0.5], [23.60, 0.68, -2.15, -PI * 0.5], [23.60, 0.68, 9.15, -PI * 0.5],
		[23.60, 0.68, 12.95, -PI * 0.5],
		# the back range's and the front range's rooms, ground floor
		[-4.85, 0.68, -17.10, 0.0], [6.45, 0.68, -17.10, 0.0], [14.05, 0.68, -17.10, 0.0],
		[-6.45, 0.68, 30.05, PI], [4.85, 0.68, 30.05, PI], [16.25, 0.68, 30.05, PI],
		# the upper storey: west cells, back range, east cells
		[-23.55, 5.63, -7.55, PI * 0.5], [-23.55, 5.63, -3.75, PI * 0.5], [-23.55, 5.63, 0.05, PI * 0.5], [-23.55, 5.63, 3.75, PI * 0.5],
		[-23.55, 5.63, 7.55, PI * 0.5], [-23.55, 5.63, 11.35, PI * 0.5], [-23.55, 5.63, 15.15, PI * 0.5], [-23.55, 5.63, 18.95, PI * 0.5],
		[-23.55, 5.63, 22.65, PI * 0.5],
		[-8.65, 5.63, -17.10, 0.0], [-4.85, 5.63, -17.10, 0.0], [-1.05, 5.63, -17.10, 0.0], [6.45, 5.63, -17.10, 0.0],
		[10.25, 5.63, -17.10, 0.0], [14.05, 5.63, -17.10, 0.0],
		[23.60, 5.63, -9.75, -PI * 0.5], [23.60, 5.63, -5.95, -PI * 0.5], [23.60, 5.63, -2.15, -PI * 0.5], [23.60, 5.63, 5.35, -PI * 0.5],
		[23.60, 5.63, 9.15, -PI * 0.5], [23.60, 5.63, 12.95, -PI * 0.5],
	],
	"sw_chai_tavern": [
		[-5.05, 4.65, -3.10, 0.0], [-5.05, 4.65, 2.30, 0.0], [5.15, 4.65, -4.65, 0.0],
	],
}


static func bed_spots(hall_id: String) -> Array:
	if KIT_BEDS.has(hall_id):
		var P: Dictionary = KIT_PIECES[hall_id]
		var kb := Basis(Vector3.UP, float(P["yaw"]))
		var kout: Array = []
		for kbd: Array in KIT_BEDS[hall_id]:
			kout.append([(P["o"] as Vector3) + kb * Vector3(float(kbd[0]), float(kbd[1]), float(kbd[2])), float(P["yaw"]) + float(kbd[3])])
		return kout
	if not HALLS.has(hall_id):
		return []
	var H: Dictionary = HALLS[hall_id]
	var L: Dictionary = LOFTS[str(H["k"])]
	var o: Vector3 = H["o"]
	var yaw: float = float(H["yaw"])
	var basis := Basis(Vector3.UP, yaw)
	var out: Array = []
	for b: Array in bunks(str(H["k"])):
		# the sleep pose stands on the hips, so the spot sits HEAD_SHIFT toward the bolster (the bunk's own -z) from
		# its middle: head on the bolster, feet short of the ladder
		var to_head: Vector3 = Basis(Vector3.UP, float(b[2])) * Vector3(0.0, 0.0, -HEAD_SHIFT)
		for h: float in [LOW_SPOT, HIGH_SPOT]:
			var local := Vector3(float(b[0]), float(L["top"]) + h, float(b[1])) + to_head
			out.append([o + basis * local, yaw + float(b[2])])
	return out
