-- macro.lua HERE LANGUAGE sdr|hdr x : the probe lens with a dragged window, the colour profile, the mouse of the windows and the slowed camera at once, in photo mode and in a frozen shot
local items = {}
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesHands" or element == "CinemaLensesPanel" then return name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
local TINT = "clr_VisualArtifacts_ColorTint"
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx)
	local M = CinemaLenses; local P = M.panel
	local W = 1080 * 3440 / 1440
	local OWN = { wh_pl_NearZ = 0.05, wh_photomode_CameraBaseSpeed = 0.1, i_mouse_sensitivity = 0.7, cl_fov = 60, cl_hfov = 60, cl_fovBlendTime = 0.2 }
	for name, value in pairs(OWN) do cv[name] = value end
	fx[TINT] = { x = 1, y = 1, z = 1 }
	local function near(a, b, what) assert(math.abs(a - b) < 1e-6 * math.max(1, math.abs(b)), what .. ": " .. tostring(a) .. ", wanted " .. tostring(b)) end
	local function given(what) c.frame(40) for name, value in pairs(OWN) do near(cv[name], value, what .. ", " .. name) end assert(not M.tip, what .. ": the lamp stays") assert(fx.VisualArtifacts_Interlacing == nil or fx.VisualArtifacts_Interlacing == 0, what .. ": the pass runs") assert(fx[TINT].x == 1, what .. ": the profile stays") assert((fx.ImageGhosting_Amount or 0) == 0, what .. ": a picture is kept") end
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(20) end
	local function tab(name) for i in ipairs(P.tabs) do P.ChooseTab(i) if P.tabName == name then return c.frame(2) end end error("no tab " .. name) end
	local function row(k) for i, r in ipairs(P.rows) do if (r.key or r.still) == k then return i - 1, r end end error("no row " .. k) end
	local function step(k, direction, n) for _ = 1, n or 1 do c.event("CinemaLensesPanel", "OnPanel", "step", (row(k)), direction) c.frame(2) end end
	local function text(k) return P.shown[row(k) + 1].text end
	local function mouse(what, x, y) c.event("CinemaLensesPanel", "OnPointer", what, x / W * 1920, y, "false") c.frame(1) end
	local function profile(what) assert(fx[TINT].x == 1 + (64 + 1) / 2 ^ 20, what .. ": the profile is gone") end
	local function window() M.canDrawWindows = true M.window = 1 M.windows[1] = { on = 1, shape = 0, look = 0, exposure = 1, x = -30, y = 0, width = 50, height = 45, feather = 40, rotation = 0, temperature = 0, saturation = 0, contrast = 0, tint = 0, isUsed = true } M.allWindows = 1 M.ShowWindow(M.last) c.frame(2) end
	local PROBE = 6
	local function toProbe() tab("lens") while M.last.lens ~= PROBE do step("lens", 1) end end
	local function isProbe(what) assert(M.last.lens == PROBE and M.last.tstop == 10 and M.last.focus == 0 and M.Rig().cameraSpeed == 20, what .. ": not the settings of the probe") end
	local function isFirst(what) assert(M.last.lens == 2 and M.last.tstop == 3 and M.last.focus == M.photoUsual.focus and M.last.focal == 5 and M.last.flareOn == 0 and M.last.halation == 0 and M.last.grade == 0 and M.last.splitTone == 0 and M.Rig().cameraSpeed == 100 and M.Rig().tipLight == 0 and (cv.wh_ui_photomodeGrid or 0) == 0, what .. ": not the first photo") end
	local function drag(what, isStill)
		tab("windows") local w = M.windows[1] local g, x, turned = M.hands.Shape(w), w.x, M.still and M.still.yaw
		mouse("move", g.x, g.y) mouse("down", g.x, g.y) near(cv.i_mouse_sensitivity, 0.7, what .. ": the pointer is slow") for i = 1, 6 do mouse("move", g.x + 15 * i, g.y) end near(w.x - x, 90 / (W / 2) * 100, what .. ": the window does not follow the pointer one to one") mouse("up", g.x + 90, g.y) c.frame(5)
		if M.still then assert(M.still.yaw == turned, what .. ": the camera turns with the window") end
		w.x = -30 M.ShowWindow(M.last) c.frame(2)
	end
	c.frame(5) given("playing")
	-- photo mode: the first opening, then all at once
	c.enter() c.frame(5) isFirst("the first opening") near(cv.wh_photomode_CameraBaseSpeed, 0.1, "speed of the first photo") near(cv.wh_pl_NearZ, 0.05, "near end of the first photo")
	key("m") window() tab("picture") step("grade", 1) profile("photo mode") toProbe() isProbe("photo mode") assert(M.last.focal == 0) profile("the probe") near(cv.wh_pl_NearZ, 0.005, "near end of the probe")
	assert(text("cameraSpeed") == (arg[2] == "Czech" and "4,4" or "4.4"), "the speed says " .. text("cameraSpeed")) step("tipLight", 1, 2) assert(M.tip and text("tipLight") == "10") step("focus", 1, 9) assert(DISTANCE == nil and M.last.focus == 9 and P.rows[row("focus") + 1].options[10] == "@ui_lens_d0_02")
	drag("photo mode with the probe") profile("after the drag") assert(M.last.lens == PROBE)
	local slow = M.SpeedOf(20) near(cv.wh_photomode_CameraBaseSpeed, 0.1 * slow, "the speed with an open menu") key("m") c.frame(5) near(cv.i_mouse_sensitivity, 0.7 * slow, "the slowed turn without the menu") key("m") near(cv.i_mouse_sensitivity, 0.7, "the pointer again")
	c.down("o") c.frame(3) c.up("o") c.frame(20) assert(M.edit) near(cv.i_mouse_sensitivity, 0.7, "the pointer of the editor") c.down("Escape") c.frame(2) c.up("Escape") c.frame(40) assert(not M.edit)
	if not P.isShown then key("m") end tab("windows") key("r") isProbeLeft = M.last.lens == PROBE assert(isProbeLeft and M.Rig().cameraSpeed == 20, "R of the windows takes the probe away")
	tab("lens") key("r") profile("R of the lens") M.last.grade, cv.g_fraglimit = 0, 0 c.frame(3) isFirst("R of the lens") near(cv.wh_photomode_CameraBaseSpeed, 0.1, "speed after R") near(cv.wh_pl_NearZ, 0.05, "near end after R")
	toProbe() step("tipLight", 1) step("cameraSpeed", 1) key("t") c.frame(3) isFirst("T") assert(not M.tip)
	toProbe() isProbe("again") step("lens", 1) assert(M.last.lens == 0 and M.last.tstop == 3 and M.Rig().cameraSpeed == 100, "without a lens after the probe") step("lens", 1, 5) assert(M.last.lens == 5 and M.last.focus == M.photoUsual.focus) step("lens", 1) step("cameraSpeed", 1) step("lens", -1) assert(M.Rig().cameraSpeed == 25 and M.last.tstop == 3, "a moved speed does not stay")
	for _, direction in ipairs({ 1, -1 }) do for _ = 1, 30 do step("focus", direction) assert(not M.IsProbeFocus(M.last.focus), "a distance of the probe for another lens") end end
	toProbe() step("tipLight", 1) c.leave() given("after photo mode")
	c.enter() c.frame(5) assert(M.last.lens == PROBE and M.Rig().cameraSpeed == 20 or M.Rig().cameraSpeed == 25, "the next photo forgets") key("m") key("t") key("m") c.leave() given("after T")
	-- a frozen shot: the camera flies slowed with the probe, the window and the profile stay, the pointer does not turn it
	fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = 1, 3, 6, 1 local head = player.actor.GetHeadPos player.actor.GetHeadPos = function() return { x = 9, y = 0, z = 0 } end c.frame(5) assert(M.shot, "no shot")
	for state = 0, 4 do
		local what = "a frozen shot, state " .. state
		M.strength.scene, M.last.grade = state, 0 c.frame(5) key("F3") assert(M.still and M.still.shot and M.Rig().cameraSpeed == 100 and M.Rig().tipLight == 0, what) key("F1") window()
		tab("lens") step("cameraSpeed", -1, 4) step("tipLight", 1) assert(M.strength.scene == state and M.Rig().cameraSpeed == 80 and M.tip, what .. ": speed or lamp change the blur") key("t") c.frame(2) window()
		M.strength.scene = state tab("picture") M.last.grade = 0 step("grade", 1) profile(what) toProbe() isProbe(what) assert(M.strength.scene >= 2, what .. ": the probe does not show") drag(what) profile(what .. ", drag")
		key("F1") local p = M.still.p.y c.down("w") c.frame(120) assert(M.still.p.y > p and M.still.p.y - p < 2 * M.SpeedOf(20) + 1e-6, what .. ": not a slow flight, " .. M.still.p.y - p) player.OnAction(player, "cinema_lenses_still_yaw", "always", 100) c.frame(90) near(M.still.yaw, -0.2 * M.SpeedOf(20), what .. ": the slowed turn") c.up("w") c.frame(120) M.still.yaw = 0
		assert(M.still.taken and cv.wh_pl_NearZ == 0.005 and cv.cl_fov == 60, what .. ": no near end") profile(what .. ", flown") key("F1") drag(what .. ", flown") key("F2") assert(M.strength.scene == 1) profile(what .. ", F2") key("F4") assert(M.strength.scene == 2) isProbe(what .. ", F4") profile(what .. ", F4")
		tab("lens") key("r") c.frame(2) assert(M.last.lens == 2 and M.Rig().cameraSpeed == 100 and M.strength.scene == 2, what .. ": R") profile(what .. ", R") toProbe() key("t") c.frame(2) assert(M.last.lens == 2 and M.Rig().cameraSpeed == 100 and M.last.grade == 0, what .. ": T") toProbe() step("lens", -1, 4) assert(M.last.lens == 2 and M.last.tstop == 3 and M.last.focus == M.sceneUsual.focus, what .. ": the next lens")
		key("F3") given(what .. ", the scene goes on") M.ClearWindows()
	end
	-- the photo and the scenes have their own speed; a fault in the middle gives everything back
	key("F3") key("F1") toProbe() c.down("F1") c.up("F1") c.down("w") c.frame(30) local hold = M.HoldStill M.HoldStill = function() error("a fault") end M.Tick() M.HoldStill = hold assert(tostring(M.lastError):find("a fault")) M.lastError = nil c.up("w") given("a fault") M.scene.lens, M.scene.focus, M.scene.tstop = 2, M.sceneUsual.focus, 3
	fx.Dof_User_Active = 0 player.actor.GetHeadPos = head c.frame(30) c.enter() c.frame(5) assert(M.Rig().cameraSpeed == 100 and M.last.lens == 2, "the probe of the scene comes to the photo") c.leave() given("at the end") assert(not M.lastError, M.lastError)
	print("the probe with windows, profile and mouse: all right")
end
dofile(arg[1] .. "/host.lua")
