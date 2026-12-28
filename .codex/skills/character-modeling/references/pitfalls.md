# Pitfalls, by area

Each line is a symptom the user saw (or a test caught), its cause, and the fix that held. Read the section for the
area you are about to change.

## Contents
1. Rig, skeleton and retarget
2. Morphs and sliders
3. Clothing fit and clipping
4. Materials, alpha and textures
5. Cloth chains
6. Animation clips and per-frame passes
7. Posture
8. Props and hands
9. Body mods, giants and extra arms
10. Godot twin
11. Publishing the pages
12. Tooling and the shell

## 1. Rig, skeleton and retarget

- **MPFB skeleton scrambled** (the woman's Head below her Neck) → build with `detailed_helpers=True`; the rig only
  lands right on the helper geometry.
- **Bone names arrive as `mixamorigHips`** through GLTFLoader → strip the prefix when indexing bones.
- **Godot binds are in breadth-first order**, not the GLB's → rebind by name, never by index.
- **Morph joint deltas in the wrong order** → use the skeleton.json joint order everywhere, not the GLB node order.
- **Clips retargeted onto MakeHuman's curved spine straighten it**: the figure leans back with its chest pushed out.
  Not fixed in the retarget; offset by a posture pass after every clip (section 7).
- **Idles bent the whole body** → the source rig was misidentified; detect the rig family from the raw bone names
  before retargeting.
- **Turning the spine to correct a pose tilts the head** → spine joints are corrected alone; the neck and head stay
  rigid from the neck, or take back part of the correction deliberately.
- **Rest rotations do not follow morphs**: joints move with a slider, their rest rotations stay the base body's. Big
  build changes can push a hand into a hip in a clip made for a slight body. Known and accepted.
- **Finger joints skipped by a name filter** (`endswith('2')` caught `Index2` as well as the second arm) → name the
  extra limb distinctly (`Left2...`) and match exact names.

## 2. Morphs and sliders

- **Short and tall bodies: hair off the head, shirts off the torso, holes at the joints**, neutral fine → the morph
  data the page loaded was stale or missing (see section 11). Check the slider ends before blaming the fit.
- **Short/tall figures floating or sinking over time** → the hips' morph delta accumulated every frame on clips with
  no hips position track. Reset the hips to the rest translation before the mixer runs, in both runtimes.
- **Target name matching**: `ear-scale` matched `ear-scale-vert` → exact match first, then prefix.
- **Ancestry base weights summed to 0.99** → normalise.
- **Height overshoot at the slider ends** → limit the reach (0.5 of MakeHuman's range here).
- **Delete groups not matching the morphed body** → evaluate mesh positions with shape keys applied.
- **Morphs are linear** on the page; MakeHuman's macros are piecewise, so the extremes differ slightly. Accepted.
- **A target appended outside a whole build (expressions, child ages) without collider radii** → `skeleton.json`
  colliders carry a `dr` per target; one without it keeps the man's capsules, and on a much smaller body (a child,
  `CHILDREN.md`) `bodyFix` holds the arms out level. Measure `dr` with `make_mpfb.colliders` for every new target.
- **A body much smaller than the adult (children)** → the clip's hips motion and the face's points (`facePoint`, the
  mouth's ball and teeth) are in the adult's metres: the child sinks through the floor in a sit and the mouth ball
  stands out of its face. Scale the first by the hip height and the second by the head height (`CHILDREN.md`).
- **A pack leans, turns or loses its lid on heavy, muscular, old or thin bodies**, neutral fine (every culture's back
  pieces, 2026-12-25) → each rigid part turned with the one triangle of skin it was nearest, and beside the spine that
  triangle shears as the muscles grow. All the parts of a back piece on one joint now ride the back as one body
  (`_eval_back_ride_deltas` in `garments/core.py`): upright, tipping only forward and back with its slope. Pieces built
  before then, and git ignores them all, need `python godot/tools/godot_native_garments/refresh_back_shapes.py` once in
  each checkout (`--check` counts the ones still behind). Test: `tools/tests/test_back_pieces.py`.
- **A basket's wall comes out through its lid, an arrow stands beside its quiver, or a lid is black** (back pieces,
  2026-12-25) → two rules of `assemble_garment`. `Rule D_back` slid each small part of a pack onto the nearest *corner* of
  another part, though a lid stands 4 mm off its basket and only their corners are 2 cm apart; and which way a closed part
  faces went by a vote against the skin, a toss-up for what stands off the back, so one in five faced in and Godot drew it
  as a lining. Now only a part that floats is pulled in, surface to surface (`_seat_small_parts`; the compiler's own
  `[seat]` step asks the same of a back piece), a hoop named `..._band` goes where its tank goes (`_pack_parts`), and a
  closed part faces out by the space it holds (`_space_held`). Pieces built before then: the same refresh command, which
  reads the way back from `back_part_moves.json`. Same test.
- **A glove's thumb, a belt tube or a hat's spire is a dark hollow** (every slot, 2026-12-26; nearly every glove had it) →
  the same toss-up vote. `_space_held` now decides for the closed parts of every slot, not only of packs. It leaves the vote
  for what has no inside: a flat part, or a flat ring round the head or neck whose two mouths are wider than its sheet (a
  hat's brim, a gorget's collar), where "out" would mean the underside. The same refresh command turns pieces already
  built, in every slot. Same test.
- **A glove's fingertip ended in a hole.** Every builder ends a finger tube in a ring of 2.4 mm and nothing closed it. The
  assembler now draws that last ring together (`_shut_tip`, gloves only; it tells a finger by its shape, not its name) to
  0.1 mm, not 0: at 0 the compiler drops the flat triangles and a vertex. The refresh command does the same to built gloves.

## 3. Clothing fit and clipping

- **Check the measuring tool before tuning against it** → `shots.py` and `garment_audit.py` stepped the cloth 2 s from `max(0, t - 2)` and then snapped the skeleton to `t`, so for any `t` under 2 the cloth was from another moment of the stride. Rounds of tuning and every shot the owner judged held that error. A clip wraps: start `t - 2` back round the loop. When a fix moves nothing at all, suspect the picture first.
- **A leg through the back of a robe in a run** → the shin kicked straight back pierces the sheet, and a push out of a capsule only opens a collar round it. No padding helps. Take the cloth over the limb: points on the leg set how far out from the body's axis the cloth must reach at their bearing, the rows below hanging from them, the rows above running to the waist (`pushOut`, the hull). Along the axis's radius, so a front seam stays shut.
- **Two tiers of one garment in stripes** → they were clamped to one radius, and more padding moves both. Use a smooth maximum and feed it the rest radius, not where the chains swung.
- **A piece with no chains parting or lifting with the legs** → it is skinned to them: hang it from the hips (`skirt_weights(rigid=True)`) and stand it up against the pelvis's tilt, measured from the hips' joint, not the spine, or posture reads as a tilt. `mpfb_build --only` cannot re-export a library piece.
- **Skin through a garment that has no delete group** → cast rays out and in from the skin (`covered()`) to derive
  one; for tops with a partial group, union the ray result in (shoulders and chest came through T-shirts).
- **Knees and the crotch seam through loose library trousers** (cargo trousers in a crouch, a lunge, a roll) → tint the
  skin red and shoot: red is skin left drawn, not torn cloth. The legs stood off the knee up to 3.3 cm and the rays reach
  2.5, and rays along the normal from the crotch and the buttocks' cleft go between the legs. Longer rays (5 cm) plus a
  closure test (rays along +z and -z both meet the garment) hide them; `make_mpfb.py hides` redoes it from the GLBs.
  Garments settled to the body are not exempt: the made cultures' trousers showed the same knees in a crouch, so every
  legged item takes the cover (`legged_trousers`). Diff the red shots before and after on a magenta background: red
  gone is the fix, new magenta would be a hole the wider cover opened.
- **A hole beside the arm at a sleeve's edge with the arm overhead** (the stretch, a climb, a two-handed parry) → shot
  on magenta, the hole shows the background, and with the hide off it fills with skin: the top's hide reached right up
  to the sleeve's opening, which lifts off the arm. Hide no skin within 4 cm of the opening out on the arm (6 cm put the
  deltoid through the tee's shoulder), and draw garments on both sides: library tops are one-sided in their glTFs, so
  the sleeve's inside was missing too (Godot's push shader was already `cull_disabled`: check both twins draw alike).
- **A nipple through a T-shirt** (the man's, in the idles) → the base's nipples are a primitive of their own
  (`Human.nipple`), drawn over the skin: no hide reaches them. Hide such a part when an item hides all the skin under it
  (`hide_parts`). Draw the garments hidden and the hide on (A-pose, front and back) to see every such leftover at once.
- **A waistband through a T-shirt's back in a forward bend** (a heavy push, a swim) → the tuck drew the band in level
  toward a vertical axis; measure the way in from the trunk's axis (hips to Spine1) and the height as the greater of the
  trunk's and the world's (the trunk's alone untucked the back of the band in a crouch). Give a new per-frame pass its
  own scratch vectors: borrowing 50-figure.js's shared `cV` in `legCaps` put a skirt chain point inside a thigh in
  verify.py's walk (another pass reads it across frames).
- **Skin through a garment at one body size only** → test every body; seat ease and hem width that suit the neutral
  body under-fit the heavy one.
- **Trousers through tunics** (patches at the hip) → the under-layer's ease must be smaller than the outer's, widening
  toward the cuff; squeeze trousers under long loose tops.
- **Skirts parting like trousers in a walk** → skirt weights blended across both thighs, wider hem flares, then
  cloth chains.
- **Long robes tearing at the back when idle** (the buttocks push through) → back columns hang from just below the
  crotch, not from the waist.
- **Knees through skirts when sitting** → keep the knees inside; layered tiers for long outer sheets.
- **Hair through hats** → hats that cover hair carry a COVERS_HAIR flag and hide the hair; tall hats clear the crown
  (height at least the highest hit on the scalp plus 1.5 cm).
- **Hood open over the crown** (a slit of scalp from the brow to the crown; it kept coming back) → the hood is an
  open grid whose two edges meet at the front above the face opening; a smoothing pass run as "open" gives each edge
  one lateral neighbour and draws it back to its own side. Weld the two edge columns on every row where the opening
  is shut (`tools/garments/types/headgear.py` `hood`, 2026-11-15). Narrowing the opening does not fix it. Check a
  hood from above (`shots.py` pitch 0.45 and 0.9), not only from the front at eye level, where the slit hides.
  **Checked at build time since 2026-11-16:** `assemble_garment` runs `check_open_seams` (`tools/garments/core.py`,
  Check #10) on every head piece and fails one whose open part has two or more rows ending a little short of closing
  (over 1 mm, under a tenth of the row's length) with no closed row above them: an opening that never shuts before
  the crown. A slot that tapers shut under a closed crown passes. A new hood, cowl, coif or veil either welds its edges where the
  opening is shut, is built as a closed grid, or sets `slit_ok = True` on a slit cut on purpose. The check sees a
  part's own grid: a gap between two separate parts (a cap that does not reach its cowl) still needs the shot from
  above.
- **Toes through boots, a disc at the heel** → a shaft plus a capped foot tube, the heel found by ray.
- **Sleeves ballooning** (a straight shoulder-to-hand line leaves a bent arm) → loft along an elbow path; test against
  a torso-only collision set so the A-posed arms don't catch.
- **Chest shelf and armpit gaps on a wrap top** → torso-only collision, per-column hang, convex rows.
- **An over-garment tearing through the one under it** (himation through chiton) → hang it from the waist, raise the band.
- **Inverted faces as black seams** on horns and wings → orient normals per part by majority vote, not face by face.
- **Garment holes leave loose vertices** → delete loose vertices after cutting and record what was removed.
- **More than 64 items overflowed a 64-bit hide mask** → name skin regions by the list of items that cover them.
- **A random NPC wearing another culture's clothes** → tag every item with its culture and filter the wardrobe.
- **Fitted cloth crumpling at rest under the GPU push** (a loincloth's flaps winged out, a kilt's seat torn down the
  middle, a robe's back jagged) → before tuning, switch the push off and shoot: if rest is clean, the push is wrong,
  not the mesh. Two causes: a soft shell *outside* the capsule (everything within 4 cm moved out up to 3 cm) → a thin
  band either side of the surface (monotonic, so tiers keep order); and a thigh capsule on the femur, which sits toward
  the outside of the thigh, so a radius covering the flesh within swallows the buttock and crotch → no push in the
  thigh's top third (knees are what come through).
- **Legs thin under a long robe** → a "draw in toward the capsules" pass that loops over every capsule pulls each
  vertex toward all of them (a shin's into a ball at the knee, the inside of one leg toward the other) → draw to the
  nearest capsule only.
- **Breeches swinging as a sheet** → a name test for legged garments ("trousers") missed breeches and braccae; they
  were marked loose and their weights pooled below the crotch like a skirt's.
- **Boot cuffs through a long robe's hem** → squeeze the feet too under a loose long top, whatever the legs wear.
- **Change one variable per shot, and shoot the A-pose too** → toggling the push, the cloth sim (rigid) and the posture
  pass one at a time, A-pose against idle, told push, weights, chains and posture apart in a few shots; tuning blind
  cost whole pipeline runs.
- **A mantle torn at the shoulder blades** → colour the parts (vertex colours by `_vidx` range) before theorising:
  the trader's mantle back had sunk into the body over the whole upper back, held rigid by the chest while the spine
  bent in the clip and the posture. Weight tricks (contact, copied weights, chains on the collarbones) and reading the
  chain rest in the postured bind pose alone did not close it. What did: a chain's rest follows the garment's own body
  weights in the current pose (kit `bw`), whole for chains above the hip joint, by the top point for chains below
  (point by point there a robe's skirt followed the thighs), never the legs' weights.
- **Removing hidden triangles from a garment breaks Godot** → its glTF importer drops vertices no triangle uses, and the
  morph data no longer lines up. Keep every vertex referenced.
- **A cape's edge as a long spike at the idle** → a chain colliding with the arm (an elbow hangs at the waist) moves one
  column alone; chains do not collide with arms, the per-vertex push keeps cloth out of them.
- **A knee through a robe's front in a run, though the push covers it** → the robe's front lagged almost onto the
  thigh's axis (1-3 cm from the bone), and "out along the line from the bone" is noise there: neighbouring vertices went
  out left and right and the cloth split open round the knee. Blend the way out toward the leg's outward side the deeper
  the vertex lies (`(1 - d/r)^2`). Find this kind of fault with a CPU replay of the shader on `boneTransform` positions
  and a ray from each skin vertex out of its limb; pushing along the cloth's own normal measured worse.
- **Blue-grey patches on a shirt or robe in a stride, trousers seeming to show through** → the cloth folded over itself
  and its back faces lay at the front faces' depth (DoubleSide). Check by drawing the material FrontSide: clean means
  it is this. Draw back faces a centimetre further from the eye (fragment depth from the view position); widening the
  push or squeezing the trousers changed nothing.
- **A sheet over the arms hung from the waist shows the tunic under it at the back** → its back falls inside the seat.
  Hung from under the seat as robes are, it showed the tunic all over its back; cut the under-layer short instead (the
  grand boubou's to the waist: no more of it is seen). Check the A-pose first: a fault there is the cut, not the motion.
- **"Hang it from the waist as the monk's robe" is not for every robe** → it helped the skirts and the Yuni gown, but the
  Izani court robe's woven tabard tore across the hips; shoot each one.
- **Tall bodies tear a robe the default one wears well** → measure before blaming the capsules: the skin's distance from
  each capsule's axis (median and 90th percentile, by morph) against the push radius. Here they matched within
  millimetres; the thigh was 29% longer, and the robe's cut had no cloth for its stride.
- **A skirt split down the side of a leg swung back** → pushing out "away from the body's axis" sends a skirt's front
  out the back of a trailing leg; take the side the cloth faces (its skinned normal).
- **Belts round the hips flaring into fins** → they took the thighs' skin weights from the body; weight them to the
  hips alone (`.cloth.json` `hips`, `mods.pin_hips`).
- **A flap that poofs out in a stride** → the per-vertex push sends cloth between the thighs out sideways; a garment of
  flaps only is not pushed, its chains keep it off the legs.
- **Fitting order between items** → each garment is fitted alone, so an under-item's flap 3 cm off the body stood
  outside a shirt at 1.4 cm; check eases across items that are worn together.
- **Long thin streamers from a hat** → part of a head item hung below the "above the neck → Head joint" cut and took
  the shoulders' weights; give whole pieces (welded by position) that end above the neck joint to the Head.
- **A hat across the eyes** → the head bone runs from the neck to the crown, so fraction 0.5 is eye level: a brow band or a
  turban's first row sits at about 0.62.
- **A paint band painting a whole narrow part** → `B(where, a, b, ...)` takes metres, not fractions: a 0.15 band on a
  ribbon a few centimetres wide covers all of it.
- **Colours reading pale in the renders, and lemon in a world** → `make_garments.py`'s palette is LINEAR, written into
  an sRGB texture: (0.80, 0.32, 0.03) shows as a pale orange (0.91, 0.60, 0.19), and a world's ACES tone mapping lifts
  a bright orange further to yellow. Pick the colour on screen and convert it (sRGB^2.2): the Order's saffron is
  (0.60, 0.12, 0.005), its maroon (0.18, 0.025, 0.03). Deepening by eye in the palette's numbers barely moves it.
- **A people's strangers in another people's hair** → `styles` are only preferred (three in four); `style_share: 1` in
  peoples.json keeps them to their styles (the Order: cropped men, women to a bob).
- **Trousers in lozenges through a coat, a calf through a court skirt, even at the A-pose** → switch the push off first: here
  every fault went to zero, so the fit was clean and the push made the gap. A push outward cannot bare what lies under a
  closed surface, so look for a fold or a parted seam. Two causes, each found by switching one rule off at a time over
  all 66 outfits: "deep" was measured from the padded radius, so after `PAD_OVER` (5.5 cm out) ordinary cloth round a leg
  counted as deep and the mirror folded the tube's inner half onto its outer; and a full pad standing still held an open
  robe's panels off the thigh, so they parted at the seam. Deep is now measured from the bare limb on a hanging leg, and
  the pad comes in with the stride. Wider padding would have made both worse.
- **Tune a rule across the whole wardrobe, not on the outfit in the shot** → each of six tries here looked right on the
  case it was made for. Mirroring by the cloth's own normal cleaned the A-pose and nearly tripled skin in a walk; a pad
  per limb doubled trousers through tops in a run (the leg a runner stands on took none); and the bare-limb test bared the
  Yuni boubou at rest, which the old bug had been hiding. `tools/garment_audit.py` counts them in ten minutes: run it
  before believing a fix, and shoot the regressions it names, some of which are only the same patch a little larger.
- **Cloth that ignores every change to its chains: a staircase down a skirt, worst on the body with the most posture** → measure each chain bone's world position against its particle before tuning anything. Here bones stood up to 30 cm off at an idle: the offset
  came from the postured rest, the rotation from a frame built on the A-pose's. Set each joint on its particle. Every rule tuned before that was tuned against the wrong surface: the slits, the padding and more were re-judged after it, and the slits came out.
- **A slit that gapes, tears and flies out like wings, with fine numbers** → pixel counts fell 84% while the shots got worse: shoot it. Switch stages off first: the lips' ties made no
  difference, and with the push off the slit was clean. The leg is meant to leave through a slit, so do not push the cloth below its top off the legs (as a garment of flaps), and start it high
  enough that the thigh does not tear through just above it (24 cm above the knee here; 10 cm tore).
- **A rest-relative push reads well and fails** → a vertex keeping its rest clearance from each capsule leaves the fit alone, but over the wardrobe skin in a walk and trousers in a crouch doubled: rest clearance is too little
  over trousers in motion.
- **A rebuild in a fresh worktree loses the weave with no error** → the library's albedos are LFS pointers, and the textures came out a quarter smaller. Compare an untouched garment's GLB with its piece first (geometry
  and weights exact, image size close); `make_garments.py` now stops on a pointer. On Windows `make_mpfb.py` writes kit.json with CRLF.
- **Toenails standing out below a shoe's toe** (the woman, the limp, "toe bone sticking out") → the toenails are a
  primitive of their own (`Human.toenails`) like the nipples: `HIDE_PARTS` takes both, so a shoe that hides all the
  toes' skin hides them. A tool that rewrites `hide_parts` keeps the entries it does not derive: `make_mpfb.py hides`
  first wiped the animal heads' lips, brows and ears, and dropped three harnesses' nipples whose hide it had not
  changed.
- **A hide refresh needs the manifest's GLBs, not the newest ones** → hash every candidate piece against
  build-manifest.json and assemble a matching set from every checkout (and the published `.txt` pieces) first; garments
  rebuilt since the last committed manifest give hides for geometry that is not shipped.
- **Skin that is bare by design is not a fault** → a flat-colour count flagged the Dalab peasant's midriff and arms in front
  of skirts. Colour the skin by where it is at rest, take what the A-pose shows bare as the cut, and leave out the arms,
  the hands, the head and the feet.

## 4. Materials, alpha and textures

- **Patchy or red skin**: Blender's glTF exporter marks every material BLEND → set opaque or cut-out (MASK) per material.
- **Silver brows and hair**: a black image was filed as the normal map → drop normal maps that are not normal-like;
  cut-out alpha leaking to a transparent canvas → force output alpha to 1.
- **Beards drawing darker than the hair** → not the normals: the clear texels were black and darkened the mips. Fill
  clear texels with the texture's mean grey.
- **Soft beards invisible** → a lower alpha cutoff (0.12) for soft hair textures.
- **One eye untinted** → the iris mask took a black transparent corner disc for the pupil; alpha-test the mask.
- **Tint looked wrong** → make skin, hair and iris textures neutral grey and multiply the colour in at runtime.
- **Blender's Python has no PIL** → write images with `bpy.data.images` and `pixels.foreach_set`.
- **A corrupt PNG CRC in a downloaded pack** → fall back to ImageMagick.
- **Some library and community assets are broken** (404, corrupt, wrong texture names) → keep a SKIP list and a
  fix-up step; record CC-BY assets in CREDITS.
- **Fur shells hovered in a ring above the hat, level while the head stooped** → they were drawn in the bind pose:
  three r128 skins only a material made with `skinning: true` (the glTF materials carry it; a new
  `MeshStandardMaterial` does not). Set it on every material a SkinnedMesh draws with.
- **A garment's fur came out through what is worn over it** (trousers' pile through the boots' shafts and a deel's
  skirt in a stride) → shells stand off the cloth by the pile, so anything lying within the pile under another layer
  shows. Trim the under-item's fur by rest height (the boots' top, the top's hem: `furShells` kfF) rather than shortening
  the pile everywhere.
- **Which texels are fur is not in a baked garment** (one texture atlas per garment, a strip per part) → record it at
  build time (`fur_of`: the rows per part and band, with the metres per unit of u and v); for pieces already built,
  map strips to parts in source order and use the paint colours only to place band edges: by colour alone the
  ushanka's umber crown band read as fur.
- **A coat read as sand, not fur** → the skin showed between the strands and the tips were too bright: give a full
  coat an undercoat (its first shell whole where the cover is dense) and soften the tip and per-strand contrast. Not for
  sparse body hair: there the undercoat painted solid patches.
- **Fur hung over the eyes and down the nose sides** → a bare face found by the normal alone keeps the eye sockets and
  the nose's sides; mark it as an ellipse on the head's front, sized from the head's extents at rest (the base has no
  face weights: everything above the neck rides Head).
- **A furred face had no eyes** (the coyote coat over the whole head) → leave the eyes and the mouth bare as small ellipses
  in the face ellipse's own measure; first guesses sat a fifth of a face too high and too low, so check them on a shot.
- **No Blender, no marching cubes, and a head was wanted** → a signed distance field (smooth unions of ellipsoids and
  round cones) meshed by surface nets in numpy (a vertex per crossed cell, a quad per crossed edge, wound afterwards by
  the field's gradient, vertices projected onto the surface along it) gives a clean organic mesh in seconds
  (`tools/heads.py`). Thin parts (an ear's tip) need to be thicker than two grid cells or they break into fragments.
- **The procedural head's eyes looked uncanny** → bare spheres with a dot pupil staring straight ahead. Carve lids (an
  almond opening in the head, the eyeball recessed behind it), draw the iris in rings round the gaze with a dark limbal
  ring and a dark sclera, and turn each eye a little out. Check against the owner's photographs, not memory.
- **Its crown fur stood up like a hedgehog** → fur combed straight down stands up where the surface faces up; on a head
  comb it back along the head (nose to nape), and keep the fur sleek on the face, long only in the ruff.
- **A small feature (a nose's nostrils) is finer than the mesh's grid** → give it its own primitive on a finer grid,
  and keep the main field's blob under it smaller, or the smooth union bulges over it and hides it.
- **Shell fur stepped on a thin ear** → its layers show edge-on along the rim and the cup: fur a thin part only where it
  meets the body and let its shading carry the rest. A finer mesh did not help.
- **A blink without a face rig** → a lid as a band of sphere round the eyeball, hidden in the head open, and a glTF morph
  target that turns it shut; three.js runs morph targets on the GPU over the CPU slider morphs (copy the source mesh's
  `morphTargetDictionary` onto the figure's clone), Godot imports them as blend shapes (carry them through any mesh
  rebuild, after the morphs' shapes).
- **A piece's morphs without the export** → give each vertex `_VIDX` of the base vertex it should follow and ship the
  base skin's own morph entry under the piece's material names: the page's morph code matches by material and `_VIDX`.
- **The Godot test hung after a small edit** → a `:=` on a value from an untyped node (`mi.mesh.surface_get_format(s)`)
  is a parse error, and a parse error hangs Godot instead of quitting: give it a type (`var fmt: int = ...`) and load
  the script alone to see the error.
- **Sparse body hair read as dirt** → draw it in a colour partway from the skin's toward the hair's (`ink`), comb it flat
  and keep the comb per layer under a strand's width (more layers), or the streaks step like stairs.

## 5. Cloth chains

- **Cloth that lies on the body must not hang on chains.** A cloak hung plumb from the shoulder blades stands 4-6 cm
  off the small of the back; on chains held by the chest it swung into the back whenever the spine bent (holes with
  blocky edges, which look like texture alpha but are geometry: check the material is opaque before chasing alpha).
  Bind cloth within ~4 cm of the skin to the body's own weights, fading to the chains by ~9 cm, except over the legs
  (a skirt on a thigh must leave it as the leg swings).
- **The seat is in no limb's capsule.** A thigh capsule runs down the femur and the trunk's up the spine; the buttocks
  sit between, and every robe's back tore there in an idle. Give the chains and the per-vertex push a seat capsule
  per side, its ends rest points carried by the Hips joint.
- **A capsule needs a radius per end.** One radius per limb (a median of the surface) let the calf and the top of the
  thigh through long garments; measure the 90th percentile near each end, inside the limb (past its ends lie the foot,
  the hand, the trunk), and interpolate along the capsule in the shader.
- **The push and the trouser squeeze share a margin.** Drawing trousers in less put them out through the robe's knee;
  pushing the robe further out makes spiky folds. Keep the squeeze tight (8 mm) and the loose top's pad ~2 cm.
- **Layer order spans garments.** Chain layers were per garment, so a breechcloth flap (layer 1) and a shirt's skirt
  (layer 1) crossed; rank by slot first (legs under torso under head).
- Spring-bone chains on hanging garments (not trousers): roots pinned, collision against capsules on the legs and body.
- **Collisions undone** → the final length-keeping pass must run before collision, not after.
- **Robes crumpled onto the lap by a capsule lever** → reverted; simple capsules.
- **A parent-side rule flipped a chain 137° in Godot's walk** → limit it to near-level limbs.
- **Measuring swing in a test**: an angle metric saturates near π; measure frame-to-frame motion instead.
- **Robe chains Z-fold at their tops (bones past 1.5 rad)** → chain roots lie inside the body's capsules, and a push
  out to the full radius throws the next point sideways. Push no further out than the point's own rest lies from the
  capsule; on legs, floor that at the bare limb radius (a hips-following rest goes inside a thigh swung forward).
- **"Away from the body's axis" flips are for legs only** → on trunk capsules a forward-leaning chest sends a mantle's
  neck points through the body; on a leg, skip it for a point whose rest is on the thigh's inner side (a skirt's back
  centre goes out through the thigh).
- **Long chains rigid on spine joints** → clips pitch the spine hard and the hem's rest lands 0.7 m off; turn the chain's
  bind shape by the Hips' frame from its root instead, and give the root all its weights.
- **Finding which rule throws a point**: trace one chain's pushes per capsule (name, radius, before/after, rest) in
  Godot headless; switching collision, ring and layering off one at a time names the stage first.
- **Measure before baking fit into the pack** → a settle per slider end (the handoff's 1.2) would have moved almost
  nothing: MPFB's refit already keeps garments at their rest depth across every end. The clipping was between items
  worn together; `tools/ease.py` (height above the skin, under-item against over-item at the same spot) names the pairs.
- **Garments built apart meet where they are worn together** (a tunic at 1.4 cm over trousers' seat at 1.6) → settle at
  build time: under-layers first, each garment pushed out to a gap past every lower layer worn with it over the same
  skin spot, the push spread over the part's grid (`settle` in make_garments.py). Measured 16 failing pairs of 58 to
  edge vertices only. An item that lies between another's parts (pteruges between a tunic skirt and a cloak) needs
  part layers and the other built twice.
- **Robe panels flung out like wings at idle** → measure before toggling: per-chain drift from rest named a back panel
  whose rest sat inside the buttocks (its shape carried whole from a chest root leaning 10 cm ahead, turned with the
  tilted pelvis), and the layering pass threw it out through the body. Place hanging cloth by the hips with their
  heading only, fading the top point's offset out to the hip joint. Shots alone misled: a variant that "looked" fixed
  in one frame was just a calmer moment.
- **Hanging cloth must hang** → a chain's rest that rotates with the pelvis or the chest (rigid, or point by point by
  body weights) tilts with the clip's lean: a back panel sank into the buttocks, a cloak's front stood out like a shelf.
  Below the hips: placed by the hips, heading only. Above them, loose cloth: its fitted shape from its top point,
  heading only; stiff mantles that lie on the body keep following it.
- **A long garment on one who sits on the ground is laid, not hung** (`KCharSit.lay`, Godot): the hips tip back there,
  and strands aimed with them all go forward and down through the floor; let fall onto it they sagged and trembled. Take
  a strand's bearing from `p`, its own shape: `rest` is bent for the posture that plays. The cloth past a joint is stiff
  on it: joints set closer together do not shorten it. A hand on a lap goes up by the cloth that is laid under it.
- **Cloth that swings flies up as its wearer sits down**: the coats' tails stood over the heads. One who sits on the
  ground has them laid from the first moment, by the crowd's step (`_chains_lap`), in the full step too. Let first come
  to the ground, a hem has to go off sideways at once and went 8 cm through it: on the way down it curls out a quarter
  round before it is there. A cape or a kilt that is a sheet (`kchar_cape.gd`, `kchar_skirt.gd`) knows no floor and
  goes through it: nobody who sits so wears one yet.
- **The trouser squeeze pulls a flap to the legs** (`kc_push`: a legs garment under a loose top), so a back flap laid out
  behind came out as spikes: leave it where it is sat on.
- **A pauldron (an arc round the arm) on the wrong side of one arm** → a frame chosen from the arm's direction is not
  mirror-symmetric; centre the arc on the side facing up.
- **Painted round things in a stretched cell** (buttons in a 3 x 7 cm cell) come out oval: draw them round in metres.
- **Page shots of a walk were not repeatable** (the page's loop advanced the figure in real time between the script's
  steps, and each clip faded in from the last shot's) → `tools/shots.py` holds the loop (`_kchar.still`), resets the
  chains, starts the clip from a stop and steps it at 30 Hz: pixel-identical in any order. Use it for before/after.

## 6. Animation clips and per-frame passes

- **Every frame starts from the clip.** three.js's mixer writes a bone only when its value changes, so on a still
  frame (paused, scrubbed, a held pose) passes that turn bones after the clip (posture, two-hand solve, push) turn
  last frame's already-turned bone again: the figure creeps or jitters. Restore the clip pose each frame, then apply
  the passes once.
- **Z jitter on drive-cart, repair and die clips** → the hips' position track fought the mixer; apply it outside the
  mixer, after restoring the clip pose.
- **Libraries lack work and weapon clips** (hoe, anvil hammer, pickaxe, a straight thrust) → derive them: a source
  clip's legs and body (the standing idle, the combat stance) plus arms posed by forward kinematics and a two-bone
  solve per arm, the hand turned to hold its prop. Say in the docs which clips are made, not captured.
- **Loops drift**: take the drift over a cycle out (the loop plays in place) and keep it as a root speed for the game.
- **A looped one-handed swing used as a dig** put the left arm across the chest (the user saw the arm through the
  chest) → a made two-handed dig.
- **Thrust aiming up instead of forward** (the library's 'Thrust Slash' stabbed overhand) → a made thrust: hand
  drawn to the ribs and driven straight forward at chest height, the shoulder turned into it; the spear version
  underhand, right hand at the butt, left forward on the shaft (the library one clipped arms, spear and body).
- **Spear held behind the back** in the library's spear walk → keep its legs and body (fetched as a source only) and
  put the arms at the made thrust's guard.
- Check the whole clip in shots at several times, not one key frame: clipping usually lives mid-swing.
- **Elbows bent backwards** after the retarget (a source rig's arm rest maps the forearm past straight) → limit the
  bend at bake time about a hinge fixed in the upper arm (across it and the figure's forward at rest), and leave
  readings far past straight alone: an upper arm turned on its own axis (overhead) makes a fixed hinge misread a deep
  bend as a backward one, and "fixing" it swings the forearm 120 degrees.
- **A hand that only gestures** (scratching the air over the head, a sleeper's hands up) → re-pose the arm at bake
  time onto a target measured from the base mesh (a skull ball, the body's front at a spine joint), weighted by how
  near the clip brings the hand, so the rest of the clip is untouched.
- **Limbs through limbs**: test segments with radii (closest points of two segments), not joint points: the old pass
  tested the wrist and elbow points with no limb radius, so a hand sank 3 cm into a thigh before it moved. Test the
  hand to the knuckles too. A knee in a shoulder cannot be cleared by the arm (the shoulder is fixed): swing the
  thigh out, always the same way (a min-of-two-sides choice flips between frames and between runtimes), and cap it.
- **Round trunk capsules on the spine joints miss the chest**: the spine lies near the back, the man's pecs stood 5 cm
  outside. Use per-joint elliptical sections offset forward (measured from the base mesh). Exempt the shoulder's
  end of the upper arm from the trunk test, or every arm raised in front of the chest gets shoved (a hand at the
  forehead lifted off it, a two-handed pistol grip spread apart).
- **An arm push that solves afresh each frame teleports** (the owner, frame by frame: the arm snapped round a thigh
  or knee): which obstacle is deepest, and which side of it the limb lies, change between frames. Keep each bone's
  push turn from the frame before, ease it back to the clip's by the clip's own time (the lab's frame steps set the
  time and update by 0, so a dt-based easing never relaxes there), push on from it, and limit how fast a push turns.
  A leg push of "the least move that clears" jumps when the knee lies inside the shoulder; use depth over how far
  the gap already points the push's way (with a floor), which fades to nothing as it clears.
- **A floor on the elbow angle makes arms rigid**: most frames of a gently moving idle sat under it, so the elbow
  stopped moving. Offset the whole arm's bend by what brings its least bend to a relaxed angle, fading with bend.
- **A clip's hand put on the head needs its orientation set, not only its fingertips**: rotating the clip's hand to
  aim the fingers left a claw with the wrist bent back. Set the palm toward the scalp, fingers back along it, and
  the wrist forward of the palm so the forearm arrives naturally.
- **Measure a stateful pass by playing, not by jumping to times**: with kept turns, sampling a clip at scattered
  times reports large differences that are only path dependence; compare poses played from the clip's start.
- **Do not turn knees out of the belly**: a sprint's raised knee and a crouch's thighs overlap a trunk capsule while
  the body is fine; only the owner's actual cases (knee in shoulder) warranted the leg push.
- **Joints a body carries unused** (the lower arms on a two-armed body) must be skipped by every pass that moves
  other limbs: here they pushed legs aside, and only the JS-to-Godot joint comparison showed it.
- Measure a pass's reach before calling it done: the joints of every clip at a few times on all six bodies, before and
  after (regressions showed in clips nobody flagged: idle 2, the pistol stances).
- **A made clip's key poses checked on the canonical skeleton miss by 5 to 7 cm**: the posture pass bends the spine
  forward on top of the clip, so the head is further forward on the page than in `_Rig`'s forward kinematics. Dig's lift
  and the hammer's swing went through the bowed head although the clip's own numbers cleared it. Aim the clip for 8 cm
  clear (a script over `_Rig` per frame: the tool's points and the hands against the skull ball and a face ball), then
  measure on the page. Route a swing round the head: out to the side on the way up, down in front of the shoulder before
  it swings in (a straight line between two key poses beside the head passes in front of the face).
- **A keep-out added to a pass every clip runs reaches far past the clip it was for**: a jaw ball in bodyFix (for Chop)
  moved the one-handed sword clips' hands 8 to 18 cm. Sweep every clip that holds a prop, page before and after (joints
  per frame, six bodies), and switch such a pass on per clip in the data when it changes clips nobody flagged.
- **Arms through arms** (Arms folded: each wrist 2.5 to 3 cm into the other arm) → test the forearm (elbow to wrist) only
  against the other arm (a hand may grip the other biceps, so it never clears), at the narrow-end radii (one radius for
  the limb overstated the wrist and the lower biceps by 2 cm), and move only the forearm in front, along the chest's
  forward axis: the closest-point way lifted the top forearm and, about the elbow, the hand to the collarbone; forward
  square to a folded upper arm (which points down and forward) also tilts up; and each arm pushed out of the other in
  turn ratchets both forward frame by frame. Stand aside while both hands hold one prop (the two-hand solve owns the
  left arm). Measure on the skinned meshes, not the capsules.
- **A faster push for a fast clip makes other clips jump** → letting a deep push turn three times faster cleared the
  climb's knee but jumped hands 2 to 9 cm a frame in dig, harvest and repair. Scan every clip's largest frame-to-frame
  joint move (relative to the hips) on all six bodies, before and after; run the old page twice to see the noise.
- **r128's `SkinnedMesh.boneTransform(i, target)` ignores the point passed in** (it reads vertex i): skin a normal by
  the vertex's bone matrix (`boneMatrixWorld * boneInverse * bindMatrix`) yourself. A probe that offset the point along
  the normal read zero depth everywhere.
- **A hand baked onto the head floats after posture** → posture tips the head and keeps the upper arms' direction, so
  the man's (larger) posture carried his head away from Confused Scratch's palm: give the clip a `face` entry (a point
  in the head's frame) so toFace puts the palm back after posture, in both runtimes.
- **A foot held toes-down through a swing** (Limp) → bake a floor on the foot's pitch (`derive: feet`); a walk's toe-off
  passes it for a frame, so judge by how long a clip stays past it, not the extreme.
- **Baking a crowd's still poses** (`src/60-crowd.js`, 2026-10-20). A figure's pieces are SkinnedMeshes on r128
  materials with `skinning: true`, so they cannot simply be drawn as InstancedMeshes: bake each vertex through its
  bones (`SkinnedMesh.boneTransform`, after `skeleton.update()`) into a plain geometry, and give it vertex colours (its
  map sampled at the uv, times the material colour, which carries the skin tone, hair colour and dyes) so one Lambert
  material draws every look. Three traps: `fig.play()` cross-fades 0.25 s from the clip before, so a bake taken right
  after a play is a blend of two clips (stop the mixer and clear `fig.action` first); `traverseVisible` from a hidden
  group visits nothing (keep the baking figure visible, just off the scene); and a figure's `update(dt)` advances the
  clip by `dt * cadence`, so a frame at clip time t is `update(t / cadence)`.

- **A look-at that judges "off target" by the face gives up exactly where it is needed**: Charged slash's head looked
  115 degrees aside with the chest square on, and a cut-off on the face's angle switched the pass off there. Judge by
  the chest's forward (a spin turns the chest away; a head turned aside does not), clamp the head's turn, let the eyes
  make up the rest.
- **The baked head is not the drawn head**: the retargeted clips read 20 to 40 degrees head-down in the bake and the
  posture pass lifts them at run time. Anything that aims the head (a look-at) runs after posture, in both runtimes.
- **MakeHuman's eyes are weighted wholly to Head**: there are no eye joints, so a gaze is a vertex turn in the eye
  shader about each eyeball's centre (from data, offset from the head joint). three.js turns in rest space before
  skinning; Godot's VERTEX arrives skinned, so the turn and the centres go in carried by the head (R G R^-1).
- **"Flatten the swing", not "lower the arm"**: a captured slash that rose from hip to over the shoulder, lowered by a
  fixed angle, cut at the waist. Squash the hand's elevation from the shoulder toward a level plane instead.
- **Godot's `play()` of the clip already playing does not restart it**: a test that plays a one-shot twice samples
  the idle the second time. Seek to 0.
- **The step a one-shot ends in is a step like any other**: the figure went back to its loop and skipped the passes, so
  for one frame the clip's bare pose showed (the head flicked 10 cm forward and back, a hand left its axe by half a
  metre), and a fall held at its end dropped its posture in that frame. Gate a pass on "a clip holds the body"
  (`KCharFigure._in_clip`), never on `player.is_playing()`: a finished or paused player still writes its pose at every
  `advance`, and only `stop()` ends that (a pass that turns a joint would then add up). Lay one down who has fallen
  already with `stay_at_end()`. `godot/tests/character/clip_end_test.gd` steps every one-shot through its end.
- **The posture is for a body that carries itself**: kept on one who lies where a fall ended, it held the head 10 to 18 cm
  off the ground (face down, the man's chest with it). `_let_go` takes it off as the trunk goes down and gives it back as
  the body gets up. A cure for a jump has to end in the right pose, not only get there smoothly: compare the last frame
  with the one from before the fix, from the side at ground level (from above the lift did not show).
- **One who falls lies where the clip's actor lay, not on the ground**: the falls end a hand's breadth over it or in it
  (`knock_down` 9 to 12 cm over, `dead` 8 to 19, a fighter's fall with the arms 33 cm up and the legs 14 cm in; along a
  slope of 20 degrees 40 cm both ways), another way on each body. `kchar_lie.gd` lets the joints give until the *skin*
  touches (not the colliders: they are round where a back is flat, and lie up to 7 cm deeper). For a host: keep one down
  with `fig.stay_in_clip()` as the fall begins; give a sloping ground in `fig.ground` (it is asked for a point of the
  *world*: a town mounted at its pin turns that into its own, `esper/es_dead.gd` `_ground_under`); step it until
  `fig.lying` (or `is_falling()` is over), then it may be left. One thrown loose: `KRagdoll.go_limp(dt)` in every step
  once it has `settled`. One posed by hand: `KCharLie.settle(fig, ground)`; one lifted off its slope: `KCharLie.upright`;
  one bound or sat up: `fig.picked_up()`.
- **One who lies gets up through `fig.gets_up()`** (`kchar_rise.gd`), its node stood over its hips with `lying_yaw()`: a
  get-up clip begins on its actor's back, and AnimationPlayer's own blend leads every joint through the *rest pose* (one
  lying on the face went feet first half a metre into the ground; one thrown swung half round). Take the difference of
  two far poses once and fade it: slerped afresh in every step, a turn near half a circle goes now round one way, now
  round the other. Turn a knee or an elbow by its angle round the line from hip to foot, shoulder to hand.
- **`seek()` right after `play()` poses the body at once, for a frame**: begin part-way into a clip with
  `fig.play(clip, at)` (below).
- **A joint its clip has no track for stays as the passes left it** (75 of the 539 clips lack some: a fighter's fall the
  shoulders, `walk_head_basket` the head, most `kk_*` half the spine): a pass that turns it turned it on again in every
  step, so heads spun and the arms of one thrown stood straight up. `_unturn` puts it back first, and a fade out of such a
  clip begins from that turn too (`KCharFade.into`; from the one the hold had left it in, a mace swung 43 degrees round as
  `kk_death_b` ended); a new pass that turns a joint not in `LOOSE` adds it there, and one that moves a joint files it in
  `_shifted`.
- **Never read a joint's scale back to write it again**: a rounding error a step grew into a head 18 m off (`KRagdoll`,
  a body left lying in a ruin). Keep the size it began with.
- **A seated clip sits on its actor's seat, and its name does not say on what**: `sit_floor` is a *chair's* (on the
  ground the seat hangs 40 cm up), `sit_crosslegged` is the ground's (the knees 7 cm in it), `ual_sit` a stool's, up on
  its toes and looking up; and a tall or a short build is 10 to 15 cm off again. One sat down on a thing goes through
  `fig.sits_on(clip, high, back, room)` (`kchar_sit.gd`), which brings the seat, legs, feet and hands onto what is there.
  Measure the skin against the thing itself (`tests/captive_seat_test.gd`) before believing a clip's name.
- **One of a crowd who sits on the ground needs its host to say so** (Godot, `KratorSimCrowd`'s pool): `on_ground` true
  in its entry beside a sitting `idle_clip` (`sit_crosslegged`; in `ual_sit_talk` the legs are then crossed too), and
  on a slope `ground_up`, the ground's way up there. Without it they sit as on a chair: Skyroost's supper and the
  nomads' camps hung 36 to 47 cm in the air. The figure's own call is `fig.sit_down(clip, seconds)`. A town's test
  takes the height as it is drawn, far mesh or not, from `seat_of(entry)` in `tests/character/ground_sit_test.gd`.
- **A cross-fade takes each joint the short way between two clips**, not the body: between standing and sitting on the
  ground a foot went 20 cm through it and joints 80 cm in a step. No clip goes down or gets up, so the pose it was in
  goes over into the clip's (`_go_from`, `_go_over`): hips and feet straight there, the legs bent between, all of it
  along the way and the turn its node makes meanwhile. Straight in the world, one who turned as it sat had a knee swing
  round.
- **Put the next clip on before the node is moved and turned**: what goes over from the old pose starts from where that
  was. A town turns a walker at once; turned first, one who got up spun a quarter round, sitting, in one step.
- **On a stair the walk goes by the treads, not by the clock** (Godot, `kchar_climb.gd`): a walk is made for the level,
  and on Skywatch's stairs the feet were up to half a metre in the stone before them or hung over the steps behind. The
  host says each frame what is under one who walks there, `fig.climbs` (in a crowd's pool the entry's `climbs`, with
  `exact_y` and a `world_pos` on the line through the middles of the treads): a stair's numbers or a slope's, no rays.
  The clip is then as far on as its walker is, one tread a step, and a foot stays on its tread until it leaves it. The
  light step does it, so it holds at every range. One who stops there to talk, or goes across, has both feet on one
  tread.
- **One whose feet go by where it is has to be there in that very frame, and to have steps of its own**: a town that
  works out its people ten times a second moves a walker by hops of 12 cm, and the feet hop with it; a far figure that
  shares its pose (`_far_pose`) has another's steps.
- **What a ray meets on a stair may not be what is drawn**: Skywatch's flights are boxes to the eye and one smooth ramp
  to a body, half a tread off. And a landing may reach out over the stair's last tread (by 30 and 54 cm on two of
  them, until each flight was ended at its landing's edge): a foot in the middle of that tread was in the landing. Measure heel, ball and tip against the drawn boxes,
  from end to end: `tests/skywatch_stairs_test.gd` has the town's builder draw each flight once more for them.
- **Small treads are taken two at a time** (`climbs["two"]`; lofts and house stairs, and since 2026-12-27 the town's
  own, all 16 to 22 cm high and 26 to 34 deep): one tread a step is a patter. The foot then has to clear the edge of the tread between, right before its
  toes: it lifts twice as fast (`LIFTS_TWO`), and going up it is set down 5 cm nearer the edge (`BACK`), or its heel's
  swing is in the riser; going down that would put its ball over the edge of an open house stair, but on treads that lie
  over each other (`climbs["heels"]`) the heel needs it there too.
- **A person's feet are placed by the floor they stand on, not by the town's bare ground** (`KCharFigure.foot_ik`, sim_crowd.gd
  `_foot_ground_of`): paving lies a hand over the ground, and near the viewer everybody on it stood 5 cm in the stone.
- **Two hands on one load want one turn of the trunk** (`_hands_lean`): turned for the hand that was worse off, then
  for the other, the trunk of one behind a crate ended up bent to a side, and a hand up to 34 cm off its hold. It takes
  the least turn that brings both within reach.
- **A clip's pelvis may be turned 40 degrees from its chest and its knees** (`sit_crosslegged`): what is narrow and hangs
  before or behind (an apron, a cloak) goes with the chest, what goes all round with the pelvis.
- **What no clip moves (a second pair of arms, a beast's legs) has no pose of the clip's to turn from**: a pass that
  moves it gives it a pose of its own, after the pass that sets it (`bring_own`).
- **A clip's frame put on the bones by hand is the bare clip**: no pass has run (the posture, the hips of its build, the
  arms out of the trunk, the cloth, the eyes), and what is aimed on top of it goes where that pose leads. A captive out
  cold had the head bent over the back, or in the trunk, and the coat hung straight as on one who stands. One held still
  is stepped as any other: `fig.hold_out_cold(clip, at)`, then `_process` each frame. Its head is let down from the
  *chest* (55 degrees from its rest there puts the chin on it on every build), not aimed at the world's down. The next
  `play()` is its coming to; posed anew at that moment, its coat flew up.
- **`Skeleton3D.reset_bone_poses()` gives a figure the plain body's joints**: what its build moves (its height, a child's
  years) is in the bones' *poses*, not in their rests. One tied up, carried or let go had the knees up to 13 cm off, and
  kept them so until it was next dressed. `fig.rest_joints()`; or keep the places and put them back (`KRagdoll.stop`).
- **NOTIFICATION_TRANSFORM_CHANGED comes later in the frame**: what a node carries along by it is not there yet when the
  next line reads its bones. A raider put down (`KFightBody`, its figure on a holder of its own) lay near where he had
  first fallen, 2.7 m under the ground. `set_notify_local_transform(true)`: that one is told at once.
- **A player that is only sought never leaves a fade**: after `play(clip, 0.25)`, `seek()` moves the new clip and not the
  fade, so the clip before shows at full weight until the new one ends (the Character Lab stood in its first clip
  whatever was chosen). `player.stop()` first. (The fade of `KCharFigure.play()` is its own since, and goes on as far as a
  seek goes forward; stopping first is still what shows the new clip's pose at once.)
- **The AnimationPlayer's cross-fade turns a bone over** (`play(clip, 0.25)`; an AnimationTree adds up the same way): it
  scales each clip's turn away from the bone's rest, the shorter way round, and that changes sides in the step in which a
  clip takes the bone past half a turn from its rest (`attack`'s upper arm 0.93 s in; 31 of 374 clips do, 22 of them with
  the hips). An arm turned 168 degrees in one step and the hand went 90 cm. `KCharFigure.play()` plays the new clip at
  full weight and `kchar_fade.gd` leads the pose into it: give a figure's `player.play()` no blend time.
  `godot/tests/character/clip_fade_test.gd` cuts 18 clips into each other.
- **What a cross-fade of one's own has to keep**: the old clip moving (a frozen pose stops a stride dead at the cut); the
  way round it set out on (worked out afresh in each step, the shorter way changes sides again); a fade that is still on
  as the next begins, inside that one to its own end (dropped, walk and run changed about every two steps wound a foot 111
  degrees off both); the first step in the old clip's pose alone, as the engine has it; and unit length, in every step
  (`Quaternion.inverse()` is only the conjugate: the errors multiplied from fade to fade until a rotation was zero).
- **People who change clips together are kept out of step by where the clip begins, not by a long first step**: the crowd
  stepped a figure 0.05 to 0.4 s in one go after `play()`, and most of its 0.25 s fade, or all of it, went with that step: a
  hand jumped half a metre. `KCharFigure.play(clip, at)` begins the clip `at` seconds in with the fade at its beginning, and
  the figure is stepped by the frame's time. (`seek()` after `play()` puts the new clip's pose on the skeleton there and
  then; `play_section(clip, at)` with `reset_section()` does not, and the clip still loops through its beginning.) Only a
  pose nobody has seen is left at once, by `play(clip, 0.0, true)` and a long step: a figure just built, out of sight till
  now, or a pool's that stood elsewhere as someone else a frame ago. `KratorSimCrowd.change_clip` does both, for the caravaneers
  too, and has the clip keep up with the walker again before its first step (`_at_pace`: `play()` puts it back to its own
  rate); `godot/tests/character/crowd_fade_test.gd` drives the crowd through it at every distance. (Don't tell by `pose_acc`
  whether a figure's own pose has been seen: `_far_unshare` leaves it at 1.0 and only the far steps set it back.)
- **Set a shared clip only where that changes it, and let its record say how it plays**: `animation.loop_mode = x`, the
  same value too, has the player of every figure of the body build its tracks afresh in its next step, over 1 ms each.
  `KCharFigure._loops()` sets it only where it differs. `plays_once()` says which clips play once: the body's own clip list
  (`skeleton.json`), for a clip pack's clip its record (`clip-packs/*.json`, `"loop": false`). Both libraries of a body, the
  crowd's and the one a figure loads, are settled by it as they are made, so play has nothing left to change. The packs'
  falls were set to loop by `play()` and back by the fight, and each fighter down cost all the others of the body a step.
  One who is to stay where a clip ends (a fall): `stay_in_clip()`. `godot/tests/character/clip_fall_test.gd` counts
  `caches_cleared` on the others.
- **A player advanced where its clip has ended reads all its clips afresh in every step**: it finds the end again and throws
  away what it has read of the whole library (Godot 4.7.2, `animation_player.cpp` `_blend_post_process`), 0.6 to 1.6 ms a
  step with 374 clips, 0.004 while the clip runs: in the crowd's light step one who lay there cost as much as fifty who
  walk. `KCharFigure._advance()` leaves the player alone at a clip's end (`_held_clip`), and `KCharFade.last_pose()` puts
  the clip's last pose, worked out once per clip, on the skeleton in every step, for the passes turn joints on top of it. It
  goes by way of the bone's rest, as the mixer does: read straight from the track, one turn in a hundred came with the
  other sign. A host that advances a player itself should stop at the end too. `godot/tests/character/clip_held_test.gd`
  steps a held figure beside one whose player is advanced.
- **An easing kept by the clip's own time takes a change of clip for time gone by** (`_body_fix`: every kept turn let go
  in one step, a foot jumped 9 cm at the end of a climb): `play()` sets its clock to the new clip's position.
- **Judge a jump by the steps before it, not by a distance alone**: a hand at the end of a swing goes 5 cm a step quite
  smoothly. Compare a joint's step with its longest of the three before.
- **Someone gestures, then walks on the spot (2026-12-26)** → a clip that plays once goes back to `KCharFigure.looping`,
  the last loop played: for whoever has just walked up, the walk. Every town crowd did it after `take`, `drink`,
  `ual_consume` or `agree`, and one look at a sip did not show it: watch a clip past its end. The shared crowd leaves
  one who stands the idle to go back to as it begins a clip (`sim_crowd.gd` `_begin_clip`); a host that changes a clip
  itself sets `fig.looping` too.
- **Two `@src` clips side by side swapped places** when each was inserted by counting the clips built so far; give
  every clip a place (its source's index in the build order) and sort once.

## 7. Posture

- After retargeting, all figures leaned back at the mid-thoracic spine with their chests out, and the shoulders hunched.
- A spine pull-back made it worse (lordosis). What helped: bend the spine **forward** (about 22° in total on the
  woman, 30° on the man: Spine −6, Spine1 −8 to −12, Spine2 −8 to −12), let the neck take back about half so the head
  stays level, drop the shoulders about 9° and draw them back 10°, and keep the upper arms' world direction so aims
  still land.
- Apply the angles in the figure's frame (world X axis through the figure's orientation), not each bone's local axis.
- Five rounds of guessing angles from screenshots ended when the user got a Posture panel with Copy/Apply JSON. Build
  that kind of control first next time; keep the values in `data/posture.json`.
- **One posture for every clip is not enough**: the angles that make the idles right lift the chin in a walk (the
  clip already leans forward) and over-hunch a crouch. Give each clip a change of its own on top of the body's angles,
  kept as a difference so a later change to the body's angles still reaches it, blended through cross-fades.
- **Large pitches about the figure's axis kink a twisted torso sideways** (the man's ribs in idles 5, 13, 14, at
  Spine1 -40): pitch each joint about its parent's side axis as the clip turned it from rest. On an upright torso that
  is the same axis, so tuned numbers survive the change.
- **Not every chest fault is posture**: switch the pass off before blaming it. The man's nipple through the T-shirt
  showed with posture off too (a shirt-fit fault), only worse with a big shoulder drop.
- **A pass that only the full step runs makes a town of other people** → a crowd stood as the clips alone have it, the men with
  arched backs, chests out and heads poked forward, and straightened up in one frame as the camera came near. In Godot everybody has
  the posture (`kchar_posture.gd`: 8 us a pose for a man and 4 for a woman, where it was 84 and 43; 16 and 5 with the feet kept): what
  stays while a clip plays is worked out once, the rest in one go up the spine. Hold the tiers to each other in degrees and centimetres,
  all the way from 60 m to 3 m (`upright_test.gd`). (2026-12-26)
- **A clip made of another one has its chin and not its posture entry** → the walk's entry in `posture.json` brings a man's face down
  by 36 degrees and a woman's by 20; whoever pulled a cart or led a camel in a clip derived from it looked at the sky, up close too.
  `KCharPosture.of_clip` gives a clip with no entry the one of the walk or run it is made of. Look at the face, not at the back alone.
- **A joint that a clip has no track of is turned on and on** → the exporter leaves out a joint that never leaves its rest, nothing sets
  it back between frames, and each pass after the clip turns it further: the head under a basket went round. `add_tracks` gives every
  clip a track of each joint that is turned after it.
- **Tipping the hips sends the seat through the coat** → the push shader must know of the seat's capsules wherever posture runs, and at
  every distance, not near by only (`KCharFigure._caps_set`).
- **Tipping the hips takes the feet along** → whoever stood trod about and whoever walked slid, up to 2 cm. Put the legs back to where the
  clip has the feet, the hips let down as far as a straight leg needs (`KCharPosture.hold(true)`, then `stand`), for the clips whose feet
  stand (`KCharFigure._treads`), not for who sits, rides or lies. Hold the ankles to the full step as well as the back.
- **"Forward" is not forward for everybody** → the lean is about the figure's side axis and the spine's angles about the joint's below, which
  is right for who is upright with his trunk square to his hips. A standing form with the hips of one clip under the trunk of another sent a
  man's chest 10 degrees over to his right (`own`: pitched about each joint's own axis instead), and a man tossing on his side had his head
  go 18 cm down into the bed (`ON_HIS_SIDE`: not tipped). The full step had both. A side view hides the first: shoot the front too, and look
  at every clip that lies, not at the ones that stand only. (2026-12-26)
- **A probe that steps with dt 0 after `play(clip, 0.0)` reads the clip before** → what a clip changes of the posture is eased in with the
  cross-fade. Step once by a second first, or set `fig._pose_fade` past it: a tool that made a new clip from such a pose kept the wrong
  back in it. (2026-12-27)
- **A build.py reading text without `encoding='utf-8'`** decodes UTF-8 as cp1252 on Windows: the page's non-ASCII
  labels garble and every hash moves. Read bytes for hashes with `\r\n` made `\n` (a core.autocrlf checkout).

- **A clip that stands on the ball of a foot pitches the toes into the ground**, and a sandal's flat sole with them
  (it looked like a garment bug). After the clip, turn each toe joint up until a point ~6 cm ahead stays on the ground.

## 8. Props and hands

- Measure each body's hand frame at rest (palm normal, finger direction) and define grips in it.
- Two-handed holds are solved (a two-bone solve for the support hand), scaled by the body's size: constants in metres
  missed on the giant until multiplied by its scale.
- **Wrong hand** (lantern) → the hold names a hand per clip; check `hold` in the clip data before touching the prop.
- **Shield facing backward** → flip the prop's model, and check a low-hand variant separately.
- **A bucket or a lantern follows the forearm** (it is modelled hanging along the fingers) → give the prop the axis that
  should point down (`hang`) and turn it about the grip every frame so that axis points down; a bowl the same, up.
- **Bow loosing at different times on different bodies, and the arrow coming back after the shot** → the string and
  arrow were guessed from where the hand was (behind the bow, within a zone): long arms leave the zone early, and a
  hand passing behind the bow on the way down draws again. Take when the arrow is on the string from the clip, as
  spans of clip seconds read off the clip (hand speed and draw length over time), so all bodies loose at once.
- **Draw to the chin, cup to the lips, bite to the mouth** → one pass: a hand's point (grip frame) moved onto a point of
  the face (head-joint frame, turned with the head) by the arm's two-bone solve, the hand keeping its turn. Weight it
  by time spans, not by how near the clip brings the hand: Bow shot's draw is 20 cm above the head, and the reach to the
  quiver passes the face. Hold the weight to the loose and ease out after it, or the hand drifts off before the shot.
- **A goblet's rim at the eyes, a skewer's first piece by the ear (2026-12-25)** → the clip's `face.point` is the plain
  cup's, 6 cm up the handle. A prop of another size brings its own `point` (`props.json`) to the lips. The points had been
  written by eye and nothing read them: 58 of 60 vessels had theirs inside the open mouth or on the rim's far side, and 14
  of 63 foods off their first bite. Measure a number on the model before the first code that reads it, and keep a check
  that does (`godot/tests/character/sip_contact_test.gd`).
- **An empty fist at the lips and the cup down by the hip (2026-12-25)** → a sip or a bite clip lifts the hand its `face`
  record names (`drink` and `ual_consume` the left, `sit_drink` the right), and an activity's row names one hand for all of
  them: 47 of 239 cases had it wrong. Do not swap the row, or the seated clip goes wrong instead: hold
  `KCharFigure.hold_for(clip, prop)`. A table in code that picks the clip itself (`sw_sim_layer.gd`) names the hand by it.
- **Godot 4.7.2's `TriangleMesh` queries pass over small triangles without an error** (an epsilon on the area):
  `intersect_ray` under 5 mm2, `intersect_segment` under 5 mm2 divided by its length in metres (250 mm2 for a 2 cm one).
  A cup's rim is made of those: ask a copy of the mesh at 1000 times its size.
- **A symmetric prop's "upright" chosen one way only flipped it 140 degrees** (the bow held top limb down) → take the
  nearer of either end up.
- **A keep-out pass that starts afresh each frame flips sides**: Block 2's sword, pushed out of the head by turning the
  wrist, jumped across it between two frames (tip 40 m/s against the clip's 3). Start each frame from last frame's
  correction, easing back to the clip's: the push stays on the side it went round. Check by tip speed against the
  page before the change, over every clip that holds the prop.
- **A head keep-out that is only the skull misses**: the blade went through the neck and out of the upper back. Use the
  skull (with the hair), a taper down to the neck joint and the trunk's capsules, each widened by half the blade's width.
- **Two-handed parry's wrists crossed** because the left hand was put below the right on a sword whose clip holds the
  left above (toward the blade) → per clip `lead_left`: the prop slides up through the right hand, the left holds above.
- **One arrow for every body leaves its head behind the bow on long arms**: a full draw is about 1.5 times the arm
  (shoulder to wrist) on every body, so size the arrow to the arm (1.65 arms) and cap the draw a few centimetres short.
- **A two-hand grip that re-chooses its thumb side every frame flips** half a turn round the handle when the clip's hand
  passes square to it (Two-handed parry, 0.47 to 0.83 s on the man only): choose it at the hold's first frame, keep it
  for the clip. Test a hand's turn per frame, not only whether it reaches.
- **A left hand upside down round a haft** (Overhead chop, Heavy blunt swing, Two-handed parry, 2026-11-26): the left grip
  frame is the right's mirrored, so its +Y is the little finger's side, and "the clip's thumb side at the first frame" came
  out either way by body and by the clip played before (that frame still blends it). Take the side from the prop: the
  left index side toward the head, i.e. the left +Y against the right's. Then roll the hand round the haft to bend the
  wrist least (its axis nearest the forearm's line) and give the forearm half the twist that is left: "fingers away from
  the shoulder" wrung the wrist 160-180 degrees where the haft ran along the arm (Spear advance). Measure the twist from
  the hand's rest turn on the forearm, not from the identity.
- **An eased keep-out sweeps through what it avoids** (Bow aim and scan, "not fixed!"): the least clear cant switched sides
  between frames (+30 to -20) and the eased cant crossed upright through the thigh, while the check read the cant it was
  heading for. Try the steps on the current side first, measure at the angle drawn, hold a clear angle while the step to
  the wanted one is blocked, and rate-limit the escape when the leg comes to it.
- **A max over frames starts at the least value**: a thumb check `max(thumb, dot)` started at 0 could never read -1 and
  failed every clip; and a 40-frame loop over a 39-frame one-shot measured the idle after it.
- **A keep-out that watches capsules misses the limb's own line** (Long gun shot, round 5): the rifle's butt runs straight
  back from the pistol grip and the clip's forearm does too, so the forearm sat in the butt on every frame while the stock
  keep-out, watching the upper arm, read 0. Test the skinned mesh against the prop's real box once; fix it by swinging the
  elbow about the shoulder-to-wrist line (hand and prop stay put), the lower-elbow way first, never across the obstacle.
- **A two-bone solve keeps the clip's elbow**: Bow shot's elbow stayed up by the head. Give the solve a pole when the pose
  has a rule (a drawn bow: back along the arrow, level), blended by the same weight as the reach.
- **A bowl on a hanging arm goes through the forearm**: turning the palm up is not enough when the clip holds the arm
  down or back; put the wrist in front of the belly with the two-bone solve first. A cup held by the left grip frame
  can come out upside down: keep its mouth up with the wrist, except while it is at the lips.
- **Capsule keep-outs miss loose clothes**: the bow's limb cleared the leg capsules but went 5 cm into cargo trousers.
  Measure against the drawn mesh once (skin it with `boneTransform`), then widen the capsules by what it shows.
- **Bound a clip test to the clip**: a one-shot that ends goes back to the last loop, which may lack the clip's data
  (spans), so a check that runs past the end fails on the other clip.
- **Check the twin by numbers**: the Godot figure can run with no clothes from a scratch folder (skeleton/kit json, the
  data json, `anims.glb` and the props decoded from the published `.txt` pieces) and print the same measures as a page
  probe (grips and head relative to the hips, the pass weights) at the same clip times; they agreed to the millimetre.
- **Shots are minutes, not seconds, under SwiftShader**: headless Chromium renders on the GPU with `--use-angle=d3d11
  --ignore-gpu-blocklist --enable-gpu` (`tools/lab_shots.py --gpu`).

- **A prop that stands on the ground (a cart) cannot ride the hand as baked**: the same clip puts the hand 0.8 m up on a
  short body and 1.2 on a tall one and bobs it with each step, and a few degrees of wrist tip wheels a metre away
  through the floor. Turn the wrist so the prop stands as modelled in the figure's frame and solve the arm to a fixed
  grip height, before the two-hand grip (which reads the bar from the hand's holder, so turn the wrist, not the mesh).
  Where the clip stands up out of reach, bend the back in the bake.
- **`Box3.setFromObject` over-reads a rotated prop** (r128 transforms the geometry's box, not the vertices): a level cart
  read 7 cm under the floor. Measure vertices, or the grip's height.
- **Rebuilding the props moves every old prop's bytes** (4 bytes of JSON and 1e-18 of float noise across machines):
  keep the old GLBs and add only the new ones, or every prop needs republishing.
- **A bail that turns freely about the grip comes out through the fingers** (Water plants): a hanging prop's bail lies
  along the grip's handle axis in the fist, so it may only swing about that axis. Turn the forearm about its own length
  until the bail lies level, bend the wrist (capped) for what the forearm cannot (the handle partly along it), then
  swing the load about the bail.
- **Two solutions chosen afresh each frame flip the hand** (Water plants, the round after): two forearm turns lay the
  bail level; "the smaller" swapped as the clip turned the forearm, as a mid-frame push turned the arm between two calls,
  and, where none levels it, as the half-turn answer wrapped past 180 degrees and the cap sent it from +1.6 to -1.6.
  Track the frame's whole turn against the last frame's, unwrap each candidate round that reference before comparing or
  clamping, cap how fast the whole turn changes by the clip's dt, and keep a mid-frame push from the frame before (eased
  back). Measure the hand's world turn per frame over the whole clip on all six; the first frames and the loop's seam
  are where it shows.
- **A bucket in the thigh** (the short bodies): keep its body (rings about the hang axis) out of the legs' capsules widened
  for trousers by turning the arm at the shoulder. Push along the depth-weighted sum of every point inside, off its leg
  (the deepest point alone, between the legs of a stride, sent it from one leg to the other), never in toward the other
  leg, and never back the way the round before went (a leg through the middle of the pail flipped it front to back).
  The twin's test figure (another build) found the oscillation the page's six did not: run the twin's checks too.
- **A two-handed hold's support arm across the face** (Chop: the torso turned so the left shoulder sits under the chin,
  both hands up behind the head): the arm's line from the shoulder to the handle passes the jaw, so no swing of the elbow
  about that line clears it, and moving the hands away from the face overstretches the arm (it falls short and the
  hold eases back to the clip). Bring both hands down (it shortens the reach), capped by what the arm reaches, then
  swing the elbow away from what is left. Measure the right obstacle: the chin sits 13 cm in front of the head joint and 3
  cm below it; the skull ball does not reach it (a `jaw` face point does).
- **Both hands jumped 28 cm up and back as a looping chop started over** (Godot, 2026-12-27): the hold above is worked out
  afresh in every step from how deep the arm still is, so it let go of them in the one step the arm came clear. Cap how
  fast it lets go, and do it *after* that fresh answer (`_two_hands`, `LET_UP`). Begun from the last step's answer
  instead, a solve of a few rounds a step goes on from there: the way down ran ahead of the clip (22 cm in a step of
  1/144 s) and both hands moved in a pause. Look at a loop from one round into the next, at 30 to 144 steps a second, with
  a pause after each step, and beside the same clip without the pass: in the crowd's light step the hands flew forward
  with the stroke as they jumped, and there-and-back showed 3 cm of the 21.
- **A clip that holds the other hand up hikes its shoulder** (Eat: the right hand reaches to the face; bring it down to
  the bowl and the collarbone stays up by the ear): bring the collarbone down to its rest elevation (plus a few degrees)
  before solving the arm to its new place.
- **The owner's left and right may be the screen's**: "R bicep into the throat" in Chop was the figure's left arm
  (measure which limb is there before fixing the named one).
- **Headgear gets the shoulders' weights.** MakeHuman weights a garment from the nearest skin, so a broad brim, a wing
  or an ear flap reaching down beside the neck bends with the arms (a third of one headdress's weight was on them).
  Weight everything of a head item above the neck to the Head joint; leave a hood's cowl below it alone.

## 9. Body mods, giants and extra arms

- Extra arms as joints every skeleton carries, invisible and unweighted until a mod or a four-armed torso uses them.
  Better than swapping skeletons: clips, props and garments keep working.
- **Lower arms coming out at the waist** → root them on the lower ribs on any torso.
- **Rib gills sticking out as blades** → rays hit the A-posed arms; cast only against torso triangles.
- **Cyber arm gaps at the joints** → a dome at the joint sized to the farthest edge (1.03×), not a collar ring.
- **Lower sleeves on cybernetic arms** look wrong → leave them off; sleeve pieces keep only their own vertices.
- **Four-armed tops built before the lower ranges existed had no lower vertices** → regenerate after changing the rig.
- **Giant roots and ledges** → shrink-wrap to the body, hang at rest, blend by distance from the open edge.
- **An animal head's face parts showed on the woman** (dark slashes through the lizard's snout) → her brows and lashes
  are `eyebrow002`, `eyelashes02`, the man's `001`, `01`: hide both variants (or what the base GLB carries).
- **A blink target on one primitive broke the piece** → glTF wants every primitive of a mesh to carry the same targets:
  put the lids on a second mesh node of the same skin (`write_piece` prim `mesh: 1`, as `heads.py` does).
- **A lofted animal head looked like a helmet** → model it as signed distance fields (`heads.py`, `reptile.py`):
  temples, brows, jowls and nostrils blend in, and a grid bound that clips the field leaves a hole (check open edges).
- **A beast's jaw reached behind its skull** → the skull overhangs the jaw's hinge; behind the mouth's corner round
  the upper head down into the jowls, or its palate stands out as a ledge.
- **The jaw did not open in a still shot** → it moves after a clip (`afterClip`): play the idle to see `jawOpen`.
- **A pattern over a beast's head and body did not meet at the neck or at the UV seams** → evaluate one 3D field at
  rest positions for both: per vertex on the head, baked into the body's UV square texel by texel from each texel's
  rest position (dilated past the islands). Tint multiplying vertex colours can never make cream from green: carry
  the pattern's fields and blend the record's colours in the shader.
- **Godot's marbled frog jaw came out nearly black** → vertex colours reach a custom shader as if sRGB (compatibility
  renderer): decode them back when they carry data, not colour.
- **three r128 and data in COLOR_0 / TEXCOORD_1** → set `vertexColors` false and declare `attribute vec4 color;` and
  `attribute vec2 uv2;` yourself (r128 declares them only for vertex colours and light or AO maps).

- **A machine body (a robot) on the shared skeleton** → a mod that replaces the whole body (`tools/robot.py`, kit item
  `replaces_body`): `hide` every skin triangle, `hide_parts` every base material but the skin (read them from the base
  GLB: the eyes, brows, lashes and teeth are meshes of their own, not in `mods.Body.prims`), and `fits` refusing every
  slot while it is worn, in `10-rig.js` and `kchar.gd` both. The skeleton stays, so every clip, grip and the lower arms
  work, and a cybernetic pair can hang below it. A second skeleton or a body of its own would have cost all of that.
- **Rigid plates swelled with the weight slider** → a part whose `_VIDX` names a skin vertex takes that vertex's fat.
  Give each vertex a joint's delta instead (`Recipe.add(0, 1.0, joint, 0, p, p)`; the deltas are `kit.morph.morph_joints`
  per target, a `follow` joint copying its parent's): the bone's own joint, or the child joint for a segment's far half,
  so it stretches with the limb under height and proportions and never swells. Size the trunk and head from the skin's
  bands at build time instead, so the hands still land on the belly and face.
- **A tool that edits a 18 MB `kit.json` in place rewrote the whole file** → its writers differ (`make_mpfb.write_kit`:
  ASCII escapes, no closing newline; `tools/garments`: UTF-8 kept, a closing newline). Re-dump what you read both ways and
  write the way that gives back the same bytes.
- **The eyes' glow was gone in a baked crowd** → `KCharCrowd.bake` keeps texture times colour, not `emissive`: a page
  baking glowing parts draws their light itself.
- **A red ball under the robot's visor** → the figure's mouth (a ball behind the lips, the teeth and the tongue: `mouthBag`
  in `50-figure.js`, `_mouth_bag` in `kchar_figure.gd`) is built on the head bone whatever is worn and never asked
  `hide_parts`. A body that replaces the whole of the base hides that group too (`_noMouth`, `_no_mouth`).

## 10. Godot twin

- `Vector3` is float32: compare with 1e-6 tolerance.
- Animation track paths need the skeleton path plus the bone name.
- RELATIVE blend shapes are offsets: write deltas, not positions (the figure came out 10× too big).
- Building blend shapes in GDScript loops is too slow → precompute in Python (a binary per GLB).
- The headless dummy renderer has no blend shapes to read back → keep the base arrays yourself; use Xvfb when a test
  needs real rendering.
- Packed arrays are shared by reference: `duplicate(true)` before mutating (tangent arrays grew 200×).
- Type-inference parse errors make a script hang without quitting → explicit types.
- `get_shader_rid` is not exposed to scripts → write the garment shader as a resource.
- Tests that read the pose must step frames after changing a prop (arms settle over a few steps).
- **Port every runtime change to Godot the same day** and run its test; drift accumulates fast.
- **Compare the twins joint by joint**: a SceneTree script can `load_body` a figure from a data folder holding only
  the skeleton, kit and `pieces/<body>/anims.glb` (no meshes), set `_caps = KChar.colliders(...)`, step `_process`
  at 30 Hz, and write the joints relative to the hips; the page does the same with `f.update(1/30)` on a hidden
  figure. Within 0.2 mm on 28 clip/body cases is what a faithful port gives; anything larger is a real difference.
- **A fallback hides a lookup that finds nothing (2026-12-26)** → the crowd asked `activities.json` for its acts beside the
  `activities` key, not under it: 0 of 202 were found, and its built-in lists played instead, with no error. A table with a
  fallback needs a check that counts what it finds (`crowd_acts_test.gd`). And look at what a repaired lookup lets in: the
  IDLE row has fifteen stances where the crowd's list had four, and four of the new ones are a fighter's.
- **A variable name already used earlier in a GDScript function** (`tr`, `ru`) is a parse error that makes the whole
  class unresolvable ("Could not resolve class"), so every script using it fails: load the script alone to see why.
- **Never write to a clip that figures share** (2026-12-24). A crowd's figures of one body share an `AnimationLibrary`, and any
  write to an `Animation` in it, `loop_mode` set to what it already was included, has the `AnimationPlayer` of every one of them go
  through all its clips again on its next step: 48 ms for forty people with 525 clips, at each start of a clip. Compare first
  (`KCharFigure.play` does); `crowd_activity_test.gd` listens for the library's `animation_changed`.
- **A pull that moved items' `hide` leaves the skin's regions stale** (`refresh_base_cover.py --check`: STALE REGIONS; the wrist
  rule of 2026-12-25 moved 7,499 records): `merge_native_overlay.py --base-only` rebuilds the git-ignored bin from the kits
  as they are, in a minute, and writes no JSON.
- **Skin through a loose top's sleeve near a thigh** → the push, not the hide: `kc_push` moves cloth and never skin, and a
  thigh's capsule took a robe's sleeve off the wrist on the lap. A sleeve's `CUSTOM1.y` is stored below 0 (cloth the arm's
  bones hold: `KCharFigure._build`), and such cloth takes only the arms' own capsules. Shoot the frame with the push off
  before blaming a hide.

## 11. Publishing the pages

- A page over 16 MB will not publish → load pieces beside the page as files.
- `.glb` is not a served type → base64 text (gzipped) with a `.txt` extension.
- A page's file limit (512) → pack thumbnails into one atlas per body.
- **Never delete a published file an older loader still reads.** Deleting the separate `.morph.txt` files broke the
  short and tall bodies for the user (no morph data). Republish in the new format first, then remove the old files.
- Publish in batches under about 55 MB; diff the build manifest against the last published commit to send only
  changed pieces.
- A page-only change republishes just the page.
- **A version holds at most 256 MiB** (the Cosmetic Lab hit it at about 245 MB, 2026-10-19). New clothes then go in a lab
  of their own: the built page with `KCHAR_DATA`'s kit cut to the new peoples' items and the hair and beards they draw,
  the bodies, clips and props copied on the server from the main lab (`files: {path: {artifact, path}}`), the new
  pieces sent. Plan the split by people or body before that.
- **A fresh machine has none of the pieces** (gitignored), so a few new garments go through the partial path:
  `make_garments.py --only`, `mpfb_build.py --only`, `make_mpfb.py --merge` (the kit's other entries stay; the Godot
  base cover regions are not remade). The published thumbnail atlases can be cut back into cells, the new ones drawn
  (`thumbs.mjs` draws only what is here) and the atlas repacked. A local test of the page needs `base`, `anims` and
  the hair it draws fetched from the published lab; the default figure's other pieces 404 and the page carries on, but
  `window._kchar.ready` then never settles, so wait on `window._kchar` and a fixed time instead.

## 12. Tooling and the shell

- `pkill -f <pattern>` matches its own shell and kills it (exit 144) → kill by pid.
- Background render jobs get killed at the time limit → run in the foreground with `timeout`.
- `/usr/bin/time` may be missing → don't wrap Blender in it.
- A `sed` edit on a long line broke the code → use a Python replace with an `assert old in s`.
- Index and audit scripts can rewrite unrelated files → revert what you didn't mean to change before committing.
- A JSON file reformatted by a load-and-dump → insert the entry textually instead.
- A screenshot helper clicking a button that doesn't exist fails silently → check selectors first.
- Tests that race a page re-dressing → wait for the loading overlay to hide.
- **A pipeline reads each script when its step starts**, not when the run starts: an edit made mid-run may or may not
  be in it. Check the output for the change (the colliders in skeleton.json, a weight table) before judging shots.
- **Survey, don't spot-check.** One script that dresses every culture's outfits on the same body, holds the same clip
  moment after letting the cloth settle (~2 s), and shoots back and front into one grid found more than the reports
  did, and shows at a glance whether a shared fix helped everywhere.
- **The port lint warns on numeric defaults written with `||`** in `[G data]` fragments (`it.arms || 2`: a 0 passed
  becomes the default) → write `x == null ? N : x`; regenerate the golden and confirm it is unchanged.

## Survey 4 additions (2026-12-02), by area

From the fourth survey's character, animation, garment and rig answers: animation and combat (`claude/zealous-wiles-500c7d`),
garment fits, capes and kilts (`claude/charming-lumiere-119702`, merged into `claude/esper-godot`), sim and host on Esper and
Skywatch (`claude/esper-godot`), and the Guari fauna (`claude/guari-fauna-props-7c352c`). Each block goes at the end of the
section with the same number; section 13 is new. Entries already in this file are not repeated. Open bugs are in
`docs/archive/BUGS-2026-12-02.md` (H1-H8, G9-G21, K1-K2).

### 1. Rig, skeleton and retarget

- **Every retargeted CMU take snaps through a T-pose at its start** → the first ~0.1 s of each CMU BVH is the calibration
  pose: trim from 0.1 s (`clip-packs/cmu-*.json`, `trim: [0.1, 9999]`).
- **KayKit clips stand the body on tiptoe** → its toe bones do not match MakeHuman's foot length: leave the toes out of the
  KayKit `NAME_MAP` (`make_pieces.py`).
- **A KayKit dodge travels too far, a lying body floats** → its root motion comes out at the wrong scale: scale only the
  vertical by the leg-length ratio (`retarget(..., by_legs)`, k = [k, legratio, k]).
- **KayKit's melee, ranged and idle clips read as cartoon poses** on a realistic body (wide stances, oversized swings) → keep
  only its deaths, dodges and get-up, and drop the rest with their combat links.

### 3. Clothing fit and clipping

- **Native kilts lumpy at rest and bloomers in a stride** (`plate_forge.forged_pteruges_skirt` with tassets) → the compiler
  wraps the tube over the hidden thigh plates (a 4-5 cm bulge, then tucked in) and skins it 1/3 to each thigh. Tuning a cloth
  sim cannot fix a bad rest shape: print radius by row and angle first (bulge = rho - min below). Fix the rest shape at load,
  not in the builder (pieces are git-ignored): `KCharSkirt.variant` rebuilds the mesh once per built piece (pulls bulges in to
  the line below, drops hidden rigid parts, still/sim weight sets, grid coords in CUSTOM2). The hidden tassets are dropped, not
  re-hung (bug H3).
- **Head pieces flagged `covers_face` hang over the eyes** (the Dasri drover's keffiyeh, both sexes) → `KCharFigure._cut_eye_window()`
  drops only index-buffer triangles in a window before the eyes (from the skeleton's `faces.eyes`, +Z forward); vertices, blend
  shapes and skin stay, so the piece still morphs; cached per piece.
- **Swapping `MeshInstance3D.mesh` loses the look** → it zeroes blend-shape weights and drops surface override materials: save
  and restore both (`KCharSkirt.swap`).

### 4. Materials, alpha and textures

- **A coat tinted by setting `colour` comes out dark** (KratorKmat on a fauna pack) → the coat's pattern lives in vertex colours
  and `colour` carries a gain: multiply the existing `colour` by the tint (`fauna_autorig.gd`, the vicuna's tint block).
- **A fresh worktree's fauna pack loads with flat coats, silently** → `kits/fauna/tex/pack.json` names library sets
  (`fur.sloth`, `feather.plumage`, ...) under `core/materials/library`, LFS pointers until pulled; the only sign is png/jpg decode
  errors in stderr. Pull exactly the `lib` names the GLB's `.json` lists, not only `tex/`.

### 5. Cloth chains

- **A UV-grid test takes rigid back gear for capes** (23 of 67 "cape sheets" were packs, racks, strongboxes and a shield) → a
  cape is one connected part; gear is two or more parts on one bone. Check connectivity (welded vertices, union-find on
  triangles). In the same sweep trouser legs pass as skirts (closed grid tubes too): keep only rings centred on the body (|x| < 4 cm).
- **Two ring-cloth freedoms read worse** → a column length kept only as a maximum (cloth gathers on a raised thigh, the hem rides
  up) and a ring allowed to open 45 % (the columns part round the thigh, which shows between them). Keep the exact column length,
  applied last, and open at most ~8 %.
- **A skirt ring that holds through turns and knee lifts** → a particle is never behind a leg along its own way out (taken square
  to the limb; the limb's top when it points along it): `kchar_skirt.gd` `step()`.
- **The full chain step costs ~10 ms per robe per frame in GDScript** (`_cloth_step`, even with cloth off: rigid hang, collide,
  layer; `_layered` 4 ms, `_collide` 2 ms) → never call it for crowd figures. Crowd tiers: capes lean in the shader from the
  figure's own air (`KCharCape.sway`: one transform, two uniforms); chains are hung in closed form on the pose the clip has just
  left, from the hips, or along the lap of one who sits or kneels (`KCharFigure._crowd_cloth`, `_chains_hang`, `_chains_lap`;
  `godot/tests/character/CAPES.md`): 0.03-0.04 ms a step at the near pose, past it 0.01 standing and 0.03 walking.
- **A crowd figure's coat hangs swept back with the legs bare in front, its trousers pinch to spikes at the shins** → a chain
  left on the spine rides the clip's lean (about 17 degrees), and the push shader's leg capsules stay where the last full step
  left them. A tier that moves the legs hangs the chains from the hips and sets the capsules too (`_caps_set`).
  Hold every distance tier to the full step's rest in centimetres: each looks right by itself.
- **Measure cloth cover as it is drawn** → the push shader moves the cloth after the skinning, so a ray test on the posed
  vertices alone reads losses that are not there (a walker's kilt: 83 % posed, 96 % drawn). Put `kc_push` in the probe, or read
  a frame.
- **A short jacket's hem stood over its belt, inside out, while somebody squatted** → cloth laid along a raised thigh was laid as far along
  as it hangs under the hip joint, which for a hem 10 cm under it is up the other way. It lies as far along as it is long
  (`LEG_SHORT` in `_rigid`). Try the deepest squat and a hand on the knee on every new top, near by: a stand and a walk show neither.
- **Leg-clearing measured against the skeleton's global REST throws robes off standing figures** → REST has the legs apart, so a
  standing figure's knees read as inside the robe. Gate leg-clearing by how far the thigh or shin is raised from hanging.
- **Simulate a garment without touching its skin or material** → CPU particles write two small RGBF textures (displacement,
  normal delta) read in the push shader's `vertex()` (`kchar_push_body.gdshaderinc`; `kcape_wh.z` mode 1 = UV grid, 2 = grid in
  CUSTOM2, 3 = shader-only lean): `kchar_cape.gd`, `kchar_skirt.gd`.
- **Far crowd figures change only every few frames** (`far_acc`) → a headless test needs 30+ frames at distance to see a change.

### 6. Animation clips and per-frame passes

- **A fall that stands the body back up and drops it again** → the clip loops, or the figure went back to its loop at the
  end: give a pack's fall `"loop": false` in its record, and call `stay_in_clip()` once it plays (never set the shared clip's
  `loop_mode` by hand: section 6 above). A crowd figure (`KFightBody`) that lacks a clip quietly plays idle instead: play the fall
  on the figure itself.
- **A body already down re-staggered** → two exchanges on one defender in the same tick; the director skips an exchange marked
  `done` (`kcombat_director.gd` `_step_exchange`): check `done` before every exchange step.
- **Somebody went down three times too fast** → Godot shortens a cross-fade that interrupts another (it takes what was left of the first),
  so a fade is as long as asked only from a clip that is fully in. Give `KCharFigure.play` the share of it he has (`play(clip, over,
  share)`) where the length matters: a squat, sitting down. (2026-12-27)
- **People lay down, knelt or sat on the air once they had paid** → a `loop: false` clip goes back to `looping`, the last loop of that
  *figure*, and a pool's figure last drew somebody else (a sleeper, a weaver). A town asks for one `give` for the whole of an errand, so he
  stays in what follows it: one in five of all who did a thing once at Skywatch. `KratorSimCrowd.change_clip` goes back only to standing
  about or a talk (`GOES_ON_WITH`), sits after `ual_sit_down`, and stands after anything else. A host that wants another end sets
  `looping` itself, each frame (`seat_person`). Look at a town after the gesture is over, not while it plays. (2026-12-28)
- **A clip made from a walk is taken for a walk** → it inherited the source's `derive`, and whoever stood in it (`stand_walk_pack`) counted
  as on his way: he stopped and set off without a step. A standing form has no `derive`; test `KCharStride.goes()` of each made clip.
- **Two parts that both move a figure must hand it over at rest** → a seat put people into it from the frame in which the town's place for
  them had arrived, while the turning (`kchar_turn.gd`) still had the drawn figure a metre or two behind: the hips leapt by up to 3.4 m.
  Whoever takes a figure over asks where it is drawn (`actor.position`, `e.has("turn")`), not where the town has it, has it come to
  stand first, and in the clip whose feet are where the next one begins (0.2 cm apart from `ual_talk` to `ual_sit_down`, 20 to 34 from
  the idles). Each side's own tests passed; only the merge showed it: `sits_down_test.gd` sends one to a seat from ten sides.
- **A town whose clock is held** → a turn that is kept alive a frame longer than the town moves him puts him back into walking, for ever.
  End it at once for whoever is not moving, and test with the clock stopped.
- **Fast CMU strikes changed the balance** (raiders won every yard fight) → raise each new strike's skill minimum in
  `combat-links.json`, and heal the fighters between test sections, or one section's wounds fail the next.
- **`randf()` in combat code breaks repeatable tests** → pick from the hit's own numbers (`explode`'s limb choice).
- **A blast's shove lost its facing** → `explode` moves `actor_3d.position`, but `KFightBody` re-applies its own `yaw` every step:
  the shove sets `yaw` too when the body has one.
- **Single moves from a continuous take** → `mocap_cuts.py` `cut_moves` cuts at each hand's extension peaks, and each cut settles
  into the combat guard (`SETTLE_INTO`, `GAP` in `make_pieces.py`); the mocap clean runs ORIGIN, FLOOR, PLANT, HOME, EASE, GROUND,
  SETTLE, where SETTLE blends the last frames into the guard while the hips keep the clip's facing.
- **One status table** → `KCombatStatus` (`kcombat_status.gd`) holds every effect in one DEFS table (cap, decay, dmg, slow, time,
  immune, no_act, rooted, full, lines): a new effect is one row. `KCombatBrain.tick` multiplies dt by `status.time_scale()`, so
  stasis and time fields slow one fighter without touching `Engine.time_scale`.

### 8. Props and hands

- **Wrists 140 mm off a carried crate** (an IK hold beyond arm reach while a carry clip leans back) → turn the lowest spine joint
  toward the hold first (`KCharFigure._hands_lean()`): 5 mm.
- **Cargo placed by a hand-set `cargo_pos`** → read a vehicle's bed from its mesh: the level-face area per 3 cm height bin, below
  the cover top (`sw_sim_layer.gd` `_cargo_seat()`).
- **A load on somebody of a crowd** (a porter's crate, `kchar_load.gd`) → hang it on the node the town moves, not on a hand's bone: the
  bone brings its scale and its roll, and past 36 m he has no skeleton of his own (`far_share_dist`). Put it by the joints of the
  skeleton he is drawn on, each time that one is stepped (0.003 ms); the clip has the arms where a load is held (`walk_armful`), and the
  load goes to the hands, not they to it. Change load and clip in the same look, and test the three moments when they came apart: he
  takes it up as he turns round, his pool slot goes to somebody else, and he joins the far people's skeleton. (2026-12-27)
- **A prop that says what somebody does is a claim about the sim** → Skywatch's porters had a hammer in one hand for 50 kg of bronze and a
  sack for nothing at all. Draw the good and the kilograms that the sim has, or nothing (`crowd.loads_from`), and hold the two to each
  other in a test at every look: the right good, all its units, and free hands for who has none.
- **A sim that hands over a load in no time, and a figure that has to bend down for it** → let the figure be late and not the sim: it is
  kept where it stands (the entry's `kept`) while its place goes on, and goes after it by the way the town had it take (`KCharTurn`'s
  trail), not across the corners.

### 10. Godot twin

- **The character creator's sliders did nothing** → `KratorSimCrowd.create_cached_figure()` makes a `crowd_lite` figure: meshes
  without blend shapes, morphs ignored. Anything that must morph: `KCharFigure.new()` + `load_body(CHAR_DIR, body)`.
- **GUI clicks in a headless test miss** → headless windows are 64x64 and ignore `root.size`: set `root.content_scale_size =
  Vector2i(1600, 900)`, `content_scale_mode = CANVAS_ITEMS`, `content_scale_aspect = IGNORE`, then `root.push_input(ev, true)`
  (`tests/party_spawn_test.gd`, `esper_mouse_test.gd`).
- **A panel looked dead** → a full-rect `catcher` Control with MOUSE_FILTER_PASS on a higher CanvasLayer (`party_hud.gd`, layer 20)
  takes every click first: put clickable panels above the HUD's layer.
- **Mouse look dead over panels** (left drag, middle drag, wheel) → it sat in `_unhandled_input` only. Start the drag on press in
  `_unhandled_input`, follow motion and release in `_input`, capture the mouse while dragging (`esper.gd`).
- **"Could not parse global class KCharFigure" in every dependent** → a name clash in the class itself (a new `static
  _cap_depth` beside an existing one): `godot --check-only --script <file>` on that file gives the line.
- **A port checked against the page by a golden file** → `godot/tests/hazard/make_golden.js` evaluates the core JS under node and
  samples it; `khazard_test.gd` compares 1,192 samples; preload `tests/rand/krand.gd` for KRAND hashes. `krator/crime.gd` `hash01`
  matches `77-sim-6-crime.js` value for value, so both sims roll the same.
- **Particles in the combat effects** → a BLEND_MIX particle coloured by vertex colour (`color_ramp`) drew as one opaque black disc
  on Forward+ (RTX): put a mixed particle's colour on the material (additive ones were fine); `amount_ratio` exists only on
  GPUParticles3D (on CPUParticles3D a runtime script error the import does not catch); a bare QuadMesh particle is a square (a
  radial GradientTexture2D, `KCombatFx._soft_dot`).

### 12. Tooling and the shell

- **Contact sheets fooled the comparison both ways** → different frame picks, crops or look heights: fix `PICK`, `CROP` and `LOOK`,
  and run `--fixed-fps 60` for frame-identical before/after (`tests/character/cape_shots.gd` knobs: `CAPE_ARMOUR`, `CAPE_FULL`,
  `CAPE_HERO`, `CAPE_LOOK`, `CHAIN_OFF`, `SKIRT_OFF`).
- **An idle Godot shot held the rtx lane for 10 minutes after its script broke** → list Godot PIDs before waiting on a lane.
- **A Python write to a `.gd` failed with Errno 22 and did not happen** while the file was held → use the Edit tool and re-grep.
- **Prove a new test bites** → copy the file, `git show HEAD:<file> > <file>`, run the test (it must fail), restore.
- **Classify thousands of pieces at once** → a Python GLB sweep (accessors, welded union-find, UV grid per part, weight by bone
  name) sorts ~3,000 pieces in minutes into what hangs, tubes and panels, and what a sim takes.
- **A bad visual found by elimination** → disable one effect part per GPU shot; four shots found the smoke where theorising failed
  (`party_yard --demo=blast|hazards --blast-t=<s>` gives repeatable stills).

### 13. Fauna rigs (new area)

- **Rig a static pack prototype at run time** → `godot/krator/fauna_autorig.gd`: `rig(proto, spec)` gives a skinned ArrayMesh, a
  Skin and an AnimationLibrary; one template per kind is `duplicate()`d per animal; no Meshy or Blender. Weights: inverse 4th power
  of the distance to each bone's segment, best 3 kept, with per-bone gates (`box` AABB, `surf` surface list) so a leg weighs only
  its own side below the trunk. All bone rests are unrotated, so clips are plain eulers, and every clip keys every bone so
  cross-fades never strand one.
- **A grazing neck solved by bisection lands on the fold** → the muzzle's height is not monotonic in the bow (past straight down
  the neck folds under): scan in small steps and keep the least bow that reaches (`_bow_to`). Hold the head's pitch in world space
  (local = world - bow); a nose-down turn added on top flips the head backwards. Put the neck's pivot low in the chest, or a
  long-necked mesh never reaches the sward.
- **Added muscle stood proud as a ridge** → the rig's neck line ran low and forward in the llama's neck (0.28 m behind it,
  0.10-0.19 m in front): size added geometry from measured cross-sections and centre it on the true middle (`gu_fauna_rigs.gd`
  `neck_r` = [half-width, back, front]). Masses are lofts of ellipses weighted from trunk to limb bone, coloured from the nearest
  original vertex (`_add_masses`); they fix legs that look like tubes hanging from the belly.
- **A skinned filler over a mesh's lip flaps** → weighted to the neck it lifts like a flap when the neck bows; weighted to the trunk
  it stands exposed once the neck moves. Fix the lip in the source mesh (the fauna kit's neck tube: bug K1).
- **Feet that skate** → `walk_speed = 4 L sin(swing) / cycle`. Camelids pace (a side's legs together), cats walk four-beat,
  rodents bound.
- **Joint positions guessed** → measure anatomy off the GLB in Python first: z-slices of y range and half-width; leg clusters by
  the signs of x and z under 25 % of the height.
- **Rig iteration** → a scratch `SceneTree` stage (each species side-on, close-ups per clip, PIL-tiled sheets) on the RTX lane;
  about eight iterations to get masses right; judge in close-ups, not the scene views.
- **A harnessed draft beast wears every pack at once** → the fauna models carry all their `Slot_Tack_*` meshes visible (the donkey
  three pannier sets, the yak a book pack): hide them on a harnessed beast. Only Skywatch does (bug G19).

### Survey 4, part 2 (2026-12-02): from the Flashing Eye's monks session (mined from its transcript)

Mined, not the session's own words: `claude/flashing-eye-people` (6437a9d73, unpushed), which put the Flashing Eye's 320 people on
its page from core/charactermodels crowd bakes. Each entry goes at the end of the section with the same number. Open bugs: the
addendum to `docs/archive/BUGS-2026-12-02.md` (H9, H10).

#### 3. Clothing fit and clipping

- **A short skirt flared out in a baked cross-legged sit** (the novice's own skirt), seen in the GPU verify's people shot and not
  in the browser look before it → the garment is not fixed; novices wear the monk robe dyed ochre. Check every outfit in every
  pose the crowd bakes (standing, walking, sitting) before giving it to a crowd role.
- **Women in Xanadu dress went bareheaded** → no built piece for the women's town cap. Check that every role's look has all its
  pieces built before the bake.

#### 6. Animation clips and per-frame passes

- **Where a crowd stands at a given time is data, not drawing** → `src/41-fe-people.js` (`FE_PEOPLE`, plain data, node-tested,
  16 checks) says where everyone is at a clock time; the drawing fragment only places crowd figures each frame (twelve looks, each
  baked standing, walking and sitting), registers them in core/tags and adds the bench stairs to core/walk. The first data fragment
  was wrong in five places (kora joins, stair nodes, debates not in pairs, missing rim links, caches not keyed by env): check the
  route graph's joins and stair nodes against the layout's own records before writing the drawing side.
- **Footing judged from screenshots** → jump the page clock from the console to see time-bound scenes (the Station's-night
  procession), and run a numeric footing pass over everyone at several hours.

#### 11. Publishing the pages

- **Crowd looks cost page size** → the page had about 2.4 MB left before the people and built at 14.3 MB of the 16 MB cap. Survey
  how Longsong and the isle demo bring in core/charactermodels (piece sidecars, how many looks) before picking a crowd size;
  `core/charactermodels/tools/kchar_page.py` hands a page the character data and piece sidecars (42 piece files in `dist/kchar`,
  copied from Longsong's).

#### 12. Tooling and the shell

- **Crowd checks dry-run in the browser pane first** → rebuild, load the page from the preview server (an entry in
  `.claude/launch.json`), run the checks' JS with `javascript_tool`, then take a GPU lane: all four `people-*` checks passed dry and
  then on the RTX lane. Add verify views for the shots the look question needs.

### Sweep 2026-12-03 additions, by area

From the coordinator's knowledge sweep (`docs/archive/SWEEP-2026-12-03.md`): Integration 2, sim + host (`claude/esper-godot`) and the
Animation posture session (`claude/posture-clips`, `claude/limb-fixes-2`, `claude/hand-props-2`). Entries already above are not
repeated. Each block goes at the end of the section with the same number.

#### 3. Clothing fit and clipping

- **The Cosmetic Lab's skirt check fails after merges** → a skirt put on during the blend out of the bow clip sits 2.3 cm inside a
  thigh for one frame; the check skips that frame. If it fails again, look at the first blend frame before changing cloth code.
- **People ids are garment tags**: `data/peoples.json` gained True Heirs, Talovolci, Tungangs, Scyvoi, Zeijani and Andaru
  (origin/main's Eternian and Yeti entries won the merge); `eastern_nomads` and `abyssal` keep their ids because garments are tagged
  with them, and are shown as Dasri and Tabisti. Rename a people's label, never its id.

#### 5. Cloth chains

- **High kicks showed a flat "sheet" of robe** (FIXED ~42c61b183) → not the chains: the skirt's "tent between the legs" shader
  pushed all cloth below the hips to the forward leg's reach. A leg at hip height or above no longer counts. Measure before tuning
  the sim. Garment insides were also lit like outsides (now shaded). The spinning kick from the front is still imperfect.

#### 6. Animation clips and per-frame passes

- **Idle 14 swung the right arm through the head**, worse with a posture that lifts the head (FIXED: the upper arm is kept out of
  the skull) → judge head clearance with the posture on. Idle 12's elbows locked at the limit; now a relaxed bend (the elbow
  rule above).

#### 7. Posture

- **Two layers, one copy**: "Every clip" edits the body's values; "This clip" stores only the difference, blended on clip
  transitions. Copy JSON emits `bodies` and `clips` together. The same posture code runs in the page and the Godot twin; every
  control starts at 0.
- **What each control moves**: pelvis tilt turns the pelvis alone; lean (-45 to +30) pivots everything above the hips, legs
  planted; a spine shift moves one joint, in cm of the body's size. Verify by measuring the joint (4.0 cm asked, 4.0 cm moved,
  back exactly at 0).

#### 8. Props and hands

- **A full prop rebuild shifts every prop's bytes** → the prop builder's by-name mode keeps existing props byte-identical. Prop
  textures embed at 192 px because the Animation Lab is near its size limit.

#### 10. Godot twin

- Open: `kchar_skirt.gd:708` `Condition "!is_inside_tree()"` when the player avatar spawns in Skywatch headless.

#### 11. Publishing the pages

- **Published pieces near the cap** (263.6 of ~268 MB) → split into the Animation Lab and the Combat Lab: `clips.json` defines
  both, a script cuts each lab's anims from the full file (6-7 MB against 11 MB per body), and the full file stays what games and
  Godot load. Published labs get a lighter verify; the full verify runs on the local full page.
- **The newest pieces live on no local checkout** (godot-unity's Grin/talk morphs, Gemini's `anims.glb`; pieces are git-ignored):
  rebuilding a lab elsewhere drops them. Keep godot-unity's built lab pages until a rebuild with the full pieces; main's
  `50-figure.js` and `92-animlab.js` changes are not in the labs yet.
- Open: the Cosmetic Lab is at its 11-03 version and needs ~1,150 newer garment pieces not on this machine; its check fails on
  missing Tzintzun props and a throwing Lizardman tail test, on the committed page too.

#### 12. Tooling and the shell

- **Link the pieces before the Godot tests**: `godot/tools/link_pieces.py --from ../krator-garments --check` (570 replaced; 10
  "Permission denied" while in use; 4 islanders pieces missing everywhere, e.g. `mpfb_male/bwz_m_trousers.glb`).
- **Don't regenerate a shared clip file while a sibling session is rebuilding it**: remove a clip through the clip data list
  instead.

## Made clips for the Xanadu build (2026-12-05), by area

- **Animation clips: start a standing made clip from `idle_4`, not `idle`.** `idle` stands mid-stride with the feet 0.3 m
  apart fore and aft, so a leg solve to "both feet where they stand" twists the hips and one knee folds. `idle_4` is the
  square stance (feet level, toes forward). Seated clips start from `sit` or `ual_sit`, walking ones from `walk`.
- **Animation clips: a few made clips without the full rebuild.** `make_mpfb.py anims` needs every source library (donors,
  the Meshy and UAL packs). Godot's `anims.glb` also holds clips that `godot/tools/build_*_character_clips.py` wrote
  straight into it, and a rebuild from `clips.json` alone drops them. `core/charactermodels/tools/append_clips.py <keys>`
  builds only the derive-`trade` clips named, copies every other clip byte for byte, writes through a `.tmp` and
  `os.replace` (never through a hard link), and updates the bodies' `skeleton.json`. Then run
  `godot/tools/sync_core.py --take core skeleton` and `--check`. The pieces are git-ignored, so the clips do not travel
  with a merge: give every made clip one rebuild command from committed sources. For the Xanadu clips that is
  `python3 godot/tools/link_pieces.py --from ../krator-stage8` (pieces for a fresh checkout), then
  `python3 core/charactermodels/tools/append_clips.py --kinds xanadu` (every clips.json entry whose derive kind is in
  `xanadu_clips.XANADU_KINDS`). Proven in a fresh sparse worktree (2026-12-05): 349 to 359 clips, byte-identical to
  the author's, `git status` clean, and the linked source's `anims.glb` left as it was (the write goes through `.tmp`).
- **Animation clips: a lean-back clip (net hauling) fell 20 cm short of the gunwale.** `idle_4` already leans back.
  Measure the catch point against the hands of the shortest body (scale the reach by `arm_len / 0.537`), drop the hips
  and solve the legs to the planted ankles, rather than adding more spine lean.
- **Animation clips: a made clip that hangs head down (2026-12-25).** `_Rig.turn` took the parent of the root, -1, as an
  index: it read the last joint, a thumb of the spare arms, and threw the body over in the three clips that turn the
  `Hips` (the date palm's climber, the banqueter, the trench swimmer). Fixed in `make_pieces.py`; any code that goes
  through `c.parents[j]` must treat the root apart. Turn the hips **before** the legs are solved to planted feet: a turn
  after the solve swings the feet along. Checks: `tools/tests/test_clip_root_turn.py` (the rig, no pieces needed) and
  `godot/tests/character/clip_upright_test.gd` (the drawn figure). The second fails on a checkout whose `anims.glb` is
  older than the fix and names the `append_clips.py` command, which now also takes a clip of a
  `godot/tools/build_*_character_clips.py` builder by its key.
- **Animation clips: a record in `clips.json` without its builder (2026-12-26).** Fourteen clips of the Ring Sea and
  Throne peoples came in with their records and no script, so they were only in the `anims.glb` of the machine that
  baked them. Commit the `*_clips.py` (or `godot/tools/build_*_character_clips.py`) with the records:
  `tools/tests/test_made_clips.py` fails on a made clip without a builder and on a held prop that no data file has. The
  fourteen were written again in `core/charactermodels/tools/ringsea_throne_clips.py` (`append_clips.py --kinds
  ringsea_throne`; that replaces them in `anims.glb`, so first copy one that still holds the old ones).
- **Animation clips: pose a standing figure for how the game draws it.** After the clip, `data/posture.json` bends the
  chest 22 to 24 degrees forward and drops the shoulders by 30: both hands move 6 to 10 cm, and 3 to 7 cm apart from
  each other, so a left hand put on the right one's shaft in the clip misses it on the figure. `_Stand` in
  `ringsea_throne_clips.py` allows for it: `stand` (upright, feet level), `beside` (the left hand on what the right one
  holds), `face`, `on_knee`, `over_floor`. Start a new standing clip from it.
- **Animation clips: leave room for what the game does to a held prop.** `_blade_clear` turns the wrist until a gun's
  `stock` is clear of both upper arms (about 10 cm from the arm's line): a gun clamped under the arm had its barrel
  thrown up by 19 to 30 degrees, and one held low at the hip with the elbow back by 2. `_off_hand` pushes an empty hand
  12 cm off a prop's `blade` span: a second hand on the shaft needs the prop's `support` and the clip's `two_hands`, or
  a place outside the span. `_hang` and `_stand_up` turn the hand to keep a hanging or upright prop level.
- **Animation clips: a sip needs a `face` record in `clips.json`** (hand, `"at": "sip"`, the cup's rim as `point`, `when`).
  Without one the generator's own reach left the banqueter's cup 9 to 17 cm short of the lips, and the drink never goes down.
- **Animation clips: there is no `mp._Rz`.** Define a local `_Rz`. On the canonical rig `_Rz(sd * a)` (with
  `sd = mp._side(c) = -1`) tilts the top toward the figure's left; check the sign on a stick sheet before a GPU shot.
- **Props: an activity's prop is the whole activity's, not one clip's.** Giving GUARD a spear put a spear in every guard's
  folded arms. Give a people its own clip and prop under `by_people` (GUARD xanadu: `guard_spear_rest` with
  `msh_xanadu_spear`), or make a new activity (SENTRY).
- **Props: a standing hand cannot ground a long spear's butt.** `msh_xanadu_spear` runs from y -0.68 to 1.27 from its
  grip, and the hand hangs about 0.75 m above the floor. A resting spear is held at the waist with its butt in the air,
  or it takes a second grip place.
- **Tooling: check a made clip with CPU skinning before the GPU shot.** A numpy skin of `base.glb` with the clip's
  quaternions, drawn from the side and at 3/4, finds a hand by the chin or a wrong-side lean in seconds. Then run one
  windowed Godot sheet of the cast (`godot/tests/character/clip_cast_shots.gd`: `CAST_PICK=0,2,3,5` gives the short
  and tall ends of both bodies) under `harness.py lock`. Bearings 35 and 80 degrees. At 80 the figures stand behind
  one another and only the nearest reads.
- **Meshy: search the animation library before spending on it.** `GET /v1/animations/library` (free, about 800 actions)
  has no laugh, no standing applause and no raised-arms invocation. The nearest are 298 "Cheer with Both Hands Up"
  (already held as `cheer_hands_up`) and 299 "Stand Clap and Sit Down". Hand-keyed `applaud_stand`, `laugh_stand` and
  `invoke_arms_raised` (`tools/xanadu_clips.py`, `_palms`: a hand placed by its palm's facing and its fingers' way) did
  the job at no cost. List the already downloaded actions too (`donors/anims/*.json` `names`) before asking for credits.

## Sweep 2026-12-07 additions

- **Godot twin: a stale skin-cover bin fails `refresh_base_cover.py --check`.** The hero branch's check failed in a checkout
  whose git-ignored `pieces/<body>/base_godot_native.gshapes.bin` dated from 12-02. Copying the refreshed bins from the
  checkout that made them (back up the old ones first) made it pass; a full `merge_native_overlay.py` was not needed.
  Since 2026-12-24 a stale table no longer leaves skin drawn (the figure reads the items' own hides, below); stale regions can.
- **Godot twin (OPEN): the teeth are untextured.** `TeethUpper` and `TeethLower` carry a plain `StandardMaterial3D` with no
  albedo texture, so `ehighlands_world_test`'s "zero untextured opaque non-metal StandardMaterial3D surfaces" fails. It
  predates the megalith and hero merges. Any world test running that audit over scenes with the figure (party, creator, the
  other open worlds) and any GLB from `godot/data/characters/pieces` may fail the same way.

## Sweep 2026-12-08 additions

- **Lying-dead figures from a crowd** (Hub 02's dead worker robots, 73298b6c7): `KCharCrowd.bake` one frame per clip at the
  clip's end (`.999` of `dead`, `die`, `ual_death`, `knock_down`: `kits/ancients/targets/hub02/91x-hub02-dead.js:17`); the `dead`
  clip kneels at t = 0, so a corpse posed there is kneeling. Seat each baked set by its geometry's bbox min y, draw it
  instanced, and darken a burnt one with a Lambert multiplier. 267 robots bake in about 2.5 s; hold `window._hostPending`
  while the bakes run so the harness waits. Any other settlement posing corpses from `dead` may show the kneel.

## Godot 4.7 Skeleton Modifiers & Pre-Generation Multi-View Gates

- **`SkeletonModifier3D` poses exist only inside `skeleton_updated`:** In Godot 4.7, `SkeletonModifier3D` evaluates during `Skeleton3D`'s end-of-frame deferred update, after which the skeleton restores the animation's local poses. Reading `get_bone_pose_rotation` on the next frame returns the raw animation pose, not the modifier's result—connect to the `skeleton_updated` signal to inspect or chain modifier output (or step manually with `modifier_callback_mode_process = MANUAL` + `skeleton.advance(dt)`).
- **`SpringBoneSimulator3D` setup & unscaled giant-rig rule:** Every spring chain requires an explicit tip bone for its final segment; bind roots by index via `set_root_bone(i, bone_idx)` (`set_root_bone_name` fails to resolve); wait one deferred `_update_joints` tick before writing per-joint settings; toggle `set_active` only on state transitions (setting it resets the simulation); and keep `Skeleton3D.scale == Vector3.ONE`—spring positions simulate in global skeleton space while bone lengths stay in unscaled bone units, so scaling `Skeleton3D` (e.g. on giants) breaks spring physics.
- **Check limb count and grounded stance in reference views before spending 3D credits:** Image-to-3D generators (Meshy/Tripo) faithfully copy the reference views and ignore conflicting prompt text (`"exactly eight legs"` in text still produces a six-legged spider if two reference sheets show six legs, and pinned-specimen top/belly sheets yield models that cannot stand). Visually count legs and confirm a grounded standing posture across every reference image—using top-3/4 views for arthropods or image-to-image from an already-correct rig's renders—before paying for 3D generation.

## Sweep 2026-12-13 additions (clothing pipeline, Waves 1–6 outfit pass & PinNotes)

- **Sleeves showing hanging cuff tags, cloth flaps, or half-rendered shoulder pads** (Wave 1 Vizier sleeve flap; Wave 2 open sleeves / partial shoulder pads) → open-cuff grids left unclosed border strips or asymmetric deltoid normal orientation. Close/weld sleeve cuff loops, mirror shoulder-pad placement symmetrically across `±X` with outward-normal verification, and inspect every wave in `Walk`, `Run`, and `Idle` clips (not static rest pose alone).
- **Stand collar wider than the neck hole** (`fg_drover_m`) → collars built from fixed chest/neck radii float outside the garment neckline. Derive the collar's inner ring directly from the cut neck-hole boundary vertices (`+4–6 mm` ease) so it sits flush around the neck opening.
- **Belts floating off outfits, pouches off belts, and emblems buried under belts** → fixed-radius belts and floating pouch offsets detach on tapered torsos, and mid-torso emblems get covered by wide sashes. Conform belt rings to the fitted torso contour (`+3–5 mm`), embed pouches `-2 mm` into the outer belt face, and place chest emblems `>= 6 cm` above the belt's upper rim.
- **Lizardman skirmisher shoulder clipping & stray vertex spike** → humanoid deltoid tubes clip Lizardman dorsal crests and create stray elongated spikes at sharp sleeve-to-crest seams. Always verify Lizardman outfits directly on the Lizardman body mesh (`mod_head_lizard`), preserve dorsal `open_torso` clearance, and prune/weld degenerate spike triangles at build time.
- **Hip clipping on rigid forged armor (`voth_forged_damascus_panoply` m/f) & mottled metal textures** → rigid hip/tasset rings sized to neutral male stance clip male and female hips in stride, and low-frequency blotchy roughness reads as mottled rather than forged steel. Clear trochanter envelopes + stride flare on both male and female bodies, and generate directional folded-steel / brushed metallic maps via `tools/textures/mm_export.py` (`metal.damascus.forged`).
- **Floating shoulder pads (`kimr_carapace_shaman_coat_m`) & stray grey/blue decal patches** (`xanadu_parametric_court_kaftan_m`, `painted_geodesic_ceremonial_tunic_m`) → pauldrons positioned from raw shoulder joint coords float 1–2 cm above sloped shoulders, and unmasked decal UVs bleed stray grey squares or tinted spots. Ray-seat pauldrons directly onto the outer shoulder garment (`-3 mm` embed), hard-clamp decal masks inside panel bounds, and enforce 1K texel density on shoulder UVs to avoid fuzzy/pixelated shoulders.
- **PinNotes copy button silently failing in sandboxed HTML previews** (`tools/pin_notes.js`) → `navigator.clipboard.writeText()` is blocked in sandboxed `srcdoc`/`file://` iframes. Always include a `<textarea>` + `document.execCommand('copy')` fallback plus a selectable text box so notes can always be copied cleanly.
- **Asymmetric or partly transparent pauldrons & center-back kilt cracks across Waves 3–6** (`_wave_upgrade_kernel.py`) → Laplacian smoothing on `solidify_plate_grid` double-walled `4.4 mm` shells crushes outer/inner walls and shrinks 4-row lames vertically by ~35%, opening see-through horizontal slits; seating cop and lames independently pulls them apart; and Laplacian smoothing on unwelded UV-seam kilt cylinders (`col 0` vs `col C_k`) rips a vertical slot straight down the center back. Seat the entire `+X` pauldron assembly (cop + haute-piece + lames) with ONE shared thickness-preserving rigid radial shift (zero Laplacian smoothing), extend lower lames `+2.4 cm` upward (`-u_arm`) for airtight shingle overlap, and mirror across `X=0`; run kilt smoothing strictly on `1 mm` position-welded topology (`_welded_laplacian_smooth`) and lock `col 0 == col C_k` (`0.0000 mm` back-seam gap).
- **Right-sleeve bicep holes, armpit razor flaps & cuff notches** (`_wave_upgrade_kernel.py`) → MeshTailor PBD can stretch triangles (`11.5 cm` chords) across the `-X` bicep while `+X` is clean (`5.9 cm`), and hard-clamping armpit vertices (`rad_all < 0.28`) or smoothing unwelded sleeve UV seams tears 28 cm armpit flaps and cuff notches. Apply exact Sutherland-Hodgman `X=0` clip+mirror (`_symmetrize_mesh_from_pos_x`) so both sides inherit the clean `+X` topology (`0.0 mm` asym), restrict cuff clamping strictly to arm vertices (`t_all > 0.12`, smoothstep ramp) on welded topology, and extract collars from true welded neck-hole boundary loops (`_find_boundary_vertices(T_cloth, P=P_cloth)`).
- **Vertical zig-zag walk seams, Run thigh/knee clipping & sliding helmet/medallion** (`_showcase_rig.py`, `_wave_upgrade_kernel.py`) → `k=1` nearest-vertex transfer causes hard Voronoi `LeftUpLeg`/`RightUpLeg` seam jumps; checking `crosses_mid` at `|x| < 0.036` misclassifies split breeches as skirts via inner-thigh proximity (causing bare knees to poke through breeches in Run); starting skirt leg ramp above `hips_y` pulls the belly inward; and material-substring rules (e.g., `"obsidian"`) mis-pin helmets to `Spine`. Weld UV-seam vertices (`1 mm`), pin helmets/medallions/hardware by welded connected-component geometry (`Head`/`Spine2`/`Spine`), start skirt `tanh` blending at `hips_y + 0.02` (sharper `tanh(x / 0.030)` on front thighs + `11.5 mm` front-skirt ease), classify split breeches strictly at `y < crotch_y - 0.14` and `|x| < 0.014` (with `+14 mm` front-knee ease), and transfer sleeve weights strictly from arm body vertices (`k=3`).

## Outfit review 2026-12-14 (Godot Character Lab, claude/outfit-review-fixes-357bc7)

- **Every long robe and skirt "bounces" on the walk, and damping does nothing** (the owner, 2026-12-05 and 12-14, on more
  fits than he marked) → the cause was not the Verlet spring: damping 0.04 to 0.5, no collisions, and keeping none of the
  constraint correction as velocity each moved the hem's jerk under 20%. The chains' rest targets were bouncing:
  `_rigid`'s lay-on-leg (the 2026-11-30 "follow the top of the leg") had no thigh-angle threshold, so a walk's stride (37
  degrees from hanging on the man) laid every robe's front on the forward thigh and let it go twice a cycle, 5 cm of
  ride on the targets alone. Gate it above the walk (`KCharFigure.leg_lay_a0` 40, whole by 54; a kick or raised knee is
  past it). Measure before tuning: `godot/tests/character/cloth_bounce_probe.gd` (`--all-long` for the whole wardrobe)
  prints the hem's ride against the body in the hips' heading frame (`ybob`, `yjerk`) and the rest targets' ride
  (`restbob`) next to the cloth's; when `restbob` is the larger, the bounce is in the targets, not the sim.
- **A shield held in one hand clips the forearm on the walk** → `hold()` turns a one-hand shield by a fixed angle about the
  thumb; at 21 degrees the forearm stood 14 cm through a 0.8 m board on every walk frame. Sweep the turn against the
  forearm, the legs and the trunk with `godot/tests/character/shield_clear_probe.gd` (`--sweep`, `--all-shields`) rather
  than by shots: 50 / -10 degrees with the board 2 cm out along its face clears all three for a round board
  (`SHIELD_TURN`, `SHIELD_ROLL`, `SHIELD_OUT`); a tall board (0.5-0.62 m from grip to rim and up) rolls to -20 and
  stands 6 cm out, or its foot swings into the thigh (`SHIELD_*_TALL`). Over the man's 279 held shields the forearm's
  depth through the board fell from 14.5 to 1.3 cm. A shield whose board lies more than 7 cm behind its grip origin
  (27 of them, `back` in the probe's line) clips at any turn: that is the asset's grip, so fix the GLB's origin.
- **Meshy relic guns upside down or "absurdly large"** → check each imported gun's side silhouette on a grid before trusting
  `grip: "trigger"` (barrel +Z, sights +Y, the hand grip at the origin): `relic_ornate_assault_rifle` came rolled 180 and
  pitched 23.7 degrees, `relic_futuristic_carbine` was upright but 0.92 m long with its origin at the magazine well, and
  the on-disk `rep_steampunk_pistol.glb` was the old Meshy import while its record described the native Stahlborn build.
  Fix the GLB with a rigid transform (POSITION, NORMAL, TANGENT and the accessor min/max), move `support` and `stock` with
  it, and mark it (`asset.extras.krator_fix`) so the fix script is idempotent
  (`godot/tools/godot_native_garments/fix_review_1214_props.py`). A non-uniform squash of a gun never reads as a fix.
- **A book or a prism held flat at an awkward wrist angle** → a `flat` grip with `upright` and no `carry` twists the wrist
  to keep the prop level as the arm swings. Give it a `carry` point (where the wrist goes, from the Spine joint, x
  negative toward the holding side) so the arm brings it in front of the body.
- **A hood "does not quite connect"** → `hood()` cuts its face opening up from the rim, so any `open_front` runs the cut down
  the front of the neck to the collar and the neck shows between hood and coat. Add `hood_throat()` (the front arc from
  the rim to just under the chin, 4 mm inside the hood) and take the rim down onto the shoulders (`low` <= -0.48) where
  the robe's collar sits below the neck.
- **A legacy garment will not rebuild: "rigid part shears across morph targets by N mm"** (the Violet Storm coat, the
  Whistle Raider's wraps, the Longsong monk gloves, 2026-12-14) → Check #11 in `garments/core.py` asked every vertex of a
  rigid part to take identical morph deltas, but since 38298894d (2026-12-13) `compute_mhclo_morph_deltas` turns small
  rigid parts with a triad's rotation and leaves full wrap rings (fauld hoops) and over-wide parts with their own deltas
  so they swell with the body. The check now fits the best rotation and translation (Kabsch) per target and skips what
  that function skips. When a check and the code it guards disagree, fix the check to the code's rule, not the garment.
- **A shoulder capelet or mantle clips on the walk** (Fowler) → a `collar_disc` run out past the acromion stands flat off
  the shoulder and the deltoid comes through it as the arm swings. Clamp each row inside the acromion
  (`x_cap = 0.090 + (x_acr - 0.090) * u^0.75`), as `proud_collar_shawl` and the Iziz subjects' capelet do; the older
  copy in `fellgangs._proud_capelet` lacked it.
- **Back pieces drawn at a fixed offset from a joint** (the Archon's ribbons 8.5 cm behind Spine2, Monk 08's shawl 15 cm
  behind the spine) → they run inside a robe whose back stands 24-30 cm out and through its sleeves. Seat them from the
  torso item's own parts (the robe's points near each ribbon point, + 3.5 cm above the waist, + 7 cm below it for the
  skirt's swing); a rigid strip cannot hang through a cloth skirt at all, so end it at the belt.
- **A helm over a neck wrap leaves bare neck** (Whistle Raider) → the wrap's top was flat at TOP + 2.8 cm while the boiler
  dome ends 5.5 cm above TOP. Raise the wrap's top per angle, inside the dome at the sides and nape and under the chin
  at the front.
- **A collar's front tips through the beard** (Vizier) → a stand collar that rises toward its open front edges stands
  beside the jaw. Keep the height behind the head and taper the front edges (here 16 cm to about 5).
- **An inner cap standing through a hat's crown** (Lu-Tze) → `_order_skullcap` keeps its top at f >= 1.10 and its ease
  >= 17 mm whatever it is asked, so a hat over it closes above that (here f 1.13 at 26 mm), and the brim and band move
  out with it.
- **A Longsong native garment does not change after its builder is edited** (the monastic robes' collar fix of
  2026-12-14 reached no piece for a round) → `longsong_monastery_native._c` returns the entry cached in
  `%TEMP%/krator_lsg_entry_cache_v1/<gid>.json` whenever the piece exists, whatever the source says. Pass `--rebuild`
  (in `sys.argv`) after any edit, and check the `.glb`'s time before taking the after shot.
- **An under-robe shows through an open-front robe on the walk** (History Monk #08) → `sweeping_bell_gown`'s inner gown
  was a full ring 2-3 cm inside the outer robe; the walk swings the robe's chains apart at the back and the ring shows
  between them. An under-layer only needs to fill the opening: build it as the front panel the gap shows (the gap plus
  0.55 rad each side), doubled back as a thin shell.
- **Do not fix a collar's shoulder clip by pushing the collar out** (tried on the Longsong printer, 2026-12-14): more
  clearance at the shoulder ends of `proud_collar_shawl` lifted the scalloped rim into points, and smoothing the push
  turned the yoke into a shelf showing its inside. Reverted; the sleeve head's rise on the walk is the thing to fix.
- **A ring kilt "bulging at the belly" on the walk** (the Longsong abbot, 2026-12-14) → measure before tuning the sim:
  `tests/character/skirt_bulge_probe.gd` prints how far the front stands out per particle row and how far its columns
  bow past the line from waist to hem. The abbot's front stands ~12 cm out at the hem (the striding thigh pushing it,
  as cloth must) with a 1.7 cm bow; a thinner thigh at the hip and a five-times stronger pull to the hanging cone each
  left it as it was, so both were dropped. The look is the gold's highlight on a front a thigh holds out, not a fault
  in the ring sim. The RGB layer audit (Lab batch job `"debug_mode": 1`) tells another layer coming through (a
  different colour) from a piece cutting itself (one colour).
- **Pieces hard-linked from another checkout are written through** → a builder that writes in place (`write_bytes`)
  changes every checkout that shares the file: a worktree whose `pieces/` are hard links to krator-stage8 rewrites
  stage8's. Since 2026-12-27 `compile_godot_garment` gives each garment's `.glb` and `.gshapes.bin` a new file, so
  compiling one no longer touches another checkout's copy. Prop exports (`export_native_prop_glb`) and the Longsong
  builder's own passes still write in place: break the links on every file they will write (copy to a temp name,
  `os.replace` over the original) before running them; a fix script writes through a temp file and `os.replace` for the
  same reason. The Longsong builder also keeps a machine-wide entry cache
  (`%TEMP%/krator_lsg_entry_cache_v1/<gid>.json`): a changed piece rebuilds only with `--rebuild` or its cache file
  deleted.

## Sweep 2026-12-16 additions (bandit outfits W0-W3f and bandit props, `claude/merge-1205`)

- **Godot-native compiler: a part named `..._spectacle_...` fails "worn spectacles float 19.4 mm"** → the compiler infers
  part roles from substrings of the part name, and a "spectacle" part must sit within 18 mm of the nose. An Oar-Thane
  helm's aventail named `..._spectacle_helm_aventail` tripped it until renamed `eyering_helm`. Check a new part name
  against the compiler's role substrings before moving geometry. (sweep 2026-12-16, bandit-outfits)
- **Godot-native compiler: a `no_conform` part fails "component floats 18.0 mm"** → `no_conform` parts must still sit
  within 18 mm of the garment or body. Feather roots that started 8% along their length, and putou wings rooted 5 cm out,
  both failed. Root ornaments on the host surface. (sweep 2026-12-16, bandit-outfits)
- **Godot-native compiler: a piece gets no blend shapes** (a hood that never follows height, build or age) →
  `compact_and_slim_v2_glb` dropped zero-area triangles after the `.gshapes.bin` was written but kept their vertices;
  Godot's glTF reader dropped the orphan vertices, the vertex count no longer matched the shapes file, and
  `KCharFigure._build` gave the piece no shapes. Fixed by `_drop_degenerate_tris_and_orphan_verts` in `compiler.py`, run
  before the shapes are written (ec3ce2c38). Open: 12 pieces of other cultures keep the fault until their builders rerun
  (`yok_kira/kiri_{m,f}_veil`, `kor_{m,f}_hoar_hood`, `kor_{m,f}_pc_hoar_crown`, `brc_{m,f}_trapper_kasa`,
  `jjr_{m,f}_rolo_hood`). (sweep 2026-12-16, bandit-outfits)
- **Godot-native compiler: every piece of a set fails with `TypeError: ... got an unexpected keyword argument`** → the
  set's module replaced a compiler function with a wrapper of its own, and the function gained arguments afterwards.
  `_write_direct_gshapes` took `precomputed_D` and `slot` on 2026-12-13 (38298894d); Eternian (with Battered Isle),
  Islanders, Ring Sea Mariners and Cflit/Qbon could not build a piece from then until 2026-12-27. Do not replace a
  compiler function for this: a set's own clean-up goes in `compile_godot_garment(..., before_gshapes=fn)`, which runs it
  on each GLB just before its shapes are written. A wrapper that has to stay takes `*args, **kwargs` and passes them on.
  One that only accepts them builds without an error, but every piece is then fitted as a torso: a boot follows the hip,
  up to 40 cm off at a body slider's end.
- **Morphs: a face key `"proportion"` does nothing** → the slider is `"proportions"`; nothing reads the singular. W3a's
  faces were fixed in 64e3726da; 78 other outfits in `godot_native_peoples.json`, from other builders, still carry it
  until those builders rerun. (sweep 2026-12-16, bandit-outfits)
- **Open: a prop in L while R's weapon has a `support` grip** (Black Annis: a two-handed axe and an aurochs horn in L).
  Either she holds the horn only in an idle or boast pose, or someone checks what `kchar_figure.gd` does when L holds a
  prop and R's weapon wants the left hand. `hand` is a default, not a lock (`arms-props-and-godot-native.md` §1).
  (sweep 2026-12-16, bandit-props)

## Sweep 2026-12-17 additions (the dinosaur trial, `tools/dino_trial/care.py`)

- **FBX packs (Quaternius) import with material alpha 0**: the glTF export then writes `alphaMode MASK` with base alpha 0 and the creature is invisible in Godot. Set each Principled BSDF's alpha to 1 and the material opaque before export (dca111e9f).
- **`export_tangents=True` silently drops a mesh with n-gons** ("Tangent space can only be computed for tris/quads"): triangulate first, or export without tangents (dca111e9f).
- **Blender's glTF import of a skinned GLB under a scaled armature double-scales the mesh** (the raptor came back 2.3 times too long); Godot follows the spec and is right. Frame a Blender preview by the bounding box and never measure sizes there.
- **Blender's Python has no PIL**: dump JSON inside Blender, plot or compose in system Python run with `-I`.
- **PowerShell reports exit 9 or 255 when Blender (or `commit.py`) writes to stderr** though the job succeeded: read the job's own last line (`CARE DONE`, the commit hash), not `$?`.

## Sweep 2026-12-24 additions (seated coats: Skyroost's elders)

- **Skin shows through trousers at a bent knee** → look at the skin's cover before the push. `kcS` 0 on the trousers (no squeeze
  toward the leg capsules) left the patches as they were: a sharply bent knee's skin stands outside the trousers from the
  skinning alone (their rows are 6-7 cm apart there), so the skin under them has to be hidden. The figure read which regions
  an item hides from a table in the git-ignored `base_godot_native.gshapes.bin`, and a bin older than the outfit hid nothing
  under it. `KCharFigure._hidden_by` now asks the item's own `hide` bits. To see which it is, count the marks in the
  figure's `hide_tex`, or shoot the figure with its skin mesh hidden.
- **A seated coat is laid, not settled.** Its strips' targets hang plumb, so on one who sits they run through the thighs and the
  seat, and the collisions leave the hem folded and inside out. `_lay_lap` puts each strip along the body instead (over the
  thighs, down off the knees, under the seat) and `_chain_pose` turns the joints to it. Do not tune stiffness for a seat.
- **Cloth between two push capsules that touch crumples** (under the seat, between the thighs): each pushes it out from its own
  axis, the left one to the right and the right one back. On a lap the pair pushes as one, straight out (`jo` in `kc_push`).
- **Three steps draw a crowd's cloth; shoot each.** `KratorSimCrowd` runs a figure in full within `cloth_hero_dist`, in the cheap
  step (`step_crowd_lod(dt, true)`) to 18 m, in the far one past that. A fix seen on a talker says nothing of the one behind:
  set `cloth_hero_dist` to 1000 for the first, 0 for the second, 0 with `near_ik_max` 0 for the third. Many towns set it to 0.
- **A coat on a lap has no slack** (2026-12-27). Past the near pose a hanging coat waits until a joint has gone 2.5 cm (`TOLD_M`); one
  laid on the legs is laid again after 1 cm (`TOLD_LAP_M`). Two branches merged with the one rule for both passed every headless
  test, and knees, trousers and hands came through the lap. It starts right and goes wrong as the sitter shifts: shoot one some
  seconds into the clip, beside the same frame of each branch.
- **The cheap and far steps hang the strips from the fitted rest** (`p`), not the postured one (`r`): they do not run `_posture`,
  and with `r` a man's coat stood back off his legs in every crowd past the full step.
- **A seat is told by the body's balance, not by the thighs' angle or the clip's name** (`_lap_frame`): a crouch and a crouched walk
  have both thighs up as well, with the feet under the hips. Add a new seated clip to `SEATS` in
  `godot/tests/character/seated_lap_test.gd`.
- **Shooting old code beside new**: a second project folder of symlinks to `godot/`'s own entries, with real copies of the changed
  files at HEAD's version (the folders above them real too), runs both in one session on the same pieces and import cache.
