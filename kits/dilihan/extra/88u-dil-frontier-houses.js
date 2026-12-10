/* ================================================================= DILIHAN FRONTIER: the houses on the sheet (88u)
   [draw]: the north-basin frontier homesteads (kits/dilihan/PLAN-FRONTIER.md, step D1). DLFMOD (88s) makes the record, DLFPLAN
   (88t) lays it out as primitives, and this file draws them through the kit's instancing (kdef/kput), one kit item per
   (primitive kind, material). The materials are the north-basin families (kits/north-basin/materials.json, bound by the
   frontier page's 88y as the 'northbasin' pack); fired brick is Dilihan's own (dlBrick, dlBrickOchre).
   VERN.def dil_fr_poor / dil_fr_middle / dil_fr_rich: o.v the variant, o.kind a frame to look for (the seeds are searched in
   order until the v-th house of that frame), o.site and o.occupant passed to the record. */
const DLF_FAM={adobe:0xb39270,clinker:0x4a3a34,plaster:0xe8e0cc,reed:0xb8a070,poplar:0x8a7254,salvage:0x8a5a40,tarp:0x8c7c5c,
 dung:0x5a4a34,basalt:0x3c3a38,rammed:0xa88a68,turf:0x6a6a3c,wattle:0x8a6e48,felt:0x9a8a74,salt:0xe6e2da};
const DLF_MAT={};
const DLF_PLACED=[];   /* every house drawn on the page: {key, house, plan} (verify.py reads it) */
(function dlfMats(){
 for(const f in DLF_FAM){const k='nb'+f[0].toUpperCase()+f.slice(1);
  MAT[k]=vWorldUV(new THREE.MeshStandardMaterial({color:vC(DLF_FAM[f]),roughness:f==='salvage'?.7:.92,metalness:f==='salvage'?.35:0}),.5);
  DLF_MAT[f]=k;}
 MAT.nbDark=new THREE.MeshStandardMaterial({color:vC(0x241c18),roughness:1,metalness:0});
 MAT.nbGlass=new THREE.MeshStandardMaterial({color:vC(0x3a4a50),roughness:.15,metalness:.4});
 MAT.nbBrass=new THREE.MeshStandardMaterial({color:vC(0xb08a3c),roughness:.35,metalness:.85});
 MAT.nbOrange=new THREE.MeshStandardMaterial({color:vC(0xe07a2a),roughness:.85,metalness:0,side:THREE.DoubleSide});
 MAT.nbTerracotta=new THREE.MeshStandardMaterial({color:vC(0xc45e36),roughness:.85,metalness:0});
 MAT.nbTimber=vWorldUV(new THREE.MeshStandardMaterial({color:vC(0x6a4a30),roughness:.85,metalness:0}),.5);
 MAT.nbVine=new THREE.MeshStandardMaterial({color:vC(0x5a6a2c),roughness:.95,metalness:0});
 Object.assign(DLF_MAT,{dark:'nbDark',glass:'nbGlass',brass:'nbBrass',orange:'nbOrange',terracotta:'nbTerracotta',timber:'nbTimber',vine:'nbVine',
  brick:'dlBrick',ochre:'dlBrickOchre'});
})();
/* the geometries, each standing on y = 0 */
const DLF_GEO=(function(){
 const box=new THREE.BoxGeometry(1,1,1).translate(0,.5,0);
 const cyl=new THREE.CylinderGeometry(.5,.5,1,16).translate(0,.5,0);
 const vault=new THREE.CylinderGeometry(1,1,1,16,1,false,0,Math.PI).rotateZ(Math.PI/2);   /* axis x, rise y 0..1, span z -1..1 */
 const hip=new THREE.ConeGeometry(Math.SQRT1_2,1,4,1).rotateY(Math.PI/4).translate(0,.5,0);
 return{box,cyl,vault,dome:VDOME,hip};
})();
function dlfItem(geo,m){const name='dlf_'+geo+'_'+m;if(!KIT.defs[name])kdef(name,DLF_GEO[geo],MAT[DLF_MAT[m]]||MAT.nbAdobe);return name;}
function dlfQ(ry,rx){return new THREE.Quaternion().setFromEuler(new THREE.Euler(rx||0,ry||0,0,'YXZ'));}
/* a hull cut (NBHULK.P.hullCut) as one geometry: stations t0..t1 of DBW.hullOf over x -0.5..0.5 (the instance scales it to
   the cut's length), y up from the keel, z across; the plating both sides and the deck. A cap is the section at one station. */
const DLF_HULLS={};
function dlfHullShape(h){const K=DBW.KINDS[h.kind];return DBW.hullOf(K,h.srcL,h.beam,h.depth);}
function dlfHullGeo(h,cap){const key=(cap?'cap|'+h.t+'|':'cut|')+[h.kind,h.srcL,h.beam,h.depth,h.cut[0],h.cut[1]].join('|');
 if(DLF_HULLS[key])return DLF_HULLS[key];
 const HB=dlfHullShape(h),P=[],UV=[],tri=(a,b,c)=>{for(const v of[a,b,c]){P.push(v[0],v[1],v[2]);UV.push(v[0]*4,v[1]/4);}};
 if(cap){const sec=HB.sec(h.t),M=sec.length,cy=sec[M-1][1]*.5;
  const ring=sec.map(p=>[0,p[1],p[0]]).concat(sec.slice().reverse().map(p=>[0,p[1],-p[0]]));
  for(let k=0;k<ring.length-1;k++){const a=ring[k],b=ring[k+1],c=[0,cy,0];tri(a,b,c);tri(b,a,c);}}
 else{const t0=h.cut[0],t1=h.cut[1],N=Math.max(6,Math.round((t1-t0)*h.srcL/1.4)),S=[];
  for(let i=0;i<=N;i++){const t=t0+(t1-t0)*i/N;S.push({x:i/N-.5,p:HB.sec(t)});}
  for(let i=0;i<N;i++){const A=S[i],B=S[i+1],M=A.p.length;
   for(const sd of[1,-1])for(let k=0;k<M-1;k++){const a=[A.x,A.p[k][1],A.p[k][0]*sd],b=[B.x,B.p[k][1],B.p[k][0]*sd],c=[B.x,B.p[k+1][1],B.p[k+1][0]*sd],d=[A.x,A.p[k+1][1],A.p[k+1][0]*sd];
    if(sd>0){tri(a,c,b);tri(a,d,c);}else{tri(a,b,c);tri(a,c,d);}}
   const ea=A.p[M-1],eb=B.p[M-1];tri([A.x,ea[1],-ea[0]],[A.x,ea[1],ea[0]],[B.x,eb[1],eb[0]]);tri([A.x,ea[1],-ea[0]],[B.x,eb[1],eb[0]],[B.x,eb[1],-eb[0]]);}}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(UV,2));
 g.computeVertexNormals();return DLF_HULLS[key]=g;}
function dlfHullItem(p,cap){const g=dlfHullGeo(p.hull,cap),name='dlf_'+(cap?'cap':'hull')+'_'+p.m+'_'+g.uuid.slice(0,8);
 if(!KIT.defs[name])kdef(name,g,MAT[DLF_MAT[p.m]]||MAT.nbSalvage);return name;}
/* one primitive (NBHULK.P) at the builder's origin (the sheet's kit offset places the house) */
function dlfPut(p){const q=dlfQ(p.ry,p.rx),c=p.c?vC(p.c):null;
 if(p.k==='box')kput(dlfItem('box',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='cyl')kput(dlfItem('cyl',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='vault')kput(dlfItem('vault',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d/2],c);
 else if(p.k==='dome')kput(dlfItem('dome',p.m),[p.x,p.y,p.z],q,[p.w/2,p.h,p.d/2],c);
 else if(p.k==='hip')kput(dlfItem('hip',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='hullCut')kput(dlfHullItem(p,false),[p.x,p.y,p.z],q,[p.w,1,1],c);
 else if(p.k==='hullCap')kput(dlfHullItem(p,true),[p.x,p.y,p.z],q,[1,1,1],c);
 else if(p.k==='jali'){/* a dark backing and a lattice of bars in the part's material */
  const P=NBHULK.P,o=[P.box('dark',p.x,p.y,p.z,p.w,p.h,.04,p.ry)];
  for(let i=0;i<=3;i++){const [x,z]=P.at(p.x,p.z,-p.w/2+i*p.w/3,.04,p.ry);o.push(P.box(p.m,x,p.y,z,.06,p.h,.06,p.ry));}
  for(let j=0;j<=3;j++){const [x,z]=P.at(p.x,p.z,0,.04,p.ry);o.push(P.box(p.m,x,p.y+j*(p.h-.06)/3,z,p.w,.06,.06,p.ry));}
  o.forEach(dlfPut);}
 else if(p.k==='windCatcher'){/* the shaft, its four vents and the cap */
  const P=NBHULK.P,o=[P.box(p.m,p.x,p.y,p.z,p.w,p.h,p.d,p.ry),P.box(p.m,p.x,p.y+p.h,p.z,p.w+.2,.12,p.d+.2,p.ry)];
  for(let s=0;s<4;s++){const a=p.ry+s*Math.PI/2,[x,z]=P.at(p.x,p.z,0,p.d/2+.01,a);o.push(P.box('dark',x,p.y+p.h-.9,z,p.w*.6,.7,.04,a));}
  o.forEach(dlfPut);}
}
/* the v-th house of a frame kind (or any kind) in the seed order */
function dlfHouse(wealth,o){
 const wi=['poor','middle','rich'].indexOf(wealth),v=(o.v==null?0:o.v|0),opt={site:o.site,occupant:o.occupant,nearBed:o.nearBed,faction:o.faction};
 if(o.seed!=null)return DLFMOD.house(Object.assign({wealth,seed:o.seed>>>0},opt));
 let n=0;
 for(let i=0;i<4000;i++){const H=DLFMOD.house(Object.assign({wealth,seed:KMODHOUSE.seedFor(39901,wi,i)},opt));
  if(o.kind&&H.frame.kind!==o.kind)continue;if(n++===v)return H;}
 throw new Error('dlfHouse: no '+wealth+' '+(o.kind||'house')+' #'+v+' in 4000 seeds');
}
function dilFrBuild(wealth,G,o){
 o=o||{};
 const H=o.house||(wealth==='civic'?DLFMOD.civic(o.kind||'fireHouse',o.seed==null?1:o.seed):dlfHouse(wealth,o)),R=DLFPLAN.plan(H);
 G.userData.xmod=H;G.userData.dlfKey=DLFMOD.keyOf(H);
 const L=R.lot;
 vnReg((H.civic?'Dilihan frontier '+H.civic:'Dilihan frontier homestead ('+H.wealth+', '+H.frame.kind+', '+H.style.occupant+')'),0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,6,
  {culture:'iziz',style:'dilihan-frontier',wealth:H.civic?'civic':H.wealth,type:[H.civic?'civic':'dwelling-single'],note:(H.civic||DLFMOD.keyOf(H))+' '+H.frame.kind});
 /* a door leaf is a real door (core/door through the Vernacular's IZDOOR): shut and locked, the house being solid in D1 */
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p of R.prims){if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:true,id:(H.civic?'dil_fr_civic:'+H.civic:DLFMOD.keyOf(H))+'.door'+(n++)});continue;}
  dlfPut(p);}
 DLF_PLACED.push({key:H.civic?'dil_fr_civic:'+H.civic:DLFMOD.keyOf(H),house:H,plan:R});
}
VERN.def({key:'dil_fr_poor',name:'Dilihan Frontier Homestead (Poor)',family:'dwellings-frontier',w:27,d:12,h:6,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'poor',type:['dwelling-single']},build:(G,o)=>dilFrBuild('poor',G,o)});
VERN.def({key:'dil_fr_middle',name:'Dilihan Frontier Homestead (Middle)',family:'dwellings-frontier',w:32,d:14,h:9,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'middle',type:['dwelling-single']},build:(G,o)=>dilFrBuild('middle',G,o)});
VERN.def({key:'dil_fr_rich',name:'Dilihan Frontier Homestead (Rich)',family:'dwellings-frontier',w:32,d:16,h:11,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'rich',type:['dwelling-single']},build:(G,o)=>dilFrBuild('rich',G,o)});
VERN.def({key:'dil_fr_civic',name:'Dilihan Frontier Civic Building',family:'civic-frontier',w:24,d:13,h:11,nv:4,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'civic',type:['civic']},build:(G,o)=>dilFrBuild('civic',G,o)});

/* ---- Boatmurder and the wreck camps (D5): DLFBM (88v) plans the town in a pile of hulks, or a Hull-Breaker camp by a wreck, as
   primitives; drawn here as the houses are. The pile is DLFBM's stand-in of lake boats until the graveyard station's own pile
   is handed over (88v, its header). */
const DLF_TOWNS=[];   /* {key, town|camp, plan, check} (verify.py reads it) */
function dilFrSettle(kind,G,o){
 o=o||{};const seed=o.seed==null?1:o.seed>>>0,key=kind+'@'+seed;
 const T=kind==='boatmurder'?DLFBM.town({seed}):DLFBM.wreckCamp(seed),R=kind==='boatmurder'?DLFBM.planTown(T):DLFBM.planCamp(T);
 const b=NBHULK.bounds(R.prims);
 vnReg(kind==='boatmurder'?'Boatmurder, the free town in the pile (the Admiral, the Hull-Breakers)':'A Hull-Breaker wreck camp',(b.x0+b.x1)/2,(b.z0+b.z1)/2,
  Math.max(b.x1-b.x0,b.z1-b.z0)*.5,8,{culture:'iziz',style:'dilihan-frontier',wealth:'civic',type:kind==='boatmurder'?['dwelling-multi','civic']:['dwelling-multi','military'],note:key});
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p of R.prims){if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:true,id:'dil_fr_'+key+'.door'+(n++)});continue;}
  dlfPut(p);}
 DLF_TOWNS.push({key,kind,rec:T,plan:R,check:kind==='boatmurder'?DLFBM.check(T):[]});
}
VERN.def({key:'dil_fr_boatmurder',name:'Boatmurder (the free town in the pile)',family:'settlement-frontier',w:204,d:204,h:20,nv:1,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'civic',type:['dwelling-multi','civic']},build:(G,o)=>dilFrSettle('boatmurder',G,o)});
VERN.def({key:'dil_fr_wreckcamp',name:'Hull-Breaker Wreck Camp',family:'settlement-frontier',w:100,d:20,h:8,nv:3,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'civic',type:['dwelling-multi','military']},build:(G,o)=>dilFrSettle('wreckcamp',G,o)});
