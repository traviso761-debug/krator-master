/* prefix: vr */
// ================================================================= VRIVOLCI MODULAR HOUSES: [G data] RECORD (`VRMOD` on `core/modhouse`)
// Pure data & order-free KRAND draws (zero THREE, zero DOM, zero `.style.` chains, zero numeric `||` defaults).
// Synthesizes Gaulish thatch/gable-horn/breacan styling over Dalab cyclopean & Shumari ablaq/ishigaki substrates:
//   - poor:   Battered Dalab/Shumari basalt drum-roundhouse or runaway freedman terrace cot under Gaulish fern-thatch
//   - middle: Dual-scale Giant (4.45 m) + human freedman (2.20 m) ablaq-and-murus terrace steading
//   - rich:   Monumental Dalab-battered ablaq hall with defaced-Eye spiral lintel, breacan banners & dual-scale porch

var VRMOD=(function(){
 'use strict';
 var KM=(typeof KMODHOUSE!=='undefined'&&KMODHOUSE)?KMODHOUSE:(typeof require==='function'?require('../../../core/modhouse/10-core-modhouse.js'):null);
 if(!KM)throw new Error('53m-vr-mod-record: load core/modhouse/10-core-modhouse.js first');

 var BOXES={
  'vr-poor':{w:16.2,d:17.8,h:13.8},
  'vr-middle':{w:20.4,d:20.8,h:15.2},
  'vr-rich':{w:23.6,d:22.8,h:16.8}
 };

 var PARTS={
  'thatch-fern':{slot:'roof',tris:560,label:'Steep Greenstep spiral-fern thatch'},
  'thatch-reed':{slot:'roof',tris:540,label:'Hollow-Way bundled reed thatch'},
  'turf-basalt':{slot:'roof',tris:520,label:'Mare-step turf & moss sod'},
  'slate-rille':{slot:'roof',tris:540,label:'Coursed Clodosriba rille-slate'},

  'sub-dalab':{slot:'substrate',tris:620,label:'Battered Dalab cyclopean & ochre earth + Gaulish murus & daub'},
  'sub-ablaq':{slot:'substrate',tris:660,label:'Battered flood-basalt ishigaki + Gaulish cedar murus & wattle-daub'},
  'sub-cork':{slot:'substrate',tris:520,label:'Basalt ishigaki + sprawl-oak cork & Gaulish half-timber'},

  'entry-giant':{slot:'entry',tris:420,label:'4.45 m Giant trilithon spiral portal'},
  'entry-dual':{slot:'entry',tris:640,label:'Paired 4.45 m Giant + 2.20 m freedman dual-scale portals'},

  'emblem-defaced':{slot:'emblem',tris:340,label:'Chiselled-out Dalab Eye recarved with clockwise spirla'},
  'emblem-torc':{slot:'emblem',tris:280,label:'Gilt-bronze Freedmans Torc & broken shackle'},

  'banner-none':{slot:'banner',tris:0,label:'Bare cedar rafters'},
  'banner-breacan':{slot:'banner',tris:260,label:'Hung weld-woad-madder breacan banners'},

  'yard-none':{slot:'yard',tris:0,label:'Clear basalt flagstone terrace'},
  'yard-brazier':{slot:'yard',tris:240,label:'Warm rille-iron tripod fire-brazier'},
  'yard-stele':{slot:'yard',tris:320,label:'Dual-script Ogham & folk-letter oath stele'}
 };

 var WEALTH={
  poor:{
   frame:[['drum-round',3],['terrace-hall',2]],
   roof:[['thatch-fern',3],['thatch-reed',2],['turf-basalt',1]],
   substrate:[['sub-dalab',3],['sub-cork',2]],
   entry:[['entry-giant',2],['entry-dual',2]],
   emblem:[['emblem-defaced',3],['emblem-torc',2]],
   banner:[['banner-none',2],['banner-breacan',2]],
   yard:[['yard-brazier',3],['yard-none',1]]
  },
  middle:{
   frame:[['dual-steading',3],['drum-hall',2]],
   roof:[['thatch-reed',3],['thatch-fern',2],['slate-rille',1]],
   substrate:[['sub-ablaq',3],['sub-dalab',2]],
   entry:[['entry-dual',4],['entry-giant',1]],
   emblem:[['emblem-defaced',3],['emblem-torc',2]],
   banner:[['banner-breacan',4]],
   yard:[['yard-stele',2],['yard-brazier',3]]
  },
  rich:{
   frame:[['torc-compound',3],['great-drum',2]],
   roof:[['slate-rille',2],['thatch-fern',3]],
   substrate:[['sub-ablaq',3],['sub-dalab',3]],
   entry:[['entry-dual',5]],
   emblem:[['emblem-defaced',3],['emblem-torc',3]],
   banner:[['banner-breacan',5]],
   yard:[['yard-stele',4],['yard-brazier',2]]
  }
 };

 var CAP={poor:22000,middle:30000,rich:38000};
 var FRAME_TRIS={poor:1650,middle:2400,rich:3300};

 function polyCircle(R,n,cx,cz){
  var out=[],cx0=cx==null?0:cx,cz0=cz==null?0:cz;
  for(var i=0;i<n;i++){
   var a=(i+.5)*Math.PI*2/n;
   out.push([KM.r3(cx0+Math.sin(a)*R),KM.r3(cz0+Math.cos(a)*R)]);
  }
  return out;
 }

 function frameOf(seed,wealth,kind){
  var box=BOXES['vr-'+wealth]||BOXES['vr-middle'];
  var plinthY=wealth==='poor'?.58:(wealth==='middle'?.74:.92);
  var wallH=wealth==='poor'?5.35:(wealth==='middle'?5.65:6.05);
  var isDrum=kind==='drum-round'||kind==='drum-hall'||kind==='great-drum';
  if(isDrum){
   var R=kind==='drum-round'?KM.r2(KM.rng(seed,'R',5.4,6.0)):(kind==='drum-hall'?KM.r2(KM.rng(seed,'R',6.6,7.3)):KM.r2(KM.rng(seed,'R',7.6,8.3)));
   var roofH=KM.r2(R*.76);
   return {
    lot:{w:box.w,d:box.d},
    frame:{
     kind:kind,shape:'drum',R:R,w:KM.r2(R*2),d:KM.r2(R*2),
     plinthY:plinthY,wallH:wallH,roofH:roofH,storeys:1,giantDoorH:4.45,humanDoorH:2.20,zOff:-.75,box:box
    }
   };
  }
  var w=wealth==='poor'?KM.r2(KM.rng(seed,'w',11.6,12.8)):(wealth==='middle'?KM.r2(KM.rng(seed,'w',14.8,16.4)):KM.r2(KM.rng(seed,'w',17.6,19.4)));
  var d=wealth==='poor'?KM.r2(KM.rng(seed,'d',10.6,11.8)):(wealth==='middle'?KM.r2(KM.rng(seed,'d',12.4,13.8)):KM.r2(KM.rng(seed,'d',14.2,15.8)));
  var rise=KM.r2(KM.rng(seed,'rise',3.4,4.3));
  return {
   lot:{w:box.w,d:box.d},
   frame:{
    kind:kind,shape:'rect',R:0,w:w,d:d,
    plinthY:plinthY,wallH:wallH,roofH:rise,storeys:1,giantDoorH:4.45,humanDoorH:2.20,zOff:-.80,box:box
   }
  };
 }

 function styleOf(seed,wealth,frame){
  var M=WEALTH[wealth]||WEALTH.middle;
  return {
   wealth:wealth,
   substrate:KM.pickW(seed,'sty.sub',M.substrate),
   roof:KM.pickW(seed,'sty.roof',M.roof),
   spiralHand:1,
   warmLightOnly:true
  };
 }

 function fill(seed,wealth,frame,sty){
  var M=WEALTH[wealth]||WEALTH.middle;
  var sub=sty.substrate,rf=sty.roof;
  return {
   'R0.roof':rf,
   'W0.substrate':sub,
   'F.entry':KM.pickW(seed,'slot.entry',M.entry),
   'F.emblem':KM.pickW(seed,'slot.emblem',M.emblem),
   'F.banner':KM.pickW(seed,'slot.banner',M.banner),
   'Y.yard':KM.pickW(seed,'slot.yard',M.yard)
  };
 }

 function needOf(H){
  var dual=H.slots['F.entry']==='entry-dual';
  return {
   culture:'vrivolci',
   giantDoorH:H.frame.giantDoorH,
   humanDoorH:dual?H.frame.humanDoorH:null,
   dualScale:dual
  };
 }

 function interiorOf(H){
  var F=H.frame;
  var wNum=H.wealth==='poor'?.24:(H.wealth==='middle'?.55:.86);
  var dual=H.slots['F.entry']==='entry-dual';
  if(F.shape==='drum'){
   var dzD=KM.r3(F.zOff+F.R*Math.cos(Math.PI/12));
   return {
    set:'vrivolci',
    key:H.id,
    name:'Modular Vrivolci drum house ('+H.wealth+')',
    culture:'vrivolci',
    wealth:wNum,
    types:['single-family dwelling'],
    lot:[H.lot.w,H.lot.d],
    rooms:[],
    bodies:[{
     id:'drum',
     poly:polyCircle(F.R,12,0,F.zOff),
     y:F.plinthY,
     levels:[{h:KM.r2(F.wallH-.18)}],
     wall:.60,
     roof:'hip',
     doors:[{at:[0,dzD],w:2.35,swing:'none'}],
     program:H.wealth==='poor'?['cottage']:(H.wealth==='rich'?['vr_council_hall','kitchen','bedroom']:['living','bedroom'])
    }]
   };
  }
  var dzR=KM.r3(F.zOff+F.d*.5);
  var drs=dual?[{at:[-1.35,dzR],w:2.35,swing:'none'},{at:[2.55,dzR],w:1.30,swing:'none'}]:[{at:[0,dzR],w:2.35,swing:'none'}];
  return {
   set:'vrivolci',
   key:H.id,
   name:'Modular Vrivolci terrace house ('+H.wealth+')',
   culture:'vrivolci',
   wealth:wNum,
   types:['single-family dwelling'],
   lot:[H.lot.w,H.lot.d],
   rooms:[],
   bodies:[{
    id:'terrace',
    poly:KM.rect(F.w,F.d,0,F.zOff),
    y:F.plinthY,
    levels:[{h:KM.r2(F.wallH-.18)}],
    wall:.58,
    roof:'gable',
    doors:drs,
    program:H.wealth==='poor'?['cottage']:(H.wealth==='rich'?['vr_council_hall','bedroom','kitchen']:['living','bedroom','kitchen'])
   }]
  };
 }

 var RULES={
  spiralClockwise:function(H){
   var sty=H.style;
   return sty&&sty.spiralHand===1?[]:['Vrivolci modular houses must carry clockwise (+1) spiralHand'];
  },
  warmHearthLightOnly:function(H){
   var sty=H.style;
   return sty&&sty.warmLightOnly===true?[]:['Vrivolci modular houses reject cold Dalab God-light'];
  },
  freeGiantVaultAndDoor:function(H){
   return H.frame&&H.frame.giantDoorH>=4.2&&H.frame.wallH>=5.0?[]:['Free Giant modular house must clear >=4.2 m door and >=5.0 m vault'];
  }
 };

 return Object.assign(KM.create({
  name:'VRMOD',
  idPrefix:'vrmod-',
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
if(typeof module!=='undefined'&&module.exports)module.exports=VRMOD;
