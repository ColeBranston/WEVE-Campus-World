-- Thompson Engineering Building (Western University, London ON) for Luanti.
-- Floor layouts come from teb_data.lua, which was generated from the Facilities
-- Management plans (TEB-01..03): basement, ground, second, third, fourth, penthouse.

-- Loaded either as its own mod, or by the weve_campus mod, which sets weve_host while it loads this file
-- to say where the files are and what to call the nodes, settings and stored values.
local HOST = rawget(_G, "weve_host")
local MOD = HOST and HOST.name or core.get_current_modname()        -- used in logs and form names
local MP = HOST and HOST.path or core.get_modpath(MOD)
local PREFIX = HOST and HOST.prefix or MOD .. ":"                    -- node names
local SET = HOST and HOST.settings or MOD .. "."                     -- setting names
local D = dofile(MP .. "/teb_data.lua")
do  -- room-number signs (WEVE-3), made from the room labels and door swings on the Facilities plans
	local f = io.open(MP .. "/teb_room_signs.lua", "r")
	if f then f:close(); D.room_signs = dofile(MP .. "/teb_room_signs.lua") end
end
do  -- door positions from the drawings' door swings, used when a sealed room needs a doorway (WEVE-2)
	local f = io.open(MP .. "/teb_plan_doors.lua", "r")
	if f then f:close(); D.plan_doors = dofile(MP .. "/teb_plan_doors.lua") end
end
local weve = dofile(MP .. "/weve.lua")
local storage = HOST and HOST.storage or core.get_mod_storage()
local default_mod = core.get_modpath("default") ~= nil

local STOREY = 6          -- blocks from one floor slab to the next
local MARGIN = 10         -- landscaped border around the footprint
local NL = #D.levels

local function n(name) return PREFIX .. name end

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

local function tex(name) return "teb_" .. name .. ".png" end

reg("limestone",        {description = "TEB Limestone (rough ashlar)", tiles = {tex("limestone")}})
reg("limestone_smooth", {description = "TEB Limestone (dressed)", tiles = {tex("limestone_smooth")}})
reg("concrete",         {description = "TEB Concrete", tiles = {tex("concrete")}})
reg("drywall",          {description = "TEB Interior Wall", tiles = {tex("drywall")}, groups = {cracky = 3, oddly_breakable_by_hand = 2}})
reg("metal",            {description = "TEB Metal Panel", tiles = {tex("metal")}, sounds = metal_sounds})
reg("spandrel",         {description = "TEB Spandrel Glass", tiles = {tex("spandrel")}, sounds = glass_sounds})
reg("paving",           {description = "TEB Paving", tiles = {tex("paving")}})
reg("ahu",              {description = "TEB Air Handling Unit", tiles = {tex("ahu")}, sounds = metal_sounds})
reg("stack",            {description = "TEB Exhaust Stack", tiles = {tex("stack")}, sounds = metal_sounds})
reg("floor",            {description = "TEB Floor Slab", tiles = {tex("terrazzo"), tex("ceiling"), tex("concrete")}})
-- floor finishes seen on the walkthrough (WEVE-110): grey plank tile on the ground floor (IMG_8019 0:00-0:58),
-- light vinyl tile on the upper floors (IMG_8018 2:07-5:36)
reg("floor_plank",      {description = "TEB Plank Tile Floor", tiles = {tex("floor_plank"), tex("ceiling"), tex("concrete")}})
reg("floor_vct",        {description = "TEB Vinyl Tile Floor", tiles = {tex("floor_vct"), tex("ceiling"), tex("concrete")}})
reg("roof",             {description = "TEB Roof", tiles = {tex("roof"), tex("ceiling"), tex("concrete")}})
reg("grass",            {description = "TEB Lawn", tiles = {tex("grass"), tex("dirt"), tex("dirt") .. "^(" .. tex("grass") .. "^[resize:16x4)"},
                         groups = {crumbly = 3}})
reg("dirt",             {description = "TEB Dirt", tiles = {tex("dirt")}, groups = {crumbly = 3}})

local function glass(name, desc, t)
	reg(name, {
		description = desc, drawtype = "glasslike", tiles = {tex(t)},
		use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true,
		sounds = glass_sounds,
	})
end
glass("window", "TEB Window", "window")
glass("curtain", "TEB Curtain Wall Glass", "curtain")
glass("skylight", "TEB Skylight", "skylight")

reg("lamp", {
	description = "TEB Ceiling Light", drawtype = "nodebox", tiles = {tex("light")},
	paramtype = "light", light_source = 13, sunlight_propagates = true, walkable = false,
	node_box = {type = "fixed", fixed = {-0.45, 0.4375, -0.45, 0.45, 0.5, 0.45}},
})

reg("stair", {
	description = "TEB Stair", drawtype = "nodebox", tiles = {tex("stair_tread"), tex("concrete"), tex("concrete")},
	paramtype = "light", paramtype2 = "facedir",
	node_box = {type = "fixed", fixed = {{-0.5, -0.5, -0.5, 0.5, 0, 0.5}, {-0.5, 0, 0, 0.5, 0.5, 0.5}}},
})

reg("rail", {
	description = "TEB Guard Rail", drawtype = "nodebox", tiles = {tex("rail")},
	use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true,
	groups = {cracky = 3, teb_rail = 1}, sounds = metal_sounds,
	connects_to = {"group:teb_rail", "group:cracky"},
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

reg("canopy", {
	description = "TEB Entrance Canopy", drawtype = "nodebox", tiles = {tex("canopy")},
	paramtype = "light", sounds = metal_sounds,
	node_box = {type = "fixed", fixed = {-0.5, 0.25, -0.5, 0.5, 0.5, 0.5}},
})

-- Glass doors: right-click opens/closes the whole leaf (both blocks).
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
		description = "TEB Glass Door", drawtype = "nodebox", tiles = {tex("door")},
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
	local floors = core.deserialize(meta:get_string("teb_floors")) or {}
	if #floors == 0 then return end
	local name = player:get_player_name()
	elevator_ctx[name] = floors
	local fs = {("formspec_version[4]size[6,%.2f]label[0.5,0.6;%s]"):format(1.4 + #floors * 0.9,
		core.formspec_escape(meta:get_string("teb_name") .. " - choose a floor"))}
	for i = #floors, 1, -1 do
		local row = #floors - i
		fs[#fs + 1] = ("button_exit[0.5,%.2f;5,0.8;floor_%d;%s]"):format(1.1 + row * 0.9, i,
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
		description = "TEB Elevator Door", tiles = {tex(part)}, sounds = metal_sounds,
		groups = part == "elevator" and {cracky = 3} or {cracky = 3, not_in_creative_inventory = 1},
		on_rightclick = function(pos, _, player) show_elevator(pos, player) end,
	})
end

-- "Thompson Engineering Building" lettering, 6 x 3 tiles, mounted on the south face.
for c = 0, 5 do
	for r = 0, 2 do
		local t = ("teb_letters_%d_%d.png"):format(c, r)
		reg(("letters_%d_%d"):format(c, r), {
			description = "TEB Lettering", drawtype = "nodebox", tiles = {t, t, t, t, t, t},
			use_texture_alpha = "clip", paramtype = "light", sunlight_propagates = true, walkable = false,
			groups = {cracky = 3, not_in_creative_inventory = 1}, sounds = metal_sounds,
			node_box = {type = "fixed", fixed = {-0.5, -0.5, 0.4375, 0.5, 0.5, 0.5}},
		})
	end
end

-- Room-number signs (WEVE-3): one node per room number, its face built from character textures.
-- The plate is a full block wide and 0.4 high, hung flat on the wall behind it (the node's -Z side).
local function roomsign_name(label) return "roomsign_" .. label:lower() end
do
	local made = {}
	for _, r in ipairs(D.room_signs or {}) do
		local label = r[4]
		if not made[label] then
			made[label] = true
			local parts = {"[combine:80x80:0,24=weve_roomsign.png"}
			local x = math.floor((80 - #label * 14) / 2)
			for i = 1, #label do
				parts[#parts + 1] = ("%d,29=weve_ch_%s.png"):format(x, label:sub(i, i))
				x = x + 14
			end
			local edge = "weve_sign_edge.png"
			reg(roomsign_name(label), {
				description = "Room " .. label .. " Sign", drawtype = "nodebox", paramtype = "light",
				paramtype2 = "facedir", light_source = 3, walkable = false, sunlight_propagates = true,
				tiles = {edge, edge, edge, edge, table.concat(parts, ":"), edge},
				node_box = {type = "fixed", fixed = {-0.5, -0.2, -0.5, 0.5, 0.2, -0.44}},
				groups = {cracky = 3, oddly_breakable_by_hand = 2, not_in_creative_inventory = 1},
				sounds = metal_sounds,
			})
		end
	end
end

----------------------------------------------------------------------------
-- Plan helpers
----------------------------------------------------------------------------
-- Public-only build (Task 1 scope, NFR-04): leave out the basement plant rooms and the mechanical penthouse.
local PUBLIC_ONLY = core.settings:get_bool(SET .. "public_only", true)
local function excluded(lv) return PUBLIC_ONLY and (lv == 1 or lv == NL) end
local TOP = PUBLIC_ONLY and NL - 1 or NL     -- highest level that is built

local function cell(lv, cx, cz)
	if excluded(lv) then return " " end
	local level = D.levels[lv]
	if not level then return " " end
	local row = level.rows[cz + 1]
	if not row then return " " end
	local c = row:sub(cx + 1, cx + 1)
	return c == "" and " " or c
end

local function level_base(lv) return (lv - 2) * STOREY end   -- lv 1 = basement, 2 = ground (grade)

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

local function south_edge(lv, cx)
	for cz = D.depth - 1, 0, -1 do
		if cell(lv, cx, cz) ~= " " then return cz end
	end
	return 0
end

local G0, G1 = D.glass_x[1], D.glass_x[2]
local ENTRANCE_X = math.floor((G0 + G1) / 2)

----------------------------------------------------------------------------
-- WEVE points of interest (FR-05, FR-06, FR-09, FR-11)
-- Content lives in poi_content.lua (or <world>/teb_poi_content.lua, which takes priority)
-- so text, images and links can change without rebuilding the model: /teb_poi_reload.
----------------------------------------------------------------------------
local POI = {}
do
	local items, by_id = {}, {}
	function POI.reload()
		local path = MP .. "/poi_content.lua"
		local wp = core.get_worldpath() .. "/teb_poi_content.lua"
		local f = io.open(wp, "r")
		if f then f:close(); path = wp end
		local ok, res = pcall(dofile, path)
		if not ok or type(res) ~= "table" then
			core.log("error", "[" .. MOD .. "] could not load " .. path .. ": " .. tostring(res))
			return false, tostring(res)
		end
		items, by_id = res, {}
		for _, p in ipairs(items) do by_id[p.id] = p end
		return true, path
	end
	POI.reload()
	function POI.list() return items end
	function POI.get(id) return by_id[id] end
end

local placed_cache = core.deserialize(storage:get_string("pois")) or {}
local origin_cache = core.deserialize(storage:get_string("origin"))
-- build revision: a world whose TEB was built by an older revision rebuilds it once on the next start, so the
-- shipped world picks up changes to the building (WEVE-110: walkthrough floor finishes and stair treads)
local BUILD_REV = "10"
local esc = core.formspec_escape

local POI_FORM = MOD .. ":poi"
local function show_poi(name, id)
	local p = POI.get(id)
	if not p then return end
	local lvname = D.levels[p.level] and D.levels[p.level].name or ""
	local fs = {"formspec_version[4]size[10,9]",
		("label[0.4,0.6;%s]"):format(esc(p.title)),
		("label[0.4,1.1;%s]"):format(esc(lvname .. (p.draft and "   -   DRAFT content, pending approval" or ""))),
	}
	local tx, tw = 0.4, 9.2
	if p.image then
		fs[#fs + 1] = ("image[0.4,1.5;4,3;%s]"):format(esc(p.image))
		tx, tw = 4.6, 5.0
	end
	fs[#fs + 1] = ("textarea[%.1f,1.5;%.1f,4.8;;;%s]"):format(tx, tw, esc(p.text or ""))
	if p.link then
		fs[#fs + 1] = ("field[0.4,7.0;9.2,0.7;link;Link (copy into your browser);%s]"):format(esc(p.link))
		fs[#fs + 1] = "field_close_on_enter[link;false]"
	end
	fs[#fs + 1] = "button_exit[3.5,8.0;3,0.7;close;Close]"
	core.show_formspec(name, POI_FORM, table.concat(fs))
end

reg("poi", {
	description = "WEVE Information Point", drawtype = "nodebox",
	tiles = {tex("poi_top"), tex("concrete"), tex("poi")},
	paramtype = "light", light_source = 6, sunlight_propagates = true,
	node_box = {type = "fixed", fixed = {{-0.25, -0.5, -0.25, 0.25, 0.25, 0.25}, {-0.4, 0.25, -0.4, 0.4, 0.4, 0.4}}},
	on_rightclick = function(pos, _, player)
		show_poi(player:get_player_name(), core.get_meta(pos):get_string("teb_poi"))
	end,
})

-- Quick navigation and the keyboard-accessible location list (FR-08, NFR-05): /teb_go
local GO_FORM = MOD .. ":go"
local function show_go(name)
	local list = POI.list()
	local fs = {("formspec_version[4]size[11,%.2f]"):format(1.5 + #list * 0.9),
		"label[0.4,0.6;Thompson Engineering Building - points of interest]"}
	for i, p in ipairs(list) do
		local y = 1.1 + (i - 1) * 0.9
		local lvname = D.levels[p.level] and D.levels[p.level].name or ""
		if placed_cache[p.id] then
			fs[#fs + 1] = ("button_exit[0.4,%.2f;1.5,0.75;go_%d;Go]"):format(y, i)
		end
		fs[#fs + 1] = ("button[2.0,%.2f;1.5,0.75;read_%d;Read]"):format(y, i)
		fs[#fs + 1] = ("label[3.7,%.2f;%s]"):format(y + 0.38, esc(p.title .. "  (" .. lvname .. ")"))
	end
	core.show_formspec(name, GO_FORM, table.concat(fs))
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= GO_FORM then return end
	local name = player:get_player_name()
	for i, p in ipairs(POI.list()) do
		if fields["read_" .. i] then show_poi(name, p.id); return true end
		if fields["go_" .. i] then
			local pp = placed_cache[p.id]
			if pp then
				player:set_pos(pp.stand)
				player:set_look_horizontal(core.dir_to_yaw(vector.subtract(pp.node, pp.stand)))
				core.chat_send_player(name, "You are at: " .. p.title .. ". Right-click the information point.")
			end
			return true
		end
	end
	return true
end)

core.register_chatcommand("teb_go", {
	description = "List TEB points of interest: jump to one, or read its information without moving",
	func = function(name) show_go(name); return true end,
})

core.register_chatcommand("teb_poi_reload", {
	description = "Reload TEB point-of-interest text, images and links (no rebuild needed)",
	privs = {server = true},
	func = function()
		local ok, res = POI.reload()
		if not ok then return false, "Could not load POI content: " .. res end
		for id, pp in pairs(placed_cache) do
			local p = POI.get(id)
			if p and core.get_node(pp.node).name == n("poi") then
				core.get_meta(pp.node):set_string("infotext", p.title .. "\n(right-click for information)")
			end
		end
		return true, "POI content reloaded from " .. res
	end,
})

-- "You are here" readout (FR-07): drawn by the campus HUD in weve.lua, which asks each building where the
-- player is, so moving between TEB and the other buildings always shows the right name (WEVE-111).
local hud_locate, hud_outside = weve.make_locator({
	title = "Thompson Engineering Building", D = D, cell = cell, storey = STOREY, go = "teb_go",
	get_origin = function() return origin_cache end,
	pois = function() return placed_cache end,
	poi_title = function(id) local p = POI.get(id); return p and p.title end,
})

----------------------------------------------------------------------------
-- Builder
----------------------------------------------------------------------------
local function cids()
	local C = {air = core.CONTENT_AIR}
	for _, k in ipairs({"limestone", "limestone_smooth", "concrete", "drywall", "metal", "spandrel", "paving",
	                    "ahu", "stack", "floor", "roof", "window", "curtain", "skylight", "lamp", "stair",
	                    "rail", "canopy", "door", "elevator", "elevator_top", "grass", "dirt", "poi", "floor_plank", "floor_vct"}) do
		C[k] = core.get_content_id(n(k))
	end
	if default_mod then
		C.grass = core.get_content_id("default:dirt_with_grass")
		C.dirt = core.get_content_id("default:dirt")
	end
	C.letters = {}
	for c = 0, 5 do
		C.letters[c] = {}
		for r = 0, 2 do C.letters[c][r] = core.get_content_id(n(("letters_%d_%d"):format(c, r))) end
	end
	C.roomsign = {}
	for _, r in ipairs(D.room_signs or {}) do C.roomsign[r[4]] = core.get_content_id(n(roomsign_name(r[4]))) end
	DEC.cids(C)
	return F.cids(C)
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

	-- cell coords: cx east, cz south (plan rows); ry relative to grade
	local function setc(cx, ry, cz, cid, param2)
		local vi = area:index(ox + cx, oy + ry, oz - cz)
		data[vi] = cid
		p2d[vi] = param2 or 0
	end
	local function getc(cx, ry, cz) return data[area:index(ox + cx, oy + ry, oz - cz)] end

	-- 1. site: flat lawn at grade, earth below, clear sky above (another WEVE building's columns are left alone)
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			if not weve.owned_by_other("teb", x, z) then
				for y = oy - 8, maxp.y do
					local vi = area:index(x, y, z)
					data[vi] = y < oy and C.dirt or (y == oy and C.grass or C.air)
					p2d[vi] = 0
				end
			end
		end
	end

	-- floor finish by level (WEVE-110): plank tile on the ground floor, vinyl tile above
	local FLOOR = setmetatable({[2] = C.floor_plank}, {__index = function() return C.floor_vct end})

	-- 2. every level from the plans
	local WALLISH = {S = true, W = true, F = true, G = true, D = true, M = true, C = true, Y = true}
	local function door_p2(lv, cx, cz)
		return (WALLISH[cell(lv, cx - 1, cz)] or WALLISH[cell(lv, cx + 1, cz)]) and 0 or 1
	end
	for lv = 1, NL do
		local base = level_base(lv)
		for cz = 0, D.depth - 1 do
			for cx = 0, D.width - 1 do
				local c = cell(lv, cx, cz)
				if c ~= " " then
					local floor_node = (lv == 1 or lv == NL) and C.concrete or FLOOR[lv]
					local b = ({["."] = floor_node, ["#"] = floor_node, D = floor_node, G = C.spandrel,
					            M = C.metal, C = C.concrete, F = C.limestone_smooth})[c] or C.limestone
					setc(cx, base, cz, b)
					local dp2 = c == "D" and door_p2(lv, cx, cz) or 0
					for h = 1, STOREY - 1 do
						local v
						if c == "." then v = C.air
						elseif c == "#" then v = C.drywall
						elseif c == "S" then v = C.limestone
						elseif c == "F" then v = C.limestone_smooth
						elseif c == "W" then v = (h <= 4) and C.window or C.limestone
						elseif c == "G" then v = C.curtain
						elseif c == "D" then v = (h <= 2) and C.door or C.curtain
						elseif c == "M" then v = C.metal
						elseif c == "C" then v = C.concrete
						elseif c == "Y" then v = (h <= 2) and C.limestone or (h == 3 and C.limestone_smooth or C.air)
						end
						setc(cx, base + h, cz, v, dp2)
					end
					-- roof / parapet where nothing is built above
					if c ~= "Y" and cell(lv + 1, cx, cz) == " " then
						if lv == 1 then
							setc(cx, base + STOREY, cz, c == "C" and C.concrete or C.paving)
						elseif c == "." or c == "#" then
							setc(cx, base + STOREY, cz, C.roof)
						else
							local cap = (c == "M") and C.metal or ((c == "G" or c == "D") and C.curtain or C.limestone)
							setc(cx, base + STOREY, cz, cap)
							setc(cx, base + STOREY + 1, cz, (c == "M" or c == "G" or c == "D") and cap or C.limestone_smooth)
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

	-- 4. open-to-below voids and shafts, with guard rails
	for k, rects in pairs(D.holes) do
		local lv = k + 1
		local base = level_base(lv)
		for _, r in ipairs(excluded(lv) and {} or rects) do
			local function inside(cx, cz) return cx >= r[1] and cx <= r[3] and cz >= r[2] and cz <= r[4] end
			for cz = r[2] - 1, r[4] + 1 do
				for cx = r[1] - 1, r[3] + 1 do
					if inside(cx, cz) then
						if cell(lv, cx, cz) ~= "#" then
							setc(cx, base, cz, C.air)
							if getc(cx, base + STOREY - 1, cz) == C.lamp then setc(cx, base + STOREY - 1, cz, C.air) end
						end
					elseif cell(lv, cx, cz) == "." then
						setc(cx, base + 1, cz, C.rail)
					end
				end
			end
		end
	end

	-- 5. elevators
	local elevator_doors = {}
	for _, e in ipairs(D.elevators) do
		local floors = {}
		local ehi = math.min(e.hi, TOP - 1)
		for lv = e.lo + 1, ehi + 1 do
			local base = level_base(lv)
			for cz = e.z0, e.z1 do
				for cx = e.x0, e.x1 do
					for h = 0, STOREY - 1 do setc(cx, base + h, cz, C.shaft) end
				end
			end
			local dx, dz = e.door[1], e.door[2]
			setc(dx, base, dz, FLOOR[lv])
			setc(dx, base + 1, dz, C.elevator)
			setc(dx, base + 2, dz, C.elevator_top)
			setc(dx, base, dz + 1, FLOOR[lv])
			setc(dx, base + 1, dz + 1, C.air)
			setc(dx, base + 2, dz + 1, C.air)
			floors[#floors + 1] = {label = D.levels[lv].name, pos = {x = ox + dx, y = oy + base + 1, z = oz - (dz + 1)}}
			elevator_doors[#elevator_doors + 1] = {pos = {x = ox + dx, y = oy + base + 1, z = oz - dz}}
			elevator_doors[#elevator_doors + 1] = {pos = {x = ox + dx, y = oy + base + 2, z = oz - dz}}
		end
		for i = #elevator_doors - 2 * (ehi - e.lo + 1) + 1, #elevator_doors do
			elevator_doors[i].floors = floors
			elevator_doors[i].name = e.name
		end
	end

	-- 6. switchback stairs (ST.1, ST.2, ST.3 and the basement stair)
	for _, s in ipairs(D.stairs) do
		local L = (s.axis == "z") and (s.z1 - s.z0 + 1) or (s.x1 - s.x0 + 1)
		local fwd = (s.axis == "z") and {x = 0, y = 0, z = 1} or {x = -1, y = 0, z = 0}
		local pf = core.dir_to_facedir(fwd)
		local pb = core.dir_to_facedir({x = -fwd.x, y = 0, z = -fwd.z})
		local cmin, cmax = math.min(s.a[1], s.b[1]), math.max(s.a[2], s.b[2])
		local function pos(l, c)
			if s.axis == "z" then return c, s.z1 - l end
			return s.x1 - l, c
		end
		local function inA(c) return c >= s.a[1] and c <= s.a[2] end
		local function inB(c) return c >= s.b[1] and c <= s.b[2] end
		local lo, hi = s.lo + 1, math.min(s.hi + 1, TOP)
		while excluded(lo) do lo = lo + 1 end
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
					setc(d[1], y0, d[2], C.concrete)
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
				for l = 1, 3 do
					for c = cmin, cmax do
						if not inA(c) and not inB(c) then
							local cx, cz = pos(l, c)
							for h = 1, STOREY - 1 do setc(cx, y0 + h, cz, C.drywall) end
						end
					end
				end
				for l = 4, L - 1 do
					for c = cmin, cmax do
						local cx, cz = pos(l, c)
						for y = y0 + 1, y0 + 3 do setc(cx, y, cz, C.concrete) end
					end
				end
			else
				for l = 1, 3 do
					for c = cmin, cmax do
						if not inB(c) then local cx, cz = pos(l, c); setc(cx, y0 + 1, cz, C.rail) end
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
		if hi == 2 and lo < hi then
			-- stair rising out of the basement to grade: give it a small stone stair house
			for cz = s.z0 - 1, s.z1 + 1 do
				for cx = s.x0 - 1, s.x1 + 1 do
					local edge = cz == s.z0 - 1 or cz == s.z1 + 1 or cx == s.x0 - 1 or cx == s.x1 + 1
					for y = 1, 3 do
						if edge then setc(cx, y, cz, C.limestone)
						elseif getc(cx, y, cz) == C.rail then setc(cx, y, cz, C.rail)
						end
					end
					setc(cx, 4, cz, C.roof)
				end
			end
			local ex, ez = pos(0, cmin)
			if s.axis == "z" then ex = s.x0 - 1 end
			setc(ex, 1, ez, C.door, 1)
			setc(ex, 2, ez, C.door, 1)
		end
	end

	-- 7. straight flights (lab 28 mezzanine stair, areaway)
	for _, f in ipairs(D.straight) do
		if not excluded(f.level + 1) then
		local y0 = level_base(f.level + 1)
		local cross = {}
		if f.x then
			for cz = f.z0, f.z1 do cross[#cross + 1] = {f.x, cz} end
		else
			for cx = f.x0, f.x1 do cross[#cross + 1] = {cx, f.z} end
		end
		local p2 = core.dir_to_facedir({x = f.dx, y = 0, z = -f.dz})
		for ci, c in ipairs(cross) do
			local edge = (ci == 1) and -1 or ((ci == #cross) and 1 or nil)
			for j = 1, f.rise do
				local cx, cz = c[1] + f.dx * (j - 1), c[2] + f.dz * (j - 1)
				for y = y0 + 1, y0 + j - 1 do setc(cx, y, cz, C.concrete) end
				setc(cx, y0 + j, cz, C.stair, p2)
				for y = y0 + j + 1, y0 + j + 3 do setc(cx, y, cz, C.air) end
				if edge then
					setc(cx, y0 + j + 1, cz, C.handrail, f.x and F.p2(0, edge) or F.p2(edge, 0))
				end
			end
			local tx, tz = c[1] + f.dx * f.rise, c[2] + f.dz * f.rise
			for y = y0 + f.rise + 1, y0 + f.rise + 3 do setc(tx, y, tz, C.air) end
		end
		end
	end

	-- 8. open-air areaway (no roof over it, rails round the rim)
	for _, r in ipairs(D.open_air) do
		for cz = r[2], r[4] do
			for cx = r[1], r[3] do
				local c = cell(1, cx, cz)
				if c == "." and getc(cx, 0, cz) ~= C.stair then
					setc(cx, 0, cz, C.air)
				elseif c ~= " " and c ~= "." and getc(cx, 1, cz) == C.air and getc(cx, 0, cz + 1) ~= C.stair then
					setc(cx, 1, cz, C.rail)
				end
			end
		end
	end

	-- 9. penthouse: doors to the roof, air handlers, rooftop unit, exhaust stack
	local pb = level_base(NL)
	if not PUBLIC_ONLY then
	for _, d in ipairs(D.penthouse_doors) do
		local p = door_p2(NL, d[1], d[2])
		setc(d[1], pb + 1, d[2], C.door, p)
		setc(d[1], pb + 2, d[2], C.door, p)
	end
	for _, r in ipairs(D.ahu) do
		for cz = r[2], r[4] do
			for cx = r[1], r[3] do
				for y = pb + 1, pb + 3 do setc(cx, y, cz, C.ahu) end
			end
		end
	end
	do
		local r = D.rtu
		for cz = r[2], r[4] do
			for cx = r[1], r[3] do
				for y = pb + 1, pb + 2 do setc(cx, y, cz, C.ahu) end
			end
		end
		local sx, sz = D.stack[1], D.stack[2]
		for y = pb + 1, pb + 16 do
			for dx = 0, 1 do
				for dz = 0, 1 do setc(sx + dx, y, sz + dz, C.stack) end
			end
		end
	end
	end -- not PUBLIC_ONLY

	-- 10a. points of interest (WEVE FR-05): an info pedestal on a clear floor cell near each planned spot
	local placed_pois = {}
	for _, p in ipairs(POI.list()) do
		local lv = p.level
		local base = level_base(lv)
		local best
		for r = 0, 5 do
			for dz = -r, r do
				for dx = -r, r do
					if not best and math.max(math.abs(dx), math.abs(dz)) == r then
						local cx, cz = p.x + dx, p.z + dz
						if cell(lv, cx, cz) == "." and getc(cx, base, cz) ~= C.air
								and getc(cx, base + 1, cz) == C.air and getc(cx, base + 2, cz) == C.air then
							for _, o in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
								local ax, az = cx + o[1], cz + o[2]
								if not best and cell(lv, ax, az) == "." and getc(ax, base, az) ~= C.air
										and getc(ax, base + 1, az) == C.air and getc(ax, base + 2, az) == C.air then
									best = {cx, cz, ax, az}
								end
							end
						end
					end
				end
			end
		end
		if best then
			setc(best[1], base + 1, best[2], C.poi)
			placed_pois[p.id] = {
				node = {x = ox + best[1], y = oy + base + 1, z = oz - best[2]},
				stand = {x = ox + best[3], y = oy + base + 1, z = oz - best[4]},
				level = lv,
			}
		else
			core.log("warning", "[" .. MOD .. "] no clear floor near POI " .. p.id)
		end
	end

	-- 10. main (south) entrance: lettering, canopy, front walk
	local front = south_edge(2, ENTRANCE_X)
	for c = 0, 5 do
		local cx = G0 - 8 + c
		local cz = south_edge(2, cx) + 1
		for r = 0, 2 do setc(cx, 4 - r, cz, C.letters[c][r]) end
	end
	for cz = front + 1, front + 4 do
		for cx = G0 - 1, G1 + 1 do setc(cx, 5, cz, C.canopy) end
	end
	for cz = front + 1, D.depth - 1 + MARGIN do
		for cx = G0 + 1, G1 - 1 do setc(cx, 0, cz, C.paving) end
	end
	for cx = 0, D.width - 1 do
		local e = south_edge(2, cx)
		if e > 0 then
			for cz = e + 1, e + 2 do
				if getc(cx, 0, cz) == C.grass and getc(cx, 1, cz) == C.air then setc(cx, 0, cz, C.paving) end
			end
		end
	end

	-- 11. lab and classroom desks, washroom signs
	F.place(D.furniture, setc, getc, C, level_base, function(lv) return not excluded(lv) and lv <= TOP end)

	-- 12. room-number signs beside the doors (WEVE-3); a door with no wall beside it gets a door head
	-- (two blocks of wall over the opening) and its sign goes above the door
	local signs_placed, signs_meta = 0, {}
	for _, r in ipairs(D.room_signs or {}) do
		local lv, x, z, label, wx, wz, head = r[1], r[2], r[3], r[4], r[5], r[6], r[7]
		if not excluded(lv) and lv <= TOP then
			local base = level_base(lv)
			local h = head and 4 or 2
			if head then
				for _, c in ipairs(head) do
					for y = base + 4, base + STOREY - 1 do
						if getc(c[1], y, c[2]) == C.air then setc(c[1], y, c[2], C.drywall) end
					end
				end
			end
			if getc(x, base + h, z) == C.air and getc(x + wx, base + h, z + wz) ~= C.air then
				setc(x, base + h, z, C.roomsign[label], F.p2(-wx, -wz))
				signs_placed = signs_placed + 1
				signs_meta[#signs_meta + 1] = {pos = {x = ox + x, y = oy + base + h, z = oz - z}, label = label}
			end
		end
	end

	-- decor (WEVE-110): light styles, study counters, notice boards, fountains, bins, lockers, washroom stalls
	-- and sinks, stair signs; generic stand-ins placed by rule, so positions are approximate
	local floors = {}
	for _, c in ipairs({C.floor_plank, C.floor_vct, C.floor}) do floors[c] = true end
	local dc = DEC.decorate({
		D = D, NL = NL, STOREY = STOREY, cell = cell, level_base = level_base, setc = setc, getc = getc, C = C,
		built = function(lv) return not excluded(lv) and lv <= TOP end, floors = floors, windowish = {W = true, G = true},
		style = function() return {lights = "panel"} end,
	})
	local parts = {}
	for k, v in pairs(dc) do parts[#parts + 1] = k .. "=" .. v end
	table.sort(parts)
	core.log("action", "[" .. MOD .. "] decor: " .. table.concat(parts, " "))

	vm:set_data(data)
	vm:set_param2_data(p2d)
	vm:write_to_map(true)   -- true = recalculate lighting

	for _, d in ipairs(elevator_doors) do
		local meta = core.get_meta(d.pos)
		meta:set_string("teb_floors", core.serialize(d.floors))
		meta:set_string("teb_name", d.name)
		meta:set_string("infotext", "Elevator " .. d.name .. " (right-click)")
	end

	for _, m in ipairs(signs_meta) do core.get_meta(m.pos):set_string("infotext", "Room " .. m.label) end
	core.log("action", ("[%s] room-number signs: %d of %d placed"):format(MOD, signs_placed, #(D.room_signs or {})))
	storage:set_string("room_signs_placed", tostring(signs_placed))

	for id, pp in pairs(placed_pois) do
		local meta = core.get_meta(pp.node)
		meta:set_string("teb_poi", id)
		local p = POI.get(id)
		meta:set_string("infotext", (p and p.title or id) .. "\n(right-click for information)")
	end
	storage:set_string("pois", core.serialize(placed_pois))
	placed_cache = placed_pois
	origin_cache = origin

	local front_pos = {x = ox + ENTRANCE_X, y = oy + 1, z = oz - (front + 6)}
	storage:set_string("origin", core.serialize(origin))
	storage:set_string("front", core.serialize(front_pos))
	core.log("action", ("[%s] built at %s in %.1f s"):format(MOD, core.pos_to_string(origin),
		(core.get_us_time() - t0) / 1e6))
	return front_pos
end

local building = false
local function build_at(origin, on_done)
	if building then return false, "A build is already running." end
	building = true
	local minp = {x = origin.x - MARGIN, y = origin.y - 10, z = origin.z - (D.depth - 1) - MARGIN}
	local maxp = {x = origin.x + D.width - 1 + MARGIN, y = origin.y + 48, z = origin.z + MARGIN}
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
			dofile(MP .. "/debug_render.lua")(minp, maxp, origin, levels, sections, PREFIX)
		end
		if not ok then core.log("error", "[" .. MOD .. "] build failed: " .. tostring(res)) end
		if on_done then on_done(ok, res) end
	end)
	end)
	return true
end

-- Place the building so that the given position is on the front walk, facing the main entrance.
local function origin_for(pos)
	local front = south_edge(2, ENTRANCE_X)
	return {
		x = math.floor(pos.x + 0.5) - ENTRANCE_X,
		y = math.floor(pos.y + 0.5) - 1,
		z = math.floor(pos.z + 0.5) + front + 6,
	}
end

-- fixed_origin: build there and leave the player where they are (used when another WEVE building is next door)
local function build_for_player(name, fixed_origin)
	local player = core.get_player_by_name(name)
	if not player then return false, "Player not found." end
	local origin = fixed_origin or origin_for(player:get_pos())
	weve.claims.teb = origin
	core.chat_send_player(name, "Building the Thompson Engineering Building... (this takes a few seconds)")
	return build_at(origin, function(ok, res)
		if not ok then
			core.chat_send_player(name, "Build failed, see debug.txt: " .. tostring(res))
			return
		end
		storage:set_string("built", "1")
		storage:set_string("build_rev", BUILD_REV)
		local p = core.get_player_by_name(name)
		if p and not fixed_origin then
			p:set_pos(res)
			p:set_look_horizontal(0)   -- face north, towards the entrance
			core.chat_send_player(name, "Done. Main entrance is ahead of you. /teb_tp brings you back here, /teb_go lists points of interest.")
		else
			core.chat_send_player(name, "The Thompson Engineering Building is ready next door. Use /weve or /teb_tp to go there.")
		end
	end)
end

local function teleport_front(name)
	local front = core.deserialize(storage:get_string("front"))
	local p = core.get_player_by_name(name)
	if not front or not p then return false, "The Thompson Engineering Building has not been built in this world yet." end
	p:set_pos(front)
	p:set_look_horizontal(0)
	return true, "Welcome to TEB. /teb_go lists points of interest."
end

weve.register({
	id = "teb", title = "Thompson Engineering Building (TEB)", width = D.width,
	offset = {x = -9, z = -114}, covers = covers,
	get_origin = function() return core.deserialize(storage:get_string("origin")) end,
	tp = teleport_front,
	locate = hud_locate, outside = hud_outside,
})

-- no chairs in hallways (WEVE-108): clear any hallway desk a world kept from an older build
F.register_seat_cleanup(D, level_base, function() return origin_cache end)


----------------------------------------------------------------------------
-- Sprint review check spots: /weve_changes lists them, /weve_goto <n> teleports to one.
-- Each spot is where a change (or a check) can be seen and screenshotted.
----------------------------------------------------------------------------
local function check_spots()
	local o = origin_cache
	if not o then return nil end
	local spots = {}
	-- HUD "you are here" check on every switchback half landing (WEVE-5)
	for _, s in ipairs(D.stairs) do
		local L = (s.axis == "z") and (s.z1 - s.z0 + 1) or (s.x1 - s.x0 + 1)
		local function pos(l, c)
			if s.axis == "z" then return c, s.z1 - l end
			return s.x1 - l, c
		end
		local lo, hi = s.lo + 1, math.min(s.hi + 1, TOP)
		while excluded(lo) do lo = lo + 1 end
		local cmid = math.floor((math.min(s.a[1], s.b[1]) + math.max(s.a[2], s.b[2])) / 2)
		for lv = lo, hi - 1 do
			local cx, cz = pos(L - 2, cmid)
			local lx, lz = pos(1, cmid)          -- look back down the flight
			spots[#spots + 1] = {
				label = ("HUD check: %s half landing above the %s"):format(s.name, D.levels[lv].name:lower()),
				pos = {x = o.x + cx, y = o.y + level_base(lv) + 4, z = o.z - cz},
				look = {x = o.x + lx, y = o.y + level_base(lv) + 4, z = o.z - lz},
			}
		end
	end
	-- doorways the mod opens into sealed rooms, now where the drawings show the door (WEVE-2):
	-- {level, x, z, room, dx, dz}, (dx, dz) pointing out of the room
	for _, d in ipairs({{2, 69, 18, "4", 0, -1}, {3, 69, 18, "203", 0, -1}, {4, 68, 19, "303", -1, 0},
	                    {5, 73, 14, "429", 0, 1}, {5, 68, 30, "401", -1, 0}, {5, 132, 35, "459", 0, -1}}) do
		local lv, x, z = d[1], d[2], d[3]
		spots[#spots + 1] = {
			label = ("Doorway moved to the drawn door: room %s (%s)"):format(d[4], D.levels[lv].name:lower()),
			pos = {x = o.x + x + d[5] * 2, y = o.y + level_base(lv) + 1, z = o.z - (z + d[6] * 2)},
			look = {x = o.x + x, y = o.y + level_base(lv) + 1, z = o.z - z},
		}
	end
	-- room-number signs (WEVE-3), one spot per sign: stand two blocks out from the wall, facing it
	for _, r in ipairs(D.room_signs or {}) do
		local lv, x, z, label, wx, wz, head = r[1], r[2], r[3], r[4], r[5], r[6], r[7]
		if not excluded(lv) and lv <= TOP then
			local h = head and 4 or 2
			spots[#spots + 1] = {
				label = ("Room sign %s (%s)"):format(label, D.levels[lv].name:lower()), room = label,
				pos = {x = o.x + x - wx * 2, y = o.y + level_base(lv) + 1, z = o.z - (z - wz * 2)},
				look = {x = o.x + x, y = o.y + level_base(lv) + h, z = o.z - z},
			}
		end
	end
	return spots
end

core.register_chatcommand("weve_changes", {
	description = "List the Sprint 1 change and check spots in TEB (use /weve_goto <number or room> to go to one)",
	func = function(name)
		local spots = check_spots()
		if not spots then return false, "TEB has not been built in this world yet." end
		local out, signs = {("%d spots - /weve_goto <number> goes to one, /weve_goto <room> goes to that room's sign:"):format(#spots)}, {}
		for i, sp in ipairs(spots) do
			if sp.room then signs[#signs + 1] = i
			else out[#out + 1] = ("  %d. %s"):format(i, sp.label) end
		end
		if #signs > 0 then
			out[#out + 1] = ("  %d-%d. Room-number signs (%d), e.g. /weve_goto 241"):format(signs[1], signs[#signs], #signs)
		end
		return true, table.concat(out, "\n")
	end,
})

core.register_chatcommand("weve_goto", {
	params = "<number>",
	description = "Teleport to a Sprint 1 change or check spot from /weve_changes",
	func = function(name, param)
		local spots = check_spots()
		if not spots then return false, "TEB has not been built in this world yet." end
		param = (param or ""):upper():gsub("%s", "")
		local i, sp
		for k, v in ipairs(spots) do
			if v.room == param then i, sp = k, v end
		end
		if not sp then i = tonumber(param); sp = i and spots[i] end
		if not sp then return false, ("Give a number from 1 to %d or a room number (see /weve_changes)."):format(#spots) end
		local p = core.get_player_by_name(name)
		if not p then return false, "Player not found." end
		-- land on the nearest clear spot: something solid underfoot and two free blocks for the player
		local function solid(q)
			local def = core.registered_nodes[core.get_node(q).name]
			return def == nil or def.walkable ~= false
		end
		core.load_area(vector.subtract(sp.pos, 4), vector.add(sp.pos, 4))
		local at
		for r = 0, 3 do
			for _, dy in ipairs({0, 1, -1, 2, -2, 3, -3}) do
				for dz = -r, r do
					for dx = -r, r do
						if not at and math.max(math.abs(dx), math.abs(dz)) == r then
							local q = vector.offset(sp.pos, dx, dy, dz)
							if solid(vector.offset(q, 0, -1, 0)) and not solid(q) and not solid(vector.offset(q, 0, 1, 0)) then
								at = q
							end
						end
					end
				end
			end
		end
		if not at then return false, ("%d: no clear floor found near %s"):format(i, core.pos_to_string(sp.pos)) end
		p:set_pos(at)
		local d = vector.subtract(sp.look, at)
		p:set_look_horizontal(core.dir_to_yaw(d))
		p:set_look_vertical(-math.atan2(d.y, math.sqrt(d.x * d.x + d.z * d.z)))
		return true, ("%d/%d: %s"):format(i, #spots, sp.label)
	end,
})

core.register_chatcommand("teb_build", {
	description = "Build the Thompson Engineering Building with its front walk at your position",
	privs = {server = true},
	func = function(name)
		local ok, err = build_for_player(name, weve.auto_origin("teb"))
		if not ok then return false, err end
		return true
	end,
})

core.register_chatcommand("teb_tp", {
	description = "Teleport to the front of the Thompson Engineering Building",
	func = teleport_front,
})

-- Automatic build: the first time someone joins a world with this mod enabled.
core.register_on_joinplayer(function(player)
	if not core.settings:get_bool(SET .. "autobuild", true) then return end
	local name = player:get_player_name()
	if storage:get_string("built") == "1" then
		-- built by an older revision: rebuild once in place
		local origin = core.deserialize(storage:get_string("origin"))
		if storage:get_string("build_rev") ~= BUILD_REV and origin then
			core.after(3, function()
				if storage:get_string("build_rev") == BUILD_REV or not core.get_player_by_name(name) then return end
				storage:set_string("build_rev", BUILD_REV)
				build_for_player(name, origin)
			end)
		end
		return
	end
	core.after(3, function()
		if storage:get_string("built") == "1" or not core.get_player_by_name(name) then return end
		storage:set_string("built", "1")
		build_for_player(name, weve.auto_origin("teb"))
	end)
end)

-- Optional headless build at a fixed origin (used for testing): thompson_engineering.build_at = x,y,z
local fixed = core.settings:get(SET .. "build_at")
if fixed and fixed ~= "" then
	local origin = core.string_to_pos(fixed)
	if origin then
		core.after(0, function()
			build_at(origin, function(ok, res)
				core.log("action", "[" .. MOD .. "] fixed build " .. (ok and "ok" or ("failed: " .. tostring(res))))
				if ok and core.settings:get_bool(SET .. "shutdown_after_build", false) then
					core.request_shutdown("teb test build finished")
				end
			end)
		end)
	end
end
