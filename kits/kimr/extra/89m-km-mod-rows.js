/* ================================================================= KIMR: modular showcase rows (89m, --modular)
   [G data]. Prepends four modular pueblo rows (lesser knob houses, clan haws compounds, greidhaws / Hawrog wings, and
   plinth-free mesa-bench blocks) without altering src/89-rows.js. */
if (typeof FAMILIES !== 'undefined' && Array.isArray(FAMILIES)) {
  FAMILIES.unshift(
    { name: 'Modular Kimr — lesser / knob houses (deed-takings, 2-3 st)',
      keys: [0, 1, 2, 3].map(v => ({ key: 'km-mod-lesser', o: { v } })) },
    { name: 'Modular Kimr — clan haws (U, court & L on rock plinths, 3-4 st)',
      keys: [0, 1, 2, 3].map(v => ({ key: 'km-mod-haws', o: { v } })) },
    { name: 'Modular Kimr — greidhaws / Hawrog wings (kaolin wash, Aurochs crest, 4-5 st)',
      keys: [0, 1, 2].map(v => ({ key: 'km-mod-greidhaws', o: { v } })) },
    { name: 'Modular Kimr — mesa-bench blocks (plinth-free mode across standings)',
      keys: [
        { key: 'km-mod-bench', o: { v: 0, standing: 'lesser' } },
        { key: 'km-mod-bench', o: { v: 1, standing: 'haws' } },
        { key: 'km-mod-bench', o: { v: 2, standing: 'haws' } },
        { key: 'km-mod-bench', o: { v: 3, standing: 'greidhaws' } }
      ] }
  );
}
