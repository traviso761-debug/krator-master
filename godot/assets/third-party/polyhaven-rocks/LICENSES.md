# Poly Haven rocks: source and licence

**Source:** Poly Haven (https://polyhaven.com), the 1k glTF of each asset, downloaded 2026-12-21 through its public API
(`https://api.polyhaven.com/files/<id>`). Scans by the Poly Haven team and contributors, credited on each asset's page.

**Licence:** CC0 1.0 Universal (public domain dedication): https://polyhaven.com/license and
https://creativecommons.org/publicdomain/zero/1.0/. No attribution is required; we credit the source anyway. Redistribution is
allowed, so these sit in the public repo (not `licensed/`).

**Taken:** `namaqualand_cliff_02`, `mountainside`, `rock_face_01` (cliffs and faces), `boulder_01`, `namaqualand_boulder_02`
(boulders), `namaqualand_rocks_01` (stones), `rock_moss_set_01` (six mossy rocks). Each folder is the asset's glTF, buffer and
1k maps as downloaded, unchanged. The folder has a `.gdignore`: Godot reads them at run time (`krator/rocks/kph_rocks.gd`),
it does not import them.

**Used by:** the ten Ancient sites (`godot/ancient_sites.tscn`, `krator/delve/kdelve_world_specials.gd`): the Cold Stacks' and
the Larder's massifs, and the rocks strewn round every site.
