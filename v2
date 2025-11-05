-- Lukcyy Admin GUI + Client Features
-- All-in-one LocalScript

-- CONFIGS
local toggleKey = Enum.KeyCode.RightShift -- open/close GUI
local defaultWalkSpeed = 16
local flySpeedDefault = 100
local maxSpeedAllowed = 500
local ctrlTeleportKey = Enum.KeyCode.LeftControl
-- END CONFIGS

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- STATE
local player = LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:FindFirstChildWhichIsA("Humanoid") or character:WaitForChild("Humanoid")
local mouse = player:GetMouse()

local guiOpen = false
local isNoclip = false
local isFlying = false
local flySpeed = flySpeedDefault
local ctrlTeleportEnabled = true

-- HELPER: refresh character on respawn
local function refreshCharacter()
	character = player.Character or player.CharacterAdded:Wait()
	humanoid = character:FindFirstChildWhichIsA("Humanoid") or character:WaitForChild("Humanoid")
end
player.CharacterAdded:Connect(refreshCharacter)

-- GUI CREATION
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LukcyyGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0,360,0,420)
mainFrame.Position = UDim2.new(0.5,-180,1.2,-210)
mainFrame.AnchorPoint = Vector2.new(0.5,0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(30,30,35)
mainFrame.Visible = false
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner", mainFrame)
corner.CornerRadius = UDim.new(0,16)

local header = Instance.new("Frame", mainFrame)
header.Size = UDim2.new(1,0,0,48)
header.BackgroundTransparency = 1

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1,-24,1,0)
title.Position = UDim2.new(0,12,0,0)
title.BackgroundTransparency = 1
title.Text = "Lukcyy"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(235,235,235)
title.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0,28,0,28)
closeBtn.AnchorPoint = Vector2.new(1,0)
closeBtn.Position = UDim2.new(1,-12,0,10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200,60,60)
closeBtn.BackgroundTransparency = 0.2
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.TextColor3 = Color3.new(1,1,1)
local cbcorner = Instance.new("UICorner", closeBtn)
cbcorner.CornerRadius = UDim.new(0,8)

local content = Instance.new("Frame", mainFrame)
content.Size = UDim2.new(1,-24,1,-72)
content.Position = UDim2.new(0,12,0,56)
content.BackgroundTransparency = 1

local UIList = Instance.new("UIListLayout", content)
UIList.Padding = UDim.new(0,10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Helper functions
local function newRow(height)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1,0,0,height or 44)
	row.BackgroundTransparency = 1
	row.Parent = content
	return row
end

local function makeLabel(parent,text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.45,0,1,0)
	lbl.Position = UDim2.new(0,6,0,0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 14
	lbl.TextColor3 = Color3.fromRGB(230,230,230)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent
	return lbl
end

local function makeTextBox(parent,placeholder)
	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(0.45,0,1,0)
	tb.Position = UDim2.new(0.5,-6,0,0)
	tb.BackgroundColor3 = Color3.fromRGB(42,42,48)
	tb.TextColor3 = Color3.fromRGB(240,240,240)
	tb.PlaceholderText = placeholder or ""
	tb.ClearTextOnFocus = false
	tb.Font = Enum.Font.Gotham
	tb.TextSize = 14
	tb.Parent = parent
	local boxCorner = Instance.new("UICorner", tb)
	boxCorner.CornerRadius = UDim.new(0,8)
	return tb
end

local function makeButton(parent,text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.45,0,1,0)
	b.Position = UDim2.new(0.5,-6,0,0)
	b.BackgroundColor3 = Color3.fromRGB(80,80,90)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.fromRGB(245,245,245)
	b.Parent = parent
	local bcorner = Instance.new("UICorner", b)
	bcorner.CornerRadius = UDim.new(0,8)
	return b
end

-- WalkSpeed
do
	local row = newRow(44)
	makeLabel(row,"Walk Speed")
	local speedBox = makeTextBox(row,tostring(defaultWalkSpeed))
	local applyBtn = makeButton(row,"Set")
	applyBtn.Size = UDim2.new(0.2,0,1,0)
	applyBtn.Position = UDim2.new(0.78,-6,0,0)
	applyBtn.MouseButton1Click:Connect(function()
		local val = tonumber(speedBox.Text)
		if not val then return end
		val = math.clamp(val,0,maxSpeedAllowed)
		if humanoid then humanoid.WalkSpeed = val end
	end)
end

-- Noclip toggle
local noclipBtn
do
	local row = newRow(44)
	makeLabel(row,"Noclip (local)")
	noclipBtn = makeButton(row,"Off")
	noclipBtn.MouseButton1Click:Connect(function()
		isNoclip = not isNoclip
		noclipBtn.Text = isNoclip and "On" or "Off"
	end)
end

-- Fly toggle
local flyBtn
do
	local row = newRow(44)
	makeLabel(row,"Fly (local)")
	flyBtn = makeButton(row,"Off")
	flyBtn.MouseButton1Click:Connect(function()
		isFlying = not isFlying
		flyBtn.Text = isFlying and "On" or "Off"
	end)
end

-- Ctrl+click teleport
local ctrlBtn
do
	local row = newRow(44)
	makeLabel(row,"Ctrl+Click Teleport")
	ctrlBtn = makeButton(row, ctrlTeleportEnabled and "On" or "Off")
	ctrlBtn.MouseButton1Click:Connect(function()
		ctrlTeleportEnabled = not ctrlTeleportEnabled
		ctrlBtn.Text = ctrlTeleportEnabled and "On" or "Off"
	end)
end

-- Teleport to player by name
local tpBox
do
	local row = newRow(44)
	makeLabel(row,"Teleport to player")
	tpBox = makeTextBox(row,"playerName")
	local goBtn = makeButton(row,"Go")
	goBtn.Size = UDim2.new(0.2,0,1,0)
	goBtn.Position = UDim2.new(0.78,-6,0,0)
	goBtn.MouseButton1Click:Connect(function()
		local name = tpBox.Text and tpBox.Text:match("%S+")
		if not name then return end
		local target = Players:FindFirstChild(name)
		if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then return end
		local hrp = target.Character.HumanoidRootPart
		refreshCharacter()
		if character and character:FindFirstChild("HumanoidRootPart") then
			character.HumanoidRootPart.CFrame = hrp.CFrame + Vector3.new(2,0,0)
		end
	end)
end

-- GUI show/hide
function toggleGUI(open)
	if open == nil then open = not guiOpen end
	guiOpen = open
	if guiOpen then
		mainFrame.Visible = true
		mainFrame.Position = UDim2.new(0.5,-180,1.2,-210)
		local tween = TweenService:Create(mainFrame,TweenInfo.new(0.35,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,-180,0.5,-210)})
		tween:Play()
	else
		local tween = TweenService:Create(mainFrame,TweenInfo.new(0.28,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0.5,-180,1.2,-210)})
		tween:Play()
		tween.Completed:Connect(function() mainFrame.Visible=false end)
	end
end

closeBtn.MouseButton1Click:Connect(function() toggleGUI(false) end)
UserInputService.InputBegan:Connect(function(input,processed)
	if processed then return end
	if input.KeyCode == toggleKey then toggleGUI() end
end)

-- Ctrl-click teleport
mouse.Button1Down:Connect(function()
	if ctrlTeleportEnabled and UserInputService:IsKeyDown(ctrlTeleportKey) then
		refreshCharacter()
		if character and character:FindFirstChild("HumanoidRootPart") then
			character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.p + Vector3.new(0,3,0))
		end
	end
end)

-- FLY implementation
do
	local bv,bg,con
	local function startFly()
		refreshCharacter()
		if not character or not character:FindFirstChild("HumanoidRootPart") then return end
		local hrp = character.HumanoidRootPart
		local hum = humanoid
		if not hum then return end
		bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(9e4,9e4,9e4)
		bv.Parent = hrp
		bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(9e4,9e4,9e4)
		bg.Parent = hrp
		con = RunService.RenderStepped:Connect(function()
			if not isFlying then return end
			hum.PlatformStand = true
			local cam = workspace.CurrentCamera
			local moveVec = Vector3.new()
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += cam.CFrame.UpVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= cam.CFrame.UpVector end
			bv.Velocity = (moveVec.Unit * flySpeed) * (moveVec.Magnitude>0 and 1 or 0)
			bg.CFrame = cam.CFrame
		end)
	end
	local function stopFly()
		if con then con:Disconnect(); con=nil end
		if bv then bv:Destroy(); bv=nil end
		if bg then bg:Destroy(); bg=nil end
		if humanoid then humanoid.PlatformStand=false end
	end
	RunService.Heartbeat:Connect(function()
		if isFlying and not bv then startFly()
		elseif not isFlying and bv then stopFly() end
	end)
end

-- Noclip enforcement
RunService.Stepped:Connect(function()
	if isNoclip and character then
		for _,part in pairs(character:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide=false end
		end
	end
end)

warn("Lukcyy GUI loaded. Client-side only. Fly, WalkSpeed, Noclip, Teleport features are local.")
        
