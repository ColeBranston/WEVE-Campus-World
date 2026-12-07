# Walk test

Checks that every indoor floor area of ACEB, SEB/Pavilion and TEB can be reached on foot from the building entrances.

1. `texlua build_dump.lua <path to weve_campus> dump.txt tps` builds all three buildings under a stubbed Luanti API and writes every node (`dump.txt`) and each node's `walkable` flag (`dump.txt.walk`).
2. `python3 walk_test.py dump.txt 201,1,-112 0,1,0 45,1,-169` floods from the three `/..._tp` spots.
   - A player cell needs a solid node below and two passable nodes (feet and head).
   - A player can step up one block and drop up to three.
   - Room doors count as passable, because they open.
   - Elevators join their landings on every floor.
   - It prints every indoor area that can't be reached.

Areas on top of lockers or under roof structures are not floor. Only the "floor-level" components (floor, stair, step or concrete below) count as unreachable areas.
