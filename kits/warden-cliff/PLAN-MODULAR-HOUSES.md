# Warden cliff-pueblos: modular kit (`WDMOD` — `kits/warden-cliff/PLAN-MODULAR-HOUSES.md`)

**Owner's canon rulings (2026-12-06, locked):**
1. **South Rim three-way synthesis (`openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md` §3.3):**
   - Mesa Verde stacked sandstone cliff-pueblo rooms (`KPUEBLO.house`, stepped terrace walks, `2.1 m` T-doors, roof hatches, Hall-lineage `kmRails` ladders).
   - Hall of Heroes circular sandstone/ochre-plaster kivas (`kmKiva`, `WD_KIVA_KEYS`).
   - Indian rock-cut *chaitya* horseshoe portals and blind *gavaksa* balcony friezes + cantilevered cedar stilt galleries + signature 8-sided ochre-roofed covered platforms (`tileG` glazed tile on civic tiers, `shingle` ochre-slipped cedar shingles on everyday tiers).
2. **Bench-role & standing axis (`STANDINGS = ['ledge', 'alcove', 'civic']`):**
   - `ledge` — compact 2–3 storey bench-lip / stilt-apron cliff dwelling (`ledge_line`, `ledge_gal`; ochre-slipped cedar shingles only, never glazed tile).
   - `alcove` — recessed 3-storey Mesa Verde overhang pueblo (`alcove_line`, `alcove_ell`, `alcove_kiva`) with optional cantilevered stilt walk and *gavaksa* frieze.
   - `civic` — 3–4 storey bridgehead / civic-hero cliff compound (`civic_kiva_court`, `civic_chaitya_alcove`, `civic_oct_overlook`) pairing ochre-plastered upper chambers with a Hall-lineage kiva forecourt, rock-cut *chaitya* shrine, or cantilevered 8-sided glazed-ochre platform.
3. **Hollow rooms, furnishing & world-riser mode:**
   - Every `KPUEBLO` cliff cell is drawn hollow (four walls, real T-door and bamboo-lattice window cutouts, open-hatch ceiling slabs, interior ladders) and furnished via `KPUEBLO.furnish` (`WD_FURN`), with `cut: true` peeling back the overhang and front walls cleanly.
   - Supports `cliffDrawn: false` (`o.cliff && o.cliff.drawn === false`) so South Rim region scenes can stand modular cliff-pueblos directly against their own terrain riser.
