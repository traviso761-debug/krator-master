# Oidong, Longsong and Gihon pass: what was placed and what I saw

Every image below is a GPU render I took and looked at after placing the pieces. The monastery shots come from a new tool, [monastery_hero_shots.gd](file:///C:/Users/travi/Documents/krator-master/.claude/worktrees/bowl-site-plans-ed1578/godot/tools/monastery_hero_shots.gd). It builds the case alone, without the valley, so it is light enough to run while the gallery is open, and I'll use it for every hero piece from now on.

## Why the Oidong work looked like it "didn't land"

The merge 82ab6f8ac did land. Two things made it look otherwise:

1. **The new Longsong delivery (b483a095d) was never wired in.** It added eight hero kits that no code referenced, and seven sealed-entity presets made for the vault that nothing used.
2. **This checkout was missing build output that git doesn't track.** The other worktree, cool-bartik, had it; this one didn't:
   - **Clothes:** `godot/data/characters/pieces/` is gitignored. Each body's kit lists **1,921 garments whose GLB was never built here**, which is why bodies showed bare.
     - I built the Longsong set (120 male + 120 female; its audit passed). That fixes Novice Tashi, the monks and the Cham dancers.
   - **Jang village:** `godot/data/kits/xanadu.glb` (the village kit pack) was missing, so every village house drew as a fallback box. I copied the local pack over from cool-bartik.

## Longsong hero pieces

### Procrastinator vault

````carousel
![Wheel kit](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/vault_wheel_low.png)
<!-- slide -->
![Breached: fractured drum](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/vault_overview_breach.png)
<!-- slide -->
![LS-001 behind its lattice, frozen](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/vault_niche_LS001.png)
<!-- slide -->
![LS-001 Chronophage, breached](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/vault_niche_LS001_breach.png)
<!-- slide -->
![LS-006 Salt Sovereign (studio)](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/ls006.png)
````

- **The wheel:** the Procrastinator wheel kit stands on the hall floor. Its drum turns, swaps to the fractured drum on a breach, and its glyph bands pulse.
- **The niches:** each niche has a pedestal, the intact and breached lattices, and its LS plaque. I cleared the case's baked bars so the two lattices don't overlap.
- **The extraplanar models are placed.** All 7 spawn with every mesh visible: 13 to 21 meshes each.
  - They now wear their own Longsong presets (`ls_001_chronophage` … `ls_007_rift_hound`) and stand in the frozen-strain pose.
  - While the wheel turns they render as red-shifted ghosts; once it breaks they are fully dressed.

### Radio Room

````carousel
![Overview](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/rr_overview.png)
<!-- slide -->
![Map table with live pins](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/rr_table.png)
<!-- slide -->
![Consoles face the room](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/rr_consoles2.png)
<!-- slide -->
![Anomaly meter](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/rr_meter.png)
<!-- slide -->
![Aerial mast on the roof, behind the dome](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/mast_top.png)
````

- The kit furniture replaces the box stand-ins: map table, 4 consoles, 3 cipher desks, anomaly meter, and the aerial mast on the room's roof.
- My first render showed the consoles facing the wall, so I turned them; the third slide is after the turn.

### Courts and workshops

````carousel
![Prayer wheel now on the paving](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/prayer_wheel_front.png)
<!-- slide -->
![Gate braziers and lamp stands](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/gate_braziers.png)
<!-- slide -->
![Pavilion, banners, tribute chests](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/pavilion_tribute.png)
<!-- slide -->
![Cham stage (festival)](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/debate_court_cham.png)
<!-- slide -->
![Hour bell and braziers at the porch](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/porch_braziers_bell.png)
<!-- slide -->
![Drill ground](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/drill_ground2.png)
<!-- slide -->
![Study terrace benches on the roof](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/study_terrace2.png)
<!-- slide -->
![Woodblock press](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/woodblock_press.png)
````

- **Floating prayer wheel:** it was seated 0.70 m above the court. Every piece now drops onto the floor under it once the colliders are loaded, which puts the wheel on the paving.

### Hall of Hours (your comment)

````carousel
![Dressed: bell behind the clocks](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/hall_of_hours_dressed_orig.png)
<!-- slide -->
![Dressed, looking south](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/hall_of_hours_dressed_s.png)
<!-- slide -->
![Armillary on the west side](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/hall_of_hours_dressed_w.png)
````

- **Added:** the hour bell, a chrono-artisan's bench, an armillary, a globe stand, and a globe chandelier with its own light.
- **The banners** hang at the top of the lit 3.4 m wall band, so they read as "low" because of what is above them.
- **The real problem is the black drum above that band.** It stays unlit even with a light added up there. I tried two fixes and reverted both:
  - lifting the wall hangings, which didn't move the visible banners;
  - adding an inner skin to the drum, which stayed black.
- So the hall is fuller, but **still has the black void overhead**. Fixing it means working on how the interior lighting covers the drum, or re-exporting the case with a ceiling.

## Other fixes

| Issue | Cause | Fix |
|---|---|---|
| **Gihon floating parapets** | The citadel pack's courtyard buildings (treasurer, barracks, mines, temple) are hollow: their walls depend on room-plan data the pack's export lacked, so only the parapet rings were baked. | Whole Xanadu buildings stand in those lots until the pack is re-exported. Gihon test 8/8 passes. |
| **Trees crowding the monastery wall** | Nothing kept the valley's trees back from the walls. | A 30 m zone round the monastery where no wild tree grows. Grass and ground cover stay. |
| **Jang stand-ins** | The village kit pack was missing from this checkout. | Copied the local pack over (no repo change). |

````carousel
![Gihon after](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/gihon_after.png)
<!-- slide -->
![Jang after](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/jang_after.png)
<!-- slide -->
![Monastery wall: tree clear zone](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/oidong_wall_clearance_east.png)
<!-- slide -->
![Novice now clothed](C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/hero/novice.png)
````

## Still open

- **Grid lines on the ground (your comment):** they appear only where the grass didn't load for that shot.
  - At the same spot, another shot (9:00 and 16:00) has full grass and no lines.
  - Forcing a grass rebuild before each shot didn't help, so I reverted it.
  - The lines themselves are in the bare ground surface, so they may also show in play wherever grass is thin. I haven't pinned down their source.
- **Other unbuilt garments:** the other 1,921 − 120 missing garments per body, across many cultures, still need their builders run in this checkout.
- **Erehwon:** the grand-capital plan is in [erehwon-grand-capital-plan.md](file:///C:/Users/travi/.gemini/antigravity/brain/ce4f73b7-cf32-42eb-9a8b-9a565582ce6a/erehwon-grand-capital-plan.md) and waits on your answers.
- **Git:**
  - Another session working in this same worktree committed my staged work inside its Skywatch commit, 07e6c3fbf. My follow-up commit, abe6e5afc, records that.
  - Pushed to `claude/esper-godot`.
  - `godot-unity` is 21 commits ahead. I haven't merged it, because merging rewrites the working tree that the other session is using.
