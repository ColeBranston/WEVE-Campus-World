# ACEB walkthrough differences (WEVE-109)

Source: Cole's walkthrough, 4 Dec 2026: IMG_8017 7:57–17:03, IMG_8018 0:00–1:56, IMG_8019 3:00–3:33.
Compared against `buildings/aceb/aceb_data.lua` and `buildings/aceb/init.lua` at commit 7e97205.

| # | Area | Video | Real building | Mod before | Impact | Status |
|---|---|---|---|---|---|---|
| A1 | Ground floor | 7:57–9:27 | Light grey polished concrete floor throughout | Speckled terrazzo | Medium | Fixed: polished-concrete floor on the ground floor |
| A2 | Floors 2–4 | 9:50–17:03; IMG_8018 0:00–0:56 | Mottled grey sheet-vinyl floors in corridors, study areas and labs | Speckled terrazzo | Medium | Fixed: grey vinyl floor on floors 2–4 |
| A3 | Main and centre-terrace stairs | 9:29–9:43, 12:49, 15:17; IMG_8018 0:41–0:46 | Charcoal treads with a light grip strip at the nosing, glass guards with steel handrails | Terrazzo treads | Low–Medium | Fixed: charcoal stair treads; glass guards already modelled |
| A4 | Stair A | 10:43–11:01 | Steel picket rails, concrete treads; "STAIR A FLOOR 2" sign | Same stair, no sign | Low | Fixed 6 Dec: STAIR / FLOOR signs at every stair door (8 in ACEB) |
| A5 | Accent walls | 8:39, 8:53 (navy, ground floor); 11:45, 13:15, 15:31, 15:43 (plum, floors 2–4) | Dark accent walls at lobbies and corridor ends; the rest white | All interior walls white | Low | Won't fix: the plans do not mark finishes, so which walls are accent walls can't be taken from the data; cosmetic |
| A6 | Exposed concrete | 8:33, 11:39, 15:51 | Board-formed concrete columns and elevator walls | `C` cells already build as concrete | — | Matches |
| A7 | Room fronts | 9:01, 13:34–13:54, 16:07–16:22 | Glass storefronts with black frames; maple doors with sidelights | Interior doorways are open passages | Medium | Fixed 6 Dec: wood room doors hang in room doorways (WEVE-110, 25 in ACEB); glass storefronts are not modelled |
| A8 | Window study counters | 11:26, 16:47–16:58; IMG_8018 0:17 | Long counters along the curtain wall with stools | Not modelled | Low | Fixed 6 Dec: counters with stools along second- to fourth-floor curtain walls (15 counters) |
| A9 | Ground-floor ramp | 8:09–8:27 | Long ramp with glass guards beside the main corridor | Verify the ramp is in the plan data | Medium | Won't fix: the ramp is not in the plan data and Luanti has no sloped walking surface without stairs; the elevator gives the step-free route |
| A10 | Exterior and main entrance | IMG_8019 3:00–3:33 | Rough limestone, dark metal panels, cantilevered canopy, curtain-glass entrance | Precast stone, dark panels, cantilever soffit, curtain glass | — | Matches |
| A11 | Link to SEB, floor 3 | IMG_8018 1:03–1:14 | SEB rubble stone wall visible at the link, then SEB corridors with painted block walls | — | — | Fixed on the SEB side (see SEB_differences.md, S17) |

## Changes made (WEVE-110)
- `buildings/aceb/init.lua`: `floor_concrete` (ground) and `floor_vinyl` (floors 2–4) replace the terrazzo slab, including elevator landings and stair doors; stair and half-step treads use the new charcoal texture; build revision 2 rebuilds ACEB once in a world built by an older version.
- Textures: `aceb_floor_concrete`, `aceb_floor_vinyl`, `aceb_stair_tread`.
- Checked by running `/aceb_build` under a stubbed Luanti API against main: only the floor slabs changed (4,568 ground, 12,859 upper). Checked in a real Luanti 5.17.0 client on 6 Dec 2026 (WEVE-110 evidence).
