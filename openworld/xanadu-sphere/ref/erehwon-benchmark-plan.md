<!-- Copied 2026-12-03 by the Xanadu sphere master from Antigravity's notes (brain ce4f73b7, erehwon-benchmark-plan.md), unchanged below. Antigravity's plan; the owner's answers in it are of 2026-12-03. -->

# Erehwon benchmark place — Godot-native, built like `oidong.tscn`

Goal: one 1 km = 1 km place, the Vale & Lake of Erehwon, dressed with the real Xanadu biome kit at true scale. It is built on the same pieces as the Oidong valley (`godot/oidong.gd`), which is the quality benchmark.

## Why the Xanadu Sphere sandbox can't get there
- Its round trees, cones and boxes are stand-ins, not kit species.
- The white clumps are biome-testbed stations loaded without their `world.json` materials and scaled 34×.
- It has one height sample every 2 km. Terraces (2–4 m steps) and true-scale plants can't show at that resolution.

It stays as a map for tuning colour and contrast only.

## What Oidong does, and what Erehwon reuses

| Piece | Oidong (benchmark) | Erehwon (this work) |
|---|---|---|
| Ground | `bake_valley.py`: three rings around a seat (4 m, 32 m, 160 m out to 40 km) with climate, water and lakes | New station bake around Erehwon's seat, with Atitlán-style cones and a caldera wall |
| Plants | `ov_flora.gd`: belts placed from the exported flora library `world-oidong-highrift/flora` | New flora library exported from the Xanadu region page, placed by Xanadu belts |
| Sky, light, weather | Guari benchmark rigs via `esper.gd` | Same |
| Buildings | `ov_village.gd`, Qiblai + Xanadu kit packs, terraced fields | Erewhon city (existing native town data), lakeside villages, terraced fields |

## Steps
1. **Xanadu flora library.**
   - Add core/export and `94-world-export.js` to `openworld/xanadu-oidong-highrift/build.py` (as `oidong-highrift` has them) and rebuild the page.
   - Export `prepareFloraLib` → `godot/data/xanadu-flora/` (`protos.json`, `world.json`, `world.glb`, `tex/`). Needs the GPU.
   - Check: species count, and a Godot sheet render of every species.
2. **Erehwon station ground (v2 rings).**
   - New bake with climate, wet field, lakes and streams.
   - Volcanic cones rising 1,500–2,500 m straight from the shore, and the caldera wall.
   - Keep the city's laid ground as it is.
   - Output: `godot/data/erehwon-vale/`.
3. **Scene `erehwon_vale.tscn`** on Oidong's stack:
   - Xanadu ground layers.
   - Xanadu belts: lakeshore lotus/reeds, cherry-blossom and iridescent groves, moss gardens, cloud forest on the cones, alpine near the tops.
   - Grass, real stone-walled farm terraces on the cone flanks, and the Erewhon city seated.
4. **Verify before reporting.** Headless test, plus GPU screenshots from fixed views (shore, terraces, cone, city) that I inspect myself.

## Owed afterwards
- Write the cones and caldera back into the scale model, as edit 44 did for Oidong.
- Extend the place outward: Theodiga, then Gihon.
