/* Node preload: show the catalog's own tests the staged outlaw culture as if it sat in kits/catalog/ (2026-12-14, W5 of
   core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md). Nothing on disk moves: a listing of kits/catalog gains
   krator-master-furniture-outlaw.js, and reading that path reads the staged file beside this one.
     node -r ./core/camp/outlaws/staged/stage-preload.js kits/catalog/tests/test-form.js
     node -r ./core/camp/outlaws/staged/stage-preload.js kits/catalog/tests/test-segments.js
     node -r ./core/camp/outlaws/staged/stage-preload.js kits/catalog/tests/test-open-lathes.js
     node -r ./core/camp/outlaws/staged/stage-preload.js core/catalog/test-hangings.js
   Delete this file when the culture moves into kits/catalog/ at the rebuild (TODO.md, "Ride along"). */
'use strict';
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..', '..');
const CAT = path.normalize(path.join(ROOT, 'kits', 'catalog'));
const NAME = 'krator-master-furniture-outlaw.js';
const LIVE = path.join(CAT, NAME), STAGED = path.join(__dirname, NAME);
const same = (a, b) => typeof a === 'string' && path.normalize(path.resolve(a)).toLowerCase() === b.toLowerCase();
const rd = fs.readdirSync, rf = fs.readFileSync, ex = fs.existsSync, st = fs.statSync;
fs.readdirSync = function (p, o) {
  const r = rd.apply(fs, arguments);
  if (same(p, CAT) && Array.isArray(r) && !r.some(e => (typeof e === 'string' ? e : e.name) === NAME)) {
    if (o && typeof o === 'object' && o.withFileTypes) { const d = rd.call(fs, __dirname, { withFileTypes: true }).find(e => e.name === NAME); if (d) r.push(d); }
    else r.push(NAME);
  }
  return r;
};
fs.readFileSync = function (p) { const a = Array.from(arguments); if (same(p, LIVE)) a[0] = STAGED; return rf.apply(fs, a); };
fs.existsSync = function (p) { return same(p, LIVE) ? true : ex.apply(fs, arguments); };
fs.statSync = function (p) { const a = Array.from(arguments); if (same(p, LIVE)) a[0] = STAGED; return st.apply(fs, a); };
if (!ex.call(fs, STAGED)) throw new Error('stage-preload: no staged file at ' + STAGED);
