// ================================================================= THE KIT: identity, library sets and palette ([G data])
// The Resources kit: world content that belongs to no culture — the 29 geological resource kinds in three grades and their
// natural source formations (lodes, banded iron, bog/laterite pans, alluvial river placers, hydrothermal chimneys & sinters,
// pegmatites, carbonatites, evaporite polygons & salt karst, fumaroles, kimberlites, geodes, pitch lakes, amber banks).
// Runs on core/engine, read in place; building kits read 42r-res-ore.js and 44r-res-nodes.js in place.
const KIT={id:'resources',title:'Resources Kit',pack:'resources',culture:'generic',faction:'none',band:'none',
 frag:'kits/resources',ground:0x8a886e,groundProc:0x7e7c62,fog:0xccd2d0,furnDetail:.6};
const SV_LIB={
 stone:'stone',earth:'earth',sand:'qsand',plain:'stone',brass:'goldm',bone:'alabaster',iron:'ironm',wood:'petrified',rope:'peat',
 sulphur:'sulphur',sulfcrust:'sulfcrust',coal:'coal',tar:'tar',efflor:'efflor',
 malachite:'malachite',azurite:'azurite',quartz:'quartz',mquartz:'mquartz',smoky:'smoky',
 cassiterite:'cassiterite',galena:'galena',gossan:'gossan',ironstone:'ironstone',laterite:'laterite',
 pegmatite:'pegmatite',ferromn:'ferromn',potash:'potash',soda:'soda',tufa:'tufa',
 gypsum:'gypsum',selenite:'selenite',halite:'halite',
 marble:'marble',calacatta:'calacatta',skarn:'skarn',bmarble:'bmarble',
 peridotite:'peridotite',serpentinite:'serpentinite',nephrite:'nephrite',
 sphalerite:'sphalerite',sulfide:'sulfide',schistem:'schistem',turq:'turq',
 magnetite:'magnetite',magsand:'magsand',peat:'peat',bpeat:'bpeat',bog:'bog',
 qsand:'qsand',druze:'druze',alabaster:'alabaster',onyx:'onyx',tepui:'tepui',
 opalmat:'opalmat',opalinlay:'opalinlay',opalsinter:'opalsinter',ammolite:'ammolite',
 blueearth:'blueearth',petrified:'petrified',vbasalt:'vbasalt',columnar:'columnar',
 cobble:'cobble',sinter:'sinter',granite:'granite',gneiss:'gneiss',trinitite:'trinitite',
 goldm:'goldm',copperm:'copperm',ironm:'ironm'
};
const SV_TILE0={
 stone:2.6,earth:2.8,sand:1.8,plain:2.2,brass:.6,bone:1.2,iron:.8,wood:1.1,rope:1.5,
 sulphur:1.5,sulfcrust:1.3,coal:1.4,tar:2.4,efflor:1.6,
 malachite:1.2,azurite:1.1,quartz:1.4,mquartz:1.2,smoky:.9,
 cassiterite:1.3,galena:1.2,gossan:1.8,ironstone:1.8,laterite:2,
 pegmatite:1.4,ferromn:1.3,potash:1.6,soda:1.6,tufa:1.5,
 gypsum:1.7,selenite:.8,halite:1.4,
 marble:1.7,calacatta:1.8,skarn:1.5,bmarble:1.7,
 peridotite:1.6,serpentinite:1.6,nephrite:.9,
 sphalerite:1.1,sulfide:1.3,schistem:1.8,turq:.85,
 magnetite:1.4,magsand:1.5,peat:1.5,bpeat:1.4,bog:1.5,
 qsand:1.8,druze:.45,alabaster:1.3,onyx:1.1,tepui:2.2,
 opalmat:1.4,opalinlay:.55,opalsinter:1.3,ammolite:.75,
 blueearth:1.6,petrified:1.1,vbasalt:1.8,columnar:1.8,
 cobble:1.8,sinter:1.5,granite:2.2,gneiss:2,trinitite:1.2,
 goldm:.6,copperm:.7,ironm:.8
};
const SV_CLOTH={flag:1};
const SV_CUT={};
const KIT_FALLBACK=[];
const SVPAL={
 stone:[0x8e8a80,0x848078,0x969288,0x7c7870],stoneD:[0x5a5650,0x504c46,0x646058],
 earth:[0x8a6c4e,0x7a5e42,0x947658],wood:[0x6e5238,0x604630],woodD:[0x3a2a20,0x30221a],
 rope:[0x9a7e50,0x8e7246],iron:[0x383430,0x2c2824],brass:[0xd0a23c,0xc09230],
 flame:[0xffb04a],ember:[0xff6a1a]
};
function P(k){return jc(pick(SVPAL[k]),.05);}
