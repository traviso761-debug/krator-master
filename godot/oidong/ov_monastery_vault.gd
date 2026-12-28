extends RefCounted
## The Procrastinator and its eight sealed things (PLAN-MONASTERY.md M5, settlements/longsong/src/40-ls-plan.js & 66-ls-vault.js):
##   - Turns the Procrastinator wheel (page (0, -62, 160), wheelR=7.2, wheelH=19, turn=0.035 rad/s = 1 turn / 3 min)
##     with burning golden glyph bands and turning spokes as long as `procrastinator_intact` is true.
##   - Populates the sealed niches with REAL rigged extraplanar entities from charactermodels (KCharFigure,
##     people="extraplanar", the seven sealed-entity presets made for this vault in
##     godot/tools/godot_native_garments/longsong_monastery_native.py: ls_001_chronophage .. ls_007_rift_hound),
##     each standing on its SealPedestal_Base behind a VaultLattice (longsong_vault_seals_kit.glb), its SealPlaque at the mouth.
##   - The wheel itself is longsong_procrastinator_wheel.glb (ProcrastinatorRoot: plinth, axle, Pivot_WheelDrum with the
##     intact and fractured drums); the procedural drum below is only the fallback when the kit is not in the checkout.
##   - Marks every sealed extraplanar entity as a HOSTILE NPC (`hostile = true`, `faction = "extraplanar"`).
##   - Applies the `temporal_frozen` status while `procrastinator_intact == true`:
##       * Freezes animation & hostile AI mid-lunge/pose
##       * Applies `ov_temporal_freeze.gdshader` making them look faded and red-shifted
##       * Holds the 7 solid lattice colliders active
##   - If `set_procrastinator_intact(false)` is called (Procrastinator stopped/damaged):
##       * Stops the wheel & dims its burning glyph bands
##       * Strips `temporal_frozen` from every extraplanar NPC, restoring full PBR materials & animations
##       * Drops the lattice barriers and unleashes them as live hostile NPCs pursuing & attacking the player.

const KTexWire := preload("res://krator/ktex_wire.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const WHEEL_GLB := "res://data/oidong/longsong_procrastinator_wheel.glb"
const SEALS_GLB := "res://data/oidong/longsong_vault_seals_kit.glb"
const PEDESTAL_H := 0.36 # SealPedestal_Base's top: the sealed things stand on it
const TEMPORAL_FREEZE_SHADER := preload("res://oidong/ov_temporal_freeze.gdshader")
const CHAR_DIR := "res://data/characters"

const HALL_C := Vector3(0.0, -62.0, 160.0)
const HALL_R := 26.0
const HALL_H := 34.0
const WHEEL_R := 7.2
const WHEEL_H := 19.0
const WHEEL_Y0 := -57.0
const WHEEL_TURN := 0.035 # rad/s (1 turn in ~3 minutes)
const NICHE_W := 7.6
const NICHE_D := 8.5
const NICHE_H := 11.0

const SEALS := [
	{"id": "LS-001", "name": "The Hungry Hour", "cls": "HELD", "form": "shade",
		"tier": "ls_001_chronophage", "body": "mpfb_male", "scale": 2.35, "pose_clip": "xp_frozen_strain", "pose_t": 1.2, "seed": 81001,
		"species": "medusa", "stance": KCombatBrain.Stance.AGGRESSIVE, "atk": 78.0, "def": 68.0, "ma": 82.0, "dodge": 74.0, "str": 80.0,
		"ability": {"id": "chrono_lunge", "cd": 6.0, "range": 10.0, "dmg": 34.0, "poise_dmg": 28.0}},
	{"id": "LS-002", "name": "The Bell That Rings Backward", "cls": "SLOWED", "form": "bell",
		"tier": "ls_002_hollow_bell", "body": "mpfb_male", "scale": 1.85, "pose_clip": "xp_frozen_strain", "pose_t": 0.6, "seed": 81002,
		"species": "archon", "stance": KCombatBrain.Stance.GUARD, "atk": 70.0, "def": 85.0, "ma": 72.0, "dodge": 64.0, "str": 76.0,
		"ability": {"id": "retrograde_toll", "cd": 8.0, "range": 12.0, "dmg": 26.0, "poise_dmg": 42.0}},
	{"id": "LS-003", "name": "The Unfinished Fire", "cls": "SLOWED", "form": "fire",
		"tier": "ls_003_ashen_weaver", "body": "mpfb_female", "scale": 2.05, "pose_clip": "xp_frozen_strain", "pose_t": 1.6, "seed": 81003,
		"gait": "walk", "move_speed": 2.9, # it goes on its feet (the other six float): what the walk covers at its size
		"species": "revenant", "stance": KCombatBrain.Stance.AGGRESSIVE, "atk": 82.0, "def": 66.0, "ma": 78.0, "dodge": 70.0, "str": 84.0,
		"ability": {"id": "black_flame_sweep", "cd": 7.0, "range": 9.0, "dmg": 38.0, "poise_dmg": 24.0}},
	{"id": "LS-004", "name": "The Moth of Many Eyes", "cls": "HELD", "form": "moth",
		"tier": "ls_004_glass_seraph", "body": "mpfb_female", "scale": 2.25, "pose_clip": "xp_frozen_strain", "pose_t": 0.9, "seed": 81004,
		"species": "seraph", "stance": KCombatBrain.Stance.EVASIVE, "atk": 74.0, "def": 72.0, "ma": 76.0, "dodge": 88.0, "str": 70.0,
		"ability": {"id": "myriad_gaze", "cd": 6.5, "range": 14.0, "dmg": 28.0, "poise_dmg": 36.0}},
	{"id": "LS-005", "name": "The Falling Drop", "cls": "STILL", "form": "drop",
		"tier": "ls_005_folded_witness", "body": "mpfb_female", "scale": 1.75, "pose_clip": "xp_frozen_strain", "pose_t": 0.3, "seed": 81005,
		"species": "djinn", "stance": KCombatBrain.Stance.BALANCED, "atk": 76.0, "def": 74.0, "ma": 80.0, "dodge": 82.0, "str": 72.0,
		"ability": {"id": "phase_deluge", "cd": 7.5, "range": 11.0, "dmg": 32.0, "poise_dmg": 38.0}},
	{"id": "LS-006", "name": "The Second Sun", "cls": "HELD", "form": "sun",
		"tier": "ls_006_salt_sovereign", "body": "mpfb_male", "scale": 2.35, "pose_clip": "xp_frozen_strain", "pose_t": 1.4, "seed": 81006,
		"species": "archon", "stance": KCombatBrain.Stance.AGGRESSIVE, "atk": 88.0, "def": 80.0, "ma": 86.0, "dodge": 72.0, "str": 92.0,
		"ability": {"id": "solar_flare_nova", "cd": 9.0, "range": 15.0, "dmg": 46.0, "poise_dmg": 48.0}},
	{"id": "LS-007", "name": "The Smiling Door", "cls": "HELD", "form": "door",
		"tier": "ls_007_rift_hound", "body": "mpfb_male", "scale": 1.95, "pose_clip": "xp_frozen_strain", "pose_t": 2.0, "seed": 81007,
		"species": "extraplanar", "stance": KCombatBrain.Stance.BALANCED, "atk": 80.0, "def": 78.0, "ma": 78.0, "dodge": 70.0, "str": 84.0,
		"ability": {"id": "threshold_pull", "cd": 7.0, "range": 12.0, "dmg": 30.0, "poise_dmg": 40.0}},
	{"id": "LS-008", "name": "(left blank)", "cls": "UNWRITTEN", "form": "empty",
		"tier": "", "body": "", "scale": 1.0, "pose_clip": "", "pose_t": 0.0, "seed": 81008},
]

var monastery_node: Node3D = null
var root: Node3D = null
var combat_director: KCombatDirector = null
var combat_links: KCombatLinks = null
var ops_wing: Node3D = null # notified on Procrastinator breach/restore
var wheel_pivot: Node3D = null
var wheel_kit: Node3D = null
var wheel_intact_group: Node3D = null
var wheel_fractured_group: Node3D = null
var lattices: Array = [] # [{intact: Node3D, breached: Node3D}] per sealed niche (longsong_vault_seals_kit.glb)
var glyph_mats: Array = []
var lattice_colliders: Array = []
var entities: Array = [] # Array[Dictionary]: hostile extraplanar NPC records with KCombatBrain & abilities
var procrastinator_intact := true
var t_accum := 0.0

var stats := {
	"seals": 0,
	"extraplanar": 0,
	"hostile_npcs": 0,
	"combat_brains": 0,
	"temporal_frozen": 0,
	"ability_casts": 0,
	"colliders": 0,
	"field_tris_cleared": 0,
	"wheel_turning": false,
	"procrastinator_intact": true,
}


static func niche_angle(k: int) -> float:
	return (float(k) + 0.5) / 8.0 * TAU - PI * 0.5


## the sealed ones still to be made (`defer_figures`: [seal, position, yaw]), one a call of `spawn_next` on the main thread:
## rigged figures share caches with every crowd, so a build on a worker leaves them (xanadu/xa_longsong_mount.gd)
var defer_figures := false
var _due: Array = []


func spawn_next() -> bool:
	if _due.is_empty():
		return false
	var d: Array = _due.pop_front()
	var ent := _spawn_hostile_extraplanar_npc(d[0], d[1], d[2])
	if not ent.is_empty():
		entities.append(ent)
		stats["extraplanar"] = entities.size()
		stats["hostile_npcs"] = entities.size()
		_apply_temporal_freeze_status(ent, procrastinator_intact)
	return not _due.is_empty()


func build(p_monastery_node: Node3D) -> Dictionary:
	monastery_node = p_monastery_node
	if monastery_node == null:
		return stats
	root = Node3D.new()
	root.name = "ProcrastinatorVault"
	monastery_node.add_child(root)

	combat_links = KCombatLinks.new()
	combat_director = KCombatDirector.new(combat_links)
	combat_director.name = "VaultCombatDirector"  # ticked in update() once the procrastinator is breached
	root.add_child(combat_director)

	stats["field_tris_cleared"] = _clear_opaque_seal_fields()
	_build_turning_wheel()
	_build_seals()
	if not lattices.is_empty():
		stats["baked_bar_tris_cleared"] = _clear_baked_bars()
	set_procrastinator_intact(true)
	return stats


## the case's own bronze bars across each niche mouth (66-ls-vault.js: nine uprights and three rails, 0.3 m out of the
## mouth) taken out once the kit's VaultLattice stands in that plane, so the two lattices do not fight
func _clear_baked_bars() -> int:
	var mo: Array = monastery_node.get_meta("origin", [0.0, 0.0, 0.0])
	var dropped_total := 0
	for grp in ["Buckets", "IndoorShells"]:
		var g := monastery_node.get_node_or_null(grp)
		if g == null:
			continue
		for bk in g.get_children():
			var mi := bk as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				continue
			var arr := mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if I.is_empty():
				continue
			var off := mi.position + Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
			var keep := PackedInt32Array()
			keep.resize(I.size())
			var nk := 0
			var dropped := 0
			for t in range(0, I.size(), 3):
				var c := (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0 + off
				if c.y >= HALL_C.y - 0.05 and c.y <= HALL_C.y + NICHE_H + 0.2:
					var rx := c.x - HALL_C.x
					var rz := c.z - HALL_C.z
					var r := sqrt(rx * rx + rz * rz)
					if r > HALL_R + 0.08 and r < HALL_R + 0.62:
						var ang := atan2(rz, rx)
						var hit := false
						for k in range(8):
							if str((SEALS[k] as Dictionary)["form"]) == "empty":
								continue
							var da := absf(fposmod(ang - niche_angle(k) + PI, TAU) - PI)
							if da * HALL_R < NICHE_W * 0.5 + 0.25:
								hit = true
								break
						if hit:
							dropped += 1
							continue
				keep[nk] = I[t]
				keep[nk + 1] = I[t + 1]
				keep[nk + 2] = I[t + 2]
				nk += 3
			if dropped == 0:
				continue
			dropped_total += dropped
			if nk == 0:
				mi.visible = false
				continue
			keep.resize(nk)
			arr[Mesh.ARRAY_INDEX] = keep
			var mat := mi.mesh.surface_get_material(0)
			var fmt: int = mi.mesh.surface_get_format(0)
			var nm := ArrayMesh.new()
			var cflags := 0
			for ch in range(4):
				var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
				cflags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
			nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, cflags)
			nm.surface_set_material(0, mat)
			for mk in mi.mesh.get_meta_list():
				nm.set_meta(mk, mi.mesh.get_meta(mk))
			mi.mesh = nm
	return dropped_total


## Remove the opaque baked blue field cylinders inside the 8 seal niches (from 66-ls-vault.js)
## so the frozen red-shifted extraplanar entities behind the bronze bars are clearly visible.
func _clear_opaque_seal_fields() -> int:
	var mo: Array = monastery_node.get_meta("origin", [0.0, 0.0, 0.0])
	var centers: Array[Vector2] = []
	for k in range(8):
		var a := niche_angle(k)
		centers.append(Vector2(HALL_C.x + cos(a) * (HALL_R + NICHE_D * 0.52), HALL_C.z + sin(a) * (HALL_R + NICHE_D * 0.52)))
	var dropped_total := 0
	for grp in ["Buckets", "IndoorShells"]:
		var g := monastery_node.get_node_or_null(grp)
		if g == null:
			continue
		for bk in g.get_children():
			var mi := bk as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				continue
			var arr := mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if I.is_empty():
				continue
			var off := mi.position + Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
			var keep := PackedInt32Array()
			keep.resize(I.size())
			var nk := 0
			var dropped := 0
			for t in range(0, I.size(), 3):
				var c := (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0 + off
				var hit := false
				if c.y >= HALL_C.y + 0.15 and c.y <= HALL_C.y + NICHE_H - 0.15:
					var c2 := Vector2(c.x, c.z)
					for nc: Vector2 in centers:
						if c2.distance_squared_to(nc) <= 4.15 * 4.15:
							hit = true
							break
				if hit:
					dropped += 1
					continue
				keep[nk] = I[t]
				keep[nk + 1] = I[t + 1]
				keep[nk + 2] = I[t + 2]
				nk += 3
			if dropped == 0:
				continue
			if nk == 0:
				mi.visible = false
				dropped_total += dropped
				continue
			keep.resize(nk)
			arr[Mesh.ARRAY_INDEX] = keep
			var mat := mi.mesh.surface_get_material(0)
			var fmt: int = mi.mesh.surface_get_format(0)
			var nm := ArrayMesh.new()
			var cflags := 0
			for ch in range(4):
				var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
				cflags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
			nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, cflags)
			nm.surface_set_material(0, mat)
			for mk in mi.mesh.get_meta_list():
				nm.set_meta(mk, mi.mesh.get_meta(mk))
			mi.mesh = nm
			dropped_total += dropped
	return dropped_total


func set_procrastinator_intact(intact: bool) -> void:
	procrastinator_intact = intact
	stats["procrastinator_intact"] = intact
	stats["wheel_turning"] = intact

	# Toggle lattice colliders: solid while intact, breached when Procrastinator fails
	for sb_v: Variant in lattice_colliders:
		var sb := sb_v as StaticBody3D
		if sb != null:
			sb.collision_layer = 1 if intact else 0
			sb.collision_mask = 1 if intact else 0

	# The kit's drums and lattices: the intact ones while it turns, the fractured drum and burst lattices once it stops
	if wheel_intact_group != null:
		wheel_intact_group.visible = intact
	if wheel_fractured_group != null:
		wheel_fractured_group.visible = not intact
	for l_v: Variant in lattices:
		var l: Dictionary = l_v
		var li := l.get("intact") as Node3D
		var lb := l.get("breached") as Node3D
		if li != null:
			li.visible = intact
		if lb != null:
			lb.visible = not intact
			for sb: Node in lb.find_children("*", "StaticBody3D", true, false):
				(sb as StaticBody3D).collision_layer = 0 if intact else 1
				(sb as StaticBody3D).collision_mask = 0 if intact else 1

	# Dim or re-ignite the wheel's burning glyph bands
	for m_v: Variant in glyph_mats:
		var sm := m_v as StandardMaterial3D
		if sm != null:
			sm.emission_energy_multiplier = 2.6 if intact else 0.08

	# Apply or remove temporal freezing status on every hostile extraplanar NPC
	var frozen_cnt := 0
	for ent_v: Variant in entities:
		var ent: Dictionary = ent_v
		_apply_temporal_freeze_status(ent, intact)
		if bool(ent.get("temporal_frozen", false)):
			frozen_cnt += 1
	stats["temporal_frozen"] = frozen_cnt
	if ops_wing != null and ops_wing.has_method("notify_procrastinator_breach"):
		ops_wing.call("notify_procrastinator_breach", intact)


func _apply_temporal_freeze_status(ent: Dictionary, frozen: bool) -> void:
	ent["temporal_frozen"] = frozen
	ent["status"] = "temporal_frozen" if frozen else "hostile_active"
	var holder := ent.get("node") as Node3D
	if holder != null:
		holder.set_meta("temporal_frozen", frozen)
		holder.set_meta("status", ent["status"])

	var brain := ent.get("combat_brain") as KCombatBrain
	if brain != null:
		brain.hitstop_remaining = 999999.0 if frozen else 0.0

	var fig: KCharFigure = ent.get("fig") as KCharFigure
	if fig != null:
		if frozen:
			fig.set_process(false)
			fig.cloth = false
			if fig.player != null:
				fig.player.speed_scale = 0.0
				fig.player.pause()
		else:
			fig.set_process(brain == null) # a brain moves its figure's clip itself (KCombatBrain.tick)
			if fig.player != null:
				fig.player.speed_scale = 1.0
				fig.play("idle")
		_apply_freeze_visuals(ent, frozen)


func _apply_freeze_visuals(ent: Dictionary, frozen: bool) -> void:
	var meshes: Array = ent.get("meshes", [])
	for rec_v: Variant in meshes:
		var rec: Dictionary = rec_v
		var mi := rec["mi"] as MeshInstance3D
		if mi == null or not is_instance_valid(mi):
			continue
		if frozen:
			mi.material_override = rec["freeze_mat"] as Material
		else:
			mi.material_override = rec["orig_mat"] as Material


func update(dt: float, player_page_pos: Vector3 = Vector3(INF, INF, INF)) -> void:
	if wheel_pivot != null and procrastinator_intact:
		t_accum += dt
		wheel_pivot.rotation.y = fmod(t_accum * WHEEL_TURN, TAU)
		var pulse := 0.78 + 0.28 * sin(t_accum * 0.87) + 0.08 * sin(t_accum * 3.7)
		for m_v: Variant in glyph_mats:
			var sm := m_v as StandardMaterial3D
			if sm != null:
				sm.emission_energy_multiplier = 2.4 * pulse

	# Hostile NPC AI & KCombatDirector: completely frozen while procrastinator_intact; live combat & abilities if broken!
	if procrastinator_intact or dt <= 0.0:
		return
	if combat_director != null:
		combat_director.tick(dt) # ticks every creature's brain, and the brain its figure's clip: nothing below does so again
	for ent_v: Variant in entities:
		var ent: Dictionary = ent_v
		if bool(ent.get("temporal_frozen", false)):
			continue
		var holder := ent.get("node") as Node3D
		var fig: KCharFigure = ent.get("fig") as KCharFigure
		if holder == null:
			continue
		ent["ability_cd_rem"] = maxf(0.0, float(ent.get("ability_cd_rem", 0.0)) - dt)
		if player_page_pos.x == INF:
			continue
		var to_p := player_page_pos - holder.position
		var dist_xz := Vector2(to_p.x, to_p.z).length()
		if absf(to_p.y) < 12.0 and dist_xz <= float(ent.get("aggro_range", 28.0)):
			var yaw := atan2(to_p.x, to_p.z)
			holder.rotation.y = lerp_angle(holder.rotation.y, yaw, clampf(dt * 6.0, 0.0, 1.0))
			var near := dist_xz <= float(ent.get("attack_range", 2.8))
			var ab: Dictionary = ent.get("ability", {})
			if not ab.is_empty() and float(ent["ability_cd_rem"]) <= 0.0 and dist_xz <= float(ab.get("range", 10.0)):
				ent["ability_cd_rem"] = float(ab.get("cd", 7.0))
				ent["last_ability"] = str(ab["id"])
				ent["ai_state"] = "ability:%s" % str(ab["id"])
				stats["ability_casts"] = int(stats["ability_casts"]) + 1
				if fig != null:
					# from beyond its reach it casts off the floor, its arms out, and keeps coming on: `attack` is a lunge on planted feet
					fig.play("attack" if near else "xp_rift_cast")
			if not near:
				if not str(ent.get("ai_state", "")).begins_with("ability:"):
					ent["ai_state"] = "chase"
				var dir := Vector3(to_p.x, 0.0, to_p.z).normalized()
				holder.position += dir * float(ent.get("move_speed", 4.0)) * dt
				_loop(fig, str(ent.get("gait", "run")))
			else:
				# it gets there with an attack, its cast cut short, and stands in `idle` until its next cast
				if fig != null and str(ent.get("ai_state", "")) != "attack" and fig.player.current_animation != "attack":
					fig.play("attack")
				ent["ai_state"] = "attack"
				_loop(fig, "idle")
		else:
			ent["ai_state"] = "idle"
			_loop(fig, "idle")


## a creature's clip between its casts and attacks (its gait, or `idle`): shown at once, or when the one it is in the middle of has played out.
## What it plays is asked of its figure, not noted here: a figure changes clip by itself when one is over (KCharFigure.looping)
static func _loop(fig: KCharFigure, clip: String) -> void:
	if fig == null or fig.looping == clip:
		return
	var now := fig.player.current_animation
	if now != "" and fig.player.get_animation(now).loop_mode == Animation.LOOP_NONE:
		fig.looping = clip
	else:
		fig.play(clip)


## the delivered Procrastinator (longsong_procrastinator_wheel.glb) on the hall floor at HALL_C: its Pivot_WheelDrum turns,
## its intact and fractured drums swap on a breach, its glyph bands carry the pulse; false if the kit is missing
func _build_kit_wheel() -> bool:
	if not KitPiece.has_root(WHEEL_GLB, "ProcrastinatorRoot"):
		return false
	wheel_kit = KitPiece.place(root, WHEEL_GLB, "ProcrastinatorRoot", HALL_C, 0.0, true)
	if wheel_kit == null:
		return false
	wheel_pivot = wheel_kit.find_child("Pivot_WheelDrum", true, false) as Node3D
	wheel_intact_group = wheel_kit.find_child("WheelIntactGroup", true, false) as Node3D
	wheel_fractured_group = wheel_kit.find_child("WheelFracturedGroup", true, false) as Node3D
	if wheel_fractured_group != null:
		wheel_fractured_group.visible = false
	# the glyph bands get an own copy of their material, so the pulse and the breach dimming reach them alone
	for mi_v: Node in wheel_kit.find_children("GlyphBand*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var m := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if m == null:
				continue
			var mc := m.duplicate() as StandardMaterial3D
			mc.emission_enabled = true
			if mc.emission == Color(0, 0, 0):
				mc.emission = Color(1.0, 0.68, 0.22)
			mi.set_surface_override_material(s, mc)
			glyph_mats.append(mc)
	stats["wheel_kit"] = true
	return true


func _build_turning_wheel() -> void:
	if _build_kit_wheel():
		return
	wheel_pivot = Node3D.new()
	wheel_pivot.name = "ProcrastinatorWheelPivot"
	wheel_pivot.position = Vector3(HALL_C.x, WHEEL_Y0, HALL_C.z)
	root.add_child(wheel_pivot)

	var band_mat := StandardMaterial3D.new()
	band_mat.albedo_color = Color(1.0, 0.78, 0.34, 0.85)
	band_mat.emission_enabled = true
	band_mat.emission = Color(1.0, 0.68, 0.22)
	band_mat.emission_energy_multiplier = 2.6
	band_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	band_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	glyph_mats.append(band_mat)

	for k in range(4):
		var cyl := CylinderMesh.new()
		cyl.top_radius = WHEEL_R + 0.14
		cyl.bottom_radius = WHEEL_R + 0.14
		cyl.height = 1.35
		cyl.radial_segments = 48
		cyl.cap_top = false
		cyl.cap_bottom = false
		var mi := MeshInstance3D.new()
		mi.name = "GlyphBand%d" % k
		mi.mesh = cyl
		mi.material_override = band_mat
		mi.position = Vector3(0.0, 2.4 + float(k) * 4.4, 0.0)
		mi.layers = 3
		wheel_pivot.add_child(mi)

	var rib_mat := StandardMaterial3D.new()
	rib_mat.albedo_color = Color(0.76, 0.56, 0.22)
	rib_mat.metallic = 0.82
	rib_mat.roughness = 0.28
	KTexWire.dress(rib_mat, "metal.gold.sheet.beaten", 1.0)
	var rib_mesh := BoxMesh.new()
	rib_mesh.size = Vector3(0.32, WHEEL_H, 0.32)
	for i in range(12):
		var a := float(i) / 12.0 * TAU
		var mi := MeshInstance3D.new()
		mi.mesh = rib_mesh
		mi.material_override = rib_mat
		mi.position = Vector3(cos(a) * (WHEEL_R + 0.22), WHEEL_H * 0.5, sin(a) * (WHEEL_R + 0.22))
		mi.rotation.y = -a
		mi.layers = 3
		wheel_pivot.add_child(mi)

	var bar_mat := StandardMaterial3D.new()
	bar_mat.albedo_color = Color(0.45, 0.28, 0.14)
	bar_mat.roughness = 0.55
	KTexWire.dress(bar_mat, "wood.mahogany", 0.9)
	var bar_mesh := CylinderMesh.new()
	bar_mesh.top_radius = 0.15
	bar_mesh.bottom_radius = 0.15
	bar_mesh.height = 4.6
	for i in range(3):
		var a := float(i) / 3.0 * TAU
		var mi := MeshInstance3D.new()
		mi.mesh = bar_mesh
		mi.material_override = bar_mat
		mi.position = Vector3(cos(a) * (WHEEL_R + 2.3), 0.75, sin(a) * (WHEEL_R + 2.3))
		mi.rotation = Vector3(0.0, -a, PI * 0.5)
		mi.layers = 3
		wheel_pivot.add_child(mi)


func _build_seals() -> void:
	var has_chars := KratorSimCrowdScript.has_character_pieces()
	var xp_count := 0
	var col_count := 0

	for k in range(SEALS.size()):
		var E: Dictionary = SEALS[k]
		var a := niche_angle(k)
		var dx := cos(a)
		var dz := sin(a)
		var mx := HALL_C.x + dx * HALL_R
		var mz := HALL_C.z + dz * HALL_R
		var ix := mx + dx * NICHE_D * 0.48
		var iz := mz + dz * NICHE_D * 0.48
		var face_ry := atan2(-dx, -dz)

		var seal_node := Node3D.new()
		seal_node.name = "Seal_%s" % str(E["id"]).replace("-", "_")
		seal_node.position = Vector3(ix, HALL_C.y, iz)
		seal_node.rotation.y = face_ry
		seal_node.set_meta("seal_id", E["id"])
		seal_node.set_meta("seal_name", E["name"])
		seal_node.set_meta("seal_class", E["cls"])
		root.add_child(seal_node)

		if str(E["form"]) != "empty":
			var sb := StaticBody3D.new()
			sb.name = "LatticeCollider_%s" % str(E["id"]).replace("-", "_")
			sb.position = Vector3(mx + dx * 0.35, HALL_C.y + NICHE_H * 0.5, mz + dz * 0.35)
			sb.rotation.y = face_ry
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = Vector3(NICHE_W, NICHE_H, 0.45)
			cs.shape = bx
			sb.add_child(cs)
			root.add_child(sb)
			lattice_colliders.append(sb)
			col_count += 1

		var tier := str(E.get("tier", ""))
		var stand_y := HALL_C.y
		if _place_seal_kit(k, E, seal_node):
			stand_y = HALL_C.y + PEDESTAL_H
		if has_chars and tier != "" and defer_figures:
			_due.append([E, Vector3(ix, stand_y, iz), face_ry])
		elif has_chars and tier != "":
			var ent := _spawn_hostile_extraplanar_npc(E, Vector3(ix, stand_y, iz), face_ry)
			if not ent.is_empty():
				entities.append(ent)
				xp_count += 1

		_add_native_enhancement(seal_node, str(E["form"]))

	stats["seals"] = SEALS.size()
	stats["extraplanar"] = xp_count
	stats["hostile_npcs"] = entities.size()
	stats["colliders"] = col_count


## seal niche k dressed from longsong_vault_seals_kit.glb, in the seal node's frame (+z out of the niche, toward the wheel):
## the pedestal under the sealed thing, the lattice across the niche mouth (an intact one, and the burst one shown on a
## breach), and the seal's plaque standing on the hall floor beside the mouth. False if the kit is not in the checkout.
func _place_seal_kit(k: int, E: Dictionary, seal_node: Node3D) -> bool:
	if not KitPiece.has_root(SEALS_GLB, "SealPedestal_Base"):
		return false
	var mouth_z := NICHE_D * 0.48 - 0.35 # the seal node sits NICHE_D * 0.48 in from the mouth; the old lattice box stood 0.35 in
	KitPiece.place(seal_node, SEALS_GLB, "SealPedestal_Base", Vector3.ZERO, 0.0, true, false)
	var tag := "LS%03d" % (k + 1)
	KitPiece.place(seal_node, SEALS_GLB, "SealPlaque_" + tag, Vector3(NICHE_W * 0.5 - 0.9, 0.0, mouth_z + 1.7), 0.0, true, false)
	if str(E["form"]) != "empty":
		var li := KitPiece.place(seal_node, SEALS_GLB, "VaultLattice_Intact", Vector3(0.0, 0.0, mouth_z), 0.0, true, false)
		var lb := KitPiece.place(seal_node, SEALS_GLB, "VaultLattice_Breached", Vector3(0.0, 0.0, mouth_z), 0.0, true, false)
		# the intact lattice's own collider would stay solid through a breach: the vault's lattice boxes do that job
		if li != null:
			for sb: Node in li.find_children("*", "StaticBody3D", true, false):
				sb.get_parent().remove_child(sb)
				sb.free()
		lattices.append({"intact": li, "breached": lb})
	stats["seal_kit"] = int(stats.get("seal_kit", 0)) + 1
	return true


func _spawn_hostile_extraplanar_npc(E: Dictionary, pos: Vector3, face_ry: float) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "HostileExtraplanar_%s_%s" % [str(E["id"]).replace("-", "_"), str(E["tier"])]
	holder.position = pos
	holder.rotation.y = face_ry
	holder.scale = Vector3.ONE * float(E.get("scale", 2.0))
	holder.set_meta("hostile", true)
	holder.set_meta("faction", "extraplanar")
	holder.set_meta("seal_id", E["id"])
	holder.set_meta("seal_name", E["name"])
	holder.set_meta("tier", E["tier"])
	holder.set_meta("temporal_frozen", true)
	holder.set_meta("status", "temporal_frozen")
	root.add_child(holder)

	var kfig := KCharFigure.new()
	kfig.crowd_lite = true
	kfig.load_body(CHAR_DIR, str(E.get("body", "mpfb_male")))
	holder.add_child(kfig)
	KratorSimCrowdScript._ensure_peoples()
	var rec: Dictionary = KratorSimCrowdScript.build_cultural_record(int(E.get("seed", 81000)), kfig.kit, "extraplanar", str(E["tier"]))
	kfig.apply(rec)

	# Pose mid-action so the temporal freeze looks dramatic & caught mid-lunge
	var clip := str(E.get("pose_clip", "idle"))
	if kfig.player != null:
		if kfig.player.has_animation(clip):
			kfig.play(clip)
		elif kfig.player.has_animation("idle"):
			kfig.play("idle")
		kfig.player.advance(float(E.get("pose_t", 0.3)))
		kfig.player.speed_scale = 0.0
		kfig.player.pause()
	kfig.cloth = false
	kfig.set_process(false)

	# Build KCombatStats (7-limb HP, hover species, high-tier skills) + KCombatBrain on KCombatDirector
	var cstats := KCombatStats.new()
	cstats.species = str(E.get("species", "extraplanar"))
	cstats.is_hover_entity = cstats.species in KCombatStats.HOVER_SPECIES
	cstats.melee_attack = float(E.get("atk", 78.0))
	cstats.melee_defense = float(E.get("def", 72.0))
	cstats.martial_arts = float(E.get("ma", 78.0))
	cstats.dodge = float(E.get("dodge", 74.0))
	cstats.strength = float(E.get("str", 80.0))
	cstats.toughness = 82.0
	cstats.max_poise = 120.0
	cstats.poise = 120.0
	cstats.max_focus = 120.0

	var brain := KCombatBrain.new()
	brain.name = "CombatBrain_%s" % str(E["id"]).replace("-", "_")
	brain.setup(str(E["id"]), cstats, combat_links, combat_director, kfig)
	brain.actor_3d = holder
	brain.stance = int(E.get("stance", KCombatBrain.Stance.AGGRESSIVE))
	brain.hitstop_remaining = 999999.0
	holder.add_child(brain)
	if combat_director != null:
		combat_director.register_fighter(brain)
	stats["combat_brains"] = int(stats["combat_brains"]) + 1

	# Collect every MeshInstance3D, put on layers=3 (lit by vault OmniLights), and build per-mesh red-shifted freeze materials
	var meshes: Array = []
	_collect_freeze_meshes(kfig, meshes)

	var ab: Dictionary = (E.get("ability", {}) as Dictionary).duplicate()
	holder.set_meta("combat_ability", str(ab.get("id", "")))

	return {
		"id": str(E["id"]),
		"name": str(E["name"]),
		"tier": str(E["tier"]),
		"species": cstats.species,
		"hostile": true,
		"faction": "extraplanar",
		"aggro_range": 28.0,
		"attack_range": 3.0,
		"move_speed": float(E.get("move_speed", 4.2)),
		"gait": str(E.get("gait", "run")), # the clip it comes on with
		"ability": ab,
		"ability_cd_rem": 0.0,
		"last_ability": "",
		"combat_stats": cstats,
		"combat_brain": brain,
		"temporal_frozen": true,
		"status": "temporal_frozen",
		"ai_state": "frozen",
		"node": holder,
		"fig": kfig,
		"meshes": meshes,
	}


static func _collect_freeze_meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.layers = 3
		var orig := mi.material_override
		var src_mat: Material = orig
		if src_mat == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			src_mat = mi.get_active_material(0)
		var fmat := _make_temporal_freeze_material(src_mat)
		out.append({"mi": mi, "orig_mat": orig, "freeze_mat": fmat})
	for ch in n.get_children():
		_collect_freeze_meshes(ch, out)


static func _make_temporal_freeze_material(src: Material) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = TEMPORAL_FREEZE_SHADER
	sm.set_shader_parameter("freeze_amount", 1.0)
	sm.set_shader_parameter("fade_alpha", 0.62)
	sm.set_shader_parameter("redshift_strength", 0.92)
	if src is StandardMaterial3D:
		var std := src as StandardMaterial3D
		sm.set_shader_parameter("base_color", std.albedo_color)
		if std.albedo_texture != null:
			sm.set_shader_parameter("albedo_tex", std.albedo_texture)
			sm.set_shader_parameter("has_albedo", true)
	elif src is ShaderMaterial:
		var sh := src as ShaderMaterial
		var tex: Variant = sh.get_shader_parameter("albedo_tex")
		if tex is Texture2D:
			sm.set_shader_parameter("albedo_tex", tex)
			sm.set_shader_parameter("has_albedo", true)
		var tint: Variant = sh.get_shader_parameter("tint")
		if tint is Color:
			sm.set_shader_parameter("base_color", tint)
	return sm


static func _add_native_enhancement(parent: Node3D, form: String) -> void:
	if form == "bell":
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.68, 0.82, 1.0, 0.42)
		mat.emission_enabled = true
		mat.emission = Color(0.62, 0.78, 1.0)
		mat.emission_energy_multiplier = 2.0
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for k in range(3):
			var tor := TorusMesh.new()
			tor.inner_radius = 2.0 + float(k) * 0.75
			tor.outer_radius = tor.inner_radius + 0.05
			var mi := MeshInstance3D.new()
			mi.mesh = tor
			mi.material_override = mat
			mi.position = Vector3(0.8, 6.2, 0.0)
			mi.rotation = Vector3(0.0, 0.0, 0.6)
			mi.layers = 3
			parent.add_child(mi)
	elif form == "sun":
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.42, 0.25, 0.65)
		mat.emission_enabled = true
		mat.emission = Color(0.95, 0.25, 0.12)
		mat.emission_energy_multiplier = 3.2
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for i in range(4):
			var tor := TorusMesh.new()
			tor.inner_radius = 1.8 + float(i) * 0.35
			tor.outer_radius = tor.inner_radius + 0.07
			var mi := MeshInstance3D.new()
			mi.mesh = tor
			mi.material_override = mat
			mi.position = Vector3(0.0, 4.4, 0.0)
			mi.rotation = Vector3(0.45 * float(i), 1.1 * float(i), 0.25 * float(i))
			mi.layers = 3
			parent.add_child(mi)
	elif form == "door":
		var slit_mat := StandardMaterial3D.new()
		slit_mat.albedo_color = Color(1.0, 0.22, 0.1)
		slit_mat.emission_enabled = true
		slit_mat.emission = Color(1.0, 0.18, 0.08)
		slit_mat.emission_energy_multiplier = 4.5
		var box := BoxMesh.new()
		box.size = Vector3(0.08, 3.9, 0.12)
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.material_override = slit_mat
		mi.position = Vector3(0.95, 2.2, 0.26)
		mi.layers = 3
		parent.add_child(mi)
