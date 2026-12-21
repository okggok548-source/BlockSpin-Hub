-- ============================================
-- [1/6] INIT & CONFIG
-- ============================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "block spin | RDT-610",
    Icon = "shield",
    Author = "AERO ENGINE",
    Folder = "RDT610_Config",
    Size = UDim2.fromOffset(580, 420),
    Theme = "Dark",
    Transparent = true,
})

-- Services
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

-- Network Helper
local Send = RS:WaitForChild("Send", 10)
local function fire(action, ...)
    if Send then pcall(function() Send:FireServer(action, ...) end) end
end

-- Config State
local CFG_FILE = "rdt610.json"
local cfg = {
    circleOn=false, circleSize=300, aimOn=false, speedOn=false,
    jumpOn=false, magnetOn=true, flyOn=false, noclipOn=false,
    killAuraOn=false, killRange=15, noRecoilOn=false,
    carFlyOn=false, carBumpOn=false, carNoclipOn=false, carRepairOn=false, carLockOn=false, carSpeed=50, flyH=0,
    autoATM=false, autoDep=false, autoJan=false, autoCook=false, autoFish=false, autoFarm=false, antiAFK=false,
    espHP=false, espName=false, espDist=false, espLoot=false, skipBox=false,
    bulletSpeed=1000, damageValue=35, speedMultiplier=2
}

-- Load Config
task.spawn(function()
    pcall(function()
        if isfile and readfile and isfile(CFG_FILE) then
            local s = Http:JSONDecode(readfile(CFG_FILE))
            if type(s) == "table" then 
                for k,v in pairs(s) do if cfg[k] ~= nil then cfg[k] = v end end 
            end
        end
    end)
end)

-- Tabs Definition
local MainTab = Window:Tab({ Title = "الرئيسيه", Icon = "home" })
local DisplayTab = Window:Tab({ Title = "العرض", Icon = "eye" })
local CarsTab = Window:Tab({ Title = "السيارات", Icon = "car" })
local FarmingTab = Window:Tab({ Title = "التفريم", Icon = "tractor" })
local SettingsTab = Window:Tab({ Title = "الاعدادات", Icon = "settings" })
-- ============================================
-- [2/6] MOVEMENT LOGIC
-- ============================================
local spConn, jpConn, magConn
local bv, bg, flyOn = nil, nil, false

local function togSpeed(v)
    if v then
        if not spConn then
            spConn = RunService.Heartbeat:Connect(function()
                local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                if h then pcall(function() h.WalkSpeed = 16 * cfg.speedMultiplier end) end
            end)
        end
    else
        if spConn then spConn:Disconnect(); spConn = nil end
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 16 end
    end
end

local function togJump(v)
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.JumpPower = v and 100 or 50 end
end

local function togMagnet(v)
    if v then
        if not magConn then
            magConn = RunService.Heartbeat:Connect(function()
                local c = LP.Character; if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart"); if not r then return end
                for _,i in ipairs(WS:GetDescendants()) do
                    if i:IsA("Tool") and i:FindFirstChild("Handle") then
                        if (i.Handle.Position - r.Position).Magnitude <= 20 then
                            pcall(function() i.Parent = LP.Backpack; task.wait(0.1); c.Humanoid:EquipTool(i) end)
                            break
                        end
                    end
                end
            end)
        end
    else
        if magConn then magConn:Disconnect(); magConn = nil end
    end
end

local function togFly(v)
    flyOn = v
    local c = LP.Character; if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r then return end
    
    if v then
        h:ChangeState(Enum.HumanoidStateType.Physics)
        bv = Instance.new("LinearVelocity"); bv.MaxForce = 1e5; bv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; bv.Parent = r
        bg = Instance.new("AngularVelocity"); bg.MaxTorque = 1e5; bg.AngularVelocityConstraintMode = Enum.AngularVelocityConstraintMode.Axis; bg.Parent = r
    else
        h:ChangeState(Enum.HumanoidStateType.Landed)
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
        bv, bg = nil, nil
    end
end

RunService.Heartbeat:Connect(function()
    if not flyOn or not bv or not bg then return end
    local cam = workspace.CurrentCamera
    local dir = Vector3.new(0,0,0)
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
    bv.VectorVelocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.new(0,0,0)
end)

LP.CharacterAdded:Connect(function() 
    if flyOn then togFly(false); task.wait(1); togFly(true) end 
end)
-- ============================================
-- [3/6] COMBAT & AIM LOGIC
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

local circleGui, circleFrame, gradient, circleConn
local function createCircle()
    if circleGui then return end
    circleGui = Instance.new("ScreenGui"); circleGui.Name="RainbowCircle"; circleGui.IgnoreGuiInset=true; circleGui.ResetOnSpawn=false
    circleGui.Parent = game:GetService("CoreGui")
    circleFrame = Instance.new("Frame"); circleFrame.AnchorPoint=Vector2.new(0.5,0.5); circleFrame.Position=UDim2.fromScale(0.5,0.5)
    circleFrame.Size=UDim2.fromOffset(cfg.circleSize,cfg.circleSize); circleFrame.BackgroundTransparency=1; circleFrame.Parent=circleGui
    Instance.new("UICorner", circleFrame).CornerRadius=UDim.new(1,0)
    local stroke = Instance.new("UIStroke"); stroke.Thickness=2; stroke.Color=Color3.new(1,1,1); stroke.Parent=circleFrame
    gradient = Instance.new("UIGradient"); gradient.Color=rainbowColors; gradient.Parent=stroke
    circleConn = RunService.RenderStepped:Connect(function(dt) gradient.Rotation=(gradient.Rotation+60*dt)%360 end)
end
local function destroyCircle()
    if circleConn then circleConn:Disconnect(); circleConn=nil end
    if circleGui then circleGui:Destroy() end
    circleGui, circleFrame, gradient = nil, nil, nil
end

local whitelist = {}
local function toggleWL(plr)
    whitelist[plr]=not whitelist[plr]
end

local aimGui, aimLine, aimConn, aimGradient
local aimTarget, aimEnabled, aimPredictedPos = nil, false, nil

local function getTarget()
    local cam = workspace.CurrentCamera
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not cam or not myRoot then return nil end
    local center = cam.ViewportSize/2
    local radius = cfg.circleSize/2
    local bp, bd, bl, bw = nil, 500, nil, nil
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Character and not whitelist[plr] then
            local head = plr.Character:FindFirstChild("Head")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health>0 then
                local dist = (head.Position - myRoot.Position).Magnitude
                if dist<=bd then
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    local vel = root and root.AssemblyLinearVelocity or Vector3.zero
                    local timeToHit = dist / cfg.bulletSpeed
                    local predicted = head.Position + vel * timeToHit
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
    aimGui.Parent = game:GetService("CoreGui")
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
        if cam then 
            local targetCFrame = CFrame.new(cam.CFrame.Position, aimPredictedPos)
            cam.CFrame = cam.CFrame:Lerp(targetCFrame, 0.5)
        end
        if aimTarget then fire("Attack", aimTarget, {Damage=cfg.damageValue, Type="Melee"}) end
    end
end)

local combatConn, lastAttackTime = nil, 0
local function startCombat()
    if combatConn then return end
    combatConn = RunService.Heartbeat:Connect(function()
        local c = LP.Character; if not c then return end
        local r = c:FindFirstChild("HumanoidRootPart"); if not r then return end
        
        if cfg.killAuraOn then
            local now = tick()
            if now - lastAttackTime < 0.5 then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr~=LP and plr.Character and not whitelist[plr] then
                    local pr = plr.Character:FindFirstChild("HumanoidRootPart")
                    local ph = plr.Character:FindFirstChildOfClass("Humanoid")
                    if pr and ph and ph.Health>0 and (pr.Position-r.Position).Magnitude<=cfg.killRange then
                        fire("Attack", plr, {Damage=cfg.damageValue, Type="Melee"})
                        lastAttackTime = now
                        break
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
-- ============================================
-- [4/6] NOCLIP & VEHICLES LOGIC
-- ============================================
local depth = 20
local undergroundOn = false
local savedCFrame, baseY, noclipConn, lockConn, savedCollide = nil, nil, nil, nil, {}

local function setDepth(n)
    depth = math.clamp(math.floor(n+0.5), 0, 100)
    if undergroundOn and savedCFrame then baseY = savedCFrame.Position.Y - depth end
end

local function stopUnderground(restore)
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if lockConn then lockConn:Disconnect(); lockConn = nil end
    local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
    if restore and undergroundOn and c then
        for p, can in pairs(savedCollide) do if p and p.Parent then p.CanCollide = can end end
        if r and savedCFrame then r.AssemblyLinearVelocity = Vector3.zero; r.CFrame = savedCFrame end
    end
    savedCollide = {}; savedCFrame, baseY = nil, nil; undergroundOn = false
end

local function startUnderground()
    local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
    if not r or undergroundOn then return end
    undergroundOn = true; savedCFrame = r.CFrame; baseY = savedCFrame.Position.Y - depth
    
    setmetatable(savedCollide, {__mode = "k"})
    for _, p in ipairs(c:GetDescendants()) do 
        if p:IsA("BasePart") then savedCollide[p] = p.CanCollide end 
    end
    for p in pairs(savedCollide) do if p and p.Parent then p.CanCollide = false end end
    
    local lv = Instance.new("LinearVelocity")
    lv.MaxForce = 1e4; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    lv.VectorVelocity = Vector3.new(0, -10, 0); lv.Parent = r
    task.delay(depth / 10, function() if lv and lv.Parent then lv:Destroy() end end)
    
    noclipConn = RunService.Stepped:Connect(function()
        local currentChar = LP.Character
        if not currentChar then return end
        for _, p in ipairs(currentChar:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
    
    lockConn = RunService.Heartbeat:Connect(function()
        local currentChar = LP.Character
        local rr = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
        if not rr then return end
        local cf = rr.CFrame; local dy = cf.Position.Y - baseY
        if math.abs(dy) > 0.05 then rr.CFrame = cf - Vector3.new(0, dy, 0) end
        local v = rr.AssemblyLinearVelocity
        rr.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end)
end

LP.CharacterAdded:Connect(function() if undergroundOn then stopUnderground(false) end end)

-- Vehicles
local carConn, lastRepairTime, lastLockTime, carNoclipApplied = nil, 0, 0, false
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
                vf.Attachment0 = s:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", s)
                vf.Parent = s
            end
        else
            local vf = s:FindFirstChild("FlyForce")
            if vf then vf:Destroy() end
        end
        
        if cfg.carNoclipOn and not carNoclipApplied then
            for _, part in ipairs(v:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
            carNoclipApplied = true
        elseif not cfg.carNoclipOn then
            carNoclipApplied = false
        end
        
        if cfg.carRepairOn then
            local now = tick()
            if now - lastRepairTime > 1 then
                local hp = v:GetAttribute("Health")
                if hp and hp < (v:GetAttribute("MaxHealth") or 100) * 0.5 then fire("RepairVehicle"); lastRepairTime = now end
            end
        end
        
        if cfg.carLockOn then
            local now = tick()
            if now - lastLockTime > 5 then fire("LockVehicle", true); lastLockTime = now end
        end
        
        if cfg.carSpeed > 0 and s.MaxSpeed ~= cfg.carSpeed then s.MaxSpeed = cfg.carSpeed end
    end)
end
local function stopCar()
    if carConn then carConn:Disconnect(); carConn = nil end
end
local function summonCar()
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not r then return end
    fire("RequestVehicle", {Position = r.Position, Rotation = r.Orientation.Y})
end
-- ============================================
-- [5/6] FARMING & ESP LOGIC
-- ============================================
local farmConn, lastAction = nil, 0
local cachedATM, cachedJobs = nil, {}

local function refreshCache()
    for _, o in ipairs(WS:GetDescendants()) do
        if o.Name:lower():find("atm") or o.Name:lower():find("bank") then
            if o:IsA("BasePart") or o:FindFirstChild("HumanoidRootPart") then cachedATM = o; break end
        end
    end
    local kw = {janitor={"janitor","cleaner"}, cook={"cook","chef"}, fishing={"fish","rod"}, farming={"farm","crop"}}
    for jobName, keywords in pairs(kw) do
        for _, n in ipairs(WS:GetDescendants()) do
            if n:IsA("Model") and n:FindFirstChild("Humanoid") then
                local nm = n.Name:lower()
                for _, k in ipairs(keywords) do
                    if nm:find(k) then cachedJobs[jobName] = n; break end
                end
            end
        end
    end
end
task.spawn(refreshCache)

local function startFarm()
    if farmConn then return end
    farmConn = RunService.Heartbeat:Connect(function()
        if os.clock() - lastAction < 1 then return end
        lastAction = os.clock()
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not r then return end
        
        if cfg.autoATM and cachedATM then
            local pos = cachedATM:IsA("BasePart") and cachedATM.Position or cachedATM.HumanoidRootPart.Position
            local d = (pos - r.Position).Magnitude
            if d < 50 then
                if d > 5 then LP.Character.Humanoid:MoveTo(pos + Vector3.new(3,0,0))
                else fire("Interact", cachedATM, "Deposit"); task.wait(0.5); fire("DepositMoney") end
            end
        end
        
        if cfg.autoDep then fire("DepositMoney") end
        
        local jobs = {{n="janitor",e=cfg.autoJan}, {n="cook",e=cfg.autoCook}, {n="fishing",e=cfg.autoFish}, {n="farming",e=cfg.autoFarm}}
        for _, j in ipairs(jobs) do
            if j.e and cachedJobs[j.n] then
                local npc = cachedJobs[j.n]
                local nr = npc:FindFirstChild("HumanoidRootPart")
                if nr then
                    local d = (nr.Position - r.Position).Magnitude
                    if d < 100 then
                        if d > 5 then LP.Character.Humanoid:MoveTo(nr.Position + Vector3.new(3,0,0))
                        else fire("ApplyJob", j.n); task.wait(1); fire("StartTask", j.n) end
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
    if not game.HttpEnabled then return end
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

-- ESP
local espObjs = {}
local espConn
local function createESP(plr)
    local top = Instance.new("BillboardGui"); top.Name="ESP_"..plr.Name; top.AlwaysOnTop=true
    top.Size=UDim2.fromOffset(200,80); top.StudsOffset=Vector3.new(0,3,0); top.MaxDistance=2000
    top.Enabled=false; top.Parent = game:GetService("CoreGui")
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
local lastLootUpdate = 0
local function updateESP()
    local myR = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local now = tick()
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
                if cfg.espLoot then
                    if now - lastLootUpdate > 0.5 then
                        local tools = {}
                        local bp = plr:FindFirstChild("Backpack")
                        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t.Name) end end end
                        if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t.Name) end end end
                        e.ll.Text = #tools > 0 and "["..table.concat(tools, ", ").."]" or ""
                        lastLootUpdate = now
                    end
                    e.ll.Visible = true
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

-- SkipBox
local skipConn
local function startSkip()
    if skipConn then return end
    skipConn = LP.PlayerGui.ChildAdded:Connect(function(g)
        if g.Name:find("Shop") or g.Name:find("Box") or g.Name:find("Store") or g.Name:find("Buy") then
            g.DescendantAdded:Connect(function(f)
                if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then
                    f.Visible = false
                end
            end)
            for _, f in ipairs(g:GetDescendants()) do
                if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then
                    f.Visible = false
                end
            end
        end
    end)
end
local function stopSkip()
    if skipConn then skipConn:Disconnect(); skipConn = nil end
end
-- ============================================
-- [6/6] SAFE WINDUI BINDINGS
-- ============================================

-- Helper для безопасного создания элементов
local function SafeCreate(parent, method, args)
    if not parent then return end
    -- Пробуем стандартный метод
    if parent[method] then 
        return parent[method](parent, args) 
    end
    -- Пробуем альтернативные названия (AddToggle, AddSlider и т.д.)
    local altMethod = "Add" .. string.upper(string.sub(method, 1, 1)) .. string.sub(method, 2)
    if parent[altMethod] then 
        return parent[altMethod](parent, args) 
    end
    warn("[RDT-610] Method " .. method .. " not found in WindUI")
end

-- Main Tab
SafeCreate(MainTab, "Toggle", { Text = "Rainbow Circle", Default = cfg.circleOn, Callback = function(v) cfg.circleOn=v; if v then createCircle() else destroyCircle() end end })
SafeCreate(MainTab, "Slider", { Text = "Circle Size", Min = 150, Max = 900, Default = cfg.circleSize, Callback = function(v) cfg.circleSize=v; if circleFrame then circleFrame.Size=UDim2.fromOffset(v,v) end end })
SafeCreate(MainTab, "Toggle", { Text = "Aimbot", Default = cfg.aimOn, Callback = function(v) cfg.aimOn=v; if v then startAim() else stopAim() end end })
SafeCreate(MainTab, "Toggle", { Text = "Super Speed", Default = cfg.speedOn, Callback = function(v) cfg.speedOn=v; if v then togSpeed(true) else togSpeed(false) end end })
SafeCreate(MainTab, "Toggle", { Text = "High Jump", Default = cfg.jumpOn, Callback = function(v) cfg.jumpOn=v; if v then togJump(true) else togJump(false) end end })
SafeCreate(MainTab, "Toggle", { Text = "Player Fly", Default = cfg.flyOn, Callback = function(v) cfg.flyOn=v; togFly(v) end })
SafeCreate(MainTab, "Toggle", { Text = "Noclip/Underground", Default = cfg.noclipOn, Callback = function(v) cfg.noclipOn=v; if v then startUnderground() else stopUnderground(true) end end })
SafeCreate(MainTab, "Slider", { Text = "Depth", Min = 0, Max = 100, Default = depth, Callback = function(v) setDepth(v) end })
SafeCreate(MainTab, "Toggle", { Text = "Kill Aura", Default = cfg.killAuraOn, Callback = function(v) cfg.killAuraOn=v; if v then startCombat() else stopCombat() end end })
SafeCreate(MainTab, "Slider", { Text = "Kill Aura Range", Min = 5, Max = 50, Default = cfg.killRange, Callback = function(v) cfg.killRange=v end })
SafeCreate(MainTab, "Toggle", { Text = "No Recoil", Default = cfg.noRecoilOn, Callback = function(v) cfg.noRecoilOn=v; if v then startCombat() else stopCombat() end end })
SafeCreate(MainTab, "Toggle", { Text = "Magnet", Default = cfg.magnetOn, Callback = function(v) cfg.magnetOn=v; if v then togMagnet(true) else togMagnet(false) end end })

-- Display Tab
SafeCreate(DisplayTab, "Toggle", { Text = "HP", Default = cfg.espHP, Callback = function(v) cfg.espHP=v; refreshESP() end })
SafeCreate(DisplayTab, "Toggle", { Text = "Names", Default = cfg.espName, Callback = function(v) cfg.espName=v; refreshESP() end })
SafeCreate(DisplayTab, "Toggle", { Text = "Distance", Default = cfg.espDist, Callback = function(v) cfg.espDist=v; refreshESP() end })
SafeCreate(DisplayTab, "Toggle", { Text = "Player Loot", Default = cfg.espLoot, Callback = function(v) cfg.espLoot=v; refreshESP() end })

-- Cars Tab
SafeCreate(CarsTab, "Toggle", { Text = "Fly Vehicle", Default = cfg.carFlyOn, Callback = function(v) cfg.carFlyOn=v; if v then startCar() else stopCar() end end })
SafeCreate(CarsTab, "Slider", { Text = "Fly Height", Min = -50, Max = 100, Default = cfg.flyH, Callback = function(v) cfg.flyH=v end })
SafeCreate(CarsTab, "Toggle", { Text = "Car Bump", Default = cfg.carBumpOn, Callback = function(v) cfg.carBumpOn=v; if v then startCar() else stopCar() end end })
SafeCreate(CarsTab, "Toggle", { Text = "Car Noclip", Default = cfg.carNoclipOn, Callback = function(v) cfg.carNoclipOn=v; if v then startCar() else stopCar() end end })
SafeCreate(CarsTab, "Toggle", { Text = "Auto Lock", Default = cfg.carLockOn, Callback = function(v) cfg.carLockOn=v; if v then startCar() else stopCar() end end })
SafeCreate(CarsTab, "Toggle", { Text = "Auto Repair", Default = cfg.carRepairOn, Callback = function(v) cfg.carRepairOn=v; if v then startCar() else stopCar() end end })
SafeCreate(CarsTab, "Slider", { Text = "Car Speed", Min = 20, Max = 200, Default = cfg.carSpeed, Callback = function(v) cfg.carSpeed=v end })
SafeCreate(CarsTab, "Button", { Text = "Summon Car", Callback = function() summonCar() end })

-- Farming Tab
SafeCreate(FarmingTab, "Toggle", { Text = "Auto ATM", Default = cfg.autoATM, Callback = function(v) cfg.autoATM=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Auto Deposit", Default = cfg.autoDep, Callback = function(v) cfg.autoDep=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Auto Janitor", Default = cfg.autoJan, Callback = function(v) cfg.autoJan=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Auto Cook", Default = cfg.autoCook, Callback = function(v) cfg.autoCook=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Auto Fishing", Default = cfg.autoFish, Callback = function(v) cfg.autoFish=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Auto Farming", Default = cfg.autoFarm, Callback = function(v) cfg.autoFarm=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Toggle", { Text = "Anti-AFK", Default = cfg.antiAFK, Callback = function(v) cfg.antiAFK=v; if v then startFarm() else stopFarm() end end })
SafeCreate(FarmingTab, "Button", { Text = "Server Hop", Callback = function() serverHop() end })

-- Settings Tab
SafeCreate(SettingsTab, "Toggle", { Text = "Skip Box", Default = cfg.skipBox, Callback = function(v) cfg.skipBox=v; if v then startSkip() else stopSkip() end end })
SafeCreate(SettingsTab, "Button", { Text = "Save Config", Callback = function()
    pcall(function() writefile(CFG_FILE, Http:JSONEncode(cfg)) end)
end })
SafeCreate(SettingsTab, "Button", { Text = "Rejoin Server", Callback = function()
    pcall(function()
        if #Players:GetPlayers() <= 1 then LP:Kick("Rejoining..."); task.wait(); Teleport:Teleport(game.PlaceId, LP)
        else Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
    end)
end })
