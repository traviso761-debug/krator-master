/* ==================== core/names 10: the people's names, the drawing (plain data, [G data]) ==================== */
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
                   [back, front] chosen by the vowels of the token before it
     ~ before a slot  prefer a part that alliterates with the name's first part (the first letter of its search key, after the
                   token's op), any part when none does (the Kimr extend their names with alliterating deeds when they can) */
var KNAMES = (typeof KNAMES !== 'undefined' && KNAMES) || {};
KNAMES.CULTURES = KNAMES.CULTURES || {};
KNAMES.def = function (rec) { KNAMES.CULTURES[rec.id] = rec; return rec; };
KNAMES.GEN = KNAMES.GEN || {};
/* a record's list from its hand entries (canon and checked forms, first) and the generated ones not already among them */
KNAMES.gen = function (culture, slot, hand) {
  var out = (hand || []).slice(), have = {};
  out.forEach(function (e) { have[String(e[0]).toLowerCase()] = true; });
  var G = KNAMES.GEN[culture] && KNAMES.GEN[culture][slot];
  (G || []).forEach(function (e) { if (!have[String(e[0]).toLowerCase()]) { have[String(e[0]).toLowerCase()] = true; out.push(e); } });
  return out;
};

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
  elide: function (w) { return w.replace(/[aeiouy]$/i, ''); },
  /* the Hill People's definite (Hilmanisht): a father's name as Marku, Pitri: -ër > -ri, -u after k g h, -i after another consonant */
  def: function (w) {
    if (!w || /[aeiouyë]$/i.test(w)) return w;
    if (/ër$/.test(w)) return w.slice(0, -2) + 'ri';
    return w + (/[kgh]$/.test(w) ? 'u' : 'i');
  }
};

KNAMES.vclass = function (w, rec) {   /* 'b' or 'f': the last harmony vowel of w, by the culture's harmony sets; neutral vowels
                                         (Finnic i, e) are passed over, and a word of neutral vowels only takes H.none (default 'b') */
  var H = rec.harmony; if (!H) return 'b';
  for (var i = w.length - 1; i >= 0; i--) { var c = w.charAt(i).toLowerCase(); if (H.front.indexOf(c) >= 0) return 'f'; if (H.back.indexOf(c) >= 0) return 'b'; }
  return H.none || 'b';
};

/* Typing and searching (the owner, 2026-11-30: special letters hard to type). Two steps:
     KNAMES.typed(form, rec)  the spelling with each special consonant or vowel letter written as the culture's digraph (rec.typed:
                              {letter: digraph}, applied in one pass, so a digraph is never rewritten again); vowel marks stay
     KNAMES.key(form)         the search and sort key: typed letters, every mark stripped (NFD), apostrophes and hyphens dropped,
                              lower case: what a player types to find the name, and the order names sort in */
KNAMES.typed = function (w, rec) {
  var T = rec && rec.typed; if (!T) return w;
  var keys = Object.keys(T).sort(function (a, b) { return b.length - a.length; });   /* longest first: Jamṭōkku's tz' before its t */
  var s = String(w).normalize('NFC'), out = '', i = 0;
  while (i < s.length) {
    var hit = null;
    for (var k = 0; k < keys.length && !hit; k++) {
      var seg = s.substr(i, keys[k].length);
      if (seg === keys[k] || seg.toLowerCase() === keys[k]) hit = [keys[k], seg];
    }
    if (!hit) { out += s.charAt(i++); continue; }
    var r = T[hit[0]];
    if (hit[1] !== hit[0] && hit[1].charAt(0) !== hit[1].charAt(0).toLowerCase() && r.length) r = r.charAt(0).toUpperCase() + r.slice(1);   /* a capital: a capital digraph */
    out += r; i += hit[0].length;
  }
  return out;
};
KNAMES.key = function (w) {
  return String(w).normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[ʻʼ'’\-]/g, '')
    .replace(/ł/g, 'l').replace(/ŋ/g, 'ng').replace(/đ/g, 'd').replace(/ı/g, 'i').replace(/[ɓ]/g, 'b').replace(/[ɗ]/g, 'd')
    .replace(/ø/g, 'o').replace(/æ/g, 'ae').toLowerCase().replace(/[^a-z ]+/g, ' ').replace(/\s+/g, ' ').trim();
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
  var parts = [], out = '', tout = '', used = {};
  /* a part is not drawn twice into one name (no Dīpüdīpü, no man his own father): the next one on the list is taken */
  var draw = function (slot, want, keep) {
    var L = (rec.lists[slot] || []).filter(function (e) { return !e[2] || !want || e[2] === want; });
    if (keep) { var L2 = L.filter(keep); if (L2.length) L = L2; }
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
    var allit = false; if (tok.charAt(0) === '~') { allit = true; tok = tok.slice(1); }
    var op = null, m = /^(.*?):([a-z]+)$/.exec(tok); if (m && tok.charAt(0) !== "'") { tok = m[1]; op = m[2]; }
    var form, gloss, slot = tok;
    if (tok.charAt(0) === "'") { form = tok.slice(1, -1); gloss = null; slot = 'text'; }
    else if (tok.charAt(0) === '=') {   /* kin */
      var who = tok.slice(1), k = opt.kin && opt.kin[who];
      if (k) { form = typeof k === 'string' ? k : (k.given || k.name); gloss = who + "'s name"; }
      else { var e = draw(rec.kin && rec.kin[who] || 'given', who === 'mother' ? 'f' : who === 'father' ? 'm' : null); form = e[0]; gloss = who + ': ' + e[1]; }
    } else if (tok.charAt(0) === '@') {   /* @slot: the fourth field of the part already drawn from slot (a Mōlü-che lineage's thump figure) */
      slot = tok.slice(1); var pv = null;
      for (var q = parts.length - 1; q >= 0; q--) if (parts[q].slot === slot) { pv = parts[q]; break; }
      form = pv && pv.extra ? pv.extra[0] : '?' + slot; gloss = pv && pv.extra ? pv.extra[1] : '(no ' + slot + ' drawn)';
    } else if (tok.charAt(0) === '^') {
      slot = tok.slice(1); var hp = draw(slot), prev = parts.length ? parts[parts.length - 1].form : '';
      form = KNAMES.vclass(prev, rec) === 'f' ? hp[0][1] : hp[0][0]; gloss = hp[1];
    } else {
      var keep = null;
      if (allit && parts.length) { var ini = KNAMES.key(parts[0].form).charAt(0), op0 = op;
        keep = function (e) { return KNAMES.key(op0 && op0 !== 'elide' ? KNAMES.ops[op0](e[0], rec) : e[0]).charAt(0) === ini; }; }
      var d = draw(tok, tok === rec.givenSlot || rec.sexed && rec.sexed.indexOf(tok) >= 0 ? sex : null, keep); form = d[0]; gloss = d[1]; var extra = d[3] || null; }
    if (op === 'elide' && parts.length) { out = KNAMES.ops.elide(out); parts[parts.length - 1].form = KNAMES.ops.elide(parts[parts.length - 1].form); }
    else if (op) form = KNAMES.ops[op](form, rec);
    /* typed part by part: literal text and @ labels (English, as "of the Viridian Thought") are left as written, as are rec.plain slots */
    var plain = slot === 'text' || tok.charAt(0) === '@' || (rec.plain && rec.plain.indexOf(slot) >= 0);
    tout += (out ? glue : '') + (plain ? form : KNAMES.typed(form, rec));
    out += (out ? glue : '') + form;
    parts.push({ slot: slot, form: form, gloss: gloss, extra: extra || null, glue: parts.length ? glue : '' }); extra = null;
  });
  /* the given name: the record's givenSlot part (else the first) with the parts glued straight onto it (Ā+mūnu: Āmūnu), so a
     child's =father is the father's own name, not the first piece of a compound or a mark before it (Jamṭōkku's Ah) */
  var gi = 0; for (var q = 0; q < parts.length; q++) if (rec.givenSlot && parts[q].slot === rec.givenSlot) { gi = q; break; }
  var given = parts.length ? parts[gi].form : '', typed = tout;
  for (var q2 = gi + 1; q2 < parts.length && parts[q2].glue === ''; q2++) given += parts[q2].form;
  return { name: out, typed: typed, key: KNAMES.key(typed), given: given, gloss: parts.filter(function (p) { return p.gloss; }).map(function (p) { return p.gloss; }).join(' + '),
    parts: parts, culture: culture, sex: sex, rank: rank, pattern: pat.note || pat.p };
};

if (typeof module !== 'undefined') module.exports = KNAMES;
