-- Minimal stubbed Luanti API: loads weve_campus, runs /seb_build, then dumps the voxels it wrote.
-- Usage: texlua run.lua <path to weve_campus> <out file>
local MP, OUT = arg[1], arg[2]
unpack = unpack or table.unpack
loadstring = loadstring or load

local function noop() end
local cids, names = {["air"] = 0}, {[0] = "air"}
local nextid = 1
local function cid(name)
	if not cids[name] then cids[name] = nextid; names[nextid] = name; nextid = nextid + 1 end
	return cids[name]
end
local MAP = {}              -- key "x,y,z" -> {cid, p2}
local function key(x, y, z) return x .. "," .. y .. "," .. z end
local defs, commands, joins, afterq = {}, {}, {}, {}
local store = {}

vector = {}
function vector.new(a, b, c) if type(a) == "table" then return {x = a.x, y = a.y, z = a.z} end return {x = a, y = b, z = c} end
function vector.offset(p, x, y, z) return {x = p.x + x, y = p.y + y, z = p.z + z} end
function vector.add(a, b) return {x = a.x + b.x, y = a.y + b.y, z = a.z + b.z} end
function vector.distance(a, b) return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2) end
function vector.round(p) return {x = math.floor(p.x + 0.5), y = math.floor(p.y + 0.5), z = math.floor(p.z + 0.5)} end
function vector.copy(p) return {x = p.x, y = p.y, z = p.z} end
function vector.subtract(a, b) return {x = a.x - b.x, y = a.y - b.y, z = a.z - b.z} end
function vector.equals(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end
setmetatable(vector, {__index = function() return function(a) return a end end})

VoxelArea = {}
VoxelArea.__index = VoxelArea
function VoxelArea:new(o)
	o = setmetatable(o, VoxelArea)
	local e, E = o.MinEdge, o.MaxEdge
	o.ystride = E.x - e.x + 1
	o.zstride = o.ystride * (E.y - e.y + 1)
	return o
end
function VoxelArea:index(x, y, z)
	local e = self.MinEdge
	return (z - e.z) * self.zstride + (y - e.y) * self.ystride + (x - e.x) + 1
end
function VoxelArea:position(i)
	i = i - 1
	local e = self.MinEdge
	local z = i // self.zstride; i = i % self.zstride
	local y = i // self.ystride; local x = i % self.ystride
	return {x = x + e.x, y = y + e.y, z = z + e.z}
end
function VoxelArea:contains(x, y, z)
	local e, E = self.MinEdge, self.MaxEdge
	return x >= e.x and x <= E.x and y >= e.y and y <= E.y and z >= e.z and z <= E.z
end
function VoxelArea:iterp(a, b)
	local list = {}
	for z = a.z, b.z do for y = a.y, b.y do for x = a.x, b.x do list[#list + 1] = self:index(x, y, z) end end end
	local i = 0
	return function() i = i + 1; return list[i] end
end

local function voxel_manip()
	local vm = {}
	local emin, emax
	local data, p2 = {}, {}
	function vm:read_from_map(a, b) emin, emax = vector.new(a), vector.new(b); return emin, emax end
	function vm:get_data() return setmetatable({}, {__index = function(_, i) local d = data[i]; return d or 0 end, __newindex = function(_, i, v) data[i] = v end}) end
	function vm:get_param2_data() return setmetatable({}, {__index = function(_, i) return p2[i] or 0 end, __newindex = function(_, i, v) p2[i] = v end}) end
	function vm:set_data(d) end
	function vm:set_param2_data(d) end
	function vm:write_to_map()
		local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
		for i, v in pairs(data) do
			local p = area:position(i)
			MAP[key(p.x, p.y, p.z)] = {v, p2[i] or 0}
		end
	end
	function vm:update_liquids() end
	function vm:calc_lighting() end
	return vm
end

local function ser(v)
	if type(v) == "table" then
		local parts = {}
		for k, x in pairs(v) do parts[#parts + 1] = "[" .. (type(k) == "string" and ("%q"):format(k) or tostring(k)) .. "]=" .. ser(x) end
		return "{" .. table.concat(parts, ",") .. "}"
	elseif type(v) == "string" then return ("%q"):format(v) end
	return tostring(v)
end

local player = {
	pos = {x = 0, y = 1, z = 0},
	get_pos = function(self) return self.pos end, set_pos = function(self, p) self.pos = p end,
	get_player_name = function() return "tester" end,
}
setmetatable(player, {__index = function() return noop end})

core = {
	CONTENT_AIR = 0, CONTENT_IGNORE = 127,
	register_node = function(name, def) defs[name] = def; cid(name) end,
	get_content_id = function(name) return cid(name) end,
	get_name_from_content_id = function(id) return names[id] end,
	log = function(_, msg) if msg then io.stderr:write(msg .. "\n") end end,
	get_us_time = function() return math.floor(os.clock() * 1e6) end,
	settings = {get_bool = function(_, _, d) return d end, get = function() return nil end},
	get_mod_storage = function() return {get_string = function(_, k) return store[k] or "" end, set_string = function(_, k, v) store[k] = v end} end,
	get_current_modname = function() return "weve_campus" end,
	get_modpath = function(m) if m == "weve_campus" then return MP end return nil end,
	get_worldpath = function() return "/tmp" end,
	register_chatcommand = function(name, def) commands[name] = def end,
	register_on_joinplayer = function(f) joins[#joins + 1] = f end,
	after = function(t, f, ...) afterq[#afterq + 1] = {f, {...}} end,
	dir_to_facedir = function(d)
		if math.abs(d.x) > math.abs(d.z) then return d.x < 0 and 3 or 1 end
		return d.z < 0 and 2 or 0
	end,
	dir_to_yaw = function() return 0 end,
	serialize = function(v) return "return " .. ser(v) end,
	deserialize = function(s) if not s or s == "" then return nil end return load(s)() end,
	pos_to_string = function(p) return ("(%d,%d,%d)"):format(p.x, p.y, p.z) end,
	string_to_pos = function() return nil end,
	get_voxel_manip = voxel_manip,
	emerge_area = function(a, b, cb) cb(nil, nil, 0) end,
	load_area = noop,
	get_meta = function() return {set_string = noop, get_string = function() return "" end, set_int = noop, get_int = function() return 0 end} end,
	get_node = function(p) local m = MAP[key(p.x, p.y, p.z)]; return {name = m and names[m[1]] or "air", param2 = m and m[2] or 0} end,
	swap_node = function(p, n) MAP[key(p.x, p.y, p.z)] = {cid(n.name), n.param2 or 0} end,
	set_node = function(p, n) MAP[key(p.x, p.y, p.z)] = {cid(n.name), n.param2 or 0} end,
	remove_node = function(p) MAP[key(p.x, p.y, p.z)] = nil end,
	get_player_by_name = function() return player end,
	get_connected_players = function() return {player} end,
	formspec_escape = function(s) return s end,
}
setmetatable(core, {__index = function(_, k) return noop end})
minetest = core
default = nil

dofile(MP .. "/init.lua")

local function drain()
	local n = 0
	while #afterq > 0 and n < 1000 do
		local q = afterq; afterq = {}
		for _, a in ipairs(q) do a[1](unpack(a[2])) end
		n = n + 1
	end
end
drain()
local cmd = arg[3] or "seb_build"
if cmd == "join" then
	-- simulate a world built by an older version: every building built, no build_rev
	for _, b in ipairs({"aceb", "seb", "teb"}) do commands[b .. "_build"].func("tester", "") end
	drain()
	for _, b in ipairs({"aceb", "seb", "teb"}) do store[b .. ".build_rev"] = nil end
	MAP = {}
	for _, f in ipairs(joins) do f(player) end
	drain()
	for _, b in ipairs({"aceb", "seb", "teb"}) do io.stderr:write(b .. " build_rev after join: " .. tostring(store[b .. ".build_rev"]) .. "\n") end
elseif cmd == "tps" then
	for _, b in ipairs({"aceb", "seb", "teb"}) do commands[b .. "_build"].func("tester", "") end
	drain()
	for _, b in ipairs({"aceb", "seb", "teb"}) do
		commands[b .. "_tp"].func("tester", ""); drain()
		local p = player.pos
		io.stderr:write(("TP %s %s %s %s\n"):format(b, p.x, p.y, p.z))
	end
else
	local ok, msg = commands[cmd].func("tester", "")
	io.stderr:write(("%s -> %s %s\n"):format(cmd, tostring(ok), tostring(msg)))
	drain()
end

local f = io.open(OUT, "w")
for k, v in pairs(MAP) do
	if v[1] ~= 0 then f:write(k, " ", names[v[1]], " ", v[2], "\n") end
end
f:close()
for _, b in ipairs({"aceb","seb","teb"}) do io.stderr:write("origin " .. b .. ": " .. tostring(store[b .. ".origin"]) .. "\n") end
io.stderr:write("build_rev: " .. tostring(store["seb.build_rev"]) .. "\n")
local wf = io.open(OUT .. ".walk", "w")
for name, def in pairs(defs) do
	local w = def.walkable ~= false
	local ob = def.on_rightclick ~= nil
	wf:write(name, " ", w and "1" or "0", " ", ob and "1" or "0", " ", tostring(def.drawtype), "\n")
end
wf:close()
