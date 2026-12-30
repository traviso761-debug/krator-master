extends SceneTree
## A set piece loads its own kit and no other (krator/trailside_setpieces.gd; docs/PROP-AUDIT-2026-12-22.md):
##   - asking what is there loads nothing; placing Longsong's pieces loads only the kits that hold them
##   - the index read from the files' headers names exactly the pieces a full load gives, each from the same kit
##   godot --headless --path godot -s res://tests/trailside_lazy_test.gd

const T := preload("res://krator/trailside_setpieces.gd")
var fails := 0


func _check(ok: bool, msg: String) -> void:
	print("ok   " if ok else "FAIL ", msg)
	fails += 0 if ok else 1


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var names := T.available_root_names()
	var idx: Dictionary = T._root_glb.duplicate()
	_check(names.size() > 100 and T._loaded_glbs.is_empty(), "%d pieces are listed with no kit loaded (%d ms)" % [names.size(), Time.get_ticks_msec() - t0])
	var kits := {}
	for r: String in ["Longsong_QuietVaultStele", "Oidong_ZenGraniteTriadAndManiWall", "Oidong_CourierRelayStele", "Darling_PaperDryingBoards"]:
		var n := T.instantiate_setpiece(r)
		_check(n != null, "%s is made" % r)
		if n != null:
			n.free()
		kits[idx.get(r, "")] = true
	_check(T._loaded_glbs.size() == kits.size() and kits.size() <= 2, "Longsong's pieces load %d of the %d kits" % [T._loaded_glbs.size(), T.KIT_GLBS.size()])
	_check(not T.has_root("No_SuchPiece") and T.instantiate_setpiece("No_SuchPiece") == null and T._loaded_glbs.size() == kits.size(), "a name no kit holds is refused, and loads nothing")
	T.ensure_prototypes_loaded()
	var odd: Array = []
	for k: String in T._glb_root_cache:
		if not idx.has(k):
			odd.append("+" + k)
	for k: String in idx:
		if not T._glb_root_cache.has(k):
			odd.append("-" + k)
	_check(odd.is_empty(), "the index names the %d pieces a full load of %d kits gives (%s)" % [idx.size(), T._loaded_glbs.size(), ", ".join(odd.slice(0, 8))])
	var gone: Array = Array(names).filter(func(k: String) -> bool: return not T._glb_root_cache.has(k))
	_check(gone.is_empty(), "every listed piece can be made")
	T.clear_prototype_cache()
	print("trailside_lazy_test: ", "ALL PASS" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
