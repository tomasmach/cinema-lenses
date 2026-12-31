-- runs each request of sc.lua() once, also while the game is paused
if not SCOUT then SCOUT = { id = "" } end
SCOUT.gen = (SCOUT.gen or 0) + 1
local gen = SCOUT.gen
function SCOUT.out(s) System.LogAlways("[Scout] " .. SCOUT.id .. " " .. tostring(s)) end
function SCOUT.cam()
	local p, d = System.GetViewCameraPos(), System.GetViewCameraDir()
	SCOUT.out(string.format("CAM %.4f %.4f %.4f %.5f %.5f %.5f %.3f", p.x, p.y, p.z, d.x, d.y, d.z, tonumber(System.GetCVar("wh_photomode_CameraFoV")) or 0))
end
local function tick()
	if SCOUT.gen ~= gen then return end
	if os.clock() - (SCOUT.at or 0) > 0.03 then
	SCOUT.at = os.clock()
	local f = loadfile("@COMMAND@")
	if f then
		local ok, err = pcall(f)
		if not ok and err ~= SCOUT.err then SCOUT.err = err; SCOUT.out("ERR " .. tostring(err)); SCOUT.out("END") end
	end
	end
	Script.SetTimer(0, tick, {}, true)
end
tick()
