extends RefCounted
## The ways on foot between Battered Port's streets and its doors and standing places, looked up ahead: round the kilns, the walls and
## the basins, through the gates and up the steps that are drawn. godot/tools/bake_battered_port_legs.gd finds them on the town as it is
## built (KTownFooting.way, a tenth of a second each) and writes FILE; run it again when the laid town, a piece of the kit or the ground
## has changed (tests/battered_port_ways_test.gd tells).
##   doors   place id -> the way from its doorstep to a street, [Vector2, ...]: the last is a node of the sim's ways. Every place has
##           one: people live on the farms, the quays and the landings too, and come out of a door there in the morning
##   spots   place id -> the same for each of its standing places out of doors. The first of each is the standing place itself: where
##           the lot has it, or the nearest good one that can be walked to; and after those of the lot as many more round them as it
##           takes for everybody who comes there at once (nine hundred meet at the market hall at seven in the morning)
## A file made for another laid town is not used: `stale` says so, and the sim's people walk straight to the nearest node.

const FILE := "res://data/battered-port/battered-port-legs.json"
static var off := false          # (the bake finds the ways from the standing places as the lots have them)

var doors := {}
var spots := {}
var stale := false


func _init(laid_file: String) -> void:
	if off:
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
	stale = not (d is Dictionary) or str(d.get("laid", "")) != FileAccess.get_md5(laid_file)
	if stale:
		push_warning("bp_legs: %s was not made for this %s: run tools/bake_battered_port_legs.gd" % [FILE, laid_file.get_file()])
		return
	for id: String in d["doors"]:
		doors[id] = line(d["doors"][id])
	for id: String in d["spots"]:
		spots[id] = (d["spots"][id] as Array).map(line)


## a way as it is written down, x and z by turns, read
static func line(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, a.size(), 2):
		out.append(Vector2(a[i], a[i + 1]))
	return out
