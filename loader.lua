local VER = "7.2.0"
local BASE = "https://cdn.jsdelivr.net/gh/2fi21/2fi21@main/"
local MIRROR = "https://raw.githubusercontent.com/2fi21/2fi21/main/"

if getgenv()._2fi21 then pcall(getgenv()._2fi21) end

local holder = (gethui and gethui()) or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local sg = Instance.new("ScreenGui")
sg.Name = "2fi21err"
sg.ResetOnSpawn = false
sg.DisplayOrder = 99998
sg.IgnoreGuiInset = true
sg.Parent = holder

local box = Instance.new("TextBox")
box.Size = UDim2.fromOffset(760, 420)
box.Position = UDim2.fromOffset(16, 16)
box.BackgroundColor3 = Color3.fromRGB(14, 10, 20)
box.BorderSizePixel = 0
box.Font = Enum.Font.Code
box.TextSize = 12
box.TextWrapped = true
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.TextColor3 = Color3.fromRGB(240, 235, 250)
box.ClearTextOnFocus = false
box.MultiLine = true
box.Text = ""
box.Visible = false
box.Parent = sg
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 90, 120)
stroke.Thickness = 2
stroke.Parent = box

local logs, seen = {}, {}
local function report(where, err)
	if seen[where] then return end
	seen[where] = true
	table.insert(logs, "### " .. tostring(where) .. " ###\n" .. tostring(err))
	box.Text = table.concat(logs, "\n\n")
	box.Visible = true
end

local function get(path)
	local urls = { BASE .. path, MIRROR .. path }
	local last
	for _, u in ipairs(urls) do
		local ok, res = pcall(game.HttpGet, game, u .. "?v=" .. VER)
		if ok and type(res) == "string" and #res > 0 then return res end
		last = res
	end
	error("[2fi21] telechargement impossible : " .. path .. " (" .. tostring(last) .. ")")
end

local function strip(src)
	src = tostring(src):gsub("\r\n", "\n")
	local blocks, found = {}, false
	for block in src:gmatch("```[%a]*%s*\n(.-)```") do
		found = true
		table.insert(blocks, block)
	end
	if found then return table.concat(blocks, "\n") end
	local out = {}
	for line in (src .. "\n"):gmatch("(.-)\n") do
		if not line:match("^%s*```") and not line:match("^%s*%*%*") then
			table.insert(out, line)
		end
	end
	return table.concat(out, "\n")
end

local function compile(src)
	local err
	for _ = 1, 300 do
		local fn
		fn, err = loadstring(src)
		if fn then return fn end
		local line = tonumber(tostring(err):match(":(%d+):"))
		if not line then return nil, err end
		local out, i = {}, 0
		for l in (src .. "\n"):gmatch("(.-)\n") do
			i = i + 1
			if i ~= line then table.insert(out, l) end
		end
		local ns = table.concat(out, "\n")
		if ns == src then return nil, err end
		src = ns
	end
	return nil, "compilation impossible"
end

local ok, err = xpcall(function()
	local assets = loadstring(strip(get("assets.lua")))()
	local src = strip(get("main.lua"))
	local fn, cerr = compile(src)
	if not fn then error("[2fi21] syntaxe : " .. tostring(cerr)) end
	getgenv()._2fi21 = fn({ Assets = assets, Version = VER, report = report })
end, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)
if not ok then report("loader", err) end