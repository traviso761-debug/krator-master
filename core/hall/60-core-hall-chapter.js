// ================================================================= CORE — hall: the Order of Historians' chapterhouses (KHALL.chapter)
// [G data]: plain records and pure functions; no three.js, no DOM. Step C0 of core/hall/PLAN-CHAPTERHOUSES.md (the owner,
// 2026-12-07: "commence build"; every proposal of the plan agreed). A chapterhouse is a programme of a fourth kind, 'chapter':
// the rooms the Order's house in a town needs, each counted from its monks and lay brothers and its rank. The nineteen houses
// of core/region/MONASTERY-NETWORK-SCOPE.md are fixed records (KHALL.CHAPTERS); a town asks for its chapter by node.
//   KHALL.CHAPTERS                 [{node, place, px, culture, kit, monks, lay, rank, status, tower, own, notes}]: status 'build'
//                                  (a chapterhouse of the Order's common form, drawn by its host's kit), 'exists' (built in its own
//                                  form: Qiblai's spoke, Theodiga, the High Rift, White Gills...), 'monastery', 'cells', 'ruin'
//   KHALL.CHAPTER_RANKS            cell, priory, chapter, regional: the monks each takes and what each adds
//   KHALL.chapter({node | monks, lay, rank, culture, own, tower, seed, id})   the programme; a node that is not a chapterhouse of the
//                                  common form (a monastery, a ruin, Qiblai's spoke: the owner, 2026-12-07, "Qiblai doesn't have an
//                                  order chapterhouse, only a geomancer one") is refused
//   KHALL.validate, KHALL.text     take a chapter as they take a guild's hall
// What every chapter holds (PLAN-CHAPTERHOUSES.md section 3; proposed numbers, one table):
//   the drum hall, a seat a monk and one for every two lay brothers (a cell's is a reading room); the scriptorium, a desk for every
//   four monks; the library, 200 volumes a monk (the copies Longsong sends); the cells, a cot a monk (in blocks of sixteen, cells.N); the refectory, a seat a
//   resident at each of its sittings (two over 60); the kitchen; the guest hall, a bed for every ten monks; the whisper cell (one
//   console: Ruling #89, every established chapter from a priory up); the porter; the chapter's own room (the node's); the lay
//   brothers' quarters; the stores, ninety days of food for every resident; an infirmary in a regional chapter; a regional
//   chapter's workshop and mule stable. The forecourt is its yard (the blue pool, the stele of the vow); the tower, in the host's
//   own form, is what a visitor remembers.
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K)throw new Error('core/hall: 10-core-hall.js first');
 const r1=v=>Math.round(v*10)/10,ceil=Math.ceil;
 const room=(id,name,use,area,holds,o)=>Object.assign({id,name,use:use||'',area:r1(area),holds:holds||{}},o||{});
  const CSTD={cell:7.2,          // a monk's cell: a cot, a chest, a desk under the window
  desk:3.6,                     // a scriptorium desk and the room to sit at it
  volumes:200,                  // the library's volumes a monk
  perShelf:250,                 // volumes in a 1.2 m bookcase
  food_kg:.7, foodDays:90,      // a resident's food a day; the stores hold a season
  guestsPer:10, infirmPer:20};
 /* the Order's own furniture (kits/catalog krator-master-furniture-oidong.js), the same in every house of the Order whatever its host:
    KHALL.spec lays a chapter (and every hall of a spec marked order: Keepwell) with these over the kit's pieces. The copying bench
    seats two scribes (per: 2 desks); the console is the whisper cell's salvaged radio. */
 const ORDER_PIECES={desk:{key:'oidong_scriptorium_bench',w:2.2,d:1,per:2},console:{key:'oidong_radio_console',w:2.4,d:1.25}};
 const CHAPTER_RANKS={cell:{monks:[2,12],name:'cell',adds:'a reading room, cells, the stores; no drum hall, no tower, no radio'},
  priory:{monks:[12,30],name:'priory',adds:'the drum hall, the tower and the whisper cell, one gallery storey'},
  chapter:{monks:[30,80],name:'chapter',adds:'the forecourt and pool, two gallery storeys, a scriptorium, a library, a guest hall'},
  regional:{monks:[80,160],name:'regional chapter',adds:'a second court: the lay ward, an infirmary, a workshop, a mule stable'}};
 const chapterRank=m=>m>=80?'regional':m>=30?'chapter':m>=12?'priory':'cell';
 /* the nineteen houses (MONASTERY-NETWORK-SCOPE.md section 2; PLAN-CHAPTERHOUSES.md section 2) and the chapter's own room:
    [id, name, use, area]. Lay brothers: the scope's where it gives them, else about four to every ten monks (proposed) */
 const N=(node,place,px,culture,kit,monks,lay,rank,status,tower,own,notes)=>({node,place,px,culture,kit,monks,lay,rank,status,tower,own,notes:notes||''});
 const CHAPTERS=[
  N('HM-01','Longsong',[1228.88,1621.23],'oidong','settlements/longsong',1000,500,'monastery','exists',null,null,'the motherhouse'),
  N('HM-02','Tiguantin Viejo',[1138,858],'guari','biomes/ehighlands',0,0,'cell','ruin',null,null,'the entombed first monastery; staged from Keepwell'),
  N('HM-03','Qiblai',[922.1,1594.9],'qiblai','kits/qiblai',300,0,'monastery','exists',null,null,'the saffron spoke on the Prismatic Council; not a chapterhouse (Qiblai\'s only chapterhouse is the Geomancers\')'),
  N('HM-04','Theodiga',[908,1535],'xanadu','settlements/theodiga',25,0,'priory','exists',null,null,'rooms in the arcology'),
  N('HM-05','White Gills',[1015,1430],'oidong','biomes/gills',15,0,'priory','exists',null,null,'the Longsong-style hospice'),
  N('HM-06','the High Rift',[1572,1643],'xanadu','openworld/oidong-highrift',1200,0,'monastery','exists',null,null,'three priories'),
  N('HM-07','Ostrukh-on-Water',[1516,1471],'yuni','kits/yuni',18,6,'priory','build','a Sankore spire on Xanadu terraces',['codebooks','the codebook and cell store','the mule trail\'s freight: codebooks, energy cells, lenses',16]),
  N('HM-08','Yuni',[1263,1089],'yuni','kits/yuni',25,110,'chapter','build','the Sankore spire',['ear','the Ear\'s desk','the dish\'s logbooks and the timing clock',30],'the original; the Ear itself stands on its butte'),
  N('HM-08b','Locus',[1267,1043],'locus','kits/locus',6,2,'cell','build','none',['instruments','the instrument room','beside the Geomancers\' chapterhouse: shared instruments',24],'the Yuni desk'),
  N('HM-09','Verge',[1268,949],'yuni','settlements/verge',65,26,'chapter','build','a Sankore spire on the upper terrace',['chroniclers','the field chroniclers\' room','camel and boat reports, the Dasri oasis map',30]),
  N('HM-10','Keepwell at Talia',[1073,939],'talia','core/region/KEEPWELL-SCOPE.md',664,136,'monastery','build',null,null,'the second house: its own plan'),
  N('HM-11','Iziz',[963,985],'iziz','kits/iziz-vernacular',120,48,'regional','build','a stepped cornice tower with a copper finial',['almanac','the almanac room','barometers, the storm tables, the treaty copies',40]),
  N('HM-11b','Porta Marr',[926,1014],'marr','kits/marr',40,16,'chapter','build','Marr\'s own tower',['harbour','the harbour log','the tide and ship registers',20]),
  N('HM-12','Kautoa',[964,725],'islander','kits/islanders',55,22,'chapter','build','the Sumba spire roof over the drum',['region87','the chroniclers\' room for the Beast Rider lands','radio-free field reports',24]),
  N('HM-13','Jimjam',[745,546],'jimjam','settlements/jimjam',45,18,'chapter','build','a Tudor clustered chimney stack',['longcount','the Long Count copy room','the day-keepers\' tables copied, the Raja\'s Eye log',30],'built: jj_order_chapterhouse (CH_G), to enlarge to 45'),
  N('HM-13b','Dilihan',[744,663],'dilihan','kits/dilihan',30,12,'chapter','build','a malqaf wind-catcher',['relay','the Cut\'s relay room','the pass reports',20]),
  N('HM-14','Silkhead',[934,424],'silkhead',null,140,56,'regional','build','a timber watch tower',['expedition','the expedition yard store','the Ria Valley parties\' kit',60],'owed a kit'),
  N('HM-15','Roketstad',[632,716],'highlands-republican','kits/highlands',50,20,'chapter','build','a bell frame with a weather vane',['copper','the copper and electrolyte store','discreet',16]),
  N('HM-16','Lux',[498,644],'eternian','kits/eternian',40,10,'chapter','build','none',['cellar','the bricked cellar','the console behind a false wall',14],'no tower; the Order\'s forms muted'),
  N('HM-17','Dalab',[477,1108],'dalab','kits/dalab',80,32,'regional','build','a stone stele-tower',['catalogue','the catalogue study','The God\'s gene catalogues, under the Genepriests\' eye',36]),
  N('HM-17b','Ys',[788,741],'hykkousoi','settlements/ys',60,24,'chapter','build','an urchin spire',['signalwatch','the signal watch','the tide tables and the Voth watch',24],'the reef-scriptorium'),
  N('HM-18','Blakhed',[441,1400],'fellgang','settlements/blakhed',45,18,'chapter','build','a battered stone tower',['icehouse','the ice house','and the Labyrinth reports',20]),
  N('HM-19','Voth',[742,1018],'voth',null,12,0,'cell','ruin',null,null,'persecuted: cellar safe-houses; the stormed chapterhouse a burnt shell')];
 /* the programme */
 function chapter(o){o=o||{};const Nd=o.node?CHAPTERS.find(c=>c.node===o.node):null;if(o.node&&!Nd)throw new Error('KHALL.chapter: no node '+o.node);
  if(Nd&&(Nd.status!=='build'||!CHAPTER_RANKS[Nd.rank]))throw new Error('KHALL.chapter: '+Nd.node+' ('+Nd.place+') is not a chapterhouse of the common form: '+(Nd.notes||Nd.status));
  const seed=(o.seed==null?0:o.seed)>>>0,monks=o.monks!=null?o.monks:Nd?Nd.monks:30;
  const rank=o.rank||(Nd&&CHAPTER_RANKS[Nd.rank]?Nd.rank:chapterRank(monks)),Rk=CHAPTER_RANKS[rank];if(!Rk)throw new Error('KHALL.chapter: no rank '+rank);
  const lay=o.lay!=null?o.lay:Nd?Nd.lay:Math.round(monks*.4),res=monks+lay,sit=res>60?2:1,own=o.own||(Nd&&Nd.own)||null,R=[];
  const big=rank!=='cell',drumSeats=monks+ceil(lay/2),vol=monks*CSTD.volumes,kg=Math.round(res*CSTD.food_kg*CSTD.foodDays);
  if(big)R.push(room('drum','the drum hall','under the cone and its lantern: benches in rings round the reading lectern; the chapter reads the Record\'s copy here',drumSeats*K.STD.seat+20,{seats:drumSeats}));
  else R.push(room('reading','the reading room','a table and the shelves the cell keeps',14+monks*3.4,{seats:monks,volumes:vol}));
  if(rank==='chapter'||rank==='regional'){const desks=ceil(monks/4);R.push(room('scriptorium','the scriptorium','a desk for every four monks under the gallery\'s windows',desks*CSTD.desk+8,{desks}));
   R.push(room('library','the library','the copies Longsong sends, the chapter\'s own reports',ceil(vol/CSTD.perShelf)*1.6+12,{volumes:vol}));}
  else if(rank==='priory')R.push(room('library','the library','the priory\'s copies and its own records',ceil(vol/CSTD.perShelf)*1.6+8,{volumes:vol}));
  /* the cells in blocks of sixteen (a gallery's run), the lay quarters in blocks of twenty-four: ids cells.1.., lay.1.. */
  const blocks=(n,per)=>{const k=ceil(n/per),out=[];let left=n;for(let i=0;i<k;i++){const b=ceil(left/(k-i));out.push(b);left-=b;}return out;};
  blocks(monks,16).forEach((b,i)=>R.push(room('cells.'+(i+1),'the monks\' cells'+(monks>16?' ('+(i+1)+')':''),'a cot, a chest, a desk under the window',b*CSTD.cell,{cots:b,sleepers:b},{group:'cells'})));
  const rseats=ceil(res/sit);R.push(room('refectory','the refectory','long tables; '+(sit>1?'two sittings':'one sitting'),rseats*K.STD.mess+8,{seats:rseats,sittings:sit}));
  R.push(room('kitchen','the kitchen','the hearth, the water, the scullery',10+res*.22,{hearths:1}));
  if(big){const g=Math.max(2,ceil(monks/CSTD.guestsPer));R.push(room('guests','the guest hall','for scholars and travellers of the Order',g*K.STD.bed+6,{beds:g,sleepers:0}));
   R.push(room('whisper','the whisper cell','windowless, under the tower: the Ancient console, its energy cells, the cipher desk; one door, one key (Ruling #89)',14,{consoles:1},{sealed:true}));
   R.push(room('porter','the porter\'s lodge','at the gate',9,{porters:1}));}
  if(own)R.push(room(own[0],own[1],own[2],own[3],{desks:2},{own:true}));
  if(lay)blocks(lay,24).forEach((b,i)=>R.push(room('lay.'+(i+1),'the lay brothers\' quarters'+(lay>24?' ('+(i+1)+')':''),'double bunks, a chest a sleeper',b*K.STD.bunk*1.2+4,{beds:ceil(b/2)*2,sleepers:b},{group:'lay'})));
  R.push(room('stores','the stores','ninety days of food for the house, on shelves',ceil(kg/400)*1.6+8,{kg}));
  if(rank==='regional'){const b=ceil(monks/CSTD.infirmPer);R.push(room('infirmary','the infirmary','beds, the physic chest',b*6+6,{beds:b,sleepers:0}));
   R.push(room('workshop','the workshop','the bindery and the lamp and lens bench',30,{benches:4}));
   R.push(room('stable','the mule stable','the chapter\'s mules for the roads',8*K.STD.stall/2+6,{mules:8}));}
  const yard={name:'the forecourt',use:'the blue pool, the stele of the vow, a bench under a tree',area:r1(50+monks*1.6),gate:2.8};
  const tower=o.tower!==undefined?o.tower:Nd?Nd.tower:'a tower';
  const show={name:big&&tower&&tower!=='none'?'the tower ('+tower+')':'the parabolic gate between its pylons',count:1};
  const name=(Nd?'the chapter of the Order at '+Nd.place:'a chapter of the Order of Historians')+(rank==='chapter'?'':' ('+Rk.name+')');
  const P={id:o.id||('chapter.'+(Nd?Nd.node:rank)+'#'+seed),kind:'chapter',rank,node:Nd?Nd.node:null,place:Nd?Nd.place:null,name,culture:o.culture!=null?o.culture:Nd?Nd.culture:null,seed,
   counts:{monks,lay,residents:res,sittings:sit,volumes:vol,food_kg:kg},rooms:R,yard,show,tower:big?tower:null,
   board:{notices:rank==='regional'?16:rank==='chapter'?10:rank==='priory'?6:4,posts:['copies wanted','reports sought','an escort for the Order','the Order hires']},
   frame:'chapter',reuse:null,src:Nd?'scope':'proposed'};
  const rooms=r1(P.rooms.reduce((s,r)=>s+r.area,0));P.area={rooms,yard:P.yard.area,lot:r1(rooms*.62+P.yard.area*1.15)};return P;}
 /* the rules */
 function chapterFaults(P){const f=[],by={},c=P.counts,Rk=CHAPTER_RANKS[P.rank];
  for(const r of P.rooms){if(by[r.id])f.push(r.id+': two rooms of this id');by[r.id]=r;
   if(typeof r.area!=='number'||!isFinite(r.area)||r.area<0)f.push(r.id+': its area is not a number');
   for(const k in r.holds)if(typeof r.holds[k]!=='number'||!isFinite(r.holds[k])||r.holds[k]<0)f.push(r.id+': '+k+' is not a count');
   if(r.holds.sleepers!=null&&(r.holds.beds!=null?r.holds.beds:r.holds.cots)<r.holds.sleepers)f.push(r.id+': '+r.holds.sleepers+' sleepers and fewer beds');}
  if(!Rk)return f.concat(['an unknown rank '+P.rank]);
  if(c.monks<1)f.push('a chapter with no monks');
  const grp=g=>P.rooms.filter(r=>r.group===g),sum=(a,k)=>a.reduce((t,r)=>t+(r.holds[k]||0),0),cl=grp('cells'),ly=grp('lay');
  if(!cl.length||sum(cl,'sleepers')!==c.monks||sum(cl,'cots')<c.monks)f.push('the cells do not sleep the '+c.monks+' monks');
  if(cl.some(r=>r.holds.sleepers>16))f.push('a block of cells over sixteen');
  const big=P.rank!=='cell';
  if(big&&(!by.drum||by.drum.holds.seats<c.monks))f.push('the drum hall does not seat the monks');
  if(!big&&(!by.reading||by.reading.holds.seats<c.monks))f.push('the reading room does not seat the monks');
  if(big&&(!by.whisper||!by.whisper.sealed||by.whisper.holds.consoles!==1))f.push('an established chapter without its sealed whisper cell (Ruling #89)');
  if(!big&&by.whisper)f.push('a cell with a radio: the cells have none');
  if(!big&&by.drum)f.push('a cell with a drum hall');
  if((P.rank==='chapter'||P.rank==='regional')&&(!by.scriptorium||by.scriptorium.holds.desks*4<c.monks))f.push('fewer scriptorium desks than one for every four monks');
  const lib=by.library||by.reading;if(!lib||!(lib.holds.volumes>=c.monks*CSTD.volumes))f.push('the library holds fewer than '+CSTD.volumes+' volumes a monk');
  if(!by.refectory||by.refectory.holds.seats*by.refectory.holds.sittings<c.residents)f.push('the refectory does not feed the house at its sittings');
  if(c.lay&&sum(ly,'sleepers')!==c.lay)f.push('the lay brothers have no beds');
  if(!by.stores||by.stores.holds.kg<c.residents*CSTD.food_kg*CSTD.foodDays-1)f.push('the stores hold less than ninety days for the house');
  if(P.rank==='regional'&&(!by.infirmary||!by.workshop||!by.stable))f.push('a regional chapter without its infirmary, workshop or stable');
  if(P.rank!=='regional'&&(by.infirmary||by.stable))f.push('a '+P.rank+' with a regional chapter\'s rooms');
  if(!(P.yard&&P.yard.area>0&&P.yard.gate>=2.4))f.push('the forecourt: none, or a gate a cart of books will not pass');
  if(!P.show||!P.show.name)f.push('nothing a visitor remembers');
  if(!P.board||!(P.board.notices>0))f.push('no board');
  return f;}
 const validate0=K.validate,text0=K.text;
 K.validate=P=>P&&P.kind==='chapter'?chapterFaults(P):validate0(P);
 K.text=function(P){if(!P||P.kind!=='chapter')return text0(P);const c=P.counts,L=[],pad=(s,n)=>(s+'                                        ').slice(0,n);
  L.push(P.name.charAt(0).toUpperCase()+P.name.slice(1)+'   ['+P.id+']');
  L.push('  '+c.monks+' monks, '+c.lay+' lay brothers ('+c.residents+' residents); a '+CHAPTER_RANKS[P.rank].name+(P.culture?', in '+P.culture+'\'s kit':'')+(P.tower?'; the tower: '+P.tower:'')+'.');
  for(const r of P.rooms){const h=Object.keys(r.holds).map(k=>r.holds[k]+' '+k).join(', ');L.push('  '+pad(r.name,34)+pad(r.area+' m2',10)+h+(r.own?'   *':'')+(r.sealed?'   (sealed)':''));}
  L.push('  '+pad(P.yard.name,34)+pad(P.yard.area+' m2',10)+'gate '+P.yard.gate+' m; '+P.yard.use);
  L.push('  A visitor remembers: '+P.show.name+'. The board: '+P.board.notices+' notices.');
  L.push('  Rooms '+P.area.rooms+' m2, forecourt '+P.area.yard+' m2, a lot of about '+P.area.lot+' m2.   (* the chapter\'s own room)');
  return L.join('\n');};
 Object.assign(K,{CSTD,ORDER_PIECES,CHAPTER_RANKS,CHAPTERS,chapterRank,chapter});
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
