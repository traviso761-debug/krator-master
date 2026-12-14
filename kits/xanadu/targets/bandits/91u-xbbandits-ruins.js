// TARGET: bandits - the shattered stage watched by core/ruins (the owner, 2026-11-10: every ruined structure is watched). After the
// sheet's bake (90-vsheet-scene.js: SITE_GROUPS), each Black Ninth house whose record is at the shattered stage (its roof fallen
// in on its floor, its tent half struck) is watched as the scene within its lot; the verify harness then asserts nothing floats
// and every fallen piece lies on its lowest points.
if(typeof KRUINS!=='undefined')for(const SG of SITE_GROUPS){const S=SG.S,H=SG.G&&SG.G.userData.xbmod,D=VERN.defs[S.key];
 if(!H||!D||H.style.stage!=='shattered')continue;
 const hw=D.w/2,hd=D.d/2;KRUINS.watch(scene,{name:D.name+', shattered ('+H.frame.kind+')',inside:(x,z)=>Math.abs(x-S.x)<hw&&Math.abs(z-S.z)<hd,ground:()=>0});}
