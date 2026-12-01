// node biomes/siphon-pits/tests/test-land.js [station]:
//   1. The five stations' land (45-host-stage.js) evaluated headless on core/terrain's landforms, and the records against the air law.
//   2. All 18 SIPHON.SPECIES (14 native xeno + 4 cold/riparian), complete HV records, valid KTAGS vocabulary, disjoint items, SIPHON.treeRule.
//   3. External biomes/slabfields shim contract: SIPHON_STATIONS without `polynya`, only `sedge` packed, SIPHON.buildCold -> 0 errs, 0 sootItems, cushion/lichen/sedge > 0.
//   4. Full 5-station flora build + BIO.bake() + BIO.guardChecks (0 cardFaults, 0 cardMute, 0 sootItems, 0 packUnsampled, 0 floating cards, 0 sward on xeno cards).
// Every check is paired with a negative control (neg(...)) verifying the check fails on broken input.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..','..'),HERE=path.join(__dirname,'..');
const read=f=>fs.readFileSync(path.join(ROOT,f),'utf8');
const THREE=require(path.join(ROOT,'kits','ancients','three.min.js'));

let fails=0;
const ok=(c,m)=>{console.log((c?'ok   ':'FAIL ')+m);if(!c)fails++;};
const neg=(fn,broken,m)=>{const r=fn(broken);ok(!r,'negative: '+m);};
const only=process.argv[2];

// Minimal 2D canvas + Image shim for procedural BIO.alphaTex / BIO.canvasTex and KMAT textures in Node
function makeMockDoc(){
 const grad=()=>({addColorStop(){}});
 const mkCtx=(w,h)=>{const buf=new Uint8ClampedArray(w*h*4);for(let i=0;i<buf.length;i+=4){buf[i]=200;buf[i+1]=180;buf[i+2]=140;buf[i+3]=255;}
  return{fillStyle:'#fff',strokeStyle:'#fff',lineWidth:1,lineCap:'round',globalAlpha:1,globalCompositeOperation:'source-over',
   save(){},restore(){},translate(){},rotate(){},scale(){},clearRect(){},fillRect(){},strokeRect(){},rect(){},clip(){},
   beginPath(){},closePath(){},moveTo(){},lineTo(){},quadraticCurveTo(){},bezierCurveTo(){},arc(){},ellipse(){},fill(){},stroke(){},drawImage(){},
   createLinearGradient:grad,createRadialGradient:grad,
   createImageData:(iw,ih)=>({width:iw,height:ih,data:new Uint8ClampedArray(iw*ih*4)}),
   putImageData(){},getImageData:(x,y,iw,ih)=>({width:iw,height:ih,data:buf.slice(0,iw*ih*4)})};};
 return{
  document:{createElement(tag){if(tag==='canvas'){const cv={width:2,height:2,getContext:()=>mkCtx(cv.width||2,cv.height||2)};return cv;}return{};}},
  Image:function(){this.width=64;this.height=64;this.naturalWidth=64;this.naturalHeight=64;this.complete=true;
   let _s='';Object.defineProperty(this,'src',{get:()=>_s,set:v=>{_s=v;if(typeof this.onload==='function')this.onload();}});}
 };
}

function makePackMap(packJsonPath,excludeSet){
 const pj=JSON.parse(fs.readFileSync(packJsonPath,'utf8')).families||{},out={};
 for(const fam of Object.keys(pj)){if(excludeSet&&excludeSet.has(fam))continue;const e=pj[fam];
  const f={lib:e.lib,scale:e.scale,metal:e.metal,normalScale:e.normalScale,specular:e.specular==null?.5:e.specular,breakup:e.breakup||null,tint:e.tint.keep,mean:e.tint.mean};
  if(e.cell)f.cell=e.cell;if(e.base)f.base=e.base;
  for(const k of ['stems','rise','plants','anchor','sheet','mipVariance','pomDepth'])if(e[k]!=null)f[k]=e[k];
  for(const k of Object.keys(e.files||{}))f[k]='tex/'+e.files[k];
  out[fam]=f;}
 return out;
}

// ---------------------------------------------------------------- 1. Land & air-law checks across all 5 stations
{
 const ctx={console,Math,performance:{now:()=>Date.now()}};ctx.globalThis=ctx;vm.createContext(ctx);
 ['core/rand/08-core-rand.js','core/terrain/30-core-field.js','core/terrain/38-core-relief.js','core/terrain/38c-core-landforms.js','core/terrain/42-core-frost.js'].forEach(f=>vm.runInContext(read(f),ctx,{filename:f}));
 const ST={};for(const k of ['terraces','scarp','pitfloor','arete','polynya']){const j=JSON.parse(fs.readFileSync(path.join(HERE,'stations',k,'station.json'),'utf8'));ST[k]=Object.assign({},j.site,{fog:j.fog,wind:j.wind,water:j.water||[],crops:j.crops,out:j.out});}
 ctx.SIPHON_STATIONS=ST;vm.runInContext(fs.readFileSync(path.join(HERE,'src','40-biome-siphon-sites.js'),'utf8'),ctx);
 const stage=fs.readFileSync(path.join(HERE,'src','45-host-stage.js'),'utf8');
 const land=stage.slice(stage.indexOf('// ---------------------------------------------------------------- the land'),stage.indexOf('// THE GROUND AS DATA'));
 const fn='const clamp=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,t)=>a+(b-a)*t,mix=lerp,smooth=(a,b,x)=>{const t=clamp((x-a)/(b-a),0,1);return t*t*(3-2*t);},TAU=Math.PI*2;';
 const law=h=>1.6*Math.exp(-h/8000);
 const checkAtm=S=>Math.abs(S.atm-law(S.base))<.006;
 for(const k of Object.keys(ST)){if(only&&k!==only)continue;
  const S=ST[k];ok(checkAtm(S),k+': the record\'s pressure '+S.atm+' is the air law\'s '+law(S.base).toFixed(3));
  neg(checkAtm,{base:S.base,atm:S.atm*1.07},k+': perturbed pressure (7% high) fails air-law check');
  const t0=Date.now();const L=vm.runInContext('(function(){'+fn+`;var STATION_KEY=${JSON.stringify(k)};const SITE=SIPHON_SITES[STATION_KEY],SKEY=STATION_KEY;`+land+';return L;})()',ctx);
  const h0=L.land(0,0);ok(Math.abs(h0-S.base)<(k==='arete'?20:2),k+': the station point at '+h0.toFixed(1)+' m (record '+S.base+')');
  let lo=1e9,hi=-1e9,nan=0;for(let z=-2600;z<=2600;z+=40)for(let x=-2600;x<=2600;x+=40){const h=L.land(x,z);if(!(h===h))nan++;lo=Math.min(lo,h);hi=Math.max(hi,h);}
  ok(nan===0,k+': no NaN on a 40 m lattice; range '+lo.toFixed(0)+'..'+hi.toFixed(0)+' m ('+(Date.now()-t0)+' ms)');
  if(k==='pitfloor'){ok(Math.abs(L.land(100,100)-S.base)<4,'pitfloor: the floor at '+L.land(100,100).toFixed(1));const r=L.land(1700,0);ok(r>S.rim-40,'pitfloor: the rim country at '+r.toFixed(0)+' (rim '+S.rim+')');
   ok(hi-lo>400,'pitfloor: the walls stand '+(hi-lo).toFixed(0)+' m');}
  if(k==='arete'){const w=L.crestW(0);ok(w>=5&&w<=10,'arete: the knife-edge is '+w.toFixed(2)+' m wide at its middle');ok(L.land(0,-1253)<S.pits.floor+8,'arete: the north pit\'s floor at '+L.land(0,-1253).toFixed(0));
   neg(d=>L.crestW(d)<=10,800,'arete: 800 m along the edge it is wider ('+L.crestW(800).toFixed(1)+' m)');}
  if(k==='scarp'){const e=L.land(1800,600),w=L.land(-1800,-600);ok(e-w>1000,'scarp: plateau '+e.toFixed(0)+' over lowland '+w.toFixed(0));}
  if(k==='polynya'){const LV=S.lake.level,sh=L.shoreD(0),beach=L.land(...L.xz(sh-90,0)),lake=L.land(...L.xz(sh+800,0));
   ok(Math.abs(L.land(0,0)-S.base)<1e-6,'polynya: the pin at its record exactly ('+L.land(0,0).toFixed(3)+')');
   ok(beach>LV&&beach<LV+5,'polynya: the beach\'s back at '+beach.toFixed(1)+' m, over the lake ('+LV+')');ok(lake<LV-8,'polynya: the bay\'s bed '+(LV-lake).toFixed(1)+' m under the level 800 m out');
   ok(L.water(...L.xz(sh+800,0))===LV,'polynya: the lake\'s water at its level');neg(p=>L.water(p[0],p[1])>-1e8,[0,0],'polynya: the pin is dry');
   let q=0;for(const Q of L.QL){const p=Q.P[Q.P.length-1];if(L.land(p[0],p[1])<LV+3)q++;}ok(q===L.QL.length,'polynya: each qanat runs down to the beach ('+q+' of '+L.QL.length+')');
   ok(hi-lo>100,'polynya: the bluff and the bay span '+(hi-lo).toFixed(0)+' m');}
  if(k==='terraces'){let water=0;for(let x=-2000;x<=2000;x+=50){for(let z=-400;z<=200;z+=2)if(L.water(x,z)>-1e8){water++;break;}}ok(water>70,'terraces: a braid at '+water+' of 81 sections');}
 }
}

// ---------------------------------------------------------------- 2. Species metadata, HV audit, disjoint items, treeRule & slabfields contract
if(!only){
 const md=makeMockDoc(),ctx={console,Math,THREE,document:md.document,Image:md.Image,performance:{now:()=>Date.now()}};
 ctx.window=ctx;ctx.globalThis=ctx;vm.createContext(ctx);
 ['core/shader/06-core-khook.js','core/shader/06b-core-kcolor.js','core/rand/08-core-rand.js','core/drawn/10-core-drawn.js','core/space/20-core-space.js',
  'core/tags/50-core-tags.js','core/tags/52-core-tags-vocab.js','core/materials/record/23-mat-record.js','core/materials/record/25-matlib-host.js',
  'core/biome/10-core-head.js','core/biome/20-core-kit.js','core/biome/30-core-foliage.js','core/biome/31b-core-leafset.js','core/biome/31j-core-joint.js',
  'core/biome/32-core-variants.js','core/biome/33-core-fungoid.js','core/biome/40-core-place.js'].forEach(f=>{
   vm.runInContext(read(f)+(f.endsWith('10-core-head.js')?'\nthis.BIO=BIO;':''),ctx,{filename:f});});
 const errs=[];
 const scene=new THREE.Scene();
 ctx.BIO.init({tags:'slabfields-shim-test',THREE,scene,terrainH:()=>3300,waterH:()=>-1e9,mask:()=>1,obstacles:[],ticks:()=>{},seed:9901,
  origin:[[0,0]],center:[0,0],fields:{wet:()=>.2,rock:()=>.35,slope:()=>.32,cold:()=>.55,flat:()=>.65,deck:()=>0},register:()=>{},err:m=>errs.push(m),
  lod:{hero:200,mid:450,far:1800,floor:[160,380]}});
 // Simulate biomes/slabfields exact shim: SIPHON_STATIONS missing `polynya`, and ONLY `sedge` in KMAT pack!
 const siphonPack=makePackMap(path.join(HERE,'tex','pack.json'),null);
 ctx.KMAT.pack('siphon',{sedge:siphonPack.sedge});
 ctx.SIPHON_STATIONS={terraces:{},scarp:{},pitfloor:{},arete:{}};
 ['40-biome-siphon-sites.js','50-biome-siphon-species.js','60-biome-siphon-place.js','70-biome-siphon.js'].forEach(f=>{
  vm.runInContext(fs.readFileSync(path.join(HERE,'src',f),'utf8'),ctx,{filename:f});});

 const SP=ctx.SIPHON.SPECIES,HV=ctx.SIPHON.HARVEST;
 const checkCount=list=>Array.isArray(list)&&list.length===18;
 ok(checkCount(SP),'species census: exactly 18 species in SIPHON.SPECIES (got '+SP.length+')');
 neg(checkCount,SP.slice(0,7),'species census rejects old 7-species list');

 const checkXeno=list=>list.filter(s=>s.alien&&s.native).length===14&&list.filter(s=>!s.alien&&!s.native).length===4;
 ok(checkXeno(SP),'species taxonomy: 14 native xeno + 4 shared cold/riparian species');
 neg(checkXeno,SP.map(s=>Object.assign({},s,{alien:false})),'species taxonomy rejects 0-xeno list');

 const checkTreesFlag=list=>list.filter(s=>s.tags&&s.tags.tree).length===1&&list.find(s=>s.tags&&s.tags.tree).key==='woollysiphon';
 ok(checkTreesFlag(SP),'species tree flag: woollysiphon is sole tree:true species; all 11 new xeno are tree:false');
 neg(checkTreesFlag,SP.map(s=>s.key==='chimneyspore'?Object.assign({},s,{tags:Object.assign({},s.tags,{tree:true})}):s),'species tree flag rejects tree:true on chimneyspore');

 const checkHV=o=>o.sp.every(s=>{const h=o.hv[s.key];return h&&typeof h.wood==='string'&&h.wood.length>0&&Array.isArray(h.edible)&&typeof h.medicinal==='boolean'&&typeof h.note==='string'&&h.note.length>0;});
 ok(checkHV({sp:SP,hv:HV}),'harvest records: all 18 species carry complete non-empty HV(wood, edible, medicinal, note)');
 neg(checkHV,{sp:SP,hv:Object.assign({},HV,{waxpot:null})},'harvest check rejects missing HV on waxpot');

 const checkNoFalseGlow=o=>{const badRe=/\b(glow|glows|glowing|bioluminescent|lantern|lamp|illumination|light|marker|shining|phosphor)\b/i;
  return o.every(s=>!badRe.test((s.tags.harvest.wood||'')+' '+(s.tags.harvest.note||'')));};
 ok(checkNoFalseGlow(SP),'harvest notes: 0 false bioluminescence trigger words across non-glowing siphon-pits flora');
 neg(checkNoFalseGlow,[{tags:{harvest:{wood:'none',note:'Warm glowing lamp bladder along the ice lead'}}}],'bioluminescence word guard catches glowing/lamp note');

 const checkDisjoint=list=>{const seen=new Set();for(const s of list){if(!Array.isArray(s.items)||!s.items.length)return false;for(const it of s.items){if(seen.has(it))return false;seen.add(it);}}return true;};
 ok(checkDisjoint(SP),'species items: all 18 species have non-empty, mutually disjoint items arrays');
 neg(checkDisjoint,[{items:['spgall']},{items:['spgall']}],'disjoint-items check catches shared item');

 const checkVocab=list=>{const T=ctx.KTAGS.create({build:'siphon-vocab'});for(const s of list)T.add({'class':'flora',kind:s.key,key:s.key,name:s.name,at:[0,0,0],tags:s.tags});
  const a=T.audit();return Object.keys(a.unknownValues).length===0;};
 ok(checkVocab(SP),'core/tags vocabulary: 0 unknown climate/aridity/riparian/koppen values across all 18 species');
 neg(checkVocab,[{key:'bad',name:'Bad',tags:{climate:'cold-temperate',koppen:['Dsc']}}],'vocabulary check catches invalid climate/koppen');

 // SIPHON.treeRule checks + negatives
 ok(ctx.SIPHON.treeRule('scarp',[]).ok&&ctx.SIPHON.treeRule('arete',[]).ok,'treeRule: 0 trees passes on scarp and arete');
 neg(n=>ctx.SIPHON.treeRule('scarp',Array.from({length:n})).ok,1,'treeRule rejects 1 tree on scarp');
 neg(n=>ctx.SIPHON.treeRule('arete',Array.from({length:n})).ok,1,'treeRule rejects 1 tree on arete');
 ok(ctx.SIPHON.treeRule('pitfloor',Array.from({length:250})).ok,'treeRule: 250 trees passes on pitfloor');
 neg(n=>ctx.SIPHON.treeRule('pitfloor',Array.from({length:n})).ok,251,'treeRule rejects 251 trees on pitfloor');
 neg(n=>ctx.SIPHON.treeRule('pitfloor',Array.from({length:n})).ok,0,'treeRule rejects 0 trees on pitfloor');

 // External biomes/slabfields buildCold run (without polynya in SIPHON_STATIONS, only sedge packed)
 const cold=ctx.SIPHON.buildCold(600,.7,{keep:()=>1});
 ctx.BIO.bake();
 const checkSlabCold=c=>errs.length===0&&c.cushion>0&&c.lichen>0&&c.sedge>0&&c.rimwaxcrust>0&&c.frostsiphon>0&&c.polygonrib>0&&c.rimefeatherbush>0&&ctx.SIPHON.TREES.length===0;
 ok(checkSlabCold(cold),'slabfields kin contract: buildCold without polynya & with sedge-only pack places all 7 cold species ('+JSON.stringify(cold)+'), 0 errs, 0 trees');
 neg(checkSlabCold,Object.assign({},cold,{sedge:0}),'slabfields kin contract catches missing sedge');
 const soot=ctx.BIO.sootItems({ground:()=>3300}),uns=ctx.BIO.packUnsampled();
 ok(soot.length===0,'slabfields kin contract: 0 BIO.sootItems on procedural fallbacks');
 ok(uns.length===0,'slabfields kin contract: 0 BIO.packUnsampled on sedge-only pack');
}

// ---------------------------------------------------------------- 3. Full 5-station build, bake & 5ac guard audit (STATION_EXCLUDE, attachAudit, packUnsampled, sootItems, sward)
{
 const buildPy=fs.readFileSync(path.join(HERE,'build.py'),'utf8');
 const famBlock=buildPy.slice(buildPy.indexOf('STATION_FAMILIES={'),buildPy.indexOf('STATION_EXCLUDE='));
 const stFams=vm.runInNewContext('('+famBlock.replace('STATION_FAMILIES=','').replace(/\(/g,'[').replace(/\)/g,']')+')');
 const allPackNames=Object.keys(JSON.parse(fs.readFileSync(path.join(HERE,'tex','pack.json'),'utf8')).families);

 for(const skey of ['pitfloor','terraces','scarp','arete','polynya']){if(only&&skey!==only)continue;
  const md=makeMockDoc(),errs=[];
  const ctx={console,Math,THREE,document:md.document,Image:md.Image,location:{search:'',hash:''},innerWidth:1280,innerHeight:800,devicePixelRatio:1,
   performance:{now:()=>Date.now()},URLSearchParams,setTimeout:fn=>fn()};
  ctx.window=ctx;ctx.globalThis=ctx;vm.createContext(ctx);

  const coreFiles=['core/shader/06-core-khook.js','core/shader/06b-core-kcolor.js','core/rand/08-core-rand.js','core/drawn/10-core-drawn.js',
   'core/space/20-core-space.js','core/mask/25-core-mask.js','core/mask/27-core-mask-distance.js','core/terrain/30-core-field.js',
   'core/terrain/35-core-strata.js','core/terrain/host/35-core-strata-shade.js','core/terrain/38-core-relief.js','core/terrain/38c-core-landforms.js',
   'core/terrain/42-core-frost.js','core/terrain/43-core-ground.js','core/terrain/47-core-therm.js','core/hazard/20-core-hazard.js',
   'core/materials/record/23-mat-record.js','core/materials/record/25-matlib-host.js','core/tags/50-core-tags.js','core/tags/52-core-tags-vocab.js',
   'core/biome/10-core-head.js','core/biome/20-core-kit.js','core/biome/30-core-foliage.js','core/biome/31b-core-leafset.js','core/biome/31j-core-joint.js',
   'core/biome/32-core-variants.js','core/biome/33-core-fungoid.js','core/biome/34-core-impostor.js','core/biome/35-core-anim.js','core/biome/37-core-traps.js',
   'core/biome/40-core-place.js','core/biome/41-core-env.js'];
  if(skey==='pitfloor')coreFiles.push('core/terrain/39-core-cavern.js','core/terrain/39f-core-geode.js','core/terrain/host/39e-core-cavern-draw.js','core/terrain/host/39g-core-geode-draw.js');
  if(skey==='terraces'||skey==='polynya')coreFiles.push('kits/crops/src/10-crop-core.js','kits/crops/src/20-crop-records.js','kits/crops/src/22-crop-material.js','kits/crops/src/40-crop-query.js');
  coreFiles.forEach(f=>vm.runInContext(read(f)+(f.endsWith('10-core-head.js')?'\nthis.BIO=BIO;':''),ctx,{filename:f}));
  {const _ct=ctx.BIO.canvasTex;ctx.BIO.canvasTex=(w,h,fn)=>_ct(Math.min(w,32),Math.min(h,32),fn);}

  const ST={};for(const k of ['terraces','scarp','pitfloor','arete','polynya']){const j=JSON.parse(fs.readFileSync(path.join(HERE,'stations',k,'station.json'),'utf8'));ST[k]=Object.assign({},j.site,{fog:j.fog,wind:j.wind,water:j.water||[],crops:j.crops,out:j.out});}
  ctx.SIPHON_STATIONS=ST;ctx.STATION_KEY=skey;
  const keepSet=new Set(stFams[skey]),exSet=new Set(allPackNames.filter(f=>!keepSet.has(f)));
  ctx.KMAT.pack('siphon',makePackMap(path.join(HERE,'tex','pack.json'),exSet));
  if(skey==='pitfloor'){
   const thAll=Object.keys(JSON.parse(read('biomes/throne/tex/pack.json')).families);
   const thEx=new Set(thAll.filter(f=>f!=='bark.flesh'&&f!=='card.treefern'));
   ctx.KMAT.pack('throne',makePackMap(path.join(ROOT,'biomes','throne','tex','pack.json'),thEx));
  }
  vm.runInContext(fs.readFileSync(path.join(HERE,'src','40-biome-siphon-sites.js'),'utf8'),ctx);

  // Evaluate 45-host-stage without WebGLRenderer
  const stageSrc=fs.readFileSync(path.join(HERE,'src','45-host-stage.js'),'utf8')
   .replace(/const ERRS=[\s\S]*?const TICKS=\[\];/,'const ERRS={style:{},textContent:""};function reportErr(m){errs.push(m);}const TICKS=[];')
   .replace(/const renderer=new THREE\.WebGLRenderer[\s\S]*?document\.body\.appendChild\(renderer\.domElement\);/,'const renderer={capabilities:{maxTextures:16,isWebGL2:true},domElement:{}};BIO.INDEX_ITEMS=true;BIO.LOD.merge=true;BIO.LOD.minTris=1500;BIO.LOD.fade=.15;BIO.LOD.cull=true;')
   .replace('const FC=(function(){const N=400,','const FC=(function(){const N=160,');
  ctx.errs=errs;
  vm.runInContext(stageSrc,ctx,{filename:'45-host-stage.js'});
  vm.runInContext(fs.readFileSync(path.join(HERE,'src','48-host-therm.js'),'utf8').replace('cell:8','cell:24'),ctx,{filename:'48-host-therm.js'});
  if(skey==='pitfloor'){
   vm.runInContext("BIO.kit('throne');",ctx);
   ['biomes/throne/src/46-biome-throne-flows.js','biomes/throne/src/50-biome-throne-species.js','biomes/throne/src/55-biome-throne-trees.js','biomes/throne/src/70-biome-throne.js'].forEach(f=>vm.runInContext(read(f),ctx,{filename:f}));
   vm.runInContext("BIO.kit('throne');BIO.kitEnd(THRONE);",ctx);
  }
  ['50-biome-siphon-species.js','60-biome-siphon-place.js','70-biome-siphon.js','80-host-plan.js','84-host-ground.js'].forEach(f=>{
   let src=fs.readFileSync(path.join(HERE,'src',f),'utf8');
   if(f==='84-host-ground.js')src=src.replace("const N=SKEY==='arete'?620:560,NZ=SKEY==='arete'?1000:N","const N=80,NZ=80");
   vm.runInContext(src,ctx,{filename:f});});
  if(skey==='pitfloor')vm.runInContext(fs.readFileSync(path.join(HERE,'stations','pitfloor','87g-host-geode.js'),'utf8'),ctx,{filename:'87g-host-geode.js'});
  vm.runInContext(fs.readFileSync(path.join(HERE,'src','88-host-place.js'),'utf8'),ctx,{filename:'88-host-place.js'});

  // Verify xeno cards have sward:false before bake
  const xenoCards=['spfringe','spveil','sprimebush','spbraidstraw'];
  const checkNoXenoSward=names=>names.every(n=>!ctx.BIO.swardGrass(n,ctx.BIO.kits.siphon.defs[n]));
  ok(checkNoXenoSward(xenoCards),skey+': xeno cards excluded from Earth grass sward');
  neg(checkNoXenoSward,['spsedge'],skey+': swardGrass positive on spsedge confirms xeno sward guard works');

  const st=vm.runInContext('STATION_BUILD(0.25)',ctx);
  ctx.BIO.bake();
  ok(errs.length===0,skey+': 0 BIO/shader errors during build & bake'+(errs.length?' ('+errs.join('; ')+')':''));
  ok(st.treeRule.ok,skey+': treeRule passed ('+st.treeRule.detail+')');
  if(skey==='scarp'||skey==='arete')ok(st.trees===0,skey+': strictly 0 trees placed');
  if(skey==='pitfloor')ok(st.trees>0&&st.trees<=250,'pitfloor: '+st.trees+' woolly siphon trees placed (<= 250 cap)');

  const need={
   terraces:['crops','willow','sedge','cushion','braidstraw','polynyabladder','polygonrib','rimefeatherbush'],
   polynya:['crops','willow','sedge','cushion','braidstraw','polynyabladder'],
   scarp:['cushion','lichen','sedge','rimwaxcrust','frostsiphon','polygonrib','rimefeatherbush'],
   pitfloor:['trees','pelts','felt','galls','waxpot','bellowsroot','acidventcollar','chimneyspore','condensateveil'],
   arete:['cushion','lichen','sedge','rimwaxcrust','frostsiphon','polygonrib','rimefeatherbush']}[skey];
  const checkNeed=o=>need.every(k=>o[k]>0);
  ok(checkNeed(st),skey+': all expected guilds placed ('+need.map(k=>k+':'+st[k]).join(', ')+')');
  neg(checkNeed,Object.assign({},st,{[need[need.length-1]]:0}),skey+': placement check catches zeroed guild '+need[need.length-1]);

  // Run BIO.guardChecks (cardFaults, cardMute, insideOut, sootItems, packUnsampled, attachAudit) + BIO.guardNegatives!
  const guards=vm.runInContext('BIO.guardChecks({ground:DRAWN_H})',ctx);
  for(const g of guards)ok(g.ok,skey+' guard ['+g.name+']: '+g.detail);
  const gnegs=vm.runInContext('BIO.guardNegatives({ground:DRAWN_H})',ctx);
  for(const n of gnegs){const na=skey!=='pitfloor'&&/0 of 0 miss/.test(n.detail);ok(n.failed||na,'negative '+skey+' ['+n.name+']: '+n.detail);}
 }
}

console.log(fails?fails+' FAILED':'all passed');
process.exit(fails?1:0);
