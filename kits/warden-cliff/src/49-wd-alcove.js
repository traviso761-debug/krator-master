// prefix: wd
// ================================================================= wd_alcove_pueblo: stacked cliff rooms under an overhang
// The Mesa Verde grammar (SCOPE 3.3, item 2): warm sandstone rooms stacked in a shelter cave, stepping back so each terrace is the
// walk of the tier above, T-doors onto the terraces, roof hatches and ladders, vigas out of the walls; the topmost rooms washed in
// ochre plaster. The rooms, their doors, hatches and ladders are core/pueblo's plan (KPUEBLO.house, a line block three rows deep:
// every room reachable, its checks KPUEBLO.checkAll); the alcove round them is this kit's record (44-wd-plan.js wdAlcove): the
// back wall, the overhang stepping out bed by bed to its lip, the flanks curling forward, the ledge, the low wall at its edge.
// The ladders are the Hall's (kmRails, kits/kimr/src/45-km-kiva.js).
// Def: wd-alcove (v 0 four cells long, v 1 six).
function wdEdge(c,side){const e=KPUEBLO.edgeOf(c,side),n=KPUEBLO.outN(e[0],e[1],[c.cx,c.cz]),L=Math.hypot(e[1][0]-e[0][0],e[1][1]-e[0][1]);
 return {a:e[0],b:e[1],m:[(e[0][0]+e[1][0])/2,(e[0][1]+e[1][1])/2],t:[(e[1][0]-e[0][0])/L,(e[1][1]-e[0][1])/L],n,L,ry:Math.atan2(n[0],n[1])};}
function wdCell(P,c,S){const h=P.storey,top=c.storeys*h,pts=wdCCW(c.pts);
 prism(c.hero?'plaster':'sand',pts,0,top,wdPal(c.hero?'plaster':'sand'));
 /* the roof's earth cap, a little proud; a plaster band where a terrace meets the wall behind */
 prism('plaster',pts,top,top+.12,wdPal('plaster'));S.cells++;
 /* the vigas out of the front wall under the roof */
 const E=wdEdge(c,'front');for(let k=0;k<3;k++){const s=(k+.5)/3-.5,p=[E.m[0]+E.t[0]*s*E.L*.8,E.m[1]+E.t[1]*s*E.L*.8];
  beam('pole',[p[0]-E.n[0]*.2,top-.2,p[1]-E.n[1]*.2],[p[0]+E.n[0]*.42,top-.24,p[1]+E.n[1]*.42],.09,wdPal('pole'),true,6);S.vigas++;}}
function wdRoomFace(P,r,S){const c=P.byId[r.cell],E=wdEdge(c,'front'),x=E.m[0]+E.t[0]*r.u+E.n[0]*.03,z=E.m[1]+E.t[1]*r.u+E.n[1]*.03,dk=wdPal('dark');
 W(x,r.y0,z,E.ry,()=>{if(r.face==='door'){/* the T-door: narrow below, wide above (2.1 m), a pole lintel */
   box('plain',0,0,0,.64,1.3,.08,dk);box('plain',0,1.25,0,1.04,.85,.08,dk);beam('pole',[-.68,2.16,.02],[.68,2.16,.02],.12,wdPal('pole'),true,6);S.doors++;}
  else{box('plain',0,1.05,0,.48,.46,.08,dk);beam('pole',[-.32,1.55,.02],[.32,1.55,.02],.08,wdPal('pole'),true,5);S.windows++;}});}
function wdHatch(P,H,S){const c=P.byId[H.cell],ry=Math.atan2(c.n[0],c.n[1]);
 W(H.x,H.y+.12,H.z,ry,()=>{box('plain',0,0,0,.8,.04,.8,wdPal('dark'));for(const s of [-1,1]){box('pole',s*.48,0,0,.12,.12,1.05,wdPal('pole'));box('pole',0,0,s*.48,1.05,.12,.12,wdPal('pole'));}
  if(H.ladder)kmRails(-1,1.9,-.12,-.3,.5);});S.hatches++;}
function wdLadder(L,S){W(L.x,L.y0,L.z,L.ry,()=>kmRails(L.y0>0?.1:0,L.y1-L.y0+1.8,0,-.45,.26));S.ladders++;}
function wdAlcoveRock(A,S){const C=A.cliff,x0=C.x0,x1=C.x1;
 /* the ledge, the back wall and the riser over the lip, the overhang's beds, the flanks */
 box('cliff',(x0+x1)/2,-.3,(A.back-4+A.ledge.z1)/2,x1-x0,.32,A.ledge.z1-A.back+4,wdPal('cliffD'));
 S.beds+=wdBeds(C,x0,x1,A.back-4,A.back,0,C.y1);
 let top=0;A.roof.forEach((R,j)=>{box('cliff',(x0+x1)/2+R.set,R.y0,(R.z0+R.z1)/2,x1-x0,R.y1-R.y0,R.z1-R.z0,wdPal(j%2?'cliffD':'cliff'));top=Math.max(top,R.y1);S.beds++;});
 S.beds+=wdBeds(C,x0,x1,A.back,A.lip-.6,top,C.y1);
 S.beds+=wdBeds(C,x0,A.x0,A.back,A.lip-1.5,0,top)+wdBeds(C,A.x1,x1,A.back,A.lip-1.5,0,top);
 /* the low wall at the ledge's edge, its gap where the path goes down */
 const zw=A.lip+.4,g=1.4;box('sand',(A.x0-g/2)/2-.1,0,zw,-A.x0-g/2+.2,.62,.4,wdPal('sand'));box('sand',(A.x1+g/2)/2+.1,0,zw,A.x1-g/2+.2,.62,.4,wdPal('sand'));}
function wdAlcoveBuild(P,A){const S={cells:0,doors:0,windows:0,hatches:0,ladders:0,vigas:0,beds:0},oz=A.off[1];
 if(!PLACE_DRY&&CURREC&&CURREC.tid&&SVTAGS){const M=CM.clone(),at=(x,y,z)=>{const v=new THREE.Vector3(x,y,z+oz).applyMatrix4(M);return [+v.x.toFixed(4),+v.y.toFixed(4),+v.z.toFixed(4)];};
  const r=KPUEBLO.register(P,SVTAGS,{parent:CURREC.tid,culture:'warden',at,ry:CURREC.ry,name:CURREC.name,frag:KIT.frag});wdRegister(A.parts,0,oz);wdSet('registered',r.count+A.parts.length);}
 W(0,0,oz,0,()=>{wdAlcoveRock(A,S);
  P.cells.forEach(c=>wdCell(P,c,S));
  P.rooms.forEach(r=>{if(r.face)wdRoomFace(P,r,S);});
  P.hatches.forEach(H=>wdHatch(P,H,S));
  P.ladders.forEach(L=>wdLadder(L,S));
  /* the way in: the gap in the ledge's wall */
  door(0,0,A.lip+.6,0,1.4,2.1);});
 wdSet('plan',P.id);wdSet('rooms',P.rooms.length);wdSet('pop',P.census.pop);for(const k in S)wdSet(k,S[k]);return S;}
const WD_ALC_BOX=[0,1].map(v=>wdAlcove(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-alcove',name:'Warden: stacked cliff rooms under an overhang',seed:9903,cut:false,w:WD_ALC_BOX.w,d:WD_ALC_BOX.d,h:WD_ALC_BOX.h,budget:160000,
 tags:{types:['dwelling-multi'],wealth:'middle',style:'warden',role:'dwelling'},
 note:'a Warden cliff dwelling (SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3, Mesa Verde in feel): sandstone rooms stacked three storeys in a shelter cave, stepping back so each terrace is the walk of the tier above, T-doors, roof hatches and ladders, the top rooms washed in ochre plaster; the rooms are core/pueblo\'s plan (every room reachable), the overhang steps out bed by bed over them. v 0 four cells long, v 1 six',
 build(o){const v=o.v|0,P=WD.alcovePlan(v);wdAlcoveBuild(P,wdAlcove(v,P));}});
