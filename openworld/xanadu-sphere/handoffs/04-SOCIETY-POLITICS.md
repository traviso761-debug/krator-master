# Xanadu sphere 04: society and politics

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X5**. Xanadu's society as **data and wiring
on the Sim master's shared rules**; its needs, economy/trade/diplomacy and combat sub-sessions own the rules. Anything
new is a proposed mechanic to the Sim master (architecture doc, 2c), and goes ahead on this branch meanwhile.

## Goal

The Sultanate runs: dues flow up, decrees come down, guilds and houses trade and compete, crime is committed, caught
and tried, news travels at the speed of people, the Prismarchy's eight orders act, mercenaries are hired, pilgrims
walk, and the History Monks keep the record. The player sees it in the world and the HUD, and can take part.

## Read first

- `LORE.md` l. 560 (the six guilds) and 587-618 (the Prismarchy: eight abbots, eight colours; Saffron is the History
  Monks, with 1/8 of the council's income).
- `core/simulation/PROPOSAL-XANADU.md` (X0-X2 built; X3 priced gateways, X4 temple estates, X5 Marches and bad years
  planned; the three houses l. 380-387), `PLAN-POLITICS.md` (a draft), `PROPOSAL-SOUTH-INTEGRATION.md` §3.3 (the
  12-node History Monks network).
- `core/region/MONASTERY-NETWORK-SCOPE.md` (HM-01 Longsong 1,500; HM-03 Qiblai 300; HM-04 Theodiga 25; HM-05 White
  Gills), `MERCENARIES-SCOPE.md` (MC-02 Izani "Watch", MC-03 Yuni rifles at Strongwall; the Two Horns' muster courts at
  Strongbow and Qiblai; 60 musketeers in `XAN_TUNE.muskets`), `CONTRABAND-LAW-PENAL-SCOPE.md` (opium, cacao and wine
  legal outside the dry spokes; gold and opal smuggling past the Mint; false qud dies; penal labour at the Strongwall
  adits, a pardon for those who help repel a raid), `BANDITS-PIRATES-BOUNTIES-SCOPE.md` (the Tin-Skulls, Strongbow's
  bounty board), `ESPIONAGE-DIPLOMACY-SCOPE.md` (the Nulab embassy, the Dalab pact, blueprint heists on Erehwon's domes),
  `CONVOY-LOGISTICS-SCOPE.md` (the Great Caravan, the Trans-Catch convoys, the Strongbow lift and Landing portage),
  `CONTINENTAL-SCOPE.md` ruling #79 (the pilgrim circuit).
- Godot: `krator/sim/ksim_world_polities.gd`, `ksim_governance.gd` (`PRISMARCHY_SEAT`, attached to nothing),
  `ksim_polity_hud.gd`, `krator/news.gd` (KNews), `krator/crime.gd`, `krator/unrest.gd`; Skywatch's tests
  `skywatch_law_test`, `_news`, `_trade`, `_unrest`, `_player_talk` as the pattern.

## Owns

Xanadu's polity records (the Sultanate, the Treasury `xan.citadel`, the provinces, the Prismarchy and its eight orders,
the six guilds, the three houses, the mercenary companies, the History Monks' nodes), the decrees and offices, the
crime and law tables for Xanadu, the news wiring, and `tests/xanadu_society_*_test.gd`. Not the rules.

## Steps

1. **Settle the facts** from the master's decisions (D2, D4-D7, D9), and fix `ksim_world_polities.gd` to match
   (Theodiga as the Vale seat, Strongbow the Sultan's, Esper/Solta/Mantis outside, the Mint where D7 puts it).
2. **Governance.** Attach `PRISMARCHY_SEAT` to Qiblai; the Sultan's court and the Vizier at Erehwon; the provinces'
   dues and the Sultan's Fifth from `XAN_TUNE` (03's export). Decrees that change prices, dues, patrols or festivals,
   and their effect visible in the towns.
3. **The Prismarchy's orders act:** each of the eight a polity record with its house (02's scenes), income share,
   people and one thing it does in the sim (the Flashing Eye scouts the Rift; the White Lily heals; the Beacon signals;
   the History Monks record events into a chronicle the player can read).
4. **Guilds and houses:** the six guilds' halls and dues; the Two Horns, the Golden Tears and the Rare Devisers trading,
   lending and hiring; contracts between them (a proposed mechanic if `SIM.contract` doesn't exist).
5. **Crime and law:** smuggling past the Mint, counterfeit qud, theft, the watch, trials, fines, penal labour; bounties
   at Strongbow; the Tin-Skulls on the Catch rim as the one bandit band.
6. **News and diplomacy:** KNews across the sphere at the speed of travellers and heliographs; relations with the
   Dalab, Iziz, Yuni, the Geomancers and the lizardmen (05) moving with events.
7. **Mercenaries:** the muster courts, hiring for the Marches, pay from the Treasury; the player can hire (06's party).
8. **Pilgrimages and the History Monks:** the circuit's meaning (stops, offerings, lodging, the monks' record), with 03's
   walkers; Longsong's fealty and esteem bills with the citadel.

## Done when

A replayed season shows: dues paid and spent; a decree and its effect; a crime, its trial and sentence; a news item
reaching a town days after the event; a mercenary contract signed and paid; pilgrims completing the circuit; the
History Monks' chronicle listing them. Each in a headless test with a negative. The peer check still passes.

## Hands to

The Sim master: proposed mechanics (contracts, treaties, offices). 05: the Sultanate's side of the frontier. 06: what
the player can join (hire, bounty, report a crime, petition). The master: the knowledge sweep.
