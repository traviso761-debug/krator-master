/* ================================================================= VERGE: the Order's chapterhouse, the record (VGHALL)
   [G data]: plain records; no three.js, no DOM. Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (HM-09, the chapter of the Eastern
   Deserts and the East Abyss: 65 monks, 26 lay brothers). Verge's SPEC on core/hall (KHALL.spec), as Dilihan's and Dalab's are:
   core/hall says what the chapter holds and sets it out in the Order's common form; this says whose it is here, the Order's
   colour, and which catalog piece stands in its strongroom: the Yuni kit's Djenne pilaster chest (Lower Verge is Yuni earth).
   The desks are the Order's own (KHALL.ORDER_PIECES); the rest are the drawer's stand-ins.
     VGHALL.hall({node, monks, lay, rank, seed, id})
     VGHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const VGHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'VGHALL',kitId:'verge-hall',idPrefix:'vghall-',idHead:'vg.',culture:'verge',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch in banco between pinnacled pylons'},'crown.roof':{name:'banco parapet with pinnacles over the gate'},'band.rich':{name:'toron rows under a pinnacled parapet'},'band.paint':{name:'banco render band'},'win.wide':{name:'deep-set window behind a timber screen'}},
 emblem:{order:0x2a56a8},
 pieces:{strongbox:{key:'yuni_sahelian_djenne_pilaster_chest',w:1.34,d:.58}}});
if(typeof module!=='undefined')module.exports=VGHALL;
