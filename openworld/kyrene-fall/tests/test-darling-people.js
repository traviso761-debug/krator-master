#!/usr/bin/env node
/* Darling's residents (openworld/kyrene-fall/tools/darling-people.js) and their rooms (darling-rooms.js): the committed records are what the planners
   write, everybody the plan houses has a day that can be walked, and no two people hold one place at once.
   Whether a way is clear of what is drawn is the scene's to say: godot/tests/kyrene_people_test.gd.   node openworld/kyrene-fall/tests/test-darling-people.js */
'use strict';
const fs = require('fs'), T = require('../../../tools/ktest.js')(__filename), D = require('../tools/darling.js'), H = require('../tools/darling-people.js'), R = require('../tools/darling-rooms.js');
const text = fs.readFileSync(H.OUT, 'utf8'), Q = JSON.parse(text), P = JSON.parse(fs.readFileSync(D.OUT, 'utf8')), rooms = JSON.parse(fs.readFileSync(R.OUT, 'utf8'));
const byId = {}; P.pieces.forEach(p => { byId[p.id] = p; });
const broken = fn => { const C = JSON.parse(text); fn(C); return C; }, prev = (q, i) => q.day[(i + q.day.length - 1) % q.day.length];
const len = L => { let d = 0; for (let i = 1; i < L.length; i++) d += Math.hypot(L[i][0] - L[i - 1][0], L[i][1] - L[i - 1][1]); return d; };
const ends = (C, no) => { const L = C.paths[Math.abs(no) - 1]; return no > 0 ? [L[0], L[L.length - 1]] : [L[L.length - 1], L[0]]; };

T.ok('the committed residents are what the planner writes', H.write(H.plan().doc) === text, 'run node openworld/kyrene-fall/tools/darling-people.js');
T.neg('every home holds the people the plan gives it', C => { const n = {}; C.people.forEach(q => { n[q.home] = (n[q.home] || 0) + 1; }); return P.pieces.every(p => (n[p.id] || 0) === (p.live || 0)); }, broken(C => { C.people.pop(); }), Q);
T.neg('ids are unique', C => new Set(C.people.map(q => q.id)).size === C.people.length, broken(C => { C.people[1].id = C.people[0].id; }), Q);
T.neg('everybody has a name, an age and a job', C => C.people.every(q => q.name && q.age >= 0 && q.job), broken(C => { C.people[7].name = ''; }), Q);
T.neg('a day runs forward and names stays there are', C => C.people.every(q => q.day.length && q.day.every((e, i) => e[0] >= 0 && e[0] < 24 && (!i || e[0] > q.day[i - 1][0]) && C.stays[e[1]] && (!e[2] || C.paths[Math.abs(e[2]) - 1]))), broken(C => { const q = C.people.find(x => x.day.length > 2); q.day.reverse(); }), Q);
T.neg('everybody sleeps in the town', C => C.people.every(q => { const s = C.stays[prev(q, 0)[1]]; return s.k !== 'away'; }) || C.people.filter(q => C.stays[prev(q, 0)[1]].k === 'away').every(q => ['ranger', 'caravan hand', 'salvor', 'taverner'].includes(q.job)), broken(C => { const q = C.people.find(x => x.job === 'child'), a = C.stays.findIndex(s => s.k === 'away'); q.day[q.day.length - 1][1] = a; }), Q);
T.neg('everybody is there before they leave again', C => C.people.every(q => q.day.every((e, i) => { const next = q.day[(i + 1) % q.day.length], gap = ((next[0] - e[0]) % 24 + 24) % 24 || 24; return !e[2] || len(C.paths[Math.abs(e[2]) - 1]) / (C.walk * q.pace) <= gap; })), broken(C => { const q = C.people.find(x => x.day.length > 2 && x.day[1][2] && len(C.paths[Math.abs(x.day[1][2]) - 1]) > 200); q.pace *= 0.01; }), Q);
T.neg('a way begins where the last one ended', C => C.people.every(q => { let at = null; for (const e of q.day.concat(q.day)) { if (!e[2]) { if (C.stays[e[1]].k === 'beat') at = null; continue; } const [a, b] = ends(C, e[2]); if (at && Math.hypot(a[0] - at[0], a[1] - at[1]) > 1.5) return false; at = C.stays[e[1]].k === 'beat' ? null : b; } return true; }), broken(C => { const q = C.people.find(x => x.day.filter(e => e[2]).length > 2 && x.day.every(e => C.stays[e[1]].k !== 'beat')); q.day.filter(e => e[2])[1][2] *= -1; }), Q);
/* a yard spot, or one place in a room, held by two people over the same hours */
const shared = C => { const by = {}; let n = 0; for (const q of C.people) q.day.forEach((e, i) => { const s = C.stays[e[1]], k = s.k === 'yard' ? s.at.join() : s.k === 'room' ? s.p + '/' + s.i + '/' + (s.side || 0) : null; if (!k) return;
  const from = e[0] + (e[2] ? len(C.paths[Math.abs(e[2]) - 1]) / (C.walk * q.pace) : 0), to = e[0] + ((((q.day[(i + 1) % q.day.length][0] - e[0]) % 24) + 24) % 24 || 24); (by[k] = by[k] || []).push([from, to, q.id]); });
for (const k in by) by[k].forEach((a, i) => { for (const b of by[k].slice(i + 1)) if (a[2] !== b[2]) for (const o of [-24, 0, 24]) if (a[0] < b[1] + o - 0.02 && b[0] + o < a[1] - 0.02) { n++; shared.eg = [k, a, b]; } }); return n; };
T.neg('no two people hold one place at once', C => shared(C) === 0, broken(C => { const a = C.people.find(q => q.day.some(e => C.stays[e[1]].k === 'yard')), b = C.people.find(q => q !== a && q.job === a.job); b.day = a.day; b.pace = a.pace; }), Q);
T.neg('a stay in a room is a way that room has', C => C.stays.every(s => s.k !== 'room' || (r => r && r.layouts.every(l => l.routes[s.i]))(rooms.rooms[rooms.of[byId[s.p].key + '#' + byId[s.p].v + '|' + byId[s.p].use]])), broken(C => { C.stays.find(s => s.k === 'room').i = 999; }), Q);
T.done();
