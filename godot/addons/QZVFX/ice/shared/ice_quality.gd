@tool
class_name QZIceQuality
extends RefCounted
## Global quality scale for every ice effect (both styles): 0.05 to 1.0.

static var scale := 1.0


static func set_scale(tree: SceneTree, q: float) -> void:
    scale = clampf(q, 0.05, 1.0)
    tree.call_group("qz_ice", "set_quality", scale)
