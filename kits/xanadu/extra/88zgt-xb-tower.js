/* ================================================================= THE BLACK NINTH: the Tower of the Ninth Spoke (PLAN-BANDITS.md XB1, Travis 2026-12-14)
   [draw]. Travis, 2026-12-14: "they should have an imposing tower/temple HQ we can maybe build out of the temple code". The HQ's
   centre is a great-tier temple on the modular temples' TOWER plan (XTEMPLE, extra/88w; drawn by xtDraw, 88xb), raised by the
   Shadow Abbot to an Order that is not on the wheel: the eight Prismatic Orders are its spokes 0-7 (XORDER), and the Black Ninth
   is the ninth spoke, forbidden (proposed lore, for Travis to strike or keep). It fills the HQ's boss slot (the Abbot's hall
   at the top) and its vault (sunk in the base).
   XB_ORDER is the ninth Order's table, on the Violet Storm's (the Order the Abbot was thrown out of): its sword and bow, its
   practice hall, its lean to the tower and the bastion, a crenel for a parapet; black basalt walls, a violet band. It is registered
   by wrapping XORDER.get on THIS page only (the bandits page, build.py --bandits): XORDER.list keeps its eight, and no other
   page takes this file.
     xa_xb_tower   o.v (a seed by KMODHOUSE.seedFor), o.levels (default 9), o.seed, o.id, o.world, o.stage ('shattered': drawn sooted; the record
                   is the same), or o.temple (a record). The record rides on the group (G.userData.xtemple, as the temples').
   Seeds 36451-36459. */
const XB_ORDER=(function(){const V=XORDER.get('violet');
 return Object.assign({},V,{key:'black',spoke:8,colour:'Black',order:'the Black Ninth (the Ninth Spoke)',wall:0x2a2624,band:0x6a3a8a,trim:'red',
  record:'proposed: the Shadow Abbot\'s Order, the ninth spoke the wheel does not have; its tower stands in the Dry Hollow south of the Twins',
  venerate:{id:'turned-wheel',name:'the Turned Wheel',what:'the eight-spoked wheel hung upside down with a ninth spoke of black iron forged through it, a sword under it point up',piece:null},
  room:{kind:'xt_practice',name:'practice hall',what:'racked bows and swords, a straw butt, the sand pit for the night drill',pieces:[]},
  lean:{plan:[['tower']],crown:[['gyaphib2'],['gyaphib1']],flank:[['bastion'],['drum']],skin:[['earth'],['wash']],family:[['tibetan']],tile:[['haft']]},
  grand:null,show:null,lavish:-.2,electric:false,banner:V.banner,touches:['a crenel in place of the parapet','the practice court in the yard']});})();
{const g0=XORDER.get;XORDER.get=k=>k==='black'||k===8?XB_ORDER:g0(k);}
/* the tower's skin: the Hollow's frost-shattered basalt laid as dressed courses (88xe's battered xbBat wedges), near black; a skin of
   this page's only (XT_SKIN, 88xb), set on the record by an edit of its style */
XT_SKIN.basalt={kind:'dressed',pre:'xbBat',c:[0x9a948e,0x8e8882,0xa29c96],c0:[0x7a746e,0x6e6862]};

/* nine storeys, one for each spoke and the ninth (Travis, 2026-12-14: "can we make the HQ a 9-storey tower actually"): the tower
   plan's own levels option (XTEMPLE.temple o.levels), its shaft 45-50 m to the crown, every temple rule kept */
const XB_TOWER_LEVELS=9;
/* the shaft wide (Travis, 2026-12-14: "can we have the main tower be wider and occupy more of the temple base"): the great tier's
   tower width (XTEMPLE.TIER.great.tower.w, 12-13.5 m) is set to 18-19.5 m for this record's draw and put back at once, so no other
   temple moves; the nave and the lot grow round it by the plan's own rule */
const XB_TOWER_W=[18,19.5];
function xbTower(o){o=o||{};const v=o.v|0;
 let T=o.temple;
 if(!T){const TW=XTEMPLE.TIER.great.tower,w0=TW.w;TW.w=XB_TOWER_W;
  try{T=XTEMPLE.temple({tier:'great',order:'black',site:'town',plan:'tower',levels:o.levels==null?XB_TOWER_LEVELS:o.levels,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(36451,0,v),
   id:o.id!=null?o.id:'xa_xb_tower#'+v,world:o.world});}finally{TW.w=w0;}
  /* no second tower beside the shaft (Travis, the same day: "i don't know if i like the little 2nd accessory tower"): the stair
     mass the plan sets beside the shaft keeps its place (the rules: it opens off the nave, the rooms upstairs are reached by it)
     but rises only to the nave's roof, a low stair house in the angle of the shaft and the nave; above it the stair climbs
     inside the shaft's wall */
  const F=T.frame,st=F.masses.find(m=>m.id==='stair'),nv=F.masses.find(m=>m.id==='nave');
  if(st&&nv&&st.h>nv.h){st.levels=[nv.h];st.h=nv.h;}
  /* the Violet Storm's dress, kept only where the record still keeps every rule: the crenel, the square bastions */
  for(const d of[{slot:'crown.nave',part:'crenel'},{slot:'flank.L',part:'bastion'},{slot:'flank.R',part:'bastion'},{style:'skin',value:'basalt'}]){
   if(d.slot&&(!T.slots[d.slot]||T.slots[d.slot]===d.part))continue;try{const E=XTEMPLE.edit(T,d);if(!XTEMPLE.validate(E).length)T=E;}catch(e){}}}
 return T;}
/* hollow (Travis, 2026-12-14: "go ahead and build the hollowing code as an opt-in"): the temples' opt-in hollow masses (88xd
   xtDrawHollow): the nine storeys of the shaft planned and furnished (the Turned Wheel's shrine and the vault's store at the foot;
   the armoury and the powder magazine; three floors of the sworn's dormitories; the Abbot's library and study; the war room; the Abbot's
   hall at the top), the nave the practice hall, the gate hall a shrine; solid where the page draws no interiors or o.stage is
   'shattered' (sooted, not furnished) */
const XB_TOWER_HOLLOW={item:'xbBasB',floor:'xbFlagB',cutKey:'xanadu-bandits',set:'xbandit',name:'the Tower of the Ninth Spoke',types:['military'],wealth:.7};
function buildXbTower(G,o){reseed(36451+(o.v|0));const T=xbTower(o);G.userData.xtemple=T;G.userData.xbtower=true;
 if(o.stage==='shattered'){xtDraw(T);return;}
 const it=xtDrawHollow(T,Object.assign({floorC:XB_COL.white},XB_TOWER_HOLLOW));if(it)G.userData.xthollow=it;}
XA.def({key:'xa_xb_tower',name:'the Tower of the Ninth Spoke',family:'Black Ninth - the Tower of the Ninth Spoke',tags:{type:['religious','military'],wealth:'civic',lit:false},
 w:42,d:76,h:58,fw:41,fd:75,nv:4,build:buildXbTower});
