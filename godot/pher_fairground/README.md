# The Fairground at Phēr (Godot 4.7.2)

A standalone landmark scene, `godot/pher_fairground.tscn` (script `godot/pher_fairground.gd`, on
`res://xanadu/xa_scene_base.gd`). It is the north-shore Great Fair of Phēr on Lake Erehwon: 8 zones, 35 rooms and 50 links
on six levels, from the bonded vault at -1.40 m to the patrons' pavilion at +9.20 m. The intended design, room by room,
is in `things.json`.

| Zone | Script | What |
|---|---|---|
| lake_quays | `pf_z_lake_quays.gd` | arrival quays, dragon-boat slipway and boathouse |
| customs_horns | `pf_z_customs_horns.gd` | customs arcade, Two Horns factor's office, patrons' tea pavilion |
| fair_oval | `pf_z_fair_oval.gd` | the oval, 32 collapsible stalls (12 W, 12 E, 8 N), bleachers, roast-pit tavern court |
| cacao_yards | `pf_z_cacao_yards.gd` | cacao roast hall and press hall (press rigs) |
| oil_dynamo | `pf_z_oil_dynamo.gd` | the dynamo hall and knife switch that light the 115 street globes |
| caravan_corral | `pf_z_caravan_corral.gd` | caravan gate, livestock pens, Thalaba wagon yard, weighbridge |
| azure_cloister | `pf_z_azure_cloister.gd` | the cloister overlook over the lake |
| bonded_smuggler | `pf_z_bonded_smuggler.gd` | bonded spirits vault, cask chute and smuggler cove with skiff |

Shared files: `pf_plan.gd` (rooms and links as data, audited before anything is drawn), `pf_kit.gd`/`pf_zone.gd`
(drawing and collision), `pf_mats.gd` (the `pf.*` materials), `pf_parts.gd` (named furniture and machines),
`pf_dress.gd` (working clutter: sacks, trays, drums, cable reels, shade sails, planters, stains, steam; every prop a
walker can reach is collided), `pf_sim_plan.gd`/`pf_sim_layer.gd`/`pf_sim_bodies.gd` (the crowd on the core sim:
KratorSimCrowd, KMover, KTownWalk, KMoney), `pf_folk.gd` (the sculpted fallback figures), `pf_touch.gd`/`pf_words.gd`/
`pf_wares.gd` (prompts, Xanadui script, trade), `pf_audio.gd`.

Placement is fixed tables, not random draws: a prop's position is in the source. Keep new props off the walker edges
and station slots in `pf_sim_plan.gd` (walkers follow straight lines between nodes).

## Gates

Run from the repo root (after `godot --headless --path godot --import` in a fresh checkout):

```
godot --headless --path godot --script res://tests/pher_fairground_plan_test.gd   # 0 faults
godot --headless --path godot --script res://tests/pher_fairground_sim_test.gd    # 16 passed
godot --headless --path godot --script res://tests/pher_fairground_walk_test.gd   # 11 passed: flood, prompts, LookAudit
python3 godot/pher_fairground/tools/audit_plan.py                                  # 29/29
godot --headless --path godot --script res://pher_fairground/tools/dump_tris.gd -- --out=/tmp/pf_tris
python3 godot/sanctum/tools/coplanar.py --min=0.50 /tmp/pf_tris                    # 0 pairs in every zone
```

## Renders

```
godot --rendering-driver vulkan --resolution 960x540 --path godot res://pher_fairground.tscn -- --no-gi --shot-batch=<shots.json>
```

A shot batch is a JSON list of `{"out", "zone", "day", "hour", "fov", "eye", "at", "hide_ui"}`. `day` picks a fair day
(stalls open) or an off-day (stalls folded); hour 19+ lights the globes when the dynamo runs.

## Known limits

- Without the gitignored `godot/data/characters/pieces/`, the crowd draws as sculpted fallback figures. The MPFB2
  bodies are checked in the sim test.
- The press rig loads `xg_cacao_press_rig.glb` only when its LFS binary is present. Otherwise a sculpted screw press
  stands in.
- No Meshy assets: the key is unset.
