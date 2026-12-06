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

	local NAMES = {"light_strip", "light_strip_run", "light_panel", "counter", "stool", "board_1", "board_2", "board_3",
	               "fountain", "bins", "locker", "toilet_stall", "stall_top", "sink", "mirror"}
	function DEC.cids(C)
		C.decor = {}
		for _, k in ipairs(NAMES) do C.decor[k] = core.get_content_id(n(k)) end
		C.stairsign = {}
		for nm in pairs(stair_sign) do C.stairsign[nm] = core.get_content_id(n(nm)) end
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
		return count
	end

	return DEC
end
