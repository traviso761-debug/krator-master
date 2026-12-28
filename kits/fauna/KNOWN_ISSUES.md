# kits/fauna: known issues

`build.py` prints the open ones (`- [ ]`) after every build.

- [x] The GPU verify's `textures-decoded` and small animals' eye checks (2026-11-09). `window._texPending` was a function, always
      truthy, so the harness's `!window._texPending` wait never cleared (every texture had decoded): it is a getter on the live
      count now (kits/motor-vehicles' sheet has the same function and fails the same way). And `_sheet.view` framed a small
      animal from 3.2 of its size, under 1 m away, which the eye check (1 m) fails (bloom glint, wadi swift, rock lizard, hen,
      salt, char and boring beetles, sparkle hummer, lantern fly, homing pigeon: the animals under about 0.6 m): the camera stands at least 1.15 m beyond the animal's bounding radius and the lens
      narrows to keep its size in the frame (`gotoRow` puts the 48 degree lens back; walking straight from a view keeps the narrow one).
- [ ] **The `outlands-natives` group (2026-11-11) is a first pass.** Its eight hexapods share `faWdHex` with the `wild` file's large
      hexapods, told apart by proportions, colour and the `amb` anatomy, not by new parts (the plain grazer, nurser, fog drinker and
      rock grazer read alike from far off); their sizes are set by a `scale` on `faOnAnimal` (`A.S`), the dims measured from the drawn
      builds. Drawn first by biomes/outlandgate; the Outlands' own pages do not draw fauna yet.
- [ ] The Outlands' birds (2026-11-16, Tripo models). The **runner bird** has no wing-fan: `rig/qmodel.py` cuts a walker into
      head, tail and legs only, so its wings ride the torso; the lore's fast run with the wings fanned wants a `wingL`/`wingR` cut
      (the flyer scripts' rule) and a run clip. The **golden bird** was generated standing with its wings raised in a V, and perch
      and walk keep them there (folding a raised wing tears the shoulder open past `tests/test-models.js`'s closure limit); its flap
      is shallow (0.20 / 0.15 rad) for the same reason. Both want a wrist joint, or a skinned wing (PLAN-MESHY.md section 12). The
      **ostrich**'s model is one plumage (the cock): the hen draws the procedural build.
- [ ] Every animal is here (48 species, 2026-10-06), but the builds still draw their own copies (each entry's `source` says
      where): point the biome kits and settlements at the bundle, one build at a time, and check each still reads the same.
- [ ] Wings are rigid: a perched bird's wing is turned back, shortened and rolled down the flank (`flap.sweep`, `foldScale`,
      `roll`), which reads as folded for the kite, swift and dart; the gull's built-in dihedral fights the roll, so it keeps a plain
      sweep. The giant flyers, the flamingo and the canopy darter fold in their shape and fly as a `'fly'` pose build. A wrist
      joint (a `hand` sub-part per wing) would fold every bird the same way.
- [ ] Parts turn rigidly: no skinning, so knees do not move (legs turn at the hip, the bend is built in), and a rigid neck stops
      a horse's or grazer's muzzle about 0.4 m above the ground. The octopod and hexapod walks swing whole legs, so feet slide
      (Mav's spiders plant theirs by IK). A Godot port takes each part as a bone; a skinned version could follow kits/mechs. A model variant can now be skinned (`M.skin`, `rig/pack_skinned.py`: the giant bat), with no Godot import yet.
- [ ] `A.tube` turns its section's 'up' from +y to +z where a curve passes near vertical, which can pinch a leg at a bend; the
      species files build legs from straight segments with joint knobs (`faFmChain`, `faAbLimb`). Its end caps faced inward
      until 2026-10-06 (fixed in the core; some species files close their ends themselves).
- [ ] Hens and ducks walk as bipeds and never flap; a frilled lizard's open frill is a variant, not an animation; no couched
      (kneeling) dromedary pose; a grounded giant bat walks as a biped (its planted wrists do not step).
- [x] Every bird's plumage was the `feather` family with no map. Fixed 2026-10-14: bodies take `feather.plumage` (`feather`), wings
      `feather.flight` (`flight`: the runtime gives a wing part's feathers that family). A Meshy-model variant keeps its baked maps.
- [ ] The goat's long hair is strips and a skirt, not cards with alpha: up close the locks read as ribbons.
- [x] The salamander's markings were vertex colours on 16-sided rings, blocky at close range. Fixed 2026-10-14: the owner's painted
      skins are FULL-colour families (`salEmber`, `salDun`, by variant), mapped triplanar in each part's frame; the belly keeps its
      vertex colour. Without the pack (or `?mat=proc`) the vertex-colour markings show as before.
- [ ] Yields, masses and life figures: the goat's and the farm animals' are plausible real-animal figures; those of the invented
      species are the porting agents' judgement (the sources carry none). The owner may want to set them. The hyperjungle sky
      ray is drawn at the biome's rendered size (span about 19 m), about twice LORE.md's "6-12 m soarers".
- [ ] No ash-plain biome exists yet: the Ash Nomads' staghorn beetle and ash runner are tagged with the nearest keys,
      `swbay` (the volcano) and `crater-drylands` (burnt steppe); the millipede adds `crater-drylands` for its ash herd. Retag
      them when the biome exists. The Zeijani of Dhelv ride the staghorn beetle too, but are not a catalog culture yet, so
      only `ashnomad` is in its `herdedBy` (a note in its `source` names them).
- [ ] The Meshy model variants (giant dragonfly #1, quetzalcoatlus #1, giant bat #1, giant archaeopteryx #1, draught millipede #3, harvester ant #3, staghorn beetle #4, Bowl mantis #1, cattle #4 and #5, pig #3, sheep #3, hen #4, goat #4, horse #4, water buffalo #2, yak #3, bison #3, duck #3, Dalab lizard #4, dog and cat;
      `models/*.json`, `models_pack.py`) are heavy next to the procedural ones: 8.5 to 13 thousand triangles each (the kit's
      budget is 9 000; `data`/`modelData.budget` is 14 000 for them) and about 1 MB of packed geometry and baked maps apiece, so a
      bundle that takes the flyers and crawlers grows by about 6 MB, and one that takes the farm too by about 5 MB more; models are opt-in, `bundle(groups, mdl=True)`. Fine for a few animals a scene; do not herd them. The
      wing and shoulder joints carry duplicated bands of faces so no seam opens (a few hundred triangles each). Their textures
      are Meshy's baked maps, not library sets (the dragonfly's wings are the library's `wing.dragonfly`); a perched wing is a rigid fold (the membrane cannot gather); the bat's and
      quetzal's perched wings are scaled shorter instead. Their sheet-pose builds (`pose: 'fly'`) are not model-driven: the model
      flies by `animate(g, t, 'fly')`. Rebuilding one means re-running `rig/` (read `rig/README.md`: working code from one session, tuned by eye per model); `models_pack.py` only repacks a finished GLB.
- [ ] Every Meshy model but the millipede, dragonfly and hen opens at a join in some clip: the necks when grazing, the shoulders of the flyers, the bellies and leg roots of the horse and ox (`tests/test-models.js`, C4; `PLAN-MESHY.md` section 2). Their numbers are held in `tests/models-waivers.json`. Fixing them means regenerating, since the source GLBs are gone. Rigid parts suit an exoskeleton; a membrane flyer wants skinning: the giant bat's model is skinned since 2026-11-10 (Tripo's rig, `rig/pack_skinned.py`, `PLAN-MESHY.md` section 14) and shuts.
- [ ] A model variant ignores breeds and `pose: 'fly'`, and one model is one colour.
- [ ] The spider family: the tarantula body breaks up seen close, so it is used only small (funnel-web, trapdoor); a long-bodied spider keeps a small flap and sliver behind its rear knee, seen from below at close range; the rear legs' femurs are copies of the pair in front. The riding spider's saddle fits on the abdomen, not the chest, and no real saddle has been tried on it. `spiderlake` is a biome only on `gemini-loom-chasms`. The parked `rig/sources/roach-giant` model does not stand.
- [ ] The Bowl mantis is in the `hyperjungle` file for the builder, so a page that bundles only `desert`, as biomes/sedesert does, does not have it. Its size is this kit's choice, 2.4 m tall. Its strike swings the forelegs up and open; it could reach further forward.
- [ ] The Meshy staghorn's generated body stands nose up; the rig levels it (spec `level`) and a saddle was tried on a stand-in rider, not a real one. Its texture is 251 px/m.
- [ ] The five new mounts (`riders`, 2026-10-19) are the kit's choices where the lore is silent: the riding tiger (only the tribe's
      name), the raptor's size (the lore says velociraptor), the jungle mammoth (thin-haired, for the heat), every yield, life figure
      and temperament. Their legs turn rigidly at the hip like every animal's here, so a walking mammoth or threehorn lifts its feet
      by turning, not by bending; the mammoth's hair is strips, which read as a fringe up close. No Meshy model variants.
- [ ] The giant land crab as the Land-Crab tribe's mount (2026-12-01) is the kit's choice where the lore says only "crab-riders":
      the `riding` breed's size (x1.35: 2 m long, 2.9 m across the legs, 440 kg), the seat on the carapace's crown and the reins at the eye
      stalks. No saddle has been tried on it, and the Meshy variant (#1) draws at the wild crab's size for either breed. It keeps
      its wild temperament (aggressive) and is not domestic, so the kit's lands still place it wild on the Ring Sea's shores.
