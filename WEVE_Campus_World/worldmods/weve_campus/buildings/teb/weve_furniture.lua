-- WEVE fittings shared by the three building mods: classroom desks, lounge couches, washroom signs,
-- stair handrails and solid elevator-shaft walls. Each mod loads its own copy, so node names carry
-- that mod's prefix and a world keeps working whichever WEVE mods are enabled.
-- PREFIX is the node-name prefix: "<mod>:" for a building mod, "weve_campus:<building>_" inside weve_campus.
return function(PREFIX, sounds)
	local F = {}
	local function n(s) return PREFIX .. s end
	local function T(s) return "weve_" .. s .. ".png" end
	local function reg(name, def)
		def.is_ground_content = false
		def.groups = def.groups or {choppy = 2, oddly_breakable_by_hand = 2}
		def.sounds = def.sounds or sounds.wood
		core.register_node(n(name), def)
	end

	-- desk with its chair; the student faces the node's +Z side (the board)
	reg("desk", {
		description = "Classroom Desk", drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir",
		tiles = {T("desk_top"), T("metal_dark"), T("metal_dark"), T("metal_dark"), T("desk_front"), T("desk_front")},
		node_box = {type = "fixed", fixed = {
			{-0.5, 0.2, 0.05, 0.5, 0.28, 0.5},          -- desktop
			{-0.45, 0.0, 0.42, 0.45, 0.2, 0.46},        -- modesty panel
			{-0.46, -0.5, 0.4, -0.4, 0.2, 0.47}, {0.4, -0.5, 0.4, 0.46, 0.2, 0.47},
			{-0.25, -0.06, -0.4, 0.25, 0.0, -0.02},     -- chair seat
			{-0.25, 0.0, -0.46, 0.25, 0.45, -0.4},      -- chair back
			{-0.22, -0.5, -0.38, -0.17, -0.06, -0.33}, {0.17, -0.5, -0.38, 0.22, -0.06, -0.33},
			{-0.22, -0.5, -0.09, -0.17, -0.06, -0.04}, {0.17, -0.5, -0.09, 0.22, -0.06, -0.04},
		}},
		selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.46, 0.5, 0.45, 0.5}},
		collision_box = {type = "fixed", fixed = {-0.5, -0.5, -0.46, 0.5, 0.28, 0.5}},
	})

	-- couch: seat opens towards +Z, back rest on the -Z side (against the wall)
	reg("couch", {
		description = "Lounge Couch", drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir",
		tiles = {T("couch")},
		node_box = {type = "fixed", fixed = {
			{-0.5, -0.5, -0.5, 0.5, -0.38, 0.45},       -- plinth
			{-0.5, -0.38, -0.3, 0.5, -0.08, 0.45},      -- seat cushion
			{-0.5, -0.38, -0.5, 0.5, 0.42, -0.3},       -- back rest
		}},
	})

	-- washroom signs hang against the wall plane on the node's -Z side, readable from +Z
	for _, k in ipairs({{"men", "Men's Washroom"}, {"women", "Women's Washroom"}, {"all", "All-Gender Washroom"}}) do
		reg("sign_" .. k[1], {
			description = k[2] .. " Sign", drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir",
			light_source = 4, walkable = false, sunlight_propagates = true,
			tiles = {T("sign_edge"), T("sign_edge"), T("sign_edge"), T("sign_edge"), T("sign_" .. k[1]), T("sign_edge")},
			node_box = {type = "fixed", fixed = {-0.42, -0.42, -0.5, 0.42, 0.42, -0.44}},
			groups = {cracky = 3, oddly_breakable_by_hand = 2}, sounds = sounds.metal,
		})
	end

	-- handrail along the node's +Z edge: guards the drop without blocking the step
	reg("handrail", {
		description = "Stair Handrail", drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir",
		sunlight_propagates = true, tiles = {T("rail")}, groups = {cracky = 3}, sounds = sounds.metal,
		node_box = {type = "fixed", fixed = {
			{-0.5, 0.32, 0.4, 0.5, 0.42, 0.5},
			{-0.04, -0.5, 0.43, 0.04, 0.32, 0.48},
			{-0.5, -0.5, 0.43, -0.42, 0.32, 0.48},
		}},
		collision_box = {type = "fixed", fixed = {-0.5, -0.5, 0.4, 0.5, 0.75, 0.5}},
	})

	reg("shaft", {description = "Elevator Shaft Wall", tiles = {T("shaft")}, groups = {cracky = 2}, sounds = sounds.metal})

	function F.cids(C)
		for _, k in ipairs({"desk", "couch", "sign_men", "sign_women", "sign_all", "handrail", "shaft"}) do
			C[k] = core.get_content_id(n(k))
		end
		return C
	end

	-- facedir for a direction in plan cells (cell z grows southwards = world -z)
	function F.p2(dx, dz) return core.dir_to_facedir({x = dx, y = 0, z = -dz}) end

	-- place D.furniture entries {level, x, z, kind, facedir}
	function F.place(list, setc, getc, C, level_base, built)
		local placed = 0
		for _, f in ipairs(list or {}) do
			local lv, x, z, kind, p2 = f[1], f[2], f[3], f[4], f[5]
			if built(lv) and C[kind] then
				local base = level_base(lv)
				local h = kind:sub(1, 5) == "sign_" and 3 or 1
				if getc(x, base + h, z) == C.air and (h == 3 or getc(x, base, z) ~= C.air) then
					setc(x, base + h, z, C[kind], p2)
					placed = placed + 1
				end
			end
		end
		return placed
	end

	-- Make every room reachable on foot. The drawings show doors as swing arcs, which are not walls, so most
	-- doorways come through as gaps; where a room still comes out sealed (a door drawn inside a thick wall,
	-- a leaf drawn closed), this opens a doorway through the partition into the circulation. Slivers too
	-- small to be rooms (wall cavities, pipe chases) are filled in instead. Runs once on the plan grid when
	-- the mod loads, before anything is built, and keeps furniture off the doorways it opens.
	function F.open_rooms(D)
		local FLOOR, CARVE = {["."] = true}, {["#"] = true}
		local function wally(c) return c ~= " " and not FLOOR[c] end
		local opened, filled = 0, 0
		local clear = {}
		for lv, level in ipairs(D.levels) do
			local rows = level.rows
			-- door positions read from the drawings' door swings (D.plan_doors, {level, x, z}), if the building has them
			local pd = {}
			for _, p in ipairs(D.plan_doors or {}) do if p[1] == lv then pd[#pd + 1] = p end end
			local H, W = #rows, 0
			for _, r in ipairs(rows) do W = math.max(W, #r) end
			local g = {}
			for cz = 0, H - 1 do
				local r = rows[cz + 1]
				for cx = 0, W - 1 do
					local c = r:sub(cx + 1, cx + 1)
					g[cz * W + cx] = c == "" and " " or c
				end
			end
			local function at(cx, cz) return (cx >= 0 and cx < W and cz >= 0 and cz < H) and g[cz * W + cx] or " " end
			-- cells that are not walkable floor on this level whatever the grid says, and cells on the stairs
			local solid, seed = {}, {}
			local function rect(t, x0, z0, x1, z1)
				for cz = math.max(0, math.min(z0, z1)), math.min(H - 1, math.max(z0, z1)) do
					for cx = math.max(0, math.min(x0, x1)), math.min(W - 1, math.max(x0, x1)) do t[cz * W + cx] = true end
				end
			end
			for _, e in ipairs(D.elevators or {}) do
				if lv >= e.lo + 1 and lv <= e.hi + 1 then
					rect(solid, e.x0, e.z0, e.x1, e.z1)
					if e.door then rect(solid, e.door[1], e.door[2], e.door[1], e.door[2]) end
				end
			end
			for _, sh in ipairs(D.shafts or {}) do
				if lv == sh.lv + 1 then rect(solid, sh.x0, sh.z0, sh.x1, sh.z1) end
			end
			for _, h in ipairs((D.holes or {})[lv] or {}) do rect(solid, h[1], h[2], h[3], h[4]) end
			-- a switchback is entered only along its bottom row (its doors); the rest of the well is flights
			-- and a landing block, so a room that only touches its side is not reached through it
			for _, s in ipairs(D.stairs or {}) do
				if lv >= s.lo + 1 and lv <= s.hi + 1 then
					rect(solid, s.x0, s.z0, s.x1, s.z1)
					local e = s.start == "max" and (s.axis == "z" and s.z1 or s.x1) or (s.axis == "z" and s.z0 or s.x0)
					if s.axis == "z" then rect(seed, s.x0, e, s.x1, e) else rect(seed, e, s.z0, e, s.z1) end
					for _, d in ipairs(s.door or {}) do rect(seed, d[1], d[2], d[1], d[2]) end
				end
			end
			for i in pairs(seed) do solid[i] = nil end
			-- a straight flight: the steps themselves, entered at the foot and left at the head
			for _, f in ipairs(D.straight or {}) do
				if lv == f.level + 1 or lv == f.level + 2 then
					local x0, x1 = f.x0 or f.x, f.x1 or f.x
					local z0, z1 = f.z0 or f.z, f.z1 or f.z
					if f.w then
						if f.dx == 0 then x1 = x0 + f.w - 1 else z1 = z0 + f.w - 1 end
					end
					local run = f.run or f.rise or 0
					rect(solid, x0, z0, x1 + f.dx * (run - 1), z1 + f.dz * (run - 1))
					if lv == f.level + 1 then
						rect(seed, x0 - f.dx, z0 - f.dz, x1 - f.dx, z1 - f.dz)
					else
						rect(seed, x0 + f.dx * run, z0 + f.dz * run, x1 + f.dx * run, z1 + f.dz * run)
					end
				end
			end
			local function walk(i) return FLOOR[g[i]] and not solid[i] end
			local DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
			for _ = 1, 12 do
				-- connected pieces of floor
				local comp, comps = {}, {}
				for i = 0, W * H - 1 do
					if walk(i) and not comp[i] then
						local k = #comps + 1
						local c = {cells = {}, x0 = 1e9, x1 = -1, z0 = 1e9, z1 = -1}
						comps[k] = c
						local stack = {i}
						comp[i] = k
						while #stack > 0 do
							local j = table.remove(stack)
							c.cells[#c.cells + 1] = j
							local cx, cz = j % W, math.floor(j / W)
							c.x0, c.x1 = math.min(c.x0, cx), math.max(c.x1, cx)
							c.z0, c.z1 = math.min(c.z0, cz), math.max(c.z1, cz)
							for _, d in ipairs(DIRS) do
								local nx, nz = cx + d[1], cz + d[2]
								local n = nz * W + nx
								if nx >= 0 and nx < W and nz >= 0 and nz < H and walk(n) and not comp[n] then
									comp[n] = k
									stack[#stack + 1] = n
								end
							end
						end
					end
				end
				if #comps == 0 then break end
				-- the circulation: everything joined to a stair, a straight flight or an entrance
				local net = {}
				for k, c in ipairs(comps) do
					for _, j in ipairs(c.cells) do
						local cx, cz = j % W, math.floor(j / W)
						if seed[j] then net[k] = true end
						for _, d in ipairs(DIRS) do
							if at(cx + d[1], cz + d[2]) == "D" then net[k] = true end
						end
						if net[k] then break end
					end
				end
				if next(net) == nil then
					local big = 1
					for k, c in ipairs(comps) do if #c.cells > #comps[big].cells then big = k end end
					net[big] = true
				end
				local changed = false
				for k, c in ipairs(comps) do
					if not net[k] then
						local n = #c.cells
						local narrow = math.min(c.x1 - c.x0, c.z1 - c.z0) + 1
						if n < 6 or narrow <= 1 or (narrow <= 2 and n <= 30) then
							for _, j in ipairs(c.cells) do g[j] = "#" end
							filled = filled + 1
							changed = true
						else
							-- doorway candidates: a run of 1-3 partition cells with this room on one side and
							-- the circulation (or failing that, another room) on the other, away from corners
							local best, bestnet = {}, false
							for _, j in ipairs(c.cells) do
								local cx, cz = j % W, math.floor(j / W)
								for _, d in ipairs(DIRS) do
									local wall = {}
									for t = 1, 4 do
										local qx, qz = cx + d[1] * t, cz + d[2] * t
										local qi = qz * W + qx
										local q = at(qx, qz)
										if t <= 3 and CARVE[q] and not solid[qi] and not seed[qi]
												and wally(at(qx + d[2], qz + d[1])) and wally(at(qx - d[2], qz - d[1])) then
											wall[#wall + 1] = qi
										else
											if t > 1 and walk(qi) and comp[qi] ~= k then
												local tonet = net[comp[qi]] == true
												if tonet and not bestnet then best, bestnet = {}, true end
												if tonet == bestnet then best[#best + 1] = {wall = wall, inner = j, outer = qi} end
											end
											break
										end
									end
								end
							end
							if #best > 0 then
								-- the candidate nearest the middle of the shared wall, thinnest wall first
								local mx, mz = 0, 0
								for _, b in ipairs(best) do mx, mz = mx + b.inner % W, mz + math.floor(b.inner / W) end
								mx, mz = mx / #best, mz / #best
								-- a candidate where the drawings show a door wins outright
								local function score(b)
									local s = (b.inner % W - mx) ^ 2 + (math.floor(b.inner / W) - mz) ^ 2 + #b.wall * 100
									if #pd > 0 then
										local w = b.wall[1] or b.outer
										local wx, wz = w % W + 0.5, math.floor(w / W) + 0.5
										local dmin = 1e9
										for _, p in ipairs(pd) do dmin = math.min(dmin, math.abs(p[2] - wx) + math.abs(p[3] - wz)) end
										if dmin <= 1.6 then s = s - 1e6 + dmin * 1000 end
									end
									return s
								end
								table.sort(best, function(a, b) return score(a) < score(b) end)
								local b = best[1]
								for _, w in ipairs(b.wall) do
									g[w] = "."
									clear[lv .. ":" .. w % W .. ":" .. math.floor(w / W)] = true
								end
								for _, w in ipairs({b.inner, b.outer}) do
									clear[lv .. ":" .. w % W .. ":" .. math.floor(w / W)] = true
								end
								opened = opened + 1
								changed = true
							end
						end
					end
				end
				if not changed then break end
			end
			for cz = 0, H - 1 do
				local t = {}
				for cx = 0, W - 1 do t[cx + 1] = g[cz * W + cx] end
				rows[cz + 1] = table.concat(t)
			end
		end
		-- keep furniture off the new doorways
		if D.furniture then
			local keep = {}
			for _, f in ipairs(D.furniture) do
				if not clear[f[1] .. ":" .. f[2] .. ":" .. f[3]] then keep[#keep + 1] = f end
			end
			D.furniture = keep
		end
		return opened, filled
	end

	-- No chairs in hallways (WEVE-108, WEVE-101). The furniture lists no longer have the desks (each with its
	-- chair) that stood in corridors and in openings onto them; lounge couches along corridor walls stay. A world
	-- built before that still has the hallway desks, so this removes every desk or couch of this building that is
	-- not on its furniture list, once per map block, without a rebuild. Call it after F.open_rooms(D), which
	-- settles the list. (The name is new so that it also runs in a world that loaded the first version of this
	-- cleanup, which removed couches too; /aceb_build puts those couches back.)
	-- get_origin() returns the building's origin, or nil while it has not been built.
	function F.register_seat_cleanup(D, level_base, get_origin)
		local keep = {}
		for _, f in ipairs(D.furniture or {}) do keep[f[1] .. ":" .. f[2] .. ":" .. f[3]] = f[4] end
		local seat_y = {}
		for lv = 1, #D.levels do seat_y[level_base(lv) + 1] = lv end
		core.register_lbm({
			name = n("hallway_desks_removed"),
			label = "Remove desks and chairs standing in hallways (WEVE-108)",
			nodenames = {n("desk"), n("couch")},
			run_at_every_load = false,
			action = function(pos, node)
				local o = get_origin()
				if not o then return end
				local cx, cz = pos.x - o.x, o.z - pos.z
				local lv = seat_y[pos.y - o.y]
				if not lv or cx < 0 or cz < 0 or cx >= D.width or cz >= D.depth then return end
				local kind = node.name == n("desk") and "desk" or "couch"
				if keep[lv .. ":" .. cx .. ":" .. cz] ~= kind then core.remove_node(pos) end
			end,
		})
	end

	-- handrails for a two-flight switchback: on the edge of each flight that faces the other flight
	-- pos(l, c) -> cx, cz; flights a and b are bands of c; rise j = 1..3 per flight
	function F.switchback_rails(s, pos, setc, getc, C, y0)
		local a_up = s.a[2] < s.b[1]
		local ae = a_up and s.a[2] or s.a[1]
		local be = a_up and s.b[1] or s.b[2]
		local function cross_dir(sign)
			if s.axis == "x" then return F.p2(0, sign) end
			return F.p2(sign, 0)
		end
		local pa, pb = cross_dir(a_up and 1 or -1), cross_dir(a_up and -1 or 1)
		for j = 1, 3 do
			local cx, cz = pos(j, ae)
			if getc(cx, y0 + j + 1, cz) == C.air then setc(cx, y0 + j + 1, cz, C.handrail, pa) end
			cx, cz = pos(4 - j, be)
			if j < 3 and getc(cx, y0 + 4 + j, cz) == C.air then setc(cx, y0 + 4 + j, cz, C.handrail, pb) end
		end
	end

	return F
end
