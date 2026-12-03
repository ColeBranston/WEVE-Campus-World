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

return weve
