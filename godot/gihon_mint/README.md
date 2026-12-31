# The Gihon Forbidden City, Imperial Mint & Heir's Palace (`godot/gihon_mint/`)

Standalone walkable Godot 4.7.2 architectural landmark and living settlement simulation built to the **Fulcrum Sanctum / Black Monastery / Thalaba Dalab** standard (`res://gihon_forbidden_mint.tscn`).

- **Plan Blueprint:** `docs/xanadu-landmark-plans/plan_gihon_forbidden_mint_heir.md`
- **Role-Flag Contract:** `docs/xanadu-landmark-plans/spec_core_quest_role_flags.md` & `core/quest/roles/gihon-forbidden-mint.json`
- **Blind AAA Critic Verdict (Pass 4):** **`PASS`** (`0` P0 blockers; Architect `8.6 / 10`, Video Game Designer `8.9 / 10`, World / Atmosphere Explorer `8.7 / 10`)

---

## Spatial Architecture (8 Zones · 32 Rooms · 41 Links)

| Zone | Module | Highlights |
|---|---|---|
| **I. `outer_gate_court`** | `gm_z_outer_gate_court.gd` | Crimson Pishtaq Outer Gate (pointed Timurid iwan arch & twin turquoise minarets), oak drawbridge, battered slate curtain walls, Askari Muster Parade Court, grounded Strongwall bullion ox-wagon, 10.5 m wide `-3.4 m` slate moat, layered Gihon roofs, Lake Qiblai (N) & sculpted multi-ridge Strongwall alpine massif (S) |
| **II. `assay_court`** | `gm_z_assay_court.gd` | Public Coin-Exchange Cloister (cedar coffered ceiling, brass teller grille, diegetic 4-pip Qud medallion), Sultan's Fifth (20%) Assessors' Hall (animated bullion-and-opal scale, twin Badgir windcatchers, sunlit kashi oculus), Mint Magistrate's Penal Tribunal (elevated Magistrate bench, carved witness dock, cross-room viewing arch into Mint) |
| **III. `royal_mint`** | `gm_z_royal_mint.gd` | All 5 animated minting stations in assembly order (Rolling Mill → Blank Cutter w/ hidden Goldclaw tooth → Annealing Furnace & Bellows → Citric Blanching Vats w/ twin-post dipping gantry → Sovereign Qud Screw-Press over armored vault chute) + 8% Oil-Licence Dynamo Bay (soot firebrick boiler wall, circular brass dial gauges, continuous overhead iron line-shaft bolted across wall bearings) |
| **IV. `bullion_treasury`** | `gm_z_bullion_treasury.gd` | Dry subterranean slate vault (`y = -4.2 m`, `+47.8 m` above Lake Qiblai), barred Strongwall gold ingot cages, floor-to-ceiling Coin-Chute Hopper, Countermark Stamping Anvil (grants `event.gihon_mint_seal_verified` in-world), Vault Alarm Bell, and Lightwall Fire-Opal & Triple-Key Imperial Pyx Strongroom (alpha-transparent vitrines) |
| **V. `heirs_throne_hall`** | `gm_z_heirs_throne_hall.gd` | Elevated `+2.4 m` Calacatta marble terrace, animated pierced-cedar Inner Screen Loggia (`heir_inner_screen`), 11.2 m Domed Throne Audience Hall (hollow octagonal transitional dome drum, recessed 45° corner squinches, soaring Turquoise Bannai Dome, clerestory moonglass lancets, crimson/saffron/turquoise silk banners & Divan benches) |
| **VI. `privy_map_gallery`** | `gm_z_privy_map_gallery.gd` | Heir's Dual-Desk Study (Poetry & White Lily tea vs. Qud Debasement & Musketeer payrolls), 3D sculpted Topographic Relief Map of Lake Qiblai & Strongwall, Palace Grand Stair (`+2.4 -> +7.6 m`), Upper Map Gallery, 3-arch Sovereign Sky-Bridge spanning Parade Court, and Heir's Mint Overlook peering down onto the live Screw-Press |
| **VII. `heirs_garden_pavilion`** | `gm_z_heirs_garden_pavilion.gd` | Sunlit 4-quadrant Chahar-Bagh Water-Court, octagonal alabaster lotus fountain with alpha-transparent water veils & tapering fluted plume, radiating turquoise rills, brass Badgir sluice wheel, 4 sculpted curved-frond date palms, and White Lily & Violet Storm Envoys' Tea Pavilion |
| **VIII. `rampart_tears_bastion`** | `gm_z_rampart_tears_bastion.gd` | Hushed Golden Tears Counter-Espionage Cipher Room (carved obsidian evidence table w/ missing-tooth Goldclaw gorget & concentric cipher wheel, backlit mashrabiya shutters), Upper Courier Dovecote, Musketeer Barracks, Commandant's War-Room, and continuous `+7.6 m` Rampart Walk under Krator's planetary sky-ring |

---

## Living Simulation, Conserved Economy & Opt-In Role Flags

- **76 Named Citizens (`gm_sim_layer.gd`, `gm_sim_bodies.gd`, `gm_folk.gd`):** 100% unique `KSimNames` across 14 cultural roles (Sultan's Heir, Heir's Chamberlain, Imperial Courtiers, Palace Servants, White Lily & Violet Storm Monastic Envoys, Master Assayer, Fifth Assessors & Magistrate, 12 Mint Smiths, 2 Oil Dynamo Engineers, Askari Garrison Captain, 13 Askari, 10 Hired Northern Musketeers, 8 Golden Tears Clerks/Handlers, 6 Bullion Wagoners, 4 Coin-Exchange Petitioners).
- **Zero-Catchup Schedule (`KMover` + `KTownWalk` at `KGamePace`):** 7-day Xanadui liturgical/civic cycle (Manḍē bullion intake, Ṭyūsḍē 5-stage Mint shift + Heir watching from Overlook, Vensḍē Throne Audience, Tarsḍē Trial of the Pyx & Tribunal, Firaiḍē Convoy Dispatch & Rampart Inspection, Sa'arḍē Chahar-Bagh Tea & Night Cipher Shift, Sanḍē Dual-Desk Study) — verified **`0` catchups across 7.5 simulated days** and **`0` route failures**.
- **Conserved `KMoney` Mint Accounting:** Every minted batch converts Strongwall bullion (`250 quds/kg`) cleanly inside `KMoney` (`20%` Sultan's Fifth → `gihon_heirs_privy_purse`, `80%` net struck *quds* → `gihon_imperial_treasury`) with `0` ledger residual errors.
- **Opt-In Role Flags (`KQuestFlags`):** Loads `core/quest/roles/gihon-forbidden-mint.json` and calls `apply_cli_args(OS.get_cmdline_user_args())`.
  - Default (`flags = {}`): every gatekeeper defaults to ordinary stranger/commoner dialogue.
  - `gihon.heir_private_audience`: unlocked by `quest.gihon_heir_summons`, `event.gihon_mint_seal_verified` (granted in-world by stamping a test planchet at the Bullion Vault Countermark Anvil!), or `role.imperial_envoy`.
  - `gihon.mint_bullion_audit`: unlocked by `quest.gihon_mint_auditor` or `role.imperial_assayer`.
  - `gihon.askari_garrison_dispatch`: unlocked by `quest.strongbow_messenger` or `role.garrison_courier`.
  - `forbids: ["event.gihon_mint_fugitive"]`: revokes all 3 privileged gates immediately when active.
- **Cross-Zone Interactive Linkages:**
  1. **Smeltery Bellows → Screw-Press → Bullion Vault Chute:** Stoking the Annealing Furnace heats planchets for the Screw-Press, striking conserved 4 g gold *quds* that drop down the armored chute into the subterranean Bullion Vault hopper (`stocks.vault_chute_drops` + `KMoney`).
  2. **Assay Scale + Test Planchet Strike → Countermark Seal:** Balancing the Fifth Scale, striking a test planchet, and stamping it at the Bullion Vault Countermark Anvil grants `event.gihon_mint_seal_verified` in-world, immediately unlocking the Heir's Inner Screen & private audience!
  3. **Vault Alarm Bell → Askari Garrison Muster:** Ringing the bronze alarm bell inside the Bullion Vault immediately dispatches 18 live Askari and Northern Musketeers across zones toward the Vault Stairwell and West Parade flank.
  4. **Blank Cutter Waste Tray → Golden Tears Evidence Table:** Recovering the snapped hammered-bronze tooth from the Mint Blank Cutter waste tray and matching it to the captured missing-tooth Goldclaw gorget inside Golden Tears HQ exposes the Mint insider!

---

## Automated Verification & Render Commands

```bash
# 1. Architectural plan & budget audit (24/24 PASS)
python3 godot/gihon_mint/tools/audit_plan.py

# 2. Room-graph & portal alignment audit (0 faults)
/tmp/godot --headless --path godot --script res://tests/gihon_mint_plan_test.gd

# 3. 76-citizen sim, MPFB2 crowd, 7.5-day KMover, KMoney & KQuestFlags tests (19/19 PASS)
/tmp/godot --headless --path godot --script res://tests/gihon_mint_sim_test.gd

# 4. Walkable flood, LookAudit (holes/backs/insides=0) & cross-zone gadgets (10/10 PASS)
/tmp/godot --headless --path godot --script res://tests/gihon_mint_walk_test.gd -- --no-gi

# 5. Coplanar triangle check across all 8 zones (0 pairs)
/tmp/godot --headless --path godot --script res://gihon_mint/tools/dump_tris.gd -- --out=/tmp/gm_tris --no-gi
python3 godot/sanctum/tools/coplanar.py /tmp/gm_tris --min=0.50

# Launch interactively with optional role flags:
godot --path godot res://gihon_forbidden_mint.tscn -- --flag=quest.gihon_heir_summons
```

---

## Environment Disclosures & Ideal Meshy Hero-Prop Slots

- **Headless Cloud Rendering (`llvmpipe`, `--no-gi`):** Verification renders were captured in software Vulkan with `--no-gi`. All 8 zones respect the VoxelGI lamp-pair budget (`max pair = 22 <= 27`) for full hardware GI.
- **MakeHuman MPFB2 Crowd vs. Sculpted Fallback:** `KratorSimCrowd` (`external_sim_driven = true`) is wired and verified (`76/76` post-override outfits & animation clips in `gihon_mint_sim_test.gd`). When gitignored `godot/data/characters/pieces/` is absent, `gm_folk.gd` renders sculpted Xanadui procedural figures (with hinged seated skirts/robes); restoring `pieces/` activates full MPFB2 meshes with zero code changes.
- **Git LFS `.glb` Pointers & `MESHY_API_KEY`:** Because `MESHY_API_KEY` is unset in this cloud VM and existing minting `.glb` paths are 132-byte LFS pointers, all hero machinery and cultural setpieces are sculpted in `gm_parts.gd`. Ideal future Meshy high-poly hero-prop replacement slots:
  1. **Sovereign Qud Screw-Press (`mint_qud_screw_press`)** — ornate cast-bronze relief beam, threaded screw & twin counterweight spheres.
  2. **Sultan's Fifth Bullion & Opal Assay Balance (`fifth_bullion_scale`)** — filigreed brass balance arm, hanging lotus weigh-pans & stamped reference weights.
  3. **8% Oil-Licence Dynamo Rig (`oil_dynamo_rig`)** — riveted cast-iron crank housing, copper commutator coils & spoked flywheel.
  4. **Armored Strongwall Bullion Ox-Wagon (`bullion_wagon`)** — carved timber chassis, iron-strapped treasure strongbox & iron-tyred spoked wheels.
  5. **Heir's Sovereign Throne Diwan (`heir_throne_diwan`)** — inlaid pearl-and-turquoise timber throne & silk-tasseled baldachin.
  6. **Sculpted Tripod Persian Incense Braziers (`persian_brazier`)** — pierced brass lion-paw tripods with glowing ember beds.
  7. **Captured Missing-Tooth Goldclaw Gorget & Cipher Wheel (`tears_evidence_table`)** — close-up forensic centerpiece inside Golden Tears HQ.
