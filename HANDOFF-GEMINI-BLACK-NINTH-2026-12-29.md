# Hand-off for Gemini: the Black Ninth's monastery, the last portion (2026-12-29)

The owner wants you to finish this one: `godot/black_ninth.tscn`, the fortress-monastery of the Black Ninth. It is built, one can walk all of it, and every test that needs no picture is green. **Nobody has seen it on a
graphics card yet**, and that is most of what is left: look at it on a real card, give it to a second critic who has never heard of it, cure what they find once, and stop.

- **Branch:** `claude/pensive-noether-k36hkg`. Everything named here is on it. No pull request is open.
- **Read first:** `godot/black_ninth/README.md` (what it is, how to run it), `PLAN.md` (what is meant), `NOTES.md` (why, and what cost time), then the skill `grand-interiors` (`.agents/skills/grand-interiors/`): this
  house was made by it, and you are at its steps 11 and 12. `godot/CLAUDE.md` holds as always.
- **Do not read `DELTA.md` or `critique/` to whoever plays the second critic.** You yourself may, and should.

## What the owner asked for

1. A sinister temple, monastery and ninja-like dojo: a nine-storey tower whose rooms grow more secret upward, ending in the Shadow Abbot's chambers; traps that surprise the uninitiated; an ornate, sinister temple on the
   ground floor with relics made and stolen and a series of oni-like masks; a dojo with a brutal obstacle course; quarters for every rank from novice to Shadow.
2. It may "skirt on Japanese", but stays "true to the persian-mughal-tibetan-cholet at its core".
3. The order's outfits on the new sheet cloth, above all the Shadow Abbot: monk-like robes, light armour, a prominent black mask and turban.
4. A week: raids that leave and come home, visits from smugglers, spies and other ne'er-do-wells of the Sultanate.
5. E / Alt / Ctrl as in the citadel and Fulcrum branches, with things to use and things to loot.
6. The house on a small hill; in the depths a cavern with a captured extraplanar being (the nightmare urchin, which needed a quality pass), its power siphoned by an Ancient artifact.
7. "Take this as far as it can go."

The owner was not asked back about details; these defaults were told to them and they did not object: the visitor is a pilgrim nobody invited; no trap kills; no Japanese names or blades; masks and figures are sculpted in
code and no paid generator was used; the compound is a scene of its own, not mounted in the open world yet; a week has seven days.

## Where it stands

| | |
|---|---|
| Built and tested without pictures | all 19 zones, 72 rooms, 12 traps, about 250 deeds and 457 notes, 118 residents and 33 visitors with a week, loot, sound, the outfits |
| First critic | 60 findings, 109 pictures. Every one is answered: `DELTA.md` section 2, and for each part of the house `critique/SECOND-DRAFT-*.md` (what was done, what was tried and not good, what its maker would do next) |
| Seen again since, by a software renderer at 800 x 450 | about 80 of the 122 standard views, the rest only in a one-room test studio |
| **Never seen** | anything on a graphics card; frame times; how it moves; most scenes with people in their finished outfits; six of the seven drawings in their final form |
| **Known to be wrong** | see "Open points" |

## Before the first start

1. **Your own worktree, with 4 GB of the 19:**
   ```powershell
   $env:GIT_LFS_SKIP_SMUDGE = '1'
   git fetch origin claude/pensive-noether-k36hkg
   git worktree add -b gemini/black-ninth ..\krator-gemini-black-ninth origin/claude/pensive-noether-k36hkg
   cd ..\krator-gemini-black-ninth
   git lfs pull --include="core/materials/library/**,core/materials/patterns/**,godot/data/characters/**,godot/data/vehicles/**,godot/data/statues/eternian/**,godot/data/props/trade/**,godot/data/stations/eternian_state/**"
   ```
   The last three are the Sanctum's furniture, for its own tests. Everything else stays a pointer; the import complains about each of those once, and the house needs none of them. Python wants `Pillow` and `numpy`.
2. **The outfits' pieces.** 204 files, git-ignored like every garment's; without them those figures do not build and the crowd wears stand-ins. About three minutes (they were made once, on Linux; a second machine has not tried it):
   ```powershell
   cd godot\tools\godot_native_garments
   python black_ninth_native.py
   python patch_native_overlay.py out/z_outlaw_w9_black_ninth_manifest.json
   python outlaw_signature_clips.py
   cd ..\..\..
   ```
   The third line puts back the Abbot's own movements, which the second drops. The other peoples' pieces come from a checkout that has them: `python godot/tools/link_pieces.py --from <checkout>`.
   Afterwards `git status` must be clean but for ignored files; if the character tables changed, say so before committing them.
3. **Import once:** `godot --headless --path godot --import` (in a lane, as every run).
4. **The first load of a zone bakes its bounced light** into Godot's user folder (`sanctum/`), a few seconds a box, 39 boxes. `--rebake` makes it anew; a changed box or mesh does so by itself.
5. `python godot/black_ninth/tools/check.py <a folder for logs> quick`: five checks, all green, or something is missing on your side.

## The work, in this order

### 1. Look at it on the card (half a day)

```powershell
python godot/black_ninth/tools/shoot.py views  D:\bn\v1
python godot/black_ninth/tools/shoot.py people D:\bn\p1
python godot/black_ninth/tools/shoot.py sheet  D:\bn\v1_a.jpg D:\bn\v1 --cols=3 --width=640
```

`shoot.py` (its head says everything) takes the 122 standard views and the 34 scenes with people through the RTX lane, sixteen views to a load, and goes on where it stopped. Then **open every picture**, and walk the way once
yourself, from the road to the crown and down the ninth vat. What a card may show that the software renderer did not:

- **A white sun** in the cavern (`88` to `91`): cured, and proved with the software renderer only. See open point 1.
- **Colour and exposure.** Every lamp was set by numbers read off software pictures. If the whole house is lighter or darker on the card, change one thing for all (the grade in `bn_grade.gd`, or `exp`/`eye` of the zones in
  `bn_plan.gd`), not four hundred lamps.
- **Bounced light.** The volumes are the engine's own; on a card they are baked by another driver. `check.py ... bounce` says whether each room has one.
- **Speed.** Measure it: `sanctum/tools/frame_time.gd` (a table in milliseconds; its head has the call). The gate is the open world's: 50 frames a second, 20 ms, at 1600 x 900 on the owner's RTX 5060 laptop with 8 GB. Heaviest by count: the sleepers (`59`, 9,290 draw calls and 9.4 M triangles), the wardrobe (`55`,
  6,749 and 7.2), the porch looking out (`21`, 6,558 and 14.6), the gate's front (`07`), the lower court on market day (`16`), the library from the south (`42`). `NOTES.md` section 2 has each zone's. The switches to try first: `--fx-off=bn_glass` (four living looking-glasses in the wardrobe, the god's face, the Mouth's
  water: each a second camera), `bn_coarse`, and `CLOTH` in `bn_sim_layer.gd`.

Write what you find into `NOTES.md` section 2, beside the counts of the software renderer that stand there (`shoot.py costs D:\bn\v1` prints the same table from your pictures, and `frame_time.gd` the milliseconds that are missing).

### 2. The open points

1. **The white sun in the Guest's cavern** (`88` to `91`) was in one look of sixteen from the first day on. Its cause was found last: a glow in the thorns' shader that had no bound where four samples a pixel ask for points beside a triangle. 16 of 260 looks before the cure, none of the same 260 after it, all with the
   software renderer. Run the proof once on the card; it puts the old line back in memory and must find suns, then takes the file as it is and must find none:

   ```powershell
   python tools/harness.py lock --desc "black-ninth: white suns" --priority --lane rtx '--' godot --path godot --resolution 640x360 --script res://black_ninth/tools/white_sun.gd
   ```
   If one flashes all the same, the skill's `pitfalls.md` ("a white sun in it") says how to find the shader, and which three questions prove a cause before one names it.
2. **Light thrown back without the white copies (`"once"`).** The engine bakes everything that stands in a room many times over (lamps, stools, jars) twice, the second time chalk white: a greenish milk on polished floors, blacks that are not black (the skill's `light.md`).
   A box with `"once": true` leaves the second out. On now in: the training hall with its armoury and the bonesetter's room (`98` to `101`), the library (`41` to `44`), the garden (`49` to `52`). **Off everywhere else, because each room has to be looked at both ways.** The one-room studio does that in one load:

   ```powershell
   python tools/harness.py lock --desc "black-ninth: studio, the temple" --priority --lane rtx '--' godot --path godot --resolution 1280x720 --script res://black_ninth/tools/studio.gd '--' --views=22,23,24,25,26 "--passes=now;once;once*1.35;once*1.7" --out=D:/bn/studio
   ```
   Each picture says how much of it is black. The milk was light, so a room grows 5 to 25 per cent darker: the pass whose share of black is nearest to today's is the one to take. Then `"once": true` and the new `"energy"` go into the room's `z.call("bounce", ...)`
   (the training hall took 1.35 times, the garden 1.33, the library 1.5), and one picture of it in the whole house settles it. Where it should show most: the temple (`22` to `26`), the passage of
   masks (`27` to `32`), the Mouth (`35` to `38`), the counting house (`45` to `48`), the sleepers (`59` to `62`), the white room (`68` to `70`), the vats (`84` to `86`), the cells (`93` to `97`). The boxes of `under` and `quarters` are made by `Beds.bounced` in `bn_beds.gd`,
   which has to hand the key on first.
3. **These standard views have no picture of the second draft in the whole house** (most were seen in the one-room studio, without neighbours, sky or mirrors). Look at them first: the courts `11` `12` `13` `13b` `16` `19` `20`, and `01` `14` `15` for the mountains behind them, whose light is new; the temple `21` `23` `24` `25` `26`; the Mouth `35` `37` `38` `38b` `40`;
   the outside stair `53` `54` `54b` `54c`; the Abbot's rooms `70b` `71` `72` `73` `74` `76` `76b`; under the house `84b` `86b`; the Guest `89` `90` `91` `92`; the cells `94` `94b` `95`; the course `105` `106` `107` `107b` `108`.
4. **Things to look at with the pictures in hand:**
   - `23`, `24`: the Mouth's white wall shows behind the god's knees now, because the game draws that zone there. If it breaks his outline, hang something dark in that opening.
   - `38b`: a small green glowing rectangle at the left, through the right eye: a stranger takes it for the sign over an emergency exit. It is the kora's green cove, 35 m off, over the head of the doorway beside the god. Hang a cloth or set a board before it there.
   - `76c` and `73`: the nave's roof with its two new gables and the two flat pieces beside the great front, from above.
   - `39`: a small orange spot on the bridge's ceiling; it is one lit panel of the passage's ceiling, seen through the doorway.
   - `54`: a quarter of the picture is black, with one hole of 5 %: the slate roofs under the garden's outside stair. They want an edge of light, not more of it.
   - `55` to `57`, `63`, `43`, `44`: their last light was reckoned from pictures on either side of it and never drawn as it stands (`critique/SECOND-DRAFT-upper-tower.md` 2, `...-lower-tower-and-school.md`).
   - `76c` again: at dawn the goats' fold on the right is a black oval (28 of 255 beside 75); at noon the plain to the south-west is one even brown. `critique/SECOND-DRAFT-outside.md` has both with their numbers.
   - `76c`, `54`: from the crown and from the outside stair's upper landing one looked through the hill, because the course's open yard was not drawn from there. It is now (`JOINTS` in `bn_plan.gd`, the last change of all): `sanctum/tools/open_below.py` finds the gap closed from the crown, and no picture has been taken since. Look that the yard is lit, and what it costs.
   - `89`: the cave's roof along the picture's upper edge is black, because no lamp reaches the rock there (5 % of the picture, over the rule). The lamp that would cure it stands with its numbers in `critique/SECOND-DRAFT-undercroft-quarters-deep.md`, "the next round", 1; it could not be looked at any more.
   - The porch: it lies in no box of bounced light. If its vault is flat on a card, it wants one.
   - The foot of the ninth storey's stair, and the white room's stair behind the ninth, whose landing has a stronger lamp now: no standard view shows either. Walk there.
   - The congregation at the Turning kneels in five ways of its own and not in step (`bn_folk.gd`): written and tested for errors, not seen. `shoot.py people <folder> turning`.
   - `abbot_in_the_great_seat`: aimed anew on paper, never taken.
   - The two men who hum, on their stools in their new robes (`two_who_hum`).
5. **Nobody has heard it.** 72 sounds are made at start-up and measured by a machine (`bn_audio.gd`): the wind in the gorge, the wheel that creaks, twelve sleepers who breathe as one. Listen to each once, at the volume of the others.
6. **The makers' own wishes**, each with its reason and its place: `critique/SECOND-DRAFT-*.md`, under "the next round", and `DELTA.md` section 6. None is needed; the second critic's findings come before them.

### 3. The drawings

`python godot/black_ninth/tools/shoot.py draw D:\bn\draw` makes all seven sheets into `godot/black_ninth/docs/`: the plan's dump, 40-odd cuts taken by the scene's own camera, the triangles, the sheets. `README.md` already shows
`docs/01_tower.jpg`, which does not exist yet. Look at each: a cut that lost its lamps is black, one through a statue shows its inside. `tools/draw_house.py` holds where each cut lies.

### 4. The second critic

A **fresh** agent, with nothing of this conversation, this note, `DELTA.md`, `NOTES.md` or `critique/`:

```powershell
python godot/black_ninth/tools/shoot.py critic D:\bn\critic2 D:\bn\v2 D:\bn\p2
```

makes its folder outside the repository (brief, plan, rubric, pictures, drawings). Its whole task: "Read BRIEF.md in this folder and do what it says." Give it views that were taken after points 1 to 3, all of one round. It
writes `REPORT.md` there. Copy that to `critique/SECOND-REPORT.md`.

Then lay the two reports side by side. What two strangers say without knowing of each other is the building's habit: look for it in every room, not only where they met it.

### 5. One round of cures

By rank; layout before light, light before dressing. Check each finding before you believe it, take the finding and not always the cure, and write beside each what was done or why not (`DELTA.md`, section 2b). Then:

- `check.py <folder> house`, and `sanctum` if anything in `godot/sanctum/` or `godot/krator/` was touched; `faces` and `look` for the zones you changed. **Every round of cures here made new faults**, and these tests had them
  within minutes: a counter nobody could get behind, a hook buried in a frame, a wall drawn inside out.
- the same views again, and `shoot.py pairs <out> D:\bn\v2 D:\bn\v3`: old beside new. A room that got worse goes back.

### 6. The last look, for signs. Then stop

The whole set in sheets of four, once, with a single question: **what would somebody who has never heard of this place take this for?** Whatever is lit, alone and symmetrical is read as a sign. Things that already had to go here:
two posts with a bar whose ends turn up (a torii), a bare post with a crossbar and pierced rails before a dark stair (crosses), pale discs with a boss in a row (eyeballs), stripes in a dome (a circus tent). And the one that must
never come back: **the wheel keeps eight straight spokes that reach the rim, and through it a ninth, a black sword, point up. No hooked, bent or broken spoke, ever.**

No third critic. What is open after that is taste.

### 7. Write it down, and bring it home

- `DELTA.md`: section 2b, the two empty columns of sections 3 and 4, section 6. `NOTES.md`: a row in section 1, the table in section 2, what it taught. `README.md`: the counts (`sanctum/tools/weigh.gd`), if they changed.
- What the skill did not know yet goes into `grand-interiors`, in all three copies (`.claude`, `.agents`, `.codex`; they must stay identical).
- `main` (`d4b0dfd79` of 28 December) is merged in. Its one conflict, `KCharFigure._scene()`, keeps both sides: this house's `mips` goes first, then main's cap of 512 px for crowds. All twelve of the house's tests are green on the merged state (`check.py <folder> house`: walk 182, residents 35, town audit 25). **Not finished on it: the Sanctum's own seven (`check.py <folder> sanctum`). Run them first of all.**
- Commit with `python tools/commit.py -F msg.txt`, explicit paths only, never `.uid` or `.import` files. Report to the owner; the merge into `main` is the integration session's.

## What must stay as it is

**Five things the first critic asked nobody to touch.** Shoot them after every round and lay them beside the old ones.

1. The lower court at dusk (`10`) and its answer from the porch (`21`): the dark ninth lantern on the axis, the empty wet paving, the planet off the axis.
2. The Mouth (`35` to `37`): the grin, the red sixth tooth, the god between the teeth. No prop, no lamp on the face.
3. The veil from the cushions (`64`) and from behind (`65`): the dark round it is right.
4. The half wheel that its own reflection makes whole (`77`): that water stays still.
5. The old man's cell (`74`): put nothing in.

**The laws of the house** (`PLAN.md`): the colour is in the stuff and never in the lamp; black has an edge; eight, and a ninth that is different; the wheel turns against the hand; no English, no Japanese names, no figures made of
boxes; nobody is killed or shown tortured. `sanctum/tools/dark.py <pictures>` measures the second: not more than a fifth of a picture under 12 of 255, no single black box over 3 %. Over it on purpose: 31, 36b, 54c, 64, 65, 71, 72.

**Files in another session's hands.** `HANDOFF-GEMINI-PERF-2026-12-28.md` asks for `godot/krator/sim_crowd.gd`, `godot/krator/character/kchar_figure.gd` and `godot/krator/glb_mips.gd` to be left alone until that work has landed. This branch has changed the first two already
(the near crowd's cloth, the switch for mipmaps and for the lacquer's coat). Change nothing more in them; write down what you would.

**The Sanctum.** The house runs on `godot/sanctum/`'s own files, through seams, and nothing is copied. Whatever you change there must leave the Sanctum's tests and pictures as they were: a new behaviour is an option that is off
unless this house asks for it (`Light.strongest`, `Light.clear_of`, `Kit.coarse_from` and `Kit.apart` are the pattern), and what a script keeps in a static variable is put back in `black_ninth.gd` `_exit_tree`.

## What cost time, so that it need not cost it twice

- **`wait` counts frames, not seconds.** On a card a view needs hundreds, and people thousands: they come into their clothes about two a second. `shoot.py` does so.
- **Which day a picture is taken on matters.** Without `day=` it is day 182, a *Manḍē*. What happens after midnight of the first night is day 183. Who is in a room at an hour is the sim's business, also with `--no-crowd`.
- **The engine lights a mesh by two boxes of bounced light at most, and draws eight in the whole picture.** A box is larger than you write it, unless its sides are a power of two apart. All of that is in the skill's `light.md` and
  proved by `check.py ... bounce`; do not add a box without running it.
- **An ice-blue pool on a polished floor beside a warm lamp** is a burnt cell of that volume, or a repeated part baked in white (open point 2); **a burnt white spot** is the lamp's own mirror image (`sanctum/tools/mirrored.py`
  names the lamp): lower its `spec`.
- **"A light without a lamp"** is mostly honest light whose cause one cannot see from there. `sanctum/tools/whose_light.py` names it from two pixels. Show the lamp, or take the light away.
- **A test that prints FAIL is not always news.** `look` and `lamps` always do: `NOTES.md` section 7 lists what was looked at and accepted. Compare; do not chase it again.
- **`k.put` with a name that is no part makes a whole zone vanish**, `k.sheet` with one row throws an error no compile check finds, and a `PackedVector3Array` taken out of a dictionary with `as` is a copy. After every change to a builder: load
  its zone once headless and look for `SCRIPT ERROR`.
- **Change nothing while a round of pictures is being taken**: half of it would show another house.

## Not to be chased

- "Error loading image ... Error 16" at the start: `sky.moon.week` or `cloth.cotton.coarse` is still an LFS pointer. Harmless.
- `outlaw_bands_props_test`, `skirt_test`, `phase1_pbr_bevel_test`, `godot_native_kits_test` and three of the Sanctum's `things` failed in the container only for files that are not in the repository. With the pieces installed they
  should be green; if one is not, that is news.
- `chkall`-like compile checks call `bn_void.gdshader` bad because it has no uniforms.

## For the owner to decide, not for you

1. **Moving the shared kit.** Two houses now use `godot/sanctum/`'s kit, zone, light and tools. The skill says a second user moves them to `godot/krator/interior/`: some sixty paths. It was left until no branch is open on either house.
2. **Mounting the compound in the open world** at the Dry Hollow (px 1038, 1552; 3,110 m), beside `godot/xanadu/xa_placed_sites_mount.gd`.
3. **Names that are proposed and not canon:** `NOTES.md` section 4.

## Reporting

Say how each picture was made (which card, which size), what was measured and what was only seen, and what you did not get to. A finding you decline is as good as one you cure, if the reason is written beside it.
