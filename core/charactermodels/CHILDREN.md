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

## Wired (2026-12-13, branch `claude/bold-tesla-c95331`)

Approach B, done as the plan below says, with these choices:

- **Pipeline.** The kit's Blender build records the ages: `blender -b --python tools/mpfb_build.py -- <body> <dir>
  --children` fits only the children's wardrobe (`tools/children.py` `WARDROBE`, 21 items for boys, 22 for girls, MPFB's
  own refit at each age, skirts included) and writes `<dir>/children.npz`; `python tools/add_children.py <body> <dir>`
  appends `child:4`, `child:8`, `child:12` to the kit that stands (both `kit.json` copies, the collider `dr` in both
  `skeleton.json`, the pieces' KMR1 and GSH1 files; it refuses an item whose base is not the kit's within 2 mm). A
  whole build (`mpfb_build.py` without `--children`) records them too. Then
  `godot/tools/godot_native_garments/merge_native_overlay.py --base-only` for Godot's native base (since 2026-12-25: no
  JSON is rewritten, and a hard-linked `base_godot_native.gshapes.bin` is replaced, not written through). Targets: male
  89-91, female 93-95.
- **`kit.morph.child`**: per age `[age, target, head, hips, scale]`: head and hip height over the adult's (measured on
  the base in Blender) and the stature scale (1.15, 1.08, 1.04).
- **KCHAR** (`src/10-rig.js`, `kchar.gd`, held together by `golden-mpfb.json`): `rec.age` in years; `KCHAR.youth(rec, kit)`
  weighs the knots (4 and under: the first; from 12 to 19.4 the last fades as the age slider's young end comes in) and
  blends head, hips and scale; `morphWeights` sets the child targets and damps the rest (the age slider off, body sliders
  to 0.3 of their delta, cupsize and firmness off until 12, face and ancestry by the head's size); `fits` gives a child
  the items marked `child` alone; `KCHAR.child(seed, kit, people, age)` draws a child of a people (its own draw: grown
  strangers and the golden strangers are unchanged); `KCHAR.crowd(..., children)` draws a share of a crowd as children,
  in bands round 4, 8 and 12 (off unless asked; `tools/npcs.js --children yes`).
- **The figure** (`50-figure.js`, `kchar_figure.gd`): the stature (`kit.scale` x `rec.scale` x the child's) set when a
  record is applied (the page's `SCALE` now takes `rec.scale` too, closing the gap noted below); a clip's hips motion
  scaled by `hips`; the cadence `1 / sqrt(scale x hips)`; the face's points, the eyes' centres (look and gaze) and the
  mouth by `head`; `fig.stride` for a game moving a figure by a clip's root speed.
- **Peoples.** `tools/children_peoples.py` writes a `children` block (share 0.25, ages 3 to 12, outfits from the
  wardrobe: Voth's set for the Chichani and the arcologies, the peasant set for the rest, the people's hair styles the
  wardrobe has) for 34 peoples. None for the non-human bodies, the giants, and the rosters that are not a settled
  population (`NONE` in the tool); those draw no children until their bodies have child shapes.
- **Cosmetic Lab**: an Age row on the Body page (3 to 18 years, far right grown; what no longer fits comes off) and
  Roll a child; the crowd batch has a Children box.
- **Godot crowd**: a spawn spec with `age` (years) is a child (`sim_crowd.gd` `build_child_record`). The crowd entry
  carries the age. Until 2026-12-24 such a child was drawn, at every distance, as a grown body made larger: "In the
  crowd", below. Where a checkout lacks the pieces, or their child shapes, a grown figure of the spec's tier stands in
  (`_child_here`). Towns with children: Skyroost, Erewhon (`er_sim_layer.gd`, six boys' bodies and six girls'), Kautoa and
  Valapo (`is_sim_layer.gd`, twenty and twenty).
- **Sim**: `SIM.actor({..., age})`, exported when given; the sim's decisions do not read it.
- **Loj Twenny** (`claude/ecstatic-kalam-5cf909`, not on this branch): its citizens already carry `age: "child"`; the
  patch in the coordinator's notes (`loj-twenny-children.patch`) gives the pool six child slots (a boy and a girl at
  each band) and embodies the nearest children in them. It needs this branch's `sim_crowd.gd`.
- **Shots**: `python tools/child_shots.py <out>` (the kit's own figure, unpatched; `feet.json` the feet over each clip).
  `handoff-shots/children-wired/`.

## In the crowd (Godot, 2026-12-24)

A crowd figure (`KCharFigure.crowd_lite`) has light meshes without blend shapes and stands on the default joints, so it
took a child's `scale` (over 1, meant for the child's smaller body) and none of its shape. The head joint stood 1.66 m over
the ball of the foot on a boy of nine, against 1.08 m on the same boy by hand and 1.55 m on a grown man; a girl's 1.48 m,
against 0.98 and 1.38.

- **The shape is baked into the light meshes, by body, piece and whole year of age** (4 to 19;
  `KCharFigure._build_child`): the grown light mesh with the `child:<age>` shapes of its `.gshapes.bin` blended in, by the
  sums the full figure's blend shapes make. Children of one body and year share it. Textures, triangles, weights and the
  skin's hidden regions are the grown piece's own.
- **The joints, the hips motion, the cadence and the head's size are that year's** (`KChar.crowd_child`). The figure's
  scale then puts the head joint exactly as high as on the hand-made child of that record; the legs come out within 1.1 %.
- **What a crowd child does not carry**: its own face, build and ancestry, like any crowd figure.
- **The middle and far meshes** (`KCharMid`, `KCharFar`) are made from the baked meshes and keep the triangles the grown
  ones keep. Cut again from a child's own shape, hair and scalp came apart: on a girl of nine 58 % of the scalp showed
  through a ponytail's middle mesh, 4 % on a grown woman. The far pose skeletons (`far_share_dist`) are shared by body and
  year. The box a figure is spoken to by is the child's height (`KCharFigure.stature`).
- **Clothes** are baked the same way, so a child's piece needs its `.gshapes.bin` beside its `.glb`. A child whose top or
  bottom is not in the checkout is not drawn: a grown figure stands in for it (`_child_here`).
- **A seated child's skirt or kilt lies on its lap at every distance**, as a grown figure's does
  (`godot/tests/character/CAPES.md`, "The lap"). Past the near radius the crowd left cloth chains at their rest, so a skirt
  hung down behind the sitter and the thighs came out bare. (The first cure, for children alone, covered them but stood a
  skirt out stiff past the knees.) One who stands or walks has them hanging from the hips, as a grown figure does.
- **The step a clip ends in** moves the hips by the child's shape too (`KCharFigure.step_crowd_lod`): for that one frame a child
  stood as high as a grown figure.
- **Cost.** A year's body is 1.8 MB, 7 ms to bake; all 19 pieces a boy can wear 2.6 MB, a girl's 20 3.7 MB. The middle and
  far meshes of a dressed child add up to 3.2 to 4.2 MB for its first year and 2.6 to 3.4 MB for each other one, where they
  are drawn. The first child of a body takes about 0.35 s more than the next (its shapes are read once, and kept).
  Skyroost's forty people, six of them girls of nine, take 880 MB instead of 866 and spawn in 12.5 s instead of 12.2.
- **A child wears its own people's `children` outfits**, under a native record of that people too (since 2026-12-27:
  `kchar_native_kits.gd` `_with_children`; until then 31 of the 34 peoples' children drew from the whole wardrobe). Four
  of the eight outfits of a boy of the Chichani, and of the Voth arcologies, are a kilt with nothing over it, and he is
  drawn so; anyone else whose top or bottom is missing counts as undressed (`_child_here`).
- **Test**: `godot/tests/character/crowd_child_test.gd` (headless): head height, leg length, skin, clothes and ground of a
  crowd child against the same child by hand, both bodies, at 5, 9 and 12 years and three ages between; the middle, far
  and shared-pose tiers; grown figures unchanged. The seated skirt: `crowd_lap_test.gd` beside it; standing and walking:
  `crowd_hang_test.gd`. All three need the git-ignored character pieces.

## In the towns (Godot, 2026-12-27)

- **Never undressed.** Where the pieces of a child are not in the checkout, or have no child's shape in them, a grown figure
  of the spec's tier stands in for it, and `children_left_out` counts it. An entry's `age` says whether a child was asked for
  (`KratorSimCrowd.is_child`).
- **Seats.** `KSeats` takes a sitter's leg length over a man's (`k`; `legs_of(fig)`): a child's hips go onto the seat too,
  and its feet hang.
- **Kautoa and Valapo** (`isles/is_sim_layer.gd`): 40 of the bodies are children's, twenty boys' and twenty girls' of six
  ages from 4 to 11; a citizen child has its years (`c["years"]`) and is drawn by the free body nearest them. One whose act is PLAY runs
  about the green or the square it is on (`krator/kplay.gd`, data alone: short bent runs at the run's own speed, rests, a word
  with a playmate; clear of houses, trees, other children and whoever stands or walks there; home when the game is over). The
  sim's books know nothing of it: a child's spot is where the sim put it. One whose spot is inside something solid stands:
  24% of those at play in Kautoa, 3% in Valapo (2026-12-27), since a square's spots are laid out with no look at the
  houses and the monument there (`is_sim_layer.gd`, the spiral of 40); 22% of everybody on Kautoa's squares stands so.
- **Skyroost** (`skyroost/sk_town.gd`): its six (aged 9) stand and pick things up at play.
- **Darling** (`kyrene_fall/kf_people.gd`): 466 of its 1,995 people are under 13, each made as they come near. They talk,
  wave, sit on the ground and sleep in beds; none is given a seat (one would want `legs_of`).
- **Erewhon** (`erewhon/er_sim_layer.gd`): six boys' bodies and six girls'.
- **Tests**: `godot/tests/character/crowd_children_test.gd`, `godot/tests/kplay_test.gd`,
  `godot/tests/isle_activities_test.gd`, `godot/tests/skyroost_test.gd`, `godot/tests/kyrene_crowd_test.gd`.
- **Open**: Loj Twenny leaves its children out (above); Esper, the Battered Port and Skywatch have grown figures stand for
  theirs. `_hand_out` and `_pool_groups` in the isles' layer are the pattern: some of the bodies are children's, given to
  children alone.

## The plan (the spike's, kept)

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
