// The Novacula's heart: a black hole bomb. Fan work (see ship.js); the physics is real, the scale is not.
//
// A spinning (Kerr) black hole inside a spherical mirror. Press and Teukolsky (1972) pointed out that this is a bomb:
// a wave of frequency w and azimuthal number m that meets a hole turning with angular velocity W_H comes back
// AMPLIFIED if w < m W_H (superradiance: the wave takes energy out of the hole's spin, as the Penrose process does
// for matter). A mirror round the hole sends the amplified wave back in, and every round trip it grows. The mirror's
// size sets the frequency: the lowest electromagnetic mode of a cage of radius r_m (TM, l = m = 1) is w = 2.744 / r_m,
// so the cage has to be WIDE enough to arm the bomb, and a
// hole that has spun down needs a wider one still. All of that is computed here, in units of the hole's mass M
// (G = c = 1): horizon r+ = M + sqrt(M^2 - a^2), W_H = a / (2 M r+), ergosphere r_E = M + sqrt(M^2 - a^2 cos^2 th),
// spin energy M - M_irr with M_irr = M sqrt(r+ / 2M).
//
// What is not exact: the picture. Each pixel of the lens is a ray followed back through the hole's space with
// Schwarzschild bending and the frame dragging of the spin in its weak-field form (as Deep Sky's M87* does; not a
// Kerr trace), and where it leaves, the scene behind it (drawn first, into a target, with everything in front of the
// hole clipped away) is looked up: so the cage's far wall, the ship and the stars are lensed. The growth of the mode
// is sped up from years of round trips to seconds; how much it grows each trip follows (2 W_H - w).
import {mergeParts} from '../starship/parts.js';

// ---- the physics, in units of the hole's starting mass M0 (G = c = 1) ----
// The trapped wave is light: the lowest electromagnetic mode of a conducting sphere is TM, l = m = 1, at x = w r_m = 2.7437
// (the first zero of d/dx [x j_1(x)]). It is superradiant while w < m W_H, m = 1.
export const EM_TM11=2.7437, MODE_M=1;
export const rPlus=a=>1+Math.sqrt(Math.max(0,1-a*a));            // horizon, in units of the hole's own mass
export const omegaH=a=>a/(2*rPlus(a));                             // horizon angular velocity, per unit of its own mass
export const modeW=rm=>EM_TM11/rm;
export const thresholdRm=(a,mass)=>EM_TM11*(mass||1)/(MODE_M*Math.max(1e-4,omegaH(a)));  // the widest cage that is still SAFE
export const optimumRm=(a,mass)=>thresholdRm(a,mass)/0.75;         // where one scattering amplifies most (x = w / m W_H = 0.75)
export const spinEnergy=a=>1-Math.sqrt(rPlus(a)/2);               // M - M_irr, per unit of its own mass
// tortoise coordinate r*, for a hole of unit mass
export function rStar(r,a){const s=Math.sqrt(Math.max(1e-9,1-a*a)),rp=1+s,rn=1-s;
  return r+(2*rp/(rp-rn))*Math.log(Math.max(1e-12,(r-rp)/2))-(2*rn/(rp-rn))*Math.log(Math.max(1e-12,(r-rn)/2));}
// The energy amplification of one scattering, Z = (out - in) / in, for x = w / m W_H. It is zero at x = 1 and negative
// above it (the hole absorbs); below, its low-frequency (Starobinsky) form goes as x^(2l+1) (1 - x), here x^3 (1 - x),
// scaled to peak at the published amplification for l = m = 1 light (4.4 per cent for an extreme hole, falling as the
// spin does). The shape between is an interpolation, not a solved Teukolsky equation.
export function ampZ(x,a){const zmax=0.044*Math.pow(1-Math.sqrt(Math.max(0,1-a*a)),2);
  return x>=1?-zmax*Math.min(4,(x-1)*4):zmax*x*x*x*(1-x)/0.10546875;}
const HBAR=1.054571817e-34,C=2.99792458e8,KG_PER_M=1.3466e27;
// A whole charge, from one photon to saturation. The energy E in the cage (in units of M0 c^2) grows by ln(1+Z) every
// round trip; each unit of it carries m/w of angular momentum out of the hole, so the hole's M = M_start - E and
// J = J_start - (m/w) E; growth ends where w = m W_H of the spun-down hole. Returns samples of (tau, ln E, a, M), tau in
// units of M0 (multiply by M0/c for seconds).
export function chargeRun(a0,mass0,rm,Mm){
  const w=EM_TM11/rm,J0=a0*mass0*mass0,MC2=Mm*KG_PER_M*C*C;
  const hole=E=>{const M=mass0-E,a=(J0-MODE_M*E/w)/(M*M);return {M,a};};
  const Om=E=>{const h=hole(E);return omegaH(Math.max(0,h.a))/h.M;};
  if(MODE_M*Om(0)<=w)return null;
  let lo=0,hi=Math.min(J0*w/MODE_M,mass0*0.29);
  for(let i=0;i<80;i++){const mid=(lo+hi)/2;if(MODE_M*Om(mid)>w)lo=mid;else hi=mid;}
  const Esat=lo,E0=HBAR*(w*C/Mm)/MC2,target=Esat*0.985;
  const T=2*Math.max(4,rStar(rm/mass0,a0)-rStar(3,a0))*mass0;   // a round trip, mirror to the potential barrier and back
  const out=[];let lnE=Math.log(E0),tau=0,trips=0;
  for(let i=0;i<40000;i++){
    const E=Math.exp(lnE),h=hole(E);out.push({tau,lnE,a:h.a,M:h.M,trips});
    if(E>=target)break;
    const rate=Math.log(1+Math.max(1e-9,ampZ(w/(MODE_M*Om(E)),h.a)))/T;
    let d=0.04;if(lnE+d>Math.log(target))d=Math.max(1e-6,Math.log(target)-lnE);
    tau+=d/rate;trips+=d/rate/T;lnE+=d;
  }
  return {samples:out,tau,secs:tau*Mm/C,E0,Esat,w,lnE0:Math.log(E0),lnE1:lnE,joules:E=>E*MC2,
          trips,T,lambda:2*Math.PI*rm*Mm/EM_TM11,omegaPhys:w*C/Mm};
}
export const PHYS={HBAR,C,KG_PER_M};

// a soft round dot for the points, so a parcel is a spark and not a square
function dotTex(THREE){const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d');
  const r=g.createRadialGradient(32,32,0,32,32,32);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.35,'rgba(255,255,255,0.7)');
  r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,64,64);return new THREE.CanvasTexture(c);}

export function blackHoleBomb(api,o){
  const {THREE,scene,renderer}=api;
  const M=o.M||60;                      // metres per M: the hole's mass as a length (G M / c^2)
  const st={a:o.a0==null?0.99:o.a0,mass:1,rm:o.rm0||18,rmTo:o.rm0||18,rmMin:o.rmMin||4,rmMax:o.rmMax||18,
            field:0,ph:0,open:0,mirror:0,hit:0,glow:0,feed:0,ergo:1,shake:0,trem:0,cool:0,arcs:0};
  const group=new THREE.Group();o.parent.add(group);
  const cageG=new THREE.Group();group.add(cageG);

  // ---------- the cage: a geodesic frame of struts and nodes, and the mirror tiles between them ----------
  const ico=new THREE.IcosahedronGeometry(1,3),ip=ico.attributes.position;
  const verts=[],key=v=>v.toArray().map(x=>Math.round(x*1e4)).join(','),vi=new Map(),tri=[];
  for(let i=0;i<ip.count;i++){const v=new THREE.Vector3().fromBufferAttribute(ip,i).normalize(),k=key(v);
    if(!vi.has(k)){vi.set(k,verts.length);verts.push(v);}tri.push(vi.get(k));}
  const edges=new Map();
  for(let f=0;f<tri.length;f+=3)for(let e=0;e<3;e++){const a=tri[f+e],b=tri[f+(e+1)%3],k=a<b?a+'_'+b:b+'_'+a;edges.set(k,[a,b]);}
  const strutMat=new THREE.MeshPhongMaterial({color:0x3a3326,specular:0xc8a060,shininess:50,flatShading:true});
  const nodeMat=new THREE.MeshPhongMaterial({color:0xb48c3c,specular:0xffe2a0,shininess:70,flatShading:true});
  const APC=0.80;     // cos of the aperture's half-angle: the bow-facing cap of the cage that opens to fire
  const Y=new THREE.Vector3(0,1,0);
  const strutsMain=[],strutsAp=[];
  for(const [a,b] of edges.values()){
    const A=verts[a],B=verts[b],L=A.distanceTo(B),m=new THREE.Mesh(new THREE.CylinderGeometry(0.0055,0.0055,L,5,1,true),strutMat);
    m.position.copy(A).add(B).multiplyScalar(0.5);m.quaternion.setFromUnitVectors(Y,B.clone().sub(A).normalize());
    (m.position.clone().normalize().x>APC-0.02?strutsAp:strutsMain).push(m);
  }
  const nodes=verts.map(v=>{const m=new THREE.Mesh(new THREE.OctahedronGeometry(0.012,0),nodeMat);m.position.copy(v);return m;});
  const sMain=mergeParts(THREE,strutsMain.concat(nodes.filter(n=>n.position.x<=APC-0.02)),strutMat);
  // the nodes are merged with the struts, in the struts' material; they read as joints at this size
  cageG.add(sMain);
  const apMat=strutMat.clone();apMat.transparent=true;
  const sAp=mergeParts(THREE,strutsAp,apMat);cageG.add(sAp);
  // the tiles: every face of the frame, shrunk off its edges, a field more than a plate (you can see the hole through
  // it). In the shader the tiles of the aperture fold away to their centres as it opens.
  {
    const pos=[],cen=[];
    for(let f=0;f<tri.length;f+=3){
      const a=verts[tri[f]],b=verts[tri[f+1]],c=verts[tri[f+2]],C=a.clone().add(b).add(c).multiplyScalar(1/3);
      for(const v of [a,b,c]){const p=v.clone().lerp(C,0.12).normalize().multiplyScalar(0.997);pos.push(p.x,p.y,p.z);cen.push(C.x,C.y,C.z);}
    }
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));
    g.setAttribute('cen',new THREE.Float32BufferAttribute(cen,3));g.computeBoundingSphere();
    var tileU={uOpen:{value:0},uGlow:{value:0},uHit:{value:0},uTime:{value:0},uHeat:{value:0},uMirror:{value:0},uPh:{value:0},uTrem:{value:0},uCool:{value:0}};
    const tm=new THREE.ShaderMaterial({uniforms:tileU,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,
      // the stages, as the tiles show them: the mirror switching on in a front from stern to bow (prep); the mode's
      // m = 1 pattern turning across them, and a ripple each round trip, faster as it grows (charge); the aperture's
      // tiles straining at their latches near the end (uTrem); folding away (fire); cooling through red (uCool)
      vertexShader:`attribute vec3 cen;uniform float uOpen,uTrem,uTime;varying vec3 vN,vW,vC;varying float vAp,vAp0;
void main(){vec3 c=normalize(cen);float ap0=smoothstep(${(APC-0.02).toFixed(3)},${(APC+0.1).toFixed(3)},c.x),ap=ap0*uOpen;
  vec3 p=mix(position,cen,ap)*(1.+0.3*ap);
  p+=c*ap0*uTrem*0.012*sin(uTime*57.+dot(cen,vec3(91.,37.,53.)));
  vN=normalize((modelMatrix*vec4(cen,0.)).xyz);vC=c;vec4 w=modelMatrix*vec4(p,1.);vW=w.xyz;vAp=ap;vAp0=ap0;gl_Position=projectionMatrix*viewMatrix*w;}`,
      fragmentShader:`uniform float uGlow,uHit,uTime,uHeat,uMirror,uPh,uTrem,uCool;varying vec3 vN,vW,vC;varying float vAp,vAp0;
void main(){vec3 V=normalize(cameraPosition-vW);float f=pow(1.-abs(dot(V,vN)),2.);
  float sh=0.5+0.5*sin(uTime*1.7+dot(vN,vec3(13.,7.,11.)));
  float s=0.5+0.5*vC.x,front=uMirror*1.3-s;
  float on=clamp(front/0.22,0.,1.),edge=exp(-pow((front-0.04)/0.05,2.))*step(uMirror,0.995);
  float flick=0.75+0.25*step(0.3,fract(sin(dot(vC,vec3(12.9,78.2,37.7)))*43758.5+uTime*2.3));
  vec3 base=vec3(0.07,0.11,0.22)*(0.3+0.7*f)*(0.6+0.4*sh)*(0.12+0.88*on*mix(flick,1.,uMirror));
  float ct=vC.y,s2=1.-ct*ct,phi=atan(vC.z,vC.x);
  float pat=s2*pow(0.5+0.5*cos(phi-uPh),2.);
  float rip=pow(0.5+0.5*sin(acos(clamp(vC.x,-1.,1.))*9.-uTime*(3.+22.*uHeat)),10.)*uGlow*(1.-uHeat*0.6);
  vec3 hot=mix(vec3(0.35,0.55,1.),vec3(1.,0.92,0.8),uHeat)*uGlow*(0.25+f)*(0.7+0.3*sh)*(0.3+1.6*mix(pat,1.,uHeat*uHeat));
  vec3 strain=vec3(1.,0.85,0.6)*vAp0*uTrem*(0.6+0.4*sin(uTime*40.+phi*6.));
  vec3 ember=vec3(1.,0.3,0.06)*uCool*(0.25+0.75*sh)*(0.4+0.6*f)*(0.6+0.4*pat);
  gl_FragColor=vec4((base+hot+vec3(0.55,0.8,1.)*(edge*1.4+rip*0.5)+strain+ember+vec3(0.7,0.85,1.)*uHit*(0.3+f))*(1.-vAp),1.);}`});
    var tiles=new THREE.Mesh(g,tm);tiles.userData.noWire=true;cageG.add(tiles);
  }

  // ---------- the cage at work: containment rings, the aperture's rim, and arcs to the gimbal ring ----------
  // Three thin rings of light round the cage, on the mode's axes, come up with the mirror and spin faster as the
  // field grows. The aperture's rim heats as the latches strain, and flares as it opens. Near saturation the field
  // stored in the cage is so strong that it arcs to the ring that holds it (the ring is the cage's ground).
  const addM=o=>new THREE.MeshBasicMaterial(Object.assign({transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,opacity:0},o));
  const fieldRings=[[0,0,0],[Math.PI/2,0,0.5],[Math.PI/2,0,-0.5]].map(([x,y,z],i)=>{
    const h=new THREE.Group();h.rotation.set(x,y,z);
    const m=new THREE.Mesh(new THREE.TorusGeometry(1.07+i*0.025,0.0035,6,160),addM({color:0x8fc8ff}));h.add(m);
    // a bead of light that runs round each ring
    const b=new THREE.Mesh(new THREE.SphereGeometry(0.018,10,8),addM({color:0xffffff}));b.position.x=1.07+i*0.025;h.add(b);
    h.traverse(o=>{o.userData.noWire=true;});cageG.add(h);return {h,m,b,sp:(i%2?-1:1)*(1+i*0.4)};});
  const apR=Math.sqrt(1-APC*APC);
  const rim=new THREE.Mesh(new THREE.TorusGeometry(apR,0.008,8,96),addM({color:0xffd6a0}));
  rim.rotation.y=Math.PI/2;rim.position.x=APC;rim.userData.noWire=true;cageG.add(rim);
  const NB=7,NSEG=12,arcPos=new Float32Array(NB*NSEG*2*3);
  const arcG=new THREE.BufferGeometry();arcG.setAttribute('position',new THREE.BufferAttribute(arcPos,3));
  const arcs=new THREE.LineSegments(arcG,new THREE.LineBasicMaterial({color:0xcfe6ff,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false}));
  arcs.frustumCulled=false;arcs.userData.noWire=true;group.add(arcs);
  const RING=o.ringR||1520;let arcT=0;
  function strikeArcs(R){
    const a=new THREE.Vector3(),b=new THREE.Vector3(),p=new THREE.Vector3(),q=new THREE.Vector3();let k=0;
    for(let i=0;i<NB;i++){
      const th=Math.random()*Math.PI*2,lat=(Math.random()-0.5)*0.9;
      a.set(Math.sin(lat)*R*0.3,Math.cos(th)*R*Math.cos(lat),Math.sin(th)*R*Math.cos(lat)).setLength(R*1.02);
      b.set(0,Math.cos(th+(Math.random()-0.5)*0.4)*RING,Math.sin(th+(Math.random()-0.5)*0.4)*RING);
      const L=a.distanceTo(b);p.copy(a);
      for(let j=1;j<=NSEG;j++){const u=j/NSEG;q.copy(a).lerp(b,u);
        if(j<NSEG)q.add(new THREE.Vector3(Math.random()-0.5,Math.random()-0.5,Math.random()-0.5).multiplyScalar(L*0.16*Math.sin(u*Math.PI)));
        arcPos.set([p.x,p.y,p.z,q.x,q.y,q.z],k);k+=6;p.copy(q);}
    }
    arcG.attributes.position.needsUpdate=true;
  }

  // ---------- the hole: a lens the size of the inside of the cage ----------
  const rt=new THREE.WebGLRenderTarget(4,4,{minFilter:THREE.LinearFilter,magFilter:THREE.LinearFilter});
  const LU={uRT:{value:rt.texture},uProj:{value:new THREE.Matrix4()},uView:{value:new THREE.Matrix4()},uHole:{value:new THREE.Vector3()},
    uM:{value:M},uRL:{value:9},uRm:{value:10},uA:{value:st.a},uTime:{value:0},uField:{value:0},uPR:{value:0},uPA:{value:0},
    uFeed:{value:0},uErgo:{value:1},uW:{value:0.27},uPh:{value:0},uMirror:{value:0}};
  const lens=new THREE.Mesh(new THREE.SphereGeometry(1,64,40),new THREE.ShaderMaterial({uniforms:LU,side:THREE.BackSide,
    vertexShader:'varying vec3 vW;void main(){vec4 w=modelMatrix*vec4(position,1.);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}',
    fragmentShader:`
precision highp float;
uniform sampler2D uRT;uniform mat4 uProj,uView;uniform vec3 uHole;
uniform float uM,uRL,uRm,uA,uTime,uField,uPR,uPA,uFeed,uErgo,uW,uPh,uMirror;varying vec3 vW;
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
void main(){
  vec3 ro=(cameraPosition-uHole)/uM,v=normalize(vW-cameraPosition),x=ro;
  if(length(ro)>uRL){float b=dot(ro,v),c=dot(ro,ro)-uRL*uRL,disc=b*b-c;if(disc<0.)discard;x=ro+v*(-b-sqrt(disc));}
  float rp=1.+sqrt(max(0.,1.-uA*uA));
  vec3 J=vec3(0.,uA,0.);                 // J = a M^2, M = 1: the hole turns from +x towards +z... seen from above, clockwise
  float OmH=uA/(2.*rp);
  x+=v*0.12*h21(gl_FragCoord.xy+fract(uTime));   // dither the first step, so the shells do not band
  vec3 hv=cross(x,v);float h2=dot(hv,hv);
  vec3 em=vec3(0.);bool hole=false;
  float rmn=1.-sqrt(max(0.,1.-uA*uA));
  for(int i=0;i<340;i++){
    float r=length(x);
    if(r<rp*1.02){hole=true;break;}
    if(r>uRL+0.02&&dot(x,v)>0.)break;
    float dt=clamp(0.045*r,0.02,0.8);
    float ct=x.y/r,s2=1.-ct*ct,phi=atan(x.z,x.x),eq=s2*s2*s2;
    // the ergosphere: a violet skin, dragged round with the hole
    float rE=1.+sqrt(max(0.,1.-uA*uA*ct*ct));
    em+=vec3(0.42,0.22,1.)*uErgo*exp(-pow((r-rE)/0.07,2.))*(0.35+0.65*pow(0.5+0.5*sin(4.*phi-uTime*OmH*6.+5.*r),3.))*dt*0.55;
    // The trapped mode, TM l = m = 1: Re psi = R(r) sin(th) cos(phi - w t + Phase(r)). Out in the cage R is j_1(w r), a
    // standing wave with one radial lobe and the mirror at its node of slope; close in, the wave goes into the hole as
    // exp(-i (w - m W_H) r*), so its phase winds without end towards the horizon, and because w < m W_H when it is
    // superradiant it winds the OTHER way to a wave being swallowed. Cyan is psi > 0, orange psi < 0, the glow psi^2.
    if(uField>0.001){
      float xr=max(0.05,uW*r),j1=sin(xr)/(xr*xr)-cos(xr)/xr;
      float rs=r+(2.*rp/(rp-rmn))*log(max(1e-4,(r-rp)/2.))-(2.*rmn/(rp-rmn))*log((r-rmn)/2.);
      float psi=j1/0.436*sqrt(s2)*cos(phi-uPh-(uW-OmH)*rs*exp(-(r-rp)/1.5))*smoothstep(rp,rp+0.35,r)*step(r,uRm);
      em+=(psi>0.?vec3(0.3,0.72,1.):vec3(1.,0.45,0.2))*psi*psi*uField*(0.5+2.5*uField)*dt*0.06;
    }
    // matter falling in: a hot swirl in the equator
    if(uFeed>0.001){float d=exp(-pow(x.y/(0.08*r),2.))*smoothstep(rp,rp+0.4,r)*smoothstep(7.,3.,r);
      em+=vec3(1.,0.55,0.2)*uFeed*d*(0.5+0.5*sin(3.*phi-uTime*5./r+5.*log(r)))*dt*2.2/r;}
    // a step: Schwarzschild bending (M = 1), and frame dragging as a gravitomagnetic field
    vec3 n=x/r,B=(3.*dot(J,n)*n-J)/(r*r*r),acc=-3.*h2*x/pow(r,5.)+2.*cross(v,B);
    v+=acc*dt*0.5;x+=v*dt;r=length(x);n=x/r;B=(3.*dot(J,n)*n-J)/(r*r*r);acc=-3.*h2*x/pow(r,5.)+2.*cross(v,B);v+=acc*dt*0.5;
  }
  vec3 bg=vec3(0.);
  if(!hole){
    // the inside of the mirror where the ray leaves: a faint lattice of light, so that the hole has something to
    // lens and its shadow and photon ring show against it
    vec3 d=normalize(x);float th=acos(clamp(d.y,-1.,1.)),ph=atan(d.z,d.x);
    float gx=abs(fract(ph*12./6.2832)-0.5),gy=abs(fract(th*8./3.1416)-0.5),ln=smoothstep(0.46,0.5,max(gx,gy));
    float spark=step(0.985,h21(floor(vec2(ph*40.,th*30.))));
    bg+=(vec3(0.16,0.26,0.6)*(0.25+uField*0.8)*ln+vec3(0.5,0.6,1.)*spark*0.25+vec3(0.025,0.03,0.06))*uMirror;vec4 c=uProj*uView*vec4(uHole+(x+normalize(v)*uRm*1.3)*uM,1.);
    if(c.w>0.){vec2 uv=c.xy/c.w*0.5+0.5;if(uv.x>0.&&uv.x<1.&&uv.y>0.&&uv.y<1.)bg+=texture2D(uRT,uv).rgb;}}
  gl_FragColor=vec4(bg+(1.-exp(-em*1.4)),1.);
}`}));
  lens.userData.noWire=true;group.add(lens);
  lens.userData.info={name:'The hole',info:'A Kerr black hole of '+Math.round(M*1.3466e27/1.898e27)+' Jupiter masses, '+
    Math.round(2*M*rPlus(st.a))+' metres across its horizon. The violet skin is the ergosphere, where nothing can stand still: '+
    'space itself is dragged round faster than light could go the other way. Waves turning with it slower than the '+
    'horizon itself turns (w < m W_H) come back stronger than they went in, and the energy comes out of the hole\'s spin.'};
  // the scene behind the hole, drawn first into the target. It is done from the scene's own onBeforeRender, which
  // three.js calls before it sets up the frame's clipping, so the clipping plane used here cannot leak into the frame.
  const clip=new THREE.Plane(),hw=new THREE.Vector3(),sz=new THREE.Vector2(),fr=new THREE.Frustum(),pm=new THREE.Matrix4(),
        bs=new THREE.Sphere();
  let busy=false;const prevSOB=scene.onBeforeRender;
  scene.onBeforeRender=function(r,s,cam,target){
    if(prevSOB)prevSOB.call(this,r,s,cam,target);
    if(busy||target)return;
    group.updateMatrixWorld(true);lens.getWorldPosition(hw);
    pm.multiplyMatrices(cam.projectionMatrix,cam.matrixWorldInverse);fr.setFromProjectionMatrix(pm);
    bs.set(hw,lens.scale.x);
    lens.visible=fr.intersectsSphere(bs);if(!lens.visible)return;
    busy=true;lens.visible=false;
    renderer.getDrawingBufferSize(sz);const w=Math.max(4,Math.round(sz.x*0.6)),h=Math.max(4,Math.round(sz.y*0.6));
    if(rt.width!==w||rt.height!==h)rt.setSize(w,h);
    clip.normal.copy(hw).sub(cam.position).normalize();clip.constant=-clip.normal.dot(hw);
    const pc=r.clippingPlanes,prt=r.getRenderTarget();
    r.clippingPlanes=[clip];r.setRenderTarget(rt);r.clear();r.render(s,cam);r.setRenderTarget(prt);r.clippingPlanes=pc;
    LU.uProj.value.copy(cam.projectionMatrix);LU.uView.value.copy(cam.matrixWorldInverse);LU.uHole.value.copy(hw);
    lens.visible=true;busy=false;
  };

  // ---------- matter: the Penrose process, and spinning the hole back up ----------
  // Parcels in M units, on paths written down, not integrated: in from the injector on the cage's aft wall, spiralling
  // with the frame dragging into the ergosphere; there a parcel splits, one half falls in on an orbit of negative energy
  // (red, and it never quite arrives: it reddens and freezes on the horizon as seen from outside), the other leaves
  // with more energy than the whole parcel came in with (gold). A parcel fed in whole is co-rotating matter that spins
  // the hole up.
  const NP=48,TR=14,ppos=new Float32Array(NP*TR*3),pcol=new Float32Array(NP*TR*3);
  const pg=new THREE.BufferGeometry();pg.setAttribute('position',new THREE.BufferAttribute(ppos,3));pg.setAttribute('color',new THREE.BufferAttribute(pcol,3));
  const pts=new THREE.Points(pg,new THREE.PointsMaterial({size:M*0.5,map:dotTex(THREE),alphaTest:0.01,vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));
  pts.frustumCulled=false;pts.userData.noWire=true;group.add(pts);
  const parcels=[];let pMode=null,pT0=0;
  function parcelAt(p,t){   // position (M units) and colour of a parcel t seconds after it set off; null when gone
    const rS=1.75,Tin=2.2,Tout=1.3,Tfall=1.6,rm=st.rm*0.97;
    if(t<0)return null;
    if(t<Tin){const u=t/Tin,e=u*u*(3-2*u),r=rm+(rS-rm)*e,ph=Math.PI+p.ph0+2.4*Math.log(rm/r)+p.k*e;
      return {x:r*Math.cos(ph),y:p.y*(r/rm),z:r*Math.sin(ph),c:p.whole?[1,0.62,0.28]:[0.55,0.7,0.9],phEnd:ph};}
    const ph1=Math.PI+p.ph0+2.4*Math.log(rm/rS)+p.k;
    const tt=t-Tin;
    if(p.whole){if(tt>Tfall)return null;const u=tt/Tfall,r=rS+(rPlus(st.a)*1.03-rS)*(1-Math.exp(-4*u)),ph=ph1+6*u;
      return {x:r*Math.cos(ph),y:0,z:r*Math.sin(ph),c:[1*(1-u*0.6),0.5*(1-u),0.2*(1-u)]};}
    if(p.half===0){if(tt>Tfall*1.6)return null;const u=tt/(Tfall*1.6),r=rS+(rPlus(st.a)*1.03-rS)*(1-Math.exp(-5*u)),ph=ph1+7*u;
      return {x:r*Math.cos(ph),y:0,z:r*Math.sin(ph),c:[0.9*(1-u*0.8),0.08,0.12*(1-u)]};}
    if(tt>Tout)return null;
    const u=tt/Tout,r=rS+(rm-rS)*u*u,ph=ph1+0.8+1.6*u;
    return {x:r*Math.cos(ph),y:p.y*0.3*u,z:r*Math.sin(ph),c:[1.6,1.25,0.55]};
  }
  function launch(mode){pMode=mode;pT0=performance.now()/1000;parcels.length=0;
    const n=mode==='feed'?24:16;
    for(let i=0;i<n;i++){const base={t0:i*(mode==='feed'?0.16:0.32),ph0:(Math.random()-0.5)*0.3,y:(Math.random()-0.5)*1.2,k:(Math.random()-0.5)*0.6};
      if(mode==='feed')parcels.push(Object.assign({whole:true},base));
      else{parcels.push(Object.assign({half:0},base));parcels.push(Object.assign({half:1},base));}}}
  function drawParcels(now){
    ppos.fill(0);pcol.fill(0);
    if(!pMode)return;
    const t=now-pT0;let alive=false,k=0;
    for(const p of parcels){if(k>=NP)break;
      for(let j=0;j<TR;j++){const q=parcelAt(p,t-p.t0-j*0.03);const o=(k*TR+j)*3;
        if(q){ppos[o]=q.x;ppos[o+1]=q.y;ppos[o+2]=q.z;const f=1-j/TR;pcol[o]=q.c[0]*f;pcol[o+1]=q.c[1]*f;pcol[o+2]=q.c[2]*f;alive=true;}}
      k++;}
    pg.attributes.position.needsUpdate=true;pg.attributes.color.needsUpdate=true;
    if(!alive&&t>1)pMode=null;
  }
  pts.scale.setScalar(M);

  // ---------- the moving parts, every frame ----------
  const tAp0=performance.now()/1000;
  function frame(now,dt){
    st.rm+=(st.rmTo-st.rm)*Math.min(1,dt*1.1);
    const R=st.rm*M;
    cageG.scale.setScalar(R);
    // the lens works in units of the hole's PRESENT mass, which falls as the bomb takes energy out of it
    lens.scale.setScalar(R*0.965);LU.uM.value=M*st.mass;LU.uRL.value=st.rm*0.965/st.mass;LU.uRm.value=st.rm/st.mass;
    LU.uW.value=EM_TM11/st.rm*st.mass;LU.uPh.value=st.ph;LU.uMirror.value=st.mirror;tileU.uMirror.value=st.mirror;
    LU.uA.value=st.a;LU.uTime.value=now-tAp0;LU.uField.value=st.field;LU.uPR.value=st.pulseR;LU.uPA.value=st.pulseA;
    LU.uFeed.value=st.feed;LU.uErgo.value=st.ergo;
    tileU.uOpen.value=st.open;tileU.uGlow.value=Math.min(1.4,st.glow);tileU.uHit.value=st.hit;tileU.uTime.value=now-tAp0;tileU.uHeat.value=Math.min(1,st.field);
    sAp.material.opacity=1-st.open;sAp.visible=st.open<0.98;sAp.scale.setScalar(1+0.25*st.open);
    tileU.uPh.value=st.ph;tileU.uTrem.value=st.trem;tileU.uCool.value=st.cool;
    // the working parts
    const fr=st.field;
    for(const r of fieldRings){r.h.rotation.x+=dt*r.sp*(0.15+5*fr);r.m.material.opacity=st.mirror*(0.12+0.7*fr)*(1-st.open*0.8);
      r.b.material.opacity=st.mirror*(0.3+0.7*fr);r.m.material.color.setRGB(0.55+0.45*fr,0.78+0.22*fr,1);r.b.parent.rotation.z+=0;}
    const rimHeat=Math.max(st.trem,st.open*(1-st.open)*4);
    rim.material.opacity=Math.min(1,rimHeat*(0.8+0.2*Math.sin(now*37))+st.cool*0.5);
    rim.material.color.setRGB(1,0.75+0.25*rimHeat,0.5+0.5*rimHeat);rim.scale.setScalar(1+0.15*st.open);
    arcT-=dt;if(st.arcs>0.01&&arcT<=0){strikeArcs(R);arcT=0.04+Math.random()*0.09;}
    arcs.material.opacity=st.arcs>0.01?st.arcs*(0.4+0.6*Math.random()):0;
    // the cage shudders when the mode in it is strong
    const sh=st.shake;cageG.position.set((Math.random()-0.5)*sh*R*0.006,(Math.random()-0.5)*sh*R*0.006,(Math.random()-0.5)*sh*R*0.006);
    drawParcels(now);
    if(pMode==='penrose')st.a=Math.max(0.2,st.a-dt*0.004);
    if(pMode==='feed'){st.a=Math.min(0.99,st.a+dt*0.05);st.mass=Math.min(1,st.mass+dt*0.02);st.feed=Math.min(1,st.feed+dt*2);}else st.feed=Math.max(0,st.feed-dt*0.8);
  }

  const MASS_KG=M*1.3466e27;   // c^2 / G, kg per metre
  return {group,cage:cageG,lens,st,M,frame,
    penrose:()=>launch('penrose'),spinUp:()=>launch('feed'),
    setRm:rm=>{st.rmTo=Math.max(st.rmMin,Math.min(st.rmMax,rm));},
    unstable:rm=>modeW(rm==null?st.rm:rm)<MODE_M*omegaH(st.a)/st.mass,
    threshold:()=>thresholdRm(st.a,st.mass),
    radius:()=>st.rm*M,
    joules:da=>da*MASS_KG*8.98755e16,
    massKg:MASS_KG,
    pickables:[lens],
  };
}
