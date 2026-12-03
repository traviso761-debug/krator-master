# Xanadu sphere 06: dev mode, game mode, the party and combat

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X3** (the toggle and the party anywhere), then
combat in the world with 05, 07 and 08. Combat rules belong to the Sim master's combat sub-session; this session wires
them into the sphere and builds the toggle.

## Goal

**A toggle between dev mode and game mode.** Dev mode is today's: fly, the [T] tuner, the HUDs, teleport to a town,
the sim's panels. Game mode hands control to **the party**: the player leads (first or third person, their own body),
selects and orders members (RTS-style, as the Party Yard), travels, talks, trades, hires, fights, hauls and carries.
Switching never resets the world or the sim. The party can do anywhere in the sphere what it does in Esper and the
Party Yard.

## What exists (nothing has the toggle yet)

- Party: `godot/krator/party/kparty.gd` (selection, mouse orders, F to walk a member by hand, `order_interact(haul)`,
  carts on KWheeled), `kparty_member`, `kparty_combat` (`enlist`, `arm`, `add_ambush`, `enlist_mech`, `add_creature`,
  `board`/`unboard`, stances, `order_attack`/`order_aim`, `use_hazards`, `add_ruin`), `kparty_law`, `kparty_seats`,
  `kcaptives.gd`, `party_hud`, `spawn_panel`.
- Combat: `krator/combat/` (`kcombat_ai`, `_brain`, `_director`, `kcombat_stats.gd` 7-limb health, bleed,
  dismemberment, poise, focus; `_status`, `_arms`, `_hitbox`, `_bestiary`, `_creature`; `kfight_body`, `kragdoll`,
  `kmech_body`, `kmech_crew`, `kcombat_stalker`, `kcombat_audio`), `krator/kcorpses.gd`.
- Esper: `es_fight.gd` (raid → party), `es_dead.gd` (bearers, burial), `es_heroes.gd` (a hero joins, a venture starts),
  `esper.gd` `_make_party` (the player walked by hand). Party Yard `--demo=` fight, haul, carry, captive, hazards,
  storm, ruin, wave, seats.
- Nearest to a toggle: `krator/host_ui.gd` (walk/fly, first/third person), `es_host.gd` (dev tools upper left/right),
  `toggle_chrome()`, `character_lab.gd --mode=combat`.
- **Built but not yet merged:** on `claude/zealous-wiles-500c7d` (10 commits past godot-unity, 2026-12-02/03): morale and
  leadership (shaken, breaking, routed, Rally; raids break as a band), stamina and consciousness (winded, spent, dazed,
  knocked out, dying, revived), athletics and stealth (carry, pace, Sneak, unseen blows, hidden mines), wounds as
  records (festering, fever, sepsis, scars), the sim's needs on the party (hunger, thirst, weariness, cold; Eat,
  Drink, camp), the ability bar and the Test Wizard. Take them from there once merged; the Sim master folds them into
  the shared harm model.

## Owns

`godot/krator/game_mode.gd` (the toggle: one autoload or host node every open-world scene can take, not a Xanadu-only
copy), the party's entry into the sphere (who starts in it, where), travel at sphere scale (on foot, mounted, cart,
barge; a fast-travel rule for game mode, if the owner wants one), the in-world interactions with 04 (hire, bounty,
trade, talk, petition), and `tests/xanadu_party_test.gd`, `game_mode_test.gd`.

## Steps

1. **The toggle** as a shared module (so EH, Oidong and Esper can take it): input, camera and HUD swap; dev panels
   hidden in game mode; the sim keeps stepping in both; a test that toggling twice leaves world and sim state equal.
2. **The party in the sphere:** a starting party (heroes from `es_heroes.gd`'s pattern; Xanadu's people), spawned at a
   town from the town table; walk and ride across ring-streamed ground (01) with the floating origin.
3. **Fights in the world:** sim-rolled encounters (05's raids, 08's predators and Stalkers, the Tin-Skulls) handed to
   `kparty_combat` near the player, as Esper does; the result back to the sim; bodies to `kcorpses`, burial.
4. **Hazards and weather in fights:** `KHazardWorld`, fire, the weather cells (08).
5. **The party's place in society:** hire mercenaries, take a bounty, carry a captive to ransom, sell loot (07), report a
   crime; each through 04's records, not a side system.
6. **Save and load** the party and the world state, if the owner wants it in this stage (ask the master).

## Done when

`game_mode_test.gd` and `xanadu_party_test.gd` green with negatives; a recorded play-through in game mode (GPU shots):
leave Erehwon, travel the Qiblai road, meet a sim-rolled fight, win or lose it, and see the outcome in the news.

## Hands to

The Sim master: the zealous-wiles mechanics (morale, stamina, stealth, wounds, party needs) to fold into the shared
sim. 09: clips and cues the party lacks. The master: the
knowledge sweep (party-in-open-world pitfalls into `godot-worldbuilding`).
