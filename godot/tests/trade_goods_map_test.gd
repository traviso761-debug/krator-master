extends SceneTree
## Every trade good resolves to a cargo prop (KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP), headless:
##   <godot> --headless --path godot --script res://tests/trade_goods_map_test.gd
## The goods are openworld/trade-gemini.json's `per_good` (118) and the sim's `cookingoil` and `petroleum`. Each must draw
## a trade .glb (its own, or its generic container while its own is not built), never the grey compound placeholder; the
## goods godot/tools/build_trade_goods_wave.py builds must have their own, on the ground with their sockets; and the oils
## stay two goods: petroleum (and the table's `oil`) the naphtha drum, cooking oil the jar crate. Negatives must fail.
const WAVE_PY := "tools/build_trade_goods_wave.py"
const BATCH_PY := ["tools/trade_goods_t2.py", "tools/trade_goods_t3.py", "tools/trade_goods_t4.py", "tools/trade_goods_t5.py", "tools/trade_goods_t6.py", "tools/trade_goods_t7.py"]
## goods of core/region/data/xan-tune.js that the continental table does not list (godot/tools/trade_goods_t5.py; tools and
## powder: trade_goods_t6.py, the Rift war's cargo)
const REGION_GOODS := ["brocade", "coin", "saffron", "opal", "moonglass", "cacaocake", "wheels", "goldore", "honey", "wax", "latex", "tools", "powder"]
const SOCKETS := ["Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"]
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var M: Dictionary = KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP
	var cat := KratorItemCatalog.shared()
	# 1. the canonical goods, all mapped
	var tg_path := ProjectSettings.globalize_path("res://").path_join("../openworld/trade-gemini.json").simplify_path()
	var tg: Variant = JSON.parse_string(FileAccess.get_file_as_string(tg_path))
	var per: Dictionary = (tg as Dictionary).get("per_good", {}) if tg is Dictionary else {}
	ok("openworld/trade-gemini.json read: 118 goods", per.size() == 118, "%d" % per.size())
	var unmapped: Array = []
	for g: String in per:
		if not M.has(g):
			unmapped.append(g)
	for g: String in ["cookingoil", "petroleum"]:
		if not M.has(g):
			unmapped.append(g)
	ok("every canonical good and the two oils is in the map", unmapped.is_empty(), ", ".join(unmapped))
	var stray: Array = []
	for g: String in M:
		# the oils, the lacquer chain (lacquersap, lacquer, lacquerware: gemini/lacquerware, xan-tune) and the Xanadu
		# sphere's goods (xan-tune T.goods, batch T5) are region-sim goods
		if not per.has(g) and not (g in ["cookingoil", "petroleum", "lacquersap", "lacquer", "lacquerware"] + REGION_GOODS):
			stray.append(g)
	ok("the map names no good the table does not", stray.is_empty(), ", ".join(stray))
	# 2. each draws a trade .glb, own or fallback; none the placeholder
	var placeholder: Array = []
	var own := 0
	var falling: Array = []
	for g: String in M:
		var pid := KratorItemCatalog.good_prop_id(g)
		if not KratorItemCatalog.has_trade_glb(pid):
			placeholder.append("%s -> %s (no glb)" % [g, pid])
			continue
		var n := cat.instantiate_good(g)
		if n == null or cat.get_item_source_kind(pid) != "trade_glb" or n.get_child_count() == 0:
			placeholder.append("%s -> %s (%s)" % [g, pid, cat.get_item_source_kind(pid)])
		if n != null:
			n.free()
		if KratorItemCatalog.good_has_own_prop(g):
			own += 1
		else:
			falling.append(g)
	ok("every good draws a trade .glb (none the compound placeholder)", placeholder.is_empty(), "; ".join(placeholder.slice(0, 6)))
	print("  %d goods have their own prop; %d still drawn by a container: %s" % [own, falling.size(), ", ".join(falling)])
	ok("every good has its own prop: none falls back to a generic container", falling.is_empty(), ", ".join(falling))
	# 3. the wave's goods have their own prop, on the ground, centred, socketed
	var wave := _wave_goods()
	ok("the wave builder's goods read (%s and the batch modules)" % WAVE_PY, wave.size() >= 65, "%d" % wave.size())
	var long := _long_props()
	for g: String in wave:
		var want: String = wave[g]
		var e: Dictionary = M.get(g, {})
		ok("%s: mapped to the wave's prop %s" % [g, want], str(e.get("prop", "")) == want, str(e.get("prop", "")))
		ok("%s: has its own prop" % g, KratorItemCatalog.good_has_own_prop(g))
		var n := cat.instantiate_good(g, "none")
		if n == null:
			continue
		var b := KAncientLauncher.bounds(n)
		ok("%s: min y = 0 within 1 mm, centred within 2 mm" % g, absf(b.position.y) <= 0.001 and absf(b.get_center().x) <= 0.002 and absf(b.get_center().z) <= 0.002, "%s %s" % [b.position, b.get_center()])
		if long.has(want):
			var lim: Vector2 = long[want]
			ok("%s: a long good, within its own limits (%.2f m long, %.2f m tall)" % [g, lim.x, lim.y], maxf(b.size.x, b.size.z) <= lim.x + 0.005 and b.size.y <= lim.y + 0.005, str(b.size))
		else:
			ok("%s: within the cart-bed grid (0.32-0.62 x 0.22-0.52 m)" % g, maxf(b.size.x, b.size.z) <= 0.625 and maxf(b.size.x, b.size.z) >= 0.315 and b.size.y >= 0.215 and b.size.y <= 0.525, str(b.size))
		var miss: Array = []
		for s: String in SOCKETS:
			if n.get_node_or_null(s) == null:
				miss.append(s)
		ok("%s: its three packaging sockets" % g, miss.is_empty(), ", ".join(miss))
		n.free()
	# 4. the oils: two goods, two props
	ok("petroleum and the table's oil are the naphtha drum", KratorItemCatalog.good_prop_id("petroleum") == "petroleum_naphtha_drum" and KratorItemCatalog.good_prop_id("oil") == "petroleum_naphtha_drum")
	ok("cooking oil is its own prop, not the petroleum's", _oils_apart(KratorItemCatalog.good_prop_id("cookingoil"), KratorItemCatalog.good_prop_id("petroleum")), KratorItemCatalog.good_prop_id("cookingoil"))
	ok("NEG cooking oil drawn as the naphtha drum fails the oil check", not _oils_apart("petroleum_naphtha_drum", "petroleum_naphtha_drum"))
	ok("NEG cooking oil left on a fallback container fails the oil check", not _oils_apart("container_banded_barrel", "petroleum_naphtha_drum"))
	# 5. the gold (trade_goods_t7.py; settlements/xanadu/GOLD-PROPS-SCOPE.md 8 and the owner's answers): gold is bullion bars on
	# a tray, goldore the mill's sealed concentrate; the placer pouch and the raw ore sack stay drawn, each by its own id;
	# the gold leaf crate and the gold thread case are props, not goods: no good maps to them and they hold nothing
	ok("gold is the assay court's bars on a tray, a stack", _gold_ok(KratorItemCatalog.good_prop_id("gold"), cat.cargo_mode("gold")), "%s, %s" % [KratorItemCatalog.good_prop_id("gold"), cat.cargo_mode("gold")])
	ok("NEG gold drawn as the placer pouch fails the bullion check", not _gold_ok("placer_gold_pouch", "parcels"))
	var bar := cat.cargo_holds("gold")
	ok("a bar is 1 kg of fine gold (its volume x 19,300), 36 on a full tray", absf(float((bar["piece_kg"] as Array)[0]) - 1.0) < 0.01 and (bar["piece_kg"] as Array).size() == 36, "%s" % str(bar["unit_kg"]))
	ok("goldore is the mill's sealed concentrate sack", KratorItemCatalog.good_prop_id("goldore") == "xau_concentrate_sack_sealed", KratorItemCatalog.good_prop_id("goldore"))
	for tw: String in ["placer_gold_pouch", "gold_ore_sack", "xau_bullion_chest_sealed"]:
		var hk := float(cat.cargo_holds(tw)["unit_kg"])
		ok("%s drawn by its own id holds a real mass (%s)" % [tw, KratorItemCatalog.prop_good(tw)], KratorItemCatalog.has_trade_glb(tw) and hk > 0.0, "%.1f kg" % hk)
	ok("the sealed bullion chest holds its rated 40 bars", absf(float(cat.cargo_holds("xau_bullion_chest_sealed")["unit_kg"]) - 40.0) < 0.01)
	for pp: String in ["xau_gold_leaf_packet_crate", "xau_gold_thread_spool_case"]:
		ok("%s: drawn, but not cargo (no good maps it, it holds nothing)" % pp, KratorItemCatalog.has_trade_glb(pp) and KratorItemCatalog.prop_good(pp) == "" and float(cat.cargo_holds(pp)["unit_kg"]) <= 0.0)
	# negatives
	ok("NEG an id that is not a trade good resolves to nothing", KratorItemCatalog.good_prop_id("no_such_good") == "" and cat.instantiate_good("no_such_good") == null)
	var fb := ""
	for g: String in M:
		if (M[g] as Dictionary).has("fallback") and not KratorItemCatalog.good_has_own_prop(g):
			fb = g
			break
	ok("NEG a good whose own prop is not built yet is drawn by its container, and says so", fb == "" or (KratorItemCatalog.good_prop_id(fb) == str(M[fb]["fallback"]) and not KratorItemCatalog.good_has_own_prop(fb)), fb)
	KratorItemCatalog.clear_static_caches()
	print("trade_goods_map_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## gold's prop is the bullion stack, drawn as a stack (not dust in a pouch)
func _gold_ok(prop: String, mode: String) -> bool:
	return prop == "xau_bullion_bar_stack" and mode == "stack"


## cooking oil's prop is its own (built, not a container) and not the petroleum's
func _oils_apart(cooking: String, petrol: String) -> bool:
	return cooking != "" and cooking != petrol and not cooking.begins_with("container_") and KratorItemCatalog.has_trade_glb(cooking)


## the wave builder's GOODS table and each batch module's: {good: prop}
func _wave_goods() -> Dictionary:
	var out := {}
	var re := RegEx.new()
	re.compile("\"([a-z0-9-]+)\": \"([a-z0-9_]+)\"")
	for path: String in [WAVE_PY] + BATCH_PY:
		var body := _table(path, "GOODS")
		for mt: RegExMatch in re.search_all(body):
			out[mt.get_string(1)] = mt.get_string(2)
	return out


## the batch modules' LONG tables: {prop: Vector2(longest side, height)}
func _long_props() -> Dictionary:
	var out := {}
	var re := RegEx.new()
	re.compile("\"([a-z0-9_]+)\": \\(([0-9.]+), ([0-9.]+)\\)")
	for path: String in BATCH_PY:
		for mt: RegExMatch in re.search_all(_table(path, "LONG")):
			out[mt.get_string(1)] = Vector2(float(mt.get_string(2)), float(mt.get_string(3)))
	return out


## the text of a top-level `NAME... = {...}` table in a builder's source ("" if there is none)
func _table(path: String, name: String) -> String:
	var src := FileAccess.get_file_as_string("res://" + path)
	var re := RegEx.new()
	re.compile("(?m)^" + name + "\\b[^=\\n]*= \\{")
	var m := re.search(src)
	if m == null:
		return ""
	return src.substr(m.get_start(), src.find("
}", m.get_start()) - m.get_start())
