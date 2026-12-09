-- Lua | ManyHub.lua | Roblox BloxStrike | custom ScreenGui UI
-- load: loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/ManyHub.lua"))()
-- executor: CoreGui write + mouse1click + gethui (опционально)

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local LocalPlayer      = Players.LocalPlayer

local SCRIPT_NAME    = "ManyHub"
local SCRIPT_VERSION = "1.0.0"

-- ==== CONFIG ====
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

-- ==== HELPERS ====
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

-- ==== GUI ROOT ====
local parentGui = (gethui and gethui()) or CoreGui
local gui = make("ScreenGui", {
    Name = SCRIPT_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 520, 0, 380),
    Position = UDim2.new(0.5, -260, 0.5, -190),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(12, main)
stroke(STROKE, 1, main)

local topBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 4),
    BackgroundColor3 = ACCENT,
    BorderSizePixel = 0,
}, main)
gradient(topBar, ACCENT, ACCENT2, 0)

-- header
local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 44),
    Position = UDim2.new(0, 0, 0, 4),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
}, main)

make("Frame", {
    Size = UDim2.new(0, 8, 0, 8),
    Position = UDim2.new(0, 16, 0.5, -4),
    BackgroundColor3 = ACCENT2,
    BorderSizePixel = 0,
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -140, 1, 0),
    Position = UDim2.new(0, 30, 0, 0),
    BackgroundTransparency = 1,
    Text = "ManyHub  •  BloxStrike",
    Font = FONT_BOLD,
    TextSize = 17,
    TextColor3 = TEXT,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local minimize = make("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -80, 0.5, -16),
    BackgroundColor3 = PANEL, Text = "—", Font = FONT_BOLD, TextSize = 18,
    TextColor3 = TEXT_DIM, AutoButtonColor = false, BorderSizePixel = 0,
}, header)
corner(6, minimize)

local closeBtn = make("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -42, 0.5, -16),
    BackgroundColor3 = PANEL, Text = "✕", Font = FONT_BOLD, TextSize = 16,
    TextColor3 = TEXT_DIM, AutoButtonColor = false, BorderSizePixel = 0,
}, header)
corner(6, closeBtn)

minimize.MouseEnter:Connect(function() TweenService:Create(minimize, TweenInfo.new(0.15), {TextColor3 = TEXT}):Play() end)
minimize.MouseLeave:Connect(function() TweenService:Create(minimize, TweenInfo.new(0.15), {TextColor3 = TEXT_DIM}):Play() end)
closeBtn.MouseEnter:Connect(function() TweenService:Create(closeBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255, 90, 90)}):Play() end)
closeBtn.MouseLeave:Connect(function() TweenService:Create(closeBtn, TweenInfo.new(0.15), {TextColor3 = TEXT_DIM}):Play() end)

local dragging, dragStart, startPos
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = i.Position; startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local content
local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    TweenService:Create(content, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Visible = not minimized}):Play()
    TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = minimized and UDim2.new(0, 520, 0, 48) or UDim2.new(0, 520, 0, 380)
    }):Play()
end)

content = make("Frame", {
    Size = UDim2.new(1, -16, 1, -64),
    Position = UDim2.new(0, 8, 0, 56),
    BackgroundTransparency = 1,
}, main)

local left  = make("Frame", {Size = UDim2.new(0.5, -6, 1, 0), BackgroundTransparency = 1}, content)
local right = make("Frame", {Size = UDim2.new(0.5, -6, 1, 0), Position = UDim2.new(0.5, 6, 0, 0), BackgroundTransparency = 1}, content)

local function section(parent, title, y)
    local f = make("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = PANEL, BorderSizePixel = 0,
    }, parent)
    corner(8, f)
    make("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = title, Font = FONT_BOLD, TextSize = 13,
        TextColor3 = TEXT_DIM, TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    return f
end

local function toggle(parent, y, labelText, initial, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 44), Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = PANEL, BorderSizePixel = 0,
    }, parent)
    corner(8, row)
    make("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = labelText, Font = FONT, TextSize = 14,
        TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local track = make("Frame", {
        Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -52, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55), BorderSizePixel = 0,
    }, row)
    corner(10, track)
    local knob = make("Frame", {
        Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = TEXT, BorderSizePixel = 0,
    }, track)
    corner(8, knob)
    local active = initial or false
    local function render(anim)
        local info = TweenInfo.new(anim and 0.18 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(track, info, {BackgroundColor3 = active and ACCENT or Color3.fromRGB(45,45,55)}):Play()
        TweenService:Create(knob, info, {Position = active and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
    end
    render(false)
    make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = ""}, row).MouseButton1Click:Connect(function()
        active = not active; render(true)
        if onChanged then onChanged(active) end
    end)
end

local function slider(parent, y, labelText, minV, maxV, init, onChanged)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 56), Position = UDim2.new(0, 0, 0, y),
        BackgroundColor3 = PANEL, BorderSizePixel = 0,
    }, parent)
    corner(8, row)
    make("TextLabel", {
        Size = UDim2.new(0.6, 0, 0, 24), Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1, Text = labelText, Font = FONT, TextSize = 13,
        TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local valLabel = make("TextLabel", {
        Size = UDim2.new(0.4, -12, 0, 24), Position = UDim2.new(0.6, 0, 0, 4),
        BackgroundTransparency = 1, Text = string.format("%d", init), Font = FONT_BOLD,
        TextSize = 13, TextColor3 = ACCENT2, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local bar = make("Frame", {
        Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 0, 38),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55), BorderSizePixel = 0,
    }, row)
    corner(3, bar)
    local fill = make("Frame", {
        Size = UDim2.new((init - minV) / (maxV - minV), 0, 1, 0),
        BackgroundColor3 = ACCENT, BorderSizePixel = 0,
    }, bar)
    corner(3, fill)
    gradient(fill, ACCENT, ACCENT2, 0)
    local knob = make("Frame", {
        Size = UDim2.new(0, 14, 0, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0),
        BackgroundColor3 = TEXT, BorderSizePixel = 0, ZIndex = 2,
    }, bar)
    corner(7, knob)
    local sliding = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = minV + rel * (maxV - minV)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valLabel.Text = string.format("%d", v)
        if onChanged then onChanged(v) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; setFromX(i.Position.X) end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then setFromX(i.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end)
end

-- ==== LOGIC ====
local Camera = workspace.CurrentCamera

-- Bhop: разгон при движении, прыжок по Space
local BhopConn
local function startBhop()
    if BhopConn then return end
    BhopConn = RunService.Heartbeat:Connect(function()
        if not State.Bhop then return end
        local char = LocalPlayer.Character
        local hum = getHum()
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end
        local st = hum:GetState()
        local onGround = (st == Enum.HumanoidStateType.Running
            or st == Enum.HumanoidStateType.RunningNoPhysics
            or st == Enum.HumanoidStateType.Landed)
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) and onGround then hum.Jump = true end
        if not onGround and hum.MoveDirection.Magnitude > 0 then
            local spd = Vector3.new(root.Velocity.X, 0, root.Velocity.Z).Magnitude
            if spd < 22 then root.Velocity = root.Velocity + hum.MoveDirection.Unit * 1.5 end
        end
    end)
end
local function stopBhop() if BhopConn then BhopConn:Disconnect(); BhopConn = nil end end

-- Snap aim
local AimConn
local function getClosestTarget()
    local closest, shortest = nil, State.AimbotFOV
    local mousePos = UserInputService:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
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
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Position)
    end)
end
local function stopAim() if AimConn then AimConn:Disconnect(); AimConn = nil end end

-- ESP
local ESPCache = {}
local function createESP(player)
    if player == LocalPlayer or ESPCache[player] then return end
    local char = player.Character; if not char then return end
    local hl = Instance.new("Highlight")
    hl.Adornee = char
    hl.FillColor = ACCENT
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char
    local head = char:FindFirstChild("Head")
    local bg
    if head then
        bg = Instance.new("BillboardGui")
        bg.Adornee = head
        bg.Size = UDim2.new(0, 200, 0, 40)
        bg.StudsOffset = Vector3.new(0, 2.5, 0)
        bg.AlwaysOnTop = true
        bg.Parent = char
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = player.Name
        label.Font = FONT_BOLD; label.TextSize = 14
        label.TextColor3 = TEXT; label.TextStrokeTransparency = 0.3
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

-- Third person
local OldCamType, OldCamSubj = Camera.CameraType, Camera.CameraSubject
local function enableTP()
    if State.ThirdPerson then return end
    State.ThirdPerson = true
    LocalPlayer.CameraMaxZoomDistance = 25
    LocalPlayer.CameraMinZoomDistance = 0.5
    Camera.CameraType = Enum.CameraType.Custom
    local hum = getHum(); if hum then Camera.CameraSubject = hum end
end
local function disableTP()
    State.ThirdPerson = false
    LocalPlayer.CameraMaxZoomDistance = 12
    LocalPlayer.CameraMinZoomDistance = 0.5
    Camera.CameraType = OldCamType
    Camera.CameraSubject = OldCamSubj
end

-- Triggerbot (auto shoot по видимой цели)
local TriggerConn, lastShot = nil, 0
local AUTO_INTERVAL = 0.08
local function isVisible(targetPart, targetChar)
    local cam = workspace.CurrentCamera; if not cam then return false end
    local origin = cam.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, targetChar, cam}
    return workspace:Raycast(origin, targetPart.Position - origin, params) == nil
end
local function startTrigger()
    if TriggerConn then return end
    TriggerConn = RunService.RenderStepped:Connect(function()
        if not State.AutoShoot then return end
        local now = tick(); if now - lastShot < AUTO_INTERVAL then return end
        local cam = workspace.CurrentCamera
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end
            local char = p.Character; if not char then continue end
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then continue end
            local screen, onScreen = cam:WorldToViewportPoint(root.Position)
            if not onScreen then continue end
            local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
            if d <= State.AimbotFOV and isVisible(root, char) then
                lastShot = now
                pcall(mouse1click)
                break
            end
        end
    end)
end
local function stopTrigger() if TriggerConn then TriggerConn:Disconnect(); TriggerConn = nil end end

-- Anti-aim: наклон назад + взгляд вниз
local AntiConn
local function startAnti()
    if AntiConn then return end
    AntiConn = RunService.Heartbeat:Connect(function()
        if not State.AntiAim then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local neck = char:FindFirstChild("Neck", true)
        local waist = char:FindFirstChild("Waist", true)
        if not root then return end
        if neck then neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(45), 0, 0) end
        if waist then waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(-25), 0, 0) end
        local back = -root.CFrame.LookVector
        root.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(back.X, -1.5, back.Z))
    end)
end
local function stopAnti()
    if AntiConn then AntiConn:Disconnect(); AntiConn = nil end
    local char = LocalPlayer.Character
    if char then
        local neck = char:FindFirstChild("Neck", true)
        local waist = char:FindFirstChild("Waist", true)
        if neck then neck.C0 = CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(-90), math.rad(180), 0) end
        if waist then waist.C0 = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(-90), 0, 0) end
    end
end

-- ==== WIRING ====
section(left, "COMBAT", 0)
toggle(left, 44, "Aimbot (snap)", State.Aimbot, function(v)
    State.Aimbot = v
    if v then startAim() else stopAim() end
end)
toggle(left, 94, "Triggerbot", State.AutoShoot, function(v)
    State.AutoShoot = v
    if v then startTrigger() else stopTrigger() end
end)
toggle(left, 144, "Anti-Aim (lean back)", State.AntiAim, function(v)
    State.AntiAim = v
    if v then startAnti() else stopAnti() end
end)
slider(left, 196, "Aim FOV", 20, 400, State.AimbotFOV, function(v) State.AimbotFOV = v end)

section(right, "MOVEMENT", 0)
toggle(right, 44, "Bhop (hold Space)", State.Bhop, function(v)
    State.Bhop = v
    if v then startBhop() else stopBhop() end
end)
toggle(right, 94, "Third Person", State.ThirdPerson, function(v)
    if v then enableTP() else disableTP() end
end)

section(right, "VISUAL", 152)
toggle(right, 196, "Player ESP", State.ESP, function(v)
    State.ESP = v; refreshESP()
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if State.ESP then createESP(p) end
    end)
end)
Players.PlayerRemoving:Connect(removeESP)

-- intro animation
main.Size = UDim2.new(0, 0, 0, 0)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 520, 0, 380),
    Position = UDim2.new(0.5, -260, 0.5, -190),
}):Play()

print(("[%s] loaded v%s"):format(SCRIPT_NAME, SCRIPT_VERSION))
