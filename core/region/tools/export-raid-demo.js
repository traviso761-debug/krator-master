// node core/region/tools/export-raid-demo.js [days]: one Lizardmen raid on the Marches, as the sim records it, for Godot to draw
// (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.5 and 3.6). Runs the Lizardmen's country with the Allotment and the raids
// (core/region/data/lz-tune.js on core/region/52-region-raid.js and core/camp/55-camp-raid.js) and writes the first raid on the
// Marches' villages (prov.p8) that took and drew a chase: its take, the herd it drove off, its loads (raidCarry: carrier by
// carrier, one good to a carrier) and the Violet Storm's chase, to godot/data/sim/marches_raid_demo.json
// (godot/krator/raid_party.gd draws it; godot/tests/raid_party_test.gd checks it). That raid gets home: the villages are 30 km
// from Tuatara and 200 from the House of the Tempest, and a column driving sheep is home before the riders can reach its road.
// The first raid the chase does catch (the Tears' prospecting camp, whose raiders' road home to Komodo runs past the Tempest)
// goes to godot/data/sim/tears_raid_demo.json, in the same shape.
'use strict';
const fs = require('fs'), path = require('path');
global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..'), rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
(0, eval)(rd('core/clock/20-core-clock.js'));
fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort().forEach(f => (0, eval)(rd('core/simulation/' + f)));
(0, eval)(rd('core/camp/55-camp-raid.js'));
(0, eval)(rd('core/region/00-region-core.js'));
const H = { TUNE: { sim: {} } }; KREGION.use(H);
['50-region-valley.js', '51-region-allot.js', '52-region-raid.js'].forEach(f => (0, eval)(rd('core/region/' + f)));
(0, eval)(rd('settlements/gila/src/88-gl-records.js')); (0, eval)(rd('core/region/data/lz-tune.js'));
const days = +(process.argv[2] || 400), V = LZ_TUNE.valley({ allot: true, raids: true }), S = H.simValley(V);
H.valleyRun(days * 1440, 60);
const RS = S.raiding, C = V.raids.carry;
const doc = pick => { const t = RS.targets[pick.target]; return {
  about: 'One raid of the Lizardmen (' + pick.target + ', ' + t.name + ') as core/region/52-region-raid.js records it (core/region/tools/export-raid-demo.js, ' + days +
    ' days of core/region/data/lz-tune.js): take {good: n} (arms in pieces, the rest kg), driven {beast: head}, carry.loads [[carrier, good, n a carrier, count]] ' +
    '(raidCarry: back = a warrior\'s back, else a driven beast\'s pack; one good to a carrier), chase (the Violet Storm, raidChase: catch, meet and atKm ' +
    'where the riders cut the column off on its road home, else home, the minute it got there). godot/krator/raid_party.gd draws it.',
  raid: { id: pick.id, party: pick.party, from: pick.from, target: pick.target, target_name: t.name, faction: t.faction, band: pick.band, ratio: pick.ratio,
    warriors: pick.warriors, lost: pick.lost, dead: pick.dead, km: pick.km, leave: pick.leave, arrive: pick.arrive, back: pick.back, pace_day: pick.paceDay,
    take: pick.take, driven: pick.driven, carry: pick.carry, chase: pick.chase },
  unit_kg: C.unitKg || {}, back_kg: C.back, pack_kg: KCAMP.RAID.pack, bed_kg: C.bedKg || {} }; };
const write = (name, pick) => {
  const dst = path.join(ROOT, 'godot', 'data', 'sim', name);
  fs.writeFileSync(dst, JSON.stringify(doc(pick), null, 1) + '\n', 'utf8');
  console.log('wrote ' + path.relative(ROOT, dst).replace(/\\/g, '/') + ': ' + pick.id + ' on ' + pick.target + ' (' + pick.band + '), take ' + JSON.stringify(pick.take) + ', driven ' +
    JSON.stringify(pick.driven) + ', ' + pick.carry.loads.length + ' load runs, chase ' + JSON.stringify(pick.chase));
};
const pick = RS.raids.find(r => r.band && r.target === 'prov.p8' && r.chase && r.carry) || RS.raids.find(r => r.band && r.band !== 'repulsed' && r.carry);
if (!pick) { console.error('no raid that took in ' + days + ' days'); process.exit(1); }
write('marches_raid_demo.json', pick);
const caught = RS.raids.find(r => r.band && r.target === 'exp.rift-gold' && r.chase && r.chase.catch && r.carry) || RS.raids.find(r => r.band && r.chase && r.chase.catch && r.carry);
if (!caught) { console.error('no raid the chase caught in ' + days + ' days'); process.exit(1); }
write('tears_raid_demo.json', caught);
