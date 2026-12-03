-- WEVE campus: the Amit Chakma, Spencer and Thompson Engineering Buildings in one mod.
--
-- buildings/<id>/ is a copy of each building mod (tools/sync.py makes it), so the buildings, how they join and
-- where they stand all come from the same floor-plan data as the separate mods. Each building is loaded with
-- weve_host set, which gives it this mod's path and a node prefix of its own (weve_campus:aceb_..., seb_...,
-- teb_...), its own settings (weve_campus.aceb_public_only, ...) and its own stored values.
--
-- If a separate building mod is enabled in the same world, that building is left to it and skipped here.
local MOD = core.get_current_modname()
local MP = core.get_modpath(MOD)
local storage = core.get_mod_storage()

local BUILDINGS = {
	{id = "aceb", mod = "amit_chakma_engineering"},
	{id = "seb", mod = "spencer_engineering"},
	{id = "teb", mod = "thompson_engineering"},
}

-- mod storage with every key prefixed, so the three buildings don't overwrite each other's values
local function prefixed_storage(pfx)
	return {
		get_string = function(_, k) return storage:get_string(pfx .. k) end,
		set_string = function(_, k, v) storage:set_string(pfx .. k, v) end,
	}
end

for _, b in ipairs(BUILDINGS) do
	if core.get_modpath(b.mod) then
		core.log("action", ("[%s] %s is enabled as its own mod; leaving %s to it"):format(MOD, b.mod, b.id:upper()))
	else
		rawset(_G, "weve_host", {
			name = MOD .. "_" .. b.id,
			path = MP .. "/buildings/" .. b.id,
			prefix = MOD .. ":" .. b.id .. "_",
			settings = MOD .. "." .. b.id .. "_",
			storage = prefixed_storage(b.id .. "."),
		})
		local ok, err = pcall(dofile, MP .. "/buildings/" .. b.id .. "/init.lua")
		rawset(_G, "weve_host", nil)
		if not ok then error(err, 0) end
	end
end
