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
- [ ] Godot: the kit is not in `tools/modhouse/captured.json` yet (S5).
