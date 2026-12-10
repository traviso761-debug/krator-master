/* ================================================================= BLAKHED: the Order's chapterhouse, the record (BKHALL)
   [G data]: plain records; no three.js, no DOM. Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (HM-18, the chapter of the West
   Rift, the Labyrinth and the Crook: 45 monks, 18 lay brothers; its own room the ice house, with Lu-Tze's copies of the
   Labyrinth reports). Blakhed's SPEC on core/hall (KHALL.spec), as Dilihan's and Dalab's are: core/hall says what the chapter
   holds and sets it out in the Order's common form; this says whose it is here, the Order's colour, and which catalog piece
   stands in its strongroom: the Fellgang chest the town's own houses keep (kits/catalog, culture fellgang). The desks are the
   Order's own (KHALL.ORDER_PIECES); the rest are the drawer's stand-ins.
     BKHALL.hall({node, monks, lay, rank, seed, id})
     BKHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const BKHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'BKHALL',kitId:'blakhed-hall',idPrefix:'bkhall-',idHead:'bk.',culture:'blakhed',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch in rubble between dressed pylons'},'crown.roof':{name:'stone-slab hood over the gate'},'band.rich':{name:'slab drip course over a battered talus'},'band.paint':{name:'limewashed band'},'win.wide':{name:'deep-set window in a dressed surround'}},
 emblem:{order:0x2a56a8},
 pieces:{strongbox:{key:'fellgang_common_chest',w:1,d:.55}}});
if(typeof module!=='undefined')module.exports=BKHALL;
