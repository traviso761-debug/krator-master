// ---------- the Sun, alive ----------
// The swarm stage's Sun, to scale (R world units), as a disc that moves:
//   granulation   convection cells, bright with dark lanes, boiling (drawn at their own slow pace: real ones last ten
//                 minutes, and at the page's clock they would be a blur); fades to their mean where they are finer
//                 than a pixel. The supergranule network over them
//   sunspots      groups of two (a leader and a follower, tilted by Joy's law), umbra and filamented penumbra, that grow
//                 and decay over weeks and are carried round by differential rotation: 25 days at the equator, 35 near
//                 the poles, at the page's clock
//   faculae       bright patches round the spots, seen toward the limb; limb darkening and reddening
//   flares        now and then, two bright ribbons either side of the line between a group's two spots
//   H-alpha       the filter of the chromosphere: the network, dark filaments, bright plage, flares, and at the limb the
//                 spicules and the prominences, loops of gas held up by the field, some of which erupt
//   the corona    streamers turning slowly, its fine rays flowing outward
// makeSun(THREE, kit, {R, LOGV, LOGVM, LOGF, LOGFM, seed}) returns {group, mesh, update(t, days, camera), filter(h), corona(op)}.
import {mkRng} from '../core/rng.js';

const NOISE=`
  vec3 hash3(vec3 p){p=vec3(dot(p,vec3(127.1,311.7,74.7)),dot(p,vec3(269.5,183.3,246.1)),dot(p,vec3(113.5,271.9,124.6)));return fract(sin(p)*43758.5453);}
  float hash1(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
  float vnoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);
    return mix(mix(mix(hash1(i),hash1(i+vec3(1,0,0)),f.x),mix(hash1(i+vec3(0,1,0)),hash1(i+vec3(1,1,0)),f.x),f.y),
               mix(mix(hash1(i+vec3(0,0,1)),hash1(i+vec3(1,0,1)),f.x),mix(hash1(i+vec3(0,1,1)),hash1(i+vec3(1,1,1)),f.x),f.y),f.z);}
  float fbm(vec3 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*vnoise(p);p=p*2.03+vec3(17.1,3.7,9.2);a*=.5;}return s;}
  vec2 worley(vec3 p,float t){vec3 i=floor(p),f=fract(p);float d1=8.,d2=8.;
    for(int x=-1;x<=1;x++)for(int y=-1;y<=1;y++)for(int z=-1;z<=1;z++){vec3 g=vec3(float(x),float(y),float(z));vec3 o=hash3(i+g);
      o=.5+.42*sin(t+6.2831*o);vec3 r=g+o-f;float d=dot(r,r);if(d<d1){d2=d1;d1=d;}else if(d<d2)d2=d;}
    return vec2(sqrt(d1),sqrt(d2));}
`;

export function makeSun(THREE,kit,o){
  const R=o.R,{LOGV,LOGVM,LOGF,LOGFM}=o,rnd=mkRng(o.seed||1859);
  const group=new THREE.Group();group.name='sun';
  const NS=16,spots=[];for(let i=0;i<NS;i++)spots.push(new THREE.Vector4(0,1,0,0));
  const U={uT:{value:0},uHa:{value:0},uRot:{value:0},uSp:{value:spots},uFl:{value:new THREE.Vector4(0,1,0,0)},uFlT:{value:new THREE.Vector3(1,0,0)}};

  // ---- the disc ----
  const mat=new THREE.ShaderMaterial({uniforms:U,extensions:{derivatives:true},
    vertexShader:LOGV+'varying vec3 vN;varying vec3 vP;void main(){vN=normalize(normalMatrix*normal);vP=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
    fragmentShader:LOGF+NOISE+`varying vec3 vN;varying vec3 vP;uniform float uT,uHa,uRot;uniform vec4 uSp[${NS}];uniform vec4 uFl;uniform vec3 uFlT;
      void main(){vec3 n=normalize(vP);float c=cos(uRot),s=sin(uRot);vec3 q=vec3(c*n.x+s*n.z,n.y,-s*n.x+c*n.z);
        float mu=clamp(normalize(vN).z,0.,1.);
        // granulation, faded to its mean where a cell is under a pixel or two; the supergranule network; slow mottling
        float px=length(fwidth(q))*140.;float gf=1.-smoothstep(.3,.9,px);
        float gran=0.5;if(gf>0.){vec2 w=worley(q*140.,uT*.35);gran=smoothstep(0.,.5,w.y-w.x);}
        vec2 w2=worley(q*18.+3.,uT*.03);float net=1.-smoothstep(0.,.3,w2.y-w2.x);float mott=fbm(q*7.+uT*.004);
        // the spots: umbra, penumbra with radial filaments, faculae round them
        float umb=0.,pen=0.,fac=0.;
        for(int i=0;i<${NS};i++){vec4 S=uSp[i];if(S.w<=0.)continue;float d=acos(clamp(dot(n,S.xyz),-1.,1.))/S.w;if(d>3.4)continue;
          vec3 t1=normalize(cross(S.xyz,vec3(0.,1.,0.001)));vec3 t2=cross(S.xyz,t1);vec3 r=n-S.xyz*dot(n,S.xyz);float az=atan(dot(r,t2),dot(r,t1));
          float fil=vnoise(vec3(az*14.,d*3.,float(i)*7.));
          umb=max(umb,1.-smoothstep(.36,.46,d+.04*fil));pen=max(pen,(1.-smoothstep(.86,1.04,d+.06*fil))*(.7+.3*fil));fac=max(fac,1.-smoothstep(1.1,3.2,d));}
        // a flare: two ribbons either side of the line between a group's spots, and a core between them
        float fl=0.;if(uFl.w>0.){vec3 r=n-uFl.xyz*dot(n,uFl.xyz);vec3 tv=cross(uFl.xyz,uFlT);float u=dot(r,uFlT),v=dot(r,tv);
          float rib=exp(-pow((abs(v)-.007)/.0025,2.))*(1.-smoothstep(.012,.03,abs(u)))*(.6+.4*vnoise(vec3(u*900.,v*900.,uT)));
          fl=uFl.w*(rib+.6*exp(-(u*u+v*v)/.00008));}
        // white light
        float I=mix(.97,.82+.32*gran,gf)*(.94+.12*mott);I*=1.-.62*pen;I*=1.-.75*umb;
        I+=(.32*fac*(1.-pen)+.14*net)*pow(1.-mu,1.5);
        float limb=1.-.62*(1.-sqrt(mu));vec3 col=mix(vec3(1.,.55,.28),vec3(1.,.93,.8),pow(mu,.45));
        vec3 white=col*I*limb*.96+vec3(1.,.97,.9)*fl*.35;
        // H-alpha: the network, fibrils, dark filaments, plage, the spots, the flares
        float h=.66+.14*net+.16*fbm(q*45.+uT*.01);
        float fil2=fbm(q*2.6+7.);float ridge=1.-smoothstep(0.,.022,abs(fil2-.5));float mask=smoothstep(.52,.66,fbm(q*1.3+11.));h*=1.-.75*ridge*mask;
        h*=1.-.55*pen-.3*umb;h+=.7*fac*(1.-pen);h*=.72+.28*pow(mu,.35);
        vec3 ha=vec3(1.,.34,.13)*h*1.25+vec3(1.,.85,.55)*fl*2.2;
        gl_FragColor=vec4(mix(white,ha,uHa),1.);`+LOGFM+'}'});
  const mesh=new THREE.Mesh(new THREE.SphereGeometry(R,96,64),mat);mesh.userData.noWire=true;group.add(mesh);

  // ---- the chromosphere's edge: spicules, a ragged red rim (H-alpha only) ----
  const rimMat=new THREE.ShaderMaterial({uniforms:U,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,
    vertexShader:LOGV+'varying vec3 vN;varying vec3 vP;void main(){vN=normalize(normalMatrix*normal);vP=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
    fragmentShader:LOGF+NOISE+`varying vec3 vN;varying vec3 vP;uniform float uT,uHa;
      void main(){float mu=abs(normalize(vN).z);vec3 n=normalize(vP);float sp=vnoise(vec3(atan(n.y,n.x)*120.,n.z*40.,uT*.6));
        float a=uHa*pow(1.-mu,5.)*(.45+.55*sp)*1.6;gl_FragColor=vec4(vec3(1.,.32,.12)*a,1.);`+LOGFM+'}'});
  const rim=new THREE.Mesh(new THREE.SphereGeometry(R*1.012,96,64),rimMat);rim.userData.noWire=true;group.add(rim);

  // ---- prominences: loops held up by the field, carried round with the surface; each lives a while, and some erupt ----
  const prom=new THREE.Group();group.add(prom);const loops=[];
  const promMat=()=>new THREE.ShaderMaterial({uniforms:{uT:U.uT,uHa:U.uHa,uA:{value:0},uH:{value:1},uSeed:{value:rnd()*50}},transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,
    vertexShader:LOGV+`uniform float uH;varying vec2 vUv;varying float vOff;
      void main(){vUv=uv;float r=length(position);vec3 p=normalize(position)*(${R.toFixed(4)}+(r-${R.toFixed(4)})*uH);
        vec4 mv=modelViewMatrix*vec4(p,1.);vec3 c=(modelViewMatrix*vec4(0.,0.,0.,1.)).xyz;vec3 d=normalize(mv.xyz);float pr=dot(c,d);float perp=length(c-d*pr);
        vOff=length(mv.xyz)<pr?smoothstep(${(R*0.99).toFixed(4)},${(R*1.03).toFixed(4)},perp):1.;
        gl_Position=projectionMatrix*mv;`+LOGVM+'}',
    fragmentShader:LOGF+NOISE+`uniform float uT,uHa,uA,uSeed;varying vec2 vUv;varying float vOff;
      void main(){float flow=vnoise(vec3(vUv.x*26.-uT*.5,vUv.y*5.,uSeed))*.6+vnoise(vec3(vUv.x*70.+uT*.3,vUv.y*9.,uSeed+3.))*.4;
        float edge=sin(3.14159*vUv.y);float a=1.6*uA*uHa*vOff*(.25+.9*flow)*(.4+.6*edge);gl_FragColor=vec4(vec3(1.,.36,.15)*a,1.);`+LOGFM+'}'});
  const NL=o.prominences||12;
  for(let i=0;i<NL;i++){const m=new THREE.Mesh(new THREE.BufferGeometry(),promMat());m.userData.noWire=true;m.frustumCulled=false;prom.add(m);loops.push({m,cyc:-1});}
  const tmpA=new THREE.Vector3(),tmpB=new THREE.Vector3();
  function shapeLoop(L,i,cyc){let s=Math.imul(i+1,2654435761)^Math.imul(cyc+7,40503);const r=()=>{s=Math.imul(s^(s>>>15),2246822507);s=Math.imul(s^(s>>>13),3266489909);s^=s>>>16;return (s>>>0)/4294967296;};
    const lat=(r()-0.5)*1.3,lon=r()*Math.PI*2,sep=0.05+0.13*r(),tilt=r()*Math.PI,h=0.06+0.22*r()*r();
    const c=new THREE.Vector3(Math.cos(lat)*Math.cos(lon),Math.sin(lat),Math.cos(lat)*Math.sin(lon));
    const t1=new THREE.Vector3().crossVectors(c,new THREE.Vector3(0,1,0)).normalize(),t2=new THREE.Vector3().crossVectors(c,t1),ax=t1.multiplyScalar(Math.cos(tilt)).addScaledVector(t2,Math.sin(tilt));
    tmpA.copy(c).addScaledVector(ax,-sep).normalize();tmpB.copy(c).addScaledVector(ax,sep).normalize();
    const pts=[],tw=(r()-0.5)*0.4;for(let k=0;k<=24;k++){const f=k/24,p=new THREE.Vector3().copy(tmpA).lerp(tmpB,f).normalize();
      p.addScaledVector(ax.clone().cross(c).normalize(),tw*Math.sin(Math.PI*f)*sep).normalize();pts.push(p.multiplyScalar(R*(1+h*Math.pow(Math.sin(Math.PI*f),0.8))));}
    L.m.geometry.dispose();L.m.geometry=new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts),48,R*(0.006+0.012*r()),6,false);
    L.life=40+60*r();L.erupt=r()<0.3;L.cyc=cyc;L.off=r()*L.life;}

  // ---- the corona: a disc facing the camera, its streamers and rays ----
  const corMat=new THREE.ShaderMaterial({uniforms:{uT:U.uT,uOp:{value:0.9},uHa:U.uHa},transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,
    vertexShader:LOGV+'varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);'+LOGVM+'}',
    fragmentShader:LOGF+NOISE+`uniform float uT,uOp,uHa;varying vec2 vUv;
      void main(){vec2 p=(vUv-.5)*16.;float r=length(p),th=atan(p.y,p.x);if(r<.98)discard;
        float st=fbm(vec3(cos(th)*2.2,sin(th)*2.2,uT*.008));float streamer=pow(smoothstep(.38,.78,st),1.4);
        float rays=vnoise(vec3(th*38.,log(r)*3.-uT*.05,1.));
        float I=.55*pow(r,-2.6)*(.3+1.6*streamer*(1.+.15*r))*(.8+.4*rays)*smoothstep(.98,1.06,r)*smoothstep(8.,5.5,r);
        gl_FragColor=vec4(vec3(1.,.95,.88)*I*uOp*(1.-.7*uHa),1.);`+LOGFM+'}'});
  const corona=new THREE.Mesh(new THREE.PlaneGeometry(R*16,R*16),corMat);corona.userData.noWire=true;corona.frustumCulled=false;group.add(corona);

  // ---- the spot groups: born, grown, decayed, reborn elsewhere; their positions turned by differential rotation ----
  const NG=NS/2,DEG=Math.PI/180;
  const omega=lat=>{const s2=Math.sin(lat)**2;return (14.713-2.396*s2-1.787*s2*s2)*DEG;};      // radians a day, sidereal
  const gs=[];for(let g=0;g<NG;g++)gs.push({per:30+30*rnd(),off:rnd()*60});
  function groupAt(g,days){const G=gs[g],u=(days+G.off)/G.per,cyc=Math.floor(u),f=u-cyc;
    let s=Math.imul(g+11,2654435761)^Math.imul(cyc+3,97);const r=()=>{s=Math.imul(s^(s>>>15),2246822507);s=Math.imul(s^(s>>>13),3266489909);s^=s>>>16;return (s>>>0)/4294967296;};
    const hemi=r()<0.5?-1:1,lat=hemi*(6+28*r())*DEG,lon=r()*Math.PI*2,size=0.012+0.03*r()*r(),sep=0.05+0.06*r();
    const env=Math.max(0,Math.sin(Math.PI*Math.min(1,f*1.25)))*(f<0.8?1:0);return {lat,lon,size,sep,env,joy:hemi*Math.abs(lat)*0.5};}
  const dirOf=(lat,lon,days,out)=>{const L=lon+omega(lat)*days;return out.set(Math.cos(lat)*Math.cos(L),Math.sin(lat),Math.cos(lat)*Math.sin(L));};
  const v3=new THREE.Vector3(),lead=[],foll=[];for(let g=0;g<NG;g++){lead.push(new THREE.Vector3());foll.push(new THREE.Vector3());}

  let ha=0,haT=0;const q=new THREE.Quaternion();
  return {group,mesh,
    update(t,days,camera){U.uT.value=t;U.uRot.value=omega(0)*days;
      ha+=(haT-ha)*0.08;U.uHa.value=ha;
      for(let g=0;g<NG;g++){const S=groupAt(g,days);
        // the leader ahead in the turning, nearer the equator (Joy's law); the follower smaller, behind
        dirOf(S.lat-S.joy*S.sep*0.5,S.lon+S.sep*0.5,days,lead[g]);dirOf(S.lat+S.joy*S.sep*0.5,S.lon-S.sep*0.5,days,foll[g]);
        spots[g*2].set(lead[g].x,lead[g].y,lead[g].z,S.size*S.env);spots[g*2+1].set(foll[g].x,foll[g].y,foll[g].z,S.size*0.7*Math.pow(S.env,1.4));gs[g].env=S.env;}
      // a flare: in each nine-second window, one chance in three, from the strongest group
      {const w=Math.floor(t/9),ft=t-w*9;let s=Math.imul(w+5,2654435761)>>>0;const pick=(s%NG),go=((s>>>8)%3)===0;const fl=U.uFl.value;
        if(go&&gs[pick].env>0.25){const a=lead[pick],b=foll[pick];v3.copy(a).add(b).normalize();const k=ft<1?ft:Math.exp(-(ft-1)/2.2);
          fl.set(v3.x,v3.y,v3.z,k*Math.min(1,gs[pick].env*1.5));U.uFlT.value.copy(b).sub(a).cross(v3).normalize();}else fl.w=0;}
      // the prominences: turned with the equator, each through its life (rising and fading; some lifting off)
      prom.rotation.y=-U.uRot.value;
      loops.forEach((L,i)=>{const life=L.life||60,cyc=Math.floor((t+(L.off||0))/life);if(cyc!==L.cyc)shapeLoop(L,i,cyc);const f=((t+L.off)/L.life)-cyc;const u=L.m.material.uniforms;
        u.uA.value=Math.min(1,f*5)*(L.erupt?(f<0.7?1:1-(f-0.7)/0.3):Math.min(1,(1-f)*5));u.uH.value=L.erupt&&f>0.6?1+((f-0.6)/0.4)**2*2.5:1;});
      corona.quaternion.copy(camera.quaternion);},
    filter(h){haT=h?1:0;},
    get ha(){return haT>0.5;},
    corona(op){corMat.uniforms.uOp.value=op;}};
}
