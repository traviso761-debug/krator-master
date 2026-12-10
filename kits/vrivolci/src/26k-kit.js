// ================================================================= THE KIT: Free Giants / Vrivolci (`culture: 'vrivolci'`)
// Tallwalls (Talodunon / Da-Talwal) on the Greenstep flood-basalt staircase (biomes/greenstep/PLAN.md; lore/tongues-of-krator.html):
// Gaulish / Talovolci conical fern/reed thatch roofs, crossed gable horns, murus gallicus tier-cedar cribbing, checked breacan
// wool banners, bronze Freedman's Torcs, and clockwise (+1) spirals overlaid onto battered Dalab cyclopean/trilithon massing
// and Shumari battered ishigaki + horizontal ablaq (flood-basalt, cream travertine, crimson ironstone) substrates.
// Dual-scale Giant (4.45 m) + human runaway freedman (2.20 m) portals & compound stairs; 100% warm hearth/forge lighting.
const KIT={id:'vrivolci',title:'Free Giants (Vrivolci) Kit',pack:'vrivolci',culture:'vrivolci',faction:'Free Giants and Runaways of Tallwalls',
 band:'the Greenstep flood-basalt terraces',frag:'kits/vrivolci',ground:0x4b583d,groundProc:0x455237,fog:0xc6d0c8,furnDetail:.6,interiorsDefaultOn:true};

/* Dual-scale Free Giant (3.2-3.8 m four- and two-armed Giants) & escaped human freedman clearance constants */
const VR_GIANT_DOOR=4.45;
const VR_GIANT_MIN_DOOR=4.2;
const VR_GIANT_VAULT=5.4;
const VR_GIANT_MIN_VAULT=5.0;
const VR_HUMAN_DOOR=2.20;
const VR_HUMAN_MAX_DOOR=2.95;
const VR_STAIR_MIN_W=2.8;

/* Architectural substrate-and-dress style vocabulary */
const VR_STYLES={dalabGaul:'dalab-gaulish',shumariGaul:'shumari-gaulish',murusBasalt:'murus-basalt',freedman:'freedman'};

/* Library pack mapping (materials.json -> tex/ -> 26-matlib-pack.js) */
const SV_LIB={
 basalt:'basalt',rubble:'rubble',travertine:'travertine',ironstone:'ironstone',tuff:'tuff',chiselled:'chiselled',
 rammed:'rammed',dalabFret:'dalabFret',
 cedar:'cedar',timber:'timber',carvedWood:'carvedWood',endgrain:'endgrain',tarred:'tarred',cork:'cork',wicker:'wicker',daub:'daub',
 thatch:'thatch',slate:'slate',turf:'turf',paving:'paving',cobble:'cobble',
 tartan:'tartan',triskele:'triskele',ogham:'ogham',chitin:'chitin',
 bronze:'bronze',bronzeCast:'bronzeCast',gold:'gold',iron:'iron',earth:'earth',bone:'bone',
 flag:'tartan',plain:'travertine',brass:'bronze',stone:'rubble',wood:'cedar',sand:'earth',room:'tuff'
};
const SV_TILE0={
 basalt:1.8,rubble:2.4,travertine:2.0,ironstone:1.8,tuff:2.2,chiselled:1.6,
 rammed:2.4,dalabFret:1.6,
 cedar:1.6,timber:1.8,carvedWood:1.4,endgrain:.8,tarred:1.8,cork:1.4,wicker:1.1,daub:1.8,
 thatch:1.8,slate:1.5,turf:2.0,paving:2.2,cobble:2.0,
 tartan:1.2,triskele:1.1,ogham:1.2,chitin:.9,
 bronze:.9,bronzeCast:.9,gold:.8,iron:.9,earth:3.2,bone:.6,
 flag:1.2,plain:2.0,brass:.9,stone:2.4,wood:1.6,sand:3.2,room:2.2
};
const SV_CLOTH={flag:1,tartan:1};
const SV_CUT={
 basalt:1,rubble:1,travertine:1,ironstone:1,tuff:1,chiselled:1,rammed:1,dalabFret:1,
 cedar:1,timber:1,carvedWood:1,endgrain:1,tarred:1,cork:1,wicker:1,daub:1,
 thatch:1,slate:1,turf:1,tartan:1,triskele:1,ogham:1,chitin:1,
 bronze:1,bronzeCast:1,gold:1,iron:1,bone:1,
 flag:1,plain:1,brass:1,glass:1,stone:1,wood:1,sand:1
};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);

/* Flood-basalt, cream travertine, crimson ironstone, Dalab ochre earth, tier-cedar, Gaulish tartan & warm firelight palette */
const SVPAL={
 basalt:[0x32353c,0x2c2f36,0x3a3d45],
 basaltDark:[0x202228,0x1b1d22],
 rubble:[0x3f4249,0x383b42,0x474a52],
 travertine:[0xd8cdb8,0xdfd5c1,0xd0c4ae],
 travShade:[0xc0b49d,0xb6aa93],
 ironstone:[0x7e2d28,0x88332e,0x732823],
 tuff:[0x9c9280,0x928876],
 rammed:[0x946a4c,0x8a6144,0x9e7354],
 dalabFret:[0xb89c78,0xa88c68],
 cedar:[0x6e472b,0x784e30,0x644026],
 cedarDark:[0x462d1b,0x3d2617],
 cedarPale:[0x9c7650,0xa68058],
 timber:[0x563c29,0x4d3524],
 tarred:[0x28221f,0x211c19],
 cork:[0x8c6844,0x805e3c],
 wicker:[0x9c8052,0x907448],
 daub:[0xd8cab0,0xcfc0a4],
 thatch:[0x9e8c60,0x948256,0xa89669],
 thatchFern:[0x647842,0x5a6e3a],
 slate:[0x444b54,0x3c434b],
 turf:[0x4c6636,0x435c2f],
 tartan:[0xa63628,0xd8b634,0x314e86],
 weld:[0xd8b634,0xcfa92c],
 woad:[0x314e86,0x2a4476],
 madder:[0xa63628,0x963023],
 chitin:[0x3e2c24,0x34241d],
 bronze:[0xb4822e,0xbe8c34,0xa87828],
 bronzeDark:[0x74541e,0x684b1a],
 gold:[0xdca834,0xe6b23c],
 iron:[0x3b3e43,0x32353a],
 bone:[0xdfd6c3,0xd5ccb8],
 paving:[0x827c70,0x787266,0x8c867a],
 cobble:[0x565854,0x4d4f4b],
 earth:[0x546042,0x4b563a],
 glass:[0x334048,0x3b4952],
 glassAmber:[0xe0a242,0xeab050],
 glassLit:[0xf6cf84],
 flame:[0xffa63c],
 ember:[0xff6822]
};
function P(k){return jc(pick(SVPAL[k]),.04);}

/* Pure [G data] clockwise (+1) outward spiral curve sampler */
function vrSpiralPoints(R,turns,steps,hand){
 const n=steps==null?26:steps;
 const tMax=turns==null?2.2:turns;
 const h=hand==null?1:hand;
 const out=[];
 for(let i=0;i<=n;i++){
  const u=i/n;
  const r=R*(.08+.92*u);
  const a=-h*u*tMax*Math.PI*2;
  out.push({u,r,x:Math.cos(a)*r,y:Math.sin(a)*r});
 }
 return out;
}

/* Validate clockwise (+1) Vrivolci spirals ("Dagod no si wi; spirla si wi" — 100% right-handed across Tallwalls) */
const VR_SPIRALS=[];
function vrSpiralValid(rec){
 if(!rec||typeof rec.r!=='number'||rec.r<=0||typeof rec.turns!=='number'||rec.turns<.8)return false;
 return rec.hand===1;
}

/* Validate warm hearth/rille-forge/oil lighting (rejects cold teal/blue Dalab God-light where b >= r or g > r*1.05) */
function vrLightValid(halo){
 if(!halo||typeof halo.r!=='number'||typeof halo.g!=='number'||typeof halo.b!=='number')return false;
 return halo.r>halo.g&&halo.g>halo.b&&halo.r>=.45&&halo.b<.55;
}

/* Validate Giant (>= 4.2 m door, >= 5.0 m vault), human freedman (< 3.0 m door), and dualScale (BOTH Giant & human doors!) */
function vrDualScaleValid(s){
 if(!s)return false;
 if(s.solidMarker)return !s.giant&&!s.dualScale&&s.doors.length===0&&s.vaultH===0;
 const unlocked=s.doors.filter(d=>!d.locked);
 if(!unlocked.length)return false;
 if(s.dualScale){
  if(!s.giant||(s.vaultH==null?0:s.vaultH)<VR_GIANT_MIN_VAULT)return false;
  const hasGiant=unlocked.some(d=>d.h>=VR_GIANT_MIN_DOOR);
  const hasHuman=unlocked.some(d=>d.h>=1.95&&d.h<=VR_HUMAN_MAX_DOOR);
  return hasGiant&&hasHuman;
 }
 if(s.giant){
  if((s.vaultH==null?0:s.vaultH)<VR_GIANT_MIN_VAULT)return false;
  return unlocked.some(d=>d.h>=VR_GIANT_MIN_DOOR);
 }
 return (s.vaultH==null?0:s.vaultH)>=3.0&&unlocked.every(d=>d.h>=1.95&&d.h<=VR_HUMAN_MAX_DOOR);
}
