/* ================================================================= HIGHLANDS FRONTIER: the houses on the frontier page (88r)
   [draw]: the north-basin highlander homesteads (kits/highlands/PLAN-FRONTIER.md, step HF1). HLFR_MOD (88p) makes the record,
   HLFRPLAN (88q) lays it out as primitives, and this file draws them through the kit's instancing (kdef/kput), one kit item per
   (primitive kind, material), as Dilihan's frontier drawer does (kits/dilihan/extra/88u). The materials are the north-basin
   families (kits/north-basin/materials.json, bound by the frontier page's 88y as the 'northbasin' pack: MAT.hf* keys, each
   aliased to its family) and the Highlands kit's own keys ('hl:logs' is MAT.logs, likewise wood, woodV and shingle).
   HL.def hl_fr_poor / hl_fr_middle / hl_fr_rich: o.v the variant, o.kind a frame to look for (the seeds are searched in
   order until the v-th house of that frame), o.occupant, o.ground, o.wet, o.lean, o.beds and o.failing passed to the record.
   HF2: the walls are hollow and the rooms are furnished (HLF_JOBS, targets/frontier/94f-hlfr-furnish.js). */
const HLF_FAM={adobe:0xb39270,brick:0x9a4a32,clinker:0x4a3a34,plaster:0xe8e0cc,reed:0xb8a070,poplar:0x8a7254,salvage:0x8a5a40,tarp:0x8c7c5c,
 dung:0x5a4a34,basalt:0x3c3a38,rammed:0xa88a68,turf:0x6a6a3c,wattle:0x8a6e48,felt:0x9a8a74,salt:0xe6e2da,diatomite:0xd8d2c0,turfWall:0x5e5a38};
const HLF_MAT={};
const HLF_PLACED=[];   /* every house drawn on the page: {key, house, plan} (verify.py reads it) */
const HLF_JOBS=[];     /* every house's rooms to furnish: {key, item, x, z, ry, y, r0} (targets/frontier/94f furnishes them) */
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
 /* a tower's ladder is poplar drawn as its own kit item (hlf_box_ladder): a fixture, which 94f marks probeSkip */
 HLF_MAT.ladder=HLF_MAT.poplar;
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
/* draw a plan (HLFRPLAN or HLFRCIVIC): the leaves as real doors, the rest through the kit's instancing; the house's planned doors
   counted (KDOORCUT) and its rooms queued for furnishing, the house standing at (sx, sz) in the placement's frame */
function hlfDraw(key,R,H,sx,sz){
 /* a door leaf is a real door (core/door through the Vernacular's IZDOOR), shut but not locked: the rooms behind it are
    planned (HF2). Every door the interior plans is cut by the planner (R.cuts) and counted for the verify harness's doors-cut
    assert (kits/interiors/API.md section 7: globalThis.KDOORCUT) */
 const real=typeof IZDOOR!=='undefined';let n=0;
 for(const p of R.prims){if(p.leaf&&real){IZDOOR.leaf(p.x,p.y,p.z,p.ry,p.w,p.h,Math.max(p.d,.05),p.c?vC(p.c):null,{locked:false,id:key+'.door'+(n++)});continue;}
  hlfPut(p);}
 if(!H||!H.interior)return;
 const KC=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),cnt=KC['highlands-frontier']||(KC['highlands-frontier']={planned:0,cut:0,uncut:0,first:[]});
 const cut=new Set(R.cuts),seen=new Set();
 for(const Rm of H.interior.rooms)for(const d of Rm.doors){if(seen.has(d.id))continue;seen.add(d.id);cnt.planned++;
  if(cut.has(d.id))cnt.cut++;else{cnt.uncut++;if(cnt.first.length<12)cnt.first.push({key,room:Rm.id,door:d.id,at:d.at,why:'no wall opening'});}}
 const C=VERN.cur;
 if(C){const w=loc(C.x,C.z,sx||0,sz||0,C.ry);HLF_JOBS.push({key,item:H.interior,x:w[0],z:w[1],ry:C.ry,y:(C.o&&C.o.y)||0,r0:C.r0});}
}
function hlFrBuild(wealth,G,o){
 o=o||{};
 const H=o.house||hlfHouse(wealth,o),R=HLFRPLAN.plan(H),key=HLFR_MOD.keyOf(H);
 G.userData.xmod=H;G.userData.hlfKey=key;
 const L=R.lot;
 vnReg('Highlander frontier homestead ('+H.wealth+', '+H.frame.kind+', '+H.style.occupant+')',0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,6,
  {culture:'highland-rustic',style:'highlands-frontier',wealth:H.wealth,
   type:['dwelling-single'],note:key+' '+H.frame.kind+' '+H.style.register});
 hlfDraw(key,R,H,0,0);
 HLF_PLACED.push({key,house:H,plan:R});
}
/* HF3: the civic buildings (88s HLFRCIVIC): o.kind one of HLFRCIVIC.KINDS (else the v-th in turn), o.seed */
const HLF_CIVIC=[];
const HLF_CIVIC_NAME={waystation:'Frontier waystation',muster:'Free Clan muster house',shrine:'Shrine grove',mill:'Post mill'};
const HLF_CIVIC_TYPE={waystation:['inn'],muster:['military'],shrine:['religious'],mill:['industry']};
function hlFrCivic(G,o){
 o=o||{};
 const K=HLFRCIVIC.KINDS,kind=o.kind||K[(o.v|0)%K.length],C=HLFRCIVIC.civic(kind,o.seed!=null?o.seed:41301+(o.v|0)),R=HLFRCIVIC.plan(C);
 G.userData.hlfKey=C.key;
 const L=R.lot;
 vnReg(HLF_CIVIC_NAME[kind],0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,8,
  {culture:'highland-rustic',style:'highlands-frontier',wealth:'civic',type:HLF_CIVIC_TYPE[kind],note:C.key});
 hlfDraw(C.key,R,C.house,C.shift.x,C.shift.z);
 HLF_CIVIC.push({key:C.key,civic:C,plan:R});
}
HL.def({key:'hl_fr_poor',name:'Highlander Frontier Homestead (Poor)',branch:'rustic',family:'Frontier homesteads',w:20,d:16,h:7,nv:6,
 tags:{style:'highlands-frontier',wealth:'poor',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41201+((o&&o.v)|0));hlFrBuild('poor',G,o);}});
HL.def({key:'hl_fr_middle',name:'Highlander Frontier Homestead (Middle)',branch:'rustic',family:'Frontier homesteads',w:24,d:22,h:9,nv:6,
 tags:{style:'highlands-frontier',wealth:'middle',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41211+((o&&o.v)|0));hlFrBuild('middle',G,o);}});
HL.def({key:'hl_fr_rich',name:'Highlander Frontier Homestead (Rich)',branch:'rustic',family:'Frontier homesteads',w:30,d:28,h:12,nv:6,
 tags:{style:'highlands-frontier',wealth:'rich',lit:false,type:['dwelling-single']},build:(G,o)=>{reseed(41221+((o&&o.v)|0));hlFrBuild('rich',G,o);}});
HL.def({key:'hl_fr_civic',name:'Highlander Frontier Civic Building',branch:'rustic',family:'Frontier homesteads',w:40,d:34,h:14,nv:4,
 tags:{style:'highlands-frontier',wealth:'civic',lit:false,type:['civic']},build:(G,o)=>{reseed(41231+((o&&o.v)|0));hlFrCivic(G,o);}});
