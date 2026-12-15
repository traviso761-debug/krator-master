// Undertow: the planet's shells and the faces of the cut. An original ocean giant (README, "/undertow"): one ocean
// over a floor of hot high-pressure ice, a rock mantle and an iron core, under a deep atmosphere of amber storm bands.
// The model's unit is a kilometre and the planet's radius is R (1000): not to scale (a world like this would be some
// 13,000 km round); heights above the sea are drawn as they are. Shaders here; what moves is in life.js.
export const R=1000,LAYERS=[['core',0,120],['mantle',120,250],['ice',250,550],['deep',550,900],['twilight',900,970],['sunlit',970,1000],['air',1000,1070]];
export const GLSL=`
float h31(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float vn(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);
  return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fbm(vec3 p){float a=0.5,s=0.0;for(int i=0;i<5;i++){s+=a*vn(p);p*=2.03;a*=0.5;}return s;}
// the storms: xyz the eye's direction, w its radius in radians (0 when it has died)
uniform vec4 uStorm[8];uniform vec4 uStormV[8];uniform float uTime;uniform vec3 uSunD;
// a storm's pull at the unit direction p: x its cover (0 outside), y the spiral, z the eye (0 in the eye)
vec3 stormAt(vec3 p,int i){vec4 s=uStorm[i];if(s.w<=0.0)return vec3(0.0,0.0,1.0);float d=acos(clamp(dot(p,s.xyz),-1.0,1.0))/s.w;if(d>1.6)return vec3(0.0,0.0,1.0);
  vec3 t1=normalize(cross(s.xyz,vec3(0.0,1.0,0.0))+vec3(1e-4)),t2=cross(s.xyz,t1);float ang=atan(dot(p,t2),dot(p,t1))*(s.y>0.0?1.0:-1.0);
  float sp=0.5+0.5*sin(ang*3.0-log(d+0.04)*5.0+uTime*1.5);return vec3((1.0-smoothstep(0.8,1.6,d)),sp,smoothstep(0.05,0.13,d));}
`;
const spin=`vec3 spinY(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(c*p.x-s*p.z,p.y,s*p.x+c*p.z);}`;

export function world(P){
  const {THREE,root,reg,U,card,pick}=P,out={};
  const inj=(m,key,vert,frag,uni={})=>{m.onBeforeCompile=s=>{Object.assign(s.uniforms,U,uni);s.vertexShader='varying vec3 vWp;\n'+s.vertexShader.replace('#include <worldpos_vertex>','#include <worldpos_vertex>\nvWp=(modelMatrix*vec4(transformed,1.0)).xyz;'+(vert||''));
      s.fragmentShader='varying vec3 vWp;\n'+GLSL+spin+'\n'+s.fragmentShader;frag(s);};m.customProgramCacheKey=()=>'undertow-'+key;return m;};
  // ---- the ocean: waves on the normal, the sun's glint, foam in the storms and in their wakes; seen from inside the cut,
  // its far wall is dark water ----
  {const m=reg(new THREE.MeshPhongMaterial({color:0x2a2c7a,specular:0x20244a,shininess:220,side:THREE.DoubleSide}));
    inj(m,'ocean','',s=>{s.fragmentShader=s.fragmentShader.replace('#include <normal_fragment_maps>',`#include <normal_fragment_maps>
      {vec3 p=normalize(vWp);float near=1.0-smoothstep(20.0,300.0,distance(cameraPosition,vWp));float w1=vn(p*900.0+vec3(uTime*0.3,0.0,uTime*0.2)),w2=vn(p*2600.0-vec3(uTime*0.6));vec3 g=vec3(w1-0.5,w2-0.5,(w1+w2)*0.5-0.5)*0.12*near;
        for(int i=0;i<8;i++){vec3 st=stormAt(p,i);g*=1.0+2.0*st.x;}normal=normalize(normal+mat3(viewMatrix)*g);}`)
      .replace('#include <color_fragment>',`#include <color_fragment>
      {vec3 p=normalize(vWp);float foam=0.0;float deep=fbm(p*14.0);diffuseColor.rgb=mix(vec3(0.07,0.06,0.25),vec3(0.2,0.18,0.5),deep);
        for(int i=0;i<8;i++){vec4 s=uStorm[i];if(s.w<=0.0)continue;vec3 st=stormAt(p,i);foam+=st.x*smoothstep(0.55,0.95,st.y)*st.z*0.75;
          vec3 back=-uStormV[i].xyz;float along=dot(p-s.xyz,back)/s.w,side=length(cross(p-s.xyz,back))/s.w;if(along>0.0&&along<5.0)foam+=0.3*(1.0-along/5.0)*(1.0-smoothstep(0.3,0.9,side))*smoothstep(0.45,0.75,vn(p*300.0+vec3(0.0,0.0,uTime*0.05)));}
        foam*=0.75+0.5*vn(p*700.0);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.85,0.88,0.95),clamp(foam,0.0,0.85));}`)
      .replace('#include <dithering_fragment>','#include <dithering_fragment>\nif(!gl_FrontFacing)gl_FragColor=vec4(0.012,0.01,0.05,1.0);');});
    const o=new THREE.Mesh(new THREE.SphereGeometry(R,256,128),m);o.userData.info=card('ocean');pick.push(o);root.add(o);out.ocean=o;}
  // ---- the cloud deck: bands that stream at their own speed by latitude, the storms' spirals and clear eyes, lightning ----
  {const m=reg(new THREE.MeshLambertMaterial({color:0xd8a050,transparent:true,depthWrite:false}));
    inj(m,'clouds','',s=>{s.uniforms.uFlash={value:new Array(8).fill(0)};out.flash=s.uniforms.uFlash;s.fragmentShader='uniform float uFlash[8];\n'+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {vec3 p0=normalize(vWp);float lat=asin(p0.y);vec3 p=spinY(p0,uTime*0.004*sin(lat*7.0));float band=sin(lat*16.0+fbm(p*3.0)*2.8);
        float cov=smoothstep(0.38,0.62,fbm(p*5.0+vec3(0.0,band*0.5,0.0))+0.3*band),grey=0.0,eye=1.0;
        for(int i=0;i<8;i++){vec3 st=stormAt(p0,i);cov=max(cov,st.x*(0.5+0.5*st.y));grey=max(grey,st.x*(0.4+0.6*st.y));eye*=st.z;}
        cov*=eye;vec3 amb=mix(vec3(0.55,0.32,0.12),vec3(0.9,0.66,0.36),clamp(0.45*band+0.5,0.0,1.0));
        diffuseColor.rgb=mix(amb,vec3(0.76,0.76,0.8),grey)*mix(0.82,1.08,vn(p*60.0));diffuseColor.a=cov*0.95;}`)
      .replace('#include <emissivemap_fragment>',`#include <emissivemap_fragment>
      {vec3 p0=normalize(vWp);for(int i=0;i<8;i++){if(uFlash[i]<=0.0)continue;float d=acos(clamp(dot(p0,uStorm[i].xyz),-1.0,1.0))/max(uStorm[i].w,1e-3);totalEmissiveRadiance+=vec3(0.75,0.7,1.0)*uFlash[i]*(1.0-smoothstep(0.1,0.9,d))*diffuseColor.a;}}`);});
    const o=new THREE.Mesh(new THREE.SphereGeometry(R+30,192,96),m);o.renderOrder=2;o.userData.info=card('clouds');pick.push(o);root.add(o);out.clouds=o;}
  // ---- the air's rim: violet at the limb, amber where the sun comes through it ----
  {const m=reg(new THREE.MeshBasicMaterial({color:0xffffff,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));
    inj(m,'rim','',s=>{s.fragmentShader=s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {vec3 n=normalize(vWp),vd=normalize(cameraPosition-vWp);float f=pow(1.0-abs(dot(n,vd)),3.0),lit=smoothstep(-0.25,0.35,dot(n,uSunD));
        diffuseColor.rgb=mix(vec3(0.35,0.22,0.75),vec3(1.0,0.62,0.3),pow(max(0.0,dot(-vd,uSunD)),4.0))*lit;diffuseColor.a=f*0.9;}`);});
    const o=new THREE.Mesh(new THREE.SphereGeometry(R+70,128,64),m);o.renderOrder=3;o.userData.noWire=true;root.add(o);}
  // ---- the ice floor, seen through the water in the cut ----
  {const m=reg(new THREE.MeshLambertMaterial({color:0x9ab8d0}));inj(m,'icefloor','',s=>{s.fragmentShader=s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {vec3 p=normalize(vWp);float n=fbm(p*40.0),r=fbm(p*200.0);diffuseColor.rgb=mix(vec3(0.32,0.42,0.55),vec3(0.62,0.75,0.86),n)*(0.75+0.5*r)*0.55;}`);});
    const o=new THREE.Mesh(new THREE.SphereGeometry(550,160,80),m);o.userData.info=card('icefloor');pick.push(o);root.add(o);}

  // ---- the faces of the cut: one ring for each layer, so each can be clicked; the water is glass, the rest solid ----
  const capMat=(key)=>{const m=new THREE.MeshBasicMaterial({color:0xffffff,transparent:true,side:THREE.DoubleSide,depthWrite:true});
    inj(m,'cap-'+key,'',s=>{s.fragmentShader=s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      {float r=length(vWp);vec3 p=vWp/1000.0;vec3 c;float a=1.0;
        if(r<60.0){c=vec3(1.0,0.92,0.7)*(0.9+0.1*sin(uTime*3.0+r));}
        else if(r<120.0){float n=fbm(p*30.0+vec3(0.0,uTime*0.02,0.0));c=mix(vec3(0.95,0.45,0.1),vec3(1.0,0.75,0.3),n);}
        else if(r<250.0){float n=fbm(vec3(r*0.02,atan(p.y,p.x+p.z)*6.0,0.0));c=mix(vec3(0.32,0.14,0.08),vec3(0.55,0.25,0.12),n);}
        else if(r<550.0){float plume=fbm(vec3(atan(p.y,p.x+p.z)*9.0,r*0.006-uTime*0.002,1.0));c=mix(vec3(0.55,0.72,0.85),vec3(0.85,0.93,0.98),smoothstep(0.4,0.7,plume))*mix(0.75,1.0,(r-250.0)/300.0);}
        else if(r<1000.0){float k=(r-550.0)/450.0;c=mix(vec3(0.03,0.03,0.12),vec3(0.22,0.24,0.66),pow(k,1.6));c+=vec3(0.02,0.03,0.08)*fbm(vec3(atan(p.y,p.x+p.z)*4.0,r*0.01,uTime*0.01));a=mix(0.82,0.55,k);
          float th=exp(-pow((r-930.0)/3.0,2.0))*(0.6+0.4*sin(atan(p.y,p.x+p.z)*80.0+uTime));c+=vec3(0.2,0.25,0.5)*th;a+=0.2*th;}
        else if(r<1070.0){float k=(r-1000.0)/70.0;c=vec3(0.45,0.32,0.7);a=0.22*(1.0-k);
          float deck=smoothstep(1018.0,1022.0,r)*(1.0-smoothstep(1040.0,1046.0,r))*smoothstep(0.35,0.6,fbm(p*80.0+uTime*0.01));c=mix(c,vec3(0.9,0.62,0.3),deck);a=max(a,deck*0.8);}
        else discard;
        for(int i=0;i<7;i++){float b=i==0?60.0:i==1?120.0:i==2?250.0:i==3?550.0:i==4?930.0:i==5?1000.0:1070.0;c*=1.0-0.45*exp(-pow((r-b)/0.9,2.0));}
        diffuseColor=vec4(c,a);}`);});return m;};
  const faces=[];
  for(const axis of ['z','x']){const m=capMat(axis),g=new THREE.Group();for(const [k,r0,r1] of LAYERS){const geo=new THREE.RingGeometry(Math.max(r0,0.001),r1,256,1);if(axis==='x')geo.rotateY(Math.PI/2);
      const o=new THREE.Mesh(geo,m);o.renderOrder=6;o.userData.info=card('layer-'+k);pick.push(o);g.add(o);}root.add(g);faces.push({axis,g,m});}
  out.faces=faces;
  return out;
}
