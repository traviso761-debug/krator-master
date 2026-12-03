# Known Issues — `settlements/battered-port/`

- Citizens are rendered via lightweight instanced multi-part cohorts driven by `SIM.pose` and `core/charactermodels/data/peoples.json` skin/outfit palettes until `core/charactermodels` lands its low-VRAM settlement crowd batcher.
- Scale-model world pin attachment (`(435, 259)` / `(472, 259)`) remains deferred to a dedicated scale-model pass (`PLAN.md` §1.2).
- The cove's quay buildings (2026-12-02). The landmark table (`45-bp-city-steps.js`, `COVE_LANDMARKS`) set the docks, the ferry landing and the sheds up to 47 m into the crater wall. `seatOnQuay` now slides each one seaward until its ground is within 1 m of its floor or the quay ways stop it. The two docks and the two sheds still have 5–9 m of slope behind them: the bench is that narrow. The cure is a rock-cut yard (the ground lowered under the lot), and it has to go into `BP_SITE` itself so the page and the Godot ground keep agreeing (`tools/bake_ground.py` checks the town against `BP_SITE`). The quays (cut into the bench) and the dike towers (on their dikes) are not moved.
- A court lane (`rim:way:14`) crosses landmark `rim:5`. The vault's tunnel ends inside the vault (by design).
- The Godot ground's near ring is about 4.6 M triangles; the climate byte tops out at 23.75 °C, while the isle's mean is 27 °C.
