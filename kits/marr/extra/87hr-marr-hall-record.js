/* ================================================================= MARR: the Order's chapterhouse, the record (MRHALL)
   [G data]: plain records; no three.js, no DOM. Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (HM-11b, Porta Marr: a chapter of
   40 monks; its own room the harbour log, the tide and ship registers). Marr's SPEC on core/hall (KHALL.spec), as Dilihan's is
   (kits/dilihan/extra/87hr): core/hall says what the chapter holds and sets it out in the Order's common form; this says whose it
   is here, the Order's colour, and which catalog pieces stand in its rooms. Marr has no catalog culture of its own: its pages
   furnish from the Iziz set (kit.json "furniture"), so the strongbox the harbour log is locked in is Iziz's; the desks and the
   radio console are the Order's own (KHALL.ORDER_PIECES, laid in every chapter whatever its host). Marr has no guild halls or
   mercenary halls of its own on record: only the chapter.
     MRHALL.hall({node, monks, lay, rank, seed, id})
     MRHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const MRHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'MRHALL',kitId:'marr-hall',idPrefix:'mrhall-',idHead:'mar.',culture:'marr',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch in ochre lime render'},'crown.roof':{name:'barrel-tile hood over the gate'},'band.rich':{name:'cantera cornice over an orange fascia'},'band.paint':{name:'lime-washed band'},'win.wide':{name:'shuttered casement behind a wrought-iron reja'}},
 emblem:{order:0x2a56a8},
 /* the catalog's Iziz pieces a room holds (kits/catalog/krator-master-furniture-iziz.js: their own footprints) */
 pieces:{strongbox:{key:'iziz_vassal_strongbox',w:1.12,d:.62}}});
if(typeof module!=='undefined')module.exports=MRHALL;
