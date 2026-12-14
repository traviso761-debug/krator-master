// ================================================================= CORE — hazards of an Ancient ruin: the made traps  [G data]
// openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md step R2 (the owner, 2026-12-14: "go ahead and build"). The traps the Ancients left in
// their batteries, stations, depots and works, as presets on kinds core/tags already has (`trap`, `crush`, `grab`, `gas`, `heat`, `poison`):
// no vocabulary is edited, so KHAZ.make checks each like any record. OPT-IN BY INCLUSION: a page that does not list this file is
// unchanged. Mines are KHAZ.minefield's (20-core-hazard.js); the bore's own hazards are 22-core-hazard-bore.js. Needs KHAZ loaded first.
//
//   KHAZ.sentry(o)      an automatic gun that wakes on movement: a `trap`, `near` trigger (o.reach m, 30), a sweep cycle (period 12 s,
//                       warn 1.5: the barrel's whine and a red lamp, the tell; on 2: the burst), effects damage + bleed. o: {reach, period,
//                       warn, on, offset, seed, danger}. Its shape is a cylinder of the reach
//   KHAZ.blastDoor(o)   a blast door that cycles shut on a dead timer: a `crush` (period 90 s, warn 3: the klaxon and the strobe; on 2).
//                       o: {w, h, d (the door's span: 4 x 4 x 1.2), period, warn, on, offset, seed}
//   KHAZ.fanDraught(o)  a great fan spinning up: a `grab` whose move pulls a walker toward the blades (pull m/s, 3.5) on a cycle
//                       (period 240 s, warn 10: the bearings' rising note; ramp 15; on 60). o: {r, h (the draught's cylinder: 9 x 14), pull, to,
//                       period, warn, ramp, on, offset, seed}. The blades themselves are a separate crush (o.blades true adds bladesOf)
//   KHAZ.beamWire(o)    a light beam across a passage: a `trap`, `beam` trigger; break it and its gate shuts. The state function
//                       'KHAZ.beam' reads KHAZ.beams[o.id]: true (the beam is whole: armed, k 0) or false (broken: tripped, k 1, the
//                       gate shuts). A page sets KHAZ.setBeam(id, whole) when a walker crosses it or a prism turns. o: {id (required),
//                       len (m, 6), gate (the door or shutter record's id it shuts), danger (.2: a stun; the harm is the gate)}
//   KHAZ.listenSpike(o) a spike in the ground that listens: a `trap` of danger 0 that harms nobody and calls guardians. o: {r (m, 6), calls
//                       (the guardians' ids or a group name), seed}. The host reads h.calls when it trips
//   KHAZ.discharge(o)   a charging cradle that arcs when something stands in it: a `trap`, `weight` trigger, effects shock + paralysis.
//                       o: {w, d (2.4 x 3.2), mass (kg, 40: a person sets it off, a hound does not), reset (s, 20)}
//   KHAZ.dust(o)        fine glass or opal dust in still air: a `poison` (the lungs) that soaks: harmless in passing, harmful after
//                       minutes. o: {shape, full (s, 300), dose, danger}
//   KHAZ.cureLamp(o)    a curing lamp still lit: a `heat` with a radiant reach, steady. o: {r (2), reach (5), dose}
//
// Each returns a plain tags.hazard object; a page registers it on a core/tags record before it is drawn, as with any hazard.
(function(root){
  'use strict';
  var K=root.KHAZ;if(!K)throw new Error('core/hazard/25-core-hazard-ancient.js: load core/hazard/20-core-hazard.js first');
  var d=function(x,v){return x==null?v:x;};
  var seedOf=function(o){return o.seed==null?null:o.seed;};
  K.sentry=function(o){o=o||{};var r=d(o.reach,30);
    return K.make({kind:'trap',danger:d(o.danger,.9),shape:{type:'cyl',r:r,h:d(o.h,8)},falloff:'none',trigger:{by:'near',reset:d(o.reset,10)},
      effects:[{effect:'damage',dose:d(o.dose,12)},{effect:'bleed',dose:3}],
      cycle:{period:d(o.period,12),warn:d(o.warn,1.5),on:d(o.on,2),offset:o.offset},
      tell:{colour:'#e02010',fx:'lamp',sound:'whine',sign:'sentry gun: a red lamp and the barrel\'s whine before it fires'},seed:seedOf(o)});};
  K.blastDoor=function(o){o=o||{};
    return K.make({kind:'crush',danger:1,shape:{type:'box',w:d(o.w,4),h:d(o.h,4),d:d(o.d,1.2)},falloff:'none',
      cycle:{period:d(o.period,90),warn:d(o.warn,3),on:d(o.on,2),after:d(o.after,0),offset:o.offset},
      tell:{colour:'#f0c020',fx:'strobe',sound:'klaxon',sign:'blast door: the klaxon and the strobe before it slams'},seed:seedOf(o)});};
  K.fanDraught=function(o){o=o||{};
    var h=K.make({kind:'grab',effect:'hold',danger:d(o.danger,.7),shape:{type:'cyl',r:d(o.r,9),h:d(o.h,14)},falloff:'linear',
      move:{pull:d(o.pull,3.5),to:o.to||[0,0,0],still:d(o.still,.5),speed:.4},
      cycle:{period:d(o.period,240),warn:d(o.warn,10),ramp:d(o.ramp,15),on:d(o.on,60),offset:o.offset},
      tell:{colour:'#c0c8d0',fx:'draught',sound:'rising-hum',sign:'the fan: its bearings sing higher before the draught takes hold'},seed:seedOf(o)});
    return h;};
  K.fanBlades=function(o){o=o||{};
    return K.make({kind:'crush',danger:1,shape:{type:'cyl',r:d(o.r,7),h:d(o.h,1.5)},falloff:'none',
      cycle:{period:d(o.period,240),warn:d(o.warn,10),ramp:d(o.ramp,15),on:d(o.on,60),offset:o.offset},
      tell:{colour:'#808890',fx:'blur',sound:'roar',sign:'the fan\'s blades'},seed:seedOf(o)});};
  /* a beam: whole (armed, harmless) until broken; a broken beam trips its gate */
  K.beams=K.beams||{};
  K.setBeam=function(id,whole){K.beams[id]=whole!==false;return K.beams[id];};
  K.STATES['KHAZ.beam']=function(rec,h,t){var raw=rec&&rec.tags&&rec.tags.hazard,B=(raw&&raw.beam)||h.beam,id=B&&B.id,whole=id==null?true:K.beams[id]!==false;
    return whole?{state:'armed',k:0,on:false}:{state:'tripped',k:1,on:true};};
  K.beamWire=function(o){o=o||{};if(!o.id)throw new Error('KHAZ.beamWire: o.id (the beam\'s id) required');
    var h=K.make({kind:'trap',danger:d(o.danger,.2),shape:{type:'box',w:d(o.len,6),h:.1,d:.1,y0:d(o.y,1.1)},falloff:'none',
      trigger:{by:'beam',reset:d(o.reset,60)},effects:[{effect:'shock',dose:2},{effect:'paralysis',dose:1}],stateFn:'KHAZ.beam',
      tell:{colour:'#40e0ff',fx:'beam',sound:'chime',sign:'a thin cyan beam across the way; the prism it leaves from'},seed:seedOf(o)});
    h.beam={id:o.id,gate:d(o.gate,null)};return h;};
  K.listenSpike=function(o){o=o||{};
    var h=K.make({kind:'trap',effect:null,danger:0,dose:0,shape:{type:'cyl',r:d(o.r,6),h:2},falloff:'none',trigger:{by:'step',reset:d(o.reset,120)},
      tell:{colour:'#a0a0a0',fx:null,sound:'tick',sign:'a finger of steel in the sand; the sand round it is ribbed as if combed'},seed:seedOf(o)});
    h.calls=o.calls==null?[]:[].concat(o.calls);return h;};
  K.discharge=function(o){o=o||{};
    return K.make({kind:'trap',danger:d(o.danger,.7),shape:{type:'box',w:d(o.w,2.4),h:3,d:d(o.d,3.2)},falloff:'none',
      trigger:{by:'weight',mass:d(o.mass,40),reset:d(o.reset,20)},effects:[{effect:'shock',dose:15},{effect:'paralysis',dose:4}],
      tell:{colour:'#80d0ff',fx:'arc',sound:'buzz',sign:'charging cradle: the contacts buzz and smell of ozone'},seed:seedOf(o)});};
  K.dust=function(o){o=o||{};
    return K.make({kind:'poison',danger:d(o.danger,.4),dose:d(o.dose,.05),shape:o.shape||{type:'box',w:12,h:4,d:12},falloff:'none',
      soak:{full:d(o.full,300),from:0,out:d(o.out,600)},
      tell:{colour:'#e8e0f0',fx:'motes',sound:null,sign:'glittering motes in the lamplight'},seed:seedOf(o)});};
  K.cureLamp=function(o){o=o||{};
    return K.make({kind:'heat',danger:d(o.danger,.5),dose:d(o.dose,2),shape:{type:'cyl',r:d(o.r,2),h:3},falloff:'smooth',
      radiant:{reach:d(o.reach,5),dose:d(o.rdose,.5),danger:.3},
      tell:{colour:'#b060ff',fx:'glow',sound:'hum',sign:'a violet lamp still lit after a thousand years'},seed:seedOf(o)});};
})(typeof globalThis!=='undefined'?globalThis:this);
