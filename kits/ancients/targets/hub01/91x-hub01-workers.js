// Hub 01's worker robots ([draw]): core/charactermodels's machine frame (tools/robot.py: mod_robot_hub, and on the present
// site mod_robot_hub_ruin) on the man's skeleton, drawn where 8aq8's live slots say a robot stands: the docked ones (the
// crawlers' slots) idle, the ones at the works digging at the faces with a pickaxe and hammering at the crusher, loadout
// and fabricator (data/props.json's pickaxe and hammer, the props the MINE and hammer activities hold).
// Each finish is baked in each pose at a few frames of its clip (KCharCrowd, read in place with KCHAR and KCharFigure:
// build.py KCHAR_TARGETS) and drawn as a flip-book: one instanced set a finish, pose and frame, each robot stepping through
// its clip's frames from a phase of its own, so a row of them does not swing as one. The crowd bake clusters on a 5 cm
// grid, which folds the eye slits away, so the slits are baked again on their own at 3 mm and merged in, marked `glow`
// (an attribute the sets' material adds as emissive light: the warm white intact, the cyan in the ruin).
// A slot shows when 8aq8's pose() has it on, so on the present site the machines' economy (91y) decides how many stand.
// The pieces come from the sidecars beside the page (dist/hub01-kchar/<body>__<piece>.js; the anims cut to the three
// clips), loaded after the page is up; until the bakes are done (or if they fail) the crawlers' boxes stand in and the
// workers at the works are not drawn. window._hbBots: {ready, err, sets, shown, tris, ms} for the console and verify.
(function(){const O=window._hbBots={ready:false,err:null,sets:0,shown:0,tris:0,ms:0};
 if(typeof HB_LIVE==='undefined'||typeof HB_KCHAR==='undefined'||typeof KCharFigure==='undefined'||typeof KCharCrowd==='undefined'||!THREE.GLTFLoader){
  O.err='no core/charactermodels on the page';return;}
 const SITES=[0,1].filter(d=>HB_LIVE[d]);if(!SITES.length){O.err='no live robots';return;}
 const D=HB_KCHAR,BODY='mpfb_male',FINISH=['mod_robot_hub','mod_robot_hub_ruin'];
 /* a pose: its clip, the frames baked from it, what the hands hold */
 /* (the clips and props of data/activities.json's QUARRY and CRAFT: a pick at the face, a hammer at the machine) */
 const POSES={idle:{clip:'idle',frames:4,hold:null},dig:{clip:'quarry_pick_face',frames:8,hold:{R:'pickaxe'}},hammer:{clip:'ual_repair',frames:8,hold:{R:'hammer'}}};
 KCharFigure.posture=(D.posture&&D.posture.bodies)||{};KCharFigure.props=Object.assign(KCharFigure.props||{},D.props||{});
 // ---- the pieces, from the sidecars (as Longsong's page loads its people's: settlements/longsong/src/69-ls-figures.js)
 const side={},wait={};
 window.KCHAR_SIDE=function(k,t){side[k]=t;const w=wait[k];delete wait[k];if(w)w.forEach(f=>f[0](t));};
 function text(base){if(side[base]!=null)return Promise.resolve(side[base]);
  return new Promise((ok,no)=>{const first=!wait[base];(wait[base]=wait[base]||[]).push([ok,no]);if(!first)return;
   const s=document.createElement('script');s.src='hub01-kchar/'+base.replace('/','__')+'.js';
   s.onerror=()=>{const w=wait[base];delete wait[base];(w||[]).forEach(f=>f[1](new Error('no piece '+base)));};document.head.appendChild(s);});}
 const b64=s=>{const bin=atob(s),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);return u.buffer;};
 const gunzip=buf=>{const u=new Uint8Array(buf);if(u[0]!==0x1f||u[1]!==0x8b)return Promise.resolve(buf);
  return new Response(new Blob([u]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();};
 const raw=key=>{const base=key.replace(/\.morph$/,''),line=base===key?0:1;
  return text(base).then(t=>{const s=t.split('\n')[line];if(!s)throw new Error(key+': no such line');return gunzip(b64(s));});};
 const cache={};
 function load(key){if(!cache[key])cache[key]=raw(key).then(buf=>new Promise((ok,no)=>new THREE.GLTFLoader().parse(buf,'',ok,no)));return cache[key];}
 load.raw=raw;
 // ---- the material: vertex colours, and the glow attribute added as emissive light (the eye slits)
 const MAT=new THREE.MeshLambertMaterial({vertexColors:true});
 MAT.onBeforeCompile=sh=>{
  sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nattribute float glow;\nvarying float vGlow;')
   .replace('#include <begin_vertex>','#include <begin_vertex>\nvGlow=glow;');
  sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nvarying float vGlow;')
   .replace('#include <emissivemap_fragment>','#include <emissivemap_fragment>\ntotalEmissiveRadiance+=vGlow*vColor*1.6;');};
 MAT.customProgramCacheKey=()=>'hub01-bot-glow';
 /* two baked geometries (position, normal, color, indexed) made one, the second's vertices glowing */
 function merge(a,b){const na=a.attributes.position.count,nb=b?b.attributes.position.count:0,n=na+nb;
  const P=new Float32Array(n*3),N=new Float32Array(n*3),C=new Float32Array(n*3),G=new Float32Array(n);
  P.set(a.attributes.position.array);N.set(a.attributes.normal.array);C.set(a.attributes.color.array);
  if(b){P.set(b.attributes.position.array,na*3);N.set(b.attributes.normal.array,na*3);C.set(b.attributes.color.array,na*3);G.fill(1,na);}
  const ia=a.index.array,ib=b?b.index.array:[],I=new (n>65535?Uint32Array:Uint16Array)(ia.length+ib.length);
  I.set(ia);for(let i=0;i<ib.length;i++)I[ia.length+i]=ib[i]+na;
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('normal',new THREE.BufferAttribute(N,3));
  g.setAttribute('color',new THREE.BufferAttribute(C,3));g.setAttribute('glow',new THREE.BufferAttribute(G,1));g.setIndex(new THREE.BufferAttribute(I,1));
  g.computeBoundingSphere();a.dispose();if(b)b.dispose();return g;}
 const lit=m=>{const t=Array.isArray(m.material)?m.material[0]:m.material;return !!(t&&t.emissive&&(t.emissive.r+t.emissive.g+t.emissive.b)>0.05);};
 const breath=()=>new Promise(ok=>setTimeout(ok,0));
 /* the figure at time t of a clip: the whole of it on the 5 cm grid, then the lit pieces alone at 3 mm */
 /* the man's body under the frame (Human.*: the mod keeps it out of sight on a live figure, but the bake reads every
    vertex, and on the 5 cm grid its skin bled through the plates) is left out: the frame's plates and the prop alone */
 const human=m=>{const t=Array.isArray(m.material)?m.material[0]:m.material;return !!(t&&/^Human\./.test(t.name||''));};
 function bakeFrame(fig,clip,t,cell){const skin=[];
  fig.group.traverse(m=>{if(m.isMesh&&m.visible&&human(m)){skin.push(m);m.visible=false;}});
  const back=()=>skin.forEach(m=>m.visible=true);
  return bakeLit(fig,clip,t,cell).then(r=>{back();return r;},e=>{back();throw e;});}
 function bakeLit(fig,clip,t,cell){
  return KCharCrowd.bake(fig,clip,t,cell).then(body=>{const hid=[];O.from=body.from;
   fig.group.traverse(m=>{if(m.isMesh&&m.visible&&!lit(m)){hid.push(m);m.visible=false;}});
   let eyes=null;try{eyes=KCharCrowd.bake(fig,clip,t,0.003);}catch(e){eyes=Promise.resolve(null);}
   return Promise.resolve(eyes).then(e=>{hid.forEach(m=>m.visible=true);return {geo:merge(body.geo,e&&e.tris?e.geo:null),tris:body.tris+(e?e.tris:0)};},
    e=>{hid.forEach(m=>m.visible=true);throw e;});});}
 // ---- the sets: per site (its finish), pose and frame, room for every slot of that pose
 /* two tiers: the crowd bake's 5 cm grid past NEAR.r metres, a fine one (NEAR.cell) inside it, where the coarse one
    reads as blocks; a robot takes the tier its distance from the camera gives it */
 const NEAR={cell:0.008,r:50},FAR=0.05;
 const want=SITES.map(d=>{const L=HB_LIVE[d],n={};for(const s of L.slots)if(s.pose)n[s.pose]=(n[s.pose]||0)+1;return {d,L,n,sets:{},near:{},dur:{},tris:{},ntris:{}};});
 const kit=D.bodies[BODY].kit;
 const rec=mod=>Object.assign(KCHAR.blank(kit),{mods:[mod]});
 function bakeSite(W){const fig=new KCharFigure(D.bodies[BODY],D.sliders,load),mod=FINISH[W.d?1:0];
  return fig.apply(rec(mod)).then(()=>{let ch=Promise.resolve();
   for(const p in W.n){const P=POSES[p]||POSES.idle,clip=fig.clips[P.clip]?P.clip:'idle',F=P.frames;
    ch=ch.then(()=>fig.hold(P.hold||{})).then(()=>{W.dur[p]=fig.clips[clip]?fig.clips[clip].duration:1;W.sets[p]=[];W.tris[p]=[];W.near[p]=[];W.ntris[p]=[];});
    const mk=(g,S,T)=>{const im=KCharCrowd.set(g.geo,W.n[p],MAT);
     im.userData.lodSkip=true;im.userData.probeSkip=true;im.userData.inspectLabel='a worker robot of Hub 01'+(W.d?' (rusted)':'');
     im.visible=false;W.L.group.add(im);S.push(im);T.push(g.tris);O.sets++;};
    for(let f=0;f<F;f++)ch=ch.then(breath).then(()=>bakeFrame(fig,clip,W.dur[p]*f/F,FAR)).then(g=>mk(g,W.sets[p],W.tris[p]))
     .then(breath).then(()=>bakeFrame(fig,clip,W.dur[p]*f/F,NEAR.cell)).then(g=>{mk(g,W.near[p],W.ntris[p]);O.nearTris=g.tris;});}
   return ch.then(()=>fig.hold({}));});}
 /* each slot's phase in its clip, from its index (a fixed hash: the same robot swings at the same moment on every load) */
 const phase=i=>{let h=(i+1)*2654435761>>>0;h^=h>>>15;h=Math.imul(h,2246822519)>>>0;h^=h>>>13;return (h>>>0)/4294967296;};
 /* ---- the nearest robots as live figures (as Longsong's nearest people: settlements/longsong/src/69-ls-figures.js):
    up to LIVE.max of them within LIVE.r metres, each a KCharFigure in its site's finish, with its textures, its metal
    and its clip played through, not stepped; a figure is dressed once and handed from robot to robot as the eye moves,
    taking up the new one's pose (prop and clip) and its phase in the clip. The baked tiers skip the robots it holds. */
 const LIVE={max:12,r:32,every:400};O.live=0;
 const pool=[];
 const tag=fig=>fig.group.traverse(m=>{m.userData.lodSkip=true;m.userData.probeSkip=true;m.frustumCulled=false;
  m.userData.inspectLabel='a worker robot of Hub 01 (a live figure)';});
 function liveSlot(W){const fig=new KCharFigure(D.bodies[BODY],D.sliders,load),s={W,fig,ready:false,who:-1,pose:null,gen:0,on:false};
  fig.group.visible=false;W.L.group.add(fig.group);pool.push(s);
  fig.apply(rec(FINISH[W.d?1:0])).then(()=>{tag(fig);s.ready=true;},e=>{O.err=String(e&&e.message||e);});return s;}
 function take(s,i){const sl=s.W.L.slots[i],P=POSES[sl.pose]||POSES.idle,g=++s.gen;s.who=i;s.on=false;s.fig.group.visible=false;
  const go=()=>{if(s.gen!==g)return;s.pose=sl.pose;const c=s.fig.clips[P.clip]?P.clip:'idle';s.fig.mixer.stopAllAction();s.fig.action=null;
   Promise.resolve(s.fig.play(c)).then(()=>{if(s.gen!==g)return;const d=s.fig.clips[c]?s.fig.clips[c].duration:1;
    s.fig.update(1e-4);s.fig.update(((performance.now()/1000/d+phase(i))%1)*d/((s.fig.cadence == null ? 1 : s.fig.cadence)));tag(s.fig);s.on=true;});};
  if(s.pose===sl.pose)go();else s.fig.hold(P.hold||{}).then(go,go);}
 const V2=new THREE.Vector3();let lastAssign=-1e9;
 function assign(){const cam=camera.position,near=[];
  want.forEach(W=>{if(!W.ready)return;const M=W.L.group.matrixWorld;
   W.L.slots.forEach((s,i)=>{if(!s.pose||!s.on)return;const d=V2.set(s.at[0],Math.max(0,W.L.H(s.at[0],s.at[1]))+1,s.at[1]).applyMatrix4(M).distanceTo(cam);
    if(d<LIVE.r)near.push([d,W,i]);});});
  near.sort((a,b)=>a[0]-b[0]);const keep=near.slice(0,LIVE.max),key=(W,i)=>W.d+':'+i,wantK=new Set(keep.map(x=>key(x[1],x[2])));
  for(const s of pool)if(s.who>=0&&!wantK.has(key(s.W,s.who))){s.who=-1;s.on=false;s.gen++;s.fig.group.visible=false;}
  const held=new Set(pool.filter(s=>s.who>=0).map(s=>key(s.W,s.who)));
  /* new figures are dressed two at a time (an apply is a few hundred ms of the main thread) */
  for(const [,W,i] of keep){if(held.has(key(W,i)))continue;let s=pool.find(q=>q.W===W&&q.who<0&&q.ready);
   if(!s){if(pool.filter(q=>!q.ready).length<2&&pool.filter(q=>q.W===W).length<LIVE.max)liveSlot(W);continue;}take(s,i);}}
 function liveStep(dt){const now=performance.now();if(now-lastAssign>LIVE.every){lastAssign=now;assign();}let n=0;
  for(const s of pool){if(s.who<0||!s.on)continue;const sl=s.W.L.slots[s.who];
   if(!sl.on||sl.pose!==s.pose){s.who=-1;s.on=false;s.gen++;s.fig.group.visible=false;continue;}
   s.fig.group.visible=true;s.fig.group.position.set(sl.at[0],Math.max(0,s.W.L.H(sl.at[0],sl.at[1])),sl.at[1]);s.fig.group.rotation.y=sl.at[2];
   s.fig.update(dt);n++;}
  O.live=n;}
 const V=new THREE.Vector3(),R2=NEAR.r*NEAR.r;
 function place(){const now=performance.now()/1000,cam=camera.position;let shown=0,tris=0,near=0;
  want.forEach(W=>{if(!W.ready)return;const use={},nuse={},M=W.L.group.matrixWorld,lv=new Set(pool.filter(s=>s.W===W&&s.who>=0&&s.on).map(s=>s.who));
   W.L.slots.forEach((s,i)=>{if(!s.pose||!s.on||!W.sets[s.pose]||lv.has(i))return;const y=Math.max(0,W.L.H(s.at[0],s.at[1]));
    const n=V.set(s.at[0],y+1,s.at[1]).applyMatrix4(M).distanceToSquared(cam)<R2,S=(n?W.near:W.sets)[s.pose],F=S.length,
     f=Math.floor((now/W.dur[s.pose]+phase(i))*F)%F,U=n?nuse:use,u=U[s.pose]=U[s.pose]||new Array(F).fill(0);
    S[f].put(u[f],s.at[0],y,s.at[1],s.at[2]);u[f]++;});
   const fl=(sets,T,U,isN)=>{for(const p in sets)sets[p].forEach((im,f)=>{const k=U[p]?U[p][f]:0;im.flush(k);im.visible=k>0;shown+=k;tris+=k*T[p][f];if(isN)near+=k;});};
   fl(W.sets,W.tris,use,false);fl(W.near,W.ntris,nuse,true);});
  O.shown=shown;O.tris=tris;O.near=near;}
 /* the page is not ready (window._hostPending, tools/harness.py READY_JS) until the bakes are done or have failed, so
    verify's shots have the robots in them */
 let chain=Promise.resolve();const t0=performance.now();window._hostPending=(window._hostPending||0)+1;
 setTimeout(()=>{want.forEach(W=>{chain=chain.then(()=>bakeSite(W)).then(()=>{W.ready=true;W.L.figures(true);place();})
   .catch(e=>{O.err=String(e&&e.message||e);console.warn('Hub 01 workers: '+O.err);});});
  chain.then(()=>{O.ready=want.every(W=>W.ready);O.ms=Math.round(performance.now()-t0-1200);window._hostPending--;});},1200);
 let tPrev=performance.now();
 TICKS.push(dt=>{const t=performance.now();if(!(dt>0))dt=Math.min(0.1,(t-tPrev)/1000);tPrev=t;
  if(O.ready)liveStep(Math.min(dt,0.1));place();});})();
