#!/usr/bin/env node
/* core/hall/tools/hall.js: a hall's programme as text (KHALL.text).
     node core/hall/tools/hall.js --trade goldsmiths --rank great [--masters 180] [--seed 3] [--culture xanadu]
     node core/hall/tools/hall.js --tradition MC-06 --kind hall [--seed 3] [--host jimjam] [--atm 1.4]
     node core/hall/tools/hall.js --bourse iziz-watch
     node core/hall/tools/hall.js --twenty          twenty plans for the owner to read: ten guild halls, seven companies, three bourses
     node core/hall/tools/hall.js --list            the trades, the traditions and the bourses
   --json prints the record instead. */
'use strict';
const path = require('path');
require(path.join(__dirname, '..', '..', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const K = require('../10-core-hall.js'), a = process.argv.slice(2);
const opt = n => { const i = a.indexOf('--' + n); return i < 0 ? null : a[i + 1]; }, has = n => a.indexOf('--' + n) >= 0;
const seed = opt('seed') == null ? 1 : +opt('seed'), out = P => { const f = K.validate(P); console.log(has('json') ? JSON.stringify(P, null, 1) : K.text(P)); if (f.length) console.log('  FAULTS: ' + f.join('; ')); console.log(''); };
if (has('list')) {
  console.log('Trades: ' + Object.keys(K.TRADES).map(t => t + ' (' + K.TRADES[t].src + ')').join(', '));
  console.log('Traditions: ' + Object.keys(K.TRADITIONS).map(c => c + ' ' + K.TRADITIONS[c].name).join('; '));
  console.log('Bourses: ' + K.BOURSES.map(b => b.id).join(', '));
} else if (has('twenty')) {
  [['goldsmiths', 'great', 'xanadu'], ['goldsmiths', 'lodge', 'xanadu'], ['alchemists', 'hall', 'xanadu'], ['masons', 'hall', 'xanadu'], ['farmers', 'lodge', 'xanadu'], ['miners', 'hall', 'xanadu'],
    ['spicers', 'great', 'qiblai'], ['forgemasters', 'hall', 'iziz'], ['salvagers', 'hall', 'iziz'], ['astronomers', 'hall', 'highlands-republican']]
    .forEach((g, i) => out(K.guild({ trade: g[0], rank: g[1], culture: g[2], seed: 101 + i })));
  [['MC-01', 'hall', 'highlands-republican'], ['MC-02', 'hall', 'iziz'], ['MC-03', 'lodge', 'qiblai'], ['MC-05', 'hall', 'highlands-republican'], ['MC-06', 'hall', 'highlands-rustic'], ['MC-07', 'hall', 'beast-riders'], ['MC-10', 'lodge', 'zeijani']]
    .forEach((m, i) => out(K.company({ tradition: m[0], kind: m[1], host: m[2], seed: 201 + i, atm: 1.5 })));
  ['iziz-watch', 'two-horns-courts', 'silk-trail'].forEach(b => out(K.bourse(b)));
} else if (opt('bourse')) out(K.bourse(opt('bourse')));
else if (opt('tradition')) out(K.company({ tradition: opt('tradition'), kind: opt('kind') || 'hall', seed, host: opt('host'), atm: opt('atm') == null ? null : +opt('atm') }));
else out(K.guild({ trade: opt('trade') || 'goldsmiths', rank: opt('rank') || (opt('masters') ? undefined : 'hall'), masters: opt('masters') == null ? undefined : +opt('masters'), seed, culture: opt('culture') }));
