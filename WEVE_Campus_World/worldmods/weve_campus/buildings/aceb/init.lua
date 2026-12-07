-- Amit Chakma Engineering Building (Western University, London ON) for Luanti.
-- Floor layouts come from aceb_data.lua, generated from the Facilities Management
-- plans SEB-01..06 (the ACEB part of the Spencer Engineering complex).

-- Loaded either as its own mod, or by the weve_campus mod, which sets weve_host while it loads this file
-- to say where the files are and what to call the nodes, settings and stored values.
local HOST = rawget(_G, "weve_host")
local MOD = HOST and HOST.name or core.get_current_modname()        -- used in logs and form names
local MP = HOST and HOST.path or core.get_modpath(MOD)
local PREFIX = HOST and HOST.prefix or MOD .. ":"                    -- node names
local SET = HOST and HOST.settings or MOD .. "."                     -- setting names
local D = dofile(MP .. "/aceb_data.lua")
local weve = dofile(MP .. "/weve.lua")
local storage = HOST and HOST.storage or core.get_mod_storage()
local default_mod = core.get_modpath("default") ~= nil

local STOREY = 6
local MARGIN = 14
local NL = #D.levels
local FRONT = {cx = 24, cz = -9}   -- arrival spot: north side, by the cantilevered west end

local function n(name) return PREFIX .. name end
local function tex(name) return "aceb_" .. name .. ".png" end

----------------------------------------------------------------------------
-- Nodes
----------------------------------------------------------------------------
local stone_sounds = default_mod and default.node_sound_stone_defaults() or nil
local glass_sounds = default_mod and default.node_sound_glass_defaults() or nil
local metal_sounds = default_mod and default.node_sound_metal_defaults and default.node_sound_metal_defaults() or stone_sounds
local F = dofile(MP .. "/weve_furniture.lua")(PREFIX, {
	wood = default_mod and default.node_sound_wood_defaults() or nil, metal = metal_sounds})
-- generic interior decor and stairwell signs from the walkthrough (WEVE-110)
local DEC = dofile(MP .. "/weve_decor.lua")(PREFIX, {
	wood = default_mod and default.node_sound_wood_defaults() or nil, metal = metal_sounds})
DEC.register_stair_signs(D.stairs, NL)
do  -- room-number signs (WEVE-9), read from the room labels on the Facilities plans by tools/room_signs_ocr.py
	local f = io.open(MP .. "/aceb_room_signs.lua", "r")
	if f then f:close(); D.room_signs = dofile(MP .. "/aceb_room_signs.lua") end
end
DEC.register_room_signs(D.room_signs)
-- every room gets a doorway, so the whole building can be walked
do
	local opened, filled = F.open_rooms(D)
	core.log("action", ("[%s] plan: opened %d doorways, filled %d wall cavities"):format(MOD, opened, filled))
end

local function reg(name, def)
	def.groups = def.groups or {cracky = 3}
	def.is_ground_content = false
	def.sounds = def.sounds or stone_sounds
	core.register_node(n(name), def)
end

reg("precast",  {description = "ACEB Precast Stone", tiles = {tex("precast")}})
reg("panel",    {description = "ACEB Dark Metal Panel", tiles = {tex("panel")}, sounds = metal_sounds})
reg("copper",   {description = "ACEB Copper Band", tiles = {tex("copper")}, sounds = metal_sounds})
reg("soffit",   {description = "ACEB Cantilever Soffit", tiles = {tex("terrazzo"), tex("soffit"), tex("soffit")}})
reg("concrete", {description = "ACEB Concrete", tiles = {tex("concrete")}})
reg("drywall",  {description = "ACEB Interior Wall", tiles = {tex("drywall")}, groups = {cracky = 3, oddly_breakable_by_hand = 2}})
reg("metal",    {description = "ACEB Penthouse Cladding", tiles = {tex("metal")}, sounds = metal_sounds})
reg("paving",   {description = "ACEB Paving", tiles = {tex("paving")}})
reg("ahu",      {description = "ACEB Rooftop Equipment", tiles = {tex("ahu")}, sounds = metal_sounds})
reg("floor",    {description = "ACEB Floor Slab", tiles = {tex("terrazzo"), tex("ceiling"), tex("concrete")}})
-- floor finishes seen on the walkthrough (WEVE-110): polished concrete on the ground floor (video 7:57-9:27),
-- mottled grey sheet vinyl on floors 2-4 (9:50-17:03)
reg("floor_concrete", {description = "ACEB Polished Concrete Floor", tiles = {tex("floor_concrete"), tex("ceiling"), tex("concrete")}})
reg("floor_vinyl",    {description = "ACEB Vinyl Floor", tiles = {tex("floor_vinyl"), tex("ceiling"), tex("concrete")}})
reg("roof",     {description = "ACEB Roof", tiles = {tex("roof"), tex("ceiling"), tex("concrete")}})
reg("grass",    {description = "ACEB Lawn", tiles = {tex("grass"), tex("dirt"), tex("dirt")}, groups = {crumbly = 3}})
reg("dirt",     {description = "ACEB Dirt", tiles = {tex("dirt")}, groups = {crumbly = 3}})

local function glass(name, desc, t)
	reg(name, {
		description = desc, drawtype = "glasslike", tiles = {tex(t)},
		use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true, sounds = glass_sounds,
	})
end
glass("window_stone", "ACEB Window (ground floor)", "window_stone")
glass("window_dark", "ACEB Window", "window_dark")
glass("curtain", "ACEB Curtain Wall Glass", "curtain")
glass("skylight", "ACEB Skylight", "skylight")

reg("louvre", {
	description = "ACEB Equipment Screen", drawtype = "glasslike", tiles = {tex("louvre")},
	use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true, sounds = metal_sounds,
})

reg("lamp", {
	description = "ACEB Ceiling Light", drawtype = "nodebox", tiles = {tex("light")},
	paramtype = "light", light_source = 13, sunlight_propagates = true, walkable = false,
	node_box = {type = "fixed", fixed = {-0.45, 0.4375, -0.45, 0.45, 0.5, 0.45}},
})

reg("stair", {
	description = "ACEB Stair", drawtype = "nodebox", tiles = {tex("stair_tread"), tex("concrete"), tex("concrete")},
	paramtype = "light", paramtype2 = "facedir",
	node_box = {type = "fixed", fixed = {{-0.5, -0.5, -0.5, 0.5, 0, 0.5}, {-0.5, 0, 0, 0.5, 0.5, 0.5}}},
})
reg("step", {
	description = "ACEB Half Step", drawtype = "nodebox", tiles = {tex("stair_tread"), tex("concrete"), tex("concrete")},
	paramtype = "light",
	node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}},
})

reg("solar", {
	description = "ACEB Solar Panel", drawtype = "nodebox", tiles = {tex("solar"), tex("metal"), tex("metal")},
	paramtype = "light", sounds = metal_sounds,
	node_box = {type = "fixed", fixed = {{-0.5, -0.1, -0.5, 0.5, 0.05, 0.5}, {-0.05, -0.5, -0.05, 0.05, -0.1, 0.05}}},
})

reg("rail", {
	description = "ACEB Guard Rail", drawtype = "nodebox", tiles = {tex("rail")},
	use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true,
	groups = {cracky = 3, aceb_rail = 1}, sounds = metal_sounds,
	connects_to = {"group:aceb_rail", "group:cracky"},
	node_box = {
		type = "connected",
		fixed = {-0.06, -0.5, -0.06, 0.06, 0.5, 0.06},
		connect_front = {-0.04, 0.38, -0.5, 0.04, 0.5, 0},
		connect_back  = {-0.04, 0.38, 0, 0.04, 0.5, 0.5},
		connect_left  = {-0.5, 0.38, -0.04, 0, 0.5, 0.04},
		connect_right = {0, 0.38, -0.04, 0.5, 0.5, 0.04},
	},
	collision_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 1, 0.5}},
})

-- Glass doors: right-click opens/closes the whole leaf.
local function toggle_door(pos)
	local node = core.get_node(pos)
	local to = node.name == n("door") and n("door_open") or n("door")
	local p = vector.new(pos)
	while core.get_node(vector.offset(p, 0, -1, 0)).name == node.name do p.y = p.y - 1 end
	while core.get_node(p).name == node.name do
		core.swap_node(p, {name = to, param2 = core.get_node(p).param2})
		p.y = p.y + 1
	end
end
for _, open in ipairs({false, true}) do
	reg(open and "door_open" or "door", {
		description = "ACEB Glass Door", drawtype = "nodebox", tiles = {tex("door")},
		use_texture_alpha = "blend", paramtype = "light", paramtype2 = "facedir", sunlight_propagates = true,
		walkable = not open, sounds = glass_sounds, drop = n("door"),
		groups = open and {cracky = 3, not_in_creative_inventory = 1} or {cracky = 3},
		node_box = {type = "fixed", fixed = open and {-0.5, -0.5, -0.5, -0.4, 0.5, 0.5}
		                                       or {-0.5, -0.5, -0.06, 0.5, 0.5, 0.06}},
		on_rightclick = function(pos) toggle_door(pos) end,
	})
end

-- Elevators: right-click the doors, pick a floor.
local elevator_ctx = {}
local FORM = MOD .. ":elevator"
local function show_elevator(pos, player)
	local meta = core.get_meta(pos)
	local floors = core.deserialize(meta:get_string("aceb_floors")) or {}
	if #floors == 0 then return end
	local name = player:get_player_name()
	elevator_ctx[name] = floors
	local fs = {("formspec_version[4]size[6,%.2f]label[0.5,0.6;%s]"):format(1.4 + #floors * 0.9,
		core.formspec_escape(meta:get_string("aceb_name") .. " - choose a floor"))}
	for i = #floors, 1, -1 do
		fs[#fs + 1] = ("button_exit[0.5,%.2f;5,0.8;floor_%d;%s]"):format(1.1 + (#floors - i) * 0.9, i,
			core.formspec_escape(floors[i].label))
	end
	core.show_formspec(name, FORM, table.concat(fs))
end
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORM then return end
	local floors = elevator_ctx[player:get_player_name()]
	if not floors then return true end
	for i, f in ipairs(floors) do
		if fields["floor_" .. i] then
			player:set_pos(f.pos)
			core.chat_send_player(player:get_player_name(), "Elevator: " .. f.label)
		end
	end
	return true
end)
core.register_on_leaveplayer(function(player) elevator_ctx[player:get_player_name()] = nil end)
for _, part in ipairs({"elevator", "elevator_top"}) do
	reg(part, {
		description = "ACEB Elevator Door", tiles = {tex(part)}, sounds = metal_sounds,
		groups = part == "elevator" and {cracky = 3} or {cracky = 3, not_in_creative_inventory = 1},
		on_rightclick = function(pos, _, player) show_elevator(pos, player) end,
	})
end

----------------------------------------------------------------------------
-- Plan helpers
----------------------------------------------------------------------------
-- Public-only build (Task 1 scope, NFR-04): leave out the basement electrical rooms and the rooftop penthouse with its equipment yard.
local PUBLIC_ONLY = core.settings:get_bool(SET .. "public_only", true)
local function excluded(lv) return PUBLIC_ONLY and (lv == 1 or lv == NL) end
local TOP = NL
while excluded(TOP) do TOP = TOP - 1 end       -- highest level that is built
local function first_from(lv) while excluded(lv) do lv = lv + 1 end return lv end

local function cell(lv, cx, cz)
	if excluded(lv) then return " " end
	local level = D.levels[lv]
	if not level then return " " end
	local row = level.rows[cz + 1]
	if not row then return " " end
	local c = row:sub(cx + 1, cx + 1)
	return c == "" and " " or c
end
local function level_base(lv) return (lv - 2) * STOREY end

-- every column the building occupies on any level (plus a one-block skin), for WEVE campus ownership
local FOOT = {}
for lv = 1, NL do
	for cz, row in ipairs(D.levels[lv].rows) do
		for cx = 1, #row do
			if row:sub(cx, cx) ~= " " then
				for dz = -1, 1 do for dx = -1, 1 do FOOT[(cz - 1 + dz) * 4096 + (cx - 1 + dx)] = true end end
			end
		end
	end
end
local function covers(o, x, z) return FOOT[(o.z - z) * 4096 + (x - o.x)] == true end
local function in_rect(r, cx, cz) return cx >= r[1] and cx <= r[3] and cz >= r[2] and cz <= r[4] end

----------------------------------------------------------------------------
-- Points of interest (WEVE-112) and the "you are here" HUD (WEVE-111)
----------------------------------------------------------------------------
local function get_origin() return core.deserialize(storage:get_string("origin")) end
-- build revision: a world whose ACEB was built by an older revision rebuilds it once on the next start, so the
-- shipped world picks up changes to the building (WEVE-110: walkthrough floor finishes and stair treads)
local BUILD_REV = "10"
local POIS = dofile(MP .. "/weve_poi.lua")({
	id = "aceb", title = "Amit Chakma Engineering Building", MOD = MOD, PREFIX = PREFIX, MP = MP, D = D,
	cell = cell, level_base = level_base, storage = storage, get_origin = get_origin, sounds = metal_sounds,
})
local hud_locate, hud_outside = weve.make_locator({
	title = "Amit Chakma Engineering Building", D = D, cell = cell, storey = STOREY, go = "aceb_go", get_origin = get_origin,
	pois = POIS.placed, poi_title = function(id) local p = POIS.get(id); return p and p.title end,
})
-- no chairs in hallways (WEVE-108): clear any hallway desk a world kept from an older build
F.register_seat_cleanup(D, level_base, get_origin)

----------------------------------------------------------------------------
-- Builder
----------------------------------------------------------------------------
local NODES = {"precast", "panel", "copper", "soffit", "concrete", "drywall", "metal", "paving", "ahu", "floor",
               "roof", "grass", "dirt", "window_stone", "window_dark", "curtain", "skylight", "louvre", "lamp",
               "stair", "step", "solar", "rail", "door", "elevator", "elevator_top", "floor_concrete", "floor_vinyl"}
local function cids()
	local C = {air = core.CONTENT_AIR}
	for _, k in ipairs(NODES) do C[k] = core.get_content_id(n(k)) end
	if default_mod then
		C.grass = core.get_content_id("default:dirt_with_grass")
		C.dirt = core.get_content_id("default:dirt")
	end
	DEC.cids(C)
	return F.cids(C)
end

local WALLISH = {S = true, W = true, K = true, V = true, G = true, D = true, M = true, L = true, C = true}

local function do_build(origin, minp, maxp)
	local t0 = core.get_us_time()
	local C = cids()
	local vm = core.get_voxel_manip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local p2d = vm:get_param2_data()
	local ox, oy, oz = origin.x, origin.y, origin.z

	-- cell coords: cx east, cz south (plan rows); ry relative to grade
	local function setc(cx, ry, cz, cid, param2)
		local vi = area:index(ox + cx, oy + ry, oz - cz)
		data[vi] = cid
		p2d[vi] = param2 or 0
	end
	local function getc(cx, ry, cz) return data[area:index(ox + cx, oy + ry, oz - cz)] end
	local function door_p2(lv, cx, cz)
		return (WALLISH[cell(lv, cx - 1, cz)] or WALLISH[cell(lv, cx + 1, cz)]) and 0 or 1
	end

	-- 1. site (columns that belong to another WEVE building are left alone)
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			if not weve.owned_by_other("aceb", x, z) then
				for y = oy - 8, maxp.y do
					local vi = area:index(x, y, z)
					data[vi] = y < oy and C.dirt or (y == oy and C.grass or C.air)
					p2d[vi] = 0
				end
			end
		end
	end

	-- floor finish by level (WEVE-110): polished concrete on the ground floor, vinyl above
	local FLOOR = setmetatable({[2] = C.floor_concrete}, {__index = function() return C.floor_vinyl end})

	-- 2. every level
	local SLAB = {[3] = C.panel, [4] = C.copper, [5] = C.panel}
	for lv = 1, NL do
		local base = level_base(lv)
		for cz = 0, D.depth - 1 do
			for cx = 0, D.width - 1 do
				local c = cell(lv, cx, cz)
				if c ~= " " then
					local wall = WALLISH[c]
					local slab
					if lv == 1 or lv == NL then slab = C.concrete
					elseif wall and c ~= "D" then slab = lv == 2 and C.precast or SLAB[lv]
					elseif lv >= 3 and cell(lv - 1, cx, cz) == " " then slab = C.soffit
					else slab = FLOOR[lv] end
					setc(cx, base, cz, slab)
					local dp2 = c == "D" and door_p2(lv, cx, cz) or 0
					for h = 1, STOREY - 1 do
						local v = C.air
						if c == "#" then v = C.drywall
						elseif c == "S" then v = C.precast
						elseif c == "W" then v = h <= 4 and C.window_stone or C.precast
						elseif c == "K" then v = C.panel
						elseif c == "V" then v = h <= 4 and C.window_dark or C.panel
						elseif c == "G" then v = C.curtain
						elseif c == "D" then v = h <= 2 and C.door or C.curtain
						elseif c == "M" then v = C.metal
						elseif c == "C" then v = C.concrete
						elseif c == "L" then v = h <= 4 and C.louvre or C.air
						end
						setc(cx, base + h, cz, v, dp2)
					end
					-- roof or parapet where nothing is built above
					if c ~= "L" and c ~= "," and cell(lv + 1, cx, cz) == " " then
						local top = base + STOREY
						if lv == 1 then
							setc(cx, top, cz, c == "C" and C.concrete or C.paving)
						elseif c == "." or c == "#" then
							local sky = false
							for _, r in ipairs(D.skylights) do sky = sky or in_rect(r, cx, cz) end
							setc(cx, top, cz, sky and C.skylight or C.roof)
						elseif lv == 2 then
							if c == "G" or c == "D" then setc(cx, top, cz, C.panel)
							else setc(cx, top, cz, C.precast); setc(cx, top + 1, cz, C.precast) end
						elseif c == "M" then
							setc(cx, top, cz, C.metal)
						else
							setc(cx, top, cz, C.copper)
							setc(cx, top + 1, cz, C.panel)
						end
					end
				end
			end
		end
	end

	-- 3. ceiling lights
	for lv = 1, NL do
		local base = level_base(lv)
		for cz = 2, D.depth - 1, 4 do
			for cx = 2, D.width - 1, 4 do
				if cell(lv, cx, cz) == "." and getc(cx, base + STOREY, cz) ~= C.air
						and getc(cx, base + STOREY, cz) ~= C.skylight then
					setc(cx, base + STOREY - 1, cz, C.lamp)
				end
			end
		end
	end

	-- 4. open-to-below voids, with guard rails
	for k, rects in pairs(D.holes) do
		local lv = k + 1
		local base = level_base(lv)
		for _, r in ipairs((excluded(lv) or excluded(lv - 1)) and {} or rects) do
			for cz = r[2] - 1, r[4] + 1 do
				for cx = r[1] - 1, r[3] + 1 do
					if in_rect(r, cx, cz) then
						if cell(lv, cx, cz) ~= "#" then
							setc(cx, base, cz, C.air)
							if getc(cx, base - 1, cz) == C.lamp then setc(cx, base - 1, cz, C.air) end
						end
					elseif cell(lv, cx, cz) == "." and getc(cx, base, cz) ~= C.air then
						local inside_other = false
						for _, o in ipairs(rects) do inside_other = inside_other or in_rect(o, cx, cz) end
						if not inside_other then setc(cx, base + 1, cz, C.rail) end
					end
				end
			end
		end
	end

	-- 5. elevators
	local elevator_doors = {}
	for _, e in ipairs(D.elevators) do
		local floors, mine = {}, {}
		for lv = first_from(e.lo + 1), math.min(e.hi + 1, TOP) do
			local base = level_base(lv)
			for cz = e.z0, e.z1 do
				for cx = e.x0, e.x1 do
					for h = 0, STOREY - 1 do setc(cx, base + h, cz, C.shaft) end
				end
			end
			local dx, dz = e.door[1], e.door[2]
			local fx, fz = dx + e.dir[1], dz + e.dir[2]
			setc(dx, base, dz, FLOOR[lv])
			setc(dx, base + 1, dz, C.elevator)
			setc(dx, base + 2, dz, C.elevator_top)
			for h = 3, STOREY - 1 do setc(dx, base + h, dz, C.drywall) end
			setc(fx, base, fz, lv == NL and C.concrete or FLOOR[lv])
			for h = 1, 3 do setc(fx, base + h, fz, C.air) end
			floors[#floors + 1] = {label = D.levels[lv].name, pos = {x = ox + fx, y = oy + base + 1, z = oz - fz}}
			mine[#mine + 1] = {x = ox + dx, y = oy + base + 1, z = oz - dz}
			mine[#mine + 1] = {x = ox + dx, y = oy + base + 2, z = oz - dz}
		end
		for _, p in ipairs(mine) do elevator_doors[#elevator_doors + 1] = {pos = p, floors = floors, name = e.name} end
	end

	-- 6. switchback stairs
	for _, s in ipairs(D.stairs) do
		local L = (s.axis == "z") and (s.z1 - s.z0 + 1) or (s.x1 - s.x0 + 1)
		local sgn = s.start == "max" and -1 or 1          -- direction of travel along the axis, in cells
		local fwd = (s.axis == "z") and {x = 0, y = 0, z = -sgn} or {x = sgn, y = 0, z = 0}
		local pf = core.dir_to_facedir(fwd)
		local pb = core.dir_to_facedir({x = -fwd.x, y = 0, z = -fwd.z})
		local cmin, cmax = math.min(s.a[1], s.b[1]), math.max(s.a[2], s.b[2])
		local function pos(l, c)
			if s.axis == "z" then return c, (sgn < 0 and s.z1 - l or s.z0 + l) end
			return (sgn < 0 and s.x1 - l or s.x0 + l), c
		end
		local lo, hi = first_from(s.lo + 1), math.min(s.hi + 1, TOP)
		for lv = lo, (lo < hi) and hi or lo - 1 do
			local y0 = level_base(lv)
			for l = 0, L - 1 do
				for c = cmin, cmax do
					local cx, cz = pos(l, c)
					for h = 1, STOREY - 1 do setc(cx, y0 + h, cz, C.air) end
					if lv == lo then setc(cx, y0, cz, C.concrete) end
				end
			end
			if cell(lv, s.door[1][1], s.door[1][2]) ~= " " then
				for _, d in ipairs(s.door) do
					setc(d[1], y0, d[2], lv == NL and C.concrete or FLOOR[lv])
					for h = 1, 3 do setc(d[1], y0 + h, d[2], C.air) end
				end
			end
			if lv < hi then
				for j = 1, 3 do
					for c = s.a[1], s.a[2] do
						local cx, cz = pos(j, c)
						for y = y0 + 1, y0 + j - 1 do setc(cx, y, cz, C.concrete) end
						setc(cx, y0 + j, cz, C.stair, pf)
					end
					for c = s.b[1], s.b[2] do
						local cx, cz = pos(4 - j, c)
						setc(cx, y0 + 3 + j, cz, C.stair, pb)
					end
				end
				-- open the slab over the upper flight and over the landing edge it starts from: the landing has
				-- only two blocks of head room, too little to step up onto the flight under a closed slab
				for l = 2, 4 do
					for c = s.b[1], s.b[2] do
						local cx, cz = pos(l, c)
						setc(cx, y0 + STOREY, cz, C.air)
					end
				end
				F.switchback_rails(s, pos, setc, getc, C, y0)
				for l = 4, L - 1 do
					for c = cmin, cmax do
						local cx, cz = pos(l, c)
						for y = y0 + 1, y0 + 3 do setc(cx, y, cz, C.concrete) end
					end
				end
			else
				for l = 1, 3 do
					for c = cmin, cmax do
						if not (c >= s.b[1] and c <= s.b[2]) then local cx, cz = pos(l, c); setc(cx, y0 + 1, cz, C.rail) end
					end
				end
				for c = s.b[1], s.b[2] do local cx, cz = pos(4, c); setc(cx, y0 + 1, cz, C.rail) end
			end
		end
		-- head room over the half landings (Sprint 1 fix): each landing is a one-block slab, and the floor slab
		-- and landing fill above it are left open, so the stairwell is open from one landing to the next as in
		-- the real building. Before, a solid block sat two blocks above every landing.
		for lv = lo + 1, (lo < hi) and hi or lo do
			local y0 = level_base(lv)
			for l = 4, L - 1 do
				for c = cmin, cmax do
					local cx, cz = pos(l, c)
					setc(cx, y0, cz, C.air)
					if lv < hi then
						setc(cx, y0 + 1, cz, C.air)
						setc(cx, y0 + 2, cz, C.air)
					elseif getc(cx, y0 + 1, cz) == C.rail then
						setc(cx, y0 + 1, cz, C.air)   -- the rows of rails at l = 1..3 now guard the open well
					end
				end
			end
		end
		-- a ceiling light over every half landing and floor landing: the stairwell is cleared of the plan's
		-- lights, and without these it is pitch dark above the ground floor
		local cmid = math.floor((cmin + cmax) / 2)
		for lv = lo, hi do
			for _, l in ipairs({L - 2, 0}) do
				local cx, cz = pos(l, cmid)
				local y0 = level_base(lv)
				for y = y0 + 4, y0 + 15 do
					if getc(cx, y, cz) ~= C.air then
						if y > y0 + 4 and getc(cx, y - 1, cz) == C.air then setc(cx, y - 1, cz, C.lamp) end
						break
					end
				end
			end
		end
	end

	-- 7. long straight flights (ST.B feature stair, ST.F), half a block per cell where the run allows
	for _, f in ipairs(D.straight) do
		if not excluded(f.level + 1) and not excluded(f.level + 2) then
		local y0 = level_base(f.level + 1)
		local p2 = core.dir_to_facedir({x = f.dx, y = 0, z = -f.dz})
		for w = 0, f.w - 1 do
			local bx, bz = f.x + (f.dx == 0 and w or 0), f.z + (f.dz == 0 and w or 0)
			for i = 1, f.run do
				local cx, cz = bx + f.dx * (i - 1), bz + f.dz * (i - 1)
				local hh = math.floor(i * 2 * STOREY / f.run + 0.5)       -- height in half blocks
				local full = math.floor(hh / 2)
				for y = y0 + 1, y0 + full do setc(cx, y, cz, C.concrete) end
				if hh % 2 == 1 then setc(cx, y0 + full + 1, cz, C.step)
				elseif full >= 1 then setc(cx, y0 + full, cz, C.stair, p2) end
				local top = y0 + full + 1 + hh % 2
				for y = top, math.min(top + 2, y0 + STOREY + 3) do setc(cx, y, cz, C.air) end
				if w == 0 or w == f.w - 1 then
					local out = (w == 0) and -1 or 1
					local p = f.dx ~= 0 and F.p2(0, out) or F.p2(out, 0)
					setc(cx, top, cz, C.handrail, p)
				end
			end
			local tx, tz = bx + f.dx * f.run, bz + f.dz * f.run
			for y = y0 + STOREY + 1, y0 + STOREY + 3 do setc(tx, y, tz, C.air) end
		end
		end -- built levels
	end

	-- 8. penthouse doors, rooftop equipment, solar array
	local pb = level_base(NL)
	for _, d in ipairs(PUBLIC_ONLY and {} or D.penthouse_doors) do
		local p = door_p2(NL, d[1], d[2])
		setc(d[1], pb + 1, d[2], C.door, p)
		setc(d[1], pb + 2, d[2], C.door, p)
	end
	for _, r in ipairs(PUBLIC_ONLY and {} or D.equipment) do
		for cz = r[2], r[4] do
			for cx = r[1], r[3] do
				for y = pb + 1, pb + 3 do setc(cx, y, cz, C.ahu) end
			end
		end
	end
	do
		local r = D.pv
		local roof = level_base(NL - 1) + STOREY
		for cz = r[2], r[4] do
			if (cz - r[2]) % 3 ~= 2 then
				for cx = r[1], r[3] do
					if getc(cx, roof, cz) == C.roof and getc(cx, roof + 1, cz) == C.air then
						setc(cx, roof + 1, cz, C.solar)
					end
				end
			end
		end
	end

	-- 9. walks: a paved plaza on the north side by the west end, and a strip round the building
	for cz = FRONT.cz - 3, -1 do
		for cx = 0, 48 do setc(cx, 0, cz, C.paving) end
	end
	for cz = -1, 12 do
		for cx = 2, 9 do if getc(cx, 1, cz) == C.air then setc(cx, 0, cz, C.paving) end end
	end
	for cz = -2, D.depth + 1 do
		for cx = -2, D.width + 1 do
			if cell(2, cx, cz) == " " and getc(cx, 0, cz) == C.grass then
				local near = false
				for dz = -2, 2 do for dx = -2, 2 do near = near or cell(2, cx + dx, cz + dz) ~= " " end end
				if near then setc(cx, 0, cz, C.paving) end
			end
		end
	end

	-- 10. classroom desks, corridor couches, washroom signs
	F.place(D.furniture, setc, getc, C, level_base, function(lv) return not excluded(lv) end)

	-- decor (WEVE-110): light styles, study counters, notice boards, fountains, bins, lockers, washroom stalls
	-- and sinks, stair signs; generic stand-ins placed by rule, so positions are approximate
	local floors = {}
	for _, c in ipairs({C.floor_concrete, C.floor_vinyl, C.floor}) do floors[c] = true end
	local dc = DEC.decorate({
		D = D, NL = NL, STOREY = STOREY, cell = cell, level_base = level_base, setc = setc, getc = getc, C = C,
		built = function(lv) return not excluded(lv) end, floors = floors, windowish = {G = true, W = true, V = true},
		style = function(lv) return {lights = "strip", counters = lv >= 3} end,
	})
	local parts = {}
	for k, v in pairs(dc) do parts[#parts + 1] = k .. "=" .. v end
	table.sort(parts)
	core.log("action", "[" .. MOD .. "] decor: " .. table.concat(parts, " "))

	vm:set_data(data)
	vm:set_param2_data(p2d)
	vm:write_to_map(true)

	for _, d in ipairs(elevator_doors) do
		local meta = core.get_meta(d.pos)
		meta:set_string("aceb_floors", core.serialize(d.floors))
		meta:set_string("aceb_name", d.name)
		meta:set_string("infotext", "Elevator " .. d.name .. " (right-click)")
	end

	local front_pos = {x = ox + FRONT.cx, y = oy + 1, z = oz - FRONT.cz}
	storage:set_string("origin", core.serialize(origin))
	storage:set_string("front", core.serialize(front_pos))
	POIS.place_all(true)   -- the build cleared the site: stand the information points up again
	core.log("action", ("[%s] built at %s in %.1f s"):format(MOD, core.pos_to_string(origin),
		(core.get_us_time() - t0) / 1e6))
	return front_pos
end

local building = false
local function build_at(origin, on_done)
	if building then return false, "A build is already running." end
	building = true
	local minp = {x = origin.x - MARGIN, y = origin.y - 10, z = origin.z - (D.depth - 1) - MARGIN}
	local maxp = {x = origin.x + D.width - 1 + MARGIN, y = origin.y + 44, z = origin.z + MARGIN}
	weve.enqueue(function(done)
	core.emerge_area(minp, maxp, function(_, _, remaining)
		if remaining > 0 then return end
		local ok, res = pcall(do_build, origin, minp, maxp)
		building = false
		done()
		if ok and core.settings:get_bool(SET .. "debug_render", false) then
			local levels = {}
			for lv = 1, NL do levels[lv] = level_base(lv) end
			local sections = {}
			for _, s in ipairs(D.stairs) do
				for _, half in ipairs({"a", "b"}) do
					local c = s[half][1]
					if s.axis == "z" then
						sections[#sections + 1] = {name = s.name .. "_" .. half, axis = "x", at = origin.x + c,
							from = origin.z - s.z1 - 3, to = origin.z - s.z0 + 3}
					else
						sections[#sections + 1] = {name = s.name .. "_" .. half, axis = "z", at = origin.z - c,
							from = origin.x + s.x0 - 3, to = origin.x + s.x1 + 3}
					end
				end
			end
			for _, f in ipairs(D.straight) do
				if f.dx ~= 0 then
					sections[#sections + 1] = {name = f.name, axis = "z", at = origin.z - f.z,
						from = origin.x + f.x - 3, to = origin.x + f.x + f.run + 3}
				else
					sections[#sections + 1] = {name = f.name, axis = "x", at = origin.x + f.x,
						from = origin.z - f.z - 3, to = origin.z - f.z + f.run + 3}
				end
			end
			dofile(MP .. "/debug_render.lua")(minp, maxp, origin, levels, sections, PREFIX)
		end
		if not ok then core.log("error", "[" .. MOD .. "] build failed: " .. tostring(res)) end
		if on_done then on_done(ok, res) end
	end)
	end)
	return true
end

-- Place the building so the given position is the arrival spot on the north plaza.
local function origin_for(pos)
	return {
		x = math.floor(pos.x + 0.5) - FRONT.cx,
		y = math.floor(pos.y + 0.5) - 1,
		z = math.floor(pos.z + 0.5) + FRONT.cz,
	}
end

local function face_building(p)
	p:set_look_horizontal(math.pi)       -- face south, towards the north facade
	p:set_look_vertical(-0.15)
end

-- fixed_origin: build there and leave the player where they are (another WEVE building is next door)
local function build_for_player(name, fixed_origin)
	local player = core.get_player_by_name(name)
	if not player then return false, "Player not found." end
	local origin = fixed_origin or origin_for(player:get_pos())
	weve.claims.aceb = origin
	core.chat_send_player(name, "Building the Amit Chakma Engineering Building... (this takes a few seconds)")
	return build_at(origin, function(ok, res)
		if not ok then
			core.chat_send_player(name, "Build failed, see debug.txt: " .. tostring(res))
			return
		end
		storage:set_string("built", "1")
		storage:set_string("build_rev", BUILD_REV)
		local p = core.get_player_by_name(name)
		if p and not fixed_origin then
			p:set_pos(res); face_building(p)
			core.chat_send_player(name, "Done. The west entrance is under the glass cantilever to your right. /aceb_tp brings you back here.")
		else
			core.chat_send_player(name, "The Amit Chakma Engineering Building is ready next door. Use /weve or /aceb_tp to go there.")
		end
	end)
end

core.register_chatcommand("aceb_build", {
	description = "Build the Amit Chakma Engineering Building next to you",
	privs = {server = true},
	func = function(name)
		local ok, err = build_for_player(name, weve.auto_origin("aceb"))
		if not ok then return false, err end
		return true
	end,
})

local function teleport_front(name)
	local front = core.deserialize(storage:get_string("front"))
	local p = core.get_player_by_name(name)
	if not front or not p then return false, "The Amit Chakma Engineering Building has not been built in this world yet." end
	p:set_pos(front)
	face_building(p)
	return true, "Welcome to ACEB."
end

core.register_chatcommand("aceb_tp", {
	description = "Teleport to the front of the Amit Chakma Engineering Building",
	func = teleport_front,
})

weve.register({
	id = "aceb", title = "Amit Chakma Engineering Building (ACEB)", width = D.width,
	offset = {x = 0, z = 0}, covers = covers,
	get_origin = function() return core.deserialize(storage:get_string("origin")) end,
	tp = teleport_front,
	locate = hud_locate, outside = hud_outside,
})

core.register_on_joinplayer(function(player)
	if not core.settings:get_bool(SET .. "autobuild", true) then return end
	local name = player:get_player_name()
	if storage:get_string("built") == "1" then
		-- built by an older revision: rebuild once in place
		if storage:get_string("build_rev") ~= BUILD_REV and get_origin() then
			core.after(3, function()
				if storage:get_string("build_rev") == BUILD_REV or not core.get_player_by_name(name) then return end
				storage:set_string("build_rev", BUILD_REV)
				build_for_player(name, get_origin())
			end)
		end
		return
	end
	core.after(3, function()
		if storage:get_string("built") == "1" or not core.get_player_by_name(name) then return end
		storage:set_string("built", "1")
		build_for_player(name, weve.auto_origin("aceb"))
	end)
end)

local fixed = core.settings:get(SET .. "build_at")
if fixed and fixed ~= "" then
	local origin = core.string_to_pos(fixed)
	if origin then
		core.after(0, function()
			build_at(origin, function(ok, res)
				core.log("action", "[" .. MOD .. "] fixed build " .. (ok and "ok" or ("failed: " .. tostring(res))))
				if ok and core.settings:get_bool(SET .. "shutdown_after_build", false) then
					core.request_shutdown("aceb test build finished")
				end
			end)
		end)
	end
end
