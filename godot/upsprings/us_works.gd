extends RefCounted
## Upsprings' native works (settlements/upsprings/PLAN.md section 4), records in, nodes out:
##   THE SPRING     the spring head's pool (ground.json spring): still water (water_still.gdshader) over the basin the bake dug,
##                  a coping of dressed stone round it; the runnel below is Esper's stream ribbon (ground.json streams_lines)
##   THE GATE GUN   the Rangers' gun on its post beside the muster yard's gate (LORE 6.11; upsprings-laid.json extras
##                  gate-gun): a timber post on a stone footing, a pintle cradle, a bronze barrel muzzle down the fan; the
##                  post and footing collide (one box)
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const EsperTown := preload("res://esper/es_town.gd")

var stats := {"spring": 0, "gun": 0, "colliders": 0}
var pool: MeshInstance3D = null
var gun_root: Node3D = null


func build(town: RefCounted, ground: RefCounted, root: Node3D, water_root: Node3D) -> void:
	var meta: Dictionary = ground.get("meta")
	var laid: Dictionary = town.get("laid")
	var body := StaticBody3D.new()
	body.name = "WorksCollision"
	root.add_child(body)
	var S: Dictionary = meta.get("spring", {})
	if not S.is_empty():
		var r := float(S["pool_r"])
		var cm := CylinderMesh.new()
		cm.top_radius = r + 0.2
		cm.bottom_radius = r + 0.2
		cm.height = 0.02
		cm.radial_segments = 40
		var wm := ShaderMaterial.new()
		wm.shader = STILL_SHADER
		cm.material = wm
		pool = town.call("_mi", water_root, "SpringPool", cm, false)
		pool.position = Vector3(float(S["x"]), float(S["y"]) - 0.12, float(S["z"]))
		var mb = EsperTown.MeshBuild.new()
		for k in 24:
			var a := TAU * (k + 0.5) / 24.0
			var c := Vector3(float(S["x"]) + cos(a) * (r + 0.6), float(S["y"]) + 0.12, float(S["z"]) + sin(a) * (r + 0.6))
			mb.box(c, Vector3(0.5, 0.32, (r + 0.6) * PI / 24.0 + 0.04), Basis(Vector3.UP, -a + PI * 0.5))
		town.call("_mi", root, "SpringCoping", mb.mesh(town.call("lib_mat", "paving.flagstone", 2.4)))
		stats["spring"] = 1
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "gate-gun":
			continue
		var x := float(e["x"])
		var z := float(e["z"])
		var y := float(ground.call("height_at", x, z))
		gun_root = Node3D.new()
		gun_root.name = "GateGun"
		gun_root.transform = Transform3D(Basis(Vector3.UP, float(e["ry"])), Vector3(x, y, z))
		root.add_child(gun_root)
		var stone = EsperTown.MeshBuild.new()
		var wood = EsperTown.MeshBuild.new()
		stone.box(Vector3(0, 0.35, 0), Vector3(0.9, 0.55, 0.9), Basis())          # the footing, let 0.2 m into the ground
		wood.box(Vector3(0, 1.75, 0), Vector3(0.22, 0.9, 0.22), Basis())          # the post
		wood.box(Vector3(0, 2.72, 0), Vector3(0.5, 0.08, 0.16), Basis())          # the cradle's cross-piece
		for sx: float in [-0.42, 0.42]:
			wood.box(Vector3(sx, 2.98, 0), Vector3(0.07, 0.26, 0.14), Basis())     # the cradle's cheeks
		town.call("_mi", gun_root, "GunStone", stone.mesh(town.call("lib_mat", "paving.flagstone", 2.4)))
		town.call("_mi", gun_root, "GunTimber", wood.mesh(town.call("lib_mat", "wood.timber", 2.0)))
		var barrel := CylinderMesh.new()
		barrel.top_radius = 0.13
		barrel.bottom_radius = 0.2
		barrel.height = 2.1
		barrel.radial_segments = 20
		var bronze := StandardMaterial3D.new()
		bronze.albedo_color = Color(0.36, 0.24, 0.12)
		bronze.metallic = 0.85
		bronze.roughness = 0.42
		barrel.material = bronze
		var bm := MeshInstance3D.new()
		bm.name = "Barrel"
		bm.mesh = barrel
		# lying along the gun's local -z (its muzzle down the fan), on its trunnions in the cradle, 4 deg depressed
		bm.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + deg_to_rad(4.0)), Vector3(0, 3.12, -0.25))
		gun_root.add_child(bm)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.8, 3.4, 1.8)
		cs.shape = bs
		cs.position = Vector3(x, y + 1.6, z)
		body.add_child(cs)
		stats["colliders"] += 1
		stats["gun"] += 1
