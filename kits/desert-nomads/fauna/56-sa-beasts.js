// prefix: sa
// ================================================================= THE ANIMALS: camels, horses, donkeys and lizards to ride & pack, the herds
// THE ANIMALS ARE THE FAUNA KIT'S (kits/fauna: KratorFauna, 39-fauna-bundle.js): the dromedary, the horse, the donkey, the sheep,
// the cattle and the goat in the desert; the riding and pack lizards and the marsh emu in the eastern abyss. This fragment
// places them as defs of class `life` with a life record (SV_LIFE: faction Desert Nomads, a clan as sub-faction, a job, and
// the fauna kit's diet, temperament, traits, yields and schedule), and draws the nomads' TACK on them from the fauna kit's
// anchors (saddle, pack, bridle): the shadad riding saddle, the wooden hawiya/masama crossed A-frame pack saddle in empty,
// half-loaded (khurj + qirba waterskins), and full camp-march states (bayt tent roll + ruag + lashed tent poles), plus the
// water donkey with twin qirba goatskin panniers.
// Frame: origin on the ground under the belly, +z the snout. o: v (the fauna variant), tack, activity, band, mode.
const SA_LIST=[];
const SA_FAM_MAP={coat:'f_hide',sleek:'f_hide',skin:'f_hide',hair:'hair',shag:'hair',fleece:'felt',horn:'f_bone',hoof:'f_bone',
 scale:'hide',feather:'f_cloth',flight:'f_cloth',eye:'f_stone',mouth:'f_hide',plain:'f_hide'};
function saReset(){SA_LIST.length=0;}
function saCapture(fn){const keepG=GTARGET,keepCM=CM,keepStack=CMS.slice(),keepSB=SB;const own={};GTARGET=own;SB=null;resetCM();
 const box={mn:[1e9,1e9,1e9],mx:[-1e9,-1e9,-1e9]};SB=box;
 try{fn();}finally{GTARGET=keepG;SB=keepSB;CMS.length=0;for(const m of keepStack)CMS.push(m);CM=keepCM;}
 if(SB&&box.mn[0]<1e8){const v=new THREE.Vector3();for(let i=0;i<8;i++){v.set(i&1?box.mx[0]:box.mn[0],i&2?box.mx[1]:box.mn[1],i&4?box.mx[2]:box.mn[2]).applyMatrix4(CM);for(let k=0;k<3;k++){SB.mn[k]=Math.min(SB.mn[k],v.getComponent(k));SB.mx[k]=Math.max(SB.mx[k],v.getComponent(k));}}}
 return own;}
function saStampFaunaPBR(g){
 g.traverse(o=>{if(!o.isMesh||!o.material)return;o.material.userData=o.material.userData||{};
  if(!o.material.userData.fam){const ff=o.userData&&o.userData.family;o.material.userData.fam=SA_FAM_MAP[ff]||'f_hide';}});}
function saFauna(key,opt,mode,scaleOverride){const g=KratorFauna.build(key,opt);saStampFaunaPBR(g);
 if(scaleOverride&&scaleOverride!==1){g.scale.setScalar(scaleOverride);g.updateMatrixWorld(true);}
 const box=new THREE.Box3().setFromObject(g);
 if(SB&&isFinite(box.min.x)){const v=new THREE.Vector3();for(let i=0;i<8;i++){v.set(i&1?box.max.x:box.min.x,i&2?box.max.y:box.min.y,i&4?box.max.z:box.min.z).applyMatrix4(CM);
  for(let k=0;k<3;k++){SB.mn[k]=Math.min(SB.mn[k],v.getComponent(k));SB.mx[k]=Math.max(SB.mx[k],v.getComponent(k));}}}
 GSTAT.tris+=g.userData.tris;const e={g,world:CM.clone(),mode:mode||'idle',phase:(SA_LIST.length*1.37)%TAU,tack:null,sc:scaleOverride||1};SA_LIST.push(e);return e;}
function saLife(key,o){const L=KratorFauna.lifeOf(key);return svLife(CURREC,{job:o.job,activity:o.activity,band:o.band,extra:{diet:L.diet,feeding:L.feeding,
 activityPattern:L.activity,temperament:L.temperament,fleeDistance:L.fleeDistance,aggression:L.aggression,traits:L.traits,yields:L.yields,life:L.life,
 schedule:L.schedule}});}
/* ---------------------------------------------------------------- tack, fitted to the fauna kit's anchors
   an: the built animal's anchors ({saddle, pack, bridle, lead, chest}: [x,y,z] in its frame); hw the body's half-width there */
const SA_SADU=[0x8e3a24,0x1c1a18,0xe8dcc4,0xb08a3a,0x2c3448];
/* a cloth draped over the back round the saddle point: len along the spine, `drop` down each flank */
function saDrape(mk,at,hw,len,drop,col,o){o=o||{};const a1=Math.min(1.45,drop/hw);
 psurf(mk,(u,v)=>{const a=(u-.5)*2*a1,z=at[2]+(v-.5)*len;return [Math.sin(a)*hw*1.04,at[1]-(1-Math.cos(a))*hw*(o.flat||1.05)+.02,z];},10,4,col);
 if(o.tassels)for(const s of [-1,1]){const pts=[];for(let i=0;i<=8;i++){const z=at[2]+(i/8-.5)*len*.92;pts.push([s*Math.sin(a1)*hw*1.06,at[1]-(1-Math.cos(a1))*hw*(o.flat||1.05)-.01,z]);}
  let k=0;for(const p of pts){const c=SA_SADU[k++%SA_SADU.length];beam('rug',p,[p[0],p[1]-o.tassels*.5,p[2]],.012,c,true,4);cone('rug',p[0],p[1]-o.tassels,p[2],.035,o.tassels*.5,c,6);}}}
function saBridle(an,hr,col,tieToSaddle){const b=an.bridle;if(!b)return;const ring_=[];for(let i=0;i<=14;i++){const a=i/14*TAU;ring_.push([Math.sin(a)*hr,b[1]+Math.cos(a)*hr*1.1,b[2]]);}cord('hide',ring_,.014,col||0x3a2010);
 // Noseband & cheek-straps back toward the poll
 cord('hide',[[hr,b[1]+.02,b[2]],[hr*.72,b[1]+hr*1.25,b[2]-hr*1.6],[-hr*.72,b[1]+hr*1.25,b[2]-hr*1.6],[-hr,b[1]+.02,b[2]]],.011,col||0x3a2010);
 if(tieToSaddle&&an.saddle){const s=an.saddle;sagRope('rope',[0,b[1]-hr,b[2]-.02],[hr*.65,s[1]+.24,s[2]+.34],.18,.012,0xb89a6a,7);}
 else if(an.lead)sagRope('rope',[0,b[1]-hr,b[2]+.02],[an.lead[0]*.5,.08,an.lead[2]+.9],.18,.012,0xb89a6a,6);}
/* the shadad: two crossed wooden forks fore and aft of the hump, a sheepskin between, the sadu cloth under it with tassels */
function saShadad(an,hw,war){const s=an.saddle;saDrape(war?'patKilim':'patSadu',s,hw,1.15,.75,null,{tassels:.32});
 for(const dz of [-.36,.36])for(const k of [-1,1])pole('wood',[k*hw*.8,s[1]-.18,s[2]+dz],[-k*hw*.25,s[1]+.42,s[2]+dz+k*.02],.03,P('woodD'),6);
 for(const dz of [-.36,.36])sph('iron',0,s[1]+.4,s[2]+dz,.045,0xb8924a);
 ellip('felt',0,s[1]+.08,s[2],hw*.75,.09,.42,0xe6dcc6,0,10);   // the sheepskin
 const gr=[];for(let i=0;i<=16;i++){const a=i/16*TAU;gr.push([Math.sin(a)*(hw+.03),s[1]-.55+Math.cos(a)*.62,s[2]+.15]);}cord('hide',gr,.03,0x5a3a22);
 if(war){beam('wood',[hw*.9,s[1]-.3,s[2]-.3],[hw*1.1,s[1]+2.8,s[2]+.5],.025,P('woodD'),true,6);cone('iron',hw*1.1,s[1]+2.8,s[2]+.5,.035,.32,0x3a3632,6);
  W(-hw-.12,s[1]-.15,s[2]+.15,-PI/2,()=>{cyl('hide',0,0,0,.34,.05,0x7a5032,16);sph('iron',0,.06,0,.06,0xb8924a);ring('iron',0,.05,0,.3,.015,0xb8924a,0,0,0,16);});}}
/* legacy pack: two woven bags slung each side, a rolled black tent across the top (kept intact for backwards compatibility) */
function saPack(an,hw){const s=an.pack||an.saddle;saDrape('patSadu',s,hw,1.0,.5,null,{});
 for(const k of [-1,1]){ellip('rug',k*(hw+.24),s[1]-.42,s[2],.24,.38,.42,k<0?P('rust'):P('indigo'),0,10);cord('rope',[[k*hw*.6,s[1]+.08,s[2]-.25],[k*(hw+.2),s[1]-.1,s[2]-.25]],.015,0xb89a6a);}
 W(0,s[1]+.2,s[2],0,()=>{beam('goat',[-hw-.35,0,0],[hw+.35,0,0],.22,P('goat'),true,12);for(const x of [-.4,.4])ring('rope',x,0,0,.23,.015,0xb89a6a,0,0,PI/2,12);});}

/* ---------------------------------------------------------------- #9 PACK CAMEL THREE-STATE SYSTEM (hawiya + khurj/qirba + camp march) */
/* Wooden hawiya / masama crossed A-frame pack saddle over quilted felt sweat-pad, sadu saddle-cloth, and sheepskin hump pad */
function saHawiya(an,hw){
 const s=an.pack||an.saddle;
 // Quilted dark camel-hair felt sweat-pad + woven sadu blanket with wool tassels + plush cream sheepskin cushions fore & aft of hump
 saDrape('felt',[s[0],s[1]-.012,s[2]],hw*.98,1.16,.58,P('feltB'),{});
 saDrape('patSadu',s,hw*1.02,1.10,.53,null,{tassels:.22});
 for(const dz of [-.26,.26])ellip('felt',0,s[1]+.05,s[2]+dz,hw*.70,.08,.21,0xe6dcc6,0,10);
 // Crossed wooden A-frame masama forks fore and aft of the hump, projecting into horn tips bound with rawhide
 for(const dz of [-.38,.38]){
  for(const k of [-1,1]){
   pole('wood',[k*(hw+.05),s[1]-.28,s[2]+dz],[-k*.16,s[1]+.44,s[2]+dz+k*.022],.028,P('woodD'),7);
   beam('carved',[-k*.12,s[1]+.38,s[2]+dz+k*.02],[-k*.19,s[1]+.48,s[2]+dz+k*.025],.024,P('wood'),true,6,.016);
  }
  // Rawhide cross-lashing at the A-frame apex
  ring('hide',0,s[1]+.30,s[2]+dz,.052,.014,P('hideD'),0,PI/2,0,10);
 }
 // Three horizontal longitudinal wooden side-bars / slats on each flank lashed across the A-frame legs
 for(const k of [-1,1]){
  for(const [fy,rx] of [[.14,hw*.58],[-.04,hw*.82],[-.20,hw+.01]]){
   beam('wood',[k*rx,s[1]+fy,s[2]-.48],[k*rx,s[1]+fy,s[2]+.48],.020,P('wood'),true,6);
   for(const dz of [-.38,.38])ring('rope',k*rx,s[1]+fy,s[2]+dz,.028,.008,P('rope'),0,0,PI/2,8);
  }
 }
 // Leather girth cinch under belly + breast-collar & crupper straps
 const gr=[];for(let i=0;i<=16;i++){const a=i/16*TAU;gr.push([Math.sin(a)*(hw+.035),s[1]-.54+Math.cos(a)*.60,s[2]+.14]);}cord('hide',gr,.026,P('hideD'));
 const ch=an.chest||[0,s[1]-.32,s[2]+.68];
 cord('hide',[[hw+.01,s[1]-.16,s[2]+.38],[hw*.78,ch[1]+.04,ch[2]],[0,ch[1]-.04,ch[2]+.08],[-hw*.78,ch[1]+.04,ch[2]],[-hw-.01,s[1]-.16,s[2]+.38]],.020,P('hideD'));
 cord('hide',[[hw+.01,s[1]-.14,s[2]-.38],[hw*.72,s[1]-.18,s[2]-.74],[0,s[1]-.16,s[2]-.82],[-hw*.72,s[1]-.18,s[2]-.74],[-hw-.01,s[1]-.14,s[2]-.38]],.018,P('hideD'));
}

/* Plump tanned-goatskin qirba waterskin hung from a rope sling at local origin */
function saQirba(y0,tiltZ){
 y0=y0||0;
 WX(0,y0,0,0,0,tiltZ||0,()=>{
  // Bloated oiled goatskin body with tied-off leg stubs & bound wooden-bung neck spout at the top
  tube('hide',t=>[0,-.46+t*.48,Math.sin(t*PI)*.03],t=>{
   const b=t<.82?Math.sin(Math.pow(t/.82,.58)*PI*.90):(.32-(t-.82)/.18*.14);
   return [.135*b+.018,.155*b+.018];
  },10,12,0x58381e,{caps:true});
  // Tied spout neck + wooden stopper bung + two tied leg-stubs at bottom corners
  ring('rope',0,0,.008,.034,.009,P('rope'),0,0,0,10);
  cyl('carved',0,.01,.008,.024,.045,P('woodD'),7,.018);
  for(const sz of [-1,1]){
   beam('hide',[0,-.40,sz*.08],[0,-.48,sz*.13],.024,0x4a2e18,true,6,.012);
   ring('rope',0,-.45,sz*.11,.018,.006,P('rope'),0,PI/4*sz,0,8);
  }
 });
}

/* Half-load: full sadu khurj saddlebags + slung qirba waterskins on both flanks of the hawiya */
function saHalfLoad(an,hw){
 const s=an.pack||an.saddle;
 // Woven sadu slit-bridge strapped over the hawiya side-bars
 for(const dz of [-.20,.20]){
  psurf('patSadu',(u,v)=>{const a=(u-.5)*2.1;return [Math.sin(a)*(hw+.16),s[1]+.16-(1-Math.cos(a))*hw*.85,s[2]+dz+(v-.5)*.22];},10,2,null,{});
 }
 // Stuffed khurj panniers on left & right flanks + qirba waterskins slung forward of each bag
 for(const k of [-1,1]){
  W(k*(hw+.17),s[1]-.56,s[2]-.06,0,()=>clKhurjBag(k,0,k>0?'patSadu':'patSadu2'));
  cord('rope',[[k*.14,s[1]+.36,s[2]-.38],[k*(hw+.18),s[1]-.10,s[2]-.24]],.012,P('rope'));
  cord('rope',[[k*.14,s[1]+.36,s[2]+.38],[k*(hw+.18),s[1]-.10,s[2]+.14]],.012,P('rope'));
  // Bloated qirba waterskin slung from front masama horn
  W(k*(hw+.16),s[1]-.14,s[2]+.36,k*.18,()=>saQirba(0,-k*.16));
  cord('rope',[[k*.12,s[1]+.38,s[2]+.38],[k*(hw+.16),s[1]-.13,s[2]+.36]],.012,P('rope'));
 }
}

/* Full march load: hawiya + khurj + qirba + rolled striped bayt cloth, accordion-folded ruag, and lengthwise lashed tent poles */
function saFullLoad(an,hw){
 const s=an.pack||an.saddle;
 saHalfLoad(an,hw);
 // 1. Rolled striped black-and-brown bayt tent cloth cradled snugly between the crossed hawiya A-frame forks
 W(0,s[1]+.13,s[2]-.14,0,()=>clSahaRoll(1.72,.21,.19,2,'patSadu',{y0:0}));
 // 2. Accordion-folded ruag wind-wall & guy-rope coils lashed forward on the hawiya rack
 W(0,s[1]+.15,s[2]+.28,0,()=>{
  for(let i=0;i<4;i++){
   const mk=i%2?'patSadu':'goat';
   boxBevel(mk,0,i*.046,0,.84,.048,.40,.012,mk==='goat'?P('goat'):null,0);
  }
  for(const sx of [-.19,.19])ring('rope',sx,.198,0,.10,.013,P('rope'),0,0,0,14);
 });
 // 3. Lashed tapered wooden tent-pole bundle + pegs bag slung lengthwise along the right hawiya flank, balanced by ridge poles on left
 WX(hw+.26,s[1]-.04,s[2]-.06,PI/2,0,.12,()=>clPoleBundle(.74,0));
 WX(-(hw+.24),s[1]-.01,s[2]-.06,PI/2,0,-.11,()=>{
  for(let i=0;i<4;i++){
   const dz=(i-1.5)*.048;
   beam('wood',[-1.08,.04+(i%2)*.04,dz],[1.08,.04,dz],.032,i%2?P('woodD'):P('wood'),true,7,.022);
  }
  for(const lx of [-.52,.48])clRopeWrap(lx,.06,.11,.06,0,3,.012);
 });
 // Master diamond pack-rope lashings securing the top rolls & flank poles to the hawiya
 for(const dz of [-.24,.22]){
  cord('rope',[
   [-hw-.25,s[1]+.02,s[2]+dz],[-.30,s[1]+.55,s[2]-.10],[0,s[1]+.56,s[2]+dz*.6],
   [.30,s[1]+.55,s[2]-.10],[hw+.27,s[1]+.02,s[2]+dz]
  ],.014,P('rope'));
 }
}

/* #12: Water donkey tack — wooden cross-tree pack pad + twin wicker/rope pannier cradles holding four bloated qirba waterskins */
function saDonkeyWaterTack(an,hw,addDonkeyEars){
 const s=an.pack||an.saddle||[0,1.12,-.04];
 // Thick quilted felt sweat-cloth + striped sadu pad
 saDrape('felt',[0,s[1]-.01,s[2]],hw*1.00,.84,.38,P('feltB'),{});
 saDrape('patSadu',s,hw*1.05,.76,.35,null,{tassels:.14});
 // Wooden cross-tree pack frame (two small A-frames + side slats)
 for(const dz of [-.24,.24]){
  for(const k of [-1,1])pole('wood',[k*(hw+.04),s[1]-.16,s[2]+dz],[-k*.10,s[1]+.24,s[2]+dz],.020,P('woodD'),6);
 }
 for(const k of [-1,1]){
  for(const fy of [.08,-.06])beam('wood',[k*(hw*.82),s[1]+fy,s[2]-.32],[k*(hw*.82),s[1]+fy,s[2]+.32],.016,P('wood'),true,6);
  // Twin bloated goatskin qirba waterskins per flank (fore & aft) nested in a rope sling cradle
  for(const dz of [-.16,.16]){
   W(k*(hw+.14),s[1]-.04,s[2]+dz,k*.12,()=>saQirba(0,-k*.18));
   cord('rope',[[k*.08,s[1]+.20,s[2]+dz],[k*(hw+.24),s[1]-.18,s[2]+dz],[k*(hw+.06),s[1]-.44,s[2]+dz],[k*hw*.7,s[1]-.24,s[2]+dz]],.011,P('rope'));
  }
  // Longitudinal rope lashing cinching both qirbas against the pack pad
  cord('rope',[[k*hw*.6,s[1]+.12,s[2]-.32],[k*(hw+.26),s[1]-.22,s[2]-.16],[k*(hw+.26),s[1]-.22,s[2]+.16],[k*hw*.6,s[1]+.12,s[2]+.32]],.012,P('rope'));
 }
 // Leather girth & crupper + halter tied back to front pack horn
 const gr=[];for(let i=0;i<=14;i++){const a=i/14*TAU;gr.push([Math.sin(a)*(hw+.025),s[1]-.30+Math.cos(a)*.34,s[2]+.08]);}cord('hide',gr,.020,P('hideD'));
 saBridle(an,.075,0x3a2010,true);
 // When built inside a bundle lacking 'wild' (scaled grey horse fallback), add characteristic long upright donkey ears at poll
 if(addDonkeyEars&&an.bridle){
  const b=an.bridle;
  for(const k of [-1,1]){
   WX(k*.065,b[1]+.22,b[2]-.18,0,-.18,-k*.28,()=>{
    ellip('hide',0,.11,0,.032,.125,.022,0x7c766c,0,8);
    ellip('felt',0,.11,.008,.018,.095,.012,0xd8d0c2,0,6);
   });
  }
 }
}

/* the Arab horse saddle: a padded seat, a low cantle and pommel, a sadu saddle cloth, stirrups */
function saHorse(an,hw){const s=an.saddle;saDrape('patSadu',s,hw,.85,.55,null,{tassels:.12});
 box('hide',0,s[1]+.05,s[2],.36,.08,.5,0x5a3420);box('hide',0,s[1]+.14,s[2]-.24,.3,.16,.06,0x5a3420,0,-.2);box('hide',0,s[1]+.13,s[2]+.24,.22,.12,.06,0x5a3420,0,.25);
 for(const k of [-1,1]){cord('hide',[[k*hw*.95,s[1]-.05,s[2]],[k*(hw+.04),s[1]-.62,s[2]+.04]],.012,0x3a2010);ring('iron',k*(hw+.04),s[1]-.68,s[2]+.04,.06,.012,0x2e2a26,PI/2,0,PI/2,10);}
 saBridle(an,.09);}
/* the long, low lizard saddle of the abyssal nomads: a quilted pad along the spine, a high back, stirrups slung wide */
function saLizard(an,hw,pack){const s=an.saddle;saDrape('patSadu',s,hw,1.2,.4,null,{tassels:.14,flat:.7});
 if(!pack){box('hide',0,s[1]+.06,s[2],.42,.1,.7,0x5a3420);box('hide',0,s[1]+.22,s[2]-.36,.4,.3,.07,0x5a3420,0,-.25);
  for(const k of [-1,1]){cord('hide',[[k*hw*.9,s[1],s[2]],[k*(hw+.25),s[1]-.4,s[2]+.05]],.012,0x3a2010);ring('iron',k*(hw+.25),s[1]-.46,s[2]+.05,.06,.012,0x2e2a26,PI/2,0,PI/2,10);}}
 else saPack({saddle:s,pack:s},hw*.85);}
/* ---------------------------------------------------------------- the defs */
function saMount(key,name,seed,fauna,breed,tack,o){const E=KratorFauna.entry(fauna),sc=breed&&E.breeds?E.breeds[breed].scale:1;
 const wExtra=(tack==='pack'||tack==='pack-half'||tack==='pack-full')?1.15:(tack==='pack-empty'?.75:.6);
 const hExtra=tack==='war'?1.6:(tack==='pack-full'?.95:.6);
 return defBuilding({key,name,seed,cls:'life',cat:'corral',kind:fauna,w:E.w*sc+wExtra,d:E.d*sc+.45,h:E.h*sc+hExtra,budget:60000,front:{x:0,z:E.d*sc/2,yaw:0},
 tags:{role:o.role},note:o.note,frag:'kits/fauna (body), kits/desert-nomads (tack)',
 build(p){const e=saFauna(fauna,{variant:p.v|0,breed,pose:'stand',seed:seed+(p.v|0)},p.mode||'idle');const an=e.g.userData.anchors||{};
  if(tack!=='none')e.tack=saCapture(()=>{
   if(tack==='camel'||tack==='war'){saShadad(an,o.hw,tack==='war');saBridle(an,o.bridle||.13);}
   else if(tack==='pack'&&fauna==='dromedary'){saPack(an,o.hw);saBridle(an,o.bridle||.13);}
   else if(tack==='pack-empty'){saHawiya(an,o.hw);saBridle(an,o.bridle||.13,null,true);}
   else if(tack==='pack-half'){saHawiya(an,o.hw);saHalfLoad(an,o.hw);saBridle(an,o.bridle||.13,null,true);}
   else if(tack==='pack-full'){saHawiya(an,o.hw);saFullLoad(an,o.hw);saBridle(an,o.bridle||.13,null,true);}
   else if(tack==='horse')saHorse(an,o.hw);
   else if(tack==='lizard'||tack==='pack'){saLizard(an,o.hw,tack==='pack');saBridle(an,o.bridle||.13);}
  });
  saLife(fauna,{job:o.job,activity:p.activity||'IDLE',band:p.band});}});}
saMount('camel-riding','Riding camel',5601,'dromedary',null,'camel',{hw:.36,role:'riding mount',job:'mount',note:'a riding dromedary under the shadad saddle: the sadu cloth, long tassels, a sheepskin'});
saMount('camel-war','War camel',5602,'dromedary',null,'war',{hw:.36,role:'war mount',job:'war mount',note:'a raider\'s camel: a kilim saddle cloth, the lance in its boot, a round hide shield'});
saMount('camel-pack','Pack camel',5603,'dromedary',null,'pack',{hw:.36,role:'pack',job:'pack',note:'a pack camel: woven bags slung each side, the black tent rolled across the top'});
saMount('camel-pack-empty','Pack camel (empty hawiya)',5607,'dromedary',null,'pack-empty',{hw:.36,role:'pack',job:'pack',note:'a dromedary in halter and empty wooden hawiya crossed A-frame pack saddle over sadu cloth and sheepskin'});
saMount('camel-pack-half','Pack camel (khurj & qirba)',5608,'dromedary',null,'pack-half',{hw:.36,role:'pack',job:'pack',note:'a dromedary under the hawiya pack saddle with stuffed sadu khurj panniers and slung qirba waterskins, top rack open'});
saMount('camel-pack-full','Pack camel (full camp load)',5609,'dromedary',null,'pack-full',{hw:.36,role:'pack',job:'pack',note:'a caravan camel loaded for the march: hawiya, sadu khurj bags, qirba skins, rolled striped bayt roof, folded ruag and lashed tent poles'});
saMount('horse-riding','Riding horse',5604,'horse',null,'horse',{hw:.3,role:'riding mount',job:'mount',note:'an Arab horse under a padded saddle and a sadu cloth: the desert nomads ride horses now and then'});
saMount('lizard-riding','Riding lizard',5605,'riding-lizard','riding','lizard',{hw:.42,bridle:.16,role:'riding mount',job:'mount',note:'the abyssal nomads\' riding lizard under a long, low quilted saddle'});
saMount('lizard-pack','Pack lizard',5606,'pack-lizard',null,'pack',{hw:.55,bridle:.2,role:'pack',job:'pack',note:'the abyssal nomads\' pack lizard under bags and a rolled tent'});
/* #12 Water donkey: uses KratorFauna 'donkey' (kits/fauna/krator-fauna-wild.js), with a 0.70-scaled grey equus fallback if sealed without 'wild' */
{const hasDonkey=!!KratorFauna.entry('donkey'),fk=hasDonkey?'donkey':'horse',scD=hasDonkey?1:.70,ED=KratorFauna.entry(fk);
 defBuilding({key:'donkey-water',name:'Water donkey (qirba panniers)',seed:5614,cls:'life',cat:'corral',kind:fk,
  w:ED.w*scD+.85,d:ED.d*scD+.35,h:ED.h*scD+.35,budget:45000,front:{x:0,z:ED.d*scD/2,yaw:0},
  tags:{role:'pack'},note:'a patient desert donkey carrying twin pairs of bloated goatskin qirba waterskins over a sadu pack pad',
  frag:'kits/fauna (body), kits/desert-nomads (tack)',
  build(p){
   const vUse=hasDonkey?(p.v|0):3;
   const e=saFauna(fk,{variant:vUse,pose:'stand',seed:5614+(p.v|0)},p.mode||'idle',scD);
   const rawAn=e.g.userData.anchors||{},an={};
   for(const k in rawAn)if(Array.isArray(rawAn[k]))an[k]=[rawAn[k][0]*scD,rawAn[k][1]*scD,rawAn[k][2]*scD];
   if(!an.saddle)an.saddle=[0,1.08,-.04];if(!an.pack)an.pack=[0,1.08,-.06];if(!an.bridle)an.bridle=[0,1.22,.82];
   e.tack=saCapture(()=>saDonkeyWaterTack(an,hasDonkey?.21:.22,!hasDonkey));
   saLife(fk,{job:'pack',activity:p.activity||'WORK',band:p.band});}});}
/* ---- the herds (kits/fauna): goats everywhere; sheep and cattle in the desert; emus in the abyss */
function saHerd(key,name,seed,fauna,o){const E=KratorFauna.entry(fauna);
 return defBuilding({key,name,seed,cls:'life',cat:'corral',kind:fauna,w:E.w+.2,d:E.d+.2,h:E.h+.2,budget:20000,front:{x:0,z:E.d/2,yaw:0},tags:{role:'herd'},note:o.note,frag:'kits/fauna',
  build(p){saFauna(fauna,{variant:p.v|0,seed:seed+(p.seed|0)},p.mode||'graze');saLife(fauna,{job:'herd',activity:p.activity||'GRAZE',band:p.band||"the clan's herd"});}});}
saHerd('goat','Desert goat',5610,'goat',{note:'a black goat: milk, meat, the hair woven into the tents'});
saHerd('sheep','Sheep',5611,'sheep',{note:'a fat-tailed sheep of the desert flocks: wool for the sadu, milk, meat'});
saHerd('cattle','Cattle',5612,'cattle',{note:'the desert herders\' cattle, watered at the wells'});
saHerd('emu','Marsh emu',5613,'marsh-emu',{note:'the abyssal nomads\' emus: eggs, meat, feathers'});
/* the meshes: each animal's group at its placement, its tack beside it (unscaled in world frame even if body was scaled) */
function saFlush(parent){for(const e of SA_LIST){const g=e.g;g.matrixAutoUpdate=false;g.matrix.copy(e.world);
 if(e.sc&&e.sc!==1)g.matrix.scale(new THREE.Vector3(e.sc,e.sc,e.sc));
 parent.add(g);
 if(e.tack){const T=new THREE.Group();T.matrixAutoUpdate=false;T.matrix.copy(e.world);parent.add(T);flushBuckets(e.tack,T,true);}}}
FRAME_HOOKS.push(()=>{const t=ANIMU.uTime.value;for(const e of SA_LIST)KratorFauna.animate(e.g,t,e.mode,{phase:e.phase});});
