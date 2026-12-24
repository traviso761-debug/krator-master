# What the bake and the shore (krator/water_bake.gd) do to imported water: each case's world.json built through KratorWorld
# (krator/world_import.gd: its ground handed to the water), every ribbon's bake (rows, white-watered vertices, ms) and every
# still's shore test, and the negatives: --no-water-bake leaves the ribbons unbaked (no use_bake, CUSTOM1 none or keep only),
# --no-water-shore leaves every shore off. Headless:
#   <godot> --headless --path godot -s res://tests/water/water_bake_audit.gd [-- --cases=a,b] [--no-water-bake] [--no-water-shore]
extends SceneTree

const CASES := [
	"res://data/biome-testbed/highrift/valley/world.json",
	"res://data/biome-testbed/nhighlands/alpine/world.json",
	"res://data/biome-testbed/nhighlands/bogs/world.json",
	"res://data/biome-testbed/k-guilin/lakeshore-fenglin/world.json",
	"res://data/biome-testbed/oidong/valley/world.json",
	"res://data/biome-testbed/swlowlands/gorge/world.json",
	"res://data/world-oidong-highrift/places/sq80bzd7ep-monastery/world.json",
	"res://data/world-oidong-highrift/places/sfgtxw10kr/world.json",
]

var fails := 0


func _initialize() -> void:
	var cases: Array = CASES
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--cases="):
			cases = Array(a.trim_prefix("--cases=").split(","))
	var bake_on := KWaterBake.on()
	var shore_on := KWaterBake.shore_on()
	var tex_on := KWaterBake.tex_on()
	print("bake %s, shore %s" % [bake_on, shore_on])
	var tot := {"ribbons": 0, "baked": 0, "foamy": 0, "verts": 0, "stills": 0, "shores": 0, "ms": 0.0, "tex": 0, "tex_ms": 0.0, "tex_white": 0, "tex_obst": 0}
	for c: String in cases:
		var t0 := Time.get_ticks_msec()
		var w: Node3D = KratorWorld.build(c)
		var line := "%s (%d ms):" % [c.get_base_dir().trim_prefix("res://data/"), Time.get_ticks_msec() - t0]
		for mi_v in w.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_v as MeshInstance3D
			if not mi.has_meta("krator"):
				continue
			var km: Dictionary = mi.get_meta("krator")
			if km.get("kind") == "flow":
				tot["ribbons"] += 1
				var B: Dictionary = km.get("bake", {})
				var m := mi.material_override as ShaderMaterial
				var ub: bool = m.get_shader_parameter("use_bake") == true
				if B.has("rows"):
					tot["baked"] += 1
					tot["foamy"] += int(B["foamy"])
					tot["verts"] += int(B["rows"]) * int(B["cols"])
					tot["ms"] += float(B["ms"])
					line += "\n   flow %s: %d x %d, %d white-watered, ground %s, own speed %s, %.2f ms" % [km.get("name"), B["rows"], B["cols"], B["foamy"], B["ground"], B["own_v"], B["ms"]]
				else:
					line += "\n   flow %s: not baked (%s)" % [km.get("name"), B]
				if ub != bake_on:
					fails += 1
					line += "  FAIL use_bake %s with bake %s" % [ub, bake_on]
				# the flow texture: on wherever the bake is and the ribbon has a ground under it, never with --no-water-flowtex
				var T: Dictionary = B.get("tex", {})
				var ut: bool = m.get_shader_parameter("use_flow_tex") == true
				if T.has("w"):
					tot["tex"] += 1
					tot["tex_ms"] += float(T["ms"])
					tot["tex_white"] += int(T["white_texels"])
					tot["tex_obst"] += int(T["obstacle_texels"])
					line += "
      texture %d x %d (%d rows a texel): %d texels under what breaks the surface, %d white, %.2f ms (%.2f sampling)" % [T["w"], T["h"], T["rows_a_texel"], T["obstacle_texels"], T["white_texels"], T["ms"], T.get("ms_sample", 0.0)]
					var mesh_uv2 = (mi.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
					if not ut or not mesh_uv2 is PackedVector2Array or (mesh_uv2 as PackedVector2Array).size() != (mi.mesh as ArrayMesh).surface_get_array_len(0):
						fails += 1
						line += "  FAIL texture not on the material or no UV2 on every vertex"
				elif T.has("skipped"):
					line += "
      texture: none (%s)" % T["skipped"]
				if ut and not tex_on:
					fails += 1
					line += "  FAIL use_flow_tex with --no-water-flowtex or --no-water-bake"
			elif km.get("kind") == "still":
				tot["stills"] += 1
				var sh: bool = km.get("shore", false)
				if sh:
					tot["shores"] += 1
				line += "\n   still %s: shore %s %s" % [km.get("name"), sh, mi.get_meta("water_shore", {})]
				if sh and not shore_on:
					fails += 1
					line += "  FAIL shore on with --no-water-shore"
		print(line)
		w.free()
	print("TOTAL %s" % tot)
	if bake_on and tot["baked"] == 0:
		fails += 1
		print("FAIL: no ribbon baked")
	print("water_bake_audit: %s" % ("all passed" if fails == 0 else "%d FAILED" % fails))
	quit(1 if fails else 0)
