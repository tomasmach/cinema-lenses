--- pads.lua: a gamepad for the model of the game. Its buttons go through the real maps of the game and of the mod, and in photo mode through the graph of the mod.
return function(HERE, player, cv, maps, visible, game, fire, release)
	local function read(name) return io.open(HERE .. "/" .. name):read("*a") end
	local keys, graph = read("keys.xml"), read("pad.xml")
	local _, given = dofile(HERE .. "/keymaps.lua")(keys, read("profile.xml"))
	local raw, sent = { [2] = {}, [4] = {} }, {}
	for name, xbox, playstation in keys:gmatch('<action name="cinema_lenses_pad_(%w+)"[^>]-xboxpad="([%w_]+)" pspad="([%w_]+)"') do raw[2][name], raw[4][name] = xbox, playstation end
	raw[2].view, raw[4].view = "xi_back", "pad_touch"
	do
		local nodes, isEnabled = {}, {}
		for id, class, inputs in graph:gmatch('<Node Id="(%d+)" Class="([^"]+)"[^>]*>%s*<Inputs ([^>]*)/>') do nodes[id] = { class = class, action = inputs:match('Action="([%w_:]+)"'), button = inputs:match('Button="(%w+)"'), isDown = inputs:match('IsDown="1"') ~= nil } end
		for into, out, port in graph:gmatch('nodeIn="(%d+)" nodeOut="(%d+)" portIn="Enable" portOut="(%w+)"') do
			assert(nodes[out].class == "UI:Action:Start" and port == "StartAction")
			isEnabled[into] = true
		end
		for into, out, port in graph:gmatch('nodeIn="(%d+)" nodeOut="(%d+)" portIn="Call" portOut="(%w+)"') do
			local from, to = nodes[out], nodes[into]
			assert(from.class == "Input:ActionMaps:ActionListener" and isEnabled[out] and to.class == "UI:Functions:CinemaLensesKeys:Pad")
			assert(to.isDown == (port == "Pressed"), "a press and a release are swapped")
			local button = from.action:match("^cinema_lenses_still_move:cinema_lenses_pad_(%w+)$")
			assert(raw[2][button] and raw[4][button], from.action)
			sent[button .. port] = to.button
		end
	end
	local PHOTO_KEYS = { a = "e", b = "Escape", x = "x", y = "r", start = "m" }
	local pad = { given = given, raw = raw, fire = fire, down = {}, orphans = {}, got = {}, hasSeen = {} }
	function pad.device(code) cv.wh_ui_InputDevice = code end
	function pad.set(button, isDown, code)
		cv.wh_ui_InputDevice = code or 2
		local key = raw[code == 16 and 4 or code or 2][button]
		local names = pad.isListening and sent[button .. (isDown and "Pressed" or "Released")]
		assert(not names or names == button, "the graph sends " .. tostring(names) .. " for " .. button)
		local wasBase, state = maps.photomode_base, {}
		for name, isOn in pairs(maps) do state[name] = isOn end
		local function report(isPress) if names and visible.CinemaLensesKeys then fire("CinemaLensesKeys", "OnPad", { [0] = button, [1] = isPress }) end end
		local function echo()
			for name, isOn in pairs(maps) do if (state[name] or false) ~= (isOn or false) then return report(true) end end
		end
		if isDown then pad.hasSeen[button] = nil end
		report(isDown)
		if game.photo then
			if isDown then pad.hasSeen[button] = wasBase and maps.photomode_base elseif PHOTO_KEYS[button] and pad.hasSeen[button] and maps.photomode_base then release(PHOTO_KEYS[button]) end
			echo()
			return
		end
		local before = {}
		for _, action in ipairs(given(maps, key)) do before[action] = true end
		for action in pairs(before) do
			if action:find("^cinema_lenses_") then player.OnAction(player, action, isDown and "press" or "release", isDown and 1 or 0)
			else
				pad.got[#pad.got + 1] = action .. (isDown and " press" or " release")
				if isDown then pad.down[action] = true elseif not pad.down[action] then pad.orphans[#pad.orphans + 1] = action else pad.down[action] = nil end
			end
		end
	end
	--- A map that comes on while the game deals with a button gets its press as well, even when it was the release.
	local set = pad.set
	function pad.set(button, isDown, code)
		local key = raw[code == 16 and 4 or code or 2][button]
		local before, wasPhoto = {}, game.photo
		for _, action in ipairs(given(maps, key)) do before[action] = true end
		set(button, isDown, code)
		if game.photo or wasPhoto then return end
		for _, action in ipairs(given(maps, key)) do
			if not before[action] then
				if action:find("^cinema_lenses_") then player.OnAction(player, action, "press", 1) else pad.got[#pad.got + 1] = action .. " press again" pad.down[action] = true end
			end
		end
	end
	function pad.stick(name, value, code)
		cv.wh_ui_InputDevice = code or 2
		for _, action in ipairs(given(maps, raw[code or 2][name])) do
			if action:find("^cinema_lenses_") then player.OnAction(player, action, "always", value) end
		end
	end
	return pad
end
