# Shell Kit (`kits/shell`)

Brutalist *"Scrap Uruk-Hai"* military-foundry architecture and the monumental **Ancient Tiered-Clamshell Arcology** for **Shell Province** (`Shell` `902,659`, `Port Goto` `920,703`, `Xelroda` `924,690`, and `Brimstone Vent Works` `888,694`; `PROPOSAL-IZIZ-EXCLAVES.md` §3.2, `iziz_subjects.py` Region 5).

## Palette & Architectural Rules

- **Battered Brutalist Ferrocrete & Slag-Basalt**: `10–18°` battered board-formed ferrocrete (`#58544e` / sulfur-streaked `#666052`), dark vitrified fireclay brick (`#422b24`), and cyclopean slag-basalt plinths (`#2e2d2b`).
- **Parkerized Uruk Slab-Iron**: Soot-blackened angular slab-iron (`#36383b` / `#26282b`) with square-headed rivets, spiked triangular gussets, forged antique bronze (`#a38148`), oxblood-vermilion (`#a6361e`) & burnt redlead (`#c45e2c`) hazard chevrons, stark lime-white cohort numerals, and **Anvil-Sun** bosses.
- **Universal Anti-Flyer Roof Defenses**: Every Shell roof carries angled *chevaux-de-frise* spikes, serrated anti-landing shear-blades, or swivel harpoon/ballista pintles against Beast Rider flyers.
- **Tiered-Clamshell Arcology & Salvage Integration**:
  - `shl_clamshell_arcology`: 6 cantilevered fluted ceramic-white bivalve clamshell tiers (`~112 m` wide, `~92 m` tall) — lower 3 tiers fortified by Shell's military governorate with ferrocrete cheeks, slab-iron casemates, chain-hoist gantries, sulfur/coal flues, glowing furnace mouths, and ballista platforms; upper 3 tiers cracked, rust-streaked, and moss-grown.
  - Fixed enclave companions: `shl_clamshell_tier`, `shl_blast_furnace`, `shl_peon_lockup`, `shl_flyer_battery`.
  - Modular dwellings (`SHLMOD`: `shl_mod_poor`, `shl_mod_middle`, `shl_mod_rich`): scavenged curved clamshell rib-shields on ~35% of `poor`/`middle` houses, and full fluted clamshell valve vaults alongside brutalist keeps on `rich` houses.

## Build & Tests

```powershell
$env:KRATOR_ALLOW_PLAIN_BUILD="1"; python build.py
node tests/test-modular.js
node tests/test-modular-interiors.js
```

Seed block: `8701–8899` (non-colliding across `settlements/iziz` and all Iziz-sphere vassal kits).
