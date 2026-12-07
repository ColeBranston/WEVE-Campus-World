-- WEVE points of interest for the Amit Chakma Engineering Building (FR-05, FR-06, FR-11, WEVE-112).
--
-- Editing (FR-09): change title, text, image or link here, or copy this file to
-- <world folder>/aceb_poi_content.lua and edit that copy (it takes priority), then run
-- /aceb_poi_reload in game. No rebuild is needed. Changing level/x/z moves the information
-- point the next time it is placed (after /aceb_build, or when the old one is missing).
--
-- level: 2 = ground floor, 3 = second, 4 = third, 5 = fourth. x/z: plan cells (see aceb_data.lua).
-- image: optional texture file name from this mod's textures folder.
-- draft = true marks placeholder content written by the project team (assumption A-04).
--
-- ALL CONTENT BELOW IS DRAFT. The rooms are the largest teaching spaces on the Facilities plans, and the
-- seat counts are the desks in the model. ACEB room numbers could not be read from the drawings (I-05):
-- titles use the room's position until the walkthrough room-number table (WEVE-9) confirms them.
return {
	{
		id = "elevators", level = 2, x = 77, z = 14, draft = true,
		title = "Elevators EL.F and EL.G",
		text = "The two ACEB elevators, in the middle of the building. Both serve the ground to fourth "
			.. "floors. Right-click an elevator door to choose a floor.\n\n[Placeholder text - to be replaced "
			.. "with approved content.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "hall_ground_west", level = 2, x = 30, z = 25, draft = true,
		title = "Lecture hall, ground floor west (229 seats)",
		text = "The largest lecture hall in ACEB, at the west end of the ground floor.\n\n[Placeholder: room number to be confirmed from the walkthrough table (WEVE-9); "
			.. "faculty to supply a description.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "room_ground_east", level = 2, x = 118, z = 28, draft = true,
		title = "Classroom, ground floor east (107 seats)",
		text = "A large classroom at the east end of the ground floor.\n\n[Placeholder: "
			.. "room number to be confirmed (WEVE-9).]",
	},
	{
		id = "room_second_east", level = 3, x = 97, z = 32, draft = true,
		title = "Classroom, second floor east (75 seats)",
		text = "A classroom on the south side of the second floor, east of the elevators.\n\n[Placeholder: "
			.. "room number to be confirmed (WEVE-9).]",
	},
	{
		id = "hall_third_west", level = 4, x = 16, z = 27, draft = true,
		title = "Lecture hall, third floor west (197 seats)",
		text = "A large lecture hall at the west end of the third floor.\n\n[Placeholder: room number to be "
			.. "confirmed (WEVE-9); faculty to supply a description.]",
	},
	{
		id = "hall_third_east", level = 4, x = 94, z = 17, draft = true,
		title = "Lecture hall, third floor east (176 seats)",
		text = "A large lecture hall on the third floor, east of the elevators.\n\n[Placeholder: room number "
			.. "to be confirmed (WEVE-9); faculty to supply a description.]",
	},
	{
		id = "study_counters", level = 3, x = 130, z = 6, draft = true,
		title = "Window study counters, second floor",
		text = "Study counters with stools along the second-floor windows.",
	},
	{
		id = "washroom_second", level = 3, x = 77, z = 22, draft = true,
		title = "Washrooms, second floor",
		text = "Men's and women's washrooms off this corridor, near the elevators on the second floor.",
	},
	{
		id = "stair_c", level = 2, x = 79, z = 36, draft = true,
		title = "Stair C (beside the elevators)",
		text = "The central ACEB stair, next to elevators EL.F and EL.G. It serves every floor; each landing has "
			.. "a STAIR / FLOOR sign by the door.",
	},
}
