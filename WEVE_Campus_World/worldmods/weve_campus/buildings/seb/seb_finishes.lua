-- SEB finishes and main entrance, from the real-building walkthrough of 4 Dec 2026 (WEVE-109 / WEVE-110).
-- See docs/walkthrough/SEB_differences.md for the video times behind each entry.
--
-- Coordinates are plan cells in seb_data.lua (x across, z down the plan). Levels count as in seb_data.lua:
-- 1 Basement, 2 Ground floor, 3 Second floor, 4 Third floor.
-- Anything not covered by a zone keeps the original Spencer finishes: terrazzo floor, cream walls.
-- Zone boxes are best estimates from the footage and the plan; adjust them here, no code change needed.
return {
	zones = {
		-- Claudette MacKay-Lassonde Pavilion (south-west block, with the TA.235 bridge to TEB):
		-- grey plank tile floors and warm beige walls (video 0:10-2:01)
		{name = "pavilion", lv0 = 2, lv1 = 4, x0 = 135, x1 = 216, z0 = 112, z1 = 156,
		 floor = "floor_pavilion", wall = "wall_pavilion"},
		-- lower corridors on the way to the ACEB ground-floor link: white tile, painted block walls (video 6:51-7:56)
		{name = "lower corridors", lv0 = 2, lv1 = 2, x0 = 137, x1 = 186, z0 = 0, z1 = 60,
		 floor = "floor_tile", wall = "wall_block"},
		-- upper floors of the same block, past the ACEB link on floor 3: grey vinyl, painted block walls
		-- (video IMG_8018 1:14-1:47)
		{name = "upper link corridors", lv0 = 3, lv1 = 4, x0 = 137, x1 = 186, z0 = 0, z1 = 60,
		 floor = "floor_vinyl", wall = "wall_block"},
	},

	-- Main (east) entrance of the original Spencer building (video 3:46-4:27): dark wood double doors with glazed
	-- upper panes, the engraved stone over the doors and the freestanding SEB sign by the front walk.
	entrance = {
		lv = 2, x = 222, z0 = 102, z1 = 104,                -- door cells, widened from the plan's single cell
		plaque = {x = 223, z0 = 102, z1 = 104, h = 5},     -- 3 x 2 tiles; h is the top row
		sign = {x = 229, z0 = 96, z1 = 99, h = 3},          -- 4 x 2 tiles on two posts; h is the top row
		walk = {x0 = 223, x1 = 240, z0 = 102, z1 = 104},    -- paved front walk
	},
}
