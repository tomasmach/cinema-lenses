-- keyt.lua HERE LANGUAGE sdr|hdr x : changes every row of every tab, presses R or T, lists rows that are not back
local items, selected = {}, nil
ALONE = function(element, name, a, b, c, d, e, f)
	if element == "CinemaLensesPanel" then return name == "IsReady" and "1" or nil end
	if name == "ClearAll" then items = {} elseif name == "AddValueButton" then items[a] = { v = d, min = e, max = f }
	elseif name == "AddChoicesButton" then items[a] = { v = 0 } elseif name == "SetGroup" then items[a] = {} elseif name == "SelectButton" then selected = a
	elseif name == "SetChoice" and items[a] then items[a].v = c elseif name == "SetValue" and items[a] then items[a].v = math.max(items[a].min, math.min(items[a].max, c))
	elseif name == "SetInput" and items[selected] then local i = items[selected]; i.v = i.v + (i.max - i.min) / 20 COMMANDS.event("Menu", "OnInteractiveValue", selected, i.v)
	elseif name == "GetValue" or name == "GetChoice" then if not items[a] then return "-1" end return items[a].v and tostring(items[a].v) or nil end
end
ALONE_RUN = function(c, game, visible, clips, maps, cv, fx, engine)
	COMMANDS = c
	local M = CinemaLenses; local P = M.panel
	local function up(n) for i = 1, 80 do local k, v = debug.getupvalue(P.Reset, i); if k == n then return v end end end
	local TABS = up("TABS") or (function() for i = 1, 80 do local k, v = debug.getupvalue(P.Lamps, i); if k == "TABS" then return v end end end)()
	local read, usual, write, belongs = up("read"), up("usual"), up("write"), up("belongs")
	local function key(k) c.down(k) c.frame(3) c.up(k) c.frame(20) end
	local function snap() local s = {} for _, t in ipairs(TABS) do for i, r in ipairs(t.rows) do if belongs(r) and not r.isPicker then s[#s + 1] = { t.name .. "/" .. (r.key or r.cvar or r.still or r.place and "place" .. r.place or "rig") .. (r.isRig and " RIG" or ""), read(r), usual(r) } end end end return s end
	local function same(a, b) return math.abs(a - b) < 1e-4 end
	local function report(tag, before) local n, bad = 0, {} for i, r in ipairs(snap()) do n = n + 1 if not same(r[2], before[i][2]) and not (r[3] and same(r[2], r[3])) then bad[#bad + 1] = r[1] .. "=" .. r[2] .. " was " .. before[i][2] .. " usual " .. tostring(r[3]) end end print(tag, "rows " .. n, "not back " .. #bad, table.concat(bad, "; ")) end
	local function mess(seed)
		math.randomseed(seed); local n = 0
		for ti = 1, #P.tabs do
			c.event("CinemaLensesPanel", "OnPanel", "tab", ti - 1) c.frame(2)
			local parts = TABS[P.tabs[ti]].picker and #TABS[P.tabs[ti]].picker.options or 1
			for part = 1, parts do
				if parts > 1 then for i, r in ipairs(P.rows) do if r.isPicker then c.event("CinemaLensesPanel", "OnPanel", "part", i - 1, part - 1) end end c.frame(2) end
				for i, r in ipairs(P.rows) do
					if not r.isPicker then
						c.event("CinemaLensesPanel", "OnPanel", "row", i - 1) c.frame(1)
						local before = read(r)
						if r.options then for _ = 1, math.random(1, 2) do key("Right") end else c.event("CinemaLensesPanel", "OnPanel", "place", i - 1, math.random()) c.frame(2) end
						if not same(before, read(r)) then n = n + 1 end
					end
				end
			end
		end
		return n
	end
	for _, mode in ipairs({ "photo", "still" }) do
		for seed = 1, 6 do
			c.frame(3) M.SetPlay(seed % 3, 1 + seed % 4) M.StopPlaying() c.frame(60)
			local play = { M.game.play, M.game.playLook }
			if mode == "photo" then c.enter() c.frame(3) key("m") else key("F3") c.frame(10) key("F1") end
			c.frame(30)
			assert(visible.CinemaLensesPanel, "panel closed in " .. mode)
			local before = snap()
			local n = mess(seed)
			local tabAt = P.tabName
			local dirty = snap(); local d = 0 for i, r in ipairs(dirty) do if not same(r[2], before[i][2]) then d = d + 1 end end
			-- R only the open tab
			c.event("CinemaLensesPanel", "OnPanel", "tab", 1) c.frame(5) local open = P.tabName
			key("r") local after, outside = snap(), {} for i, r in ipairs(after) do if not r[1]:find("^" .. open .. "/") and not same(r[2], dirty[i][2]) then outside[#outside + 1] = r[1] end end
			local inside = 0 for i, r in ipairs(after) do if r[1]:find("^" .. open .. "/") and not (r[3] and same(r[2], r[3])) then inside = inside + 1 end end
			print(mode, "seed " .. seed, "rows moved " .. n .. " dirty " .. d, "R on " .. open .. ": not reset inside " .. inside .. ", changed outside " .. #outside .. " " .. table.concat(outside, " "))
			key("t") c.frame(40)
			report("   T " .. mode, before)
			local w = {} for i, one in ipairs(M.windows) do w[i] = one.on .. "/" .. one.exposure .. (one.isUsed and "/used" or "") end
			local lamps = {} for _, l in ipairs(P.Lamps()) do lamps[#lamps + 1] = (P.values and P.values[l.place] or "-") .. (P.usual[l] and " usual " .. P.usual[l] or "") end
			print("      windows " .. table.concat(w, " ") .. " | lamps " .. table.concat(lamps, ", ") .. " | still open tab " .. tostring(P.tabName) .. " | error " .. tostring(M.lastError))
			if mode == "photo" then c.leave() c.frame(10) else key("F3") c.frame(10) end
			print("      playing before " .. play[1] .. "," .. play[2] .. " after " .. M.game.play .. "," .. M.game.playLook, "scene strength " .. M.strength.scene) M.strength.scene = 2
			M.ClearWindows()
		end
	end
end
dofile(arg[1] .. "/host.lua")
