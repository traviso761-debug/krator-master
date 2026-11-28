// ================================================================= HOST — the water (Godshearth, station 1): the hot lake, the field's springs and geysers
// The springs, pools and geysers are the geyser kit's (65: WATER.spring and WATER.geyser). THE HOT LAKE is a WATER.open at its level (3,642 m; the page's
// datum) over every ground under it west of the shore (its vents 400 m out tint the water over them: the model's record, 47b's heat), with a shore grid (4 m) flooded from the lake's middle: still water, no surf and no breakers (the
// owner's rule). Past the square the far field carries it flat and painted (44s: far.h, far.color).
const GH_LIN=c=>new THREE.Color(c).convertSRGBToLinear();
const LAKE_DRAW=(function(){const R=TERR.R*1.1,box=[-R,-R,Math.min(R,-120),R],seed=[-R+60,0];
 try{const W=WATER.open({name:GH_LAKE.name,level:GH_LAKE.level,field:.1,bounds:box,bed:terrainH,bedBox:box,
   shore:{cell:4,band:40,seeds:[seed],land:(x,z)=>x>shoreX(z)+80},
   /* THE LAKE'S SHORE VENTS (the model's record, 47b's heat): the water over them paler and greener, mineral and hot (core/water ext/61's tint) */
   tint:{box:[GH_SHORE_V.x-GH_SHORE_V.reach,GH_SHORE_V.z-GH_SHORE_V.reach,GH_SHORE_V.x+GH_SHORE_V.reach,GH_SHORE_V.z+GH_SHORE_V.reach],cell:6,
    at:(x,z)=>{const t=GH_HEAT(x,z)-GH_SOIL;if(t<4)return null;return{c:GH_LIN(t>45?0xd8ece0:0x9ad4c4),a:.25+.5*smooth(4,60,t)};}}});
  const D=WATER.draw(W,{renderOrder:1,roughness:.08,metalness:.05,envMapIntensity:.45,surf:false,breakers:false,pick:true,
   shallow:GH_LIN(0x5aa8a0),deep:GH_LIN(0x1e6670)});   /* clear, warm and mineral: blue-green over the bead sand */
  D.mesh.userData.inspectLabel=GH_LAKE.name;D.mesh.userData.probeSkip=true;return D;}
 catch(e){reportErr('lake: '+e.stack);return null;}})();
// THE TERRACES (44s: GH_TER): 18 multi-lobed scalloped crescentic travertine rimstone basins + radial arcuate cascade curtains
const TER_DRAW=(function(){try{
  const pools=GH_TER.basins.map((b,i)=>WATER.still({name:GH_TER.name+' pool '+i,level:b.y,poly:b.poly}));
  const falls=[];
  const NSEG=56;
  const rimPt=(b,ang)=>{let u=(ang/TAU)*NSEG;u-=Math.floor(u/NSEG)*NSEG;const i0=Math.floor(u)%NSEG,i1=(i0+1)%NSEG,f=u-Math.floor(u);
   const r=b.rad[i0]*(1-f)+b.rad[i1]*f;return GH_TER.toXZ(b.cx+Math.cos(ang)*r,b.ca+Math.sin(ang)*r);};
  // Radial spilling curtains across the convex downslope rimstone arc (-0.52..+0.52 rad) of each main & upper side basin
  GH_TER.basins.forEach((b,bi)=>{
   const nextY=b.main?(bi+1<GH_TER.levels.length?GH_TER.levels[bi+1]:GH_LAKE.level):Math.max(GH_LAKE.level,b.y-.85);
   const drop=Math.max(.35,b.y-nextY);
   const segs=b.main?3:2,amax=b.main?.54:.38;
   for(let k=0;k<segs;k++){
    const a0=-amax+2*amax*k/segs,a1=-amax+2*amax*(k+1)/segs,amid=.5*(a0+a1);
    const p0=rimPt(b,a0),p1=rimPt(b,a1),pm=rimPt(b,amid);
    const dirXZ=GH_TER.toXZ(b.cx+Math.cos(amid)*4,b.ca+Math.sin(amid)*4),cXZ=GH_TER.toXZ(b.cx,b.ca);
    const dx=dirXZ[0]-cXZ[0],dz=dirXZ[1]-cXZ[1],dl=Math.hypot(dx,dz)||1,ux=dx/dl,uz=dz/dl;
    const run=b.main?2.3:1.8;
    falls.push(WATER.fall({name:GH_TER.name+' curtain '+bi+'.'+k,lip:[[p0[0],p0[1],b.y],[p1[0],p1[1],b.y]],dir:[ux,uz],speed:.85,drop,
     foot:[pm[0]+ux*run,pm[1]+uz*run,nextY],fit:true,spread:.65}));
   }});
  const P=WATER.drawPools(pools,{name:GH_TER.name,color:0xffffff,roughness:.06,metalness:.05,envMapIntensity:.5,renderOrder:1,pick:true,
   gradient:{centre:GH_LIN(0x3ba4b4).getHex(),rim:GH_LIN(0xe4ddc8).getHex(),power:1.35}});
  const F=WATER.drawFalls(falls,{name:GH_TER.name+':falls',color:GH_LIN(0xeef2ee),opacity:.74,rowStep:.4,cols:8,spray:false,plunge:false,renderOrder:3});
  return{pools:P,falls:F};}catch(e){reportErr('terraces: '+e.stack);return null;}})();
// THE SPIRES: the vents' sinter chimneys standing up from the bed under the water (Yellowstone Lake's hydrothermal spires), one host mesh, each spire
// placed by its own hash round the vent; and the scalding water over them, a heat hazard on the one bake (KHAZ), where the water is over 45 degC
const GH_SPIRES=(function(){const geos=[],U=(i,k)=>KRAND.unit(KRAND.hash(8160,i,k));
 for(let i=0;i<7;i++){const a=U(i,1)*TAU,r=i?8+34*U(i,2):0,x=GH_SHORE_V.x+Math.cos(a)*r,z=GH_SHORE_V.z+Math.sin(a)*r,b=terrainH(x,z),h=2.5+4.5*U(i,3),rb=1.2+1.6*U(i,4);
  const g=new THREE.CylinderGeometry(rb*.35,rb,h,9,3);g.translate(x,b+h/2-.3,z);geos.push(g);}
 const pos=[],nor=[];geos.forEach(g=>{const G=g.toNonIndexed();pos.push(...G.attributes.position.array);nor.push(...G.attributes.normal.array);});
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));geo.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));
 const mesh=new THREE.Mesh(geo,new THREE.MeshLambertMaterial({color:0xcfc6b0}));mesh.userData.inspectLabel='Sinter spires on the lake\'s bed (the shore vents\' chimneys, under the water)';scene.add(mesh);return mesh;})();
REGISTER({name:'The hot lake\'s shore vents (sinter spires under scalding water)',x:GH_SHORE_V.x,z:GH_SHORE_V.z,y:terrainH(GH_SHORE_V.x,GH_SHORE_V.z)-1,r:48,h:10,
 tags:{hazard:{kind:'heat',danger:.5,falloff:'linear',shape:{type:'cyl',r:45,h:7}}}});
window._water={lakeVents:GH_HEAT(GH_SHORE_V.x,GH_SHORE_V.z),terraces:!!TER_DRAW,creek:false,pools:0,poolMeshes:0,springs:LAYOUT.springs.length,lake:!!LAKE_DRAW};
