// ================================================================= THE KIT: Talovolci identity, library families, palette, and spiral/clearance contracts
// Southern Highlands Cloud Giants (2.3-2.6 m, ~1.42x human; culture `talovolci`, kits/talovolci/PLAN.md):
// Gaulish roundhouses & murus gallicus timber-laced stone ramparts for common/rural tiers, stratified with Gallo-Roman / Izani
// coursed sandstone ashlar, brick-banded arcades, terracotta pantile ambulatories, concentric fanum temples, and clockwise (+1)
// spirla & La Tene triskele emblems + Ogham edge-notched stave piers. Default-ON furnished interiors (`interiorsDefaultOn: true`).
const KIT={id:'talovolci',title:'Talovolci Kit',pack:'talovolci',culture:'talovolci',faction:'Talovolci Clans of the Cloud Highlands',
 band:'the southern cloud highlands',frag:'kits/talovolci',ground:0x526244,groundProc:0x4c5c3e,fog:0xcad6d2,furnDetail:.6,interiorsDefaultOn:true};

/* Cloud Giant clearance constants (2.3-2.6 m two-armed Giants: clear portals >= 3.0 m, habitable vaults/eaves >= 3.6 m) */
const TV_GIANT_DOOR=3.25;
const TV_GIANT_MIN_DOOR=3.0;
const TV_GIANT_VAULT=4.0;
const TV_GIANT_MIN_VAULT=3.6;
const TV_STAIR_MIN_W=2.0;

/* Architectural tier/style vocabulary */
const TV_STYLES={gaulish:'gaulish',murus:'murus',izani:'izani',sacred:'sacred'};

/* Library pack mapping (materials.json -> tex/ -> 26-matlib-pack.js) */
const SV_LIB={
 granite:'granite',rubble:'rubble',basalt:'basalt',ashlar:'ashlar',marble:'marble',chiselled:'chiselled',
 brickBand:'brickBand',pantile:'pantile',slate:'slate',thatch:'thatch',turf:'turf',
 oak:'oak',carvedWood:'carvedWood',endgrain:'endgrain',tarred:'tarred',wicker:'wicker',
 daub:'daub',plaster:'plaster',paving:'paving',cobble:'cobble',mosaic:'mosaic',
 tartan:'tartan',triskele:'triskele',ogham:'ogham',
 bronze:'bronze',bronzeCast:'bronzeCast',gold:'gold',iron:'iron',earth:'earth',bone:'bone',
 flag:'tartan',plain:'plaster',brass:'bronze',stone:'rubble',wood:'oak',sand:'earth',room:'daub'
};
const SV_TILE0={
 granite:2.2,rubble:2.0,basalt:2.2,ashlar:2.0,marble:2.2,chiselled:1.6,
 brickBand:1.8,pantile:1.6,slate:1.5,thatch:1.8,turf:2.0,
 oak:1.8,carvedWood:1.4,endgrain:.8,tarred:1.8,wicker:1.1,
 daub:1.8,plaster:2.0,paving:2.2,cobble:2.0,mosaic:1.6,
 tartan:1.2,triskele:1.1,ogham:1.2,
 bronze:.9,bronzeCast:.9,gold:.8,iron:.9,earth:3.2,bone:.6,
 flag:1.2,plain:2.0,brass:.9,stone:2.0,wood:1.8,sand:3.2,room:1.8
};
const SV_CLOTH={flag:1,tartan:1};
const SV_CUT={
 granite:1,rubble:1,basalt:1,ashlar:1,marble:1,chiselled:1,brickBand:1,pantile:1,slate:1,thatch:1,turf:1,
 oak:1,carvedWood:1,endgrain:1,tarred:1,wicker:1,daub:1,plaster:1,mosaic:1,
 tartan:1,triskele:1,ogham:1,bronze:1,bronzeCast:1,gold:1,iron:1,bone:1,
 flag:1,plain:1,brass:1,glass:1,stone:1,wood:1,sand:1
};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);

/* Highland granite, oak, golden daub, weld/woad/madder tartan, cast bronze & Gallo-Izani sandstone/pantile palette */
const SVPAL={
 granite:[0x757874,0x6c706b,0x7f827d],
 rubble:[0x626660,0x595d57,0x6b6f69],
 basalt:[0x3a3d42,0x33363b],
 ashlar:[0xd8c8a8,0xe0d1b2,0xcfbf9f],
 ashlarShade:[0xc0b092,0xb6a688],
 chiselled:[0xd4c8ae,0xc9bd9f],
 marble:[0xe6dfd0,0xded7c8],
 brickBand:[0xb2543c,0xa84c35],
 pantile:[0xb85838,0xc2603e,0xad5032],
 slate:[0x464e56,0x3f464e,0x4e5760],
 thatch:[0xa89262,0x9e8858,0xb29c6b],
 thatchMoss:[0x6c7e48,0x627440],
 turf:[0x4f6838,0x465e32],
 oak:[0x6e4f34,0x64472e,0x78573a],
 oakDark:[0x463222,0x3d2b1d],
 oakPale:[0x9c7c56,0xa6865e],
 tarred:[0x2a2420,0x231e1b],
 wicker:[0x9c8052,0x907548],
 daub:[0xdccfb4,0xd4c6aa,0xe3d7be],
 plaster:[0xe2d4b8,0xd9cba0],
 weld:[0xd8b636,0xcfa92e],
 woad:[0x325088,0x2b4678],
 madder:[0xa6382a,0x983225],
 tartan:[0xc89a38,0xa6382a,0x325088],
 bronze:[0xa87c34,0xb2863a,0x9c722e],
 bronzeDark:[0x6e5022,0x62471e],
 gold:[0xd8a832,0xe2b23a],
 iron:[0x3c3e42,0x333538],
 bone:[0xe0d7c4,0xd6cdba],
 paving:[0x868276,0x7c786c,0x908c80],
 cobble:[0x64685c,0x5b5f54],
 mosaic:[0xd4c4a4,0xc8b694],
 earth:[0x5e6648,0x555d40],
 glass:[0x34464e,0x3d5058],
 glassAmber:[0xdca242,0xe6b050],
 glassLit:[0xf4ce86],
 flame:[0xffa63e],
 ember:[0xff6c24]
};
function P(k){return jc(pick(SVPAL[k]),.04);}

/* Pure [G data] spiral curve sampler: hand = +1 turns clockwise outward (canonical Talovolci spirla); -1 is Levtonemetos taboo */
function tvSpiralPoints(R,turns,steps,hand){
 const n=steps==null?28:steps;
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

/* Validate a placed spiral emblem record {key, hand, r, turns} against the Southern Highlands clockwise rule */
const TV_SPIRALS=[];
function tvSpiralValid(rec){
 if(!rec||typeof rec.r!=='number'||rec.r<=0||typeof rec.turns!=='number'||rec.turns<.8)return false;
 const want=rec.key==='tv_mirror_omen_shrine'?-1:1;
 return rec.hand===want;
}

/* Validate Cloud Giant clearance on a placed Talovolci building summary {key, solidMarker, vaultH, doors} */
function tvGiantValid(s){
 if(!s)return false;
 if(s.solidMarker)return s.doors.length===0&&s.vaultH===0;
 const unlocked=s.doors.filter(d=>!d.locked);
 if(!unlocked.length)return false;
 if((s.vaultH==null?0:s.vaultH)<TV_GIANT_MIN_VAULT)return false;
 return unlocked.every(d=>d.h>=TV_GIANT_MIN_DOOR);
}
