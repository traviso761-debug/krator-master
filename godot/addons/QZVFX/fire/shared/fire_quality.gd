@tool
class_name QZFireQuality
extends RefCounted
## Global quality scale for every fire (both styles): 0.05 to 1.0, scales how many particles each fire emits.

static var scale := 1.0


static func set_scale(tree: SceneTree, q: float) -> void:
    scale = clampf(q, 0.05, 1.0)
    tree.call_group("qz_fire", "set_quality", scale)
