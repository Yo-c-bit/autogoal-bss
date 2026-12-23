-- AutoGoal BSS loader.
-- Usage:
--   _G.unlocktween = true
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/<owner>/<repo>/main/loader.lua"))()
--
-- The repository root must contain src/init.lua.
-- To use another branch/fork without editing this file:
--   _G.AUTOGOAL_BASE = "https://raw.githubusercontent.com/<owner>/<repo>/main/"

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local DEFAULT_BASE = "https://raw.githubusercontent.com/CHANGE_ME/autogoal-bss/main/"
local base = _G.AUTOGOAL_BASE or DEFAULT_BASE

-- AutoGoal is injected by the executor at a higher thread identity. The game
-- modules it calls run at identity 5 (see game/runtime.lua).
if type(loadstring) ~= "function" then
	warn("[AutoGoal] This executor does not expose loadstring.")
	return
end

local function notify(text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "AutoGoal",
			Text = tostring(text),
			Duration = 10,
		})
	end)
end

if string.find(base, "CHANGE_ME", 1, true) then
	notify("Set _G.AUTOGOAL_BASE or edit DEFAULT_BASE in loader.lua to your raw repo URL.")
	return
end

if base:sub(-1) ~= "/" then
	base ..= "/"
end

local ok, err = pcall(function()
	local source = game:HttpGet(base .. "src/init.lua")
	local chunk, parseErr = loadstring(source, "=autogoal-init")
	if not chunk then
		error("init.lua parse error: " .. tostring(parseErr))
	end
	_G.AutoGoalBase = base
	chunk()
end)

if not ok then
	warn("[AutoGoal] Load failed: " .. tostring(err))
	notify("Load failed: " .. tostring(err))
end
