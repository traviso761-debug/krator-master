/* core/hall, for node: every fragment in order (KRAND and KMODHOUSE as globals first). A page lists the fragments itself. */
'use strict';
const path = require('path');
if (typeof globalThis.KRAND === 'undefined') { require(path.join(__dirname, '..', 'rand', '08-core-rand.js')); global.KRAND = globalThis.KRAND; }
if (typeof globalThis.KMODHOUSE === 'undefined') global.KMODHOUSE = require(path.join(__dirname, '..', 'modhouse', '10-core-modhouse.js'));
let K = null;
for (const f of ['10-core-hall.js', '20-core-hall-plan.js', '30-core-hall-layout.js', '40-core-hall-spec.js', '50-core-hall-town.js', '60-core-hall-chapter.js', '70-core-hall-chapter-plan.js', '80-core-hall-chapter-draw.js']) K = require(path.join(__dirname, f)) || K;
global.KHALL = K;
module.exports = K;
