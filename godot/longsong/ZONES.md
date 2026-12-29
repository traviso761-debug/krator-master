# The rooms still to be built: a brief for each

`BUILDING.md` says how. Measures are in each zone's own axes (x east, y up, **z south**), from `ls_plan.gd`: print your rooms and doors with `zl.py` before you begin. What a brief
fixes is the image, the light, the counts, the things other rooms rely on and the threads (section 0). The rest is the builder's to design, and should be better than what is written here.
A **book** `id` is a text written elsewhere (list at the end): set the book out where one would look for it, with a note that names it.

## 0. Threads: small things that are closed in another room

Nobody explains any of them. Whoever builds one end keeps to these facts, and leaves the other end alone.

1. **The day falls short.** Every night the sand weighs a little less than 432 kg (`keepers`: the weigh-house book; `silence`: the Elder of Weights keeps figures of their own; `cells`: the One Who Counts hears the wheel).
2. **Nine signed for the valley. Eight are buried here** (`chapels`: the ninth stone is unfinished and somebody is still working on it; `closed`: the Same Man asks for a chisel each time they are found;
   `readers`: the deed has nine names, two in one hand).
3. **Whoever comes next.** The ninth table (`readers`), the eighth fire that is laid and never lit (`kitchen`), the room called Ready (`closed`), the eighth niche (`glass`), the eleventh seat (`chronicle`): each kept for
   somebody. None of the keepers knows about the others.
4. **Twelve lamps in red glass** (`chapels`), and rings of old wax where seven more stood. Twelve of the house's people are in Voth. If one goes out, it is not to be lit again; one goes and tells Brother Silence (`silence`). One
   cell in the Sleeping House is empty and has a red ring on its shelf (`cells`).
5. **The left glove.** What is lost in the hall is always the left one; the single print that is found in the raked sand, some mornings, is a left foot (`garden`).
6. **The same sand.** Barley is roasted in hot sand, as everywhere. The kitchen's sand *is from downstairs. Nobody has asked downstairs* (`kitchen`). Novices write in it (`school`). What will not pass the sieve is the Garden of Days.
7. **Petals.** The apricot in the Debate Court lets go of its petals like any tree (`debate`). The cherry in the Garden of Held Water has not finished (`stillness`).
8. **Eight portions** for one hermit (`kitchen`'s list, `silence`'s door).
9. **The letter** (LS-055, *addressed to whoever is reading this*). Its place in the Open Vault is empty: *with the addressee* (`keepers`). It lies in the Room Nobody Asks For (`welcome`).
10. **Dreams.** The fee for a book is last night's dream (`catalogue`). One night, eight years ago, two hundred and eleven people paid with the same one.
11. **Nine abbots** in eight hundred years. The present one is the ninth. Nobody finds the arithmetic remarkable.
12. **The clapper, the bell, the lid.** Everything the house does together begins with one small sound that somebody makes by hand.
13. **The right sole.** At the Round's shoe hatch the left sole always goes first (the outer foot going round walks a metre more each time). One pair on the shelf is worn through on the **right**; its ticket has a day on it and no name.
    By the outer wall there is a second, fainter track, with the heels at the other end (`round`). By the bed in the Abbot's rooms stand sandals whose right sole is worn through (`abbot`). Nobody ever says it.
14. **Wet to the knee.** Five of the cloaks at the Round's cloak hatch come back wet to the knee every fourth morning. It has not rained for nine days (`round`). Among the keepers' hooks five are empty, and the steps by the cistern are
    wet (`keepers`).
15. **What nobody counts.** *There are four things in this house that nobody counts. This is one*, says the lamp hatch of the butter lamps that are lit for somebody (`round`). Three other rooms may each have one more and say it in the
    same words: second helpings (`kitchen`), questions (`testimony`), and one that whoever builds `silence` finds.
16. **The other gloves.** Thirty-one right-hand gloves hang on a string at the Round's last hatch; *the other ones* are kept in a press in the Assembly.
17. **A page turned.** Two windows of the Round have a light behind them and no door that anybody has been shown. At the one somebody turns a page; at the other, after a while, the same page is turned back.
18. **One key too many.** 108 keys, 107 locks (`round`). Whoever has a lock without a key keeps quiet about it.

---------------------------------------------------------------------------------------------------------------------------------

# A. The living

## `table`: the Refectory. *Three hundred and twenty bowls, and one voice*
`tab.way`, a slanted passage in from the Round; `tab.lavabo`, an octagon 11.4 m across and 9 high; `tab.hall`, 36 x 24 m, 15 high.

**Image.** Eight long tables under ribs of brick that spring from the floor and meet fifteen metres up, sun through steam, and high in the south wall one small lit window with somebody reading in it.
**Section.** Parabolic ribs every 4.5 m or so span the whole 24 m from low piers in the long walls: no column. Between them thin brick webs (or timber and lath: choose), and in the north wall between every two ribs a tall window. The south wall answers
with blind bays, and in one of them the **reader's pulpit**: a small parabolic oriel at y 4.6, reached by a stair behind a parapet along the wall, with a lamp, a book and a cushion.
**Light.** The north sun by the windows (nothing stands before them), beams in steam; at night wheels of lamps hung low, 2.6 m over the tables, on very long chains.
**Set-out.** Tables 0.9 wide, 11.6 long, twenty a side, benches at 0.45: four rows of two, at z -8.6, -4.1, 4.1, 8.6; west ones x -16.4 to -4.8, east ones x -1.6 to 10.0. The broad middle aisle is for the great tea vats and meal arks, on low
trucks. Across the east end on a step of 0.15 the guests' table, 24 seats, along z at x 14.6 (keep the kitchen's door at z -6 free). A bowl at every place, turned over when it is not meal time; **the third from the left at the first table is mended with
gold**. Under each bowl's rim a sign, one for each of the eight tables (the eight houses). **No place is the Abbot's**: they eat wherever a bowl is left, usually among novices, who find out afterwards.
`tab.lavabo`: a round basin with eight spouts under an eight-ribbed brick cone; towels, one roller for each table; *one washes one's hands of the morning*.
**Do.** Take a bowl and eat with them (`ls_bowl` or one of theirs; at the sittings 11:30, 12:30, 13:30, or cold at other times): `deed("ate", ...)`, opens ring 2. Ring the reader's bell (a small one; at a meal, three hundred and twenty spoons stop).
Climb to the pulpit: the page breaks off in the middle of a word, where yesterday's bell found it.
**Places.** EAT 320 + 24, WORK carry 8, READ_IN 1 (pulpit), WASH 8. **Stores.** four tea vats (butter_tea 300 kg, 0.4 m3 each), six meal arks (tsampa 190 kg, 0.29 m3 each). **Book** `tab.reading`.

## `kitchen`: the Eight Fires. *The cooks say theirs came first*
`kit.hatch` (a passage behind the Refectory's wall), `kit.round` (24 sides, 16.8 m across, 15 high), `kit.bake` south, `kit.scull` north, a door east from both into the Run.

**Image.** A small Assembly with fires in it: round, eight hearths, one shaft of light coming down through smoke at the middle.
**Section.** The great monastic kitchens (Fontevraud, Glastonbury): eight hearths in eight bays, each under its own terracotta hood that draws up into its own cone, and between their shoulders eight brick ribs that carry a ninth, greater cone with a lantern at its
top, where smoke goes out and day comes in. Hearths at azimuths 22.5 + 45n, so that the doors (north, south, west) and the great stone water trough in the east stand between them. Clear floor in the middle, 9 m, with a round table of granite, worn like a bowl.
**Light.** The fires; the lantern's shaft of day, blue with smoke. At night the fires alone, low.
**The eight**: barley in pans of hot sand (then the sieve); the tea (great copper kettle, and the churns, tall wooden cylinders bound in brass, in a row); soup; dumplings, in towers of baskets; porridge; roots; the infirmary's pot. **The eighth is laid with
split wood, swept every morning, and has never been lit.** Nothing here has ever been alive with a face: no hooks, no spit, no butcher's block; it is the house's law, and one notices only that something is missing from the ceiling.
Bakery: two ovens in one brick breast, troughs, a hundred round loaves on boards, floury light. Scullery and larder: sinks along the wall, draining racks for a thousand bowls, jars and bins, the hoist's door (west), a slate with the day's numbers in strokes.
**Do.** Stir. Put your hand near the sand: barley jumps in it. Be given something (`give("bun")`): it is not possible to leave without. Lift the lid of the eighth hearth's tinderbox: new.
**Notes** must include the numbers slate (one line: *Brother Silence, eight*), and the sand's provenance (thread 6).
**Places.** WORK cook 16, bake 5 (`work` cook), clean 8, carry 6, EAT 6 (cooks eat standing). **Stores.** barley 1,200, tsampa 600, butter 180, tea_bricks 90, salt 120, vegetables 300, fuelwood 800, butter_tea 600 (kg, in what you draw).

## `cells`: the Sleeping House. *If the lamp is lit, the door is awake*
`cel.lobby`, `cel.court` (60 x 7.2 m, 12 high), six cells one can enter, `cel.cross`, `cel.sick`, `cel.bath`.

**Image.** A street of doors at night, three storeys high, a small lamp over every one: some lit, some not.
**Section.** A long hall between two cliffs of cells: eighteen doors a side on each of three tiers, at x = -27.2 + 3.2 n; floors at y 0, 3.2, 6.4; the upper two behind timber galleries 1.1 m deep on brackets, reached by a steep stair at each end; over it a ridge of
oiled paper lets the last of the sky in. 108 doors. The doors the plan does not open are shut (drawn, solid), each with its own wear, a tag, sandals before it, a towel, a mop, a plant.
**Light.** The lamp over a door is lit while whoever lives there is awake: give each its own hours (most out by 21:00, a few late, one always lit). They glow on the wall and the floor; only every sixth or so is a real light.
**The clapper**: a thick board on two ropes in the lobby, worn through to a hollow by the mallet. *Three and three.* **Do.** Strike it, at any hour: the lamps come on in a wave from this end to the far one; nobody says anything; one after another they go out again.
**Six lives**, each told by a room of 3 x 4 m and one text at most: *a Novice, Eleven Days* (everything exactly where it was shown to them; a letter home begun four times); *the One Who Counts* (strokes in fives on every surface: four hundred and
eighty to a day, and lately four hundred and seventy-nine); *the Snorer* (felt on every wall, put up by the neighbours, with their compliments); *Two Beds* (a chalk line across the floor, rubbed out in one place by a cup that is pushed over it);
*Gone to Voth* (stripped, aired, dusted; on the shelf a ring of red wax; cut hair in a paper); *the Oldest Monk* (nothing in it; a path worn from the bed to the window, forty-three pairs of sandals in a row, all but one worn out on the same side).
Infirmary: 12 beds in two rows under a low vault, herbs drying, a warm wall; one patient has a beard two weeks longer than they can account for. Baths: a hot pool, a cold one, hot water that comes down by itself from a spring in the hill
(south, higher up) in an open runnel along the wall, stools, buckets, steam, light from high small windows.
**Places.** SLEEP: two mats to each cell that opens, and behind the shut doors none; SICK 12, WORK mend (healers) 3, WASH 24, REST 8. **Stores** lamp_oil 60, soap in a press. **Book** `cel.letter` is not needed: write the novice's four beginnings as one note.

---------------------------------------------------------------------------------------------------------------------------------

# B. The learning

## `readers`: the Reading Room. *What the house is willing to be asked about*
`rea.cloaks` (12.8 x 6.6), `rea.hall` (32 x 24 m, 7.8 high), `rea.answers` (14 x 20, 5 high, under the dojo).

**Image.** A grey quiet room lit by nine moons in the ceiling, and under each a round table.
**The moons** are nine discs of glass in the floor of the Garden of Days overhead (thread 6: that garden's sand is two hundred millimetres deep, and swept off them): centres **x -10, 0, 10; z -6.6, 0, 6.6; radius 1.25; the glass at y 8.75**. Each at the top of a funnel through the
thickness of the floor, a parabola turned, 3.0 m in radius at the ceiling and 1.25 at the glass, limewashed (`p.moon` for the glass; the garden draws its other side). Under each a table 2.6 m across with eight chairs and four green lamps.
A **raker's shadow** goes slowly over one moon and then another, now and then: a mover against the glass.
**Section.** Walls of books on two levels: cases to 3.0, a gallery of dark timber at y 3.3 all round, 1.3 m deep, two small stairs, cases again above it. The ceiling between the funnels is a low wave.
**Light.** Nine soft area lights, day; at night 36 green lamps and nothing else.
**The table nearest the door** (x 10, z -6.6) is **kept for whoever comes in next**: the lamp lit, a chair drawn out, the book-rest empty, a pencil sharpened. Nobody sits at it, however full the room is.
Cloaks and slips: pegs with cloaks, felt slippers, a counter, and a **board of slips refused**, with the reason on each (one note: five or six of them, dry). *No ink, no flame, no opinions.* A locker for books people have brought: none may go in.
The Answers: what every visitor since the first has said they came to remember, as the porter wrote it down: eight hundred years of identical registers from floor to ceiling, one lectern. One monk reads them through, a page a day, and has reached the third century. The book for this year is on the lectern:
with the flag `signed`, the last line is one's own (`use` "Find one's own line"). By now somebody has added a small mark to it.
**Places.** READ_IN 64 (the ninth table stays free), STUDY 8 on the gallery, WORK clerk 5, KEEP 1. **Stores** none. **Books** `rea.rule rea.coming rea.deed rea.abbots rea.cataclysm rea.peoples rea.invasion rea.wheel rea.refused rea.almanac`.

## `testimony`: the Hall of Testimony. *Seen, said, inferred*
`tes.wait` (12.8 x 6.6), `tes.hall` (28 x 16 m, 7.8 high), `tes.secretary` (14 x 14, 5 high).

**Image.** Three desks in three pools of light in a dark room, each farther off than the last, and one worn stone to stand on.
**Section.** From the dark ceiling three hoods of brick come down, long parabolic funnels, one over each desk, so that what is said there stays there. Walls hung with grey felt in heavy folds; the floor felt too, except the stone. One lowers one's voice.
**The witness's stone**, x 0, z 6.5, two hollows for two feet. Before it on a stand **something to hold**: a river pebble worn to the inside of a palm. **SEEN**, 3 m from it, under a clear bright lamp; **SAID**, 6 m, under a paper lantern; **INFERRED**, 10 m,
behind a screen of paper with the lamp behind the clerk: one sees only a hand writing (a shadow that moves). Against the wall under a dust cloth a **fourth desk, WISHED**: *given up after the first century; there was no end to it.*
**Do.** Stand and testify (`use` at the stone: pass 0.3 h, `deed("answered", ...)`), then read what each desk wrote. SEEN: one person, wet shoes, by the north gate. SAID: what they told the porter. INFERRED: something true that nobody told them.
The Bench: one bench 11 m long, dished by waiting; numbers on tallies; a window onto nothing.
The Secretary: **nineteen pigeonholes for nineteen houses**; the nineteenth is empty, dusted, with this morning's flower in it. Two chairs of different heights before the desk. A row of bell cords, each with its room's sign; one cord has none (it rings where Brother Silence is).
**Places.** AUDIENCE (waiting) 12, WORK clerk 3 + 3, WATCH 24 on two rows of benches along the north wall, TALK 1 (the stone). **Books** `tes.letters`, `tes.depositions`.

## `school`: the House of Forms. *First lesson: one drop*
`sch.lobby`, `sch.board` (45 x 4 m), north rooms `sch.l1 sch.l2 sch.mess`, south rooms `sch.study sch.slow sch.master`, west `sch.forms` (12.8 x 33 m, 7.8 high). The Garden of Held Water lies over the south rooms: no skylights there.

**Image.** (`sch.slow`) A drop forming, five metres up, over a basin that is dry.
**The Room of Slow Water**: grey lime, no ornament, three steps of seats round three sides (40 cushions), a black stone basin, and over it a bronze lip no larger than a leaf. **A drop takes an hour**: it swells as the hour goes (`host.sim_hour`, the fraction) and falls on the hour; it makes a sound like a
word; the basin is dry before one has looked. One blade of light from a slot, and it is on the drop. Who is in the room when it begins and has not left when it falls: `deed("novice", ...)`, opens ring 3. (An hour here is three minutes.)
**The Long Board**: 45 m of slate down the corridor, one argument written along it by whoever has the next line; at the far end it goes on at the beginning, over what has been wiped. Nobody now in the house was here when it began.
**First Forms** (30 low desks with trays of sand; one writes, one looks, one shakes the tray). **Evidence**: in the middle a table with a fallen cup, a knife, one wet footprint and a window left open, that nobody may touch; benches round it; on the wall nineteen accounts of what happened, by nineteen novices, no two alike, one
circled. **The Small Hall** (80 seats, plain, loud). **The Study Rooms** (48 places in stalls of eight, a lamp to each). **The Master of Novices**, Brother Tenzin: two chairs, and theirs is the lower one. **Wet Feet**: racks of small sandals; a **doorpost** where novices are measured every year: one name has stood at the
same height for thirty-one years. **The Hall of Forms**: a long bright floor under a roof that goes in waves (brick, one wave a bay), tall paper windows west, brass footprints let into the boards for the twenty-four steps of the first form, worn as if by one person.
**Do.** Wait for the drop. Stand in the footprints (pass 1 h, also `novice`). Take the pen of the Long Board: there is already a line.
**Places.** STUDY 30 + 28 + 48, EAT 80, DRILL 36 (Forms), PRAY 40 (slow), WORK 3. **Stores** one tea vat, two meal arks in the Small Hall. **Books** `sch.primer sch.essays sch.origins`.

---------------------------------------------------------------------------------------------------------------------------------

# C. The work

## `restore`: the Restoration Halls. *Things are returned as nearly as possible to before*
`res.way`; `res.lens` (30 x 17.4 m, 9 high); `res.fire` (28.4 x 17.4, 7); `res.books` (30 x 14.4, 5.4); `res.cold` (11.4 x 14.4, 3.8); `res.tea` (15.4 x 14.4, 4.4).

**Image.** A bowl in forty pieces hanging in the air, each on its wire, in the place it will have.
**Instruments and Lenses**: a saw-toothed roof (four teeth, glass to the north, brick and timber backs), long benches under it. In the middle the bowl; one sherd is set each year. Beyond it a **lens a metre and a half across** on its polishing cradle, nine years from done; an orrery in parts; drawers, small lathes,
clock trains. And **three benches with one teapot**: at the first it is in pieces, at the second it is mended, at the third it has never been broken. *The third is how they know where the pieces go.*
**The Stove and the Seal Makers**: a bottle kiln of brick under a terracotta cone stands in the room like a guest, warm; a glass furnace; seal cutters at the window with a wall of six hundred seals, each house's own, and one blank. **Menders of Books**: presses, sewing frames, sheets on lines, paste, a leaf being filled with paper made to the
colour of the year it is from; low vault, green lamps. **The Cold Room**: behind a door as thick as a loaf: ice in straw, boxes, breath; books that have worms are put here until the worms give up. **The Workshops' Table**: 40 seats, better cups than anywhere (they are the ones that were mended).
**Light.** North day from the roof; fire; lamps.
**Do.** Set the sherd (it is this year's: `pass_time` 1.0, *nineteen to go*). Turn the lens a quarter. Look through it at the hall.
**Places.** WORK repair 24, polish 6, forge 5, bind 14, EAT 40. **Stores** brass 90, steel 60, lenses 12, reagents 40, clockwork 60, order_gear 40, relic_seals 12, mini_procrastinator 8, fuelwood 200, bark_paper 60, cloth 30. **Book** `res.daybook`.

## `catalogue`: the Catalogue. *Name, book, last night's dream*
`cat.way`; `cat.hall` (32 x 33.4 m, 14 high); `cat.reading` (26.4 x 33.4, 12); `cat.keep` (11.4 x 6.4, 3.4); `cat.steps`, a cut stair down nine metres to the Stacks.

**Image.** A hill of drawers, and one can climb it.
**The hill**: eight terraces of drawers, round or eight-sided, 26 m across at the foot and seven and a half high; every riser a bank of small drawers with a pull and a label, walks a metre wide between them, four stairs up its four quarters, and on the top a round desk, a lamp, a bell and the Archivist. With the banks along the walls **about forty
thousand drawers**: count yours from the geometry and say the number. (Draw the fronts with a shader of your own or as parts of eight by eight; a few stand open.)
**The roof** goes in waves of thin brick, and in every crease there is glass: lines of daylight that travel over the hill as the day goes.
**Do.** Open a drawer: each bank gives another card (write 24, one or two dry lines each: a person, a bridge, a kind of rain, a word for it). At the top, ask for oneself: there is a card. It was filed some time ago.
**The Long Reading Hall**: twelve long desks, 120 places, and in the west wall **a round window eight metres across**, the Order's wheel, with the afternoon in it (it looks out over the valley's west).
**The Keepers' Door**: a counter, a grille, a lift for books; carried lamps on hooks. One does not go down; the book comes up. The fee is last night's dream (thread 10): the **ledger of dreams** lies open, sorted by subject.
The way down: rock on both sides, a rope for the hand, cold air coming up.
**Places.** READ_IN 120, WORK clerk 14, KEEP 2. **Stores** one tea vat, two meal arks by the reading hall's door. **Books** `cat.dreams`, `cat.howto`.

## `stacks`: the Peoples, and the Ancients. *Two floors of what other people said about it*
`sta.one` at y 0 and `sta.two` at y -9: each a ring from r 5.3 (the Neck's wall, with an arched window or door north and south) to r 16, 8 m high.

**Image.** Shelves like the spokes of a wheel, and at the hub, through an arch, sand falling.
**Section.** Sixteen double-faced cases as spokes from r 7.6 to r 15.2, and at y 3.9 a floor of open grating with a second tier on it, so that light and feet come through; four small stairs; a walk round the hub, one round the wall, and the wall lined with books behind its own ladder rail. The vault over all: a ring of brick, ribs in line with the cases.
**Light.** What the sand brings down (from the hub, day only), and lamps that are carried: no flame, green glass; a row on hooks at the door. Between the cases it is dark until somebody walks in: **a few lamps come on where one goes** (a tick on the visitor's place).
**They differ.** The Peoples: warm timber, ladders, cloth-wrapped books, one bay of things that are not books (knotted cords, a stick chart, a drum, notched sticks, a saddle-cloth), a map on the vault of who lives where, revised in seven hands. The Ancients: the cases themselves are of the Ancients' grey metal, salvaged and
too well made; plates, moulds, a slab of a hull three metres long with half a name on it, a door that belongs to nothing; a **long table with everything that is known about the day it ended, laid out by the minute: it is mostly table**.
**Do.** Take a lamp. Read. Follow a book's cord to where it was last read.
**Places.** STUDY 24 a floor, WORK clerk 4, KEEP 2. **Books**, one: `sta.heirs sta.seers sta.izani sta.geomancers sta.lizardmen sta.kuran sta.snouts sta.kimr sta.republic sta.riders`; two: `sta.fall sta.record sta.longcount sta.valley sta.kyrene sta.arcologies sta.megaliths sta.frost`.

---------------------------------------------------------------------------------------------------------------------------------

# D. Below, and red

**Facts for these four** (settled since the briefs were written):
- The shaft of sand (`neck`, built) opens to **both sides, north and south**, at world y 13 (`dee.three`), 4 (`dee.four`), -5 (`kee.gate`) and -14 (`kee.round`): at each a door 1.5 m wide and 2.5 m high (rise 1.45), its plane at radius 4.85 from (0, 92). One comes down by the stair whose
  door is at the north on one floor and at the south on the next, and goes on by the same stair; the other stair is the way up. The neck draws the shaft's side as far as r 4.85 and the grilles; the ring's side, with its jambs, is yours.
- Seven clocks hang beside the way down, all put right at five in the morning. What each has lost by the next: `dee.three` a minute and a half; `dee.four` fourteen minutes; `kee.gate` an hour and fifty; `kee.round` five hours. A clock in one of these rooms agrees with that.
- `chapels` is entered from the hall under the White Stair's head; the hall draws its own face of the opening. The house's four real pillars stand under that stair (the hall's cupboard): not in your room.
- The Red Door is at the Round's south, azimuth 180, inside the second rope. The noon line of the Assembly comes over the Round's floor to it, and stands there for three weeks either side of midwinter.
- The outside of the Red Palace is built (`ls_house.gd`, `_red`): dark red above, slot windows. A slot of yours that looks out sees the hill and the sky only if the zone's row says so; `red` has a slot window at each landing, and a pane of paper or thick glass (`p.day`, `p.sky`) is enough.
- The nine portraits of what the founders carried are nowhere else. The names on the deed (`rea.deed`) are nine; two of them are in one hand.

## `chapels`: the Founders and the Lamps. *Eight of them are accounted for*
`cha.founders` (18 x 14 m, 7.6 high), `cha.lamps` (the same, east), `cha.low` (the Low Way between them, under the head of the White Stair, 3.2 high).

**Image.** Nine white forms in a dark red room, lit from their feet; the ninth unfinished. Then: a hillside of a thousand flames.
**The Founders**: eight hourglasses of white stone, three and a half metres high (`P.stone_glass`, dressed), in a wheel of radius 4.6 about the room's middle. In the waist of each a small lit hollow with what that founder carried: a sieve, a lens, a broom, a bell-rope, a pair of sandals, a balance, a plumb line, a lamp. The steps before them are worn
by knees, the broom's most, and one not at all. In the wheel's middle, flush with the floor, **a round socket, cut, swept and empty**. The ninth stands on its mason's skid in the south-west: one bulb done, the other roughed out; chisels on a cloth, a stool. *The dust is swept on Sanḍē. By Manḍē there is dust.* (Thread 2.) Eight parabolic ribs, gilt on dark red, go up between the stones.
**The Lamp Hall**: tiers of butter lamps on three sides, like a small theatre whose audience is fire: say how many (count them: near a thousand); a copper vat with a ladle; soot on the vault like velvet, and one gilt wheel in it that moves with the flames. By themselves on a ledge in the west wall **twelve lamps in red glass, and seven rings of old wax** (thread 4).
**Light.** Butter lamps only. No day, no hour.
**Do.** Light one (it stays lit). Count.
**Places.** PRAY 16 + 24 (kneel), WORK clean 2. **Stores** butter 160 in the vat and two jars, lamp_oil 60, incense 12.

## `red`: the Red Door. *Say one thing you have been wrong about*
`red.hall` (24 x 12.6 m, 8.2 high), `red.lost` (24 x 17.4), `red.stair` (7 x 12, 45 m high: a dog-leg of 25 steps of 0.18 to a flight, landings at every 4.5 m; doors at y 9, 18, 27, 36).

**Image.** One gate, built three times, one behind the other, three different ways.
**The Red Vestibule**: shoes left in rows; and the whole west and east walls hung with **thousands of small wooden tags on nails, each with one thing somebody was wrong about** (parts; they stir when one passes). One text gives a dozen of them. The door's own business: `use` "Say it" at the Red Door (the leaf of the link from the Round is yours; `ring` 4): one thinks of one thing; *it is the first
that comes to mind; it usually is*: `deed("wrong", ...)`.
**The Lost House**: the gate of the first monastery as three testimonies have it. **Seen**: half of it, real, brought here: granite and burnt timber, split by heat. **Said**: whole, painted, gilded, taller than it can have been. **Inferred**: no gate at all but cords and pins in the air where its edges must have run, and a plumb line. None agrees
with the next about the number of steps. Behind the third, on a floor of ash, one beam-end, black. That is what is certain.
**The Red Stair**: red lime darkened by shoulders, a rope for the hand worn thin, an open well one can look down, a slot window at each landing (north or east), a niche with a lamp at each turn, no two alike.
**Light.** One lamp in the Vestibule and the glow from beyond; the three gates lit three ways; day in slots on the stair.
**Places.** RITE 1, WATCH 6, GUARD 1. **Books** `red.wrong` (the tags), `red.three` (the three testimonies).

## `deep`: the Order's Own, and the Strange. *The clock here is slow, and exact*
`dee.three` at y 0 (8 m high), `dee.four` at y -9 (7 m): the same rings as the Stacks, two and three turns farther down.

**Image.** Eight centuries of shelves, and one shelf, under a lamp of its own, with everything there is from before.
**The Order's Own**: the ring is cut into **nine bays**; eight are full, one a century, each in the manner of its time (the oldest are chests, the last are steel). The ninth, in the north-east, is a wall of empty shelves with **thirty-one leaves** on it, scorched, laid flat, a hand's breadth apart. The books are chained, and the chains are polished by being let out.
**The Strange**: the same ring with less of everything: books in cages, a cage to a book; no two lamps; a floor of slabs that somebody has numbered; a clock that is slow, exactly; one cage open. It is colder. Sand passes the arch slower than it did upstairs, and one can hear it.
**Light.** Ten or twelve lamps to a floor, low and far apart; the sand's own pale column at the hub.
**Do.** Read what should not be here. Sit on the reader's stool: somebody has left a blanket.
**Places.** STUDY 10 + 4, KEEP 2. **Books**, three: `dee.leaves dee.fire dee.outpost dee.invasion dee.seat dee.abbots dee.voth dee.road dee.lefthand`; four: `dee.great dee.wheel dee.vault dee.pile dee.erased`.

## `keepers`: the Keepers' Round. *Leave your watch. It will be looked after.*
`kee.gate` at y +9 (a ring, r 5.3 to 11, 5.4 high); below it `kee.round` (a ring, r 5.3 to 9) and eight round rooms on it, each about 13 m across.

**Image.** A wall of watches, all going.
**The Warden's Gate**: the ring's outer wall from floor to vault set with hooks, and on them watches, some two thousand (say how many): tin, gold, wood, one made of a shell; all wound, all right, ticking like rain. One leaves one's own (`use`: what is left at the Gate; `vouched` if one carries the day, or if a keeper says so). An empty hook at the height of one's hand.
**The eight, sunwise from the north**, each with its own vault and its own one thing: **the Weigh-House** (a balance as tall as the room, its beam still swinging a very little; the book of the nights: 432 less something, each night, thread 1; do: weigh the day); **the Keepers' Table** (12 seats, one lamp, a pot kept warm, and a rule scratched in the board: *not here*); **the Open Vault** (what
can be looked at, each on its own stand with room round it: LS-011 the clock at its owner's pace, LS-014 the abacus that counts what is missing, LS-019 the glass of old air, LS-023 the lamp that lights only the past, LS-031 the map that is always tomorrow's, LS-037 the cup that cannot be emptied of the same tea, LS-042 the first Abbot's mask, turned to the
wall, LS-061 the sandals; and an empty stand, LS-055, thread 9); **the Unmaking Room** (what should not have been made is unmade in the order in which it was made, backwards, which takes as long: a carpet on a loom, half gone, its wool wound on balls and the dye being washed out of it; sixteen years so far); **the Oath Room** (the oath runs as a line of brass
in the floor, in a spiral: one has to walk it to read it, and at the end one stands in the middle, alone, under the only light); **the Sealed Library** (behind glass: books with their backs to the wall; eight seals; outside it a chair, a rug, a lamp, for whoever sits with them); **the Cistern** (black water under brick, stepping stones; eleven lamps
hang over it, and twelve are in the water); **the Quiet Cells** (four, felt to the ceiling, for people who have seen something; doors that lock from the inside).
**Light.** Lamps that burn low and long. No room brighter than the next but the Oath.
**Places.** KEEP 12, EAT 12, WORK weigh 4, WORK mend 2, REST 4, RITE 1, GUARD 2. **Stores** sand 432 (in the weigh-house's bins), tsampa 60, butter_tea 60. **Books** `kee.nights kee.oath kee.register`.

---------------------------------------------------------------------------------------------------------------------------------

# E. The Red Palace

## `chronicle`: the Chronicle. *Today is on the table. It is still wet.*
`chr.hall` (24 x 31.6 m, 8.2 high), `chr.clerks` (15.9 x 13.6, 5), `chr.treasury` (15.9 x 18, 8.2), `chr.council` one storey up (y 9; 24 x 25.6, 8.2).

**Image.** One table twenty-two metres long, and on it one scroll, the length of the year.
**The Hall**: a day is six centimetres of scroll, so the year is 21.9 m; it comes off one spool in the south and goes on to another in the north. Up to today it is written; from today on it is blank. **Today is a brass rule across the paper, moved every evening.** Past it, some way down the blank, there is one line of writing. Red walls, a coffered ceiling
of painted timber (`m.kund`), green lamps down the table, stools on wheels that have worn two grooves; along the walls the years, rolled, in racks. North windows (they look at the terracotta cone of the Assembly, very near).
**The Chroniclers**: 14 desks; two of them stand back to back with a screen between: whoever sits there may not speak to the other, and both write down the minute at which the Dark begins. The two books are never compared; *it is noted that they are never compared.*
**The Treasury of Offerings**: the quarter's Gifts: two great scales back to back, a clerk to each; on the one side what goes out (books, paper, silk, saffron, lenses, a calendar in a case), on the other what comes in (gold leaf, silk, tea, salt, a patent in a tube for somebody's title, and one thing under a cloth that the Sultan does not want in his house). Racks
of caskets behind bronze gates.
**The Council of Eleven**: eleven seats in a horseshoe of dark wood on a round floor; ten cushions are worn; **the eleventh is not, and there is no dust on it**. The north side is one large window and the cone of the Assembly fills it, scale over scale, steam between them on cold mornings.
**Do.** Read today. Read ahead. Sit in the eleventh seat (nobody has ever been told not to).
**Places.** WORK clerk 14 + 4, WATCH 8, AUDIENCE 11 + 12, WORK weigh 2, GUARD 2. **Stores** gold 6, silk 120, saffron 4, tea_bricks 300, salt 400, sutras 120, bark_paper 400, lenses 20, chronicles 60. **Books** `chr.today chr.minutes chr.gifts`.

## `silence`: Brother Silence. *Sixty-one years under a vow. Eight portions.*
`sil.corridor`, four elders' rooms and Brother Silence's (12.4 m deep, 3.4 wide, each with a shaft of sky at its far end), `sil.radio` (13.4 x 15.4 m, 4.2), `sil.map` (19.6 x 15.4, 7), `sil.draw`, `sil.wardrobe` (5 m down), `sil.spiral` (18 m down to the Run; opens from inside only).

**Image.** A cell door with a hum behind it.
**Five Doors**: five the same, each with a shelf for a bowl. *The North Desk* (one map, much folded, and a stove that is never out); *the Thief* (forty locks on a board, all open; one, shut, on the table); *Weights* (a small scale, sand, and a book of nights that agrees with the keepers': thread 1); *the Eldest but One* (packed, for some time, for a journey).
The fifth: a card on the door; a mat, a wall, a bowl. The bed has never been slept in, and at the far end of the cell, behind a hanging, there is a warm door.
**The Radio Room**: the Ancients' set, as long as a boat, valves glowing amber and a little blue; eight chairs worn by three watches; keys, headphones, a wall of clocks each at the hour of somewhere, the log. It is the best-lit work in the house and nobody below knows of it: the news is credited to riders, birds and telescopes. **Do.** Turn the dial: twelve stations (a line or two each:
weather at Yuni, a grain price, somebody reading numbers in a very tired voice, a carrier wave with nobody on it, the long silence at Voth's hour).
**The Map Room**: the crater in relief on a round table twelve metres across, lit from under its water; a gallery at y 3; markers in eight colours, and one that nobody admits to having placed. **Do.** Move a marker, and be told by a clerk where it was. **The Map Makers**: tilted tables, glass globes of water to bring the lamps to a point, one sheet
that is white in the middle, with a date. **The Wardrobe**: other people's clothes, by country, on rails; boots by the kind of road; a mirror; a shelf of the small things that give one away. One hanger is empty. The door behind it has no handle outside.
**Light.** The set; the lit table; lamps with shades. Night work.
**Places.** WORK clerk 8 (radio), 6 (map), WORK draw 6, WORK mend 3 (wardrobe), SLEEP 4 (elders), KEEP 1. **Stores** order_gear 60, cloth 80. **Books** `sil.log sil.snouts sil.planet sil.kuran sil.throne sil.vault sil.pile sil.voth sil.stations`.

## `abbot`: the Abbot. *One waits*
`abb.ante` (9.4 x 12.2 m, 4.6), `abb.study` (13.4 x 12.2, 6), `abb.bed` (10.6 x 10, 4.2), `abb.blue` (12.2 x 10, 4.2), `abb.pantry` (24 x 6.6, 3.4), `abb.balcony` (12 x 2.6, open, north).

**Image.** A very plain bed in a very old room.
**The Antechamber**: one bench, one door, a floor worn in a line between them and in one place beside the line where people have turned back. **One waits. That is the whole of it**: sit down (`use`), and while one sits still for forty seconds nothing happens; then the door is open. (Whoever knocks is told, kindly, to sit.) No clock.
**The Study**: books in piles, a table with two chairs the same, a globe with a hole worn where Longsong is; a round window north. The balcony: the valley, and in the middle of it, ten steps away and higher than the parapet, the terracotta cone of the Assembly, in the way. *Nine abbots have been asked whether it could be moved.* From its lantern one can hear the hall.
**The Bedchamber**: a cot, a blanket, a peg, a lamp, in a room that was painted once by somebody great and has been let fade. **One Breath**: a room of blue glass mosaic, walls, floor and vault, with one lamp; every morning the Abbot goes in for the length of one breath. Eight tesserae are gold: each was set by an abbot on their last morning. There is a gap beside them.
**The Attendant**: the kettle, forty keys on hooks (none used), the week's visitors, crates sent up again and sent down again.
**Light.** Low sun by the round window; one lamp a room; the blue room by itself.
**Places.** AUDIENCE 6 (the bench), 2 (study), SLEEP 1 + 2, WORK 3 (attendants). **Stores** tea_bricks 8, tsampa 20. **Books** `abb.letters abb.predecessors`.

## `hours`: the Hall of Hours. *None of them is wrong. Each has a card.*
`hou.hall` (24 x 21.6 m, 9 high), `hou.obs` (24 sides, 8.8 m across, 8 high), roofs east and west (open), a bridge, `hou.watch` (an octagon 8.8 m across, 18 high).

**Image.** Forty clocks that do not agree.
**The Hall**: forty, no two of a kind, and none set by another: pendulums as long as the room is high, water, candles, a cord that burns, incense in a maze, sand, a stone that wears, a plant that shuts, one of the Ancients' that counts down and has a long way to go, a cradle clock, one that has stopped and is right. All that swing, swing (movers; each its own
rate). Each has a card (one text gives a dozen: *right at Yuni; right for the person who made it; right yesterday; right, but not about the time*). In the middle a small plain table with the house's own: two pans, and a thread of sand from above, which it took from the day by leave. **Do.** Set one right: the card has a line for one's name.
**The Observatory**: under a cone of timber that turns on rollers, with a slot; a long brass telescope on a stone pier that touches nothing else. **Do.** Look (night: the new planet, *Vandrer* in Voth's own books, a point that has moved since the last drawing; day: the giant's edge). The drawings on the wall, night by night.
**The roofs**: gilt and lead, sundials that are each right on one day, a wind harp, wet cloths drying, a rail; the whole valley. **The Eastern Watch**: a stair round the wall, a bell nobody rings, a brazier, a chair in each of eight windows.
**Light.** The clocks' small lamps; the moon and the giant through north windows; stars on the roofs.
**Places.** WORK repair 4, WORK clerk 3 (astronomers), GUARD 2, REST 8 (roof). **Stores** clockwork 40, lamp_oil 20. **Books** `hou.cards hou.wanderer`.

---------------------------------------------------------------------------------------------------------------------------------

# F. Courts and floors (open sky; walls up to the height given, with a coping)

## `debate`: the Court of Open and Shut. *Take a side. You may change it, but you must walk.*
`deb.lobby` (two doors in a row); `deb.court` (32 x 24 m, open), `deb.gallery` over its arcade at y 5.4. **Walls up to y 10.**

**Image.** Two great circles let into the floor of a white court, one with a gap in it and one without, and an old apricot in flower leaning in from the corner.
**Section.** An arcade 3.6 m deep on all four sides, on parabolic arches at least 6 m wide; on its vaults the Gallery of the Undecided, 3.6 m deep, under a lean-to of terracotta on timber posts, with one long bench whose wood is the smoothest in the house; a stair to it in the south-west.
**The circles**, radius 3.6, middles at x ±6.4, z 0: OPEN, a ring of pale stone broken toward the other; SHUT, whole and dark. The rim of the one is hollowed by people who pace, the middle of the other by people who stand. Between them a line, crossed so often that it is a step. Cushions in pairs over the whole floor: one of two sits, the other stands and claps.
**The Two Doors** of the lobby are hung on one cord over a wheel: opening one shuts the other.
**The apricot** (`ls_tree.gd`, `blossom`) stands in a round kerb of stone near x -11, z 7: it is spring; petals fall (thread 7).
**Do.** Hear the question of the week (a board in the arcade; seven, one for each day). Go and stand in a circle and it is asked of one (`snare`; ten seconds): a text for each side; walk over and it is asked again. Once: `deed("answered", ...)`. Clap: the court claps back, a quarter of a second late.
**Light.** The sky; the sun over the north wall from mid-morning. At night a lamp in every second arch and the giant's light.
**Places.** DEBATE 96 (48 pairs: one cushion, one stand), WATCH 48 in the arcade, 60 in the gallery. **Stores** a tea vat, a meal ark in the south arcade. **Book** `deb.questions`.

## `garden`: the Garden of Days. *Two hundred millimetres deep and eight hundred years long*
`gar.way`; `gar.days` (32 x 24 m, open). **East, south and west walls up to y 5.6; the north side is low (0.95) and open to the valley.**

**Image.** Raked sand with nine glass moons in it, and past its far edge a mountain.
**Section.** A walk of old boards 3 m deep on all sides, under a roof of terracotta on timber posts, its floor 0.42 above the sand; on the north side only the roof's line and posts, so that the valley is part of the garden. The sand is 26 x 18 m. **The moons**: glass discs, radius 1.25, at x -10, 0, 10; z -6.6, 0, 6.6, a hand above the sand in a rim of brass (they light the Reading Room below:
at night they shine up). The raking goes round each and closes round all.
**The cut**: at the south edge a pane of glass a metre deep into it shows the years on edge, eight hundred lines as fine as hair: one black, one almost missing, a thick pale one eleven years long.
**Do.** Rake (`pass_time` 1.0). Look at the cut. On Tarsḍē mornings before the sixth hour there is **one print** in the middle of the sand, a left foot, and none leading to it (thread 5); it is raked out and entered in a book.
**Light.** The sky, long and low in the afternoon; sand that shows every ridge; at night the nine moons from underneath.
**Places.** WORK garden 3, PRAY 24 on cushions along the south and west walks, WALK 6, REST 6. **Stores** sand 146,000 kg (92 m3; not for use). **Book** `gar.prints`.

## `dojo`: the Floor. *One place on it is worn. Do not stand there.*
`doj.arms` (3.6 x 22 m), `doj.floor` (17.8 x 22, 10 high), `doj.masters`, `doj.bones`.

**Image.** A bright floor, empty, with one worn place on it.
**Section.** Timber: bows of laminated beam, parabolas that cross one another down the length of the room like the ribs of a boat turned over, a roof of boards on them, and the west side one tall wall of paper windows. The floor of honey-coloured boards, waxed, laid on a frame that gives; a kerb of dark wood round it; benches for sixty along the east and south.
**The worn place**, x 2.6, z -4.4: two feet's breadth, a hand's width deep, lighter than the rest. **Do.** Stand there (`snare`): whoever is on the floor stops and bows. It has been a while since anybody took it up. Bow to the floor and take a staff: three short passages with a master who does not hit one, and shows where they would have (`pass_time` 0.5).
**The Arms Wall**: 22 m of staves, wooden swords, padded spears, shields of hide-coloured lacquer, by length, each on two pegs with the shadow of its use on the lime behind it; one bar with seals across real blades, last opened by whom, for what, and that it was a mistake. **The Masters**: eight beds folded, eight cups, one table, and behind a hanging the door to a stair.
**The Bonesetter**: a figure of jointed wood without a face on which one learns; splints, jars, a table with a hollow for a shoulder.
**Light.** West paper, all afternoon; at night four lamps in the corners, and the floor holds them.
**Places.** DRILL 48, WATCH 60, WORK mend 2, SLEEP 8, EAT 8. **Book** `doj.manual`.

## `closed`: the Closed Ward. *They are guests. They are asked to stay.*
`clo.garden` (20.4 x 12.5 m, open, **walls up to y 10**), `clo.hall` (20.4 x 5.4), five rooms (3.7 x 5.2), `clo.stair` (the masters' own way down, 9 m).

**Image.** The sunniest court in the house, and it has one door.
A garden somebody loves: beds of herbs, a pear on a wall, a bench in the sun, a pool a yard across, washing on a line; walls white and very high, no window. A long low hall open to it on the south, a table with a game half played (it is always the other one's move).
**Five rooms, a door each, a look or a page each:** *the Woman Who Is Expected* (a room made ready by her letters, which come up from the valley in the ordinary post and are always a week ahead: the bed by the window, no lilies); *the Clerk from the Pile* (who walked in with a ledger that is up to date, asked that the others be told, and when asked which others gave a list: it took
the whole afternoon); *the Same Man* (found four times in eight hundred years on the road below the old monastery, the same age, the same cut on the hand, not yet healed; each time they ask for a chisel: thread 2; on the bench, small white chips); *the Child's Room, Kept* (she left at eleven, in good health, and keeps a shop in Qiblai; the drawings on the wall are of the people who
would have this corridor after her; all but one have come); *Ready* (a bed made, a bowl, a lamp trimmed; slippers, one's own size: thread 3).
**Do.** Listen at each door (`use`); play the next move. Sit on the bench.
**Light.** The sky. It is lovely here.
**Places.** LODGE 4, REST 6, WORK 2, GUARD 1. **Book** `clo.guests`.

## `stillness`: the Garden of Held Water. *It is always a little earlier here*
`sti.lobby` (shoes), `sti.hall` (15.6 x 20 m, 7.4 high), `sti.garden` (28.6 x 20, open, **walls up to y 4.6**), `sti.masters`.

**Image.** A cherry whose petals have not finished falling: some hundreds in the air round it, still.
**The Garden**: moss, stones, a pool that has had the same ring of ripples on it for as long as anybody has kept count; a spout with its last drops standing under it in a line; the tree (`ls_tree.gd`, `held`) leaning over the water. Round the edge, half in moss, **eight small brass wheels** turning very slowly: they are how. (SLOWED, not stopped: one petal lands every few days, and is entered.)
Its light is a warm late dusk that stays when the sky has gone on: your own lamps, low and rose-gold, not the hours'.
**The Hall**: a wide low room of dark timber, the whole west side open to the garden, reed floor, 120 cushions in rows (four relays sit here on Tarsḍē), one incense stick, no picture. The lintel is low, so that standing one sees moss and sitting one sees the tree. **Shoes**: everybody's, in rows, and one very old pair that have been there longest.
**Do.** Sit until something moves (`use` "Sit"; if one does not stir for forty seconds, one petal touches the water). It is all there is to do and one should want to do it twice.
**Places.** PRAY 120, REST 4, SLEEP 4 (masters). **Stores** mini_procrastinator 8 (the eight). **Book** `sti.petals`.

---------------------------------------------------------------------------------------------------------------------------------

# G. The front of the house, and its back

## `welcome`: the Hall of Welcome. *Everything here was given. Not everything was wanted.*
`wel.lobby` (the Bowing Step), `wel.hall` (28 x 24 m, 8.2 high), `wel.gifts` (4.6 x 24), `wel.moss` (14 x 15, open, **walls up to y 10**), six guest rooms, `wel.bath`.

**Image.** Sun through a wall five metres thick, falling on presents from everybody.
**Section.** The hall's north wall is the front of the house, and five metres deep: **five embrasures like small rooms**, 3.4 m wide, each with a bench down both sides, a low table and a window at its end that looks out over the valley (leave them clear). Between them the wall comes forward as piers. Dark beams on brackets, saffron cloth, a wide sunken square in the middle of the floor with
cushions round a kettle.
**The gifts**, on low plinths with room round each and a card before it (one text for the row, or short looks): from **Skywatch** a star chart with one star pasted over; from **Ys** a flask of the sea, in which the tide still goes in and out (move it); from **Dalab** a seed in a pot, watered for sixty years; from the **Republic** a steel ingot with a number; from the **Islanders** a chart of sticks
with a shell for an island that is not there; from the **Beast Riders** a saddle for something larger than a horse; from the **Kimr** a cord of knots that nobody has had the heart to translate; from the **True Heirs** an empty frame, *for what is ours*; from the **Seers** a sealed prediction, to be opened when it has happened; from the **Izani** a very large map of the world, on
which Longsong is not. The long narrow room behind keeps **what was not wanted**: Voth's knife, sent back three times; something from Yuni in a locked box, with a letter every year that asks whether it has been opened; a crate from Qiblai turned to the wall; a throne.
**The Bowing Step**: a step up and a lintel low at one point, so that everybody comes in bowing; on the other side so does the house: that lintel is lower.
**The Moss Court**: moss, seven stones, a basin with a bamboo spout, a covered way along the north and east; light from very high up. **Six rooms**, no two alike: the Envoy, the Second Envoy (exactly as good; it was measured), the Scholar, *the Good Bed*, ***Nobody Asks For*** (the best view of the moss, perfectly made up; under the pillow the letter: `deed("letter", ...)`, thread 9,
opens ring 4), *the One Who Stayed* (came for a night, eleven years ago; their coat still by the door, packed). **The Guests' Bath**: a wooden tub for four, a stove.
**Do.** Tea. Sleep (`pass_time` until 6:00) in the Good Bed. Open the letter. Open the Seers' (it has happened).
**Light.** The north sun by the five; the moss court's cool sky; lamps.
**Places.** TALK 24, REST 20 (embrasures), LODGE 14, WASH 6, WORK 4. **Stores** tea_bricks 20, tsampa 40. **Books** `wel.letter` (LS-055), `wel.guests`.

## `tithe`: the Tithe Barn. *A valley, by weight*
`tit.barn` (44.6 x 28 m, 13 high), `tit.scales` (14.4 x 16, 6; the carts' door north), `tit.clerk`.

**Image.** A cathedral of grain: tall blades of sun across dust, and under them fifteen hills of barley.
**Section.** A great timber barn inside a stone house: two rows of oak posts on stone feet at z ±6.6, 7.4 m apart along x, with long curved braces that make the parabola; a roof of planks. The outer (north) wall is five metres thick, and cut by tall slots.
**Fifteen bins**, one a hamlet, each with its sign over it in clay (`P.SIGNS`; the twelve in `NOTES.md` section 3, then Drok-ri lozenge, Dzo-ling steps, Dar-ling somebody), boards that slide up the front, a rule up the side with last year's mark; about 2.8 x 2.6 x 2.4 m. They are not equally full, and not in the order of the hamlets' size. The three that do not farm have cheeses, butter in skins of cloth, bales of
silk and paper. A gallery at y 4 with sacks and a chute.
**The Weighing Floor**: a beam scale four metres across that takes a cart; a smaller one for sacks; tally cords; Manḍē is the day. **Do.** Weigh a sack. Weigh oneself: twice: the second time a little less (thread 1; nobody has mentioned it).
**The Clerk**: a half-door, a stool, eight hundred years of the same complaint in the margin.
**Places.** WORK weigh 4, carry 12, clerk 3. **Stores** barley 12 x 6,500 kg (10 m3 each), butter 900, dried_fruit 600, yak_wool 700, silk 160, bark_paper 1,200, salt 500. **Books** `tit.book tit.complaints`.

## `press`: the Printing Hall. *The house prints what it is willing to be quoted on*
`pre.hall` (44.6 x 28 m, 13 high), `pre.smith` (14.4 x 16, 7; the yard door north), `pre.wood`.

**Image.** One page, four thousand times: the whole height of the hall hung with drying sheets, line over line, and light coming through them.
**Section.** The barn's twin in plan and its opposite in everything: brick vaults on four great stone piers, white, high windows north through the thick wall, a gallery at y 5.4 where the sheets are hung from, lines and pulleys.
Eight presses in two rows (tall timber frames, a screw, a bar polished by two hands), type in cases (the Order's own signs, thousands, each a square of brass), ink tables, stones, a paper vat, a cutter, the folders' long table, crates addressed by seal to nineteen houses. This week it is **the calendar for the coming season**; on one of the four thousand sheets there is a day too many, and somebody has turned that one to the wall.
**Do.** Pull a print: lay the sheet, slide, swing the bar, lift (the press moves; `give("leaf")`). Set one's own name: it comes out backwards.
**The Smiths**: two hearths, a trip hammer worked by water that comes down from the house, a wall of tongs, the hinge for the Great Gate, in hand since last spring. **The Carpenters**: benches, shavings, a cartwheel, eight new spokes for the wheel downstairs, that will not be needed for sixty years.
**Places.** WORK print 24, bind 10, copy 8, forge 6, repair 6. **Stores** bark_paper 1,600, pine_ink 120, sutras 400, brass 120, steel 160, fuelwood 500. **Book** `pre.calendar`.

## `hands`: the Hands. *A hundred seats. The bread is better here.*
`han.hall` (24 x 28 m, 5.4 high, under the Hall of Forty), `han.stair` (2.8 x 7.4 m, **31 m of stair** in switchbacks), `han.low`, `han.hoist` (stair and hoist, 40 m).

**Image.** The house from underneath: low warm vaults on fat piers, and in the ceiling the undersides of eight round stones that carry the bundles overhead.
The works' hall: five long tables, 100 seats, a range with a real cook, loaves, a barrel of pickles, coats, dogs' bowls without a dog. Everything mended once too often and nothing ugly. A board with the bells of every room upstairs, on springs, each with its sign: now and then one shivers (one does so with no wire). A shrine in a niche to a broom. **Four piers more than the building needs**: they stand under four pillars nobody upstairs
can find (the four under the White Stair: at x ±1.0 or so in your hall's middle line; see `ls_z_hall.gd`, `_under`).
**The Servants' Stair**: flights of 0.17 steps between walls polished to the height of a tray, a lamp and a hook at each turn, marks where a hundred years of people have rested the same corner of the same chest. **The Hoist**: a platform on two ropes, a bell, buckets.
**Do.** Eat (it counts: `deed("ate", ...)`). Pull a bell. Rest where everybody rests.
**Light.** Cheap lamps, the range, a slit of day at the top of the stair.
**Places.** EAT 100, WORK cook 4, carry 6, clean 4. **Stores** tsampa 300, butter_tea 200, butter 40, barley 300, vegetables 120, lamp_oil 80. **Book** `han.board` (what the house owes the kitchen).

## `run`: the Run. *Nobody is to hinder whoever is sweeping*
`run.east` (2.2 m wide, **113 m long**), `run.lamp`, `run.south` (114 m), `run.laundry` (32 x 10.4), `run.dry` (50 x 19, open), `run.link`, `run.red` (a stair of 45 m).

**Image.** White sheets in wind, and somebody walking behind one of them who does not come out on the other side.
**The Run** is long and must never be one thing: change what it is made of, how high it is, what one hears and what is stored in it every 12 to 18 m (rock on one side, then brick; steps and a ramp; under the hot runnel; past a row of pails, each with the name of a door on it (the forty brooms are the Asking's); windows onto the yard; a stretch with a floor worn into two tracks by barrows). Every door in it is the back of a door one has seen from the front, and somebody has drawn its
sign on it in charcoal.
**The Lamp Room**: four hundred lamps on shelves with the shape of each behind it, wicks, funnels, a can for each round: the lamplighters go round at dusk, and a second time for the Dark. **The Laundry**: four steaming coppers, tubs, mangles, saffron and red and grey water in three drains that do not mix. **The Drying Ground**: a terrace cut in the hill behind the house, posts, lines, forty sheets (`h.sheet`) that lift all
together; at its edge the valley and, at 7:00, the first sun. It is where people come and go who should not be seen to: a cart, a gap in the wall, a peg with a hat on it. **The Red Pantry and its stair**, narrow, 45 m.
**Do.** Trim a lamp. Take a sheet in. Walk through the sheets (`snare`: a shape stands where one was).
**Light.** Lamps and slots; the coppers' fires; then the whole sky.
**Places.** WORK clean 8, launder 10, carry 8, WORK repair 3 (lamps), REST 6. **Stores** lamp_oil 400, cloth 200, fuelwood 300. **Book** `run.rounds`.

---------------------------------------------------------------------------------------------------------------------------------

# H. The axis and the way in (`front asking round assembly neck`: the lead's own)

---------------------------------------------------------------------------------------------------------------------------------

## The books (written in `ls_books_order.gd`, `ls_books_world.gd`, `ls_books_house.gd`)

Public, the Reading Room: `rea.rule` the Rule of the Monks of History; `rea.coming` how the Order came to the valley, for visitors; `rea.deed` the deed of title, and its nine names; `rea.abbots` the printed Lives of the Abbots; `rea.cataclysm` seven answers to one question; `rea.peoples` a short account of the peoples of the crater;
`rea.invasion` the Year of the Lizardmen; `rea.wheel` who copied whom; `rea.refused` what is not lent, and why; `rea.almanac` the season's almanac.
Teaching: `sch.primer` seen, said, inferred; `sch.essays` three essays, marked; `sch.origins` what is not known about where we come from. `deb.questions` seven propositions. `doj.manual` the first eight pages of the manual of arms.
House: `tab.reading` what is read at table; `cat.howto`, `cat.dreams`; `res.daybook`; `gar.prints`; `sti.petals`; `clo.guests`; `wel.letter` (LS-055), `wel.guests`; `tit.book`, `tit.complaints`; `pre.calendar`; `han.board`; `run.rounds`; `red.wrong`, `red.three`; `hou.cards`; `tes.letters`, `tes.depositions`; `abb.letters`, `abb.predecessors`.
Peoples, Stack I: `sta.heirs` the True Heirs, and whether to deal with them; `sta.seers`; `sta.izani`; `sta.geomancers`; `sta.lizardmen` the watch on the Vale; `sta.kuran` the Utari-Kuran; `sta.snouts` the printed abstract on the Two-Snouts; `sta.kimr`; `sta.republic`; `sta.riders`.
Ancients, Stack II: `sta.fall` why and when, the state of the question; `sta.record` the Record at Qiblai, one leaf a day; `sta.longcount`; `sta.valley` the Ancients' Valley; `sta.kyrene` the wreck; `sta.arcologies` nine arcologies, visited; `sta.megaliths`; `sta.frost` Frost and the new Wanderer.
The Order's own, Stack III: `dee.leaves` the thirty-one leaves; `dee.fire` the day the old house burned; `dee.outpost` who was here before the grant, and what they watched; `dee.invasion` what the printed account leaves out; `dee.seat` the price of a seat; `dee.abbots` the Lives, unprinted; `dee.voth` the persecution; `dee.road` how one goes and how one comes back;
`dee.lefthand` a novice who left. The Strange, Stack IV: `dee.great` the very large ones, and how they are kept; `dee.wheel` on the Procrastinator; `dee.vault` the Vault at Yuni; `dee.pile` the Pile; `dee.erased` a book with nothing in it that has been read four times.
Red Palace: `chr.today`, `chr.minutes`, `chr.gifts`; `sil.log`, `sil.snouts` Lu-Tze's full report with its readers' remarks, `sil.planet`, `sil.kuran`, `sil.throne`, `sil.vault`, `sil.pile`, `sil.voth`, `sil.stations`; `hou.wanderer`. Keepers: `kee.nights`, `kee.oath`, `kee.register`.
