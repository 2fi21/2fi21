-- 2fi21 / loader.lua (v7.0.0)
local VER  = "7.0.0"
local BASE = "https://cdn.jsdelivr.net/gh/2fi21/2fi21@main/"

if getgenv()._2fi21 then pcall(getgenv()._2fi21) end
if getgenv()._2fi21_panel then pcall(getgenv()._2fi21_panel) end

local P = game:GetService("Players")
local LP = P.LocalPlayer
local holder = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

-- panneau d'erreur

local eSg = Instance.new("ScreenGui")
eSg.Name = "2fi21err"
eSg.ResetOnSpawn = false
eSg.DisplayOrder = 99999
eSg.IgnoreGuiInset = true
eSg.Parent = holder

local eBox = Instance.new("TextBox")
eBox.Size = UDim2.new(0, 780, 0, 460)
eBox.Position = UDim2.fromOffset(16, 16)
eBox.BackgroundColor3 = Color3.fromRGB(14, 10, 20)
eBox.BorderSizePixel = 0
eBox.Font = Enum.Font.Code
eBox.TextSize = 12
eBox.TextWrapped = true
eBox.TextXAlignment = Enum.TextXAlignment.Left
eBox.TextYAlignment = Enum.TextYAlignment.Top
eBox.TextColor3 = Color3.fromRGB(240, 235, 250)
eBox.ClearTextOnFocus = false
eBox.MultiLine = true
eBox.Text = ""
eBox.Visible = false
eBox.ZIndex = 5
eBox.Parent = eSg
local eStroke = Instance.new("UIStroke")
eStroke.Color = Color3.fromRGB(255, 90, 120)
eStroke.Thickness = 2
eStroke.Parent = eBox

local eClose = Instance.new("TextButton")
eClose.Size = UDim2.fromOffset(24, 24)
eClose.Position = UDim2.new(1, -34, 0, 8)
eClose.BackgroundColor3 = Color3.fromRGB(60, 22, 34)
eClose.BorderSizePixel = 0
eClose.Font = Enum.Font.GothamBold
eClose.TextSize = 12
eClose.TextColor3 = Color3.fromRGB(255, 200, 210)
eClose.Text = "X"
eClose.ZIndex = 6
eClose.Visible = false
eClose.Parent = eBox
eClose.MouseButton1Click:Connect(function()
	eBox.Visible = false
	eClose.Visible = false
end)

local logs, seen = {}, {}
local function report(where, err)
	if seen[where] then return end
	seen[where] = true
	table.insert(logs, "### " .. where .. " ###\n" .. tostring(err))
	eBox.Text = table.concat(logs, "\n\n")
	eBox.Visible = true
	eClose.Visible = true
end
getgenv()._2fi21_report = report
getgenv()._2fi21_panel = function()
	pcall(function() eSg:Destroy() end)
end

local LG = game:GetService("LogService")
LG.MessageOut:Connect(function(msg, t)
	if t ~= Enum.MessageType.MessageError then return end
	table.insert(logs, "[log] " .. msg)
	eBox.Text = table.concat(logs, "\n")
	eBox.Visible = true
	eClose.Visible = true
end)

-- telechargement

local function clean(s)
	if type(s) ~= "string" then return "" end
	s = s:gsub("\239\187\191", "")
	s = s:gsub("```%s*[Ll][Uu][Aa]", "")
	s = s:gsub("```", "")
	s = s:gsub("^\r?\n+", "")
	return s
end

local function get(path)
	local last
	for _ = 1, 3 do
		local ok, res = pcall(game.HttpGet, game, BASE .. path .. "?v=" .. VER)
		if ok and type(res) == "string" and #res > 24 then
			return clean(res)
		end
		last = res
		task.wait(0.4)
	end
	error("[2fi21] telechargement impossible : " .. path .. " -> " .. tostring(last))
end

local ok, err = xpcall(function()
	if not loadstring then error("loadstring absent") end

	local aSrc = get("assets.lua")
	local aFn, aErr = loadstring(aSrc)
	if not aFn then error("syntaxe assets.lua : " .. tostring(aErr)) end
	local assets = aFn()

	local src = get("main.lua")
	if #src < 500 then error("main.lua vide (" .. #src .. " octets)") end
	local fn, fErr = loadstring(src)
	if not fn then error("syntaxe main.lua : " .. tostring(fErr)) end

	fn(assets, VER)
end, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)

if not ok then report("loader", err) end