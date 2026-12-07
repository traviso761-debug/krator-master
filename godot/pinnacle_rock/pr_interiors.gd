extends "res://girder/gi_interiors.gd"
## Catalog Furniture Batcher (`res://data/vehicles/catalog-props.glb` with UV2 procedural bevels),
## `KSeats` Seat/Table/Hearth Registry, `CARGO.md` Physical Hold Anchors, Workstation Slots,
## and Bed Slots for Godot-Native Pinnacle Rock (`Tsé-Íí'áh` — `3,000` Mesa/Terrace Town +
## `916` Clearing Hamlets + `18` Seasonal Beast-Rider & Flyer Bands).


func furnish_mesa_slot(sl: Dictionary, interiors_root: Node3D) -> void:
	# Reuses Girder's battle-tested interior furniture + bed + workstation + hold registration!
	furnish_tower_slot(sl, interiors_root)
