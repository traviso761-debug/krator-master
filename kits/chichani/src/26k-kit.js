// ================================================================= THE KIT: Archaic Shim & Chichani Homelands identity, library families & palette
// [G data]: pure data & arithmetic helpers; no three.js, no DOM, no || numeric defaults.
// Ancestral Chichani homeland around Lake of Shim and the SW lowlands (LORE.md §6.12, settlements/shim/PLAN.md):
//   - Battered rounded-arris warm tuff/ashlar & wet dark Deccan basalt masonry with recessed Blitrit crimson key-fret friezes;
//   - Monumental inward-battered basalt/bronze keyhole/horseshoe portal collars, three-strip blood-reed clan banners & pithoi urns;
//   - Emerald moss, lichen & lakeside fern dressing along stepped corbels and sunken kund water-courts with carved beast spouts;
//   - Lathe-turned Hoysala multi-flanged basalt pillars, swooping concave horned roofs, tapered chevron-banded clan drums,
//     scalloped verdigris-copper nymphaeum shell vaults with giant circular radial oculi, and ribbed rekha-amalaka Sun spires.
const KIT={
 id:'chichani',
 title:'Archaic Shim and Chichani Homelands Kit',
 pack:'chichani',
 culture:'voth',
 faction:'Vothic Kingdom (Chichani)',
 band:'Lake of Shim and the SW lowlands',
 frag:'kits/chichani',
 ground:0x586648,
 groundProc:0x4e5a40,
 fog:0xbac8bc,
 furnDetail:.65
};

const CH_DEFAULT_MOSS=0.45;
const CH_SHRINE_MOSS=0.80;

/* Library pack mapping (materials.json -> dist/chichani.tex.chichani.js) */
const SV_LIB={
 basalt:'basalt',basaltPol:'basaltPol',ashlar:'ashlar',sandstone:'sandstone',travertine:'travertine',
 tuff:'tuff',oldwall:'oldwall',rubble:'rubble',banco:'banco',stucco:'stucco',
 carved:'carved',relief:'relief',frieze_red:'frieze_red',crimson:'crimson',blitrit:'blitrit',damask:'damask',
 bronze:'bronze',gilt:'gilt',iron:'iron',verdigris:'verdigris',scale:'scale',
 jade:'jade',tileGreen:'tileGreen',mosaic:'mosaic',wood:'wood',beam:'beam',
 thatch:'thatch',cloth:'cloth',banner:'banner',kilim:'kilim',moss:'moss',
 sun_medallion:'sun_medallion',jali:'jali',paving:'paving',cobble:'cobble',earth:'earth',
 flag:'banner',bone:'travertine',plain:'tuff',brass:'bronze',stone:'ashlar',timber:'beam',sand:'earth',room:'oldwall'
};

const SV_TILE0={
 basalt:2.0,basaltPol:1.8,ashlar:2.6,sandstone:2.4,travertine:2.4,
 tuff:2.0,oldwall:2.6,rubble:3.0,banco:2.6,stucco:2.6,
 carved:1.2,relief:1.8,frieze_red:1.8,crimson:1.2,blitrit:1.2,damask:1.5,
 bronze:.9,gilt:1.0,iron:1.0,verdigris:1.8,scale:1.0,
 jade:1.6,tileGreen:1.8,mosaic:1.8,wood:1.6,beam:1.5,
 thatch:1.8,cloth:1.4,banner:1.1,kilim:1.6,moss:1.6,
 sun_medallion:1.6,jali:1.0,paving:2.8,cobble:2.4,earth:2.8,
 flag:1.1,bone:2.4,plain:2.0,brass:.9,stone:2.6,timber:1.5,sand:2.8,room:2.6
};

const SV_CLOTH={cloth:1,banner:1,kilim:1,flag:1};
const SV_CUT={
 basalt:1,basaltPol:1,ashlar:1,sandstone:1,travertine:1,tuff:1,oldwall:1,rubble:1,banco:1,stucco:1,
 carved:1,relief:1,frieze_red:1,crimson:1,blitrit:1,damask:1,bronze:1,gilt:1,iron:1,verdigris:1,scale:1,
 jade:1,tileGreen:1,wood:1,beam:1,thatch:1,cloth:1,banner:1,kilim:1,moss:1,
 sun_medallion:1,jali:1,plain:1,brass:1,bone:1,glass:1,flag:1,stone:1,timber:1
};
const KIT_FALLBACK=[];
const KIT_HAS=k=>KMAT.mode==='lib'&&!!KMAT.packed(KIT.pack,k);

/* Archaic Shim & Chichani Homelands palette (sRGB hex) */
const SVPAL={
 basalt:[0x3a3e40,0x333739,0x424749],
 basaltDark:[0x25282a,0x1f2224],
 basaltWet:[0x2b302e,0x313734],
 ashlar:[0xcac0ae,0xd2c8b6,0xc1b7a4],
 tuff:[0xd5c8b2,0xdcd0ba,0xccc0aa],
 tuffWarm:[0xcbb89d,0xc2ae92],
 travertine:[0xded5c3,0xe5dccb,0xd5ccb9],
 sandstone:[0xc49a72,0xba9068,0xcea47c],
 sandstoneRed:[0xa86b4c,0x9e6244],
 stucco:[0xe3ded2,0xdad4c7],
 banco:[0xb59e84,0xab947a],
 crimson:[0x8e2422,0x9a2a27,0x821e1c],
 blitrit:[0x5a1d4c,0x682358,0x4d1841],
 blitritDeep:[0x3f1236,0x49163e],
 ochre:[0xd4b27c,0xcba872,0xdec08a],
 bronze:[0x7e683e,0x735e37,0x8a7346],
 bronzeDark:[0x52452b,0x483c25],
 brassWorn:[0xa8893c,0x9c7e35,0xb49444],
 gilt:[0xc49a2c,0xb88f26],
 iron:[0x343639,0x2c2e31],
 verdigris:[0x4f8f7c,0x468471,0x599a86],
 verdigrisLight:[0x6eb09b,0x63a490],
 jade:[0x2f7466,0x28685b,0x378071],
 slate:[0x464d54,0x3e454b],
 wood:[0x594230,0x4f3a29,0x634a36],
 woodDark:[0x3a2b1f,0x31241a],
 reed:[0xa89264,0x9e885b,0xb29c6e],
 reedBlood:[0x76233b,0x842943,0x681d33],
 moss:[0x487834,0x3f6d2c,0x53863c],
 mossBright:[0x5c943e,0x669e46],
 mossDark:[0x2f5222,0x365c27],
 ceramic:[0xa46d4b,0x9a6443,0xae7653],
 paving:[0x7d786d,0x736e64,0x878276],
 cobble:[0x5e6056,0x55574d],
 water:[0x2b4c46,0x25433e],
 waterJet:[0x9ec8c2,0xb2dad4],
 glassTeal:[0x3c8c96,0x489aa4],
 glassGold:[0xd89e3a,0xe2aa46],
 glassCrimson:[0xa8323c,0xb63b46],
 flame:[0xffaa42],
 ember:[0xff6e28]
};
function P(k){return jc(pick(SVPAL[k]),.04);}

/* Clamp moss dial cleanly to [0, 1], defaulting to CH_DEFAULT_MOSS (0.45) when null/undefined */
function chClampMoss(v){
 if(v==null)return CH_DEFAULT_MOSS;
 const n=+v;
 if(!isFinite(n))return CH_DEFAULT_MOSS;
 return n<0?0:(n>1?1:n);
}

/* Curvilinear rekha-deula sanctuary spire radius profile: u in [0, 1] -> half-width fraction of base R */
function chRekhaProfile(u){
 const cl=u<0?0:(u>1?1:u);
 if(cl<=.22)return 1-.04*(cl/.22);
 const s=(cl-.22)/.78;
 return .96*(1-.62*Math.pow(s,1.48));
}
