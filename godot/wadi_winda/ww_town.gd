extends "res://esper/es_town.gd"
## W5's village: Esper's town module (esper/es_town.gd) on wadi-winda-laid.json (settlements/wadi-winda/src/40-ww-village.js,
## core/hamlet's Dasri row): the Dasri pieces from W5's own subset pack (godot/data/wadi-winda/kits/), the lanes, the garden
## beds and their palms. No wall, gates or towers: the laid file carries none.


func _init() -> void:
	default_kit = "dasri"
	preload_camel_protos = false
	kit_order = ["dasri"]
