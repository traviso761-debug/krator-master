// ================================================================= THE KIT: Cyberpunk Yusar ("Scrap Eternian") identity, library families & palette
// [G data]: pure data & arithmetic helpers; no three.js, no DOM, no || numeric defaults.
// Urbanized cyberneticist, drone-rigger & deep-Valley salvager enclaves of Carcosa, Henge, Stil-Wok, Glas-Fir, Brij-Ke & Get-Noth:
//   - Strictly NON-HEXAGONAL massings (0% regular hexagons): rectilinear Metropolis ferroconcrete ribs, cantilevered shipping/stasis
//     container stacks, narrow Dark-Shibuya alley shophouses, L-plan pressurized decon airlocks, Faraday-caged towers & U-court skybridges;
//   - Mutated / Scavenged Eternian Fragments: sawed-off asymmetrical celadon eave slices bolted onto steel angle-brackets,
//     soot-blackened Grundtvig Gothic brick piers & pointed lancet arches backlit by glowing alkali-green hydroponic vats,
//     and ancestor lintel masks veiled in copper Faraday mesh or drilled out for amber/teal optical camera lenses;
//   - High-Voltage & Acid-Rain Gear: woven faradayCopper lightning-mesh exocages, ribbed steatite porcelain insulator stacks,
//     vulcanized pH 2.5 acid-rain rubber aprons, draped catenary HV trunk cables, and forbidden uppercase Latin hazard stencils.
const KIT={
 id:'yusar',
 title:'Cyberpunk Yusar Modular Building Kit',
 pack:'yusar',
 culture:'yusar',
 faction:'Yusar Enclaves (Carcosa and Henge)',
 band:'Carcosa, Henge and the Stil-Wok Quarantine Cordon',
 frag:'kits/yusar',
 ground:0x262a2e,
 groundProc:0x22262a,
 fog:0x7c8a92,
 furnDetail:.68
};

const YSU_DEFAULT_SALVAGE=0.72;
const YSU_ENCLAVES=['carcosa','henge','stil_wok'];

/* Library pack mapping (materials.json -> dist/yusar.tex.yusar.js) */
const SV_LIB={
 vulcan:'vulcan',alloy:'alloy',titanium:'titanium',gunmetal:'gunmetal',
 cont:'cont',corr:'corr',steel:'steel',iron:'iron',lead:'lead',rust:'rust',
 concrete:'concrete',bunker:'bunker',slag:'slag',rubble:'rubble',
 sootBrick:'sootBrick',block:'block',blockB:'blockB',maze:'maze',cutStone:'cutStone',
 copper:'copper',verdigris:'verdigris',steatite:'steatite',
 celadon:'celadon',tile:'tile',alabaster:'alabaster',onyx:'onyx',faces:'faces',
 cable:'cable',tarp:'tarp',planks:'planks',timber:'timber',
 pave:'pave',ground:'ground',
 flag:'tarp',bone:'steatite',plain:'bunker',brass:'copper',room:'planks'
};

const SV_TILE0={
 vulcan:1.8,alloy:1.8,titanium:2.8,gunmetal:1.2,
 cont:2.6,corr:1.3,steel:1.4,iron:1.0,lead:1.1,rust:1.5,
 concrete:2.8,bunker:2.6,slag:2.0,rubble:2.6,
 sootBrick:1.3,block:1.6,blockB:1.6,maze:2.4,cutStone:2.2,
 copper:.9,verdigris:1.4,steatite:.7,
 celadon:2.0,tile:1.3,alabaster:1.1,onyx:1.1,faces:1.0,
 cable:.45,tarp:1.6,planks:1.8,timber:1.6,
 pave:3.2,ground:4.2,
 flag:1.6,bone:.7,plain:2.6,brass:.9,room:1.8
};

const SV_CLOTH={tarp:1,flag:1};
const SV_CUT={
 vulcan:1,alloy:1,titanium:1,gunmetal:1,
 cont:1,corr:1,steel:1,iron:1,lead:1,rust:1,
 concrete:1,bunker:1,slag:1,rubble:1,
 sootBrick:1,block:1,blockB:1,maze:1,cutStone:1,
 copper:1,verdigris:1,steatite:1,
 celadon:1,tile:1,alabaster:1,onyx:1,faces:1,
 cable:1,tarp:1,planks:1,timber:1,
 flag:1,bone:1,plain:1,brass:1,glass:1
};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);

/* Canonical Dark-Shibuya + High-Contrast Lumen Palette (sRGB hex) */
const SVPAL={
 /* Matte Dark Shells & Soot-Blackened Salvage */
 vulcanBlack:[0x17191d,0x14161a,0x1c1f24],
 charcoalWeave:[0x22262c,0x1d2126,0x282d34],
 petrolSlate:[0x273138,0x212a30,0x2e3941],
 bunkerConcrete:[0x3a3e42,0x33373b,0x43484d],
 metroConcrete:[0x484d52,0x40454a,0x50565c],
 anodizedGunmetal:[0x363c44,0x2f353c,0x3e454e],
 sootBrick:[0x2e2b28,0x272421,0x373330],
 sootRelief:[0x343638,0x2d2f31,0x3c3f42],
 sootStone:[0x3d4043,0x35383b,0x45494c],
 slagPlinth:[0x1e2322,0x191d1c,0x252b29],
 /* Faraday Copper, HV Steatite & Mutated Eternian Salvage */
 faradayCopper:[0xbd6029,0xb15824,0xc96930],
 copperBusbar:[0xd47438,0xc86b32],
 oxidizedVerdigris:[0x487a6b,0x3f6d5f,0x528777],
 steatite:[0x7b827e,0x727975,0x858c88],
 pallidPorcelain:[0xd8dad4,0xcecfc9,0xe1e3dd],
 leadApron:[0x525860,0x494f56,0x5b626b],
 arcologyTitanium:[0x8c949c,0x828a92,0x969ea6],
 chippedCeladon:[0x627d70,0x587165,0x6c897b],
 sootTile:[0x2c3234,0x252a2c,0x343b3d],
 rustSalvage:[0x6c422c,0x613a26,0x784a32],
 alabasterStained:[0xc6c0aa,0xbbb5a0,0xd0cab4],
 onyxRelic:[0x1e2126,0x191c20],
 /* Cyberpunk Lumen Accents & Forbidden Pre-Cataclysm Latin Stencils */
 hvAmber:[0xf59e24,0xeb941c,0xffa830],
 leyTeal:[0x1ad4c6,0x15c6b8,0x25e0d2],
 alkaliGreen:[0x58e88c,0x4cdc80,0x66f298],
 veilViolet:[0x9c62e8,0x9056dc,0xa86ef2],
 hazardYellow:[0xe2b42e,0xd6a826],
 stencilWhite:[0xe4e6e0,0xd8dad4],
 /* Cables, Acid Aprons, Floors & Street Slabs */
 cableBlack:[0x181a1e,0x141619,0x1e2126],
 acidApron:[0x1f2428,0x1a1f22,0x262c31],
 catwalkPlank:[0x5a4e42,0x50453a,0x64574a],
 shibuyaSlab:[0x2a2e33,0x24282c,0x31363c],
 enclaveCurb:[0x383d42,0x31363a]
};
function P(k){return jc(pick(SVPAL[k]),.035);}

/* Clamp salvage intensity cleanly to [0, 1], defaulting to YSU_DEFAULT_SALVAGE (0.72) when null/undefined */
function ysuClampSalvage(v){
 if(v==null)return YSU_DEFAULT_SALVAGE;
 const n=+v;
 if(!isFinite(n))return YSU_DEFAULT_SALVAGE;
 return n<0?0:(n>1?1:n);
}

/* Normalize Yusar enclave focus ('carcosa' | 'henge' | 'stil_wok') */
function ysuNormEnclave(e){
 if(e==='carcosa'||e==='henge'||e==='stil_wok')return e;
 return 'carcosa';
}
