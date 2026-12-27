// ================================================================= HOST — STATION 1: THE YUNI FARMS AND THEIR FIELDS (PLAN.md sections 4 and 5)
// THE VILLAGE is core/hamlet's (KHAMLET.village on the Yuni frontier row, core/hamlet/ext/23: laid in 44w as data; it was the colonists' town row,
// ext/21, until PLAN-YUNI-SITES S3, 2026-12-21): every record registered in core/tags before anything is drawn, then drawn as a STAND-IN AT ITS BOX
// (each is `pending`: the frontier tier's buildings, kits/yuni 59h YFMOD, draw through the Yuni engine, which this page does not carry): a claim
// half sunk in the loess under a flat mud roof, a homestead's longhouse with its yard wall, the big house a tower with two wings, the civic
// building (granary, hall or waystation) with its Gaudi dome; rammed loess walls, flat mud roofs, the Tiebele band on the better houses.
// THE FIELDS: one crop a field (a terrace's field id: KRELIEF.terraces), picked from kits/crops' records for the Cradle's bands (CROPS.at: temperate,
// standard air, semiarid; the bucket by the field's hash, the crop by CROPS.pick seeded by the field's id), drawn by the kit (LOOM.drawCrop) in clumps
// on the core's cell lattice near the LOD spine; past it the ground's field layer carries them.
const CRADLE=(function(){const S=STATION,V=S.VILLAGE,W=99560;
 const R=(V&&V.records)||[];
 // ---------------------------------------------------------------- the crops (kits/crops, read in place)
 const BANDS={warmth:'temperate',atm:'standard',arid:'semiarid'};
 const RESULTS=CROPS.at(BANDS).filter(r=>r.how!=='trade'&&LOOM.CROP_ITEM[r.crop.card]);
 const BUCKETS=['grain','grain','grain','pulse','spinning','spice','dye'];
 const FIELD={};   /* field id -> {crop, bucket} */
 function cropOf(id){if(FIELD[id])return FIELD[id];const h=KRAND.hash(W,CROPS.strHash(id),0x71);let b=BUCKETS[h%BUCKETS.length],p=CROPS.pick(RESULTS,b,{seed:W,salt:id});
  if(!p){b='grain';p=CROPS.pick(RESULTS,'grain',{seed:W,salt:id});}return FIELD[id]={crop:p?p.crop:null,how:p?p.how:null,bucket:b};}
 // ---------------------------------------------------------------- the village: footprints (for the mask), records, stand-ins
 const RECT=R.map(r=>({x:r.x,z:r.z,c:Math.cos(r.ry),s:Math.sin(r.ry),w:r.w/2+2,d:r.d/2+2}));
 function occupied(x,z){for(const q of RECT){const dx=x-q.x,dz=z-q.z,lx=dx*q.c-dz*q.s,lz=dx*q.s+dz*q.c;if(Math.abs(lx)<q.w&&Math.abs(lz)<q.d)return true;}return false;}
 const COL={adobe:0xb88c5e,band:0x2e2622,mud:0xa0744e,thatch:0x9a8458,wood:0x6a4e36,roof:0x8a6a48};
 const ROW=KHAMLET.CULTURES.yuni_frontier||{pending:{}};   /* the row 44w lays the village on (the record's culture is the row's kit, 'yuni') */
 const out={records:R.length,pending:0,crops:{},clumps:0};
 function build(){if(!V||V.error){reportErr('the farms: '+(V?V.error:'no village'));return out;}
  const acc={};const add=(k,g,M)=>{(acc[k]=acc[k]||[]).push({g,M});};
  const BOX=new THREE.BoxGeometry(1,1,1).translate(0,.5,0),DOME=new THREE.SphereGeometry(.5,12,8,0,TAU,0,Math.PI/2).scale(1,2,1),M4=new THREE.Matrix4(),Q=new THREE.Quaternion(),E=new THREE.Euler();
  const put=(k,g,x,y,z,ry,sx,sy,sz)=>add(k,g,new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),Q.clone().setFromEuler(E.set(0,ry,0)),new THREE.Vector3(sx,sy,sz)));
  for(const r of R){const ys=[[0,0],[.45,.45],[-.45,.45],[.45,-.45],[-.45,-.45]].map(o=>terrainH(r.x+o[0]*r.w*Math.cos(r.ry)+o[1]*r.d*Math.sin(r.ry),r.z-o[0]*r.w*Math.sin(r.ry)+o[1]*r.d*Math.cos(r.ry)));
   const y0=Math.min(...ys)-.4,top=Math.max(...ys)+r.h;r.y0=y0;
   REGISTER({name:(ROW.pending[r.key]||{what:r.key}).what.replace(/ \(kits\/yuni.*\)$/,'')+' (the Yuni farms, '+r.role+')',key:r.id,x:r.x,z:r.z,y:y0,r:Math.hypot(r.w,r.d)*.5,h:top-y0+1.5,
    tags:{culture:'yuni',settlement:'cradle-farms',role:r.role,pending:!!r.pending,kit:'yuni:'+r.key}});
   OBSTACLES.push({x:r.x,z:r.z,r:Math.hypot(r.w,r.d)*.5+1,y0:y0-1,y1:top});if(r.pending)out.pending++;}
  for(const r of R){const y0=r.y0,H=r.h+(Math.max(0,terrainH(r.x,r.z)-y0));
   const c=Math.cos(r.ry),sn=Math.sin(r.ry),at=(lx,lz)=>[r.x+lx*c+lz*sn,r.z-lx*sn+lz*c];
   if(r.key==='yu_fr_poor'){/* a claim: a dugout cut into the loess, its front wall and flat mud roof showing */const b0=y0-1.2;
    put('mud',BOX,r.x,b0,r.z,r.ry,r.w*.45,H*.55+1.2,r.d*.45);put('roof',BOX,r.x,b0+H*.55+1.2,r.z,r.ry,r.w*.5,.3,r.d*.5);}
   else if(r.key==='yu_fr_middle'){/* a homestead: the longhouse at the back of its yard, the yard wall in front */const lh=at(0,-r.d*.2);
    put('adobe',BOX,lh[0],y0,lh[1],r.ry,r.w*.7,H*.6,r.d*.35);put('roof',BOX,lh[0],y0+H*.6,lh[1],r.ry,r.w*.72,.3,r.d*.37);put('band',BOX,lh[0],y0+H*.4,lh[1],r.ry,r.w*.7+.05,.35,r.d*.35+.05);
    for(const s of [-1,1]){const p=at(s*r.w*.42,r.d*.1);put('mud',BOX,p[0],y0,p[1],r.ry,.4,1.8,r.d*.55);}const f=at(0,r.d*.37);put('mud',BOX,f[0],y0,f[1],r.ry,r.w*.84,1.8,.4);}
   else if(r.key==='yu_fr_rich'){/* the big house: a tower-house with a wing each side */put('adobe',BOX,r.x,y0,r.z,r.ry,r.w*.36,H,r.d*.4);for(let k=1;k<4;k++)put('band',BOX,r.x,y0+H*k/4,r.z,r.ry,r.w*.36+.06,.4,r.d*.4+.06);
    put('roof',BOX,r.x,y0+H,r.z,r.ry,r.w*.38,.35,r.d*.42);for(const s of [-1,1]){const p=at(s*r.w*.31,0);put('adobe',BOX,p[0],y0,p[1],r.ry,r.w*.26,H*.5,r.d*.6);put('roof',BOX,p[0],y0+H*.5,p[1],r.ry,r.w*.28,.3,r.d*.62);}}
   else if(r.key==='yu_fr_civic'){/* the civic building: a hall under a Gaudi dome */put('adobe',BOX,r.x,y0,r.z,r.ry,r.w*.75,H*.55,r.d*.7);put('band',BOX,r.x,y0+H*.45,r.z,r.ry,r.w*.75+.05,.45,r.d*.7+.05);
    put('adobe',DOME,r.x,y0+H*.55,r.z,r.ry,r.w*.5,H*.45,r.d*.5);}
   else{put(r.role==='works'?'mud':'adobe',BOX,r.x,y0,r.z,r.ry,r.w,H,r.d);put('band',BOX,r.x,y0+H*.62,r.z,r.ry,r.w+.05,.45,r.d+.05);}}
  for(const k in acc){const L=acc[k];
   /* the dome and the box share a surface name: split them so each instanced mesh has one geometry */
   const byG=new Map();for(const e of L){if(!byG.has(e.g))byG.set(e.g,[]);byG.get(e.g).push(e.M);}
   for(const [g,Ms] of byG){const m=new THREE.InstancedMesh(g,new THREE.MeshLambertMaterial({color:COL[k]}),Ms.length);Ms.forEach((M,i)=>m.setMatrixAt(i,M));m.userData.host=true;m.userData.post=true;
    m.userData.inspectLabel={adobe:'Banco adobe (a stand-in: the Yuni kit\'s)',band:'Tiebele band (a stand-in)',mud:'A farm compound\'s mud wall (a stand-in)',roof:'A flat mud roof (a stand-in)',thatch:'Thatch',wood:'Poles and frames'}[k];scene.add(m);}}
  /* THE CANAL'S KERBS: a stone kerb each side of the channel (S.CANAL: 2.2 m of water between them), from the cutting's floor to a quarter metre over
     the water; registered in core/tags in lengths of about 200 m first, then drawn as one instanced mesh */
  {const C=S.CANAL,P=C.pts,hw=C.width*.5,Ms=[],Q=new THREE.Quaternion(),UP=new THREE.Vector3(0,1,0);let k0=0,acc0=0;
   for(let i=1;i<=P.length;i++){const l=i<P.length?Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]):1e9;acc0+=l;if(acc0<200&&i<P.length)continue;
    const a=P[k0],b=P[Math.min(P.length-1,i)],lo=Math.min(a[2],b[2])-C.sink-.1,hi=Math.max(a[2],b[2])+.3;
    REGISTER({name:'The spring canal (a kerbed channel: the Yuni\'s irrigation)',key:'canal:'+k0,x:(a[0]+b[0])/2,z:(a[1]+b[1])/2,y:lo,r:Math.hypot(b[0]-a[0],b[1]-a[1])/2+hw+2,h:hi-lo,
     tags:{culture:'yuni',settlement:'cradle-farms',role:'irrigation',kit:'loom-chasms'}});k0=i;acc0=0;}
   for(let i=0;i<P.length-1;i++){const a=P[i],b=P[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=Math.hypot(dx,dz);if(!(l>.01))continue;const nx=-dz/l,nz=dx/l,ry=Math.atan2(-dz,dx),y=(a[2]+b[2])/2;
    Q.setFromAxisAngle(UP,ry);for(const sd of [1,-1])Ms.push(new THREE.Matrix4().compose(new THREE.Vector3((a[0]+b[0])/2+nx*sd*(hw+.15),y-C.sink-.1,(a[1]+b[1])/2+nz*sd*(hw+.15)),Q.clone(),new THREE.Vector3(l+.05,C.sink+.1+.25,.3)));}
   const G=new THREE.BoxGeometry(1,1,1).translate(0,.5,0),m=new THREE.InstancedMesh(G,new THREE.MeshLambertMaterial({color:0x6a6052}),Ms.length);Ms.forEach((M,i)=>m.setMatrixAt(i,M));
   m.userData.host=true;m.userData.post=true;m.userData.inspectLabel='The spring canal\'s stone kerb';scene.add(m);out.kerbs=Ms.length;}
  window._farms=out;return out;}
 // ---------------------------------------------------------------- the crops and piedmont xeno flora, planted after the kit's ground cover (89z: LAND.build)
 function plant(){const L=BIO.LOD(),c0=BIO.cur;BIO.cur='loom-chasms/fields';let n=0;
  try{BIO.grid('crops',2.2,(x,z)=>{if(BIO.lodD(x,z)>L.floor[0])return 0;return S.farm(x,z)>.6&&!occupied(x,z)?.85:0;},(x,y,z,seed)=>{
    const a=S.terAt(x,z);if(!a||a.part!=='tread')return;const F=cropOf(a.field);if(!F.crop)return;
    n+=LOOM.drawCrop({x,z,crop:F.crop,seed,k:KRAND.unit(KRAND.hash(seed,1,0x72))});out.crops[F.crop.id]=(out.crops[F.crop.id]||0)+1;},
   {box:[-260,-TERR.R,TERR.R,960],patch:.15,noMask:true});}
  finally{BIO.cur=c0;}
  if(LOOM.DATA&&LOOM.drawCradleGuilds){const cix=lineIndex(S.CANAL.pts);
   const blocked=(x,z)=>S.farm(x,z)>.08||occupied(x,z)||!!cix.near(x,z,S.CANAL.cut+S.CANAL.ease+2)||S.laneD(x,z)<2;
   out.xenoPlan=LOOM.DATA.cradleGuilds({W:99571,R:TERR.R-160,wadis:[S.APA,S.NORTA],pool:S.POOL,drawnH,drawnNorm:DRAWN.normal,waterH,blocked});
   out.xeno=LOOM.drawCradleGuilds(out.xenoPlan,drawnH);}
  out.clumps=n;out.fields=Object.keys(FIELD).length;return out;}
 // ---------------------------------------------------------------- the dangers: the river and the spring (deep, cold), the wadis' floods (owed)
 function hazards(){const H=[{name:'The spring\'s pool (deep, cold)',kind:'drown',x:S.POOL.x,z:S.POOL.z,r:S.POOL.r,h:4,y:S.POOL.level-3,danger:.5,tell:{sign:'the dark water over the vent'}}];
  for(let i=4;i<S.RLEV.length;i+=10){const p=S.RLEV[i];if(Math.abs(p[0])<TERR.R&&Math.abs(p[1])<TERR.R)H.push({name:'Aina Bruk (a cold, fast river)',kind:'drown',x:p[0],z:p[1],r:S.RIVW*.6,h:3,y:p[2]-2,danger:.45,tell:{sign:'the current over the cobbles'}});}
  return H;}
 // ---------------------------------------------------------------- the station's checks, each with a broken input
 const CK={
  village(V){const ok=!!V&&!V.error&&V.records.length>8&&V.records.every(r=>r.pending)&&V.culture==='yuni'&&V.records.every(r=>/^yu_fr_/.test(r.key));
   return{ok,detail:V&&!V.error?V.records.length+' Yuni frontier records (pop '+V.census.pop+', '+V.census.households+' households), every one pending: drawn as stand-ins':'no village: '+(V?V.error:'none')};},
  crops(F){const ids=CROPS.at(BANDS).map(r=>r.crop.id),bad=Object.values(F).filter(f=>f.crop&&ids.indexOf(f.crop.id)<0),n=Object.keys(F).length;
   return{ok:n>0&&!bad.length,detail:bad.length?bad.length+' fields growing a crop the Cradle\'s bands do not ('+bad[0].crop.id+')':n+' fields, each a crop kits/crops gives the Cradle\'s bands: '+[...new Set(Object.values(F).map(f=>f.crop&&f.crop.id))].join(', ')};},
  xeno(P,X){if(!P||!X)return{ok:false,detail:'no Cradle xeno guilds placed'};
   const want=['anchorclaw','balloonspore','dewcomb','slotshelf','seepribbon','cryptcup'],miss=want.filter(k=>!(X[k]>0));
   const all=(P.rims||[]).concat(P.crypts||[]),inFarm=all.filter(r=>S.farm(r.p[0],r.p[2])>.08||Math.abs(r.p[1]-drawnH(r.p[0],r.p[2]))>.05);
   return{ok:!miss.length&&!inFarm.length,detail:miss.length?'missing Cradle xeno species: '+miss.join(', '):inFarm.length?inFarm.length+' xeno plants inside Yuni fields or off drawnH':want.map(k=>k+' '+X[k]).join(', ')+' along wadis and spring, clear of terraced fields'};},
  /* the canal: its water falls downstream, and shows: over the drawn ground in its channel (the cutting's floor), by at most 0.8 m (its kerbs hold .75) */
  canal(C,f){if(!C||C.pts.length<3)return{ok:false,detail:'no canal'};let up=0,hid=0,high=0;const P=C.pts;
   for(let i=1;i<P.length;i++)if(P[i][2]>P[i-1][2]+1e-6)up++;
   for(let i=0;i<P.length;i+=2){const g=f(P[i][0],P[i][1]),y=P[i][2];if(g>y-.05)hid++;else if(g<y-.8)high++;}
   let len=0;for(let i=1;i<P.length;i++)len+=Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]);
   return{ok:!up&&!hid&&!high,detail:up?up+' places the canal climbs':hid?hid+' places the drawn ground over the canal\'s water (hidden)':high?high+' places the canal\'s water over 0.8 m above the drawn ground':'the spring canal, '+(len/1000).toFixed(2)+' km falling '+(P[0][2]-P[P.length-1][2]).toFixed(2)+' m, its water over the drawn ground in its kerbed channel'};},
  water(L){let up=0;for(let i=1;i<L.length;i++)if(L[i][2]>L[i-1][2]+1e-6)up++;return{ok:L.length>2&&!up,detail:up?up+' places Aina Bruk climbs downstream':L.length+' points, the water never climbing downstream ('+L[0][2].toFixed(1)+' to '+L[L.length-1][2].toFixed(1)+' m)'};}};
 function checks(add){add('the Yuni farms are core/hamlet records (the Yuni frontier row), pending stand-ins',CK.village(V));add('every field\'s crop fits the Cradle\'s bands (kits/crops)',CK.crops(FIELD));add('wadi-bank and spring xeno flora placed clear of the Yuni fields',CK.xeno(out.xenoPlan,out.xeno));add('Aina Bruk runs downhill',CK.water(S.RLEV));add('the spring canal falls and its water shows in its channel (the fields\' irrigation)',CK.canal(S.CANAL,drawnH));}
 function negatives(add){add('a village with no culture row',CK.village(KHAMLET.village({id:'x',world:1,culture:'nonesuch',focus:'farming',site:{x:0,z:0}})));
  add('a village with a colonists\' town house in it (ext/21\'s rich_tower_house, not a frontier homestead)',CK.village(Object.assign({},V,{records:R.map((r,i)=>i?r:Object.assign({},r,{key:'rich_tower_house'}))})));
  const hot=CROPS.LIST.find(c=>CROPS.at(BANDS).every(r=>r.crop.id!==c.id));add('a field of a crop from another climate',CK.crops({x:{crop:hot}}));
  if(out.xenoPlan&&out.xeno){let fx=0,fz=0;for(let x=-2000;x<=2000;x+=60)for(let z=-2000;z<=2000;z+=60)if(S.farm(x,z)>.7){fx=x;fz=z;break;}
   add('a xeno holdfast inside a Yuni crop terrace',CK.xeno({rims:[{p:[fx,drawnH(fx,fz),fz]}],crypts:[]},out.xeno));}
  add('a river climbing',CK.water([[0,0,10],[10,0,9],[20,0,11]]));
  add('a canal standing 3 m over its channel',CK.canal(Object.assign({},S.CANAL,{pts:S.CANAL.pts.map(p=>[p[0],p[1],p[2]+3])}),drawnH));
  add('a canal buried under the ground',CK.canal(Object.assign({},S.CANAL,{pts:S.CANAL.pts.map(p=>[p[0],p[1],p[2]-2])}),drawnH));}
 // ---------------------------------------------------------------- the views
 function views(H){const {look}=H,P=S.POOL,Vs=V&&V.site?V.site:{x:0,z:0},PX=S.PX,head=R.find(r=>r.key==='yu_fr_rich')||R[0]||{x:Vs.x,z:Vs.z};
  /* the terraces: the field tread nearest the village, the camera standing at its edge and looking up the terraces toward the zone's middle */
  const zc=S.ZONE.reduce((a,p)=>[a[0]+p[0]/S.ZONE.length,a[1]+p[1]/S.ZONE.length],[0,0]);let fv=null,fd=1e18;
  for(let gx=-3000;gx<=3000;gx+=40)for(let gz=-3000;gz<=3000;gz+=40)if(S.farm(gx,gz)>.6){const d=Math.hypot(gx-Vs.x,gz-Vs.z);if(d<fd){fd=d;fv=[gx,gz];}}
  if(!fv)fv=[Vs.x,Vs.z];
  /* the wadi Apa runs west out of the near field: stand on its first points inside the drawn ground and look down it, west */
  const ia=Math.max(0,S.APA.findIndex(p=>Math.abs(p[0])<1800&&Math.abs(p[1])<1800)),wa=S.APA[Math.min(S.APA.length-1,ia+3)],wb=S.APA[Math.max(0,ia-4)];
  const mid=S.RLEV[Math.floor(S.RLEV.length*.35)],mid2=S.RLEV[Math.floor(S.RLEV.length*.6)];
  return{
  'The spring of Aina Bruk':look(P.x-P.r*2.4,P.z+P.r*1.8,1.8,P.x+60,P.z-10,0),
  'The fields from the village':look(fv[0],fv[1],4,fv[0]+(zc[0]-fv[0])*.4,fv[1]+(zc[1]-fv[1])*.4,0),
  'The Yuni farms':look(head.x-90,head.z+70,4,head.x,head.z,6),
  'Along Aina Bruk':[mid[0]-40,mid[2]+4,mid[1]+30,mid2[0],mid2[2],mid2[1]],
  'The road east':look(PX(1558.6,1140.35)[0]-30,PX(1558.6,1140.35)[1]+12,1.8,PX(1559.5,1140.12)[0],PX(1559.5,1140.12)[1],2),
  'Along the canal':(()=>{const P=S.CANAL.pts,i=Math.min(P.length-1,40),j=Math.min(P.length-1,i+12),dx=P[j][0]-P[i][0],dz=P[j][1]-P[i][1],l=Math.hypot(dx,dz)||1;return look(P[i][0]-dz/l*4,P[i][1]+dx/l*4,1.8,P[j][0],P[j][1],-.3);})(),
  'Down the dry wadi':look(wa[0],wa[1],2,wb[0],wb[1],0),
  'The Stalker Range from the fan':look(-1500,-200,3,-120000,0,4000),
  'From afar':look(2700,2700,350,-200,-600,0)};}
 return{build,plant,occupied,hazards,checks,negatives,views,FIELD,RESULTS};})();
