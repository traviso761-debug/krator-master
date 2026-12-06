extends SceneTree
## How an amount of a good is drawn and carried (KratorItemCatalog.instantiate_cargo, godot/krator/CARGO.md), headless:
##   <godot> --headless --path godot --script res://tests/cargo_amount_test.gd
## An amount is kilograms. A prop is never scaled to mean "less": parcels are counted whole, each holding what its room
## and strength allow; a stack lays its pieces by their mass; a store's bin stays and its heap stands lower. Nothing holds
## more than it physically can: a load past the bed is an overflow, reported. Each check has a negative that must fail.
var fails := 0
var passes := 0
var cat: KratorItemCatalog


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	cat = KratorItemCatalog.shared()
	# 1. the rules: the wave's stacks and store are read, their parts built; anything else is parcels
	for g: String in ["copper", "tin", "brick", "timber", "peat", "ship-timber", "sugar", "cheese", "ancient-alloys"]:
		ok("%s is drawn as a stack" % g, cat.cargo_mode(g) == "stack", cat.cargo_mode(g))
	for g: String in ["coal", "scrapgoods"]:
		ok("%s is drawn as a store (bin and heap)" % g, cat.cargo_mode(g) == "storage", cat.cargo_mode(g))
	for g: String in ["cookingoil", "petroleum", "gunpowder", "whiskey", "firearms", "no_such_good"]:
		ok("%s is drawn as parcels" % g, cat.cargo_mode(g) == "parcels", cat.cargo_mode(g))
	ok("NEG a stack rule whose parts are not built falls back to parcels",
		not KratorItemCatalog._cargo_parts_built({"mode": "stack", "pieces": ["no_such_piece"], "slots": [[0, 0, 0, 0, 0]]}))

	# 2. every good that is cargo has a density and a real holding; the goods that walk or float are not cargo
	var no_dens: Array = []
	var no_hold: Array = []
	var moving: Array = []
	for g: String in KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP:
		if KratorItemCatalog.good_moves(g) != "":
			moving.append(g)
			continue
		if cat.good_density(g) <= 0.0:
			no_dens.append(g)
		if float(cat.cargo_holds(g)["unit_kg"]) <= 0.0:
			no_hold.append(g)
	ok("every cargo good has a packed density", no_dens.is_empty(), str(no_dens))
	ok("every cargo good's prop holds a real mass", no_hold.is_empty(), "%d without: %s" % [no_hold.size(), str(no_hold)])
	ok("mounts walk and hulls float: not cargo", moving.has("mounts") and moving.has("ship-hulls") and moving.size() == 2, str(moving))
	var mv := cat.instantiate_cargo("mounts", 450.0)
	ok("instantiate_cargo refuses a good that walks (an error, nothing drawn)", str(mv.get_meta("cargo_error", "")) == "moves" and mv.get_child_count() == 0)
	mv.free()
	ok("NEG a prop with no rule and no spec holds nothing", float(cat.cargo_holds("no_such_good")["unit_kg"]) <= 0.0)

	# 3. parcels: whole, each holding its room x density (bounded by its strength), never smaller
	var oil_kg := float(cat.cargo_holds("cookingoil")["unit_kg"])
	ok("a cooking-oil jar crate holds its room of oil (0.026 m3 x 920 = 23.9 kg)", absf(oil_kg - 0.026 * 920.0) < 0.05, "%.2f kg" % oil_kg)
	var bed2 := {"bed": Vector2(1.1, 0.9), "layers": 2}
	var n := cat.instantiate_cargo("cookingoil", 0.0, "", bed2)
	ok("parcels: nothing for 0 kg", n.get_child_count() == 0, str(n.get_child_count()))
	var bed_kg := cat.cargo_bed_kg("cookingoil", bed2["bed"], 2)
	var prev := 0
	var mono := true
	var counted := true
	for i in 21:
		var kg := bed_kg * float(i) / 20.0
		cat.sync_cargo(n, kg)
		var u := int(n.get_meta("cargo_units"))
		mono = mono and u >= prev
		counted = counted and u == (0 if kg <= 1e-6 else ceili(kg / oil_kg - 1e-6))
		prev = u
	ok("parcels: as many crates as the kilograms fill, never fewer as the load grows", mono and counted and prev >= 4, "full bed %d crates, %.0f kg" % [prev, bed_kg])
	cat.sync_cargo(n, 0.5)
	ok("parcels: half a kilo is still one whole crate", n.get_child_count() == 1, str(n.get_child_count()))
	cat.sync_cargo(n, bed_kg)
	ok("parcels: every crate is full size", _all_unscaled(n), _scales(n))
	# 4. overflow: more than the bed takes is drawn as the bed full and reported, never squeezed in
	cat.sync_cargo(n, bed_kg * 3.0)
	var over := float(n.get_meta("cargo_overflow_kg"))
	ok("overflow: three bedfuls draw one and report two over", absf(over - 2.0 * bed_kg) < 0.01 and int(n.get_meta("cargo_units")) == prev,
		"%.1f kg over, %d crates" % [over, int(n.get_meta("cargo_units"))])
	cat.sync_cargo(n, bed_kg)
	ok("NEG a load the bed takes is no overflow", float(n.get_meta("cargo_overflow_kg")) < 1e-3)
	n.free()

	# 5. a stack: pieces laid by their mass; a full unit is the whole prop
	var full_prop := cat.instantiate_good("copper", "none")
	var full_b := KAncientLauncher.bounds(full_prop)
	full_prop.free()
	var cu_unit := float(cat.cargo_holds("copper")["unit_kg"])
	var cu_piece := float((cat.cargo_holds("copper")["piece_kg"] as Array)[0])
	ok("a copper oxhide ingot weighs its volume of copper (about 22 kg)", cu_piece > 18.0 and cu_piece < 30.0, "%.2f kg" % cu_piece)
	var st := cat.instantiate_cargo("copper", cu_unit, "none", {"bed": Vector2(0.6, 0.45)})
	var st_b := KAncientLauncher.bounds(st)
	ok("stack: one full pallet is the full prop (bounds within 1 cm)", int(st.get_meta("cargo_units")) == 1 and st_b.size.distance_to(full_b.size) < 0.01 and st_b.position.distance_to(full_b.position) < 0.01,
		"%s vs %s" % [st_b, full_b])
	ok("stack: its pieces are full size", _all_unscaled(st), _scales(st))
	st.free()
	var one := cat.instantiate_cargo("copper", 0.0, "none", {"bed": Vector2(0.6, 0.45)})
	var counts: Array = []
	for k in range(1, 7):
		cat.sync_cargo(one, cu_piece * float(k))
		counts.append(_pieces(one))
	ok("stack: each ingot's mass lays one more ingot (1..6)", counts == [1, 2, 3, 4, 5, 6], str(counts))
	cat.sync_cargo(one, cu_piece * 2.5)
	ok("stack: 2.5 ingots of copper lay three (goods are not cut)", _pieces(one) == 3, str(_pieces(one)))
	cat.sync_cargo(one, cu_piece)
	var h1 := KAncientLauncher.bounds(one).size.y
	cat.sync_cargo(one, cu_unit)
	var h6 := KAncientLauncher.bounds(one).size.y
	ok("stack: fewer ingots stand lower, the pallet the same", h1 < h6 - 0.1 and _all_unscaled(one), "%.3f vs %.3f" % [h1, h6])
	one.free()
	var br_unit := float(cat.cargo_holds("brick")["unit_kg"])
	var br_bed := {"bed": Vector2(1.0, 0.5)}
	var big := cat.instantiate_cargo("brick", 0.6 * br_unit, "none", br_bed)
	var laid_kg := _stack_kg("brick", big)
	ok("stack: 60% of a pallet of bricks is one pallet, its bricks just covering the mass", int(big.get_meta("cargo_units")) == 1 and laid_kg >= 0.6 * br_unit - 1e-3 and laid_kg - 0.6 * br_unit < 2.7,
		"%d units, %d bricks, %.1f of %.1f kg" % [int(big.get_meta("cargo_units")), _pieces(big), laid_kg, 0.6 * br_unit])
	big.free()

	# 6. a store: the bin holds its room of the good; it stays, the heap stands lower
	var coal_unit := float(cat.cargo_holds("coal")["unit_kg"])
	ok("a coal bin holds its room of coal, bounded by its strength", coal_unit > 10.0 and coal_unit <= 90.0 + 1e-3, "%.1f kg" % coal_unit)
	var co := cat.instantiate_cargo("coal", coal_unit * 0.5, "none", {"bed": Vector2(1.2, 1.0)})
	var heap := co.get_node_or_null("Unit_0/Heap") as Node3D
	ok("store: half a bin of coal is one bin, its heap at half", int(co.get_meta("cargo_units")) == 1 and heap != null and absf(heap.scale.y - 0.5) < 0.01,
		"%d %s" % [int(co.get_meta("cargo_units")), str(heap.scale) if heap != null else "no heap"])
	var bin_n := co.get_node("Unit_0").get_child(0) as Node3D
	ok("store: the bin is never scaled", bin_n.scale == Vector3.ONE, str(bin_n.scale))
	var heap_id := heap.get_instance_id() if heap != null else 0
	cat.sync_cargo(co, coal_unit * 0.8)
	var heap2 := co.get_node_or_null("Unit_0/Heap") as Node3D
	ok("store: a change within one bin moves the heap without a rebuild", heap2 != null and heap2.get_instance_id() == heap_id and heap2.scale.y > 0.75, str(heap2.scale) if heap2 != null else "")
	ok("store: the heap rises from the bin's floor, not the ground", heap2 != null and heap2.position.y >= 0.0)
	cat.sync_cargo(co, coal_unit * 1.5)
	ok("store: a bin and a half of coal is two bins (a bin never holds more)", int(co.get_meta("cargo_units")) == 2, str(int(co.get_meta("cargo_units"))))
	co.free()

	# 7. Skywatch: every good its carts haul fits the carts' drawn beds; a cart's load is bounded by what that bed takes
	var sw := SkywatchItemCatalog.new()
	var no_bed: Array = []
	var cart_bed: Dictionary = SkywatchSimLayer.CART_BED
	var hand_bed: Dictionary = SkywatchSimLayer.HANDCART_BED
	for g: String in SkywatchItemCatalog.ITEM_SPECS:
		var uk := SkywatchItemCatalog.get_item_unit_kg(g)
		var b_kg := sw.cargo_bed_kg(g, cart_bed["bed"], 1, float(cart_bed["height"]))
		if b_kg < uk - 1e-3:
			no_bed.append("%s (%.1f kg bed, %.1f kg unit)" % [g, b_kg, uk])
	ok("Skywatch: a cart's bed takes at least one unit of every good", no_bed.is_empty(), str(no_bed))
	var hand_kg := sw.cargo_bed_kg("rice", hand_bed["bed"], 1, float(hand_bed["height"]))
	var cart_kg := sw.cargo_bed_kg("rice", cart_bed["bed"], 1, float(cart_bed["height"]))
	ok("Skywatch: a hand cart's box takes less than a donkey cart's bed", hand_kg > 0.0 and hand_kg < cart_kg, "%.0f vs %.0f kg of rice" % [hand_kg, cart_kg])
	var by_vol := SkywatchSimLayer._cart_max_units_for_good("rice", SkywatchSimLayer.CART_CAP_M3, SkywatchSimLayer.CART_CAP_KG) * SkywatchItemCatalog.get_item_unit_kg("rice")
	print("      rice: the cart's volume and mass limits allow %.0f kg, its bed shows %.0f kg; the load is the lesser" % [by_vol, cart_kg])
	var deep := cat.cargo_bed_kg("cookingoil", cart_bed["bed"], 1, float(cart_bed["height"]))
	var flat := cat.cargo_bed_kg("cookingoil", cart_bed["bed"], 1)
	ok("a deep bed takes its parcels in layers; NEG one layer takes less", flat > 0.0 and deep >= 2.0 * flat, "%.0f vs %.0f kg of oil" % [deep, flat])
	sw = null

	# 8. a store's contents (storage containers): one sample per good, the same size whatever the amount
	cat.register_specs({"rice_sack": {"label": "Rice", "trade_glb": "rice_sack"}})
	var box := cat.instantiate_storage_container("slatted_crate", {"rice_sack": 1.0}, true)
	var s_small := _sample_scale(box, "rice_sack")
	cat.sync_container_contents(box, {"rice_sack": 1000.0}, true)
	var s_big := _sample_scale(box, "rice_sack")
	ok("container: a sample is the same size for 1 and 1000", s_small > 0.0 and absf(s_small - s_big) < 1e-4, "%.3f vs %.3f" % [s_small, s_big])
	box.free()
	var old_small := clampf(0.62 + log(1.0 + 1.0) * 0.09, 0.62, 0.96)
	var old_big := clampf(0.62 + log(1000.0 + 1.0) * 0.09, 0.62, 0.96)
	ok("NEG the old log-scaled sample shrank with the amount", absf(old_small - old_big) > 0.1, "%.3f vs %.3f" % [old_small, old_big])
	ok("NEG a shrunk parcel fails the full-size check", not _all_unscaled(_shrunk()))

	KratorItemCatalog.clear_static_caches()
	print("cargo_amount_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## every unit and part under `n` at scale 1 (a store's heap is the one thing allowed to change height)
func _all_unscaled(n: Node) -> bool:
	for c: Node in n.find_children("*", "Node3D", true, false):
		if c.name == "Heap" or c.get_parent().name == "Heap":
			continue
		if not (c as Node3D).scale.is_equal_approx(Vector3.ONE):
			return false
	return true


func _scales(n: Node) -> String:
	var out: Array = []
	for c: Node in n.get_children():
		out.append("%.2f" % (c as Node3D).scale.x)
	return ",".join(out)


## the pieces drawn in a stack (every unit's children but its base)
func _pieces(n: Node) -> int:
	var c := 0
	for u: Node in n.get_children():
		for p: Node in u.get_children():
			if not str(p.name).contains("__base"):
				c += 1
	return c


## the mass of the pieces drawn in a stack's first unit, from the rule's slots in fill order
func _stack_kg(good: String, n: Node) -> float:
	var pk: Array = cat.cargo_holds(good)["piece_kg"] as Array
	var tot := 0.0
	for k in _pieces(n):
		tot += float(pk[k])
	return tot


func _sample_scale(box: Node3D, gid: String) -> float:
	var contents := box.get_node_or_null("StoredContents")
	if contents == null:
		return -1.0
	for ch: Node in contents.get_children():
		if str(ch.get_meta("item_id", "")) == gid:
			return (ch as Node3D).scale.x
	return -1.0


func _shrunk() -> Node3D:
	var r := Node3D.new()
	var p := Node3D.new()
	p.scale = Vector3.ONE * 0.86
	r.add_child(p)
	return r
