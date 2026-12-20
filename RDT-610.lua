-- ============================================
-- BLOCK SPIN | RDT-610 [Local UI] [1/6]
-- واجهة محلية - بدون أي روابط
-- ============================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local Http = game:GetService("HttpService")
local Tween = game:GetService("TweenService")
local Teleport = game:GetService("TeleportService")
local VUser = game:GetService("VirtualUser")

local Send = RS:FindFirstChild("Send")
local function fire(action, ...)
    if Send then pcall(function() Send:FireServer(action, ...) end) end
end

local function guiParent()
    return (gethui and gethui()) or game:GetService("CoreGui")
end

-- ===== الإعدادات =====
local CFG_FILE = "rdt610.json"
local cfg = {
    circleOn=false, circleSize=300, aimOn=false, speedOn=false,
    jumpOn=false, magnetOn=true, flyOn=false, noclipOn=false,
    killAuraOn=false, killRange=15, noRecoilOn=false,
    carFlyOn=false, carBumpOn=false, carNoclipOn=false, carRepairOn=false, carLockOn=false, carSpeed=50, flyH=0,
    autoATM=false, autoDep=false, autoJan=false, autoCook=false, autoFish=false, autoFarm=false, antiAFK=false,
    espHP=false, espName=false, espDist=false, espLoot=false, skipBox=false
}
pcall(function()
    if isfile and readfile and isfile(CFG_FILE) then
        local s = Http:JSONDecode(readfile(CFG_FILE))
        if type(s) == "table" then for k,v in pairs(s) do cfg[k]=v end end
    end
end)

-- ===== بناء الواجهة =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RDT610"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 9999
ScreenGui.Parent = guiParent()

-- زر عائم للفتح/الإغلاق
local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.fromOffset(50,50)
FloatBtn.Position = UDim2.new(0,10,0.5,-25)
FloatBtn.BackgroundColor3 = Color3.fromRGB(40,40,60)
FloatBtn.Text = "⚙"
FloatBtn.TextColor3 = Color3.new(1,1,1)
FloatBtn.TextSize = 24
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1,0)

-- النافذة الرئيسية
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.fromOffset(520,380)
MainFrame.Position = UDim2.new(0.5,-260,0.5,-190)
MainFrame.BackgroundColor3 = Color3.fromRGB(20,20,28)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0,10)
local stroke = Instance.new("UIStroke", MainFrame)
stroke.Color = Color3.fromRGB(80,80,120); stroke.Thickness = 1

-- العنوان
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1,0,0,40)
TitleBar.BackgroundColor3 = Color3.fromRGB(30,30,45)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0,10)
local TitleLbl = Instance.new("TextLabel")
TitleLbl.BackgroundTransparency = 1
TitleLbl.Size = UDim2.new(1,-40,1,0)
TitleLbl.Position = UDim2.new(0,15,0,0)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 16
TitleLbl.TextColor3 = Color3.fromRGB(255,200,80)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "block spin | RDT-610"
TitleLbl.Parent = TitleBar
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(28,28)
CloseBtn.Position = UDim2.new(1,-34,0,6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200,60,60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0,6)

-- التبويبات (أعمدة)
local TabHolder = Instance.new("Frame")
TabHolder.Size = UDim2.new(0,120,1,-40)
TabHolder.Position = UDim2.new(0,0,0,40)
TabHolder.BackgroundColor3 = Color3.fromRGB(25,25,35)
TabHolder.BorderSizePixel = 0
TabHolder.Parent = MainFrame
local tabList = Instance.new("UIListLayout", TabHolder)
tabList.Padding = UDim.new(0,4)
tabList.SortOrder = Enum.SortOrder.LayoutOrder

-- منطقة المحتوى
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1,-120,1,-40)
Content.Position = UDim2.new(0,120,0,40)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.CanvasSize = UDim2.new(0,0,0,0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = MainFrame
local contentList = Instance.new("UIListLayout", Content)
contentList.Padding = UDim.new(0,6)
contentList.SortOrder = Enum.SortOrder.LayoutOrder

-- دوال إنشاء عناصر الواجهة
local currentTab = nil

local function makeTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,36)
    btn.BackgroundColor3 = Color3.fromRGB(30,30,45)
    btn.Text = icon .. "  " .. name
    btn.TextColor3 = Color3.fromRGB(180,180,200)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = TabHolder
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(1,0,1,0)
    holder.Visible = false
    holder.Parent = Content
    local hl = Instance.new("UIListLayout", holder)
    hl.Padding = UDim.new(0,6)
    hl.SortOrder = Enum.SortOrder.LayoutOrder
    btn.MouseButton1Click:Connect(function()
        for _,c in ipairs(Content:GetChildren()) do
            if c:IsA("Frame") then c.Visible = false end
        end
        holder.Visible = true
        currentTab = name
        for _,b in ipairs(TabHolder:GetChildren()) do
            if b:IsA("TextButton") then b.BackgroundColor3 = Color3.fromRGB(30,30,45) end
        end
        btn.BackgroundColor3 = Color3.fromRGB(60,60,100)
    end)
    return holder
end

local function makeToggle(parent, title, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,-10,0,34)
    row.BackgroundColor3 = Color3.fromRGB(30,30,42)
    row.BorderSizePixel = 0
    row.LayoutOrder = #parent:GetChildren()
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,6)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1,-70,1,0)
    lbl.Position = UDim2.new(0,10,0,0)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = title
    lbl.Parent = row
    local tog = Instance.new("TextButton")
    tog.Size = UDim2.fromOffset(40,20)
    tog.Position = UDim2.new(1,-50,0.5,-10)
    tog.BackgroundColor3 = default and Color3.fromRGB(46,160,90) or Color3.fromRGB(60,60,75)
    tog.Text = ""
    tog.Parent = row
    Instance.new("UICorner", tog).CornerRadius = UDim.new(1,0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16,16)
    knob.Position = default and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel = 0
    knob.Parent = tog
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    local state = default
    tog.MouseButton1Click:Connect(function()
        state = not state
        tog.BackgroundColor3 = state and Color3.fromRGB(46,160,90) or Color3.fromRGB(60,60,75)
        knob.Position = state and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
        pcall(cb, state)
    end)
    return tog
end

local function makeSlider(parent, title, min, max, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,-10,0,44)
    row.BackgroundColor3 = Color3.fromRGB(30,30,42)
    row.BorderSizePixel = 0
    row.LayoutOrder = #parent:GetChildren()
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,6)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1,-70,0,16)
    lbl.Position = UDim2.new(0,10,0,4)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = title
    lbl.Parent = row
    local val = Instance.new("TextLabel")
    val.BackgroundTransparency = 1
    val.Size = UDim2.fromOffset(50,16)
    val.Position = UDim2.new(1,-60,0,4)
    val.Font = Enum.Font.GothamBold
    val.TextSize = 13
    val.TextColor3 = Color3.fromRGB(255,200,80)
    val.Text = tostring(default)
    val.Parent = row
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1,-20,0,6)
    bar.Position = UDim2.new(0,10,0,26)
    bar.BackgroundColor3 = Color3.fromRGB(50,50,66)
    bar.BorderSizePixel = 0
    bar.Parent = row
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((default-min)/(max-min),0,1),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(90,120,255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
    local cur = default
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        cur = math.floor(min + rel*(max-min) + 0.5)
        fill.Size = UDim2.new(rel,0,1,0)
        val.Text = tostring(cur)
        pcall(cb, cur)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            setFromX(i.Position.X)
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then setFromX(i.Position.X) end
        end
    end)
end

local function makeButton(parent, title, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,-10,0,34)
    btn.BackgroundColor3 = Color3.fromRGB(40,60,100)
    btn.Text = title
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.LayoutOrder = #parent:GetChildren()
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function() pcall(cb) end)
end

-- إنشاء التبويبات
local MainTab = makeTab("الرئيسية", "🏠")
local CarTab = makeTab("السيارات", "🚗")
local FarmTab = makeTab("التفريم", "💰")
local ESPTab = makeTab("العرض", "👁")
local SetTab = makeTab("اعدادات", "⚙")

-- فتح أول تبويب
MainTab.Visible = true

-- فتح/إغلاق
FloatBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

local function notify(t, c)
    local n = Instance.new("TextLabel")
    n.Size = UDim2.fromOffset(260,40)
    n.Position = UDim2.new(0.5,-130,0,10)
    n.BackgroundColor3 = Color3.fromRGB(30,30,45)
    n.Text = t .. "\n" .. c
    n.TextColor3 = Color3.new(1,1,1)
    n.TextSize = 12
    n.Font = Enum.Font.GothamBold
    n.TextWrapped = true
    n.Parent = ScreenGui
    Instance.new("UICorner", n).CornerRadius = UDim.new(0,8)
    task.delay(4, function()
        Tween:Create(n, TweenInfo.new(0.5), {BackgroundTransparency=1, TextTransparency=1}):Play()
        task.wait(0.5); n:Destroy()
    end)
end

notify("RDT-610 [1/6]", "الواجهة محلية - لا روابط")
-- ============================================
-- [2/6] Core Movement
-- ============================================

local spConn
local function togSpeed(v)
    if v then
        if not spConn then
            spConn = RunService.Heartbeat:Connect(function()
                local c = LP.Character; if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart")
                local h = c:FindFirstChildOfClass("Humanoid")
                if r and h and h.MoveDirection.Magnitude > 0 then
                    r.CFrame = r.CFrame + (h.MoveDirection * 3 * 0.1)
                end
            end)
        end
    else
        if spConn then spConn:Disconnect(); spConn=nil end
    end
end

local jpConn
local function togJump(v)
    if v then
        if not jpConn then
            jpConn = RunService.Heartbeat:Connect(function()
                local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                if h then h.JumpPower = 100 end
            end)
        end
    else
        if jpConn then jpConn:Disconnect(); jpConn=nil end
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.JumpPower = 50 end
    end
end

local magConn
local function togMagnet(v)
    if v then
        if not magConn then
            magConn = RunService.Heartbeat:Connect(function()
                local c = LP.Character; if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart"); if not r then return end
                for _,i in ipairs(WS:GetChildren()) do
                    if i:IsA("Tool") and i:FindFirstChild("Handle") then
                        if (i.Handle.Position - r.Position).Magnitude <= 20 then
                            pcall(function() c.Humanoid:EquipTool(i) end); break
                        end
                    end
                end
            end)
        end
    else
        if magConn then magConn:Disconnect(); magConn=nil end
    end
end

local bv, bg
local flyOn = false
local function togFly(v)
    flyOn = v
    local c = LP.Character; if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r then return end
    if v then
        h.PlatformStand = true
        bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(math.huge,math.huge,math.huge); bv.Velocity = Vector3.new(0,0,0); bv.Parent = r
        bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(math.huge,math.huge,math.huge); bg.P = 9e4; bg.Parent = r
    else
        h.PlatformStand = false
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
        bv, bg = nil, nil
    end
end

RunService.RenderStepped:Connect(function()
    if not flyOn or not bv or not bg then return end
    local cam = workspace.CurrentCamera
    local dir = Vector3.new(0,0,0)
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
    bv.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.new(0,0,0)
    bg.CFrame = cam.CFrame
end)
LP.CharacterAdded:Connect(function() if flyOn then togFly(false) end end)

notify("RDT-610 [2/6]", "الحركة جاهزة")
-- ============================================
-- [3/6] Combat & Aimbot
-- ============================================

local rainbowColors = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255,0,0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255,255,0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0,255,0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0,255,255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0,0,255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255,0,255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255,0,0)),
})

local circleGui, circleFrame, gradient, conn
local function createCircle()
    if circleGui then return end
    circleGui = Instance.new("ScreenGui"); circleGui.Name="RainbowCircle"; circleGui.IgnoreGuiInset=true; circleGui.ResetOnSpawn=false
    circleGui.Parent = guiParent()
    circleFrame = Instance.new("Frame"); circleFrame.AnchorPoint=Vector2.new(0.5,0.5); circleFrame.Position=UDim2.fromScale(0.5,0.5)
    circleFrame.Size=UDim2.fromOffset(cfg.circleSize,cfg.circleSize); circleFrame.BackgroundTransparency=1; circleFrame.Parent=circleGui
    Instance.new("UICorner", circleFrame).CornerRadius=UDim.new(1,0)
    local stroke = Instance.new("UIStroke"); stroke.Thickness=2; stroke.Color=Color3.new(1,1,1); stroke.Parent=circleFrame
    gradient = Instance.new("UIGradient"); gradient.Color=rainbowColors; gradient.Parent=stroke
    conn = RunService.RenderStepped:Connect(function(dt) gradient.Rotation=(gradient.Rotation+60*dt)%360 end)
end
local function destroyCircle()
    if conn then conn:Disconnect(); conn=nil end
    if circleGui then circleGui:Destroy() end
    circleGui, circleFrame, gradient = nil, nil, nil
end

local whitelist = {}
local function isWL(plr) return whitelist[plr]==true end
local function toggleWL(plr)
    whitelist[plr]=not whitelist[plr]
    notify("Whitelist",(whitelist[plr] and "أضفت " or "أزلت ")..plr.Name)
end

local aimGui, aimLine, aimConn, aimGradient
local aimTarget, aimEnabled, aimPredictedPos = nil, false, nil
local maxDistance = 500

local function getTarget()
    local cam = workspace.CurrentCamera
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not cam or not myRoot then return nil end
    local center = cam.ViewportSize/2
    local radius = cfg.circleSize/2
    local bp, bd, bl, bw = nil, maxDistance, nil, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Character and not isWL(plr) then
            local head = plr.Character:FindFirstChild("Head")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health>0 then
                local dist = (head.Position - myRoot.Position).Magnitude
                if dist<=maxDistance and dist<bd then
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    local vel = root and root.AssemblyLinearVelocity or Vector3.zero
                    local predicted = head.Position + vel*(dist/1000)
                    local pos, onScreen = cam:WorldToViewportPoint(predicted)
                    if onScreen and pos.Z>0 then
                        local p = Vector2.new(pos.X,pos.Y)
                        if (p-center).Magnitude<=radius then bp,bd,bl,bw = p,dist,plr,predicted end
                    end
                end
            end
        end
    end
    return bp, center, bl, bw
end

local function startAim()
    aimEnabled = true
    if aimGui then return end
    aimGui = Instance.new("ScreenGui"); aimGui.Name="RainbowAimLine"; aimGui.IgnoreGuiInset=true; aimGui.ResetOnSpawn=false
    aimGui.Parent = guiParent()
    aimLine = Instance.new("Frame"); aimLine.AnchorPoint=Vector2.new(0.5,0.5); aimLine.BorderSizePixel=0; aimLine.Visible=false; aimLine.Parent=aimGui
    aimGradient = Instance.new("UIGradient"); aimGradient.Color=rainbowColors; aimGradient.Parent=aimLine
    aimConn = RunService.RenderStepped:Connect(function()
        local target, center, plr, wp = getTarget()
        if target then
            local delta = target - center
            aimLine.Size = UDim2.fromOffset(delta.Magnitude, 2)
            aimLine.Position = UDim2.fromOffset(center.X+delta.X/2, center.Y+delta.Y/2)
            aimLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
            aimLine.Visible = true
            aimGradient.Rotation = aimLine.Rotation
            aimTarget = plr; aimPredictedPos = wp
        else
            aimLine.Visible=false; aimTarget=nil; aimPredictedPos=nil
        end
    end)
end
local function stopAim()
    aimEnabled=false
    if aimConn then aimConn:Disconnect(); aimConn=nil end
    if aimGui then aimGui:Destroy() end
    aimGui, aimLine, aimGradient, aimTarget = nil, nil, nil, nil
end

UIS.InputBegan:Connect(function(input, processed)
    if processed or not aimEnabled or not aimPredictedPos then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local cam = workspace.CurrentCamera
        if cam then cam.CFrame = CFrame.new(cam.CFrame.Position, aimPredictedPos) end
        if aimTarget then fire("Attack", aimTarget, {Damage=35, Type="Melee"}) end
    end
end)

local combatConn
local function startCombat()
    if combatConn then return end
    combatConn = RunService.Heartbeat:Connect(function()
        local c = LP.Character; if not c then return end
        local r = c:FindFirstChild("HumanoidRootPart"); if not r then return end
        if cfg.killAuraOn then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr~=LP and plr.Character and not isWL(plr) then
                    local pr = plr.Character:FindFirstChild("HumanoidRootPart")
                    local ph = plr.Character:FindFirstChildOfClass("Humanoid")
                    if pr and ph and ph.Health>0 and (pr.Position-r.Position).Magnitude<=cfg.killRange then
                        fire("Attack", plr, {Damage=35, Type="Melee"})
                    end
                end
            end
        end
        if cfg.noRecoilOn then fire("SetRecoil", 0) end
    end)
end
local function stopCombat()
    if combatConn then combatConn:Disconnect(); combatConn=nil end
end

notify("RDT-610 [3/6]", "القتال جاهز")
-- ============================================
-- [4/6] NoClip & Vehicles
-- ============================================

local depth = 20
local undergroundOn = false
local savedCFrame, baseY, noclipConn, lockConn, savedCollide = nil, nil, nil, nil, {}
local distConns = {}
local distGui, distPanel, circleBtn, switchKnob, readout, knob, fill, statusLbl

local function track(c) table.insert(distConns, c); return c end
local function updateDistUI()
    if readout then readout.Text = tostring(depth) end
    if knob then knob.Position = UDim2.new(depth/100, 0, 0.5, 0) end
    if fill then fill.Size = UDim2.new(depth/100, 0, 1, 0) end
    if circleBtn then circleBtn.BackgroundColor3 = undergroundOn and Color3.fromRGB(46,160,90) or Color3.fromRGB(60,60,75) end
    if switchKnob then Tween:Create(switchKnob, TweenInfo.new(0.15), {Position = undergroundOn and UDim2.new(1,-25,0.5,0) or UDim2.new(0,3,0.5,0)}):Play() end
    if statusLbl then statusLbl.Text = undergroundOn and "انت تحت الارض" or "انت فوق الارض" end
end
local function setDepth(n)
    depth = math.clamp(math.floor(n+0.5), 0, 100)
    if undergroundOn and savedCFrame then baseY = savedCFrame.Position.Y - depth end
    updateDistUI()
end
local function stopUnderground(restore)
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if lockConn then lockConn:Disconnect(); lockConn = nil end
    local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
    if restore and undergroundOn and c then
        for p, can in pairs(savedCollide) do if p and p.Parent then p.CanCollide = can end end
        if r and savedCFrame then r.AssemblyLinearVelocity = Vector3.zero; r.CFrame = savedCFrame end
    end
    savedCollide = {}; savedCFrame, baseY = nil, nil; undergroundOn = false; updateDistUI()
end
local function startUnderground()
    local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
    if not r or undergroundOn then return end
    undergroundOn = true; savedCFrame = r.CFrame; baseY = savedCFrame.Position.Y - depth; savedCollide = {}
    for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then savedCollide[p] = p.CanCollide end end
    r.CFrame = r.CFrame - Vector3.new(0, depth, 0)
    noclipConn = RunService.Stepped:Connect(function()
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end)
    lockConn = RunService.Heartbeat:Connect(function()
        local rr = c:FindFirstChild("HumanoidRootPart"); if not rr then return end
        local cf = rr.CFrame; local dy = cf.Position.Y - baseY
        if math.abs(dy) > 0.05 then rr.CFrame = cf - Vector3.new(0, dy, 0) end
        local v = rr.AssemblyLinearVelocity; rr.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end)
    updateDistUI()
end
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = target.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    track(UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end
local function round(obj, r) local c = Instance.new("UICorner"); c.CornerRadius = r or UDim.new(0,8); c.Parent = obj end
local function createDistPanel()
    if distGui then return end
    distGui = Instance.new("ScreenGui"); distGui.Name="DepthPanel"; distGui.IgnoreGuiInset=true; distGui.ResetOnSpawn=false
    distGui.Parent = guiParent()
    distPanel = Instance.new("Frame"); distPanel.Size=UDim2.fromOffset(320,217); distPanel.Position=UDim2.fromScale(0.042,0.162)
    distPanel.BackgroundColor3=Color3.fromRGB(22,22,30); distPanel.BorderSizePixel=0; distPanel.Parent=distGui; round(distPanel, UDim.new(0,20))
    local uiScale = Instance.new("UIScale"); uiScale.Parent = distPanel
    local function applyScale() local cam = workspace.CurrentCamera; if cam then uiScale.Scale = (cam.ViewportSize.X * 0.247) / 320 end end
    applyScale(); local scaleCam = workspace.CurrentCamera
    if scaleCam then track(scaleCam:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)) end
    local panelStroke = Instance.new("UIStroke"); panelStroke.Thickness=1; panelStroke.Color=Color3.fromRGB(255,255,255); panelStroke.Transparency=0.75; panelStroke.Parent=distPanel
    local titleBar = Instance.new("Frame"); titleBar.Position=UDim2.fromOffset(6,6); titleBar.Size=UDim2.new(1,-12,0,28)
    titleBar.BackgroundColor3=Color3.fromRGB(36,36,50); titleBar.BorderSizePixel=0; titleBar.Active=true; titleBar.Parent=distPanel; round(titleBar, UDim.new(1,0))
    local title = Instance.new("TextLabel"); title.BackgroundTransparency=1; title.Size=UDim2.fromScale(1,1)
    title.Font=Enum.Font.GothamBold; title.TextSize=14; title.TextColor3=Color3.new(1,1,1)
    title.Text="تحديد المسافه  ·  اسحب من هنا"; title.Parent=titleBar
    makeDraggable(titleBar, distPanel)
    local info = Instance.new("TextLabel"); info.BackgroundTransparency=1; info.Position=UDim2.fromOffset(16,42)
    info.Size=UDim2.fromOffset(220,40); info.Font=Enum.Font.Gotham; info.TextSize=14; info.TextWrapped=true
    info.TextXAlignment=Enum.TextXAlignment.Right; info.TextColor3=Color3.fromRGB(190,195,215)
    info.Text="المسافه تحت الارض من 0 الى 100"; info.Parent=distPanel
    readout = Instance.new("TextLabel"); readout.Position=UDim2.fromOffset(252,42); readout.Size=UDim2.fromOffset(52,40)
    readout.BackgroundColor3=Color3.fromRGB(40,40,56); readout.BorderSizePixel=0; readout.Font=Enum.Font.GothamBold
    readout.TextSize=20; readout.TextColor3=Color3.new(1,1,1); readout.Parent=distPanel; round(readout, UDim.new(0,16))
    local slider = Instance.new("Frame"); slider.Position=UDim2.fromOffset(16,108); slider.Size=UDim2.fromOffset(288,24)
    slider.BackgroundTransparency=1; slider.Active=true; slider.Parent=distPanel
    local line = Instance.new("Frame"); line.AnchorPoint=Vector2.new(0,0.5); line.Position=UDim2.new(0,0,0.5,0)
    line.Size=UDim2.new(1,0,0,8); line.BackgroundColor3=Color3.fromRGB(50,50,66); line.BorderSizePixel=0
    line.Parent=slider; round(line, UDim.new(1,0))
    fill = Instance.new("Frame"); fill.Size=UDim2.new(depth/100,0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(90,120,255); fill.BorderSizePixel=0; fill.Parent=line; round(fill, UDim.new(1,0))
    knob = Instance.new("Frame"); knob.AnchorPoint=Vector2.new(0.5,0.5); knob.Size=UDim2.fromOffset(22,22)
    knob.Position=UDim2.new(depth/100,0,0.5,0); knob.BackgroundColor3=Color3.new(1,1,1); knob.BorderSizePixel=0
    knob.ZIndex=2; knob.Parent=slider; round(knob, UDim.new(1,0))
    local sliding = false
    local function setFromX(x) local rel = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1); setDepth(rel * 100) end
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true; setFromX(input.Position.X)
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then sliding = false end end)
        end
    end)
    track(UIS.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))
    statusLbl = Instance.new("TextLabel"); statusLbl.BackgroundTransparency=1; statusLbl.Position=UDim2.fromOffset(16,156)
    statusLbl.Size=UDim2.fromOffset(220,44); statusLbl.Font=Enum.Font.GothamBold; statusLbl.TextSize=15
    statusLbl.TextXAlignment=Enum.TextXAlignment.Right; statusLbl.TextColor3=Color3.new(1,1,1); statusLbl.Parent=distPanel
    circleBtn = Instance.new("TextButton"); circleBtn.Position=UDim2.fromOffset(248,164); circleBtn.Size=UDim2.fromOffset(56,28)
    circleBtn.AutoButtonColor=false; circleBtn.BorderSizePixel=0; circleBtn.Text=""; circleBtn.Parent=distPanel; round(circleBtn, UDim.new(1,0))
    switchKnob = Instance.new("Frame"); switchKnob.AnchorPoint=Vector2.new(0,0.5); switchKnob.Position=UDim2.new(0,3,0.5,0)
    switchKnob.Size=UDim2.fromOffset(22,22); switchKnob.BackgroundColor3=Color3.new(1,1,1); switchKnob.BorderSizePixel=0
    switchKnob.Parent=circleBtn; round(switchKnob, UDim.new(1,0))
    circleBtn.MouseButton1Click:Connect(function()
        if undergroundOn then stopUnderground(true) else startUnderground() end
        updateDistUI()
    end)
    updateDistUI()
end
local function destroyDistPanel()
    stopUnderground(true)
    for _, c in ipairs(distConns) do c:Disconnect() end
    distConns = {}
    if distGui then distGui:Destroy() end
    distGui, distPanel, circleBtn, switchKnob, readout, knob, fill, statusLbl = nil, nil, nil, nil, nil, nil, nil, nil
end
LP.CharacterAdded:Connect(function() if undergroundOn then stopUnderground(false) end end)

-- ===== السيارات =====
local carConn
local function findVehicle()
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.SeatPart and h.SeatPart:IsA("VehicleSeat") then return h.SeatPart.Parent, h.SeatPart end
    end
    return nil, nil
end
local function startCar()
    if carConn then return end
    carConn = RunService.Heartbeat:Connect(function()
        local v, s = findVehicle()
        if not v or not s then return end
        if cfg.carFlyOn then s.CFrame = s.CFrame + Vector3.new(0, cfg.flyH > 0 and cfg.flyH/50 or 0.5, 0) end
        if cfg.carBumpOn then
            local p = s.Position
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr~=LP and plr.Character and not isWL(plr) then
                    local pr = plr.Character:FindFirstChild("HumanoidRootPart")
                    if pr and (pr.Position - p).Magnitude < 10 then
                        pr.CFrame = pr.CFrame + (pr.Position - p).Unit * 5
                    end
                end
            end
        end
        if cfg.carNoclipOn then
            for _, part in ipairs(v:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
        if cfg.carRepairOn then
            local hp = v:GetAttribute("Health")
            if hp and hp < (v:GetAttribute("MaxHealth") or 100) * 0.5 then fire("RepairVehicle") end
        end
        if cfg.carLockOn then fire("LockVehicle", true) end
        if cfg.carSpeed > 0 then s.MaxSpeed = cfg.carSpeed end
    end)
end
local function stopCar()
    if carConn then carConn:Disconnect(); carConn = nil end
end
local function summonCar()
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not r then return end
    fire("RequestVehicle", {Position = r.Position, Rotation = r.Orientation.Y})
    notify("استدعاء السيارة", "تم إرسال الطلب!")
end

notify("RDT-610 [4/6]", "NoClip + السيارات جاهزة")
-- ============================================
-- [5/6] Farming & ESP & SkipBox
-- ============================================

local farmConn, lastAction = nil, 0
local function findATM()
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not r then return nil, math.huge end
    local near, nd = nil, math.huge
    for _, o in ipairs(WS:GetDescendants()) do
        if o.Name:lower():find("atm") or o.Name:lower():find("bank") then
            local pos = o:IsA("BasePart") and o.Position or (o:FindFirstChild("HumanoidRootPart") and o.HumanoidRootPart.Position)
            if pos then
                local d = (pos - r.Position).Magnitude
                if d < nd then nd = d; near = o end
            end
        end
    end
    return near, nd
end
local function findJob(name)
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not r then return nil, math.huge end
    local kw = {janitor={"janitor","cleaner"}, cook={"cook","chef"}, fishing={"fish","rod"}, farming={"farm","crop"}}
    local near, nd = nil, math.huge
    for _, n in ipairs(WS:GetDescendants()) do
        if n:IsA("Model") and n:FindFirstChild("Humanoid") then
            local nm = n.Name:lower()
            for _, k in ipairs(kw[name:lower()] or {name:lower()}) do
                if nm:find(k) then
                    local nr = n:FindFirstChild("HumanoidRootPart")
                    if nr then
                        local d = (nr.Position - r.Position).Magnitude
                        if d < nd then nd = d; near = n end
                    end
                    break
                end
            end
        end
    end
    return near, nd
end
local function startFarm()
    if farmConn then return end
    farmConn = RunService.Heartbeat:Connect(function()
        if os.clock() - lastAction < 1 then return end
        lastAction = os.clock()
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not r then return end
        if cfg.autoATM then
            local a, d = findATM()
            if a and d < 50 then
                if d > 5 then
                    local ar = a:FindFirstChild("HumanoidRootPart")
                    if ar then r.CFrame = ar.CFrame + Vector3.new(3,0,0) end
                else
                    fire("Interact", a, "Deposit")
                    task.wait(0.5)
                    fire("DepositMoney")
                end
            end
        end
        if cfg.autoDep then fire("DepositMoney") end
        local jobs = {{n="janitor",e=cfg.autoJan}, {n="cook",e=cfg.autoCook}, {n="fishing",e=cfg.autoFish}, {n="farming",e=cfg.autoFarm}}
        for _, j in ipairs(jobs) do
            if j.e then
                local npc, d = findJob(j.n)
                if npc and d < 100 then
                    if d > 5 then
                        local nr = npc:FindFirstChild("HumanoidRootPart")
                        if nr then r.CFrame = nr.CFrame + Vector3.new(3,0,0) end
                    else
                        fire("ApplyJob", j.n)
                        task.wait(1)
                        fire("StartTask", j.n)
                    end
                end
            end
        end
        if cfg.antiAFK then pcall(function() VUser:CaptureController(); VUser:ClickButton1(Vector2.new(0,0)) end) end
    end)
end
local function stopFarm()
    if farmConn then farmConn:Disconnect(); farmConn = nil end
end
local function serverHop()
    local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?limit=100", game.PlaceId)
    local ok, r = pcall(function() return Http:JSONDecode(Http:GetAsync(url)) end)
    if ok and r.data and #r.data > 0 then
        local srvs = {}
        for _, s in ipairs(r.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then table.insert(srvs, s.id) end
        end
        if #srvs > 0 then Teleport:TeleportToPlaceInstance(game.PlaceId, srvs[math.random(1,#srvs)], LP) end
    end
end

-- ===== ESP =====
local espObjs = {}
local espConn
local function createESP(plr)
    local top = Instance.new("BillboardGui"); top.Name="ESP_"..plr.Name; top.AlwaysOnTop=true
    top.Size=UDim2.fromOffset(200,80); top.StudsOffset=Vector3.new(0,3,0); top.MaxDistance=2000
    top.Enabled=false; top.Parent=guiParent()
    local name = Instance.new("TextLabel"); name.BackgroundTransparency=1; name.Size=UDim2.new(1,0,0,20)
    name.Font=Enum.Font.GothamBold; name.TextSize=14; name.TextColor3=Color3.new(1,1,1)
    name.TextStrokeTransparency=0.3; name.Text=plr.Name; name.Parent=top
    local hb = Instance.new("Frame"); hb.Size=UDim2.new(1,0,0,8); hb.Position=UDim2.new(0,0,0,22)
    hb.BackgroundColor3=Color3.fromRGB(50,50,50); hb.Parent=top; Instance.new("UICorner", hb).CornerRadius=UDim.new(0,4)
    local hf = Instance.new("Frame"); hf.Size=UDim2.new(1,0,1,0); hf.BackgroundColor3=Color3.fromRGB(0,255,0)
    hf.Parent=hb; Instance.new("UICorner", hf).CornerRadius=UDim.new(0,4)
    local dl = Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.Size=UDim2.new(1,0,0,18)
    dl.Position=UDim2.new(0,0,0,32); dl.Font=Enum.Font.GothamBold; dl.TextSize=12
    dl.TextColor3=Color3.fromRGB(200,200,200); dl.TextStrokeTransparency=0.3; dl.Text=""; dl.Parent=top
    local ll = Instance.new("TextLabel"); ll.BackgroundTransparency=1; ll.Size=UDim2.new(1,0,0,20)
    ll.Position=UDim2.new(0,0,0,52); ll.Font=Enum.Font.GothamBold; ll.TextSize=11
    ll.TextColor3=Color3.fromRGB(255,200,100); ll.TextStrokeTransparency=0.3; ll.Text=""; ll.Parent=top
    return {top=top, name=name, hf=hf, dl=dl, ll=ll}
end
local function updateESP()
    local myR = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr~=LP then
            local c = plr.Character
            local h = c and c:FindFirstChild("Head")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if h and r and hum then
                local e = espObjs[plr]; if not e then e = createESP(plr); espObjs[plr] = e end
                e.top.Adornee = h
                e.top.Enabled = cfg.espHP or cfg.espName or cfg.espDist or cfg.espLoot
                e.name.Visible = cfg.espName; e.name.Text = plr.Name
                if cfg.espHP then
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    e.hf.Size = UDim2.new(pct, 0, 1, 0)
                    e.hf.BackgroundColor3 = pct > 0.5 and Color3.fromRGB(0,255,0) or pct > 0.25 and Color3.fromRGB(255,200,0) or Color3.fromRGB(255,0,0)
                    e.hf.Parent.Visible = true
                else e.hf.Parent.Visible = false end
                if cfg.espDist and myR then
                    local d = (r.Position - myR.Position).Magnitude
                    e.dl.Text = string.format("[%.0f M]", d * 0.28); e.dl.Visible = true
                else e.dl.Visible = false end
                if cfg.espLoot and hum.Health > 0 then
                    local tools = {}
                    local bp = plr:FindFirstChild("Backpack")
                    if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t.Name) end end end
                    if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t.Name) end end end
                    e.ll.Text = #tools > 0 and "["..table.concat(tools, ", ").."]" or ""; e.ll.Visible = true
                else e.ll.Visible = false end
            elseif espObjs[plr] then espObjs[plr].top.Enabled = false end
        end
    end
end
local function refreshESP()
    if cfg.espHP or cfg.espName or cfg.espDist or cfg.espLoot then
        if not espConn then espConn = RunService.RenderStepped:Connect(updateESP) end
    else
        if espConn then espConn:Disconnect(); espConn = nil end
        for _, e in pairs(espObjs) do e.top:Destroy() end
        espObjs = {}
    end
end
Players.PlayerRemoving:Connect(function(plr)
    local e = espObjs[plr]; if e then e.top:Destroy(); espObjs[plr] = nil end
end)

-- ===== تخطي الصندوق =====
local skipConn
local function startSkip()
    if skipConn then return end
    skipConn = RunService.RenderStepped:Connect(function()
        for _, g in ipairs(LP.PlayerGui:GetChildren()) do
            if g.Name:find("Shop") or g.Name:find("Box") or g.Name:find("Store") or g.Name:find("Buy") then
                for _, f in ipairs(g:GetDescendants()) do
                    if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then
                        f.Visible = false
                    end
                end
            end
        end
    end)
end
local function stopSkip()
    if skipConn then skipConn:Disconnect(); skipConn = nil end
end

notify("RDT-610 [5/6]", "التفريم + ESP جاهز")
-- ============================================
-- [6/6] UI Bindings + Auto-Start
-- ============================================

-- ===== الرئيسية =====
makeToggle(MainTab, "دائره قوس قزح", cfg.circleOn, function(v) cfg.circleOn=v; if v then createCircle() else destroyCircle() end end)
makeSlider(MainTab, "حجم الدائرة", 150, 900, cfg.circleSize, function(v) cfg.circleSize=v; if circleFrame then circleFrame.Size=UDim2.fromOffset(v,v) end end)
makeToggle(MainTab, "aimbot", cfg.aimOn, function(v) cfg.aimOn=v; if v then startAim() else stopAim() end end)
makeToggle(MainTab, "السرعه الخارقه", cfg.speedOn, function(v) cfg.speedOn=v; if v then togSpeed(true) else togSpeed(false) end end)
makeToggle(MainTab, "النط القوي", cfg.jumpOn, function(v) cfg.jumpOn=v; if v then togJump(true) else togJump(false) end end)
makeToggle(MainTab, "طيران اللاعب", cfg.flyOn, function(v) cfg.flyOn=v; togFly(v) end)
makeToggle(MainTab, "تحديد المسافه", cfg.noclipOn, function(v) cfg.noclipOn=v; if v then createDistPanel() else destroyDistPanel() end end)
makeToggle(MainTab, "Kill Aura", cfg.killAuraOn, function(v) cfg.killAuraOn=v; if v then startCombat() else stopCombat() end end)
makeSlider(MainTab, "مدى Kill Aura", 5, 50, cfg.killRange, function(v) cfg.killRange=v end)
makeToggle(MainTab, "منع ارتداد السلاح", cfg.noRecoilOn, function(v) cfg.noRecoilOn=v; if v then startCombat() else stopCombat() end end)

-- Whitelist
for _, plr in ipairs(Players:GetPlayers()) do
    if plr~=LP then
        makeButton(MainTab, "استثناء: "..plr.Name, function() toggleWL(plr) end)
    end
end
Players.PlayerAdded:Connect(function(plr)
    makeButton(MainTab, "استثناء: "..plr.Name, function() toggleWL(plr) end)
end)

-- ===== السيارات =====
makeToggle(CarTab, "Fly Vehicle", cfg.carFlyOn, function(v) cfg.carFlyOn=v; if v then startCar() else stopCar() end end)
makeSlider(CarTab, "Fly Height", -50, 100, cfg.flyH, function(v) cfg.flyH=v end)
makeToggle(CarTab, "Car Bump Aura", cfg.carBumpOn, function(v) cfg.carBumpOn=v; if v then startCar() else stopCar() end end)
makeToggle(CarTab, "Car Noclip", cfg.carNoclipOn, function(v) cfg.carNoclipOn=v; if v then startCar() else stopCar() end end)
makeToggle(CarTab, "Auto Lock", cfg.carLockOn, function(v) cfg.carLockOn=v; if v then startCar() else stopCar() end end)
makeToggle(CarTab, "Auto Repair", cfg.carRepairOn, function(v) cfg.carRepairOn=v; if v then startCar() else stopCar() end end)
makeSlider(CarTab, "تحديد السرعة", 20, 200, cfg.carSpeed, function(v) cfg.carSpeed=v end)
makeButton(CarTab, "استدعاء السيارة", function() summonCar() end)

-- ===== التفريم =====
makeToggle(FarmTab, "Auto ATM", cfg.autoATM, function(v) cfg.autoATM=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Auto Deposit", cfg.autoDep, function(v) cfg.autoDep=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Auto Janitor", cfg.autoJan, function(v) cfg.autoJan=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Auto Cook", cfg.autoCook, function(v) cfg.autoCook=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Auto Fishing", cfg.autoFish, function(v) cfg.autoFish=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Auto Farming", cfg.autoFarm, function(v) cfg.autoFarm=v; if v then startFarm() else stopFarm() end end)
makeToggle(FarmTab, "Anti-AFK", cfg.antiAFK, function(v) cfg.antiAFK=v; if v then startFarm() else stopFarm() end end)
makeButton(FarmTab, "Server Hop", function() serverHop() end)

-- ===== العرض =====
makeToggle(ESPTab, "الدم", cfg.espHP, function(v) cfg.espHP=v; refreshESP() end)
makeToggle(ESPTab, "الاسامي", cfg.espName, function(v) cfg.espName=v; refreshESP() end)
makeToggle(ESPTab, "المسافه", cfg.espDist, function(v) cfg.espDist=v; refreshESP() end)
makeToggle(ESPTab, "إظهار لوت اللاعبين", cfg.espLoot, function(v) cfg.espLoot=v; refreshESP() end)

-- ===== الاعدادات =====
makeToggle(SetTab, "تخطي الصندوق", cfg.skipBox, function(v) cfg.skipBox=v; if v then startSkip() else stopSkip() end end)
makeButton(SetTab, "حفظ الاعدادات", function()
    pcall(function() writefile(CFG_FILE, Http:JSONEncode(cfg)) end)
    notify("تم الحفظ", "تم حفظ الإعدادات")
end)
makeButton(SetTab, "إعادة دخول السيرفر", function()
    pcall(function()
        if #Players:GetPlayers() <= 1 then LP:Kick("Rejoining..."); task.wait(); Teleport:Teleport(game.PlaceId, LP)
        else Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
    end)
end)

-- ===== التشغيل التلقائي =====
task.wait(1)
if cfg.circleOn then createCircle() end
if cfg.aimOn then startAim() end
if cfg.speedOn then togSpeed(true) end
if cfg.jumpOn then togJump(true) end
if cfg.flyOn then togFly(true) end
if cfg.skipBox then startSkip() end
if cfg.noclipOn then createDistPanel() end
if cfg.magnetOn then togMagnet(true) end
if cfg.killAuraOn or cfg.noRecoilOn then startCombat() end
if cfg.carFlyOn or cfg.carBumpOn or cfg.carNoclipOn or cfg.carRepairOn then startCar() end
if cfg.autoATM or cfg.autoDep or cfg.autoJan or cfg.autoCook or cfg.autoFish or cfg.autoFarm or cfg.antiAFK then startFarm() end
if cfg.espHP or cfg.espName or cfg.espDist or cfg.espLoot then refreshESP() end

notify("✅ RDT-610", "تم تحميل السكربت بالكامل!")
