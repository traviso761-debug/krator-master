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
  const recs=TG.fg.fellFireRecords(R.hq,{x:X,z:Z,v:b.token.v,lookDir:0});let G;
  if(open){G=FG_FF.bowl(X,Z,recs.floorR,recs.gateAngle==null?PI/2:recs.gateAngle,1,38,40);const m=recs.floorR+130;W.add(fgSheetMesh(G,X-m,X+m,Z-m,Z+m,2.5,0x7a7c60));}
  else{/* the yard starts 22 m in from the mouth, so the gate stands clear across it; the fence outside the mouth, by the road */
   recs.forEach(r=>{if(r.slot==='gate'||r.slot==='tribute'||r.slot==='lookouts')return;if(r.slot==='fence'){r.x=X-ax[0]*12+ax[1]*9;r.z=Z-ax[1]*12-ax[0]*9;r.ry=Math.atan2(ax[0],ax[1]);return;}r.x+=ax[0]*22;r.z+=ax[1]*22;});
   let half=12;for(const r of recs){const dx=r.x-X,dz=r.z-Z;half=Math.max(half,Math.abs(-dx*ax[1]+dz*ax[0])+r.r+6);}
   G=FG_FF.gorge(X,Z,ax,L+34,half,1,46);const c=[X+ax[0]*L/2,Z+ax[1]*L/2],m=Math.max(L/2+90,half+90);W.add(fgSheetMesh(G,c[0]-m,c[0]+m,c[1]-m,c[1]+m,2.5,0x7a7468));
   /* in a canyon the lookouts stand on the rims either side of the head */
   recs.filter(r=>r.slot==='lookouts').forEach((r,i)=>{const s=i%2?1:-1,u=L*(.35+.3*Math.floor(i/2));r.x=X+ax[0]*u-ax[1]*s*(half+30);r.z=Z+ax[1]*u+ax[0]*s*(half+30);r.ry=Math.atan2(ax[1]*s,-ax[0]*s);});
   /* the gate at the mouth, across the canyon; the token's post outside it */
   const g=recs.find(r=>r.slot==='gate'),t=recs.find(r=>r.slot==='tribute');if(g){g.x=X;g.z=Z;g.ry=Math.atan2(-ax[0],-ax[1]);}if(t){t.x=X-ax[0]*9-ax[1]*6;t.z=Z-ax[1]*9+ax[0]*6;t.ry=Math.atan2(-ax[0],-ax[1]);}}
  recs.forEach(r=>fgSheetRegister(r,G(r.x,r.z),b.name));
  const D=TG.fg.draw({id:R.hq.id,records:recs},{scene:W,ground:G,seed:8520,character:'stony',label:b.name+': '+b.fellfire.name+' (KCAMP.fellBand, '+R.hq.form+')'});
  D.records=recs;D.check=TG.fg.fellFireCheck(recs,R.hq);out.fellfires[id]={R,D,G,X,Z,recs};}
 return out;}
const fgFfBW=buildWorld;
buildWorld=function(){const W=fgFfBW();try{fgFfSheet(W);}catch(err){reportErr('the fell-fires on the sheet: '+(err.stack||err));}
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
 return R;};
