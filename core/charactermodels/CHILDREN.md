# Child bodies (spike, 2026-12-13)

Towns now count children (the Skywatch sim) but the kit has no child body, so none are drawn (Loj Twenny's 40 on their
mats). The owner asked for an exploration, starting from "shrink the adult and enlarge the head". This note compares
that with MPFB2's own age macro at 4, 8 and 12, on both bodies, in the real figure with the real clips.

**Recommendation: approach B, MPFB2's age macro, recorded as three child targets per body (ages 4, 8, 12), plus a
per-record stature scale and three small figure hooks.** Approach A gives a small adult: an adult face, and on girls an
adult bust, and it needs a hand-kept proportions table per sex. Its run-time mechanics are cheap, but B needs the same
hooks anyway (below), so A saves almost nothing.

Shots: `handoff-shots/children/` (`00_sheet.jpg` is all of them). Numbers: `handoff-shots/children/report.json`
(MPFB's rest pose, measured in Blender) and `measures-page.json` (as drawn, in the idle).

## The two approaches

**A. Scale and head** (run time, no asset). The adult's record, then per figure: its group scaled to the age's stature;
the skin of every joint in the head, legs and arms subtrees scaled about that joint in its own frame
(`boneInverses[i] = S(k) * IBM[i]`, as the kit's first rig did its sliders), and the child joints' offsets by the same
factor; the shoulder span narrowed; the hips lowered so the feet stand. Factors by age from rough anthropometric shares
of the adult (stature, head 0.78/0.86/0.92 of the adult's, hip height 0.90/0.945/0.975 of the adult's share).

**B. MPFB2's age** (assets). `tools/child_age_probe.py` builds the body in Blender exactly as `mpfb_build.py` does (it
matches the kit's base to 0.00 mm on both bodies), sets MakeHuman's age macro to 4, 8, 12 and 16 years, lets MPFB refit
the rig and the items, and records every vertex's and joint's move from the adult, as a slider end is recorded.
`tools/child_spike.py pack` appends these to copies of the pieces' morph files and kit as targets `child:<age>`, with
their joint moves and their collider radii. The page blends them by age, piecewise between the knots, so the figure code
needs no change for the body itself.

## What was checked

| | A: scale + head | B: MPFB2 age |
|---|---|---|
| Head to height (4, 8, 12; real: about 5.7, 6.4, 7.0) | 5.5, 6.3, 6.9 (set by the table) | 5.8, 6.5, 7.0 (rest), the macro's own; the girls 5.6, 6.5, 7.0 |
| Face | the adult's, enlarged: reads as a small adult | a child's: rounder, small nose and jaw, bigger eyes |
| Body | adult build and, on girls, an adult bust (shot `10-close-4`) | a child's: short limbs, belly, narrow shoulders, flat chest |
| Stature | whatever the table says | short of WHO medians: boys 0.90, 1.19, 1.43 m against 1.03, 1.28, 1.49. Fix with a record scale: x1.15, 1.08, 1.04 |
| Legs, arms, shoulders | one factor per part, tuned by hand | MPFB's: thigh 0.20 / 0.28 / 0.34 m, shoulders 0.18 / 0.25 / 0.30 m (boys) |
| Walk, sit, sleep | work (`04`, `06`, `08`); the group scale carries the hips motion | work once the clip's hips motion is scaled by the legs (`13` shows the sink without it) |
| Feet planting | on the floor (the hips lowered by the legs' loss) | on the floor (the kit's own lowest-skin ground) |
| Clothes | follow exactly (same bones) | follow: hair fitted by MPFB (0.8 cm max off from a nearest-skin transfer); a tight item can move by the four nearest skin vertices (the spike's tee, trousers, shoes, which this machine's Blender lacks); a loose skirt or kilt needs MPFB's refit (the transfer is 8 to 12 cm off at the hem) |
| Skin tint, hair colour | unchanged | unchanged |
| Held props | shrink with the group (a child's bucket is a scaled bucket) | full size (the body is small, the prop is not) |
| Cost | none in assets; a per-figure bind tweak | 3 targets a body: base morph +243 KB (+324 KB for the spike's 4), Godot base shapes about +2.2 MB (0.75 MB a target); each child-wearable item about +15 KB morph, and its Godot shapes |

### What both need from the figure

Found by the spike, and needed whichever way children are drawn:

1. **The clip's hips motion scaled by the legs.** `hipsTrack` (`50-figure.js`) and its Godot twin add a clip's hips
   offset in the adult's metres. On a child body the sit and sleep drops pull it through the floor (`13-...`).
   Scale it by the child's hip height over the adult's (0.46, 0.63, 0.77 for B's boys). The spike patches this in as
   `fig.hipsScale`. A game moving a child by a clip's `root_speed` scales that by the same factor. A child may also
   take a quicker cadence (`1 / sqrt(hipsScale)`, the giants' rule the other way).
2. **The face's points and the mouth by the head's size.** `facePoint` (the skull's keep-out ball, cups at the lips,
   the bow anchor) and the mouth's ball, teeth and tongue are in the adult's metres from the head joint. Unscaled, the
   mouth ball stood out of a 4-year-old's face. Scale them by the head's height over the adult's (`fig.headScale` in
   the spike). Approach A needs the same factor (its head is scaled through the binds).
3. **Collider radii per child target.** `skeleton.json` colliders hold a radius change (`dr`) per morph target. A
   target without one keeps the man's trunk and arm capsules, and `bodyFix` holds a 4-year-old's arms out level. The
   spike measures them with `make_mpfb.colliders`, the same code as every other target. A whole build does this by
   itself; an append tool (like `add_expressions.py`) must remember it. The seat capsules' rest ends (`pa`, `pb`) do
   not move with a target yet; check them on the 4-year-old's sit.

## Wiring it in (not done here)

- **Pipeline.** Record `child:4`, `child:8` and `child:12` as macro ends in `mpfb_build.py` (the probe's
  `years_to_macro`). `make_mpfb.py` then writes the morph deltas, Godot shapes, joint moves and collider `dr` for them
  as for any target. Add `kit.morph.child` (the age knots) and blend 12 into the existing `macro:age:min` (19.4 years)
  so the ages run on to adult. The full build needs the community clothing library installed in Blender; this
  machine's Blender has only MakeHuman's system assets. Until then, an append tool on the pattern of
  `add_expressions.py` (`child_spike.py pack` is its prototype) can add the targets to a kit that stands, with
  nearest-skin transfer for tight items only.
- **The wardrobe.** Children wear a subset: a kit item flag (`child: true`) on the items fitted at child ages (a
  tunic, a dress, trousers, sandals, hair per culture). Only those get child targets, which keeps the assets small. A
  child record never draws an adult-only item, a beard or a bust. The other sliders (muscle, weight, height, face) are
  adult-sized deltas, so damp them on a child (weight times its size) or draw children with them near zero.
- **KCHAR (both runtimes, the same day).** `rec.age` in years. Below 19, `morphWeights` adds the child weights and
  `stranger` draws a child record. A record `scale` brings stature to the medians (Godot already has `rec.scale`, from
  peoples' `scale`; the page's figure has only `kit.scale`, so close that gap first). The three hooks above go into
  `50-figure.js` and `kchar_figure.gd` together, with `check_twin.py` and the golden file extended to child strangers.
- **Cosmetic Lab.** An Age control that runs below adult (3 to 18 years) on both bodies; the children's wardrobe in
  the item lists when the age is under 13.
- **NPC crowd (page) and Godot crowd.** A people's `children` block (the share and the age spread the sim gives;
  child dress per tier). `KCharCrowd` bakes looks per age band (4, 8, 12: three bands, so up to three times the looks
  of a people). `KCharFar`/`KCharMid` impostors per band.
- **Sim actor.** An age field in years on the actor (or a birth day, with age from the clock). The town hands it to
  the record. A child changes band rarely, so a redraw at a band change is enough. Loj Twenny's sleepers lie on their
  mats with the sleep clip once the hips are scaled.

## Caveats

- The page-side checks ran in the three.js figure only. The Godot twin was read, not run: free memory stayed under the
  2 GB a Godot run needs. Godot blends every target as a full blend shape (`*.gshapes.bin`), so a child target is
  three more shapes a piece, GPU-blended. The same three hooks are needed there: its AnimationPlayer writes the clip's
  hips position whole and `_process` adds the morph's move (`kchar_figure.gd`, after `player.advance`), so the hook is
  rest + (clip - rest) x hipsScale at that line; `_face_point` takes its size from the skeleton node's scale, so it needs
  the head factor; `KChar.colliders` reads the same `dr` from `skeleton.json`.
- The spike's clips are the Godot pieces' `anims.glb` (5 Dec). The main checkout's `core/charactermodels/pieces` had
  an October `anims.glb` that does not match this branch's skeleton.
- The idle clip's stance looks crouched on every figure, the adult included: it is the clip, not the children.
- MPFB's children are a little short for their years (above). Mapping the sim's age to a younger MPFB age plus a record
  scale keeps MPFB's head ratios, which match the real ones well.

## Re-running the spike

```
blender -b --python core/charactermodels/tools/child_age_probe.py -- male <work>/male
blender -b --python core/charactermodels/tools/child_age_probe.py -- female <work>/female
python core/charactermodels/tools/child_spike.py pack <work> --pieces <a checkout's core/charactermodels/pieces>
copy a current anims.glb (godot/data/characters/pieces/mpfb_<body>/anims.glb) into <work>/overlay/mpfb_<body>/
python core/charactermodels/tools/child_spike.py page <work>
python core/charactermodels/tools/child_spike.py shots <work> <out> --pieces <same>
```

The probe takes about 6 seconds a body. The shots take a few minutes on SwiftShader. `child_spike_shots.json` lists the
views.
