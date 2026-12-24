extends SceneTree
## How far a ring skirt (KCharSkirt, krator/character/kchar_skirt.gd) stands out from where the body puts it, row by row,
## on a clip (the owner's review of 2026-12-14: the Longsong abbot's kilt "abdomen deformed with walk"). Headless:
##   <godot> --headless --path godot -s res://tests/character/skirt_bulge_probe.gd -- --ids=historians.abbot_chronicler [--clip=walk] [--secs=4]
## Per outfit and particle row (0 at the waist): the front quarter's mean outward offset from the animated rest (along its
## rest normal, cm), its mean and its peak over the clip ("ROW"); and the bow, how far a front column's middle stands past
## the straight line from its waist to its hem ("BULGE ... bow"). --back: the back quarter instead.
## The abbot on the walk (2026-12-14): the front stands 12 cm out at the hem on average (the striding thigh, as cloth
## must), the bow 1.7 cm mean, 3.1 peak; a five-times stronger pull to the hanging cone took the bow to 1.4 / 3.4.
const StudioData := preload("res://krator/character_lab/studio_data.gd")

var ids: Array = []
var clip := "walk"
var secs := 4.0
var back := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(",", false))
		elif a.begins_with("--clip="):
			clip = a.trim_prefix("--clip=")
		elif a.begins_with("--secs="):
			secs = float(a.trim_prefix("--secs="))
		elif a == "--back":
			back = true


func _process(_dt: float) -> bool:
	var peoples_by_id: Dictionary = StudioData.build_peoples_by_id(StudioData.load_merged_peoples())
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_male")
	fig.cloth = true
	root.add_child(fig)
	for id_v: Variant in ids:
		var oid := str(id_v)
		var people := oid.get_slice(".", 0)
		var tier := oid.substr(people.length() + 1)
		var rec: Dictionary = KratorSimCrowd.build_cultural_record(11, fig.kit, people, tier)
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id.get(people, {}) as Dictionary, "mpfb_male", tier)
		rec.erase("hold")
		fig.apply(rec)
		fig.play(clip)
		var dt := 1.0 / 60.0
		var n := int(secs * 60.0)
		var sums := {}
		var peaks := {}
		var cnt := 0
		var bow_sum := 0.0
		var bow_pk := 0.0
		var sims: Array = fig.get("_skirts")
		for f in n:
			fig._process(dt)
			if f < 60:
				continue
			for s_v: Variant in sims:
				var s: Object = s_v
				if s == null or not bool(s.get("ok")):
					continue
				var cols: int = s.get("cols")
				var rows: int = s.get("rows")
				var X: PackedVector3Array = s.get("_x")
				var A: PackedVector3Array = s.get("_a")
				var AN: PackedVector3Array = s.get("_an")
				for r in rows:
					var o := 0.0
					var k := 0
					for c in cols:
						var i := r * cols + c
						if (AN[i].z < 0.7) if not back else (AN[i].z > -0.7):
							continue
						o += (X[i] - A[i]).dot(AN[i])
						k += 1
					if k == 0:
						continue
					o /= float(k)
					sums[r] = float(sums.get(r, 0.0)) + o
					peaks[r] = maxf(float(peaks.get(r, -1e9)), o)
				# the bow: how far a front column's middle stands out past the straight line from its waist to its hem
				# (cloth pushed out at the hem by a leg hangs straight from the belt to it; a paunch bows past that line)
				var bw := 0.0
				var kb := 0
				for c in cols:
					if (AN[c].z < 0.7) if not back else (AN[c].z > -0.7):
						continue
					var top: Vector3 = X[c]
					var hem: Vector3 = X[(rows - 1) * cols + c]
					var mb := 0.0
					for r in range(1, rows - 1):
						var t := float(r) / float(rows - 1)
						var ln: Vector3 = top.lerp(hem, t)
						mb = maxf(mb, (X[r * cols + c] - ln).dot(AN[r * cols + c]))
					bw += mb
					kb += 1
				if kb > 0:
					bow_sum += bw / float(kb)
					bow_pk = maxf(bow_pk, bw / float(kb))
			cnt += 1
		var best := -1e9
		var best_r := -1
		for r: Variant in peaks.keys():
			print("ROW %s %d mean %.2f peak %.2f cm" % [oid, int(r), float(sums[r]) / maxf(1.0, float(cnt)) * 100.0, float(peaks[r]) * 100.0])
			if float(peaks[r]) > best:
				best = float(peaks[r])
				best_r = int(r)
		print("BULGE %s peak %.2f cm at row %d  bow mean %.2f peak %.2f cm (%d skirts)" % [oid, best * 100.0, best_r, bow_sum / maxf(1.0, float(cnt)) * 100.0, bow_pk * 100.0, sims.size()])
	quit(0)
	return true
