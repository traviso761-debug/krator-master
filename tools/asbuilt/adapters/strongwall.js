// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/strongwall.js: Strongwall's fort (settlements/strongwall, dist/strongwall.html: the fort target). The page
// is Xanadu's; its interiors (settlements/xanadu/src/89y-xa-interiors.js) are on by default here (targets/fort/89xs-sw-interiors.js),
// and the fort's rooms are kits/xanadu 80g's set `xanadu-fort`, kept from KratorInteriors.sets.furnish in world metres. The walls
// are the base's: the kit's items in the chunk and interior groups.
window.ASBUILT_XA={name:'Strongwall\'s fort',unitName:u=>u.replace(/^fort_/,'the fort\'s ')};
