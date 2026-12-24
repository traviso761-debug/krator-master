// Paradise: the sky, which is a screen. About four and a half square kilometres of LED tiles hung under the
// cavern's roof, showing a sky drawn for one eye in the middle of the town; the void above it, with the trusses the
// tiles hang from, the gantries that change them, the water that cools their backs, the pipes the rain comes
// down and the ducts the air comes in by; and the rain and snow themselves, which come through the screen.
import {A,B,ZC,TC,RMAX,VOID,rho,screenY,roofY,ss} from './shape.js';
import {canvasTex,tfbm} from './rock.js';
import {makeKits} from '../silo/kit.js';

export function sky({THREE,root,reg,U,card,pick,R}){
  const out={};
  // ---- the picture: every uniform the weather and the clock drive ----
  const noise=canvasTex(THREE,256,(u,v)=>[255*tfbm(u,v,4,31,5),255*tfbm(u,v,8,37,4),255*tfbm(u,v,16,41,3),255*tfbm(u,v,2,43,3)]);
  noise.minFilter=THREE.LinearMipmapLinearFilter;
  const S={uE:{value:new THREE.Vector3(TC.x,2,TC.z)},uSun:{value:new THREE.Vector3(0,1,0)},uMoon:{value:new THREE.Vector3(0,-1,0)},uDay:{value:1},uTwi:{value:0},
    uCloud:{value:0.3},uStrat:{value:0},uDark:{value:0},uFog:{value:0},uFlash:{value:0},uDrift:{value:new THREE.Vector2()},uStars:{value:0},uNoise:{value:noise},
    uTime:U.time,uSnow:U.snow,uMoonK:{value:0.6},uMoonSun:{value:new THREE.Vector3(0,1,0)},uBow:{value:0},uAur:{value:0},uDog:{value:0},uComet:{value:0},uMet:{value:0},uMHalo:{value:0},uPillar:{value:0},uTest:{value:0},uBolt:{value:new THREE.Vector3(0,0,-1)},uCam:{value:new THREE.Vector3()}};
  const SKYV=`varying vec3 vW;varying vec3 vN;\n`;
  const SKYF=`varying vec3 vW;varying vec3 vN;uniform vec3 uE,uSun,uMoon,uCam,uMoonSun,uBolt;uniform float uBow,uTest,uAur,uDog,uComet,uMet,uMHalo,uPillar;uniform float uDay,uTwi,uCloud,uStrat,uDark,uFog,uFlash,uStars,uTime,uSnow,uMoonK;uniform vec2 uDrift;uniform sampler2D uNoise;
float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
vec3 hdir(float k,float lo){float a=h21(vec2(k,1.7))*6.2831853,e=lo+(1.0-lo)*h21(vec2(k,9.1));return normalize(vec3(cos(a)*(1.0-e),e,sin(a)*(1.0-e)));}
// a point of light at direction p: its glow on the sky at d, r its size in radians
float dot2(vec3 d,vec3 p,float r){return smoothstep(r,0.0,acos(clamp(dot(d,p),-1.0,1.0)));}
// distance (radians) from d to the arc from a to b
float arcd(vec3 d,vec3 a,vec3 b){vec3 n=normalize(cross(a,b));float off=abs(asin(clamp(dot(d,n),-1.0,1.0)));vec3 q=normalize(d-n*dot(d,n));
  float ab=acos(clamp(dot(a,b),-1.0,1.0)),aq=acos(clamp(dot(a,q),-1.0,1.0)),bq=acos(clamp(dot(b,q),-1.0,1.0));return aq+bq>ab+0.002?1.0:off;}
vec3 skyAt(vec3 d){
  float el=d.y;vec3 hz=normalize(vec3(d.x,0.0,d.z)+1e-5),sz=normalize(vec3(uSun.x,0.0,uSun.z)+1e-5);
  vec3 zen=mix(vec3(0.006,0.01,0.028),vec3(0.17,0.36,0.74),uDay),hor=mix(vec3(0.02,0.03,0.055),vec3(0.64,0.76,0.92),uDay);
  vec3 col=mix(hor,zen,pow(clamp(el,0.0,1.0),0.45));
  float tw=uTwi*pow(max(0.0,dot(hz,sz)),2.5)*(1.0-smoothstep(0.0,0.45,el));
  col=mix(col,vec3(1.0,0.42,0.16)*mix(0.35,1.0,uDay+0.5*uTwi),tw*0.85);
  col+=vec3(0.9,0.5,0.35)*uTwi*0.12*(1.0-smoothstep(0.0,0.6,el));
  float cs=dot(d,uSun);
  col+=vec3(1.0,0.86,0.62)*(pow(max(cs,0.0),48.0)*0.55+pow(max(cs,0.0),6.0)*0.1)*smoothstep(-0.06,0.02,uSun.y);
  // stars, the Milky Way, and the moon
  if(uStars>0.0){vec2 sp=vec2(atan(d.z,d.x)*95.0,asin(clamp(el,-1.0,1.0))*95.0);vec2 c=floor(sp);float h=h21(c);
    float st=step(0.985,h)*smoothstep(0.42,0.0,length(fract(sp)-0.5))*(0.5+0.5*sin(uTime*(2.0+h*5.0)+h*80.0))*(h-0.985)*60.0;
    float mw=exp(-pow(dot(d,normalize(vec3(0.35,0.42,0.84)))/0.22,2.0))*texture2D(uNoise,sp*0.004).g;
    col+=uStars*(vec3(st)+vec3(0.18,0.19,0.24)*mw*mw)*smoothstep(0.02,0.2,el);
    // a shooting star every few seconds: a short arc, drawn from its tail to its head
    {float per=mix(6.0,0.9,uMet),k=floor(uTime/per),f=fract(uTime/per)/0.14;if(f<1.0&&h21(vec2(k,3.3))<0.7){vec3 a=hdir(k,0.35),t=normalize(cross(a,vec3(0.0,1.0,0.0))+0.4*vec3(0.0,-1.0,0.0)),b=normalize(a+t*0.22);
      vec3 hd=normalize(mix(a,b,f)),tl=normalize(mix(a,b,max(0.0,f-0.35)));float w=arcd(d,tl,hd);col+=uStars*vec3(1.0,0.96,0.9)*smoothstep(0.0025,0.0,w)*(1.0-f)*1.6;}}
    // two satellites, slow points crossing the sky
    for(int i=0;i<2;i++){float fi=float(i),ph=uTime*0.004*(1.0+fi*0.6)+fi*2.1;vec3 ax=normalize(vec3(0.3+fi,0.2,1.0-fi*0.7));vec3 u0=normalize(cross(ax,vec3(0.0,1.0,0.0))),v0=cross(ax,u0);
      vec3 p=normalize(u0*cos(ph)+v0*sin(ph));if(p.y>0.05)col+=uStars*vec3(0.9)*dot2(d,p,0.0018)*0.9;}
    // a comet some weeks: a head and a tail pointing away from the sun
    if(uComet>0.0){vec3 ch=normalize(vec3(0.35,0.42,-0.6)),tl=normalize(ch-uSun*0.18+vec3(0.0,0.05,0.0));float w=arcd(d,ch,tl),along=acos(clamp(dot(d,ch),-1.0,1.0))/max(1e-3,acos(clamp(dot(ch,tl),-1.0,1.0)));
      col+=uComet*uStars*(vec3(0.85,0.95,1.0)*dot2(d,ch,0.004)*1.5+vec3(0.6,0.75,0.9)*smoothstep(0.012*(0.4+along),0.0,w)*(1.0-clamp(along,0.0,1.0))*0.5);}
    // Jupiter, steady and bright
    col+=uStars*vec3(1.0,0.95,0.85)*dot2(d,normalize(vec3(-0.5,0.55,0.35)),0.0028)*1.4;}
  // Venus, low by the sun after it sets and before it rises
  {vec3 vp=normalize(uSun+vec3(0.0,0.28,0.0)+normalize(cross(uSun,vec3(0.0,1.0,0.0)))*0.12);col+=vec3(1.0,0.98,0.9)*dot2(d,vp,0.0032)*1.8*uTwi*(1.0-uDay*0.8)*step(0.03,vp.y);}
  // an airliner crossing every five minutes: a contrail by day, its lights at night
  {float k=floor(uTime/300.0),f=fract(uTime/300.0);vec3 a=normalize(hdir(k,0.15)*vec3(1.0,0.4,1.0)+vec3(0.0,0.25,0.0)),b=normalize(-a*vec3(1.0,-1.0,1.0)+vec3(0.0,0.2,0.0));
    vec3 hd=normalize(mix(a,b,f)),tl=normalize(mix(a,b,max(0.0,f-0.12)));float w=arcd(d,tl,hd),age=clamp(acos(clamp(dot(normalize(d),hd),-1.0,1.0))/0.5,0.0,1.0);
    col=mix(col,vec3(0.95,0.96,0.98),smoothstep(0.003+0.004*age,0.0,w)*uDay*(1.0-age)*0.7*(1.0-uStrat));
    float bl=step(0.5,fract(uTime*0.9));col+=(1.0-uDay)*(vec3(1.0,0.95,0.9)*dot2(d,hd,0.0016)+vec3(1.0,0.15,0.1)*bl*dot2(d,hd,0.0022));}
  float cm=dot(d,uMoon);
  // the moon's disc: a ball lit from uMoonSun, its dark side faintly lit by the earth; maria from the noise
  if(uMoon.y>-0.05&&cm>0.9997){float m=smoothstep(0.99986,0.99990,cm);vec3 rt=normalize(cross(uMoon,vec3(0.0,1.0,0.0))+vec3(1e-4,0.0,0.0)),up=cross(rt,uMoon);
    vec2 q=vec2(dot(d,rt),dot(d,up))/0.0141;vec3 nrm=q.x*rt+q.y*up-sqrt(max(0.0,1.0-dot(q,q)))*uMoon;
    float lit=smoothstep(-0.04,0.06,dot(nrm,uMoonSun)),cr=texture2D(uNoise,q*0.35+0.5).b,mar=smoothstep(0.45,0.62,texture2D(uNoise,q*0.18+0.2).g);
    vec3 mc=vec3(0.9,0.9,0.86)*(0.78+0.3*cr)*(1.0-0.3*mar);col=mix(col,mc*(lit+0.05)+col*0.2*(1.0-lit),m*(1.0-0.6*uDay));}
  col+=vec3(0.5,0.55,0.62)*pow(max(cm,0.0),400.0)*0.25*(uMoonK-0.25)*1.33*(1.0-uDay)*step(-0.05,uMoon.y);
  // the sun's disc
  float sd=smoothstep(0.99986,0.99992,cs);vec3 sc=mix(vec3(1.0,0.45,0.2),vec3(1.0,0.97,0.9),smoothstep(0.0,0.2,uSun.y))*3.0;
  // the clouds, on a layer a kilometre and a half up, drifting with the wind
  float ce=max(el,0.035);vec2 cp=d.xz/ce*1.5+uDrift;
  float n1=texture2D(uNoise,cp*0.09).r,n2=texture2D(uNoise,cp*0.31+0.37).g,n3=texture2D(uNoise,cp*1.1+0.71).b,n=n1*0.58+n2*0.3+n3*0.12;
  float th=mix(0.72,0.28,uCloud),c=smoothstep(th,th+0.16+0.2*uStrat,n);c=max(c,uStrat*smoothstep(0.25,0.55,n+0.3*uStrat));
  c*=smoothstep(0.03,0.14,el)*0.5+0.5;
  float lit=pow(max(cs,0.0),3.0);
  vec3 cl=mix(vec3(0.72,0.75,0.8),vec3(1.0,0.98,0.94),0.4+0.6*lit*(1.0-uStrat))*mix(0.025,1.0,uDay);
  cl=mix(cl,vec3(1.0,0.5,0.24)*0.9,uTwi*(0.35+0.5*lit)*(1.0-0.5*uStrat));
  cl+=vec3(0.45,0.5,0.6)*uMoonK*0.06*(1.0-uDay);
  cl*=1.0-uDark*0.7*smoothstep(0.35,0.85,n);cl*=1.0-uStrat*0.35;
  col=mix(col+sd*sc*(1.0-c),cl,c);
  col+=vec3(0.75,0.8,1.0)*uFlash*(0.25+0.9*c);
  // the bolt: a jagged line from the cloud base down to the horizon, at the flash's azimuth
  if(uFlash>0.05){vec3 bz=normalize(vec3(uBolt.x,0.0,uBolt.z));float az=dot(normalize(vec3(d.x,0.0,d.z)),bz),side=dot(normalize(vec3(d.x,0.0,d.z)),vec3(-bz.z,0.0,bz.x));
    float jag=0.012*sin(el*90.0+uBolt.y*7.0)+0.008*sin(el*230.0+uBolt.y*3.0);if(az>0.9&&el>0.0&&el<0.45)col+=vec3(0.85,0.9,1.0)*uFlash*3.0*smoothstep(0.0025,0.0,abs(side-jag));}
  // the aurora the program shows on clear winter nights: curtains low in the north, rippling
  if(uAur>0.0&&el>0.0){float az=atan(d.z,d.x),n1=texture2D(uNoise,vec2(az*0.6+uTime*0.003,0.33)).r,n2=texture2D(uNoise,vec2(az*2.3-uTime*0.008,0.71)).g;
    float north=smoothstep(0.1,0.7,-d.z),band=smoothstep(0.04,0.12,el)*(1.0-smoothstep(0.18+0.25*n1,0.5+0.2*n2,el));
    col+=uAur*north*band*(vec3(0.15,0.95,0.45)*(0.4+0.8*n2*n2)+vec3(0.6,0.2,0.7)*smoothstep(0.3,0.5,el)*n1)*0.55;}
  // the moon's ring on misty winter nights; a sun pillar over the sun as it sets in the cold
  if(uMHalo>0.0){float ra=acos(clamp(dot(d,uMoon),-1.0,1.0))*57.2958;col+=uMHalo*vec3(0.75,0.8,0.9)*exp(-pow((ra-22.0)/1.2,2.0))*0.08;}
  if(uPillar>0.0){vec3 sh=normalize(vec3(uSun.x,0.0,uSun.z)),dh=normalize(vec3(d.x,0.0,d.z));float off=acos(clamp(dot(sh,dh),-1.0,1.0));
    col+=uPillar*vec3(1.0,0.7,0.4)*smoothstep(0.02,0.0,off)*smoothstep(0.25,0.0,el-uSun.y)*step(uSun.y-0.01,el)*0.6;}
  // the halo, 22 degrees round the sun, and its two sundogs, on cold bright days
  if(uDog>0.0){float ra=acos(clamp(dot(d,uSun),-1.0,1.0))*57.2958;float ring=exp(-pow((ra-22.0)/0.9,2.0));vec3 sx=normalize(cross(uSun,vec3(0.0,1.0,0.0)));
    float dog=0.0;for(int i=0;i<2;i++){float s=i==0?1.0:-1.0;vec3 p=normalize(uSun*cos(0.384)+sx*s*sin(0.384));dog+=exp(-pow(acos(clamp(dot(d,p),-1.0,1.0))*57.2958/1.3,2.0));}
    col+=uDog*(vec3(1.0,0.92,0.85)*ring*0.12+vec3(1.0,0.85,0.7)*dog*0.45);}
  // a rainbow, opposite the sun, when the sun comes out after rain
  {float ra=acos(clamp(dot(d,-uSun),-1.0,1.0))*57.2958;float bw=smoothstep(0.0,1.0,1.0-abs(ra-41.5)/1.6);
    vec3 rb=clamp(vec3(1.5-abs((ra-42.7)/0.9),1.5-abs((ra-41.6)/0.9),1.5-abs((ra-40.5)/0.9))-0.5,0.0,1.0);col+=rb*bw*uBow*0.35*step(0.0,el);}
  // the far mountains, on the screen's lowest band, and the haze in front of them
  float a=atan(d.z,d.x)/6.2831853;float rg=0.025+0.07*texture2D(uNoise,vec2(a*3.0,0.21)).r*texture2D(uNoise,vec2(a*3.0,0.21)).r*2.2+0.012*texture2D(uNoise,vec2(a*17.0,0.6)).g;
  if(el<rg){float t=1.0-el/rg;vec3 mt=mix(vec3(0.24,0.29,0.36),vec3(0.13,0.17,0.16),smoothstep(0.55,0.9,t))*mix(0.06,1.0,uDay);
    mt=mix(mt,vec3(0.9,0.93,0.97)*mix(0.08,1.0,uDay),smoothstep(0.75,0.95,1.0-t)*smoothstep(0.06,0.09,rg)*(0.5+0.5*uSnow));
    mt=mix(mt,hor,0.45+0.3*uStrat);col=mix(col,mt,smoothstep(0.0,0.004,rg-el));}
  col=mix(col,mix(hor,vec3(0.6,0.62,0.64)*mix(0.03,1.0,uDay),0.6),uFog*0.75);
  // the calibration pattern the operators run at three in the morning: a grid, and colour bars low in the east
  if(uTest>0.0){vec2 g=vec2(atan(d.z,d.x)*12.0,el*24.0);float gl=smoothstep(0.455,0.485,max(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5)));
    vec3 bars=vec3(step(0.5,fract(g.x*0.5)),step(0.5,fract(g.x*0.25)),step(0.5,fract(g.x*0.125)));col=mix(col,vec3(0.3,0.6,0.9),gl*uTest*0.6);
    if(el<0.18&&d.x>0.6)col=mix(col,bars*0.7,uTest*0.8);}
  return col;}
vec3 panel(vec3 d,vec2 tc,float facing,float dist){
  vec3 col=skyAt(d);
  vec2 g=tc/1.2,id=floor(g),f=abs(fract(g)-0.5)*2.0;float fw=max(fwidth(g.x),fwidth(g.y));
  float near=(1.0-smoothstep(0.04,0.25,fw))*(1.0-smoothstep(20.0,90.0,dist)),seam=smoothstep(0.955,0.972,max(f.x,f.y))*near;
  float h=h21(id);col*=(1.0-0.4*seam)*(0.985+0.03*h);
  if(h>0.99999)col*=mix(1.0,0.03,near);else if(h>0.99996)col*=mix(vec3(1.0),vec3(1.05,0.8,1.06),near*near);
  vec2 lp=fract(tc/0.04)-0.5;float lf=1.0-smoothstep(0.08,0.4,max(fwidth(tc.x),fwidth(tc.y))/0.04);
  col*=mix(1.0,0.62+0.55*smoothstep(0.38,0.12,length(lp)),lf*0.7*near);
  vec2 nz=abs(fract(tc/4.8+0.5)-0.5)*4.8;col*=1.0-0.8*smoothstep(0.05,0.03,length(nz))*near*near;
  col*=mix(0.42,1.0,smoothstep(0.04,0.55,facing));col.b*=mix(1.12,1.0,smoothstep(0.0,0.4,facing));
  return col;}
`;
  const SM=reg(new THREE.MeshBasicMaterial({side:THREE.DoubleSide,fog:false}));SM.extensions={derivatives:true};
  SM.onBeforeCompile=s=>{Object.assign(s.uniforms,S);
    s.vertexShader=SKYV+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvW=(modelMatrix*vec4(transformed,1.0)).xyz;vN=normalize(mat3(modelMatrix)*normal);');
    s.fragmentShader=SKYF+s.fragmentShader.replace('#include <tonemapping_fragment>',`
      // the screen's front faces look up (into the void): from below, in the town, you see its back faces, the picture
      vec3 nW=normalize(vN),toC=uCam-vW;bool inside=!gl_FrontFacing;
      vec2 tc=abs(nW.y)>0.6?vW.xz:vec2(abs(nW.x)>abs(nW.z)?vW.z:vW.x,vW.y);
      if(inside){gl_FragColor=vec4(panel(normalize(vW-uE),tc,abs(dot(normalize(toC),nW)),length(toC)),1.0);}
      else{vec2 g=tc/1.2,f=abs(fract(g)-0.5)*2.0;float fw=max(fwidth(g.x),fwidth(g.y)),near=1.0-smoothstep(0.05,0.3,fw);
        float fr=smoothstep(0.88,0.95,max(f.x,f.y))*near,h=h21(floor(g));
        vec3 c=vec3(0.085,0.09,0.095)+vec3(0.12)*fr;c+=vec3(0.1,0.9,0.3)*step(0.75,h)*step(0.5,fract(uTime*0.5+h*7.0))*smoothstep(0.08,0.0,length(fract(g)-vec2(0.2)))*near;
        gl_FragColor=vec4(c,1.0);}
      #include <tonemapping_fragment>`);};
  SM.customProgramCacheKey=()=>'paradise-sky';
  {const NR=90,NT=320,P=[],I=[];
    for(let j=0;j<=NR;j++)for(let i=0;i<=NT;i++){const r=Math.sin(j/NR*Math.PI/2),th=i/NT*Math.PI*2;P.push(A*r*Math.cos(th),screenY(r),B*r*Math.sin(th));
      if(i<NT&&j<NR){const a=j*(NT+1)+i,b=a+1,c=a+NT+1,d=c+1;I.push(a,b,c,b,d,c);}}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);g.computeVertexNormals();
    const m=new THREE.Mesh(g,SM);m.userData.info=card('sky');pick.push(m);root.add(m);m.frustumCulled=false;}

  // ---- the void: trusses on an 80 m grid, hung from the rock; catwalks, cooling, rain mains, ducts, lamps ----
  const {kit}=makeKits(THREE),K=kit(),G=K.G;
  const S8=80,inR=(x,z,m=0.975)=>rho(x,z)<m;
  // how far the dome rises over the straight line from a to b (sampled): a straight piece is lifted by that much
  const sag=(ax,az,bx,bz)=>{const ya=screenY(rho(ax,az)),yc=screenY(rho(bx,bz));let m=0;for(let k=1;k<8;k++){const f=k/8;m=Math.max(m,screenY(rho(ax+(bx-ax)*f,az+(bz-az)*f))-(ya+(yc-ya)*f));}return m;};
  const yb=(x,z)=>screenY(rho(x,z))+3.5;
  const STEEL=0x6c7074,GRATE=0x3c3e40,BLUE=0x2f5f9a,GREEN=0x3e7a52,TRAY=0xb89a2a,DUCT=0x9aa0a6,RED=0xa02a20;
  const seg=(ax,az,bx,bz,line)=>{const lift=sag(ax,az,bx,bz)+0.6,ya=yb(ax,az)+lift,yc=yb(bx,bz)+lift,mx=(ax+bx)/2,mz=(az+bz)/2,ym=(ya+yc)/2;
    K.pipe('steel',STEEL,ax,ya,az,bx,yc,bz,0.55,G.box);K.pipe('steel',STEEL,ax,ya+8,az,bx,yc+8,bz,0.5,G.box);
    K.pipe('steel',STEEL,ax,ya,az,mx,ym+8,mz,0.28,G.box);K.pipe('steel',STEEL,mx,ym+8,mz,bx,yc,bz,0.28,G.box);
    K.pipe('steel',STEEL,ax,ya,az,ax,ya+8,az,0.35,G.box);
    if(line==='x'){K.add('steel',G.box,GRATE,mx,ym+0.45,mz+1.1,{sx:S8,sy:0.08,sz:1.2,rz:Math.atan2(yc-ya,S8)});
      K.pipe('pipes',GREEN,ax,ya+4.5,az-1.2,bx,yc+4.5,bz-1.2,0.32);}
    else K.pipe('pipes',TRAY,ax+1,ya+6.5,az,bx+1,yc+6.5,bz,0.3,G.box);};
  const nodes=[];
  for(let z=-880;z<=880;z+=S8)for(let x=-1280;x<1280;x+=S8)if(inR(x,z)&&inR(x+S8,z))seg(x,z,x+S8,z,'x');
  for(let x=-1280;x<=1280;x+=S8)for(let z=-880;z<880;z+=S8)if(inR(x,z)&&inR(x,z+S8))seg(x,z,x,z+S8,'z');
  for(let z=-880;z<=880;z+=S8)for(let x=-1280;x<=1280;x+=S8)if(inR(x,z)){const y=yb(x,z)+sag(x-S8,z,x+S8,z)+0.6,top=roofY(rho(x,z));nodes.push([x,y,z]);
    K.pipe('steel',0x8a8c8e,x,y+8,z,x,top,z,0.18);K.add('steel',G.box,0x5a5c5e,x,top-0.4,z,{sx:2.2,sy:0.8,sz:2.2});
    if(((x/S8)+(z/S8))%2===0)K.add('lamp',G.box,0xfff2d0,x,y+2.6,z+1.1,{sx:0.5,sy:0.25,sz:0.5});}
  // rain mains: between the trusses, just over the tiles, a drop to every fourth tile's corner beneath them
  for(let z=-840;z<=840;z+=S8)for(let x=-1280;x<1280;x+=20)if(inR(x,z,0.97)&&inR(x+20,z,0.97)){const l=sag(x,z,x+20,z),a=screenY(rho(x,z))+1.6+l,b=screenY(rho(x+20,z))+1.6+l;
    K.pipe('pipes',BLUE,x,a,z,x+20,b,z,0.2);K.pipe('pipes',BLUE,x+10,(a+b)/2,z,x+10,(a+b)/2-1.4,z,0.06);}
  // the air: one trunk in from the air plant on the east, branches every 240 m, a diffuser down through the tiles every 80
  const DY=(x,z)=>screenY(rho(x,z))+15+sag(x-40,z,x+40,z)+sag(x,z-40,x,z+40);
  {let px=1300,pz=ZC-30;for(let x=1240;x>=-1240;x-=40){if(!inR(x,pz,0.97))continue;K.pipe('duct',DUCT,px,DY(px,pz),pz,x,DY(x,pz),pz,2.3,G.cyl);px=x;}
    K.pipe('duct',DUCT,1335,74,ZC-30,1300,DY(1300,ZC-30),ZC-30,2.3,G.cyl);
    for(let x=-960;x<=960;x+=240){let pzz=ZC-30;for(const dir of [-1,1]){pzz=ZC-30;for(let z=ZC-30+dir*40;Math.abs(z)<900;z+=dir*40){if(!inR(x,z,0.95))break;
        K.pipe('duct',DUCT,x,DY(x,pzz),pzz,x,DY(x,z),z,1.4,G.cyl);pzz=z;
        if(Math.round(z/40)%2===0&&rho(x,z)<0.9){const ys=Math.max(...[[0,0],[2.6,0],[-2.6,0],[0,2.6],[0,-2.6]].map(([a,b])=>screenY(rho(x+a,z+b))));K.pipe('duct',DUCT,x,DY(x,z),z,x,ys+0.6,z,0.7,G.cyl);K.add('duct',G.cone,DUCT,x,ys+0.9,z,{sx:2.2,sy:1.2,sz:2.2,rx:Math.PI});}}}}}
  // a fire main round the ledge, and the screen's frame bolted to it
  for(let i=0;i<240;i++){const t0=i/240*Math.PI*2,t1=(i+1)/240*Math.PI*2,r=1.008,ax=A*r*Math.cos(t0),az=B*r*Math.sin(t0),bx=A*r*Math.cos(t1),bz=B*r*Math.sin(t1);
    K.pipe('pipes',RED,ax,46.5,az,bx,46.5,bz,0.35);K.pipe('steel',STEEL,ax,45.2,az,bx,45.2,bz,0.4,G.box);}
  const VM={steel:reg(new THREE.MeshLambertMaterial({vertexColors:true})),pipes:reg(new THREE.MeshLambertMaterial({vertexColors:true})),duct:reg(new THREE.MeshLambertMaterial({vertexColors:true})),
    lamp:reg(new THREE.MeshBasicMaterial({vertexColors:true}))};
  const vgeo=K.build(),voidG=new THREE.Group();root.add(voidG);
  for(const [k,g] of Object.entries(vgeo)){const m=new THREE.Mesh(g,VM[k]);m.userData.info=card(k==='duct'?'diffusers':k==='pipes'?'mains':'trusses');pick.push(m);voidG.add(m);}

  // ---- the gantries: a bridge across two trusses, running on the catwalk rails; a trolley on it with a tile ----
  const NGAN=16,gan=[];
  {const KB=kit();KB.add('g',G.box,0xd09a20,0,1.6,0,{sx:3,sy:1.6,sz:S8});for(const s of [-1,1]){KB.add('g',G.box,0x2a2c2e,0,0.8,s*S8/2,{sx:5,sy:1.6,sz:2.2});}
    const gb=KB.build().g,KT=kit();KT.add('t',G.box,0x3a3c3e,0,0,0,{sx:3.4,sy:1.4,sz:2.6});KT.add('t',G.box,0x101214,0,-1.6,0,{sx:1.2,sy:0.12,sz:1.2});KT.add('t',G.box,0x6a6c6e,0,-0.9,0,{sx:0.3,sy:1.2,sz:0.3});
    const tb=KT.build().t;const IM1=new THREE.InstancedMesh(gb,VM.steel,NGAN),IM2=new THREE.InstancedMesh(tb,VM.steel,NGAN);
    const beacon=new THREE.InstancedMesh(new THREE.SphereGeometry(0.45,8,6),reg(new THREE.MeshBasicMaterial({color:0xff9020})),NGAN);
    for(const m of [IM1,IM2,beacon]){m.frustumCulled=false;m.userData.info=card('gantry');pick.push(m);root.add(m);}
    for(let i=0;i<NGAN;i++){let z;do{z=-840+S8*Math.floor(R()*21);}while(!inR(0,z+S8,0.9));gan.push({z,ph:R()*100,sp:0.6+R()*0.8,tz:R(),blink:R()});}
    const m4=new THREE.Matrix4(),q=new THREE.Quaternion();
    out.tickG=t=>{gan.forEach((g,i)=>{const zc=g.z+S8/2,half=A*Math.sqrt(Math.max(0,1-(Math.max(Math.abs(g.z),Math.abs(g.z+S8))/B)**2))*0.93-30;
      const x=Math.sin((t*g.sp*0.01+g.ph))*half,y=yb(x,zc)+sag(x-40,zc,x+40,zc)+0.6;m4.compose(new THREE.Vector3(x,y,zc),q,new THREE.Vector3(1,1,1));IM1.setMatrixAt(i,m4);
      const tz=g.z+6+(S8-12)*(0.5+0.5*Math.sin(t*0.05*g.sp+g.tz*9));m4.setPosition(x,y+3.4,tz);IM2.setMatrixAt(i,m4);
      m4.setPosition(x,y+2.8,zc);m4.scale(new THREE.Vector3(1,1,1).multiplyScalar(Math.sin(t*5+g.blink*9)>0?1:0.01));beacon.setMatrixAt(i,m4);m4.identity();});
      IM1.instanceMatrix.needsUpdate=IM2.instanceMatrix.needsUpdate=beacon.instanceMatrix.needsUpdate=true;};}

  // ---- rain and snow: both come down through the screen, in a box round wherever you are looking ----
  const BOX=420,center=new THREE.Vector3(TC.x,0,TC.z);
  const fall=(N,len,mat,speed,isSnow)=>{const P=new Float32Array(N*(isSnow?1:2)*3),Sd=new Float32Array(N*(isSnow?1:2)*4);
    for(let i=0;i<N;i++){const s=[R(),R(),R(),R()];for(let e=0;e<(isSnow?1:2);e++){const k=i*(isSnow?1:2)+e;P[k*3+1]=e;Sd.set(s,k*4);}}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('aSeed',new THREE.BufferAttribute(Sd,4));
    mat.onBeforeCompile=s=>{s.uniforms.uT=U.time;s.uniforms.uC={value:center};s.uniforms.uAmt=isSnow?U.snowFall:U.rain;s.uniforms.uWind=U.wind;
      s.vertexShader='attribute vec4 aSeed;uniform float uT,uAmt,uWind;uniform vec3 uC;\n'+s.vertexShader.replace('#include <begin_vertex>',`
        vec3 transformed=vec3(0.0);float X=uC.x+(aSeed.x-0.5)*${BOX}.0,Z=uC.z+(aSeed.y-0.5)*${BOX}.0;
        float r2=(X*X)/${A*A}.0+(Z*Z)/${B*B}.0,top=45.0+245.0*pow(max(0.0,1.0-r2),0.55)-1.0;
        float y=top-mod(uT*${speed.toFixed(1)}*(0.8+0.4*aSeed.z)+aSeed.w*top,top);
        float sw=${isSnow?'sin(uT*0.9+aSeed.z*30.0)*1.5':'0.0'};
        transformed=vec3(X+sw+uWind*(top-y)*${isSnow?'0.35':'0.12'}-position.y*uWind*${(len*0.12).toFixed(3)},y+position.y*${len}.0,Z+sw*0.6);
        if(aSeed.z>uAmt||r2>0.96)transformed=vec3(0.0,-500.0,0.0);`);};
    mat.customProgramCacheKey=()=>'paradise-fall-'+isSnow;
    const o=isSnow?new THREE.Points(g,mat):new THREE.LineSegments(g,mat);o.frustumCulled=false;o.userData.noWire=true;root.add(o);return o;};
  const rain=fall(14000,3,reg(new THREE.LineBasicMaterial({color:0x9ab0c8,transparent:true,opacity:0.5})),22,false);
  const snowTex=canvasTex(THREE,32,(u,v)=>{const d=Math.hypot(u-0.5,v-0.5);return [255,255,255,255*Math.max(0,1-d*2.2)];});
  const snow=fall(9000,0,reg(new THREE.PointsMaterial({map:snowTex,size:0.7,transparent:true,depthWrite:false,color:0xf4f8ff})),1.4,true);
  out.follow=p=>{const r=rho(p.x,p.z);if(r<0.95&&p.y<screenY(r))center.set(p.x,0,p.z);else center.set(TC.x,0,TC.z);};

  Object.assign(out,{S,rain,snow,voidG,nodes});
  return out;
}
