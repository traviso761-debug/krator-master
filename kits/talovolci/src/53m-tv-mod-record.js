/* prefix: tv */
// ================================================================= TALOVOLCI MODULAR HOUSES: [G data] RECORD (`TVMOD` on `core/modhouse`)
// Pure data & order-free KRAND draws (no THREE, no DOM, no numeric || defaults).
// Stratified across the three Talovolci wealth tiers:
//   - poor:   Gaulish Cloud-Giant roundhouse (`round-cot` or `stave-hut`) with pandan/straw/turf conical thatch
//   - middle: Clan steading (`clan-round` or `cruck-hall`) with gabled porch, drying rack, Ogham post & annex
//   - rich:   Gallo-Roman / Izani stone-and-pantile `rix` or Legion-veteran portico house (`izani-villa` or `portico-domus`)
// Every house record computes its own `H.interior` (`kits/interiors` item) so `91i-interiors.js` furnishes and cuts it cleanly.

var TVMOD=(function(){
 'use strict';
 var KM=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE)?KMODHOUSE:(typeof require==='function'?require('../../../core/modhouse/10-core-modhouse.js'):null);
 if(!KM)throw new Error('53m-tv-mod-record: load core/modhouse/10-core-modhouse.js first');

 var BOXES={
  'tv-poor':{w:13.6,d:14.8,h:10.8},
  'tv-middle':{w:16.8,d:18.2,h:12.6},
  'tv-rich':{w:19.6,d:20.4,h:13.8}
 };

 var PARTS={
  'thatch-straw':{slot:'roof',tris:520,label:'Straw conical/pitched thatch'},
  'thatch-moss':{slot:'roof',tris:520,label:'Cloud-moss & pandan thatch'},
  'turf-heather':{slot:'roof',tris:500,label:'Paramo turf & heather sod'},
  'slate-highland':{slot:'roof',tris:480,label:'Coursed highland grey slate'},
  'pantile-izani':{slot:'roof',tris:560,label:'Gallo-Izani terracotta pantiles'},

  'wall-daub':{slot:'wall',tris:460,label:'Half-timber oak & golden clay daub'},
  'wall-murus':{slot:'wall',tris:620,label:'Timber-laced murus gallicus granite'},
  'wall-basalt':{slot:'wall',tris:480,label:'Godstep coursed vesicular basalt'},
  'wall-izani':{slot:'wall',tris:580,label:'Gallo-Izani sandstone & brick-band'},

  'porch-gable':{slot:'porch',tris:340,label:'Carved oak gable-horn porch'},
  'porch-ogham':{slot:'porch',tris:380,label:'Twin Ogham-stave portal hood'},
  'porch-arcade':{slot:'porch',tris:680,label:'Three-bay Gallo-Izani stone arcade'},

  'finial-spiral':{slot:'finial',tris:220,label:'Cast-bronze clockwise spirla finial'},
  'finial-triskele':{slot:'finial',tris:320,label:'Gilt-bronze La Tene triskele crest'},
  'finial-cauldron':{slot:'finial',tris:260,label:'Votive bronze cauldron & horn crest'},

  'trim-plain':{slot:'trim',tris:120,label:'Adzed oak eave rafters'},
  'trim-tartan':{slot:'trim',tris:240,label:'Hung weld-woad-madder tartan banners'},
  'trim-lararium':{slot:'trim',tris:320,label:'Izani frieze & bronze triskele bosses'},

  'yard-none':{slot:'yard',tris:0,label:'Clear flagstone apron'},
  'yard-woodpile':{slot:'yard',tris:180,label:'Split cloud-oak stack & cauldron tripod'},
  'yard-loom':{slot:'yard',tris:240,label:'Covered plaid-drying & dye-crock rack'},
  'yard-stele':{slot:'yard',tris:280,label:'Clan Ogham boundary stele & brazier'}
 };

 var WEALTH={
  poor:{
   frame:[['round-cot',3],['stave-hut',2]],
   roof:[['thatch-moss',3],['thatch-straw',2],['turf-heather',2]],
   wall:[['wall-daub',3],['wall-basalt',2]],
   porch:[['porch-gable',3],['porch-ogham',1]],
   finial:[['finial-spiral',4]],
   trim:[['trim-plain',3],['trim-tartan',1]],
   yard:[['yard-woodpile',3],['yard-none',1]]
  },
  middle:{
   frame:[['clan-round',3],['cruck-hall',3]],
   roof:[['thatch-straw',2],['thatch-moss',2],['slate-highland',2]],
   wall:[['wall-daub',2],['wall-murus',2],['wall-basalt',1]],
   porch:[['porch-gable',2],['porch-ogham',3]],
   finial:[['finial-spiral',3],['finial-triskele',2]],
   trim:[['trim-tartan',3],['trim-plain',1]],
   yard:[['yard-loom',3],['yard-woodpile',2],['yard-stele',1]]
  },
  rich:{
   frame:[['izani-villa',3],['portico-domus',2]],
   roof:[['pantile-izani',4],['slate-highland',1]],
   wall:[['wall-izani',4],['wall-murus',1]],
   porch:[['porch-arcade',4],['porch-ogham',1]],
   finial:[['finial-triskele',3],['finial-cauldron',2]],
   trim:[['trim-lararium',3],['trim-tartan',2]],
   yard:[['yard-stele',3],['yard-loom',1]]
  }
 };

 var CAP={poor:18000,middle:26000,rich:34000};
 var FRAME_TRIS={poor:1400,middle:2100,rich:3200};

 function polyCircle(R,n,cx,cz){
  var out=[],cx0=cx==null?0:cx,cz0=cz==null?0:cz;
  for(var i=0;i<n;i++){
   var a=(i+.5)*Math.PI*2/n;
   out.push([KM.r3(cx0+Math.sin(a)*R),KM.r3(cz0+Math.cos(a)*R)]);
  }
  return out;
 }

 function frameOf(seed,wealth,kind){
  var box=BOXES['tv-'+wealth]||BOXES['tv-middle'];
  var plinthY=wealth==='poor'?.38:(wealth==='middle'?.52:.68);
  var doorH=wealth==='rich'?3.45:3.25;
  var wallH=wealth==='poor'?3.95:(wealth==='middle'?4.25:4.55);
  if(kind==='round-cot'||kind==='clan-round'){
   var R=kind==='round-cot'?KM.r2(KM.rng(seed,'R',4.5,5.1)):KM.r2(KM.rng(seed,'R',5.8,6.5));
   var roofH=KM.r2(R*(kind==='round-cot'?.86:.82));
   return {
    lot:{w:box.w,d:box.d},
    frame:{
     kind:kind,shape:'round',R:R,w:KM.r2(R*2),d:KM.r2(R*2),
     plinthY:plinthY,wallH:wallH,roofH:roofH,doorH:doorH,storeys:1,zOff:-.55,box:box
    }
   };
  }
  var isRich=kind==='izani-villa'||kind==='portico-domus';
  var w=isRich?KM.r2(KM.rng(seed,'w',13.6,15.4)):(kind==='cruck-hall'?KM.r2(KM.rng(seed,'w',11.8,13.4)):KM.r2(KM.rng(seed,'w',9.4,10.6)));
  var d=isRich?KM.r2(KM.rng(seed,'d',11.6,13.2)):(kind==='cruck-hall'?KM.r2(KM.rng(seed,'d',10.6,12.0)):KM.r2(KM.rng(seed,'d',8.8,9.8)));
  var storeys=kind==='portico-domus'?2:1;
  var totalWallH=storeys===2?KM.r2(wallH+3.75):wallH;
  var roofRise=isRich?KM.r2(KM.rng(seed,'rise',2.4,3.0)):KM.r2(KM.rng(seed,'rise',2.9,3.6));
  return {
   lot:{w:box.w,d:box.d},
   frame:{
    kind:kind,shape:'rect',R:0,w:w,d:d,
    plinthY:plinthY,wallH:totalWallH,storeyH:wallH,roofH:roofRise,doorH:doorH,storeys:storeys,zOff:-.65,box:box
   }
  };
 }

 function styleOf(seed,wealth,frame){
  var M=WEALTH[wealth]||WEALTH.middle;
  return {
   wealth:wealth,
   wallMode:KM.pickW(seed,'sty.wall',M.wall),
   roofMode:KM.pickW(seed,'sty.roof',M.roof),
   spiralHand:1
  };
 }

 function fill(seed,wealth,frame,style){
  var M=WEALTH[wealth]||WEALTH.middle;
  /* R0.roof & W0.wall filled from sty */
  var rw=style.roofMode,ww=style.wallMode;
  return {
   'R0.roof':rw,
   'W0.wall':ww,
   'F.porch':KM.pickW(seed,'slot.porch',M.porch),
   'R0.finial':KM.pickW(seed,'slot.finial',M.finial),
   'F.trim':KM.pickW(seed,'slot.trim',M.trim),
   'Y.yard':KM.pickW(seed,'slot.yard',M.yard)
  };
 }

 function needOf(H){
  var w=H.wealth;
  return {
   culture:'talovolci',
   beds:w==='poor'?2:(w==='middle'?3:4),
   hearths:w==='rich'?2:1,
   giantClearance:H.frame.doorH
  };
 }

 function interiorOf(H){
  var F=H.frame;
  var wNum=H.wealth==='poor'?.22:(H.wealth==='middle'?.52:.84);
  var prog=H.wealth==='poor'?['cottage']:(H.wealth==='middle'?['living','kitchen','bedroom']:[['tv_veteran_hall','kitchen'],['bedroom','study']]);
  if(F.shape==='round'){
   var dzR=KM.r3(F.zOff+F.R*Math.cos(Math.PI/12));
   return {
    set:'talovolci',
    key:H.id,
    name:'Modular Talovolci roundhouse ('+H.wealth+')',
    culture:'talovolci',
    wealth:wNum,
    types:['single-family dwelling'],
    lot:[H.lot.w,H.lot.d],
    rooms:[],
    bodies:[{
     id:'round',
     poly:polyCircle(F.R,12,0,F.zOff),
     y:F.plinthY,
     levels:[{h:KM.r2(F.wallH-.15)}],
     wall:.46,
     roof:'hip',
     doors:[{at:[0,dzR],w:1.88,swing:'none'}],
     program:H.wealth==='poor'?['cottage']:['living','bedroom']
    }]
   };
  }
  var lv=F.storeys===2?[{h:KM.r2(F.storeyH-.14)},{h:KM.r2(F.wallH-F.storeyH-.14)}]:[{h:KM.r2(F.wallH-.14)}];
  var dzB=KM.r3(F.zOff+F.d*.5);
  return {
   set:'talovolci',
   key:H.id,
   name:'Modular Talovolci house ('+H.wealth+')',
   culture:'talovolci',
   wealth:wNum,
   types:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],
   rooms:[],
   bodies:[{
    id:'house',
    poly:KM.rect(F.w,F.d,0,F.zOff),
    y:F.plinthY,
    levels:lv,
    wall:.46,
    roof:'gable',
    doors:[{at:[0,dzB],w:1.88,swing:'none'}],
    program:F.storeys===2?prog:(H.wealth==='rich'?['tv_veteran_hall','bedroom','kitchen']:prog)
   }]
  };
 }

 var RULES={
  spiralAlwaysClockwise:function(H){
   var sty=H.style;
   return sty&&sty.spiralHand===1?[]:['Talovolci modular houses must carry clockwise (+1) spiralHand'];
  },
  cloudGiantDoorClearance:function(H){
   return H.frame&&H.frame.doorH>=3.0?[]:['Cloud Giant modular house doorH must be >= 3.0 m'];
  }
 };

 return Object.assign(KM.create({
  name:'TVMOD',
  idPrefix:'tvmod-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH,
  cap:CAP,
  frameTris:FRAME_TRIS,
  frameOf:frameOf,
  styleOf:styleOf,
  fill:fill,
  needOf:needOf,
  interior:interiorOf,
  rules:RULES
 }),{BOXES:BOXES,CAP:CAP});
})();
if(typeof module!=='undefined'&&module.exports)module.exports=TVMOD;
