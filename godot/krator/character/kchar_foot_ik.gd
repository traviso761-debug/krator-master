extends RefCounted
class_name KCharFootIK
## Foot placement for near humans on stairs and slopes: the maths (no nodes). KCharFigure._foot_ik applies it.
##
## A figure's root stands on the ground its mover found (the player's CharacterBody3D, a citizen's height query) and
## its clips are made on a flat floor, so on a stair one foot hangs in the air and the other is inside the tread.
## Per foot the figure asks its host's ground query (fig.foot_ground: the same ground the mover stands the root on,
## so indoor floors and stairs count) for the height under the ankle, and this turns the two offsets from the root's
## plane into: a pelvis drop by the lower foot, a lift for each ankle, and a pitch of each foot to the slope.
##
## The solve itself is the figure's own two-bone solve (_reach_arm, the one the arms use), written as local poses
## in the post-clip pass, not TwoBoneIK3D: the figure steps its AnimationPlayer by hand and every pass after the
## clip reads and writes set_bone_pose_rotation, while a SkeletonModifier3D's result exists only inside
## skeleton_updated and is gone again when the next pass (cloth, capes, leg caps) reads the legs.
##
## All lengths are metres in the skeleton's (unscaled) space; offsets are ground height minus the root plane.

const THRESHOLD := 0.03                  # the ground under a foot must differ from the root's by this to engage
const RELEASE := 0.015                   # ... and by less than this under both to let go (no flicker at the edge)
const MAX_DROP := 0.28                   # the most the pelvis comes down
const MAX_LIFT := 0.42                   # the most an ankle is raised over where the clip has it
const MAX_OFFSET := 0.5                  # a ground reading further than this from the root is no footing (a ledge, a pit)
const PITCH_MAX := 0.38                  # rad (22 degrees): the most a foot pitches to the slope
const RISER := 0.84                      # rise over run past which the ground ahead is a riser, not a slope: no pitch
const EASE := 10.0                       # per second: the weight in and out
const NEAR := 12.0                       # m: figures further than this from the viewer are left alone
const GROUPS := ["move", "idle"]         # clips.json groups whose clips leave the feet to the ground


## may the feet be placed at all? st: {on (the host's flag), seated, riding, swimming, ragdoll, digitigrade (bool),
## group (the clip's clips.json group), dist (m to the viewer; the player passes 0)}
static func allowed(st: Dictionary) -> bool:
	if not bool(st.get("on", false)):
		return false
	for k in ["seated", "riding", "swimming", "ragdoll", "digitigrade"]:
		if bool(st.get(k, false)):
			return false
	if not GROUPS.has(String(st.get("group", ""))):
		return false                        # an activity, a climb, a fall: the clip owns the feet
	return float(st.get("dist", 0.0)) <= NEAR


## off_l, off_r: the ground under each ankle minus the root's plane (NAN: no ground found). was: engaged last frame.
## -> {engaged, pelvis (<= 0: added to the hips' height), lift_l, lift_r (>= 0: each ankle over where the dropped
##    clip has it), off_l, off_r (as used: clamped, 0 for no ground)}.
## The pelvis comes down by the lower foot's offset so that leg stays as the clip has it; the other ankle is lifted
## by the difference and its knee bends. Ground above the root under both feet lifts both and leaves the pelvis
static func solve(off_l: float, off_r: float, was := false) -> Dictionary:
	var l := 0.0 if is_nan(off_l) or absf(off_l) > MAX_OFFSET else off_l
	var r := 0.0 if is_nan(off_r) or absf(off_r) > MAX_OFFSET else off_r
	var m := maxf(absf(l), absf(r))
	var engaged := m > (RELEASE if was else THRESHOLD)
	if not engaged:
		return {"engaged": false, "pelvis": 0.0, "lift_l": 0.0, "lift_r": 0.0, "off_l": l, "off_r": r}
	var pelvis := clampf(minf(minf(l, r), 0.0), -MAX_DROP, 0.0)
	return {"engaged": true, "pelvis": pelvis, "lift_l": clampf(l - pelvis, 0.0, MAX_LIFT),
		"lift_r": clampf(r - pelvis, 0.0, MAX_LIFT), "off_l": l, "off_r": r}


## a foot's pitch to the ground (rad, positive = toes up): from the ground under the ankle and under a point `run`
## metres ahead along the foot. 0 across a riser (a step's edge is not a slope) or with no ground at either
static func slope_pitch(g_ankle: float, g_ahead: float, run: float) -> float:
	if is_nan(g_ankle) or is_nan(g_ahead) or run < 1e-3:
		return 0.0
	var rise := g_ahead - g_ankle
	if absf(rise) > RISER * run:
		return 0.0
	return clampf(atan2(rise, run), -PITCH_MAX, PITCH_MAX)


## the knee's inside angle (rad) for a leg of segments l1, l2 whose hip-to-ankle distance is d: the two-bone law the
## figure's solve uses, here for tests and for telling a leg that cannot reach (d > l1 + l2: returns PI, straight)
static func knee_angle(l1: float, l2: float, d: float) -> float:
	if l1 <= 0.0 or l2 <= 0.0:
		return PI
	return acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0))
