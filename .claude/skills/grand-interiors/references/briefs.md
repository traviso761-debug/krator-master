# The brief: write this page before any code

## The worksheet

1. **Who is it for, and what does it do to them?** One sentence. (The Sanctum: it makes a petitioner small, a servant invisible and
   an Heir alone.)
2. **The idea of movement**, for the whole building, in one line a child could draw.
3. **Who may go where.** Two networks at least: the served and the serving. Say where they cross, and who looks away.
4. **The way through**: eight to fifteen zones in a row. For each: name, height, lux, colour, sound, one image, one thing to do, how
   one leaves it. No two neighbours alike in height, light or sound.
5. **Three layers of time**: who built it, who altered it, what is broken and still used.
6. **The laws** of the culture that touch the eye: colours banned, metals allowed, how faces are shown, what script stands on walls.
7. **One object met three times** along the way.
8. **What a visitor may do that the building did not intend.**
9. **The staff's own place**, and where the servants' way ends (stories.md).
10. **The numbers that can sink it**: light down its shafts, people out of its doors, weight on its feet, metres of shelf or niche or
   bed. Work them out now (`godot/sanctum/tools/audit_plan.py`).

If the plan exists already, audit it with 10 first, then read it with 1 to 9 and write down what it does not answer. Revise freely, and
keep a table: what it said, the check, what was done.

## An arcology

- **It is a section before it is a plan.** Ask where daylight comes in, how far down it goes, and who gets it. The answer is the
  society.
- Grammars to keep apart: infrastructure (few, huge, wet, loud), the street (a void with fronts), the dwelling (repeated by
  hundreds: design one floor of doors well and draw the rest by MultiMesh), the works, the government, the garden.
- Its great rooms are leftovers of engineering: the shaft, the transfer floor, the root of the core. Use them; they are true.
- Movement: a slow way up that means something, a fast way that is a favour.
- Its danger is repetition without rhythm. Every tenth thing must differ: a lit door, a banner, a missing panel, a garden gone wild.
- Good next ones here: **Arcoforte** (`kits/arcoforte`: a sea cliff, so light comes from one side only and the sea is under the
  lowest room; its rooms are already data in `AF_INT`) and **Cascade** (`kits/cascade`: water through the building is its power, its
  noise and its clock).

## A monastery

- **It is a timetable before it is a plan.** Write the day's offices first; each hour has a room, a light and a sound, and the plan is
  the shortest way between them in slippers in winter.
- The cloister is the hinge: one square of sky everything turns round. Everything is entered from it; nothing looks into it.
- Grammars to keep apart: the great room for all, the cell for one, the long room (dormitory, refectory, library), the kitchen and
  its yard, the treasury, the way of the dead.
- Light is scarce and earned: one lamp per reader, a high window for the hour that matters, a night stair in the dark. Compute the
  window for the day of the feast.
- Silence is a material. Design what is heard through a wall; footsteps should tell stone from board.
- Movement: a procession. Give the visitor a place in it, or a reason to stand aside.
- Backstage: the bakery, the bell-ringer's loft, the scriptorium's rubbish.
- Its danger is piety without people. Somebody is late, somebody is asleep in choir, somebody is counting candles.
- Good next ones here: the Order's **motherhouse at Longsong** and its **northern house at Silkhead**
  (`core/region/MONASTERY-NETWORK-SCOPE.md`), each with a radio nobody mentions in a cell nobody finds.

## A palace

- **It is a filter before it is a plan.** Each room lets fewer people through than the last. Count them: a thousand in the court, a
  hundred in the hall, ten in the chamber, one at the bedside.
- The enfilade and the corridor behind it are two buildings in one: guests walk through rooms, servants through walls.
- Grammars to keep apart: the court, the hall of state, the apartments (public to private along one line), the women's or family's
  court, the kitchens, the chancery, the stables, the garden.
- Light makes rank: the throne has the window behind it or above it, never beside it.
- Movement: waiting. Make the waiting rooms the best rooms: what a petitioner stares at for four hours is the palace's true face.
- Backstage: the wardrobe, the silver room, the listening closet.
- Its danger is gold. Use one metal, on edges only, and let one room be plain.
- Good next ones here: the **Forbidden City** (`kits/forbidden-city`: it stands outside the Sanctum's gate, has its plan as data and no
  interiors drawn, and shares this palette and these residents), the Emir's palace (`kits/yuni`), Kautoa's (`kits/islanders`).

## What transfers and what does not

The kit, the light parts, the zone, the tests and the drawing tool transfer whole. The palette, the parts' ornament and the figures'
dress do not: make each culture's own by material key (`mats.add`), its own `Parts` for ornament, and its own cut of robe, from the
kit in `kits/<culture>`. The Sanctum's laws (no red, closed eyes, cyan only on Ancient fabric) are the Eternal State's and nobody
else's.
