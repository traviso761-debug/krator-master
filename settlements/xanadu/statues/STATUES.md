# The Prismatic Orders' statues

One cult image for each of the eight great monasteries of Qiblai (LORE.md 6.13): a first set, made to judge the
style. Sheets: `sheets/prismatic-a.jpg`, `sheets/prismatic-b.jpg`. Not wired into any page yet.

The style is the owner's brief (2026-12-07): Orientalist, drawing on Hindu, Buddhist and psychedelic images. So:
a lotus throne under every figure; seated figures in the lotus seat; four arms and three faces where the Order's
work wants them; the crown bump, the snail curls and the tall tiered crown; a halo that is the Order's sign; the
Order's attribute in the hands; eyes where eyes are not. Stone skin, the robe painted the Order's colour, gilt
ornaments, enamel in the Order's colour, stones in a second colour set against it.

Shoulders and arms are bare (owner, 2026-12-07): the robe stops under the arms with a gilt edge, a broad gilt and
enamel collar lies on the shoulders with a pendant below it, and every arm wears an armlet and a bracelet. The three
seated figures wear the monk's cloth over one shoulder. The standing robes have a hem in the Order's colour and a
gilt panel down the front.

The haloes are worked, not bare enamel (owner, 2026-12-07): a field with two bands of rays, set stones, a bead course
in a raised rim edged with flame tips, standing on a stem from the shoulders, with the Order's sign round it.

| Order | Colour | Figure | Head | Halo | Hands |
|---|---|---|---|---|---|
| The Flashing Eye | crimson | standing, four arms | tiered crown, a third eye | a ring of open eyes | two signal mirrors raised; eyes in the open palms |
| The History Monks | saffron | seated, three faces (past, present, to come) | bare | the Broken Wheel, tablets hung round it | a prayer wheel; a tablet |
| The Beacon | gold | standing, one arm raised | crown bump | a flame round the whole figure | the flame held up; a hand on the heart |
| Viridian Thought | green | seated | snail curls, crown bump | a fig leaf | a tea bowl in the lap |
| The Iridescent Order | turquoise | standing | a crown of shards | two triangles turned against each other in a hexagon | a prism between the hands |
| The Azure Dream | blue | seated, head bowed asleep | the head opened in a fan of blades | a crescent and rings | a blue lotus in the lap |
| The Violet Storm | violet | standing, four arms | tiered crown | a ring of chevrons, four bolts | a sword point down, kept not drawn; a bow; a thunderbolt |
| The White Lily | white | standing, four arms | crown bump | a lily's petals | a lily and a physic jar raised; fear-not and the gift below |

## How they are made

`make_prismatic.py` runs on the Eternian statue pipeline (`kits/eternian/heads/make_statue.py`, read with `--lib`:
MakeHuman / MPFB2 bodies from the cast, posed on the default rig, the Deco robe). What it adds:

- **the lotus seat**: the legs posed crossed (`POSE_HOOK`), the robe's column stopped at the seat, the lap one
  convex drape over the legs;
- **more arms**: the body built again in another arm pose, its arms and hands kept;
- **bare shoulders**: `deco_robe(..., bare=True)` stops the column under the arms; the collar is laid on the skin
  by rays cast from inside the chest;
- **more faces**: the head's faces copied, shrunk a little and turned 98 degrees each way;
- **crowns** (`mukuta`, `ushnisha`, `curls`, `fan`, `shards`) on the head's own frame, so they follow a bowed head;
- **haloes** as flat plates behind the head, upright whatever the head does; attributes at the palms; the throne.

```
blender -b --factory-startup --python settlements/xanadu/statues/make_prismatic.py -- settlements/xanadu/statues/out [--only id,id]
blender -b --factory-startup --python settlements/xanadu/statues/render_prismatic.py -- settlements/xanadu/statues/out <png> [--turn -24] [id ...]
```

Each statue is `out/<id>.json` (not committed; rebuilt in about half a minute each): triangle lists by material
(`skin`, `robe`, `gold`, `accent`, `gem`, `stone`), metres, z up, the face toward -y, the throne's foot at z 0. 7,300 to
10,600 triangles (the haloes and jewellery are about half), 1.5 m (seated) to 2.9 m (the Beacon's flame) on a 0.26 m throne: scale them up for a temple image.

## Known rough spots

- The Violet Storm's halo bolts read as arrows more than lightning.
- Viridian Thought's leaf veins and stones crowd the space behind the head.
- The robe's top edge stands a little proud of the body on the slimmer figures.
- The extra arms spring from the same shoulders as the first pair and pass through the robe's top edge.
- The render's stones are the library's `stone.alabaster` and `stone.chiselled`; gilt, enamel and the stones are
  flat materials in the render only.
- Not packed for a page and not exported to Godot.
