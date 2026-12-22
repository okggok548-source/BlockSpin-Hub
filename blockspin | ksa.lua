-- ============================================
-- BLOCK SPIN RDT-610 | PART 1/3 [FIXED]
-- ============================================

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not WindUI or type(WindUI) ~= "table" then error("[RDT-610] Failed to load WindUI!") end

local Window = WindUI:CreateWindow({
    Title = "Block Spin | RDT-610", Icon = "shield", Author = "AERO",
    Folder = "RDT610_BlockSpin", Size = UDim2.fromOffset(580, 420), Theme = "Dark", Transparent = true
})

local RunService = game:GetService("RunService")
local Players = game:GetService("Players"); local LP = Players.LocalPlayer
local UIS = game:GetService("UserInputService"); local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace"); local Http = game:GetService("HttpService")
local Tween = game:GetService("TweenService"); local Teleport = game:GetService("TeleportService")
local VUser = game:GetService("VirtualUser")

local Send = RS:WaitForChild("Send", 10)
local function fire(action, ...) if Send then pcall(function() Send:FireServer(action, ...) end) end end

local CFG_FILE = "rdt610_blockspin.json"
local cfg = {
    speedOn=false, jumpOn=false, magnetOn=false, flyOn=false, noclipOn=false, speedMultiplier=2,
    aimOn=false, aimFov=300, aimSmooth=0.5, aimSilent=false,
    killAuraOn=false, killRange=20, killDelay=0.4, autoAttackOn=false,
    autoSpin=false, spinDelay=3, autoCollect=false,
    espPlayers=false, espNames=false, espDistance=false, espHealth=false,
    carFlyOn=false, carBump=false, carNoclip=false, carSpeed=50, flyH=0,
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

local MainTab = Window:Tab({Title="الرئيسية", Icon="home"})
local SpinTab = Window:Tab({Title="العجلة 🎡", Icon="disc"})
local DisplayTab = Window:Tab({Title="العرض", Icon="eye"})
local CarsTab = Window:Tab({Title="السيارات", Icon="car"})
local SettingsTab = Window:Tab({Title="الإعدادات", Icon="settings"})

-- ===== MOVEMENT =====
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

-- ===== NOCLIP / تحديد المسافة =====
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

-- ===== AIMBOT & COMBAT =====
local rainbowColors=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(0.17,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(0.33,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(0.67,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(0.83,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))})

local circleGui,circleFrame,gradient,circleConn
local function createCircle() 
    if circleGui then return end
    circleGui=Instance.new("ScreenGui"); circleGui.Name="RDT_Circle"; circleGui.IgnoreGuiInset=true; circleGui.ResetOnSpawn=false; circleGui.Parent=game:GetService("CoreGui")
    circleFrame=Instance.new("Frame"); circleFrame.AnchorPoint=Vector2.new(0.5,0.5); circleFrame.Position=UDim2.fromScale(0.5,0.5); circleFrame.Size=UDim2.fromOffset(cfg.aimFov,cfg.aimFov); circleFrame.BackgroundTransparency=1; circleFrame.Parent=circleGui
    Instance.new("UICorner",circleFrame).CornerRadius=UDim.new(1,0); local stroke=Instance.new("UIStroke"); stroke.Thickness=2; stroke.Color=Color3.new(1,1,1); stroke.Parent=circleFrame
    gradient=Instance.new("UIGradient"); gradient.Color=rainbowColors; gradient.Parent=stroke; circleConn=RunService.RenderStepped:Connect(function(dt) gradient.Rotation=(gradient.Rotation+60*dt)%360 end) 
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
                    local timeToHit=dist/cfg.bulletSpeed; local predicted=head.Position+vel*timeToHit; local pos,onScreen=cam:WorldToViewportPoint(predicted)
                    if onScreen and pos.Z>0 then local p=Vector2.new(pos.X,pos.Y); if (p-center).Magnitude<=radius then bp,bd,bl,bw=p,dist,plr,predicted end end 
                end 
            end 
        end 
    end; return bp,center,bl,bw 
end
local function startAim() 
    aimEnabled=true; if aimGui then return end; aimGui=Instance.new("ScreenGui"); aimGui.Name="RDT_AimLine"; aimGui.IgnoreGuiInset=true; aimGui.ResetOnSpawn=false; aimGui.Parent=game:GetService("CoreGui")
    aimLine=Instance.new("Frame"); aimLine.AnchorPoint=Vector2.new(0.5,0.5); aimLine.BorderSizePixel=0; aimLine.Visible=false; aimLine.Parent=aimGui; aimGradient=Instance.new("UIGradient"); aimGradient.Color=rainbowColors; aimGradient.Parent=aimLine
    aimConn=RunService.RenderStepped:Connect(function() local target,center,plr,wp=getTarget(); if target then local delta=target-center; aimLine.Size=UDim2.fromOffset(delta.Magnitude,2); aimLine.Position=UDim2.fromOffset(center.X+delta.X/2,center.Y+delta.Y/2); aimLine.Rotation=math.deg(math.atan2(delta.Y,delta.X)); aimLine.Visible=true; aimGradient.Rotation=aimLine.Rotation; aimTarget=plr; aimPredictedPos=wp else aimLine.Visible=false; aimTarget=nil; aimPredictedPos=nil end end) 
end
local function stopAim() aimEnabled=false; if aimConn then aimConn:Disconnect(); aimConn=nil end; if aimGui then aimGui:Destroy() end; aimGui,aimLine,aimGradient,aimTarget=nil,nil,nil,nil end
UIS.InputBegan:Connect(function(input,processed) 
    if processed or not aimEnabled or not aimPredictedPos then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then 
        local cam=workspace.CurrentCamera; if cam then local targetCFrame=CFrame.new(cam.CFrame.Position,aimPredictedPos); cam.CFrame=cam.CFrame:Lerp(targetCFrame,cfg.aimSmooth) end
        if aimTarget then fire("Attack",aimTarget,{Damage=cfg.damageValue,Type="Melee"}) end 
    end 
end)

local combatConn,lastAttackTime=nil,0
local function startCombat() 
    if combatConn then return end; combatConn=RunService.Heartbeat:Connect(function() 
        local c=LP.Character; if not c then return end; local r=c:FindFirstChild("HumanoidRootPart"); if not r then return end
        if cfg.killAuraOn then local now=tick(); if now-lastAttackTime<cfg.killDelay then return end; for _,plr in ipairs(Players:GetPlayers()) do if plr~=LP and plr.Character and not whitelist[plr] then local pr=plr.Character:FindFirstChild("HumanoidRootPart"); local ph=plr.Character:FindFirstChildOfClass("Humanoid"); if pr and ph and ph.Health>0 and (pr.Position-r.Position).Magnitude<=cfg.killRange then fire("Attack",plr,{Damage=cfg.damageValue,Type="Melee"}); lastAttackTime=now; break end end end end
        if cfg.autoAttackOn then local now=tick(); if now-lastAttackTime<cfg.killDelay then return end; for _,plr in ipairs(Players:GetPlayers()) do if plr~=LP and plr.Character and not whitelist[plr] then local pr=plr.Character:FindFirstChild("HumanoidRootPart"); local ph=plr.Character:FindFirstChildOfClass("Humanoid"); if pr and ph and ph.Health>0 and (pr.Position-r.Position).Magnitude<=cfg.killRange then fire("Attack",plr,{Damage=cfg.damageValue,Type="Melee"}); lastAttackTime=now; break end end end end
    end) 
end
local function stopCombat() if combatConn then combatConn:Disconnect(); combatConn=nil end end

-- ============================================
-- BLOCK SPIN RDT-610 | PART 2/3 [FIXED]
-- ============================================

-- ===== VEHICLES =====
local carConn,lastRepairTime,lastLockTime,carNoclipApplied=nil,0,0,false
local function findVehicle() local c=LP.Character; if c then local h=c:FindFirstChildOfClass("Humanoid"); if h and h.SeatPart and h.SeatPart:IsA("VehicleSeat") then return h.SeatPart.Parent,h.SeatPart end end; return nil,nil end
local function startCar() 
    if carConn then return end; carConn=RunService.Heartbeat:Connect(function() 
        local v,s=findVehicle(); if not v or not s then carNoclipApplied=false; return end
        if cfg.carFlyOn then local vf=s:FindFirstChild("FlyForce"); if not vf then vf=Instance.new("VectorForce"); vf.Name="FlyForce"; vf.Force=Vector3.new(0,workspace.Gravity*s.AssemblyMass,0); vf.Attachment0=s:FindFirstChildOfClass("Attachment") or Instance.new("Attachment",s); vf.Parent=s end else local vf=s:FindFirstChild("FlyForce"); if vf then vf:Destroy() end end
        if cfg.carNoclip and not carNoclipApplied then for _,part in ipairs(v:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false end end; carNoclipApplied=true elseif not cfg.carNoclip then carNoclipApplied=false end
        if cfg.carBump then local p=s.Position; for _,plr in ipairs(Players:GetPlayers()) do if plr~=LP and plr.Character then local pr=plr.Character:FindFirstChild("HumanoidRootPart"); if pr and (pr.Position-p).Magnitude<10 then pr.CFrame=pr.CFrame+(pr.Position-p).Unit*5 end end end end
        if cfg.carSpeed>0 and s.MaxSpeed~=cfg.carSpeed then s.MaxSpeed=cfg.carSpeed end 
    end) 
end
local function stopCar() if carConn then carConn:Disconnect(); carConn=nil end end
local function summonCar() local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not r then return end; fire("RequestVehicle",{Position=r.Position,Rotation=r.Orientation.Y}) end

-- ===== SPIN WHEEL =====
local spinConn,lastSpinTime=nil,0
local function findSpinWheel()
    for _, obj in ipairs(WS:GetDescendants()) do
        if obj:IsA("Configuration") and obj.Name == "Spin" then
            return obj
        end
    end
    return nil
end
local function startAutoSpin()
    if spinConn then return end
    spinConn = RunService.Heartbeat:Connect(function()
        local now = tick()
        if now - lastSpinTime < cfg.spinDelay then return end
        local wheel = findSpinWheel()
        if wheel then
            fire("Spin", wheel)
            lastSpinTime = now
        end
    end)
end
local function stopAutoSpin() if spinConn then spinConn:Disconnect(); spinConn=nil end end

-- ===== ESP =====
local espObjs={},espConn
local function createESP(plr) 
    local top=Instance.new("BillboardGui"); top.Name="ESP_"..plr.Name; top.AlwaysOnTop=true; top.Size=UDim2.fromOffset(200,80); top.StudsOffset=Vector3.new(0,3,0); top.MaxDistance=2000; top.Enabled=false; top.Parent=game:GetService("CoreGui")
    local name=Instance.new("TextLabel"); name.BackgroundTransparency=1; name.Size=UDim2.new(1,0,0,20); name.Font=Enum.Font.GothamBold; name.TextSize=14; name.TextColor3=Color3.new(1,1,1); name.TextStrokeTransparency=0.3; name.Text=plr.Name; name.Parent=top
    local hb=Instance.new("Frame"); hb.Size=UDim2.new(1,0,0,8); hb.Position=UDim2.new(0,0,0,22); hb.BackgroundColor3=Color3.fromRGB(50,50,50); hb.Parent=top; Instance.new("UICorner",hb).CornerRadius=UDim.new(0,4)
    local hf=Instance.new("Frame"); hf.Size=UDim2.new(1,0,1,0); hf.BackgroundColor3=Color3.fromRGB(0,255,0); hf.Parent=hb; Instance.new("UICorner",hf).CornerRadius=UDim.new(0,4)
    local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.Size=UDim2.new(1,0,0,18); dl.Position=UDim2.new(0,0,0,32); dl.Font=Enum.Font.GothamBold; dl.TextSize=12; dl.TextColor3=Color3.fromRGB(200,200,200); dl.TextStrokeTransparency=0.3; dl.Text=""; dl.Parent=top
    return {top=top,name=name,hf=hf,dl=dl} 
end
local function updateESP() 
    local myR=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for _,plr in ipairs(Players:GetPlayers()) do 
        if plr~=LP then 
            local c=plr.Character; local h=c and c:FindFirstChild("Head"); local r=c and c:FindFirstChild("HumanoidRootPart"); local hum=c and c:FindFirstChildOfClass("Humanoid")
            if h and r and hum then 
                local e=espObjs[plr]; if not e then e=createESP(plr); espObjs[plr]=e end; e.top.Adornee=h; e.top.Enabled=cfg.espPlayers
                e.name.Visible=cfg.espNames; e.name.Text=plr.Name
                if cfg.espHealth then local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1); e.hf.Size=UDim2.new(pct,0,1,0); e.hf.BackgroundColor3=pct>0.5 and Color3.fromRGB(0,255,0) or pct>0.25 and Color3.fromRGB(255,200,0) or Color3.fromRGB(255,0,0); e.hf.Parent.Visible=true else e.hf.Parent.Visible=false end
                if cfg.espDistance and myR then local d=(r.Position-myR.Position).Magnitude; e.dl.Text=string.format("[%.0f M]",d*0.28); e.dl.Visible=true else e.dl.Visible=false end
            elseif espObjs[plr] then espObjs[plr].top.Enabled=false end 
        end 
    end 
end
local function refreshESP() if cfg.espPlayers or cfg.espNames or cfg.espDistance or cfg.espHealth then if not espConn then espConn=RunService.RenderStepped:Connect(updateESP) end else if espConn then espConn:Disconnect(); espConn=nil end; for _,e in pairs(espObjs) do e.top:Destroy() end; espObjs={} end end
Players.PlayerRemoving:Connect(function(plr) local e=espObjs[plr]; if e then e.top:Destroy(); espObjs[plr]=nil end end)

-- ===== SKIP BOX =====
local skipConn
local function startSkip() 
    if skipConn then return end; skipConn=LP.PlayerGui.ChildAdded:Connect(function(g) 
        if g.Name:find("Shop") or g.Name:find("Box") or g.Name:find("Store") or g.Name:find("Buy") then 
            g.DescendantAdded:Connect(function(f) if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then f.Visible=false end end)
            for _,f in ipairs(g:GetDescendants()) do if (f:IsA("Frame") or f:IsA("ImageLabel")) and (f.Name:find("Anim") or f.Name:find("Effect") or f.Name:find("Popup")) then f.Visible=false end end 
        end 
    end) 
end
local function stopSkip() if skipConn then skipConn:Disconnect(); skipConn=nil end end

-- ============================================
-- BLOCK SPIN RDT-610 | PART 3/3 [FIXED SafeCreate]
-- ============================================

local function SafeCreate(parent, method, args)
    if not parent then return end
    if parent[method] then return parent[method](parent, args) end
    local altMethod = "Add" .. string.upper(string.sub(method, 1, 1)) .. string.sub(method, 2)
    if parent[altMethod] then return parent[altMethod](parent, args) end
end

-- ===== MAIN TAB =====
SafeCreate(MainTab, "Section", {Title="الحركة"})
SafeCreate(MainTab, "Toggle", {Text="السرعة", Default=cfg.speedOn, Callback=function(v) cfg.speedOn=v; if v then togSpeed(true) else togSpeed(false) end end})
SafeCreate(MainTab, "Slider", {Text="مضاعف السرعة", Min=1, Max=5, Default=cfg.speedMultiplier, Callback=function(v) cfg.speedMultiplier=v end})
SafeCreate(MainTab, "Toggle", {Text="القفز العالي", Default=cfg.jumpOn, Callback=function(v) cfg.jumpOn=v; togJump(v) end})
SafeCreate(MainTab, "Toggle", {Text="المغناطيس", Default=cfg.magnetOn, Callback=function(v) cfg.magnetOn=v; if v then togMagnet(true) else togMagnet(false) end end})
SafeCreate(MainTab, "Toggle", {Text="طيران اللاعب", Default=cfg.flyOn, Callback=function(v) cfg.flyOn=v; togFly(v) end})
SafeCreate(MainTab, "Toggle", {Text="تحديد المسافة (Noclip)", Default=cfg.noclipOn, Callback=function(v) cfg.noclipOn=v; if v then startUnderground() else stopUnderground(true) end end})
SafeCreate(MainTab, "Slider", {Text="عمق المسافة", Min=0, Max=100, Default=depth, Callback=function(v) setDepth(v) end})

SafeCreate(MainTab, "Section", {Title="القتال والأيم بوت"})
SafeCreate(MainTab, "Toggle", {Text="Aimbot", Default=cfg.aimOn, Callback=function(v) cfg.aimOn=v; if v then startAim() else stopAim() end end})
SafeCreate(MainTab, "Slider", {Text="حجم الدائرة (FOV)", Min=100, Max=600, Default=cfg.aimFov, Callback=function(v) cfg.aimFov=v; if circleFrame then circleFrame.Size=UDim2.fromOffset(v,v) end end})
SafeCreate(MainTab, "Slider", {Text="نعومة التصويب", Min=0.1, Max=1, Default=cfg.aimSmooth, Callback=function(v) cfg.aimSmooth=v end})
SafeCreate(MainTab, "Toggle", {Text="Kill Aura", Default=cfg.killAuraOn, Callback=function(v) cfg.killAuraOn=v; if v then startCombat() else stopCombat() end end})
SafeCreate(MainTab, "Slider", {Text="مدى Kill Aura", Min=5, Max=50, Default=cfg.killRange, Callback=function(v) cfg.killRange=v end})
SafeCreate(MainTab, "Toggle", {Text="ضرب تلقائي", Default=cfg.autoAttackOn, Callback=function(v) cfg.autoAttackOn=v; if v then startCombat() else stopCombat() end end})
SafeCreate(MainTab, "Slider", {Text="تأخير الضرب", Min=0.1, Max=2, Default=cfg.killDelay, Callback=function(v) cfg.killDelay=v end})

-- ===== SPIN TAB =====
SafeCreate(SpinTab, "Section", {Title="عجلة الحظ"})
SafeCreate(SpinTab, "Toggle", {Text="تدوير تلقائي", Default=cfg.autoSpin, Callback=function(v) cfg.autoSpin=v; if v then startAutoSpin() else stopAutoSpin() end end})
SafeCreate(SpinTab, "Slider", {Text="تأخير التدوير", Min=1, Max=10, Default=cfg.spinDelay, Callback=function(v) cfg.spinDelay=v end})
SafeCreate(SpinTab, "Toggle", {Text="جمع تلقائي", Default=cfg.autoCollect, Callback=function(v) cfg.autoCollect=v end})
SafeCreate(SpinTab, "Button", {Text="تدوير يدوي", Callback=function() fire("Spin", findSpinWheel()) end})

-- ===== DISPLAY TAB =====
SafeCreate(DisplayTab, "Section", {Title="ESP"})
SafeCreate(DisplayTab, "Toggle", {Text="إظهار اللاعبين", Default=cfg.espPlayers, Callback=function(v) cfg.espPlayers=v; refreshESP() end})
SafeCreate(DisplayTab, "Toggle", {Text="الأسماء", Default=cfg.espNames, Callback=function(v) cfg.espNames=v; refreshESP() end})
SafeCreate(DisplayTab, "Toggle", {Text="المسافة", Default=cfg.espDistance, Callback=function(v) cfg.espDistance=v; refreshESP() end})
SafeCreate(DisplayTab, "Toggle", {Text="الصحة", Default=cfg.espHealth, Callback=function(v) cfg.espHealth=v; refreshESP() end})
SafeCreate(DisplayTab, "Toggle", {Text="تخطي الصناديق", Default=cfg.skipBox, Callback=function(v) cfg.skipBox=v; if v then startSkip() else stopSkip() end end})

-- ===== CARS TAB =====
SafeCreate(CarsTab, "Section", {Title="السيارات"})
SafeCreate(CarsTab, "Toggle", {Text="طيران السيارة", Default=cfg.carFlyOn, Callback=function(v) cfg.carFlyOn=v; if v then startCar() else stopCar() end end})
SafeCreate(CarsTab, "Slider", {Text="ارتفاع الطيران", Min=-50, Max=100, Default=cfg.flyH, Callback=function(v) cfg.flyH=v end})
SafeCreate(CarsTab, "Toggle", {Text="دفع السيارات", Default=cfg.carBump, Callback=function(v) cfg.carBump=v; if v then startCar() else stopCar() end end})
SafeCreate(CarsTab, "Toggle", {Text="Noclip السيارة", Default=cfg.carNoclip, Callback=function(v) cfg.carNoclip=v; if v then startCar() else stopCar() end end})
SafeCreate(CarsTab, "Slider", {Text="سرعة السيارة", Min=20, Max=200, Default=cfg.carSpeed, Callback=function(v) cfg.carSpeed=v end})
SafeCreate(CarsTab, "Button", {Text="استدعاء السيارة", Callback=function() summonCar() end})

-- ===== SETTINGS TAB =====
SafeCreate(SettingsTab, "Section", {Title="الإعدادات"})
SafeCreate(SettingsTab, "Toggle", {Text="Anti-AFK", Default=cfg.antiAFK, Callback=function(v) cfg.antiAFK=v end})
SafeCreate(SettingsTab, "Button", {Text="حفظ الإعدادات", Callback=function() pcall(function() writefile(CFG_FILE, Http:JSONEncode(cfg)) end) end})
SafeCreate(SettingsTab, "Button", {Text="إعادة دخول السيرفر", Callback=function() pcall(function() if #Players:GetPlayers()<=1 then LP:Kick("Rejoining..."); task.wait(); Teleport:Teleport(game.PlaceId,LP) else Teleport:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end end) end})

-- ===== AUTO-START =====
task.wait(1)
if cfg.speedOn then togSpeed(true) end
if cfg.jumpOn then togJump(true) end
if cfg.magnetOn then togMagnet(true) end
if cfg.flyOn then togFly(true) end
if cfg.noclipOn then startUnderground() end
if cfg.aimOn then startAim() end
if cfg.killAuraOn or cfg.autoAttackOn then startCombat() end
if cfg.autoSpin then startAutoSpin() end
if cfg.carFlyOn or cfg.carBump or cfg.carNoclip then startCar() end
if cfg.espPlayers or cfg.espNames or cfg.espDistance or cfg.espHealth then refreshESP() end
if cfg.skipBox then startSkip() end
