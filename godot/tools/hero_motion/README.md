# hero_motion: captured people on Krator's skeleton

Offline: nothing here runs in the game. The captures are not in the repo (`SOURCES.md` says whose they are and on what terms).

| File | What |
|---|---|
| `read_fbx.py` | a take out of an FBX file: bones, rest pose, rotations a frame. Reads the binary format itself, no FBX library |
| `retarget.py` | the take on the hero's own skeleton: both are first stood in the same pose, arms straight out, and from there a limb's turn in the world is carried over; the pelvis is scaled to his leg and the feet are pinned while they bear him |
| `gaits.py` | loops out of the takes: one stride found by the heels, its ends blended together, resampled to 64 places on a clock where 0 is the left heel coming down. Fingers are posed here: no capture recorded any |

```
python gaits.py <captures folder> <body.glb> <anims.glb> gaits.npz
```

`gaits.npz` goes to the cloth simulation (`../hero_cloth/dress.py`), which needs the very motion the clothes will be worn in, and into `hero.bin`.
Change a gait and the clothes have to be simulated again.
