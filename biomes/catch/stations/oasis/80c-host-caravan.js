// ================================================================= HOST — Stair's oasis: the caravans' set pieces, DRAWN
// Draws 45d-host-caravan-plan.js's records (CARAVAN.pieces). Each piece is a registered record (core/tags, REGISTER) before a
// mesh is made for it. The tents are the Tents kit's own (kits/tents, sealed as TNK by 79b: TNK.proto in the people's dress,
// seeded by world, cell and index); everything else is built here from a few primitives, full size, never scaled to mean
// less, textured from the material library through this station's own pack ('caravan': biomes/catch/caravan/materials.json).
// A prop is built once and instanced at every place it stands (one InstancedMesh per prop and material); a one-off fixture
// (a picket line, the draw stage) is merged by material. The station's checks (STATION_CHECKS, 99-host-take.js) ride below.
const CARAVAN_DRAWN=(function(){
 const V3=THREE.Vector3,Q=THREE.Quaternion,M4=THREE.Matrix4,E=THREE.Euler;
 const PACK='caravan',LIB=n=>{if(typeof KMAT==='undefined'||KMAT.mode!=='lib')return null;const e=KMAT.packed(PACK,n);return e?{e,t:KMAT.textures(e,{aniso:8})}:null;};
 // the materials: a library family each (the pack), its colour when the pack is missing, its metalness
 const MDEF={sack:[0xb09a74,0],palmmat:[0xc0a070,0],plank:[0x8a6a4c,0],timber:[0x7a5a3e,0],rope:[0xb8a07a,0],stone:[0x9a8c78,0],
  leather:[0x7a5034,0],terracotta:[0xb0663e,0],alloy:[0xe8ecee,.85],iron:[0x4a4440,.6],straw:[0xd8c088,0],rug:[0x8a2a24,0],horn:[0xd8ccb0,0]};
 /* a set the pack partly greys (tint.keep under 1) is meant to be coloured: its family colour over the map's mean, so the
    lit result averages that colour (left white, burlap, planks and timber read cold grey); a full-colour set stays white */
 const libCol=(L,hex)=>{const k=L.e.tint,m=L.e.mean;if(!(k<1)||!(m>0))return new THREE.Color(0xffffff);const c=new THREE.Color(hex).multiplyScalar(1/Math.max(.25,m)),t=Math.max(c.r,c.g,c.b);return t>.95?c.multiplyScalar(.95/t):c;};   /* the pack entry: tint (keep), mean; no channel over 1 (a colour past white renders a pale map white) */
 const MAT={},TILE={};
 Object.keys(MDEF).forEach(k=>{const L=LIB(k),d=MDEF[k];TILE[k]=L&&L.e.scale?L.e.scale[0]:1;
  MAT[k]=new THREE.MeshStandardMaterial({color:L?libCol(L,d[0]):d[0],map:L?L.t.map:null,normalMap:L?L.t.normalMap:null,roughnessMap:L?L.t.roughnessMap:null,
   roughness:d[1]>.5?.35:1,metalness:d[1]});MAT[k].userData.lib=L?L.e:null;});
 MAT.black=new THREE.MeshBasicMaterial({color:0x050404});
 MAT.water=new THREE.MeshStandardMaterial({color:0x2a5a54,roughness:.08,metalness:.1});
 MAT.chalk=null;   /* the water board's face: a canvas, made when it is drawn */
 TILE.black=1;TILE.water=1;
 // ---------------------------------------------------------------- geometry: parts in a prop's frame (y up, +z its front)
 const part=(mk,g,x,y,z,rx,ry,rz)=>{g.applyMatrix4(new M4().compose(new V3(x||0,y||0,z||0),new Q().setFromEuler(new E(rx||0,ry||0,rz||0)),new V3(1,1,1)));return[mk,g];};
 const box=(w,h,d,ws,hs,ds)=>new THREE.BoxGeometry(w,h,d,ws||1,hs||1,ds||1);
 const cyl=(r0,r1,h,n)=>new THREE.CylinderGeometry(r0,r1,h,n||8,1);
 const lathe=(pts,n)=>new THREE.LatheGeometry(pts.map(p=>new THREE.Vector2(p[0],p[1])),n||14);
 // a pole from a to b ([x, y, z]), radius r
 const pole=(mk,a,b,r,n)=>{const A=new V3(...a),B=new V3(...b),L=A.distanceTo(B),g=cyl(r,r,L,n||6);
  g.applyMatrix4(new M4().compose(A.clone().add(B).multiplyScalar(.5),new Q().setFromUnitVectors(new V3(0,1,0),B.clone().sub(A).normalize()),new V3(1,1,1)));return[mk,g];};
 // a pillow: a box drawn in at its corners and edges (a sack, a bale)
 const pillow=(w,h,d,b)=>{const g=box(w,h,d,6,3,5),p=g.attributes.position;
  for(let i=0;i<p.count;i++){const nx=p.getX(i)/(w/2),ny=p.getY(i)/(h/2),nz=p.getZ(i)/(d/2),e=Math.max(nx*nx,nz*nz);
   p.setXYZ(i,p.getX(i)*(1-b*ny*ny*.6),p.getY(i)*(1-b*e*.7),p.getZ(i)*(1-b*ny*ny*.6)*(1-b*.4*nx*nx));}
  g.translate(0,h/2,0);g.computeVertexNormals();return g;};
 // box-projected UVs in metres over the family's tile (so a texture reads at its true scale on every face)
 function uvize(mk,g){g=g.index?g.toNonIndexed():g;if(!g.attributes.normal)g.computeVertexNormals();const p=g.attributes.position,n=g.attributes.normal,s=TILE[mk]||1,uv=new Float32Array(p.count*2);
  for(let i=0;i<p.count;i++){const ax=Math.abs(n.getX(i)),ay=Math.abs(n.getY(i)),az=Math.abs(n.getZ(i));let a,b;
   if(ay>=ax&&ay>=az){a=p.getX(i);b=p.getZ(i);}else if(ax>=az){a=p.getZ(i);b=p.getY(i);}else{a=p.getX(i);b=p.getY(i);}uv[2*i]=a/s;uv[2*i+1]=b/s;}
  g.setAttribute('uv',new THREE.BufferAttribute(uv,2));return g;}
 // merge [mk, geometry] parts into one geometry per material
 function merge(parts){const by={};parts.forEach(([mk,g])=>{(by[mk]=by[mk]||[]).push(uvize(mk,g));});const out={};
  Object.keys(by).forEach(mk=>{const L=by[mk],n=L.reduce((s,g)=>s+g.attributes.position.count,0),P=new Float32Array(n*3),N=new Float32Array(n*3),U=new Float32Array(n*2);let o=0;
   L.forEach(g=>{P.set(g.attributes.position.array,o*3);N.set(g.attributes.normal.array,o*3);U.set(g.attributes.uv.array,o*2);o+=g.attributes.position.count;g.dispose();});
   const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.BufferAttribute(P,3));G.setAttribute('normal',new THREE.BufferAttribute(N,3));G.setAttribute('uv',new THREE.BufferAttribute(U,2));
   G.computeBoundingBox();G.computeBoundingSphere();out[mk]=G;});return out;}
 // ---------------------------------------------------------------- THE PROPS (each a list of parts; full size)
 const S=CARAVAN.BOX;
 const PROPS={
  sack:o=>{const[w,h,d]=o.size;return[['sack',pillow(w,h,d,.32)],part('rope',cyl(.035,.06,.12,6),w/2-.02,h*.55,0,0,0,Math.PI/2)];},
  matbale:o=>{const[w,h,d]=o.size;return[['palmmat',pillow(w,h,d,.08)],part('rope',box(.03,h+.02,d+.02),-w/4,h/2,0),part('rope',box(.03,h+.02,d+.02),w/4,h/2,0),part('rope',box(w+.02,.03,d+.02),0,h*.55,0,Math.PI/2,0,0)];},
  bale:o=>{const[w,h,d]=o.size,P=[['sack',pillow(w,h,d,.14)]];[-w/3,0,w/3].forEach(x=>P.push(part('rope',box(.035,h+.03,d+.03),x,h/2,0)));return P;},
  hay:o=>{const[w,h,d]=o.size;return[['straw',pillow(w,h,d,.05)],part('rope',box(.025,h+.02,d+.02),-w/4,h/2,0),part('rope',box(.025,h+.02,d+.02),w/4,h/2,0)];},
  keg:o=>{const[w,h]=o.size,r=w/2,P=[['plank',lathe([[0,0],[r*.86,0],[r*.98,h*.25],[r,h*.5],[r*.98,h*.75],[r*.86,h],[0,h]],16)]];
   [h*.16,h*.84].forEach(y=>P.push(part('iron',new THREE.TorusGeometry(r*.93+.012,.016,4,20),0,y,0,Math.PI/2)));return P;},
  crate:o=>{const[w,h,d]=o.size,P=[['plank',box(w-.04,h-.02,d-.04)]];P[0][1].translate(0,h/2,0);
   [[-1,-1],[1,-1],[-1,1],[1,1]].forEach(([a,b])=>P.push(part('timber',box(.07,h,.07),a*(w/2-.035),h/2,b*(d/2-.035))));
   [.12,h-.12].forEach(y=>{P.push(part('timber',box(w,.07,.03),0,y,d/2-.015),part('timber',box(w,.07,.03),0,y,-d/2+.015));});return P;},
  strongbox:o=>{const[w,h,d]=o.size,P=[['timber',box(w,h,d)]];P[0][1].translate(0,h/2,0);
   [[-1,-1],[1,-1],[-1,1],[1,1]].forEach(([a,b])=>{P.push(part('iron',box(.09,h+.01,.09),a*(w/2-.04),h/2,b*(d/2-.04)));});
   P.push(part('iron',box(w+.01,.05,d+.01),0,h*.5,0),part('iron',box(.1,.06,.04),0,h*.62,d/2+.02));return P;},
  // the top box of the alloy stack stands open: the bars inside came out of a dry ruin bright, not as rust
  strongbox_open:o=>{const[w,h,d]=o.size,t=.04,P=[part('timber',box(w,t,d),0,t/2,0),part('timber',box(w,h,t),0,h/2,d/2-t/2),part('timber',box(w,h,t),0,h/2,-d/2+t/2),
    part('timber',box(t,h,d),w/2-t/2,h/2,0),part('timber',box(t,h,d),-w/2+t/2,h/2,0),part('timber',box(w,t,d),0,h+d*.45,-d/2-.02,-1.35,0,0)];
   for(let r=0;r<2;r++)for(let k=0;k<5;k++)P.push(part('alloy',box(.11,.07,d-.14),-w/2+.14+k*.14,t+.04+r*.075,0,0,0,0));
   [[-1,-1],[1,-1],[-1,1],[1,1]].forEach(([a,b])=>P.push(part('iron',box(.09,h+.01,.09),a*(w/2-.04),h/2,b*(d/2-.04))));return P;},
  cellcase:o=>{const[w,h,d]=o.size,P=[['leather',pillow(w,h,d,.05)]];P.push(part('iron',box(.16,.04,.04),0,h*.8,d/2+.01),part('iron',box(.16,.04,.04),0,h*.8,-d/2-.01));return P;},
  cellcase_open:o=>{const[w,h,d]=o.size,t=.04,P=[part('leather',box(w,t,d),0,t/2,0),part('leather',box(w,h*.7,t),0,h*.35,d/2-t/2),part('leather',box(w,h*.7,t),0,h*.35,-d/2+t/2),
    part('leather',box(t,h*.7,d),w/2-t/2,h*.35,0),part('leather',box(t,h*.7,d),-w/2+t/2,h*.35,0)];
   for(let k=0;k<5;k++){const a=k%3,b=Math.floor(k/3);P.push(part('alloy',cyl(.075,.075,h*.8,12),-w/2+.11+a*.2,t+h*.4,(b-.5)*.2),part('iron',cyl(.078,.078,.05,12),-w/2+.11+a*.2,t+h*.55,(b-.5)*.2));}return P;},
  qirba:o=>{const[w,h,d]=o.size,g=new THREE.SphereGeometry(.5,14,9);g.scale(w,h,d);g.translate(0,h/2,0);const P=[['leather',g]];
   [[-1,-1],[1,-1]].forEach(([a])=>P.push(part('leather',cyl(.03,.045,.16,6),a*w*.42,h*.55,d*.2,0,0,a*1.2)));P.push(part('rope',cyl(.03,.035,.1,6),w*.5,h*.5,0,0,0,Math.PI/2));return P;},
  jar:o=>{const[w,h]=o.size,r=w/2;return[['terracotta',lathe([[0,0],[r*.55,0],[r*.85,h*.2],[r,h*.45],[r*.8,h*.78],[r*.42,h*.88],[r*.48,h],[r*.38,h],[r*.3,h*.9],[0,h*.9]],14)]];},
  // a pack saddle (hawiya) set down: two arched trees on side bars, a felt pad under
  saddle:()=>{const P=[part('rug',box(.72,.05,.95),0,.025,0)];
   [-.32,.32].forEach(z=>P.push(part('timber',new THREE.TorusGeometry(.32,.035,5,10,Math.PI),0,.05,z)));
   [-.34,.34].forEach(x=>P.push(part('timber',box(.06,.06,1.05),x,.08,0)));P.push(part('rope',box(.7,.02,.04),0,.37,0));return P;},
  stake:()=>[part('timber',cyl(.03,.02,.55,5),0,.25,0)],
  tripod:()=>{const P=[],top=[0,1.75,0];for(let k=0;k<3;k++){const a=k/3*Math.PI*2;P.push(pole('timber',[Math.cos(a)*.9,0,Math.sin(a)*.9],top,.03));}
   P.push(pole('iron',[0,1.72,0],[0,.62,0],.008,4),part('iron',lathe([[0,0],[.16,.02],[.22,.12],[.22,.3],[.2,.34],[0,.34]],12),0,.3,0));return P;},
  skinstand:o=>{const P=[],top=[0,2.1,0];for(let k=0;k<3;k++){const a=k/3*Math.PI*2+.5;P.push(pole('timber',[Math.cos(a)*.75,0,Math.sin(a)*.75],top,.035));}
   const q=S.qirba.size;for(let k=0;k<(o.n==null?3:o.n);k++){const a=k/(o.n==null?3:o.n)*Math.PI*2,g=new THREE.SphereGeometry(.5,12,8);g.scale(q[1],q[0],q[2]);
    P.push(part('leather',g,Math.cos(a)*.26,1.42,Math.sin(a)*.26,0,-a,0),pole('rope',[Math.cos(a)*.12,2.05,Math.sin(a)*.12],[Math.cos(a)*.24,1.76,Math.sin(a)*.24],.008,4));}return P;},
  rug:o=>[part('rug',box(o.w,.025,o.d),0,.0125,0)],
  counter:o=>{const P=[part('plank',box(o.w,.07,.72),0,.88,0)];[-o.w/2+.25,o.w/2-.25].forEach(x=>{P.push(pole('timber',[x,0,-.32],[x,.85,0],.035),pole('timber',[x,0,.32],[x,.85,0],.035),part('timber',box(.06,.06,.6),x,.42,0));});
   for(let k=0;k<3;k++)P.push(part('terracotta',lathe([[0,0],[.09,0],[.12,.08],[.1,.16],[.06,.2],[0,.2]],10),-o.w/2+.6+k*.35,.915,.12*(k%2?1:-1)));return P;},
  coils:o=>{const P=[];for(let k=0;k<(o.n==null?3:o.n);k++){const g=new THREE.TorusGeometry(.26+.03*(k%2),.045,6,18);P.push(part('rope',g,(k%3-1)*.62,.045+Math.floor(k/3)*.09,(Math.floor(k/3)%2)*.2,Math.PI/2));}return P;},
  anvil:()=>{const P=[part('timber',cyl(.26,.3,.62,10),0,.31,0),part('iron',box(.5,.14,.18),0,.69,0),part('iron',box(.22,.12,.14),0,.56,0),part('iron',cyl(.06,.0,.22,6),.36,.71,0,0,0,Math.PI/2)];
   for(let k=0;k<10;k++){const a=k/10*Math.PI*2;P.push(part('stone',box(.34,.3,.22),1.4+Math.cos(a)*.55,.15,Math.sin(a)*.55,0,-a,0));}
   const ash=cyl(.5,.5,.04,12);P.push(part('iron',ash,1.4,.02,0),part('leather',pillow(.5,.22,.8,.2),1.4,.32,-.95,0,0,.2));return P;},
  steelyard:()=>{const P=[],top=[0,2.7,0];for(let k=0;k<3;k++){const a=k/3*Math.PI*2+.3;P.push(pole('timber',[Math.cos(a)*1.1,0,Math.sin(a)*1.1],top,.045));}
   P.push(pole('rope',[0,2.68,0],[0,2.2,0],.012,4),pole('timber',[-1.3,2.12,0],[.5,2.22,0],.035));
   P.push(pole('rope',[-1.25,2.12,0],[-1.25,.75,0],.01,4),part('iron',cyl(.38,.34,.05,14),-1.25,.72,0),part('stone',box(.18,.16,.14),.45,1.95,0),pole('rope',[.45,2.2,0],[.45,2.03,0],.01,4));
   for(let k=0;k<5;k++)P.push(part('stone',box(.16+.03*k,.12+.02*k,.14+.02*k),.9+k*.26,.06+.01*k,.6));P.push(part('palmmat',box(1.4,.02,1.1),-1.25,.01,0));return P;},
  hornsign:()=>{const P=[part('timber',cyl(.08,.1,3.0,8),0,1.5,0),part('timber',box(1.3,.1,.1),0,2.75,0)];
   [-1,1].forEach(s=>{const c=new THREE.CatmullRomCurve3([new V3(s*.08,2.85,0),new V3(s*.35,3.1,.02),new V3(s*.48,3.45,.08),new V3(s*.36,3.75,.12)]);P.push(['horn',new THREE.TubeGeometry(c,10,.05,6,false)]);});
   P.push(part('plank',box(.9,.5,.05),0,2.3,.06),pole('rope',[-.35,2.7,.06],[-.35,2.55,.06],.008,4),pole('rope',[.35,2.7,.06],[.35,2.55,.06],.008,4));return P;},
  board:()=>{const P=[part('timber',cyl(.06,.07,2.2,6),-.8,1.1,0),part('timber',cyl(.06,.07,2.2,6),.8,1.1,0),part('plank',box(1.8,1.0,.05),0,1.55,.02)];
   for(let k=0;k<5;k++)P.push(part('sack',box(.24,.3,.01),-.6+k*.3,1.55+((k%2)?.12:-.1),.05));return P;},
  tally:o=>{const P=[part('timber',cyl(.1,.12,2.4,8),0,1.2,0)];for(let k=0;k<(o.n==null?10:o.n);k++)P.push(part('black',box(.12,.018,.02),0,.5+k*.055,.105));return P;},
  ladders:()=>{const P=[];[-.22,.22].forEach(x=>P.push(part('timber',box(.06,.06,4.2),x,.04,0)));for(let k=0;k<12;k++)P.push(part('timber',cyl(.022,.022,.46,5),0,.05,-1.95+k*.35,0,0,Math.PI/2));
   for(let k=0;k<2;k++)P.push(part('rope',new THREE.TorusGeometry(.35,.03,5,16),1.0,.03+k*.06,-.8+k*.15,Math.PI/2));return P;},
  fodderheap:o=>{const g=new THREE.SphereGeometry(1,14,6,0,Math.PI*2,0,Math.PI/2);g.scale(o.r,o.h,o.r*.8);return[['straw',g]];},
  cairn:o=>{const P=[];for(let k=0;k<40;k++){const t=k/40,a=k*2.4,rr=o.r*(1-t)*.95,g=new THREE.IcosahedronGeometry(.22+.12*(1-t),0);g.scale(1.2,.7,1);
    P.push(part('stone',g,Math.cos(a)*rr,t*o.h*.9+.1,Math.sin(a)*rr,0,a,0));}
   P.push(part('horn',box(.3,.18,.42),0,o.h+.05,0));[-1,1].forEach(s=>{const c=new THREE.CatmullRomCurve3([new V3(s*.12,o.h+.12,.05),new V3(s*.35,o.h+.3,0),new V3(s*.42,o.h+.6,-.1)]);P.push(['horn',new THREE.TubeGeometry(c,8,.04,6,false)]);});
   for(let k=0;k<6;k++){const a=k/6*Math.PI*2+.3;P.push(part('stone',box(.12,.05,.12),Math.cos(a)*(o.r+.25),.025,Math.sin(a)*(o.r+.25),0,a,0));}return P;},
  trough:o=>{const L=o.len,P=[part('stone',box(L,.12,.7),0,.06,0),part('stone',box(L,.5,.12),0,.25,.29),part('stone',box(L,.5,.12),0,.25,-.29),part('stone',box(.12,.5,.7),L/2-.06,.25,0),part('stone',box(.12,.5,.7),-L/2+.06,.25,0)];
   const w=new THREE.PlaneGeometry(L-.24,.46);w.rotateX(-Math.PI/2);P.push(part('water',w,0,.38,0));return P;},
  shaduf:()=>{const P=[part('timber',cyl(.1,.12,2.8,8),-.45,1.4,0),part('timber',cyl(.1,.12,2.8,8),.45,1.4,0),part('timber',cyl(.05,.05,1.1,6),0,2.6,0,0,0,Math.PI/2)];
   const a=new V3(0,1.5,-2.0),b=new V3(0,3.4,4.2);P.push(pole('timber',a.toArray(),b.toArray(),.06));
   const cw=new THREE.IcosahedronGeometry(.38,0);cw.scale(1,.8,1.1);P.push(part('stone',cw,0,1.35,-2.15));
   P.push(pole('rope',b.toArray(),[0,1.0,4.25],.012,4),part('leather',lathe([[0,0],[.16,0],[.2,.3],[0,.3]],10),0,.7,4.25));return P;},
  windlass:()=>{const P=[];[[-1,0],[1,0],[0,-1],[0,1]].forEach(([a,b])=>P.push(part('timber',box(a?.22:2.1,.25,b?.22:2.1),a*.95,.12,b*.95)));
   const hole=new THREE.PlaneGeometry(1.68,1.68);hole.rotateX(-Math.PI/2);P.push(part('black',hole,0,.2,0));
   [-1.25,1.25].forEach(x=>{P.push(pole('timber',[x,0,-.6],[x,1.5,0],.07),pole('timber',[x,0,.6],[x,1.5,0],.07));});
   P.push(part('timber',cyl(.18,.18,2.3,12),0,1.5,0,0,0,Math.PI/2),part('iron',box(.04,.5,.04),1.35,1.3,0),part('iron',box(.25,.04,.04),1.42,1.05,0));
   P.push(pole('rope',[0,1.32,.1],[0,.1,.1],.015,4));for(let k=0;k<6;k++)P.push(part('rope',new THREE.TorusGeometry(.19,.018,4,12),-.6+k*.06,1.5,0,0,Math.PI/2,0));return P;},
  tent:null};
 // the oasis water board: the five oases in four tongues, chalked, and each one's water marked
 function boardFace(){const c=document.createElement('canvas');c.width=512;c.height=288;const x=c.getContext('2d');x.fillStyle='#2e2a26';x.fillRect(0,0,512,288);
  x.strokeStyle='#8a7a66';x.lineWidth=8;x.strokeRect(4,4,504,280);x.fillStyle='#e8e2d4';x.font='bold 22px serif';x.fillText('WATER  ·  STAIR TO THE TWINS',22,34);
  const S={kolli:'full, cold',arfwai:'low',stair:'full',bitta:'bitter: boil',lasso:'good'},O=typeof CATCH!=='undefined'&&CATCH.OASES?CATCH.OASES:[];
  x.font='17px serif';O.forEach((o,i)=>{const y=72+i*44,n=o.names||{};x.fillStyle='#f2ecde';x.fillText([n.yuni,n.izani,n.dasri,n.xanadui].filter(Boolean).join(' · '),22,y);
   x.fillStyle='#d8c8a0';x.fillText(S[o.key]||'',350,y);x.strokeStyle='#e8e2d4';x.lineWidth=2;const m=o.key==='arfwai'?2:o.key==='bitta'?1:4;
   for(let k=0;k<m;k++){x.beginPath();x.moveTo(440+k*9,y-14);x.lineTo(440+k*9,y+2);x.stroke();}});
  const t=new THREE.CanvasTexture(c);t.encoding=THREE.sRGBEncoding;t.anisotropy=8;return new THREE.MeshStandardMaterial({map:t,roughness:1});}
 PROPS.waterboard=()=>{const P=PROPS.board().slice(0,2);P.push(part('chalk',box(1.8,1.0,.05),0,1.55,.02));return P;};
 // ---------------------------------------------------------------- the banks: a prop built once, instanced everywhere it stands
 const BANK={},ONE={},DRAWN=[];
 const tm=(x,y,z,ry,o)=>new M4().compose(new V3(x,y,z),new Q().setFromEuler(new E(0,ry||0,0)),new V3(1,1,1));
 function stand(key,o,m,tint){if(!BANK[key])BANK[key]={o,parts:null,ms:[],tints:[]};BANK[key].ms.push(m);BANK[key].tints.push(tint==null?1:tint);}
 function oneOff(kind,parts,m){(ONE[kind]=ONE[kind]||[]).push(...parts.map(([mk,g])=>{g.applyMatrix4(m);return[mk,g];}));}
 // the ground under a piece: its lowest point over the footprint (a piece sits on its lowest corner, never in the air)
 const seat=(x,z,r)=>{let m=terrainH(x,z);for(let k=0;k<8;k++){const a=k/8*Math.PI*2;m=Math.min(m,terrainH(x+Math.cos(a)*r,z+Math.sin(a)*r));}return m-.03;};
 // ---------------------------------------------------------------- the pieces
 const TENTS=[];
 CARAVAN.pieces.forEach(p=>{const tags=p.culture?{culture:p.culture}:undefined;
  if(p.kind==='load'){const B=S[p.box],y=seat(p.x,p.z,p.len/2),top=p.units.reduce((m,U)=>Math.max(m,U.ly),0);
   REGISTER({name:p.name,key:'camp.load.'+p.good,x:p.x,z:p.z,y:y-.2,r:Math.hypot(p.len/2,p.rows*B.size[2]/2)+.3,h:top+B.size[1]+.6,tags});
   const last=p.units.length-1,base=tm(p.x,y,p.z,p.ry);
   p.units.forEach((U,i)=>{let prop=B.prop;if(i===last&&(prop==='strongbox'||prop==='cellcase'))prop+='_open';
    const m=base.clone().multiply(tm(U.lx,U.ly,U.lz,U.ry+(p.box==='qirba'?0:0)));stand(prop+'|'+p.box,{size:B.size},m,.86+.28*KRAND.unit(KRAND.hash(STAGE.seed,i,p.id.length,17)));});
   DRAWN.push({p,y});return;}
  if(p.kind==='tent'){let G=null;try{G=TNK.proto(p.def,{dress:p.dress,world:STAGE.seed,cell:p.cell,index:p.index});}catch(e){reportErr('tent '+p.id+': '+(e&&e.message||e));}
   const d=TNK.box(p.def)||{w:4,d:4,h:3},y=seat(p.x,p.z,Math.min(d.w,d.d)*.3);
   const pp=TNK.spec(p.def),form=pp?pp.form:'ridge',role=G?G.userData.role:'family';
   REGISTER({name:p.name,key:'camp.tent.'+p.def,x:p.x,z:p.z,y:y-.2,r:Math.max(d.w,d.d)/2,h:d.h+.5,tags:Object.assign({},TNK.tags(role,null,TNK.dress(p.dress),form),{culture:p.culture})});
   if(G){G.position.set(p.x,y,p.z);G.rotation.y=p.ry;G.traverse(o=>{o.userData.host=true;o.userData.inspectLabel=p.name;});G.updateMatrixWorld(true);scene.add(G);}
   TENTS.push({p,G,y});DRAWN.push({p,y});return;}
  if(p.kind==='picket'){const y0=seat(p.x,p.z,1),P=[],n=p.stakes,dx=Math.cos(p.ry),dz=Math.sin(p.ry);
   REGISTER({name:p.name,key:'camp.picket',x:p.x,z:p.z,y:y0-.3,r:p.len/2+.5,h:1.2,tags});
   for(let k=0;k<n;k++){const t=-p.len/2+k*p.len/(n-1),x=p.x+dx*t,z=p.z+dz*t,y=terrainH(x,z)-.03;P.push(part('timber',cyl(.03,.02,.55,5),x,y+.25,z));
    if(k)P.push(pole('rope',[x-dx*p.len/(n-1),terrainH(x-dx*p.len/(n-1),z-dz*p.len/(n-1))+.3,z-dz*p.len/(n-1)],[x,y+.3,z],.012,4));}
   oneOff('picket',P,new M4());DRAWN.push({p,y:y0});return;}
  if(p.kind==='saddles'){const dx=Math.cos(p.ry),dz=Math.sin(p.ry),y0=seat(p.x,p.z,1);
   REGISTER({name:p.name,key:'camp.saddles',x:p.x,z:p.z,y:y0-.3,r:p.len/2+.6,h:1,tags});
   for(let k=0;k<p.n;k++){const t=-p.len/2+(k+.5)*p.len/p.n,x=p.x+dx*t,z=p.z+dz*t;stand('saddle',{},tm(x,seat(x,z,.45),z,p.ry+Math.PI/2+(KRAND.unit(KRAND.hash(STAGE.seed,k,p.id.length,23))-.5)*.3));}
   DRAWN.push({p,y:y0});return;}
  if(p.kind==='stage'){const P=[],a=p.ry,dx=Math.sin(a),dz=Math.cos(a),lv=POOL.lv;let y0=1e9;
   for(let k=0;k<p.steps;k++){const t=k/(p.steps-1)*p.len,x=p.x-dx*p.len*.3+dx*t,z=p.z-dz*p.len*.3+dz*t,g=terrainH(x,z),top=Math.max(g+.12,lv+.18);y0=Math.min(y0,g);
    const h=Math.max(.25,top-Math.min(g,lv-.4)+.05),sl=box(p.w,h,p.len/p.steps+.08);P.push(part('stone',sl,x,top-h/2,z,0,a,0));}
   REGISTER({name:p.name,key:'camp.stage',x:p.x,z:p.z,y:y0-.5,r:p.len*.7,h:2.5});oneOff('stage',P,new M4());DRAWN.push({p,y:y0});return;}
  const sz={tripod:[1,2],skinstand:[.9,2.3],rug:[1.2,.1],counter:[1.7,1.1],coils:[1,.4],anvil:[1.9,1],steelyard:[1.6,2.8],hornsign:[.8,3.9],board:[1,2.1],waterboard:[1,2.1],
   tally:[.2,2.4],ladders:[2.1,.3],fodderheap:[1.7,1.2],cairn:[2,2.6],trough:[1.9,.6],shaduf:[2.4,3.5],windlass:[1.4,1.9]}[p.kind];
  if(!sz){reportErr('caravan: no prop for '+p.kind);return;}
  const y=seat(p.x,p.z,Math.min(sz[0],1.2)*.8);
  REGISTER({name:p.name,key:'camp.'+p.kind,x:p.x,z:p.z,y:y-.2,r:sz[0]+.3,h:sz[1]+.4,tags});
  if(p.kind==='waterboard'){if(!MAT.chalk)MAT.chalk=boardFace();TILE.chalk=0;}
  const key=p.kind+(['rug','counter','coils','tally','fodderheap','cairn','trough','skinstand'].indexOf(p.kind)>=0?'|'+(p.w||p.len||p.n||p.r||0):'');
  stand(key,p,tm(p.x,y,p.z,p.ry||0));DRAWN.push({p,y});});
 // ---------------------------------------------------------------- the meshes
 const LABEL={sack:'A sack',matbale:'A salt bale in palm matting',bale:'A corded bale',hay:'A fodder bale',keg:'A banded keg',crate:'A slatted crate',strongbox:'An iron-cornered strongbox',
  strongbox_open:'An open strongbox: Ancient alloy bars, bright',cellcase:'A padded cell case',cellcase_open:'An open cell case: Ancient energy cells',qirba:'A water skin (qirba)',jar:'A water jar',
  saddle:'A pack saddle (hawiya)',tripod:'The cook\'s tripod and pot',skinstand:'A stand of water skins',rug:'A rug',counter:'A merchant\'s counter',coils:'Rope coils',anvil:'The smith\'s anvil and hearth',
  steelyard:'The salt buyers\' steelyard',hornsign:'The Brotherhood of the Two Horns\' sign',board:'The licence board',waterboard:'The water board (the five oases)',tally:'The divers\' tally post',
  ladders:'Ladders',fodderheap:'A fodder heap',cairn:'A cairn shrine',trough:'A watering trough',shaduf:'A shaduf',windlass:'The windlass over the shaft',picket:'A picket line',stage:'The draw stage'};
 const meshes=[];
 Object.keys(BANK).forEach(key=>{const kind=key.split('|')[0],b=BANK[key],box=key.split('|')[1],o=box&&S[box]?{size:S[box].size}:b.o,parts=PROPS[kind](o);
  const by={};parts.forEach(([mk,g])=>{(by[mk]=by[mk]||[]).push([mk,g]);});
  Object.keys(by).forEach(mk=>{let G;if(mk==='chalk'){const g=by[mk][0][1].index?by[mk][0][1].toNonIndexed():by[mk][0][1];G=g;}else G=merge(by[mk])[mk];
   const M=new THREE.InstancedMesh(G,MAT[mk],b.ms.length),c=new THREE.Color();b.ms.forEach((m,i)=>{M.setMatrixAt(i,m);if(mk!=='alloy'&&mk!=='black'&&mk!=='water'&&mk!=='chalk'){c.setScalar(b.tints[i]);M.setColorAt(i,c);}});
   if(M.instanceColor)M.instanceColor.needsUpdate=true;M.instanceMatrix.needsUpdate=true;M.computeBoundingSphere&&M.computeBoundingSphere();M.frustumCulled=false;M.name='caravan:'+kind+':'+mk;
   M.userData.host=true;M.userData.inspectLabel=LABEL[kind]||kind;scene.add(M);meshes.push(M);});});
 Object.keys(ONE).forEach(kind=>{const G=merge(ONE[kind]);Object.keys(G).forEach(mk=>{const M=new THREE.Mesh(G[mk],MAT[mk]);M.name='caravan:'+kind+':'+mk;M.userData.host=true;M.userData.inspectLabel=LABEL[kind]||kind;scene.add(M);meshes.push(M);});});
 return{TENTS,DRAWN,meshes,MAT,seat};})();

// ---------------------------------------------------------------- the station's views of its set pieces (no apostrophe or colon in a name)
{const _views=STAGE.views;STAGE.views=function(gh,nearTree){const V=_views(gh,nearTree),H=CARAVAN.HALTS,F=(h,d,a,t)=>{const f=H[h].fire;return viewAt(gh,f[0]+Math.cos(a)*d,f[1]+Math.sin(a)*d,t,f[0],f[1],1);};
 V['An Izani caravan halt, the load wall and the tents']=F(0,30,2.2,5);
 V['A Dasri salt train halt, the picket line']=F(1,34,.6,6);
 V['The merchants row at the Hill foot']=viewAt(gh,222,18,2.6,254,48,1.2);
 V['The watering troughs and the shaduf']=viewAt(gh,POOL.x+70,POOL.z-30,5,POOL.x+40,POOL.z+5,1);
 V['The divers haul and the windlass']=viewAt(gh,PORTAL.x-70,PORTAL.z+55,6,PORTAL.x-30,PORTAL.z,1);
 return V;};}

// ---------------------------------------------------------------- the station's checks (99-host-take.js STATION_CHECKS), each with a negative
const CVCHK={
 // every load fits its bed and is drawn as the kilograms fill whole containers
 beds(errs){return{ok:!errs.length,detail:errs.length?errs.slice(0,3).join('; '):CARAVAN.pieces.filter(p=>p.kind==='load').map(p=>p.id.split('.').pop()+' '+p.kg+' kg / '+p.units.length).join(', ')};},
 // nothing floats and nothing is sunk: every piece's base within a few centimetres under the ground beneath it
 seated(L){const bad=L.filter(d=>{const g=terrainH(d.p.x,d.p.z);return d.y>g+.05||d.y<g-.6;});return{ok:!bad.length,detail:bad.length?bad.length+' off the ground (first '+bad[0].p.id+')':L.length+' pieces on the ground'};},
 // every tent is the Tents kit's own, built with geometry and no error
 tents(T,errs){const bad=T.filter(t=>!t.G||!(t.G.userData.tris>0));return{ok:T.length>0&&!bad.length&&!errs.length,detail:bad.length?'not built: '+bad.map(t=>t.p.def+' '+t.p.dress).join(', '):errs.length?errs[0]:T.length+' tents ('+[...new Set(T.map(t=>t.p.dress))].join(', ')+')'};},
 // every prop material takes its library set when the page runs on the library (a material left on its fallback colour, or on a
 // map that never decoded, reads flat), and every instanced bank's matrices keep their handedness (a mirrored one lights black)
 textured(meshes,mode){const bad=[],seen=new Set();meshes.forEach(M=>{const m=M.material;if(!m||seen.has(m)||!m.isMeshStandardMaterial)return;seen.add(m);
   const k=M.name.split(':')[2];if(k==='water')return;const img=m.map&&m.map.image,w=img&&(img.naturalWidth||img.width);
   if(mode==='lib'&&(!m.map||!(w>0)))bad.push(k+(m.map?' (map not decoded)':' (no map)'));
   else if(mode==='lib'&&m.userData.lib&&m.userData.lib.tint<1&&m.color.getHex()===0xffffff)bad.push(k+' (a greyed set left untinted)');});
  const mir=[],e=new THREE.Matrix4();meshes.forEach(M=>{if(!M.isInstancedMesh)return;for(let i=0;i<M.count;i++){M.getMatrixAt(i,e);if(e.determinant()<=0){mir.push(M.name);break;}}});
  return{ok:!bad.length&&!mir.length,detail:bad.length?'untextured: '+bad.join(', '):mir.length?'mirrored: '+mir.slice(0,3).join(', '):seen.size+' materials on their library sets'};},
 // nothing grows on a set piece (the stage's mask reads CARAVAN.keep)
 clear(T){const bad=T.filter(t=>CARAVAN.on(t.x,t.z));return{ok:!bad.length,detail:bad.length?bad.length+' trees on a set piece (first at '+bad[0].x.toFixed(1)+', '+bad[0].z.toFixed(1)+')':T.length+' trees, none on a set piece'};}};
const _treesAll=()=>(CATCH.TREES||[]).concat(typeof SEDESERT!=='undefined'&&SEDESERT.TREES?SEDESERT.TREES:[]);
function STATION_CHECKS(){return[
 Object.assign({name:'every caravan load fits its bed, drawn as whole containers'},CVCHK.beds(CARAVAN.check())),
 Object.assign({name:'every set piece seated on the ground'},CVCHK.seated(CARAVAN_DRAWN.DRAWN)),
 Object.assign({name:'every tent pitched from the Tents kit'},CVCHK.tents(CARAVAN_DRAWN.TENTS,TNK.errors)),
 Object.assign({name:'no tree on a set piece'},CVCHK.clear(_treesAll())),
 Object.assign({name:'every caravan prop on its library set'},CVCHK.textured(CARAVAN_DRAWN.meshes,typeof KMAT!=='undefined'?KMAT.mode:null))];}
function STATION_NEGATIVES(){const R=[],add=(name,r)=>R.push({name,failed:!r.ok,detail:r.detail});
 {const save=CARAVAN.errors.length;CARAVAN.load('neg.over','potash',99999,'salt_bale',0,0,0,2,1,1);const e=CARAVAN.errors.splice(save);CARAVAN.pieces.pop();add('a load over its bed',CVCHK.beds(e));}
 add('a piece standing in the air',CVCHK.seated([{p:{id:'neg',x:CAMP.x,z:CAMP.z},y:terrainH(CAMP.x,CAMP.z)+2}]));
 add('a tent the kit lacks',CVCHK.tents([{p:{def:'tn-castle-m',dress:'dasri'},G:TNK.proto('tn-castle-m',{dress:'dasri'})}],[]));
 {const f=CARAVAN.HALTS[0].fire;add('a tree at a halt fire',CVCHK.clear([{x:f[0],z:f[1]}]));}
 {const M=new THREE.InstancedMesh(new THREE.BoxGeometry(),new THREE.MeshStandardMaterial(),1);M.name='caravan:neg:sack';M.setMatrixAt(0,new THREE.Matrix4().makeScale(-1,1,1));
  add('a prop on its fallback colour, mirrored',CVCHK.textured([M],'lib'));}
 {const t=new THREE.Texture({width:4,height:4}),m=new THREE.MeshStandardMaterial({map:t});m.userData.lib={tint:.6,mean:.5};
  const M=new THREE.InstancedMesh(new THREE.BoxGeometry(),m,1);M.name='caravan:neg:plank';add('a greyed library set left untinted',CVCHK.textured([M],'lib'));}
 return R;}
