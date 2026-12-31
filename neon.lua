--==================================================================
--  NEON Aimbot Suite | FIXED EDITION (Delta Compatible)
--==================================================================

print("[NEON] بدء التحميل...")

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local VIM              = game:GetService("VirtualInputManager")

local LP     = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Theme = {
    Base=Color3.fromRGB(13,5,32), Panel=Color3.fromRGB(26,11,46),
    PanelLite=Color3.fromRGB(40,20,65), Accent1=Color3.fromRGB(168,85,247),
    Accent2=Color3.fromRGB(236,72,153), Text=Color3.fromRGB(233,213,255),
    TextDim=Color3.fromRGB(150,120,180), Success=Color3.fromRGB(80,255,180),
}

local Config = {
    AimbotEnabled=false, AimKey=Enum.KeyCode.E, AimPart="Head",
    FOV=120, Smoothness=0.30, MaxDistance=500,
    TeamCheck=true, WallCheck=false, AutoShoot=false, ShowFOV=true,
    HitboxEnabled=false, HitboxSize=3,
    AntiFlingEnabled=true, AntiFlingStrength=200,
    ESPEnabled=false, ESPTeamCheck=true, ESPDistance=1000,
    MenuKey=Enum.KeyCode.RightShift,
}

local function getGui()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok2, cg = pcall(function()
        local t = Instance.new("Folder"); t.Parent = CoreGui; t:Destroy()
        return CoreGui
    end)
    if ok2 and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local guiParent = getGui()
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NeonAimbot"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent
print("[NEON] تم إنشاء الحاوية: " .. tostring(guiParent and guiParent.Name))

local UI = {}
function UI.new(class, props)
    local i = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then i[k] = v end
    end
    if props.Parent then i.Parent = props.Parent end
    return i
end

function UI.gradient(parent, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, c1 or Theme.Accent1),
        ColorSequenceKeypoint.new(1, c2 or Theme.Accent2)
    }
    g.Rotation = rot or 0
    g.Parent = parent
    return g
end

function UI.Toggle(parent, name, default, cb)
    local row = UI.new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundTransparency=1})
    UI.new("TextLabel", {Parent=row, Size=UDim2.new(1,-55,1,0), BackgroundTransparency=1,
        Text=name, TextColor3=Theme.Text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=14})
    local sw = UI.new("Frame", {Parent=row, Size=UDim2.new(0,48,0,24),
        Position=UDim2.new(1,-48,0.5,-12), BackgroundColor3=Theme.PanelLite, BorderSizePixel=0})
    UI.new("UICorner", {Parent=sw, CornerRadius=UDim.new(1,0)})
    local knob = UI.new("Frame", {Parent=sw, Size=UDim2.new(0,18,0,18),
        Position=UDim2.new(0,3,0.5,-9), BackgroundColor3=Color3.fromRGB(200,200,220), BorderSizePixel=0})
    UI.new("UICorner", {Parent=knob, CornerRadius=UDim.new(1,0)})
    local state = default
    local function refresh()
        TweenService:Create(sw, TweenInfo.new(0.18), {BackgroundColor3=state and Theme.Accent1 or Theme.PanelLite}):Play()
        TweenService:Create(knob, TweenInfo.new(0.18),
            {Position = state and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)}):Play()
        if cb then cb(state) end
    end
    refresh()
    local btn = UI.new("TextButton", {Parent=row, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function() state=not state; refresh() end)
    return {Get=function() return state end, Set=function(v) state=v; refresh() end}
end

function UI.Slider(parent, name, min, max, default, cb)
    local box = UI.new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,56), BackgroundTransparency=1})
    UI.new("TextLabel", {Parent=box, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
        Text=name, TextColor3=Theme.Text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=14})
    local valLabel = UI.new("TextLabel", {Parent=box, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
        Text=tostring(default), TextColor3=Theme.Accent2,
        TextXAlignment=Enum.TextXAlignment.Right, Font=Enum.Font.GothamBold, TextSize=13})
    local track = UI.new("Frame", {Parent=box, Size=UDim2.new(1,0,0,8),
        Position=UDim2.new(0,0,0,36), BackgroundColor3=Theme.PanelLite, BorderSizePixel=0})
    UI.new("UICorner", {Parent=track, CornerRadius=UDim.new(1,0)})
    local fill = UI.new("Frame", {Parent=track, Size=UDim2.new((default-min)/(max-min),0,1,0),
        BackgroundColor3=Theme.Accent1, BorderSizePixel=0})
    UI.new("UICorner", {Parent=fill, CornerRadius=UDim.new(1,0)})
    UI.gradient(fill, Theme.Accent1, Theme.Accent2)
    local dot = UI.new("Frame", {Parent=track, Size=UDim2.new(0,16,0,16),
        Position=UDim2.new((default-min)/(max-min),-8,0.5,-8),
        BackgroundColor3=Color3.fromRGB(255,255,255), BorderSizePixel=0, ZIndex=2})
    UI.new("UICorner", {Parent=dot, CornerRadius=UDim.new(1,0)})
    local state = default
    local drag = false
    local function upd(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        state = math.floor((min + (max-min)*rel) * 100) / 100
        fill.Size = UDim2.new(rel, 0, 1, 0)
        dot.Position = UDim2.new(rel, -8, 0.5, -8)
        valLabel.Text = tostring(state)
        if cb then cb(state) end
    end
    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag=true; upd(inp.Position.X)
        end
    end)
    track.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag=false end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then upd(inp.Position.X) end
    end)
    return {Get=function() return state end, Set=function(v)
        state=v; fill.Size=UDim2.new((v-min)/(max-min),0,1,0); valLabel.Text=tostring(v)
    end}
end

function UI.Dropdown(parent, name, options, default, cb)
    local row = UI.new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundTransparency=1})
    UI.new("TextLabel", {Parent=row, Size=UDim2.new(0.5,0,1,0), BackgroundTransparency=1,
        Text=name, TextColor3=Theme.Text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=14})
    local btn = UI.new("TextButton", {Parent=row, Size=UDim2.new(0.48,0,1,0),
        Position=UDim2.new(0.52,0,0,0), BackgroundColor3=Theme.PanelLite,
        Text="  "..default, TextColor3=Theme.Text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=13, BorderSizePixel=0})
    UI.new("UICorner", {Parent=btn, CornerRadius=UDim.new(0,6)})
    local state, list, open = default, nil, false
    btn.MouseButton1Click:Connect(function()
        open = not open
        if open then
            list = UI.new("Frame", {Parent=row, Size=UDim2.new(0.48,0,0,#options*28),
                Position=UDim2.new(0.52,0,0,38), BackgroundColor3=Theme.Panel,
                BorderSizePixel=0, ZIndex=10})
            UI.new("UICorner", {Parent=list, CornerRadius=UDim.new(0,6)})
            UI.new("UIStroke", {Parent=list, Color=Theme.Accent1, Thickness=1, Transparency=0.5})
            for i, opt in ipairs(options) do
                local ob = UI.new("TextButton", {Parent=list,
                    Size=UDim2.new(1,0,0,28), Position=UDim2.new(0,0,0,(i-1)*28),
                    BackgroundTransparency=1, Text="  "..opt, TextColor3=Theme.Text,
                    TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.Gotham,
                    TextSize=13, ZIndex=11})
                ob.MouseButton1Click:Connect(function()
                    state=opt; btn.Text="  "..opt; open=false; list:Destroy()
                    if cb then cb(state) end
                end)
            end
        else
            if list then list:Destroy() end
        end
    end)
    return {Get=function() return state end, Set=function(v) state=v; btn.Text="  "..v end}
end

function UI.Keybind(parent, name, default, cb)
    local row = UI.new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundTransparency=1})
    UI.new("TextLabel", {Parent=row, Size=UDim2.new(0.5,0,1,0), BackgroundTransparency=1,
        Text=name, TextColor3=Theme.Text, TextXAlignment=Enum.TextXAlignment.Left,
        Font=Enum.Font.Gotham, TextSize=14})
    local btn = UI.new("TextButton", {Parent=row, Size=UDim2.new(0.48,0,1,0),
        Position=UDim2.new(0.52,0,0,0), BackgroundColor3=Theme.PanelLite,
        Text=default.Name, TextColor3=Theme.Text, Font=Enum.Font.GothamBold,
        TextSize=13, BorderSizePixel=0})
    UI.new("UICorner", {Parent=btn, CornerRadius=UDim.new(0,6)})
    local state, listening = default, false
    btn.MouseButton1Click:Connect(function() listening=true; btn.Text="..." end)
    UserInputService.InputBegan:Connect(function(inp)
        if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
            state = inp.KeyCode; btn.Text = inp.KeyCode.Name; listening = false
            if cb then cb(state) end
        end
    end)
    return {Get=function() return state end, Set=function(v) state=v; btn.Text=v.Name end}
end

local floatingBtn = UI.new("TextButton", {Parent=ScreenGui,
    Size=UDim2.new(0,50,0,50), Position=UDim2.new(0,20,0,120),
    BackgroundColor3=Theme.Accent1, Text="⚡",
    TextColor3=Color3.fromRGB(255,255,255), Font=Enum.Font.GothamBold,
    TextSize=22, BorderSizePixel=0, ZIndex=100})
UI.new("UICorner", {Parent=floatingBtn, CornerRadius=UDim.new(1,0)})
UI.new("UIStroke", {Parent=floatingBtn, Color=Theme.Accent2, Thickness=2})
print("[NEON] تم إنشاء الزر العائم")

local main = UI.new("Frame", {Parent=ScreenGui, Size=UDim2.new(0,520,0,450),
    Position=UDim2.new(0.5,-260,0.5,-225), BackgroundColor3=Theme.Base,
    BorderSizePixel=0, Visible=true})
UI.new("UICorner", {Parent=main, CornerRadius=UDim.new(0,16)})
UI.gradient(main, Theme.Base, Color3.fromRGB(30,12,55), 45)

local topGlow = UI.new("Frame", {Parent=main, Size=UDim2.new(1,0,0,3),
    BackgroundColor3=Theme.Accent1, BorderSizePixel=0})
UI.gradient(topGlow, Theme.Accent1, Theme.Accent2, 90)
UI.new("UICorner", {Parent=topGlow, CornerRadius=UDim.new(0,2)})

local titleBar = UI.new("Frame", {Parent=main, Size=UDim2.new(1,0,0,42), BackgroundTransparency=1})
UI.new("TextLabel", {Parent=titleBar, Size=UDim2.new(1,0,1,0), Position=UDim2.new(0,20,0,0),
    BackgroundTransparency=1, Text="⚡ NEON AIMBOT", TextColor3=Theme.Text,
    TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamBold, TextSize=16})
UI.new("TextLabel", {Parent=titleBar, Size=UDim2.new(0,200,0,14), Position=UDim2.new(0,20,0,24),
    BackgroundTransparency=1, Text="premium • v2.1", TextColor3=Theme.TextDim,
    TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.Gotham, TextSize=11})

local minBtn = UI.new("TextButton", {Parent=titleBar, Size=UDim2.new(0,30,0,24),
    Position=UDim2.new(1,-72,0.5,-12), BackgroundColor3=Theme.PanelLite,
    Text="—", TextColor3=Theme.Text, Font=Enum.Font.GothamBold, TextSize=15, BorderSizePixel=0})
UI.new("UICorner", {Parent=minBtn, CornerRadius=UDim.new(0,7)})

local closeBtn = UI.new("TextButton", {Parent=titleBar, Size=UDim2.new(0,30,0,24),
    Position=UDim2.new(1,-38,0.5,-12), BackgroundColor3=Theme.Accent2,
    Text="×", TextColor3=Color3.fromRGB(255,255,255), Font=Enum.Font.GothamBold,
    TextSize=17, BorderSizePixel=0})
UI.new("UICorner", {Parent=closeBtn, CornerRadius=UDim.new(0,7)})

local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging=true; dragStart=inp.Position; startPos=main.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then dragging=false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end
end)

local tabBar = UI.new("Frame", {Parent=main, Size=UDim2.new(1,-32,0,40),
    Position=UDim2.new(0,16,0,46), BackgroundColor3=Theme.Panel, BorderSizePixel=0})
UI.new("UICorner", {Parent=tabBar, CornerRadius=UDim.new(0,10)})
UI.new("UIListLayout", {Parent=tabBar, FillDirection=Enum.FillDirection.Horizontal,
    Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder, VerticalAlignment=Enum.VerticalAlignment.Center})
UI.new("UIPadding", {Parent=tabBar, PaddingLeft=UDim.new(0,4)})

local contentArea = UI.new("Frame", {Parent=main, Size=UDim2.new(1,-32,1,-110),
    Position=UDim2.new(0,16,0,94), BackgroundTransparency=1})

local tabs = {}
local function makeTab(name, icon)
    local btn = UI.new("TextButton", {Parent=tabBar, Size=UDim2.new(0,90,0,30),
        BackgroundColor3=Theme.PanelLite, Text=icon.." "..name,
        TextColor3=Theme.TextDim, Font=Enum.Font.Gotham, TextSize=12, BorderSizePixel=0})
    UI.new("UICorner", {Parent=btn, CornerRadius=UDim.new(0,7)})
    local page = UI.new("ScrollingFrame", {Parent=contentArea, Size=UDim2.new(1,0,1,0),
        BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3,
        ScrollBarImageColor3=Theme.Accent1, CanvasSize=UDim2.new(0,0,0,0), Visible=false})
    local layout = UI.new("UIListLayout", {Parent=page, Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})
    local tab = {Btn=btn, Page=page, Layout=layout}
    table.insert(tabs, tab)
    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do
            t.Page.Visible=false
            TweenService:Create(t.Btn, TweenInfo.new(0.15), {BackgroundColor3=Theme.PanelLite}):Play()
            t.Btn.TextColor3 = Theme.TextDim
        end
        page.Visible=true
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3=Theme.Accent1}):Play()
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        page.CanvasSize = UDim2.new(0,0,0, layout.AbsoluteContentSize.Y + 20)
    end)
    return page
end

local aimTab = makeTab("Aimbot", "🎯")
UI.Toggle(aimTab, "تفعيل Aimbot", Config.AimbotEnabled, function(v) Config.AimbotEnabled=v end)
UI.Keybind(aimTab, "زر التصويب", Config.AimKey, function(v) Config.AimKey=v end)
UI.Dropdown(aimTab, "الجزء المستهدف", {"Head","Torso","HumanoidRootPart"}, Config.AimPart, function(v) Config.AimPart=v end)
UI.Slider(aimTab, "FOV", 20, 400, Config.FOV, function(v) Config.FOV=v end)
UI.Slider(aimTab, "Smoothness", 0.05, 1.0, Config.Smoothness, function(v) Config.Smoothness=v end)
UI.Slider(aimTab, "Max Distance", 50, 2000, Config.MaxDistance, function(v) Config.MaxDistance=v end)
UI.Toggle(aimTab, "Team Check", Config.TeamCheck, function(v) Config.TeamCheck=v end)
UI.Toggle(aimTab, "Wall Check", Config.WallCheck, function(v) Config.WallCheck=v end)
UI.Toggle(aimTab, "Auto Shoot", Config.AutoShoot, function(v) Config.AutoShoot=v end)
UI.Toggle(aimTab, "إظهار FOV", Config.ShowFOV, function(v) Config.ShowFOV=v end)

local hitTab = makeTab("Hitbox", "📦")
UI.Toggle(hitTab, "توسيع الهيت بوكس", Config.HitboxEnabled, function(v) Config.HitboxEnabled=v end)
UI.Slider(hitTab, "حجم الهيت بوكس", 1, 10, Config.HitboxSize, function(v) Config.HitboxSize=v end)

local protTab = makeTab("Protect", "🛡️")
UI.Toggle(protTab, "Anti-Fling", Config.AntiFlingEnabled, function(v) Config.AntiFlingEnabled=v end)
UI.Slider(protTab, "قوة الحماية", 50, 1000, Config.AntiFlingStrength, function(v) Config.AntiFlingStrength=v end)

local visTab = makeTab("Visuals", "👁️")
UI.Toggle(visTab, "ESP", Config.ESPEnabled, function(v) Config.ESPEnabled=v end)
UI.Toggle(visTab, "ESP Team Check", Config.ESPTeamCheck, function(v) Config.ESPTeamCheck=v end)
UI.Slider(visTab, "ESP Distance", 50, 3000, Config.ESPDistance, function(v) Config.ESPDistance=v end)

local setTab = makeTab("Settings", "⚙️")
UI.Keybind(setTab, "مفتاح القائمة", Config.MenuKey, function(v) Config.MenuKey=v end)

if tabs[1] then
    tabs[1].Page.Visible = true
    tabs[1].Btn.BackgroundColor3 = Theme.Accent1
    tabs[1].Btn.TextColor3 = Color3.fromRGB(255,255,255)
end

floatingBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
    print("[NEON] القائمة: " .. (main.Visible and "مفتوحة" or "مغلقة"))
end)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        TweenService:Create(main, TweenInfo.new(0.2), {Size=UDim2.new(0,520,0,44)}):Play()
        contentArea.Visible=false; tabBar.Visible=false
        minBtn.Text = "+"
    else
        TweenService:Create(main, TweenInfo.new(0.2), {Size=UDim2.new(0,520,0,450)}):Play()
        task.wait(0.1)
        contentArea.Visible=true; tabBar.Visible=true
        minBtn.Text = "—"
    end
end)
closeBtn.MouseButton1Click:Connect(function() main.Visible=false end)

local aiming = false
UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Config.AimKey then aiming=true end
    if inp.KeyCode == Config.MenuKey then
        main.Visible = not main.Visible
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if inp.KeyCode == Config.AimKey then aiming=false end
end)

local fovCircle = UI.new("Frame", {Parent=ScreenGui,
    Size=UDim2.new(0, Config.FOV*2, 0, Config.FOV*2),
    Position=UDim2.new(0.5,-Config.FOV,0.5,-Config.FOV),
    BackgroundTransparency=1, BorderSizePixel=2,
    BorderColor3=Theme.Accent1, Visible=false, ZIndex=1})
UI.new("UICorner", {Parent=fovCircle, CornerRadius=UDim.new(1,0)})
UI.new("UIStroke", {Parent=fovCircle, Color=Theme.Accent1, Thickness=2, Transparency=0.3})

local function updateFOVCircle()
    fovCircle.Size = UDim2.new(0, Config.FOV*2, 0, Config.FOV*2)
    fovCircle.Position = UDim2.new(0.5,-Config.FOV,0.5,-Config.FOV)
    fovCircle.Visible = Config.ShowFOV and Config.AimbotEnabled
end

local espFolder = UI.new("Frame", {Parent=ScreenGui, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, ZIndex=0})
local espBoxes = {}

local function isAlive(p)
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function isTeammate(p)
    if not Config.TeamCheck then return false end
    return LP.Team and p.Team and LP.Team == p.Team
end

local function isVisible(part)
    if not Config.WallCheck then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character, Camera}
    local hit = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params)
    return not hit or hit.Instance:IsDescendantOf(part.Parent)
end

local function getClosest()
    local best, bestDist = nil, Config.FOV
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP or not isAlive(p) or isTeammate(p) then continue end
        local c = p.Character
        local part = c:FindFirstChild(Config.AimPart)
        if not part then continue end
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if hrp and LP.Character then
            local lhrp = LP.Character:FindFirstChild("HumanoidRootPart")
            if lhrp and (hrp.Position - lhrp.Position).Magnitude > Config.MaxDistance then continue end
        end
        local sPos, on = Camera:WorldToViewportPoint(part.Position)
        if not on then continue end
        local d2 = (Vector2.new(sPos.X, sPos.Y) - center).Magnitude
        if d2 < bestDist and isVisible(part) then bestDist = d2; best = p end
    end
    return best
end

local hitboxOriginal = {}
local function updateHitbox(p)
    if p == LP then return end
    local c = p.Character
    if not c then return end
    local part = c:FindFirstChild("Head")
    if not part then return end
    if not hitboxOriginal[p] then hitboxOriginal[p] = part.Size end
    if Config.HitboxEnabled then
        part.Size = hitboxOriginal[p] * Config.HitboxSize
        part.CanCollide = false
    else
        part.Size = hitboxOriginal[p]
        part.CanCollide = true
    end
end

local lastShot = 0
RunService.RenderStepped:Connect(function(dt)
    updateFOVCircle()
    if not (Config.AimbotEnabled and aiming) then return end
    local target = getClosest()
    if not target then return end
    local part = target.Character and target.Character:FindFirstChild(Config.AimPart)
    if not part then return end
    local desired = CFrame.new(Camera.CFrame.Position, part.Position)
    local alpha = 1 - math.exp(-Config.Smoothness * 20 * dt)
    Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
    if Config.AutoShoot and tick() - lastShot > 0.1 then
        pcall(function()
            local m = LP:GetMouse()
            VIM:SendMouseButtonEvent(m.X, m.Y, 0, true, game, 0)
            VIM:SendMouseButtonEvent(m.X, m.Y, 0, false, game, 0)
        end)
        lastShot = tick()
    end
end)

RunService.Heartbeat:Connect(function()
    if not Config.AntiFlingEnabled then return end
    local c = LP.Character
    if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if hrp.AssemblyLinearVelocity.Magnitude > Config.AntiFlingStrength then
        hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
        hrp.RotVelocity = Vector3.new(0,0,0)
    end
    if hrp.Position.Y > 5000 or hrp.Position.Y < -500 then
        hrp.CFrame = CFrame.new(0, 50, 0)
    end
end)

RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        local box = espBoxes[p]
        if p == LP or not Config.ESPEnabled or not isAlive(p) then
            if box then box:Destroy(); espBoxes[p] = nil end
            continue
        end
        if Config.ESPTeamCheck and LP.Team and p.Team and LP.Team == p.Team then
            if box then box.Visible=false end
            continue
        end
        local c = p.Character
        local head = c:FindFirstChild("Head")
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if not (head and hrp) then
            if box then box:Destroy(); espBoxes[p] = nil end
            continue
        end
        if (hrp.Position - Camera.CFrame.Position).Magnitude > Config.ESPDistance then
            if box then box.Visible=false end
            continue
        end
        local topPos, on1 = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,1,0))
        local botPos, on2 = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
        if not (on1 and on2) then
            if box then box.Visible=false end
            continue
        end
        local h = math.abs(botPos.Y - topPos.Y)
        local w = h * 0.55
        if not box then
            box = UI.new("Frame", {Parent=espFolder, BackgroundTransparency=1, BorderSizePixel=2,
                BorderColor3=Theme.Accent2, ZIndex=0})
            espBoxes[p] = box
        end
        box.Visible = true
        box.Position = UDim2.new(0, topPos.X - w/2, 0, topPos.Y)
        box.Size = UDim2.new(0, w, 0, h)
        box.BorderColor3 = isTeammate(p) and Theme.Success or Theme.Accent2
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and isAlive(p) then updateHitbox(p) end
        end
    end
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        if Config.HitboxEnabled then updateHitbox(p) end
    end)
end)

print("[NEON] ✅ تم التحميل بنجاح! القائمة مفتوحة الآن.")
print("[NEON] 💡 زر RightShift أو الزر ⚡ لفتح/إغلاق القائمة.")
