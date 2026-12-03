# Xanadu sphere 09: the content asks

Not a sub-session: the master's running list of what it asks the **domain sessions** for (architecture doc, section 2:
props/outfits/furniture, animations, audio, map edits, textures; the Sim master for rules). Each ask names what it is
for, the measurement or event it must match (section 5's table, rule 10.5's registry), and which sub-session wires it
in. Strike an ask through when it lands; the content checks (rule 10.5) close X8.

## Audio (the audio design session, 2e)

- **Port the directors to Godot:** `KCUE`, `KSOUNDSCAPE`, `KMUSIC` (`core/audio/2x-*.js`; plan step A7 "the
  director's GDScript twin"). Today only `kcombat_audio.gd` and Longsong's synthesised bells play in Godot. For all
  sub-sessions.
- **Soundscapes:** Erehwon's lake and bazaar, the citadel, Qiblai's kora and halls, the lake towns' quays, the Marches'
  forts, the provinces' fields, Opal, Godshearth, the Catch's rim; by time of day and weather (08). The catalogue has no
  crowd category: crowds, markets, chant and temple are the gap. For 02, 03.
- **Music:** Xanadu presets in `core/audio/data/music.json` (none exist), combat and exploration states. For 06, 07.
- **Cues on events:** every action in `activities.json` Xanadu's people do, every combat contact event, item use
  (tools, crafting, eating, carts, barges, doors), raids' bells and gates (05), the Stalker rising (08). For 03, 05, 06.

## Animations

- Activities coverage for Xanadu is thin (`activities.json`: xanadu ~8, historians ~10, lizardmen 6, caravaneers 4):
  every job 03 gives a citizen needs a clip (porters, boatmen, glaziers, miners, the mint, the kora's walkers, the
  cham), measured against the props' sockets. For 03.
- Lizardmen: gait, tail strikes, caste combat styles (on the tail and digitigrade mods). For 05.
- Pilgrims (walking with packs, prostrations at shrines), the History Monks' recording. For 03, 04.
- Fauna clips the kits lack, and the Stalker's buried pose (`kits/mechs/KNOWN_ISSUES.md`). For 08.

## Props, outfits and furniture

- Furniture for every interior 03 uses (`krator-master-furniture-xanadu.js` has ~155 defs; Godot takes only
  `catalog-props.glb`): homes, workshops, guild halls, temples, inns, the citadel's rooms. For 02.
- **Weapon and tool racks** for Xanadu (barely present). For 02, 06.
- Mercenary compounds (no Xanadu building exists; garments do: `hired_musketeer`). For 02, 04.
- Shrines and waystations on the pilgrim circuit (Godot has stand-in chortens only: `ov_shrine.gd`). For 01, 04.
- Lizardman war-camp props and arms; Lizardman scale textures and body UVs (`NONHUMAN.md`: 8-10 sessions). For 05.
- Finds: relics, salvage, records. For 07.
- The six orders' houses (blueprints exist: `settlements/<order>/BLUEPRINT.md`), as scenes or packs. For 02, 04.

## Map edits (the map-edit session)

- The pin mismatches of D8 (Erehwon, West Watch Fort, Grēṭ-Āil, White Gills): the model's pins win after the
  master's sanity check (owner, 2026-12-03); the session fixes the docs that carry stale copies.
- **Mount Abora is Grēṭ-Āil's long isle** (D11a′, owner "Do A", 2026-12-03): the isle 15-19 km north of Erehwon raised
  into an island cone about 3,000 m over the lake, framed behind the Pleasure Dome isle from the Lake Gate; the Azure
  Dream's cove kept on its south flank, Grēṭ-Āil's town on its seat. For 01 and 02 (Erehwon's vista).
- Anything 01's bake needs from the model (a pass, a shore, a fall), as a proposal with coordinates and a reason.

## Textures (`core/materials/PROMPTS-NEEDED.md`)

- Owed for Xanadu (STACK-PLAN §10): `ground.paddy.wet`, `tile.dome.bannai`, `stone.ghat.wet` (§59),
  `wall.rubble.limewash` (§54), the citadel's (§41), `patterns/xanadu/jali`. Underground surfaces for 07. Add each new
  gap there with its prompt.

## The Sim master

- Folding in `claude/zealous-wiles-500c7d`'s morale, stamina, stealth, wounds and party needs once merged (06); contracts, treaties, offices (04); ecology rules and weather effects (08);
  relic values and law (07); the Lizardman warrior stats on the shared harm model (05).
- **The census, from the owner's answers of 2026-12-03:** lizardmen about 100,000 with the new western settlements
  (`LIZARDMEN-CENSUS.md`, `lz-tune.js`; D3); Strongbow 7,000 in all, a city under the Sultan (D4); `CONTINENTAL-SCOPE.md`
  brought to 350,000 for the Sultanate (D2) and to "the Sultanate of Xanadu" (D9).
