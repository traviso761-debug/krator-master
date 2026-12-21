# Third-party notices (Godot side)

Code and ideas taken from other projects into `godot/`, with their licences. Assets (models, textures, sounds) bought or
downloaded are listed with the assets themselves (`godot/assets/third-party/`), not here.

## Ideas only (no code copied)

These projects were read (2026-12-17, the add-on evaluation) and the ideas below were written again in Krator's own code. No
code, shader or asset of theirs is in the repository. They are listed as a courtesy.

| Project | Licence | Idea | Where in Krator |
|---|---|---|---|
| SunshineClouds2 2.7, (c) 2025 David House (github.com/Bonkahe/SunshineClouds2) | MIT | temporal accumulation of the cloud march; clouds composited against the scene's depth | `krator/sky_screen_clouds.gd`, `shaders/sky_clouds_ta.gdshader`, `shaders/sky_clouds_front.gdshader` |
| godot-road-generator 0.9.5, (c) 2024 Moo-Ack! Productions | MIT | the intersection n-gon; lanes as paths agents follow; flattening the terrain under roads | `krator/kways.gd`, `esper/es_town.gd` `_junction_patch`, `krator/kroad_grade.gd` |
| Terrain3D 1.1.0, (c) 2023-2026 Cory Petkovsek, Roope Palmroos and contributors | MIT | a control map: the ground's material choice baked per texel and read once | see `HANDOFF-OPEN-WORLD-PERF-2026-12-14.md`, 2026-12-17 control-map section |
| COGITO 1.2.0, (c) 2023 Phazorknight (github.com/Phazorknight/Cogito) | MIT | one interaction contract (an interactable component, one picker on the player); locks with keys and a lockpick model; readables; carry and throw; loot tables; actions gated on an attribute; an action map with gamepad prompts; a quest runtime | `krator/interact/` (`kinteract.gd`, `kinteractable.gd`, `klock.gd`, `kloot.gd`, `kcarry.gd`, `kinput.gd`), `krator/quest/kquest_run.gd`. No Cogito asset (its Quaternius models, its sounds, its icons) was taken |
