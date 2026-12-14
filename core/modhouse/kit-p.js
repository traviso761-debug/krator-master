#!/usr/bin/env node
/* core/modhouse/kit-p.js: a kit's adoption of the opt-in helpers (PROPOSALS.md P1-P11), checked on the kit's own records.
   A kit declares what is its own in its mod-p.js (kits/qiblai/mod-p.js is the worked example; the fields below); this runs
   every proposal on the kit's houses and says, per proposal, ACTIVE or SKIP and why. The records are never changed: no record
   file loads a helper, so every page that takes a kit's record draws the same house it drew before (README.md, "Loading").

     node core/modhouse/kit-p.js <mod-p.js>...          each kit's checks (its tests/test-mod-p.js runs exactly this)
     node core/modhouse/kit-p.js --digest <mod-p.js> 0|1   the record digest without (0) or with (1) the helpers loaded

   A kit's mod-p.js (CommonJS, read only by node: no page loads it) exports:
     id, global, record       the kit id (tools/kit_pack.py), the engine's global, the record file (repo path)
     pre                      files the record needs loaded first (repo paths), when its require fallback does not find them
     opts(wealth, i)          extra E.house options for the test houses (default none)
     n                        test houses a wealth (default 40)
     ix: {sets, extra, prep, fit}  the kits/interiors sets that plan the record's interiors (kits/interiors/kit_bundle.py), extra
                              files after them, prep(IX, E), fit (the drawer sets E's fit hook to the planner; the menu's
                              `fit` says the same, 'dropped' when it rejects a dropped room too, and kit_rooms.py then plans as the page does); null when the item is not planned by
                              kits/interiors (a KPUEBLO furnish): P2's rooms, P5's plan and P6's ruin plan are then skipped
     menu                     P3: the mod-record json (repo path); tools/kit_pack.py's KITS entry names it (mod_record) and
                              packs mod_variants = its n; tools/kit_rooms.py --mod-record writes its rooms (the json's
                              rooms: false for a kit whose houses have no interior: none written). P1 picks over it too
     p1: {fixed, towns}       P1: fixed defs {wealth: [[key, w]]} for the fixed share (optional); towns: [{town, status, why}]
     states                   P6: the decl of KMODHOUSE.states (60-modhouse-states.js); {} takes the defaults
     layout: {slotFrame, boxes, material}   P4 (64-modhouse-layout.js) where the record gives each slot its frame
     p5: {known(msg, H), unreached}   P5: a finding of KMODHOUSE.ix.check the kit's planner accepts, with why (the kit's interior
                              is its own and is not migrated: the helper checks it); unreached: the share of planned houses with
                              an unreached room the kit's own interiors test accepts (default 0)
     materials: {file, palettes, infer, paletteOf, wire}   P9: the kit's materials.json (or its pack's), {palette: {role: family}},
                              infer(partId, P) -> roles (the kit's guess: no part declares roles yet)
                              paletteOf(H) -> the house's palette; wire {'<kit>:<palette>.<role>': library set}: a gap the
                              library answers (a family to add to materials.json and bind: no prompt owed); any other gap must
                              be owed in core/materials/PROMPTS-NEEDED.md
     facade: {parts, groundProj, gap}   P10: KMODHOUSE.facade.clearance on the kit's facade slots (<face>.<storey>.<bay>);
                              parts(id, P) filters the parts it measures (a door's porch is not a projection over the street)
     stack: {host, decks, stair, child}   P11: host(E, i) -> a house; decks(H) -> decks (default KMODHOUSE.stack.decks of its
                              item with the outside stair `stair(H)`); child the wealth of the house set on a deck
     skip: {P4: why, ...}     a proposal the kit does not take, and why
   P7 and P8 (the Godot draw list and the player builder) are their own work (DRAWLIST.md); this reports them only. */
'use strict';
const path = require('path'), fs = require('fs'), cp = require('child_process'), crypto = require('crypto');
const ROOT = path.join(__dirname, '..', '..');
const HELPERS = ['20-modhouse-donors.js', '30-modhouse-lot.js', '40-modhouse-ids.js', '50-modhouse-ix.js', '60-modhouse-states.js',
  '64-modhouse-layout.js', '66-modhouse-materials.js', '80-modhouse-facade.js', '90-modhouse-stack.js'];
const P = ['P1', 'P2', 'P3', 'P4', 'P5', 'P6', 'P7', 'P8', 'P9', 'P10', 'P11'];
const canon = v => JSON.stringify(v, (k, x) => x && typeof x === 'object' && !Array.isArray(x) ? Object.keys(x).sort().reduce((o, q) => (o[q] = x[q], o), {}) : x);
const rp = f => path.join(ROOT, ...f.split('/'));

function boot(helpers) {
  require(rp('core/rand/08-core-rand.js')); global.KRAND = globalThis.KRAND;
  const KMH = require(rp('core/modhouse/10-core-modhouse.js'));
  for (const f of helpers) require(rp('core/modhouse/' + f));
  return KMH;
}
function engine(d) {
  for (const f of d.pre || []) require(rp(f));
  let E = require(rp(d.record));
  if (!E || !E.house) E = globalThis[d.global] || (E && E[d.global]);
  if (!E || !E.house) throw new Error(d.id + ': ' + d.record + ' gives no engine ' + d.global);
  return E;
}
const wealthsOf = (d, E) => d.wealths || Object.keys(E.WEALTH);
/* each test house's own opts (d.opts(wealth, i)), so P2's rebuild and replay take the house's, not another's */
const OPTS = new WeakMap();
function houses(d, E, n) {
  const out = [], W = wealthsOf(d, E);
  W.forEach((w, wi) => { for (let i = 0; i < n; i++) { const o = d.opts ? d.opts(w, i) : {}, H = E.house(Object.assign({ wealth: w, seed: KRAND.hash(0x6b6974, i, wi + 1), id: d.id + '/l' + wi + '.' + i, world: 7 }, o)); OPTS.set(H, o || {}); out.push(H); } });
  return out;
}
/* the digest: every test house, its signature and its rules, canonical */
function digest(d, n) {
  const E = engine(d), h = crypto.createHash('sha256');
  for (const H of houses(d, E, n)) h.update(canon({ H, sig: E.signature(H), v: E.validate(H) }));
  return h.digest('hex');
}
function digestIn(declPath, withHelpers) {
  return cp.execFileSync(process.execPath, [__filename, '--digest', declPath, withHelpers ? '1' : '0'], { encoding: 'utf8', maxBuffer: 1 << 26 }).trim();
}
/* the interiors core and a kit's sets, as kits/interiors/kit_bundle.py seals them */
function python() { for (const p of ['python3', 'python']) { try { cp.execFileSync(p, ['-c', 'pass'], { stdio: 'ignore' }); return p; } catch (e) { /* next */ } } throw new Error('no python'); }
function loadIX(d, E) {
  if (!d.ix) return null;
  const js = cp.execFileSync(python(), ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(sys.argv[2].split(",")).encode("utf-8"))',
    rp('kits/interiors'), d.ix.sets.join(',')], { encoding: 'utf8', maxBuffer: 1 << 27, stdio: ['ignore', 'pipe', 'inherit'] });
  if (typeof globalThis.KratorInteriors === 'undefined') (0, eval)(js + ';globalThis.KratorInteriors=KratorInteriors;');
  for (const f of d.ix.extra || []) (0, eval)(fs.readFileSync(rp(f), 'utf8'));
  const IX = globalThis.KratorInteriors;
  if (d.ix.prep) d.ix.prep(IX, E);
  return IX;
}
function planOf(IX, it) {
  const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }), warn = [], unr = [], drop = [];
  for (const B of inst.buildings) { const R = B.report || {}; (R.warnings || []).forEach(w => warn.push(w.msg || w)); (R.unreached || []).forEach(u => unr.push(u.id || u)); (R.dropped || []).forEach(u => drop.push(u.id || u)); }
  return { inst, warn, unr, drop };
}
/* an edit the kit's rules accept: the first slot (sorted) whose part has a sibling of the same slot kind that validates */
function someEdit(E, H) {
  for (const s of Object.keys(H.slots).sort()) {
    const cur = E.PARTS[H.slots[s]]; if (!cur) continue;
    for (const p of Object.keys(E.PARTS).sort()) {
      if (p === H.slots[s] || E.PARTS[p].slot !== cur.slot) continue;
      try { const N = E.edit(H, { slot: s, part: p }); if (!E.validate(N).length) return { slot: s, part: p }; } catch (e) { /* not allowed */ }
    }
  }
  return null;
}
/* the line of this file's one call site holding s (a site a kit may leave unrun: ktest is told) */
function lineOf(s) { const L = fs.readFileSync(__filename, 'utf8').split('\n'), i = L.findIndex(l => l.indexOf(s) >= 0 && /T\.ok\(/.test(l)); if (i < 0) throw new Error('kit-p: no site ' + s); return i + 1; }
/* the sections of this file a skipped proposal leaves unrun: ktest is told, by line */
function sectionLines(name) {
  const src = fs.readFileSync(__filename, 'utf8'), lines = src.split('\n');
  const a = lines.findIndex(l => l.indexOf('/*<' + name + '>*/') >= 0), b = lines.findIndex(l => l.indexOf('/*</' + name + '>*/') >= 0);
  const sites = require(rp('tools/ktest.js')).sites(src);
  return [...sites].filter(l => l > a && l <= b + 1);
}

function run(d, o) {
  o = o || {};
  if (typeof d === 'string') { const f = path.resolve(d); d = require(f); d.__file = f; }
  const T = require(rp('tools/ktest.js'))(__filename, { noExit: true });
  const declPath = d.__file || o.file;
  const KMH = boot(HELPERS), E = engine(d), W = wealthsOf(d, E), n = d.n || 40, skip = Object.assign({}, d.skip || {});
  const status = {};
  const say = (p, s) => { status[p] = s; };
  const off = (p, why) => { skip[p] = why; for (const l of sectionLines(p)) T.skip(l); say(p, 'SKIP: ' + why); };
  console.log('== ' + d.id + ' (' + d.global + ', ' + d.record + ')');
  /* the record is the same with the helpers loaded: they draw nothing */
  const d0 = digestIn(declPath, false), d1 = digestIn(declPath, true);
  T.ok(d.id + ': the record digest is the same with the helpers loaded (' + W.length * 40 + ' houses: ' + d0.slice(0, 12) + ')', d0 === d1, d0 + ' vs ' + d1);

  const IX = d.ix ? loadIX(d, E) : null;
  /* the drawer sets the record's fit hook to the planner (the menu's fit, or ix.fit): every house here is planned as the page
     plans it, as kit_rooms.py does */
  /* the menu (P3's json) names P1's picks whenever the kit has one, P3 skipped or not */
  let rec = d.menu ? JSON.parse(fs.readFileSync(rp(d.menu), 'utf8')) : null, mk = rec ? KMH.menuKit(rec) : null;
  const fit = d.ix && (d.ix.fit || (rec && rec.fit));
  /* as kit_rooms.py sets it: fit 'dropped' (the drawer rejects a dropped room too); a plan that throws does not fit */
  if (fit && IX) E.setFit(it => { try { const p = planOf(IX, it); return !p.warn.length && !p.unr.length && !(fit === 'dropped' && p.drop.length); } catch (e) { return false; } });
  const Hs = houses(d, E, n);

  /*<P3>*/
  if (skip.P3) off('P3', skip.P3); else {
    /* rooms: false, a kit whose houses have no interior (Godot packs them as drawn; kit_rooms writes no rooms for them) */
    const noRooms = rec.rooms === false;
    const missing = rec.files.filter(f => !fs.existsSync(rp(f)));
    let bad = [], nE = 0;
    for (const key of Object.keys(rec.defs).sort()) for (let v = 0; v < (rec.defs[key].n || rec.n); v++) {
      const e = KMH.menuEntry(rec, key, v); nE++;
      try { const H = E.house(e); if (!H.interior && !noRooms) bad.push(key + '#' + v + ': no interior'); else if (H.interior && noRooms) bad.push(key + '#' + v + ': rooms: false, but it has an interior'); else if (E.validate(H).length) bad.push(key + '#' + v + ': ' + E.validate(H)[0]); }
      catch (err) { bad.push(key + '#' + v + ': ' + err.message); }
    }
    T.ok(d.id + ' P3: ' + d.menu + ' names the record (' + rec.global + ') and its files, and every menu entry is a sound house ' + (noRooms ? '(none has an interior: rooms false)' : 'with an interior') + ' (' + nE + ' entries)',
      rec.global === d.global && rec.files.indexOf(d.record) >= 0 && !missing.length && !bad.length, missing.concat(bad).slice(0, 3).join(' || '));
    const dr = [].concat(rec.drawer || []).concat(...Object.values(rec.defs).map(x => [].concat(x.drawer || [])));
    const drBad = dr.filter(x => !fs.existsSync(rp(x.file)) || fs.readFileSync(rp(x.file), 'utf8').indexOf(x.expr) < 0).map(x => x.file + ' has no ' + x.expr);
    T.ok(d.id + ' P3: the menu seeds each entry as the kit\'s drawer does (' + dr.length + ' drawer expressions found in their files)', dr.length > 0 && !drBad.length, drBad.join(' || ') || 'the json names no drawer');
    /* the pack's count as export_kit_glbs takes it: a mod_menu's n first, then mod_variants */
    const kp = JSON.parse(cp.execFileSync(python(), ['-c', 'import sys, json; sys.path.insert(0, sys.argv[1]); import kit_pack; print(json.dumps([{"id": s["id"], "mod_variants": int(kit_pack.mod_menu(s)["n"] or s.get("mod_variants") or 6)} for s in kit_pack.KITS if s.get("mod_record") == sys.argv[2]]))',
      rp('tools'), d.menu], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] }).trim().split('\n').pop());
    T.ok(d.id + ' P3: tools/kit_pack.py packs the menu: a KITS entry names ' + d.menu + ' with mod_variants ' + rec.n, kp.length > 0 && kp.every(s => s.mod_variants === rec.n), JSON.stringify(kp));
    /* kit_rooms.py writes each entry's rooms (two a def here; the pack's n in the pipeline) */
    const os = require('os'), tmpR = path.join(os.tmpdir(), 'kitp-' + d.id + '-' + process.pid + '.json'), tmpO = tmpR.replace(/\.json$/, '-rooms.json');
    fs.writeFileSync(tmpR, JSON.stringify(Object.assign({}, rec, { n: 2, defs: Object.fromEntries(Object.entries(rec.defs).map(([k, x]) => [k, Object.assign({}, x, { n: 2 })])) })));
    let kr = null, krErr = '';
    try { cp.execFileSync(python(), [rp('tools/kit_rooms.py'), ...((d.ix && d.ix.sets) || ['xanadu']), '--out', tmpO, '--mod-record', tmpR], { stdio: ['ignore', 'ignore', 'pipe'], encoding: 'utf8' }); kr = JSON.parse(fs.readFileSync(tmpO, 'utf8')); }
    catch (e) { krErr = String(e.stderr || e.message).split('\n').filter(Boolean).slice(-2).join(' '); }
    for (const f of [tmpR, tmpO]) if (fs.existsSync(f)) fs.unlinkSync(f);
    let krBad = [];
    if (kr) for (const key of Object.keys(rec.defs)) for (let v = 0; v < 2; v++) {
      const k = key + '#' + v, R = kr.items[k]; if (noRooms) { if (R) krBad.push(k + ': written, but rooms is false'); continue; }
      /* kit_rooms leaves out an item the kit's own furnisher fills (it.skip: a KPUEBLO hollow, a sealed pod) */
      if (!R) { const it = E.house(KMH.menuEntry(rec, key, v)).interior; if (!(it && it.skip)) krBad.push(k + ': not written'); continue; }
      if (IX) { const H = E.house(KMH.menuEntry(rec, key, v)); const nr = planOf(IX, H.interior).inst.rooms.length; if (R.rooms.length !== nr) krBad.push(k + ': ' + R.rooms.length + ' rooms, the page plans ' + nr); }
    }
    T.ok(d.id + ' P3: tools/kit_rooms.py --mod-record ' + (noRooms ? 'runs over the menu and writes no rooms (rooms false)' : 'writes the entries\' rooms, the rooms the page plans for the same house'), kr && !krBad.length, krErr || krBad.slice(0, 3).join(' || '));
    say('P3', 'ACTIVE: ' + Object.keys(rec.defs).length + ' defs x ' + rec.n + ' entries (' + d.menu + ')');
  }
  /*</P3>*/

  /*<P1>*/
  if (skip.P1) off('P1', skip.P1); else {
    let bad = [], fixedN = 0, lots = 0;
    const p1 = d.p1 || {}, kit = mk || { key: w => d.id + '_' + w, wealths: W };
    for (let i = 0; i < 900; i++) {
      const lot = { id: 'l' + i, cls: kit.wealths[i % kit.wealths.length] };
      const p = KMH.lotPick(lot, { world: 3, kit, menu: rec ? rec.n : undefined, fixedShare: p1.fixed ? .25 : 0, fixed: p1.fixed, simId: 'town' });
      lots++; if (!p) { bad.push(lot.id + ': no pick'); continue; } if (!p.modular) { fixedN++; continue; }
      if (rec) { const e = KMH.menuEntry(rec, p.key, p.v); if (!rec.defs[p.key] || p.seed !== e.seed || !(p.v >= 0 && p.v < rec.n)) bad.push(lot.id + ': ' + p.key + '#' + p.v + ' is not the menu entry'); }
      else { const H = E.house(Object.assign({ wealth: lot.cls }, p.opts)); if (E.validate(H).length) bad.push(lot.id + ': ' + E.validate(H)[0]); }
    }
    T.ok(d.id + ' P1: lotPick names a menu entry Godot packs for every house lot (' + lots + ' lots' + (p1.fixed ? ', ' + Math.round(100 * fixedN / lots) + '% fixed' : '') + ')',
      !bad.length && (!p1.fixed || Math.abs(fixedN / lots - .25) < .04), bad.slice(0, 3).join(' || '));
    T.ok(d.id + ' P1: a lot of a class the kit has no house for takes none', KMH.lotPick({ id: 'x', cls: 'no-such-class' }, { kit }) === null);
    const towns = (p1.towns || []).map(t => t.town + ' ' + t.status + (t.why ? ' (' + t.why + ')' : '')).join('; ');
    say('P1', 'ACTIVE: lotPick over the ' + (rec ? 'menu' : 'lot seeds') + (towns ? '; towns: ' + towns : ''));
  }
  /*</P1>*/

  /*<P2>*/
  if (skip.P2) off('P2', skip.P2); else {
    const ids = new Set(); let dupe = 0, under = 0, unstable = 0, rooms = 0, errs = [];
    const xs = Hs.filter((H, i) => i % 2 === 0).map((H0, i) => {
      const o = OPTS.get(H0) || {}, H = E.house(Object.assign({ wealth: H0.wealth, seed: H0.seed, id: KMH.houseId('town', 'l' + i), world: 7 }, o));
      const x = KMH.exportHouse(H, { E, IX, meta: { district: i % 2 ? 'east' : 'west' } });
      const y = KMH.exportHouse(E.house(Object.assign({ wealth: H.wealth, seed: H.seed, id: H.id, world: 7 }, o)), { E, IX });
      if (canon(x.interior) !== canon(y.interior) || x.signature !== y.signature) unstable++;
      errs.push(...x.errors);
      for (const r of x.interior.rooms) { rooms++; if (ids.has(r.id)) dupe++; ids.add(r.id); if (r.id.indexOf(H.id + '/') !== 0) under++; }
      for (const b of ['beds', 'work', 'stores', 'seats']) for (const f of x.interior[b]) { if (ids.has(f.id)) dupe++; ids.add(f.id); }
      return x;
    });
    T.ok(d.id + ' P2: exportHouse ids are unique, hang off their house (<town>/<lot>/...), and a rebuild exports the same (' + xs.length + ' houses, ' + rooms + ' rooms)',
      !dupe && !under && !unstable && !errs.length && (!IX || rooms > 0), [dupe, under, unstable, errs[0]].join(' / '));
    let eBad = [], eN = 0;
    for (const H of Hs.slice(0, 30)) { const ed = someEdit(E, H); if (!ed) continue; eN++;
      const e = KMH.editLog(E, H, ed), re = KMH.replay(E, Object.assign({ wealth: H.wealth, seed: H.seed, id: H.id, world: H.world }, OPTS.get(H) || {}), e.edits);
      if (canon(re) !== canon(e) || e.slots[ed.slot] !== ed.part) eBad.push(H.id); }
    T.ok(d.id + ' P2: editLog keeps a house\'s edits as deltas by slot, and replay redoes it from its seed (' + eN + ' houses edited)', eN > 0 && !eBad.length, eBad.slice(0, 3).join(' '));
    const I = KMH.index(xs), q = KMH.query(I, { town: 'town', district: 'east' });
    T.ok(d.id + ' P2: a quest\'s query finds the kit\'s houses by town and district', q.length > 0 && q.every(id => I.houses[id].meta.district === 'east'));
    say('P2', 'ACTIVE: exportHouse ' + (IX ? 'with planned rooms (' + d.ix.sets.join(', ') + ')' : 'without rooms (the item is not planned by kits/interiors)') + ', editLog, replay, query');
  }
  /*</P2>*/

  /*<P4>*/
  if (skip.P4 === true) off('P4', 'no');
  else {
    const IMP = KMH.impostors(Hs);
    T.ok(d.id + ' P4: impostors: ' + Hs.length + ' houses as ' + Object.keys(IMP.classes).length + ' far cards', Object.keys(IMP.of).length === Hs.length && Object.keys(IMP.classes).length < Hs.length);
    let lay = 'impostors';
    if (d.layout) {
      let lBad = [], nEnt = 0; const items = [];
      Hs.forEach((H, i) => { const L = KMH.layout(E, H, d.layout); nEnt += L.entries.length; const c = KMH.layoutCheck(H, L); if (c.length) lBad.push(H.id + ': ' + c[0]); items.push({ lay: L, at: [i * 30, 0, 0], ry: (i % 4) * Math.PI / 2 }); });
      const G = KMH.instances(items, { E });
      T.ok(d.id + ' P4: layout gives every slot of ' + Hs.length + ' houses a frame in its lot, and instances group ' + nEnt + ' parts in ' + G.length + ' part x material groups',
        !lBad.length && G.reduce((a, g) => a + g.n, 0) === items.reduce((a, it) => a + it.lay.entries.filter(e => e.frame).length, 0) && G.length < nEnt, lBad.slice(0, 3).join(' || '));
      lay = 'layout, instances, impostors';
    } else if (!skip.P4) throw new Error(d.id + ': mod-p.js gives P4 no layout and no reason (skip.P4)');
    else T.skip(lineOf('\' P4: layout gives every slot of '));
    say('P4', 'ACTIVE: ' + lay + (d.layout ? '' : ' (layout skipped: ' + skip.P4 + ')'));
  }
  /*</P4>*/

  /*<P5>*/
  if (skip.P5) off('P5', skip.P5); else {
    const known = (d.p5 && d.p5.known) || (() => false);
    let nIt = 0, sound = 0, kn = 0; const unk = [];
    for (const H of Hs) { const it = H.interior; if (!it || !it.bodies || !it.bodies.length) continue; nIt++;
      const c = KMH.ix.check(it); if (!c.length) { sound++; continue; } const u = c.filter(m => !known(m, H)); if (u.length) unk.push(H.id + ': ' + u[0]); else kn++; }
    T.ok(d.id + ' P5: KMODHOUSE.ix.check on the kit\'s interiors: ' + sound + ' of ' + nIt + ' sound, ' + kn + ' with findings the kit\'s planner accepts (mod-p.js p5.known), none unexplained',
      nIt > 0 && !unk.length, unk.slice(0, 3).join(' || '));
    /* the planner's reach, which the helper's check stands in for: no more houses with an unreached room than the kit's own
       interiors test accepts (p5.unreached: a share, with its why in mod-p.js; default none) */
    if (IX) { let pBad = [], pN = 0; for (const H of Hs.filter((H, i) => i % 2 === 0)) { if (!H.interior || !H.interior.bodies || !H.interior.bodies.length) continue; pN++; const p = planOf(IX, H.interior); if (p.unr.length) pBad.push(H.id + ': unreached ' + p.unr[0]); }
      const lim = (d.p5 && d.p5.unreached) || 0;
      T.ok(d.id + ' P5: planned interiors reach every room (' + pBad.length + ' of ' + pN + ' houses with an unreached room; the kit accepts ' + Math.round(lim * 100) + '%)', pN > 0 && pBad.length <= lim * pN, pBad.slice(0, 3).join(' || ')); }
    say('P5', 'ACTIVE (check): ' + sound + '/' + nIt + ' sound, ' + kn + ' known findings; the interior builder stays the kit\'s own (migrating it changes every record)');
  }
  /*</P5>*/

  /*<P6>*/
  if (skip.P6) off('P6', skip.P6); else {
    const S = KMH.states(E, d.states || {});
    let bad = [], round = 0, nS = 0, mut = 0, plan = [], fallen = 0, nP = 0;
    for (const H of Hs.slice(0, Math.min(Hs.length, 30 * W.length))) {
      const before = canon(H);
      for (const st of [{ name: 'ruined', level: .5 }, { name: 'ruined', level: 1 }, 'worn', { name: 'reclaimed', level: .4 }, { name: 'building', level: .6 }]) {
        let R; nS++;
        try { R = S.apply(H, st); } catch (e) { bad.push(H.id + ' ' + (st.name || st) + ': throws ' + e.message); continue; }
        const v = S.validate(R); if (v.length) bad.push(H.id + ' ' + (st.name || st) + ': ' + v[0]);
        if (canon(S.base(R)) === canon(H)) round++;
        if (R.ruin) fallen += R.ruin.fallen.length;
        /* a ruin's interior, bodies or a rooms item (its fallen storeys' rooms gone: 60-modhouse-states), planned as the page plans it */
        const RI = R.interior;
        if (IX && R.ruin && RI && !RI.skip && ((RI.bodies && RI.bodies.length) || (RI.rooms && RI.rooms.length)) && nS % 7 === 0) { nP++; const p = planOf(IX, RI); if (p.unr.length) plan.push(H.id + ': unreached ' + p.unr[0]); }
      }
      if (canon(H) !== before) mut++;
    }
    T.ok(d.id + ' P6: every state of the kit\'s houses passes its rules and the kit\'s (' + nS + ' states)', !bad.length, bad.slice(0, 3).join(' || '));
    T.ok(d.id + ' P6: a state is a layer: undoing it gives the record back, and the record itself is never changed', round === nS && !mut, round + ' of ' + nS + ', ' + mut + ' changed');
    T.ok(d.id + ' P6: a ruin takes slots down (' + fallen + ' fallen) and ' + (nP ? 'its interior still plans, every room reached (' + nP + ' ruins planned)' : 'there is no planned interior to check (the kit\'s item is not planned here)'), fallen > 0 && !plan.length, plan.slice(0, 3).join(' || ') || 'nothing fell: mod-p.js states names no storey or roof slot');
    say('P6', 'ACTIVE: states(E, decl) ruined, worn, reclaimed, building');
  }
  /*</P6>*/

  /*<P9>*/
  if (skip.P9) off('P9', skip.P9); else {
    /* the kit's materials.json, or several merged in order (a kit drawing in another's sets: Qiblai in Xanadu's) */
    const M = d.materials, mats = { families: {} };
    for (const f of [].concat(M.file)) Object.assign(mats.families, JSON.parse(fs.readFileSync(rp(f), 'utf8')).families || {});
    const has = lib => fs.existsSync(rp('core/materials/library/' + lib)) || fs.existsSync(rp('core/materials/' + lib)) || fs.existsSync(rp('core/materials/patterns/' + lib.replace(/^patterns\//, '')));
    const pals = typeof M.palettes === 'function' ? M.palettes(E) : M.palettes;
    const gaps = KMH.materialGaps(E, { families: mats.families || {}, palettes: pals, has, infer: M.infer });
    const { undeclared } = KMH.partRoles(E, { infer: M.infer });
    /* KITP_OWED: a staging file of prompt blocks not yet merged into PROMPTS-NEEDED.md (a kit's adoption in progress) */
    const need = fs.readFileSync(rp('core/materials/PROMPTS-NEEDED.md'), 'utf8') + (process.env.KITP_OWED && fs.existsSync(process.env.KITP_OWED) ? fs.readFileSync(process.env.KITP_OWED, 'utf8') : '');
    /* paletteOf(H): the palette a house draws in; one the kit does not declare is a gap of its own */
    if (M.paletteOf) for (const pn of new Set(Hs.map(H => M.paletteOf(H)))) if (!(pn in pals)) gaps.push({ palette: pn, role: null, why: 'paletteOf names an undeclared palette' });
    /* wire {gapId: library set}: a gap the library already answers (a family to add and bind, no texture to make); the set must exist */
    const wire = M.wire || {}, wired = gaps.filter(g => wire[gapId(d, g)] && has(wire[gapId(d, g)]));
    const owed = gaps.filter(g => need.indexOf(gapId(d, g)) < 0 && wired.indexOf(g) < 0);
    T.ok(d.id + ' P9: every part has its material roles (' + Object.keys(E.PARTS).length + ' parts) and every gap is owed in core/materials/PROMPTS-NEEDED.md (' + gaps.length + ' gaps)',
      !undeclared.filter(p => (E.PARTS[p].tris | 0) > 0).length && !owed.length, undeclared.filter(p => (E.PARTS[p].tris | 0) > 0).slice(0, 4).concat(owed.slice(0, 4).map(g => gapId(d, g) + ' ' + g.why)).join(' || '));
    say('P9', 'ACTIVE: ' + Object.keys(pals).length + ' palettes, ' + gaps.length + ' gaps' + (gaps.length ? ' (' + [...new Set(gaps.map(g => g.why))].join(', ') + ')' : '') +
      (wired.length ? '; ' + wired.length + ' answered by the library (mod-p.js wire: ' + [...new Set(wired.map(g => wire[gapId(d, g)]))].join(', ') + ')' : ''));
  }
  /*</P9>*/

  /*<P10>*/
  if (skip.P10) off('P10', skip.P10); else {
    const F = d.facade, parts = F.parts ? Object.fromEntries(Object.entries(E.PARTS).filter(([id, p]) => F.parts(id, p))) : E.PARTS;
    let bad = [], nf = 0;
    for (const H of Hs) { if (!Object.keys(H.slots).some(s => /^[A-Za-z]+\.\d+\.\d+$/.test(s))) continue; nf++;
      const c = KMH.facade.clearance(H, parts, { groundProj: F.groundProj, gap: F.gap }); if (c.length) bad.push(H.id + ': ' + c[0]); }
    T.ok(d.id + ' P10: facade.clearance holds on the kit\'s facades (' + nf + ' houses)', nf > 0 && !bad.length, bad.slice(0, 3).join(' || '));
    let bBad = 0, nB = 0; for (const H of Hs) { const st = (H.frame.hs || []).map((h, i, a) => ({ y: (H.frame.plinth || 0) + a.slice(0, i).reduce((x, y) => x + y, 0), h })); if (!st.length) continue; nB++; const B = KMH.facade.bands(st); if (B[0].kind !== 'plinth' || B[B.length - 1].kind !== 'cornice' || B.length !== st.length + 1) bBad++; }
    T.ok(d.id + ' P10: facade.bands reads the kit\'s storeys (a plinth, a string course between storeys, a cornice): ' + (nB ? nB + ' houses' : 'no frame gives storey heights (frame.hs), nothing to read'), !bBad, bBad);
    say('P10', 'ACTIVE (check): clearance, bands; rhythm, family and fill stay the kit\'s own (no kit migrated, PROPOSALS.md P10)');
  }
  /*</P10>*/

  /*<P11>*/
  if (skip.P11) off('P11', skip.P11); else {
    const S11 = d.stack; let placed = 0, tried = 0; const bad = [];
    for (let i = 0; i < 40 && placed < 8; i++) {
      const host = S11.host(E, i); if (!host) continue; tried++;
      const it = host.interior, decks = S11.decks ? S11.decks(host) : KMH.stack.decks(it, { stair: S11.stair(host) });
      if (!decks.length) continue;
      const kid = KMH.stack.place(E, host, decks[0], { wealth: S11.child, seed: KRAND.hash(i, 11), tries: 24, margin: S11.margin == null ? .3 : S11.margin });
      if (!kid) continue; placed++;
      const c = KMH.stack.check({ host, hostItem: S11.item ? S11.item(host) : it, decks, kids: [kid] }, { access: S11.decks ? undefined : { stair: S11.stair(host) } });
      if (c.length) bad.push(host.id + ': ' + c[0]);
    }
    T.ok(d.id + ' P11: a ' + S11.child + ' house stands on a host\'s deck, within its load, reached from the street (' + placed + ' stacks of ' + tried + ' hosts)', placed > 0 && !bad.length, bad.slice(0, 3).join(' || ') || 'none placed');
    say('P11', 'ACTIVE: ' + placed + ' stacks');
  }
  /*</P11>*/

  say('P7', skip.P7 || 'SKIP: the Godot draw list is its own work (DRAWLIST.md; Yuni only)');
  say('P8', skip.P8 || 'SKIP: the player builder rides on P7 (Yuni only)');
  console.log('-- ' + d.id + ' adoption:');
  for (const p of P) console.log('   ' + p.padEnd(4) + (status[p] || ('SKIP: ' + (skip[p] || '?'))));
  T.done();
  return status;
}
/* a material gap's id in PROMPTS-NEEDED.md */
function gapId(d, g) { return g.lib || (d.id + ':' + (g.palette || '-') + '.' + (g.role || g.part)); }

module.exports = { run, digest, boot, engine, houses, gapId, HELPERS };
if (require.main === module) {
  const a = process.argv.slice(2);
  if (a[0] === '--digest') {
    boot(a[2] === '1' ? HELPERS : []);
    const d = require(path.resolve(a[1]));
    console.log(digest(d, 40));
  } else if (a.length === 1) run(a[0]);
  /* each kit in its own process: the interiors core and the records are globals */
  else for (const f of a) { try { cp.execFileSync(process.execPath, [__filename, f], { stdio: 'inherit' }); } catch (e) { process.exitCode = 1; } }
}
