-- Test helper: renders the built area to PNGs in the world folder (elevations + one slice per floor).
-- Enabled with thompson_engineering.debug_render = true. Not needed for normal play.

local COLORS = {
	precast = {196, 190, 176}, panel = {52, 54, 58}, copper = {196, 98, 42}, soffit = {70, 72, 76},
	concrete = {165, 168, 170}, drywall = {240, 236, 226}, metal = {140, 145, 150}, paving = {178, 172, 160},
	ahu = {120, 135, 128}, floor = {205, 200, 190}, roof = {95, 95, 100}, grass = {92, 140, 60}, dirt = {120, 90, 60},
	window_stone = {60, 120, 150}, window_dark = {50, 100, 140}, curtain = {90, 170, 200}, skylight = {170, 210, 225},
	louvre = {150, 150, 120}, lamp = {255, 255, 170}, stair = {230, 0, 230}, step = {230, 0, 230}, solar = {30, 45, 110},
	rail = {255, 130, 0}, door = {210, 50, 50}, door_open = {210, 50, 50}, elevator = {255, 210, 0}, elevator_top = {255, 210, 0},
}

local function rgb(c) return 0xFF000000 + c[1] * 65536 + c[2] * 256 + c[3] end

return function(minp, maxp, origin, levels, sections, prefix)
	prefix = prefix or "amit_chakma_engineering:"
	local MOD = prefix:gsub(":$", "")
	local vm = core.get_voxel_manip()
	local emin, emax = vm:read_from_map(minp, maxp)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data = vm:get_data()
	local cache = {}
	local function color(cid)
		local c = cache[cid]
		if c then return c end
		local name = core.get_name_from_content_id(cid)
		local short = name:sub(1, #prefix) == prefix and name:sub(#prefix + 1)
		if name == "air" then c = false
		elseif short then c = COLORS[short] or {255, 0, 0}
		elseif name:find("grass") then c = COLORS.grass
		elseif name:find("dirt") then c = COLORS.dirt
		else c = {0, 0, 0} end
		cache[cid] = c
		return c
	end
	local dir = core.get_worldpath() .. "/aceb_render"
	core.mkdir(dir)
	local S = 3
	local function write(fname, w, h, getpx)
		local out = {}
		for py = 0, h * S - 1 do
			for px = 0, w * S - 1 do
				out[#out + 1] = getpx(math.floor(px / S), math.floor(py / S))
			end
		end
		core.safe_file_write(dir .. "/" .. fname, core.encode_png(w * S, h * S, out))
	end
	local SKY = rgb({200, 220, 255})
	local W = maxp.x - minp.x + 1
	local Dd = maxp.z - minp.z + 1
	local H = maxp.y - minp.y + 1
	-- elevation looking north (from the south) and looking south (from the north)
	for _, view in ipairs({{"south", minp.z, maxp.z, 1}, {"north", maxp.z, minp.z, -1}}) do
		write("elevation_" .. view[1] .. ".png", W, H, function(i, j)
			local x = view[1] == "south" and (minp.x + i) or (maxp.x - i)
			local y = maxp.y - j
			local depth = 0
			for z = view[2], view[3], view[4] do
				local c = color(data[area:index(x, y, z)])
				if c then
					local k = 1 - math.min(depth, 60) / 120
					return rgb({math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k)})
				end
				depth = depth + 1
			end
			return SKY
		end)
	end
	-- top view
	write("top.png", W, Dd, function(i, j)
		local x, z = minp.x + i, maxp.z - j
		for y = maxp.y, minp.y, -1 do
			local c = color(data[area:index(x, y, z)])
			if c then return rgb(c) end
		end
		return SKY
	end)
	-- one horizontal slice per floor, 2 blocks above the slab
	for lv, base in ipairs(levels) do
		local y = origin.y + base + 2
		write(("slice_%d.png"):format(lv), W, Dd, function(i, j)
			local x, z = minp.x + i, maxp.z - j
			local c = color(data[area:index(x, y, z)])
			if c then return rgb(c) end
			local below = color(data[area:index(x, y - 2, z)])
			return below and rgb({255, 255, 255}) or SKY
		end)
	end
	-- vertical sections: {name, axis = "x"|"z", at = world coord, from, to}
	for _, s in ipairs(sections or {}) do
		local w = s.to - s.from + 1
		local y0, y1 = origin.y - 8, origin.y + 34
		write("section_" .. s.name .. ".png", w, y1 - y0 + 1, function(i, j)
			local y = y1 - j
			local x, z
			if s.axis == "x" then x, z = s.at, s.from + i else x, z = s.from + i, s.at end
			local c = color(data[area:index(x, y, z)])
			return c and rgb(c) or rgb({255, 255, 255})
		end)
	end
	core.log("action", "[" .. MOD .. "] debug renders written to " .. dir)
end
