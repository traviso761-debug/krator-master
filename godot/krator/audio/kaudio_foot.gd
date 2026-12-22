# KAudioFoot: what a foot lands on, and when it lands.
#   surface_of(key) -> "stone" | "wood" | "sand" | "snow" | "dirt"
#       from a floor or ground material key as the builders name them: a library family ("paving.cobble", "wood.plank",
#       "ground.park_sand", "roof.scale.slate"), a KDetail / KWeather class ("stone", "plaster", "earth"), or a plain word.
#       An unknown key falls back to FALLBACK ("dirt").
#   surface_from_ground(sample, snow := 0.0) -> the same, from the open world's ground sample (world_stream.gd's
#       {rock, wet, pave, slope}: paving and bare rock are stone, a snow cover is snow, the rest is dirt)
#   clips_for(surface, cue_clips) -> the takes of the cue sfx.foot.step (events.json) recorded on that surface
#   plants_from_animation(anim, skeleton, feet, hz) -> [{t, foot}]   foot plants read off a clip's foot bone heights
#   Tracker: plants read live off a Skeleton3D's foot bones (for figures posed by code, not by an AnimationPlayer)
# The character clips carry no event tracks (nothing in krator/character writes a method track or a contact mark), so
# plants are derived from the foot bones; when the animation side adds contact marks (events.json co_owners.animation)
# they should replace this.
extends RefCounted

const FALLBACK := "dirt"
const SURFACES := ["stone", "wood", "sand", "snow", "dirt"]
## a word in a material key -> the surface class a foot hears. Later words win over earlier ones ("ground.park_sand" is sand)
const WORDS := {
	"stone": "stone", "rock": "stone", "paving": "stone", "cobble": "stone", "brick": "stone", "marble": "stone", "tile": "stone",
	"slate": "stone", "plaster": "stone", "concrete": "stone", "metal": "stone", "glazed": "stone", "roof": "stone", "flag": "stone",
	"wood": "wood", "plank": "wood", "timber": "wood", "deck": "wood", "band": "wood", "bamboo": "wood", "thatch": "wood",
	"sand": "sand", "dune": "sand", "gravel": "sand", "scree": "sand", "ash": "sand", "shingle": "sand",
	"snow": "snow", "ice": "snow", "frost": "snow",
	"earth": "dirt", "ground": "dirt", "dirt": "dirt", "mud": "dirt", "grass": "dirt", "turf": "dirt", "soil": "dirt", "moss": "dirt",
	"cloth": "dirt", "rug": "dirt", "carpet": "dirt", "patterns": "dirt",
}
## words that only say "this is ground": a more telling word beside them wins
const WEAK := ["ground", "earth", "patterns", "roof", "band"]
## a surface class -> the clip family of the cue sfx.foot.step (its notes: stone fs-521590-*, wood fs-19292-*, sand
## fs-249933-*, snow fs-559459-*; dirt the older lotsofsounds clips)
const CLIP_FAMILY := {"stone": "fs-521590-", "wood": "fs-19292-", "sand": "fs-249933-", "snow": "fs-559459-", "dirt": "lotsofsounds-fs-"}


static func surface_of(key: Variant) -> String:
	var low := str(key).to_lower() if key != null else ""
	var found := ""
	var weak := ""
	for w: String in low.replace("/", ".").replace("_", ".").replace("-", ".").replace(":", ".").replace(" ", ".").split(".", false):
		# a trailing number is a set's index ("gravel042")
		var word := w.rstrip("0123456789")
		if WORDS.has(word):
			if WEAK.has(word):
				weak = WORDS[word]
			else:
				found = WORDS[word]
	if found != "":
		return found
	return weak if weak != "" else FALLBACK


static func is_known(key: Variant) -> bool:
	var low := str(key).to_lower() if key != null else ""
	for w: String in low.replace("/", ".").replace("_", ".").replace("-", ".").replace(":", ".").replace(" ", ".").split(".", false):
		if WORDS.has(w.rstrip("0123456789")):
			return true
	return false


static func surface_from_ground(sample: Dictionary, snow: float = 0.0) -> String:
	if float(sample.get("pave", 0.0)) > 0.5:
		return "stone"
	if snow > 0.5:
		return "snow"
	if float(sample.get("rock", 0.0)) > 0.55:
		return "stone"
	if sample.has("surface"):
		return surface_of(sample["surface"])
	return "dirt"


static func clips_for(surface: String, cue_clips: Array) -> Array:
	var pre := String(CLIP_FAMILY.get(surface, CLIP_FAMILY[FALLBACK]))
	var out := []
	for c: Variant in cue_clips:
		if String(c).begins_with(pre):
			out.append(String(c))
	return out


# ---- foot plants from a clip -------------------------------------------------------------------------------------

static func _track_for(anim: Animation, bone: String, type: int) -> int:
	for i in anim.get_track_count():
		if anim.track_get_type(i) == type:
			var p := anim.track_get_path(i)
			if p.get_subname_count() > 0 and String(p.get_subname(p.get_subname_count() - 1)) == bone:
				return i
	return -1


## a bone's height in skeleton space at time t of the clip (bones the clip does not move keep their rest)
static func _bone_y(anim: Animation, skel: Skeleton3D, chain: Array, t: float) -> float:
	var xf := Transform3D.IDENTITY
	for c: Dictionary in chain:
		var rest: Transform3D = c["rest"]
		var pos := rest.origin
		var rot := rest.basis.get_rotation_quaternion()
		if int(c["pt"]) >= 0:
			pos = anim.position_track_interpolate(int(c["pt"]), t)
		if int(c["rt"]) >= 0:
			rot = anim.rotation_track_interpolate(int(c["rt"]), t)
		xf = xf * Transform3D(Basis(rot), pos)
	return xf.origin.y


static func _chain(anim: Animation, skel: Skeleton3D, bone: int) -> Array:
	var out := []
	var b := bone
	while b >= 0:
		var nm := skel.get_bone_name(b)
		out.push_front({"rest": skel.get_bone_rest(b), "pt": _track_for(anim, nm, Animation.TYPE_POSITION_3D),
			"rt": _track_for(anim, nm, Animation.TYPE_ROTATION_3D)})
		b = skel.get_bone_parent(b)
	return out


## plants off sampled heights: a foot is down once it comes within `band` of its lowest point, and up again once it
## rises `band * 2` above it (so a foot that hovers at the ground counts once)
static func plants_from_heights(times: PackedFloat32Array, ys: PackedFloat32Array, band: float = 0.025) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if ys.is_empty():
		return out
	var lo := ys[0]
	var hi := ys[0]
	for y: float in ys:
		lo = minf(lo, y)
		hi = maxf(hi, y)
	if hi - lo < band * 2.0:
		return out
	var down := ys[0] <= lo + band
	for i in range(1, ys.size()):
		if not down and ys[i] <= lo + band:
			down = true
			out.append(times[i])
		elif down and ys[i] >= lo + band * 2.0:
			down = false
	return out


## the foot plants of a clip: [{t, foot}] in time order. `feet` are bone names (the figures' are LeftFoot, RightFoot)
static func plants_from_animation(anim: Animation, skel: Skeleton3D, feet: Array = ["LeftFoot", "RightFoot"], hz: float = 30.0) -> Array:
	var out := []
	if anim == null or skel == null or anim.length <= 0.0:
		return out
	var n := maxi(2, int(ceil(anim.length * hz)) + 1)
	for f: String in feet:
		var b := skel.find_bone(f)
		if b < 0:
			continue
		var chain := _chain(anim, skel, b)
		var times := PackedFloat32Array()
		var ys := PackedFloat32Array()
		for i in n:
			var t := minf(anim.length, float(i) / hz)
			times.append(t)
			ys.append(_bone_y(anim, skel, chain, t))
		for t: float in plants_from_heights(times, ys):
			out.append({"t": t, "foot": f})
	out.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool: return float(a["t"]) < float(b2["t"]))
	return out


# ---- foot plants off a live skeleton ---------------------------------------------------------------------------------

## watches a skeleton's foot bones and reports each plant: for bodies posed by code. step() returns the feet that landed
## since the last call ([{foot, pos}], pos in world space)
class Tracker extends RefCounted:
	var skeleton: Skeleton3D = null
	var feet: Array = []                 # [{name, bone, down, lo}]
	var band := 0.03
	var surface: Variant = null          # a material key, or null: the host asks its surface callback
	var weight := 1.0

	func _init(skel: Skeleton3D, names: Array = ["LeftFoot", "RightFoot"]) -> void:
		skeleton = skel
		for nm: String in names:
			var b := skel.find_bone(nm) if skel != null else -1
			if b >= 0:
				feet.append({"name": nm, "bone": b, "down": true, "lo": INF})

	func alive() -> bool:
		return skeleton != null and is_instance_valid(skeleton) and skeleton.is_inside_tree()

	func step() -> Array:
		var out := []
		if not alive():
			return out
		for f: Dictionary in feet:
			var p: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(int(f["bone"])).origin
			var y := skeleton.get_bone_global_pose(int(f["bone"])).origin.y
			# the foot's lowest height, forgotten slowly so a change of stance or of slope is followed
			f["lo"] = minf(float(f["lo"]) + 0.0005, y)
			var lo := float(f["lo"])
			if not bool(f["down"]) and y <= lo + band:
				f["down"] = true
				out.append({"foot": f["name"], "pos": p})
			elif bool(f["down"]) and y >= lo + band * 2.0:
				f["down"] = false
		return out
