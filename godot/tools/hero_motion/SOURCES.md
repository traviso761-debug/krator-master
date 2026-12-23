# Where the hero's motion comes from

The hero's gaits are real people, captured, retargeted onto Krator's base body by `retarget.py` and cut into loops by `gaits.py`.
The captures themselves are not in the repo; only the loops made from them are (`godot/data/hero/char/`).

| Gait | Take | Library | Terms |
|---|---|---|---|
| idle | `Neutral_ID.bvh` | **100STYLE** (Mason, Starke and Komura, "Real-Time Style Modelling of Human Locomotion via Feature-Wise Transformations and Local Motion Phases", 2022; Zenodo record 8127870) | **CC BY 4.0: the credit line below must ship with the game** |
| stroll | 07_03 | **CMU Graphics Lab Motion Capture Database**, as FBX in archive.org's `Huge_FBX_Mocap_Library` (W. Dewaele, 2014, from B. Hahn's BVH conversion) | free to use, commercial products included, by the archive's own text |
| walk | 07_01 | the same | the same |
| brisk walk | 08_03 | the same | the same |
| jog | 02_03 | the same | the same |
| run | 09_01 | the same | the same |

Credit lines for the game's credits screen:

> Idle motion from the 100STYLE dataset by Ian Mason, Sebastian Starke and Taku Komura, licensed under CC BY 4.0, adapted.
>
> Some of the motion data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from
> NSF EIA-0196217.

**Still to check by hand:** mocap.cs.cmu.edu did not answer (503) on 2026-12-22 nor on 2026-12-23, so CMU's own wording was not read again. From
memory it allows use in products and asks that the data itself is not sold on; the archive's text says the same of its copy. Summaries on other
sites disagree (some say research only), so read CMU's own page before the game ships. One other FBX conversion, 4TU's, is non-commercial: it is
not the one used here.
