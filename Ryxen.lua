--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==========================================
-- CONFIGURACIÓN BÁSICA
-- ==========================================
local Config = {
	Fly = false,
	FlySpeed = 60,
	Noclip = false,
	Chams = false,
	ChamsColor = Color3.fromRGB(0, 220, 255),
	ESPBox = false,
	Speed = false,
	BoostWalkSpeed = 40,
}

-- ==========================================
-- INTERFAZ BÁSICA
-- ==========================================
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("BasicPanelGUI")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "BasicPanelGUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local visualFolder = Instance.new("Folder")
visualFolder.Name = "ESPVisuals"
visualFolder.Parent = gui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(220, 236)
panel.Position = UDim2.new(0, 20, 0.5, -118)
panel.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
panel.BorderSizePixel = 1
panel.BorderColor3 = Color3.fromRGB(60, 68, 90)
panel.Active = true
panel.Draggable = true
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
title.BorderSizePixel = 0
title.Text = "ʙᴀsɪᴄ ᴍᴇɴᴜ"
title.TextColor3 = Color3.fromRGB(240, 244, 255)
title.Font = Enum.Font.BuilderSansBold
title.TextSize = 14
title.Parent = panel

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -12, 1, -40)
list.Position = UDim2.fromOffset(6, 36)
list.BackgroundTransparency = 1
list.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = list

local function makeToggle(text: string, initial: boolean, onChange: (boolean) -> ())
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
	row.BorderSizePixel = 0
	row.Parent = list

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.fromOffset(8, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(230, 235, 248)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.BuilderSansMedium
	lbl.TextSize = 13
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(48, 22)
	btn.Position = UDim2.new(1, -54, 0.5, -11)
	btn.Font = Enum.Font.BuilderSansBold
	btn.TextSize = 11
	btn.Parent = row

	local state = initial
	local function paint()
		btn.Text = state and "ON" or "OFF"
		btn.BackgroundColor3 = state and Color3.fromRGB(40, 160, 105) or Color3.fromRGB(48, 54, 70)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		state = not state
		paint()
		onChange(state)
	end)
end

-- ==========================================
-- FLY
-- ==========================================
local flyAtt: Attachment? = nil
local flyLV: LinearVelocity? = nil

local function stopFly()
	if flyLV then
		flyLV:Destroy()
		flyLV = nil
	end
	if flyAtt then
		flyAtt:Destroy()
		flyAtt = nil
	end
end

local function startFly()
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	stopFly()

	local att = Instance.new("Attachment")
	att.Parent = root

	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = root

	flyAtt = att
	flyLV = lv
end

local function updateFly()
	if not Config.Fly then
		return
	end
	if not flyLV or not flyAtt or not flyAtt.Parent then
		startFly()
	end
	if not flyLV then
		return
	end

	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		dir += Camera.CFrame.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		dir -= Camera.CFrame.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		dir -= Camera.CFrame.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		dir += Camera.CFrame.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		dir += Vector3.yAxis
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		dir -= Vector3.yAxis
	end

	flyLV.VectorVelocity = (dir.Magnitude > 0 and dir.Unit or Vector3.zero) * Config.FlySpeed
end

-- ==========================================
-- NOCLIP
-- ==========================================
local function updateNoclip()
	if not Config.Noclip then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then
			p.CanCollide = false
		end
	end
end

-- ==========================================
-- CHAMS
-- ==========================================
local chamsMap: { [Player]: Highlight } = {}

local function refreshChams()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local hl = chamsMap[plr]
			if not hl then
				hl = Instance.new("Highlight")
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.FillTransparency = 0.45
				hl.OutlineTransparency = 0
				hl.Parent = visualFolder
				chamsMap[plr] = hl
			end
			hl.FillColor = Config.ChamsColor
			hl.OutlineColor = Config.ChamsColor
			hl.Adornee = Config.Chams and plr.Character or nil
		end
	end
end

-- ==========================================
-- ESP BOX
-- ==========================================
local boxes: { [Player]: Frame } = {}

local function createBox(plr: Player)
	if plr == LocalPlayer or boxes[plr] then
		return
	end
	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.Visible = false
	box.Parent = visualFolder

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 75, 100)
	stroke.Thickness = 1.5
	stroke.Parent = box

	boxes[plr] = box
end

for _, p in ipairs(Players:GetPlayers()) do
	createBox(p)
end
Players.PlayerAdded:Connect(createBox)
Players.PlayerRemoving:Connect(function(p)
	if boxes[p] then
		boxes[p]:Destroy()
		boxes[p] = nil
	end
	if chamsMap[p] then
		chamsMap[p]:Destroy()
		chamsMap[p] = nil
	end
end)

local function updateESPBox()
	if not Config.ESPBox then
		for _, box in pairs(boxes) do
			box.Visible = false
		end
		return
	end

	for plr, box in pairs(boxes) do
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if char and root and hum and hum.Health > 0 then
			local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
			if onScreen and pos.Z > 0 then
				local top = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
				local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.3, 0))
				local h = math.clamp(math.abs(bottom.Y - top.Y), 16, 800)
				local w = math.clamp(h * 0.55, 14, 450)

				box.Position = UDim2.fromOffset(pos.X - w * 0.5, top.Y)
				box.Size = UDim2.fromOffset(w, h)
				box.Visible = true
			else
				box.Visible = false
			end
		else
			box.Visible = false
		end
	end
end

-- ==========================================
-- VELOCIDAD
-- ==========================================
local normalSpeed = 16

local function applySpeed()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = Config.Speed and Config.BoostWalkSpeed or normalSpeed
	end
end

-- ==========================================
-- BOTONES
-- ==========================================
makeToggle("ꜰʟʏ", false, function(v)
	Config.Fly = v
	if v then
		startFly()
	else
		stopFly()
	end
end)

makeToggle("ɴᴏᴄʟɪᴘ", false, function(v)
	Config.Noclip = v
end)

makeToggle("ᴄʜᴀᴍs", false, function(v)
	Config.Chams = v
	refreshChams()
end)

makeToggle("ᴇsᴘ ʙᴏx", false, function(v)
	Config.ESPBox = v
end)

makeToggle("sᴘᴇᴇᴅ", false, function(v)
	Config.Speed = v
	applySpeed()
end)

-- ==========================================
-- LOOP
-- ==========================================
RunService.RenderStepped:Connect(function()
	updateFly()
	updateNoclip()
	updateESPBox()
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.2)
	if Config.Fly then
		startFly()
	end
	if Config.Speed then
		applySpeed()
	end
	refreshChams()
end)
