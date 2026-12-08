<!-- Copied 2026-12-03 by the Xanadu sphere master from Antigravity's notes (brain ce4f73b7, erehwon-grand-capital-plan.md), unchanged below. Antigravity's plan; the owner's answers in it are of 2026-12-03. -->

# Erehwon as a grand capital: plan, with your answers

> [!NOTE]
> These are your decisions from 2026-12-03:
> - the lake stays warm and low (−520 m);
> - the city needs a lakeside vista of the Pleasure Dome isle, with a tall Atitlán-style cone on the far shore;
> - an 80 m acropolis;
> - a **walled citadel**;
> - **35,000 people in the city for now**, without overloading the machine;
> - dense lake towns, so the whole capital region holds a large population;
> - the **Caves of Ice move out of the city** to their own nearby site or dungeon.

## Where the native Erehwon stands (82ab6f8ac)

| Measure | Native Erehwon now | Target |
|---|---|---|
| Buildings | 158 lots, about 2 per hectare | about 1,800–2,000 in the city, 12–15 per hectare in the town tiers |
| People | – | **35,000** in the city; about **85,000** across the capital region |
| Walls | none | a walled citadel on the acropolis; open garden city below it |
| Gardens | none, and no garden tiles in the Godot pack | boulevards, a char-bagh, and garden courts on the 8 m garden-tile grid |
| Relief | 39 m | about 80 m: four tiers from the lake up to the acropolis |
| Caves of Ice | `xa_ice_cave` lot inside the city at (290, 332) | a dungeon site of its own outside the walls |

## 1. The vista: lake, isle and far cone

```mermaid
flowchart LR
  P["Acropolis terrace (-440 m)"] --> G["Golden Way"] --> B["Sultan's Boulevard"] --> Q["Lake Gate quays (-520 m)"]
  Q -->|"0.6 km"| I["Pleasure Dome isle"]
  I -->|"about 15 km across the water"| C["North-shore cone, about 3,000 m over the lake"]
```

- **One axis.** The Sultan's Boulevard runs due north from the acropolis to the Lake Gate. At its foot the Pleasure Dome isle sits 0.6 km out, square on the axis (`xa_pleasure_dome_bay` is already at (−20, −618)).
- **The far cone.** In the current bake, the north shore lies about 15 km across the water on the city's line, but no cone stands there; Mount Abora is 34.5 km away. I'll add a new Atitlán-style cone on the north shore:
  - at about (−1,500, −19,000);
  - rising about 3,000 m over the lake, its concave flank running into the water at the far shore;
  - framed right behind the isle on the axis.
  - From the Lake Gate it stands about 9° above the horizon, which is the Atitlán look.
  - It goes into `bake_erehwon_station.py` (the `CONES` list) and is owed as a scale-model edit, like the other cones.
- **Viewpoints**, each a hero shot I'll render and check:
  - the acropolis terrace;
  - the head of the Golden Way;
  - the char-bagh;
  - the Lake Gate quay;
  - a boat on the water looking back at the city.

## 2. Terraces and the walled citadel

```mermaid
flowchart TD
  L["Lake Gate quays (-520 m)"] --> T1["Tier 1: markets, waterfront, dockyard (-515)"]
  T1 -->|"weir terrace + stair street"| T2["Tier 2: middle town, garden market, char-bagh (-500)"]
  T2 -->|"gate waterfall 4 m"| T3["Tier 3: wealthy homes, temple and baths (-485)"]
  T3 -->|"Golden Way flight"| T4["Tier 4: walled citadel, palace precinct (-465 to -440)"]
```

- **Rise:** about 80 m from the lake to the acropolis crown.
- **The sculpt:** `sculpt_erewhon` gets tier benches and retaining-wall lines.
- **Tier breaks:** each has a water feature from the garden tiles (`xa_rill_weir`, `xa_gate_fall`) and coped garden walls (`xa_garden_wall`).
- **The citadel wall:** only tier 4 is walled, using `xa_slate_wall`, `xa_slate_gate` and `xa_slate_bastion`. The city below is an open garden capital.

> [!WARNING]
> The citadel's courtyard buildings in `xanadu-citadel.glb` are hollow: treasurer, barracks, mines, temple, and very likely the chancellor, vizier and envoys too. I found this on Gihon. The pack must be re-exported with the interiors bundle before the palace precinct can use them. `tools/kit_surface_probe.gd` checks each one.

## 3. Boulevards and gardens

- **Sultan's Boulevard (north–south):**
  - 40 m wide, with a central rill garden built from 8 m tiles (`xa_rill_tee`, `xa_rill_jets`, `xa_rill_weir`);
  - a `xa_star_court` at each cross street;
  - avenue trees from the Xanadu flora library at 10 m spacing.
- **Garden Boulevard (east–west, tier 2):** a **char-bagh** where it crosses the Sultan's Boulevard, made of four `xa_garden` quarters around a star court.
- **Blocks:** 96 m blocks and 12 m streets on the 8 m garden grid. Each block gets inner courts from the tiles: parterre, lily pond, pergola, kiosk, painted-vault pavilion. The Grand Baths and the River garden return.
- **The kit pack** `data/erewhon/kits/xanadu.glb` gets re-packed with the 14 garden tiles plus `xa_garden_wall`, `xa_teahouse`, `xa_bath` and `xa_grand_bath`.

## 4. The capital region: lake towns

`BUILD-OUT.md` §1c lists 23 lake towns and isles holding **37,900 people** today. To make the ring dense:

- **The ten nearest shore towns grow by 30–50%**, to roughly 50,000 for the whole ring. They are Āl-Hēḍ, Māiti-Phāuntan, Ṭī-Ṭeras, Plēzhar-Dōm, Insens-Bēring, Thrāis-Wībh, Sanles-Sī, Gārdans-Brāit, Dānsing-Rāk and Sīdarn-Kabhar.
- **Region total:** the city's 35,000 plus the ring makes about **85,000**.
- **How they're drawn:** each town is laid with the same generator, at its own density, along the shore road and the ferry lanes.
  - From the city, the towns show as lit shorelines and boats.
  - Up close, they draw as kit towns.

## 5. The Caves of Ice: a site of their own

- **Out of the city:** the `xa_ice_cave` lot comes out of the laid city.
- **Location:** a dungeon site in **Mount Kubla's lower flank**, about 6 km west at roughly (−5,500, 2,500), reached by a shore road from the west gate.
- **Lore:** "a sunny pleasure-dome with caves of ice". The cold comes from air sinking off the cone down a lava tube.
- **Build:**
  - The mouth is a Godot-native set-piece on the flank.
  - The inside is a chain of chambers on the cavern pipeline (`core/terrain/39-core-cavern.js`), with an ice-crystal material set.
  - It loads as its own scene, entered from the mouth, so the city never pays for it.

## 6. Performance budgets

You asked me not to overload the machine. These budgets are the city's acceptance gates:

- **Buildings:** one MultiMesh per prototype and surface, with distance culling. The aim is 2,000 lots in about 600 draw calls.
- **People:** 35,000 is the city's simulated population, not that many bodies on screen.
  - At most 400 full figures near the camera.
  - Far figures use far meshes.
  - The other people exist as numbers in the sim.
- **Lake towns:** full detail only within about 1.5 km of the camera. Farther out they are impostors, plus lights at night.
- **Memory:** about 3 GB for the scene, tested beside the gallery. This pass showed the machine runs out of memory when a full region loads next to KratorHost, which holds 9 GB.

## 7. Build phases (each ends with hero shots)

| Phase | Work | Check |
|---|---|---|
| E1 | Re-pack the kits: garden tiles, plus the citadel pack with its walls | probe shows every citadel building whole |
| E2 | Ground: tier benches, the north-shore cone, re-bake | vista shot from the Lake Gate |
| E3 | `lay_erewhon.js`: tiers, boulevards, garden grid, districts, about 1,800 lots | plan render, lot count, draw calls |
| E4 | Godot city: walled citadel, gardens pass, avenue trees | the five viewpoints |
| E5 | Lake ring: ten densified towns plus the rest as impostors | boat shot back at the city |
| E6 | Caves of Ice site and dungeon | mouth and chamber shots |

## Still to settle

1. **North-shore cone:** a new named peak, or move Mount Abora from 34.5 km in to about 19 km?
2. **Ice-caves location:** is Kubla's west flank right, or do you want them in sight of the Pleasure Dome, on the isle's side of the lake?
