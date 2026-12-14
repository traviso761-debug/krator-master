extends SceneTree
## How much a dressed figure's cloth chains bounce on a clip (the owner's review of 2026-12-14: "robe bounces", and on
## many more fits than the marked ones). Each outfit is dressed as the Character Lab's Wardrobe tab dresses it
## (KratorSimCrowd.build_cultural_record + the outfit set), its clip stepped at 60 Hz from a stop, and every chain's
## points measured against their rigid rest in the hips' frame after a second's settling:
##   swing  RMS of the points' offset from their rest (cm): how far the cloth hangs off where the body puts it
##   bob    RMS of the vertical part of that offset's motion (cm): the hem riding up and down
##   jerk   mean frame-to-frame change of the points' velocity (mm per frame): ringing, the bounce the eye sees
##   ybob   RMS of each point's height about its mean in the hips' heading frame (yaw only, at the hips; cm): the
##          hem's ride against the body as the eye sees it (the hips' own roll and pitch left out)
##   yjerk  mean frame-to-frame change of that height's rate (mm per frame)
##   rootbob  RMS of each chain's top point's height in that frame (cm): the strip's root riding a thigh
## Headless:  <godot> --headless --path godot -s res://tests/character/cloth_bounce_probe.gd -- \
##     --ids=historians.astronomer_monk,chichani.almua_port_factor [--clip=walk] [--secs=4] [--all-long]
## --all-long: every outfit of the man whose torso or legs item has cloth chains (the whole wardrobe's robes and skirts)
## Prints one "BOUNCE <id> swing <cm> bob <cm> jerk <mm> chains <n>" line per outfit and "BOUNCE_MEAN ..." at the end.
const StudioData := preload("res://krator/character_lab/studio_data.gd")

var ids: Array = []
var clip := "walk"
var secs := 4.0
var all_long := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(",", false))
		elif a.begins_with("--clip="):
			clip = a.trim_prefix("--clip=")
		elif a.begins_with("--secs="):
			secs = float(a.trim_prefix("--secs="))
		elif a == "--all-long":
			all_long = true
		elif a.begins_with("--lay-a0="):
			KCharFigure.leg_lay_a0 = float(a.trim_prefix("--lay-a0="))
		elif a == "--no-legfollow":
			KCharFigure.cloth_leg_follow = false


func _process(_dt: float) -> bool:
	var peoples_by_id: Dictionary = StudioData.build_peoples_by_id(StudioData.load_merged_peoples())
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	fig.cloth = true
	root.add_child(fig)
	var kit_items: Dictionary = {}
	for it_v: Variant in fig.kit["items"]:
		kit_items[str((it_v as Dictionary)["id"])] = it_v
	if all_long:
		for pid: Variant in peoples_by_id.keys():
			var p: Dictionary = peoples_by_id[pid]
			var om: Dictionary = (p.get("outfits", {}) as Dictionary).get("male", {}) if p.get("outfits") is Dictionary else {}
			for tid: Variant in om.keys():
				var o: Dictionary = om[tid] if om[tid] is Dictionary else {}
				for sl: String in ["torso", "legs", "back"]:
					var iid := str(o.get(sl, ""))
					if kit_items.has(iid) and (kit_items[iid] as Dictionary).has("cloth"):
						ids.append("%s.%s" % [pid, tid])
						break
	var tot := [0.0, 0.0, 0.0]
	var n_out := 0
	for id_v: Variant in ids:
		var oid := str(id_v)
		var people := oid.get_slice(".", 0)
		var tier := oid.substr(people.length() + 1)
		var rec: Dictionary = KratorSimCrowd.build_cultural_record(11, fig.kit, people, tier)
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id.get(people, {}) as Dictionary, "mpfb_male", tier)
		rec.erase("hold")
		fig.apply(rec)
		fig.play(clip)
		KCharFigure.leg_ang_max = 0.0
		var hips := fig.skeleton.find_bone("Hips")
		var dt := 1.0 / 60.0
		var n := int(secs * 60.0)
		var prev := {}                 # chain point key -> [offset last frame, velocity last frame]
		var sw := 0.0
		var bob := 0.0
		var jerk := 0.0
		var cnt := 0
		var cnt_j := 0
		var chains_n := 0
		var bob_mean := {}
		var bob_samples := {}
		var rest_samples := {}
		var root_samples := {}            # each chain's top point's height in the heading frame
		var ybob_samples := {}            # each point's height in the hips' heading frame (yaw only, at the hips): the ride the eye sees
		var yprev := {}                   # point key -> [height last frame, its change last frame]
		var yjerk := 0.0
		var cnt_y := 0
		for f in n:
			fig._process(dt)
			if f < 60:
				continue
			var hinv: Transform3D = fig.skeleton.get_bone_global_pose(hips).affine_inverse()
			var hp: Transform3D = fig.skeleton.get_bone_global_pose(hips)
			var yinv: Transform3D = Transform3D(Basis(Vector3.UP, atan2(hp.basis.z.x, hp.basis.z.z)), hp.origin).affine_inverse()
			chains_n = 0
			for key: Variant in fig._cloth.keys():
				var c: Dictionary = fig._cloth[key]
				if not bool(c.get("on", false)):
					continue
				for g in (c["chains"] as Array).size():
					var ch: Dictionary = c["chains"][g]
					var x: Array = ch["x"]
					var tw: Array = ch["tw"]
					if x.size() < 2 or tw.size() != x.size():
						continue
					chains_n += 1
					var rk := "%s/%d" % [key, g]
					if not root_samples.has(rk):
						root_samples[rk] = []
					(root_samples[rk] as Array).append((yinv * (x[0] as Vector3)).y)
					for k in range(1, x.size()):
						var off: Vector3 = hinv.basis * ((x[k] as Vector3) - (tw[k] as Vector3))
						sw += off.length_squared()
						cnt += 1
						var pk := "%s/%d/%d" % [key, g, k]
						var yy: float = (yinv * (x[k] as Vector3)).y
						if not ybob_samples.has(pk):
							ybob_samples[pk] = []
						(ybob_samples[pk] as Array).append(yy)
						if yprev.has(pk):
							var dy: float = yy - float(yprev[pk][0])
							if yprev[pk][1] != null:
								yjerk += absf(dy - float(yprev[pk][1]))
								cnt_y += 1
							yprev[pk] = [yy, dy]
						else:
							yprev[pk] = [yy, null]
						var py: Vector3 = hinv * (x[k] as Vector3)
						if not bob_samples.has(pk):
							bob_samples[pk] = []
						(bob_samples[pk] as Array).append(py.y)
						if not rest_samples.has(pk):
							rest_samples[pk] = []
						(rest_samples[pk] as Array).append((hinv * (tw[k] as Vector3)).y)
						if prev.has(pk):
							var v: Vector3 = off - (prev[pk][0] as Vector3)
							if prev[pk][1] != null:
								jerk += (v - (prev[pk][1] as Vector3)).length()
								cnt_j += 1
							prev[pk] = [off, v]
						else:
							prev[pk] = [off, null]
		# bob: each point's height in the hips' frame about its own mean (the up-and-down ride, whatever the rest does)
		var nb := 0
		for pk: Variant in bob_samples.keys():
			var s: Array = bob_samples[pk]
			var m := 0.0
			for y in s:
				m += y
			m /= maxf(1.0, s.size())
			for y in s:
				bob += (y - m) * (y - m)
				nb += 1
		var rbob := 0.0
		var nr := 0
		for pk: Variant in rest_samples.keys():
			var s2: Array = rest_samples[pk]
			var m2 := 0.0
			for y in s2:
				m2 += y
			m2 /= maxf(1.0, s2.size())
			for y in s2:
				rbob += (y - m2) * (y - m2)
				nr += 1
		var yb := 0.0
		var nyb := 0
		for pk: Variant in ybob_samples.keys():
			var s3: Array = ybob_samples[pk]
			var m3 := 0.0
			for y in s3:
				m3 += y
			m3 /= maxf(1.0, s3.size())
			for y in s3:
				yb += (y - m3) * (y - m3)
				nyb += 1
		var rb := 0.0
		var nrb := 0
		for rk2: Variant in root_samples.keys():
			var s4: Array = root_samples[rk2]
			var m4 := 0.0
			for y in s4:
				m4 += y
			m4 /= maxf(1.0, s4.size())
			for y in s4:
				rb += (y - m4) * (y - m4)
				nrb += 1
		var r_sw := sqrt(sw / maxf(1.0, cnt)) * 100.0
		var r_bob := sqrt(bob / maxf(1.0, nb)) * 100.0
		var r_j := jerk / maxf(1.0, cnt_j) * 1000.0
		print("BOUNCE %s swing %.2f bob %.2f restbob %.2f jerk %.3f ybob %.2f yjerk %.3f rootbob %.2f thigh %.0f chains %d" % [oid, r_sw, r_bob, sqrt(rbob / maxf(1.0, nr)) * 100.0, r_j, sqrt(yb / maxf(1.0, nyb)) * 100.0, yjerk / maxf(1.0, cnt_y) * 1000.0, sqrt(rb / maxf(1.0, nrb)) * 100.0, KCharFigure.leg_ang_max, chains_n])
		if chains_n > 0:
			tot[0] += r_sw
			tot[1] += r_bob
			tot[2] += r_j
			n_out += 1
	if n_out > 0:
		print("BOUNCE_MEAN outfits %d swing %.2f bob %.2f jerk %.3f" % [n_out, tot[0] / n_out, tot[1] / n_out, tot[2] / n_out])
	quit(0)
	return true
