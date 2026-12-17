# Quaternius dinosaurs in Krator: the trial (2026-12-15)

The question (owner): how good can Quaternius's CC0 low-poly dinosaurs look in Krator with some care, and is it worth
doing for all six? Two were tried first: the **Velociraptor** (the Beast Riders' raptors) and the **Triceratops** (the
`threehorn` mount: `kits/fauna` README, "The Beast Riders' mounts"). On the owner's go-ahead the other four followed
through the same pass unchanged: the **Apatosaurus**, **Parasaurolophus**, **Stegosaurus** and **T. rex** ("The other
four", below).

Source: `Dinosaur Animated Pack - Dec 2018.zip` (Quaternius, CC0, `License.txt`): six rigged dinosaurs, each with
Attack, Death, Idle, Jump, Run and Walk, as FBX, OBJ and .blend. Only the FBX were read. The .blend files were never
opened, and Blender ran with `--factory-startup --disable-autoexec`.

## Shots

All shots are Vulkan Forward+ on the RTX 5060 (`harness.py lock --priority --lane rtx`), in Godot 4.7.2, with the
GLBs loaded at run time. The neutral stage has a procedural sky, an AgX tonemap and `ground.dirt` underfoot.

| Sheet | What |
|---|---|
| [velociraptor_before_after.jpg](sheets/velociraptor_before_after.jpg) | as-is / care stylised / care realistic, same camera; head close-up as-is vs care |
| [triceratops_before_after.jpg](sheets/triceratops_before_after.jpg) | the same for the Triceratops |
| [velociraptor_lods.jpg](sheets/velociraptor_lods.jpg), [triceratops_lods.jpg](sheets/triceratops_lods.jpg) | wireframes as-is and LOD0-2, and each LOD shaded |
| [velociraptor_clips.jpg](sheets/velociraptor_clips.jpg), [triceratops_clips.jpg](sheets/triceratops_clips.jpg) | Walk, Run, Attack, Jump frames, as-is over care: the rig after subdivision |
| [world_real.jpg](sheets/world_real.jpg), [world_asis.jpg](sheets/world_asis.jpg) | both creatures in the biome testbed (Savannah Rim, station 0, 16:00), care vs as-is |
| `<name>_before_after.jpg`, `<name>_lods.jpg`, `<name>_clips.jpg` for `apatosaurus`, `parasaurolophus`, `stegosaurus`, `trex` | the same three sheets for the other four, e.g. [trex_before_after.jpg](sheets/trex_before_after.jpg), [stegosaurus_lods.jpg](sheets/stegosaurus_lods.jpg), [apatosaurus_clips.jpg](sheets/apatosaurus_clips.jpg) |
| [world4_real.jpg](sheets/world4_real.jpg), [world4_asis.jpg](sheets/world4_asis.jpg) | the other four together at the same spot, care vs as-is |

What the shots show:

- **The care pass reads as a different class of asset.** As-is, both are clean faceted toys: flat greys and browns,
  and a hard shadow-terminator on every facet. With care, the silhouettes are smooth, the creases hold (claws, horn
  tips, the frill's edge, the raptor's jaw line) and the skin has a material. The Triceratops on `skin.reptile.plates`
  at 1.2 m is the strongest result: large rounded tubercles that read as dinosaur hide from 10 m and in the close-up.
- **The raptor's skin reads as suede more than scales** beyond about 8 m. `skin.reptile.scales` is fine-grained, and
  at 0.6 m a tile its pattern falls below a pixel at mid range, leaving the roughness and normal as a soft nap. The
  close-up shows the scutes of the throat well. Krator's riding raptor is feathered (`riding-raptor`: "a feathered
  dromaeosaur ... quilled arms, a raised sickle claw, a crest"), so this model is a scaly wild raptor, not that mount,
  until it gets feathers (below).
- **Smoothing softens the stylisation.** Quaternius's faces are designed in planes. Subdivided, the raptor's head
  and the Triceratops's frill turn slightly rubbery: the plush-toy end of smooth. The creases keep the sharp points,
  but the planes of the skull and the frill's rim want a hand pass: a few support loops, or a stronger crease on the
  brow and the frill's edge. This is the one place where it shows that the source was not made to be subdivided.
  (Round 3 added a head crease: see "Head creases and eyes" below. It helps a little; the snouts stay soft.)
- **No eyes to speak of** in the source. The raptor's eyes are a few black triangles under the brow, and the
  Triceratops has none that read. Round 3 gave all six an eye mesh on `eye.reptile.slit` (below).
- **The rig survives.** After subdivision and decimation, Walk, Run, Attack and Jump deform as cleanly as the source,
  with no tearing at the hips, shoulders or tail root and no collapse at the knees (the clips sheets). The weights
  are interpolated from the source's, so the source's own joint shapes carry over: they are good.
- **The clips are Quaternius's: lively and cartoonish.** The Triceratops's Jump is a rear-up on its hind legs, and
  every clip is a short loop with no root motion. They suit a game at mid distance. A walk under a rider would want
  its own, slower clip.
- **LODs.** At open-world range, LOD0 (10 to 12 thousand triangles) and LOD1 (about 5 thousand) cannot be told
  apart, and LOD2 (the source cage, smoothed) holds up past about 30 m. LOD1 is the sane top LOD for a herd. LOD0
  earns its cost only for a mount under the camera.
- **The stylised read** (the source colours, smooth, the same AO and countershading, no texture) is a valid art
  direction too, and costs nothing beyond the bake. It sits closer to Quaternius's intent; the realistic read sits
  closer to Krator's fauna models.

- **In the open world** (Savannah Rim, 16:00, the testbed's own grass, flora, sky and fauna), the care pair reads as
  animals and the as-is pair as faceted lavender-grey toys: under this sky the source colours go cold. At 15 to 25 m
  the skin texture barely registers. What carries is the smooth silhouette, the tint and the AO, so LOD1 with a good
  tint is what a herd needs. The station's own procedural raptor-like fauna stand in the background of both shots,
  for scale against what is already there. (The `UI (H)` chip in the corner is the testbed's.)

### The other four

The pass ran on them with nothing changed but a config each (`apatosaurus.json`, `parasaurolophus.json`,
`stegosaurus.json`, `trex.json`). The only work per creature was the material check: which source slot is body,
belly, crest or claw, read from `<name>_meta.json` (`materials`: face count, mean position, mean normal z).

- **T. rex**: the strongest after the Triceratops. `skin.reptile.plates` on the body, scutes on the throat and
  belly, `bone.ivory` on the teeth (the source's `LightYellow`), `organic.flesh.cells` in the mouth. The head keeps
  its brow ridge, but the same softening as the raptor shows on the snout: it wants the crease map too.
- **Stegosaurus**: the plates and tail spikes come through the subdivision as plates, not blobs. Their 80 degree
  crease holds the tips, and its 54 n-gons (the plates' caps) were triangulated like the others. The body
  texture continues onto the plates, which reads well. The plates could take a set of their own (keratin or bone)
  if the owner wants them to stand out.
- **Parasaurolophus** (Krator's `duckbill-browser`, `swlowlands`): the crest is a red `skin.reptile.scutes`, which
  reads as a display crest in the close-up. As-is, the source's `Red` slot came through white: the FBX gives it a
  specular colour of 2.0 and no base colour. The care pass does not use the source colour, so it is unaffected.
- **Apatosaurus**: at 21 m it is the one where the care pass matters least: a sauropod is seen from 30 m or more,
  where LOD1 and LOD2 read alike. `hide.pachyderm` at 1.6 m gives the elephant-skin wrinkle a sauropod wants. The
  source's unnamed `Material` slot is its belly and was mapped as such.
- **Clips**: all four deform as cleanly as the first two in Walk, Run, Attack and Jump (the `_clips` sheets). The
  Apatosaurus's Attack is a tail swipe with the body turned round, and its Jump a rear-up.
- **Eyes**: the same gap as the first two in the source. Fixed for all six in round 3 (below).
- **In the open world** (`world4_*`, the same spot and hour as the first pair): the care set reads as one fauna
  with the station's own, and the as-is set as pale grey-blue toys, the Parasaurolophus's crest white. The
  Apatosaurus, 40 m out, is already at the range where LOD2 would do.

### Head creases and eyes (round 3)

Two of the three changes the first round asked for, run on all six, plus a LOD1 budget for the two dense cages.

- **Eyes.** Each config gives the socket as a fraction of the source extent (`"eye": {"pos01": [y, z], "r": m}`),
  picked from a side plot of the head (Quaternius modelled an inset ring behind the nostril on most of them). A ray
  from each side finds LOD0's surface; a UV sphere of `eye.reptile.slit` (a 512 JPEG in the GLB, roughness 0.04) is
  sunk 0.4 r into it, weighted wholly to `Head` and parented to the armature, one `<name>_Eyes` mesh (576 triangles
  for the pair). It is built before the bake, so the AO darkens the socket round it. In the shots every eye sits
  in the socket, glints, and rides the head through Walk, Run, Attack and Jump (the `_clips` sheets). It is seated
  against LOD0: at LOD2 range it may sink a little into the coarser surface, which at 30 m or more does not show.
- **Head creases.** None of the six rigs has a jaw bone, so the head is the `Head` vertex group: on the cage, an
  edge whose two ends weigh over 0.5 to it and whose faces fold more than 30 degrees takes crease 0.6 (64 to 102
  edges per creature). The brow ridges and the jaw line hold a little better; the snouts are still the soft end of
  subdivision. A hand pass of support loops would do more, but this costs nothing and does no harm.
- **LOD1** is now decimated to 5,500 on the Stegosaurus and T. rex (from 9,524 and 8,136), in line with the herd
  tier. Neither lost anything visible (the `_lods` sheets).
- The `world_real` and `world4_real` shots were rendered again with the eyes. The `_asis` world shots are the first
  round's: the as-is GLBs did not change, and their rerun hung on the lane (the stall watchdog killed it).

### Feathers on the raptor (round 4)

The last of the three changes: the raptor as Krator's `riding-raptor` in its second variant ("rust, black crest"),
all from the library, through `care.py` and the raptor's config.

- **Plumage.** The body's `Brown` slot is `plumage.feathers.raptor` at 0.3 m, tinted rust. Under it, the snout ahead
  of the eye and the shanks below the ankle keep `skin.reptile.scales`. The scales are blended in at bake time by a
  soft mask of rest position (a material's `under`, with its `where` boxes), so the edge follows the surface, not the
  coarse cage's faces. They cover 11% of the atlas.
- **Quill cards.** One `<name>_Feathers` mesh of 60 cards (360 triangles), each a single feather cut from a library
  card (the alpha's connected parts: all 8 of `card.feather.archae`'s, all 6 of `card.feather.crest`'s), three segments
  long, rooted just under LOD0's surface by a ray from its bone, and skinned wholly to that bone. The cards come from
  config rows: a bone chain, a count, a length range and a direction range, mirrored to the other side. They are alpha
  clipped (glTF MASK) and double-sided, in one 1024 x 512 atlas retinted from the cards. The blue and rust quills go
  to a barred rust, the orange crest to near-black. They are built after the bake, so their quads cast no square AO.
- **What reads.** The black crest along the neck and the back of the skull, and the fan of barred quills down the
  tail's last two thirds (seen best in Attack and Jump, where the tail swings), both read well, and both deform with
  their bones in every clip. In the open world (`world_raptor_feathers`) the crest carries at 20 m. The tail fan is edge-on from the side.
- **What does not.** The arm quills are a rust fan at each hand, not a folded wing. The rig's arm is short and
  hooked under the chest (forearm forward, hand straight down), so quills along the forearm curl into a hoop. The
  first try did that, and only a fan off the hand stays clean. A true folded wing wants the arm posed out in the clips,
  or the primaries modelled along a longer forearm: a hand job, or a rig change, not a config row.
- **Cost.** 360 triangles and a 1024 x 512 atlas, no credits. The care pass takes 81 s with the extra bakes, and the
  GLB is 4.0 MB.

## Method

`tools/dino_trial/care.py` (Blender 4.5, headless) does it all from one config per creature
(`velociraptor.json`, `triceratops.json`):

1. **As-is.** The FBX is exported to GLB unchanged: flat material colours, faceted, every clip. One fix was needed:
   the FBX importer reads the pack's materials as alpha 0, which became glTF `MASK` and cut the whole creature away
   in Godot. They are made opaque.
2. **Scale.** Each creature is set to its `kits/fauna` size: the raptor to 5.8 m (`riding-raptor`), the Triceratops
   to 9.1 m (`threehorn`). The scale is applied on the node, so the clips' bone translations stay valid.
3. **Cage.** n-gons are triangulated (4 on the raptor, 52 on the Triceratops; n-gons get no tangents), then the
   triangles are joined into quads (40 degrees). Edges sharper than 80 degrees take crease 1, which keeps claw,
   horn and frill tips. Material borders take crease 0.35, and folds over 30 degrees inside the `Head` group 0.6.
4. **One UV atlas** on the cage: Smart UV Project at 55 degrees, then packed. The long body-side island left 40% of
   the raptor's square empty, so the UVs are stretched to fill it. The maps are baked, not tiled, so the stretch
   only changes texel density.
5. **LODs** on the same armature, each a copy of the cage with its weights. LOD0 is subdivided twice (creases on)
   and decimated to a budget. LOD1 is subdivided once. LOD2 is the cage itself, smoothed. Each is shaded smooth
   with sharp edges kept above 60 degrees. The subdivision runs ahead of the armature modifier and is applied, so
   the vertex groups are interpolated with the surface.
   An eye pair (`eye` in the config) is added after the LODs and before the bake, as above.
6. **Retexture from the library**, baked at 2K on LOD0 in Cycles. Each source material gets a library set, its tile
   in metres, a tint, a roughness range and a normal strength. The set is projected **triplanar in rest-pose world
   metres** (UDN-blended normals), so the texture is seamless across UV islands and rides the skin as it deforms.
   The bake writes albedo (tint x set x a countershade: darker back, paler belly), roughness, a tangent-space normal
   and AO (64 samples). The AO is multiplied into the albedo at 0.55. Hides stay matte (roughness 0.78 or more, the
   biome quality rule), and claws and horns are glossier (0.3 to 0.55).
7. **Ship.** Albedo is a 1024 JPEG, the normal a 1024 PNG (lossless) and the ORM a 512 PNG (R AO, G roughness,
   B metal), per the native-kit memory rule. They are embedded in `<name>_care.glb`. The stylised read is a second
   1024 albedo of the source colours with the same AO and countershade, and no texture or detail normal
   (`<name>_styl_albedo.jpg`, swapped in by the shot script).

| Creature | Source set | Tile | Read |
|---|---|---|---|
| Velociraptor body (Brown) | `plumage.feathers.raptor` | 0.3 m | rust (sRGB tint 0.5, 0.33, 0.21); round 1 was `skin.reptile.scales` at 0.6 m |
| Velociraptor snout and shanks (Brown, `under`) | `skin.reptile.scales` | 0.4 m | rust brown, blended in by rest position |
| Velociraptor arm and tail quills (cards) | `card.feather.archae` | per card | retinted barred rust |
| Velociraptor crest (cards) | `card.feather.crest` | per card | retinted near-black |
| Velociraptor throat and belly (LightBrown) | `skin.reptile.scutes` | 0.45 m | pale buff |
| Velociraptor claws and eyes (Black) | `skin.keratin.beak` | 0.15 m | near-black, glossy |
| Triceratops body (Purple) | `skin.reptile.plates` | 1.2 m | olive grey |
| Triceratops belly and toes (LightBrown) | `skin.reptile.scutes` | 0.7 m | pale buff |
| Triceratops horns (Brown) | `skin.keratin.beak` | 0.3 m | dark horn brown |
| T. rex body (Green) | `skin.reptile.plates` | 0.9 m | grey olive |
| T. rex throat and belly (LightGreen) | `skin.reptile.scutes` | 0.7 m | pale buff |
| T. rex teeth (LightYellow) | `bone.ivory` | 0.3 m | ivory, roughness 0.4 to 0.55 |
| T. rex mouth (Red) | `organic.flesh.cells` | 0.4 m | dull red |
| T. rex claws (Black) | `skin.keratin.beak` | 0.2 m | near-black |
| Stegosaurus back and plates (DarkBrown, Brown) | `skin.reptile.plates` | 1.0 m | two browns |
| Stegosaurus belly (LightBrown) | `skin.reptile.scutes` | 0.7 m | pale buff |
| Parasaurolophus body (Green) | `skin.reptile.plates` | 0.9 m | sage green |
| Parasaurolophus throat, belly (LightGreen, LightYellow) | `skin.reptile.scutes` | 0.6 to 0.7 m | pale green, cream |
| Parasaurolophus crest (Red) | `skin.reptile.scutes` | 0.5 m | brick red |
| Apatosaurus body (Brown) | `hide.pachyderm` | 1.6 m | grey brown |
| Apatosaurus belly (Material) | `skin.reptile.scutes` | 1.0 m | pale buff |
| Apatosaurus claws (Black) | `skin.keratin.beak` | 0.2 m | near-black |

No texture was missing, so nothing was added to `core/materials/PROMPTS-NEEDED.md`.

To run it again:

```
blender -b --factory-startup --disable-autoexec --python tools/dino_trial/care.py -- tools/dino_trial/velociraptor.json
python tools/dino_trial/make_jobs.py <glb dir> <png dir> <jobs.json>
python tools/harness.py lock --priority --lane rtx -- <Godot_v4.7.2-stable_win64.exe> --path godot --script res://tests/dino_trial/dino_shots.gd -- --dino-jobs=<jobs.json>
python tools/harness.py lock --priority --lane rtx -- <Godot ...win64.exe> --path godot --script res://tests/dino_trial/dino_world.gd -- --biome=savannah-rim --station=0 --hide-ui --hour=16 --dino-dir=<glb dir> --dino-out=<png>
python -I tools/dino_trial/compose.py <png dir> tools/dino_trial/sheets
```

`make_jobs.py` and `compose.py` take creature names after their paths (the default is the first two). The head
close-up aims at the `Head` bone's rest position from a set distance in metres (`dist_m`). `dino_world.gd` takes
`--dino-place=name,right,ahead,yaw;...` for the open-world line-up.

`dino_world.gd` runs the biome testbed, which needs a current class cache: in a worktree whose `.godot` is older
than the scripts, run `godot --headless --path godot --import` (on a lane) first, or the testbed fails to parse
(`KWaterBake` not declared).

The GLBs are in `godot/data/fauna/dino_trial/` (LFS): `<name>_asis.glb`, `<name>_care.glb`, `<name>_styl_albedo.jpg`
and `<name>_meta.json`.

## Numbers

| | Velociraptor | Triceratops |
|---|---|---|
| Size set | 5.8 m long, 2.41 m tall | 9.1 m long, 4.22 m tall to the horn tips |
| Bones / clips | 37 / 6 | 39 / 6 |
| As-is triangles | 1,248 | 1,334 |
| LOD0 / LOD1 / LOD2 triangles | 10,000 / 5,168 / 1,248 | 12,000 / 5,692 / 1,326 |
| Care GLB (3 LODs, eyes, maps, clips; the raptor's feathers) | 4.0 MB | 4.0 MB |
| Machine time, care pass (CPU Cycles) | 72 s (AO bake 50 s of it) | 77 s (AO 64 s) |
| Setup time for a new creature | about 10 minutes: a config, the material check from `<name>_meta.json`'s `materials`, one look at the shots |

| | Apatosaurus | Parasaurolophus | Stegosaurus | T. rex |
|---|---|---|---|---|
| Size set | 21 m long, 4.93 m tall | 9.5 m, 4.55 m to the crest | 9 m, 4.15 m to the plates | 12 m, 5.89 m |
| As-is triangles | 1,442 | 1,414 | 2,290 | 1,820 |
| LOD0 / LOD1 / LOD2 triangles | 14,000 / 6,052 / 1,434 | 12,000 / 5,868 / 1,414 | 12,000 / 5,498 / 2,282 | 14,000 / 5,500 / 1,820 |
| Care GLB | 2.5 MB | 2.9 MB | 4.3 MB | 4.1 MB |
| Machine time, care pass | 35 s | 76 s | 109 s | 109 s |

The sizes are real-animal lengths. Only the Parasaurolophus has a Krator record (`duckbill-browser`, which gives
no length), so the owner may want to set the others when they become species. The Stegosaurus's and T. rex's LOD1
came in over 8 thousand triangles because their cages are denser; `lod1_tris` now decimates them to 5,500. With
the eyes, a care pass runs 33 to 91 s per creature.

This session ran about five and a half hours. About one hour went into writing the pipeline and the shot scripts
once, and nearly all the rest into waiting for the shared GPU lanes. A further creature is the 10 minutes above, 80 seconds of baking, and one turn on
the lane.

## Recommendation

**Worth doing for all six. Do it through this pipeline, not by hand.** It costs no credits, a few minutes of
setup per creature and under two minutes of baking. The result moves the pack from "free low-poly toys" to
creatures that sit beside the fauna models. The other four share this rig's bone names (37 or 39 bones, with Hips,
Torso and Head), the same six clips and the same budget, so `care.py` takes them with only a new config. Their
FBX were checked: Apatosaurus 1,442 triangles, Parasaurolophus 1,414, Stegosaurus 2,290, T. rex 1,820.

The first round asked for three changes to the pass. Round 3 made two of them (head creases and eyes), and
round 4 the third, the raptor's feathers:

1. **Feathers for the raptor**, if it is to be the Beast Riders' mount: `plumage.feathers.raptor` (already in the
   library) on the body and quill cards (`card.feather.crest`, `card.feather.archae`) along the arms and crest.
   Round 4 did this ("Feathers on the raptor", above). Only the folded wing is left, and it needs a hand pass or the
   arm posed out in the clips.

How they fit:

- **In `kits/fauna`'s terms they are model variants, not new species.** The raptor is a `models` variant of the
  `riding-raptor` (or of Dalab's wild `ridge-raptor`, which it matches better unfeathered), and the Triceratops one
  of the `threehorn`. The sizes, yields and temperaments stay the kit's records. HTML is retired, so they ship as
  Godot GLBs in `godot/data/fauna/` and never as `models/<key>.json`.
- **As mounts** (`godot/krator/party/kmount.gd`): the rigs name their bones well (Hips, Torso, Shoulders, Neck,
  Head), so a saddle is a `BoneAttachment3D` on Torso. `KMount.SPECIES` wants `saddle_y` and `saddle_z` measured on
  the rig, and walk, trot and run clips. The pack has Walk and Run, so a trot would be Walk played faster or a new
  clip. The threehorn's rider sits on the shoulders behind the frill (`kits/fauna` README).
- **In herds** (`godot/krator/kfauna_lod.gd`): LOD1 is about 5 thousand triangles, one material and one 1K atlas,
  which is what the VAT baker wants for its 35 to 250 m tier. Feeding it needs a small adapter from a GLB's
  Skeleton3D and AnimationPlayer to the `rigd` dictionary that `bake_rig_vat` takes. That adapter is the one piece
  of new Godot code this needs.
- **The clips** are ready for combat creatures (`KCombatCreature`: Attack and Death exist) and for wild animals. Idle
  doubles as graze only loosely: none of the six has a graze or drink clip.

The other four have now been done and bear this out: each took a config and a material check, and none needed a
change to the pass. Round 3's head creases and eyes went in for all six through the same configs.

## Meshy

The care pass needed no paid credits. For comparison, at Meshy's listed prices (`docs.meshy.ai/en/api/pricing`, as of
2026-10-05): a retexture is 10 credits, a remesh 5, a rig 5 (walk and run included) and each further clip 3. That is
60 credits to retexture all six, 90 to remesh them as well, and about 150 to re-rig them with Attack, Death, Idle and
Jump re-made. Meshy would not clearly do better here. Its retexture paints a unique texture from a prompt, which
could give the raptor painted markings, but it would lose the library's shared look and the matte-hide rule. Its
remesh gives no creases, and a re-rig would throw away clips that already deform well. No credits were spent and
none are asked for.
