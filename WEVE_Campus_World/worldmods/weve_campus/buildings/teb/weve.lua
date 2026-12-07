-- Western Engineering Virtual Explorer (WEVE): shared building registry, campus layout and building selector (FR-03).
-- Each building mod ships an identical copy of this file; the first one loaded creates the registry
-- and the /weve command, later ones reuse it.
--
-- Campus layout: every building registers an `offset` (world blocks) from a common campus anchor, taken
-- from the Facilities drawings: ACEB and SEB share one frame (they are one connected complex), and TEB
-- sits at (-9, -114) from it, where the second-floor bridge TA.235 reaches the Claudette MacKay-Lassonde
-- Pavilion. Whichever building is built first fixes the anchor; the others are placed relative to it.
local weve = rawget(_G, "weve")
if weve then return weve end

weve = {buildings = {}, claims = {}, queue = {}, busy = false}
rawset(_G, "weve", weve)

function weve.register(def)
	weve.buildings[#weve.buildings + 1] = def
	table.sort(weve.buildings, function(a, b) return a.title < b.title end)
end

function weve.find(id)
	for _, b in ipairs(weve.buildings) do
		if b.id == id then return b end
	end
end

local function origin_of(b) return b.get_origin() or weve.claims[b.id] end

-- Where to build `self_id` so it lines up with WEVE buildings already built (or being built).
-- Returns nil when this is the first building in the world.
function weve.auto_origin(self_id)
	local me = weve.find(self_id)
	if not me or not me.offset then return nil end
	for _, b in ipairs(weve.buildings) do
		local o = b.id ~= self_id and b.offset and origin_of(b)
		if o then
			return {x = o.x - b.offset.x + me.offset.x, y = o.y, z = o.z - b.offset.z + me.offset.z}
		end
	end
end

-- True when world column (x, z) belongs to another WEVE building's footprint; site clearing skips it.
function weve.owned_by_other(self_id, x, z)
	for _, b in ipairs(weve.buildings) do
		if b.id ~= self_id and b.covers then
			local o = origin_of(b)
			if o and b.covers(o, x, z) then return true end
		end
	end
	return false
end

-- Builds run one at a time: two VoxelManip jobs over overlapping areas would otherwise undo each other.
function weve.enqueue(job)
	weve.queue[#weve.queue + 1] = job
	weve.next_job()
end

function weve.next_job()
	if weve.busy or #weve.queue == 0 then return end
	weve.busy = true
	local job = table.remove(weve.queue, 1)
	job(function()
		weve.busy = false
		core.after(0, weve.next_job)
	end)
end

local FORM = "weve:select"
function weve.show(name)
	local list = weve.buildings
	local fs = {("formspec_version[4]size[9,%.2f]"):format(1.6 + #list * 1.0),
		"label[0.5,0.6;Western Engineering Virtual Explorer - choose a building]"}
	for i, b in ipairs(list) do
		local label = b.title .. (b.get_origin() and "" or "  (not built yet)")
		fs[#fs + 1] = ("button_exit[0.5,%.2f;8,0.85;b_%d;%s]"):format(1.1 + (i - 1) * 1.0, i, core.formspec_escape(label))
	end
	core.show_formspec(name, FORM, table.concat(fs))
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORM then return end
	local name = player:get_player_name()
	for i, b in ipairs(weve.buildings) do
		if fields["b_" .. i] then
			local _, msg = b.tp(name)
			if msg then core.chat_send_player(name, msg) end
		end
	end
	return true
end)

core.register_chatcommand("weve", {
	description = "Western Engineering Virtual Explorer: choose a building to visit",
	func = function(name) weve.show(name); return true end,
})

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	core.after(6, function()
		if core.get_player_by_name(name) then
			core.chat_send_player(name, "Western Engineering Virtual Explorer: type /weve to choose a building.")
		end
	end)
end)

----------------------------------------------------------------------------
-- "You are here" readout for the whole campus (FR-07, WEVE-111).
-- One HUD line per player, shared by every building: each building's register() def can give
-- locate(pos) -> text when pos is inside it, and outside(pos) -> text when pos is just outside it.
-- Inside wins over outside, so walking from one building into the next (ACEB-SEB corridors, the
-- TA.235 bridge) switches the name straight away instead of keeping the building you came from.
----------------------------------------------------------------------------

-- Builds locate/outside for a building. o: title, D (plan data), cell(lv, cx, cz) (" " = not built),
-- storey, get_origin(), go (chat command for its points of interest), pois() -> {id = {node, level}},
-- poi_title(id) -> title or nil, title_at(lv, cx, cz) -> another name for that part of the building, or nil.
function weve.make_locator(o)
	local function plan(pos)
		local org = o.get_origin()
		if not org then return end
		local cx = math.floor(pos.x + 0.5) - org.x
		local cz = org.z - math.floor(pos.z + 0.5)
		local ry = math.floor(pos.y + 0.5) - org.y
		return cx, cz, ry, math.floor((ry - 1) / o.storey) + 2
	end
	local function locate(pos)
		local cx, cz, _, lv = plan(pos)
		if not cx or lv < 1 or lv > #o.D.levels or o.cell(lv, cx, cz) == " " then return end
		-- a building can name part of itself differently (SEB: the Claudette MacKay-Lassonde Pavilion, which
		-- the TA.235 bridge from TEB walks straight into)
		local text = ((o.title_at and o.title_at(lv, cx, cz)) or o.title) .. "  |  " .. o.D.levels[lv].name
		local best, bd
		for id, pp in pairs(o.pois and o.pois() or {}) do
			if pp.level == lv then
				local d = vector.distance(pos, pp.node)
				if d < 14 and (not bd or d < bd) then best, bd = id, d end
			end
		end
		local title = best and o.poi_title(best)
		if title then text = text .. "  |  Near: " .. title end
		return text
	end
	-- within 12 blocks of the ground floor's walls: the text, and how far away the building is
	local function outside(pos)
		local cx, cz, ry = plan(pos)
		if not cx or ry <= -3 or ry >= 40 then return end
		for r = 0, 12 do
			for dz = -r, r do
				for dx = -r, r do
					if math.max(math.abs(dx), math.abs(dz)) == r and o.cell(2, cx + dx, cz + dz) ~= " " then
						return "Outside the " .. o.title .. "  |  /" .. o.go .. " for points of interest, /weve for buildings", r
					end
				end
			end
		end
	end
	return locate, outside
end

-- HUD text for a position: the building it is in, or else the nearest building it is just outside of.
function weve.where(pos)
	for _, b in ipairs(weve.buildings) do
		local t = b.locate and b.locate(pos)
		if t then return t end
	end
	local best, bd = "", nil
	for _, b in ipairs(weve.buildings) do
		local t, d = nil, nil
		if b.outside then t, d = b.outside(pos) end
		if t and (not bd or d < bd) then best, bd = t, d end
	end
	return best
end

local huds, hud_timer = {}, 0
core.register_globalstep(function(dtime)
	hud_timer = hud_timer + dtime
	if hud_timer < 0.5 then return end
	hud_timer = 0
	for _, player in ipairs(core.get_connected_players()) do
		local text = weve.where(player:get_pos())
		local name = player:get_player_name()
		local h = huds[name]
		if not h then
			if text ~= "" then
				huds[name] = {id = player:hud_add({type = "text", hud_elem_type = "text",
					-- bottom centre, just above the hearts and hotbar: the top-left corner is where
					-- the chat log prints, and the two overlapped (WEVE-111)
					position = {x = 0.5, y = 1}, offset = {x = 0, y = -150}, alignment = {x = 0, y = -1},
					number = 0xFFFFFF, text = text}), text = text}
			end
		elseif h.text ~= text then
			player:hud_change(h.id, "text", text)
			h.text = text
		end
	end
end)
core.register_on_leaveplayer(function(player) huds[player:get_player_name()] = nil end)

return weve
