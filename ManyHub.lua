-- Lua | ManyHub.lua | Roblox BloxStrike | custom ScreenGui UI
-- executor: CoreGui write + mouse1click

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local LocalPlayer      = Players.LocalPlayer

local ACCENT   = Color3.fromRGB(120, 80, 255)
local ACCENT2  = Color3.fromRGB(200, 90, 255)
local BG       = Color3.fromRGB(18, 18, 22)
local PANEL    = Color3.fromRGB(26, 26, 32)
local STROKE   = Color3.fromRGB(45, 45, 55)
local TEXT     = Color3.fromRGB(235, 235, 245)
local TEXT_DIM = Color3.fromRGB(150, 150, 165)
local FONT     = Enum.Font.GothamMedium
local FONT_BOLD= Enum.Font.GothamBold

local State = {
    Bhop         = false,
    Aimbot       = false,
    AimbotKey    = Enum.UserInputType.MouseButton2,
    AimbotFOV    = 140,
    ESP          = false,
    ThirdPerson  = false,
    AutoShoot    = false,
    AntiAim      = false,
}

local function getHum()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(r, p)  return make("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function stroke(c, t, p) return make("UIStroke", {Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p) end
local function gradient(p, c1, c2, r)
    return make("UIGradient", {Color = ColorSequence.new(c1, c2), Rotation = r or 0}, p)
end

-- ==== GUI ROOT (УМЕНЬШЕНО И СВЕРХУ) ====
local parentGui = (gethui and gethui()) or CoreGui
local gui = make("ScreenGui", {
    Name = "ManyHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 280, 0, 250),
    Position = UDim2.new(0.5, -140, 0.05, 0),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(10, main)
stroke(STROKE, 1, main)

local topBar = make("Frame", {Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = ACCENT, BorderSizePixel = 0}, main)
gradient(topBar, ACCENT, ACCENT2, 0)

local header = make("Frame", {Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 0, 3), BackgroundColor3 = PANEL, BorderSizePixel = 0}, main)

make("Frame", {Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0, 10, 0.5, -3), BackgroundColor3 = ACCENT2, BorderSizePixel = 0}, header)
make("TextLabel", {
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.new(0, 22, 0, 0),
    BackgroundTransparency = 1, Text = "ManyHub • BloxStrike", Font = FONT_BOLD, TextSize = 12,
    TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local closeBtn = make("TextButton", {
    Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -28, 0.5, -12),
    BackgroundColor3 = PANEL, Text = "✕", Font = FONT_BOLD, TextSize = 12,
    TextColor3 = TEXT_DIM, AutoButtonColor = false, BorderSizePixel = 0,
}, header)
corner(4, closeBtn)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag
local dragging, dragStart, startPos
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = i.Position; startPos = main.Position end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

local content = make("Frame", {Size = UDim2.new(1, -12, 1, -45), Position = UDim2.new(0, 6, 0, 38), BackgroundTransparency = 1}, main)
local scroll = make("ScrollingFrame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 500)}, content)

local function section(parent, title, y)
    local f = make("Frame", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, y), BackgroundColor3 = PANEL, BorderSizePixel = 0}, parent)
    corner(6, f)
    make("TextLabel", {Size = UDim2.new(1, -10, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = title, Font = FONT_BOLD, TextSize = 10, TextColor3 = TEXT_DIM, TextXAlignment = Enum.TextXAlignment.Left}, f)
end

local function toggle(parent, y, labelText, initial, onChanged)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, y), BackgroundColor3 = PANEL, BorderSizePixel = 0}, parent)
    corner(6, row)
    make("TextLabel", {Size = UDim2.new(1, -45, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = labelText, Font = FONT, TextSize = 11, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left}, row)
    local track = make("Frame", {Size = UDim2.new(0, 28, 0, 14), Position = UDim2.new(1, -34, 0.5, -7), BackgroundColor3 = Color3.fromRGB(45, 45, 55), BorderSizePixel = 0}, row)
    corner(7, track)
    local knob = make("Frame", {Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 2, 0.5, -5), BackgroundColor3 = TEXT, BorderSizePixel = 0}, track)
    corner(5, knob)
    local active = initial or false
    local function render(anim)
        local info = TweenInfo.new(anim and 0.15 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(track, info, {BackgroundColor3 = active and ACCENT or Color3.fromRGB(45,45,55)}):Play()
        TweenService:Create(knob, info, {Position = active and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)}):Play()
    end
    render(false)
    make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""}, row).MouseButton1Click:Connect(function()
        active = not active; render(true)
        if onChanged then onChanged(active) end
    end)
end

local function slider(parent, y, labelText, minV, maxV, init, onChanged)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 36), Position = UDim2.new(0, 0, 0, y), BackgroundColor3 = PANEL, BorderSizePixel = 0}, parent)
    corner(6, row)
    make("TextLabel", {Size = UDim2.new(0.6, 0, 0, 16), Position = UDim2.new(0, 8, 0, 2), BackgroundTransparency = 1, Text = labelText, Font = FONT, TextSize = 10, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left}, row)
    local valLabel = make("TextLabel", {Size = UDim2.new(0.4, -8, 0, 16), Position = UDim2.new(0.6, 0, 0, 2), BackgroundTransparency = 1, Text = string.format("%d", init), Font = FONT_BOLD, TextSize = 10, TextColor3 = ACCENT2, TextXAlignment = Enum.TextXAlignment.Right}, row)
    local bar = make("Frame", {Size = UDim2.new(1, -16, 0, 4), Position = UDim2.new(0, 8, 0, 24), BackgroundColor3 = Color3.fromRGB(45, 45, 55), BorderSizePixel = 0}, row)
    corner(2, bar)
    local fill = make("Frame", {Size = UDim2.new((init - minV) / (maxV - minV), 0, 1, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0}, bar)
    corner(2, fill)
    local knob = make("Frame", {Size = UDim2.new(0, 8, 0, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0), BackgroundColor3 = TEXT, BorderSizePixel = 0, ZIndex = 2}, bar)
    corner(4, knob)
    local sliding = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = minV + rel * (maxV - minV)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valLabel.Text = string.format("%d", v)
        if onChanged then onChanged(v) end
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; setFromX(i.Position.X) end end)
    UserInputService.InputChanged:Connect(function(i) if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then setFromX(i.Position.X) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end end)
end

-- ==== ЛОГИКА ====
local Camera = workspace.CurrentCamera

-- 1. Aim (Снап без сглаживания)
local AimConn
local function getClosestTarget()
    local closest, shortest = nil, State.AimbotFOV
    local mousePos = UserInputService:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer or p.Team == LocalPlayer.Team then continue end
        local char = p.Character; if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = char:FindFirstChild("Head")
        if not hum or not head or hum.Health <= 0 then continue end
        local screen, onScreen = Camera:WorldToViewportPoint(head.Position)
        if not onScreen then continue end
        local d = (Vector2.new(screen.X, screen.Y) - mousePos).Magnitude
        if d < shortest then shortest = d; closest = head end
    end
    return closest
end
local function startAim()
    if AimConn then return end
    AimConn = RunService.RenderStepped:Connect(function()
        if not State.Aimbot then return end
        if not UserInputService:IsMouseButtonPressed(State.AimbotKey) then return end
        local t = getClosestTarget(); if not t then return end
        -- Мгновенный снап
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Position)
    end)
end
local function stopAim() if AimConn then AimConn:Disconnect(); AimConn = nil end end

-- 2. Bhop (принудительный прыжок)
local BhopConn
local function startBhop()
    if BhopConn then return end
    BhopConn = RunService.Heartbeat:Connect(function()
        if not State.Bhop then return end
        local hum = getHum()
        if hum and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            if hum:GetState() == Enum.HumanoidStateType.Landed or hum:GetState() == Enum.HumanoidStateType.Running then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
end
local function stopBhop() if BhopConn then BhopConn:Disconnect(); BhopConn = nil end end

-- 3. ESP (на врагов красный)
local ESPCache = {}
local function createESP(player)
    if player == LocalPlayer or ESPCache[player] then return end
    local char = player.Character; if not char then return end
    local isEnemy = (player.Team ~= LocalPlayer.Team)
    local color = isEnemy and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)

    local hl = Instance.new("Highlight")
    hl.Adornee = char
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char

    local head = char:FindFirstChild("Head")
    local bg
    if head then
        bg = Instance.new("BillboardGui")
        bg.Adornee = head
        bg.Size = UDim2.new(0, 100, 0, 20)
        bg.StudsOffset = Vector3.new(0, 2, 0)
        bg.AlwaysOnTop = true
        bg.Parent = char
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = player.Name
        label.Font = FONT_BOLD; label.TextSize = 10
        label.TextColor3 = color; label.TextStrokeTransparency = 0.3
        label.Parent = bg
    end
    ESPCache[player] = {hl = hl, bg = bg}
end
local function removeESP(player)
    local d = ESPCache[player]; if not d then return end
    if d.hl then d.hl:Destroy() end
    if d.bg then d.bg:Destroy() end
    ESPCache[player] = nil
end
local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if State.ESP then createESP(p) else removeESP(p) end
    end
end

-- 4. Third person (фикс)
local OldCamType, OldCamSubj = Camera.CameraType, Camera.CameraSubject
local function enableTP()
    if State.ThirdPerson then return end
    State.ThirdPerson = true
    LocalPlayer.CameraMaxZoomDistance = 20
    LocalPlayer.CameraMinZoomDistance = 0.5
    Camera.CameraType = Enum.CameraType.Custom
    local hum = getHum(); if hum then Camera.CameraSubject = hum end
    Camera.CFrame = Camera.CFrame * CFrame.new(0, 0, 10)
end
local function disableTP()
    State.ThirdPerson = false
    LocalPlayer.CameraMaxZoomDistance = 12
    LocalPlayer.CameraMinZoomDistance = 0.5
    Camera.CameraType = OldCamType
    Camera.CameraSubject = OldCamSubj
end

-- 5. Triggerbot
local TriggerConn, lastShot = nil, 0
local function startTrigger()
    if TriggerConn then return end
    TriggerConn = RunService.RenderStepped:Connect(function()
        if not State.AutoShoot then return end
        local now = tick(); if now - lastShot < 0.08 then return end
        local cam = workspace.CurrentCamera
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer or p.Team == LocalPlayer.Team then continue end
            local char = p.Character; if not char then continue end
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then continue end
            local screen, onScreen = cam:WorldToViewportPoint(root.Position)
            if not onScreen then continue end
            local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
            if d <= State.AimbotFOV then
                lastShot = now; pcall(mouse1click); break
            end
        end
    end)
end
local function stopTrigger() if TriggerConn then TriggerConn:Disconnect(); TriggerConn = nil end end

-- 6. Anti-aim
local AntiConn
local function startAnti()
    if AntiConn then return end
    AntiConn = RunService.Heartbeat:Connect(function()
        if not State.AntiAim then return end
        local char = LocalPlayer.Character; if not char then return end
        local neck = char:FindFirstChild("Neck", true); local waist = char:FindFirstChild("Waist", true)
        if neck then neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(45), 0, 0) end
        if waist then waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(-25), 0, 0) end
    end)
end
local function stopAnti()
    if AntiConn then AntiConn:Disconnect(); AntiConn = nil end
    local char = LocalPlayer.Character
    if char then
        local neck = char:FindFirstChild("Neck", true); local waist = char:FindFirstChild("Waist", true)
        if neck then neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(-90), math.rad(180), 0) end
        if waist then waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(-90), 0, 0) end
    end
end

-- ==== WIRING ====
section(scroll, "COMBAT", 0)
toggle(scroll, 28, "Snap Aimbot", State.Aimbot, function(v) State.Aimbot = v; if v then startAim() else stopAim() end end)
toggle(scroll, 60, "Triggerbot", State.AutoShoot, function(v) State.AutoShoot = v; if v then startTrigger() else stopTrigger() end end)
toggle(scroll, 92, "Anti-Aim", State.AntiAim, function(v) State.AntiAim = v; if v then startAnti() else stopAnti() end end)
slider(scroll, 124, "Aim FOV", 20, 400, State.AimbotFOV, function(v) State.AimbotFOV = v end)

section(scroll, "MOVEMENT", 168)
toggle(scroll, 196, "Bhop (Space)", State.Bhop, function(v) State.Bhop = v; if v then startBhop() else stopBhop() end end)
toggle(scroll, 228, "Third Person", State.ThirdPerson, function(v) if v then enableTP() else disableTP() end end)

section(scroll, "VISUAL", 264)
toggle(scroll, 292, "ESP (Enemies Red)", State.ESP, function(v) State.ESP = v; refreshESP() end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function() task.wait(0.5); if State.ESP then createESP(p) end end)
end)
Players.PlayerRemoving:Connect(removeESP)
