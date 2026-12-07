#!/usr/bin/env node
/* core/hall/test-hall-town.js: halls in a town (50-core-hall-town.js: the groundwork for H4 of
   core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md; nothing here runs in a built page yet). A town's guild halls from its
   census, the halls as a city's kit pieces, a band lodging at its hall, a board that carries work. Negatives, each a fault
   and its fix.
     node core/hall/test-hall-town.js  */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const K = require('./index.js');
const E = K.spec({ name: 'TTOWN', kitId: 't-town', culture: 'xanadu', reuse: false, pieces: {} });

/* 1. the census */
const census = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools', 'trades_census.json'), 'utf8')), names = new Set((census.trades || census).map(t => t.trade));
{ const miss = []; for (const t in K.CENSUS) for (const e of K.CENSUS[t]) if (!names.has(e[0])) miss.push(t + ': ' + e[0]);
  T.ok('every census trade a guild counts its members in is one of the census\'s (tools/trades_census.json)', miss.length === 0, miss.join(' | '));
  T.ok('every guild trade has its census trades', Object.keys(K.TRADES).every(t => K.CENSUS[t] && K.CENSUS[t].length), Object.keys(K.TRADES).filter(t => !K.CENSUS[t]).join(', ')); }
const town = { 'quarrymen and masons': 320, miners: 30, 'farmhands and ploughmen': 900, orchardmen: 200, 'smiths and craftsmen': { n: 800 }, 'market traders': 300, 'shopkeepers and assistants': 200, 'industrial workers': 400, 'healers and nurses': 60 };
T.ok('masters are the census\'s workers by the guild\'s share, one in ' + K.MASTERS_IN, K.mastersOf('masons', town) === Math.round(320 / K.MASTERS_IN) && K.mastersOf('goldsmiths', town) === Math.round(800 * .15 / K.MASTERS_IN) && K.mastersOf('miners', {}) === 0);
{ const H = K.townHalls(town, { culture: 'xanadu' }), by = {}; for (const q of H) by[q.trade] = q;
  T.ok('a town\'s halls: a guild of the culture with a lodge\'s masters, its rank by the count', H.length > 0 && H.every(q => (K.TRADES[q.trade].cultures || []).indexOf('xanadu') >= 0 && q.rank === K.rankFor(q.masters) && q.masters >= K.RANKS.lodge.members[0])
    && by.masons && by.farmers && by.farmers.rank === 'great' && !by.miners && !by.smiths, JSON.stringify(H));
  const F = K.townHalls(town, { culture: 'xanadu', fixed: { miners: 'hall' } }).find(q => q.trade === 'miners');
  T.ok('a seat on record stands whatever the count', F && F.rank === 'hall' && F.fixed && F.masters >= K.RANKS.hall.members[0]);
  T.ok('the same census gives the same halls', JSON.stringify(H) === JSON.stringify(K.townHalls(town, { culture: 'xanadu' }))); }
T.neg('a guild trade with no census trades is refused', t => { try { K.mastersOf(t, town); return true; } catch (e) { return false; } }, 'cheesemongers', 'masons');

/* 2. the halls as a city's kit pieces */
{ const req = K.townHalls(town, { culture: 'xanadu' }).concat([{ kind: 'company', tradition: 'MC-03', rank: 'hall' }, { kind: 'bourse', bourse: 'two-horns-courts' }]);
  const C = K.cityKit(E, req, { seed: 5 }), bad = [];
  for (const k of C.keys) { const H = C.records[k], d = C.dims(k, 0); if (E.validate(H).length) bad.push(k + ': ' + E.validate(H)[0]); if (!d || d.w !== H.lot.w || d.d !== H.lot.d || !(d.h > 3)) bad.push(k + ': dims ' + JSON.stringify(d)); }
  T.ok('a city\'s kit: every request a sound record under a stable key, its footprint the record\'s lot (' + C.keys.join(', ') + ')', C.keys.length === req.length && bad.length === 0, bad.join(' | '));
  T.ok('the civic requests: a guild by the market, a company and a bourse by the gate', C.civic.length === req.length && C.civic.every(q => q.near === (/^hall:/.test(q.key) ? 'market' : 'gate') && q.v === 0));
  const kit = (key, v) => key === 'xa_house' ? { key, v, w: 8, d: 10, h: 6 } : null, W = C.wrap(kit);
  T.ok('wrapped round a kit\'s own dims: a hall\'s key answered here, any other passed on', W('hall:masons', 0).w === C.records['hall:masons'].lot.w && W('xa_house', 2).w === 8 && W('nothing', 0) === null);
  T.neg('two halls under one key are refused', r => { try { K.cityKit(E, r, {}); return true; } catch (e) { return false; } }, req.concat([req[0]]), req); }

/* 3. lodging */
{ const P = K.company({ tradition: 'MC-03', kind: 'hall', seed: 11, host: 'xanadu' }), beds = P.rooms.find(r => r.id === 'barracks').holds.beds;
  const L = K.lodging(P, [{ id: 'b1', tradition: 'MC-03', warriors: 30 }, { id: 'b2', tradition: 'MC-08', warriors: 10 }, { id: 'b3', tradition: 'MC-03', people: beds }, { id: 'b4', tradition: 'MC-03', warriors: 5 }]);
  T.ok('a band lodges whole or not at all; another tradition\'s band is turned away', L.beds === beds && L.lodged.map(q => q.band).join() === 'b1,b4' && L.free === beds - 35
    && L.turnedAway.length === 2 && /another tradition/.test(L.turnedAway[0].why) && /no beds/.test(L.turnedAway[1].why), JSON.stringify(L));
  T.ok('a tradition\'s seats are the scope\'s bourses', K.seatsOf('MC-03').indexOf('two-horns-courts') >= 0 && K.seatsOf('MC-02').indexOf('iziz-watch') >= 0 && K.seatsOf('MC-99').length === 0);
  T.neg('a guild\'s hall lodges no band', p => { try { K.lodging(p, []); return true; } catch (e) { return false; } }, K.guild({ trade: 'masons', rank: 'hall', seed: 1 }), P); }

/* 4. the board */
{ const P = K.company({ tradition: 'MC-02', kind: 'lodge', seed: 3 }), B0 = K.board(P), N = { id: 'c1', kind: 'caravan escort', payer: 'house:ilun', pay: 400, days: 12, ref: null };
  const B1 = K.post(B0, N), R = K.take(B1, 'c1', 'player');
  T.ok('a notice goes up and comes down: the board is not changed in place', B0.notices.length === 0 && B1.notices.length === 1 && B1.notices[0].taken === null && R.board.notices.length === 0 && R.notice.taken === 'player' && R.notice.pay === 400);
  const runs = fn => { try { fn(); return true; } catch (e) { return false; } };
  T.neg('a kind the board does not carry is refused', n => runs(() => K.post(B0, n)), Object.assign({}, N, { kind: 'wedding' }), N);
  T.neg('a notice twice on a board is refused', b => runs(() => K.post(b, N)), B1, B0);
  let full = B0; for (let i = 0; i < B0.capacity; i++) full = K.post(full, Object.assign({}, N, { id: 'n' + i }));
  T.neg('a full board takes no more', b => runs(() => K.post(b, N)), full, B0);
  const w = { id: 'w7', target: 'outlaw:red-hand', tier: 2, amount: 900, issuerSettlement: 'iziz', issuerAcct: null }, Nw = K.noticeFromWarrant(w);
  T.ok('a bounty warrant of the simulation posts as a notice on a company\'s board', Nw.kind === 'bounty' && Nw.pay === 900 && Nw.ref === 'w7' && K.post(B0, Nw).notices.length === 1 && B0.kinds.indexOf('bounty') >= 0);
  T.ok('a guild\'s board carries its own work, not a bounty', (() => { const G = K.board(K.guild({ trade: 'masons', rank: 'hall', seed: 1 })); return G.capacity === 12 && !runs(() => K.post(G, Nw)) && runs(() => K.post(G, { id: 'g1', kind: 'work offered' })); })()); }
T.done();
