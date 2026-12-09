// The faceted head generator's output as OBJ files, for the MPFB head study (HEADS.md): the comparison renders read
// the kit's own heads beside the prototype's. Runs the [G data] fragment in place (no three.js).
//   node kits/eternian/heads/dump_et_head.js <out dir>
// Writes et-head-<seed>.obj (no headdress), et-head-<seed>-step.obj (the stepped crown alone) and counts.json.
const fs = require('fs'), path = require('path');
const R = path.resolve(__dirname, '../../..'), OUT = process.argv[2] || path.join(__dirname, 'proto');
fs.mkdirSync(OUT, {recursive: true});
eval(fs.readFileSync(path.join(R, 'core/rand/08-core-rand.js'), 'utf8'));
globalThis.TAU = Math.PI * 2;
eval(fs.readFileSync(path.join(R, 'kits/eternian/src/42-et-head.js'), 'utf8'));
function obj(pos, name) {   /* the kit's frame (y up, face +z) as written: the reader turns it to Blender's */
  const L = ['o ' + name];
  for (let i = 0; i < pos.length; i += 3) L.push('v ' + pos[i].toFixed(5) + ' ' + pos[i + 1].toFixed(5) + ' ' + pos[i + 2].toFixed(5));
  for (let t = 0; t < pos.length / 9; t++) L.push('f ' + (t * 3 + 1) + ' ' + (t * 3 + 2) + ' ' + (t * 3 + 3));
  return L.join('\n') + '\n';
}
const counts = {};
for (const seed of [7, 21, 1234]) {
  const bare = etHeadGeo(etHeadParams(seed, {headdress: 'none'})), step = etHeadGeo(etHeadParams(seed, {headdress: 'step'}));
  fs.writeFileSync(path.join(OUT, 'et-head-' + seed + '.obj'), obj(bare.pos, 'et_head_' + seed));
  fs.writeFileSync(path.join(OUT, 'et-head-' + seed + '-step.obj'), obj(step.pos.slice(bare.pos.length), 'et_step_' + seed));
  counts[seed] = {head: bare.pos.length / 9, withStep: step.pos.length / 9};
}
fs.writeFileSync(path.join(OUT, 'counts.json'), JSON.stringify(counts, null, 1) + '\n');
console.log(JSON.stringify(counts));
