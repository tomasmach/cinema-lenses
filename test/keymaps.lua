--- keymaps.lua PAK|XML-text: how the action maps of the game choose who gets a key. The order of the maps and their exclusive use are those of defaultProfile.xml.
local PRIORITY = { default = 1, noninteractive = 2, gameplay = 3, minigames = 5, cutscenes = 10, menu = 11, overlays = 12, cheats = 13, cheats_haste = 14, fader = 15, platform_interrupt = 16, platform_interrupt_active = 17 }
local GAME = { dialog = { priority = 5, isExclusive = true, keys = {} }, cutscene = { priority = 10, isExclusive = true, keys = {} }, fader = { priority = 15, isExclusive = true, keys = {} }, fader_fading = { priority = 15, isExclusive = true, keys = {} }, no_input = { priority = 15, isExclusive = true, keys = {} } }
return function(xml)
	local maps = {}
	for name, map in pairs(GAME) do maps[name] = map end
	for name, priority, exclusivity, body in xml:gmatch('<actionmap name="([%w_]+)" priority="([%w_]+)" exclusivity="(%d)">(.-)</actionmap>') do
		local map = { priority = assert(PRIORITY[priority], priority), isExclusive = exclusivity == "1", keys = {} }
		for action, key in body:gmatch('<action name="([%w_]+)"[^>]-keyboard="([%w_]+)"') do map.keys[key] = action end
		maps[name] = map
	end
	--- Actions a key gives while the maps in isOn are on: a map with exclusive use hides everything below it.
	return function(isOn, key)
		local floor, given = 0, {}
		for name, map in pairs(maps) do if isOn[name] and map.isExclusive then floor = math.max(floor, map.priority) end end
		for name, map in pairs(maps) do if isOn[name] and map.priority >= floor and map.keys[key] then given[#given + 1] = map.keys[key] end end
		return given
	end
end
