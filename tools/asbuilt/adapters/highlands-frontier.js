// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/highlands-frontier.js: the Highlands kit's frontier page (kits/highlands, dist/highlands-frontier.html;
// PLAN-FRONTIER.md HF2). Every homestead's rooms are HLFR_MOD.interior's explicit rooms (a room per cell storey), instantiated
// and furnished at the house's placement by targets/frontier/94f-hlfr-furnish.js through KratorInteriors.furnishRoom (kept by
// xanadu.init.js in world metres). The tower storeys are joined by their ladder fixtures. The walls are every mesh but
// furniture, door leaves, glow cards and the ground (the base's generic classify).
window.ASBUILT_XA={name:'Highlands frontier',classify:'generic'};
