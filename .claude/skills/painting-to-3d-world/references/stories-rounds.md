# Build stories: rounds of parallel work

## 5v. Fourteen sessions on one integration branch: the settlement-kits round (2026-11-09/10)

The owner asked where the settlement kits stood, then for every planned phase to be finished in one go: Yeti Y5/Y6, Pylon,
Talia (with the governor's palace), Eternian and Zeijani close-outs, the Construction kit, the Beast Riders' faithful port,
own sheets for the six culture kits moved out of settlements, then the cross-kit features (one key map and walk mode,
interiors in core/engine, doors and glass) and every parked ride-along. Mid-round the owner added Highlands and Xanadu
interiors with working doors, the Hall of the Republic as a parliament with a blueprint, the Roketstad fortress as the
military HQ and the First Citizen's residence, a generic tent set for camps and caravans, the Pleasure Domes from reference
images (black and white, "almost psychedelic in their intricacy, dream-like in their omnipresence and enormity"; the
citadel's black over white, the Bay's white over black), the rest of Erewhon's citadel in Moorish and Mughal style from five
more references, Xanadu's gardens kept inside their lots, and the Golden Way as a descending court down an 18 m step.

How it ran: 14 local agents in worktrees, stopped on a usage limit and committed as WIP; then 15 cloud sessions (one per
workstream, plus a triage, a single Xanadu/Erewhon rebuild and an all-builds rebuild), merged by a coordinator into one
branch, with scheduled check-ins. Texture prompts were written for every gap and the owner delivered a set the next day.

What it taught (the rules are in SKILL.md's short rules and checks under 5v; the coordination in `subagent-briefs.md`):
- Most "failures" in a cloud container were Git LFS pointers or pre-existing; running the suite on the merge base first and
  pulling LFS first saved most of the triage.
- Checks that read a page variable not on `window` had never run; once they did, they found real faults (370 floors).
- The walk audit, not screenshots, found every sealed room, mis-laid stair and cut-off door; planning big buildings as room
  data first made it cheap to run in node.
- A footprint is a contract only when measured: one headless test found 56 defs past their lots.
- Heavy pages (Erewhon ~4.4 GB) set the pace: one at a time, resumable queues, one rebuild after all sessions merge.

## 5w. Sixty sessions asked what went wrong: the biome rebuild round's survey (2026-11-02 to 11-11)

The largest coordinated run of the project: one coordinating session started some 65 sessions (biome stations, core
modules, kits, plans, merges, texture intakes, two integration passes, a cloud GPU lane) over nine days. At the end the
owner asked every child and grandchild, one at a time, for its pitfalls (symptom, then cause) and its tips. 57 answered.
What follows is their answers merged by theme; each line names the session that hit it. The raw answers are kept in the
coordinator's notes; the lessons several sessions hit are now check requests (CORE-IMPROVEMENTS "Survey of 2026-11-11").

**The one that bit everyone: "GPU" verifies that ran in SwiftShader.** A lane lock (`harness.py lock --lane auto`) alone
renders in SwiftShader; only `KRATOR_GL=gpu` puts the page on the card. Seven sessions found it the hard way: 268 "program
not valid" errors on an untouched station (swhighlands), spurious shader-link errors blamed on the Arc (abyssal savannah),
a subagent's "GPU verify" that never was (rift Hearths), a 10-minute run with no shot. The proof is the log's
`gpu-renderer` line naming ANGLE/Arc/RTX. The converse also holds: SwiftShader fails some shaders the GPU links (an item
sheet blanked a third of its cells: core-verify), and loses its GL context on 17 M-triangle pages with an error that looks
like a shader bug (`reading 'trim'` in acquireProgram: pinnacle-perf). Judge shaders on the GPU; use SwiftShader for
counts, probes and syntax, where it needs no lock.

**Fresh worktrees are pointer farms.** Every builder hit Git LFS pointers, and not only its own: a page reads other kits'
`tex/` packs in place (Locus reads motor-vehicles, Longsong oidong, nwouterwall yeti, a rim station four neighbours), and
node tests require other builds' `dist/` (`isle-city.plan.js`, `interiors-core.js`: "Unexpected identifier 'https'").
`tools/build.py` refuses one pointer at a time; a plain `build.py` packs them silently (pages 2-5 MB smaller, textures
that decode as "version https://git-lfs": abyssal savannah, core-verify). Pull everything once, up front:
`git lfs pull --include="biomes/*/tex/*,kits/*/tex/*,settlements/*/tex/*,core/**/tex/**,**/dist/*.js"`; `git lfs checkout`
restores from the local store with no network (cloud lane, ancient transit). `check_assembly` and verify cannot see a page
that is still a pointer, so a committed page can fail assembly for weeks unseen (karst-sites). Merging with
`GIT_LFS_SKIP_SMUDGE=1` in a worktree you build in commits pointers as pages (integration 1).

**Build through `tools/build.py`, and docs are build inputs.** A kit's own `build.py` does not write `build-inputs.json`,
so `check_stale` then flags the page (five sessions). Builds record `KNOWN_ISSUES.md` and `PORT.md` (they print the
open-item count), and core folders whose file list they hash (`core/water/`, `core/atmos/`, `tools/`): edit docs before the
final build, put opt-in fragments and their tests in `fx/`, `ext/` or `geyser/` (core-plan-features), and expect `tools/`
additions to flag eight builds. A tex pack is read by other builds too: run `check_stale` straight after `pack.py`
(textures-1110). Run `tools/reach.py <file>` before editing anything shared (one line in core reached 52 build commands and
90 pages: core-fixes). Rebuilding a page to prove a fix also drags in every stale shared change since its last build (Locus
+170 KB): diff its byte delta against its siblings' and restore what is not yours (core-tools, core-fixes). A baseline
`--update` that reports an unchanged size means the page was built before your edit (nsemiarid).

**A committed page proves nothing about src/.** Three committed pages passed `--assert` on the GPU and failed the attach
audit once rebuilt, because they predate the guard (core-verify). Verify the untouched checkout first so you know which
failures are yours (valley robots: the mechs kit had been failing for days while its KNOWN_ISSUES said it passed); to tell
your regression from drift, verify the committed page beside the new one (`git show HEAD:page | git lfs smudge`).

**The ground as drawn, not as defined.** The cause of the most visible bugs: cameras under the drawn mesh though above
`terrainH` (Copper Glacier), river ribbons that z-fight because 16 m cells bridge an 11 m channel (nwlowlands' "flickering
ponds"; fixed with 2 m strips whose seams lie on the coarse neighbour's lines), trees on a basalt step whose cell slope is
1.0 while `terrainH` says 0.25 (scablands NW), caves whose floor follows the centre of a sloped pocket (crystal cavern),
plants that hang 6-30 m off KSTACKS walls placed from the record (Korona), crowns placed by a profile's band extent (the
valley). Audit against `drawnH` (strip cells, else the PlaneGeometry's triangles), stand cameras on drawn triangles, and seat
anything hung on rock by rays at the drawn mesh, bucketed (whole-mesh raycasts tripled a build: the valley, Korona).

**Shaders on r128.** The 16-texture-unit ceiling makes a ground vanish with no error (ANGLE on the Arc fails even AT 16:
ebadlands). Hidden costs: KHORIZON 2, the rain cover 1, the shadow map 1 the moment `shadowMap.enabled` is set; a sampler3D
that moves from vertex to fragment stage when a ground becomes MeshStandard (crystal cavern). Count with a dry-run
`onBeforeCompile` (`samplersOf`, which overcounts on ringisles: integration 1), or read `gl.getShaderSource` of the failing
program. Other traps reported: a KHOOK head with no trailing newline (Throne); two `KGROUND.hook` calls replace each other;
hooks that run twice on cloned materials ("Vertex shader is not compiled": the valley; a KHOOK fix is owed); a strict anchor
that throws inside render and kills the page (core-shader); Lambert grounds get no `cameraPosition` in r128 (relief and
distance fades measure from the origin: Throne, Korona, core-ground; 17 of 20 grounds are Lambert); `scene.fog = null` breaks
every fog-reading material (thin it instead: core-verify); `patch` is reserved in GLSL ES 3.0 (valley effects); a negative
datum spliced as `'-'+n` makes `p.y--1278` (every geyser plume silent: isle demo); implicit-gradient texture reads beside
`discard` drew the sea black over land on ANGLE only (swlowlands); an odd-width one-byte DataTexture shears unless
`unpackAlignment = 1` (core-fixes); library cards want `flipY:false` and their near-black transparent texels fringe in
mipmaps (the valley); log-depth renderers need the logdepthbuf chunks in a custom impostor shader (pinnacle-perf).

**Flora placement.** Read the attach audit's `byItem` and `worst[].at` before fixing anything: a fix aimed at the
handoff's guess moved 2,291 floaters to 2,288 (core-biome); a trace pinning every floater to its nearest tree record split
34k into five causes (core-foliage-attach). Far tiers with no boughs keep clumps where the boughs were: `BIO.holdTo`. The
LOD spine decides cost more than density (23k trees were 46.8 M triangles because spine points covered the map: scablands
NW); count `BIO.stats[cls].tris` in the browser before a long verify. A new species or texture added mid-kit shifts every
later `rng()` draw: define it last, draw its marks from `KRAND.hash` (nsemiarid). Multi-piece clumps need each tuft at its
own height on steep ground (ribbon fix). Obstacles do not stop every pass (a kit's offspring tested only `BIO.mask`: strand
hulks), and one circle round an 80 m hull clears 40 m of flora (use a row). A host `BIO.init({mask})` replaces the core water
mask unless it writes the water term itself (2,996 plants under water: ebadlands). Borrowed (kin) species bring their own
faults and their own density: audit each in the receiving page, space them at 40-60 m cells, give heroes only near the spine.
Mask checks run on every child offset, not only the root (oidong's road).

**Stations and kits read in place.** The pattern that worked everywhere: `station.json` "base" (base station first),
"core" (extra core fragments), "kin" (a neighbour's 50/55 in its own registry), "families" packed into that page only,
`INHERIT` to stand on another station's ground, host hooks inert when unset so station 1's bytes stay put. Load order is
alphabetical and `-` sorts before letters (`45-host-stage.js` before `45a-...`): name a stage's deps below it, read
later-defined exports lazily, and wrap a kit export only after the fragment that defines it has run (scablands NW).
`BIO.kitEnd` switches calls to the owning kit's registry (wouterwall). A page that lists core/biome by hand falls behind the
kits: list `31b-core-leafset.js` (four sessions hit `BIO.leafOn` missing) and take the metropolis set (10, 20, 30, 31b, 34,
40) even for a page with no flora. Partner fragments (core/water 50 needs 51) go in `tools/fragment_needs.json`.

**Objects, rigs and ruins.** Prove geometry in node before the browser: the mechs, extraplanar, metropolis and transit
sessions each found every geometry bug there in seconds (load core and the bundle in a `vm` with `three.min.js`, copy the
verify's asserts). Do the reach arithmetic for legs before drawing (D/(L1+L2) 0.8-0.9). A ruin "cut" from the index keeps
the whole tower's bounds: compact the kept triangles (metropolis overgrowth); zero-scale instances still cost triangles:
pack and set `count` (metropolis). Damage gets its own seeded generator so intact and ruined builds of a seed stay the same
object (ancient vehicles). Rotate a wreck about its contact line. A shader table sized 16 while the materials list had 20
sampled off the atlas and passed verify (ancient vehicles). Stand decorations 6 mm proud (the 4 mm z-fight audit), never
two differently coloured boxes on one face plane (valley robots). Wind every triangle outward and prove the mesh closed
with an edge count (crystal cavern; KSPELEO wound its dress inward for weeks: core-fixes). Pick one yaw convention per build
and test it on a slab, not a round family: three's `rotation.y` maps local x to (cos, -sin) (two valley sessions).

**The scale model and plans.** Mixed frames cost the most: 5.1 pixels and old 4.2x pixels (+272, +330) sit side by side
unmarked in plans, region exports, the artifact database and tests; points double-shifted put a settlement on a 9.4 km
airless rim (scale-model edits, outpost registry, karst, Godstep, Tiers). Store `{map version, px, py}` on every record and
check a pixel against a known place (Voth 742,1018 on 5.1). Survey the drawn heights, never a sculpt's comments (Godstep's
steps sit 400-500 m above their docstrings); sculpts fade near their polygon's edge; stale records survive a re-sculpt
(a drained "lake"); some lakes sit above their own rim; th/tl of -90 means airless, not cold; 2 km cells smear a scarp into a
ramp; a route search inside a small box hugs its edge. The survey recipe (page.load once, cached to `.npz`, run in the
background): class table, height bands, a flat-ground histogram, profiles along and across the sculpt's axis, a spill
search, and a site table (px, height, pressure 1.6 exp(-h/8000), rain, class, temperatures, owners) in the plan. Use the
repo's constants (g 7.4, dry adiabat 7.4 K/km), give physics Earth precedents, put a dated settled-decisions block and
numbered owner questions in the plan, list rejected ideas with the kit that owns each, and grep every plan for a vent or
pixel before claiming it.

**Checks and tests.** Every new check gets a negative that must fail, and the negative is re-read: several were written
backwards (core-additions, valley effects). A local `ok` predicate shadowed the harness's `ok` and a test kept printing
"all 26 passed" while checking nothing (valley wrecks). A check that measures nothing passes: a shorter draw reach emptied
`S.missing` (pinnacle-perf); a fill check sized for station 0 failed a perfect station. Prove "nothing moved" before
touching shared code: hash shader text, records and node-test output before and after (core-additions, karst, core-ground).
A new rule that turns pages red usually found real faults (a creek rising 19 m downstream: core-water).

**Performance.** Count triangles per prototype before guessing: the Pinnacle region's "1 fps" was a thorn hedge (12.7 M of
17.8 M triangles), not the flora, and the frame rate was 60 on the RTX and 15-18 on the Arc. One 3 km mesh per family culls
nothing (transit: chunk at 400 m). Compare before and after inside one GPU lock (other sessions swing timings 2x). Profile a
slow build (CDP Profiler): linear scans over craters took 90 s of a 329 s boot (the valley). Ablate by mesh kind and pixel
ratio to find a fill-bound shader. The heap sampler misses typed arrays: census geometry bytes by owner (a finished builder's
arrays held 400 MB through a closure). A renderer that dies or stalls is usually V8's 4 GB limit (event 1000, 0xe0000008),
not the GPU (core-crashes); `--max-old-space-size=1400` reproduces it deterministically.

**The GPU queue.** Two lanes for 10-20 sessions was the round's bottleneck: queues of 6-22 jobs, waits of hours. Run
everything that takes seconds first (node tests, build, audit_port, make_index, check_source, check_assembly), then an
SwiftShader probe per page, then `--assert` once, then `--all-views`. Queue with `KRATOR_GPU_LOCK_TIMEOUT=7200` in the
background, with your own watchdog; never take the lock in a shell; `harness.py lanes` is the status command (`lock
--status` queues a job); a stale heartbeat is not a hung job (check its output folder); a dead holder's lock is taken over by
the next harness. Wrap every page eval in a timeout, one lock per page. An app restart kills every verify child (code
0xC0000142 in 0 s: rerun, not a failure). A rented cloud GPU adds lanes, not speed (twice the local wall time over SSH), and
its browser flags must be proved on a real page (cloud lane).

**Windows, PowerShell and edits.** Nine sessions lost a commit to `git commit -F -` or `-m` with a here-string (the message
becomes pathspecs): write the message to a file. Eight lost an edit to heredoc backslashes: use the Edit tool or a script
file. Also: PowerShell 5.1 `Set-Content -Encoding utf8` adds a BOM (one reached a commit subject), `Get-Content` reads
BOM-less UTF-8 as ANSI (mojibake merged once), `*>` writes UTF-16, `-like` treats a backtick as an escape, piping a writer
into `Select-Object -First N` kills it mid-write, `python -I` drops the script's folder from `sys.path`, cp1252 stdout
crashes on tongue words (`PYTHONIOENCODING=utf-8`), `test_all.py --help` runs the whole suite (`--list` lists it), and
apostrophes in check or view names break single-quoted JS (colons in view names fail `check_views`). `git checkout <branch>
-- <files>` stages them.

**The in-app browser.** Fast for looks and probes (a temporary `launch.json` static server, reverted before commit;
`_api.hostChecks()` from a `setTimeout`, read later), but a hidden pane runs no frames: 0x0 canvas, NaN aspect, throttled
timers, stale `readPixels`, a lazy stage that never builds. Bring it to the front, or take shots from the harness.

**Working with the owner.** Show the sheet early with a state switch and three seeds per row (five rounds of feedback in a
sitting: ancient vehicles); the owner's reference images were a livery brief, not a shape brief (valley robots); when a
problem has an industry answer (road junctions: the kerb-line method of city builders), survey it before writing geometry
(transit); ask whose records a registry holds before designing it (an "outpost" is the player's, never an NPC's).

**Owed from the survey** (reported, not yet fixed): KHOOK clones re-running layers; `43-core-ground.js` should read
`kEye`; `kits/fauna/src/90-sheet.js:147` sets `_texPending` to a function (the harness waits forever); `BIO.alphaTex`
readback without `willReadFrequently` (~1 s a card); library-card mipmap fringes; KKARST duplicate sink ids across branch
levels; `samplersOf` overcounting; 19 biome `build.py` files writing CRLF pages; `check_source` not scanning kits'
top-level files; hyperjungle's two harvest-wood phrases failing `test-hamlet.js`; the ISK error loop (one GL error becomes
hundreds of nested lines).

## 5x. Thirty-five more sessions asked: pitfalls, tips and unfixed bugs (2026-11-11 to 11-15)

The second survey. It covers the underground round (Dhelv's camera, cave light, the Line, riding, Loj Twenny, Wildcat and the
pueblos, Tungang and the Fellgangs), Kimr (the Hall of Heroes, the Labyrinth Mesas, the culture), Strongbow, Qiblai and
`KCITY.squares`, Voth's map surgery and towns on core/world, the open world's fauna plan and the Ancient network, Integration 2
and its fork, the harness, characters, fauna rigs, textures and audio. The owner asked each session for its pitfalls, its tips
and **the bugs it found and did not fix**; 34 answered, and the coordinator added two findings of its own. Merged by theme,
leaving out what the skill and 5w already say; each line names the sessions that hit it. Lessons two or more sessions hit are
check requests (CORE-IMPROVEMENTS "Survey of 2026-11-15", items 33-52); every unfixed bug is in `BUGS-2026-11-15.md` at the
repo root, with a fix-first list.

**A guard catches the case that prompted it, and a fallback hides the rest** (fourteen sessions and both coordinator
findings). The owner reported the eastern highlands' (`biomes/ehighlands`) beech leaves badly cut, fir sprigs off their twigs
and a fumarole transparency fault; the guards passed all three. `cardWhy` (`core/biome/20-core-kit.js`) refuses a sheet of
many plants with no cell, but not one plant cut into cells (the beech's `card.broadleaf`: plants 1, anchor center,
`sheet: geometry`, `BIO.geo.cells` n:3); the attach audit's tolerance, `.6*size+.5` (about 1.1 m), passes a sprig whose stem
misses its twig; nothing checks transparency. The open world drew 17 of its 33 biome overlays in the desert palette (12 of 13
in xanadu-oidong-highrift; SW Bay in terracotta: voth-v2), because `core/world/41-world-fields.js` looks names up in a
17-name `BIOME_STYLE` with `||'desert'`. The same shape elsewhere: the attach audit samples an instanced rod at 2 m points,
so a bloom 0.1 m from a rod reads 0.85 m off and fails the Labyrinth (three Kimr and bloom sessions) while the sprigs pass;
`shader-programs` reads only `KHOOK.renderers`, so a page with no KHOOK passes with programs that never linked, and
`SHADER_IGNORE` hides every real context loss (harness); `FAUNALANDS` names three keys the kit registers under other names
and places none (fauna plan); `FOREIGN.place` returns null for two of Voth's six embassies with no error (Integration 2
fork); every `window.CITY` target is labelled 'erewhon' (Qiblai); a FORBID list matched as substrings tripped on a comment's
"FOOTBRIDGES" and a shared negative still passed (the Line); a negative picked by a regex on check names hit another check
(isle sim); a river check assumed the model's straight chords (core-world-smooth); a pit check passed beside a hole
(voth-v1); a new report kind put in `report.missing` failed two other builds' bakes (interiors fix). Give every table lookup a
loud miss (a list on `window` the verify asserts empty), every guard a second negative from a sibling case, and every
tolerance the unit of the fault (stem to twig, not the card's size).

**Measure before fixing the brief's suspect** (five sessions). Fixing the blooms the brief blamed took the Labyrinth from 92
floaters to 90; the audit's `tol` of 0.57 meant a 0.12 m bloom, the grass tree's spike (hold-blooms). A shoulder "fix" whose
negative control still passed proved the shoulder innocent; the sawtooth was the fill envelope (ancient network). A measured
"black leaf" came from a premultiplied 2D canvas; the pack and WebGL were fine (library cards). Hours on a near-black
material that was a 1x1 drawing buffer and a view facing away from the sun (Kimr arcology). Probe first, on one lane without
`--assert`: `verify.py <page> --eval "<fn>" --out <scratch>`; on Dhelv `C.sdf` costs 0.03 ms and `C.ceilingAt` 1-1.5 ms,
which chose the camera's method (underground camera).

**Stale bases report fixed bugs.** Four sessions reported Dhelv, Locus, Mungo, Verge, Voth, Roketstad and Girder's hero
page broken "on main" (stemClump's `bk`, `BIO.animMat`, `BIO.phaseAnimMat`, `BIO.fung`, `KratorSky`, `wkSupport`). All were
fixed on origin/main by 2026-11-11 (e8df733d3; the builds' core lists; the hero page archived): their branches came from
2009202c8, 0908aee8d or a local `main` (b446e8593) that origin/main had passed. Four more started 14 and 39 commits behind,
or without the branch they built on (harness, fauna plan, kimr-pueblo, hold-blooms). `git fetch`, cut from `origin/<branch>`
(a worktree starts on its own branch), check `git rev-list --count HEAD..origin/main`, and check a "broken on main" page on
origin/main's tip before reporting it.

**Opt-in is a new file, and a new file can still reach** (ten sessions). An edit to `core/host/90-host-camera.js` reaches 408
pages; a preset in `39b-core-speleo.js` or vocab rows in `core/tags/52` reach every page carrying them. A new file is opt-in
only where no build reads its folder whole: Locus reads `core/minimap/`, Dhelv and the Scyvoi-engine kits `core/shader/`, five
builds glob `core/simulation/77-sim-*.js`, and every build importing `core/host/host.py` records `core/host/`'s listing, so one
new host file read 87-88 builds STALE with no page changed (underground camera, riding). Use the module's own folder, a
subfolder (`core/walk/frame/`, `core/simulation/ride/`, `core/minimap/decks/`) or a new top-level `core/` folder, and
`tools/reach.py <file>` must say 0. What worked: a sibling that sorts after (`39b2-`), `station.json` `"sky": true`, a
two-stage target (a `[G data]` plan and a draw file, called last behind `typeof`), a self-contained `NN-city-*.js` that makes
KCITY if absent, a fragment wrapping WORLD's public calls (replace `W.water` too: it calls 41's local `riverWater`). Prove
"nothing moved" by sampling (33,538 `WORLD.H` samples identical) or by hashing page state in iframes (the Line). Names sort
with `-` before letters: a host file named `99b-` loaded after `</body>`, with no error.

**`check_stale` cries wolf** (ten sessions). On every fresh worktree: kits/port UNRECORDED (its pages are pointers) and
kits/motor-vehicles STALE (its listing, since 2009202c8); a listing input after any new file; a one-word docstring in
`transit_bundle.py` (DOCS-ONLY reads no `.py`); pages built by a plain `build.py`. Real staleness hides among them: comments
changed after the build (core-world-smooth: lints first, build last). Run `test_all --no-build` on the untouched tree into a
file and diff the FAIL lines after (12 failed on a fresh worktree for checkout reasons: harness).

**LFS pointers, again** (seventeen sessions). 5w's one-pull rule did not stick: sessions met pointers one folder at a time
(`tools/build.py` exit 3 per folder), and some builds pack them silently: kits/ancients wrote a corrupt
`dist/ancients.tex.ancients.js` (Kimr arcology), the Labyrinth 9 KB sidecars (kimr-pueblo), Parabola black surfaces. In
`textures-decoded`, "dmVyc2lvbiBodHRwc" is base64 for "version https". No refusal covers run-time `dist/kchar/*.js`
(Longsong: "Unexpected identifier 'https'"), `kits/fauna/dist/krator-fauna.js`, `dist/isle-city.plan.js` (not committed:
build the isle demo) or library sets `pack.py` reads past `lib` (roof.shingle). `python3 tools/lfs_needs.py <build> --pull` is
the first command; `git lfs checkout <dirs>` restores merged pointers from the shared store offline (riding); the main
checkout's `.git/lfs/objects/<oid[:2]>/<oid[2:4]>/<oid>` reads any committed pack or page without a pull (library cards);
`GIT_LFS_SKIP_SMUDGE=1 git worktree add` takes a minute where a full add ran past 25 (texture delivery).

**The drawn ground, and floors underground** (eight sessions). A sawtooth through the Ancient way that `terrainH` checks
passed (ancient network: `NT_meshH` copies 47-host-land's triangles). core/host's walker takes `ground(x,z)` as a floor and
stands on the highest floor: F in a Dhelv tunnel stood on the surface, and from a tunnel under a town you land in the town
(underground camera); a double-click pin marched to the fallback depth, -60 m (Loj Twenny: `o.pick` through the cavern sdf
via `KHOST.solidFrom`); at 2 fps the 0.9 m step passed a 0.15 m wall (riding: a swept step in its own fragment); a ride
floor ending at x 1.6 with doors at 1.75 dropped the walker under the car (riding); a box touching the feet blocks (Strongbow:
end walls 0.1 m short). Decks stand 1.6 m above the node y (Strongbow), KSTACKS tops are chamfered 1.5-3 m in (read
`KSTACKS.ring` at top-0.3: kimr-pueblo), root masks refuse rock>.6 or slope>.7 (Kimr arcology). Underground a shadowless
DirectionalLight lights through rock: put the sun out within ~15 m, daylight through spots at openings, a well's share
(r/12)^2, and assert per-view luma read back in `_api` (cave light).

**Sealed bundles and shared names** (eight sessions). core/city's `var clamp` and `segDist(p,a,b)` against the Ancients
kit's (Strongbow: seal core/city in a closure); `TAU/clamp/lerp/fbm` owned by Ancients `10-core.js` (Kimr arcology); a
parameter `P` shadowing core/engine's palette `P(k)`, "P is not a function" (Wildcat, Kimr culture: alias it, `fgWcPal`,
`kmPal`); `uniform float uWind` in the engine's cloth against the sky host's `vec2 uWind`, and a bundle's `reportErr` looping
through `10-core.js`'s `console.error` wrapper (kimr-pueblo: SUBST, and the bundle's own `console`); `globalThis.KCITY` read
before the closure returned, and a sealed core finding BIO on `root` (Qiblai: set it inside after `10-city-core`; run on
`Object.create(window)` with a getter); biome kits' top-level `PAL`, `SP`, `T3` (one inner closure per kit); `tungang_bundle`
exporting KMAT beside core/materials/record (Loj Twenny); a sealed `_texPending = 0` wiping the host's count (Tungang: list
every global a sealed fragment writes). `check_assembly` calls the writes a Proxy window swallows CLASH (`onerror`,
`_projectFire`, `_registered`): add one baseline key, never `--write-baseline` in a pointer worktree. `Material.clone()`
drops `onBeforeCompile` and `customProgramCacheKey` (Wildcat).

**The in-app browser pane** (thirteen sessions). Shots lag a frame after `setView` (four sessions: take two, or load each
view by `?view=`); a hidden pane has a 0x0 window and a 1x1 drawing buffer (`renderer.setSize(800,600,false)` before pixel
probes), and core/lod switches every chunk off there (`?lod=0`: Theodiga); the HTTP cache serves the old page (`?v=N`, then
find the new code in `document.scripts`: Parabola); long builds time out `javascript_tool` (Qiblai); the preview list comes
from the MAIN checkout's `.claude/launch.json`, and file:// pages get no page tools (fauna rigs, library cards); a heavy page
pins the CPU, and a 6,000-piece sheet left open beside a GPU verify ran Windows out of memory (Wildcat, Menagerie): close the
pane first. It still caught what verify passed: the Ancients sky's black band (`pow(h,.55)` on a negative `h` in
`kits/ancients/src/90-scene.js`, patched only by the Pile and Parabola; copy a builder's whole preamble), cyclopean facing
that read as brick (Kimr culture).

**Dark surfaces are arithmetic** (four sessions). A dark palette times a darkened library texture (`keep`, `mean` in
`materials.json`) gave black turf roofs (Tungang: keep 0.2, mean 0.6, as Yeti); `kput` at HSL lightness 0.2 multiplies the
kit's green map to black (Strongbow: 0.4-0.6); a ruin palette toned for the sheet's lights, seen from a view facing away
from the sun (Kimr arcology); Krator's noon sun is in the north and the Ancients kit's in the south-west, so a north-facing
build renders its face in shadow (Parabola). Judge a surface in a GPU shot, knowing where the sun is.

**The sim's units** (five sessions). `SIM.needs` and `SIM.items` take `secPerMinute` = day s/min x timeScale 6, or every
meal hour is spent walking (Loj Twenny: a hunger spiral by day 12); `SIM.populate` can house six children alone; a strike
holds only recipes, so a recipe-less workshop strikes and nothing stops (Loj Twenny). `KRAND.hash` floors its arguments, so a
string id is 0 and every band chose alike (sim S4-S7: `KRAND.child`, `KCAMP.hashOf`), and it folds seed XOR the first value,
so nearby seeds correlate (the Line). A meal is two foods: buying by stock share starved a town beside a full granary (the
balanced basket, maxShare 0.5); 0.003 a night of spoil eats two thirds of a granary a year (0.0005); one hop sloshed 200,000
grain each way (`expect` = the net deficit beyond the hop: riding); a site gives only the recipe's out goods, not byproducts
(isle sim); `(m%1440)/60` floors 492 to 491 (+1e-7 in tests). Trace one role's meters hourly over two days in a scratch node
script before tuning a rate; run crises in a child process (SIM is one per process).

**Shells and processes.** The 5w rules failed again: eight sessions lost a commit to `git commit -F -` or `-m @'...'@`
(`tools/commit.py -F msg.txt` exists), ten an edit to heredoc escapes (a raw 0x08 backspace in a regex in
`check_core_use.py`; apostrophes lost in JS strings four times on the Line; `read` without `-r` ate a path). New: `TaskStop`
stops the wrapper, not its python, node or git children, which went on verifying stale bytes or held `index.lock` (four
sessions: find them by parent PID, `taskkill /T`); editing a bash script while it runs corrupts the run; a shell `timeout` on
`harness.py lock` kills the queued waiter; a verify piped through `grep` exits 0 on a run that died (Theodiga); two builds of
one folder at once fail on a tex file, and OSError 22, MemoryError or WebP "encoding error 1" on a loaded machine (a 4.4 GB
LFS push, other sessions' Chrome) passed on a retry (seven sessions). PowerShell 5.1: `"$_:"` is a parse error (`"${_}:"`),
an empty `""` argument is dropped, backticks vanish from `Add-Content` strings, here-strings mangle regexes. Node's
`JSON.stringify` puts integer-like keys first (a 1,370-line diff: edit key-ordered JSON from Python). A small Python driver
writing each step to its own file survived app crashes (Wildcat).

**Integration** (Integration 2 and its fork, core-world-smooth, kimr-pueblo). Map containment first (`merge-base
--is-ancestor` between tips, overlapping `diff --name-only`): four branches sat inside loj-twenny, and Kimr's core/pueblo was a
byte copy of Wildcat's first commit. `git checkout --ours` plus `git add` on LFS files whose rule came from the other side
rewrote raw blobs as pointers (read `git diff --cached HEAD --stat`); "ours" on `PORT-BASELINE.json` dropped the other side's
entries (re-take theirs where the page's blob equals theirs, in the working tree); in a combined diff HEAD's lines start " +",
so `grep -v '^ '` hides them; branches cut from an old main bring back moved files and old LFS rules. `tools/build.py --all`
built only each kit's default page, so about 100 station pages were never rebuilt until test_all's `extra_builds`
(`tools/build.py biomes/labyrinth` builds station 1 only: kimr-pueblo). test_all has no resume and dies on a traceback: a
cp1252 console printing the hamlet test's names, the 1800 s step timeout under shared CPU (5,855 s, then passed). Pick the
verify list from `port_baseline.py` CHANGED/NEW; never rebuild during a big push; section numbers in PROMPTS-NEEDED.md and
plans collide on every merge (assign them in the brief: Tungang); a push approved only through a peer session is refused.

**Characters and garments** (two sessions). A comparison page must carry the kit entries of the pieces it draws, and a
hard-linked page follows later rebuilds; assert the piece count (276) before comparing hashes, and compare geometry hashes,
not GLB bytes; an audit that will not repeat has a page clock, carried cloth state or hips left where the clip ended; a
set-wide regression was six outfits changed in `peoples.json`; name-matched rules misfire ("band" in "bandana": roles on Part).
Check every paint-on-paint pair for contrast (a rust-pink number on orange vanished); a back motif straddles the torso tube's
seam (u=0 at the spine); `hang_side=core.CROTCH+0.05` stops trousers showing at the hips; shoot fronts in clip 'none' with
the camera height per body (character clipping, Tungang outfits).

**Fauna rigs** (two sessions). An auto-rig is not mirror-symmetric (Tripo's bat: one membrane off the forearm, the other off a
spare upper-arm bone): print every bone's parent, head and tail per side; search a fold pose by coordinate descent on edge
stretch (p99 3.7 to 2.0 in a minute); swing a slanted leg about (x cross hip-to-foot), measured on the skinned mesh; pitch an
upright rig's root in flight; three.js reads `: . / [ ]` in node names as track paths. Gate on the CPU first
(`tests/test-models.js`). Plan wildlife on `FAUNALANDS` and `KratorFauna.entry(key)` (schedule, flee distance, yields and
life are there) rather than a new placer (fauna rigs, fauna plan).

**Textures, prompts and audio** (four sessions). An image prompt naming a period piece ("a nineteenth-century miners' lodge
banner", "a Soviet metro mosaic") gets the period, steam engines and all: describe the drawn asset from its plan and end with
an exclusion line (Tungang). Two prompt blocks lost their closing fence and ran into the next, and the hand-kept count was 18
off (texture delivery); check the library for an id before processing an image named by subject (two were second takes); one
labelled montage of the originals first; `"pattern": true` for tiled sheets (seams 2-6 to about 0.5); `spill: edge` for reds;
a one-plant card replacing a 3x3 family drops its `cell`. Far-mip alpha under `alphaTest` speckles a sparse card (library
cards). Audio: no clip in the repo until it is wired (`core/audio/.gitignore`), licences matched in a fixed order with NC, ND
and SA first (Sonniss's "No Attribution" passed a "contains Attribution" test) and read on the item's own page, `git
check-attr filter <file>` after adding an LFS rule, and a renamed db collection hides users' saves (migrate, keep the old).

**Owed.** Every bug reported and not fixed, and the stale or uncommitted state sessions left, is in `BUGS-2026-11-15.md`.

## 5y. Eight biome sessions from one coordinator, and the merge into a moved main (2026-11-11 to 11-17)

One coordinating session planned and briefed eight cloud sessions in two days, one branch each: the painted highlands, the
Cliff Lungs (`biomes/clivobredos`), the Siphon Pits, Opal Valley, the Rift battery (`biomes/galvanic`), the Arch, and two
plan-and-model-edit sessions (the Firebliss patera with pancake domes in Firebliss and round Korona; the Slabfields, Mid Basin
renamed, with Io-style tilted slabs). All eight finished (Opal Valley on the weekly limit, mid-turn). The coordinator merged them
into `main` on 2026-11-16 after `main` had moved about 3,000 commits, ran the model edits again on main's model, rebuilt what the
merges reached, published the gallery in twelve parts, and asked each session's transcript and branch for its pitfalls (survey
agents, read-only). Merged by theme below, leaving out what the skill, 5w and 5x already say; each line names who hit it. The
check requests are CORE-IMPROVEMENTS items 53-61.

**Briefing parallel sessions.** What paid: a brief that names the branch, the sibling folders to keep out of, the failures
already on main (so no session chased them), and pre-authorised defaults for the plan's open questions, each taken
conservatively and marked "default taken, owner to confirm" (painted highlands logged even the choices the questions did not
cover). What the briefs lacked: the numbers each session may use. Both model sessions numbered their edits from their base
(512, 513) while main already had 2-6; both used the reconcile key `5.1e3`, which main's edit 3 held; both added a "section 15"
to `test_smodel.py`; three kits took PROMPTS-NEEDED sections 43, 44 and 46 twice over (5x said assign them; this round's briefs
still did not). Assign every number in the brief, or name the thing by its subject and number it at the merge.

**Plans are claims: check the names, the sources and the physics before code** (all eight). Older drafts named modules that do
not exist (`core/sky`, `core/haz`, `core/crops`), `KBASIN` for pit craters (it marks old lake beds; pits are `KRELIEF.stepcut`),
a KSTRATA `basalt` recipe (the real one is `rift-volcanic`), library sets that are not there, and a `tintFlow` never taken. The
Siphon Pits' physics were redone from the model: pressures that fit no scale height, a 5.5 C/km lapse that is neither the
model's 6.5 nor the dry adiabat, a "CO2 pooling" that adds 0.017 atm and kills what it pools on, a 35 m/s mean wind against the
model's 7.4. The Arch's dome stood 3 km away in its plan and 21 km on the map (a pixel-to-km slip); its "2,050 m shoulders" are
1,456 m, its axial valley a sea sound, its eight vents two. Opal Valley's model already carried the plan's reshape. The
Rift's vent crater (-2,700 m) is only in the vent record: the model's heights clamp at -2,600 m, so survey the records too.
And the brief's own citations were wrong twice: the chimney-wall current is Nakamura 2010 and the vent fuel cell Yamamoto 2013
(not 2017); the patera's two waves are de Kleer 2017 but the ~470-day period is de Kleer 2019 and Rathbun 2019. Check every
source a brief cites before it goes into a plan, and grep every module, recipe and texture name the plan uses.

**Black is a missing input** (six sessions). Cards on a leaf material that reads a per-instance normal drew black unless the
item declared it (`attrs:['aN']`: the Arch's maquis, High Rift's tussock and heath, Opal Valley's tussock); materials made after
`ATMOS.heightFogScene` ran drew black under the fog (the Siphon Pits' animals and sites: hook late materials again, the call is
idempotent by name); a `KCARVE` extra attribute whose `fn` returned `0` instead of `[0]` gave NaN (the painted highlands'
alcove hoods); the strata shader injected into a Lambert material, and `vertexColors` on with no colour attribute (painted
highlands); dark tints on already-coloured cards (Opal Valley's lotus pads and ferns: tint near white); a kit hook replaced by
another so it never ran (Opal Valley: an earlier sky change had never applied either); a triplanar projection switching inside
a triangle (dark bands in the normal map: choose once per triangle). Lightening the texture never helped; reading the
material did.

**Budgets, before the first build** (four sessions). A 3 m cell over 5 km put 530,000 crusts on the Rift battery's strand
(28.6M triangles); estimate cell x area x acceptance x triangles first. A fauna `density` is groups per cell: at .5 the Arete
drew 194 hunting hexapods where one a lair was meant (.02). The painted highlands' bloom held 1.17M flowers, and SwiftShader's
views die above about 8M triangles.

**The giant eclipses the sun every day at many longitudes.** The Cliff Lungs' Stair showed night and stars at 08:30; the
first fix moved the opening hour, the second found `ATMOS.sunHidden` (08:00-09:30 there) and made the breath read it, with a
node test. The Siphon Pits' eclipse falls at 11:00, the sky's default load hour, so the terraces opened at dusk (now 14:00).
Trace an unexplained look to its cause before moving a preset. `ATMOS.libration` takes world days (`day + hour/24`), not the
motion clock's seconds.

**Verify what the eye would catch** (five sessions). Opal Valley's middle bed passed `--assert` with its adit black inside and
the cavern stopping 25 m short of the vug: an interior needs a luma or wall assert per view (no point light reaches a cave
under a `KHORIZON` page: its lamp became an emitted term). The painted highlands' export box landed on a pool 2.1 km out, past
every LOD centre, and came out empty: aim the export box, like the views, at the feature's own records. A raised landform
measured against its own footprint lied (North Glass 500 m over its foot, 132 m over the ground round it; a Korona dome set on
a trench wall 1.8 km tall): measure against the median of a ring 1.4-1.7 radii out, and count the pits it makes upslope (South
Glass dammed two gullies). The fauna kit's verify measures legs by their bounding boxes, not their vertices (1 cm under ground in
node, 8 cm on the page): run a shared kit's own verify after each addition, and make the node probe measure the way the check
does. One station's view hints were evaluated on another station and crashed it (the Arch).

**Model edits** (the two model sessions and the coordinator). A cell moved by less than the encoding step still re-encodes:
test `En != Eo` on the decoded heights, not `abs(En-Eo) > .5`. The painted maps (`st`, `t`, `rt`, `ct`) are JPEG and drift by up
to 58 levels on a re-encode: check them against the untouched map put through the same encodes, more than 16 px from the edit.
Keep an edit 6 px inside its own polygon and off cells it shares with neighbours (the relight eases 3 px). Give the script
`--dry-run`, a refuse-twice marker, and copy helpers in rather than import them from an earlier edit (which moves to
`history/`). The model's rasters are plain git blobs, not LFS. Godot's `Vector2` is single precision: a twin matching to 1e-6
needs doubles.

**Merging into a main that moved** (the coordinator). Generated files took main's side and were rebuilt (48 build commands;
Longsong cannot build in a cloud checkout, its character pieces are built on the owner's machine). Model data is never merged:
`git checkout --ours -- tools/scale-model/model/data` keeps files the branch *added* (`springs.json`, `domes.json`), so restore
main's folder whole (`git checkout <first parent> --`, `git rm` the additions) and run the edit script again on it. Both scripts
ran clean on main's data, the Slabfields' own river check passing on Ostrukh Riba's rerouted course. A plan that takes over
ground can be overtaken by a build on main: the patera's vale was Firebliss station 1, built two days before; the owner chose
"domes only", which `PATERA_ON = False` made a one-line switch. Before running a model edit, list the built stations whose
model window it touches. Resolving appended docs as "ours then theirs" keeps the shared trailing lines once, so a closing
fence after each branch's last prompt was lost twice; recount fences. Ratchets that landed on main while the branches ran
failed the merged tree (view names with an apostrophe; kits' top-level files now scanned by `check_source`): run main's lints
on the merged tree, and check each failure against a clean worktree of origin/main before blaming the merge (of the five steps that
failed, two failed there too and a third in part). `test_smodel.py` stops at its first failing check, so a known failure on main hid every check of
the new edits until they were run with failures collected. `test_all --no-build` ran past 50 minutes in the isle demo's tests in
three sessions and the coordinator's: run the remaining steps from a list. Two sessions disagreed on pages `test_all`
refreshed outside their change (Opal Valley restored 49, the Siphon Pits committed 24): commit only what `reach.py` says your
change reaches.

**Push before the long verify.** Opal Valley held its last two commits (an opal resource node, the docs) until its SwiftShader
verifies passed; the weekly limit stopped it first, and they never reached the remote. The Siphon Pits pushed with its failures
stated. Push labelled WIP; verify after.

**Publishing the gallery in parts** (the coordinator). An artifact version holds at most 256 MiB: a part updated in place must
null its departing paths in the first call, before any upload, or every batch is refused (`content_too_large`) and parts are
left half-updated. The alphabet split shifts as pages are added (nine parts became twelve), so create new parts' artifacts first,
then split again with every URL. Pull every page the gallery copies, not only `dist/`: Girder's, Mav's Refuge's and Yuni's pages
sit at their build's root, and a pointer copied in is refused ("does not begin with markup"). Upload only what moved: the live
file list (`list`, `scope: "files"`) by name and size, plus what changed since the last publish by `git diff`. And
`build_gallery.py` takes no `--help`: run without `--no-build` it rebuilt pages from texture pointers before it was stopped.

**Smaller tools notes.** `make_index.py --root` and the index tools rewrite other builds' rows from a pointer checkout's sizes
(Cliff Lungs, Opal Valley); `audit_port` tagged a host fragment `[G data]` (Siphon Pits); a Monitor's expiry killed the verify
loop it ran (Siphon Pits: use a background job); stale `until` waiters fired after their run had ended (painted highlands);
`git lfs pull` rewrote line endings in files the session did not own (Cliff Lungs); a committed bake that no longer reproduces
from today's model takes a new layer in place, proved equal to a full bake's, and is redone at the merge (the zinc layer); a
kit-local shader change belongs in a kit `KHOOK` layer anchored on core's line, not an edit to core (Cliff Lungs: nothing else
rebuilt); `json.dump` of a hand-formatted JSON file rewrote 327 lines (Slabfields: insert the entry as text).

## 5z. Vertical-stack kits, karst caverns, laccolith domes and coastal cinder cones (Ria, Springhollows, The Dome, Battered Isle, Nov 2026)

Merging `claude/vertical-stack` (`KMAT_M1` specular roughness AA, planar POM, base AO, uniform dedup, `KROOMLIGHT`, `KCAVERN`,
`samplers` and `vram` budgets, plus the new universal `water-mouths` and `leaf-stems` harness checks) and building out a full
36-building cultural kit (`kits/ria`), three 4-station biomes (`biomes/springhollows` Neo-Ozarks, `biomes/thedome` laccolith,
`biomes/batteredisle` oceanic cinder cone) and a ~5,000-soul exile harbour (`settlements/battered-port`) exposed eleven traps:

**Three shader compilation traps under the vertical stack.** (1) `kits/ria` injected its planar-POM / roughness-AA helper after
`#include <common>`, where `map` and `roughnessMap` are not yet declared (`'map' : undeclared identifier`); moving the helper
to `#include <clipping_planes_pars_fragment>` fixed declaration order, and immediately uncovered a deeper r128 bug: (2) because
`kits/ria` binds a PMREM `scene.environment`, Three.js includes `cube_uv_reflection_fragment`, which defines `#define v0 0.339`
and `#define v1 0.276` globally without `#undef` — expanding `float v0 = ...` inside `core/materials/record/27-matlib-m1.js`
(`km1RoughAA`) into `float 0.339 = ...` (`'0.339' : syntax error`). Prefixing the core locals (`kmV0`, `kmV1`, `kmI0`, `kmI1`)
fixed every PMREM + `KMAT_M1` page at once. (3) On `biomes/thedome`, hooking `#include <emissivemap_fragment>` on `BIO.leafMat`
(`MeshLambertMaterial`) and reading `normal.z` failed fragment compilation because Lambert computes lighting in the vertex
shader and has no fragment `normal`; passing `varying float vTdNz` from `#include <beginnormal_vertex>` solved it cleanly.

**Balancing two architectural lineages, and grounding rear colonnades (`kits/ria`).** Adding Thai, Burmese and Khmer roof
silhouettes to Ria's Babylonian/Classical/Egyptian vocabulary overshot on the first pass when Southeast Asian ornament replaced
the masonry bodies too, making the Classical/Near-Eastern lineage hard to read. Splitting by structural zone — heavy ashlar
podiums, glazed Ishtar portals, Persepolitan bull-protome colonnades and Pantheon coffers below; multi-tiered `pyatthat` /
`prasat` spires, `chofah` finials and `naga` bargeboards above — made both halves equally legible across all 36 buildings (472
walkable floors, 0 unreached). One live-review catch on the Water Pavilion: curved posterior colonnades standing bare in the
pool looked detached; replacing them with a grounded gilt Pantheon rotunda drum and continuous waterside balustrade anchored the
rear elevation. Interior domes had a sibling lesson in `kits/yonni`: single-sided (`FrontSide`) palace roof domes vanished when
viewed from inside the hall (`DoubleSide` or an inward-wound soffit shell).

**River mouths at the sea vs stream ends between inland pools.** On Double Delta and Shroudhills, `WATER.flow` ribbons ran past
the coastline over `WATER.open` ocean waves as flat elevated strips; clipping `keepFn` across shoreline height `[+0.5 m .. -0.3 m]`
and adding `water-mouths` (`tools/harness.py` `WATER_MOUTHS_JS`) stopped rivers running into the sea. On `biomes/springhollows`
(`shutin` and `spring`), the opposite mistake bit: clipping a `WATER.flow` *short* of inland `WATER.still` pools — compounded by
a `5.8 m` $C^0$ phase jump in `zRiver(x)` at the chute exit (`sin(5.4) != 0` instead of `sin(TAU) == 0`) — left dry dirt gaps at
both ends of the stream. Making `zRiver` $C^1$-continuous (`TAU`) and overlapping `WATER.flow` 25-35 m *underneath* the
upstream and downstream `WATER.still` pools (`level` 1 cm below pool water, `endFade: 9`) joined chutes and pools seamlessly
while still passing `water-mouths` (`WATER.still` is `kind: 'still'`, not `'open'`).

**Live visual review of rock cubes and subterranean caverns (`biomes/springhollows`).** Two things passed every numeric assert
and failed the eye at once: (1) `PORPHYRY_DIKE_MESH` built igneous outcrops from displaced `BoxGeometry` primitives, which read
immediately as big red cubes on the hillside; replacing them with multi-lobe spheroidally weathered `IcosahedronGeometry(1, 3)`
tors (`KRAND.fbm` exfoliation, sub-horizontal sheeting planes, triplanar world UVs, `0.14 * ry` slope burial and basal AO) made
them read as real St. Francois rhyolite tors. (2) Shooting the subterranean `Cathedral of the Red Porphyry Vein` (`KCAVERN`)
from outside through a `cutLayer` hole with `KSHADOW` off at load flooded the cavern floor with full directional sun and washed
the porphyry out chalk-pale. Attenuating cavern wall vertex colours by distance from `C.opening` (`skyLit`), lighting the deep
vault with cobalt/amber `PointLight`s and 12 crisscrossing `SrSO4` celestine megacrystal beams + an 8-column honey-onyx nave,
and placing the preset camera *inside* the cavern at the foot of the `18 m` open skylight (`C.holeAt(x,z) === true`, open sky
overhead and `floorH` registered in `KDRAWN`) made the subterranean cathedral read unmistakably while passing `eye:` and
`drawn-ground`.

**Shared biome tags, `BIO.kin` far meshes, and 8 GiB container discipline.** Calling `KTAGS.create` in `84-host-ground.js`
before `BIO.bake()` split landform tags and `flora_00000` into two registries (`BIO.tagReg()` shares one store); borrowing
trees via `BIO.kin` created untextured `biome:far` chunk meshes that needed a packed bark map bound post-bake; moving Git LFS
storage onto `/tmp` (`git config lfs.storage /tmp/krator-git-lfs`) prevented `no space left on device` on a 20 GB `/home` disk;
and running at most 1-2 station verifies sequentially per command avoided both 10-minute command timeouts and SwiftShader OOMs.

## 5z. The vertical-stack graphics pass (Stages 0–7) and the pre-rebuild repo survey (2026-11-17 to 11-23)

One vertical-stack branch (`claude/vertical-stack`) proved seven graphics, terrain, material, overgrowth and closed-interior
stages end to end across Web and Godot 4.7.2 before touching the all-builds rebuild, then surveyed all 36 kits, 64 biomes, 44
settlements, 11 open-world folders and 29 Godot exports to plan Stage 8 (`GRAPHICS-TERRAIN-PROPOSAL.md`, `KIT-REBUILD-SURVEY.md`,
`BIOME-REBUILD-SURVEY.md`, `INTEGRATION-AND-REMAINING-SURVEY.md`).

**Terrain micro-relief, drawn ground and 40 km horizon light (Stages 0–4).** An asymmetric masked erosion filter (`WMICRO` v1)
pulled sloped terrain down by `-20.1%` of its RMS amplitude, leaving metre-scale shelves where `reliefMask` faded at a town's
edge; mean-compensating the kernel (`tgt - YMEAN`, jitter `[0.25, 0.75]`, radius `1.25` in `WMICRO` v2) cut bias to `-3.4%` (`< 5%`
gate) with no town-edge step. In `ancientsvalley`, planting against analytic `terrainH` floated feral trees up to `6.4 m` above
coarse bridged triangles and terraced tower shells (`KSHELL`); building a spatial triangle grid on `KDRAWN.h` brought `plant_err`
to `0.000 m` across 200 audited trunks (`0 / 48` biome pages loaded `core/drawn` when surveyed). For regional relief shading
(`S1`), 8-azimuth `sqrt(tan(elev))` horizon maps (`horizon0` / `horizon1` RGBA8 out to `40 km`) keep `< 0.25 deg` precision near
sunrise/sunset where linear `tan` wastes bits, paired with a `0.5 deg` solar-disc penumbra and Dozier–Frew `cos^2` sky-visibility.

**Engine-split material packing, 8-bit smooth normals and specular AA (Stage 5).** Putting height into albedo alpha (`2` maps
instead of `3`) looked universal on paper and failed on Web: forcing RGBA lossless WebP inflated inline HTML texture packs by
`+89%`, threatening the 16 MB single-file cap, while in Godot `BC7` compresses RGB and RGBA at the identical `1 byte/px` (`8 bpp`),
cutting VRAM by `-33.3%` and multi-layer samplers to `2` (`v4_arrays_two_maps`, `v2_two_maps_oct8`) for free. Split packing by
engine (`pack.py` keeps 3-map `v1` WebP on inline HTML; `export_spike.py` writes `packFormat: 2` for Godot), and enforce Gate 1:
never pack height into alpha on `alphaTest > 0` cut-out cards (`card.*`, thatch, screens). Lossy 6-bit `xy6` normals work on bark
and rubble (`roughness > 0.5`) but staircase curved highlights (`3.7x` gradient error on glazed domes, lacquer, celadon, metal,
ice, obsidian, sinter): promote smooth surfaces (`roughness < 0.35`, `specular >= 0.45`) to 8-bit (`xy8` Web / `hemi-oct8` Godot)
plus pre-quantisation normal `mipVariance` (`roughness' = sqrt(r^2 + var)` in `pack.json`). Keep 4–8-tap planar POM (`M3`) on flat
hero masonry only (never boulders or trunks, gated off by `25 m`), and separate concave mortar/pore `cavity` from convex `wear` (`M4`).
Leaf backlight without a normal (`pow(max(dot(V, L), 0), 6)`) lit occluded shaded leaves; gating by leaf normal (`M5` / `B1`) fixed it.

**Shaders, samplers, clones, card fringes and triangle soup (Stage 6 & surveys).** Three `onBeforeCompile` hooks spliced floats
into GLSL strings (`leafMat` per species, `KMAT.libKey` per specular/breakup, `69a-world-uv.js` per scale), compiling up to 97
programs at ~58 ms each under ANGLE/D3D11; uniforms plus structural cache keys collapse them to a handful. About 40 `m.clone()`
sites copied `m.onBeforeCompile` (the `KHOOK` composite) as the clone's page hook, running layers twice; tagging `st.hook.__khst`
fixes it in core. `KSHADOW.units` counted regex-declared samplers, missing `scene.environment` and passing on SwiftShader (`32`)
where ANGLE/Arc failed at `16`: query `ACTIVE_UNIFORMS` on linked programs (`samplersOf`) and move multi-layer grounds onto
`DataTexture2DArray` (`3` samplers, unlocking `KSHADOW` on 11 biomes). Raw `flipY: false` library cards needed `alpha < 48` mean-colour
dilation on a `{willReadFrequently: true}` canvas (`~1 s` a card saved). Indexing merged biome items, foliage clumps and `KSHELL`
ruins reclaimed `-500.7 MB` VRAM on `ancientsvalley` alone (`1,612 -> 1,111.5 MB`). Two Stage 6 bugs bit on the way: `impCaptureRT`
declared inside an inner closure broke hourly sky-relit impostor rebakes (`ReferenceError`), and iterating `FAR` for tower
impostors skipped lowland tree impostors (`!r.avKey`) until routed back to `BIO.bakeImpostors`.

**Closed-room interiors and Godot 4.7.2 traps (Stage 7, Gate 5).** Shadow maps and sky hemisphere light leaked `0.725` linear
luminance into sealed darkrooms at noon. Putting indoor geometry on `INDOOR_LAYER = 2` (excluded from `DirectionalLight3D`
`light_cull_mask` and sky ambient via `render_mode ambient_light_disabled` / `uIndoorMask`), propagating doorway daylight by BFS
over `ROOM` portals (`KROOMLIGHT`, `10-core-roomlight.js`), pooling room-gated `OmniLight3D`s (2 shadowed hero lamps), and baking
per-vertex dihedral corner AO (`I4`) brought the closed-vault Sun-Leak Probe to `0.00000` (`13/13`, Gate 5 `< 0.002`). Four Godot
traps surfaced in `stage7_interiors_test.gd`: (1) `ALPHA = 1.0; ALPHA_SCISSOR_THRESHOLD = 0.0;` in an opaque `.gdshader` disabled
Early-Z and forced fragment-shaded shadow maps across 6 cube faces (`>60 s` a frame on `llvmpipe`); removing `ALPHA` writes and
chunking indoor furniture `MultiMeshInstance3D`s into `36 m` cells made frames instant; (2) `PackedVector3Array` inside a
`Dictionary` is value-copied on read (`var a = d[k]; a.push_back(v)` left `d[k]` empty, breaking the room BVH until replaced with
reference `Array`s); (3) `SHADOW_DUAL_PARABOLOID` failed under `gl_compatibility` (`opengl3`), which needs `SHADOW_CUBE`;
(4) `cull_disabled` z-fought across thin partition walls (`cull_back` + `-0.24 m` lamp drop below ceiling mounts fixed both).

**Repo-wide rebuild survey and merge-tree triage.** Running `check_budgets.py` before planning `8-bit` texture promotions caught
four builds already at `94–98%` of their hard caps (`desert-nomads` `98%`, `ash-nomads` `95%`, `voth-city` `94%`, `krator-fauna.js`
`94%`, plus `screamers` `87%` and `xanadu-floor` `12.07 MB`): split `.tex` sidecars *before* raising texture bit depth. Auditing
`buildlib.build_dirs()` revealed that `tools/build.py --all` skips 13 targets (`core/charactermodels`, 7 `core/*` demos,
`openworld/network-proposal/testbed`, `scale-model/model/build.py`, `export_spike.py`, `gallery/*`) and `extra_builds()` omits
`--preview` (`biomes/swhighlands --station pillars --preview span`). An in-memory `git merge-tree --write-tree origin/main HEAD`
classified every conflict across 412 diverging commits in 0.2 s without touching the worktree (catching `edit_517.py` colliding
with `main`'s Slabfields edit 7 and `check_insulation.py` flagging a `host/WorldMenagerie` path in a `core/` docstring).
## 5z. Continental scope, multi-kit cities, stepped canals and the 5.1 scale-model round (2026-11-23)

One coordinator and parallel subagents built four settlements and kits on the expanded `5.1` (`1821 × 1723`, `2 km/px`) continent
(*Dilihan* + `kits/dilihan`, *Skywatch*, *Shuāng-Zhá* `settlements/eternian-canal` + `kits/transit`, `kits/painted-men`, Slavic
`kits/highlands` + `settlements/iron-millstream`), implemented universal 28-kit multi-culture settlement support (`Phases 1–4`),
wired `22` continental lock canals and `39` sinuous Ria rivers, and overhauled the Iron Republic into an 8-lake glaciated
Mega-Switzerland (`5.1e20 v2` – `5.1e23`).

**Ephemeris grid shift and architectural join bugs** (*Dilihan*, *Skywatch*, `kits/iziz-vernacular`).
- **`ATMOS.siteAt` still defaults `refPx` to the `4.21` (`1549 × 1393`) grid**, whereas `5.1` shifted northwest by
  `legacy_shift = (+272, +330)` px. Passing raw `5.1` `(744, 663)` put Dilihan `~12°` too far south and mis-aimed its Solstice
  Plaza and sun temple (`jj_temple_sun`). Subtract `(272, 330)` or pass explicit `{ latitude, subGiantLon }` to `ATMOS.skyBiome`,
  and assert the solstice azimuth with a negative control before placing landmarks.
- **Monopitch / shed roofs leave open side-gable triangles** (`vern_school` classroom wings): a sloped roof slab over rectangular
  walls looks closed from the front and gapes from the side. Every shed roof needs right-triangle gable spandrels closing
  `[wallTop, eaves, ridge]`.
- **Flat passive-cooling roofs z-fight their parapets** (`kits/dilihan` windcatcher brick kit) when slab tops, parapet bases and
  lightwell copings share `y = H`: drop the roof slab `-0.08 m` below the parapet base and lift copings `+0.04 m` proud.
- **Curtain walls meeting towers on an alpine saddle** (*Skywatch*, `+3,745 m`) gap on the downhill face if segments butt against
  a tower's outer radius: socket wall endpoints `0.35 * R_tower` *inside* the tower core and carry footings down to the lower
  endpoint minus maximum ground drop.

**Stepped lock canals and live hydraulic head** (*Shuāng-Zhá*, `kits/transit`, *Iron Millstream*).
- **A lock canal is horizontal water pounds, never an inclined ribbon** (`KCANAL`): each pound `[L_i, L_{i+1}]` holds one flat
  `wlev_i` between masonry sills; miter-gate leaves and `'vessel'`-tagged barges (`TRANSIT_COURSES`) read pure functions of
  `KSCHED` so hulls step `y` inside the chamber only while gates are closed.
- **`KCITY` street ways must be clipped against the canal prism** (`KCANAL.clipStreetWays`) unless bridged, or road ribbons draw
  across open water; every bridge is audited for `soffit_y - pound_wlev >= vessel.airDraft + 0.35 m`.
- **Waterwheels need real headrace/tailrace geometry** (`77c-rep-hydro.js`, *Iron Millstream*): route the leat from an upstream
  weir at `wheel_top + 0.4 m` and return the tailrace at `wheel_bottom - 0.15 m`; open-arched machine bays expose animated
  trip-hammers, gang-saws and stamp batteries from the street with `0` cutaway interior cost.

**Multi-kit cities without blowing 16 WebGL2 samplers** (`core/city`, `tools/seal_all_kits.py`, `godot/`).
- Mixing 3–6 cultural kits in one city naively clobbers globals (`KIT`, `VERN`, `ASSET`, `F`), exceeds ANGLE's hard `16`-sampler
  limit on Intel Arc, and multiplies draw calls. Sealing all 28 kits into `KRATOR_KITS[id]` (`kits-manifest.json`), choosing defs
  in `[G data]` ward/apprenticeship tables, packing textures lazily into one shared `DataTexture2DArray` host (`albedo + normal +
  ORM` layers = constant sampler count), and exporting one shared per-kit GLB library for Godot kept draw calls and samplers flat.

**Scale Model `5.1` (`0 m = 1.6 atm`): why the first Alpine lake redo looked like MS Paint, and how `v2` fixed it** (`edit_520_republic_alps.py`, `27-water.js`, `30-vents.js`).
- **Capsule stamping vs valley flooding:** `v1` stamped `3–5`-vertex polylines at constant `hw = 2.1–3.6 px` (`X` and `C` strokes)
  with no upstream valleys, and cut `3`-point unwarped passes down to `2,800 m` (straight green chainsaw slots across `7,000 m`
  snow ranges). `v2` sculpted `12` domain-warped ridged-multifractal + cirque-eroded massifs (`5,250–7,450 m`), carved dendritic
  U-shaped glacial valleys `35–90 km` upstream, added prograding tributary alluvial fans (*Bödeli*, *Rapperswil*, *Nasen*), kept
  cols as `4,280–4,680 m` saddles, and **flooded all 8 lakes organically by `En < wlev_m`** (`En[lmask] = natural_bed[lmask]`,
  never `np.minimum(En, natural_bed)` which inherited an old `1,849 m` canyon hole!).
- **Empirical `5.1` elevation palettes (`st.jpg` != `t.jpg`) and zero-seam borders:** On `5.1` (`0 m = 1.6 atm`), `2,500–4,800 m`
  is forest green (`v1`'s `4,800 m` hills never reached snow!). On `t.jpg`, lowland `1,500 m` is chartreuse `[217, 221, 107]` and
  snow crests appear at `5,600–7,300 m`; on `st.jpg`, **`5,500–6,350 m` ranges are warm mahogany/rose-granite (`[128, 73, 54]` ->
  `[156, 99, 83]`), NOT white snow**, with velvety rose-firn (`[196, 168, 164]`) only above `6,300 m` and lakes in jade-teal
  `[45, 95, 86]`. Blending synthetic paint by **`change_mask = sstep(20, 240, |En - E_orig|) * perim_feather`** (and adding `fbm2d`
  scallop to massif `dist_out_px` tapers) erased every political-polygon border clip and tint seam.
- **`MSTRIDE = 2` 3D `waterMesh` cliff-tenting (`27-water.js`, `30-vents.js`):** Subsampling `1821 × 1723` at `MSTRIDE = 2` (`4 km`
  mesh over `2 km` textures) while setting dry `waterMesh` vertices to `base - 0.4` lifted water triangles hundreds of metres up
  sheer fjord cliffs (`base > wlev + 400 m`). Extending dry vertices adjacent to water horizontally at `wNearLev + 15 m` under
  higher banks (`base > wNearLev + 25 m`) let the Three.js Z-buffer clip water cleanly along the exact `elev == wlev` contour.

**Hydrology, Python APIs and continental Dijkstra** (`edit_522`, `edit_523`, `gemini_trade_model.py`, `test_smodel.py`).
- **Post-carve `priority_fill` refills sparse river chains:** If river vertices step `> 1.4 px` or start `2 px` over the back of
  a ridge divide (or outside `pure_mask`), subsequent pit-filling plugs diagonal gaps into `1,100–2,500 m` dams (`max_riv_climb <=
  50 m` fails). Carve dense `1 px` raster chains starting strictly below the divide, skip `whas` lake cells, bound exterior masks
  on both `x` and `y`, and run `3` confluence descent passes.
- **API & runtime traps:** `smodel.paint.relight(D, E0, En)` returns `(relit_dict, EoF, EnF)`, not a dict; `DATA.outlets` mixes
  `str` lake names and `[x, y]` `list`s in `o['from']` (guard `isinstance(..., str)` before hashing); Linux `PIL.ImageDraw`
  default bitmap font is `latin-1` (`\u2014` crashes); removing `140` inner `gc.collect()` calls + 2-worker `_chunked_dijkstra`
  cut the `3.14M`-node `27`-sphere trade/canal equilibrium solve under `6` minutes.

---

## 5aa. Macrotidal estuaries, a Voth-scale floating capital, an inhabited arcology drydock & 13 parallel builders (2026-11-26..27)

Built across five worktrees and thirteen subagents: planetary Laplace tides (`tools/scale-model/tides`, `core/water/tide` `KTIDE` + Godot 4.7.2 `ktide.gd`), the 39-species Arch biome pass (`biomes/arch`), the 4-strand `kits/shore-kin` vernacular (`SKK`), `kits/arcoforte` per-zone `marginal` ruin state & `fleetborn`/`shorekin` sockets, `settlements/fleetborn-cove` (`P0–P7`: tidal graving cradles, `|v|³` sill rotors, 5 Shore-kin client villages, 529 m spar chute, 5 `KCAMP.fleet` sea-nomad fleets cycling to Deep-Ward, 788 tide-reactive citizens, `13/13` `krator-world` `.glb` export), `settlements/arcodiga` (hexagonal Eternian lattice mole), `kits/kulanewa` `suudme`, and `settlements/floating-city` (`2,630` lots, `44,000` pop, `30` multi-shape pontoons, `20` Chinampas).

**Far-view upper-surface z-fighting (`381 -> 0` conflicts across `28,988` upward triangles).**
- At `1–1.8 km` overview distance, a 24-bit depth buffer quantizes to `~0.08–0.15 m`, so `2–5 cm` terrace steps, crossing road boxes, 8-bar radial wedge pontoons, and `core/engine` `max(y) <= 0.045 m` `BelowGrade` foundation skirts shimmer violently.
- **Fixes that held:** (1) automated world-space upward-triangle (`ny > 0.75`) 2D Sutherland–Hodgman overlap scanner (`FC_WORLD.auditSceneZFights`, failing when overlap `>= 0.35 m²` has `|dy| < 0.15 m` without distinct `polygonOffset`) + paired `T.neg` fault injection; (2) single hollow polygonal rings (`makeHollowPolyGeo`) and angle-bisector mitered polyline ribbons (`addRibbonWalk`) instead of overlapping wedges/segments; (3) butt-jointed sub-slabs and split street intersections (`>= 0.22–0.28 m` proud + `polygonOffset`); (4) stripping `max(y0,y1,y2) <= 0.045 m` `BelowGrade` faces before instancing onto flat decks/dykes; (5) raising `camera.near` (`0.5 -> 1.6`).

**Bridges, ramps, non-uniform cone spears & rotated-OBB rim clipping.**
- Scaling a 4-sided `ConeGeometry(0.75, 1, 4)` by `(6.2, 2.2, 130)` along `Z` turned every covered bascule roof into a 130 m diamond needle-spear, while centre-to-centre links cut across decks, moon-pools, and houses; and `+atan2(dy, len)` in Euler `'YXZ'` pitched `+Z` *downward*.
- **Fixes:** extrude a true 3-sided triangular gable prism (`makeGablePrismGeo`), pitch by `rx = -atan2(dy, horizLen)`, rotate truss/roof offsets by the bridge's `_q4` quaternion, and project both endpoints to exact outer hull/quay rims by 2-step alternating fixed-point ray exit (`computeBridgeRimPair`, avoiding `u-harbour` mouths and dyke gates) verified by `isBridgeSpanClean`.

**Skylight clock jumps & host loop frame order (`biomes/arch`, `core/atmos/89-atmos-b-skylight.js`).**
- Jumping the clock to midnight left water reflecting the noon sky (and the tidally locked giant's unlit noon face as a black disc) because `ATMOS.skylight` waited `every = 30` frames and `capture()` did not record `S.hour`. Worse, a naive `tick()` recapture still captured the noon sky because `ticks` execute *before* `SUBS.view` (`SKY.view`) in `91-host-loop.js`! Always run `SKY.update(0)` immediately before `SL.capture()` when recapturing on a clock/day jump.

**Macrotidal physics coupled to `SIM`, nomad fleets & citizen poses (`KTIDE`, `fleetborn-cove`, `floating-city`).**
- Bake planetary `D1`/`D2` phasors once (`tides.json`), slice a 4 KB bbox into the page (`tide.py`), and infer lunar `Week` (`6.87 d`, `0.28`) and `Thirteen` (`12.55 d`, `0.17`, epoch `-0.5 d` Double Dark) beats identically in JS and GDScript (`ktide.gd`, `< 1e-4 m` parity over 92 days; avoid untyped `:=` on Godot `Dictionary`/`Variant` reads).
- Gate deep cradles (`>= +5.6 m`), Great Careening (`>= +6.6 m`), sill slack (`|v| <= 0.65 m/s`), `|v|³` rotor paktong smelt campaigns, and `-6.0 m` byssus causeways directly off `KTIDE` in `[G data]`, proving 92-day stock conservation and spring-only careening in `< 0.5 s` Node suites.
- Drive coastal crowds as pure functions of `eta(t)` (`submergedNonDivers === 0` across `-7.27..+7.11 m`: cradle shipwrights relocate to `+9.2 m` quays above `+0.8 m`, byssus gatherers leave the `-6.0 m` causeway above `-6.0 m`), hold flora `dry` checks to tidal datum rather than instantaneous `seaLevel`, and never leave static `REGISTER` volumes on `visible = false` departing fleets.

**Multi-kit bundling, `core/export` `.glb` bloat & SwiftShader concurrency.**
- `KCITY.createSharedAtlas` (`DataTexture2DArray`) + `v=0` prototype deduplication cut `floating-city` (`2,630` lots, `68` defs) from `1,104 -> <= 691` draw calls at **5 max samplers**, speeding up SwiftShader universal checks `40x` (`45` vs `165` linked programs); filter sidecar packs via explicit `keep`/`exclude` lists (`0` unsampled families) and load `matlib_pack` + furniture bundles *before* embedded kit closures (stripping `window.onerror=`).
- `EXPORT.glb(w)` returns `{json, glb: Uint8Array, stats}` (use `new DataView(g.glb.buffer, g.glb.byteOffset, g.glb.byteLength)`), and pass `skipInstanced`/`skipMesh` to `EXPORT.sceneReader` for `BIO.baked`, `WATER.drawn`, `GROUND`, and `FAR.mesh` (`305 MB -> 131 MB`).
- Under `KRATOR_GL=swiftshader` (`lane none`), serialize concurrent subagents' headless Chromium runs with `flock /tmp/krator-swiftshader.lock`.

---

## 5ab. Utari-Kuran diaspora, Painted Men revamp, Hush-Kin white-quartz spires, Dzagh-Vardzi wonders, 4 biomes & 15 custom textures (2026-11-28)

Built across eleven targets (`kits/timpar-kuran`, `kits/hueru-kuran`, `kits/hayrant` + `settlements/mirabilis`, `kits/painted-men`, `kits/dzagh-vardzi`, `kits/hush-kin`, and `biomes/{veiledmountains,matronscoast,swouterwall,ricochetpeaks}`) plus Scale Model `5.1` edits `5.1e37–38` and `15` delivered custom textures (`totem-kits-2026-11-28.json`).

**The `psurf()` clockwise dome-winding bug ("reversed transparency" on `kits/painted-men` Maloca domes).**
- Sweeping `a = u * TAU` via `[Math.cos(a)*r(v), y(v), Math.sin(a)*r(v)]` in Three.js right-handed `(X, Y, Z)` runs *clockwise* around `+Y`, so when `v` rises eave-to-apex (`dy > 0, dr < 0`), `psurf()`'s central-difference `(∂P/∂u) × (∂P/∂v)` normal points **inward and downward** (`(-dy, dr)`). Worse, `fixWind()` winds triangle indices to match that inverted normal, so `harness.py`'s universal `winding` check passed (`0` inside-out geometries!) while `FrontSide` backface-culled the entire near wall of every dome and rendered the far inner wall — looking like "reversed transparency".
- **Fixes:** (1) pass `{flip: true, pole: [0, 1, 0]}` on every outward-facing `psurf` dome/cone where `a` increases with `u` and `y` increases with `v` (matching `lathe()`'s `flip = (-dy + 0.5*dr) < 0` in `core/engine/30-geo.js`); (2) add a separate non-coplanar inward-facing ceiling liner (`{pole: [0, 1, 0]}`, inset `>= 10–12 cm` inside the outer thatch and clear above cruck ribs) so walkable/cut-away interiors are solid from below too; (3) assert `0` oblique downward (`-0.99 < ny < -0.05`) exterior roof triangles (`5,566` outward `+y`, `0` oblique `-y`; note flat horizontal box/cone underside caps have `ny <= -0.99`).

**Custom pattern textures, dark vertex-tint clobbering, `packUnsampled` & `27-mat.js` resets.**
- Full-colour `"pattern": true` families (`keep: 0.92–0.96` in `materials.json`: salmon/teal Tlingit formlines, copper/cyan PCB cyber-totem boards, abalone nautical crests, *rarrk* bark, panduri tuff friezes) multiplied by dark timber/stone palette vertex colours (`P('cedarDark')`) turn muddy brown: pair `"pattern": true` with neutral warm-white vertex colour (`0xf6f0ea`), while reserving `"tint": true, "mute": 0.25` (`keep: 0.35–0.40`) for grain-only timber/stone (`wood.totem.adzed`).
- Replacing fallback families (`maze`, `mazeB`, `mazeC`) on hero totems with newly delivered custom families (`cyberForm*`) leaves the old keys in `materials.json` unsampled (`packUnsampled > 0` fails `verify.py`) or desynchronizes downstream settlements sharing `tex/pack.json` (`settlements/mirabilis`, `PACK_KEY = 'hayrant'`). Retain at least one sampled surface per packed family (e.g. rear `-z` U-form reliefs) or prune unused families and rebuild every `reach.py` consumer.
- `core/engine/27-mat.js` resets `MAT.plain`, `MAT.brass`, `MAT.bone`, and `MAT.flag` *after* its `SV_LIB` loop, leaving `kits/resources` ore veins untextured in `texturesAudit()`: re-bind `svLibMat('plain'|'brass'|'bone'|'flag')` in a `27z-*-matfix.js` fragment immediately after `27-mat.js`.

**Monumental central-square totems, Scale Model `5.1` pins & `geology.json` RLE.**
- `16.8–20.5 m` monumental plaza totems (`hy_grand_cyber_totem`, `hy_cyber_totem_obelisk`) held `0` z-fights across `1.06M` kit tris and `3.71M` `Mirabilis` tris by using non-overlapping concentric plinth rings, `lathe()` collar drums, and `>= 1.5–2.5 cm` proud PCB cheek/wing plates.
- `kits/resources/data/geology.json` (`911x862` `4 km` cells = `2 px` on `5.1`) is base64 `(count_minus_1, byte_val)` `uint8` RLE pairs (not zlib); `h.png` decodes over `[-2600, 27000]` m (`model.json['keys']`, `1 px = 2 km`), and new `60-settlements.js` pins (`Kuran-Horu`, `Kep-Kotan`, `Cink-Kotan` in `defSetts` + `SETT_ADDED['5.1e38']`) must be verified dry (`!whas`), gentle (`slope < 0.08`), inside their polity polygon, snapped `< 1.5 km` to perennial `rivers.json` lines, and rebuilt across `tongues-of-krator.html`'s `reach.py` consumers (`qiblai`, `opal-ford`, `lightwall`).
---

## 5ac. Priority 1 8-biome flora revamp, Carnelian crazy-quilt clades, vendor-safe own-packs & 6 parallel biome builders (2026-11-28)

Expanded all eight Priority 1 low-species standalone biomes to `24–27` native species each (`36` station HTML pages verified `OK`): `thedome` (`7 -> 24`), `springhollows` (`8 -> 25`), `arcflow` (`9 -> 25`), `spiderlake` (`12 -> 27`), `compasshills` (`14 -> 25`), `arachnoids` (`11 -> 25`), `swbay` (`14 -> 26`), and `tiers` (`13 -> 25`).

**`BIO.packUnsampled`, `BIO.cardMute`, `BIO.sootItems` & zero-drift vendor own-packs.**
- `KGROUND.hook(MAT_GROUND, ...)` (`43-core-ground.js`) binds `uKG0..uKGN` inside `onBeforeCompile` rather than `MAT_GROUND.uniforms` on `MeshStandardMaterial`, causing `BIO.packUnsampled` to fail on live ground layers until `MAT_GROUND.uniforms` mirrors `uKG*` (`spiderlake`, `swbay`). Likewise, Canvas2D card fringe-bleed dilation (`rootTex.image = dilatedCanvas`) strips `.src`/`.currentSrc` and skips `m.map !== rootTex` clones unless `bleed.src = img.currentSrc || img.src` and clone updaters are kept (`spiderlake`).
- Multi-station kits require per-station `STATION_EXCLUDE[STATION]` in `matlib_pack.fragment(...)` (`spiderlake`, `swbay`, `tiers`), and ground-layer completeness checks (`GLW.some(...)` in `tiers/src/45-host-stage.js`) must filter by `GL_USE` so excluded station layers do not null out `KGROUND`.
- When a kit is vendored in place by external worlds (`swbay` -> `voth`, `isle-demo`, `ringisles`), keep its shared `50`–`75` fragments and `tex/pack.json` untouched (`0` stale builds), place new own-page endemics in a nested `own/materials.json` (`swbay-own`, tracked via `biomes/*/*/tex/*.webp` in `.gitattributes`), and patch legacy `plants`/`cell`/`base` descriptors in a host virtual fragment for `BIO.cardMute`.
- Unmapped (`!mt.map && !mt.emissiveMap`) `mt.userData.bio` materials with pre-linearized dark vertex colours (`ebadlands` `G.grapes()` borrowed via `BIO.kin` on `tiers-canyon`, or unmapped `far`/walker meshes on `swbay`) trip `BIO.sootItems` (`< 2%` linear albedo) even if `mt.color` is raised; attaching a `2x2` `#ffffff` `BIO.canvasTex` (`0` `rng()` draws) clears `sootItems` with zero visual or RNG drift.

**`BIO.attachAudit` (`0.15 m` stem-twig & `DRAWN_H`), `check_cells.py`, `BIO.range` chunking & `KFRONTIER` promotion.**
- `BIO.flareJoin` resamples branch base segments and trunk wobble shifts apical tips up to `0.36 m`: always socket stem-held `BIO.geo.clump()` crowns onto post-`flareJoin` `brPts[...]` and post-wobble `trunk[trunk.length - 1]` (`spiderlake`), seat herbs on `DRAWN_H(x, z)` rather than raw `terrainH` inside `KCAVERN` pockets (`thedome`; `KCAVERN` `chunk / cell` must be an exact integer), and never emit structureless far-tier `K.grow(T, 0)` calls for borrowed `BIO.kin` trees (`swbay`, `tiers`).
- Keep `BIO.def(...)` on a single line (parsed by regex in `check_cells.py`), populate `stems` upfront via `check_cells.py --fix` / `check_cells.sprigs(lib)` (`0` `--strict` faults), never set `sheet: 'geometry'` / `cell` on 1-plant `'centre'` cards (`ONE CUT`), and bind sheets missing `card-bases.json` (`BASE UNKNOWN`) to `BIO.geo.clump()` with `stems`.
- Passing `{lod: midR}` to `BIO.grid` only filters build-time placement by `BIO.lodD`: if `BIO.range` is left `null`, every instance bakes into `key = ''` (`frustumCulled = false`, `1.1M` unculled endemic tris on `swbay`). Bind `BIO.range = KIT.LOD.floor`, keep `BIO.LOD.chunk = 600, minTris = 600` (raising `minTris = 4500` inflated `_lodFactor` `8x` to `3.2 km` chunks on `tiers`), and cell-bucket multi-kilometre host `KSTACKS.mesh` arrays (`600 m` cells cut `swbay` opening-view tris `5.12M -> 2.82M`).
- Give promoted `KFRONTIER` Carnelian clades disjoint `items` arrays (so `speciesOfItem` isn't shadowed), validate `KTRAPS.make` against `KTRAPS.SIZES = ['insect','small','medium','large','person']`, probe `±9 m` offsets / `lakeLevelLocal` where `waterH` returns `-1e9` outside channel masks, run landmark/riparian passes *before* `ferroShareNow` feedback loops (`compasshills`), and run multi-station `[G data]`/`[draw]` dry-runs in Node against real station heightfields (`arachnoids` slot `KSPACE` squeeze-out; assert `openFits.length >= N` on `CROPS.forBiome`).

---

## 5ad. Godot-native Skywatch (`720` citizens), social/family `Phases A–C`, Equinox *Silent Moot*, split-axle carts, Character Creator, `tiguantin` polygon audit & the Godot `.exe` / Great Biome Port plan (2026-11-29)

Scaled Godot-native Skywatch (`godot/skywatch/`, `39/39` `skywatch_test.gd` PASS) to `720` embodied citizens (`0` homeless, `0` off-bed ground sleepers, `86` rentable beds, `42/42` physical 3D props across `28` goods + `2` currencies + `12` tools, `0.00000` goods & money ledger residual), added `Phases A–C` household & social relationships (`57` households, `0` unguarded children, symmetric `<= 14` ties, clickable `HOUSEHOLD & TIES` Status pills, `[Share Chai]`/`[Vouch]`/`[Family & Gossip]` ripple), built the standalone `18`-culture human Character Creator (`character_creator.gd`, `21/21` PASS) + **3rd-person-walk-only** player avatar, upgraded `nhighlands` to coupled 3D bark+foliage + wind grass + 6-mode weather bar, audited all `353` built biome stations against `51-region-store.js`, and set the post-rebuild Godot `.exe` & Great Biome Port roadmap.

**Zero placeholder box NPCs, `GLTFDocument` template sharing & sequential vehicle headway.**
- Blocky stickman/cart `MultiMeshInstance3D` fallbacks (`citizens_mmi`, `carts_mmi`) broke visual fidelity whenever crowds gathered at Witness Pavilions (`08_equinox_moot_offseason_day45.png`): permanently hide box MMIs, expand rigged `KCharFigure` pools (`67` crowd + `37` drovers/escorts + `12` lazy-spawned Equinox Moot Sasquatch across all `10` `northern_pass_caravaneers` and `4` `sasquatch` tiers), restrict random `SOCIALIZE` visits to seasonal pavilions outside Moot days (`Days 18..27` & `198..207`), and always call `sim_crowd.flush_spawns()` on batch/clock jumps.
- Calling `PackedScene.pack()` + `instantiate()` on a runtime `GLTFDocument.generate_scene()` tree (`fauna_rigged.glb`) whose `ImageTexture`s have empty `resource_path` duplicates uncompressed textures per instance (`mem_new is null` OOM): keep one hidden in-tree template `Node3D` and call `tmpl.duplicate()` to share 100% of `Mesh`, `Skin`, `Texture2D` and `AnimationLibrary` resources across all hitched draft beasts (`yak`, `mule`, `donkey`, `bactrian-camel`).
- Multi-pass pairwise vehicle relaxation (`for pass_i ... for a_idx < b_idx`) ping-pongs on the final pass or clamps vehicles back together (`1.18–3.19 m`) against cliff aprons, and `clamp((lead_d - wk*8.4)/vtot, 0, 1)` piles trailing wagons at `u = 0` on departure: stagger `lead_d = lerp(min_lead, vtot, vu)`, assign disjoint depot lanes per convoy, and place vehicles **sequentially (`0..N-1`)** against `0..b-1` and building centres (`>= 4.6 m`) with a deterministic road-aligned fallback scan (`min_veh_sep = 5.83 m`, `bldg_clips = 0`).
- Lowered *Raja's Eye* (`-0.18 m`) with empty-handed peering (`_hold_spec = {}`), inset Mesa Gatehouse marble soffits to stop coplanar Z-fighting, kept `.godot/global_script_class_cache.cfg` strictly alphabetical by `"class"` (Godot binary-searches it!), and quoted `'--'` `'--shot-batch=...'` in PowerShell 5.1.

**353-station polygon audit (`tiguantin`) & Post-Rebuild Godot `.exe` / Great Biome Port master direction.**
- Point-in-polygon auditing all `353` built stations across `80` `biomes/*` folders against `51-region-store.js` caught `biomes/nhighlands/stations/tiguantin` (`5.1 px = 1138, 858`) sitting **`710.2 km` SE outside `n highlands`** inside `e highlands` on *Lesser Throne* (`18 km` ESE of `ehighlands/stations/lesser`, both cutting skylights into `tube_lesser_06`), plus `2` minor border slips (`veiledmountains/southvale`, `nsemiarid/high`), `5` wrong-biome `PLAN.md` specs, and unshifted `[272, 330]` `SITE.sky` pixels in `nhighlands` — all queued for relocation during the all-builds rebuild alongside settlement interior grass and surface snow accumulation.
- Owner ruling (`HANDOFF-REBUILD.md`, `TODO.md`, `GODOT-PLAN.md`): Stage 8 is the **final full `.html` refresh**, after which `.html` viewers retire in favor of a **single packaged Godot `.exe` viewing host**, followed immediately by the **Great Godot Biome Port** (denser canopies, thicker 3D foliage with zero stick plants, all plant growth stages, open-world chunk scaffolding, and an **automated check ensuring 100% of biome features appear on the open-world map** at `>= Oidong / High Rift` quality) + kit refreshes, and continental open-world + live-sim expansion (`Oidong/HR → Xanadu → Catch/Bowl → West Rift` + border-annealed testbeds like `Jimjam` → **One Grand Planetary Sim**).

## 5ah. Five frontier tiers on `core/modhouse` in parallel threads, merged (2026-12-09..10)

The owner's "Yuni homestead modular building set" project built five frontier kits at once, one thread and one branch
each (Yuni `YFMOD`, Dilihan `DLFMOD` with the shared `kits/north-basin`, Iziz desert `IZDMOD`, Highlander `HLFR_MOD`, Voth
colony `VCMOD`), then merged them on one branch. The full record is `HANDOFF-FRONTIER-KITS.md` at the repo root.
- **Shared lists conflict, not code**: `ASBUILT_NIGHTLY`, `tools/asbuilt/budgets.json` (merge it as JSON), PROMPTS-NEEDED
  section numbers (two kits took 98), `core/hamlet/ext` prefixes (two took 25).
- **A cross-branch stale page**: Dilihan's frontier page reads Iziz `src/71`-`73`, which the desert branch changed; only
  `check_stale` after the merge saw it.
- **Look**: a row of cells draws one roof (shared ends, buried ends, lean-to sheds, ridge strips overlapping 0.2 m); no
  black void openings (real leaves, shutters, panes, grates on the same `rng()` draws); a dark fallback colour multiplies a
  bound library map to black; `fibre.wicker` is a magenta-keyed cut-out, not a wall.
- **Reach**: a stair needs a wall both storeys share, so a stepped tower steps on two sides only; cells join by one doorway
  mid shared wall; every planned door counted in `KDOORCUT`.

## 5ai. Sixteen outlaw camps, the modular kits in Godot, ruins and relief: forty threads in a week (2026-12-11..15)

The same project's second round: the Jimjam and Islanders modular kits, the modular draw list and player builder in Godot,
captured packs for every modular kit, guild halls in Godot, sixteen bandit and pirate camp kits on one outlaw HQ core
(`KCAMP.outlawHQ`), seven guarded and extraplanar Ancient ruins and their props, the Godot weather toggle, the Twins relief
and the Yuni site plans, merged by an integration thread (PR 52). The full record is `HANDOFF-PROJECT-LESSONS-2026-12-15.md`.
- **The cloud container does more than it seems**: Godot 4.7.2 from the `godot-builds` releases, `--import` once, lavapipe
  Vulkan under xvfb for shots; Python Playwright via `pip install` pointed at `/opt/pw-browsers/chromium-1243`.
- **One shared core, five amendments**: whichever kit built `core/camp/52` first wrote it; four later branches added opt-in
  options; the merge took the union. Wrap the host kit from the new page (LRMOD on HLFR_MOD, GEMOD on YFMOD) to keep reach
  at one page.
- **Plans keyed two ways**: a hollow page that plans under one id prefix and furnishes under another gets different stairs
  (the planner seeds from the id); a plan cached at the origin and furnished in place flips its cuts with float noise.
- **The owner rejected blockout props** ("low effort") and took textured Godot models; the Twins read flat because ground
  normals came from a 2 km raster, and the fix was one height source every reader shares.
