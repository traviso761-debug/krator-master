/* ================================================================= RED-CHALK REIVERS: the drawer on the reivers page (88r)
   [draw]: kits/highlands/PLAN-REIVERS.md step R2. RVMOD (88p) makes a house's record, RVPLAN (88q) lays it out as primitives,
   RVCODE (88s) makes the code's pieces and the camp gear, RVHOLD (88u) lays a whole hold or a lie-up; this file draws their
   primitives through the kit's instancing (kdef/kput), one kit item per (primitive kind, material), as the frontier's 88r
   does. The materials are the north-basin families (kits/north-basin/materials.json, bound by the page's 88y as the
   'northbasin' pack: MAT.rv* keys, each aliased to its family) and the Highlands kit's own keys ('hl:wood' is MAT.wood, logs,
   shingle). A door leaf is a real door (core/door through the Vernacular's IZDOOR), shut but not locked; every planned door
   is counted for the verify harness's doors-cut assert (globalThis.KDOORCUT['highlands-reivers']) and every house's rooms
   are queued for furnishing (RV_JOBS, targets/reivers/94f).
   Defs: rv_house_poor / rv_house_middle / rv_house_rich (o.v the variant, o.stage, o.role), rv_code (o.kind, its options),
   rv_lieup (o.visit, o.stage), rv_hold (o.stage). */
const RV_FAM={basalt:0x3c3a38,turf:0x6a6a3c,felt:0x9a8a74,poplar:0x8a7254,tarp:0x8c7c5c,salvage:0x8a5a40,plaster:0xe8e0cc,rammed:0xa88a68,
 adobe:0xb39270,dung:0x5a4a34};
const RV_MAT={};
const RV_PLACED=[];   /* every house drawn: {key, house, plan} (verify.py reads it) */
const RV_PIECES=[];   /* every piece drawn: {key, kind, counts} */
const RV_HOLDS=[];    /* every hold and lie-up drawn: {key, rec} */
const RV_JOBS=[];     /* every house's rooms to furnish: {key, item, x, z, ry, y, r0} */
(function rvMats(){
 for(const f in RV_FAM){const k='rv'+f[0].toUpperCase()+f.slice(1);
  MAT[k]=vWorldUV(new THREE.MeshStandardMaterial({color:vC(RV_FAM[f]),roughness:f==='salvage'?.7:.92,metalness:f==='salvage'?.35:0}),.5);
  RV_MAT[f]=k;}
 MAT.rvDark=new THREE.MeshStandardMaterial({color:vC(0x241c18),roughness:1,metalness:0});
 MAT.rvBrass=new THREE.MeshStandardMaterial({color:vC(0xb08a3c),roughness:.35,metalness:.85});
 MAT.rvOrange=new THREE.MeshStandardMaterial({color:vC(0xe07a2a),roughness:.85,metalness:0,emissive:vC(0x8a3a10),emissiveIntensity:.6});
 Object.assign(RV_MAT,{dark:'rvDark',brass:'rvBrass',orange:'rvOrange','hl:wood':'wood','hl:logs':'logs','hl:shingle':'shingle','hl:woodV':'woodV'});
 RV_MAT.ladder=RV_MAT.poplar;   /* the tower's ladder is its own kit item (rv_box_ladder), a fixture 94f marks probeSkip */
})();
const RV_GEO=(function(){
 const box=new THREE.BoxGeometry(1,1,1).translate(0,.5,0);
 const cyl=new THREE.CylinderGeometry(.5,.5,1,16).translate(0,.5,0);
 const vault=new THREE.CylinderGeometry(1,1,1,16,1,false,0,Math.PI).rotateZ(Math.PI/2);
 const hip=new THREE.ConeGeometry(Math.SQRT1_2,1,4,1).rotateY(Math.PI/4).translate(0,.5,0);
 return{box,cyl,vault,dome:VDOME,hip};
})();
function rvItem(geo,m){const name='rv_'+geo+'_'+m.replace(':','_');if(!KIT.defs[name])kdef(name,RV_GEO[geo],MAT[RV_MAT[m]]||MAT.rvRammed);return name;}
function rvQ(ry,rx){return new THREE.Quaternion().setFromEuler(new THREE.Euler(rx||0,ry||0,0,'YXZ'));}
function rvPut(p){const q=rvQ(p.ry,p.rx),c=p.c?vC(p.c):null;
 if(p.k==='box'||p.k==='cyl'||p.k==='hip')kput(rvItem(p.k,p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='vault')kput(rvItem('vault',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d/2],c);
 else if(p.k==='dome')kput(rvItem('dome',p.m),[p.x,p.y,p.z],q,[p.w/2,p.h,p.d/2],c);
 else throw new Error('rvPut: the reivers planner draws no '+p.k);
}
/* a primitive moved into a frame placed at (x, y, z) and turned by ry (the kit's turn convention, loc in 69c) */
function rvMove(p,x,y,z,ry){const q=loc(x,z,p.x,p.z,ry);return Object.assign({},p,{x:q[0],y:p.y+y,z:q[1],ry:(p.ry||0)+ry});}
function rvDoorCount(){const KC=(globalThis.KDOORCUT=globalThis.KDOORCUT||{});return KC['highlands-reivers']||(KC['highlands-reivers']={planned:0,cut:0,uncut:0,first:[]});}
/* draw a plan's primitives at (x, y, z, ry) in the builder's frame: the leaves as real doors */
function rvPrims(key,prims,x,y,z,ry){
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p0 of prims){const p=(x||y||z||ry)?rvMove(p0,x||0,y||0,z||0,ry||0):p0;
  if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:false,id:key+'.door'+(n++)});continue;}
  rvPut(p);}
}
/* a house: its plan drawn, its planned doors counted, its rooms queued at the house's place in the world */
function rvHouseDraw(key,H,x,z,ry){
 const R=RVPLAN.plan(H);rvPrims(key,R.prims,x,0,z,ry);
 RV_PLACED.push({key,house:H,plan:R});
 if(!H.interior)return R;
 const cnt=rvDoorCount(),cut=new Set(R.cuts),seen=new Set();
 for(const Rm of H.interior.rooms)for(const d of Rm.doors){if(seen.has(d.id))continue;seen.add(d.id);cnt.planned++;
  if(cut.has(d.id))cnt.cut++;else{cnt.uncut++;if(cnt.first.length<12)cnt.first.push({key,room:Rm.id,door:d.id,at:d.at,why:'no wall opening'});}}
 const C=VERN.cur;
 if(C){const w=loc(C.x,C.z,x||0,z||0,C.ry);RV_JOBS.push({key,item:H.interior,x:w[0],z:w[1],ry:C.ry+(ry||0),y:(C.o&&C.o.y)||0,r0:C.r0});}
 return R;
}
const RV_KIND_NAME={shieling:'Reivers\' shieling',bastle:'Reivers\' bastle',halfpeel:'Reivers\' half-peel'};
function rvHouseOf(wealth,o){
 const wi=['poor','middle','rich'].indexOf(wealth),v=(o.v==null?0:o.v|0),opt={stage:o.stage,role:o.role,ground:o.ground};
 return RVMOD.house(Object.assign({wealth,seed:o.seed!=null?o.seed>>>0:KMODHOUSE.seedFor(51201,wi,v)},opt));
}
function rvHouse(wealth,G,o){
 o=o||{};const H=rvHouseOf(wealth,o),key=RVMOD.keyOf(H);
 G.userData.xmod=H;G.userData.rvKey=key;G.userData.rvShattered=H.style.stage==='shattered';
 vnReg(RV_KIND_NAME[H.frame.kind]+' ('+H.style.stage+(H.style.role?', '+H.style.role:'')+')',0,0,Math.max(H.lot.w,H.lot.d)*.48,8,
  {culture:'highland-rustic',style:'highlands-reivers',wealth:H.wealth,type:[H.frame.kind==='halfpeel'?'military':'dwelling-single'],note:key});
 rvHouseDraw(key,H,0,0,0);
}
const RV_PIECE_NAME={toll:'Toll gate and steelyard',arrears:'The arrears wall',disc:'The disc post',duel:'The duel ring',yield:'The yield cairn',
 foundry:'Field foundry',gun:'Bronze gun behind its breastwork',bell:'Muster bell',booth:'The fence\'s booth',barmkin:'Barmkin and mule lines',
 tent:'Company tent (brokn dress)',lookout:'Lookout cairn',kitchen:'Field kitchen',picket:'Picket line',store:'The store',vault:'The rock-cut vault'};
const RV_PIECE_TYPE={toll:'military',arrears:'civic',disc:'civic',duel:'military',yield:'civic',foundry:'industry',gun:'military',bell:'military',
 booth:'shop',barmkin:'farm',tent:'dwelling-single',lookout:'military',kitchen:'infrastructure',picket:'farm',store:'storage',vault:'storage'};
/* the sheet's sample of a piece: its own options only (the sheet's placement options are not the piece's), a store with a load */
const RV_PIECE_SAMPLE={store:{goods:[{good:'water',kg:2400},{good:'grain',kg:450},{good:'silk',kg:300},{good:'lodestone',kg:160}],w:10},
 arrears:{tallies:46},disc:{members:60},barmkin:{w:16,d:12,mounts:12},vault:{kg:150}};
function rvPiece(G,o){
 o=o||{};const kind=o.kind||RVCODE.KINDS[(o.v|0)%RVCODE.KINDS.length],seed=o.seed!=null?o.seed:51301+(o.v|0);
 const P0=RVCODE.piece(kind,seed,Object.assign({},RV_PIECE_SAMPLE[kind]||{},o.opt||{}));
 const key='rv_'+kind+'@'+seed;G.userData.rvKey=key;
 vnReg(RV_PIECE_NAME[kind]||kind,0,0,Math.max(P0.lot.w,P0.lot.d)*.48,4,{culture:'highland-rustic',style:'highlands-reivers',wealth:'civic',type:[RV_PIECE_TYPE[kind]||'civic'],note:key});
 rvPrims(key,P0.prims,0,0,0,0);RV_PIECES.push({key,kind,counts:P0.counts,lot:P0.lot});
}
/* a hold's or a lie-up's items, each at its place; the hold's def is centred on the gorge */
function rvItems(rec,cx){
 for(const it of rec.items){const x=it.x-cx,z=it.z,y=it.y||0;
  if(it.type==='house'){const key=RVMOD.keyOf(it.house)+'+'+it.id;
   vnReg(RV_KIND_NAME[it.house.frame.kind]+' ('+it.slot+')',x,z,Math.max(it.lot.w,it.lot.d)*.48,8,
    {culture:'highland-rustic',style:'highlands-reivers',wealth:it.wealth,type:[it.house.frame.kind==='halfpeel'?'military':'dwelling-single'],note:it.id+' '+it.slot});
   rvHouseDraw(key,it.house,x,z,it.ry||0);continue;}
  const P0=RVCODE.piece(it.kind,it.seed,it.o);
  vnReg(RV_PIECE_NAME[it.kind]||it.kind,x,z,Math.max(P0.lot.w,P0.lot.d)*.48,4,{culture:'highland-rustic',style:'highlands-reivers',wealth:'civic',
   type:[RV_PIECE_TYPE[it.kind]||'civic'],note:it.id+' '+it.slot});
  if(y)REG[REG.length-1].y+=y;   /* a lookout on the rim: its volume stands where it is drawn */
  rvPrims(it.id,P0.prims,x,y,z,it.ry||0);RV_PIECES.push({key:it.id,kind:it.kind,counts:P0.counts,lot:P0.lot,hold:rec.id});}
}
const RV_STAGE_SEED={foothold:51401,established:51402,surge:51403,'bought-back':51404,shattered:51405};
function rvHold(G,o){
 o=o||{};const stage=o.stage||'established',rec=RVHOLD.hold({id:'bf04-hq-'+stage,stage,seed:o.seed!=null?o.seed:RV_STAGE_SEED[stage]||51402});
 const cx=rec.gorge.len/2-10;
 G.userData.rvKey=rec.id;G.userData.rvShattered=stage==='shattered';G.userData.rvHold=rec;G.userData.rvCx=cx;
 vnReg('Red-Chalk Reivers\' hold ('+stage+')',0,0,rec.gorge.len*.5,20,{culture:'highland-rustic',style:'highlands-reivers',wealth:'civic',type:['military'],note:rec.id});
 const gs=o.seed!=null?o.seed:7;
 rvPrims(rec.id+'.gorge',RVHOLD.gorge(rec,gs),-cx,0,0,0);
 /* the lookouts on the rims: on the cliff top the gorge draws under each (its stretches vary 0.8-1.2 x the record's cliff) */
 for(const it of rec.items)if(it.kind==='lookout'&&it.y)it.y=Math.round(RVHOLD.rimAt(rec,gs,it.side,it.x,.9)*100)/100;
 rvItems(rec,cx);RV_HOLDS.push({key:rec.id,rec,cx});
}
function rvLieUp(G,o){
 o=o||{};const rec=RVHOLD.lieUp({id:'bf04-sub-'+(o.v|0),seed:51501+(o.v|0),visit:o.visit,stage:o.stage});
 G.userData.rvKey=rec.id;G.userData.rvShattered=rec.stage==='shattered';
 vnReg('Reivers\' lie-up',0,0,26,6,{culture:'highland-rustic',style:'highlands-reivers',wealth:'civic',type:['military'],note:rec.id});
 rvPrims(rec.id+'.road',[NBHULK.P.box('rammed',0,.01,4.5,44,.02,5,0,{c:'#a08a6a'})],0,0,0,0);
 rvItems(rec,0);RV_HOLDS.push({key:rec.id,rec,cx:0});
}
HL.def({key:'rv_house_poor',name:'Reivers\' Shieling',branch:'rustic',family:'Red-Chalk Reivers',w:18,d:12,h:6,nv:6,
 tags:{style:'highlands-reivers',wealth:'poor',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(51201+((o&&o.v)|0));rvHouse('poor',G,o);}});
HL.def({key:'rv_house_middle',name:'Reivers\' Bastle',branch:'rustic',family:'Red-Chalk Reivers',w:18,d:15,h:10,nv:6,
 tags:{style:'highlands-reivers',wealth:'middle',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(51211+((o&&o.v)|0));rvHouse('middle',G,o);}});
HL.def({key:'rv_house_rich',name:'Reivers\' Half-Peel',branch:'rustic',family:'Red-Chalk Reivers',w:22,d:15,h:14,nv:6,
 tags:{style:'highlands-reivers',wealth:'rich',lit:false,type:['military']},build:(G,o)=>{reseed(51221+((o&&o.v)|0));rvHouse('rich',G,o);}});
HL.def({key:'rv_code',name:'Reivers\' Code and Camp Pieces',branch:'rustic',family:'Red-Chalk Reivers',w:24,d:15,h:8,nv:16,
 tags:{style:'highlands-reivers',wealth:'civic',lit:false,type:['landmark']},build:(G,o)=>{reseed(51231+((o&&o.v)|0));rvPiece(G,o);}});
HL.def({key:'rv_lieup',name:'Reivers\' Lie-Up (Sub-Camp)',branch:'rustic',family:'Red-Chalk Reivers',w:46,d:48,h:8,nv:3,
 tags:{style:'highlands-reivers',wealth:'civic',lit:false,type:['military']},build:(G,o)=>{reseed(51241+((o&&o.v)|0));rvLieUp(G,o);}});
HL.def({key:'rv_hold',name:'Red-Chalk Reivers\' Hold',branch:'rustic',family:'Red-Chalk Reivers',w:380,d:80,h:24,nv:5,
 eyes:[['down the gorge from the mouth',-185,0,-60,0,52],['over the hall from the rim',-40,44,10,0,34]],
 tags:{style:'highlands-reivers',wealth:'civic',lit:false,type:['military']},build:(G,o)=>{reseed(51251+((o&&o.v)|0));rvHold(G,o);}});
