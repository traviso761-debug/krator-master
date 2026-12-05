// node core/audio/export-godot.js [--check] — the golden vectors the Godot twins of the directors must give
// (kcue.gd, ksoundscape.gd, kmusic.gd; kaudio_test.gd). Every case reads the records the game reads: the combat cues
// (core/charactermodels/data/combat-cues.json, exported to godot/data/sfx/combat/), core/audio/data/soundscapes.json and
// core/audio/data/music.json. Writes core/audio/golden-audio.json; --check exits 1 when that file is behind the JS.
const fs = require('fs'), path = require('path');
global.window = global;
const ROOT = path.join(__dirname, '..', '..');
for (const f of ['../rand/08-core-rand.js', '22-core-audio-cues.js', '24-core-audio-soundscape.js', '26-core-audio-music.js'])
  eval(fs.readFileSync(path.join(__dirname, f), 'utf8'));
const read = p => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));

const SEEDS = [0x4B524154, 7, 0];
const R9 = x => x; // numbers are written as JS has them: JSON keeps every double exactly

function cueCases() {
  const src = read('core/charactermodels/data/combat-cues.json'), out = [];
  for (const key of Object.keys(src)) {
    const c = KCUE.clean(src[key]);
    for (const seed of SEEDS) {
      // a steady run (a voice ends after each play), a burst with no gap (cooldowns refuse), and one with no voice ever ending
      const runs = { steady: [], burst: [], held: [] };
      let st = KCUE.state();
      for (let i = 0; i < 24; i++) { const f = KCUE.fire(c, st, i * 0.5, seed); runs.steady.push(f && [f.variant, R9(f.pitch), R9(f.gain)]); if (f) KCUE.done(st); }
      st = KCUE.state();
      for (let i = 0; i < 16; i++) { const f = KCUE.fire(c, st, i * 0.02, seed); runs.burst.push(f && [f.variant, R9(f.pitch), R9(f.gain)]); if (f) KCUE.done(st); }
      st = KCUE.state();
      for (let i = 0; i < 12; i++) { const f = KCUE.fire(c, st, i, seed); runs.held.push(f && f.variant); }
      out.push({ key, seed, runs });
    }
  }
  return out;
}

function cueRecordCases() {
  const recs = [
    { id: 'SFX.A.B', pitch: [50, -50], maxVoices: 999, bus: 'nope', variants: [{ clip: 'a', weight: -3, fx: { grit: 9, evil: 1, pitch: -12, vol: 0.5 } }] },
    { id: 'sfx.combat.hit.metal', variants: [{ clip: 'a', start: 1, end: 0.5 }, { clip: 'b', fx: { reverse: 1, speed: '1.5' } }], noRepeat: 2.5, cooldown: null, distance: { min: 30, max: 10 } },
    { id: 'Hit Metal', variants: [] },
    {},
  ];
  const clips = { a: { id: 'a', duration: 2 }, b: { id: 'b', duration: 3 } };
  return recs.map(r => { const c = KCUE.clean(r); return { rec: r, clean: c, problems: KCUE.validate(c, clips), falloff: [0.5, 2, 5, 10, 25, 39, 60].map(d => KCUE.falloff(c, d)) }; });
}

function soundscapeCases() {
  const data = read('core/audio/data/soundscapes.json').soundscapes.map(KSOUNDSCAPE.clean);
  const map = {}; data.forEach(s => { map[s.biome] = s; });
  const keys = Object.keys(map);
  const weights = [{ [keys[0]]: 1 }, { [keys[0]]: 0.3, [keys[1]]: 0.7 }, { [keys[0]]: 0.5, [keys[1]]: 0.5 }, { [keys[1]]: 1 }];
  const atmos = [{ rain: 0, wind: 0.3, fog: 0 }, { rain: 0.8, wind: 2.2, fog: 0.4 }, { rain: 0.2, wind: 1 }, {}];
  const hours = [0, 4.75, 5.5, 9, 17.9, 18.25, 21, 23.9];
  const blends = [];
  weights.forEach((w, wi) => atmos.forEach((a, ai) => hours.forEach(h => {
    const b = KSOUNDSCAPE.blend(map, w, h, a);
    blends.push({ w: wi, a: ai, hour: h, active: b.activeBiomes, tracks: b.tracks.map(t => [t.biome, t.track.id, t.effectiveGain, t.effectiveChance]) });
  })));
  const calls = [];
  data.forEach(s => s.tracks.filter(t => t.mode === 'events').forEach(t => SEEDS.forEach(seed => {
    let last = -1; const seq = [];
    for (let i = 0; i < 12; i++) { const c = KSOUNDSCAPE.nextCall(t, last, seed, i); seq.push([c.time, c.skip, c.pitch, c.vol, c.pan]); last = c.time; }
    calls.push({ soundscape: s.id, track: t.id, seed, seq });
  })));
  return { weights, atmos, blends, calls, clean: data };
}

function musicCases() {
  const m = read('core/audio/data/music.json');
  const pieces = m.pieces.map(KMUSIC.cleanPiece), beats = m.combatBeats.map(KMUSIC.cleanCombatBeat);
  const scenarios = [
    { name: 'quiet day', scenario: {} },
    { name: 'regions, rain and two fights', scenario: { dt: 5, startHour: 5, startBiomes: { hyperjungle: 0.6, savannah: 0.4 }, events: [
      { t: 3600, region: 'savannah.grass', biomes: { savannah: 1 } }, { t: 7200, combat: 1 }, { t: 7260, combat: 2 }, { t: 7400, combat: 0 },
      { t: 20000, weather: { rain: 0.8, wind: 1.5, fog: 0.2 } }, { t: 30000, region: 'highlands.pass', biomes: { highlands: 1 } },
      { t: 30100, combat: 2 }, { t: 30160, combat: 1 }, { t: 30300, combat: 0 }, { t: 50000, region: 'hyperjungle.canopy', biomes: 'hyperjungle' }] },
      config: { minSilence: 60, maxSilence: 240 } },
    { name: 'indoors, often', scenario: { dt: 10, indoors: true, frequency: 3, startBiomes: 'highlands' } },
  ];
  const days = [];
  for (const sc of scenarios) for (const seed of [1, 42]) {
    const r = KMUSIC.simulateDay(seed, pieces, beats, sc.scenario, sc.config);
    days.push({ name: sc.name, seed, scenario: sc.scenario, config: sc.config || null, stats: r.stats,
      timeline: r.timeline.map(e => [e.t, e.hour, e.activeAmbient, e.activeCombat, e.busDuck, e.commands.map(cmdKey)]) });
  }
  const s0 = KMUSIC.createState(0), s9 = KMUSIC.createState(9, { minSilence: 20, maxSilence: 40 });
  return { states: [[0, null, s0.seed, s0.silenceTimer], [9, { minSilence: 20, maxSilence: 40 }, s9.seed, s9.silenceTimer]], days };
}

// a command as one comparable line: its type and what it names
function cmdKey(c) {
  const stems = (c.stems || c.addStems || []).map(s => (s.id || s.role) + ':' + (s.clip || '')).join(',');
  return [c.type, c.pieceId || c.beatId || c.snapshot || c.bus || '', c.targetGain != null ? c.targetGain : '', c.fadeTime != null ? c.fadeTime : (c.fadeOut != null ? c.fadeOut : ''),
    stems, (c.removeStems || []).join(','), c.tailClip || '', c.intensity != null ? c.intensity : ''].join('|');
}

function build() {
  return { _doc: 'Written by core/audio/export-godot.js from the JS directors; kaudio_test.gd checks the GDScript twins against it. Never edit by hand.',
    seeds: SEEDS, cues: cueCases(), cueRecords: cueRecordCases(), soundscapes: soundscapeCases(), music: musicCases() };
}

if (require.main === module) {
  const g = JSON.stringify(build()) + '\n', p = path.join(__dirname, 'golden-audio.json');
  if (process.argv.includes('--check')) {
    const ok = fs.existsSync(p) && fs.readFileSync(p, 'utf8') === g;
    console.log(ok ? 'golden-audio.json is current' : 'golden-audio.json is behind: run node core/audio/export-godot.js');
    process.exit(ok ? 0 : 1);
  }
  fs.writeFileSync(p, g);
  console.log('wrote ' + p + ' (' + g.length + ' bytes)');
}
module.exports = { build, cmdKey };
