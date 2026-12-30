# Review of the Black Ninth Monastery

*All 122 renders in `pics/`, all 34 renders in `people/`, and all 7 sheets in `drawings/` were opened and recorded in [first_impressions.md](first_impressions.md) before reading `PLAN.md`. Every accused defect was enlarged and verified in `crops/sheet1_gorge_gate.jpg` through `crops/sheet10_final_verify.jpg`, with pixel-level chroma, darkness, and tiling checks.*

---

## 1. Verdict

The Black Ninth is an extraordinarily inventive piece of literary game architecture whose central spatial conceit—eight stolen colours stacked from dusk to dawn around a hidden wall-stair, built above a captive source of true black—reads with rare wit and conviction without a line of text. Right now, however, severe technical and geometric breakdowns puncture the illusion at its most critical moments: aggressive zone culling erases the entire muqarnas porch and opens starry night sky directly behind the Temple idol, prayer flags slice through the walking bridge, the Crown's climactic prism-and-board sequence misfires, and broken character rigs leave attendants without thighs and trainees with rigid diving-board coat tails. Across the exterior and lower levels, the Visual Bar fails hard on terrain, lighting discipline, and asset variety: the surrounding Dry Hollow is a bald, square-tiled mud plane, every red lantern blazes at midnight brightness in broad daylight, and primitive plastic cylinder horses and single-stamp clones undermine otherwise fine Persian–Tibetan–cholet interiors. As an architect's dossier, the seven drawings are handsome and unusually clear, yet still carry silent off-axis section projections, a truncated tower elevation, and label/palette slips. Cure the culling holes, daylight emissives, character/horse rigs, Crown prism, and worst layout clips first—the bones and half a dozen setpiece rooms are already special enough to justify the work.

---

## 2. Problems, Ranked by Whole-Building Impact

*Grades: **A** breaks the place · **B** weakens a room · **C** detail. Ordered by impact, **layout before light before dressing** within each grade.*

### Grade A — Breaks the Place

#### A1. Zone-culling holes erase the Muqarnas Porch and open starry night sky inside the enclosed Temple
- **Grade:** A
- **Pictures & where:** `people/market.jpg` (top-right, through the Pishtaq arch); `people/toll_party_leaves.jpg` (top-left, through the Pishtaq arch); `people/turning_abbot_near.jpg` (right edge behind the idol's hip); `people/turning_abbot.jpg`, `people/turning_fire.jpg`, `people/turning_near.jpg`, `people/turning_from_the_mats.jpg` (behind the idol's lotus throne and mandorla); `people/turning_from_him.jpg` and `pics/25_hall_looking_back.jpg` (center doorway). *(Verified in `crops/sheet3_cull_skyleaks.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** Looking up the grand stair from the lower court in `people/market.jpg` and `people/toll_party_leaves.jpg`, the entire muqarnas vault, temple façade, and nave vanish completely, exposing bare snow-capped mountains, blue sky, and four floating banners hanging in empty air. From inside the enclosed Temple during the Turning, pitch-black starry sky is clearly visible directly behind the idol's lotus throne (where the kora and Mouth cavern sit), and looking out the open front door (`turning_from_him.jpg`) erases the entire porch and courtyard down to the threshold, leaving one red lantern floating in outer space.
- **Likely cause:** Hard `sn_zone` visibility toggles unloading adjacent zones (`temple`, `kora`/`mouth`, `court`) when the camera sits across a zone boundary, with no always-loaded exterior proxy shell or backing occluder.
- **Cure:** Keep every zone within `1` portal hop loaded whenever a doorway or arch lies within `120 m` of the camera, and add a sealed low-poly exterior/interior occluder shell (`0.5 m` wall thickness overlapping every portal frame) so the skybox can never leak through an interior opening.

#### A2. Diagonal prayer-flag cable slices through the high walking bridge and blocks the path into Floor 2
- **Grade:** A
- **Picture & where:** `pics/40_bridge.jpg` (center, sweeping diagonally across the bridge deck, clipping through the right railing and doorway). *(Verified in `crops/sheet4_kora_mouth_bridge.jpg`.)*
- **Eye:** Architect + Game designer.
- **What is wrong:** A heavy catenary of inscribed brown prayer flags drops straight across the narrow bridge walkway at ~`1.3–1.8 m` chest/head height, clipping straight into the handrail and physically cutting across the pilgrim's route into the tower.
- **Likely cause:** Exterior temple-to-tower cable anchors placed on façade corners without testing catenary sag against the bridge clearance volume.
- **Cure:** Raise both anchors so the lowest flag hem clears the bridge deck by at least `2.8 m` (at least `1.0 m` above the Floor 2 bridge door lintel).

#### A3. "The Eight Who Lean" is a one-sided cliff retaining wall, not a gorge
- **Grade:** A
- **Pictures & where:** `pics/01_road_last_bend.jpg` (right half open slope); `pics/03_gorge_foot.jpg` (right side); `pics/05_gorge_looking_back.jpg` (left open valley); `pics/76c_morning_over_the_courts.jpg` (top-center lone rock wedge); `drawings/02_way_in.jpg` (left).
- **Eye:** Architect + Game designer.
- **What is wrong:** Both the brief ("a stair up a gorge between eight leaning stone giants") and `PLAN.md` ("a cleft in the hill's south flank... the last of the day on the far wall") establish a tight rock cleft; what is built is one isolated rock fin on the west while the east edge of the stair is a low dry-stone parapet facing open space. The approach loses claustrophobia, the giants' lights bleed across a naked flank, and there is no "far wall" to catch dusk light.
- **Likely cause:** Single sculpted cliff massif placed on the west side of the stair with no eastern counter-flank.
- **Cure:** Sculpt an eastern rock flank `6–10 m` high along the lower `60 m` of the stair (keeping `5.5–7.0 m` clear width between rock faces and tapering down to `1.5 m` height at the ninth plinth so the tower skyline still commands `01`).

#### A4. Retractable Floor 6 ladder terminates 2.5 m above the floor with no lowering cue, and a sleeper clips the hatch
- **Grade:** A
- **Pictures & where:** `pics/62_sleepers_the_ladder.jpg` (center ladder ending ~`2.5 m` off the floor; upper-left sleeper hammock pinned into the hatch beam); `pics/59_sleepers.jpg` (upper-left). *(Verified in `crops/sheet5_tower_mid.jpg`.)*
- **Eye:** Game designer + Architect.
- **What is wrong:** The pilgrim's only visible way up to Floor 7 hangs completely unreachable ~`2.5 m` in midair with no visible pull-rope, pulley, cleat, or lever to show it can be lowered (reading as a dead end or broken placement), while a sleeper's hammock and body collide directly with the ceiling hatch timber right beside the ladder.
- **Likely cause:** Ladder built in its retracted state (`PLAN.md`: "a ladder let down from the ceiling") without modeling the lowering hardware, and hammock positions not excluded from the hatch opening.
- **Cure:** Mount a brass-ringed release rope and iron cleat on the adjacent wall at `1.3 m` height visibly rigged over a ceiling pulley to the ladder's bottom rung, and relocate the colliding hammock at least `1.8 m` east of the hatch edge.

#### A5. The Crown climax misfires: opaque Toblerone prism, pre-painted crayon rainbow board missed by the beam, and missing banded planet
- **Grade:** A
- **Pictures & where:** `pics/76_morning.jpg` (top-center prism, right easel); `pics/76b_morning_and_the_banded_planet.jpg` (top-center prism, left easel & misaligned light beam slicing through column, entire sky). *(Verified in `crops/sheet6_tower_top.jpg`.)*
- **Eye:** Game designer + Architect + Background/Technical.
- **What is wrong:** The payoff of the whole 730 m climb breaks three ways at once: (1) the stolen crystal prism reads as an opaque black metal Toblerone box with cartoon rainbow triangles painted inside its end-cap; (2) instead of casting sunrise bands onto a *black* board with a hand's breadth of empty black above crimson (`PLAN.md` §4 & §11), the easel is pre-painted with 8 solid pastel horizontal bars and thick black outlines that glow even out of the beam, while the translucent projected beam slices straight across a foreground column and misses the top bands of the board; (3) `76b_morning_and_the_banded_planet.jpg` shows no banded planet anywhere in the sky.
- **Likely cause:** Opaque frame geometry around the prism; spectrum painted into easel albedo rather than driven by projected light; beam axis misaligned with easel normal; morning fog/azimuth hiding the fixed north-east planet.
- **Cure:** Rebuild the crystal as beveled clear refractive glass (`ior = 1.52`, metal end-caps `≤ 8 mm` thick); set the easel to matte black (`albedo ≤ 0.04`) illuminated solely by an aligned 8-band projected spotlight decal leaving `10 cm` bare black above crimson and clearing all columns by `≥ 0.40 m`; aim `76b` along the north-east azimuth (`45° NE`) and cut fog density above `8°` elevation by `60%` so the banded planet dominates the dawn sky.

#### A6. Horizontal cliff seam splits the Obstacle Course canyon and frozen waterfall in two, while exterior sky light floods the roofed gallery
- **Grade:** A
- **Pictures & where:** `pics/108_course_from_the_gallery.jpg` (right cliff horizontal blue-grey seam & waterfall split; left roofed wooden gallery floor); `people/course_from_the_gallery.jpg` (right cliff & gallery floor); `people/course_watched.jpg` (both canyon walls & waterfall). *(Verified in `crops/sheet8_quarters_course.jpg`.)*
- **Eye:** Background/Technical + Architect.
- **What is wrong:** A razor-sharp horizontal ledge/UV seam slices continuously along the entire east canyon cliff face and cleaves the frozen waterfall cleanly into upper and lower halves; simultaneously, blinding cold blue-white exterior sky light floods the wooden floorboards underneath the *roofed* spectator gallery right below warm glowing paper lanterns.
- **Likely cause:** Stacked cliff tiers meeting at a hard elevation plane without triplanar blending or vertical overlap, and a single-sided or non-shadow-casting gallery roof letting directional/sky ambient light straight through.
- **Cure:** Overlap upper and lower canyon rock meshes by `≥ 1.5 m` vertically with world-space triplanar rock shaders and rebuild the waterfall as one continuous spline; add a `0.25 m` double-sided shadow-casting roof slab above the gallery and damp exterior skylight probe intensity inside the gallery volume by `80%`.

#### A7. Every exterior red lantern and red window blazes at 100% midnight crimson intensity in broad daylight
- **Grade:** A
- **Pictures & where:** `pics/15_lower_court_dyeing_day.jpg` (all hanging lanterns & upper-left windows; sampled lantern `RGB [160.3, 43.0, 44.0]`, `chroma 106.8`); `pics/16_lower_court_market.jpg` (all stone & hanging lanterns; sampled `RGB [156.5, 31.9, 24.9]`, `chroma 106.5`); `people/market.jpg`, `people/market_from_the_north.jpg`, `people/toll_party_leaves.jpg`.
- **Eye:** Architect + Background/Technical (Visual Bar Pillar E / Hour Sweep).
- **What is wrong:** Under bright blue midday skies, dozens of paper lanterns, stone lanterns, and upper-storey windows glow at full saturated nighttime emissive brightness, flattening the hour-by-hour colour script and reading like neon stickers pasted over a daylight photograph.
- **Likely cause:** Constant unmodulated emissive shader energy decoupled from sun elevation/game clock.
- **Cure:** Modulate all exterior lantern and courtyard window emission by sun altitude so emission drops to `0.05` (paper albedo only) above `5°` sun elevation and disables exterior lantern point lights between `07:00` and `17:30`.

#### A8. Law 2 breaches: featureless black-on-black voids swallow the gatehouse façade and the Shadow Abbot
- **Grade:** A
- **Pictures & where:** `pics/19_upper_court_looking_back.jpg` (central gatehouse wall flanking portal: `63.3%` near-black `<15/255`); `people/abbot_in_his_room.jpg` (right-center Abbot silhouette: `91.8%` pure black `<8/255`, `98.5%` near-black against dark panels); `pics/31_kora_the_pledges.jpg` (desk front & floor shadow: `72.5%` pure black, `89.2%` near-black); `people/spy_among_the_coats.jpg` (right figure against black screen); `pics/104_course_the_ice.jpg` (black arrow tunnel).
- **Eye:** Architect + Background/Technical (Style Law 2 + Visual Bar Pillar B).
- **What is wrong:** Law 2 states *"Black must have an edge. Black on black is a hole."* In `19`, the gatehouse wall collapses into a flat `#000000` slab; in `abbot_in_his_room.jpg`, the Shadow Abbot vanishes into a `92%` pure-black hole against dark wall panels; in `31`, a pitch-black shadow rectangle erases the front of the Keeper's desk.
- **Likely cause:** Near-zero albedo (`~0.01`) paired with matte roughness (`>0.85`), missing rim/gilt edges, and interior GI clipping shadow valleys to black.
- **Cure:** Keep true vantablack (`albedo ≤ 0.01`) strictly for Guest-dipped robes placed against pale walls (`92`); raise architectural black lacquer/stone albedo to `≥ 0.045` (`roughness 0.35–0.55`), add `20 mm` gilt/stone pier edges or warm grazing rim lights (`energy 0.40`) on `19`'s gate piers and Floor 9's pacing aisle, and lift interior shadow bounce floors so no lit room shadow falls below `RGB 14/255` with `chroma ≥ 6/255`.

#### A9. Broken character rigs in `people/`: invisible thighs on the Two Who Hum and stiff diving-board coat tails on Dojo novices
- **Grade:** A
- **Pictures & where:** `people/two_who_hum_from_afar.jpg` (center — empty air between torso and upright boots); `people/two_who_hum.jpg` (center — dark voids beneath waists, disconnected boots); `people/dojo_at_dawn.jpg` (left row — 6 novices perched in midair with rigid horizontal wooden-board coat tails jutting straight backward); `people/kora_the_old_man_sweeps.jpg` (lower-left — shawl tearing straight through left shoulder blade). *(Verified in `crops/sheet7`, `sheet8`, `sheet10`.)*
- **Eye:** Background/Technical + Game designer.
- **What is wrong:** `people/` contains the real production characters, yet the two attendants guarding the monastery's deepest secret have completely missing/invisible thighs leaving detached vertical boots standing on the cavern floor, while six martial-arts trainees share an identical broken skirt/sash skinning deformation that sticks horizontally backward like a plank.
- **Likely cause:** Single-sided backface-culled trouser/skirt meshes tearing open under `>60°` hip flexion, and un-clamped rear-skirt cloth bones (`kchar_skirt.gd` / `kchar_cape.gd`) failing to follow crouched poses.
- **Cure:** Enable double-sided rendering (`cull_disabled`) on all seated/crouched leg and robe meshes, blend thigh-to-knee vertex weights across `≥ 4` edge loops from pelvis to boot cuff, clamp rear coat-tail pitch to `≤ 25°` from vertical in crouched poses, and add a `15 mm` collision offset on the sweeper's shoulder shawl.

#### A10. Primitive glossy cylinder toy horses break believability in every muster and raid scene
- **Grade:** A
- **Pictures & where:** `pics/14_lower_court_muster.jpg` (all ~12 horses); `people/muster.jpg`; `people/great_raid_just_home.jpg` (foreground left & right close-ups); `people/what_was_taken_is_weighed.jpg` (foreground left).
- **Eye:** Background/Technical + Game designer (Visual Bar Pillar G + Law 5 spirit).
- **What is wrong:** Up close in `great_raid_just_home.jpg` and `what_was_taken_is_weighed.jpg`, the horses are untextured, glossy red-brown cylinders with tapered cone legs, coin-flat eyes glued onto tube snouts, and pasted saddle blocks—all frozen in the exact same stiff stance. They read as 1998 plastic toys beside PBR stonework and draped characters.
- **Likely cause:** Placeholder procedural primitive fauna geometry never replaced with a sculpted rigged horse asset.
- **Cure:** Replace the primitive horse with a sculpted equine mesh (`≥ 6,000` triangles, rough winter-coat hair normal/roughness map `0.72–0.88`, proper neck/muzzle/hock anatomy) in at least `3` coat-colour variants and `4` varied idle poses (head-lowered, weight-shifted, neck-turned, tail-swish).

#### A11. Bald, square-tiled exterior valley terrain fails Visual Bar terrain, distance, and tiling gates
- **Grade:** A
- **Pictures & where:** `drawings/06_the_hollow.jpg` (entire valley floor: exact `225 × 226 px` square grass grid, normalized autocorrelation `0.452` on both axes); `pics/01_road_last_bend.jpg` (right slope, shadow `RGB [46.1, 46.0, 51.6]`); `pics/05_gorge_looking_back.jpg` (flat hollow plain, floating poles, vertically stretched cliff ring); `pics/53_outside_stair_up.jpg` (lower-right); `pics/54b_outside_stair_the_low_bay.jpg` (entire surrounding valley); `pics/76c_morning_over_the_courts.jpg` (bald tan mud perimeter).
- **Eye:** Architect + Background/Technical (Visual Bar Pillars A, C, D, G + Banned Outcomes).
- **What is wrong:** Beyond the fortress wall, the Dry Hollow collapses into smooth bald play-doh terrain with unmistakable checkerboard grass tiling (`06_the_hollow`), flat painted river/pond ribbons, zero scree fans or geological strata, and stretched vertical grey cliff wallpaper (`05`).
- **Likely cause:** Single small-scale ground tile without multi-scale macro breakup noise, slope-based triplanar rock shaders, or clumped desert/talus geometry.
- **Cure:** Blend two non-commensurate rotated world-space macro masks (`17 m` and `53 m`, rotated `37°`) to push autocorrelation below `0.15`, apply triplanar rock/scree strata on all slopes `> 28°`, and scatter clumped boulders and dry scrub along contours within `150 m` of the hill (`0.15–0.40` instances/m² in drainage/talus bands).

---

### Grade B — Weakens a Room

#### B1. Section `01_tower.jpg` silently misplaces the Ninth Vat shaft by ~32 m, and `02_way_in.jpg` chops off Floors 6–9
- **Grade:** B
- **Pictures & where:** `drawings/01_tower.jpg` (bottom-left Ninth Vat shaft drawn on-axis under cistern; middle-right floating pale ghost rock over kora roof); `drawings/04_yards.jpg` (bottom `-12 m` plan placing Vats ~`32 m` west of axis); `drawings/02_way_in.jpg` (top-right tower sliced off at Floor 5; bottom-right hollow black cutout for Guest cavern; center floating grey terrain skirt). *(Verified in `crops/sheet9_drawings_audit.jpg`.)*
- **Eye:** Architect.
- **What is wrong:** `01_tower.jpg` states *"cut from south to north through the axis"*, yet draws the Ninth Vat spiral stair as a solid axial cut directly below the cistern's south end when `04_yards.jpg` puts it ~`32 m` off-plane to the west—an undocumented projection lie. Meanwhile `02_way_in.jpg` crops away the upper half of the tower and spire, leaves jagged terrain hanging over black void, and fails to render the Guest cavern consistently with `01_tower.jpg`.
- **Likely cause:** Off-axis depth geometry composited into the section camera without projection styling, and undersized canvas height on `02_way_in`.
- **Cure:** Render the Ninth Vat shaft in `01_tower.jpg` at `45%` opacity inside a dashed projection border labeled `"projected from 32 m west"` and remove the floating rock clip over the kora; expand `02_way_in.jpg` height by `+400 px` (`45%`) to show the full `80 m` tower with a `5%` top margin, poche solid ground down to `-58 m`, and render the Guest cavern in matching colour.

#### B2. Hollow pillar spiral stair (`34`) cantilevers razor-thin treads 1.2 m from rubble masonry with zero support or guardrail
- **Grade:** B
- **Picture & where:** `pics/34_hollow_pillar.jpg` (left & top-center treads). *(Verified in `crops/sheet4_kora_mouth_bridge.jpg`.)*
- **Eye:** Architect.
- **What is wrong:** Unlike the well-built timber spiral stair inside the Ninth Vat (`86b`, with a central newel and outer curved rail), the hollow pillar's thin flat treads jut ~`1.2 m` out of rubble stone with no central newel, no underside stringer/corbel, and taper into floating fan wedges around a hanging rope with zero fall protection.
- **Likely cause:** Procedural spiral-tread generator with `newel_radius = 0` to clear the Abbot's vertical rope.
- **Cure:** Bond a continuous `300 mm` deep helical stone corbel/carriage beneath the treads into the outer drum (or offset the rope `180 mm` alongside a `240 mm` slotted timber-iron core post) and mount an iron grab-rail `0.95 m` high along the outer stone wall.

#### B3. Triple-decker postulant shelves (`13b`) have no ladder to reach upper bunks and crush ceiling clearance
- **Grade:** B
- **Picture & where:** `pics/13b_shelves.jpg` (both sides along the entire 20 m dormitory aisle).
- **Eye:** Architect.
- **What is wrong:** The third-tier sleeping shelf stands ~`2.0 m` above the floor with zero ladders, cleats, or steps anywhere along the run, and clears the ceiling beams by only ~`0.55 m`—physically un-climbable and claustrophobic—while 40+ identical cylindrical bolsters line every tier like factory stock.
- **Likely cause:** Three-tier storage shelving geometry reused as bunks without human climb access or headroom audit.
- **Cure:** Reduce to `2` tiers (or raise ceiling `0.45 m` for `≥ 0.85 m` clear height per bunk), install `4` notched timber ladders per side spaced every `4.5 m`, vary bolster yaw `±20°`, delete `25%` of bolsters, and add `12–15` personal packs, boots, and bowls.

#### B4. Strongroom iron bars stop ~70 cm short of the ceiling, lack a door, and house a modern bank safe
- **Grade:** B
- **Picture & where:** `pics/47_counting_house_strongroom.jpg` (top of cage bars, open central frame, right-side matte-black dial safe). *(Verified in `crops/sheet5_tower_mid.jpg`.)*
- **Eye:** Architect + Game designer.
- **What is wrong:** A vault cage whose bars terminate ~`0.70 m` below the ceiling and whose entrance has no gate defeats its own purpose; inside, a modern matte-black safe box with a glowing white circular dial breaks the Persian/Mughal/Tibetan era.
- **Likely cause:** Standard `2.4 m` fence prefab placed in a `3.2 m` room without full-height extension or gate leaf, plus an anachronistic safe prop.
- **Cure:** Extend iron bars full height (`3.2 m`) bolted into a ceiling header beam, install a hinged barred iron door with padlock across the `1.4 m` opening, and replace the dial safe with a heavy iron-strapped Mughal bronze/wood strongbox.

#### B5. The Ninth Plinth floats off the pavement and its chiselled rock niche displays tiled wallpaper
- **Grade:** B
- **Picture & where:** `pics/06_ninth_niche.jpg` (beneath plinth right end; background carved cliff niche). *(Verified in `crops/sheet1_gorge_gate.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** Enlarged, the reflective courtyard paving extends visibly underneath the floating right corner of the ninth plinth (`~10–15 cm` gap), while the supposedly raw rock cavity behind it shows a crisp repeating grey honeycomb/diamond wallpaper pattern.
- **Likely cause:** Plinth base aligned to a single horizontal Y level across a sloped landing, and niche backing assigned an interior patterned plaster material.
- **Cure:** Extend the plinth footing `0.40 m` downward into the pavement so all four sides ground solidly across the slope, and assign the niche interior a raw chiselled-cliff rock shader (`roughness 0.90`, zero wallpaper pattern) with vertical chisel-mark normals.

#### B6. Unlit lamps with phantom fill light—and unmotivated spotlights/light blobs—contradict physical lighting across 8 rooms
- **Grade:** B
- **Pictures & where:** `pics/32_kora_the_maskmaker.jpg` (unlit central bowl lamp, flat bright room); `pics/101_dojo_bones.jpg` (unlit central saucer lamp, bright shadows); `pics/107b_winners_door.jpg` (unlit central lamp casting bright ceiling spot); `pics/56_wardrobe_the_audience.jpg` (even front light on all costumes with no lamps); `pics/74_black_room_where_the_old_man_sleeps.jpg` (razor-sharp circular spotlight disc behind bronze mask: `RGB [161, 131, 92]` vs `[107, 78, 43]` mud wall); `pics/13_stable.jpg` (unexplained bright light wedge on left stair); `pics/83_forge.jpg` (black shadow disc around hearth ringed by bright overhead floor fill); `pics/96_kitchen.jpg` (blown-out white light puddles on stone floor outside both fireboxes); `pics/93_chant_hall.jpg` (bright unmotivated backlight behind back monolith). *(Verified in `crops/sheet2`, `sheet4`, `sheet6`, `sheet8`.)*
- **Eye:** Architect + Background/Technical (Visual Bar Pillar B).
- **What is wrong:** Lamps visibly hang empty and dark while hidden lights illuminate the room from nowhere; `74` projects a crisp theatre spotlight circle behind the mask inside a one-candle mud cell; `96` drops blinding white light blobs on the stone floor outside both stove fireboxes.
- **Likely cause:** Hidden invisible `OmniLight3D`/`SpotLight3D` nodes placed for framing convenience without matching lit flame geometry or shadow baffling.
- **Cure:** Place visible glowing flame/wick meshes (`energy 1.5–2.5`) inside every hanging lamp in `32`, `101`, `107b` and snap light nodes within `0.15 m` of actual lamps; delete the hidden spotlight in `74` so the shelf butter lamp rakes naturally across the mask; recess `96` firebox lights `0.35 m` inside the hearth arches; add real perimeter wall-sconces to motivate `56` and `93`.

#### B7. Counting House balance well leaks neon-green Floor 4 light onto the gold floor, and ceiling coffers read like fluorescent office tiles
- **Grade:** B
- **Pictures & where:** `pics/46_counting_house_the_balance.jpg` (top-center exposed ceiling box & bottom-center sharp green L-shaped floor reflection); `pics/45_counting_house.jpg` (entire coffer grid & dark saucer lamps). *(Verified in `crops/sheet5_tower_mid.jpg`.)*
- **Eye:** Architect + Game designer (Style Law 1).
- **What is wrong:** Floor 4's neon-green ceiling cove bleeds straight through the raw untrimmed balance-well box onto Floor 3's gold marble floor (breaching Law 1's single-hue-per-zone rule), while 30+ identical lotus ceiling squares with bright circular glows painted directly above dark hanging saucers read like a modern drop-ceiling office.
- **Likely cause:** Open floor slot lacking a light-baffle throat, and uplight nodes placed `<0.25 m` below identical small coffers.
- **Cure:** Frame the balance opening with a `0.60 m` deep black-and-gilt baffled collar blocking Floor 4's green spill, lower the hanging saucers `0.35 m` on chains with softer attenuation (`1.8`), and consolidate the ceiling into `3` larger structural beam bays rather than a uniform grid.

#### B8. Floor 7's Veil contradicts `PLAN.md` (flat unpleated purple front vs. pleated back) and leaves a raw untextured purple quad on the wall
- **Grade:** B
- **Pictures & where:** `pics/63_veil.jpg` & `pics/64_veil_kneeling.jpg` (flat matte unpleated violet curtain front); `pics/65_behind_the_veil.jpg` & `people/hand_behind_the_veil.jpg` (deep pleats on rear face + raw flat untextured violet rectangle on back stone wall); `drawings/01_tower.jpg` (Floor VII right wall glowing violet block). *(Verified in `crops/sheet6_tower_top.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** `PLAN.md` specifies *"a black veil six metres high that moves"*. From the front (`63`, `64`), the veil is an opaque flat unpleated violet slab—contradicting the deeply pleated silk visible from behind (`65`)—while an unexplained flat untextured purple quad sits pasted on the rear wall (`65`).
- **Likely cause:** Separate flat projection quad placed in front of the pleated curtain mesh, and an unhidden placeholder/trigger quad on the north wall.
- **Cure:** Remove the flat front plane so one double-sided pleated dark plum-black silk mesh (`albedo [0.06, 0.03, 0.08]`, backlit translucency `0.35`) receives shadows on both faces, and delete (or frame with real timber shutters) the `1.8 × 2.2 m` purple rectangle on the wall of `65`.

#### B9. The Shadowless White Room (`68`–`69`) drops below Visual Bar chroma limits and omits its own "no dust" visual clue
- **Grade:** B
- **Pictures & where:** `pics/68_white_room.jpg` (floor `mean chroma 2.1/255`, flat clay appearance, heavy black cartoon capital lines); `pics/69_white_room_from_the_side.jpg` (ninth crownless abbot plinth shows zero dust difference; white basin hides black ink). *(Verified in `crops/sheet6_tower_top.jpg`.)*
- **Eye:** Game designer + Architect (Visual Bar Pillar B / Gate 1 + `PLAN.md` §5 S8).
- **What is wrong:** Shadowlessness is an intentional *choice* (`PLAN.md`: *"no shadow in it... light from everywhere"*), so hard shadows should not be added; however, the room currently renders as flat desaturated viewport clay (`floor chroma 2.1/255`, failing Visual Bar's `3/255` floor) with harsh comic-ink lines on the column capitals. Worse, `PLAN.md` keys the secret exit to *"the only seat with no dust on it"*, yet all nine plinths are identically spotless, and the ink-filled white basin (`69` right) looks completely empty from eye height.
- **Likely cause:** Flat neutral ambient fill without warm-vs-cool paper/sky colour split, and missing dust decal pass on the 8 dummy plinths.
- **Cure:** Separate backlit paper wall warmth (`RGB [245, 240, 228]`) from cool ceiling diffuse (`RGB [226, 234, 245]`) to hold `chroma ≥ 6/255` with subtle `10%` micro-AO seams, add visible pale-ochre dust decals (`8%` contrast) on the `8` dummy seats leaving the 9th swept clean, and raise the ink basin to `0.95 m` height (`0.70 m` bowl diameter) so the glossy black pool is readable from `3 m`.

#### B10. The Ancients' machine (`88`–`91`) reads like ribbed PVC dryer-ducting with a crude Pac-Man socket and a white drain pipe
- **Grade:** B
- **Pictures & where:** `pics/91_ninth_socket.jpg` (transverse ribbed band seams + harsh faceted `<` triangular cutout); `pics/88_guest.jpg` & `pics/89_guest_from_above.jpg` (ribbed torus, glossy plastic cave walls, smooth white bent pipe); `pics/90_pit.jpg` (faceted beige clay pit lip & 3 smooth pebbles). *(Verified in `crops/sheet7_below_people.jpg`.)*
- **Eye:** Architect + Background/Technical (`PLAN.md` §10 + Visual Bar Pillar A).
- **What is wrong:** `PLAN.md` asks for *"a seamless bone-white ring... it was not made, it grew (lines, a grain, pits, a hair of a crack)... a horn of the same white stuff"*. Up close (`91`), the ring shows regular segmented cylinder bands like flexible HVAC ducting, the empty 9th socket is a crude low-poly triangular Boolean notch, the liquid-drawing horn (`88`, `91` right) looks like a glossy white modern PVC pipe, and the cavern rim (`90`) is faceted play-doh. *(Note on choice vs. fault: the Guest's huge round eye sockets and wide grin in `89` lean slightly Halloween-cartoon rather than subtle dread, though `PLAN.md` explicitly requests a grinning spiky urchin; softening the socket edges and keeping both pinpoints crisp would sharpen the horror without changing the design.)*
- **Likely cause:** Low-segment (`~48`) swept tube with transverse seam texture, quick triangular Boolean cut, and constant-radius bent pipe for the horn.
- **Cure:** Rebuild the ring at `≥ 192` circumferential segments with seamless triplanar bone/ivory micro-pitting and hairline cracks (zero band rings), sculpt the 9th socket as a beveled `60°` equilateral crystal cradle matching the Crown prism's dimensions, taper the bone horn organically from `0.90 m` mouth to `0.22 m` rim neck, and replace the smooth pit rim with fractured volcanic rock strata.

#### B11. Rampant single-mesh / single-stamp cloning undermines 9 key spaces
- **Grade:** B
- **Pictures & where:** `pics/80_charity_a_cell.jpg` (~25 identical stamped charcoal wheels contradicting `PLAN.md`'s *"by six hands"*); `pics/84b_dyers_lane.jpg` (~120 identical handprints with identical twin drips, also clipping wall-frieze seam; same stamp in `02`, `07`, `07b`, `107`); `pics/82_store.jpg` (5 identical composite loot piles); `pics/17_upper_court.jpg` & `18` (2 identical golden larch trees); `pics/60_sleepers_under_the_net.jpg` (12 sleepers in identical dangling-limb pose); `pics/01_road_last_bend.jpg` (5 identical wind-bent ridge bushes); `pics/49_garden.jpg` & `50` (25 identical hanging vines & identical lily pads); `pics/84_vats.jpg` & `85` (stiff T-posed cardboard hanging robes); `people/course_watched.jpg` & `people/dyeing_day_at_the_vats.jpg` (cloned spectator rows & single-file novices). *(Verified in `crops/sheet1`, `sheet2`, `sheet5`, `sheet7`.)*
- **Eye:** Background/Technical + Game designer (Visual Bar Pillar G + Banned Outcomes).
- **What is wrong:** Key narrative surfaces—obsessive prison graffiti, dyers' smeared hands, caravan loot shares, living trees, sleeping elites, hanging cloth—instantly betray themselves as single copied assets.
- **Likely cause:** Instancing single decals/meshes without variant libraries or per-instance pose/hue/rotation jitter.
- **Cure:** Author variant pools: `6` hand-drawn charcoal wheels in `80` (with separate 9th-spoke pass), `8` handprint decals (left/right, smeared, partial, `±25°` rotation, clamped below `2.1 m` wall frieze) in `84b`, `4` distinct loot-pile compositions in `82`, `2` unique tree skeletons in `17`–`18`, `4` sleeper poses in `60`, and `3` folded draped hanging-robe meshes in `84`–`85`.

#### B12. Five poetic environmental-storytelling details fail to read without text (`PLAN.md` §11 & `people/feast.jpg`)
- **Grade:** B
- **Pictures & where:** `pics/18_tower_from_below.jpg`, `76c`, `drawings/04_yards.jpg` (sharp yellow crescent arc in upper court); `pics/18_tower_from_below.jpg` (boots on steaming forge grate); `pics/54b_outside_stair_the_low_bay.jpg` (footprints in snow); `pics/95_comb_a_hole.jpg` & `pics/87_quiet.jpg` (dream-threads); `people/feast.jpg` (entire hall). *(Verified in `crops/sheet2`, `sheet5`, `sheet8`.)*
- **Eye:** Game designer + Architect.
- **What is wrong:** Five signature wordless stories misread completely at eye level: (1) the "ring swept round the great wheel" (`18`, `76c`) is a flat opaque yellow banana arc off by one tree, not concentric with the wheel; (2) the boots warming on the forge grate (`18`) catch neon-orange bounce and look like two glowing hot iron pipes; (3) the snow-melted footprints (`54b`) protrude *on top* of the snow like wooden ski tips instead of depressed melts revealing dark planks; (4) the Comb's vertical dream-threads (`95`) stretch floor-to-ceiling straight across an *empty* open pod mouth like blocking harp wires, while in `87` they fan off a foreground pole like wireframe artifacts; (5) `people/feast.jpg` contains zero food, bowls, or trays—indistinguishable from `people/singing.jpg`.
- **Likely cause:** Low-poly decal/prop stand-ins checked from high/editor angles rather than tested cold at `1.62 m` eye height.
- **Cure:** (1) Replace the yellow banana with a feathered scattered-needle alpha ring (`radius 4.8–5.6 m`) concentric with the central wheel; (2) shade the `18` boots matte dark leather (`roughness 0.80`) canted `12°` apart with side lighting; (3) carve `40 mm` recessed footprint cutouts into `54b`'s snow mesh exposing wet dark planks beneath; (4) route Comb dream-threads from inside occupied pods down through floor grommets (never across open mouths) and thicken `87` threads to `2 mm` matte black twine hung cleanly from ceiling pins; (5) set `≥ 24` low wooden feast trays with steaming bowls and pitchers along the scrolls in `people/feast.jpg`.

#### B13. Floor 4 vines grow straight out of solid painted wood ceiling panels, and a ladder rises out of the lily pond
- **Grade:** B
- **Pictures & where:** `pics/49_garden.jpg` & `pics/50_garden_the_beds.jpg` (ceiling vines sprouting from painted wood coffers; wooden ladder standing in the water leaning onto the tea pavilion roof); `pics/52_garden_south.jpg` (bare smooth dirt planter beds & floating bare white orb in glass conservatory). *(Verified in `crops/sheet5_tower_mid.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** ~25 cloned vine tufts hang directly out of solid painted wooden ceiling panels with no pots, soil, or lattice; a wooden ladder rises straight out of the lily pond onto the pavilion roof; planter soil is flat featureless beige clay; and a bare unfixtured white bulb hovers at the top of the glass box (`52`).
- **Likely cause:** Ceiling scatter without structural trellis parents, ladder coordinates overlapping the pool bounds, and bare point-light sphere in the terrarium.
- **Cure:** Suspend an open timber-and-iron pergola trellis `0.45 m` below the ceiling with copper hanging baskets every `2.4 m`, relocate the ladder onto dry stone coping (or remove it), dress planter beds with `≥ 40` 3D leaf-litter/mulch clusters per bed, and house the `52` conservatory light in a brass hanging lantern.

#### B14. Wall sconces impale the upside-down thangka (`28`) and collide with the green mask (`29`); loose candles litter the kora walkway
- **Grade:** B
- **Pictures & where:** `pics/28_kora_a_mask.jpg` (right wall: iron sconce pierces straight through tapestry canvas); `pics/29_kora_what_was_paid.jpg` (right: sconce arm crosses `5 cm` from green mask's cheek); `pics/27_kora_what_was_taken.jpg`, `28`, `30` (loose butter lamps on marble walkway). *(Verified in `crops/sheet4_kora_mouth_bridge.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** Uniform wall-sconce spacing impales the upside-down thangka (`28`—note: the inversion itself plausibly echoes the house's upside-down heresy, whereas the impaling sconce is an unambiguous collision) and holds an open flame right against the painted mask's ear (`29`), while loose floor candles sit right in the walking lane as a tripping hazard.
- **Likely cause:** Fixed-interval sconce spawning (`~4 m` pitch) ignoring wall-art and alcove bounding boxes.
- **Cure:** Shift the `28` sconce `0.90 m` north (`≥ 0.30 m` clear of the tapestry), move the `29` sconce `0.45 m` onto the solid wall pier outside the mask alcove, and place all kora floor lamps inside a recessed `0.25 m` stone curb strip against the walls.

#### B15. Dye House channels read as flat neon metro-map tape, dye liquids look like matte frosting, and vat-hall walls are bare grey boxes
- **Grade:** B
- **Pictures & where:** `pics/84_vats.jpg` (foreground vats, bottom-left floor channels, right bare wall with 8 flat white cloth strips); `pics/84b_dyers_lane.jpg` (PCB/metro-tape floor lines); `pics/85_vats_from_the_gallery.jpg` (barren 8 m grey stone barn walls). *(Verified in `crops/sheet7_below_people.jpg`.)*
- **Eye:** Architect + Background/Technical (Visual Bar Pillars A & C).
- **What is wrong:** The eight dye channels read like bright vector tape glued to dry flagstones; vat liquid looks like matte buttercream frosting with flat paint decals around each rim; and the huge vat chamber has completely barren grey box walls with zero pilasters, moisture staining, or pigment storage.
- **Likely cause:** Flat un-recessed floor decal stripes, high-roughness opaque vat liquid shader, and undressed room enclosure.
- **Cure:** Recess the 8 dye channels `40 mm` deep into the floor with darkened wet stone bevels and dark glossy dye fluid (`roughness 0.08`, value darkened `40%`), apply wet specular shaders to all 8 vats, add `8` masonry wall pilasters + `0–3.5 m` rising damp/steam staining and pigment shelves, and hang the 8 white cloths on a real timber rack with folded drape.

#### B16. Red carpet clips and z-fights across the circular stone rim and steps of the Ninth Vat (`86`)
- **Grade:** B
- **Picture & where:** `pics/86_ninth_vat.jpg` (lower-left of the ninth vat entry: jagged white/red triangle jutting across stone paving and stair treads). *(Verified in `crops/sheet7_below_people.jpg`.)*
- **Eye:** Background/Technical.
- **What is wrong:** A rectangular carpet mesh intersects the curved vat aperture and top steps, creating a glaring triangular clipping/z-fighting seam right at the reveal of the hidden spiral stair.
- **Likely cause:** Flat rectangular carpet quad placed coplanar with the stone floor over a circular stair cutout.
- **Cure:** Clip the carpet mesh cleanly to the circular stair rim (`radius - 0.05 m`), add `12 mm` mesh thickness, and drape it cleanly down the top `3` curved treads with zero stone overlap.

#### B17. Gatehouse mask overlaps red windows (`07`), giants wear raw white collars (`01`–`05`), and their lights paint a neon rainbow on the distant cliff (`54b`)
- **Grade:** B
- **Pictures & where:** `pics/07_gate_front.jpg` (far-right: giant mask overlaps two red windows); `pics/01_road_last_bend.jpg`, `03`, `04`, `05` (raw untextured white C-collars behind all 8 giants' heads); `pics/54b_outside_stair_the_low_bay.jpg` (top-center: bright neon rainbow band glowing across the distant rock cliff). *(Verified in `crops/sheet1`, `sheet5`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** The oversized mask on `07` blocks half a window frame; the giants' bright white back-collars and bulbous painted faces contradict `PLAN.md`'s *"faces chiselled off and iron masks bolted on"*; and from Floor 4's outside stair (`54b`), the eight giants' lights blur into an absurdly bright neon rainbow stripe painted across the far crag.
- **Likely cause:** Unchecked oversized façade mask; untextured backing geometry behind statue heads; excessive point-light attenuation radii (`>12 m`) on the eight small pagoda towers.
- **Cure:** Reduce the `07` mask `35%` and center it on a blind pier (`≥ 0.40 m` clear of all window frames); replace the giants' white collars with chiselled dark stone recesses (`albedo 0.12`) and riveted rusted-iron masks; clamp each giant's pagoda-tower light range to `6.5 m` (`attenuation 2.2`) so light hugs the giant's hands without painting a neon stripe across the cliff (`54b`).

#### B18. Shadow Abbot's mask breaches `PLAN.md` (small shiny bronze instead of large black kintsugi oni mask), with stiff sword grip
- **Grade:** B
- **Pictures & where:** `people/turning_abbot.jpg`, `people/turning_abbot_near.jpg`, `people/abbot_in_the_great_seat.jpg`.
- **Eye:** Game designer + Background/Technical (`PLAN.md` §6).
- **What is wrong:** `PLAN.md` specifies ***"A black mask that is the largest thing about him: a full oni face, still, not grinning, with hairlines of gilt where it has been broken and mended."*** The rendered mask is standard head-size, shiny metallic bronze/gold, and snarling, diluting his unmistakable silhouette; in `turning_abbot_near.jpg`, his sword protrudes stiffly out of a downward-hanging hand.
- **Likely cause:** Metallic bronze shader applied to a standard-scale fierce mask mesh, and un-rotated sword wrist bone.
- **Cure:** Scale the mask `1.35×` (`height ~0.34 m`), switch to matte charcoal-black lacquer (`albedo 0.04`, `roughness 0.42`) with `2 mm` gold kintsugi repair veins and a still solemn expression, and pitch the sword wrist `+35°` with closed finger grip.

#### B19. Hero focal props fail up close: overexposed white lightbox book (`31`), pixelated Chant Hall scrolls (`93`), and voxel water staircases on the War Table (`72`, `75`)
- **Grade:** B
- **Pictures & where:** `pics/31_kora_the_pledges.jpg` (center desk ledger blown out to pure white); `pics/93_chant_hall.jpg` (right scroll ink jagged pixels); `pics/72_black_room_the_table.jpg` & `75` (foreground jagged staircase river shoreline + flat paper-triangle sunrise mountains in `75`). *(Verified in `crops/sheet6_tower_top.jpg`.)*
- **Eye:** Background/Technical + Game designer.
- **What is wrong:** Three focal storytelling centerpieces break down at inspection distance: the Keeper's book (`31`) blooms to `RGB 255` erasing all writing; the monumental calligraphy banners (`93`) expose chunky low-res pixels; and the Sultanate relief table (`72`, `75`) shows crude grid-voxel water edges right in front of the player.
- **Likely cause:** Excessively bright lamp `0.3 m` over bright paper in `31`; low-res banner alpha texture in `93`; coarse (`~64×64`) heightmap intersecting a flat water plane on the table.
- **Cure:** Cut `31` desk-lamp energy `65%` onto `0.68`-albedo cream parchment with `1024×1024` legible script; rebuild `93` scroll textures at `512×2048` crisp SDF ink; subdivide the war-table terrain to `256×256` with beveled `20 mm` banks so rivers curve smoothly.

#### B20. Wash House (`97`) lacks plumbing/drains and sends a bare stovepipe through wood; Shoe Room (`22`) puts snowy boots on varnished planks
- **Grade:** B
- **Pictures & where:** `pics/97_wash.jpg` (8 dry wash stalls on right, tub chimney piercing bare wood ceiling center-right); `pics/22_shoes.jpg` (glossy wood floor, bare 5 m left wall, single corner stool).
- **Eye:** Architect.
- **What is wrong:** Eight washing bays in `97` have zero taps, supply troughs, or floor drains, and the wood-fired tub's chimney passes straight through timber planks with no metal fire collar (a guaranteed fire); in `22`, hundreds of snowy courtyard boots step directly onto varnished wood floorboards with no wet stone entry threshold, skirting, or seating bench along the bare left wall.
- **Likely cause:** Practical monastic MEP/threshold detailing omitted.
- **Cure:** In `97`, add a horizontal bronze supply pipe with `8` spigots (`height 1.1 m`), a `0.18 m` recessed stone floor drain gutter, and a `0.45 m` riveted iron ceiling fire-collar; in `22`, inset a `1.8 m` dark stone wet-entry threshold at the door, add `120 mm` wood skirting, and run a `3.2 m` slatted boot-bench along the left wall.

#### B21. Obstacle Course rigging and rock errors: floating amphora over stretched rock flap (`103`), winch rope clipping post (`108`), floating crane boom (`course_from_the_gallery`)
- **Grade:** B
- **Pictures & where:** `pics/103_course_the_fire_road.jpg` (mid-right: giant jar on wire over stretched brown rock wing); `pics/108_course_from_the_gallery.jpg` (left winch rope passing straight through black post; bottom-right fire-grate beams resting on tiny rock nubs); `people/course_from_the_gallery.jpg` (foreground right crane boom floating beside railing). *(Verified in `crops/sheet8_quarters_course.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** A distorted low-res brown polygon flap jets horizontally out of the cliff directly under a precarious jar (`103`); the pendulum crane mast hovers beside the gallery balustrade while its winch cable slices straight through a timber post (`108`, `course_from_the_gallery`).
- **Likely cause:** Pulled cliff vertex near the `103` beam anchor, and crane/winch placement misaligned with gallery post spacing.
- **Cure:** Delete the stretched cliff flap and sculpt a solid `0.80 m` stone shelf under the `103` amphora; seat the `108` crane mast in an iron floor shoe `0.25 m` inside the rail and shift the winch drum `0.40 m` south so the rope runs cleanly through the open bay (`≥ 150 mm` clear of every post).

---

### Grade C — Detail

#### C1. Nine hanging cloaks pass straight through the wooden bench beneath them (`94b`)
- **Grade:** C
- **Picture & where:** `pics/94b_nine_pegs.jpg` (left-center wall). *(Verified in `crops/sheet8_quarters_course.jpg`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** The lower ~`30 cm` of all nine robes clip straight through the solid wooden seat plank and poke out below.
- **Likely cause:** Bench placed flush against the wall directly under pegs hung at ~`1.55 m`.
- **Cure:** Raise the peg rail `0.35 m` (to `1.90 m`) or move the bench `0.25 m` forward so hems clear the bench by `≥ 80 mm`.

#### C2. Outside stair lantern sits at forehead height (`53`), and roof tiles intrude onto the landing (`54`)
- **Grade:** C
- **Pictures & where:** `pics/53_outside_stair_up.jpg` (top-center hexagonal lantern embedded in soffit beam at eye level); `pics/54_outside_stair_down.jpg` (center-right grey roof tiles jutting onto landing; dark patch clipping top of teal door frame).
- **Eye:** Architect.
- **What is wrong:** Walkers nearly strike their heads on the massive overhanging lantern on `53`, and looking down in `54`, lower-roof curved tiles poke onto the stair landing while a stray dark quad clips the teal doorframe.
- **Likely cause:** Interior-scale `0.65 m` lantern hung under a `2.3 m` eave, and untrimmed roof overhang at stair aperture.
- **Cure:** Swap the `53` lantern for a `0.28 m` post-mounted sconce leaving `≥ 2.20 m` clear vertical headroom, pull the `54` roof-tile edge `0.30 m` clear of the stair stringer, and delete the clipping dark rectangle above the door.

#### C3. Floating black bars intrude through the Giant's eye (`38b`), and the Mouth's inner teeth read as glowing salmon chiclets (`37`)
- **Grade:** C
- **Pictures & where:** `pics/38b_through_the_other_eye.jpg` (upper-right beneath red lanterns); `pics/37_mouth_from_its_tongue.jpg` (upper foreground: 8 glowing salmon rectangular teeth behind outer curved fangs); `pics/36_mouth_from_the_shore.jpg` (detached-looking red fin ear, harsh Voronoi crack lines). *(Verified in `crops/sheet4_kora_mouth_bridge.jpg`.)*
- **Eye:** Background/Technical + Game designer.
- **What is wrong:** Two disconnected black bars/hooks float in midair across the cavern view from behind the giant's eye (`38b`), while looking back from the tongue (`37`) reveals a cartoon second row of 8 glowing pink marshmallow teeth that clashes with the curved fangs seen outside (`36`).
- **Likely cause:** Eye camera intersecting inner brow geometry (`<0.20 m`), and separate mismatched inner tooth arch.
- **Cure:** Shift the `38b` peephole eye socket `0.15 m` forward (culling interior brow shells within `0.40 m`), unify the Mouth's teeth into one double-sided matte bone-stone arch (`albedo 0.65`, `roughness 0.70`, zero salmon glow, keeping the single dark tooth), and fuse the ear mesh smoothly into the cheek.

#### C4. Opening-sequence polish flaws: landing gaps (`05`), clipped gate-wheel glyphs (`08`), protruding shelf bar & stray floor speck (`09`)
- **Grade:** C
- **Pictures & where:** `pics/05_gorge_looking_back.jpg` (center stair landing bright right & bottom-left seams); `pics/08_gate_wheel.jpg` (far-right panel: two gold glyphs cut in half at border); `pics/09_gate_tally.jpg` (bookcase top pale rail jutting past right edge; lone white speck on bare wood floor). *(Verified in `crops/sheet1_gorge_gate.jpg`.)*
- **Eye:** Background/Technical.
- **What is wrong:** Minor procedural sloppiness right at the pilgrim's opening 5 minutes: snow/sky gaps peek around the stair landing (`05`), script wraps off the prayer-wheel panel border (`08`), and an overhanging bar plus unexplained floor speck distract in the tally room (`09`).
- **Likely cause:** Thin landing slab coplanar with underlying slope; un-margined cylinder UV; misaligned cornice trim and stray floor decal.
- **Cure:** Add a `0.15 m` stone curb edge around `05`'s landing, inset `08` panel glyph UVs by `8%` margin inside each gilt frame, trim `09`'s top bar flush (`0 mm` overhang), and remove the stray floor speck.

#### C5. Scattered interior & courtyard polish issues: column-base glow (`24`), bare walls & bench-by-stove (`12`, `33`), faceted snow cones & barcode steps (`10`, `16`), stiff black flags (`01`, `10`, `18`), broken mirror/wall plane (`32`, `107b`, `spy_among_the_coats`), invisible Abbot (`abbot_round_the_table`), central bollard & pier umbrella clutter (`10`, `19`), and `41`–`44` headroom/mirrored silhouettes
- **Grade:** C
- **Pictures & where:** `pics/24_hall_from_the_side.jpg` (bottom-right column torus orange-white leak); `pics/12_owed_common_room.jpg` (bare right wall, bench jammed against cast-iron stove); `pics/33_kora_the_bowl.jpg` (bare wall & phantom floor lamp reflection); `pics/10_lower_court.jpg` & `16` (faceted triangular snow cones; barcode white snow stripes on `16` steps; central unlit ninth stone lantern blocking the stair axis—note: 8+1 choice, but blocks main processional center); `pics/01`, `10`, `18` (stiff flat black flags); `pics/32_kora_the_maskmaker.jpg` (grey sky smudge in round mirror); `pics/107b_winners_door.jpg` (crushed tin-foil bronze mirror); `people/spy_among_the_coats.jpg` (horizontal dark translucent plane slicing red wall); `people/abbot_round_the_table.jpg` (Abbot completely invisible/absent); `pics/19_upper_court_looking_back.jpg` (sticks/parasol leaning over stone pier); `pics/41`–`44` (mirrored identical silhouettes behind screen `42`, massive dark hood hanging low over reading table `41`, tight stair headroom `44`). *(Verified in `crops/sheet2`, `sheet3`, `sheet4`, `sheet10`.)*
- **Eye:** Architect + Background/Technical.
- **What is wrong:** Accumulated micro-glitches that break polish across otherwise strong spaces—most noticeably the empty/invisible protagonist in `abbot_round_the_table.jpg`, the translucent wall-slicing quad in `spy_among_the_coats.jpg`, the fiery column-base glow in `24`, and crisp polygonal snow cones.
- **Likely cause:** Uncalibrated column/mirror reflections, missing baseboards, low-poly snow/flag assets, stray mirror plane in S5, and off-timing/unlit capture for `abbot_round_the_table`.
- **Cure:** Add `120 mm` baseboards (`12`, `33`) and shift `12`'s bench `0.85 m` clear of the hot stove; subdivide snow drifts `4×` with soft blended edges and cut `16` step-snow contrast `50%`; subdivide flags to `≥ 8` segments with `5–15°` wind-wave ripples; set `32`/`107b` mirrors to `roughness 0.08` local reflection probes and delete the stray translucent plane in `spy_among_the_coats`; house `19`'s parasol/sticks in a carved stone stand `0.40 m` beside the landing wall; raise `41`'s reading-table hood `0.35 m` with lit warm underside and offset the two `42` silhouettes; and re-shoot `abbot_round_the_table.jpg` with the Abbot visibly lit (`rim ≥ 35/255`) walking the worn rainbow track. *(Also note `10`/`smugglers_in_the_court`: the turbaned fanged snowman is a charming novice prank, but placing it dead foreground in `smugglers_in_the_court.jpg` undercuts the nocturnal menace—tuck it `6 m` further into the shadows beside the stables.)*

#### C6. Drafting errors on three architectural sheets (`00_route`, `05_the_stair_in_the_wall`, `06_the_hollow`)
- **Grade:** C
- **Pictures & where:** `drawings/00_route.jpg` (center-left: `The Temple of the Turned Wheel` bar coloured purple instead of red); `drawings/05_the_stair_in_the_wall.jpg` (bottom-left: scale bar stamps directly over `"from the black water"`); `drawings/06_the_hollow.jpg` (bottom-center: `"the lower court"` label sits ~`25 m` outside the walls on the east hillside below the dojo). *(Verified in `crops/sheet9_drawings_audit.jpg`.)*
- **Eye:** Architect.
- **What is wrong:** Preventable graphic errors on otherwise exhibition-grade sheets: `00_route.jpg` gives the crimson Temple the violet colour of Floor 7; `05` collides the scale bar with italicized caption typography; and `06` mislabels the hillside as the lower court.
- **Likely cause:** Wrong zone colour key on `00_route`, hard-coded scale-bar Y offset on `05`, and wrong map anchor coordinate for the `06` label.
- **Cure:** Re-colour `The Temple of the Turned Wheel` on `00_route.jpg` to crimson (`#8C1D18`), move `05`'s scale bar `28 px` downward (`≥ 12 px` clear of text), and shift `"the lower court"` `~35 m` south-west onto the actual lower court paving in `06_the_hollow.jpg`.

---

## 3. Marks by Group of Pictures (Out of 10)

| Group | Pictures | Mark | One Change Worth +2 Points |
|---|---|---:|---|
| **Approach, Gorge & Giants** | `01`–`07` (inc. `07b`) | **5.5 / 10** | Build a `6–10 m` eastern rock wall along the lower `60 m` of the stair to form a real gorge cleft, replace the giants' white collar slabs with chiselled stone + iron masks, and sink the floating 9th plinth `0.40 m`. |
| **Gate Interior & Two Courts** | `08`–`19` (inc. `13b`) | **5.5 / 10** | Couple all exterior red lantern and window emissions to sun altitude (off above `5°`), keep the temple porch shell loaded from the lower court, and replace the primitive cylinder horses with sculpted fauna. |
| **Porch & Temple of the Turned Wheel** | `20`–`26` | **8.0 / 10** | Seal portal zone-culling behind the idol and out the front door so neither `mouth`/`kora` nor `court` ever unloads to starry night skybox from inside the hall. |
| **Kora of Masks & Relics** | `27`–`35` | **6.5 / 10** | Give the hollow pillar stair (`34`) real structural support and a wall grab-rail, clear the impaling sconces (`28`, `29`), and fix lighting honesty in `31` (drop book light `65%`) and `32` (light the actual hanging lamp). |
| **The Mouth, Eyes, Gullet & Bridge** | `36`–`40` (inc. `36b`, `38b`) | **6.5 / 10** | Raise the diagonal prayer-flag cable `≥ 2.8 m` clear of the bridge deck (`40`), unify the Mouth's dual teeth into one matte carved-bone arch, and remove the floating brow occlusion bars in `38b`. |
| **Tower S2 — Library of Errors** | `41`–`44` | **7.5 / 10** | Light the underside of the suspended reading-table trough (raising it `0.35 m` for clearance) and diversify the mirrored backlit silhouettes (`42`) and cloned bunk blankets (`43`). |
| **Tower S3 — Counting House** | `45`–`48` | **6.0 / 10** | Add a `0.60 m` deep gilt-and-black baffle collar to stop Floor 4's green spill into the gold room (`46`), break the office-grid ceiling into `3` structural bays, and extend the strongroom bars full height with a locked gate. |
| **Tower S4 — Garden of Bad Herbs & Stairs** | `49`–`54` (inc. `54b`, `54c`) | **6.0 / 10** | Hang a real timber-and-iron overhead trellis with copper baskets for the `25` ceiling vines (removing the pond-submerged ladder `50`), dress bare dirt beds with 3D litter, and carve recessed snow footprints in `54b` while clamping the distant giants' light range to `6.5 m`. |
| **Tower S5 — Wardrobe of Other People** | `55`–`58` | **7.0 / 10** | Replace the flat phantom front-fill in `56` with real warm mirror-sconce lighting casting depth across the hoisted disguises, and delete the translucent horizontal wall-slicing plane in `people/spy_among_the_coats.jpg`. |
| **Tower S6 — Twelve Sleepers** | `59`–`62` (inc. `61b`) | **7.0 / 10** | Add a wall-mounted release rope and cleat at `1.3 m` visibly rigged to the floating ceiling ladder (`62`), shift the colliding hammock `1.8 m` clear of the hatch, and vary the `12` sleepers across `4` distinct poses. |
| **Tower S7 — The Veil** | `63`–`67` | **7.5 / 10** | Replace the mismatched flat purple front screen with one double-sided pleated dark plum-black silk veil (`albedo [0.06, 0.03, 0.08]`) and delete the raw untextured purple wall quad in `65`. |
| **Tower S8 — White Room & Nine Abbots** | `68`–`70` (inc. `70b`) | **6.5 / 10** | Split wall/ceiling colour temperatures (warm paper vs. cool sky, `chroma ≥ 6/255`) with subtle plinth micro-AO, add visible dust to the `8` dummy seats leaving the 9th swept clean, and make the black ink pool visible in the white basin. |
| **Tower S9 — Shadow Abbot & Crown** | `71`–`76` (inc. `76b`, `76c`) | **7.0 / 10** | Rebuild the Crown prism as clear refractive glass projecting an aligned 8-band spectrum onto a matte-black board (`10 cm` bare above crimson), frame the banded planet cleanly in `76b`, and delete the artificial circular spotlight halo in `74`. |
| **Below — Cistern, Charity, Store, Forge, Vats** | `77`–`85` (inc. `84b`) | **6.5 / 10** | Recess `40 mm` wet stone dye channels with glossy liquid and articulated vat-hall masonry pilasters (`84`–`85`), and replace single-stamp cloning in `80`, `82`, `84`, and `84b` with `4–8` asset variants. |
| **Bottom of the Ninth Vat — Quiet & Guest** | `86`–`92` (inc. `86b`) | **6.5 / 10** | Resculpt the Ancients' ring as a seamless `≥ 192`-segment organic bone torus with a beveled `60°` prism-cradle 9th socket and tapered bone horn, trim the clipping carpet in `86`, and fix the missing thighs on `people/two_who_hum*`. |
| **Monks' Quarters** | `93`–`97` (inc. `94b`) | **7.5 / 10** | Reroute Comb dream-threads clear of open pod entrances (`95`), pull `94b` cloaks clear of the bench, recess `96` firebox lights inside hearth arches, add spigots/drains/fire-collar to `97`, and put real food trays into `people/feast.jpg`. |
| **Dojo & Obstacle Course** | `98`–`108` (inc. `107b`) | **6.5 / 10** | Stitch the canyon cliff seam and frozen waterfall seamlessly with triplanar rock shaders (`108`), block icy-blue exterior sky light under the covered gallery roof, and fix the rigid diving-board coat tails on novices in `people/dojo_at_dawn.jpg`. |
| **Living Moments (`people/`)** | 34 shots | **5.5 / 10** | Fix the `sn_zone` culling holes (`market`, `toll_party_leaves`, `turning*`) and broken crouched/seated character skinning (`two_who_hum*`, `dojo_at_dawn`, `kora_the_old_man_sweeps`), and dress `feast.jpg` with actual feast food. |
| **Architectural Sheets (`drawings/`)** | `00`–`06` | **7.5 / 10** | Style the off-axis Ninth Vat shaft in `01_tower.jpg` as a dashed `32 m` projection, expand `02_way_in.jpg` `+400 px` to stop truncating Floors 6–9, and fix the purple Temple bar (`00`), scale-bar text overlap (`05`), and misplaced lower-court label (`06`). |

---

## 4. `VISUAL-BAR.md` Section 7 Rubric

*Anchors per `VISUAL-BAR.md`: **10** passes a one-second glance against reference at 1080p · **7** clearly synthetic but the same class of image · **4** good hobby demo · **2** 2010 tech demo.*

| Row | Mark | Diagnosis | One Change Worth +2 Points |
|---|---:|---|---|
| **Terrain and geology** | **3.5 / 10** | Bald mud valley in `76c`/`54b`, `225 × 226 px` square grass tiling (`0.452` autocorrelation) in `06_the_hollow`, vertical cliff stretch (`05`), razor-sharp horizontal canyon seam (`108`), smooth faceted pit rim (`90`). | Apply triplanar fractured-strata rock shaders on all slopes `> 28°`, stitch the `108` canyon seam across `≥ 1.5 m` overlap, and break hollow ground tiling with dual rotated macro masks (`17 m` / `53 m`). |
| **Buildings up close** | **6.5 / 10** | High-craft muqarnas vault, cloth columns, eaves, and cholet coffers let down by bare un-skirted plaster/grey walls (`12`, `22`, `33`, `84`), office-grid coffers (`45`), raw purple wall quad (`65`), floating plinth (`06`), and culled facades (`market`). | Keep portal-visible architectural shells loaded at all distances, add `120 mm` baseboards and masonry pilasters to bare rooms (`12`, `22`, `84`), and ground all plinths `0.40 m` into sloped terrain. |
| **Tree and plant fidelity** | **4.5 / 10** | Identical twin larch trees (`17`–`18`), `5` identical wind-bent ridge bushes (`01`), `25` cloned vines sprouting straight from solid wood ceilings (`49`–`50`), cloned lily-pad bowls (`49`). | Author `≥ 3` distinct structural skeletons per tree/bush species and mount Floor 4's vines in a suspended timber trellis with copper hanging baskets. |
| **Variety and clumping** | **4.0 / 10** | Severe cloning across wheels (`80`), handprints (`84b`), loot piles (`82`), bolsters (`13b`), sleepers (`60`), hanging robes (`84`), horses (`14`), and crowds (`course_watched`, `dyeing_day`). | Build `4–8` variant pools with per-instance hue/value/rotation/pose jitter for every repeated prop and decal, and clump exterior desert scrub along drainage contours instead of uniform scatter. |
| **Ground detail density** | **5.0 / 10** | Strong marble, flagstones, and court puddles offset by bare flat clay beds (`49`–`52`), 2D flat straw (`13`), `0.552` hex-paving repetition (`14`), faceted triangular snow cones (`10`, `16`), and bald road slopes (`01`). | Replace 2D straw, smooth planter clay, and faceted snow cones with 3D straw/leaf/scree scatter inside `10 m` and `4×` subdivided wind-sculpted snow drifts. |
| **Light transport** | **5.0 / 10** | Atmospheric pools in the Temple (`23`) and Comb (`94`), but `72.5%` pure-black desk shadow (`31`), `chroma 2.1` grey-white floor (`68`), unlit lamps with phantom lights (`32`, `101`, `107b`), artificial spotlight (`74`), daylight crimson lanterns (`15`–`16`), and blue sky leak under the `108` gallery roof. | Tie every interior light within `0.15 m` of a visibly lit flame, turn off exterior lantern emission above `5°` sun altitude, occlude sky light under `108`'s gallery roof, and clamp interior GI shadows to chromatic bounce (`≥ 14/255`, `chroma ≥ 6/255`). |
| **Atmosphere and sky** | **6.5 / 10** | Iconic ringed planet and readable dusk/night/day/dawn transitions, undercut by the planet disappearing completely in `76b`, crisp unlit planet disc/aliased rings (`03`), flat paper-triangle fog mountains (`75`), and neon rainbow cliff bleed (`54b`). | Soften the planet's night-side terminator into atmospheric scatter, keep the planet framed cleanly in `76b` (`60%` less upper fog), and clamp giants' light range to `6.5 m` to eliminate `54b`'s neon cliff stripe. |
| **Distance fidelity** | **4.0 / 10** | Tower skyline reads strongly against the planet (`01`, `10`), yet the surrounding hollow fails badly—stretched vertical cliffs (`05`), bald mud flats (`54b`, `76c`), floating poles (`05`), and culled temple structures at mid-range (`people/market`). | Retain low-poly exterior architectural shells out to `≥ 150 m`, add stratified ridges and talus fans to the valley ring, and break the distant hollow floor with geological relief and incised wash channels. |
| **Water** | **6.0 / 10** | Expressive dyed-cloth puddle reflections (`15`), black Mouth mirror pool (`35`–`36b`), and vaulted cistern (`77`–`78`) weakened by a razor-sharp red square on cistern water (`77`), opaque frosting dye vats (`84`), painted blue hollow stream ribbons (`54b`, `76c`), and voxel river edges (`75`). | Give all `8` dye vats glossy dark reflective shaders (`roughness 0.08`) with wet stone coping, break up the `77` cistern red glow with ripple normals, and carve rocky banks along the exterior stream. |
| **Motion (implied in stills)** | **4.5 / 10** | Rising steam (`18`, `51`, `96`), smoke, and wheel shadows suggest life, yet stiff flat rectangular flags (`01`, `10`, `18`), flat cardboard drying sheets (`15`) and T-posed hanging robes (`84`), rigid single-file queues (`16`, `dyeing_day`), and frozen toy horses (`14`) look lifeless. | Subdivide all hanging cloth and prayer flags (`≥ 8` segments) with varied `5–15°` wind-wave displacement, and break queued NPCs and horses into `≥ 4` natural staggered idle poses. |
| **Colour script and composition** | **7.5 / 10** | Best-performing category—clear one-hue-per-storey progression and cinema-grade axial framing in `10`, `17`, `23`, `35`, `64`, `94`, marred chiefly by daytime crimson lanterns (`15`–`16`), Floor 4 green bleed into gold Floor 3 (`46`), and flat framing in `68`/`97`. | Enforce strict daytime lantern shut-off and baffle Floor 4's green cove out of Floor 3 so every hour and every storey respects its colour script without bleed. |
| **Performance** | **N/A** | Frame rate cannot be measured from static 1280×720 JPEGs; however, the visible zone-culling holes in `people/market`, `toll_party_leaves`, and `turning*` show that current performance culling is aggressively popping out hero geometry across open sightlines. | Replace binary whole-zone visibility toggles with lightweight exterior proxy shells (`< 5,000` tris/zone) and portal-frustum checks so target frame rate holds with zero missing walls or sky leaks. |

---

## 5. Five Things That Must Not Be Touched

1. **The Muqarnas Porch and Hall of the Turned Wheel (`20`, `23`, `26`)** — The Persian–cholet honeycomb vault framed in black and gilt, the red-and-black hexagonal cut-cloth columns, the stark 8-spoked wheel shadow slicing the crimson carpet, and the backward-facing violet idol whose rear mirror-face turns altar candles into eyes and a grin (`26`) form an unforgettable architectural centerpiece. Seal the zone-culling sky leaks around it, and leave its proportions, palette, and staging untouched.
2. **The Comb (`94_comb.jpg`, `95_comb_a_hole.jpg`, `people/comb_asleep.jpg`)** — Three stacked storeys of crimson hexagonal sleeping holes, warm backlit paper screens carrying quiet human silhouettes, iron climbing pegs, sliding ladders, and boot cubbies tucked into the lower half-hexagons. It is the single most original, habitable, and instantly readable monastic space in the entire building. *(Only reroute the blocking dream-threads clear of open doorways.)*
3. **The Reveal Behind the Veil (`63`–`66`, `people/hand_behind_the_veil.jpg`)** — Stepping past three terrifying towering horned silhouettes (`64`) to discover three basket-headed straw dummies, candle boxes, and one hooded operator reading from a script into three brass speaking-trumpets (`65`, `hand_behind_the_veil`) is first-rate spatial storytelling that pays off visually without a single caption. *(Keep the exact staging and props; only fix the curtain's front/back mismatch and stray purple wall quad.)*
4. **The Shadow Abbot's Worn-Lacquer Path and Humble Back Cell (`71`, `73`, `74`, `people/abbot_at_the_window.jpg`)** — Floorboards worn by decades of pacing through black lacquer and all eight colour coats beneath down to bare wood (`71`), paired with the devastating contrast between the lavish untouched Bed of State (`73`) and the cramped mud-plastered cot beside a mask and broom (`74`). It is pure architectural character work. *(Only delete the artificial circular spotlight halo in `74`.)*
5. **The Ninth Dip Room (`92_ninth_dip.jpg`)** — Eight light-swallowing vantablack robes and one undyed ninth robe hung on a plain rail against a warm lime-washed wall above floor wicks. It is the quietest, sharpest distillation of Law 2, Law 3, and the Guest's secret in the entire monastery—do not brighten or rim-light those eight black silhouettes into ordinary dark grey cloth.
