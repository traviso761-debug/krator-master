// ================================================================= EASTERN HIGHLANDS — streaming biome adapter (biomes/ehighlands)
// [G data] Adapts EHIGH (biomes/ehighlands/src/50..70) to core/world's streaming flora contract
// { SPECIES, PASSES, zones, make, grow }.
var EHIGH_WORLD = (function(){'use strict';
const EH = typeof EHIGH !== 'undefined' && EHIGH.make && EHIGH.grow ? EHIGH : null;
const SP = EH ? EH.SPECIES.slice(0, 11) : [];
function groveMask(x, z){
  if (typeof BIO !== 'undefined' && BIO.standAt) return BIO.standAt(x, z, 1100) / 1100;
  return KRAND.unit(KRAND.hash(Math.floor(x / 550), Math.floor(z / 550), 67));
}
function zones(x, z, y){
  const sl = typeof WORLD !== 'undefined' && WORLD.slope ? WORLD.slope(x, z) : 0;
  const wet = typeof WORLD !== 'undefined' && WORLD.FIELDS && WORLD.FIELDS.wet ? WORLD.FIELDS.wet(x, z) : 0.35;
  const wd = typeof WORLD !== 'undefined' && WORLD.waterDist ? WORLD.waterDist(x, z) : 120;
  const grove = groveMask(x, z);
  const live = sl < 0.75 && y < 4800;
  const cold = Math.max(0, Math.min(1, (y - 1800) / 3200));
  const bog = live && wd < 45 && sl < 0.22;
  const cloud = live && y < 2850 && wet > 0.44 && sl < 0.45 && grove > 0.34;
  const gully = live && sl > 0.22 && sl < 0.56 && wet > 0.28 && cold < 0.72;
  const scree = live && cold > 0.52 && sl > 0.24;
  const dry = live && !cloud && !bog && sl < 0.48 && wet < 0.40 && cold < 0.65;
  const fell = live && !cloud && !bog && !scree && cold >= 0.42;
  const puna = live && !cloud && !bog && !scree && !fell;
  return {sl, wet, wd, grove, live, cold, bog, cloud, gully, scree, dry, fell, puna, y};
}
const PASSES = [
  /* Poured cushions & woolbacks across high fell, puna & tor feet */
  {sp: 0, cell: 34, accept: Z => Z.fell ? 0.55 : (Z.puna ? 0.28 : 0), opt: {pad: 3, patch: 0.55, patchScale: 520}},
  {sp: 1, cell: 28, accept: Z => Z.scree ? 0.50 : (Z.fell ? 0.30 : 0), opt: {pad: 2.5, patch: 0.6, patchScale: 480}},
  /* Ragbark groves in sheltered gullies & leeward slopes */
  {sp: 4, cell: 24, accept: Z => Z.gully ? 0.68 : 0, opt: {pad: 3.5, patch: 0.48, patchScale: 420}},
  /* Vigil spikes, thorn cushions & hoar cereus on sunward puna slopes */
  {sp: 3, cell: 38, accept: Z => Z.dry && Z.grove > 0.32 ? 0.62 : (Z.puna ? 0.14 : 0), opt: {pad: 5, patch: 0.58, patchScale: 680}},
  {sp: 2, cell: 26, accept: Z => Z.dry ? 0.52 : (Z.puna ? 0.16 : 0), opt: {pad: 2.5, patch: 0.52, patchScale: 450}},
  {sp: 6, cell: 40, accept: Z => Z.dry && Z.sl > 0.18 ? 0.40 : 0, opt: {pad: 3.5, patch: 0.6, patchScale: 540}},
  /* Glass towers on upper fell & scree */
  {sp: 5, cell: 30, accept: Z => Z.scree || Z.fell ? 0.48 : 0, opt: {pad: 2.5, patch: 0.6, patchScale: 500}},
  /* Wet-face cloud forest & subalpine belt along eastern & warm saddles */
  {sp: 7, cell: 26, accept: Z => Z.cloud ? 0.72 : 0, opt: {pad: 4, patch: 0.46, patchScale: 520}},
  {sp: 8, cell: 20, accept: Z => Z.cloud && Z.wet > 0.48 ? 0.65 : 0, opt: {pad: 2.5, patch: 0.5, patchScale: 380}},
  {sp: 9, cell: 22, accept: Z => Z.live && Z.cold > 0.32 && Z.cold < 0.65 && Z.wet > 0.42 ? 0.54 : 0, opt: {pad: 3, patch: 0.5, patchScale: 480}},
  {sp: 10, cell: 28, accept: Z => Z.live && Z.y < 3100 && Z.wet > 0.40 ? 0.48 : 0, opt: {pad: 3.5, patch: 0.48, patchScale: 520}}
];
if (typeof WORLD !== 'undefined' && WORLD.kitW){
  const origKW = WORLD.kitW;
  WORLD.kitW = (k, x, z) => k === 0 ? Math.max(0.85, origKW(k, x, z)) : origKW(k, x, z);
}
return {
  name: 'ehigh',
  SPECIES: SP,
  PASSES: PASSES,
  zones: zones,
  buildFloor: null,
  make: (sp, x, y, z) => EH ? EH.make(sp, x, y, z) : null,
  grow: (T, lv) => EH ? EH.grow(T, lv) : null
};
})();
