extends SceneTree
## The Ancients' shoulder launcher's prop model (data/characters/pieces/props/ancient_launcher_hand.glb), made from
## KAncientLauncher.handheld() in the character props' grip frame, its markers (Muzzle, Breech, GripL, Shoulder) kept as
## nodes. Prop models are git-ignored, so a checkout makes it here, or KDestructLauncherArm.register_item() makes it when
## it is missing. Its props row: data/characters/godot_native_props.json (and tools/godot_native_garments/out/
## ancient_ordnance_props_manifest.json, so merge_native_overlay.py keeps it).
##   <godot> --headless --path godot --script res://tools/export_ancient_launcher.gd


func _initialize() -> void:
	var err := KDestructLauncherArm.ensure_prop(true)
	print("%s %s" % ["wrote" if err == OK else "FAILED (%d)" % err, KDestructLauncherArm.PROP_GLB])
	quit(0 if err == OK else 1)
