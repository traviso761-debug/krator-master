# Wooden docks: source and licence

**Source:** *Modular Wooden Docks* by loafbrr (`WoodenDockSet_Godot.zip`, the Godot edition, downloaded by the owner
2026-12-15), https://loafbrr.itch.io/wooden-docks (also on OpenGameArt, https://opengameart.org/content/modular-wooden-docks).

**Licence:** CC0 1.0 Universal (public domain dedication), as the itch.io and OpenGameArt listings state (the zip itself
carries no licence file; the author confirmed CC0 in the itch.io comments). https://creativecommons.org/publicdomain/zero/1.0/.
No attribution is required; we credit the author anyway.

**Taken:** all 139 pieces of the pack's `Glb/WoodenDockSet.glb` (floors on a 4 m grid, the pier decks, the 2 m support
frames, blocks and posts, stairs, the dock-house walls, doors, windows and two roofs, boats, bollards, fences, lanterns
and props), split one glTF each by `../tools/split_glb.py` (the root moved to the origin; the GLB carries no maps).
Krator retextures them from the material library at load (`krator/kthirdparty.gd`, set `docks` in `../pieces.json`).
Each piece's bounds: `pieces_index.json`. The pack's own textures and scenes are not committed.