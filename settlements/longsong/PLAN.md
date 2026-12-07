# Longsong — the plan

The brief (the owner, 2026-10-19): build Longsong in situ: find it on the scale map and pick a location nearby,
close to a river or stream, with a suitable hill to build on; the Oidong biome; the architecture a mix of Tibetan and
the Order's style of the chapterhouses, **with no Sahelian mud or rammed-earth construction**; the decor as if
Buddhist monks ran the SCP Foundation; in the forbidden lower depths many artifacts, among them **the
Procrastinator**, a gigantic prayer wheel with glowing glyphs that keeps several malign entities and objects sealed by
slowing their time to a virtual standstill (only the eldest monks know the full extent of what it protects them
from); the monks are known to speed and slow time; some practise a kung fu fast as lightning, and there are rumours
of more advanced techniques. `BLUEPRINT.md` (2026-10-15) remains the programme of rooms.

## 1. The site

**On the river (map 5.1; the owner, 2026-11-11).** Answer 10 of `openworld/PLAN-SETTLEMENTS.md`: "Move the pin onto the
550 m³/s river." On map 5.1 the r105 is the **Bīruk al-Ghaym**, ~550-580 m³/s and 112 m wide, running west-north-west
(bearing 299) down the valley floor to the highland lake 60 km west. The pin (model edit 5.1e7) is now **px
1228.88,1621.23**, the rock 356 m south of the river's centre as the world draws it (its 1:1 line runs ~150 m south of the model's vertex), 11.7 km from the 5.1 pin's old place (1226,1626):
- **The frame turned 28.6 degrees** (`LS.SITE.rot`): the page's x runs along the river (up-valley, bearing 119) and its
  north across it (bearing 29), so the Great Gate still faces the water and the sun's side. `LS.toWorld` and `LS.toPage`
  turn between the page and the region cut; the sky's landmarks are turned with it (`LS.pageBearing`). The sun's arc
  stays in the page's frame, as it was drawn (its noon 28.6 degrees off the true north).
- **The river is ~100 m in front of the gate** (its south bank; the centre ~360 m north of the rock, in a trough ~16-20 m down; the mills and the Mirror take their water from a beck off the southern apron, the owner's choice of 2026-11-11): the bridge over it
  (`LS.BRIDGE`, its length from the river's width) is a bridge over a big river; the track north of it was moved past the
  far bank.
- **The cut is 5.1's** (`tools/cut_region.py`: a 120 km square round the pin at 500 m cells, extract_region.py on the
  model's data), replacing the 4.21 cut of 2026-10-19 described below. The valley floor here is flat (15 m of relief
  within 2 km).
- The open world plans the same spot: `openworld/oidong-highrift` (its ring's three near villages are the page's spots,
  turned onto the compass).

The rest of this section is the 4.21 site (2026-10-19), kept for its reasons.

**Where the model has Longsong.** The scale model (4.21) marks Longsong at px 957,1294 in the geographic region
'Oidong Valley' (px 725-1035 by 1234-1350, a 620 km trough running west-north-west), whose floor lies at 2,000-2,200 m
between walls rising to 5-5.5 km. Two streams run down it: the **Longsong stream** (*Lõsõ-bi Siṭrīm*, r105, the
model's name in Xanadui; 90 km, ~43 m³/s at its mouth, into the highland lake at 2,000 m 40 km west) along the foot of
the southern wall, and the *Solṭ Siṭrīm* (salt stream, r252) along the northern side; between them a medial swell
(~2,190 m). The marker sits on that swell, 8 km from either stream, on ground that rises 125 m over 8 km: no hill and
no water.

**The site chosen: px 954,1296** (world 0,0 of this page = region metres -2,000, 2,080). On the apron south of the
Longsong stream, 7 km west-south-west of the marker, where the stream runs straight east-west (z ≈ 1,790 m in the
region's frame for 3 km) and the land rises gently south (~3 %) to the valley wall 4 km off. Its virtues:

- **Water in front, mountain behind**: the stream passes 90 m north of the Great Gate (the bridge is the first
  threshold); the valley wall rises behind the rock, where the Vault digs in.
- **It faces the sun**: Krator's settlements lie near 40 S, so the sun is in the north. A north-facing White Palace is
  lit all day, as the Potala's south face is at Lhasa; the Oidong kit's light (sun at azimuth 305) shows it.
- **The hill**: the model's 4 km cells hold no hill here (nor anywhere on the valley floor), so the rock is authored
  finer than the cells, as Pinnacle Rock's gorge is: **Longsong's rock**, a granite knoll 320 by 210 m standing
  40 m over the ward (`LS.ROCK`): a level top for the palaces, a steep north face the Great Stair climbs, a cliff on the
  east (the hermits' cells), terraces on the west (the physic terraces), a slope south to the rear gardens.
- Nothing in the model's data argues against it: the climate (Cwb-like, ~1,035 mm of rain, a mean of 11 C at the
  marker) is the valley's; the apron is outside the stream's carved bed (the page checks no water inside the walls).

**The marker moved (2026-10-19).** The owner moved the model's Longsong marker onto the build's site: px 957,1294 to
954,1296 in the Scale Model's settlements collection (doc `sq80bzd7ep`), and in the repo's snapshots of that collection
(`region/source/settlements.json` here, Pinnacle Rock's, the two open-world demos') and this page's region cut
(`region/data/region.json`). The page itself still does not write to the model's store.

## 2. Decisions taken (2026-10-19)

- **No earth.** The chapterhouses' Djenné vocabulary (banco, toron, laterite) does not come to Longsong: where they are
  earth, Longsong is granite and lime render. Kept from them: the parabolic gate between pylons, the paired drums,
  the drum hall under a tile cone with a lantern, round relief-ringed windows, the curved arcaded galleries, the
  blue-and-white string course, the Order's spire and bell (a granite spire, not a Sankore mud spire), the electric
  lamps, an earth palette's restraint with the Order's blue as the only strong colour (and its saffron in the cloth).
- **The massing is the Potala's**: the ward at the rock's north foot, the Great Stair zigzagging up a 40 m white base
  (three runs, each in its own band stepping back toward the wall as it climbs, landings at the turns),
  the White Palace (four and five storeys) round the open Debate Court, the Great Assembly drum rising through it, the
  Red Palace (nine storeys) behind and over it with the gilded roofs, the Eastern Watch at its east end.
- **The SCP register in the Order's terms**: designation `LS-nnn`; the classes are the keepers' own words (STILL,
  SLOWED, HELD, UNWRITTEN); every containment carries a plaque (designation, class, name, procedure) in the Order's
  book hand with its evidence marks (seen, said, inferred); seal strips on every sealed door; the Order's sigil (a
  wheel of eight spokes round an hourglass) marks what is held.
- **The Procrastinator** is the deepest room: a drum-shaped hall 62 m under the ward and south of the Vault, reached
  only by the Long Stair. The wheel turns once in three minutes and is never stopped; the seals run at 1/10,000 of the
  keepers' time. Seven of the eight seals are on the register; the eighth is open and blank (the register says: do not
  inquire). Lore: LORE.md 6.15.
- **The kung fu and the rumours** are the life layer's: the operatives' drill at lightning speed with afterimages; the
  master of arms who steps through time (every 5-7 s he is elsewhere within 9 m) and slows the petals round him.

## 3. The order of work

| Stage | What | State |
|---|---|---|
| P0 | the site: the cut, the rock, the ward's terraces, the stream and bridge, the lotus pond, the Oidong kit on the model's land, the far land | done |
| P1 | the monastery's massing from the blueprint on the kit (gate, ward rows, stair, White and Red Palaces, drums, Watch, roofs, chortens, wheels, flags, lamps) | done |
| P2 | the Vault and the Procrastinator; the containment's dress | done |
| P3 | the life layer's scaffold: the people, their schedules, the drill, the master | done (placeholder figures) |
| P3b | the exterior revision toward the chapterhouses' neo-African forms, the new outbuildings (`ROOMS.md` sections 1-2; owner, 2026-10-19): the brick drums under terracotta cones and lanterns (the Assembly, the Hall of Hours, the Observatory, the Lower Gate's pair), the Debate Court's brick arcades with parabolic heads, the gate's pylons in glyph panels, the mosaic course everywhere, the red limewash, the Printing House as a small Archive, the Eastern Watch as the louvre tower, the Hall of Forms, the Chapterhouse Court, the mani wall, the chorten garden, the Garden of Held Water | done |
| P3c | the farms and gardens (`ROOMS.md` section 5; owner, 2026-10-19): the fields, terraces, pools, groves, orchards and beds as records on the Crops kit (`40b-ls-farms.js`), drawn with the library's crop cards (`85-ls-farms.js`); the leat and the mills, the herds | done (placeholder yaks) |
| P4 | interiors on `kits/interiors`, room by room from `ROOMS.md` sections 3-4, (the Assembly Hall's skylight columns, the library, the cells) and furniture from `FURNITURE.md` on the catalog | done 2026-10-19: 320 room records (`40c`), furnished on kits/interiors with layouts (`57a`), baked (`bake_interiors.py`), drawn a floor at a time under the cutaway (`87`); the NEW pieces in the catalog; what is left: `KNOWN_ISSUES.md` |
| P5 | the people on `core/simulation` and `core/charactermodels` (the Order's robes), the night (butter lamps, the generator's bulbs), the festival day (the thangka, the pilgrims' camp) | P5a done 2026-10-19: the day and the night (`89x`: the sun on its arc by the host's hour, the sky, haze and light with it, stars and the giant's light, the generator's bulbs and the butter lamps behind the palaces' windows on core/atmos's glow, the rooms' own lamps); the people's records made (the Order's four sets and Xanadu's two in `core/charactermodels`); P5b: the people on `core/simulation` (`40d`: the walk graph, places and roles; `68` draws SIM.pose), 1,344 of them, the nearest dressed in their own `core/charactermodels` records (`40e`, `69`); P5c: the festival of the register every seventh day (`89y`; the schedules in `40`, on SIM's week in `40d`), the thangka hung, the valley in, the camp pitched |
| P6 | the ward on `core/city` (its lanes and lots), the valley road joined to the open world's network, the gallery entry | to come |
| P7 | **the Grand Library in the lower ward** (the owner, 2026-12-07; `kits/qiblai/PLAN-GRAND-CHAPELS.md` section 11): the Order's new library, generated on the temple record in the Order's grammar (`kits/xanadu/extra/88we`, `XTEMPLE.orderHouse('library')`), on the plot x -81.5, z -175 (57 x 36 m, the lowest terrace, its door east onto the avenue, beside the paper mill and the printing house). It "replaces white palace's": the White Palace's reading rooms and closed stacks become **the Order's own archives**. **The 700 are split** [owner]: the `library` place (STUDY_IN, cap 700) stays in the palaces as the Order's archives and scriptorium, for the 600 monks whose work is study; the 50 lay scholars (and whoever visits to read) study in the Grand Library, which seats 81 | placed 2026-12-07 (`claude/longsong-drum-fill`): the record `grand-library` (`40`, kind `orderhouse`, turned so its door faces east), drawn by `85i` from the Xanadu kit (`XAK` with `temples=True`; `xa_order_house` variant 0, centred on its lot), exported with the monastery (`94`); the place `grand-library` (READ_IN, cap 81) at its door for the lay scholars; the `library` place renamed the Order's archives and the scriptorium, the White Palace's reading rooms named the archives. **Still solid**: the kit's temples have no way in yet (its step T3 marries a temple to its hall), so the walker goes round it and the scholars go in at its door; its hall, gallery and desks come with T3 |
