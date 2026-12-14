// Hearthdeep's rock: the pit's wall as a real surface (buttresses, beds that step in and out, cracks, damp) and the
// stone the floors are worn into. No line in either texture is straight: a ruled line on a floor reads as a plank.
export function rockKit(THREE,{RC,S,BOT,flats}){
  // ---- value noise in space, so the wall has no seam ----
  const hash=(x,y,z)=>{let h=Math.imul(x,374761393)^Math.imul(y,668265263)^Math.imul(z,2147483647-1274126177);h=Math.imul(h^(h>>>13),1274126177);return ((h^(h>>>16))>>>0)/4294967296;};
  const noise=(x,y,z)=>{const i=Math.floor(x),j=Math.floor(y),k=Math.floor(z);let u=x-i,v=y-j,w=z-k;u=u*u*(3-2*u);v=v*v*(3-2*v);w=w*w*(3-2*w);
    const L=(a,b,t)=>a+(b-a)*t;
    return L(L(L(hash(i,j,k),hash(i+1,j,k),u),L(hash(i,j+1,k),hash(i+1,j+1,k),u),v),L(L(hash(i,j,k+1),hash(i+1,j,k+1),u),L(hash(i,j+1,k+1),hash(i+1,j+1,k+1),u),v),w);};
  const fbm=(x,y,z,n)=>{let s=0,a=0.5,t=0;for(let q=0;q<n;q++){s+=a*noise(x,y,z);t+=a;a*=0.5;x*=2.03;y*=2.03;z*=2.03;}return s/t;};
  const ridge=(x,y,z)=>1-Math.abs(2*noise(x,y,z)-1);
  const step=(a,b,x)=>{x=(x-a)/(b-a);x=x<0?0:x>1?1:x;return x*x*(3-2*x);};

  // the beds: which one a height lies in, the height first bent so that no bed runs level
  const bed=(x,y,z)=>{const q=(y+230*(fbm(x/1500+7,y/2600,z/1500,2)-0.5)+60*(noise(x/260,y/400,z/260)-0.5))/74,i=Math.floor(q);return {i,f:q-i};};
  // how far the wall stands out from (+) or in from (-) its mean radius. flats: {a,da,y0,y1} where something is fixed
  // to the wall (the tunnel doors, the conduits), which keeps it near the mean there
  const relief=(a,y)=>{const x=Math.cos(a)*RC,z=Math.sin(a)*RC;
    const open=step(330,700,y),b=bed(x,y,z),h0=hash(b.i,5,9),h1=hash(b.i+1,5,9),out=h0+(h1-h0)*step(0.78,1,b.f);
    let d=34-(56+80*open)*Math.pow(ridge(x/620,y/2300,z/620),2.2)-(34+38*open)*out-58*(fbm(x/170+3,y/190,z/170,3)-0.4)-22*Math.pow(ridge(x/96,y/70,z/96),3)-13*(noise(x/40,y/31,z/40)-0.5);
    let k=1;for(const f of flats){const da=Math.abs(((a-f.a+Math.PI*5)%(Math.PI*2))-Math.PI);k=Math.min(k,Math.max(step(f.da,f.da*1.8,da),step(0,90,Math.max(f.y0-y,y-f.y1))));}
    return Math.min(44,d)*k+8*(1-k);};
  const wallR=(a,y)=>RC+relief(a,y);

  // ---- one tiling height field, and the two textures made from it ----
  const N=512,H=new Float32Array(N*N),CR=new Float32Array(N*N);
  const tn=(x,y,p,s)=>{const i=Math.floor(x),j=Math.floor(y);let u=x-i,v=y-j;u=u*u*(3-2*u);v=v*v*(3-2*v);const w=(q)=>((q%p)+p)%p,h=(a,b)=>hash(w(a),w(b),s);
    return (h(i,j)*(1-u)+h(i+1,j)*u)*(1-v)+(h(i,j+1)*(1-u)+h(i+1,j+1)*u)*v;};
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){const qx=x/N+0.09*(tn(x/N*5,y/N*5,5,31)-0.5),qy=y/N+0.09*(tn(x/N*5,y/N*5,5,32)-0.5);let s=0.06,a=0.3;for(let o=0,p=5;o<6;o++,p*=2){const v=tn(qx*p,qy*p*(o<3?2:1),p*(o<3?2:1),o+1);s+=a*(o%2?1-Math.abs(2*v-1):v);a*=0.72;}s=0.55+(s-0.5)*0.62;
    const wx=x/N*6+1.6*tn(x/N*8,y/N*8,8,21),wy=y/N*6+1.6*tn(x/N*8,y/N*8,8,22);
    const c=1-Math.abs(2*tn(wx,wy,6,23)-1),crack=step(0.965,1,c)*step(0.35,0.6,tn(x/N*5,y/N*5,5,24));
    CR[y*N+x]=crack;H[y*N+x]=s-0.03*crack;}
  const canvasTex=(fn)=>{const c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d'),im=g.createImageData(N,N);
    for(let y=0;y<N;y++)for(let x=0;x<N;x++){const o=(y*N+x)*4,p=fn(x,y);im.data[o]=p[0];im.data[o+1]=p[1];im.data[o+2]=p[2];im.data[o+3]=255;}
    g.putImageData(im,0,0);const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=8;return t;};
  const at=(x,y)=>H[((y+N)%N)*N+((x+N)%N)];
  const grey=(contrast,crack)=>canvasTex((x,y)=>{const l=168+(at(x,y)-0.55)*contrast-CR[y*N+x]*crack;return [l+3,l,l-4];});
  const normals=k=>canvasTex((x,y)=>{const dx=(at(x-1,y)-at(x+1,y))*k,dy=(at(x,y+1)-at(x,y-1))*k,l=Math.hypot(dx,dy,1);return [127.5+127.5*dx/l,127.5+127.5*dy/l,127.5+127.5/l];});
  const rockT=grey(250,24),rockN=normals(16),floorT=grey(105,9),floorN=normals(4);
  // the same texture again at a tenth and at three times the scale, so that it never reads as a tile
  const unTile=m=>{m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <map_fragment>',
    'vec4 tA=texture2D(map,vUv),tB=texture2D(map,vec2(vUv.x*0.1,vUv.y*0.1+vUv.x*0.05)),tC=texture2D(map,vec2(vUv.x*2.7+vUv.y*0.6,vUv.y*2.7-vUv.x*0.35));diffuseColor.rgb*=tA.rgb*(tB.rgb*1.5)*(0.45+0.85*tC.rgb)*1.05;');};return m;};
  const mat=(o)=>unTile(new THREE.MeshPhongMaterial(Object.assign({specular:0x0c0b0a,shininess:6},o)));
  const wallM=mat({color:0xffffff,vertexColors:true,map:rockT,normalMap:rockN,side:THREE.BackSide});
  const stone=mat({color:0xa39a90,map:rockT,normalMap:rockN});
  const floor=mat({color:0x8b857e,map:floorT,normalMap:floorN,specular:0x1c1a18,shininess:18});

  // the colour of the rock itself at a point: its bed's own, dulled into the rest
  const c9=new THREE.Color();
  const hue=(c,x,y,z)=>{const b=bed(x,y,z);c.setHSL(0.055+0.045*hash(b.i,2,1),0.07+0.17*hash(b.i,3,1),0.33+0.22*hash(b.i,11,3));return c.lerp(c9.setHSL(0.07,0.1,0.43),0.35);};
  const cut=unTile(new THREE.MeshBasicMaterial({vertexColors:true,map:rockT,side:THREE.DoubleSide}));

  // ---- the wall ----
  function wall(){const SX=440,SY=300,h=S-BOT,geo=new THREE.CylinderGeometry(RC,RC,h,SX,SY,true),p=geo.attributes.position,u=geo.attributes.uv,col=new Float32Array(p.count*3),c=new THREE.Color(),c2=new THREE.Color();
    for(let i=0;i<p.count;i++){const a=Math.atan2(p.getZ(i),p.getX(i)),y=p.getY(i)+h/2+BOT,d=relief(a,y),x=Math.cos(a)*RC,z=Math.sin(a)*RC;
      p.setXYZ(i,Math.cos(a)*(RC+d),y,Math.sin(a)*(RC+d));u.setXY(i,u.getX(i)*80,y/141);
      // the beds' own colours, dulled into each other; veins; damp running down; dark in the recesses; baked at the bottom
      hue(c,x,y,z);
      const vein=step(0.955,1,ridge(x/210,y/330+3,z/210))*step(0.5,0.7,noise(x/600,y/600+9,z/600));c.lerp(c2.setRGB(0.66,0.6,0.5),vein*0.6);
      const damp=step(0.6,0.8,noise(x/90,y/1500,z/90))*step(0.4,0.65,noise(x/700,y/900+4,z/700));c.lerp(c2.setRGB(0.15,0.17,0.15),damp*0.6);
      c.multiplyScalar(0.72+0.5*step(44,-130,d)+0.25*(fbm(x/120,y/120,z/120,2)-0.5));
      const hot=step(-1900,-2600,y);c.lerp(c2.setRGB(0.36,0.2,0.13),hot*0.4);
      col.set([c.r,c.g,c.b],i*3);}
    geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.computeVertexNormals();
    // the two edges of the sheet are one line of the wall: give them one normal
    const n=geo.attributes.normal,w=SX+1;for(let j=0;j<=SY;j++){const A=j*w,B=A+SX,v=new THREE.Vector3(n.getX(A)+n.getX(B),n.getY(A)+n.getY(B),n.getZ(A)+n.getZ(B)).normalize();n.setXYZ(A,v.x,v.y,v.z);n.setXYZ(B,v.x,v.y,v.z);}
    return new THREE.Mesh(geo,wallM);}

  // a floor (or, down, a roof) from radius r0 out to the wall's own line at that height, or to r1
  function ring(r0,y,{down=false,r1=0,tile=130}={}){const geo=new THREE.RingGeometry(Math.max(0.01,r0),RC,180,3).rotateX(down?Math.PI/2:-Math.PI/2),p=geo.attributes.position,u=geo.attributes.uv;
    for(let i=0;i<p.count;i++){const x=p.getX(i),z=p.getZ(i),a=Math.atan2(z,x),f=(Math.hypot(x,z)-r0)/(RC-r0),r=r0+((r1||wallR(a,y)+3)-r0)*f;
      p.setXYZ(i,Math.cos(a)*r,0,Math.sin(a)*r);u.setXY(i,Math.cos(a)*r/tile,Math.sin(a)*r/tile);}
    return geo;}
  return {noise,fbm,step,wallR,wall,ring,stone,floor,cut,hue};
}
