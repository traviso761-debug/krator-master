/* core/quest/quest.js: KQUEST, quest hooks as records ([G data]: no three.js, no DOM, no Math.random).
   A hook is a premise a place offers the player (README.md): an id, a site, a HUD title, a kind, a giver and steps
   placed by plan references ({lot}, {deck}, {camp}, {body}, {house}, {farm}, {lift}, {cavern}, or {xyz} where no plan id
   exists), needs, rewards, refs and tags. The hooks themselves live in core/quest/hooks/<site>.json. */
(function () {
  'use strict';

  const KINDS = ['fetch', 'deliver', 'escort', 'hunt', 'investigate', 'rescue', 'diplomacy', 'craft', 'explore',
    'bounty', 'rite'];
  const AT_KEYS = ['lot', 'deck', 'camp', 'body', 'house', 'farm', 'lift', 'cavern', 'xyz'];
  const ID_RE = /^q-[a-z0-9]+(?:-[a-z0-9]+)*$/;

  function isObj(x) { return x != null && typeof x === 'object' && !Array.isArray(x); }
  function isStr(x) { return typeof x === 'string' && x.length > 0; }
  function isNum(x) { return typeof x === 'number' && isFinite(x); }

  /* the one plan reference an `at` names: [key, value] or null */
  function atKey(at) {
    if (!isObj(at)) return null;
    const keys = Object.keys(at).filter(k => AT_KEYS.indexOf(k) >= 0);
    if (keys.length !== 1) return null;
    return [keys[0], at[keys[0]]];
  }

  function checkAt(at, where, errs) {
    const k = atKey(at);
    if (!k) { errs.push(where + ': `at` must name exactly one of ' + AT_KEYS.join(', ')); return; }
    if (k[0] === 'xyz') {
      if (!Array.isArray(k[1]) || k[1].length !== 3 || !k[1].every(isNum)) errs.push(where + ': xyz must be [x, y, z]');
    } else if (!isStr(k[1])) errs.push(where + ': ' + k[0] + ' must be a plan id string');
    if (k[0] === 'lift' && at.end != null && ['top', 'foot'].indexOf(at.end) < 0) errs.push(where + ': lift end is top or foot');
  }

  /* validate(hook) -> [errors] (empty when the record is sound) */
  function validate(h) {
    const errs = [];
    if (!isObj(h)) return ['a hook must be an object'];
    const id = isStr(h.id) ? h.id : '(no id)';
    const e = m => errs.push(id + ': ' + m);
    if (!isStr(h.id) || !ID_RE.test(h.id)) e('id must be q-<site>-<slug> in lower case');
    if (!isStr(h.site)) e('site is required');
    else if (isStr(h.id) && h.id.indexOf('q-' + h.site + '-') !== 0) e('id must start with q-' + h.site + '-');
    if (!isStr(h.title)) e('title is required');
    if (KINDS.indexOf(h.kind) < 0) e('kind ' + JSON.stringify(h.kind) + ' is not one of ' + KINDS.join(', '));
    if (!isObj(h.giver) || !isStr(h.giver.role)) e('giver.role is required');
    else checkAt(h.giver.at, id + ' giver', errs);
    if (!isStr(h.premise)) e('premise is required');
    if (!Array.isArray(h.steps) || !h.steps.length) e('steps must be a non-empty array');
    else h.steps.forEach((s, i) => {
      if (!isObj(s) || !isStr(s.do)) e('step ' + i + ' needs `do`');
      else checkAt(s.at, id + ' step ' + i, errs);
    });
    if (h.needs != null && (!Array.isArray(h.needs) || !h.needs.every(isStr))) e('needs must be an array of strings');
    if (!isObj(h.rewards)) e('rewards is required (an object)');
    else {
      const r = h.rewards;
      if (r.money_talent != null && !(isNum(r.money_talent) && r.money_talent >= 0)) e('rewards.money_talent must be a number >= 0');
      if (r.goods != null && (!isObj(r.goods) || !Object.keys(r.goods).every(g => isNum(r.goods[g]) && r.goods[g] > 0)))
        e('rewards.goods must be {good: kg > 0}');
      if (r.standing != null && (!isObj(r.standing) || !Object.keys(r.standing).every(f => isNum(r.standing[f]))))
        e('rewards.standing must be {faction: n}');
      if (r.item != null && !isStr(r.item)) e('rewards.item must be a string');
    }
    if (!Array.isArray(h.refs) || !h.refs.every(isStr)) e('refs must be an array of repo-relative paths');
    else if (h.refs.some(p => /^[a-zA-Z]:|^\/|\\/.test(p))) e('refs must be repo-relative with /');
    if (!Array.isArray(h.tags) || !h.tags.every(isStr)) e('tags must be an array of strings');
    return errs;
  }

  /* every `at` a hook names, giver first */
  function ats(h) {
    const out = [];
    if (isObj(h.giver) && h.giver.at) out.push(['giver', h.giver.at]);
    (Array.isArray(h.steps) ? h.steps : []).forEach((s, i) => { if (isObj(s) && s.at) out.push(['step ' + i, s.at]); });
    return out;
  }

  /* validateAll(list, resolve?) -> [errors]: each record, unique ids, and (given resolve(at) -> bool) every at */
  function validateAll(list, resolve) {
    if (!Array.isArray(list)) return ['the hooks must be an array'];
    const errs = [], seen = {};
    for (const h of list) {
      for (const m of validate(h)) errs.push(m);
      if (isObj(h) && isStr(h.id)) {
        if (seen[h.id]) errs.push(h.id + ': duplicate id');
        seen[h.id] = true;
      }
      if (typeof resolve === 'function' && isObj(h))
        for (const [where, at] of ats(h)) if (!resolve(at)) errs.push((h.id || '(no id)') + ' ' + where + ': ' + JSON.stringify(at) + ' does not resolve');
    }
    return errs;
  }

  function bySite(list, site) { return (list || []).filter(h => h && h.site === site); }

  function find(arr, key, v) {
    if (!Array.isArray(arr)) return null;
    for (const e of arr) if (e && e[key] === v) return e;
    return null;
  }
  function pt(e, y) { return isNum(e.x) && isNum(e.z) ? {x: e.x, y: isNum(y) ? y : (isNum(e.y) ? e.y : 0), z: e.z} : null; }

  /* resolveAt(at, plan) -> {x, y, z} or null, against a Pinnacle-shaped plan (godot/data/pinnacle_rock/plan.json):
     lot plan.town.lots[].id; deck plan.roost.decks[].id; camp plan.camps[].id (y the mean of its tents');
     body plan.rock[].id (y its top); house plan.garden.houses[].tag; farm plan.farms.houses[].id or
     plan.farms.fields[].id; lift plan.roost.lifts[].id (its capstan, or its foot with end: 'foot'); cavern a part of
     plan.cavern (door, hall: its floor's middle, well: its foot); xyz as given. */
  function resolveAt(at, plan) {
    const k = atKey(at);
    if (!k || !plan) return null;
    const [key, v] = k;
    if (key === 'xyz') return Array.isArray(v) && v.length === 3 && v.every(isNum) ? {x: v[0], y: v[1], z: v[2]} : null;
    if (key === 'lot') { const e = find(plan.town && plan.town.lots, 'id', v); return e ? pt(e) : null; }
    if (key === 'deck') { const e = find(plan.roost && plan.roost.decks, 'id', v); return e ? pt(e) : null; }
    if (key === 'house') { const e = find(plan.garden && plan.garden.houses, 'tag', v); return e ? pt(e) : null; }
    if (key === 'body') { const e = find(plan.rock, 'id', v); return e ? pt(e, e.top) : null; }
    if (key === 'camp') {
      const e = find(plan.camps, 'id', v);
      if (!e) return null;
      const ys = (e.tents || []).map(t => t && t.y).filter(isNum);
      return pt(e, ys.length ? ys.reduce((a, b) => a + b, 0) / ys.length : 0);
    }
    if (key === 'farm') {
      const f = plan.farms || {};
      const e = find(f.houses, 'id', v) || find(f.fields, 'id', v);
      return e ? pt(e) : null;
    }
    if (key === 'lift') {
      const e = find(plan.roost && plan.roost.lifts, 'id', v);
      if (!e) return null;
      const end = at.end === 'foot' ? e.foot : (e.capstan || e.root);
      return end ? pt(end) : null;
    }
    if (key === 'cavern') {
      const C = plan.cavern;
      if (!C) return null;
      if (v === 'door') return C.door ? pt(C.door, C.y && C.y.door) : null;
      if (v === 'well') return C.well && Array.isArray(C.well.c) ? {x: C.well.c[0], y: C.hall ? C.hall.y : C.well.y0, z: C.well.c[1]} : null;
      if (v === 'hall' && C.hall && Array.isArray(C.hall.poly) && C.hall.poly.length) {
        const P = C.hall.poly, n = P.length;
        return {x: P.reduce((a, q) => a + q[0], 0) / n, y: C.hall.y, z: P.reduce((a, q) => a + q[1], 0) / n};
      }
      return null;
    }
    return null;
  }

  const KQUEST = {KINDS, AT_KEYS, validate, validateAll, bySite, resolveAt, atKey, ats};
  if (typeof module !== 'undefined' && module.exports) module.exports = KQUEST;
  globalThis.KQUEST = KQUEST;
})();
