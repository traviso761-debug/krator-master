/* TARGET: temples — the halls' furnishing pass (dist/xanadu-temples.html). [draw]. Every catalog piece a hall's layout places
   (extra/88wb XTEMPLE.hall; handed over by extra/88xc as XT_FURN, in the world's frame) is built here with the catalog's own code
   (KratorFurniture, one merged batch) and registered in core/tags (KTAGS.page) before the batch is drawn. A wall or ceiling
   piece's height is the catalog's (furnAnchorY). window._templeFurn: {on, pieces, missing: keys the bundle does not hold,
   errors}. */
(function(){const S={on:false,pieces:0,missing:[],errors:[]};window._templeFurn=S;
 if(typeof KratorFurniture==='undefined'||typeof XT_FURN==='undefined'||!XT_FURN.length)return;
 S.on=true;const KF=KratorFurniture,B=KF.batch({indexed:true});
 for(const J of XT_FURN){const A=KF.FURN_BY_KEY[J.key];if(!A){if(S.missing.indexOf(J.key)<0)S.missing.push(J.key);continue;}
  const v=J.spoke==null?0:J.spoke,y=KF.furnAnchorY(A,v,{floorY:J.floorY,ceilingY:J.ceilingY}),D=KF.entryDims(A,v);
  KTAGS.page.add({prefix:'xtf','class':'furniture',kind:A.type||null,key:J.key,name:A.name||null,at:[J.x,y,J.z],ry:J.ry,size:[D.w,D.d,D.h],
   tags:{setting:'room',culture:A.culture||'xanadu'},note:'the hall\'s '+J.layer,frag:'94t-xatemples-furnish.js'});
  const rec=B.place(J.key,J.x,y,J.z,J.ry,{variant:v,seed:0,setting:'room'});
  if(rec&&rec.error)S.errors.push(J.key+': '+rec.error);else S.pieces++;}
 /* the gloss of what is drawn: the catalog's families as they are but lacquer, which at 0.22 flashes like plastic on an altar's flat
    top under a hall's light; an oiled cinnabar lacquer is a satin (0.5). Gold a touch softer for the same reason */
 const G=B.flush(scene),SATIN={lacquer:[.5,0],gold:[.32,.9]};
 G.traverse(function(m){const f=m.material&&m.material.userData&&m.material.userData.family,L=SATIN[f];if(L){m.material.roughness=L[0];m.material.metalness=L[1];m.material.needsUpdate=true;}});
 S.families=[];G.traverse(function(m){if(m.material&&m.material.userData&&m.material.userData.family)S.families.push(m.material.userData.family+' '+m.material.roughness);});})();
