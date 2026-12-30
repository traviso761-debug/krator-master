extends RefCounted
## WHERE A THING'S SHAPE IS LOOKED FOR, if it is not simply what stands nearest to its place (sanctum/tools/outline_boxes.gd, which writes things.json; its
## head says what the hints mean). By zone, and by the thing's name in it as cd_words.gd has it: a row of them with #, a builder's own use by @ and its prompt.
##   python3 tools/harness.py lock --lane auto --stall 5 -- godot --headless --path godot --script res://sanctum/tools/outline_boxes.gd -- --scene=res://citadel.tscn --no-gi --whole=16 --zones=<z>

## what has no shape one could draw a line round, a floor, a wall, a view, the light: it is marked where it is, and that is all
const BARE := {
	"court": "stone blank hop tree.# portal.# iwan.# bluewall.# company.wall company.roof keeper.sea keeper.quiet keeper.eye keeper.shaft",
	"gate": "beast.# lake tongue face sleeper throat kiosk.# walk.#",
	"talar": "tree.# stair makers.# nine eight ceiling lip wall",
	"decree": "reign.# floor steps train screens back net @Draw@a@finger@along@the@threads",
	"waiting": "leaves shadow juice shoot panes tiles spoons carpet robes measure",
	"feast": "floor horns tracks green feathers",
	"spine": "window crossing river tiles town woman sea dark",
	"wheel": "water mirrors body round suns hand",
	"sultan": "ring stars year felt mirrors bay bay.seat",
	"divan": "floor eye",
	"cups": "halves box",
	"upper": "water trees pears bay",
	"tower": "sill stairs basin noon rods",
	"kitchen": "line black brook shards",
	"under": "walls stone pipes wash.men wash.women end hall.table hall.foot hall.seat.# linen.lines lamps.bench lamps.thousand lamps.one",
	"way": "wide six six2 hands masons blank rope missing slide @Lay@a@hand@on@the@wall",
	"dome": "rings pupil gores mirror lattice orders stair behind couch servery",
	"ice": "stair eclipse",
	"harem": "court.white lodge.track golden.worn school.holes school.posts valide.ring valide.tent night.floor night.line first.room second.room vision.walls vision.arches winter.water winter.drops winter.leaf winter.ways winter.reeds",
	"sea": "fall staff line queen columns lamps",
	"temple": "cells wipes blocks shaft floor eyes yard drums",
	"envoys": "front.god front.school front.voth front.wet opening ancestors lines back.ceiling school.paint school.wall school.ceiling voth.ring school.coins wet.pool wet.bed god.pane",
	"guard": "stable.walls ring grass arms.missing",
	"mint": "board thread counter pay strong.vault strong.end press.strips office.notes",
	"seals": "wax.flood maps.lines maps.table maps.snow vault",
	"vizier": "ante.hall ante.column court.garden court.places divan.shadow divan.line_red divan.walls clerks.ceiling table.cloth table.regrets table.windows bed.crack ledgers.line ledgers.empty ante.bench",
	"bath": "stars leaves hours font jar pool.water pool.edge pool.windows jar.seat.# cold",
	"yard": "laundry.walls families.chalk gate curtain granary.dunes meadow.shells",
	"night": "pool belly sand tower measure walk @Lean@in@between",
	"rills": "lamps tree tree2 fish",
	"forest": "gate leat lie.2",
	"chasm": "light fall her her2 lamphouse bridge cave behind soup",
	"bowl": "year tree gate hand.back steps",
	"street": "cords thisyear orchard.gate baths.cats baths.towels seals.paths orchard.tree orchard.flowers",
	"walls": "fore.grille fore.fall fore.spring fore.shells fore.boats fore.dry",
	"land": "steps gate.# white",
	"shells": "mint.measures harem.front.pans mint.front seals.front viz.front viz.garden.plan envoys.front guard.front guard.arms.front guard.hay.outside guard.keep guard.beds harem.front.circle harem.front.bays harem.front.leaf harem.front.forgotten harem.front.behind harem.front.council",
}

const H := {
	"court": {
		"petitions.wall": {"boxes": [[-63.12, 1.19, -38.33, -62.76, 1.65, -37.87], [-63.12, 0.85, -35.28, -62.76, 1.31, -34.82], [-63.12, 1.27, -32.23, -62.76, 1.73, -31.77], [-63.12, 0.29, -29.18, -62.76, 0.75, -28.72],
			[-63.12, 1.13, -26.13, -62.76, 1.59, -25.67], [-63.12, 1.35, -23.08, -62.76, 1.81, -22.62], [-63.12, 2.11, -20.03, -62.76, 2.57, -19.57], [-63.12, 0.99, -16.98, -62.76, 1.45, -16.52]]},
		"company.pikes": {"like": "part pike", "r": 3.4},
		"company.cloaks": {"like": "felt_cloak_", "r": 4.6},
		"company.ring": {"r": 0.6},
		"company.cap": {"r": 0.5},
	},
	"gate": {
		"wheel.w": {"like": "GreatWheelIn", "r": 14.0},
		"wheel.e": {"like": "GreatWheelOut", "r": 14.0},
		"horns": {"max": 4.0, "r": 1.4},
	},
	"talar": {
		"col.#": {"like": "part col_", "r": 4.0},
		"wheel.#": {"like": "talarwheel", "r": 3.4},
		"turned": {"box": [-8.32, 1.43, 5.30, -7.66, 2.27, 5.42]},
		"bundles": {"box": [-18.30, 0.0, -5.58, -16.10, 0.68, -5.02]},
	},
	"decree": {
		"tails": {"like": "horsehair", "r": 4.0},
		"throne": {"like": "part throne", "r": 6.0},
		"window": {"like": "wheel_bron_16", "r": 12.0},
		"ring": {"like": "hall_ring", "r": 12.0},
	},
	"waiting": {
		"columns": {"like": "part col_twist", "r": 5.0},
		"saddle": {"r": 0.7},
		"black": {"box": [18.9, 2.80, -19.85, 19.55, 4.40, -18.15]},
		"@Let one down": {"box": [7.6, 3.9, -22.7, 9.2, 5.75, -21.6]},
		"coats": {"box": [9.9, 0.0, -25.0, 18.4, 2.45, -24.55]},
		"bow": {"box": [4.95, 0.0, -21.55, 5.75, 2.0, -20.95]},
		"wing": {"box": [13.53, 0.80, -18.56, 14.27, 0.87, -17.60]},
		"quilts": {"box": [3.6, 0.0, -10.8, 20.2, 5.6, -10.1]},
		"beaters": {"box": [9.8, 0.80, 0.88, 14.0, 1.70, 1.0]},
	},
	"feast": {
		"columns": {"like": "part pillar_", "r": 4.0},
	},
	"wheel": {
		"cartoon": {"box": [10.32, 0.74, -20.86, 10.94, 0.90, -17.74]},      # (the drawing and what holds it down, not the trestles)
		"bench": {"box": [19.48, 0.0, -15.18, 19.92, 0.48, -13.52]},
	},
	"sultan": {
		"turbans": {"like": "part turban_", "r": 1.8},
		"boots": {"like": "part boots_", "r": 1.8},
		"form": {"max": 1.2, "r": 0.9},
	},
	"divan": {
		"abacus": {"like": "part abacus_", "r": 3.0},
		"giant": {"box": [-4.42, 2.66, -14.62, -2.38, 3.74, -12.82]},
		"copy": {"box": [-0.25, 0.0, 4.75, 1.65, 0.72, 5.50]},
		"binder": {"box": [-10.5, 0.62, 14.5, -9.3, 1.30, 16.7]},
	},
	"cups": {
		"chair.voth_court_sun_throne": {"like": "part thr_voth", "r": 1.9},
		"chair.iziz_vassal_governor_throne": {"like": "part thr_iziz", "r": 1.9},
		"chair.br_court_quetzal_council_throne": {"like": "part thr_riders", "r": 1.9},
		"chair.kimr_court_hawrog_skull_throne": {"like": "part thr_kimr", "r": 1.9},
		"chair.korona_court_tepui_whistle_throne": {"like": "part thr_korona", "r": 1.9},
		"chair.tabisti_court_ahedman_throne_divan": {"like": "part thr_tabisti", "r": 1.9},
		"chair.ria_sovereign_throne": {"like": "part thr_ria", "r": 1.9},
		"chair.vrivolci_hero_council_throne": {"like": "part thr_giants", "r": 1.9},
		"chair.dv_throne_mepe": {"like": "part thr_mepe", "r": 1.9},
		"chair.coyote_court_runnerbird_throne_bench": {"like": "part thr_coyote", "r": 1.9},
		"chair.guari_court_bench_throne": {"like": "part thr_guari", "r": 1.9},
		"chair.hykkousoi_court_nacre_throne": {"like": "part thr_hykkousoi", "r": 1.9},
		"chair.yuni_court_hyperboloid_throne": {"like": "part thr_yuni", "r": 1.9},
		"chair.yonni_court_twin_throne": {"like": "part thr_yonni", "r": 1.9},
		"chair.islander_buffalo_horn_chief_stool": {"like": "part thr_islander", "r": 1.9},
		"sheet": {"like": "part thr_sheet", "r": 1.9},
		"bells": {"r": 0.5},
	},
	"upper": {
		"bridge": {"box": [7.60, 0.0, -4.30, 10.40, 2.05, 4.30]},
	},
	"tower": {
		"gate": {"box": [-2.16, 0.0, 7.95, 2.16, 5.62, 9.20]},
		"seals": {"box": [-0.13, 0.66, 7.95, 0.13, 4.88, 9.20]},
		"pipes": {"max": 6.0, "only": true},
		"wheels": {"like": "Valve_", "r": 5.0},
		"shoes": {"like": "part shoes_", "r": 5.0},
	},
	"kitchen": {
		"plates": {"like": "part plates_", "r": 3.0},
		"hams": {"like": "part larderham", "r": 3.0},
		"jars": {"like": "part pithos_", "r": 4.5},
		"jars.seal": {"like": "part pithos_", "r": 1.4},
		"spices": {"box": [-8.50, 0.84, -8.24, -2.36, 1.05, -7.88]},      # (what is on the table, and not a third of the table with it)
		"knives": {"box": [-1.97, 0.85, -8.24, 1.44, 1.0, -7.62]},
		"dough": {"box": [2.9, 0.85, -8.30, 6.2, 1.12, -7.50]},
		"eggs": {"box": [-8.33, 0.85, -7.16, -7.12, 1.02, -6.58]},
		"violets": {"box": [-6.80, 0.90, 6.60, -5.96, 1.06, 7.50]},
	},
	"under": {
		"@Put a shoulder to the wheel": {"like": "Tread", "r": 6.0},
		"wheel": {"like": "Tread", "r": 6.0},
		"bells": {"like": "Bell", "r": 34.0},
		"bells.rag": {"r": 0.5},
		"hall.cups": {"like": "part undercup_", "r": 1.8},
		"hall.week": {"like": "part weekpeg", "r": 1.8},
		"men.beds": {"like": "part bedcur_", "r": 3.0},
		"men.shoes": {"like": "part shoes_", "r": 5.0},
		"men.bed.#": {"like": "part bedcur_", "r": 1.3},
		"women.aprons": {"like": "part underapron", "r": 3.0},
	},
	"way": {
		"covers": {"like": "part waycover", "r": 3.0},
	},
	"ice": {
		"model": {"box": [-2.05, 0.66, -2.05, 2.05, 4.30, 2.05]},
		"new": {"like": "part ice_sail", "r": 3.6},
	},
	"harem": {
		"golden.arms": {"like": "part lamp_arm", "r": 4.0},
		"golden.coins": {"like": "part way_coin", "r": 2.4},
		"school.rose": {"like": "part rosa", "r": 3.0},
		"valide.drawers": {"like": "held_drawers", "r": 9.0},
		"night.star": {"like": "part night_star", "r": 1.6},
		"first.lengths": {"max": 5.0},
		"second.lengths": {"max": 5.0},
		"first.rug": {"like": "part rug_", "r": 3.0},
		"second.rug": {"like": "part rug_", "r": 3.0},
		"winter.chair.east": {"like": "part win_chair", "r": 0.8},
		"winter.chair.west": {"like": "part win_chair", "r": 0.8},
	},
	"sea": {
		"boat": {"like": "Boat", "r": 4.0},
	},
	"temple": {
		"lamps": {"like": "part lampling", "r": 4.0},
		"wheels": {"like": "WaterWheel", "r": 14.0},
	},
	"envoys": {
		"front.iron": {"box": [-14.7, 0.0, -7.05, -11.3, 4.4, -6.5]},
		"front.school": {"box": [0.3, 0.0, -7.05, 3.7, 4.4, -6.3]},
		"front.monk": {"box": [11.3, 0.0, -7.05, 14.7, 4.4, -6.5]},
		"front.god": {"box": [0.2, 0.0, 6.5, 3.8, 4.4, 7.05]},
		"front.voth": {"box": [11.2, 0.0, 6.5, 14.8, 4.4, 7.05]},
		"front.wet": {"box": [-14.8, 0.0, 6.5, -11.2, 4.4, 7.05]},
		"voth.sun": {"box": [11.1, 0.5, 20.2, 15.1, 4.6, 20.98]},
		"swords": {"like": "part sword", "r": 3.0},
		"slippers": {"like": "part env_slippers", "r": 2.4},
		"horns": {"like": "part env_horn_", "r": 7.0},
	},
	"guard": {
		"tails": {"like": "horsehair", "r": 4.0},
		"cups": {"box": [-13.6, 1.30, -6.34, -9.4, 1.46, -5.98]},
		"armour": {"like": "part armour_", "r": 3.0},
		"arms.muskets": {"like": "part musket", "r": 3.0},
		"arms.company": {"like": "part helmrod", "r": 4.0},
		"arms.hair": {"like": "Hair", "r": 4.0},
		"arms.pikes": {"like": "part pike", "r": 3.0},
		"stable.cloths": {"like": "part beastcloth_", "r": 5.0},
		"hay.sparrows": {"like": "part sparrow", "r": 2.0},
	},
	"mint": {
		"purses": {"like": "part mint_peg", "r": 3.0},
		"strong.stone": {"max": 4.0},
		"strong.guard": {"only": true},
		"office.shelves": {"like": "part money_", "r": 1.8},
		"office.shelves2": {"like": "part money_", "r": 1.8},
		"office.patience": {"box": [-6.26, 0.0, -14.12, -4.98, 0.05, -12.48]},
	},
	"seals": {
		"drawers": {"like": "held_drawers", "r": 2.4},
		"maps.rollers": {"like": "part maproller", "r": 6.0},
		"ladder": {"box": [0.20, -0.05, 0.40, 1.20, 5.2, 2.2]},
	},
	"vizier": {
		"study.bottles": {"like": "part bottle_", "r": 2.0},
		"ledgers.wall": {"like": "part debt_", "r": 1.2},
		"ledgers.frame": {"like": "part vz_bead", "r": 3.0},
		"clerks.shirts": {"like": "part vz_shirt", "r": 3.0},
		"study.form": {"box": [14.05, 0.78, -15.12, 14.38, 0.88, -14.78]},
	},
	"bath": {
		"linen": {"like": "part bath_linen", "r": 5.0},
		"board": {"r": 0.9, "max": 5.0},
		"pool.stones": {"max": 4.0},
		"pool.crane": {"max": 6.0},
		"pool.glass": {"max": 6.0},
		"fire.mouth": {"max": 3.4},
		"fire.form": {"max": 3.4},
	},
	"yard": {
		"shed.tables": {"like": "part sheet_table", "r": 3.0},
		"shed.discs": {"like": "part sheet_disc", "r": 6.0},
		"shed.bags": {"like": "part bagged_", "r": 4.0},
		"shed.poles": {"like": "part sheet_pole", "r": 3.0},
		"fuel.wood": {"like": "part wood_hive", "r": 6.0},
		"families.shoes": {"like": "part shoes_", "r": 2.5},
		"meadow.oldest": {"max": 8.0, "r": 2.0, "only": true},
	},
	"night": {
		"hours": {"like": "part hour_", "r": 1.6},
	},
	"rills": {
		"ring": {"max": 6.0},
		"snake": {"max": 5.0},
	},
	"forest": {
		"lie.6": {"max": 3.4},
		"lie.7": {"max": 3.4},
	},
	"chasm": {
		"pail": {"like": "Pail", "r": 6.0},
		"siphon": {"r": 0.8},
	},
	"bowl": {
		"hand": {"max": 6.0, "r": 1.6},
	},
	"land": {
		"silks": {"box": [-6.90, -87.60, -165.60, -5.60, -79.60, -164.40]},
		"wheel": {"box": [-4.32, -85.76, -126.32, 4.32, -85.26, -117.68]},
		"flights": {"box": [22.3, -56.70, -65.55, 27.5, -53.30, -63.90]},
		"share": {"box": [-26.5, -84.7, -95.3, -20.7, -83.8, -92.2]},
		"drum": {"box": [-5.6, -155.0, -266.1, 5.6, -153.87, -253.6]},
		"water.1": {"box": [-1.64, -37.32, -52.40, 1.64, -36.80, -50.26]},
		"water.2": {"box": [-1.64, -45.23, -60.49, 1.64, -44.71, -58.35]},
		"water.3": {"box": [-1.64, -53.15, -68.57, 1.64, -52.63, -66.43]},
		"water.4": {"box": [-1.64, -61.07, -76.66, 1.64, -60.55, -74.52]},
		"water.5": {"box": [-1.64, -68.99, -84.75, 1.64, -68.47, -82.61]},
		"water.6": {"box": [-1.64, -76.90, -92.83, 1.64, -76.38, -90.69]},
		"water.7": {"box": [-1.64, -84.82, -100.92, 1.64, -84.30, -98.78]},
		"trough": {"box": [-16.12, -33.36, -46.03, -10.03, -32.72, -44.91]},
		"beasts": {"box": [4.28, -84.82, -102.52, 9.52, -84.15, -101.53]},
		"tea": {"box": [11.44, -32.73, -46.00, 12.94, -32.60, -45.10]},
	},
	"walls": {
		"fore.depth": {"box": [2.52, -29.28, -27.78, 2.72, -24.46, -27.60]},
		"fore.drum.w": {"r": 0.8},
	},
	"shells": {
		"harem.front.chain": {"like": "part chain_cup", "r": 3.0},
		"tower.out.gate": {"r": 1.6},
		"envoys.gravel": {"r": 1.0},
	},
}


static func of(zone: String, id: String) -> Dictionary:
	var q := key(zone, id)
	if q == "":
		return {}
	return (H.get(zone, {}) as Dictionary).get(q, {"bare": true})


## which line of the two tables is meant by a thing's name ("": none)
static func key(zone: String, id: String) -> String:
	var s := id.trim_prefix(zone + ".").trim_prefix("viz.")      # (the Vizier's are written without his name)
	var i := s.length()
	while i > 0 and s[i - 1] in "0123456789":
		i -= 1
	var family := s.left(i) + "#" if i > 0 and i < s.length() else ""
	var t: Dictionary = H.get(zone, {})
	for q: String in [s, id, family]:
		if q != "" and t.has(q):
			return q
	for q: String in bare(zone):
		if q in [s, id, family] or q.ends_with("#") and s.begins_with(q.trim_suffix("#")):
			return q
	return ""


static func bare(zone: String) -> Array:
	return Array(str(BARE.get(zone, "")).split(" ", false)).map(func(q: String) -> String: return "@" + q.substr(1).replace("@", " ") if q.begins_with("@") else q)
