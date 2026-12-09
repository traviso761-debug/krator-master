// ================================================================= XANADU — the caravan stable (the pack glyptodonts' house)
// The Great Caravan's six pack glyptodonts under one roof (LORE.md: the Xanadui's tame pack and draught beast, 3.2 m long,
// 1.52 m across the shell, 1.65 m to its crown, about 2.5 m with the howdah on: core/charactermodels/tools/build_fauna_rigged.py).
// One tall storey of whitewashed rubble on a stone socle, the twig band under a flat earth roof on timber beams and two rows of
// painted columns; a 4 m aisle from the front gate to the back gate (each 3.4 x 3.4 m, a laden beast walks through with its
// howdah on); three stalls of 3.4 x 5 m down each side wall (the catalog's xanadu_trade_glyptodont_stall: the furnishing
// places them), timber screens closing the stall rows' ends, and four corner bays (tack, howdahs, fodder, water); fodder
// stacked on the roof's parapet the Tibetan way, prayer flags at the corners, a trough and a hitching rail by the front gate.
// The walls are upright slabs (not the battered mass: a hollow building's slabs leaning in would part at the corners).
// Seeds 33301-33309.
const XA_STABLE={W:15.2,D:17.4,T:.6,H:5.4,GATE:3.4,GATE_H:3.4,AISLE:4,STALL_W:3.4,STALL_D:5,BAY:3};
function buildXaBeastStable(G,o){reseed(33301+(o.v|0));const S=XA_STABLE,W=S.W,D=S.D,T=S.T,H=S.H,GW=S.GATE+.2,ix=W/2-T,iz=D/2-T;
 const wash=xC(xPick(XPAL.wash)),rub=xC(xPick(XPAL.rubble)),wood=xC(xPick(XPAL.timber)),aged=xC(xPick(XPAL.aged)),trim=xC(xPick(XPAL.trim)),
  thatch=xC(0xc8a858),stone=xC(xPick(XPAL.stone));
 vnReg('Caravan stable',0,0,Math.max(W,D)/2+1,H+1.5);
 // the floor: flags, the gates' thresholds flush with it
 xnPave(0,0,W-2*T,D-2*T,0,stone,1.7,0);
 // the side walls (full length) and the end walls between them, each end cut by its gate (a lintel over it)
 for(const s of[-1,1]){vB('xWashB',s*(W/2-T/2),0,0,T,H,D,0,wash);vB('vStone',s*(W/2-T/2),0,0,T+.1,1.0,D+.1,0,rub);}
 const jw=(W-2*T-GW)/2;
 for(const s of[-1,1])for(const e of[-1,1]){const x=e*(GW/2+jw/2),z=s*(D/2-T/2);
  vB('xWashB',x,0,z,jw,H,T,0,wash);vB('vStone',e*(GW/2+(jw-.05)/2),0,z,jw-.05,1.0,T+.1,0,rub);}
 for(const s of[-1,1]){vB('xWashB',0,S.GATE_H+.2,s*(D/2-T/2),GW,H-S.GATE_H-.2,T,0,wash);
  vnDoor(0,0,s*D/2,s>0?0:Math.PI,S.GATE,S.GATE_H,'vWood',aged,aged,false);}
 // vents high in the side walls over each stall
 for(const s of[-1,1])for(const z of[-S.STALL_W,0,S.STALL_W])vnWin(s*W/2*.999,3.9,z,s*Math.PI/2,.9,.5,'open','xPaint',trim);
 // the roof: beams across on two rows of columns at the aisle's edges, the earth roof over them, the twig band, the parapet
 for(let i=0;i<9;i++){const z=-iz+.45+i*(2*iz-.9)/8;vB('vWood',0,H-.42,z,W-2*T,.3,.28,0,wood);}
 for(const s of[-1,1])vB('vWood',s*(S.AISLE/2+.25),H-.72,0,.32,.3,2*iz,0,wood);
 for(const s of[-1,1])for(const z of[-5.1,-1.7,1.7,5.1])xnCol(s*(S.AISLE/2+.25),0,z,H-.72,.17,0);
 xnFlatRoof(0,H,0,W,D,0,wash,{parapet:.6,band:true,corner:'flag'});
 // the screens closing each stall row at its open end (the stalls draw their own partition on one side only)
 for(const s of[-1,1])vB('vWood',s*(ix-1.78),0,s*S.STALL_W*1.5,3.56,1.5,.1,0,wood);
 // the beasts' fodder stacked on the parapet along both side walls, the Tibetan way
 for(const s of[-1,1])for(let i=0;i<4;i++)xnFodder(s*(W/2-.55),H+.35,-D/2+2.4+i*(D-4.8)/3,2.2,Math.PI/2,thatch);
 // by the front gate: a stone trough and a hitching rail
 vB('vStone',W/2-2.6,0,D/2+1.1,2.4,.6,.8,0,rub);vB('xPaint',W/2-2.6,.52,D/2+1.1,2.1,.06,.55,0,xC(XPAL.water));
 for(const x of[-W/2+1.2,-W/2+4.4])vPst('vPost',x,0,D/2+1.2,.08,1.25,aged);
 beam('vWood',[-W/2+1.2,1.1,D/2+1.2],[-W/2+4.4,1.1,D/2+1.2],.09,.09,aged);}   /* no static folk (the kit's helpers retired them: 72-xa-helpers.js); the stable's grooms come from the life layer */
XA.def({key:'xa_beast_stable',name:'Caravan stable',family:'Trade',tags:{type:['farm','industry'],wealth:'middle',lit:false},w:20,d:23,h:8,fw:15.2,fd:17.4,nv:2,build:buildXaBeastStable});
