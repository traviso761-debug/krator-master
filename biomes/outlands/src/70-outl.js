// ================================================================= OUTLANDS — build
// The kit's public surface (BIOME-API.md). 60-outl-colonies.js places all nine colony types and the three solitary decomposers across
// outl/colonies, outl/basins and outl/decay; this file orders the build and reports.
OUTL.build=function(opt){opt=opt||{};const R=opt.R==null?3200:opt.R,q=opt.quality==null?1:opt.quality;
 const out={R,quality:q};
 Object.assign(out,OUTL.buildColonies(R,q,opt));
 BIO.cur=null;return out;};
OUTL.dress=OUTL.build;
BIO.kitEnd(OUTL);
