# settlements/theodiga: known issues

The pages are built by `kits/ancients` (`--target theodiga`, `--target theodiga-today`); their running notes are in
`kits/ancients/KNOWN_ISSUES.md`. Started by the 2026-12-07 sweep (`SWEEP-2026-12-07.md`).

- [ ] **The dam's plans disagree**: the generated `TH_ARC_PROGRAM` against the drawn dam. Open; it needs a redesign of the
  generated program, proposed as its own session (the arcologies session, `claude/asbuilt-arcologies-f98e9e`).
- [ ] **Theodiga today: the scrap houses' interiors were planned inside solid battered blocks**, the door leaf stood on the face:
  the XAK bundle was built without hollow walls. `kits/ancients/build.py` `th_xak()` asks `hollow=True` on the arcologies branch,
  not on `main` yet.
- [ ] **The plates' storeys are cut off for want of stairs** (`kits/ancients/KNOWN_ISSUES.md`, "As built"): Theodiga is on the plates.
