# kits/archmen: known issues

- **The web page is vertex colours only.** No `tex/` yet: thatch, laterite, travertine and wood are flat
  palette colours. Adopting the library (sedge thatch, red laterite, travertine, she-oak) is a later pass. Godot is
  textured already: `materials.json` maps the families zero-copy (`srcTex`) onto the lizardmen, islanders, catalog,
  voth-catalog, coyote and talovolci packs (2026-12-14); `green` and `plain` stay palette colours.
- **The culture is added to the tags vocabulary at load** (`src/53z-am-vocab.js`, the tents precedent). Folding
  `archmen` into `core/tags/52-core-tags-vocab.js` rides along with the next all-builds rebuild (`TODO.md`).
- **Round walls are not walk colliders.** The walker passes through hut walls (the yard props are `svNoWalk`).
- **The opening view has no ground source** (`eye` notes "no ground source: register KDRAWN"): the sheet stands
  on the engine's plain ground.
- **No GPU-lane verify yet.** Verified in the cloud on SwiftShader only.
- **No page lays an Archmen village yet**, and the palisade ring `KHAMLET.archmen` gives a village (about one in four) is
  data only: no drawer for the ring yet.
- **The compound courts are not room records**, so the as-built read-back counts 15 doors opening onto unclaimed space (not gated).
