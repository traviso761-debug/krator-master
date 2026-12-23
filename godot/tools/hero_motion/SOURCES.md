# Where the hero's motion comes from

The hero's gaits are real people, captured, retargeted onto Krator's base body by `retarget.py` and cut into loops by `gaits.py`.
The captures themselves are not in the repo; only the loops made from them are (`godot/data/hero/char/`).

| Gait | Take | Library | Terms |
|---|---|---|---|
| idle | `Neutral_ID.bvh` | **100STYLE** (Mason, Starke and Komura, "Real-Time Style Modelling of Human Locomotion via Feature-Wise Transformations and Local Motion Phases", 2022; Zenodo record 8127870) | **CC BY 4.0: the credit line below must ship with the game** |
| stroll | 07_03 | **CMU Graphics Lab Motion Capture Database**, as FBX in archive.org's `Huge_FBX_Mocap_Library` (W. Dewaele, 2014, from B. Hahn's BVH conversion) | free to use, commercial products included; the data itself may not be sold (below) |
| walk | 07_01 | the same | the same |
| brisk walk | 08_03 | the same | the same |
| jog | 02_03 | the same | the same |
| run | 09_01 | the same | the same |

Credit lines for the game's credits screen:

> Idle motion from the 100STYLE dataset by Ian Mason, Sebastian Starke and Taku Komura, licensed under CC BY 4.0, adapted.
>
> Some of the motion data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from
> NSF EIA-0196217.

**CMU's terms**, as the owner gave them on 2026-12-23 (mocap.cs.cmu.edu answered 503 on 2026-12-22 and 2026-12-23, so they were not read there
from here):

- Free to copy, change and pass on, for research and inside products that are sold, games and animations included.
- The dataset itself is not to be sold, in its own format or converted to another. The lab also asks that its site is not crawled.
- Asked for, not required: name `mocap.cs.cmu.edu` where the data was used, as the credit line above does, and send the reference to
  `jkh+mocap@cs.cmu.edu`.
- There is no standard licence behind it (no CC or SPDX label), only the statement on the database's pages, and no warranty.

What ships here is a few loops made from five takes, inside the game's own file: allowed by the above. One other FBX conversion of the same
data, 4TU's, is non-commercial: it is not the one used here.
