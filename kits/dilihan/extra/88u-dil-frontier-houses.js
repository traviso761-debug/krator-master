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
/* one primitive (NBHULK.P) at the builder's origin (the sheet's kit offset places the house) */
function dlfPut(p){const q=dlfQ(p.ry,p.rx),c=p.c?vC(p.c):null;
 if(p.k==='box')kput(dlfItem('box',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='cyl')kput(dlfItem('cyl',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='vault')kput(dlfItem('vault',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d/2],c);
 else if(p.k==='dome')kput(dlfItem('dome',p.m),[p.x,p.y,p.z],q,[p.w/2,p.h,p.d/2],c);
 else if(p.k==='hip')kput(dlfItem('hip',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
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
 const H=o.house||dlfHouse(wealth,o),R=DLFPLAN.plan(H);
 G.userData.xmod=H;G.userData.dlfKey=DLFMOD.keyOf(H);
 const L=R.lot;
 vnReg('Dilihan frontier homestead ('+H.wealth+', '+H.frame.kind+', '+H.style.occupant+')',0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,6,
  {culture:'iziz',style:'dilihan-frontier',wealth:H.wealth,type:['dwelling-single'],note:DLFMOD.keyOf(H)+' '+H.frame.kind});
 /* a door leaf is a real door (core/door through the Vernacular's IZDOOR): shut and locked, the house being solid in D1 */
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p of R.prims){if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:true,id:DLFMOD.keyOf(H)+'.door'+(n++)});continue;}
  dlfPut(p);}
 DLF_PLACED.push({key:DLFMOD.keyOf(H),house:H,plan:R});
}
VERN.def({key:'dil_fr_poor',name:'Dilihan Frontier Homestead (Poor)',family:'dwellings-frontier',w:21,d:8,h:6,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'poor',type:['dwelling-single']},build:(G,o)=>dilFrBuild('poor',G,o)});
VERN.def({key:'dil_fr_middle',name:'Dilihan Frontier Homestead (Middle)',family:'dwellings-frontier',w:26,d:14,h:9,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'middle',type:['dwelling-single']},build:(G,o)=>dilFrBuild('middle',G,o)});
VERN.def({key:'dil_fr_rich',name:'Dilihan Frontier Homestead (Rich)',family:'dwellings-frontier',w:24,d:16,h:11,nv:6,
 tags:{culture:'iziz',style:'dilihan-frontier',wealth:'rich',type:['dwelling-single']},build:(G,o)=>dilFrBuild('rich',G,o)});
