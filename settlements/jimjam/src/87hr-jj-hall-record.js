/* ================================================================= JIMJAM: the Order's chapterhouse, the record (JJHALL)
   [G data]: plain records; no three.js, no DOM. Step C4 of core/hall/PLAN-CHAPTERHOUSES.md (HM-13, the Long Count chapter; the
   owner, 2026-12-07: "commence build", question 6: forty-five monks, CH_G's six cells enlarged). Jimjam's SPEC on core/hall
   (KHALL.spec): core/hall says what the chapter holds and sets it out in the Order's common form; this says whose it is here, the
   Order's colour, and which of the catalog's Jimjam pieces stand in its rooms (the court's double-keyed strongbox; the Order's
   Oidong benches and console come with the chapter, KHALL.ORDER_PIECES). The rest are the drawer's stand-ins.
   The sheet's older chapterhouse (jj_order_chapterhouse, 74b-jj-celestial.js, CH_G) stays as it is, beside this one.
     JJHALL.hall({node, monks, lay, rank, seed, id})
     JJHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const JJHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'JJHALL',kitId:'jimjam-hall',idPrefix:'jjhall-',idHead:'jj.',culture:'jimjam',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch between banded brick pylons with Cut-marble caps'},'crown.roof':{name:'marble coping over the gate'},'band.rich':{name:'cobalt mosaic string course between Cut-marble lines'},'band.paint':{name:'yellow header band'},'win.wide':{name:'brick-headed window on a Cut-marble sill'}},
 emblem:{order:0x2a56a8},
 /* the catalog's Jimjam piece a room holds (kits/catalog/krator-master-furniture-jimjam.js: its own footprint) */
 pieces:{strongbox:{key:'jimjam_court_strongbox',w:1.18,d:.64}}});
if(typeof module!=='undefined')module.exports=JJHALL;
