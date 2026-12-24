/* ================================================================= THE BLACK NINTH: the Hold's HQ and the sub-camp row (PLAN-BANDITS.md XB3)
   [G data]: plain records and pure functions; no three.js, no DOM. On core/camp's shared outlaw HQ contract (KCAMP.outlawHQ,
   52-camp-outlaw-hq.js; core/camp/PLAN-OUTLAW-HQ.md), taken as it is: the kit passes its options and overrides its TUNE values here.
     XBCAMP.opts(o)   the contract's options for the Black Ninth's HQ in the Dry Hollow: the SHELL form, two bays, both found
                      structures of the kit's own: the Tower of the Ninth Spoke (Travis, 2026-12-14: "an imposing tower/temple
                      HQ") holds the boss (the Abbot's hall at its top), the vault (sunk in its base) and the store (its
                      undercroft); the sky caves hold the cages. Neither bay has a position, so no hazard goes in one; the rest is laid in the
                      yard before the tower's stair (the contract's overflow), the forge and the smoke-pot store downwind.
     XBCAMP.hq(o)     KCAMP.outlawHQ(XBCAMP.opts(o)): the record, every slot with its fill and its place
     XBCAMP.FILLS     the kit's fills: a slot kind to an XA def key (the page's xa_xb_hq draws them), or a bay of the shell
     XBCAMP.SITE      where the HQ's pieces stand round the yard's centre (the tower behind it, the caves to the west)
     XBCAMP.SIM_TEMPLATE  the faction's SIM.OUTLAW_TEMPLATES row (copied into core/simulation/77-sim-6-outlaws.js as 'BF-11', 2026-12-14)
     XBCAMP.row       the KCAMP.CULTURES row the sub-camps take (registered as xb_outlaw where KCAMP is loaded): the generic
                      outlaw war-camp row, a band of 12-30 (the scope's sub-camps), their mounts the horse archers'
   The Black Ninth's TUNE, where they differ from the contract's (guesses, as its own): mounts 0.7 a rider (horse archers);
   the store holds tea bricks and salt for the trade the Sixth takes (2 kg of tea and 1 kg of salt a head), iron for the forge
   (300 kg) and the smoke pots (the kit slot xb_smoke, a hazard: 25 m). */
const XBCAMP=(function(){
 'use strict';
 const SITE={x:0,z:0,tower:{x:0,z:-110},caves:{x:-64,z:-14},wind:[1,0]};
 const FILLS={boss:{fill:'room',house:'xa_xb_tower',room:'the Abbot\'s hall'},vault:{fill:'room',house:'xa_xb_tower',room:'the sunken vault'},
  store:{fill:'room',house:'xa_xb_tower',room:'the undercroft stores'},cages:{fill:'room',house:'xa_xb_raider.caves',room:'the grated cells'},
  fence:{fill:'piece',key:'xb_bazaar'},forge:{fill:'piece',key:'xb_forge'},beds:{fill:'piece',key:'xa_xb_raider.windbreak'},
  mounts:{fill:'piece',key:'xb_corral'},lookouts:{fill:'piece',key:'xb_lhato'},gate:{fill:'piece',key:'xb_gate'},tribute:{fill:'piece',key:'xb_tally'}};
 const KIT=[{kind:'xb_wheels',need:{area:30},fill:{fill:'piece',key:'xb_wheelhouse'}},{kind:'xb_water',need:{area:30},fill:{fill:'piece',key:'xb_cistern'}},
  {kind:'xb_training',need:{area:80},fill:{fill:'piece',key:'xb_court'}},{kind:'xb_smoke',need:{area:30},hazard:{kind:'smoke',gap:25},fill:{fill:'piece',key:'xb_smoke'}}];
 function opts(o){o=o||{};
  return{id:o.id||'bf11-hold',world:o.world,faction:'BF-11',prefix:'xb_',stage:o.stage||'established',census:o.census,
   site:{form:'shell',x:SITE.x,z:SITE.z,wind:SITE.wind},
   shell:[{id:'tower',area:52,h:28,openings:2},{id:'caves',area:100,h:9.6,openings:6}],
   kit:KIT,fills:FILLS,mountsPer:.7,goods:o.goods||null,density:{tea:500,salt:1200,iron:7800}};}
 function hq(o){const O=opts(o);const C=typeof KCAMP!=='undefined'?KCAMP:null;if(!C||!C.outlawHQ)return{id:O.id,error:'KCAMP.outlawHQ is not loaded (core/camp 52)'};
  /* the goods the Sixth brings in, a head (guess), and the forge's iron */
  if(!O.goods){const n=(C.outlawHQ.TUNE.stages[O.stage]||[100,100])[1];O.goods={tea:2*n,salt:n,iron:300};}
  /* the bays are sized to what they hold: a first pass reads the census's needs, the second lays the HQ with the tower's bay the
     boss, the vault and the store (its undercroft), the caves' the cages: the caves are always smaller than the boss (at most 12
     captives), so the contract (the smallest bay that holds a slot) puts the boss in the tower, and nothing else falls into either */
  const R0=C.outlawHQ(O),need=k=>{const s=R0.slots&&R0.slots.find(x=>x.kind===k);return s?s.need.area:0;};
  if(R0.slots){O.shell[0].area=need('boss')+need('vault')+need('store')+.01;O.shell[1].area=need('cages')+.01;}
  return C.outlawHQ(O);}
 /* the faction's SIM.OUTLAW_TEMPLATES row (core/simulation/77-sim-6-outlaws.js), held here until the next all-builds rebuild adds
    it there (TODO.md, "Ride along with the next all-builds rebuild": 77 reaches 208 pages). The toll is the Sixth; the pass token
    the strip of black yak hair tied to a caravan's lead animal; they want iron and arms (Izani gunlocks), tea and salt before silver */
 const SIM_TEMPLATE={id:'BF-11',kind:'bandit',name:'The Black Ninth',bossTitle:'The Shadow Abbot',zone:'twins-south',hqPx:[1038,1552],
  wants:['iron','arms','tea','salt','grain'],fenceSell:['tea','silk','arms'],bribeGoods:['iron','tea'],passToken:'a strip of black yak hair',
  tollShare:1/6,maulShare:.3,strength:6,rivalPolities:['xanadu'],
  ethos:'unpaid Xanadui wardens turned ronin and night-raiding ninja under an expelled Violet Storm sword master, who keep a code, take a sixth and turn their prayer wheels widdershins'};
 const row=function(base){return Object.assign({},base,{band:[12,30],mountsPer:.7,idle:[['raider',.6],['scout',.4]]});};
 if(typeof KCAMP!=='undefined'&&KCAMP.CULTURES&&KCAMP.CULTURES.outlaw&&!KCAMP.CULTURES.xb_outlaw)KCAMP.CULTURES.xb_outlaw=row(KCAMP.CULTURES.outlaw);
 return{SITE,FILLS,KIT,SIM_TEMPLATE,opts,hq,row};
})();
if(typeof module!=='undefined')module.exports=XBCAMP;
