# Canonical Spec: Opt-In Role-Flag & Conditional Dialogue/Activity Registry (`core/quest/`)

> **Status:** Architecture specification for all future Krator landmarks & open-world integration (per owner directive, 2026-12-30).  
> **Module:** Extends existing `[G data]` module [`core/quest/`](../../core/quest/README.md) (`KQUEST`) and its Godot runtime [`godot/krator/quest/`](../../godot/krator/quest/kquest_hooks.gd) (`KQuestHooks`, `KQuestRun`).

---

## 1. Core Design Law: Generic Stranger by Default, Opt-In by Registry

In past standalone landmark slices (such as the **Sibling of Fulcrum** in Fulcrum Sanctum or the **Messenger of Strongbow**), role-specific NPC dialogue, titles, private room access, and special activities fired unconditionally for any player entering the scene.

For **all future Krator builds** (and when existing landmarks are mounted into the open world):

1. **Default = Generic Stranger (`flags = {}`):** A player entering any landmark with no matching flag sees **only generic, natural in-world dialogue** (ordinary greetings, public trade, local rumors, public rumors/ambient remarks) and **only public activities** open to any traveler.
2. **Role Dialogue & Activities Require an Explicit Opt-In Flag:** Any line, greeting, quest offer, special mechanic, private audience, or faction activity written for a specific player role (e.g., `origin.fulcrum_sibling`, `quest.strongbow_messenger`, `origin.xanadu_noble`, `quest.gihon_mint_auditor`, `event.orchard_laureate`, `event.devisers_proven_ally`) **MUST** check a registered opt-in flag before appearing.
3. **One Central Registry in `core/quest/`:** No landmark script may invent private ad-hoc role booleans. Every role flag, its provenance (**PC origin**, **quest stage**, **in-world game event**, or **faction standing**), every site that consumes it, and its generic fallback lives in **`core/quest/`** as `[G data]` JSON validated by `node core/quest/test-quest.js` and loaded in Godot by `KQuestFlags`.
4. **Standalone Showcase & QA Testing:** Standalone scene launches default to **generic stranger mode** (`flags = {}`). Developers/testers opt into a role on launch via `--role-flag=<flag_id>` (repeatable) or by completing the actual in-world trigger event/quest. Every landmark's `*_sim_test.gd` / `*_walk_test.gd` MUST include a **paired negative/positive test**:
   - **Negative (default):** With `flags = {}`, role-gated dialogue returns generic stranger lines and role-gated activities/offers are absent or politely refused.
   - **Positive (flag granted):** Conferring the flag via PC origin, `KQuestRun`, or game event cleanly activates the role dialogue and activity.

---

## 2. File Layout (`core/quest/` & `godot/krator/quest/`)

| File | Engine / Layer | Responsibility |
|---|---|---|
| `core/quest/role_flags.json` | `[G data]` | Global master registry of all PC origin, cross-site quest, standing, and world-event flags (`id`, `kind`, `title`, `source`, `sites`, `mutually_exclusive_with`, `refs`). |
| `core/quest/roles/<site>.json` | `[G data]` | Per-site manifest declaring every role-gated dialogue set, activity, access pass, or special item offer at `<site>`, its required flag expression (`requires_all` / `requires_any` / `forbids`), and its mandatory `fallback` generic behavior. |
| `core/quest/roles.js` | `[G data]` (`KQUEST_ROLES`) | Pure-JS schema validator & cross-reference checker: validates `role_flags.json` + `roles/<site>.json`, verifies every referenced `flag_id` exists in `role_flags.json`, every `quest_id` exists in `hooks/<site>.json`, every `ref` exists on disk, and every gate specifies a non-empty generic `fallback`. Run inside `node core/quest/test-quest.js` (part of `tools/test_all.py`). |
| `godot/krator/quest/kquest_flags.gd` | Godot (`class_name KQuestFlags`) | Live player flag state (`to_dict()` / `from_dict()` save-ready), loads `core/quest/role_flags.json` & `roles/<site>.json` (same repo-relative path convention as `KQuestHooks`), syncs automatically with `KQuestRun` signals, exposes `has_flag()`, `can_trigger()`, `grant_origin()`, `grant_event()`, `apply_cli_args()`, and `resolve_dialogue()`. |
| `godot/krator/npc_talk.gd` | Godot (`KratorNpcTalk`) | Consults `sim_layer.quest_flags` (if present) when building dialogue lines & `_host_btns` talk actions — suppressing role-gated branches and falling back to generic dialogue whenever `can_trigger()` is `false`. |

---

## 3. `[G data]` Record Schemas

### 3.1 Global Flag Definition (`core/quest/role_flags.json`)

```json
[
  {
    "id": "origin.fulcrum_sibling",
    "kind": "origin",
    "title": "Sibling of Fulcrum",
    "summary": "PC backstory origin: raised beside the arcology's Steward-line; Sanctum attendants recognize the family tie.",
    "source": {"origin": "fulcrum_sibling"},
    "sites": ["fulcrum-sanctum"],
    "default": false,
    "mutually_exclusive_with": ["origin.xanadu_noble", "origin.lake_boatman", "origin.glazier_apprentice"],
    "refs": ["godot/sanctum/README.md"]
  },
  {
    "id": "quest.strongbow_messenger",
    "kind": "quest",
    "title": "Strongbow's Sworn Messenger",
    "summary": "Conferred when accepting the sealed dispatch from Strongbow's garrison or banner-office.",
    "source": {"quest_id": "q-strongbow-dispatch", "status": ["active", "done"], "min_step": 0},
    "sites": ["strongbow", "erewhon", "sekrid-crimson-monastery"],
    "default": false,
    "refs": ["godot/xanadu/xa_strongbow_mount.gd"]
  },
  {
    "id": "event.orchard_laureate",
    "kind": "event",
    "title": "Orchard Pomegranate Laureate",
    "summary": "Earned in-world by winning a 3-round -sin/-se poetry duel on the Orchard Ciderhouse dais.",
    "source": {"event": "orchard_won_poetry_duel"},
    "sites": ["orchard-ciderhouse", "maiti-phauntan-bathhouse", "gihon-forbidden-mint"],
    "default": false,
    "refs": ["settlements/xanadu/PLAN.md"]
  }
]
```

**Valid `kind` values:**
- `"origin"` — conferred exclusively by PC character creation / backstory selection (`grant_origin(id)`).
- `"quest"` — conferred dynamically by `KQuestRun` status/step on a registered `core/quest/hooks/<site>.json` hook.
- `"event"` — conferred by an in-world deed, duel victory, trial completion, or secret discovery (`grant_event(id)`).
- `"standing"` — conferred dynamically when a faction/guild standing meets `min_standing` (`standing >= N`).

### 3.2 Per-Site Role-Gated Binding (`core/quest/roles/<site>.json`)

```json
[
  {
    "gate_id": "gihon.heir_private_audience",
    "site": "gihon-forbidden-mint",
    "target_npc_or_prop": "npc:heir_chamberlain",
    "category": "dialogue_and_activity",
    "requires_any": ["origin.xanadu_noble", "quest.gihon_heir_summons", "event.gihon_mint_seal_verified"],
    "forbids": ["event.gihon_mint_fugitive"],
    "when_active": {
      "dialogue_key": "chamberlain_audience_grant",
      "unlocks_activities": ["heir_pavilion_audience", "privy_mint_inspection"],
      "unlocks_doors": ["heir_inner_screen"]
    },
    "fallback": {
      "dialogue_key": "chamberlain_generic_traveler",
      "behavior": "Polite ceremonial dismissal; directs ordinary visitors to the public Mint Assay Court and outer bazaar."
    }
  }
]
```

**Strict Validator Rules (`core/quest/roles.js`):**
1. Every `flag_id` in `requires_all`, `requires_any`, or `forbids` MUST exist in `core/quest/role_flags.json`.
2. Every `flag.default` MUST be `false` (no flag may silently default to `true`).
3. Every `roles/<site>.json` gate MUST declare a non-empty `fallback.dialogue_key` and `fallback.behavior` proving generic stranger dialogue exists.
4. No duplicate `id` across `role_flags.json` or `gate_id` across all `roles/*.json`.
5. Every `source.quest_id` (once the site's `hooks/<site>.json` exists) resolves cleanly; every `refs` entry is a repo-relative path that exists on disk.

---

## 4. Godot Runtime Contract (`KQuestFlags`)

```gdscript
# Usage inside any landmark host (e.g. *_sim_layer.gd / *_touch.gd):
var qflags := KQuestFlags.new()
qflags.load_site("orchard-ciderhouse")
qflags.apply_cli_args(OS.get_cmdline_user_args())   # reads optional --role-flag=<id> ONLY when passed!
qflags.bind_quest_run(quest_run)                    # auto-syncs kind == "quest" flags

# Inside dialogue / interaction builder:
if qflags.can_trigger("orchard.secret_poets_cellar_toast"):
    return words.lines("host_laureate_toast")       # role-gated lines & special drink activity
else:
    return words.lines("host_generic_stranger")     # ALWAYS default generic tavern greeting!
```

- **Zero Coupling to UI or 3D:** `KQuestFlags` is a pure `RefCounted` class (`[G data]`), completely testable in headless `*_sim_test.gd` runs.
- **Save Persistence:** `to_dict()` stores only `origins`, `events`, and explicit `overrides`; `quest` and `standing` flags re-evaluate live from `KQuestRun` and faction books so saves never drift out of sync.
- **Cross-Landmark Continuity:** When standalone landmarks are mounted into `godot/xanadu_open.gd` / `xs_world_sim.gd`, the open world owns a single shared `KQuestFlags` instance passed into every mounted landmark's `sim_layer` — so winning the Orchard poetry duel (`event.orchard_laureate`) or earning the Rare Devisers' trust (`event.devisers_proven_ally`) naturally unlocks recognition in Gihon, Māiti-Phāuntan, and Sekriḍ!

---

## 5. Initial Cross-Site Flag Catalog for the 12 Planned Xanadu Landmarks

| Flag ID | Kind | Conferred By | Sites Recognizing It | Generic Fallback Without Flag |
|---|---|---|---|---|
| `origin.fulcrum_sibling` | `origin` | PC backstory (Fulcrum sibling) | `fulcrum-sanctum` | Generic visitor/pilgrim Sanctum dialogue |
| `quest.strongbow_messenger` | `quest` | Strongbow dispatch hook | `strongbow`, `erewhon`, `sekrid-crimson-monastery` | Ordinary road-traveler garrison greeting |
| `origin.xanadu_noble` | `origin` | PC backstory (Sultanate noble house) | `gihon-forbidden-mint`, `maiti-phauntan-bathhouse`, `gardans-brait-megalith`, `wibhar-silk-guildhall` | Commoner greeting; barred from private aristocratic pavilions unless invited |
| `quest.pher_caravan_champion` | `quest` | Pher fairground wager / patron hook | `pher-fairground`, `landing-dockyards` | Public fairground spectator & standard bazaar prices |
| `quest.landing_harbor_manifest` | `quest` | Customs / shipwright dispatch hook | `landing-dockyards`, `gihon-forbidden-mint` | Ordinary dockside passerby; private customs ledger closed |
| `quest.gihon_heir_summons` | `quest` | Heir's palace warrant / Mint audit hook | `gihon-forbidden-mint`, `maiti-phauntan-bathhouse` | Public Mint Assay Court & bazaar; Heir's inner rooms politely closed |
| `origin.glazier_apprentice` / `quest.lightwall_kiln_envoy` | `origin` / `quest` | Glazier PC origin or Tungang/Xanadu envoy hook | `lightwall-glazier-temple` | Public tea-court visitor; subterranean syncretic council chamber restricted |
| `quest.qoqo_imperial_taster` | `quest` | Sultan's court pastry commission hook | `qoqo-confectionery`, `gihon-forbidden-mint` | Public pastry shop customer; private royal sugar-sculpture kitchen closed |
| `origin.wibhar_weaver` / `quest.wibhar_loom_commission` | `origin` / `quest` | Silk-guild PC origin or master commission | `wibhar-silk-guildhall` | Public clothier showroom (standard equippable silks sold; master-dye vault & guild vote gated) |
| `origin.qori_mason` / `quest.qori_quarry_patron` | `origin` / `quest` | Sculptor origin or monument patronage hook | `qori-quarry-colony` | Public quarry overlook & open market stalls; private atelier critiques & dynamite/wedge blasting gated |
| `quest.orchard_bees_investigator` / `event.orchard_laureate` | `quest` / `event` | *The Bees* quest hook / winning live `-sin`/`-se` duel | `orchard-ciderhouse`, `maiti-phauntan-bathhouse` | Ordinary tavern guest (can watch public poetry duels & buy cider; private poets' cellar & sabotage interrogation gated) |
| `quest.maiti_noble_invitation` | `quest` | Aristocratic bath retreat pass / Heir's summons | `maiti-phauntan-bathhouse` | Public lower sinter-bath & common tea-terrace; upper Noble Quay & Lattice Suite private |
| `quest.sinyuas_reed_pilgrim` / `event.sinyuas_berth_witness` | `quest` / `event` | Local sect pilgrimage hook / riding full 4-berth cycle | `sinyuas-rilz-reed-shrine` | Curious lakeside traveler (may board open outer deck; inner sect liturgy & shrine-helm stewardship gated) |
| `quest.gardans_station_watcher` / `event.gardans_water_arbitrator` | `quest` / `event` | Astronomer-monk hook / setting the rill weir | `gardans-brait-megalith` | Ordinary orchard passerby (watches live Station pass; coded Villa letter & Triplet star-chant commentary gated) |
| `event.devisers_proven_ally` / `quest.sekrid_victory_pilgrim` | `event` / `quest` | Rare Devisers loyalty / Crimson Monastery pilgrimage | `sekrid-crimson-monastery`, `rare-devisers-quarter` | Respectful public pilgrim at outer *kora* court; inner Lizardman trophy debrief & Oath-Stone night vigil gated |
