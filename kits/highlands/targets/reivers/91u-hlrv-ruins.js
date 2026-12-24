// TARGET: reivers — the shattered stage, watched by core/ruins (the owner, 2026-11-10: every ruined structure is watched). After
// the sheet's bake (90-vsheet-scene.js: SITE_GROUPS), each def drawn at the shattered stage (88r sets G.userData.rvShattered: the
// burnt roofs fallen into the walls, the tents struck) is watched as the scene within its lot; the verify harness then asserts
// nothing floats and the wreckage lies on its lowest points on the ground.
if(typeof KRUINS!=='undefined')for(const SG of SITE_GROUPS){const S=SG.S,G=SG.G,D=VERN.defs[S.key];
 if(!G||!D||!G.userData.rvShattered)continue;
 /* a hold: each burnt house within its own lot (the gorge's cliffs and the lookouts on the rims are not wreckage) */
 const Hd=G.userData.rvHold;
 if(Hd){for(const it of Hd.items){if(it.type!=='house')continue;const p=loc(S.x,S.z,it.x-G.userData.rvCx,it.z,S.ry||0),r=Math.max(it.lot.w,it.lot.d)/2+.5;
   KRUINS.watch(scene,{name:'Hold (shattered) '+it.id,inside:(x,z)=>Math.abs(x-p[0])<r&&Math.abs(z-p[1])<r,ground:()=>0});}
  continue;}
 const hw=D.w/2,hd=D.d/2;KRUINS.watch(scene,{name:D.name+' (shattered) at '+S.x.toFixed(0)+','+S.z.toFixed(0),inside:(x,z)=>Math.abs(x-S.x)<hw&&Math.abs(z-S.z)<hd,ground:()=>0});}
