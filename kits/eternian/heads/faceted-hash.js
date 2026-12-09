// A hash of everything the faceted generator draws (heads, masks, figures, veils over many seeds and options), run
// with and without the cast heads loaded: the cast style must not move a faceted triangle, and the builds that read
// 42-et-head.js alone (kits/ancients podium, sanctum) must draw what they drew.
//   node kits/eternian/heads/faceted-hash.js [--cast]
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const R = path.resolve(__dirname, '../../..');
eval(fs.readFileSync(path.join(R, 'core/rand/08-core-rand.js'), 'utf8'));
globalThis.TAU = Math.PI * 2;
eval(fs.readFileSync(path.join(R, 'kits/eternian/src/42-et-head.js'), 'utf8'));
const cast = process.argv.includes('--cast');
if (cast) eval(fs.readFileSync(path.join(R, 'kits/eternian/src/42b-et-head-cast.js'), 'utf8'));
const h = crypto.createHash('sha256'), add = G => h.update(Float64Array.from(G.pos)).update(Float64Array.from(G.uv));
const style = cast ? {style: 'faceted'} : {};
for (let s = 0; s < 64; s++) {
  for (const hd of ['step', 'fan', 'ring', 'none']) add(etHeadGeo(etHeadParams(s, Object.assign({headdress: hd}, style))));
  add(etHeadGeo(etHeadParams(s, {eyes: 'open'})));
  add(etHeadGeo(etHeadParams(s, {mask: true, eyes: 'closed'})));
  for (const pose of ['stand', 'seat', 'lintel', 'folded']) add(etFigureGeo(Object.assign({pose, seed: s}, style)));
  add(etVeilGeo({seed: s}));
}
console.log(h.digest('hex'));
