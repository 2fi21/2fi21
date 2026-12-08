-- 2fi21 / main.lua (v7.0.0)
local Assets, VER = ...
local report = getgenv()._2fi21_report or function() end

local P          = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TS         = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local Http       = game:GetService("HttpService")
local VU         = game:GetService("VirtualUser")
local TPS        = game:GetService("TeleportService")
local LP         = P.LocalPlayer
local holder     = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

local LOGO = (type(Assets) == "table" and Assets.Logo) or "rbxassetid://128249255589886"
local BANNER = (type(Assets) == "table" and Assets.Banners) or {
	Vol = "rbxassetid://6034684930",
	Combat = "rbxassetid://6127251861",
	Visuel = "rbxassetid://5329252136",
	Monde = "rbxassetid://3880113489",
	Joueurs = "rbxassetid://6035044703",
	Config = "",
}

local function hook(evt, name, fn)
	evt:Connect(function(...)
		local ok, err = pcall(fn, ...)
		if not ok then report(name, err) end
	end)
end

local bootOk, bootErr = xpcall(function()

local Cfg = {
	Fly      = { on = false, speed = 70, smooth = 0.26 },
	Walk     = { on = false, value = 40 },
	Jump     = { on = false, value = 90 },
	InfJump  = { on = false },
	Noclip   = { on = false },
	Gravity  = { on = false, value = 100 },
	Emote    = { on = false, id = "Wave" },
	Spin     = { on = false, speed = 8 },
	AutoClick= { on = false, delay = 100 },
	HideSelf = { on = false },
	Aimbot   = { on = false, fov = 380, smooth = 0.28, part = 1, pred = 0.02, wall = true, team = true },
	Esp      = { on = false, box = true, name = true, dist = true, hp = true, cham = true, skel = false,
	             trace = false, anchor = 1, max = 900, team = true },
	World    = { fullbright = false, nofog = false, shadows = false },
	AntiAfk  = { on = false },
}
local PARTS = { "Head", "HumanoidRootPart", "UpperTorso" }
local ANCHORS = {
	{ x = 0.5,  y = 0.03, label = "haut centre" },
	{ x = 0.03, y = 0.03, label = "haut gauche" },
	{ x = 0.97, y = 0.03, label = "haut droite" },
	{ x = 0.5,  y = 0.97, label = "bas centre" },
	{ x = 0.03, y = 0.97, label = "bas gauche" },
	{ x = 0.97, y = 0.97, label = "bas droite" },
}
local Move = { U = false, Dn = false, A = false, D = false, F = false, B = false }

local function Char()
	local c = LP.Character
	if not c then return end
	local h = c:FindFirstChildOfClass("Humanoid")
	local r = c:FindFirstChild("HumanoidRootPart")
	if not h or not r or h.Health <= 0 then return end
	return c, h, r
end
local function Cam() return workspace.CurrentCamera end
local function Part(plr)
	local c = plr.Character
	if not c then return end
	return c:FindFirstChild(PARTS[Cfg.Aimbot.part]) or c:FindFirstChild("HumanoidRootPart")
end
local function Filter()
	local t = {}
	if LP.Character then table.insert(t, LP.Character) end
	local c = Cam()
	if c then table.insert(t, c) end
	return t
end
local function sameTeam(p)
	local me = LP.Team
	return me ~= nil and p.Team == me
end

-- vol

local FlyBV, FlyBG, spinAcc = nil, nil, 0

local function KillFly()
	if FlyBV then FlyBV:Destroy(); FlyBV = nil end
	if FlyBG then FlyBG:Destroy(); FlyBG = nil end
	spinAcc = 0
end
local function MakeFly(root)
	KillFly()
	local v = Instance.new("BodyVelocity")
	v.MaxForce = Vector3.one * 1e5
	v.P = 1e4
	v.Velocity = Vector3.zero
	v.Parent = root
	local g = Instance.new("BodyGyro")
	g.MaxTorque = Vector3.one * 1e5
	g.P = 3e4
	g.D = 500
	g.CFrame = root.CFrame
	g.Parent = root
	FlyBV, FlyBG = v, g
end
local function SetFly(s)
	Cfg.Fly.on = s
	local _, h, r = Char()
	if s and r then
		MakeFly(r)
		h:ChangeState(Enum.HumanoidStateType.Physics)
	else
		KillFly()
		if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
		for k in pairs(Move) do Move[k] = false end
	end
end

hook(RunService.RenderStepped, "vol", function(dt)
	if not Cfg.Fly.on then spinAcc = 0; return end
	local _, h, r = Char()
	if not h or not r then return end
	if not FlyBV or FlyBV.Parent ~= r then MakeFly(r); return end
	h:ChangeState(Enum.HumanoidStateType.Physics)
	local c = Cam()
	local vel = Vector3.zero
	if c then
		local d = Vector3.zero
		if Move.F then d += c.CFrame.LookVector end
		if Move.B then d -= c.CFrame.LookVector end
		if Move.D then d += c.CFrame.RightVector end
		if Move.A then d -= c.CFrame.RightVector end
		if Move.U then d += Vector3.yAxis end
		if Move.Dn then d -= Vector3.yAxis end
		if d.Magnitude > 0 then d = d.Unit end
		vel = d * Cfg.Fly.speed
		if Cfg.Spin.on then
			spinAcc += math.rad(Cfg.Spin.speed) * dt * 60
			spinAcc = spinAcc % (math.pi * 2)
		else
			spinAcc = spinAcc * 0.9
			if spinAcc < 0.001 then spinAcc = 0 end
		end
		if FlyBG then
			FlyBG.CFrame = CFrame.new(r.Position)
				* (c.CFrame - c.CFrame.Position)
				* CFrame.Angles(0, spinAcc, 0)
		end
	end
	FlyBV.Velocity = FlyBV.Velocity:Lerp(vel, Cfg.Fly.smooth)
end)

-- mouvement

hook(RunService.Heartbeat, "mouvement", function()
	local c, h = Char()
	if not h then return end
	if Cfg.Walk.on then h.WalkSpeed = Cfg.Walk.value end
	if Cfg.Jump.on then h.JumpPower = Cfg.Jump.value end
	if Cfg.HideSelf.on and c then
		for _, m in ipairs(c:GetChildren()) do
			if m:IsA("BasePart") then m.LocalTransparencyModifier = 0.75 end
		end
	end
	if Cfg.Noclip.on and c then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end
end)

hook(RunService.Heartbeat, "gravite", function()
	if not Cfg.Gravity.on then return end
	workspace.Gravity = Cfg.Gravity.value
end)

UIS.JumpRequest:Connect(function()
	if not Cfg.InfJump.on then return end
	local _, h = Char()
	if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

task.spawn(function()
	while task.wait(0.35) do
		if Cfg.Emote.on then
			local _, h = Char()
			if h and Cfg.Emote.id ~= "" then
				pcall(function() h:PlayEmote(Cfg.Emote.id) end)
			end
		end
	end
end)

task.spawn(function()
	while task.wait() do
		if Cfg.AutoClick.on then
			pcall(function()
				VU:Button1Down(Vector2.zero, Cam().CFrame)
				task.wait(Cfg.AutoClick.delay / 1000)
				VU:Button1Up(Vector2.zero, Cam().CFrame)
			end)
			task.wait(Cfg.AutoClick.delay / 1000)
		end
	end
end)

LP.Idled:Connect(function()
	if not Cfg.AntiAfk.on then return end
	VU:CaptureController()
	VU:Button2Down(Vector2.zero, Cam().CFrame)
	task.delay(1, function() VU:Button2Up(Vector2.zero, Cam().CFrame) end)
end)

-- aimbot

local function Target()
	local c = Cam()
	if not c then return end
	local mid = Vector2.new(c.ViewportSize.X / 2, c.ViewportSize.Y / 2)
	local best, bd = nil, math.huge
	local filt = Filter()
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= LP and p.Character and (not Cfg.Aimbot.team or not sameTeam(p)) then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				local a = Part(p)
				if a then
					local sc, on = c:WorldToViewportPoint(a.Position)
					if on then
						local dist = (Vector2.new(sc.X, sc.Y) - mid).Magnitude
						if dist <= Cfg.Aimbot.fov and dist < bd then
							local clear = true
							if Cfg.Aimbot.wall then
								local rp = RaycastParams.new()
								rp.FilterType = Enum.RaycastFilterType.Exclude
								rp.FilterDescendantsInstances = filt
								local hit = workspace:Raycast(c.CFrame.Position, a.Position - c.CFrame.Position, rp)
								clear = (not hit) or hit.Instance:IsDescendantOf(p.Character)
							end
							if clear then best, bd = a, dist end
						end
					end
				end
			end
		end
	end
	return best
end

hook(RunService.RenderStepped, "aimbot", function()
	if not Cfg.Aimbot.on then return end
	local t = Target()
	if not t then return end
	local c = Cam()
	if not c then return end
	local from = c.CFrame.Position
	local pos = t.Position
	local root = t.Parent and t.Parent:FindFirstChild("HumanoidRootPart")
	if root then
		pos += root.AssemblyLinearVelocity * Cfg.Aimbot.pred * (root.Position - from).Magnitude
	end
	if (pos - from).Magnitude < 0.05 then return end
	c.CFrame = c.CFrame:Lerp(CFrame.lookAt(from, pos), Cfg.Aimbot.smooth)
end)

-- suivi / spectate

local Spectate
local followName, specName = nil, nil

hook(RunService.Heartbeat, "suivi", function()
	local _, _, me = Char()
	if not me then return end
	local p = followName and P:FindFirstChild(followName)
	local r = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if r then me.CFrame = r.CFrame * CFrame.new(0, 3, 4) end
	if Spectate then
		local sp = specName and P:FindFirstChild(specName)
		local sr = sp and sp.Character and sp.Character:FindFirstChild("Head")
		local c = Cam()
		if sr and c then
			c.CFrame = CFrame.lookAt(c.CFrame.Position, sr.Position)
			c.CameraSubject = sr
		end
	end
end)

-- esp

local SKEL = {
	{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
	{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},
	{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},
	{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},
	{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},
	{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
	{"Torso","Left Leg"},{"Torso","Right Leg"},
}
local Esp = {}

local function mkDrawing(cls)
	if not Drawing then return nil end
	local ok, o = pcall(Drawing.new, cls)
	if not ok or not o then return end
	o.Visible = false
	return o
end

local function killEsp(p)
	local d = Esp[p]
	if not d then return end
	for _, o in ipairs(d.objs) do
		if typeof(o) == "Drawing" then
			pcall(function() o:Remove() end)
		elseif o and o.IsA and o.Parent then
			o:Destroy()
		end
	end
	Esp[p] = nil
end

local function buildEsp(p)
	if p == LP or Esp[p] or not p.Character then return end
	local d = { objs = {}, bone = {} }
	local function reg(o)
		if o then table.insert(d.objs, o) end
		return o
	end
	for i = 1, 4 do
		local o = reg(mkDrawing("Square"))
		if o then
			o.Filled = false
			o.Thickness = 1
			o.Color = Color3.fromRGB(190, 110, 255)
		end
		d["b" .. i] = o
	end
	d.name = reg(mkDrawing("Text"))
	if d.name then
		d.name.Center = true
		d.name.Size = 13
		d.name.Outline = true
		d.name.OutlineColor = Color3.new()
		d.name.Color = Color3.fromRGB(240, 232, 255)
	end
	d.dist = reg(mkDrawing("Text"))
	if d.dist then
		d.dist.Center = true
		d.dist.Size = 11
		d.dist.Outline = true
		d.dist.OutlineColor = Color3.new()
		d.dist.Color = Color3.fromRGB(200, 170, 255)
	end
	d.trace = reg(mkDrawing("Line"))
	if d.trace then
		d.trace.Thickness = 1
		d.trace.Color = Color3.fromRGB(200, 150, 255)
		d.trace.Transparency = 0.45
	end
	d.hpBg = reg(mkDrawing("Square"))
	if d.hpBg then
		d.hpBg.Filled = true
		d.hpBg.Color = Color3.fromRGB(20, 15, 26)
	end
	d.hpFn = reg(mkDrawing("Square"))
	if d.hpFn then
		d.hpFn.Filled = true
		d.hpFn.Color = Color3.fromRGB(150, 240, 160)
	end
	for i = 1, #SKEL do
		local o = reg(mkDrawing("Line"))
		if o then
			o.Thickness = 1
			o.Color = Color3.fromRGB(235, 220, 255)
			o.Transparency = 0.35
		end
		d.bone[i] = o
	end

	local hl = Instance.new("Highlight")
	hl.FillColor = Color3.fromRGB(178, 92, 255)
	hl.OutlineColor = Color3.fromRGB(235, 215, 255)
	hl.FillTransparency = 0.62
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Adornee = p.Character
	hl.Enabled = Cfg.Esp.cham
	hl.Parent = p.Character
	table.insert(d.objs, hl)
	d.hl = hl

	Esp[p] = d
end

local function hideAll(d)
	for _, o in ipairs(d.objs) do
		if typeof(o) == "Drawing" then
			pcall(function() o.Visible = false end)
		elseif o and o.IsA and o:IsA("Highlight") then
			o.Enabled = false
		end
	end
end

hook(RunService.RenderStepped, "esp", function()
	local c = Cam()
	if not c then return end
	local _, _, meRoot = Char()
	local anchor = ANCHORS[Cfg.Esp.anchor] or ANCHORS[1]
	local origin = Vector2.new(c.ViewportSize.X * anchor.x, c.ViewportSize.Y * anchor.y)

	for p in pairs(Esp) do
		if not Cfg.Esp.on or not p.Character then killEsp(p) end
	end
	if not Cfg.Esp.on then return end

	for _, p in ipairs(P:GetPlayers()) do
		if p ~= LP and p.Character and (not Cfg.Esp.team or not sameTeam(p)) then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			local root = p.Character:FindFirstChild("HumanoidRootPart")
			local head = p.Character:FindFirstChild("Head")
			if h and root and head and h.Health > 0 then
				buildEsp(p)
				local d = Esp[p]
				local dist = math.floor((root.Position - c.CFrame.Position).Magnitude)
				if d and dist <= Cfg.Esp.max then
					if d.hl then d.hl.Enabled = Cfg.Esp.on and Cfg.Esp.cham end
					local okT, top = pcall(c.WorldToViewportPoint, c, head.Position + Vector3.yAxis * 0.9)
					local okB, bot = pcall(c.WorldToViewportPoint, c, root.Position - Vector3.yAxis * 2.6)
					if okT and okB and top.Z > 0 then
						local hgt = math.max(math.abs(bot.Y - top.Y), 12)
						local wid = hgt * 0.52
						local x = top.X - wid / 2
						local ratio = math.clamp(h.Health / h.MaxHealth, 0, 1)
						local segs = {
							{ x, top.Y, wid, 1 },
							{ x, bot.Y, wid, 1 },
							{ x, top.Y, 1, hgt },
							{ x + wid, top.Y, 1, hgt },
						}
						for i = 1, 4 do
							local o = d["b" .. i]
							if o then
								o.Visible = Cfg.Esp.box
								if Cfg.Esp.box then
									o.Size = Vector2.new(segs[i][3], segs[i][4])
									o.Position = Vector2.new(segs[i][1], segs[i][2])
								end
							end
						end
						if d.name then
							d.name.Visible = Cfg.Esp.name
							d.name.Text = p.Name
							d.name.Position = Vector2.new(top.X, top.Y - 16)
						end
						if d.dist then
							d.dist.Visible = Cfg.Esp.dist
							d.dist.Text = dist .. " m"
							d.dist.Position = Vector2.new(top.X, bot.Y + 3)
						end
						if d.hpBg and d.hpFn then
							d.hpBg.Visible = Cfg.Esp.hp
							d.hpFn.Visible = Cfg.Esp.hp
							if Cfg.Esp.hp then
								d.hpBg.Size = Vector2.new(3, hgt)
								d.hpBg.Position = Vector2.new(x - 5, top.Y)
								d.hpFn.Size = Vector2.new(3, hgt * ratio)
								d.hpFn.Position = Vector2.new(x - 5, bot.Y - hgt * ratio)
								d.hpFn.Color = ratio > 0.5
									and Color3.fromRGB(150, 240, 160)
									or Color3.fromRGB(255, 110, 130)
							end
						end
						if d.trace then
							d.trace.Visible = Cfg.Esp.trace and meRoot ~= nil
							if d.trace.Visible then
								d.trace.From = origin
								d.trace.To = Vector2.new(top.X, top.Y + hgt / 2)
							end
						end
						for i, pr in ipairs(SKEL) do
							local o = d.bone[i]
							if o then
								local a = p.Character:FindFirstChild(pr[1])
								local b = p.Character:FindFirstChild(pr[2])
								o.Visible = Cfg.Esp.skel and a ~= nil and b ~= nil
								if o.Visible then
									o.From = c:WorldToViewportPoint(a.Position)
									o.To = c:WorldToViewportPoint(b.Position)
								end
							end
						end
					else
						hideAll(d)
					end
				elseif d then
					hideAll(d)
				end
			end
		end
	end
end)

-- monde

local WB = {}
local function applyWorld()
	if Cfg.World.fullbright then
		WB.b = WB.b or Lighting.Brightness
		WB.a = WB.a or Lighting.Ambient
		WB.o = WB.o or Lighting.OutdoorAmbient
		Lighting.Brightness = 3
		Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
	elseif WB.b then
		Lighting.Brightness = WB.b
		Lighting.Ambient = WB.a
		Lighting.OutdoorAmbient = WB.o
		WB.b, WB.a, WB.o = nil, nil, nil
	end
	if Cfg.World.nofog then
		WB.f = WB.f or Lighting.FogEnd
		Lighting.FogEnd = 1e6
	elseif WB.f then
		Lighting.FogEnd = WB.f
		WB.f = nil
	end
	Lighting.GlobalShadows = not Cfg.World.shadows
end

-- config

local function saveCfg()
	if not writefile then return end
	local copy = {}
	for k, v in pairs(Cfg) do
		if type(v) == "table" then
			copy[k] = {}
			for k2, v2 in pairs(v) do copy[k][k2] = v2 end
		end
	end
	pcall(function() writefile("2fi21/config.json", Http:JSONEncode(copy)) end)
end
local function loadCfg()
	if not (isfile and readfile) then return end
	if not isfile("2fi21/config.json") then return end
	local ok, data = pcall(function() return Http:JSONDecode(readfile("2fi21/config.json")) end)
	if not ok or type(data) ~= "table" then return end
	for k, v in pairs(data) do
		if type(v) == "table" and Cfg[k] then
			for k2, v2 in pairs(v) do Cfg[k][k2] = v2 end
		end
	end
end

-- interface

local A1    = Color3.fromRGB(158, 78, 245)
local A2    = Color3.fromRGB(226, 110, 255)
local BG    = Color3.fromRGB(9, 7, 13)
local SURF  = Color3.fromRGB(18, 14, 24)
local SURF2 = Color3.fromRGB(29, 22, 39)
local TXT   = Color3.fromRGB(240, 236, 248)
local MUT   = Color3.fromRGB(144, 130, 165)

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function tw(o, t, props)
	TS:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function glass(o, radius, alpha)
	new("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, o)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = alpha or 0.86 }, o)
	new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 0.94),
		}),
		Rotation = 90,
	}, o)
end
local function mark(parent, size, circle)
	local f = new("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = A1,
		BorderSizePixel = 0,
	}, parent)
	new("UICorner", {
		CornerRadius = circle and UDim.new(1, 0) or UDim.new(0, math.floor(size * 0.29)),
	}, f)
	new("UIGradient", { Color = ColorSequence.new(A2, A1), Rotation = 140 }, f)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.55 }, f)
	local img = new("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = LOGO,
		ScaleType = Enum.ScaleType.Crop,
	}, f)
	new("UICorner", {
		CornerRadius = circle and UDim.new(1, 0) or UDim.new(0.29, 0),
	}, img)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(size * 0.5),
		TextColor3 = Color3.new(1, 1, 1),
		Text = "2",
		ZIndex = 2,
	}, f)
	return f
end

local sg = new("ScreenGui", {
	Name = "2fi21",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, holder)

local halo = new("Frame", {
	Size = UDim2.fromOffset(Cfg.Aimbot.fov * 2, Cfg.Aimbot.fov * 2),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 1,
}, sg)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, halo)
new("UIStroke", { Color = A1, Thickness = 1, Transparency = 0.5 }, halo)

local toastBox = new("Frame", {
	Size = UDim2.fromOffset(220, 220),
	Position = UDim2.new(0, 24, 1, -250),
	BackgroundTransparency = 1,
	ZIndex = 90,
}, sg)
new("UIListLayout", {
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, toastBox)

local toastOrder = 0
local function notify(txt)
	toastOrder += 1
	local f = new("Frame", {
		Size = UDim2.fromOffset(206, 28),
		BackgroundColor3 = SURF,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = toastOrder,
		ZIndex = 91,
	}, toastBox)
	glass(f, 9, 0.8)
	new("TextLabel", {
		Size = UDim2.new(1, -18, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TXT,
		Text = txt,
		ZIndex = 92,
	}, f)
	tw(f, 0.2, { BackgroundTransparency = 0.1 })
	task.delay(2, function()
		if f.Parent then
			tw(f, 0.3, { BackgroundTransparency = 1 })
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("TextLabel") then tw(d, 0.3, { TextTransparency = 1 }) end
			end
			task.delay(0.4, function() f:Destroy() end)
		end
	end)
end

local main = new("Frame", {
	Size = UDim2.fromOffset(360, 524),
	Position = UDim2.new(0, 24, 0.5, -262),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
	Active = true,
	Visible = false,
	ZIndex = 50,
}, sg)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, main)
local mainStroke = new("UIStroke", { Color = A2, Thickness = 1, Transparency = 0.35 }, main)
local mainGlow = new("UIStroke", { Color = A1, Thickness = 7, Transparency = 0.9 }, main)

local head = new("Frame", {
	Size = UDim2.new(1, 0, 0, 60),
	BackgroundColor3 = SURF,
	BorderSizePixel = 0,
	ZIndex = 51,
}, main)
new("UICorner", { CornerRadius = UDim.new(0, 18) }, head)
new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(30, 19, 44), Color3.fromRGB(66, 28, 86)) }, head)
glass(head, 18, 0.9)
mark(head, 30).Position = UDim2.fromOffset(16, 15)

new("TextLabel", {
	Size = UDim2.new(1, -160, 0, 20),
	Position = UDim2.fromOffset(56, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = TXT,
	Text = "2fi21",
	ZIndex = 52,
}, head)
new("TextLabel", {
	Size = UDim2.new(1, -160, 0, 16),
	Position = UDim2.fromOffset(56, 32),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.fromRGB(168, 146, 195),
	Text = "el ula  ·  v" .. VER,
	ZIndex = 52,
}, head)

local function headBtn(txt, x, col)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, x, 0.5, -14),
		BackgroundColor3 = SURF2,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = col,
		Text = txt,
		ZIndex = 53,
	}, head)
	glass(b, 9, 0.8)
	b.MouseEnter:Connect(function() tw(b, 0.12, { BackgroundTransparency = 0.05 }) end)
	b.MouseLeave:Connect(function() tw(b, 0.12, { BackgroundTransparency = 0.45 }) end)
	return b
end
local logoB = headBtn("◱", -100, TXT)
local closeB = headBtn("✕", -36, Color3.fromRGB(255, 145, 155))

local side = new("Frame", {
	Size = UDim2.new(0, 64, 1, -60),
	Position = UDim2.fromOffset(0, 60),
	BackgroundColor3 = SURF,
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	ZIndex = 51,
}, main)
local pages = new("Frame", {
	Size = UDim2.new(1, -64, 1, -60),
	Position = UDim2.fromOffset(64, 60),
	BackgroundTransparency = 1,
	ZIndex = 51,
}, main)

local function page()
	local p = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = A2,
		ScrollBarImageTransparency = 0.4,
		Visible = false,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 51,
	}, pages)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 12),
	}, p)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	return p
end

local pVol, pCombat, pVis, pWorld, pPlayers, pCfg = page(), page(), page(), page(), page(), page()
local toggles = {}

local function banner(parent, key, title, sub)
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundColor3 = SURF2,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ClipsDescendants = true,
		ZIndex = 52,
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, f)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(52, 24, 76), Color3.fromRGB(24, 16, 34)), Rotation = 25 }, f)
	new("UIStroke", { Color = A2, Thickness = 1, Transparency = 0.65 }, f)
	local url = BANNER[key]
	if url and url ~= "" then
		local img = new("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = url,
			ScaleType = Enum.ScaleType.Crop,
			ImageTransparency = 0.5,
			ZIndex = 52,
		}, f)
		new("UICorner", { CornerRadius = UDim.new(0, 12) }, img)
		new("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(10, 8, 14)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.35),
				NumberSequenceKeypoint.new(1, 0.9),
			}),
			Rotation = 90,
		}, img)
	end
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.fromOffset(14, 26),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextSize = 17,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TXT,
		Text = title,
		ZIndex = 54,
	}, f)
	new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16),
		Position = UDim2.fromOffset(14, 45),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(202, 182, 226),
		Text = sub,
		ZIndex = 54,
	}, f)
end

local function section(parent, txt, order)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = A2,
		Text = string.upper(txt),
		LayoutOrder = order,
		ZIndex = 52,
	}, parent)
end

local function toggle(parent, order, label, get, set)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = SURF,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 52,
	}, parent)
	glass(row, 10, 0.9)
	new("TextLabel", {
		Size = UDim2.new(1, -68, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TXT,
		Text = label,
		ZIndex = 53,
	}, row)
	local pill = new("Frame", {
		Size = UDim2.fromOffset(42, 22),
		Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundColor3 = SURF2,
		BorderSizePixel = 0,
		ZIndex = 53,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.85 }, pill)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = MUT,
		BorderSizePixel = 0,
		ZIndex = 54,
	}, pill)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local function paint(s)
		tw(pill, 0.16, { BackgroundColor3 = s and A1 or SURF2 })
		tw(knob, 0.16, {
			Position = s and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = s and Color3.new(1, 1, 1) or MUT,
		})
		tw(row, 0.16, { BackgroundTransparency = s and 0 or 0.25 })
	end
	row.MouseEnter:Connect(function()
		if not get() then tw(row, 0.12, { BackgroundTransparency = 0.08 }) end
	end)
	row.MouseLeave:Connect(function()
		if not get() then tw(row, 0.12, { BackgroundTransparency = 0.25 }) end
	end)
	row.MouseButton1Click:Connect(function()
		local s = not get()
		set(s)
		paint(s)
	end)
	table.insert(toggles, { set = set, paint = paint, get = get })
	paint(get())
	return { paint = paint, set = set }
end

local function stepper(parent, order, label, min, max, step, get, set)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = SURF,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 52,
	}, parent)
	glass(row, 10, 0.9)
	new("TextLabel", {
		Size = UDim2.new(0.42, 0, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = MUT,
		Text = label,
		ZIndex = 53,
	}, row)
	local val = new("TextLabel", {
		Size = UDim2.fromOffset(48, 22),
		Position = UDim2.new(1, -104, 0.5, -11),
		BackgroundColor3 = SURF2,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = TXT,
		Text = tostring(get()),
		ZIndex = 53,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(0, 7) }, val)

	local function mkBtn(txt, x, delta)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(22, 22),
			Position = UDim2.new(1, x, 0.5, -11),
			BackgroundColor3 = SURF2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = TXT,
			Text = txt,
			ZIndex = 53,
		}, row)
		new("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
		b.MouseButton1Click:Connect(function()
			local n = math.clamp(get() + delta, min, max)
			set(n)
			val.Text = tostring(n)
		end)
	end
	mkBtn("−", -76, -step)
	mkBtn("+", -26, step)
	return { refresh = function() val.Text = tostring(get()) end }
end

local function cycler(parent, order, label, list, getIndex, setIndex, fmt)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = SURF,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		ZIndex = 52,
	}, parent)
	glass(row, 10, 0.9)
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = TXT,
		ZIndex = 53,
	}, row)
	local function paint()
		local i = getIndex()
		lbl.Text = label .. " : " .. (fmt and fmt(list[i], i) or tostring(list[i]))
	end
	paint()
	row.MouseButton1Click:Connect(function()
		setIndex(getIndex() % #list + 1)
		paint()
	end)
end

local function hold(parent, order, txt, onDown, onUp)
	local b = new("TextButton", {
		BackgroundColor3 = SURF2,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = TXT,
		Text = txt,
		LayoutOrder = order,
		ZIndex = 53,
	}, parent)
	glass(b, 9, 0.85)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			onDown()
			tw(b, 0.08, { BackgroundColor3 = A1, BackgroundTransparency = 0 })
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			onUp()
			tw(b, 0.12, { BackgroundColor3 = SURF2, BackgroundTransparency = 0.2 })
		end
	end)
	b.MouseLeave:Connect(function()
		onUp()
		tw(b, 0.12, { BackgroundColor3 = SURF2, BackgroundTransparency = 0.2 })
	end)
end

local function button(parent, order, txt, fn, col, height)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, height or 32),
		BackgroundColor3 = col or SURF2,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = TXT,
		Text = txt,
		LayoutOrder = order,
		ZIndex = 53,
	}, parent)
	glass(b, 10, 0.8)
	b.MouseButton1Click:Connect(function()
		if fn() then notify(txt) end
	end)
	return b
end

-- page vol

banner(pVol, "Vol", "Vol", "déplacement, vitesse, saut")
section(pVol, "vol", 2)
toggle(pVol, 3, "Fly", function() return Cfg.Fly.on end, SetFly)
stepper(pVol, 4, "Vitesse vol", 10, 500, 10, function() return Cfg.Fly.speed end, function(n) Cfg.Fly.speed = n end)
stepper(pVol, 5, "Réactivité %", 5, 100, 5, function() return math.floor(Cfg.Fly.smooth * 100) end,
	function(n) Cfg.Fly.smooth = n / 100 end)
toggle(pVol, 6, "Spin", function() return Cfg.Spin.on end, function(s) Cfg.Spin.on = s end)
stepper(pVol, 7, "Vitesse spin", 1, 60, 1, function() return Cfg.Spin.speed end, function(n) Cfg.Spin.speed = n end)

section(pVol, "direction", 8)
local padF = new("Frame", {
	Size = UDim2.new(1, 0, 0, 136),
	BackgroundTransparency = 1,
	LayoutOrder = 9,
	ZIndex = 52,
}, pVol)
new("UIGridLayout", {
	CellSize = UDim2.fromOffset(66, 30),
	CellPadding = UDim2.fromOffset(4, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, padF)
hold(padF, 1, "▲", function() Move.U = true end, function() Move.U = false end)
hold(padF, 2, "◀", function() Move.A = true end, function() Move.A = false end)
hold(padF, 3, "▼", function() Move.Dn = true end, function() Move.Dn = false end)
hold(padF, 4, "▶", function() Move.D = true end, function() Move.D = false end)
hold(padF, 5, "AVANT", function() Move.F = true end, function() Move.F = false end)
hold(padF, 6, "ARRIÈRE", function() Move.B = true end, function() Move.B = false end)

section(pVol, "marche", 10)
toggle(pVol, 11, "Speed hack", function() return Cfg.Walk.on end, function(s) Cfg.Walk.on = s end)
stepper(pVol, 12, "WalkSpeed", 16, 600, 4, function() return Cfg.Walk.value end, function(n) Cfg.Walk.value = n end)
toggle(pVol, 13, "JumpPower", function() return Cfg.Jump.on end, function(s) Cfg.Jump.on = s end)
stepper(pVol, 14, "JumpPower", 50, 600, 10, function() return Cfg.Jump.value end, function(n) Cfg.Jump.value = n end)
toggle(pVol, 15, "Saut infini", function() return Cfg.InfJump.on end, function(s) Cfg.InfJump.on = s end)
toggle(pVol, 16, "Noclip", function() return Cfg.Noclip.on end, function(s) Cfg.Noclip.on = s end)
toggle(pVol, 17, "Gravité custom", function() return Cfg.Gravity.on end, function(s) Cfg.Gravity.on = s end)
stepper(pVol, 18, "Gravité", 0, 300, 10, function() return Cfg.Gravity.value end, function(n) Cfg.Gravity.value = n end)

-- page combat

banner(pCombat, "Combat", "Combat", "visée, prédiction, emote")
section(pCombat, "viser", 2)
toggle(pCombat, 3, "Aimbot", function() return Cfg.Aimbot.on end, function(s)
	Cfg.Aimbot.on = s
	halo.Visible = s
end)
stepper(pCombat, 4, "Zone (px)", 40, 1000, 20, function() return Cfg.Aimbot.fov end, function(n)
	Cfg.Aimbot.fov = n
	halo.Size = UDim2.fromOffset(n * 2, n * 2)
end)
stepper(pCombat, 5, "Douceur %", 5, 100, 5, function() return math.floor(Cfg.Aimbot.smooth * 100) end,
	function(n) Cfg.Aimbot.smooth = n / 100 end)
cycler(pCombat, 6, "Partie visée", PARTS, function() return Cfg.Aimbot.part end, function(i) Cfg.Aimbot.part = i end)
stepper(pCombat, 7, "Prédiction", 0, 20, 1, function() return math.floor(Cfg.Aimbot.pred * 100) end,
	function(n) Cfg.Aimbot.pred = n / 100 end)
toggle(pCombat, 8, "Vérif mur", function() return Cfg.Aimbot.wall end, function(s) Cfg.Aimbot.wall = s end)
toggle(pCombat, 9, "Vérif équipe", function() return Cfg.Aimbot.team end, function(s) Cfg.Aimbot.team = s end)
toggle(pCombat, 10, "Halo", function() return halo.Visible end, function(s) halo.Visible = s end)

section(pCombat, "outils", 11)
toggle(pCombat, 12, "Auto click", function() return Cfg.AutoClick.on end, function(s) Cfg.AutoClick.on = s end)
stepper(pCombat, 13, "Délai (ms)", 30, 500, 10, function() return Cfg.AutoClick.delay end, function(n) Cfg.AutoClick.delay = n end)
toggle(pCombat, 14, "Emote infini", function() return Cfg.Emote.on end, function(s) Cfg.Emote.on = s end)
local emoteBox = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 28),
	BackgroundColor3 = SURF2,
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = TXT,
	Text = Cfg.Emote.id,
	ClearTextOnFocus = false,
	LayoutOrder = 15,
	ZIndex = 53,
}, pCombat)
glass(emoteBox, 9, 0.85)
emoteBox.FocusLost:Connect(function() Cfg.Emote.id = emoteBox.Text end)

-- page visuel

banner(pVis, "Visuel", "Visuel", "esp, chams, squelettes, tracers")
section(pVis, "joueurs", 2)
toggle(pVis, 3, "ESP", function() return Cfg.Esp.on end, function(s)
	Cfg.Esp.on = s
	if not s then for p in pairs(Esp) do killEsp(p) end end
end)
toggle(pVis, 4, "Boîte", function() return Cfg.Esp.box end, function(s) Cfg.Esp.box = s end)
toggle(pVis, 5, "Pseudo", function() return Cfg.Esp.name end, function(s) Cfg.Esp.name = s end)
toggle(pVis, 6, "Distance", function() return Cfg.Esp.dist end, function(s) Cfg.Esp.dist = s end)
toggle(pVis, 7, "Barre de vie", function() return Cfg.Esp.hp end, function(s) Cfg.Esp.hp = s end)
toggle(pVis, 8, "Squelette", function() return Cfg.Esp.skel end, function(s) Cfg.Esp.skel = s end)
toggle(pVis, 9, "Chams", function() return Cfg.Esp.cham end, function(s)
	Cfg.Esp.cham = s
	for p, d in pairs(Esp) do if d.hl then d.hl.Enabled = s end end
end)
toggle(pVis, 10, "Traits vers moi", function() return Cfg.Esp.trace end, function(s) Cfg.Esp.trace = s end)
cycler(pVis, 11, "Point de départ", ANCHORS, function() return Cfg.Esp.anchor end,
	function(i) Cfg.Esp.anchor = i end, function(v) return v.label end)
stepper(pVis, 12, "Distance max", 100, 3000, 100, function() return Cfg.Esp.max end, function(n) Cfg.Esp.max = n end)
toggle(pVis, 13, "Vérif équipe", function() return Cfg.Esp.team end, function(s) Cfg.Esp.team = s end)

section(pVis, "monde", 14)
toggle(pVis, 15, "Fullbright", function() return Cfg.World.fullbright end, function(s)
	Cfg.World.fullbright = s
	applyWorld()
end)
toggle(pVis, 16, "Sans brouillard", function() return Cfg.World.nofog end, function(s)
	Cfg.World.nofog = s
	applyWorld()
end)
toggle(pVis, 17, "Sans ombres", function() return Cfg.World.shadows end, function(s)
	Cfg.World.shadows = s
	applyWorld()
end)

-- page monde

banner(pWorld, "Monde", "Monde", "rendu, temps, personnage")
section(pWorld, "avatar", 2)
toggle(pWorld, 3, "Cacher mon perso", function() return Cfg.HideSelf.on end, function(s) Cfg.HideSelf.on = s end)
button(pWorld, 4, "Réinitialiser mon perso", function()
	local h = Char()
	if h then h.Health = 0; return true end
	return false
end)
button(pWorld, 5, "Téléport au hasard", function()
	local _, _, r = Char()
	if not r then return false end
	local base = r.Position
	r.CFrame = CFrame.new(base + Vector3.new(
		math.random(-1, 1) * 60,
		math.random(15, 90),
		math.random(-1, 1) * 60
	))
	return true
end)
section(pWorld, "ambiance", 6)
button(pWorld, 7, "Heure : midi", function()
	Lighting.ClockTime = 12
	return true
end)
button(pWorld, 8, "Heure : nuit", function()
	Lighting.ClockTime = 0
	return true
end)
toggle(pWorld, 9, "Anti-AFK", function() return Cfg.AntiAfk.on end, function(s) Cfg.AntiAfk.on = s end)

-- page joueurs

banner(pPlayers, "Joueurs", "Joueurs", "voir, suivre, téléporter")
section(pPlayers, "recherche", 2)
local filtBox = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 28),
	BackgroundColor3 = SURF2,
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = TXT,
	PlaceholderText = "filtrer par pseudo...",
	PlaceholderColor3 = MUT,
	Text = "",
	ClearTextOnFocus = false,
	LayoutOrder = 3,
	ZIndex = 53,
}, pPlayers)
glass(filtBox, 9, 0.85)

local listF = new("Frame", {
	Size = UDim2.new(1, 0, 0, 250),
	BackgroundTransparency = 1,
	LayoutOrder = 4,
	ZIndex = 52,
}, pPlayers)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listF)

local specOn, followOn = false, false

local function refreshList()
	for _, c in ipairs(listF:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local needle = string.lower(filtBox.Text)
	local i = 0
	for _, p in ipairs(P:GetPlayers()) do
		if p ~= LP and (needle == "" or string.find(string.lower(p.Name), needle, 1, true)) then
			i += 1
			local row = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = SURF,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = i,
				ZIndex = 53,
			}, listF)
			glass(row, 8, 0.85)
			new("TextLabel", {
				Size = UDim2.new(1, -96, 1, 0),
				Position = UDim2.fromOffset(10, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = TXT,
				Text = p.Name,
				ZIndex = 54,
			}, row)
			local function mini(txt, x, fn)
				local b = new("TextButton", {
					Size = UDim2.fromOffset(26, 20),
					Position = UDim2.new(1, x, 0.5, -10),
					BackgroundColor3 = SURF2,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					TextSize = 10,
					TextColor3 = TXT,
					Text = txt,
					ZIndex = 55,
				}, row)
				new("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
				b.MouseButton1Click:Connect(fn)
			end
			mini("⌖", -86, function()
				local _, _, r = Char()
				local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r and tr then
					r.CFrame = tr.CFrame * CFrame.new(0, 3, 0)
					notify("tp " .. p.Name)
				end
			end)
			mini("S", -56, function()
				followOn = not followOn
				followName = followOn and p.Name or nil
				notify(followOn and ("suivi " .. p.Name) or "suivi coupé")
			end)
			mini("◉", -26, function()
				specOn = not specOn
				specName = specOn and p.Name or nil
				Spectate = specOn
				notify(specOn and ("spec " .. p.Name) or "spec coupé")
			end)
		end
	end
end

button(pPlayers, 5, "Rafraîchir", function() refreshList(); return true end)
filtBox:GetPropertyChangedSignal("Text"):Connect(refreshList)

-- page config

banner(pCfg, "Config", "Config", "sauvegarde et infos")
section(pCfg, "profil", 2)
button(pCfg, 3, "Sauvegarder", function() saveCfg(); return true end)
button(pCfg, 4, "Charger", function()
	loadCfg()
	for _, t in ipairs(toggles) do t.paint(t.get()) end
	applyWorld()
	return true
end)
button(pCfg, 5, "Tout couper", function()
	for _, t in ipairs(toggles) do
		t.set(false)
		t.paint(false)
	end
	halo.Visible = false
	KillFly()
	for p in pairs(Esp) do killEsp(p) end
	return true
end, Color3.fromRGB(126, 34, 52))

section(pCfg, "serveur", 6)
button(pCfg, 7, "Rejoindre le serveur", function()
	pcall(function() TPS:Teleport(game.PlaceId) end)
	return true
end)
button(pCfg, 8, "Changer de serveur", function()
	pcall(function() TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId) end)
	return true
end)
button(pCfg, 9, "Réduire au logo", function()
	setHidden(true)
	return true
end)

section(pCfg, "infos", 10)
local statLbl = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundColor3 = SURF,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = MUT,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "",
	LayoutOrder = 11,
	ZIndex = 52,
}, pCfg)
glass(statLbl, 10, 0.9)

-- onglets

local tabs = {}
local function selectTab(entry)
	for _, o in ipairs(tabs) do
		o.page.Visible = false
		tw(o.btn, 0.14, { BackgroundTransparency = 0.5, BackgroundColor3 = SURF2, TextColor3 = MUT })
	end
	entry.page.Visible = true
	tw(entry.btn, 0.14, { BackgroundTransparency = 0, BackgroundColor3 = A1, TextColor3 = Color3.new(1, 1, 1) })
	if entry.page == pPlayers then refreshList() end
end

local function tabBtn(txt, index, target)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(44, 42),
		Position = UDim2.new(0.5, -22, 0, 10 + index * 48),
		BackgroundColor3 = SURF2,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = MUT,
		Text = txt,
		ZIndex = 52,
	}, side)
	glass(b, 12, 0.8)
	local entry = { btn = b, page = target }
	b.MouseButton1Click:Connect(function() selectTab(entry) end)
	table.insert(tabs, entry)
end

tabBtn("✈", 0, pVol)
tabBtn("◎", 1, pCombat)
tabBtn("◈", 2, pVis)
tabBtn("☀", 3, pWorld)
tabBtn("☻", 4, pPlayers)
tabBtn("⟳", 5, pCfg)
selectTab(tabs[1])

-- hud

local wm = new("Frame", {
	Size = UDim2.fromOffset(228, 32),
	Position = UDim2.new(1, -20, 0, 16),
	AnchorPoint = Vector2.new(1, 0),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	ZIndex = 60,
}, sg)
new("UICorner", { CornerRadius = UDim.new(0, 9) }, wm)
new("UIStroke", { Color = A2, Thickness = 1, Transparency = 0.55 }, wm)
mark(wm, 20).Position = UDim2.new(0, 8, 0.5, -10)
new("TextLabel", {
	Size = UDim2.new(1, -110, 1, 0),
	Position = UDim2.fromOffset(34, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = TXT,
	Text = "2fi21 el ula",
	ZIndex = 61,
}, wm)
local fpsLbl = new("TextLabel", {
	Size = UDim2.fromOffset(66, 32),
	Position = UDim2.new(1, -70, 0, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextColor3 = A2,
	Text = "",
	ZIndex = 61,
}, wm)

-- logo rond replié

local logoBtn = new("TextButton", {
	Size = UDim2.fromOffset(56, 56),
	Position = UDim2.new(0, 24, 0.5, -28),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Visible = false,
	ZIndex = 120,
}, sg)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, logoBtn)
new("UIStroke", { Color = A2, Thickness = 1, Transparency = 0.4 }, logoBtn)
local logoGlow = new("UIStroke", { Color = A1, Thickness = 5, Transparency = 0.85 }, logoBtn)
mark(logoBtn, 34, true).Position = UDim2.new(0.5, -17, 0.5, -17)
logoBtn.MouseEnter:Connect(function() tw(logoBtn, 0.12, { Size = UDim2.fromOffset(62, 62), BackgroundTransparency = 0 }) end)
logoBtn.MouseLeave:Connect(function() tw(logoBtn, 0.12, { Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 0.15 }) end)

local lDrag, lStart, lPos, lMoved = false, nil, nil, 0
logoBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then
		lDrag, lStart, lPos, lMoved = true, i.Position, logoBtn.Position, 0
	end
end)
UIS.InputChanged:Connect(function(i)
	if lDrag and (i.UserInputType == Enum.UserInputType.MouseMovement
		or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - lStart
		lMoved = math.max(lMoved, d.Magnitude)
		local c = Cam()
		local vw = c and c.ViewportSize.X or 1920
		local vh = c and c.ViewportSize.Y or 1080
		logoBtn.Position = UDim2.new(
			lPos.X.Scale,
			math.clamp(lPos.X.Offset + d.X, 0, vw - 58),
			lPos.Y.Scale,
			math.clamp(lPos.Y.Offset + d.Y, 0, vh - 58)
		)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then lDrag = false end
end)

local function setHidden(s)
	if s then
		tw(main, 0.18, { BackgroundTransparency = 1 })
		task.delay(0.16, function()
			main.Visible = false
			logoBtn.Visible = true
		end)
	else
		logoBtn.Visible = false
		main.Visible = true
		main.BackgroundTransparency = 0.08
	end
end
logoB.MouseButton1Click:Connect(function() setHidden(true) end)
logoBtn.MouseButton1Click:Connect(function()
	if lMoved < 7 then setHidden(false) end
end)

local function cleanup()
	for _, t in ipairs(toggles) do t.set(false); t.paint(false) end
	KillFly()
	for p in pairs(Esp) do killEsp(p) end
	applyWorld()
end
closeB.MouseButton1Click:Connect(function()
	cleanup()
	sg:Destroy()
	if getgenv()._2fi21_panel then getgenv()._2fi21_panel() end
end)

local drag, ds, sp2 = false, nil, nil
head.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then
		drag, ds, sp2 = true, i.Position, main.Position
	end
end)
UIS.InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.MouseMovement
		or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - ds
		main.Position = UDim2.new(sp2.X.Scale, sp2.X.Offset + d.X, sp2.Y.Scale, sp2.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

-- intro

local intro = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(5, 4, 8),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 200,
}, sg)
local ibox = new("Frame", {
	Size = UDim2.fromOffset(300, 160),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	ZIndex = 201,
}, intro)
local imark = mark(ibox, 12, true)
imark.AnchorPoint = Vector2.new(0.5, 0)
imark.Position = UDim2.new(0.5, 0, 0, 0)
local ititle = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 32),
	Position = UDim2.fromOffset(0, 68),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 24,
	TextColor3 = TXT,
	TextTransparency = 1,
	Text = "2fi21",
	ZIndex = 202,
}, ibox)
local isub = new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 18),
	Position = UDim2.fromOffset(0, 100),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = Color3.fromRGB(175, 152, 200),
	TextTransparency = 1,
	Text = "el ula  ·  v" .. VER,
	ZIndex = 202,
}, ibox)
local barW = new("Frame", {
	Size = UDim2.fromOffset(190, 3),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 132),
	BackgroundColor3 = SURF2,
	BorderSizePixel = 0,
	ZIndex = 202,
}, ibox)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, barW)
local barF = new("Frame", {
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = A2,
	BorderSizePixel = 0,
	ZIndex = 203,
}, barW)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, barF)
new("UIGradient", { Color = ColorSequence.new(A1, A2) }, barF)

task.spawn(function()
	loadCfg()
	tw(intro, 0.32, { BackgroundTransparency = 0 })
	task.wait(0.18)
	tw(imark, 0.45, { Size = UDim2.fromOffset(58, 58) })
	tw(ititle, 0.35, { TextTransparency = 0 })
	tw(isub, 0.35, { TextTransparency = 0 })
	tw(barF, 1.5, { Size = UDim2.new(1, 0, 1, 0) })
	task.wait(1.9)
	tw(intro, 0.4, { BackgroundTransparency = 1 })
	tw(ititle, 0.3, { TextTransparency = 1 })
	tw(isub, 0.3, { TextTransparency = 1 })
	task.delay(0.45, function() intro:Destroy() end)
	main.Visible = true
	main.Size = UDim2.fromOffset(320, 460)
	main.BackgroundTransparency = 1
	tw(main, 0.32, { Size = UDim2.fromOffset(360, 524), BackgroundTransparency = 0.08 })
	for _, t in ipairs(toggles) do t.paint(t.get()) end
	applyWorld()
end)

-- boucle hud

local frames, clock = 0, 0
hook(RunService.RenderStepped, "hud", function(dt)
	local t = tick()
	local hue = (t * 0.06) % 1
	mainStroke.Color = Color3.fromHSV(hue, 0.6, 1)
	mainGlow.Color = Color3.fromHSV((hue + 0.1) % 1, 0.65, 1)
	logoGlow.Color = Color3.fromHSV(hue, 0.6, 1)
	mainGlow.Transparency = 0.86 + math.sin(t * 2) * 0.07
	frames += 1
	clock += dt
	if clock >= 0.5 then
		fpsLbl.Text = math.floor(frames / clock) .. " fps"
		frames, clock = 0, 0
	end
	local _, h = Char()
	statLbl.Text = string.format(
		"  hp %s   fps %d   joueurs %d\n  fly %s   esp %s\n  aim %s   noclip %s",
		h and math.floor(h.Health) or "-",
		math.floor(frames / math.max(clock, 0.001)),
		#P:GetPlayers(),
		Cfg.Fly.on and "on" or "off",
		Cfg.Esp.on and "on" or "off",
		Cfg.Aimbot.on and "on" or "off",
		Cfg.Noclip.on and "on" or "off"
	)
end)

getgenv()._2fi21 = cleanup

end, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)

if not bootOk then report("main", bootErr) end