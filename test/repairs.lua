-- repairs.lua HERE LANGUAGE sdr x : what three checkers have found in the joined 1.8.0 (check3/REPAIRS.md)
local items = {}
ALONE = function(element, name, a, b, c, d)
	if element == "CinemaLensesHands" or element == "CinemaLensesPanel" then return not DEAD and name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
local ONLY = arg[5]
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx, engine, X)
	local M = CinemaLenses
	cv.i_mouse_sensitivity, cv.wh_photomode_CameraBaseSpeed = 0.7, 0.1
	fx.clr_VisualArtifacts_ColorTint = { x = 1, y = 1, z = 1 }
	local function row(key, value) for i, r in ipairs(X.rows()) do if r.key == key then M.TakeStillRow(i, value) end end c.frame(2) end
	local function talk(far) X.next("talk") X.blurred, X.metres, X.shotFov = true, far, 25 fx.Dof_User_Active, fx.Dof_User_FocusDistance, fx.Dof_User_FocusRange, fx.Dof_User_BlurAmount = 1, far, 3, 0.8
		X.people = {} X.planes = { { x = 0, y = X.shotPos.y + far, z = 0, n = { x = 0, y = -1, z = 0 } } } c.frame(20) end
	local tests = {}
	function tests.focus()
		local far = {}
		for _, isProbe in ipairs({ true, false }) do
			talk(2) c.down("F3") c.frame(3) c.down("F1") row("focus", 20) if isProbe then row("lens", 6) end c.down("F1") c.down("F3") c.frame(30)
			talk(5) c.down("F3") c.frame(3) c.down("F1") if isProbe then assert(M.last.lens == 6 and M.last.focus == 0) row("lens", 2) end
			assert(M.last.lens == 2 and M.last.focus == M.sceneUsual.focus, "the focus of an earlier shot comes back: " .. M.last.focus)
			row("focus", 21) row("lens", 6) row("lens", 2) assert(M.last.focus == 21, "the probe forgets the focus of the same shot") row("lens", 6) row("lens", 2) row("focus", M.sceneUsual.focus) c.down("F1") c.down("F3") c.frame(30)
		end
	end
	function tests.take()
		for _, what in ipairs({ "talk", "play" }) do
			if what == "talk" then talk(3) else X.next("play") X.people = {} X.planes = { { x = 0, y = 2903, z = 0, n = { x = 0, y = -1, z = 0 } } } c.frame(20) end
			c.down("F3") c.frame(3) c.down("F1") row("focus", 0) row("tipLight", 60) c.down("F1") c.frame(10) c.move("forward", "press") c.frame(100) c.move("forward", "release") c.frame(30)
			assert(math.abs(M.still.p.y - M.still.from.y) > 1, "the camera has not flown")
			local shown = {}
			for _, zoom in ipairs({ 20, 0 }) do
				local isHidden, taken = false, 0
				c.down("F1") for i, r in ipairs(X.rows()) do if r.key == "zoom" then M.TakeStillRow(i, zoom) end end c.down("F1")
				for _ = 1, 45 do
					c.frame(1) local lamp for _, e in pairs(X.ents) do if e.class == "Light" then lamp = e end end
					local p = M.still.p local off = math.abs(lamp.p.x - p.x) + math.abs(lamp.p.y - p.y) + math.abs(lamp.p.z - p.z)
					if (fx.ImageGhosting_Amount or 0) >= 1 then taken = taken + 1 else assert(off < 1e-3, what .. ", zoom " .. zoom .. ": the lamp is " .. off .. " m from the camera in a picture that is seen") shown[#shown + 1] = fx.Dof_FocusMax or 0 end
				end
				if what == "play" or zoom == 0 then assert(taken > 0, "no picture from the eyes of the player") end
			end
			if what == "talk" then local last = shown[#shown] for i = #shown - 30, #shown do assert(math.abs(shown[i] / last - 1) < 1e-6, "the blur jumps for one picture: " .. shown[i] .. " beside " .. last) end end
			c.down("F1") row("tipLight", 0) row("focus", M.sceneUsual.focus) row("zoom", 0) c.down("F1") c.down("F3") c.frame(30)
		end
	end
	function tests.pointer()
		X.next("play") c.frame(5) DEAD = true c.enter() c.frame(5) cv[X.lens] = 6 c.frame(5) assert(math.abs(cv.i_mouse_sensitivity - 0.7) > 0.1, "the probe does not slow the turn")
		c.down("m") c.frame(1) c.up("m") c.frame(10) assert(game.menu and M.panel.isBroken) assert(math.abs(cv.i_mouse_sensitivity - 0.7) < 1e-9, "the pointer of the page of the game is slow: " .. cv.i_mouse_sensitivity)
		c.down("m") c.frame(1) c.up("m") c.frame(10) assert(not game.menu and math.abs(cv.i_mouse_sensitivity - 0.7) > 0.1, "the camera is not slowed after the page")
		c.leave() DEAD = false c.frame(60) assert(math.abs(cv.i_mouse_sensitivity - 0.7) < 1e-9)
	end
	--- The game begins to fade to black while the scene stands: its map takes every key below it, and without time the fade never ends.
	function tests.fade()
		local given = dofile(arg[1] .. "/keymaps.lua")(io.open(arg[1] .. "/keys.xml"):read("*a"))
		local function gives(key, action, what) local list = given(maps, key) assert(#list == (action and 1 or 0) and list[1] == action, what .. ": " .. key .. " gives " .. (#list == 0 and "nothing" or table.concat(list, " "))) end
		local WANTED = { f2 = "toggle", f3 = "still", f4 = "compare" }
		for _, world in ipairs({ "talk", "play" }) do
			if world == "talk" then talk(3) maps.dialog = true else X.next("play") c.frame(20) end
			for key, action in pairs(WANTED) do gives(key, "cinema_lenses_" .. action, world) end
			for _, fade in ipairs({ "none", "fader", "fader_fading", "no_input" }) do
				c.down("F3") c.frame(3) assert(M.still) maps[fade] = true
				for key, action in pairs(WANTED) do gives(key, "cinema_lenses_" .. action, world .. " frozen, " .. fade) end
				for key, action in pairs({ f1 = "menu", w = "forward", escape = "leave", maxis_x = "yaw" }) do gives(key, "cinema_lenses_still_" .. action, world .. " frozen, " .. fade) end
				c.down("F3") c.frame(5) assert(not M.still)
				if fade ~= "none" then gives("f3", nil, world .. " in a fade") gives("w", nil, world .. " in a fade") end
				maps[fade] = nil c.frame(30)
			end
			maps.dialog = nil
		end
	end
	c.frame(5)
	for name, test in pairs(tests) do if not ONLY or ONLY == name then test() print("ok " .. name) end end
end
dofile(arg[1] .. "/host_x.lua")
