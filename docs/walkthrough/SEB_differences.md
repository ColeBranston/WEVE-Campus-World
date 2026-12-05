# SEB walkthrough differences (WEVE-109)

Source: Cole's walkthrough, 4 Dec 2026 (IMG_8017 0:00–7:56). Times are video times; see `segments.csv` for the combined clock.
Compared against `buildings/seb/seb_data.lua` and `buildings/seb/init.lua` at commit 7e97205.

Status: **Open** = to fix in WEVE-110, **Verify** = location or detail needs checking against the floor plans before fixing.

| # | Area | Video | Real building | Mod now | Impact | Status |
|---|---|---|---|---|---|---|
| S1 | Whole building | 0:10–7:50 | Four distinct floor finishes: grey plank tile in the Pavilion (0:10–2:01), bordered terrazzo in the original Spencer building (2:14–3:52, 4:27–5:29), red/grey brick tile in the lounge area (5:30–7:10), white tile in the lower corridors (7:20–7:50) | One floor texture (terrazzo) everywhere | Medium | Open |
| S2 | Whole building | 0:13, 0:25, 2:02, 3:30, 7:30 | Pavilion: olive/beige painted walls, wood wall panelling in halls, rough limestone feature walls indoors. Original: cream walls, wood-panelled lobby. Lower corridors: painted concrete block | One interior wall texture (drywall) | Medium | Open |
| S3 | Main entrance | 3:46–3:52, 4:27 | Dark wood double doors with small glazed panes | Glass doors | High | Open |
| S4 | Pavilion rooms | 0:20, 1:01, 1:36 | Wood doors with two narrow vision panels and card readers; wood double doors into lecture halls (1:40) | Glass doors | Medium | Open |
| S5 | Original corridors | 5:00, 7:40 | Dark classroom doors with brass kick plates; grey steel service doors | Glass doors | Low | Open |
| S6 | Lecture halls (floors 1–2) | 0:00, 1:51 | Tiered fixed seating, stepped aisles, wood back wall, lectern | Flat rooms with rows of desks | Medium–High | Verify which rooms |
| S7 | Outside, main entrance | 4:11 | Freestanding sign: "SEB — Alexander Charles Spencer Engineering Building — Faculty of Engineering" | No sign (TEB has its lettering, SEB has none) | High | Open |
| S8 | Outside, main entrance | 4:19 | Engraved stone over the entrance: "The Alexander Charles Spencer Faculty of Engineering Building" | Plain stone | Medium | Open |
| S9 | Outside, main entrance | 3:59–4:24 | Wide stone steps with metal handrails up to the doors | Verify front steps exist at `front` (225, 103) | Medium | Verify |
| S10 | Original corridors | 2:20–2:40, 5:20, 7:30–7:50 | Lockers along corridor walls | None | Low–Medium | Open |
| S11 | Engineering lounge | 5:30–6:50 | Student lounge with tables and chairs, framed logos, large mural; engineering merch store at 5:50 | Verify the room exists in the plan; no lounge furniture, mural or store | Medium | Verify |
| S12 | Courtyard | 0:49–1:35 | Stairwell with full-height window onto an inner courtyard; courtyard doors; paving, planters and picnic tables | Verify courtyard is modelled; no planters or tables | Medium | Verify |
| S13 | Pavilion corridors | 0:25, 3:40 | Study tables by windows; lounge armchairs | No seating in SEB (couches only elsewhere) | Low | Open |
| S14 | Washrooms | 1:36–2:01 | Men's and women's signs at washroom doors | Signs present (`sign_men`, `sign_women`) | — | Matches |
| S15 | Link to ACEB | 7:51–7:57 | Black doors open from the lower white-tile corridor straight into ACEB's polished-concrete ground floor | Links listed as TA.144 → TA.116 (ground), TA.245 → TA.215, TA.345 → TA.312 | — | Verify the ground link is at the same spot |

## Fix order proposed for WEVE-110
1. S7, S8, S3 — entrance sign, engraved stone, wood main doors (identity of the building, highest impact).
2. S1, S2 — per-area floor and wall materials (needs the Pavilion / original / lounge / lower-corridor boundaries on the plan).
3. S4, S5 — door types by area.
4. S6, S11, S12 — lecture-hall seating, lounge, courtyard (after the Verify checks).
5. S10, S13 — lockers and seating.
