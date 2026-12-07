/* ================================================================= THE IRON REPUBLIC: guild halls and mercenary halls, the record (RHALL)
   [G data]: plain records; no three.js, no DOM. Step H3 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md (the owner,
   2026-12-07: "do h3"). The Republic's SPEC on core/hall (KHALL.spec), as Xanadu's is (kits/xanadu/extra/88za): core/hall says
   what a hall must hold, sets it out and lays every counted thing in its room; this says whose it is here, an owner's colour,
   and which of the catalog's Republican pieces stand in the rooms (a market counter, a weighing beam, a spear and
   shield rack: the rest are the drawer's stand-ins, and are owed; the catalog's Republican forges stand 3.5 to 4.6 m, taller
   than a hall's storey, so a smiths' hall's hearths are stand-ins too).
   The Republic builds new (reuse: false): its Salvagers' hall is set out in brick, and frame.reuseOwed says the lore's
   Reliquary is Iziz's.
     RHALL.hall({kind, trade, rank, masters | tradition, host, atm | bourse, seed, id})
     RHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L)
   The Republic's own fixed halls stay (hl_rep_guild_*, hl_rep_kontor, hl_rep_muster, hl_rep_barracks). */
const RHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'RHALL',kitId:'republic-hall',idPrefix:'rhall-',idHead:'rep.',culture:'highlands-republican',reuse:false,
 parts:{'gate.arch':{name:'brick arch with an ashlar keystone'},'crown.roof':{name:'slate gablet over the gate'},'band.rich':{name:'ashlar cornice'},'band.paint':{name:'tarred board under the eaves'},'win.wide':{name:'sash window in an ashlar surround'}},
 /* an emblem's colour, by who owns the hall (proposed) */
 emblem:{alchemists:0x3f7f6a,farmers:0x8a9a3a,smiths:0x5a5a62,salvagers:0x4a8a8a,astronomers:0x2f4f8a,rocketeers:0xb5421e,mechanics:0x9a7a3a,
  'MC-01':0x4a5a6a,'MC-05':0x6a4a8a,'MC-11':0x5a5248,bourse:0x8a2a2a,order:0x2a56a8},
 /* the catalog's Republican pieces a room holds (kits/catalog/krator-master-furniture-republican.js: their own footprints) */
 pieces:{counter:{key:'hl_rep_market_counter',w:2.4,d:.7},scale:{key:'hl_rep_weighing_beam',w:1.8,d:.4},rack:{key:'hl_rep_weapon_rack',w:2.52,d:.5,per:12}}});   /* the spear and shield rack is twice core/hall's rack and holds twice the loadouts */
if(typeof module!=='undefined')module.exports=RHALL;
