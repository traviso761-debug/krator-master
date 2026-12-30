# Krator: lore so far

## 0. Krator: what is Krator?

Krator is a world where the highs are high and the lows are low. This is both physical and metaphorical. It is a world that contains airless peaks taller than Earth’s, and deep abysses where the air is so thick an Earthling could barely breathe. It is also a world where the rewards of adventure can be priceless but the dangers can be swift and brutally lethal.

Krator is at base, an open world squad RPG with exploration, base building, and stealth/platforming elements. The play will start as a single person or small group of people, with little resources, and go on to succeed or fail.

Exploration is a given in an open world – with it comes new opportunities for profit or power. Over the horizon there may be an arcology holding lost Ancient technology that many would kill for.

Stealth and platforming come from what happens when the exploration pays off – one must delve into the arcology to get the spoils. There are traps the ancients laid; there are hazards from 1000 years of decay and neglect; and there may be inhabitants none too pleased to find you there.

Base building comes from exploring the open world, and becoming a part of it. Facing a long delve into an arcology, one may need to set up a camp or outpost to support the delvers. Once one has their spoils, one may well need to process them or exploit them – a blueprint for an ancient raygun is much more valuable if you can build and sell the rayguns yourself! And a player party may eventually turn into a real venturing or mercenary company, tasked with exploring sites and turning in bounties from all over the map by NPC factions.

There is no Chosen One. If there is an overarching plot, there is one that can go many ways. The primary win condition is when the player has accomplished their roleplaying goals, or no longer feels a challenge.

The primary goal of the game is survival. The environment is often hostile and filled with people and creatures just as hostile. After that, the goal can be exploring every arcology to discover the lore of the world, building a great settlement, taking down your least favorite NPC faction, or whatever else you choose.

The game is a simulation and the player takes part in the same systems as the NPCs, to a greater or lesser degree. NPCs will send parties to raid or trade with each other; if the player settles in a faction’s lands, it may decide to raid or trade with him. NPCs will be found all over the map engaged in their own business which the player may or may not want to or be capable of interfering with.

Krator has been here before you, and it can and will go on without you.

## 1. The world in one paragraph

Krator is a tidally locked moon of a gas giant. Its people live (for the most part) in and around one vast crater with two walls. Dead center: a volcano, the Throne. Its inner rampart, the **Inner Wall**, rings a deep, sweltering hyperjungle heartland and the **Ring Sea**. Between the Inner Wall and the **Outer Wall** lie lowlands, highlands, deserts and bays. In the damper west, the basins of this crater have filled into lakes and seas; in the dry east, they form the deep and still-wild Abyss.

A lost high civilisation, **the Ancients**, built everything that matters and then vanished. A thousand or more years later, every culture on Krator lives in their ruins: it salvages them, worships them, fights over them, or tries to understand them. Electric light, kept alive from Ancient machines, is the mark of power everywhere.

## 2. The sky, the planet and its physics

| | |
|---|---|
| Body | A tidally locked moon of a gas giant (Neptune-to-Saturn class). [settlements/voth/src/21-sky.js; dalab/src/81-sky.js] |
| The giant | Fixed in the sky at altitude ~25°, azimuth ~66° (NE) from Voth, over **Korona**: on Krator's celestial equator, where a tidally locked moon's giant hangs (the owner, 2026-10-25, after a spell lifted off it). About 30° across ("sixty full moons wide"): an ice giant's blues, white storm cloud torn along its belts and curled round its vortices, and a faint blue-green cast in a few bands, its sky-plankton. Its rings are a hairline, seen nearly edge-on from everywhere. It is not quite still: Krator's orbit is tilted 1.6° to the rings and a little eccentric, so once a day the giant nods ±1.6° north and south and swings about 1° east and west, and its rings open and close through edge-on, turning their sunlit face to Krator and then their unlit one. At night its glow ("giantshine") lights clouds and snow. [core/atmos/SKY-PLAN.md; core/atmos/sky/89-atmos-e-skymodel.js] |
| Moons | The giant's moons all orbit in its equator, the plane of its rings, so from Krator they ride along the ring line, passing behind the giant (the owner, 2026-10-25). **The Week** (*Vīkku*: phases every 7 days, an orbit of 6.87 days at ~700,000 km) is two-faced, Iapetus-like: the hemisphere that leads in its orbit coal-dark, the trailing one bright as snow, with a ridge round its equator, so it shows bright or dark by where it is in its orbit; **the Thirteen** (*Tarṭīn*: phases every 13 days, 12.55 days at ~1,050,000 km) is a carbon world, rust-orange and ochre crusts with black tar seas over a quarter of it, and like the Week is up only part of the time. **The Companion** (a working name) is a small, lumpy Vesta-like body (squashed, with a great basin at its south pole), a Trojan sharing Krator's own orbit 60° ahead: it hangs fixed beside the giant, about 0.3° across, and waxes and wanes once a day. The Week and the Thirteen are new together every 91 days: the Double Dark (§6.14). **Day** is Io-like, torn into volcanoes by the giant's tides: it orbits inside Krator in a 2:1 resonance (12 h, ~122,000 km, just outside the rings), Krator's pull keeping its orbit eccentric, and the same resonance flexes Krator a little (the Throne). It laps Krator once a day, swinging ~39° either side of the giant, crossing its face (~3° across, six full moons) and hiding behind it; the hour of its crossing drifts through the year; its vents wake and sleep over days, glowing on its night side, and ash plumes stand over its limb (the owner, 2026-10-25). Day and Krator are the first links of a **Laplace chain**, 1:2:4:8, like Io, Europa and Ganymede's: **Two-Day** (2 days, ~308,000 km), Mimas-like, grooved ice with one crater a third of its width on its leading face, and **Four-Day** (4 days, ~489,000 km), a Mars-sized **vitriolic world** (Orion's Arm's kind, a cooler one kept warm by its own heat, the chain's flexing and a greenhouse): sulfuric-acid seas, dark red thiogen life, bright brownish cloud, a pale green haze. Their phasing keeps three neighbours from ever lining up. Both names are working names. [core/atmos/sky/89-atmos-e-skymodel.js; was: two small moons whose shadows cross the giant at the Double Dark, settlements/highlands/NOTES.md:83-92] |
| Sun | Sets WNW in winter, WSW in summer (the real path at 40° S). **Eclipses** come in seasons round each equinox: for about two and a half months the sun passes behind the giant every day, for up to two hours, the giant's air burning round its rim; none near the solstices (the owner, 2026-10-25: the realistic count). |
| Planets | The giant is one of seven planets of a Sun-like star, at 1 AU (the owner, 2026-10-26; all names working names). Inside its orbit: **Ash**, a dark, airless, heavily cratered planet the size of Mars, the innermost, seen only low in twilight; **Rust**, a super-Earth (3.4 Earths) like a larger Mars, rust deserts and dry sea basins under a thin hot sky, half of a **double planet** with **Cinder**, an Earth-sized, airless, grey-red barren world: the two circle a point between them every 14 days, 400,000 km apart, face to face; and **Veil**, Venus-like from outside, a world of unbroken pale cloud but not so hot, under it a warm, humid green twilight of forests and shallow seas (Orion's Arm's Tohul), the brightest star in Krator's sky, its year 3:2 with the giant's. Outside: **Crown**, a Jovian giant of 2.6 Jupiters at 3.4 AU; **Frost**, a small ice giant at 9 AU; and **Wanderer**, Mercury-sized, on a tilted ellipse from 5.9 to 17.7 AU, 2:3 with Frost like Pluto with Neptune. In the Krator System page; not in the skybox until the final rebuild. [core/atmos/SKY-PLAN.md 11.2; gallery/krator-system/planets.py] |
| Day | 24 h: one orbit of the giant. |
| Year and tilt | Tilt ~23°, so seasons are Earth-like. The year is **365 days** (the owner, Oct 2026); `YEAR=360` in the shared sky code is a simplification (§12). The southern summer solstice falls on day 350. [jimjam/DESIGN.md:81-91] Until a formal calendar: Earth's months, Jimjam-ized (*Janavari ... Ṭicampar*); game start is the southern spring equinox, **17 Ceppaṭampar**, the day after a Double Dark. |
| Latitude | "Climate, day length and seasons all depend on latitude, not longitude." The reference site (Voth, Jimjam) is at 40° S, in the westerlies, so the sun crosses through the north. Latitude on the scale model (the owner, 2026-10-25): Voth at 40° S and 84 km a degree (a radius of about 4,800 km, from 7.4 m/s² at Earth's density), which puts the Rift at 49.5–55.6° S (`ATMOS.siteAt`). |
| The station | A **broken torus station** circles Krator itself (the owner, 2026-10-26): a ring 24 km across, 2,200 km up, a lap every 2 h 28 min west to east on an orbit tilted 52°, high enough above the air that it has held for more than a thousand years. A sector of its ring is torn out and its wreckage trails behind it along its orbit. To the eye it is a small grey loop with a glittering tail, crossing the sky in minutes, several passes a night, dark while it is in Krator's shadow; a telescope shows the broken ring plainly. Who built it is not yet canon. [core/atmos/sky/89-atmos-e-skymodel.js] |
| Night sky | **Krator's sun is an old member of an old open cluster** (M67's kind, 4-5 billion years: old enough for complex life; the owner, 2026-10-25, replacing the young Pleiades): its brightest members, golden and orange giants with a few white stars and blue stragglers, fill one half of the sky, and the dust the cluster drifts through glows amber, gold and rose in their light, blue round the stragglers, with dark lanes; a **planetary nebula**, a dying member's teal-green shell with a red rim, hangs among them, about 6° across. The other half is a plain dark sky with the galaxy's faint band. The cluster owns the **winter** nights (overhead at midnight in Jūn), is half the night at the equinoxes and gone from summer nights. Its brightest stars show by day only in thin air, on the high Walls and plainly on the airless Outer Wall. Shooting stars cross it every so often (the owner, 2026-10-26). |
| Gravity | 7.4 m/s² (about 0.75 g). |
| Air | Dense, varying with altitude: ~0.8 atm on the high plateau, ~1.3 at Yuni, ~1.6 on the Voth lowland, ~1.9 on the hypertropic lee shore, ~2.0 on the Ring Sea, thicker still in the Abyss. Krator's climate classes add **X, abyssal** (above 1.9 atm) and **H, hyperalpine** (below 0.6 atm) to Köppen. [mavs-refuge/src/21-sky.js; biomes/WORLD.md] |
| Soil | Red: "Tharnish red soil" in the hyperjungle. |

The air pressure has real consequences. Dalab's genepriests sell **pressure adaptation** as a body modification, so moving between altitudes is a problem people live with. The highlands are for the most part earthlike; the lowlands, and especially the central crater, the Eastern Abyss, and the Rift, are not quite like anything on Earth – they are about as far under the atmosphere as the Marianas Trench; an atm of 2.0 has great consequences. Insects and flying creatures grow larger, the air is more humid, and fires burn so hot that even a charcoal flame is enough to smelt steel.

**Why Krator is volcanic** (settled with the owner 2026-10-26; `tools/scale-model/README.md`, "4.23"). Krator is a **moon locked to its
gas giant**, flexed and heated by tides from an orbit kept slightly eccentric by its sibling moons (as Io's is), at **2-5x
Earth's heat flow** (Io's is ~25x). It has **no plate tectonics: one thick, unmoving shell** (a 3,000 km crater survives only
on such a world). It loses its heat as a **heat-pipe** world does, through long-lived vents, and the buried flows thicken and
stiffen the shell; that shell holds up a volcano of **Olympus Mons size**, and a plume that never moves builds it. The
volcanism is **focused, not global** (Io, at ~1 cm of new rock a year, has no craters at all): the Throne fills the crater's
centre as lava filled the Moon's basins, the Godthrone sits on its plume, and the Rift and the vent fields take the rest;
tides crack the shell into rifts without moving it. **The Godthrone's lava is titanium-rich**: black, very fluid, and its
fountain glass orange, as on the Moon.

## 3. Geography

### 3.1 The shape of the crater

See https://claude.ai/artifact/N76KxfMXL5C7hfRGHKJK5q for scale map; some regions and settlements may be subject to change. Ignore far eastern areas with the small crater, this is “expansion pack territory” most likely.

- **The crater.** The whole inhabited world lies inside or near one vast crater.
- **The Inner Wall.** "The crater's great rampart": mountains ringing the central basin, with temperate highlands on their flanks and snowy peaks whose "summits are in the sky".
- **The Outer Wall Mountains.** The crater's outer rim: airless, glaciated peaks. Yuni sits in a side valley of it. The lowlands lie between the two walls.
- **The highlands:** the rings of the inner and outer Wall mountains form the most temperate and earthlike conditions on Krator. The Iron Republic and its rustic highland relatives live here.
- **The central crater** holds the hyperjungle where trees grow taller than redwoods and centipedes grow to the size of horses, it also holds the Ring Sea and the volcano. Iziz, Voth, the Hykkousoi, the Beast Riders, and other smaller cultures lie here.
- **The Ring Sea.** An inland sea. Mav's Refuge sits on its NE lee shore, the Hykkousoi on the NW. Its sailing cultures are listed in §9. Islands here are variously rocky and infertile or lush and valuable, especially for the spice trade. Many geysers.
- **The great volcano.** Seen from almost everywhere: north-northeast from Voth, far south from the Hexahedron, northeast of Iziz. It always smokes; some of the time the plume thickens and the summit glows. Its ash, and great rain shadow, make it fertile, but its nature is treacherous.
- **The Lowlands.** In between the Inner and Outer Wall are basin regions, with higher pressure than Earth, just enough that an unadapted human might have health problems from chronic hyperbaric conditions. Dalab lies in the SW lowlands.
- **The Eastern Abyss.** East of the high desert, the plateau ends in a 740 m cliff. The high desert's river pours over it as a cataract onto a basin floor, which holds multiple salt lakes. The basin wall, "the shelf", hides the sun and the giant's ring from Locus. Yuni controls Locus and the southern portion of the Abyss.
- **The Godthrone.** Massive volcano south of the crater, almost Olympus Mons size. Upper reaches are completely airless.
- **The Rift.** South of the main crater: a volcanic rift valley, almost as deep as the central crater, forming a long east-west trough of salt lakes (yellow, pink, blue-green), jungle and mesa ridges. As one must climb the Outer wall to get here, it is quite isolated compared to the rest of Krator, but traders covet the riches of the sultans of Xanadu, so they attempt the trek regardless. It is also known for its hostile Lizardmen and strange wildlife deep in its depths.
- **The scablands (candidate).** In the northern semiarid country a closed basin once held a lake three times the size of Lake Bonneville. When it broke its rim it tore south in one flood, leaving dry falls, coulees and bare scoured rock (`biomes/WORLD.md`). The basin is dry today; when and why the lake filled, and what broke it, is open (§12).
- **The Catch** [planned 2026-10-23, `biomes/catch/PLAN.md`]: a basin the size of the Tarim, sealed by walls of 10-17 km
  (the lowest way out a 6.2 km notch), so it is **hyperarid**: a sand sea round a wandering salt lake, among
  **wind-carved lake beds** (the owner, 2026-10-23, in place of the tuff once proposed). The model's rain there is about
  ten times too generous (a 4.22 item). The owner (2026-10-23): **the Catch is the biggest barrier to trade between
  Xanadu and everywhere else**. It has **oases, but only just enough for the crossing to be doable, not comfortable or
  safe**. **The Ancients' bore to Stair runs from Parabola, not Arcbeam, and it is ruined** [the owner,
  2026-11-11 dropping the Arcbeam tunnel, 2026-11-24: "there can be a (ruined) tunnel from stair to parabola, but not to
  arcbeam"]: 580 km from the Bowl arcology to Stair, its line straight down the Godsgate, 115 km of it under the SE
  outer wall with up to 6.6 km of rock over it. It is **sealed halfway**: both halves are open from their own ends and
  both offer salvage; **Yuni stripped the northern half bare a long time ago**, and the southern half, entered from
  Stair, is the divers' prospect. Above it the Ancients graded the **Godsgate highway**, 30 m wide at a 4 % ruling grade,
  for what would not fit the bore and for when the bore was shut; its broken way is what the caravans still follow, and
  `openworld/ANCIENT-NETWORK.md` section 8 has both. Stair, the nearest thing to a settlement, is a caravan town of **about 750** [the owner, 2026-11-16, in place of "a couple
  of hundred"]: its merchants, who sell water, fodder, repairs and news; the caravan groups' factors and pens; the
  Brotherhood of the Two Horns' guild house; and the arcology divers. There are **five oases** on the crossing: Stair's
  and four more, **Kolli, Arfwai, Bitta and Lasso** (`biomes/catch/PLAN.md`), each **~100 people or less** [the owner,
  2026-11-16, in place of "none is lived in but Stair's"]. Each is kept by one caravan group's hands at its well (the Train
  of Jabal at Arfwai, Iziz's two houses at Kolli, Yuni's Merchants' Guild and the Geomancers at Lasso; Bitta's brackish well
  is kept by Stair's merchants), who sell water and fodder to all. The residents, the traders and the oases' names are
  **Yuni, Izani, Dasrī or Xanadui**, with very occasional bold ventures from further off.
  **The northern caravaneers** [the owner, 2026-11-16]: the Geomancers; the Yuni Merchants' Guild, independent of the
  Geomancers; two rival Izani merchant noble houses, Getmastarz (the Gatemasters) and Goldanda; and **the Train of Jabal**,
  the Dasri's salt caravan company out of Jabal, which works both the Catch's salt works (Ṣalṭ al-Bān) and the Bowl's
  (Solta). **The seasons** [the owner, 2026-11-16]: the Catch floor closes in the spring's black dust storms, and the
  Twins' col in winter (`core/simulation/PROPOSAL-CATCH.md`). The Catch is Krator's one great salt field, an alkaline soda lake whose
  resources are **potash and alkali salts** [the owner, 2026-10-23]; its alkali dust is caustic in the storms. Stair's
  ruin is **the Hill arcology** (`kits/ancients/targets/hill`), in the springs' hollow through the basin's interior hills
  (moved there on the model 2026-10-23; **scale model 5.1 px 1106,1442**, the 4.21 canvas's 834,1112,
  `biomes/catch/PLAN.md` section 6b). *Proposed*: the divers' prospect is **the Hill
  arcology itself**, its lower levels drifted full of sand and sealed by salt, which the dunes uncover and bury again.
  **The Theodiga tunnel stays** [the owner, 2026-11-16: "we can leave in the stair to theodiga tunnel"]: the Ancients'
  dead bore from Theodiga to Stair under the Twins and the Catch's southern wall (438 km, 385 km of it bored;
  `openworld/ANCIENT-NETWORK.md`, `rift.bowl.theodiga-stair`). The trains do not run in it; it is a third way across, but
  a hard one, dark, with little food or water. Its Stair mouth by the spring is the divers' other prospect, so Stair is a
  junction of two Ancient bores: Theodiga's south under the Twins, and Parabola's north under the SE outer wall. Only
  the Arcbeam tunnel is dropped: **nothing runs under Arcbeam**, which is an Iziz arcology the highway merely passes
  [the owner, 2026-11-24]. *Proposed* (section 6a): in
  the dry air **Ancient alloys and energy cells keep** as nowhere else, and that is what the divers bring out, for the
  Yusar, the Geomancers and the engine-keepers.
- **Korona.** A planned region in the NE, under the giant. It is formed of a type of volcanic structure or ‘corona’ that does not exist on Earth, but does exist elsewhere in the Solar System, forming a crazy quilt of small plateau, depressions, and microclimates. Known to be home to bandits and ghouls. A kaleidoscope of microclimates, tepuis and carnivorous plants, home to many isolated tribes of humans and therian mutants (§6.18). [the owner, Oct 2026]

### 3.2 Regions [biomes/WORLD.md]

| **Region** | **Neighbours** | **People known there** |
|---|---|---|
| Central hyperjungle | N highlands, S highlands (steep borders) | Beast Riders (Girder, Mav’s Refuge), Screamers (Hexahedron), the Izani (Iziz) |
| Eastern Abyss | E high desert (steep) | the abyssal salt-marsh people; Geomancers (Locus) |
| Eastern high desert | Abyss (steep), E badlands, S highlands | Eastern Nomads (Shade), dune raiders |
| The Rift | Vale of Xanadu | Lizardmen |
| Southwest bay (central crater) | S highlands (steep) | (Voth's volcanic bay matches its description; see §12) |
| Southwestern lowlands | NW lowlands, S highlands | Dalab |
| Crater drylands (two regions: N and W of the Throne; S of it) | SW bay, the savannah south of the hyperjungle | the Scyvoi |
| East Rift Highlands / Vale of Xanadu | the Rift | the Sultanate of Xanadu (Erewhon) |
| Northwestern lowlands | SW lowlands, N highlands, Korona | Jimjam (by the lake north of The Cut); the Eternal State (§6.19), west of it to Farside |
| Northern highlands | NW lowlands, hyperjungle, NW bay, Korona | Iron Republic, Rustic Clansmen, Painted Men |
| *In progress / planned:* NW bay, E badlands, Korona, S highlands, E highlands; *possibly* S badlands | | ????, ghouls, bandits, ruffians; Korona's tepui tribes, human and therian (§6.18) |

The **Krator Scale Model** artifact holds the terrain: 3,098 × 2,786 km at 2 km a pixel, elevation from −2,600 to +27,000 m (the Godthrone's rim stands near 25 km on version 4.23), plus climate rasters. Its database holds 35 named cultural and political region polygons, among them the **Inner Crater**, the **Empire of Iziz**, **The Rift** and the **Vale of Xanadu**.

## 4. The Ancients

**“No one truly knows who the Ancients were, or why they fell, or how exactly;** we only know their works, and that they were our ancestors; and that they, and by extension we, came from Somewhere Else.”

The Ancients were the original civilization that colonized Krator, with roots, however distant, in Earth. At least 1000 years ago they collapsed – so thoroughly and so extensively that it is no longer remembered exactly how long, except perhaps by a rare few. They collapsed long enough for their works to rust, but not so long they have entirely rusted away. In any case, while their civilization did not last, many of their works did.

**How they built.**

- House style: "Cyclopean · Modernist · Organic" (late Gaudí, Goldberg, Moebius, Soleri).
- Gleaming white metal in seamed panels, or blue-transparent glass; board-formed concrete; copper or bronze ring bands.
- "Some structures alienating, many dwarf the individual." Not light-and-airy.
- After the fall: metal tarnished, rusted or overgrown; glass gone.
- Their light was **cyan strips**, always dead in a ruin, but perhaps sometimes glow in forgotten corners.

**What they left.** Wreckage of a civilization:

- Workplaces and services: labs, factories, silos, fuel depots, data centres, robotics works, radar, dishes, hospitals, libraries, police stations, starports, ports with container ships, drone carriers and submarines.
- Military: bunkers, AA batteries.
- Housing: skyscrapers, "corn-cob" apartments.
- Huge **arcologies**, after Soleri: dam cities (**Veladiga**, **Theodiga**), the **Hexahedron** (1,100 m, 170,000 people), **Arcube**, **Arcbeam**, **Plymouth** ("the one people actually live in by the hundred thousand"), the cliff **Arcoindian**s, and the spomenik-style memorial cities (the Wing, the Drum, the Blades).
- The **Hanging City**.
- **The Unnamed**, a leaning 260 m prism "of unclear purpose".
- **The Megaliths**: mysterious monumental structures of mixed metal-stone construction — dark or pale cyclopean masonry fused with tarnished bronze, forged iron, or pale-gold metal ribs, circular oculus portals, and narrow split slots — scattered spottily across Krator, with the Hill Talei upland holding almost as many as the rest of the crater combined. Built by a procedural grammar such that no two sets are ever alike, they appear alone, less commonly as identical twins or triplets, and very rarely (only in Hill Talei country and one or two other places) as a stone circle; one such circle stands half-buried in the lava tube of the First Monastery beneath Tiguantin Viejo, only partly excavated. Most stand inert, and many are semi-intact, shattered, or knocked over, while the glowing ones flicker and breathe on irregular, uncoordinated activity cycles — waxing and waning in brightness and frequently going completely dead for long stretches, especially in destroyed or ruined stones where only rare faint sputters betray a dying trace. Two known sites keep no random cycle at all, instead brightening and dimming in lockstep with the phases of the moon: a **singleton moon-aligned Megalith in the highlands near Silkhead**, and a **full moon-aligned stone circle above the Tiguantin town of Umapampa** (`settlements/umapampa/PLAN.md`), whose **Jimjamite Quarter** and regional pilgrimage draw have swelled Umapampa into a **`~4,500`-person sanctuary town** (larger than the high puna's bare carrying capacity) and the **regional center of the astrology-cult for the Iziz and Eastern Desert sphere**, honoring **the Double Bright** (*Iru-Veḷi*) and **Rust & Cinder's `251`-day close approach** (*Cinder-Split*, aided by the thin puna air) rather than Guari's grim Double Dark. Even the Historians have only speculations on their use.
- **The Engines**: ten cyclopean machines of unclear purpose on one plain (the Harrow, Strider, Breech, Gyre, Press, Sleeper, Carapace, Retorts, Needle and Ram).
- **Roketstad's spaceport**: five launch pads. Four ships flew and left empty pads; one never flew.

**Did they mean to leave?** There are signs that they fled, or some did. It is clear that there must have been a war or large scale conflict given the scars and craters seen over many arcologies, and the lost machines of war that still get unearthed to this day. Who fought who, over what, has been long forgotten.

**Decay is history.** Every Ancient building comes in one of six states: intact, ruined, toppled, rehabilitated/reclaimed, worn. "This building outlived its builders, and someone is living in it now." Reoccupiers patch the buildings with corrugate, timber and tarp, and their warm firelight sits against the dead cyan.

**Ancient survivals still running**

- **“The God”** at Dalab: the central AI of an Ancient genetic laboratory (see §6.1). At some point the descendants of its scientists forgot how to clear its context window and it has been ever slower and more erratic since, but its instructions are still considered divine.
- The **Grand Vault** at Yuni: one of the only working Ancient power plants known. A geothermal plant that supplies the settlement with plentiful power. Its output has been faltering in recent years; most think due to wear; but some scholars fear that the Vault may not have been built to keep people out, but to keep something else *in*, which grows ever stronger.
- The Izani Empire's last walking **mechs**: recovered from the ruins of the city and key to their empire. ~9 m bipeds kept going in the Forgemaster's Hall. Not originally war mechs, but anything is a war mech when you are mostly fighting people with swords.
- **The Ear**: the one Ancient satellite dish the Order of the History Monks can still point at the sky.
- Salvaged Ancient engines driving generators (Locus, Xanadu).
- **Ancient’s Valley** (also the Valley of the Ancients): In the far west (name subject to change), there lies a region of dense ruins which is believed to have been the Ancient’s capital. Now it is home only to mutants, killer robots, and the rare bandit desperate enough to seek refuge there.
- **Hub 01:** a ruined arcology high in the chill, thin-aired mountains east of the Catch, the **Stalker Peaks** [the owner, 2026-10-23], named for the crossing's other great danger: **the Stalkers**, quiet robotic killers that stalk the sands, hunt down straggling caravaneers or lie in wait under the sand, and work in pairs or triads (`biomes/catch/PLAN.md` section 6c). The merchants who pass from the crater to Xanadu through the Bowl and the Catch know only that they come out of the peaks and go back into them. **No human has reached Hub 01 since the Cataclysm and lived to tell the tale** — but **foolhardy rangers of Yuni's Stalker-watch have come back with reports of an Ancient facility out there, and that the Stalkers come from it is their surmise, not a thing anyone knows** [the owner, 2026-11-24]. **There is no trail towards it; people who go that way tend not to come back.** So three tiers of knowledge stand in the world and nobody holds the third: the caravaneers' "they come out of the peaks", the Rangers' reported facility with its function guessed at, and the truth.
  - **About human size, in two variants** [the owner, 2026-10-23]: one with a **pneumatic harpoon gun**, one with **blade-arms** for close quarters (*proposed*: a pair is one of each; the harpoon pins, the blades finish). The harpooner is a white hull on two sleeved legs with a gun on each side; the blade a hunched walker with great shoulders and hooked blades on its long arms (`kits/mechs`: `st_harpooner`, `st_blade`). **A wise caravan carries explosives or more exotic Ancient weapons** to fight them; **one that does not, flees** [the owner, 2026-10-23].
  - **The author's secret** [the owner, 2026-10-23]: the Stalkers' source is **Hub 01, run by a mad AI**. No one in the world knows it; the game shows it, never says it. It was **driven mad during the Cataclysm**, and **no one is sure how**: the Ancients' contamination (§6.19), some kind of virus, or deliberate reprogramming.
- **The Rift line** [the owner, 2026-10-23]: the Ancients built **tunnels under the Outer Wall** for transport to **their settlements in the Rift**, which were less extensive than those up north but still substantial. **Ledge**, on the cliff over the great lake at the Rift's western head, is where the line comes out of the Wall (§6.1). **The Pile** (once called Cube or Arccube; renamed by the owner, 2026-11-11) is **the hub of Ancient activity in the Rift** [the owner, 2026-10-23: the most settled of these], deep in the Lizardmen's country (px 448,1237 on the model), **the reward for a player who braves the Lizardmen**. The Rift's other ruins' names and positions are **very tentative** [the owner]: *proposed*, **Chimes** at the foot of the great lake's gorge, **Cthonos**, **The Tubes** (a cavern: a station or a tunnel mouth). **Pluton** [the owner, 2026-10-23], on the Godthrone's airless flank (px 471,998, 9.7 km), **is the key to the tunnels the Ancients drove up inside the Godthrone to its summit** (17.1 km, ~270 km from Pluton) and used **for their own purposes**: not part of the public line, and **uninhabitable now**. The line was worked by an **Ancient worker caste** that went feral when the Ancients fell: the **Tungangs** (§6.1; *proposed* name, from the *tunnel gangs*). **Most of the Dalab-Ledge line runs underground** [the owner, 2026-10-23]: from portals in the Outer Wall's northern foothills (~3.5 km) to the cliff over Ledge, ~340-420 km of tunnel with its stations, sidings and side galleries, joined to the natural caves: enough underground to hold a people. *Proposed*: the rim and the Rift's walls hold **natural caverns**, wide rather than deep (lava tubes, gypsum and salt mazes, hydrothermal chambers: `biomes/riftrim/PLAN.md` section 4), which the tunnels joined where they could and the Tungangs hold.
- **The Ancients' transport network** [the owner, 2026-10-23]: mostly **above ground**: **highways connecting the arcologies and the ruins** across the crater and beyond, with passages **under the mountains** where they had to (the Rift line under the Outer Wall, and **a route under the Inner Wall** to the Valley of the Ancients): **one broad way with a guideway down its middle**, to Roketstad's Ancient spaceport and Verge's funicular among the rest. After more than a thousand years **most of it is in very bad condition** (flood-scoured in the north basin, buried in the jungle, broken where the viaducts fell), except where someone kept it up: **the Empire of Iziz and the Eternal State maintained theirs** for centuries, and **Yuni** to a degree (it has less logistical strength to bring to it). Since the Empire broke, **Voth, the Iron Republic and Dilihan** try to keep up what it built in their lands; elsewhere in the former Empire (Jimjam, the Hykkousoi, the Scyvoi, the Beast Riders, Dalab, the southern, south-western and eastern highlands) the Izani roads are overgrowing and decaying. **One route is still well kept: the Izani highway through the Cut toward the Eternal State**, except in the no man's land between Jimjam and the State. **Xanadu** keeps up part of its line, which was never extensive: **Strongbow** was the end of it. Outside these spheres the roads are badly decayed. The network joined **every arcology and every ruin**, and the cities founded on Ancient settlements (**Hook, Iziz, Yuni, Ys, Dalab**, and others to come). **The route under the Inner Wall runs west from the crater to the Valley of the Ancients**, in very bad condition now, reachable from surface settlements by shafts and side galleries, among them an arcology the Iron Republic owns. The plan for drawing it in the open world: `openworld/ANCIENT-ROADS.md`.

## 5. Themes that run through every culture

1. **Life in the ruins.** Every culture is defined partly by how it treats the Ancient remains:
  - Dalab worships them, unknowingly.
  - The Order of the History Monks studies and hides them.
  - The Salvagers' guilds (of the Republic, Iziz and more) strip them.
  - The Screamers feed captives to one, that warps them into more Screamers.
  - The abyssal people recycle them "with pride and colour, not as squalor".
  - The **Hill Talei (Ausari)** revere the Megaliths scattered through their upland and maintain a permanent keeper presence at the handful of most-intact ones near Airuna; they lime-whitewash their drystone houses and hand-paint them with asymmetric pre-Indo-European spirals and circuit motifs copied from the Megaliths' inlays.
1. **Electric light is power.** It is not entirely rare, but precious, tenuous, and jealously guarded.
  - Iziz: military, rich and civic buildings only, from hilltop generators.
  - Yuni and Locus: The only fully electrified cities in the world.
  - Dalab: The God's cold teal light "is the priests' to give".
  - Xanadu: Jealously guarded by the Sultan, who is resented for the extravagance of his Pleasure Dome.
  - The Republic: electric light for the rich, and industrial purposes.
  - Voth: for the nobility and defensive purposes only. In conquered arcologies a bit more widespread, but unreliable.
  - Little to no electric light at all: Hykkousoi, the Rustic Clansmen, Reed Lake, nomads and the abyssal people.
1. **Moebius and Jodorowsky's Dune are the look.** Every culture is drawn in Moebius's line and the costume and
  design of Jodorowsky's Dune (Moebius, Foss, Giger), over its own real-world sources (Aztec and Dunmer for Voth, Rome
  in the jungle for Iziz, Mongol and Apache for the Beast Riders, Greek and Roman for the Hykkousoi):
  - **Silhouette first.** A figure reads from far off by one big shape: an outsized collar, a crest, horns, wings, a
    halo, a broad brim, a mantle or a train. Ceremony is costume as architecture.
  - **Flat, clean colour.** Large calm fields (Moebius's pastels: peach, mint, lilac, sky, sand, pearl) against one
    strong accent; crisp borders and ornament bands rather than grime and texture.
  - **Organic and baroque.** Ribs, shells, bone, scales and segments: things grown or carved, not machined. Even
    salvaged Ancient material is worn as a relic, not as kit.
  - **Nothing mass-produced.** Every garment looks made by hand for its wearer, the poor's as much as the court's.
1. **Wealth is legible in material.** Each culture has a tiered palette, with poor, common and court tiers in the furniture catalog. Stone and gold go to the top, timber or thatch to the bottom, salvage to the middle and bottom.
1. **Wealth climbs with height.** Erewhon, Iziz's hills and Yuni's oligarch towers all put the powerful high and the poor and industry low, by the water.
1. **Caravans.** Caravanserais at Yuni, Iziz, Locus, Shade, Jimjam and the abyss suggest one long-distance trade network across the crater. Major goods include spice, gold, petrol, relics, scrap, and medicines.
1. **Big beasts do most of the work.** Millipedes turn capstans and are ranched; giant beetles are livestock at Voth; elephant bugs carry passengers; flyers and riding spiders are ridden.
1. **Vehicles are present, but again rare and precious.** Yuni can call on a small fleet of dune buggies; otherwise there are the Izizian mechs, and perhaps a few others here and there, but motor vehicles are otherwise rare. In general, the terrain outside the flat desert limits wheeled vehicles’ utility.
1. **Firearms:** Present, but not as useful as might seem. The Republic is the most skilled in their production, and generally can make musket and cannon level technology. Though they can maintain ancient automatic weapons, ammunition is vanishingly rare and modern attempts to replicate it, unreliable. Izizian shield technology made projectile weapons of little use as a weapon of war for many centuries; with their downfall, it is beginning to make a comeback.

## 6. Peoples and polities

### 6.1 Dalab: the mound-builders (SW lowlands)

- The descendants of the staff, patients and test subjects of an **Ancient genetic laboratory**, a domed compound at the centre of their land. **They do not remember this.**
- The staff's descendants became the caste of **priests and rulers**.
- **The God** is the lab's AI. Its counsel keeps biomedical knowledge alive, and it "grows more erratic every century". Its seat is a sunken chamber of cabinet banks: "a plant room to a stranger and a shrine to a priest". Its image is a rayed head with **one great eye**.
- Nearly everyone carries the photosynthesis mod and is **green-skinned**.
- **Genepriests** sell modifications to outsiders in the **Halls of Reformation**: night vision, pressure adaptation, extra limbs. Dalab healers are prized across Krator.
- **The Giant tribes of the south-west came from here.** Dalab had **several sources for its "tall genes"**, but the Talovolci's were the most potent (§6.21).
- **Dalab collects peoples** [the owner, 2026-10-23]. One of the first things Dalabites do on meeting a new people is try to **acquire some of them, by hook or by crook**, to see what their genetic code has to offer. It has not made them well liked: the Talovolci remember the skinchangers (§6.21), the Tungangs remember being taken (§6.1). The priests keep Giant guards: four-armed ceremonial guards at the temples, and two-armed street patrols in threes.
- Priests commune with The God from earth mounds built to imitate the Ancient domes. Each town's mound faces the lab. The High Priest's mound faces *away* from it, behind a ring earthwork guarded by giants.
- Castes:
  - Peasants: rammed earth, thatch and scrap, round plans.
  - Traders: timber frames.
  - Nobles: grey megalithic stone.
  - Priests: stone temples on the mounds.
- Look: "Cahokian monumentality in rammed earth, wood, stone and scrap", with Tiwanaku and Mesoamerican stone (trilithon gates, steles). "The red marks what is holy." Priests wear white with gold head-dresses.
- **Embassies** of Iziz, Voth, Yuni, and the Iron Republic.
- Livestock: the Dalab lizard (2.4 m, striped; frilled bulls). Also a monster pen of genetic aberrations and experiments.
- Six outlying towns ring the lab: Ashfold, Greenmarch, Reedholm, Oakhaven, Cornwell, Stonebrook.
- Daranch: a larger agricultural settlement, true center of their experimental breeding program.
- Blade, Span: wrecked arcologies that are northern Dalab outposts against the machines and mutants of Ancient’s Valley
  - **Span** [the owner, 2026-10-26/27; `settlements/span/PLAN.md`]: in Pan Riba's canyon on the SW highlands' tableland. An
    intact, cleared Ancient road tunnel leads up to it from the south-western lowlands, Dalab's handy way onto the plateau,
    which Dalab counts as strategic; a second tunnel leads to the Valley. Span is more than an outpost: a **Dalab trading post**,
    where Dalab trades with the plateau's people (who they are: TBD), and **a town where the SW highlanders come to test their
    strength against Dalab's finest enhanced warriors** in ritual combat, in an arena. **As long as Dalab can defeat their
    strongest warrior year after year, Dalab has their loyalty; should they lose, the consequences might not be pretty.**
    Beside the arena a **mission**: a temple where Dalab's priests try to proselytize the highlanders and where the Dalabits at
    Span worship. Downstream, on a pillar of the pillar rim, Dalab's **watch post** keeps the Valley in sight and signals the
    Cross, reached by a stair cut round the pillar's faces.
- **Ledge** (the owner, 2026-10-23): the **Ancient arcology** that gives the settlement its name, on the cliff over the great lake at the Rift's western head, across the Outer Wall: where the Ancients' Rift line came out of the Wall (§4; the Pile was the Rift's hub), and **a bridge between two levels**, the highland where the road arrives and the basin and lake ~1.3 km below, so holding it means working both. Dalab has occupied the abandoned arcology to **study the rim's flora and fauna (as strange as the Rift's, but temperate) for useful genes**. Dalab is the only real power on the rift rim (too high for the Lizardmen to venture comfortably, too far and too many Lizardmen in the way for Xanadu), because its genepriests can **mod for cold and altitude**: Dalab's people cross the Outer Wall by a road built partly through **Ancient tunnels** under its airless crest (`biomes/riftrim/PLAN.md`). **The hold is tenuous**: the distance and the crossing make every supply train an expedition. **The rim's natives are an Ancient worker caste gone feral: the Tungangs** (the owner, 2026-10-23: a name evolved from the *tunnel gangs*, *proposed*; `biomes/riftrim/PLAN.md` section 6), in **two branches, perhaps divergent**: the **underground** branch in the tunnels and caverns, and **wilder highland-dwelling** branches on the rim's fells (*proposed*: the **Fellgangs**): the crews the Ancients engineered to run the Rift line, **Morlock-like and born to the dark** (the Zeijani merely adopted the night): pale, huge-eyed and dazzled by day, echolocating by tongue-clicks, with **holds within the caverns**, which they know better than anyone. They still keep stretches of the tunnels and Ledge's lifts, the old timetable and signal codes kept as rite. **The crews were unionised, and it runs deep in them still** (the owner, 2026-10-23), though a thousand years in the dark have kept **the forms without their meanings**: syndicalist communes, each hold a **loj** under a steward elected by show of hands at an open meeting, bound by the old agreement with the Ancients (the Book), in practice often run by a charismatic steward or a big man; over them the union **President** (*Tpresden*), an honour most of the time, granted exceptional powers when the lojes agree there is a crisis; out of crisis the Tpresden judges disputes between lojes and oversees the **Fixers**, the cadre who keep up the Line far from the holds and the whole network maintained. The lojes are **numbered** after the Line's original stations north to south (Ledge's lifts are Loj Fower), an order broken by lojes lost to disaster and new ones founded as they spread into new caverns. **Tungangs once lived throughout the Rift**: those east of Chimes were wiped out in tunnel wars after the Lizardmen came, and many Fellgangs descend from those who fled; a lost loj in the east is rumoured, unheard from officially in over five hundred years. **The truth of Loj Nahn** [the owner, 2026-10-23; known to no one outside it]: the lost loj is **Loj Nahn**, the number no Tungang says. In the tunnel wars it retreated into **the upper levels of the Pile** and sealed them off. About **a thousand people** have held out there ever since, farming the arcology's **upper terraces**, surrounded by Lizardmen, and lowering **stealthy gathering parties at night** for wood and the few other things the arcology cannot give them. The Lizardmen attack any they meet, but seem to lack the means or the will to press the loj further. Five centuries on open terraces have changed them, as the fells changed the Fellgangs, and the hold is **the human heart of the reward** that waits for whoever braves the Lizardmen (both the owner's, 2026-10-23). **The Tungangs' tales of the Cataclysm** [the owner, 2026-10-23]: there was a great war, because **the Gaffers got too greedy**; the crews called **the Great Strike**, went underground, and rode out the catastrophes that followed. What happened when the Lizardmen came they are not sure of: the sagas tell of **much wailing and screaming in the Pile, and then the Lizardmen were there; and there were no Ancient bodies.** Tungang and Fellgang agree that the only thing worse than a Labber is a Lizard. With no one to negotiate with until Dalab came, the Book gathered a Midrash of **readings**, argued by the Bookmen, who **still read English** for its sake (many lojes go by an oral tradition of the laws); *skab* is the general curse (traitor, bastard). **Their tongue is Northern English worn past understanding** (*us'll nobbut gan t'wark while t'stoord sez* > *usl nobga twak wilstood sez*). Dalab's road and Ledge's lifts depend on an uneasy bargain with them, and **Dalab's cold and altitude mods were learned from their genes**, which they remember.
  - **Perhaps a fluid society** (the owner, 2026-11-03): the Tungangs, the tunnel people of the Rift and the southern
    Outer Wall, might, like the Iron Republic and Yuni, let a person rise two stations in a life (core/simulation/PLAN-MONEY.md).
  - **Friendly Morlocks** (the owner, 2026-11-10/11; `kits/tungang/PLAN.md`): pale, light-shy, nocturnal tunnel folk who are
    decent people, not monsters, and not dwarves: the night shift that never ended. **The Line is at least four tracks wide**
    (a gallery 37 m across with a two-lane service road along its west wall; where it runs above ground an Ancient highway
    runs beside it, on elevated decks over bog and water: the owner, 2026-11-11, `biomes/line/PLAN.md`), broken in places
    but mostly running: where the whole width has fallen it is cut into segments, each segment's trains
    trapped in it since the collapses, shuttling between its gaps, and **travellers walk the caverns between intact
    segments**; holds grow at the gaps. Their light is rationed and coded, **the lamp code** on every gallery and door (red a
    home, green the Line, amber work, glow-cap the passages, white the surface and danger, hooded at once), with rooms lit
    by wax. At a meeting the hands are counted **by their shadows** on a white **count wall**; every junction is cut with
    **click-ribs** that give it its own echo; the rich live in **carriage houses**, derelict cars drawn into a siding; once a
    year at **the Big Meeting** every loj walks its banner down the Line to the Tpresden; rank is **shine**, ground-glass bead
    strips on a faded copy of the crews' orange. They stand about 0.94 of a human. Much of what they own is fitted salvage of
    the Line.
  - **The stations' numbers** (the owner, 2026-11-11: "cube is loj nahn so renumber accordingly"), north to south: 1 Dalab,
    2 Shelf, 3 the Twenny junction, 4 Ledge's lifts (Loj Fower), 5 Nulab, 6 Chimes, 7 Cthonos, 8 The Tubes, **9 Cube: Loj
    Nahn, the number no one says**; the other stops are lettered halts. Loj Twenny (20) is a later founding by the Twenny
    junction. Whether the Line ran on past Cube to Theodiga, Strongbow, Stair and an arcology in the Bowl (10-13) is open.
  - **What the Line gives them** (the owner, 2026-11-11): more to trade than copper. The bores cut **veins of metal** and the
    Tungangs work them, for they need metal to keep the trains running; *maybe* something more exotic keeps the power
    running (agreed 2026-11-11: rare earths from the rift fill's carbonatites for the magnets of a power plant that runs on
    the deep middle's heat by the hot doors, and a few recharged Ancient power cells, the rarest thing they sell); they take **ice and other
    things from the mountains**; and **at least a few ventilation shafts** reach the surface, whose heads are their second
    way out (`kits/tungang/PLAN.md` §1.2.1). **The shaft heads are kept well hidden from outsiders**, and a striking Union
    might use them to take **direct action against Dalab's caravans**: up by night, a caravan's road blocked or its cargo
    taken down, and no door for Dalab to find (the owner, 2026-11-11).
  - **The Fellgangs' villages and Wildcat** (the owner, 2026-11-10/11): the Fowlers (a rope is a vote) and the Ice-cutters
    ("the Cold is owed") are built (`biomes/riftrim` stations 8 and 9). **Wildcat** is about half **Kimr** by descent
    (`biomes/labyrinth/PLAN.md` §5), and the Kimr's bravado shapes its raiding: capital-H heroism in a **scrap pueblo**, stepped
    room blocks faced in salvage, ladders pulled up at night. A raid is proposed by **a Boast** from the round room's roof and
    joined by **show of hands**; the minute book became **the Deeds**, every boast and whether it was made good; the
    Aurochs-horn helmet is earned, never inherited; its walls carry heroes and trophies, no spirits. A **market town** of
    1,000-2,000, **Blakhed** (the owner, 2026-11-11), stands at **the Blak Riba head** (5.1 px 441,1400),
    where the south road tops out of the Chimes gorge, the one land crossing between the rims. Kin to both villages and
    raiding no one, it stores the Ice-cutters' ice and the Fowlers' eggs and keeps the gorge stair's ropes; it **pays
    Dalab a toll**, whose realm holds the ground, and keeps its market peace under Dalab's claim
    (`kits/tungang/PLAN.md` 1.3.3). **Each raiding pueblo is its own band** (the owner, 2026-12-14; `kits/tungang/PLAN-FELLBANDS.md`):
    the band is the pueblo's war society, the hands raised at a Boast (about one in eight), and keeps its loot, captives and fence
    at a **fell-fire** up on the fells, named for the old picket brazier: a band is *lit*, *out*, *all out*, *settled* (bought
    off) or *put out*. The bigun takes the house's name (*t'Wildcat*) by Deeds, and every band keeps one rule of its own.
    **Wildcat's Pack** (bigun Black Annis Twa-Horn; never cut a gorge-rope; sells **Wildcat's Feather** at Blakhed's Fair; fell-fire
    the Cat's Bowl), **the Hornbairns** of Skalphorn (Hwyl Bonesinger; never rob the dead's road) and **the Crag Drove** of
    Kraghoul (the giant Ninefingers Hob; never take the last beast). They share out in autumn into the pueblo's books.
    (`kits/tungang/PLAN.md` 1.3.3). West of Nulab live three more Fellgang peoples (the owner, 2026-11-11): **the
    drovers** of the west highland, **the pass-keepers** at the foot of Copper Glacier's pass, and **the coppersmiths**,
    who work the glacier's copper. The richer skarn west of Nulab is a Dalab mining hamlet (`kits/tungang/PLAN.md`
    1.3.4). **The Travellers** (the
    owner, 2026-11-11) are the Fellgang families who live on the road, with some cultural similarities to the Irish
    Travellers: hauling, dealing in beasts and goods, mending salvage, guiding, portering on the Line's branches near the
    surface but never deeper in, save for **one clan that ventures into the dark unexplored caverns** and services and
    porters for the underground and the ventilation shafts (the owner, 2026-11-11: **the Kradz**, *dark* said backwards in the cant; they marry into the lojes more than any other
    family, and their way-marks and enamel-plate maps are the best of the Line's unknown parts);
    barrel-top sledge-wagons and halting places along the lantern roads; a yearly Fair
    on a fell everyone knows, and a cant of their own (`lore/tongues-of-krator.html`, "The Travellers' cant").
- **Language.** Two tongues. The priests' **high tongue** is our English, held in place because the God only answers to it; that is the root of priestly rule. The peasants' **low tongue** drifted like a creole: *the* fused on as *da-* (*Dalab* = the lab, *Daranch* = the ranch), plural *-dem*, tense particles *di/go/a*. Latin letters; the God's fixed-width letters are holy. The oldest prayers are the staff's prompts; the formula that let the God forget is lost. The lab had a rival at Ys (§6.16). `lore/tongues-of-krator.html` [the owner, Oct 2026]

### 6.2 The Empire of Iziz: the Izani (hyperjungle)

- It is believed that Iziz was a very important city to the Ancients; certainly it contains the largest collection of Ancient ruins outside the Valley of the Ancients itself. But it was long abandoned and covered by jungle when the Izani tribe adopted it as their new home. It is not clear where the Izani came from originally, though their legends suggest they came from a destroyed arcology and wandered the jungle for many generations. Using the mechs and shield technology found there in the ruins, they were able to establish an Empire of the Crater that lasted almost 800 years; though this Empire had only toeholds outside the Inner Wall, it was the largest polity seen since the Cataclysm. But the technology has degraded and with it, so has the Empire. Around 300 years ago, a succession dispute drove one claimant, Mav of House Duxun, into exile; when she and her followers learned to ride the quetzal, they impressed the disparate Beast Rider tribes and united them into a unified force for the first time ever, launching an invasion to reclaim her throne. This invasion failed, but the western territories used it as an opportunity to declare independence, just in time for the Vothic invasions across the Inner Wall were beginning. The Empire of Iziz has seen better days, but with the recent recapture of Hook from Vothic control, things may be beginning to turn around….Copper roofs "where the Empire still can".
- City:
  - Walled, with a moat and four gates.
  - Three mesa hills "like the hills of Rome": the palace citadel, the temple hill and the arena hill.
  - A ruined spaceport on the NW causeway; a farm belt.
- Palace: its hall is a converted Ancient hangar "for entertaining Izani and foreign nobles". Emblem: an **orb**; the culture's sign elsewhere is a **sun**.
- Materials by class:
  - Timber: everyone.
  - Reclaimed Ancient metal: poor and middle.
  - Plaster: middle.
  - Orange ashlar and verdigris copper: rich and civic.
  - Palm thatch: poor.
- Guilds:
  - Farmers.
  - Beast Hunters (trophy hall with a great skull).
  - Forgemasters (the mechs).
  - Salvagers, in an Ancient lab, "the Reliquary".
  - Mercenaries, in an Ancient police station, "the Watch".
- Ancient Iziz Style: Iziz forms built the Ancients' way, such as tripod markets hung from reclaimed skyscrapers.
- Ships: a turtle ship plated with Ancient hex plate, a dhoni, a wheel galley, a salvage lighter.
- **History:** the Izani Empire once held Roketstad as a munitions hub until the **Mutiny of the 3rd Legion**.
- **The Izani Empire at its height controlled the whole central crater, the central highlands, much of the eastern desert, and large parts of the N, NW and SW lowlands.**
- **Now controls the SW crater and some stretches of desert leading to eastern and southern trade routes**
- **Settlements:**
  - **Talia** (gateway to the east): the last major city before the passes east to the desert and the abyss, about 240 km east-north-east of Iziz, rich on the caravan trade. Founded after the Cataclysm by the **Talei**, a sister people of the Izani, and one of the first cities to submit to Iziz; their language and culture long ago assimilated to Iziz's (the Veii to Iziz's Rome), but they keep their own architecture and intellectual life. Their old faith was close to the Izani one but paired the **Sun and the Giant** as father and mother; they follow the Izani state religion now, and the pairing survives in their temple's images. White Greek and Byzantine building with baroque, neoclassical and Indian forms on the civic and wealthy, Iziz orange accents, richly gilded on the rich and civic; no Ancient buildings. **The University of Talia**, a walled quarter about twice the Ancient campus's footprint, is second only to the Aggonmekki in Yuni for science and ahead of it in the arts and high culture. An Izani governor's palace (domed hall, ring of domed pavilions) receives the Talei council. `kits/talia/PLAN.md` [the owner, Oct 2026]
  - **Pylon**: a vassal city on a savannah mini-plateau about 190 km west of Iziz, a former arcology city round the **Monolith** (an Ancient slab arcology 1,100 m tall with a through-arch and three oculi, now a ruin). The Monolith stands at the centre of a rectangular grid of Ancient buildings, mostly repaired on one side (the city's temple, an Ancient building reclaimed, and its civic core) and mostly ruined on the other, where the scrap district works the ruins. A major scrap and salvage hub, industrial in feel; its post-Cataclysm buildings imitate the Ancients (blocky, modernist, white and orange). The Salvagers' Guild is its real power; the Izani governor takes the Emperor's tithe of the salvage. `kits/pylon/PLAN.md` [the owner, Oct 2026]
  - **Mantis** (the owner, 2026-10-23): an **oasis town** on the south-west shore of the Bowl's great salt lake, in the one green pocket of monsoon forest and savanna on a hot-desert shore (px 841,834, -976 m, ~1,550 mm; `biomes/sedesert/PLAN-BOWL.md`), an **Iziz holding**. It grew under **Yuni's** influence and was later **taken over by Izani merchant houses**; it may want a vassal kit of its own (`settlements/iziz/VASSAL-KITS.md`). Named after the **Bowl mantis**, a large predator of the region.
  - Port Tobin (major port, Iziz proper is landlocked)
  - Fort Vaklu (fort against the beast riders)
  - **Hook** (the Ancient port city; retaken from Voth a few months before game start): the premier port of the Ring Sea, on the sea's southern shore (the scale model has it at px 537,596: the sea to the north, the East Ring Isles 45 km offshore to the east, the Throne 50 km to the north-east). It stands on a narrow shelf of Izani coast: the cliff that is the Crag Men's northern border rises 4 km behind the city, and the Vothic Kingdom's border is about 45 km west along the coast, Temora and Almua beyond it; Voth is 230 km south-west, Iziz 330 km east, Port Tobin 260 km east along the shore, Tethys 340 km north-west across the sea. The Izani call it *Uga* (`tools/scale-model/river_names.py`). Named for **the Hook**, the Ancients' great pier and the hooked breakwater of sea platforms off its end, which still shelter the harbour. **Hook was a far larger Ancient city, laid out like Alexandria** (the owner, 2026-11-24): the whole is still called Hook (*Huka* to the Hukoa), and the living town is **Port Hook**, on the spit that was the city's Pharos, joined to the mainland by an Ancient causeway. The old city on the mainland behind the harbours is ruin gone to jungle, and two of its quarters sank in the Cataclysm: one in the lagoon behind the spit, where the Nekropolis stood at Alexandria, and a peninsula that once closed the great harbour into a lagoon, trailing off to the north-east. Salvagers' camps, Hukoa stilt villages among the drowned stumps and Hykkousoi pods on the towers that still stand; picked clean near the port, wilder with distance, jungle to the crowns far off; the Izani patrol its edge (`settlements/hook/PROPOSAL-METROPOLIS.md`). The port uses every segment of the Ancient Port kit (`kits/port`) at least once, and its architecture is **nautical salvage** above all: hulls turned to roofs, container towers, ships' superstructures as watch towers, the stack town on a grounded ultra-large freighter, rope bridges between stilt houses. A cultural melting pot laid down in layers by its rulers, each layer still standing:
    1. **The Hukoa** (the owner, 2026-10-17; the city is *Huka* in their tongue, a western Islander speech, Hikau, that kept its h and k; the regular Hikau word for a fish-hook is *huku*, the east's *uʻu*, so the name is older than the rule, as Kautoa's is), a cousin people of the Ring Sea Islanders, settled the ruined port about nine centuries ago and live there still as its fishers, boatwrights and lightermen: the West Islander style patched with scrap, boats turned to houses, the fishing harbour and the haven at the western point.
    2. **A colony of Tethys** (the Hykkousoi): a Tethyan quarter of grown nacre and bronze round the old passenger terminal, a sea temple, a drowned mole; a Hykkousoi minority remains, pearl divers and pilots.
    3. **A vassal of Kautoa** in the island kingdom's great days: a Kautoan governor's house with spire roofs, Kautoan ancestor shrines, the East Islander style among the West.
    4. **The Izani Empire** took Hook about five centuries ago and made it the premier port of the Ring Sea: the Customs House in the Ancient Port Authority, the Imperial Arsenal in the graving docks, the orange ashlar and copper of the Vernacular on the heights behind the harbour, Ancient Iziz style (markets hung from reclaimed towers) on the quays. Iziz proper is landlocked; Hook was its fleet's home and its window on the sea.
    5. **The Pirate Emperors** (about 300 to 190 years before present). In the civil war a rival claimant to Mav, **Edguarda Marxal** (Edward of the Marshal's house: the admiral of the western fleet, a Duxun by his mother), took the city and refused to submit to Iziz even after the war with the Beast Riders became a de facto truce. He crowned himself *Emparar de Uga*, Emperor at Hook, and his line of five styled themselves the true Emperors of Iziz in exile and lived by the sea-robbery of every coast of the Ring Sea; Iziz called them the *Emparaz Pirataz* (said *pirat'az*), the Pirate Emperors. Their seat was the Ancient drone carrier at the deep-water berth (**the Iron Court**), their navy the submarine pens, their justice the gibbets along the Hook. Their sign was **the Hooked Sun**: the Izani sun in gold, pierced through by a fish-hook, on a black field; the black and red jacks of the Ring Sea's pirates descend from that black field, Bloody Ruephus's among them (`settlements/noahs-regret`), and the pirates count themselves the Emperors' heirs. The last of the line, **Gualtar Marxal** (Walter), is *Gualtar Dafal*, Walter the Fallen, in the Izani chronicles. [names: the owner, 2026-10-17, by the Izani rules on `lore/tongues-of-krator.html`]
    6. **Voth** (about 190 years before present to a few months ago). After the destruction of Wing, Hook surrendered to Tzintzun's Chichani (§6.12); Gualtar Marxal, the last Pirate Emperor, was executed on the quay, and the region drew a legitimate sigh of relief. Voth ruled for over a century and a half and left almost as much of a mark as Iziz: a Temple pyramid of the Sun on the old heliport pad, an Ordinator fortress over the submarine pens, a canton of Vothic townhouses and a necropolis in the fuel-tank farm, the slave market in the container compounds, the diamond on every gate, gold and purple on the civic.
    7. **The reconquest.** The new emperor **Vinzenda IX** reformed the Izani military and retook Hook a few months before game start: the Izani Empire's first major victory since the civil war era and Voth's first major defeat. The Vothic garrison fought from the Iron Court and the submarine pens, and the town surrendered whole when the fortress wall was breached by Izani mechs, so the fighting marked only the eastern harbour. The city at game start is a few months into the occupation: fresh war damage on the eastern harbour and the Ordinator fortress, the pier and the Customs already repaired for the fleet, a legion camp under the pyramid and two war-walkers on the Hook, Vothic diamonds painted over with the Izani sun, the sacrifice platform torn down, an Izani garrison and a new governor in the Customs House, a large and uneasy Chichani population (a quarter of the city, in the Sun Canton and on the Heights' west slope, under curfew), Hukoa (the largest people, a third) and Hykkousoi quarters hoping for the old privileges back, the slave market's Nazarite and Wingman slaves freed by the Emperor's decree and living in the container towers with nothing, and a Vothic fleet somewhere over the horizon. `settlements/hook/PLAN.md` [the owner, Oct 2026]
  - Verge Upper City
- **The veterans' enclaves.** In its waxing years the Empire settled discharged legionnaires in colonies beyond its core, each holding a road or a ruin and every settler bound to muster: **Dilihan** (NW crater, “The Cut” region), **Shell Province** (west of the Beast Riders) and **Nusidi** (ruined in the civil war). Dilihan and Shell are the Empire's two remaining enclaves, loyalist strongholds cut off from the main empire, each living on a port (the owner, 2026-10-26). The northern lowlands also had many loyalists.
  - **Dilihan, the premier settlement of the Cut** (the owner, 2026-10-18; each point marked *proposed* is this session's and waits on the owner). **The Cut** is effectively a pass through the northern highlands, joining the north-western lowlands to the inner crater, but it is no valley: **it was made in the Cataclysm by an Ancient eigenweapon, whose detonation deleted a perfectly spherical volume of matter** (the owner, 2026-10-18). **It went off in orbit** (the owner, 2026-10-23), or projected its deletion from there: a sphere some five hundred kilometres in radius, almost all of it empty space, whose bottom grazed the planet. What is left is **the bottom of the sphere**: a shallow round bowl bitten out of the Wall, about 150 km across and 5 km deep (`biomes/cut/PLAN.md`), its floor a smooth concave curve, its sides rising into the mountains on east and west with the cut faces still bare where nothing has had time to weather, open to the lowlands on the north and the crater on the south where the sphere broke the range's two flanks. **The sphere took a column of the sky with it**: the air falling back into the void was heard and felt across the crater (the owner, 2026-10-23). Its biome has no kit yet (a **Cut kit** is to come later; until then the builds read the highlands and lowlands kits in place). It is a geographic region on the scale model (px 427-502 by 264-340, about 150 by 150 km, a near-circle), with Jimjam's lake country north of it, the Iron Republic's border west, the Scyvoi's drylands south-west, the Hykkousoi League's coast south (Trigon 160 km, Ys 175 km), the Hexahedron and Screamer Country east (166 km) and the Free Clans north-east. Dilihan stands at its southern end (px 472,333), 226 km south of Jimjam, 780 km from Iziz as the quetzal flies. **In the waxing years of the Empire**, five or six centuries ago, when the legions had pacified the north, the Cut was one of the regions settled by **Izani ex-legionnaires**: a veterans' colony holding the pass road between the lowlands and the crater, every settler a discharged soldier with a plot and the duty to muster. The Cut has no Ancient ruin to build from (the weapon deleted whatever stood there), so the colonists built as their nearest neighbour built: the **old quarter** is a core of **Jimjam-style** buildings, red and yellow brick with white marble trim, domes, staged spires and Tudor chimneys, laid by Jimjam masons with Jimjam brick, round a forum, a temple of the sun and the colony's first wall. As the colony grew into a city the Izani built as they do at home: districts in the **Iziz Vernacular** style take up four times the old quarter's area round it, timber and plaster and orange ashlar, copper where the city can afford it. A **governor's palace** on the vassal cities' programme (`settlements/iziz/VASSAL-KITS.md` §3, as Pylon's and Talia's) with Jimjamite flourish: brick arcades, a gold onion dome over the audience hall, chhatri pavilions for the seven, marble string courses, ornamental chimney stacks. **The region was loyalist** in the civil war and stayed loyal when the western territories declared independence. For centuries its lifeline to the Empire was **Port Visas**, on the coast (px 528,382, about 150 km south-east of Dilihan and 100 km south-west of the Hexahedron), through which came governors, coin, reliefs and the Emperor's letters. **About 120 years ago a Screamer raid all but destroyed Port Visas** (§6.7; the owner, 2026-10-26); it is a burnt-out ruin now, where **about 1,000 people** keep the few quays that still work (the owner, 2026-10-27), and since then Dilihan has drifted into more and more **de facto independence**: between Dilihan and Iziz lie the League's coast, the Scyvoi, the Screamers and the whole width of the Ring Sea, and with no port of its own the colony governed itself until Iziz's recent reconciliation with the Hykkousoi (§6.16) gave its envoys the League's coast and ships. **The governor is chosen by the veterans' council and confirmed by Iziz by letter**, a year or two late, and carries the Izani title (the owner, 2026-10-18). **Dilihan speaks Izani with a light dusting of loans from Jamṭōkku** (the owner, 2026-10-18): the colonists' Izani is old-fashioned (none of the court's clipped forms, §6.2 "Language"), with Jimjam words for brick and kiln, the count and its days, measures and market wares, and they date their contracts by Jimjam's reckoning (§6.14) because every caravan that reaches them does. **Iziz has kept up diplomatic contact all along**, increasing lately as relations between the Hykkousoi and Iziz have improved (the alliance, §6.16), which lets Izani envoys **cross the League's territory**: down the Cut to the League's coast, by Hykkousoi ship across the Ring Sea to Hook, now the Empire's again, and so to Iziz. The League is wary of exactly this: the Empire would like Dilihan re-united, and an Izani road through Hykkousoi country is a step toward it (§6.16). Dilihan leans on Jimjam for trade (§11). **The name** is Jimjam's, heard through an Izani accent (the owner, 2026-10-18): Jamṭōkku *Ḍeḷḷu-Hanḍu*, "Dell-Hand", the hands of land in the dell: *ḍeḷḷu* is English *dell*, the bowl the Jimjam saw from their lake, and *hanḍu*, "hand", is Jamṭōkku's measure word for a plot of land (§6.14, the measure words), so the name is what Jimjam's masons and almanac-sellers called the veterans' allotments. The Izani ear flattened the retroflexes to *d* and *l*, heard the doubled *ḷḷ* as a higher vowel, dropped the *-u* endings and the second *d*, and wrote *Dilihan*, keeping an *h* its own speech no longer sounds because the Jimjam say it. `lore/tongues-of-krator.html` is to carry the pair. `settlements/dilihan/PLAN.md`
  - **Shell Province** (the owner, 2026-10-26): the Empire's other enclave, west of the Beast Riders' country. Its seat is **Shell** (px 630,329; 150 km east of the Hexahedron, 250 km north-west of Pinnacle Rock), an Ancient arcology that Iziz partly cleared and colonised with veterans, as at Dilihan and the now-ruined Nusidi, **about 600 years before game start**, in the Empire's **northern basin campaigns**, when Iziz carried its authority to the edge of Korona (the owner, 2026-10-27); it is named for its look, a stack of clamshells, tier on tier. **Port Goto**, on the coast 84 km south of Shell (px 646,368), is its lifeline to the Empire, and is mostly secure, so **Iziz holds Shell far more tightly than it holds Dilihan**: governors, reliefs and orders come by sea and are not a year late. It is still subject to **Beast Rider raids** (§6.6).
  - **Nusidi** (px 724,540): a veterans' colony like Dilihan and Shell, in the Beast Riders' own country, 86 km from Girder and Fort Vaklu and 140 km from Mav's Refuge. It was **lost in the civil war, when the tribes rose under Mav** (the owner, 2026-10-27). Iziz has tried to resettle it since, and it remains **highly contested** ground between the Empire and the Riders.
- **The Talent** (the owner, 2026-11-03): the Empire's coin, and the one money of the crater's trade. Every nation keeps
  its own currency, but caravaneers and traders everywhere take the Izani Talent, and the player buys and sells in it.
  (core/simulation/PLAN-MONEY.md holds how the sim keeps it.)
- **Language and script.** Izani: English gone Romance with a Star Wars edge (h lost, w > gu, -ng > ñ, prothetic *is-*, final vowels, *-ar*, plurals in *-z*, x = sh) and a Georgian bite learned from the subject jungle tribes before the Mutiny: ejectives where English glottalises (after s, and stops left unvoiced before the final *-a*: *ist'ar*, *port'a*, *mek'a*; unwritten, so no spelling changed) and q = q'. Since the civil war the court drops an unstressed first vowel (*rrpublik'a*, *kmandar*) and marks a finished act with *da-* from *down* (*dafal*). *Izani* = Iziz + *-ian* > *-ani*; *Duxun* = duke's son. 27 straight-cut capitals, the parent of the Vothic letters and used unchanged by the Republic. `lore/tongues-of-krator.html` [the owner, Oct 2026]

- **The Talovolci** (§6.21) [the owner, 2026-10-23]: the Cloud Giants of the southern highlands, de jure the Empire's,
  lightly held; their tribute was people, recruited into **the Legion**, and a fair number still come to join it, which
  is why the Empire leaves them alone now that they are independent in all but name.

### 6.3 The Iron Republic (highlands of the Inner Wall)

- The most settled, developed highland state. Russian and Transylvanian Saxon architecture; Peleș villas for the grand; East-Asian dougong on civic eaves; Tlingit/PNW-coast formline carving.
- **Capital: Roketstad**. "Once an Ancient spaceport, a munitions hub of the Izani Empire, and since the Mutiny of the 3rd Legion, the capital and forge town of the Iron Republic, ~5 000 souls"; later made the capital and doubled in size.
  - Districts: Scraptown, the Scrap Kontor, a wreck market.
  - **The Fallen Arcology**: a crashed ship broken in two, with a poor town in the cleft.
- **Emblem**: a triskelion of three arms, each fist holding a sword at 90°. Colour: red.
- **Faith:** polytheist?. The **Temple of the Pantheon** has the gods as carved pillars round the precinct, plus animal totems of gods and guilds. [ed: this is sort of a placeholder atm and subject to change]. Totems proper are tribal only.
- Guilds:
  - Mercenaries.
  - Alchemists (high explosives).
  - Farmers.
  - Smiths.
  - Mechanics (clockwork).
  - Astronomers (orrery, observatory). With the brass telescope in their copper dome at Roketstad they have **just discovered the Wanderer** (§6.14), the first planet found since the Ancients fell, a faint spot that leaves the path every other planet walks; they call it ***Vandrer***. Their tables are a rival to Jimjam's almanacs, and they are selling the Raja a telescope (§6.14, the quest hook) (the owner, 2026-10-26).
  - **Salvagers**, formerly Scavengers: "those who strip the Ancient ruins".
  - **Rocketeers**.
- Capital institutions: the Hall of the Republic, the **Arsenal** (racks of rockets), the Mint and Treasury, the Forgehouse.
- **The First Citizen** is the Republic's head of state (the owner, 2026-11-09): the Republic's military headquarters and the First Citizen's residence are Roketstad's **Fortress**; the Hall of the Republic is the **Assembly of Citizens**' house, presided over by its own Speaker, where the First Citizen speaks as a citizen (`kits/highlands/hall/BLUEPRINT.md`, `kits/highlands/fortress/BLUEPRINT.md`).
- A salvage culture: houses in fuel tanks, rocket stages and hull plate. **Shipbreakers** dismantle the ships "that came down short of the port".
- Murals: Norse and Celtic knots, triskele, tree of life, wolves, Mjölnir, the green gas giant, and **rockets** (Republic only).
- Landlocked: no ships.
- **A fluid society** (the owner, 2026-11-03): class follows profession everywhere, but the Republic offers more room to rise
  than most: a person may climb two stations in a lifetime, not one (core/simulation/PLAN-MONEY.md).
- **Language.** **Hajlandsk** (Highlandish): the Third Legion's highland auxiliaries' English, gone Norse and Slavic (w > v, th > t, e > je, k > č, syllabic r, postposed *-et* article), with Izani words for law, rank and the state on top (*sidizan* citizen, *serviz*, *guar*; *kiñ* now means tyrant). Motto *Serviz gir sidizan*, “service makes a citizen”. Written in the Izani alphabet unchanged. The **Legion cant**, the Third Legion's camp speech that every citizen speaks: words joined with an apostrophe, the first losing its final vowel, highland and Izani mixed (*jern'knekt* veteran, *lejon'tjen* Legion service, *sid'kiñ* Izani governor, *Rok'stad*); the barracks motto is *Tjen'gir sidizan*. Hajlandsk has no ejectives: Izani *port'a* is Republican *porta*. The Free Clans (§6.4) keep it without the Izani layer. `lore/tongues-of-krator.html` [the owner, Oct 2026; Painted Men severed 2026-11-19]

### 6.4 The Free Clans of Ardent (northeast of the Republic)

- **Reformed highland reivers turned "civilised" free-companies** (the owner, 2026-11-27): same **Hajlandsk** highland stock as the Iron Republic (§6.3, kept without the Izani Legion officer-layer). Centuries ago, the nine highland clans were the dread ***Rajvrar*** ("Reivers"), harrying Jimjam's lotus-canal plain, the Cut, the breached-dam basins and the eastern Republican cantons every autumn. Facing combined retaliation, the nine clan-chiefs (*kungar*) met around the **Bronze Oath-Anvil** above Ardent and swore the **Peace of the Nine Stones (*Najn-Stajn Fredet*)**: outlawing raids and fire-raising against hearth-neighbours under pain of outlawry, establishing the **Clanthing (*Klan-Tinget*)** under an **elected Law-Speaker (*Lov-Talr*)**, and exporting their martial violence abroad as **chartered mercenary bands (*Fraj-Bantar*)**.
- **Martial pride & "riding a season":** Prowess at arms is the measure of standing. No youth (man or woman) may speak at the Clanthing, wear a clan's cast-bronze shoulder-medallion, or raise a family stone tower (*čip*) until they have **ridden at least two foreign seasons** under a free-company pennant. Hearth walls hang with heirloom bronze-bossed bucklers, broadswords, curved Caucasus-style *čindžal* daggers and foreign campaign standards; burgh feuds are settled by witnessed first-blood duels in the cobbled ring before Ardent's Tolbooth.
- **The Silk Trail & hard-times banditry:** Standing on the healthy upland hinge right above `Serai`, `Korona` and `Silkhead`, Free-Clan companies are the premier hired caravan-guards along the **Silk Trail** (`Spider Lake -> Ham-Tsek -> Korona -> Silkhead -> Serai / Shell / Jimjam`), bringing home `Torgo` gold-brocade silks, silver and spice. **When times turn bad** — a frost-blighted `frostoat` harvest, a silk embargo, or an employer leaving a band `>14` days unpaid — companies invert their clan bronze-discs ("turning the disc", *vjent skivet*), style themselves ***Brøkn-Čin* ("Broken-Kin" caterans)** so their home clan at the Thing keeps plausible deniability, and **prey as highwaymen upon the very Silk Trail caravans they guarded the season before** (`MERCENARIES-SCOPE.md` `MC-06`; `BANDITS-PIRATES-BOUNTIES-SCOPE.md` `BF-04`).
- **Architecture — Scottish Baronial × Caucasus (*Old Tbilisi & Svaneti*) × Carved Highland Rustic** (the owner, 2026-11-27; `kits/highlands` `82-rus-baronial.js`, distinct from `kits/dzagh-vardzi`'s apricot tuff & quartz pyramids):
  - Rural valleys keep Norse/Carpathian round-log crofts, stave churches and turf roofs; **Ardent and the clan-seats** are quaint, tightly packed upland burghs of **narrow winding cobbled wynds, stepped vennels and vaulted stone *pend* closes**.
  - **Scottish Baronial:** lime-harled (oatmeal, ochre, oxblood-falu) stone walls with dressed granite quoins, **crow-stepped (corbie-stepped) gables**, corbelled corner **pepperpot bartizans** under conical slate roofs, and the **Free-Company Tolbooth** with its cast-bronze muster-bell spire.
  - **Caucasus (*Old Tbilisi, Svaneti & Tusheti*):** cantilevered, intricately fret-sawn **wooden *aivani* balconies and verandas** jutting out over the narrow cobbles (marrying directly with Slavic/Carpathian *nalichniki* and *prichelina* woodwork), battered stone **Svan *koshki* / Scottish peel-towers (*čipar*)** with machicolated crowns attached to proud clan houses, street-level vaulted *marani* wine-and-scotch cellars, and a **Georgian *darbazi* corbelled octagonal swallow-dome** crowning the Clanthing's Winter Law-Hall. No electric light anywhere: hearth light and forge fire only.
- **Sign, Bronze, Cooperage & Capital / Clan-Seat Scotch & Whiskey** (the owner, 2026-11-27/28; `core/region/FREE-CLANS-SCOPE.md`): Sign is the **fir**, paired with clan crests and antler/weapon trophies. **Major nearby sources of copper and tin** (`geology.json` `copper:120..130, tin:200`) make **cast bronze** ubiquitous where other highlanders use iron or salvage: bronze bells, bronze bartizan finials, bronze clan-shields, bronze-hooped cooperage casks (`hl_rus_cooperage`, substituting for the Clans' zero potters' clay), non-sparking bronze-mortar saltpeter powder mills (`hl_rus_saltpeter_mill`), light mule-drawn cast-bronze field guns, and hammered copper-and-bronze swan-neck pot stills. Alongside bronze, hardy highland mounts (`hl_rus_caravan_stables`), juniper/sky-poppy botanicals (`hl_rus_apothecary`), clan tartans (`hl_rus_plaid_dyer`), and mercenary bands, **Free Clans single-malt scotch and highland whiskey (`~460 t/yr`)** are a major continental export: inside Ardent's western Maltings Garth stands the **Clanthing Capital Quadruple-Pagoda Scotch Distillery & Bonded Spirit Customs Vault** (`hl_rus_capital_distillery`, *Ardent Stør-Bränneriet*), while three Clan Seats hold the **Twin-Pagoda Distillery Charter** (`hl_rus_great_distillery` — Doig double-pagoda peat kilns, Baronial copper pot-still halls, and Caucasus *marani* cask vaults) — **Čin Hjartstajn** (*Hjart-Bränneriet* at Ardent, peated `frostoat` single-malt scotch), **Čin Sjelk-Vač** (*Öster-Bränneriet* at Österbänk, Silk-Trail wine-cask gold whiskey), and **Čin Klip-Čip** (*Klippe-Bränneriet* at Klippeport on the Cut Sill, smoked-oak highland scotch).
- **Ardent & the `FC1–FC4` Polygon** (`px 830, 553` on Scale Model 5.1, `+2,802 m`, `1.13 atm`; `rmumc5ov15a8k` + Upper Cut Sill = `42,668 km²`, `27,200` souls across `FC1–FC4`; `settlements/ardent/` & `core/region/FREE-CLANS-SCOPE.md`): walled capital burgh (`8,000` souls) and meeting place of the **Clanthing**. **Allied with Dilihan** (§6.2) against the Iron Republic, which covets the Clans' bronze and the Cut road; Dilihan keeps an envoy's lodge by the Law-Hall. While the eight rural valley clan-seats/works (`Malmdal`, `Österbänk`, `Koppardal`, `Kopparberg`, `Stannvik`, `Klippeport`, `Vaktberg`, `Järnhold`, `Salpetervik`) rely on standalone *koshki* peel-towers, **Ardent itself is a compact, tightly packed `500 × 500 m` walled mountain capital** of `3.0–5.8 m` narrow cobbled wynds and closes, enclosed by battered Highland-Caucasus granite curtain walls (`hl_rus_burgh_wall`), machicolated Svaneti-Baronial curtain towers (`hl_rus_wall_tower`), octagonal pepperpot corner bastions (`hl_rus_wall_bastion`), and four twin-*koshki* gatehouses (`hl_rus_burgh_gate`).
- **The Nine Clans of the Clanthing** (*proposed*, grounded across `FC1–FC4` in `core/region/FREE-CLANS-SCOPE.md`): (1) **Čin Bjelsmidt** (*Bell-Smith*, Ardent foundry bowl — bronze bell & crossed hammers), (2) **Čin Hjartstajn** (*Hearth-Stone*, Ardent burgh peace-keepers & *Hjart-Bränneriet* Great Peat-Scotch Distillery — crowned fir & crow-stepped gable), (3) **Čin Torgo-Vulf** (*Market-Wolf*, Malmdal `825,561` — leaping wolf & balance; Silk-Trail brocade captains), (4) **Čin Sjelk-Vač** (*Silk-Watch*, Österbänk `858,497` — spindle & crossed lances; *Öster-Bränneriet* Great Silk-Cask Whiskey Distillery), (5) **Čin Kopardal** (*Copper-Dale*, Koppardal `870,476` — boar's head & verdigris shield), (6) **Čin Klip-Čip** (*Cliff-Keep*, Klippeport `744,596` & Kopparberg `798,554` — peel-tower & pickaxe; *Klippe-Bränneriet* Great Cut-Glen Scotch Distillery), (7) **Čin Fajr-Vakt** (*Fire-Watch*, Vaktberg `816,616` `+4,250 m` Screamer-rim beacons — blazing cresset & stag antlers), (8) **Čin Jern-Hors** (*Iron-Horse*, Järnhold `860,562` — rearing charger & bronze gun-wheel), and (9) **Čin Rjet-Kling** (*Red-Blade*, Salpetervik `866,526` — curved *čindžal* dagger & saltpeter star; quickest to "turn the disc" into Silk-Trail reivers).


### 6.5 The Painted Men (northeast danxia & badland cliff tribes — independent origin)

- "The Painted Men and other raider tribes of the northeast high country." **Severed from the Highlanders (`Iron Republic` and `Free Clans`) in origins and lore** (the owner, 2026-11-19), and **shifted off their former Tlingit look** (which moved to the `Timpar-Kuran` of the Veiled Mountains, §6.25; the owner, 2026-11-27): an independent people of the northeast painted badlands and sheer danxia canyons (`biomes/paintedhighlands`), never auxiliaries of the Third Legion and sharing no ancestry with Hajlandsk.
- **Australian Aboriginal (Arnhem Land / Kimberley) + Amazonian (Xingu / Kayapó) synthesis, grounded in plateau materials** (the owner, 2026-11-27):
  - **No bamboo or tall straight timber grows on the 3,000–4,000 m steppe plateau** (`231 mm/yr` rain): the Painted Men build from **tabular `danxia` sandstone slabs** spalled along seep contacts, **polychrome `badland` bentonite-and-ash clay daub** (sun-hardened under dry cliff overhangs), short gnarled **`paintedjuniper` and `paintedpinyon` *viga* roof joists and notched trunk ladders**, wet-wall **`paintedoak`, `paintedmaple`, mountain mahogany, and willow withes** from canyon/moat seeps, **`Stripe bunchgrass` thatch**, and cured slabs of peeled oak/juniper bark.
  - **Cliff-alcove roomblocks and talus *maloca* halls:** Mesa Verde- and Dogon-style sandstone-and-daub roomblocks tucked into sunny north-facing seep alcoves, paired on wider canyon fans and ledges with oval **bunchgrass-thatched communal warrior *malocas*** framed on bent oak/juniper crucks around sunken shamanic stone circles.
  - **Arnhem Land *rarrk* cross-hatching and sandstone rock art:** whole cliff overhangs, plastered alcove walls, and cured bark screens painted with mineral pigments dug from the plateau's beds (**red ochre, rabbitbrush/ochre yellow, pipeclay white, lignite/pinyon-soot black, and celadonite-teal**) in fine polychrome reed-brush *rarrk* cross-hatching, **X-ray beast figures** (showing spine, heart, and lungs), **stencilled open hands**, **concentric waterhole-and-track Dreaming maps**, and tall **Wandjina- and Gwion-like spirit silhouettes** high on the canyon walls.
  - **Carved *Pukamani* / *Lorrkon* clan and mortuary poles** (solid and hollow canyon-oak and juniper logs banded in dots, *rarrk* meshes, and radiant **Korona-trench feather crests**) at ledge lips and superbloom playa truce-rings, replacing Pacific-Northwest totem poles.
  - **Body paint, featherwork, arms, and pottery-free vessels:** warriors coat their bodies from head to toe in bold crimson-ochre, jet-black, pipeclay-white, and celadonite-teal **Amazonian geometric bands and dot-meshes** (why every neighbour calls them the Painted Men), crowned with iridescent Korona-border feather diadems and carrying mountain-mahogany **woomera spear-throwers**, willow/hardwood darts, flat war-clubs, painted bark/hide shields, and whirling **bullroarers**; with zero kiln-grade brick-clay (bentonite cracks in fire) and no bamboo, households use **pinyon-pitch-sealed coiled willow water-baskets (*tus*)**, **carved oak/juniper-burl *coolamon* troughs**, pronghorn-hide bags, and raided iron cauldrons.
- Sign: the **stencilled ochre hand inside concentric track-rings** (colours: red ochre, pipeclay white, charcoal black, celadonite teal).
- **Language.** **Payntja-Tuka** ("Paint-Talk", spoken by the *Payntja-Mana*, the Painted Men; the owner, 2026-11-27): English evolved in an **Australian Pama-Nyungan and lowland Amazonian** direction. **Every fricative and sibilant vanished**: *s, sh, z, th* turned to palatal *tj* (*sun* > *tjun*, *star* > *tjarra*, *salt* > *tjarlta*, *thing* > *tjinga*), *f, v* merged into *p* or intervocalic *w* (*fire* > *payarra*, *farewell* > *parrawila*), *h* dropped or softened to *y* (*high* > *yay*, *how* > *yawu*), voiced and voiceless stops merged (*gold* > *kurlta*, *good* > *kuta*), *r/l* before coronals yielded **apical retroflexes *rt, rn, rl*** alongside rolled *rr* (*war* > *warra*, *market* > *marrkita*), and vowels collapsed to three pure qualities (*a, i, u*, long *aa, ii, uu*) plus **Amazonian nasalized vowels (*ã, ĩ, ũ*)** where stressed nasal codas dissolved (*stone* > *tjũna*, *men* > *mãna*, *come* > *kãma*), while internal nasal-stop clusters (*mp, nt, ntj, ngk*) stayed crisp (*paint* > *payntja*, *water* > *watjarra*). Nouns take ergative (*-ngu*) and locative (*-ngka*) suffixes; painted as **polychrome *rarrk* shields and concentric track-ring rock signs** on cliff faces and bark boards (`lore/tongues-of-krator.html`, `#painted`).

### 6.6 The Beast Riders (hyperjungle; Mav's Refuge, Girder, Pinnacle Rock, Talon — plus the loyalist Land-Crab tribe)

- Divided into tribes, they were subjugated by the Izani Empire for hundreds of years until the exiled Queen Mav defected, impressed them with her natural talent as a quetzal-whisperer, and united twelve of the tribes. The civil war was a stalemate that secured the Confederacy's independence, **save for a single tribe — the littoral Land-Crab tribe — that stayed loyal to Iziz in the civil war and resides in Imperial territory** along the southern hyperjungle/mangrove coast (the owner, 2026-11-19). Current kings and queens at Mav's Refuge must keep many tribal chiefs happy to exercise any real power.
- **Each tribe's villages and camps carry a distinct visual trademark** (silhouette, material, totem/trophy, enclosure, and banner palette) making every tribe's settlement and `KCAMP` ground visually unmistakable at a glance (the owner, 2026-11-19).
- Known tribes (12 Free Confederacy tribes + 1 Iziz-loyalist littoral tribe):
  - Quetzal (reigning; flyer)
  - Wingclaw (giant archaeopteryx; flyer)
  - Dragonfly (pond-breeding flyer)
  - Nightwing (giant bat; nocturnal/canyon flyer)
  - Spider (silk-house & dragline grove riders)
  - [Veloci-] Raptor (pack runners & coastal/border raiders)
  - Staghorn [Beetle] (rotting-log & heavy forest riders)
  - Threehorn [triceratops] (savannah herd chargers)
  - Hardshell [glyptodont] (armoured dome-herd grazers)
  - Tiger (great sabercat hunters)
  - Mammoth (heavy timber & capstan beasts)
  - **Longcrawler [millipede]** — **the Beast Riders' far-ranging overland caravan tribe**, running freight trains across the Confederacy and its border gates and gathering once a year for an **annual clan meeting** in the heartland (the owner, 2026-11-19)
  - **Land-Crab** *(Iziz-loyalist 13th tribe)* — amphibious littoral crab-riders who stayed loyal to the Emperor during Mav's rebellion and hold tidal mangrove crab-villages inside Imperial Iziz territory (`Marka de Fridon i Vaklu` / `Port Tobin` coast) as coastal scouts and marine auxiliaries (the owner, 2026-11-19)
- **Mav's Refuge & the Deep Jungle Province (~15,000 total):** a tree city on 300–480 m hypertrees on the NE lee shore of the Ring Sea (1.9 atm, 33 °C), anchoring a more populous (~15,000) deep-jungle heartland in which the **flyer tribes also build single-tree crown villages accessed by trunk elevators** — single-tree versions of Mav's Refuge (the owner, 2026-11-19).
  - Three **gateway trees** at Mav's Refuge are giant baobabs carved down to ~30 m, with spiral ramps and beast lifts: "un-assailable".
  - The central platform, **Mav's Crown**, carries the **Council Chamber**, with speakers' stones at the quarters.
  - Holds: Ghostwood Hold, Prism Hold, Highbough, Southbank Hold, Riders' Rest. Also the Rookery and the Silk Loft.
- **Girder**: an outlying village in a cyclopean Ancient ruin of four rusted 30-storey frame towers.
  - Only the top and bottom floors are lived in; the middle has gone to vines.
  - Roost decks on top; a palisade, farms and a round tajug-roofed assembly hall below.
- **Pinnacle Rock:** a Beast Rider town (the owner, 2026-10-18; planned build, `settlements/pinnacle-rock/PLAN.md`). A **red sandstone mesa** rises out of the jungle, topped by a group of **rock stacks and pinnacles** of the Garden of the Gods kind, fins and spires of the same red stone. The pinnacles carry **platforms built round them for the flyers' roosting**, the rookery decks of Girder's towers on living rock; the **body of the town is on the mesa** top among the stacks; **farms surround the mesa** on the jungle floor below. **The site** (moved 2026-11-10, the owner: "a spot not too far that's got a bit more forest"): **map 5.1 px 1007,686**, on the savage hyperjungle's north-east edge, a knoll about 110 m over its 14 km round at about -1,290 m, with the north-east rim's savanna beyond it; about **1,500 mm** of rain a year on the 5.1 cut (1,200-1,600 mm within 12 km: monsoon forest and savanna glades, not the deep hyperjungle). Its first site (2026-10-18), a knoll at 4.21 px 755,351 standing 500-600 m over the floor under a reading of 3,000 mm that 4.22 corrected to ~1,380 mm, is retired: the page and the open world both stand at 1007,686 (core/simulation/PROPOSAL-LONGSONG-PINNACLE.md section 5). It stands at the northern edge of the Beast Riders' country where the hyperjungle thins toward the Inner Wall (Mav's Refuge 250 km south, the Hexahedron 400 km west; the Painted Men's polygon begins 10 km north, and Korona beyond it). The forest at this margin is Girder's size (150-270 m): the mesa rises about 250 m from the knoll's foot and the stacks 40 to 90 m more, so the roosts stand clear of every crown. The **gorge** of the old note is a dry one under the mesa's northern rim, where the rookery platforms look out. **The tribes:** the **Wingclaw** (giant archaeopteryx) are the roost town's own tribe, with **Quetzal** and **Nightwing** Wings posted there; the **Staghorn, Threehorn, Raptor, Hardshell, Tiger and Longcrawler** tribes are all represented in the town and in the farms and ranches round the mesa, their beasts the stock of the ranches and the draught of the fields. It is the Riders' northern march, a roost town where the Wings keep watch on the Painted Men's raiding trails (proposed, with the above).
- **Raids on Shell Province**, the Izani veterans' enclave west of their country (§6.2), and on the road from Port Goto (the owner, 2026-10-26). **Nusidi**, the veterans' colony in their own country that the tribes took when they rose under Mav, is still contested: Iziz keeps trying to resettle it (the owner, 2026-10-27).
- Mounts: quetzalcoatlus, giant bats, giant archaeopteryx, giant dragonflies, giant spiders, velociraptors, staghorn beetles, triceratops, glyptodonts, sabercat tigers, mammoths, giant millipedes, and (among the Iziz loyalists) littoral land-crabs. Riders carry lances. **Spider-riders** ride giant spiders that climb trunks and leap on draglines; they live in silk houses and work silk looms.
- Architecture: Javanese joglo and limasan, Viking stave, Kashyyyk.
- Sign: the **claw** (three talon slashes), green. Skull poles; "simple but not primitive".
- Barracks are named by **Wing**. Nature shrines: First Bough, Rain Mother, Winged Ones, Deep Root, Green Silence.
- Ships: a double-hulled voyaging canoe with a flyer's perch; a rookery raft.
- **Language.** **Tł'aai** (“of the Claw”): Mongol and Apache sounds with a Star Wars edge (cl > tł', th > ł, ejectives, nasal vowels, vowel harmony, h > kh); verbs classify what they carry (*bii-* beast, *istik-* lance). Once one dialect per tribe; under Izani rule it took many Izani words and the Izani letters for trade (with four added marks), and gave Izani its ejectives, which the loans keep (*port'a*, *mek'a*); since Mav, the Free Confederacy's dialects are levelling into a Council speech on the Quetzal dialect, while the loyalist Land-Crab tribe speaks an archaic coastal dialect thick with Izani naval loans. `lore/tongues-of-krator.html` [the owner, Oct 2026; updated 2026-11-19]

### 6.7 The Screamers (north of the central crater; the Hexahedron)

- A tribe living in and under the ruined **Hexahedron** arcology (1,100 m, a double pyramid held 300 m up on shafts), supported by a ring of autarchic out-villages and war-camps plus a **coastal fishing and raider-barge village** that sends out crude barges to interdict passing ships on the northern Ring Sea (the owner, 2026-11-19).
- The Screamers are notable for two things: one, they seem to eschew ordinary speech and language, and communicate solely by screaming, yelling, and grunting at each other. This seems to be enough for them to get by, as they appear to have something like a functioning tribal village based out of a ruined arcology, the Hexahedron. This would make them more of a curiosity except for their habit of kidnapping outsiders and whisking them away to the Hexahedron, after which, they are never seen again… or if they are, they’re seen screaming and grunting along with everyone else at the next Screamer raid. Whether this is due to some kind of genetic or technochemical process, or even contagious mental illness, is not clear. None have ever returned and most caravans give the Hexahedron a wide berth, lest they fall into a Screamer punji trap, or wake up in the night by screaming raiders with nets and lassos.

The Screamers’ mental faculties are a bit warped, but they are not stupid. They don’t know much of the wider world but, but they do know they are surrounded on all sides by foreigners babbling nonsense at each other, and it’s doing them a favor to bring them back to the village so the elders can make them Talk Good.

- "The Ancients left no way in at ground level, so the tribe cut one."
- They keep the intact waist promenade cut back from the jungle.
- **The chief's palace** is a ruined skyscraper lashed to the promenade.
- **Captives:** warriors bring captives, "pale and unpainted", to a pen. Escorts later lead them into the Hexahedron, "where they go in and do not come out", or if they do, they
- Amazonian post-apocalyptic: lashed hardwood, palm thatch, salvaged sheet. Rust and plastic are "worn as treasure".
- **The sack of Port Visas**, about 120 years ago: a Screamer raid all but destroyed Dilihan's port, its lifeline to Iziz, and began Dilihan's long drift into independence; about 1,000 people live in the burnt-out ruin and keep its few working quays (§6.2; the owner, 2026-10-26).
- Sign: the **skull**; painted dots.
- Economy: millipede ranches, orchards.

- **Screamer wood** (*proposed*, `biomes/hyperjungle/PLAN-LANDS.md` section 3; built as the hyperjungle's station `north`, 2026-11-08; the owner to
  confirm): the Screamers' stomping grounds are a forest that looks and sounds like people. The howl bamboo come down from the Cut, their old culms bored
  through by beetles, howl in the dusk wind; *rumour has it* the Screamers' speech began as an answer to the groves. The watchers' pale bark is covered
  in eye-shaped scars (the Screamers carve them into masks), the hand-flower trees hold up red clawed hands (the Screamers call them "the elders"), the
  skull-pods' dry seed pods are strung on skull poles, and the bloodwood's sap is the red of their painted dots. The north is drying out: hypertrees
  stand dead as white **bone giants** hung with widow's hair.

### 6.8 The Eastern Nomads (eastern high desert; Shade)

- **Shade**: a sunken sandstone basin of about 1,000 people.
  - A 46 m fall drops into a turquoise plunge pool.
  - Petra-style carved facades, Mesa Verde cliff dwellings, adobe pueblos and black goat-hair tents.
  - One switchback is "the only way up".
- Factions: the Shade clans, the **Wardens of the Deep Aquifer** (priests), the canyon guard, visiting caravaneers and the **dune raiders**.
  - The raiders come as a convoy of camel riders every few days; they water and trade.
- Faith: the **Shrine of the Deep Aquifer**, carved behind the falls. Worship at dawn and dusk.
- The Khan (caravanserai), camel lines. Sign: **horns**.
- **Language and script.** **Dasrī**: English gone Arabic (emphatics, ḥ, q, the article *al-* from *all*, plurals by vowel change generalised from *man/men*: *qamal*, *qumūl*). A cousin of the abyssals' Tabist (§6.9), mutually intelligible like Spanish and Italian, with regular differences (p > b, v > f, g > j; th and dh kept). Heavily Yuni-influenced: Yuni loans for trade, oil and rank (*sarfū* from Yuni *servo*); outsiders' *Emir* for Yuni's ruler is the Dasrī form. Letters learned at Yuni, written as a joined caravan hand told apart by dots, short vowels unwritten. `lore/tongues-of-krator.html` [the owner, Oct 2026]
- **Two Dasri peoples: the Bowl and the Free** [the owner, 2026-12-14; `lore/PLAN-DASRI-SPLIT.md`].
  - **The Bowl Dasri** keep the Arab register: the Jabal Sheikhdom and the Train of Jabal, Mantis's Dasri, Solta, Kolli,
    Arfwai, Ṣalṭ al-Bān, and the Izani-Dasri oases on the Empire's highways (Esper, Riceford, Wagonhold, Mulberry) and
    Windrock. Tower towns, walled oases, salt works and copper mezcal stills; names on the father (*Dāfid ṣan Bīṭar
    ar-Rāydar*).
  - **The Free Dasri** of Nomad Country (Shade, Furrow, Cline, Starfall, Horsewell, Saltcross, the wadi camps and the
    summer valleys) lean Apache: camps of related households under a war leader followed by reputation, brush wickiups
    and shades beside the black tent, horse strings as well as camels, agave roasted in pits, and two kinds of riding kept
    apart, *the taking* (beasts and goods, killing no one if it can be helped) and *the paying back* (a blood raid after a
    death). A child has a given name; an adult earns a deed-name; a person is placed by the mother's group.
  - **Free Dasri speech** is a dialect of Dasrī, about as near the Bowl's as Scots is to English: the emphatics are
    ejectives (*ṣ* ts', *ṭ* t', *q* k'), *ḥ* is a plain h, long vowels are written double, a vowel before a final n is
    nasal, l before a consonant or at the end is ł, a final t is t', and the Bowl's vowel before a cluster is dropped
    (camel *qamal* > *k'amał*, crow *iqrā* > *k'raa*). The ejectives, nasals and ł came from centuries of meeting the Beast
    Riders (Tł'aai) at Shade and their lake.
  - Each thinks little of the other: the Free call the Bowl folk *Ts'aaft'í*, the soft ones, who pay for water and sleep
    behind walls; the Bowl calls the north *al-Wayldī*, the wild, and the Train pays some bands grass-silver to leave its
    caravans alone. The map's Nomad Country names were written by the Train's factors and stay in Bowl form.
  - The first Free band in the game is BF-12, **the Dust-Devils** (`kits/dust-devils`), raiding the Empire's highway
    oases between Verge and Eidolon.

### 6.9 The abyssal people and the Geomancers (eastern Abyss; Locus; Yuni)

- **Abyssal people**: "who live on the salt marshes and river deltas at the edge of the eastern abyss, beside the Geomancers' oil works and the ruins of the Ancients".
  - Scavengers and recyclers, proud of it.
  - Houses on piles; shade first (sails, umbrellas); bright paint and pastel lime-wash.
  - Repurposed tanks and containers.
  - Swoop-and-horn thatch with gilded tips is reserved for the sacred and noble. Tin-mirror cladding marks wealth and sanctity.
  - Nothing electric.
  - Faith: the **Temple of the Altar**, "the altar of the abyss": a stepped salt-white altar with a fire bowl and a ring of glowing blue crystals.
  - Ruler: the Headman.
  - Catalog culture `eastabyss` (Maghrebi/Arab): sign a **star**, mashrabiya.
- **The Geomancers**: a guild that drills for oil (refinery "still-house", pumpjacks, a generator on a salvaged Ancient engine).
  - Their oil town **Locus** (~2,650 people) sits on a delta at the red salt lake, farming salt-rice.
  - Their Chapterhouse holds a rock relief-map table, drill cores and a brass gnomon.
  - In Yuni they hold the Cloisters. Culturally "mostly Yuni".
  - Lizard riders patrol in sixes.
- **Language and script.** The abyssal people speak **Tabist** (they are the *Ibisen*, one *abis*): the same English as Dasrī (§6.8) gone Berber (nouns in *a-*, feminines in *t-…-t*, plurals in *i-…-en* from *oxen*; p > f, v > b, g kept). Mutually intelligible with Dasrī like Spanish and Italian, and as full of Yuni words. Yuni's letters reduced to painted strokes, rings and dots, like Tifinagh. `lore/tongues-of-krator.html` [the owner, Oct 2026]

- **The Ifrilen, the Red Frills** (bandit faction `BF-14`; the owner, 2026-12-14; `kits/eastern-abyssal/PLAN-IFRILEN.md`). The floor's old
  lizard drovers, who carried its trade on the common riding lizard until the Geomancers licensed ox teams and their own great lizards
  on the Mungo to Lower Verge road, turned robbers. *Ifrilen* is Tabist for "the Frills" (*afril*, *i-…-en*): they lacquer their
  mounts' frills crimson with stolen abyss-lac, and a raised red frill means stand and deliver. They ride by night, lie up by day in
  wet shade and escape across the salt lakes, where camels, horses and ox teams cannot follow. Their boss is **the Ostler**, the
  stablemaster of Mungo's caravanserai court, who hears every caravan's cargo and never sets foot in their HQ, the **Clutch** by
  Tafidda's lake; **Sixth**, the one rider of a Geomancer six who came back from the hot sump, holds it in his name. They breed
  their own mounts from stolen clutches, and they rob Sfenops' protection gifts to the Free Dasri at Furrow. Their toll token is
  a red scale: a shed lizard scale lacquered crimson.

### 6.10 Reed Lake: the lake people

- Live on reed islands in the lakes of the Eastern Abyss; cousins of the Abyssal culture
- Floating islands of piled reed in the shallows: "the lake's answer to the Highland tribes' cliff settlements".
- **A completely different culture** from the Highland tribes. No totems and no formline; Andean textile geometry instead (the chakana, step-frets). Puma prows on the boats.
- Mudhif halls, a spirit circle, watchtowers "against raiders". Water buffalo. Fire always sits on lake mud.
- Sign: the **fish**.

### 6.11 Yuni (far SE, Outer Wall)

- Yuni: a former Ancient installation under a 400 m Devil's-Tower-like butte, in a Mediterranean side valley of the Outer Wall. ~10,000 people.
- De facto run by the Geomancers; their greatest stronghold (the Vault)
- Large History Monk presence (see 6.15)
- **Ruled by an Emir**: "in practice an oligarchy; the prominent families choose a new one". The families compete in height with tower-houses.
- "The Ancients were here first": their buildings stand as superblocks inside the wall, and Yuni's radial grid is laid around them.
  - The **Reliquary** (an Ancient lab).
  - The **Starfish** (a starport ruin on the summit).
  - The Grand Vault, with six sealed doors in its antechamber: "the first room of a whole complex".
- Look: Gaudí + Burmecia + Sahelian for the rich; Musgum, Mandara and Tiebele mud architecture for the poor; neo-African civic buildings.
- Gates: Shepherds', Caravan, North, River, Potters'. The slum is **the Thatch**. Desert nomads come to the caravanserai.
- Sign: the **hyperboloid**, yellow. No ships.
- **A fluid society** (the owner, 2026-11-03): as in the Iron Republic, a Yuni worker may rise two stations in a single
  generation (core/simulation/PLAN-MONEY.md).
- Controls Locus, Verge lower city, and Ranger HQ on Lake Vapora at the eastern end of the Stalker Gate (`sz85a8i5js`).
- **Stalker bounties, gate guns, and elite Rangers** [the owner, 2026-11-25]: the Rangers' standing bounty on Stalkers is implemented as a high exchange price for salvaged **Stalker pneumatic guns** (`st_harpooner`) and **Ancient-alloy blades** (`st_blade`). The Ancient-alloy blades are used by an elite Ranger unit, and the pneumatic guns are mounted as **gate guns** at important places throughout the Yuni lands (Yuni's gates and Grand Vault, Locus, Verge, and Ranger HQ).
- **Language and letters.** Yuni is *UNIV.* off the gate: the town grew in an Ancient agricultural and mechanical college, whose people sounded Australian. A thousand years carried those habits on until a modern English speaker cannot follow it: words clipped with *-o* and *-i* (*Labbo*, *Deppo*, *Bildo*), sliding vowels (*dai*, *hoi*, *nau*), phrases run together (*Gdai, mai. Awyagoi?*). The ruler is the *Emmo* (from Emeritus); outsiders say *Emir*, the desert caravaneers' form (§6.8). The walls keep the old spelling. Latin letters in stencil gate capitals; the ampersand counts as a 27th letter. `lore/tongues-of-krator.html` [the owner, Oct 2026]

### 6.12 Voth (SW Bay of Ring Sea)

- If Iziz is Rome, the Vothic kingdom is less Carthage and more the Ottomans. The Chichani tribes of the SW basin had long been on again, off again client states of the Empire of Iziz. As the Empire fell into civil war, the Chichani were on the warpath as well. On the eve of the death of the heirless old Chichani chief (or so the legends say), a lone adventurer arrived to the kingsmoot in the city of Shim. He bore a golden staff and demonstrated he could strike a dozen men down at once with a blast of light from its tip., and claimed he had travelled for many months in the uncharted peaks of Giant Country and climbed a holy mountain to obtain it. This was clear evidence of his divine favor and the priests declared him Tzintzun, or "Son of the Sun". With this power, and the army's newfound fanaticism, Tzintzun went on to lead the Chichani personally in victory against their neighbors and rivals, the Ruin-dwellers of Nazar, who were enslaved. In the meantime, the western settlements of the Empire had declared independence after the civil war raged on. The Chichani moved against the arcology of Wing, to their north, and destroyed and enslaved the settlement when they refused to submit. After this, the nearby cities of Hook, Torus, and Drum felt they had no choice but to surrender. The capital of this new kingdom, Voth (meaning 'Victory') was established about 200 years before present at the most auspicious site the priests could augur, a brackish but bountiful bay on the edge of the Ring Sea. Here he reigned, and still reigns; He does not seem to age. He has led his people to countless victories over the peoples to the North and extended the empire, founding the port city of Almua and, about thirty years ago, taking Zey'danin, the gateway to the Throne, to foster control over the rich Spice Isles of the Ring Sea (Zey'danin was founded by the Zeijani and was never Voth's to found: the owner, 2026-10-18, the entry below). Most of their neighbors call this the Vothic Kingdom, though to themselves it is called Tzintzuntzan, or "Realm of the Sun of the Sun".
- Before Tzintzun's arrival, the Chichani believed the Sun needed a human sacrifice on the winter solstice every year to give it new life. Under Tzintzun, this practice has expanded dramatically, both as a means of social control and because Tzintzun declared the Sun's favor was key to their prosperity. Some Monks of History note the existence of records of ancient devices that could transfer life force from one individual to another, and have drawn a connection; one particular proponent of this got himself executed, and the Order itself banned from the Kingdom, by saying this too loudly in front of a priest. Suspected Monks or their agents are still hunted down to this day by the secret police
- Krator grew out of the Voth project hence many legacy files may point to it.
- Aesthetically and architecturally inspired by Morrowind Dunmer and the Aztecs
- Capital is A Venice/Vivec - like city of **cantons**: platforms over water joined by causeways (Palace, Temple, Arsenal, Guild, Foreign, Granary, Market, Arena, Ancestry, Port, Fortress).
- Other major Chichani-majority cities are Shim (old capital), Almua (major port), Temora (spice port), Zey’danin (gateway to the Volcano)
- **The cities of the Kingdom** (the owner, 2026-10-17; each has a build plan):
  - **Shim**, the old capital of the Chichani, in the SW lowlands 265 km south-west of Voth (scale model px 382,788), along the shore of a lake on the **Shim river** (*Shim Rivrh*, the greatest river of the south-west), with chinampas along the shoreline and vast slave plantations round it (Nazarites, Wingmen and Agropolitans work them). The plantations grow the **Blïtrit**, the blood-reed, whose stems give the Kingdom its deep purple: every purple robe and banner in Voth was dyed from Shim's wet fields, which is why the old capital is still rich; sugar cane is the second crop (the owner, 2026-10-18). **The Old Temple** is the Sun cult's first seat: the winter-solstice sacrifice began here, and though the great sacrifice is Voth's now, the high priest comes to Shim each winter to light the old fire first, and the kingsmoot still meets on its square when a chief is to be judged. Built round an **Ancient temple and ceremonial square** of the Ancient Iziz kind and a small Ancient town, but nine buildings in ten are Vothic: Shim is where the Chichani style grew up, so it is Voth's architecture older and more weathered, soot and lichen on the purple, crests broken, timber grey. The kingsmoot that made Tzintzun *Tzintzun* met here; the old chiefs' clan compounds still stand round the square, and the Temple's first high priests are buried in the lake. `settlements/shim/PLAN.md`
  - **Almua**, the major port, 275 km north of Voth (px 446,553) at the mouth of the **Dip Rivrh** (the Deep river) by a natural harbour on the Ring Sea, 14 km from open water, with the West Ring isles 18 km offshore and the Hykkousoi League's border 48 km north. A **planned city**, founded shortly after Voth to secure the northern frontier and take in the Chichani clans still migrating into the central crater: no Ancient ruins, the Voth kit throughout, four **cantons laid parallel to the coast**, port and industry above all (the harbour, the arsenal, the warehouses and works, the garrison), and a garrison town behind them. The cantons are islanded by canals cut from the river, as Voth's are by the bay, each walled on its canal edges and joined to the next by a bridge with a gate on the shore road, so the waterfront can be held canton by canton. Behind them the clan town was laid out in blocks before the clans came, and a third of the blocks still stand empty, paved and walled but unbuilt, the newest clans camped in them (the owner, 2026-10-18). The name is older than the Chichani: *Almua* was the Islander fishing village at the river's mouth, and the tongues page leaves it unexplained rather than force an etymology. Temora, the spice port, is 88 km east. `settlements/almua/PLAN.md`
  - **Drum**, a city built round the ruined **Drum** arcology (the memorial group's round tower of radial fins, 836 m, three sky gates through it; `kits/ancients`), 220 km north-west of Voth (px 401,602) on the **Drum river**, 47 km from the Scyvoi's country. Its people are the **Vinvolk**, the fin-folk, after the Drum's fins (their own name, in a Chichani-cousin dialect; the Izani Empire called them the *Drumani*, Voth calls them the *Drïm*; the owner, 2026-10-18, by the Vothic rules), one of the arcology chiefdoms (§6.12 above). It submitted to Voth after the destruction of Wing put the fear of Tzintzun into its chiefdom. The Drum is broken off at about 550 m, so six of its nine tiers stand: the Vinvolk live in the lowest three (the lowest sky gate is the city's great gate and market), the fourth to sixth are stripped and keep the watch posts and the signal fires, and the fallen top is the city's quarry. The chief's line survives as Voth's client: the **Drïm chief** sits in the chiefdom's hall in the Court, the levy and the tribute pass through him, and the Vothic governor's palace and the Ordinator citadel in the district watch him. A small, semi-repaired Ancient town stands round the Drum's foot and post-apoc building fills out from it; the Chichani left a governor's palace, a fortress and an Ordinator citadel, with the wealthy buildings in a district of their own beside them. Heavily fortified: the Scyvoi raid it often, and the wall shows it: the chiefdom's old scrap rampart (tyre walls, Ancient panels, earth) still stands on the north and east, and Voth faced the west, toward the Scyvoi, and every gate in stone with purple-trimmed gate towers. `settlements/drum/PLAN.md`
  - **Torus**, a city built round the ruined **Forest Ring** arcology (the barrel arcology, 1,440 m across, three circular toruses of forest; `kits/ancients`), 70 km east-north-east of Voth (px 502,677) on the **Torus river**, the capital's near neighbour, 47 km from the Ring Sea. Its people are the **Rinkvolk**, the ring-folk (Izani *Torani*, Vothic *Tors*). Submitted at the same time as Drum, and built the same way: the Ancient town at the ring's foot, post-apoc beyond it, a Chichani district of palace, fortress, citadel and wealthy houses. The Kingdom's major agricultural centre: fields, orchards and chinampas on the river for a day's walk round the ring, and the ring itself farmed: the lowest forest torus is crop terraces, the middle one orchards, and the highest is left the Ancients' wild forest, with the Rinkvolk's shrine in it. The **Tors chief** is Voth's client as the Drïm chief is, and richer: the grain tithe is the Kingdom's. `settlements/torus/PLAN.md`
- Main ethnicity is Chichani, but substantial plurality of conquered peoples including
  - Arcology chiefdoms (Torus, Drum;)
  - Ruin tribes (Agropolitans [ed: name subject to change], Nazarites)
  - Nomads (some Scyvoi tribes)
  - Slaves: Nazarites and Wingmen (of the destroyed arcology)
- **Ancestry canton**: a pyramid necropolis of family tombs and hanging gardens.
- Palace: "flying buttresses between tiers, skylights and atria, a lot of gold, a teeny bit of porphyry and black trim".
- Giant beetles are livestock. **Elephant bugs** carry passengers. **Cliff racers** fly over land.
- Arena: gladiators from noon to sundown.
- **Zey'danin, the gateway to the Throne** (the owner, 2026-10-18; planned build, `settlements/zeydanin/PLAN.md`; the name is Zeijani, *Ze-Ṭānin*, the town within, §6.17). On the scale model at px 523,530 on the Throne's south-western coast, where the volcano's flank meets the Ring Sea: Temora, the spice port, 80 km south-west; Hook 135 km south-east across the strait, Izani again; Almua 161 km west; Dhelv, the Zeijani capital, 191 km north-east up the mountain. Another melting-pot city, which **tells its history through its architecture**: every ruler left a layer, and each layer renovated the one before it in its own style, so the city is read in order of arrival and dominance.
  1. **The Zeijani** founded it, and the **old quarter** is still theirs: Zeijani buildings carved into a **small rock stack** on the shore (`kits/zeijani`, the carved style in tuff), rounded rooms and galleries in the stone, the hidden people's one town in the open.
  2. **The Western Islanders.** Most of the city is Western Islander (`kits/islanders`, the West set: long houses on piles under horned saddle roofs), because Zey'danin was the **capital of a Throne-based Islander kingdom** before the Izani came: the kingdom's hall of stacked horned roofs, its dockyards, its carved posts on every street.
  3. **The Izani Empire** took the kingdom and planted an **Iziz governor's palace** (the vassal cities' programme, `settlements/iziz/VASSAL-KITS.md` §3) with a few buildings in the Iziz Vernacular round it: the Izani quarter on the rise behind the harbour.
  4. **The Islander kingdom again.** After the civil war an Islander kingdom was proclaimed again **with Hykkousoi support from Ys**, so there is a **small Hykkousoi quarter**: grown nacre and bronze, with **barnacle pods built over the Zeijani rock stack**, expanding its living space the Hykkousoi way (`settlements/ys`, the grown-on builders on a host).
  5. **Voth**, about thirty years ago, invaded and began leaving its mark: it **took over the former governor's palace and renovated it in the Vothic style** (purple and gold over orange ashlar, flying buttresses between the tiers, a diamond on the gate), **built many barracks and military buildings** (an Ordinator citadel, the harbour fort, the garrison's blocks), and **greatly expanded the harbour** (quays, pens for the chitin biremes, the spice warehouses). Voth brought **Chichani settlers**, has **proselytized the Sun** among the Zeijani and the Andarū (the ash nomads, §6.17) with middling success (a Temple of the Sun on the shore, half-attended; the old shrines still visited), and laid out **Ranj plantations** round the city (the spice tree, `biomes/throne`), which have **struggled**: the tree's fungus will not take on the plantations' ground, and some planters have **switched to coffee or sugar**.
  Voth's thirty years are its newest claim on an old city; the Zeijani and the Islanders remember every ruler before it. **The Islander king went into exile in Ys** (the owner, 2026-10-18), so his claim lives under the League's roof across the strait, and the Hykkousoi quarter is tolerated under watch for it. **The kingdom is named for the city in the Islanders' own dialect** (the owner, 2026-10-18): western Sikau keeps *h* and *k*, turns every *s* to *h* and loses the voiced stops and the Zeijani emphatics, so *Ze-Ṭānin* is **Hetānini** there, and the kingdom is the **Kingdom of Hetānini** (*Setānini* in the eastern dialect; the form is derived by the tongues page's rules and is the owner's to correct). **Both Temora and Zey'danin are spice ports**; Temora is a purely Vothic settlement, while Zey'danin has a much larger and more diverse economy, the Throne's trade in every direction (the owner, 2026-10-18). With Hook lost (below) the strait between them is no longer Voth's own water.
- **Hook is lost** (the owner, Oct 2026). Vinzenda IX's reformed Izani army retook the port a few months before game start: Voth's first major defeat after over a century and a half of rule there (§6.2, Hook). The Vothic fleet that held the Ring Sea from Hook's pens is at sea or back at Almua; what Tzintzun does about it is open (§12).
- **Ordinators**: temple guards in green-and-gold armour, about 180 of them. A branch of them forms the secret police. Also purple-robed priests; a crimson-and-gold high priest; grey-robed penitents in threes; monks; pilgrims on shrine circuits.
- Sign: the **diamond**, ash-white on deep purple. Ships: the Ordinator flagship, chitin biremes, cargo hulks.
- An embassy (a clan compound) stands in Iziz and Roketstad.
- **Language and script.** Vothic descends, very distantly, from English; its sounds sit between Purépecha and Morrowind's Dunmer: aspirated stops and affricates (p/ph, t/th, k/kh, tz/tzh, ch/chh), a high central vowel ï, tap r and retroflex rh, a breathed hl, and v, z, dh. Regular changes from English: s- > tz (sun > *tzun*, son > *tzin*: Tzintzun, "Son of the Sun"), st- > tzh, sp- > ph, sk- > kh, sl- > hl, tr- > ch, str- > chh, sh > s, ch/j > sh, f/w > v, final r > rh, final b/d/g devoice, unstressed syllables fall (victory > *Voth*). *-tzan* "realm, place of" is a Chichani survival. The script has 33 letters, Georgian bowls crossed with Daedric blades, in English alphabetical order, each named for a worn-down English word (*Ash*, *Bon* "bone", *Tzun* "sun", *Hlev* "slave"); its letter skeletons come from the Izani capitals, while its hooked blades, raised breath-thorn (*thon*, from Shumari *ḫa-ṭōnu*), cross-bar, syllable-cut hook, and diamond full stop were taken from the older **Shumari alphabet** when the Chichani conquered **Driyan** (formerly Shumari *Doriyan*) and the south-west basin lakeshore cities from the Shumari (§6.23). Chart, letter names and a transliterator: `lore/tongues-of-krator.html`. [the owner, Oct–Nov 2026]

### 6.13 The Sultanate of Xanadu (East Rift Highlands)

- "The remote southern Sultanate": a rich hilly valley "like Shangri-La". **Gold is on everything wealthy, religious or civic; the valley's mines pay for it.**
- Look: Tibetan massing with Indian, Turkish and Persian detail; Andean "cholet" paint. **No minarets, great prayer wheels instead.**
- Rulers: the Sultan's Palace, the **Pleasure Dome**, the **Grand Vizier**.
- **Money: the qud** (the owner, 2026-11-16: "Sultanate currency is the qud"), the coin the economy's Mint strikes from the
  Treasury's gold; traders take the Izani Talent too (§6.2). Settled (the owner, 2026-11-16, agreeing Theodiga's money's proposal): a struck gold coin of 4 g (the owner, 2026-12-07; first proposed at about a gram), 250 from a kilo of gold, twenty to the Talent (0.05 Talents, the Kautoan shell's
  worth, so a day's wage reads alike across the nations); a working day's wage about 54 quds (6 an hour, as the isles').
  The sim keeps it in `settlements/theodiga/src/49m-th-money.js` (`TH_MONEY.TUNE`).
- Guilds: Farmers, Miners, Goldsmiths ("the richest house in the valley"), Alchemists, Masons, Spicers.
- Faith: temples, monasteries and a pilgrims' circuit of prayer wheels.
- **Erewhon, Pearl of Xanadu** [Ed: city is half built rn as hill placement is broken and haven’t been able to spare a session for it].
  - 35,000 people on a mountain lake (the owner, 2026-12-29; a simulation may give fewer of them bodies).
  - The palace sits on a plateau above a cliff; the prison is in a cliff.
  - The **Pleasure Dome of the Bay** is the Sultans' own extravagance, built for their feasts. It is not Ancient: no Ancient dome stood there. [the owner, Oct 2026]
  - **The Caves of Ice** are an Ancient construction, not a natural cave. Something deep inside keeps them unnaturally cold. The sacred river Alph. [the owner, Oct 2026]
- **A domesticated glyptodont**: the Xanadui's slow, armoured pack and draught beast, domed shell and thick legs, carrying the
  caravans' bales and water-jars; got from the **Kimr** (the Labyrinth's people, `biomes/labyrinth/PLAN.md`) in the distant past and bred tame since, a cousin of the
  wild glyptodonts the Beast Riders' **Hardshell** tribe rides. Its name is still to be set. [the owner, 2026-11-17: "given the
  painting, we can also canonically give the Xanadui a domesticated glyptodont, perhaps acquired from the Kimr in the distant past";
  the painting is the envoys' tapestry of the shell-backed caravan in Erewhon's citadel, `patterns/easter/shell-caravan`]
- **Lower Lake glyptodont-herding village — Shel-Hīru (*Tawn Shel-Hirw*, proposed name; `ll.shel-hirw`, px 938,1593 on the NW shore meadow `937,1594`–`938,1593`, ~700 people)** [the owner, 2026-12-30; `settlements/kirstabal/shel-hirw/PLAN.md`]:
  a peculiar village descended from **Kimr** warriors who marched east during the **Great Lizardman Invasion** (§6.20) to prove their heroism and brought tame glyptodonts with them. Too far from the Hall of Heroes to return, their descendants settled on the flat northwest shore of Lake Qiblai near The Landing's portage road, breeding and staging the Sultanate's `pack-glyptodont` strings. At the core of the settlement stands a **rounded whitewashed pueblo with a circular inner courtyard, furnished in Xanadu style** (stepped kaolin-washed adobe terraces, timber ladders, horn-capped vigas, and a central glyptodont-shell kiva pavilion dressed with Xanadui carpets, divans, carved low tables, prayer wheels, and brass lamps).
- **Lower Lake royal horse & herds town — Shāh-Isṭabal (*Iṣṭabl al-Sulṭān* / Free Dasri *Hurspāḍ*, proposed name; `ll.shahi-istabal`, px 944,1608 on the SW shore, ~2,000 people)** [the owner, 2026-12-30; `settlements/kirstabal/shahi-istabal/PLAN.md`]:
  a town built in a **mixed Xanadu / Dasri style** (blending Bowl Dasri basalt-and-gypsum tower-houses for royal master-ostlers with Free Dasri mudbrick compounds, *saqiya* wells, and broad horse paddocks beside Xanadui gilded stables, *baradari* pavilions, and barge quays). It holds the **Royal Horse and other Crown herds** on the lush rain-fed southwest meadow between Krimsan-Grōbh and Gihon; for generations the Sultan has enticed the finest Bowl and Free Dasri horse breeders and handlers (§6.8) down to the exotic warm south with *qud* stipends and watered lakefront pastures.
- **Lower Lake lacquer center — Krimsan-Grōbh (*Crimson Grove*, formerly the timber landing *Timbar*; `ll.timbar`, px 938,1606 on the SW shore, ~2,200 people)** [the owner, 2026-12-30; `settlements/kirstabal/krimsan-grobh/PLAN.md`]:
  redesigned from a modest logging shore into the Scarp's great **lacquerware center**, where fine cedar timber cores and tapped *vale-lacquer* sap are damp-cured in lakeside workshops alongside Erehwon's capital quarter. Famous across the Sultanate for its **elaborate gilded Temple of the Decree** and its **public Lacquer-Panel Park** — formal water-garden promenades lined with rain-eaved ceremonial galleries displaying exquisite oxblood-crimson, midnight-azure, and gold-inlaid lacquer panels reflecting Lake Qiblai.
- **Origins:** The Xanadui descend from the survivors of two arcologies: **Theodiga**, the Ancient dam arcology at the valley mouth that harnessed the cascade (§4), and **Strongbow**, the cliff arcology on the scarp between Xanadu and the Oidong Valley. After the Cataclysm they fanned out into the countryside and left the arcologies more or less abandoned; Strongbow's founded the Kingdom of Gihon, Theodiga's the Kingdom of Erewhon. When the Lizardmen broke Gihon, about 800 years ago, its people took refuge in Strongbow. In the generations since, certain levels have been re-occupied and a subset of people truly live and work in them again, but most of the structure is in ruins. [the owner, 2026-12-30] *Xanadu*, *Alph* and the *Caves of Ice* are Ancient names, taken from Coleridge's *Kubla Khan*. [the owner, Oct 2026]
- **History: the two kingdoms, the invasion and the Sultanate** [the owner, 2026-12-27; what is not the owner's is marked *proposed*].
  - **The two kingdoms.** After the Cataclysm the peoples of **Strongbow** and **Theodiga** dispersed to the countryside and
    founded the kingdoms of **Gihon** (Strongbow's) and **Erewhon** (Theodiga's), which feuded now and then but mostly lived in peace.
  - **The Lizardman invasion, about 800 years before the present**, was the greatest crisis the peoples of the Rift ever
    faced. It essentially broke the Kingdom of Gihon, killed its kings, and drove its survivors to take refuge in Strongbow. It took the combined forces of the kingdom of
    Erewhon, of the eight Orders that would become the Prismarchy, **and of the Black Ninth**, to turn it back (§6.20).
  - **The first Sultan.** In its wake the king of Erewhon, **Samyu I of House Kolariji**, was proclaimed Sultan of all Xanadu.
  - **Oidong.** The History Monks had mobilised great resources and manpower from the northern lands to save the kingdom, and
    were rewarded with **the title to the Oidong Valley in perpetuity**, to steward its resources on the Sultan's behalf. It
    suited them well: they already had an outpost there, monitoring extraplanar anomalies (§6.15).
  - **Qiblai and the Prismarchy** were established after the invasion, to safeguard the eastern frontier.
  - **The Black Ninth** (*Balāk Nāinth*), the ninth Order, had a theological falling out with the other eight, who proclaimed
    it heretical and anathema. It has been an intermittent thorn in the Sultanate's side ever since: at times persecuted to
    non-existence, but always re-forming, above all when discontent rises. It has assassinated several Sultans, most
    infamously **Andhoni III, poisoned at his son's wedding party in the Pleasure Dome**. Its latest re-forming is the band in
    the Dry Hollow (BF-11; `kits/xanadu/PLAN-BANDITS.md`, `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`).
  - **Other notable Sultans.** **Samyu V**, whose skill at the dulcimer was said to be second only to the Damsel's own;
    **Davit II**, the philosopher-Sultan; **Nathan IV**, who destroyed a Lizardman fortress near Kold-Lod and opened the gold
    mines there to more permanent exploitation; **Danyu, "the Gardener"**, who planted orchards throughout Xanadu, a favoured
    patron of the Green Order. (Before them, already on record: **Rishtowar VII**, who died on the Rift floor about 400 years
    ago, §6.20.)
  - *Proposed* (the citadel's build, `godot/citadel/PLAN.md`, "The house of Kolariji"), to join this to what was on record:
    - **The citadel as it stands is 194 years old, and Nathan IV built it with Kold-Lod's first gold.** He is the
      great-great-great-grandson of Rishtowar VII who won the eastern Rift floor back about 200 years ago (§6.20). The house
      counts its reigns from its own foundation: the present one is its seventeenth, and long before it there were others.
    - Of the seventeen, Nathan IV is the first, Danyu the sixth, Samyu V the seventh, Andhoni III the ninth (he died 88 years
      ago) and Davit II the twelfth. The rest have no names on record.
    - **The Dome is black and white because it is in mourning.** It was painted in every colour until the wedding, and nobody
      has ever given the order to stop.
    - **The chair of Gihon** stands empty in the Hall of the Decree. Before every audience the usher asks three times whether
      anybody has come for it.
    - *Samyu Kolariji* reads as *Samuel Coleridge*, worn down like the rest of the Song. The Monks, who keep the poem with its
      author's name, can hear it, and say nothing.
- **The faith: the Decree (*Ḍikrī*) and the Broken Wheel** [the owner, 2026-11-11; the detail is *proposed*:
  `kits/qiblai/PLAN.md` section 2a].
  - **Scripture.** It is *Kubla Khan*, kept by **sound alone** since the Latin letters were lost. The temple grammarians'
    sound-grid syllabary writes how the Song (*Gīt*) sounds, not what it means.
  - **Belief.** The Khan (*Qublā*) decreed the dome and the Ancients built it. They did not heed the "ancestral voices
    prophesying war", and it fell.
  - **The Broken Wheel.** The **dome in air is the Station**, the Ancients' broken wheel in the sky. The eight-spoked
    wheel is its picture, whole.
  - **The prayer wheels.** Every turn sings the Song once and turns where the broken Wheel cannot. Sung whole, the Song
    will mend the Wheel.
  - **Prophet and sacraments.** The prophet is the Damsel (*the Ḍāmsal*) with her dulcimer. The sacraments are honey and
    milk.
  - **Pilgrimage.** The kora is walked three times with eyes lowered. The **Ālph** is the sacred river; the geysers, the
    Caves of Ice and **the Singing Gjár** in the High Rift are holy places.
  - **Qiblai** (Kubla's city) is its holy city, under the **Prismarchy**, the council of the eight abbots of its great
    monasteries. Each abbot is a **Prismarch**, and each monastery has its own colour (crimson, saffron, gold, green,
    turquoise, blue, violet, white). The great temple flies a banner of each colour turned toward its monastery, so it is
    also called the **Rainbow Temple** [the owner, 2026-11-11]. The saffron monastery is the **History Monks'**, the Order
    of Longsong's, flying the Order's banner, and the Order takes an eighth of the council's income [the owner, 2026-11-16].
    The green monastery is the **Order of Viridian Thought**, the tea Order: its house in Qiblai is its seat on the council,
    its head monastery a tea estate on the scarp's mist slopes (scale model px 962,1562; 813 m, ~400 people, ~40 t of tea a
    year in the spring flush, sent to Qiblai by road, about five days) [the owner, 2026-11-16]. The blue monastery is the
    **Order of the Azure Dream**, whose head monastery is **Grēṭ-Āil**, the long isle in the middle of Erewhon's lake
    (px 845,1504, 900 people with its fishing villages) [the owner, 2026-11-16]. Each Order keeps its spoke in Qiblai as its
    town house on the council. The crimson monastery is the **Order of the Flashing Eye**; Sekriḍ, a village on Kirstabal's
    lake, is its own (`settlements/kirstabal/PLAN.md`). **Its monks are the Sultanate's scouts on the Rift**: from their head
    house on the east volcano of Erewhon's lake, which faces the Rift, they watch the Lizardmen's movements on the Rift floor
    [the owner, 2026-11-23] (§6.20; `settlements/flashing-eye`). The white monastery is the **Order of the White Lily**, known for its
    knowledge of medicine and healing; unlike the other great Orders, its complex in the city is its head house, and doubles
    as the city's hospital [the owner, 2026-11-16]. It also runs **the latex house at Kirstabal**, where the Scarp's poppy
    latex is dried to opium; it keeps a share and the seat pays it a small fee [the owner, 2026-11-16: "The White Monastery
    runs the latex house", "takes a share and a small fee"]. The violet monastery is the **Order of the Violet Storm**, a
    martial order of sword and bow; its central monastery is **the House of the Tempest** on the West Arm in the Gold March,
    about 600 strong, and its house in Qiblai is the Tempest's daughter [the owner, 2026-11-16; `settlements/strongwall/PLAN.md`].
    The Decree forbids its clergy war-making, and the Violet Storm keeps that law by keeping the Vale: it makes no war, and
    its riders go out only to chase a raid [the owner, 2026-11-16: "they ride out to chase a raid";
    `settlements/strongwall/tempest/BLUEPRINT.md`].
    The gold monastery is **the Yellow Monastery, the Order of the Beacon**, whose head house is the refurbished Ancient
    beacon fort over the Rift [the owner, 2026-11-16; `settlements/beacon/PLAN.md`]. The turquoise (teal) monastery is the
    **Iridescent Order**: it keeps a house in Lāiṭwāl, the Light Wall, and its head monastery stands at the outlet of Lāiṭwāl's
    lake in Opal Valley, on the shelf below the sill where the lake spills over the lower riser (scale model px 1016,1655) [the
    owner, 2026-11-16 and 17; `settlements/iridescent/PLAN.md`]; it keeps a second great house at Ōpal-Phōrḍ, the opal road's ford at the valley's mouth, at the
    cataract's foot [the owner, 2026-11-23; `settlements/opal-ford/PLAN.md`].
    The city is fed by the Orders' **temple estates**: about 128 villages and 30,000 people out to 30 km, each Order
    holding the sector round its monastery's spoke, rice farms near the city, buffalo dairies and hives toward the
    forest (milk and honey are the sacraments) [the owner, 2026-11-16: "Grow the estates"; `settlements/qiblai/WORLD.md`].
  - **Grēṭ-Āil, the Azure Dream's head monastery**, on the long isle's south shore facing Erehwon across the lake, in a
    cove at scale-model px 846,1508.7 [the owner, 2026-11-16; `settlements/azure-dream/PLAN.md`].
    - **The fishermonks** fish the lake from dugouts, by night with lamps, without qualm.
    - **The Hall of Dreaming** holds 256 cots in eight turnings. Anyone who has fasted and bathed may sleep there, the
      women on one side and the men on the other.
    - **The rite.** The sleepers drink honey, milk and blue lotus. The Hall's prayer wheels stop at night: the Order's
      heresy, argued on the council.
    - **The Order of the White Lily** sends the sick who are not mending to sleep there seven nights.
    - **The Station's passes** open the Hall's shutters.
    - **The isle's people**: 900 in all, 300 in the monastery and 600 in three fishing villages (West End, North Shore,
      East End).
    - *Proposed* (the plan's): the Order holds that the Song was dreamed, broke off, and comes back in dreams.
  - **Theodiga.** *Proposed:* Theodiga, one of the two arcologies the Xanadui come from, is the dome on earth. It is redesigned with
    domes, the Song's dome among them (`settlements/theodiga`, 2026-11-16). The Rare Devisers work the Ancients' dead bore
    from Theodiga to Stair under the royal licence [the owner, 2026-11-16: "we can leave in the stair to theodiga tunnel"].
  - **Distinct from the History Monks,** who keep the same poem as an English text with its author's name, and say
    nothing.
- What to say of the fabled city of Erewhon, Pearl of Xanadu, Queen of Cities? Its great wealth and great remoteness make it a byword for exoticism and luxury among the peoples of the northern crater. The Vale of Xanadu is blessed by geography – a lush vale in an eastern rift lake, rising above the abyssal lakes that stretch west; to the north, rough high passes, often blocked by lava flows or earthquakes, are the most direct way to reach the teeming peoples of the Crater. With this ruggedness, only brave adventurers and traders brave the country, its bandits, and the robotic stalkers rumored to haunt it to venture south to Xanadu. But ah, what rewards! For Xanadu has plentiful gold mines and lush fields of cacao and other spices to match. Even the poorest of Erewhon eat like nobles elsewhere – and the Sultan himself? Well, the feasts and orgies of the Pleasure Dome have made Xanadu a byword for decadence as well. With its closest neighbors being the peaceful History Monks of the chilly Oidong Valley, and the lowlands tribes of Lizardmen who occasionally raid, but find the highland air too thin and chilly, the Sultanate has enjoyed splendid isolation for most of its history; even Iziz at its height was not so arrogant as to try to conquer it.
- Things may be poised to change however. The current Sultan, a tremendously fat man who relies on 4 servants to carry him around in a palanquin, is such a prodigal spender that even the Sultanate’s ledgers are running in the red; and his longsuffering Grand Vizier has been pulling his beard out trying to muster up more money for guard patrols. The Lizardmen, from as much as can be gathered about that famously hostile race, seem to have new leadership, and their raids grow increasingly bold. While rich, the Sultanate is rather deficient in iron ore and scrap, and their best weapons are always obtained from Izizian and Yuni traders. If something were to cut that trade off, trouble may well come to paradise….
- **The towns and houses** [the owner, 2026-11-15/16; the plans named, and `core/region/data/xan-tune.js`, the Sultanate's
  economy on the sim]:
  - **Erewhon's lake** is narrower and in the valley's middle, an Atitlán shore of bays and headlands round a long isle (scale
    model 5.1 edit 7 re-run). **Erehwon** stands on its south shore.
  - **Phēr**, the north shore's fair town (6,000), is the provincial governor's seat of Nōrth-Shor (P7). It stands by the Swīṭ Siṭrīm, "sweet stream",
    with a harbour under the wall and the fair ground on the rim (`settlements/pher/PLAN.md`).
  - **Thalaba** moved up to the bench at the mouth of Godshearth (2,400), with **Ōlḍ-Thalaba**, a fishing village of 600, on its
    old shore. Its road to Phēr goes up the Qol valley (about 105 km), with a mule path straight down the scarp. A small **Dalab
    mission** of about 30 genepriests keeps a house there and sends its own party to the Grove. The Sultan takes **a tenth of every
    Godshearth haul and a fifth of the rarities** (`settlements/thalaba/PLAN.md`).
  - **Kirstabal**, the road town under Strongbow, has a smaller Atitlán of its own, the Lower Xanadu Lake and its eight villages (and Gihon),
    and the White Lily's latex house (`settlements/kirstabal/PLAN.md`).
  - **Lāiṭwāl**, the Light Wall, is the seat of Opal Valley and the Glaziers' main hold: 5,000, half Glaziers in the wall and half
    Xanadui on the bench. The Glaziers pay the Sultan's Fifth in opals, and the Sultan's mines across the lake are its works village
    (`settlements/lightwall/PLAN.md`).
  - **Strongwall**, the Master of Mines' fort in the Gold March, keeps **the Golden Tears' court** inside its walls, their
    forward post for the Lizard-country expeditions. It **assays and smelts** the March's ore to bullion. It holds enough
    powder for a few cannon, but **its musketeers are hired from the north** (Izani, Yuni and the Crater's free companies), paid by
    the Treasury (`settlements/strongwall/PLAN.md`).
  - **Gihon**, at the Opal River's mouth on the Lower Xanadu Lake (where the fishing village of Ōpal-Māuṭh stood), is **the domain of
    the Sultan's heir** (the owner, 2026-12-29: moved from Phēr), **the Lower Lake's garrison town** (8,500), and **the seat of the
    Sultan's Mint**. Inside its slate-walled square stands a second walled square, **the forbidden city**: the **Heir's palace and court**,
    the garrison fortress, the **Mint** that strikes the qud, the **assessors** who take the Sultan's Fifth of the gold and the opals where they come down (the bullion from Strongwall, the opal down the gorge from Lāiṭwāl),
    the treasury, and **the Golden Tears' head house** (the owner, 2026-11-17: "Move HQ, keep a court"; "Assay at Strongwall,
    mint at Gihon"). Its temple of the Decree is dressed in gold and opal. The White and the Violet orders keep daughter houses
    there. The capital's citadel keeps the Treasury and a small **court mint** for the court's own coin (the owner, 2026-11-22).
    Down the lake at the outlet, **the Landing** (2,500) stands on monumental stone piers either side of the river's mouth, the
    barges' stop and the portage road's head to Qiblai; hamlets line the Alph's valley up toward Theodiga
    (`settlements/gihon/PLAN.md`).
  - **The three merchant houses** are the Brotherhood of the Two Horns (the Twins' guides), the Golden Tears (armed prospecting
    in Lizard country, caravan escorts) and the Rare Devisers (the Godshearth expeditions; the royal licence in scrap and rare
    artifacts, their main house at Theodiga).
- Sign: the **eight-spoked wheel**, saffron and maroon. Ships: a swan barge, a dragon boat, a bullion carrack.
- **Language and script.** Xanadui: the furthest drift of all, with Nepali, Tibetan and Persian sounds (retroflex t/d, breathy stops, q, x, nasal vowels), verb-last, prepositions turned case suffixes (*-bi* by, *-ṭu* to), and evidentials (*-sin* seen, *-se* they say). The Latin letters were lost; the temple grammarians invented a Tocharian-looking syllabary on a sound grid for the prayer wheels. `lore/tongues-of-krator.html` [the owner, Oct 2026]

- **The crews who came east** [the owner, 2026-10-23]. When the Cataclysm came, some of the Tungangs' ancestors (the
  Ancients' tunnel crews of the Rift line, §6.1) fled east, and were **absorbed into Xanadu**. Their lasting legacy is **a
  few loanwords** and **a greater proclivity for large eyes among the Xanadui**. The loans (settled 2026-10-23), Northern English by
  way of the crews: *gāphar* (an overseer, from *gaffer*), *mārā* (a comrade, from *marra*), *bāiṭ* (a traveller's packed
  food, from *bait*), *lāin* (a caravan route, from *line*).
- **The Glaziers, the crews who were not absorbed** (the owner, 2026-11-10/11; `kits/tungang/PLAN.md` §1.4). One crew went on up
  into **Opal Valley** and kept a loj in the fault scarp over its milk-opal tarns, above the Sultanate's writ, a thousand years
  apart from the Union: no Line, no trains, and still they read **the timetable of a train that never comes** at every turn.
  The Xanadui call them **the Mārā**, "the comrades"; the Tungangs call them *glaizaz*. They sell precious opal down the valley
  (the Sultan's Fifth paid in cut stones) and cut **potch**, the common opal jewellers throw away, into lamp panes
  (*moonglass*). From Oidong's herbalist-monks they took the register (every adit and vein numbered like a station) and the
  long watch; from Xanadu gilt, click wheels and painted fronts tiered on the scarp. Their tongue is now **half Xanadui**:
  Tungang words in Xanadui grammar and sounds (`lore/tongues-of-krator.html`, "Glazier speech"). They wear **turbans like the
  Xanadui**, with slight touches of the Orient in their dress and halls.
- **The guarded ruins round Xanadu** (the owner, 2026-12-14: "sounds good, go ahead and build"; working names, which the owner
  may change; `openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md`, `core/delve/sites/30-delve-xanadu.js`). Five small Ancient sites
  that nobody has stripped, each because of one danger. **The Gun Prow** (*Gã-Prāu*), an anti-air battery on a spur over the
  Rift: a live minefield across the spur's neck, a sentry gun on the bunker roof, troopers, a yellow Loader and three wasps in
  the hangar, and three gun barrels worth tonnes of steel. The Lizardmen call it "the place that eats" and keep away.
  **The Sighing Stack** (*Sāi-Siṭāk*), the vent and pump station of the Ancients' dead bore from Theodiga to Stair: the great
  fan still turns every few minutes, bad air lies in the shaft, and two of its keepers are feigners. **The Kennels** (*Qeneḷs*),
  a charging depot where two Stalkers come home to their cradles; listening spikes in the sand call them. **The Begging Bowl**
  (*Bhol*), an uplink dish: while the Station passes overhead, a tear opens at its focus and a Haloed may come through; the
  Order of Historians keeps a cordon on its road. It is the only place outside Ancient's Valley where the extraplanar are known
  to cross over. **Nowt** (*Nāuṭ*), the adit the Glaziers left out of their register: a photonic opal works behind light-beam
  traps, still tended by lamplighters. Its finds are the opal and the works' own register.
- **Ten more Ancient sites across the crater** (the owner, 2026-12-21: "build the 10 proposed stations"; working names, which the
  owner may change; `openworld/PLAN-ANCIENT-SITES-10.md`, `core/delve/sites/32-delve-world.js`, built in Godot as
  `godot/ancient_sites.tscn`). None is extraplanar; each is a kind of building the Ancients left that no other site shows.
  **The Ward**, which the Republic's shepherds call the White House: a hospital whose orderlies still sedate and carry whoever
  comes in hurt. **The Cold Stacks** (the Ice Door), a data vault cut into the north-west outer wall at 6.5 km, flooded with
  inert gas when it wakes; the Order of Historians has one catalogue line naming it. **The Dry Well** (the Three Mouths), a
  missile field of three silos: two were blown from outside in the war, and the one left standing is empty. **The Candles**
  (the Blue Wicks), a fuel depot of fourteen tanks on a Yuni badland terrace; Yuni claims the ground and the Geomancers of
  Locus the pipeline. **The Pens** (the Sea Doors), submarine pens in the Ring Sea's cliff that flood with the tide, a boat
  still moored in bay two. **The Nest** (the Humming Tree), an aerial drone carrier that came down into the crowns of the
  northern hyperjungle in three pieces; Port Goto's loggers do not cut toward the sound. **The Lockup** (the Keeping House),
  a police station of the Eternal State's country whose warders arrest the living; being arrested on purpose is the way into
  the deep cells. **The Crib** (the Iron Cradle), a robotics works under Hill Talei's ridge, its line stopped with bodies half
  built; it never made the great walkers. **The Larder** (the Cold Granary), a seed vault in the south-west outer wall that
  Dalab's priests hold to be their God's sister. **The Long Rail** (the Ladder to Nowhere), a 43 km mass driver up the
  north-east outer wall that fed the Station; nobody has yet put the Rail and the Begging Bowl together.

### 6.14 Jimjam

- **Where.** By the lake north of The Cut, in the northwestern lowlands: humid subtropical, about 50 m above its lake (~480 m), so the air is dense (~1.5 atm). Not snowy. Dilihan, the cut-off Izani loyalist city in The Cut (§6.2), is its neighbour to the south and leans on it for trade. Dalab is close on the map but out of reach: the Ancients' Valley lies between them (§4), and no trade goes through it. The Eternal State (§6.19; the "Shining Kingdom"), a separate people, shares the NW lowlands. [the owner, Oct 2026]
- **The flood made the land.** The Ancients' west dam burst into the long-lake trough and the NW lowlands (§3.1, `biomes/WORLD.md`). The flood scoured every Ancient ruin away and laid down the silt Jimjam is built from. Jimjam is the one people on Krator that does not live in the Ancients' ruins, and its city has no scrap architecture. The broken dam arcologies upstream are its salvage frontier. [the owner, Oct 2026]
- **Brick.** An exotic city of red and yellow brick with white marble trim, domes, staged spires and Tudor chimneys. The lake beds give both bricks: the iron-rich flood silt fires red and the lake's marl fires yellow. In the dense lowland air a kiln burns hot on little fuel, so over-fired near-black brick is common. White marble is a rich man's trim and is carried in; Korona, where volcanic heat would have cooked limestone, is the likely source.
- Ruled by **the Raja**. A Raja must be crowned on a day of concordance; one crowned on a bad day is a story waiting to happen.
- **The rupee** is Jimjam's coin, **12 to the Izani Talent** (the owner, 2026-12-11). Households, shops and the Crown's wages go in rupees; the Raja's treasury and the merchant houses that deal with the caravans keep Talents, and a stranger pays in Talents changed at the money changers, less their spread (`core/simulation/PLAN-MONEY.md`; Skywatch's books, `godot/skywatch/sw_sim_layer.gd`).
- **The calendar.** Jimjam counts days for the whole crater. Four counts run at once:
  - the **Week** moon's phases name the day (seven names, which are the Ancients' weekday names: *Sanḍē, Manḍē, Ṭyūsḍē, Vensḍē, Tarsḍē, Firaiḍē, Sa'arḍē*);
  - the **Thirteen** moon's phases number it, one to thirteen;
  - every day of the **Count** (*Kaunṭu*), 7 × 13 = 91 days, has its own name, such as *Fōr Vensḍē*;
  - the **year** is four seasons of 91 days plus **the Day Outside** (*Ḍē Auṭsaiḍu*), which belongs to no count: no work, no contracts, no oaths.

  *Van Sanḍē*, when both moons are new, is **the Double Dark** (*Ḍabal Ḍārkku*), and both their shadows cross the giant's face. It comes once every 91 days and falls one day later in the year each year. The day-names and the year come back into step after 91 × 365 days: **the Round** (*Raunḍu*) of **91 years**. Few people see a Round end, and someone who claims to have seen two is a living wonder or a liar. The **Long Count** (*Lōṅ Kaunṭu*) is the days since **the Flood** (*Falaḍu*). It is the only running count since the Ancients fell, and the Order of Historians would give anything for its tables. Whether it is true is open. [the owner, Oct 2026]
- **The day-keepers** (*kaunṭavan*, "count-men") read a person's birth-day for what they are fit for. Caravans wait for a good day to set out and courts won't sit on a bad one. Jimjam sells **almanacs** along the caravan routes, and contracts across the crater are dated by its reckoning.
- **The lunar-aligned Megaliths.** Two Ancient sites track the **phases of the moon** instead of flickering on a random cycle (§4): a **singleton moon-aligned Megalith in the highlands near Silkhead**, and a **full moon-aligned Megalith stone circle at the Tiguantin town of Umapampa** (`settlements/umapampa/PLAN.md`). The circle in Tiguantin has drawn a permanent **Jimjamite Quarter** of day-keepers and devotees out onto the eastern plateau, swelling Umapampa into a **`~4,500`-inhabitant sanctuary town** (bigger than the thin `+3,751 m` puna would normally sustain) and the **regional center of the astrology-cult and Eastern Fairs for the Iziz and Eastern Desert sphere** — still smaller than Jimjam's metropolis, yet central to eastern observers — where **the Double Bright** (*Iru-Veḷi*, 91 d, instead of Guari's grim Double Dark sacrifice) and **Rust & Cinder's `251`-day close approach** (using the crisp puna air to split Cinder from Rust in apprentice trials) serve as their twin chief festivals while observers argue whether the Ancients left a sky-reckoning instrument or an outside check on the Long Count.
- **The temple arch** frames the summer-solstice sunset. It is the calendar's anchor and an observatory, not a sun god's house. Once a Round the Double Dark falls on that sunset: the **Great Round** (*Gerēṭṭu Raunḍu*). Every kiln and hearth in the city goes out and is relit from the temple: **the New Fire** (*Nyū Faiyar*). The arch was aimed for 40° S; the site is north of that reference, so it is re-aimed once the lake's latitude is fixed (§12). Side sightlines in the arch mark **Veil's farthest swings from the sun** (up to 50°), as Uxmal's Governor's Palace marks Venus's (the owner, 2026-10-26; not built yet).
- **The ranks of the sky** (the owner, 2026-10-26; the names, the owner, 2026-10-27). Jimjam reads time, not space: it has no zodiac of star-houses, and every body enters the art as a count or as a station on its cycle (first seen at dawn, first seen at dusk, hidden in the sun, opposite it), as the Maya read Venus. The day-keepers rank the sky (the bodies: §2, `gallery/krator-system`):
  1. **The counting moons** (law): the Week and the Thirteen. They name and number the day and make the Count and the Double Dark; nothing below them ever changes a date, which is why contracts across the crater can be dated by them.
  2. **The near moons** (temper and the hour), "the giant's hands": fast, and out of step with the Count (Four-Day's phases come every ~4.04 days), so read for omens and temper, never for dates. **Companion** hangs fixed beside the giant and waxes and wanes once a day, a dial that tells the hour even at night: its phase at a birth is the **birth-hour**, marked in thirteen on the day-keepers' dials. A birth while **Day** crosses the giant's face is a mark like a caul (hot-tempered, kiln-blessed). A birth while **Two-Day** is behind the giant makes a **hidden child** (secretive, or a keeper of secrets). **Four-Day**'s face at a birth gives one of four tempers.
  3. **The wanderers** (years and lifetimes), read by their stations. Synodic periods from Krator: **Veil** exactly two years (its 3:2 resonance), so years alternate **Morning-Veil years** and **Evening-Veil years**, its stations falling on the same days each time; a person's Veil-year is half their birth-sign, and as a Round is 91 years, each Round opens in the opposite Veil-year from the last. **Crown** (~434 days) is the Raja's star: a **day of concordance** is a good Count-day while Crown stands opposite the sun, high at midnight, so a coronation waits for an opposition, some fifteen months apart. **Rust** (~251 days) is the star of dust, drought and war; its partner **Cinder** swings round it every 14 days, two Weeks, and can be split from it by a sharp eye only near Rust's closest: **seeing Cinder is the test of an apprentice day-keeper**, and whether Cinder leads or trails Rust at a birth is a fine point only a good almanac prints. **Ash** (~81 days) is seen only low in twilight and slips about ten days against each Count; nine Ash cycles to one Veil cycle (726 days to 730) is a ratio the day-keepers prize. **Frost** is too slow to read by the day: its **Frost-return** at 27 and 54, when it comes back to its place at a birth, is a reckoning in a life, and one at their second is an elder.
  4. **What is not counted**: **the Station**, the **Broken Wheel** against the city's three whole ones, the Ancients' clock that stopped. Its passes keep no rhythm and are not counted, but a birth while it goes dark overhead in Krator's shadow is an ill omen. And until now, nothing else.

  **A kiln city's sky.** The wanderers wear Jimjam's building: Rust the red silt brick, Crown the yellow marl brick, Ash the over-fired black, Veil the white marble trim, and Frost's blue-green the turquoise of the awnings. A birth-reading is "what you were fired from", and the kiln-masters and the day-keepers share an almanac. A full reading: *Fōr Vensḍē* (the day), the third mark of Companion (the hour), Four-Day's dark face (the temper), a Morning-Veil year, Rust in the evening with Cinder trailing. The almanacs print the first three for every day; only a paid day-keeper reads the wanderers. Their names: *Vēḷu* (Veil), *Rasṭu* (Rust), *Karaunu* (Crown), *Forosṭu* (Frost), *Sēṭēshanu* (the Station).
- **The Wanderer** (the owner, 2026-10-26). The Republic's Astronomers' Guild (§6.3) has found a planet no eye can see, and Jimjam's day-keepers are in uproar. It goes round the sun in 40.5 years and comes to opposition every ~374 days; its orbit swings from 5.9 AU (inside Frost's) to 17.7 AU, a hundredfold change in brightness, and it is **near its closest now**: just within reach of the Guild's glass, and **out of reach again within twenty years**, not to return for forty. It is tilted 17°, off the path every other planet and moon walks, and goes round twice for Frost's three, so the two come back into the same configuration every **81 years**, a near miss with the 91-year Round. The Guild calls it *Vandrer*; in Jimjam it is *Vanḍiraru*. The schools:
  - **The Eye school**: what the eye cannot see does not touch a birth; the tube shows a flaw in the glass, or a Republican trick to sell lenses. The senior temple day-keepers and the almanac sellers, with the most to lose. Their strategy is to wait: in twenty years the star is gone, and the argument with it.
  - **The Hidden Hand school**: it was always there, acting unseen, and explains every misread birth and every caravan lost on a good day. Popular with day-keepers with bad records; its price is that Jimjam would have to **buy the Republic's tables** to read a birth at all, and the trade would run the wrong way.
  - **The Outside school**: a body that leaves the path every counted body walks belongs to **the Day Outside**, the day that belongs to no count; it is the ruler of the uncounted day, and those born on it at last have a sign. It fits the art without moving a date, and is the likeliest to become orthodoxy, but not without a fight.
  - **The Eighty-One heresy**: the true great cycle is Frost and the Wanderer meeting every 81 years, not the Round, so the New Fire has been lit at the wrong time for centuries. The Round cannot change (it is built from the counts), so the heretics want a **second New Fire** at the 81-year meeting: two fires, two authorities, in one temple.

  **What raises the stakes.** Frost and the Wanderer together date any Ancient table that records both to one 81-year window: a check on the **Long Count** that owes nothing to Jimjam. The Order of Historians sees it at once. The Heirs' Clock (§6.19) cannot give it, since it shows only the sun and Krator's own system and leaves the planets out (the Eye school calls that proof the Ancients thought the planets beneath counting; the Hidden Hand school, that they knew better than to put a hidden thing on a public clock). So the audit waits on an Ancient table from the dam arcologies or elsewhere: if one lists the Wanderer, Jimjam's one running count since the Flood gets an outside check, and the Eye school's refusal to look starts to look like fear. Meanwhile caravan customers are asking the almanac sellers what the new star means for them, and this year's almanacs must print something, or pointedly print nothing. And Jimjam has no telescope.
- **Quest hook: the Raja's Eye** (the owner, 2026-10-26). The Raja must settle the Wanderer before the day-keepers split the temple, and cannot let the Republic own the sky, so orders a **telescope from the Astronomers' Guild at Roketstad**: Republican brass, its lens ground from Ancient glass the Salvagers recovered. Paying a rival for the means to check them is a humiliation the court knows well. The player is hired to see it home.
  - **The clock.** It must be up and aimed **before the Wanderer's next opposition**, and the Raja means to unveil it on a **day of concordance**. The star fades year by year: miss this opposition and the Eye school says it is gone.
  - **The roads.** Roketstad (px 337,354) to Jimjam (px 474,220) is about 380 km. **Direct**, north-east over the Republic's highlands and down to the lake: faster, and Republican all the way. **The long way**, through the Cut by Dilihan, about 500 km on the Izani highway: but Dilihan is allied with Ardent *against* the Republic (§6.2, §6.4), and a crate of Republican brass wants explaining at the veterans' gate, where it may be seized, taxed or quietly copied.
  - **Who wants a piece of it.** The **Eye school** wants it to arrive broken: a cracked lens proves the star is a flaw in the glass; their agent may be among the escort, or the day-keeper who picked the departure day picked a bad one on purpose. The **Eighty-One heretics** want the first sighting of a Frost–Wanderer alignment, to claim it for their fire. **The Republic's minder**, a Guild astronomer sent "to set it up", is there to keep the Guild's tables the reference and to report on Jimjam, and is the only one who can align the instrument. **The Order of Historians**, or an Eternian agent, wants a copy of the first observations for the Long Count. And the plain dangers: highland roads, bandits who hear "the Raja's crate" and think gold, weather in the passes, a fragile cargo.
  - **The player's choices.** Which road; whether to protect, expose or lose the minder; on the first night, **whose eye goes to the eyepiece first** (the Raja's, the senior day-keeper's, a heretic's, the minder's), which tips the temple's debate and whether Jimjam ends in the Republic's debt; and if the lens cracks, whether to hide it, which hands the Eye school its proof later.
  - **After.** Republican tables sold beside Jimjam's almanacs; a heretic's second hearth; the Historians asking for the observation log; the Guild wanting its astronomer back, or wanting to know why they stayed. As a `core/simulation` hook (PLAN.md §8.5) the tense pairs are already there: Jimjam and the Republic as rival sky-authorities, the Republic and Dilihan, and the schools inside Jimjam.
- **Emblem:** three interlocking wheels (the sun's, the Week's and the Thirteen's) in gold on red banners.
- **Name.** *Jimjam* is an echo word: *jam* with its *i*-echo before it, as in *ping-pong*, meaning "the Jam and all round it". The Jam is the old city, built on the bank of wreckage the Flood left. [proposed, Oct 2026]
- **Language and script.** **Jamṭōkku** ("Jam talk"): English gone Dravidian and Maya. English *t d* are retroflex *ṭ ḍ* and *th* is dental *t d*, the split South Indian English makes. A glottal stop replaces the *t* English swallows (*va'ar* water, *Sa'arḍē*). A cluster at the start of a word splits with an echo of the next vowel (*birikku* brick, *Firaiḍē*). A final consonant takes *-u* and a final stop doubles (*vīkku* week, *ēṭṭu* eight). Dark *l* is *ḷ* (*kiḷnu* kiln), *w* is *v*, *-man* is *-van*. The verb comes first, the only verb-first tongue in the crater. Things are counted with measure words (*ṭū-pīsu birikku* two bricks, *tirī-heḍḍu bī'al* three beetles). Echo words put an *i*-copy before a word for "X and all that" (*ṭikku-ṭōkku* chatter). The script is Jimjam's own, made by the day-keepers for the count, with shapes borrowed from the Latin letters still legible on the broken dam arcologies upstream (the flood left none at home). It is written with a stylus on palm leaf, where a straight stroke splits the leaf, so every letter is rounded, and the letters of a syllable are stacked in one square block, like a day-glyph. Every letter starts with a small head loop; a curl marks the retroflex and hushed sounds (ṭ ḍ ḷ ṅ sh), a tail a long vowel; a sentence ends with three small wheels. `lore/tongues-of-krator.html` [the owner asked for a Mayan and Dravidian tongue, Oct 2026; the script's origin, the owner, Oct 2026]

### 6.15 The Monks of History (or Order of Historians)

- **The Monks of History** "attempt to learn the details of the obscured past, preserve ancient relics, and in some cases hide away the more dangerous ones."
  - Saffron-robed monks and academics; only they and the geomancers may enter the **Vault**.
  - Their saffron is the Order's colour.
  - Chapterhouses at Dalab, Iziz and Locus.
  - **An outpost at the High Rift's Singing Gjár** (the owner, 2026-11-11): monks keep watch on its singing crystal fissures
    from a small house in Longsong's style (`biomes/highrift/PLAN.md` station 5).
  - **The White Gills Hermitage** (the owner, 2026-11-02 and 2026-11-16): fifteen monks keep a house in the White Gills' pipe
    field (scale model px about 1015,1430), on the Twins' Dark-Tube Road. They count the Breath Pipes' day-rings for the date
    of the Cataclysm, and the house doubles as the crossing's caravan stop, its saltcups the only potable water between Bitta
    and Lasso. Their other duty is passing the news and rumours of travellers to Longsong: the Order's ear on the Catch
    crossing (`biomes/gills/PLAN.md`; `openworld/xanadu-oidong-highrift/PLAN-TWINS-CROSSING.md`).
  - They keep the Ear.
  - **Keepwell** (the owner, 2026-12-07): about 800 full-time residents, built in a mixed Talia, Order and Oidong style
    (`core/region/KEEPWELL-SCOPE.md`). The chapterhouses share one body with each host's accents (`core/hall/PLAN-CHAPTERHOUSES.md`).
  - Main monastery is **Longsong**, in the Oidong Valley east of Xanadu (owner, 2026-10-15; an older note put Oidong far south over the outer wall). The Ear is at Yuni.
  - Rumored to have techniques to speed up and slow down time. Some say they can travel in time; authorially they cannot.
- **Origins and history (owner, 2026-10-15).** Believed to have formed from a commune of scholars who secluded themselves before the Cataclysm; they, and they alone, might know exactly what happened, or once did. The Order of Historians emerged after the Cataclysm and shared preserved knowledge with the peoples of the crater, determined that the mistakes of the past not be repeated. Their original monastery, in the eastern highlands of the Inner Rim, was destroyed when the Lesser Throne erupted and formed a second volcano east of the Throne; many of the oldest archives and the rarest preserved and salvaged technology were lost with it. The Order then moved its headquarters to the Oidong Valley, farther from geopolitical and geological threats; that it put them closer to the Lizardmen, whose effect on the space-time continuum seemed increasingly worrisome, was a bonus. **Oidong is theirs by title**: they had an outpost there already, monitoring extraplanar anomalies, when they raised resources and manpower in the northern lands to save the kingdom of Erewhon from the Lizardmen, about 800 years ago, and the first Sultan gave them the valley in perpetuity, to steward on his behalf (the owner, 2026-12-27; §6.13). Chapterhouses across Krator; a secondary monastery and de facto operational command at **Keepwell** at Talia in the Izani Empire. Friendly with the Geomancers of Yuni; colder but cordial with the Genepriests of Dalab. Over time they embraced contemplative practice as the key to knowing when and how a Historian should act, hence "History Monks".
- **Longsong at Oidong** is a training, research, archival and containment facility. Keepwell sends its most promising operatives, proven in the field, to learn the Order's more secretive techniques and relics. It holds the Order's archives and its most powerful technology, much of which it seeks out so it does not fall into the wrong hands, and some of which may not be safe for even the wisest to use. Built in the Xanadu style with the chapterhouses' own forms (drum halls under tile cones, the parabolic gate, the toron spire, the Order's blue) to the overall effect of the Potala: one complex of 400 x 400 m, a walled lower ward with farms and gardens at its foot, a main mass on the rock, the founders' tombs in its red upper palace, vaults for relics, a closed ward for people and a sealed library of forbidden records (the blueprint: `settlements/longsong/`).
- **The forbidden depths and the Procrastinator (owner, 2026-10-19).** Longsong's decor is as if Buddhist monks ran the SCP Foundation: a register of what the Order holds (designation, class, procedure), seals and plaques on every sealed door. In the forbidden lower depths of the monastery lie many artifacts, among them one resembling a gigantic prayer wheel with glowing glyphs, **the Procrastinator**: the Monks are known to be able to speed up and slow down time, and this device keeps several malign entities and objects sealed by slowing their time down to a virtual standstill. Only the eldest monks know the full extent of what it protects them from. Other Monks, it is said, practise a Kung Fu that is fast as lightning... and there are rumours of more advanced techniques. (The build: `settlements/longsong`, on its own rock over the Longsong stream at px 954,1296; the register's seven named seals and its blank eighth are in `src/40-ls-plan.js`.)
- **Language.** The Historians keep the most careful English in the crater, in a rounded book hand, with a little Xanadui from Oidong (*sar*, dental th) and Xanadu's evidence grammar as margin marks: seen, said, and (their own) inferred. They keep Coleridge's *Kubla Khan*, which the Sultanate's names come from. `lore/tongues-of-krator.html` [the owner, Oct 2026]
- **The Labyrinth report** [the owner, 2026-11-09]. A Monk posted from Longsong to the Labyrinth, a remote and savage region, wrote
  that its Two-Snouts keep their own funeral customs, paint one another with ochre and mud, and set fermented melons aside for later
  occasions. Many at Longsong think he had a few too many fermented melons himself. The Monk was **Lu-Tze** [the owner,
  2026-11-11], and the Two-Snouts are in fact sapient, or very nearly so. **The report is in Longsong's archive** [the owner,
  2026-11-11], with the Kimr's Tellings he wrote down, the only written record of them; the Kimr remember him as the Melon Monk
  (§6.24).

### 6.16 Hykkousoi

- **Hykkousoi**: a seafaring people, Greek + Polynesian + organic. Nacre, olive wood, sea-linen, bronze. Sign: **wind and wave**: three gold wind-curls over a breaking wave (no sun; the owner, Oct 2026). Their fleet includes a 162-oar trireme, a siege hexareme and a pearl-diving mother ship. No buildings yet.
- **Capital**: Ys, the half-drowned city [ed: under construction]
- **The Hykkousoi hinterlands** [the owner, 2026-10-26]: the NW bay's hinterland, inland behind Ys: the same limestone as the bay's drowned stacks standing dry as tower karst on a hot, wet-aired plain round a great freshwater lake, with Trigon on the lake's south shore; paddies, lotus ponds, bamboo and orchards are the bay people's farms, and the uplands at its far edge give onto the Scyvoi's drylands. `biomes/k-guilin/PLAN.md`
- The Hykkousoi's enemies disparage them as fish-men, but in truth, they are more man than fish. This slur comes from their most well-known quality as a people however: the rib-gills most trueborn Hykkousoi have on their back and chest. A bare-chested Hykkousoi sailor has no fear of drowning, and indeed their most sacred sites are said to lie on the bottom of the Ring Sea. They are still men, not fish, though, and prefer the land - they prefer fire-cooked food and unrusted metal the same as others. But their half-drowned capital of Ys is notoriously hard for outlanders to navigate, with its half-drowned streets, and the Amphitriton, the great assembly hall and refuge of their people, is surrounded by water on all sides and virtually unassailable. The Hykkousoi are also notable in their close friendship to molluscs; Hykkousoi pearldivers and mother-of-pearl workers are the finest in the world, and even their buildings seem more grown than built. Ys, that half-drowned city, resembles nothing so much as a collection of reefs and barnacles growing around the still-standing towers of an Ancient city whose name is long-lost. The Hykkousoi are also the finest sailors in the world. Children may ask, why does a man who breathes water need a ship? You may as well ask why a man who has legs needs a horse. Swimming across the Ring Sea would be a fool's errand, particularly given the monsters that lurk in the depths. But the sailors - and pirates - of this nation are well known throughout all the Ring Isles. The Hykkousoi tend to get painful, and ultimately fatal gill-wither if they tarry too long in dry environments; hence they hug the northwest coast. Inland, in the rain shadow of the Inner Wall, their long time enemies, the nomadic Scyvoi dwell. The Vothic conquests to the south have put them both next in line in their march up the coast. For this, they have sought and obtained an alliance with Iziz. There is tension, however, as the Hykkousoi must always make clear they intend alliance, not fealty, much as the Empire would like it otherwise, particularly as it would re-unite them with the landlocked loyalist city of Dilihan. But the Hykkousoi are proud and intend to stay independent. The Hykkousoi indeed have a reputation for headstrong, even fractious. The major settlements - Ys, Tethys, Trigon - have their own proud histories and maintain separate armies, navies and outposts, and jockey for position amongst themselves. Disputes are settled at the Amphitriton, where their leader the Archon presides. The Archon, who is elected by a complicated tradition involving both elections and the casting of lots, is often an inoffensive compromise candidate, but the newly elected Archon, Jathrocles, is young, vigorous, and has his people ready to resist any Vothic invasion.
- **Language and script.** Hykkousik: Greek-sounding (aspirates, y = ü, long ē ō, *-oi* plural, doubled stops) with a Star Wars edge. *Hykkousoi* = high coast + *-oi*; *Ys* = isles; *Scyvoi* = scythe + *-oi*. Letters copied from the Greek symbols in the drowned records of an Ancient gene-lab at Ys, Dalab's rival: etched and printed, the only records that needed no power. The least electrical people on the Ring Sea; their biotech is grown. `lore/tongues-of-krator.html` [the owner, Oct 2026]

### 6.17 Peoples known only by name or kit

- **Ring Sea Islanders**: Polynesian and Ashlander. Sign: the **white island moon**. Boats: oruwa, karakoa, lakatoi; the Kautoan drua (great double canoe), the western isles' kora-kora (royal war galley) and the pirates' lanong.
  - [the owner, Oct 2026] The denizens of the shores and islands of the Ring Sea. At one time the island kingdom of **Kautoa** was a real competitor to the Hykkousoi for naval hegemony, before the Izani Empire. The Islanders have in many cases regained some independence, but their days as a relatively unified cultural force are over; they remain widespread throughout the Ring Sea, a Polynesian and Austronesian people still known as skilled voyagers and, lately, pirates.
  - **Money: Kautoan shells** (the owner, 2026-11-03): strung shell money, the Islanders' own currency; traders take the Izani Talent (§6.2).
  - Two subcultures, one people (`kits/islanders`): the **West** (the western Ring Sea) builds after the Indonesian rumah: long houses on piles under horned saddle roofs, a village assembly hall of stacked horned roofs, large elaborate dockyards. The **East**, Kautoa, builds tall peaked houses after Sumba, its own village hall, and a palace complex of several courtyards. Both carve their posts and paint their gables with the same motifs, and both patch their poorer buildings with scrap.
- **Lizardmen**: now **§6.20** (the deep Rift). The first notes here, kept for the record: "reptilian, Amerindian. Sign: the **serpent**. Basking slabs instead of beds; jade scale inlay. Recently united under a warlord according to traveler tales." Where they differ from the kit's design, §12.
- **The Giant tribes of the SW**: engineered at Dalab (§6.1), from bloodlines stolen from the Talovolci (§6.21). Some rebelled and now live independently in Giant Country: **the Free Giants, the Vrivolci**, who speak Dalab's low tongue full of Talovolci words and imitate the Talovolci's customs and look (§6.21).
- **Salvagers**: crews who refloat Ancient hulls.
- **Scyvoi**: nomadic **human** riders of **theropod-like lizards**, in the crater drylands (`biomes/crater-drylands`). Enemies of the Hykkousoi; some tribes are subjects of Voth (§6.12). They do not overheat easily. They live on the granite kopjes the wildfires go round, come down to reap what blossoms after a burn, and the most daring use the flames to trap game. [the owner, Oct 2026]
  - **Language.** The Scyvoi call themselves the **Borunsa** (burn + plural *-sa*: the burn-folk; *Scyvoi* is the Hykkousoi's name) and speak **Boruntun**, "burn-tongue": English gone Turkish with a Jurchen edge (vowel harmony, endings stacked and verb last, no consonant clusters at the start: *sıtar* star; p- > f-, k- > h- before a back vowel, -ng > -n, th > s/d, w > v; *ç ş c ı* spelt Turkish-fashion). The tribes under Voth have Vothic loans for tribute and rank (*Sinsun*, *şif*, *vot-* "pay Voth"). They write nothing: each clan has a brand (a tamga) on its lizards and its granite. Their enemies are the *Haykossa*. `lore/tongues-of-krator.html` [the owner asked for a Turkish and Jurchen dialect, Oct 2026]
- **Post-Apoc settlers**: a culture-neutral salvage society. Its kit has a "big man's" house, a shaman hut, prisoner cages and a **Thunderdome** arena. Shop signs are pictographs, not writing. Sign: the **gear**. [ed: this is a generic kit to flesh out settlements esp reclaimed arcologies]
- **Shining Kingdom**: the outsiders' name for **the Eternal State**, now §6.19 (a separate people from Jimjam, §6.14; populous; the destination of the trade routes over the Inner Wall; Farport on the north-western ocean, where mysterious traders visit and no one from Krator has ever crossed). The earlier note here said "NE ocean": the only ocean is north-west.
- **The Zeijani and the ash nomads: language.** Brother tongues, cousins of Chichani: on the Throne, before records, the Chichani took to the sea, the Zeijani hid and the ash nomads wandered. Akkadian and Cappadocian in sound (emphatic ṣ ṭ q, θ > š, ð > z, case endings in vowel harmony); the nomads dropped the final *-m* (*ṣunum* / *sunu*). *Zeijanī* = the hidden ones; *Zey'danin* = *Ze-Ṭānin*, the town within (a Zeijani word); *Dhelv* = Vothic for *Delbum* (delve); the nomads are *Andarū*, wanderers. Latin letters chiselled into tuff until every stroke became a wedge. `lore/tongues-of-krator.html` [the owner, Oct 2026]
- **The Zeijani's stone eggs** (the owner, 2026-11-03: the Throne's thundereggs and vugs are revered as shrines by the Zeijani; the details *proposed*, `biomes/CRYSTAL-CAVES-5.1.md`): the Throne's rhyolite and welded tuff hold **thundereggs**, round stones that ring dull until split open to show an agate star, and **vugs**, gas pockets in the rock lined with quartz points and the odd topaz. A people who live inside the rock find these where the rock opens itself. A thunderegg wall in a gallery, or a vug a person can stand in, is a shrine: lamps, offerings, the floor worn by knees.

### 6.18 Korona: the tepui tribes and the Hum

- **The land.** Korona, in the NE under the giant (§3.1): a kaleidoscope of microclimates, tepuis standing alone above their gorges, and carnivorous plants on every ledge. [the owner, Oct 2026]
- **The peoples.** Many isolated tribes of humans and **therian mutants**, each on its own tepui or in its own hollow, apart for centuries. Their names are not yet on record. [the owner, Oct 2026]
- **The Hum** (*Hām*, from English *hum*), the trade tongue between them: nobody's mother tongue, everybody's second. The peoples share no throat (a beaked people cannot shape a human's lips, a muzzled one cannot make a beak's clack), but every throat can make pitch, so the meaning rides on the tune. English worn to single syllables that grew **six tones**, the way Middle Chinese and Vietnamese got theirs: the lost voice of a first consonant left a high or low register, a lost final stop a rising contour, a lost final *s* a falling one (*pā pá pâ pa pǎ pà* = pa, pat, pass, bar, bat, bats). Ten consonants left (*p t k m n s h l w y*). The plural, the possessive and *he eats* are a falling tone (*ká* cat, *kâ* cats); a question ends in *há*, from *huh*. It can be spoken, hummed, croaked, piped, or **whistled** across the chasms between tepuis, which keeps the tune and drops the consonants. Korona is *Lo*; a tepui is *té* (from *table*); a flytrap *pāi-tá* (fly-trap, also heard as fire-trap). Saying: *Sōn ko, pí no ko*, "the song crosses where feet cannot". [the owner, Oct 2026]
- **Home tongues.** Every tribe keeps its own speech, and many have sounds only their own people can make: a beaked people's bill-clack, a throat-sac people's two pitches sung at once. Home speech is for kin; the Hum is for everyone. [the owner, Oct 2026]
- **Contour carvings.** The Hum is carved on the tepui walls, not written in letters: one groove per syllable, above a guide line for the high register and below it for the low, level, rising or falling; dots give the vowel's colour, a hook a closing *m* or *n*, a notch ends a sentence. Consonants are never carved, so a carving records what a whistle carries, and any people who whistle the Hum can read it. `lore/tongues-of-krator.html` [the owner, Oct 2026]

### 6.19 The Eternal State (Eternians; the "Shining Kingdom" of the north-west)

The civilization of the north-western lowlands, between Jimjam's lake country and the Valley of the Ancients, and the
polity that makes the trade routes over the Inner Wall worth the climb. Brainstormed with the owner 2026-10-19; everything
marked *proposed* is this session's and waits on the owner. Its placeholder entry in §6.17 is replaced by this section.

- **Names.** Its own name is **the Eternal State**; the adjective is **Eternian** [the owner, 2026-10-19]. Outsiders call it the
  **Shining Kingdom**, for its rulers and, as far as most travellers know, for its glazed roofs (*proposed*: the roofs are the
  reason a caravaneer who has never seen an Elder uses the name).
- **The land.** The NW lowlands (`biomes/nwlowlands`): humid subtropical, about 1.5 to 1.6 atm, the dense air an unadapted
  human sickens in (§2), so its people are pressure-adapted as the Voth lowlanders are. The land is the flood's: the Ancients'
  two dam lakes north of Jimjam broke in the war that ended them (§3.1, `biomes/WORLD.md`) and scoured the lowlands, which is
  why Jimjam has no ruins to live in (§6.14); west of Jimjam the scouring was shallower and Ancient ruins stand. Its
  frontiers are the whole unexplored half of the Cataclysm: the **dry dam basins** to the north and north-east (the `dam` and
  `dam 2` polygons; today semiarid floors with two residual lakes, px 272-647 by 56-231), **the Cut** on the south-east
  (§6.2, Dilihan), **the Valley of the Ancients** on the south (§4; the Ancient's Valley polygon px 69-268 by 534-698), and
  **Farside** on the north-west (the Farside polygons, px 3-230 by 2-314), the one true ocean shore of the crater, with the
  **Yeti Valley** (px 53-225 by 75-261) on the Outer Wall's flank above it. The Iron Republic holds the highlands to the east
  (§6.3; its polygon's western edge lies at px 226, beside the capital's candidate site: the border wants checking on the
  model). Jimjam, a separate people, shares the lowlands (§6.14).
- **The capital stands round the arcology Fulcrum** [the owner, 2026-11-12], at scale model 5.1 px 409,621. The arcology
  stands on rich iron (812 km² rich within reach) beside the Līng-Mā (1,277 m³/s), on Cfa farmland
  (`openworld/RESOURCES-SETTLEMENTS.md`). Lux (5.1 px 495,645) stays a city of the State.
  - The older placeholders were legacy 4.x pixels: **Centrum** (px 223,315) is 5.1's Lux, and the old **Fulcrum** px
    339,266 is open floodzone water on 5.1.
  - The distances below were measured from Centrum and want re-measuring from Fulcrum.
  - Earlier: the capital stands round an arcology [the owner, 2026-10-19], near the placeholder Centrum; the owner may
    swap its name with Fulcrum. From Centrum: Farport 407 km north-west, Roketstad 241
  km east, Jimjam 537 km east-north-east, Dilihan 500 km east, Leng (ruined arcology, px 218,224) 182 km north, Henge
  (arcology, px 185,405) 195 km south, Carcosa (ruin, px 123,482) 389 km south-west. The arcology is its own [the owner,
  2026-10-20, in place of the proposed Plymouth; its form redrawn 2026-10-22, and made a star 2026-12-08: "more
  star-like"]: **the Sanctum**, the owner's name (`kits/ancients/targets/sanctum`), between Plymouth's mass and
  Hexahedron's. A six-storey hexagonal podium 800 m across with a hexagonal gate in each face under a face sculpture,
  each gate opening on a hexagonal atrium, a ceremonial court; a star-shaped stalk a sixth of the podium's width; on it
  the solid, most of the mass: a six-pointed star in three tiers, two thirds of the podium's width, each tier stepping
  back to a planted terrace, its points bronze prows over the gates (a gold face on each), its valleys alabaster seams,
  its long walls in balconies and lancet windows, six hexagonal light wells through it; a garden on its roof round a
  spire of two stars turned against each other, star towers at its points and pinnacles on the terrace below; the six
  ministries on the podium are star towers too, standing in the star's bays. The Heirs have made it a forbidden city,
  their inner sanctum, height for rank
  (`kits/eternian/palace/BLUEPRINT.md`, written for the first form). Not yet placed on the model; its name, in the
  Eternians' own mouth, is to come. The first form, a tapering drum on a six-pointed podium with thirty arches up a
  spiral stair, is a separate arcology now, **the Podium** (`kits/ancients/targets/podium`).
  - **The Forbidden City of Fulcrum, scoped** [the owner asked for it, 2026-12-08; *proposed, not yet ruled on*:
    `kits/forbidden-city/PLAN.md`]: the Heirs' court city at the Sanctum's foot, a thousand years of their own building
    round the Ancient hexagon. The Sanctum's six faces drawn outward close into a six-pointed star: a great hexagonal
    court on each gate axis (three for the State, three for the Heirs), two bureau yards under each of the Six
    Ministries, six islands of the Heirs in a moat. Its names, its five strata and their dates are that plan's
    proposals (its section 9 lists the forks); nothing in them is fact until the owner rules.
  - **The city of Fulcrum** [the owner, 2026-12-08; scoped in `settlements/fulcrum/PLAN.md`, whose own detail is
    *proposed*]. The imperial capital and **the centre of the State's canal network**, laid out on **a hexagonal grid**
    and built by preference from the Eternians' hexagonal buildings. **Much of the Ancient city was destroyed, and more
    of it was torn down over the centuries for scrap; the core was unscathed.** A few well-maintained Ancient buildings
    stand among the dense city. A few districts hold low-rise skyscrapers and smaller buildings, often accessory
    government or the suites of **the favoured human caste**. **About 75,000 people.** The districts are distinct and
    varied. **The Geomancers and the Seers keep sealed resident delegations** there (no state keeps an embassy in
    Fulcrum; these are orders the State buys from). **The Order of Historians has no house in Fulcrum**: its only
    chapterhouse in the State is at Lux, **but it runs an intelligence network in the city.**
    **The favoured caste is the Favored, the Dutiful, the Preceptors** [the owner, 2026-12-08]: **one
    caste under three names**, not three grades [the owner, 2026-12-08]; their suites are ranked by floor. **The Cataclysm destroyed the
    Ancient city.** A few Heirs live in the city itself.
    **Ruled from the plan's proposals** [the owner, 2026-12-08]: a lot of 12 m, a block (a comb) of 84 m and a ward of
    420 m, each a hexagon, every ward an island; three straight hexagonal ring canals (the Waters), the third decreed
    and only partly dug, and six trunk canals on the axes between the Forbidden City's gates; no city wall; six closes
    inside the first ring (the Suites, the Offices, the Examination Close, the Sealed Close, the Wardens' Close, the
    Quiet Close) and six sextants beyond it named for the gates; towers of 9 to 16 storeys in three closes only; the
    Fill, the Old Straight, the Unbuilt Ward, the Frame Ward and the Scrapfields as what is left of the Ancient city,
    its basins the pits the Ancient frames were scrapped out of; eight kept Ancient buildings, each kept for a job the
    State cannot rebuild; both delegations in the Sealed Close (30 Geomancers in their own chapterhouse, 18 Seers in a
    State-built house on an island, no iron within 60 m); the Order's network of eleven cells, by paper on the Lux
    barges and never by radio; a quarter of Hayrant raftsmen at the Timber Basin.
- **Farside, where the sea comes ashore** [the owner's idea, 2026-10-23; `biomes/farside/PLAN.md`]: the wettest coast on the
  map, warm and fogbound, where **the sea's plants are invading the land**: land kelp standing in forests on the coast's
  slopes, wrack draped over everything in the spray, spray coral building lime terraces above the waterline, red weed
  hanging in the native trees at the front where the sea's flora meets the land's. They came **from over the sea** [the owner,
  2026-10-23], on the traders' hulls and in their ballast (as the clicks came, §6.19 Tongues), and have reached **a steady
  state**, held there by aggressive measures, chiefly **grazing**: a bonanza for the local goats. The sea's animals followed
  them ashore: mudfish, a **lung octopus** that breathes air and walks the kelp forest's floor, and other molluscoid
  creatures (*proposed*: whelks, sea hares, bloom slugs, chitons). Farside lives off it: kelp and red weed as food, kelp
  ash for soda and potash, wrack on the fields, coral lime, and the goats.
- **Farport** (px 27,260; the old city moves to the plateau at px ~22,258, `biomes/STATIONS-MAP-5.1.md`) is the kingdom's ocean port on
  the north-western sea [the owner, Oct 2026; §6.17 said "NE": the only ocean is north-west]. **A megatsunami from the Krakatoan
  Seamount reached Farside** [the owner, 2026-11-01; its date is open]: the old city and the important buildings stand on the near-shore
  plateau above the wave's reach, the working harbour below it. **Mysterious traders visit from time to time, and no one from Krator has ever crossed this sea**
  [the owner, Oct 2026]. *Proposed*: the State confines the visitors to one factory quarter of one port, as Canton and
  Dejima did, and its bureaucracy exists in large part to manage that contact; the records of the visitors are kept and
  never described.

**The True Heirs** [the owner, 2026-10-19, unless marked]

- The ruling caste: **descendants of the Ancients' highest caste**, marked by **metallic tones of skin and hair: gold,
  silver, bronze, gunmetal**. The mark is descent and **genetic compatibility with Ancient systems**, not a device (not
  cybernetic). It is perhaps not the only such lineage on Krator, and Dalab's genepriests (§6.1) would very much like to know.
- **Few.** About **5,000** in the whole State [the owner, 2026-12-08; it was 1,000 to 1,500]. **Each has a suite in the
  Sanctum by right, but many live in an arcology in Lux or elsewhere in the State** [the owner, 2026-12-08], so most of the
  Sanctum's suites are held for someone who is not there (`kits/ancients/targets/sanctum/PLAN-INTERIORS.md`). **Long-lived**; only a handful are alive who remember the Cataclysm,
  and they are mostly in no condition to talk about it.
- **Aloof** from ordinary humanity, the most cybernetically modified most of all. They call themselves **the True Heirs**,
  and some delude themselves that they can still put things back together and recapture the Ancients' glory.
- **What they are called.** By their friends among humans: **the Illustrious Elders**, **the Luminous Ones**. Neutrally: **the
  Machine Talkers**, **the Elder Cousins**. By their foes, by culture: *Shiny Gits*, *cold-spirits*, *ghoul-whisperers*, and
  least charitably *robot-fuckers*.
- **The Call.** Some Ancient systems and robots still listen to the blood of their rulers; some listen and find their
  understanding deranged. The Call is a two-way street: using it risks catching the contamination that drove the Ancients'
  robots against their makers, or a psychic "radiation poisoning" from the **transdimensional taint** that has scarred the
  Valley forever. It does not pacify the Valley and must not make relics common. (*Proposed* rule for the builds: an answer
  is never a refusal; it is a door that opens on a room that has waited a thousand years to process someone, or a warden that
  kneels and then courteously escorts the caller to the same end it gave everyone else.)
- **The ghouls.** The Heirs know that **some, not all, of the Valley's ghouls were once their kin, perhaps even recently.**
  *Proposed*: this is the State's true secret, and the architecture of seclusion below is built round it: sealed wings, elders
  "in retreat", a house nobody names.
- **Tzintzun** (§6.12): they probably do not know exactly what he is, but they have a better idea than the Order of Historians
  does.
- *Proposed, awaiting the owner*: three factions fall out of the name. The **Restorers**, who lead expeditions into the Valley
  and use the Call freely, the most tainted and the most certain of recaptured glory; the **Wardens**, the quarantine party,
  who built the bureaucracy precisely so that the knowledge would stop mattering; and the **Withdrawn**, the most modified and
  longest-lived, who no longer address humans at all and whom the other two claim to speak for. A human who speaks for a
  Withdrawn Elder wears a white closed-eyed mask of that Elder.
- *Proposed*: Jimjam says a person who claims to have seen two Rounds is a living wonder or a liar (§6.14); the Heirs have
  seen several, could confirm or destroy the Long Count by testimony, and decline to.
- **The missing Heir** [the owner, 2026-12-25, tentatively; from the Sanctum's build, `godot/sanctum`]. The two youngest of the caste
  were born in one week, some twenty years ago, and have suites in the Sanctum that mirror each other. **At nine, one of them
  vanished**, and has not been seen in the eleven years since; the suite is held as if for the next morning. **The other stayed**, and
  is about twenty now, alone of their age. They petitioned too, have been told ever since that it is in hand, and leave a birthday
  present in the empty suite every year. *Proposed*: they go about the Sanctum dressed as a proxy; and the twenty-four proxies of
  the lost child's suite, who all wear its face, went out the same winter to look for it, and have not come back either.
  **Open:** where the child went and why, whether they live, and who outside the Sanctum knows.

**The State** (*proposed throughout*; the owner's brief was "a bureaucratic Chinese-style kingdom")

- **A paper state under a thin caste**, on the Qing pattern: a small ruling caste of another origin over a vast examined human
  bureaucracy, intermarriage forbidden, a caste quarter in every city, the ministries run in the subjects' tongue, the State
  running for a decade without the Elders noticing. Nobody else on Krator governs by paper: the Eternal State keeps the
  census, the land register, a legal code, standard weights and measures, and canals. It is the crater's only running record
  of the present, as the Order of Historians' is of the past, and the two institutions want each other's archives.
- **Not wholly dysfunctional, but perhaps growing more so over the centuries** [the owner, 2026-12-25, tentatively]. *Proposed*, from
  the Sanctum's build: it fails from the top down. What the offices do themselves still works: the land register, the post, the
  water, whatever a ministry may decide. What waits for an Heir waits longer in every generation, because the caste withdraws
  faster than it is born: the Sanctum's book of those withdrawn has 351 names in six hundred years, eleven of them from this
  winter, and the last two births were some twenty years ago.
- **Petitions: the State answers up to a height** [the owner, 2026-12-25, tentatively, unless marked]. Parts of the State are
  responsive (*proposed*: whatever a ministry may decide comes back within the month, granted or refused). What only an Heir may
  grant goes up, and **it was one Heir's office to answer it. That Heir grew erratic, and has only just withdrawn.** Petitions to
  the Heirs are still taken in, numbered and pronounced "heard", and nothing comes back (*proposed*: the office stands empty, and
  nobody below has been told).
  - *Proposed*, as the Sanctum's build shows it: the decline took a generation. The Heir's proxy wrote down first what was said, then
    what must have been meant, and now only that the matter is in hand. Behind the onyx screen of the Hall of Petitions a painted
    figure before a lamp took the Heir's place, at first on the days when they could not sit, and since this winter's first frost
    every day. The petitions nobody had opened were sent up after the Heir to the floor of the Withdrawn, and this winter's fall on
    top of them: some four thousand, in a heap beside the sleeper.
  - **Eleven of those waiting have been answered all the same**, each with a "yes" in the forbidden letters, by the young Heir who
    stayed (the missing Heir, above), who does not hold the office and asked nobody.
  - **Open:** what made the Heir erratic (age, the taint of the Call, the petitions themselves), who answers next, and what the
    ministries do when they find out.
- **Script and paper.** The only **logographic script** on Krator, which any subject dialect can read, and the only paper and
  block printing; Jimjam writes on palm leaf and the Historians in book hand. *Proposed*: the **signs** grew from the
  Ancients' own icons (door figures, drops, flames, the power switch, the document), stylized by a thousand years of brushing until circles became boxes and curves single strokes (the early cut forms read like seal script), each read two ways, the dialect's worn
  word and a **court reading** from the Heirs' English; beside them the **sound-marks**, a syllabary cut down from the signs
  as kana were, for endings, foreign names and everyone who never sat an examination. The Heirs keep the Latin letters,
  which no subject is taught: **the forbidden letters** [the owner, 2026-10-23]. (`lore/tongues-of-krator.html`, the Eternian
  tab.)
- **Tongues** [the owner, 2026-10-23, unless marked]. The **True Heirs speak English**, hardly changed, since they outlive
  forty generations of subjects. The subjects' English has diverged: in the lowlands it is **worn to single syllables
  without tones**, as the spoken Chinese tongues wore down under one script (nasal vowels, homophones said in pairs, measure
  words), and the officials' **Paper speech** is that grammar with court words and **levels for rank**, as Korean and
  Japanese have (*proposed*: an Heir is never asked a question; speakers call themselves *sevã*, servant, and end on
  *milò*, my lord). There are **five or six main dialects**, no more: **capital speech** (the standard), the **Valley
  march** (*proposed*: the salvagers' towns, the most worn, full of salvage cant), the **Outer Wall** (`Hayrant`, from *highland*), which came to sound like
  **Ainu** [the owner, 2026-10-23; expanded 2026-11-27] (no voiced stops, *l > r*, clusters broken, the verb last
  with the person on it; written in sound-marks with small marks for closing consonants, as Ainu is in katakana — **mutually intelligible with the coastal `Hueru-Kuran` of Crookshore and the unconquered `Timpar-Kuran` of the Veiled Mountains**, all three descending from the destroyed arcology **`Kanopi`**, §6.25),
  **Farside**, which took **clicks** and other strange sounds **from over the sea** [the owner, 2026-10-23], from the
  sea-traders' speech on Farport's docks,
  and the **cybernetics tribe's** speech, an **avoidance speech** [the owner, 2026-10-23] so the Ancient systems that still listen for English
  cannot follow it. Many ways were tried; what stuck [the owner]: **compounds with their halves swapped**, the parts kept
  as they were (*comewel*, *byegood*, *placemarket*); the **small command words kept but said in another register**,
  breathy at Carcosa, nasal at Henge (*proposed*: the breath became the imperative); and **old words replaced by new
  compounds, worn down** (*stillstand* > *stilsta*, stop). *Proposed*: Pig Latin and back slang were tried and left
  fossils (*Isneslay*, the Listeners, the machines); the head-first habit of the swaps spread to describing words; *I* is
  never said, but *one*; the commands kept plain and whole as a liturgy, the calling words; they are the *Yusar*, the users
  [the owner's choice of name], and write the forbidden Latin letters, which their computers read. The **dam basins** mostly speak the **northern traders'
  argot**, a mix of capital speech, Jimjam's tongue and Izani, written in **Izani letters with easy, recognisable Eternian
  signs mixed in** [the owner, 2026-10-23] (*proposed*: *Matok*, "market-talk"; Jimjam's numbers, measure words and dates,
  the Empire's road, gold and *da-*, the State's market, paper and toll-gates; the tongues page has its own tab). A sound at least two of
  the three share survives; one only one has is worn away [the owner, 2026-10-23]: no nasal vowels, curled consonants,
  ejectives or trill; clusters broken, every stop followed by a vowel. The State's
  name in the market: *Tẽ-tè*; in Paper speech, *Itènale Setète*.
- **The Valley frontier.** The State quarantines the Valley and licenses its salvage; the Heirs are the only people who can
  reach the capital's relics, and pay for each one. Dalab guards the Valley from the south with Blade and Span (§6.1), the
  State from the north, and the two never meet, because nothing crosses the Valley.
- **The northern frontier: the Yeti Kingdom** [the owner's idea, 2026-10-19]. A very high-altitude, cold-adapted people on the
  Outer Wall above Farside (the Yeti Valley), raiding the lowlands and the coast, in a tense relationship with every kingdom
  round them. *Proposed*: an Ancient work caste for the airless rim; the State answers them the Song way, with a wall, a
  frontier army it distrusts and "winter gifts" that everyone knows are tribute; they see every sail from over the sea first.
  "Abominable Kingdom" is the lowlanders' name; their own is **Khaay Qantïr**, "the High Country", and they are the **Khaayken**, "of the high" [the owner, 2026-10-23: English evolved in a Siberian direction; the tongue and its cut letters on `lore/tongues-of-krator.html`; the land in `biomes/nwouterwall/PLAN.md`]: a High Chief (*Khaay Chiip*) chosen by the council of the clans, the capital by the frozen lake, Leng a held ruin, riding caribou and musk oxen, pycrete halls, and the **Three Gifts**, the arctic root crops of the Thule alternate history the plan follows.
- **The western mountain frontier: the Veiled Mountains and the `Utari-Kuran` complex** [the owner, 2026-11-27 / 2026-11-28; §6.25]. The State's conquered **`Hayrant`** subjects on the Western Outer Wall (`Mirabilis`, `Sheritu`) are only the eastern branch of a three-part cultural and linguistic complex descended from the destroyed arcology **`Kanopi`** (*Canopy*) in the **Veiled Mountains**: the `Hayrant` went east and were subjugated by the Eternians, the **`Hueru-Kuran`** ("Whale-Clans") went west to adapt to pelagic life on megatsunami-battered `Crookshore` (raising whale-, pelican-, and sea-beast nautical totems), and the **`Timpar-Kuran`** ("Timber-Clans") stayed behind in the mist-choked rainforest U-valleys of the Veiled Mountains. While the conquered `Hayrant` translated their shared `Kanopi` Jōmon/Ainu + Pacific-Northwest heritage into semi-arid highland materials — erecting **syncretic "Eternian-head" totem poles** (*sutar-pira* stacking serene closed-eye and veiled ancestor heads in *kaen* terracotta, birch-tarred `fur-larch`, alabaster, celadon, nephrite, and bronze), Censorate-compliant **sleeping-eye formline gables**, katabatic gale-cobble plank roofs, and basalt-mushroom *pu* stilt caches — the unconquered `Timpar-Kuran` remain less "civilized" than either cousin, raising giant red-cypress plank-houses, fierce **open-eyed** formline crests, mortuary poles, and slat-armour. Finding fortified Eternian lowland towns hard nuts to crack, the **`Timpar-Kuran` strongly prefer to ambush Eternian highway and pass caravans** (`Tone <-> Mirabilis`, `Sheritu <-> Fulcrum`, `Farport` approaches), feeding a **thriving illicit trade in captured Eternian goods with their `Hayrant` cousins** that the Censorate continually tries and fails to stamp out. Fulcrum mounts periodic **punitive expeditions** into `Veilpass` and the rainforest valleys to burn plank-halls and fell crest-poles, with **little success controlling them in the long run**; because they are more primitive and less centrally organized than the Yeti (`Khaay Qantïr`), they remain a chronic frontier scourge rather than a peer military threat — yet because all three `Utari-Kuran` tongues are **mutually intelligible**, **if the `Hayrant`, `Timpar-Kuran`, and `Hueru-Kuran` were ever united against the Eternians, the Eternal State would face an existential crisis.**
- **The dam basins** [the owner's idea, 2026-10-19]: an arid domain of bandits camped in the remains of Ancient ships on the
  floors of the drained lakes. *Proposed*: the Ancients ran shipping on the reservoirs; when the dams went every hull
  grounded on a drying floor, an Aral Sea ship graveyard at a hundred times the scale, camps inside listing freighters on
  salt flats, the Free Clans and the Republic to raid across to the south, Jimjam's salvage frontier (§6.14) upstream, and the
  parts the cybernetics tribe needs. Boatmurder (px 494,74), a bandit camp in a pile of boats, stands in the west basin at the east breach's mouth.
- **The cybernetics tribe** [the owner's idea, 2026-10-19]: a ruined-arcology people who retain cybernetics and computers
  though they have lost most other advanced technology. *Proposed*: they are the Forgemasters to this State's mechs,
  despised, indispensable and heretical by definition, because what they know contradicts the court's story of itself; the
  Order courts them and Dalab wants their genomes too; their **core population lives in the ruin of Carcosa** (px 123,482), with **a large segment at Henge** (px 185,405) [the owner, 2026-10-23]; the character
  kit's cybernetic arm mods (`core/charactermodels`) are theirs.
- **Trade** (why the caravans cross the Wall): goods from over the sea under State monopoly, the capital's relics by the
  Valley rule, and a kiln country's wares beside Jimjam's brick: porcelain-grade ceramics, glazed tile, paper, a tea or lacquer
  analogue from the lowlands' flora (§8). Contracts are dated by Jimjam's reckoning like everyone's (§6.14).

**Look** (the owner's reference sets of 2026-10-19; the rules are *proposed*)

- **Gothic remixed with Art Deco, Soviet monumental and the faceted cubist head.** Deco is what masons produce when they
  copy a machine civilization by hand, so a court that has spent a thousand years imitating the Ancients' Cyclopean
  Modernism (§4) in materials it can work arrives at it; Gothic supplies the pointed arch, the vertical pier, tracery and
  the gallery; the Soviets the scale and the metal figure. Never Warhammer: no skulls, no buttress forests, no grime, no rust,
  no weapons in the statues' hands; flat pale fields with the metal as the one accent.
- **The master mass is the stepped pier bundle** (Grundtvig's Church, Hallgrímskirkja): piers stepping up in organ-pipe ranks
  to a spire, the hand-built descendant of the Ancients' corn-cob and setback towers; the ministries' towers are copper-ribbed
  setbacks (Bullocks Wilshire). **Openings:** bundled lancets and the **oculus**, a ring window over every door.
- **Solid, not paper** [the owner]: in the court the bronze tracery holds thin **alabaster or onyx** lights, which glow when a
  cyan strip is lit behind them; where a wall must breathe, a pierced bronze screen. **The tracery's origin:** nobody can make
  the Ancients' blue glass, so where a glass wall went the Heirs filled the opening with a bronze grid of small panes, as
  Earth's Gothic did.
- **Seats of power are Ancient buildings kept, not patched** [the owner]: the only maintained Ancient buildings on Krator,
  cyan strips alive where the Machine Talkers have woken a circuit. **The ministries build new in pale brick round Ancient parts
  set in as structural relics** (a hull's prow as an apse, a turbine casing as a gate), and a revived Ancient **pneumatic-tube
  network** carries the State's paper between them. **The Clock**: an Ancient automaton facade bridging a street (the Anker
  clock), ancestor figures parading on the hour, running since before the Flood on the Ancients' hours: a second running count
  beside Jimjam's Long Count, and they may not agree. It records **only the sun and Krator's own system** (the giant, Krator
  and its moons); **the planets are left out** (the owner, 2026-10-27), so it is silent on the Wanderer (§6.14).
- **Statuary everywhere** [the owner: the Elders have a strong proclivity to ancestor worship; giant statues, especially faces
  and heads, are common ornamentation]. Rules: closed eyes are the dead, open eyes the living, and the city is mostly closed
  eyes; a statue's metal is the ancestor's rank, gold, silver, bronze, gunmetal, stone for humans' ancestors; an Heir is
  carved at withdrawal, not death; some heads in the galleries are veiled, and the Heirs know whose; faceted heads and standing
  figures crown the pier tops in their niches; the ancestors' faces are carved where the water falls, at the two dam breaches
  and in the Farside gorge, spillways through the mouths (the hydraulics and the cult in one structure); a civic door is held
  up by an ancestor with arms spread; in the towns a terracotta or lead mask of the household's dead hangs over every door.
- **The talking heads:** the Ancients' buildings had terminals with faces, and the Machine Talkers can wake some. A
  petitioner does not see an Elder; they address a bronze face on a wall, and sometimes it answers, in a voice from elsewhere
  in the complex, or in one not quite the Elder's. Some answer deranged.
- **Roofs** of glazed **celadon tile** on steep roofs and ribbed domes (Lechner's Zsolnay green), fired in the same kiln country
  as Jimjam's brick; on the court's own pavilions the tile becomes metal fish-scale shingle (Goff), gold, bronze or
  gunmetal, so the Heirs' roofs are their skin.
- **Brick fired pale**, buff and cream, used in vertical piers, so the State reads as Jimjam's sibling with a different
  grammar: Jimjam's red and yellow brick, white marble trim, domes, staged spires and chimneys stay Jimjam's. A traveller knows
  which side of the Cut they are on by whether the city points up or domes over.
- **Tiers:** court: Ancient hosts kept, bronze tracery and alabaster, metal colossi, metal-scale roofs. Ministries and the
  rich: pale brick and dark stone, Deco stepping and fluting, verdigris bands, figures in niches, celadon tile, bronze doors
  with a face. Common: a **canal town** of white lime and grey tile with cast **pattern block** (Lloyd Wright's textile block:
  geometric, never glyphic, or it reads Mesoamerican and walks into Voth), stepped parapets, shutters, a mask over every door.
  Poor: silt brick and reed, a painted face where the mask would be. The dark mechanical-organic look of the owner's Shibuya
  reference is the cybernetics tribe's, the same forms gone black and grown over.
- **Hydraulics:** canals, reservoirs and spillways on the Khmer pattern for the ministries' works.
- **Costume** (silhouette first, §5): the **halo** of small discs, each an ancestor's face in its metal, a portable shrine
  that counts a lineage across a hall; the **white closed-eyed mask** worn by a human proxy; the **visor**, an Ancient device
  worn to Call, which also hides the eyes, because the eyes are where the taint shows first, so a visor worn in company is a
  quiet confession; the **circuit-maze brocade**, the Ancients' circuit board as textile, carrying rank as Mandarin squares
  did (more turns, higher office); faces woven into the court's robes. Palette by caste: the Heirs in **celadon and teal with
  bronze-orange embroidery**; the human ministers in the State's **black**, the maze in white or gold, the closed-eyed gold face as
  the badge of office; the commons in undyed cloth and celadon; quilted white with silver in the north. No red (the
  Republic's and Jimjam's) and no sun rays (Iziz's and Voth's): the disc halo instead.
- **Sign and colours** [the owner, 2026-10-19]: **a gold face with its eyes closed, on black, with green highlights**; the
  culture kit's colours are black, gold and green. Gold on black is also the Pirate Emperors' field (§6.2, the Hooked Sun);
  the closed-eyed face and the green tell them apart at a distance. The bronze ring stays an architectural motif (the oculus,
  the Ancients' building band), not the emblem.
- **The rule it gives §7** [the owner, 2026-10-19]: every people on Krator that differs from the human baseline is an Ancient
  lineage or was warped by the Cataclysm, and in the north-west the two can be hard to tell apart.

### 6.20 The Lizardmen (the Rift floor)

[the owner, 2026-10-15 and 2026-10-16, with `kits/lizardmen/DESIGN.md` (the design agreed with the owner); the tunnel wars
2026-10-23; unless marked *proposed*]

- **Who they are.** The reptilian people of the **deep Rift floor**, the most alien people on Krator. No one knows where
  they came from. Some suppose the Ancients warped the human form into them, as Dalab's genepriests made the four-armed
  Giants; the Monks of History hold contradictory accounts of their origin, but **place them on Krator just after, or even
  during, the Cataclysm**.
- **Universally hostile.** They **never trade or treat**. They are nearly silent, even among themselves, except for the
  hiss they make when they charge. They **take no captives**: the dead of both sides are butchered like animals (the bone
  hall's stock: hides for roofs, bone for building). Captives would be pointless anyway: their kin always know where they
  are, and as slaves they are listless.
- **Where.** The Rift floor east of the great lake's basin: the "Lizardmen" region on the scale model (px ~293-610 by
  1087-1345), round the Rift's terminal seas. On the model: **Basilisk**, the capital (city, px 493,1266, at the trough's deepest,
  -2,600 m; called Sauropolis until the owner renamed it, 2026-11-17), the villages **Komodo** (593,1287), **Gila** (381,1155) and **Tuatara** (546,1224),
  and **Iguana**, the granary town on the Pile's plateau (the owner, 2026-11-17: "the cube plateau village will be called iguana";
  *proposed* 5.1 px 713,1569); and **Skink**, the salt village on the country's richest rock salt beside a salt lake north
  of the Pile's plateau, ~1,500, between Iguana and Gila (the owner, 2026-11-17: "this will be the village of Skink";
  *proposed* 5.1 px 691,1521; `settlements/skink/PLAN.md`). These are old-canvas pixels: 5.1 is +272,+330 (`core/simulation/PLAN-LIZARDMEN.md`). Too high for them to go
  comfortably: the rift rim, which is why the Tungangs and Dalab hold out there (§6.1). **The Pile**, the Ancients' hub in the
  Rift and the reward for whoever braves the Lizardmen (§4), lies deep in their country.
- **The reliquaries.** They build great **cyclopean reliquaries** (the Xanadui call them temples), store strange
  constructions in them, and otherwise leave them alone. The Monks' sages sense **recursive distortions of spacetime**
  coming from them, growing stronger over the centuries, to an unknown end.
- **The great invasion, about 800 years ago** [the owner, 2026-12-27, 2026-12-30]. They came up out of the Rift, broke the Kingdom of Gihon
  and killed its kings; Gihon's people took refuge in Strongbow. The kingdom of Erewhon, the eight Orders that would become the Prismarchy and the Black Ninth turned
  them back together, with the History Monks' help from the north; the Sultanate, Qiblai and the Monks' title to Oidong all
  date from it (§6.13).
- **Rishtowar VII's expedition, about 400 years ago.** The Sultan of Xanadu's army, with hired Yuni riflemen and shielded
  Izani auxiliaries, found a large village laid out as a spiral round a central hall, with egg nurseries beside bloated,
  sickly-looking Lizardmen. As the Lizardmen were killed, the vanguard felt premonitions of fear, longing and stranger
  things. The army breached an isolated reliquary: vast, dusty chambers like a tomb. **At that every Lizardman in the Rift
  rose in fury.** Falling back, the army found the village held by a frenzied army that seemed to have appeared overnight.
  The army was destroyed and Rishtowar killed. The eastern Rift floor was not won back for 200 years, when his
  great-great-great-grandson took it with ex-Izani legionaries. **Today Xanadu's vigilance is waning**, and raids reach as
  far as the Vale, for livestock, tools and valuables (§6.13).
- **Who watches them** [the owner, 2026-11-23]: **the Order of the Flashing Eye**, the crimson monastery of Qiblai's council
  (§6.13), whose monks are scouts monitoring the Lizardmen's movements in the Rift, from their head house on the east volcano
  of Erewhon's lake, over the Rift (`settlements/flashing-eye`). *Proposed*: what they see goes up the council's mirror line,
  which the Order keeps, the same day.
- **The tunnel wars** [the owner, 2026-10-23]. The Ancients' Rift line once ran the length of the Rift, worked by the
  crews who became the Tungangs (§6.1). When the Lizardmen came, the Tungangs east of Chimes were wiped out in **vicious
  tunnel wars**; the survivors fled west and up onto the fells, and many Fellgangs descend from them. One loj did hold out: **Loj Nahn**
  (Cube was the Line's ninth station: the owner, 2026-11-11), sealed into the upper levels of **the Pile**, about a thousand people farming its terraces among the Lizardmen, who
  attack its night parties but have never pressed it further (§6.1). Tungang and Fellgang agree that the only thing worse than a Labber is a Lizard.
- **What everyone can see** [the owner, 2026-10-23]: the Lizardmen **try to use Ancient relics**, fumblingly, in bizarre
  and esoteric ways no human would think of: the strange constructions in the reliquaries are made of them. And they
  **hate being confined in linear time**: to them it is, in a word, **disgusting**. That disgust shows as nothing but
  their **hostility** to everything that lives in it (the owner: there is no better way to express it).
- **The exchange: the author's secret** [the owner, 2026-10-23]. **Never spelled out to the player; told only by
  implication.** The Tungang sagas remember wailing and screaming in the Pile, then the Lizardmen, and no Ancient bodies
  (§6.1). A Historian who learned that might wonder whether the Ancients were somehow transmogrified into the Lizardmen.
  **They were not, in any way: the Lizardmen are alien.** What happened, as near as the lore goes: **at the moment the
  Lizardmen were shifted into our space-time, the Ancient inhabitants were shifted onto the Coil.** An exchange. And in
  it the Lizardmen **took something from humanity**: something like a **base or essential quality**, and a
  **semi-intuitive knowledge of the world**. That is why they reach for the Ancients' relics at all, and why they handle
  them like someone half-remembering a dream. **What they took is the very thing they call the Lie** (the owner, 2026-10-23), the contamination that came with the
  fracture.
  - *Proposed* ways to let it show, never to say it: the Pile's sealed rooms empty of bodies but not of belongings, meals
    left half-eaten; the relics in the reliquaries set to uses that almost make sense; the Interpreters who know humanity's
    future as their past; the turned stelae whose meaning "changed retroactively"; their hostility to all that lives in linear time; and their unwillingness to press Loj Nahn in the Pile's upper levels, where the exchange happened. A
    Historian's speculation, voiced in game, is as far as any text goes, and it is wrong.
- **What they are, behind the tales** (the design's own lore; out of universe, the Ophidians of *Secret Histories*, smaller
  and less powerful):
  - **The Coil.** They live time as a spiral in which events recur, cause can follow memory, and some of them know
    humanity's future as their past.
  - **The Cataclysm was their phase inversion**: the calamity that frayed physics and brought them to Krator is the
    fracture of their Coil. **The Lie** came with it: before, they could not assert what they knew to be false, and they
    regard the ability as a contamination. **The reliquaries are an attempt to mend the Coil, or to force Krator onto
    it.** What that would mean for life that lives linearly is unknown, and probably nothing humans could survive.
  - **A diminished remnant** of an older, greater order: the villages are modest, the reliquaries of that older scale.
  - **Pathogenic rebirth.** The offspring is genetically identical to its parent and keeps its memories, but may be reborn
    into another caste. So the "sickly" Lizardmen by the eggs were hosts mid-transfer (the nest hall's hospice and nursery
    are one room), their kin can track their dead, and the army that "appeared overnight" acted on what it already
    remembered.
  - **The same mind keeps a building for centuries** in successive bodies: their style never drifts, repairs are
    invisible, a reed hall is as precise as a stone one.
  - **Silence**: their speech is tonal hissing, partly not acoustic; the higher castes speak by projected thought.
  - **No warlord.** Travellers tell of a warlord who recently united them: a garbled account (the owner, 2026-10-23) of
    the Interpreters acting in concert, as one mind remembering what all the others will do.
  - **No clothing**: jewellery, ritual ornaments, headdresses, equipment and armour.
- **Six castes**, each 1.25 times the height of the one below (the roles are *proposed*, `kits/lizardmen/DESIGN.md` §3):
  **Tenders** (1.22 m: the nest hall, scribes and carvers, lacquer), **Makers** (1.53 m: bronze, reed and bone),
  **Drovers** (1.92 m: farms, herds, hauling), **Line warriors** (2.41 m), **Interpreters** (3.03 m: seers and
  strategists, spiral pupils, the highest caste) and **Bulwarks** (3.80 m: shock troops and heavy labour). Caste is set at
  rebirth and can change between incarnations; the highest caste is deliberately not the largest: rank is a phase you
  pass through.
- **How they build** (`kits/lizardmen`): the **squared spiral** (the Shang *leiwen*) at every scale, from the village
  winding in to its nest hall to the chambers of one building, each 1.25 times the last and turned at 75° or 105°; ribs,
  horns and tusks outside the skin, of bone, reed and cane; baked brick, polygonal masonry and near-blank monolithic stone
  for the reliquaries; bronze, never iron; black and oxblood lacquer; walls that lean wrong; triangular doors sized by
  caste, nested on the shared buildings; odd counts; one deliberate flaw in every band (the Lie); no banners, drums or
  signal fires. Models: Shang and Zhou bronzes, oracle bones, Mohenjo-daro; **not** the reptilian Aztec (no stepped
  pyramids, feathered serpents, gold or jade).
- **Writing.** A spiral script, pictographic and phonetic at once, read inward and outward with different meanings; a
  repeated glyph is a recurring event; five base glyphs (serpent, memory, node, Coil, fracture). No human can read it.
  Some stelae are turned to face the ground or wrapped in matting: texts whose meaning "changed retroactively".
- **The Goldclaws** (BF-13; Travis, 2026-12-14; `kits/lizardmen/PLAN-GOLDCLAWS.md`). The one Lizardman force the Sultanate
  has a name for: a detachment of 56 to 88, sent from Komodo, that lies up in a ravine below sea level and strikes the
  bullion trains on the lower half of the road from Strongwall's assay down to Gihon. The Xanadui call them *Ghol-Kalos*,
  the Goldclaws, and joke that they are "the Five-Fifths", since the Sultan takes only one. Their leader is **the Recurrent
  Interdictor**, an Interpreter reborn into the same mind each time it is killed, known by a bronze gorget with one leiwen
  tooth missing (its Lie). The gold is never ornament: it is denial (bullion that would buy the north's iron and powder),
  and each season it goes up a spur of the Coil to the east reliquary, drawn into wire and beaten into leaf. Break them and
  Komodo sends them again within a month, on another site, unless it cannot spare the castes, the trains stop paying, or a
  punitive expedition stands at its gates; break them twice in a season and they come back larger, hunting the escort
  that did it. They take no captives, keep no toll and light no fires.

### 6.21 The Talovolci (the tall folk; the Cloud Giants; once called the Crag Men)

[the owner, 2026-10-23, unless marked *proposed*]

- **Who they are.** A race of **two-armed giants**, a third to a half again as tall as an ordinary person (about 2.3 to
  2.6 m), sometimes called **the Cloud Giants**, though their land runs well outside the cloud forest. The lowlands' old
  name for them, **the Crag Men**, is going out of use; the scale model's political region still carries it (px ~402-751
  by 592-833, ~147,000 km²: the southern highlands' cloud forest and paramo, godstep valley, the walls above the Bowl and
  the south-western bay). They are **not** green-skinned and have only two arms: those are Dalab's enhancements, not theirs. They tend to have
  **black hair and bluish-white skin** (the owner, 2026-10-23).
  *Proposed*, by Krator's rule (§7): an Ancient lineage, made for a place or a task, like every people that differs from
  the human baseline.
- **How they live.** A **sedentary gathering and farming** people: mostly **small villages and hamlets**, and at least one
  **medium-sized ceremonial settlement**. **Daridel** is it, **moved into the cloud forest** (the owner, 2026-10-23): on
  the model now at **px 528,687**, ~1.5 km up in the southern highlands' cloud belt, ~4,000 mm, mean +18 °C (it stood on
  dry steppe in godstep valley, px 608,798).
- **The spiral** [the owner, 2026-10-23]: they **revere the spiral** of their country (`biomes/shighlands`: every plant
  grows in a spiral and every spiral turns the same way, but for the rare mirror-handed tree). *Proposed*: a spiral opens
  and closes every inscription, turning the forest's way; a mirror-handed spiral is an omen and a mirror-handed tree is
  never felled; the ceremonial place is a *Spirladunon*, a spiral-fort climbing a height.
- **Gaulish.** Their language and their civilization lean toward **Gaulish and the ancient Celts**. *Proposed*: roundhouses
  under deep thatch and timber-laced stone walls (the *murus gallicus*) round the villages; sacred groves and enclosures
  for the ceremonial settlement; torcs, brooches, checked and striped wool in weld-yellow, woad-blue and madder-red; a
  learned order who keep the laws, the genealogies and the calendar by heart; feasting halls, champion's portions and
  boasting; the names in *-rix* (king) and the places in *-dunon* (a fort, from English *town*), *-magos* (a field) and
  *-nemeton* (a sacred grove). **The name**: **Talovolci**, "the tall folk" (the owner, 2026-10-23): *tall* > *talos*, *folk* > *volcos*; one of them is a *talovolcos*. (*Gedorix*, "giant-kings", was the working name.) The tongue and its stave letters: `lore/tongues-of-krator.html`, the Talovolci tab.
- **Under the Empire** [the owner, 2026-10-23]. They were **de jure part of the Empire of Iziz**, but the hand was light:
  their most valuable resource was **people**, and many were recruited into **the Legion**. The legionaries brought home
  **Izani loanwords and innovations** (*proposed*: *Emparos*, the Empire, from Izani *Empar*; *comandaros*, an officer, from
  *kmandar*), and influenced their people to become **more martial and more sedentary**. Since the Empire fell they are
  **de facto independent**, and the Empire leaves them alone, because a fair number still come to join the Legion.
- **Dalab's raids.** They remember **the raids of Dalab's skinchangers**, who came among them disguised, **kidnapped
  their people for their genes**, and from those stolen bloodlines made **Dalab's own four-armed, green-skinned Giants**
  (§6.1): Dalab had other sources for its tall genes, but theirs were the most potent. It is the oldest grievance in
  their songs; and Dalab does the same to every new people it meets (§6.1).
- **The Free Giants, the Vrivolci** ("free folk", the owner's name, 2026-10-23). They have **mixed feelings about the Free
  Giants of Giant Country** (§6.17), the Giants who escaped Dalab: kin by blood, but a **Dalabi perversion** of their people. The Free Giants, lacking any identity of their
  own, **imitate the Talovolci's customs and look** (their Gaulish dress in `core/charactermodels`: weld-yellow and woad, the
  torc), which the Talovolci find flattering, galling or pitiable by turns. The Vrivolci **speak Dalab's low tongue** (§6.1), the
  peasants' creole they grew up with, with an **enthusiastic, even desperate adoption of Talovolci words** (*Wi Vrivolci, no
  Labgedoi!*, "we are Free Folk, not Dalab's Giants!").


### 6.22 The Frogmen (the south-western highlands)

[the owner, 2026-10-27]

- **Where.** The **south-western highlands**.
- **Character.** Known for an **enthusiastic yet disorganized martial character**.
- **Politics.** At present **vassals or clients of Dalab** (§6.1), but that could change.
- **Look** (the character kit's test head, `core/charactermodels` `mod_head_frog`, `NONHUMAN.md`): a frog's broad, flat
  head on a human body; big eyes on the top of the head, gold by default; webbed hands with pads at the fingertips.
  Their skin is green, brown, red-brown or cream, often marked in a poison dart frog's spots, bands or marbling (marks
  may be black), with a pale throat and belly.


### 6.23 The Shumari (the highland plateau of Shumar)

[the owner, 2026-11-07, unless marked *proposed*]

- **Origins and lost lakeshore domain.** The **Shumari** (*Šumārum* / *Šumaru-šu*) are believed to descend from their near-cousins, the ruin-dwelling **Nazari**, as they fanned out into the countryside after the Cataclysm. Much has been lost to the mists of pre-recorded history, but it is known that their territory was once much more extensive: **Driyan** (formerly **'Doriyan'**, Shumari *Dōriyan*) and other cities on the south-west basin lakeshore were once theirs before the Chichani came.
- **The Chichani wars and the Mamluk inversion.** Many wars were fought against the Chichani; to hold the lakeshore, the Shumari augmented their numbers with slave-soldiers purchased from **Nazar**, **Dalab**, and the other lakeshore nations that would eventually be subsumed into Voth. This was not enough, and after centuries of fighting, the Shumari were relegated to a last highland refuge — the continental-to-subarctic plateau of **Shumar** (`rmw5s3ktxgv0d`, rising from `+2,790 m` along the NW rim above Tallhouse to `+4,380 m` along the SE ramp into Godthrone) — which they found far easier to defend against the Chichani. By this point, the slave-soldiers (*Šubārum* / **Šubaru-šu**) had evolved into a **Mamluk-like military and administrative caste** almost as large as the native Shumari, which eventually subsumed the rest of their society; the position of slave was essentially inverted as this caste became the true ruling class.
- **The Ordeal (*Urudīru* / *ʾUrdīlum*) and open recruitment.** Slavery as it was no longer exists, but its legacy endures: families seeking their children to advance may submit their sons to be drafted into the soldiery, where they start at the bottom of the hierarchy (the cadet-caste, marked by **-ko**), subjected to a brutal high-altitude training process (**the Ordeal**, *Urudīru*) that not all survive, and in time may rise as far as their ability takes them. This offer extends to outsiders as well: after the Vothic conquest of Nazar, many escaped **Nazari** slaves fled up to the plateau, and the braver and stronger among them submitted to the Ordeal and in time earned their place among the ruling Sword-Caste (**-šu**). While most escaped Giants prefer the refuge of **Tallwalls** in **Greenstep**, not a few **Free Giants** (*Vrivolci*, Shumari *Gēdu-šu*) are found among the Shumari these days either.
- **Language and script** (`lore/tongues-of-krator.html`, the Shumari tab). Their language is English evolved to sound like **Akkadian and Japanese**: it shares the Proto-Nazari / Zeijani emphatic consonants (*ṣ, ṭ, q*), *š* for *th*, *p/b* for *f/v*, long vowels, and old Akkadian mimation (*-um / -im*, worn in spoken Shumari to the Japanese-style moraic nasal *-n*), reshaped in the polyglot Mamluk barracks by broken consonant clusters (*suṭāru* "star", *suṭurōn* "strong", *urudīru* "ordeal", *gurudun* "gold"), *l > r*, geminate stops (*šippu*, *kattu*), and strict verb-final syntax. **Reference to caste is part of the grammar**: every animate noun, pronoun, and finite verb must mark one of the four caste registers — **Sword-Caste** (*-šu* / verb *-maṣu*, *-šaru*), **Hearth-Commons** (*-ra* / verb *-baru*, humble *-ṣabu*), **Ordeal-Cadet** (*-ko* / verb *-ṭiru*), or **Outlander** (*-no* / verb *-naru*). They use an **invented 28-letter Blade-and-Hook Alphabet** (*Šumaru-kattu*) of katakana- and Daedric-like blade stems, gold breath-thorns (*ḫa-ṭōnu*), and crimson caste-bars that was one of the parent influences on the **Vothic alphabet** when the Chichani conquered Doriyan (*Driyan*).


### 6.24 The Kimr (the Labyrinth; the Hall of Heroes)

[the owner, 2026-11-09 and 2026-11-11, where marked, with the owner's answers to the first draft (2026-11-11, second round);
everything else *proposed*, 2026-11-11; what is still open is at the end of the section. The land: `biomes/labyrinth/PLAN.md`; the Hall: `biomes/labyrinth/PLAN-GATE.md`; the tongue:
`lore/kimr-tongue.md`; the look: `biomes/labyrinth/KIMR.md`.]

- **Who they are** [the owner]. The native people of **the Labyrinth**, the canyon maze in the SW Glaciated Dome that the Historians
  read as an Ancient preserve of Earth's Ice Age megafauna, grown huge. They descend from the people of the ruined arcology at its
  eastern mouth, **the Hall of Heroes**, where they now bury their dead. They live in small **raised pueblos** (Zuni and Hopi), each
  a fortress on a rock or a plinth against the rampaging herds, entered by ladders pulled up at night, and they **use every part of
  every animal**. **Conan-the-barbarian types**, culturally obsessed with the idea that one can **draw strength, bravery or other
  qualities from the honoured dead**, animal and human. **Their art: southwestern meets Cimmerian.**
- **The Hall's war** [the owner, 2026-11-11]. **The Ancients are among the Kimr's ancestors.** In the Cataclysm the Hall of Heroes
  (then the preserve's arcology) was notable for **a united effort by its whole population to defeat an Enemy the Kimr now call the
  Dark Spirit** (*y Sbirid Darg*). **They won, but the arcology was ruined in the process**: the Hall's broken cells and fallen decks
  are the scars of that war, and the Hall is named for those who fought it. *Proposed*: the Tellings of the war are the oldest and
  the most sung; they say the Dark Spirit came "out of the Boss's things" and was fought room by room down the columns, and that
  the survivors walked down into the Range and became the Kimr. What the Dark Spirit was, no Kimr knows, and the Tellings disagree.
- **The keepers.** They call themselves **Kimr**, from *keeper* [the owner, 2026-11-11] (*keepers* > *kipr* > *Kimr*: `lore/kimr-tongue.md` section 3),
  for their ancestors were the preserve's staff and the town round them, who kept its beasts. They hold that they were set to keep
  the Range (*y Reinj*, the Labyrinth) by **the Boss** (*y Bos*), the preserve's owner, who was never at the Hall, and who will come
  back one day to **count the herd** (*y Kawnt*, the Count). This is the root of their law [the owner, 2026-11-11: keep it]:
  - **every part of every animal is used**, because the Boss will ask for an account of every beast, and a wasted one cannot be
    accounted for;
  - **the herds are counted** every spring from the Lookout (*Lwgawd*), and the tallies are painted on its walls, a thousand years of
    rows;
  - **the Aurochs is the Boss's own beast**, and the only one they hunt only in rites.

  The Boss is not an ancestor, unlike the Hall's own Ancients, and has no mask: no one may make his face. Whether the Boss will be
  pleased with the count, and whether he knows about the Dark Spirit, is the Kimr's oldest argument.
- **How they look.** *Proposed*: baseline humans (no Ancient lineage of their own: §7's rule leaves them unmarked unless the owner
  says otherwise), big-framed and heavy from a meat diet: ruddy brown skin weathered dark, black or dark brown hair worn long and
  bound with bone and sinew, light grey or blue eyes common in some clans (the "keepers' eyes"). Warriors are scarred on purpose:
  a scar for every taking (below), cut and rubbed with ochre.

**Virtue-taking (*teig*): what the dead give, and how it is taken**

- **The doctrine.** Every creature holds its virtues in its body after death, until someone takes them. A virtue passes into the one
  who **wears** part of it, **eats** part of it, **paints** with what is made from it, or **carries** part of it as a charm. Their
  grammar marks it (`lore/kimr-tongue.md` section 4, "the taking mutation"): *Twsgr* is a tusker; *Dwsgr* is its toughness, held by a
  person, and the person who holds it.
- **What each animal gives:**

  | The animal (Kimr) | The virtue (taken form) | How it is taken |
  |---|---|---|
  | **The great Aurochs** (*Awrog*) | **kingship** (*Hawrog*): the right to lead in war and to be obeyed | only in the rite hunt (below): its horns on the helm, its heart eaten by the one who struck the killing blow, its hide the mantle, its skull on a pole on the Hall's causeways |
  | **The pachyderms**, the tuskers (*Twsgr*: gomphotheres, shovel-tuskers, deinotheres, stegodons) | **toughness** (*Dwsgr*): the hide's | **worn**: tusker-hide cuirasses and kilts, layered, the line warriors' armour; tusk-ivory for spear blades and the greatsword |
  | **The mammoth** (*Mamth*) | **endurance and memory** (*Famth*) | **worn**: mammoth wool woven into the elders' robes and the masks' ruffs; the Tellers chew a sliver of its ivory before a long recital |
  | **The woolly rhino** (*Rhainw*) | **the charge** (*Rainw*) | **worn**: its horn on the brow of the shock warriors' helms |
  | **The sabre-tooth** (*Semr*) | **ferocity** (*Hemr*) | **eaten and carried**: its heart eaten raw by its killer; its canines as daggers; its skull as a helm. Those who hold Hemr are the **Hemr**, berserks, who fight in front |
  | **The ground sloth** (*Lloth*) | **the grip, and patience** (*Loth*) | **carried**: claw charms on climbers and on the women and men who work the ladders and the walls; its fat for the lamps of long vigils |
  | **The glyptodont** (*Glib*) | **guarding** (*Lib*) | **given to the house**: its shells roof the round rooms and cover the cisterns; its osteoderms are sewn into scale shields; its tail club is a mace. A house under a shell is guarded |
  | **The giant elk** (*Elg*) | **swiftness and pride** (*Helg*) | **worn**: antler crowns on scouts and runners; its marrow eaten before a race |
  | **The dire wolf** (*Dair*) | **the pack's faith**, loyalty (*Ddair*) | **eaten together**: sworn brothers and sisters share one wolf's heart; its teeth as necklaces, one for each bond |
  | **The short-faced bear** (*Ber*) | **boldness**, and **greed** (*Fer*) | **painted**: a bear-fat paint on the face before a raid. It is a doubtful virtue: the bear robs the sabre-tooth of its kills, and "Ber's way" is to take what others killed |
  | **The Two-Snout** (*Twsnawd*, said only at funerals; *Llefr*, "the Clever One", in daily speech) | **cunning** (*Dwsnawd*): **the forbidden taking** | almost never. A Two-Snout's skull is never taken, its heart never eaten. A very few scouts and the Bogi dancers (below) wear a strip of its hide, and are trusted by no one after. *Na teig Dwsnawd*, "do not take the Two-Snout's cunning", is the proverb for *do not be too clever* |

- **The rules of taking.**
  - **Only from your own kill, or a gift.** A virtue taken from another's kill is stolen ("Ber's way"), and a stolen virtue is held to
    rot in the thief.
  - **Every taking binds** (*proposed*, after the Irish *geis*): each virtue lays a **nogo** (taboo) on its holder. One who holds
    Dwsgr may not turn from a charge; one who holds Hemr may not eat where others can see; one who holds Helg may not ride or be
    carried; the Hawrog may not refuse a challenge to the horns. A broken nogo spills the virtue, and the taken name is cut from the
    person's name.
  - **A name is a list of deeds.** Each virtue taken is added to the holder's name (`lore/kimr-tongue.md` section 5): *Darg Dwsgr
    Ddair*. A scar, rubbed with ochre, is cut for each; a stranger's life can be read from their name and their arms.
  - **Never from people.** The Kimr do not take trophies or virtues from human enemies: only the beasts and their own kin give. A
    foe's body is left whole, which their enemies find stranger than any mutilation.
- **The human dead give too.** A dead Kimr's virtues go to their kin by what they leave: a warrior's tusker cuirass to the child who
  carries their name, an elder's robe to the one who keeps their house. The greatest of the dead give to everyone: they become
  **heroes** (*Hirw*), and are carried in masks.

**The heroes (*Hirw*): the ancestor-embodiment cult**

- **What a Hirw is.** A **hero of the dead, carried by the living in a mask**, after the Hopi and Zuni *katsina*: when a dancer puts on a
  hero's mask, the dancer **is** the hero for as long as the mask is on, and speaks with the hero's voice and authority. The heroes
  are always **"they"** (*ddei*), even one: a hero lives on in all who carry them (*Na dai Hirw: kari wi ddei*, "heroes do not die: we
  carry them"). Not Dhelv's spirits (`kits/zeijani/PLAN.md` 6.2): every Kimr mask is a person who lived.
- **Women carry them; men wear them** [the owner, 2026-11-11]. The heroes live in **women's keeping**: women carry the masks between
  the Hall and the villages, keep them, feed them and speak for them between the dances, and the proverb's *we* who carry the
  heroes is the women. **Men wear them in the ceremonies**: a man puts the mask on only for the dance, and gives it back to the
  woman who carries it when the dance is done. *Proposed*: a mask travels as a **hide bundle** on a carrier's back, wrapped like a
  child; a man who keeps a mask overnight has stolen it. **Households are matrilineal** [the owner, 2026-11-11]: the rooms, the
  clan and the masks a house carries pass from mother to daughter, and a husband moves into his wife's house. The other offices
  of the society (Tellers, Painters, clowns) are filled by **women and men both** [the owner, 2026-11-11].
- **How a hero is made.** *Proposed*:
  1. **The drying.** A dead Kimr of note lies a year in the Hall (below), and the deeds are gathered from the living.
  2. **The Telling** (*telyn*). At the next Go Awd (the year below), the **Teller** recites the life before the masked society, name by
     name, every taking and every nogo kept. Anyone may speak against a deed.
  3. **The judgement.** If the society's head, the **Mask-keeper**, accepts the Telling, a mask is made: its face painted with the
     hero's sign, its crown carrying the hero's takings (Aurochs horn for a Hawrog, tusks for Dwsgr, sabre canines for Hemr, antler
     for Helg), and **one finger bone of the hero sewn into its brow**. From then the dead person is *Hirw* before the name, keeps
     every taken name, and has a doll (below).

  Most of the dead are not made heroes. They are the **honoured dead** (*Onr*), at rest in the Hall. The dead who are neither buried
  in the Hall nor carried (the drowned, the lost, those killed by a Two-Snout and not recovered) are **ghosts** (*Gosd*), and walk.
- **The First Keepers: the Ancients carried** [the owner, 2026-11-11: the Ancients are among the ancestors]. The oldest heroes are the
  Hall's own Ancients, who fought the Dark Spirit and came down out of the ruin. *Proposed*: their masks have no small names, only
  their old job titles: **the Ranger** (*y Reinjr*, the hunt's mask), **the Warden** (*y Wordn*, the law's mask: judges disputes at
  the dances), **the Vet** (*y Fed*, the healer's mask, with a horn of salve and a bone knife), **the Counter** (*y Kawntr*, who opens
  the Count every spring and carries a tally staff), and behind them a long line of the war's dead known only by what they did in
  it (*the One Who Held the Stair*, *the Ones Who Shut the Door*). They dance first and last at every festival, and their masks are
  the plainest: white, with the turquoise the Kimr keep for the Ancients' things, and alone of all masks a scrap of the Hall's white
  metal, which is theirs (`biomes/labyrinth/KIMR.md`).
- **The masked society: the People of the Hall** (*Pibl y Hol*). *Proposed* offices:
  - **The Mask-keeper** (*Kimr Masg*): the society's head, always a woman (the women carry the heroes), who keeps the masks in the
    Hall between seasons, judges the Tellings and names the wearers. The same word as the people's own name: the keeper of keepers.
  - **The Carriers** (*karir*, women): each keeps one or more heroes' masks, carries them on the funeral road at Kwm In and Go Awd,
    and hands the mask to its wearer at the dance.
  - **The Tellers** (*telr*): the memory of the deeds, the names and the nogo. Each knows the Tellings of a clan by heart.
  - **The Painters**: who make and renew the masks, the dolls and the hero signs on the niches, and grind the colours from bone,
    blood, fat, ochre and kaolin.
  - **The Wearers** (*werr*, men): the dancers who wear the heroes in the ceremonies. A wearer usually wears a hero of his own clan
    and is chosen by the Mask-keeper for a likeness of deeds: a young warrior who has taken Hemr may be given a Hemr hero to wear. A
    woman hero is worn by a man too, as the Hopi men dance the women katsinas.
  - **The Clowns** (*llawn*, "the full ones"): sacred clowns drunk on melon beer, after the Hopi *koyemsi* and Zuni *koyemshi*, who
    mock everything at the dances, the heroes included. Since the Monk's visit (below), one of them always plays **the Melon Monk**,
    in a saffron hide and a gourd hat, writing nonsense on a melon rind.
  - **The Bogi**: the ogre masks, after the Hopi *Soyoko*: Two-Snout masks with two trunks, who come to the villages at Long Naid
    to frighten disobedient children and are bought off with meat. The only masks that are not heroes, and the only ones that wear
    the Two-Snout's hide.
- **The dances.** At each festival the heroes come down the ladders into the village courts in a line, the First Keepers leading,
  each hero's wearer dancing the hero's deeds, the carriers at the court's edge with the empty bundles: the Hawrog's hunt, the Hemr's fight, the Telling of a life in steps. Drums of
  tusker hide and rattles of glyptodont osteoderms; the songs are the Tellings, sung. The heroes give gifts (dolls, meat, horn
  cups of melon beer) and judge: a dispute put before the Warden at a dance is settled, and no one appeals it.
- **The dolls** (*dol Hirw*). Carved from poplar or larch root, or from ivory for a Hawrog, 15 to 40 cm, blocky, painted as the mask,
  with a scrap of the hero's own takings tied on (a hair of the Aurochs, a chip of tusk). Given to children by the heroes at Kwm In,
  so they learn who the heroes are and what each took; hung from the rafters of every house.
- **The year.** *Proposed*: the heroes come out of the Hall with the herds and go home with the melons.

  | Season | Feast | What happens |
  |---|---|---|
  | late autumn (*ffol*) | **Kwm In**, "come in" | the herds come down from the high paddocks to the gate lake and the low floors; the masks are fetched from the Hall along the funeral road, and the First Keepers dance the heroes into the villages. Dolls are given |
  | the solstice | **Long Naid**, "long night" | the Bogi come; the Hawrog is confirmed or challenged (below); the longest Telling |
  | spring (*sbring*) | **the Count** (*y Kawnt*) | the Counter's mask climbs the Lookout and the herds are counted, and the tallies painted; the year's quotas set (how many of each beast may be taken) |
  | early summer | **the Aurochs Hunt** (*Hwnt Awrog*) | held only when a new Hawrog is to be made: the rite hunt |
  | summer (*swmr*) | (no feast) | the hunters go north up the Warras' gorges to the Firebliss Range after the strays (`biomes/firebliss/PLAN.md`); the masks rest in the villages' round rooms |
  | late dry season | **Melyn**, "melon" | the wild melons ripen and ferment where they fall; the clowns' feast, melon beer |
  | after Melyn | **Go Awd**, "go out" | the year's Tellings; new heroes judged; the heroes walk home to the Hall along the funeral road, with melons and horn cups for the dead |

**The Hall of Heroes (*Hol Hirw*)**

- **The necropolis** [the owner, 2026-11-11; `PLAN-GATE.md` section 9]. The ruined arcology at the Labyrinth's mouth, where the Kimr
  bury their dead: **burial niches** cut in rows into the broken cells of the residential skin (the cells are the tombs); **bundled
  dead** on the topographies' fallen decks; **ossuaries** in the columns' halls. **Aurochs skulls and horns** over the niches and on
  poles along the causeways; **ochre hand-prints**; **offerings of horn vessels and melons** on ledges. **The causeways across the pond
  are the funeral road.** No pueblo is built at the Hall: **the living stay out**.
- **Who lies where.** *Proposed*:
  - **every Kimr** is buried in the Hall, but for kin-slayers, cowards who broke a nogo in battle, and anyone a Two-Snout took (if
    the body is lost: the Kimr go to great risks to recover their dead from the Two-Snouts, below). The unburied are left outside
    the Range for the scavengers, and become ghosts;
  - **the honoured dead** (*Onr*) are bundled on the lower decks for a year (the drying), then their bones gathered into the
    column halls' **bone houses** (*Bon Haws*), each clan to its own column;
  - **heroes**: their skulls go to the **high niches** of the residential skin, facing out over the Range, under an Aurochs skull if
    they held Hawrog; their sign is painted on the niche, and every mourner leaves an ochre hand-print;
  - **the First Keepers**, the Ancients who fought the Dark Spirit, lie (the Kimr say) where they fell, through the whole Hall,
    and their leaders in its top, in the dwelling caps, where no one has climbed in living memory.
- **The funeral** (*Ffiwn*). The dead are carried on a hide litter from the village down the Way Out's bank (*y Wei Awd*, the Gowd
  Warra) to the pond, and across the causeways by masked heroes of the dead person's clan, the mourners behind them with their hands
  wet with ochre. At the niche, a **burial bowl with a hole knocked through its centre** (the Mimbres "kill hole": `KIMR.md`) is laid
  over the face, a horn cup of melon beer beside it, and the words *Go awd, kwm in*: go out by the river, and come back in the masks.
- **The Hall's hollows.** The topographies' great hollow halls are the **Mask House**, where the masks rest between Go Awd and Kwm In,
  hung in rows from the Ancient galleries: only the People of the Hall go in. The stacks have their names and their stories
  (`lore/kimr-tongue.md` section 6, "The Range: places"): the Garden (*y Gardn*), the Chimney (*y Chimni*, the Works Stack, which
  "smoked when the Boss was home"), the Mine (*y Main*, where the keepers dug the Boss's copper, now nogo), the Lookout (*Lwgawd*,
  where the Count is made) and the Quarry (*y Kwari*).
- **The Ancient things are the dead's.** Any Ancient object found in the Hall belongs to the dead, the Kimr's own Ancient
  ancestors, and some of it (the Kimr say) to the Dark Spirit, which is why none of it may be woken: it is nogo to take it out. The
  Kimr have little metal for it, and the white Ancient metal in the ruin stays there. That leaves the Hall unlooted by its own
  people, and a temptation to every outsider (the Fellgangs; the Order).

**War and kingship**

- **The Aurochs-horn helm** [the owner, 2026-11-09: their most famed warriors and kings wear its horns on their helmets]. The right
  to wear Aurochs horns is **Hawrog**, kingship, and is earned only in the **rite hunt**. *Proposed*:
  - a candidate who has held Dwsgr and Hemr, or another three takings, may ask the Hed of the villages for the hunt;
  - the hunt's band brings an old bull out of its herd with fire and dogs into a graben corridor; the candidate **strikes the killing
    blow alone**, on foot, with the heavy spear. A bull 3.5 m at the shoulder kills many candidates;
  - the candidate eats its heart, takes its hide for the mantle, and has its horns set on a helm of its own skull bone; its skull goes
    up on a pole on the Hall's causeways, where the poles of past Hawrog stand in a line that counts the kings.
- **The Hawrog** is a **war-king**, raised over the villages in war or a great hunt; in peace each village is run by its **Hed** and
  its elders, and the Hawrog is a name and a seat at the dances. Any Kimr who has made the rite hunt may **challenge to the horns**
  at Long Naid, and a Hawrog may not refuse (the Hawrog's nogo). There may be several living Hawrog; only one leads at a time, the
  one the villages follow.
- **The war-queen** [the owner, 2026-11-11]. **Only the rarest and most Amazonian of women has ever been accepted as Hawrog.** The
  rite is the same and the horns are the same; *proposed*: the Tellings name few enough that every Kimr child knows them all, and
  each of them is a hero carried, and worn, at every festival. The word is the same, *Hawrog*: the Kimr have no other.
- **The great houses** [the owner, 2026-11-11]. The Kimr feud with one another as readily as with anyone. **Each great-house-sized
  pueblo** (*proposed*: *greidhaws*, after Chaco's great houses: a village of several hundred on its own rock, the head of the lesser
  villages round it) **has its preferred ally house and its preferred enemy house.** *Proposed*: the ally is its *mara* (a Fellgang
  word, below: they share hunts, Tellings and marriages, and stand together at the Hawrog's call); the enemy its *ffiwd*, the house
  it raids for beasts and glory, whose champions its own meet, and whose dead it returns whole. Both pairings are old and remembered
  in the Tellings, and they change only by a great deed or a great wrong. A Hawrog's first work is to make the feuding houses
  follow one set of horns.
- **War.** Against the beasts: a herd stampeding at a village, a sabre-tooth that has learned the ladders, a Two-Snout family. Between
  the great houses, the feuds above, over hunting grounds and stolen kills, fought by champions where possible. And with the
  Fellgangs (below), in the same way.
- **The look of war** (`KIMR.md`, "Regalia" and "Weapons"): tusker-hide cuirasses, glyptodont scale shields, horn and skull helms,
  heavy spears with ivory or obsidian blades, spear-throwers, stone and femur war clubs, glyptodont tail maces, sabre-tooth daggers,
  and the ivory greatsword with obsidian teeth, carried by the Hawrog's band.

**Relations**

- **The Fellgangs** (§6.1). The Kimr's only neighbours: **Wildcat**, a Fellgang village, stands 100 km east of the Hall at the Rift's
  edge (`biomes/riftrim/PLAN.md`), and Fellgang hunters come over the fells into the **Firebliss Range** each summer, where the Kimr
  hunt the strays (`biomes/firebliss/PLAN.md` section 3).
  - **A complicated relationship** [the owner, 2026-11-11]. **The raider tribe has intermarried with the Kimr**: Wildcat is about
    half Kimr by descent (§6.1, "The Fellgangs' villages and Wildcat"; `kits/tungang/PLAN.md` 1.3.1: Kimr bravado in a scrap
    pueblo, the Boast, the Deeds, the earned horn helmet). **The Kimr feud with the Fellgangs just as they feud with each other**:
    Wildcat stands in the great houses' web like one of them (*proposed*: with a Kimr great house for its *mara* and another for its
    *ffiwd*, kin to both), and the other Fellgang bands are raided, traded with and married into by the same rules.
  - **Words both ways** (`lore/kimr-tongue.md` section 7): the Kimr took *mara* (an ally, from *marra*), *sgab* (a nogo-breaker, from
    *skab*), *Tlab* (Dalab) and *beid* (trail food, from *bait*) from the raiders; the fell speech took *Awrog*, *nogo*, *teig* and
    *melinbru* (melon beer). At Wildcat both are spoken at one fire.
  - **The trade** (*proposed*): Kimr ivory, tusker hide, wool and melon beer for Fellgang obsidian, sulphur, salt and salvage metal
    from the tunnels.
  - **What each thinks of the other** (*proposed*): to the Kimr the Fellgangs who are not kin are **the Pale** (*Peil*), a people with
    no Hall, who leave their dead in the dark: the unburied, and so a people of ghosts; Wildcat's Kimr half bring their dead to the
    Hall. To the Fellgangs the Kimr are **t'Horns**, and their Hall a hoard of the Gaffers' metal guarded by nothing but taboo. The
    young of the other bands dare each other to rob it; the Kimr kill those who try, and leave them whole.
- **The History Monk, Lu-Tze** [the owner, 2026-11-09 and 2026-11-11; `biomes/labyrinth/PLAN.md` section 4]: a Monk of History
  posted from Longsong to this remote and savage region wrote that the Two-Snouts **keep their own funeral customs, paint one another
  with ochre and mud, and set fermented melons aside for later occasions**; many at Longsong think he had a few too many fermented
  melons himself (§6.15). He was right more than they think: **the Two-Snouts are sapient, or very nearly so** [the owner,
  2026-11-11]. *Proposed*:
  - **The Kimr** remember Lu-Tze as **the Melon Monk** (*Mwng Melyn*, for his saffron, the colour of the melons' flesh), whom they
    tolerated because he asked to be told the Tellings and wrote them down. He is a clown's mask now.
  - **What the Kimr believe of the Two-Snouts**, which Lu-Tze heard and could not prove: the Two-Snouts are **keepers too**, a herd
    that took the cunning of the Kimr dead they killed, as the Kimr take the virtues of the beasts. That is why they mourn, paint and
    store as the Kimr do, and why their cunning is so dangerous. It is the reason the Kimr will go into a Two-Snout family's ground to
    bring back a body: a Kimr left to the Two-Snouts makes them cleverer. Lu-Tze's report says the Kimr believe this; it does not
    say whether he did. Whether their cunning came from Kimr dead or from the Boss's breeding, the Two-Snouts' minds are real.
- **The Sultanate of Xanadu (Shel-Hīru)** [the owner, 2026-12-30; §6.13, `settlements/kirstabal/shel-hirw/PLAN.md`]: during the Great Lizardman Invasion (§6.20), a warband of Kimr champions went east to prove their heroism and brought tame glyptodonts with them. Their descendants still hold **Shel-Hīru** (*Tawn Shel-Hirw*, proposed name; px 938,1593) on the northwest shore of Lake Qiblai—a rounded whitewashed pueblo with a circular inner courtyard furnished in Xanadu style, herding the Sultanate's domesticated `pack-glyptodont` strings.
- **Everyone else** knows the Kimr only through the Order. Dalab (*Tlab*, the raiders' word) is a rumour the Fellgangs carry; if Dalab ever comes for
  the Labyrinth's genes (§6.1, "Dalab collects peoples"), it will come for the beasts and the Kimr both.

**Settled** (the owner, 2026-11-11, on the first draft): the tongue is the keepers' English, with loanwords to and from the
Fellgangs, most through the raiders; the Ancients are among the ancestors, and the Hall's people fought the Dark Spirit; women
carry the heroes and men wear them; only the rarest, most Amazonian women have been war-queens; the Boss's Count stays; the
Fellgangs are intermarried and feuded with like any house, and every great house has its ally and enemy house; the Monk is
Lu-Tze; the Two-Snouts are sapient, or very nearly so. Then (the owner, 2026-11-11, third round): **households are matrilineal**
(a *haws*, its rooms and its clan pass through the mother, as among the Hopi and Zuni: a husband moves into his wife's house); **the
Tellers, the Painters and the clowns are both women and men**; **Lu-Tze's report is in Longsong's archive** (§6.15).

**The name is settled** (the owner, 2026-11-11): *Kimr* comes from *keeper*.

**TBD (the owner, 2026-11-11: open for now)**

1. **The Dark Spirit.** Is it something the Historians know by another name (one of the Cataclysm's other enemies, §4, §6.19), or
   the Kimr's alone?

### 6.25 The Utari-Kuran Complex: Hayrant, Hueru-Kuran, and the Timpar-Kuran of the Veiled Mountains

[the owner, 2026-11-27, uniting and expanding `kits/hayrant/PLAN.md`, `kits/hueru-kuran/PLAN.md`, `kits/timpar-kuran/PLAN.md`, `biomes/veiledmountains/PLAN.md`, and `tools/scale-model/edit_535_veiled_mountains.py`]

- **One root, three roads (`Kanopi`).** Across the north-western rim between the Eternal State's inland basin and the megatsunami-scoured exterior ocean lies the **`Utari-Kuran`** cultural and linguistic complex (*Utari* "kinfolk", *Kuran* < *clan*). All three peoples descend from the survivors of **`Kanopi`** (*Canopy*), a destroyed Ancient mountain-forest arcology deep inside the **Veiled Mountains** (`rmwzq1pa88m7q`, map 5.1 px 123–336, 609–979; `biomes/veiledmountains/PLAN.md`). When `Kanopi` shattered in the Cataclysm, its clans split three ways:
  1. **East — The `Hayrant` ("Highlanders", `< highland`; `kits/hayrant`):** Crossed onto the drier `2,380–5,500 m` golden-loess and `megabreccia` benches of the Western Outer Wall (`biomes/wouterwall`), centered on their **`12,000`-soul provincial capital `Kuran-Horu`** (*Clan-Hall*, Mandarin *Zhōng-Bì*, at `370,691` on the fertile `Sēk-Kū` / `Chūng-Kē` three-river loess amphitheatre) and four outer towns — **`Kep-Kotan`** (`312,581`, `2,800`, northern saltpeter & `Farport`–`Fulcrum` caravan-gate), **`Mirabilis`** (`350,726`, `2,600`, observatory, mines & HV porcelain insulators), **`Cink-Kotan`** (`342,791`, `2,600`, southern loess breadbasket), and **`Sheritu`** (`384,666`, `2,200`, ship-timber flumes & Withdrawn sanctuaries). Turning to terraced *dustmillet* and *wallhemp* farming, loess-bank *yaodong* vaults, steamed-larch *cise* lodges, and dry-laid stone *suton-tor* towers, they were **eventually conquered and absorbed by the electrified Eternal State** (`Circuit E6`, `37,000` souls) — recasting their ancestral **`Kanopi` Jōmon/Ainu + Pacific-Northwest heritage into a striking cyber-archaeotech highland synthesis**: **cyber-syncretic "Eternian-head" totem poles** (*sutar-pira*, `4–9 m` clan-and-grid pylons and **`16–20.5 m` monumental central-square cyber-totems** rising from polygonal `megabreccia` and `titanium`/`ancient-white` arcology plinths that stack serene **closed-eye or bronze-veiled metallic Eternian ancestor heads** alternating with **glowing cyan/amber Ancient `talking-head` terminal screens**, wired up a dorsal **pneumatic-and-copper conduit spine**, flanked by **circuit-maze formline wing-boards** inlaid with gold/cyan PCB traces and **ribbed `Mirabilis` high-voltage celadon/white porcelain pin-insulator crossarms**, and crowned with **arc-lanterns, telemetry loops, or lightning arrestors**), Censorate-compliant **closed-slit circuit-and-formline gable friezes**, **adzed `fur-larch` plank gables weighted with strapped `megabreccia` gale-cobbles**, and **elevated `fur-larch` *pu* stilt caches on basalt stone-mushroom *nezumi-gaeshi* marmot-baffles**.
  2. **West — The `Hueru-Kuran` ("Whale-Clans", `< whale-clan`; `kits/hueru-kuran`):** Descended the western gorges to the four drowned basalt ejecta calderas and `+65..+120 m` tsunami-safe marine terraces of **`Crookshore`** (`Kōpa-Hueru` at `75,679`, `Kāskēdi-Kuran` at `128,660`; `18,000` souls). Adapting to pelagic whaling and `35–55 m` orphan megatsunamis, they fused their ancestral Jōmon *kaen-doki* flame-ceramics and *cise* rib-vaults (built in bleached pelagic whale-ribs) with **cyclopean Sardinian basalt *nuraghi***, inverted-keyhole ***Santa Cristina* aquifer-drawdown chime-wells**, **nautical maritime totem poles** (*hueru-pira*, rising from hexagonal columnar-basalt plinths in salt-cured flumed red-cypress, driftwood, and bleached whalebone, stacking **breaching filter-whales** with baleen-plate mouths, **pouch-billed diving pelicans**, **kelp-otters and eared fur-seals**, **coiling giant octopi**, and maritime formline wave-crests — their eyes wide-open in inlaid emerald-nephrite and sea-shell to watch the horizon for Ghost Tsunamis), gravity cliff hoists, oceangoing *baidarka* and whaling catamarans, and water-powered **emerald-nephrite pendulum wire-saws**, trading legally at `Farport`'s treaty factory and across the high `Ukor-Tera` pass (`124,710`) with their `Hayrant` cousins.
  3. **Stayed — The `Timpar-Kuran` ("Timber-Clans", `< timber-clan`; political `rmwzqi9dwnd31`) of the Veiled Mountains:** Remained in the omnipresent-mist, Hoh-like cool temperate-boreal rainforest U-valleys (`Veilpass` `rmwvrcfyfbttj`, `mist valley 2` `rmwx2eaiwaen8`, and `mist valley` `rmwx2k9csuncc`, bordering the boreal mountain lakes of northern `SW outer wall` `rmwvrm436a601`, floors `2,100–2,880 m` fed by wet sea-drafts from the Tsunami Coast, `biomes/veiledmountains`) beneath `5,000+ m` tilted impact-`megabreccia` crags around the weeping ruined oculus of **`Kanopi`**. Untouched by coastal cyclopean masonry or Eternian bureaucracy, they are **less "civilized" than either the `Hayrant` or even the `Hueru-Kuran`**, divided into proud, feuding valley houses prone to raiding every lowland neighbour — above all the **Eternal State**.
- **Look and material culture of the `Timpar-Kuran` (untamed rainforest Jōmon/Ainu + Tlingit synthesis).** Where the maritime `Hueru-Kuran` recast their `Kanopi` totem poles into whale-, pelican-, and sea-beast harbour beacons beside Sardinian basalt *nuraghi* and the conquered `Hayrant` recast theirs into Censorate-mandated sleeping Eternian-head poles, the free `Timpar-Kuran` kept the rainforest's monumental red-cypress timber and forest-beast crests:
  - **Plank-halls, formlines, and totem poles:** Giant split red-cypress and cloud-cedar **clan plank-houses** (*timpar-cise*) whose broad gable fronts are painted edge-to-edge in **charcoal-black, cinnabar/ochre-red, and verdigris/celadonite-teal formline crests** (ovoids, U-forms, split-Us, trigons depicting Bear, Sea-Eagle, Storm-Bird, Raven, and ancestral *Hueru* whale-spirits), entered through oval **totem-mouth doorways** cut through towering carved **house-frontal and mortuary poles** rising out of the valley mist.
  - **Jōmon/Ainu hearth and spirit craft:** Deep sunken central *irori* hearths hung with sculptural cord-marked **Jōmon *kaen-doki* ("flame-rimmed") pots** and smoked-fish racks; shaved-cypress ***inau* spirit-wands** and bear/eagle skull-altars (*nusa*) flanking clan palisades; woven inner-bark *attus* tunics and **Chilkat-like mountain-goat-wool and cedar-bark crest blankets** bordered with Ainu thorn-spirals (*moreu*) and Tlingit ovoid panels.
  - **Ridge forts, caravan ambushes, and the `Hayrant` contraband fence:** Villages crown steep megabreccia valley spurs behind **log-crib and ditch fortifications** (fusing Ainu *chasi* promontory forts with Tlingit *noow* heavy timber stockades, built to absorb solid shot and rockslides). Raiders fight in **lashed hardwood slat-and-rod cuirasses**, **carved wooden beast-crest war helmets and fierce open-eyed visors** (deliberately mocking Eternia's serene closed-eyed ancestor faces), cold-forged copper or looted Eternian steel double-bladed daggers, yew/baleen-backed bows, and war-clubs. Against the **Eternal State**, **`Timpar-Kuran` war-bands much prefer to ambush highway and mountain-pass caravans** (`Cink-Kotan`/`Tone <-> Mirabilis <-> Kuran-Horu`, `Sheritu <-> Fulcrum`, `Kep-Kotan` & `Farport` approaches) rather than assaulting garrisoned Eternian settlements directly, finding laden wagon convoys and mule trains far easier and richer prey than walled canal towns. Much of that plunder flows straight into a **healthy illicit trade in captured Eternian goods** (porcelain, silk, tea, iron tools, copper wire, grain, and ransom tokens swapped for highland salt, `dustmillet`, birch-tar, and silver) **between the `Timpar-Kuran` and their conquered `Hayrant` cousins** across `Veilpass` and the Western Wall gullies — a cousin fence network that the Eternal State's Censorate (`hy_censorate_warden`, `hy_veilpass_picket`) continually tries and fails to stamp out.
  - **Western & southern neighbours — the sole external foe of `Hush-Kin` and `Dzagh-Vardzi`:** On the exterior flank of the Veiled Mountains, the **`Timpar-Kuran` are the *only* outsiders that either the `Hush-Kin` (`Silent Vales`) or the `Dzagh-Vardzi` (`Vardzieti` / `Crookwash`) ever fight**:
    - **`Hush-Kin` (`Silent Vales`):** The `Timpar-Kuran` **only rarely raid south into `Silent Vales`**, deterred by superstitious dread of *The Great Hush* (where war-cries die in the broadband acoustic-damping mist) and silent ambushes by *Handspeak* sanctuary wardens (`*Sutiru-Kuran*`, "Still-Clan"); yet those rare border incursions are the sole combat the peaceful `Hush-Kin` ever wage.
    - **`Dzagh-Vardzi` (`Crookwash` Gorge-Kingdoms `K1–K7`) & the Hero-Troubadours:** Down the western volcanic-tuff gorges, where `Timpar-Kuran` raiders do strike outlying cliff-*aul* settlements and orchards directly, the `7` petty *Vardzieti* valley-kingdoms (`K1–K7`, who otherwise fight no outsiders and settle their own feuds by `1-v-1` or `3-v-3` champions' duels on covered sky-bridges) rely on **free-roaming, chivalric hero-troubadours** — wandering knight-bards in heirloom tin-bronze & magnetite scale hauberks who enjoy sacred safe-conduct across all seven kingdoms, sing alarm-ballads from gorge to gorge, shame feuding *Dzagh-Mep'e* valley-kings into temporary truces, and organize chivalric relief retinues to drive `Timpar-Kuran` raiders back into the cloud-belt.
- **Punitive expeditions, the Yeti comparison, and the Eternian strategic nightmare:**
  - **Little lasting control:** The Eternal State periodically dispatches Warden punitive columns up `Veilpass` and the western wall-gorges to torch `Timpar-Kuran` plank-houses, topple crest-poles, and recover captives or hijacked caravan freight. In the sodden `2,800+ mm` rainforest troughs and tilted megabreccia boulder-labyrinths, heavy Eternian regiments lose their supply trains to mist ambushes and rockfall traps and retreat before the autumn snows, leaving the clans to rebuild from boundless red-cypress timber within a season.
  - **Less organized than the Yeti:** Because the `Timpar-Kuran` are **more primitive and far less politically organized than the Yeti (`Khaay Qantïr`)** — possessing no High Chief, no unified clan council, and no cavalry hosts, and spending half their summers feuding house-against-house over `Kanopi` salvage rights, crest titles, and salmon runs — Fulcrum ordinarily treats them as a manageable frontier nuisance rather than a first-order threat.
  - **Mutually intelligible tongues — and the crisis of unification:** All three branches speak **mutually intelligible dialects** of one Ainu-shifted English (**`Utari-Tuka`**; `lore/tongues-of-krator.html`, `#et-hl-h`): a `Hayrant` townsman from `Kuran-Horu` or `Mirabilis`, a `Hueru-Kuran` harpooner from `Kōpa-Hueru`, and a `Timpar-Kuran` raider from `Kanopi` understand one another round a single camp-fire without an interpreter (*Hayrant* writes Eternian sound-marks with small coda marks; *Hueru-Kuran* keeps tally-marks and treaty script; *Timpar-Kuran* is non-literate, painting **formline crest-blocks** on house-fronts). **Were the three `Utari-Kuran` cultures ever united against the Eternians, the Eternal State would face a mortal crisis:** `37,000` `Hayrant` highlanders inside `Circuit E6` (`Kuran-Horu`, `Kep-Kotan`, `Mirabilis`, `Cink-Kotan`, `Sheritu` — commanding Eternia's `saltpeter`, `iron`, and `tin` mines and the high benches directly over `Fulcrum`), thousands of `Timpar-Kuran` shock raiders pouring from an unconquerable Veiled-Mountain sanctuary, and `18,000` oceangoing `Hueru-Kuran` mariners cutting `Farport`'s sea-lanes and smuggling arms over `Veilpass` and `Ukor-Tera`. Preventing any prophet, war-chief, or foreign power from forging that three-clan league around the ruins of `Kanopi` — and stamping out the `Timpar-Kuran <-> Hayrant` caravan-loot trade that keeps cousin ties warm — is a standing obsession of the Eternian Censorate.

### 6.26 The Petty Gorge-Kingdoms of Dzagh-Vardzi and the Hush-Kin of Silent Vales

[the owner, 2026-11-28, refining `kits/dzagh-vardzi`, `kits/hush-kin`, `biomes/crook/PLAN.md`, and `core/region/CROOK-RIA-SCOPE.md`]

- **The `Dzagh-Vardzi` ("Gorge-Wards", `Vardzieti` / `Crookwash`; `kits/dzagh-vardzi`, `7,000` souls):**
  - **Seven archaic gorge-kingdoms (`K1–K7` + neutral `Flūmi-Brīdzi`):** Fractured across seven isolated lateral mountain valleys (`+950–+2,274 m`) cut into apricot-rose volcanic tuff and columnar basalt (`tuff` + `basalt` *ablaq* masonry, sawn emerald-nephrite cross-medallions, `5:1` battered *vovnashki*/*koshki* needle-towers capped in **dark mountain slate, charcoal basalt, and crimson-tuff corbels**, and 12-pleat patinated verdigris-copper *Akhtamar gumbat* spires). **Militarily backward** — lacking artillery, firearms, pike drill, or standing armies — tiny cousin retinues in 300-year-old heirloom tin-bronze & magnetite scale hauberks settle inter-valley feuds by `1-v-1` or `3-v-3` champions' duels on covered chasm sky-bridges (`dv-bridge-duel`), paid in sawn nephrite-slab weregild (`dv-hall-weregild`), and shoot `30 m` red-cypress logs through chasm-straddling flume keeps (`dv-flume-keep`).
  - **Three wonders travellers cross the mountains for:**
    1. **The Order of Free-Roaming Hero-Troubadours (*Ashugh-Gmiri*; `dv-hall-troubadour`):** Wandering chivalric knight-bards armed with silver-strung *panduri* lutes and heirloom broadswords who enjoy inviolable safe-conduct across all seven kingdoms. They rally feuding *Dzagh-Mep'e* lords whenever **`Timpar-Kuran` raiders** (the *only* external enemy the *Dzagh-Vardzi* ever fight) strike an outlying *aul*, post captive-rescue and feud-arbitration errands at the **Hall of Seven Strings**, ride out as companions, and compose renown *Lays* that unlock hospitality across the north-west.
    2. **Century-Buried *Mep'e-Qvevri* ("King's-Jar") Elixirs (`dv-vault-mepe-qvevri`, `dv-winery-qvevri`):** Giant beeswax-sealed subterranean clay amphorae buried at births and royal truces for `30–100+ years`, steeping sunny-wall **apricot brandy, highland `saffron`, `sky-poppy` resin, skarn iron-spring water, and colloidal placer-gold leaf** (`dv-sluice-fleece`) into rare cordials prized across Krator for surviving thin-air (`< 0.75 atm`) Outer Wall passes and sealing high-tier diplomacy.
    3. **Chasm-Wind Pipe-Organs & Aerial Cable-Basket Gondolas (`dv-organ-beacon`):** Cliff-prow acoustic wind-organs built from native hollow **`chamberbamboo`** (`biomes/crook`) and verdigris copper flues that boom `145–290 Hz` canyon chords across `15 km` of gorge when watchmen pull the raid-stops, paired with hand-cranked bronze-and-cypress cable gondolas spanning `300 m` chasms.
- **The `Hush-Kin` (*Sutiru-Kuran* exonym; `Silent Vales` Sanctuary, `kits/hush-kin`, `9,000` souls):**
  - **Life inside *The Great Hush*:** Inhabit the twin ribbon lakes (`196,928` & `186,1020`) and high granite-pegmatite divide of **`Silent Vales`**, enveloped by a surviving Ancient broadband acoustic-suppression field (*The Great Hush*) where speech, footsteps, clattering stone, and gunfire drop to `-inf dB` dead silence, while **only pure sinusoidal harmonics (`440 / 660 Hz`)** pass undamped. `100%` of the population communicates in grammatical **Two-Handed Sign Language (*Handspeak*)**; peaceful (`aggression: 0`), they take up arms **only** against the rare `Timpar-Kuran` raiding band bold enough to cross the eerie southern border.
  - **Gleaming Snow-White Quartz Spires & *Handspeak* Sightline Architecture (`kits/hush-kin`):** Because no one can shout an alarm or hail a ferry across the mist, the `Hush-Kin` crown their pale granite and blue-slate sanctuary terraces with **gleaming stepped snow-white milky-quartz & rock-crystal needle-spires**:
    1. **Optical Heliograph & Prism-Lantern Spires:** Catching high mountain sunbeams by day and shuttered crystal-prism lantern flashes by night to signal silently from shore to shore across the ribbon lakes.
    2. **Sinusoidal Quartz, Nephrite & *Bianzhong* Resonance Towers:** Monolithic white-quartz tuning needles hung with sawn emerald-nephrite lithophones and two-tone *bianzhong* bronze bells pitched to the exact pure `440 / 660 Hz` frequencies that propagate clearly through *The Great Hush*.
    3. **Unbroken *Handspeak* Sightlines:** Open colonnaded sign-galleries, stepped circular *Handspeak* moot-amphitheatres, carved **open-palm boundary monoliths**, and warm chest-height night sign-alcoves angled so signers' hands are never cast in shadow.

## 7. Peoples of Krator (species and kinds)

- **Humans**, in most cultures.
  - **Dalabites:** green skinned, chloroplast mod, famine resistant, often with other mods including night vision, pressure adaptation, extra limbs.
  - **Chichani:** tendency to ashen grey skin and night vision.
  - **Hykkousoi:** famed for rib-gills; water breathers
- **Giants**: Dalab's Giants, engineered from the Talovolci's stolen bloodlines, green-skinned and some four-armed, to 3.8 m (§6.1); the Free Giants, the Vrivolci, who escaped them (§6.17, §6.21); and **the Talovolci** themselves, two-armed, a third to a half again a person's height, the Cloud Giants (§6.21).
- **Lizardmen** (§6.20): not human as far as anyone knows; on Krator since the Cataclysm; reborn with their memories, sometimes into another of their six castes.
- **Mutants, aka ghouls (Korona, Valley of the Ancients)**; in Korona, therian mutants live in tribes of their own and speak the Hum with their human neighbours (§6.18). Some of the Valley's ghouls were True Heirs (§6.19).
- **The True Heirs** (§6.19): metallic skin and hair (gold, silver, bronze, gunmetal), long-lived, descended from the Ancients' highest caste and compatible with their systems. **Yetis** (planned, §6.19): cold-adapted, on the Outer Wall above Farside.
- **The rule** [the owner, 2026-10-19]: every people on Krator that differs from the human baseline is an Ancient lineage, made for a place or a task, or was warped by the Cataclysm; the two can be hard to tell apart.

## 8. Ecology highlights (detail in each `biomes/*/NOTES.md` and `biomes/FRUIT.md`)

- **Hyperjungle**:
  - Hypertrees 150–480 m: Ironbark, Ghostwood, Prism gum, Gate baobab, Krator mahogany, Crimson kapok.
  - Fauna: sky rays (6–12 m soarers), striders, bough sloths, giant butterflies, glowing spore motes.
  - Food: gatepod chalk, which keeps a year.
- **Eastern Abyss**: a Carboniferous coal-swamp jungle that flowers straight off the trunk. Sky scale-trees (100–124 m, iridescent), seal-trees, giant horsetails, and mat reed for boats and thatch. Salt-cone kernels are poisonous until steeped a week in the salt lake.
- **Eastern high desert**: a red US-south-west desert with Socotran flora (dragon trees, boojums, quiver trees). One alien note: glowing pastel **twist-candles**. Desert kites, sand striders.
- **The Rift**: "the jungle Earth's flora never quite reached". Madagascar and Cretaceous forms, coral and anemone shapes; **iridescence is the rule**. Canon colours: **Vain fronds purple**, the purple fan shrub "sweet-potato purple".
- **SW bay**: a fungoid canopy (cap-trees 30–62 m), prism gums, a volcano 8 km NE.
- **Crater drylands** ("kiln country, which is also bloom country"): the crater floor in the rain shadow, ~1.9 atm. At that pressure plants lose about half the water an Earth plant would, and ~0.4 atm of oxygen makes dry scrub burn fast and hot, so the land is a **mosaic of burns of every age**. The burns are the places most alive: fire lilies in the char, then drifts of fireweed, poppies, lupine and flame plumes. **Prism mallee** (a small cousin of the prism gum, iridescent green to orange-red, resprouting from its root crown), **pyre pillars** (banded frond columns), the **frill-tree** that bursts in a fire and throws its fireproof seed, long-trunked parasol pines and ghost gums whose crowns stand above the flames, the **sword spire** that flowers once after a fire. Granite kopjes are the refuges.
- **NW bay** (the biome of Ys): Krabi's green-topped karst stacks in a turquoise bay, with cliff figs dropping root curtains to the waterline, travertine pools, black lava coves and mangroves. Up the dry slope stands a **tsingy** massif: rows of knife-edged limestone fins with spinewands (octopus trees) and silver rock bottles (Pachypodium) in its fissures. At its edge a **tiankeng**, 84 m deep, holds a rainforest of traveller's fans; in the jungle, **cenotes** reach down to the water table. Avenue baobabs stand on the lowland.
- **SW lowlands**: the US South turning Californian. What makes it alien is width (sprawl oaks ~80 m across) and red or pale bark. Cork groves are stripped red.
- **NW lowlands**: Asian and Australian forms at ~1.5× Earth heights; Ediacaran **sea pens** as shrubs; self-lit glow-willows.
- **Northern highlands**: "ancient, gnarled, never unfriendly"; broadleaf low down, bushy conifers.
  - **Great trumpets** (30–50 m) hold clean water all summer, and travellers drink from them.
  - Glowing bell-bulbs and lantern pods.
- **Southern highlands**: the spiral biome (the owner, Oct 2026). The Inner Wall's flank above the hyperjungle, where the cloud sea (the jungle's dense air, pooled below the Wall) laps against the scarp every day. Every plant grows in a spiral, and **every spiral turns the same way**: right-handed. A mirror-handed tree is rare, and the people of the Wall count it a sign.
  - Cloud forest: coilbarks wrung like cloth, **spiral trumpets** (long fluted funnels whose ribs twist; some climb the trunk in a corkscrew of funnels), **volute trees** whose limbs end in leafy scrolls, **spiral frill trees** (the Rift's frill tree come up into the
    cloud, its fins climbing the column in spirals), crozier tree ferns, screw palms; escargot begonias and corkscrew bells.
  - Above the cloud, a paramo of giant rosettes: the **ruffle-crown** (one great rosette of coral-edged leaves on a trunk), giant groundsels, spiral lobelias, spiral aloes; the **Whorl Stone**, a tor whose ledges spiral to its top.
- **Eastern highlands**: the cushion plateau (the owner, Oct 2026): an altiplano at about 0.6 atm under a deep blue sky, snow-capped volcanoes on every horizon. **Everything grows toward the giant**: cushions rise on its side, spikes and towers tilt to it, the ragbark's crowns fan out toward it; a traveller can steer by the plants.
  - Poured cushions (a llareta grown to Krator's size), and **the Mother Cushion**, one plant over a whole hill; woolbacks (vegetable sheep), thorn cushions, vigil spikes (whole stands flower together, then stand as dead torches), ragbark woods in the gullies, glass towers, hoar cereus; a cushion bog, a frozen tarn, a geyser field.
  - **Pallidine** (a placeholder name): the glass towers' alkaloid. A fungus in the moth larvae that eat the towers' roots makes it a mild, prized tonic (**wormwick**); the wild bees that work the towers carry it whole into their honey (**tower honey**, the dangerous version).
- **The savage hyperjungle** (*proposed*, `biomes/hyperjungle/PLAN-LANDS.md` section 2; built as the hyperjungle's station `savage`, 2026-11-08; the
  owner to confirm): the same climate as the pure jungle to the south, set apart by its soil and its beasts. The volcano's ash, carried on the NW wind,
  falls on ground the herds dung heavily: the richest soil in the crater, so the old growth stands 300-480 m (the height Mav's Refuge stands in) and
  the herds are the biggest anywhere. The herds keep **bais** open (sedge lawns, wallows, salt licks of red clay) and wear straight **beast trails**
  between them and the water. Its few carnivorous plants are a guild of the canopy and the shade, where the giants starve everything else (the sky
  pitchers in the bough gardens, the carrion arum on the dark floor, the young snare liana), not Korona's poor-soil bog; the carrion arum is the one
  thing there that can kill a child.
- **The e savannah rim, the old lines** (*proposed*, `biomes/hyperjungle/PLAN-LANDS.md` section 5.1; built as savannarim's station `east`, now `biomes/abyssal-savannah`'s station `erim`,
  2026-11-08; the owner to confirm): the eastern abyss's Palaeozoic lineages came down to the monsoon savannah as fire-hardened relics, as cycads
  and grass-trees hold Australia's fire savannahs: fire scale-trees charred on the fire's side, monsoon cycads flushing green out of the char
  (their sago leached a week, like the salt-cone kernels), ember spikes flowering after the burn. The e highlands' pull toward the giant shows in
  the rim's own species and fades from east to west. Its glass wands, small cousins of the glass towers, carry the same moth and pallidine:
  the source of **Fridon's wormwick trade**.
- **Vale of Xanadu**: "as if somebody kept it". Untrimmed-bonsai habits, petrified-wood colours, fairy rings, cacao, lotus.
- **Fauna in towns**: millipedes (draught), giant beetles (Voth), elephant bugs, cliff racers, the Dalab lizard, salt-lake flamingos and marsh emus (Locus), riding flyers and spiders. All fauna will go to one fauna kit, tagged by biome.

## 9. The Ring Sea fleets

| **Culture** | **Vessels** |
|---|---|
| Hykkousoi | trireme, scroll-sail galley, siege hexareme, pearl baghlah, amphora corbita |
| Voth (Ordinators) | Ordinator flagship (junk, green battened sails, gold wave), chitin bireme, cargo hulk |
| Xanadu | swan barge, dragon boat, bullion carrack |
| Iziz | turtle ship, dhoni, wheel galley, salvage lighter |
| Beast Riders | voyaging canoe, rookery raft |
| Ring Sea Islanders | oruwa, karakoa, lakatoi, drua (the Kautoan great double canoe), kora-kora (royal war galley of the western isles), lanong (pirate raider) |
| Salvagers | refloated Ancient steel tug |
| Not seafaring | the Iron Republic (landlocked), Dalab, Yuni |

(An early commit also lists a Dalab galley and a Yuni junk; later notes say those cultures have no ships.)

## 10. Signs, colours and emblems

| **Culture** | **Sign** | **Colours** |
|---|---|---|
| Voth | diamond | ash-white on deep purple (the Ordinators wear green and gold) |
| Iziz | sun (palace: orb) | orange, teal, cream; striped awnings |
| Iron Republic | triskelion of sword-arms | deep red, ochre, cream |
| Yuni | hyperboloid | yellow (the Order: blue) |
| Beast Riders | claw | green |
| Xanadu | eight-spoked wheel (also a sun-and-moon roundel) | saffron, maroon, turquoise, gold |
| Hykkousoi | wind and wave: three wind-curls over a breaking wave | gold, pale linen, slate blue |
| Ring Sea Islanders | white moon | bark, sand, sea teal |
| The Pirate Emperors of Hook (historical, §6.2) | the Hooked Sun: the Izani sun pierced by a fish-hook | gold on black; the pirates' black and red jacks descend from the field |
| Dalab | eye in the sun | terracotta, cream, turquoise; The God's cold teal light |
| Jimjam | three interlocking wheels (the sun's, the Week's, the Thirteen's) | red banners, gold |
| Screamers | skull | painted dots |
| Eastern Nomads | horns | |
| East Abyss | star | red lacquer, teal and gold for the sacred |
| Rustic | fir | falu red, red-check |
| Painted Men (§6.5) | stencilled open hand inside concentric track-rings | red ochre, pipeclay white, charcoal black, celadonite teal (*rarrk* cross-hatching & dot-bands) |
| Reed Lake | fish, chakana | madder, ochre, black, undyed white |
| Lizardmen | serpent | jade, turquoise |
| Post-Apoc | gear | faded rust red, teal, mustard, olive |
| The Eternal State (§6.19) | a gold face, eyes closed | black, gold, green highlights (the owner, 2026-10-19); buildings in celadon, pewter and pale brick |
| Hayrant (§6.19, §6.25) | closed-eye ancestor totem-head over sleeping formline ovoid & *moreu* thorn-spiral | golden loess, birch-tar black, cave-madder plaid, Eternian celadon |
| Hueru-Kuran (§6.25) | crossed whale-fluke & *kaen* flame-crown | columnar basalt grey, bleached whalebone, translucent emerald-nephrite, ochre-terracotta |
| Timpar-Kuran (Veiled Mountains, §6.25) | Storm-Bird / Bear formline crest & *kaen* spiral | lignite-black, cinnabar/falu-red, celadonite/verdigris-teal on red cypress |
| Dzagh-Vardzi (§6.26) | nephrite cross-medallion & seven-string *panduri* over *qvevri* jar | apricot-rose volcanic tuff, charcoal basalt, dark slate, patinated verdigris & emerald nephrite |
| Hush-Kin (Silent Vales, §6.26) | raised open palm beneath stepped white-quartz spire | snow-white milky quartz, pale granite, blue-grey slate, emerald-nephrite & *bianzhong* bronze |
| Shumari (§6.23) | notched blade & breath-thorn (*Šumaru-kattu*) | basalt grey, crimson lacquer (the Sword-Caste bar), burnished bronze/gold |
| Kimr (§6.24; *proposed*) | the Aurochs's head, frontal, horns raised, over the Range's labyrinth | red ochre, kaolin white, charcoal black; turquoise for the Ancients' things (`biomes/labyrinth/KIMR.md`) |

Rule: a building never names a culture. Its sockets (awning, banner, flag, emblem, sign) are dressed by whichever culture holds it.

## 11. Who knows whom (contacts on record)

- **Embassies in Dalab:** Iziz, Voth, the Order of Historians (Yuni), the Iron Republic.
- **Embassy in Iziz:** Voth, as a clan compound.
- **The Order of Historians:** chapterhouses at Dalab, Iziz and Locus.
- **The Geomancers:** Locus and Yuni.
- **The Izani Empire and the Iron Republic:** connected by the Mutiny of the 3rd Legion at Roketstad.
- **Dalab and the NW Giant tribes:** the giants came from Dalab.
- **Jimjam and Dilihan:** neighbours across The Cut; the loyalist city leans on Jimjam's trade. Jimjam's almanacs travel every caravan route, and contracts are dated by its reckoning.
- **Dilihan and Iziz:** envoys cross the Hykkousoi League's land and sea (the Cut's mouth to the League's coast, by ship to Hook) since the alliance warmed; the League allows it and watches it (§6.2, §6.16).
- **Shell Province and Iziz:** by sea through Port Goto, mostly secure; Iziz's grip is far firmer than on Dilihan. **Shell and the Beast Riders:** raids (§6.2, §6.6).
- **Dilihan and the Screamers:** the sack of Port Visas, about 120 years ago, cut Dilihan off from Iziz (§6.2, §6.7).
- **Jimjam and the Iron Republic:** rival keepers of the sky since the Astronomers' Guild found the Wanderer; the Raja is buying a Guild telescope (§6.3, §6.14).
- **Ardent and Dilihan:** allies against the Iron Republic, which has sought to control both (§6.4, §6.2); Ardent's bronze goes down the Cut.
- **Zey'danin:** every Ring Sea power in one city: Zeijani, Western Islanders, Iziz, the Hykkousoi of Ys, Voth (§6.12); Voth holds it, Temora is 80 km off, Hook 135 km.
- **Pinnacle Rock and the Painted Men:** the Riders' northern roost town watches the raiders' trails off the Inner Wall (§6.6; proposed).
- **Caravans:** Yuni and the desert nomads; the Eastern Nomads and the dune raiders.
- **The Eternal State** (§6.19): shares the NW lowlands with Jimjam and dates its contracts by Jimjam's count; the Republic on its eastern highlands; Dilihan through the Cut; the Yeti Kingdom above Farport; the unconquered **`Timpar-Kuran`** raiding out of the **Veiled Mountains** on the west (against whom Fulcrum mounts inconclusive punitive expeditions, while watching its conquered **`Hayrant`** subjects and coastal **`Hueru-Kuran`** traders lest the three mutually intelligible `Utari-Kuran` branches ever unite, §6.25); the bandits of the dam basins; the Valley between it and Dalab, so the two Valley-wardens never meet; the only culture in contact with anyone from beyond the crater (Farport's visitors). The Order of Historians and Dalab's genepriests both want what the Heirs have.
- **The Utari-Kuran cousins (`Hayrant`, `Hueru-Kuran`, `Timpar-Kuran`) and their western neighbours (`Dzagh-Vardzi`, `Hush-Kin`; §6.25):** share descent from the shattered arcology **`Kanopi`** in the Veiled Mountains and speak mutually intelligible dialects; `Hayrant` and `Hueru-Kuran` keep twin legations across the Censorate-watched `Ukor-Tera` pass (`124,710`), while the mountain `Timpar-Kuran` ambush Eternian caravans, run an irrepressible illicit trade in captured Eternian goods with their `Hayrant` kin, and form the **sole external enemy fought by either the `Hush-Kin` of `Silent Vales` (whom they only rarely raid) or the `Dzagh-Vardzi` gorge-kingdoms (whose free-roaming, chivalric hero-troubadours rally `K1–K7` against settlement raids)**.
- **The Ring Sea:** a shared sea for the Hykkousoi, Voth, Xanadu, Iziz, Beast Riders and Islanders.
- **The Talovolci and Dalab** (§6.21): Dalab's skinchangers raided them for their genes, and made Dalab's Giants of them; **the Talovolci and the Free Giants**: kin by blood, uneasy, imitated.
- **The Shumari, Voth, Nazar, and the Free Giants** (§6.23): the Shumari once held **Driyan** (formerly *Doriyan*) and the SW basin lakeshore before centuries of war with the Chichani drove them up to the highland plateau of **Shumar**, while their purchased slave-soldiers from Nazar, Dalab, and the lakeshore towns inverted into a Mamluk ruling caste (*Šubaru-šu*); escaped **Nazari** slaves and **Free Giants** from **Greenstep** still climb to Shumar to undergo **the Ordeal** (*Urudīru*) and join the ruling caste, and the Shumari alphabet helped shape the Vothic script.
- **The Kimr and the Fellgangs** (§6.24; the owner, 2026-11-11): intermarried (Wildcat is about half Kimr) and feuded with as the
  Kimr feud with each other, every great house with its ally and its enemy house; loanwords both ways. **The Kimr and the Order:**
  one Monk, Lu-Tze, and the Labyrinth report (§6.15).
- **The Lizardmen** (§6.20): no contact at all; they never trade or treat. War with Xanadu (Rishtowar VII; the raids on the Vale), the tunnel wars with the Tungangs (§6.1), and the Monks of History's contradictory accounts.

## 12. Contradictions and open questions

**Contradictions in the repo**

1. **Year length.** Resolved (the owner, Oct 2026): 365 days. The shared sky code still uses `YEAR=360` as a simplification; the solstice is day 350.
1. **Jimjam's latitude.** Specified as 30° (N?), sunset ~297°. As built: 40° S, ~242°. Jimjam now stands by the lake north of The Cut, north of the 40° S reference; the scale model labels latitudes only roughly (~40° S overall, the Rift 48–57° S), so the kit's arch is re-aimed once the site's latitude is fixed.
1. **The moons.** The system has six moons and the Station (`gallery/krator-system`, 2026-10-26); the shared sky code in the world pages and the Republic's orrery (`77-rep-guild.js`) draw two. The biome rebuild's final pass is to bring the sky code up to the system.
1. **Yuni's valley mouth.** Faces NE in one comment, NW in the code.
1. **When the Ancients fell.** "A thousand years" at Yuni and Iziz, "millennia" elsewhere.
1. **Hypertree heights.** 290–480 m at Mav's, 150–270 m at Girder, and the Krator mahogany (245–305 m) called "the tallest in the belt".
1. **The drylands' rain shadow.** §6.16 puts the Scyvoi "in the rain shadow of the Inner Wall"; the crater drylands kit (Oct 2026) puts its desert in the Throne's. Both may hold.

**Open questions (nothing on record)**

- Why did the Ancients fall?
- What lurks under Yuni?
- Does Tzintzun actually have godlike powers or does he have some secret to make people think he does?
- The Vothic cities (§6.12): Shim's lake is not on the scale model yet (no lake is audited near px 382,788; the Shim river passes). The model's live `settlements` collection (read 2026-10-18) has **no Shim point and no Voth point at all**: the 2026-10-05 export had Shim twice (px 382,788 and a stray at 371,700 inside Jimjam's polygon) and Voth twice (433,654), and the clean-up since removed both copies of each. Restored 2026-10-18: Shim at 382,788 (`sshimrest01`); Voth stands at px 470,688 inside the Bay of Voth polygon (the owner's point, `s3n66733vo`; the restored copy at 433,654 was removed), and the distances in §6.2 and §6.12 are measured from there. Almua's river is **Dip Rivrh**, the Deep river (the owner, 2026-10-18), for the navigable channel that makes the harbour; the river namer carries it as a note (`tools/scale-model/river_names.py`) for when the course is drawn on the model. Who were the chiefs of the Drum and the Forest Ring before Voth, and what became of them?
- Hook (§6.2): the three Pirate Emperors between Edguarda and Gualtar Marxal are unnamed. Does Voth counter-attack, and where did its Hook fleet go? Does Hook's Hykkousoi minority make the city a lever in the Iziz–Hykkousoi alliance? The **Crag Men** of the model's political region behind Hook are the **Talovolci** (§6.21, 2026-10-23); the region still carries the old name on the model (a rename is offered, `tools/scale-model/README.md`, "To do").
- Dilihan (§6.2): the Cut, the name, the governor (chosen by the veterans' council, confirmed by letter, Izani title) and the speech (Izani with Jamṭōkku loans) are settled (2026-10-18); what the eigenweapon was, who fired it and at what, is open (it was fired from orbit: the bowl is the bottom of a sphere ~500 km in radius), The Cut kit is planned (`biomes/cut/PLAN.md`: the warp field, hyperbamboo, the floor raised in 4.22). The tongues page does not carry the name or the Dilihan loans yet.
- **The Lizardmen** (§6.20): the first notes (§6.17) say *Amerindian* and *jade scale inlay*; the kit agreed with the owner (2026-10-15, `kits/lizardmen/DESIGN.md`) avoids the reptilian Aztec and jade, building on Shang bronzes and Mohenjo-daro, and §10 gives them jade and turquoise. The first notes' **warlord** who recently united them is settled (the owner, 2026-10-23): **a garbled account**, travellers' tales of the Interpreters' concerted action. Basking slabs (the first notes) and the kit's furniture are to be squared. The caste roles are proposed.
- Ardent (§6.4): nine clans, an elected law-speaker, the Republic's pressure as law and levy under threat of arms, the ore nodes placed by the build (settled 2026-10-18); the clans' names and crests are to be decided later (the owner, 2026-10-18).
- Zey'danin (§6.12): the exiled Islander kingdom is Hetānini, the city's name in western Sikau (settled 2026-10-18; the derived form is the owner's to correct); its king's name is open. The Throne's notes still carry the older guesses (`biomes/throne/NOTES.md`: "a native core, a Hykkousoi harbour, a Vothic fort"); the rest was settled 2026-10-18.
- Pinnacle Rock (§6.6): the site and the tribes are settled (2026-10-18); its name in Tł'aai is not. The model's rivers hold a *K'etsaal Baatar* 11 km from it that `tools/scale-model/river_names.py` does not yet know (the 4.21 table has r352 as *Istrim Jual*): the namer is behind the page.
- **Shell Province** (§6.2): the Izani names of Shell and Port Goto.
- What does the abyssal people's ruler call themselves (the Headman placeholder)?
- What exactly do the Screamers do with their captives in the Hexahedron?
- **The Kimr** (§6.24, 2026-11-11; the drafts' questions answered): the name is settled (*Kimr* < *keeper*); TBD is what the Dark Spirit
  was. The list is at the end of §6.24.
- **The rift rim** (§6.1, §6.20, `biomes/riftrim/PLAN.md` section 12): the Fellgangs (proposed name) and how far they have diverged; the Rift's ruins other than the Pile and Pluton (Chimes, Cthonos, The Tubes: names and places very tentative; Chimes may become The Span, which clashes with Dalab's Span); the model's Rift settlements want a rework; Ledge's own settlement plan.
- **The Ancients' highways** (§4, `openworld/ANCIENT-ROADS.md` section 7): the Republic's arcology over the Inner Wall tunnel (Cascade or a new site), other cities on Ancient ground, and the tentative ruins, before the network is routed for good.
- **The Talovolci** (§6.21): the Empire's loans *Emparos* and *comandaros* are proposed; their clans, chiefs and the ceremonial rites at Daridel are open.
- Who lives in the NW bay and the badlands? (The southern highlands are the Talovolci's, §6.21.) Which tribes, human and therian, live in Korona, and what are their home tongues?
- The Eternal State (§6.19): the capital's name and its arcology's (it stands round Fulcrum, 5.1 px 409,621: the owner, 2026-11-12), what the Eternians call it and its arcology (the owner calls the arcology the Sanctum); the Eternian tongue's proposals (the signs from icons, the Valley march dialect, the Paper speech's levels, the Yusar's words, Matok's words; settled 2026-10-23: the Heirs' English and the forbidden letters, the five dialects, Hayrant on the Outer Wall like Ainu, Farside's clicks from over the sea, the Yusar's avoidance speech, the dam basins' traders' argot); the kingdom's population; who the visitors at Farport are, what they want and what tongue gave Farside its clicks; the Yusar's (the cybernetics tribe's, at Carcosa and Henge) own customs beyond their speech; the Yeti Kingdom (*Khaay Qantïr*) beyond `biomes/nwouterwall/PLAN.md`: its clans, its High Chief's line, its war with the State; whether the Republic's polygon really reaches px 226; and what the Heirs' Clock says against Jimjam's Long Count.
- **The Sultanate's history** (§6.13, 2026-12-27): what the Black Ninth
  and the eight fell out over; what the Monks do with Oidong's resources beyond keeping them; the name of the present Sultan.
- **The missing Heir** (§6.19, 2026-12-25; tentative): where the child went and why, and whether they live. **The Heir who answered
  petitions** (§6.19; tentative): what made them erratic, and who answers next. **The State's decline** (§6.19; tentative): how far
  it has gone, and what would stop it.
- **Farside** (`biomes/farside/PLAN.md` section 8): the species and the animals; the lung octopus's build; the people's relation to the coast and the State's view of the traders' invasion.
- **The Catch** (`biomes/catch/PLAN.md` section 8): what drove Hub 01 mad (contamination, a virus or reprogramming: left open); the five oases' names (in Yuni, Izani, Dasrī or Xanadui); the preserved salvage (proposed); whether the Rift line's bore from Strongbow reached Stair (`openworld/ANCIENT-NETWORK.md` section 8; the sealed Stair tunnel was dropped, 2026-11-11).
- When did the scablands' lake fill and break (the Ancients' time, a wetter age)? Did the Godthrone ever erupt explosively? (Not needed for the Catch any more: its soft rock is old lake beds.)
- What are the religions of Iziz, Yuni, the Beast Riders and the Hykkousoi? On record so far: The God at Dalab, the Republic's Pantheon, Voth's Temple and ancestor cult, Xanadu's Decree and the Broken Wheel (§6.13), the Altar of the Abyss, the Deep Aquifer, Jimjam's calendar, and the Beast Riders' nature shrines.
- Is there a common calendar (Jimjam's reckoning is the nearest, §6.14), a common language, or writing (post-apoc signs are pictographs)? *Coinage is settled* (the owner, 2026-11-03): each nation has its own currency (the Republic has a Mint), and the Izani Talent is the trade money everyone takes (§6.2). The other nations' currencies are still to be named, but for the Kautoan shells, Xanadu's qud (§6.13) and Jimjam's rupee, 12 to the Talent (the owner, 2026-12-11; §6.14).
