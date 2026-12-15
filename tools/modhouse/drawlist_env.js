/* tools/modhouse/drawlist_env.js: core/rand, core/modhouse and its draw list (70) as globals, for the node adapters and tests */
'use strict';
const path = require('path');
module.exports = function (ROOT) {
  require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
  globalThis.KRAND = globalThis.KRAND || global.KRAND;
  globalThis.KMODHOUSE = globalThis.KMODHOUSE || require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
  return require(path.join(ROOT, 'core', 'modhouse', '70-modhouse-drawlist.js'));
};
