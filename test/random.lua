--- random.lua HERE LANGUAGE HDR SEEDS STEPS: any keys and mouse events in any order, with short and long pauses, a dead movie, loads, F3 and F4. After every rest the
--- panel, the page of the game and the key maps must agree, and what photo mode or a frozen scene changed must be back when it ends.
local first, last = arg[4]:match("(%d+)%-(%d+)")
local steps = tonumber(arg[5]) or 400
local items, selected, dead = {}, nil, false
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesHands" then
		if FAULT and math.random() < FAULT then FAULTS = FAULTS + 1 error("a call of the movie fails") end
		if name == "SetWindow" then assert(a >= 1 and a <= 4 and c >= 0 and c <= 2) for _, v in ipairs({ d, e, f }) do assert(v == v and math.abs(v) < 1e5) end end
		return not dead and name == "IsReady" and "1" or nil
	end
	if element == "CinemaLensesPanel" then
		if FAULT and math.random() < FAULT then FAULTS = FAULTS + 1 error("a call of the movie fails") end
		if name == "ClearRows" or name == "Start" then PANEL_ROWS = 0 elseif name == "AddRow" then PANEL_ROWS = PANEL_ROWS + 1 assert(PANEL_ROWS <= 12) elseif name == "SetRow" or name == "ChooseRow" then assert(FAULT or a >= 0 and a < PANEL_ROWS, name .. " " .. a) end
		if name == "SetRow" then assert(e >= 0 and e <= 1, "from " .. e) assert(c >= 0 and (d == -1 or d >= 0 and d <= 1), "share " .. c .. " mark " .. d) end
		return not dead and name == "IsReady" and "1" or nil
	end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d, min = e, max = f }
	elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {} elseif name == "SelectButton" then selected = a
	elseif name == "SetChoice" and items[a] then items[a].v = c elseif name == "SetValue" and items[a] then items[a].v = math.max(items[a].min, math.min(items[a].max, c))
	elseif name == "SetInput" and items[selected] then local i = items[selected]; i.v = i.v + (i.max - i.min) / 20 COMMANDS.event("Menu", "OnInteractiveValue", selected, i.v)
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
ALONE_RUN = function(commands, game, visible, clips, maps, cv, fx, engine)
	COMMANDS = commands
	local M = CinemaLenses
	local keys = { "q", "e", "r", "t", "t", "x", "m", "o", "w", "n", "Left", "Right", "Up", "Down", "Left", "Right", "Escape", "Control" }
	local buttons = { "up", "down", "left", "right", "a", "b", "x", "y", "lb", "rb", "lb", "rb", "lt", "rt", "l3", "start", "start", "view" }
	local events = { "tab", "row", "place", "step", "wheel", "place", "row", "part" }
	local function check(ok, what) if not ok then error(what .. " | seed " .. SEED .. " step " .. STEP .. " | photo " .. tostring(game.photo) .. " page " .. tostring(game.menu) .. " shown " .. tostring(visible.CinemaLensesPanel) .. " hidden " .. tostring(M.panel.isHidden) .. " edit " .. tostring(M.edit ~= nil) .. " done: " .. table.concat(DONE, " ", math.max(1, #DONE - 25)), 0) end end
	local opened, photos, away = 0, 0, 0
	FAULT, FAULTS = tonumber(os.getenv("FAULT")), 0
	local dragged = 0
	for seed = tonumber(first), tonumber(last) do
		SEED, DONE = seed, {}
		math.randomseed(seed)
		local pick = function(t) return t[math.random(#t)] end
		local function act(name, ...) DONE[#DONE + 1] = table.concat({ name, ... }, ":") if TRACE then print(DONE[#DONE], "page", game.menu, "camera", maps.photomode_camera, "root", clips["Menu._root"], "edit", M.edit ~= nil, M.handedBack and M.handedBack.at, "hints", clips["hud.Hints"]) end local ok, err = pcall(commands[name], ...) check(ok, "error " .. tostring(err)) end
		for step = 1, steps do
			TRACE = os.getenv("TRACE") and tonumber(os.getenv("TRACE")) == seed and step > tonumber(os.getenv("FROM"))
			STEP = step
			local dice = math.random()
			if not game.photo and not M.still then
				if dice < 0.5 then act("frame", 3) act("frame", 60) commands.snapshot() if dice < 0.3 then act("enter") act("frame", 3) else act("down", "F3") end else act("frame", 2) end
			elseif dice < 0.2 then
				local button, code = pick(buttons), pick({ "2", "4" })
				act("pad", button, "true", code) act("frame", pick({ 1, 1, 2, 3, 30, 70 })) act("pad", button, "false", code)
			elseif dice < 0.55 then
				local k = M.still and math.random() < 0.3 and pick({ "F1", "F1", "x", "WheelUp", "WheelDown" }) or pick(keys)
				act("down", k) act("frame", pick({ 1, 1, 2, 3, 30, 70 })) act("up", k)
			elseif dice < 0.75 and visible.CinemaLensesPanel then local what = pick(events) act("event", "CinemaLensesPanel", "OnPanel", what, math.random(0, 13), what == "place" and math.random() or what == "part" and math.random(0, 3) or pick({ -1, 1 }))
			elseif dice < 0.77 and visible.CinemaLensesPanel then
				if math.random() < 0.6 then for i, one in ipairs(M.panel.tabs) do if M.panel.tabName ~= "windows" then act("event", "CinemaLensesPanel", "OnPanel", "tab", i - 1) act("frame", 1) end end end
				local x, y = math.random(0, 1920), math.random(0, 1080)
				act("event", "CinemaLensesPanel", "OnPointer", "move", x, y, tostring(x > 1300)) act("event", "CinemaLensesPanel", "OnPointer", pick({ "down", "down", "up", "move" }), x, y, tostring(x > 1300))
				for _ = 1, math.random(0, 5) do x, y = x + math.random(-90, 90), y + math.random(-90, 90) act("event", "CinemaLensesPanel", "OnPointer", "move", x, y, tostring(x > 1300)) act("frame", math.random(0, 2)) end
				if math.random() < 0.7 then act("event", "CinemaLensesPanel", "OnPointer", "up", x, y, tostring(x > 1300)) end
			elseif M.edit and dice < 0.7 then
				act("event", "CinemaLensesWindows", "OnMouse", math.random(0, 1920), math.random(0, 1080)) act("event", "CinemaLensesWindows", "OnButton", math.random(1, 2), pick({ "true", "false" })) act("event", "CinemaLensesWindows", "OnWheel", pick({ -1, 1 }))
			elseif dice < 0.783 then act("down", "F4") elseif dice < 0.79 then act("down", "F2") elseif dice < 0.8 then act("down", "F3")
			elseif dice < 0.805 then dead = true elseif dice < 0.83 then dead = false
			elseif dice < 0.835 then cv.g_language = pick({ "Czech", "English", "German" })
			elseif dice < 0.837 then act("load") if game.photo then act("leave") end
			else act("frame", pick({ 1, 2, 5, 20 })) end
			for _, shot in ipairs(game.shots) do check(shot == "clean", "a photo with the panel in it") end
			check(not M.lastError, "error " .. tostring(M.lastError))
			if step % 12 == 0 then
				act("frame", 90)
				check(not M.lastError, "error " .. tostring(M.lastError))
				local P = M.panel
				check(not visible.CinemaLensesHands or M.edit or visible.CinemaLensesPanel and P.tabName == "windows", "handles outside of the tab and the editor")
				if visible.CinemaLensesHands then dragged = dragged + 1 end
				check(M.hands.grab == nil or visible.CinemaLensesHands or M.hands.isBroken, "a drag without handles")
				for _, w in ipairs(M.windows) do check(w.width >= 0 and w.width <= 100 and w.height >= 0 and w.height <= 100 and w.feather >= 0 and w.feather <= 100 and math.abs(w.x) <= 100 and math.abs(w.y) <= 100 and math.abs(w.rotation) <= 90, "a window behind the ends of its sliders") end
				if game.photo and not M.still then
					local wanted = game.menu and not P.isBroken and not P.isHidden and not P.isAway and not M.edit
					check(visible.CinemaLensesPanel == wanted or not visible.CinemaLensesPanel and not wanted, "the panel and the page differ")
					if wanted then opened = opened + 1 local hasPad = M.pad.Device() ~= nil check((maps.photomode_base or false) == hasPad and not maps.photomode_menu and not maps.photomode_camera and (maps.cinema_lenses_still_move or false) ~= hasPad and not clips["Menu._root"], "keys of the open panel, base " .. tostring(maps.photomode_base) .. " menu " .. tostring(maps.photomode_menu) .. " camera " .. tostring(maps.photomode_camera) .. " ours " .. tostring(maps.cinema_lenses_still_move) .. " root " .. tostring(clips["Menu._root"]) .. " gamepad " .. tostring(hasPad))
					elseif P.isAway and not M.edit then away = away + 1 check(maps.photomode_base and maps.photomode_camera and not maps.photomode_menu and not maps.cinema_lenses_still_move and not clips["Menu._root"] and clips["hud.Hints"], "keys of the panel put away by Escape")
					elseif not M.edit then check(maps.photomode_base, "the game has no keys") check(not maps.cinema_lenses_still_move, "the map of the frozen scene stays on") check(game.menu or clips["Menu._root"] and clips["hud.Hints"] and maps.photomode_camera, "camera mode, root " .. tostring(clips["Menu._root"]) .. " hints " .. tostring(clips["hud.Hints"]) .. " map " .. tostring(maps.photomode_camera) .. " handed back " .. tostring(M.handedBack and M.handedBack.at or M.handedBack)) end
					if game.menu and P.isBroken and not M.edit then check(clips["Menu._root"], "the page of the game is invisible") end
				elseif not game.photo then
					check(clips["Menu._root"] and clips["hud.Hints"], "a part of the interface stays hidden")
					check(M.still or not visible.CinemaLensesPanel and not maps.photomode_base and not maps.photomode_menu and not maps.photomode_camera and not maps.cinema_lenses_still_move, "maps after photo mode")
					if M.still then check((visible.CinemaLensesPanel or false) == (M.still.menu == M.menus.panel), "menu of the frozen scene") end
				end
			end
		end
		photos = photos + #game.shots
		game.shots = {}
		dead = false
		if M.still then act("down", "F3") end
		if game.photo then act("leave") end
		act("frame", 5)
		act("frame", 60)
		for n, t in pairs({ c = cv, f = fx, e = engine }) do
			for k, v in pairs(t) do
				local before = SNAP[n .. k]
				if type(v) == "number" and before and k ~= "wh_ui_InputDevice" then check(math.abs(v - before) < 1e-6 or k:find("^t_"), "left behind " .. k .. " " .. before .. " -> " .. v) end
			end
		end
	end
	print("ok, away at a check " .. away .. " times, faults " .. FAULTS .. ", open " .. opened .. " times, photos " .. photos .. ", handles " .. dragged)
end
dofile(arg[1] .. "/host.lua")
