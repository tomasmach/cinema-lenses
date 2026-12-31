-- hands.lua HERE LANGUAGE sdr|hdr x : the windows by mouse in the picture, in the menu of photo mode, of a frozen scene and in the editor
local items, drawn, aspect = {}, {}, nil
PANEL = { rows = {}, keys = {} }
ALONE = function(element, name, a, b, c, ...)
	if element == "CinemaLensesHands" then
		if name == "ClearWindow" then drawn[a] = nil elseif name == "SetPicture" then aspect = a
		elseif name == "SetWindow" then local v = { ... }; drawn[a] = { isChosen = b, kind = c, x = v[1], y = v[2], width = v[3], height = v[4], turn = v[5], feather = v[6], part = v[7], turnX = v[8], turnY = v[9] } end
		return name == "IsReady" and "1" or nil
	end
	if element == "CinemaLensesPanel" then
		if name == "ClearRows" then PANEL.rows = {} elseif name == "AddRow" then PANEL.rows[#PANEL.rows + 1] = { label = b } elseif name == "SetRow" then PANEL.rows[a + 1].text = b end
		return name == "IsReady" and "1" or nil
	end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = ({ ... })[1] } elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {}
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx)
	local M = CinemaLenses; local P, H = M.panel, M.hands
	local function up(f, n) for i = 1, 80 do local k, v = debug.getupvalue(f, i); if k == n then return v end end end
	local Lens = up(M.SendWindows, "Lens")
	local ASPECT = 3440 / 1440
	local W = 1080 * ASPECT
	local isEditor = false
	local function isAcross(label) return label:find("Vlevo") or label:find("Left") end
	local function near(a, b, tolerance, what) assert(math.abs(a - b) <= tolerance, string.format("%s: %.3f instead of %.3f", what, a, b)) end
	local PANEL_FROM = W - (900 + 84) * 0.7 * 1080 / 1920 * 16 / 9
	--- The mouse as the movies send it, x and y in 1080ths of the picture height.
	local function mouse(what, x, y)
		local px, py = x / W * 1920, y
		if isEditor then
			c.event("CinemaLensesWindows", "OnMouse", px, py)
			if what ~= "move" then c.event("CinemaLensesWindows", "OnButton", 1, tostring(what == "down")) end
		else
			c.event("CinemaLensesPanel", "OnPointer", what, px, py, tostring(x >= PANEL_FROM and y < 700))
		end
		c.frame(1)
	end
	local function drag(x, y, toX, toY, steps)
		mouse("move", x, y) mouse("down", x, y)
		for i = 1, steps or 12 do mouse("move", x + (toX - x) * i / (steps or 12), y + (toY - y) * i / (steps or 12)) end
	end
	local function set(number, w)
		M.window = number
		local one = { on = 1, shape = 0, look = 0, exposure = 1, x = -30, y = 0, width = 50, height = 45, feather = 40, rotation = 0, temperature = 0, saturation = 0, contrast = 0, tint = 0, isUsed = true }
		for k, v in pairs(w) do one[k] = v end
		M.windows[number], M.allWindows = one, 1
		M.ShowWindow(M.last) c.frame(1)
	end
	local function clear() M.ClearWindows() M.ShowWindow(M.last) M.hands.side = {} mouse("move", 5, 5) c.frame(60) end
	local function now() return M.windows[M.window] end
	local function rotated(g, x, y) local s = math.rad(g.turn) return g.x + x * math.cos(s) - y * math.sin(s), g.y + x * math.sin(s) + y * math.cos(s) end
	local function code(name) local w = {} for k, v in pairs(now()) do w[k] = v end w.shape = w.shape + 1 return { Lens.window(w) } end

	--- What the shader reads from the codes, step by step as in LensUnpackWindow.
	local function read(w)
		local copy = {} for k, v in pairs(w) do copy[k] = v end copy.shape = w.shape + 1
		local a, b = Lens.window(copy)
		a = a - 4096
		local x, y = a % 201, math.floor(a / 201) % 201
		local width, height, turn, feather = b % 61, math.floor(b / 61) % 61, math.floor(b / 3721) % 101, math.floor(b / 375821)
		return { x = x / 200 * W, y = (1 - y / 200) * 1080, width = 1080 * 0.03 * 50 ^ (width / 60), height = 1080 * 0.03 * 50 ^ (height / 60), turn = -90 + turn * 1.8, feather = feather / 40, shape = math.floor(a / (201 * 201 * 61)) }
	end
	local function same(g, w, what) local r = read(w) for _, k in ipairs({ "x", "y", "width", "height", "turn", "feather" }) do near(g[k], r[k], 1e-6 * math.max(1, r[k]), what .. " " .. k) end end

	math.randomseed(7)
	local function scenarios(name)
		M.canDrawWindows = true
		clear()
		assert(not next(drawn), name .. ": something is drawn without a window")
		-- the outline is what the shader does, for any window
		for _ = 1, 200 do
			local w = { shape = math.random(0, 5), x = math.random() * 200 - 100, y = math.random() * 200 - 100, width = math.random() * 100, height = math.random() * 100, feather = math.random() * 100, rotation = math.random() * 180 - 90 }
			set(1, w)
			same(assert(drawn[1], name .. ": no outline"), now(), name .. " shape " .. w.shape)
			assert(drawn[1].isChosen and drawn[1].kind == math.floor(w.shape / 2)) near(aspect, ASPECT, 1e-9, "aspect")
			assert(math.floor(tonumber(code()[3]) / 41 ^ 4) == 0 and not M.IsOutlined(), "the shader draws its outline too")
		end
		clear()

		-- nothing moves without the button, what is under the cursor lights up
		set(1, {})
		local g = drawn[1]
		local before = { now().x, now().y, now().width }
		local soft = 1 + g.feather
		for _, one in ipairs({ { g.x + 30, g.y + 20, 1, "inside" }, { g.x + g.width, g.y, 2, "right" }, { g.x, g.y + g.height, 3, "bottom" }, { g.x - g.width, g.y, 4, "left" }, { g.x, g.y - g.height, 5, "top" },
			{ g.x + g.width * 0.7071, g.y + g.height * 0.7071, 6, "corner" }, { g.x - g.width * 0.7071, g.y - g.height * 0.7071, 8, "corner opposite" }, { g.x + g.width * soft, g.y, 10, "soft edge" }, { g.x + g.turnX, g.y + g.turnY, 11, "turn" },
			{ g.x + g.width * math.cos(0.35), g.y + g.height * math.sin(0.35), 2, "edge beside the handle" }, { g.x + g.width * 1.2, g.y, 0, "between the lines" }, { g.x - g.width * 3, 1000, 0, "far away" } }) do
			mouse("move", one[1], one[2]) assert(drawn[1].part == one[3], name .. ": " .. one[4] .. " is part " .. drawn[1].part)
		end
		assert(before[1] == now().x and before[2] == now().y and before[3] == now().width, name .. ": the window moves without the button")

		-- a press alone changes nothing, a drag keeps the grabbed point under the cursor
		mouse("move", g.x + 30, g.y + 20) mouse("down", g.x + 30, g.y + 20) same(drawn[1], now(), "press") assert(now().x == before[1])
		for i = 1, 40 do mouse("move", g.x + 30 + 5 * i, g.y + 20 - 3 * i) near(drawn[1].x, g.x + 5 * i, 0.01, "move x") near(drawn[1].y, g.y - 3 * i, 0.01, "move y") assert(drawn[1].part == 1) local r = read(now()) near(r.x, drawn[1].x, W / 400 + 0.01, "light x") near(r.y, drawn[1].y, 2.71, "light y") end
		if not isEditor then local x, y for _, r in ipairs(PANEL.rows) do if isAcross(r.label) then x = r.text elseif (r.label:find("Dolů") or r.label:find("Down")) then y = r.text end end assert(x and x == string.format("%s%.0f", now().x < 0 and "–" or "+", math.abs(now().x)), "the row does not show " .. now().x .. " but " .. tostring(x)) assert(y) end
		mouse("up", g.x + 230, g.y - 100) same(drawn[1], now(), "after the release") assert(not H.grab)
		if not isEditor then c.frame(2) for _, r in ipairs(PANEL.rows) do assert(not isAcross(r.label), "the rows of the place stay after the drag") end end
		local rest = now().x
		mouse("move", 300, 300) assert(now().x == rest, "it goes on after the release")

		-- sizes, in every rotation and shape: the grabbed point of the edge stays under the cursor
		for shape = 0, 3 do for _, turn in ipairs({ 0, 36, -54, 90 }) do
			for part = 0, 3 do
				clear() set(1, { shape = shape, rotation = turn, x = -20, y = 0, width = 50, height = 40, feather = 30 })
				g = drawn[1]
				local isWide = part % 2 == 0
				local dx, dy = isWide and (part == 0 and 1 or -1) or 0, isWide and 0 or (part == 1 and 1 or -1)
				local size, other = isWide and g.width or g.height, isWide and g.height or g.width
				local x, y = rotated(g, dx * size, dy * size)
				local toX, toY = rotated(g, dx * (size + 60), dy * (size + 60))
				drag(x, y, toX, toY)
				near(isWide and drawn[1].width or drawn[1].height, size + 60, 0.05, name .. " size, part " .. part) near(isWide and drawn[1].height or drawn[1].width, other, 1e-6, "the other size")
				mouse("up", toX, toY) same(drawn[1], now(), "size released")
			end
			clear() set(1, { shape = shape, rotation = turn, x = -20, y = 0, width = 50, height = 40, feather = 30 })
			g = drawn[1] local k = shape < 2 and 0.5 ^ 0.5 or 0.5 ^ 0.125
			local x, y = rotated(g, g.width * k, g.height * k) local toX, toY = rotated(g, g.width * k * 1.3, g.height * k * 1.3)
			drag(x, y, toX, toY) near(drawn[1].width / g.width, 1.3, 1e-3, "corner width") near(drawn[1].height / g.height, 1.3, 1e-3, "corner height")
			drag(toX, toY, 9000 * math.cos(1), 9000) near(drawn[1].width / drawn[1].height, g.width / g.height, 1e-3, "ratio at the end of the slider") assert(now().width <= 100 and now().height <= 100) mouse("up", 0, 0)
			-- feather and rotation
			clear() set(1, { shape = shape, rotation = turn, x = -20, y = 0, width = 45, height = 40, feather = 30 }) g = drawn[1]
			x, y = rotated(g, g.width * (1 + g.feather), 0) toX, toY = rotated(g, g.width * (1.2 + g.feather), 0)
			drag(x, y, toX, toY) assert(H.grab.part == 10) near(drawn[1].feather, g.feather + 0.2, 1e-3, "feather") mouse("up", toX, toY)
			clear() set(1, { shape = shape, rotation = turn, x = -20, y = 0, width = 45, height = 40, feather = 30 }) g = drawn[1]
			x, y = rotated(g, g.turnX, g.turnY)
			mouse("move", x, y) mouse("down", x, y) assert(H.grab and H.grab.part == 11, "no handle to turn")
			local reach, from = math.sqrt(g.turnX ^ 2 + g.turnY ^ 2), math.atan2(y - g.y, x - g.x)
			for i = 1, 100 do
				local a = from + math.rad(4 * i) mouse("move", g.x + reach * math.cos(a), g.y + reach * math.sin(a))
				local hx, hy = rotated(drawn[1], drawn[1].turnX, drawn[1].turnY) near(hx, g.x + reach * math.cos(a), 0.05, "turn handle x at " .. 4 * i) near(hy, g.y + reach * math.sin(a), 0.05, "turn handle y at " .. 4 * i) assert(now().rotation >= -90 and now().rotation <= 90)
			end
			mouse("up", 0, 0) same(drawn[1], now(), "turn released")
		end end

		-- feather 0 can be pulled out and pushed back, the edge under it can still be grabbed
		clear() set(1, { feather = 0 }) g = drawn[1]
		mouse("move", g.x + g.width * 0.93, g.y - g.height * 0.37 - 1) assert(drawn[1].part == 2, "edge without feather " .. drawn[1].part)
		drag(g.x + g.width + 13, g.y + 14, g.x + g.width + 93, g.y + 14) assert(H.grab.part == 10, "no soft edge at 0") near(now().feather, 100 * 80 / g.width, 1.5, "feather from 0") drag(g.x + g.width + 93, g.y, g.x, g.y) assert(now().feather == 0) mouse("up", 0, 0)

		-- gradients: the line moves, both soft ends are the feather, the handle turns and stops at the ends
		for shape = 4, 5 do
			clear() set(1, { shape = shape, x = -20, y = 10, feather = 20, rotation = 18 }) g = drawn[1]
			local x, y = rotated(g, 200, 0) drag(x, y, x + 40, y + 60) near(drawn[1].x, g.x + 40, 0.01, "gradient x") near(drawn[1].y, g.y + 60, 0.01, "gradient y") mouse("up", 0, 0)
			for _, side in ipairs({ -1, 1 }) do clear() set(1, { shape = shape, x = -20, y = 10, feather = 20, rotation = 18 }) g = drawn[1] x, y = rotated(g, 250, side * g.feather * 1080) local tx, ty = rotated(g, 250, side * (g.feather * 1080 + 54)) drag(x, y, tx, ty) near(drawn[1].feather, 0.25, 1e-3, "gradient feather") mouse("up", 0, 0) end
			clear() set(1, { shape = shape, x = -20, y = 10, feather = 20, rotation = 18 }) g = drawn[1] x, y = rotated(g, g.turnX, g.turnY) mouse("down", x, y) assert(H.grab.part == 11)
			local reach, from = 90, math.atan2(y - g.y, x - g.x) for i = 1, 40 do mouse("move", g.x + reach * math.cos(from + math.rad(5 * i)), g.y + reach * math.sin(from + math.rad(5 * i))) end near(now().rotation, 90, 1e-6, "gradient at its end") mouse("up", 0, 0)
		end

		-- another window: a click selects it, also one that lies under the edited one
		clear() set(2, { x = 0, y = -40, width = 40, height = 35, exposure = -1 }) set(1, { x = -60, y = 30, width = 40, height = 35 })
		assert(drawn[1].isChosen and not drawn[2].isChosen) mouse("move", drawn[2].x, drawn[2].y) assert(drawn[2].part == 12, "the other window does not light up")
		mouse("down", drawn[2].x, drawn[2].y) assert(M.window == 2 and drawn[2].isChosen and not drawn[1].isChosen) local kept = now().x mouse("up", drawn[2].x, drawn[2].y) assert(M.window == 2 and now().x == kept)
		assert((M.last.window or cv[M.last]) == 1, "the row of the window")
		clear() set(2, { x = -30, y = 0, width = 25, height = 25 }) set(1, { x = -30, y = 0, width = 60, height = 60 }) mouse("move", drawn[1].x + 5, drawn[1].y) mouse("down", drawn[1].x + 5, drawn[1].y) mouse("up", drawn[1].x + 5, drawn[1].y) assert(M.window == 2, "the window under the edited one")

		-- clicks at one spot go through all windows that lie there, whatever their order, sizes and shapes, and come back to the first
		for _, sizes in ipairs({ { 30, 48, 62 }, { 62, 30, 48 }, { 48, 62, 30, 40 }, { 40, 40, 40, 40 } }) do
			for shape = 0, 4, 2 do
				clear()
				for number = #sizes, 1, -1 do set(number, { x = -30, y = 0, width = sizes[number], height = sizes[number], shape = number == 1 and shape or 0 }) end
				g = drawn[1]
				local seen, chosen = {}, {}
				for i = 1, 2 * #sizes do mouse("move", g.x + 20, g.y + 5) mouse("down", g.x + 20, g.y + 5) mouse("up", g.x + 20, g.y + 5) seen[M.window] = (seen[M.window] or 0) + 1 chosen[i] = M.window end
				for number = 1, #sizes do assert(seen[number] == 2, name .. ": clicks over " .. #sizes .. " windows choose " .. table.concat(chosen, " ")) end
			end
		end

		-- the game reports the second press of a double click as a release: it counts as a press, also when a drag begins with it
		clear() for number = 3, 1, -1 do set(number, { x = -30, y = 0, width = 14 + 16 * number, height = 14 + 16 * number }) end g = drawn[1]
		local quick = {}
		mouse("move", g.x + 20, g.y + 5)
		for i = 1, 6 do mouse(i % 2 == 1 and "down" or "up", g.x + 20, g.y + 5) c.frame(4) mouse("up", g.x + 20, g.y + 5) c.frame(4) quick[i] = M.window end
		assert(table.concat(quick, " ") == "2 3 1 2 3 1", name .. ": quick clicks choose " .. table.concat(quick, " ")) c.frame(60)
		clear() set(1, {}) g = drawn[1] mouse("move", g.x + 20, g.y) mouse("down", g.x + 20, g.y) mouse("up", g.x + 20, g.y) mouse("up", g.x + 20, g.y) mouse("move", g.x + 80, g.y) near(drawn[1].x, g.x + 60, 0.01, "a drag that begins with a double click") mouse("up", g.x + 80, g.y) assert(not H.grab)
		c.frame(60) mouse("up", g.x + 80, g.y) assert(not H.grab, "a release alone takes the window")

		-- the round handle lies whole in the picture wherever the window is, also while it is moved there, and it can be taken
		local free = isEditor and W or PANEL_FROM - 20
		for _, spot in ipairs({ { -100, 100 }, { -100, -100 }, { -100, 0 }, { -30, 100 }, { -30, -100 }, { 100, 100 }, { 100, -100 } }) do
			for shape = 0, 5 do for _, turn in ipairs({ 0, 30, -72, 90 }) do for _, size in ipairs({ 0, 45, 100 }) do
				clear() set(1, { x = spot[1], y = spot[2], width = size, height = size, shape = shape, rotation = turn }) g = drawn[1]
				local x, y = rotated(g, g.turnX, g.turnY)
				assert(x > 15.99 and x < W - 15.99 and y > 15.99 and y < 1064.01, string.format("%s: the round handle is at %.0f %.0f, window at %d %d, shape %d, turn %d, size %d", name, x, y, spot[1], spot[2], shape, turn, size))
				if x < free then
					mouse("move", x, y) assert(drawn[1].part == 11, "the round handle at the border does not light up")
					mouse("down", x, y) mouse("move", x + 1, y + 1) local hx, hy = rotated(drawn[1], drawn[1].turnX, drawn[1].turnY) near(hx, x, 0.01, "a press moves the round handle") near(hy, y, 0.01, "a press moves the round handle") mouse("up", x, y)
				end
			end end end
		end
		clear() set(1, { x = -60, y = 40 }) g = drawn[1] drag(g.x + 20, g.y + 20, g.x - 2000, g.y - 2000) local ringX, ringY = rotated(drawn[1], drawn[1].turnX, drawn[1].turnY) assert(ringX > 15.99 and ringY > 15.99, "the round handle leaves the picture in a drag") mouse("up", 0, 0)

		-- a hidden window and a switch of all windows leave nothing, also in the middle of a drag
		clear() set(1, {}) g = drawn[1] mouse("move", g.x, g.y) mouse("down", g.x, g.y) mouse("move", g.x + 50, g.y) now().on = 0 M.ShowWindow(M.last) c.frame(1) assert(not drawn[1] and not H.grab) kept = now().x mouse("move", g.x + 90, g.y) assert(now().x == kept) mouse("up", 0, 0)
		-- a look places the window and a move leaves the look
		clear() M.SetWindow("look", 3, M.last) M.ShowWindow(M.last) c.frame(1) same(drawn[1], now(), "look") g = drawn[1] drag(g.x, g.y + 5, g.x + 60, g.y + 5) assert(now().look == 0) mouse("up", 0, 0)
		-- light is judged on a clean picture
		M.SetWindow("exposure", 0.5, M.last) M.ShowWindow(M.last) c.frame(1) assert(not drawn[1]) c.frame(60) assert(drawn[1])
		clear()
	end

	-- the menu of photo mode
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(50) end
	local function toWindows() for i, t in ipairs(P.tabs) do c.event("CinemaLensesPanel", "OnPanel", "tab", i - 1) c.frame(2) if P.tabName == "windows" then return end end error("no tab of the windows") end
	c.enter() c.frame(3) key("m") toWindows() scenarios("photo menu")
	assert(visible.CinemaLensesHands)
	-- a drag that ends with the menu does not go on in the camera: Escape and M in photo mode
	for _, way in ipairs({ "Escape", "m" }) do
		set(1, {}) local g = drawn[1] drag(g.x, g.y, g.x + 60, g.y) c.down(way) c.frame(2) c.up(way) c.frame(12)
		assert(not visible.CinemaLensesPanel and not maps.photomode_camera, "the camera takes over the drag after " .. way)
		c.frame(40) assert(maps.photomode_camera and maps.photomode_base, "the camera does not come back after " .. way) key("m") assert(visible.CinemaLensesPanel and not maps.photomode_camera) mouse("up", 0, 0)
		mouse("move", g.x, g.y) c.down(way) c.frame(2) c.up(way) c.frame(12) assert(maps.photomode_camera, "the camera waits without a drag after " .. way) c.frame(40) key("m") assert(visible.CinemaLensesPanel and not maps.photomode_camera)
	end
	-- the panel and the picture do not take each other's drags
	set(1, {}) local g = drawn[1]
	local tab, row = P.tabName, P.row
	mouse("move", g.x, g.y) mouse("down", g.x, g.y) mouse("move", g.x + 30, g.y) c.frame(1)
	c.event("CinemaLensesPanel", "OnPanel", "row", 3) c.event("CinemaLensesPanel", "OnPanel", "tab", 0) c.event("CinemaLensesPanel", "OnPanel", "place", 5, 0.9) mouse("move", PANEL_FROM + 100, 300) assert(P.tabName == tab, "a drag presses the panel") near(drawn[1].x, PANEL_FROM + 100, 0.1, "the drag over the panel") mouse("up", PANEL_FROM + 100, 300) assert(P.row == row)
	set(1, {}) kept = now().x mouse("down", PANEL_FROM + 100, 300) mouse("move", g.x, g.y) assert(not H.grab and drawn[1].part == 0) mouse("move", g.x + 60, g.y) assert(now().x == kept, "a drag from the panel moves the window") mouse("up", g.x + 60, g.y) mouse("move", g.x, g.y) assert(drawn[1].part == 1)
	-- other tabs, X, a photo, Esc and the running game are clean, also in the middle of a drag
	for _, way in ipairs({ "tab", "x", "Escape", "m" }) do
		mouse("move", g.x, g.y) mouse("down", g.x, g.y) mouse("move", g.x + 20, g.y) assert(H.grab and H.grab.hasMoved)
		if way == "tab" then mouse("up", g.x, g.y) c.event("CinemaLensesPanel", "OnPanel", "tab", 0) c.frame(1) else c.down(way) end
		assert(visible.CinemaLensesHands ~= true and not H.grab and not M.IsOutlined(), way .. " leaves the outline")
		if way ~= "tab" then c.frame(3) c.up(way) c.frame(50) end
		if way == "x" then game.shots = {} key("e") assert(game.shots[1] == "clean", "handles in the photo") end
		if way == "tab" then toWindows() else key(way == "x" and "x" or "m") end
		c.frame(5) if not visible.CinemaLensesPanel then key("m") end
		assert(visible.CinemaLensesPanel and visible.CinemaLensesHands, "they do not come back after " .. way) set(1, {}) mouse("up", g.x, g.y) g = drawn[1]
	end

	-- the editor from photo mode
	c.down("o") c.frame(60) c.up("o") c.frame(30) assert(M.edit and not visible.CinemaLensesPanel, "no editor") isEditor = true
	M.edit.text = nil scenarios("editor") assert(visible.CinemaLensesHands)
	set(1, {}) local wide = now().width c.event("CinemaLensesWindows", "OnWheel", 1) assert(now().width > wide, "the wheel")
	c.event("CinemaLensesWindows", "OnMouse", 500, 500) c.event("CinemaLensesWindows", "OnButton", 2, "true") c.event("CinemaLensesWindows", "OnMouse", 560, 500) assert(now().rotation > 0, "the right button") c.event("CinemaLensesWindows", "OnButton", 2, "false")
	-- the wheel, Q and the right button while the window is moved: the outline shows them at once and the move goes on. Any other held part decides alone.
	local function wheel(steps) c.event("CinemaLensesWindows", "OnWheel", steps) c.frame(1) end
	set(1, {}) g = drawn[1] drag(g.x + 10, g.y, g.x + 60, g.y) wheel(1) wheel(1) c.event("CinemaLensesKeys", "OnText", "q") c.frame(1) c.down("Right") c.frame(1) c.up("Right")
	near(now().width, 56, 1e-9, "the wheel in a move") near(now().rotation, -3, 1e-9, "Q in a move") near(now().feather, 45, 1e-9, "the arrow in a move")
	local r = read(now()) for _, k in ipairs({ "width", "height", "turn", "feather" }) do near(drawn[1][k], r[k], 1e-6 * math.max(1, math.abs(r[k])), "the outline in a move, " .. k) end near(drawn[1].x, g.x + 50, 0.01, "the wheel moves the window")
	mouse("move", g.x + 110, g.y) near(drawn[1].x, g.x + 100, 0.01, "the move goes on after the wheel") near(now().width, 56, 1e-9, "the wheel step is lost") mouse("up", g.x + 110, g.y) same(drawn[1], now(), "released after the wheel")
	set(1, {}) g = drawn[1] mouse("move", g.x + 10, g.y) mouse("down", g.x + 10, g.y) c.event("CinemaLensesWindows", "OnButton", 2, "true") mouse("move", g.x + 90, g.y) assert(now().rotation > 0) near(drawn[1].turn, read(now()).turn, 1e-6, "the right button in a move") c.event("CinemaLensesWindows", "OnButton", 2, "false") mouse("up", g.x + 90, g.y)
	for part, spot in pairs({ [2] = function() return g.x + g.width, g.y end, [6] = function() return g.x + g.width * 0.7071, g.y + g.height * 0.7071 end, [10] = function() return g.x + g.width * (1 + g.feather), g.y end, [11] = function() return rotated(g, g.turnX, g.turnY) end }) do
		set(1, {}) g = drawn[1] local x, y = spot() drag(x, y, x + 30, y + 10) assert(H.grab.part == part) local w, held = {}, {} for k, v in pairs(now()) do w[k] = v end for k, v in pairs(drawn[1]) do held[k] = v end
		wheel(1) c.event("CinemaLensesKeys", "OnText", "e") c.frame(1) c.down("Left") c.frame(1) c.up("Left") c.event("CinemaLensesWindows", "OnButton", 2, "true") mouse("move", x + 30, y + 10) c.event("CinemaLensesWindows", "OnButton", 2, "false")
		for k, v in pairs(w) do assert(now()[k] == v, "keys change " .. k .. " while part " .. part .. " is held") end for k, v in pairs(held) do assert(drawn[1][k] == v, "keys change the outline while part " .. part .. " is held") end mouse("up", x + 30, y + 10)
	end
	clear() set(2, { width = 60, height = 60 }) set(1, {}) g = drawn[1] mouse("move", g.x + 10, g.y) mouse("down", g.x + 10, g.y) wheel(1) mouse("up", g.x + 10, g.y) assert(M.window == 1, "a press with the wheel counts as a click") clear() set(1, {})
	c.down("o") c.frame(1) assert(not M.edit and not visible.CinemaLensesHands) c.up("o") c.frame(40) isEditor = false
	assert(visible.CinemaLensesPanel) c.leave() c.frame(10) assert(not visible.CinemaLensesHands and not visible.CinemaLensesPanel)

	-- a frozen scene, its menu and its editor
	M.ClearWindows() key("F3") c.frame(10) key("F1") toWindows() scenarios("frozen scene")
	set(1, {}) g = drawn[1] local yaw = M.still.yaw drag(g.x, g.y, g.x + 60, g.y) key("F1") assert(not visible.CinemaLensesPanel) M.still.hasTurned = nil
	key("F1") set(1, {}) g = drawn[1] drag(g.x, g.y, g.x + 60, g.y) c.down("F1") c.frame(3) c.up("F1") c.frame(10) player.OnAction(player, "cinema_lenses_still_yaw", "always", 40) assert(M.still.turning.yaw == 0) c.frame(1) assert(M.still.yaw == yaw and not M.still.hasTurned, "the camera of the frozen scene takes over the drag")
	c.frame(40) player.OnAction(player, "cinema_lenses_still_yaw", "always", 40) c.frame(1) assert(M.still.yaw ~= yaw, "the camera of the frozen scene stands still") M.still.yaw = yaw key("F1") mouse("up", 0, 0) assert(visible.CinemaLensesPanel)
	set(1, {}) c.down("o") c.frame(60) c.up("o") c.frame(30) assert(M.edit) isEditor = true scenarios("editor of the frozen scene") set(1, {}) c.down("Escape") c.frame(2) assert(not visible.CinemaLensesHands) c.up("Escape") c.frame(40) isEditor = false
	key("F3") c.frame(10) assert(not visible.CinemaLensesHands and not M.still)

	-- a movie that does not answer: the drag works and the shader draws the outline
	c.enter() c.frame(3) key("m") toWindows() M.canDrawWindows = true H.Hide() H.isBroken = true set(1, {}) assert(not visible.CinemaLensesHands) local x = now().x mouse("move", 1000, 540) local s = H.Shape(now()) drag(s.x, s.y, s.x + 100, s.y) assert(now().x > x and M.IsOutlined()) mouse("up", s.x + 100, s.y) c.leave() c.frame(5) assert(not M.IsOutlined())
	print("the windows by mouse are right")
end
dofile(arg[1] .. "/host.lua")
