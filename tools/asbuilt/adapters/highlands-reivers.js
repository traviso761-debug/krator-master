// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/highlands-reivers.js: the Highlands kit's Reivers page (kits/highlands, dist/highlands-reivers.html;
// PLAN-REIVERS.md R4). Every house's rooms are RVMOD.interior's explicit rooms (a room per cell storey), instantiated
// and furnished at the house's placement by targets/reivers/94f-hlrv-furnish.js through KratorInteriors.furnishRoom (kept by
// xanadu.init.js in world metres). The tower storeys are joined by their ladder fixtures. The walls are every mesh but
// furniture, door leaves, glow cards and the ground (the base's generic classify).
window.ASBUILT_XA={name:'Highlands Reivers',classify:'generic'};
