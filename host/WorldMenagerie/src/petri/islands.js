// ---------- the cultures: an island grown in each dish ----------
// Every dish holds water for its medium and an island in it. The islands are at their own true scale (a palm is
// twenty metres tall), so it is the desk that is the giant: 1 mm of desk is 13.3 m here, and a 90 mm dish is
// 1,200 m across inside. Nothing here comes from Krator's kits: the ground is a polar heightfield per dish, coloured
// per vertex, with fine detail and the water's caustics added in its shader; the water is one small shader that reads
// the depth under it from a byte texture; the plants are instanced shapes, shaded darker underneath.
import {mkRng,makeNoise,smooth,clamp} from '../core/rng.js';

export const DESK_Y=-40,FLOOR=-37.5;   // the desk's top; the dish's floor, its glass 2.5 m thick at this scale
const TAU=Math.PI*2;
const wrap=a=>Math.atan2(Math.sin(a),Math.cos(a));

// THE DISHES: centre, inner radius, wall height, the culture's dryness (0 wettest), its label, and its isles in its own
// frame. An ordinary isle's peak stays under ~0.3 of its radius: steeper and its slopes would be bare rock. An isle's
// kind changes its shape: a volcano is a cone with a crater (and a lava flow, if it has one), a tower is a limestone
// stack with cliffs all round.
export const DISHES=[
 {key:'high',name:'The high isle',mm:150,x:-1350,z:-150,R:950,H:255,dry:null,label:['ISL-01','high isle'],turn:.35,
  text:['A volcanic island long gone quiet: rainforest on its windward east side, savanna and thorn trees in its dry lee to the west.',
        'A village of thatched houses and its canoes on the east beach, an islet to the north-west, a fringing reef all round.'],
  isles:[{x:80,z:40,rx:560,rz:430,a:.3,peak:95},{x:-560,z:460,rx:120,rz:80,a:-.4,peak:12}]},
 {key:'atoll',name:'The atoll',mm:90,x:750,z:-900,R:600,H:200,dry:.15,atoll:{r:380,w:36,pass:.5},label:['ISL-02','atoll'],turn:-.25,
  text:['A ring of reef awash at the surface, four low motu of sand and coconut palms on it, a pass through the ring on the south-east.',
        'Inside, a lagoon of white sand six to nine metres deep with coral heads; outside, the reef falls away to the dish\'s floor.'],
  isles:[{t:-.6,len:300,wid:70},{t:-2.2,len:220,wid:58},{t:2.4,len:170,wid:52},{t:1.15,len:130,wid:44}]},
 {key:'mangrove',name:'The mangrove isle',mm:90,x:900,z:500,R:600,H:200,dry:.2,bay:{x:30,z:235,r:190},label:['ISL-03','mangrove'],turn:.2,
  text:['A crescent of rainforest round a sheltered bay. The bay is mud and shallow water, and the mangroves stand in it on their roots.'],
  isles:[{x:0,z:-30,rx:390,rz:300,a:.15,peak:40}]},
 {key:'cay',name:'The sand cay',mm:60,x:-200,z:1150,R:400,H:200,dry:.3,label:['ISL-04','cay'],turn:-.1,
  text:['A low cay of sand a few metres over the water on its reef, palms and beach scrub on it, and a sandbar beside it.'],
  isles:[{x:-30,z:-10,rx:150,rz:72,a:.35,peak:2.5},{x:150,z:120,rx:70,rz:24,a:-.5,peak:.8}]},
 {key:'dry',name:'The dry isles',mm:100,x:2250,z:-150,R:670,H:200,dry:.8,label:['ISL-05','dry isles'],turn:.3,
  text:['Four islets in the rain shadow of nothing at all: red earth, dry grass, burnt patches and flat-topped thorn trees.'],
  isles:[{x:-200,z:-150,rx:150,rz:110,a:.4,peak:28},{x:180,z:-60,rx:125,rz:90,a:-.3,peak:30},{x:40,z:240,rx:170,rz:80,a:.1,peak:24},{x:-260,z:250,rx:72,rz:50,a:.9,peak:9}]},
 {key:'lidded',name:'The lidded dish',mm:60,x:-450,z:-1450,R:400,H:200,dry:.05,lid:true,label:['ISL-06','jungle, lid on'],turn:.15,
  text:['A dome of jungle under the dish\'s lid, kept wet: every tree on it is rainforest, down to the beach. The lid has fogged on the inside.'],
  isles:[{x:10,z:0,rx:230,rz:200,a:-.2,peak:58}]},
 {key:'volcano',name:'The erupting volcano',mm:105,x:4600,z:-1400,R:700,H:290,dry:.22,volcanic:true,label:['ISL-07','erupting!'],turn:.5,
  text:['A young stratovolcano 240 m high, its crater full of lava and an ash plume going up from it. Grey ash on the upper slopes, black sand on the beaches.',
        'Fresh lava has run down the south-east side to the sea; where it meets the water there is a cloud of steam. Forest is taking the old flows lower down.'],
  isles:[{kind:'volcano',x:-30,z:20,rx:400,rz:360,a:.2,peak:240,crater:{r:.13,depth:40},flow:{a:.55,w:.2}}]},
 {key:'karst',name:'The limestone towers',mm:95,x:-4000,z:-900,R:620,H:200,dry:.08,lagoon:true,label:['ISL-08','karst'],turn:-.4,
  text:['Towers of limestone up to 140 m high standing out of a warm, shallow lagoon, sheer on every side, with jungle clinging to their tops.',
        'Between them, a beach of white sand and water so shallow the floor of the lagoon shows through it.'],
  isles:[{kind:'tower',x:-180,z:-120,rx:85,rz:65,a:.3,peak:120},{kind:'tower',x:60,z:-210,rx:60,rz:50,a:1,peak:95},{kind:'tower',x:210,z:40,rx:95,rz:70,a:-.4,peak:140},
   {kind:'tower',x:-60,z:160,rx:55,rz:45,a:.6,peak:82},{kind:'tower',x:-270,z:190,rx:40,rz:34,a:0,peak:60},{kind:'tower',x:300,z:-230,rx:38,rz:30,a:.2,peak:55},
   {kind:'tower',x:130,z:290,rx:45,rz:40,a:.8,peak:72},{kind:'tower',x:-340,z:-60,rx:30,rz:26,a:0,peak:46},{x:40,z:40,rx:110,rz:34,a:.5,peak:1.4}]},
 {key:'granite',name:'The granite isle',mm:65,x:4000,z:1200,R:430,H:200,dry:.3,boulders:true,label:['ISL-09','granite'],turn:.25,
  text:['An island of old pink granite, weathered into great rounded boulders that lie piled on its beaches and stand out of the shallows.',
        'The sand is pale pink from the granite; palms and scrub grow in the gaps between the stones.'],
  isles:[{x:-20,z:0,rx:220,rz:150,a:.5,peak:55},{x:190,z:-150,rx:50,rz:36,a:0,peak:14}]},
 {key:'tombolo',name:'The twin isles',mm:80,x:-3900,z:900,R:520,H:200,dry:.28,label:['ISL-10','twins + bar'],turn:.05,
  text:['Two hilly islands joined by a tombolo, a bar of sand the waves have built between them, with water on both sides of it.'],
  isles:[{x:-190,z:-40,rx:170,rz:130,a:.2,peak:48},{x:230,z:60,rx:120,rz:95,a:-.3,peak:30},{x:20,z:10,rx:160,rz:30,a:.24,peak:.9}]},
 {key:'newborn',name:'The new island',mm:60,x:2300,z:-1950,R:400,H:200,dry:1,barren:true,noreef:true,volcanic:true,label:['ISL-11','new! day 3'],turn:-.2,
  text:['An island three days old: a cone of black ash and cinder pushed up out of deep water, still steaming. Nothing grows on it yet, and there is no reef.'],
  isles:[{kind:'volcano',x:0,z:0,rx:135,rz:120,a:0,peak:72,crater:{r:.26,depth:18}}]},
 {key:'control',name:'The control',mm:45,x:-2650,z:-2450,R:300,H:200,dry:0,control:true,label:['CONTROL','sea only'],turn:.3,
  text:['The control dish: the same sea as the others, with nothing put in it. Nothing has grown, which is the point of a control.',
        'Someone has put a sailing boat in it anyway.'],
  isles:[]}];
DISHES.forEach((D,i)=>{D.i=i;D.top=DESK_Y+D.H;
 D.isles.forEach(I=>{if(D.atoll){I.x=Math.cos(I.t)*D.atoll.r;I.z=Math.sin(I.t)*D.atoll.r;I.rx=I.len/2;I.rz=I.wid/2;I.a=I.t+Math.PI/2;I.peak=1.6;}});});

// ---------- the ground of one dish (x, z in the dish's own frame) ----------
function ellipse(x,z,I){const c=Math.cos(I.a),s=Math.sin(I.a),dx=x-I.x,dz=z-I.z,u=(dx*c+dz*s)/I.rx,v=(-dx*s+dz*c)/I.rz;return{e:1-(u*u+v*v),r2:u*u+v*v};}
const mix=(a,b,t)=>a+(b-a)*t;
export function makeGround(D,noise){
 const N=noise.fbm;
 // the signed distance to the coast, roughly (m, + inland): an ellipse's inside value times its half minor axis
 function coast(x,z){let best=-1e9,isle=null;
  for(const I of D.isles){const q=ellipse(x,z,I),m=Math.min(I.rx,I.rz),d=q.e>0?q.e*m*.5:(1-Math.sqrt(q.r2))*m;if(d>best){best=d;isle=I;}}
  if(!isle)return{d:-1e4,isle:null};
  const mm=Math.min(isle.rx,isle.rz);best+=(D.atoll?6:isle.kind==='tower'?5:Math.min(16,mm*.3))*(N(x*.004+D.i*7,z*.004)-.5)+Math.min(5,mm*.12)*(N(x*.02,z*.02+D.i)-.5);
  if(D.bay){const b=Math.hypot(x-D.bay.x,z-D.bay.z)/D.bay.r;best-=260*smooth(1.08,.7,b);}
  return{d:best,isle};}
 // where fresh lava has run: a tongue from the crater down to the sea, a little wider at its foot
 function flowAt(x,z,I){if(!I||!I.flow)return 0;const a=Math.atan2(z-I.z,x-I.x),rr=Math.sqrt(ellipse(x,z,I).r2);
  const w=I.flow.w*(.55+.5*rr)*(.75+.5*N(x*.02+3,z*.02));return smooth(w,w*.7,Math.abs(wrap(a-I.flow.a)))*smooth(1.15,1.0,rr)*smooth(I.crater.r*.8,I.crater.r*1.4,rr);}
 function volcano(I,x,z){const q=ellipse(x,z,I),rr=Math.sqrt(q.r2),cr=I.crater.r,rim=Math.pow(1-cr,1.25);
  let p=rr<cr?I.peak*(rim-(I.crater.depth/I.peak)*smooth(cr,cr*.5,rr)):I.peak*Math.pow(Math.max(0,1-rr),1.25);
  const a=Math.atan2(z-I.z,x-I.x);p*=1-.07*(1-Math.abs(Math.sin(a*7+N(x*.01,z*.01)*6)))*smooth(cr,.5,rr);   // gullies
  p+=3*flowAt(x,z,I)*smooth(1,.6,rr);                                                                  // the flow stands proud
  return p;}
 function height(x,z){const r=Math.hypot(x,z);if(r>D.R+4)return FLOOR;
  if(D.control)return FLOOR+3*(N(x*.01,z*.01)-.5);
  const C=coast(x,z),sd=C.d,I=C.isle;let h;
  if(sd>0){h=.4+1.6*smooth(0,25,sd);
   if(I.kind==='volcano')h+=volcano(I,x,z)*smooth(2,30,sd);
   else if(I.kind==='tower'){const rr=Math.sqrt(ellipse(x,z,I).r2);
    h+=I.peak*(.88+.24*N(x*.02,z*.02))*smooth(1,.78,rr+.12*(N(x*.05,z*.05)-.5))+6*(1-rr*rr);}
   else if(I.peak>3){const q=ellipse(x,z,I);let p=I.peak*Math.exp(-2.1*q.r2)*smooth(4,.45*Math.min(I.rx,I.rz),sd);
    const g=1-Math.abs(N(x*.008+2,z*.008-4)*2-1);p-=p*.18*g*g;h+=p;}
   if(I.kind!=='tower')h+=2*(N(x*.01,z*.01)-.5)*smooth(6,40,sd);
   if(D.atoll){const out=r-D.atoll.r;h+=1.1*smooth(0,14,out)*smooth(30,16,out);}}
  else{const d=-sd;
   if(D.atoll){const A=D.atoll,ring=Math.abs(r-A.r)-A.w;
    const crest=-.3+.2*(N(x*.03,z*.03)-.5);
    if(r<A.r-A.w){h=-7+2.5*(N(x*.006,z*.006)-.5)+4.6*smooth(.6,.82,N(x*.03+5,z*.03));h=Math.max(h,mix(-1,h,smooth(0,60,A.r-A.w-r)));}
    else if(ring<0)h=crest;
    else h=mix(crest,FLOOR,smooth(0,190,ring));
    const a=Math.atan2(z,x),pd=Math.abs(wrap(a-A.pass))*A.r;
    if(pd<70&&Math.abs(r-A.r)<A.w+60)h=Math.min(h,mix(-8,h,smooth(40,70,pd)));
    h=Math.min(h,mix(.3,h,smooth(0,12,d)));}
   else if(D.bay&&Math.hypot(x-D.bay.x,z-D.bay.z)<D.bay.r*1.15){h=-1.1-.9*smooth(0,1,Math.hypot(x-D.bay.x,z-D.bay.z)/(D.bay.r*1.15))+.3*(N(x*.02,z*.02)-.5);
    h=mix(h,-.5-2*smooth(80,200,d),smooth(.9,1.15,Math.hypot(x-D.bay.x,z-D.bay.z)/D.bay.r));}
   else if(D.lagoon){h=-.4-2.2*smooth(0,30,d)-1.4*N(x*.008,z*.008)+.8*smooth(.62,.8,N(x*.03+2,z*.03));
    h=mix(h,FLOOR,smooth(D.R-190,D.R-70,r));}
   else if(D.noreef)h=mix(-.6,FLOOR,smooth(0,150,d));
   else{const reef=85,crest=-.3+.2*(N(x*.03,z*.03)-.5);
    h=-.6-4.5*smooth(0,45,d);
    h=mix(h,crest-.25,smooth(reef-30,reef-12,d)*smooth(reef+18,reef+4,d));
    if(d>reef+5)h=mix(crest,FLOOR,smooth(reef+5,reef+200,d));}}
  h=Math.max(h,FLOOR);
  return mix(h,FLOOR,smooth(D.R-70,D.R-10,r));}
 function dryAt(x,z,h){if(D.dry!=null)return clamp(D.dry+.1*(N(x*.002+3,z*.002)-.5),0,1);
  const I=D.isles[0],pk=Math.exp(-Math.pow((x-I.x)/260,2)-Math.pow((z-I.z)/220,2));
  return clamp(.3-.5*(x/600)-.25*pk*smooth(20,80,h)+.1*(N(x*.002+3,z*.002)-.5),0,1);}
 // ground nothing grows on: a new island, fresh lava, the ash high on a volcano
 function bare(x,z,h,I){if(D.barren)return true;if(!I||I.kind!=='volcano')return false;
  return flowAt(x,z,I)>.3||h>I.peak*(.3+.1*(N(x*.01+5,z*.01)-.5));}
 return{coast,height,dryAt,bare,flowAt};}

// ---------- the colours of the ground ----------
const COL={deep:[.16,.27,.3],sand:[.86,.8,.64],wet:[.68,.62,.48],coral:[.78,.55,.5],litter:[.25,.3,.15],green:[.33,.42,.18],
 gold:[.71,.6,.33],red:[.6,.38,.24],burnt:[.16,.14,.12],rock:[.48,.46,.42],mud:[.22,.24,.14],
 black:[.13,.13,.14],ash:[.36,.34,.33],basalt:[.07,.07,.08],lava:[1,.42,.08],lime:[.66,.64,.58],limeDark:[.42,.42,.38],
 pink:[.9,.8,.72],granite:[.66,.54,.5],white:[.93,.9,.82]};
const lerp3=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
function groundColour(G,D,x,z,h,slope,N,out){
 const C=G.coast(x,z),sd=C.d,I=C.isle,dry=G.dryAt(x,z,h);let c;
 const sand=D.volcanic?COL.black:D.boulders?COL.pink:D.lagoon?COL.white:COL.sand,wet=D.volcanic?COL.basalt:D.boulders?lerp3(COL.pink,COL.wet,.5):COL.wet;
 if(h<-.2){const k=smooth(-.2,-12,h);c=lerp3(sand,COL.deep,k);
  if(!D.volcanic&&!D.control&&h>-1.2&&N(x*.05,z*.05)>.55)c=lerp3(c,COL.coral,.5);   // coral on the reef flat
  if(D.bay&&Math.hypot(x-D.bay.x,z-D.bay.z)<D.bay.r)c=lerp3(c,COL.mud,.35);
  if(D.lagoon)c=lerp3(c,COL.lime,.25*N(x*.02,z*.02));}
 else if((sd<22||h<1.4)&&!(I&&I.kind==='tower'&&h>4))c=lerp3(wet,sand,smooth(-.2,.6,h));
 else{const veg=lerp3(COL.litter,COL.green,N(x*.03,z*.03));
  const dryC=dry>.7?lerp3(COL.gold,COL.red,smooth(.7,.85,dry)*N(x*.012+9,z*.012)*1.6):COL.gold;
  c=lerp3(veg,dryC,smooth(.35,.55,dry));
  if(dry>.45&&dry<.95&&N(x*.008+11,z*.008-2)>.68)c=lerp3(c,COL.burnt,.85);     // the savanna's burnt patches
  c=lerp3(c,sand,smooth(30,20,sd)*.6);
  if(D.bay&&Math.hypot(x-D.bay.x,z-D.bay.z)<D.bay.r*1.25)c=lerp3(c,COL.mud,.4);}
 const rock=I&&I.kind==='tower'?lerp3(COL.lime,COL.limeDark,N(x*.04,z*.04+h*.05)):D.boulders?COL.granite:D.volcanic?COL.basalt:COL.rock;
 c=lerp3(c,rock,smooth(.45,.75,slope));
 if(I&&I.kind==='volcano'&&h>-.2){
  if(G.bare(x,z,h,I))c=lerp3(COL.ash,COL.black,.35*N(x*.03,z*.03)+(D.barren?.4:0));
  const f=G.flowAt(x,z,I);if(f>0)c=lerp3(c,COL.basalt,f);
  const rr=Math.sqrt(ellipse(x,z,I).r2);if(rr<I.crater.r*.7&&!D.barren)c=lerp3(c,COL.lava,smooth(I.crater.r*.7,I.crater.r*.4,rr));}
 const v=.9+.2*N(x*.11,z*.11);out[0]=c[0]*v;out[1]=c[1]*v;out[2]=c[2]*v;}

// ---------- the ground mesh: a polar grid; its material adds fine detail and the caustics under the water ----------
export const WATER_U={uT:{value:0},uSun:{value:null},uSky:{value:null},uLight:{value:1}};
function groundMaterial(THREE){const m=new THREE.MeshLambertMaterial({vertexColors:true});
 m.onBeforeCompile=sh=>{sh.uniforms.uT=WATER_U.uT;sh.uniforms.uLight=WATER_U.uLight;
  sh.vertexShader='varying vec3 vWP;\n'+sh.vertexShader.replace('#include <project_vertex>','#include <project_vertex>\nvWP=(modelMatrix*vec4(transformed,1.0)).xyz;');
  sh.fragmentShader=`varying vec3 vWP;uniform float uT,uLight;
float gH(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float gN(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(gH(i),gH(i+vec2(1,0)),f.x),mix(gH(i+vec2(0,1)),gH(i+vec2(1,1)),f.x),f.y);}
float caust(vec2 p,float t){vec2 i=p;float c=1.0;for(int n=0;n<3;n++){float tt=t*(1.0-3.5/float(n+1));i=p+vec2(cos(tt-i.x)+sin(tt+i.y),sin(tt-i.y)+cos(tt+i.x));
 c+=1.0/length(vec2(p.x/(sin(i.x+tt)/0.006),p.y/(cos(i.y+tt)/0.006)));}c/=3.0;c=1.17-pow(c,1.4);return pow(abs(c),8.0);}
`+sh.fragmentShader.replace('#include <dithering_fragment>',`#include <dithering_fragment>
{float dn=gN(vWP.xz*0.4)*0.55+gN(vWP.xz*1.7)*0.3+gN(vWP.xz*6.0)*0.15;gl_FragColor.rgb*=0.84+0.32*dn;
 float dep=-vWP.y;if(dep>0.05){float c=caust(vWP.xz*0.075,uT*0.35);gl_FragColor.rgb+=vec3(0.85,1.0,0.95)*min(c,1.5)*0.3*uLight*exp(-dep*0.13)*smoothstep(0.05,0.8,dep);}}`);};
 m.customProgramCacheKey=()=>'petri-ground';return m;}
function groundMesh(THREE,G,D,N,mat){
 const rings=Math.round(D.R/7),segs=Math.max(160,Math.round(D.R*TAU/14));
 const pos=[],idx=[],tmp=[0,0,0];
 pos.push(0,G.height(0,0),0);
 for(let i=1;i<=rings;i++){const r=(D.R+4)*i/rings;for(let j=0;j<segs;j++){const a=j/segs*TAU,x=Math.cos(a)*r,z=Math.sin(a)*r;pos.push(x,G.height(x,z),z);}}
 const at=(i,j)=>i===0?0:1+(i-1)*segs+(j%segs);
 for(let j=0;j<segs;j++)idx.push(0,at(1,j+1),at(1,j));
 for(let i=1;i<rings;i++)for(let j=0;j<segs;j++){const a=at(i,j),b=at(i,j+1),c=at(i+1,j),d=at(i+1,j+1);idx.push(a,b,c,b,d,c);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setIndex(idx);g.computeVertexNormals();
 const P=g.attributes.position,Nn=g.attributes.normal,C=new Float32Array(P.count*3);
 for(let k=0;k<P.count;k++){const x=P.getX(k),y=P.getY(k),z=P.getZ(k),slope=1-Nn.getY(k);groundColour(G,D,x,z,y,slope*3,N,tmp);C[k*3]=tmp[0];C[k*3+1]=tmp[1];C[k*3+2]=tmp[2];}
 g.setAttribute('color',new THREE.BufferAttribute(C,3));
 const m=new THREE.Mesh(g,mat);m.position.set(D.x,0,D.z);m.receiveShadow=true;m.castShadow=true;return m;}

// ---------- the water: depth from a byte texture, the colour by depth, the lap on the shore, the window's glint ----------
function depthTexture(THREE,G,D,n){const data=new Uint8Array(n*n*4);
 for(let j=0;j<n;j++)for(let i=0;i<n;i++){const x=((i+.5)/n*2-1)*D.R,z=((j+.5)/n*2-1)*D.R,d=clamp(-G.height(x,z),0,40),k=(j*n+i)*4;
  data[k]=Math.round(d/40*255);data[k+1]=Math.round(clamp(d,0,2)/2*255);data[k+2]=0;data[k+3]=255;}
 const t=new THREE.DataTexture(data,n,n,THREE.RGBAFormat);t.magFilter=t.minFilter=THREE.LinearFilter;t.needsUpdate=true;return t;}
function waterMesh(THREE,G,D){
 const n=D.R>800?192:D.R>500?160:128,tex=depthTexture(THREE,G,D,n);
 const mat=new THREE.ShaderMaterial({transparent:true,depthWrite:false,
  uniforms:{uDepth:{value:tex},uR:{value:D.R},uC:{value:new THREE.Vector2(D.x,D.z)},uT:WATER_U.uT,uSun:WATER_U.uSun,uSky:WATER_U.uSky,uLight:WATER_U.uLight,
   uWarm:{value:D.volcanic?1:0}},
  vertexShader:'varying vec3 vW;void main(){vec4 w=modelMatrix*vec4(position,1.0);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}',
  fragmentShader:`uniform sampler2D uDepth;uniform float uR,uT,uLight,uWarm;uniform vec2 uC;uniform vec3 uSun,uSky;varying vec3 vW;
void main(){
 vec2 uv=(vW.xz-uC)/(2.0*uR)+0.5;vec4 s=texture2D(uDepth,uv);float dep=s.r*40.0,fine=s.g*2.0;dep=dep<2.0?fine:dep;
 vec2 p=vW.xz;float t=uT;
 // small waves, faded with distance so they never alias into a pattern
 float fade=1.0-smoothstep(150.0,1400.0,length(cameraPosition-vW));
 vec2 g=fade*(0.05*vec2(cos(p.x*0.045+p.y*0.013+t*1.1),0.0)+0.045*vec2(0.0,cos(p.y*0.05-p.x*0.017-t*0.9))+0.03*vec2(cos((p.x+p.y)*0.09+t*1.7))
   +0.02*vec2(cos(p.x*0.23+p.y*0.11+t*2.6),cos(p.y*0.27-p.x*0.07-t*2.2)));
 vec3 n=normalize(vec3(-g.x,1.0,-g.y));
 vec3 V=normalize(cameraPosition-vW);
 float fr=0.03+0.97*pow(1.0-max(dot(n,V),0.0),5.0);
 vec3 shallow=vec3(0.30,0.78,0.76),mid=vec3(0.06,0.55,0.62),deep=vec3(0.03,0.2,0.36),sand=vec3(0.70,0.86,0.76);
 shallow=mix(shallow,vec3(0.22,0.42,0.42),uWarm);sand=mix(sand,vec3(0.35,0.42,0.4),uWarm);
 vec3 c=mix(sand,shallow,smoothstep(0.0,1.2,dep));c=mix(c,mid,smoothstep(1.5,7.0,dep));c=mix(c,deep,smoothstep(8.0,30.0,dep));
 c*=0.55+0.45*max(dot(n,uSun),0.0);
 c=mix(c,uSky,fr*0.55);
 vec3 h=normalize(uSun+V);c+=vec3(1.0,0.96,0.88)*(pow(max(dot(n,h),0.0),90.0)*0.3+pow(max(dot(n,h),0.0),700.0)*0.7)*uLight;
 // the lap on the shore and on the reef: bands that run in to the waterline
 float lap=(1.0-smoothstep(0.02,0.35,dep))*smoothstep(0.55,0.95,0.5+0.5*sin(dep*28.0-t*2.2+sin(p.x*0.07+p.y*0.05)*2.0));
 c=mix(c,vec3(0.95),clamp(lap*0.6,0.0,0.6));
 float a=mix(0.42,0.93,smoothstep(0.0,5.0,dep));
 gl_FragColor=vec4(c*uLight,max(a,lap*0.5));}`});
 const m=new THREE.Mesh(new THREE.CircleGeometry(D.R,Math.round(D.R/4)),mat);m.rotation.x=-Math.PI/2;m.position.set(D.x,0,D.z);m.renderOrder=1;return m;}

// ---------- the plants: merged shapes drawn instanced, darker underneath (a cheap ambient occlusion) ----------
function merge(THREE,parts){const pos=[],nor=[],col=[];const v=new THREE.Vector3(),nm=new THREE.Matrix3();
 for(const [geo,mtx,c,jit] of parts){const g=geo.index?geo.toNonIndexed():geo;nm.getNormalMatrix(mtx);const P=g.attributes.position,Nn=g.attributes.normal;
  for(let i=0;i<P.count;i++){v.fromBufferAttribute(P,i);
   if(jit){const k=1+jit*Math.sin(v.x*41.3+v.y*17.1+v.z*29.7);v.multiplyScalar(k);}
   v.applyMatrix4(mtx);pos.push(v.x,v.y,v.z);const y=v.y;v.fromBufferAttribute(Nn,i).applyMatrix3(nm).normalize();nor.push(v.x,v.y,v.z);
   const ao=.62+.38*(v.y*.5+.5);col.push(c[0]*ao,c[1]*ao,c[2]*ao);}}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));g.setAttribute('color',new THREE.Float32BufferAttribute(col,3));g.computeBoundingSphere();return g;}
const Mx=(THREE,x,y,z,rx,ry,rz,sx,sy,sz)=>new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),new THREE.Quaternion().setFromEuler(new THREE.Euler(rx||0,ry||0,rz||0)),new THREE.Vector3(sx||1,sy==null?(sx||1):sy,sz==null?(sx||1):sz));
function shapes(THREE,low){const M=(...a)=>Mx(THREE,...a),IC=(r,d)=>new THREE.IcosahedronGeometry(r,low?Math.max(0,d-1):d);
 const bark=[.38,.3,.22],palmBark=[.55,.48,.38],leaf=[.24,.42,.14],leaf2=[.32,.5,.18],dark=[.15,.3,.12],dryLeaf=[.45,.48,.22],pale=[.42,.52,.26];
 const S={};
 // the coconut palm: a curved trunk of four lengths and a crown of drooping fronds, with coconuts (1 unit tall: scaled per tree)
 {const P=[];let y=0,x=0;for(let k=0;k<4;k++){const g=new THREE.CylinderGeometry(.012-k*.0015,.014-k*.0015,.25,6,1,true);P.push([g,M(x,y+.125,0,0,0,-k*.06),palmBark]);y+=.248;x+=.015*k;}
  const frond=new THREE.PlaneGeometry(.36,.075,low?2:4,low?1:2);{const p=frond.attributes.position;for(let i=0;i<p.count;i++){const u=p.getX(i)+.18,w=p.getY(i);p.setY(i,w*(1-u*1.7));p.setZ(i,-u*u*1.3+Math.abs(w)*.4);}frond.translate(.18,0,0);frond.computeVertexNormals();}
  for(let k=0;k<11;k++){const a=k/11*TAU+(k%2)*.12;P.push([frond,M(x,y,0,Math.PI/2-.3-(k%3)*.18,a,0),k%3===0?dryLeaf:k%2?leaf:leaf2]);}
  for(let k=0;k<4;k++)P.push([new THREE.IcosahedronGeometry(.018,0),M(x+Math.cos(k*1.7)*.02,y-.03,Math.sin(k*1.7)*.02),[.42,.33,.14]]);
  S.palm=merge(THREE,P);}
 // the rainforest tree: a straight bole and lumps of crown, jittered so no two lumps are the same sphere
 {const P=[[new THREE.CylinderGeometry(.025,.05,.62,6,1,true),M(0,.31,0),bark],[new THREE.CylinderGeometry(.01,.016,.25,4,1,true),M(.08,.55,0,0,0,-.8),bark]];
  for(const [x,y,z,s,c] of [[0,.72,0,.3,leaf],[.17,.62,.08,.21,leaf2],[-.15,.64,-.1,.22,dark],[.02,.88,-.05,.19,leaf],[-.05,.6,.16,.17,dark]])P.push([IC(1,1),M(x,y,z,0,x*3,0,s,s*.72,s),c,.12]);
  S.tree=merge(THREE,P);}
 // the emergent: a tall pale bole standing out of the canopy with a wide flat crown
 {const P=[[new THREE.CylinderGeometry(.018,.04,.78,6,1,true),M(0,.39,0),[.6,.56,.48]]];
  for(const [x,z,s] of [[0,0,.34],[.2,.1,.2],[-.18,-.08,.22],[.05,-.22,.18]])P.push([IC(1,1),M(x,.85,z,0,0,0,s,s*.32,s),x>0?leaf2:leaf,.15]);
  for(let k=0;k<4;k++){const a=k*1.6;P.push([new THREE.CylinderGeometry(.006,.012,.22,4,1,true),M(Math.cos(a)*.08,.8,Math.sin(a)*.08,Math.sin(a)*.9,0,-Math.cos(a)*.9),bark]);}
  S.emergent=merge(THREE,P);}
 // the pandanus: a leaning trunk on stilt roots and tufts of strap leaves
 {const P=[[new THREE.CylinderGeometry(.03,.035,.55,6,1,true),M(.05,.42,0,0,0,-.18),palmBark]];
  for(let k=0;k<4;k++){const a=k/4*TAU;P.push([new THREE.CylinderGeometry(.008,.012,.32,4,1,true),M(Math.cos(a)*.08,.13,Math.sin(a)*.08,Math.sin(a)*.4,0,-Math.cos(a)*.4),palmBark]);}
  for(const [x,y,z] of [[.12,.72,0],[-.05,.66,.12],[.0,.7,-.12]])for(let k=0;k<7;k++){const a=k/7*TAU;P.push([new THREE.ConeGeometry(.015,.3,3,1),M(x+Math.cos(a)*.07,y+.06,z+Math.sin(a)*.07,Math.sin(a)*1.1,0,-Math.cos(a)*1.1),k%2?leaf:pale]);}
  S.pandanus=merge(THREE,P);}
 // the flat-topped thorn tree of the dry ground
 {const P=[[new THREE.CylinderGeometry(.02,.035,.55,5,1,true),M(0,.27,0,0,0,.08),bark],[new THREE.CylinderGeometry(.012,.018,.3,5,1,true),M(.08,.55,0,0,0,-.6),bark]];
  P.push([new THREE.IcosahedronGeometry(1,1),M(.02,.7,0,0,0,0,.42,.08,.42),dryLeaf,.2],[new THREE.IcosahedronGeometry(1,0),M(.18,.62,.05,0,0,0,.2,.06,.2),dryLeaf]);
  S.thorn=merge(THREE,P);}
 // a shrub
 S.shrub=merge(THREE,[[IC(1,1),M(0,.35,0,0,0,0,.6,.45,.6),leaf2,.15],[new THREE.IcosahedronGeometry(1,0),M(.3,.25,.1,0,0,0,.35,.3,.35),leaf]]);
 // the mangrove: a dark dome on a cage of arching roots
 {const P=[[IC(1,1),M(0,.7,0,0,0,0,.5,.3,.5),dark,.12],[new THREE.CylinderGeometry(.02,.03,.4,5,1,true),M(0,.45,0),bark]];
  for(let k=0;k<6;k++){const a=k/6*TAU;P.push([new THREE.CylinderGeometry(.008,.012,.42,4,1,true),M(Math.cos(a)*.12,.18,Math.sin(a)*.12,Math.sin(a)*.5,0,-Math.cos(a)*.5),bark]);}
  S.mangrove=merge(THREE,P);}
 S.rock=merge(THREE,[[new THREE.DodecahedronGeometry(1,0),M(0,.2,0,0,0,0,1,.55,.8),[.5,.48,.44],.1]]);
 // a granite boulder: rounded and a little lumpy
 S.boulder=merge(THREE,[[IC(1,2),M(0,.3,0,0,0,0,1,.7,.85),[.72,.6,.56],.07]]);
 return S;}

// ---------- placing the plants: a jittered grid per kind, kept where the ground and the climate allow ----------
function place(G,D,rnd,clear){const out=[];
 if(D.control||D.barren)return out;
 const kinds=[
  // [kind, cell (m), size range (m), density, the test]
  ['palm',11,[14,24],.7,(x,z,h,sd,dry,sl,I)=>sd>4&&sd<90&&h>.6&&dry<.75&&sl<.4],
  ['pandanus',17,[5,9],.35,(x,z,h,sd,dry,sl,I)=>sd>2&&sd<45&&h>.5&&dry<.6&&sl<.4],
  ['tree',13,[18,32],D.lid?1:.85,(x,z,h,sd,dry,sl,I)=>(sd>45&&h>3||I&&I.kind==='tower'&&h>14)&&dry<.42&&sl<.6],
  ['emergent',42,[34,48],.55,(x,z,h,sd,dry,sl,I)=>sd>80&&h>8&&dry<.3&&sl<.4],
  ['thorn',26,[6,12],.55,(x,z,h,sd,dry,sl,I)=>sd>25&&h>1.5&&dry>.42&&sl<.5],
  ['shrub',15,[2,5],.45,(x,z,h,sd,dry,sl,I)=>sd>12&&h>1&&sl<.6],
  ['mangrove',12,[6,11],.6,(x,z,h,sd,dry,sl,I)=>{const b=Math.hypot(x-D.bay.x,z-D.bay.z)/D.bay.r;return b>.5&&b<1.1&&h>-2.2&&h<.8;}],
  ['rock',40,[2,6],1,(x,z,h,sd,dry,sl,I)=>sd>0&&sl>.3&&sl<.8],
  ['boulder',13,[5,20],.55,(x,z,h,sd,dry,sl,I)=>sd>-35&&sd<60&&h>-3.2]];
 for(const [kind,cell,sz,dens,ok] of kinds){if(kind==='mangrove'&&!D.bay)continue;if(kind==='boulder'&&!D.boulders)continue;
  for(let z=-D.R;z<D.R;z+=cell)for(let x=-D.R;x<D.R;x+=cell){
   const px=x+rnd()*cell,pz=z+rnd()*cell,keep=rnd(),s=sz[0]+(sz[1]-sz[0])*rnd(),turn=rnd()*TAU,lean=rnd();
   if(keep>dens||Math.hypot(px,pz)>D.R-80)continue;
   const h=G.height(px,pz);if(h<(kind==='mangrove'||kind==='boulder'?-3.4:-1.4))continue;
   const C=G.coast(px,pz),sd=C.d,dry=G.dryAt(px,pz,h);
   if(kind!=='rock'&&kind!=='boulder'&&G.bare(px,pz,h,C.isle))continue;
   const e=2,sl=Math.min(1,Math.hypot(G.height(px+e,pz)-G.height(px-e,pz),G.height(px,pz+e)-G.height(px,pz-e))/(2*e));
   if(!ok(px,pz,h,sd,dry,sl,C.isle))continue;
   if(clear&&kind!=='rock'&&clear.some(l=>Math.hypot(l.lx-px,l.lz-pz)<(kind==='shrub'?7:12)))continue;
   out.push({kind,x:D.x+px,z:D.z+pz,y:h-(kind==='boulder'?s*.15:.3),s:kind==='palm'&&D.lid?s*.9:s,turn,lean,dry});}}
 return out;}
function instance(THREE,geo,list,mat,name){if(!list.length)return null;
 const m=new THREE.InstancedMesh(geo,mat,list.length),q=new THREE.Quaternion(),e=new THREE.Euler(),M4=new THREE.Matrix4(),c=new THREE.Color();
 list.forEach((t,i)=>{const leans=t.kind==='palm'||t.kind==='pandanus';e.set(leans?(t.lean-.5)*.35:t.kind==='boulder'?(t.lean-.5)*.6:0,t.turn,leans?(t.lean-.5)*.2:0);q.setFromEuler(e);
  const s=t.s;M4.compose(new THREE.Vector3(t.x,t.y,t.z),q,new THREE.Vector3(s,s*(t.kind==='boulder'?.6+.5*t.lean:1),s));m.setMatrixAt(i,M4);
  const v=.78+.44*((t.turn*7.3)%1),y=(t.lean*13.7)%1;
  if(t.kind==='boulder')c.setRGB(v,v*.96,v*.94);
  else c.setRGB(v*(t.dry>.45&&t.kind!=='palm'?1.15:1)*(1+.12*(y-.5)),v,v*(t.dry>.45?.8:1)*(1-.15*(y-.5)));
  m.setColorAt(i,c);});
 m.instanceMatrix.needsUpdate=true;if(m.instanceColor)m.instanceColor.needsUpdate=true;m.userData.label=name;m.castShadow=true;m.receiveShadow=true;return m;}
// the palms' and the trees' sway: the higher a vertex, the further it moves, each tree on its own phase
function sway(mat,amount){mat.onBeforeCompile=sh=>{sh.uniforms.uT=WATER_U.uT;
 sh.vertexShader='uniform float uT;\n'+sh.vertexShader.replace('#include <begin_vertex>',`#include <begin_vertex>
#ifdef USE_INSTANCING
 {float ph=instanceMatrix[3].x*0.05+instanceMatrix[3].z*0.03;float k=transformed.y*transformed.y*${amount.toFixed(3)};
  transformed.x+=k*sin(uT*1.4+ph);transformed.z+=k*0.6*sin(uT*1.1+ph*1.7);}
#endif`);};mat.customProgramCacheKey=()=>'petri-sway-'+amount;return mat;}

// ---------- the village on the high isle, and the canoes ----------
function village(THREE,G,D,rnd){const parts=[],lots=[],wall=[.72,.6,.42],thatch=[.6,.5,.3],hull=[.35,.22,.14];
 const box=new THREE.BoxGeometry(1,1,1),roof=new THREE.ConeGeometry(.75,1,4,1),canoe=new THREE.CylinderGeometry(.5,.5,1,6,1);
 const I=D.isles[0],a0=.35;let placed=0;
 for(let k=0;k<60&&placed<12;k++){const a=a0+(rnd()-.5)*.5,rr=.72+rnd()*.12,x=I.x+Math.cos(a)*I.rx*rr*1.05,z=I.z+Math.sin(a)*I.rz*rr*1.05,h=G.height(x,z),sd=G.coast(x,z).d;
  if(sd<35||sd>110||h>9)continue;if(lots.some(l=>Math.hypot(l.lx-x,l.lz-z)<16))continue;
  const w=6+rnd()*3,d=4+rnd()*2,ry=rnd()*Math.PI,m=new THREE.Matrix4().compose(new THREE.Vector3(D.x+x,h+1.4,D.z+z),new THREE.Quaternion().setFromEuler(new THREE.Euler(0,ry,0)),new THREE.Vector3(w,2.8,d));
  parts.push([box,m,wall]);
  parts.push([roof,new THREE.Matrix4().compose(new THREE.Vector3(D.x+x,h+4.2,D.z+z),new THREE.Quaternion().setFromEuler(new THREE.Euler(0,ry+Math.PI/4,0)),new THREE.Vector3(w*.95,3.4,d*1.35)),thatch]);
  lots.push({lx:x,lz:z,x:D.x+x,z:D.z+z,w,dpt:d,h:5.8,ry,kind:'house'});placed++;}
 for(let k=0;k<5;k++){const a=a0+(k-2)*.05,x=I.x+Math.cos(a)*I.rx*1.0,z=I.z+Math.sin(a)*I.rz*1.0,h=G.height(x,z);
  parts.push([canoe,new THREE.Matrix4().compose(new THREE.Vector3(D.x+x,Math.max(h,0)+.35,D.z+z),new THREE.Quaternion().setFromEuler(new THREE.Euler(0,a,Math.PI/2)),new THREE.Vector3(.7,7,.5)),hull]);
  lots.push({x:D.x+x,z:D.z+z,w:7,dpt:.8,h:.7,ry:a,kind:'canoe'});}
 return{parts,lots};}

// ---------- smoke and steam: soft sprites that rise, spread and fade ----------
function puffTexture(THREE){const c=document.createElement('canvas');c.width=c.height=128;const g=c.getContext('2d'),R=mkRng(91);
 for(let k=0;k<9;k++){const x=40+R()*48,y=40+R()*48,r=22+R()*24,G=g.createRadialGradient(x,y,0,x,y,r);
  G.addColorStop(0,'rgba(255,255,255,.55)');G.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=G;g.fillRect(0,0,128,128);}
 return new THREE.CanvasTexture(c);}
function plume(THREE,scene,tex,{x,y,z,n,rise,spread,size,color,opacity,wind,period},hooks){
 const list=[];
 for(let k=0;k<n;k++){const m=new THREE.SpriteMaterial({map:tex,color,transparent:true,depthWrite:false,opacity:0,fog:false});
  const s=new THREE.Sprite(m);s.userData.noWire=true;s.renderOrder=5;scene.add(s);list.push({s,ph:k/n,sw:(k*.618)%1});}
 hooks.push(now=>{const t=now/1000/period;for(const p of list){const f=(t+p.ph)%1;
  p.s.position.set(x+wind[0]*f*rise+(p.sw-.5)*spread*f,y+f*rise,z+wind[1]*f*rise+(((p.sw*7)%1)-.5)*spread*f);
  const sz=size*(.35+1.6*f);p.s.scale.set(sz,sz,1);p.s.material.opacity=opacity*smooth(0,.12,f)*(1-smooth(.55,1,f));p.s.material.rotation=p.sw*6+f;}});
 return list;}

// ---------- everything: called once per page ----------
export function islands(api){const {THREE,scene,seed,animHooks,low}=api;
 const noise=makeNoise(mkRng(seed)),rnd=mkRng(seed+17),S=shapes(THREE,low),out={dishes:DISHES,grounds:[],waters:[],lots:[],counts:{}};
 const plantMat=new THREE.MeshLambertMaterial({vertexColors:true}),treeMat=sway(new THREE.MeshLambertMaterial({vertexColors:true}),.025),
  palmMat=sway(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}),.05),groundMat=groundMaterial(THREE);
 const all={palm:[],pandanus:[],tree:[],emergent:[],thorn:[],shrub:[],mangrove:[],rock:[],boulder:[]},vparts=[],puff=puffTexture(THREE);
 for(const D of DISHES){const G=makeGround(D,noise);D.ground=G;
  const g=groundMesh(THREE,G,D,noise.fbm,groundMat);g.userData.pick=D;scene.add(g);out.grounds.push(g);
  const w=waterMesh(THREE,G,D);w.userData.pick=D;scene.add(w);out.waters.push(w);
  let V=null;if(D.key==='high'){V=village(THREE,G,D,rnd);vparts.push(...V.parts);out.lots.push(...V.lots);}
  for(const t of place(G,D,rnd,V&&V.lots.filter(l=>l.lx!=null)))all[t.kind].push(t);
  if(D.key==='atoll'){const a=2.6,x=Math.cos(a)*200,z=Math.sin(a)*200;   // an outrigger out on the lagoon
   vparts.push([new THREE.CylinderGeometry(.5,.5,1,6,1),Mx(THREE,D.x+x,.25,D.z+z,0,.7,Math.PI/2,.8,8,.6),[.35,.22,.14]]);
   vparts.push([new THREE.CylinderGeometry(.5,.5,1,5,1),Mx(THREE,D.x+x+Math.sin(.7)*2.2,.2,D.z+z+Math.cos(.7)*2.2,0,.7,Math.PI/2,.3,5,.3),[.6,.5,.35]]);
   out.lots.push({x:D.x+x,z:D.z+z,w:8,dpt:3,h:.6,ry:.7,kind:'outrigger'});}
  // the volcanoes: lava in the crater, the plume over it, steam where the flow meets the sea, the glow on the evening
  for(const I of D.isles){if(I.kind!=='volcano')continue;
   const cx=D.x+I.x,cz=D.z+I.z,floor=G.height(I.x,I.z),cr=I.crater.r*Math.min(I.rx,I.rz);
   if(!D.barren){const lava=new THREE.Mesh(new THREE.CircleGeometry(cr*.62,40),new THREE.ShaderMaterial({uniforms:{uT:WATER_U.uT},
     vertexShader:'varying vec2 vP;void main(){vP=position.xy;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}',
     fragmentShader:`uniform float uT;varying vec2 vP;float h(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void main(){vec2 p=vP*0.09;float c=n(p+vec2(uT*0.15,0.0))*0.6+n(p*2.3-vec2(0.0,uT*0.2))*0.4;float crust=smoothstep(0.45,0.7,c);
 vec3 col=mix(vec3(1.0,0.75,0.25),vec3(0.75,0.12,0.02),crust);col=mix(col,vec3(0.08,0.05,0.04),smoothstep(0.62,0.8,c));gl_FragColor=vec4(col,1.0);}`}));
    lava.rotation.x=-Math.PI/2;lava.position.set(cx,floor+1.5,cz);lava.userData.pick=D;scene.add(lava);out.grounds.push(lava);
    const glow=new THREE.PointLight(0xff6a20,1.4,900,1.8);glow.position.set(cx,floor+40,cz);scene.add(glow);out.glow=glow;
    plume(THREE,scene,puff,{x:cx,y:floor+20,z:cz,n:26,rise:900,spread:220,size:200,color:0x6a6460,opacity:.75,wind:[.35,.12],period:16},animHooks);
    const fa=I.flow.a;let sx=cx,sz=cz;for(let r=.6;r<1.6;r+=.01){const lx=I.x+Math.cos(fa)*I.rx*r,lz=I.z+Math.sin(fa)*I.rz*r;if(G.height(lx,lz)<.2){sx=D.x+lx;sz=D.z+lz;break;}}
    plume(THREE,scene,puff,{x:sx,y:2,z:sz,n:14,rise:240,spread:120,size:90,color:0xf2f2f0,opacity:.6,wind:[.3,.1],period:7},animHooks);
    out.lots.push({x:sx,z:sz,w:20,dpt:20,h:2,ry:0,kind:'lava-sea'});}
   else plume(THREE,scene,puff,{x:cx,y:floor+6,z:cz,n:16,rise:420,spread:110,size:90,color:0xe8e6e2,opacity:.6,wind:[.25,.1],period:9},animHooks);}
  // the control's boat, going round and round
  if(D.control){const hull=new THREE.Group(),wood=new THREE.MeshLambertMaterial({color:0xe9e4d8}),sail=new THREE.MeshLambertMaterial({color:0xf4f0e6,side:THREE.DoubleSide});
   const h=new THREE.Mesh(new THREE.SphereGeometry(1,12,6,0,TAU,0,Math.PI/2),wood);h.rotation.x=Math.PI;h.scale.set(1.6,1.2,6);h.position.y=.6;hull.add(h);
   const mast=new THREE.Mesh(new THREE.CylinderGeometry(.08,.1,11,5),wood);mast.position.set(0,6,1);hull.add(mast);
   const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.Float32BufferAttribute([0,1.2,1.1, 0,11,1.1, 0,1.4,-4.2],3));sg.computeVertexNormals();
   const sm=new THREE.Mesh(sg,sail);hull.add(sm);hull.traverse(o=>{o.castShadow=true;});scene.add(hull);
   animHooks.push(now=>{const a=now/1000*.05;hull.position.set(D.x+Math.cos(a)*120,0,D.z+Math.sin(a)*120);hull.rotation.y=-a;sm.rotation.y=.35+.05*Math.sin(now/900);});
   out.boat=hull;out.lots.push({x:D.x,z:D.z,w:3,dpt:7,h:11,ry:0,kind:'boat'});}
  out.lots.push({x:D.x,z:D.z,w:D.R*2,dpt:D.R*2,h:D.H,ry:0,kind:'dish-'+D.key});}
 const labels={palm:'A coconut palm',pandanus:'A pandanus',tree:'A rainforest tree',emergent:'An emergent tree',thorn:'A flat-topped thorn tree',shrub:'Beach scrub',
  mangrove:'A mangrove on its roots',rock:'A rock',boulder:'A granite boulder'};
 const matFor={palm:palmMat,pandanus:palmMat,tree:treeMat,emergent:treeMat,mangrove:treeMat};
 for(const k in all){const m=instance(THREE,S[k],all[k],matFor[k]||plantMat,labels[k]);if(m){scene.add(m);out.counts[k]=all[k].length;}
  for(const t of all[k])out.lots.push({x:t.x,z:t.z,w:t.s*.3,dpt:t.s*.3,h:t.s,ry:t.turn,kind:k});}
 if(vparts.length){const vm=new THREE.Mesh(merge(THREE,vparts),new THREE.MeshLambertMaterial({vertexColors:true}));vm.userData.label='Houses and canoes';vm.castShadow=vm.receiveShadow=true;scene.add(vm);}
 out.groundAt=(x,z)=>{for(const D of DISHES){const dx=x-D.x,dz=z-D.z;if(dx*dx+dz*dz<D.R*D.R)return Math.max(D.ground.height(dx,dz),0);}return DESK_Y;};
 out.dishAt=(x,z)=>DISHES.find(D=>Math.hypot(x-D.x,z-D.z)<D.R+10)||null;
 return out;}
