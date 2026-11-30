// ================================================================= HOST — stage
// the ground's detail and crack layers from the material library (materials.json groundDetail, groundCrack) when this page
// carries the kit's pack; otherwise the procedural ones, which are painted either way (the random stream is unchanged)
function hostGroundLib(n,fb){const L=(typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed)?KMAT.packed('greenstep',n):null;if(!L)return fb;
 const c=hostGroundLib.c||(hostGroundLib.c={});return c[n]||(c[n]=KMAT.textures(L,{aniso:8}).map);}
// The ideal-type host for GREENSTEP (riftrim's stage, 2026-11-09): everything a world provides that a biome does not. Renderer, lights, haze,
// the climate fields the kit asks for (cached from the land's), the water, the painted ground, the tick list, the error
// panel. THE LAND (the ground, its features and its fields) is a station's own (stations/<name>/44w-host-land.js, PLAN.md section 6),
// built by 44v's stepLand(). A real world (openworld/isle-demo) replaces
// this whole section with its own; the kit's fragments never read anything from it except through BIO.host.
const ERRS=document.getElementById('errs');
function reportErr(m){ERRS.style.display='block';ERRS.textContent+=m+'\n';}
window.onerror=(m,s,l,c,e)=>reportErr((e&&e.stack)||(m+' @'+l+':'+c));
window.addEventListener('unhandledrejection',e=>reportErr('promise: '+(e.reason&&e.reason.stack||e.reason)));
const TICKS=[];
function tick(fn){TICKS.push(fn);}
const REG=[];function REGISTER(o){REG.push(o);BIO.record(o);}   // BIO.record: the volume as a core/tags record too (core/biome/20-core-kit.js)
function regHas(r,x,y,z){const dx=x-r.x,dz=z-r.z;return dx*dx+dz*dz<=r.r*r.r&&y>=(r.y||0)-2&&y<=(r.y||0)+r.h+5;}

const renderer=new THREE.WebGLRenderer({antialias:true});renderer.setPixelRatio(Math.min(devicePixelRatio,1.5));renderer.setSize(innerWidth,innerHeight);
/* the draw-call and vertex set (BACKPORT.md section 1; nhighlands' lines): welded items, one mesh a chunk, the cross-fade, chunks off screen dropped; ?index=0 ?lodmerge=0 ?lodfade=0 ?lodcull=0 */
{const q=new URLSearchParams(location.search);BIO.INDEX_ITEMS=q.get('index')!=='0';
 BIO.LOD.merge=q.get('lodmerge')!=='0';BIO.LOD.minTris=1500;BIO.LOD.fade=BIO.LOD.merge&&q.get('lodfade')!=='0'?.15:0;
 BIO.LOD.cull=BIO.LOD.fade>0&&q.get('lodcull')!=='0';}
renderer.outputEncoding=THREE.sRGBEncoding;renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=1.0;document.body.appendChild(renderer.domElement);
const scene=new THREE.Scene();const HAZE=new THREE.Color(0xd4c8b8);scene.fog=new THREE.FogExp2(HAZE.getHex(),.00011);
const camera=new THREE.PerspectiveCamera(50,innerWidth/innerHeight,1,16000);
scene.add(new THREE.HemisphereLight(0xc4d2e6,0x6a5040,.6));
const sun=new THREE.DirectionalLight(0xfff2dc,1.55);sun.position.set(-1000,1150,-560);scene.add(sun);
const fill=new THREE.DirectionalLight(0xd8c0a8,.22);fill.position.set(900,300,900);scene.add(fill);

// ---------------------------------------------------------------- the climate fields, cached (the land's fieldsAt: these are a grid of them)
const FNAMES=['wet','flow','upland','canyon','rim','rock','dune','oasis','slope','abyss','salt','cold','geo','barren','strata','crack','snow','pave','polyg','talus','wash','char','fog','farm','ice','site'];   /* site: Tallwalls' promontory (kept clear of flora: the settlement build's ground) */
const FC=(function(){const N=420,S=TERR.R*2.2,a={};FNAMES.forEach(n=>a[n]=new Float32Array(N*N));a.h=new Float32Array(N*N);
 // the bed under each cell, as the strata shader draws it (S.surface: the wash down a gentle slope, the loose cover in the bed's colour): the painter's colour
 const SF=STRATA.surface?{r:new Float32Array(N*N),g:new Float32Array(N*N),b:new Float32Array(N*N)}:null;
 const cs=S/(N-1);
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){a.h[j*N+i]=terrainH((i/(N-1)-.5)*S,(j/(N-1)-.5)*S);}
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){const x=(i/(N-1)-.5)*S,z=(j/(N-1)-.5)*S,k=j*N+i;
  const hx=a.h[j*N+Math.min(N-1,i+1)]-a.h[j*N+Math.max(0,i-1)],hz=a.h[Math.min(N-1,j+1)*N+i]-a.h[Math.max(0,j-1)*N+i],slope=clamp(Math.hypot(hx,hz)/(2*cs)*1.6,0,1);
  const F=fieldsAt(x,z,a.h[k],slope);FNAMES.forEach(n=>a[n][k]=F[n]||0);
  if(SF&&F.strata>.02){const ny=1/Math.sqrt(1+(hx*hx+hz*hz)/(4*cs*cs)),o=STRATA.surface(x,a.h[k],z,ny);SF.r[k]=o.cover[0];SF.g[k]=o.cover[1];SF.b[k]=o.cover[2];}}
 const L={x:NaN,z:NaN,k:0,fu:0,fv:0};
 const at=(arr,x,z)=>{if(x!==L.x||z!==L.z){const u=clamp((x/S+.5)*(N-1),0,N-1.001),v=clamp((z/S+.5)*(N-1),0,N-1.001),i=Math.floor(u),j=Math.floor(v);L.x=x;L.z=z;L.k=j*N+i;L.fu=u-i;L.fv=v-j;}
  const k=L.k,fu=L.fu,fv=L.fv;return arr[k]*(1-fu)*(1-fv)+arr[k+1]*fu*(1-fv)+arr[k+N]*(1-fu)*fv+arr[k+N+1]*fu*fv;};
 return{N,S,a,at,SF};})();
const FIELD={};FNAMES.forEach(n=>FIELD[n]=(x,z)=>FC.at(FC.a[n],x,z));

// ---------------------------------------------------------------- the host binding
const OBSTACLES=[];
// THE MASK: the core's default (nothing rooted where the water is over the ground, a ramp over the first .7 m: a host's own mask replaces it, so it is
// written out here) and nothing on a rock body (KSTACKS: a dome, a tor) or within a metre and a half of its foot
/* and nothing on Tallwalls' promontory (the site field: the settlement build's ground, PLAN.md "Decided at the build") */
/* and nothing in a cavern's opening (a skylight, a tube's portal: STATION.hole, the station's KCAVERN wells with a margin past their rim; or STATION.noRoot,
   where a station says more finely: station 5's bridges' decks are rock and grow, their arches' mouths do not) */
const ROCK_MASK=(x,z)=>{const d=terrainH(x,z)-waterH(x,z);let w=d<.15?0:d<.7?(d-.15)/.55:1;w*=1-smooth(.35,.7,FIELD.site(x,z));if(w>0&&(STATION.noRoot?STATION.noRoot(x,z):STATION.hole&&STATION.hole(x,z,6)))return 0;if(w<=0||!ROCK.length)return w;const f=KSTACKS.foot(ROCK,x,z);return f&&f.d<1.5?0:w;};
BIO.init({tags:'greenstep',THREE:THREE,scene:scene,terrainH:terrainH,waterH:waterH,mask:ROCK_MASK,
 obstacles:OBSTACLES,ticks:tick,seed:13,origin:SPINE,center:[0,0],fields:FIELD,register:REGISTER,err:reportErr,
 lod:{hero:LAND.lod&&LAND.lod.hero!=null?LAND.lod.hero:400,mid:1000,far:2600,floor:[360,880]},
 windows:{water:[-TERR.R,-TERR.R,TERR.R,TERR.R]}});
BIO.setSun([-1000,1150,-560]);

// ---------------------------------------------------------------- the ground
// One mesh, painted by zone from the field cache. The bedded rock (the badland mounds, the escarpment, the canyon's walls) carries the
// core's strata shader (KSTRATA, 44w); the painter takes the same beds' colours (FC.SF) where the strata field shows them.
const TEX_GROUND=BIO.canvasTex(1536,1536,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;const S=TERR.R*2.2;
 const c=new THREE.Color(),t=new THREE.Color(),K=hx=>new THREE.Color(hx);
 // Greenstep's palette (PLAN.md section 3): the lower benches' wet green (Cfa), the forest floor's dark litter, the cloud bench's moss, the
 // weathered titanium basalt of the risers (near black, the strata shader's own beds where they show), the red-brown andisol where the ground
 // is bare (paths, the promontory's trodden top), the paddies' bright green (the farm field)
 const P={low:K(0x4e7a2e),low2:K(0x5e8a36),for:K(0x34402a),for2:K(0x403a26),moss:K(0x4a6a2a),moss2:K(0x5e7a30),rock:K(0x3a3a3c),rock2:K(0x2e2c2e),soil:K(0x6a3e2a),soil2:K(0x7a4a32)};
 const DAMP=K(0x2e3426),SILT=K(0x5a5448),FIELD1=K(0x7aa83a),FIELD2=K(0x5e8a2e),FIELD3=K(0x8ab04a),bed=new THREE.Color();
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;const wx=(x/w-.5)*S,wz=(y/h-.5)*S;
  const n=fbm(x/24,y/24,.3,2)-.5,n2=(BIO.fn.h3(x,y,3)-.5);
  const wet=FC.at(FC.a.wet,wx,wz),flow=FC.at(FC.a.flow,wx,wz),rock=FC.at(FC.a.rock,wx,wz),cold=FC.at(FC.a.cold,wx,wz),sl=FC.at(FC.a.slope,wx,wz),
   str=FC.at(FC.a.strata,wx,wz),tal=FC.at(FC.a.talus,wx,wz),fog=FC.at(FC.a.fog,wx,wz),farm=FC.at(FC.a.farm,wx,wz),site=FC.at(FC.a.site,wx,wz);
  // the open benches' green, the forest floor under the canopy (where the wet ground is not a bank), the cloud bench's moss by the fog
  c.copy(P.low).lerp(P.low2,clamp(.5+n*1.8,0,1));
  t.copy(P.for).lerp(P.for2,clamp(.5+n*1.6,0,1));c.lerp(t,smooth(.45,.75,fbm(wx*.0016,wz*.0016,617,2))*.7);
  t.copy(P.moss).lerp(P.moss2,clamp(.5+n*2,0,1));c.lerp(t,smooth(.2,.7,fog)*.75);
  // the Free Giants' paddies on Terrace II (the farm field: strips by the field noise); Tallwalls' trodden promontory, red-brown andisol
  if(farm>0){const s2=fbm(wx*.004,wz*.02,151,1);t.copy(s2<.45?FIELD1:s2<.6?FIELD2:FIELD3);c.lerp(t,farm*.85);}
  if(site>0){t.copy(P.soil).lerp(P.low,clamp(.45+n*2,0,1));c.lerp(t,site*.7*smooth(.42,.6,fbm(wx*.012,wz*.012,618,2)));}   /* trodden patches on the promontory's grass, not a bare disc */
  // bare basalt and the strata's beds where they show; the talus at the risers' feet
  t.copy(P.rock).lerp(P.rock2,clamp(.5+n*1.6,0,1));c.lerp(t,smooth(.35,.75,rock)*.85);
  if(FC.SF){bed.setRGB(FC.at(FC.SF.r,wx,wz),FC.at(FC.SF.g,wx,wz),FC.at(FC.SF.b,wx,wz));c.lerp(bed,smooth(.2,.6,str)*.75);}
  t.copy(P.rock2).lerp(SILT,clamp(.5+n2*1.2,0,1));c.lerp(t,tal*.6);
  // the water's banks darker; the bare soil on the steeper green slopes (a slip, a path)
  c.lerp(DAMP,smooth(.6,.95,flow)*.55);
  t.copy(P.soil).lerp(P.soil2,clamp(.5+n*2,0,1));c.lerp(t,smooth(.5,.72,sl)*(1-smooth(.3,.6,rock))*(1-tal)*.2);
  const k=1+n*.10+n2*.05;
  d[i]=clamp(c.r*255*k,0,255);d[i+1]=clamp(c.g*255*k,0,255);d[i+2]=clamp(c.b*255*k,0,255);d[i+3]=255;}
 g.putImageData(id,0,0);});
const TEX_DETAIL=BIO.canvasTex(256,256,(g,w,h)=>{const id=g.createImageData(w,h),d=id.data;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4,v=232+(fbm(x/9,y/9,5,2)-.5)*36+(BIO.fn.h3(x,y,9)-.5)*24;d[i]=d[i+1]=d[i+2]=clamp(v,0,255);d[i+3]=255;}
 g.putImageData(id,0,0);});
const TEX_CRACK=BIO.canvasTex(256,256,(g,w,h)=>{g.fillStyle='#ffffff';g.fillRect(0,0,w,h);
 g.strokeStyle='rgba(70,60,50,.6)';g.lineCap='round';
 const P=[];for(let i=0;i<18;i++)P.push([rng()*w,rng()*h]);
 for(let i=0;i<P.length;i++)for(let j=i+1;j<P.length;j++){const a=P[i],b=P[j];if(Math.hypot(a[0]-b[0],a[1]-b[1])>w*.38)continue;if(rng()<.45)continue;
  g.lineWidth=rr(1.2,2.6);for(let k=-1;k<=1;k++)for(let m=-1;m<=1;m++){g.beginPath();g.moveTo(a[0]+k*w,a[1]+m*h);g.quadraticCurveTo((a[0]+b[0])/2+rr(-18,18)+k*w,(a[1]+b[1])/2+rr(-18,18)+m*h,b[0]+k*w,b[1]+m*h);g.stroke();}}});
// THE LIBRARY GROUND LAYERS (materials.json ground.*, core/materials/PLAN.md "Eastern badlands") ON KGROUND (43-core-ground.js; BACKPORT.md's ground row,
// the final rebuild 2026-11-02): ten surfaces, hex-tiled, scaled with distance and blended by height over the painted ground; their weights are the
// same zone masks as before (GLW below, one vertex attribute each, normalised), each layer as it was mixed: a keep-0 layer is the painted colour
// times its relief (popcorn clay on the badland mounds, Navajo cross-bedding under the strata on the walls), a keep-1 layer its own colour (the
// sulphur crust, the acid pools' travertine rims). ?kground=0: the old plain mix. Without the pack (?mat=proc, or no tex/) the ground is the paint.
const GQ=new URLSearchParams(location.search),USE_KG=typeof KGROUND!=='undefined'&&GQ.get('kground')!=='0';
/* KGROUND's relief (core/terrain/GROUND.md; the cloud kits' merge, 2026-11-04): the bump from the layers' height (no texture unit) and the ground mesh's
   hollows (KGROUND.cavityMesh), on the MeshStandard ground; ?kgrelief=0 the before-and-after */
const KG_RELIEF=USE_KG&&GQ.get('kgrelief')!=='0';
const GLW=(function(){
 // each layer on a documented mask: the open grass of the benches, the forest's leaf litter, the moss by the fog and the spray, the red andisol
 // on the trodden promontory and the slips, the peat at the wet hollows, lichen on the bare basalt
 const open=F=>(1-F.rock)*(1-F.farm),fogK=F=>smooth(.15,.6,F.fog);
 return[['grass',F=>open(F)*(1-fogK(F)*.7)*(1-F.site*.6)*smooth(.55,.25,F.slope)],                                   /* the benches' lush grass */
  ['leafy',F=>open(F)*smooth(.45,.7,fbm(F.x*.0016,F.z*.0016,617,2))*(1-fogK(F)*.5)],                                  /* the forest floor's litter (the paint's forest noise) */
  ['moss',F=>Math.max(fogK(F),smooth(.6,.9,F.wet)*.6)*(1-F.rock*.5)*(1-F.site)],                                      /* the spray and cloud moss */
  ['redsoil',F=>Math.max(F.site*.75*smooth(.42,.6,fbm(F.x*.012,F.z*.012,618,2)),smooth(.5,.72,F.slope)*(1-smooth(.3,.6,F.rock))*(1-F.talus)*.3)],                              /* the trodden andisol, the slips */
  ['peat',F=>F.flow*smooth(.4,.2,F.slope)*.6],                                                                         /* the wet banks */
  ['lichen',F=>F.rock*smooth(.4,.8,F.slope)*.5]];})();                                                                 /* crusts on the basalt */                                               /* the peat at the bogs' and the tarns' edges */

/* A FRAGMENT SHADER HAS 16 TEXTURE UNITS (the Arc's and WebGL's floor): the ground's paint and grain (2), the strata (5), the horizon (2) and the rain's
   cover map (1: the lying snow reads it) leave 6, and ANGLE on the Arc links 15 at most (16 failed, measured), so a land names the five it shows
   (LAND.groundLayers; the transect drops the pools' travertine rims, the wall and bench patches (redwall and caprock, which only varied the sandstone and
   the clay), the playa (its mud polygons are KGROUND's polygon kind) and the tundra (the tundra station's)); ?kground=0 draws the same five in the old plain mix. The procedural crack canvas went
   too: the playa's mud polygons (KGROUND's polygon kind) and the sulphur crust carry what it drew. Wet ground (R9) adds two more: a land that has it
   (LAND.wet) shows fewer layers (89a) */
const GL_USE=(LAND.groundLayers||['grass','leafy','moss','redsoil','lichen']);
/* SHARED LAYERS (STATION.shareLayers {layer: the layer whose map it reads}, ringisles' way, 2026-11-09): a shared layer keeps no sampler of its own. It
   draws in its host's KGROUND layer: the host's weight takes the shared one's too (normalised with the rest), and where the shared one has the larger
   share (aGS, per vertex) the host's map is recoloured by its luminance to the shared layer's colour (GL_SHARE_COL, linear), as ringisles' wet sand reads
   the sand's map. So the leaf litter (on the grass's map) and the lichen (on the moss's) come back on a ground held at fifteen units (the GPU verify's
   limit, 2026-11-09: ANGLE on the Arc links 15). At most two shared layers (aGS.xy) */
const GL_SHARE=(typeof STATION!=='undefined'&&STATION.shareLayers)||LAND.shareLayers||{};
const GL_SHARE_COL={leafy:0x5e4c30,lichen:0x8a9278};
const GL_SHARED=(function(){if(typeof KMAT==='undefined'||KMAT.mode!=='lib')return[];
 return Object.keys(GL_SHARE).slice(0,2).map((k,si)=>{const host=GL_SHARE[k],e=KMAT.packed('greenstep','ground.'+k),W=GLW.find(l=>l[0]===k);
  if(!e||!W||GL_USE.indexOf(host)<0||GL_USE.indexOf(k)>=0)return null;return{name:k,host,w:W[1],keep:e.tint,slot:si,col:new THREE.Color(GL_SHARE_COL[k]==null?0x808080:GL_SHARE_COL[k]).convertSRGBToLinear()};}).filter(Boolean);})();
const GL=(function(){if(typeof KMAT==='undefined'||KMAT.mode!=='lib')return null;
 const P=n=>KMAT.packed('greenstep','ground.'+n);if(GLW.some(l=>GL_USE.indexOf(l[0])>=0&&!P(l[0])))return null;   /* only the layers this land draws need be packed (a page cut to what it draws: page-packs.json) */
 return GLW.filter(l=>GL_USE.indexOf(l[0])>=0).map(l=>{const e=P(l[0]);return{name:l[0],w:l[1],tex:KMAT.textures(e,{aniso:8}).map,scale:e.scale[0],keep:e.tint,mean:e.mean};});})();
/* Standard under KGROUND (roughness high, as dry ground is): the rain's gloss and the puddles show on it, as they cannot on Lambert; ?kground=0 for the old floor */
/* the grain (uDetail: the library's groundDetail, or the procedural canvas) is decoded from sRGB and normalised by its mean (~.9 sRGB, ~.79
   linear: x1.26), so it keeps riftrim's level and is shaded as a linear map (tools/check_source.py RAWTEX) */
const MAT_GROUND=USE_KG?new THREE.MeshStandardMaterial({map:TEX_GROUND,color:0xa8a29a,roughness:.96,metalness:0}):new THREE.MeshLambertMaterial({map:TEX_GROUND,color:0xa8a29a});
/* A SKYLIGHT'S HOLE (a station's cavern, STATION.SKYHOLES [[x, z, r]]: r the shaft's radius where it meets the ground, less a lip): the ground
   discards an exact circle there, so the cavern's shaft wall meets it and the cavern draws none of the ground round it (86) */
const SKYHOLES=(typeof STATION!=='undefined'&&STATION.SKYHOLES)||[];
MAT_GROUND.onBeforeCompile=sh=>{STRATA.inject(sh);sh.uniforms.uDetail={value:hostGroundLib('groundDetail',TEX_DETAIL)};
 if(SKYHOLES.length){sh.uniforms.uSkyHoles={value:SKYHOLES.map(h=>new THREE.Vector3(h[0],h[1],h[2]))};
  sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nuniform vec3 uSkyHoles['+SKYHOLES.length+'];')
   .replace('#include <clipping_planes_fragment>','#include <clipping_planes_fragment>\nfor(int i=0;i<'+SKYHOLES.length+';i++){if(distance(vGWP.xz,uSkyHoles[i].xy)<uSkyHoles[i].z)discard;}');}
 let lay='';
 // the old plain mix (?kground=0): a custom sampler is not decoded from sRGB for us (as the strata note says): pow 2.2 by hand; a keep-0 layer is
 // its relief, normalised by the pack's mean brightness so the painted colour keeps its level
 if(GL&&!USE_KG){GL.forEach((l,i)=>{sh.uniforms['uGL'+i]={value:l.tex};});
  lay='{vec3 _b=diffuseColor.rgb,_a=vec3(0.0);float _s=0.0;vec2 _p=vGWP.xz;'+GL.map((l,i)=>{const m=Math.pow(l.mean==null?.78:l.mean,2.2).toFixed(4),
    w='vGL'+Math.floor(i/4)+'.'+'xyzw'[i%4];
   return 'if('+w+'>0.003){vec3 t=pow(texture2D(uGL'+i+',_p*'+(1/l.scale).toFixed(4)+').rgb,vec3(2.2));_a+='+w+'*mix(_b*t/'+m+',t,'+l.keep.toFixed(2)+');_s+='+w+';}';}).join('')+
   'diffuseColor.rgb=mix(_b,_a/max(_s,0.001),clamp(_s,0.0,1.0));vGLs=_s;}';}
 sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nvarying vec3 vGWP;attribute float aCrack;attribute float aRock;varying float vCrack;varying float vRock;attribute vec4 aGL0,aGL1,aGL2;varying vec4 vGL0,vGL1,vGL2;attribute vec4 aGM;varying vec4 vGM;attribute float aAO;varying float vAO;attribute vec2 aGS;varying vec2 vGS;')
  .replace('#include <worldpos_vertex>','#include <worldpos_vertex>\nvGWP=(modelMatrix*vec4(transformed,1.0)).xyz;vCrack=aCrack;vRock=aRock;vGL0=aGL0;vGL1=aGL1;vGL2=aGL2;vGM=aGM;vAO=aAO;vGS=aGS;');
 sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nuniform sampler2D uDetail;varying vec3 vGWP;varying float vCrack;varying float vRock;varying vec4 vGL0,vGL1,vGL2;varying vec4 vGM;varying float vAO;varying vec2 vGS;'+
   (GL&&!USE_KG?GL.map((l,i)=>'uniform sampler2D uGL'+i+';').join(''):''))
  .replace('#include <map_fragment>','#include <map_fragment>\n{float vGLs=clamp(dot(vGL0,vec4(1.0))+dot(vGL1,vec4(1.0))+dot(vGL2,vec4(1.0)),0.0,1.0)*'+(GL?'1.0':'0.0')+';vec3 dt=pow(texture2D(uDetail,vGWP.xz*0.165).rgb,vec3(2.2))*1.26;vec3 dt2=pow(texture2D(uDetail,vGWP.xz*0.021+0.37).rgb,vec3(2.2))*1.26;'+
  'vec3 bc=strataColor(vSWP,vSWN);'+
  'diffuseColor.rgb=mix(diffuseColor.rgb,bc*(0.85+0.3*dt.r),vRock*0.88);vec3 _gP=diffuseColor.rgb;'+lay+'\n/*KGROUND*/\n'+
  // the procedural grain and cracks give way where a library layer carries its own; the water's wet band darkens the ground (aGM.z: 89z, WATER.fieldAt's shore)
  'diffuseColor.rgb*=mix(vec3(1.0),dt*dt2*1.12,0.85*(1.0-0.7*vGLs))*(1.0-0.18*vCrack*(1.0-vGLs));diffuseColor.rgb*=mix(vec3(1.0),vec3(0.6,0.58,0.55),vGM.z);diffuseColor.rgb*=vAO;}');};   /* vAO: the ground's own cavity (below) */
// THE LAYERS ON KGROUND, each with its old weight and strength; the row's KINDS on documented masks (THE GROUND'S MASKS, below): DESERT PAVEMENT
// (`clast`, the Outlands' recipe: small varnished stones packed in the reg, ?pave=0), MUD POLYGONS on the playa (`polygon`, pale cracks between
// curled plates, ?polygon=0) and the TALUS's red scree (`clast` in 3D cells, blocks a hand to a metre across)
const KG_Q=GQ,KG_PAVE=KG_Q.get('pave')!=='0',KG_POLY=KG_Q.get('polygon')!=='0';
if(USE_KG)KGROUND.hook(MAT_GROUND,{key:'greenstep-ground'+(KG_PAVE?'p':'')+(KG_POLY?'g':''),at:'/*KGROUND*/',relief:KG_RELIEF?{bump:.075,cavity:.8,mesh:1}:null,layers:(GL?GL.map((l,i)=>{const m=Math.pow(l.mean==null?.78:l.mean,2.2),w='vGL'+Math.floor(i/4)+'.'+'xyzw'[i%4];
  const t0='mix(_gP*'+(1/m).toFixed(4)+',vec3(1.0),'+l.keep.toFixed(2)+')',S=GL_SHARED.filter(q=>q.host===l.name);
  /* a host of a shared layer: its tint turns, by the shared one's share (vGS), to the shared colour times the map's luminance over its mean */
  const tint=S.reduce((acc,q)=>'mix('+acc+',mix(_gP,vec3('+[q.col.r,q.col.g,q.col.b].map(v=>v.toFixed(4)).join(',')+'),'+q.keep.toFixed(2)+')*(kgLum(pow(kgT.rgb,vec3(2.2)))*'+(1/m).toFixed(4)+')/max(pow(kgT.rgb,vec3(2.2)),vec3(0.004)),vGS.'+'xy'[q.slot]+')',t0);
  return KGROUND.layer('greenstep','ground.'+l.name,{w,amt:1,gain:1,tint,name:l.name+(S.length?'+'+S.map(q=>q.name).join('+'):'')});}):[]).concat([
 KG_PAVE?{kind:'clast',w:'vGM.x*(1.0-vRock)',amt:.72,proj:'xz',size:.06,matrix:.24,matrixColor:0xb08a6a,sub:0,fleck:0,jitter:.95,vary:.3,
  palette:[0x2a1e18,0x3e2a20,0x553828,0x1e1814,0x4a3226,0x6a4a34],seed:311,name:'pavement'}:null,
 KG_POLY?{kind:'polygon',w:'vGM.y*(1.0-vRock)',amt:.85,size:3.2,width:.05,edgeTint:'vec3(0.62,0.56,0.5)',warp:.14,seed:312,name:'mud polygons'}:null,
 {kind:'clast',w:'vGM.w',amt:.8,proj:'tri',size:.7,matrix:.12,matrixColor:LAND.talusMatrix==null?0x8a6650:LAND.talusMatrix,sub:.2,fleck:0,jitter:.9,vary:.35,palette:LAND.talusPalette||[0x9a5a44,0xb07058,0x7a4a3a,0xc08a6a,0x8a6a5a],seed:313,name:'talus'}])});
/* THE GROUND MESH: N x N cells of TERR.R*2.2/N metres on terrainH, its zone weights per vertex. THE GROUND'S MASKS (the review's first line: each layer
   on a documented mask, no layer on a bare noise): aGL0..2 the ten library layers' zone weights (GLW above: the strata field, slope, the vents' geo,
   the pools' banks, cold, wet; normalised to sum 1 at most), aCrack the paint's mud cracks, aRock the strata's share (bedded rock showing), and aGM:
   x desert pavement (the land's pave field, and the wadi's floor at .8), y mud polygons (polyg), z the water's wet band (89z: WATER.fieldAt's
   shore, filled after the water is drawn), w the talus (talus) */
const GROUND=(function(){const N=ST_GROUND_N(),S=TERR.R*2.2,cs=S/N,nx=N+1;
 const pos=new Float32Array(nx*nx*3),uv=new Float32Array(nx*nx*2),ck=new Float32Array(nx*nx),rk=new Float32Array(nx*nx),gm=new Float32Array(nx*nx*4);
 const g0=new Float32Array(nx*nx*4),g1=new Float32Array(nx*nx*4),g2=new Float32Array(nx*nx*4),gs=new Float32Array(nx*nx*2),F={};
 const shIdx=GL?GL_SHARED.map(q=>GL.findIndex(l=>l.name===q.host)):[];
 for(let j=0;j<nx;j++)for(let i=0;i<nx;i++){const k=j*nx+i,x=-S/2+i*cs,z=-S/2+j*cs,y=terrainH(x,z);pos[k*3]=x;pos[k*3+1]=y;pos[k*3+2]=z;uv[k*2]=x/S+.5;uv[k*2+1]=.5-z/S;
  FNAMES.forEach(n=>F[n]=FC.at(FC.a[n],x,z));ck[k]=F.crack;rk[k]=F.strata*(1-F.snow);
  gm[k*4]=Math.max(F.pave,F.wash*.8);gm[k*4+1]=F.polyg;gm[k*4+3]=F.talus;
  if(GL){const wl=waterH(x,z);F.under=wl>-1e8&&y<wl?1:0;F.depth=F.under?wl-y:0;F.x=x;F.z=z;
   let s=0;const w=GL.map(l=>{const v=clamp(l.w(F),0,1)*(1-F.char);s+=v;return v;});   /* a burn (a station's char field) keeps its paint: no litter or turf over the ash */
   /* a shared layer's weight joins its host's slot; its share of the two (aGS) turns the host's colour to its own */
   GL_SHARED.forEach((q,si)=>{const v=clamp(q.w(F),0,1)*(1-F.char),hi=shIdx[si];if(hi<0)return;gs[k*2+q.slot]=v/Math.max(1e-4,v+w[hi]);w[hi]+=v;s+=v;});
   const k1=s>1?1/s:1;
   for(let q=0;q<4;q++){g0[k*4+q]=(w[q]||0)*k1;g1[k*4+q]=(w[q+4]||0)*k1;g2[k*4+q]=(w[q+8]||0)*k1;}}}
 const idx=new Uint32Array(N*N*6);let t=0;
 /* a cavern's openings (STATION.hole: a skylight, a tube's portal) are the cavern's to draw: the quads whose centre is within them are left out (the
    station's wells reach past them by their rim, so the cavern's own ground overlaps the cut's edge) */
 const HOLE=typeof STATION!=='undefined'&&STATION.hole?STATION.hole:null;let holes=0;
 for(let j=0;j<N;j++)for(let i=0;i<N;i++){if(HOLE&&HOLE(-S/2+(i+.5)*cs,-S/2+(j+.5)*cs,0)){holes++;continue;}const a=j*nx+i,b=a+nx,c=b+1,d=a+1;idx[t++]=a;idx[t++]=b;idx[t++]=d;idx[t++]=b;idx[t++]=c;idx[t++]=d;}
 window._groundHoles=holes;
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(pos,3));g.setAttribute('uv',new THREE.BufferAttribute(uv,2));
 g.setAttribute('aCrack',new THREE.BufferAttribute(ck,1));g.setAttribute('aRock',new THREE.BufferAttribute(rk,1));g.setAttribute('aGM',new THREE.BufferAttribute(gm,4));
 g.setAttribute('aGS',new THREE.BufferAttribute(gs,2));g.setAttribute('aGL0',new THREE.BufferAttribute(g0,4));g.setAttribute('aGL1',new THREE.BufferAttribute(g1,4));g.setAttribute('aGL2',new THREE.BufferAttribute(g2,4));
 /* THE GROUND'S CAVITY (aAO; the owner, 2026-11-03: the painted badlands "too uniformly bright, looks painted on"): each vertex darkened by how far
    it lies under its neighbours' mean (a gully's floor, a crease under a ledge, the foot of a rib) and lifted a little where it stands over them (a
    rib, a ridge), the bedded rock's steep faces a shade darker than its benches; from the mesh itself, so it follows what is drawn. ?cavity=0 none */
 {const ao=new Float32Array(nx*nx).fill(1);if(GQ.get('cavity')!=='0')for(let j=1;j<N;j++)for(let i=1;i<N;i++){const k=j*nx+i,y=pos[k*3+1];
   const L1=(pos[(k-1)*3+1]+pos[(k+1)*3+1]+pos[(k-nx)*3+1]+pos[(k+nx)*3+1])*.25-y,L2=(pos[(k-nx-1)*3+1]+pos[(k-nx+1)*3+1]+pos[(k+nx-1)*3+1]+pos[(k+nx+1)*3+1])*.25-y,lap=(L1*2+L2)/3;
   const sl=Math.hypot(pos[(k+1)*3+1]-pos[(k-1)*3+1],pos[(k+nx)*3+1]-pos[(k-nx)*3+1])/(2*cs),bed=rk[k];
   ao[k]=clamp(1-clamp(lap/cs*1.6,0,.42)*(.6+.4*bed)+clamp(-lap/cs*.5,0,.08)-.14*bed*smooth(.35,.85,sl),.5,1.08);}
  g.setAttribute('aAO',new THREE.BufferAttribute(ao,1));}
 g.setIndex(new THREE.BufferAttribute(t<idx.length?idx.subarray(0,t):idx,1));g.computeVertexNormals();const m=new THREE.Mesh(g,MAT_GROUND);if(KG_RELIEF)KGROUND.cavityMesh(m);m.userData.probeSkip=true;m.userData.inspectLabel=LAND.name.replace(' (ideal type)','');scene.add(m);return m;})();
function ST_GROUND_N(){return LAND.groundN==null?560:LAND.groundN;}

// ---------------------------------------------------------------- the rock bodies (KSTACKS, 44w: the plateau's slickrock domes, the tundra's tors)
// One mesh each kind: the domes in the strata's beds (their own shader: the canyon recipe's cross-bedded sandstone), the tors in granite grey by
// the mesh's occlusion. One registered volume per body; the flora keeps off them (BIO.init's mask, above)
(function(){if(!ROCK.length)return;
 const acc={dome:{pos:[],col:[],idx:[]},tor:{pos:[],col:[],idx:[]}},c=new THREE.Color(),GR=[0x8e8a84,0x9a958e,0x7e7a76];
 ROCK.forEach(B=>{const m=KSTACKS.mesh(B,{step:B.kind==='tor'?1.2:4}),A=acc[B.kind==='dome'?'dome':'tor'],n0=A.pos.length/3;
  for(let v=0;v<m.part.length;v++){A.pos.push(m.pos[3*v],m.pos[3*v+1],m.pos[3*v+2]);c.setHex(GR[KRAND.hash(B.seed,m.bed[v],77)%GR.length]).multiplyScalar(.62+.38*m.occ[v]);A.col.push(c.r,c.g,c.b);}
  for(let i=0;i<m.idx.length;i++)A.idx.push(n0+m.idx[i]);
  REGISTER({name:B.name,key:'rock.'+B.kind,x:B.x,z:B.z,y:B.y0,r:B.R,h:B.top-B.y0});});
 const mk=(A,dome)=>{if(!A.idx.length)return null;const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(A.pos,3));
  g.setAttribute('color',new THREE.Float32BufferAttribute(A.col,3));g.setIndex(A.idx);g.computeVertexNormals();
  const mat=new THREE.MeshLambertMaterial({vertexColors:true,color:dome?0xffffff:0xb0aaa2});
  if(dome)mat.onBeforeCompile=sh=>{STRATA.inject(sh);sh.uniforms.uDetail={value:hostGroundLib('groundDetail',TEX_DETAIL)};
   sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nuniform sampler2D uDetail;')
    .replace('#include <color_fragment>','#include <color_fragment>\n{vec3 dt=pow(texture2D(uDetail,vSWP.xz*0.12+vSWP.y*0.07).rgb,vec3(2.2))*1.26;diffuseColor.rgb=strataColor(vSWP,vSWN)*(0.6+0.4*vColor.r/0.62)*(0.86+0.28*dt.r);}');};
  mat.customProgramCacheKey=()=>'gstep-rock-'+(dome?1:0);
  const me=new THREE.Mesh(g,mat);me.userData.host=true;me.userData.rock=true;me.userData.inspectLabel=dome?'A slickrock dome':'A granite tor';scene.add(me);return me;};
 mk(acc.dome,true);mk(acc.tor,false);
 /* an invisible anchor at each body's middle: the probe's registered-volume check finds something inside each one */
 {const A=new THREE.InstancedMesh(new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({visible:false}),ROCK.length),M4=new THREE.Matrix4();
  ROCK.forEach((B,i)=>{M4.makeTranslation(B.x,(B.y0+B.top)/2,B.z);A.setMatrixAt(i,M4);});A.userData.host=true;A.userData.inspectLabel='rock anchors';A.frustumCulled=false;scene.add(A);}})();

// ---------------------------------------------------------------- the water
// core/water records (drawn in 89w-host-water.js): every lake of the land a WATER.still at its own level over its outline (the ground under the
// level shows it), each river a WATER.flow from the land's RIVERS_SPEC (the Clodosriba and the Western Rille's stream), each fall a WATER.fall.
// BIO.waterH is the land's waterH.
const RIVERS=RIVERS_SPEC.map(R=>WATER.flow({name:R.name||'The river',pts:R.pts,width:R.width,speed:R.speed}));
const RIVER=RIVERS[0]||null,RIVER_SPEC=RIVERS_SPEC[0]||null;
const LAKE_STILLS=LAKES.map(L=>WATER.still({name:L.name,level:L.level,poly:L.poly}));
const FALL_RECS=FALLS.map(f=>WATER.fall(Object.assign({fit:true,spread:6,face:terrainH,faceLift:.8,faceN:48},f)));
// the largest still: the mirror's (99: the reflections switch, off at page load)
const BIG_LAKE=LAKES.length?LAKES.reduce((a,b)=>(b.area==null?1:b.area)>(a.area==null?1:a.area)?b:a,LAKES[0]):null;
(function(){LAKES.forEach(L=>{let x0=1e9,z0=1e9,x1=-1e9,z1=-1e9;L.poly.forEach(p=>{x0=Math.min(x0,p[0]);x1=Math.max(x1,p[0]);z0=Math.min(z0,p[1]);z1=Math.max(z1,p[1]);});
 const cx=clamp((x0+x1)/2,-TERR.R,TERR.R),cz=clamp((z0+z1)/2,-TERR.R,TERR.R),r=Math.min(TERR.R,Math.max(x1-x0,z1-z0)/2);L.cx=cx;L.cz=cz;L.r=r;
 if(r<TERR.R*.7)REGISTER({name:L.name,x:cx,z:cz,y:L.level-12,r:r*1.15,h:60});});})();   /* a lake within the page: its basin and shore (a lake larger than the page names itself: the water's inspector label) */
