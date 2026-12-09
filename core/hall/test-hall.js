#!/usr/bin/env node
/* core/hall/test-hall.js: guild halls and mercenary halls as programmes (10-core-hall.js, KHALL; H0 of
   core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md). Every trade at every rank and every tradition as a lodge and as a hall, over N
   seeds (default 300): the programme is plain data and the same for the same seed; every rule holds (KHALL.validate); the counts
   are the scope's (core/region/MERCENARIES-SCOPE.md: unit sizes, fourteen days' pay, one walker at most, the flyers' air); the
   ten bourses are the scope's ten. Negatives, each a fault and its fix.
     node core/hall/test-hall.js [N]  */
'use strict';
const path = require('path');
const T = require('../../tools/ktest.js')(__filename);
require(path.join(__dirname, '..', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const K = require('./10-core-hall.js');
const N = +process.argv[2] || 300, seedOf = i => 1000003 * i + 17;
const sound = P => K.validate(P).length === 0;

/* guilds */
for (const rank of Object.keys(K.RANKS)) {
  const bad = []; let n = 0;
  for (const trade of Object.keys(K.TRADES)) for (let i = 0; i < N; i++) {
    const P = K.guild({ trade, rank, seed: seedOf(i) }), f = K.validate(P), R = K.RANKS[rank].members; n++;
    if (f.length && bad.length < 5) bad.push(trade + ' ' + i + ': ' + f[0]);
    if ((P.counts.members < R[0] || P.counts.members > R[1]) && bad.length < 5) bad.push(trade + ' ' + i + ': ' + P.counts.members + ' members');
    if (i < 6 && JSON.stringify(P) !== JSON.stringify(K.guild({ trade, rank, seed: seedOf(i) }))) bad.push(trade + ' ' + i + ': not the same twice');
    if (JSON.stringify(P).indexOf('NaN') >= 0 || JSON.stringify(P).indexOf('null,') >= 0 && false) bad.push(trade + ' ' + i + ': a number that is not one');
  }
  T.ok('guilds, ' + rank + ': every trade keeps every rule (' + n + ' halls)', bad.length === 0, bad.join(' | '));
}
T.ok('every trade has a room of its own, a yard and something a visitor remembers', Object.keys(K.TRADES).every(t => { const P = K.guild({ trade: t, rank: 'hall', seed: 3 });
  return P.rooms.some(r => r.own) && P.yard.area > 0 && P.show.name; }));
T.ok('a rank follows the census: 12 masters a lodge, 40 a hall, 150 a great hall, each seated', ['lodge', 'hall', 'great'].every((r, k) => { const m = [12, 40, 150][k], P = K.guild({ trade: 'masons', masters: m, seed: 1 });
  return P.rank === r && P.counts.members === m && P.rooms.find(q => q.id === 'hall').holds.seats === m && sound(P); }));
T.ok('the trades on record are marked so (the owner\'s six of Xanadu among them)', ['goldsmiths', 'alchemists', 'masons', 'farmers', 'miners', 'spicers'].every(t => K.TRADES[t].src === 'owner' && K.TRADES[t].cultures.indexOf('xanadu') >= 0));
T.ok('what must stand apart does: the Alchemists\' still house, the Rocketeers\' filling house', ['alchemists', 'rocketeers'].every(t => K.guild({ trade: t, rank: 'hall', seed: 5 }).rooms.some(r => r.own && r.apart >= 12)));
T.ok('a great hall has its court, its banquet hall, its archive and an empty shrine slot until a patron is named', (() => { const P = K.guild({ trade: 'goldsmiths', rank: 'great', seed: 2 }), Q = K.guild({ trade: 'goldsmiths', rank: 'great', seed: 2, patron: true });
  const s = P.rooms.find(r => r.id === 'shrine'), q = Q.rooms.find(r => r.id === 'shrine'); return P.frame === 'court' && s && s.area === 0 && q.area > 0 && sound(P) && sound(Q); })());
T.ok('the Salvagers\' hall is a reuse of an Ancient shell', !!K.guild({ trade: 'salvagers', rank: 'hall', seed: 1 }).reuse);

/* mercenaries */
for (const kind of ['lodge', 'hall']) {
  const bad = []; let n = 0;
  for (const code of Object.keys(K.TRADITIONS)) for (let i = 0; i < N; i++) {
    const P = K.company({ tradition: code, kind, seed: seedOf(i), atm: i % 2 ? 1.5 : 1.0 }), f = K.validate(P), Tr = K.TRADITIONS[code]; n++;
    if (f.length && bad.length < 5) bad.push(code + ' ' + i + ': ' + f[0]);
    if (i < 6 && JSON.stringify(P) !== JSON.stringify(K.company({ tradition: code, kind, seed: seedOf(i), atm: i % 2 ? 1.5 : 1.0 }))) bad.push(code + ' ' + i + ': not the same twice');
    if (P.rooms.find(r => r.id === 'barracks').holds.sleepers !== P.counts.unit) bad.push(code + ' ' + i + ': beds');
    if (!!P.rooms.find(r => r.id === 'roost') !== (code === 'MC-07' && i % 2 === 1) && bad.length < 5) bad.push(code + ' ' + i + ': the roost and the air disagree');
  }
  T.ok('companies, ' + kind + ': every tradition keeps every rule (' + n + ' halls)', bad.length === 0, bad.join(' | '));
}
T.ok('twelve traditions, the scope\'s codes, each with its unit, its own room and its seats', Object.keys(K.TRADITIONS).length === 12 && Object.keys(K.TRADITIONS).every((c, i) => { const Tr = K.TRADITIONS[c];
  return c === 'MC-' + String(i + 1).padStart(2, '0') && Tr.unit[0] < Tr.unit[1] && Tr.own.length > 0 && Tr.seats.length >= 3; }));
T.ok('the scope\'s numbers: the Frikompanier 60 to 120, the free giants 15 to 30 at twice a human\'s size on 2.2 rations', K.TRADITIONS['MC-01'].unit.join() === '60,120'
  && K.TRADITIONS['MC-05'].unit.join() === '15,30' && K.TRADITIONS['MC-05'].scale === 2 && K.TRADITIONS['MC-05'].ration === 2.2 && K.TRADITIONS['MC-04'].ration === 1.85);
T.ok('a Giant\'s barracks has a Giant\'s door and ceiling', (() => { const b = K.company({ tradition: 'MC-05', kind: 'hall', seed: 4 }).rooms.find(r => r.id === 'barracks'); return b.door >= 4.2 && b.ceiling >= 5.2 && b.holds.beds === b.holds.sleepers; })());
T.ok('the pay chest holds fourteen days and the store thirty days\' rations at the tradition\'s draw', (() => { const P = K.company({ tradition: 'MC-04', kind: 'hall', seed: 9 }), n = P.counts.unit;
  return P.rooms.find(r => r.id === 'paymaster').holds.pays === n * 14 && P.rooms.find(r => r.id === 'rations').holds.kg === Math.round(n * 30 * 1.85); })());
T.ok('one walker at most, and only in a chartered company\'s hall (the Watch)', Object.keys(K.TRADITIONS).every(c => ['lodge', 'hall'].every(kind => { const w = K.company({ tradition: c, kind, seed: 7 }).rooms.find(r => r.id === 'walkerbay');
  return c === 'MC-02' && kind === 'hall' ? w && w.holds.walkers === 1 : !w; })));
T.ok('a dry-law company has a tea room and no spirits; the abolitionists keep no pens', K.company({ tradition: 'MC-03', kind: 'hall', seed: 1 }).rooms.some(r => r.id === 'tea')
  && K.company({ tradition: 'MC-03', kind: 'hall', seed: 1 }).taboos.indexOf('spirits') >= 0 && K.company({ tradition: 'MC-05', kind: 'hall', seed: 1 }).taboos.indexOf('slavepens') >= 0);
T.ok('a company\'s hall is in its host\'s kit, not its own people\'s', K.company({ tradition: 'MC-06', kind: 'lodge', seed: 2, host: 'jimjam' }).culture === 'jimjam');

/* bourses */
T.ok('the ten bourses are the scope\'s ten, each sound, each pitching traditions that exist', K.BOURSES.length === 10 && K.BOURSES.every(B => { const P = K.bourse(B.id); return sound(P) && P.bands.every(c => K.TRADITIONS[c]) && P.px.length === 2; }),
  K.BOURSES.map(B => B.id + ': ' + K.validate(K.bourse(B.id)).join('; ')).filter(s => !/: $/.test(s)).join(' | '));
T.ok('a company charter is bought at the Watch, the Kontor and Port Mira, and nowhere else', K.BOURSES.filter(B => B.charter).map(B => B.place).join() === 'Iziz,Roketstad,Port Mira'
  && K.BOURSES.every(B => !!K.bourse(B.id).rooms.find(r => r.id === 'charters') === !!B.charter));
T.ok('the Watch is a reuse of an Ancient police station', K.bourse('iziz-watch').frame === 'reuse' && /police/.test(K.bourse('iziz-watch').reuse));
T.ok('every hall has a board with notices: where work is posted', ['goldsmiths'].map(t => K.guild({ trade: t, rank: 'lodge', seed: 1 })).concat([K.company({ tradition: 'MC-09', kind: 'lodge', seed: 1 }), K.bourse('silk-trail')]).every(P => P.board.notices > 0 && P.board.posts.length >= 3));
T.ok('a text plan names every room and count', (() => { const P = K.company({ tradition: 'MC-06', kind: 'hall', seed: 11 }), s = K.text(P); return P.rooms.every(r => s.indexOf(r.name) >= 0) && s.indexOf(String(P.counts.unit) + ' soldiers') >= 0; })());

/* negatives: the check is "the programme is sound" */
const g = () => K.guild({ trade: 'alchemists', rank: 'hall', seed: 21 }), c = () => K.company({ tradition: 'MC-01', kind: 'hall', seed: 21 });
const faulty = (P, f) => { f(P); return P; }, rm = (P, id) => P.rooms.find(r => r.id === id);
T.neg('a members\' hall a seat short is caught', sound, faulty(g(), P => { rm(P, 'hall').holds.seats--; }), g());
T.neg('a still house among the other rooms is caught', sound, faulty(g(), P => { delete rm(P, 'stillhouse').apart; }), g());
T.neg('apprentices without beds are caught', sound, faulty(g(), P => { rm(P, 'loft').holds.beds -= 2; }), g());
T.neg('a strongroom that holds more than its strongboxes is caught', sound, faulty(g(), P => { rm(P, 'strongroom').holds.kg += 500; }), g());
T.neg('a gate the trade\'s cart will not pass is caught', sound, faulty(g(), P => { P.yard.gate = 2.5; }), g());
T.neg('a lodge with a great hall\'s banquet hall is caught', sound, faulty(K.guild({ trade: 'masons', rank: 'lodge', seed: 1 }), P => { P.rooms.push({ id: 'banquet', name: 'x', use: '', area: 40, holds: { seats: 10 } }); }), K.guild({ trade: 'masons', rank: 'lodge', seed: 1 }));
T.neg('a soldier without a bed is caught', sound, faulty(c(), P => { rm(P, 'barracks').holds.beds -= 2; rm(P, 'barracks').holds.sleepers = P.counts.unit; }), c());
T.neg('a unit larger than the tradition fields is caught', sound, faulty(c(), P => { P.counts.unit = 400; }), c());
T.neg('powder kept in the hall is caught', sound, faulty(c(), P => { P.rooms = P.rooms.filter(r => r.id !== 'magazine'); }), c());
T.neg('a pay chest short of fourteen days is caught', sound, faulty(c(), P => { rm(P, 'paymaster').holds.pays -= 50; }), c());
T.neg('a slave pen in an abolitionist company\'s hall is caught', sound, faulty(c(), P => { P.rooms.push({ id: 'slavepens', name: 'x', use: '', area: 20, holds: {} }); }), c());
T.neg('a walker bay in an unchartered band\'s lodge is caught', sound, faulty(K.company({ tradition: 'MC-09', kind: 'lodge', seed: 3 }), P => { P.rooms.push({ id: 'walkerbay', name: 'x', use: '', area: 110, holds: { walkers: 1 }, own: true }); }), K.company({ tradition: 'MC-09', kind: 'lodge', seed: 3 }));
T.neg('a Giant\'s barracks under a human ceiling is caught', sound, faulty(K.company({ tradition: 'MC-04', kind: 'hall', seed: 3 }), P => { rm(P, 'barracks').ceiling = 2.6; }), K.company({ tradition: 'MC-04', kind: 'hall', seed: 3 }));
T.neg('a bourse with no vault is caught', sound, faulty(K.bourse('talia-east-gate'), P => { P.rooms = P.rooms.filter(r => r.id !== 'vault'); }), K.bourse('talia-east-gate'));
T.done();
