extends "res://oidong/ov_flora.gd"
## The Vale & Lake of Erehwon's plants (godot/erehwon_vale.gd): the Xanadu kit's whole prototypes and its floor's clusters, from
## the Xanadu flora library (godot/data/xanadu-flora: openworld/xanadu-oidong-highrift/tools/godot_flora.py, core/world 94's
## prepareFloraLib on the Xanadu region's page), placed by THE KIT'S OWN RULES: its zones (biomes/xanadu/src/55-biome-xanadu-trees.js
## XANADU.zones: shore, rip, forest, vale, chasm, cloud, dry, crag, the groves) read off this station's ground, and its pass table
## (core/world/49-world-xanadu.js: every species pass, its cell and its acceptance) turned into each lattice cell's chances.
## The zones' inputs here: the height over the lake (the kit's `upland`, with the slope), the bake's wet field (the shore and
## the becks: the kit's `flow`), the station's rain (the kit's moisture: the forest wetter, the vale drier), and the cloud belt
## on the cones 1.1-1.9 km over the lake (the kit's `mist`: the chasm low, the cloud forest high).
## The lattices, the hero radius, the worker thread and the pools are the Oidong valley's (oidong/ov_flora.gd).

const XLIB := "res://data/xanadu-flora/"
const LAKE := -520.0
const CITY_R := 1350.0            # the city keeps its own gardens (erewhon/er_works.gd): no wild tree inside it

## the kit's species index -> key (biomes/xanadu/src/50-biome-xanadu-species.js XANADU.SPECIES)
const SP := ["dawnredwood", "ginkgo", "lotustrumpet", "cloudpine", "topiary", "whorlolive", "agatetree", "ringbeech", "", "wisteria",
	"parrotia", "hyrcanoak", "wingnut", "cacao", "pitaya", "opuntia", "ponytail", "adenium", "hazeblossom", "frostwillow",
	"travelers", "violetplantain", "wollemi", "cloudfern", "lanterntree", "silverfan", "barrelfrill", "silverscrub", "cloudfrill",
	"beardtree", "anemonestalk", "flamecypress", "arbutus", "breakercrown", "braidcloud", "hivelily", "emberpalm", "veiloak"]

## the kit's yard and orchard plants for the hamlets' stand-ins (oidong/ov_village.gd swap_standins)
const XPLANT := {"orchard": ["hazeblossom", "wisteria"], "shade": ["ginkgo", "lotustrumpet"], "tree": ["hazeblossom", "wisteria", "lanterntree", "braidcloud"],
	"conifer": ["flamecypress", "wollemi"], "flowers": ["xa_meadow", "xa_box", "xa_meadow"]}


func _lib_dir() -> String:
	return XLIB


func _take_proto(pr: Dictionary) -> bool:
	return str(pr.get("kit", "")) == "xanadu"


func _plant_map() -> Dictionary:
	return XPLANT


func _cluster_y(sp: String, x: float, z: float, y: float) -> float:
	if sp == "xa_lotus":
		var L: Dictionary = ground.call("lake_at", x, z)
		if not L.is_empty():
			return float(L["level"]) + 0.01
	return y - 0.04


static func _sm(a: float, b: float, v: float) -> float:
	return smoothstep(a, b, v) if a < b else 1.0 - smoothstep(b, a, v)


## the kit's zones at a point (XANADU.zones), from this ground
func zones(x: float, z: float, y: float) -> Dictionary:
	var a := y - LAKE
	var sl := _slope(x, z, y)
	var wet := float(ground.call("wet_at", x, z))
	var c: Vector3 = ground.call("clim_at", x, z)
	var rain := c.x if c.x >= 0.0 else 1150.0
	var moist := clampf((rain - 700.0) / 1400.0 + 0.30 * (Smp.vnoise2(x / 1800.0, z / 1800.0, 61) - 0.5), 0.0, 1.0)
	var up := clampf(a / 2600.0 + 0.55 * smoothstep(0.15, 0.6, sl), 0.0, 1.0)
	var belt := exp(-pow((a - 1500.0) / 520.0, 2.0))
	var gorge := smoothstep(0.55, 0.85, wet) * smoothstep(0.22, 0.5, sl) * (1.0 if a > 14.0 else 0.0)
	var mist := clampf(maxf(belt, gorge), 0.0, 1.0)
	var low := _sm(0.22, 0.08, up)
	var mz := smoothstep(0.35, 0.7, mist)
	var flow := smoothstep(0.35, 0.85, wet) * (1.0 if a > 14.0 else 0.0)
	var grove := smoothstep(0.45, 0.58, 0.6 * Smp.vnoise2(x / 280.0, z / 280.0, 11) + 0.4 * Smp.vnoise2(x / 900.0, z / 900.0, 12))
	return {
		"a": a, "up": up, "grove": grove, "sl": sl, "wet": wet,
		"shore": low * _sm(14.0, 2.5, a) * smoothstep(0.45, 0.8, wet),
		"rip": smoothstep(0.25, 0.75, flow) * _sm(0.45, 0.2, up),
		"forest": low * smoothstep(0.64, 0.78, moist) * (1.0 - 0.6 * mz),
		"vale": low * _sm(0.80, 0.62, moist) * (1.0 - 0.6 * mz),
		"chasm": mz * _sm(0.5, 0.2, up),
		"cloud": mz * smoothstep(0.3, 0.55, up),
		"dry": smoothstep(0.16, 0.3, up) * _sm(0.72, 0.55, up) * _sm(0.6, 0.42, moist) * (1.0 - mz),
		"crag": smoothstep(0.52, 0.75, up) * (1.0 - mz * 0.7),
	}


## the kit's pass table (core/world/49-world-xanadu.js), each [species index, cell m, acceptance]: the acceptance as the kit's
## own formula on the zones; the shore's first pass (Z.h 0.9-4.5 m) on the height over the lake
func _passes(Z: Dictionary, x: float, z: float) -> Array:
	var sh: float = Z["shore"]
	var rip: float = Z["rip"]
	var chasm: float = Z["chasm"]
	var vale: float = Z["vale"]
	var grove: float = Z["grove"]
	var forest: float = Z["forest"]
	var cloud: float = Z["cloud"]
	var dry: float = Z["dry"]
	var crag: float = Z["crag"]
	var up: float = Z["up"]
	var a: float = Z["a"]
	var g := 0.12 + 1.7 * grove
	var p0 := 0.0
	if a >= 0.9 and a <= 4.5:
		p0 = 0.5 * sh * smoothstep(0.48, 0.66, Smp.vnoise2(x / 250.0, z / 250.0, 811))
	return [
		[0, 16, p0], [0, 34, sh * 0.55 + rip * 0.5 + chasm * 0.35], [19, 40, sh * 0.45 + rip * 0.45], [12, 40, rip * 0.55 + forest * 0.05],
		[2, 48, vale * 0.26 * g + sh * 0.32 + rip * 0.2], [4, 40, vale * 0.34 * g], [18, 40, vale * 0.32 * g + rip * 0.08],
		[9, 42, vale * 0.18 * g + rip * 0.2 + sh * 0.1], [1, 46, vale * 0.26 * g + forest * 0.12], [20, 30, vale * 0.1 + rip * 0.18 + chasm * 0.08],
		[11, 30, forest * 0.55], [6, 60, forest * 0.34 + vale * 0.1], [10, 30, forest * 0.5 + vale * 0.06],
		[22, 50, forest * 0.08 + chasm * 0.35 + cloud * 0.2], [24, 26, forest * 0.12 + chasm * 0.25], [23, 16, chasm * 0.6 + rip * 0.12 + cloud * 0.3],
		[13, 16, chasm * 0.45 * _sm(0.3, 0.1, up) + rip * 0.2 + forest * 0.03], [21, 20, chasm * 0.35 * _sm(0.3, 0.1, up) + rip * 0.18],
		[28, 34, chasm * 0.45 + cloud * 0.35], [29, 22, cloud * 0.55 + chasm * 0.2],
		[5, 24, dry * 0.55], [3, 28, dry * 0.3 + crag * 0.45], [16, 28, dry * 0.24], [17, 28, dry * 0.24], [15, 24, dry * 0.34 + crag * 0.08],
		[14, 26, dry * 0.3], [25, 26, dry * 0.25 + crag * 0.12], [26, 32, dry * 0.2 + crag * 0.2], [27, 16, dry * 0.45 + crag * 0.35],
		[31, 36, dry * 0.34 + vale * 0.03], [32, 34, dry * 0.4 + forest * 0.03], [30, 30, dry * 0.18],
		[33, 46, (vale * 0.08 * (0.3 + grove) + crag * 0.12 + dry * 0.07 + chasm * 0.1) * _sm(0.75, 0.5, forest) * _sm(0.85, 0.65, up)],
		[34, 52, vale * 0.2 * g + rip * 0.05], [35, 13, (forest * 0.25 + rip * 0.3 + chasm * 0.3) * _sm(0.6, 0.3, up)],
		# the two species the pass table predates (2026-11): the ember palm by the water and on the vale, the veil oak in the wood
		[36, 40, sh * 0.25 + vale * 0.08 * g], [37, 44, forest * 0.30 + vale * 0.05],
	]


func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if Vector2(x, z).length() < CITY_R or _in_house(x, z, 0.0):
		return ""
	if not (ground.call("lake_at", x, z) as Dictionary).is_empty():
		return ""
	var Z := zones(x, z, y)
	var sl: float = Z["sl"]
	if sl > 0.75 or float(Z["wet"]) > 0.985:
		return ""
	var P := _passes(Z, x, z)
	var tot := 0.0
	var ch: Array = []
	for p_v: Variant in P:
		var p: Array = p_v
		# the chance a 12 m lattice cell holds the pass's species: its acceptance over its own cell's area
		var w := maxf(0.0, float(p[2])) * pow(TREE_CELL / float(p[1]), 2.0)
		ch.append(w)
		tot += w
	if tot <= 0.0:
		return ""
	var keep := minf(tot, 0.85) * (1.0 - smoothstep(0.45, 0.75, sl)) * (1.0 - 0.9 * _clearing(x, z))
	if u > keep:
		return ""
	var pick := u2 * tot
	for i in range(P.size()):
		pick -= float(ch[i])
		if pick <= 0.0:
			return str(SP[int((P[i] as Array)[0])])
	return str(SP[int((P[P.size() - 1] as Array)[0])])


## the dry uplands' floor: the library's garrigue tuft, blood grass and limestone (xanadu/xa_flora.gd adds the maquis)
func _dry_cluster(_x: float, _z: float, u: float, _u2: float, patch: float) -> String:
	return "xa_garrigue" if u < 0.24 * (0.6 + patch) else ("xa_blood" if u < 0.30 else ("xa_boulder" if u > 0.988 else ""))


## the kit's floor (biomes/xanadu/src/60-biome-xanadu-floor.js) by its zones, as the library's clusters
func _cluster_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if _in_house(x, z, 0.0) or Vector2(x, z).length() < CITY_R * 0.85:
		return ""
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		# THE STILL WATER: lotus in the shallows, gathered in beds
		var depth := float(L["level"]) - y
		if depth > 0.2 and depth < 2.6 and Smp.vnoise2(x / 120.0, z / 120.0, 31) > 0.5 and u < 0.45:
			return "xa_lotus"
		return ""
	var Z := zones(x, z, y)
	var sl: float = Z["sl"]
	if sl > 0.8 or float(Z["wet"]) > 0.985:
		return ""
	var patch := Smp.vnoise2(x / 38.0, z / 38.0, 21)
	if float(Z["shore"]) > 0.35:
		return "xa_reed" if u < 0.42 else ("xa_cobra" if u < 0.47 else "")
	if float(Z["rip"]) > 0.4:
		return "xa_cobra" if u < 0.16 else ("xa_fern" if u < 0.32 else ("xa_boulder" if u > 0.985 else ""))
	if float(Z["chasm"]) + float(Z["cloud"]) > 0.45:
		return "xa_giantfern" if u < 0.12 else ("xa_moss" if u < 0.30 else ("xa_fern" if u < 0.40 else ""))
	if float(Z["crag"]) > 0.45 or sl > 0.5:
		return "xa_garrigue" if u < 0.18 else ("xa_boulder" if u > 0.975 else "")
	if float(Z["dry"]) > 0.4:
		return _dry_cluster(x, z, u, u2, patch)
	if float(Z["forest"]) > float(Z["vale"]):
		return "xa_fern" if u < 0.20 else ("xa_moss" if u < 0.30 else ("xa_cobra" if u < 0.33 else ("xa_boulder" if u > 0.99 else "")))
	# THE VALE: the meadow and its flower drifts, the blood grass and plumes, the box domes the nearer the city
	var near_city := 1.0 - smoothstep(2500.0, 6000.0, Vector2(x, z).length())
	if u < 0.34 * smoothstep(0.40, 0.66, patch):
		return "xa_meadow"
	if u < 0.40:
		return "xa_blood" if u2 < 0.6 else ("xa_box" if u2 < 0.6 + 0.4 * near_city else "xa_meadow")
	return "xa_boulder" if u > 0.993 else ""
