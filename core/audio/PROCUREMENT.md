# What audio is owed: the procurement list

The audio design session keeps this list (HANDOFF-SESSION-ARCHITECTURE.md section 2e). Each entry names a gap that
`data/soundscapes.json`, `data/events.json` or `data/music.json` points at by id (`P-...`). **Nothing here is bought**; clips come in through intake (`intake/BRIEF.md`) under the license policy (`data/licenses.json`: CC0, public
domain, CC BY credited, royalty-free with commercial use; never NC, ND, SA or unverified), with the owner. A clip goes into the
repo only once a cue, soundscape or piece the game plays names it (README.md, "The rule"). Delete an entry when its clips are
in the catalogue and the record that needed them uses them. `test-events.js` fails when a gap id is used but not listed here.

First customer: the Xanadu sphere (`openworld/xanadu-sphere/handoffs/09-CONTENT-ASKS.md`, "Audio"). Erehwon's first
soundscape (`xanadu.erehwon.lake`, `xanadu.erehwon.bazaar`) runs on catalogue clips today, with the stand-ins marked in its
track names; the entries below say what replaces them.

| Id | What | For | Wanted | Stand-in now |
|---|---|---|---|---|
| P-CROWD-1 | **A bazaar crowd bed**: a dense market walla, no intelligible English, day and evening takes, 2 min or more, loopable; a quieter early-morning take | Erehwon's bazaar, every Xanadu market (02, 03) | 3 beds (morning, midday, evening), stereo, 48 kHz | `dailysounds-crowd-chatter` (15 s, a generic plaza) |
| P-CROWD-2 | **A quay crowd**: porters, boatmen calling, cargo moving, water against stone | Erehwon's quays, the lake towns' quays | 2 beds | none (the lake bed has only water) |
| P-CROWD-3 | **A courtyard / hall murmur** for interiors (inns, guild halls, the citadel's courts) | 02's interiors, `world.indoors` | 2 beds | none |
| P-VOICE-1 | **Vendor calls and haggling**, short one-shots in a made-up or untranslated tongue (no English), several voices, male and female; shouts (porters, militia), cheers, a band routing, groans, breathing and snores | `sfx.voice.vendor`, `shout`, `crowd-cheer`, `rout`, `hurt`, `talk`, `sleep` | 20+ one-shots a kind | `lotsofsounds-fs-57204` (one "hey") |
| P-VOICE-2 | **Chant**: Tibetan-style monks' recitation and low throat chant (long takes, a solo and a group), the debate's clap and shout, prayer murmur, mourning keen, a work song | `sfx.voice.chant`, `debate`, `pray`, `mourn`, `sing`; Qiblai's halls, Longsong | 6+ long takes, 10 debate one-shots | `lotsofsounds-fs-8067` (a synth vocal drone) |
| P-TEMPLE-1 | **Temple bells and gongs**: a large hung bell struck (near and across water), hand bells, a bronze gong; an alarm bell rung fast | `sfx.temple.bell`, `gong`, `sfx.alarm.bell`; Erehwon's lake (dawn and dusk) | 6 bells, 4 gongs, 2 alarm runs | `mixkit-meditation-bell-chime-3109`, `lotsofsounds-fs-173932`, `soundopedia-metal-thali-wooden-rod` |
| P-TEMPLE-2 | **Ritual instruments**: dungchen long horns, conch, rolmo cymbals, damaru, a fort's horn | the cham (CHAM, CHAM_DANCE), the kora's hours, `sfx.alarm.horn` | 4 each | none |
| P-TEMPLE-3 | **Prayer wheels and censers**: a hand wheel's whirr and bell, a wall of wheels turned in passing, a censer's chain | KORA_WHEEL, PRIEST | 6 each | none |
| P-TEMPLE-4 | **The city's public signal** (owner, 2026-12-03: Xanadu has no voiced call to prayer, "bells or horns instead"): a great bell's single strokes with their full decay, recorded near and far (across water, across roofs), and long horns (dungchen or a fort's horn) sounding a call; dry and reverberant takes | `world.hours.signal`, `sfx.city.signal`, Erehwon's `xanadu.erehwon.city` signals (dawn, noon, dusk, night watch) | 6 bell strokes (near, far), 4 horn calls | small bells (`soundopedia-metal-thali-wooden-rod`, `lotsofsounds-fs-173932`, `mixkit-meditation-bell-chime-3109`) |
| P-FOLEY-1 | **Body foley**: footsteps on stone, wood, sand, snow, wet ground and in shallow water; cloth (robes, a cape); sitting on wood and cushions; lying down; ladder rungs; a bandage torn and wound, a splint lashed | `sfx.foot.step`, `cloth.move`, `seat.sit`, `bed.lie`, `ladder.rung`, HEAL, `wound.dress` | 8+ variants each | dirt steps only (`lotsofsounds-fs-353799`, `676462`-`676464`) |
| P-FOLEY-2 | **Hooves and pads**: camel and yak on stone and sand, a pack train passing | `sfx.foot.hoof`, caravans | 8 variants | `lotsofsounds-fs-845090` |
| P-FOLEY-3 | **Boats**: a barge under way (water along a hull, a pole), boarding a plank, a net cast and hauled, swim strokes | `barge.move`, `sfx.boat.board`, `sfx.tool.net`, `sfx.swim.stroke` | 4 beds, 10 one-shots | `adobe-ambience-loading-boat-01`, `sfxmint-rowing-oar-stroke-01` |
| P-FOLEY-4 | **Doors and gates**: wooden doors and shutters opening and closing, a timber town gate on its posts | `sfx.door.*`, `sfx.gate.move`, `raid.gate.shut` | 6 each | `mixkit-locking-shop-door-202`; metal gates |
| P-FOLEY-5 | **Food and drink**: bites, chewing, a sip and swallow, a cup set down, tea poured (from a pot and from height), a spoon on a bowl | EAT, DRINK, TEA, `sfx.cook.stir` | 6 each | `kenney-tavern-metal-pot` |
| P-FOLEY-6 | **Hand tools**: an axe into timber, a hand saw, a spade and a hoe, a salt rake and shovel, a sickle in reeds, a loom's beater, a drop spindle, bellows, a reed pen and a seal, a broom | the work actions in `events.json` | 6 strokes each | hammers, picks, chisels, a quern are in the catalogue |
| P-FOLEY-7 | **Carts and loads**: wooden wheels on stone and packed earth, a handcart, sacks and crates lifted and set down, a ball's bounce | `sfx.cart.roll`, `sfx.load.*`, PLAY_PELOTA | 4 beds, 10 one-shots | a train's rumble, a duffel bag |
| P-CREATURE-1 | **Herd beasts**: camel grumble and groan, yak grunt, goats, sheep | STABLE, HERD, MILK, RIDE_CAMEL | 6 each | `nps-bison-bellow` for the yak |
| P-CREATURE-2 | **A Stalker rising**: sand bursting off a buried machine, servos, a metal shriek | `stalker.rise` (08) | 4 | a rumble and scree |
| P-CREATURE-3 | **Creature attacks**: bites, claws, stings by size | `creature.attack` | 6 each size | combat hits |
| P-HAZARD-1 | **Hazard tells**: a trap's mechanism winding, the muffled bed under water and a gasp on surfacing | `hazard.trap.warn`, `hazard.enter.drown` | 4 each | none |
| P-WEATHER-1 | **Thunder** near and far (a crack, a long roll), a dust storm (haboob) bed, hail | `weather.strike`, `weather.storm.haboob` | 8 thunder, 2 beds | none |
| P-SCIFI-1 | **Ancient tech**: an energy shield hit and collapse, gravity and time anomalies, a radio set's static | `fight.shield.*`, `hazard.enter.gravity`, RADIO_WATCH | 4 each | `pixabay-radio-noise-clicks-77721` for the radio |
| P-MUSIC-1 | **Xanadu music presets** (none in `data/music.json`): ambient pieces for the lake, the bazaar, the citadel, the kora and the Marches, each as stems (a pad, a melody: dranyen lute, bansuri, santur, ney; a texture), dawn, day, dusk and night weights; a combat beat (dhol, nagara or damaru percussion, a bass, a lead) with its tail; arrival stingers for Erehwon and Qiblai; a raid's victory and defeat stingers | KMUSIC for 06 and 07 | 6 pieces, 2 combat beats, 4 stingers | catalogue candidates to audition first: `freesound-arab-ney-flute-solos`, `fma-samuel-corwin-flute-drum-rishikesh` (CC BY), `lotsofsounds-fs-204915` (singing bowl), `lotsofsounds-fs-8067` |
| P-MUSIC-2 | **Diegetic instruments** played in the world: a txalaparta, a festival band, a lute at an inn | `sfx.music.instrument`, FESTIVAL | 4 takes each | none |

## Kept 2026-12-04 (the owner's audition)

63 CC0 finds from Freesound were auditioned by the owner; 59 kept, 4 rejected (the quay waves, the Bangkok vendors, a zen gong,
a Tibetan shell horn: mostly too loud against the rest). They came in through intake as 105 catalogue clips (`notes` say
"2026-12-04"): multi-sound one-shots cut into their sounds (`cutFrom`, `cut` in seconds: grunts, groans, boot steps, ladder rungs,
sack drops, sheep, axe and shovel strokes, the snailhorn's calls, sip and swallow, a door's open and close), the cow horn's mic
artifact cut out, the toll bell's last stroke kept alone with its full decay, and **every clip levelled to -20 LUFS (true peak
under -1 dBTP)** so a cue's or a track's `vol` sets its place in the mix. Wired as candidates in `events.json` (32 cues) and in
Erehwon's soundscapes (the bazaar crowd, the city's bells). What each gap still owes:

| Id | Now has | Still owed |
|---|---|---|
| P-CROWD-1 | four bazaar walks (Fez, Ramallah, two Greek) | an early-morning take; check each for intelligible English |
| P-CROWD-2 | nothing kept | the whole entry |
| P-CROWD-3 | one dinner murmur | a second bed; check for English |
| P-VOICE-1 | ten vendor calls cut from a Spanish market take (crowd under them), a crowd cheer, a snore, 15 grunts and groans | dry vendor calls; talk; a band routing |
| P-VOICE-2 | Tibetan chant, kargyraa throat singing | the debate, prayer murmur, mourning, a work song |
| P-TEMPLE-1 | a temple bell, a 32" gong, the Daitokuji bell | an alarm bell rung fast |
| P-TEMPLE-4 | the toll bell's single stroke, a bonsho, a 1200 lb temple bell | far takes across water and roofs; a dungchen |
| P-TEMPLE-2 | five snailhorn (dungkar) calls, two cow-horn notes, a damaru beat | dungchen, rolmo cymbals, a fort's horn |
| P-TEMPLE-3 | a hand prayer wheel, a pair of wheels | a wall of wheels; a censer's chain |
| P-FOLEY-1 | steps on stone (5), wood (10), sand (8), snow (11), cut from walking takes; ladder rungs, a chair, cloth | shallow water, wet ground; bed, bandage |
| P-FOLEY-2 | a horse and carriage, pavement then cobbles | camel and yak pads |
| P-FOLEY-3 | rowing, a rowing boat's wake, a splash | a barge under way, a net, swim strokes |
| P-FOLEY-4 | a medieval door's open and close, a wooden gate | shutters; a town gate on its posts |
| P-FOLEY-5 | a bite, a sip and swallow, tea poured | a cup set down, a spoon on a bowl |
| P-FOLEY-6 | axe strokes, a hand saw, spade strokes, a sickle, nine loom-shuttle strokes, a broom, a quill | bellows, a salt rake, a hoe, a spindle, a seal |
| P-FOLEY-7 | a horse and cart, flour sacks dropped | a handcart, crates, a ball |
| P-CREATURE-1 | camel groans, goats, eight sheep bleats | yak |
| P-WEATHER-1 | a near strike, a distant roll, a sandstorm bed | hail; more thunder |
| P-HAZARD-1 | an underwater bed | a trap winding; a gasp on surfacing |
| P-MUSIC-1 | a bansuri phrase, a santoor roll, a dhol, a singing bowl (to audition for pieces) | the pieces themselves |

Clips boosted more than 18 dB to reach the level carry their recording's hiss up with them: the chair (+31.6), two sheep
bleats, a boot step, the sip, two bazaar walks (Fez, which the bazaar soundscape now uses, and the Greek "Bazaar 1"), the sand walk, the boat's wake, the gate and the cloth take. Listen to those
first if a scene sounds noisy.

## Cultural fit

Xanadu is Tibetan in mass with Indian, Turkish and Persian detail (`kits/xanadu/README.md`). The owner's answer (2026-12-03): Xanadu has no voiced call to prayer;
its public signal at set hours is bells or horns (P-TEMPLE-4). The catalogue's adhan (`freesound-alexandria-mosque-adhan-echo`) is not used there.
