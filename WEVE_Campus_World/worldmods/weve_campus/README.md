# WEVE Campus (Western University) for Luanti

The three WEVE engineering buildings in one mod:

| Building | Built from | Separate mod |
|---|---|---|
| Amit Chakma Engineering Building (ACEB) | Facilities plans SEB-01 to SEB-06 (ACEB part) | `amit_chakma_engineering` |
| Spencer Engineering Building and Claudette MacKay-Lassonde Pavilion (SEB) | Facilities plans SEB-01 to SEB-04 | `spencer_engineering` |
| Thompson Engineering Building (TEB) | Facilities plans for TEB | `thompson_engineering` |

Enable this one mod instead of the three. The result is the same campus:

- The buildings stand where they really are, and are joined the way the floor plans show.
- **ACEB and SEB** share a wall, with corridor links on the ground, second and third floors (TA.144 → TA.116, TA.245 → TA.215, TA.345 → TA.312).
- **TEB** joins the Pavilion by the second-floor bridge TA.235.
- Every public floor of every building can be reached on foot, and you can walk between all three without going outside.

## Using it

1. Make a new world (the *Flat* mapgen works best) with **Minetest Game**, then turn on `weve_campus` in **Select Mods**.
2. Join the world. The three buildings are built one after another, and you arrive at an entrance.
3. Commands:
   - `/weve` opens the building selector.
   - `/aceb_tp`, `/seb_tp` and `/teb_tp` take you to each building's entrance.
   - `/aceb_go`, `/seb_go` and `/teb_go` list each building's points of interest: **Go** jumps to one, **Read** shows its information without moving.
   - `/aceb_poi_reload`, `/seb_poi_reload` and `/teb_poi_reload` pick up edited point-of-interest text (`buildings/<id>/poi_content.lua`) without a rebuild. Needs `server`.
   - `/weve_changes` and `/weve_goto <number or room>` take you to the Sprint 1 check spots in TEB (stair landings, moved doorways, room-number signs).
   - `/aceb_build`, `/seb_build` and `/teb_build` build a building again. Needs `server`.
4. TEB rooms have room-number signs beside their doors. Stairwells in all three buildings are open from landing to landing, with a light over each landing (Sprint 1).
5. Right-click elevator doors to pick a floor, and glass doors to open them.
6. The line at the top left of the screen says which building and floor you are on, and the nearest point of interest, in all three buildings. It switches as soon as you walk from one building into the next.
7. No desks or chairs stand in the hallways. A world built before that change has its hallway desks removed the first time each area loads; no rebuild is needed. Lounge couches along corridor walls stay.

**Public areas only** is on by default for each building. Turn it off in Settings → All Settings → Mods → weve_campus:

| Setting | What it builds when turned off |
|---|---|
| ACEB: public areas only | The basement electrical rooms, penthouse and equipment yard |
| SEB: public areas only | The basement service floor |
| TEB: public areas only | The basement plant rooms and mechanical penthouse |

## How it is put together

`weve_campus` has no building code of its own:

- `buildings/aceb`, `buildings/seb` and `buildings/teb` are copies of the three building mods' Lua files and floor-plan data.
- `textures/` holds all their textures.
- `init.lua` loads each building with its own node prefix (`weve_campus:aceb_…`, `weve_campus:seb_…`, `weve_campus:teb_…`), its own settings and its own stored values.

**After changing any of the three building mods,** run this to refresh the copies:

```
python weve_campus/tools/sync.py
```

**If a separate building mod is enabled in the same world,** `weve_campus` leaves that building to it rather than building it twice.

**Worlds aren't interchangeable.** A world started with the three separate mods should keep using them, because the node names differ between the two setups.
