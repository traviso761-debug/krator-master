/* ================================================================= THE BLACK NINTH: the monastery's works (PLAN-BANDITS.md XB4, Travis 2026-12-14)
   [draw]. Travis, 2026-12-14: "we can add storerooms and logistics / maintenance buildings (workshops for equipment forging and
   repairs, a kitchen and mess hall, stables) too". Four long single-storey ranges of the Hollow's basalt under flat roofs, the
   black band under the parapet, each a def of its own (front +z) with its rooms planned by the interiors kit and furnished
   from the xanadu culture's chain, as the dojo is (88zk):
     xa_xb_stores    the storehouses: three stores and the powder magazine (the Ninth's black powder, kept apart), a loading stage
     xa_xb_forge     the forge and the armourers' shop: the smithy (its chimney stack), the repair shop for blades, bows and
                     harness, a store of iron and charcoal; the quench trough and the grindstone outside
     xa_xb_kitchen   the kitchen and the mess hall: the kitchen (two chimneys), the mess hall's two bays, the pantry
     xa_xb_stables   the stables: three stables for the ponies and the yaks, the tack and fodder store; a railed paddock, a trough
                     and a hay stack before it
   They stand in the monastery's back court either side of the tower (88zk xbMonasteryDraw). Hollow where the page draws
   interiors (69e vnBody); solid, and the same from outside, where it does not or o.stage is 'shattered'. Seeds 36501-36504. */
const XB_WORKS={
 stores: {key:'xa_xb_stores',name:'the storehouses',seed:36501,W:26,D:9,h:3.8,doors:[-8.6,0,8.6],prog:['store','store','magazine','store'],wealth:.45,types:['infrastructure','military']},
 forge:  {key:'xa_xb_forge',name:'the forge and the armourers\' shop',seed:36502,W:22,D:10,h:4.4,doors:[-6.5,1.5,7.5],prog:['smithy','workshop','workshop','store'],wealth:.45,types:['industry','military']},
 kitchen:{key:'xa_xb_kitchen',name:'the kitchen and the mess hall',seed:36503,W:30,D:11,h:4.2,doors:[-11,1.5,11],prog:['kitchen','hall','hall','store'],wealth:.45,types:['military']},
 stables:{key:'xa_xb_stables',name:'the stables',seed:36504,W:32,D:10,h:3.8,doors:[-12,-4,4,12],prog:['stable','stable','stable','store'],wealth:.35,types:['farm','military']}};
/* the range's interior: one body, one storey, its doors the drawn ones (kits/interiors 48b-sets; the program split along it) */
function xbWorksItem(K,stage){const M=XB_WORKS[K],ST=XBMOD.storeysOf({W:M.W,D:M.D,hs:[M.h],plinth:0}),t=XBMOD.WALL_T,R=v=>Math.round(v*1000)/1000;
 return{key:'xb_works_'+K+'_'+stage,name:M.name+' ('+stage+')',set:'xbandit',culture:'xanadu',wealth:M.wealth,types:M.types,residence:false,lot:[M.W+2,M.D+2],rooms:[],
  bodies:[{id:K,poly:XBMOD.levelPoly(ST,0),y:0,levels:[{h:R(M.h-.05),poly:XBMOD.levelPoly(ST,0)}],wall:t,slab:XBMOD.SLAB,roof:'flat',
   doors:M.doors.map(u=>({at:[u,R(ST[0].dt/2)],w:XBMOD.PARTS.plank_door.w,to:'street'})),program:[M.prog]}]};}
function buildXbWorks(K,G,o){const M=XB_WORKS[K];reseed(M.seed+(o.v|0));const W=M.W,D=M.D,h=M.h,stage=o.stage||'established',burnt=stage==='shattered';
 const c=xbSoot(XB_COL.stone,{style:{burnt}}),HC=xbPieceHollow(burnt),BODS=[],item=HC?xbWorksItem(K,stage):null,t=XBMOD.WALL_T;
 G.userData.xbworks={kind:K,stage};let k0;
 if(HC){HC.hollow.length=0;k0=XBMOD.storeysOf({W,D,hs:[h],plinth:0})[0].k;BODS.push(vnBody('xbBasB',0,0,0,W,h,D,0,c,{t,k:1-k0,floor:'xbFlagB',floorC:XB_COL.white}));}
 else k0=xbWall(0,0,0,D,h,W,Math.PI/2,c,'basalt');   /* drawn turned: the wedge's long side along x */
 const tw=W*k0,td=D*k0;
 if(HC)xbRing('xPaint',h-.85,.7,tw+.05,td+.05,tw-.6,td-.6,XB_COL.black);else vB('xPaint',0,h-.85,0,tw+.05,.7,td+.05,0,XB_COL.black);
 xnFlatRoof(0,h,0,tw,td,0,c,{parapet:.6});
 /* the doors onto the court, a slit between each pair and at each end */
 const fz=HC?D/2+.06:D/2*(1-(1-k0)*.25)+.06,sz=HC?D/2*(1-(1-k0)*1.2/h)+.06:D/2*(1-(1-k0)*.4)+.06;
 for(const u of M.doors)xbOpeningAt(u,0,fz,0,'plank_door');
 const us=M.doors.slice(0,-1).map((u,i)=>(u+M.doors[i+1])/2).concat([-W/2+1.6,W/2-1.6]);for(const u of us)xbOpeningAt(u,1.2,sz,0,'slit_shutter');
 /* each range's own furniture of the yard */
 const yard=D/2+.6,S=XB_COL;
 if(K==='forge'){const cx=M.doors[0]-3.2;vB('xbBasB',cx,h,-.5,1.6,2.8,1.6,0,c);vB('xPaint',cx,h+2.8,-.5,1.9,.2,1.9,0,S.black);
  vB('vStone',M.doors[0]+2.6,0,yard+1.2,2.2,.8,.9,0,xC(0x8a847c));vB('xWaterB',M.doors[0]+2.6,.72,yard+1.2,2.0,.06,.7,0,xC(0x3a4a50));   /* the quench trough */
  for(const s of[-1,1])vB('vWood',M.doors[1]+2.4+s*.45,0,yard+1.0,.12,.9,.12,0,S.jun);kput('xbWheel',[M.doors[1]+2.4,.95,yard+1.0],qEuler(0,0,Math.PI/2),[.45,.16,.45],xC(0x9a948c));   /* the grindstone */
  vnReg('the quench trough and the grindstone',M.doors[0]+2.6,yard+1.2,2.5,1.4);}
 if(K==='kitchen')for(const x of[M.doors[0]-3.5,M.doors[0]+3.5]){vB('xbBasB',x,h,-1.2,1.3,2.4,1.3,0,c);vB('xPaint',x,h+2.4,-1.2,1.6,.18,1.6,0,S.black);}
 if(K==='stores'){vB('vStone',0,0,yard+.9,W*.8,.9,1.8,0,xC(0x8a847c));vnReg('the loading stage',0,yard+.9,W*.4,1);}
 if(K==='stables'){const pz0=yard+1.5,pz1=yard+9,px=W/2-1;   /* the paddock: posts and two rails, a gap at each door */
  const rail=(x0,z0,x1,z1)=>{const L=Math.hypot(x1-x0,z1-z0),ry=Math.atan2(-(z1-z0),x1-x0);for(const y of[.55,1.05])vB('vWood',(x0+x1)/2,y,(z0+z1)/2,L,.1,.08,ry,S.jun);
   for(let i=0;i<=Math.round(L/2.4);i++){const f=i/Math.round(L/2.4);vB('vWood',x0+(x1-x0)*f,0,z0+(z1-z0)*f,.14,1.25,.14,0,S.jun);}};
  rail(-px,pz1,px,pz1);rail(-px,pz0,-px,pz1);rail(px,pz0,px,pz1);
  vB('vWood',-px+3,0,pz1-1.2,2.6,.6,.7,0,S.jun);vB('xWaterB',-px+3,.56,pz1-1.2,2.4,.05,.5,0,xC(0x3a4a50));   /* the trough */
  for(let i=0;i<3;i++)for(let j=0;j<3-i;j++)vB('xbTurfB',px-3+j*1.1+i*.55,i*.5,pz1-1.4,1.0,.5,.9,0,xC(0xc8b070));   /* the hay stack */
  vnReg('the paddock',0,(pz0+pz1)/2,px,1.3);}
 vnReg(M.name,0,0,W/2,h+1);
 if(HC)xbHollowEnd(HC,{interior:item},BODS);}
for(const K of Object.keys(XB_WORKS)){const M=XB_WORKS[K];
 XA.def({key:M.key,name:M.name,family:'Black Ninth - the monastery',tags:{type:M.types,wealth:'poor',lit:false},
  w:M.W+2,d:M.D+(K==='stables'?22:K==='forge'?8:6),h:M.h+(K==='forge'?3.2:K==='kitchen'?2.8:1.2),fw:M.W+1,fd:M.D+1,nv:1,build:(G,o)=>buildXbWorks(K,G,o)});}
