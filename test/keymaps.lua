--- keymaps.lua KEYS-XML [PROFILE-XML]: how the action maps of the game choose who gets a key or a button. The order of the maps and their exclusive use are those of
--- defaultProfile.xml. With that file every map of the game is there, without it only the ones that matter to the keys of the mod.
local PRIORITY = { default = 1, noninteractive = 2, gameplay = 3, minigames_ignore_weapon = 4, minigames = 5, minigames_over = 6, apse_base = 7, apse = 8, modal_dialog = 9, cutscenes = 10, menu = 11, overlays = 12, cheats = 13, cheats_haste = 14, fader = 15, platform_interrupt = 16, platform_interrupt_active = 17, pure_include = 0 }
local GAME = { dialog = { priority = 5, isExclusive = true, keys = {} }, cutscene = { priority = 10, isExclusive = true, keys = {} }, fader = { priority = 15, isExclusive = true, keys = {} }, fader_fading = { priority = 15, isExclusive = true, keys = {} }, no_input = { priority = 15, isExclusive = true, keys = {} } }
return function(xml, profile)
	local maps = {}
	for name, map in pairs(GAME) do maps[name] = map end
	local function read(text)
		text = text:gsub("<!%-%-.-%-%->", ""):gsub("(<actionmap [^>]-)%s*/>", "%1></actionmap>")
		for name, priority, exclusivity, body in text:gmatch('<actionmap name="([%w_]+)" priority="([%w_]+)" exclusivity="(%d)">(.-)</actionmap>') do
			local map = { priority = assert(PRIORITY[priority], priority), isExclusive = exclusivity == "1", keys = {}, buttons = {}, includes = {} }
			for other in body:gmatch('<include actionmap="([%w_]+)"') do map.includes[#map.includes + 1] = other end
			for action, rest in body:gmatch('<action name="([%w_]+)"([^>]*)>') do
				local keyboard = rest:match('keyboard="([%w_]+)"')
				if keyboard and keyboard ~= "_keybinds_ref_" then map.keys[keyboard] = action end
				for _, device in ipairs({ "xboxpad", "pspad" }) do
					local button = rest:match(device .. '="([%w_]+)"')
					if button then map.buttons[button] = map.buttons[button] or {} table.insert(map.buttons[button], action) end
				end
			end
			maps[name] = map
		end
	end
	if profile then read(profile) end
	read(xml)
	local function floorOf(isOn)
		local floor = 0
		for name, map in pairs(maps) do if isOn[name] and map.isExclusive then floor = math.max(floor, map.priority) end end
		return floor
	end
	--- Actions a key gives while the maps in isOn are on: a map with exclusive use hides everything below it.
	return function(isOn, key)
		local floor, given = floorOf(isOn), {}
		for name, map in pairs(maps) do if isOn[name] and map.priority >= floor and map.keys[key] then given[#given + 1] = map.keys[key] end end
		return given
	end, function(isOn, button)
		local floor, given = floorOf(isOn), {}
		local function collect(map)
			for _, action in ipairs(map.buttons and map.buttons[button] or {}) do given[#given + 1] = action end
			for _, other in ipairs(map.includes or {}) do collect(assert(maps[other], other)) end
		end
		for name, map in pairs(maps) do if isOn[name] and map.priority >= floor then collect(map) end end
		table.sort(given)
		return given
	end
end
