/* ================================================================= HIGHLANDS FRONTIER: the houses on the frontier page (88r)
   [draw]: the north-basin highlander homesteads (kits/highlands/PLAN-FRONTIER.md, step HF1). HLFR_MOD (88p) makes the record,
   HLFRPLAN (88q) lays it out as primitives, and this file draws them through the kit's instancing (kdef/kput), one kit item per
   (primitive kind, material), as Dilihan's frontier drawer does (kits/dilihan/extra/88u). The materials are the north-basin
   families (kits/north-basin/materials.json, bound by the frontier page's 88y as the 'northbasin' pack: MAT.hf* keys, each
   aliased to its family) and the Highlands kit's own keys ('hl:logs' is MAT.logs, likewise wood, woodV and shingle).
   HL.def hl_fr_poor / hl_fr_middle / hl_fr_rich: o.v the variant, o.kind a frame to look for (the seeds are searched in
   order until the v-th house of that frame), o.occupant, o.ground, o.wet, o.lean, o.beds and o.failing passed to the record. */
const HLF_FAM={adobe:0xb39270,brick:0x9a4a32,clinker:0x4a3a34,plaster:0xe8e0cc,reed:0xb8a070,poplar:0x8a7254,salvage:0x8a5a40,tarp:0x8c7c5c,
 dung:0x5a4a34,basalt:0x3c3a38,rammed:0xa88a68,turf:0x6a6a3c,wattle:0x8a6e48,felt:0x9a8a74,salt:0xe6e2da,diatomite:0xd8d2c0,turfWall:0x5e5a38};
const HLF_MAT={};
const HLF_PLACED=[];   /* every house drawn on the page: {key, house, plan} (verify.py reads it) */
(function hlfMats(){
 for(const f in HLF_FAM){const k='hf'+f[0].toUpperCase()+f.slice(1);
  MAT[k]=vWorldUV(new THREE.MeshStandardMaterial({color:vC(HLF_FAM[f]),roughness:f==='salvage'?.7:.92,metalness:f==='salvage'?.35:0}),.5);
  HLF_MAT[f]=k;}
 MAT.hfDark=new THREE.MeshStandardMaterial({color:vC(0x241c18),roughness:1,metalness:0});
 MAT.hfGlass=new THREE.MeshStandardMaterial({color:vC(0x3a4a50),roughness:.15,metalness:.4});
 MAT.hfBrass=new THREE.MeshStandardMaterial({color:vC(0xb08a3c),roughness:.35,metalness:.85});
 MAT.hfOrange=new THREE.MeshStandardMaterial({color:vC(0xe07a2a),roughness:.85,metalness:0,side:THREE.DoubleSide});
 Object.assign(HLF_MAT,{dark:'hfDark',glass:'hfGlass',brass:'hfBrass',orange:'hfOrange',timber:'woodV',
  'hl:logs':'logs','hl:wood':'wood','hl:woodV':'woodV','hl:shingle':'shingle'});
})();
/* the geometries, each standing on y = 0 */
const HLF_GEO=(function(){
 const box=new THREE.BoxGeometry(1,1,1).translate(0,.5,0);
 const cyl=new THREE.CylinderGeometry(.5,.5,1,16).translate(0,.5,0);
 const vault=new THREE.CylinderGeometry(1,1,1,16,1,false,0,Math.PI).rotateZ(Math.PI/2);
 const hip=new THREE.ConeGeometry(Math.SQRT1_2,1,4,1).rotateY(Math.PI/4).translate(0,.5,0);
 return{box,cyl,vault,dome:VDOME,hip};
})();
function hlfItem(geo,m){const name='hlf_'+geo+'_'+m;if(!KIT.defs[name])kdef(name,HLF_GEO[geo],MAT[HLF_MAT[m]]||MAT.hfAdobe);return name;}
function hlfQ(ry,rx){return new THREE.Quaternion().setFromEuler(new THREE.Euler(rx||0,ry||0,0,'YXZ'));}
/* one primitive (NBHULK.P) at the builder's origin (the sheet's kit offset places the house) */
function hlfPut(p){const q=hlfQ(p.ry,p.rx),c=p.c?vC(p.c):null;
 if(p.k==='box'||p.k==='cyl'||p.k==='hip')kput(hlfItem(p.k,p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d],c);
 else if(p.k==='vault')kput(hlfItem('vault',p.m),[p.x,p.y,p.z],q,[p.w,p.h,p.d/2],c);
 else if(p.k==='dome')kput(hlfItem('dome',p.m),[p.x,p.y,p.z],q,[p.w/2,p.h,p.d/2],c);
 else throw new Error('hlfPut: the frontier planner draws no '+p.k);
}
/* the v-th house of a frame kind (or any kind) in the seed order */
function hlfHouse(wealth,o){
 const wi=['poor','middle','rich'].indexOf(wealth),v=(o.v==null?0:o.v|0);
 const opt={occupant:o.occupant,ground:o.ground,wet:o.wet,lean:o.lean,beds:o.beds,failing:o.failing};
 if(o.seed!=null)return HLFR_MOD.house(Object.assign({wealth,seed:o.seed>>>0},opt));
 let n=0;
 for(let i=0;i<4000;i++){const H=HLFR_MOD.house(Object.assign({wealth,seed:KMODHOUSE.seedFor(41201,wi,i)},opt));
  if(o.kind&&H.frame.kind!==o.kind)continue;if(n++===v)return H;}
 throw new Error('hlfHouse: no '+wealth+' '+(o.kind||'house')+' #'+v+' in 4000 seeds');
}
function hlFrBuild(wealth,G,o){
 o=o||{};
 const H=o.house||hlfHouse(wealth,o),R=HLFRPLAN.plan(H),key=HLFR_MOD.keyOf(H);
 G.userData.xmod=H;G.userData.hlfKey=key;
 const L=R.lot;
 vnReg('Highlander frontier homestead ('+H.wealth+', '+H.frame.kind+', '+H.style.occupant+')',0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,6,
  {culture:'highland-rustic',style:'highlands-frontier',wealth:H.wealth,
   type:['dwelling-single'],note:key+' '+H.frame.kind+' '+H.style.register});
 /* a door leaf is a real door (core/door through the Vernacular's IZDOOR): shut and locked, the house being solid in HF1 */
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p of R.prims){if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:true,id:key+'.door'+(n++)});continue;}
  hlfPut(p);}
 HLF_PLACED.push({key,house:H,plan:R});
}
HL.def({key:'hl_fr_poor',name:'Highlander Frontier Homestead (Poor)',branch:'rustic',family:'Frontier homesteads',w:20,d:16,h:7,nv:6,
 tags:{style:'highlands-frontier',wealth:'poor',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41201+((o&&o.v)|0));hlFrBuild('poor',G,o);}});
HL.def({key:'hl_fr_middle',name:'Highlander Frontier Homestead (Middle)',branch:'rustic',family:'Frontier homesteads',w:24,d:22,h:9,nv:6,
 tags:{style:'highlands-frontier',wealth:'middle',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41211+((o&&o.v)|0));hlFrBuild('middle',G,o);}});
HL.def({key:'hl_fr_rich',name:'Highlander Frontier Homestead (Rich)',branch:'rustic',family:'Frontier homesteads',w:30,d:28,h:12,nv:6,
 tags:{style:'highlands-frontier',wealth:'rich',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41221+((o&&o.v)|0));hlFrBuild('rich',G,o);}});
