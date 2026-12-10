// Hub 02's and the Ancient Mines' dead worker robots ([draw]): core/charactermodels's machine frame (tools/robot.py,
// mod_robot_hub_ruin) on the man's skeleton, lying where the fire caught it: at the works of the burnt mine nodes
// (8aq8: the workers' places, out.dead) and round the hub (8aq-hub01.js: on the ring road, in the concentrator's yard,
// on the pit floor). Four ways of lying, each the held end of a clip (dead; the last frames of die, ual_death and
// knock_down), baked once a tier (KCharCrowd, as targets/hub01/91x bakes the live poses) and drawn as instanced sets in a
// charred finish: the vertex colours darkened, no eye glow (nothing runs). Each robot takes a way of lying from a fixed
// hash of its index and its tier from its distance (fine inside NEAR.r). Until the bakes are done nothing is drawn (8aq8
// leaves the box hulls out when the figures are on the page). window._hbDead: {ready, err, n, sets, shown, near, ms}.
(function(){const O=window._hbDead={ready:false,err:null,n:0,sets:0,shown:0,near:0,ms:0};
 if(typeof HB_SITE==='undefined'||typeof HB_KCHAR==='undefined'||typeof KCharFigure==='undefined'||typeof KCharCrowd==='undefined'||!THREE.GLTFLoader){
  O.err='no core/charactermodels on the page';return;}
 const SITES=Object.keys(HB_SITE).map(k=>HB_SITE[k]).filter(S=>S.bd&&S.dead&&S.dead.length);
 if(!SITES.length){O.err='no dead robots';return;}
 const D=HB_KCHAR,BODY='mpfb_male',FINISH='mod_robot_hub_ruin';
 /* a way of lying: the clip, and where in it (a fraction of its length: the last frame, where it lies; dead starts
    kneeling) */
 const LIE=[['dead',.999],['die',.999],['ual_death',.999],['knock_down',.999]];
 KCharFigure.posture=(D.posture&&D.posture.bodies)||{};KCharFigure.props=Object.assign(KCharFigure.props||{},D.props||{});
 // ---- the pieces, from the sidecars beside the page (dist/hub02-kchar/), as 91x-hub01-workers.js loads them
 const side={},wait={};
 window.KCHAR_SIDE=function(k,t){side[k]=t;const w=wait[k];delete wait[k];if(w)w.forEach(f=>f[0](t));};
 function text(base){if(side[base]!=null)return Promise.resolve(side[base]);
  return new Promise((ok,no)=>{const first=!wait[base];(wait[base]=wait[base]||[]).push([ok,no]);if(!first)return;
   const s=document.createElement('script');s.src='hub02-kchar/'+base.replace('/','__')+'.js';
   s.onerror=()=>{const w=wait[base];delete wait[base];(w||[]).forEach(f=>f[1](new Error('no piece '+base)));};document.head.appendChild(s);});}
 const b64=s=>{const bin=atob(s),u=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u[i]=bin.charCodeAt(i);return u.buffer;};
 const gunzip=buf=>{const u=new Uint8Array(buf);if(u[0]!==0x1f||u[1]!==0x8b)return Promise.resolve(buf);
  return new Response(new Blob([u]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();};
 const raw=key=>{const base=key.replace(/\.morph$/,''),line=base===key?0:1;
  return text(base).then(t=>{const s=t.split('\n')[line];if(!s)throw new Error(key+': no such line');return gunzip(b64(s));});};
 const cache={};
 function load(key){if(!cache[key])cache[key]=raw(key).then(buf=>new Promise((ok,no)=>new THREE.GLTFLoader().parse(buf,'',ok,no)));return cache[key];}
 load.raw=raw;
 // ---- charred: the frame's own colours, taken down to soot (colours are linear here: a dark multiplier)
 const MAT=new THREE.MeshLambertMaterial({vertexColors:true,color:0x2c2622});
 /* the man's body under the frame is left out of the bake (Human.*), as in 91x: the frame's plates alone */
 const human=m=>{const t=Array.isArray(m.material)?m.material[0]:m.material;return !!(t&&/^Human\./.test(t.name||''));};
 function bakeFrame(fig,clip,t,cell){const skin=[];
  fig.group.traverse(m=>{if(m.isMesh&&m.visible&&human(m)){skin.push(m);m.visible=false;}});
  const back=()=>skin.forEach(m=>m.visible=true);
  return KCharCrowd.bake(fig,clip,t,cell).then(r=>{back();return r;},e=>{back();throw e;});}
 const breath=()=>new Promise(ok=>setTimeout(ok,0));
 const hash=i=>{let h=(i+1)*2654435761>>>0;h^=h>>>15;h=Math.imul(h,2246822519)>>>0;h^=h>>>13;return h>>>0;};
 // ---- the robots, in world coordinates: [x, y, z, yaw, way of lying]
 const ALL=[];SITES.forEach(S=>S.dead.forEach(w=>{const i=ALL.length;ALL.push([S.x+w[0],S.Y0+w[1],S.z+w[2],w[3],hash(i)%LIE.length]);}));
 O.n=ALL.length;
 const NEAR={cell:0.01,r:60},FAR=0.05,grp=new THREE.Group();grp.name='hub02-dead-robots';scene.add(grp);
 const cnt=LIE.map((_,k)=>ALL.filter(a=>a[4]===k).length),SETS=[],NSETS=[],LOW=[];
 const mk=(geo,k,into)=>{geo.computeBoundingBox();if(into===SETS)LOW[k]=geo.boundingBox.min.y;   /* sat on the ground by its lowest point */
  const im=KCharCrowd.set(geo,Math.max(1,cnt[k]),MAT);im.userData.lodSkip=true;im.userData.probeSkip=true;
  im.userData.inspectLabel='a worker robot, burnt where it fell';im.visible=false;grp.add(im);into[k]=im;O.sets++;};
 function bakeAll(){const fig=new KCharFigure(D.bodies[BODY],D.sliders,load);
  return fig.apply(Object.assign(KCHAR.blank(D.bodies[BODY].kit),{mods:[FINISH]})).then(()=>{let ch=Promise.resolve();
   LIE.forEach(([clip,f],k)=>{if(!cnt[k])return;
    ch=ch.then(breath).then(()=>{const c=fig.clips[clip]?clip:'dead',t=(fig.clips[c]?fig.clips[c].duration:1)*f;
     return bakeFrame(fig,c,t,FAR).then(g=>mk(g.geo,k,SETS)).then(breath).then(()=>bakeFrame(fig,c,t,NEAR.cell)).then(g=>mk(g.geo,k,NSETS));});});
   return ch;});}
 const V=new THREE.Vector3(),R2=NEAR.r*NEAR.r;
 function place(){const cam=camera.position,u=LIE.map(()=>0),nu=LIE.map(()=>0);let near=0;
  for(const a of ALL){const k=a[4];if(!SETS[k])continue;const n=V.set(a[0],a[1]+.5,a[2]).distanceToSquared(cam)<R2,S=n?NSETS:SETS,U=n?nu:u;
   S[k].put(U[k]++,a[0],a[1]-(LOW[k]||0)-.02,a[2],a[3]);if(n)near++;}
  LIE.forEach((_,k)=>{for(const [S,U] of [[SETS,u],[NSETS,nu]])if(S[k]){S[k].flush(U[k]);S[k].visible=U[k]>0;}});
  O.shown=u.reduce((s,v)=>s+v,0)+nu.reduce((s,v)=>s+v,0);O.near=near;}
 /* the page is not ready (window._hostPending, tools/harness.py READY_JS) until the bakes are done or have failed */
 const t0=performance.now();window._hostPending=(window._hostPending||0)+1;
 setTimeout(()=>{bakeAll().then(()=>{O.ready=true;place();},e=>{O.err=String(e&&e.message||e);console.warn('Hub 02 dead robots: '+O.err);})
  .then(()=>{O.ms=Math.round(performance.now()-t0-800);window._hostPending--;});},800);
 let last=-1e9;
 TICKS.push(()=>{const t=performance.now();if(O.ready&&t-last>500){last=t;place();}});})();
