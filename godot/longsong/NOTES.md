# Longsong as built: what the rooms hold, and the numbers they must agree on

`PLAN.md` says what the house is; this file says what stands in it. One table of numbers, one table of deeds, then a paragraph for
every zone that is built. Whoever builds a room reads the paragraphs of its neighbours, and adds one of their own.

## 1. The numbers (said in a note only as they stand here)

| What | How many |
|---|---|
| the old hall's pillars; those in the floor's stones; those that never moved | 40; 36; 4 (under the White Stair) |
| bundles; shafts to a bundle | 8; 5 |
| how long the Order has kept the house | "eight hundred years"; the tally in the Lower Glass stands at **797** |
| the sand | 5 grams a second, 18 kg an hour, 432 kg a day; **18 packs of 24 kg** |
| from the crown to the floor of the Lower Glass | 128.6 m; "a hundred and thirty metres" |
| the last forty metres, for a grain | forty minutes |
| the wheel | one turn in three minutes; 480 turns a day; 8 bars; it stands on 16 brackets |
| the niches; how many hold something | 8; 7 |
| strokes to a day; days to a line; years to a pier; piers | 5; 91; 100; 8 (room for three years more) |
| prints in the sand of the eighth niche | 9, coming this way |
| wheels in the Round; doors | 108; 8 |
| cushions in the Assembly | 740 |
| the Refectory's bowls to a sitting; sittings | 320; 3 |
| drawers in the Catalogue | about forty thousand |
| Brother Silence's vow; his portions | 61 years; 8 |
| monks; novices; elders | 600; 160; 40 |
| chapterhouses, this one among them | 19 |

## 2. Flags and deeds (`longsong.gd`, `DEEDS`)

| Ring | Any one of these opens it | Where it is done |
|---|---|---|
| 2 | `swept`, `ate`, `answered` | the hall (the broom); the Refectory; the Asking |
| 3 | `novice`, `carried`, `found` | the Hall of Forms (first form) or the School; the day carried to the crown; the four pillars in the sweepers' cupboard |
| 4 | `wrong`, `letter` | the Red Door; the letter that is for whoever finds it (LS-055) |
| 5 | `vouched` | the weigh-house, or a keeper at the Warden's Gate |

A broom in the bag (`carries("broom")`) opens rings 2 to 4 for as long as one carries it. `pan` is the pack of the day on one's back: from half past ten at
night until two it opens everything between the wheel and the crown. `felt` is on when one wears the hall's overshoes.

## 3. The Hall of Forty (`ls_z_hall.gd`)

- **Forty were gathered into eight bundles of five; four of the forty never moved.** They stand under the White Stair, holding it up, in
  the sweepers' cupboard (its door is in the stair's east flank). So four of the forty shafts in the bundles are copies, one each in the
  second, fourth, fifth and seventh. A copy has kept its paint. Finding the four is the deed `found`.
- **The broom** lies in that cupboard, behind the door.
- **Twelve clay windows**, high in the side walls and either side of the stair, are gifts of the twelve farming hamlets: *asked for their
  history, this is what they sent*. Each is filled with fired-clay signs with its own sign repeated down the middle. (Shar sun, Tsomo
  water, Ngonpo seed, Chumig way, Shingkha barley, Serpo rings, Nub hourglass, Lho mountain, Jang gate, Nyima star, Ribo giant, Dongkar
  house.) The three hamlets that do not farm sent cloth.
- **The brass of noon**: where the great window's wheel throws its shadow at noon on the equinox is inlaid in brass, over the floor and up
  nine steps, in pieces. On two days of the year they fit.
- Two hourglasses at the stair's foot, turned at the Opening and at the Closing; the hall's felt overshoes, sixty pairs; a crate for the
  Abbot, refused twice under two seals, both the Abbot's (it ticks); the week's board in the south-west bay; forty paper lamps in the
  south-east bay, which at dusk and in the Dark stand on the forty stones, the last four on the lowest step.
- No lamp hangs on the middle line, and nothing stands on it: from the door one sees to the head of the stair.

## 4. The Lower Glass (`ls_z_glass.gd`, `ls_stairs.gd`)

- **The stairs of the axis** are two, wound round one another and round the falling sand (r 1.42 to 4.38): going down one keeps the sand at
  the right hand, and nobody going down meets anybody coming up. Half a turn is 3 metres. The way down lands in the NORTH at world y 31,
  25, 19, 13, 7, 1, -5, -11, -17, -23, -29, -35, -41 and in the SOUTH at 28, 22, 16, 10, 4, -2, -8, -14, -20, -26, -32, -38; the way up is
  the same, turned half round. At y 40 only the way up arrives, in the north, under the trap in the Assembly's floor.
- One comes in at the bulb's neck, goes down to the crown platform over the wheel, out over a bridge to the north, and round the wheel once,
  eight flights, with the wheel at the right hand: a kora. Before each niche there is a landing with its number.
- **The signs on the wheel burn wherever they look at a niche, and go out where they face north.** Seven niches hold LS-001 to 004 and 006 to
  008's empty place; what is in them stands still at the moment it was brought in: nothing on that side of a net moves. (One: the Hungry
  Hour. Two: the bell. Three: the fire. Four, in the south: the second sun, behind blue glass. Five: the moth. Six: the drop, seen by a
  telescope. Seven: a door ajar. Eight, in the north: nothing, a floor of sand, and nine prints that begin in its middle.)
- **Daylight comes a hundred metres down with the sand**, and two mirrors turn it into the empty niche.
- **The wall is the tally.** Eighteen packs stand ready on the first pier. The ladder at the eighth pier leads to the last line.
- **The wink**: no bell may ring here. At each of the five bells whoever has the watch at the hole in the roof claps its lid to, for a breath,
  and all the way down the shaft the daylight goes out and comes back (`longsong.gd`, `_tick_wink`; lamps made with `z.star(...)`).
- **The sand slows as it falls** (`ls_thread.gdshader`): a blurred thread at the top, grains at the second stack, snow at the fourth, and in
  the cavern a pillar that hardly moves.
