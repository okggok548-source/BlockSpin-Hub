-- ============================================
-- KSA | BLOCK SPIN - EMERALD EDITION
-- PART 1 / 4
-- ============================================

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function guiParent()
    return (gethui and gethui()) or CoreGui
end

-- ============================================
-- THEME
-- ============================================

WindUI:AddTheme({
    Name = "KSA Emerald",
    Accent = Color3.fromRGB(15, 110, 65),
    Background = Color3.fromRGB(7, 25, 17),
    Outline = Color3.fromRGB(50, 210, 125),
    Text = Color3.fromRGB(245, 255, 248),
    Placeholder = Color3.fromRGB(160, 195, 175),
    Button = Color3.fromRGB(18, 125, 75),
    Icon = Color3.fromRGB(120, 235, 165),
})

-- ============================================
-- WINDOW
-- ============================================

local Window = WindUI:CreateWindow({
    Title = "KSA | BLOCK SPIN",
    Icon = "crosshair",
    Author = "AERO",
    Theme = "KSA Emerald",
    Transparent = true,
    Background = "video:https://files.catbox.moe/g32ij0.webm",

    OpenButton = {
        Title = "KSA | BLOCK SPIN",
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.75,
        StrokeThickness = 3,
        CornerRadius = UDim.new(1, 0),
        Color = ColorSequence.new(
            Color3.fromRGB(0, 100, 55),
            Color3.fromRGB(230, 255, 240)
        ),
    },
})

-- ============================================
-- TABS
-- ============================================

local MainTab = Window:Tab({
    Title = "الرئيسي",
    Icon = "home"
})

local DisplayTab = Window:Tab({
    Title = "العرض",
    Icon = "eye"
})

-- ============================================
-- SETTINGS
-- ============================================

local Settings = {
    Circle = false,
    Health = false,
    Loot = false,
    Box = false,
    Distance = false,
    Name = false
}

local circleSize = 300
local maxLootDistance = 2000
local lootHeldOnly = false

-- AIMBOT STATE (runs with the circle button)
local aimbotOn = false
local predictionStrength = 1

-- ============================================
-- GUI
-- ============================================

local oldGui = guiParent():FindFirstChild("KSA_Emerald_Visuals")

if oldGui then
    oldGui:Destroy()
end

local VisualGui = Instance.new("ScreenGui")
VisualGui.Name = "KSA_Emerald_Visuals"
VisualGui.IgnoreGuiInset = true
VisualGui.ResetOnSpawn = false
VisualGui.DisplayOrder = 10000
VisualGui.Parent = guiParent()

-- ============================================
-- CIRCLE
-- ============================================

local circleFrame
local circleGradient

local function createCircle()
    if circleFrame then return end

    circleFrame = Instance.new("Frame")
    circleFrame.Name = "EmeraldCircle"
    circleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    circleFrame.Position = UDim2.fromScale(0.5, 0.5)
    circleFrame.Size = UDim2.fromOffset(circleSize, circleSize)
    circleFrame.BackgroundTransparency = 1
    circleFrame.Parent = VisualGui

    Instance.new("UICorner", circleFrame).CornerRadius =
        UDim.new(1, 0)

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 3
    stroke.Parent = circleFrame

    circleGradient = Instance.new("UIGradient")
    circleGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 90, 45)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 90, 45))
    })

    circleGradient.Parent = stroke
end

local function destroyCircle()
    if circleFrame then
        circleFrame:Destroy()
        circleFrame = nil
        circleGradient = nil
    end
end

local function updateCircleSize(value)
    circleSize = value

    if circleFrame then
        circleFrame.Size = UDim2.fromOffset(value, value)
    end
end

-- ============================================
-- PLAYER DISPLAY OBJECTS
-- ============================================

local ESPObjects = {}

local function makeLabel(parent, name, size, position)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(130, 255, 175)
    label.TextStrokeTransparency = 0.2
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextWrapped = true
    label.Visible = false
    label.Parent = parent

    return label
end

local function createPlayerDisplay(player)
    if ESPObjects[player] then return end

    local box = Instance.new("Frame")
    box.Name = "PlayerBox"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.Parent = VisualGui

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 2
    stroke.Parent = box

    local nameLabel = makeLabel(
        VisualGui,
        "PlayerName",
        UDim2.fromOffset(180, 20),
        UDim2.new()
    )

    local distanceLabel = makeLabel(
        VisualGui,
        "PlayerDistance",
        UDim2.fromOffset(160, 20),
        UDim2.new()
    )

    local lootLabel = makeLabel(
        VisualGui,
        "PlayerLoot",
        UDim2.fromOffset(200, 120),
        UDim2.new()
    )

    lootLabel.RichText = true
    lootLabel.TextYAlignment = Enum.TextYAlignment.Top

    local healthBack = Instance.new("Frame")
    healthBack.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    healthBack.BorderSizePixel = 0
    healthBack.Visible = false
    healthBack.Parent = VisualGui

    local healthFill = Instance.new("Frame")
    healthFill.BackgroundColor3 = Color3.fromRGB(30, 230, 100)
    healthFill.BorderSizePixel = 0
    healthFill.Size = UDim2.fromScale(1, 1)
    healthFill.Parent = healthBack

    ESPObjects[player] = {
        Box = box,
        BoxStroke = stroke,
        Name = nameLabel,
        Distance = distanceLabel,
        Loot = lootLabel,
        HealthBack = healthBack,
        HealthFill = healthFill,
        LootTime = 0
    }
end

local function removePlayerDisplay(player)
    local data = ESPObjects[player]

    if not data then return end

    for _, object in pairs(data) do
        if typeof(object) == "Instance" then
            object:Destroy()
        end
    end

    ESPObjects[player] = nil
end

-- ============================================
-- END OF PART 1
-- NEXT: PART 2 / 4
-- ============================================
-- ============================================
-- KSA | BLOCK SPIN
-- PART 2 / 4
-- ============================================

-- ============================================
-- LOOT SYSTEM
-- ============================================

local nameCache = {}

local RARITY_COLORS = {
    Common = Color3.fromRGB(255, 255, 255),
    Uncommon = Color3.fromRGB(99, 255, 52),
    Rare = Color3.fromRGB(51, 170, 255),
    Epic = Color3.fromRGB(237, 44, 255),
    Legendary = Color3.fromRGB(255, 150, 0),
    Omega = Color3.fromRGB(255, 20, 51),
}

local function escapeRichText(value)
    value = tostring(value)
    value = value:gsub("&", "&amp;")
    value = value:gsub("<", "&lt;")
    value = value:gsub(">", "&gt;")
    return value
end

local function getRealName(tool)
    if not tool or not tool.Name then
        return nil
    end

    local originalName = tool.Name

    if nameCache[originalName] then
        return nameCache[originalName]
    end

    local cleaned = originalName:lower()
        :gsub("%d+$", "")
        :gsub("_%d+$", "")
        :gsub("%s*%d+%s*$", "")
        :gsub("[%s_]+", " ")
        :gsub("([^%w%s])", "")
        :match("^%s*(.-)%s*$")

    if cleaned:find("fishing") or cleaned:find("rod") then
        if cleaned:find("ultimate") or cleaned:find("ult") then
            return "صنارة صيد خرافية"
        elseif cleaned:find("advanced") then
            return "صنارة صيد متقدمة"
        elseif cleaned:find("pro") then
            return "صنارة صيد احترافية"
        else
            return "صنارة صيد عادية"
        end
    end

    local handle = tool:FindFirstChild("Handle")

    for _, folder in ipairs({
        ReplicatedStorage:FindFirstChild("Items"),
        StarterPack
    }) do
        if folder then
            for _, item in ipairs(folder:GetDescendants()) do
                if item:IsA("Tool") and item:FindFirstChild("Handle") then
                    local match = handle ~= nil

                    if match then
                        for _, child in ipairs(handle:GetChildren()) do
                            if not item.Handle:FindFirstChild(child.Name) then
                                match = false
                                break
                            end
                        end
                    end

                    if match then
                        nameCache[originalName] = item.Name
                        return item.Name
                    end
                end
            end
        end
    end

    nameCache[originalName] = cleaned
    return cleaned
end

local function getPlayerTools(player)
    local tools = {}

    if not lootHeldOnly then
        local backpack = player:FindFirstChild("Backpack")

        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and tool.Name:lower() ~= "fists" then
                    table.insert(tools, tool)
                end
            end
        end
    end

    local character = player.Character

    if character then
        for _, tool in ipairs(character:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower() ~= "fists" then
                table.insert(tools, tool)
            end
        end
    end

    return tools
end

local function refreshLoot(player, data)
    local tools = getPlayerTools(player)
    local lines = {}

    for _, tool in ipairs(tools) do
        local name = getRealName(tool)

        if name then
            local rarity = tool:GetAttribute("RarityName")
                or tool:GetAttribute("Rarity")

            local color = RARITY_COLORS[rarity]
                or Color3.fromRGB(255, 255, 255)

            local hex = string.format(
                "#%02X%02X%02X",
                math.floor(color.R * 255),
                math.floor(color.G * 255),
                math.floor(color.B * 255)
            )

            table.insert(lines,
                '<font color="' .. hex .. '">[' ..
                escapeRichText(name) .. ']</font>'
            )
        end
    end

    if #lines == 0 then
        data.Loot.Text =
            '<font color="#FFFFFF">لا توجد أدوات ظاهرة</font>'
    else
        data.Loot.Text = table.concat(lines, "\n")
    end
end

-- ============================================
-- SCREEN POSITION
-- ============================================

local function getScreenBounds(character)
    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success then
        return nil
    end

    local corners = {}

    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local point = cf:PointToWorldSpace(
                    Vector3.new(
                        size.X * x / 2,
                        size.Y * y / 2,
                        size.Z * z / 2
                    )
                )

                local screen, visible =
                    Camera:WorldToViewportPoint(point)

                if visible and screen.Z > 0 then
                    table.insert(corners, Vector2.new(
                        screen.X,
                        screen.Y
                    ))
                end
            end
        end
    end

    if #corners == 0 then
        return nil
    end

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge

    for _, point in ipairs(corners) do
        minX = math.min(minX, point.X)
        minY = math.min(minY, point.Y)
        maxX = math.max(maxX, point.X)
        maxY = math.max(maxY, point.Y)
    end

    return minX, minY, maxX - minX, maxY - minY
end

-- ============================================
-- UPDATE PLAYER DISPLAY
-- ============================================

local function updatePlayerDisplay(player)
    local data = ESPObjects[player]

    if not data then
        return
    end

    local character = player.Character
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not character or not humanoid or not root
        or humanoid.Health <= 0 then

        data.Box.Visible = false
        data.Name.Visible = false
        data.Distance.Visible = false
        data.Loot.Visible = false
        data.HealthBack.Visible = false
        return
    end

    local x, y, width, height = getScreenBounds(character)

    if not x then
        data.Box.Visible = false
        data.Name.Visible = false
        data.Distance.Visible = false
        data.Loot.Visible = false
        data.HealthBack.Visible = false
        return
    end

    -- BOX
    data.Box.Visible = Settings.Box
    data.Box.Position = UDim2.fromOffset(x, y)
    data.Box.Size = UDim2.fromOffset(width, height)

    -- NAME
    data.Name.Visible = Settings.Name
    data.Name.Position = UDim2.fromOffset(
        x + width / 2 - 90,
        y - 23
    )
    data.Name.Text = player.Name

    -- DISTANCE
    local distance =
        (Camera.CFrame.Position - root.Position).Magnitude

    data.Distance.Visible = Settings.Distance
    data.Distance.Position = UDim2.fromOffset(
        x + width / 2 - 80,
        y + height + 2
    )
    data.Distance.Text =
        math.floor(distance * 0.28) .. " M"

    -- HEALTH
    data.HealthBack.Visible = Settings.Health
    data.HealthBack.Position = UDim2.fromOffset(x - 7, y)
    data.HealthBack.Size = UDim2.fromOffset(4, height)

    local healthPercent = math.clamp(
        humanoid.Health / math.max(humanoid.MaxHealth, 1),
        0,
        1
    )

    data.HealthFill.Size = UDim2.new(
        1, 0,
        healthPercent, 0
    )

    data.HealthFill.Position = UDim2.new(
        0, 0,
        1 - healthPercent, 0
    )

    -- BOX COLOR: only when the box toggle is ON
    -- dead (health 0) = white, alive = green
    if Settings.Box then
        if humanoid.Health <= 0 then
            data.BoxStroke.Color = Color3.fromRGB(255, 255, 255)
        else
            data.BoxStroke.Color = Color3.fromRGB(30, 255, 120)
        end
    else
        data.BoxStroke.Color = Color3.fromRGB(255, 255, 255)
    end

    -- LOOT
    data.Loot.Visible = Settings.Loot
    data.Loot.Position = UDim2.fromOffset(
        x + width / 2 - 100,
        y + height + (Settings.Distance and 23 or 3)
    )

    if Settings.Loot and os.clock() - data.LootTime >= 1 then
        data.LootTime = os.clock()
        refreshLoot(player, data)
    end
end

-- ============================================
-- END OF PART 2
-- NEXT: PART 3 / 4
-- ============================================
-- ============================================
-- KSA | BLOCK SPIN
-- PART 3 / 4
-- ============================================

-- ============================================
-- LASER SYSTEM
-- ============================================

local laserGui
local laserLine
local laserTarget = nil

local function createLaser()
    if laserGui then return end

    laserGui = Instance.new("ScreenGui")
    laserGui.Name = "KSA_Laser"
    laserGui.IgnoreGuiInset = true
    laserGui.ResetOnSpawn = false
    laserGui.DisplayOrder = 10002
    laserGui.Parent = guiParent()

    laserLine = Instance.new("Frame")
    laserLine.Name = "LaserLine"
    laserLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    laserLine.BorderSizePixel = 0
    laserLine.Visible = false
    laserLine.Parent = laserGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = laserLine
end

local function destroyLaser()
    if laserGui then
        laserGui:Destroy()
        laserGui = nil
        laserLine = nil
    end
    laserTarget = nil
end

local function updateLaser()
    if not laserLine or not laserGui then return end

    local closestPlayer = nil
    local closestDistance = math.huge

    -- Find closest player inside the circle
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local head = character and character:FindFirstChild("Head")

            if root and head then
                local screenPos, isVisible = Camera:WorldToViewportPoint(head.Position)
                if isVisible then
                    local centerPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - centerPos).Magnitude

                    if distance < circleSize / 2 and distance < closestDistance then
                        closestDistance = distance
                        closestPlayer = player
                    end
                end
            end
        end
    end

    if closestPlayer then
        laserTarget = closestPlayer
        local head = closestPlayer.Character:FindFirstChild("Head")
        if head then
            local screenPos, isVisible = Camera:WorldToViewportPoint(head.Position)
            if isVisible then
                local centerPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                local targetPos = Vector2.new(screenPos.X, screenPos.Y)

                local direction = targetPos - centerPos
                local length = direction.Magnitude
                local angle = math.atan2(direction.Y, direction.X)

                laserLine.Visible = true
                laserLine.Size = UDim2.fromOffset(length, 2)
                laserLine.Position = UDim2.fromOffset(centerPos.X, centerPos.Y)
                laserLine.Rotation = math.deg(angle)
                laserLine.AnchorPoint = Vector2.new(0, 0.5)
            else
                laserLine.Visible = false
            end
        end
    else
        laserTarget = nil
        laserLine.Visible = false
    end
end

-- ============================================
-- AIMBOT WITH PREDICTION
-- ============================================

local function getPrediction(player)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    local velocity = root.AssemblyLinearVelocity
    local distance = (root.Position - Camera.CFrame.Position).Magnitude
    local bulletSpeed = 300

    local travelTime = distance / bulletSpeed

    -- Prediction strength based on player speed
    local speed = velocity.Magnitude
    local dynamicPrediction = math.clamp(speed / 50, 0, 1)

    local predictedPosition = root.Position + velocity * travelTime * dynamicPrediction

    return predictedPosition
end

local function findClosestPlayer()
    local closest = nil
    local closestDistance = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local head = character and character:FindFirstChild("Head")
            if head then
                local distance = (head.Position - Camera.CFrame.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closest = player
                end
            end
        end
    end

    return closest
end

local aimbotConnection = RunService.Heartbeat:Connect(function()
    if not aimbotOn then return end

    local target = findClosestPlayer()
    if not target then return end

    local predictedPos = getPrediction(target)
    if not predictedPos then return end

    local head = target.Character:FindFirstChild("Head")
    if head then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, predictedPos)
    end
end)

-- ============================================
-- BULLET SYSTEM
-- ============================================

local bulletGui
local activeBullets = {}

local function createBulletGui()
    if bulletGui then return end

    bulletGui = Instance.new("ScreenGui")
    bulletGui.Name = "KSA_Bullets"
    bulletGui.IgnoreGuiInset = true
    bulletGui.ResetOnSpawn = false
    bulletGui.DisplayOrder = 10003
    bulletGui.Parent = guiParent()
end

local function fireBullet(targetPlayer)
    if not bulletGui then createBulletGui() end
    if not laserTarget then return end

    local head = targetPlayer.Character and targetPlayer.Character:FindFirstChild("Head")
    if not head then return end

    local screenPos, isVisible = Camera:WorldToViewportPoint(head.Position)
    if not isVisible then return end

    local centerPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local targetPos = Vector2.new(screenPos.X, screenPos.Y)

    local bullet = Instance.new("Frame")
    bullet.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    bullet.BorderSizePixel = 0
    bullet.Size = UDim2.fromOffset(8, 8)
    bullet.Position = UDim2.fromOffset(centerPos.X, centerPos.Y)
    bullet.AnchorPoint = Vector2.new(0.5, 0.5)
    bullet.Parent = bulletGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = bullet

    local direction = targetPos - centerPos
    local distance = direction.Magnitude
    local speed = 1500

    local tween = TweenService:Create(
        bullet,
        TweenInfo.new(distance / speed),
        {Position = UDim2.fromOffset(targetPos.X, targetPos.Y)}
    )

    tween:Play()

    tween.Completed:Connect(function()
        bullet:Destroy()

        -- Show hit arrow
        local arrow = Instance.new("Frame")
        arrow.BackgroundColor3 = Color3.fromRGB(30, 255, 120)
        arrow.BorderSizePixel = 0
        arrow.Size = UDim2.fromOffset(20, 20)
        arrow.Position = UDim2.fromOffset(targetPos.X, targetPos.Y)
        arrow.AnchorPoint = Vector2.new(0.5, 0.5)
        arrow.Parent = bulletGui

        local arrowCorner = Instance.new("UICorner")
        arrowCorner.CornerRadius = UDim.new(1, 0)
        arrowCorner.Parent = arrow

        local arrowStroke = Instance.new("UIStroke")
        arrowStroke.Color = Color3.fromRGB(255, 255, 255)
        arrowStroke.Thickness = 2
        arrowStroke.Parent = arrow

        -- Blink green/white
        local blinkConn
        local blinkTime = 0
        blinkConn = RunService.Heartbeat:Connect(function(dt)
            blinkTime = blinkTime + dt
            if blinkTime < 2 then
                arrow.BackgroundColor3 = (math.floor(blinkTime * 8) % 2 == 0)
                    and Color3.fromRGB(30, 255, 120)
                    or Color3.fromRGB(255, 255, 255)
            else
                blinkConn:Disconnect()
                arrow:Destroy()
            end
        end)
    end)
end

-- ============================================
-- SHOT DETECTION
-- ============================================

local function onToolActivated(tool)
    if not aimbotOn then return end
    if not laserTarget then return end

    fireBullet(laserTarget)
end

local function watchPlayerTools(player)
    local function watchCharacter(character)
        if not character then return end

        character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                child.Activated:Connect(function()
                    onToolActivated(child)
                end)
            end
        end)

        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                child.Activated:Connect(function()
                    onToolActivated(child)
                end)
            end
        end
    end

    if player.Character then
        watchCharacter(player.Character)
    end

    player.CharacterAdded:Connect(watchCharacter)
end

-- ============================================
-- END OF PART 3
-- NEXT: PART 4 / 4
-- ============================================
-- ============================================
-- KSA | BLOCK SPIN
-- PART 4 / 4
-- ============================================

-- ============================================
-- DISTANCE PANEL
-- ============================================

local depth = 20
local undergroundOn = false
local savedCFrame
local baseY
local noclipConn
local lockConn
local savedCollide = {}

local distGui
local distPanel
local circleBtn
local switchKnob
local readout
local knob
local fill
local statusLbl

local distConnections = {}

local function trackDist(connection)
    table.insert(distConnections, connection)
    return connection
end

local function updateDistUI()
    if readout then
        readout.Text = tostring(depth)
    end

    if knob then
        knob.Position = UDim2.new(depth / 100, 0, 0.5, 0)
    end

    if fill then
        fill.Size = UDim2.new(depth / 100, 0, 1, 0)
    end

    if circleBtn then
        circleBtn.BackgroundColor3 = undergroundOn
            and Color3.fromRGB(46, 160, 90)
            or Color3.fromRGB(60, 60, 75)
    end

    if switchKnob then
        TweenService:Create(
            switchKnob,
            TweenInfo.new(0.15),
            {
                Position = undergroundOn
                    and UDim2.new(1, -25, 0.5, 0)
                    or UDim2.new(0, 3, 0.5, 0)
            }
        ):Play()
    end

    if statusLbl then
        statusLbl.Text = undergroundOn
            and "أنت تحت الأرض"
            or "أنت فوق الأرض"
    end
end

local function setDepth(value)
    depth = math.clamp(math.floor(value + 0.5), 0, 100)

    if undergroundOn and savedCFrame then
        baseY = savedCFrame.Position.Y - depth
    end

    updateDistUI()
end

local function stopUnderground(restore)
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end

    if lockConn then
        lockConn:Disconnect()
        lockConn = nil
    end

    local character = LocalPlayer.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if restore and undergroundOn and character then
        for part, canCollide in pairs(savedCollide) do
            if part and part.Parent then
                part.CanCollide = canCollide
            end
        end

        if root and savedCFrame then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = savedCFrame
        end
    end

    savedCollide = {}
    savedCFrame = nil
    baseY = nil
    undergroundOn = false

    updateDistUI()
end

local function startUnderground()
    local character = LocalPlayer.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root or undergroundOn then
        return
    end

    undergroundOn = true
    savedCFrame = root.CFrame
    baseY = savedCFrame.Position.Y - depth

    savedCollide = {}

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            savedCollide[part] = part.CanCollide
        end
    end

    root.CFrame =
        root.CFrame - Vector3.new(0, depth, 0)

    noclipConn = RunService.Stepped:Connect(function()
        if not character.Parent then
            return
        end

        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)

    lockConn = RunService.Heartbeat:Connect(function()
        local rootPart =
            character:FindFirstChild("HumanoidRootPart")

        if not rootPart then
            return
        end

        local cf = rootPart.CFrame
        local dy = cf.Position.Y - baseY

        if math.abs(dy) > 0.05 then
            rootPart.CFrame =
                cf - Vector3.new(0, dy, 0)
        end

        local velocity = rootPart.AssemblyLinearVelocity

        rootPart.AssemblyLinearVelocity =
            Vector3.new(velocity.X, 0, velocity.Z)
    end)

    updateDistUI()
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragStart
    local startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPos = target.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    trackDist(UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end))
end

local function createDistPanel()
    if distGui then
        return
    end

    distGui = Instance.new("ScreenGui")
    distGui.Name = "DepthPanel"
    distGui.IgnoreGuiInset = true
    distGui.ResetOnSpawn = false
    distGui.DisplayOrder = 10001
    distGui.Parent = guiParent()

    distPanel = Instance.new("Frame")
    distPanel.Size = UDim2.fromOffset(320, 217)
    distPanel.Position = UDim2.fromScale(0.042, 0.162)
    distPanel.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
    distPanel.BorderSizePixel = 0
    distPanel.Parent = distGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = distPanel

    local uiScale = Instance.new("UIScale")
    uiScale.Parent = distPanel

    local function applyScale()
        local cam = workspace.CurrentCamera

        if cam then
            uiScale.Scale =
                (cam.ViewportSize.X * 0.247) / 320
        end
    end

    applyScale()

    local cameraNow = workspace.CurrentCamera

    if cameraNow then
        trackDist(cameraNow:GetPropertyChangedSignal(
            "ViewportSize"
        ):Connect(applyScale))
    end

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Thickness = 1
    panelStroke.Color = Color3.fromRGB(255, 255, 255)
    panelStroke.Transparency = 0.75
    panelStroke.Parent = distPanel

    local titleBar = Instance.new("Frame")
    titleBar.Position = UDim2.fromOffset(6, 6)
    titleBar.Size = UDim2.new(1, -12, 0, 28)
    titleBar.BackgroundColor3 = Color3.fromRGB(36, 36, 50)
    titleBar.BorderSizePixel = 0
    titleBar.Active = true
    titleBar.Parent = distPanel

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(1, 0)
    titleCorner.Parent = titleBar

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Size = UDim2.fromScale(1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Text = "تحديد المسافة · اسحب من هنا"
    title.Parent = titleBar

    makeDraggable(titleBar, distPanel)

    local info = Instance.new("TextLabel")
    info.BackgroundTransparency = 1
    info.Position = UDim2.fromOffset(16, 42)
    info.Size = UDim2.fromOffset(220, 40)
    info.Font = Enum.Font.Gotham
    info.TextSize = 14
    info.TextWrapped = true
    info.TextXAlignment = Enum.TextXAlignment.Right
    info.TextColor3 = Color3.fromRGB(190, 195, 215)
    info.Text = "المسافة تحت الأرض من 0 إلى 100"
    info.Parent = distPanel

    readout = Instance.new("TextLabel")
    readout.Position = UDim2.fromOffset(252, 42)
    readout.Size = UDim2.fromOffset(52, 40)
    readout.BackgroundColor3 = Color3.fromRGB(40, 40, 56)
    readout.BorderSizePixel = 0
    readout.Font = Enum.Font.GothamBold
    readout.TextSize = 20
    readout.TextColor3 = Color3.new(1, 1, 1)
    readout.Parent = distPanel

    local readoutCorner = Instance.new("UICorner")
    readoutCorner.CornerRadius = UDim.new(0, 16)
    readoutCorner.Parent = readout

    local slider = Instance.new("Frame")
    slider.Position = UDim2.fromOffset(16, 108)
    slider.Size = UDim2.fromOffset(288, 24)
    slider.BackgroundTransparency = 1
    slider.Active = true
    slider.Parent = distPanel

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0, 0.5)
    line.Position = UDim2.new(0, 0, 0.5, 0)
    line.Size = UDim2.new(1, 0, 0, 8)
    line.BackgroundColor3 = Color3.fromRGB(50, 50, 66)
    line.BorderSizePixel = 0
    line.Parent = slider

    local lineCorner = Instance.new("UICorner")
    lineCorner.CornerRadius = UDim.new(1, 0)
    lineCorner.Parent = line

    fill = Instance.new("Frame")
    fill.Size = UDim2.new(depth / 100, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(90, 120, 255)
    fill.BorderSizePixel = 0
    fill.Parent = line

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Size = UDim2.fromOffset(22, 22)
    knob.Position = UDim2.new(depth / 100, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = slider

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local sliding = false

    local function setFromX(x)
        local rel = math.clamp(
            (x - slider.AbsolutePosition.X) /
            slider.AbsoluteSize.X,
            0,
            1
        )

        setDepth(rel * 100)
    end

    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            sliding = true
            setFromX(input.Position.X)

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    sliding = false
                end
            end)
        end
    end)

    trackDist(UIS.InputChanged:Connect(function(input)
        if sliding and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            setFromX(input.Position.X)
        end
    end))

    statusLbl = Instance.new("TextLabel")
    statusLbl.BackgroundTransparency = 1
    statusLbl.Position = UDim2.fromOffset(16, 156)
    statusLbl.Size = UDim2.fromOffset(220, 44)
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 15
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.TextColor3 = Color3.new(1, 1, 1)
    statusLbl.Parent = distPanel

    circleBtn = Instance.new("TextButton")
    circleBtn.Position = UDim2.fromOffset(248, 164)
    circleBtn.Size = UDim2.fromOffset(56, 28)
    circleBtn.AutoButtonColor = false
    circleBtn.BorderSizePixel = 0
    circleBtn.Text = ""
    circleBtn.Parent = distPanel

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(1, 0)
    buttonCorner.Parent = circleBtn

    switchKnob = Instance.new("Frame")
    switchKnob.AnchorPoint = Vector2.new(0, 0.5)
    switchKnob.Position = UDim2.new(0, 3, 0.5, 0)
    switchKnob.Size = UDim2.fromOffset(22, 22)
    switchKnob.BackgroundColor3 = Color3.new(1, 1, 1)
    switchKnob.BorderSizePixel = 0
    switchKnob.Parent = circleBtn

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switchKnob

    circleBtn.MouseButton1Click:Connect(function()
        if undergroundOn then
            stopUnderground(true)
        else
            startUnderground()
        end

        updateDistUI()
    end)

    updateDistUI()
end

local function destroyDistPanel()
    stopUnderground(true)

    for _, connection in ipairs(distConnections) do
        connection:Disconnect()
    end

    distConnections = {}

    if distGui then
        distGui:Destroy()
    end

    distGui = nil
    distPanel = nil
    circleBtn = nil
    switchKnob = nil
    readout = nil
    knob = nil
    fill = nil
    statusLbl = nil
end

LocalPlayer.CharacterAdded:Connect(function()
    if undergroundOn then
        stopUnderground(false)
    end
end)

-- ============================================
-- PLAYER EVENTS
-- ============================================

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        createPlayerDisplay(player)
        watchPlayerTools(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        createPlayerDisplay(player)
        watchPlayerTools(player)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    removePlayerDisplay(player)
end)

-- ============================================
-- MAIN TAB
-- ============================================

MainTab:Toggle({
    Title = "إضافة دائرة خضراء وبيضاء",
    Default = false,

    Callback = function(state)
        Settings.Circle = state
        aimbotOn = state

        if state then
            createCircle()
            createLaser()
        else
            destroyCircle()
            destroyLaser()
        end
    end
})

MainTab:Slider({
    Title = "حجم الدائرة",
    Step = 1,

    Value = {
        Min = 50,
        Max = 600,
        Default = 300
    },

    Callback = function(value)
        updateCircleSize(value)
    end
})

MainTab:Toggle({
    Title = "تحديد المسافة",
    Default = false,

    Callback = function(state)
        if state then
            createDistPanel()
        else
            destroyDistPanel()
        end
    end
})

-- ============================================
-- DISPLAY TAB
-- ============================================

DisplayTab:Toggle({
    Title = "إظهار دم اللاعب",
    Default = false,

    Callback = function(state)
        Settings.Health = state
    end
})

DisplayTab:Toggle({
    Title = "إظهار لوت اللاعب",
    Default = false,

    Callback = function(state)
        Settings.Loot = state
    end
})

DisplayTab:Toggle({
    Title = "إظهار إطار اللاعب",
    Default = false,

    Callback = function(state)
        Settings.Box = state
    end
})

DisplayTab:Toggle({
    Title = "إظهار مسافة اللاعب",
    Default = false,

    Callback = function(state)
        Settings.Distance = state
    end
})

DisplayTab:Toggle({
    Title = "إظهار اسم اللاعب",
    Default = false,

    Callback = function(state)
        Settings.Name = state
    end
})

-- ============================================
-- RENDER LOOP
-- ============================================

local renderConnection = RunService.RenderStepped:Connect(function(dt)
    if circleGradient then
        circleGradient.Rotation =
            (circleGradient.Rotation + 60 * dt) % 360
    end

    if Settings.Circle then
        updateLaser()
    end

    for player in pairs(ESPObjects) do
        updatePlayerDisplay(player)
    end
end)

-- ============================================
-- END | KSA EMERALD
-- ============================================
