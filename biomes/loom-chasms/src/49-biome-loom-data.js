// ================================================================= THE LOOM-CHASMS — xeno flora data, guild envelopes and placement planners ([G data])
// Engine-neutral data and pure placement rules for the 19 native fungoid-archaeal species of the Loom-Chasms (PLAN.md section 4, KNOWN_ISSUES.md).
// No THREE, no DOM, no canvas: runs identically in the browser, in Node (tests/test-loom-chasms.js) and in Godot.
var LOOM_DATA=(function(){
 'use strict';
 var nz=function(x,d){return x==null?d:x;};
 var clamp=function(x,a,b){return x<a?a:x>b?b:x;};
 var mix=function(a,b,t){return a+(b-a)*t;};
 var smooth=function(e0,e1,x){var t=clamp((x-e0)/((e1-e0)||1e-9),0,1);return t*t*(3-2*t);};
 var atmAt=function(h){return 1.6*Math.exp(-h/8000);};

 var STATIONS={
  loom:{id:'loom',h:1488,atm:1.33,tm:15,rain:78,cls:'BWk',guilds:['cable','shade']},
  cradle:{id:'cradle',h:2168,atm:1.22,tm:11,rain:439,cls:'Cwb',guilds:['cable','shade']},
  monocline:{id:'monocline',h:1479,atm:1.33,tm:15,rain:125,cls:'BSk',guilds:['cable','shade']},
  caelum:{id:'caelum',h:4431,atm:0.92,tm:-2,rain:439,cls:'ET',guilds:['cable','shade','fumarole']},
  whiteloom:{id:'whiteloom',h:243,atm:1.55,tm:24,rain:47,cls:'XS',guilds:['brine']}
 };

 var GUILDS={
  cable:{id:'cable',name:'Living-cable & aerostat guild',species:['cablespinner','beardmoss','gallbladder','dewcomb','winchknot','anchorclaw','balloonspore']},
  shade:{id:'shade',name:'Slot-wall & fracture shade-lover guild',species:['curtain','slotshelf','seepribbon','weepcurtain','cryptcup']},
  brine:{id:'brine',name:'White Loom hypersaline playa & Danakil brine guild',species:['brinemat','glassreed','bladderwart','mirabilitecush']},
  fumarole:{id:'fumarole',name:'Mount Caelum summit fumarole & parent-colony guild',species:['broodcone','ashcushion','silicacrust']}
 };

 /* Ecological suitability gates (0..1), used by planners and unit-tested with positive and negative controls */
 var suit={
  cableEpiphyte:function(e){
   var atm=nz(e.atm,1.33),onSpan=!!e.onSpan,grown=e.stage!=='shoot',barren=nz(e.barren,0);
   if(!onSpan||!grown||barren>0.5||atm<0.75||atm>1.62)return 0;
   return clamp(smooth(0.78,0.9,atm)*smooth(1.62,1.5,atm)*(1-barren),0,1);
  },
  rimAerostat:function(e){
   var atm=nz(e.atm,1.33),slope=nz(e.slope,0.1),barren=nz(e.barren,0),under=!!e.submerged,farm=nz(e.farm,0);
   if(under||barren>0.5||farm>0.1||slope>0.72||atm<0.75||atm>1.6)return 0;
   return clamp(smooth(0.78,0.88,atm)*(1-smooth(0.55,0.72,slope))*(1-barren)*(1-farm),0,1);
  },
  wallShade:function(e){
   var ny=Math.abs(nz(e.ny,1)),depth=nz(e.depth,0),barren=nz(e.barren,0),atm=nz(e.atm,1.33);
   if(ny>=0.65||depth<6||barren>0.5||atm<0.75)return 0;
   return clamp((1-smooth(0.35,0.65,ny))*smooth(6,24,depth)*(1-barren),0,1);
  },
  slotCrypt:function(e){
   var depth=nz(e.depth,0),slope=nz(e.slope,0),barren=nz(e.barren,0),under=!!e.submerged,hot=nz(e.tm,15);
   if(under||depth<5||slope>0.55||barren>0.5||hot>32)return 0;
   return clamp(smooth(5,28,depth)*(1-smooth(0.32,0.55,slope))*smooth(32,22,hot)*(1-barren),0,1);
  },
  brineMat:function(e){
   var atm=nz(e.atm,1.55),mat=nz(e.mats,0),salt=nz(e.salt,0),above=nz(e.aboveWater,0.2),slope=nz(e.slope,0);
   if(above<=0.02||slope>0.22||atm<1.42||(mat<0.12&&salt<0.45))return 0;
   return clamp(Math.max(smooth(0.12,0.45,mat),smooth(0.45,0.8,salt)*smooth(0.9,0.12,above))*smooth(1.42,1.5,atm)*(1-smooth(0.12,0.22,slope)),0,1);
  },
  halophyte:function(e){
   var atm=nz(e.atm,1.55),salt=nz(e.salt,0),seep=nz(e.seep,0),above=nz(e.aboveWater,0.5),slope=nz(e.slope,0);
   if(above<=0.08||slope>0.35||atm<1.4||(salt<0.12&&seep<0.15))return 0;
   return clamp(Math.max(smooth(0.15,0.5,salt),smooth(0.15,0.5,seep))*smooth(1.4,1.5,atm)*(1-smooth(0.2,0.35,slope)),0,1);
  },
  fumaroleBrood:function(e){
   var geo=nz(e.geo,0),ventRatio=nz(e.ventRatio,2),atm=nz(e.atm,0.92),slope=nz(e.slope,0.1);
   /* Must sit on warm fumarole apron outside scalding throat (ventRatio > 1.05) and inside warm steam zone (< 2.8) */
   if(ventRatio<1.05||ventRatio>2.8||geo<0.18||atm>1.18||atm<0.72||slope>0.6)return 0;
   return clamp(smooth(0.18,0.48,geo)*smooth(1.05,1.25,ventRatio)*smooth(2.8,2.1,ventRatio)*(1-smooth(0.4,0.6,slope)),0,1);
  },
  summitCrust:function(e){
   var atm=nz(e.atm,0.92),cinder=nz(e.cinder,0),geo=nz(e.geo,0),snow=nz(e.snow,0),slope=nz(e.slope,0.1);
   if(atm>1.18||atm<0.68||snow>0.45||geo>0.82||slope>0.62||cinder<0.15)return 0;
   return clamp(smooth(0.15,0.4,cinder)*(1-smooth(0.25,0.45,snow))*(1-smooth(0.65,0.82,geo))*(1-smooth(0.42,0.62,slope)),0,1);
  }
 };

 /* Cable-tier epiphytes directly on a grown KSPAN curve S: every origin within <= 0.85 * r (< 0.12 m) of the cable axis */
 function cableEpiphytes(rec,S,r){
  var out={gallbulbs:[],dewcombs:[],winchknots:[]};
  if(!rec||rec.stage==='shoot'||!S||!(S.length>12))return out;
  var seed=nz(rec.seed,1)>>>0,u=function(i,k){return KRAND.unit(KRAND.hash(seed,i,k,0x4901));};
  /* Winch-knot tension calluses near both anchor necks where the shoot winched taut */
  for(var e=0;e<2;e++){
   if(u(e,1)<0.72){
    var tk=e===0?mix(0.045,0.12,u(e,2)):mix(0.88,0.955,u(e,2));
    var pk=KSPAN.at(S,tk),pk2=KSPAN.at(S,clamp(tk+(e===0?0.015:-0.015),0,1));
    out.winchknots.push({species:'winchknot',item:'winchknot',t:tk,p:[pk[0],pk[1],pk[2]],dir:[pk2[0]-pk[0],pk2[1]-pk[1],pk2[2]-pk[2]],
     r:r*mix(1.45,2.05,u(e,3)),len:mix(0.55,1.05,u(e,4)),roll:u(e,5)*Math.PI*2,seed:KRAND.hash(seed,e,10,0x4902)});
   }
  }
  /* Gall-bladder nutrient bulbs clustered on the cable's flanks and underside */
  var stepG=mix(14,24,u(10,1))/S.length,tg=mix(0.11,0.19,u(10,2)),gi=0;
  while(tg<0.89&&gi<24){
   var pg=KSPAN.at(S,tg),nB=1+(u(20+gi,1)<0.55?1:0)+(u(20+gi,2)<0.25?1:0);
   for(var b=0;b<nB;b++){
    var ang=u(20+gi,3+b)*Math.PI*2,off=r*0.55;
    out.gallbulbs.push({species:'gallbladder',item:'gallbulb',t:tg,
     p:[pg[0]+Math.cos(ang)*off,pg[1]-r*0.55,pg[2]+Math.sin(ang)*off],
     sz:mix(0.24,0.52,u(20+gi,6+b)),yaw:ang,tilt:mix(-0.28,0.28,u(20+gi,9+b)),seed:KRAND.hash(seed,gi,b,0x4903)});
   }
   tg+=stepG*mix(0.75,1.3,u(20+gi,12));gi++;
  }
  /* Dew-comb mist-harvesters perched upright along the upper windward spine of the cable */
  var stepD=mix(16,28,u(60,1))/S.length,td=mix(0.14,0.23,u(60,2)),di=0;
  while(td<0.86&&di<20){
   var pd=KSPAN.at(S,td),pd2=KSPAN.at(S,Math.min(1,td+0.01));
   out.dewcombs.push({species:'dewcomb',item:'dewcomb',t:td,
    p:[pd[0],pd[1]+r*0.55,pd[2]],yaw:Math.atan2(pd2[0]-pd[0],pd2[2]-pd[2])+mix(-0.35,0.35,u(70+di,1)),
    sz:mix(0.42,0.88,u(70+di,2)),seed:KRAND.hash(seed,di,1,0x4904)});
   td+=stepD*mix(0.8,1.25,u(70+di,3));di++;
  }
  return out;
 }

 /* Slot / rift / box-canyon guilds: wall shade-lovers on risers, aerostat holdfasts along lips, crypt-cups on dark floors */
 function slotGuilds(o){
  var W=nz(o.W,99331),L=nz(o.L,0),lipOff=nz(o.lipOff,90),minD=nz(o.minDepth,45),atm=nz(o.atm,1.33),tm=nz(o.tm,15);
  var u=function(k,q){return KRAND.unit(KRAND.hash(W,k,q,0x4910));};
  var out={shelves:[],seeps:[],weeps:[],rims:[],crypts:[]};
  if(!(L>260))return out;
  /* 1. Sheer wall shade-lovers via horizontal wallHit rays */
  for(var k=0,s=130;s<L-130;k++,s+=14+10*u(k,1)){
   var c=o.at(s),fl=o.drawnH(c.x,c.z),rm=o.rimY(c),dp=rm-fl;
   if(!(dp>minD*0.65))continue;
   for(var si=0;si<2;si++){
    var sd=si===0?1:-1,qBase=si*10;
    var yFrac=u(k,2+qBase),y=rm-7-Math.min(dp-10,78)*yFrac;
    if(!(y>fl+5))continue;
    var h=o.wallHit([c.x,y,c.z],c.nx*sd,c.nz*sd);
    if(!h||suit.wallShade({ny:h.n[1],depth:rm-h.p[1],atm:atm})<=0)continue;
    var roll=u(k,3+qBase);
    if(roll<0.42){
     out.shelves.push({species:'slotshelf',item:'slotshelf',p:h.p,n:h.n,sz:mix(0.38,0.92,u(k,4+qBase)),rows:1+(u(k,5+qBase)<0.55?1:0),seed:KRAND.hash(W,k,sd+30,0x4911)});
    }else if(!o.noSeep&&roll<0.74){
     out.seeps.push({species:'seepribbon',item:'seepribbon',p:h.p,n:h.n,w:mix(1.1,2.2,u(k,6+qBase)),h:mix(1.8,4.2,u(k,7+qBase)),seed:KRAND.hash(W,k,sd+40,0x4912)});
    }else{
     out.weeps.push({species:'weepcurtain',item:'weepcurtain',p:h.p,n:h.n,w:mix(0.9,1.9,u(k,8+qBase)),h:mix(1.6,3.8,u(k,9+qBase)),seed:KRAND.hash(W,k,sd+50,0x4913)});
    }
   }
  }
  /* 2. Rim aerostat & holdfast flora seated on drawnH outside the sheer lip */
  for(var rk=0,rs=140;rs<L-140;rk++,rs+=22+16*u(rk,60)){
   var rc=o.at(rs),rfl=o.drawnH(rc.x,rc.z),rrm=o.rimY(rc);
   if(!(rrm-rfl>minD*0.55))continue;
   for(var rsi=0;rsi<2;rsi++){
    var rsd=rsi===0?1:-1,qb=70+rsi*10;
    var dist=lipOff+mix(7,26,u(rk,qb+1)),rx=rc.x+rc.nx*rsd*dist,rz=rc.z+rc.nz*rsd*dist;
    if(Math.abs(rx)>nz(o.R,2450)||Math.abs(rz)>nz(o.R,2450)||(o.skip&&o.skip(rx,rz)))continue;
    var ry=o.drawnH(rx,rz),rn=o.drawnNorm?o.drawnNorm(rx,rz):[0,1,0],sl=Math.hypot(rn[0],rn[2]);
    if(suit.rimAerostat({atm:atm,slope:sl})<=0)continue;
    var kindPick=u(rk,qb+2),spKey=kindPick<0.42?'anchorclaw':kindPick<0.76?'balloonspore':'dewcomb';
    if(o.fumarole&&kindPick>=0.32&&kindPick<0.85)spKey='balloonspore';
    out.rims.push({species:spKey,item:spKey==='anchorclaw'?'anchorclaw':spKey==='balloonspore'?'balloonpod':'dewcomb',
     p:[rx,ry,rz],n:rn,sz:spKey==='anchorclaw'?mix(0.45,0.95,u(rk,qb+3)):spKey==='balloonspore'?mix(0.65,1.35,u(rk,qb+3)):mix(0.45,0.85,u(rk,qb+3)),
     yaw:u(rk,qb+4)*Math.PI*2,seed:KRAND.hash(W,rk,rsd+90,0x4914)});
   }
  }
  /* 3. Damp floor crypt-cups along the dark canyon/slot bottom */
  if(!o.noCrypt){
   for(var fk=0,fs=160;fs<L-160;fk++,fs+=20+14*u(fk,100)){
    var fc=o.at(fs),ffl=o.drawnH(fc.x,fc.z),frm=o.rimY(fc),fdp=frm-ffl;
    if(!(fdp>minD*0.6))continue;
    var lat=(u(fk,101)*2-1)*Math.max(4,nz(o.floorHalf,24)*0.72),fx=fc.x+fc.nx*lat,fz=fc.z+fc.nz*lat;
    if(Math.abs(fx)>nz(o.R,2450)||Math.abs(fz)>nz(o.R,2450)||(o.skip&&o.skip(fx,fz)))continue;
    var fy=o.drawnH(fx,fz),fn=o.drawnNorm?o.drawnNorm(fx,fz):[0,1,0],fsl=Math.hypot(fn[0],fn[2]);
    if(suit.slotCrypt({depth:frm-fy,slope:fsl,tm:tm})<=0)continue;
    out.crypts.push({species:'cryptcup',item:'cryptcup',p:[fx,fy,fz],n:fn,
     sz:mix(0.22,0.48,u(fk,102)),count:2+Math.floor(u(fk,103)*3),yaw:u(fk,104)*Math.PI*2,seed:KRAND.hash(W,fk,105,0x4915)});
   }
  }
  return out;
 }

 /* Station 1 (Weavers' Cradle): piedmont wadi-shoulder aerostats and shaded spring/wadi bank flora, clear of Yuni farms */
 function cradleGuilds(o){
  var W=nz(o.W,99570),R=nz(o.R,2400),u=function(k,q){return KRAND.unit(KRAND.hash(W,k,q,0x4920));};
  var out={rims:[],shelves:[],seeps:[],crypts:[]};
  var wadis=o.wadis||[];
  for(var wi=0;wi<wadis.length;wi++){
   var pts=wadis[wi];
   for(var i=1;i<pts.length-1;i++){
    var a=pts[i-1],b=pts[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=Math.hypot(dx,dz)||1,nx=-dz/l,nz2=dx/l;
    var segLen=Math.hypot(pts[i+1][0]-pts[i][0],pts[i+1][1]-pts[i][1]),steps=Math.max(1,Math.floor(segLen/34));
    for(var st=0;st<steps;st++){
     var t=st/steps,cx=mix(pts[i][0],pts[i+1][0],t),cz=mix(pts[i][1],pts[i+1][1],t);
     if(Math.abs(cx)>R||Math.abs(cz)>R)continue;
     var k=wi*10000+i*64+st;
     for(var si=0;si<2;si++){
      var sd=si===0?1:-1,off=mix(11,22,u(k,1+si*8)),px=cx+nx*sd*off,pz=cz+nz2*sd*off;
      if(Math.abs(px)>R||Math.abs(pz)>R||o.blocked(px,pz))continue;
      var py=o.drawnH(px,pz),pn=o.drawnNorm(px,pz),sl=Math.hypot(pn[0],pn[2]);
      if(py<=o.waterH(px,pz)+0.3||sl>0.65)continue;
      var pickK=u(k,2+si*8),sp=pickK<0.38?'anchorclaw':pickK<0.7?'balloonspore':'dewcomb';
      out.rims.push({species:sp,item:sp==='anchorclaw'?'anchorclaw':sp==='balloonspore'?'balloonpod':'dewcomb',
       p:[px,py,pz],n:pn,sz:mix(0.42,0.88,u(k,3+si*8)),yaw:u(k,4+si*8)*Math.PI*2,seed:KRAND.hash(W,k,si+1,0x4921)});
     }
     /* Shaded cut-bank brackets, seep-ribbons, and cobble-hollow crypt-cups */
     var bankOff=mix(6.5,10.5,u(k,20))*(u(k,21)<0.5?1:-1),bx=cx+nx*bankOff,bz=cz+nz2*bankOff;
     if(Math.abs(bx)<=R&&Math.abs(bz)<=R&&!o.blocked(bx,bz)){
      var by=o.drawnH(bx,bz),bn=o.drawnNorm(bx,bz);
      if(by>o.waterH(bx,bz)+0.2){
       var shPick=u(k,22),inw=[-nx*(bankOff>0?1:-1),0.2,-nz2*(bankOff>0?1:-1)];
       if(shPick<0.38){
        out.shelves.push({species:'slotshelf',item:'slotshelf',p:[bx,by+0.08,bz],n:inw,sz:mix(0.32,0.68,u(k,23)),rows:1,seed:KRAND.hash(W,k,31,0x4922)});
       }else if(shPick<0.68){
        out.seeps.push({species:'seepribbon',item:'seepribbon',p:[bx,by+0.45,bz],n:inw,w:mix(0.75,1.25,u(k,24)),h:mix(0.55,0.9,u(k,25)),seed:KRAND.hash(W,k,32,0x4923)});
       }else{
        out.crypts.push({species:'cryptcup',item:'cryptcup',p:[bx,by,bz],n:bn,sz:mix(0.2,0.42,u(k,26)),count:2+(u(k,27)<0.5?1:0),yaw:u(k,28)*Math.PI*2,seed:KRAND.hash(W,k,33,0x4924)});
       }
      }
     }
    }
   }
  }
  /* Spring pool boulder-rim dew-combs and crypt-cups */
  if(o.pool){
   var P=o.pool;
   for(var j=0;j<24;j++){
    var a2=j/24*Math.PI*2+u(900+j,1)*0.2,d2=P.r*mix(1.18,1.55,u(900+j,2)),sx=P.x+Math.cos(a2)*d2,sz=P.z+Math.sin(a2)*d2;
    if(o.blocked(sx,sz))continue;
    var sy=o.drawnH(sx,sz),sn=o.drawnNorm(sx,sz);
    if(sy<=o.waterH(sx,sz)+0.15)continue;
    if(j%2===0)out.rims.push({species:'dewcomb',item:'dewcomb',p:[sx,sy,sz],n:sn,sz:mix(0.45,0.8,u(900+j,3)),yaw:a2+Math.PI,seed:KRAND.hash(W,900+j,4,0x4925)});
    else out.crypts.push({species:'cryptcup',item:'cryptcup',p:[sx,sy,sz],n:sn,sz:mix(0.22,0.4,u(900+j,5)),count:3,yaw:a2,seed:KRAND.hash(W,900+j,6,0x4926)});
   }
  }
  return out;
 }

 /* Station 4 (Mount Caelum): fumarole sulfur-lip brood-cones, warm-ash felt cushions, frost-rim silica crusts */
 function caelumGuilds(o){
  var W=nz(o.W,99460),R=nz(o.R,2400),u=function(k,q){return KRAND.unit(KRAND.hash(W,k,q,0x4930));};
  var out={broods:[],cushions:[],crusts:[],rims:[]};
  var vents=o.vents||[];
  /* 1. Spinner brood-cones & freeze-steam transition silica crusts ringing every fumarole */
  for(var vi=0;vi<vents.length;vi++){
   var v=vents[vi],nB=14+Math.round(v.k*10);
   for(var j=0;j<nB;j++){
    var k=vi*100+j,ang=j/nB*Math.PI*2+u(k,1)*0.35,rat=mix(1.16,2.35,u(k,2)),px=v.x+Math.cos(ang)*v.r*rat,pz=v.z+Math.sin(ang)*v.r*rat;
    if(Math.abs(px)>R||Math.abs(pz)>R||o.onRiser(px,pz))continue;
    var py=o.drawnH(px,pz),pn=o.drawnNorm(px,pz),sl=Math.hypot(pn[0],pn[2]),g=o.geo(px,pz);
    if(suit.fumaroleBrood({geo:g,ventRatio:rat,atm:0.92,slope:sl})<=0)continue;
    out.broods.push({species:'broodcone',item:'broodcone',vent:v.id,p:[px,py,pz],n:pn,
     sz:mix(0.45,1.05,u(k,3))*(0.8+0.4*v.k),yaw:u(k,4)*Math.PI*2,seed:KRAND.hash(W,k,5,0x4931)});
    /* Pioneer balloon-spore pods bred right beside the warm brood-cones */
    if(u(k,6)<0.45){
     var bx=px+Math.cos(ang+0.4)*mix(0.9,2.0,u(k,7)),bz=pz+Math.sin(ang+0.4)*mix(0.9,2.0,u(k,8));
     if(!o.onRiser(bx,bz)){
      out.rims.push({species:'balloonspore',item:'balloonpod',p:[bx,o.drawnH(bx,bz),bz],n:o.drawnNorm(bx,bz),
       sz:mix(0.65,1.25,u(k,9)),yaw:u(k,10)*Math.PI*2,seed:KRAND.hash(W,k,11,0x4932)});
     }
    }
   }
   /* Frost-rim silica crusts on the outer steam-condensation halo of each vent */
   var nC=12+Math.round(v.k*8);
   for(var cj=0;cj<nC;cj++){
    var ck=5000+vi*100+cj,ca=cj/nC*Math.PI*2+u(ck,1)*0.4,cr=mix(2.15,3.35,u(ck,2)),cx=v.x+Math.cos(ca)*v.r*cr,cz=v.z+Math.sin(ca)*v.r*cr;
    if(Math.abs(cx)>R||Math.abs(cz)>R||o.onRiser(cx,cz))continue;
    var cy=o.drawnH(cx,cz),cn=o.drawnNorm(cx,cz),csl=Math.hypot(cn[0],cn[2]);
    if(csl>0.55)continue;
    out.crusts.push({species:'silicacrust',item:'silicacrust',p:[cx,cy,cz],n:cn,sz:mix(0.55,1.35,u(ck,3)),yaw:u(ck,4)*Math.PI*2,seed:KRAND.hash(W,ck,5,0x4933)});
   }
  }
  /* 2. Warm-ash felt cushions and plateau frost-rim silica crusts across the scoria field */
  var cell=44,N=Math.floor(R/cell);
  for(var gz=-N;gz<=N;gz++){
   for(var gx=-N;gx<=N;gx++){
    var hk=KRAND.hash(W,gx,gz,0x4934),uh=function(q){return KRAND.unit(KRAND.hash(hk,q,0x4935));};
    if(uh(1)>0.28)continue;
    var x=(gx+uh(2)-0.5)*cell,z=(gz+uh(3)-0.5)*cell;
    if(Math.hypot(x,z)>1650||o.onRiser(x,z))continue;
    var y=o.drawnH(x,z),n=o.drawnNorm(x,z),sl2=Math.hypot(n[0],n[2]),cin=o.cinder(x,z),ge=o.geo(x,z),sn=o.snow(x,z,y,sl2);
    if(suit.summitCrust({atm:0.92,cinder:cin,geo:ge,snow:sn,slope:sl2})<=0)continue;
    if(uh(4)<0.62){
     out.cushions.push({species:'ashcushion',item:'ashcush',p:[x,y,z],n:n,sz:mix(0.42,0.95,uh(5)),yaw:uh(6)*Math.PI*2,seed:KRAND.hash(hk,7,0x4936)});
    }else{
     out.crusts.push({species:'silicacrust',item:'silicacrust',p:[x,y,z],n:n,sz:mix(0.5,1.15,uh(5)),yaw:uh(6)*Math.PI*2,seed:KRAND.hash(hk,8,0x4937)});
    }
   }
  }
  return out;
 }

 /* Station 5 (White Loom): red/orange archaeal brine mats, halophyte glass-reeds, gypsum bladder-warts, mirabilite cushions */
 function whiteloomGuilds(o){
  var W=nz(o.W,99580),R=nz(o.R,2400),u=function(k,q){return KRAND.unit(KRAND.hash(W,k,q,0x4940));};
  var out={mats:[],reeds:[],warts:[],cushions:[]};
  var pools=o.pools||[],camp=o.camp||{x:-9999,z:-9999};
  var inCamp=function(x,z){return Math.hypot(x-camp.x,z-camp.z)<58;};
  var inAnyPool=function(x,z,pad){
   for(var i=0;i<pools.length;i++){if(Math.hypot(x-pools[i].x,z-pools[i].z)<pools[i].r*nz(pad,1.04))return true;}
   return false;
  };
  /* 1. Concentric Danakil brine-pool zonation around all 7 pools */
  for(var pi=0;pi<pools.length;pi++){
   var p=pools[pi],nM=Math.max(24,Math.round(p.r*1.8));
   for(var j=0;j<nM;j++){
    var k=pi*1000+j,a=j/nM*Math.PI*2+u(k,1)*0.22,rr=mix(1.08,1.96,u(k,2)),mx=p.x+Math.cos(a)*p.r*rr,mz=p.z+Math.sin(a)*p.r*rr;
    if(Math.abs(mx)>R||Math.abs(mz)>R||inCamp(mx,mz)||inAnyPool(mx,mz,1.05))continue;
    var my=o.drawnH(mx,mz),mn=o.drawnNorm(mx,mz),mw=o.waterH(mx,mz),above=my-(mw>-1e8?mw:p.level);
    if(suit.brineMat({atm:1.55,mats:o.mats(mx,mz),salt:o.salt(mx,mz),aboveWater:above,slope:Math.hypot(mn[0],mn[2])})<=0)continue;
    out.mats.push({species:'brinemat',item:'brinemat',pool:p.id,p:[mx,my,mz],n:mn,sz:mix(1.35,3.2,u(k,3)),yaw:u(k,4)*Math.PI*2,seed:KRAND.hash(W,k,5,0x4941)});
   }
   /* Mirabilite cushions on the raised halite rim & halophyte glass-reeds on the outer seepage apron */
   var nR=Math.max(18,Math.round(p.r*1.2));
   for(var rj=0;rj<nR;rj++){
    var rk=20000+pi*1000+rj,ra=rj/nR*Math.PI*2+u(rk,1)*0.3;
    /* Mirabilite cushion */
    var cr=mix(1.14,1.82,u(rk,2)),cx=p.x+Math.cos(ra)*p.r*cr,cz=p.z+Math.sin(ra)*p.r*cr;
    if(Math.abs(cx)<=R&&Math.abs(cz)<=R&&!inCamp(cx,cz)&&!inAnyPool(cx,cz,1.08)){
     var cy=o.drawnH(cx,cz),cn=o.drawnNorm(cx,cz);
     if(cy>o.waterH(cx,cz)+0.06){
      out.cushions.push({species:'mirabilitecush',item:'saltrimcush',pool:p.id,p:[cx,cy,cz],n:cn,sz:mix(0.32,0.72,u(rk,3)),yaw:u(rk,4)*Math.PI*2,seed:KRAND.hash(W,rk,5,0x4942)});
     }
    }
    /* Halophyte glass-reed clump on outer seepage apron */
    var gr=mix(1.92,2.75,u(rk,6)),gx=p.x+Math.cos(ra+0.14)*p.r*gr,gz=p.z+Math.sin(ra+0.14)*p.r*gr;
    if(Math.abs(gx)<=R&&Math.abs(gz)<=R&&!inCamp(gx,gz)&&!inAnyPool(gx,gz,1.15)){
     var gy=o.drawnH(gx,gz),gn=o.drawnNorm(gx,gz);
     if(suit.halophyte({atm:1.55,salt:Math.max(0.25,o.salt(gx,gz)),seep:0.45,aboveWater:gy-p.level,slope:Math.hypot(gn[0],gn[2])})>0){
      out.reeds.push({species:'glassreed',item:'glassreed',pool:p.id,p:[gx,gy,gz],n:gn,sz:mix(0.55,1.25,u(rk,7)),count:1+(u(rk,8)<0.55?1:0),yaw:u(rk,9)*Math.PI*2,seed:KRAND.hash(W,rk,10,0x4943)});
     }
    }
   }
  }
  /* 2. Lake Nim shore seepage mats + playa-wide gypsum bladder-warts, mirabilite cushions, and transition glass-reeds */
  for(var sz=-2100,sk=0;sz<=2100;sz+=52,sk++){
   var sx=nz(o.shoreX,-1800)+mix(24,110,u(40000+sk,1));
   if(Math.abs(sx)>R||inCamp(sx,sz)||inAnyPool(sx,sz,1.5))continue;
   var sy=o.drawnH(sx,sz),sn=o.drawnNorm(sx,sz),sw=o.waterH(sx,sz);
   if(sy>Math.max(nz(o.level,240)+0.18,sw+0.15)&&o.salt(sx,sz)>0.45){
    out.mats.push({species:'brinemat',item:'brinemat',pool:'lake-nim',p:[sx,sy,sz],n:sn,sz:mix(1.5,3.4,u(40000+sk,2)),yaw:u(40000+sk,3)*Math.PI*2,seed:KRAND.hash(W,40000+sk,4,0x4944)});
   }
  }
  var cell=48,N=Math.floor(R/cell);
  for(var jz=-N;jz<=N;jz++){
   for(var ix=-N;ix<=N;ix++){
    var hk=KRAND.hash(W,ix,jz,0x4945),uh=function(q){return KRAND.unit(KRAND.hash(hk,q,0x4946));};
    if(uh(1)>0.32)continue;
    var x=(ix+uh(2)-0.5)*cell,z=(jz+uh(3)-0.5)*cell;
    if(Math.abs(x)>R||Math.abs(z)>R||inCamp(x,z)||inAnyPool(x,z,1.85))continue;
    var y=o.drawnH(x,z),n=o.drawnNorm(x,z),w=o.waterH(x,z),sa=o.salt(x,z),sl=Math.hypot(n[0],n[2]);
    if(y<=Math.max(nz(o.level,240)+0.35,w+0.25)||sl>0.28)continue;
    if(sa>0.35){
     if(uh(4)<0.72){
      out.warts.push({species:'bladderwart',item:'saltwart',p:[x,y,z],n:n,sz:mix(0.24,0.52,uh(5)),count:2+Math.floor(uh(6)*3),yaw:uh(7)*Math.PI*2,seed:KRAND.hash(hk,8,0x4947)});
     }else{
      out.cushions.push({species:'mirabilitecush',item:'saltrimcush',p:[x,y,z],n:n,sz:mix(0.3,0.65,uh(5)),yaw:uh(7)*Math.PI*2,seed:KRAND.hash(hk,9,0x4948)});
     }
    }else if(sa>0.06&&y<nz(o.level,240)+8.5&&uh(4)<0.55){
     out.reeds.push({species:'glassreed',item:'glassreed',p:[x,y,z],n:n,sz:mix(0.5,1.1,uh(5)),count:2,yaw:uh(7)*Math.PI*2,seed:KRAND.hash(hk,10,0x4949)});
    }
   }
  }
  return out;
 }

 return{atmAt:atmAt,STATIONS:STATIONS,GUILDS:GUILDS,suit:suit,cableEpiphytes:cableEpiphytes,slotGuilds:slotGuilds,cradleGuilds:cradleGuilds,caelumGuilds:caelumGuilds,whiteloomGuilds:whiteloomGuilds};
})();
