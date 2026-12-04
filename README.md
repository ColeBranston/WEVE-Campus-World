# WEVE – Western Engineering Virtual Explorer

SE 3351 Group 7 project: a Luanti (Minetest) campus world with Western University's three engineering buildings — the Amit Chakma Engineering Building (ACEB), the Spencer Engineering Building (SEB) and the Thompson Engineering Building (TEB) — joined the way the Facilities floor plans show.

## Contents

- `WEVE_Campus_World/` – the ready-to-play world (map, settings and the bundled `weve_campus` mod in `worldmods/`)
- `WEVE_Campus_World/worldmods/weve_campus/` – the mod source (Lua, textures, building data); see its own [README](WEVE_Campus_World/worldmods/weve_campus/README.md)
- `HOW_TO_RUN.txt` – setup notes

## Running it

Needs Luanti 5.x (tested on 5.17) with **Minetest Game** installed.

1. Copy `WEVE_Campus_World` into Luanti's `worlds` folder (`%APPDATA%\Minetest\worlds` or `%APPDATA%\Luanti\worlds` on Windows, `~/Library/Application Support/minetest/worlds` on macOS).
2. Start Luanti, pick **WEVE_Campus_World** on the Start Game tab and press Play.

## In-game commands

| Command | What it does |
|---|---|
| `/weve` | Building selector |
| `/aceb_tp`, `/seb_tp`, `/teb_tp` | Go to a building's main entrance |
| `/aceb_go`, `/seb_go`, `/teb_go` | Points of interest in each building: Go to jump to one, Read to read it |
| `/weve_changes` | Sprint 1 check spots in TEB |
| `/weve_goto <number or room>` | Jump to a check spot or room, e.g. `/weve_goto 241` |

The line at the top left shows the building and floor you're on and the nearest point of interest, in all three buildings. F1 hides the HUD, F2 hides chat.

No desks or chairs stand in the hallways; they are in the classrooms. Lounge couches along corridor walls stay.
