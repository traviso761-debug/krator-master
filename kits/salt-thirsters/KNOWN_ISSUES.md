# Salt-Thirsters kit: known issues

- [ ] The web page is vertex colours only: no `tex/` yet (silt mud, sacking, Ancient concrete, kershef, canvas, cart planks are in the
      Iziz desert and Vernacular packs; PLAN.md section 8). Pull the sets with `git lfs pull --include` and pack. Godot is textured
      already: `materials.json` maps every family zero-copy (`srcTex`) onto the sibling bands', caravan, coyote and desert packs (2026-12-14).
- [ ] The HQ is not composed on the sheet: the culvert is drawn as its shell and the chamber pieces apart. A host lays the bays
      (`sth-culvert-*`, frame bay) along the quarters and each chamber piece with `o.inShell` at its chamber (`KCAMP.saltThirsters.hq`'s
      slots and `STHFIX.CULVERT`); no page does it yet, nor the HQ on its scarp ground.
- [ ] The culvert's chambers other than the court have no planned rooms (the stores, cistern, cells and forge are furnished by the
      drawer, not kits/interiors).
- [ ] The pen and the cells draw no animals and no captives (the fauna and character kits place them).
- [ ] The sub-camps are pitched by `KCAMP.saltThirsters.sub` on flat ground; on the map a host calls `KCAMP.outlawCamp` with the row,
      its road and the ground. Their tent keys are boxes until a host maps them to these shacks.
- [x] Godot: the kit is in `tools/modhouse/captured.json` (its row still carries its own `spec`; `kit_pack.py` lists the id now,
      so the row could drop it).
- [ ] `kit_pack.py --audit-floating salt-thirsters` reports sthf-gate and sthf-culvert HIGH (0.37 m, iron and hide): the wicket on
      the gate's door leaf. Godot spawns the leaf as a door, so the static audit sees the wicket alone; not a fault, but the
      audit has no way to say so yet (2026-12-15).
