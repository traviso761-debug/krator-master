// Hub 02's and the Ancient Mines' presets, DERIVED from HB_SITE (src/8aq-hub01.js; slots 2 and 3, the builder's
// opt.key): the pit, the arms, the portal and the nodes are read from the builder. Heights are on the datum (Y0).
BUDGET.type.hub02='mega';BUDGET.type.mines='mega';
// the sites draw their own ground, with pits in it: the kit's flat plane would lid them over
groundM.visible=false;
scene.fog.density=.00012;
const HB_A=HB_SITE[2],HB_M=HB_SITE[3];
const HB_D=Math.PI/180;
const HB_P=(S,r,th,y)=>[S.x+r*Math.cos(th),S.Y0+y,S.z+r*Math.sin(th)];
const HB_O=(S,r,th,o,y)=>[S.x+r*Math.cos(th)-o*Math.sin(th),S.Y0+y,S.z+r*Math.sin(th)+o*Math.cos(th)];
const HB_HERO=S=>HB_P(S,1650,-125*HB_D,640).concat([S.x+60,S.Y0-40,S.z+40]);
const HB_N=(S,k,r,y,ty)=>{const N=S.NODES&&S.NODES[k];if(!N)return HB_HERO(S);const th=Math.atan2(N.z,N.x),R=Math.hypot(N.x,N.z);
 return HB_O(S,R-(r||170),th,40,y||70).concat(HB_P(S,R+60,th,ty||0));};
const HB_NY=(S,k)=>{const N=S.NODES&&S.NODES[k];if(!N||!N.works.length)return HB_HERO(S);const R=Math.hypot(N.x,N.z);
 const wx=N.works.reduce((s,w)=>s+w.x,0)/N.works.length,wz=N.works.reduce((s,w)=>s+w.z,0)/N.works.length;
 return [S.x+N.x-N.x/R*14,S.Y0+3.2,S.z+N.z-N.z/R*14,S.x+wx,S.Y0+8,S.z+wz];};
const VIEWS={
 'Hub 02':                HB_HERO(HB_A),
 // THE BROKEN TOWER from the rim: the stub at 150 m, the fallen setbacks lying across the benches
 'The broken tower':      HB_P(HB_A,470,160*HB_D,70).concat([HB_A.x,HB_A.Y0-60,HB_A.z]),
 'Into the pit':          HB_P(HB_A,412,12*HB_D,70).concat(HB_P(HB_A,40,200*HB_D,-200)),
 // THE STUB, close: open to the sky, the cut ends of the walls, the rubble inside
 'The stub':              HB_P(HB_A,190,140*HB_D,250).concat([HB_A.x,HB_A.Y0+140,HB_A.z]),
 'The fallen bridges':    HB_P(HB_A,470,HB_A.BRA[2]+.75,60).concat(HB_P(HB_A,240,HB_A.BRA[2],-150)),
 'The benches':           HB_P(HB_A,138,250*HB_D,-236).concat(HB_P(HB_A,420,320*HB_D,-20)),
 'The conveyor gallery':  HB_O(HB_A,640,HB_A.AR.gal,-70,10).concat(HB_P(HB_A,1500,HB_A.AR.gal,40)),
 'The concentrator':      HB_O(HB_A,1430,HB_A.AR.gal,-230,90).concat(HB_P(HB_A,1620,HB_A.AR.gal,18)),
 'The tank farm':         HB_P(HB_A,1230,HB_A.AR.pipe-.16,60).concat(HB_P(HB_A,1450,HB_A.AR.pipe,10)),
 'The domes':             HB_P(HB_A,1330,HB_A.AR.trench-.14,60).concat(HB_P(HB_A,1570,HB_A.AR.trench,18)),
 // THE APRON at a person's height: the charred hulls toppled before the open hangars
 'The hangars':           HB_O(HB_A,928,HB_A.AR.hangar,-30,2.4).concat(HB_O(HB_A,962,HB_A.AR.hangar,-4,1.6)),
 'The portal':            HB_O(HB_A,HB_A.PORT-110,HB_A.AR.portal,-6,5).concat(HB_O(HB_A,HB_A.PORT,HB_A.AR.portal,0,10)),
 'Node A':                HB_N(HB_A,0),
 'In a node':             HB_NY(HB_A,2),
 'Hub 02 from above':     [HB_A.x,HB_A.Y0+2700,HB_A.z+300,HB_A.x,HB_A.Y0,HB_A.z],
 'Hub 02 by night':       HB_HERO(HB_A).concat([1]),
 'The Ancient Mines':     HB_HERO(HB_M),
 // THE DROWNED PIT from the rim: the benches going down to black water, the headframes round the edge
 'The drowned pit':       HB_P(HB_M,470,20*HB_D,60).concat(HB_P(HB_M,60,210*HB_D,-232)),
 // THE HEADFRAMES along the rim: one standing, the next fallen into the pit
 'The headframes':        HB_P(HB_M,520,60*HB_D,26).concat(HB_P(HB_M,440,100*HB_D,20)),
 'The water':             HB_P(HB_M,120,120*HB_D,-218).concat(HB_P(HB_M,40,300*HB_D,-231)),
 'The Mines concentrator': HB_O(HB_M,1430,HB_M.AR.gal,-230,90).concat(HB_P(HB_M,1620,HB_M.AR.gal,18)),
 'The Mines portal':      HB_O(HB_M,HB_M.PORT-110,HB_M.AR.portal,-6,5).concat(HB_O(HB_M,HB_M.PORT,HB_M.AR.portal,0,10)),
 'The shafts and the dump': HB_P(HB_M,560,HB_M.AR.mine+.45,90).concat(HB_P(HB_M,1000,-142*HB_D,25)),
 'A Mines node':          HB_N(HB_M,1),
 'The Mines from above':  [HB_M.x,HB_M.Y0+2700,HB_M.z+300,HB_M.x,HB_M.Y0,HB_M.z],
 'Both, from the ridge':  [0,HB_A.Y0+1900,-3400,0,HB_A.Y0,0],
};
