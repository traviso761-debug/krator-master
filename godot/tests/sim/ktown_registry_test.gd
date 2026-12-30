extends SceneTree
## The shared registry (krator/sim/registry.json, KTownRegistry) and the KTownWork hooks it feeds: the registry's own
## checks (TECH-TREE.md 6.4), the polities' techs, placed stations, the gate's every refusal, and section 3.2's worked
## rates (flour, yarn, the rifle), each with a negative.
##   & <godot> --headless --path godot --script res://tests/sim/ktown_registry_test.gd

const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")

## Every town works/sim file on the shared registry: TECH-TREE 6.4's fifth check forbids any of them from stating its own
## production rate, time or inline recipe for a good or recipe in `registry.json`
const TOWN_WORKS_FILES := [
	"res://loj_twenny/lt_sim_layer.gd",
	"res://isles/is_sim_layer.gd",
	"res://girder/gi_works.gd",
	"res://girder/gi_sim_layer.gd",
	"res://pinnacle_rock/pr_sim_layer.gd",
	"res://mavs_refuge/mr_works.gd",
	"res://mavs_refuge/mr_sim_layer.gd",
	"res://battered_port/bp_sim_layer.gd",
	"res://skywatch/sw_works.gd",
	"res://skywatch/sw_sim_layer.gd",
	"res://esper/es_sim_layer.gd",
	"res://erewhon/er_sim_layer.gd",
	"res://xanadu/xa_placed_erehwon_sim.gd",
	"res://oidong/ov_monastery_econ.gd",
	"res://oidong/ov_monastery_sim.gd",
	"res://gihon/gh_works.gd",
	"res://gihon/gh_sim.gd",
	"res://xanadu/xa_placed_city_sim.gd",
	"res://xanadu/xa_placed_gihon_sim.gd",
	"res://qiblai/qb_works.gd",
	"res://xanadu/xa_placed_qiblai_sim.gd",
	"res://lightwall/lw_works.gd",
	"res://xanadu/xa_placed_lightwall_sim.gd",
	"res://strongbow/sb_works.gd",
	"res://xanadu/xa_placed_strongbow_sim.gd",
	"res://lizardmen/lz_works.gd",
	"res://lizardmen/lz_town_sim.gd",
	"res://xanadu/xa_lower_lake_works.gd",
	"res://xanadu/xa_lower_lake_sim.gd",
	"res://thalaba_dalab/td_works.gd",
	"res://thalaba_dalab/td_sim_layer.gd",
	"res://xanadu/xa_placed_thalaba_sim.gd",
	"res://kyrene_fall/kf_darling_works.gd",
	"res://kyrene_fall/kf_darling_sim.gd",
	"res://guari/gu_works.gd",
	"res://guari/gu_sim.gd",
	"res://xanadu/xa_upper_lake_works.gd",
	"res://xanadu/xa_upper_lake_sim.gd",
]

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func near(a: float, b: float, tol: float = 0.01) -> bool:
	return absf(a - b) <= tol * maxf(1.0, absf(b))


## kg an hour of a recipe's first output by one average worker at a placed station
func kg_h(reg: RefCounted, rid: String, kind: String, power: String, extra: Dictionary = {}) -> float:
	var rc: Dictionary = reg.call("recipe", rid)
	var st: Dictionary = reg.call("station_at", kind, power)
	var w := {"recipe": rc, "worker": extra.get("worker", {"skill": {str(rc["trade"]): 50.0}}), "station": st}
	if extra.has("space"):
		w["space"] = extra["space"]
	var out_kg := float((rc["out"] as Dictionary).values()[0])
	return KTownWork.per_hour(rc) * out_kg * KTownWork.work_factor(w, reg.call("table"))


## Battered Port's works (bp_sim_layer.gd LINES): every line passes the exiles' gate, and every good has a price and a density
func _battered_port(reg: RefCounted) -> void:
	var bp: Dictionary = (load("res://battered_port/bp_sim_layer.gd") as GDScript).get_script_constant_map()
	var dens: Dictionary = (load("res://battered_port/bp_goods.gd") as GDScript).get_script_constant_map()["KG_M3"]
	var at := {"region": bp["POLITY"], "techs": reg.call("techs", bp["POLITY"])}
	var bad: Array = []
	for key: String in bp["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, bp["LINES"][key]["lines"], bp["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in KTownWork.pick_inputs(ln["rc"]["in"], {}).keys() + (ln["rc"]["out"] as Dictionary).keys():
				if not dens.has(g) or not (bp["PRICE"] as Dictionary).has(g):
					bad.append("%s: %s" % [key, g])
	ok("battered port: its works' lines pass its gate, their goods priced and weighed", bad.is_empty(), str(bad))
	var elsewhere: Dictionary = KTownLines.place(reg, {"region": "iziz", "techs": reg.call("techs", "iziz")}, bp["LINES"]["et_porcelain"]["lines"], bp["NAMES"])
	ok("battered port (neg): its porcelain is refused under another polity", not (elsewhere["refused"] as Array).is_empty())


## Loj Twenny's works on the registry: its lines pass the Tungang's gate, their goods priced and weighed
func _loj_twenny(reg: RefCounted) -> void:
	var lt: Dictionary = (load("res://loj_twenny/lt_sim_layer.gd") as GDScript).get_script_constant_map()
	var dens: Dictionary = (load("res://loj_twenny/lt_goods.gd") as GDScript).get_script_constant_map()["KG_M3"]
	var at := {"region": lt["POLITY"], "techs": reg.call("techs", lt["POLITY"])}
	var bad: Array = []
	var rate := {}
	for kind: String in lt["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, lt["LINES"][kind], lt["NAMES"])
		bad.append_array(got["refused"])
		for g: String in got["out"]:
			rate[g] = float(got["out"][g]) / float(got["posts"])
			if not dens.has(g) or not (lt["PRICE"] as Dictionary).has(g):
				bad.append("%s: %s" % [kind, g])
	ok("loj twenny: its works' lines pass its gate, their goods priced and weighed", bad.is_empty(), str(bad))
	ok("loj twenny: a hand makes 1.43 kg of mash and 6.67 of ore an hour, as anywhere", near(float(rate.get("fungus", 0.0)), 60.0 / 42.0)
		and near(float(rate.get("ore", 0.0)), 60.0 / 9.0), str(rate))
	var bare: Dictionary = KTownLines.place(reg, {"region": lt["POLITY"], "techs": []}, lt["LINES"]["vein"], lt["NAMES"])
	ok("loj twenny (neg): with no techs its vein is refused", not (bare["refused"] as Array).is_empty())


## Kautoa and Valapo (isles/is_sim_layer.gd): every works', field's and hill trade's lines pass the polity's gate
func _kautoa(reg: RefCounted) -> void:
	var ks: Dictionary = (load("res://isles/is_sim_layer.gd") as GDScript).get_script_constant_map()
	var at := {"region": ks["POLITY"], "techs": reg.call("techs", ks["POLITY"])}
	var specs := {}
	for kind: String in ks["KIND_ROLE"]:
		if (ks["KIND_ROLE"][kind] as Dictionary).has("lines"):
			specs[kind] = ks["KIND_ROLE"][kind]["lines"]
		if (ks["KIND_ROLE"][kind] as Dictionary).has("recipe"):
			specs[kind + " (a rate of its own)"] = [["none", 1, "field", "hand"]]
	for key: String in ks["CROPS"]:
		specs[key] = [[ks["CROPS"][key][0], ks["FIELD_POSTS"], "field", "hand"] + (ks["CROPS"][key] as Array).slice(1)]
	for t: String in ks["HILLS"]:
		specs["hills " + t] = ks["HILLS"][t]
		specs["food " + t] = ks["PARTNER_FOOD"][t]
	var bad: Array = []
	var a_hand := {}
	for name: String in specs:
		var got: Dictionary = KTownLines.place(reg, at, specs[name], ks["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (ks["KG_M3"] as Dictionary).has(g) or not (ks["PRICE"] as Dictionary).has(g) or not (ks["GOODS"] as Array).has(g):
					bad.append("%s: %s" % [name, g])
			for i: String in KTownWork.pick_inputs(ln["rc"]["in"], {}):
				if not (ks["KG_M3"] as Dictionary).has(i):
					bad.append("%s takes %s" % [name, i])
	ok("kautoa: its works', fields' and hills' lines pass its gate, their goods priced and weighed", bad.is_empty(), str(bad))
	ok("kautoa: a hand grows 1.25 kg of rice and catches 2 of fish an hour, as anywhere", near(float(a_hand.get("rice", 0.0)), 1.25)
		and near(float(a_hand.get("fish", 0.0)), 2.0), str(a_hand))
	var cacao: Dictionary = KTownLines.place(reg, at, [["cacao", 2, "cacao_press", "hand"]], ks["NAMES"])
	ok("kautoa (neg): it cannot ferment cacao, Xanadu's craft", not (cacao["refused"] as Array).is_empty())


func _girder(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://girder/gi_works.gd") as GDScript).get_script_constant_map()
	var sim: Dictionary = (load("res://girder/gi_sim_layer.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (sim["GOODS"] as Array).has(g) or not ((sim["BASE_PRICES"] as Dictionary).has(g) or (w["PRICE"] as Dictionary).has(g)):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool: return (sim["GOODS"] as Array).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("girder: its works' lines pass the Beast Riders' gate, every good one the town keeps and prices", bad.is_empty(), str(bad))
	ok("girder: a hand grows a kilo of grain and cuts a kilo of scrap an hour, as anywhere", near(float(a_hand.get("grain", 0.0)), 1.0)
		and near(float(a_hand.get("scrap_iron", 0.0)), 1.0), str(a_hand))
	var tack: Dictionary = KTownLines.place(reg, at, [["tack", 1, "cobbler_bench", "hand"]], w["NAMES"])
	ok("girder (neg): it has no saddler's bench: `tack` is refused, the hand-stitched taken", not (tack["refused"] as Array).is_empty())


## Mav's Refuge's works (mavs_refuge/mr_works.gd): the Confederacy's lines pass the Beast Riders' gate, Lease IV's
## refinery passes the Yuni concession's gate, and every good in every chain is kept and priced by the town
func _mavs_refuge(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://mavs_refuge/mr_works.gd") as GDScript).get_script_constant_map()
	var sim: Dictionary = (load("res://mavs_refuge/mr_sim_layer.gd") as GDScript).get_script_constant_map()
	var at_br := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var at_yu := {"region": w["POLITY_ENCLAVE"], "techs": reg.call("techs", w["POLITY_ENCLAVE"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var at: Dictionary = at_yu if key == "enclave_oil" else at_br
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (sim["GOODS"] as Array).has(g) or not ((sim["BASE_PRICES"] as Dictionary).has(g) or (w["PRICE"] as Dictionary).has(g)):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool: return (sim["GOODS"] as Array).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("mavs refuge: its works' lines pass the Beast Riders' and Yuni Lease IV gates, every good kept and priced", bad.is_empty(), str(bad))
	ok("mavs refuge: a hand reels 0.0333 kg of spider-silk and dyes 2.0 kg of silk an hour, as anywhere",
		near(float(a_hand.get("raw_silk", 0.0)), 60.0 / 1800.0) and near(float(a_hand.get("dyed_silk", 0.0)), 60.0 / 30.0), str(a_hand))
	var oil_br: Dictionary = KTownLines.place(reg, at_br, w["LINES"]["enclave_oil"], w["NAMES"])
	var silk_yu: Dictionary = KTownLines.place(reg, at_yu, w["LINES"]["dyer"], w["NAMES"])
	ok("mavs refuge (neg): the Beast Riders cannot run Lease IV's oil retort without Yuni chemistry, nor Yuni dye spider-silk",
		not (oil_br["refused"] as Array).is_empty() and not (silk_yu["refused"] as Array).is_empty(),
		"%s / %s" % [str(oil_br["refused"]), str(silk_yu["refused"])])


## Skywatch's works (skywatch/sw_works.gd): every line passes Jimjam's gate, every good is in ALL_GOODS and ITEM_SPECS,
## and lens-grinding or clockwork manufacture at instruments_3 is refused (Skywatch imports Roketstad blanks and gears)
func _skywatch(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://skywatch/sw_works.gd") as GDScript).get_script_constant_map()
	var sim: Dictionary = (load("res://skywatch/sw_sim_layer.gd") as GDScript).get_script_constant_map()
	var cat: Dictionary = (load("res://skywatch/sw_item_catalog.gd") as GDScript).get_script_constant_map()["ITEM_SPECS"]
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (sim["ALL_GOODS"] as Array).has(g) or not cat.has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool: return (sim["ALL_GOODS"] as Array).has(x) and cat.has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("skywatch: its works' lines pass Jimjam's gate, every good kept, weighed and priced", bad.is_empty(), str(bad))
	ok("skywatch: a windmill hand mills 10.4 kg of flour an hour by wind, as anywhere",
		near(float(a_hand.get("flour", 0.0)), 10.4), str(a_hand))
	var grind: Dictionary = KTownLines.place(reg, at, [["lenses", 2, "lens_bench", "hand"]], w["NAMES"])
	ok("skywatch (neg): Jimjam at instruments 2 cannot grind lens blanks (instruments_3): it imports Roketstad's",
		not (grind["refused"] as Array).is_empty(), str(grind["refused"]))


## Esper's works and fields (esper/es_sim_layer.gd ROLE and FIELD_RECIPE): every line passes Iziz's gate through
## KTownLines, every good is kept, priced and weighed, and foreign/cultural crafts (rifles, porcelain) are refused
func _esper(reg: RefCounted) -> void:
	var es: Dictionary = (load("res://esper/es_sim_layer.gd") as GDScript).get_script_constant_map()
	var dens: Dictionary = (load("res://esper/es_goods.gd") as GDScript).get_script_constant_map()["KG_M3"]
	var at := {"region": es["POLITY"], "techs": reg.call("techs", es["POLITY"])}
	var specs := {}
	for key: String in es["ROLE"]:
		var r: Dictionary = es["ROLE"][key]
		if r.has("lines"):
			specs[key] = r["lines"]
	for crop: String in es["FIELD_RECIPE"]:
		specs["field_" + crop] = [[es["FIELD_RECIPE"][crop], 3, "field", "hand"]]
	var bad: Array = []
	var a_hand := {}
	for key2: String in specs:
		var got: Dictionary = KTownLines.place(reg, at, specs[key2])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (es["GOODS"] as Array).has(g) or not (es["PRICE"] as Dictionary).has(g) or not dens.has(g):
					bad.append("%s makes %s" % [key2, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (es["GOODS"] as Array).has(x) and (es["PRICE"] as Dictionary).has(x) and dens.has(x)):
					bad.append("%s takes %s" % [key2, i])
	ok("esper: its works' and fields' lines pass Iziz's gate, every good kept, priced and weighed", bad.is_empty(), str(bad))
	ok("esper: a baker bakes 7.0 kg of bread and a beast-mill miller grinds 6.8 kg of flour an hour, as anywhere",
		near(float(a_hand.get("bread", 0.0)), 7.0) and near(float(a_hand.get("flour", 0.0)), 6.8, 0.02), str(a_hand))
	var rifle_iz: Dictionary = KTownLines.place(reg, at, [["rifle", 2, "gun_works", "water"]])
	ok("esper (neg): Iziz cannot run the Republic's gun works to make rifles",
		not (rifle_iz["refused"] as Array).is_empty(), str(rifle_iz["refused"]))


## Gihon's works (gihon/gh_works.gd LINES): every line passes the Xanadu Sultanate's gate, every good is kept, priced
## and weighed, and foreign cultural monopolies (Laitwal's moonglass kiln) are refused under Xanadu
func _gihon(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://gihon/gh_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("gihon: its Mint, fishery, bakery, forge and looms pass Xanadu's gate, every good priced and weighed", bad.is_empty(), str(bad))
	ok("gihon: a water-driven Mint press hand strikes 2.58 kg of coin an hour and a baker bakes 7.0 kg of bread",
		near(float(a_hand.get("coin", 0.0)), 2.58, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var moon_gh: Dictionary = KTownLines.place(reg, at, [["moonglass", 2, "moonglass_kiln", "hand"]])
	ok("gihon (neg): Xanadu's Mint cannot fire Laitwal's moonglass (imports it from Lightwall)",
		not (moon_gh["refused"] as Array).is_empty(), str(moon_gh["refused"]))


## Qiblai's works (qiblai/qb_works.gd LINES): Saffron Spoke printing, bakeries, chandleries, goldsmiths, looms and potteries
## pass Qiblai's gate, West Oilfield pumpjacks & refinery pass Yuni's gate, and Qiblai's own polity is refused deep_drilling / chemistry_3
func _qiblai(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://qiblai/qb_works.gd") as GDScript).get_script_constant_map()
	var at_qb := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var at_yu := {"region": w["POLITY_YUNI"], "techs": reg.call("techs", w["POLITY_YUNI"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var at: Dictionary = at_yu if key.begins_with("yuni_") else at_qb
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("qiblai: its mandala works pass Qiblai's gate and West Oilfield passes Yuni's gate, every good priced and weighed", bad.is_empty(), str(bad))
	ok("qiblai: a Saffron Spoke press hand prints 0.167 kg of books an hour and a baker bakes 7.0 kg of bread",
		near(float(a_hand.get("books", 0.0)), 60.0 / 360.0, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var oil_qb: Dictionary = KTownLines.place(reg, at_qb, w["LINES"]["yuni_oil_well"], w["NAMES"])
	var ref_qb: Dictionary = KTownLines.place(reg, at_qb, w["LINES"]["yuni_refinery"], w["NAMES"])
	ok("qiblai (neg): Qiblai without Yuni deep_drilling and chemistry_3 cannot drill or refine West Oilfield crude",
		not (oil_qb["refused"] as Array).is_empty() and not (ref_qb["refused"] as Array).is_empty(),
		"%s / %s" % [str(oil_qb["refused"]), str(ref_qb["refused"])])


## Lightwall's works (lightwall/lw_works.gd LINES): opal adits, moonglass kilns, crown panes, water-driven lens/gem lapidary,
## bench farms, bakeries, forges and Sinter Lake fishery pass Laitwal's gate, and moonglass is refused outside Laitwal
func _lightwall(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://lightwall/lw_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("lightwall: its opal adits, moonglass kilns, lapidary wheels, farms and fishery pass Laitwal's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("lightwall: a Glazier miner cuts 0.1 kg of opal an hour and a baker bakes 7.0 kg of bread",
		near(float(a_hand.get("opal", 0.0)), 0.1, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var moon_xa: Dictionary = KTownLines.place(reg, {"region": "xanadu", "techs": reg.call("techs", "xanadu")}, [["moonglass", 2, "moonglass_kiln", "hand"]])
	ok("lightwall (neg): Xanadu outside Laitwal is refused culturally exclusive moonglass firing",
		not (moon_xa["refused"] as Array).is_empty(), str(moon_xa["refused"]))


## Strongbow's works (strongbow/sb_works.gd LINES): hull salvage breakers, scrap-iron bloomeries, tool forges, cooperages,
## joineries, ring farms, bakeries and dye vats pass Xanadu's gate, and foreign gun works are refused
func _strongbow(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://strongbow/sb_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("strongbow: its salvage breakers, guild foundries, ring farms and bakeries pass Xanadu's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("strongbow: a salvage breaker cuts 1.0 kg of scrap an hour and a baker bakes 7.0 kg of bread",
		near(float(a_hand.get("scrap", 0.0)), 1.0, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var rifle_sb: Dictionary = KTownLines.place(reg, at, [["rifle", 2, "gun_works", "water"]])
	ok("strongbow (neg): Strongbow cannot run the Iron Republic's gun works",
		not (rifle_sb["refused"] as Array).is_empty(), str(rifle_sb["refused"]))


## East Coil Lizardman towns (lizardmen/lz_works.gd LINES — Tuatara & Komodo): non-ferrous copper/tin/bronze,
## solar salt pans, shore weirs, grain/orchard terraces, reed mats, cordage and tar-poultice pass `lizardmen`'s gate,
## while ferrous `metal_2` bloomery iron smelting is refused
func _lizardmen(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://lizardmen/lz_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("lizardmen (tuatara & komodo): non-ferrous bronze, copper/tin diggings, shore weirs, salt pans and bakehouses pass Lizardmen's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("lizardmen: a bronze smith forges tools and a bakehouse hand bakes 7.0 kg of bread an hour",
		float(a_hand.get("tools", 0.0)) > 0.05 and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var iron_lz: Dictionary = KTownLines.place(reg, at, [["iron", 2, "bloomery", "hand"]])
	ok("lizardmen (neg): non-ferrous Lizardmen (`metal: 1`) are refused `metal_2` ferrous bloomery iron smelting",
		not (iron_lz["refused"] as Array).is_empty(), str(iron_lz["refused"]))


## Lower Lake towns & pueblos (xanadu/xa_lower_lake_works.gd LINES — Shel-Hīru, Shāh-Isṭabal, Krimsan-Grōbh & shore villages):
## lacquer tapping/refining/lacquerware (`lacquerware_vale`), royal stud fodder & dairy, glyptodont harness & farriery,
## cacao garden, reed mats, shore fisheries and bakehouses pass `xanadu`'s gate, while non-vale polities are refused `lacquer_yard`
func _lower_lake(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://xanadu/xa_lower_lake_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("lower lake (shel-hiru, shah-istabal, krimsan-grobh): lacquerware, royal stud dairy, glyptodont tack, fishery and bakehouses pass Xanadu's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("lower lake: Krimsan-Grobh lacquer room crafts lacquerware and shore bakehouses bake 7.0 kg of bread an hour",
		float(a_hand.get("lacquerware", 0.0)) > 0.02 and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02), str(a_hand))
	var lac_gu: Dictionary = KTownLines.place(reg, {"region": "guari", "techs": reg.call("techs", "guari")}, w["LINES"]["lacquer_yard"], w["NAMES"])
	ok("lower lake (neg): Guari without `lacquerware_vale` is refused Krimsan-Grobh's lacquer room",
		not (lac_gu["refused"] as Array).is_empty(), str(lac_gu["refused"]))


## Thalaba & the Dalab Trade Mission Bio-Hub (thalaba_dalab/td_works.gd LINES — dual-polity `xanadu` + `dalab`):
## Salphar sulfur calcaroni, threshing floors, spring orchards, Rare Devisers' instruments hall & bakehouses pass `xanadu`'s gate,
## while the East Bench Dalab Bio-Hub's `biogel` -> `inferior-biogel`, `genecraft`, `poultice` -> `medicine` & `herbs` pass `dalab`'s gate
func _thalaba_dalab(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://thalaba_dalab/td_works.gd") as GDScript).get_script_constant_map()
	var at_xa := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var at_dl := {"region": w["POLITY_DALAB"], "techs": reg.call("techs", w["POLITY_DALAB"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var at: Dictionary = at_dl if key.begins_with("dalab_") else at_xa
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("thalaba & dalab bio-hub: dual-polity Xanadu + Dalab lines pass their gates, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("thalaba & dalab bio-hub: Dalab vat ferments inferior-biogel, Salphar cuts sulfur, and Rare Devisers craft instruments",
		float(a_hand.get("inferior-biogel", 0.0)) > 0.01 and float(a_hand.get("sulfur", 0.0)) > 0.5 and float(a_hand.get("instruments", 0.0)) > 0.01,
		str(a_hand))
	var vat_xa: Dictionary = KTownLines.place(reg, at_xa, w["LINES"]["dalab_biogel_vat"], w["NAMES"])
	ok("thalaba & dalab bio-hub (neg): Xanadu without Dalab `flesh_shaping` is refused the Biogel Vat Hall",
		not (vat_xa["refused"] as Array).is_empty(), str(vat_xa["refused"]))


## Darling's works (kyrene_fall/kf_darling_works.gd LINES — Kyrene's Fall Yuni scrap town):
## irrigated End-Cap Hulk grain & sweet-potato terraces, bakehouses, Breakers' Yard hull salvage & scrap-iron bloomeries,
## tool smithies, pottery and candle works pass `yuni`'s gate, while Dalab `flesh_shaping` biogel vats are refused
func _darling(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://kyrene_fall/kf_darling_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("darling: its hulk irrigated terraces, breakers' salvage, smithies and bakehouses pass Yuni's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("darling: a hulk terrace hand grows 1.0 kg of grain, a breaker cuts 1.0 kg of scrap, and a baker bakes 7.0 kg of bread an hour",
		near(float(a_hand.get("grain", 0.0)), 1.0, 0.02) and near(float(a_hand.get("scrap", 0.0)), 1.0, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02),
		str(a_hand))
	var vat_yu: Dictionary = KTownLines.place(reg, at, [["biogel", 2, "biogel_vat", "hand"]], w["NAMES"])
	ok("darling (neg): Yuni without Dalab `flesh_shaping` is refused a Biogel Vat",
		not (vat_yu["refused"] as Array).is_empty(), str(vat_yu["refused"]))


## Guari's works (guari/gu_works.gd LINES — Capital of Tiguantin on the Eastern Highlands Puna):
## snowpotato & quinoa puna terraces, cancha bakehouses, backstrap weavers & yungas dye vats, royal silver parting & silverwork,
## blowpipe copper/bronze foundries, tool smithies, kaolin potters and apothecaries pass `guari`'s gate, while Iron Republic gun works are refused
func _guari(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://guari/gu_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	var a_hand := {}
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				a_hand[g] = float(ln["rc"]["out"][g]) * float(ln["nominal"]) / float(ln["posts"])
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("guari: its puna terraces, backstrap looms, silver assay, blowpipe bronze foundries and potters pass Guari's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	ok("guari: a puna terrace grows 2.86 kg snowpotato & 1.0 kg grain/h, a silversmith crafts 0.005 kg silverwork/h, and a baker bakes 7.0 kg bread/h",
		near(float(a_hand.get("snowpotato", 0.0)), 20.0 / 7.0, 0.02) and near(float(a_hand.get("grain", 0.0)), 1.0, 0.02) and near(float(a_hand.get("silverwork", 0.0)), 0.005, 0.02) and near(float(a_hand.get("bread", 0.0)), 7.0, 0.02),
		str(a_hand))
	var rifle_gu: Dictionary = KTownLines.place(reg, at, [["rifle", 2, "gun_works", "water"]], w["NAMES"])
	ok("guari (neg): Guari is refused the Iron Republic's gun works",
		not (rifle_gu["refused"] as Array).is_empty(), str(rifle_gu["refused"]))


## Upper Lake towns, islands & Pher ring settlements (xanadu/xa_upper_lake_works.gd LINES):
## all 19 comparative-advantage lines pass Xanadu's gate, every good is priced & weighed, while Beast Riders' `dyed_silk` is refused
func _upper_lake(reg: RefCounted) -> void:
	var w: Dictionary = (load("res://xanadu/xa_upper_lake_works.gd") as GDScript).get_script_constant_map()
	var at := {"region": w["POLITY"], "techs": reg.call("techs", w["POLITY"])}
	var bad: Array = []
	for key: String in w["LINES"]:
		var got: Dictionary = KTownLines.place(reg, at, w["LINES"][key], w["NAMES"])
		bad.append_array(got["refused"])
		for ln: Dictionary in got["lines"]:
			for g: String in (ln["rc"]["out"] as Dictionary):
				if not (w["GOODS"] as Array).has(g) or not (w["PRICE"] as Dictionary).has(g) or not (w["KG_M3"] as Dictionary).has(g):
					bad.append("%s makes %s" % [key, g])
			for i: String in (ln["rc"]["in"] as Dictionary):
				if i != "water" and not Array(i.split("|")).any(func(x: String) -> bool:
						return (w["GOODS"] as Array).has(x) and (w["PRICE"] as Dictionary).has(x) and (w["KG_M3"] as Dictionary).has(x)):
					bad.append("%s takes %s" % [key, i])
	ok("upper lake: Pher, 20 shore towns, 7 islands & 6 Pher ring lines pass Xanadu's gate, every good priced and weighed",
		bad.is_empty(), str(bad))
	var ds_neg: Dictionary = KTownLines.place(reg, at, [["dyed_silk", 2, "dye_vat", "hand"]], w["NAMES"])
	ok("upper lake (neg): Xanadu is refused the Beast Riders' `dyed_silk`",
		not (ds_neg["refused"] as Array).is_empty(), str(ds_neg["refused"]))


func _initialize() -> void:
	var reg: RefCounted = KTownRegistry.shared()
	_loj_twenny(reg)
	_kautoa(reg)
	_girder(reg)
	_mavs_refuge(reg)
	_skywatch(reg)
	_esper(reg)
	_battered_port(reg)
	_gihon(reg)
	_qiblai(reg)
	_lightwall(reg)
	_strongbow(reg)
	_lizardmen(reg)
	_lower_lake(reg)
	_thalaba_dalab(reg)
	_darling(reg)
	_guari(reg)
	_upper_lake(reg)
	ok("registry: read", bool(reg.get("ok")) and (reg.get("recipes") as Dictionary).size() >= 180 and (reg.get("polities") as Dictionary).size() >= 42)
	var bad: Array = reg.call("check")
	ok("registry: its own checks pass (ids, loops, held techs, mass, inputs)", bad.is_empty(), "%d: %s" % [bad.size(), str(bad.slice(0, 8))])
	# a broken copy fails each check (the negatives)
	var broken: RefCounted = KTownRegistry.load_from(KTownRegistry.PATH)
	(broken.get("recipes") as Dictionary)["bad_mass"] = {"id": "bad_mass", "in": {"salt": 1.0}, "out": {"salt": 2.0}, "tech": "no_such_tech", "equipment": ["no_station"], "culture_tech": []}
	(broken.get("recipes") as Dictionary)["bad_input"] = {"id": "bad_input", "in": {"unobtainium": 1.0}, "out": {"x": 0.5}, "tech": "", "equipment": [], "culture_tech": []}
	(broken.get("techs_by_id") as Dictionary)["loop_a"] = {"id": "loop_a", "kind": "general", "family": "x", "level": 9, "needs": ["loop_b"]}
	(broken.get("techs_by_id") as Dictionary)["loop_b"] = {"id": "loop_b", "kind": "general", "family": "x", "level": 9, "needs": ["loop_a"]}
	var bt: String = str(broken.call("check"))
	ok("registry (neg): a missing tech, a missing station, made mass, an unmade input and a loop are each caught",
		"no tech no_such_tech" in bt and "no station no_station" in bt and "makes mass" in bt and "neither made nor gathered" in bt and "prerequisite loop" in bt, bt.left(300))
	# the polities' techs
	var rep: Array = reg.call("techs", "iron_republic")
	ok("techs: a level expands to every level under it, with its cultural techs", "arms_1" in rep and "arms_4" in rep and "gun_works" in rep)
	var kor: Array = reg.call("techs", "korona")
	ok("techs (neg): the Korona tribes at arms 1 hold neither arms_3 nor the gun works", "arms_1" in kor and not ("arms_3" in kor) and not ("gun_works" in kor))
	# the gate
	var rifle: Dictionary = reg.call("recipe", "rifle")
	var musket: Dictionary = reg.call("recipe", "musket")
	var gw: Dictionary = reg.call("station_at", "gun_works", "water")
	ok("gate: the Republic's gun works makes rifles", KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": gw}) == "")
	ok("gate (neg): the Korona cannot make a musket (tech)", KTownWork.can_make(musket, {"techs": kor, "station": reg.call("station_at", "gunsmith")}) == "tech")
	var iz: Array = reg.call("techs", "iziz")
	var iz_ok: bool = "arms_4" in iz
	ok("gate (neg): arms_4 without the Republic's cultural tech is refused (culture_tech)", not iz_ok or KTownWork.can_make(rifle, {"techs": iz, "station": gw}) == "culture_tech")
	var why_w := KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": reg.call("station_at", "gunsmith")})
	ok("gate (neg): a rifle at a gunsmith's bench is refused (workshop)", why_w == "workshop", why_w)
	var why_t := KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": reg.call("station_at", "gun_works", "water", 3)})
	ok("gate (neg): a station too low a tier is refused", why_t == "tier", why_t)
	var lac: Dictionary = reg.call("recipe", "lacquersap")
	ok("gate: a regional product is made in any of its regions", KTownWork.can_make(lac, {"region": "eternal_state", "techs": reg.call("techs", "eternal_state") + (lac.get("culture_tech", []) as Array) + [str(lac.get("tech", ""))], "station": {"equipment": lac["equipment"], "tier": 9, "culture_tech": str((lac.get("culture_tech", []) as Array)[0]) if not (lac.get("culture_tech", []) as Array).is_empty() else ""}}) == "")
	ok("gate (neg): ... and refused outside them (region)", KTownWork.can_make(lac, {"region": "korona", "techs": [], "station": {}}) == "region")
	var flour: Dictionary = reg.call("recipe", "flour")
	ok("gate: a geared mill serves the quern's recipe", KTownWork.can_make(flour, {"techs": reg.call("techs", "xanadu"), "station": reg.call("station_at", "grain_mill", "water")}) == "")
	ok("gate (neg): a loom does not (equipment)", KTownWork.can_make(flour, {"techs": reg.call("techs", "xanadu"), "station": reg.call("station_at", "loom")}) == "equipment")
	# section 3.2's worked rates
	ok("rate: flour, hand quern by hand 2.5 kg/h", near(kg_h(reg, "flour", "quern", "hand"), 2.5), str(kg_h(reg, "flour", "quern", "hand")))
	ok("rate: flour, geared mill by wind 10.4, water 14.8, electric 22.1", near(kg_h(reg, "flour", "grain_mill", "wind"), 10.4) and near(kg_h(reg, "flour", "grain_mill", "water"), 14.8)
		and near(kg_h(reg, "flour", "grain_mill", "electric"), 22.1), "%.2f %.2f %.2f" % [kg_h(reg, "flour", "grain_mill", "wind"), kg_h(reg, "flour", "grain_mill", "water"), kg_h(reg, "flour", "grain_mill", "electric")])
	ok("rate: yarn, spindle 0.0833, wheel 0.25", near(kg_h(reg, "yarn", "spindle", "hand"), 0.0833) and near(kg_h(reg, "yarn", "spinning_wheel", "hand"), 0.25))
	ok("rate: a rifle at the gun works by water 0.161", near(kg_h(reg, "rifle", "gun_works", "water"), 0.161), str(kg_h(reg, "rifle", "gun_works", "water")))
	# skill, tool, light, mods
	var dark := {"space": {"indoor": true, "windows": 0, "light": false, "night": true}}
	ok("light: fine work unlit at .4, general at .7", near(kg_h(reg, "yarn", "spindle", "hand", dark) / kg_h(reg, "yarn", "spindle", "hand"), 0.4)
		and near(kg_h(reg, "flour", "quern", "hand", dark) / kg_h(reg, "flour", "quern", "hand"), 0.7))
	var nv := dark.duplicate()
	nv["worker"] = {"skill": {"tailoring": 50.0}, "mods": ["night_vision"]}
	ok("light (neg): night vision waives the dark", near(kg_h(reg, "yarn", "spindle", "hand", nv), kg_h(reg, "yarn", "spindle", "hand")))
	var master := {"worker": {"skill": {"cooking": 100.0}, "tool": "fine"}}
	ok("skill and tool: a master with fine tools works 1.4 x 1.1", near(kg_h(reg, "flour", "quern", "hand", master) / kg_h(reg, "flour", "quern", "hand"), 1.54))
	# neutral: nothing moves for a town not on the registry
	ok("neutral (neg): the NEUTRAL table leaves a registry recipe at 1", near(KTownWork.work_factor({"recipe": flour, "worker": {"skill": {"cooking": 10.0}}, "station": {"power": "water"}}), 1.0))
	# the crew and either-or inputs
	var crew := KTownWork.crew_factor(flour, [{"skill": {"cooking": 50.0}}, {"skill": {"cooking": 100.0}}], reg.call("station_at", "quern"), {}, reg.call("table"))
	ok("crew: the factors of the hands present summed", near(crew, 2.4), str(crew))
	var picked := KTownWork.pick_inputs({"wool|cotton": 1.4, "salt": 0.1}, {"wool": 2.0, "cotton": 9.0})
	ok("inputs: an either-or input takes the one most in stock", near(float(picked.get("cotton", 0.0)), 1.4) and not picked.has("wool") and near(float(picked["salt"]), 0.1))
	# the hold (TECH-TREE 6.3 item 6): leather waits 720 h in the vat, bread 3 h; a recipe with no hold books at once
	var leather: Dictionary = reg.call("recipe", "leather")
	var vat: Array = []
	var now_out := KTownWork.hold_start(vat, leather, 2.0, 100.0)
	ok("hold: a batch started waits (nothing booked now), one record on the place's list", now_out.is_empty() and vat.size() == 1)
	var hv := KTownWork.hold_held(vat, {"leather": 500.0})
	ok("hold: the waiting output fills the vessel (kg and m3)", near(hv.x, 2.0) and near(hv.y, 0.004), str(hv))
	var early := KTownWork.hold_due(vat, 100.0 + 719.0)
	ok("hold (neg): nothing is due an hour before hold_h is out, and the list keeps it", early.is_empty() and vat.size() == 1)
	var due := KTownWork.hold_due(vat, 100.0 + 720.0)
	ok("hold: at hold_h the output comes due and leaves the list", near(float(due.get("leather", 0.0)), 2.0) and vat.is_empty(), str(due))
	var mill: Array = []
	var fl_out := KTownWork.hold_start(mill, flour, 3.0, 5.0)
	ok("hold (neg): a recipe with no hold_h books its output at once and holds nothing", near(float(fl_out.get("flour", 0.0)), 3.0) and mill.is_empty())
	var oven: Array = []
	KTownWork.hold_start(oven, reg.call("recipe", "bread"), 1.0, 10.0)
	KTownWork.hold_start(oven, reg.call("recipe", "bread"), 1.0, 11.0)
	var d1 := KTownWork.hold_due(oven, 13.0)
	ok("hold: of two loaves' batches only the one due comes out (bread 3 h)", near(float(d1.get("bread", 0.0)), 1.4) and oven.size() == 1, str(d1))
	ok("registry: dates_grove is a field recipe (estimate)", str((reg.call("recipe", "dates_grove") as Dictionary).get("basis", "")) == "estimate"
		and "field" in ((reg.call("recipe", "dates_grove") as Dictionary).get("equipment", []) as Array))
	_fifth_check(reg)
	_lines(reg)
	print("ktown_registry: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


## a works' lines as a town runs them (KTownLines: Erewhon, Longsong)
func _lines(reg: RefCounted) -> void:
	var order: Array = reg.call("techs", "order")
	var at := {"region": "order", "techs": order}
	var got: Dictionary = KTownLines.place(reg, at, [["books_print", 2, "print_press", "hand", {"books": "sutras"}], ["books_scribe", 1, "scribe_desk", "hand", {"books": "chronicles"}]],
		{"paper": "bark_paper", "ink": "pine_ink"})
	var rc0: Dictionary = got["lines"][0]["rc"]
	ok("lines: a town's own names stand for the registry's goods, the kilos and minutes unchanged", (rc0["in"] as Dictionary).has("bark_paper") and (rc0["out"] as Dictionary).has("sutras")
		and near(float(rc0["in"]["bark_paper"]), 1.05) and near(float(rc0["min"]), 360.0), str(rc0["in"]))
	ok("lines (neg): the registry's own record keeps its names", ((reg.call("recipe", "books_print") as Dictionary)["out"] as Dictionary).has("books"))
	var no: Dictionary = KTownLines.place(reg, {"region": "korona", "techs": reg.call("techs", "korona")}, [["relic_seals", 1, "goldsmith_bench", "hand"], ["no_such", 1, "field", "hand"]])
	ok("lines (neg): the Order's seals are refused outside the Order, and an unknown recipe", (no["lines"] as Array).is_empty() and (no["refused"] as Array) == ["relic_seals:region", "no_such:recipe"], str(no["refused"]))
	ok("lines: three hands go two to the presses, one to the desk; one hand to one line", KTownLines.split(3, got["lines"]) == [2, 1] and KTownLines.split(1, got["lines"]) == [1, 0])
	var dens := {"bark_paper": 550.0, "pine_ink": 1080.0, "cloth": 300.0, "sutras": 550.0, "chronicles": 550.0}
	var house := {"stock": {"bark_paper": 10.0, "pine_ink": 1.0, "cloth": 1.0}, "hold": [], "lines": got["lines"], "cap_kg": 100.0, "cap_m3": 1.0}
	var o := {"now_h": 8.0, "table": reg.call("table"), "dens": dens, "space": {"indoor": true, "windows": 1, "light": true, "night": false}}
	var r: Dictionary = KTownLines.run(house, 3, o)
	var printed := 2.0 / 6.0
	ok("lines: an hour's work takes its paper now; the scribe's page is out, the printed sheets wait to dry", near(float(r["used"]["bark_paper"]), 1.05 * (printed + 1.0 / 80.0))
		and near(float(r["made"].get("chronicles", 0.0)), 1.0 / 80.0) and not (r["made"] as Dictionary).has("sutras") and (house["hold"] as Array).size() == 1, str(r))
	o["now_h"] = 8.25
	o["dt_h"] = 0.25
	KTownLines.run(house, 3, o)
	ok("lines: batches started within half an hour wait as one", (house["hold"] as Array).size() == 1 and near(float(house["hold"][0]["out"]["sutras"]), printed * 1.25), str(house["hold"]))
	var due: Dictionary = KTownLines.come_due(house, 32.1)
	ok("lines: they come due a day later, into the stock", near(float(due.get("sutras", 0.0)), printed * 1.25) and near(float(house["stock"]["sutras"]), printed * 1.25) and (house["hold"] as Array).is_empty(), str(due))
	var bare := {"stock": {"bark_paper": 0.1, "pine_ink": 1.0, "cloth": 1.0}, "hold": [], "lines": got["lines"], "cap_kg": 100.0, "cap_m3": 1.0}
	var short := {}
	r = KTownLines.run(bare, 2, {"now_h": 8.0, "table": reg.call("table"), "dens": dens, "short": short})
	ok("lines (neg): with a tenth of a kilo of paper, no more is used than there is, and the want is written down", float(r["used"]["bark_paper"]) <= 0.1 + 1e-9
		and float(bare["stock"]["bark_paper"]) >= 0.0 and float(short.get("bark_paper", 0.0)) > 0.0, "%s short %s" % [r["used"], short])
	var spring: Dictionary = KTownLines.place(reg, at, [["orchard", 4, "field", "hand"]])
	var shed := {"stock": {}, "hold": [], "lines": spring["lines"], "cap_kg": 5.0, "cap_m3": 1.0}
	r = KTownLines.run(shed, 4, {"now_h": 8.0, "table": reg.call("table"), "dens": {}})
	ok("lines (neg): a full shed stops the pickers", near(float(shed["stock"].get("fruit", 0.0)), 5.0) and bool(r["full"]), str(shed["stock"]))
	r = KTownLines.run({"stock": {}, "hold": [], "lines": spring["lines"], "cap_kg": 500.0, "cap_m3": 5.0}, 4, {"now_h": 8.0, "table": reg.call("table"), "dens": {}, "left": {"fruit": 2.0}})
	ok("lines (neg): ... and so does what the town may still make", near(float(r["made"].get("fruit", 0.0)), 2.0), str(r["made"]))


## TECH-TREE 6.4 fifth check: no town file may state its own production rate or time for something the registry has a recipe for
func _fifth_check(reg: RefCounted) -> void:
	var town_bad: Array = reg.call("check_town_files", TOWN_WORKS_FILES)
	ok("fifth check: no migrated town file states its own production rate or time for a registry recipe",
		town_bad.is_empty(), str(town_bad))
	var allowed_water: Array = reg.call("check_town_source", "res://fake/cistern_ok.gd",
		"func f() -> Dictionary:\n\treturn KTownWork.recipe(\"lt.cistern\", {}, {\"water\": 15.0}, 60.0)\n")
	ok("fifth check: a gathered non-recipe draw (water cistern) is allowed",
		allowed_water.is_empty(), str(allowed_water))
	var bad_rate: Array = reg.call("check_town_source", "res://fake/bad_rate.gd",
		"const WORKS := {\"bakery\": {\"in\": {\"flour\": 1.0}, \"out\": {\"bread\": 7.0}, \"per_hr\": 1.0}}\n")
	var bad_time: Array = reg.call("check_town_source", "res://fake/bad_time.gd",
		"const WORKS := {\"mill\": {\"in\": {\"grain\": 1.0}, \"out\": {\"flour\": 1.0}, \"min\": 15.0}}\n")
	var bad_call: Array = reg.call("check_town_source", "res://fake/bad_call.gd",
		"var r := KTownWork.recipe(\"forge\", {\"iron\": 1.2}, {\"tools\": 1.0}, 60.0)\n")
	var bad_alias: Array = reg.call("check_town_source", "res://fake/bad_alias.gd",
		"const NAMES := {\"paper\": \"bark_paper\"}\nconst W := {\"press\": {\"prod_good\": \"bark_paper\", \"rate_kg_hr\": 2.5}}\n")
	ok("fifth check (neg): a town file stating its own rate, time, KTownWork.recipe or aliased good rate fails",
		not bad_rate.is_empty() and not bad_time.is_empty() and not bad_call.is_empty() and not bad_alias.is_empty(),
		"%s | %s | %s | %s" % [str(bad_rate), str(bad_time), str(bad_call), str(bad_alias)])
