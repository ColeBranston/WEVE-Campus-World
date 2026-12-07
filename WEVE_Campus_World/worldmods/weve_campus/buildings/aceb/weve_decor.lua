-- WEVE interior decor (WEVE-110, from the 4 Dec walkthrough): ceiling-light styles, window study counters with
-- stools, notice boards, water fountains, recycling bins, lockers, and washroom stalls and sinks.
-- Everything is a generic stand-in placed by rule from the plan grid, so positions are approximate: notices carry
-- no real text or logos, and fittings go where the plan has a straight wall, not where they are in the building.
-- Like weve_furniture.lua, each building mod loads its own copy, so node names carry that building's prefix.
return function(PREFIX, sounds)
	local DEC = {}
	local function n(s) return PREFIX .. s end
	local function T(s) return "weve_decor_" .. s .. ".png" end
	local function reg(name, def)
		def.is_ground_content = false
		def.drawtype = def.drawtype or "nodebox"
		def.paramtype = "light"
		def.paramtype2 = def.paramtype2 or "facedir"
		def.groups = def.groups or {cracky = 3, oddly_breakable_by_hand = 2}
		def.sounds = def.sounds or sounds.metal
		core.register_node(n(name), def)
	end
	-- facing: every wall fitting has its back on the node's -Z side and faces +Z, like the washroom signs

	-- ceiling lights: linear LED strips (ACEB, SEB Pavilion) and square drop-ceiling panels (TEB, older SEB)
	reg("light_strip", {
		description = "Linear Ceiling Light", tiles = {T("light_strip")}, light_source = 13,
		sunlight_propagates = true, walkable = false,
		node_box = {type = "fixed", fixed = {-0.12, 0.44, -0.5, 0.12, 0.5, 0.5}},
	})
	reg("light_strip_run", {
		description = "Linear Ceiling Light", tiles = {T("light_strip")}, light_source = 8,
		sunlight_propagates = true, walkable = false, drop = n("light_strip"),
		groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
		node_box = {type = "fixed", fixed = {-0.12, 0.44, -0.5, 0.12, 0.5, 0.5}},
	})
	reg("light_panel", {
		description = "Ceiling Light Panel", tiles = {T("light_panel")}, light_source = 13, paramtype2 = "none",
		sunlight_propagates = true, walkable = false,
		node_box = {type = "fixed", fixed = {-0.45, 0.44, -0.45, 0.45, 0.5, 0.45}},
	})

	-- study counter along a window, and its stool (ACEB floors 2-4, video 11:26, 16:47)
	reg("counter", {
		description = "Study Counter", sounds = sounds.wood,
		tiles = {T("counter_top"), T("metal"), T("counter_edge")},
		node_box = {type = "fixed", fixed = {
			{-0.5, 0.38, -0.5, 0.5, 0.46, 0.2},
			{-0.45, -0.5, 0.05, -0.38, 0.38, 0.12}, {0.38, -0.5, 0.05, 0.45, 0.38, 0.12},
		}},
	})
	reg("stool", {
		description = "Study Stool", tiles = {T("stool"), T("metal"), T("metal")},
		node_box = {type = "fixed", fixed = {
			{-0.22, 0.12, -0.22, 0.22, 0.2, 0.22},
			{-0.04, -0.45, -0.04, 0.04, 0.12, 0.04},
			{-0.2, -0.5, -0.2, 0.2, -0.45, 0.2},
		}},
		collision_box = {type = "fixed", fixed = {-0.22, -0.5, -0.22, 0.22, 0.2, 0.22}},
	})

	-- notice boards with generic posters (no real text), three variants
	for i = 1, 3 do
		reg("board_" .. i, {
			description = "Notice Board", sounds = sounds.wood, walkable = false, sunlight_propagates = true,
			tiles = {T("board_edge"), T("board_edge"), T("board_edge"), T("board_edge"), T("board_" .. i), T("board_edge")},
			node_box = {type = "fixed", fixed = {-0.46, -0.32, -0.5, 0.46, 0.36, -0.45}},
		})
	end

	-- wall fountain with a bottle filler (video 13:28; IMG_8018 2:02)
	reg("fountain", {
		description = "Water Fountain", tiles = {T("steel"), T("steel"), T("steel"), T("steel"), T("fountain"), T("steel")},
		node_box = {type = "fixed", fixed = {
			{-0.3, -0.05, -0.5, 0.3, 0.25, -0.1},
			{-0.22, 0.25, -0.5, 0.22, 0.5, -0.38},
		}},
	})

	-- recycling and waste bins (IMG_8018 0:53, 5:53)
	reg("bins", {
		description = "Recycling Bins", tiles = {T("bins_top"), T("bins_top"), T("bins_side"), T("bins_side"), T("bins_front"), T("bins_side")},
		node_box = {type = "fixed", fixed = {-0.42, -0.5, -0.5, 0.42, 0.25, -0.05}},
	})

	-- corridor lockers, two blocks tall (older SEB corridors, video 2:20-2:40, 7:30-7:50)
	reg("locker", {
		description = "Locker", tiles = {T("locker_side"), T("locker_side"), T("locker_side"), T("locker_side"), T("locker"), T("locker_side")},
		node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0.5, -0.08}},
	})

	-- washrooms: toilet in a stall (partitions both sides), the stall partitions above it, sink with mirror above
	reg("toilet_stall", {
		description = "Washroom Stall", tiles = {T("partition")},
		node_box = {type = "fixed", fixed = {
			{-0.5, -0.4, -0.5, -0.46, 0.5, 0.5}, {0.46, -0.4, -0.5, 0.5, 0.5, 0.5},     -- side partitions
			{-0.18, -0.5, -0.5, 0.18, 0.05, -0.3},                                   -- tank against the wall
			{-0.16, -0.5, -0.3, 0.16, -0.1, 0.05},                                   -- bowl
		}},
		collision_box = {type = "fixed", fixed = {
			{-0.5, -0.5, -0.5, -0.46, 0.5, 0.5}, {0.46, -0.5, -0.5, 0.5, 0.5, 0.5},
			{-0.18, -0.5, -0.5, 0.18, -0.1, 0.05},
		}},
	})
	reg("stall_top", {
		description = "Washroom Stall Partition", tiles = {T("partition")}, sunlight_propagates = true,
		groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
		node_box = {type = "fixed", fixed = {{-0.5, -0.5, -0.5, -0.46, 0.2, 0.5}, {0.46, -0.5, -0.5, 0.5, 0.2, 0.5}}},
	})
	reg("sink", {
		description = "Washroom Sink", tiles = {T("sink_top"), T("steel"), T("sink_side")},
		node_box = {type = "fixed", fixed = {
			{-0.5, 0.2, -0.5, 0.5, 0.32, 0.05},
			{-0.12, 0.32, -0.5, -0.04, 0.45, -0.3},
		}},
	})
	reg("mirror", {
		description = "Washroom Mirror", tiles = {T("steel"), T("steel"), T("steel"), T("steel"), T("mirror"), T("steel")},
		walkable = false, sunlight_propagates = true,
		node_box = {type = "fixed", fixed = {-0.48, -0.45, -0.5, 0.48, 0.45, -0.46}},
	})

	-- room doors (walkthrough videos: plain wood leaves with a narrow vision panel on every room off the corridors).
	-- Two nodes per leaf, bottom and top; right-click either half to open or close the whole leaf.
	local DOOR_SWAP = {}
	for _, part in ipairs({"b", "t"}) do
		DOOR_SWAP[n("door_room_" .. part)] = n("door_room_" .. part .. "_open")
		DOOR_SWAP[n("door_room_" .. part .. "_open")] = n("door_room_" .. part)
	end
	local function toggle_room_door(pos)
		local node = core.get_node(pos)
		local other = node.name:find("_b") and {x = pos.x, y = pos.y + 1, z = pos.z} or {x = pos.x, y = pos.y - 1, z = pos.z}
		for _, p in ipairs({pos, other}) do
			local nd = core.get_node(p)
			if DOOR_SWAP[nd.name] then core.swap_node(p, {name = DOOR_SWAP[nd.name], param2 = nd.param2}) end
		end
	end
	for _, part in ipairs({"b", "t"}) do
		for _, open in ipairs({false, true}) do
			local t = T("door_room_" .. part)
			reg("door_room_" .. part .. (open and "_open" or ""), {
				description = "Room Door", sounds = sounds.wood,
				tiles = {T("wood"), T("wood"), T("wood"), T("wood"), t, t .. "^[transformFX"},
				walkable = not open, drop = n("door_room_b"),
				groups = {choppy = 2, oddly_breakable_by_hand = 2, not_in_creative_inventory = (part == "t" or open) and 1 or 0},
				node_box = {type = "fixed", fixed = open and {-0.5, -0.5, -0.5, -0.38, 0.5, 0.5} or {-0.5, -0.5, -0.06, 0.5, 0.5, 0.06}},
				on_rightclick = function(pos) toggle_room_door(pos) end,
			})
		end
	end

	-- staff rooms and offices: desk with a PC (single monitor, keyboard, mouse), tower beside it, office chair,
	-- a filing cabinet in a corner and one painting. Desk and tower have their backs on -Z and face +Z.
	reg("office_desk", {
		description = "Office Desk with Computer", sounds = sounds.wood,
		tiles = {T("wood"), T("wood"), T("wood"), T("wood"), T("wood"), T("wood")},
		node_box = {type = "fixed", fixed = {
			{-0.5, 0.42, -0.5, 0.5, 0.5, 0.5},                    -- top, flush with the node so the screen sits on it
			{-0.48, -0.5, -0.46, -0.42, 0.42, 0.46}, {0.42, -0.5, -0.46, 0.48, 0.42, 0.46},
			{-0.42, -0.1, -0.46, 0.42, 0.42, -0.42},              -- back panel
		}},
	})
	reg("office_screen", {
		description = "Computer Monitor, Keyboard and Mouse", walkable = false,
		tiles = {T("pc_dark"), T("pc_dark"), T("pc_dark"), T("pc_dark"), T("monitor"), T("pc_dark")},
		groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
		-- stands on the desk, in the node above it
		node_box = {type = "fixed", fixed = {
			{-0.3, -0.22, -0.32, 0.3, 0.2, -0.27},                -- screen
			{-0.04, -0.5, -0.3, 0.04, -0.22, -0.26},              -- stand
			{-0.14, -0.5, -0.4, 0.14, -0.48, -0.2},               -- foot
			{-0.28, -0.5, -0.05, 0.22, -0.47, 0.13},              -- keyboard
			{0.3, -0.5, 0.0, 0.36, -0.47, 0.09},                  -- mouse
		}},
	})
	reg("pc_tower", {
		description = "Computer Tower",
		tiles = {T("pc_dark"), T("pc_dark"), T("pc_dark"), T("pc_dark"), T("pc_front"), T("pc_dark")},
		node_box = {type = "fixed", fixed = {-0.15, -0.5, -0.3, 0.15, 0.1, 0.25}},
	})
	reg("office_chair", {
		description = "Office Chair", tiles = {T("chair"), T("metal"), T("chair")},
		node_box = {type = "fixed", fixed = {
			{-0.25, -0.05, -0.25, 0.25, 0.03, 0.25},              -- seat
			{-0.23, 0.03, 0.2, 0.23, 0.5, 0.26},                  -- back (+Z side: the chair faces -Z, the desk)
			{-0.03, -0.45, -0.03, 0.03, -0.05, 0.03},
			{-0.22, -0.5, -0.03, 0.22, -0.45, 0.03}, {-0.03, -0.5, -0.22, 0.03, -0.45, 0.22},
		}},
	})
	reg("cabinet", {
		description = "Filing Cabinet",
		tiles = {T("cabinet_side"), T("cabinet_side"), T("cabinet_side"), T("cabinet_side"), T("cabinet"), T("cabinet_side")},
		node_box = {type = "fixed", fixed = {-0.4, -0.5, -0.5, 0.4, 0.45, 0.2}},
	})
	for i = 1, 4 do
		reg("painting_" .. i, {
			description = "Painting", walkable = false, sunlight_propagates = true, sounds = sounds.wood,
			tiles = {T("wood"), T("wood"), T("wood"), T("wood"), T("painting_" .. i), T("wood")},
			node_box = {type = "fixed", fixed = {-0.4, -0.3, -0.5, 0.4, 0.3, -0.45}},
		})
	end

	-- snack and drink vending machines (generic, no brands): two nodes tall, back against a corridor wall
	reg("vending_b", {
		description = "Vending Machine",
		tiles = {T("vending_side"), T("vending_side"), T("vending_side"), T("vending_side"), T("vending_b"), T("vending_side")},
		node_box = {type = "fixed", fixed = {-0.48, -0.5, -0.5, 0.48, 0.5, 0.3}},
		light_source = 4,
	})
	reg("vending_t", {
		description = "Vending Machine", drop = "",
		groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
		tiles = {T("vending_side"), T("vending_side"), T("vending_side"), T("vending_side"), T("vending_t"), T("vending_side")},
		node_box = {type = "fixed", fixed = {-0.48, -0.5, -0.5, 0.48, 0.45, 0.3}},
		light_source = 6,
	})

	-- stairwell signs: black tactile plate beside each stair door, "STAIR A / FLOOR 2" (video 11:01, 15:50).
	-- One node per stair and floor; the texture is the stair half and the floor half combined.
	local stair_sign = {}
	local function sign_id(name) return (name:gsub("^ST%.", ""):gsub("[^%w]", "")) end
	function DEC.register_stair_signs(stairs, nlevels)
		for _, s in ipairs(stairs or {}) do
			local id = sign_id(s.name or "")
			if id ~= "" then
				for lv = 1, nlevels do
					local fl = lv == 1 and "B" or tostring(lv - 1)
					local nm = ("stairsign_%s_%s"):format(id, fl)
					if not stair_sign[nm] then
						-- a nodebox shows only the part of the texture inside its box, so the 64x64 plate sits in
						-- the middle 60% of a 106x106 canvas (the box spans -0.3..0.3); a bare 64x64 came out cropped
						local face = ("[combine:106x106:21,21=%s:21,53=%s"):format(T("ss_" .. id), T("sf_" .. fl))
						reg(nm, {
							description = ("Stair %s, Floor %s Sign"):format(id, fl), tiles = {T("sign_back"), T("sign_back"),
								T("sign_back"), T("sign_back"), face, T("sign_back")},
							walkable = false, sunlight_propagates = true,
							groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
							node_box = {type = "fixed", fixed = {-0.3, -0.3, -0.5, 0.3, 0.3, -0.45}},
						})
						stair_sign[nm] = true
					end
				end
			end
		end
	end
	DEC.sign_id = sign_id

	-- room-number signs (WEVE-9, SEB and ACEB; TEB has its own from WEVE-3): a blue plate with the number,
	-- the face built from character textures, hung flat on the wall behind it (the node's -Z side)
	local room_sign = {}
	function DEC.register_room_signs(list)
		for _, r in ipairs(list or {}) do
			local label = r[4]
			local nm = "roomsign_" .. label:lower()
			if not room_sign[nm] then
				local parts = {"[combine:80x80:0,24=weve_roomsign.png"}
				local x = math.floor((80 - #label * 14) / 2)
				for i = 1, #label do
					parts[#parts + 1] = ("%d,29=weve_ch_%s.png"):format(x, label:sub(i, i))
					x = x + 14
				end
				local edge = "weve_sign_edge.png"
				reg(nm, {
					description = "Room " .. label .. " Sign", light_source = 3, walkable = false, sunlight_propagates = true,
					tiles = {edge, edge, edge, edge, table.concat(parts, ":"), edge},
					node_box = {type = "fixed", fixed = {-0.5, -0.2, -0.5, 0.5, 0.2, -0.44}},
					groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
				})
				room_sign[nm] = true
			end
		end
	end

	local NAMES = {"light_strip", "light_strip_run", "light_panel", "counter", "stool", "board_1", "board_2", "board_3",
	               "fountain", "bins", "locker", "toilet_stall", "stall_top", "sink", "mirror",
	               "door_room_b", "door_room_t", "office_desk", "office_screen", "pc_tower", "office_chair", "cabinet",
	               "painting_1", "painting_2", "painting_3", "painting_4", "vending_b", "vending_t"}
	function DEC.cids(C)
		C.decor = {}
		for _, k in ipairs(NAMES) do C.decor[k] = core.get_content_id(n(k)) end
		C.stairsign = {}
		for nm in pairs(stair_sign) do C.stairsign[nm] = core.get_content_id(n(nm)) end
		C.roomsign = {}
		for nm in pairs(room_sign) do C.roomsign[nm] = core.get_content_id(n(nm)) end
		return C
	end

	-- facedir for a direction in plan cells (cell z grows southwards = world -z): the node's +Z points that way
	local function p2(dx, dz) return core.dir_to_facedir({x = dx, y = 0, z = -dz}) end
	local DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
	local P2DIR = {[0] = {0, -1}, [1] = {1, 0}, [2] = {0, 1}, [3] = {-1, 0}}
	local function hash(a, b, c, d) return (a * 92821 + b * 68917 + c * 7919 + (d or 0) * 104729) % 1000 end

	-- o: {D, NL, STOREY, cell(lv,cx,cz), level_base(lv), setc, getc, C, built(lv), floors = {cid = true},
	--     windowish = {char = true}, style(lv, cx, cz) -> {lights = "strip"|"panel", counters, lockers}}
	function DEC.decorate(o)
		local C, X, cell, setc, getc = o.C, o.C.decor, o.cell, o.setc, o.getc
		local used = {}
		local count = {}
		local function bump(k) count[k] = (count[k] or 0) + 1 end
		local function key(lv, cx, cz) return lv .. ":" .. cx .. ":" .. cz end
		local function near_used(lv, cx, cz, r)
			for dz = -r, r do for dx = -r, r do if used[key(lv, cx + dx, cz + dz)] then return true end end end
			return false
		end
		-- a free floor cell: plan floor, a finished floor slab, nothing standing on it up to head height
		local function free(lv, cx, cz)
			if cell(lv, cx, cz) ~= "." then return false end
			local base = o.level_base(lv)
			if not o.floors[getc(cx, base, cz)] then return false end
			for h = 1, 3 do if getc(cx, base + h, cz) ~= C.air then return false end end
			return true
		end
		-- seats from the plan data mark classrooms and lecture halls; corridor kit stays out of them
		local seats = {}
		for _, f in ipairs(o.D.furniture or {}) do
			if f[4] == "desk" or f[4] == "chair" then seats[key(f[1], f[2], f[3])] = true end
		end
		local function near_seats(lv, cx, cz)
			for dz = -6, 6 do
				for dx = -6, 6 do
					if seats[key(lv, cx + dx, cz + dz)] then return true end
				end
			end
			return false
		end
		local function near_door(lv, cx, cz, r)
			for dz = -r, r do for dx = -r, r do if cell(lv, cx + dx, cz + dz) == "D" then return true end end end
			return false
		end

		local placed_signs = {}
		-- 0. room-number signs beside the doors (WEVE-9): at eye level on the corridor wall, before any other fitting
		for _, r in ipairs(o.D.room_signs or {}) do
			local lv, x, z, label, wx, wz = r[1], r[2], r[3], r[4], r[5], r[6]
			local cid = C.roomsign and C.roomsign["roomsign_" .. label:lower()]
			if cid and o.built(lv) then
				local base = o.level_base(lv)
				if getc(x, base + 2, z) == C.air and getc(x + wx, base + 2, z + wz) ~= C.air then
					setc(x, base + 2, z, cid, p2(-wx, -wz))
					used[key(lv, x, z)] = true
					placed_signs[#placed_signs + 1] = {x, base + 2, z, wx, wz, cid}
					bump("room_sign")
				end
			end
		end

		for lv = 1, o.NL do
			if o.built(lv) then
				local base = o.level_base(lv)
				local top = base + o.STOREY - 1

				-- 1. ceiling lights: restyle the lamps the builder placed
				for cz = 0, o.D.depth - 1 do
					for cx = 0, o.D.width - 1 do
						if getc(cx, top, cz) == C.lamp then
							local st = o.style(lv, cx, cz)
							if st.lights == "panel" then
								setc(cx, top, cz, X.light_panel); bump("light_panel")
							elseif st.lights == "strip" then
								-- run the strip along the longer open direction
								local runx, runz = 0, 0
								for t = 1, 3 do
									if cell(lv, cx + t, cz) == "." and cell(lv, cx - t, cz) == "." then runx = runx + 1 end
									if cell(lv, cx, cz + t) == "." and cell(lv, cx, cz - t) == "." then runz = runz + 1 end
								end
								local alongx = runx > runz
								local p = alongx and 1 or 0
								setc(cx, top, cz, X.light_strip, p); bump("light_strip")
								for _, s in ipairs({-1, 1}) do
									local ex, ez = alongx and cx + s or cx, alongx and cz or cz + s
									if cell(lv, ex, ez) == "." and getc(ex, top, ez) == C.air and getc(ex, top + 1, ez) ~= C.air then
										setc(ex, top, ez, X.light_strip_run, p)
									end
								end
							end
						end
					end
				end

				-- 2. study counters along windows, with stools
				for cz = 0, o.D.depth - 1 do
					for cx = 0, o.D.width - 1 do
						if free(lv, cx, cz) and o.style(lv, cx, cz).counters and not near_door(lv, cx, cz, 3) then
							for _, d in ipairs(DIRS) do
								local wx, wz = cx + d[1], cz + d[2]
								local px, pz = -d[2], d[1]            -- along the window
								if o.windowish[cell(lv, wx, wz)]
										and o.windowish[cell(lv, wx + px, wz + pz)] and o.windowish[cell(lv, wx - px, wz - pz)]
										and cell(lv, cx + px, cz + pz) == "." and cell(lv, cx - px, cz - pz) == "."
										and free(lv, cx - d[1], cz - d[2]) and cell(lv, cx - 2 * d[1], cz - 2 * d[2]) == "."
										and cell(lv, cx - 3 * d[1], cz - 3 * d[2]) == "."
										and hash(cx, cz, lv, 1) < 900 then
									-- counter faces into the room (its +Z away from the window); stool on the room side
									setc(cx, base + 1, cz, X.counter, p2(-d[1], -d[2])); bump("counter")
									used[key(lv, cx, cz)] = true
									if hash(cx, cz, lv, 2) < 650 then
										setc(cx - d[1], base + 1, cz - d[2], X.stool); bump("stool")
										used[key(lv, cx - d[1], cz - d[2])] = true
									end
									break
								end
							end
						end
					end
				end

				-- 3. along corridor walls: lockers in runs, notice boards, fountains, bins
				for cz = 0, o.D.depth - 1 do
					for cx = 0, o.D.width - 1 do
						if free(lv, cx, cz) and not used[key(lv, cx, cz)] and not near_door(lv, cx, cz, 2) then
							for di, d in ipairs(DIRS) do
								local wx, wz = cx + d[1], cz + d[2]
								local px, pz = -d[2], d[1]
								local solid = cell(lv, wx, wz) == "#" and getc(wx, base + 1, wz) ~= C.air
									and getc(wx, base + 2, wz) ~= C.air
								-- a straight wall with at least three cells of open floor in front of it
								if solid and cell(lv, wx + px, wz + pz) == "#" and cell(lv, wx - px, wz - pz) == "#"
										and cell(lv, cx + px, cz + pz) == "." and cell(lv, cx - px, cz - pz) == "."
										and cell(lv, cx - d[1], cz - d[2]) == "." and cell(lv, cx - 2 * d[1], cz - 2 * d[2]) == "."
										and cell(lv, cx - 3 * d[1], cz - 3 * d[2]) == "." then
									local face = p2(-d[1], -d[2])
									local st = o.style(lv, cx, cz)
									local seg = hash(math.floor(cx / 6), math.floor(cz / 6), lv, di)
									local r = hash(cx, cz, lv, di + 10)
									local in_room = near_seats(lv, cx, cz)
									if in_room and r >= 30 then
										-- a classroom or lecture hall: notice boards only, no lockers, fountains or bins
									elseif st.lockers and seg < 120 and not in_room then
										setc(cx, base + 1, cz, X.locker, face); setc(cx, base + 2, cz, X.locker, face)
										bump("locker"); used[key(lv, cx, cz)] = true
									elseif r < 30 and not near_used(lv, cx, cz, 3) then
										setc(cx, base + 2, cz, X["board_" .. (r % 3 + 1)], face)
										bump("board"); used[key(lv, cx, cz)] = true
									elseif r >= 30 and r < 38 and not near_used(lv, cx, cz, 6) then
										setc(cx, base + 1, cz, X.fountain, face)
										bump("fountain"); used[key(lv, cx, cz)] = true
									elseif r >= 38 and r < 52 and not near_used(lv, cx, cz, 4) then
										setc(cx, base + 1, cz, X.bins, face)
										bump("bins"); used[key(lv, cx, cz)] = true
									end
									break
								end
							end
						end
					end
				end
			end
		end

		-- 4. washrooms: the small enclosed room nearest each washroom sign (the signs' facing in the plan data is not
		-- reliable, so it isn't used) gets stalls along its longest wall and sinks along the opposite one
		local done = {}
		-- floor cells joined to (qx, qz) without leaving a box of radius R around the sign; "leak" counts the
		-- cells on the box edge, so a room closed off by its walls has almost none and a corridor has many
		local R = 6
		local function flood(lv, sx, sz, qx, qz)
			local room, list, stack = {[key(lv, qx, qz)] = true}, {}, {{qx, qz}}
			local leak = 0
			while #stack > 0 do
				local c = table.remove(stack)
				list[#list + 1] = c
				if math.abs(c[1] - sx) == R or math.abs(c[2] - sz) == R then leak = leak + 1 end
				for _, d in ipairs(DIRS) do
					local nx, nz = c[1] + d[1], c[2] + d[2]
					local k = key(lv, nx, nz)
					if not room[k] and cell(lv, nx, nz) == "." and math.abs(nx - sx) <= R and math.abs(nz - sz) <= R then
						room[k] = true; stack[#stack + 1] = {nx, nz}
					end
				end
			end
			return list, room, leak
		end
		for _, f in ipairs(o.D.furniture or {}) do
			local lv, sx, sz, kind = f[1], f[2], f[3], f[4]
			if kind:sub(1, 5) == "sign_" and o.built(lv) then
				local pick, seen = nil, {}
				for r = 0, 4 do
					for dz = -r, r do
						for dx = -r, r do
							local qx, qz = sx + dx, sz + dz
							if (math.abs(dx) == r or math.abs(dz) == r) and cell(lv, qx, qz) == "."
									and not done[key(lv, qx, qz)] and not seen[key(lv, qx, qz)] then
								local list, room, leak = flood(lv, sx, sz, qx, qz)
								for k in pairs(room) do seen[k] = true end
								if #list >= 6 and leak <= 6 and (not pick or leak < pick.leak) then
									pick = {list = list, room = room, leak = leak}
								end
							end
						end
					end
				end
				if pick then
					local list, room = pick.list, pick.room
					for _, c in ipairs(list) do done[key(lv, c[1], c[2])] = true end
					local base = o.level_base(lv)
					-- no corridor fittings inside a washroom: take back any locker, board, fountain or bin that
					-- step 3 put on these cells (the washroom's walls looked like a corridor wall to it)
					local corridor_kit = {[X.locker] = "locker", [X.board_1] = "board", [X.board_2] = "board",
						[X.board_3] = "board", [X.fountain] = "fountain", [X.bins] = "bins"}
					for _, c in ipairs(list) do
						local had = false
						for h = 1, 2 do
							local what = corridor_kit[getc(c[1], base + h, c[2])]
							if what then
								setc(c[1], base + h, c[2], C.air, 0); had = what
							end
						end
						if had then
							count[had] = (count[had] or 1) - 1
							used[key(lv, c[1], c[2])] = nil
						end
					end
					-- cells against each wall direction, away from the room's doorway
					local by = {{}, {}, {}, {}}
					for _, c in ipairs(list) do
						local doorway = false
						for _, d in ipairs(DIRS) do
							for t = 1, 2 do
								local qx, qz = c[1] + d[1] * t, c[2] + d[2] * t
								if cell(lv, qx, qz) == "." and not room[key(lv, qx, qz)] then doorway = true end
							end
						end
						if not doorway and free(lv, c[1], c[2]) then
							for di, d in ipairs(DIRS) do
								if cell(lv, c[1] + d[1], c[2] + d[2]) ~= "." and room[key(lv, c[1] - d[1], c[2] - d[2])] then
									table.insert(by[di], c)
								end
							end
						end
					end
					local best = 1
					for di = 2, 4 do if #by[di] > #by[best] then best = di end end
					local opp = ({2, 1, 4, 3})[best]
					local function place_row(di, maxn, fn)
						local d = DIRS[di]
						local placed = 0
						table.sort(by[di], function(a, b) return a[1] + a[2] * 1000 < b[1] + b[2] * 1000 end)
						for _, c in ipairs(by[di]) do
							if placed < maxn and free(lv, c[1], c[2]) and not used[key(lv, c[1], c[2])] then
								fn(c, p2(-d[1], -d[2]), base)
								used[key(lv, c[1], c[2])] = true
								placed = placed + 1
							end
						end
						return placed
					end
					local stalls = place_row(best, math.max(1, math.min(6, math.floor(#list / 5))), function(c, face, b)
						setc(c[1], b + 1, c[2], X.toilet_stall, face); setc(c[1], b + 2, c[2], X.stall_top, face)
						bump("toilet_stall")
					end)
					if stalls > 0 then
						-- sinks on the opposite wall, else a side wall, else what is left of the stall wall
						local want = math.max(1, math.min(4, stalls))
						local sides = best <= 2 and {3, 4} or {1, 2}
						for _, di in ipairs({opp, sides[1], sides[2], best}) do
							if want > 0 then
								want = want - place_row(di, want, function(c, face, b)
									setc(c[1], b + 1, c[2], X.sink, face); setc(c[1], b + 2, c[2], X.mirror, face)
									bump("sink")
								end)
							end
						end
						bump("washroom")
					end
				end
			end
		end

		-- 5. a stair sign on the corridor side of each switchback stair door, on the wall beside the doorway
		for _, s in ipairs(o.D.stairs or {}) do
			local id = sign_id(s.name or "")
			for lv = math.max(1, s.lo + 1), math.min(o.NL, s.hi + 1) do
				local door = s.door or {}
				if id ~= "" and o.built(lv) and #door > 0 and cell(lv, door[1][1], door[1][2]) ~= " " then
					local nm = ("stairsign_%s_%s"):format(id, lv == 1 and "B" or tostring(lv - 1))
					local cid = C.stairsign[nm]
					-- which way is out of the stairwell, from where the doorway sits against the stair box
					local dx0, dz0 = door[1][1], door[1][2]
					local out
					if dx0 > s.x1 then out = {1, 0} elseif dx0 < s.x0 then out = {-1, 0}
					elseif dz0 > s.z1 then out = {0, 1} elseif dz0 < s.z0 then out = {0, -1} end
					if cid and out then
						-- over the doorway, on the corridor side, against the wall above the opening
						local base = o.level_base(lv)
						local order = {math.floor((#door + 1) / 2)}
						for k = 1, #door do order[#order + 1] = k end
						local face = p2(out[1], out[2])
						local placed = false
						for _, k in ipairs(order) do
							local dx, dz = door[k][1], door[k][2]
							local fx, fz = dx + out[1], dz + out[2]
							if not placed and getc(dx, base + 4, dz) ~= C.air and getc(fx, base + 4, fz) == C.air
									and cell(lv, fx, fz) == "." then
								setc(fx, base + 4, fz, cid, face); placed = true
							end
						end
						-- else on the wall just past either end of the doorway, at eye level
						local ax, az = math.abs(out[2]), math.abs(out[1])
						for _, e in ipairs({{door[1], -1}, {door[#door], 1}}) do
							local wx, wz = e[1][1] + ax * e[2], e[1][2] + az * e[2]
							local fx, fz = wx + out[1], wz + out[2]
							if not placed and getc(wx, base + 2, wz) ~= C.air and getc(fx, base + 2, fz) == C.air
									and cell(lv, fx, fz) == "." then
								setc(fx, base + 2, fz, cid, face); placed = true
							end
						end
						-- else hung from the ceiling in the middle of the doorway
						local mid = door[order[1]]
						if not placed and getc(mid[1], base + 4, mid[2]) == C.air and getc(mid[1], base + 1, mid[2]) == C.air then
							setc(mid[1], base + 4, mid[2], cid, face); placed = true
						end
						if placed then bump("stair_sign") end
					end
				end
			end
		end

		-- 6. washroom door signs that float in a room with no wall behind them: turn them to the wall they are on
		for _, f in ipairs(o.D.furniture or {}) do
			local lv, sx, sz, kind = f[1], f[2], f[3], f[4]
			if kind:sub(1, 5) == "sign_" and o.built(lv) then
				local base = o.level_base(lv)
				local y = base + 3
				local cid = getc(sx, y, sz)
				if cid ~= C.air then
					local function solid_at(dx, dz) return getc(sx + dx, y, sz + dz) ~= C.air and cell(lv, sx + dx, sz + dz) ~= "." end
					local fd = P2DIR[(f[5] or 0) % 4]
					if not solid_at(-fd[1], -fd[2]) then
						local fixed = false
						for p = 0, 3 do
							local d = P2DIR[p]
							if not fixed and solid_at(-d[1], -d[2]) and getc(sx + d[1], y, sz + d[2]) == C.air then
								setc(sx, y, sz, cid, p); fixed = true
							end
						end
						if not fixed then setc(sx, y, sz, C.air, 0) end
						bump(fixed and "sign_turned" or "sign_removed")
					end
				end
			end
		end

		-- 7. room doors: a wood leaf in every 1-3 cell gap of a one-cell partition that has a room on one side
		local stair_cells = {}
		for _, st in ipairs(o.D.stairs or {}) do
			for cz = st.z0 - 1, st.z1 + 1 do for cx = st.x0 - 1, st.x1 + 1 do stair_cells[cx .. ":" .. cz] = true end end
			for _, d in ipairs(st.door or {}) do stair_cells[d[1] .. ":" .. d[2]] = true end
		end
		for _, e in ipairs(o.D.elevators or {}) do
			for cz = e.z0 - 2, e.z1 + 2 do for cx = e.x0 - 2, e.x1 + 2 do stair_cells[cx .. ":" .. cz] = true end end
		end
		local function wall(lv, cx, cz) return cell(lv, cx, cz) == "#" end
		local function floor(lv, cx, cz) return cell(lv, cx, cz) == "." end
		local ROOM_MAX = 700
		-- the floor reached from (sx, sz) without crossing the barrier cells; nil if it is bigger than a room
		local function region(lv, sx, sz, barrier)
			local seen, list, stack = {[sx .. ":" .. sz] = true}, {}, {{sx, sz}}
			while #stack > 0 do
				local c = table.remove(stack)
				list[#list + 1] = c
				if #list > ROOM_MAX then return nil end
				for _, d in ipairs(DIRS) do
					local nx, nz = c[1] + d[1], c[2] + d[2]
					local k = nx .. ":" .. nz
					if not seen[k] and not barrier[k] and floor(lv, nx, nz) then seen[k] = true; stack[#stack + 1] = {nx, nz} end
				end
			end
			return list, seen
		end
		local rooms = {}
		for lv = 1, o.NL do
			if o.built(lv) then
				local base = o.level_base(lv)
				local doorcell = {}
				for cz = 1, o.D.depth - 2 do
					for cx = 1, o.D.width - 2 do
						-- axis a: the partition runs along a (ax, az); the gap is w cells long starting here
						for _, ax in ipairs({{1, 0}, {0, 1}}) do
							local px, pz = ax[2], ax[1]   -- across the partition
							-- partitions one or two cells thick (th); the leaf hangs in the first row of the gap
							local done_here = false
							for th = 1, 2 do
							for w = 1, 3 do
								if done_here then break end
								local ok = true
								for r = 0, th - 1 do
									local rx, rz = cx + r * px, cz + r * pz
									ok = ok and wall(lv, rx - ax[1], rz - ax[2]) and wall(lv, rx - 2 * ax[1], rz - 2 * ax[2])
										and wall(lv, rx + w * ax[1], rz + w * ax[2]) and wall(lv, rx + (w + 1) * ax[1], rz + (w + 1) * ax[2])
									for k = 0, w - 1 do
										local gx, gz = rx + k * ax[1], rz + k * ax[2]
										ok = ok and floor(lv, gx, gz) and not doorcell[gx .. ":" .. gz] and not stair_cells[gx .. ":" .. gz]
											and getc(gx, base + 1, gz) == C.air and getc(gx, base + 2, gz) == C.air
											and o.floors[getc(gx, base, gz)] ~= nil
									end
								end
								-- open floor on both faces of the partition, beside the gap too
								for k = -1, w - 1 do
									local gx, gz = cx + k * ax[1], cz + k * ax[2]
									ok = ok and floor(lv, gx + th * px, gz + th * pz) and floor(lv, gx - px, gz - pz)
								end
								if ok then
									local barrier = {}
									for r = 0, th - 1 do
										for k = 0, w - 1 do barrier[(cx + k * ax[1] + r * px) .. ":" .. (cz + k * ax[2] + r * pz)] = true end
									end
									local ax_, az_ = cx + th * px, cz + th * pz
									local bx_, bz_ = cx - px, cz - pz
									local ra, sa = region(lv, ax_, az_, barrier)
									local rb, sb = region(lv, bx_, bz_, barrier)
									-- a room on at least one side, and the two sides really are separated by this gap
									if (ra or rb) and not (ra and sa[bx_ .. ":" .. bz_]) and not (rb and sb[ax_ .. ":" .. az_]) then
										local face = p2(px, pz)
										for r = 0, th - 1 do
											for k = 0, w - 1 do
												local gx, gz = cx + k * ax[1] + r * px, cz + k * ax[2] + r * pz
												doorcell[gx .. ":" .. gz] = true
												if r == 0 then
													setc(gx, base + 1, gz, X.door_room_b, face)
													setc(gx, base + 2, gz, X.door_room_t, face)
												end
												-- close the wall over the opening, copying the partition beside it
												for h = 3, o.STOREY - 2 do
													local wc = getc(cx - ax[1] + r * px, base + h, cz - ax[2] + r * pz)
													if getc(gx, base + h, gz) == C.air and wc ~= C.air then setc(gx, base + h, gz, wc, 0) end
												end
											end
										end
										bump(th == 1 and "room_door" or "room_door_thick")
										local small = (ra and rb) and ((#ra < #rb) and {ra, ax_, az_} or {rb, bx_, bz_})
											or (ra and {ra, ax_, az_} or {rb, bx_, bz_})
										rooms[#rooms + 1] = {lv = lv, cells = small[1], door = {cx, cz, w, ax}}
										done_here = true
									end
								end
							end
							end
						end
					end
				end
			end
		end

		-- 8. staff rooms and offices: a small room with no seats, no washroom fittings and one door gets a desk with
		-- a PC, a tower, a chair, a corner cabinet and one painting
		local claimed = {}
		local PAINT = 0
		for _, r in ipairs(rooms) do
			local lv, list = r.lv, r.cells
			local base = o.level_base(lv)
			local ok = #list >= 9 and #list <= 120
			local inroom = {}
			for _, c in ipairs(list) do
				local k = c[1] .. ":" .. c[2]
				inroom[k] = true
				if claimed[lv .. ":" .. k] or seats[key(lv, c[1], c[2])] then ok = false end
				for h = 1, 2 do
					local v = getc(c[1], base + h, c[2])
					if v == X.toilet_stall or v == X.sink or v == X.door_room_b then ok = false end
				end
			end
			if ok then
				local kit = {[X.locker] = true, [X.board_1] = true, [X.board_2] = true, [X.board_3] = true,
					[X.fountain] = true, [X.bins] = true}
				for _, c in ipairs(list) do
					claimed[lv .. ":" .. c[1] .. ":" .. c[2]] = true
					for h = 1, 2 do
						if kit[getc(c[1], base + h, c[2])] then setc(c[1], base + h, c[2], C.air, 0) end
					end
				end
				local dx0, dz0 = r.door[1], r.door[2]
				local function far_from_door(cx, cz) return math.abs(cx - dx0) + math.abs(cz - dz0) >= 3 end
				local function open(cx, cz) return inroom[cx .. ":" .. cz] and getc(cx, base + 1, cz) == C.air end
				-- wall-backed cells: d is the direction to the wall
				local backed = {}
				for _, c in ipairs(list) do
					for di, d in ipairs(DIRS) do
						if wall(lv, c[1] + d[1], c[2] + d[2]) and getc(c[1] + d[1], base + 2, c[2] + d[2]) ~= C.air
								and far_from_door(c[1], c[2]) then
							backed[#backed + 1] = {c[1], c[2], d}
						end
					end
				end
				table.sort(backed, function(a, b) return a[1] * 1000 + a[2] < b[1] * 1000 + b[2] end)
				local desk
				for _, b in ipairs(backed) do
					local d = b[3]
					local fx, fz = b[1] - d[1], b[2] - d[2]           -- in front of the desk
					local sx, sz = b[1] + d[2], b[2] + d[1]           -- beside it, along the wall
					if not desk and open(b[1], b[2]) and open(fx, fz) and open(sx, sz)
							and wall(lv, sx + d[1], sz + d[2]) then
						local face = p2(-d[1], -d[2])
						setc(b[1], base + 1, b[2], X.office_desk, face)
						setc(b[1], base + 2, b[2], X.office_screen, face)
						setc(sx, base + 1, sz, X.pc_tower, face)
						setc(fx, base + 1, fz, X.office_chair, face)
						desk = {b[1], b[2], d}
					end
				end
				-- cabinet in a corner: two walls meeting at the cell
				local cab
				for _, c in ipairs(list) do
					if not cab and open(c[1], c[2]) and far_from_door(c[1], c[2])
							and not (desk and math.abs(c[1] - desk[1]) + math.abs(c[2] - desk[2]) <= 2) then
						for i = 1, 4 do
							local a, b2 = DIRS[i], DIRS[({3, 4, 2, 1})[i]]
							if not cab and wall(lv, c[1] + a[1], c[2] + a[2]) and wall(lv, c[1] + b2[1], c[2] + b2[2]) then
								setc(c[1], base + 1, c[2], X.cabinet, p2(-a[1], -a[2])); cab = c
							end
						end
					end
				end
				-- one painting at eye level on a wall, away from the desk and the door
				local painted = false
				for _, b in ipairs(backed) do
					local d = b[3]
					if not painted and getc(b[1], base + 2, b[2]) == C.air
							and not (desk and b[1] == desk[1] and b[2] == desk[2])
							and not (cab and b[1] == cab[1] and b[2] == cab[2])
							and not (desk and d[1] == desk[3][1] and d[2] == desk[3][2]) then
						PAINT = PAINT % 4 + 1
						setc(b[1], base + 2, b[2], X["painting_" .. PAINT], p2(-d[1], -d[2]))
						painted = true
					end
				end
				if desk then bump("staff_room") end
			end
		end

		-- 9. vending machines: two per floor, back to a straight corridor wall with a clear aisle in front,
		-- outside rooms and away from doors, as far apart as possible
		for lv = 1, o.NL do
			if o.built(lv) then
				local base = o.level_base(lv)
				local cand = {}
				for cz = 2, o.D.depth - 3 do
					for cx = 2, o.D.width - 3 do
						if free(lv, cx, cz) and not claimed[lv .. ":" .. cx .. ":" .. cz] and not used[key(lv, cx, cz)]
								and not near_seats(lv, cx, cz) and not near_door(lv, cx, cz, 3) then
							for _, d in ipairs(DIRS) do
								local px, pz = d[2], d[1]
								local wx, wz = cx + d[1], cz + d[2]
								if wall(lv, wx, wz) and wall(lv, wx + px, wz + pz) and wall(lv, wx - px, wz - pz)
										and getc(wx, base + 1, wz) ~= C.air and getc(wx, base + 2, wz) ~= C.air
										and free(lv, cx + px, cz + pz) and free(lv, cx - px, cz - pz)
										and free(lv, cx - d[1], cz - d[2]) and free(lv, cx - 2 * d[1], cz - 2 * d[2])
										and free(lv, cx - 3 * d[1], cz - 3 * d[2]) then
									local doorish = false
									for dz = -2, 2 do for dx = -2, 2 do
										local v = getc(cx + dx, base + 1, cz + dz)
										if v == X.door_room_b or v == X.door_room_b_open then doorish = true end
									end end
									if not doorish then cand[#cand + 1] = {cx, cz, d} end
									break
								end
							end
						end
					end
				end
				if #cand > 0 then
					-- the first pick, then the candidate farthest from it
					local a = cand[math.floor(#cand / 3) + 1]
					local b, bd = nil, -1
					for _, c in ipairs(cand) do
						local dd = (c[1] - a[1]) ^ 2 + (c[2] - a[2]) ^ 2
						if dd > bd then b, bd = c, dd end
					end
					for _, v in ipairs({a, b}) do
						if v and getc(v[1], base + 1, v[2]) == C.air then
							local face = p2(-v[3][1], -v[3][2])
							setc(v[1], base + 1, v[2], X.vending_b, face)
							setc(v[1], base + 2, v[2], X.vending_t, face)
							used[key(lv, v[1], v[2])] = true
							bump("vending")
						end
					end
				end
			end
		end
		-- 10. room signs stay on the wall: once every fitting is in, take down any sign that has lost the wall
		-- behind it or that has something (a door leaf, another sign) hanging in front of it
		for _, s in ipairs(placed_signs) do
			local x, y, z, wx, wz, cid = s[1], s[2], s[3], s[4], s[5], s[6]
			if getc(x, y, z) == cid then
				local back, front = getc(x + wx, y, z + wz), getc(x - wx, y, z - wz)
				local backed = back ~= C.air and back ~= X.door_room_t and back ~= X.door_room_b
				if not backed or front ~= C.air then
					setc(x, y, z, C.air, 0)
					count.room_sign = (count.room_sign or 1) - 1
					bump("room_sign_removed")
				end
			end
		end
		return count
	end

	return DEC
end
