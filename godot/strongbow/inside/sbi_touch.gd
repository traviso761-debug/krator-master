extends "res://sanctum/sn_touch.gd"
## STRONGBOW INTERACTION LAYER: extends sanctum/sn_touch.gd with Strongbow's words, delve gear,
## and heavy pack allowance (up to 110 kg so players CAN overload themselves with Gihon bullion
## and genuinely trigger the Burned Run's 95 kg weight-breaking floor crust!).

func _init() -> void:
	words = preload("res://strongbow/inside/sbi_words.gd")
	wares = preload("res://strongbow/inside/sbi_wares.gd")
	Things.data = "res://strongbow/inside/things.json"
	Things.foliage = "sb.leaf"


func setup(p_host: Node) -> void:
	super.setup(p_host)
	if inv != null:
		inv.call("set_strength", 40.0)
