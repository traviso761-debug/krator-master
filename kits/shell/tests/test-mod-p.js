#!/usr/bin/env node
/* Shell's adoption of core/modhouse P1-P11 (kits/shell/mod-p.js), checked by core/modhouse/kit-p.js: the record
   digest the same with the helpers loaded, the seed menu (P3) as the drawer seeds it and as kit_pack and kit_rooms pack it, and
   each proposal on SHLMOD's houses. node kits/shell/tests/test-mod-p.js */
'use strict';
require('../../../core/modhouse/kit-p.js').run(require.resolve('../mod-p.js'));
