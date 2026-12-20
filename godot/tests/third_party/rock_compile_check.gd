extends SceneTree
## Every script the rock scatter touches compiles (headless; prints each that does not, exit 1). The rock scatter test
## runs on; this one names every broken file in one run, where a test stops at the first.
##   godot --headless --path godot -s res://tests/third_party/rock_compile_check.gd

const PATHS := [
	"res://krator/kthirdparty.gd",
	"res://krator/rocks/krock_catalog.gd",
	"res://krator/rocks/krock_formation.gd",
	"res://krator/rocks/krock_scatter.gd",
	"res://krator/rocks/krock_stream.gd",
	"res://krator/biome_testbed_landforms.gd",
	"res://tools/rock_meta.gd",
	"res://tests/third_party/rock_test_ground.gd",
	"res://tests/third_party/rock_scatter_test.gd",
	"res://tests/third_party/rock_scatter_shots.gd",
	"res://xanadu_open.gd",
]


func _initialize() -> void:
	var bad := 0
	for p: String in PATHS:
		var sc := ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_IGNORE) as GDScript
		if sc == null or not sc.can_instantiate():
			print("DOES NOT COMPILE ", p)
			bad += 1
	print("ROCK COMPILE CHECK ", "PASS" if bad == 0 else "FAIL %d" % bad)
	quit(0 if bad == 0 else 1)
