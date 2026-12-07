-- WEVE points of interest for the Spencer Engineering Building and the Claudette MacKay-Lassonde Pavilion
-- (FR-05, FR-06, FR-11, WEVE-112).
--
-- Editing (FR-09): change title, text, image or link here, or copy this file to
-- <world folder>/seb_poi_content.lua and edit that copy (it takes priority), then run
-- /seb_poi_reload in game. No rebuild is needed. Changing level/x/z moves the information
-- point the next time it is placed (after /seb_build, or when the old one is missing).
--
-- level: 2 = ground floor, 3 = second, 4 = third. x/z: plan cells (see seb_data.lua).
-- image: optional texture file name from this mod's textures folder.
-- draft = true marks placeholder content written by the project team (assumption A-04).
--
-- Entries marked draft are placeholder content; entries with reviewed = "<who, when>" have been reviewed. The rooms are the largest teaching spaces on the Facilities plans, and the
-- seat counts are the desks in the model. Room numbers are to be confirmed against the SEB walkthrough
-- (WEVE-6) and the room-number signs (WEVE-9) before release.
return {
	{
		id = "entrance", level = 2, x = 216, z = 105, draft = true,
		title = "East entrance and lobby",
		text = "Welcome to the Spencer Engineering Building (SEB). This is the east entrance of the central "
			.. "wing. SEB joins the Amit Chakma Engineering Building on the ground, second and third floors, "
			.. "and the Thompson Engineering Building by the second-floor bridge.\n\nElevator EL.3 and stair "
			.. "ST.6 are just inside.\n\n[Placeholder text - to be replaced with approved Communications content.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "elevator_el1", level = 2, x = 201, z = 59, draft = true,
		title = "Elevator EL.1",
		text = "Elevator EL.1 serves every public floor of the north wing. Right-click the elevator door to "
			.. "choose a floor. Stair ST.3 is beside it.\n\n[Placeholder text.]",
	},
	{
		id = "hall_ground_north", level = 2, x = 224, z = 42, draft = true,
		title = "Lecture hall, ground floor north (177 seats)",
		text = "The largest lecture hall on the SEB ground floor, in the north wing.\n\n[Placeholder: room "
			.. "number to be confirmed (WEVE-9); faculty to supply a description.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "hall_second_east", level = 3, x = 297, z = 133, draft = true,
		title = "Lecture hall, second floor east (208 seats)",
		text = "The largest lecture hall in SEB, at the east end of the second floor.\n\n[Placeholder: room number to be confirmed (WEVE-9); "
			.. "faculty to supply a description.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "room_second_east", level = 3, x = 298, z = 97, draft = true,
		title = "Classroom, second floor east (82 seats)",
		text = "A classroom in the east wing on the second floor.\n\n[Placeholder: room number to be "
			.. "confirmed (WEVE-9).]",
	},
	{
		id = "room_second_south", level = 3, x = 209, z = 144, draft = true,
		title = "Classroom, second floor south (59 seats)",
		text = "A classroom in the south wing on the second floor.\n\n[Placeholder: room "
			.. "number to be confirmed (WEVE-9).]",
	},
	{
		id = "pavilion", level = 2, x = 175, z = 134, reviewed = "Cole Branston, 6 Dec 2026",
		title = "Claudette MacKay-Lassonde Pavilion",
		text = "The Pavilion block on the south-west side of SEB: dark plank floors and open study space. "
			.. "The second-floor bridge (TA.235) leads from here to TEB.\n\n[Placeholder text - to be replaced "
			.. "with approved content.]",
	},
	{
		id = "washroom_ground", level = 2, x = 195, z = 129, reviewed = "Cole Branston, 6 Dec 2026",
		title = "Washrooms, ground floor (Pavilion side)",
		text = "Men's and women's washrooms off the ground-floor corridor near the Pavilion.",
	},
	{
		id = "stair_st3", level = 2, x = 193, z = 59, reviewed = "Cole Branston, 6 Dec 2026",
		title = "Stair ST.3 (beside elevator EL.1)",
		text = "The main SEB stair, next to elevator EL.1. It serves the ground to third floors; each landing "
			.. "has a STAIR / FLOOR sign by the door.",
	},
	{
		id = "aceb_link", level = 2, x = 148, z = 23, reviewed = "Cole Branston, 6 Dec 2026",
		title = "Corridor to ACEB (ground floor link)",
		text = "The older SEB corridors on the west side lead to the ACEB ground floor. On the third floor "
			.. "a second link joins ACEB and SEB.",
	},
}
