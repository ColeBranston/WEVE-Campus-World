# TEB walkthrough differences (WEVE-109)

Source: Cole's walkthrough, 4 Dec 2026: IMG_8018 1:57–6:10 (upper floors, bridge, stairs) and IMG_8019 0:00–1:13
(ground floor, entrances, outside sign). Compared against `buildings/teb/teb_data.lua` and `buildings/teb/init.lua`
at commit 7e97205.

| # | Area | Video | Real building | Mod before | Impact | Status |
|---|---|---|---|---|---|---|
| T1 | Upper floors | IMG_8018 2:07–2:29, 3:01–3:35, 5:09–5:36 | Light vinyl composition tile, often with contrasting border bands | Speckled terrazzo | Medium | Fixed: light vinyl tile on floors 2–4; border bands not modelled |
| T2 | Ground floor | IMG_8019 0:00–0:07, 0:51–1:09 | Grey plank porcelain tile | Speckled terrazzo | Medium | Fixed: grey plank tile on the ground floor |
| T3 | Interior walls | IMG_8018 2:39–3:35, 4:13–4:24, 5:46–5:53 | Mostly beige painted concrete block; some white drywall corridors (5:09–5:36) | Plain off-white wall | Medium | Fixed: TEB interior wall texture is now beige concrete block |
| T4 | Stairs | IMG_8018 3:46–3:53 | Concrete treads with dark nosing, steel picket rails | Terrazzo treads | Low | Fixed: concrete treads with a dark nosing strip |
| T5 | Bridge to SEB / Pavilion | IMG_8018 4:36–4:53 | Glazed bridge with handrail, views to SEB's stone walls and the parking lot | Bridge TA.235 modelled | — | Matches |
| T6 | Corridor ceilings | IMG_8018 2:19–2:24, 4:24 | Exposed ducts and pipes in some service corridors | Flat ceiling with lights | Low | Won't fix: cosmetic (ceiling services); flat ceiling with lights kept |
| T7 | Doors | IMG_8018 3:19–3:41, 4:58 | Wood doors with steel kick plates, grey steel doors with narrow vision panels | Interior doorways are open passages | Medium | Fixed 6 Dec: wood room doors hang in room doorways (WEVE-110, 33 in TEB); steel doors and kick plates are not distinguished |
| T8 | Entrances | IMG_8019 0:18–0:28, 0:41–0:48 | Glass double doors with a vestibule and walk-off carpet mats | Glass doors, no mats | Low | Won't fix: cosmetic (walk-off mats) |
| T9 | Outside sign | IMG_8019 0:36 | "Thompson Engineering Building" lettering on the stone wall | `teb_letters` lettering on the south wall | — | Matches |
| T10 | Ground-floor accent walls | IMG_8019 0:01–0:15 | Mustard / gold accent walls in the lobby corridor | Off-white | Low | Won't fix: the plans do not mark finishes; cosmetic |

## Changes made (WEVE-110)
- `buildings/teb/init.lua`: `floor_plank` (ground) and `floor_vct` (floors 2–4) replace the terrazzo slab, including at the elevators; stair treads use the new concrete texture; build revision 2 rebuilds TEB once in a world built by an older version.
- Textures: `teb_floor_plank`, `teb_floor_vct`, `teb_stair_tread`; `teb_drywall` redrawn as beige concrete block.
- Checked by running `/teb_build` under a stubbed Luanti API against main: only the floor slabs changed (4,166 ground, 12,318 upper); the wall and stair changes are texture-only. A simulated join on an older world rebuilt ACEB, SEB and TEB once each and set their build revision to 2. Checked in a real Luanti 5.17.0 client on 6 Dec 2026 (WEVE-110 evidence).
