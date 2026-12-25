# A character's states besides its hit points

A survey of what a character can be, now and proposed, written 2026-12-02 for the owner's question "what
skill-related and other character states can a character have besides HP". It sorts the states by how fast they
change (seconds, hours, days, a life), says which exist, and proposes an order to build the rest. Nothing here is
built yet unless the "Now" column says so.

## What exists

| State | Where | What it does |
|---|---|---|
| Limb hp, crippled, severed, prosthetic | `KCombatStats.limbs` (7 limbs) | a crippled leg slows, a severed one is gone; a prosthetic has its own hp |
| Armour per limb (cut, blunt, pierce) | `KCombatStats.limbs[z].armor_*` | soaks each kind of harm; acid eats it; Repair (`KCombatUses`) brings it back |
| Bleeding, blood pool | `limbs[z].bleed_rate`, `blood_pool` | wounds bleed, blood runs out; Tend slows it |
| Poise | `poise`, `max_poise` | balance: blocks and hits spend it, empty means staggered |
| Focus | `focus`, `max_focus` | spent by `spend_focus`; little spends it yet |
| Shield | `shield`, `shield_max` | an artifact's: soaks first, comes back after a quiet spell |
| Status effects | `KCombatStatus` | burning, freezing, poison, radiation (sick/mutate/lethal lines), taint, EMP, stasis, aging, the weather's heat and cold, and now the boons: regenerating, adrenal, overclocked, targeting |
| Combat skills and XP | `melee_attack`, `melee_defense`, `martial_arts`, `dodge`, `toughness`, `strength`, `dexterity`, `ranged`, `perception`, `skill_xp` | a skill opens strikes (`skill_min`), XP from fights |
| Crafts (new) | `medicine`, `mechanics` | how well Tend, Splint and Repair work |
| Burden | `KInventory.burden()`, `speed()` | what is carried slows its walk |
| Needs, happiness, efficiency, loyalty | `core/simulation/77-sim-6-needs.js`; `KCombatNeeds` | citizens: every meter; party members (2026-12-03): hunger, thirst, weariness, cold, and happiness by the same formula |
| Stance | `KCombatBrain.Stance` | aggressive, balanced, guard |
| Stamina (built 2026-12-02) | `KCombatStats.stamina`, `tick_stamina`, `fatigue_mult` | swings, blocks, parries, dodges and closing in spend it; it comes back after a breath, slower under a load; winded under 30% (down to 65% speed and harm), spent at none (no dodge) |
| Athletics (built 2026-12-02) | `KCombatStats.athletics`, `kparty_member.athletics`, `KInventory.athletic_carry`, `athletic_pace` | 50 is plain: at 100 it carries a quarter more and goes 15% faster (on the road and in a fight), at none a quarter less and 15% slower |
| Stealth (built 2026-12-02) | `KCombatStats.stealth`, `sneaking`, `hidden_k`; `KCombatAI.notices`, `notice_m`; `KCombatDirector.unaware`; the Sneak use | a foe without orders notices one walking openly within 14 m (it is heard); one sneaking within 14 m shrunk by its stealth ((1 - stealth)^1.5), by the dark (to 0.35) and from behind (0.45), grown by the foe's perception; always within 0.5 m. Noticed once, known for the fight. Sneak (anyone, on the bar) moves at 60%, no running. A blow on a foe that has not noticed the striker cannot be met and lands 1.6 times as hard ("strikes unseen"), and gives the striker away. A mine laid by a stealthy hand is hidden the better (tell.subtle 0.55 to 0.95: past 0.9 only an elite eye finds it). A buried Stalker feels a sneak's tread as if from further off, so a stealthy one can pass its ground a step or two to the side |
| Wounds (built 2026-12-02) | `KCombatStats.wounds`, `scars`; `KCombatWounds`; `kparty_combat.pass_hours` | a hit of 6 or more leaves a record `{limb, kind, size, treated, infected, healed}` (cut, puncture, laceration, burn, bruise; a crippling blow a fracture); a second of a kind deepens the open one; open wounds hold a floor under the pain. Over hours open untreated ones fester: a fever past 30% infection, the blood poisoned past 70% (a day and more of it kills). Tend dresses the worst (a medkit cleans), Splint sets a fracture (unset, the limb stays crippled); dressed ones heal in days, the big ones into scars. The status window lists each wound, the limb rows say fractured or splinted, the details keep the scars |
| Pain and consciousness (built 2026-12-02) | `KCombatStats.pain`, `knocked_out`, `can_wake`, `dying`; `kparty_combat._step_ko`, `_wake`, `consciousness` | wounds add pain (the head most, metal none); a head blow or a broken guard dazes; past 100 pain or under 45% blood it is knocked out; under 25% blood it is dying (a count to bleeding out); it comes to after 6 s once pain is under 55 and blood over 45%. Revive (bandages or a medkit) stabilises the dying and can bring one round |

## Proposed, by how fast they change

### Seconds: in a fight

1. **Stamina (wind).** Not poise. Poise is balance; stamina is breath. Sprinting, swinging a heavy weapon, blocking,
   climbing and hauling spend it. It comes back at rest, and slower when the character is hungry, carrying a lot, or
   breathing smoke or thin air. With none left, strikes are slower and weaker and the character cannot sprint. This
   gives encumbrance and heavy weapons a cost in a fight, not only on the road.
2. **Consciousness: awake, dazed, unconscious, dying.** Today "down" is one flag. Proposed:
   - a head blow or a big poise break **dazes**: the screen wobbles and the aim drifts;
   - pain past a line or blood under a line makes them **pass out**;
   - with blood under a lower line they are **dying**, a bleed-out timer runs, and an ally with medicine can **stabilise**
     them (a Revive use on the bar).
   This makes Tend and medicine matter in the middle of a fight, not only after it.
3. **Pain (shock).** Each wound adds pain and it falls slowly. Pain costs focus and accuracy, and past a line
   the character can pass out. Painkillers and adrenal shots hide it for a while, and it comes back after.
4. **Morale (nerve).** It falls on wounds, allies going down, being outnumbered, a Stalker rising out of the sand, or a
   taboo place. It rises from the leader being near, winning exchanges, and a rally. Low morale means more guarding,
   hesitation, then fleeing; NPC bands rout as a whole. It reads the leadership skill and the character's traits.
   **Built 2026-12-03** (`krator/combat/kcombat_morale.gd`, `tests/morale_test.gd`): morale 0..100 settles at 55 plus its
   own leadership, lifted by the side's leader within 12 m (its leadership ×0.3) and lowered 9 a foe it is outnumbered by
   near at hand. Harm taken, a comrade falling near (22 for the leader, 10 else), a Stalker rising (15) and an unseen
   blow (10) cost nerve; a landed blow and a foe falling give it. Shaken under 40 and breaking under 20 (status levels:
   longer pauses between blows, blows astray, a looser guard); routed at 5: it runs from the nearest foe striking at
   nothing until none is within 20 m, then stands at 25. Rally (leadership, 30 s) lifts every comrade within 12 m and
   stands a runner again. A raid is a band: half of it down, or its average under 25, and it breaks as one; its runners
   leave the field at 19 m (or, running 12 s, once none is within 7 m: the yard has walls). Machines and Stalkers are fearless. One with
   nowhere to run (`KCombatStats.cornered`: the Thunderdome's pit) never routs: it fights on, breaking. Not yet: taboo places, traits.
5. **Heat (cybernetic).** Every cyber use (Overclock, Targeting, a cyber arm's strike) adds heat. Past a line there is
   a misfire or a self-EMP. This gives cyber builds a budget the way stamina does for flesh.

### Hours: on the road

6. **Needs from the sim, on the party.** Bridge the settlement sim's meters (hunger, thirst, rest, warmth) to party
   members so the same rules apply to them as to citizens. Hungry or tired lowers stamina regeneration and focus;
   starving caps happiness as it does in the sim. Food, drink and a camp fill them.
   **Built 2026-12-03** (`kcombat_needs.gd`, `tests/needs_test.gd`): four meters on `KCombatStats.needs` (hunger, thirst,
   weariness, cold), Voth's rates, fills and weights, Blakhed's cold scaled by the air (`kparty_combat.ambient_c`) and
   the slots the clothes cover (plate and mail half, wool and furs more), the isle demo's vital lines; happiness is the
   sim's formula to the number. `pass_hours` is time on the road (half labour); `camp` is asleep by a fire and water
   (the skins filled). Past 60 a pill (hungry, thirsty, weary, cold), past 90 the worse one slows; any meter over 50
   brings wind and focus back slower (down to half); a mood under 60 lowers where morale settles (to -18); a full meter
   harms (starving the stomach, parched the chest, the cold the limbs). Eat and Drink on the bar from what one carries
   (a ration, any food item, a draught from the waterskin, any drink). Not yet: the meters ticking in real time on the
   map (the host's clock), the sim's other needs (company, contemplation, material), traits dealt to party members,
   feeding a comrade.
7. **Wounds as records.** Each serious hit leaves a wound `{limb, kind: cut|puncture|fracture|burn, size, treated,
   infected}`, not only lower hp. Tend treats one wound, Splint treats a fracture. An untreated wound can turn
   **infected** (fever, then poisoning) over hours. Treated wounds heal over days into **scars**. The status window
   lists them.
8. **Intoxication and tolerance.** Gene shots, stimulants, drink and medicines each add a dose. Repeated use builds
   **tolerance** (less effect) and **withdrawal** (a malus when it wears off). An overdose is a status of its own.
9. **Mood and stress.** Short-term mood from the sim's happiness. Stress builds from near-death and from seeing comrades
   fall, and is worked off by rest, drink and company. Past a line it turns into a lasting trait (next tier).

### Days and a life

10. **Skills that grow and fade.**
    - **Proficiency per weapon kind** (spear, sword, rifle), not only one melee skill.
    - **Mastery per technique**: each strike in `KCombatLinks` is learned, practised, then mastered. A mastered strike
      costs less focus and opens its combos.
    - Unused skills go **rusty** slowly.
    - A higher-skilled party member can **teach** another in camp.
11. **More crafts and field skills.** Survival or foraging, tracking, climbing (the Valley's climbs; athletics and
    stealth are built), swimming, riding (the mounts), leadership (feeds morale), barter (the sim's trade), lore and tongues (the
    Tongues of Krator: reading the signs), and engineering for building beyond Repair. Each opens bar icons the way
    medicine opens Tend, and each gains XP by being used.
12. **Traits and quirks**, gained or lost through play: brave, squeamish, night-eyed, iron stomach, scarred veteran,
    claustrophobic in the Pile. Small multipliers on the states above. The sim already has traits that weight needs;
    use the same records.
13. **Body changes.**
    - **Mutations**: radiation and taint already cross lines; at the mutate line, roll a mutation from a table (gills,
      extra arms, which `core/charactermodels` mods can already draw).
    - **Cyber and gene mods as installed records**, with a rejection or humanity cost.
    - **Permanent injuries**: severed limbs exist; add a lost eye, a bad knee, chronic pain.
    - **Age**: the aging effect exists; long life and slow regeneration follow from it.
14. **Standing with others.**
    - **Reputation per faction or polity** (the sim's polities).
    - **Wanted and bounty** (the sim's crime and outlaws modules).
    - **Bonds within the party**: Twin and Comrade are shown today; give them an affinity score that grows with shared
      fights and falls with neglect, and feeds morale.

## Suggested order

1. ~~Stamina and consciousness~~: built 2026-12-02 (`tests/states_test.gd`).
2. ~~Wounds as records, with infection and scars~~: built 2026-12-02 (`tests/wounds_test.gd`).
3. ~~Morale, with leadership as its skill~~: built 2026-12-03 (`tests/morale_test.gd`).
4. ~~The sim's needs on the party~~: built 2026-12-03 (`tests/needs_test.gd`).
5. Proficiency and technique mastery. This is where the bar's "higher skill opens new icons" grows.
6. Cyber heat and dose tolerance, so the boons cost something.

Each one gets a row in the status window (CONDITION or KIT & SKILLS) and, where it is something you can act on, an
icon on the bar.
