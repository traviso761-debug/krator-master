// ================================================================= THE BANDS' FELL-FIRES ON THE SHEET (PLAN-FELLBANDS.md FB2-FB3; after 91w-wc-sheet.js)
// Each written band (core/camp/fellgang/53-camp-fellband.js: KCAMP.FELLBANDS) laid by KCAMP.fellBand on its own ground and
// drawn through TG.fg.fellFire: Wildcat's Pack in the Cat's Bowl (an open hollow, the gate in its notch, the lookouts on the
// east rim toward the ice road), the Hornbairns in the Neck and the Crag Drove in the Notch (canyons, mouth to head).
// window._ffSheet.fellfires holds the draws; window._ffChecks() the page checks verify.py --assert runs. Host-only.
const FG_FF={world:8530,
 at:{'fb-wildcat':{x:620,z:-600},'fb-skalphorn':{x:-470,z:-600},'fb-kraghoul':{x:-470,z:-930}},
 /* the Cat's Bowl: a floor H over the floor's radius, the side rising rise metres over run, a notch at the gate's angle */
 bowl(cx,cz,R,gA,H,rise,run){return (x,z)=>{const dx=x-cx,dz=z-cz,d=Math.hypot(dx,dz);if(d<=R)return H;
  const t=Math.min(1,(d-R)/run),s=t*t*(3-2*t),far=Math.max(0,d-R-run-30),fall=Math.min(1,far/50),dA=Math.abs(Math.atan2(Math.sin(Math.atan2(dz,dx)-gA),Math.cos(Math.atan2(dz,dx)-gA))),
   notch=Math.max(0,1-Math.max(0,dA*d-5)/14),h=H+rise*s*(1-notch*.92)*(1-fall*fall*(3-2*fall));
  return h+(KRAND.vnoise(x*.07,0,z*.07,4530)-.5)*Math.min(1,(d-R)/8)*1.6;};},
 /* a canyon from (x0, z0) along ax: a floor H half wide `half`, walls rising rise metres, the head closed past L */
 gorge(x0,z0,ax,L,half,H,rise){const ux=ax[0],uz=ax[1];return (x,z)=>{const dx=x-x0,dz=z-z0,u=dx*ux+dz*uz,v=Math.abs(-dx*uz+dz*ux);
  const e=Math.max(0,v-half)+Math.max(0,u-L-12)*1.2,t=Math.min(1,e/22),s=t*t*(3-2*t);
  return H+rise*s+(KRAND.fbm(x*.05,z*.05,1,3,4540)*2.4)*Math.min(1,e/5);};}};
function fgFfSheet(W){const out=window._ffSheet={fellfires:{}};
 if(typeof KCAMP==='undefined'||!KCAMP.fellBand)return out;
 for(const id of Object.keys(KCAMP.FELLBANDS).sort()){const R=KCAMP.fellBand(id,{world:FG_FF.world}),A=FG_FF.at[id],b=R.band;
  if(R.error){reportErr('fell-fire '+id+': '+R.error);continue;}
  const open=R.hq.form!=='canyon',sp=R.hq.spine,ax=sp?sp.axis:[1,0],L=sp?sp.length:0;
  /* a canyon is laid from its mouth: centre its length on the sheet's spot */
  const X=open?A.x:A.x-ax[0]*L/2,Z=open?A.z:A.z-ax[1]*L/2;
  const recs=TG.fg.fellFireRecords(R.hq,{x:X,z:Z,v:b.token.v,lookDir:0});let G,box;
  if(open){G=FG_FF.bowl(X,Z,recs.floorR,recs.gateAngle==null?PI/2:recs.gateAngle,1,38,40);const m=recs.floorR+130;box=[X-m,X+m,Z-m,Z+m];W.add(fgSheetMesh(G,X-m,X+m,Z-m,Z+m,2.5,0x7a7c60));}
  else{/* the yard starts 22 m in from the mouth, so the gate stands clear across it; the fence outside the mouth, by the road */
   recs.forEach(r=>{if(r.slot==='gate'||r.slot==='tribute'||r.slot==='lookouts')return;if(r.slot==='fence'){r.x=X-ax[0]*12+ax[1]*9;r.z=Z-ax[1]*12-ax[0]*9;r.ry=Math.atan2(ax[0],ax[1]);return;}r.x+=ax[0]*22;r.z+=ax[1]*22;});
   let half=12;for(const r of recs){const dx=r.x-X,dz=r.z-Z;half=Math.max(half,Math.abs(-dx*ax[1]+dz*ax[0])+r.r+6);}
   G=FG_FF.gorge(X,Z,ax,L+34,half,1,46);const c=[X+ax[0]*L/2,Z+ax[1]*L/2],m=Math.max(L/2+90,half+90);box=[c[0]-m,c[0]+m,c[1]-m,c[1]+m];W.add(fgSheetMesh(G,c[0]-m,c[0]+m,c[1]-m,c[1]+m,2.5,0x7a7468));
   /* in a canyon the lookouts stand on the rims either side of the head */
   recs.filter(r=>r.slot==='lookouts').forEach((r,i)=>{const s=i%2?1:-1,u=L*(.35+.3*Math.floor(i/2));r.x=X+ax[0]*u-ax[1]*s*(half+30);r.z=Z+ax[1]*u+ax[0]*s*(half+30);r.ry=Math.atan2(ax[1]*s,-ax[0]*s);});
   /* the gate at the mouth, across the canyon; the token's post outside it */
   const g=recs.find(r=>r.slot==='gate'),t=recs.find(r=>r.slot==='tribute');if(g){g.x=X;g.z=Z;g.ry=Math.atan2(-ax[0],-ax[1]);}if(t){t.x=X-ax[0]*9-ax[1]*6;t.z=Z-ax[1]*9+ax[0]*6;t.ry=Math.atan2(-ax[0],-ax[1]);}}
  recs.forEach(r=>fgSheetRegister(r,G(r.x,r.z),b.name));
  const D=TG.fg.draw({id:R.hq.id,records:recs},{scene:W,ground:G,seed:8520,character:'stony',label:b.name+': '+b.fellfire.name+' (KCAMP.fellBand, '+R.hq.form+')'});
  D.records=recs;D.check=TG.fg.fellFireCheck(recs,R.hq);out.fellfires[id]={R,D,G,X,Z,recs,box};}
 return out;}
/* ---------------------------------------------------------------- the sub-camps (FB2-FB3: the bands' road legs)
   Each leg (KCAMP.fellBand.subCamp: the band's row through KCAMP.outlawCamp) on a stand-in tile of its own: its road east-west at lz +90, a ridge at lz +40 hiding the camp from the road, the lookouts on the ridge's road side,
   the token's post by the road; two columns east of the sheet (x 1150, 1400), clear of the rows. The band leader's shelter (fg-halt-chief, a pending key) is drawn as a bender. */
FG_FF.subs={x0:1150,dx:250,z0:-900,dz:250,road:[[-180,90],[180,90]],box:{x0:-150,z0:-120,x1:150,z1:70},ridge:(lx,lz)=>1+16*Math.exp(-(((lz-40)/22)**2)),
 draw:{'fg-halt-chief':'fg-bender'}};
FG_FF.padded=function(G,recs){const P=recs.map(r=>{const B=TG.fg.BOX[r.key]||{w:r.w||4,d:r.d||4},ry=r.ry||0,c=Math.cos(ry),s=Math.sin(ry);let y=G(r.x,r.z);
  for(const a of [-1,1])for(const e of [-1,1])y=Math.max(y,G(r.x+a*B.w/2*c+e*B.d/2*s,r.z-a*B.w/2*s+e*B.d/2*c));return {x:r.x,z:r.z,c,s,hw:B.w/2+.3,hd:B.d/2+.3,y};});
 return (x,z)=>{const g=G(x,z);let best=null;for(const p of P){const dx=x-p.x,dz=z-p.z,lx=dx*p.c-dz*p.s,lz=dx*p.s+dz*p.c,e=Math.max(Math.abs(lx)-p.hw,Math.abs(lz)-p.hd);
  if(e<2&&(!best||e<best.e))best={e,y:p.y};}if(!best)return g;if(best.e<=0)return best.y;const t=best.e/2,k=t*t*(3-2*t);return best.y+(g-best.y)*k;};};
FG_FF.subList=function(){const L=[];for(const id of Object.keys(KCAMP.FELLBANDS).sort())for(const s of KCAMP.FELLBANDS[id].subs)L.push({band:id,sub:s.id});
 const S=FG_FF.subs;return L.map((q,i)=>Object.assign(q,{X:S.x0+(i%2)*S.dx,Z:S.z0+Math.floor(i/2)*S.dz}));};
function fgFfSubs(W,out){const S=FG_FF.subs;out.subs={};if(!KCAMP.fellBand.subCamp)return;
 const tiles=[],h=S.dx/2;
 for(const q of FG_FF.subList()){const b=KCAMP.FELLBANDS[q.band],G0=(x,z)=>S.ridge(x-q.X,z-q.Z);
  const C=KCAMP.fellBand.subCamp(q.band,q.sub,{world:FG_FF.world,road:S.road,ground:{h:(x,z)=>S.ridge(x,z)},box:S.box,grid:10,campGap:60,lookReach:220,lookouts:2,reach:400,
   dims:k=>TG.fg.dims(S.draw[k]||k)||(KCAMP.CULTURES[q.band].pending||{})[k]||null});
  if(C.error){reportErr('sub-camp '+q.band+':'+q.sub+': '+C.error);out.subs[q.band+':'+q.sub]={C,error:C.error};continue;}
  const recs=C.camp.records.map(r=>Object.assign({},r,{key:S.draw[r.key]||r.key,x:r.x+q.X,z:r.z+q.Z,raw:r.key}))
   .concat(C.lookouts.map((L,i)=>({id:C.id+':look'+i,key:'fg-ff-cairnpost',x:L.x+q.X,z:L.z+q.Z,ry:0,slot:'lookouts',v:b.token.v})));
  /* each pitch dug level: a pad at its box's highest ground, the cut blended out over 2 m (a camp on a slope levels its pitches;
     Godot's fell_fires.gd digs the same pads into the exported grid, FF.ground_at) */
  const G=FG_FF.padded(G0,recs);
  tiles.push({q,G});
  recs.forEach(r=>fgSheetRegister(r,G(r.x,r.z),b.name+' ('+q.sub+')'));
  const D=TG.fg.draw({id:C.id,records:recs},{scene:W,ground:G,seed:8521,character:'stony',label:b.name+': the '+q.sub+' sub-camp (KCAMP.fellBand.subCamp)'});
  out.subs[q.band+':'+q.sub]={C,D,G,recs,q};}
 /* one ground over the field (each tile's own padded ground, the ridge continuous across their edges), a road along each row */
 if(!tiles.length)return;const xs=tiles.map(t=>t.q.X),zs=tiles.map(t=>t.q.Z),X0=Math.min(...xs)-h,X1=Math.max(...xs)+h,Z0=Math.min(...zs)-h,Z1=Math.max(...zs)+h;
 const Gall=(x,z)=>{const cx=S.x0+Math.max(0,Math.min(1,Math.round((x-S.x0)/S.dx)))*S.dx,cz=S.z0+Math.max(0,Math.round((z-S.z0)/S.dz))*S.dz,t=tiles.find(T=>T.q.X===cx&&T.q.Z===cz);
  return t?t.G(x,z):S.ridge(x-cx,z-cz);};
 out.field={G:Gall,box:[X0,X1,Z0,Z1]};W.add(fgSheetMesh(Gall,X0,X1,Z0,Z1,1.25,0x7a7c60));
 for(const z of [...new Set(zs)]){const road=new THREE.Mesh(new THREE.BoxGeometry(X1-X0,.3,5),new THREE.MeshLambertMaterial({color:0x8a7a5c}));
  road.position.set((X0+X1)/2,S.ridge(0,90)+.05,z+90);road.receiveShadow=true;road.name='sub-camp road';W.add(road);}}
const fgFfBW=buildWorld;
buildWorld=function(){const W=fgFfBW();try{fgFfSheet(W);}catch(err){reportErr('the fell-fires on the sheet: '+(err.stack||err));}
 try{fgFfSubs(W,window._ffSheet);}catch(err){reportErr('the sub-camps on the sheet: '+(err.stack||err));}
 if(typeof nightRebuild==='function')nightRebuild();
 const F=(window._ffSheet||{}).fellfires||{};if(window._build)for(const k of Object.keys(F))window._build['fellfire:'+k]={pop:F[k].R.hq.census.total,pieces:F[k].recs.length,tris:F[k].D.tris};return W;};
/* ---------------------------------------------------------------- the page checks (verify.py --assert): each {name, ok, detail} with its negative */
window._ffChecks=function(){const R=[],F=(window._ffSheet||{}).fellfires||{},add=(name,pass,neg)=>R.push({name,ok:!!pass.ok&&!neg.ok,
  detail:(pass.ok?'':'FAILED ')+(pass.detail||'')+(neg.ok?'  [its negative did not fail: '+(neg.detail||'')+']':'  (negative fails: '+(neg.detail||'')+')')});
 const ids=Object.keys(F).sort();
 /* every band's fell-fire drawn: the contract kept, every required slot drawn, nothing overlapping, no missing def */
 const rows=ids.map(id=>{const f=F[id],c=f.D.check,miss=Object.keys(f.D.missing||{});return {id,ok:!f.R.error&&c.ok&&!miss.length&&f.D.recs.filter(Boolean).length===f.recs.length,
  d:id+': '+f.recs.length+' pieces, '+f.R.hq.census.total+' hands, '+c.overlaps+' overlaps'+(c.bad.length?' ('+c.bad.join(', ')+')':'')+(c.missing.length?', missing slots '+c.missing.join(','):'')+(miss.length?', no def '+miss.join(','):'')};});
 const shifted=ids.length?(()=>{const f=F[ids[0]],r=f.recs.map(x=>Object.assign({},x)),b=r.find(x=>x.slot==='beds');if(b){const o=r.find(x=>x.slot==='boss');b.x=o.x;b.z=o.z;}return TG.fg.fellFireCheck(r,f.R.hq);})():{ok:true};
 add('fellfires-drawn',{ok:ids.length===3&&rows.every(r=>r.ok),detail:rows.map(r=>r.d).join('; ')},{ok:shifted.ok,detail:'a hut set on the bigun\'s house'});
 /* seated: every piece's floor on its own ground (the bowl, the gorge), never floating */
 const seat=ids.map(id=>{const f=F[id];let worst=0,bad=0;f.D.recs.forEach((r,i)=>{if(!r||!r.bbox)return;const g=f.G(f.recs[i].x,f.recs[i].z),e=r.bbox.mn[1]-g;if(e>.05)bad++;worst=Math.max(worst,e);});return {id,bad,worst};});
 add('fellfires-seated',{ok:seat.every(s=>s.bad===0),detail:seat.map(s=>s.id+': '+s.bad+' above their ground (worst '+s.worst.toFixed(2)+' m)').join('; ')},
  {ok:(()=>{const f=F[ids[0]];if(!f)return true;const r=f.D.recs.find(Boolean);return r?r.bbox.mn[1]-(f.G(f.recs[0].x,f.recs[0].z)-2)<=.05:true;})(),detail:'a floor checked against ground 2 m lower'});
 /* no void: the pen's front is bars with the brazier lit behind, every door a leaf (core/engine's open check) */
 const W0=F['fb-wildcat'],pen=W0&&W0.D.recs.find(r=>r&&r.key==='fg-ff-pen'),fire=W0&&W0.D.recs.find(r=>r&&r.key==='fg-ff-fire');
 add('fellfire-lit',{ok:!!pen&&!!fire&&fire.fg&&fire.fg.fire===1,detail:pen?'the pen drawn with its brazier; the fire '+(fire&&fire.fg?'kept':'missing'):'no pen'},{ok:!!fire&&fire.fg&&fire.fg.fire===2,detail:'the fire counted twice'});
 /* the sub-camps: every leg drawn, no key without a def, every piece on its ground, the token's post by the road */
 const SB=(window._ffSheet||{}).subs||{},sk=Object.keys(SB).sort(),want=typeof KCAMP!=='undefined'&&KCAMP.FELLBANDS?FG_FF.subList().length:0;
 const srows=sk.map(k=>{const e=SB[k];if(e.error)return {k,ok:false,d:k+': '+e.error};const miss=Object.keys(e.D.missing||{}),post=e.recs.find(r=>r.key==='fg-ff-featherpost');
  let bad=0;e.D.recs.forEach((r,i)=>{if(r&&r.bbox&&r.bbox.mn[1]-e.G(e.recs[i].x,e.recs[i].z)>.05)bad++;});
  return {k,ok:!miss.length&&!bad&&!!post&&Math.abs(post.z-(e.q.Z+84))<.01&&e.D.recs.filter(Boolean).length===e.recs.length,d:k+': '+e.recs.length+' pieces, '+e.C.census.people.length+' people'+(miss.length?', no def '+miss.join(','):'')+(bad?', '+bad+' floating':'')};});
 const raw=sk.map(k=>SB[k]).filter(e=>e&&e.recs).reduce((n,e)=>n+e.recs.filter(r=>!DEFS[r.raw||r.key]).length,0);
 add('subcamps-drawn',{ok:sk.length===want&&want===7&&srows.every(r=>r.ok),detail:srows.map(r=>r.d).join('; ')},{ok:raw===0,detail:'the legs drawn with their raw keys: '+raw+' pieces with no def'});
 return R;};
/* ---------------------------------------------------------------- the Godot export (PLAN-FELLBANDS.md FB6; kits/tungang/export_fellfires.py)
   window._ffExport(): every fell-fire and sub-camp as it is drawn on this sheet: its lots (the kit's key, the drawn variant, the
   floor's x y z, ry, sw sd the box it was seated on) and its ground sampled on a grid (x0, z0, step, nx, nz, h row-major in z), so Godot's fell_fires scene draws
   the same camps on the same ground from the kit's pack. Host-only. */
window._ffExport=function(){const S=window._ffSheet||{},r2=v=>Math.round(v*100)/100,camps=[];
 const grid=(G,b,step)=>{const nx=Math.floor((b[1]-b[0])/step)+1,nz=Math.floor((b[3]-b[2])/step)+1,h=new Array(nx*nz);
  for(let j=0;j<nz;j++)for(let i=0;i<nx;i++)h[j*nx+i]=r2(G(b[0]+i*step,b[2]+j*step));return {x0:r2(b[0]),z0:r2(b[2]),step,nx,nz,h};};
 const lots=(D,recs)=>recs.map((r,i)=>{const d=D.recs[i];if(!d)return null;const B=TG.fg.BOX[r.key]||{w:r.w,d:r.d};return {key:r.key,sw:r2(B.w),sd:r2(B.d),v:d.v|0,x:r2(r.x),y:r2(d.top==null?d.y:d.top),z:r2(r.z),ry:+(r.ry||0).toFixed(4),slot:r.slot||r.raw||null,id:r.id||null};}).filter(Boolean);
 for(const id of Object.keys(S.fellfires||{}).sort()){const f=S.fellfires[id],b=f.R.band;
  camps.push({id,kind:'fellfire',band:b.name,name:b.fellfire.name,px:b.fellfire.px,m:b.fellfire.m,form:f.R.hq.form,hands:f.R.hq.census.total,at:[r2(f.X),r2(f.Z)],box:f.box.map(r2),lots:lots(f.D,f.recs),ground:grid(f.G,f.box,2.5)});}
 for(const k of Object.keys(S.subs||{}).sort()){const e=S.subs[k];if(e.error)continue;
  const sb=KCAMP.FELLBANDS[e.q.band],leg=sb.subs.find(x=>x.id===e.q.sub)||{};
  camps.push({id:k,kind:'sub',band:sb.name,name:e.q.sub,px:leg.px||sb.fellfire.px,m:sb.pueblo.m,season:leg.season||null,people:e.C.census.people.length,at:[e.q.X,e.q.Z],box:[e.q.X-125,e.q.X+125,e.q.Z-125,e.q.Z+125],lots:lots(e.D,e.recs)});}
 return {format:'krator-fellfires',version:1,kit:'tungang',world:FG_FF.world,camps,field:S.field?{box:S.field.box.map(r2),ground:grid(S.field.G,S.field.box,1.25)}:null};};
