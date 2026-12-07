/* TARGET: kit. The Order's chapterhouse on core/hall (87hs-ys-halls.js, ys_hall_chapter; core/hall PLAN-CHAPTERHOUSES.md, HM-17b):
   the reef-scriptorium whole, cut at the ground and cut at the upper storey, in a row of its own on the land north of the sheet's last
   row (the furniture), so no site of the sheet moves. Fronts (+z) toward the camera, as the free rows. Placed by a build hook after the
   sheet's own (YS_BUILD, 89z-rows.js), before the halls' furnishing pass (94h) builds the cuts' catalog pieces. Its presets go into the
   sheet's (SHEET.views, which 91z-views.js hands the page). */
const YS_CHAPTER={key:'ys_hall_chapter',sites:[]};
(function(){const D=VERN.defs[YS_CHAPTER.key];if(!D)return;
 const zs=SHEET.rows.filter(r=>!r.grown).map(r=>r.z),z=Math.min(...zs)-60,step=D.w+16;
 [null,'ground','upper'].forEach((cut,i)=>{const o={v:0};if(cut)o.cut=cut;YS_CHAPTER.sites.push({x:(i-1)*step,z,o});});
 const V=SHEET.views,W=YS_CHAPTER.sites[0],y0=3.2;
 V['Order chapterhouse on core-hall — whole and cuts']=[0,80,z+120,0,y0,z-8];
 V['Order chapterhouse on core-hall — gate']=[W.x,y0+1.7,z+34,W.x,y0+5,z];
 V['Order chapterhouse on core-hall — three quarter']=[W.x-52,y0+32,z+56,W.x,y0+7,z-8];
 V['Order chapterhouse on core-hall — tower']=[W.x-46,y0+22,z-62,W.x-16,y0+13,z-29];
 V['Order chapterhouse on core-hall — ground cut above']=[0,y0+54,z+40,0,y0,z-8];
 V['Order chapterhouse on core-hall — upper cut above']=[step,y0+54,z+40,step,y0+3,z-8];})();
/* Ys's marks: every registered building has a door (91-ys-probe.js). HYK.place numbers its buildings (HYK_PLACED); the chapter is
   a VERN def, so its volumes take a building id of their own and the gate on the street is marked as its door. */
YS_BUILD.push(function(scene){YS_CHAPTER.sites.forEach((S,i)=>{TSTAT.cur=YS_CHAPTER.key+'/'+i;const r0=REG.length,y=terrainH(S.x,S.z),bld=YS_CHAPTER.key+'#'+i;
 const G=VERN.place(scene,YS_CHAPTER.key,S.x,S.z,0,Object.assign({y},S.o)),H=G&&G.userData.hall;
 for(let k=r0;k<REG.length;k++)REG[k].bld=bld;
 if(H){const g=H.frame.gate,gx=(g.x0+g.x1)/2;ysMark({bld,key:YS_CHAPTER.key,name:VERN.defs[YS_CHAPTER.key].name,kind:'door',x:S.x+gx,y,z:S.z+g.z,nx:0,nz:1,w:g.w,h:g.h,
  level:'ground',room:null,lit:false,step:[S.x+gx,S.z+g.z+.8],thresh:[S.x+gx,S.z+g.z-.8]});}});TSTAT.cur=null;});
