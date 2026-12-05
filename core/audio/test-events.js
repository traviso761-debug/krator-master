// node core/audio/test-events.js — the event vocabulary (data/events.json; HANDOFF-SESSION-ARCHITECTURE.md rule 10.5), the
// soundscapes (data/soundscapes.json) and the Godot twins' golden vectors (golden-audio.json) checked against what they name.
// Every event has a cue or a named reason; every activity has an entry; every cue is wired, has catalogue clips the game may
// ship, or names a procurement gap; no wired combat cue goes unheard; a soundscape listens only to registered events.
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
eval(fs.readFileSync(path.join(__dirname, '..', 'rand', '08-core-rand.js'), 'utf8'));
eval(fs.readFileSync(path.join(__dirname, '24-core-audio-soundscape.js'), 'utf8'));
const ROOT = path.join(__dirname, '..', '..');
const read = p => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));
const clone = x => JSON.parse(JSON.stringify(x));

const reg = read('core/audio/data/events.json');
const clips = {}; read('core/audio/data/clips.json').clips.forEach(c => { clips[c.id] = c; });
const lic = read('core/audio/data/licenses.json').licenses;
const combat = read('core/charactermodels/data/combat-cues.json');
const combatIds = new Set(Object.values(combat).map(c => c.id));
const activities = read('core/charactermodels/data/activities.json').activities;
const gaps = new Set((fs.readFileSync(path.join(__dirname, 'PROCUREMENT.md'), 'utf8').match(/^\| (P-[A-Z]+-\d+) \|/gm) || []).map(s => s.slice(2, -2)));
const scapes = read('core/audio/data/soundscapes.json').soundscapes;
const shippable = id => clips[id] && lic[clips[id].license] && lic[clips[id].license].game;

// ---- the checks, each a function of a registry so its negative can break a copy
function entryProblems(r) {
  const p = [], ID = /^[a-z0-9]+(\.[a-z0-9-]+)+$/, seen = new Set();
  const entries = r.events.map(e => [e.id, e]).concat(Object.entries(r.actions).map(([k, a]) => ['action ' + k, a]));
  r.events.forEach(e => { if (!ID.test(e.id)) p.push(e.id + ': id'); if (seen.has(e.id)) p.push(e.id + ': twice'); seen.add(e.id); });
  for (const [name, e] of entries) {
    if (!(e.cue && e.cue.length) && !e.none) p.push(name + ': neither a cue nor a reason');
    if (e.none && !r.reasons[e.none]) p.push(name + ': reason ' + e.none + ' is not one of reasons');
    if (e.none === 'carried-by-other' && !e.by) p.push(name + ': carried by what?');
    if (e.none === 'gap-clip' && !e.gap) p.push(name + ': gap-clip names no gap');
    if (e.gap && !gaps.has(e.gap)) p.push(name + ': gap ' + e.gap + ' is not in PROCUREMENT.md');
    (e.cue || []).forEach(c => { if (!r.cues[c]) p.push(name + ': cue ' + c + ' is not in cues'); });
  }
  return p;
}
function cueProblems(r) {
  const p = [];
  for (const [id, c] of Object.entries(r.cues)) {
    if (c.status === 'wired') { if (!combatIds.has(id)) p.push(id + ': wired but not in combat-cues.json'); continue; }
    if (c.status === 'candidate' && !c.clips.length) p.push(id + ': a candidate with no clips');
    if (c.status === 'gap' && !gaps.has(c.gap)) p.push(id + ': gap ' + c.gap + ' is not in PROCUREMENT.md');
    c.clips.forEach(k => { if (!shippable(k)) p.push(id + ': clip ' + k + (clips[k] ? ' may not ship in the game' : ' is not in the catalogue')); });
    if (c.gap && !gaps.has(c.gap)) p.push(id + ': gap ' + c.gap + ' is not in PROCUREMENT.md');
  }
  combatIds.forEach(id => { if (!r.cues[id] || r.cues[id].status !== 'wired') p.push(id + ': in combat-cues.json but not wired here'); });
  const used = new Set(); r.events.concat(Object.values(r.actions)).forEach(e => (e.cue || []).forEach(c => used.add(c)));
  combatIds.forEach(id => { if (!used.has(id)) p.push(id + ': a wired cue no event plays'); });
  return p;
}
const missingActions = r => Object.keys(activities).filter(k => !r.actions[k]);
function scapeProblems(list, r) {
  const p = [], ids = new Set(r.events.map(e => e.id));
  list.forEach(s => {
    const c = KSOUNDSCAPE.clean(s);
    KSOUNDSCAPE.validate(c, clips).forEach(e => p.push(s.id + ': ' + e));
    c.tracks.forEach(t => { if (clips[t.clip] && !shippable(t.clip)) p.push(s.id + '/' + t.id + ': ' + t.clip + ' may not ship'); });
    (s.listens || []).forEach(e => { if (!ids.has(e)) p.push(s.id + ': listens to ' + e + ', not in events.json'); });
    if (!r.events.some(e => e.soundscape === s.id)) p.push(s.id + ': no zone event weights it');
    (s.signals || []).forEach(g => {
      if (!r.cues[g.cue]) p.push(s.id + '/' + g.id + ': signal cue ' + g.cue + ' is not in cues');
      if (!(g.hour >= 0 && g.hour < 24)) p.push(s.id + '/' + g.id + ': signal hour ' + g.hour);
      if (!(s.listens || []).includes('world.hours.signal')) p.push(s.id + ': has signals but does not listen to world.hours.signal');
    });
  });
  return p;
}

const show = p => p.slice(0, 6).join('; ');
let p = entryProblems(reg);
T.ok('every event and action has a cue or a named reason, and names only known cues and gaps', !p.length, show(p));
T.neg('an event with neither is caught', r => !entryProblems(r).length, (() => { const r = clone(reg); delete r.events[0].cue; delete r.events[0].none; return r; })(), reg);
T.neg('an unknown reason is caught', r => !entryProblems(r).length, (() => { const r = clone(reg); r.events[1].none = 'because'; return r; })(), reg);
p = cueProblems(reg);
T.ok('every cue is wired in combat-cues.json, has shippable catalogue clips, or names a listed gap; every wired cue is played', !p.length, show(p));
T.neg('a clip outside the catalogue is caught', r => !cueProblems(r).length, (() => { const r = clone(reg); r.cues['sfx.foot.step'].clips.push('no-such-clip'); return r; })(), reg);
T.neg('a wired combat cue that no event plays is caught', r => !cueProblems(r).length,
  (() => { const r = clone(reg); r.events = r.events.map(e => Object.assign({}, e, { cue: (e.cue || []).filter(c => c !== 'sfx.combat.bone-crack') })).map(e => (e.cue.length || e.none) ? e : Object.assign(e, { none: 'silent-by-design' })); return r; })(), reg);
const miss = missingActions(reg);
T.ok('every activity in activities.json (' + Object.keys(activities).length + ') has an entry', !miss.length, miss.join(', '));
T.neg('an activity left out is caught', r => !missingActions(r).length, (() => { const r = clone(reg); delete r.actions.EAT; return r; })(), reg);
p = scapeProblems(scapes, reg);
T.ok('the soundscapes use catalogue clips the game may ship, and listen only to registered events', !p.length, show(p));
T.neg('a soundscape on an unknown clip is caught', l => !scapeProblems(l, reg).length, (() => { const l = clone(scapes); l[0].tracks[0].clip = 'no-such-clip'; return l; })(), scapes);
T.neg('a soundscape listening to an unregistered event is caught', l => !scapeProblems(l, reg).length, (() => { const l = clone(scapes); l[1].listens.push('zone.nowhere'); return l; })(), scapes);
T.neg('a public signal on an unknown cue is caught', l => !scapeProblems(l, reg).length, (() => { const l = clone(scapes); l[2].signals[0].cue = 'sfx.city.adhan'; return l; })(), scapes);
const sig = (scapes.find(s => s.id === 'xanadu.erehwon.city') || {}).signals || [];
T.ok('Erehwon sounds its public signal (bells or horns, no voiced call) at set hours', sig.length >= 3 && sig.every(g => /^sfx\.city\./.test(g.cue)) &&
  reg.events.some(e => e.id === 'world.hours.signal' && (e.cue || []).includes('sfx.city.signal')));
// Erehwon over a day: the lake's dawn reeds, the bazaar's midday crowd, the night beds, rain swelling its bed
const map = {}; scapes.map(KSOUNDSCAPE.clean).forEach(s => { map[s.biome] = s; });
const on = (w, h, a, id) => KSOUNDSCAPE.blend(map, w, h, a).tracks.some(t => t.track.id === id);
T.ok('Erehwon: reeds at dawn, crowd at midday, crickets at night, rain only in rain',
  on({ 'erehwon-lake': 1 }, 6, {}, 'reeds') && !on({ 'erehwon-lake': 1 }, 1, {}, 'reeds') && on({ 'erehwon-bazaar': 1 }, 12, {}, 'crowd') &&
  !on({ 'erehwon-bazaar': 1 }, 2, {}, 'crowd') && on({ 'erehwon-bazaar': 1 }, 23, {}, 'night') && on({ 'erehwon-lake': 1 }, 12, { rain: 0.8 }, 'rain') &&
  !on({ 'erehwon-lake': 1 }, 12, { rain: 0 }, 'rain'));
const ge = require('./export-godot.js');
T.ok('golden-audio.json is current with the JS directors and the records (node core/audio/export-godot.js)',
  fs.readFileSync(path.join(__dirname, 'golden-audio.json'), 'utf8') === JSON.stringify(ge.build()) + '\n');
T.done();
