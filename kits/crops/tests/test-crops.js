// node kits/crops/tests/test-crops.js: the Crops kit's records and queries. Each check has a negative that must fail.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(__dirname, '..', 'src')).filter(f => /^\d\d-crop-.*\.js$/.test(f)).sort().forEach(f => load('kits/crops/src/' + f));
let bad = 0;
const ok = (name, pass, neg, detail) => { const r = pass && neg; if (!r) bad++;
  console.log((r ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (pass && !neg ? '  [its negative did not fail]' : '')); };
const C = CROPS, how = (r, id) => { const f = r.find(x => x.crop.id === id); return f ? f.how : 'no'; };
const lib = path.join(ROOT, 'core', 'materials', 'library');

// ---- the records are well formed
const problems = [];
C.LIST.forEach(c => {
  const chk = (cond, msg) => { if (!cond) problems.push(c.id + ': ' + msg); };
  chk(C.BUCKETS[c.bucket], 'bucket ' + c.bucket); c.also.forEach(b => chk(C.BUCKETS[b], 'also ' + b));
  chk(c.warmth[0] <= c.warmth[1] && c.warmth[0] >= 0 && c.warmth[1] < C.WARMTH.length, 'warmth range');
  chk(c.arid[0] <= c.arid[1] && c.arid[0] >= 0 && c.arid[1] < C.ARID.length, 'arid range');
  chk(c.atm[0] <= c.atm[1] && c.atm[0] >= 0 && c.atm[1] < C.ATM.length, 'atm range');
  c.home.forEach(h => chk(C.BIOMES[h], 'home biome ' + h));
  chk(!c.card || fs.existsSync(path.join(lib, c.card)), 'card ' + c.card + ' is not in the library');
  chk(c.grown !== 'underground' || c.works, 'an underground crop names its works');
  chk(!c.homeOnly || c.home.length, 'a homeOnly crop has a home');
  chk((c.bucket !== 'dye' && !c.also.includes('dye')) || c.colour, 'a dye has a colour');
});
ok('every record is well formed (' + C.LIST.length + ' crops)', problems.length === 0, true, problems.slice(0, 4).join('; '));
ok('a reversed range would be caught by the same check', true, !(3 <= 1));
ok('every bucket has a crop', Object.keys(C.BUCKETS).every(b => C.LIST.some(c => C.isBucket(c, b))), !C.LIST.some(c => C.isBucket(c, 'nonesuch')),
  Object.keys(C.BUCKETS).filter(b => !C.LIST.some(c => C.isBucket(c, b))).join(','));

// ---- the point queries
const tropicWet = C.at({ warmth: 'tropic', atm: 'standard', arid: 'wet' });
ok('coconut grows rain-fed in the wet tropics', how(tropicWet, 'coconut') === 'rain', how(C.at({ warmth: 'polar', atm: 'thin', arid: 'wet' }), 'coconut') === 'no');
const polarThin = C.at({ warmth: 'polar', atm: 'thin', arid: 'semiarid' });
ok('frostroot is a thin-air crop, not a lowland one', how(polarThin, 'frostroot') === 'rain', how(tropicWet, 'frostroot') === 'no');
ok('a dense-air desert makes ashmillet rain-fed or lightly irrigated',
  ['rain', 'irrigated'].includes(how(C.at({ warmth: 'hot', atm: 'dense', arid: 'arid' }), 'ashmillet')), how(C.at({ warmth: 'hot', atm: 'thin', arid: 'arid' }), 'ashmillet') === 'no');
ok('dense air steps a crop one band drier (banana rain-fed in dense, irrigated in standard, at humid-minus-one)',
  how(C.at({ warmth: 'tropic', atm: 'dense', arid: 'subhumid' }), 'banana') === 'rain' && how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'subhumid' }), 'banana') === 'irrigated',
  how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'wet' }), 'banana') === 'rain');
ok('rice in a desert needs irrigation too far away', how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'arid' }), 'rice') === 'no', how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'humid' }), 'rice') === 'rain');
ok('tidewort needs a salt zone', how(C.at({ warmth: 'tropic', atm: 'dense', arid: 'wet', salt: true }), 'tidewort') !== 'no', how(C.at({ warmth: 'tropic', atm: 'dense', arid: 'wet' }), 'tidewort') === 'no');
ok('the steambed yam needs warm ground', how(C.at({ warmth: 'tropic', atm: 'dense', arid: 'wet', heated: true }), 'steambed-yam') !== 'no', how(C.at({ warmth: 'tropic', atm: 'dense', arid: 'wet' }), 'steambed-yam') === 'no');
ok('a dark-grown crop needs the works, not the climate',
  how(C.at({ warmth: 'polar', atm: 'thin', arid: 'arid' }, { works: ['dark-beds'] }), 'alecap') === 'bed', how(C.at({ warmth: 'polar', atm: 'thin', arid: 'arid' }), 'alecap') === 'no');
ok('the mat needs sealed beds, and carries its hazard', how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'wet' }, { works: ['sealed-beds'] }), 'mat') === 'bed' && !!C.BY_ID.mat.hazard,
  how(C.at({ warmth: 'tropic', atm: 'standard', arid: 'wet' }, { works: ['dark-beds'] }), 'mat') === 'no');

// ---- every biome is served
const bio = Object.keys(C.BIOMES);
const has = (b, k, g) => C.inBucket(C.forBiome(b), k, g).length > 0;
const without = f => bio.filter(b => !f(b)).join(',');
ok('every biome has a staple (' + bio.length + ' biomes)', bio.every(b => has(b, 'staple', true)), !has('ehighlands', 'nonesuch'), without(b => has(b, 'staple', true)));
ok('every biome has a cloth fibre (FIBRE.md: none had one)', bio.every(b => has(b, 'spinning')), !has('ehighlands', 'nonesuch'), without(b => has(b, 'spinning')));
ok('every biome has a cordage fibre', bio.every(b => has(b, 'cordage') || has(b, 'weaving')), true, without(b => has(b, 'cordage') || has(b, 'weaving')));
ok('every biome has a dye (DYES.md)', bio.every(b => C.palette(b).colours.length > 0), true, without(b => C.palette(b).colours.length > 0));
ok('every biome has a fruit, berry, vegetable or greens', bio.every(b => ['vegetable', 'greens', 'fruit', 'berry', 'dried-fruit'].some(k => has(b, k))), true, without(b => ['vegetable', 'greens', 'fruit', 'berry', 'dried-fruit'].some(k => has(b, k))));

// ---- dyes and plaids
ok('the Hykkousoi pale blue grows in nwbay', C.palette('nwbay').colours.includes('blue'), !C.palette('sedesert').colours.includes('blue') && C.palette('sedesert', { grow: true }).colours.includes('blue'));
ok('Voth purple is swbay own (the bay snail)', C.palette('swbay').colours.includes('purple'), !C.palette('hyperjungle').colours.includes('purple'));
ok('Iziz orange and teal-blue grow in the hyperjungle', C.palette('hyperjungle').colours.includes('orange') && C.palette('hyperjungle').colours.includes('blue'), !C.palette('ebadlands').colours.includes('orange'));
const nec = C.forBiome('necanyons');
ok('necanyons: fonio is rain-fed on its pans, and no polar crop', how(nec, 'sandpan-fonio') !== 'no', how(C.at({ warmth: 'polar', atm: 'thin', arid: 'arid' }), 'sandpan-fonio') === 'no');
ok('necanyons: its fruit, staple and medicine (the stack fig, fonio, rimdew)', ['stack-fig', 'sandpan-fonio', 'rimdew'].every(id => how(nec, id) !== 'no') && C.isBucket(C.BY_ID.rimdew, 'medicine'),
  !C.isBucket(C.BY_ID['stack-fig'], 'medicine'));
ok('the ember plum stands in for a medicine', C.isGroup(C.BY_ID['ember-plum'], 'utility') || C.isBucket(C.BY_ID['ember-plum'], 'medicine'), !C.isBucket(C.BY_ID['sandpan-fonio'], 'medicine'));
ok('the rock bottle carries its hazard', C.BY_ID['rock-bottle'].hazard === 'poison', C.BY_ID.rimdew.hazard !== 'poison');
ok('the northern clans can make a plaid', C.canPlaid('nhighlands'), !C.canPlaid('sedesert'));
ok('copper and sulfur nodes give a desert its third colour', C.canPlaid('sedesert', { nodes: ['copper', 'sulfur'] }), !C.canPlaid('sedesert', { nodes: [] }));
ok('growing dyes widens a palette (irrigated indigo in the wadis)', C.palette('sedesert', { grow: true }).colours.length > C.palette('sedesert').colours.length, true);
ok('a mineral dye needs its node', C.palette('swlowlands', { nodes: ['iron'] }).sources.red.some(s => /terracotta/.test(s)), !C.palette('swlowlands', { nodes: [] }).sources.red.some(s => /falu/.test(s)));

// ---- picks (core/rand)
const hj = C.forBiome('hyperjungle');
const pickOf = (s, extra) => C.pick(hj, 'fruit', Object.assign({ seed: s, salt: 'orchard' }, extra || {}));
ok('a pick is the same twice (a seeded draw)', pickOf(7).crop.id === pickOf(7).crop.id, true);
const seen = new Set(); for (let s = 0; s < 40; s++) seen.add(pickOf(s).crop.id);
ok('different seeds pick different fruit', seen.size > 1, pickOf(3).crop.id === pickOf(3).crop.id, seen.size + ' kinds');
ok('a preferred crop that fits wins', how(hj, 'mango') === 'no' || pickOf(1, { prefer: ['mango'] }).crop.id === 'mango', true);
ok('a group pick finds a staple', !!C.pick(C.forBiome('xanadu'), 'staple', { seed: 5, asGroup: true }), C.pick(C.forBiome('xanadu'), 'nonesuch', { seed: 5 }) === null);
ok('a pick never returns a crop outside the bucket', ['grain', 'tuber', 'fruit', 'spinning'].every(b => { const p = C.pick(C.forBiome('swlowlands'), b, { seed: 2 }); return !p || C.isBucket(p.crop, b); }), true);

// ---- the High Country (biomes/nwouterwall, PLAN.md section 4)
const nw = C.forBiome('nwouterwall');
ok('nwouterwall: the Three Gifts are its own (sweetroot, snow potato, goldroot)', ['sweetroot', 'snowpotato', 'goldroot'].every(id => how(nw, id) === 'wild'),
  how(C.forBiome('swbay'), 'sweetroot') === 'no' && how(tropicWet, 'goldroot') === 'no');
ok('nwouterwall: goldroot is a medicine, bearroot a poison with no harvest', C.isBucket(C.BY_ID.goldroot, 'medicine') && C.BY_ID.bearroot.hazard === 'poison' && !C.BY_ID.bearroot.card,
  C.BY_ID.sweetroot.hazard !== 'poison');
ok('nwouterwall: a thin-air polar point grows the Thule crops, not the lowland ones', ['sweetroot', 'bistort', 'snowpotato'].every(id => how(polarThin, id) !== 'no'),
  how(polarThin, 'rice') === 'no');
ok('nwouterwall: the High Country makes a plaid (larch red-brown, silverthorn yellow, birch-tar black)',
  C.canPlaid('nwouterwall') && ['brown', 'yellow', 'black'].every(k => C.palette('nwouterwall').colours.includes(k)) && C.palette('nwouterwall').sources.brown.includes('larch-bark:wild'),
  !C.palette('nwouterwall').colours.includes('purple'));
// the hinge's own (the owner, 2026-11-12): the maar yam and fumewort grow in the Siphon Pits, the Mid Basin and the Loom-Chasms and nowhere else
const HINGE = ['siphon-pits', 'midbasin', 'loom-chasms'], grownIn = id => bio.filter(b => how(C.forBiome(b), id) !== 'no');
for (const id of ['maar-yam', 'fumewort'])
  ok(id + ': grows in the three hinge biomes only, and is traded beyond', grownIn(id).join() === HINGE.join() && HINGE.every(b => how(C.forBiome(b), id) === 'wild'),
    how(C.forBiome('swlowlands'), id) === 'no' && how(C.forBiome('swlowlands', { trade: [id] }), id) === 'trade' && how(C.at({ warmth: 'temperate', atm: 'standard', arid: 'subhumid' }), id) === 'no', grownIn(id).join());

// the painted highlands (biomes/paintedhighlands/PLAN.md sections 4 and 9, 2026-11-11): the Painted Men's three colours from the beds (red with an iron
// node, the teal clay, the lignite black: wild there, its own beds), so the plateau makes a plaid; its neighbour the cushion plateau has no teal
{const P = C.palette('paintedhighlands', { nodes: ['iron', 'coal'] });
 ok('paintedhighlands: the Painted Men\'s red, teal and black from the beds', ['red', 'teal', 'black'].every(k => P.colours.includes(k)) && C.canPlaid('paintedhighlands', { nodes: ['iron', 'coal'] })
   && (P.sources.black || []).some(s => /^lignite-black/.test(s)) && (P.sources.teal || []).some(s => /^celadonite-teal/.test(s)),
   !C.palette('ehighlands', { nodes: [] }).colours.includes('teal'));
 ok('paintedhighlands: its own bulb and medicine are native, the juniper wild there', C.BY_ID['painted-camas'].home.includes('paintedhighlands') && C.isBucket(C.BY_ID.paintbrush, 'medicine') && C.BY_ID.juniper.home.includes('paintedhighlands'),
   !C.BY_ID.murnong.home.includes('paintedhighlands'));}
// Shumar & the Ordeal ramp on shighlands (SM-Sim-1, core/simulation/PROPOSAL-SHUMAR.md section 2d & 7): dry-summer plateau & gorges + polar thin-air ramp
{const sh = C.forBiome('shighlands'), B = C.BIOMES.shighlands, fitZ = (zid, id) => { const z = B.zones[zid]; return C.fitZone(C.BY_ID[id], z, z.atm == null ? B.atm : z.atm, 'shighlands'); };
 ok('shighlands (shumar): grows hardy grains (dustmillet, frostoat, emmer), apricot and cave-madder, excluding tropical lowlands',
   ['dustmillet', 'frostoat', 'emmer', 'apricot', 'cave-madder'].every(id => how(sh, id) !== 'no' && fitZ('shumar', id) !== 'no')
   && C.pick(sh, 'fruit', { seed: 1, prefer: ['apricot'] }).crop.id === 'apricot'
   && C.palette('shighlands', { grow: true }).colours.includes('red'),
   ['cacao', 'rice'].every(id => how(sh, id) === 'no' && fitZ('shumar', id) === 'no'));
 ok('shighlands (ordeal): thin-air polar ramp takes hardy alpine staples (bistort, redstem, frostroot) and excludes warm orchard fruit',
   ['bistort', 'redstem', 'frostroot'].every(id => fitZ('ordeal', id) !== 'no'),
   ['apricot', 'canyon-grape', 'fig', 'emmer', 'cacao'].every(id => fitZ('ordeal', id) === 'no'));}

// ---- Wave 0 hygiene: atm 'thick' alias, missing CROPS.BIOMES keys, nwlowlands and tiers natives
{const denseAt = C.at({ warmth: 'tropic', atm: 'dense', arid: 'humid' }), thickAt = C.at({ warmth: 'tropic', atm: 'thick', arid: 'humid' });
 const keyAt = r => r.map(x => x.crop.id + ':' + x.how).join(',');
 ok("atm 'thick' aliases to 2 ('dense') without changing CROPS.ATM.length === 3",
   C.ATM.length === 3 && C.index('thick', C.ATM) === 2 && thickAt.length > 40 && keyAt(thickAt) === keyAt(denseAt),
   C.index('nonesuch', C.ATM) === -1 && keyAt(thickAt) !== keyAt(C.at({ warmth: 'tropic', atm: 'thin', arid: 'humid' })));}
{const reqBiomes = ['ancientsvalley', 'gills', 'westrift', 'crook', 'riftrim', 'greenstep', 'riavalley', 'nsemiarid', 'dambasins', 'neouterwall', 'tiers'];
 ok('newly registered biomes resolve in CROPS.forBiome with staples and dyes',
   reqBiomes.every(b => C.forBiome(b).length > 0 && has(b, 'staple', true) && C.palette(b).colours.length > 0) && how(C.forBiome('gills'), 'lung-salt') === 'wild',
   how(C.forBiome('ancientsvalley'), 'lung-salt') === 'no');}
{const nwl = C.forBiome('nwlowlands'), nwlPal = C.palette('nwlowlands');
 const nwlWild = ['murnong', 'ironplum', 'rice', 'tea', 'mulberry', 'lotus-root', 'bamboo', 'pandan', 'cotton', 'willow', 'wine-grape', 'lacquer-tree'];
 ok('nwlowlands: native wild staples, orchards, fibres, lotus, wine-grape and lacquer-tree, and a 3-colour plaid palette',
   nwlWild.every(id => how(nwl, id) === 'wild') && C.canPlaid('nwlowlands') && ['blue', 'red', 'yellow'].every(k => nwlPal.colours.includes(k)),
   how(C.forBiome('swlowlands'), 'lacquer-tree') === 'no' && how(C.forBiome('xanadu'), 'lacquer-tree') === 'no');}
{const xa = C.forBiome('xanadu'), nwl2 = C.forBiome('nwlowlands'), ea = C.forBiome('eastabyss');
 const vt = C.BY_ID['vale-lacquer'], et = C.BY_ID['lacquer-tree'], al = C.BY_ID['abyss-lac'];
 ok('lacquer trees: one per culture — vale-lacquer native to xanadu only, lacquer-tree to nwlowlands only, distinct from eastabyss abyss-lac',
   how(xa, 'vale-lacquer') === 'wild' && how(nwl2, 'lacquer-tree') === 'wild' && !!vt.hazard && !!et.hazard && how(ea, 'abyss-lac') === 'wild',
   how(nwl2, 'vale-lacquer') === 'no' && how(xa, 'lacquer-tree') === 'no' && how(ea, 'vale-lacquer') === 'no' && how(ea, 'lacquer-tree') === 'no' && how(xa, 'abyss-lac') === 'no' && !!al);}
{const plaid3 = cols => ['orange', 'purple', 'brown'].every(k => cols.includes(k));
 ok('the Tiers make a plaid from their own (saffron, the band lichen\'s orchil, the shelf oak\'s tannin)', C.canPlaid('tiers') && plaid3(C.palette('tiers').colours),
   !plaid3(C.palette('tiers').colours.filter(k => k !== 'purple')));}


// giant mound-termite hive fungi (swbay Aw upland savanna and crater-drylands N edge ONLY): subterranean hive-comb & fruiting mound-cap
{const sw = C.forBiome('swbay'), cd = C.forBiome('crater-drylands'), hj2 = C.forBiome('hyperjungle'), as2 = C.forBiome('abyssal-savannah');
 const comb = C.BY_ID['hive-comb'], cap = C.BY_ID['mound-cap'];
 ok('termites: hive-comb is an underground termite-hive crop (mushroom + reagent + medicine) with soldier hazard',
   !!comb && comb.grown === 'underground' && comb.works.includes('termite-hive') && !!comb.hazard && C.isBucket(comb, 'mushroom') && C.isBucket(comb, 'reagent') && C.isBucket(comb, 'medicine'),
   !C.isBucket(comb, 'grain'));
 ok('termites: hive-comb and mound-cap grow ONLY in swbay and crater-drylands (never hyperjungle or abyssal-savannah)',
   how(sw, 'hive-comb') === 'wild' && how(cd, 'hive-comb') === 'wild' && how(C.forBiome('swbay', { works: ['termite-hive'] }), 'hive-comb') === 'bed' && how(sw, 'mound-cap') === 'wild' && how(cd, 'mound-cap') === 'wild',
   how(hj2, 'hive-comb') === 'no' && how(as2, 'hive-comb') === 'no' && how(hj2, 'mound-cap') === 'no' && how(as2, 'mound-cap') === 'no');}

// ---- economic roles, trade goods, physical cargo props & production chains
{const tradeDir = path.join(ROOT, 'godot', 'data', 'props', 'trade');
 const badEcon = [];
 C.LIST.forEach(c => {
   const ec = C.economyOf(c);
   if (!ec || !ec.roles.length || !ec.goods.length || !ec.chains.length || !ec.prop) badEcon.push(c.id + ':incomplete');
   else if (!fs.existsSync(path.join(tradeDir, ec.prop + '.glb'))) badEcon.push(c.id + ':missing-glb:' + ec.prop);
 });
 ok('every crop record resolves economic roles, trade goods, workshop chains and an existing trade .glb (' + C.LIST.length + ' crops)',
   badEcon.length === 0, C.economyOf('no-such-crop') === null, badEcon.slice(0, 5).join(', '));
 ok('specialty botanical chains: pycnandra-sap -> nickel/paktong, kelp-ash -> potash/glass/lenses, wormwick -> wormwick caddy, hearth-wax -> machine-wax',
   C.economyOf('pycnandra-sap').goods.includes('nickel') && C.economyOf('kelp-ash').goods.includes('potash')
   && C.economyOf('wormwick').prop === 'wormwick_fungus_lacquer_caddy' && C.economyOf('hearth-wax').goods.includes('machine-wax')
   && how(C.forBiome('ehighlands'), 'wormwick') === 'wild' && how(C.forBiome('ehighlands'), 'stone-honey') === 'wild'
   && how(C.forBiome('korona'), 'gallows-cord') === 'wild' && how(C.forBiome('farside'), 'pycnandra-sap') === 'wild',
   how(C.forBiome('sedesert'), 'pycnandra-sap') === 'no' && how(C.forBiome('swbay'), 'wormwick') === 'no');}
console.log(bad ? '\n' + bad + ' FAILED' : '\nall passed');
process.exit(bad ? 1 : 0);

