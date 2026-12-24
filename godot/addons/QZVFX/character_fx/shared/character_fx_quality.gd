@tool
class_name QZCharacterFXQuality
extends RefCounted
## Graphics setting for every character effect, 0.05 to 1.0:
## QZCharacterFXQuality.set_scale(get_tree(), 0.6). Particles and arcs scale with it, and more drops off:
## 1.0 (above MEDIUM): everything.
## MEDIUM or less: particle trails are updated half as often; below 0.5 the extra decorations go.
## LOW or less: no effect lights, and no optional Shell layer (the flames or aura around the body).
## MINIMUM or less: only the look on the model itself: no particles, arcs or floor glows.
## Outlines keep everything they are made of at every level.

const MEDIUM := 0.75
const LOW := 0.45
const MINIMUM := 0.2

static var scale := 1.0


static func set_scale(tree: SceneTree, q: float) -> void:
    scale = clampf(q, 0.05, 1.0)
    tree.call_group("qz_character_fx", "set_quality", scale)


## 3 = high, 2 = medium, 1 = low, 0 = minimum.
static func level(q: float) -> int:
    if q <= MINIMUM:
        return 0
    if q <= LOW:
        return 1
    return 2 if q <= MEDIUM else 3
