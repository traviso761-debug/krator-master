// node biomes/outlands/tests/test-colony.js : the colony pass (src/48-outl-colony.js) and all 9 Outlands colony types +
// 35 native xeno species (32 colonial forms + 3 solitary decomposers), PLAN.md section 4.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..','..');
const read=f=>fs.readFileSync(path.join(ROOT,f),'utf8');
let fails=0;
const ok=(c,m)=>{if(!c){fails++;console.log('FAIL',m);}else console.log('ok  ',m);};
const neg=(r,m)=>ok(!r.ok,'negative: '+m+' ('+r.detail+')');

// ================================================================ 1. OUTLCOL unit invariants (48-outl-colony.js)
{
 const ctx={console,Math};ctx.globalThis=ctx;vm.createContext(ctx);
 for(const f of ['core/rand/08-core-rand.js','core/space/20-core-space.js','biomes/outlands/src/48-outl-colony.js'])
  vm.runInContext(read(f),ctx,{filename:f});
 const {OUTLCOL,KRAND}=ctx;
 const allow=(t,x,z)=>{const wadi=Math.abs(x-300+40*Math.sin(z/300))<20;
  if(t==='wadi')return wadi?2:Math.abs(x-300)<45?1:0;
  if(wadi)return 0;
  if(t==='veil')return z<-800?2:z<400?1:0;
  if(t==='mast')return z>-1100&&z<900?2:0;
  if(t==='copper')return z>600?2:0;return 0;};
 const types=[{key:'veil',reach:[60,560]},{key:'mast',reach:[50,420]},{key:'copper',reach:[40,380]},{key:'wadi',reach:[40,260],share:3}];
 const box=[-2500,-2500,2500,2500],O={seed:4711,box,types,allow};
 const A=OUTLCOL.create(O),B=OUTLCOL.create(O);
 ok(A.colonies.length>20,'colonies drawn: '+A.colonies.length);
 ok(JSON.stringify(A.records())===JSON.stringify(B.records()),'the same seed gives the same colonies');
 ok(A.colonies.every(C=>allow(C.type,C.x,C.z)===2),'every colony is seeded on its type\'s core');
 ok(['veil','mast','copper','wadi'].every(t=>A.colonies.some(C=>C.type===t)),'all four types drawn');
 {const W=OUTLCOL.create(Object.assign({},O,{box:[-500,-500,500,500]})),key=C=>C.id+':'+C.type+':'+C.x.toFixed(3)+':'+C.R.toFixed(3);
  const inA=new Set(A.colonies.filter(C=>Math.abs(C.x)<1200&&Math.abs(C.z)<1200).map(key));
  const inW=W.colonies.filter(C=>Math.abs(C.x)<1200&&Math.abs(C.z)<1200).map(key);
  ok(inW.length>0&&inW.every(k=>inA.has(k)),'a window finds the same colonies ('+inW.length+')');
  let same=true;const a={},w={};for(let k=0;k<400;k++){const x=(KRAND.unit(KRAND.hash(9,k,1))-.5)*900,z=(KRAND.unit(KRAND.hash(9,k,2))-.5)*900;
   A.at(x,z,a);W.at(x,z,w);if((a.c&&a.c.id)!==(w.c&&w.c.id))same=false;}
  ok(same,'a window gives the same owner at 400 points');}
 {let bad=0,seams=0,seamBad=0,unclaimed=0,dets=0;const r={},r2={};
  for(let k=0;k<6000;k++){const x=(KRAND.unit(KRAND.hash(17,k,1))-.5)*4800,z=(KRAND.unit(KRAND.hash(17,k,2))-.5)*4800;
   A.at(x,z,r);B.at(x,z,r2);if((r.c&&r.c.id)!==(r2.c&&r2.c.id)||r.seam!==r2.seam)dets++;
   if(!r.c){unclaimed++;continue;}
   if(!allow(r.c.type,x,z)||!(r.d<r.c.R))bad++;
   if(r.seam){seams++;if(!r.c2||!(r.gap<A.seamWidth(r.c,r.c2)/2))seamBad++;}}
  ok(!dets,'the same point gives the same owner and seam on two builds');
  ok(!bad,'every owner reaches its point and is allowed there ('+(6000-unclaimed)+' claimed, '+unclaimed+' unclaimed)');
  ok(seams>0&&!seamBad,'seams lie between two colonies, inside half the pair\'s width ('+seams+' seam points)');}
 {const N=OUTLCOL.create(Object.assign({},O,{warp:0})),r={};let bad=0;
  for(let k=0;k<3000;k++){const x=(KRAND.unit(KRAND.hash(23,k,1))-.5)*4800,z=(KRAND.unit(KRAND.hash(23,k,2))-.5)*4800;N.at(x,z,r);
   let best=null,bp=Infinity;for(const C of N.colonies){const dd=(x-C.x)**2+(z-C.z)**2;if(dd>=C.R*C.R||!allow(C.type,x,z))continue;const p=dd-C.R*C.R;if(p<bp){bp=p;best=C;}}
   if((best&&best.id)!==(r.c&&r.c.id))bad++;}
  ok(!bad,'the owner is the least power distance (a scan of every colony agrees at 3000 points)');}
 {let bad=0;for(let k=0;k+1<A.colonies.length;k++){const a=A.colonies[k],b=A.colonies[k+1],w1=A.seamWidth(a,b),w2=A.seamWidth(b,a);if(w1!==w2||w1<2||w1>8)bad++;}
  ok(!bad,'seam widths symmetric, 2-8 m');}
 {const v=A.colonies.filter(C=>C.type==='veil').sort((a,b)=>a.age-b.age);ok(v.length>1&&v[0].R<v[v.length-1].R,'age as size: the youngest veil colony '+v[0].R.toFixed(0)+' m, the oldest '+v[v.length-1].R.toFixed(0)+' m');}
 {const seeds=[{id:'a',x:300-40*Math.sin(5),z:1500,type:'wadi'},{id:'b',x:-1500,z:1500,type:'wadi'}],S1=OUTLCOL.create(Object.assign({},O,{seeds})),S2=OUTLCOL.create(Object.assign({},O,{seeds}));
  const k=S1.colonies.filter(c=>c.id[0]==='s');ok(k.length===1&&k[0].id==='sa'&&JSON.stringify(S1.records())===JSON.stringify(S2.records()),'an explicit seed is kept on its core (sa), dropped off it (sb), the same twice');}
 {const E=OUTLCOL.create(Object.assign({},O,{allow:()=>0}));ok(E.colonies.length===0&&!E.at(0,0).c,'negative: nothing allowed, no colony');}
}

// ================================================================ 2. Full 9-colony, 35-species flora + decay audit (50, 60, 70, 98)
{
 const THREE=require(path.join(ROOT,'kits','ancients','three.min.js'));
 const packJson=JSON.parse(read('biomes/outlands/tex/pack.json'));
 // the families station 1's page packs (build.py FAM1); the rest of tex/ is the later stations' (stations/<name>/station.json "families")
 const fam1=JSON.parse('['+read('biomes/outlands/build.py').match(/^FAM1=\[(.*)\]/m)[1].replace(/'/g,'"')+']');
 const packFams={};
 for(const k of fam1){
  const e=packJson.families[k];
  packFams[k]=Object.assign({},e,{map:'tex/'+(e.files&&e.files.map?e.files.map:k+'.albedo.webp')});
 }
 const errs=[];
 const mkCanvas=()=>({width:1,height:1,style:{},getContext:()=>({createImageData:(w,h)=>({data:new Uint8ClampedArray(w*h*4)}),putImageData:()=>{},drawImage:()=>{},beginPath:()=>{},moveTo:()=>{},quadraticCurveTo:()=>{},stroke:()=>{},arc:()=>{},fill:()=>{},clearRect:()=>{},save:()=>{},restore:()=>{},translate:()=>{},scale:()=>{}})});
 function FakeImage(){this._src='';}
 Object.defineProperty(FakeImage.prototype,'src',{get(){return this._src;},set(v){this._src=v;this.width=256;this.height=256;this.naturalWidth=256;this.naturalHeight=256;if(this.onload)this.onload();}});
 const ctx={
  console,Math,THREE,Image:FakeImage,URLSearchParams,performance:{now:()=>0},
  location:{search:''},innerWidth:1280,innerHeight:800,devicePixelRatio:1,
  addEventListener:()=>{},
  document:{getElementById:()=>({style:{},textContent:''}),createElement:()=>mkCanvas(),body:{appendChild:()=>{}}}
 };
 ctx.window=ctx;ctx.globalThis=ctx;
 const origWebGL=THREE.WebGLRenderer;
 THREE.WebGLRenderer=function(){return{setPixelRatio:()=>{},setSize:()=>{},domElement:mkCanvas(),capabilities:{isWebGL2:true},info:{render:{calls:0,triangles:0}}};};
 vm.createContext(ctx);
 try{
  const coreFiles=[
   'core/shader/06-core-khook.js','core/shader/06b-core-kcolor.js',
   'core/rand/08-core-rand.js','core/drawn/10-core-drawn.js',
   'core/biome/10-core-head.js','core/space/20-core-space.js','core/biome/20-core-kit.js',
   'core/biome/30-core-foliage.js','core/biome/31b-core-leafset.js','core/biome/33-core-fungoid.js','core/biome/40-core-place.js',
   'core/tags/50-core-tags.js','core/tags/52-core-tags-vocab.js','core/tags/53-core-tags-host.js',
   'core/terrain/35-core-strata.js','core/terrain/38-core-relief.js','core/terrain/43-core-ground.js'
  ];
  for(const f of coreFiles){
   const extra=f.endsWith('10-core-head.js')?'\nthis.BIO=BIO;':f.endsWith('10-core-drawn.js')?'\nthis.KDRAWN=KDRAWN;':'';
   vm.runInContext(read(f)+extra,ctx,{filename:f});
  }
  ctx.BIO.alphaTex=()=>new THREE.DataTexture(new Uint8Array(4),1,1,THREE.RGBAFormat);
  ctx.BIO.canvasTex=()=>{const t=new THREE.Texture();t.image={width:16,height:16};return t;};
  ctx.KMAT={
   mode:'lib',packs:{outl:packFams},imaged:[],
   packed:(b,s)=>(b==='outl'?packFams[s]||null:null),
   textures:L=>{const t=new THREE.Texture();t.image={src:L.map,width:256,height:256};return{map:t};}
  };
  for(const f of [
   'biomes/outlands/src/45-host-stage.js',
   'biomes/outlands/src/48-outl-colony.js',
   'biomes/outlands/src/50-outl-species.js',
   'biomes/outlands/src/60-outl-colonies.js',
   'biomes/outlands/src/70-outl.js',
   'biomes/outlands/src/84-host-ground.js',
   'biomes/outlands/src/98-host-views.js'
  ]){
   vm.runInContext(read(f),ctx,{filename:f});
  }
  vm.runInContext(`
   this._OUTL=OUTL;this._COLCHK=COLCHK;this._FIELD=FIELD;this._POOLS=POOLS;this._TERR=TERR;
   this._WADI_SEEDS=WADI_SEEDS;this._STATION_VIEWS=STATION_VIEWS;
   this._STATION_CHECKS=STATION_CHECKS;this._STATION_NEGATIVES=STATION_NEGATIVES;
   this._DRAWN_H=DRAWN_H;this._terrainH=terrainH;this._waterH=waterH;
  `,ctx);
 }finally{
  THREE.WebGLRenderer=origWebGL;
 }

 const {BIO,_OUTL:OUTL,_COLCHK:COLCHK,_POOLS:POOLS,_TERR:TERR,_WADI_SEEDS:WADI_SEEDS}=ctx;
 OUTL.SEEDS=WADI_SEEDS;

 // Species & Type catalog checks
 ok(OUTL.TYPES.length===9&&OUTL.TYPES.every(T=>T.station),'all 9 OUTL.TYPES declared and active: '+OUTL.TYPES.map(T=>T.key).join(', '));
 ok(OUTL.FORMS.length===32,'32 colonial fungoid forms across the 9 colony types');
 ok(OUTL.DECOMPOSERS.length===3,'3 solitary decomposers ('+OUTL.DECOMPOSERS.map(S=>S.key).join(', ')+')');
 ok(OUTL.SPECIES.length===35,'35 total native xeno species in OUTL.SPECIES');
 ok(OUTL.SPECIES.every(S=>S.harvest&&S.harvest.wood==='none'&&Array.isArray(S.harvest.edible)&&S.harvest.notes.length>0),'every species has complete HV harvest metadata with wood: none');
 ok(OUTL.SPECIES.every(S=>OUTL.formOfItem(S.items[0],S.name)===S&&OUTL.plantOfItem(S.items[0],S.name)===S),'OUTL.formOfItem and OUTL.plantOfItem resolve all 35 species cleanly');

 // Build at q=0.36 to verify all 9 colonies, all 35 species, seams, wardens, runners, decomposers, budgets and core guards
 const res=OUTL.build({R:TERR.R-150,quality:0.36,pools:POOLS.map(P=>({x:P.x,z:P.z,r:P.r,l:P.l,brine:P.brine,seep:P.seep}))});
 const baked=BIO.bake();
 ok(ctx.ERRS?ctx.ERRS.textContent==='' : errs.length===0,'zero runtime or BIO errors during build and bake');
 ok(res.colonies>=600&&baked.inst>50000,'built '+res.colonies+' colonies and '+baked.inst+' baked instances ('+res.forms+' flora records)');

 // Run all STATION_CHECKS and paired STATION_NEGATIVES
 const checks=[],negs=[];
 ctx._STATION_CHECKS((name,r)=>checks.push(Object.assign({name},r)));
 for(const c of checks)ok(c.ok,c.name+' -> '+c.detail);
 ctx._STATION_NEGATIVES((name,r)=>negs.push(Object.assign({name},r)));
 for(const n of negs)neg(n,n.name);

 // Extra role checks for nurse (broodpad) and pump (saltfan) + paired negatives
 const checkNurse=I=>{const n=I.filter(f=>f.role==='nurse'),bad=n.filter(f=>!(ctx._FIELD.nursery(f.x,f.z)>.45));return{ok:n.length>0&&!bad.length,detail:bad.length?bad.length+' nurses outside nursery bench':n.length+' broodpad nurses on nursery bench'};};
 const checkPump=I=>{const p=I.filter(f=>f.role==='pump'),bad=p.filter(f=>!(ctx._FIELD.salt(f.x,f.z)>.45));return{ok:p.length>0&&!bad.length,detail:bad.length?bad.length+' pumps outside salt pan':p.length+' saltfan pumps on salt pan'};};
 const rn=checkNurse(OUTL.INST),rp=checkPump(OUTL.INST);
 ok(rn.ok,'nurses (broodpad) stand on the nursery bench -> '+rn.detail);
 neg(checkNurse([{key:'broodpad',role:'nurse',x:0,z:-1800}]),'a broodpad nurse moved into the fog belt');
 ok(rp.ok,'pumps (saltfan) stand on the salt pan -> '+rp.detail);
 neg(checkPump([{key:'saltfan',role:'pump',x:0,z:-1800}]),'a saltfan pump moved into the fog belt');

 // Preset views camera height check
 const views=ctx._STATION_VIEWS(),vkeys=Object.keys(views);
 ok(vkeys.length===16&&vkeys.every(k=>!/[:\\/*?"<>|']/.test(k)),'16 file-safe preset views');
 ok(vkeys.every(k=>views[k][1]>=Math.max(ctx._terrainH(views[k][0],views[k][2]),ctx._DRAWN_H(views[k][0],views[k][2]))+.5),'all 16 preset cameras sit safely above terrainH and DRAWN_H');

 // Core 5ac guards (cardFaults, cardMute, sootItems, packUnsampled, attachAudit)
 const guards=BIO.guardChecks({ground:ctx._terrainH});
 for(const g of guards)ok(g.ok,'5ac guard: '+g.name+' -> '+g.detail);

 // Extrapolate q=1 triangle budgets (grid counts scale linearly with Q, so q=1 is ~1/0.36 = 2.78x)
 const scale=1/0.36,totTris=BIO.totals().tris*scale;
 ok((BIO.stats['outl/colonies'].tris*scale)<14000000,'outl/colonies q=1 est tris '+Math.round(BIO.stats['outl/colonies'].tris*scale)+' < 14M');
 ok((BIO.stats['outl/basins'].tris*scale)<14000000,'outl/basins q=1 est tris '+Math.round(BIO.stats['outl/basins'].tris*scale)+' < 14M');
 ok((BIO.stats['outl/decay'].tris*scale)<14000000,'outl/decay q=1 est tris '+Math.round(BIO.stats['outl/decay'].tris*scale)+' < 14M');
 ok(totTris<19500000,'showcase q=1 est tris '+Math.round(totTris)+' < 19.5M');
}

console.log(fails?fails+' FAILED':'all passed');
process.exit(fails?1:0);
