/* core/quest/roles.js: KQUEST_ROLES, opt-in role-flag & conditional dialogue/activity registry ([G data]).
   Validates core/quest/role_flags.json and core/quest/roles/<site>.json, enforcing that every role flag defaults to
   false and every site gate defines a generic stranger fallback dialogue and behavior. */
(function () {
  'use strict';

  const FLAG_KINDS = ['origin', 'quest', 'event', 'standing'];
  const GATE_CATEGORIES = ['dialogue', 'activity', 'access', 'item', 'dialogue_and_activity'];
  const FLAG_ID_RE = /^(origin|quest|event|standing)\.[a-z0-9_]+$/;
  const GATE_ID_RE = /^[a-z0-9_]+\.[a-z0-9_]+$/;

  function isObj(x) { return x != null && typeof x === 'object' && !Array.isArray(x); }
  function isStr(x) { return typeof x === 'string' && x.length > 0; }
  function isStrArr(x) { return Array.isArray(x) && x.every(isStr); }

  function validateFlag(f) {
    const errs = [];
    if (!isObj(f)) return ['a role flag must be an object'];
    const id = isStr(f.id) ? f.id : '(no id)';
    const e = m => errs.push(id + ': ' + m);
    if (!isStr(f.id) || !FLAG_ID_RE.test(f.id)) e('id must match <kind>.<snake_slug>');
    if (FLAG_KINDS.indexOf(f.kind) < 0) e('kind must be one of ' + FLAG_KINDS.join(', '));
    else if (isStr(f.id) && f.id.indexOf(f.kind + '.') !== 0) e('id prefix must match kind ' + f.kind);
    if (!isStr(f.title)) e('title is required');
    if (!isStr(f.summary)) e('summary is required');
    if (!isObj(f.source)) e('source object is required');
    if (!isStrArr(f.sites) || !f.sites.length) e('sites must be a non-empty array of site ids');
    if (f.default !== false) e('default must be explicitly false (opt-in only)');
    if (f.mutually_exclusive_with != null && !isStrArr(f.mutually_exclusive_with)) e('mutually_exclusive_with must be string[]');
    if (!isStrArr(f.refs) || !f.refs.length) e('refs must be a non-empty array of repo-relative paths');
    else if (f.refs.some(p => /^[a-zA-Z]:|^\/|\\/.test(p))) e('refs must be repo-relative with /');
    return errs;
  }

  function validateFlags(list) {
    if (!Array.isArray(list)) return ['role_flags must be an array'];
    const errs = [], seen = {};
    for (const f of list) {
      for (const m of validateFlag(f)) errs.push(m);
      if (isObj(f) && isStr(f.id)) {
        if (seen[f.id]) errs.push(f.id + ': duplicate flag id');
        seen[f.id] = true;
      }
    }
    return errs;
  }

  function validateGate(g, knownFlags) {
    const errs = [];
    if (!isObj(g)) return ['a role gate must be an object'];
    const id = isStr(g.gate_id) ? g.gate_id : '(no gate_id)';
    const e = m => errs.push(id + ': ' + m);
    if (!isStr(g.gate_id) || !GATE_ID_RE.test(g.gate_id)) e('gate_id must match <site_prefix>.<snake_slug>');
    if (!isStr(g.site)) e('site is required');
    if (!isStr(g.target_npc_or_prop)) e('target_npc_or_prop is required');
    if (GATE_CATEGORIES.indexOf(g.category) < 0) e('category must be one of ' + GATE_CATEGORIES.join(', '));
    const hasAll = Array.isArray(g.requires_all) && g.requires_all.length > 0;
    const hasAny = Array.isArray(g.requires_any) && g.requires_any.length > 0;
    if (!hasAll && !hasAny) e('must declare non-empty requires_all or requires_any');
    for (const k of ['requires_all', 'requires_any', 'forbids']) {
      if (g[k] != null) {
        if (!isStrArr(g[k])) e(k + ' must be string[]');
        else if (knownFlags) for (const fid of g[k]) if (!knownFlags[fid]) e(k + ' references unknown flag ' + fid);
      }
    }
    if (!isObj(g.when_active) || !isStr(g.when_active.dialogue_key)) e('when_active.dialogue_key is required');
    if (!isObj(g.fallback) || !isStr(g.fallback.dialogue_key) || !isStr(g.fallback.behavior))
      e('fallback must declare non-empty dialogue_key and behavior (generic stranger fallback)');
    return errs;
  }

  function validateGates(list, flagList) {
    if (!Array.isArray(list)) return ['site roles must be an array'];
    const known = {};
    if (Array.isArray(flagList)) for (const f of flagList) if (isObj(f) && isStr(f.id)) known[f.id] = true;
    const errs = [], seen = {};
    for (const g of list) {
      for (const m of validateGate(g, flagList ? known : null)) errs.push(m);
      if (isObj(g) && isStr(g.gate_id)) {
        if (seen[g.gate_id]) errs.push(g.gate_id + ': duplicate gate_id');
        seen[g.gate_id] = true;
      }
    }
    return errs;
  }

  function evaluateGate(gate, activeSet) {
    if (!isObj(gate) || !activeSet) return false;
    const has = id => !!activeSet[id];
    if (Array.isArray(gate.forbids) && gate.forbids.some(has)) return false;
    if (Array.isArray(gate.requires_all) && gate.requires_all.length > 0 && !gate.requires_all.every(has)) return false;
    if (Array.isArray(gate.requires_any) && gate.requires_any.length > 0 && !gate.requires_any.some(has)) return false;
    return true;
  }

  const KQUEST_ROLES = {
    FLAG_KINDS, GATE_CATEGORIES, validateFlag, validateFlags, validateGate, validateGates, evaluateGate
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = KQUEST_ROLES;
  globalThis.KQUEST_ROLES = KQUEST_ROLES;
})();
