-- Rotweaker | Standard Roblox Tabbed UI Framework with Keybind & Cursor Control
-- Fully Animated & Functional: Aimbot (Pull + Team Check), ESP (Drawing API + Team Colors), Misc (Exploits)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Camera = game:GetService("Workspace").CurrentCamera

local LocalPlayer = Players.LocalPlayer

-- Configuration Table
local Config = {
    Aimbot = {
        Enabled = false,
        TeamCheck = true,
        ShowFOV = false,
        FOVRadius = 100,
        Smoothness = 5, -- "Pull" towards enemy (lower is faster snap, higher is smoother pull)
        TargetPart = "Head"
    },
    ESP = {
        Enabled = false,
        TeamCheck = true,
        Boxes = false,
        Tracers = false,
        Names = false,
        Rainbow = false -- Interesting Feature
    },
    Misc = {
        WalkSpeed = 16,
        JumpPower = 50,
        Noclip = false,
        Spinbot = false, -- Interesting Feature
        HitboxExpander = false -- Interesting Feature
    }
}

---------------------------------------------------------
-- ROTWEAKER HUD (Watermark)
---------------------------------------------------------
local function createWatermark()
    local hudGui = Instance.new("ScreenGui")
    hudGui.Name = "RotweakerHUD"
    hudGui.ResetOnSpawn = false
    -- Try to hide in CoreGui if exploit supports it, else PlayerGui
    local success, _ = pcall(function() hudGui.Parent = CoreGui end)
    if not success then hudGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local watermark = Instance.new("TextLabel")
    watermark.Size = UDim2.new(0, 200, 0, 25)
    watermark.Position = UDim2.new(0, 15, 0, 15)
    watermark.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    watermark.BorderSizePixel = 0
    watermark.Text = " Rotweaker | FPS: 0"
    watermark.TextColor3 = Color3.fromRGB(255, 255, 255)
    watermark.Font = Enum.Font.GothamBold
    watermark.TextSize = 14
    watermark.TextXAlignment = Enum.TextXAlignment.Left
    watermark.Parent = hudGui

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 255)
    stroke.Thickness = 1
    stroke.Parent = watermark

    local uicorner = Instance.new("UICorner")
    uicorner.CornerRadius = UDim.new(0, 4)
    uicorner.Parent = watermark

    -- Update FPS
    local frames = 0
    RunService.RenderStepped:Connect(function()
        frames = frames + 1
    end)
    task.spawn(function()
        while task.wait(1) do
            watermark.Text = " Rotweaker | FPS: " .. tostring(frames)
            frames = 0
            if Config.ESP.Rainbow then
                local hue = tick() % 5 / 5
                stroke.Color = Color3.fromHSV(hue, 1, 1)
            else
                stroke.Color = Color3.fromRGB(80, 80, 255)
            end
        end
    end)
end
createWatermark()

---------------------------------------------------------
-- MENU CREATION & ANIMATIONS
---------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RotweakerMenu"
screenGui.ResetOnSpawn = false
local success, _ = pcall(function() screenGui.Parent = CoreGui end)
if not success then screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 500, 0, 350)
mainFrame.Position = UDim2.new(0.5, -250, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -10, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "ROTWEAKER"
titleText.TextColor3 = Color3.fromRGB(100, 100, 255)
titleText.Font = Enum.Font.GothamBlack
titleText.TextSize = 16
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(0, 120, 1, -30)
tabContainer.Position = UDim2.new(0, 0, 0, 30)
tabContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
tabContainer.BorderSizePixel = 0
tabContainer.Parent = mainFrame

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.FillDirection = Enum.FillDirection.Vertical
tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabListLayout.Parent = tabContainer

local pagesContainer = Instance.new("Frame")
pagesContainer.Size = UDim2.new(1, -120, 1, -30)
pagesContainer.Position = UDim2.new(0, 120, 0, 30)
pagesContainer.BackgroundTransparency = 1
pagesContainer.Parent = mainFrame

local pages = {}
local buttons = {}

-- Tween Animation Helper
local function tweenObj(obj, properties, duration)
    local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tween = TweenService:Create(obj, info, properties)
    tween:Play()
    return tween
end

local function createTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.LayoutOrder = order
    btn.Parent = tabContainer
    
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.Visible = false
    page.Parent = pagesContainer
    
    local pageLayout = Instance.new("UIListLayout")
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Padding = UDim.new(0, 5)
    pageLayout.Parent = page
    
    pages[name] = page
    buttons[name] = btn
    
    btn.MouseEnter:Connect(function()
        if not page.Visible then
            tweenObj(btn, {BackgroundColor3 = Color3.fromRGB(35, 35, 40)}, 0.15)
        end
    end)
    btn.MouseLeave:Connect(function()
        if not page.Visible then
            tweenObj(btn, {BackgroundColor3 = Color3.fromRGB(25, 25, 30)}, 0.15)
        end
    end)
    
    btn.MouseButton1Click:Connect(function()
        for pageName, p in pairs(pages) do
            p.Visible = (pageName == name)
            local targetColor = (pageName == name) and Color3.fromRGB(45, 45, 55) or Color3.fromRGB(25, 25, 30)
            local targetTextColor = (pageName == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
            tweenObj(buttons[pageName], {BackgroundColor3 = targetColor, TextColor3 = targetTextColor}, 0.2)
        end
    end)
    
    return page
end

local aimbotPage = createTab("Aimbot", 1)
local espPage = createTab("ESP", 2)
local miscPage = createTab("Misc", 3)

-- Set first tab active
pages["Aimbot"].Visible = true
buttons["Aimbot"].BackgroundColor3 = Color3.fromRGB(45, 45, 55)
buttons["Aimbot"].TextColor3 = Color3.fromRGB(255, 255, 255)

---------------------------------------------------------
-- UI ELEMENTS (Toggles & Sliders)
---------------------------------------------------------
local function createToggle(parentPage, text, configCategory, configKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 40)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.Parent = parentPage
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.7, 0, 1, 0)
    title.Position = UDim2.new(0.05, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = text
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 24)
    toggleBtn.Position = UDim2.new(1, -60, 0.5, -12)
    
    local isOn = Config[configCategory][configKey]
    toggleBtn.BackgroundColor3 = isOn and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
    toggleBtn.Text = isOn and "ON" or "OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 12
    toggleBtn.Parent = frame
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 4)

    toggleBtn.MouseButton1Click:Connect(function()
        isOn = not isOn
        Config[configCategory][configKey] = isOn
        local targetColor = isOn and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
        tweenObj(toggleBtn, {BackgroundColor3 = targetColor}, 0.2)
        toggleBtn.Text = isOn and "ON" or "OFF"
    end)
end

local function createSlider(parentPage, text, configCategory, configKey, min, max)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 55)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.Parent = parentPage
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.7, 0, 0, 25)
    title.Position = UDim2.new(0.05, 0, 0, 5)
    title.BackgroundTransparency = 1
    title.Text = text .. ": " .. tostring(Config[configCategory][configKey])
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(0.9, 0, 0, 6)
    sliderBg.Position = UDim2.new(0.05, 0, 0, 35)
    sliderBg.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    sliderBg.Parent = frame
    Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)

    local sliderFill = Instance.new("Frame")
    local fillPct = (Config[configCategory][configKey] - min) / (max - min)
    sliderFill.Size = UDim2.new(fillPct, 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    sliderFill.Parent = sliderBg
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 0)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderBg

    local dragging = false
    sliderBtn.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation().X
            local sliderPos = sliderBg.AbsolutePosition.X
            local sliderSize = sliderBg.AbsoluteSize.X
            local pct = math.clamp((mousePos - sliderPos) / sliderSize, 0, 1)
            
            local val = math.floor(min + ((max - min) * pct))
            Config[configCategory][configKey] = val
            title.Text = text .. ": " .. tostring(val)
            tweenObj(sliderFill, {Size = UDim2.new(pct, 0, 1, 0)}, 0.05)
        end
    end)
end

-- Populate Aimbot Tab
createToggle(aimbotPage, "Enable Aimbot", "Aimbot", "Enabled")
createToggle(aimbotPage, "Team Check (Green/Red)", "Aimbot", "TeamCheck")
createToggle(aimbotPage, "Show FOV Circle", "Aimbot", "ShowFOV")
createSlider(aimbotPage, "FOV Radius", "Aimbot", "FOVRadius", 10, 500)
createSlider(aimbotPage, "Pull/Smoothing (Lower=Faster)", "Aimbot", "Smoothness", 1, 20)

-- Populate ESP Tab
createToggle(espPage, "Enable ESP", "ESP", "Enabled")
createToggle(espPage, "Team Check", "ESP", "TeamCheck")
createToggle(espPage, "Box ESP", "ESP", "Boxes")
createToggle(espPage, "Snaplines", "ESP", "Tracers")
createToggle(espPage, "Name ESP", "ESP", "Names")
createToggle(espPage, "Rainbow ESP", "ESP", "Rainbow")

-- Populate Misc Tab
createToggle(miscPage, "Noclip", "Misc", "Noclip")
createSlider(miscPage, "WalkSpeed", "Misc", "WalkSpeed", 16, 250)
createSlider(miscPage, "JumpPower", "Misc", "JumpPower", 50, 500)
createToggle(miscPage, "Spinbot", "Misc", "Spinbot")
createToggle(miscPage, "Hitbox Expander", "Misc", "HitboxExpander")

---------------------------------------------------------
-- MENU OPEN/CLOSE ANIMATION
---------------------------------------------------------
local isMenuOpen = true
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        isMenuOpen = not isMenuOpen
        if isMenuOpen then
            mainFrame.Visible = true
            tweenObj(mainFrame, {Size = UDim2.new(0, 500, 0, 350)}, 0.3)
        else
            local t = tweenObj(mainFrame, {Size = UDim2.new(0, 500, 0, 0)}, 0.3)
            t.Completed:Connect(function()
                if not isMenuOpen then mainFrame.Visible = false end
            end)
        end
    end
end)

---------------------------------------------------------
-- DRAWING API SIMULATION / IMPLEMENTATION
---------------------------------------------------------
-- We safely wrap Drawing logic in case the executor lacks it
local FovCircle = (Drawing and Drawing.new("Circle")) or nil
if FovCircle then
    FovCircle.Color = Color3.fromRGB(255, 255, 255)
    FovCircle.Thickness = 1
    FovCircle.Filled = false
    FovCircle.Transparency = 1
end

local ESP_Objects = {}

local function createESP(player)
    if not Drawing then return end
    ESP_Objects[player] = {
        Box = Drawing.new("Square"),
        Tracer = Drawing.new("Line"),
        Name = Drawing.new("Text")
    }
    ESP_Objects[player].Box.Thickness = 1
    ESP_Objects[player].Box.Filled = false
    ESP_Objects[player].Tracer.Thickness = 1
    ESP_Objects[player].Name.Size = 16
    ESP_Objects[player].Name.Center = true
end

for _, v in pairs(Players:GetPlayers()) do
    if v ~= LocalPlayer then createESP(v) end
end
Players.PlayerAdded:Connect(function(player)
    createESP(player)
end)
Players.PlayerRemoving:Connect(function(player)
    if ESP_Objects[player] then
        for _, drawObj in pairs(ESP_Objects[player]) do
            drawObj:Remove()
        end
        ESP_Objects[player] = nil
    end
end)

local function getEntityColor(player)
    if Config.ESP.Rainbow then
        local hue = tick() % 5 / 5
        return Color3.fromHSV(hue, 1, 1)
    end
    if Config.Aimbot.TeamCheck and player.Team then
        if LocalPlayer.Team == player.Team then
            return Color3.fromRGB(50, 255, 50) -- Allies Green
        else
            return Color3.fromRGB(255, 50, 50) -- Enemies Red
        end
    end
    return Color3.fromRGB(255, 255, 255)
end

---------------------------------------------------------
-- CORE LOGIC LOOP (Aimbot, ESP, Misc)
---------------------------------------------------------
local function getClosestPlayer()
    local target = nil
    local shortestDistance = Config.Aimbot.FOVRadius

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild(Config.Aimbot.TargetPart) and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            -- Team Check
            if Config.Aimbot.TeamCheck and v.Team == LocalPlayer.Team then continue end

            local pos, onScreen = Camera:WorldToViewportPoint(v.Character[Config.Aimbot.TargetPart].Position)
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude

                if distance < shortestDistance then
                    target = v
                    shortestDistance = distance
                end
            end
        end
    end
    return target
end

RunService.RenderStepped:Connect(function()
    -- Update FOV
    if FovCircle then
        FovCircle.Position = UserInputService:GetMouseLocation()
        FovCircle.Radius = Config.Aimbot.FOVRadius
        FovCircle.Visible = Config.Aimbot.ShowFOV
        if Config.ESP.Rainbow then
            FovCircle.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
        else
            FovCircle.Color = Color3.fromRGB(255, 255, 255)
        end
    end

    -- AIMBOT LOGIC
    if Config.Aimbot.Enabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestPlayer()
        if target and target.Character then
            local targetPos = target.Character[Config.Aimbot.TargetPart].Position
            local cameraPos = Camera.CFrame.Position
            -- Calculate pull smoothing
            local newCFrame = CFrame.new(cameraPos, targetPos)
            -- Apply "Pull" (Lerping CFrame based on Smoothness slider)
            -- If Smoothness is 1, it instantly snaps. If 20, it's very slow.
            local smoothFactor = math.clamp(1 / Config.Aimbot.Smoothness, 0.05, 1)
            Camera.CFrame = Camera.CFrame:Lerp(newCFrame, smoothFactor)
        end
    end

    -- ESP LOGIC
    for player, esp in pairs(ESP_Objects) do
        local show = false
        if Config.ESP.Enabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.Humanoid.Health > 0 then
            if not (Config.ESP.TeamCheck and player.Team == LocalPlayer.Team) then
                local hrp = player.Character.HumanoidRootPart
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                
                if onScreen then
                    show = true
                    local color = getEntityColor(player)
                    
                    -- Boxes
                    if Config.ESP.Boxes then
                        local size = Vector2.new(2000 / pos.Z, 3000 / pos.Z)
                        esp.Box.Size = size
                        esp.Box.Position = Vector2.new(pos.X - size.X / 2, pos.Y - size.Y / 2)
                        esp.Box.Color = color
                        esp.Box.Visible = true
                    else
                        esp.Box.Visible = false
                    end

                    -- Tracers
                    if Config.ESP.Tracers then
                        esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        esp.Tracer.To = Vector2.new(pos.X, pos.Y)
                        esp.Tracer.Color = color
                        esp.Tracer.Visible = true
                    else
                        esp.Tracer.Visible = false
                    end

                    -- Names
                    if Config.ESP.Names then
                        esp.Name.Text = player.Name .. " [" .. math.floor(player.Character.Humanoid.Health) .. " HP]"
                        esp.Name.Position = Vector2.new(pos.X, pos.Y - (1500 / pos.Z) - 20)
                        esp.Name.Color = color
                        esp.Name.Visible = true
                    else
                        esp.Name.Visible = false
                    end
                end
            end
        end

        if not show then
            esp.Box.Visible = false
            esp.Tracer.Visible = false
            esp.Name.Visible = false
        end
    end

    -- MISC LOGIC (WalkSpeed, JumpPower, Spinbot)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hum = LocalPlayer.Character.Humanoid
        hum.WalkSpeed = Config.Misc.WalkSpeed
        hum.JumpPower = Config.Misc.JumpPower
        
        if Config.Misc.Spinbot and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(50), 0)
        end
    end

    -- Hitbox Expander (Interesting Feature)
    if Config.Misc.HitboxExpander then
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                if not (Config.Aimbot.TeamCheck and v.Team == LocalPlayer.Team) then
                    v.Character.HumanoidRootPart.Size = Vector3.new(10, 10, 10)
                    v.Character.HumanoidRootPart.Transparency = 0.5
                    v.Character.HumanoidRootPart.BrickColor = BrickColor.new("Bright blue")
                    v.Character.HumanoidRootPart.CanCollide = false
                end
            end
        end
    end
end)

-- Noclip Logic
RunService.Stepped:Connect(function()
    if Config.Misc.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)