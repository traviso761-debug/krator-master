// ================================================================= TWINS — build
// The biome's public surface (BIOME-API.md). The passes live in 60; this file orders them and reports per-species totals.
TWINS.build=function(opt){opt=opt||{};const R=opt.R==null?4800:opt.R,q=opt.quality==null?1:opt.quality;
 const out={R,quality:q,ms:{}},now=()=>performance.now();let t=now();
 BIO.cur='twins/ground';const g=TWINS.buildGround(R,q,opt.box,opt.route,opt.warm,{decoy:!!opt.decoy,brows:opt.brows||null});
 Object.assign(out,g);out.ms.ground=Math.round(now()-t);
 if(opt.oasis){t=now();BIO.cur='twins/oasis';const oa=TWINS.buildOasis(q,opt.oasis);out.ms.oasis=Math.round(now()-t);
  for(const k in oa)out[k]=(out[k]==null?0:out[k])+oa[k];}
 out.bySpecies={
  'fumarole-fern':(out.ferns==null?0:out.ferns)+(out.oasisFerns==null?0:out.oasisFerns),
  'cinder-cushion':(out.cushions==null?0:out.cushions)+(out.oasisCushions==null?0:out.oasisCushions),
  'bobby-sock-sedge':out.sedge==null?0:out.sedge,
  'dwarf-agate-pine':out.pines==null?0:out.pines,
  'brimstone-needles':out.needles==null?0:out.needles,
  'sulfide-lichen':out.sulfideLichen==null?0:out.sulfideLichen,
  'icicle-moss':out.icicleMoss==null?0:out.icicleMoss,
  'brimstone-cup':out.brimstoneCup==null?0:out.brimstoneCup,
  'erebus-lotus':out.erebusLotus==null?0:out.erebusLotus,
  'sinter-stromatolite':out.stromatolite==null?0:out.stromatolite,
  'steam-liverwort':out.liverwort==null?0:out.liverwort,
  'mudpot-samphire':out.samphire==null?0:out.samphire,
  'obsidian-beard':out.obsidianBeard==null?0:out.obsidianBeard,
  'vent-tube-wormwort':out.wormwort==null?0:out.wormwort,
  'pyroduct-bladder':out.pyroBladder==null?0:out.pyroBladder,
  'tarn-quillwort':out.quillwort==null?0:out.quillwort,
  'fumarole-crust':out.fumaroleCrust==null?0:out.fumaroleCrust,
  'agate-heath':out.agateHeath==null?0:out.agateHeath};
 BIO.cur=null;BIO.range=null;BIO.owner=null;BIO.minRange=0;return out;};
TWINS.dress=function(){return null;};   /* nothing grows on a structure in the frost (PLAN.md section 5, zone 5) */
TWINS.tagsOf=function(label){const k=Object.keys(BIO.defs).find(n=>BIO.defs[n].label===label);if(!k)return null;
 const d=BIO.defs[k],sp=TWINS.plantOfItem&&TWINS.plantOfItem[k];
 return{name:d.label,cls:(d.cls||'feature')+' ('+(d.kind||'rock')+')',species:sp?sp.key:null,tags:Object.assign({},sp?sp.tags:TWINS.TAGS)};};
BIO.kitEnd(TWINS);
