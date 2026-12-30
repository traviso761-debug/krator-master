# Hand-off: the inside of Strongbow, in the open world (2026-12-30)

The owner wants the inside of **Strongbow, the arcology that stands in the open world**, brought to the richness of the Sanctum: rooms designed one by one, each lit for a reason, walkable from the road upward, with things to use, to read
and to work out. Not in the Sanctum's style. Its people left Strongbow, their descendants fled back into it, and since then a few levels have been moved into again and done up in the Sultanate's taste. **The rest is a ruin, and the player
may go into it for loot.** One of the lived-in levels is to hold **a guildhouse of the Rare Devisers**.

This paper is for whoever builds that, from a cold start. Nothing of the new inside is built. What there is: today's inside (section 4), this plan with two drawings, the shell measured, and two small tools.

- **Branch:** `claude/sweet-hypatia-i1m6hs`: `main` of 2026-12-30 (`73d5593ae`) plus this paper, `settlements/strongbow/SHELL-AS-BUILT.md`, the drawings `levels.svg` and `T3-devisers.svg` in `settlements/strongbow/floors/`, `godot/strongbow/tools/`,
  `settlements/strongbow/light_lines.js` and pointers to them. No pull request: **on `main` there is none of it.** The first commands of section 16 start your branch from this one.
- **How sure a sentence is.** *[the owner, date]* is a ruling. *Measured* came out of a run named here or in `SHELL-AS-BUILT.md`. *Reckoned* is arithmetic on measured numbers. *Proposed* is this paper's idea, and the owner or you may change it. Everything else was read in the file named.
- **Which Strongbow a number describes.** The older papers describe the retired web page, in its own metres. The open world's Strongbow is 0.6919 of that. **Metres here are the open world's unless "page" stands beside them.**
- **You may do better than sections 5 to 8.** They are there so that nobody starts from an empty page. The rulings (section 2), what was measured, and what must stay (section 17) are not up for that.

**Contents.** 1 Read first. *The house:* 2 What the owner has asked for and ruled · 3 Whose house it is · 4 What stands today · 5 The direction · 6 The levels people live in · 7 The guildhouse of the Rare Devisers · 8 The ruin, for whoever goes in ·
9 The light · 10 Threads that already end here. *The work:* 11 Into the open world · 12 Where to start from · 13 The work, in order · 14 What to take from where · 15 Traps · 16 Commands · 17 What must stay · 18 For the owner to decide · 19 Reporting

## 1. Read first

1. **The skill `grand-interiors`** (`.claude/skills/grand-interiors/`): the method, its twelve steps and their gates, the light recipes, the pitfalls, and since 2026-12-29 a step 0 for a building beside the first one. This paper does not repeat it; it says what is different here.
2. **Its two worked examples:** `godot/sanctum/README.md`, `PLAN.md`, `NOTES.md`; and the same three in `godot/black_ninth/`, with `DELTA.md`: the second building on the first one's host, seen on a graphics card and marked by two critics.
3. **The shell:** `settlements/strongbow/SHELL-AS-BUILT.md`, before you plan a single room.
4. **The place:** `settlements/strongbow/PLAN.md` (who holds what, the lifts, the people), `CENSUS.md` (48 trades), and `kits/ancients/targets/strongbow/NOTES.md`: what the Ancients built and how it broke. They are older than the newest rulings; where they differ, section 2 wins.
5. **The style:** `kits/xanadu/PLAN-SCRAP.md`.
6. **The lore, including what is not on `main` yet:** the list with its commands is in section 3.
7. **The ruin:** `openworld/kyrene-fall/PLAN.md`, sections 4b to 4d: the one ruin on `main` that can already be entered, searched and died in. Then `core/delve/README.md`, and `openworld/xanadu-sphere/handoffs/07-RUINS-DUNGEONS.md` with its `notes/ruins_dungeons_audit.md`.
8. **The house rules:** `CLAUDE.md` at the root (lanes, goods with real storage, commits) and `godot/CLAUDE.md`.
9. **For whoever builds a single room:** `godot/longsong/BUILDING.md` on Longsong's branch. Its section 1 has seven tests of a finished room, and they hold here word for word.

---

# The house

## 2. What the owner has asked for and ruled

This outranks everything below, and the newest row outranks the older ones.

| When | What |
|---|---|
| 2026-12-30 | "upgrade the interior of Strongbow arcology (the one deployed on the open world) to a similar level of rich development (it won't and shouldn't have quite the same style, being more ruind and more likely to be refurnished in Xanadu style), following the method you developed here, and incorporating skill tips and other assets if necessary from main and concurrent grand-interior builds" |
| 2026-12-30 | "the new plan shoudl also incorporate a guildhouse for the rare devisers" |
| 2026-12-30 | "you may want to try as-built tool" |
| 2026-12-30 | "also whoever makes it should reference the lore updates in the other in-progress branches. strongbow is one of the origins of the xanadui people, once abandoned, now re-occupied" |
| 2026-12-30 | "strongbow ----> gihon, strongbow was reoccupied as a place of refuge during the great lizardman invasion" |
| **2026-12-30** | **"the way i see it, after the cataclysm the survivors of strongbow and theodiga fanned out into the countryside and left the arcologies more or less abandoned. in subsequent generations certain levels have been re-occupied and a subset of people truly live and work in them again, but most of the structure is in ruins (potentially lootable by player - with most rewarding loot hid deepest behind the most obstacles and hazards)"** |
| 2026-12-30 | "add as todo in handoff", asked whether these rulings on Strongbow's history should go into `LORE.md`: whoever builds this writes them in (section 13, step 1b) |
| 2026-12-27 | The two kingdoms, the invasion about 800 years ago, the first Sultan: `LORE.md` 6.13 on the Citadel's branch (section 3) |
| 2026-12-23 | "wire in town, hamlet and arcology interiors"; the hill is not drawn inside a house in the hillside, as Kenshi does |
| 2026-12-22 | The full design at "69% size", the land left as it is; "refit the lifts, rooms, caravan and rail line onto the full design"; "if need be, we can adjust the number of floors/window rows rather than make things awkwardly sized for people" |
| 2026-12-10 | No black void doors or windows: every opening is a door, shutter, grille or pane, open or shut (`openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md`) |
| 2026-11-16 | Power in Xanadu outside Qiblai: "only the major avenues of large settlements, for defense, and in the richest of homes". Strongbow has a share of the oil and a generator (`core/region/data/xan-tune.js`, `T.lit`). **So nearly every lamp here is a flame** |
| 2026-11-11 | At most about 7,000 people. "Large parts will be uninhabited and maybe cut off from each other." Xanadu uses the structure up to the first three terraces, "though even that portion has damaged and unreclaimed areas" |
| 2026-11-11 | "The bottom portion should be more elaborate and have an actual lobby." Girder-style lifts across the gaps; the elevator goes round the gaps, past the outcasts, never through the Order's tower; tolls below and above |
| 2026-11-11 | The Rift line is abandoned; the terminus hall is a ruin the town builds over. Outcasts hold the upper Spine, by rope ways of their own. The Order now and then uses the Nock for hot-air balloons and signals; it is sealed in its tower |
| 2026-11-11 | Scrap Xanadu: "Unlike the post-apoc set, there is nothing ramshackle about them, they incorporate reclaimed materials in a well-ordered and vaguely orientalist way." The poor: "more clearly reclaimed and a bit more ramshackle, with fewer after-market modifications, but still tastefully arranged" |

**What the bold row changes.** `settlements/strongbow/AREAS.md` has people in 54 % of the floor that is left without the tower, the Nock and the Spine's lost head (474,757 of 886,760 page m²), and today's code furnishes 22 storeys of drums. Both are too much. Fewer levels, done well; the rest left as it broke.

What the owner said of the Citadel of Erehwon (its branch's hand-off, section 2) holds for anything Xanadui: "clearly a plausible building made out of locally available materials"; "I'd prefer to avoid it looking like a kid's show"; "Xanadu is meant to be extravagant and colorful"; "this does not look like
a useable staircase". The Citadel's reading of it has served well: *childish is a matter of shape and flatness, never of colour.*

Still *proposed* in the older papers, so not yet lore: who the outcasts are; the fire in what they call the east wing (the south block, section 15, trap 4) and in the run between T2 and T3; the balloon shed and the signal mast.

## 3. Whose house it is

### Its history, for the builder

| When | What | How sure | What it has left in the rooms |
|---|---|---|---|
| Before | The Ancients build a town up a cliff and light it with mirrors | canon | seamless walls, everything a little too large, light strips long dead |
| At least 1,000 years ago | The Cataclysm. The tower leans, the Spine's head tears off, the lower hull falls. **The survivors go out into the country and found Gihon**; the arcology stands more or less empty | ruled | openings without doors. *Proposed:* they took their doors along |
| About 800 years ago | **The Lizardmen break Gihon, and its people flee back into Strongbow** | ruled | low walls of mud and brushwood dividing large rooms, hearth beside hearth |
| Then | A rope is let down through the hole in T2, out of sight of the plain, for whoever comes. When the Lizardmen come up after them, they go higher and burn the run between T2 and T3 behind them. One stays below and feeds the fire | *proposed* | a beam with grooves a fist deep; the burned run |
| Since then | The Sultanate: the lifts, the tolls, the garrison. **Over the generations certain levels are lived and worked in again; most is a ruin** | ruled | frames, courses, colour, warm light; and black beyond the last lamp |
| Nine years ago | The Devisers break into the burned run from their cellar, tell nobody, and carry something up | *proposed* | section 7 |

### Where the lore is

`LORE.md` wins over any branch's texts, and the rulings of section 2 over `LORE.md` until they are written into it. To read a file of a branch: `git fetch origin <branch>`, then `git show origin/<branch>:<file>`.

| Branch | File | What concerns Strongbow |
|---|---|---|
| `main` | `LORE.md` | section 0: what a delve is ("There are traps the ancients laid; there are hazards from 1000 years of decay and neglect; and there may be inhabitants none too pleased to find you there"); 4: dead light strips and warm fires against them; 6.13: Xanadu, its faith, its merchant houses. Of the arcologies it names only Theodiga as the people's origin; 6.20: the Lizardmen |
| `claude/eloquent-carson-vwlgqz` (the Citadel) | `LORE.md`, `godot/citadel/cd_words.gd`, `godot/citadel/PLAN.md` | **6.13 "History: the two kingdoms, the invasion and the Sultanate" [the owner, 2026-12-27]** and 6.20 "The great invasion"; the empty chair of Gihon; the hall where what was found of Gihon's kings stands "in the order of the road: upward"; a year in the annals with a line inked out |
| `claude/busy-franklin-pxu0pt` (Longsong) | `godot/longsong/wip/ref/digest_world.md`, `digest_valley.md`, `digest_order.md`; `godot/longsong/ls_books_order.gd`, `ls_books_world.gd` | the war as the Order remembers it; what the Lizardmen are like in war; the road from Longsong to the lip; and a chapter on Strongbow in the book "Nine arcologies, visited" |
| `claude/gallant-edison-k45tuk` (the fold) | `lore/XANADU-PRIMER.md` | Strongbow in three sentences: most of its people at the foot, tolls at both ends, outcasts in the broken upper levels; the Devisers' main house and summer expeditions |
| `main`, since 2026-12-29 (the Black Ninth) | `godot/black_ninth/` | what that house holds of Strongbow's: section 10 |

**Where they contradict each other or the ruling**
- *Who founded which kingdom.* The Citadel's sentence puts Theodiga and Gihon first in their pairs and so reads the wrong way round; its open list and Longsong's digest call it undecided. It is decided: Strongbow's people founded Gihon, so Theodiga's founded Erewhon. A text that says otherwise is out of date.
- *How many kings of Gihon died.* Six in one summer (the Citadel), four within eleven days (Longsong). **Give no number.**
- *Where the Xanadui come from.* `main` and the primer say Theodiga. It is one of two.

**To do: write it into `LORE.md`** [the owner, 2026-12-30: "add as todo in handoff"]. It is step 1b of section 13. Five places, of which only the first two are on `main`:

| Where in `LORE.md` | What |
|---|---|
| 6.13, "Origins" | In place of its first sentence (the names out of *Kubla Khan* stay): *The Xanadui descend from the survivors of two arcologies: **Theodiga**, the Ancient dam arcology at the valley mouth that harnessed the cascade (§4), and **Strongbow**, the cliff arcology on the scarp between Xanadu and the Oidong Valley. After the Cataclysm they fanned out into the countryside and left the arcologies more or less abandoned; Strongbow's founded the Kingdom of Gihon, Theodiga's the Kingdom of Erewhon. When the Lizardmen broke Gihon, about 800 years ago, its people took refuge in Strongbow. In the generations since, certain levels have been re-occupied and a subset of people truly live and work in them again, but most of the structure is in ruins. [the owner, 2026-12-30]* |
| 6.13, the faith, "Theodiga" | "the arcology the Xanadui come from" becomes "one of the two arcologies the Xanadui come from" |
| 6.13, "The two kingdoms" (the Citadel's branch) | who founded which: Strongbow's people Gihon, Theodiga's Erewhon |
| 6.20, "The great invasion" (the Citadel's branch) | Gihon's people took refuge in Strongbow |
| the open questions at the end, "The Sultanate's history" (the Citadel's branch) | "which of the two arcologies' peoples founded which kingdom" goes: it is decided |

In the same commit, two papers that repeat the old sentence: `kits/qiblai/PLAN.md` (section 2a, "The dome on earth") and `kits/ancients/NOTES.md` ("Theodiga: the Dome on the Water"). That Theodiga is the dome on earth stays as it is.

If the Citadel's branch is on `main` when you start, do all five. If not, do the first two and name the other three in your report. Its history stands directly under "Origins", so when the two meet git reports one conflict there (tried on 2026-12-30); both sides stay.

**Leave open, here and in every text:** what the cold thing in the Devisers' hall is; how many kings there were; any emblem of Gihon or Erewhon on the refuge's things; who may sit in Gihon's chair; and what `LORE.md` 6.20 keeps as the author's secret, "never spelled out to the player".

*Who knows what, today (proposed):* the town knows there was a refuge and is proud of it. That the house had been their own before that is in the Monks' books, and nobody has asked.

## 4. What stands today

### The building, from the foot up

It hangs before a cliff 623 m high, in a bay the Ancients cut into the rock. Heights are the open world's metres over the foot.

| Height | What it is | Whose it is |
|---|---|---|
| 0 to 25 | **The foot**: the lobby, a round hall 83 m across; the terminus hall of a dead railway; three blocks: the north one the governor's and the garrison's, the south one the Salvagers', the back one granary and homes | Xanadu's |
| 29 to 73 | **The Spine**: drums 50 m across, one above the other before the rock. Here drums 6.1 and 6.0 | Xanadu's |
| 75 | **T1**, the lowest terrace: a round deck wider than the drums, with a ring of pavilions on it | Xanadu's |
| 79 to 116 | Drums 5.1 and 5.0 | Xanadu's |
| 118 | **T2** | Xanadu's |
| 122 to 157 | Drums 4.1 and 4.0: **the burned run**, sealed | nobody's |
| 159 | **T3**, the highest terrace the Sultanate lives on | Xanadu's, half of it |
| 163 to 201 | Drums 3.1 and 3.0, and T4 | **the outcasts'**, beyond the Sultan's law |
| 205 to 295 | Two drums, T5, three drums, and the break: the Spine's head has come down | the salvagers' faces, then nobody's |
| 104, 187, 270 | **The galleries**, cut along the cliff's face on both sides of the Spine | the older plan has homes in two of them; here all six are ruin |
| 360 | **The Nock**, a deck across the bay | the Order's; its north end, walled off, is the lifts' landing |
| 345 to 664 | **The tower**, leaning, its crown higher than the plateau | **the Order's**: the History Monks of Longsong live in its top, from 598 up, and keep the rest sealed |
| 623 | **The lip**: the plateau's edge, the toll post, the mirrors, the road to Longsong | Xanadu's |

One goes up by seven hauled stages: L1 to T1, L2 by way of T2 to T3, and the wall lifts W1 to W5 up the north side of the bay, past the outcasts and the tower. L3, from T3 to T5, is the salvagers'. Of the wall lifts only W1 stands in the open world today.

### The code

| File | What it does |
|---|---|
| `godot/xanadu/xa_strongbow_mount.gd` | **The one that counts.** Puts the arcology up in the open world: the design's export at one scale, on a worker, when the eye comes within 9 km (`mount_r`), and takes it down past 16 km (`drop_r`). Order in `build_now()`: the export, the town's plots, the doors cut (`SbRefit.cuts` and `SbRooms.cuts`), colliders, houses, rooms, lifts and halls. It asks four things of its region: `height_at`, `add_shape`, `set_house_mask`, `house_sd` |
| `godot/strongbow/sb_rooms.gd` | **What you replace, part by part.** The inside: four drums (22 storeys of 24 equal rooms round a gallery and an open well), the pavilion rings of T1 to T3 (29 rooms each), three foot blocks on corridors |
| `godot/strongbow/sb_furnish.gd`, `godot/xanadu/xa_furnish.gd` | Fixed tables of furniture, a room at a time when the eye is near; lamps from one pool |
| `godot/strongbow/sb_refit.gd` | Three working lifts (L1 from the lobby past two drums to T1 and one drum more; L2 in two stages to T2 and T3; W1, the first of the wall lifts), two furnished halls (one in the lobby, the customs hall on the lip), the caravan, the derelict train |
| `godot/strongbow/sb_human.gd`, `sb_homes.gd`, `sb_inner.gd` | The town's houses at people's size, whole from the kit's pack, with their insides |
| `godot/tests/xanadu_strongbow_test.gd` | About 150 checks on all this, most with a negative |
| `godot/strongbow/sb_arcology.gd`, `sb_sim.gd`, `strongbow.tscn` | **The old stand-in** with its own scene. Not what the owner means; do not work in it |

**Nobody lives there in the open world.** `SWEEP-2026-12-17.md` lists sims for the placed towns as open; Erehwon's and Longsong's have come since, Strongbow's has not.

### The shell: seven facts that change plans

All *measured*; the rest is in `SHELL-AS-BUILT.md`. What a page's paper says of a floor, a stair or a court may not be there.

1. **The great stair ends in the air**, 4.1 m under the first drum, and that drum's floor is closed. Nothing but lift L1 joins the lobby to the storeys above.
2. **Only the lowest four drums have storeys.** The burned run and the outcasts' drums are empty tubes.
3. **T2 has a hole**: a crescent up to 9.1 m wide between its court and its ring, on the rock's side. It is 102 m down to the roof of the foot's back block, and nothing stops a visitor.
4. **T3's court lies 3.2 m lower than its ring: it is the lid of the burned drum.** A closed, leaning tube stands in its middle, and the outcasts' lowest drum covers 61 % of it.
5. **Under the ring of every terrace lies a hollow nobody uses.** At T3 it is 3.1 m high at the court's level and opens on the court: a second storey for the asking.
6. **Of the terminus hall 80 m of 185 stand**, open at the northern end to the sky and the wreck.
7. **There are no vaults under the podium.** The paper has them; the open world's ground is filled to the floor.

### What it looks like

There are 33 views in `godot/strongbow/tools/views_today.json`; all were shot and looked at.

- **Lobby:** splendid bones: a white panelled core, the stair climbing round it, broken galleries, red rock through empty frames. But the bazaar is forty flat coloured slabs hanging in the air without posts, the floor is empty, and its glass front is a patchwork of *opaque* sand and teal boards.
- **Drums:** the same picture on 22 storeys. Furniture in flat pink, cyan and yellow: the kids' show the owner does not want. Bedrooms identical to the last pillow.
- **Block corridors:** a long bare white tube. **Terminus hall:** a dark vault, blue plank platforms, the serai's blank back.
- **T1 to T3:** "garden terraces" without a garden: a panelled dish, a blank curved wall, 29 equal rooms with six pink beds.
- **Lip customs hall:** the best room of them: a patterned ceiling, stone columns, barrels.
- **The town outside, with its houses whole, is good**, and shows what the style is in the engine: battered whitewash, a maroon band, white and green panels in checker courses, red window frames with bronze grilles, green columns with bronze collars, glass lanterns and domes. The arcology's inside has none of it.

In one sentence: sound, walkable, furnished, and the same everywhere: no room with an idea, no light with a cause, nothing told of the ruin, nobody at home.

## 5. The direction (*proposed*)

> **A rope was let down here once for anybody who came. Now there are seven of them, and at each somebody takes a little of what you carry. Beyond the last lamp most of it is ruin.**

From sanctuary to toll station: that is what a visitor should come to feel without being told. And a machine for going up that no longer goes by itself: whatever rises here is hauled by hand.

### Whose hand was it?

| Hand | How one knows it |
|---|---|
| The Ancients | pale, exact, seamless, curved, too large |
| Those who left | what is missing: sockets without a door |
| **The refuge** | haste and crowding: low walls of mud and brushwood set straight against the shell, many hearths side by side, hooks and niches where a hand wants them |
| What broke it | char, tilt, fresh edges, a thousand years of rain |
| **The Sultanate** | in courses, framed, dressed, coloured, warm |
| The outcasts | rope, felt, smoke-black |

Every room shows at least three of them, and one can always say whose a thing is.

**The rule of the hand's breadth.** The Sultanate never repairs the shell to look whole. Its work stands *inside* the shell on its own feet, a hand's breadth clear of it, touches it at few places, and shows at each how it is held. The refuge did the opposite, because it had no time. The rule also spares you trouble: a new wall that does not touch a 69 % shell at an odd
angle cannot flicker against it or stick through it.

**The style's own rules** (`PLAN-SCRAP.md`): shell panels as facings in regular courses with shadow joints, never cut, bent, lapped or nailed over a hole; copper panels as green drums banded in bronze, never rust as a colour; glass in lanterns, domes and bronze grilles, never broken panes; girders as dressed columns with collars and brackets, never raw stubs; cable as
balustrades, taut. **The poor** use pieces as found, whole and square, one cloth to a house, ends closed with mud and bottle-ends, no lamps.

**Where the style comes from.** Under every Xanadui parapet runs a maroon band of bundled twigs (`kits/xanadu/src/72-xa-helpers.js`). It began here, as brushwood stuffed between a refuge wall and the Ancients' ceiling. Show the brushwood once, in a dark storey, and say nothing.

**Colour is where people are.** The ruin stays pale, grey and black, so that a lit red doorway means somebody.

### What runs through the whole house

- **The rope.** Seven hauled stages lead from the lobby to the lip: L1, L2 and the wall lifts W1 to W5. One maroon hauling rope is seen in every zone, and when a cage moves somewhere, it moves here. It is the way on. The capstans have eight bars, as the Wheel has eight spokes, and the crews walk to the Song; each turn counts as merit. At the lobby's toll hangs the first rope of all, "the
  King's Rope", painted maroon by order. Where hands have worn the paint away it is black yak hair: whose that is, section 10 says and nobody here does.
- **The rhyme.** Children count out by it at the foot of the great stair, and the lift crews load by it:

  > One for the door and two for the pot,
  > three for the goat and four for the cot,
  > five for the lamp and six for the stone,
  > seven go up, and one stays home.

  The numbers are how many bearers each thing takes; the engine reckons the same way (`KInventory.can_lift`). On the way up one meets the things in this order (section 6), and in the ruin the numbers stand in chalk beside doors (section 8). The one who stayed home is in the burned run.
- **The cup.** At every table stands one cup more than there are people, upside down: "for the one who stayed home". Nobody can say who that was.
- **The hands.** The maroon stripe round the lobby's white core turns out, close up, to be thousands of handprints, one for everybody who came up. [E] lays yours on it.

**The visitor** is a carrier from the Gihon country with one crate on their back, bound for the lip. Not an official, a pilgrim or a valuer (the other three houses have those), but somebody who judges a place by what it weighs, what has been mended and who has not been paid. Dry, tired, observant. They know the rhyme from a grandmother and have never wondered about it. "Two for a pot of that size is right. Three for a goat,
on stairs. I had never thought about it as work." "Hinges. I stopped counting at two hundred." "Washed, and put upside down to dry."

## 6. The levels people live in

**Which** (*proposed*): the foot; **nine of the lower Spine's 22 storeys**, those where a cage stops or a stair arrives and their neighbours (three in drum 6.1, two each in 6.0, 5.1 and 5.0); the gardens of T1 and T2; the western half of T3's ring; the landings of the wall lifts; the lip. Between them it is dark, and the cage goes past dark storeys without stopping. From the plain at night: a few lit bands,
one above the other, in a black cliff. The drawing: `settlements/strongbow/floors/levels.svg`, the whole building from the plain, with what is lived in and the ruin's eight places.

That is 216 rooms in the drums instead of 528. At three or four to a room it is 650 to 860 people where the older plan has 1,750 (*reckoned*). The total of about 7,000 in and around Strongbow stays: the others live in the town below and the country round it. `CENSUS.md` keeps its trades; its homes move down the hill.

| Place | Image | Light and its cause | What it tells |
|---|---|---|---|
| **The lobby, a bazaar** (83 m across, 25.8 m high) | A small town of two-storey shops on the round floor; above it the great stair climbs round the white core and stops in the air | A ring of daylight round the foot of the first drum, which hangs 3.2 m over the open roof. From early afternoon the sun through the west front: make its opaque boards **coloured glass**, and patches of sand and teal climb the core as the sun goes down | The stripe of hands. The refuge cut away the stair's last stretch so that nobody could follow; today a ladder leads over the gap, and at night it is still drawn up. The toll and the King's Rope. The Devisers' window (section 7). A stall that sells what has fallen down the lift shaft, by the bowl |
| **The terminus hall** (80 m of 185) | Caravans camped on the platforms of a station without a line | The open northern end; at night, fires on the platforms | The serai; a carriage that is somebody's house. The last lamp stands where the platforms end (section 8) |
| **The governor's wing and the garrison** (the north block) | A long table laid for five captains, four places used | One tall window. The office next door is cold | The paymaster's office: tidy, and a clean square on the floor where the stove stood (section 10) |
| **The Salvagers' yard** (the south block) | A white hull panel twelve metres long on trestles, being sawn into courses | Dusty shafts through the saw shed's roof | Where all the panels in the town come from. Two burned storeys above, boarded up; one smells them |
| **The lit storeys** (nine) | A well with a street round it: washing, baskets, ropes. Above and below, black | A dusk all day: lit doorways round a dim well, and L1's cage as a lantern going by | *One for the door:* in 6.1 every home has a small painted village door, no two alike, set in a tall pale opening closed with mud and brushwood. *Two for the pot:* in 6.0 the great pot hangs from a carrying pole, worn thin at both ends. *Three for the goat:* 5.1 keeps them. *Four for the cot:* in 5.0 there is a school, and in its door post children's heights are cut, the lowest row with one knife on one day, the last this spring |
| **T1, the market garden** | Beds of carried soil in hull panels, bean poles on cable | Open to the afternoon; drum 5.1 hangs 3 m over its middle | The change from L1 to L2: tea, benches, the second toll. Every handful of soil came up in a basket |
| **T2, the old landing** | **The hole in the floor**, and over it a beam with grooves a fist deep. 102 m below, the roofs behind the foot | Grey light from below, on the side of the rock, where one expects none | Here the rope came down for whoever came. *Five for the lamp:* it stands beside the beam, with four screens that hid it from the plain. On the west side the best homes in Strongbow: air, sun, and nobody lives above the burned run |
| **T3, the hub, with the Devisers' house** | section 7 | sections 7 and 9 | *Six for the stone:* the millstone at the tea house, with six rope grooves. Six ways meet here |
| **The capstan rooms of the wall lifts** (W1 to W5) | A house pegged to a cliff, and in it eight people walking round a drum | The west by day; at night one lamp a landing: from the plain, a row of lights one above the other | The Song keeps the step. The Nock's landing is walled off from the Order: a door without a handle on this side |
| **The lip** | One comes out of the rock into the light, and the valley lies before one | The whole sky, for the first time | The customs again. Nine mirrors at the edge, and 159 posts with nothing on them |

**The nine must not be one storey nine times.** Homes, workshops, a caravan people's floor, a school; in every drum two storeys thrown into one for something tall (a loom, a bath). Furnish by household, from the sim's own people, not by `i % size`. Every closed door says why it is closed (the Sanctum's rule).

## 7. The guildhouse of the Rare Devisers

*That there is one is ruled [the owner, 2026-12-30]. Everything else in this section is proposed, except where a source is named or a number is measured. The drawing: `settlements/strongbow/floors/T3-devisers.svg`, a section and a plan at one scale.*

### Who they are, and why they would want Strongbow

- One of Xanadu's three merchant houses (`LORE.md` 6.13): their "specialty is running the expeditions to the Godshearth"; "the rare devisers will have their main guild house at Theodiga; they are royally licensed in the scrap and rare artifact trade" [the owner, 2026-11-16; the words are in `core/simulation/PROPOSAL-XANADU.md`]. In Xanadui, *Rer Ḍiwāijar-āl*
  (`core/names/30-names-cultures.js`). The name is the poem's: "a miracle of rare device". Only the History Monks know that it is a poem.
- Their houses so far (`xan-tune.js`, `T.devisers`): Theodiga 80 people, Thalaba 40, a factor's house at Erehwon 15; and the camp at the Godshearth in the season. **That camp stands in the engine** (`godot/devisers_camp.tscn`, `godot/xanadu/xa_devisers_camp.gd`), with a counting house and a strongroom one can walk into: look at them first, so that the two are one house's.
  Of a Godshearth haul the Sultan takes "10% of the overall haul and 20% of the rarities" [the owner, 2026-11-16; same paper].
- **Strongbow's papers do not have them because they are older**: 2026-11-11, five days before the owner's words. Later papers do: the Devisers hire musketeers at Strongbow's muster courts (`core/region/MERCENARIES-SCOPE.md`).
- *How one recognises them elsewhere:* at Theodiga a lodge at the mouth of a dead bore, stores and an assay hall, nine lamps down the first stretch, and **a licence gate** beyond which it is dark (`settlements/theodiga/PLAN.md`); at Thalaba a hall over a counting room where the licence is cut (`settlements/thalaba/src/89t2-tb-interiors.js`).
- **Why here.** The Salvagers may quarry the hull. What has been shut since the Ancients may be opened only under the Devisers' licence, and Strongbow is full of shut doors. So their house is **the hub of every delve** (section 8): the licence, the map, the hired bearers, the assay, the buyer, and the book in which it is written who came back.

### Where: the western third of T3's ring

A yard beside the Salvagers' would be one more yard; a house on the plaza would not need the arcology. T3 is the last place the owner's ruling lets Xanadu live, the older plan calls it "half reclaimed", and **whoever and whatever moves between Xanadu and the Oidong Valley passes its door**: lift L2 from below, L3 from the salvagers' faces, the bridge to the wall lifts, the bridge to an empty gallery, and the two
barred stairs to the burned run and to the outcasts. The ring has one way through, in the south, so the road from L2 to the wall lifts goes round on the open deck along the west front. It has the afternoon's sun, and the morning's too, by mirror (section 9).

**The shell gives it a section, and everything lies on one west-east line** (*measured*): the plain, the open deck (8.7 m), the ring (12.4 m deep), a cloister 2 m wide, the garden 3.2 m lower on the lid of the burned drum, and the leaning white tube with the outcasts' drum on its head. Under the ring, level with the garden, lies the unused hollow. **Outcasts above, a garden between, burnt rooms
beneath, and a house with the only sun.**

Thirty wedges of 12 degrees; wedge *i* stands at 0.66 + 12 *i* degrees, so 90, between 7 and 8, is dead west. Over wedges 4 to 21 there is nothing but sky, so the house may rise.

| Wedge | On the ring's floor (ceilings up to 4.7 m) | One storey down, level with the garden (3.1 m high) | Counted for |
|---|---|---|---|
| 1, 2 | the garrison's: guard and permits at the lifts | | |
| 3 | **the Licence Gate**: porter's lodge, the lamp row, benches for those who wait; bearers stand here for hire | | 2 porters; 9 lamps, as at Theodiga |
| 4 | **the sorting floor**, its wide door to the deck where L3's loads come in | the sealed store | 16 benches |
| 5 | **the assay hall** | | 3 balances, one furnace |
| 6 | **the register**: the clerks, the licence book, a window on the deck where a carrier shows what they have | its old books | 8 desks |
| **7, 8** | **the Hall of the Device**: 16.6 m at the front, 12.4 m deep, under a glass dome on bronze ribs | the members' hall and the kitchen, laid out round a plastered shaft without a door that nobody sits with their back to | 40 people in two sittings of 20 |
| 9 | **the vitrines**, seen from the deck through bronze grilles | the strongroom; in its floor a hatch to the cellar | what is for sale, and what is not |
| 10, 11 | **the devising workshop** | beds | 12 benches; 24 beds, the others live on T2 |
| 12 | the factor's own room, over the way to the bridge | beds | |
| 13 to 17 | tea house, toll, lift crew | | |
| 18 to 29 | gutted: open first, then low and dark under the drum | | |

**Two fronts.** To the deck an arcade in scrap Xanadu, for everybody who goes by. To the garden the cloister, for the house; it wants a balustrade of taut cable.

**About 40 people**: a factor, 2 licence keepers, 6 clerks, 3 assayers, 8 devisers, 6 apprentices, 5 haulers, 3 lamp-men, 2 mirror-keepers, 2 porters, 2 cooks. `CENSUS.md` already has "the guild's clerks and licence keepers", 40 people, on the Salvagers' side: they are these, and nobody is added. `core/hall` counts a hall's rooms from its members
(`node core/hall/tools/hall.js --trade salvagers --rank hall`: 277 m² for 37). It has no Devisers; use its way of counting and check yours by script.

**Downstairs, in the lobby's first gallery: the window.** One counter among the money changers, where a load of scrap gets its seal before it leaves by the road, and a board of pictures: what must be shown. The visitor meets the guild there an hour before the house.

### The Hall of the Device

**Image:** a round floor under a glass dome, full morning sun, and in the middle of it a thing the size of a great bell, an Ancient vessel, **white with frost. The sun is on it, and the frost does not melt.**

- **The light has a reason.** The mirrors on the brink were not set up to light a room but to thaw it. Each spring the house has bought one more. On the floor round the vessel are nine chalk rings with nine marks, and a tenth ring without one. The Sultan's share of a rarity falls due when it is opened; his assessor comes every spring and waits. That is why it stands where everybody can see it.
- **The room has a tide.** At night the frost creeps out over the floor. When the beam comes, its edge draws back, by noon to the vessel's foot, and there it stops. (One radius by the hour, in the floor's shader. The drain in the floor is dry and dusty.)
- **People use it.** The members sit with their backs to it, their faces in the sun. The porter lets the old in from the deck to get warm. In the afternoon the sun itself stands in the front windows, and the mirror-keepers go to eat.
- **The crate** on the visitor's back holds the tenth mirror. When it is up on the brink, the hall is brighter by a ninth, and one can go back down and see that it has made no difference.

### Below: the cellar, the hole, the burned run

- **The cellar** lies in the bowl under wedges 7 to 9. Its inner wall is the burned drum's own. In it is a hole, walled up again in new courses, as wide as the thing in the Hall, with a low door left in it. From the cellar a shaft 2.6 m wide goes up through the members' hall to the lid the vessel stands on. The cook sends the carrier down for a sack of beans.
- **Behind the door, the burned run**: burnt galleries round a well 33 m across and 16.6 m deep, fallen in; and in the middle of the well **one white stack of six floors, six metres across, that did not burn.** On its top a clean floor, a table with one washed cup upside down, and a round mark where something stood. From the hole new planks lead over to it, neat and swept. From the other side comes the old
  stair out of the leaning tube, barred above, its dust unbroken. **Under this drum lies a second one as large**, where the fire was fed. In the shell the floor between them is closed (*measured*), as is every floor and lid of the run, so the hole in it is yours to cut. No planks lead there (section 8, place 6).
- **In the ash, hinges, always in pairs, by the hundred.** They burned their doors. A jar has burst, and the beans in it are black and white, like the cook's.
- **The register, if one has read it before,** says of nine years ago: the vessel, "from the faces above"; "hinges, iron, passed to the Salvagers as scrap"; "one cup: entered, struck out, put back". The hinges hang again, black from the fire, on new doors in the drums.
- **Why the house keeps quiet:** its licence is for the Ancients' relics. If this became known as the people's own first refuge, it would fall to the temple. *And what no text says:* they are doing their best to thaw the thing that once held the stair, in years when the raids come nearer again.

| In the hall | In the burned run | In the garden and the drums | On the lip |
|---|---|---|---|
| a vessel that will not thaw in the sun | a circle the fire could not enter, and nothing in it but a table and a cup | black and white beans; new doors on burnt hinges | nine mirrors at the edge |

None of the four says anything about the others. **What the vessel is stays unanswered**, as in `settlements/xanadu/QUEST-HOOKS.md` ("What keeps the cold is not answered here") and in the Citadel's oldest ice. Ask the owner before anybody explains it.

### What is there already

- **Dress:** `house_rare_devisers` (a coat hung with clearance plaques, a felt hat with a moonglass lamp and a mask, a carrying frame) and `rare_deviser_theodiga` in `godot/data/characters/godot_native_peoples.json`; `deviser_licence_keeper` in `core/charactermodels/data/peoples.json`.
- **For their hands:** `xg_deviser_licence_plaque`, `hist_lead_relic_caddy`, `azure_wax_tablet_diptych`, `crimson_speculum_spyglass`, `xan_mint_assay_balance`. Like all pieces of the characters the models are not in git; two scripts make them: `godot/tools/godot_native_garments/xanadu_guild_props_native.py` the first, `core/charactermodels/tools/build_xanadu_oidong_props.py` the other four.
- **Furniture of their own**, in the catalogue and in the engine's props (`godot/data/vehicles/catalog-props.glb.json`): `xanadu_devisers_artifact_vitrine`, a glass case of numbered salvage, and `xanadu_devisers_licence_register`, a lectern with the licences in force.
- **Goods:** in `godot/data/props/trade/`: `theodiga_deviser_artifact_crate.glb`, `theodiga_reagent_case.glb`, `ancient_relic_numbered_crate.glb`, `ancient_salvage_crate.glb`.
- **Stations** (`godot/krator/hero_station_rig.gd`): `xau_sultans_assay_balance_case`, `xg_strongwall_assay_furnace_rig`, `lightwall_lapidary_wheel`, `lw_crystal_opal_lens_lapidary_rig`, `lw_stair_foot_fifth_assay_balance_rig`.
- **A second thread, if you want one** (*proposed* in `kits/xanadu/PLAN-LEFT-BEHIND.md`): eleven years ago fourteen people were left behind at the Godshearth and written off as dead. One page of the register has fourteen names struck out in one line of ink. Nobody in the house mentions it.

**The guildhouse is done when** somebody who has never heard of the Devisers can walk in from the deck and say, without a text, what they do, what they are afraid of losing, and that the thing in the middle is wrong.

## 8. The ruin, for whoever goes in

*Ruled: most of the structure is ruin, the player may loot it, and the best lies deepest, behind the most obstacles and hazards [the owner, 2026-12-30]. How, is proposed.*

**Deepest means farthest from the last lamp, not lowest.** Some of it is overhead.

### The rules

1. **The last lamp.** Every border between a lived-in level and the ruin is one tended lamp and somebody who trims it. Beyond it there is no light but your own. (At Theodiga nine lamps, a licence gate, then the dark.)
2. **Weight ties the story to the play.** Goods have a mass here (`godot/krator/CARGO.md`), a body has a lift and a burden (`godot/krator/items/kinventory.gd`), and a floor can give way under a set load (below). So **the way in holds, and the way out does not, with what you carry.** Chalk strokes beside a door say how many the floor behind it will bear, by the rhyme. Then
   one can leave something, hire bearers at the Licence Gate and carry it out in parts, take the longer way, or call for a rope.
3. **One danger a place, and it gives itself away first:** dust trickles before a slab moves, a lamp burns low before the air is bad, water stains stand higher than the water.
4. **The farther, the better and the worse.** Near the lamps eight hundred years of children have been. What is worth having lies behind something that took them too long, weighed too much, or killed the last one who tried; and that one is still there.
5. **It has to come out past seven tolls.** By the book: declared at the Devisers' window, weighed, the Sultan's share taken. Or by the outcasts' basket at night, paid in kind. Both are places, not menus.
6. **Dead is dead.** The Ancients' light strips are out. Once, in the farthest corner of a place, one still glows (`LORE.md` section 4 allows it): that is how one knows one has got there.
7. **Few and quiet others.** Outcasts, small animals, and perhaps one Ancient sweeper (`an_sweeper` in `godot/data/vehicles/mechs.glb`) that has kept a dark storey spotless round the refuge's hearths all this time. Nothing from other worlds: outside the Ancient's Valley the owner lets those through at three named sites and nowhere else (`core/delve/README.md`).
8. **What is taken stays taken**, what has fallen stays fallen: state by id (section 11, point 7).
9. **What one wears opens what lies deeper**, not a level or a number. Two lights: a lantern burns low before the air is bad, so it warns, and then one has to turn back; the Devisers' hat with its cold lamp and its mask lets one through and warns of nothing. The Licence Gate hires it out against a pledge. (`KHazardExposure.guard`, `godot/krator/hazard/khazard_exposure.gd`, is what gear keeps out, for dust, bad air, heat
   and cold as fields, not for a `gas` record; nothing sets it from the clothes yet.)

### The places, from the lamp inward

| | Where | Way in, and what is in the way | What hurts | What is found |
|---|---|---|---|---|
| **1** | **The hall's crushed end**: 105 m of station under the fallen hull | from the last lamp on the platforms; a way through hollow pieces of hull | slabs that shift | glass, scrap, a carriage's lockers; what carters hid. The place everybody tries first |
| **2** | **The dark storeys** of the lower Spine (13) | an opening closed with mud and brushwood; or off the cage between two stops | floors that bear a person and not a load; the open well | what the refuge left. Behind a lining, once in a while, something older |
| 3 | The two burned storeys of the south block | a boarded stair out of the workshops | soot, weak floors | the Salvagers' own lost stock, and why they do not mention it |
| 4 | The face galleries beside the Spine | the bridge from T3 to the empty gallery; a gap | wind, a long fall | instruments that looked out over the plain |
| 5 | The vaults under the podium | a hatch in the Cistern Pavilion; a pump somebody has to keep going. Still to be dug: section 18, 8 | dark water to the chest | sealed stores: the paper's one untouched place (`core/region/RELICS-SCOPE.md`) |
| **6** | **The burned run**, two drums | *above:* the Devisers' door in the cellar, or the seal on the old stair. *Below:* from the white stack down a rope, through a hole the fire left in the floor | bad air; galleries that hang; below, a floor that bears you and not what you carry | *above:* little to carry off, and the one place that explains the rest (section 7). ***Below:* the best find of the first draft**: what the refuge had brought out of Gihon and could not get any higher, a town's silver and bronze, under the fallen galleries |
| 7 | The upper Spine beyond the outcasts, up to the break | the Salvagers' lift L3 with a permit, or the outcasts' basket without | leaning floors, height | what the Salvagers have not reached |
| 8 | The tower's hundred sealed storeys | the Order's seal | the Order | the greatest prize. The older plan forbids a way in: section 18 |

**The first draft has 1, two or three storeys of 2, and 6 with both its drums.** So the owner's rule is there once, whole: from the last lamp, past everything that can go wrong, to the best there is. That find is the heaviest, and nobody on the way out with it is neutral: the Devisers would rather it had never been found, the temple would claim it, the outcasts let down a rope. Each of the other places
gets a door, a lamp that is out, or a voice that says why not, so that one knows where one has not been.

### What the project has for it

- **A ruin to learn from, on `main`: the wreck at Kyrene's Fall** (`godot/kyrene_fall/`). It is built the way the owner asks here: near the towns most of it was stripped long ago, and the best lies behind everything else. After a long climb come dark rooms. Their passage has fallen in half way; the way round leads through a hall whose floor has dropped out; the last door is locked, its key lies in a safe in a side room, and behind it is what
  one came for. Learn how it plays, not how it looks: its rooms are large, bare and all of one rust. What to take:
  - rooms, walls, doors and fittings as records in one file (`kf_core.gd`);
  - the lamp in the visitor's hand, which lights itself where it is dark (`kf_sites.gd`, `_lamp`; `kf_core.gd`, `dark`);
  - searching with two windows, what lies there and what one carries (`kf_scavenge.gd`); what a thing holds follows from what it is and where it lies, by `KLoot`, and it never fills again (`kf_salvage.gd`);
  - a fall that breaks a leg or kills (`kf_hurt.gd`), and what is kept when one leaves (`kf_save.gd`).

  Its tests are the pattern for yours, each check with its negative: `godot/tests/kyrene_core_test.gd`, `kyrene_salvage_test.gd`, `kyrene_fall_hurt_test.gd`, `kyrene_save_test.gd`.
- **Parts, on `main`:** `core/delve/` (`KDELVE`): a delve as a record of three to eight inside cells, links with real openings, hazards with a tell, guardians with a habit, finds with a mass, and an audit for all of it (`node core/delve/test-delve.js`). `godot/krator/hazard/`: falls, collapse, drowning, gas, cold, slippery floors, with `KHazardWorld` to put them into a scene. `KRuin`: storeys that crack and give way. `godot/krator/interact/`:
  locks (with the key, or picked: that is a model no scene has used yet), loot, carrying. 69 ruin props in seven sets (`godot/krator/ruin_props.gd`); five stations (a shaft winch, a counterweight cage, a bilge pump, a cell door, a camp with map and brazier) under `godot/data/stations/ruins_delve/`.
- **On the fold's branch:** `godot/krator/delve/kdelve_site.gd` draws such a record as rooms with openings by kind, tells, guardians and finds sized by their mass; `godot/tests/ancient_sites_test.gd` proves that an open opening lets a body through and a shut one does not; the plan is `openworld/PLAN-ANCIENT-SITES-10.md`. It draws free-standing sites and puts sunk cells at ground level. **Take its record, audit and tests; draw with this
  building's own mason.**
- **To build first: the floor that goes by weight**, because rule 2 hangs on it. `KHazardSet.step_on(p, mass)` already breaks a crust that is asked to bear too much, but `KHazardWorld.step` calls it without a mass, so everybody weighs 70 kg. Give it the body and `KInventory.gross_kg()`, set the crust's own mass above a person's, and on `crust_broke` take the floor away, its collider with it.
- **Nowhere yet** (searched on `main` and the open branches): going up a ladder or a rope, crouching or crawling in the first person; swimming only as a free glide on the biome testbed's sea floor. `ruins_dungeons_audit.md` plans all of it as `kdelve_move.gd`; the first draft does without: ladders and ropes are a ride by [E] (`haul` in `godot/black_ninth.gd` takes the visitor along a line), and water is never deeper than the chest.

## 9. The light

```
node settlements/strongbow/light_lines.js                                                         # the mirrors
godot --headless --path godot res://strongbow/tools/stand_in_cliff.tscn -- --sun                  # the sun before the face, hour by hour
```

**The face looks west.** At the equinox the front is in shade until about a quarter to one; the late sun stands nearly square before it. The plateau has the sun from its rising. With the high sun (day 90) it comes round at about half past twelve and stands square before the face at 18 h; with the low sun (day 273) it never gets over 5 degrees. The table was made with Strongbow's own place on the map and a stand-in's
air pressure: **read it again in the open world before you build a room on one hour.** From about ten to eleven at the equinox the sun is near the giant (the Dark on other sites): check it here before a text says so.

**The Ancients lit their tower with mirrors on the lip, and most are done for.** Of 370, 108 stand as they were set, 103 are askew, 159 have fallen. None of those standing sees past the plateau's edge to anything below 863 page metres over the foot: they light the top of the tower, where the Order lives, and nothing of Xanadu's.

**But a mirror set up at the very edge reaches down** (*measured*, with rays against everything that is built, for a mirror three page metres out and six over the brink):

| Place | From how much of the edge | How far, how steep | One mirror gives |
|---|---|---|---|
| T3's ring, the middle of its west front (the Hall) | page x 550 to 800 | 627 m, 47 degrees | a patch of 10 by 8 m with about a tenth of the sun |
| T3's deck before it | 300 to 800 | 526 m, 62 degrees | 9 by 7 m, 11 to 12 % |
| the western edge of T3's garden | 640 to 800; four metres further in, nothing | | |
| T1's deck, its outer edge | 200 to 800 | 583 m, 70 degrees | 10 by 7 m, 9 to 10 % |
| the plaza | 180 to 800 | 661 m, 71 degrees | 10 by 8 m, 8 % |
| T2, the lobby's roof | hardly anywhere | | |

**So nine or ten mirrors make one sun, on one room.** That is dear, and somebody has to turn them all day. Whoever does it wants something: section 7 says what. Three things follow that a visitor can find out and no text has to say:
- **One sees the mirrors only from within their beam**: from the middle of the patch there is a star on the brink, too bright to look at. One step aside it goes out.
- **The beam moves in small jerks**, because a hand turns it. It stops at mealtimes.
- **When the salvagers' lift goes by, the hall grows dim for a moment** (*reckoned*: about half the places look through L3's frame).

For the build: the beam comes from the south, a little east of it, at 47 degrees, so it goes through the roof 4.4 m south and 1 m east of where it lands, and the vessel's shadow lies in the lit patch, to the north (*reckoned*). A lamp that stands for the sun has to stand on the line of its ray, far off, its cone no wider than the opening: the light called `noon` in `godot/sanctum/sn_z_lastlight.gd` is 134 m from its window. In the garden only the western
edge ever gets the beam: the beans grow there and nowhere else, ferns elsewhere. The lower storey of the house sees the garden and the white slope but no sky (*reckoned*): lamps burn at its back all day.

**Laws for the lamps** (*proposed*, within the owner's ruling on power): electric light only along the lobby's one avenue from the gate to the core, at the garrison's posts and in the governor's rooms; it is colder, steady and a little ugly, and people do not sit in it. Everywhere else flame, lanterns with opal panes from the Glaziers, hearths, or the sky. A lamp without a cause goes. **Two fires, not to be confused:** the burned run's is
eight hundred years old and smells of nothing; the south block's is recent, and one smells it on the stair.

## 10. Threads that already end here

Other houses have laid these. Tie some of them up; that costs a prop each and makes five buildings one world. Quotes are word for word.

- **The Black Ninth** (`godot/black_ninth/`).
  - "There are four captains at Strongbow. The pay-chest is made out for five, and so are the rations. He has been commended." (`bn_z_s5.gd`; the uniform hangs in *their* wardrobe). *So:* the captains' table is laid for five. The fifth is taken for the cup that stands at every table, and nobody asks.
  - Split tallies "Nos. 4,200 to 4,611": "Whoever has the right half goes through the pass and is not touched… They speak of it in Strongbow as if it were a kind of weather." (`bn_z_kora.gd`). The right halves are in the pockets of whoever paid.
  - Road wardens who were never paid took what was warm: a stove "out of the paymaster's office" (`bn_sim_says.gd`), and "They sent the uniforms… Every spring. They have never once missed the uniforms." *So:* a store full of uniforms, and the clean square on a cold floor.
  - "Forty metres of black yak hair. It has been let down every wall in Strongbow at one time or another." (`bn_wares.gd`). *So:* the King's Rope under its paint. *Proposed:* one night a year a strip of it with nine knots hangs at the foot of the stair, and the captain on duty does not see it. Here it is thanks. In the Citadel the same strip is a threat.
- **The Citadel of Erehwon** (its branch): a folding chair of bronze for Gihon, for whom the usher asks three times before every audience; and the hall of Gihon's kings, "in the order of the road: upward on this side, and then upward on the other. Of the fifth there was only the helmet." (`cd_words.gd`). *Proposed:* that road ended here. In a niche of a dark storey stands a stand for a helmet, and no helmet.
- **Longsong** (its branch): the ninth Order "held the ford below Gihon for five days, so that the others had somewhere to arrive at" (`ls_books_order.gd`). Strongbow is where they arrived. And in "Nine arcologies, visited": "STRONGBOW, which hangs in the cliff under our own valley. We have been going up and down through it for eight hundred years, and it had not occurred to anybody to draw it." (`ls_books_world.gd`). *Proposed:* a patch of wall
  on T3 polished by eight hundred years of Monks' palms. They know whose rooms these are.
- **The Brotherhood of the Two Horns** have a guild house "at the Strongbow gate" with 300 people in the economy (`xan-tune.js`, `horns.strongbow`) and none in Strongbow's paper. Section 18.
- **The Order** in the tower: a balloon over the wall now and then (the rig exists: `strongbow_nock_balloon_rig`). Never a way in, unless the owner says so.

---

# The work

## 11. Into the open world

The Sanctum had a scene to itself. This inside has to come and go with a building that is mounted while the game runs. **The Citadel has done it**, on its branch: read `godot/citadel/cd_mount.gd` (when it comes and goes), `cd_mounted.gd` (its host without a sky, a camera or a walker of its own: drawn on a worker, a zone a frame into the scene, people last), `cd_lent.gd` (the world's exposure, fog and glow lent to the rooms and
given back at the door), `cd_place.gd` (the ground let down where floors lie under it), and `godot/tests/citadel_mount_test.gd`. That test's list is your checklist: nobody sinks, nothing comes before the town is there, after a shift of the world's origin one is in the same room before the same things, outside the world gets its air back, it goes away whole, and when one comes back one has what one had.

What is different at Strongbow:

1. **The site is turned.** The Citadel's mount refuses a turned town in so many words, because `here` and `there` are one addition. That is the one real gap, and it is in the bookkeeping, not in the light: the Sanctum's own zones already stand turned (`sn_plan.gd`, `frames()`), each with its bounced light in its own axes. Either whole transforms instead of one addition, or give every zone's frame the site's turn and shift only the host. *Not
   tried.* Sun directions are the world's: turn them, not the rooms.
2. **The shell belongs to `xa_strongbow_mount.gd`**, and so do the doors cut into it. Your zones hang under that node, and what it cuts for you goes through `SbRooms.cuts` and `carve`: the opening over the great stair, the neck's door, the Devisers' hole. Do not touch the outside, the land or the town.
3. **It is 623 m high.** What is near is a matter of height too: the colliders, zones and lamps of T3 have nothing to do with the lobby's. `sb_rooms.gd` keeps only the colliders near the eye (`NEAR` 15 m, `DROP` 28).
4. **Hand over part by part, behind a switch.** Give `sb_rooms.gd` a list of parts it leaves out (`6.1`, `T3`, `w` ...) and let your zones stand in their place, with a user argument that puts the old ones back. So the mount works on every day of the work, and before and after come from one build.
5. **The people** are the open world's sim layer's to bring, near the eye only: `godot/xanadu/xa_placed_erehwon_sim.gd` (a person a drawn bed, the rest as totals) and `xa_longsong_mount.gd` are the patterns, `godot/krator/sim/town/` the shared parts.
6. **The frame budget is shared** with the town and the land. The gate is the open world's: 50 frames a second at 1600 by 900 on the owner's RTX 5060 laptop. Longsong's rule of thumb: a view of a room may cost 150 draw calls on average and 350 at most. The Black Ninth, alone in a scene of its own, took 10 to 31 ms of that card in its 22 heaviest views: up to 9,400 draws in one view were for shadows alone. And its 39 boxes of bounced light overflowed the card's 8 GB until `godot/black_ninth/bn_bounce.gd` kept no more than the six nearest on it and its mirrors were made cheaper: from
   about 9.5 GB to 4.6 (its `NOTES.md`, section 2). **So: few lamps with a shadow, and that file from the first zone on.**
7. **The ruin remembers.** Opened, looted and fallen things are kept by id outside the mount, so that they survive its going away, and between sessions in the game's record. The open world plays from that already: `godot/krator/kgame_session.gd` writes it on F5 and asks the world what it wants to add (`game_save` in `godot/xanadu/xa_party_mode.gd`). `kf_save.gd` shows how a place keeps a part of its own in it, `KHazardEnv.broken_state` how broken floors are written down.
   **One gap to close:** when a game is loaded, `start_game` there puts up Erehwon and Longsong before it stands the player in them. Strongbow is not in that list, and its mount lacks the two functions the list asks for (`distance_to`, `mount_now`): who saved in the Hall is held in the air for half a minute (`SEAT_S`), and if the building is not up by then, stands on the land below.

**To work without the open world's land** (it is baked on the owner's machine and is not in the repo) there is a stand-in: `godot/strongbow/tools/stand_in_cliff.tscn` puts the same mount before a sheer face in about half a minute, to walk in, to take pictures or to measure. The land, the haze, the moving origin and the frame budget are not in it: what is judged good there is looked at once more in the open world.

## 12. Where to start from

**From this paper's branch, with `main` of the day you start merged into it** (section 16): the paper, the measured shell and the stand-in cliff are on no other. Since 2026-12-29 `main` has the Black Ninth's monastery, and with it what a second building needs to stand on the Sanctum's host. Look whether the other three have followed: `git merge-base --is-ancestor <tip> origin/main && echo merged`. On 2026-12-30 they had not.

| Branch | What | Tip seen | Files in conflict with `main` (`73d5593ae`) |
|---|---|---|---|
| `claude/eloquent-carson-vwlgqz` | **the Citadel of Erehwon**: the mount in the open world, Xanadui furniture and pigments, the history | `fc827c455` | 6 |
| `claude/busy-franklin-pxu0pt` | **Longsong's house**, in work: the builder's manual, a hoist that takes the visitor along, the war's books | `a462d6248` | 10 |
| `claude/gallant-edison-k45tuk` | **the fold of 69 branches**: the delve drawer (section 8); it changes `xa_strongbow_mount.gd` by 15 lines (the site finds its own way to face) and says to start from it, not from `main` | `56c973e8c` | 31 |

`git merge-tree --write-tree --name-only origin/main <tip>` tries a merge without touching a file and names what is in conflict.

- **The host takes a second building by seams.** `godot/sanctum.gd` asks for its plan, builders, order, zone, touch, sound, map and names (`its_plan`, `its_builders` ...), and `godot/black_ninth.gd` sets them in `_init()`: that is the pattern. Where a seam is missing, add one that leaves the houses standing as they were, and run their tests.
- **Where your files go** (*proposed*): a scene of its own on that host, `godot/strongbow_inside.gd` and `.tscn`, and its zones in `godot/strongbow/inside/`, with a prefix of their own (`sb_` is today's inside). The first zones are drawn there, with the arcology's shell put up round them as `stand_in_cliff.gd` does it (both scenes extend `godot/xanadu/xa_scene_base.gd`),
  so that one sees at once what the shell leaves free. The same zones go into the mount afterwards.
- *Proposed:* bring the Citadel's four mount files over with their test, and take the fold's delve files and its 15 lines in `xa_strongbow_mount.gd` by hand. **Ask the owner first which of them goes to `main` when**: a merge done there saves you all of this.
- **After any merge, look at every script that extends another.** What the parent lost goes missing in the child without a conflict; what it gained the child gets, wanted or not (skill `godot-worldbuilding`, pitfall 68).
- **Do not move the shared kit** to `godot/krator/interior/` yet, although two houses use it: `TODO.md` wants that done when no branch is open on those files, and two are.

## 13. The work, in order

The steps are the skill's; here is what each means at Strongbow, and when it is done.

| | What | Done when |
|---|---|---|
| **0** | Your own worktree, the files (section 16), the stand-in cliff, today's 33 views as "before"; `SHELL-AS-BUILT.md` checked at two places of your choice with `--map` or `--section` | the pictures show what section 4 says, and the numbers agree |
| **1** | **The open questions of section 18**, with your defaults, in one message | the owner has answered, or has been told the defaults and has not objected |
| **1b** | **To do, on the owner's word [2026-12-30]: Strongbow's history into `LORE.md`.** The words and the places are in section 3 | no line of `LORE.md` still makes Theodiga the people's only origin; what has to wait for the Citadel's branch is named in your report |
| **2** | **Arithmetic before walls** (skill 1): on `node settlements/strongbow/layout_dump.js`, after `godot/sanctum/tools/audit_plan.py`: which levels are lived in, beds against the census, people and kilos an hour for each lift stage, minutes from the lobby to the lip, hours of sun on each front; for each delve what it costs to go in and what comes out | each number holds, or a revision stands beside it |
| **3** | **The plan as data** (skill 3), in page metres, on the measured shell, with an `audit()`: no room through the shell, none in another, none that cannot be reached or left, nobody in Xanadu above T3, a lamp at every border of the ruin; the delves as `KDELVE` records with that module's own audit | no fault, headless |
| **4** | **Two zones to the end: T3 with the Devisers' house, and the burned run under it**, the upper drum, then the lower. The brightest room and the darkest, one wall apart, and what the owner asked for by name. All the technical risk is in them, the first floor that goes by weight included | both looked at by day, at dusk, at night, and walked |
| **5** | **Those two in the mount, turned** (section 11), with the lent eye, behind the switch | the Citadel's list passes for Strongbow on the stand-in cliff; the old rooms still come back with the switch |
| **6** | **The residents' plan** (skill 5): `godot/tests/sim/adapters/strongbow.gd` (yours to write) for `godot/tests/sim/town_audit.gd`; people drawn near the eye from the first day | the town audit passes; the capstans turn because somebody walks |
| **7** | **The lobby** with its stair, then the terminus hall and **the easy delve behind it**; the lit storeys and two or three dark ones; T1 and T2; the capstan rooms and the lip; the governor's wing; the Salvagers' yard | each has the image and the light section 6 gives it, or a better one, and no fault behind it |
| **8** | Flood the floors, walk the whole way with a real body, look round from everywhere (skill 7, 7b). **Then read the new rooms back as built** (below) | no fault; one walk from the road to the lip, unbroken; one walk into each delve and out again with the find |
| **9** | What a hand can do, and what is said (E, Alt, Ctrl, I, M: `godot/krator/interact/`), in the carrier's voice | all notes read in one sitting; no word outside the world |
| **10** | The building draws itself; a fresh critic; the second draft; a second critic; the last look for signs (skill 8 to 12) | each finding cured, or answered with a reason |
| **11** | **In the open world itself**, on a card, with the land: the present test, the frame times, the views once more | 50 frames a second; `xanadu_strongbow_test.gd` as green as it was |

**The as-built read.** `tools/asbuilt` asks of a built page: is there volume no room claims, a room without furniture, a door that does not open, a ceiling that is not where the record has it, a piece over a void? It reads pages in a browser, and Strongbow's page is retired, so it cannot see the open world. In Godot the same questions are asked by `godot/tests/xa_asbuilt_probe.gd` (of the kits' packs) and `xa_south_asbuilt_live_test.gd` (of three
mounted towns). Write yours for this mount after the second, with the first's codes, and use the stand-in's `--map` and `--section` to look at what it reports. Before any walls it has already paid: section 4's seven facts came out of it.

**If time runs out, stop after 7's first item.** T3, the burned run and the lobby, mounted and lived in, with the rest as it is today, are a whole thing. Twelve zones half done are not.

Commit and push at the end of each step at least; a cloud container can vanish.

## 14. What to take from where

Where no house is named, it is on `main`.

| For | Take |
|---|---|
| Walls, openings, vaults, stairs, lathes, colliders | `godot/sanctum/sn_kit.gd` |
| A zone, its lamps, its bounced light | `godot/sanctum/sn_zone.gd`, `sn_light.gd`. The better options are off by default, so that the Sanctum stays as it was: turn them on as `godot/black_ninth.gd` does in `_init()`, and take `bn_bounce.gd` |
| Standing on the host as a second building | `godot/black_ninth.gd` on `godot/sanctum.gd` |
| Coming and going in the open world; digging | `cd_mount.gd`, `cd_mounted.gd`, `cd_lent.gd`, `cd_place.gd` (`cut`, `grounds`), `tests/citadel_mount_test.gd` (Citadel) |
| **The scrap Xanadu vocabulary** | in the engine: the kit's pack `xanadu-scrap` (section 16), whose 24 kinds you can walk through in `kits_inspector.tscn`; its sources with every measure `kits/xanadu/src/87s-xs-mat.js`, `87t-xs-helpers.js`, `87u-xs-build.js`, `87v-xs-poor.js` |
| Xanadui furniture that is not a toy | `cd_joiner.gd`, `cd_cabinet.gd` (42 catalogue pieces made again on the same footprints), pigments in `cd_mats.gd` `HUES` (Citadel). Not `xa_furnish.gd`'s tables: they are what looks like a kids' show |
| Contact shadows, polished floors, flame light, still twins for shadows of cloth | `cd_contact.gd`, `cd_rooms.gd` (`sawn`), `cd_zone.gd`, `cd_twin.gd` (Citadel) |
| Lifts that carry a visitor | `godot/krator/cliff_lift.gd`, `sb_refit.gd`; along any line `haul` in `godot/black_ninth.gd` |
| Capstan rooms, winches, bridges | Girder's lift frames: `settlements/girder` (`LIFTS`), as the plan says |
| Going into a ruin, searching it, being hurt in it and coming back to it | Kyrene's Fall (section 8) |
| Delve records and their audit; dangers; ruin props; locks, lift | section 8's list |
| Goods, cargo, what a hold holds | `godot/krator/item_catalog.gd`, `godot/krator/CARGO.md` |
| Guild halls counted by their members | `core/hall/README.md`, `core/hall/tools/hall.js` |
| Trust by deeds, doors that open to who has done something | Longsong's `may(ring)` |
| Measuring light, floors, leaks, costs | `godot/sanctum/tools/`: `peep.py`, `whose_light.py`, `mirrored.py`, `open_below.py`, `folded.py`, `weigh.gd`, `frame_time.gd` ... |
| All pictureless tests with one call | the pattern `godot/black_ninth/tools/check.py`, or the Citadel's `tools/all_tests.py` |
| Animals, small life, traces, sound without recordings | `cd_life.gd`, `cd_cats.gd`, `cd_traces.gd`, `cd_audio.gd` (Citadel); `sn_audio.gd` |

What the other houses learned that this one will need first, all in their `NOTES.md` and in the skill: flood and walk the whole house once early, not at the end; draw together in a test what the game draws together; "0 passed, 0 failed" did not walk; a zone wants its `gif` on the day it is written, or its bounced light is brown; a hanging lantern throws no shadow; every honest light whose cause nobody can see is a fault too;
one round of cures makes new faults; whatever is lit, alone and symmetrical is read as a sign.

## 15. Traps

1. **Black slabs where the design's boxes should be** (*proved* with two runs of one view). When a window is drawn, `godot/krator/cook.gd` gives a mesh a shadow mesh in its compressed layout; `godot/krator/kmat.gd` (`bake_crease_uv2_mesh`) then builds the mesh again without that compression and hands the old shadow mesh over. The depth pass draws something else than the picture. Seen with the software renderer; nobody has looked for it on a card.
   **Until it is cured, take pictures with `KRATOR_COOK=0`, or `KRATOR_SHADOW_MESH=0`.** It is shared code and wants its own change: not inside this work.
2. **The page's plan is not the open world's.** It has stairs, floors and a door the shell lacks: into the first drum, up and down through T3's neck, across T3's court. Its positions are good to build by; none of it stands (`SHELL-AS-BUILT.md`, section 5). Continued to the first drum's floor, the great stair comes up 17.7 m from its middle, in the wall between gallery and rooms (*reckoned*): one room of the lowest storey has to give way.
3. **Two frames and a scale.** A number from a paper is in page metres, one from a body in the open world's. Say which in every table. `SbRooms.PAGE` is the design's own offset on top.
4. **The papers' east and west are the page's.** Their "west wing" is the open world's north block, their "east wing" the south block, and the lifts on "the bay's west wall" climb its north side. The front that the papers call south looks west. This paper uses the open world's compass and keeps only names. The sheets of `tools/asbuilt` carry a north arrow that is wrong for Strongbow.
5. **The papers count the terraces from the foot** (T1 is the lowest); the design's records count from the top (`sb.ter.6` is T1, `sb.ter.4` is T3).
6. **Pointers instead of files.** No furniture, no arcology, no textures: look first whether the files are more than Git LFS pointers (section 16).
7. **Without the kit's pack the houses are far copies**, and the arcology's rooms get no furniture in the open world, because the houses' furnisher does both (`homes.get("rooms")`).
8. **`KRuin` lets a floor go by time and cracks, not by weight.** Weight is the crust's (section 8), which breaks at 60 kg unless its record says otherwise: under everybody. Join the two; do not write a third.
9. **`xanadu_strongbow_test.gd` needs the drawn land** and its flags (`--drawn --no-grass --no-flora`). Without them it fails for reasons that are not yours.
10. **An open list from before you:** stairwells without railings, feet and furniture up to 6 cm in the floor (`SWEEP-2026-12-17.md`, "Strongbow"), 46 gallery doors not opened (`settlements/strongbow/KNOWN_ISSUES.md`). Whatever you replace cures its own. Rail T2's hole, or make it a choice.
11. **`godot/krator/sim/ksim_world_polities.gd` calls Strongbow a tribal confederacy** of the Oidong. The master plan has it as a city under the Sultan (`openworld/xanadu-sphere/handoffs/00-MASTER.md`, D4).
12. Everything in the skill's `pitfalls.md`. Search it by symptom before you search the code.

## 16. Commands

Every Godot run goes through a lane, always with a description, never inside `timeout`. In PowerShell the two bare `--` are quoted: `'--'`. On a machine without a graphics card put `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none` and `xvfb-run -a -s "-screen 0 1280x720x24"` before a windowed run, add `--rendering-driver vulkan`, and say in your report that the pictures are software-rendered.

```bash
# your branch: from this paper's, because main has neither it nor the stand-in cliff; then what main has gained since 73d5593ae (commit with tools/commit.py)
git fetch origin main claude/sweet-hypatia-i1m6hs
GIT_LFS_SKIP_SMUDGE=1 git worktree add -b <your branch> ../krator-strongbow origin/claude/sweet-hypatia-i1m6hs && cd ../krator-strongbow
GIT_LFS_SKIP_SMUDGE=1 git merge --no-commit origin/main

# 4 GB of the 23: the material library, the arcology's export, furniture, stations, goods, bodies; then the ruin's props (0.2 GB)
git lfs pull --include="core/materials/library/**,core/materials/patterns/**,godot/data/world-oidong-highrift/places/sfgtxw10kr-arcology/**,godot/data/xanadu/**,godot/data/vehicles/catalog-props*,godot/data/stations/xanadu*/**,godot/data/stations/glaziers/**,godot/data/props/trade/**,godot/data/characters/**"
git lfs pull --include="godot/data/props/ruins/**,godot/data/props/world/ruins_delve_setpieces_kit.glb,godot/data/stations/ruins_delve/**,godot/data/vehicles/mechs.glb,godot/data/kyrene-fall/tex/**"
python3 tools/harness.py lock --desc "strongbow: import" --lane auto --stall 60 -- godot --headless --path godot --import

# the town's houses, whole: 70 seconds, 465 MB, git-ignored. Not needed for work on the inside
python3 tools/kit_pack.py --export-glb xanadu-scrap --variants 3 --out godot/data/kits

# does it stand? about half a minute; the last line says "STAND-IN stands: ..."
python3 tools/harness.py lock --desc "strongbow: stand-in cliff, headless" --lane auto --stall 5 -- godot --headless --path godot res://strongbow/tools/stand_in_cliff.tscn

# walk in it: W A S D, Shift, Space; F flies; drag to turn
python3 tools/harness.py lock --desc "strongbow: a walk" --lane rtx --stall 60 -- godot --path godot res://strongbow/tools/stand_in_cliff.tscn

# pictures: a PNG a view, and a line of cost a view; --only=01,17_T3 for some, --far-houses is quicker
KRATOR_COOK=0 python3 tools/harness.py lock --desc "strongbow: views" --priority --lane rtx --stall 10 -- godot --path godot --resolution 1280x720 res://strongbow/tools/stand_in_cliff.tscn -- --far-houses --views=res://strongbow/tools/views_today.json --out=<absolute folder>

# the ruin to learn from: [ and ] step through its views, F goes on foot from there, E searches, I shows what is carried
python3 tools/harness.py lock --desc "strongbow: Kyrene's wreck, to learn from" --lane rtx --stall 60 -- godot --path godot res://kyrene_fall/kf_sites.tscn -- --kf-site=kf-wreck

# measure the shell: --map (how much room under and over a height), --section (a cut), --beam (which mirrors reach a point): SHELL-AS-BUILT.md, section 8
python3 tools/harness.py lock --desc "strongbow: T3's levels" --lane auto --stall 20 -- godot --headless --path godot res://strongbow/tools/stand_in_cliff.tscn -- "--map=-104,14,36,154,233,5"

# the papers' data and checks
node settlements/strongbow/layout_dump.js > layout.json      # parts, ways, frames, terraces, in page metres
node settlements/strongbow/light_lines.js -34 239 132        # can a mirror on the brink light this place?
node settlements/strongbow/test-census.js
node core/delve/test-delve.js

# in the open world, where the land is baked: to go there, and its test
python3 tools/harness.py lock --desc "strongbow: the open world" --lane rtx --stall 60 -- godot --path godot res://xanadu_open.tscn -- --drawn --start=strongbow
python3 tools/harness.py lock --desc "strongbow: the open world's test" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/xanadu_strongbow_test.gd -- --drawn --no-grass --no-flora
```

A shot job of the open world may give its places in the mount's frame: `"sb_frame": true` (`godot/xanadu_open.gd`).

## 17. What must stay

- **The outside, the land and the town.** The shell, its scale, the bay, the cataract's cliff in line with it. Two things in this paper do change the outside a little: the mirrors on the brink and the glass dome on T3. Ask (section 18).
- **What the present test promises**, for every part you replace, by the same check or a better one: storeys of a person's size; three lifts that stop on the design's decks with their ways out clear, and carry a person; no part of the shell in any room; a person gets in by every open door, up every stair, through each ring from its rim to its court, and from the lobby into each block; furniture inside its room, on its floor, before no door; every lamp in its
  own room, no room dark by mistake (a dark storey is dark on purpose: say so in the test); colliders only near the eye; all of it in place after the origin moves.
- **Shut until the owner says otherwise:** the tower and the Nock beyond the wall (the Order's).
- **Files in other sessions' hands** (the list is in the fold's hand-off, `HANDOFF-GEMINI-AFTER-FOLD-2026-12-29.md` on its branch; the Black Ninth's row in it is free since the merge): `godot/citadel*`, `godot/krator/items/item_thumbs.gd`, `godot/longsong*`, `godot/krator/interact/kreading.gd`; and `godot/sanctum/`, which both of those houses build on. Need something of theirs changed? An option that is off by
  default, their own tests run after it, and a line to the owner.
- **No English and no Latin letters on anything drawn**, but for plates salvaged from the Ancients; signs in the canon script. No crosses, no sunbursts, nothing with a face. No paid generation without the owner's word. No box people. Goods lie in what can hold them.

## 18. For the owner to decide

Each with the default to build if there is no answer. Number 2 is answered.

1. **How much is lived in.** *Default: the foot, nine of the 22 storeys in the drums, T1, T2, the western half of T3, the lifts' landings and the lip. About 2,100 to 2,300 of the Sultan's people live inside instead of the plan's 3,200 (reckoned), the rest of the 7,000 below.*
2. **The rulings of 2026-12-30 go into `LORE.md`.** *Answered [the owner, 2026-12-30]: yes, as a to-do of this work. Step 1b of section 13; the words are in section 3.*
3. **The burned run was set alight by the refuge** to hold the stair, one stayed behind, and what they could not carry higher lies at the bottom of it: the first draft's best find. *Default: the house shows it, nobody says it.*
4. **The Devisers' house on T3, about 40 people**, the census's 40 clerks and licence keepers. *Default: yes; no row in the economy (`T.devisers.houses`) until you want one, because it moves its numbers.*
5. **The thing in their hall that will not thaw.** *Default: it stands there, and nothing anywhere explains it.*
6. **Nine mirrors on the brink and a glass dome on T3**: small changes to the outside. *Default: both, and nothing else outside.*
7. **The tower's hundred sealed storeys**: the deepest delve of all, or the Order's for good? *Default: shut. A seal, and a light behind it.*
8. **The flooded vaults** have to be dug: the ground under the podium is let down as the Citadel's is. *Default: later; a hatch and the sound of water now.*
9. **The outcasts**: who they are, and whether a visitor may go up. *Default: heard, not met: a voice, a basket at night. Proposed: up there the refuge was never called off. They still let a rope down for whoever comes, and ask nothing.*
10. **What a find is worth, and rare relics.** The economy counts Strongbow as picked clean (`core/region/RELICS-SCOPE.md`: tier 1). *Default: that row stays; the player's delves are a story beside it, and one of the numbered relics lies only in the two deepest places, with your word.*
11. **The Two Horns' guild house at the gate** (300 people in the economy, none in the plan). *Default: their muster court takes the gate side of the plaza, outside this work.*
12. **The visitor** as a carrier from the Gihon country with a crate for the lip. *Default: yes.*
13. **When the Citadel's branch goes to `main`**: its mount is what this work needs most. And when the shared kit moves to `godot/krator/interior/`.

## 19. Reporting

After each step, a few lines: what stands, what was looked at and on what (a card or the software renderer), what is not proven. Pictures of the same views, before and after. New lore is *proposed* until the owner says yes, and goes into `settlements/strongbow/PLAN.md`, not only into a scene. Write what cost you time into a `NOTES.md` beside the builders, and what holds for every building into the skill, all three copies of it (`.claude/skills/`, `.agents/skills/`,
`.codex/skills/`).
