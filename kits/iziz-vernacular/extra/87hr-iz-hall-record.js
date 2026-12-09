/* ================================================================= IZIZ VERNACULAR: guild halls and mercenary halls, the record (IZHALL)
   [G data]: plain records; no three.js, no DOM. Step H3 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md (the owner,
   2026-12-07: "do h3"). The Iziz Vernacular's SPEC on core/hall (KHALL.spec), as Xanadu's is (kits/xanadu/extra/88za): core/hall
   says what a hall must hold, sets it out and lays every counted thing in its room; this says whose it is here, an owner's
   colour, and which of the catalog's Iziz pieces stand in the rooms (the catalog holds one so far, the customs strongbox, and a
   console that serves as a desk: the rest are the drawer's stand-ins, and are owed).
   Iziz REUSES (reuse: true): a programme the lore puts in an Ancient shell is fitted into it (KHALL.SHELLS):
     the Watch       the hiring bourse 'iziz-watch' and the Watch's company halls (MC-02), in an Ancient police station
     the Reliquary   the Salvagers' hall, in an Ancient laboratory
   Both shells are the ones Iziz's city already draws (settlements/iziz/src/77-anc-guilds.js) and plans by hand
   (kits/interiors/sets/iziz-ancient.js: anc_mercenary_ix, anc_salvagers_ix): these records are that plan derived from the
   programme. Putting them into the city is step H4.
     IZHALL.hall({kind, trade, rank, masters | tradition, host, atm | bourse, seed, id, reuse})
     IZHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L)
   Iziz's own fixed halls stay (vern_farmers_guild, vern_beast_hunters_guild, vern_barracks, vern_mustering_ground). */
const IZHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'IZHALL',kitId:'iziz-hall',idPrefix:'izhall-',idHead:'iz.',culture:'iziz',reuse:true,
 parts:{'gate.arch':{name:'round arch in orange stone'},'crown.roof':{name:'copper roof over the gate'},'band.rich':{name:'orange stone course under the eaves'},'band.paint':{name:'limewashed band'},'win.wide':{name:'shuttered window'}},
 /* an emblem's colour, by who owns the hall (proposed) */
 emblem:{farmers:0x8a9a3a,forgemasters:0x8a3a2a,salvagers:0x4a8a8a,beasthunters:0x7a5a2a,
  'MC-02':0xa8302a,'MC-04':0x8a8fa8,'MC-07':0xb5621e,'MC-03':0xd8a23a,'MC-08':0xc8b48a,bourse:0xe07a2a,order:0x2a56a8},
 /* the catalog's Iziz pieces a room holds (kits/catalog/krator-master-furniture-iziz.js: their own footprints) */
 pieces:{strongbox:{key:'iziz_vassal_strongbox',w:1.12,d:.62},desk:{key:'iziz_common_console',w:1.4,d:.7}}});
if(typeof module!=='undefined')module.exports=IZHALL;
