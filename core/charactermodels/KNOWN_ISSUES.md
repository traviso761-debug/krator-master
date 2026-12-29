# core/charactermodels: known issues

- **In 24 of Meshy's 52 standing clips the feet point down, the toes in the ground: Godot levels them as it loads the clips**
  (`godot/krator/character/kchar_tread.gd`, 2026-12-27: every clip's feet, the hips with them; `walker_feet_test.gd`); the
  baked `anims.glb` and the retired pages still have it (found 2026-12-27, on every body, grown and child): agree, argue,
  the two bows, the cheers, orate, shout, shrug, stomp, talk_open, the waves, the blows; 21 of them are in
  `activities.json`, so every town plays them. From the ankle to the ball the foot points 52 to
  54 degrees down where it stands at 17 at rest, and a man's boot goes 14 cm into flat ground. The transfer does it, not
  the clip: `tools/make_pieces.py` `retarget` lines a joint up with the source by the way to its child joint, and on
  Meshy's rig that way is 50 degrees down from an ankle over a flat foot (its own feet stay within 4 degrees of their
  rest). The sources are in `donors/anims/`. A foot wants to be lined up by its heading alone; the derive `feet`
  (`feet_clip`) levels one clip after the fact, and only the limp has it.

- **Open door's hand is held by its clip, not by a door.** The Animation Lab draws a door for it (`92-animlab.js sets`),
  placed where each figure's hand first closes on the lever and swung where the hand pulls; the hand stays within 2 to
  4 cm of the lever on the neutral and short bodies, 6 on the tall ones (the posture pass and the morphs bend the baked
  arm). A game with real doors wants a runtime hand-to-handle pass (like toFace, to a point the door gives) in both
  runtimes. The fist's thumb hangs down along the lever rather than wrapping it.

- **Craft at a bench holds the hammer** (or the dagger as a knife) until the tool props of the same round (a chisel, a
  plane, a saw) land; add them to its `hold` then. The bench itself is not drawn: the hands work at a bench's height
  in the air.

- **The giant chief's four-armed coat (`giant_free_m_chief4`) has seven dead cloth chains.** Its lower sleeves are split
  off into `.sleeves2.glb` after the chains are bound (`make_mpfb.py main`: `split_lower` runs after `turn_glb`), so
  seven chains' anchor indices run past the coat's mesh and the page cannot drive them; `tests/check_kit.py` allows the
  entry by name (`tests/kit-known-bad.json`). A Blender rebuild that binds the chains after the split clears it; until
  then the lower sleeves hang rigid.
- **Ten legacy garments' chain bones were rebound on 2026-11-06** (`make_mpfb.py anchors`): the settle pass had moved their
  vertices 8 to 140 mm after the chains were bound (the Izani trade coats, the Beast Rider deels, the Republic jackets,
  peasant dress and sarafan). The pieces are gitignored, so the fix lives in this checkout's `pieces/` and the built
  `dist/pieces/`; the published labs carry the old binds until their pieces are republished.
- **The UI inventory covers the Gear and Head tabs only** (`verify.py`, `tests/ui-inventory.json`): the Body, Face and
  Record tabs draw no `.slot` sections, so a loss there is not caught yet.

- **The Cosmetic Lab is full.** A published version holds at most 256 MiB and the lab is at about 245; the Order of
  Historians' and Xanadu's clothes (`order_`, `xan_`, 2026-10-19) went into a lab of their own (README, Publishing the
  labs); since 2026-10-20 the main lab carries them too (its stale `.morph.txt` files removed), and the Order's own lab
  keeps the older page. The fix is to split the lab by people or by body (one page per body, sharing the code) before more clothes come.
- **Trousers under a mid-calf hem look thin.** Under a loose top that reaches below the knees (kit item `long`) the
  figure draws trousers in to 8 mm outside the legs' collision capsules (`50-figure.js` SQUEEZE, and the twin's shader),
  which are slimmer than the calves; under an ankle-length robe that is hidden, but below a hem at mid-calf the shins
  show thin (the owner, 2026-10-19, on Xanadu's jama, now cut to the ankle). A shorter top's squeeze already stops at
  its hem (kit item `hem`); a long one's could too, if the boots' squeeze (`kcSF`) followed it.
- **Merged garments hide no skin in Godot yet** (the Izani court robe and the grand boubous were merged on 2026-10-20). `make_mpfb.py --merge` (the Order's and Xanadu's clothes) packs the new
  items' own blend shapes but does not remake the base's cover regions (`base.gshapes.bin`): in the Godot twin the skin
  under them is still drawn (it is hidden on the page, which reads `hide` from kit.json). The next whole build
  (`mpfb_build.py` and `make_mpfb.py` on every item) fixes it, and so does `python3 tools/make_mpfb.py gshapes <body>`
  (2026-10-23: the Godot shapes of every piece remade from the pieces and kit.json alone).
- **The Godot twin blends normals linearly.** Its blend shapes carry each target's normals (NORMALIZED mode), so a
  reshaped body's normals turn, but as a weighted sum of the targets' turns, where the page re-sums them from the
  morphed faces: close, not exact, when many targets stack. Its skin is one surface of cover regions (the triangles the
  same items cover); the skin shader drops the regions worn items cover (`kchar_skin.gdshader`), one draw call. A
  region is all or nothing, as on the page. `godot/data/characters/pieces/` is about 700 MB of copies
  (`sync_core.py`, the shapes whole with their normals), gitignored.
- **Morphs blend linearly.** MakeHuman's macros are piecewise (its age, weight and height targets switch between
  combinations), and its race targets interact with them; a sum of deltas measured one at a time is close, not exact.
  Height's full ends overshoot (2.4 m and 1.3 m), so its slider reaches half way (`REACH` in make_mpfb.py).
- **Bone rotations do not follow the morph.** Joints move; their rest rotations stay the base's. The rest pose is
  exact; in motion a heavily reshaped limb bends about the base's axes.
- **Clips are retargeted** from Styv, Meshy's library and Quaternius's libraries: big build changes can push a hand
  into a hip in motion, and a clip made for a slight body can clip through a heavy one.
- **The work clips and the thrusts are made, not captured.** Neither library has hoeing, hammering at an anvil, a
  pickaxe or a straight thrust (Meshy's library checked again 2026-10-14: its one thrust stabs overhand; 'Spear Walk'
  holds the spear behind the back). Dig, Hammer at anvil, Thrust / stab and Spear thrust are procedural on one frame of
  the idle or the combat stance: the legs and hips hold still (no lunge, no step into the blow), the arms move by a
  two-bone solve (the elbows go where the solve puts them), and the beat is even. Dig swings a hoe overhead like a
  pick, not chopped short, with both hands before the face at the top of the lift. Confused Scratch and Sleep are
  Meshy's clips with a hand put where it gestures (`derive: hands`): the scratch's palm is laid on the skull ball,
  the fingers keep the clip's curl (they do not move to scratch), and Sleep's palms lie still on the belly and
  chest (the clip's breathing no longer moves them). Spear advance is Meshy's walk with the arms re-posed frame by frame, so its shoulders and
  spine still sway as the walk had them for the old grip. A crossbow shot still borrows the long-gun shot. Mixamo has
  most of these, but its clips can only be fetched by hand with an Adobe account.
- **The Izani court robe's orange front panel** still pokes through the robe or flares out in a walk (the robe chains'
  fold itself is fixed: 0 segments past 1.5 rad in the page and 0 bones in kchar_test.gd's walk). After the build-time
  settle (README, "Clothing fit."), the Voth noble robe's back hem band still breaks up over the skirt in places, and
  a few light-blue specks of the Hykkousoi tunic skirt show through the pteruges.
- **The posture fix is set by hand.** The spine is bent forward and the shoulders dropped and drawn back by angles per
  body, with changes per clip where one needs it (`data/posture.json`, set in the Animation Lab's Posture panel; README,
  Posture), the upper arms keeping the clip's direction. A clip with no change of its own takes the body's angles, so a
  clip that already stoops stoops further until it is given one. The cause, the retarget straightening MakeHuman's
  spinal curve (far more on the man than the woman), is not fixed in the retarget itself.
- **The man's left nipple shows through the plain T-shirt** in most idles (owner's review, 2026-10-20). It does so with
  the posture pass off too, so it is the shirt's fit, not posture; the man's 30 degree shoulder drop makes it worse.
- **Limbs are kept apart by capsules, not by the skin** (`bodyFix`, README). A limb is a segment with one radius
  (the upper arm's takes no account of the deltoid), so a forearm can still graze a thigh's side by a centimetre or
  two, and two thighs, a thigh and the belly, or a hand and the head are not tested at all. A knee clears an upper
  arm only by swinging out at the hip, by at most 20 degrees: where a clip drives the knee deep into the shoulder (the
  climb up a ledge at 0.25 s on the tall man, the crouching throw near 5 s) the arm still meets the thigh, and the
  swung leg reads wide from the front. The pushes move hands that rested where the clip put them: the hammer hand
  at the anvil sits a little further out on the short, broad woman. Because a push eases in (at most 2.5 radians a
  clip second) and out (over 0.25 s), a limb that a clip drives quickly into a thigh shows inside it for a frame or
  two, and the result depends on the frames before: scrubbing backwards, or jumping to a time, can give a slightly
  different pose from playing to it. The skull is a ball: an arm lying under a lowered head (a sleeper's pillow arm,
  a tucked roll) is nudged off it. The climb up a ledge's right knee still goes up to 1.5 cm into the right upper arm
  for a frame at 0.13 to 0.16 s on the tall bodies (3 cm over four frames before the arm-on-arm round, 2026-11-26,
  measured on the skinned meshes): letting a deep push turn up to three times faster cleared it, but it made the
  hands jump 2 to 9 cm more in a frame in dig, harvest, repair, the crouch walk and sleep toss, so it was not kept.
  Folded arms: the hands still grip into the other arm's biceps by a centimetre or two at a few vertices (the hand
  takes no part in the arm-on-arm test, on purpose).
- **The man's chest folds under the pecs in the idles, and the torso creases in Sword stance** (owner's reviews,
  2026-10-25: "lumpy like breasts", "torso has crease"). Both go with the posture pass off (shot, 2026-11-26), so they
  are the man's large spine bend (`data/posture.json`, his Spine1 -38.5 and the clips' own changes) folding the shirt
  and the skin under it, not the shirt's fit. Left for the owner's Posture panel; posture.json is unchanged.
- **Sit (chair, relaxed): "male hand clips face at 8.95 s" was not reproduced** (2026-11-26). The published lab runs
  the same bodyFix and posture as this branch, and on the skinned meshes the men's hand stays 1.5 cm off the face at
  8.95 s and at least 0.3 cm off it over the whole clip (the women's palm presses 0.5 to 1 cm into the cheek, as a
  hand on a cheek does). If it shows again, a shot of the body and frame would settle it.
- **Push cart: a belt loop of the cargo trousers stands up through the tee's hem at the back** in the deep lean (all
  three men, the tall woman). A deeper tuck (4 cm) does not move it: the loop stands above the band at the hem line.
- **129 tops still hide the skin up to their sleeve openings** (`open_sleeves`): no checkout or published lab holds
  their GLBs as build-manifest.json has them (the 2026-11-06 garment checkpoint), so `make_mpfb.py hides` refreshed the
  other 52 man's and 45 woman's tops and the giant's harness (2026-11-26) and left these. The next whole build
  (`tools/rebuild.sh`) or a `hides` run on those pieces takes them. (The made ones that a builder in the repo makes are
  done since 2026-12-25: the next entry.)
- **The made garments' cuffs and long sleeves: what the wrist rule leaves** (2026-12-25; this takes the place of "look
  hollow at the wrist up close"). `open_cuffs` (README, step 2) draws the arm into a long sleeve's or an open cuff's end;
  `godot/tools/godot_native_garments/refresh_cuff_hides.py` put 7,499 records of the kits and manifests through it from
  the pieces' GLBs, none compiled again. **Every checkout's skin regions have to follow**: run
  `python godot/tools/godot_native_garments/merge_native_overlay.py --base-only` (a minute; it writes only the git-ignored
  `pieces/<body>/base_godot_native.gshapes.bin`) or copy that file from a checkout that has it. Until then
  `refresh_base_cover.py --check` fails, and a strip of arm by the wrist is drawn under the cloth that the outfit hides, for
  Godot hides a region of the skin only whole (`_hidden_by`): 8 to 12 of the skin's 24,056 triangles for most of the garments,
  45 at most. What is left:
  - 70 made pieces of the shared kit had no GLB in that run and keep their old hides: 34 `pmn_*` that no builder in the
    repo makes, and Meshy's and Blender's (`rep_m_peasant_tunic`, `iziz_*_phil_*`, `voth_f_tzintzun_*`,
    `fell_*_wildcat_*` and others). The tool takes them in a checkout that has them, and counts what it does not find.
  - Not opened: a short sleeve's end on the upper arm, an end within 5.5 cm of the elbow, a half glove's edge at the
    knuckles, and a full glove.
  - A coat's sleeve still comes through a cuff worn over it (the Beast Riders' council cuffs, in slivers at the rim and in
    patches toward the elbow): the push stands a man's loose sleeve 4.5 cm off the bone and moves no cuff.
  - Folded back past a right angle (the right hand in `write`), the heel of the hand comes through a narrow cuff's rim (the
    Fellgangs' grips), as before, but by 2 to 3 cm2 more: 71 of the 897 cuffs opened, most in the sheriff's and the
    lancer's gloves (5 to 11). Hidden again, that skin leaves a notch in the ring at rest.
  - The browser labs and Longsong's packed pieces were not rebuilt (the pages are retired). Rebuilt, they would show the
    arm through a robe's sleeve on the lap: only Godot leaves a sleeve out of the legs' push (`tests/twin-baseline.json`
    went from 25 to 33 for it).
- **The elbow limit is a fixed hinge.** `make_pieces.elbow_limit` reads the elbow's bend about an axis fixed in the
  upper arm at rest; an upper arm turned far on its own axis (an overhead wind-up) reads as a bend backwards, so
  readings past 45 degrees backwards are left alone, and the runtime passes (two-hand solve, `bodyFix`) can still
  open an elbow a few degrees past straight. An arm that the clip held past straight is given a relaxed bend of its
  own (at least 12 degrees where the clip went backwards): the clip's elbow motion stays, but every such arm hangs a
  little bent.
- **A garment put on in mid-motion pokes into a thigh for one frame.** Its cloth chains start from the garment's rigid
  pose, and the first step does not always clear the leg capsules (a court skirt put on while a clip blends out of the
  bow scan: one point 2.3 cm into the thigh on that frame, clear from the next). `verify.py` counts from the second
  frame. Settling the chains against the body when they reset would fix it, in both runtimes.
- **Props are simple, and the two-handed hold is solved, not animated.** Props are built from primitives, flat
  shaded. The left hand's grip on a two-handed prop comes from a two-bone solve over clips made for other weapons (or
  none): the arm reaches the handle, but the shoulder and torso stay where the clip has them, so a chop made for one
  hand can look cramped, and when the left arm falls short the right hand is pulled in (up to 45 cm), which narrows
  the clip's swing. The elbow keeps the clip's side, which is not always the natural one. The bow turns about its handle to
  face the drawing hand rather than the bow hand turning; the drawing hand's pinch is one fixed pose, and the arrow
  shows from nocking to the loose with no nocking motion. The supporting hand always closes in a fist.
- **The hand-prop fixes of the owner's review (2026-10-20) are passes over clips made for something else** (README,
  Props, To the face, The bow). What each leaves:
  - *Hanging props hang still.* The bucket and the lantern hang plumb from the bail in the fist every frame; they do
    not swing with the walk. The forearm turns (and the wrist bends) to lay the bail level, held near the frame
    before's turn and changing at most 6 rad/s, so where the clip needs the forearm turned the other way the hand turns
    over in a few frames rather than snapping (it snapped half a turn in Water plants, 2026-11-27), and where no turn
    lays it level (Carry bucket's forward swing, about 7 s) the turn stays at its cap and the wrist bends. The bucket is kept out of the legs by turning
    the arm at the shoulder, which can hold the arm a little out from the side. *Water plants* was made for a watering
    can: the bucket hangs from the reaching hand and nothing pours.
  - *Chop's left arm* (the third round, 2026-11-26) is kept out of the jaw by bringing both hands down at the top of the
    swing (up to 40 cm) and swinging the elbow, so the backswing tops out by the right shoulder rather than behind the
    head. It is switched on for Chop only (`clear_jaw`); Overhead chop and Heavy blunt swing put the left arm across the
    face the same way, but the pass lowered their windups 40 cm, so they wait on the weapon clips' own review.
  - *Sit and drink*'s face span (3.7 to 7.3 s) is read off the clip by eye; the arm comes up across the face to drink,
    as the clip's own motion has it.
  - *The bow's spans are set by hand* (`nock` and the face spans in data/clips.json, read off the clips): a new bow clip
    needs its own, or it falls back on guessing from the hand's place. The string runs through the closed hand's middle,
    so at the anchor it passes a few centimetres beside the jaw rather than touching the chin. Bow shot's whole draw is
    above the head in the clip: the string hand is brought down 15 cm to the jaw and the bow arm lowered until the arrow
    points up at most 6 degrees, so the shot aims a little upward. At full draw the bow is turned upright but for 15
    degrees of the clip's lean. The arrow's length follows the arm (1.65 arms), so it is a little longer on a tall
    body than on a short one; where a clip still draws past it, the string hand stops 5 cm short of it (in Bow shot
    and Bow aim and scan it does on four of the six, so the hand sits up to about 3 cm off the anchor, toward the bow). The leg keep-out is the legs' capsules widened by 4.5 cm for
    loose trousers; a much fuller skirt or robe is not measured.
  - *Block 2's sword* is kept out of the head, neck and trunk by turning the wrist (the shoulders and arms are not in
    the keep-out), so on the men it ends hanging back past the right shoulder and on the women held level over the
    head: clear, but not the block a fencer would make. A clip that needs it would be better re-made.
  - *Eat* (the library's `Consume`) only reaches forward at face height: the bread is pulled to the mouth by a two-bone
    solve between 0.3 and 1.1 s, so the elbow goes where the solve puts it. The bowl's hand is put in front of the belly
    by a solve too and turned palm up; its fingers stay as the clip has them (half closed under the bowl: there is no
    open-palm curl).
    *Drink* lifts the hand above the head at 4 to 5 s; the cup's rim is held at the lips through it and the cup tips as
    the hand does; before and after, the wrist keeps the cup upright.
  - *The Godot twin of these passes* matches the page to the millimetre on the neutral man (both hands' grips, the head,
    the bow's turn and cant, the face weight, the blade's residue, at nineteen clip times), checked with a scratch data
    folder without clothes, where the prop checks added to `kchar_test.gd` pass too; the whole test was not run on this
    machine (no Godot pieces here).
- **The weapon-hold fixes of the owner's review (2026-11-26)** (README, Props, Two hands, The bow). What each leaves:
  - *The left hand's side of the haft comes from the prop*: its index side toward the head (or the blade, the muzzle),
    in every two-handed clip. A clip that wants a reversed hold (an ice-pick grip, a spear turned butt-first) would need
    a flag of its own. Round the haft the hand takes the roll that bends the wrist least and the forearm takes half of
    the twist that leaves, so a wrist can still be turned up to about 90 degrees on its forearm (Spear advance, the top of
    Overhead chop). At the top of Overhead chop the clip holds the hands about 50 cm apart, the left at the butt end.
  - *The bow's cant* keeps to the side it is on and waits at a clear cant while the way to the one it wants is blocked;
    when the leg comes to the bow it turns out at up to 8 radians a second (15 degrees a frame at 30 Hz, against the
    clip's own 9 to 12). The keep-out is still capsules widened for loose trousers (now with 2 cm more preferred).
  - *The draw stops short of the face*: the anchor is 6 to 8 cm off it as measured on the six bodies (6.2 to 8.6 cm: the
    tall bodies nearer, the short ones farther; the points are per body, not per size), so the draw is about 14 cm
    shorter than before and the arrow stands further in front of the bow.
  - *The empty hand keeps off the blade* by moving the wrist (two-bone solve, its turn kept): the hand may rest against
    the blade's edge, and only the forearm, the hand and two fingers are tested (not the upper arm or the thumb).
  - *The rifle's stock* keeps out of the upper arms from 35% down by turning the wrist, which moves the muzzle a little at
    the hip; the butt in the shoulder's pocket at the aim is allowed.
  - *Pistol quick draw's two-hand span* (`two_when`, 2.3 to 4.3 s) is set by hand from the clip.
  - *The fifth round (2026-11-26, 07:16).* The string arm's elbow at full draw is put back and out by the face's weight; at
    full draw the hand is in front of the chin (the anchor), so the elbow ends level with the arrow but still somewhat
    forward of the shoulder. Draw from quiver's `arrow_hand` span is set by hand; the carried arrow is pinched with the
    draw curl and has no nocking motion. The right forearm swings beside the rifle's butt by moving the elbow (up to 90
    degrees on the short women at the hip), tested on its first 60% from the elbow against the butt's box; by the wrist the
    hand still meets the butt, which begins right behind the grip in the model.
  - Checked against a local piece set (`../krator-garments`, not the manifest's): the Godot figure test passed with the
    man's pieces; the giant's checks were not run.
- **The Voth clothing is generated, not tailored.** Each garment is lofted round the A-posed body and painted by
  script (`tools/make_garments.py`): no folds beyond the hang and flare, strips of texture with the library's fabric
  grain multiplied in (colour only: no normal or roughness map, so a weave does not catch the light), and the
  court outfits share one cut per body. Its hanging parts swing on spring-bone chains (README, Cloth), which are not
  cloth: no wrinkles, no self-collision, and layers are kept apart only at the chain points (a cape over a hem over
  a skirt, README). Between chains the cloth is interpolated; the GPU push (README, Clipping) keeps the legs and arms
  inside a loose garment, but it works on capsules, so a heavy thigh's front can still graze a tight skirt's top and
  a shoulder (no capsule) can show through a mantle in a full overhead reach. A chain point inside a limb leaves on
  the side of the point above it, so a seated lap or a raised arm is draped, but only points collide: a 20 cm segment
  whose two ends are clear can still cut through a knee's corner. In a deep crouch or on a seat, a long robe's layers
  can still show one through another for a frame or two where the chains swing.
- **Godot lays the coat of one who sits over the lap** (2026-12-24, `kchar_figure.gd` `_lay_lap`, for Skyroost's elders; the
  page's chains have no such step). What is left: as one sits down the coat is thrown up for a few frames before it is laid
  (about 0.4 s into `ual_sit_down`), as it was before; the last second of the old `sit_down` clip does not count as a seat,
  so a coat still bunches there; and at the ends of the height slider the cross-legged clip itself holds the body over the
  ground (tall) or in it (short), coat and all. A seat is told by the body's balance (`_lap_frame`), not by the clip's name:
  a new seated clip whose coat bunches, or a crouch whose coat is laid, is a case for its limits.
  `godot/tests/character/seated_lap_test.gd` checks the Beast Riders' elders.
- **In a stride a garment stands wider than it hangs.** The hull (`pushOut`, HANDOFF-GARMENT-DEFECTS.md round 4) keeps the legs inside by taking the cloth over them, so a long robe bells out in a walk and a run. Two tiers of one garment
  can show flecks of the lower through the upper where they meet; the Izani court cape shows more of the robe through it.
- **No garment has a slit.** `torso_tube(slit=)` and the runtime's handling of it work and are unused: the four skirts cut with one looked worse than uncut once the bones were right.
- **Tall bodies tear long robes in a run.** The monk's robe (and the skirts now cut as it) holds in a run up to about
  +0.7 height (the owner, 2026-10-20); taller, the thigh is up to 29% longer (44 to 57 cm) and its raised knee goes out
  through the robe's side, and at +1 the walk and idle open small tears at the back of the thigh too. The push's capsules
  are not the cause (their radii stay within a few millimetres of the skin's at every height: tools/shots.py with
  `morph`); a 6 cm pad closes the run at +1 but tears the robe at the hips at height 0. A cut with more cloth for long
  legs, or a pad that grows with the leg's length, is the likely fix.
  The headgear (a wrap, a quetzal headdress) is rigid: the headdress's fan swings, its band does not.
- **The Izani clothing is generated too** (as the Voth, above): the hood is a stiff shell (no chains), the sun halo
  and the shoulder plate are rigid, pouches are simple solids, the boots are tubes (a toe shows a seam), and the hex
  of the Ancient plate is painted, not modelled. Each class has one cut per body.
- **The Beast Rider and Hykkousoi clothing is generated too.** Horns, quills, the Khalkha wings, the helmet's crest,
  the petasos brim and the shell collar are rigid (no chains); trophies and beads are small solids that ride the body;
  the deel's overlap is painted, not cut; the exomis bares the right shoulder but the rib-gills are not modelled. A
  wide brim or a tall crest can pass through a raised arm or a held prop.
- **The Dalab and Yuni clothing is generated too.** The mitre, its halo and the eye, the hyperboloid hat, the cone hat
  and the gele are rigid; the grand boubou is one stiff sheet over the arms (it swings at the hem but has no folds and
  does not part when an arm is raised); the mosaic and the mud-cloth are painted. A tall hat passes through anything
  held overhead.
- **Fur is shells, not strands** (2026-10-26; README, "Fur"). Seen edge-on it has a soft, spiky silhouette; seen
  face-on it is a speckle of strand ends with no lighting of its own (it is lit as the cloth under it), and strands do
  not move apart in a bend or sway. Fur under another item is trimmed only for trousers (between the boots' top and the
  top's hem); a fur trim under a part of its own garment (the gown's cape edge under the lace collar) can show through
  it. The rows of the garments built before `make_garments.py` wrote them were derived from the published pieces
  (`tools/fur.py`): rebuilding those garments rewrites them from the source (a few texels apart at a band's edge). The
  Godot twin's legs band takes the unmorphed rest heights (CUSTOM1), the page the morphed ones: a few cm apart at the
  slider ends. The crowd's baked looks leave the shells out.
- **Coats are a first pass** (2026-10-26; README, "Coats"). The pelt, the brush and the short coat read as fur; body hair
  (tuned once: combed flat, inked toward the skin) reads as hair from a few metres and as streaks close up. The Coyote
  Men are furred human bodies: their coyote head and digitigrade legs need a body of their own (Blender); their furred
  face has a human face's shape, the eyes and mouth bare by ellipses (until the coyote head, below).
- **The coyote head is a first pass** (2026-10-26; README, "Therian heads"). A procedural head, two quality passes
  against the owner's photographs. It blinks (upper lids only; the lower lids are carved, still). Its jaw does not open
  and its ears do not turn: nothing drives the face joints yet (no clip has a face track), so a jaw or ear joint would
  sit still; that wants the activities' clips (README, "A core module: where it goes next"). The eyes do not turn either.
  The colours are vertex colours, so the pattern's edges are soft; the fur's box projection meets itself at 45-degree
  seams (strands that run on 3D position would need the rest position in Godot's vertex shader); the ears are furred only
  at the base. It takes the skull's morphs by nearest vertex, so a child's or an old body's head is the man's head
  moved, a little large on the short ones. Headgear made for a human head floats on it (no people draws one on it yet).
  In this checkout it was made by `tools/heads.py` from the published base: the Godot twin has no slider shapes for it
  and its skin regions do not yet hide the human head under it, until `make_mpfb.py` next runs (which makes it with the
  other mods); its look and its blink were checked in Godot on the bare piece.
  The digitigrade legs are not built. A MakeHuman UV seam shows in motion as a darker
  line across the chest under a full coat (the strands run on the UV map and break at the seam). The bare face is an ellipse sized from the
  head, not a mask painted for each face: a long or wide face sliders can leave a fringe on the cheeks or bare the
  temples. The ears (their own primitive) stay bare. A UV seam shows as a faint line in a short coat (round the
  areola). A coat stops at what the clothes hide; a library item with no delete group hides nothing, so a coat comes
  through it (the polo, the fisherman's sweater). The Godot twin takes its rings through vertices merged by position
  (the page through MakeHuman's source vertices) and reads its cover from a texture by VERTEX_ID; its figure test
  could not run here (no pieces), only a test sphere. No people draws a coat yet: the Khaayken's people entry and their
  1.15 scale are for Y5 (`kits/yeti/PLAN.md`).
- **The cat, lion, rat, monkey and bird heads are first passes** (2026-11-02; README, "Therian heads";
  `tools/therian.py`): each on the coyote's machinery, so everything above holds for them (upper lids only, no jaw, ears
  still, the morphs by the nearest skull vertex, headgear floats). The lion's mane is a solid field under 28 shells of
  a 6 cm pile: the heaviest piece the labs draw (fine on a GPU; software WebGL takes seconds a frame, so `verify.py`
  and `tools/shots.py` crawl on it), and it ends flat at the head's floor under the neck, which a top or the coat covers; a piece wears one fur kind,
  so the lion's face wears the mane's coarse strands short (from the front it reads spiky; a kind per material would
  need the fur rows to pick by material).
  The whiskers are crossed ribbons a millimetre wide: fine from near, aliased from afar. The rat's ears and the bird's beak
  are untinted (the ears pink, the beak horn), whatever the record's colours; the monkey's bare face takes the skin
  colour, so a people's skin stops should be a macaque's pinks and browns. The bird's beak is one shape (a corvid's);
  a raptor's hook or a finch's cone would be a species each. None is drawn by a people yet (all marked `test`), none
  has been checked in Godot (the kit items and `fur.json` are synced; the pieces are not in the repo), and their pieces
  are not in the published Cosmetic Lab (no room): they are in "Cosmetic Lab: therian heads" (`gallery/README.md`).
- **Their tails are first passes too** (2026-11-02; `tools/tails.py`). A species' tail puts its own chain on the shared
  tail joints while it is worn (kit `tail.rest`); the spring chain, the leg capsules and the floor hold as for the
  reptile's, so a tail carried up (the cat's, the monkey's) is a rest the chain springs back to, not a pose a clip can
  change, and a curl past the level (the monkey's) can swing through the body's back when the hips turn fast. The bird's
  feathers are flat blades with no fur shells and no barbs. Not checked in Godot (the twin's `_tail_rest` was written
  blind to the page's); the tube is 16 vertices round, so the thin tails are faceted close up.
- **The lower arms (the arm mods) are copies driven by rule, not animated.** The flesh pair is the upper pair's skin
  and joints copied lower (`tools/mods.py`), so its deltoids are the upper's; where the copy blends into the ribs a
  close look finds a soft crease, and an arm swung far back can show the blend. No clip was made for four arms: the
  lower pair keeps a guard and takes a share of the upper arms' motion (README, Body mods), so it never does anything
  of its own (it does not block with the shield it holds, take a two-handed grip, or reach for something). The scale
  slows a giant's clips to a giant's pace, but the clips are still a man's: a giant's weight does not show in them
  beyond that.
- **Replacement arms wear the top's own sleeves.** A library or culture top's sleeves are part of it, so on a body
  with replacement cybernetic arms they are drawn over the machine (the loader's bulk shows through them); only a
  four-armed top's lower sleeves come off (`bare`). The dome over each shoulder is a ball on the joint, wide enough to
  cover the edge of the hidden skin: a big round pauldron, which a sleeve or a high collar can cut into.
- **Four-armed tops exist only for the giants.** A man or a woman with an arm mod has no top that fits (`KCHAR.fits`)
  and goes bare-chested; the library's and the cultures' tops are two-armed. A four-armed top's lower sleeves are
  weighted to the lower arms, but their shape under the body sliders follows the skin MakeHuman fitted them to (the
  side of the ribs and the upper arm), so a very muscular or heavy giant's lower sleeves fit looser or tighter than
  his lower arms. A cybernetic pair leaves a four-armed top's lower sleeves off (the bare arms come out
  of the openings), so no cloth hides or clips them; a cybernetic body cannot wear lower sleeves.
- **The cybernetic arms are hard-surface parts on rigid bones, flat-shaded and untextured.** Each part is a
  prism, a box or a ball on one bone; the joint balls are wide enough that a bend shows ball, not a gap, but a
  bend past about 120 degrees can push a plate's corner through the next one. A ram runs along its own segment (it
  does not span the joint it would drive). The colours are flat until the textures in `core/materials/PLAN.md`
  ("Characters: cybernetic arms and the giants' metal") are delivered.
- **Rib gills are painted slits on a lip, not openings.** They are lit as skin, do not move with breath, and a top
  hides them.
- **A people's clothes are tagged with its culture** (`culture` in the kit, by prefix: Voth `chichani`, Izani `izani`, Beast Riders, Hykkousoi, Dalab, Yuni): a random
  stranger of another people never draws them. The Cosmetic Lab's pickers show one wardrobe at a time (a people's, the
  library's, or all), but nothing stops a Voth body in Yuni clothes: that is the editor's freedom, not a rule.
- **Skin shows through where an item's cover is approximate.** Items with no MakeHuman delete group (polo, fisherman
  sweater, cargo trousers, tiered skirt, flats) hide skin by a ray test; a skirt's cover is deliberately small, so
  the thighs under it show from below, and arms raised high pull a sweater's front off bare skin. The waistband tuck
  works above the hips only: a short tee over jeans in a deep crouch can still show denim at its hem. The cargo
  trousers' cover was widened on 2026-10-20 (the knees, the crotch seam and the buttocks' cleft came through them in
  the Animation Lab review: `make_mpfb.py TROUSERS_COVER`) and the nipples now hide under a top that covers them
  (`hide_parts`). The cultures' made trousers, breeches and braccae took the same cover the same day: shot red in a
  crouch and a jog on the man, the woman and the giant, the knees came through the Iziz, Yuni, Dalab and Republic
  trousers and the giant's braccae, and slivers at the crotch and the calves' backs through most of the rest; none
  shows now. Inside a short leg's hem (Iziz and Yuni peasants, the Republic's festive trousers) a crouch seen from behind
  now shows the cloth's inside where the shin used to be: the shin's skin there is hidden with the rest. On the giant
  body the braccae fold through themselves at the crotch in the jog (`ual_jog` 0.25, from the front: dark shards of
  the cloth's inside); that is the cloth, not skin, and was there before the cover changed.
- **The plain tee's hem and the trousers' band cross** in a deep hip bend (the Animation Lab's ladder climb at 1.2 s,
  worse on the man): the tee's hem and the cargo trousers' tucked band pass through each other in a jagged line. The
  owner saw a see-through gap there; shot on a magenta background (Cosmetic Lab and Animation Lab, every body, front,
  side, back) no gap showed through to the background, only the jagged crossing, which the trunk-frame tuck
  (README, Clipping) made smaller but did not remove. If the gap is still seen, note the body, view and zoom.
- **Godot's skin regions are behind the page's hides** for the cargo trousers (widened 2026-10-20 by `make_mpfb.py
  hides`, which rewrites kit.json only) and the sleeved tops (their openings, 2026-10-23): the twin draws the skin by `base.gshapes.bin`'s cover regions, which the
  next whole build (`mpfb_build.py`, `make_mpfb.py`) remakes from the new hides. Which of those regions an item hides it
  works out from the item's own hides (2026-12-24, `_hidden_by`): one that a changed hide covers only in part stays drawn. The nipples' `hide_parts` and the tuck's
  trunk frame are in the twin already.
- **Download size.** Pieces are served gzipped as base64 text (the page unzips them with the browser's
  DecompressionStream), one file per item (its GLB and its morph deltas), fetched per item as needed. A published
  artifact holds at most 512 files: both bodies' items now take about 230 of them, so there is room for the remaining
  peoples but not for a third body without bundling further. The two densest shoes (flats, pirate boots) are cut to a
  tenth of their triangles (`tools/decimate.py`); the heaviest pieces left are the braided and dreadlocked hair and
  the full beards, whose strand cards a decimation would tear.
- **The peoples are mostly proposals.** Only the Chichani and the Beast Riders come from the owner; the others
  follow LORE.md's real-world references.
- **Ancestry is MakeHuman's three reference sets** (African, Asian, Caucasian). It moves face and build only; the
  skin tone is its own setting, so a people can pair any face with any tone (the Chichani, the Dalabites' green).
- **The non-human spike's open ends** (`NONHUMAN.md`, 2026-10-23):
  - *The tail comes through the cloth* of a top, robe or cape over its root (over trousers it leaves by the waistband's
    back, which reads well). The Lizardmen wear no clothing, but their armour and anyone else's tops would want an
    opening, and the cloth chains do not collide with the tail.
  - *Its scales are the library's `organic.scale`*, a snake's flank, on the head, the tail and (under the lizard's head,
    kit item `skin_detail`) the body: the Lizardmen's own textures are asked for in `core/materials/PROMPTS-NEEDED.md`,
    section 21. On the body they are tiled over MakeHuman's UVs, whose islands differ in scale by about twice either
    way: from behind, the neck and shoulders show patches of larger and smaller scales meeting at the islands' edges.
    A body made for the Lizardmen would want its own UVs (or the scales projected in the skin's rest space).
  - *The frog's feet are the human ones*: the hands are webbed with pads, the toes (one joint for all five) are not.
    In the A-pose the fingers lie close, so the webs show little until a hand spreads.
  - *Godot reads the frog's pattern from its vertex colours as if they were sRGB*: `kchar_pattern.gdshader` decodes
    them (found on the compatibility renderer; the Forward+ renderer, untried here, may not need it: check a marbled
    frog's jaw against its body there).
  - *The neck's crest goes as one*: under any worn item that covers the skin at its roots (most tops do: their hide
    runs up the back of the neck) the whole neck's crest is left out and the head's stays (`crest_neck`).
  - *The head is rigid*: the face sliders do not move it, and the jaw only opens on its own clock (no clip keys it).
  - *The whole-build path is untried*: `make_mpfb.py` makes the same pieces through `mods.nonhuman` (checked: on the
    published base `make_all` gives the spike's bytes), but it has not been run with Blender's export.
- **The giant's lower arms on the ladder** (`kchar_test.gd`, found 2026-10-23, the first run here with the Godot pieces):
  "on the ladder the lower arms copy the upper (0.32 rad apart)" fails, on main's own scripts and data as on the spike's
  branch. Not looked into.
- **Open after the outfit review of 2026-12-14** (branch `claude/outfit-review-fixes-357bc7`; the owner's 26 Cosmetic Lab
  comments on mpfb_male):
  - *The Longsong abbot's kilt bulges at the belly on the walk: for the owner to judge again.* Measured with
    `godot/tests/character/skirt_bulge_probe.gd`: the front stands about 12 cm out at the hem (the striding thigh holds it
    out) and bows only 1.7 cm past the waist-to-hem line. A thinner thigh where it meets the hip and a stronger pull to
    the hanging shape changed neither, so the ring sim (`kchar_skirt.gd`) is as it was. The gold's highlight makes it read
    as a belly. If the owner still calls it a fault, the next thing to try is the sim's collision shape for the thigh.
  - *The Longsong printer's shoulders and History Monk #08's specks are left as they are.* The RGB layer audit shows only
    the torso's colour there: the printer's collar edge cuts its own robe and sleeves, and Monk #08's robe shows its
    inside face in a few spots. Both are small. The same self-cut can be in any torso piece built from
    `proud_collar_shawl` (the other Longsong robes) or `sweeping_bell_gown` (ten callers in `sculpted_hero_kit.py`).
  - *The rebuilt pieces are git-ignored*: the integration rebuilds xan_m_tempest_coat, the Whistle Raider's neck seal, the
    Vizier's torso and cloak, order_m_lutze_hat, order_m_pc_lancer_pack, fg_m_fowler_smock, ext_m_archon_ribbons,
    ext_m_revenant_plate, s2h08_m_back, s2h08_m_torso and lsg_m_{monk,novice,elder,printer,abbot}_{robe,gloves}
    (the Longsong ones with `--rebuild`, past the entry cache in `%TEMP%/krator_lsg_entry_cache_v1/`).
  - *`check_twin.py` fails* (44 differences against an allowance of 25) with or without this branch's changes: not looked into.
  - *Rebuilt on `claude/merge-1205` (2026-12-15)*: all of the pieces above, in krator-stage8. Three of them
    (order_m_pc_lancer_pack, fg_m_fowler_smock, ext_m_revenant_plate) first came out identical to their old copies,
    because `compiler.py`'s `compile_godot_garment` keeps a `core/charactermodels/pieces` copy's positions when the
    topology matches and they differ by 0.4-85 mm. Their core copies were rebuilt first (only those three, then
    `register_entries`), and the Godot pieces now match them, moved 3.3, 1.9 and 1.2 cm. **Do not commit what
    `register_entries` does to both `kit.json`s as it stands**: its `conform_outfit_back_straps()` pass also set
    `stiff` from 0.88 (and 0.18) to 0.002 on many cloth items, so those two files were restored from git.
- **Registered props with no GLB in the checkout** (open; 2026-12-16): 289 of the 1,029 props in
  `godot/data/characters/godot_native_props.json` have no GLB in krator-stage8's pack, among them
  `rep_nauen_barge_boathook` (`iron_republic_props_native.py`), `scr_weighted_capture_net`
  (`bandits_screamers_mercs_props_native.py`), `xw_caltrop_bag` (`xanadu_war_props_native.py`), `xg_toll_seal`
  (`xanadu_guild_props_native.py`) and 8 older `bdt_` props (`bdt_skein_cutter_sickle`, `bdt_warrant_signet`...). The
  registry is committed, `godot/data/characters/pieces/props/` is gitignored, and nothing reruns the builders after a
  merge; nothing at registration or load says a GLB is missing, and `KCharFigure.hold` asserts on one. None needs
  modelling or a new id: rerun each builder (Python only, no Godot), as `TODO.md` "Ride along with the next Godot refresh
  build" step 1 now says. The same gap reaches `activities.json` bindings, stations' `npc_prop`s and hero holds. A
  headless check that lists registered ids with no GLB is owed. (sweep 2026-12-16, bandit-outfits, bandit-props, integration)
