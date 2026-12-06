// prefix: res
// ================================================================= THE MINED GOODS' NODES (1): lodestone natural sources
// Sculpted natural magnetite formations on rock.magnetite, ground.sand.magnetite, ground.glass.trinitite and metal.iron.pitted:
//   v=0  Lightning-struck magnetite tor crest scarred by a branched glassy fulgurite tube, bristling with magnetic iron-sand tufts
//   v=1  Wind-rippled glittering black titanomagnetite heavy-mineral sand bar with magnetized boulders bearded in iron filings
RES_LOOK.lodestone={vein:[0x1c1c20,0x26262a,0x302e2e],lump:0x16161a,pile:0x3a3634,glass:0xd4c298};
function resLodestone(S,rich,v){
 const L=RES_LOOK.lodestone,mk=resK('magnetite','stone'),sk=resK('magsand','sand'),gk=resK('trinitite','stone'),ik=resK('ironm','iron');
 if(v===1){
  /* Wind-rippled black titanomagnetite sand bar with magnetized boulders & iron-filing plumes */
  resApron(sk,0,0,.74*S,.64*S,.068*S,resC(sk,0x242428));
  const nr=4+rich*2;
  for(let i=0;i<nr;i++){
   const z=(i/(nr-1)-.5)*.68*S;
   resStrataLedge(sk,0,.015*S,z,S*(.96-Math.abs(i-(nr-1)*.5)*.14),(.055+.015*rich)*S,.18*S,resC(sk,L.vein[i%3]),{cleave:0,strata:.4,gnarl:.16});
  }
  const nb=2+rich*2;
  for(let i=0;i<nb;i++){
   const a=i/nb*TAU+rr(-.3,.3),r=i===0?0:rr(.2,.44)*S,rad=(i===0?.24:.15)*S,bh=rad*rr(.75,.95);
   const bx=Math.cos(a)*r,bz=Math.sin(a)*r;
   resTor(mk,bx,.02*S,bz,rad,bh,rad*.88,resC(mk,L.vein[i%3]),{det:2,cleave:1,sheet:.4,gnarl:.18});
   resCrystalCluster(ik,bx,.02*S+bh*.72,bz,6+rich*4,(.048+.014*rich)*S,[resC(ik,0x32302e)],{sides:4,spread:.88,tipFrac:.55});
  }
  return;
 }
 /* v=0: Rounded lightning-struck magnetite tors with branched glassy fulgurite & bristling magnetic filings */
 resApron(sk,0,0,.68*S,.58*S,.048*S,resC(sk,L.pile));
 const nb=3+rich*2,ang=rr(0,TAU);let bigH=.28*S,bigR=.28*S;
 for(let i=0;i<nb;i++){
  const a=ang+i/nb*TAU*.84+rr(-.2,.2),r=i===0?0:rr(.24,.48)*S;
  const rx=(i===0?.3:.16+rr(0,.07))*S,ry=rx*rr(.72,.92)*(1+rich*.12),rz=rx*rr(.8,.96);
  const bx=Math.cos(a)*r,bz=Math.sin(a)*r;
  resTor(mk,bx,0,bz,rx,ry,rz,resC(mk,L.vein[i%3]),{det:2,cleave:2,sheet:.5,gnarl:.2,ry:rr(0,TAU)});
  if(i===0){bigH=ry;bigR=rx;}
  const nt=2+rich*2;
  for(let t=0;t<nt;t++){
   const ta=rr(0,TAU),tr=rr(.15,.55);
   resCrystalCluster(ik,bx+Math.cos(ta)*rx*tr,ry*(.68+.24*(1-tr)),bz+Math.sin(ta)*rz*tr,5+rich*3,(.04+.012*rich)*S,[resC(ik,0x363230)],{sides:4,spread:.82,tipFrac:.5});
  }
 }
 /* Branched fused-silica fulgurite lightning scar across the summit boulder */
 for(let b=0;b<2+rich;b++){
  const ba=b*2.1+rr(-.25,.25);
  tube(gk,t=>[Math.cos(ba+t*.6)*t*bigR*.82,bigH*(.96-t*.52),Math.sin(ba+t*.6)*t*bigR*.82],
   t=>[(.024-.01*t)*S,(.018-.008*t)*S],6,6,resC(gk,L.glass),{caps:true});
 }
 resTalus(mk,S,4+rich*5,[resC(mk,L.lump),resC(ik,L.pile)],{round:true,rMin:.38,rMax:.7});
}
{const node0=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade];if(kind==='lodestone')return resLodestone(G.size,G.rank,resVarOf(kind,o));return node0(kind,grade,o);};}
Object.assign(RES_NAME,{lodestone:'Lodestone'});Object.assign(RES_H,{lodestone:.48});
defBuilding({key:'node-lodestone-low',seed:6710,...resNodeDef('lodestone','low')});
defBuilding({key:'node-lodestone-medium',seed:6711,...resNodeDef('lodestone','medium')});
defBuilding({key:'node-lodestone-high',seed:6712,...resNodeDef('lodestone','high')});
