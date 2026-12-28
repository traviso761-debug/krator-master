extends "res://sanctum/sn_touch.gd"
## WHAT A HAND CAN DO in the House of the Ninth Spoke: the Sanctum's interface ([E], [Alt], [Ctrl], the bag, notes, chests) with this house's words and
## goods (krator/interact/README.md, "A building with tables of its own"). Whose words they are: the Keeper of the Left-hand Book's (PLAN.md, section 3)

func _init() -> void:
	words = preload("res://black_ninth/bn_words.gd")
	wares = preload("res://black_ninth/bn_wares.gd")
	Things.data = "res://black_ninth/things.json"
