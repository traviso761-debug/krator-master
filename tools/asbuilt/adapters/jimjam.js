// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/jimjam.js: Jimjam (settlements/jimjam, dist/jimjam.html: the city target). Its palace, temples and
// landmarks are furnished room by room in targets/city/90-jj-interiors.js (JJ_INTERIORS: ROOM({id: <unit>.<room>, building,
// kind, poly and doors in world metres, y, h, level}) through KratorInteriors.furnishRoom, which xanadu.init.js keeps). The
// storeys are joined only by the stairs it registers in core/walk (KWALK.strip, tag 'stair'), which the base's walkStairs
// links. The page is not built on Xanadu's chunk groups, so the walls are every mesh but furniture ('jj_interiors_furniture_
// root'), door leaves, glow cards and the ground (the base's generic classify). A large page: run with --index-per-unit.
window.ASBUILT_XA={name:'Jimjam',classify:'generic',unitName:u=>u.replace(/^jj[._]/,'')};