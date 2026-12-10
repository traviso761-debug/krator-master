/* ================================================================= IZIZ VERNACULAR: the desert tier, its fixed pieces (88v)
   [draw]. PLAN-DESERT.md section 7, "Fixed pieces", 3 and 4 (D3): the two pieces the modular houses (88s-88u) do not make, on
   the tier's own materials (88t) and the Vernacular's helpers (69c, the hollow bodies of 69e, whose doors are cut by vnDoor).
   1 and 2 of that list, the merchant tower and the domed shrines, were built on main on 2026-12-07 as the Vernacular's own
   (src/72-vern-civic.js: vern_merchant_tower, vern_shrine, vern_shrine_small); the desert sheet shows them beside these.
     vern_desert_post   an Izani road post on the desert trade roads: a walled square of red-sandstone rubble with corner
                        towers, a gate with its toll room, travellers' vaulted rooms, caravan stalls along the back wall and a
                        domed cistern with two wind-catchers in the yard (34 x 34 m)
     vern_well_house    Kolli's kind: a domed cistern over a qanat's outlet, its stair down to the water, the channel out to a
                        trough, a wind-catcher, the shaft mounds of the qanat behind and the keeper's cell (14 x 18 m)
   Read by the desert page only (build.py --desert). */

function izdFixedColors(){
 return{
  rubble:vC(vPick([0xb4654a,0xa85c44,0xbc6e50])),brick:vC(vPick([0xc49470,0xb88a66])),mud:vC(vPick([0xc8a27a,0xbf9870])),
  ochre:vC(vPick([0xd0632a,0xc85a24])),wood:vC(vPick([0xb08a60,0xa07c56])),reed:vC(0xb8a070),palm:vC(0x8a7a4a),
  pave:vC(0xa88a6a),dark:vC(0x2a2420),water:vC(0x2f5a5a),cloth:vC(0xd8702e)};
}

/* a merlon row (the Izani step) along a wall's top: from (x0,z0) to (x1,z1) at height y, t thick */
function izdMerlons(x0,z0,x1,z1,y,t,item,c){
 const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.floor(L/1.1)),alongX=Math.abs(x1-x0)>Math.abs(z1-z0);
 for(let i=0;i<n;i++){const u=(i+.5)/n,x=x0+(x1-x0)*u,z=z0+(z1-z0)*u;
  vB(item,x,y,z,alongX?.5:t,.3,alongX?t:.5,0,c);vB(item,x,y+.3,z,alongX?.26:t*.8,.24,alongX?t*.8:.26,0,c);}
}

/* a flat-roofed hollow room: body, roof slab, parapet with merlons; returns the roof's top */
function izdFlatRoom(item,x,z,w,h,d,c,t,roofC){
 vnBody(item,x,0,z,w,h,d,0,c,{t,floor:'dzBMud',floorC:roofC});
 vB('dzBMud',x,h-.05,z,w,.3,d,0,roofC);
 const y=h+.25;
 for(const s of[-1,1]){vB(item,x,y,z+s*(d/2-.14),w,.45,.28,0,c);vB(item,x+s*(w/2-.14),y,z,.28,.45,d-.56,0,c);}
 izdMerlons(x-w/2,z+d/2-.14,x+w/2,z+d/2-.14,y+.45,.28,item,c);izdMerlons(x-w/2,z-d/2+.14,x+w/2,z-d/2+.14,y+.45,.28,item,c);
 return y+.45;
}

/* a vaulted hollow room, its vault running along z */
function izdVaultRoom(item,vault,vend,x,z,w,h,d,c,t,roofC){
 vnBody(item,x,0,z,w,h,d,0,c,{t,floor:'dzBMud',floorC:roofC});
 const rise=Math.round(Math.min(w*.32,1.4)*100)/100;
 kput(vault,[x,h,z],null,[w/2,rise,d],roofC);
 for(const s of[-1,1])kput(vend,[x,h,z+s*d/2],null,[w/2,rise,1],c);
 return h+rise;
}

/* a wind-catcher: a square shaft, dark slots on each face, a capping slab */
function izdBadgir(item,x,y,z,s,h,c){
 vB(item,x,y,z,s,h,s,0,c);
 for(const ry of[0,Math.PI/2,Math.PI,-Math.PI/2])for(let i=0;i<2;i++){const q=loc(x,z,-s/4+i*s/2,s/2+.01,ry);vnOpening(q[0],y+h-1.6,q[1],ry,.2,1.2,'shut',vC(0xb08a60));}   /* louvres */
 vB(item,x,y+h,z,s+.24,.2,s+.24,0,c);
}

/* ---------------------------------------------------------------- the road post */
function buildVernDesertPost(G,o){reseed(8811+(o.v|0));
 const C=izdFixedColors(),S=30,T=.9,HW=5.2,TW=4.4,TH=7.4;
 vnReg('Izani road post',0,0,S*.75,TH+3,{type:['civic','inn','infrastructure'],wealth:'civic',lit:false,role:'road-post',job:'trading'});
 /* the yard */
 vB('dzBMud',0,0,0,S-T,.06,S-T,0,C.pave);
 /* the curtain walls between the towers (the front split for the gate) */
 const run=S-TW,gap=4.2;
 for(const s of[-1,1]){vB('dzBSand',s*S/2,0,0,T,HW,run,0,C.rubble);izdMerlons(s*S/2,-run/2,s*S/2,run/2,HW,T,'dzBSand',C.rubble);}
 vB('dzBSand',0,0,-S/2,run,HW,T,0,C.rubble);izdMerlons(-run/2,-S/2,run/2,-S/2,HW,T,'dzBSand',C.rubble);
 const fl=(run-gap)/2-2.2;   /* each front run, short of the gate's piers */
 for(const s of[-1,1]){const cx=s*(gap/2+2.2+fl/2);vB('dzBSand',cx,0,S/2,fl,HW,T,0,C.rubble);izdMerlons(cx-fl/2,S/2,cx+fl/2,S/2,HW,T,'dzBSand',C.rubble);}
 /* the corner towers: hollow, a door on the yard face, arrow slits out */
 for(const sx of[-1,1])for(const sz of[-1,1]){const x=sx*S/2,z=sz*S/2;
  izdFlatRoom('dzBSand',x,z,TW,TH,TW,C.rubble,.6,C.mud);
  vnDoor(x-sx*.6,0,z-sz*TW/2,sz>0?Math.PI:0,1.0,2.0,'dzBAshlar',C.rubble,C.wood);
  for(const ry of[sx>0?Math.PI/2:-Math.PI/2])for(const yy of[2.4,5.0]){const q=loc(x,z,0,TW/2+.01,ry);vnOpening(q[0],yy,q[1],ry,.16,.9,'shut',C.wood);}   /* the slits' shutters */
  {const q=loc(x,z,0,TW/2+.01,sz>0?0:Math.PI);vnOpening(q[0],5.0,q[1],sz>0?0:Math.PI,.16,.9,'shut',C.wood);}}
 /* the gate: two tall piers, the arch block over the way, the leaves swung open, the orange band and the banner */
 for(const s of[-1,1])vB('dzBAshlar',s*(gap/2+1.1),0,S/2,2.2,6.6,T+.5,0,C.rubble);
 vB('dzBAshlar',0,4.3,S/2,gap,2.3,T+.5,0,C.rubble);
 vB('dzBOchre',0,5.2,S/2+.3,gap+4.4,.34,.06,0,C.ochre);
 izdMerlons(-gap/2-2.2,S/2,gap/2+2.2,S/2,6.6,T+.5,'dzBAshlar',C.rubble);
 for(const s of[-1,1])kput('vWood',[s*(gap/2-.05),2.05,S/2-.4-gap*.22],qEuler(0,s*1.25,0),[gap/2-.1,4.1,.12],C.wood);
 vnBannerPole(gap/2+2.6,0,S/2+.9,0,7.2,C.cloth);
 /* the toll room, west of the gate inside the wall: its door onto the gate's way */
 const tx=-(gap/2+2.6+.1),tz=S/2-T/2-2.1;
 izdFlatRoom('dzBSand',tx-1.0,tz,4.6,3.4,3.8,C.rubble,.5,C.mud);
 vnDoor(tx+1.3,0,tz,Math.PI/2,1.0,2.0,'dzBAshlar',C.rubble,C.wood);
 vnWin(tx-1.0,1.3,tz-1.9,Math.PI,.7,.8,'shut','dzBPalmwood',C.wood);
 vB('dzBPalmwood',tx+1.8,.9,tz-.4,.5,.12,1.6,0,C.wood);   /* the toll board at the door */
 /* the travellers' rooms along the west wall: vaulted, their doors on the yard */
 for(let i=0;i<3;i++){const z=-8.8+i*5.0,x=-S/2+T/2+2.15;
  izdVaultRoom('dzBBrick','dzVBrick','dzEBrick',x,z,4.3,3.2,4.6,C.brick,.45,C.mud);
  vnDoor(x+2.15,0,z,Math.PI/2,.95,1.95,'dzBMud',C.brick,C.wood);}
 /* the caravan stalls along the back wall: palm posts, a reed roof on palm beams, troughs and tethers */
 const bays=4,bw=4.4,bz=-S/2+T/2+2.2;   /* four bays: a fifth stood in the first travellers' room (the as-built probe) */
 for(let i=0;i<=bays;i++){const x=-bays*bw/2+i*bw;vPst('dzPPalmwood',x,0,bz+2.1,.12,3.2,C.wood);}
 vB('dzBReed',0,3.1,bz,bays*bw+.4,.16,4.6,0,C.reed);
 for(let i=0;i<4;i++)vB('dzBPalmwood',-bays*bw/2+bays*bw*(i+.5)/4,3.0,bz,.14,.12,4.4,0,C.wood);
 for(let i=0;i<bays;i++){const x=-bays*bw/2+(i+.5)*bw;vB('dzBMud',x,0,bz-1.4,2.4,.6,.7,0,C.mud);vB('dzBGach',x,.5,bz-1.4,2.1,.11,.45,0,C.water);}   /* the troughs' water */
 /* the cistern in the yard: a drum, the dome, the portal to its stair, two wind-catchers */
 const cz=2.0,r=3.2;
 kput('dzRBrick',[0,0,cz],null,[r,1.5,r],C.brick);
 kput('dzDBrick',[0,1.5,cz],null,[r,r*.78,r],C.brick);
 vBall('vFinial',0,1.5+r*.78+.1,cz,.16);
 vB('dzBBrick',0,0,cz+r+.3,1.8,2.6,1.4,0,C.brick);vnOpening(0,0,cz+r+1.0,0,1.0,1.9,'door',C.wood);
 vB('dzBOchre',0,2.6,cz+r+.3,2.0,.2,1.6,0,C.ochre);
 for(const s of[-1,1])izdBadgir('dzBBrick',s*(r+1.0),0,cz-1.2,1.4,6.0,C.brick);
 vB('dzBMud',3.6,0,cz+4.2,1.6,.7,.6,0,C.mud);vB('dzBGach',3.6,.6,cz+4.2,1.3,.11,.35,0,C.water);   /* a trough by the stair */
 vnSacks(-5.5,.06,-2,4);vnCrate(-6.4,.06,-.2,.9,0);
}

/* ---------------------------------------------------------------- the well house over a qanat */
function buildVernWellHouse(G,o){reseed(8821+(o.v|0));
 const C=izdFixedColors(),r=3.4,cx=0,cz=-1.5;
 vnReg('Izani well house',0,0,9,9,{type:['civic','infrastructure'],wealth:'civic',lit:false,role:'well-house',job:'trading'});
 /* the court before it */
 vB('dzBMud',0,0,1.0,12,.06,15,0,C.pave);
 /* the cistern: a square plinth, the drum and the dome, the finial */
 vB('dzBBrick',cx,0,cz,2*r+.8,1.0,2*r+.8,0,C.brick);
 kput('dzRBrick',[cx,1.0,cz],null,[r,1.2,r],C.brick);
 kput('dzDBrick',[cx,2.2,cz],null,[r,r*.82,r],C.brick);
 vBall('vFinial',cx,2.2+r*.82+.12,cz,.18);
 /* the portal (a pishtaq) and the stair going down to the water: steps into a dark well */
 const pz=cz+r+.4;
 vB('dzBAshlar',cx,0,pz+.3,3.6,4.6,1.0,0,C.rubble);
 vnOpening(cx,0,pz+.8,0,1.8,3.3,'door',C.wood);
 vB('dzBOchre',cx,3.6,pz+.82,2.6,.24,.04,0,C.ochre);
 izdMerlons(cx-1.8,pz+.3,cx+1.8,pz+.3,4.6,1.0,'dzBAshlar',C.rubble);
 for(let k=0;k<4;k++)vB('dzBAshlar',cx,-.02-k*.18+.02,pz+1.2+k*.32,1.8,.12,.32,0,C.rubble);
 /* the wind-catcher that cools the water */
 izdBadgir('dzBBrick',cx+r+.2,0,cz-r+.6,1.6,6.8,C.brick);
 /* the channel out of the qanat, under the court, to the trough */
 vB('dzBGach',cx+2.4,0,3.4,.9,.12,6.0,0,C.mud);vB('dzBGach',cx+2.4,.1,3.4,.6,.03,6.0,0,C.water);
 vB('dzBMud',cx+2.4,0,6.9,2.6,.7,1.0,0,C.mud);vB('dzBGach',cx+2.4,.62,6.9,2.3,.04,.7,0,C.water);
 /* the qanat's shaft mounds, running off behind (north) */
 for(let i=0;i<4;i++){const z=cz-r-3.0-i*3.4;
  kput('dzRMud',[cx,0,z],null,[1.1,.45,1.1],C.mud);kput('dzBPalmwood',[cx,.46,z],null,[.8,.06,.8],C.wood);   /* the shaft's cover */}
 /* the keeper's cell, west of the cistern: vaulted, its door on the court */
 const kx=-(r+3.0),kz=1.6;
 izdVaultRoom('dzBBrick','dzVBrick','dzEBrick',kx,kz,3.6,3.0,4.0,C.brick,.45,C.mud);
 vnDoor(kx,0,kz+2.0,0,.95,1.95,'dzBMud',C.brick,C.wood);
 vnWin(kx+1.8,1.3,kz,Math.PI/2,.6,.7,'shut','dzBPalmwood',C.wood);
 /* the Izani mark: a sun-and-orb on the portal, the jars the keeper fills */
 vBall('vFinial',cx,3.95,pz+.9,.24);
 for(let i=0;i<5;i++)vBall('vGourd',cx-2.6+i*.4,.06,pz+2.2,.22,vC(vPick([0x9a5a38,0xb87a4a])),.3);
}

VERN.def({key:'vern_desert_post',name:'Izani road post',family:'Desert — fixed pieces',
 tags:{type:['civic','inn','infrastructure'],wealth:'civic',lit:false,role:'road-post',job:'trading'},w:34,d:34,h:9,build:buildVernDesertPost});
VERN.def({key:'vern_well_house',name:'Izani well house (qanat cistern)',family:'Desert — fixed pieces',
 tags:{type:['civic','infrastructure'],wealth:'civic',lit:false,role:'well-house'},w:14,d:22,h:9,build:buildVernWellHouse});
