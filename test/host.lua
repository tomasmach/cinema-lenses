--- The game around the built script: values, photo mode with its page, the key maps with their exclusive use, both movies (real ones, in Ruffle on
--- the other end of stdin and stdout). Keys follow WHGame.dll: what photo mode does it does on the release, and only when the map is on.
local HERE, LANGUAGE = arg[1], arg[2] or "Czech"
local texts = dofile(HERE .. "/" .. LANGUAGE .. ".lua")
local function encode(v) return type(v) == "string" and '"' .. v:gsub('[\\"]', "\\%0") .. '"' or tostring(v) end
local function send(kind, name, ...)
	if ALONE then if kind == "log" then LAST_LOG = name end return end
	local list = {}
	for i = 1, select("#", ...) do list[i] = encode((select(i, ...))) end
	io.write('{"kind":"', kind, '","name":', encode(name), ',"args":[', table.concat(list, ","), "]}\n") io.flush()
end
local known, calls, dead = {}, 0, false
for element, path in pairs({ Menu = HERE .. "/game_menu.xml", CinemaLensesPanel = HERE .. "/panel.xml", CinemaLensesHands = HERE .. "/hands.xml" }) do
	local x = io.open(path):read("*a"):gsub("<!%-%-.-%-%->", ""); known[element] = {}
	for name, fc, rest in x:gmatch('<function name="(%w+)" funcname="([%w_]+)"([^>]*)>') do known[element][name] = { fc = fc, types = {} } end
	for name, body in x:gmatch('<function name="(%w+)"[^>]-[^/]>(.-)</function>') do for t in body:gmatch('type="(%w+)"') do table.insert(known[element][name].types, t) end end
end
local visible, clips, listeners = { hud = true }, { ["Menu._root"] = true, ["hud.Hints"] = true }, {}
local function fire(element, event, values)
	for _, l in ipairs(listeners[element .. event] or {}) do l[1][l[2]](l[1], element, 0, event, values or {}) end
end
UIAction = { StartAction = function(name) if name == "CinemaLensesPad" and PAD then PAD.isListening = true end end, EndAction = function() end,
	CallFunction = function(element, instance, name, ...)
		if element == "CinemaLensesMessage" then (...):gsub("@[%w_]+", function(l) assert(texts[l], "no text for " .. l) end) return end
		if element == "hud" or element == "CinemaLensesWindows" or element == "Overlay" then return end
		assert(instance == 0 or instance == -1)
		local f = assert(known[element] and known[element][name], element .. "." .. name)
		assert(#f.types == select("#", ...), element .. "." .. name .. " gets " .. select("#", ...) .. " values")
		if (element == "CinemaLensesPanel" or element == "CinemaLensesHands") and dead then return nil end
		local list = { ... }
		for i, t in ipairs(f.types) do
			local v = list[i]
			assert(type(v) == (t == "string" and "string" or t == "bool" and "boolean" or "number"), name .. " value " .. i .. " is " .. type(v))
			assert(v == v, "nan")
			if t == "string" then list[i] = v:gsub("@[%w_]+", function(l) return assert(texts[l], "no text for " .. l) end) end
		end
		calls = calls + 1
		if ALONE then return ALONE(element, name, unpack(list)) end
		send(element == "Menu" and "menu" or element == "CinemaLensesHands" and "hands" or "panel", f.fc, unpack(list))
		local r = io.read("*l")
		return r ~= "undefined" and r or nil
	end,
	RegisterEventSystemListener = function() end,
	RegisterElementListener = function(o, element, i, event, handler) assert(o[handler], handler) local k = element .. event; listeners[k] = listeners[k] or {}; table.insert(listeners[k], { o, handler }) end,
	ShowElement = function(e) visible[e] = true; if e == "CinemaLensesPanel" and not ALONE then send("show", "panel", true) io.read("*l") end end,
	HideElement = function(e) visible[e] = false; if e == "Menu" and ALONE then ALONE(e, "ClearAll") end if e == "CinemaLensesPanel" and not ALONE then send("show", "panel", false) io.read("*l") end end,
	IsVisible = function(e, i, c) return clips[e .. "." .. c] end, SetVisible = function(e, i, c, v) clips[e .. "." .. c] = v end,
}
local clock, timer, cv, fx, engine, maps, view = 0, nil, {}, {}, {}, {}, { p = { x = 0, y = 0, z = 0 }, d = { x = 0, y = 1, z = 0 }, u = { x = 0, y = 0, z = 1 }, fov = 1 }
os.clock = function() return clock end
setmetatable(cv, { __index = function() return 0 end })
cv.wh_ui_InputDevice = 1; cv.g_language = LANGUAGE; cv.t_Scale = 1; cv.r_DepthOfField = 2; cv.wh_photomode_CameraFoV = 60; cv.cl_fov = 60; cv.cl_hfov = 60; cv.gfx_draw = 1; cv.r_PostProcessParamsBlending = 1
System = { SpawnEntity = function() local n = function() end return { id = 6, SetWorldPos = n, SetWorldAngles = n, SetAngles = n, SetPos = n, SetFlags = n, SetUpdatePolicy = n, Activate = n } end, GetEntity = function() end, RemoveEntity = function() end, GetPostProcessFxParam = function(n, d) return fx[n] or d end, SetPostProcessFxParam = function(n, v) if n == "clr_VisualArtifacts_ColorTint" then assert(v.x and v.y and v.z, n) v = { x = v.x, y = v.y, z = v.z } else assert(type(v) == "number" and v == v, n) end fx[n] = v end,
	GetCVar = function(n) return cv[n] end, SetCVar = function(n, v) assert(type(v) == "number" and v == v, n) cv[n] = v if n == "cl_fov" then cv.cl_hfov = v elseif n == "cl_hfov" then cv.cl_fov = v end end, GetViewport = function() return { width = 3440, height = 1440 } end,
	GetViewCameraPos = function() return view.p end, GetViewCameraDir = function() return view.d end, GetViewCameraUpDir = function() return view.u end, GetViewCameraFov = function() return view.fov end, SetViewCameraFov = function(f) view.fov = f end,
	GetEntitiesInSphere = function() return {} end, GetPhysicalEntitiesInBoxByClass = function() return {} end, GetCurrTime = function() return clock end, LogAlways = function(t) send("log", t) end, ExecuteCommand = function() end, DrawText = function() end }
CryAction = { SetViewCameraByAngles = function() end, ResetToNormalCamera = function() end }
Physics = { RayWorldIntersection = function() return 0 end }
ent_static, ent_sleeping_rigid, ent_rigid, ent_living, ent_independent, ent_terrain, ent_all = 1, 2, 4, 8, 16, 256, 287
Script = { SetTimer = function(_, f) timer = f end }
Game = { SendInfoText = function(t) send("log", "message " .. t) end }
ActionMapManager = { LoadFromXML = function() end, EnableActionMap = function(n, v) assert(type(v) == "boolean") maps[n] = v end }
player = { id = 1, OnAction = function(_, a) send("log", "the game gets " .. a) end, human = { IsMounted = function() return false end, IsInDialog = function() return false end, IsPickpocketing = function() return false end }, actor = { GetHeadPos = function() return view.p end } }

local rows, hidden, isHdr = {}, {}, arg[3] == "hdr"
for tag, head, inner in io.open(HERE .. "/menu.xml"):read("*a"):gsub("<!%-%-.-%-%->", ""):gsub("/>", "></>"):gmatch("<PhotomodeSetting(%a+)(%s+[^>]*)>(.-)</") do
	local a = { tag = tag, options = {} }
	for k, v in head:gmatch('(%w+)="([^"]*)"') do a[k] = v end
	if tag == "Choice" then a.isChoice = true; rows[#rows + 1] = a
	elseif tag == "ChoiceElement" then local r = rows[#rows]; r.options[#r.options + 1] = a.Label
	elseif tag:find("^Hidden") then hidden[#hidden + 1] = a
	elseif tag == "Heading" or a.HDRVisibility ~= (isHdr and "OnlyInSDR" or "OnlyInHDR") then rows[#rows + 1] = a end
	for l in inner:gmatch('<PhotomodeSettingChoiceElement Label="([^"]*)"') do table.insert(rows[#rows].options, l) end
end
local function store(a) return a.ParameterType == "CVar" and cv or a.ParameterType == "PostEffect" and fx or engine end
local function key(a) return a.ParameterId .. (a.ParameterType == "EngineParameter" and "." .. a.ConverterParameters or "") end
local BEFORE = { e_TimeOfDay = 18.66, r_DeferredShadingLights = 1, wh_r_FilmGrainScale = 1.2, r_Contrast = 1, r_HDRTonemappingContrastWH = 1.2, r_Sharpening = 1.5, ["E3DPARAM_HDR_COLORGRADING_COLOR_SATURATION.X"] = 1, ["E3DPARAM_COLORGRADING_FILTERS_GRAIN.X"] = 0.8,
	["E3DPARAM_3PL_KEY_COLOR.V"] = 12, ["E3DPARAM_3PL_KEY_COLOR.S"] = 0.3, ["E3DPARAM_3PL_KEY_COLOR.H"] = 0.1, ["E3DPARAM_3PL_FILL_COLOR.V"] = 5, ["E3DPARAM_3PL_RIM_COLOR.V"] = 8 }
for _, r in ipairs(rows) do if r.ParameterId then store(r)[key(r)] = BEFORE[key(r)] or 0 end end

dofile(HERE .. "/../mod/out/cinema_lenses.lua")
local M = CinemaLenses
M:OnGameplayStarted()
local game = { photo = false, menu = false, hints = true, shots = {} }
local counter, map, entry = 1, {}, {}
local function menu(name, ...) return UIAction.CallFunction("Menu", 0, name, ...) end
local function updatePhoto()
	maps.photomode_menu = game.photo and game.menu and game.hints
	if game.photo and game.menu then
		if not visible.Menu then
			visible.Menu = true
			fire("Menu", "OnShow")
			menu("ClearAll") menu("SetMenuColor", 5) menu("PreparePage", 1670, 120, 14, "", 196)
			for _, r in ipairs(rows) do
				local id = "Control_" .. counter
				counter = counter + 1
				if r.isChoice then
					menu("AddChoicesButton", id, 0, "@" .. r.Label, "", false)
					for i, o in ipairs(r.options) do menu("AddChoiceOption", i - 1, id, 0, "@" .. o, "", false) end
					menu("SetChoice", id, 0, store(r)[key(r)])
				elseif r.tag == "Value" then menu("AddValueButton", id, 0, "@" .. r.Label, store(r)[key(r)], tonumber(r.Min), tonumber(r.Max), "", false)
				else menu("SetGroup", id, r.Label ~= "" and "@" .. r.Label or "", -1) end
				if r.ParameterId then map[id] = r end
			end
			menu("ShowPage")
		end
		menu("SetPhotomodeVisibility", game.hints)
	elseif visible.Menu then
		menu("ClearAll")
		visible.Menu, map = false, {}
		fire("Menu", "OnHide")
	end
end
local commands = {}
--- Photo mode of the game keeps the engine rows the player has changed for its next visits. Playing never sees them.
local kept = {}
function commands.enter()
	entry = {}
	for _, r in ipairs(rows) do if r.ParameterId then entry[r] = store(r)[key(r)] store(r)[key(r)] = tonumber(r.Default) or entry[r] end end
	for _, r in ipairs(hidden) do entry[r] = store(r)[key(r)] or 0 store(r)[key(r)] = tonumber(r.Value) end
	for r, v in pairs(kept) do store(r)[key(r)] = v end
	for name in pairs(engine) do if name:find("_COLOR.H", 1, true) and engine[name:gsub("H$", "S")] == 0 then engine[name] = 0 end end
	game.photo, game.menu, game.hints = true, false, true
	maps.photomode_base, maps.photomode_camera = true, true
	updatePhoto()
end
local function leave()
	for r, v in pairs(entry) do
		if r.ParameterType == "EngineParameter" and store(r)[key(r)] ~= (kept[r] or v) then kept[r] = store(r)[key(r)] end
		store(r)[key(r)] = v
	end
	game.photo = false
	maps.photomode_base, maps.photomode_camera = false, false
	updatePhoto()
end
commands.leave = leave
local function release(k)
	if maps.photomode_base then
		if k == "m" then game.menu = not game.menu maps.photomode_camera = not game.menu updatePhoto()
		elseif k == "x" then game.hints = not game.hints updatePhoto()
		elseif k == "e" then game.shots[#game.shots + 1] = (visible.CinemaLensesPanel or visible.CinemaLensesHands) and "WITH PANEL" or "clean" send("log", "photo " .. game.shots[#game.shots]) updatePhoto()
		elseif k == "Escape" then leave() end
	end
	if maps.photomode_menu and k == "r" then
		send("log", "the game resets everything")
		for id, r in pairs(map) do store(r)[key(r)] = tonumber(r.Default) or entry[r] menu(r.isChoice and "SetChoice" or "SetValue", id, 0, store(r)[key(r)]) end
	end
end
PAD = dofile(HERE .. "/pads.lua")(HERE, player, cv, maps, visible, game, fire, release)
function commands.pad(button, isDown, device) PAD.set(button, isDown == true or isDown == "true", tonumber(device)) end
local CODES = { Left = 37, Up = 38, Right = 39, Down = 40, Escape = 27, Control = 17 }
local STILL = { w = "forward", x = "hide", F1 = "menu", Escape = "leave", r = "reset", t = "reset_all", Up = "previous", Down = "next", Left = "less", Right = "more", q = "tab_back", e = "tab_on", WheelUp = "further", WheelDown = "nearer" }
local FUNCTION_KEYS = { F2 = "toggle", F3 = "still", F4 = "compare" }
function commands.down(k)
	cv.wh_ui_InputDevice = 1
	if FUNCTION_KEYS[k] then player.OnAction(player, "cinema_lenses_" .. FUNCTION_KEYS[k], "press", 1) return end
	if visible.CinemaLensesKeys then fire("CinemaLensesKeys", CODES[k] and "OnKey" or "OnText", CODES[k] and { [0] = CODES[k], [1] = true } or { [0] = k }) end
	if M.still and maps.cinema_lenses_still_move and STILL[k] then player.OnAction(player, "cinema_lenses_still_" .. STILL[k], "press", 1) end
end
function commands.up(k)
	if FUNCTION_KEYS[k] then return end
	if visible.CinemaLensesKeys and CODES[k] then fire("CinemaLensesKeys", "OnKey", { [0] = CODES[k], [1] = false }) end
	if M.still and maps.cinema_lenses_still_move and STILL[k] and k ~= "e" and k ~= "q" then player.OnAction(player, "cinema_lenses_still_" .. STILL[k], "release", 0) end
	if game.photo then release(k) end
end
function commands.frame(n)
	for _ = 1, tonumber(n) or 1 do clock = clock + 1 / 60 timer() if FAULT and tostring(M.lastError):find("a call of the movie fails") then M.lastError = nil end assert(M.lastError == nil, M.lastError) end
end
function commands.event(element, name, ...)
	local list = { ... }
	if element == "Menu" then
		local r = map[list[1]]
		if r and name:find("Interactive") then store(r)[key(r)] = tonumber(list[2]) end
		return fire("Menu", name, { [0] = list[1], [1] = tonumber(list[2]) })
	end
	cv.wh_ui_InputDevice = 1
	fire(element, name, { [0] = tonumber(list[1]) or list[1], [1] = list[2] == "true" or list[2] ~= "false" and tonumber(list[2]), [2] = tonumber(list[3]), [3] = tostring(list[4]) == "true" })
end
function commands.get(name) send("value", name, cv[name] ~= 0 and cv[name] or fx[name] or engine[name] or 0) end
function commands.lua(code) send("value", code, tostring(assert(loadstring("local M, cv, fx, engine, maps, visible, clips, game = ... return " .. code))(M, cv, fx, engine, maps, visible, clips, game))) end
function commands.dead(v) dead = v == "1" end
function commands.load() M:OnUnloadStart() M:OnGameplayStarted() end
function commands.calls() send("value", "calls", calls) calls = 0 end
function commands.snapshot() SNAP = {} for n, t in pairs({ c = cv, f = fx, e = engine }) do for k, v in pairs(t) do SNAP[n .. k] = v end end end
function commands.compare()
	local bad = {}
	for n, t in pairs({ c = cv, f = fx, e = engine }) do for k, v in pairs(t) do if type(v) == "number" and math.abs(v - (SNAP[n .. k] or 0)) > 1e-6 then bad[#bad + 1] = k .. " " .. tostring(SNAP[n .. k]) .. " -> " .. v end end end
	send("value", "left behind", #bad == 0 and "nothing" or table.concat(bad, ", "))
end
if arg[4] then ALONE_RUN(commands, game, visible, clips, maps, cv, fx, engine) return end
for line in io.lines() do
	local words = {}
	for w in line:gmatch("[^\t]+") do words[#words + 1] = w end
	local ok, err = xpcall(function() commands[words[1]](unpack(words, 2)) end, debug.traceback)
	if not ok then send("log", "ERROR " .. tostring(err):gsub("[\n\t]", " | ")) end
	send("done", words[1])
end
