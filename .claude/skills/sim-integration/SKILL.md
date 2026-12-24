---
name: sim-integration
description: >-
  Workflow and pitfall runbook for bringing a Godot Krator settlement's simulation to Skywatch's rules:
  the Skywatch-rules audit test, goods in drawn containers with recorded holdings (kg and m3), a carrier
  for every move (porters, shoppers, farmers, carts, caravans), KMoney accounts, the production governor,
  spoilage, a player trade screen, and how to trace the economy that bounded stores expose. Activate
  whenever auditing, porting or extending a town sim in godot/ (sw_sim_layer, es_sim_layer,
  ov_monastery_*, a new <town>_sim_layer), godot/krator/sim/town/, KMoney or the trade window, or when a
  town test reports hunger, empty shops, stacked people, ledger residuals or overfull stores.
---

# Town Sims on Skywatch's Rules

Skywatch (`godot/skywatch/sw_sim_layer.gd`, on `godot/krator/sim/town/`) is the reference sim. Longsong
(`godot/oidong/ov_monastery_*.gd`) and Esper (`godot/esper/es_sim_layer.gd`, `es_goods.gd`) were brought to its
rules on `claude/skywatch-sim-audit` (2026-12-11/12). This skill holds how that was done, so the next town (the
isle demo, Xanadu's towns) starts from it.

- [references/modules-and-towns.md](./references/modules-and-towns.md): the shared modules' APIs, each town's state
  of parity and where its code lives.
- [references/pitfalls.md](./references/pitfalls.md): every trap met so far, with its fix.

The owner's rules behind this: `CLAUDE.md` "Goods have real storage and logistics", `godot/krator/CARGO.md`,
`godot/CLAUDE.md` rule 7 (zero placeholder box NPCs or carts, 0 off-bed sleepers, 0.00000 goods and money residual).

## 1. Audit first

Copy `godot/tests/esper_sim_audit_test.gd` (or `longsong_sim_audit_test.gd`) to `tests/<town>_sim_audit_test.gd`,
point it at the town's scene and sim, and run it **before** changing the sim. List what fails; that list is the plan.
Longsong began at 4 of 16, Esper at 13 of 22. The rules (names as in the audits; no apostrophe or colon in a name):

| Rule | Passes when |
|---|---|
| H1 day fixed | the host ticks the sim with the sky's day, not day 0 (role weeks and feast days come) |
| H2 two clocks | people step by the minute, the economy by the hour (`_produce_hour()` from the minute step) |
| C1 teleport | nobody moves more than a minute's walk (72 m x 1.25 + 3) in a minute |
| C6a stuck walking | nobody is on the way more than 90 minutes |
| C7 work | the workers work |
| C8 off bed / housed past beds | a bed per sleeper, homes capped at their beds |
| C9 meals | two meals and a drink a day each |
| C10 seats | the seated have seats |
| C11 stacked | no two people on one spot |
| C12 (Longsong) | carts never on steps |
| I1 lost | the goods ledger closes (residual under 1e-3) |
| I2 teleport | every hand-over at a door (within 12 m of the giver) |
| I3 used remote | nothing used from afar (the user was at the place within 1.5 min) |
| I4 over containers / no containers / holding assumed | no store over what its drawn containers hold; every store has containers; every holding recorded, not guessed |
| I5 cart over / no mass limit | carts and caravans bounded by kg and m3 |
| I7 conjured | nothing made with nobody at work |
| G1 ungoverned | the governor keeps stocks bounded |
| S1 no spoilage | perishables spoil |
| M1 money books | KMoney `check()` closes |
| T1 trade | the player can buy at a shop through the trade window |

Run it 2 days for iteration, 4 days before calling it done.

## 2. Bring the sim up, one system at a time

1. **Containers.** Give every good a density (`KG_M3`). Lay each store's, shop's and works' pieces along its walls
   through the interiors planner, off its own furniture, bunks and public pieces, and draw them. Capacity is what they
   hold: `cargo_amounts.json` rule, else `KratorItemCatalog.BASE_CONTAINER_SPECS` by `cat_proto`. A kit's own bins and
   towers are bulk room. Room per good: `min(cap_kg - held_kg, (cap_m3 - held_m3) x density)`.
2. **Carriers.** Every move is a carry with a bag bounded by the carrier's strength (Esper: adult 30 kg, elder 12,
   child 8). Acts: BUY and DOLE (carry home), STOW (into the larder), FETCH and DELIVER (porters), the farmer's basket
   from the field's sacks. An hourly plan opens jobs to refill each shelf to its keep and to move surplus to stores;
   porters claim the nearest. Carts and caravans load by kg and m3 (Esper: 150 kg and 0.6 m3 a camel).
3. **Money.** KMoney accounts: the treasury, each till, each household's purse, a caravan's road account (opened on
   arrival, burned on leaving), the player. Pay at every hand-over (the receiver's till pays the giver; farm loads go
   unpaid). Wages from what the treasury holds over a reserve.
4. **Governor and spoilage.** `KTownGovern.look` hourly over the works and fields; `KTownSpoil.night` nightly.
5. **Trade screen.** The market's keepers get a Trade action; the host opens `TradeWindow` bound to the sim's own
   shop record and accounts and books the trade back into the sim (`esper.gd` `open_esper_trade`).

## 3. Walking speed and the clock (the owner, 2026-12-12)

"Citizens ideally should not be zooming around but walk at realistic speed when clock is at 1x."
- The 1x clock is `KGamePace` (`godot/krator/game_pace.gd`): a game day in 72 real minutes (`clock.day_real_min`, the
  owner 2026-12-13; 60 before), so a game minute is 3 real seconds.
- A town's people walk `town.walk_ms` 1.43 m/s (the owner, 2026-12-13), which is 4.29 m per game minute:
  `KGamePace.town_m_per_min()`. Count every walk in the sim at that rate, the same seconds the figure is drawn in.
- Never count walks faster than they are drawn: core/simulation's `timeScale` 6 shortcut, or Esper's `WALK_M_MIN` 72 m
  per sim minute, which zooms at 1x.
- A walk across a town then takes an hour or more of game time: a 300 m walk is 70 game minutes, and Esper's people
  spent a quarter of their time walking before its plan was redone. Absorb it in the plan, not the speed:
  - chain errands;
  - eat where you work (a mess at the works);
  - put stalls or kiosks on the homes' streets;
  - house workers near their works;
  - aim for most daily trips under about 100 m (30 game minutes);
  - match workers to posts by lane distance from home, shortest pairs first (Esper `_give_works`);
  - far workers go out once a day with packed meals and a full skin, and rest at the works at noon;
  - pick a place for an act by distance, never in turn by the person's index (Longsong `_place_for` did);
  - talk where you are when every meeting place is far (Esper `NEAR_TALK_MIN`).
- Audit the share of time spent walking (C6b, at most 15%), and print it by purpose: the breakdown names the trips to
  cut. The stuck rule (C6a) is the longest planned walk plus a margin, not a fixed hour.
- Heat and cold run on game hours, so a long walk in the sun is now its own danger: a hot body is struck in about 11
  game minutes in a dead-heat sun. Put shade and water where the work is (Esper's gardens' shades), turn for it early
  on a hot day, and wait out the heat where you are rather than walking into it.
- **A test steps the game's clock** (`KGamePace.game_min_per_s()`; sim-implementation §7). **Update a walker's node as each
  is passed**: set to the destination when the walk is planned, a change of plan sends them straight through the air
  (Skyroost). Test a walker's height against the drawn ground, not only the path. (sweep 2026-12-17)

## 4. When the audit shows hunger or empty shops, trace it

Bounded stores expose an economy the old unbounded sim hid. Do not tune blind. Write a throwaway probe under
`godot/tests/_probe/` (delete it before committing) that loads the scene, steps `sim.call("step_minutes", 1.0)`, and
prints one place each sim hour: workers present against `posts`, the governor's `gov_k`, stock, `held()`, shortfalls,
jobs bound for it. One run of a probe like this found each cause in Esper (see the pitfalls). Raise a rate only after
the trace shows the rate is the limit.

## 5. Run and check

- One Godot job at a time on the machine (`tasklist /FI "IMAGENAME eq Godot_v4.7.2-stable_win64_console.exe"`),
  headless: `Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/<test>.gd -- <args>`.
  An audit or town test takes 5-10 minutes: run it in the background.
- The town's own tests must still pass (a sim change moves their numbers: pitfalls).
- GPU shots of the drawn containers from inside each store, on the rtx lane:
  `python tools/harness.py lock --lane rtx -- <godot> --path godot res://<town>.tscn '--' "--shot-batch=<json>"`.
  Inspect every PNG. Hour 10 shots came out dusk-dark: shoot at 12.
- Commit by path with `python tools/commit.py -F <msg>`; never the `.uid` files or hard-linked kit packs.

## 6. Before calling it done

- [ ] The town's audit passes every rule over 4 days; its own tests pass.
- [ ] No store holding guessed (`I4 holding assumed`); new pieces' holdings added to `cargo_amounts.json`.
- [ ] 0 hungry and 0 doles in a normal day, or the reason written down.
- [ ] Walks counted at the drawn speed under KGamePace's 1x; the share of time spent walking reported.
- [ ] Shots show the containers on the floors, not inside kit geometry.
- [ ] The town's state written into [references/modules-and-towns.md](./references/modules-and-towns.md).
