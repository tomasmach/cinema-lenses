-- flow.lua SCRIPT: the scenes step by step: which keys change what, and where the lens must and must not be
local fx, cv, clock, timer, said, away, dialog = { Dof_User_FocusDistance = 0.5, Dof_User_FocusRange = 1, Dof_User_BlurAmount = 1 }, { t_Scale = 1, r_DepthOfField = 2, cl_fov = 60, gfx_draw = 1, r_Contrast = 1, e_TimeOfDay = 9.5 }, 0, nil, nil, false, false
local cam = { p = { x = 0, y = 0, z = 1.7 }, d = { x = 0, y = 1, z = 0 }, u = { x = 0, y = 0, z = 1 }, fov = math.rad(30) }
os.clock = function() return clock end
local overlay, hook = {}, nil
ENTITY_FLAG_NO_SAVE, ENTITY_UPDATE_ALWAYS = 32768, 6
System = { GetPostProcessFxParam = function(n) return fx[n] or 0 end, SetPostProcessFxParam = function(n, v) assert(type(v) == "number" and v == v, n) fx[n] = v end, GetCVar = function(n) return cv[n] or 0 end, SetCVar = function(n, v) cv[n] = v end, GetViewport = function() return { width = 3440, height = 1440 } end,
	GetViewCameraPos = function() return cam.p end, GetViewCameraDir = function() return cam.d end, GetViewCameraUpDir = function() return cam.u end, GetViewCameraFov = function() return cam.fov end, SetViewCameraFov = function(f) cam.fov = f end, GetEntitiesInSphere = function() return {} end, GetCurrTime = function() return clock end, LogAlways = print, ExecuteCommand = function() end, DrawText = function() end,
	SpawnEntity = function(e) if e.class == "GeomEntity" then return { id = 6, SetWorldPos = function() placed = placed + 1 end, SetWorldAngles = function() end } end hook = { id = 5, SetFlags = function() end, SetUpdatePolicy = function() end, Activate = function() end }; return hook end, GetEntity = function() return hook end, RemoveEntity = function(id) if id == 5 then hook = nil end end }
placed = 0
CryAction = { SetViewCameraByAngles = function() placed = placed + 1 end, ResetToNormalCamera = function() cam.fov = math.rad(30) end }
Physics = { RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = 6 }; return 1 end }
ent_static, ent_terrain, ent_rigid, ent_sleeping_rigid, ent_all = 1, 2, 4, 8, 15
Script = { SetTimer = function(_, f) timer = f end }
Game = { SendInfoText = function(t) said = t end }
ActionMapManager = { LoadFromXML = function() end, EnableActionMap = function() end }
UIAction = { StartAction = function(_, a) cam.fov = math.rad(tonumber(a[1])) end, RegisterEventSystemListener = function() end, RegisterElementListener = function() end, ShowElement = function() end, HideElement = function() end, CallFunction = function(e, _, n, ...) if e == "Overlay" then overlay[n] = { ... } end return "0" end }
player = { id = 1, OnAction = function() end, human = { IsPickpocketing = function() return false end, IsInDialog = function() return dialog end, IsMounted = function() return false end }, actor = { GetHeadPos = function() return away and { x = 5, y = 0, z = 1.7 } or cam.p end }, soul = { IsInCombatMode = function() return false end, IsInCombatDanger = function() return false end } }
Movie = { PauseSequences = function() paused = true end, ResumeSequences = function() paused = false end }
fx.Dof_FocusMinZ, fx.Dof_FocusMinZScale = 0.4, 6
dofile(arg[1])
local M, film = CinemaLenses, nil
M:OnGameplayStarted()
local function frame(n) for _ = 1, n or 1 do clock = clock + 1 / 60; local f = timer; f(); if film and not paused then for k, v in pairs(film) do fx[k] = v end end if hook and cv.t_Scale > 0 then hook:SetFog() end assert(not M.lastError, M.lastError) end end
local function press(name) player.OnAction(player, "cinema_lenses_" .. name, "press", 1) end
local function lens() return (fx.Dof_Active or 0) == 1 and (fx.Dof_BlurAmount or 0) > 4000 end
local function user(active, d, r, a) fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = active, d, r, a end
local function no(what) frame(3) assert(not lens(), "lens in " .. what) end
local function yes(what) frame(1) assert(lens(), "no lens in " .. what) end
local function vignette() return math.floor((cv.r_dofMinZ - 4096) / (6 * 45 * 45)) % 41 end
no("play")
away = true; user(1, 2, 3, 0.6); yes("the first picture of a cutscene"); local full = M.playing.blur; assert(vignette() > 8, "corners fade in")
user(1, 12, 100, 0.5); yes("a deep shot"); user(0, 4, 10, 0.5); yes("a shot without blur"); assert(math.abs(M.playing.metres - 6) < 0.6, M.playing.metres)
press("compare"); assert(said == "@ui_lens_compare1_none", said); press("compare"); assert(said == "@ui_lens_compare2"); press("compare"); assert(said == "@ui_lens_scene2_2", said)
user(1, 4, 10, 0.5); frame(1); press("compare"); assert(said == "@ui_lens_compare1"); no("the comparison"); press("compare"); frame(1); assert(M.playing and cv.r_DepthOfField == 2); press("compare"); yes("the shot again"); assert(cv.r_DepthOfField == 2)
press("toggle"); assert(said == "@ui_lens_scene0" and M.game.play == 0, said); no("scenes switched off"); press("toggle"); assert(said == "@ui_lens_scene1_2"); user(1, 2, 3, 0.6); yes("subtle"); assert(math.abs(M.playing.blur / full - 0.4) < 1e-6); press("toggle"); yes("full")
user(0, 0.5, 1, 1); away = false; no("play after the cutscene"); press("toggle"); assert(said == "@ui_lens_msg1_3" and M.strength.scene == 2 and M.game.play == 1, said); frame(60); assert(lens()); 
dialog, away = true, true; user(1, 2, 3, 0.6); yes("a dialogue while playing with the lens"); assert(M.playing.blur == M.ShotBlur(M.scene, M.shot, 2)); dialog, away = false, false; user(0, 0.5, 1, 1); frame(2); assert(lens() and M.playing.settings == M.game)
press("toggle"); press("toggle"); assert(M.game.play == 0); no("play")
user(1, 1, 0.1, 1); away = true; no("picking a lock"); user(1, 3, 6, 1); yes("a cutscene"); user(1, 0, 15, 1); yes("a shot focused at 0"); assert(M.shot.amount == 1 and not M.shot.metres); user(0, 0.5, 1, 1); no("after it"); user(1, 0, 0, 1); no("the menu"); user(0, 0.5, 1, 1); no("a camera elsewhere"); away = false
-- a frozen cutscene: its look is its own
away = true; user(1, 3, 8, 0.6); yes("a cutscene"); local running = M.playing.blur; press("still"); frame(2); assert(M.last == M.scene and lens())
local wide = math.abs(M.FrozenBlur(M.last, M.still.fov) / running - 1); assert(wide < 1e-6, "the frozen blur differs " .. wide)
press("still_menu"); M.TakeStillRow(({ lens = 2 }).lens, 4); assert(M.scene.lens == 4 and M.still.photo.last.lens == 2); local function rowOf(k) for i = 1, 80 do M.stillRow = i; local ok = pcall(function() M.ChangeStillRow(0) end) end end
press("still"); frame(2); assert(M.last.lens == 2 and M.game.lens == 2 and M.scene.lens == 4 and lens()); press("compare"); press("compare"); press("compare"); assert(said == "@ui_lens_scene2_4", said)
user(0, 0.5, 1, 1); away = false; no("play"); press("still"); frame(2); assert(M.last ~= M.scene and M.last.lens == 2); press("still"); frame(2)
-- a cutscene of the editor: its camera writes after the timers
film = { Dof_Active = 1, Dof_FocusDistance = 9, Dof_FocusRange = 40, Dof_BlurAmount = 0.45, Dof_FocusMinZ = 0.3, Dof_FocusMinZScale = 0.5 }; frame(4); assert(lens() and M.shot.metres == 9); film.Dof_FocusDistance = 3; frame(1); assert(math.abs(M.playing.metres - 3) < 1e-6, "the focus comes late")
film.Dof_Active = 0; frame(1); assert(lens() and not M.shot.metres); press("still"); frame(5); assert(lens()); press("still"); assert(lens() and cv.t_Scale == 1, "the lens is missing in the first picture after the pause"); timer(); assert(lens(), "the lens is missing before the first step of the cutscene"); frame(2); assert(lens() and cv.t_Scale == 1)
film = nil; fx.Dof_Active = 0; frame(20); assert(not lens() and fx.Dof_Active == 0 and (cv.r_dofMinZ or 0) < 4096); frame(80); assert(not hook)
-- the last pictures of a cutscene, with a key in between
for _, k in ipairs({ "toggle", "compare", "still" }) do
	film = { Dof_Active = 1, Dof_FocusDistance = 9, Dof_FocusRange = 40, Dof_BlurAmount = 0.45, Dof_FocusMinZ = 0, Dof_FocusMinZScale = 0 }; frame(5); film = nil; fx.Dof_Active = 0; press(k); frame(3); if k == "still" then press(k) end frame(120)
	assert(fx.Dof_Active == 0 and not M.playing and not hook, "blur left after " .. k); M.strength.scene, M.compared = 2, 0; M.EndCompare()
end
assert(math.abs(fx.Dof_FocusMinZ - 0.4) < 2e-3 or fx.Dof_FocusMinZ < 2e-3)
assert(M.ShotBlur(M.scene, { fov = 30 }, 1) < 0.45 * M.ShotBlur(M.scene, { fov = 30, metres = 1, range = 2, amount = 1 }, 1), "a sharp shot of a dialogue is not gentle")
-- the paused picture equals the running one at every strength, switches at once and comes back without a jump
local build, built = nil, nil
for i = 1, 60 do local name, value = debug.getupvalue(M.Play, i); if name == "Lens" then build = value.build; value.build = function(id, m, blur, f, a) built = { id = id, blur = blur, metres = f.metres, stop = f.stop, vignette = m.vignette, chroma = m.chroma, distortion = m.distortion, flares = m.flareGain, halation = m.flare and m.flare.halation, squeeze = m.squeeze, swirl = m.swirl, game = f.game, scene = f.scene }; return build(id, m, blur, f, a) end end end
assert(build, "no build to watch")
local function same(a, b, what) assert(a.game and b.game, what .. ": not the glass of the running scene") for k, v in pairs(a) do assert(k == "scene" or type(v) ~= "number" or math.abs(v - (b[k] or -1)) < 1e-6, what .. ": " .. k .. " " .. tostring(v) .. " and " .. tostring(b[k])) end end
for k in pairs(M.scene) do if M.sceneUsual[k] ~= nil then M.scene[k] = M.sceneUsual[k] end end
M.strength.scene, M.compared = 2, 0
for _, shot in ipairs({ { 1, 3, 8, 0.6 }, { 1, 12, 100, 0.5 }, { 0, 4, 10, 0.5 }, { 1, 0, 15, 1 } }) do
	for _, strength in ipairs({ 1, 2 }) do
		away = true; M.strength.scene = strength; user(unpack(shot)); frame(90); local before = built
		press("still"); frame(3); same(before, built, "F3 at strength " .. strength .. " focus " .. shot[2])
		press("toggle"); frame(1); press("toggle"); frame(1); press("toggle"); frame(2); assert(M.strength.scene == strength); same(before, built, "F2 round")
		press("compare"); frame(1); assert(cv.r_DepthOfField == 2); press("compare"); frame(2); assert(cv.r_DepthOfField == 2 and built.blur == 0, "the third picture is not sharp"); if strength == 1 then press("still"); frame(2); assert(cv.r_DepthOfField == 2, "blur of the game left off"); press("still"); frame(2) else press("compare"); frame(2); assert(cv.r_DepthOfField == 2) end same(before, built, "F4 round")
		press("still"); assert(lens(), "the lens is missing in the first picture after the pause"); same(before, built, "first picture after the pause"); frame(3); same(before, built, "second F3")
	end
end
M.strength.scene = 2; user(1, 3, 8, 0.6); frame(3); local full = built; press("still"); frame(1); press("toggle"); frame(1); assert(fx.Dof_User_Active == 1 and fx.Dof_User_BlurAmount == 0.6 and fx.Dof_User_FocusDistance == 3 and not (fx.Dof_BlurAmount > 4000), "off is not the picture of the game")
press("toggle"); frame(1); assert(math.abs(built.blur / full.blur - 0.4) < 1e-6 and built.vignette == 40, "subtle in the pause")
press("toggle"); frame(1); same(full, built, "full in the pause")
-- a changed row and a reset end the comparison, otherwise nothing in the menu would show; a row of the game leaves it on
press("still_menu"); frame(2)
for _, presses in ipairs({ 1, 2 }) do for _, change in ipairs({ function() M.TakeStillRow(4, 3) end, function() M.ResetStill({ tstop = true }) end }) do
	for _ = 1, presses do press("compare") end frame(1); assert(M.compared == presses); change(); frame(2); same(full, built, "the lens after a change in the comparison"); assert(M.compared == 0 and cv.r_DepthOfField == 2, "the comparison stays")
end end
press("still_menu"); frame(2)
M.last.focus = 1; frame(120); assert(not built.game and built.scene, "a place of the picture needs the glass for photos"); M.last.focus = M.sceneUsual.focus; frame(120)
-- rows that only the glass for photos draws keep things in front as sharp as the scene has them
for _, row in ipairs({ "distortion", "chroma", "flareOn", "halation" }) do M.last[row] = 1; frame(2); assert(not built.game and built.scene, row .. " is not drawn"); M.last[row] = 0; frame(2); assert(built.game, row .. " leaves the glass changed") end
-- the camera comes close to something at 0.5 m: the background keeps the size of its blur within what a running shot would have
player.OnAction(player, "cinema_lenses_still_forward", "press", 1); frame(5); player.OnAction(player, "cinema_lenses_still_forward", "release", 0); assert(placed > 0, "the camera does not fly")
local ray = Physics.RayWorldIntersection; for _, d in ipairs({ 0.5, 1, 6, 40, 200 }) do Physics.RayWorldIntersection = function(_, _, _, _, _, _, out) out[1] = { dist = d }; return 1 end; frame(20); assert(built.blur <= full.blur * 1.0001, "the blur grows with the camera at " .. d); print(string.format("camera flown, middle at %5.1f m: blur of the background %.4f of the height, in the shot %.4f", d, built.blur / 2 / (d + 0.5), full.blur / 2 / 3)) end; Physics.RayWorldIntersection = ray
press("still"); frame(3); same(full, built, "after the flight")
-- F4 changes only the blur: the glass, the camera and the variable of the depth of field stay in every picture, also in those between
local Lens = nil
for i = 1, 60 do local name, value = debug.getupvalue(M.Play, i); if name == "Lens" then Lens = value end end
local CODES = { "Dof_BlurAmount", "Dof_FocusMin", "Dof_FocusMax", "Dof_FocusLimit" }
local GLASS = { "r_dofMinZ", "r_dofMinZScale", "r_dofMinZBlendMult" }
local own = { r_dofMinZ = 0, r_dofMinZScale = 3, r_dofMinZBlendMult = 7, r_DepthOfField = 2, r_ChromaticAberration = 4, wh_ui_photomodeVignetteIntensity = 0.3 }
local owned = { Dof_FocusDistance = 11, Dof_FocusRange = 0, Dof_BlurAmount = 0.33, Dof_FocusMin = 0.4, Dof_FocusMax = 0.5, Dof_FocusLimit = 0.6, Dof_BlendSpeed = 1, Dof_MaxCoC = 0.7 }
cv.cl_fov = 30
local writes, setCVar = {}, System.SetCVar
System.SetCVar = function(n, v) if cv[n] ~= v then writes[n] = (writes[n] or 0) + 1 end return setCVar(n, v) end
local function blurStep() return math.floor(fx.Dof_FocusLimit * 2048 / (Lens.controls.swirl.levels * Lens.controls.edge.levels * 5)) end
local function hasCodes() return fx.Dof_FocusRange == -1 and fx.Dof_BlurAmount > 4096 end
local function glass() return { cv.r_dofMinZ, cv.r_dofMinZScale, cv.r_dofMinZBlendMult } end
local function sent(g, what) for i, name in ipairs(GLASS) do assert(cv[name] == g[i], what .. ": " .. name .. " " .. tostring(cv[name]) .. " and " .. tostring(g[i])) end end
local function isLens(what) assert(M.compared == 0 and fx.Dof_Active == 1 and hasCodes() and blurStep() > 0, "not the lens: " .. what) end
--- the first step of a comparison in a frozen picture with flares or halation: the lens without them
local function hasGlow() return M.HasGlow(M.StillLook()) end
local function isAlone(what) assert(M.compared == 3 and said == "@ui_lens_compare3" and fx.Dof_Active == 1 and hasCodes() and blurStep() > 0 and built.flares == 0 and built.halation == 0, "not the lens alone: " .. what) end
local function isSharp(what) assert(M.compared > 0 and fx.Dof_Active == 1 and hasCodes() and blurStep() == 0, "not without blur: " .. what) end
local function isGame(what, d, r, a)
	assert(M.compared == 1 and fx.Dof_Active == 0 and fx.Dof_User_Active == 1, "not the blur of the game: " .. what)
	for name, value in pairs(owned) do assert(fx[name] == value, what .. ": " .. name .. " is " .. tostring(fx[name])) end
	if d then assert(fx.Dof_User_FocusDistance == d and fx.Dof_User_FocusRange == r and fx.Dof_User_BlurAmount == a, what .. ": not the blur of this shot") else assert(fx.Dof_User_BlurAmount == 0.8, what) end
end
local function clean(what)
	for name, value in pairs(own) do assert(cv[name] == value, what .. ": " .. name .. " stays " .. tostring(cv[name])) end
	for name, value in pairs(owned) do assert(fx[name] == value, what .. ": " .. name .. " stays " .. tostring(fx[name])) end
	assert(not M.playing and not M.borrowed and not M.glassSent and not M.flaresSent and not M.blurBefore and not M.sharpBefore and (fx.Dof_Active or 0) == 0, what .. ": something is still on")
end
local function each(n, check, ...) for _ = 1, n do frame(1) check(...) end end
local function start(strength, play, look)
	film, dialog, away = nil, false, false; user(0, 0.5, 1, 1); M.compared, M.strength.scene = 0, strength; M.SetPlay(play, look or 2); frame(120)
	for name, value in pairs(own) do cv[name] = value end
	for name, value in pairs(owned) do fx[name] = value end
	if play > 0 then M.playing = nil; M.glassSent, M.blurBefore, M.restUntil = nil, nil, nil end
	fx.Dof_Active = 0
end
if M.still then press("still") end
start(2, 0); frame(5); clean("nothing on")

-- playing: three rounds, a long one, a quick one and one with two presses in the same picture
for look = 2, 6 do
	start(2, 2, look); frame(120); isLens("playing"); local g, codes = glass(), {}; for _, name in ipairs(CODES) do codes[name] = fx[name] end
	assert(g[1] > 4096 and vignette() > 0, "no glass while playing"); writes = {}
	for _, pause in ipairs({ 90, 2, 1 }) do
		press("compare"); sent(g, "press 1"); each(pause, function() isGame("playing"); sent(g, "blur of the game") end)
		press("compare"); sent(g, "press 2"); each(pause, function() isSharp("playing"); sent(g, "no blur"); assert(fx.Dof_User_Active == 0) end)
		press("compare"); sent(g, "press 3"); each(pause, function() isLens("playing"); sent(g, "the lens again") for name, value in pairs(codes) do assert(fx[name] == value, "the blur grows after F4") end end)
	end
	press("compare"); press("compare"); each(3, function() isSharp("two presses"); sent(g, "two presses") end); press("compare"); press("compare"); each(3, function() isGame("two presses"); sent(g, "two presses") end); press("compare"); press("compare"); each(3, function() isLens("two presses"); sent(g, "two presses") end)
	assert(not next(writes), "a variable moved: " .. tostring(next(writes)))
end
-- F4 with the lens off switches it on with dark corners at once
start(2, 0); press("compare"); frame(1); isLens("switched on by F4"); local grown = vignette(); assert(grown > 0); each(60, function() assert(vignette() == grown, "the corners grow after F4") end)
-- depth of field switched off in the settings of the game: on through all three, given back at the end
start(2, 2); cv.r_DepthOfField, own.r_DepthOfField = 0, 0; frame(120); assert(cv.r_DepthOfField == 2); writes = {}
for _ = 1, 3 do press("compare"); each(3, function() assert(cv.r_DepthOfField == 2) end) end assert(not next(writes), tostring(next(writes)))
press("compare"); frame(2); press("toggle"); frame(3); clean("F2 with the blur of the game, depth of field off in the settings"); cv.r_DepthOfField, own.r_DepthOfField = 2, 2
-- the game stops for a menu: no glass over it, and the same picture afterwards
for presses = 1, 2 do
	start(2, 2); frame(120); local g = glass(); for _ = 1, presses do press("compare") end frame(5); sent(g, "before the menu")
	local still, time = clock, System.GetCurrTime; System.GetCurrTime = function() return still end; frame(40); assert(cv.r_dofMinZ == 0 and not hasCodes() and fx.Dof_User_Active == 0, "glass over a menu"); System.GetCurrTime = time; frame(60)
	sent(g, "after the menu"); if presses == 1 then isGame("after the menu") else isSharp("after the menu") end
end
-- F2 and an unloaded level take everything away, from each picture
for presses = 0, 2 do for _, way in ipairs({ "F2", "unload" }) do
	start(2, 2); frame(120); for _ = 1, presses do press("compare") end frame(3)
	if way == "F2" then press("toggle"); clean("F2 at once, picture " .. presses); assert(M.game.play == 0 and M.compared == 0); each(100, clean, "F2 while playing, picture " .. presses) else M:OnUnloadStart(); clean("unloaded, picture " .. presses) end
end end

-- dialogues: the blur of the game is the one of each shot, a shot without one is shown without blur, cuts and presses in the same picture
for _, strength in ipairs({ 1, 2 }) do
	start(strength, 0); dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); isLens("a dialogue"); local g = glass(); writes = {}
	press("compare"); assert(said == "@ui_lens_compare1"); each(4, function() isGame("a dialogue", 2, 3, 0.6); sent(g, "a dialogue") end)
	user(1, 5, 9, 0.4); each(3, function() isGame("after a cut", 5, 9, 0.4); sent(g, "after a cut") end)
	user(0, 5, 9, 0.4); each(3, function() isSharp("a cut to a shot without blur"); sent(g, "a cut to a shot without blur") end)
	user(1, 1, 2, 0.7); each(3, function() isGame("a cut back", 1, 2, 0.7); sent(g, "a cut back") end)
	press("compare"); user(1, 3, 4, 0.5); each(3, function() isSharp("F4 and a cut"); sent(g, "F4 and a cut") end)
	press("compare"); user(0, 3, 4, 0.5); each(3, function() isLens("F4 and a cut"); sent(g, "F4 and a cut") end)
	press("compare"); assert(said == "@ui_lens_compare1_none"); user(1, 3, 4, 0.5); each(2, function() isGame("F4 and a cut", 3, 4, 0.5); sent(g, "F4 and a cut") end)
	assert(not next(writes), "a variable moved: " .. tostring(next(writes)))
	press("toggle"); frame(1); if strength == 2 then clean("F2 in a dialogue"); assert(fx.Dof_User_Active == 1 and fx.Dof_User_FocusDistance == 3) else isLens("F2 to full") end
end
-- a scene ends or begins during the comparison
for presses = 1, 2 do for play = 0, 2, 2 do
	start(2, play); if play == 2 then frame(120) end dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); for _ = 1, presses do press("compare") end frame(1 + presses)
	dialog, away = false, false; user(0, 0.5, 1, 1); frame(1); assert(M.compared == 0); if play == 0 then clean("a scene that ended") else isLens("playing after a scene"); assert(vignette() > 0) end
	if play == 2 then
		press("compare"); if presses == 2 then press("compare") end frame(3); dialog, away = true, true; user(1, 2, 3, 0.6); frame(2); isLens("a dialogue begun during the comparison"); assert(M.playing.settings == M.scene and fx.Dof_User_FocusDistance == 2)
		dialog, away = false, false; user(0, 0.5, 1, 1); frame(2); press("toggle"); frame(2); clean("F2 after it")
	end
end end

-- a cutscene of the editor, whose camera writes in every picture and has a near blur that would change the code of the glass
for _, near in ipairs({ 0.3, 0.8 }) do
	local function shot(active, d, r, a) film = { Dof_Active = active, Dof_FocusDistance = d, Dof_FocusRange = r, Dof_BlurAmount = a, Dof_FocusMinZ = near, Dof_FocusMinZScale = 0.5 } end
	local function isFilm(what, d, r, a) assert(M.compared == 1 and fx.Dof_Active == 1 and fx.Dof_FocusDistance == d and fx.Dof_FocusRange == r and fx.Dof_BlurAmount == a, "not the blur of the cutscene: " .. what); assert(near < 0.45 or fx.Dof_FocusMinZ < 0.01, "the near blur is in the code of the glass") end
	start(2, 0); shot(1, 9, 40, 0.45); frame(6); isLens("a cutscene"); local g = glass(); writes = {}
	press("compare"); each(4, function() isFilm("F4", 9, 40, 0.45); sent(g, "F4 in a cutscene") end)
	shot(1, 3, 6, 0.6); each(3, function() isFilm("a cut", 3, 6, 0.6); sent(g, "a cut in a cutscene") end)
	press("compare"); shot(1, 4, 7, 0.5); each(3, function() isSharp("F4 and a cut"); sent(g, "F4 and a cut in a cutscene") end)
	press("compare"); shot(0, 0, 0, 0); each(3, function() isLens("F4 and a cut"); sent(g, "F4 and a cut in a cutscene") end)
	press("compare"); each(3, function() isSharp("a shot without blur"); sent(g, "a shot without blur") end)
	shot(1, 4, 7, 0.5); each(3, function() isFilm("a cut back", 4, 7, 0.5); sent(g, "a cut back in a cutscene") end)
	assert(not next(writes), "a variable moved: " .. tostring(next(writes)))
	press("toggle"); frame(3); assert(cv.r_dofMinZ == 0 and fx.Dof_BlurAmount == 0.5 and fx.Dof_FocusRange == 7 and fx.Dof_FocusLimit == owned.Dof_FocusLimit, "F2 in a cutscene"); press("compare"); frame(2); isLens("F4 after F2"); press("compare"); frame(2)
	film = nil; fx.Dof_Active = 0; frame(120); for name, value in pairs(own) do assert(cv[name] == value, "after the cutscene " .. name) end assert(fx.Dof_Active == 0 and not M.playing)
end

-- paused scenes: with the glass of the running scene, and with the one for photos, which comes back one picture after the blur of the lens
local function paused(what, d, r, a)
	frame(150); isLens(what); local g, view, before = glass(), cam.fov, built
	local function plainOf() return Lens.build(built.id, M.Modifiers(M.StillLook()), 0.01, { stop = built.stop, game = built.game }, 3440 / 1440).screen end
	local plainBefore = not built.game and { plainOf(), own.r_dofMinZScale, own.r_dofMinZBlendMult } or g
	local shownFlares, shownHalation = built.flares, built.halation; local isGlowing = hasGlow()
	if isGlowing then press("compare"); frame(2); isAlone(what); assert(not (shownFlares == 0 and shownHalation == 0), what .. ": nothing was taken away") end
	local bare, isPhoto = glass(), not built.game; local plain = plainOf()
	assert(not isPhoto or g[1] > 1e20 and g[2] ~= own.r_dofMinZScale, what .. ": no numbers for photos")
	local plainGlass = isPhoto and { plain, own.r_dofMinZScale, own.r_dofMinZBlendMult } or bare
	local function same() assert(cam.fov == view and cv.r_DepthOfField == 2 and cv.wh_ui_photomodeVignetteIntensity == 0, what .. ": the camera or the vignette of the game moves") end
	local function noGlow() assert(built.flares == 0 and built.halation == 0, what .. ": flares or halation in the comparison") end
	for _, pause in ipairs({ 30, 1 }) do
		if M.compared == 0 and isGlowing then press("compare"); frame(2) end
		press("compare"); sent(bare, what); each(math.max(2, pause), function() isGame(what, d, r, a); sent(plainGlass, what .. ", blur of the game"); same(); if isGlowing then noGlow() end end)
		press("compare"); sent(plainGlass, what); frame(1); isSharp(what); sent(plainGlass, what .. ", first picture without blur"); same(); each(pause, function() isSharp(what); sent(bare, what .. ", no blur"); same(); if isGlowing then noGlow() end end)
		press("compare"); each(math.max(2, pause), function() isLens(what); sent(g, what .. ", the lens again"); same() end); assert(built.flares == shownFlares and built.halation == shownHalation, what .. ": flares or halation do not come back")
	end
	press("compare"); frame(2); if isGlowing then press("compare"); frame(2) end press("compare"); press("compare"); frame(1); isLens(what); sent(plainBefore, what .. ", from the blur of the game to the lens"); frame(1); sent(g, what); same()
	for leave, act in pairs({ F2 = function() press("toggle"); press("toggle"); press("toggle") end, reset = function() M.ResetStill({ tstop = true }) end }) do
		if isGlowing and (leave == "reset" or M.still.shot) then
			if not M.still.menu then press("still_menu"); frame(2) end
			for presses = 1, 3 do for _ = 1, presses do press("compare") end frame(2); act(); frame(3); isLens(what .. " after " .. leave); assert(built.flares == shownFlares and built.halation == shownHalation and before.id == built.id, what .. ": no flares or halation after " .. leave) end
			press("still_menu"); frame(2)
		end
	end
	return g
end
start(2, 0); dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); local running = glass(); press("still"); frame(3); sent(running, "F3"); local g = paused("a paused shot", 2, 3, 0.6); assert(g[1] == running[1])
for _, row in ipairs({ "chroma", "distortion", "flareOn", "halation" }) do M.last[row] = 100; paused("a paused shot with " .. row, 2, 3, 0.6); M.last[row] = 0; frame(2); sent(running, row .. " back") end
press("compare"); frame(3); press("toggle"); frame(1); assert(M.strength.scene == 0 and cv.r_dofMinZ == 0 and cv.r_dofMinZScale == own.r_dofMinZScale and not hasCodes() and fx.Dof_User_Active == 1 and cv.wh_ui_photomodeVignetteIntensity == 0.3, "F2 in the pause"); press("still"); frame(3); clean("F2 and F3")
start(2, 0); dialog, away = true, true; user(0, 2, 3, 0.6); frame(5); press("still"); frame(3); press("compare"); each(3, function() isSharp("a paused shot without blur"); sent(running, "a paused shot without blur") end); press("still"); frame(3); isLens("F3 while comparing"); sent(running, "F3 while comparing")
-- a pause while playing keeps the look of the photo with its distortion
M.last.lens, M.last.distortion, M.last.flareOn = 1, 100, 1
start(2, 0); press("still"); frame(3); assert(hasGlow()); paused("a pause while playing"); for presses = 1, 3 do press("compare"); frame(2) end press("still"); frame(3); clean("F3 while comparing")
-- a window lights the picture, so it stays in all three
press("still"); frame(3); M.canDrawWindows, M.windows[1].on, M.windows[1].exposure, M.allWindows = true, 1, 1, 1; frame(2); local tile = fx.FilterArtifacts_GrainTile; assert(tile ~= 0 and tile ~= 1, "no window " .. tile); for _ = 1, 4 do press("compare"); each(3, function() assert(fx.FilterArtifacts_GrainTile == tile, "F4 takes the windows away") end) end; M.windows[1].on, M.allWindows = 0, 1; press("still"); frame(3)
-- without a lens there is no glass, and the third picture is still sharp
start(2, 0); M.scene.lens = 0; dialog, away = true, true; user(1, 2, 3, 0.6); frame(3); press("compare"); frame(2); assert(cv.r_dofMinZ == 0 and fx.Dof_User_Active == 1); press("compare"); frame(2); assert(cv.r_dofMinZ == 0 and cv.r_DepthOfField == 0); press("compare"); frame(2); clean("no lens"); M.scene.lens = 2

-- grass is made ready for the view while the time stands, and the variable comes back however the pause ends
do
	local PLANTS = "e_MergedMeshesForceUpdate"
	for _, before in ipairs({ 0, 1 }) do
		local ways = { F3 = function() press("still") end, load = function() M:OnUnloadStart(); M:OnGameplayStarted() end, fault = function() local hold = M.HoldStill; M.HoldStill = function() error("a fault") end; M.Tick(); M.HoldStill = hold; assert(M.lastError:find("a fault")); M.lastError = nil end, start = nil }
		for way, act in pairs(ways) do
			start(2, 0); cv[PLANTS] = before; dialog, away = true, true; user(1, 2, 3, 0.6); frame(5); assert(cv[PLANTS] == before, "plants before the pause")
			press("still"); assert(cv[PLANTS] == 1, "no plants from the first picture"); frame(5); press("still_menu"); frame(2); M.ResetStill(); frame(2); press("still_menu"); frame(2); assert(cv[PLANTS] == 1, "no plants after a reset")
			act(); assert(not M.still and cv[PLANTS] == before and cv.t_Scale == 1, "plants after " .. way .. ": " .. tostring(cv[PLANTS])); frame(3); assert(cv[PLANTS] == before)
		end
		start(2, 0); cv[PLANTS] = before; local enter = M.Enter; M.Enter = function() error("a fault") end; local ok = pcall(M.SwitchStill); M.Enter = enter; assert(not ok and not M.still and cv[PLANTS] == before, "plants after a pause that did not begin"); M.lastError = nil; frame(3)
		for _ = 1, 3 do press("still"); frame(2); assert(cv[PLANTS] == 1); press("still"); frame(2); assert(cv[PLANTS] == before) end
	end
	cv[PLANTS] = nil
end

-- by chance: whatever comes when, a comparison has the glass of the lens, and F2 at the end leaves nothing
math.randomseed(7); local steps, compared = 0, 0
for run = 1, 300 do
	start(2, math.random(0, 2)); local isScene = false
	for _ = 1, 40 do
		local what = math.random(9)
		if what <= 4 then press("compare") elseif what == 5 then press("still") elseif what == 6 then press("toggle") elseif not M.still then
			if what == 7 then isScene = not isScene; dialog, away = isScene, isScene; user(isScene and 1 or 0, isScene and 2 or 0.5, isScene and 3 or 1, isScene and 0.6 or 1) elseif isScene then user(math.random(0, 1), math.random(1, 9), math.random(2, 30), math.random(3, 9) / 10) end
		end
		frame(math.random(1, 4)); steps = steps + 1
		if M.compared > 0 and (M.still or M.shot or M.borrowed or M.playing) then
			frame(2); compared = compared + 1; assert(cv.r_dofMinZ > 4096 and cv.r_DepthOfField == 2, "run " .. run .. ": a comparison without glass")
			assert(M.compared == 3 and M.still and hasCodes() and built.flares == 0 and built.halation == 0 or M.compared == 1 and (fx.Dof_Active == 0 and not hasCodes() or hasCodes() and blurStep() == 0) or M.compared == 2 and hasCodes() and blurStep() == 0, "run " .. run .. ": not the picture " .. M.compared)
		end
	end
	if M.still then press("still"); frame(2) end
	dialog, away = false, false; user(0, 0.5, 1, 1); frame(3); while M.game.play > 0 do press("toggle"); frame(2) end frame(60); clean("run " .. run)
end
for run = 1, 200 do
	start(2, 0); local near = math.random() < 0.5 and 0.3 or 0.8
	local function shot() film = { Dof_Active = math.random(0, 1), Dof_FocusDistance = math.random(1, 9), Dof_FocusRange = math.random(2, 30), Dof_BlurAmount = math.random(1, 9) / 10, Dof_FocusMinZ = near, Dof_FocusMinZScale = 0.5 } end
	shot(); frame(6)
	for _ = 1, 40 do
		local what = math.random(8)
		if what <= 4 then press("compare") elseif what == 5 then press("still") elseif what == 6 then press("toggle") elseif not M.still then shot() end
		frame(math.random(1, 4)); steps = steps + 1
		if M.compared > 0 then
			frame(3); compared = compared + 1; assert(cv.r_dofMinZ > 4096 and cv.r_DepthOfField == 2 and (near < 0.45 or fx.Dof_FocusMinZ < 0.01), "cutscene run " .. run .. ": a comparison without glass")
			assert(hasCodes() and blurStep() == 0 or M.compared == 1 and not hasCodes() and fx.Dof_BlurAmount < 1, "cutscene run " .. run .. ": not the picture " .. M.compared)
		end
	end
	if M.still then press("still"); frame(6) end
	film = nil; fx.Dof_Active = 0; frame(150); for name, value in pairs(own) do assert(cv[name] == value, "cutscene run " .. run .. ": " .. name .. " stays " .. tostring(cv[name])) end
	assert(fx.Dof_Active == 0 and not hasCodes() and not M.playing and not M.glassSent and not hook, "cutscene run " .. run .. ": something is still on")
end
print(string.format("F4: %d steps by chance, %d of them in a comparison", steps, compared))
print("all steps right")
