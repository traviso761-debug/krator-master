// Undertow: what moves. The storms (born in the warm bands, drifting west and curving poleward, growing and dying,
// their waterspouts and lightning), the islands (pumice rafts and kelp mats that ride the band currents, torn ragged in
// a storm and knitting again after it), the research platforms on the big rafts, the spar station and its tether down
// to the ice-floor station with its lift, and the drifting lights of the water column, seen through the cut.
import {R} from './world.js';
const GLSL0=`float h0(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float n0(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(mix(h0(i),h0(i+vec3(1,0,0)),f.x),mix(h0(i+vec3(0,1,0)),h0(i+vec3(1,1,0)),f.x),f.y),mix(mix(h0(i+vec3(0,0,1)),h0(i+vec3(1,0,1)),f.x),mix(h0(i+vec3(0,1,1)),h0(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fbm0(vec3 p){float a=0.5,s=0.0;for(int i=0;i<4;i++){s+=a*n0(p);p*=2.03;a*=0.5;}return s;}
`;
export const NS=8;
export function life(P){
  const {THREE,root,reg,U,card,pick,rnd}=P,out={};
  const Y=new THREE.Vector3(0,1,0),tmp=new THREE.Vector3(),tmp2=new THREE.Vector3(),q=new THREE.Quaternion();
  const onSphere=(o,d,r)=>{o.position.copy(d).multiplyScalar(r);o.quaternion.setFromUnitVectors(Y,d);};
  const randDir=(lat0,lat1)=>{const lat=(lat0+rnd()*(lat1-lat0))*(rnd()<0.5?-1:1),lon=rnd()*Math.PI*2;return new THREE.Vector3(Math.cos(lat)*Math.cos(lon),Math.sin(lat),Math.cos(lat)*Math.sin(lon));};
  const east=(d,v)=>v.crossVectors(Y,d).normalize(),north=(d,e,v)=>v.crossVectors(d,e).normalize();

  // ---- the storms: slots the shaders read (uStorm: the eye and its radius; uStormV: which way it runs) ----
  const S=[];for(let i=0;i<NS;i++)S.push({on:false,d:new THREE.Vector3(1,0,0),v:new THREE.Vector3(),age:0,life:1,w0:0.1,w:0,sp:0.02,flash:0,nextBolt:0});
  out.storms=S;
  const spawn=(d,v)=>{const s=S.find(x=>!x.on);if(!s)return null;s.on=true;s.d.copy(d||randDir(0.14,0.6));s.age=0;s.life=40+rnd()*90;s.w0=0.05+rnd()*0.09;s.sp=0.006+rnd()*0.01;
    if(v)s.v.copy(v);else s.v.set(0,0,0);s.forced=!!v;s.w=s.w0*0.5;return s;};
  out.spawn=spawn;
  const stepStorm=(s,dh)=>{if(!s.on){s.w=0;return;}s.age+=dh;const k=s.age/s.life;if(k>=1){s.on=false;s.w=0;return;}
    s.w=s.w0*Math.min(1,k*5)*(1-Math.pow(k,3));
    const lat=Math.asin(s.d.y),e=east(s.d,tmp),n=north(s.d,e,tmp2);
    // west in the trades, curving poleward, then east once it is out of them
    const a=-1+2*THREE.MathUtils.smoothstep(Math.abs(lat),0.45,0.85),b=0.55*Math.sign(lat||1);
    if(!s.forced)s.v.copy(e).multiplyScalar(a).addScaledVector(n,b).normalize();
    else s.v.addScaledVector(s.d,-s.v.dot(s.d)).normalize();
    s.d.addScaledVector(s.v,s.sp*dh).normalize();};

  // ---- waterspouts: three on each eye wall, from the cloud base to the sea; grey-white, twisting ----
  const NSP=3;
  const spGeo=new THREE.CylinderGeometry(1.4,0.35,28,20,24,true);spGeo.translate(0,14,0);
  {const pa=spGeo.attributes.position;for(let i=0;i<pa.count;i++){const y=pa.getY(i)/28,x=pa.getX(i),z=pa.getZ(i),bend=Math.sin(y*3.1)*1.6*(1-y);pa.setX(i,x+bend);pa.setZ(i,z+0.6*Math.sin(y*5.0));}}
  const spMat=reg(new THREE.MeshBasicMaterial({color:0xdcdcd8,transparent:true,depthWrite:false,side:THREE.DoubleSide}));
  spMat.onBeforeCompile=s=>{s.uniforms.uTime=U.uTime;s.vertexShader='varying vec3 vL;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvL=position;');
    s.fragmentShader='varying vec3 vL;uniform float uTime;\n'+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {float y=vL.y/28.0,a=atan(vL.z,vL.x);float st=0.5+0.5*sin(a*3.0+y*40.0-uTime*9.0);diffuseColor.rgb*=0.62+0.38*st;
       diffuseColor.a=(0.35+0.4*st)*smoothstep(0.0,0.06,y)*(1.0-smoothstep(0.82,1.0,y))+0.35*(1.0-smoothstep(0.0,0.08,y));}`);};
  spMat.customProgramCacheKey=()=>'undertow-spout';
  const spouts=new THREE.InstancedMesh(spGeo,spMat,NS*NSP);spouts.renderOrder=4;spouts.frustumCulled=false;spouts.userData.info=card('waterspout');pick.push(spouts);root.add(spouts);
  // the spray ring where each touches the sea
  const ringGeo=new THREE.RingGeometry(0.5,2.6,32);ringGeo.rotateX(-Math.PI/2);
  const ringMat=reg(new THREE.MeshBasicMaterial({color:0xf0f2f6,transparent:true,opacity:0.55,depthWrite:false,side:THREE.DoubleSide}));
  const rings=new THREE.InstancedMesh(ringGeo,ringMat,NS*NSP);rings.frustumCulled=false;root.add(rings);
  const M4=new THREE.Matrix4(),SC=new THREE.Vector3(),PO=new THREE.Vector3(),dd=new THREE.Vector3(),ax=new THREE.Vector3();
  const poseSpouts=t=>{let k=0;for(let i=0;i<NS;i++){const s=S[i];e0:for(let j=0;j<NSP;j++,k++){
      if(!s.on||s.w<0.03){M4.makeScale(0,0,0);spouts.setMatrixAt(k,M4);rings.setMatrixAt(k,M4);continue e0;}
      east(s.d,ax);const ang=t*0.25*(s.d.y>0?1:-1)+j*2.1+i;ax.applyAxisAngle(s.d,ang);
      dd.copy(s.d).applyAxisAngle(ax,s.w*(0.32+0.1*Math.sin(t*0.4+j)));
      q.setFromUnitVectors(Y,dd);const g=Math.min(1,(s.w-0.03)/0.03);
      SC.set(g,g*(0.9+0.2*Math.sin(j*3.7+i)),g);PO.copy(dd).multiplyScalar(R+0.05);M4.compose(PO,q,SC);spouts.setMatrixAt(k,M4);
      SC.setScalar(g*(1+0.15*Math.sin(t*3+k)));M4.compose(PO,q,SC);rings.setMatrixAt(k,M4);}}
    spouts.instanceMatrix.needsUpdate=rings.instanceMatrix.needsUpdate=true;};

  // ---- the islands: pumice rafts (pale, speckled) and kelp mats (bronze), ragged-edged, a few hundred metres to tens of km ----
  const isles=[];const NI=54;
  const mkIsle=(kelp,rad)=>{const seg=56,g=new THREE.CylinderGeometry(1,1,1,seg,1,false);const pa=g.attributes.position,col=[];
    const ph=[rnd()*9,rnd()*9,rnd()*9];
    for(let i=0;i<pa.count;i++){const x=pa.getX(i),z=pa.getZ(i),a=Math.atan2(z,x),r=Math.hypot(x,z);
      const f=r>0.01?0.72+0.18*Math.sin(a*3+ph[0])+0.1*Math.sin(a*7+ph[1])+0.06*Math.sin(a*17+ph[2]):0;pa.setX(i,x*f);pa.setZ(i,z*f);
      const sp=Math.sin(x*91.3+z*47.1)*0.5+0.5;
      if(kelp)col.push(0.36+0.1*sp,0.27+0.07*sp,0.1);else col.push(0.66+0.12*sp,0.62+0.1*sp,0.54+0.08*sp);}
    g.setAttribute('color',new THREE.Float32BufferAttribute(col,3));g.translate(0,0.5,0);
    // pumice: pale and pitted, darker where it is wet at the rim; kelp: fronds in bronze streaks
    const m=reg(new THREE.MeshLambertMaterial({vertexColors:true}));m.onBeforeCompile=s=>{s.vertexShader='varying vec3 vWp2;varying vec3 vL2;\n'+s.vertexShader.replace('#include <worldpos_vertex>','#include <worldpos_vertex>\nvWp2=(modelMatrix*vec4(transformed,1.0)).xyz;vL2=position;');
      s.fragmentShader='varying vec3 vWp2;varying vec3 vL2;\n'+GLSL0+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {float n1=fbm0(vWp2*${kelp?'3.0':'1.2'}),n2=fbm0(vWp2*${kelp?'40.0':'14.0'}),rim=smoothstep(0.6,1.0,length(vL2.xz));
        ${kelp?'diffuseColor.rgb*=0.55+0.7*smoothstep(0.35,0.7,n2)*n1;diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.16,0.16,0.4),0.35*(1.0-smoothstep(0.3,0.6,n2)));'
              :'diffuseColor.rgb*=0.7+0.45*n1;diffuseColor.rgb*=1.0-0.45*smoothstep(0.62,0.72,n2);diffuseColor.rgb=mix(diffuseColor.rgb,diffuseColor.rgb*vec3(0.62,0.6,0.7),rim);'}}`);};
    m.customProgramCacheKey=()=>'undertow-isle-'+kelp;const o=new THREE.Mesh(g,m);
    const inner=new THREE.Group();inner.add(o);o.scale.set(rad,kelp?0.04:0.12+rad*0.004,rad);return {inner,body:o};};
  for(let i=0;i<NI;i++){const kelp=i%3===2,big=i<6,rad=big?9+rnd()*14:kelp?2+rnd()*9:0.6+rnd()*6;
    const {inner,body}=mkIsle(kelp,rad);const g=new THREE.Group();g.add(inner);
    const d=randDir(0,1.1);g.userData.info=card(kelp?'island-kelp':'island-pumice');pick.push(g);root.add(g);
    isles.push({g,inner,body,d,kelp,rad,spin:0,tear:0,w:(rnd()-0.5)*0.002});}
  out.isles=isles;
  const band=lat=>0.0035*Math.cos(lat*6.0)+0.0012;   // the band currents: east and west in turn, in radians an hour
  const stepIsles=(dh,t)=>{for(const I of isles){const lat=Math.asin(I.d.y);I.d.applyAxisAngle(Y,band(lat)*dh);let hit=0;
      for(const s of S){if(!s.on||s.w<0.02)continue;const a=Math.acos(THREE.MathUtils.clamp(I.d.dot(s.d),-1,1))/s.w;if(a<1.6){const f=1-a/1.6;hit=Math.max(hit,f);
        // swept round the eye and outward
        ax.crossVectors(s.d,I.d).normalize();if(ax.lengthSq()>0.5){I.d.applyAxisAngle(s.d,(s.d.y>0?1:-1)*0.05*f*dh);I.d.applyAxisAngle(ax,0.004*f*dh);}}}
      I.d.normalize();I.spin+=(I.w+hit*0.08*(I.d.y>0?1:-1))*dh;I.tear=THREE.MathUtils.clamp(I.tear+(hit>0.3?0.06:-0.01)*dh,0,0.45);
      onSphere(I.g,I.d,R);I.inner.rotation.y=I.spin;const k=1-I.tear;I.inner.scale.set(k,1,k*(1-0.3*I.tear));}};

  // ---- the platforms on the three biggest pumice rafts: deck, legs, labs, a dome, a mast with a light, a pad ----
  const steel=reg(new THREE.MeshLambertMaterial({color:0x8a8e96})),paint=reg(new THREE.MeshLambertMaterial({color:0xc85a2a})),white=reg(new THREE.MeshLambertMaterial({color:0xe8e8e4}));
  const lamp=reg(new THREE.MeshBasicMaterial({color:0xffd27a}));
  const B=(geo,mat,x,y,z,sx,sy,sz,par)=>{const o=new THREE.Mesh(geo,mat);o.position.set(x,y,z);o.scale.set(sx,sy,sz);par.add(o);return o;};
  const BOX=new THREE.BoxGeometry(1,1,1),CYL=new THREE.CylinderGeometry(1,1,1,16),SPH=new THREE.SphereGeometry(1,20,12,0,Math.PI*2,0,Math.PI/2);
  const lights=[];
  const platform=(par,y0)=>{const g=new THREE.Group();g.position.y=y0;
    for(const [x,z] of [[-0.12,-0.1],[0.12,-0.1],[-0.12,0.1],[0.12,0.1]])B(CYL,steel,x,0.04,z,0.015,0.08,0.015,g);
    B(BOX,steel,0,0.09,0,0.34,0.02,0.28,g);B(BOX,paint,-0.07,0.13,-0.05,0.14,0.06,0.1,g);B(BOX,white,0.06,0.125,-0.06,0.1,0.05,0.08,g);
    B(SPH,white,0.07,0.1,0.07,0.05,0.05,0.05,g);B(CYL,steel,-0.12,0.2,0.1,0.006,0.22,0.006,g);B(CYL,paint,-0.04,0.101,0.08,0.05,0.003,0.05,g);
    const l=B(BOX,lamp,-0.12,0.31,0.1,0.012,0.012,0.012,g);lights.push(l);par.add(g);return g;};
  out.platforms=[];
  for(const I of isles.filter(i=>!i.kelp).sort((a,b)=>b.rad-a.rad).slice(0,3)){const g=platform(I.g,I.body.scale.y+0.001);g.userData.info=card('platform');pick.push(g);out.platforms.push(I);}

  // ---- the spar station and its tether: a buoy hull riding the swell, a cable to the ice floor, the lift, the station below ----
  const TD=new THREE.Vector3(-0.56,0.52,-0.012).normalize();out.TD=TD;
  {const g=new THREE.Group();onSphere(g,TD,R);root.add(g);g.userData.info=card('spar');pick.push(g);
    B(CYL,steel,0,-0.25,0,0.06,0.5,0.06,g);B(CYL,paint,0,0.02,0,0.09,0.04,0.09,g);B(BOX,steel,0,0.08,0,0.4,0.02,0.4,g);
    B(BOX,white,-0.1,0.13,-0.1,0.16,0.08,0.12,g);B(SPH,white,0.1,0.09,0.12,0.07,0.07,0.07,g);B(CYL,steel,0.15,0.2,-0.12,0.008,0.24,0.008,g);
    lights.push(B(BOX,lamp,0.15,0.33,-0.12,0.015,0.015,0.015,g));out.spar=g;}
  const tether=new THREE.Mesh(new THREE.CylinderGeometry(0.4,0.4,R-0.5-550,8,1,true),reg(new THREE.MeshBasicMaterial({color:0x9ab0c8})));
  onSphere(tether,TD,(R-0.5+550)/2);tether.userData.info=card('tether');pick.push(tether);root.add(tether);
  // its lights every ten kilometres and the lift, as points (seen at any distance)
  const tl=[];for(let r=560;r<R;r+=10)tl.push(TD.x*r,TD.y*r,TD.z*r);
  const tlp=new THREE.Points(new THREE.BufferGeometry().setAttribute('position',new THREE.Float32BufferAttribute(tl,3)),reg(new THREE.PointsMaterial({color:0x9fd0ff,size:2.5,sizeAttenuation:false,transparent:true,depthWrite:false})));tlp.renderOrder=5;root.add(tlp);
  const lift=new THREE.Points(new THREE.BufferGeometry().setAttribute('position',new THREE.Float32BufferAttribute([0,0,0],3)),reg(new THREE.PointsMaterial({color:0xffc060,size:8,sizeAttenuation:false,transparent:true,depthWrite:false})));
  lift.renderOrder=5;lift.userData.info=card('lift');root.add(lift);out.liftR=R;
  const liftBox=new THREE.Mesh(BOX,reg(new THREE.MeshLambertMaterial({color:0xffb84a,emissive:0x6a3a00})));liftBox.scale.set(1.6,3,1.6);liftBox.userData.info=card('lift');pick.push(liftBox);root.add(liftBox);
  // the station on the ice floor: domes, a ring of them, lit
  {const g=new THREE.Group();onSphere(g,TD,550);root.add(g);g.userData.info=card('station');pick.push(g);
    const dm=reg(new THREE.MeshLambertMaterial({color:0xb8c4cc,emissive:0x1a2a3a}));
    B(SPH,dm,0,0,0,6,4.5,6,g);for(let i=0;i<6;i++){const a=i/6*Math.PI*2;B(SPH,dm,Math.cos(a)*11,0,Math.sin(a)*11,2.6,2,2.6,g);B(BOX,steel,Math.cos(a)*7.5,0.5,Math.sin(a)*7.5,1,1,1,g).rotation.y=-a;}
    const sl=[];for(let i=0;i<40;i++){const a=i/40*Math.PI*2,r=i%2?11:6;sl.push(Math.cos(a)*r,i%2?2.2:4.8,Math.sin(a)*r);}
    g.add(new THREE.Points(new THREE.BufferGeometry().setAttribute('position',new THREE.Float32BufferAttribute(sl,3)),reg(new THREE.PointsMaterial({color:0xffe0a0,size:2,sizeAttenuation:false}))));out.station=g;}

  // ---- the drifting lights of the water column: brightest in the twilight band, sparse in the deep, seen through the cut ----
  const mkDrift=(n,side)=>{const p=[],c=[];for(let i=0;i<n;i++){const tw=rnd()<0.65,r=tw?900+rnd()*70:560+rnd()*340,a=rnd()*Math.PI*2;
      const x=Math.cos(a)*r,y=Math.sin(a)*r,off=0.5+rnd()*35;if(side==='z')p.push(x,y,-off);else{if(x===0)continue;p.push((rnd()<0.5?-1:1)*off,y,Math.abs(x));}
      const k=rnd();c.push(...(k<0.5?[0.3,0.9,1.0]:k<0.8?[0.75,0.45,1.0]:[1.0,0.7,0.3]).map(v=>v*(tw?0.8:0.4)));}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(p,3));g.setAttribute('color',new THREE.Float32BufferAttribute(c,3));
    const o=new THREE.Points(g,reg(new THREE.PointsMaterial({size:1.6,sizeAttenuation:false,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending})));o.renderOrder=5;o.userData.info=card('drifters');root.add(o);return o;};
  const drZ=mkDrift(1600,'z'),drX=mkDrift(800,'x');out.drifters=[drZ,drX];

  // ---- the two moons ----
  const moonA=new THREE.Mesh(new THREE.SphereGeometry(240,64,32),new THREE.MeshLambertMaterial({color:0xa89c90})),moonB=new THREE.Mesh(new THREE.SphereGeometry(140,48,24),new THREE.MeshLambertMaterial({color:0x7c8494}));
  moonA.userData.info=card('moon-a');moonB.userData.info=card('moon-b');pick.push(moonA,moonB);root.add(moonA,moonB);out.moons=[moonA,moonB];

  // ---- every frame: dh in world hours, t in real seconds ----
  out.tick=(t,dh,st)=>{for(const s of S)stepStorm(s,dh);stepIsles(dh,t);poseSpouts(t);
    for(let i=0;i<NS;i++){const s=S[i];U.uStorm.value[i].set(s.d.x,s.d.y,s.d.z,s.on?s.w:0);U.uStormV.value[i].set(s.v.x,s.v.y,s.v.z,0);}
    // lightning: each strong storm flashes now and then; the flash decays in a quarter second
    if(P.flash()){const F=P.flash();for(let i=0;i<NS;i++){const s=S[i];F.value[i]=Math.max(0,F.value[i]-4*(st.rdt||0.016));
        if(s.on&&s.w>0.06&&t>s.nextBolt){F.value[i]=1.2;s.nextBolt=t+0.4+rnd()*(st.calm?40:5);}}}
    for(const l of lights)l.visible=Math.sin(t*3+l.id)>0;
    const lr=550+(R-550)*(0.5+0.5*Math.cos(t*2*Math.PI/st.liftPeriod));out.liftR=lr;const lp=lift.geometry.attributes.position;lp.setXYZ(0,TD.x*lr,TD.y*lr,TD.z*lr);lp.needsUpdate=true;onSphere(liftBox,TD,lr);
    drZ.rotation.z=t*0.0012;drX.rotation.x=-t*0.0012;drZ.material.opacity=drX.material.opacity=0.75+0.25*Math.sin(t*0.7);
    const sp=Math.sin(t*0.9)*0.01;out.spar.position.copy(TD).multiplyScalar(R+sp);};
  return out;
}
