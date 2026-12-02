// node biomes/galvanic/tests/test-galvanic.js — the Rift battery's physics (PLAN.md section 3) and 18-species multi-station verification across
// strand, deep, and gossan (species registry, HV harvest tags, disjoint items, zero emissive, zero soot, zero unsampled packs, zero floating cards,
// zero battery placement on dry leached gossan caps, and <= 3.2 m electro-trophic stature). Every check has a paired negative control that must fail.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..','..');
const HERE=path.join(__dirname,'..');
global.window=global;

eval(fs.readFileSync(path.join(HERE,'src','40-galvanic-cell.js'),'utf8')+';global.GALV_PHYS=GALV_PHYS;global.GALV_SITES=GALV_SITES;');
const G=GALV_PHYS;
let bad=0,n=0;
const ok=(name,pass,neg)=>{n++;const r=!!pass&&!neg;if(!r)bad++;console.log((r?'PASS  ':'FAIL  ')+name+(neg?' (its negative passed)':''));};
const near=(a,b,t)=>Math.abs(a-b)<=t;

// ---- 1. the voltages (section 1's table): the couples' open circuits at pH 2
{const c1=G.cell({cathode:'pyrite',anode:'sphalerite',pH:2,o2:.21}),c2=G.cell({cathode:'chalcopyrite',anode:'sphalerite',pH:2,o2:.21}),c3=G.cell({cathode:'galena',anode:'sphalerite',pH:2,o2:.21});
 ok('pyrite against sphalerite: '+c1.ocv.toFixed(3)+' V open circuit (0.87)',near(c1.ocv,.87,.005),near(c1.ocv,.5,.005));
 ok('chalcopyrite against sphalerite: '+c2.ocv.toFixed(3)+' V (0.76)',near(c2.ocv,.76,.005),near(c2.ocv,.87,.005));
 ok('galena against sphalerite: '+c3.ocv.toFixed(3)+' V (0.54), the weakest',near(c3.ocv,.54,.005)&&c3.ocv<c2.ocv&&c2.ocv<c1.ocv,c3.ocv>c1.ocv);
 ok('the line runs at half the open circuit (about 0.4 V)',near(c1.v,c1.ocv/2,1e-9)&&near(c1.v,.435,.01),near(c1.v,c1.ocv,1e-9));
 const back=G.cell({cathode:'sphalerite',anode:'pyrite'});ok('a couple wired backwards gives nothing',back.ocv===0&&back.p===0,back.ocv>0);
 let threw=false;try{G.rest('gold',2,.21);}catch(e){threw=true;}ok('an unknown mineral is an error, not a number',threw,!threw);}

// ---- 2. the current and the power: 10-100 mA/m2, 4-44 mW/m2 (section 3)
{const best=G.cell({}),rio=G.cell({o2:.21,T:25,pH:2.5}),poor=G.cell({cathode:'chalcopyrite',pH:3,o2:.15,T:30});
 ok('the strand at its best: '+best.i.toFixed(0)+' mA/m2, '+best.p.toFixed(1)+' mW/m2 (100 and ~40)',near(best.i,100,1)&&near(best.p,43.5,1.5),best.i>150);
 ok('Rio Tinto\'s air and warmth: '+rio.i.toFixed(0)+' mA/m2, '+rio.p.toFixed(1)+' mW/m2 (inside 10-100, 4-40)',rio.i>=10&&rio.i<=100&&rio.p>=4&&rio.p<=40,rio.i>100);
 ok('a poor living cell: '+poor.i.toFixed(0)+' mA/m2, '+poor.p.toFixed(1)+' mW/m2, still alive',poor.i>=10&&poor.p>=2&&poor.alive,!poor.alive);
 const sun=3,ratio=sun/(best.p*1e-3);ok('photosynthesis on the Rift floor (2-4 W/m2) is ~'+ratio.toFixed(0)+'x the battery\'s best (about a hundred)',ratio>50&&ratio<150,ratio<10);
 const neutral=G.cell({pH:6});ok('near neutral water (pH 6) the cell is not worth living on ('+neutral.p.toFixed(2)+' mW/m2)',!neutral.alive&&neutral.p<G.cell({pH:5}).p,neutral.alive);
 const drowned=G.cell({o2:.002});ok('a drowned cathode (anoxic brine) starves: '+drowned.p.toFixed(1)+' mW/m2',!drowned.alive,drowned.p>best.p/2);
 const bare=G.cell({insul:0});ok('without the insulation the couple is a short circuit: the life gets 0, the rock wastes '+bare.lost.toFixed(1)+' mW/m2',bare.p===0&&near(bare.lost,best.p,1e-9),bare.p>0);
 const half=G.cell({insul:.5});ok('half sheathed, half the power',near(half.p,best.p/2,1e-9),near(half.p,best.p,1e-9));}

// ---- 3. a year of current (section 3, "What that grows")
{const c=G.cell({}),y20=G.yield(c.i*20/c.p,20),y50=G.yield(50,20);
 ok('20 mW/m2 is '+y20.kJ.toFixed(0)+' kJ/m2 a year (630)',near(y20.kJ,631,5),near(y20.kJ,63,5));
 ok('...about '+y20.biomass.toFixed(1)+' g of living matter per m2 a year (about 3)',near(y20.biomass,3.15,.2),y20.biomass>30);
 ok('50 mA/m2 is '+y50.eMol.toFixed(1)+' mol of electrons per m2 a year (16)',near(y50.eMol,16.3,.3),near(y50.eMol,163,1));
 ok('...dropping '+y50.feooh.toFixed(0)+' g of FeOOH (about 480)',near(y50.feooh,484,10),y50.feooh<100);
 const y20i=G.yield(20,8);ok('the reef grows 0.1-0.25 mm a year ('+y20i.crustMm.toFixed(3)+' at 20 mA/m2, '+y50.crustMm.toFixed(3)+' at 50)',y20i.crustMm>=.09&&y20i.crustMm<=.25&&y50.crustMm>.2,y50.crustMm>1);
 ok('a metre of reef is 4,000-10,000 years ('+y50.metreYears.toFixed(0)+' to '+y20i.metreYears.toFixed(0)+')',y50.metreYears>=4000&&y20i.metreYears<=10400,y50.metreYears<1000);
 ok('the anode is eaten: '+y50.zns.toFixed(0)+' g of sphalerite (~0.8 kg), '+y50.anodeMm.toFixed(2)+' mm of vein, '+y50.zinc.toFixed(0)+' g of zinc to the water a year',near(y50.zns,797,10)&&near(y50.anodeMm,.19,.02)&&near(y50.zinc,535,10),y50.zinc<50);
 ok('no current, no growth',G.yield(0,0).crustMm===0&&G.yield(0,0).metreYears===Infinity,G.yield(0,0).crustMm>0);}

// ---- 4. the acid (section 3, "The acid")
{const a=G.acid({ore:1e6,flow:1}),b=G.acid({ore:1e5,flow:1}),c=G.acid({ore:1e3,flow:10});
 ok('a mound\'s spring (1e6 m2 of grain surface, 1 L/s) is at the sulfate floor: pH '+a.pH.toFixed(2),a.pH===1.6,a.pH>2);
 ok('a tenth of the ore: pH '+b.pH.toFixed(2)+' (2-3)',b.pH>=2&&b.pH<=3,b.pH<1.7);
 ok('little ore, much water: pH '+c.pH.toFixed(2)+' (no acid drainage)',c.pH>4,c.pH<3);
 ok('the strand oxidises pyrite '+a.vsRioTinto.toFixed(2)+'x as fast as Rio Tinto\'s air (about 2.6)',near(a.vsRioTinto,2.63,.05),near(a.vsRioTinto,1,.05));
 ok('more water, less acid',G.acid({ore:1e5,flow:10}).pH>b.pH,G.acid({ore:1e5,flow:10}).pH<=b.pH);}

// ---- 5. down a stream: dilution, the terraces' band, the colour
{const S=GALV_SITES.strand.streams[1],at=s=>G.stream(Object.assign({},S,{s}));
 const s28=G.streamAtPH(S,2.8),s4=G.streamAtPH(S,4.2);
 ok('the middle stream crosses pH 2.8 at '+s28.toFixed(0)+' m',near(at(s28).pH,2.8,.01),near(at(s28).pH,2,.01));
 ok('its pH only rises downstream',[0,200,800,1600,3200].every((s,i,A)=>i===0||at(s).pH>at(A[i-1]).pH),false);
 ok('no terrace at the spring, terraces past 2.8 ('+at(0).terrace.toFixed(2)+', '+at(s28+300).terrace.toFixed(2)+')',at(0).terrace===0&&at(s28+300).terrace>.9,at(0).terrace>.5);
 ok('no terrace once the water is past pH 4 ('+at(s4+100).pH.toFixed(2)+')',at(s4+100).terrace===0,at(s4+100).terrace>.5);
 ok('wine-red at the spring, orange over the terraces',((at(0).colour>>16)&255)>((at(0).colour>>8)&255)*2&&((at(s28+300).colour>>8)&255)>((at(0).colour>>8)&255),false);
 ok('all three streams reach the sea still acid (masts can stand in them all)',GALV_SITES.strand.streams.every(T=>{let L=0;for(let k=1;k<T.pts.length;k++)L+=Math.hypot(T.pts[k][0]-T.pts[k-1][0],T.pts[k][1]-T.pts[k-1][1]);return G.stream(Object.assign({},T,{s:L})).pH<4;}),false);}

// ---- 6. the season and the store (section 3)
{const lo=G.season(70).level,hi=G.season(252.5).level;
 ok('the sea is lowest about day 70 ('+lo.toFixed(2)+' m) and highest about day 252 ('+hi.toFixed(2)+' m): a 1.2 m swing',near(lo,-.6,1e-3)&&near(hi,.6,1e-3),near(lo,.6,1e-3));
 ok('flooded ground is anoxic, bared ground breathes',G.season(252).o2At(0)<.01&&G.season(70).o2At(0)===G.REF.o2,G.season(70).o2At(0)<.01);
 const fd=y=>G.floodDays(y);ok('the flood lasts '+fd(.3)+' days at +0.3 m, '+fd(-.3)+' at -0.3, none above the top',fd(.3)<fd(-.3)&&fd(.61)===0&&fd(-.61)===365,fd(.61)>0);
 let y120=null,y50=null;for(let y=-.6;y<=.6;y+=.005){const d=fd(y);if(y120==null&&d<=120)y120=y;if(y50==null&&d<=50)y50=y;}
 const s120=G.store(y120),s50=G.store(y50);
 ok('a jar under a '+s120.floodDays+'-day flood dies',!s120.alive,s120.alive);
 ok('a jar under a '+s50.floodDays+'-day flood lives (its low '+s50.min+' days of upkeep)',s50.alive,!s50.alive);
 ok('a jar is full at the dry season\'s end and low after the flood',G.store(y50,{day:226}).charge>.9&&G.store(y50,{day:272}).charge<.5,G.store(y50,{day:272}).charge>=G.store(y50,{day:226}).charge);
 ok('the same jar dies if it holds only 30 days',!G.store(y50,{cap:30}).alive,G.store(y50,{cap:30}).alive);}

// ---- 7. the tidal pump (the owner, 2026-11-12): the giant's libration's own clock
{eval(fs.readFileSync(path.join(ROOT,'core','rand','08-core-rand.js'),'utf8')+';global.KRAND=KRAND;');
 const AT=path.join(ROOT,'core','atmos'),FR=['89-atmos-0-core.js','89-atmos-0p-presets.js'].map(f=>path.join(AT,f))
  .concat(fs.readdirSync(path.join(AT,'sky')).filter(f=>/^89-atmos-.*\.js$/.test(f)).sort().map(f=>path.join(AT,'sky',f)));
 eval(FR.map(f=>fs.readFileSync(f,'utf8')).join('\n')+';global.ATMOS=ATMOS;');}
{const A=ATMOS,L=A.SKY.giant.libration;
 ok('the pump reads the sky\'s own constants (the nod\'s phase, the sidereal rate)',Math.abs(G.TIDE.NOD-L.phase)<1e-9&&Math.abs(G.TIDE.SID-1.0027379)<1e-12,Math.abs(G.TIDE.NOD+.1-L.phase)<1e-9);
 const nodTop=d=>{let bt=d,bn=-2;for(let m=0;m<1440;m++){const t=d+m/1440,n0=A.libration(t).nod;if(n0>bn){bn=n0;bt=t;}}return bt;};
 const off=f=>{let worst=0;for(let d=0;d<6;d++){const t=nodTop(d);let bt=0,bp=-1;for(let m=-240;m<=240;m++){const p=f(t+m/1440);if(p>bp){bp=p;bt=m;}}worst=Math.max(worst,Math.abs(bt));}return worst;};
 const worst=off(G.tide),wneg=off(t=>G.tide(t+.1));
 ok('the pump peaks at the top of the giant\'s nod (ATMOS.libration), within 2 minutes on six days: worst '+worst+' min',worst<=2,wneg<=2);
 {let w=0,wn=0;for(let m=0;m<2880;m+=7){const t=m/1440;w=Math.max(w,Math.abs(G.tide(A.libration(t))-G.tide(t)));wn=Math.max(wn,Math.abs(G.tide(A.libration(t+.25))-G.tide(t)));}
  ok('GALV_PHYS.tide(ATMOS.libration(t)) is GALV_PHYS.tide(t) (worst '+w.toExponential(1)+')',w<1e-6,wn<1e-6);}
 const d0=G.pumpHour(10),d1=G.pumpHour(11),dd=((d1-d0)*60+1440*3)%1440,drift=dd>720?dd-1440:dd;
 ok('the pump comes '+(-drift).toFixed(2)+' min earlier each day (a sidereal day: it walks round the clock once a year)',Math.abs(drift+3.93)<.1,Math.abs(0+3.93)<.1);
 ok('pumpHour is the peak',Math.abs(G.tide(10+d0/24)-1)<1e-9,Math.abs(G.tide(10+(d0+12)/24)-1)<1e-9);
 let s=0;for(let m=0;m<1440;m++)s+=G.tide(10+m/1440);s/=1440;
 ok('the pump\'s mean over a day is 3/8 ('+s.toFixed(4)+'), in 0..1',Math.abs(s-.375)<.002&&[0,.1,.25,.5,.9].every(u=>G.pumpAt(u)>=0&&G.pumpAt(u)<=1),Math.abs(s-.5)<.002);
 const c0=G.cell({}),c1=G.cell({pump:1}),cm=G.cell({pump:.375});
 ok('at the top of the nod the current swells 1.6x ('+(c1.i/c0.i).toFixed(3)+'), 1.225x on the day\'s mean',Math.abs(c1.i/c0.i-1.6)<1e-9&&Math.abs(cm.i/c0.i-1.225)<1e-9,Math.abs(c1.i/c0.i-1)<1e-9);
 ok('no pump, the cell as before (pump 0 = no option)',G.cell({pump:0}).i===c0.i&&c0.i===G.cell({}).i,G.cell({pump:0}).i!==c0.i);}

// ---- 8. the geobattery (station 3; Sato and Mooney) & electro-trophic guild niche gates
{const e=G.emf({}),s0=G.sp(0,{}),s300=G.sp(300,{}),dry=G.emf({ehDeep:G.rest('pyrite',3,G.REF.o2)});
 ok('the gap from the gossan\'s pyrite (pH 3) to the reducing depth: '+e.toFixed(3)+' V (0.5-0.9)',e>.5&&e<.9,e<.1);
 ok('the self-potential over the top: '+s0.toFixed(3)+' V (the field\'s -0.1 to -0.6 V), negative',s0<-.1&&s0>-.6,s0>0);
 ok('...and 300 m off it '+s300.toFixed(3)+' V: a tenth of the peak or less',Math.abs(s300)<=Math.abs(s0)/9.9,Math.abs(s300)>Math.abs(s0)/2);
 ok('no reducing depth (the same Eh top and bottom): no battery, no anomaly',dry===0&&G.sp(0,{ehDeep:G.rest('pyrite',3,G.REF.o2)})===0,dry>0);
 ok('a deeper top gives a broader, not a stronger, anomaly',near(G.sp(0,{depth:80}),s0,1e-12)&&Math.abs(G.sp(300,{depth:80}))>Math.abs(s300),Math.abs(G.sp(300,{depth:80}))<Math.abs(s300));
 ok('GALV_PHYS.niche gates anode, ochre, flood, brine and tidal guilds on pH, water, brine and gossan hat',
  G.niche('anode',{pH:2.2,hat:0,floodDays:0,water:-.2})>.8&&G.niche('ochre',{pH:3.2,hat:0,floodDays:10,water:.15})>.8&&G.niche('brine',{pH:3.5,hat:0,floodDays:40,brine:true})>.7&&G.niche('tidal',{pH:2.4,hat:0,floodDays:15,seep:1})>.8,
  G.niche('anode',{pH:2.2,hat:.6,floodDays:0,water:-.2})>0||G.niche('brine',{pH:3.5,hat:0,floodDays:40,brine:false})>0||G.niche('ochre',{pH:5.5,hat:0,floodDays:0,water:.1})>0);}

// ---- 9. the site record: plain JSON data
{const S=GALV_SITES.strand;ok('the site is the survey\'s (moved nearer Sauropolis, px 780,1576): 2.21 atm, +36 degC, 1,537 mm, the sea at -2,600 m, the Deep\'s floor 100 m under it',S.atm===2.21&&S.temp.mean===36&&S.rain===1537&&S.px[0]===780.2&&S.sea===-2600&&S.deep.floor===S.sea-100,S.deep.floor===S.sea);
 {const D=GALV_SITES.deep;ok('station 2 (the Deep) is the vent\'s own numbers, its shelf straddling the season\'s swing (the bathtub ring), its chimneys 3-12 m',
   D.atm===S.atm&&D.sea===S.sea&&D.deep.floor===D.sea-100&&D.deep.shelf[0]<-G.SEA.amp&&D.deep.shelf[1]>G.SEA.amp&&D.smokers.every(c=>c[2]>=3&&c[2]<=12),D.deep.shelf[1]<G.SEA.amp);
  const Gs=GALV_SITES.gossan,fd=G.floodDays(Gs.table.d0,{amp:Gs.swing});
  ok('station 3 (the Gossan Hills) is the survey\'s at px 780,1569 (2.10 atm, 1,051 mm, +33 degC); the footslope floods '+fd+' days a year, inside what a jar bridges (1-60)',
   Gs.atm===2.10&&Gs.rain===1051&&Gs.temp.mean===33&&fd>0&&fd<=60,fd===0||fd>60||Gs.atm===S.atm);}
 ok('the record is JSON (no functions: Godot reads it)',JSON.stringify(GALV_SITES)===JSON.stringify(JSON.parse(JSON.stringify(GALV_SITES))),false);}

// ---- 10. Full 18-species registry, HV harvest audit, packed 256px textures & 3-station BIO.bake + guardChecks verification
{
 const THREE=require(path.join(ROOT,'kits','ancients','three.min.js'));
 const matJson=JSON.parse(fs.readFileSync(path.join(HERE,'materials.json'),'utf8'));
 const packJson=JSON.parse(fs.readFileSync(path.join(HERE,'tex','pack.json'),'utf8'));
 const EXPECTED_18=[
  'crust','runner','mast','reef','jar',
  'vitriolmat','sphaleriteweb','sulfurchimney',
  'ochreweir','compassvane','copperplume','vitriolhair',
  'cathodetower','ionbladder','greigitesponge','brineshunt',
  'tidevalve','gossanseep'];
 const NEW_FLORA_FAMS=['tarnish','sulfide','sulfur','vitriol','amber','ochre','sponge','valve','brine','weblace','vanefin','plumecard','haircard'];

 // Build an isolated VM context per station running the real core/biome, KDRAWN, KSPACE, pack.json, 45-stage terrain/pH/flood/hat math, 50..70, and BIO.bake!
 function runStation(skey){
  const exclude=skey==='gossan'?new Set(['brine']):new Set();
  const galvPack={};
  for(const [fam,e] of Object.entries(packJson.families)){
   if(exclude.has(fam))continue;
   const f={lib:e.lib,scale:e.scale,metal:e.metal,normalScale:e.normalScale,specular:e.specular==null?.5:e.specular,breakup:e.breakup,tint:e.tint.keep,mean:e.tint.mean,map:'tex/'+e.files.map};
   if(e.cell)f.cell=e.cell;if(e.base)f.base=e.base;
   for(const k of ['stems','rise','plants','anchor','sheet'])if(e[k]!=null)f[k]=e[k];
   galvPack[fam]=f;
  }
  const riftPack={};
  const packs={galvanic:galvPack,rift:riftPack};
  const texCache=new Map();
  const makeTex=(url,flipY)=>{
   const k=url+'|'+(flipY===false?'f':'');
   if(texCache.has(k))return texCache.get(k);
   const t=new THREE.Texture();if(flipY===false)t.flipY=false;
   t.image={src:url,currentSrc:url,width:256,height:256};t.needsUpdate=true;
   texCache.set(k,t);return t;
  };
  const mockGrad=()=>({addColorStop(){}});
  const mockDoc={createElement:tag=>{if(tag!=='canvas')return{};let w=64,h=64;return{get width(){return w;},set width(v){w=v;},get height(){return h;},set height(v){h=v;},
   getContext:()=>({clearRect(){},fillRect(){},strokeRect(){},beginPath(){},closePath(){},moveTo(){},lineTo(){},quadraticCurveTo(){},bezierCurveTo(){},arc(){},ellipse(){},fill(){},stroke(){},clip(){},save(){},restore(){},translate(){},rotate(){},scale(){},setTransform(){},drawImage(){},
    createLinearGradient:mockGrad,createRadialGradient:mockGrad,
    createImageData:(cw,ch)=>({width:cw,height:ch,data:new Uint8ClampedArray(cw*ch*4)}),getImageData:(x,y,cw,ch)=>{const d=new Uint8ClampedArray(cw*ch*4);for(let i=0;i<d.length;i+=4){d[i]=d[i+1]=d[i+2]=185;d[i+3]=i%8===0?255:0;}return{width:cw,height:ch,data:d};},putImageData(){}})};}};

  const ctx={console,Math,THREE,GALV_PHYS,GALV_SITES,document:mockDoc,
   Float32Array,Float64Array,Uint8Array,Uint8ClampedArray,Uint16Array,Uint32Array,Int32Array,Array,Object,Map,Set,WeakMap,Number,String,RegExp,Error,JSON,isFinite,NaN,Infinity};
  ctx.globalThis=ctx;ctx.window=ctx;
  vm.createContext(ctx);
  for(const rel of [
   'core/shader/06-core-khook.js','core/shader/06b-core-kcolor.js',
   'core/rand/08-core-rand.js','core/drawn/10-core-drawn.js','core/space/20-core-space.js',
   'core/tags/50-core-tags.js','core/tags/52-core-tags-vocab.js',
   'core/biome/10-core-head.js','core/biome/20-core-kit.js','core/biome/30-core-foliage.js',
   'core/biome/31b-core-leafset.js','core/biome/31j-core-joint.js','core/biome/32-core-variants.js',
   'core/biome/33-core-fungoid.js','core/biome/33b-core-bamboo.js','core/biome/34-core-impostor.js',
   'core/biome/35-core-anim.js','core/biome/39-core-lean.js','core/biome/40-core-place.js','core/biome/41-core-env.js'])
   vm.runInContext(fs.readFileSync(path.join(ROOT,rel),'utf8')+(rel.endsWith('10-core-head.js')?'\nthis.BIO=BIO;':''),ctx,{filename:rel});

  ctx.KMAT={mode:'lib',packs,imaged:[],packed:(kit,slot)=>(packs[kit]||{})[slot]||null,
   textures:(entry,opt)=>({map:entry.map?makeTex(entry.map,opt&&opt.flipY):null,normalMap:null,roughnessMap:null})};

  // Replicate 45-host-stage.js terrain, water, pH, flood, iron-hat, KDRAWN.grid & KGROUND uniform bindings faithfully
  const SITE=GALV_SITES[skey],DAY=SITE.day,SEA_LEVEL=SITE.sea+GALV_PHYS.level(DAY);
  const {TAU,clamp,lerp,mix,smooth,fbm}=ctx.BIO.fn;
  const TERR={R:SITE.R==null?2600:SITE.R};
  const n2=(x,z,f,sd)=>fbm(x*f,z*f,sd,2)-.5;
  function polyFrame(P){const seg=[];let S=0;for(let k=0;k+1<P.length;k++){const A=P[k],B=P[k+1],dx=B[0]-A[0],dz=B[1]-A[1],L=Math.hypot(dx,dz);seg.push({A,B,ux:dx/L,uz:dz/L,L,s0:S});S+=L;}
   const at=(x,z)=>{let best=null;for(const g of seg){const px=x-g.A[0],pz=z-g.A[1],t=clamp(px*g.ux+pz*g.uz,0,g.L),qx=px-g.ux*t,qz=pz-g.uz*t,d=Math.hypot(qx,qz);
    if(!best||d<best.d)best={d,s:g.s0+t,a:px*g.uz-pz*g.ux};}return best;};
   const point=s=>{s=clamp(s,0,S);for(const g of seg)if(s<=g.s0+g.L+1e-9){const t=s-g.s0;return[g.A[0]+g.ux*t,g.A[1]+g.uz*t];}const g=seg[seg.length-1];return[g.B[0],g.B[1]];};
   return{seg,L:S,at,point};}
  const ST=SITE.strand,HL=SITE.hills,DP=SITE.deep,HILL=SITE.hill||null,TB=SITE.table||null;
  const SWING=SITE.swing==null?GALV_PHYS.SEA.amp:SITE.swing;
  const MOUNDS=SITE.mounds.map((m,i)=>({i,x:m[0],z:m[1],r:m[2],h:m[3]}));
  const SEEPS=(SITE.seeps||[]).map((m,i)=>({i,x:m[0],z:m[1],r:m[2]}));
  const CHIMNEYS=SITE.smokers?SITE.smokers.map((c,i)=>({i,x:c[0],z:c[1],h:c[2],r:c[3]})):null;
  function strandY(x,z){return lerp(ST.y0,ST.y1,(z-ST.z0)/(ST.z1-ST.z0))+.12*n2(x,z,.004,11)+.05*n2(x,z,.03,12)+.06*Math.sin(z*.021+n2(x,z,.002,13)*6)*smooth(-600,400,z);}
  function hillP(z){const H=HILL,u=z-H.zl,b=H.bend,sp=u/b>30?u:b*Math.log(1+Math.exp(u/b));return H.y0-H.g1*(u-sp)-H.g2*sp;}
  function hillY(x,z){const up=smooth(HILL.zl+200,HILL.zl-300,z);return hillP(z)+5*n2(x,z,.0012,21)+1.2*n2(x,z,.006,22)+2.2*up*Math.sin(x*.009+n2(x,z,.002,23)*5)+.1*n2(x,z,.03,24);}
  const BASE_Y=HILL?hillY:strandY;
  const ORE=SITE.ore?(function(){const F=polyFrame(SITE.ore.pts);let sx=0;for(let s=0;s<=F.L;s+=2){if(F.point(s)[1]>=HILL.zl){sx=s;break;}}return Object.assign({},SITE.ore,{F,sx});})():null;
  function ribAt(x,z){if(!ORE)return 0;const q=ORE.F.at(x,z),w=ORE.w*(1+.25*n2(x,z,.01,71));if(q.d>w)return 0;
   const along=smooth(ORE.sx+10,ORE.sx-140,q.s)*smooth(-40,60,q.s),across=Math.pow(clamp(1-(q.d/w)*(q.d/w),0,1),.6);
   return ORE.rib*along*across*(.65+.7*fbm(x*.02,z*.02,7.1,2));}
  const STREAMS=SITE.streams.map((S,i)=>{const F=polyFrame(S.pts),sT=GALV_PHYS.streamAtPH(S,2.8);
   const bed0=s=>{const p=F.point(s),b=BASE_Y(p[0],p[1])-.45;if(!DP||Math.hypot(p[0]-DP.x,p[1]-DP.z)>DP.r*1.05)return b;return Math.min(b,land(p[0],p[1],true)-.45);};
   const T=[];{let s=Math.min(sT,F.L),y=bed0(s)+.3;const W=8.5,inRim=s0=>{if(!DP)return false;const p=F.point(s0);return Math.hypot(p[0]-DP.x,p[1]-DP.z)<DP.r*1.05;},intoDeep=inRim(F.L);
    while(s+20<F.L){const s1=s+18+4*Math.abs(Math.sin(s*.37+i));if(inRim(s1))break;const yy=Math.min(y,bed0(s1)+.32);if(yy<SITE.sea-GALV_PHYS.SEA.amp+.1)break;T.push({s0:s,s1,y:yy,w:W});y=yy-(intoDeep?.03:.12+.06*Math.abs(Math.sin(s*.13+i*2)));s=s1+(intoDeep?0:2.5);}}
   const tread=s=>{for(const t of T)if(s>=t.s0-1.25&&s<=t.s1+1.25)return t;return null;};
   const intoDeep=!!DP&&Math.hypot(F.point(F.L)[0]-DP.x,F.point(F.L)[1]-DP.z)<DP.r*1.05;
   return Object.assign({},S,{i,F,sT,T,tread,bed0,w:6+2*i%3,intoDeep});});
  function land(x,z,noCh){
   let h=BASE_Y(x,z);
   if(HL){const u=ST.z0-z;if(u>-80){const k=smooth(-80,1250,u);h+=HL.h*Math.pow(k,1.35)+18*n2(x,z,.0018,21)*k+5*n2(x,z,.009,22)*k;}}
   if(ORE){h+=ribAt(x,z);const q=ORE.F.at(x,z);if(q.d<ORE.w*1.4)h-=.9*smooth(ORE.sx-30,ORE.sx+60,q.s)*smooth(ORE.w*1.4,ORE.w*.4,q.d);}
   for(const M of MOUNDS){const d=Math.hypot(x-M.x,z-M.z)/(M.r*(1+.18*n2(x,z,.012,30+M.i)));if(d<1.6){const dome=M.h*Math.pow(clamp(1-d*d,0,1),.55),cap=Math.min(dome,M.h*.86+.4*n2(x,z,.05,40+M.i));
     h+=cap+.8*smooth(1.6,1.05,d)*smooth(.95,1.05,d)-.35*smooth(1.25,1.05,d)*smooth(.98,1.08,d);}}
   if(DP){const d=Math.hypot(x-DP.x,z-DP.z)/(DP.r*(1+.06*n2(x,z,.003,51)));
    if(d<1){const u=Math.pow(d,1.6);h=mix(DP.floor+8*n2(x,z,.01,52),SEA_LEVEL-1.5,smooth(0,1,u))-24*smooth(.94,.72,d)*smooth(.25,.7,d);if(d>.9)h=mix(h,strandY(x,z)+DP.rim,smooth(.9,1,d));}
    else h+=DP.rim*smooth(1.45,1.0,d)*(1+.25*n2(x,z,.02,53));
    if(DP.shelf){const k=smooth(.8,.86,d)*smooth(1.0,.97,d);if(k>0)h=mix(h,SITE.sea+lerp(DP.shelf[0],DP.shelf[1],clamp((d-.84)/.14,0,1))+.08*n2(x,z,.03,54),k);}}
   if(!noCh)for(const S of STREAMS){const q=S.F.at(x,z);if(q.d>40||(q.s<=0&&q.d>8))continue;const hw=S.w/2,bed=S.bed0(q.s);
    const gw=S.intoDeep&&Math.hypot(x-DP.x,z-DP.z)<DP.r*1.5?9:0;
    const t=S.tread(q.s);if(t){const rim=t.y+.18;h=mix(Math.min(h,rim+.05*n2(x,z,.2,60)),h,smooth(t.w/2+3+gw,t.w/2+12+gw,q.d));if(q.d<t.w/2)h=t.y-.55;continue;}
    h=mix(Math.min(h,bed),h,smooth(hw+gw,hw+gw+8+4*(HILL?1:smooth(ST.z0,ST.z0-600,z)),q.d));}
   return h;}
  function waterH(x,z){const h=land(x,z);
   if(DP){const d=Math.hypot(x-DP.x,z-DP.z);if(d<DP.r*.96)return SEA_LEVEL;}
   if(SITE.shore!==false&&h<SEA_LEVEL&&z>ST.z0+600)return SEA_LEVEL;
   for(const S of STREAMS){const q=S.F.at(x,z);if(q.d>S.w)continue;const t=S.tread(q.s);if(t&&q.d<t.w/2)return t.y;if(!t&&q.d<S.w/2-.5){const y=S.bed0(q.s)+.3;if(y>SEA_LEVEL)return y;}}
   return -1e9;}
  const terrainH=(x,z)=>land(x,z);
  const FLOOD_T=(function(){const A=SWING,t=[];for(let k=0;k<=Math.round(A*200);k++)t.push(GALV_PHYS.floodDays(-A+k/100,{amp:A}));return y=>y<=-A?365:y>=A?0:t[Math.round((y+A)*100)];})();
  const TABLE_D=z=>{const u=Math.max(0,hillP(z)-hillP(HILL.zl));return TB.d0+TB.rise*u+TB.steep*Math.max(0,u-TB.knee);};
  const DATUM=HILL?(x,z)=>hillY(x,z)-TABLE_D(z):()=>SITE.sea;
  const GROUND0=(x,z)=>land(x,z,true);
  const CUT=HILL?(x,z)=>Math.max(0,GROUND0(x,z)-terrainH(x,z)):()=>0;
  const OVER=(x,y,z)=>y-DATUM(x,z)+CUT(x,z);
  const FLOOD_AT=(x,z)=>FLOOD_T(OVER(x,terrainH(x,z),z));
  function HAT_AT(x,z){if(!ORE)return 0;const q=ORE.F.at(x,z);return smooth(ORE.w*1.15,ORE.w*.85,q.d)*smooth(ORE.sx-15,ORE.sx-45,q.s);}
  function PH_HILL(x,z){let pH=6.5;
   for(const S of STREAMS){const q=S.F.at(x,z);if(q.d<S.w*2.5){const p=GALV_PHYS.stream(Object.assign({},S,{s:q.s})).pH;pH=Math.min(pH,mix(p,6.5,smooth(S.w*.5,S.w*2.5,q.d)));}}
   for(const M of SEEPS){const d=Math.hypot(x-M.x,z-M.z);if(d<120)pH=Math.min(pH,mix(2.0,6.5,smooth(M.r*2,120,d)));}
   if(ORE){const q=ORE.F.at(x,z);if(q.d<ORE.w*4){const below=smooth(ORE.sx-30,ORE.sx+30,q.s);pH=Math.min(pH,mix(mix(ORE.pH+1.2,2.6,below),6.5,smooth(ORE.w*.7,ORE.w*(3-1.5*(1-below)),q.d)));}}
   return pH;}
  function PH_AT(x,z){if(HILL)return PH_HILL(x,z);const hill=smooth(ST.z0+40,ST.z0-160,z),fd=FLOOD_AT(x,z);let pH=mix(mix(3.6,5.6,smooth(40,160,fd)),6.5,hill);
   for(const S of STREAMS){const q=S.F.at(x,z);if(q.d<S.w*2.5){const p=GALV_PHYS.stream(Object.assign({},S,{s:q.s})).pH;pH=Math.min(pH,mix(p,6.5,smooth(S.w*.5,S.w*2.5,q.d)));}}
   for(const M of MOUNDS){const d=Math.hypot(x-M.x,z-M.z);if(d<M.r*3)pH=Math.min(pH,mix(2.1,6.5,smooth(M.r*.9,M.r*3,d)));}
   if(DP){const d=Math.hypot(x-DP.x,z-DP.z);if(d<DP.r*1.4)pH=Math.min(pH,mix(4.2,6.5,smooth(DP.r,DP.r*1.4,d)));}
   return pH;}

  const spine=skey==='strand'?[[0,0],[DP.x,DP.z],[-1500,-300],[1200,-200],[0,-1500],[-800,900],[800,1300]].concat(MOUNDS.map(m=>[m.x,m.z])):
   [[0,0]].concat(DP?[[DP.x,DP.z]].concat(Array.from({length:24},(_,k)=>[DP.x+Math.cos(k/24*TAU)*DP.r*1.04,DP.z+Math.sin(k/24*TAU)*DP.r*1.04])):[],
    MOUNDS.map(m=>[m.x,m.z]),(SITE.smokers||[]).map(c=>[c[0],c[1]]),HL?Array.from({length:9},(_,k)=>[(k-4)*TERR.R*.2,ST.z0-150]):[],ORE?ORE.pts:[],SEEPS.map(m=>[m.x,m.z]),
    ...SITE.streams.map(S=>{const F=polyFrame(S.pts),o=[];for(let s=0;s<=F.L;s+=120)o.push(F.point(s));return o;}));

  const scene=new THREE.Scene(),errs=[];
  const FC=(function(){const N=360,S=TERR.R*2.2,h=new Float32Array(N*N),rock=new Float32Array(N*N),slope=new Float32Array(N*N),upland=new Float32Array(N*N),cs=S/(N-1);
   for(let j=0;j<N;j++)for(let i=0;i<N;i++)h[j*N+i]=terrainH((i/(N-1)-.5)*S,(j/(N-1)-.5)*S);
   for(let j=0;j<N;j++)for(let i=0;i<N;i++){const z=(j/(N-1)-.5)*S,k=j*N+i;
    const hx=h[j*N+Math.min(N-1,i+1)]-h[j*N+Math.max(0,i-1)],hz=h[Math.min(N-1,j+1)*N+i]-h[Math.max(0,j-1)*N+i],sl=clamp(Math.hypot(hx,hz)/(2*cs)*1.6,0,1);
    slope[k]=sl;rock[k]=clamp(Math.max(smooth(.45,.8,sl),smooth(.3,.55,sl)*.45),0,1);upland[k]=HILL?1:smooth(ST.z0,ST.z0-400,z);}
   const at=(arr,x,z)=>{const u=clamp((x/S+.5)*(N-1),0,N-1.001),v=clamp((z/S+.5)*(N-1),0,N-1.001),i=Math.floor(u),j=Math.floor(v),k=j*N+i,fu=u-i,fv=v-j;
    return arr[k]*(1-fu)*(1-fv)+arr[k+1]*fu*(1-fv)+arr[k+N]*(1-fu)*fv+arr[k+N+1]*fu*fv;};
   return{rock,slope,upland,at};})();
  const FIELD={rock:(x,z)=>FC.at(FC.rock,x,z),slope:(x,z)=>FC.at(FC.slope,x,z),upland:(x,z)=>FC.at(FC.upland,x,z)};
  const rootMask=(x,z)=>{const d=terrainH(x,z)-waterH(x,z);if(d<.08)return 0;return d<.4?(d-.08)/.32:1;};

  ctx.BIO.INDEX_ITEMS=true;ctx.BIO.LOD.merge=true;ctx.BIO.LOD.minTris=1500;ctx.BIO.LOD.fade=.15;ctx.BIO.LOD.cull=true;
  ctx.BIO.init({tags:'galvanic',THREE,scene,terrainH,waterH,mask:rootMask,obstacles:CHIMNEYS?CHIMNEYS.map(c=>({x:c.x,z:c.z,r:c.r*1.3})):[],
   ticks:()=>{},seed:4401,origin:spine,center:[0,0],fields:FIELD,register:r=>ctx.BIO.record(r),err:m=>errs.push(m),
   lod:{hero:230,mid:560,far:2400,floor:[160,420]}});

  // Register KDRAWN grid + KGROUND uniforms mesh so BIO.drawnH and BIO.packUnsampled run identically to the browser page
  const GN=140,GS=TERR.R*2.2,gcs=GS/GN,gnx=GN+1,ghh=new Float32Array(gnx*gnx);
  for(let j=0;j<gnx;j++)for(let i=0;i<gnx;i++)ghh[j*gnx+i]=terrainH(-GS/2+i*gcs,-GS/2+j*gcs);
  const drawnSrc=ctx.KDRAWN.grid({x0:-GS/2,z0:-GS/2,dx:gcs,dz:gcs,nx:GN,nz:GN,h:ghh});
  ctx.KDRAWN.add(drawnSrc);
  const DRAWN_H=(x,z)=>{const h=drawnSrc.h(x,z);return h==null?terrainH(x,z):h;};
  const matGround=new THREE.MeshStandardMaterial({color:0xd8d4cc,roughness:.92,metalness:0});
  matGround.uniforms={};
  ['ground.brown_mud_02','ground.rust.terrace','rock.gossan','ground.efflorescence','ground.salt'].forEach((fam,i)=>{
   matGround.uniforms['uKG'+i]={value:makeTex(galvPack[fam].map)};
  });
  const gMesh=new THREE.Mesh(new THREE.PlaneGeometry(10,10),matGround);gMesh.userData.probeSkip=true;scene.add(gMesh);

  // Load Rift kin + Galvanic fragments + 87-host-kin + 88-host-place
  vm.runInContext("BIO.kit('rift');",ctx);
  for(const rf of ['biomes/rift/src/50-biome-rift-species.js','biomes/rift/src/52-biome-rift-library.js','biomes/rift/src/55-biome-rift-trees.js'])
   vm.runInContext(fs.readFileSync(path.join(ROOT,rf),'utf8'),ctx,{filename:rf});
  vm.runInContext("BIO.kit('rift');BIO.kitEnd(RIFT);",ctx);

  for(const gf of ['src/50-galvanic-species.js','src/60-galvanic-place.js','src/70-galvanic.js'])
   vm.runInContext(fs.readFileSync(path.join(HERE,gf),'utf8'),ctx,{filename:gf});

  Object.assign(ctx,{TERR,FIELD,HILL,FLOOD_AT,PH_AT,HAT_AT,OVER,DAY,SWING,SITE,SKEY:skey,STREAMS,MOUNDS,SEEPS,DP,CHIMNEYS,terrainH,DRAWN_H,
   smooth,reseed:ctx.BIO.fn.reseed,REGISTER:r=>ctx.BIO.record(r),
   location:{search:''},URLSearchParams,reportErr:m=>errs.push(m)});
  vm.runInContext(fs.readFileSync(path.join(HERE,'src','87-host-kin.js'),'utf8'),ctx,{filename:'87-host-kin.js'});
  vm.runInContext(fs.readFileSync(path.join(HERE,'src','88-host-place.js'),'utf8'),ctx,{filename:'88-host-place.js'});

  const st=vm.runInContext('STATION_BUILD(1)',ctx);
  const bake=ctx.BIO.bake();
  const guardC=ctx.BIO.guardChecks({ground:DRAWN_H});
  const guardN=ctx.BIO.guardNegatives({ground:DRAWN_H});
  return{skey,ctx,st,bake,errs,guardC,guardN,GALV:ctx.GALV,placed:ctx.GALV.PLACED.slice(),kinTrees:(ctx._kinTrees||[]).slice(),
   scene,PH_AT,HAT_AT,FLOOD_AT,OVER,FLOOD_T,waterH,terrainH,DRAWN_H,HILL};
 }

 const R_STRAND=runStation('strand');
 const R_DEEP=runStation('deep');
 const R_GOSSAN=runStation('gossan');
 const ALL=[R_STRAND,R_DEEP,R_GOSSAN];
 const GV=R_STRAND.GALV;

 // 10a. Species count, keys, disjoint items & HV metadata
 const spKeys=GV.SPECIES.map(s=>s.key);
 const allItems=[];const itemSet=new Set();let dupItems=0;
 GV.SPECIES.forEach(s=>(s.items||[]).forEach(it=>{allItems.push(it);if(itemSet.has(it))dupItems++;itemSet.add(it);}));
 ok('GALV.SPECIES registers all 18 native xeno species across all 5 guilds',
  GV.SPECIES.length===18&&EXPECTED_18.every(k=>spKeys.indexOf(k)>=0),GV.SPECIES.length!==18);
 ok('every species has disjoint gv* items[] and unique GALV.plantOfItem(item) resolution ('+allItems.length+' items, '+dupItems+' duplicates)',
  dupItems===0&&allItems.length>=30&&allItems.every(it=>/^gv/.test(it)&&!!GV.plantOfItem(it)),dupItems>0||GV.plantOfItem('nonexistent')!==null);
 const hvOk=GV.SPECIES.every(s=>{const t=s.tags,h=t&&t.harvest;
  return t&&t.climate==='hypertropic'&&t.aridity==='semiarid'&&t.abyssal===true&&['yes','no','both'].indexOf(t.riparian)>=0&&
   Array.isArray(t.koppen)&&t.koppen.length>=1&&t.alien===true&&t.native===true&&t.energy==='galvanic'&&
   h&&typeof h.wood==='string'&&Array.isArray(h.edible)&&h.edible.length===0&&typeof h.medicinal==='boolean'&&typeof h.note==='string'&&h.note.length>=20;});
 ok('all 18 species carry complete climate/aridity/abyssal/riparian/koppen tags and rich HV harvest metadata',hvOk,!hvOk);

 // 10b. 256px mapOnly materials.json & pack.json verification
 const famsOk=NEW_FLORA_FAMS.every(f=>{const m=matJson.families[f],p=packJson.families[f];return m&&m.size===256&&m.mapOnly===true&&p&&p.files&&p.files.map;});
 ok('all 13 flora surface and card families in materials.json are size 256, mapOnly: true, and packed in tex/pack.json',famsOk,!famsOk);

 // 10c. Zero emissive / zero bioluminescence across all 3 stations
 const countEmissive=list=>{let c=0;list.forEach(m=>{if(m&&m.emissive&&(m.emissive.r+m.emissive.g+m.emissive.b>.003||m.emissiveMap||(m.emissiveIntensity>0&&m.emissive.getHex()>0)))c++;});return c;};
 const sceneMats=R0=>{const out=[];R0.scene.traverse(o=>{if(o.isMesh&&o.material)(Array.isArray(o.material)?o.material:[o.material]).forEach(m=>out.push(m));});return out;};
 ok('strictly ZERO emissive / bioluminescent materials across strand, deep and gossan',
  ALL.every(R0=>countEmissive(sceneMats(R0))===0),countEmissive([{emissive:new THREE.Color(0x204020),emissiveIntensity:1}])===0);

 // 10d. GALV.canopyH stature contract
 ok('GALV.canopyH obeys <= 3.2 m electro-trophic ceiling and returns 0 on leached gossan caps or neutral soil',
  GV.canopyH(0,0)===1&&GV.canopyH(0,0,{pH:2.4,hat:0,brine:true})<=3.2&&GV.canopyH(0,0,{pH:2.4,hat:.8})===0&&GV.canopyH(0,0,{pH:5.8,hat:0})===0,
  GV.canopyH(0,0,{pH:2.4,hat:.8})>0);

 // 10e. Core BIO.guardChecks & BIO.guardNegatives (cardFaults, cardMute, sootItems, packUnsampled, attachAudit) across all 3 stations
 for(const R0 of ALL){
  const badGuard=R0.guardC.filter(c=>!c.ok);
  const badNeg=R0.guardN.filter(c=>!c.failed);
  if(badGuard.length)console.log('  guard fail on '+R0.skey+':',badGuard);
  if(badNeg.length)console.log('  guard neg fail on '+R0.skey+':',badNeg);
  ok(R0.skey+': 0 runtime errors, 0 BIO.guardChecks failures (0 soot, 0 packUnsampled, 0 floating cards, 0 cardMute), and all guardNegatives fail as required',
   R0.errs.length===0&&badGuard.length===0&&badNeg.length===0&&R0.ctx.BIO.lodMeshes.length>0,
   R0.ctx.BIO.sootItems({meshes:[Object.assign(new THREE.Mesh(new THREE.PlaneGeometry(1,1),new THREE.MeshLambertMaterial({color:0x101012})),{})]}).length>99);}

 // 10f. Positive multi-station placement, stature <= 3.2 m, acid boundary & dry leached gossan-cap exclusion
 const strandAll18=EXPECTED_18.every(k=>R_STRAND.st[k]>0);
 const deepAll18=EXPECTED_18.every(k=>R_DEEP.st[k]>0);
 const gossanWant=EXPECTED_18.filter(k=>k!=='cathodetower'&&k!=='brineshunt');
 const gossan16=gossanWant.every(k=>R_GOSSAN.st[k]>0)&&R_GOSSAN.st.cathodetower===0&&R_GOSSAN.st.brineshunt===0;
 if(!strandAll18)console.log('  strand missing:',EXPECTED_18.filter(k=>!(R_STRAND.st[k]>0)));
 if(!deepAll18)console.log('  deep missing:',EXPECTED_18.filter(k=>!(R_DEEP.st[k]>0)));
 if(!gossan16)console.log('  gossan counts:',gossanWant.filter(k=>!(R_GOSSAN.st[k]>0)),R_GOSSAN.st.cathodetower,R_GOSSAN.st.brineshunt);
 ok('strand and deep place all 18 native species; upland gossan places all 16 non-brine species and excludes marine brine towers/shunts',
  strandAll18&&deepAll18&&gossan16,!gossan16||(R_GOSSAN.st.cathodetower>0));

 // Check every baked biome:gv* instance across all 3 stations for pH < 5.4 and HAT_AT === 0 on gossan
 const checkStationInstances=R0=>{
  let gvCount=0,badAcid=0,badHat=0;
  const m4=new THREE.Matrix4(),p=new THREE.Vector3(),q=new THREE.Quaternion(),sc=new THREE.Vector3();
  R0.scene.traverse(M=>{
   if(!M.isInstancedMesh||!M.userData.biome||!/^biome:gv/.test(M.name))return;
   for(let i=0;i<M.count;i++){M.getMatrixAt(i,m4);m4.decompose(p,q,sc);gvCount++;
    if(R0.PH_AT(p.x,p.z)>=5.4)badAcid++;
    if(R0.HAT_AT(p.x,p.z)>.5)badHat++;}});
  const badKin=R0.kinTrees.filter(k=>R0.PH_AT(k[0],k[1])<5.5).length;
  const badTall=R0.placed.filter(r=>!(r[6]>0&&r[6]<=3.2)).length;
  const lifeTris=(R0.ctx.BIO.stats['galvanic/strand']||{}).tris||0;
  return{gvCount,badAcid,badHat,badKin,badTall,kinCount:R0.kinTrees.length,lifeTris};
 };
 const CS=checkStationInstances(R_STRAND),CD=checkStationInstances(R_DEEP),CG=checkStationInstances(R_GOSSAN);
 const acidOk=[CS,CD,CG].every(c=>c.gvCount>1000&&c.badAcid===0&&c.badKin===0)&&(CS.kinCount+CD.kinCount+CG.kinCount)>0;
 if(!acidOk)console.log('  acid/kin stats:',{CS,CD,CG});
 ok('every baked gv* instance across strand ('+CS.gvCount+'), deep ('+CD.gvCount+') and gossan ('+CG.gvCount+') stays inside acid ground (pH < 5.4) while Rift kin trees stay past pH 5.5',
  acidOk,
  R_STRAND.PH_AT(0,-2400)<5.4);
 ok('strictly ZERO battery instances on leached dry gossan caps (gossan iron hat: '+CG.badHat+' of '+CG.gvCount+') and gossanseep stays at the wet redox toe',
  CG.badHat===0&&R_GOSSAN.placed.filter(r=>r[0]==='gossanseep').length>0&&
  R_GOSSAN.placed.filter(r=>r[0]==='gossanseep').every(r=>r[3]>=R_GOSSAN.HILL.zl-6&&R_GOSSAN.HAT_AT(r[1],r[3])<.12&&R_GOSSAN.PH_AT(r[1],r[3])<4.0),
  R_GOSSAN.HAT_AT(150,-800)<=.5);
 ok('all placed colonies across all 3 stations obey low/moderate stature <= 3.2 m and stay within the 3M life triangle budget ('+
  [CS,CD,CG].map(c=>(c.lifeTris/1e6).toFixed(2)+'M').join(', ')+')',
  [CS,CD,CG].every(c=>c.badTall===0&&c.lifeTris>0&&c.lifeTris<=3000000),
  [CS,CD,CG].some(c=>c.lifeTris>3000000));
}

console.log((bad?'FAILED ':'OK ')+(n-bad)+' of '+n);
process.exit(bad?1:0);
