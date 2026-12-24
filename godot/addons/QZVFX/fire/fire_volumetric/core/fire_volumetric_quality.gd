@tool
class_name QZFireVolumetricQuality
extends RefCounted
## Global quality of every volumetric fire whose Quality Level is "Use Global":
## QZFireVolumetricQuality.set_level(get_tree(), QZFireVolumetricQuality.Level.LOW)

enum Level { HIGH = 1, MEDIUM = 2, LOW = 3, VERY_LOW = 4 }

## samples: per pixel through a flame. detail: the second noise that bends it. particles: share of sparks and smoke.
const PRESETS := {
    Level.HIGH: {"samples": 36, "detail": true, "particles": 1.0, "smoke": true, "haze": true, "light": true, "shadows": true},
    Level.MEDIUM: {"samples": 20, "detail": true, "particles": 0.7, "smoke": true, "haze": true, "light": true, "shadows": false},
    Level.LOW: {"samples": 14, "detail": true, "particles": 0.45, "smoke": true, "haze": false, "light": true, "shadows": false},
    Level.VERY_LOW: {"samples": 10, "detail": false, "particles": 0.25, "smoke": false, "haze": false, "light": false, "shadows": false},
}

static var level: int = Level.HIGH


static func set_level(tree: SceneTree, value: int) -> void:
    level = clampi(value, Level.HIGH, Level.VERY_LOW)
    tree.call_group("qz_fire_volumetric", "apply_quality")
