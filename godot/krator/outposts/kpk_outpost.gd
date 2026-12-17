class_name KPkOutpost
extends RefCounted
## THE PLAYER'S PIECES (assets/third-party/INTAKE.md section 10): the Building and Placement Kit (addons/building_kit, MIT)
## as the hand of a player settlement, not a second store. The kit's preview, ghost, snapping and rules place a piece; on
## commit the piece is written as an op in the settlement's log (the save, the same Array as KModBuilder's oplog), and a
## save is rebuilt by replaying those ops, never from the kit's own save format.
##
##   var K := KPkOutpost.new(B, "ps-camp", store)      # B: the settlement's KModBuilder (its houses and its oplog)
##   K.catalog()                                        # PKCatalog: the pieces whose sets are present
##   K.attach(builder)                                  # a PKBuilder (or a PKBuildSystem3D's): rules, costs, ops
##   K.water_at = func(x, z) -> bool                    # where docks may stand (else nowhere)
##   K.clear_of(footprint) -> String                    # why a house may not go there ("" when it may)
##   K.replay(builder, oplog)                           # a save: the PIECE_ ops rebuilt, nothing paid again
##
## Ops (Godot-only; the HTML builds are retired): PIECE_ADD {id, outpost, key, at: [x, y, z], ry (deg), flip, paid, day},
## PIECE_MOVE {id, at, ry, flip, day}, PIECE_REMOVE {id, refund, day}.
## The bill: a piece costs the kilograms of one good its volume holds (its box x a fill share x the good's bulk density,
## KratorItemCatalog), paid from the settlement's store ({good: kg}); a store bounded by drawn containers is the game's
## (CARGO.md), the scene passes its stock.
## Rules on top of the kit's (overlap, slope, zones): inside the claim, clear of the houses' lots, docks only on water and
## everything else only off it.

const KTP := preload("res://krator/kthirdparty.gd")

## key -> {good, fill, dock?, step}; a key is "<set>/<piece>"
const PIECES := {
	"medieval/Prop_WoodenFence_Single": {"good": "timber", "fill": 0.12, "cat": "fences"},
	"medieval/Prop_WoodenFence_Extension1": {"good": "timber", "fill": 0.12, "cat": "fences"},
	"medieval/Prop_MetalFence_Ornament": {"good": "iron", "fill": 0.02, "cat": "fences"},
	"medieval/Prop_Crate": {"good": "timber", "fill": 0.15, "cat": "yard"},
	"medieval/Prop_Wagon": {"good": "timber", "fill": 0.08, "cat": "yard"},
	"medieval/Stairs_Exterior_Straight": {"good": "timber", "fill": 0.25, "cat": "yard"},
	"egypt-harbour/Dock_Wood_Plain_3X2": {"good": "timber", "fill": 0.3, "cat": "docks", "dock": true},
	"egypt-harbour/Dock_Wooden_Walkway": {"good": "timber", "fill": 0.3, "cat": "docks", "dock": true},
	"egypt-harbour/Dock_Wood_Pier_End": {"good": "timber", "fill": 0.3, "cat": "docks", "dock": true},
	"egypt-harbour/Dock_Stone_Plain_4X2": {"good": "marble", "fill": 0.55, "cat": "docks", "dock": true},
	"egypt-harbour/Dock_Stone_Pier_End": {"good": "marble", "fill": 0.55, "cat": "docks", "dock": true},
	"egypt-harbour/Crane": {"good": "timber", "fill": 0.04, "cat": "works"},
	"egypt-harbour/Pergola": {"good": "timber", "fill": 0.05, "cat": "works"},
	# the Wooden Docks pack (Loafbrr, CC0: public): a pier any checkout can build, and its yard things
	"docks/Floor_Dock": {"good": "timber", "fill": 0.3, "cat": "docks", "dock": true},
	"docks/Floor_Dock_End": {"good": "timber", "fill": 0.3, "cat": "docks", "dock": true},
	"docks/Dock_Bollard_1": {"good": "timber", "fill": 0.6, "cat": "docks"},
	"docks/Props_Barrel": {"good": "timber", "fill": 0.2, "cat": "yard"},
	"docks/Props_Bench": {"good": "timber", "fill": 0.25, "cat": "yard"},
	"docks/Props_Table_Round": {"good": "timber", "fill": 0.2, "cat": "yard"},
	# Aurelia Rome and the tavern (licensed: only with the submodule): a market corner
	"rome/ROM_Market_StallFruit_4x2": {"good": "timber", "fill": 0.05, "cat": "market"},
	"rome/ROM_Market_StallPottery_4x2": {"good": "clay", "fill": 0.04, "cat": "market"},
	"rome/ROM_Prop_AmphoraRack_2x1": {"good": "clay", "fill": 0.1, "cat": "market"},
	"rome/ROM_Street_Bench_2x1": {"good": "marble", "fill": 0.3, "cat": "market"},
	"tavern/trn_Barrel": {"good": "timber", "fill": 0.2, "cat": "market"},
}
## a dock's deck stands this far above the water it is placed on
const DOCK_DECK := 0.6
const REASONS := {&"outside_claim": "Outside the settlement's claim.", &"on_a_house": "On a house's lot.",
	&"wrong_zone": "Docks stand on water, everything else on land."}

var B: KModBuilder
var outpost := ""
var store: Dictionary          # good -> kg (ints), what the settlement holds to build with
var water_at: Callable         # func(x: float, z: float) -> bool
var day := 1
var ids := {}                  # kit uid -> "pp-<n>"
var _by_id := {}               # "pp-<n>" -> kit uid
var _replaying := false
var _cat: PKCatalog = null
var _scenes := {}


func _init(builder_b: KModBuilder, outpost_id: String, store_kg := {}) -> void:
	B = builder_b
	outpost = outpost_id
	store = store_kg


## ---------------------------------------------------------------- the catalogue
static func good_kg_m3(good: String) -> float:
	return float((KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP.get(good, {}) as Dictionary).get("kg_m3", 1000.0))


## the piece as the kit wants it: its origin at the middle of its footprint, on the ground (a dock: at the water, its
## deck DOCK_DECK above it); null when its set is absent
static func piece_node(key: String) -> Node3D:
	var n := KTP.piece(key.get_slice("/", 0), key.get_slice("/", 1))
	if n == null:
		return null
	var bb := aabb_of(n)
	var root := Node3D.new()
	root.name = key.get_slice("/", 1)
	root.add_child(n)
	var lift := -bb.position.y
	if bool((PIECES[key] as Dictionary).get("dock", false)):
		lift = DOCK_DECK - bb.end.y
	n.position = Vector3(-bb.get_center().x, lift, -bb.get_center().z)
	return root


static func aabb_of(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var p: Node = mi
		while p != null and p != n:
			if p is Node3D:
				xf = (p as Node3D).transform * xf
			p = p.get_parent()
		var b := xf * mi.mesh.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


static func _own(n: Node, owner_node: Node) -> void:
	for c: Node in n.get_children():
		c.owner = owner_node
		_own(c, owner_node)


func catalog() -> PKCatalog:
	if _cat != null:
		return _cat
	var list: Array[PKBuildable] = []
	var keys := PIECES.keys()
	keys.sort()
	for key: String in keys:
		var S: Dictionary = PIECES[key]
		var n := piece_node(key)
		if n == null:
			continue
		var bb := aabb_of(n)
		var size := bb.size
		var ps := PackedScene.new()
		_own(n, n)
		ps.pack(n)
		n.free()
		var kg := maxi(1, int(round(size.x * size.y * size.z * float(S["fill"]) * good_kg_m3(String(S["good"])))))
		var b := PKBuildable.make(StringName(key), key.get_slice("/", 1).replace("_", " "), Vector2i.ONE, {StringName(S["good"]): kg})
		b.scene = ps
		b.category = StringName(S["cat"])
		b.snap = PKBuildable.Snap.SURFACE
		b.rotation_step = 15.0
		b.max_slope_degrees = 14.0
		b.size = size
		# the wrapper stands the piece on its origin (box from 0 to size.y); a dock hangs from its deck, DOCK_DECK up
		b.box_offset = Vector3(0.0, DOCK_DECK - size.y if S.get("dock", false) else 0.0, 0.0)
		b.refund_percent = 80.0
		if S.get("dock", false):
			b.allowed_zones = [&"water"]
		else:
			b.forbidden_zones = [&"water"]
		b.properties = {"good": S["good"], "kg": kg}
		list.append(b)
		_scenes[key] = ps
	_cat = PKCatalog.make(list)
	return _cat


## ---------------------------------------------------------------- the rules, the bill and the ops
func attach(builder: PKBuilder) -> void:
	builder.catalog = catalog()
	builder.zone_provider = func(p: Vector3, _cell: Vector3i) -> StringName:
		return &"water" if water_at.is_valid() and bool(water_at.call(p.x, p.z)) else &"land"
	builder.rules.append(PKCallableRule.make(_claim_rule))
	builder.rules.append(PKCallableRule.make(_house_rule))
	var cost := PKCallableCost.new()
	cost.count_function = func(good: StringName) -> int: return int(store.get(String(good), 0))
	cost.pay_function = func(bill: Dictionary) -> bool:
		if _replaying:
			return true
		for g: StringName in bill:
			if int(store.get(String(g), 0)) < int(bill[g]):
				return false
		for g: StringName in bill:
			store[String(g)] = int(store.get(String(g), 0)) - int(bill[g])
		return true
	cost.refund_function = func(items: Dictionary) -> bool:
		for g: StringName in items:
			store[String(g)] = int(store.get(String(g), 0)) + int(items[g])
		return true
	cost.name_function = func(good: StringName) -> String: return String(good)
	builder.cost_handler = cost
	for r: StringName in REASONS:
		PKText.reason_texts[r] = REASONS[r]
	builder.placed.connect(_on_placed)
	builder.removed.connect(_on_removed)
	builder.moved.connect(_on_moved)


static func corners(p: PKPlacement) -> Array:
	var box := p.get_box()
	var out: Array = []
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		var w: Vector3 = box.center + box.basis.x * box.half.x * q[0] + box.basis.z * box.half.z * q[1]
		out.append(Vector2(w.x, w.z))
	return out


func _claim_rule(ctx: PKPlacementContext) -> StringName:
	var S: Dictionary = B.settlements.get(outpost, {})
	if S.is_empty():
		return &"outside_claim"
	var c := Vector2(float(S["x"]), float(S["z"]))
	for q: Vector2 in corners(ctx.placement):
		if q.distance_to(c) > float(S["r"]):
			return &"outside_claim"
	return &""


func _house_rule(ctx: PKPlacementContext) -> StringName:
	var A := corners(ctx.placement)
	for id: String in B.houses:
		if String((B.houses[id] as Dictionary).get("outpost", "")) == outpost and KModBuilder.overlaps(A, KModBuilder.footprint(B.houses[id])):
			return &"on_a_house"
	return &""


## why a house's lot may not go there: a placed piece on it
func clear_of(footprint: Array, builder: PKBuilder) -> String:
	for p: PKPlacement in builder.layout.get_all():
		if KModBuilder.overlaps(footprint, corners(p)):
			return "a %s stands there (%s)" % [String(p.buildable_id).get_slice("/", 1), ids.get(p.uid, "?")]
	return ""


func _v(p: Vector3) -> Array:
	return [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)]


func _on_placed(p: PKPlacement) -> void:
	if _replaying:
		return
	var id := "pp-%d" % (_count_adds() + 1)
	ids[p.uid] = id
	_by_id[id] = p.uid
	B.oplog.append({"op": "PIECE_ADD", "id": id, "outpost": outpost, "key": String(p.buildable_id), "at": _v(p.position),
		"ry": snappedf(p.angle, 0.01), "flip": p.flipped, "paid": _kg(p.paid), "day": day})


func _on_removed(p: PKPlacement, refund: Dictionary) -> void:
	var id := String(ids.get(p.uid, ""))
	ids.erase(p.uid)
	_by_id.erase(id)
	if not _replaying and id != "":
		B.oplog.append({"op": "PIECE_REMOVE", "id": id, "refund": _kg(refund), "day": day})


func _on_moved(p: PKPlacement, from: PKPlacement) -> void:
	var id := String(ids.get(from.uid, ids.get(p.uid, "")))
	if from.uid != p.uid:
		ids.erase(from.uid)
		ids[p.uid] = id
		_by_id[id] = p.uid
	if not _replaying and id != "":
		B.oplog.append({"op": "PIECE_MOVE", "id": id, "at": _v(p.position), "ry": snappedf(p.angle, 0.01), "flip": p.flipped, "day": day})


static func _kg(d: Dictionary) -> Dictionary:
	var out := {}
	for g: Variant in d:
		out[String(g)] = int(d[g])
	return out


## ids are never reused: the next is one past the log's count of PIECE_ADD
func _count_adds() -> int:
	var n := 0
	for op: Dictionary in B.oplog:
		if String(op.get("op", "")) == "PIECE_ADD":
			n += 1
	return n


## the settlement's pieces as its log has them: {id: {key, at, ry, flip}}
static func fold(oplog: Array, outpost_id := "") -> Dictionary:
	var out := {}
	for op: Dictionary in oplog:
		match String(op.get("op", "")):
			"PIECE_ADD":
				if outpost_id == "" or String(op["outpost"]) == outpost_id:
					out[String(op["id"])] = {"key": op["key"], "at": op["at"], "ry": op["ry"], "flip": op["flip"], "paid": op.get("paid", {})}
			"PIECE_MOVE":
				if out.has(String(op["id"])):
					var P: Dictionary = out[String(op["id"])]
					P["at"] = op["at"]
					P["ry"] = op["ry"]
					P["flip"] = op["flip"]
			"PIECE_REMOVE":
				out.erase(String(op["id"]))
	return out


## rebuilds the pieces of a save in an empty builder: each one placed at its pose, nothing paid; returns the refusals
## (a piece whose set is gone, or that a rule now refuses), each {id, why}
func replay(builder: PKBuilder, oplog: Array) -> Array:
	var bad: Array = []
	var P := fold(oplog, outpost)
	_replaying = true
	# a replay pays nothing: the kit checks the store before it pays, so its handler is the free one meanwhile
	var paying := builder.cost_handler
	builder.cost_handler = PKCost.new()
	var order := P.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return int(a.substr(3)) < int(b.substr(3)))
	for id: String in order:
		var R: Dictionary = P[id]
		var bl := catalog().get_buildable(StringName(R["key"]))
		if bl == null:
			bad.append({"id": id, "why": "no piece " + String(R["key"])})
			continue
		var pl := PKPlacement.make(bl, Vector3(float(R["at"][0]), float(R["at"][1]), float(R["at"][2])), float(R["ry"]), bool(R["flip"]))
		var res := builder.place(pl)
		if not res.ok:
			bad.append({"id": id, "why": String(res.reason)})
			continue
		var uid: int = res.placements[0].uid
		# what was paid when it was built, so a demolish after a load refunds its share
		var paid := {}
		for g: String in (R.get("paid", {}) as Dictionary):
			paid[StringName(g)] = int(R["paid"][g])
		var live := builder.layout.get_piece(uid)
		if live != null:
			live.paid = paid
		ids[uid] = id
		_by_id[id] = uid
	builder.cost_handler = paying
	_replaying = false
	return bad


func uid_of(id: String) -> int:
	return int(_by_id.get(id, 0))
