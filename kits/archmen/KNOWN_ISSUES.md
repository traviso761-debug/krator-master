# kits/archmen: known issues

- **Vertex colours only.** No `materials.json` or `tex/` yet: thatch, laterite, travertine and wood are flat
  palette colours. Adopting the library (sedge thatch, red laterite, travertine, she-oak) is a later pass.
- **The culture is added to the tags vocabulary at load** (`src/53z-am-vocab.js`, the tents precedent). Folding
  `archmen` into `core/tags/52-core-tags-vocab.js` rides along with the next all-builds rebuild (`TODO.md`).
- **Round walls are not walk colliders.** The walker passes through hut walls (the yard props are `svNoWalk`).
- **The opening view has no ground source** (`eye` notes "no ground source: register KDRAWN"): the sheet stands
  on the engine's plain ground.
- **No GPU-lane verify yet.** Verified in the cloud on SwiftShader only.
