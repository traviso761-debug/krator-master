# Known Issues — `settlements/battered-port/`

- Citizens are rendered via lightweight instanced multi-part cohorts driven by `SIM.pose` and `core/charactermodels/data/peoples.json` skin/outfit palettes until `core/charactermodels` lands its low-VRAM settlement crowd batcher.
- Scale-model world pin attachment (`(435, 259)` / `(472, 259)`) remains deferred to a dedicated scale-model pass (`PLAN.md` §1.2).
- The cove's quay buildings (fixed 2026-12-03). The landmark table (`45-bp-city-steps.js`, `COVE_LANDMARKS`) once set the docks, the ferry landing and the sheds up to 47 m into the crater wall. They now stand on rock-cut yards: `YARDS` in `40-bp-cinder-site.js` lowers `BP_SITE` under each lot (floor, apron 1.5 m, face 1:2.5), so the page and the Godot ground agree, and `test-bp-town.js` checks every cove building against its yard. `COVE_LANDMARKS` and `YARDS` must move together. The quays (cut into the bench) and the dike towers (on their dikes) are not moved.
- A court lane (`rim:way:14`) crosses landmark `rim:5`. The vault's tunnel ends inside the vault (by design).
- The Godot ground's near ring is about 4.6 M triangles; the climate byte tops out at 23.75 °C, while the isle's mean is 27 °C.
