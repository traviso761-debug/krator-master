extends SceneTree
## No megalith may have a disconnected piece (krator/kmegalith_check.gd): every kind over SEEDS design seeds, each state,
## formation and scale, on flat and sloped ground, and the Eye-Stones.
## Also the surface rule: gold, the glyph stone and the spiral relief are never on one megalith together.
##   godot --headless --path godot --script res://tests/megalith_connected_test.gd

const KMega := preload("res://krator/kmegalith.gd")
const KMegaCheck := preload("res://krator/kmegalith_check.gd")
const SEEDS := 60

var failed := 0


func _initialize() -> void:
	var total := 0
	for sil: String in KMega.SILHOUETTES:
		var bad := 0
		var first := ""
		for s in range(1, SEEDS + 1):
			var loose: Array = KMegaCheck.floating({"sil": sil, "design_seed": s, "glow": "cyan"})
			if not loose.is_empty():
				bad += 1
				if first == "":
					first = "seed %d: %d loose, e.g. %s %.2f m up" % [s, loose.size(), loose[0]["key"], loose[0]["gap"]]
		total += bad
		print("%-18s intact %2d/%d with loose pieces  %s" % [sil, bad, SEEDS, first])
	_check("intact, all kinds", total, KMega.SILHOUETTES.size() * SEEDS)

	var slope := func(x: float, z: float) -> float: return 0.28 * x + 0.10 * z
	var other := 0
	var tried := 0
	var by_state := {}
	for sil: String in KMega.SILHOUETTES:
		for s: int in [1, 2, 3, 8, 11, 204, 3779]:
			for state: String in ["intact", "semi", "ruined", "buried"]:
				for variant: Array in [["solo", 1.0, false], ["twins", 0.35, false], ["triplets", 2.2, true], ["circle", 1.0, true]]:
					var rec := {"sil": sil, "design_seed": s, "state": state, "formation": variant[0], "scale": variant[1]}
					var loose: Array = KMegaCheck.floating(rec, slope if variant[2] else Callable())
					tried += 1
					if not loose.is_empty():
						other += 1
						by_state[state] = int(by_state.get(state, 0)) + 1
	print("states and formations, loose by state: ", by_state)
	_check("states, formations, scales, slope", other, tried)

	var eyes := 0
	for s in range(1, SEEDS + 1):
		for sc: float in [0.5, 1.0, 2.5]:
			if not KMegaCheck.eye_stone_floating({"design_seed": s, "scale": sc, "glow": "amber"}).is_empty():
				eyes += 1
	_check("eye-stones", eyes, SEEDS * 3)

	var mixed := 0
	var drawn := 0
	var seen := {"gold": 0, "glyph": 0, "relief": 0}
	for sil: String in KMega.SILHOUETTES:
		for s in range(1, SEEDS + 1):
			for state: String in ["intact", "ruined"]:
				var keys: Dictionary = KMegaCheck.keys({"sil": sil, "design_seed": s, "state": state})
				var here := {"gold": keys.has("mega_gold"), "glyph": keys.has("mega_carved"),
					"relief": keys.keys().any(func(k: String) -> bool: return k.begins_with("mega_relief_"))}
				var n := 0
				for what: String in here:
					if here[what]:
						n += 1
						seen[what] += 1
				drawn += 1
				if n > 1:
					mixed += 1
	var vacuous := int(seen["gold"]) == 0 or int(seen["glyph"]) == 0 or int(seen["relief"]) == 0
	if mixed > 0 or vacuous:
		failed += 1
	print("%s surfaces apart: %d of %d mix gold, glyph stone or relief (stones with each: %s)" % [
		"FAIL" if mixed > 0 or vacuous else "ok  ", mixed, drawn, seen])
	quit(1 if failed > 0 else 0)


func _check(name: String, bad: int, of: int) -> void:
	if bad > 0:
		failed += 1
	print("%s %s: %d of %d have disconnected pieces" % ["FAIL" if bad > 0 else "ok  ", name, bad, of])
