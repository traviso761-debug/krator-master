extends "res://esper/es_town.gd"
## Ruinsgate's kit pieces: Esper's town module (esper/es_town.gd) on ruinsgate-laid.json (settlements/ruinsgate/src/40-rg-site.js):
## the Izani post's and the water board's Iziz Vernacular pieces, the caravanserai and the customs house (Talia), the divers'
## tents (the Tents kit, post-apoc dress), through KratorMultikitCity from Ruinsgate's own subset packs
## (godot/data/ruinsgate/kits/). No wall, gates, towers or gardens: the laid file carries none.


func _init() -> void:
	default_kit = "iziz-vernacular"
	preload_camel_protos = false
	kit_order = ["iziz-vernacular", "talia", "tents"]
