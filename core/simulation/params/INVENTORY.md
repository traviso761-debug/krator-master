# Where the sim's numbers lived, 2026-12-03

The Sim master's first inventory (two read-only sweeps, one over the JS tunes and `core/simulation`, one over the
Godot game systems). Line numbers are of `godot-unity` 14b0dc961. **Moved** marks what `params.json` now holds.

## The order they move in

1. **Party needs** (`kcombat_needs.gd`): **moved** 2026-12-03 (the worked example).
2. **The clock**: one day length, one step list. Today there are four days: `xs_world_sim.gd` (1 game minute a real
   second: 24 real minutes), `catch_bowl.gd:1701` (`clock_rate` 60 of game *seconds* a real second: 24 minutes),
   `ehighlands_world.gd:856` (`clock_rate` added as game *minutes*: 60x the Catch Bowl's at the same value), `sky.gd:18`
   and `hazard/states/breath.gd:25` (4320 s: a 72-minute day), `kparty_law.gd:35` (a held day is 6 real seconds); the
   JS pages' `secPerMinute` 60 (default), 18 (isle demo, Pinnacle Rock, Theodiga), 3 (Blakhed) and Voth's and Loj
   Twenny's `timeScale` 6. `clock.day_real_min` (proposed, 48; 60 since 2026-12-09, ledger `travel-pace-1to20`) is the one; ledger `secperminute-per-town`.
3. **Movement**: `kparty_member.gd:10-12` WALK 1.9, RUN 4.4, RUN_OVER 9 against `kfight_body.gd:13-15` WALK 1.9,
   RUN 4.2, RUN_OVER 6 (one quantity, two values: combat to settle); the sphere's walk 1.35 (06); `world_walk.gd:35` 6.0
   (a free camera); `kparty.gd:27` HAUL_PACE 1.25; `kinventory.gd:42` athletic_pace 0.85-1.15; `kinventory.gd:56`
   speed_mult by burden. The JS: `SIM.TRANSPORT` (`77-sim-5r-routes.js:29`), the tunes' `speed` (km a day: Bowl and
   Catch 30, East Highlands and Stalker 24, East Rift 25) and `winding` (1.0-1.28).
4. **Harm** (step 5, the shared harm model): `kcombat_stats.gd` (KO_PAIN 100, WAKE_PAIN 55, KO_BLOOD .45,
   DYING_BLOOD .25, clot .02 / .035, blood regen .15/s, stamina max 60 + toughness .4 + strength .2, regen
   (8 + toughness .08) x (1 - .6 burden), WINDED .3), `kcombat_wounds.gd` (MIN_DMG 6, wound kinds' infection and pain,
   heal 1/(6 + 40 size) an hour), `kparty_combat.gd:2592` (KO_MIN_S 6, DYING_BLEED .6), `kcombat_needs.gd` HARM
   (**moved**: `harm.want`), `fire/kburnable.gd:21` (burn rates by material), `kcombat_status.gd:30` DEFS,
   `weapons_data.gd` (the weapons table).
5. **Morale**: `kcombat_morale.gd:11-19` (SHAKEN 40, BREAKING 20, ROUTED 5, RALLY_TO 25, LEAD_M 12, NEAR_M 15,
   SAFE_M 20, ODDS_K 9, HURT_K .35), `:48` rest, `:56` drift; `kparty_combat.gd:2842` LEAVE_M 19 (set by hand under
   SAFE_M 20).
6. **Detection**: `kcombat_ai.gd:18` AGGRO_M 14 and `kparty_law.gd:27` SEE_M 14 (one quantity, two constants),
   `khazard_set.gd:384` NOTICE_M 30.
7. **Items and carrying**: `kinventory.gd` carry_cap_kg and lift_cap_kg (the same formula twice), pull_cap_kg's
   rolling .07 and `kparty.gd:28` ROLLING .07 (twice); item mass is already data (`items.json`, `materials.json`).
8. **Crime and unrest**: Godot `crime.gd:24-30` and `unrest.gd:22-33` against the JS defaults in `77-sim-6-crime.js`
   (seen base .05 vs Godot .1, arrest base .6 vs .7, reach 300 vs 400) and `77-sim-6-unrest.js:47-50`: the parity test's
   first rows (step 4).
9. **Economy** (the economy sub-session): the region tunes' `diet` (12 places), `farm` and `netKgHH` (xan, Longsong),
   actor scales, caravans (Catch and Stalker identical: beasts 40, water 30, fodder 6, loss .5, 6 days, 200 kg a
   beast), tolls and cuts, `77-sim-6-economy.js` and `77-sim-6-money.js` defaults; `ksim_governance.gd` tax and tariff
   rates.

## The JS needs tables (step 1's mirrors, and the needs sub-session's first work)

`rate`, `work`, `weight` are typed again per town: Voth (eat 4, drink 5), the isle demo (eat 4, drink 3), Drum
(hunger 4.2), Torus (hunger 4.0), Blakhed (eat 3.6), Loj Twenny (eat 3). Bands (70/50/30/0, eff 1/.92/.8/.65), loyalty
tau 4320, init 25, pain 1.5, dwell 60, jitter 30, keep 1.25 are repeated word for word in Voth, the isle demo and Loj
Twenny. The need *names* differ too (eat/hunger, sleep/rest, socialize/company/social): one vocabulary is the needs
sub-session's first decision.

## Per-place differences found (all in `ledger.json`)

xan's per-place `terraces` and `fishK` and the province yields; lz's per-place totals (`make`, `extra`); Shumar's
giant diet; Blakhed's warmth, vital hunger and salt seasoning; Loj Twenny's meal; Drum's and Torus's `SIM.site` yields;
Umapampa's `circuitBoost` 3.5; the East Rift's caravan keep; the isle demo's thirst; the per-town `secPerMinute`; the
grain diet's spread across the tunes (115-233 kg a head a year, made up by other foods). No literal "x1.4 for this
town" was found in the region tunes; the per-site yields in Drum and Torus and Umapampa's boost are the nearest.
