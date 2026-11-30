# Blueprints before interiors: programme a palace or monastery from historical plans (Oct 2026)

Four worked examples in the Krator repo: `settlements/voth/palace/` (the Voth Palace canton), `settlements/iziz/palace/`
(the Iziz palace citadel), `settlements/longsong/` (the History Monks' monastery), `settlements/xanadu/citadel/`
(Erewhon's Sultan's Palace, Pleasure Dome and Vizier's palace). All four run on one generator,
`settlements/voth/palace/blueprint.py`: rooms as data, one labelled PNG per floor, a section, and a furniture
manifest derived from the same data. Read a `BLUEPRINT.md` before starting a fifth.

## Why a blueprint first

A building kit draws walls; an interior planner fills rooms by purpose counts. Neither knows what a palace is *for*.
The first Voth suite data had a 68 x 52 m "apartment" box: the owner's reaction ("we need to think harder about how
historical palaces actually used space") is the brief for this method. The blueprint is the agreed programme, owner-
approved, before any planner data is written.

## The method, in order

1. **Find the owner's design notes** (lore, the build's README, the suite data's own comments) and quote them in the
   blueprint. Keep what the owner fixed (the Voth state-room chain, the Iziz hangar hall, the Erewhon citadel wall);
   question only what was never designed.
2. **Study real plans the owner gives and a few you add.** Versailles, Topkapı (the harem numbered to 93), the Heian
   Daidairi and Dairi, Bangkok's Grand Palace, the Kyoto Kuge-machi, Westminster, the Palatine, the Potala and its
   Shöl, the Jokhang, Shaolin, a Tibetan dormitory plan, the Jetavana and St Gall ideal plans. Wikimedia SVG plans
   usually have their labels outlined as paths: fetch the file's PNG render through the API (`iiurlwidth`) and the
   legend from the file page's wikitext (`prop=revisions`), not the SVG. A journal page behind a bot wall opens in the
   in-app browser when curl gets 403.
3. **Write the lessons as principles**, one line each, and name which plan taught it. The ones that recur: depth is
   rank (a ladder of guarded thresholds); the ruler works in small rooms, not the throne room; ceremony, government and
   residence are three buildings that touch at few doors; service runs parallel and hidden (food corridor, back stair,
   gate of carts); deep plans breathe through repeated light courts; the great officers live where they work; religion
   is in-house; bulk is bureaucracy and stores; there is always a hidden way out.
4. **Ask the owner the forks that change whole floors**, three or four questions at once, each with a recommended
   option: the household's structure (kin only / consorts / a full harem), where government sits, whether to keep the
   build's footprints or enlarge, what crowns the building, what containment holds, scale (confirm *what* the "4x"
   is: a building, or the whole grounds). Ask before drawing; ask again when a mid-turn message changes scale.
5. **Lay out in the build's own frame.** For a canton suite: its `u` (along the axis) and `v` (across) so a rectangle
   transcribes into the suite data. For a placed landmark: the page's world coordinates, with the wall polygon and
   the site targets copied from the layout fragment, so every room is already placed. Note every assumed number (tier
   radii, rock height, storey) in an "Assumptions" section.
6. **One sheet per floor, numbered rooms, a key** with kind, decor level (0 bare to 4 sumptuous), area and a note;
   outlines of the tier above; stairs and shafts as fixed tuples shared across sheets so they line up. A section
   along the axis with heights exaggerated (x2 or x3) and every stair as a coloured line. A tower's floors can be
   drawn side by side on one sheet.
7. **The manifest from the same data.** A programme per room kind (pieces scale with area), a dressing per decor
   level, a key map from the reference culture's set to the target culture's (`voth_court_*` to `xanadu_court_*`),
   and a NEW list of pieces the catalog lacks, each with a one-line description a modeller can build from. Count
   big zones at a quarter of their drawn area (the planner cuts corridors and courts out of them); never dress open
   courts, gardens or voids.
8. **Record the decisions** in `BLUEPRINT.md`, in the lore where the owner's words were new canon, in the build's
   KNOWN_ISSUES when the work is deferred to a rebuild, and in memory.

## Things that bit

- Scale words are ambiguous: "4x the footprint" meant the whole walled grounds, not the main mass; the named
  reference building may not exist in the repo under that name. Say what you used and ask.
- Keep the big state rooms and subdivide the one oversized block (the owner chose this twice) rather than
  re-proportioning everything.
- A new feature of the renderer per project: a polygon wall (`poly`), a `ramp` kind (a Sultan carried in a litter
  has no state stair), frames centred on a rectangle, a culture key map, extra room programmes. Add them to the
  shared generator, not a copy.
- Bash heredocs with backslash escapes break on this Windows setup: patch Python with the Edit tool, or put a drawing
  routine in its own small module and import it.
- The generator takes a minute or two per ten sheets; run it in the background and wait on its output file.

**Laying a blueprint into the planner** (clip each sheet to its tier rather than scale it, zones cut into corridors and
rooms, galleries round voids, doors found outward from the core, exits through battered stone): `SKILL.md` section 5j.
