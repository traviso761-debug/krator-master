extends SceneTree
## Headless: the talk shapes reach the figure's meshes (KCharFigure talk_hold, talk_vowel): each body, held open, has
## its talk shapes found and set, its teeth built, the lower teeth dropped with the jaw, and a live grin (expr_live) set.
##   <godot> --headless --path godot --script res://tests/character/talk_probe.gd
var figs := []
var f := 0


func _initialize() -> void:
	for body in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.load_body("res://data/characters", body)
		var kit: Dictionary = fig.get("kit")
		var rec := KratorSimCrowd.build_cultural_record(4242, kit, "islanders", "pc_bus_wizard" if body == "mpfb_male" else "peasant")
		rec["scale"] = 1.0
		root.add_child(fig)
		fig.apply(rec)
		fig.talk_hold = 1.0
		fig.talk_vowel = 0
		fig.expr_live = {"grin": 0.5}
		figs.append(fig)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	var bad := 0
	for fig: KCharFigure in figs:
		var sh: Array = fig.get("_talk_sh")
		var top := 0.0
		var grin := 0.0
		for e: Array in sh:
			var bv := (e[0] as MeshInstance3D).get_blend_shape_value(int(e[1]))
			if int(e[2]) == 3:
				grin = maxf(grin, bv)
			else:
				top = maxf(top, bv)
		var lo = fig.get("_teeth_lo")
		var drop := 0.0
		if lo != null:
			drop = ((fig.get("_teeth_lip") as Vector3) - (lo as Node3D).position).y
		print(fig.get("kit").get("body", "?"), ": talk shapes ", sh.size(), ", the widest set ", snappedf(top, 0.01),
			", teeth ", lo != null, ", the lower teeth dropped ", snappedf(drop * 1000.0, 0.1), " mm, the live grin ", snappedf(grin, 0.01))
		if sh.is_empty() or top < 0.3 or lo == null or drop < 0.005 or grin < 0.45:
			bad += 1
	print("FAIL" if bad else "PASS")
	quit(1 if bad else 0)
	return false
