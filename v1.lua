-- client_admin_gui.lua (LocalScript)
-- Single-file client GUI + local-only features: speed, noclip (local), fly (local), ctrl-click teleport (local), teleport-to-player (local)

-- CONFIGS
local toggleKey = Enum.KeyCode.RightShift -- open/close GUI via key
local guiOpen = false
local defaultWalkSpeed = 16
local flySpeedDefault = 100
local maxSpeedAllowed = 500
local ctrlTeleportKey = Enum.KeyCode.LeftControl -- hold ctrl to use ctrl-click teleport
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

local isNoclip = false
local isFlying = false
local flySpeed = flySpeedDefault
local ctrlTeleportEnabled = true

-- HELPER: ensure character/humanoid references update on respawn
local function refreshCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    humanoid = character:FindFirstChildWhichIsA("Humanoid") or character:WaitForChild("Humanoid")
end
player.CharacterAdded:Connect(refreshCharacter)

-- UI CREATION
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdminClientGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 360, 0, 420)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -210)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mainFrame.BackgroundTransparency = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

-- rounded corners
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = mainFrame

-- drop shadow (simple)
local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.Size = UDim2.new(1, 16, 1, 16)
shadow.Position = UDim2.new(0, -8, 0, -8)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://4218511831" -- subtle shadow image (if unavailable it's okay)
shadow.ImageTransparency = 0.7
shadow.ZIndex = 0
shadow.Parent = mainFrame

-- header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = mainFrame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Quick Tools"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(235,235,235)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -12, 0, 10)
closeBtn.BackgroundTransparency = 0.2
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Parent = header
local cbcorner = Instance.new("UICorner", closeBtn)

-- vertical layout for controls
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -24, 1, -72)
content.Position = UDim2.new(0, 12, 0, 56)
content.BackgroundTransparency = 1
content.Parent = mainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIList.Parent = content

-- small helper to create labeled row
local function newRow(height)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, height or 44)
    row.BackgroundTransparency = 1
    row.Parent = content
    return row
end

local function makeLabel(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.45, 0, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 14
    lbl.TextColor3 = Color3.fromRGB(230,230,230)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    return lbl
end

local function makeTextBox(parent, placeholder)
    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(0.45, 0, 1, 0)
    tb.Position = UDim2.new(0.5, -6, 0, 0)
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

local function makeButton(parent, text)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.45, 0, 1, 0)
    b.Position = UDim2.new(0.5, -6, 0, 0)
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

-- WalkSpeed row
do
    local row = newRow(44)
    local lbl = makeLabel(row, "Walk Speed")
    local speedBox = makeTextBox(row, tostring(defaultWalkSpeed))
    local applyBtn = makeButton(row, "Apply")
    applyBtn.Size = UDim2.new(0.2,0,1,0)
    applyBtn.Position = UDim2.new(0.78, -6, 0, 0)
    applyBtn.Text = "Set"

    applyBtn.MouseButton1Click:Connect(function()
        local val = tonumber(speedBox.Text)
        if not val then
            warn("Invalid speed")
            return
        end
        val = math.clamp(val, 0, maxSpeedAllowed)
        -- Set local walk speed
        if humanoid then
            humanoid.WalkSpeed = val
        end
    end)
end

-- Noclip toggle
local noclipToggleBtn = nil
do
    local row = newRow(44)
    local lbl = makeLabel(row, "Noclip (local)")
    noclipToggleBtn = makeButton(row, "Off")
    noclipToggleBtn.BackgroundColor3 = Color3.fromRGB(85,85,95)
    noclipToggleBtn.MouseButton1Click:Connect(function()
        isNoclip = not isNoclip
        noclipToggleBtn.Text = isNoclip and "On" or "Off"
        -- Apply locally
        if isNoclip and character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        elseif character then
            -- restore (best-effort)
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end)
end

-- Fly toggle (client-side)
local flyToggleBtn = nil
do
    local row = newRow(44)
    local lbl = makeLabel(row, "Fly (local)")
    flyToggleBtn = makeButton(row, "Off")
    flyToggleBtn.MouseButton1Click:Connect(function()
        isFlying = not isFlying
        flyToggleBtn.Text = isFlying and "On" or "Off"
    end)
end

-- Ctrl-click teleport toggle
local ctrlRowBtn = nil
do
    local row = newRow(44)
    local lbl = makeLabel(row, "Ctrl+Click Teleport")
    ctrlRowBtn = makeButton(row, ctrlTeleportEnabled and "On" or "Off")
    ctrlRowBtn.MouseButton1Click:Connect(function()
        ctrlTeleportEnabled = not ctrlTeleportEnabled
        ctrlRowBtn.Text = ctrlTeleportEnabled and "On" or "Off"
    end)
end

-- Teleport to player by name (local)
local tpNameBox = nil
do
    local row = newRow(44)
    local lbl = makeLabel(row, "Teleport to player (name)")
    tpNameBox = makeTextBox(row, "playerName")
    local tpBtn = makeButton(row, "Go")
    tpBtn.Size = UDim2.new(0.2,0,1,0)
    tpBtn.Position = UDim2.new(0.78, -6, 0, 0)
    tpBtn.MouseButton1Click:Connect(function()
        local name = tpNameBox.Text and tpNameBox.Text:match("%S+")
        if not name then return end
        local target = Players:FindFirstChild(name)
        if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then
            warn("Player not found or not available")
            return
        end
        local hrp = target.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            -- local-only teleport to their position
            refreshCharacter()
            local myHRP = character:FindFirstChild("HumanoidRootPart")
            if myHRP then
                myHRP.CFrame = hrp.CFrame + Vector3.new(2,0,0) -- offset
            end
        end
    end)
end

-- small footer buttons: hide/close
do
    local row = newRow(40)
    local closeBtnSmall = makeButton(row, "Close GUI")
    closeBtnSmall.MouseButton1Click:Connect(function()
        toggleGUI(false)
    end)
end

-- TWEENS and show/hide helper
function toggleGUI(open)
    if open == nil then open = not guiOpen end
    guiOpen = open
    if guiOpen then
        mainFrame.Visible = true
        mainFrame.Position = UDim2.new(0.5, -180, 1.2, -210)
        local tween = TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -180, 0.5, -210), Size = UDim2.new(0, 360, 0, 420)})
        tween:Play()
    else
        local tween = TweenService:Create(mainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -180, 1.2, -210)})
        tween:Play()
        tween.Completed:Connect(function()
            mainFrame.Visible = false
        end)
    end
end

-- wire close button
closeBtn.MouseButton1Click:Connect(function()
    toggleGUI(false)
end)

-- open via key
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == toggleKey then
        toggleGUI()
    end
end)

-- CTRL + click teleport behavior
mouse.Button1Down:Connect(function()
    if ctrlTeleportEnabled and UserInputService:IsKeyDown(ctrlTeleportKey) then
        local targetPos = mouse.Hit.p
        refreshCharacter()
        if character and character:FindFirstChild("HumanoidRootPart") then
            character.HumanoidRootPart.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
        end
    end
end)

-- FLY loop (client-only): simple implementation
do
    local bv, bg, con
    local function startFly()
        refreshCharacter()
        if not character or not character:FindFirstChild("HumanoidRootPart") then return end
        local hrp = character:WaitForChild("HumanoidRootPart")
        local hum = character:FindFirstChildWhichIsA("Humanoid")
        if not hum then return end

        bv = Instance.new("BodyVelocity")
        bg = Instance.new("BodyGyro")
        bv.MaxForce = Vector3.new(9e4,9e4,9e4)
        bv.Parent = hrp
        bg.MaxTorque = Vector3.new(9e4,9e4,9e4)
        bg.Parent = hrp

        con = RunService.RenderStepped:Connect(function()
            if not isFlying then return end
            hum.PlatformStand = true
            local cam = workspace.CurrentCamera
            local moveVec = Vector3.new(0,0,0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + cam.CFrame.UpVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec = moveVec - cam.CFrame.UpVector end

            bv.Velocity = moveVec.Unit * (flySpeed) * (moveVec.Magnitude > 0 and 1 or 0)
            bg.CFrame = cam.CFrame
        end)
    end

    local function stopFly()
        if con then con:Disconnect(); con=nil end
        if bv then bv:Destroy(); bv=nil end
        if bg then bg:Destroy(); bg=nil end
        if character then
            local hum = character:FindFirstChildWhichIsA("Humanoid")
            if hum then hum.PlatformStand = false end
        end
    end

    -- Toggle hook: UI button already flips isFlying
    RunService.Heartbeat:Connect(function()
        if isFlying and not bv then
            startFly()
        elseif not isFlying and bv then
            stopFly()
        end
    end)
end

-- Noclip enforcement while toggled (client-only)
RunService.Stepped:Connect(function()
    if isNoclip and character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- Safety notes printed client-side
warn("Client GUI loaded. This GUI only affects your client. Server-state changes (moving other players, true god-mode, or server-wide lag) require server-side code and proper permission checks.")
