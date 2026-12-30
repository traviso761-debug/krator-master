extends KHazardWorld
## THE SE BASINS' HAZARDS on the floating origin (openworld/se-basins/PLAN.md). Esper's host steps its hazard world with
## the walker's global position; here the scene moves under the walker (the region's anchor is rebased as it walks), so
## the set lives under the anchor (KHazardWorld.attach's `frame`) and the feet are taken into the anchor's frame before
## the step. The stations' builders write their records in that frame (ricochetpeaks/rp_region_look.gd _hz).

var frame: Node3D = null


## the hazard world under `host`, its set under `p_frame`
static func attach_framed(host: Node, p_frame: Node3D) -> KHazardWorld:
	var hw: KHazardWorld = (load("res://se_basins/sb_hazard_world.gd") as GDScript).new()
	hw.name = "HazardWorld"
	hw.hazards = KHazardSet.new()
	hw.stats = KCombatStats.new("human", 100.0)
	hw.set("frame", p_frame)
	host.add_child(hw)
	p_frame.add_child(hw.hazards)
	if DisplayServer.get_name() != "headless":
		hw._make_hud()
	return hw


func step(dt: float, feet: Vector3) -> Dictionary:
	return super.step(dt, frame.to_local(feet) if frame != null and frame.is_inside_tree() else feet)
