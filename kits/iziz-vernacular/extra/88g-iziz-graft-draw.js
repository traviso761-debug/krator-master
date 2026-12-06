/* ================================================================= IZIZ SPHERE: Cross-Kit Detail Graft Drawer (88g)
   [draw]. Renders opt-in cross-kit donor accents recorded in H.grafts (core/modhouse/20-modhouse-donors.js) onto any
   VERN.def modular building using standard Iziz Vernacular / Ancients primitives (69b/69c), so mixed-detail wards can
   graft awnings, window grilles, lintel trims, bracket lights, parapet finials, and yard props without touching locked
   host massing, rooflines, street-walls, or palettes. */

function izGraftDraw(H,ctx){
 if(!H||!H.grafts||!ctx)return;
 const G=H.grafts,ks=Object.keys(G).sort();
 if(!ks.length)return;
 const d=ctx.door,wins=ctx.wins||[],rf=ctx.roof,yd=ctx.yard;
 const cIron=vC(0x36383b),cDarkIron=vC(0x26282b),cBronze=vC(0xa38148),cOxblood=vC(0xa6361e),cLime=vC(0xebe7dc);
 const cGun=vC(0x4a5058),cWhite=vC(0xeeebe5),cOrange=vC(VPAL.orange[0]),cCantera=vC(0x9b8779),cBrick=vC(0xa8462c),cCream=vC(0xf2ece0);

 for(const sl of ks){
  const id=G[sl];
  /* ---- AWNINGS ---- */
  if(id==='iziz-vernacular:orange_awning'&&d){
   vnAwning(d.x,d.y+d.h+.28,d.z,d.ry||0,(d.w||1.1)+.75,1.2,cOrange);
  }else if(id==='iziz-vernacular:eave_gourds'&&d){
   const ry=d.ry||0,p=loc(d.x,d.z,0,.32,ry),w=(d.w||1.0)+.7;
   vB('vWood',p[0],d.y+d.h+.16,p[1],w,.12,.18,ry,vC(VPAL.woodMid[0]));
   for(let i=-2;i<=2;i++){const q=loc(d.x,d.z,i*(w*.19),.34,ry);vBall('vGourd',q[0],d.y+d.h-.02,q[1],.11,vC(i%2?0xc97a38:0xa85a28),1.35);}
  }else if(id==='pylon:cantilever_hood'&&d){
   const ry=d.ry||0,w=(d.w||1.1)+.85,p=loc(d.x,d.z,0,.52,ry);
   vB('vPanelB',p[0],d.y+d.h+.22,p[1],w,.1,1.04,ry,cWhite);
   vB('vPlaster',p[0],d.y+d.h+.17,p[1],w-.08,.05,.96,ry,cOrange);
   for(const s of[-1,1]){const b=loc(d.x,d.z,s*(w*.42),.48,ry);vB('vIron',b[0],d.y+d.h+.08,b[1],.09,.18,.96,ry,cGun);}
  }else if(id==='dilihan:monsoon_sail_hood'&&d){
   const ry=d.ry||0,w=(d.w||1.1)+.9,p=loc(d.x,d.z,0,.58,ry);
   kput('vClothB',[p[0],d.y+d.h+.18,p[1]],vQ(ry,.28,0),[w,.05,1.18],vC(0xd4622a));
   for(const s of[-1,1]){const a=loc(d.x,d.z,s*(w*.46),.06,ry),b=loc(d.x,d.z,s*(w*.42),1.08,ry);vBeam([a[0],d.y+d.h+.48,a[1]],[b[0],d.y+d.h-.02,b[1]],.035,cIron,'vIron');}
  }else if(id==='shell:blast_visor'&&d){
   const ry=d.ry||0,w=(d.w||1.1)+.8,p=loc(d.x,d.z,0,.44,ry);
   kput('vIron',[p[0],d.y+d.h+.22,p[1]],vQ(ry,.36,0),[w,.09,.92],cIron);
   for(const s of[-1,1]){const g=loc(d.x,d.z,s*(w*.44),.26,ry);vB('vIron',g[0],d.y+d.h-.06,g[1],.1,.38,.52,ry,cDarkIron);}
   for(let i=-2;i<=2;i++){const rv=loc(d.x,d.z,i*(w*.18),.76,ry);vB('vIron',rv[0],d.y+d.h+.06,rv[1],.07,.07,.07,ry,cBronze);}
  }

  /* ---- WINDOW GRILLES ---- */
  else if((id==='marr:reja_belly'||id==='pylon:hex_bezel'||id==='talia:lotus_jali'||id==='dilihan:brick_jali'||id==='shell:spiked_bars')&&wins.length){
   const lim=Math.min(wins.length,3);
   for(let wi=0;wi<lim;wi++){
    const w0=wins[wi],ry=w0.ry||0,ww=w0.w||.9,wh=w0.h||1.2;
    if(id==='marr:reja_belly'){
     const p=loc(w0.x,w0.z,0,.18,ry);
     vB('vIron',p[0],w0.y-.06,p[1],ww+.16,.05,.24,ry,cDarkIron);
     vB('vIron',p[0],w0.y+wh,p[1],ww+.16,.05,.2,ry,cDarkIron);
     const nb=Math.max(3,Math.round(ww/.2));
     for(let i=0;i<=nb;i++){const q=loc(w0.x,w0.z,-ww/2+ww*i/nb,.24,ry);vB('vIron',q[0],w0.y-.04,q[1],.035,wh+.08,.035,ry,cDarkIron);}
    }else if(id==='pylon:hex_bezel'){
     const p=loc(w0.x,w0.z,0,.14,ry);
     for(const sy of[-1,1])vB('vIron',p[0],w0.y+wh/2+sy*(wh*.46),p[1],ww*.82,.09,.16,ry,cGun);
     for(const sx of[-1,1]){const q=loc(w0.x,w0.z,sx*(ww*.46),.14,ry);vB('vIron',q[0],w0.y+wh*.18,q[1],.09,wh*.64,.16,ry,cGun);}
    }else if(id==='talia:lotus_jali'){
     const p=loc(w0.x,w0.z,0,.1,ry);
     for(let i=-1;i<=1;i++){const q=loc(w0.x,w0.z,i*ww*.26,.1,ry);vB('vStone',q[0],w0.y+.04,q[1],.05,wh-.08,.06,ry,cCream);}
     for(let j=1;j<=2;j++)vB('vStone',p[0],w0.y+wh*j/3,p[1],ww-.06,.05,.06,ry,cCream);
     vBall('vBallW',p[0],w0.y+wh*.5,p[1],.11,cCream);
    }else if(id==='dilihan:brick_jali'){
     for(let r=0;r<3;r++)for(let c=-1;c<=1;c++){
      const q=loc(w0.x,w0.z,c*ww*.27,.1,ry);vB('vClayB',q[0],w0.y+.12+r*(wh*.28),q[1],.14,.08,.1,ry,cBrick);
     }
    }else if(id==='shell:spiked_bars'){
     const p=loc(w0.x,w0.z,0,.15,ry);
     vB('vIron',p[0],w0.y+wh*.5,p[1],ww+.2,.07,.12,ry,cIron);
     for(let i=-1;i<=1;i++){const q=loc(w0.x,w0.z,i*ww*.32,.16,ry);vB('vIron',q[0],w0.y-.06,q[1],.06,wh+.12,.08,ry,cDarkIron);
      kput('vConeI',[q[0],w0.y+wh+.06,q[1]],null,[.05,.18,.05],cIron);}
    }
   }
  }

  /* ---- DOOR LINTEL / STOOP TRIMS ---- */
  else if(id==='iziz-vernacular:sun_medallion'&&d){
   const ry=d.ry||0,p=loc(d.x,d.z,0,.18,ry),cy=d.y+d.h+.44;
   vB('vWood',p[0],cy-.22,p[1],.56,.44,.08,ry,vC(VPAL.woodRich[0]));
   vBall('vBall',p[0],cy,p[1],.16,cOrange);
   for(let a=0;a<6;a++){const ang=a*Math.PI/3,q=loc(d.x,d.z,Math.cos(ang)*.24,.2,ry);
    vB('vWood',q[0],cy+Math.sin(ang)*.22-.03,q[1],.08,.06,.06,ry,vC(0xf2a24a));}
  }else if(id==='marr:cantera_stoop'&&d){
   const ry=d.ry||0,s=loc(d.x,d.z,0,.46,ry);
   vB('vStone',s[0],Math.max(0,d.y-.22),s[1],(d.w||1.1)+.8,.22,.85,ry,cCantera);
   for(const sx of[-1,1])for(let k=0;k<4;k++){
    const q=loc(d.x,d.z,sx*((d.w||1.1)/2+.18),.14,ry);
    vB('vStone',q[0],d.y+k*(d.h/4),q[1],(k%2?.32:.22),d.h/4-.04,.18,ry,cCantera);
   }
  }else if(id==='talia:keystone_arch_boss'&&d){
   const ry=d.ry||0,p=loc(d.x,d.z,0,.18,ry);
   vB('vStone',p[0],d.y+d.h+.06,p[1],(d.w||1.1)+.54,.22,.22,ry,cCream);
   vB('vStone',p[0],d.y+d.h+.14,p[1],.28,.34,.28,ry,cCream);
  }else if(id==='shell:anvil_sun_boss'&&d){
   const ry=d.ry||0,p=loc(d.x,d.z,0,.18,ry),cy=d.y+d.h+.36;
   vB('vIron',p[0],cy-.2,p[1],(d.w||1.1)+.36,.4,.1,ry,cIron);
   vB('vPlaster',p[0],cy-.12,p[1],.58,.1,.13,ry,cOxblood);
   vB('vIron',p[0],cy-.02,p[1],.34,.14,.15,ry,cBronze); /* anvil block */
   vBall('vBall',p[0],cy+.14,p[1],.11,cLime);           /* lime-stenciled sun disc */
  }else if(id==='iziz-ancient:ancient_collar'&&d){
   const ry=d.ry||0,p=loc(d.x,d.z,0,.16,ry),dw=d.w||1.1;
   for(const sx of[-1,1]){const q=loc(d.x,d.z,sx*(dw/2+.16),.16,ry);vB('vPanelB',q[0],d.y,q[1],.22,d.h+.32,.24,ry,cWhite);}
   vB('vPanelB',p[0],d.y+d.h+.12,p[1],dw+.62,.26,.28,ry,cWhite);
  }

  /* ---- FIXTURE LIGHTS ---- */
  else if((id==='iziz-vernacular:harbour_lantern'||id==='marr:scroll_lamp'||id==='pylon:cage_bulkhead'||id==='shell:coal_cresset')&&d){
   const ry=d.ry||0,lx=loc(d.x,d.z,((d.w||1.1)/2+.38),.28,ry),ly=d.y+d.h*.78;
   if(id==='shell:coal_cresset'){
    const w0=loc(d.x,d.z,((d.w||1.1)/2+.38),.04,ry);
    vBeam([w0[0],ly-.18,w0[1]],[lx[0],ly+.02,lx[1]],.05,cDarkIron,'vIron');
    vPst('vConeI',lx[0],ly-.04,lx[1],.18,.28,cIron);
    vBall('vEmber',lx[0],ly+.22,lx[1],.13);
   }else{
    vB('vIron',lx[0],ly,lx[1],.2,.28,.2,ry,id==='pylon:cage_bulkhead'?cGun:cDarkIron);
    if(vLit())vBall('vBulb',lx[0],ly+.1,lx[1],.09);
   }
  }

  /* ---- PARAPET ACCENTS ---- */
  else if((id==='marr:ceramic_urn'||id==='talia:marble_finial'||id==='iziz-ancient:petal_fin_crest')&&rf){
   const ry=rf.ry||0;
   for(const sx of[-1,1]){
    const p=loc(rf.x,rf.z,sx*(rf.w/2-.28),rf.d/2-.28,ry);
    if(id==='marr:ceramic_urn'){
     vPst('vClayPot',p[0],rf.y,p[1],.18,.42,vC(0x2d5e8a));
     vBall('vBallW',p[0],rf.y+.46,p[1],.14,cOrange);
    }else if(id==='talia:marble_finial'){
     vB('vStone',p[0],rf.y,p[1],.28,.24,.28,ry,cCream);
     vPst('vPostS',p[0],rf.y+.24,p[1],.1,.38,cCream);
     vBall('vBall',p[0],rf.y+.68,p[1],.09,vC(0xd4af37));
    }else{
     kput('vPanelB',[p[0],rf.y+.42,p[1]],vQ(ry,-.22,sx*.18),[.14,.84,.42],cWhite);
    }
   }
  }

  /* ---- YARD DRESS ---- */
  else if(yd){
   const ry=yd.ry||0;
   if(id==='iziz-vernacular:rain_butt_planter'){
    vnWaterButt(yd.x,yd.y,yd.z,.42,1.05);
    const p=loc(yd.x,yd.z,.95,.1,ry);vnPlanter(p[0],yd.y,p[1],1.1,.55,ry,vC(VPAL.woodMid[0]));
   }else if(id==='iziz-vernacular:cargo_crates'){
    vnCrate(yd.x,yd.y,yd.z,.68,ry,vC(VPAL.woodMid[0]));
    const p=loc(yd.x,yd.z,.62,.15,ry);vnCrate(p[0],yd.y,p[1],.54,ry+.25,vC(VPAL.woodPoor[0]));
   }else if(id==='pylon:capsule_manifold'){
    vPst('vTankW',yd.x,yd.y+.25,yd.z,.36,1.35,cWhite);
    vBall('vBallW',yd.x,yd.y+1.6,yd.z,.36,cOrange,.65);
    for(const sx of[-1,1])vPst('vPipe',yd.x+sx*.28,yd.y,yd.z+.24,.045,1.2,cGun);
   }else if(id==='dilihan:zeer_cooling_jars'){
    vB('vClayB',yd.x,yd.y,yd.z,1.15,.34,.56,ry,cBrick);
    for(const sx of[-1,1])vPst('vClayPot',yd.x+sx*.28,yd.y+.34,yd.z,.2,.58,vC(0xc86d44));
   }else if(id==='shell:chain_slag_winch'){
    vB('vIron',yd.x,yd.y,yd.z,.95,.58,.72,ry,cDarkIron);
    const p=loc(yd.x,yd.z,.82,0,ry);vPst('vPipe',p[0],yd.y,p[1],.16,.88,cIron);
    vB('vIron',p[0],yd.y+.72,p[1],.52,.1,.14,ry+.4,cBronze);
   }
  }
 }
}
