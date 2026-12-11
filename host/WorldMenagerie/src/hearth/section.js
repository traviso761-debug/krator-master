// The cutaway, made a true section: seen from outside the pit, everything underground on the camera's side of a plane
// through the spine is cut off, and the cut itself is drawn, the solid rock behind the terraces and between the
// levels, with the rooms that run back into it. The plane turns with the camera and slides away as the camera comes
// in through it, so that from inside nothing is missing.
export function section({THREE,root,renderer,camera,RC,S,BOT,TIERS,tierY,tierR,TH,rock,mkRng}){
  const near=new THREE.Plane(new THREE.Vector3(1,0,0),0),under=new THREE.Plane(new THREE.Vector3(0,1,0),-(S-3)),planes=[near,under],END=90;
  renderer.localClippingEnabled=true;let on=false;
  // how far in from the axis the rock begins at a height, and 0 where the wall itself is the edge
  const solid=[[BOT,-2560,0.01],[-2560,-2500,450],[-1900,-1820,95],...Array.from({length:TIERS},(_,i)=>[tierY(i)-TH,tierY(i),tierR(i)]),[-500,-420,360],[250,330,0.01],[S-70,S-4,300]];
  const rows=[],open=(a,b)=>{const n=Math.max(1,Math.round((b-a)/14));for(let k=0;k<=n;k++)rows.push({y:a+(b-a)*k/n,r:0,gap:k===n});};
  {let y=BOT;for(const [a,b,r] of solid){if(a>y+1)open(y,a);{const n=Math.max(1,Math.round((b-a)/14));for(let k=0;k<=n;k++)rows.push({y:a+(b-a)*k/n,r,gap:k===n});}y=b;}}
  const COLS=7,nv=rows.length*COLS*2,P=new Float32Array(nv*3),C=new Float32Array(nv*3),U=new Float32Array(nv*2),I=[],R=mkRng(808);
  for(let s=0;s<2;s++)rows.forEach((q,j)=>{q.out=RC+230+110*rock.fbm(q.y/240,s*9+2,4,3);for(let c=0;c<COLS-1;c++)if(!q.gap&&j<rows.length-1){const a=(s*rows.length+j)*COLS+c,b=a+COLS;I.push(a,b,a+1,a+1,b,b+1);}});
  const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(P,3));geo.setAttribute('color',new THREE.BufferAttribute(C,3));geo.setAttribute('uv',new THREE.BufferAttribute(U,2));geo.setIndex(I);
  const cut=new THREE.Mesh(geo,rock.cut);cut.frustumCulled=false;cut.userData.info={name:'The rock, cut through',info:'Solid rock between and behind the levels. The homes are dug back into it three rooms deep, and behind those are stores, cisterns and the passages that join one ledge to the next.'};
  // the rooms behind the terraces' faces, on the cut
  const rooms=[];for(let i=0;i<TIERS;i++)for(let f=0;f<6;f++){let r=tierR(i)+3;const n=2+Math.floor(R()*5);for(let k=0;k<n;k++){const w=7+R()*11;rooms.push([r,r+w,tierY(i)-TH+5+f*23,tierY(i)-TH+5+f*23+10+R()*6,R()]);r+=w+2.5;if(R()<0.3)rooms.push([r-2.6,r+6,tierY(i)-TH+5+f*23,tierY(i)-TH+9+f*23,0.95]);}}
  for(const y of [-480,-460]){let r=420;while(r<RC){const w=20+R()*50;if(R()<0.6)rooms.push([r,r+w,y,y+9,R()]);r+=w+12;}}
  const m=rooms.length*2,RP=new Float32Array(m*18),RCo=new Float32Array(m*18),rg=new THREE.BufferGeometry(),col=new THREE.Color();
  for(let s=0;s<2;s++)rooms.forEach((q,i)=>{const v=q[4];col.set(v<0.42?0xd08a44:v<0.6?0xf0b870:v<0.68?0x6f98a8:0x1a1512);const k=0.65+0.35*((v*97)%1);for(let j=0;j<6;j++){const lo=(j===0||j===1||j===3)?1:0.55;RCo.set([col.r*k*lo,col.g*k*lo,col.b*k*lo],((s*rooms.length+i)*6+j)*3);}});
  rg.setAttribute('position',new THREE.BufferAttribute(RP,3));rg.setAttribute('color',new THREE.BufferAttribute(RCo,3));
  const lit=new THREE.Mesh(rg,new THREE.MeshBasicMaterial({vertexColors:true,side:THREE.DoubleSide}));lit.frustumCulled=false;
  const g=new THREE.Group();g.add(cut,lit);g.traverse(o=>{o.userData.noWire=true;});g.visible=false;root.add(g);

  let lastA=9,lastO=-1;const c=new THREE.Color();
  // a camera at azimuth az, the plane o out from the axis: lay the cut's inner edge along the wall as it stands there
  function lay(az,o){const ca=Math.cos(az),sa=Math.sin(az),u=r=>Math.sqrt(Math.max(0,r*r-o*o)),put=(A,k,w,y,e)=>{A[k]=ca*(o+e)-sa*w;A[k+1]=y;A[k+2]=sa*(o+e)+ca*w;};
    for(let s=0;s<2;s++){const sg=s?-1:1,aw=az+sg*Math.acos(Math.min(1,o/RC));
      rows.forEach((q,j)=>{const r=q.r||rock.wallR(aw,q.y),u0=u(r),u1=u(q.out);for(let k=0;k<COLS;k++){const f=k/(COLS-1),n=(s*rows.length+j)*COLS+k,w=sg*(u0+(u1-u0)*f);put(P,n*3,w,q.y,0);U[n*2]=w/150;U[n*2+1]=q.y/150;
        rock.hue(c,ca*o-sa*w,q.y,sa*o+ca*w);const e=(0.3+1.15*Math.pow(c.g*1.6,2))*(1-0.5*f*f);C[n*3]=c.r*e;C[n*3+1]=c.g*e;C[n*3+2]=c.b*e;}});
      rooms.forEach((q,i)=>{const a=sg*u(q[0]),b=sg*u(q[1]),n=(s*rooms.length+i)*18;[[a,q[2]],[b,q[2]],[a,q[3]],[b,q[2]],[b,q[3]],[a,q[3]]].forEach((v,j)=>put(RP,n+j*3,v[0],v[1],1.2));});}
    for(const a of [geo.attributes.position,geo.attributes.color,geo.attributes.uv,rg.attributes.position])a.needsUpdate=true;}

  // every underground mesh is cut by the same two planes, and a click passes through what is cut away
  const seen=new Set();root.traverse(o=>{if(o===cut||o===lit||!o.material)return;const M=o.material;if(M.type==='ShaderMaterial')return;if(!seen.has(M)){seen.add(M);M.clippingPlanes=planes;M.clipIntersection=true;}
    const cast=o.raycast;o.raycast=function(r,list){const n=list.length;cast.call(this,r,list);if(on)for(let i=list.length-1;i>=n;i--){const p=list[i].point;if(p.y<S-3&&near.distanceToPoint(p)<0)list.splice(i,1);}};});
  return ()=>{const x=camera.position.x,z=camera.position.z,d=Math.hypot(x,z);on=d>RC+50;g.visible=on;
    if(!on){near.normal.set(1,0,0);near.constant=1e7;return;}
    const f=rock.step(RC+50,RC+700,d),o=RC*(1-f)+END*f,az=Math.atan2(z,x);near.normal.set(-x/d,0,-z/d);near.constant=o;
    if(Math.abs(az-lastA)>0.002||Math.abs(o-lastO)>1){lay(az,o);lastA=az;lastO=o;}};
}
