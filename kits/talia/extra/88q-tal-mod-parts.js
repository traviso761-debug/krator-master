/* ================================================================= TALIA: Modular Houses — Part Drawers (88q)
   [draw]. Renders TALMOD slot parts (windows, arched/fanlight doors, roofs, rooftop crowns) using Talia's tan* and
   Iziz Vernacular's vn* helpers. Strictly honours tier material locks: poor & middle draw ZERO taMarble, taCobalt,
   or taGilt items and ZERO lit panes/lamps; rich unlocks marble orders, cobalt stained oculi, gilt ribs/finials,
   and warm lit panes. */

/* Plaster Doric column for middle-tier porches, loggias, stoas & kiosks (zero taMarble / taGilt) */
function talmPlasterCol(x,y,z,h,r,c){
 const ab=r*.32,cap=r*1.1,sh=Math.max(.4,h-ab*2-cap);
 vB('vPlaster',x,y,z,r*2.4,ab,r*2.4,0,c);
 kput('taRing',[x,y+ab+r*.08,z],null,[r*1.02,r*1.02,1.1],c);
 vPst('taColP',x,y+ab,z,r,sh,c);
 kput('taEchinusP',[x,y+ab+sh,z],null,[r*1.28,cap,r*1.28],c);
 vB('vPlaster',x,y+ab+sh+cap,z,r*2.4,ab,r*2.4,0,c);
}

/* Plain plaster roof chhatri kiosk for middle tier (zero taMarble / taGilt) */
function talmPlainKiosk(x,y,z,r,h,n,c,domeC){
 n=n==null?6:n;
 vB('vPlaster',x,y,z,r*2.4,.24,r*2.4,0,c);
 for(let k=0;k<n;k++){const a=k*TAU/n;talmPlasterCol(x+Math.sin(a)*r,y+.24,z+Math.cos(a)*r,h,Math.max(.1,r*.09),c);}
 kput('taRing',[x,y+.24+h,z],null,[r+.12,r+.12,1.5],c);
 vB('vPlaster',x,y+.24+h,z,r*2.2,.14,r*2.2,0,c);
 return tanDome(x,y+.38+h,z,r*1.04,{kind:'melon',c:domeC,item:'taDome',ribs:10,ribItem:'taRib',ribC:c});
}

/* Classical flat-lintel doorway with glazed rectangular fanlight over walnut transom */
function talmFlatFanlightDoor(x,y,z,ry,dw,dh,bandC,woodC,sillC,lit){
 const fh=.46,lh=dh-fh-.10;
 tanDoor(x,y,z,ry,dw,lh,'vPlaster',bandC,woodC,false);
 const cut=typeof vnOnHollow==='function'&&!!vnOnHollow(x,y,z,ry);
 const fy=y+lh+.10+fh/2;
 if(!cut)tanSlab('taRoomB',x,fy,z,ry,dw,fh,.016,.08,null);
 tanSlab(lit?'vWinLit':'taWinB',x,fy,z,ry,dw,fh,.03,.012,null);
 tanGlaze(x,y+lh+.10,z,ry,dw,fh,'flat',dw/2,0,.09,bandC);
 tanSlab('vPlaster',x,y+dh+.08,z,ry,dw+.42,.18,.08,.16,bandC);
 if(sillC&&y>.05)vnStairs(x,0,loc(x,z,0,.45,ry)[1],ry,dw+.55,y,Math.max(1,Math.round(y/.18)),'vStone',sillC);
}

const TALMOD_DRAW={
 /* ---- WINDOWS ---- */
 win_arch_round(c){
  const w=Math.min(1.15,c.bw*.44),h=Math.min(1.85,c.h-1.1),wy=c.y+.85;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'round',fill:'G',band:c.col.band,bw:.11,sill:c.col.sill});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:h*.68});
 },
 win_arch_point(c){
  const w=Math.min(1.1,c.bw*.42),h=Math.min(1.9,c.h-1.05),wy=c.y+.82;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'point',fill:'G',band:c.col.band,bw:.11,sill:c.col.sill});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:h*.62});
 },
 win_arch_cusp(c){
  const w=Math.min(1.15,c.bw*.44),h=Math.min(1.85,c.h-1.05),wy=c.y+.85;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'cusp',fill:'G',band:c.col.band,bw:.11,lobes:3,sill:c.col.sill});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:h*.65});
 },
 win_arch_shutter(c){
  const w=Math.min(1.0,c.bw*.40),h=Math.min(1.65,c.h-1.15),wy=c.y+.88;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'round',fill:'G',band:c.col.band,bw:.10,sill:c.col.sill});
  const sh=Math.max(.7,h-w*.5);
  for(const s of[-1,1]){
   const q=loc(c.x,c.z,s*(w/2+.14+w*.2),.18,c.ry);
   kput('vWood',[q[0],wy+sh/2,q[1]],vQ(c.ry,0,0).multiply(qEuler(0,-s*.55,0)),[w*.44,sh,.045],c.col.walnut);
  }
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:sh});
 },
 win_flat_pediment(c){
  const w=Math.min(1.3,c.bw*.44),h=Math.min(2.25,c.h-1.15),wy=c.y+.58;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'flat',fill:'L',band:c.col.white,bw:.14,sill:c.col.marble});
  tanPediment(c.x,wy+h+.04,c.z,c.ry,w+.54,.44,c.col.white,.12,.28,c.b%2===0?c.col.gilt:c.col.orange);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },
 win_lit_cusp_gilt(c){
  const w=Math.min(1.25,c.bw*.44),h=Math.min(2.15,c.h-1.05),wy=c.y+.68;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'cusp',fill:'L',band:c.col.orange,bw:.13,gilt:true,lobes:5,sill:c.col.marble});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:h*.65});
 },
 win_lit_round(c){
  const w=Math.min(1.3,c.bw*.45),h=Math.min(2.35,c.h-1.05),wy=c.y+.62;
  tanArch(c.x,wy,c.z,c.ry,w,h,{kind:'round',fill:'L',band:c.col.white,bw:.14,key:c.col.gilt,sill:c.col.marble});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h:h*.68});
 },
 win_cobalt_oculus(c){
  const r=Math.min(.58,c.bw*.24),yc=c.y+c.h*.56;
  tanOculus(c.x,yc,c.z,c.ry,r,'C',c.col.gilt,true);
 },
 win_jharokha(c){
  const w=Math.min(2.5,c.bw-.24),h=Math.max(2.2,c.h-.48);
  tanJharokha(c.x,c.y+.26,c.z,c.ry,w,h,1.12,c.col.white,c.col.orange,{
   fill:'L',domeC:c.col.tile,finial:c.top?c.col.gilt:null
  });
 },
 win_balcony_arch(c){
  const rich=c.H.wealth==='rich',w=Math.min(1.2,c.bw*.44),h=Math.min(2.1,c.h-.75),dp=.78;
  const sp=loc(c.x,c.z,0,dp/2,c.ry);
  vB(rich?'taMarble':'vPlaster',sp[0],c.y-.14,sp[1],w+.85,.16,dp,c.ry,rich?c.col.marble:c.col.white);
  const rp=loc(c.x,c.z,0,dp-.06,c.ry);
  if(rich)tanBalustrade(rp[0],c.y+.02,rp[1],c.ry,w+.75,c.col.marble,.92,{ball:c.col.gilt,gilt:c.col.gilt});
  else{
   vB('vIron',rp[0],c.y+.92,rp[1],w+.72,.04,.04,c.ry,c.col.iron);
   for(let k=0;k<=4;k++){const bp=loc(c.x,c.z,-(w+.68)/2+k*(w+.68)/4,dp-.06,c.ry);vB('vIron',bp[0],c.y,bp[1],.03,.92,.03,c.ry,c.col.iron);}
   tanTrail(rp[0],c.y+.88,rp[1],c.ry,w*.7,2);
  }
  tanArch(c.x,c.y+.12,c.z,c.ry,w,h,{kind:'round',fill:rich?'L':'G',band:c.col.band,bw:.12});
 },

 /* ---- DOORS ---- */
 door_arch_round(c){
  const dw=c.dw,dh=Math.min(2.45,c.h-.45);
  tanArch(c.x,c.y,c.z,c.ry,dw,dh,{kind:'round',door:true,band:c.col.band,bw:.13,leafC:c.col.walnut,key:c.col.white});
  if(!c.noStep&&c.y>.05){const sp=loc(c.x,c.z,0,.46,c.ry);vnStairs(sp[0],0,sp[1],c.ry,dw+.55,c.y,Math.max(1,Math.round(c.y/.18)),'vStone',c.col.stone);}
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_arch_point(c){
  const dw=c.dw,dh=Math.min(2.55,c.h-.42);
  tanArch(c.x,c.y,c.z,c.ry,dw,dh,{kind:'point',door:true,band:c.col.band,bw:.13,leafC:c.col.walnut});
  if(!c.noStep&&c.y>.05){const sp=loc(c.x,c.z,0,.46,c.ry);vnStairs(sp[0],0,sp[1],c.ry,dw+.55,c.y,Math.max(1,Math.round(c.y/.18)),'vStone',c.col.stone);}
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_flat_fanlight(c){
  const dw=c.dw,dh=Math.min(2.55,c.h-.4);
  talmFlatFanlightDoor(c.x,c.y,c.z,c.ry,dw,dh,c.col.band,c.col.walnut,c.noStep?null:c.col.stone,false);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_shop_arch(c){
  const dw=c.dw,dh=Math.min(2.45,c.h-.5);
  tanArch(c.x,c.y,c.z,c.ry,dw,dh,{kind:'round',door:true,band:c.col.band,bw:.14,leafC:c.col.walnut,key:c.col.white});
  if(!c.noStep&&c.y>.05){const sp=loc(c.x,c.z,0,.45,c.ry);vnStairs(sp[0],0,sp[1],c.ry,dw+.5,c.y,Math.max(1,Math.round(c.y/.18)),'vStone',c.col.stone);}
  /* Shop display counter & striped awning on adjacent bay when room allows */
  if(!c.H.frame.stoaD){
   vnAwning(c.x,c.y+dh+.18,c.z,c.ry,dw+.9,1.15,c.col.orange);
  }
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_palazzo_gilt(c){
  const dw=c.dw,dh=Math.min(3.15,c.h-.55);
  tanDoor(c.x,c.y,c.z,c.ry,dw,dh-.65,'taMarble',c.col.white,c.col.walnut,false);
  tanArcBand(c.x,c.y+dh-.65,c.z,c.ry,dw/2+.12,.18,.14,.08,c.col.gilt,0,Math.PI,10,'taGilt');
  tanDiscAt('taDiscL',c.x,c.y+dh-.65,c.z,c.ry,dw/2,.03,.1,null,true);
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },
 door_cusp_portal(c){
  const dw=c.dw,dh=Math.min(3.0,c.h-.45);
  tanDoor(c.x,c.y,c.z,c.ry,dw,dh-.6,'taMarble',c.col.white,c.col.walnut,false);
  tanArcBand(c.x,c.y+dh-.6,c.z,c.ry,dw/2+.12,.16,.14,.08,c.col.orange,0,Math.PI,10,'taGilt');
  tanDiscAt('taDiscL',c.x,c.y+dh-.6,c.z,c.ry,dw/2,.03,.1,null,true);
  for(let k=0;k<5;k++){const a=Math.PI*(k+.5)/5,p=loc(c.x,c.z,Math.cos(a)*dw*.42,.06,c.ry);
   kput('taDiscGi',[p[0],c.y+dh-.6+Math.sin(a)*dw*.42,p[1]],vQ(c.ry,0,0),[dw*.13,dw*.13,.09],c.col.gilt);}
  c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 }
};
