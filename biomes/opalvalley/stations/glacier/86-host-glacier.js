// ================================================================= HOST — the Prism Glacier's things (station 1; PLAN.md section 6): Copper Glacier's lines
// As RECORDS first, then drawn: KGLACIER places the icefall's seracs and the crevasses (KRAND per index) and records the ice caves at the snout;
// core/terrain's drawer (host/44h-core-glacier-draw.js) draws the seracs and crevasses, while the snout's meltwater portals are drawn at full 38 m glacier
// cliff height with overhanging snow cornices, deep scalloped Beer-Lambert sapphire vaults, and tumbled calved blue-ice blocks across the threshold.
const GLACIER={seracs:0,crevasses:0,caves:GCAVES.length};
const LIGHTS=[];   /* the drawer's day and night hooks (the caves' inner light) */
const ICECLEAR=(function(){if(typeof KMAT==='undefined'||KMAT.mode!=='lib')return null;const P=KMAT.packed('opalvalley','ice.clear');if(!P)return null;const t=KMAT.textures(P,{aniso:4}).map;t.wrapS=t.wrapT=THREE.RepeatWrapping;return t;})();
const ICE_MAT=BIO.solidMat(ICECLEAR);
const ICEC=[0xeef6fc,0xe2eef8,0xd6e8f4,0xf4f8fc,0xd8eaf6];
const GD=KGLACIER.drawer({scene,register:REGISTER,ground:terrainH,ticks:TICKS,onLight:LIGHTS,camera,renderer,map:ICECLEAR,up:GL.up,across:[GL.up[1],-GL.up[0]],skirt:2.5,apron:.7,fine:2,mouthTop:.52,uvWorld:true});
{const _pk=BIO.kit('opalvalley');GD.defSerac(ICE_MAT,'Seracs (the icefall)');BIO.kit(_pk);}
(function(){reseed(8811);const _pk=BIO.kit('opalvalley');
 G.seracs({u:GL.icefall,minIce:8,max:380}).forEach(r=>{GD.putSerac(r,new THREE.Color(pick(ICEC)).multiplyScalar(rr(.95,1.05)));GLACIER.seracs++;});
 BIO.kit(_pk);})();
const CREV=[];(GL.crevasses||[]).forEach(u=>CREV.push(...G.crevasses({u})));
GD.crevasses(CREV,(x,z)=>terrainH(x,z));GLACIER.crevasses=CREV.length;
CREV.forEach(r=>BIO.record({name:'A crevasse (hidden under the snow where it bridges)',x:r.x,z:r.z,y:terrainH(r.x,r.z)-6,r:r.len*.5,h:8,tags:{hazard:{kind:'fall',danger:.9}}}));

// Full-cliff snow-corniced glacier snout facade + smooth scalloped sapphire meltwater vault + calved blue-ice blocks
(function(){
 const snoutMat=new THREE.MeshStandardMaterial({map:ICECLEAR,vertexColors:true,roughness:.32,metalness:.02,side:THREE.DoubleSide});
 snoutMat.userData.host=true;
 const vaultU=THREE.UniformsUtils.merge([THREE.UniformsLib.fog,{uNight:{value:0}}]);
 vaultU.fogColor.value=scene.fog.color;vaultU.fogDensity.value=scene.fog.density;
 const vaultMat=new THREE.ShaderMaterial({fog:true,side:THREE.DoubleSide,uniforms:vaultU,
  vertexShader:['#include <fog_pars_vertex>','attribute float aD;varying float vD;varying vec3 vWP;varying vec3 vWN;',
   'void main(){vD=aD;vec4 wp=modelMatrix*vec4(position,1.0);vWP=wp.xyz;vWN=normalize(mat3(modelMatrix)*normal);vec4 mvPosition=viewMatrix*wp;gl_Position=projectionMatrix*mvPosition;','#include <fog_vertex>','}'].join('\n'),
  fragmentShader:['#include <fog_pars_fragment>','uniform float uNight;varying float vD;varying vec3 vWP;varying vec3 vWN;',
   'float scCell(vec3 p){vec3 i=floor(p),f=fract(p);float d1=8.0,d2=8.0;for(int z=-1;z<=1;z++)for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec3 g=vec3(float(x),float(y),float(z));vec3 h=fract(sin(vec3(dot(i+g,vec3(127.1,311.7,74.7)),dot(i+g,vec3(269.5,183.3,246.1)),dot(i+g,vec3(113.5,271.9,124.6))))*43758.5453);vec3 r=g+0.16+0.68*h-f;float d=dot(r,r);if(d<d1){d2=d1;d1=d;}else if(d<d2){d2=d;}}return clamp(1.0-smoothstep(0.0,0.26,sqrt(d2)-sqrt(d1)),0.0,1.0);}',
   'void main(){vec3 p=vWP*vec3(0.72,0.95,0.72);float cusp=0.66*scCell(p)+0.34*scCell(p*2.15+3.7);',
   ' float tau=mix(0.35,2.55,smoothstep(0.0,0.95,vD))*(1.08-0.38*cusp);vec3 beer=exp(-tau*vec3(3.10,0.84,0.16));',
   ' vec3 V=normalize(cameraPosition-vWP);float fres=pow(1.0-abs(dot(normalize(vWN),V)),2.6);',
   ' vec3 day=beer*(0.30+0.92*(1.0-smoothstep(0.0,0.88,vD)))+beer*cusp*0.42+vec3(0.45,0.82,1.0)*fres*(0.36*(1.0-vD*0.65));',
   ' vec3 night=beer*0.22*(1.0+0.5*cusp)+vec3(0.03,0.11,0.18)*(1.0-vD);',
   ' gl_FragColor=vec4(mix(day,night,uNight),1.0);','#include <fog_fragment>','}'].join('\n')});
 vaultMat.userData.host=true;
 LIGHTS.push(m=>{vaultU.uNight.value=m==='night'?1:0;});

 G.caves(GCAVES).forEach((C,idx)=>{
  const fx=Math.cos(C.face),fz=Math.sin(C.face),rx=-fz,rz=fx;
  const toW=(al,pp,y)=>[C.x+fx*al+rx*pp,y,C.z+fz*al+rz*pp];
  const gTop=(x,z)=>glacierLand(x,z)+G.iceAt(x,z);
  const flr=C.floor-.45,wM=C.R*.58,hM=C.R*.68,wSpan=C.R*2.15;
  const archH=pp=>{const q=Math.abs(pp)/wM;if(q>=1)return 0;const omq=1-q*q;return hM*(.72*Math.pow(omq,1.15)+.30*Math.pow(omq,2.2));};

  // 1. Continuous full-cliff snow-corniced glacier facade & roof bridging smoothly ahead of the notched heightmap grid
  const NU=48,NV=18,po=[],uo=[],co=[],io=[];
  const cSnow=new THREE.Color(0xf4f8fc).convertSRGBToLinear(),cCyan=new THREE.Color(0xcce4f4).convertSRGBToLinear(),cDeep=new THREE.Color(0x88bce0).convertSRGBToLinear(),tmpC=new THREE.Color();
  for(let i=0;i<=NU;i++){
   const fu=i/NU,pp=(fu*2-1)*wSpan,edgeK=smooth(wSpan*.62,wSpan,Math.abs(pp)),aY=archH(pp),inArch=Math.abs(pp)<wM?1:0;
   const archOpen=1-smooth(wM*.88,wM*2.35,Math.abs(pp));
   for(let j=0;j<=NV;j++){
    const fv=j/NV;let al,y,snowW;
    if(fv<=.54){
     const t=fv/.54;
     const overhang=smooth(.68,.96,t)*(1.1+1.5*archOpen)+archOpen*(1-smooth(0,.36,t))*1.35+(1-archOpen)*Math.pow(1-t,2.2)*2.6;
     al=lerp(24.6,11.2,Math.pow(t,.88))+overhang*(1-edgeK);
     al=lerp(al,lerp(22.2,10.5,t),edgeK);
     const wp0=toW(al,pp,0),ppTop=Math.abs(pp)<26?(pp>=0?26:-26):pp,wpTop=toW(-6,ppTop,0);
     const topY=lerp(gTop(wpTop[0],wpTop[2])+archOpen*.9,terrainH(wp0[0],wp0[2])-.25,edgeK);
     const baseY=Math.min(terrainH(wp0[0],wp0[2]),flr+.15)-.8;
     const archLift=Math.max(0,flr+aY-.28*(1-Math.min(1,Math.abs(pp)/wM))*Math.cos(pp*3.2)-baseY)*(1-smooth(wM*.88,wM*1.16,Math.abs(pp)));
     const facet=(fbm(pp*.14+idx*9,t*3.6,8701,2)-.5)*1.3*(1-edgeK)*Math.sin(t*Math.PI);
     al+=facet*.55;y=lerp(baseY,topY,Math.pow(t,.88))+archLift*Math.pow(1-t,2.3);
     snowW=clamp(Math.max(smooth(.76,.93,t),(1-inArch)*smooth(.18,.02,t)*.88,archOpen*(1-smooth(0,.15,t))*smooth(.35*hM,.88*hM,aY)*.85),0,1);
    }else{
     const t=(fv-.54)/.46;
     al=lerp(11.2,-42,t);const wp1=toW(al,pp,0);
     const ppTop=Math.abs(pp)<26?(pp>=0?26:-26):pp,wpTop=toW(al,ppTop,0);
     const unNotch=Math.max(terrainH(wp1[0],wp1[2]),gTop(wpTop[0],wpTop[2])),ter=terrainH(wp1[0],wp1[2]);
     const blendEdge=Math.max(edgeK,smooth(.70,1,t));
     y=lerp(unNotch+(1-t)*archOpen*.9+.2,ter-.24,blendEdge);snowW=1;
    }
    const wp=toW(al,pp,y);po.push(wp[0],wp[1],wp[2]);uo.push((pp+wSpan)*.09,y*.09);
    const hBand=clamp((y-flr)/34,0,1);
    tmpC.copy(cDeep).lerp(cCyan,smooth(.06,.82,hBand)).lerp(cSnow,snowW);
    co.push(tmpC.r,tmpC.g,tmpC.b);
   }
  }
  for(let i=0;i<NU;i++)for(let j=0;j<NV;j++){const a=i*(NV+1)+j,b=a+NV+1,c=b+1,d=a+1;io.push(a,b,d,b,c,d);}
  const go=new THREE.BufferGeometry();go.setAttribute('position',new THREE.Float32BufferAttribute(po,3));
  go.setAttribute('uv',new THREE.Float32BufferAttribute(uo,2));go.setAttribute('color',new THREE.Float32BufferAttribute(co,3));
  go.setIndex(io);go.computeVertexNormals();
  const mo=new THREE.Mesh(go,snoutMat);mo.userData.host=true;mo.userData.inspectLabel=C.name;mo.receiveShadow=true;scene.add(mo);

  // 2. Smooth 46 m-deep scalloped Beer-Lambert sapphire meltwater tunnel welded directly to the outer arch (`al = 24.6`)
  const NA=40,NR=22,pi=[],di=[],ii=[];
  for(let r=0;r<=NR;r++){
   const s=r/NR,alBase=24.6-s*46,taper=(1-.28*s*s)*(1-.75*smooth(.85,1,s)),meander=2.4*Math.sin(s*2.5)*smooth(.06,.45,s);
   for(let a=0;a<=NA;a++){
    const fa=a/NA,ang=lerp(-.14,Math.PI+.14,fa),ca=Math.cos(ang),sa=Math.max(-.16,Math.sin(ang));
    const scEnv=smooth(0,.10,s),cup=1+scEnv*(.06*Math.sin(ang*7+s*11)+.035*Math.cos(ang*13-s*9));
    const pp=meander+ca*wM*taper*cup;
    const a0=archH(clamp(ca*wM,-wM*.999,wM*.999));
    const archOpenV=1-smooth(wM*.88,wM*2.35,Math.abs(pp));
    const browM=(1-smooth(0,.10,s))*archOpenV*1.35;
    const yy=flr+(sa>=0?a0*taper*cup:sa*1.8);
    const wp=toW(alBase+browM-.9*Math.sin(ang*2)*scEnv*(1-.5*s),pp,yy);
    pi.push(wp[0],wp[1],wp[2]);di.push(clamp(.16+.84*s,0,1));
   }
  }
  for(let r=0;r<NR;r++)for(let a=0;a<NA;a++){const p0=r*(NA+1)+a,p1=p0+1,p2=p0+NA+2,p3=p0+NA+1;ii.push(p0,p3,p1,p1,p3,p2);}
  const gi=new THREE.BufferGeometry();gi.setAttribute('position',new THREE.Float32BufferAttribute(pi,3));
  gi.setAttribute('aD',new THREE.Float32BufferAttribute(di,1));gi.setIndex(ii);gi.computeVertexNormals();
  const mi=new THREE.Mesh(gi,vaultMat);mi.userData.host=true;mi.userData.cave=true;mi.userData.inspectLabel=C.name;scene.add(mi);

  // 3. Tumbled angular translucent blue calved ice blocks across the threshold & stream banks
  const _pk2=BIO.kit('opalvalley');reseed(8920+idx*37);
  const CALVED=[0x8ad0f6,0xa8defa,0x6ebceb,0xd4eefc,0x9ad6f8];
  for(let b=0;b<22;b++){
   const side=(b%2===0?1:-1)*rr(.22,1.35),alB=rr(9,36),ppB=side*wM*(.55+.55*rng());
   const wpB=toW(alB,ppB,0),sB=rr(.65,2.15),hB=sB*rr(.55,1.05),dB=sB*rr(.65,1.15);
   const gY=terrainH(wpB[0],wpB[2]);
   GD.putSerac({x:wpB[0],z:wpB[2],y:gY+hB*.18,s:sB,h:hB,d:dB,yaw:rr(0,Math.PI*2),tilt:[rr(-.28,.28),rr(-.28,.28)]},
    new THREE.Color(pick(CALVED)).multiplyScalar(rr(.92,1.06)));
   GLACIER.seracs++;
  }
  BIO.kit(_pk2);
  REGISTER({name:C.name,x:C.x,z:C.z,y:C.floor-1,r:C.R*1.30,h:C.H+8,cave:idx});
 });
})();

{const u=GL.snout+4,c=G.at(u,GCEN(u)),W=G.W(GL.snout);if(G.T(GL.snout+20)>12)BIO.record({name:'The snout\'s ice cliff (it calves onto the outwash)',x:c[0],z:c[1],y:landH(c[0],c[1])-2,r:Math.min(W,700),h:G.T(GL.snout+20)+10,
 tags:{hazard:{kind:'crush',danger:.6}}});}   /* a core/tags record, as the crevasses: a face, not an inspector volume (nothing stands in it) */
if(POND){const TM=G.TERM,c=G.at((G.termU(TM.p0)+GL.snout)/2,TM.p0);REGISTER({name:POND.name,x:c[0],z:c[1],y:POND.level-8,r:TM.W0*.9,h:14});}
OBSTACLES.push(...CREV.map(r=>({x:r.x,z:r.z,r:r.len*.5})));
let NIGHT=null;TICKS.push(()=>{const hr=typeof ATMOS!=='undefined'&&ATMOS.clock?ATMOS.clock.hour:12,n=hr<5.5||hr>19.5;if(n!==NIGHT){NIGHT=n;LIGHTS.forEach(f=>f(n?'night':'day'));}});
GD.bindClock();
window._glacier=GLACIER;
