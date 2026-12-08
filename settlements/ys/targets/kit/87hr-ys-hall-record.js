/* ================================================================= YS: the Order's chapterhouse, the record (YSHALL)
   [G data]: plain records; no three.js, no DOM. Step C4 of core/hall/PLAN-CHAPTERHOUSES.md (HM-17b, the reef-scriptorium; the owner,
   2026-12-07: "commence build"). Ys's SPEC on core/hall (KHALL.spec): core/hall says what the chapter holds and sets it out in the
   Order's common form; this says whose it is here, the Order's colour, and which of the catalog's Hykkousoi pieces stand in its rooms
   (the sea chest for a strongbox; the Order's Oidong benches and console come with the chapter, KHALL.ORDER_PIECES). The rest are the
   drawer's stand-ins. The city's vendored port of Iziz's chapterhouse (port_order_chapterhouse) is not this: this is the scope's
   reef-scriptorium, on the kit sheet until C5 places it in the city.
     YSHALL.hall({node, monks, lay, rank, seed, id})
     YSHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const YSHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../../core/hall/index.js')).spec({name:'YSHALL',kitId:'ys-hall',idPrefix:'yshall-',idHead:'ys.',culture:'hykkousoi',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch under a scallop fan, between nacre-inlaid pylons'},'crown.roof':{name:'shell fan over the gate'},'band.rich':{name:'nacre inlay band between bone lines'},'band.paint':{name:'shell-white band'},'win.wide':{name:'lipped round window in a nacre ring'}},
 emblem:{order:0x2a56a8},
 /* the catalog's Hykkousoi piece a room holds (kits/catalog/krator-master-furniture-hykkousoi.js: its own footprint) */
 pieces:{strongbox:{key:'hykkousoi_sea_chest',w:1.4,d:.6}}});
if(typeof module!=='undefined')module.exports=YSHALL;
