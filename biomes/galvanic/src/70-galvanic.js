// ================================================================= GALVANIC — build (BIOME-API.md)  [G data]
// The kit's public surface. A host orders its own passes (88-host-place.js: STATION_BUILD): the battery's 18 native species (GALV.place), the Rift's
// savannah trees on neutral hills past the acid (87-host-kin.js, read in place). Stature inside the acid zone is strictly <= 3.2 m (millennial cathodic accretion).
GALV.build=function(opt){opt=opt||{};const R=opt.R==null?2500:opt.R,q=opt.quality==null?1:opt.quality;BIO.cur='galvanic/strand';
 const out=Object.assign({R,quality:q},GALV.place(R,q,opt));BIO.cur=null;return out;};
GALV.canopyH=function(x,z,opt){if(!opt)return 1;if(opt.hat!=null&&opt.hat>=.2)return 0;if(opt.pH!=null&&opt.pH>=4.8)return 0;
 return opt.brine?3.1:opt.terrace?2.6:.95;};
BIO.kitEnd(GALV);
