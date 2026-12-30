extends SceneTree
## A skirt on somebody who sits (the owner, 2026-12-25, of the Sanctum's clerks: "tail of these robes bounce uncontrollably while
## sitting"). The skirt's simulation (kchar_skirt.gd) hangs a ring of cloth from the hips and keeps it off the legs; with both thighs
## up it is asked to hang and to lie on them at once, and never comes to rest. Each outfit is dressed as the crowd dresses it, each clip
## stepped in full at 60 Hz, and after two seconds of settling the skirt's particles are watched against the pose they hang from:
##   swing  the farthest a particle still goes from where it was a frame ago (mm)
##   stands 1 while the simulation is on at all
##   godot --headless --path godot -s res://tests/character/seated_skirt_test.gd -- [--ids=eternian.archivist,...] [--clips=ual_sit,...] [--report]
const StudioData := preload("res://krator/character_lab/studio_data.gd")

var ids: Array = ["eternian.archivist", "eternian.censor", "eternian.withdrawn_proxy", "eternian.prefect"]
var clips: Array = ["idle", "walk", "ual_sit", "ual_sit_talk", "sit_drink", "sit"]
var only_report := false
var bad := 0
var good := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(",", false))
		elif a.begins_with("--clips="):
			clips = Array(a.trim_prefix("--clips=").split(",", false))
		elif a == "--report":
			only_report = true


func ok(what: String, yes: bool) -> void:
	if yes:
		good += 1
	else:
		bad += 1
	print("%s  %s" % ["ok   " if yes else "FAIL ", what])


## both thighs up: how far the lower of the two has come from hanging, degrees
static func thighs(fig: KCharFigure) -> float:
	var sk: Skeleton3D = fig.skeleton
	var least := 180.0
	for side: String in ["Left", "Right"]:
		var h: Vector3 = sk.get_bone_global_pose(sk.find_bone(side + "UpLeg")).origin
		var k: Vector3 = sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin
		least = minf(least, rad_to_deg((k - h).normalized().angle_to(Vector3.DOWN)))
	return least


func _process(_dt: float) -> bool:
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  the character pieces are not on this machine")
		quit(0)
		return true
	for body: String in ["mpfb_male", "mpfb_female"]:
		var fig: KCharFigure = KratorSimCrowd.create_cached_figure(body)
		fig.cloth = true
		root.add_child(fig)
		for id_v: Variant in ids:
			var people := str(id_v).get_slice(".", 0)
			var tier := str(id_v).substr(people.length() + 1)
			var rec: Dictionary = KratorSimCrowd.build_cultural_record(11, fig.kit, people, tier)
			rec.erase("hold")
			fig.apply(rec)
			for clip: String in clips:
				fig.play(clip)
				fig.set("_skirts_set", false)
				var far := 0.0
				var mean := 0.0
				var n := 0
				var on := false
				var was: Array = []
				for f in 60 * 5:
					fig._process(1.0 / 60.0)
					if f < 120:
						continue
					on = bool(fig.get("_skirts_on"))
					if not on:
						continue
					var now: Array = []
					for sk_v: Variant in (fig.get("_skirts") as Array):
						var x: PackedVector3Array = (sk_v as RefCounted).get("_x")
						var a: PackedVector3Array = (sk_v as RefCounted).get("_a")
						for i in x.size():
							now.append(x[i] - a[i])
					if was.size() == now.size():
						for i in now.size():
							var d := ((now[i] as Vector3) - (was[i] as Vector3)).length() * 1000.0
							far = maxf(far, d)
							mean += d
							n += 1
					was = now
				var th := thighs(fig)
				print("SKIRT  %-6s %-26s %-13s thighs %3.0f deg  simulated %-5s  moves %6.2f mm a frame at most, %5.2f on average" % [body.trim_prefix("mpfb_"), id_v, clip, th, on, far, mean / maxf(1.0, n)])
				if not only_report and th > 60.0:
					ok("%s %s: a sitter's skirt is at rest (%s)" % [body, id_v, clip], far < 6.0)
		fig.queue_free()
	print("SEATED SKIRT: %d ok, %d failed" % [good, bad])
	quit(1 if bad > 0 else 0)
	return true
