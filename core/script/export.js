/* core/script/export.js: the Eternian signs as plain outlines, for Godot and any engine without an SVG parser.

     node core/script/export.js           write core/script/eternian-signs.json
     node core/script/export.js --check   exit 1 if it is behind core/script/30-script-eternian.js

   Each sign's brush form is a set of closed polygons (the strokes' outlines, which the brush makes as straight segments), in the
   sign's 40 x 40 cell, y down. A frame's polygons are its own strokes; its `box` [x, y, scale] is where the sign inside goes. */
'use strict';
const fs = require('fs'), path = require('path');
const E = require('./30-script-eternian.js');
const OUT = path.join(__dirname, 'eternian-signs.json');
const polys = d => d.split('Z').filter(s => s.trim()).map(s => s.replace(/^M/, '').split('L').map(p => p.trim().split(/\s+/).map(Number)));
function build() {
  const signs = {};
  Object.keys(E.SIGNS).forEach(k => {
    const S = E.SIGNS[k];
    signs[k] = { en: S.en, c: S.c, k: S.k, g: S.g || null, polys: polys(E.signOps(k, '')[0].d) };
  });
  const frames = {};
  Object.keys(E.FRAMES).forEach(f => {
    const F = E.FRAMES[f];
    frames[f] = { en: F.en, read: F.read, ink: F.ink, box: F.box, over: !!F.over,
      polys: polys(F.br.map(([kind, a]) => E.stroke(kind, a, 3.2)).join('')) };
  });
  return JSON.stringify({ about: 'core/script/export.js from the Tongues of Krator chart: do not edit', cell: 40, signs, frames }, null, 0);
}
if (require.main === module) {
  const j = build();
  if (process.argv.includes('--check')) {
    const cur = fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '';
    if (cur !== j) { console.log('core/script/eternian-signs.json is behind: node core/script/export.js'); process.exit(1); }
    console.log('core/script/eternian-signs.json is current');
  } else { fs.writeFileSync(OUT, j); console.log('wrote core/script/eternian-signs.json (' + j.length + ' bytes)'); }
}
module.exports = { build };
