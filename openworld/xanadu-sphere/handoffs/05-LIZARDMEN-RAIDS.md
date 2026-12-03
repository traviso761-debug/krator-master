# Xanadu sphere 05: the lizardmen frontier and raids

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X6**. The lizardmen are **semi-abstracted** in
this stage: their towns aren't built in Godot (the mid-rift is the next stage), but their polity, war bands, trade,
diplomacy and raids are fully in the sim, and their raiders come into the world as bodies.

## Goal

Raids go both ways across the Marches. Lizardmen war bands strike the Sultanate's forts, camps and caravans; the
Sultanate's forts, mercenaries and the player strike back. Outcomes are booked in the ledger (take, losses, captives,
ransoms), feed the news and relations, and change the frontier.

## Read first

- `core/simulation/LIZARDMEN-CENSUS.md` (74,500 by default, D3; §5.3 the war bands: Tuatara's 150 raiding
  march.w/s/e at 818,1531 / 843,1546 / 853,1540, Komodo's 120 raiding the Golden Tears' camp at 850,1628; the frontier
  posts South-Rim Muster 820,1546 and Gold-Lode Watch 856,1624; §6 the planned `lizardmen-east`/`-west` cuts).
- `core/region/data/lz-tune.js`, `core/simulation/PLAN-LIZARDMEN.md` (Z0-Z2, Z4 raids, Z5 the joint run with the
  Sultanate, built in JS), `PROPOSAL-LIZARDMEN.md`, `core/region/52-region-raid.js`, `lz-join.js`,
  `PROPOSAL-SOUTH-INTEGRATION.md` §4.1 (lizard habitation stops near +200 m; the Marches' forts hold the +300-800 m
  scarp passes).
- Godot: `godot/esper/es_sim_layer.gd` (a full raid system: **the template**), `esper/es_fight.gd` (a sim-rolled raid
  handed to KPartyCombat when the player is near), `xanadu_march_post.gd`, `er_sim_layer.gd` (its `raid := {}` stub),
  `kparty/kcaptives.gd`, `kcombat_bestiary.gd` (a generic `lizard` entry only).
- People: `core/charactermodels/data/peoples.json` `lizardmen` (scale 1.25, castes, bronze arms), `NONHUMAN.md`,
  `tools/mods.py`, `reptile.py`, `digitigrade.py`; garments `cultures/lizardmen.py`, `lizardmen_native.py`.

## Owns

The lizardmen polity records in Godot (from `lz-tune.js`), the war bands, the raid layer for the Marches
(`godot/xanadu/xa_raids.gd` or similar, ported from Esper's), the war camps as places (`kits/lizardmen` `lc-*` tents),
Lizardman warrior profiles in the bestiary, and `tests/xanadu_raid_*_test.gd`.

## Steps

1. **Port the JS raids to Godot data** (Z4/Z5) through `south-join.js`'s export, with the parity test.
2. **Raids into the sphere:** Esper's raid layer generalised to the Marches: bells, gates, militia, the forts'
   garrisons and mercenaries (04), the four outcomes, take booked as stolen. Far from the player, resolved in the sim;
   near, handed to the party's combat (06) as Esper does.
3. **Raids out:** the Sultanate's punitive raids and the player's ventures into the scarp passes and the war camps;
   captives taken both ways (`kcaptives.gd`: ransom, question, recruit).
4. **Lizardman fighters:** bestiary profiles per caste and arms (bronze; size 1.25), using the character mods (marked
   test: ask the props/outfits domain session via 09 for what's owed: scale textures, body UVs).
5. **The frontier moves:** relations, news and the forts' state (kept/damaged/ruined: `80g-xa-fort.js`'s states) follow
   the raids; a bad year (X5's planned phase) raises raiding.

## Done when

A replayed season has raids both ways booked in both polities' ledgers; a raid near the player becomes a fight and its
outcome returns to the sim; captives can be ransomed; the peer check still passes (raids are inputs, not tune-skews).

## Hands to

The Sim master (combat sub-session): Lizardman warrior stats on the shared harm model. 09: the war-camp props, warriors'
arms, clips (lizard gait, tail strikes), audio. The master: the knowledge sweep.
