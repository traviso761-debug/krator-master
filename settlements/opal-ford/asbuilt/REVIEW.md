# Ōpal-Phōrḍ (the Iridescent Order's house), as built: review (2026-12-07)

`tools/asbuilt` (adapter `opal-ford`) on `settlements/opal-ford/dist/opal-ford.html` (origin/main dfee8f43c, the page last
rebuilt in 68e0c3da3). **The page could not be read: it fails as it loads.** Nothing in the build was changed.

## The page throws `require is not defined`, and the town's interiors are never made

`kits/qiblai/src/89q6a-qb-mod-record.js` line 12:

    const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');

Where the page has no `KMODHOUSE` the fragment falls back to node's `require`, which a browser does not have, so the script
stops there. Opal Ford's page is Xanadu's (`settlements/xanadu/build.py --kit`), and that build adds core/modhouse
(`10-core-modhouse.js` and its host) only to the `scrap` and `modular` targets (`TARGET_FILES`, build.py lines 162-175).
Opal Ford takes `kits/qiblai/src` whole (kit.json `externalDirs`) but not core/modhouse, so on its page the fragment throws.
Every later script that needs what came after it is missing too: `OF_IX` (targets/town/90s-of-interiors.js) is never defined,
so the town's buildings cannot be walked into, and this tool has nothing to read.

Fix either side:
- the fragment: guard it like the rest of the page's code (`typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : (typeof require
  === 'function' ? require(...) : null)`) and skip the modular record when it is null; or
- the build: give core/modhouse to every page that takes `kits/qiblai/src` (Opal Ford's kit.json, and the others below).

Then rebuild Opal Ford, run `verify.py --assert`, and rerun this tool (`--adapter opal-ford`).

**Check the other pages that take `kits/qiblai/src`** (kit.json `externalDirs`): Qiblai's city, Lightwall, and any Order
house on the Qiblai kit. Each one built since 89q6a arrived (9280ab8dd) without core/modhouse will fail the same way. This
page's verify run should have caught a page error at load: check why it did not.
