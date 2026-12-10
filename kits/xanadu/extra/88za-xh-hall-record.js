/* ================================================================= XANADU: guild halls and mercenary halls, the record (XHALL)
   [G data]: plain records; no three.js, no DOM. Steps H1 and H2 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md (the owner,
   2026-12-07: "do h1", "and h2"). The Xanadu kit's SPEC on core/hall (KHALL.spec: 40-core-hall-spec.js), which is a spec on
   core/modhouse: core/hall says what a hall must hold (10), sets it out as ranges round a yard (20) and lays every counted
   thing in its room (30); this file says whose it is here, what colour an owner's emblem is, and which of the catalog's
   Xanadu pieces stand in the rooms. Until 2026-12-07 the set-out and the layout were this kit's (88za, 88zb): they are
   core/hall's now, for the Republic's and Iziz's halls (H3), and the records are bit for bit what they were.
     XHALL.hall({kind, trade, rank, masters | tradition, host, atm | bourse, seed, id})   the record:
        kind 'guild' (trade, rank or masters), 'company' (tradition, rank 'lodge' | 'hall'), 'bourse' (bourse: a KHALL bourse id)
     XHALL.validate(H), XHALL.edit(H, delta), XHALL.signature(H), XHALL.text(H)
     XHALL.layout(H), XHALL.layoutFaults(H, L), XHALL.lights(H, L), XHALL.lightFaults(H, Li, L)
   Xanadu does not fit a hall into an Ancient shell (reuse: false): a programme that asks for one is set out new-built here.
   Xanadu's own fixed halls stay (xa_guild_*, xa_muster, xa_barracks): a town mixes them with these. */
const XHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'XHALL',kitId:'xanadu-hall',idPrefix:'xhall-',idHead:'xh.',culture:'xanadu',reuse:false,
 /* the kit's own ids for four of core/hall's parts (its records were written with them), and what each is here */
 ids:{'crown.roof':'crown.gilt','band.rich':'kemar','band.paint':'paint','win.wide':'win.tib'},
 parts:{'gate.arch':{name:'keyhole arch'},'crown.gilt':{name:'gilt roof over the gate'},kemar:{name:'red band with gilt roundels'},'win.tib':{name:'Tibetan window'}},
 /* an emblem's colour, by who owns the hall (proposed) */
 emblem:{goldsmiths:0xc8a23a,alchemists:0x3f7f6a,masons:0x9a9a94,farmers:0x8a9a3a,miners:0x5a4a3a,spicers:0xb5521e,
  'MC-01':0x4a5a6a,'MC-02':0xa8302a,'MC-03':0xd8a23a,'MC-04':0x8a8fa8,'MC-05':0x6a4a8a,'MC-06':0x2f6a4a,'MC-07':0xb5621e,'MC-08':0xc8b48a,'MC-09':0x5a6a7a,'MC-10':0x1f4f7a,'MC-11':0x5a5248,'MC-12':0x6a8a3a,bourse:0xc8a23a},
 /* the catalog's Xanadu pieces a room holds (kits/catalog/krator-master-furniture-xanadu.js: their own footprints) */
 pieces:{bunk:{key:'xanadu_trade_bunk',w:1,d:2},strongbox:{key:'xanadu_court_strongbox',w:.9,d:.55},rack:{key:'xanadu_trade_weapon_rack',w:1.2,d:.35},
  counter:{key:'xanadu_common_counter',w:2.3,d:.75},scale:{key:'xanadu_works_weigh_scale',w:1.05,d:.5},desk:{key:'xanadu_court_desk',w:1.5,d:.7},
  forge:{key:'xanadu_trade_forge',w:1.5,d:1},still:{key:'xanadu_trade_still',w:1.3,d:.6},paychest:{key:'xanadu_court_ledger_chest',w:1.5,d:.6}}});
if(typeof module!=='undefined')module.exports=XHALL;
