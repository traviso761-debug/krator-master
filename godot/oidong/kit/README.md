# The Oidong village kit

The owner, 2026-12-01: "make a unique oidong village kit to supplement the other kits". The valley's villages are drawn
two thirds from the Qiblai kit and a third from the Xanadu kit (`godot/oidong/ov_village.gd`). Both are towns' kits, and
neither has a valley farm. This kit is the valley's own and stands beside them: it is not counted in their mix.

It is Godot-native (`ov_kit.gd`): no pack to load, so its pieces are drawn in a checkout that has no kit packs.

## The pieces

| Key | What | The Order's |
|---|---|---|
| `ov_farmhouse_a`, `_b`, `_c` | the valley farmhouse in three sizes: a stone footing, battered rammed-earth and limewashed walls, the byre's gate at the ground, an outside stair to the living floor, the timber bay of windows on the top storey's front, an open drying loft under a low shingled roof on posts, the shingles held by battens and stones | no |
| `ov_cottage` | a herder's one-room house of limewashed rubble under the same roof | no |
| `ov_byre` | a dry-stone byre open to the front, the hay loft over it | no |
| `ov_haystack`, `ov_hayrack` | a stack round its pole; the drying rack with sheaves over its rails | no |
| `ov_darchor` | a stand of tall prayer-flag poles (the villagers' own) | no |
| `ov_mani_wall` | a wall of carved slates along the lane's approach | yes |
| `ov_lhakhang` | the village temple: battered white walls, the saffron band under the eaves with gilt bosses, two tiers of shingled roof, the gilt pinnacle, a timber porch, prayer wheels along both sides | yes |
| `ov_kani` | the gate chorten over the lane's foot | yes |
| `ov_chukhor` | the water-turned prayer wheel in its hut, the flume behind it | yes |

And terraces: a hill hamlet's field on falling ground is cut into level steps on dry-stone risers
(`ov_village.gd` `build_fields`, the kit's `rubble`).

## How it is made

- **Records** (`DEFS`): a piece's key, its lot (w along the lane, d back from it), its role, whether it is the Order's,
  and the box a walker stops at. Plain data.
- **A piece** is drawn into a local frame: its origin on the ground at its middle, +z its front, metres. One mesh, one
  surface a material. Faces are flat polygons wound clockwise seen from outside, each normal turned away from a point
  inside its solid (`_face`); `inverted(key)` counts faces wound against their normals (0 for every piece).
- **Materials** (`MATS`): every one a set of `core/materials/library` (albedo, normal, roughness) on
  `esper/es_triplanar.gdshader` at world-metre scale, so nothing is untextured and nothing needs UVs. The gilt and the
  copper use the shader's opt-in `metallic_k`.
- **The Order's saffron** is the material `saffron`; the Order's pieces carry it and no other piece does.
- **Drawing** (`build`): one MultiMesh a piece for all its lots (a lot is `{key, x, y, z, ry}`, the kit packs' shape),
  and one body of box solids.
- **The sheet**: `godot/oidong_kit.tscn -- --shots=<folder>` lays every piece on a meadow and shoots each from its front
  and its back quarter.

## Where the pieces stand in a hamlet

`ov_village.gd` `OWN`, by the kind of the hamlet's site: a farmhouse or a cottage more on each row of the lane; the
gate chorten over the lane's foot and the mani wall on its approach; the flag poles by its head; the byre, the stack
and the rack behind the rows; the temple beside the head in some; the water wheel at a spring or a hill's foot. Each is
tried at a short list of places and takes the first where its footprint is dry, clear and not too steep.

## Known limits

- No interiors, no doors that open, no people.
- The flags do not move (the chortens' flag lines do: `ov_flags.gdshader`).
- The temple's and the farmhouses' windows are dark panels proud of the wall, not openings.
- A cantilever bridge, a watch tower and a dzong are not in the kit yet.
- Night: no lamps.
