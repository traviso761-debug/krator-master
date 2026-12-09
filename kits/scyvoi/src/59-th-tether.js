// prefix: th
// ================================================================= TETHERING: the carved tying post, the carved tying boulder, a picket line
// The post and the boulder are catalog furniture (outdoor; kits/catalog krator-master-furniture-scyvoi.js), shown here as
// one-piece defs of class 'furniture' (36-def.js: the piece registers itself through core/furnish). The picket line is a
// feature: two posts, a rope between them, three saddled salamanders tied along it, a trough.
defBuilding({key:'tether-post',name:'Tying post',seed:5901,cls:'furniture',w:1.0,d:1.0,h:2.4,budget:12000,front:{x:0,z:.5,yaw:0},
 tags:{setting:'outdoor'},note:'a carved timber hitching post with iron rings and a salamander-head finial',
 build(o){FURNISH('scyvoi_tying_post',0,0,0,0,{setting:'outdoor'});}});
defBuilding({key:'tether-boulder',name:'Carved tying boulder',seed:5902,cls:'furniture',w:1.8,d:1.6,h:1.3,budget:12000,front:{x:0,z:.8,yaw:0},
 tags:{setting:'outdoor'},note:'a boulder carved with spirals and set with an iron tethering ring',
 build(o){FURNISH('scyvoi_tying_boulder',0,0,0,0,{setting:'outdoor'});}});
defBuilding({key:'tether-line',name:'Picket line',seed:5903,cls:'feature',kind:'picket line',w:11,d:7,h:2.6,budget:140000,front:{x:0,z:3.5,yaw:0},
 tags:{role:'tethering'},note:'a picket line between two carved posts: three salamanders tied, a trough',
 build(o){const L=8.6;for(const s of [-1,1])FURNISH('scyvoi_tying_post',s*L/2,0,-2.2,0,{setting:'outdoor'});
  sagRope('rope',[-L/2,1.55,-2.2],[L/2,1.55,-2.2],.25,.022,0xa88a5a,12);
  for(let i=0;i<3;i++){const x=-2.9+i*2.9;svFaunaSocket('salamander',x,0,.2,PI+(i-1)*.12,{v:i%2,role:'riding',activity:'WAIT'});
   sagRope('hide',[x+(i-1)*.1,1.55-.25*Math.sin(PI*(x+L/2)/L)*.98,-2.2],[x,0.02,-1.8],.15,.012,0x3a2010,4);}
  FURNISH('scyvoi_trade_trough',0,0,2.6,0,{setting:'outdoor'});}});
/* a ring of wattle hurdles of radius R with a gate gap at +z (gate: its share of a hurdle), the gate swung open */
function thWattle(R,n,gate,hgt){hgt=hgt||1.15;for(let i=0;i<n;i++){const a0=i/n*TAU,a1=(i+1)/n*TAU,am=(a0+a1)/2;if(tkNearDoor(am,gate*.5))continue;
  const p0=[Math.cos(a0)*R,Math.sin(a0)*R],p1=[Math.cos(a1)*R,Math.sin(a1)*R],L=Math.hypot(p1[0]-p0[0],p1[1]-p0[1]);
  W((p0[0]+p1[0])/2,0,(p0[1]+p1[1])/2,Math.atan2(p1[0]-p0[0],p1[1]-p0[1])-PI/2,()=>{
   for(const x of [-L/2+.05,0,L/2-.05])pole('wood',[x,0,0],[x,hgt,0],.04,P('woodD'),6);
   for(let k=0;k<Math.round(hgt/.17);k++){const y=.15+k*.17;for(let q=0;q<3;q++){const xa=-L/2+q*L/3,xb=xa+L/3;beam('wood',[xa,y+(q%2?.03:-.03),(k%2?.03:-.03)],[xb,y+(q%2?-.03:.03),(k%2?-.03:.03)],.026,P('wood'),true,5);}}});}
 const gw=gate*R*.5;for(const s of [-1,1])pole('wood',[s*gw,0,R],[s*gw,hgt+.2,R],.07,P('woodD'),7);
 W(-gw,0,R,.9,()=>{for(const y of [.3,.75,hgt-.05])beam('wood',[0,y,0],[gw*1.9,y,0],.04,P('wood'),true,6);beam('wood',[0,.3,0],[gw*1.9,hgt-.05,0],.035,P('wood'),true,5);});}
defBuilding({key:'goat-fold',name:'Goat fold',seed:5606,cls:'feature',kind:'goat fold',w:10,d:10,h:1.4,budget:120000,front:{x:0,z:4.6,yaw:0},
 tags:{role:'herding'},note:'the flock penned for the night or for milking: wattle hurdles, a gate, a trough',
 build(o){thWattle(4.4,18,.55,1.15);
  FURNISH('scyvoi_trade_trough',-1.6,0,-2.6,.4,{setting:'outdoor'});FURNISH('scyvoi_trade_hayrack',2.2,0,-3.4,-.5,{setting:'outdoor'});
  const spots=[[0,0,.2],[1.4,.8,2.4],[-1.5,1.2,-.6],[2.2,-1.4,3.6],[-2.4,-1.3,1.1],[.6,-2.2,-2.6],[-.8,2.6,2.9],[1.9,2.1,-1.2],[-2.8,.3,.6]];
  spots.forEach(([x,z,ry],i)=>svFaunaSocket('goat',x,0,z,ry,{v:i===0?0:(i===3||i===6)?2:i%3===1?3:1,seed:i,mode:i%3===2?'idle':'graze'}));}});
defBuilding({key:'bison-pen',name:'Bison and cattle pen',seed:5609,cls:'feature',kind:'cattle fold',w:17,d:17,h:1.7,budget:240000,front:{x:0,z:7.6,yaw:0},
 tags:{role:'herding'},note:'the great herd penned for the night: a wide ring of high wattle hurdles, troughs and a hay rack',
 build(o){thWattle(7.4,26,.38,1.45);
  FURNISH('scyvoi_trade_trough',-2.6,0,-5.0,.4,{setting:'outdoor'});FURNISH('scyvoi_trade_trough',2.6,0,-5.0,-.4,{setting:'outdoor'});FURNISH('scyvoi_trade_hayrack',4.6,0,-3.6,-.8,{setting:'outdoor'});
  [[0,0,.3,'bison',0],[-3.2,1.4,2.2,'bison',1],[2.8,2.2,-1.0,'bison',2],[-1.2,-3.0,1.4,'cattle',1],[3.4,-1.6,3.0,'cattle',2],[-4.0,-1.2,-.6,'bison',1]].forEach(([x,z,ry,sp,v],i)=>svFaunaSocket(sp,x,0,z,ry,{v,seed:i,mode:i%3===2?'idle':'graze'}));}});
