// Hub 01's presets, DERIVED from HB_SITE (src/8aq-hub01.js): both builders have run by now, so the pit, the
// bridges, the arms, the portal and the hangars are read from the builder. Heights are on the site's datum (Y0).
BUDGET.type.hub01='mega';
// the site draws its own ground, with a pit in it: the kit's flat plane would lid the pit over
groundM.visible=false;
// 4.4 km up the air is thin and clear: half the kit's haze (setNight swings the fog's colour, not its density)
scene.fog.density=.00012;
const HB_A=HB_SITE[0],HB_B=HB_SITE[1];
const HB_D=Math.PI/180;
// a point at radius r, azimuth th (from +x toward +z, i.e. south), height y above the datum, on site S
const HB_P=(S,r,th,y)=>[S.x+r*Math.cos(th),S.Y0+y,S.z+r*Math.sin(th)];
const HB_O=(S,r,th,o,y)=>[S.x+r*Math.cos(th)-o*Math.sin(th),S.Y0+y,S.z+r*Math.sin(th)+o*Math.cos(th)];
// THE HERO: from the hillside north-west of the pit, 620 m up, the way the owner's second reference looks down on
// its ring: the pit, the tower standing out of it, the collar, and the arms going off into the valley.
const HB_HERO=S=>HB_P(S,1650,-125*HB_D,640).concat([S.x+60,S.Y0-40,S.z+40]);
// A ROBOT HAMLET (8aq7, 8aq8): from 70 m up on the pit's side of node k, looking out across its yard to its works
const HB_N=(S,k,r,y,ty)=>{const N=S.NODES&&S.NODES[k];if(!N)return HB_HERO(S);const th=Math.atan2(N.z,N.x),R=Math.hypot(N.x,N.z);
 return HB_O(S,R-(r||170),th,40,y||70).concat(HB_P(S,R+60,th,ty||0));};
// standing in node k's yard, a robot's height, looking out to its works
const HB_NY=(S,k)=>{const N=S.NODES&&S.NODES[k];if(!N||!N.works.length)return HB_HERO(S);const R=Math.hypot(N.x,N.z);
 const wx=N.works.reduce((s,w)=>s+w.x,0)/N.works.length,wz=N.works.reduce((s,w)=>s+w.z,0)/N.works.length;
 return [S.x+N.x-N.x/R*14,S.Y0+3.2,S.z+N.z-N.z/R*14,S.x+wx,S.Y0+8,S.z+wz];};
const VIEWS={
 'Hub 01':                HB_HERO(HB_A),
 // INTO THE PIT: from the collar's roof by a gatehouse, down past the bridges to the tower's foot
 'Into the pit':          HB_P(HB_A,412,12*HB_D,70).concat(HB_P(HB_A,40,200*HB_D,-200)),
 // THE TOWER from the middle of a bridge, looking up the setbacks to the stacks and the mast
 'The tower':             HB_P(HB_A,300,HB_A.BRA[3]+.035,16).concat([HB_A.x,HB_A.Y0+300,HB_A.z]),
 // THE BENCHES from the pit floor: the terraces and the spiral road climbing out
 'The benches':           HB_P(HB_A,138,250*HB_D,-236).concat(HB_P(HB_A,420,320*HB_D,-20)),
 // THE SPIRAL ROAD on a ledge, looking along the next ramp down
 'The spiral road':       (function(S){const R=S.RAMPS[3];return HB_P(S,S.RB[R.k]+20,R.a0+.18,S.RB[R.k]-S.RB[R.k]+(-S.DP+(R.k+1)*S.BH)+3)
                            .concat(HB_P(S,S.RB[R.k],R.a0-.35,-S.DP+R.k*S.BH+6));})(HB_A),
 'The conveyor gallery':  HB_O(HB_A,640,HB_A.AR.gal,-70,10).concat(HB_P(HB_A,1500,HB_A.AR.gal,40)),
 'The concentrator':      HB_O(HB_A,1430,HB_A.AR.gal,-230,90).concat(HB_P(HB_A,1620,HB_A.AR.gal,18)),
 'The tank farm':         HB_P(HB_A,1230,HB_A.AR.pipe-.16,60).concat(HB_P(HB_A,1450,HB_A.AR.pipe,10)),
 'The trench':            HB_O(HB_A,720,HB_A.AR.trench,6,-22).concat(HB_O(HB_A,1300,HB_A.AR.trench,0,-12)),
 'The domes':             HB_P(HB_A,1330,HB_A.AR.trench-.14,60).concat(HB_P(HB_A,1570,HB_A.AR.trench,18)),
 'The portal':            HB_P(HB_A,HB_A.PORT-420,HB_A.AR.portal-.03,22).concat(HB_P(HB_A,HB_A.PORT,HB_A.AR.portal,20)),
 'The hangars':           HB_P(HB_A,860,HB_A.AR.hangar-.2,34).concat(HB_P(HB_A,1060,HB_A.AR.hangar,10)),
 'The mine':              HB_P(HB_A,560,HB_A.AR.mine+.45,90).concat(HB_P(HB_A,1000,-142*HB_D,25)),
 'Node A':                HB_N(HB_A,0),
 'Node B':                HB_N(HB_A,1),
 'Node C':                HB_N(HB_A,2),
 // a yard at a robot's height: haulers on the lanes, the docks, the relay mast's eye
 'In a node':             HB_NY(HB_A,2),
 'From above':            [HB_A.x,HB_A.Y0+2700,HB_A.z+300,HB_A.x,HB_A.Y0,HB_A.z],
 'By night':              HB_HERO(HB_A).concat([1]),
 'Hub 01 now':            HB_HERO(HB_B),
 'The pit now':           HB_P(HB_B,412,12*HB_D,70).concat(HB_P(HB_B,40,200*HB_D,-200)),
 // THE FALLEN BRIDGE: across the pit from the rim, the stubs and the span lying on the benches
 'The fallen bridge':     HB_P(HB_B,470,HB_B.BRA[2]+.75,60).concat(HB_P(HB_B,240,HB_B.BRA[2],-150)),
 // THE BROKEN CROWN, close: the open top, the mast down across the setback, the cold light inside
 'The broken crown':      HB_P(HB_B,260,150*HB_D,520).concat([HB_B.x,HB_B.Y0+430,HB_B.z]),
 // THE APRON at a person's height: the rows of white hulls before the hangar doors
 'The hangars now':       HB_O(HB_B,928,HB_B.AR.hangar,-30,2.4).concat(HB_O(HB_B,962,HB_B.AR.hangar,-4,1.6)),
 'The portal now':        HB_O(HB_B,HB_B.PORT-70,HB_B.AR.portal,-5,4).concat(HB_O(HB_B,HB_B.PORT,HB_B.AR.portal,0,6)),
 'The trench now':        HB_O(HB_B,720,HB_B.AR.trench,6,-22).concat(HB_O(HB_B,1300,HB_B.AR.trench,0,-12)),
 'Node A now':            HB_N(HB_B,0),
 'In a node now':         HB_NY(HB_B,2),
 'Ruin by night':         HB_P(HB_B,600,40*HB_D,160).concat([HB_B.x,HB_B.Y0-120,HB_B.z,1]),
 'Ruin from above':       [HB_B.x,HB_B.Y0+2700,HB_B.z+300,HB_B.x,HB_B.Y0,HB_B.z],
};
