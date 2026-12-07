/* The halls' furnishing pass, for every kit that draws its halls with vnhDraw (87ha-vnh-hall-draw.js). [draw]. Every catalog
   piece a hall's layout places (core/hall KHALL.layout; handed over by the drawer as VNH_FURN, in the world's frame) is built
   here with the catalog's own code (KratorFurniture, one merged batch) and registered in core/tags (KTAGS.page) before the
   batch is drawn. A wall piece's height is the catalog's (furnAnchorY). window._hallFurn: {on, pieces, missing: keys the
   bundle does not hold, errors}.
   The Order's Oidong pieces (KHALL.ORDER_PIECES) are tagged culture 'order', style 'oidong' until the oidong culture joins core/tags'
   vocabulary with the next all-builds rebuild (TODO.md, "Ride along with the next all-builds rebuild"). */
(function(){const S={on:false,pieces:0,missing:[],errors:[]};window._hallFurn=S;
 if(typeof KratorFurniture==='undefined'||typeof VNH_FURN==='undefined'||!VNH_FURN.length)return;
 S.on=true;const KF=KratorFurniture,B=KF.batch({indexed:true});
 for(const J of VNH_FURN){const A=KF.FURN_BY_KEY[J.key];if(!A){if(S.missing.indexOf(J.key)<0)S.missing.push(J.key);continue;}
  const y=KF.furnAnchorY(A,0,{floorY:J.floorY,ceilingY:J.ceilingY}),D=KF.entryDims(A,0);
  KTAGS.page.add({prefix:'vhf','class':'furniture',kind:A.type||null,key:J.key,name:A.name||null,at:[J.x,y,J.z],ry:J.ry,size:[D.w,D.d,D.h],
   tags:Object.assign({setting:'room'},A.culture==='oidong'?{culture:'order',style:'oidong'}:{culture:A.culture||null}),note:'a hall\'s room',frag:'94h-vnh-hall-furnish.js'});
  const rec=B.place(J.key,J.x,y,J.z,J.ry,{variant:0,seed:0,setting:'room'});
  if(rec&&rec.error)S.errors.push(J.key+': '+rec.error);else S.pieces++;}
 B.flush(scene);})();
