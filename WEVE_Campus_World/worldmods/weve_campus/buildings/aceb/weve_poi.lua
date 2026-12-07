-- WEVE points of interest for ACEB and SEB (FR-05, FR-06, FR-08, FR-09, WEVE-112), the same features TEB has:
-- information points in the building, /<id>_go to jump to one or read it without moving, and
-- /<id>_poi_reload to pick up new text without a rebuild.
--
-- Content lives in poi_content.lua next to this file, or <world>/<id>_poi_content.lua, which takes priority.
-- Unlike TEB, the information points are placed on their own once the building exists, so a world that was
-- built before this file existed gets them too, and a rebuild puts them back.
--
-- o: id ("aceb"), title, MOD, PREFIX, MP, D (plan data), cell(lv, cx, cz), level_base(lv), storage,
--    get_origin(), sounds (node sounds or nil)
return function(o)
	local P = {}
	local function n(s) return o.PREFIX .. s end
	local esc = core.formspec_escape
	local META = "weve_poi"

	local items, by_id = {}, {}
	function P.reload()
		local path = o.MP .. "/poi_content.lua"
		local wp = core.get_worldpath() .. "/" .. o.id .. "_poi_content.lua"
		local f = io.open(wp, "r")
		if f then f:close(); path = wp end
		local ok, res = pcall(dofile, path)
		if not ok or type(res) ~= "table" then
			core.log("error", "[" .. o.MOD .. "] could not load " .. path .. ": " .. tostring(res))
			return false, tostring(res)
		end
		items, by_id = res, {}
		for _, p in ipairs(items) do by_id[p.id] = p end
		return true, path
	end
	P.reload()
	function P.list() return items end
	function P.get(id) return by_id[id] end

	local placed = core.deserialize(o.storage:get_string("pois")) or {}
	function P.placed() return placed end

	local function level_name(lv) return o.D.levels[lv] and o.D.levels[lv].name or "" end

	local POI_FORM = o.MOD .. ":poi"
	local function show_poi(name, id)
		local p = P.get(id)
		if not p then return end
		local fs = {"formspec_version[4]size[10,9]",
			("label[0.4,0.6;%s]"):format(esc(p.title)),
			("label[0.4,1.1;%s]"):format(esc(level_name(p.level) .. (p.draft and "   -   DRAFT content, pending approval" or ""))),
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

	core.register_node(n("poi"), {
		description = "WEVE Information Point", drawtype = "nodebox",
		tiles = {"weve_poi_top.png", "weve_poi_top.png", "weve_poi.png"},
		paramtype = "light", light_source = 6, sunlight_propagates = true, is_ground_content = false,
		groups = {cracky = 3}, sounds = o.sounds,
		node_box = {type = "fixed", fixed = {{-0.25, -0.5, -0.25, 0.25, 0.25, 0.25}, {-0.4, 0.25, -0.4, 0.4, 0.4, 0.4}}},
		on_rightclick = function(pos, _, player)
			show_poi(player:get_player_name(), core.get_meta(pos):get_string(META))
		end,
	})

	-- Placement: an information point stands on a clear floor cell of its level, as close as possible to the
	-- planned spot, with a clear cell beside it for the visitor to stand on.
	local function is_air(pos) return core.get_node(pos).name == "air" end
	local function standable(pos)
		local below = core.get_node({x = pos.x, y = pos.y - 1, z = pos.z}).name
		return below ~= "air" and below ~= "ignore" and is_air(pos) and is_air({x = pos.x, y = pos.y + 1, z = pos.z})
	end
	local SIDES = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}}
	local function find_spot(p, org)
		local y = org.y + o.level_base(p.level) + 1
		local function world(cx, cz) return {x = org.x + cx, y = y, z = org.z - cz} end
		for r = 0, 6 do
			for dz = -r, r do
				for dx = -r, r do
					if math.max(math.abs(dx), math.abs(dz)) == r then
						local cx, cz = p.x + dx, p.z + dz
						if o.cell(p.level, cx, cz) == "." and standable(world(cx, cz)) then
							for _, s in ipairs(SIDES) do
								local sx, sz = cx + s[1], cz + s[2]
								if o.cell(p.level, sx, sz) == "." and standable(world(sx, sz)) then
									return world(cx, cz), world(sx, sz)
								end
							end
						end
					end
				end
			end
		end
	end

	local function label(node, p)
		local meta = core.get_meta(node)
		meta:set_string(META, p.id)
		meta:set_string("infotext", p.title .. "\n(right-click for information)")
	end

	-- Make sure every point of interest is standing. force: place them all again (after a rebuild).
	function P.place_all(force)
		local org = o.get_origin()
		if not org then return 0 end
		local made = 0
		for _, p in ipairs(items) do
			local rec = placed[p.id]
			local ok = false
			if rec and not force then
				core.load_area(rec.node)
				ok = core.get_node(rec.node).name == n("poi")
			end
			if not ok then
				local y = org.y + o.level_base(p.level)
				core.load_area({x = org.x + p.x - 7, y = y - 1, z = org.z - p.z - 7},
					{x = org.x + p.x + 7, y = y + 3, z = org.z - p.z + 7})
				local node, stand = find_spot(p, org)
				if node then
					core.set_node(node, {name = n("poi")})
					label(node, p)
					placed[p.id] = {node = node, stand = stand, level = p.level}
					made = made + 1
				else
					placed[p.id] = nil
					core.log("warning", "[" .. o.MOD .. "] no clear floor near POI " .. p.id)
				end
			end
		end
		-- forget points that are no longer in the content file
		for id in pairs(placed) do if not by_id[id] then placed[id] = nil end end
		o.storage:set_string("pois", core.serialize(placed))
		if made > 0 then core.log("action", ("[%s] placed %d information points"):format(o.MOD, made)) end
		return made
	end
	-- a world that was built before this existed: place the points once the map is up
	core.after(1, function() P.place_all(false) end)

	-- Quick navigation and the keyboard-accessible location list (FR-08, NFR-05): /<id>_go
	local GO_FORM = o.MOD .. ":go"
	local function show_go(name)
		local fs = {("formspec_version[4]size[11,%.2f]"):format(1.5 + #items * 0.9),
			"label[0.4,0.6;" .. esc(o.title .. " - points of interest") .. "]"}
		for i, p in ipairs(items) do
			local y = 1.1 + (i - 1) * 0.9
			if placed[p.id] then
				fs[#fs + 1] = ("button_exit[0.4,%.2f;1.5,0.75;go_%d;Go]"):format(y, i)
			end
			fs[#fs + 1] = ("button[2.0,%.2f;1.5,0.75;read_%d;Read]"):format(y, i)
			fs[#fs + 1] = ("label[3.7,%.2f;%s]"):format(y + 0.38, esc(p.title .. "  (" .. level_name(p.level) .. ")"))
		end
		core.show_formspec(name, GO_FORM, table.concat(fs))
	end

	-- face the information point, unless a wall stands just past it (ACEB elevators, WEVE-112): then face
	-- the direction with the longest clear view at eye height
	local function clear_run(from, d)
		local run = 0
		for k = 1, 10 do
			local q = {x = from.x + d.x * k, y = from.y + 1, z = from.z + d.z * k}
			local def = core.registered_nodes[core.get_node(q).name]
			if def and def.walkable ~= false then break end
			run = k
		end
		return run
	end
	local function look_yaw(pp)
		local d = vector.subtract(pp.node, pp.stand)
		d = {x = d.x, y = 0, z = d.z}
		if clear_run(pp.stand, d) >= 4 then return core.dir_to_yaw(d) end
		local best, best_run = d, -1
		for _, c in ipairs({{x = 1, y = 0, z = 0}, {x = -1, y = 0, z = 0}, {x = 0, y = 0, z = 1}, {x = 0, y = 0, z = -1}}) do
			local r = clear_run(pp.stand, c)
			if r > best_run then best, best_run = c, r end
		end
		return core.dir_to_yaw(best)
	end

	core.register_on_player_receive_fields(function(player, formname, fields)
		if formname ~= GO_FORM then return end
		local name = player:get_player_name()
		for i, p in ipairs(items) do
			if fields["read_" .. i] then show_poi(name, p.id); return true end
			if fields["go_" .. i] then
				local pp = placed[p.id]
				if pp then
					player:set_pos(pp.stand)
					player:set_look_horizontal(look_yaw(pp))
					core.chat_send_player(name, "You are at: " .. p.title .. ". Right-click the information point.")
				end
				return true
			end
		end
		return true
	end)

	core.register_chatcommand(o.id .. "_go", {
		description = "List " .. o.id:upper() .. " points of interest: jump to one, or read its information without moving",
		func = function(name)
			if not o.get_origin() then return false, "The " .. o.title .. " has not been built in this world yet." end
			P.place_all(false)
			show_go(name)
			return true
		end,
	})

	core.register_chatcommand(o.id .. "_poi_reload", {
		description = "Reload " .. o.id:upper() .. " point-of-interest text, images and links (no rebuild needed)",
		privs = {server = true},
		func = function()
			local ok, res = P.reload()
			if not ok then return false, "Could not load POI content: " .. res end
			P.place_all(false)
			for id, pp in pairs(placed) do
				local p = P.get(id)
				if p and core.get_node(pp.node).name == n("poi") then label(pp.node, p) end
			end
			return true, "POI content reloaded from " .. res
		end,
	})

	return P
end
