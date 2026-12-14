# openworld/outposts: port audit

*Written by hand: `tools/audit_port.py` tags builds, and this folder is shared open-world data, not a build. Keep the row
current when a fragment is added; `tools/check_port.py openworld/outposts` (a `tools/test_all.py` step) lints it.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` · `[G native]` · `[web]` host code · `[draw]` a three.js builder.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/10-outposts-registry.js` | 23.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the player's settlements (KOUTPOST): records, the op log, the founding rule, refs across to the NPC world, candidates; reads KRAND and KSPACE; GDScript twin to come (PLAN.md section 11) |
| `src/20-outposts-houses.js` | 12.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | the player's houses (KOHOUSE; core/modhouse P8): house ops on the same op log, their rules, the bill of goods; reads KRAND, KOUTPOST and core/modhouse's draw list; GDScript twin godot/krator/modhouse/kmod_builder.gd |
| `src/22-outposts-furniture.js` | 20.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | furniture in the player's houses (KOFURN): place from an inventory or a store, build in place with goods and labour, the room rules; reads KRAND, KOUTPOST, KOHOUSE and core/modhouse's draw list; GDScript twin godot/krator/modhouse/kmod_furniture.gd |
