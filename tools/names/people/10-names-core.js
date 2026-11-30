/* ==================== tools/names/people 10: the people's names, the drawing (plain data, [G data]; a DEMO) ==================== */
/* core/simulation/PROPOSAL-NAMES.md section 4. A culture is a record (20-names-cultures.js): lists of finished name parts,
   each [form, gloss] or [form, gloss, sex], and weighted patterns that say how the parts are put together. Nothing here
   touches three.js or the DOM, and every draw comes from core/rand: a person's name is a hash of (world, culture, the
   person's stable id), so the same person has the same name on every page and in Godot, and naming one person moves no
   one else's.

     KNAMES.def(rec)                                 register a culture record
     KNAMES.person(culture, world, id, opt)          -> {name, gloss, parts:[{slot, form, gloss}], culture, sex, rank}
        opt.sex   'f' | 'm' (default: drawn, for a gendered culture)
        opt.rank  a key the culture's patterns may ask for ('noble', 'slave', 'outsider'...; default 'common')
        opt.kin   {father, mother, clan, house}: names already drawn for kin (a person record or a string); a pattern's
                  =father takes it, or, with no kin given, draws a stand-in from the person's own stream
     KNAMES.ops                                      the string operations a pattern may ask for (each has a GDScript twin)

   A pattern is a string of tokens, read left to right:
     slot          draw a part from the list `slot` (a part marked f or m is drawn only for that sex)
     'text'        literal text
     =father       a kin's given name (see opt.kin); =mother, =clan, =house the same
     prefix +      glue to the token before (no space); prefix - joins with a hyphen
     suffix :op    run op on this token's form (mutate, cap, elide...); ^ before a slot: a harmony part, its form
                   [back, front] chosen by the vowels of the token before it */
var KNAMES = (typeof KNAMES !== 'undefined' && KNAMES) || {};
KNAMES.CULTURES = KNAMES.CULTURES || {};
KNAMES.def = function (rec) { KNAMES.CULTURES[rec.id] = rec; return rec; };

KNAMES.idHash = function (s) {   /* FNV-1a over UTF-16 code units, as KHAMLET.idHash */
  var h = 0x811c9dc5; s = String(s);
  for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; }
  return h | 0;
};

KNAMES.ops = {
  cap: function (w) { return w ? w.charAt(0).toUpperCase() + w.slice(1) : w; },
  lower: function (w) { return w.toLowerCase(); },
  /* the Kimr taking mutation (lore/kimr-tongue.md section 4): the culture's `mutate` table, longest initial first */
  mutate: function (w, rec) {
    var T = rec.mutate || {}, keys = Object.keys(T).sort(function (a, b) { return b.length - a.length; }), lw = w.toLowerCase();
    for (var i = 0; i < keys.length; i++) {
      var k = keys[i];
      if (k === 'V') { if (/^[aeiouwy]/i.test(lw)) return KNAMES.ops.cap(T.V + lw); continue; }
      if (lw.indexOf(k) === 0) return KNAMES.ops.cap(T[k] + lw.slice(k.length));
    }
    return w;
  },
  /* the Legion cant (Hajlandsk): the first word's final vowel drops at the join */
  elide: function (w) { return w.replace(/[aeiouy]$/i, ''); }
};

KNAMES.vclass = function (w, rec) {   /* 'b' or 'f': the last harmony vowel of w, by the culture's harmony sets */
  var H = rec.harmony; if (!H) return 'b';
  for (var i = w.length - 1; i >= 0; i--) { var c = w.charAt(i).toLowerCase(); if (H.front.indexOf(c) >= 0) return 'f'; if (H.back.indexOf(c) >= 0) return 'b'; }
  return 'b';
};

KNAMES.person = function (culture, world, id, opt) {
  opt = opt || {};
  var rec = KNAMES.CULTURES[culture]; if (!rec) return null;
  var K = KRAND, seed = K.hash(K.child(K.child(world >>> 0, 'names'), culture), KNAMES.idHash(id)), s = K.stream(seed);
  var sex = opt.sex || (rec.gendered === false ? null : (s.next() < 0.5 ? 'f' : 'm'));
  var rank = opt.rank || 'common';
  /* a rank's own patterns if it has any, else the commoners' (patterns with no rank) */
  var pats = rec.patterns.filter(function (p) { return p.rank === rank && (!p.sex || p.sex === sex); });
  if (!pats.length) pats = rec.patterns.filter(function (p) { return !p.rank && (!p.sex || p.sex === sex); });
  var tot = 0; pats.forEach(function (p) { tot += p.w == null ? 1 : p.w; });
  var r = s.next() * tot, pat = pats[pats.length - 1];
  for (var i = 0; i < pats.length; i++) { r -= pats[i].w == null ? 1 : pats[i].w; if (r < 0) { pat = pats[i]; break; } }
  var parts = [], out = '', used = {};
  /* a part is not drawn twice into one name (no Dīpüdīpü, no man his own father): the next one on the list is taken */
  var draw = function (slot, want) {
    var L = (rec.lists[slot] || []).filter(function (e) { return !e[2] || !want || e[2] === want; });
    if (!L.length) return ['?' + slot, '(no list ' + slot + ')'];
    var i0 = Math.floor(s.next() * L.length) % L.length, e = L[i0];
    for (var k = 0; k < L.length && used[String(L[(i0 + k) % L.length][0]).toLowerCase()]; k++) e = L[(i0 + k + 1) % L.length];
    used[String(e[0]).toLowerCase()] = true;
    return e;
  };
  /* a + inside a token starts a glued token: '=father+sn' is '=father +sn' */
  var src = pat.p.replace(/'[^']*'|[^\s']+/g, function (t) { return t.charAt(0) === "'" ? t : t.replace(/(.)\+/g, '$1 +'); });
  src.match(/(?:[+\-]?'[^']*'|\S+)/g).forEach(function (tok) {
    var glue = ' ';
    if (tok.charAt(0) === '+') { glue = ''; tok = tok.slice(1); } else if (tok.charAt(0) === '-') { glue = '-'; tok = tok.slice(1); }
    var op = null, m = /^(.*?):([a-z]+)$/.exec(tok); if (m && tok.charAt(0) !== "'") { tok = m[1]; op = m[2]; }
    var form, gloss, slot = tok;
    if (tok.charAt(0) === "'") { form = tok.slice(1, -1); gloss = null; slot = 'text'; }
    else if (tok.charAt(0) === '=') {   /* kin */
      var who = tok.slice(1), k = opt.kin && opt.kin[who];
      if (k) { form = typeof k === 'string' ? k : (k.given || k.name); gloss = who + "'s name"; }
      else { var e = draw(rec.kin && rec.kin[who] || 'given', who === 'mother' ? 'f' : who === 'father' ? 'm' : null); form = e[0]; gloss = who + ': ' + e[1]; }
    } else if (tok.charAt(0) === '^') {
      slot = tok.slice(1); var hp = draw(slot), prev = parts.length ? parts[parts.length - 1].form : '';
      form = KNAMES.vclass(prev, rec) === 'f' ? hp[0][1] : hp[0][0]; gloss = hp[1];
    } else { var d = draw(tok, tok === rec.givenSlot || rec.sexed && rec.sexed.indexOf(tok) >= 0 ? sex : null); form = d[0]; gloss = d[1]; }
    if (op === 'elide' && parts.length) { out = KNAMES.ops.elide(out); parts[parts.length - 1].form = KNAMES.ops.elide(parts[parts.length - 1].form); }
    else if (op) form = KNAMES.ops[op](form, rec);
    out += (out ? glue : '') + form;
    parts.push({ slot: slot, form: form, gloss: gloss });
  });
  var given = parts.length ? parts[0].form : '';
  return { name: out, given: given, gloss: parts.filter(function (p) { return p.gloss; }).map(function (p) { return p.gloss; }).join(' + '),
    parts: parts, culture: culture, sex: sex, rank: rank, pattern: pat.note || pat.p };
};

if (typeof module !== 'undefined') module.exports = KNAMES;
