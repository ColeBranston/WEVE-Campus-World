-- Spencer Engineering Building and Claudette MacKay-Lassonde Pavilion (Western University) for Luanti.
-- Floor layouts come from seb_data.lua, generated from the Facilities Management plans SEB-01..04 in the
-- same frame as the ACEB mod: with both mods enabled the two buildings join wall to wall through the
-- corridors shown on the plans, and TEB joins the Pavilion by the second-floor bridge TA.235.

-- Loaded either as its own mod, or by the weve_campus mod, which sets weve_host while it loads this file
-- to say where the files are and what to call the nodes, settings and stored values.
local HOST = rawget(_G, "weve_host")
local MOD = HOST and HOST.name or core.get_current_modname()        -- used in logs and form names
local MP = HOST and HOST.path or core.get_modpath(MOD)
local PREFIX = HOST and HOST.prefix or MOD .. ":"                    -- node names
local SET = HOST and HOST.settings or MOD .. "."                     -- setting names
local D = dofile(MP .. "/seb_data.lua")
local FIN = dofile(MP .. "/seb_finishes.lua")   -- per-area finishes and the main entrance (WEVE-110)
local weve = dofile(MP .. "/weve.lua")
local storage = HOST and HOST.storage or core.get_mod_storage()
local default_mod = core.get_modpath("default") ~= nil

local STOREY = 6
-- build revision: a world whose SEB was built by an older revision rebuilds it once on the next start, so the
-- shipped world picks up changes to the building (WEVE-110: walkthrough finishes and main entrance)
local BUILD_REV = "11"
local MARGIN = 12
local NL = #D.levels

local function n(name) return PREFIX .. name end
local function tex(name) return "seb_" .. name .. ".png" end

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
	local f = io.open(MP .. "/seb_room_signs.lua", "r")
	if f then f:close(); D.room_signs = dofile(MP .. "/seb_room_signs.lua") end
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

reg("stone",        {description = "SEB Limestone", tiles = {tex("stone")}})
reg("stone_smooth", {description = "SEB Dressed Limestone", tiles = {tex("stone_smooth")}})
reg("concrete",     {description = "SEB Concrete", tiles = {tex("concrete")}})
reg("drywall",      {description = "SEB Interior Wall", tiles = {tex("drywall")}, groups = {cracky = 3, oddly_breakable_by_hand = 2}})
reg("paving",       {description = "SEB Paving", tiles = {tex("paving")}})
reg("floor",        {description = "SEB Floor Slab", tiles = {tex("terrazzo"), tex("ceiling"), tex("concrete")}})
reg("roof",         {description = "SEB Roof", tiles = {tex("roof"), tex("ceiling"), tex("concrete")}})
reg("grass",        {description = "SEB Lawn", tiles = {tex("grass"), tex("dirt"), tex("dirt")}, groups = {crumbly = 3}})
reg("dirt",         {description = "SEB Dirt", tiles = {tex("dirt")}, groups = {crumbly = 3}})
-- per-area finishes seen on the walkthrough (WEVE-110); seb_finishes.lua says where each one goes
reg("floor_pavilion", {description = "SEB Pavilion Floor", tiles = {tex("floor_pavilion"), tex("ceiling"), tex("concrete")}})
reg("floor_tile",     {description = "SEB Tile Floor", tiles = {tex("floor_tile"), tex("ceiling"), tex("concrete")}})
reg("floor_vinyl",    {description = "SEB Vinyl Floor", tiles = {tex("floor_vinyl"), tex("ceiling"), tex("concrete")}})
reg("wall_pavilion",  {description = "SEB Pavilion Wall", tiles = {tex("wall_pavilion")}, groups = {cracky = 3, oddly_breakable_by_hand = 2}})
reg("wall_block",     {description = "SEB Block Wall", tiles = {tex("wall_block")}})
reg("window", {
	description = "SEB Window", drawtype = "glasslike", tiles = {tex("window")},
	use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true, sounds = glass_sounds,
})
reg("lamp", {
	description = "SEB Ceiling Light", drawtype = "nodebox", tiles = {tex("light")},
	paramtype = "light", light_source = 13, sunlight_propagates = true, walkable = false,
	node_box = {type = "fixed", fixed = {-0.45, 0.4375, -0.45, 0.45, 0.5, 0.45}},
})
reg("stair", {
	description = "SEB Stair", drawtype = "nodebox", tiles = {tex("terrazzo"), tex("concrete"), tex("concrete")},
	paramtype = "light", paramtype2 = "facedir",
	node_box = {type = "fixed", fixed = {{-0.5, -0.5, -0.5, 0.5, 0, 0.5}, {-0.5, 0, 0, 0.5, 0.5, 0.5}}},
})
reg("step", {
	description = "SEB Half Step", drawtype = "nodebox", tiles = {tex("terrazzo"), tex("concrete"), tex("concrete")},
	paramtype = "light", node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0, 0.5}},
})
reg("rail", {
	description = "SEB Guard Rail", drawtype = "nodebox", tiles = {tex("rail")},
	use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true,
	groups = {cracky = 3, seb_rail = 1}, sounds = metal_sounds,
	connects_to = {"group:seb_rail", "group:cracky"},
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

-- glass entrance doors: right-click opens/closes the whole leaf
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
		description = "SEB Glass Door", drawtype = "nodebox", tiles = {tex("door")},
		use_texture_alpha = "blend", paramtype = "light", paramtype2 = "facedir", sunlight_propagates = true,
		walkable = not open, sounds = glass_sounds, drop = n("door"),
		groups = open and {cracky = 3, not_in_creative_inventory = 1} or {cracky = 3},
		node_box = {type = "fixed", fixed = open and {-0.5, -0.5, -0.5, -0.4, 0.5, 0.5} or {-0.5, -0.5, -0.06, 0.5, 0.5, 0.06}},
		on_rightclick = function(pos) toggle_door(pos) end,
	})
end

-- main entrance: dark wood double doors, glazed above and panelled below (WEVE-110, video 3:52 / 4:27).
-- Each leaf is two nodes, bottom and top; right-click either to open or close the whole leaf.
local WOOD_SWAP = {}
for _, part in ipairs({"b", "t"}) do
	WOOD_SWAP[n("door_wood_" .. part)] = n("door_wood_" .. part .. "_open")
	WOOD_SWAP[n("door_wood_" .. part .. "_open")] = n("door_wood_" .. part)
end
local function toggle_wood_door(pos)
	local p = vector.new(pos)
	while WOOD_SWAP[core.get_node(vector.offset(p, 0, -1, 0)).name] do p.y = p.y - 1 end
	while WOOD_SWAP[core.get_node(p).name] do
		local node = core.get_node(p)
		core.swap_node(p, {name = WOOD_SWAP[node.name], param2 = node.param2})
		p.y = p.y + 1
	end
end
local wood_sounds = default_mod and default.node_sound_wood_defaults() or nil
for _, part in ipairs({"b", "t"}) do
	for _, open in ipairs({false, true}) do
		local t = tex("door_wood_" .. part)
		reg("door_wood_" .. part .. (open and "_open" or ""), {
			description = "SEB Wood Entrance Door", drawtype = "nodebox", tiles = {t},
			use_texture_alpha = "blend", paramtype = "light", paramtype2 = "facedir", sunlight_propagates = true,
			walkable = not open, sounds = wood_sounds, drop = n("door_wood_" .. part),
			groups = open and {choppy = 2, not_in_creative_inventory = 1} or {choppy = 2},
			node_box = {type = "fixed", fixed = open and {-0.5, -0.5, -0.5, -0.4, 0.5, 0.5} or {-0.5, -0.5, -0.06, 0.5, 0.5, 0.06}},
			on_rightclick = function(pos) toggle_wood_door(pos) end,
		})
	end
end

-- flat plates hung on the face of the block behind them (like TEB's lettering): the engraved stone over the main
-- entrance (3 x 2 tiles, video 4:19) and the freestanding SEB sign by the front walk (4 x 2 tiles, video 4:11)
local PLATE = {-0.5, -0.5, 0.4375, 0.5, 0.5, 0.5}
for c = 0, 2 do
	for r = 0, 1 do
		reg(("plaque_%d_%d"):format(c, r), {
			description = "SEB Engraved Stone", drawtype = "nodebox", tiles = {("seb_plaque_%d_%d.png"):format(c, r)},
			paramtype = "light", paramtype2 = "facedir", sunlight_propagates = true, walkable = false,
			groups = {cracky = 3, not_in_creative_inventory = 1},
			node_box = {type = "fixed", fixed = PLATE},
		})
	end
end
for c = 0, 3 do
	for r = 0, 1 do
		local t, back = ("seb_sign_%d_%d.png"):format(c, r), tex("sign_back")
		reg(("sign_%d_%d"):format(c, r), {
			description = "SEB Building Sign", drawtype = "nodebox",
			tiles = {back, back, back, back, back, t},     -- text on the open face, plain black behind
			paramtype = "light", paramtype2 = "facedir", sunlight_propagates = true,
			groups = {cracky = 3, not_in_creative_inventory = 1}, sounds = metal_sounds,
			node_box = {type = "fixed", fixed = PLATE},
		})
	end
end
reg("sign_post", {
	description = "SEB Sign Post", drawtype = "nodebox", tiles = {tex("sign_back")},
	paramtype = "light", sunlight_propagates = true, sounds = metal_sounds,
	groups = {cracky = 3, not_in_creative_inventory = 1},
	node_box = {type = "fixed", fixed = {-0.08, -0.5, -0.08, 0.08, 0.5, 0.08}},
})

-- elevators: right-click the doors, pick a floor
local elevator_ctx = {}
local FORM = MOD .. ":elevator"
local function show_elevator(pos, player)
	local meta = core.get_meta(pos)
	local floors = core.deserialize(meta:get_string("seb_floors")) or {}
	if #floors == 0 then return end
	local name = player:get_player_name()
	elevator_ctx[name] = floors
	local fs = {("formspec_version[4]size[6,%.2f]label[0.5,0.6;%s]"):format(1.4 + #floors * 0.9,
		core.formspec_escape(meta:get_string("seb_name") .. " - choose a floor"))}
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
		description = "SEB Elevator Door", tiles = {tex(part)}, sounds = metal_sounds,
		groups = part == "elevator" and {cracky = 3} or {cracky = 3, not_in_creative_inventory = 1},
		on_rightclick = function(pos, _, player) show_elevator(pos, player) end,
	})
end

----------------------------------------------------------------------------
-- Plan helpers
----------------------------------------------------------------------------
-- Public-only build (Task 1 scope, NFR-04): leave out the basement service floor.
local PUBLIC_ONLY = core.settings:get_bool(SET .. "public_only", true)
local function excluded(lv) return PUBLIC_ONLY and (lv == 1) end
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

----------------------------------------------------------------------------
-- Points of interest (WEVE-112) and the "you are here" HUD (WEVE-111)
----------------------------------------------------------------------------
local function get_origin() return core.deserialize(storage:get_string("origin")) end
local zone_at   -- defined with the finishes below; the HUD uses it to name the Pavilion
local POIS = dofile(MP .. "/weve_poi.lua")({
	id = "seb", title = "Spencer Engineering Building", MOD = MOD, PREFIX = PREFIX, MP = MP, D = D,
	cell = cell, level_base = level_base, storage = storage, get_origin = get_origin, sounds = metal_sounds,
})
local hud_locate, hud_outside = weve.make_locator({
	title = "Spencer Engineering Building", D = D, cell = cell, storey = STOREY, go = "seb_go", get_origin = get_origin,
	pois = POIS.placed, poi_title = function(id) local p = POIS.get(id); return p and p.title end,
	title_at = function(lv, cx, cz)
		local z = zone_at and zone_at(lv, cx, cz)
		if z and z.name == "pavilion" then return "Claudette MacKay-Lassonde Pavilion" end
	end,
})
-- no chairs in hallways (WEVE-108): clear any hallway desk a world kept from an older build
F.register_seat_cleanup(D, level_base, get_origin)

----------------------------------------------------------------------------
-- Builder
----------------------------------------------------------------------------
local NODES = {"stone", "stone_smooth", "concrete", "drywall", "paving", "floor", "roof", "grass", "dirt", "window",
               "lamp", "stair", "step", "rail", "door", "elevator", "elevator_top",
               "floor_pavilion", "floor_tile", "floor_vinyl", "wall_pavilion", "wall_block", "door_wood_b", "door_wood_t", "sign_post"}
local function cids()
	local C = {air = core.CONTENT_AIR}
	for _, k in ipairs(NODES) do C[k] = core.get_content_id(n(k)) end
	C.plaque, C.sign = {}, {}
	for c = 0, 2 do C.plaque[c] = {}; for r = 0, 1 do C.plaque[c][r] = core.get_content_id(n(("plaque_%d_%d"):format(c, r))) end end
	for c = 0, 3 do C.sign[c] = {}; for r = 0, 1 do C.sign[c][r] = core.get_content_id(n(("sign_%d_%d"):format(c, r))) end end
	if default_mod then
		C.grass = core.get_content_id("default:dirt_with_grass")
		C.dirt = core.get_content_id("default:dirt")
	end
	DEC.cids(C)
	return F.cids(C)
end

local WALLISH = {S = true, W = true, D = true, C = true}

-- finish zone for a plan cell (seb_finishes.lua); nil means the original Spencer terrazzo and cream walls
function zone_at(lv, cx, cz)
	for _, z in ipairs(FIN.zones) do
		if lv >= z.lv0 and lv <= z.lv1 and cx >= z.x0 and cx <= z.x1 and cz >= z.z0 and cz <= z.z1 then return z end
	end
end

local function do_build(origin, minp, maxp)
	local t0 = core.get_us_time()
	local C = cids()
	local vm = core.get_voxel_manip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local p2d = vm:get_param2_data()
	local ox, oy, oz = origin.x, origin.y, origin.z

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
			if not weve.owned_by_other("seb", x, z) then
				for y = oy - 8, maxp.y do
					local vi = area:index(x, y, z)
					data[vi] = y < oy and C.dirt or (y == oy and C.grass or C.air)
					p2d[vi] = 0
				end
			end
		end
	end

	-- 2. every level
	for lv = 1, NL do
		local base = level_base(lv)
		for cz = 0, D.depth - 1 do
			for cx = 0, D.width - 1 do
				local c = cell(lv, cx, cz)
				if c ~= " " then
					local wall = WALLISH[c]
					local zone = zone_at(lv, cx, cz)
					local slab = (lv == 1) and C.concrete or ((wall and c ~= "D") and C.stone or (zone and C[zone.floor] or C.floor))
					setc(cx, base, cz, slab)
					local dp2 = c == "D" and door_p2(lv, cx, cz) or 0
					for h = 1, STOREY - 1 do
						local v = C.air
						if c == "#" then v = zone and C[zone.wall] or C.drywall
						elseif c == "S" then v = (h == 1 or h == STOREY - 1) and C.stone_smooth or C.stone
						elseif c == "W" then v = (h >= 2 and h <= 4) and C.window or C.stone
						elseif c == "D" then v = h <= 2 and C.door or (h == 3 and C.window or C.stone)
						elseif c == "C" then v = C.concrete
						end
						setc(cx, base + h, cz, v, dp2)
					end
					if cell(lv + 1, cx, cz) == " " then
						local top = base + STOREY
						if lv == 1 then
							setc(cx, top, cz, c == "C" and C.concrete or C.paving)
						elseif c == "." or c == "#" then
							setc(cx, top, cz, C.roof)
						else
							setc(cx, top, cz, C.stone)
							setc(cx, top + 1, cz, C.stone_smooth)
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
				if cell(lv, cx, cz) == "." and getc(cx, base + STOREY, cz) ~= C.air then
					setc(cx, base + STOREY - 1, cz, C.lamp)
				end
			end
		end
	end

	-- 4. service shafts: solid walls, so nobody can fall into one
	for _, sh in ipairs(D.shafts) do
		if not excluded(sh.lv + 1) then
		local base = level_base(sh.lv + 1)
		for cz = sh.z0, sh.z1 do
			for cx = sh.x0, sh.x1 do
				for h = 0, STOREY - 1 do setc(cx, base + h, cz, C.shaft) end
			end
		end
		end
	end

	-- 5. elevators: the shaft is solid on every level; the doors call the cab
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
			setc(dx, base, dz, C.floor)
			setc(dx, base + 1, dz, C.elevator)
			setc(dx, base + 2, dz, C.elevator_top)
			for h = 3, STOREY - 1 do setc(dx, base + h, dz, C.drywall) end
			setc(fx, base, fz, lv == 1 and C.concrete or C.floor)
			for h = 1, 3 do setc(fx, base + h, fz, C.air) end
			floors[#floors + 1] = {label = D.levels[lv].name, pos = {x = ox + fx, y = oy + base + 1, z = oz - fz}}
			mine[#mine + 1] = {x = ox + dx, y = oy + base + 1, z = oz - dz}
			mine[#mine + 1] = {x = ox + dx, y = oy + base + 2, z = oz - dz}
		end
		for _, p in ipairs(mine) do elevator_doors[#elevator_doors + 1] = {pos = p, floors = floors, name = e.name} end
	end

	-- 6. switchback stairs, with handrails between the flights and round the top landing
	for _, s in ipairs(D.stairs) do
		local L = (s.axis == "z") and (s.z1 - s.z0 + 1) or (s.x1 - s.x0 + 1)
		local sgn = s.start == "max" and -1 or 1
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
			for _, d in ipairs(s.door) do
				if cell(lv, d[1], d[2]) ~= " " then
					setc(d[1], y0, d[2], lv == 1 and C.concrete or C.floor)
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
				for l = 4, L - 1 do
					for c = cmin, cmax do
						local cx, cz = pos(l, c)
						for y = y0 + 1, y0 + 3 do setc(cx, y, cz, C.concrete) end
					end
				end
				F.switchback_rails(s, pos, setc, getc, C, y0)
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

	-- 7. straight flights, half a block per cell where the run allows, handrails on both edges
	for _, f in ipairs(D.straight) do
		if not excluded(f.level + 1) and not excluded(f.level + 2) then
		local y0 = level_base(f.level + 1)
		local p2 = core.dir_to_facedir({x = f.dx, y = 0, z = -f.dz})
		for w = 0, f.w - 1 do
			local bx, bz = f.x + (f.dx == 0 and w or 0), f.z + (f.dz == 0 and w or 0)
			for i = 1, f.run do
				local cx, cz = bx + f.dx * (i - 1), bz + f.dz * (i - 1)
				local hh = math.floor(i * 2 * STOREY / f.run + 0.5)
				local full = math.floor(hh / 2)
				for y = y0 + 1, y0 + full do setc(cx, y, cz, C.concrete) end
				if hh % 2 == 1 then setc(cx, y0 + full + 1, cz, C.step)
				elseif full >= 1 then setc(cx, y0 + full, cz, C.stair, p2) end
				local top = y0 + full + 1 + hh % 2
				for y = top, math.min(top + 2, y0 + STOREY + 3) do setc(cx, y, cz, C.air) end
				if w == 0 or w == f.w - 1 then
					local out = (w == 0) and -1 or 1
					setc(cx, top, cz, C.handrail, f.dx ~= 0 and F.p2(0, out) or F.p2(out, 0))
				end
			end
			local tx, tz = bx + f.dx * f.run, bz + f.dz * f.run
			for y = y0 + STOREY + 1, y0 + STOREY + 3 do setc(tx, y, tz, C.air) end
		end
		end -- built levels
	end

	-- 8. paving round the building
	for cz = -2, D.depth + 1 do
		for cx = -2, D.width + 1 do
			if cell(2, cx, cz) == " " and getc(cx, 0, cz) == C.grass then
				local near = false
				for dz = -2, 2 do for dx = -2, 2 do near = near or cell(2, cx + dx, cz + dz) ~= " " end end
				if near then setc(cx, 0, cz, C.paving) end
			end
		end
	end

	-- 9. classroom and lab desks, washroom signs
	F.place(D.furniture, setc, getc, C, level_base, function(lv) return not excluded(lv) end)

	-- 10. main entrance (WEVE-110): wood double doors, engraved stone over them, front walk and the SEB sign.
	-- The plates face east, away from the building, so their back (+Z of the node box) is turned to the west.
	local E = FIN.entrance
	if E and not excluded(E.lv) then
		local base = level_base(E.lv)
		local face = core.dir_to_facedir({x = -1, y = 0, z = 0})
		local dp2 = door_p2(E.lv, E.x, math.floor((E.z0 + E.z1) / 2))
		for cz = E.z0, E.z1 do
			setc(E.x, base, cz, C.floor)
			setc(E.x, base + 1, cz, C.door_wood_b, dp2)
			setc(E.x, base + 2, cz, C.door_wood_t, dp2)
			setc(E.x, base + 3, cz, C.window)
			setc(E.x - 1, base, cz, C.floor)
			for h = 1, 3 do setc(E.x - 1, base + h, cz, C.air) end
		end
		local w = E.walk
		for cz = w.z0, w.z1 do
			for cx = w.x0, w.x1 do
				setc(cx, base, cz, C.paving)
				for h = 1, 4 do setc(cx, base + h, cz, C.air) end
			end
		end
		-- tile column c = 0 is the left end as seen from the east, which is the south end (highest plan z)
		local P = E.plaque
		for c = 0, 2 do
			for r = 0, 1 do setc(P.x, base + P.h - r, P.z1 - c, C.plaque[c][r], face) end
		end
		local S = E.sign
		for c = 0, 3 do
			for r = 0, 1 do setc(S.x, base + S.h - r, S.z1 - c, C.sign[c][r], face) end
		end
		for _, cz in ipairs({S.z0, S.z1}) do
			for h = 1, S.h - 2 do setc(S.x, base + h, cz, C.sign_post) end   -- posts under the panel
		end
	end

	-- decor (WEVE-110): light styles, study counters, notice boards, fountains, bins, lockers, washroom stalls
	-- and sinks, stair signs; generic stand-ins placed by rule, so positions are approximate
	local floors = {}
	for _, c in ipairs({C.floor, C.floor_pavilion, C.floor_tile, C.floor_vinyl}) do floors[c] = true end
	local dc = DEC.decorate({
		D = D, NL = NL, STOREY = STOREY, cell = cell, level_base = level_base, setc = setc, getc = getc, C = C,
		built = function(lv) return not excluded(lv) end, floors = floors, windowish = {W = true},
		style = function(lv, cx, cz)
			local z = zone_at(lv, cx, cz)
			local pav = z and z.name == "pavilion"
			return {lights = pav and "strip" or "panel", lockers = not pav}
		end,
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
		meta:set_string("seb_floors", core.serialize(d.floors))
		meta:set_string("seb_name", d.name)
		meta:set_string("infotext", "Elevator " .. d.name .. " (right-click)")
	end

	local front_pos = {x = ox + D.front.cx, y = oy + 1, z = oz - D.front.cz}
	storage:set_string("origin", core.serialize(origin))
	storage:set_string("front", core.serialize(front_pos))
	storage:set_string("build_rev", BUILD_REV)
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
	local maxp = {x = origin.x + D.width - 1 + MARGIN, y = origin.y + 36, z = origin.z + MARGIN}
	weve.enqueue(function(done)
		core.emerge_area(minp, maxp, function(_, _, remaining)
			if remaining > 0 then return end
			local ok, res = pcall(do_build, origin, minp, maxp)
			building = false
			done()
			if not ok then core.log("error", "[" .. MOD .. "] build failed: " .. tostring(res)) end
			if on_done then on_done(ok, res) end
		end)
	end)
	return true
end

-- arrival: outside the central wing's east entrance, looking back at the doors
local function face_building(p)
	p:set_look_horizontal(core.dir_to_yaw({x = -D.front.dx, y = 0, z = D.front.dz}))
	p:set_look_vertical(-0.1)
end

local function origin_for(pos)
	return {x = math.floor(pos.x + 0.5) - D.front.cx, y = math.floor(pos.y + 0.5) - 1, z = math.floor(pos.z + 0.5) + D.front.cz}
end

local function build_for_player(name, fixed_origin)
	local player = core.get_player_by_name(name)
	if not player then return false, "Player not found." end
	local origin = fixed_origin or origin_for(player:get_pos())
	weve.claims.seb = origin
	core.chat_send_player(name, "Building the Spencer Engineering Building... (this takes a few seconds)")
	return build_at(origin, function(ok, res)
		if not ok then
			core.chat_send_player(name, "Build failed, see debug.txt: " .. tostring(res))
			return
		end
		storage:set_string("built", "1")
		local p = core.get_player_by_name(name)
		if p and not fixed_origin then
			p:set_pos(res); face_building(p)
			core.chat_send_player(name, "Done. You are at the Spencer Engineering Building's east entrance. /seb_tp brings you back here.")
		else
			core.chat_send_player(name, "The Spencer Engineering Building is ready; it joins ACEB and, by the second-floor bridge, TEB. Use /weve or /seb_tp.")
		end
	end)
end

core.register_chatcommand("seb_build", {
	description = "Build the Spencer Engineering Building (lines up with ACEB/TEB if they are built)",
	privs = {server = true},
	func = function(name)
		local ok, err = build_for_player(name, weve.auto_origin("seb"))
		if not ok then return false, err end
		return true
	end,
})

local function teleport_front(name)
	local front = core.deserialize(storage:get_string("front"))
	local p = core.get_player_by_name(name)
	if not front or not p then return false, "The Spencer Engineering Building has not been built in this world yet." end
	p:set_pos(front)
	face_building(p)
	return true, "Welcome to the Spencer Engineering Building."
end

core.register_chatcommand("seb_tp", {description = "Teleport to the Spencer Engineering Building", func = teleport_front})

weve.register({
	id = "seb", title = "Spencer Engineering Building (SEB)", width = D.width,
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
		if storage:get_string("build_rev") ~= BUILD_REV and get_origin() and not building then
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
		build_for_player(name, weve.auto_origin("seb"))
	end)
end)

local fixed = core.settings:get(SET .. "build_at")
if fixed and fixed ~= "" then
	local origin = core.string_to_pos(fixed)
	if origin then
		core.after(0, function()
			build_at(origin, function(ok, res)
				core.log("action", "[" .. MOD .. "] fixed build " .. (ok and "ok" or ("failed: " .. tostring(res))))
			end)
		end)
	end
end

-- /weve_look <yaw> [pitch]: face a compass direction in degrees (0 = north/+Z, 90 = west, 180 = south, 270 = east).
-- Used to line up the same in-game screenshots for ticket evidence.
core.register_chatcommand("weve_look", {
	params = "<yaw degrees> [pitch degrees]",
	description = "Turn to face a direction (0 = north, 90 = west, 180 = south, 270 = east)",
	func = function(name, param)
		local yaw, pitch = param:match("^%s*(%-?[%d%.]+)%s*(%-?[%d%.]*)%s*$")
		local p = core.get_player_by_name(name)
		if not yaw or not p then return false, "Usage: /weve_look <yaw> [pitch]" end
		p:set_look_horizontal(math.rad(tonumber(yaw)))
		if pitch ~= "" then p:set_look_vertical(math.rad(tonumber(pitch))) end
		return true
	end,
})
