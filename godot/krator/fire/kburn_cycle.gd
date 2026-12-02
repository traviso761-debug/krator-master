class_name KBurnCycle
extends Node3D
## The bloom after a fire, as plants (krator/fire/BURN-CYCLE.md, "The bloom's own plants"): the crater drylands' post-fire
## species, taken from the imported world by name (the page draws them in its bloom cells: fire lilies, fireweed, flame
## plumes, ash poppies, lupine, goldfields, the sword spire), seeded into the cells this world's fire burnt as each cell's
## bloom weight rises (KFIRE.stages(age).bloom), and gone again as the regrowth takes over. Where a plant comes up is a hash
## of the cell and the plant's index, so the same plants come up in the same places whatever the frame rate.
##
##   var bc := KBurnCycle.new(); add_child(bc); bc.setup(world_root, fire)
##   bc.step(dt)       (it refreshes itself a few times a second; cheap when nothing changed)

const BLOOM_KEYS := ["lily", "fireweed", "plume", "poppy", "lupine", "goldfield", "sword", "celosia", "bloom"]
const PER_CELL := 14             # bloom plants a 20 m cell at full bloom, over all the species found
const MAX_PER_SPECIES := 6000

var fire: KFireFX = null
var species: Array = []          # [{name, mesh, material, basis (a typical instance's), mmi}]
var _acc := 1.0
var _last_sig := ""


## find the bloom species among the world's MultiMeshes (by node name or its item meta), and make a pool for each
func setup(world: Node, p_fire: KFireFX) -> KBurnCycle:
	fire = p_fire
	var seen := {}
	for mmi_v: Node in world.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := mmi_v as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null or mmi.multimesh.instance_count == 0:
			continue
		var item: Variant = mmi.get_meta("krator_item", "")
		var label := (String(mmi.name) + " " + (str((item as Dictionary).get("name", "")) if item is Dictionary else str(item)) + " " + str(mmi.get_meta("krator_name", ""))).to_lower()
		var key := ""
		for k: String in BLOOM_KEYS:
			if label.contains(k):
				key = k
				break
		if key == "" or seen.has(label):
			continue
		seen[label] = true
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = mmi.multimesh.use_colors
		mm.mesh = mmi.multimesh.mesh
		mm.instance_count = MAX_PER_SPECIES
		mm.visible_instance_count = 0
		var pool := MultiMeshInstance3D.new()
		pool.name = "Bloom_" + key + "_" + str(species.size())
		pool.multimesh = mm
		pool.material_override = mmi.material_override
		pool.extra_cull_margin = 2000.0
		# (the bloom grows on the burn: the burn's char and discard must not take its own plants; foliage/bark's fire_skip)
		pool.set_instance_shader_parameter("fire_skip", 1.0)
		add_child(pool)
		var b := mmi.multimesh.get_instance_transform(0).basis
		var col := mmi.multimesh.get_instance_color(0) if mmi.multimesh.use_colors else Color.WHITE
		species.append({"name": label.strip_edges(), "key": key, "basis": b, "colour": col, "mmi": pool, "src": mmi})
	return self


func step(dt: float) -> void:
	_acc += dt
	if _acc < 0.3 or fire == null or species.is_empty():
		return
	_acc = 0.0
	# (only when the burnt cells or the year moved enough to change a weight)
	var sig := "%d:%d:%.2f" % [fire._done, fire.order.size(), fire.year]
	if sig == _last_sig:
		return
	_last_sig = sig
	var counts := []
	counts.resize(species.size())
	counts.fill(0)
	var ns := species.size()
	# (every cell this world's fires have burnt, not only the last fire's)
	for c in fire.N * fire.N:
		if fire.live_year[c] <= KFireFX.NONE_YEAR:
			continue
		var age := fire.year - fire.live_year[c]
		var bloom: float = KFireFX.KFire.stages(age)["bloom"]
		if bloom <= 0.01:
			continue
		var want := int(round(PER_CELL * bloom))
		for p in want:
			var si := int(KFireFX._h(c, 101 + p) * ns) % ns
			var sp: Dictionary = species[si]
			var mm := (sp["mmi"] as MultiMeshInstance3D).multimesh
			var idx: int = counts[si]
			if idx >= MAX_PER_SPECIES:
				continue
			var x := fire.x0 + (c % fire.N) * fire.cs + (KFireFX._h(c, 211 + p) - 0.5) * fire.cs
			var z := fire.z0 + (c / fire.N) * fire.cs + (KFireFX._h(c, 307 + p) - 0.5) * fire.cs
			var y := float(fire.height.call(x, z)) if fire.height.is_valid() else fire.ground[c]
			# it comes up as the bloom rises: small at the bloom's edges, full in its heart
			var s := (0.75 + 0.5 * KFireFX._h(c, 401 + p)) * clampf(bloom * 1.4, 0.15, 1.0)
			var b := (sp["basis"] as Basis).orthonormalized().scaled(Vector3.ONE * (sp["basis"] as Basis).get_scale().x * s)
			b = Basis(Vector3.UP, KFireFX._h(c, 503 + p) * TAU) * b
			mm.set_instance_transform(idx, Transform3D(b, Vector3(x, y, z)))
			if mm.use_colors:
				mm.set_instance_color(idx, sp["colour"])
			counts[si] = idx + 1
	for si in ns:
		((species[si] as Dictionary)["mmi"] as MultiMeshInstance3D).multimesh.visible_instance_count = counts[si]


## how many bloom plants stand now, over every species
func standing() -> int:
	var n := 0
	for sp: Dictionary in species:
		n += (sp["mmi"] as MultiMeshInstance3D).multimesh.visible_instance_count
	return n
