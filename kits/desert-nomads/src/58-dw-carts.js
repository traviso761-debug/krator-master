// prefix: dw
// ================================================================= CARTS AND LITTERS (class prop): the desert nomads move by camel, now and then by cart
// No chariots. A two-wheeled cart between shafts (for the wells and the markets, where there is a track), and the hawdaj:
// a canopied litter of bent poles and sadu cloth (the desert's way of carrying a household, grounded on timber skids).
// Draught and pack camels are spawned at runtime via svFaunaSocket('dromedary', ...).
/* a spoked cart wheel standing in the y-z plane (axle along x) at (x, r, z): eight heavy spokes, a broad felloe */
function dwWheel(x,z,r,col){const y=r,c=col||P('woodD');
 ring('wood',x,y,z,r-.06,.06,c,0,0,PI/2,Math.max(16,Math.round(r*28)));ring('iron',x,y,z,r,.022,0x2e2a26,0,0,PI/2,Math.max(16,Math.round(r*28)));
 beam('wood',[x-.14,y,z],[x+.14,y,z],.13,c,true,10);
 for(let i=0;i<8;i++){const a=i/8*TAU;beam('wood',[x,y,z],[x,y+Math.cos(a)*(r-.07),z+Math.sin(a)*(r-.07)],.04,c,true,5);}}
defBuilding({key:'cart-camel',name:'Camel cart',seed:5801,cls:'prop',kind:'cart',w:2.6,d:7.6,h:2.5,budget:60000,front:{x:0,z:3.8,yaw:0},
 tags:{role:'transport'},note:'a two-wheeled cart between long shafts with a draught camel socket: a bed of palm-rib slats, water jars and sacks, a hair-cloth cover over the back',
 build(o){const r=.72,ay=r;for(const s of [-1,1])dwWheel(s*1.0,-1.2,r);beam('wood',[-1.1,ay,-1.2],[1.1,ay,-1.2],.07,P('woodD'),true,8);
  box('wood',0,ay+.08,-1.3,1.7,.08,2.4,P('wood'));
  for(const s of [-1,1]){for(let i=0;i<9;i++)beam('wood',[s*.82,ay+.12,-2.4+i*.28],[s*.86,ay+.62,-2.4+i*.28],.025,P('palm'),true,4);beam('wood',[s*.84,ay+.62,-2.5],[s*.84,ay+.62,-.1],.035,P('woodD'),true,6);}
  for(const s of [-1,1]){beam('wood',[s*.6,ay+.05,-.1],[s*.45,.92,2.4],.06,P('woodD'),true,8);beam('wood',[s*.45,0,2.2],[s*.45,.90,2.2],.045,P('woodD'),true,6);}   // shafts resting on grounded prop legs
  psurf('hair',(u,v)=>{const a=(u-.5)*PI,z=-2.5+v*1.3;return [Math.sin(a)*.86,ay+.62+Math.cos(a)*.55,z];},8,3,P('hair'));
  FURNISH('nomad_water_jars',0,ay+.12,-1.6,0,{setting:'outdoor'});FURNISH('nomad_grain_sacks',0,ay+.12,-.6,PI/2,{setting:'outdoor'});
  svFaunaSocket('dromedary',0,0,3.05,0,{v:1,role:'draught',activity:'WORK'});}});
defBuilding({key:'camel-litter',name:'Camel litter (hawdaj)',seed:5802,cls:'prop',kind:'litter',w:2.6,d:3.6,h:2.2,budget:60000,front:{x:0,z:1.6,yaw:0},
 tags:{role:'transport'},note:'the hawdaj: a canopied litter of bent poles and sadu cloth grounded on timber skids, with a pack camel socket',
 build(o){const y=.10;
  for(const s of [-1,1])box('wood',s*.44,.04,0,.08,.08,1.26,P('woodD'));
  box('wood',0,y+.04,0,1.0,.08,1.2,P('woodD'));
  for(const [x,z] of [[-.48,-.56],[.48,-.56],[-.48,.56],[.48,.56]])pole('wood',[x,y,z],[x*.7,y+1.0,z*.7],.025,P('woodD'),5);
  for(let i=0;i<5;i++){const z=-.56+i*.28;const pts=[];for(let k=0;k<=8;k++){const a=(k/8-.5)*PI;pts.push([Math.sin(a)*.48,y+.55+Math.cos(a)*.55,z]);}cord('wood',pts,.02,P('woodD'));}
  psurf('patSadu',(u,v)=>{const a=(u-.5)*PI*1.05,z=-.6+v*1.2;return [Math.sin(a)*.52,y+.55+Math.cos(a)*.58,z];},10,4,null);
  tkTassels(Array.from({length:9},(_,i)=>{const z=-.6+i*.15;return [.53,y+.5,z];}),.15,0xe8dcc4,.18);
  tkTassels(Array.from({length:9},(_,i)=>{const z=-.6+i*.15;return [-.53,y+.5,z];}),.15,0x8e3a24,.18);
  W(0,y+1.15,0,0,()=>dkFinial(0));
  svFaunaSocket('dromedary',0,0,0,0,{v:2,role:'pack',mount:'hawdaj',activity:'WAIT'});}});
