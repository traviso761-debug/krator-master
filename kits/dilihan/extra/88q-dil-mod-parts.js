/* ================================================================= DILIHAN: Modular Houses — Part Drawers (88q)
   [draw]. Renders DILMOD passive-cooling parts (louvered jalousie windows, honeycomb brick jali screens, monsoon monitor
   & malqaf roofs, sunken turquoise impluviums, taut Iziz-orange shade-sails) over hollow-safe kiln-brick wings. */

function dilmBrickItem(bond){
 if(bond==='terracotta_header')return'dlBrickBandB';
 if(bond==='oxblood_band')return'dlBrickDeepB';
 if(bond==='ochre_kiln')return'dlBrickOchreB';
 return'dlBrickB';
}

/* Hollow-safe kiln-brick wing: uses vnBody + vnBand (instead of solid full-plate stringcourses) so hollow rooms stay clear */
function dilmHollowWing(x,y,z,w,h,d,ry,o){
 o=o||{};
 const item=o.item||'dlBrickB',bc=o.c||dlnBrickTint(!!o.warm),morC=dlnMortarTint(),deepC=vC(dlnPick(DL_PAL.brickDeep));
 vnBody(item,x,y,z,w,h,d,ry||0,bc,{t:o.t==null?.30:o.t});
 if(o.baseBand!==false&&h>1.8){
  vnBand('dlBrickDeepB',x,y,z,w+.08,.24,d+.08,ry||0,deepC,.32);
 }
 if(o.beltY!=null){
  vnBand('dlMortarB',x,y+o.beltY,z,w+.16,.20,d+.16,ry||0,morC,.34);
  if(o.orangeBelt)vnBand('vWood',x,y+o.beltY+.20,z,w+.12,.10,d+.12,ry||0,dlnOrangeTint(),.32);
 }
 if(o.quoins!==false&&w>=4.2&&d>=4.2){
  const nQ=Math.max(3,Math.floor(h/.76)),qh=(h-.28)/nQ;
  for(let k=0;k<nQ;k++){
   const longX=(k%2)===0,qw=longX?.44:.28,qd=longX?.28:.44,yy=y+.16+k*qh;
   for(const sx of[-1,1])for(const sz of[-1,1]){
    const p=loc(x,z,sx*(w*.5-qw*.5+.04),sz*(d*.5-qd*.5+.04),ry||0);
    vB('dlMortarB',p[0],yy,p[1],qw,qh*.76,qd,ry||0,morC);
   }
  }
 }
}

const DILMOD_DRAW={
 /* ---- WINDOWS ---- */
 win_louver_hood(c){
  const w=Math.min(1.22,c.bw*.46),h=Math.min(1.25,c.h-1.2),wy=c.y+.88;
  dlnOpenWin(c.x,wy,c.z,c.ry,w,h,{kind:'glass',hood:c.hood!==false,hoodOut:.66});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_louver_canvas(c){
  const w=Math.min(1.22,c.bw*.46),h=Math.min(1.25,c.h-1.2),wy=c.y+.88;
  dlnOpenWin(c.x,wy,c.z,c.ry,w,h,{kind:'glass',hood:c.hood!==false,canvasHood:true,hoodOut:.70});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_brick_jali(c){
  const w=Math.min(1.55,c.bw*.56),h=Math.min(1.38,c.h-1.1),wy=c.y+.82;
  const onHollow=typeof vnOnHollow==='function'&&!!vnOnHollow(c.x,wy,c.z,c.ry);
  if(onHollow&&typeof vnHole==='function')vnHole(c.x,wy,c.z,c.ry,w,h,false);
  dlnJali(c.x,wy,c.z,c.ry,w,h,{openBack:onHollow,c:c.col.brick});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_lit_louver(c){
  const w=Math.min(1.32,c.bw*.46),h=Math.min(1.52,c.h-1.2),wy=c.y+.92;
  dlnOpenWin(c.x,wy,c.z,c.ry,w,h,{kind:'lit',hood:c.hood!==false,hoodOut:.72});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_lit_brise(c){
  const w=Math.min(1.36,c.bw*.48),h=Math.min(1.52,c.h-1.2),wy=c.y+.92;
  dlnOpenWin(c.x,wy,c.z,c.ry,w,h,{kind:'lit',hood:c.hood!==false,canvasHood:true,hoodOut:.80});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_lit_jali_arch(c){
  const w=Math.min(1.65,c.bw*.56),h=Math.min(1.55,c.h-1.15),wy=c.y+.82;
  const onHollow=typeof vnOnHollow==='function'&&!!vnOnHollow(c.x,wy,c.z,c.ry);
  if(onHollow&&typeof vnHole==='function')vnHole(c.x,wy,c.z,c.ry,w,h,false);
  dlnJali(c.x,wy,c.z,c.ry,w,h,{openBack:onHollow,c:c.col.brick});
  const ps=loc(c.x,c.z,0,.12,c.ry);
  kput('dlArchMortar',[ps[0],wy+h,ps[1]],c.ry?qEuler(0,c.ry,0):null,[w+.24,.52,.22],c.col.mortar);
 },

 /* ---- DOORS ---- */
 door_teak_porch(c){
  const dw=c.dw==null?1.0:c.dw,dh=Math.min(2.15,c.h-.45);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.louver,c.col.trim,false);
  if(!c.noHood)dlnSunHood(c.x,c.y+dh+.22,c.z,c.ry,dw+.45,.85,{canvas:true});
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_bamboo_hood(c){
  const dw=c.dw==null?1.0:c.dw,dh=Math.min(2.15,c.h-.45);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.louver,c.col.trim,false);
  if(!c.noHood)dlnSunHood(c.x,c.y+dh+.22,c.z,c.ry,dw+.52,.92,{canvas:false});
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_zaguan_gate(c){
  const dw=c.dw==null?1.15:c.dw,dh=Math.min(2.35,c.h-.55);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.louver,c.col.trim,false);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_loggia_arch(c){
  const dw=c.dw==null?1.15:c.dw,dh=Math.min(2.30,c.h-.55);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.louver,c.col.trim,false);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_portico_rich(c){
  const dw=c.dw==null?1.45:c.dw,dh=Math.min(2.70,c.h-.65);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.mortar,c.col.trim,false);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_breezeway_arch(c){
  const dw=c.dw==null?1.45:c.dw,dh=Math.min(2.65,c.h-.65);
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.mortar,c.col.trim,false);
  const ps=loc(c.x,c.z,0,.14,c.ry);
  kput('dlArchMortar',[ps[0],c.y+dh,ps[1]],c.ry?qEuler(0,c.ry,0):null,[dw+.34,.58,.24],c.col.mortar);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 /* ---- ROOFTOP FINIALS (top.*) ---- */
 top_sun_orb(c){
  dlnSunOrb(c.x,c.y+.42,c.z,c.ry||0,.44);
 },
 top_copper_lantern(c){
  const giltC=vC(dlnPick(DL_PAL.gilt));
  vB('dlGiltB',c.x,c.y,c.z,.62,.28,.62,c.ry||0,giltC);
  vB('vEmber',c.x,c.y+.28,c.z,.44,.44,.44,c.ry||0,null);
  kput('vPyrCu',[c.x,c.y+.72,c.z],c.ry?qEuler(0,c.ry,0):null,[.86,.46,.86],null);
 },
 top_banner_pair(c){
  for(const sx of[-1,1]){
   const p=loc(c.x,c.z,sx*(c.w*.34),0,c.ry||0);
   vnBannerPole(p[0],c.y-.15,p[1],c.ry||0,3.2,c.col.orange);
  }
 }
};
