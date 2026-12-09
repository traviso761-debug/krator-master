# Arckibuz (the desert arcology; Eidolon reuses it), as built: review (2026-12-07)

`tools/asbuilt` (adapter `ancients`) on `kits/ancients/dist/arckibuz.html` (origin/main 9280ab8dd): every interiors site the
page plans (`AIK.sites[].plan`: the Ancients kit's types with `kits/ancients-interiors` rooms, 8zz-interiors.js), three
arcologies of six blocks each (`arckibuz.<site>.<block>`: the pit, the community ring, three housing blocks, the dormant
block). Site 1 is a ruin (its partitions broken, its rooms unfurnished); sites 0 and 3 are intact. Eidolon is built on the same
target and was not run separately. `FINDINGS.md` lists every finding; `<unit>/NN-y<level>.png` are the sheets. Nothing in the
build was changed.

The run: page ready in 8 s, no page errors (with the texture packs pulled: in a skip-smudge checkout they are LFS pointers and
the page reports `Unexpected identifier 'https'`); 18 units, 1,278 rooms, 6,277 pieces (7.4 a room over the intact sites);
250,000 triangles indexed; 8,223 findings, nearly all unclaimed volume and headroom (sections 3 and 4).

An intact building's partition doorways each hold a shut leaf (8zo-anc-open.js `anLeaf`, the kit's items `anLeaf` and
`anLeafG`). The tool reads those as doors, not walls; read as walls they gave 640 false "not opened" findings in the first run.

## 1. In the ruin, a broken partition's stub closes its doorway (72 "not opened"): real, small

Of 72 doorways not cut, 66 are in site 1, the ruin (`arckibuz.1.*`: the pit 16, the community ring 16, the housing blocks 29,
the dormant block 5), 0.06 m from the door line. A partition the ruin breaks is drawn as a stub of the height the plan leaves
(8zz-interiors.js, `interiorPass`: `aikPolyWall(partN, Object.assign({}, W, {door: null}), W.stub)`), and the copy drops the
door, so the stub runs straight across its doorway. Where the stub stands over a metre, the room behind it is walled in. Keep
`W.door` on the stub (the gap cut, the lintel left out) unless a sealed doorway is the ruin's intent.

## 2. Ways out that meet a wall (25 "into a wall")

- The dormant block's ground-storey bays (`akb.pe.s1.b6` to `b11`, each site): the street door runs into the block's face 0.3 m
  beyond. These are the bays' only doors.
- The community ring's bastion rooms (`akb.bast.ne1.r3`, `sw1.r2`, each site): the door to the corridor meets a wall 0.15 m
  beyond.

## 3. Headroom: the records are 0.8 to 2.15 m shorter than the kit's storeys (1,167 "taller")

Every room in the pit and the housing blocks: the record's top 4.8 under a drawn ceiling at 6.85 (+2.05 m), the housing
+1.55, the community +2.15. The kit's storey pitch and the interior plan's storey height disagree. Harmless for walking;
a light or a hanging piece hung from the record's top floats 1.5 to 2 m under the ceiling.

## 4. The pit's floors are enclosed and unplanned (6,466 "unclaimed")

782,000 m² over the planes; the largest are the pit floors of each arcology, 6,300 to 6,900 m² a plane (x 121 by 113 m) under
the decks above, claimed by no room apart from the stores hall at its edge. If the pit is meant as open ground under the
arcology, nothing is wrong; if it is to be walked as rooms, it has none.

## 5. Minor

- **106 ways out "onto unclaimed"**: the pit's crop bays and stores hall open onto the unplanned pit (section 4).
- **366 "shell inside"**: the kit's columns and machinery standing in the halls.
- **The community ring's corridor** (`akb.comm.ring0.corr`, y 38.4): its drawn floor is 2.25 m below the record, and the ring
  above it (`ring1.corr`, y 45.6) has no floor drawn within 5.4 m (each site).
