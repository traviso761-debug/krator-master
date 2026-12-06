/* ================================================================= WARDEN CLIFF: modular showcase rows (89m, --modular)
   [G data]. Prepends four modular South Rim cliff-pueblo rows without altering src/89-rows.js. */
if (typeof FAMILIES !== 'undefined' && Array.isArray(FAMILIES)) {
  FAMILIES.unshift(
    { name: 'Modular Warden — world-riser blocks (cliff-free mode across standings)',
      keys: [
        { key: 'wd-mod-riser', o: { v: 0, standing: 'ledge' } },
        { key: 'wd-mod-riser', o: { v: 1, standing: 'alcove' } },
        { key: 'wd-mod-riser', o: { v: 2, standing: 'civic' } }
      ] },
    { name: 'Modular Warden — ledge & stilt-gallery dwellings (ochre cedar shingles)',
      keys: [0, 1, 2].map(v => ({ key: 'wd-mod-ledge', o: { v } })) },
    { name: 'Modular Warden — overhang cliff-pueblos (Mesa Verde rooms, kivas & gavaksas)',
      keys: [0, 1, 2].map(v => ({ key: 'wd-mod-alcove', o: { v } })) },
    { name: 'Modular Warden — civic bridgehead compounds (chaitya portals, kivas & 8-sided glazed roofs)',
      keys: [0, 1, 2].map(v => ({ key: 'wd-mod-civic', o: { v } })) }
  );
}
