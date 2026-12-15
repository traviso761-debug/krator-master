// The strike: warheads fall on the valleys round the mountain. Each comes in on a re-entry trail from the north-east and
// bursts a few hundred metres up: a flash, a fireball that cools white to orange to red as it rises, a condensation
// shell, a cap of ice cloud (the pileus) over it for a few seconds. The shock front runs out along the ground as a wall
// of dust, fast at first and slowing; where it passes the forest goes down, laid flat away from the burst, and inside
// the thermal radius the trees are charred before it comes. When it reaches the camera the view shakes; when it reaches
// the mountain the town under it shakes and its sky flickers. Then the mushroom: a stem drawing dust up, a rolling cap
// with its lobes, a base surge; and after it scorched ground (ash in the middle, brown round it), fires, and their
// smoke going up in columns, the fuel farm by the airfield among them. The air outside turns a brown haze.
// Everything is a function of the time since launch (s): launch(s0) starts at s0 seconds in, reset() takes it all away
// and puts the forest back (the lights, the fog and the sky screen are set fresh each frame by paradise.js before tick).
import {mountH,ZC,ss,hash2,XP,PORTAL,rho} from './shape.js';
import {STRIKE,FRONT,front,reach,fireAt} from './strike.js';

const NOISE=`
float h3(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float vn(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);
  return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fb(vec3 p){return (0.5*vn(p)+0.25*vn(p*2.03)+0.125*vn(p*4.1)+0.0625*vn(p*8.2))/0.9375;}`;
// the normal of a mesh scaled unevenly (a tall stem): the inverse transpose, M·(n/s²)
const NRM='mat3 mm=mat3(modelMatrix);vec3 n=normalize(mm*(normal/vec3(dot(mm[0],mm[0]),dot(mm[1],mm[1]),dot(mm[2],mm[2]))));';

// [x, z, burst height, yield (scales the cloud and the radii), seconds after launch it bursts]
const TARGETS=[[-6900,140,520,1.0,6],[5400,-4300,680,1.15,8.5],[-2600,6900,600,0.95,10.5],[7300,3600,820,1.25,12.8],[-1500,-8300,560,1.05,15]];

export function nukes(P,{scene,camera,forest}){
  const {THREE}=P,G=new THREE.Group();G.visible=false;scene.add(G);G.userData.noWire=true;
  const soft=P.TW.soft;
  const smokeMat=(col,glowCol)=>new THREE.ShaderMaterial({transparent:true,depthWrite:false,
    uniforms:{uT:{value:0},uSun:{value:new THREE.Vector3(0,1,0)},uDay:{value:1},uGlow:{value:new THREE.Vector3()},uGlowK:{value:0},uGlowR:{value:800},
      uOp:{value:1},uRim:{value:0},uCol:{value:new THREE.Color(col)},uGCol:{value:new THREE.Color(glowCol)},uAmp:{value:60},uNS:{value:300},uRoll:{value:new THREE.Vector3(0,-1,0)}},
    vertexShader:NOISE+`uniform float uT,uAmp,uNS;uniform vec3 uRoll;varying vec3 vW,vN;varying float vD;
      void main(){vec4 w=modelMatrix*vec4(position,1.0);${NRM}
        float d=fb(w.xyz/uNS+uRoll*uT*0.04);w.xyz+=n*uAmp*(d-0.45)*2.0;vW=w.xyz;vN=n;vD=d;gl_Position=projectionMatrix*viewMatrix*w;}`,
    fragmentShader:NOISE+`uniform float uT,uDay,uGlowK,uGlowR,uOp,uNS,uRim;uniform vec3 uSun,uGlow,uCol,uGCol;varying vec3 vW,vN;varying float vD;
      void main(){vec3 n=normalize(vN),v=normalize(cameraPosition-vW);float fine=fb(vW/(uNS*0.35)+vec3(0.0,-uT*0.03,0.0));
        float lit=(0.28+0.72*max(0.0,dot(n,normalize(uSun))))*uDay+0.07;vec3 c=uCol*lit*(0.7+0.5*fine);
        float g=uGlowK*exp(-max(0.0,distance(vW,uGlow)-uGlowR*0.4)/uGlowR);c+=uGCol*g*(0.6+0.6*vD);
        float mu=abs(dot(n,v)),a=uOp*mix(smoothstep(0.02,0.45,mu),pow(1.0-mu,3.0),uRim)*smoothstep(0.15,0.55,fine+0.25*vD);
        gl_FragColor=vec4(c,a);}`});
  const fireMat=()=>new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,
    uniforms:{uT:{value:0},uK:{value:1},uOp:{value:1}},
    vertexShader:NOISE+`uniform float uT;varying vec3 vW,vN;varying float vD;
      void main(){vec4 w=modelMatrix*vec4(position,1.0);${NRM}float d=fb(position*5.0+vec3(0.0,-uT*0.6,0.0));
        w.xyz+=n*length(mm*vec3(1,0,0))*0.12*(d-0.5);vW=w.xyz;vN=n;vD=d;gl_Position=projectionMatrix*viewMatrix*w;}`,
    fragmentShader:`uniform float uK,uOp;varying vec3 vW,vN;varying float vD;
      vec3 bb(float k){return clamp(vec3(k*3.0,k*3.0-0.9,k*3.0-1.9),0.0,1.0);}
      void main(){vec3 n=normalize(vN),v=normalize(cameraPosition-vW);float mu=abs(dot(n,v));
        float k=uK*(0.35+1.0*vD*vD)*(0.55+0.6*mu);gl_FragColor=vec4(bb(k)*(0.35+0.8*uK)*(0.4+0.6*mu)*uOp,1.0);}`});
  // the scorch, multiplied over the ground: grey ash in the middle, burnt brown round it, in patches
  const scorchMat=()=>new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.MultiplyBlending,premultipliedAlpha:true,
    polygonOffset:true,polygonOffsetFactor:-4,polygonOffsetUnits:-4,uniforms:{uK:{value:0}},
    vertexShader:`attribute float aK;varying float vK;varying vec3 vW;void main(){vK=aK;vW=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}`,
    fragmentShader:NOISE+`uniform float uK;varying float vK;varying vec3 vW;void main(){float n=fb(vec3(vW.xz/380.0,1.7))-0.5,k=vK*uK;
      vec3 c=mix(vec3(1.0),vec3(0.62,0.46,0.3),smoothstep(0.02,0.3,k+0.25*n));c=mix(c,vec3(0.3,0.28,0.27),smoothstep(0.45,0.8,k+0.3*n));
      gl_FragColor=vec4(c,1.0);}`});
  // the shock front's wall of dust: a curtain on the ground, its foot at the front, thinning upward
  const bandMat=()=>new THREE.ShaderMaterial({transparent:true,depthWrite:false,side:THREE.DoubleSide,uniforms:{uOp:{value:0},uDay:{value:1},uT:{value:0}},
    vertexShader:`attribute float aV;varying float vV;varying vec3 vW;void main(){vV=aV;vW=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}`,
    fragmentShader:NOISE+`uniform float uOp,uDay,uT;varying float vV;varying vec3 vW;void main(){float n=fb(vec3(vW.x/160.0,vW.y/120.0-uT*0.2,vW.z/160.0));
      float a=uOp*pow(1.0-vV,1.4)*smoothstep(0.25,0.6,n+0.35*(1.0-vV));gl_FragColor=vec4(vec3(0.62,0.53,0.42)*(0.18+0.82*uDay)*(0.75+0.4*n),a);}`});

  const SPH=new THREE.SphereGeometry(1,48,24),TOR=new THREE.TorusGeometry(1,0.42,18,56).rotateX(Math.PI/2),
    STEM=new THREE.LatheGeometry(Array.from({length:25},(_,k)=>{const y=k/24;return new THREE.Vector2(0.5+0.9*Math.pow(1-y,5)+0.9*Math.pow(y,7),y);}),32),
    SKIRT=new THREE.TorusGeometry(1,0.3,12,56).rotateX(Math.PI/2);
  const NA=120,RS=46,RSTEP=200,SR=26;     // heights on NA rays every RSTEP m out to (RS-1)·RSTEP (the front's reach); the scorch out to SR
  const NPL=6,NPF=16;                      // NPF puffs in each column                            // smoke columns from the fires round each burst
  const W=TARGETS.map(([x,z,hb,Y,land],i)=>{
    const o={x,z,hb,Y,land,gy:0};
    o.fire=new THREE.Mesh(SPH,fireMat());o.fire.renderOrder=6;
    o.halo=new THREE.Sprite(new THREE.SpriteMaterial({map:soft,color:0xfff4e0,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,fog:false}));o.halo.renderOrder=7;
    o.shell=new THREE.Mesh(SPH,smokeMat(0xf4f4f0,0xffffff));o.shell.renderOrder=5;
    o.pileus=new THREE.Mesh(SPH,smokeMat(0xf8f8f6,0xffd8b0));o.pileus.renderOrder=5;
    o.cap=new THREE.Mesh(SPH,smokeMat(0x8e7e72,0xff6a20));o.roll=new THREE.Mesh(TOR,smokeMat(0x806e62,0xff5a18));o.stem=new THREE.Mesh(STEM,smokeMat(0x76685e,0xff7a30));
    o.lobes=[];for(let k=0;k<9;k++){const m=new THREE.Mesh(SPH,o.cap.material);const a=k/7*Math.PI*2+i*0.7;o.lobes.push([m,k<7?Math.cos(a)*0.62:(k-7.5)*0.5,k<7?-0.05+0.2*hash2(k,i):0.32,k<7?Math.sin(a)*0.62:0.1,k<7?0.42+0.12*hash2(i,k):0.5]);m.renderOrder=4;}
    o.skirt=new THREE.Mesh(SKIRT,smokeMat(0xa89a86,0xff8a40));o.cap.renderOrder=4;o.roll.renderOrder=3;o.stem.renderOrder=2;o.skirt.renderOrder=1;
    o.plumeMat=smokeMat(0x4a443e,0xff6a20);o.plumes=[];
    o.parts=[o.fire,o.halo,o.shell,o.pileus,o.cap,o.roll,o.stem,o.skirt,...o.lobes.map(l=>l[0])];
    for(const m of o.parts){m.frustumCulled=false;G.add(m);}
    // the warhead coming in: from the north-east, steep
    const a=0.7+i*0.11,dx=Math.cos(a)*0.45,dz=Math.sin(a)*0.45,dy=1,L=Math.hypot(dx,dy,dz);o.dir=[dx/L,dy/L,dz/L];
    return o;});
  const NH=W.length,HP=new Float32Array(NH*3),TP=new Float32Array(NH*6),TC=new Float32Array(NH*6);
  for(let i=0;i<NH;i++)TC.set([1,0.9,0.7,0.15,0.08,0.04],i*6);
  const hg=new THREE.BufferGeometry();hg.setAttribute('position',new THREE.BufferAttribute(HP,3));
  const heads=new THREE.Points(hg,new THREE.PointsMaterial({map:soft,size:420,color:0xfff0d0,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,fog:false}));
  const tg=new THREE.BufferGeometry();tg.setAttribute('position',new THREE.BufferAttribute(TP,3));tg.setAttribute('color',new THREE.BufferAttribute(TC,3));
  const trails=new THREE.LineSegments(tg,new THREE.LineBasicMaterial({vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,fog:false}));
  for(const m of [heads,trails]){m.frustumCulled=false;G.add(m);}

  W.forEach((o,i)=>STRIKE.uB.value.set([o.x,o.z,o.Y,o.land],i*4));
  const landFires=new THREE.Points(new THREE.BufferGeometry(),new THREE.PointsMaterial());landFires.frustumCulled=false;G.add(landFires);
  // the pall: the smoke of it all spread into a ceiling over the valleys, brown, with holes in it
  const pall=new THREE.Mesh(new THREE.PlaneGeometry(44000,48000,1,1).rotateX(-Math.PI/2),new THREE.ShaderMaterial({transparent:true,depthWrite:false,side:THREE.DoubleSide,
    uniforms:{uK:{value:0},uDay:{value:1},uT:{value:0}},
    vertexShader:`varying vec3 vW;void main(){vec4 w=modelMatrix*vec4(position,1.0);vW=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}`,
    fragmentShader:NOISE+`uniform float uK,uDay,uT;varying vec3 vW;void main(){float n=fb(vec3(vW.xz/2600.0+vec2(uT*0.0004,0.0),0.3)),e=1.0-smoothstep(14000.0,21000.0,length(vW.xz));
      float a=uK*e*smoothstep(0.3,0.65,n+0.25*uK);gl_FragColor=vec4(vec3(0.3,0.24,0.19)*(0.15+0.85*uDay)*(0.7+0.5*n),a*0.92);}`}));
  pall.position.set(0,7400,ZC);pall.renderOrder=9;pall.frustumCulled=false;G.add(pall);
  // ash falling round the camera, outside
  const NASH=2500,AP=new Float32Array(NASH*3),A0=new Float32Array(NASH*3);for(let k=0;k<NASH;k++)A0.set([hash2(k,301),hash2(k,303),hash2(k,307)],k*3);
  const ag=new THREE.BufferGeometry();ag.setAttribute('position',new THREE.BufferAttribute(AP,3));
  const ash=new THREE.Points(ag,new THREE.PointsMaterial({map:soft,color:0x8a8480,size:3,transparent:true,depthWrite:false,opacity:0}));ash.frustumCulled=false;G.add(ash);
  const hAt=(o,t,r)=>{const fa=((t/(Math.PI*2))%1+1)%1*NA,a=Math.floor(fa)%NA,f=Math.min(RS-1.001,r/RSTEP),j=Math.floor(f),u=f-j;return o.H[a][j]*(1-u)+o.H[a][j+1]*u;};
  // the ground, and the forest's fate: worked out the first time they are needed (the heights cost a little), then kept
  let ground=false,FO=null;
  function makeGround(){ground=true;
    W.forEach((o,i)=>{const Hm=[];for(let a=0;a<NA;a++){const t=a/NA*Math.PI*2,row=[];for(let r=0;r<RS;r++)row.push(mountH(o.x+Math.cos(t)*r*RSTEP,o.z+Math.sin(t)*r*RSTEP));Hm.push(row);}
      o.H=Hm;o.gy=Hm[0][0];
      // the dust thrown up behind the front: three rows on each ray
      const nd=NA*3;o.dP=new Float32Array(nd*3);const dg=new THREE.BufferGeometry();dg.setAttribute('position',new THREE.BufferAttribute(o.dP,3));
      o.dust=new THREE.Points(dg,new THREE.PointsMaterial({map:soft,size:300,color:0xa89478,transparent:true,depthWrite:false,opacity:0}));
      // the wall at the front: NA+1 columns of 5 rows, laid on the ground each frame
      const BP=new Float32Array((NA+1)*5*3),BV=new Float32Array((NA+1)*5),BI=[];for(let a=0;a<=NA;a++)for(let k=0;k<5;k++)BV[a*5+k]=k/4;
      for(let a=0;a<NA;a++)for(let k=0;k<4;k++){const p=a*5+k,q=p+5;BI.push(p,q,p+1,p+1,q,q+1);}
      const bg=new THREE.BufferGeometry();bg.setAttribute('position',new THREE.BufferAttribute(BP,3));bg.setAttribute('aV',new THREE.BufferAttribute(BV,1));bg.setIndex(BI);
      o.band=new THREE.Mesh(bg,bandMat());o.band.renderOrder=8;o.bP=BP;
      // the scorch
      const SA=NA*2,Pp=[],K=[],I=[];for(let a=0;a<=SA;a++)for(let r=0;r<SR;r++){const t=a/SA*Math.PI*2,rr=r*RSTEP*(r?0.94+0.12*hash2(a%SA,r+i*101):0),xx=o.x+Math.cos(t)*rr,zz=o.z+Math.sin(t)*rr;
          Pp.push(xx,(a%2===0&&rr===r*RSTEP?Hm[(a/2)%NA][r]:mountH(xx,zz))+3,zz);K.push(Math.pow(1-ss(0,(SR-1)*RSTEP*0.95*o.Y,rr),0.8)*(0.8+0.2*hash2(a,r*3)));}
      for(let a=0;a<SA;a++)for(let r=0;r<SR-1;r++){const p=a*SR+r,q=p+SR;I.push(p,q,p+1,p+1,q,q+1);}
      const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.Float32BufferAttribute(Pp,3));sg.setAttribute('aK',new THREE.Float32BufferAttribute(K,1));sg.setIndex(I);
      o.scorch=new THREE.Mesh(sg,scorchMat());o.scorch.renderOrder=0;
      // the fires: points on the ground, most near the middle, and a glow on the burning ground
      const nf=420,FP=new Float32Array(nf*3);for(let k=0;k<nf;k++){const a=Math.floor(hash2(k,17+i*101)*NA),r=2+Math.floor(Math.pow(hash2(k,29+i*101),1.6)*(SR-4));
        const jr=(r+hash2(k,41)-0.5)*RSTEP,ja=(a+hash2(k,43))/NA*6.283;FP.set([o.x+Math.cos(ja)*jr,o.H[a][r]+8,o.z+Math.sin(ja)*jr],k*3);}
      const fg=new THREE.BufferGeometry();fg.setAttribute('position',new THREE.BufferAttribute(FP,3));
      o.fires=new THREE.Points(fg,new THREE.PointsMaterial({map:soft,size:160,color:0xff7a28,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:0}));
      o.burn=new THREE.Mesh(sg,new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,polygonOffset:true,polygonOffsetFactor:-5,polygonOffsetUnits:-5,uniforms:{uK:{value:0},uT:{value:0}},
        vertexShader:`attribute float aK;varying float vK;varying vec3 vW;void main(){vK=aK;vW=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}`,
        fragmentShader:NOISE+`uniform float uK,uT;varying float vK;varying vec3 vW;void main(){float n=fb(vec3(vW.xz/180.0,uT*0.15));float f=smoothstep(0.55,0.8,n)*vK*vK*(0.8+0.2*sin(uT*7.0+n*20.0));
          gl_FragColor=vec4(vec3(1.0,0.38,0.08)*f*uK,1.0);}`}));o.burn.renderOrder=1;
      // the smoke columns: from fires out in the burnt ground; the first burst's include the airfield's fuel farm
      for(let k=0;k<NPL;k++){let px,pz,py;
        if(i===0&&k===0){px=XP-450;pz=PORTAL.zc-140;py=mountH(px,pz);}
        else{const a=Math.floor(hash2(k,61+i*7)*NA),r=6+Math.floor(hash2(k,67+i*7)*(SR-10));px=o.x+Math.cos(a/NA*6.283)*r*RSTEP;pz=o.z+Math.sin(a/NA*6.283)*r*RSTEP;py=o.H[a][r];}
        const puffs=[];for(let j=0;j<NPF;j++){const m=new THREE.Mesh(SPH,o.plumeMat);m.renderOrder=3;puffs.push(m);}o.plumes.push({x:px,y:py,z:pz,puffs,sz:0.6+0.6*hash2(k,i*13+5),big:(i===0&&k===0)?1.6:1,ph:hash2(k,i+77)});}
      o.ground=[o.dust,o.band,o.scorch,o.fires,o.burn,...o.plumes.flatMap(p=>p.puffs)];
      for(const m of o.ground){m.frustumCulled=false;m.visible=false;G.add(m);}});
    // the forest: for each tree the burst that does it most harm, when its heat and its front arrive, and how hard
    const F=forest&&forest();if(F){const T=F.T,n=T.length,mesh=F.mesh,idx=[],tC=[],tA=[],tF=[],ch=[],ang=[],ax=[];
      for(let k=0;k<n;k++){const [x,,z]=T[k];let best=null,bq=1e9,f=Infinity;for(const o of W){const d=Math.hypot(x-o.x,z-o.z),q=d/o.Y;if(q<bq){bq=q;best=[o,d];}f=Math.min(f,o.land+fireAt(d,o.Y));}
        const [o,d]=best,q=d/(FRONT*o.Y);if(q>0.66&&f===Infinity)continue;
        idx.push(k);tC.push(q<0.66?o.land+0.3+hash2(k,3)*0.4:Infinity);tA.push(q<0.66?o.land+reach(d,o.Y):Infinity);tF.push(f+hash2(k,11)*40);ch.push(1-ss(0.18,0.5,q));
        ang.push(q<0.66?Math.min(1.5,(1-ss(0.3,0.64,q))*1.45+0.15*(hash2(k,7)-0.5)):0);const ux=(x-o.x)/(d||1),uz=(z-o.z)/(d||1);ax.push([uz,0,-ux]);}
      FO={mesh,T,idx,tC,tA,tF,ch,ang,ax,M0:mesh.instanceMatrix.array.slice(),C0:mesh.instanceColor?mesh.instanceColor.array.slice():null,st:new Uint8Array(idx.length)};}
    // fires all over the land outside, each lit when the spreading fire reaches it and burning for ten to twenty minutes
    {const NF=4000,FP=new Float32Array(NF*3),FT0=new Float32Array(NF),R0=new Float32Array(NF);let n=0;
      for(let k=0;n<NF&&k<NF*3;k++){const x=-9800+19600*hash2(k,201),z=-11800+22600*hash2(k,203),h=mountH(x,z);if(rho(x,z)<1.02&&h<260)continue;
        let t=Infinity;for(const o of W)t=Math.min(t,o.land+fireAt(Math.hypot(x-o.x,z-o.z),o.Y));if(t===Infinity)continue;
        FP.set([x,h+6,z],n*3);FT0[n]=t+hash2(k,207)*60;R0[n]=600+600*hash2(k,209);n++;}
      const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(FP.subarray(0,n*3),3));g.setAttribute('aT',new THREE.BufferAttribute(FT0.subarray(0,n),1));g.setAttribute('aL',new THREE.BufferAttribute(R0.subarray(0,n),1));
      landFires.material=new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,uniforms:{uS:{value:0},uMap:{value:soft},uNight:{value:0}},
        vertexShader:`attribute float aT,aL;uniform float uS,uNight;varying float vA;void main(){vec4 mv=modelViewMatrix*vec4(position,1.0);float age=uS-aT;
          vA=step(0.0,age)*(1.0-smoothstep(aL*0.7,aL,age))*(0.7+0.3*sin(uS*7.0+aT));gl_PointSize=(90.0+90.0*uNight)*600.0/max(1.0,-mv.z);gl_Position=projectionMatrix*mv;}`,
        fragmentShader:`uniform sampler2D uMap;varying float vA;void main(){float a=texture2D(uMap,gl_PointCoord).a*vA;gl_FragColor=vec4(vec3(1.0,0.45,0.1)*a,1.0);}`});
      landFires.geometry=g;}}

  // the flash on the screen, outside
  const veil=document.createElement('div');Object.assign(veil.style,{position:'fixed',inset:'0',background:'#fff8ec',opacity:'0',pointerEvents:'none',zIndex:'5'});document.body.appendChild(veil);

  let on=false,s=0;
  const unburn=()=>{STRIKE.uS.value=-1;};
  const restoreForest=()=>{if(!FO)return;FO.mesh.instanceMatrix.array.set(FO.M0);FO.mesh.instanceMatrix.needsUpdate=true;if(FO.C0){FO.mesh.instanceColor.array.set(FO.C0);FO.mesh.instanceColor.needsUpdate=true;}FO.st.fill(0);};
  const out={active:()=>on,time:()=>s,
    launch(s0=0){if(!ground)makeGround();restoreForest();on=true;s=s0;G.visible=true;},
    reset(){on=false;s=0;G.visible=false;unburn();veil.style.opacity='0';scene.position.set(0,0,0);restoreForest();}};
  const fogC=new THREE.Color(),haze=new THREE.Color(0.46,0.33,0.24),m4=new THREE.Matrix4(),q4=new THREE.Quaternion(),v3=new THREE.Vector3(),s3=new THREE.Vector3(),a3=new THREE.Vector3(),cc=new THREE.Color();
  // the forest as the heat and the front reach each tree: charred, then laid down away from the burst
  const CH1=new THREE.Color(0.3,0.2,0.1),CH2=new THREE.Color(0.05,0.045,0.04);
  function tickForest(){if(!FO)return;const {mesh,T,idx,tC,tA,tF,ch,ang,ax,st,C0}=FO;let dm=false,dc=false;
    const pose=(j,k)=>{const p=T[k],b=st[j];a3.set(...ax[j]).normalize();q4.setFromAxisAngle(a3,b&2?ang[j]:0);const thin=b&4?0.45:1,tall=(b&4)||ch[j]>0.7?0.65:1;
      m4.compose(v3.set(p[0],p[1]-1,p[2]),q4,s3.set(p[3]*thin,16*p[3]*tall,p[3]*thin));mesh.setMatrixAt(k,m4);dm=true;};
    for(let j=0;j<idx.length;j++){const k=idx[j],b=st[j];if(b===7)continue;
      if(!(b&1)&&s>=tC[j]){st[j]|=1;if(C0&&ch[j]>0){const c=ch[j];cc.setRGB(C0[k*3],C0[k*3+1],C0[k*3+2]).lerp(CH1,Math.min(1,c*2)).lerp(CH2,Math.max(0,c*2-1));mesh.setColorAt(k,cc);dc=true;}}
      if(!(b&2)&&s>=tA[j]){st[j]|=2;pose(j,k);}
      if(!(b&4)&&s>=tF[j]){st[j]|=4;if(C0){cc.copy(CH2);mesh.setColorAt(k,cc);dc=true;}pose(j,k);}
      if(tC[j]===Infinity&&!(st[j]&1))st[j]|=1;if(tA[j]===Infinity&&!(st[j]&2))st[j]|=2;}
    if(dm)mesh.instanceMatrix.needsUpdate=true;if(dc)mesh.instanceColor.needsUpdate=true;}
  // tick: after paradise.js has set the lights, the fog and the sky screen for this frame;
  // L={sd,day,night,sun,hemi,fog,inside,screen}
  out.tick=(dt,L)=>{if(!on)return;s+=dt;let flash=0,hz=0,shake=0;
    const cp=camera.position;
    for(let i=0;i<W.length;i++){const o=W[i],tau=s-o.land,Y=o.Y,bx=o.x,bz=o.z,by=o.gy+o.hb;
      // coming in: 9 km of trail, the last 6 s
      {const f=Math.max(0,-tau)/6,len=9000*Math.min(1,f+0.15),hx=bx+o.dir[0]*9000*f,hy=by+o.dir[1]*9000*f,hz2=bz+o.dir[2]*9000*f,vis=tau<0&&f<=1;
        HP.set(vis?[hx,hy,hz2]:[0,-1e5,0],i*3);TP.set(vis?[hx,hy,hz2,hx+o.dir[0]*len*0.25,hy+o.dir[1]*len*0.25,hz2+o.dir[2]*len*0.25]:[0,-1e5,0,0,-1e5,0],i*6);}
      const live=tau>=0;for(const m of o.parts)m.visible=live;for(const m of o.ground)m.visible=live;
      if(!live)continue;
      const fl=Math.exp(-tau*2.2);flash=Math.max(flash,fl);hz=Math.max(hz,ss(3,120,tau));
      const rf=front(tau,Y);
      // the shake where the camera is (or, inside, where the mountain is): a jolt when the front arrives, dying away
      {const d=Math.hypot(cp.x-bx,cp.z-bz),ta=reach(Math.max(0,d-150),Y);if(tau>ta)shake+=Math.exp(-(tau-ta)*2.2)*Math.min(1.6,5000/Math.max(d,800))*Y;}
      const capY=by+5600*Y*(1-Math.exp(-tau/38)),capR=(260+1500*Y*(1-Math.exp(-tau/45)))*(1+0.0004*Math.max(0,tau-120));
      const drift=6*Math.max(0,tau-20);
      // the fireball
      {const r=(80+520*Y*(1-Math.exp(-tau*2.5)))*(1-0.55*ss(8,40,tau)),y=by+(capY-by)*ss(0,30,tau)*0.92;
        o.fire.position.set(bx+drift*ss(20,60,tau),y,bz);o.fire.scale.set(r,r*(1-0.25*ss(4,20,tau)),r);
        const k=Math.max(0.12,Math.exp(-tau/9));o.fire.material.uniforms.uK.value=k;o.fire.material.uniforms.uT.value=tau;o.fire.material.uniforms.uOp.value=1-ss(30,70,tau);
        o.halo.position.copy(o.fire.position);const hs=9000*fl+1200*k;o.halo.scale.set(hs,hs,1);o.halo.material.opacity=Math.min(1,0.25+fl);
        o.glow=o.fire.position;o.glowK=1.6*Math.max(Math.exp(-tau/20),0.18*(1-ss(90,400,tau)));}
      // the condensation shell, the first seconds; the pileus, a thin cap of ice cloud pushed up over the rising fireball
      {const r=Math.min(rf,380*tau)+200;o.shell.position.set(bx,by,bz);o.shell.scale.set(r,r*0.85,r);o.shell.visible=tau<5;
        const u=o.shell.material.uniforms;u.uOp.value=0.7*ss(0.2,0.8,tau)*(1-ss(1.8,4.5,tau));u.uRim.value=1;u.uNS.value=r*0.5;u.uAmp.value=r*0.03;}
      {const op=0.45*ss(3,6,tau)*(1-ss(10,18,tau));o.pileus.visible=op>0.01;o.pileus.position.set(bx,capY+capR*0.62+200,bz);o.pileus.scale.set(capR*1.35,capR*0.07+30,capR*1.35);
        const u=o.pileus.material.uniforms;u.uOp.value=op;u.uNS.value=capR*0.5;u.uAmp.value=capR*0.02;u.uSun.value.copy(L.sd).setY(Math.max(L.sd.y,0.05));u.uDay.value=0.12+0.88*L.day;u.uGlow.value.copy(o.glow);u.uGlowK.value=o.glowK*0.6;u.uGlowR.value=capR;}
      // the cap and its lobes, the rolling ring, the stem, the surge round its foot
      {const op=ss(0.8,6,tau)*(1-0.35*ss(300,900,tau));
        o.cap.position.set(bx+drift,capY,bz);o.cap.scale.set(capR*0.9,capR*0.55,capR*0.9);
        for(const [m,lx,ly,lz,lr] of o.lobes){m.position.set(bx+drift+lx*capR,capY+ly*capR,bz+lz*capR);m.scale.setScalar(lr*capR);}
        o.roll.position.set(bx+drift,capY-capR*0.25,bz);o.roll.scale.set(capR*0.82,capR*0.9,capR*0.82);
        const sb=o.gy,sh=Math.max(10,capY-capR*0.3-sb),sr=capR*0.24*(0.6+0.4*ss(0,40,tau));
        o.stem.position.set(bx+drift*0.4,sb,bz);o.stem.scale.set(sr,sh*ss(1,12,tau)+10,sr);o.stem.rotation.z=-Math.atan2(drift*0.6,sh);
        const kr=Math.min(rf*0.55,5200*Y*0.7);o.skirt.position.set(bx,o.gy+120,bz);o.skirt.scale.set(kr+200,500*ss(2,30,tau)+80,kr+200);
        for(const [m,a,ns,opk] of [[o.cap,capR*0.3,capR*0.4,1],[o.roll,capR*0.2,capR*0.35,1],[o.stem,sr*0.5,sr*1.6,0.95],[o.skirt,220,500,0.4*(1-ss(40,120,tau))]]){
          const u=m.material.uniforms;u.uT.value=tau;u.uAmp.value=a;u.uNS.value=ns;u.uOp.value=op*opk;u.uSun.value.copy(L.sd).setY(Math.max(L.sd.y,0.05));u.uDay.value=0.12+0.88*L.day;
          u.uGlow.value.copy(o.glow);u.uGlowK.value=o.glowK;u.uGlowR.value=capR*0.7;}
        o.roll.material.uniforms.uRoll.value.set(0,1,0);o.skirt.material.uniforms.uRoll.value.set(1,0,0);}
      // the front: the wall of dust on the ground at its edge, and the dust it leaves rolling behind it
      {const op=ss(0.3,1.2,tau)*(1-ss(30,55,tau)),Hb=120+0.05*rf,P=o.bP;o.band.material.uniforms.uOp.value=0.85*op;o.band.material.uniforms.uDay.value=L.day;o.band.material.uniforms.uT.value=tau;
        for(let a=0;a<=NA;a++){const t=a/NA*Math.PI*2,c=Math.cos(t),sn=Math.sin(t);
          for(let k=0;k<5;k++){const f=k/4,r=Math.max(1,rf-160*f-40*hash2(a%NA,k)),h=hAt(o,t,r);P.set([bx+c*r,h-10+Hb*f*(0.8+0.4*hash2(a%NA,7)),bz+sn*r],(a*5+k)*3);}}
        o.band.geometry.attributes.position.needsUpdate=true;
        const D=o.dP;for(let a=0;a<NA;a++){const t=a/NA*Math.PI*2;
          for(let k=0;k<3;k++){const r=Math.max(0,rf-200-k*220-hash2(a,k)*300),h=hAt(o,t,r),tt=t+(hash2(a,k+9)-0.5)*0.05;D.set([bx+Math.cos(tt)*r,h+50+k*90+hash2(a,k+5)*120,bz+Math.sin(tt)*r],(a*3+k)*3);}}
        o.dust.geometry.attributes.position.needsUpdate=true;o.dust.material.opacity=0.6*ss(0.5,2,tau)*(1-ss(25,60,tau));o.dust.material.size=260+8*Math.min(tau,40);}
      o.scorch.material.uniforms.uK.value=ss(0.2,3,tau);
      o.fires.material.opacity=ss(1.5,6,tau)*(0.75+0.25*Math.sin(s*9+i)*Math.sin(s*5.3+i*2))*(1-0.5*ss(600,1800,tau));o.fires.material.size=140+160*L.night;
      o.burn.material.uniforms.uK.value=ss(2,10,tau)*(0.35+0.9*L.night)*(1-0.6*ss(900,2400,tau));o.burn.material.uniforms.uT.value=s;
      // the smoke columns: rising for two minutes, leaning east in the wind, lit from the fires under them
      {const u=o.plumeMat.uniforms;u.uT.value=tau;u.uOp.value=0.85*ss(8,40,tau);u.uSun.value.copy(L.sd).setY(Math.max(L.sd.y,0.05));u.uDay.value=0.12+0.88*L.day;u.uGlowK.value=0.9*(0.4+0.6*L.night);u.uGlowR.value=260;
        // each column a chain of puffs, each rising from the fire and swelling as it goes, then going round again
        u.uOp.value=0.42*ss(8,40,tau);u.uAmp.value=110;u.uNS.value=240;u.uRim.value=0;
        for(const pl of o.plumes){const H=300+2400*pl.sz*pl.big*ss(6,160,tau);
          pl.puffs.forEach((m,j)=>{const f=((j+pl.ph)/NPF+tau*0.004*(1+pl.sz))%1,y=pl.y+30+f*H,r=(70+0.3*f*H)*pl.big*(0.8+0.4*pl.sz)*(0.85+0.3*hash2(j,7));
            m.position.set(pl.x+f*f*H*0.35,y,pl.z+f*H*0.05);m.scale.set(r,r*0.8,r);m.visible=tau>4+j*0.8;});}
        u.uGlow.value.set(o.plumes[0].x,o.plumes[0].y,o.plumes[0].z);}}
    hg.attributes.position.needsUpdate=true;tg.attributes.position.needsUpdate=true;
    tickForest();
    STRIKE.uS.value=s;landFires.material.uniforms&&(landFires.material.uniforms.uS.value=s,landFires.material.uniforms.uNight.value=L.night);
    {const first=Math.min(...W.map(o=>o.land)),k=ss(60,1200,s-first);pall.visible=k>0.01;pall.material.uniforms.uK.value=k;pall.material.uniforms.uDay.value=L.day;pall.material.uniforms.uT.value=s;
      // and under it the light outside goes dim and brown
      if(!L.inside){L.sun.intensity*=1-0.55*k;L.hemi.intensity*=1-0.3*k;}}
    {const k=ss(40,300,s-Math.min(...W.map(o=>o.land)))*(L.inside?0:1);ash.visible=k>0.01;
      if(ash.visible){const box=Math.max(120,Math.min(6000,0.4*cp.length())),fall=s*box*0.03;ash.material.opacity=0.85*k;ash.material.size=box*0.006;
        for(let j=0;j<NASH;j++){const x=A0[j*3],y=A0[j*3+1],z=A0[j*3+2],w=Math.sin(s*0.7+j)*0.01;
          AP[j*3]=cp.x+((x+s*0.004+w)%1-0.5)*box;AP[j*3+1]=cp.y+((((y-fall/box)%1)+1)%1-0.5)*box;AP[j*3+2]=cp.z+((z+w)%1-0.5)*box;}
        ag.attributes.position.needsUpdate=true;}}
    // the shake: the whole scene jolted (the camera is the page's to place), more the farther off the view stands
    if(shake>0.01){const k=Math.min(2,shake),amp=k*(1.5+0.004*cp.length()),f=s*37;scene.position.set(Math.sin(f*1.3)*amp,Math.sin(f*1.9+1)*amp*0.6,Math.sin(f*1.1+2)*amp);}
    else scene.position.set(0,0,0);
    // inside: the town feels the front reach the mountain, and the sky's tiles flicker with it
    if(L.inside&&L.screen&&shake>0.05)L.screen.color.multiplyScalar(Math.max(0.25,1-shake*(0.4+0.6*Math.abs(Math.sin(s*41)))));
    // the flash: the veil, and the light outside; then the haze: a brown sky, thicker air, a dimmer sun
    const outside=!L.inside;
    veil.style.opacity=outside?String(Math.min(0.92,flash*0.95)):'0';
    if(outside){L.sun.intensity=L.sun.intensity*(1-0.45*hz)+flash*4;L.hemi.intensity=L.hemi.intensity*(1-0.25*hz)+flash*3;
      fogC.copy(haze).multiplyScalar(0.25+0.75*L.day);L.fog.color.lerp(fogC,0.65*hz);L.fog.density+=0.00005*hz;}
    out.flash=flash;out.haze=hz;out.shake=shake;};
  out.hud=()=>{if(!on)return '';const n=W.filter(o=>s>=o.land).length,first=Math.min(...W.map(o=>o.land));
    if(!n)return '\nstrike: '+W.length+' warheads incoming · first burst in '+Math.max(0,first-s).toFixed(1)+' s';
    const t=s-first,mm=Math.floor(t/60),ss2=Math.floor(t%60);let down=0,burnt=0;if(FO)FO.st.forEach((v,j)=>{if(v&2&&FO.ang[j]>0)down++;if(v&4)burnt++;});
    const near=Math.min(...W.map(o=>Math.hypot(o.x,o.z-ZC)));
    return '\nstrike: '+n+' of '+W.length+' burst · T+'+String(mm).padStart(2,'0')+':'+String(ss2).padStart(2,'0')+' · nearest '+(near/1000).toFixed(1)+' km · '+down+' trees down, '+burnt+' burnt · the mountain holds';};
  return out;
}
