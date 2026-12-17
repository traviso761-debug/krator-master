@tool
class_name QZPortalQuality
extends RefCounted
## Global quality scale for every portal effect (both styles): 0.05 to 1.0.

static var scale := 1.0


static func set_scale(tree: SceneTree, q: float) -> void:
    scale = clampf(q, 0.05, 1.0)
    tree.call_group("qz_portal", "set_quality", scale)
