# Digest: the Oidong Valley, its hamlets, and Longsong's place in the Sultanate

Read-only survey, 2026-12-28. **CANON** = the owner's dated word, LORE not marked proposed, or a numbered Ruling. **PROPOSED**. **BUILT** = in code or data. **OPEN**. "(derived)" = arithmetic on built data. Contradictions are in G. The Order itself is in ref/digest_order.md.

**Paths.** LORE = ref/LORE-palace.md. OHR = openworld/oidong-highrift. GD = godot/data/oidong-valley. GO = godot/oidong. LS = settlements/longsong. TUNE = LS/src/15-ls-tune.js. BO = biomes/oidong. HR = biomes/highrift/PLAN.md. PROP, SI, PX = core/simulation/ PROPOSAL-LONGSONG-PINNACLE, PROPOSAL-SOUTH-INTEGRATION, PROPOSAL-XANADU .md. CS, MN, CL = core/region/ CONTINENTAL-SCOPE, MONASTERY-NETWORK-SCOPE, CONTRABAND-LAW-PENAL-SCOPE .md. LEY = openworld/LEY-LINES-SCOPE.md. TS = openworld/TRADE-SCOPE.md. QK = kits/qiblai. QC = settlements/qiblai. XK = kits/xanadu. TR = godot/krator/trailside_setpieces.gd. CIT = origin/claude/eloquent-carson-vwlgqz:godot/citadel (head 325bbd96d). BN = ref/bn_*.
**Frame.** Metres east (x) and south (z) of Longsong's seat (px 1228.88,1621.23; 1 px = 2 km). Godot's -Z is north.

## A. The valley

**Shape**
- CANON, the owner's brief: "more like a combination of a high walled rift valley and a himalayan valley ... serene, safe, rugged yet idyllic, walled off from the world by the tall mountains on each side, with a dramatic ledge/tabling where the Oidong Cataract falls" (OHR/tools/valley_land.py:9-11). The biome: serene before anything else, "perhaps the safest biome on the map", pastel, "something of a zen garden about it" (BO/NOTES.md:3-14).
- BUILT. A trough some 620 km long running west-north-west, floor 2,000-2,200 m (LS/PLAN.md:33-37). Rims stand 6-12 km over the floor; foothills 420-680 m at the wall's foot; the wall's first 2.3 km is two fault scarps with benches (OHR/tools/valley_land.py:15-26). Flood plain 1.4 km wide; a 7 m terrace riser wanders 350-900 m out (:19-21). Dark flood basalt in the scarps, gneiss, pale granite above, belts of red sandstone (OHR/tools/bake_valley.py:35-41, 63-65).
- PROPOSED survey: iron, saltpeter, tin, gold, silver, sulfur, turquoise, quartz, no salt (SI:192); no coal (SI:74). Salt "comes by trade, or from a brine spring the model does not hold" (openworld/RESOURCES-SETTLEMENTS.md:393-395).

**Round Longsong** (BUILT, GD/longsong/ground.json; distances derived)
- The river, 110 m wide at about 2,090 m, passes north-east of the rock, 682 m from the seat at its nearest, and runs west-north-west to a highland lake at 2,000 m; 550-580 m3/s (LS/PLAN.md:14-17). **Shar, Serpo and Jang stand across it, the other twelve hamlets on Longsong's side.** The web page has a great bridge at the gate (LS/PLAN.md:22-24); no script in GO draws one.
- Twenty tarns and 25 becks within 9.6 km. The largest, tarn.1 (1.55 km2, at -310,-6753), has no hamlet. Beck.5 falls from (-8384,6912), 2,335 m, to (-3330,6112), 2,219 m, past Dar-ling, Dongkar, Dzo-ling, Chumig and Drok-ri.
- Rain 1,353 mm; mean 10.9 C, coldest month -1, warmest 23. Snow line 3,321 m (winter 3,013, summer 5,013). A cloud belt about 1,300 m over the floor; dry above 3.5 km (OHR/KNOWN_ISSUES.md:27-31). Air 1.23 atm (MN:68).
- From the rock: the Throne at 334 degrees, the valley's head at 118, the pass down-valley at 280 (LS/README.md:230-232). The sun is in the north, about 40 S (LS/PLAN.md:47-48).

**Falls, passes, hot ground**
- BUILT. The Cataract ends the valley 456 km west: 1,178 m, from a lip 150 m wide into a cauldron 560 m in radius (GD/cataract/ground.json). A second fall of about 900 m is not drawn (OHR/KNOWN_ISSUES.md:95-96). CANON: Strongbow, an Ancient cliff arcology, stands in that scarp 3 km north of the fall; its elevator goes about 3,100 m down to Xanadu (OHR/README.md:29).
- CANON: "There should be four ways out of the valley: difficult passes to the basin floor and the twins at the west end, the Strongbow elevator there as well, and the high rift pass to the tectonic basin", perhaps smaller ones to the Ricochet (OHR/tools/valley_passes.py:7-9). BUILT as records, not tracks (OHR/KNOWN_ISSUES.md:84-85; GD/passes.json): the Lip Stair (49 km, down 3,128 m), the Twins' Col (5,461 m), the High Rift Pass (4,850 m), the West Crater Pass (north from the Longsong reach, 8,529 m), the Mirror Canyon (4,761 m).
- BUILT. The high passes' shelf, 5,050 m, on the south wall 6 km south of Longsong and 3 km above it: a gravel cold desert, the pilgrims' road, cairns, two prayer-stone walls, snow lotus, no tree (BO/PLAN-STATIONS.md:36-45). Snow shuts ways over 3,200 m on year days 305-59 (core/region/CONVOY-LOGISTICS-SCOPE.md:100, scope).
- CANON. Vents on the north rim, the Cold Hearths (4,333 m, 105 km north-west) and a lower one (3,322 m), are "the reason its mirror-still pools never freeze" (BO/NOTES.md:81-85). At the Hearths: hearth trees whose black fans open at night and in an eclipse, coal moss, an ember mat (BO/PLAN-STATIONS.md:47-56).

**The High Rift**, up-valley, east (names PROPOSED, HR:17-18)
- Five zones (HR:54-60): the Opaline Sinter Staircase with the Caldron Pool (2,580 m), opening into the valley; the Mirror Graben with Lake Verdigris (2,880 m, turquoise-green acid copper water, a boiling patch) and red Lake Cinnabar (3,120 m) (HR:120-121); the Dorsal Wedge; the Coulee; the Singing Gjar, a plateau at 3,520-4,260 m whose eight fissures, 310 m deep, sing in the wind (HR:227-235). Opaline Cataract 283 m; geysers (HR:117, 122).
- CANON. The Order's houses there: the Singing Gjar 350 people (with the Beck Fields 180, the Vein Camp 50), the Mirror Grange 260, the Caldron House hospice 260 (OHR/README.md:31-33; OHR/PLAN.md:82-119). The Gjar is the Decree's holiest place outside Qiblai (QK/PLAN.md:66).

**Flora** (BUILT, twenty tree kinds, BO/NOTES.md:16-54). Belts (godot/krator/HANDOFF-GEMINI-OIDONG-OPAL-LPLANT.md:31): water's edge, bell-pod willow, jade bamboo, lotus; floor, cherry, haze blossom, wisteria, paper maple, sacred fig; foothills, marble birch, camphor, lattice, chalice and moss-ball trees, cloud pine; above, temple cedar, pagoda fir, stupa trees.
- Holy: giant lotus, sacred fig (never felled), cherry. **The lattice tree: "a landmark, at most four in the valley, 700 m apart on the open floor; holy (each has a name and a keeper)"** (BO/NOTES.md:50). Stupa trees in groups of three to five (:49). The cloud-pad tree's carved bark, which "the monks read ... like script" (:51). The chalice tree spills its water in threads (:27). Standing stones in threes, fives and sevens, never even, on wind-raked gravel (:28).
- Physic: peyote (seeing), sky poppy (sleep; the Order's blue dye), snow lotus, valley ginseng, monk's sage, moon caps (BO/NOTES.md:30). CANON: the valley's own trade crops are mist tea, lotus silk, camphor and sky poppy (TS:26, 163).

**Fauna** (PROPOSED, BO/NOTES.md:87-118), all docile: moon bear, yak, pool deer, plateau kiang, mist crane (holy; pairs dance on the gravel flats in spring), petal moth, honeybee, lotus carp that "rise at a footfall on the pool's edge", ice-lake char; bone-eaters over the rims only.

**Grown and herded** (BUILT): frost oat, emmer, basin amaranth, helix bean (TUNE:26); Longsong's own frostroot, flax, saffron, tea, rice pools, bamboo, chalice-grass for paper, woad, yaks (LS/README.md:75-83); 380 dzo and yak a herding village (TUNE:39).

**Anomalies and ley lines**
- CANON. Before the valley was theirs the Order "already had an outpost there, monitoring extraplanar anomalies" (LORE:617-619, 829). OPEN: where it stood. The sages sense "recursive distortions of spacetime" from the Lizardmen's reliquaries (LORE:1162-1164).
- BUILT. Longsong's Eastern Watch has a Lizardmen anomaly meter: needle, chime, slow pendulum (GO/ov_monastery_ops.gd:8-9, 65-66); "a needle that should not move" (LS/FURNITURE.md:337).
- Scope of 2026-12-02, not in LORE: ley line LEY-4 (cyan) passes about 26 km south of the rock (LEY:27; derived). Its stones lie outside the ring: the Mirror-Lake Circuit Spire, "cordoned by History Monk iron seals" (LEY:88); the Oidong Stair Eye-Stone, 54 km west, "a calibration benchmark for Longsong's Procrastinator Wheel" (LEY:134); the East-Oidong Stack (LEY:91).

## B. The people and the hamlets

- BUILT. Fifteen villages, 3,279 people as baked (OHR/README.md:30): twelve farming (220-240 each), two herding (145-160), one of silk and paper (160) (OHR/src/48-world-site.js:37-52); about 4,600 with the house (OHR/PLAN.md:74).
- What they call themselves: OPEN. The festival roll has a faction "Oidong" (LS/src/40-ls-plan.js:498); Godot has "Oidong Valley Headmen (Shingkha & Serpo)" (GO/ov_monastery_affairs.gd:28) and a tribe "Oidong Highland Clans" (godot/krator/sim/ksim_world_polities.gd).
- Language: Xanadui. CANON: the Monks' English has "a little Xanadui from Oidong (sar, dental th)" (LORE:832).
- Dress, BUILT (godot/data/characters/godot_native_peoples.json): xanadu `town` "Kurta / Chuba & Pangden", `pilgrim_festival_longsong` (yak wool, rattan basket); historians `servant`, "Oidong Lower-Ward Servant, Artisan & Lay Scholar", and `oidong_courier` (core/charactermodels/data/peoples.json:9148, 9160).
- Belief: the Decree (C). Pilgrims walk the outer kora and its drums "without entering" (LS/BLUEPRINT.md:80-82); "Keep the carved slate mantra slabs on your right hand" (TR:82).
- **The sanctuary rule**, CANON (Rulings #64, #71; CS:93, 100): no killing. Protein is yak and dzo dairy, butter tea, carp, pulses, walnut and pinyon, "never slaughterhouses or hunting camps" (SI:194). Alcohol is prohibited (MN:28); alcohol, slaughtered meat and offensive weapons are contraband (CL:57); a refuge for non-violent politicals (CL:139).

**Houses and layout**
- BUILT. The valley farmhouse, three sizes: stone footing, battered rammed earth and limewash, the byre at the ground, an outside stair to the living floor, a timber window bay above, an open drying loft under a low shingle roof held by battens and stones (GO/kit/README.md:13); a herder's one-room cottage (:14). CANON: "villages should [be] drawn 66% qiblai 33% xanadu and Order bldgs get saffron trim" (OHR/KNOWN_ISSUES.md:55-62).
- BUILT. A hamlet is one LANE, houses both sides, works round it, by kind (GO/ov_village.gd:13-22, 110-123): terrace (granary, dairy, teahouse, pens, farmyard, orchard, 8 fields); lake (boatshed, net loft, fish racks, ghat, dugouts, ponds, 3 fields); spring (watermill on the beck, orchard, 5); foot (apiary, windmill above, corral, 6); balcony (a temple at the lane's head, a pavilion, 4); knoll (few houses, pens, corral, 3). Hill kinds have terraced fields. Beside them stand the valley's gate chorten, mani wall, flag poles, byre, haystack, and a water prayer wheel at springs (:72-93). No people and no paths yet (:32).
- Shrines, four chortens apart from the hamlets: (-3296,7072), (-8064,960), (256,-5600) by the water, (-4352,5376) (GD/longsong/hamlets.json:278-339).
- BUILT roadside pieces (TR:78-101): the granite triad and mani wall; a courier relay stele with "runner horn-cadence marks linking Mirror Grange, Darling, and Longsong"; Darling's daphne-bark paper drying boards; the quiet-vault stele, "No iron shod hooves, bells, or raised voices beyond this marker".

**The fifteen** (sites CANON, "sites are fine", OHR/KNOWN_ISSUES.md:39; data GD/longsong/hamlets.json:11-276; the readings are the tool's own "for the owner to correct", OHR/tools/valley_places.py:20-21, 41-52; bearings, banks and waters derived)

| Hamlet | Kind | The name means | x, z | Height (over floor) | From Longsong | Ground |
|---|---|---|---|---|---|---|
| Shingkha | terrace | the fields | 96, 896 | 2,099 (+12) | 0.9 km S | tarn.16 850 m off; the Geomancers' lodge |
| Serpo | terrace | golden: the grain terraces | 1536, -160 | 2,098 (+11) | 1.5 km E | ACROSS the river, 450 m from it, between two becks |
| Tsomo | lake | the lake | -1504, -736 | 2,088 (+1) | 1.7 km WNW | on tarn.9 (0.48 km2, 1.6 m deep); river 510 m |
| Shar | terrace | east | 992, -1696 | 2,099 (+12) | 2.0 km NNE | ACROSS the river; tarn.8 550 m |
| Jang | terrace | north: across the river | -512, -2272 | 2,093 (+7) | 2.3 km N | ACROSS the river |
| Nub | terrace | west | -3072, -1056 | 2,090 (+3) | 3.3 km W | tarn.9's far side, 750 m |
| Nyima | foot | the sun: an open foot of the hills | -1664, 4064 | 2,190 (+103) | 4.4 km SSW | tarn.17 1.1 km |
| Lho | foot | south | -384, 5056 | 2,214 (+127) | 5.1 km S | tarn.17 820 m |
| Drok-ri | knoll | the pasture hill | -2560, 5536 | 2,297 (+210) | 6.1 km SSW | herders; tarn.18 900 m; wide view (.75) |
| Ngonpo | lake | blue: by blue water | -1984, 7104 | 2,274 (+188) | 7.4 km SSW | on tarn.19 (0.55 km2, 3.2 m deep) |
| Chumig | spring | the spring, where a beck leaves the hills | -3968, 6304 | 2,238 (+152) | 7.5 km SW | beck.5 at 96 m; hidden (.04) |
| Dzo-ling | knoll | the dzo's place: the high pasture | -5408, 5472 | 2,403 (+316) | 7.7 km SW | herders |
| Ribo | balcony | the mountain | -8928, 384 | 2,224 (+137) | 8.9 km W | dry: no water within 3.5 km; wide view (.75) |
| Dongkar | balcony | white: the white house on the bench | -5504, 7104 | 2,363 (+276) | 9.0 km SW | a white monastery at its lane's head |
| Dar-ling | knoll | the flags' place | -7232, 5344 | 2,536 (+449) | 9.0 km SW | the highest; silk and paper in the web plan |

The web plan's work: Shar the east fields, Nub the west, Dzo-ling the yaks (LS/src/40h-ls-hamlets.js:13-15); Drok-ri "the high pastures", Dar-ling "the silk and paper village" (OHR/src/48-world-site.js:51-52).

**The tithe** (BUILT). A farming household gives two thirds of its surplus grain (TUNE:35, 80), herders 62 % of their dairy (:81), Dar-ling 90 % of its paper and silk (:87), of 5,200 kg paper and 700 kg silk a year (:85-86); the ring 251 t a year (PROP:295-297). Back come salt, tea and tools (:80), prints, "a healer's or a teacher's day" (PROP:102-103). Harvest hands go in and home the same day (PROP:97-98). The headmen's standing business is "harvest_tithe_and_irrigation" (GO/ov_monastery_affairs.gd:28), the nearest thing to a quarrel. Quarrels: OPEN.

**Festivals** (BUILT)
- The festival of the register, every seventh day: at dawn the great thangka (the wheel and its eight seals) is unrolled down the White Palace; butter lamps that night; four programmes, a week each in turn: the cham, the procession, the great debate, the valley's day (turnout 1, .7, .5, 1) (LS/src/40-ls-plan.js:422-438). 150 valley folk come (:498), in white cotton tents with blue applique, tsampa and butter tea on the fires (LS/src/89y-ls-festival.js:3-5, 33).
- Godot instead has one yearly Cham of the Cataclysm, day 180, 08:00-16:00, in five acts, "The Age Before" to "The Vow of Remembrance" (GO/ov_monastery_cham.gd:2-16, 24).

**Shingkha and the Geomancers' lodge** (BUILT; no lore text)
- The lodge stands in Shingkha, outside the walls (GO/ov_monastery_ops.gd:10, 21): an open pavilion 11.5 x 9.0 x 8.4 m, ochre plaster piers and parabolic arches, a cobalt and emerald mosaic frieze, a 16-point compass floor, a terracotta dome with a turning brass astrolabe ring, hanging plumbs, a blue-flame brazier (godot/tools/build_longsong_world_props.py:1214-1300).
- Its business: "vault_inspection_and_ear_telemetry" for Yuni (GO/ov_monastery_affairs.gd:26); reading the valley's ley lines (GO/ov_monastery_interact.gd:183); selling lamp oil and relic seals (GO/ov_monastery_ops.gd:76); passing on Yuni's Gifts of Esteem (GO/ov_monastery_econ.gd:252); naphtha under "Lease IV" at Pinnacle Rock (godot/pinnacle_rock/pr_sim_layer.gd:62). Two trains start here, the Lamp-Oil Mule Train to Gordar and the Field Train to the Lease IV conduit, under Survey-Factor Zuniga Korr (godot/girder/gi_nomad_camp.gd:129-141; godot/mavs_refuge/mr_nomad_camp.gd:113-125). Geomancers are "semi-mystical ley-line mineral diviners" (core/region/GEOMANCER-SCOPE.md:17-18); only they and the Monks may enter Yuni's Vault (LORE:814, CANON).
- The web plan puts the lodge INSIDE the ward, "the one place inside the wall in Yuni's style, as a guest's house" (LS/ROOMS.md:66), signed "Guests of the Order, from Yuni. Knock; wait." (LS/src/64-ls-monastery.js:247).

## C. The Sultanate, and the Order's place in it

**History and rulers**
- CANON (LORE:611-630). After the Cataclysm the people of Theodiga and Strongbow founded the kingdoms of Gihon and Erewhon (which founded which: OPEN, :1764). About 800 years ago the Lizardmen broke Gihon; Erewhon, the eight Orders and the Black Ninth turned them back. Samyu I of House Kolariji became first Sultan. The Monks, who "had mobilised great resources and manpower from the northern lands", got "the title to the Oidong Valley in perpetuity", to steward its resources on the Sultan's behalf. Qiblai and the Prismarchy were founded to guard the eastern frontier. The Black Ninth, declared heretical, later poisoned Andhoni III at his son's wedding. Named Sultans: Samyu V (dulcimer), Davit II (philosopher), Nathan IV (the Kold-Lod gold mines), Danyu "the Gardener", Rishtowar VII (died about 400 years ago).
- CANON. The present Sultan is tremendously fat, carried by four, a prodigal spender with ledgers in the red; his Grand Vizier despairs (LORE:707). His name: OPEN (LORE:1764-1765). The heir sits at Pher (LORE:712).
- PROPOSED (LORE:631-642; CIT/PLAN.md:230-232, 363-376). The palace is 194 years old, built by Nathan IV; this is its seventeenth reign, 22 years so far.
- Money: the qud, a 4 g gold coin, twenty to the Talent; a day's wage about 54 quds (LORE:593-596, CANON).

**The faith and the council** (CANON unless marked)
- The Decree and the Broken Wheel (LORE:643-656): scripture is Kubla Khan kept by sound alone; each turn of a prayer wheel sings the Song once; sung whole it will mend the Wheel (the Station in the sky). Sacraments honey and milk; the kora walked three times, eyes lowered. The Monks keep the English text with its author's name, "and say nothing" (LORE:704-705). The Station's passes are holy hours (QK/PLAN.md:109-110, PROPOSED).
- The Prismarchy: eight abbots, each a Prismarch, in the Rainbow Temple at Qiblai (LORE:657-685). Spokes clockwise from north (QC/WORLD.md:9-12): 0 crimson, the Flashing Eye (scouts on the Rift); **1 saffron, the History Monks**; 2 gold, the Beacon; 3 green, Viridian Thought (tea); 4 turquoise, the Iridescent Order; 5 blue, the Azure Dream; 6 violet, the Violet Storm (sword and bow); 7 white, the White Lily (medicine). No Prismarch's name was found: OPEN. The Sultan's seat in their hall is kept empty (QK/PLAN.md:131-132).
- The saffron monastery in Qiblai (the owner, 2026-11-16, QC/PLAN.md:105-110) is the Order of Longsong's: about 300 monks (PX:397); its Prismarch sits on the council; it takes an eighth of the council's income; blue trim, a parabolic gate between blue-banded pylons, the toron spire, two drum halls with electric lanterns. Beside it the Library of the Open Record (the owner, 2026-12-07; QK/PLAN-GRAND-CHAPELS.md:96).
- For Longsong itself the owner asked for "a new Grand Library building" (QK/PLAN-GRAND-CHAPELS.md:231-262): 35.6 m, five storeys of stacks, 81 desks, 36 shelves of lore, 960 boxes; built as a record, not placed. **The Order's grammar** (:237-241): whitewashed battered cubes on granite, saffron only inside and on the top storey, blue bands and cones, drum halls at the corners, the parabolic gate; never a dome, minaret, chhatri or bastion; the wheel and deer is Qiblai's alone.

**Fealty and esteem**
- CANON (OHR/PLAN.md:13; PROP:107-114, 455-457). In theory the Order leases the valley, in practice it runs its own affairs. Once a year the Order sends the Sultan a **grant of fealty**; the Sultan answers with **grants of esteem** (gold leaf, silk, titles, coin). Fixed by tradition, never priced.
- BUILT (TUNE:51). Fealty: 30 books, 400 kg paper, 80 kg silk, 4 kg saffron, 20 lenses, about year day 94 (early April). Esteem: 6 kg gold, 40 kg silk, 300 kg tea, about day 124 (early May). Both run with the Sultan's citadel (core/region/data/east-rift.js:12). Qiblai has its own yearly pair, days 210 and 230; an eighth of that esteem goes to the Order's house there (core/region/data/xan-tune.js:358, 905-907).
- BUILT otherwise in Godot (GO/ov_monastery_econ.gd:233-262): both come IN to Longsong. "Gifts of Fealty", every 36 h, six yaks, from the hamlets (Shingkha & Serpo), Keepwell, White Gills, the Singing Gjar and the "Qiblai Eighth-Order Treasury": 80 barley, 35 butter, 40 lamp oil, 30 yak wool, 25 bark paper, 420 silver. "Gifts of Esteem", every 48 h, five horses and a palanquin, from the Prismatic Orders, Yuni (via Shingkha), Skywatch, the Izani chancery, Ys and Dalab: 32 incense, 24 pine ink, 30 tea bricks, 6 relic seals, 650 silver.

**Trade**
- BUILT (TUNE:48-50; PROP:62-67, 105-106). A caravan of 24 each month, 23 days each way, 4.5 t a load, to Qiblai (568 km, QC/WORLD.md:44). In, by daily need: salt 130 kg, tea 34, iron 9, gold leaf .02. Out, a day: .12 books, 4 kg paper, .8 silk, .02 saffron, .6 lenses. Never grain. The Order has no heavy industry (CANON, OHR/PLAN.md:14-15). The East Rift trades direct only with Iziz, Yuni, the Dasri and Dalab (PX:467-469, CANON).
- BUILT in Godot (GO/ov_monastery_econ.gd:194-231): trains of tea, salt, lamp oil and ink from Xanadu; Dar-ling's paper; salt and wool from the High Rift; an Order envoy; a pilgrims' supply train; the Rare Devisers of Theodiga. Books go to Yuni, Iziz, Dalab, Ys, Verge, Keepwell and Qiblai (:265).
- CANON: two or three Monks at the White Gills pass travellers' news to Longsong (biomes/gills/PLAN.md:474-477).

**The road**
- CANON: "there is no rift line in oidong valley, just a road" (OHR/src/48-world-site.js:70-72). BUILT: 473 km from Longsong to Strongbow's top, a han every 25 km; the Order's road up to the Caldron House (306 km), Mirror Grange (137) and Singing Gjar (284), a rest house or teahouse every 12.5 km (OHR/README.md:43-47). Strongbow is the Sultan's, with his 5 % toll (PX:472, CANON; SI:194).
- CANON count, PROPOSED sites (Ruling #64, CS:93; SI:198-204): nine Sanctuary Stages, 4,450 people, tolls to Longsong, west to east: Chorten-Gate (420); Potch-Pass Ferry (380); Mirror-Shore West, Tso-Nub (750; carp, lotus silk, paper pulp); Lower Vent Baths (320; hot springs, physic garden); Mid-Lake Causeway, Tso-Kyil (850; halfway caravanserai); Saffron Bench, Gur-Thang (680; saffron, tea); Cloud-Ford, Sprin-Zam (650; the bridge, a bell and type foundry, 50 km west of Longsong); on the north rim the Cold Hearths Camp (180) and the Yak Kharka (220). Not built.
- The danger: the Black Ninth in the Dry Hollow, 406 km west-north-west, with a sub-camp on the valley road, takes "the Sixth" (XK/PLAN-BANDITS.md:29-54). PROPOSED: the Keeper of its inventory "was a novice of the History Monks, taken with a cartload of books eleven years ago. No ransom came" (BN bn_PLAN.md:80-82).

**The envoys' day at the palace** (PROPOSED names and hours, CIT)
- **Tarsḍē**: the Envoys bring their gifts, eleven till half past twelve; dinner in the Hall of the Two Horns, six till nine (PLAN.md:498). In the Room of Gifts the Sultan, Vizier, Treasurer and Chamberlain receive; the Iron Republic, Yuni, one of Voth and **the History Monk** give (cd_sim_plan.gd:388-389). At dinner the monk sits at the lower tables (:390-391). The palace never uses the words fealty or esteem: OPEN how the weekly gifts and the yearly grants join.
- One monk "of the Historians, from Longsong" lives in the Envoys' House (cd_sim_plan.gd:311-312): a white lime room, five metres of saffron silk, an open blank book, corded books he never opens, raked sand (cd_words_state.gd:207-210, 447); a doorway with two black lines, "what is told" and "what happened" (:191). "In Longsong one begins to trust them when there is a gap" (cd_talk.gd:620).
- In the Chancellery lies the yellow ribbon of the grant: "To the History Monks, for what they did. Oidong, to look after, for ever." (cd_words_state.gd:62; PLAN.md:387).

## D. The calendar

- CANON. A day is 24 h, the year 365 days, tilt about 23 degrees, southern hemisphere. Months are Earth's, worn: Janavari, Pepravari, Mārccu, Ēpral, Mē, Jūn, Julai, Ākasṭu, Ceppaṭampar, Akṭōpar, Navampar, Ṭicampar (LORE:38-39; godot/data/sky/sky.json).
- **The week** (LORE:778): Sanḍē, Manḍē, Ṭyūsḍē, Vensḍē, Tarsḍē, Firaiḍē, Sa'arḍē. The sims and the palace count from Manḍē as day 0 (CIT/cd_sim_plan.gd:25; BN bn_plan.gd:17). **Vensḍē is their Wednesday, Tarsḍē their Thursday.** The game starts at the southern spring equinox, 17 Ceppaṭampar, the day after a Double Dark (LORE:39): a Manḍē (derived from sky.json).

| Day | The palace (CIT/PLAN.md:493-501, PROPOSED) | Longsong |
|---|---|---|
| Manḍē | the Petitions, 10-13 | |
| Ṭyūsḍē | the Divan; the great wash | |
| Vensḍē (Wednesday) | the Waters: channels scoured, no fountain till noon; bath day | |
| Tarsḍē (Thursday) | the Envoys' gifts, 11-12:30, and dinner, 18-21 | |
| Firaiḍē | muster, the ledger read aloud, pay, market | |
| Sa'arḍē | the Feast, 19-24 | |
| Sanḍē | **the Song sung whole**, 10-12:30: the week's holy day | **the festival of the register** (weekday 6, core/simulation/77-sim-3-actors.js:43; derived) |

- The Black Ninth takes its toll on the road on Sa'arḍē and keeps its own rite, the Turning, on Sanḍē at 19:30 (BN bn_PLAN.md:171-179).
- CANON (LORE:777-783). The Count is 7 x 13 = 91 named days; four seasons of 91 plus the Day Outside (no work, contracts or oaths); the Double Dark, Van Sanḍē, every 91 days; the Round, 91 years; the Long Count since the Flood, for whose tables the Order "would give anything".
- CANON (LORE:36-39). Spring equinox at the start, summer solstice on year day 350; eclipses of up to two hours a day for about two and a half months round each equinox. At the palace 08:24-10:24, "the Morning Dark" (CIT/PLAN.md:122).
- The valley's year (BUILT, TUNE:47, year days): harvest 15-45, High Rift harvest 25-50, saffron 60-80, summer pasture 290-60, silk 300-30.
- **The year's number: OPEN.** "At least 1000 years" since the Ancients fell (LORE:140); a common calendar is an open question (LORE:1773).
- Hours. Longsong's bells: 5 Dawn Matins, 12 Midday Offering, 16 Afternoon Chanting, 19 Vespers, 23 Night Watch (GO/ov_monastery_affairs.gd:21); the Vault's watch turns every 4 hours (:11). The palace: horns at 6 and 18, a gong at noon, a drum every other hour (CIT/PLAN.md:640-641, PROPOSED).
- Pace: a game day is **72 real minutes** (the owner, 2026-12-13; godot/krator/game_pace.gd:25-27), so a game hour is 3. Steps: pause, 1x, 2x, 5x (:54). Folk walk 1.43 m/s, porters 1.2, carts 1.4, caravans 1.3 (:29-35); the player runs 4.4, walks 1.9 (:59-60): Shingkha is about 3.5 minutes' run, Dar-ling 34 (derived).

## E. Names

- Tool: KSimNames.draw_person(scope, id, culture, sex, rank, kin, seed) (godot/krator/ksim_names.gd:42), twin of KNAMES.person (core/names/README.md:7-15). **`typed` is what players see** (the owner, 2026-11-30, :12). Cultures: `xanadu` (also `qiblai`), `historians`, `orders`, `geomancers` (= yuni) (core/names/36-names-for.js:25-26). There is no `oidong` culture: valley folk draw as `xanadu`.
- CANON rules (the owner, 2026-11-30; core/simulation/PROPOSAL-NAMES.md:253-267). Xanadui: **two names, no surname**: an Ancient given name worn into Xanadui and a word-name (Roj Ghol, Rose Gold). Courtiers take Sar-. Only the Sultan's line and merchant houses have a family name. Sounds: t d retroflex, f > ph, v > w, h > x, k > q before o u, z > j, s- clusters broken, final -n nasal. Given names are sexed; **the word-names serve anyone** and can stand alone as a by-name.
- History Monks: Brother or Sister, a chronicler's or sage's name, "of Longsong"; Oidong-born juniors say Sar. The whole list (core/names/30-names-cultures.js:226-242): Bede, Froissart, Gibbon, Tacitus, Sima, Khaldun, Laozi, Zhuangzi, Mencius, Basho, Avicenna, Rumi, Biruni; Sisters Herodotus, Anna, Pepys, Murasaki, Ban Zhao, Hypatia, Rabia. The colour Orders: Barādar or Sisaṭar and a word of the Order's teaching (core/names/34-names-more.js:7-27).
- Villages sound Tibetan (Shar, Tsomo, Dongkar); rivers Persian-Arabic (Bīruk al-Ghaym) or worn English (Solṭ Riwā).
- **Forty drawn** (typed form; culture xanadu, ids oidong-valley:n; f/m is the given name's sex). f: Meggã Galorī (glory), Elsī Thandar (thunder), Pharīdā Solt (salt), Mishel Āis (ice), Patrishā Rīph (reef), Sasīliyā Xārd (hard), Phalorans Xāi (high), Ewlĩ Sitār (star), Jĩ Satorm (storm), Joi Wāild (wild), Tamārā Satrõ (strong), Īwā Sã (sun), Jojaphĩ Gares (grace), Kāthrĩ Wilo (willow), Oliw Sakāi (sky), Ã Satõ (stone), Amāndā Kale (clay), Liddiyā Embar (ember), Elã Ward (word), Kalarā Silwar (silver), Xariyat Mũ (moon), Xedhar Tāid (tide). m: Yūjĩ Niyū (new), Remand Darīm (dream), Gāi Riwar (river), Līam Siwipht (swift), Roland Pheth (faith), Pheredrik Sitār (star), Gilbart Gare (grey), Ānthanī Sawīt (sweet), Jonathã Worm (warm), Worã Nāit (night), Kiristaphar Dask (dusk), Xenrī Balū (blue), Māikal Parl (pearl), Lāyanal Embar (ember), Ārcibol Pharn (fern), Jak Sīd (seed), Ewã Sõ (song), Winsant Wotar (water).
- Neutral by-names: Lek (lake), Phom (foam), Rok (rock), Dõ (dawn), Lāit (light), Sano (snow), Kalaud (cloud), Rẽ (rain), Rūt (root), Līph (leaf), Bhol (bold), Lak (luck), Pīs (peace), Qoppar (copper).
- **Taken, avoid.** Lore: Samyu, Andhoni, Davit, Nathan, Danyu, Rishtowar, Kolariji, Lu-Tze. Palace: Nāijal Xop, Ḍoris Garĩ, Gwẽ Garĩ, Xiyūgo Xāi, Xanā Xāi, Siṭīwã Rīḍ, Gares Lek, Me Ṭarū, Dulsī, Rubī Ḍe, Annā, Barūs (CIT/cd_sim_layer.gd:67, cd_words.gd:65, 158-159, 192, 227, cd_words_house.gd:92, 230, 256-258, cd_words_state.gd:374). Zuniga Korr (Shingkha); Novice Tashi (openworld/xanadu-sphere/handoffs/notes/oidong-longsong-pass-report.md:12). The Black Ninth goes by office: the Shadow Abbot, the Purse, the Tongue, the Hand, the Keeper of the Left-hand Book, the Host, the Guest, the sweeper. The Vault's inmates: The Hungry Hour, The Bell That Rings Backward, The Unfinished Fire, The Moth of Many Eyes, The Falling Drop, The Second Sun, The Smiling Door (GO/ov_monastery_vault.gd:42-70).

## F. Kits and signs

- **The valley's own kit** (BUILT, GO/kit/ov_kit.gd:59-72, no pack needed; metres): ov_farmhouse_a 13x11.5, _b 16x13.5, _c 19x15, ov_cottage 10x8.5, ov_byre 12x9, ov_haystack 5x5, ov_hayrack 8x3, ov_mani_wall 13x3, ov_darchor 6x4 (flag poles), ov_lhakhang 15x18 (village temple), ov_kani 7.5x4 (gate chorten), ov_chukhor 4.5x8 (water prayer wheel). Missing: interiors, opening doors, people, lamps, a cantilever bridge, a watch tower, a dzong (GO/kit/README.md:49-55).
- **What ov_village.gd draws** (GO/ov_village.gd:50-65, 105). Xanadu: xa_farmhouse, xa_poor_a/b/c, xa_mid_a/b/c, xa_granary, xa_dairy, xa_pens, xa_teahouse, xa_wayside_shrine, xa_farm, xa_corral, xa_watermill, xa_windmill, xa_temple, xa_monastery_white, xa_apiary, xa_boatshed, xa_fish_racks, xa_fishponds, xa_net_loft, xa_orchard_plot, xa_ghat, xa_dugout, xa_vault_pavilion, xa_smithy, xa_workshop. Qiblai: qb_row_poor, qb_row_mid, qb_corner_house, qb_row_rich, qb_workshop, qb_bakery, qb_butcher, qb_weaver, qb_brewhouse, qb_granary, qb_shrine, qb_chorten, qb_wheel_house, qb_gate_temple. The Order's saffron is about sRGB (0.91, 0.56, 0.12) (:107).
- Unused Xanadu pieces fit for a landmark (godot/data/kits/kits-manifest.json, kits.xanadu.order): xa_bridge, xa_river_span, xa_watch, xa_lighthouse, xa_stupa, xa_lhakhang, xa_wheel_house, xa_stepped_tank, xa_baradari, xa_kiosk, xa_ice_cave, xa_amphitheatre, xa_quarry_yard, xa_kiln_yard, xa_dye_works, xa_loom_house, xa_reeling_house, xa_saffron_house, xa_tea_factory, xa_caravanserai, xa_ruin_s/m/l, xa_plunge_pool, xa_lily_pond. Megaliths and eye-stones are Godot-native (godot/krator/kmegalith.gd).
- **Packs in this checkout** (checked): godot/data/kits/ holds only the manifest. xanadu.glb and qiblai.glb are absent and git-ignored (.gitignore:81, 84; made by tools/kit_pack.py --export-glb); without them plans, fields and the valley's own kit are still drawn (GO/ov_village.gd:34-35). All ten godot/data/oidong/*.glb (among them shingkha_geomancers_lodge, longsong_cham_stage, longsong_procrastinator_wheel), godot/data/xanadu/xanadu_oidong_trailside_kit.glb and the stations' .bin files are LFS pointers.
- **Signs** (godot/krator/kscript_plaques.gd): order_sign_mat(title, line, bg) (:652), the Order's lacquered door tablet: indigo-crimson ground, gilt and red borders, the sigil (an eight-spoked wheel round an hourglass), six large and seven small seal glyphs seeded by the text (:640-649). Also Qori (:105), Vothic (:273), Talei (:394), Eternian (:497). **No Xanadui and no Yuni script here**; the Black Ninth cut its Xanadui signs with its own tools/make_script.py (BN bn_README.md:47).

## G. Contradictions and open questions

1. **Sites.** The web ring and the accepted Godot sites differ: Shingkha 8.5 km out against 0.9; Drok-ri 12 km north-west against 6.1 south-south-west; Serpo 5.5 km against 1.5; Dar-ling "5 km down the valley, by water: mulberry, the silk house, the paper mill" (OHR/PLAN.md:72) against a dry knoll 449 m up. The region's plan and sim have not followed (OHR/KNOWN_ISSUES.md:39-50); hamlets.json still says PROPOSED.
2. **The river has two names**: Bīruk al-Ghaym (LS, OHR docs) and Solṭ Riwā, "the Solt" (Godot data; OHR/tools/valley_land.py:16); older, Lõsõ-bi Siṭrīm (LS/PLAN.md:35).
3. **Three hamlets lie over a river that no Godot script bridges** (grep of GO: no bridge, ford or ferry).
4. **Sanctuary rule against the drawer**: GO/ov_village.gd:61-65 can place a qb_butcher (one xa_poor_b in three) and a qb_brewhouse; PROP:77-78, 90 gives herders meat.
5. **The gifts**: yearly, to the Sultan and back (canon); every 36 and 48 h, both into Longsong (Godot); weekly on Tarsḍē (the palace).
6. **The Cham**: danced in the weekly festival, but for the debate's week (web, LS/src/40-ls-plan.js:428-431), or once a year on day 180 (Godot).
7. **The Geomancers' lodge**: in Longsong's ward (web) or in Shingkha (Godot).
8. **The Order's cones**: blue tile (QK/PLAN-GRAND-CHAPELS.md:237-241) or terracotta, "no blue tile" (LS/README.md:73-74).
9. **The Grand Library** is asked for but not placed; it has 81 desks for 600 monks and 160 novices (LS/README.md:88-90).
10. **Salt** comes from the High Rift in Godot (GO/ov_monastery_econ.gd:207-212), by Strongbow in the survey, which finds none in the valley (SI:192, 204).
11. **Strongbow** stands at the valley's west end, over the Cataract (OHR/README.md:29); XK/PLAN-SCRAP.md:5-6 says east.
12. **Numbers**: rain 188, 988 or 1,353 mm and air 1 to 1.24 atm (BO/BIOME-API.md:9-13; BO/KNOWN_ISSUES.md:11); the road 469, 473 or 481 km, 19 or 23 days; the house 1,344 (LS/README.md:88) or 1,500 (MN:68); the ring 3,279 or 3,524 (MN:68); Longsong's own grain "about a quarter" (LS/README.md:82) or 9 % (PROP:58-60).
13. Skywatch has its own day names (godot/skywatch/sw_sim_layer.gd:280-283).
14. The extraplanar cross over only in Ancient's Valley and at the Begging Bowl (LORE:764-767), so an anomaly here must be less than a crossing.
15. LORE:831 still puts Longsong at px 954,1296; it moved on 2026-11-11.
16. Not yet canon: the High Rift's names, the nine stages' sites, the ley stones.
17. **OPEN**: the Sultan's name; what the Black Ninth and the eight fell out over; what the Monks do with Oidong's resources beyond keeping them (LORE:1764-1765); where the pre-grant outpost stood; what valley people call themselves; their quarrels; any Prismarch's name; the year's number.
