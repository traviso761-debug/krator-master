// node core/charactermodels/tests/make-golden.js : writes tests/golden-mpfb.json, what KCHAR (src/10-rig.js) gives for the
// MakeHuman bodies on a fixed set of records: morph weights, morphed joints, strangers per people, parts and hidden
// skin. godot/tests/character/kchar_test.gd checks kchar.gd against it. Rerun after changing 10-rig.js or data/, then
// python3 godot/tools/sync_core.py.
var path = require('path'), fs = require('fs');
var HERE = path.join(__dirname, '..');
require(path.join(HERE, '..', '..', 'core', 'rand', '08-core-rand.js')); global.KRAND = globalThis.KRAND;
var KCHAR = require(path.join(HERE, 'src', '10-rig.js'));
var J = function(f){ return JSON.parse(fs.readFileSync(path.join(HERE, 'data', f))); };
var peoples = J('peoples.json').peoples;
var golden = { bodies:{} };
['mpfb_male', 'mpfb_female'].forEach(function(body){
  var skel = J(body + '/skeleton.json'), kit = J(body + '/kit.json'), M = kit.morph;
  var all = {}; M.morphs.forEach(function(s, i){ all[s.id] = ((i * 37) % 21 - 10) / 10; });
  var recs = [
    KCHAR.blank(kit),
    { morph:{ age:-0.5, height:1 } },
    { morph:{ weight:0.7, muscle:-0.4, 'nose-scale-horiz-decr-incr':1 }, ancestry:{ african:0.6, asian:0.3, caucasian:0.1 } },
    { morph:all, ancestry:{ african:0, asian:1, caucasian:0 } },
    // children (CHILDREN.md): under, at and between the knots, and fading to grown
    { age:3 }, { age:6, morph:{ muscle:1, cupsize:1, 'nose-scale-horiz-decr-incr':1 }, ancestry:{ african:0.6, asian:0.3, caucasian:0.1 } },
    { age:12 }, { age:15.5, morph:{ age:0.8, weight:-1 } }
  ];
  var g = golden.bodies[body] = { morphs:[], strangers:[], parts:[], children:[] };
  recs.forEach(function(r){
    var w = KCHAR.morphWeights(r, kit), mj = KCHAR.morphJoints(skel, kit, w);
    g.morphs.push({ record:r, w:Array.prototype.slice.call(w), t:mj.t, d:mj.d, cr:KCHAR.colliders(skel, w).map(function(c){ return c.r; }) });
  });
  peoples.forEach(function(P, k){
    [1, 7919].forEach(function(seed){ g.strangers.push({ people:P.id, seed:seed + k, record:KCHAR.stranger(seed + k, kit, P) }); });
  });
  g.strangers.push({ people:null, seed:42, record:KCHAR.stranger(42, kit, null) });
  // children: one a people at a drawn age, and three ages of a people-less child
  peoples.forEach(function(P, k){ g.children.push({ people:P.id, seed:5 + k, age:-1, record:KCHAR.child(5 + k, kit, P) }); });
  [4, 8.5, 12].forEach(function(a){ g.children.push({ people:null, seed:77, age:a, record:KCHAR.child(77, kit, null, a) }); });
  g.strangers.slice(0, 6).concat(g.strangers.filter(function(s){ return s.people === 'coyote_men'; }).slice(0, 1)).forEach(function(s){
    var hid = KCHAR.hidden(s.record, kit).base, n = 0;
    for(var i=0;i<hid.length;i++) n += hid[i];
    g.parts.push({ record:s.record, parts:KCHAR.parts(s.record, kit).map(function(p){ return p.key + ':' + p.role + ':' + p.slot; }), hidden:n,
                  hidden_parts:Object.keys(KCHAR.hiddenParts(s.record, kit)).sort() });
  });
});
// activities (data/activities.json): every id, an unknown one, under no context and under each override kind, two seeds
var AT = J('activities.json'), ctxs = [{}, { furniture:'anvil' }, { furniture:'bed' }, { trade:'farmhands and ploughmen' }, { trade:'soldiers' },
  { role:'operative' }, { furniture:'chair', trade:'smiths and craftsmen' }, { people:'jimjam', furniture:'table' }, { people:'lizardmen' }, { people:'kimr' }];
golden.activities = [];
Object.keys(AT.activities).concat(['NO_SUCH_ACT', '']).forEach(function(id, i){
  ctxs.forEach(function(cx, k){
    [3, 1000003].forEach(function(seed){
      var ctx = Object.assign({ seed:seed + i * 7 + k }, cx);
      golden.activities.push({ act:id, ctx:ctx, out:KCHAR.activity(AT, id, ctx) });
    });
  });
});
fs.writeFileSync(path.join(__dirname, 'golden-mpfb.json'), JSON.stringify(golden));
console.log('golden-mpfb.json: %s', Object.keys(golden.bodies).map(function(b){
  var g = golden.bodies[b]; return b + ' ' + g.morphs.length + ' morphs, ' + g.strangers.length + ' strangers, ' + g.children.length + ' children, ' + g.parts.length + ' part lists';
}).join('; ') + '; ' + golden.activities.length + ' activity cases');
