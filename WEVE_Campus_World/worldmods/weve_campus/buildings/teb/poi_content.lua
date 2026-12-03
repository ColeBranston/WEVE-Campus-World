-- WEVE points of interest for the Thompson Engineering Building (FR-05, FR-06, FR-11).
--
-- Editing (FR-09): change title, text, image or link here, or copy this file to
-- <world folder>/teb_poi_content.lua and edit that copy (it takes priority), then run
-- /teb_poi_reload in game. No rebuild is needed. Changing level/x/z moves the information
-- point, which only takes effect on the next /teb_build.
--
-- level: 2 = ground floor, 3 = second, 4 = third, 5 = fourth. x/z: plan cells (see teb_data.lua).
-- image: optional texture file name from this mod's textures folder.
-- draft = true marks placeholder content written by the project team (assumption A-04).
--
-- ALL CONTENT BELOW IS DRAFT. Room numbers come from the Facilities accessibility plan
-- (TEB-BF, level 02). Which room is the robotics, power systems or computing lab is NOT
-- stated on the plans and must be confirmed by ECE faculty before release (A18 review).
-- Links must pass link validation (FR-11) before release.
return {
	{
		id = "entrance", level = 2, x = 78, z = 33, draft = true,
		title = "Main entrance and lobby",
		text = "Welcome to the Thompson Engineering Building (TEB), home to labs and teaching spaces "
			.. "for Electrical and Computer Engineering.\n\nThe elevators (EL.A and EL.B) are just inside "
			.. "on the left, and stairs ST.1 is beside the lobby.\n\n[Placeholder text - to be replaced "
			.. "with approved Communications content.]",
		link = "https://www.eng.uwo.ca/",
	},
	{
		id = "lab22", level = 2, x = 11, z = 16, draft = true,
		title = "Lab 22",
		text = "A teaching and research lab at the west end of the ground floor.\n\n[Placeholder: "
			.. "faculty to confirm which ECE lab this is (robotics, power systems or computing) and "
			.. "supply a description and an approved photo.]",
		link = "https://www.eng.uwo.ca/electrical/",
	},
	{
		id = "lab14", level = 2, x = 27, z = 33, draft = true,
		title = "Lab 14",
		text = "A large lab on the south side of the main corridor (TA.4).\n\n[Placeholder: faculty "
			.. "to confirm the lab's use and supply approved content.]",
		link = "https://www.eng.uwo.ca/electrical/",
	},
	{
		id = "twostorey", level = 2, x = 49, z = 15, draft = true,
		title = "Two-storey lab",
		text = "This lab is open to the second floor above, with a mezzanine reached by its own stair. "
			.. "You can look down into it from the second-floor corridor.\n\n[Placeholder: faculty to "
			.. "confirm the lab's name, use and approved content.]",
		link = "https://www.eng.uwo.ca/electrical/",
	},
	{
		id = "lab50", level = 2, x = 120, z = 25, draft = true,
		title = "Lab 50 (east wing)",
		text = "The largest open lab in TEB, in the east wing near exits EX.7 and EX.8.\n\n[Placeholder: "
			.. "faculty to confirm the lab's use and supply approved content.]",
		link = "https://www.eng.uwo.ca/electrical/",
	},
	{
		id = "overlook", level = 3, x = 49, z = 21, draft = true,
		title = "Second-floor overlook",
		text = "From this corridor you can see down into the two-storey lab below.\n\n[Placeholder: "
			.. "to be replaced with approved content.]",
	},
}
