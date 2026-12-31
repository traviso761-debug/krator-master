extends RefCounted
## KBeast: KMover's sister for animals (the owner, 2026-12-28: "animals, domestic animals especially, should probably also
## be on their own version of kmover. they aren't supposed to be like trains on tracks"). KMover takes a person or a cart
## to the spot its sim wants; a beast is a body with a front: it walks the way it faces, turns no quicker than its length
## lets it, gathers way and slows, and its legs go by the ground it covers.
##
## A sim still says where a beast ought to be (a pack train's place on its road, a herd's pen) and keeps its goods, stops
## and times. This decides only where the body is drawn, so nothing here is read back by a sim. Plain data on the beast's
## own dictionary (keys `bm_*`); no node is touched but by `legs`, which plays the clip. Times are WORLD seconds
## (`world_s` of the game minutes gone, so a faster clock moves it faster and a held one stands it still).
##
##   const KBeast := preload("res://krator/kbeast.gd")
##   KBeast.go(b, goal, dt, pace, o)          one step toward a spot            -> {pos, yaw, v, moving}
##   KBeast.on_road(b, want, dir, dt, pace, o)  beside a sim's place on a road  -> the same
##   KBeast.graze(b, pen, others, dt, pace, o)  about a pen by itself           -> the same
##   KBeast.legs(rec, v, dt)                  its clip at the rate of its ground speed

const KGamePaceRef := preload("res://krator/game_pace.gd")

const Bestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const ACCEL := 0.9                      # m/s each second, gathering way or slowing
const HURRY := 1.45                     # the most over its pace a beast goes to catch up with its place
const STEP_S := 0.2
const LAPSE_S := 8.0                    # a frame that covers more than this (a clock run fast) sets it down on its place
const KEEP_RIGHT_M := 1.1               # on a road it keeps this far to its right, so two trains pass
const DRIFT_M := 0.45                   # ... and drifts this much either way
const AHEAD_M := 3.0                    # it looks this far along the road, which rounds a corner
const LOST_M := 14.0                    # further than this from its place it is set down there


## the world seconds a span of game minutes is
static func world_s(game_min: float) -> float:
	return maxf(0.0, game_min) / maxf(1e-6, KGamePaceRef.game_min(1.0))


## the ground each species' own walk (and run) clip covers in a second at rate 1, measured from its drawn feet
## (2026-12-28; the listed `stride_mps` is the pace it goes at, for most of them more than the clip covers, so it slid).
## One left out hops, crawls or swims, or its feet hardly stir: its listed pace stands
const CLIP_MS := {
	"yak": [0.82],
	"mule": [0.87],
	"donkey": [0.76],
	"bactrian-camel": [0.94],
	"pack-glyptodont": [0.57],
	"water-buffalo": [0.85],
	"horse": [0.86],
	"dromedary": [1.46],
	"goat": [0.49],
	"sheep": [0.50],
	"llama": [0.75],
	"vicuna": [0.71, 2.79],
	"hill_pony": [0.91, 3.63],
	"mule_rigged": [0.98, 3.91],
	"herding_dog": [0.44, 1.77],
	"fc_jarnhold_highland_garron": [1.66],
	"dasri_train_salt_dromedary": [2.13],
	"strongbow_basalt_mule": [1.62],
	"rust_crab": [0.25],
	"vapora_wader": [1.09],
	"crater_caribou": [1.53],
	"suevite_lynx": [0.59],
	"thermal_macaque": [0.32],
	"dalab-lizard": [0.70],
	"rift-pack-hexapod": [0.37],
	"great-aurochs": [1.74],
	"two-snout-mammoth": [1.56],
	"abyss_riding_lizard": [0.20, 0.40],
	"abyss_pack_lizard": [0.18],
	"abyss_marsh_emu": [1.09, 3.71],
	"outlands_pack_ostrich": [0.73, 1.47],
	"outlands_runnerbird": [0.22, 0.40],
	"wild_desert_coyote": [0.36, 1.39],
	"abyss_flamingo": [0.83],
	"br_giant_spider": [1.64, 2.97],
	"br_ridge_raptor": [1.17, 2.90],
	"br_arena_tiger": [1.03, 2.37],
	"br_threehorn_tricorn": [1.28, 2.93],
	"br_hardshell_glyptodont": [0.64, 1.43],
	"br_jungle_mammoth": [1.24, 2.77],
	"br_staghorn_beetle": [0.63, 1.10],
	"br_draught_millipede": [0.52, 1.02],
	"br_loyalist_land_crab": [0.78, 1.42],
	"kor_silk_colony_spider": [0.40],
	"kor_tepui_toad_steed": [0.42],
	"pm_cliff_pronghorn": [0.82],
	"ash_runner": [0.67],
	"ash_staghorn_beetle_mount": [0.69, 1.01],
	"ash_draught_millipede_herd": [0.56, 1.01],
	"dv_chivalric_destrier": [0.54, 0.79],
	"dv_crookwash_tur": [0.35, 0.51],
	"voth_elephant_bug": [5.88, 10.19],
	"voth_giant_beetle": [1.14, 1.75],
	"voth_pit_lizard": [0.61, 1.30],
	"scyvoi_aux_fire_salamander": [0.53, 1.13],
	"farside_kelp_goat": [0.32, 0.49],
	"battered_sound_seal": [0.22, 0.49],
	"anc_watcher": [1.25, 3.32],
	"anc_trooper": [2.37, 3.80],
	"anc_tripod": [2.58, 5.02],
	"anc_lifter": [1.65, 3.49],
	"anc_mender": [0.27, 0.62],
	"rs_giant_sea_lion": [0.21],
	"zeijani_cave_olm_salamander": [0.26],
	"throne_maleo_geothermal_bird": [0.47],
	"rs_wild_coconut_crab": [0.42],
	"islander_village_taro_pig": [0.23],
	"scyvoi_fire_salamander_riding": [0.54, 1.15],
	"scyvoi_fire_salamander_war_barded": [0.58, 1.25],
	"scyvoi_fire_salamander_draught_yoke": [0.66, 1.41],
}


## the ground its walk clip covers, m/s; `listed` where it was not measured
static func walk_clip_ms(species: String, listed: float) -> float:
	var c: Array = CLIP_MS.get(species, [])
	return float(c[0]) if c.size() > 0 else listed


## ... and its run clip, 0 where it has none measured
static func run_clip_ms(species: String) -> float:
	var c: Array = CLIP_MS.get(species, [])
	return float(c[1]) if c.size() > 1 else 0.0


## the pace it ambles at while it feeds: its walk clip's own, never over its listed pace
static func amble_ms(rec: Dictionary) -> float:
	var listed: float = float(rec.get("stride_mps", 1.4))
	return clampf(walk_clip_ms(str(rec.get("species", "")), listed), 0.3, listed)


## a species' body, nose to tail, metres (the rigs' own measure, KCombatBestiary.BODY)
static func length_of(species: String) -> float:
	var b: Variant = Bestiary.BODY.get(species)
	if b is Array and (b as Array).size() >= 2:
		return float((b as Array)[0]) + float((b as Array)[1])
	var f: Array = Bestiary.FAUNA.get(species, [])
	if f.size() > 1 and f[1] is Array and (f[1] as Array).size() >= 3:
		return float((f[1] as Array)[2])
	return 2.4


## its lie on the ground under its four corners. `ground` anything with terrain_h(x, z)
static func lie(ground: Object, p: Vector2, yaw: float, length: float) -> Vector3:
	if ground == null:
		return Vector3(0.0, yaw, 0.0)
	var f := Vector2(sin(yaw), cos(yaw)) * length * 0.35
	var s := Vector2(cos(yaw), -sin(yaw)) * length * 0.18
	var rise: float = float(ground.call("terrain_h", p.x + f.x, p.y + f.y)) - float(ground.call("terrain_h", p.x - f.x, p.y - f.y))
	var tilt: float = float(ground.call("terrain_h", p.x + s.x, p.y + s.y)) - float(ground.call("terrain_h", p.x - s.x, p.y - s.y))
	return Vector3(clampf(-atan2(rise, 2.0 * f.length()), -0.35, 0.35), yaw, clampf(atan2(tilt, 2.0 * s.length()), -0.22, 0.22))


static func place(b: Dictionary, pos: Vector2, yaw: float) -> void:
	b["bm_p"] = pos
	b["bm_yaw"] = yaw
	b["bm_v"] = 0.0


## one step toward `goal`. `o`: len (its body, m), top (its most, m/s), stop (metres from the goal it halts), slow (true:
## it slows to stand at the goal; false: the goal runs ahead of it)
static func go(b: Dictionary, goal: Vector2, dt: float, pace: float, o: Dictionary = {}) -> Dictionary:
	if not (b.get("bm_p") is Vector2):
		place(b, goal, float(o.get("yaw", 0.0)))
	var length: float = float(o.get("len", 2.4))
	var top: float = float(o.get("top", pace))
	var stop: float = float(o.get("stop", 0.35))
	var p: Vector2 = b["bm_p"]
	var yaw: float = b["bm_yaw"]
	var v: float = b["bm_v"]
	var yaw0 := yaw
	var left := minf(dt, LAPSE_S)
	while left > 1e-6:
		var h := minf(left, STEP_S)
		left -= h
		var d := goal - p
		var dist := d.length()
		var want := 0.0
		if dist > stop and not bool(o.get("hold", false)):
			var off := wrapf(atan2(d.x, d.y) - yaw, -PI, PI)
			# (the longer the body the wider it turns; at a stand it shuffles round)
			var rate := 0.35 + 1.6 * v / maxf(1.0, length)
			yaw += clampf(off, -rate * h, rate * h)
			want = top * clampf(cos(off), 0.12, 1.0)
			if bool(o.get("slow", true)):
				want = minf(want, sqrt(2.0 * ACCEL * maxf(0.0, dist - stop)) + 0.05)
		v = move_toward(v, want, ACCEL * h)
		p += Vector2(sin(yaw), cos(yaw)) * v * h
	b["bm_p"] = p
	b["bm_yaw"] = wrapf(yaw, -PI, PI)
	b["bm_v"] = v
	# (feet go round as well as forward)
	var feet := maxf(v, absf(wrapf(yaw - yaw0, -PI, PI)) / maxf(dt, 1e-4) * length * 0.25) if dt > 0.0 else 0.0
	return {"pos": p, "yaw": b["bm_yaw"], "v": feet, "moving": feet > 0.05}


## beside the place its sim gives it on a road: `at` that place, `ahead` the road AHEAD_M further on, `dir` the way it goes
## there, `on` whether the sim has it moving. It walks its own line near the road's and evens out its lag by its pace
static func on_road(b: Dictionary, at: Vector2, ahead: Vector2, dir: Vector2, on: bool, dt: float, pace: float, o: Dictionary = {}) -> Dictionary:
	var right := Vector2(-dir.y, dir.x)
	var ph: float = float(b.get("bm_ph", float(o.get("seed", 0)) * 2.399))
	ph += dt * 0.11
	b["bm_ph"] = ph
	var kr: float = float(o.get("keep_right", KEEP_RIGHT_M))
	var dr: float = float(o.get("drift", DRIFT_M))
	var side: float = kr + dr * (0.65 * sin(ph) + 0.35 * sin(ph * 2.3 + 1.7))
	var here := at + right * side
	if not (b.get("bm_p") is Vector2) or (b["bm_p"] as Vector2).distance_to(here) > LOST_M or dt > LAPSE_S:
		place(b, here, atan2(dir.x, dir.y))
		b["bm_v"] = pace if on else 0.0
		return {"pos": here, "yaw": b["bm_yaw"], "v": b["bm_v"], "moving": on}
	var lag: float = (here - (b["bm_p"] as Vector2)).dot(dir)
	var oo := o.duplicate()
	if on:
		oo["slow"] = false
		oo["stop"] = 0.0
		oo["top"] = clampf(pace * (1.0 + 0.22 * lag), pace * 0.35, pace * HURRY)
		return go(b, ahead + right * side, dt, pace, oo)
	# standing: it comes up to its place and halts; a step past it is let be
	oo["hold"] = lag < 0.6
	return go(b, here, dt, pace, oo)


## about a pen by itself: it stands and feeds a while, picks a spot, ambles there. `pen` {c, hx, hz: half its sides};
## `others` the spots of the beasts beside it. `o`: id (its draws' seed), rest [least, most] seconds feeding
static func graze(b: Dictionary, pen: Dictionary, others: Array, dt: float, pace: float, o: Dictionary = {}) -> Dictionary:
	var length: float = float(o.get("len", 2.4))
	if not (b.get("bm_p") is Vector2):
		place(b, pen["c"], float(o.get("yaw", 0.0)))
	var rest: Array = o.get("rest", [14.0, 70.0])
	if not b.has("bm_wait"):
		b["bm_wait"] = _draw(b, o) * float(rest[1])
	var p: Vector2 = b["bm_p"]
	var crowded := _nearest(p, others) < length * 0.8
	if crowded:
		b["bm_wait"] = minf(float(b["bm_wait"]), 2.0)      # (one lies across it: it does not stay to feed there)
	if float(b["bm_wait"]) > 0.0:
		b["bm_wait"] = float(b["bm_wait"]) - dt
		if float(b["bm_wait"]) <= 0.0:
			var best := p
			var bc := -INF
			for _k: int in range(6):
				var q: Vector2 = (pen["c"] as Vector2) + Vector2((_draw(b, o) * 2.0 - 1.0) * float(pen["hx"]), (_draw(b, o) * 2.0 - 1.0) * float(pen["hz"]))
				# (somewhere clear of the rest, near rather than far, and not behind it)
				var c := minf(_nearest(q, others), length * 2.0) * (3.0 if crowded else 1.0) - 0.15 * q.distance_to(p) \
					- 0.6 * absf(wrapf(atan2(q.x - p.x, q.y - p.y) - float(b["bm_yaw"]), -PI, PI))
				if c > bc:
					bc = c
					best = q
			b["bm_goal"] = best
			b["bm_go_t"] = 0.0
		var oh := o.duplicate()
		oh["hold"] = true
		return go(b, p, dt, pace, oh)
	b["bm_go_t"] = float(b["bm_go_t"]) + dt
	var oo := o.duplicate()
	oo["stop"] = 0.6
	# one in the way it means to go: it stops and feeds there instead
	var way := ((b["bm_goal"] as Vector2) - p).normalized()
	for q2: Vector2 in others:
		var d := q2 - p
		if d.length() < length * 1.05 and d.normalized().dot(way) > 0.35:
			oo["hold"] = true
	var r := go(b, b["bm_goal"], dt, pace, oo)
	if (b["bm_goal"] as Vector2).distance_to(r["pos"]) <= 0.65 or oo.has("hold") and float(b["bm_v"]) < 0.02 or float(b["bm_go_t"]) > 90.0:
		b["bm_wait"] = lerpf(float(rest[0]), float(rest[1]), _draw(b, o))
	return r


## its clip at the rate of the ground it covers. `rec` a KratorCaravanSpawner beast (anim_player, move_clip, idle_clip,
## its species, stride_mps). The legs go up to twice their clip's rate; past that a runner runs
static func legs(rec: Dictionary, v: float, dt: float) -> void:
	var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
	if ap == null or not is_instance_valid(ap) or dt <= 0.0:
		return
	var sp := str(rec.get("species", ""))
	var stride: float = maxf(0.2, walk_clip_ms(sp, float(rec.get("stride_mps", 1.4))))
	var run_ms := run_clip_ms(sp)
	var clip := str(rec.get("idle_clip", ""))
	var rate := 1.0
	if v > 0.05:
		clip = str(rec.get("move_clip", "walk"))
		if run_ms > stride and v > stride * 2.0 and v > run_ms * 0.5 and ap.has_animation("run"):
			clip = "run"
			stride = run_ms
		rate = clampf(v / stride, 0.15, 2.0)
	if clip != "" and ap.has_animation(clip) and (str(rec.get("current_clip", "")) != clip or not ap.is_playing()):
		ap.play(clip, 0.25)
		rec["current_clip"] = clip
	ap.advance(minf(dt, 0.12) * rate)


static func _nearest(q: Vector2, others: Array) -> float:
	var out := INF
	for p: Vector2 in others:
		out = minf(out, p.distance_to(q))
	return out


## a draw in 0..1 of the beast's own, by its id and how many it has had
static func _draw(b: Dictionary, o: Dictionary) -> float:
	b["bm_n"] = int(b.get("bm_n", 0)) + 1
	# (the hashes of h:1 and h:2 are one apart: mixed, or every draw is the same)
	var h: int = hash("%s:%d" % [str(o.get("id", "beast")), int(b["bm_n"])]) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	h = ((h ^ (h >> 16)) * 0x45d9f3b) & 0xffffffff
	return float((h ^ (h >> 16)) & 0xffffff) / 16777216.0
