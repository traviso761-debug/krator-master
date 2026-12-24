# Map session: edit 51, Lake Erehwon rivers, inland villages, Thalaba's river (2026-12-07)

These scale-model edits go into the queue. The next free key is 5.1e51.

## The owner's request

The owner asked for this in the xs01 session (`local_0feedbdf-7bc2-49aa-91a7-fd81dd79d48c`). Its brief keeps it out of `tools/scale-model`, so the work comes to the map session. The owner's words, verbatim:

> "I want to add a couple more rivers with realistic erosion. We'll also have e a few inland villages of 750-1k plus 2 associated hamlets each. Also, look at Thalaba's river - it looks disconnected and I doubt it's taking the most direct path to the lake"

## What the owner marked on the map

xs01 read these places from the map, in drawn metres.

1. **Rivers** (drawn in blue):
   - from Phish-Mārkit, west and south, to about (-246k, -66.7k);
   - from Qorī, south, to about (-243k, -64.5k);
   - from Erehwon, south-east, to about (-234.5k, -63.2k).
2. **Village sites** (red circles): about (-244k, -66.6k), about (-234.8k, -63.7k), and about (-230.8k, -67.2k) east of Ālph-Hēd. Each village holds 750-1,000 people and has 2 hamlets, placed by core/hamlet's rules.
3. **Thalaba's river.** This is what xs01 read in `godot/data/xanadu-drawn/index.json`:
   - Āirã Siṭrīm, Reḍ Ḍrāi and Keb Ḍrāi join Solṭ Siṭrīm by Thalaba.
   - Solṭ Siṭrīm runs about 4.5 km west along the rim and stops at (-239903, -72587). That is 369 m short of Qol Siṭrīm's head. Qol Siṭrīm reaches the lake's NW arm.
   - Swīṭ Siṭrīm, from (-237942, -71670) north of Phēr, is cut off: its head is 2.3 km from Solṭ Siṭrīm.
   - The direct route looks like south from the confluence (about -237.9k, -73.1k), through Phēr's valley and down Swīṭ Siṭrīm. That is about 2.5 km, against the 8 km the river runs now.
   - Whether the rim lets the river pass there is for the model to say. If it does, join the river into that existing valley rather than carving a new one. The owner's standing rule is to route rivers into gorges already carved.

## How to run it

1. Convert the drawn metres to model px, then check them against the pins.
2. Work on the current line. origin/main is now f385f2313. Check that your base holds edits 49 and 50.
3. Run test_smodel and the usual re-bakes.
4. Stop if C: falls under 20 GB free.
5. Commit on your own branch. Don't push.

## Before you commit

Report to the coordinator first, with a before/after of the Thalaba route and the six hamlet sites, so the owner can see them.

Ask rather than guess if either of these happens:
- the rim blocks the direct route;
- a marked site lands on water or a cliff.

Once the commit lands, give it to xs01: it re-bakes the drawn ground.
