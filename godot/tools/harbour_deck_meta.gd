extends SceneTree
## The Egypt City harbour kit's dock pieces measured (assets/third-party/INTAKE.md section 9): for each, its box and its
## deck, the highest level holding a large share of the piece's up-facing area (posts and rails above it do not count),
## from the bottom of its box. xanadu/xa_lake_harbour.gd's DECKS table is written from this.
##   godot --headless --path godot -s res://tools/harbour_deck_meta.gd

const KTP := preload("res://krator/kthirdparty.gd")
const IDS := ["Dock_Stone_Entrance", "Dock_Stone_Plain_4X2", "Dock_Stone_Plain_3x2", "Dock_Stone_Walkway", "Dock_Stone_Base",
	"Dock_Stone_Pier_No_Posts", "Dock_Wood_Pier_End", "Dock_Wood_Pier_Large_Posts", "Dock_Wood_Pier_Small_Posts",
	"Dock_Wood_Plain_3X2", "Dock_Wooden_Entrance", "Dock_Wooden_Walkway", "Dock_Wood_Building_Support_Walkway",
	"Dock_Wood_Extension_Square", "Stairs_Stone_3M", "Stairs_Small_3M", "BoatSimple", "Boat"]


func _initialize() -> void:
	for id: String in IDS:
		var n := KTP.piece("egypt-harbour", id, false)
		if n == null:
			print(id, " missing")
			continue
		var box := AABB()
		var first := true
		var levels := {}
		var total := 0.0
		for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if not m.visible or m.mesh == null:
				continue
			var xf := _xf(m)
			for s in m.mesh.get_surface_count():
				var a := m.mesh.surface_get_arrays(s)
				var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				for v: Vector3 in vs:
					var w := xf * v
					box = AABB(w, Vector3.ZERO) if first else box.expand(w)
					first = false
				var cnt := ix.size() if not ix.is_empty() else vs.size()
				for t in range(0, cnt, 3):
					var p0 := xf * vs[ix[t] if not ix.is_empty() else t]
					var p1 := xf * vs[ix[t + 1] if not ix.is_empty() else t + 1]
					var p2 := xf * vs[ix[t + 2] if not ix.is_empty() else t + 2]
					var c := (p1 - p0).cross(p2 - p0)
					var ar := c.length() * 0.5
					if ar < 1e-6 or absf(c.normalized().y) < 0.95:
						continue
					var y := snappedf((p0.y + p1.y + p2.y) / 3.0, 0.05)
					levels[y] = float(levels.get(y, 0.0)) + ar
					total += ar
		var deck := -INF
		for y: float in levels:
			if float(levels[y]) > 0.25 * total and y > deck:
				deck = y
		print("%-36s size %s  bottom %.2f  deck %.2f above bottom (%.0f%% of flat area)" % [id, box.size, box.position.y,
			deck - box.position.y, 100.0 * float(levels.get(deck, 0.0)) / maxf(total, 1e-6)])
		n.free()
	quit()


func _xf(n: Node3D) -> Transform3D:
	var xf := n.transform
	var p := n.get_parent()
	while p is Node3D:
		xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf
