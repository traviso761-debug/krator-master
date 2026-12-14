// ================================================================= XANADU — the roadside shrines of the Prismatic Orders
// One wayside shrine for each of Qiblai's eight monasteries (LORE 6.13): the Order's cult image (77a-xa-statue-cast.js,
// statues/STATUES.md) on a stepped stone plinth under a gilt canopy, a whitewashed back wall with a dark lacquer panel between
// pilasters in the Order's colour, the pilgrims' drums either side, an offering table, pennants in the Order's colour. Family
// 'Shrines'; keys xa_shrine_<order>. Lit (civic). Seeds 30900–30907.
const XA_ORDER_HEX={'flashing-eye':0xc0242a,'history-monks':0xe89a20,'beacon':0xf0c030,'viridian-thought':0x2e8a4a,'iridescent':0x30b0a8,'azure-dream':0x2a4ec0,'violet-storm':0x7a3aa8,'white-lily':0xf2f0e8};
const XA_STATUE_DRAW={geo:{},mats:null};
// the Order's image as a mesh: one indexed geometry with 6 distinct PBR material groups matching XA_STATUE_PARTS
// (smooth-shaded carved alabaster skin, matte painted fresco robe, carved granite lotus throne, glossy cloisonne enamel,
// faceted jewel stone, burnished temple gilt); compatible with xtSplitGroups in 88xc-xt-temple-hall-draw.js
function xnStatue(G,k,x,y,z,ry,s){const S=XA_STATUES[k],D=XA_STATUE_DRAW;
 if(!D.mats)D.mats=[
  new THREE.MeshStandardMaterial({vertexColors:true,flatShading:false,roughness:.54,metalness:.02,side:DS}),
  new THREE.MeshStandardMaterial({vertexColors:true,flatShading:true,roughness:.80,metalness:0,side:DS}),
  new THREE.MeshStandardMaterial({vertexColors:true,flatShading:true,roughness:.88,metalness:0,side:DS}),
  new THREE.MeshStandardMaterial({vertexColors:true,flatShading:false,roughness:.20,metalness:.08,side:DS}),
  new THREE.MeshStandardMaterial({vertexColors:true,flatShading:true,roughness:.12,metalness:.14,side:DS}),
  new THREE.MeshStandardMaterial({color:0xe4b23c,flatShading:true,roughness:.24,metalness:.86,side:DS})];
 if(!D.geo[k]){const g=xaStatueGeo(k),geo=new THREE.BufferGeometry(),col=new Float32Array(g.pos.length);
  const C={skin:[.82,.79,.73],robe:S.colour,stone:[.52,.50,.47],accent:S.accent,gem:S.gem,gold:[1,1,1]};
  XA_STATUE_PARTS.forEach((p,pi)=>{const c=C[p];for(let i=S.vert[pi];i<S.vert[pi+1];i++){col[i*3]=c[0];col[i*3+1]=c[1];col[i*3+2]=c[2];}});
  geo.setAttribute('position',new THREE.BufferAttribute(g.pos,3));geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.setIndex(new THREE.BufferAttribute(g.idx,1));
  geo.computeVertexNormals();
  XA_STATUE_PARTS.forEach((p,pi)=>{const t=S.tri[pi];if(t&&t[1]>0)geo.addGroup(t[0]*3,t[1]*3,pi);});
  geo.computeBoundingSphere();D.geo[k]=geo;}
 const m=new THREE.Mesh(D.geo[k],D.mats);m.position.set(x,y,z);m.rotation.y=ry==null?0:ry;m.scale.setScalar(s==null?1:s);m.userData.inspectLabel=S.name+' — the image';G.add(m);return m;}

function buildXaShrine(G,o,k){reseed(30900+k);const S=XA_STATUES[k],hex=XA_ORDER_HEX[S.id],P=.9,s=S.seated?2.0:1.7,H=S.h*s;
 const st=xC(xPick(XPAL.stone)),wash=xC(xPick(XPAL.wash)),gold=xC(xPick(XPAL.gold)),oc=xC(hex);
 vnReg('Shrine of '+S.name,0,0,3,P+H+2.2);
 for(let i=0;i<3;i++)vB('vStone',0,i*.3,0,5.4-i*.6,.3,5.2-i*.6,0,st);
 // the back wall, the Order's panel on it, a gilt cornice
 vB('xWashB',0,P,-1.6,3.7,H+.8,.45,0,wash);vB('xPaint',0,P+.12,-1.36,2.9,H+.36,.06,0,xC(S.id==='flashing-eye'?0x1c2238:0x35161a));
 vB('xGoldB',0,P+H+.8,-1.6,3.95,.14,.62,0,gold);for(const sx of[-1,1])vB('xPaint',sx*1.62,P,-1.34,.3,H+.6,.1,0,oc);
 xnGiltRoof(0,P,.05,3.7,3.5,0,{frame:H+.5,over:.75});
 xnStatue(G,k,0,P,-.1,0,s);
 // the offering table, three gilt bowls
 vB('vStone',0,P,1.5,1.3,.36,.46,0,st);for(const u of[-.38,0,.38])vBall('xGold',u,P+.47,1.5,.11,gold,.07);
 for(const sx of[-1,1]){xnXDDrums(sx*3.4,0,.2,-sx*Math.PI/2,2.6,3);
  vPst('vPost',sx*3.7,0,3.3,.06,3.5,xC(0x5a4632));xnPennants([sx*1.7,P+H+.9,1.6],[sx*3.7,3.4,3.3],7,[hex,0xe8b830,0xf2efe6]);
  if(xLit())vnLampPost(sx*2.1,0,3.1,2.6);}}
XA_STATUES.forEach((S,k)=>XA.def({key:'xa_shrine_'+S.id.replace(/-/g,'_'),name:'Shrine of '+S.name,family:'Shrines',tags:XTAG_SAC(),nv:1,w:9,d:9,h:Math.round(S.h*(S.seated?2.0:1.7)+3.4),build:(G,o)=>buildXaShrine(G,o,k)}));
