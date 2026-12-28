extends "res://sanctum/sn_touch.gd"
## WHAT A HAND CAN DO at Longsong: the Sanctum's interface ([E], [Alt], [Ctrl], the bag, notes, chests) with this house's words and goods
## (krator/interact/README.md, "A building with tables of its own")

func _init() -> void:
	words = preload("res://longsong/ls_words.gd")
	wares = preload("res://longsong/ls_wares.gd")
	Things.data = "res://longsong/things.json"
	Things.foliage = "l."


## as the Sanctum's; and a note may be something the house takes notice of (`deed`: a flag of the rings, longsong.gd DEEDS). It says nothing about it
func tell(q: Dictionary) -> void:
	super.tell(q)
	if q.has("deed"):
		host.call("set_flag", str(q["deed"]))
