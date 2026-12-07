/* ================================================================= HIGHLANDS RUSTIC: modular house parts (88q)
   [draw]. Reusable Alpine/Norse/Carpathian + Scottish Baronial/Caucasus burgh modular parts for HLRUS_MOD (88p).
   Uses vertical wood grain (hRUBoardV / vPost / vPostB) on vertical posts, jambs & battens, strictly clamps every
   opening inside its host wall width, enforces lit:false (candle/hearth rustic lighting), and supports hillside
   underpinning via frame.slopeDrop (0..2.5 m). All top-level names use prefix hlrus / HLRUS_. */

function hlrusClampOpening(c,wantW,wantH,minY){
 const margin=.34;
 const halfW=c.wallW!=null?c.wallW*.5:c.bw*.5;
 const u=c.wallU!=null?c.wallU:0;
 const avail=Math.min(halfW-margin-u,halfW-margin+u)*2;
 if(avail<.44)return null;
 const w=Math.min(wantW,Math.max(.42,Math.min(c.bw-.28,avail)));
 const yOff=minY!=null?minY:c.sill;
 const maxH=Math.max(.45,c.h-yOff-.24);
 const h=Math.min(wantH,maxH);
 if(h<.42)return null;
 return{w,h,wy:c.y+yOff};
}

function hlrusDrawFoundation(H,col){
 const F=H.frame,sd=F.slopeDrop;
 /* 1. Above-grade rubble or dressed socle (y = 0 .. F.plinth) */
 if(F.plinthKind==='socle'){
  vB('hRubB',F.cx,0,F.cz,F.W+.32,F.plinth,F.D+.32,0,col.rubble);
  vB('vStone',F.cx,F.plinth-.13,F.cz,F.W+.44,.15,F.D+.44,0,col.quoin);
 }else{
  vB('hRubB',F.cx,0,F.cz,F.W+.26,F.plinth,F.D+.26,0,col.rubble);
 }
 /* 2. Steep-slope hillside underpinning: extends cleanly below y = 0 ONLY when slopeDrop > 0 */
 if(sd>0.01){
  const underH=sd+.06;
  kput('hBatterRub',[F.cx,-sd,F.cz],null,[F.W+.95,underH,F.D+.95],col.rubbleDark);
  vB('vStone',F.cx,-.14,F.cz,F.W+.52,.18,F.D+.52,0,col.quoin);
  /* stepped stone corner buttresses anchoring the downhill plinth */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   vB('hRubB',F.cx+sx*(F.W*.5+.18),-sd,F.cz+sz*(F.D*.5+.18),.62,sd*.72,.62,0,col.rubble);
   vB('vStone',F.cx+sx*(F.W*.5+.18),-sd+sd*.72-.10,F.cz+sz*(F.D*.5+.18),.70,.12,.70,0,col.quoin);
  }
  /* stone cellar slit / hatch on the downhill front face when drop is tall enough */
  if(sd>=1.1){
   const cy=-sd+.28,ch=Math.min(1.15,sd-.46),cz=F.cz+F.D*.5+.36;
   vB('vStone',F.cx,cy,cz,1.18,ch+.22,.22,0,col.quoin);
   vB('vWood',F.cx,cy+.06,cz+.06,.82,ch,.12,0,col.darkWood);
  }
 }
}

function hlrusDrawCornerDress(H,st,wallType,col){
 const x=st.cx,y=st.y,z=st.cz,w=st.w,h=st.h,d=st.d;
 if(wallType==='log'||wallType==='tar_log'){
  /* saddle-notched corner log ends protruding past the hollow vnBody walls */
  const ext=.28,LH=1/3,n=Math.floor(h/LH);
  const logC=wallType==='tar_log'?col.tar:col.log;
  const ce=logC.clone().multiplyScalar(1.08);
  for(let k=0;k<n;k++){
   const yy=y+(k+.5)*LH,alongX=k%2===0;
   for(const sx of[-1,1])for(const sz of[-1,1]){
    if(alongX){
     kput('hLogEnd',[x+sx*(w*.5+ext*.5-.02),yy,z+sz*(d*.5-.12)],qEuler(0,0,0),[ext+.18,.15,.15],ce);
    }else{
     kput('hLogEnd',[x+sx*(w*.5-.12),yy,z+sz*(d*.5+ext*.5-.02)],qEuler(0,Math.PI/2,0),[ext+.18,.15,.15],ce);
    }
   }
  }
 }else if(wallType==='falu_board'){
  /* vertical corner boards (white/trim) + horizontal top plate */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   vB('hPaint',x+sx*(w*.5+.02),y,z+sz*(d*.5+.02),.18,h,.18,0,col.white);
  }
  vB('hPaint',x,y+h-.16,z,w+.12,.16,d+.12,0,col.white);
  /* vertical-grain battens between bay edges so openings stay clear */
  const bc=col.falu.clone().multiplyScalar(.78);
  const nb=H.frame.bays;
  for(let i=1;i<nb;i++){
   const u=-w*.5+w*i/nb;
   for(const sz of[-1,1])vB('hRUBoardV',x+u,y,z+sz*(d*.5+.025),.08,h,.04,0,bc);
  }
 }else if(wallType==='harled_stone'){
  /* Scottish Baronial dressed granite corner quoins + optional string belt */
  const n=Math.floor(h/.58);
  for(let k=0;k<n;k++){
   const big=k%2===0,yy=y+k*.58;
   for(const sx of[-1,1])for(const sz of[-1,1]){
    vB('vStone',x+sx*(w*.5-(big?.27:.19)+.03),yy,z+sz*(d*.5+.03),big?.60:.44,.54,.08,0,col.quoin);
    vB('vStone',x+sx*(w*.5+.03),yy,z+sz*(d*.5-(big?.19:.27)+.03),.08,.54,big?.44:.60,0,col.quoin);
   }
  }
  vB('vStone',x,y+h-.14,z,w+.14,.14,d+.14,0,col.quoin);
 }else{
  /* rubble_stone: dressed granite string course at storey top */
  vB('vStone',x,y+h-.14,z,w+.14,.14,d+.14,0,col.quoin);
 }
}

function hlrusDrawRoof(H,topSt,col,gctx){
 const F=H.frame,id=H.slots['F.roof'],ov=F.overhang;
 const x=topSt.cx,y=topSt.y+topSt.h,z=topSt.cz,w=topSt.w,d=topSt.d;
 const ridgeZ=F.ridgeAlong==='z';
 const rw=ridgeZ?d:w,rd=ridgeZ?w:d,rry=ridgeZ?Math.PI/2:0;
 const endWall=H.style.wallUpper;
 const endIt=endWall==='harled_stone'?'vGablePl':endWall==='rubble_stone'?'hGableRub':'hGableLog';
 const endC=endWall==='harled_stone'?col.harl:endWall==='rubble_stone'?col.rubble:endWall==='falu_board'?col.falu:endWall==='tar_log'?col.tar:col.log;
 gctx.roof={x,y,z,w,d,ry:0};

 let topY=y+2.4;
 if(id==='roof_turf_gable'){
  const pitch=.92;
  const porchExt=H.slots['F.porch']==='porch_two_post'&&ridgeZ?1.5:0;
  topY=hnRUTurf(x,y,z+porchExt*.5,rw+porchExt,rd,pitch,rry,ov,endIt,endC);
  hnStoneChimney(x-w*.24,y-.2,z-d*.18,topY-y+.75,.64);
  if(ridgeZ)vnWin(x,y+.65,z+d*.5+porchExt+.02,0,.52,.52,'open','hRUBoardV',col.log);
 }else if(id==='roof_shingle_gable'){
  const pitch=1.08;
  topY=hnGable(x,y,z,rw,rd,pitch,rry,'vShingleB',col.shingle,ov,endIt,endC);
  hnBarge(x,y,z,rw,rd,pitch*rd*.5,rry,ov,col.trim,'horns');
  hnStoneChimney(x+w*.22,y-.2,z-d*.16,topY-y+.85,.66);
 }else if(id==='roof_alpine_weighted'){
  const pitch=.54;
  topY=hnGable(x,y,z,rw,rd,pitch,rry,'vShingleB',col.shingle,ov,endIt,endC);
  hnBarge(x,y,z,rw,rd,pitch*rd*.5,rry,ov,col.log.clone().multiplyScalar(1.22),'horns');
  /* fieldstones weighting the wide low Alpine shingle slopes */
  const nRocks=Math.min(18,Math.max(8,Math.round(w*d/9)));
  for(let k=0;k<nRocks;k++){
   const u=rr(-rw*.46,rw*.46),v=rr(.65,rd*.46);
   for(const s of[-1,1]){
    const p=loc(x,z,u,s*v,rry);
    kput('vRock',[p[0],y+pitch*(rd*.5-v)+.26,p[1]],qEuler(rng(),rng(),0),[.25,.16,.22],col.rubble);
   }
  }
  /* carved purlin ends under the front gable overhang */
  if(ridgeZ){
   const np=Math.max(2,Math.min(4,Math.round(w/3.2)));
   for(let i=0;i<np;i++){
    const px=-w*.42+w*.84*(np===1?.5:i/(np-1));
    vB('vWood',x+px,y+pitch*(w*.5-Math.abs(px))-.20,z+d*.5+ov*.48,.22,.28,ov+.2,0,col.tar);
   }
  }
  hnStoneChimney(x-w*.22,y-.2,z-d*.18,topY-y+.95,.74);
 }else if(id==='roof_falu_horn'){
  const pitch=1.18;
  topY=hnGable(x,y,z,rw,rd,pitch,rry,'vShingleB',col.shingleDark,ov,endIt,endC);
  hnBarge(x,y,z,rw,rd,pitch*rd*.5,rry,ov,col.white,'horns');
  hnStoneChimney(x+w*.20,y-.2,z-d*.14,topY-y+.90,.68);
 }else if(id==='roof_crow_slate'){
  const pitch=1.06;
  topY=hnABCrowGable(x,y,z,w,d,pitch,0,col.harl,col.quoin,col.slate,2);
 }else if(id==='roof_dragon_turret'){
  const pitch=1.16,rise=pitch*rd*.5;
  topY=hnGable(x,y,z,rw,rd,pitch,rry,'vShingleB',col.shingleDark,ov,endIt,endC);
  hnBarge(x,y,z,rw,rd,rise,rry,ov,col.tar,'horns');
  hnRUDragons(x,y,z,rw,rd,rise,rry,ov,col.tar,.95);
  /* central octagonal Norse smoke turret & twin stone chimneys */
  const tr=.92,th=1.45;
  kput('hOctW',[x,topY-.55,z],null,[tr,th,tr],col.tar);
  kput('hTentSh',[x,topY-.55+th,z],null,[tr*1.28,2.1,tr*1.28],col.shingleDark);
  vPst('vIron',x,topY-.55+th+1.95,z,.04,.75,col.bronze);
  vBall('hGold',x,topY-.55+th+2.45,z,.12,col.bronze);
  for(const sx of[-1,1])hnStoneChimney(x+sx*w*.30,y-.2,z-d*.18,topY-y+.65,.72);
 }
 gctx.roofTop=topY;
 return topY;
}

const HLRUS_DRAW={
 blank:function(){},

 win_open:function(c){
  const op=hlrusClampOpening(c,.82,c.H.wealth==='poor'?.72:1.05);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'open','hRUBoardV',c.col.log,false);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:op.wy,z:c.z,ry:c.ry,w:op.w,h:op.h});
 },

 win_shut:function(c){
  const op=hlrusClampOpening(c,.78,c.H.wealth==='poor'?.68:1.0);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'shut','hRUBoardV',c.col.log,false);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:op.wy,z:c.z,ry:c.ry,w:op.w,h:op.h});
 },

 win_shutter:function(c){
  const op=hlrusClampOpening(c,.92,1.12);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'glass','hPaint',c.col.trim,true);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:op.wy,z:c.z,ry:c.ry,w:op.w,h:op.h});
 },

 win_casement:function(c){
  const op=hlrusClampOpening(c,.88,1.14);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'glass','hPaint',c.col.white,false);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:op.wy,z:c.z,ry:c.ry,w:op.w,h:op.h});
 },

 win_mullion:function(c){
  const op=hlrusClampOpening(c,.94,1.22);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'glass','vStone',c.col.quoin,false);
  /* dressed granite lintel cap above baronial mullion window */
  const lp=loc(c.x,c.z,0,.16,c.ry);
  vB('vStone',lp[0],op.wy+op.h+.08,lp[1],op.w+.44,.16,.24,c.ry,c.col.quoin);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:op.wy,z:c.z,ry:c.ry,w:op.w,h:op.h});
 },

 win_loft_hatch:function(c){
  const op=hlrusClampOpening(c,.66,.78);
  if(!op)return;
  vnWin(c.x,op.wy,c.z,c.ry,op.w,op.h,'shut','hRUBoardV',c.col.log,false);
 },

 door_plank:function(c){
  const dw=c.dw!=null?c.dw:.95;
  const op=hlrusClampOpening(c,dw,1.88,0);
  if(!op)return;
  vnDoor(c.x,c.y,c.z,c.ry,op.w,op.h,'hRUBoardV',c.col.log,c.col.darkWood,c.step);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:op.w,h:op.h};
 },

 door_carved:function(c){
  const dw=c.dw!=null?c.dw:1.12;
  const op=hlrusClampOpening(c,dw,2.08,0);
  if(!op)return;
  vnDoor(c.x,c.y,c.z,c.ry,op.w,op.h,'hRUBoardV',c.col.tar,c.col.darkWood,c.step);
  const pp=loc(c.x,c.z,0,.04,c.ry);
  hnRUPortal(pp[0],c.y,pp[1],c.ry,op.w,op.h);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:op.w,h:op.h};
 },

 door_baronial:function(c){
  const dw=c.dw!=null?c.dw:1.15;
  const op=hlrusClampOpening(c,dw,2.14,0);
  if(!op)return;
  vnDoor(c.x,c.y,c.z,c.ry,op.w,op.h,'vStone',c.col.quoin,c.col.darkWood,c.step);
  /* stepped granite hood mould & keystone */
  const hp=loc(c.x,c.z,0,.18,c.ry);
  vB('vStone',hp[0],c.y+op.h+.18,hp[1],op.w+.68,.22,.28,c.ry,c.col.quoin);
  vB('vStone',hp[0],c.y+op.h+.36,hp[1],.34,.24,.32,c.ry,c.col.quoin);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:op.w,h:op.h};
 },

 door_pend:function(c){
  const dw=c.dw!=null?c.dw:1.15;
  const op=hlrusClampOpening(c,dw,2.16,0);
  if(!op)return;
  /* vaulted stone pend arch surround + cobbled entry apron */
  vnDoor(c.x,c.y,c.z,c.ry,op.w,op.h,'vStone',c.col.quoin,c.col.darkWood,false);
  for(const sx of[-1,1]){
   const jp=loc(c.x,c.z,sx*(op.w*.5+.20),.14,c.ry);
   vB('vStone',jp[0],c.y,jp[1],.30,op.h+.14,.26,c.ry,c.col.quoin);
  }
  const ap=loc(c.x,c.z,0,.16,c.ry);
  vB('vStone',ap[0],c.y+op.h+.02,ap[1],op.w+.84,.26,.28,c.ry,c.col.quoin);
  vB('vStone',ap[0],c.y+op.h+.26,ap[1],op.w*.68,.20,.30,c.ry,c.col.quoin);
  const cp=loc(c.x,c.z,0,.55,c.ry);
  vB('hCobble',cp[0],0,cp[1],op.w+.90,Math.max(.12,c.y),1.10,c.ry,c.col.rubble);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:op.w,h:op.h};
 },

 porch_two_post:function(c){
  const F=c.H.frame,P=1.5,z0=F.cz+F.D*.5;
  vB('vWood',F.cx,0,z0+P*.5,F.W-.2,F.plinth,P,0,c.col.darkWood);
  for(const s of[-1,1]){
   vPst('vPostB',F.cx+s*(F.W*.5-.26),F.plinth,z0+P-.20,.11,F.hs[0],c.col.log);
  }
  vB('vWood',F.cx,F.plinth+F.hs[0]-.24,z0+P-.20,F.W+.08,.22,.22,0,c.col.log);
  if(F.ridgeAlong!=='z'){
   vnShedRoof(F.cx,F.plinth+F.hs[0],z0+P*.5,F.W+.15,P+.2,.48,0,'vShingleB',c.col.shingle,.22,.12);
  }
  const steps=Math.max(2,Math.round(F.plinth/.20));
  vnStairs(c.x,0,z0+P+.32,0,1.25,F.plinth,steps,'vStone',c.col.rubble);
 },

 porch_stoop:function(c){
  const F=c.H.frame,z0=F.cz+F.D*.5;
  const steps=Math.max(2,Math.round(F.plinth/.20));
  vB('vStone',c.x,0,z0+.46,1.85,F.plinth,.92,0,c.col.quoin);
  vnStairs(c.x,0,z0+.92+steps*.16,0,1.45,F.plinth,steps,'vStone',c.col.quoin);
  const hy=F.plinth+Math.min(2.35,F.hs[0]-.22);
  for(const s of[-1,1]){
   vPst('vPostB',c.x+s*.82,F.plinth,z0+.78,.08,hy-F.plinth,c.col.tar);
  }
  vnShedRoof(c.x,hy,z0+.52,2.15,1.05,.38,0,'vShingleB',c.col.shingle,.20,.10);
 },

 porch_cross_gable:function(c){
  const F=c.H.frame,z0=F.cz+F.D*.5,pw=Math.min(2.6,F.bayW+.4),pd=1.35;
  const ph=Math.min(2.45,F.hs[0]-.15);
  vB('vStone',c.x,0,z0+pd*.5,pw+.2,F.plinth,pd,0,c.col.quoin);
  for(const s of[-1,1]){
   vPst('vPostB',c.x+s*(pw*.5-.16),F.plinth,z0+pd-.16,.11,ph,c.col.tar);
   vB('hRUBoardV',c.x+s*(pw*.5-.16),F.plinth,z0+pd*.5,.08,.86,pd-.22,0,c.col.log);
  }
  vB('vWood',c.x,F.plinth+ph-.18,z0+pd-.16,pw+.12,.18,.18,0,c.col.tar);
  vnGableRoof(c.x,F.plinth+ph,z0+pd*.5,pd+.3,pw,.82,Math.PI/2,'vShingleB',c.col.shingle,.26,'hGableLog',c.col.log);
  hnBarge(c.x,F.plinth+ph,z0+pd*.5,pd+.3,pw,.82,Math.PI/2,.26,c.col.white,'horns');
  const steps=Math.max(2,Math.round(F.plinth/.20));
  vnStairs(c.x,0,z0+pd+steps*.16,0,1.55,F.plinth,steps,'vStone',c.col.quoin);
 },

 porch_baronial:function(c){
  const F=c.H.frame,z0=F.cz+F.D*.5,pw=Math.min(2.4,F.bayW+.2),pd=1.12;
  const hy=F.plinth+Math.min(2.42,F.hs[0]-.20);
  vB('vStone',c.x,0,z0+pd*.5,pw+.24,F.plinth,pd,0,c.col.quoin);
  const steps=Math.max(2,Math.round(F.plinth/.20));
  vnStairs(c.x,0,z0+pd+steps*.16,0,1.55,F.plinth,steps,'vStone',c.col.quoin);
  for(const s of[-1,1]){
   vB('vStone',c.x+s*(pw*.5-.16),hy-.55,z0+.38,.22,.55,.72,0,c.col.quoin);
  }
  vB('vStone',c.x,hy,z0+pd*.5,pw+.28,.20,pd+.14,0,c.col.quoin);
  vnShedRoof(c.x,hy+.20,z0+pd*.5,pw+.34,pd+.22,.36,0,'hScaleB',c.col.slate,.16,.10);
 },

 balc_geranium:function(c){
  const F=c.H.frame,y1=c.y1,z0=F.cz+F.D*.5;
  const bw=Math.max(3.2,F.W-.6);
  const rail=c.col.log.clone().multiplyScalar(1.38);
  hnRUBalcony(F.cx,y1+.04,z0,0,bw,1.25,c.col.tar,rail,true);
  /* rich 3-storey Alpine Bauernhaus wraps a second balcony on the sunny +x side & upper level */
  if(F.storeys>=3&&c.y2!=null){
   hnRUBalcony(F.cx,c.y2+.04,z0,0,Math.max(3.0,F.W-1.8),1.05,c.col.tar,rail,true);
   if(F.D>=9.0){
    hnRUBalcony(F.cx+F.W*.5,y1+.04,F.cz,Math.PI/2,Math.max(3.2,F.D-2.2),1.15,c.col.tar,rail,true);
   }
  }
 },

 balc_aivani:function(c){
  const F=c.H.frame,y1=c.y1,z0=F.cz+F.D*.5;
  const bw=Math.max(3.4,F.W-.8),bh=Math.max(2.35,F.hs[1]-.12);
  /* keep timber support brackets clear of the ground-storey doorway */
  const dx=c.doorX!=null?c.doorX-F.cx:0;
  const avoid=[[dx-1.05,dx+1.05]];
  hnABAivani(F.cx,y1+.04,z0,0,bw,1.38,bh,c.col.aivani,c.col.white,c.col.verdigris,true,true,avoid);
 },

 balc_log_gallery:function(c){
  const F=c.H.frame,y1=c.y1,z0=F.cz+F.D*.5;
  const bw=Math.max(3.6,F.W-.7),bd=1.32,bh=Math.max(2.35,F.hs[1]-.10);
  vB('vWood',F.cx,y1-.14,z0+bd*.5,bw,.14,bd,0,c.col.tar);
  const nb=Math.max(3,Math.round(bw/2.2));
  for(let i=0;i<=nb;i++){
   const u=-bw*.5+.12+(bw-.24)*i/nb;
   vPst('vPostB',F.cx+u,y1,z0+bd-.12,.09,bh,c.col.tar);
  }
  kput('hLaceB',[F.cx,y1+.48,z0+bd-.05],qEuler(0,0,0),[bw-.12,.92,1],c.col.log);
  vB('vWood',F.cx,y1+.96,z0+bd-.05,bw+.08,.10,.14,0,c.col.tar);
  vB('vWood',F.cx,y1+bh-.12,z0+bd-.12,bw+.12,.16,.18,0,c.col.tar);
  vnShedRoof(F.cx,y1+bh,z0+bd*.5,bw+.28,bd+.24,.40,0,'vShingleB',c.col.shingleDark,.20,.10);
 },

 emb_crest:function(c){
  const F=c.H.frame,topSt=c.topSt;
  const yG=topSt.y+topSt.h+.75,x0=F.cx+F.W*.5+.06;
  vB('vWood',x0,yG,F.cz,.10,.62,1.65,0,c.col.tar);
  kput('hRUDisc',[x0+.05,yG+.31,F.cz],qEuler(0,0,-Math.PI/2),[.28,.05,.28],c.col.trim);
  vBall('hGold',x0+.08,yG+.31,F.cz,.08,c.col.bronze);
 },

 emb_shields:function(c){
  const F=c.H.frame,yS=c.y1!=null?c.y1+F.hs[1]*.52:F.plinth+F.hs[0]*.62;
  const z0=F.cz+F.D*.5+.06,n=Math.min(4,Math.max(2,F.bays-1));
  for(let i=0;i<n;i++){
   const sx=F.cx-F.W*.34+F.W*.68*(n===1?.5:i/(n-1));
   const sc=i%2===0?c.col.trim:c.col.aivani;
   kput('hRUDisc',[sx,yS,z0],qEuler(Math.PI/2,0,0),[.38,.05,.38],sc);
   vBall('hGold',sx,yS,z0+.04,.09,c.col.bronze);
  }
 },

 emb_bartizan:function(c){
  const F=c.H.frame,topSt=c.topSt;
  const bx=F.cx+F.W*.5-.06,bz=F.cz+F.D*.5-.06;
  const by=topSt.y+.25,bh=Math.max(2.3,topSt.h-.15);
  hnABBartizan(bx,by,bz,1.08,bh,Math.PI/4,c.col.harl,c.col.quoin,c.col.slate);
 },

 emb_koshki:function(c){
  const F=c.H.frame;
  const T=F.tower||{w:3.8,h:F.hs.reduce((a,b)=>a+b,0)+4.2,cx:F.cx+F.W*.5+1.5,cz:F.cz-F.D*.5+2.0};
  if(F.slopeDrop>0.01){
   kput('hBatterRub',[T.cx,-F.slopeDrop,T.cz],null,[T.w+.75,F.slopeDrop+.12,T.w+.75],c.col.rubbleDark);
  }
  hnABKoshki(T.cx,0,T.cz,T.w,T.h,0,c.col.koshki,c.col.quoin,c.col.slate,c.col.bronze);
 },

 yard_woodpile_fence:function(c){
  const F=c.H.frame,wx=F.cx-F.W*.5-.85,wz=F.cz+.2;
  c.gctx.yard={x:wx,y:0,z:wz,ry:Math.PI/2};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  if(typeof hnWoodpile==='function')hnWoodpile(wx,0,wz,Math.PI/2,Math.min(3.4,F.D-.8),1.45);
  else vB('hLogB',wx,0,wz,.75,1.25,2.4,0,c.col.log);
  if(typeof hnWaterButt==='function')hnWaterButt(F.cx+F.W*.5+.65,0,F.cz+F.D*.5-.8,.36,.95);
  else vPst('vPostB',F.cx+F.W*.5+.65,0,F.cz+F.D*.5-.8,.34,.92,c.col.darkWood);
  vnFence(F.cx,0,F.cz+.6,Math.min(c.H.lot.w-.8,F.W+4.4),Math.min(c.H.lot.d-.8,F.D+4.2),0,c.col.aged,2.0,.95);
 },

 yard_woodshed:function(c){
  const F=c.H.frame,sx=F.cx-F.W*.5-1.15,sd=Math.min(4.2,F.D-.4);
  for(const v of[-1,1])vPst('vPostB',sx-.82,0,F.cz+v*(sd*.45),.08,1.95,c.col.darkWood);
  vnShedRoof(sx,1.95,F.cz,sd,1.85,.45,-Math.PI/2,'hTurfB',c.col.turf,.20,.14);
  c.gctx.yard={x:sx,y:0,z:F.cz,ry:Math.PI/2};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  if(typeof hnWoodpile==='function')hnWoodpile(sx,0,F.cz,Math.PI/2,sd-.6,1.45);
  else vB('hLogB',sx,0,F.cz,.75,1.3,sd-.6,0,c.col.log);
  if(typeof hnWaterButt==='function')hnWaterButt(F.cx+F.W*.5+.68,0,F.cz+F.D*.5-.75,.38,.98);
 },

 yard_trough_bench:function(c){
  const F=c.H.frame,zf=F.cz+F.D*.5+2.0;
  c.gctx.yard={x:F.cx+F.W*.32,y:0,z:zf,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  if(typeof FURNISH==='function'){
   FURNISH('hl_rus_fountain_trough',F.cx+F.W*.30,0,zf,0);
   FURNISH('hl_rus_porch_bench',F.cx-F.W*.28,0,F.cz+F.D*.5+1.05,0,{v:1});
  }else{
   vB('vWood',F.cx+F.W*.30,0,zf,1.6,.62,.68,0,c.col.tar);
   vB('hRUWater',F.cx+F.W*.30,.52,zf,1.36,.12,.48,0,hC(0x4a7a88));
   vB('vWood',F.cx-F.W*.28,.42,F.cz+F.D*.5+1.05,1.4,.08,.42,0,c.col.log);
  }
  if(typeof hnWoodpile==='function')hnWoodpile(F.cx-F.W*.5-.90,0,F.cz-.4,Math.PI/2,Math.min(4.4,F.D-1.8),1.65);
 },

 yard_burgh_court:function(c){
  const F=c.H.frame,zf=F.cz+F.D*.5+1.6;
  vB('hCobble',F.cx,0,zf,F.W+1.6,.08,2.8,0,c.col.rubble);
  /* low dry-stone burgh forecourt flank walls */
  for(const sx of[-1,1]){
   vB('hRubB',F.cx+sx*(F.W*.5+.95),0,zf,.44,1.05,2.8,0,c.col.rubble);
   vB('vStone',F.cx+sx*(F.W*.5+.95),1.05,zf,.54,.14,2.9,0,c.col.quoin);
  }
  c.gctx.yard={x:F.cx-F.W*.32,y:0,z:zf+.4,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  if(typeof FURNISH==='function')FURNISH('hl_rus_fountain_trough',F.cx-F.W*.32,0,zf+.4,0);
  else{
   vB('vStone',F.cx-F.W*.32,0,zf+.4,1.5,.68,.74,0,c.col.quoin);
   vB('hRUWater',F.cx-F.W*.32,.58,zf+.4,1.22,.12,.48,0,hC(0x4a7a88));
  }
  if(typeof hnWoodpile==='function')hnWoodpile(F.cx-F.W*.5-.92,0,F.cz-.6,Math.PI/2,Math.min(4.2,F.D-2.0),1.65);
 }
};
