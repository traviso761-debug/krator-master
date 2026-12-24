---
name: character-modeling
description: >-
  Workflow, architectural trade-offs, and bug-prevention runbook for Krator 3D characters,
  procedural clothing, sculpted 3D plate/laminar armor, helmets, therian/beast & 4-arm bodies,
  extraplanar entities, procedural/Meshy weapons, shields, Verlet tassels, edible hand props,
  RGB layer-segmentation audits, and both the HTML+Godot twin pipeline (core/charactermodels/)
  and the Godot-native 1K PBR character pipeline (godot/tools/godot_native_garments/). Activate
  whenever designing, building, auditing, or debugging character bodies, outfits, armor,
  headgear, held weapons/props, or character shaders in Krator.
---

# Character modeling

This skill distills lessons from building Krator's `6,600+`-piece character & wardrobe system across `35+` cultures (`core/charactermodels/` + `godot/krator/character/`) and the Godot-native 1K PBR character kit overlay (`godot/tools/godot_native_garments/`).

Read the reference that fits the task before starting:

- `references/garments-and-armor.md`: **Read before authoring or fixing any outfit or armor** — `tools/garments/` API signature traps, the 25-culture RGB Layer-Audit intersection windows (`Rule A`, `Rule D_back` two-surface `_dorsal_pad`, `_pre_expand_trunk_for_sleeves`, `Idle` collar/lumbar traps, digitigrade/beast laws), sculpted 3D `plate_forge.py` armor, spherical `forged_skull_bowl` helmets, outside-in visor raycasts, and outfit/weapon/shield livery & cultural material taboos.
- `references/arms-props-and-godot-native.md`: **Read before building weapons, shields, hand props, or Godot-native kits** — `RightHand` vs `LeftHand` grip frames (`LeftHand` pinky-vs-thumb `upright` flip, sabre vs falx edge, `grip: "trigger"` `+Z` firearms/crossbows, Meshy bowstring stripping, 3-node Verlet `Tassel_0` chains, snout-safe edibles) and the Godot-native 1K PBR compiler & memory rules.
- `references/pitfalls.md`: the bug catalogue by area (rig and retarget, morphs, clothing and clipping, materials and
  alpha, cloth, animation, props, Godot, publishing, tooling). **Read the section for your area before changing it**:
  most bugs you are about to hit are in there with their fix.
- `references/setup.md`: installing Blender 4.5 + MPFB2, the asset packs, Meshy's API, Godot 4.5 and its MCP server.
- `references/krator.md`: where everything is in this repo, the build and verify commands, and the commit checklist.

## Choosing the pipeline

**Generated meshes (Meshy and the like) do not make a customizable character.** The first attempt here took Meshy
outfit models (each a whole rigged figure), cut them into slots on one skeleton and conformed their seams. It never
stopped fighting: every donor had its own body under the clothes, its own weights, and a different neck and waist,
so a mix of slots showed cracks, faces smeared, and the clothing could not follow a slider. Meshy makes one fixed
body per model.

**Use a parametric body whose clothes are fitted by the body's own tool.** MakeHuman through MPFB2 (Blender add-on)
gives a body with macro sliders (age, weight, muscle, height, proportions), ancestry and face targets, and fits each
clothing item to the body with interpolated weights and a delete group (the skin it hides). Record, in Blender, how
far every vertex of every mesh and every joint moves per slider end; the page then only sums deltas. Clothes then
follow every slider for free, which is the thing a Kenshi-style "armour fits anyone" system needs.

Keep Meshy for what it is good at: **individual rigid hero pieces** (carved masks/helms, weapons, shields with handles spliced on, rigged beasts) and its animation library — never whole mix-and-match outfits.
**Zero-Meshy Spend & Reference-View Limb/Stance Gate**: Never call paid Meshy generation (`text-to-3d`, `image-to-3d`, `text-to-motion`) without explicit owner sign-off; default to procedural IK/keyframe clip builders (`clips.json`) and Python/Blender 1K PBR builders first. Before spending 3D credits on any approved beast/arthropod, visually count legs and verify a grounded standing posture in every reference view (generators obey reference views over prompt text like `"eight legs"`, and pinned-specimen belly views produce models that cannot stand). In Godot 4.7, read `SkeletonModifier3D` output only inside the `skeleton_updated` signal and keep `Skeleton3D.scale == Vector3.ONE` whenever using `SpringBoneSimulator3D` (see `references/pitfalls.md`).
**Hand-keyed signature clips need no paid motion**: start from `idle_4` and slerp the gesture in and out so the loop meets itself; `godot/tools/godot_native_garments/outlaw_signature_clips.py` stamps them onto the outfits and has a `--check` mode. (sweep 2026-12-16, bandit-outfits)

**Choosing HTML-Parity (`core/charactermodels/`) vs. Godot-Native 1K PBR (`godot/tools/godot_native_garments/`)**:
- **HTML-Parity (`core/charactermodels/tools/garments/`)**: Use when outfits must appear in the browser HTML labs (`cosmetic-lab`, `arms-lab`, `combat-lab`, `animation-lab`, `trade-lab`) as well as Godot. Every figure-math change must land in both `src/50-figure.js` and `godot/krator/character/` and pass `check_twin.py` + `sync_core.py --check`.
- **Godot-Native 1K PBR (`godot/tools/godot_native_garments/compiler.py`)**: Use when targeting Godot 4.7.2 directly (`KCharNativeKits`). Compiles `3–4×` faster end-to-end (no `.morph.bin`, base64 HTML repack, or `sync_core.py`) and unlocks **true per-pixel mixed materials on single-wall garments** via `kchar_push.gdshader` (`orm_tex` `R=AO, G=Roughness, B=Metallic` + 1K OpenGL tangent normals + cloth velvet `RIM` + `etex` `EMISSION`, e.g., mirror `rough=0.18` *urushi* lacquer and `metal=0.95` gold plaques inlaid into `rough=0.88` felted wool). **Memory rule**: encode Albedo/Normal as `1024×1024` JPEG Q95 and ORM at `512×512` (not triple lossless 1K PNGs) and evict unused `KCharFigure._cache` entries during bulk sweeps.

## The shape of a character kit

1. **One skeleton for everything.** Bodies, clothes, hair, props and clips all bind to the same named joints. A
   giant or a four-armed body is the same skeleton scaled and extended, not a new one: extra arms are extra joints
   that every body carries (`Left2Shoulder`, `Left2Arm`... down to the fingers), unused until a mod or a four-armed torso turns them on. A machine
   (Hub 01's worker robot) is the same skeleton too, under a frame mod that hides the whole body. Ask before
   inventing a second rig.
2. **Data, not code, for everything tunable.** Slider ranges, peoples (a culture's ancestry, skin stops, hair, beard
   odds, outfits per class), clip lists, prop grips, posture angles: JSON files both runtimes read. When the user
   tunes something by eye, it should be a number in a file, not a constant in two languages.
3. **Two runtimes, one truth.** The three.js page and the Godot twin read the same exports and are held together by
   a golden file (records and strangers drawn from fixed seeds, compared on both sides) and a Godot test. Every
   change to the figure's math goes into both, the same day.
4. **Deterministic builds.** Seeded draws, sorted lists, no timestamps: a rebuild with nothing changed must give the
   same bytes, so a hash comparison proves a refactor moved nothing.

## How to work a change

- **Reproduce with a shot before touching code.** Render the exact clip, body, outfit, frame and camera the user
  described (a Playwright script that drives the page: pick clip, prop, figure, yaw, times). Most reports are about
  one body size (short and tall break where neutral looks fine) or one frame of a clip.
- **Find the stage that is wrong.** Is it in the asset (Blender output: render it there), the pack (the GLB and its
  morph deltas), the figure's per-frame passes (posture, two-hand solve, cloth, push), or the published files?
  Fixing a symptom in a later stage than its cause is how fixes stack up and fight.
- **Check every body, not just the one in the screenshot.** Man, woman, giant, short and tall ends of each.
  A clothing fix that helps the neutral man often breaks the short woman.
- **One screenshot per meaningful change**, compared with the one before. Crop to the area in question.
- **Preview raw geometry before compiling.** A 4-view matplotlib plot (front, side, back, 3/4) of a piece's raw
  `Part.P` grids takes seconds and needs no compiler or Godot; it caught about ten shape faults (stacked-tyre turbans,
  floating pelt scalps, oversized hats) before any GPU time. Keep one preview script per session, and write each round
  to a new folder. (sweep 2026-12-16, bandit-outfits)
- **Run the checks** (`verify.py --assert` on both pages, the golden test, the Godot test) before committing. They
  catch the things a shot misses: rest-pose drift, feet through the floor, figures floating, hidden skin wrong.

## Working with the user's eye

The user judges by looking; you judge by numbers. Bridge it:

- **When a subjective value needs a second round of "still not right", give the user a control.** Posture here took
  five rounds of "still bent back" before the user asked for sliders; a panel with a slider per joint, live on every
  figure, and Copy/Apply JSON for the result, ended it in one. Build the knob early, keep its values in a data file,
  and paste the user's JSON in when they send it.
- **Translate their words to the joint.** "Lordotic", "bent back at the mid T-spine", "chest jut", "hunched": map
  each to bones (lumbar = Spine, lower thoracic = Spine1, upper = Spine2) and a sign, and say which you changed and
  by how much.
- **Screenshots from the user are ground truth** even when your own render looks fine: they may be on another body
  size, another clip frame, or an older published file (see the publishing pitfalls).
- **Ask for textures instead of faking them.** When a garment needs a fabric the library lacks, write the gap and a
  generation prompt into a prompts file (`prompt-clothes.md` here) and say so; a procedural stand-in left unmentioned
  reads as finished work. When images arrive, process them into the library format and wire them in.
- **Culture briefs are design input, keep them.** "Austere and military", "Mongol and Apache with animal belts",
  "Greek and Roman with a Moebius flair": record the brief beside the garment code, and offer an alternative set
  rather than overwriting when the user asks for a variant (the Republic has an austere set and a festive one).

## Secrets

API keys (Meshy's start with "msy" and an underscore) go in a file outside the repo, read through an environment variable naming the file;
scripts never print or write them. Before every commit run `git diff --cached | grep -cE "ms[y]_[A-Za-z0-9]{8,}"` and expect 0. If the
user pastes a key into chat, move it into that file and never repeat it in commits, docs or summaries.
