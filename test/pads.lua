--- pads.lua: a gamepad for the model of the game. Its buttons go through the real maps of the game and of the mod, and in photo mode through the graph of the mod.
return function(HERE, player, cv, maps, visible, game, fire, release)
	local function read(name) return io.open(HERE .. "/" .. name):read("*a") end
	local keys, graph = read("keys.xml"), read("pad.xml")
	local _, given = dofile(HERE .. "/keymaps.lua")(keys, read("profile.xml"))
	local raw, sent = { [2] = {}, [4] = {} }, {}
	for name, xbox, playstation in keys:gmatch('<action name="cinema_lenses_pad_(%w+)"[^>]-xboxpad="([%w_]+)" pspad="([%w_]+)"') do raw[2][name], raw[4][name] = xbox, playstation end
	do
		local nodes, edges = {}, {}
		for id, class, inputs in graph:gmatch('<Node Id="(%d+)" Class="([^"]+)"[^>]*>%s*<Inputs ([^>]*)/>') do nodes[id] = { class = class, key = inputs:match('Key="([%w_]+)"'), button = inputs:match('Button="(%w+)"'), isDown = inputs:match('IsDown="1"') ~= nil, isForPlayers = inputs:match('NonDevMode="1"') ~= nil } end
		for into, out, port in graph:gmatch('nodeIn="(%d+)" nodeOut="(%d+)" portIn="Call" portOut="(%w+)"') do
			local from, to = nodes[out], nodes[into]
			assert(from.class == "Input:Key" and from.isForPlayers and to.class == "UI:Functions:CinemaLensesKeys:Pad")
			assert(to.isDown == (port == "Pressed"), "a press and a release are swapped")
			sent[from.key .. port] = to.button
		end
	end
	local PHOTO_KEYS = { a = "e", b = "Escape", x = "x", y = "r", start = "m" }
	local pad = { given = given, raw = raw, fire = fire, down = {}, orphans = {}, got = {} }
	function pad.device(code) cv.wh_ui_InputDevice = code end
	function pad.set(button, isDown, code)
		cv.wh_ui_InputDevice = code or 2
		local key = raw[code == 16 and 4 or code or 2][button]
		local names = sent[key .. (isDown and "Pressed" or "Released")]
		assert(names == nil or names == button, "the graph sends " .. tostring(names) .. " for " .. button)
		if names and visible.CinemaLensesKeys then fire("CinemaLensesKeys", "OnPad", { [0] = button, [1] = isDown }) end
		if game.photo then
			if not isDown and PHOTO_KEYS[button] then release(PHOTO_KEYS[button]) end
			return
		end
		for _, action in ipairs(given(maps, key)) do
			if action:find("^cinema_lenses_") then player.OnAction(player, action, isDown and "press" or "release", isDown and 1 or 0)
			else
				pad.got[#pad.got + 1] = action .. (isDown and " press" or " release")
				if isDown then pad.down[action] = true elseif not pad.down[action] then pad.orphans[#pad.orphans + 1] = action else pad.down[action] = nil end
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
