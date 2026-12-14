/* ================================================================= LAKE PIRATES: the drawer on the lake pirates page (88r-lp)
   [draw]: PF-07 the Lake Reavers and PF-08 the Bargewreckers (kits/highlands/PLAN-LAKE-REAVERS.md, PLAN-BARGEWRECKERS.md),
   on dist/highlands-lake-pirates.html (build.py --lake-pirates). The records (LRMOD, BWMOD), their planner (LPPLAN), the
   pieces (LPPIECE) and the coves (LPCOVE) are plain data; this file draws their primitives through the frontier drawer
   (88r-hl-fr-mod-houses.js, read unedited: hlfPut, hlfDraw, whose doors are real IZDOOR leaves and whose planned doors are
   counted in KDOORCUT). Its own materials: bronze, tar, rope, oilskin, soda (the 'lakepirates' pack, targets/lake-pirates/
   88y), net and water (colours).
   Defs: lr_house {frame, v, stage}, lr_piece {key}, lr_cove {stage}; bw_house {wealth, v, masked, stage}, bw_piece {key},
   bw_cove {stage}. LP_PLACED lists every house, piece and cove drawn (verify.py reads it). */
const LP_PLACED=[];
const LP_FAM={bronze:0xb08a4c,tar:0x3a2e26,rope:0xb09a72,oilskin:0x9a947c,soda:0xe8e4d8,net:0xa8a08a,water:0x4f8a86};
(function lpMats(){
 for(const f in LP_FAM){const k='lp'+f[0].toUpperCase()+f.slice(1);
  MAT[k]=vWorldUV(new THREE.MeshStandardMaterial({color:vC(LP_FAM[f]),roughness:f==='bronze'?.45:f==='water'?.12:.9,metalness:f==='bronze'?.75:0}),.5);
  HLF_MAT[f]=k;}
 MAT.lpWater.color=vC(0x4f8a86);
})();
/* the primitives moved by (ox, oz) in the def's frame */
function lpShift(R,ox,oz){const m=p=>Object.assign({},p,{x:p.x+ox,z:p.z+oz});return Object.assign({},R,{prims:R.prims.map(m)});}
/* the water and the lake's own shore under a cove: the lake as a sheet below the pieces' own water, the shore's crust */
function lpLake(L,cz,soda){const w=L.x1-L.x0,cx=(L.x0+L.x1)/2;   /* L the cove's lot in its own frame, cz the shift onto the def */
 hlfPut({k:'box',m:'water',x:cx,y:0,z:cz+L.z1/2,w,h:.048,d:L.z1,ry:0});
 hlfPut({k:'box',m:soda?'soda':'reed',x:cx,y:0,z:cz-3,w,h:.03,d:6,ry:0,c:soda?'#e2ddd0':'#8a8a5a'});}
function lpHouseDraw(kind,X,ox,oz,interiors){
 const R=kind==='lr'?LPPLAN.reaver(X):LPPLAN.wrecker(X);
 hlfDraw(X.key,lpShift(R,ox,oz),interiors?X.base:null,ox,oz);
 LP_PLACED.push({kind:'house',fac:kind,key:X.key,rec:X,plan:R,x:ox,z:oz});
 return R;
}
function lpPieceDraw(key,o,ox,oz){
 const R=LPPIECE.piece(key,o);
 for(const p of R.prims)hlfPut(Object.assign({},p,{x:p.x+ox,z:p.z+oz}));
 LP_PLACED.push({kind:'piece',key,piece:R,x:ox,z:oz});
 return R;
}
const LP_FRAMES=['bothy','sodahouse','stubtower','oarhall'];
const LP_NAME={bothy:'Lake Reaver bothy',sodahouse:'Lake Reaver soda house',stubtower:'Lake Reaver stub tower',oarhall:'The Oar-King\'s hall'};
function lpRegHouse(name,R,tags){const L=R.lot;vnReg(name,0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,7,tags);}
HL.def({key:'lr_house',name:'Lake Reaver House',branch:'rustic',family:'Lake Reavers',w:24,d:22,h:10,nv:4,
 tags:{style:'lake-reavers',wealth:'middle',lit:false,type:['dwelling-single']},
 build:(G,o)=>{o=o||{};reseed(51201+(o.v|0));const frame=o.frame||LP_FRAMES[(o.v|0)%4];
  const X=LRMOD.house({frame,seed:KMODHOUSE.seedFor(51201,LP_FRAMES.indexOf(frame),o.v|0),stage:o.stage});
  G.userData.xmod=X;G.userData.lpKey=X.key;
  const R=lpHouseDraw('lr',X,0,0,true);
  lpRegHouse(LP_NAME[frame],R,{culture:'highland-rustic',style:'lake-reavers',wealth:X.base.wealth,type:['dwelling-single'],note:X.key});}});
HL.def({key:'bw_house',name:'Bargewrecker House',branch:'rustic',family:'Bargewreckers',w:30,d:28,h:10,nv:4,
 tags:{style:'bargewreckers',wealth:'middle',lit:false,type:['dwelling-single']},
 build:(G,o)=>{o=o||{};reseed(52201+(o.v|0));const wealth=o.wealth||'middle';
  const X=BWMOD.house({wealth,seed:KMODHOUSE.seedFor(52201,['poor','middle','rich'].indexOf(wealth),o.v|0),stage:o.stage,masked:o.masked});
  G.userData.xmod=X;G.userData.lpKey=X.key;
  const R=lpHouseDraw('bw',X,0,0,true);
  lpRegHouse('Bargewrecker house ('+wealth+(X.masked?', masked':', unmasked')+')',R,{culture:'highland-rustic',style:'bargewreckers',wealth,type:['dwelling-single'],note:X.key});}});
for(const [key,fam,pre] of[['lr_piece','Lake Reavers','lr_'],['bw_piece','Bargewreckers','bw_']])
 HL.def({key,name:fam+' Piece',branch:'rustic',family:fam,w:24,d:34,h:14,nv:1,
  tags:{style:fam==='Lake Reavers'?'lake-reavers':'bargewreckers',wealth:'civic',lit:false,type:['infrastructure']},
  build:(G,o)=>{o=o||{};reseed(53201+(o.v|0));const k=o.key&&o.key.indexOf(pre)===0?o.key:LPPIECE.KEYS.filter(q=>q.indexOf(pre)===0)[o.v|0];
   const hullOf=k==='lr_mooring'?[{id:'x.0',kind:'lr_lighter',len:24,beam:6.5}]:k==='lr_naust'?[{id:'x.0',kind:'lr_lyeboat',len:16,beam:3.4}]:k==='bw_reedberth'?[{id:'x.0',kind:'bw_uska',len:11,beam:2.4},{id:'x.1',kind:'bw_uska',len:11,beam:2.4},{id:'x.2',kind:'bw_breakraft',len:9,beam:4}]:[];
   const goods=[{good:'water',kg:2000,density:1000},{good:'grain',kg:300,density:750},{good:pre==='lr_'?'bronze':'fish',kg:pre==='lr_'?400:600,density:pre==='lr_'?8800:600}];
   const R=lpPieceDraw(k,{hulls:hullOf,captives:6,goods,seed:7},0,0);
   if(R.afloat||k==='lr_landing'||k==='bw_jetty'||k==='bw_reedberth'){/* the piece's water is its own (88s); a strip of shore behind it */}
   vnReg(R.name.split(':')[0],0,0,Math.max(R.w,R.d)*.5,6,{culture:'highland-rustic',style:fam==='Lake Reavers'?'lake-reavers':'bargewreckers',wealth:'civic',type:['infrastructure'],note:k});}});
/* the coves: every slot drawn at its place; the row houses and the established coves' houses are furnished (HLF_JOBS),
   the other stages' houses drawn without their rooms queued (their doors are real leaves all the same) */
const LP_COVES=[];
for(const [key,fac,name] of[['lr_cove','PF-07','The Lake Reavers\' cove'],['bw_cove','PF-08','The Bargewreckers\' hamlet']])
 HL.def({key,name,branch:'rustic',family:fac==='PF-07'?'Lake Reavers':'Bargewreckers',w:140,d:290,h:20,nv:4,
  tags:{style:fac==='PF-07'?'lake-reavers':'bargewreckers',wealth:'civic',lit:false,type:['military']},
  build:(G,o)=>{o=o||{};reseed(54201+(o.v|0));const stage=o.stage||'established';
   const C=LPCOVE.cove(fac,{stage,world:o.world==null?0:o.world,id:key+'-'+stage});
   const cz=-(C.lot.z0+C.lot.z1)/2;   /* the cove's lot centred on the def */
   lpLake(C.lot,cz,fac==='PF-07');
   const furnish=o.furnish!=null?!!o.furnish:stage==='established';
   for(const it of C.items){const x=it.x,z=it.z+cz;
    if(it.kind==='house'){lpHouseDraw(it.key.indexOf('lr_')===0?'lr':'bw',it.house,x,z,furnish);LP_PLACED[LP_PLACED.length-1].cove=key;}
    else{for(const p of it.piece.prims)hlfPut(Object.assign({},p,{x:p.x+x,z:p.z+z}));LP_PLACED.push({kind:'piece',key:it.key,piece:it.piece,x,z,cove:key});}}
   vnReg(name+' ('+stage+')',0,0,60,12,{culture:'highland-rustic',style:fac==='PF-07'?'lake-reavers':'bargewreckers',wealth:'civic',type:['military'],note:C.rec.id+' '+stage});
   const faults=LPCOVE.audit(C);
   LP_COVES.push({key,fac,stage,cove:C,faults,shift:cz});
   /* the shattered cove is a ruin: core/ruins watches what stands on its land (the lake's pieces float by design) */
   if(stage==='shattered'&&typeof KRUINS!=='undefined'&&VERN.cur){const V=VERN.cur,L=C.lot,ry=V.ry||0,cs=Math.cos(ry),sn=Math.sin(ry);
    KRUINS.watch(scene,{name:name+', shattered',inside:(wx,wz)=>{const dx=wx-V.x,dz=wz-V.z,lx=dx*cs-dz*sn,lz=dx*sn+dz*cs;
     return lx>L.x0&&lx<L.x1&&lz>L.z0+cz&&lz<cz-6;}});}
  }});
/* the skiff posts (LPCOVE.post on KCAMP.outlawCamp): the band's camp behind its shingle spit, the bluff behind it, the
   lookouts on the ground they were sited on, the skiff at the water; each piece turned as the ring pitched it */
const LP_POSTS=[];
function lpPutTurned(p,it,cz){const [x,z]=NBHULK.P.at(it.x,it.z+cz,p.x,p.z,it.ry||0);
 hlfPut(Object.assign({},p,{x,z,y:p.y+(it.y||0),ry:(p.ry||0)+(it.ry||0)}));}
for(const [key,fac,name] of[['lr_post','PF-07','A Lake Reaver skiff post'],['bw_post','PF-08','A Bargewrecker reed post']])
 HL.def({key,name,branch:'rustic',family:fac==='PF-07'?'Lake Reavers':'Bargewreckers',w:380,d:190,h:12,nv:2,
  tags:{style:fac==='PF-07'?'lake-reavers':'bargewreckers',wealth:'civic',lit:false,type:['military']},
  build:(G,o)=>{o=o||{};const i=(o.v|0)%2;reseed(55201+i);
   const Q=LPCOVE.post(fac,i,{world:o.world==null?0:o.world});
   const L=Q.lot||{x0:-180,x1:180,z0:-90,z1:20},cz=-(L.z0+L.z1)/2;
   lpLake(L,cz,fac==='PF-07');
   if(!Q.error){const S=Q.spit,B=Q.bluff,n=Math.ceil((B.z-L.z0)/B.step),dh=B.step*B.slope;
    hlfPut({k:'vault',m:'basalt',x:0,y:0,z:S.z+cz,w:S.len,h:S.h,d:S.d,ry:0,c:'#a49e92'});   /* the shingle spit */
    for(let k=0;k<n;k++){const za=B.z-k*B.step,zb=Math.max(L.z0,za-B.step);   /* the terraces behind: the ground Q.ground gave the camp */
     hlfPut({k:'box',m:'basalt',x:0,y:0,z:(za+zb)/2+cz,w:L.x1-L.x0-k*.02,h:(k+1)*dh,d:za-zb,ry:0,c:'#a49e92'});}
    for(const it of Q.items){for(const p of it.piece.prims)lpPutTurned(p,it,cz);LP_PLACED.push({kind:'piece',key:it.key,piece:it.piece,x:it.x,z:it.z+cz,post:key});}}
   vnReg(name+' ('+Q.where+')',0,0,60,8,{culture:'highland-rustic',style:fac==='PF-07'?'lake-reavers':'bargewreckers',wealth:'civic',type:['military'],note:Q.id});
   LP_POSTS.push({key,fac,post:Q,faults:LPCOVE.auditPost(Q),shift:cz});
  }});
