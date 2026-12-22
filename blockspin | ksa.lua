-- SERVICES
local RunService = game:GetService("RunService")
local Players = game:GetService("Players"); local LP = Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local Http = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Teleport = game:GetService("TeleportService")
local VUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local Send = RS:WaitForChild("Send", 10)
local function fire(action, ...) if Send then pcall(function() Send:FireServer(action, ...) end) end end

local CFG_FILE = "rdt610_blockspin.json"
local cfg = {
    speedOn=false, jumpOn=false, magnetOn=false, flyOn=false, noclipOn=false, speedMultiplier=2,
    aimOn=false, aimFov=300, aimSmooth=0.5,
    killAuraOn=false, killRange=20, killDelay=0.4, autoAttackOn=false,
    espPlayers=false, espNames=false, espDistance=false, espHealth=false,
    carFlyOn=false, carNoclip=false, carSpeed=50, flyH=0,
    skipBox=false, antiAFK=true, bulletSpeed=1500, damageValue=35
}
task.spawn(function()
    pcall(function()
        if isfile and readfile and isfile(CFG_FILE) then
            local s = Http:JSONDecode(readfile(CFG_FILE))
            if type(s)=="table" then for k,v in pairs(s) do if cfg[k]~=nil then cfg[k]=v end end end
        end
    end)
end)

-- PALETTE
local C = {
    bg = Color3.fromRGB(18,18,26), panel = Color3.fromRGB(26,26,38),
    card = Color3.fromRGB(32,32,46), cardHover = Color3.fromRGB(40,40,58),
    accent = Color3.fromRGB(255,200,80), blue = Color3.fromRGB(90,120,255),
    green = Color3.fromRGB(46,160,90), red = Color3.fromRGB(220,70,70),
    text = Color3.fromRGB(235,235,245), dim = Color3.fromRGB(150,150,170),
    stroke = Color3.fromRGB(70,70,100),
}
local guiParent = (gethui and gethui()) or CoreGui

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RDT610"; ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true; ScreenGui.DisplayOrder = 9999
ScreenGui.Parent = guiParent

-- FLOAT BUTTON
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "FloatBtn"; FloatBtn.Size = UDim2.fromOffset(46,46)
FloatBtn.Position = UDim2.new(0,12,0.5,-23)
FloatBtn.BackgroundColor3 = C.card; FloatBtn.Text = "RDT"
FloatBtn.TextColor3 = C.accent; FloatBtn.TextSize = 14
FloatBtn.Font = Enum.Font.GothamBold; FloatBtn.AutoButtonColor = false
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1,0)
local fbStroke = Instance.new("UIStroke", FloatBtn); fbStroke.Color = C.stroke; fbStroke.Thickness = 1

local draggingBtn, dragStartBtn, startPosBtn, btnMoved = false, nil, nil, false
FloatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingBtn = true; btnMoved = false
        dragStartBtn = input.Position; startPosBtn = FloatBtn.Position
    end
end)
FloatBtn.InputChanged:Connect(function(input)
    if draggingBtn and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        if input.UserInputState == Enum.UserInputState.End then
            draggingBtn = false
            if not btnMoved then MainFrame.Visible = not MainFrame.Visible end
            return
        end
        local delta = input.Position - dragStartBtn
        if delta.Magnitude > 5 then btnMoved = true end
        FloatBtn.Position = UDim2.new(startPosBtn.X.Scale, startPosBtn.X.Offset + delta.X, startPosBtn.Y.Scale, startPosBtn.Y.Offset + delta.Y)
    end
end)

-- MAIN WINDOW
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"; MainFrame.Size = UDim2.fromOffset(520,380)
MainFrame.Position = UDim2.new(0.5,-260,0.5,-190)
MainFrame.BackgroundColor3 = C.bg; MainFrame.BorderSizePixel = 0
MainFrame.Visible = false; MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0,12)
local mainStroke = Instance.new("UIStroke", MainFrame); mainStroke.Color = C.stroke; mainStroke.Thickness = 1

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"; TitleBar.Size = UDim2.new(1,0,0,40)
TitleBar.BackgroundColor3 = C.panel; TitleBar.BorderSizePixel = 0
TitleBar.Active = true; TitleBar.Draggable = true; TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0,12)
local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1,0,0,12); titleFix.Position = UDim2.new(0,0,1,-12)
titleFix.BackgroundColor3 = C.panel; titleFix.BorderSizePixel = 0; titleFix.Parent = TitleBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.BackgroundTransparency = 1; TitleLbl.Size = UDim2.new(1,-44,1,0)
TitleLbl.Position = UDim2.new(0,14,0,0); TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 15; TitleLbl.TextColor3 = C.accent
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "Block Spin | RDT-610"; TitleLbl.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(26,26); CloseBtn.Position = UDim2.new(1,-34,0,7)
CloseBtn.BackgroundColor3 = C.red; CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1); CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1,0)
CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

local TabHolder = Instance.new("Frame")
TabHolder.Name = "TabHolder"; TabHolder.Size = UDim2.new(0,120,1,-40)
TabHolder.Position = UDim2.new(0,0,0,40)
TabHolder.BackgroundColor3 = C.panel; TabHolder.BorderSizePixel = 0
TabHolder.Parent = MainFrame
local tabList = Instance.new("UIListLayout", TabHolder); tabList.Padding = UDim.new(0,5); tabList.SortOrder = Enum.SortOrder.LayoutOrder
local tabPad = Instance.new("UIPadding", TabHolder); tabPad.PaddingTop = UDim.new(0,6); tabPad.PaddingLeft = UDim.new(0,6); tabPad.PaddingRight = UDim.new(0,6)

local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"; Content.Size = UDim2.new(1,-120,1,-40)
Content.Position = UDim2.new(0,120,0,40)
Content.BackgroundTransparency = 1; Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4; Content.ScrollBarImageColor3 = C.accent
Content.CanvasSize = UDim2.new(0,0,0,0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = MainFrame
local contentPad = Instance.new("UIPadding", Content); contentPad.PaddingTop = UDim.new(0,8); contentPad.PaddingBottom = UDim.new(0,8); contentPad.PaddingLeft = UDim.new(0,8); contentPad.PaddingRight = UDim.new(0,8)
local contentList = Instance.new("UIListLayout", Content); contentList.Padding = UDim.new(0,6); contentList.SortOrder = Enum.SortOrder.LayoutOrder

-- UI BUILDERS
local function makeTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name; btn.Size = UDim2.new(1,0,0,36)
    btn.BackgroundColor3 = C.card; btn.Text = icon .. " " .. name
    btn.TextColor3 = C.dim; btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false; btn.Parent = TabHolder
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    local bar = Instance.new("Frame")
    bar.Name = "TabBar"; bar.Size = UDim2.new(0,3,0,18)
    bar.Position = UDim2.new(0,0,0.5,-9)
    bar.BackgroundColor3 = C.accent; bar.BorderSizePixel = 0
    bar.Visible = false; bar.Parent = btn
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)
    local holder = Instance.new("Frame")
    holder.Name = "TabContent_" .. name
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(1,0,0,0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.Visible = false; holder.Parent = Content
    local hl = Instance.new("UIListLayout", holder); hl.Padding = UDim.new(0,6); hl.SortOrder = Enum.SortOrder.LayoutOrder
    btn.MouseButton1Click:Connect(function()
        for _,c in ipairs(Content:GetChildren()) do if c:IsA("Frame") then c.Visible = false end end
        holder.Visible = true
        for _,b in ipairs(TabHolder:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = C.card; b.TextColor3 = C.dim
                local sb = b:FindFirstChild("TabBar"); if sb then sb.Visible = false end
            end
        end
        btn.BackgroundColor3 = C.cardHover; btn.TextColor3 = C.text; bar.Visible = true
    end)
    return holder
end

local function makeSection(parent, title)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,0,0,24)
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextColor3 = C.accent; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = title; lbl.Parent = parent
    return lbl
end

local function makeToggle(parent, title, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,34); row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0; row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-74,1,0)
    lbl.Position = UDim2.new(0,12,0,0); lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13; lbl.TextColor3 = C.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = title; lbl.Parent = row
    local tog = Instance.new("TextButton")
    tog.Size = UDim2.fromOffset(42,22); tog.Position = UDim2.new(1,-54,0.5,-11)
    tog.BackgroundColor3 = default and C.green or C.cardHover
    tog.Text = ""; tog.AutoButtonColor = false; tog.Parent = row
    Instance.new("UICorner", tog).CornerRadius = UDim.new(1,0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16,16)
    knob.Position = default and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0
    knob.Parent = tog
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    local state = default
    tog.MouseButton1Click:Connect(function()
        state = not state
        pcall(function()
            local t1 = TweenService:Create(tog, TweenInfo.new(0.18), {BackgroundColor3 = state and C.green or C.cardHover})
            local t2 = TweenService:Create(knob, TweenInfo.new(0.18), {Position = state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)})
            t1:Play(); t2:Play()
        end)
        pcall(cb, state)
    end)
end

local function makeSlider(parent, title, min, max, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,0,0,46); row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0; row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-74,0,16)
    lbl.Position = UDim2.new(0,12,0,6); lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13; lbl.TextColor3 = C.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = title; lbl.Parent = row
    local val = Instance.new("TextLabel")
    val.BackgroundTransparency = 1; val.Size = UDim2.fromOffset(52,16)
    val.Position = UDim2.new(1,-64,0,6); val.Font = Enum.Font.GothamBold
    val.TextSize = 13; val.TextColor3 = C.accent
    val.Text = tostring(default); val.Parent = row
    local bar = Instance.new("Frame")
    bar.Name = "SliderBar"; bar.Size = UDim2.new(1,-24,0,6)
    bar.Position = UDim2.new(0,12,0,28)
    bar.BackgroundColor3 = C.cardHover; bar.BorderSizePixel = 0
    bar.Active = true; bar.Parent = row
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((default-min)/(max-min),0,1),0,1,0)
    fill.BackgroundColor3 = C.blue; fill.BorderSizePixel = 0; fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14,14)
    knob.AnchorPoint = Vector2.new(0.5,0.5)
    knob.Position = UDim2.new(math.clamp((default-min)/(max-min),0,1),0,0.5,0)
    knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0
    knob.ZIndex = 3; knob.Parent = bar
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    local dragging = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local cur = math.floor(min + rel*(max-min) + 0.5)
        fill.Size = UDim2.new(rel,0,1,0)
        knob.Position = UDim2.new(rel,0,0.5,0)
        val.Text = tostring(cur)
        pcall(cb, cur)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromX(i.Position.X)
        end
    end)
    bar.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            if i.UserInputState == Enum.UserInputState.End then dragging = false; return end
            setFromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            if i.UserInputState == Enum.UserInputState.End then dragging = false; return end
            setFromX(i.Position.X)
        end
    end)
end

local function makeButton(parent, title, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,34); btn.BackgroundColor3 = C.card
    btn.Text = title; btn.TextColor3 = C.text; btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold; btn.BorderSizePixel = 0
    btn.AutoButtonColor = false; btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    local bs = Instance.new("UIStroke", btn); bs.Color = C.stroke; bs.Thickness = 1
    btn.MouseButton1Click:Connect(function() pcall(cb) end)
end

-- NOTIFY
local notifyHolder = Instance.new("Frame")
notifyHolder.Size = UDim2.new(0,260,0,0)
notifyHolder.Position = UDim2.new(0.5,-130,0,10)
notifyHolder.BackgroundTransparency = 1
notifyHolder.AutomaticSize = Enum.AutomaticSize.Y
notifyHolder.Parent = ScreenGui
local notifyList = Instance.new("UIListLayout", notifyHolder); notifyList.Padding = UDim.new(0,6)

local function notify(t, c)
    local n = Instance.new("Frame")
    n.Size = UDim2.new(1,0,0,40); n.BackgroundColor3 = C.panel
    n.BorderSizePixel = 0; n.BackgroundTransparency = 1; n.Parent = notifyHolder
    Instance.new("UICorner", n).CornerRadius = UDim.new(0,8)
    local ns = Instance.new("UIStroke", n); ns.Color = C.accent; ns.Thickness = 1; ns.Transparency = 1
    local tl = Instance.new("TextLabel")
    tl.BackgroundTransparency = 1; tl.Size = UDim2.new(1,-16,1,0)
    tl.Position = UDim2.new(0,8,0,0); tl.Font = Enum.Font.GothamBold
    tl.TextSize = 12; tl.TextColor3 = C.text
    tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextTransparency = 1
    tl.TextWrapped = true; tl.Text = t .. " - " .. c; tl.Parent = n
    pcall(function()
        TweenService:Create(n, TweenInfo.new(0.25), {BackgroundTransparency=0}):Play()
        TweenService:Create(ns, TweenInfo.new(0.25), {Transparency=0.2}):Play()
        TweenService:Create(tl, TweenInfo.new(0.25), {TextTransparency=0}):Play()
    end)
    task.delay(3.5, function()
        if n.Parent then
            pcall(function()
                TweenService:Create(n, TweenInfo.new(0.4), {BackgroundTransparency=1}):Play()
                TweenService:Create(ns, TweenInfo.new(0.4), {Transparency=1}):Play()
                TweenService:Create(tl, TweenInfo.new(0.4), {TextTransparency=1}):Play()
            end)
            task.wait(0.5)
            if n.Parent then n:Destroy() end
        end
    end)
end

local MainTab = makeTab("الرئيسية","H")
local DisplayTab = makeTab("العرض","E")
local CarsTab = makeTab("السيارات","C")
local SettingsTab = makeTab("الإعدادات","S")
MainTab.Visible = true

notify("RDT-610","تم تحميل الواجهة 1A/3")
-- MOVEMENT
local spConn, magConn; local bv, bg, flyOn = nil, nil, false
local function togSpeed(v)
    if v then
        if not spConn then spConn=RunService.Heartbeat:Connect(function()
            local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed=16*cfg.speedMultiplier end) end
        end) end
    else
        if spConn then spConn:Disconnect(); spConn=nil end
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=16 end
    end
end
local function togJump(v)
    local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.JumpPower=v and 100 or 50 end
end
local function togMagnet(v)
    if v then
        if not magConn then magConn=RunService.Heartbeat:Connect(function()
            local c=LP.Character; if not c then return end
            local r=c:FindFirstChild("HumanoidRootPart"); if not r then return end
            for _,i in ipairs(WS:GetDescendants()) do
                if i:IsA("Tool") and i:FindFirstChild("Handle") then
                    if (i.Handle.Position-r.Position).Magnitude<=20 then
                        pcall(function() i.Parent=LP.Backpack; task.wait(0.1); c.Humanoid:EquipTool(i) end); break
                    end
                end
            end
        end) end
    else if magConn then magConn:Disconnect(); magConn=nil end end
end
local function togFly(v)
    flyOn=v; local c=LP.Character; if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid"); local r=c:FindFirstChild("HumanoidRootPart")
    if not h or not r then return end
    if v then
        h:ChangeState(Enum.HumanoidStateType.Physics)
        bv=Instance.new("LinearVelocity"); bv.MaxForce=1e5; bv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector; bv.Parent=r
        bg=Instance.new("AngularVelocity"); bg.MaxTorque=1e5; bg.AngularVelocityConstraintMode=Enum.AngularVelocityConstraintMode.Axis; bg.Parent=r
    else
        h:ChangeState(Enum.HumanoidStateType.Landed)
        if bv then bv:Destroy() end; if bg then bg:Destroy() end; bv,bg=nil,nil
    end
end
RunService.Heartbeat:Connect(function()
    if not flyOn or not bv or not bg then return end
    local cam=workspace.CurrentCamera; local dir=Vector3.new(0,0,0)
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir=dir+cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir=dir-cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir=dir-cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir=dir+cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir=dir+Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir=dir-Vector3.new(0,1,0) end
    bv.VectorVelocity=dir.Magnitude>0 and dir.Unit*60 or Vector3.new(0,0,0)
end)
LP.CharacterAdded:Connect(function() if flyOn then togFly(false); task.wait(1); togFly(true) end end)

-- NOCLIP
local depth=20; local undergroundOn=false; local savedCFrame,baseY,noclipConn,lockConn,savedCollide=nil,nil,nil,nil,{}
local function setDepth(n) depth=math.clamp(math.floor(n+0.5),0,100); if undergroundOn and savedCFrame then baseY=savedCFrame.Position.Y-depth end end
local function stopUnderground(restore)
    if noclipConn then noclipConn:Disconnect(); noclipConn=nil end; if lockConn then lockConn:Disconnect(); lockConn=nil end
    local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart")
    if restore and undergroundOn and c then for p,can in pairs(savedCollide) do if p and p.Parent then p.CanCollide=can end end; if r and savedCFrame then r.AssemblyLinearVelocity=Vector3.zero; r.CFrame=savedCFrame end end
    savedCollide={}; savedCFrame,baseY=nil,nil; undergroundOn=false
end
local function startUnderground()
    local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); if not r or undergroundOn then return end
    undergroundOn=true; savedCFrame=r.CFrame; baseY=savedCFrame.Position.Y-depth; setmetatable(savedCollide,{__mode="k"})
    for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then savedCollide[p]=p.CanCollide end end
    for p in pairs(savedCollide) do if p and p.Parent then p.CanCollide=false end end
    local lv=Instance.new("LinearVelocity"); lv.MaxForce=1e4; lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector; lv.VectorVelocity=Vector3.new(0,-10,0); lv.Parent=r
    task.delay(depth/10,function() if lv and lv.Parent then lv:Destroy() end end)
    noclipConn=RunService.Stepped:Connect(function() local cur=LP.Character; if not cur then return end; for _,p in ipairs(cur:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end)
    lockConn=RunService.Heartbeat:Connect(function() local cur=LP.Character; local rr=cur and cur:FindFirstChild("HumanoidRootPart"); if not rr then return end; local cf=rr.CFrame; local dy=cf.Position.Y-baseY; if math.abs(dy)>0.05 then rr.CFrame=cf-Vector3.new(0,dy,0) end; local v=rr.AssemblyLinearVelocity; rr.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z) end)
end
LP.CharacterAdded:Connect(function() if undergroundOn then stopUnderground(false) end end)

notify("RDT-610","تم تحميل الحركة و NoClip 1B/3")
local spConn, magConn; local bv, bg, flyOn = nil, nil, false
local function togSpeed(v)
    if v then
        if not spConn then spConn=RunService.Heartbeat:Connect(function()
            local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed=16*cfg.speedMultiplier end) end
        end) end
    else
        if spConn then spConn:Disconnect(); spConn=nil end
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=16 end
    end
end
local function togJump(v)
    local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.JumpPower=v and 100 or 50 end
end
local function togMagnet(v)
    if v then
        if not magConn then magConn=RunService.Heartbeat:Connect(function()
            local c=LP.Character; if not c then return end
            local r=c:FindFirstChild("HumanoidRootPart"); if not r then return end
            for _,i in ipairs(WS:GetDescendants()) do
                if i:IsA("Tool") and i:FindFirstChild("Handle") then
                    if (i.Handle.Position-r.Position).Magnitude<=20 then
                        pcall(function() i.Parent=LP.Backpack; task.wait(0.1); c.Humanoid:EquipTool(i) end); break
                    end
                end
            end
        end) end
    else if magConn then magConn:Disconnect(); magConn=nil end end
end
local function togFly(v)
    flyOn=v; local c=LP.Character; if not c then return end
    local h=c:FindFirstChildOfClass("Humanoid"); local r=c:FindFirstChild("HumanoidRootPart")
    if not h or not r then return end
    if v then
        h:ChangeState(Enum.HumanoidStateType.Physics)
        bv=Instance.new("LinearVelocity"); bv.MaxForce=1e5; bv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector; bv.Parent=r
        bg=Instance.new("AngularVelocity"); bg.MaxTorque=1e5; bg.AngularVelocityConstraintMode=Enum.AngularVelocityConstraintMode.Axis; bg.Parent=r
    else
        h:ChangeState(Enum.HumanoidStateType.Landed)
        if bv then bv:Destroy() end; if bg then bg:Destroy() end; bv,bg=nil,nil
    end
end
RunService.Heartbeat:Connect(function()
    if not flyOn or not bv or not bg then return end
    local cam=workspace.CurrentCamera; local dir=Vector3.new(0,0,0)
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir=dir+cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir=dir-cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir=dir-cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir=dir+cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir=dir+Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir=dir-Vector3.new(0,1,0) end
    bv.VectorVelocity=dir.Magnitude>0 and dir.Unit*60 or Vector3.new(0,0,0)
end)
LP.CharacterAdded:Connect(function() if flyOn then togFly(false); task.wait(1); togFly(true) end end)

local depth=20; local undergroundOn=false; local savedCFrame,baseY,noclipConn,lockConn,savedCollide=nil,nil,nil,nil,{}
local function setDepth(n) depth=math.clamp(math.floor(n+0.5),0,100); if undergroundOn and savedCFrame then baseY=savedCFrame.Position.Y-depth end end
local function stopUnderground(restore)
    if noclipConn then noclipConn:Disconnect(); noclipConn=nil end; if lockConn then lockConn:Disconnect(); lockConn=nil end
    local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart")
    if restore and undergroundOn and c then for p,can in pairs(savedCollide) do if p and p.Parent then p.CanCollide=can end end; if r and savedCFrame then r.AssemblyLinearVelocity=Vector3.zero; r.CFrame=savedCFrame end end
    savedCollide={}; savedCFrame,baseY=nil,nil; undergroundOn=false
end
local function startUnderground()
    local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); if not r or undergroundOn then return end
    undergroundOn=true; savedCFrame=r.CFrame; baseY=savedCFrame.Position.Y-depth; setmetatable(savedCollide,{__mode="k"})
    for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then savedCollide[p]=p.CanCollide end end
    for p in pairs(savedCollide) do if p and p.Parent then p.CanCollide=false end end
    local lv=Instance.new("LinearVelocity"); lv.MaxForce=1e4; lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector; lv.VectorVelocity=Vector3.new(0,-10,0); lv.Parent=r
    task.delay(depth/10,function() if lv and lv.Parent then lv:Destroy() end end)
    noclipConn=RunService.Stepped:Connect(function() local cur=LP.Character; if not cur then return end; for _,p in ipairs(cur:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end)
    lockConn=RunService.Heartbeat:Connect(function() local cur=LP.Character; local rr=cur and cur:FindFirstChild("HumanoidRootPart"); if not rr then return end; local cf=rr.CFrame; local dy=cf.Position.Y-baseY; if math.abs(dy)>0.05 then rr.CFrame=cf-Vector3.new(0,dy,0) end; local v=rr.AssemblyLinearVelocity; rr.AssemblyLinearVelocity=Vector3.new(v.X,0,v.Z) end)
end
LP.CharacterAdded:Connect(function() if undergroundOn then stopUnderground(false) end end)

local rainbowColors=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(0.17,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(0.33,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(0.67,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(0.83,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))})
local circleGui,circleFrame,gradient,circleConn
local function createCircle()
    if circleGui then return end
    circleGui=Instance.new("ScreenGui"); circleGui.Name="RDT_Circle"; circleGui.IgnoreGuiInset=true; circleGui.ResetOnSpawn=false; circleGui.Parent=guiParent
    circleFrame=Instance.new("Frame"); circleFrame.AnchorPoint=Vector2.new(0.5,0.5); circleFrame.Position=UDim2.fromScale(0.5,0.5); circleFrame.Size=UDim2.fromOffset(cfg.aimFov,cfg.aimFov); circleFrame.BackgroundTransparency=1; circleFrame.Parent=circleGui
    Instance.new("UICorner",circleFrame).CornerRadius=UDim.new(1,0); local st=Instance.new("UIStroke"); st.Thickness=2; st.Color=Color3.new(1,1,1); st.Parent=circleFrame
    gradient=Instance.new("UIGradient"); gradient.Color=rainbowColors; gradient.Parent=st; circleConn=RunService.RenderStepped:Connect(function(dt) gradient.Rotation=(gradient.Rotation+60*dt)%360 end)
end
local function destroyCircle() if circleConn then circleConn:Disconnect(); circleConn=nil end; if circleGui then circleGui:Destroy() end; circleGui,circleFrame,gradient=nil,nil,nil end
local whitelist={}; local function toggleWL(plr) whitelist[plr]=not whitelist[plr] end
local aimGui,aimLine,aimConn,aimGradient; local aimTarget,aimEnabled,aimPredictedPos=nil,false,nil
local function getTarget()
    local cam=workspace.CurrentCamera; local myRoot=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not cam or not myRoot then return nil end
    local center=cam.ViewportSize/2; local radius=cfg.aimFov/2; local bp,bd,bl,bw=nil,500,nil,nil
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Character and not whitelist[plr] then
            local head=plr.Character:FindFirstChild("Head"); local hum=plr.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health>0 then
                local dist=(head.Position-myRoot.Position).Magnitude; if dist<=bd then
                    local root=plr.Character:FindFirstChild("HumanoidRootPart"); local vel=root and root.AssemblyLinearVelocity or Vector3.zero
                    local predicted=head.Position+vel*(dist/cfg.bulletSpeed); local pos,onScreen=cam:WorldToViewportPoint(predicted)
                    if onScreen and pos.Z>0 then local p=Vector2.new(pos.X,pos.Y); if (p-center).Magnitude<=radius then bp,bd,bl,bw=p,dist,plr,predicted end end
                end
            end
        end
    end; return bp,center,bl,bw
end
local function startAim()
    aimEnabled=true; if aimGui then return end; aimGui=Instance.new("ScreenGui"); aimGui.Name="RDT_AimLine"; aimGui.IgnoreGuiInset=true; aimGui.ResetOnSpawn=false; aimGui.Parent=guiParent
    aimLine=Instance.new("Frame"); aimLine.AnchorPoint=Vector2.new(0.5,0.5); aimLine.BorderSizePixel=0; aimLine.Visible=false; aimLine.Parent=aimGui; aimGradient=Instance.new("UIGradient"); aimGradient.Color=rainbowColors; aimGradient.Parent=aimLine
    aimConn=RunService.RenderStepped:Connect(function() local target,center,plr,wp=getTarget(); if target then local delta=target-center; aimLine.Size=UDim2.fromOffset(delta.Magnitude,2); aimLine.Position=UDim2.fromOffset(center.X+delta.X/2,center.Y+delta.Y/2); aimLine.Rotation=math.deg(math.atan2(delta.Y,delta.X)); aimLine.Visible=true; aimGradient.Rotation=aimLine.Rotation; aimTarget=plr; aimPredictedPos=wp else aimLine.Visible=false; aimTarget=nil; aimPredictedPos=nil end end)
end
local function stopAim() aimEnabled=false; if aimConn then aimConn:Disconnect(); aimConn=nil end; if aimGui then aimGui:Destroy() end; aimGui,aimLine,aimGradient,aimTarget=nil,nil,nil,nil end
UIS.InputBegan:Connect(function(input,processed)
    if processed or not aimEnabled or not aimPredictedPos then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        local cam=workspace.CurrentCamera; if cam then cam.CFrame=cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position,aimPredictedPos),cfg.aimSmooth) end
        if aimTarget then fire("Attack",aimTarget,{Damage=cfg.damageValue,Type="Melee"}) end
    end
end)
local combatConn,lastAttackTime=nil,0
local function startCombat()
    if combatConn then return end; combatConn=RunService.Heartbeat:Connect(function()
        local c=LP.Character; if not c then return end; local r=c:FindFirstChild("HumanoidRootPart"); if not r then return end
        if cfg.killAuraOn or cfg.autoAttackOn then
            local now=tick(); if now-lastAttackTime<cfg.killDelay then return end
            for _,plr in ipairs(Players:GetPlayers()) do
                if plr~=LP and plr.Character and not whitelist[plr] then
                    local pr=plr.Character:FindFirstChild("HumanoidRootPart"); local ph=plr.Character:FindFirstChildOfClass("Humanoid")
                    if pr and ph and ph.Health>0 and (pr.Position-r.Position).Magnitude<=cfg.killRange then
                        fire("Attack",plr,{Damage=cfg.damageValue,Type="Melee"}); lastAttackTime=now; break
                    end
                end
            end
        end
    end)
end
local function stopCombat() if combatConn then combatConn:Disconnect(); combatConn=nil end end

notify("RDT-610","تم تحميل القتال والحركة 2/3")
local carConn, carNoclipApplied = nil, false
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
        if not v or not s then carNoclipApplied = false; return end
        if cfg.carFlyOn then
            local vf = s:FindFirstChild("FlyForce")
            if not vf then
                vf = Instance.new("VectorForce"); vf.Name = "FlyForce"
                vf.Force = Vector3.new(0, workspace.Gravity * s.AssemblyMass, 0)
                vf.Attachment0 = s:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", s); vf.Parent = s
            end
        else
            local vf = s:FindFirstChild("FlyForce"); if vf then vf:Destroy() end
        end
        if cfg.carNoclip and not carNoclipApplied then
            for _, part in ipairs(v:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
            carNoclipApplied = true
        elseif not cfg.carNoclip then carNoclipApplied = false end
        if cfg.carSpeed > 0 and s.MaxSpeed ~= cfg.carSpeed then s.MaxSpeed = cfg.carSpeed end
    end)
end
local function stopCar() if carConn then carConn:Disconnect(); carConn = nil end end

local espObjs = {}, espConn
local lastESPUpdate = 0
local function createESP(plr)
    local top = Instance.new("BillboardGui"); top.Name = "ESP_" .. plr.Name; top.AlwaysOnTop = true; top.Size = UDim2.fromOffset(200,80); top.StudsOffset = Vector3.new(0,3,0); top.MaxDistance = 2000; top.Enabled = false; top.Parent = guiParent
    local name = Instance.new("TextLabel"); name.BackgroundTransparency = 1; name.Size = UDim2.new(1,0,0,20); name.Font = Enum.Font.GothamBold; name.TextSize = 14; name.TextColor3 = Color3.new(1,1,1); name.TextStrokeTransparency = 0.3; name.Text = plr.Name; name.Parent = top
    local hb = Instance.new("Frame"); hb.Size = UDim2.new(1,0,0,8); hb.Position = UDim2.new(0,0,0,22); hb.BackgroundColor3 = Color3.fromRGB(50,50,50); hb.Parent = top; Instance.new("UICorner", hb).CornerRadius = UDim.new(0,4)
    local hf = Instance.new("Frame"); hf.Size = UDim2.new(1,0,1,0); hf.BackgroundColor3 = Color3.fromRGB(0,255,0); hf.Parent = hb; Instance.new("UICorner", hf).CornerRadius = UDim.new(0,4)
    local dl = Instance.new("TextLabel"); dl.BackgroundTransparency = 1; dl.Size = UDim2.new(1,0,0,18); dl.Position = UDim2.new(0,0,0,32); dl.Font = Enum.Font.GothamBold; dl.TextSize = 12; dl.TextColor3 = Color3.fromRGB(200,200,200); dl.TextStrokeTransparency = 0.3; dl.Text = ""; dl.Parent = top
    return {top = top, name = name, hf = hf, dl = dl}
end
local function updateESP()
    local now = tick(); if now - lastESPUpdate < 0.1 then return end; lastESPUpdate = now
    local myR = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local c = plr.Character; local h = c and c:FindFirstChild("Head"); local r = c and c:FindFirstChild("HumanoidRootPart"); local hum = c and c:FindFirstChildOfClass("Humanoid")
            if h and r and hum then
                local e = espObjs[plr]; if not e then e = createESP(plr); espObjs[plr] = e end; e.top.Adornee = h; e.top.Enabled = cfg.espPlayers
                e.name.Visible = cfg.espNames; e.name.Text = plr.Name
                if cfg.espHealth then local pct = math.clamp(hum.Health / math.max(hum.MaxHealth,1),0,1); e.hf.Size = UDim2.new(pct,0,1,0); e.hf.BackgroundColor3 = pct > 0.5 and Color3.fromRGB(0,255,0) or pct > 0.25 and Color3.fromRGB(255,200,0) or Color3.fromRGB(255,0,0); e.hf.Parent.Visible = true else e.hf.Parent.Visible = false end
                if cfg.espDistance and myR then local d = (r.Position - myR.Position).Magnitude; e.dl.Text = string.format("[%.0f M]", d * 0.28); e.dl.Visible = true else e.dl.Visible = false end
            elseif espObjs[plr] then espObjs[plr].top.Enabled = false end
        end
    end
end
local function refreshESP()
    if cfg.espPlayers or cfg.espNames or cfg.espDistance or cfg.espHealth then
        if not espConn then espConn = RunService.Heartbeat:Connect(updateESP) end
    else
        if espConn then espConn:Disconnect(); espConn = nil end
        for _, e in pairs(espObjs) do e.top:Destroy() end; espObjs = {}
    end
end
Players.PlayerRemoving:Connect(function(plr) local e = espObjs[plr]; if e then e.top:Destroy(); espObjs[plr] = nil end end)

local skipConn
local function hidePopup(f)
    if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then f.Visible = false end
end
local function processGui(g)
    if g.Name:find("Shop") or g.Name:find("Box") or g.Name:find("Store") or g.Name:find("Buy") or g.Name:find("Open") or g.Name:find("Reward") or g.Name:find("Prize") or g.Name:find("Spin") then
        g.DescendantAdded:Connect(hidePopup)
        for _, f in ipairs(g:GetDescendants()) do hidePopup(f) end
    end
end
local function startSkip()
    if skipConn then return end
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do processGui(g) end
    skipConn = LP.PlayerGui.ChildAdded:Connect(processGui)
end
local function stopSkip() if skipConn then skipConn:Disconnect(); skipConn = nil end end

makeSection(MainTab, "الحركة")
makeToggle(MainTab, "السرعة", cfg.speedOn, function(v) cfg.speedOn=v; if v then togSpeed(true) else togSpeed(false) end end)
makeSlider(MainTab, "مضاعف السرعة", 1, 5, cfg.speedMultiplier, function(v) cfg.speedMultiplier=v end)
makeToggle(MainTab, "القفز العالي", cfg.jumpOn, function(v) cfg.jumpOn=v; togJump(v) end)
makeToggle(MainTab, "المغناطيس", cfg.magnetOn, function(v) cfg.magnetOn=v; if v then togMagnet(true) else togMagnet(false) end end)
makeToggle(MainTab, "طيران اللاعب", cfg.flyOn, function(v) cfg.flyOn=v; togFly(v) end)
makeToggle(MainTab, "تحديد المسافة (Noclip)", cfg.noclipOn, function(v) cfg.noclipOn=v; if v then startUnderground() else stopUnderground(true) end end)
makeSlider(MainTab, "عمق المسافة", 0, 100, depth, function(v) setDepth(v) end)

makeSection(MainTab, "القتال والـ Aimbot")
makeToggle(MainTab, "Aimbot", cfg.aimOn, function(v) cfg.aimOn=v; if v then startAim() else stopAim() end end)
makeSlider(MainTab, "حجم الدائرة (FOV)", 100, 600, cfg.aimFov, function(v) cfg.aimFov=v; if circleFrame then circleFrame.Size=UDim2.fromOffset(v,v) end end)
makeSlider(MainTab, "نعومة التصويب", 1, 10, math.floor(cfg.aimSmooth*10+0.5), function(v) cfg.aimSmooth=v/10 end)
makeToggle(MainTab, "Kill Aura", cfg.killAuraOn, function(v) cfg.killAuraOn=v; if v then startCombat() else stopCombat() end end)
makeSlider(MainTab, "مدى Kill Aura", 5, 50, cfg.killRange, function(v) cfg.killRange=v end)
makeToggle(MainTab, "ضرب تلقائي", cfg.autoAttackOn, function(v) cfg.autoAttackOn=v; if v then startCombat() else stopCombat() end end)
makeSlider(MainTab, "تأخير الضرب", 1, 20, math.floor(cfg.killDelay*10+0.5), function(v) cfg.killDelay=v/10 end)

makeSection(DisplayTab, "ESP")
makeToggle(DisplayTab, "إظهار اللاعبين", cfg.espPlayers, function(v) cfg.espPlayers=v; refreshESP() end)
makeToggle(DisplayTab, "الأسماء", cfg.espNames, function(v) cfg.espNames=v; refreshESP() end)
makeToggle(DisplayTab, "المسافة", cfg.espDistance, function(v) cfg.espDistance=v; refreshESP() end)
makeToggle(DisplayTab, "الصحة", cfg.espHealth, function(v) cfg.espHealth=v; refreshESP() end)

makeSection(CarsTab, "السيارات")
makeToggle(CarsTab, "طيران السيارة", cfg.carFlyOn, function(v) cfg.carFlyOn=v; if v then startCar() else stopCar() end end)
makeSlider(CarsTab, "ارتفاع الطيران", -50, 100, cfg.flyH, function(v) cfg.flyH=v end)
makeToggle(CarsTab, "Noclip السيارة", cfg.carNoclip, function(v) cfg.carNoclip=v; if v then startCar() else stopCar() end end)
makeSlider(CarsTab, "سرعة السيارة", 20, 200, cfg.carSpeed, function(v) cfg.carSpeed=v end)

makeSection(SettingsTab, "الإعدادات")
makeToggle(SettingsTab, "تخطي الصناديق", cfg.skipBox, function(v) cfg.skipBox=v; if v then startSkip() else stopSkip() end end)
makeToggle(SettingsTab, "Anti-AFK", cfg.antiAFK, function(v) cfg.antiAFK=v end)
makeButton(SettingsTab, "حفظ الإعدادات", function() pcall(function() writefile(CFG_FILE, Http:JSONEncode(cfg)) end); notify("تم","حُفظت الإعدادات") end)
makeButton(SettingsTab, "إعادة دخول السيرفر", function() pcall(function() if #Players:GetPlayers()<=1 then LP:Kick("Rejoining..."); task.wait(); Teleport:Teleport(game.PlaceId, LP) else Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end end) end)

task.wait(1)
if cfg.speedOn then togSpeed(true) end
if cfg.jumpOn then togJump(true) end
if cfg.magnetOn then togMagnet(true) end
if cfg.flyOn then togFly(true) end
if cfg.noclipOn then startUnderground() end
if cfg.aimOn then startAim() end
if cfg.killAuraOn or cfg.autoAttackOn then startCombat() end
if cfg.carFlyOn or cfg.carNoclip then startCar() end
if cfg.espPlayers or cfg.espNames or cfg.espDistance or cfg.espHealth then refreshESP() end
if cfg.skipBox then startSkip() end
notify("RDT-610","تم التحميل الكامل 3/3")
