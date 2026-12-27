extends SceneTree
## One clip cut into another: no bone of an arm turns over in a single step and no hand jumps (krator/character/kchar_fade.gd,
## begun by KCharFigure.play), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "clip fade test" -- \
##     godot --headless --path godot --script res://tests/character/clip_fade_test.gd
## (about a minute; `-- mpfb_male` at its end runs one body, so the two can go in the two lanes at once)
## Both bodies, nothing held: 18 clips into each other, each cut after 16, 32 and 48 steps (918 cross-fades a body), and
## slash_left into parry_2h after 30. Three ways: the bare blend (only the AnimationPlayer advanced: every bone the clips
## turn, the hips in a roll too), the figure stepped in full and in the crowd's light step (the arms). The AnimationPlayer's
## own cross-fade turned the upper arm 168 degrees in one step in the middle of a fade out of `attack`, and the hand went
## 91 cm: it takes each clip's turn from the bone's rest the shorter way round, and that changes sides where a clip turns a
## bone past half a turn.
## A bone turns over where it goes more than TURN further in a step than the clips turn it in that step between them: the
## fade's own share is a fourteenth of the way from one pose to the other. A hand jumps where it goes more than JUMP in one
## step and more than twice as far as in the steps beside it.
## And, in the bare blend: clips begun one after another before the fade into each is over; two changed about every few steps,
## between which every bone has to stay; the fade's end; a clip begun again at its end; a clip that has its pose at once, begun
## after stop(), put on the player by a host or taken back by one; and play() leaves the clips alone, which every figure of
## the body shares. PASS or FAIL per check.
const BODIES := ["mpfb_male", "mpfb_female"]
const CLIPS := ["attack", "slash_left", "slash_right", "slash_up", "thrust", "parry", "parry_2h", "block", "hit", "knock_down",
	"dodge_roll", "kick_roundhouse", "idle", "combat_idle", "walk", "run", "talk_open", "sit"]
const MORE := ["m2m_kick_spin", "m2m_sword_attack_air_vertical", "ual_talk", "ual_interact", "beat_rug"]    # (the ual_ and m2m_ ones turn the fingers too, and not the toes)
const LOOPS := ["idle", "combat_idle", "walk", "run", "talk_open", "sit", "m2m_kick_spin", "m2m_sword_attack_air_vertical", "ual_talk", "beat_rug"]
const CUTS := [16, 32, 48]
const ARMS := ["LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand"]
const DT := 1.0 / 60.0
const FADE := 15                 # steps of a cross-fade (0.25 s)
const TURN := 30.0               # degrees: a fourteenth of half a turn is 13
const JUMP := 0.25               # metres
const ASIDE := 10.0              # degrees a bone may be further from a clip of the blend than the clips are from each other

var f := 0
var fails := 0
var passes := 0
var own := {}                    # clip -> per step from its start, the degrees it turns each bone in that step by itself
var turned := {}                 # clip -> the bones it turns
var every: Array = []            # the bones any of CLIPS turns
var arms: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		if not (OS.get_cmdline_user_args().is_empty() or body in OS.get_cmdline_user_args()):
			continue
		var fig := _figure(body)
		_measure(fig)
		for how: String in ["bare", "full", "light"]:
			_all(fig, body, how)
		_chains(fig, body)
		_to_and_fro(fig, body)
		_ends(fig, body)
		_again(fig, body)
		_at_once(fig, body)
		_clips_alone(fig, body)
		fig.free()
	print("clip_fade_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 or passes == 0 else 0)
	return true


func _figure(body: String) -> KCharFigure:
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure(body)
	root.add_child(fig)
	fig.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(8800, fig.kit, "beast_riders", "peasant", null)
	rec["hair"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	fig.apply(rec)
	fig.cloth = false
	return fig


## (angle_to goes through an arc cosine: 0.2 degrees between a pose and itself)
func _deg(a: Quaternion, b: Quaternion) -> float:
	var r := a.inverse() * b
	return rad_to_deg(2.0 * atan2(Vector3(r.x, r.y, r.z).length(), absf(r.w)))


func _step(fig: KCharFigure, how: String) -> void:
	match how:
		"bare": fig.player.advance(DT)
		"full": fig._process(DT)
		"light": fig.step_crowd_lod(DT, true)


## a clip's own turn of a bone `t` seconds in: read from the clip, no player in it
func _own_q(fig: KCharFigure, clip: String, bone: int, t: float) -> Quaternion:
	var a := fig.player.get_animation(clip)
	var k := a.find_track(NodePath("Skeleton3D:" + fig.skeleton.get_bone_name(bone)), Animation.TYPE_ROTATION_3D)
	return a.rotation_track_interpolate(k, fposmod(t, a.length) if clip in LOOPS else minf(t, a.length))


func _measure(fig: KCharFigure) -> void:
	own.clear()
	turned.clear()
	every.clear()
	arms = ARMS.map(func(n: String) -> int: return fig.skeleton.find_bone(n))
	for clip: String in CLIPS + MORE:
		var a := fig.player.get_animation(clip)
		turned[clip] = []
		for k in a.get_track_count():
			if a.track_get_type(k) == Animation.TYPE_ROTATION_3D:
				var b := fig.skeleton.find_bone(String(a.track_get_path(k).get_concatenated_subnames()))
				turned[clip].append(b)
				if clip in CLIPS and not b in every:
					every.append(b)
		var rows := []
		for k in 48 + FADE + 6:
			var row := PackedFloat32Array()
			row.resize(fig.skeleton.get_bone_count())
			rows.append(row)
		for b: int in turned[clip]:
			var was := _own_q(fig, clip, b, 0.0)
			for k in rows.size():
				var now := _own_q(fig, clip, b, (k + 1) * DT)
				rows[k][b] = _deg(now, was)
				was = now
		own[clip] = rows


func _pose(fig: KCharFigure) -> Array:
	var out := []
	for b in fig.skeleton.get_bone_count():
		out.append(fig.skeleton.get_bone_pose_rotation(b))
	return out


## one clip cut into another after `cut` steps -> {turn: how much further than the clips' own a bone goes in a step at most
## (degrees), bone, step, hand: the longest step of a hand that is a jump, or 0}
func _cut(fig: KCharFigure, how: String, a: String, cut: int, b: String) -> Dictionary:
	var sk := fig.skeleton
	var bones := every if how == "bare" else arms
	fig.looping = "idle"
	fig.play("")
	fig.play(a)
	var lead := cut if how == "bare" else mini(cut, 6)
	for k in cut - lead:
		fig.player.advance(DT)
	var hands := [[], []]
	for k in lead:
		_step(fig, how)
		if k >= lead - 2:
			hands[0].append(sk.get_bone_global_pose(arms[3]).origin)
			hands[1].append(sk.get_bone_global_pose(arms[7]).origin)
	var was := _pose(fig)
	fig.play(b)
	var out := {"turn": 0.0, "bone": "", "step": 0, "deg": 0.0, "hand": 0.0, "at": 0}
	for k in FADE + 2:
		_step(fig, how)
		var from: PackedFloat32Array = own[a][cut + k]
		var to: PackedFloat32Array = own[b][k]
		for i: int in bones:
			var now := sk.get_bone_pose_rotation(i)
			var deg := _deg(now, was[i])
			was[i] = now
			var more := deg - from[i] - to[i]
			if more > out["turn"]:
				out["turn"] = more
				out["deg"] = deg
				out["bone"] = sk.get_bone_name(i)
				out["step"] = k + 1
		hands[0].append(sk.get_bone_global_pose(arms[3]).origin)
		hands[1].append(sk.get_bone_global_pose(arms[7]).origin)
	for h: Array in hands:
		var go := []
		for k in range(1, h.size()):
			go.append((h[k] as Vector3).distance_to(h[k - 1]))
		for k in range(1, go.size() - 1):
			if go[k] > JUMP and go[k] > 2.0 * maxf(go[k - 1], go[k + 1]) and go[k] > out["hand"]:
				out["hand"] = go[k]
				out["at"] = k
	return out


func _all(fig: KCharFigure, body: String, how: String) -> void:
	var cases := [["slash_left", 30, "parry_2h"]]
	for a: String in CLIPS:
		for cut: int in CUTS:
			for b: String in CLIPS:
				if b != a:
					cases.append([a, cut, b])
	var over := []
	var jumps := []
	var most := {"turn": -1.0}
	var least := ""
	for c: Array in cases:
		var r := _cut(fig, how, c[0], c[1], c[2])
		var said := "%s at %d into %s" % c
		if r["turn"] > TURN:
			over.append("%s: %s %.0f degrees in step %d" % [said, r["bone"], r["deg"], r["step"]])
		if r["hand"] > 0.0:
			jumps.append("%s: %.0f cm in step %d" % [said, r["hand"] * 100.0, r["at"]])
		if r["turn"] > most["turn"]:
			most = r
			least = said
	var name := "%s, %s" % [body, {"bare": "the bare blend", "full": "the figure stepped in full", "light": "the figure in the light step"}[how]]
	ok("%s: no bone%s turns over in one step" % [name, "" if how == "bare" else " of an arm"], over.is_empty(), "%d of %d cross-fades do, e.g. %s" % [over.size(), cases.size(), "; ".join(over.slice(0, 3))]
		if not over.is_empty() else "%d cross-fades; %.1f degrees more than the clips' own at most: %s, %s in step %d" % [cases.size(), most["turn"], least, most["bone"], most["step"]])
	ok("%s: no hand jumps" % name, jumps.is_empty(), "%d of %d cross-fades: %s" % [jumps.size(), cases.size(), "; ".join(jumps.slice(0, 3))] if not jumps.is_empty() else "%d cross-fades" % cases.size())


## clips begun 1 to 12 steps apart, so that several fades go on at once, some of clips that turn the fingers and some not
func _chains(fig: KCharFigure, body: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8800
	var pool: Array = CLIPS + MORE + MORE
	var over := []
	var most := 0.0
	for n in 150:
		fig.play("")
		var begun := []                                          # [clip, the step it was begun in]
		var said := []
		var was := []
		var k := 0
		for c in 8:
			var clip: String = pool[rng.randi() % pool.size()]
			if c > 0 and clip == begun[-1][0]:
				continue
			fig.play(clip)
			begun.append([clip, k])
			said.append("%s at %d" % [clip, k])
			for i in rng.randi_range(1, 12) if c < 7 else FADE + 2:
				fig.player.advance(DT)
				var now := _pose(fig)
				for b in now.size():
					var more := 0.0 if was.is_empty() else _deg(now[b], was[b])
					if more > minf(most, TURN):
						for g: Array in begun:
							if k - int(g[1]) < own[g[0]].size():
								more -= own[g[0]][k - int(g[1])][b]
						most = maxf(most, more)
						if more > TURN and (over.is_empty() or over[-1][0] != n):
							over.append([n, "%s: %s %.0f degrees in step %d" % [", ".join(said), fig.skeleton.get_bone_name(b), more, k + 1]])
				was = now
				k += 1
	ok("%s: no bone turns over where a fade is cut short by the next, and that one by the next" % body, over.is_empty(), "%d of 150 chains do, e.g. %s" % [over.size(), over[0][1]]
		if not over.is_empty() else "150 chains of up to 8 clips; %.1f degrees more than the clips' own at most" % most)


## two clips changed about every few steps, as for one whose speed keeps crossing the line between a walk and a run: a bone is
## among the clips still in the blend, never far off all of them
func _to_and_fro(fig: KCharFigure, body: String) -> void:
	var most := [0.0, ""]
	for pair: Array in [["walk", "run"], ["walk", "idle"], ["dodge_roll", "run"], ["attack", "parry_2h"]]:
		var bones: Array = turned[pair[0]].filter(func(b: int) -> bool: return b in turned[pair[1]])
		for steps: int in [1, 2, 5, 8]:
			fig.play("")
			var blend := []                                          # [clip, the step it was begun in]
			for k in 90:
				if k % steps == 0:
					blend.append([pair[k / steps % 2], k])
					fig.play(blend[-1][0])
				fig.player.advance(DT)
				while blend.size() > 1 and k + 1 - int(blend[1][1]) >= FADE:
					blend.pop_front()                                # (the fade out of it is over)
				for b: int in bones:
					var now := fig.skeleton.get_bone_pose_rotation(b)
					var own_q := blend.map(func(c: Array) -> Quaternion: return _own_q(fig, c[0], b, (k + 1 - int(c[1])) * DT))
					var off := 0.0
					var wide := 0.0
					for i in own_q.size():
						off = maxf(off, _deg(own_q[i], now))
						for j in i:
							wide = maxf(wide, _deg(own_q[i], own_q[j]))
					if off - wide > most[0]:
						most = [off - wide, "%s and %s every %d steps: %s in step %d" % [pair[0], pair[1], steps, fig.skeleton.get_bone_name(b), k + 1]]
	ok("%s: with two clips changed about every few steps every bone stays between them" % body, most[0] <= ASIDE, "%.0f degrees outside them at most (%s)" % most)


## how far the skeleton is from clip `b` alone `t` seconds in: [degrees, the bone, how far the hips are from its place (m)]
func _off(fig: KCharFigure, b: String, t: float) -> Array:
	var out := [0.0, "", 0.0]
	for i: int in turned[b]:
		var deg := _deg(_own_q(fig, b, i, t), fig.skeleton.get_bone_pose_rotation(i))
		if deg > out[0]:
			out[0] = deg
			out[1] = fig.skeleton.get_bone_name(i)
	var a := fig.player.get_animation(b)
	out[2] = a.position_track_interpolate(a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D), t).distance_to(fig.skeleton.get_bone_pose_position(fig._hips))
	return out


## how far the pose has gone from `was` at most, in degrees
func _went(fig: KCharFigure, was: Array) -> float:
	var out := 0.0
	for b in was.size():
		out = maxf(out, _deg(was[b], fig.skeleton.get_bone_pose_rotation(b)))
	return out


func _ends(fig: KCharFigure, body: String) -> void:
	for c: Array in [["attack", 48, "idle"], ["walk", 20, "m2m_kick_spin"], ["ual_talk", 30, "walk"], ["dodge_roll", 32, "run"]]:
		var said := "%s, %s into %s" % [body, c[0], c[2]]
		fig.play("")
		fig.play(c[0])
		for k: int in c[1]:
			fig.player.advance(DT)
		var was := _pose(fig)
		fig.play(c[2])
		var moved := _went(fig, was)
		for k in FADE - 1:
			fig.player.advance(DT)
		var before := _off(fig, c[2], (FADE - 1) * DT)
		fig.player.advance(DT)
		var there := _off(fig, c[2], FADE * DT)
		ok("%s: begun, nothing has moved yet; in the %dth step the new clip is there alone, and not before" % [said, FADE], moved < 0.01 and before[0] > 1.0 and there[0] < 0.1 and there[2] < 0.0005,
			"%.2f degrees as it begins; %.1f off it in the step before, %.2f then (%s), the hips %.1f mm" % [moved, before[0], there[0], there[1], there[2] * 1000.0])
		var stay := 0.0
		var left: Array = turned[c[0]].filter(func(b: int) -> bool: return not b in turned[c[2]])
		for k in 3:
			for b: int in left:
				stay = maxf(stay, _deg(_own_q(fig, c[0], b, (int(c[1]) + FADE) * DT), fig.skeleton.get_bone_pose_rotation(b)))
			fig.player.advance(DT)
		if not left.is_empty():
			ok("%s: the bones the new clip does not turn stay where the old one had them at the fade's end" % said, stay < 0.1, "%d bones, %.2f degrees" % [left.size(), stay])
	# (a figure of the crowd behind the camera is stepped 0.32 s at a time, sim_crowd.gd)
	fig.play("attack")
	fig.player.advance(0.8)
	fig.play("walk")
	fig.player.advance(0.3)
	var all := _off(fig, "walk", 0.3)
	ok("%s: one step longer than the fade ends it" % body, all[0] < 0.1 and all[2] < 0.0005, "%.2f degrees off the new clip (%s), the hips %.1f mm" % [all[0], all[1], all[2] * 1000.0])


func _again(fig: KCharFigure, body: String) -> void:
	fig.play("")
	fig.play("knock_down")
	fig.player.advance(fig.player.get_animation("knock_down").length + 0.1)
	fig.player.advance(DT)
	var was := _pose(fig)
	fig.play("knock_down")
	var moved := _went(fig, was)
	var most := 0.0
	for k in FADE:
		fig.player.advance(DT)
		for b: int in turned["knock_down"]:
			var now := fig.skeleton.get_bone_pose_rotation(b)
			most = maxf(most, _deg(now, was[b]) - own["knock_down"][k][b])
			was[b] = now
	var there := _off(fig, "knock_down", FADE * DT)
	ok("%s: a clip begun again at its end goes back to its start through a fade" % body, moved < 0.01 and most < TURN and there[0] < 0.1,
		"%.2f degrees as it begins, %.1f more than its own in a step at most, %.2f off it at the end" % [moved, most, there[0]])
	fig.play("walk")
	for k in 40:
		fig.player.advance(DT)
	fig.play("walk")
	fig.player.advance(DT)
	there = _off(fig, "walk", 41 * DT)
	ok("%s: a loop begun again as it runs goes on" % body, there[0] < 0.1, "%.2f degrees off it" % there[0])


func _at_once(fig: KCharFigure, body: String) -> void:
	fig.play("attack")
	fig.player.advance(0.8)
	fig.player.stop()
	fig.play("walk")
	fig.player.seek(0.0, true)
	var there := _off(fig, "walk", 0.0)
	ok("%s: after stop() a clip has its pose at once" % body, there[0] < 0.1 and there[2] < 0.0005, "%.2f degrees off it (%s)" % [there[0], there[1]])
	fig.play("attack")
	fig.player.advance(0.8)
	fig.play("idle")
	for k in 5:
		fig.player.advance(DT)
	fig.player.stop()
	there = _off(fig, "idle", 0.0)
	ok("%s: stop() in the middle of a fade leaves the new clip's first pose" % body, there[0] < 0.1 and there[2] < 0.0005, "%.2f degrees off it (%s)" % [there[0], there[1]])
	fig.play("attack")
	fig.player.advance(0.8)
	fig.play("idle")
	for k in 5:
		fig.player.advance(DT)
	fig.player.play("walk")
	fig.player.advance(DT)
	there = _off(fig, "walk", DT)
	ok("%s: a clip a host puts on the player in the middle of a fade has its pose at once" % body, there[0] < 0.1 and there[2] < 0.0005, "%.2f degrees off it (%s)" % [there[0], there[1]])
	fig.play("attack")
	for k in 5:
		fig.player.advance(DT)
	fig.player.pause()
	fig.player.seek(0.0, true)
	there = _off(fig, "attack", 0.0)
	ok("%s: a clip paused and taken back to its start in the middle of a fade has its pose at once" % body, there[0] < 0.1 and there[2] < 0.0005 and fig.get("_fade") == null, "%.2f degrees off it (%s)" % [there[0], there[1]])


func _clips_alone(fig: KCharFigure, body: String) -> void:
	var told := [0]
	var tell := func() -> void: told[0] += 1
	for clip: String in ["walk", "hit"]:
		fig.play(clip)
		fig.player.get_animation(clip).changed.connect(tell)
	for k in 6:
		fig.play(["walk", "hit"][k % 2])
		fig.player.advance(DT)
	for clip: String in ["walk", "hit"]:
		fig.player.get_animation(clip).changed.disconnect(tell)
	ok("%s: a clip begun leaves the shared clip alone (every figure of the body builds its tracks afresh where it changes)" % body, told[0] == 0, "%d changes in 6 begun" % told[0])
