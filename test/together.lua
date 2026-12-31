-- together.lua HERE LANGUAGE sdr|hdr x : windows by mouse and the colour profile at once: photo mode, a frozen shot in every state of the blur and in a wide one, the saved photo, T and R, playing afterwards
local items, hands = {}, {}
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesHands" then hands[name] = (hands[name] or 0) + 1 return name == "IsReady" and "1" or nil end
	if element == "CinemaLensesPanel" then return name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
local TINT = "clr_VisualArtifacts_ColorTint"
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx)
	local M = CinemaLenses; local P = M.panel
	local W = 1080 * 3440 / 1440
	fx[TINT] = { x = 1, y = 1, z = 1 }
	local CODE for i = 1, 60 do local k, v = debug.getupvalue(M.SendWindows, i) if k == "WINDOW_CODES" then CODE = v[1][1] end end
	local OFF = fx[CODE] or 0
	local function drawn() return (fx[CODE] or 0) > 4096 and fx.FilterArtifacts_GrainTile == 4096 and fx.VisualArtifacts_Interlacing > 0 end
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(20) end
	local function tab(name) for i in ipairs(P.tabs) do P.ChooseTab(i) if P.tabName == name then return c.frame(2) end end error("no tab " .. name) end
	local function tint(a, b, d, what) local t = fx[TINT] local x, y, z = (t.x - 1) * 2 ^ 20, (t.y - 1) * 2 ^ 20, (t.z - 1) * 2 ^ 20 assert(x == 64 + a and y == b and z == 100 + d, what .. ": the profile is " .. x .. " " .. y .. " " .. z) end
	local function neutral(what) local t = fx[TINT] assert(t.x == 1 and t.y == 1 and t.z == 1, what .. ": the profile is still there") assert((fx.FilterArtifacts_GrainTile or 1) == 1 or fx.FilterArtifacts_GrainTile == 0, what .. ": the pass keeps " .. tostring(fx.FilterArtifacts_GrainTile)) assert((fx[CODE] or 0) == OFF, what .. ": the window is still there") assert((fx.VisualArtifacts_Interlacing or 0) == 0, what .. ": the pass runs") end
	local function mouse(what, x, y) c.event("CinemaLensesPanel", "OnPointer", what, x / W * 1920, y, "false") c.frame(1) end
	local function row(k) for i, r in ipairs(P.rows) do if (r.key or r.still) == k then return i - 1, r end end error("no row " .. k) end
	local function step(k, direction) c.event("CinemaLensesPanel", "OnPanel", "step", (row(k)), direction) c.frame(2) end
	local function blur() local t = {} for k, v in pairs(fx) do if k:find("Dof") and type(v) == "number" then t[k] = v end end t.cvar = cv.r_DepthOfField return t end
	local function sameBlur(a, what) local b = blur() for k, v in pairs(a) do assert(math.abs(v - b[k]) < 1e-6, what .. ": the blur moves, " .. k .. " " .. v .. " -> " .. b[k]) end for k, v in pairs(b) do assert(a[k] or v == 0, what .. ": the blur begins, " .. k) end end
	local function drag(what)
		tab("windows") local w = M.windows[1] assert(visible.CinemaLensesHands, what .. ": no handles")
		local g, x, rotation = M.hands.Shape(w), w.x, w.rotation
		mouse("move", g.x, g.y) mouse("down", g.x, g.y) for i = 1, 6 do mouse("move", g.x + 15 * i, g.y - 5 * i) end mouse("up", g.x + 90, g.y - 30) c.frame(5)
		assert(w.x > x + 5 and w.rotation == rotation, what .. ": the window does not follow the mouse") assert(not M.hands.grab, what .. ": the drag goes on")
		assert(drawn(), what .. ": the shader has no window")
		w.x = -30 M.ShowWindow(M.last) c.frame(2)
	end
	local function windowOn() M.canDrawWindows = true M.window = 1 M.windows[1] = { on = 1, shape = 0, look = 0, exposure = 1, x = -30, y = 0, width = 50, height = 45, feather = 40, rotation = 0, temperature = 0, saturation = 0, contrast = 0, tint = 0, isUsed = true } M.allWindows = 1 M.ShowWindow(M.last) c.frame(2) end
	-- photo mode for the first time: no profile
	c.frame(5) neutral("playing") c.enter() c.frame(5) neutral("the first photo") assert(M.last.grade == 0 and M.last.splitTone == 0 and M.last.gradeStrength == 100 and M.last.flareOn == 0 and M.last.halation == 0)
	-- photo mode: both, each leaves the other alone, the saved photo has both and no lines
	key("m") windowOn() drag("photo mode") tab("picture") step("grade", 1) step("grade", 1) tint(2, 100, 0, "photo mode") assert(drawn())
	step("splitTone", 1) tint(2, 100, 5, "split tone in photo mode") drag("photo mode with a profile") tint(2, 100, 5, "after the drag")
	key("x") assert(not visible.CinemaLensesPanel and not visible.CinemaLensesHands) key("e") assert(game.shots[#game.shots] == "clean", "lines in the photo") tint(2, 100, 5, "the saved photo") assert(drawn()) key("x") assert(visible.CinemaLensesPanel)
	-- R belongs to its tab, T to all
	tab("windows") key("r") tint(2, 100, 5, "R in the tab of the windows") windowOn() tab("picture") key("r") assert(M.last.grade == 0 and M.last.splitTone == 0 and M.IsDrawn(1), "R in the tab of the picture") assert(fx[TINT].x == 1)
	step("grade", 1) tint(1, 100, 0, "before T") key("t") assert(fx[TINT].x == 1 and M.last.grade == 0, "T leaves the profile") neutral("after T")
	windowOn() tab("picture") step("grade", 1) c.leave() c.frame(5) neutral("playing after the photo") assert(not visible.CinemaLensesHands)
	-- a frozen shot in all states of the blur, close and wide: neither a drag nor a row of the colour moves the blur or its state
	M.last.grade = 0 fx.Dof_User_Active = 1 fx.Dof_User_FocusDistance = 3 fx.Dof_User_FocusRange = 6 fx.Dof_User_BlurAmount = 1 local head = player.actor.GetHeadPos player.actor.GetHeadPos = function() return { x = 9, y = 0, z = 0 } end c.frame(5) assert(M.shot, "no shot")
	local kept = M.KeptBlur
	for _, share in ipairs({ 1, 0 }) do
		for state = 0, 4 do
			local what = "a frozen shot, state " .. state .. (share < 1 and ", wide" or "")
			if share < 1 then M.KeptBlur = function() return 0 end end
			M.strength.scene = state c.frame(5) neutral(what .. ", running") key("F3") assert(M.still and M.still.shot, what) key("F1") assert(M.last.grade == (state + 1 - share > 0 and 1 or 0), what .. ": the choice of the last frozen shot") M.last.grade = 0 windowOn() c.frame(5) tab("windows") c.frame(5)
			local before = blur() drag(what) sameBlur(before, what .. ", drag") assert(M.strength.scene == state, what .. ": the drag changes the state")
			tab("picture") step("grade", 1) tint(1, 100, 0, what) step("gradeStrength", -1) tint(1, 95, 0, what) step("splitTone", -1) tint(1, 95, -5, what)
			sameBlur(before, what .. ", profile") assert(M.strength.scene == state, what .. ": a row of the colour changes the state")
			drag(what .. ", with a profile") tint(1, 95, -5, what .. ", after the drag") sameBlur(before, what .. ", both")
			key("F2") assert(M.strength.scene == (state == 1 and 0 or 1), what .. ": F2") tint(1, 95, -5, what .. ", F2") assert(drawn())
			key("F4") assert(M.strength.scene == 2, what .. ": F4") tint(1, 95, -5, what .. ", F4") key("F4") assert(M.strength.scene == 3) tint(1, 95, -5, what .. ", F4 again") assert(drawn())
			tab("lens") local _, r = row("scene") c.event("CinemaLensesPanel", "OnPanel", "step", (row("scene")), 1) c.frame(2) assert(M.strength.scene == 4 and #r.options == 5, what .. ": the row of the strength") tint(1, 95, -5, what .. ", the row of the strength")
			key("t") assert(M.strength.scene == 2 and M.last.grade == 0 and M.last.splitTone == 0 and M.last.gradeStrength == 100, what .. ": T") assert(fx[TINT].x == 1, what .. ": T leaves the profile")
			tab("picture") step("grade", 1) tint(1, 100, 0, what .. ", after T") key("F3") neutral(what .. ", the scene goes on") assert(not visible.CinemaLensesHands and not visible.CinemaLensesPanel) c.frame(30) neutral(what .. ", the running scene")
			M.KeptBlur = kept M.ClearWindows()
		end
	end
	fx.Dof_User_Active = 0 player.actor.GetHeadPos = head c.frame(30) neutral("playing at the end") assert(not M.lastError, M.lastError)
	print("windows and profile together: all right, handles drawn " .. hands.SetWindow .. " times")
end
dofile(arg[1] .. "/host.lua")
