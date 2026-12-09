# settlements/voth: known issues

The source library's own known issues are in `README.md`, "The source library (`src/`) and the first Voth". Started by the
2026-12-07 sweep (`SWEEP-2026-12-07.md`).

- [ ] **The foreign bundle (`foreign.py`) hit FileNotFoundError** when Dalab's own fragments moved to `kits/dalab/src` (3dfc6d2bf).
  Fixed in 68e0c3da3 (`foreign.py` `up`). The rebuilt page then fails verify: the Dalab and Yuni embassies are not drawn, and
  the Arena walk stops at a ledge. The 12-05 pages are still committed, and Voth is left stale on purpose. Any build that reads
  another build's `src/` by path can break the same way (`foreign.py`'s three bundles; Ys's `INPLACE` list).
- [ ] **The city page grew 47 KB on a rebuild with no Voth change** (2026-12-07): `main`'s committed page was already behind its
  sources. Check the page against its sources before reading a diff as your change.
- [ ] **The canton furniture batches are plain meshes with no name**: the as-built probe indexed them as walls and ran out of
  memory until its Voth adapter read `userData.kind` (338f400b1, `claude/longsong-asbuilt`). Name or mark furniture batches.
