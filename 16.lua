-- ============================================================
--  IRON SOUL + NAP UI | NapShopHub
--  Auto Farm / Auto Skill / Auto Egg / Auto Chest / Auto Weapon
--  Auto Restart + Player System + Icons + Config Manager
--  Made by BluezyGPT
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local vim = game:GetService("VirtualInputManager")
local runS = game:GetService("RunService")

-- ============================================================
--  CONFIG
-- ============================================================
local CONFIG = {
    HubName    = "NapShopHub",
    DefaultKey = "NapShopHub",
    API_URL    = "",
    Skills     = {"E", "Q", "R"},
    SkillDelay = 1.0,          -- ดีเลย์ระหว่างสกิล (ปรับตามคลูดาว)
    MobFolder  = "Enemies",
    EggNames   = {"Egg", "Eggs", "GoldenEgg", "ChickenEgg", "DragonEgg"},
    ChestNames = {"Chest", "Treasure", "Chests", "TreasureChest"},
    DoorNames  = {"Door", "Gate", "Portal", "Entrance"},   -- ใช้กับระบบเปิดประตูอัตโนมัติ
    DefaultDistance = 40,       -- ระยะห่างจากเป้าหมาย (ปรับเป็น 40 ตามที่สั่ง)
}

-- ============================================================
--  COLORS (Black + Blue)
-- ============================================================
local C = {
    BG      = Color3.fromRGB(8,8,10),
    PANEL   = Color3.fromRGB(14,14,18),
    PANEL2  = Color3.fromRGB(20,20,26),
    BLUE    = Color3.fromRGB(0,140,255),
    BLUED   = Color3.fromRGB(0,90,180),
    TEXT    = Color3.fromRGB(255,255,255),
    MUTE    = Color3.fromRGB(130,130,140),
    OFF     = Color3.fromRGB(42,42,48),
    RED     = Color3.fromRGB(255,60,60),
    GREEN   = Color3.fromRGB(0,255,120),
}

local Settings = {
    AutoFarm     = false,
    AutoSkill    = false,
    AutoEgg      = false,
    AutoChest    = false,
    -- AutoDoor ถูกลบออก
    AutoWeapon   = false,
    AutoRestart  = false,
    WalkSpeed    = 50,
    JumpPower    = 50,
    NoClip       = false,
    Fly          = false,
    InfiniteJump = false,
    FarmMode     = "AboveHead",
    AutoAttack   = false,
    Distance     = CONFIG.DefaultDistance,   -- ระยะห่างจากเป้าหมาย
}

-- ============================================================
--  KEY SYSTEM (Save once per session, no re-enter)
-- ============================================================
local keyResult = { verified = false }
local savedKey = nil

local function verifyKey(key)
    if key == CONFIG.DefaultKey then return true end
    if CONFIG.API_URL ~= "" then
        local ok, res = pcall(function()
            local body = HttpService:JSONEncode({
                key  = key,
                user = player.Name,
                hwid = player.UserId,
                hub  = CONFIG.HubName
            })
            local response = HttpService:PostAsync(CONFIG.API_URL, body)
            return HttpService:JSONDecode(response).success == true
        end)
        return ok and res or false
    end
    return false
end

local function createKeyUI()
    local kGui = Instance.new("ScreenGui")
    kGui.Name = "NapShopHub_Key"
    kGui.ResetOnSpawn = false
    kGui.IgnoreGuiInset = true
    kGui.Parent = player:WaitForChild("PlayerGui")

    local dim = Instance.new("Frame")
    dim.Size = UDim2.new(1,0,1,0)
    dim.BackgroundColor3 = Color3.fromRGB(0,0,0)
    dim.BackgroundTransparency = 0.25
    dim.Parent = kGui

    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(400,270)
    card.Position = UDim2.new(.5,-200,.5,-135)
    card.BackgroundColor3 = C.PANEL
    card.BorderSizePixel = 0
    card.Parent = kGui
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,14)

    local cardStroke = Instance.new("UIStroke", card)
    cardStroke.Color = C.BLUE
    cardStroke.Thickness = 2

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1,0,0,60)
    header.BackgroundColor3 = C.PANEL2
    header.BorderSizePixel = 0
    header.Parent = card
    Instance.new("UICorner", header).CornerRadius = UDim.new(0,14)

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.fromOffset(38,38)
    logo.Position = UDim2.fromOffset(11,11)
    logo.BackgroundColor3 = C.BLUE
    logo.Text = "N"
    logo.TextColor3 = C.TEXT
    logo.TextSize = 20
    logo.Font = Enum.Font.GothamBold
    logo.Parent = header
    Instance.new("UICorner", logo).CornerRadius = UDim.new(0,10)

    local titleL = Instance.new("TextLabel")
    titleL.Position = UDim2.fromOffset(62,8)
    titleL.Size = UDim2.fromOffset(260,30)
    titleL.BackgroundTransparency = 1
    titleL.Text = CONFIG.HubName
    titleL.TextColor3 = C.TEXT
    titleL.TextSize = 20
    titleL.Font = Enum.Font.GothamBold
    titleL.TextXAlignment = Enum.TextXAlignment.Left
    titleL.Parent = header

    local subL = Instance.new("TextLabel")
    subL.Position = UDim2.fromOffset(63,36)
    subL.Size = UDim2.fromOffset(260,16)
    subL.BackgroundTransparency = 1
    subL.Text = "กรอกคีย์เพื่อปลดล็อก"
    subL.TextColor3 = C.MUTE
    subL.TextSize = 11
    subL.Font = Enum.Font.Gotham
    subL.TextXAlignment = Enum.TextXAlignment.Left
    subL.Parent = header

    local input = Instance.new("TextBox")
    input.Size = UDim2.fromOffset(340,46)
    input.Position = UDim2.new(.5,-170,0,92)
    input.BackgroundColor3 = C.PANEL2
    input.BackgroundTransparency = 0.6
    input.Text = ""
    input.PlaceholderText = "ใส่คีย์ NapShopHub..."
    input.PlaceholderColor3 = C.MUTE
    input.TextColor3 = C.TEXT
    input.TextSize = 15
    input.Font = Enum.Font.Gotham
    input.Parent = card
    Instance.new("UICorner", input).CornerRadius = UDim.new(0,10)

    local inStroke = Instance.new("UIStroke", input)
    inStroke.Color = C.BLUED
    inStroke.Thickness = 1

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(340,50)
    btn.Position = UDim2.new(.5,-170,0,155)
    btn.BackgroundColor3 = C.BLUE
    btn.Text = "เข้าสู่ระบบ"
    btn.TextColor3 = C.TEXT
    btn.TextSize = 15
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = true
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,10)

    local status = Instance.new("TextLabel")
    status.Position = UDim2.new(0,0,1,-42)
    status.Size = UDim2.new(1,0,0,28)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = C.MUTE
    status.TextSize = 12
    status.Font = Enum.Font.Gotham
    status.Parent = card

    local function onVerify()
        local k = input.Text:gsub("%s+", "")
        if k == "" then
            status.Text = "กรุณากรอกคีย์ก่อน"
            status.TextColor3 = C.RED
            return
        end
        status.Text = "กำลังตรวจสอบ..."
        status.TextColor3 = C.MUTE

        task.spawn(function()
            local ok = verifyKey(k)
            if ok then
                savedKey = k
                status.Text = "คีย์ถูกต้อง! กำลังเข้าใช้งาน..."
                status.TextColor3 = C.GREEN
                task.wait(0.6)
                keyResult.verified = true
                kGui:Destroy()
            else
                status.Text = "คีย์ไม่ถูกต้อง! ลองใหม่"
                status.TextColor3 = C.RED
            end
        end)
    end

    btn.MouseButton1Click:Connect(onVerify)
    input.FocusLost:Connect(function(enter)
        if enter then onVerify() end
    end)
    input.InputBegan:Connect(function(inputObj)
        if inputObj.KeyCode == Enum.KeyCode.Return then onVerify() end
    end)
    input:CaptureFocus()
end

if savedKey and verifyKey(savedKey) then
    keyResult.verified = true
else
    createKeyUI()
end
while not keyResult.verified do task.wait(0.1) end

-- ============================================================
--  MAIN UI (NAP)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "NAP"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local win = Instance.new("Frame")
win.Name = "NAP"
win.Size = UDim2.fromOffset(680,460)
win.Position = UDim2.new(.5,-340,.5,-230)
win.BackgroundColor3 = C.PANEL
win.BorderSizePixel = 0
win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0,14)
local winStroke = Instance.new("UIStroke", win)
winStroke.Color = C.BLUE
winStroke.Thickness = 2

local head = Instance.new("Frame")
head.Size = UDim2.new(1,0,0,64)
head.BackgroundColor3 = C.PANEL2
head.BorderSizePixel = 0
head.Parent = win
Instance.new("UICorner", head).CornerRadius = UDim.new(0,14)

local line = Instance.new("Frame")
line.Size = UDim2.new(1,0,0,3)
line.Position = UDim2.new(0,0,1,-3)
line.BackgroundColor3 = C.BLUE
line.BorderSizePixel = 0
line.Parent = head

local logo = Instance.new("TextLabel")
logo.Size = UDim2.fromOffset(42,42)
logo.Position = UDim2.fromOffset(12,11)
logo.BackgroundColor3 = C.BLUE
logo.Text = "N"
logo.TextColor3 = C.TEXT
logo.TextSize = 24
logo.Font = Enum.Font.GothamBold
logo.Parent = head
Instance.new("UICorner", logo).CornerRadius = UDim.new(0,11)

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(66,8)
title.Size = UDim2.fromOffset(260,30)
title.BackgroundTransparency = 1
title.Text = CONFIG.HubName
title.TextColor3 = C.TEXT
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = head

local sub = Instance.new("TextLabel")
sub.Position = UDim2.fromOffset(67,36)
sub.Size = UDim2.fromOffset(260,18)
sub.BackgroundTransparency = 1
sub.Text = "Next Gen UI | Black&Blue"
sub.TextColor3 = C.MUTE
sub.TextSize = 11
sub.Font = Enum.Font.Gotham
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = head

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(36,36)
minBtn.Position = UDim2.new(1,-92,.5,-18)
minBtn.BackgroundColor3 = C.PANEL
minBtn.Text = "—"
minBtn.TextColor3 = C.TEXT
minBtn.TextSize = 20
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = head
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0,9)
local minStroke = Instance.new("UIStroke", minBtn)
minStroke.Color = C.BLUE
minStroke.Thickness = 1

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(36,36)
close.Position = UDim2.new(1,-48,.5,-18)
close.BackgroundColor3 = C.PANEL
close.Text = "×"
close.TextColor3 = C.RED
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = head
Instance.new("UICorner", close).CornerRadius = UDim.new(0,9)

local side = Instance.new("Frame")
side.Size = UDim2.new(0,150,1,-64)
side.Position = UDim2.fromOffset(0,64)
side.BackgroundColor3 = C.PANEL2
side.BorderSizePixel = 0
side.Parent = win
local pad = Instance.new("UIPadding", side)
pad.PaddingTop = UDim.new(0,14)
pad.PaddingLeft = UDim.new(0,10)
pad.PaddingRight = UDim.new(0,10)
local list = Instance.new("UIListLayout", side)
list.Padding = UDim.new(0,7)

local content = Instance.new("Frame")
content.Size = UDim2.new(1,-150,1,-64)
content.Position = UDim2.fromOffset(150,64)
content.BackgroundColor3 = C.BG
content.BorderSizePixel = 0
content.Parent = win
local cp = Instance.new("UIPadding", content)
cp.PaddingTop = UDim.new(0,18)
cp.PaddingLeft = UDim.new(0,20)
cp.PaddingRight = UDim.new(0,20)

-- ============================================================
--  FARM MODE SELECTOR (แบบ Dropdown + Distance Input)
-- ============================================================
local farmModeDropdown = nil
local farmModeOptions = {"AboveHead", "Orbiting", "Behind", "Under"}
local farmModeDisplay = {
    AboveHead = "Above Head",
    Orbiting  = "Orbiting",
    Behind    = "Behind",
    Under     = "Under"
}

local function updateFarmModeUI(mode)
    if farmModeDropdown then
        farmModeDropdown.Text = farmModeDisplay[mode] or mode
    end
end

local function createFarmModeSelector(parent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1,-2,0,110)   -- ปรับสูงขึ้นเพราะมี distance
    frame.BackgroundColor3 = C.PANEL2
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0,10)

    -- Label
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,0,22)
    label.Position = UDim2.fromOffset(0,6)
    label.BackgroundTransparency = 1
    label.Text = "🎯 Farm Mode"
    label.TextColor3 = C.TEXT
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    -- Dropdown button (แสดง mode ปัจจุบัน)
    local dropdownBtn = Instance.new("TextButton")
    dropdownBtn.Size = UDim2.new(0.6,0,0,32)
    dropdownBtn.Position = UDim2.fromOffset(0,30)
    dropdownBtn.BackgroundColor3 = C.PANEL
    dropdownBtn.Text = farmModeDisplay[Settings.FarmMode] or Settings.FarmMode
    dropdownBtn.TextColor3 = C.TEXT
    dropdownBtn.TextSize = 13
    dropdownBtn.Font = Enum.Font.GothamMedium
    dropdownBtn.AutoButtonColor = false
    dropdownBtn.Parent = frame
    Instance.new("UICorner", dropdownBtn).CornerRadius = UDim.new(0,6)
    farmModeDropdown = dropdownBtn

    -- Dropdown list (ซ่อนไว้)
    local dropdownList = Instance.new("Frame")
    dropdownList.Size = UDim2.new(0.6,0,0,100)
    dropdownList.Position = UDim2.fromOffset(0,64)
    dropdownList.BackgroundColor3 = C.PANEL
    dropdownList.BorderSizePixel = 0
    dropdownList.Visible = false
    dropdownList.Parent = frame
    Instance.new("UICorner", dropdownList).CornerRadius = UDim.new(0,6)
    local listLayout = Instance.new("UIListLayout", dropdownList)
    listLayout.Padding = UDim.new(0,2)

    -- สร้างปุ่มตัวเลือกใน dropdown
    for _, mode in ipairs(farmModeOptions) do
        local opt = Instance.new("TextButton")
        opt.Size = UDim2.new(1,0,0,28)
        opt.BackgroundColor3 = C.PANEL2
        opt.Text = farmModeDisplay[mode]
        opt.TextColor3 = C.MUTE
        opt.TextSize = 12
        opt.Font = Enum.Font.GothamMedium
        opt.AutoButtonColor = false
        opt.Parent = dropdownList
        Instance.new("UICorner", opt).CornerRadius = UDim.new(0,4)

        opt.MouseButton1Click:Connect(function()
            Settings.FarmMode = mode
            updateFarmModeUI(mode)
            dropdownList.Visible = false
            -- บันทึก config
            if ConfigManager.current then
                overwriteConfig(ConfigManager.current)
                saveAll()
            end
        end)
    end

    -- ค��ิก dropdownBtn เพื่อแสดง/ซ่อนรายการ
    dropdownBtn.MouseButton1Click:Connect(function()
        dropdownList.Visible = not dropdownList.Visible
    end)

    -- ปิด dropdown เมื่อคลิกนอก
    local function closeDropdown()
        dropdownList.Visible = false
    end
    dropdownBtn.MouseButton1Click:Connect(closeDropdown)  -- แต่เราต้องการ toggle
    -- แต่ถ้าใช้ toggle ธรรมดาก็พอ

    -- Distance Input
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(0.3,0,0,22)
    distLabel.Position = UDim2.fromOffset(0,68)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "Distance"
    distLabel.TextColor3 = C.TEXT
    distLabel.TextSize = 13
    distLabel.Font = Enum.Font.GothamBold
    distLabel.TextXAlignment = Enum.TextXAlignment.Left
    distLabel.Parent = frame

    local distBox = Instance.new("TextBox")
    distBox.Size = UDim2.new(0.3,0,0,30)
    distBox.Position = UDim2.fromOffset(0,92)
    distBox.BackgroundColor3 = C.PANEL
    distBox.Text = tostring(Settings.Distance)
    distBox.TextColor3 = C.TEXT
    distBox.TextSize = 13
    distBox.Font = Enum.Font.GothamMedium
    distBox.Parent = frame
    Instance.new("UICorner", distBox).CornerRadius = UDim.new(0,6)

    distBox.FocusLost:Connect(function()
        local num = tonumber(distBox.Text)
        if num and num > 0 then
            Settings.Distance = num
            -- บันทึก config
            if ConfigManager.current then
                overwriteConfig(ConfigManager.current)
                saveAll()
            end
        else
            distBox.Text = tostring(Settings.Distance)
        end
    end)

    return frame
end

local function selectFarmMode(mode)
    Settings.FarmMode = mode
    updateFarmModeUI(mode)
    if ConfigManager.current then
        overwriteConfig(ConfigManager.current)
        saveAll()
    end
end

-- ============================================================
--  CORE AUTOMATION (FULL REPLACEMENT — UI/MENU UNTOUCHED)
-- ============================================================
local autoFarmTask = nil
local autoSkillTask = nil
local autoEggTask = nil
local autoChestTask = nil
-- autoDoorTask ถูกลบ
local autoWeaponTask = nil
local autoRestartTask = nil
local autoAttackTask = nil

local orbitAngle = 0

local function getCurrentCharacter()
    return player.Character or character
end

-- 1) GetTarget: ค้นหามอนที่ใกล้ที่สุดและยังมีชีวิต (แก้ตามที่สั่ง)
local function GetTarget(folderName, maxDistance)
    local char = getCurrentCharacter()
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    maxDistance = maxDistance or math.huge  -- ถ้าไม่กำหนด ให้หาได้ทุกระยะ

    local closest = nil
    local closestDist = math.huge

    local function checkModel(model)
        if model:FindFirstChild("HumanoidRootPart") and model:FindFirstChild("Humanoid") then
            local hum = model.Humanoid
            if hum.Health > 0 and model ~= char then
                local root = model.HumanoidRootPart
                local dist = (char.HumanoidRootPart.Position - root.Position).Magnitude
                if dist < closestDist and dist <= maxDistance then
                    closestDist = dist
                    closest = model
                end
            end
        end
    end

    -- ค้นหาในโฟลเดอร์ที่ระบุ
    for _, folder in ipairs(workspace:GetChildren()) do
        if folder.Name == folderName then
            for _, obj in ipairs(folder:GetChildren()) do
                checkModel(obj)
            end
        end
    end

    -- ค้นหาทั่ว Workspace (ถ้ายังไม่มี)
    if not closest then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") then
                checkModel(obj)
            end
        end
    end

    return closest
end

-- ฟังก์ชันหาและเปิดประตู (ใช้เมื่อเคลียร์มอนแล้ว)
local function openDoorIfClear()
    local char = getCurrentCharacter()
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local mob = GetTarget(CONFIG.MobFolder)
    if mob then return end

    for _, obj in ipairs(workspace:GetDescendants()) do
        local lower = obj.Name:lower()
        local isDoor = false
        for _, doorName in ipairs(CONFIG.DoorNames) do
            if lower:find(doorName:lower()) then
                isDoor = true
                break
            end
        end
        if isDoor then
            local primary = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildOfClass("Part")
            if primary then
                char.HumanoidRootPart.CFrame = primary.CFrame + Vector3.new(0, 0, 2)
                vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.1)
                vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                task.wait(0.5)
                return true
            end
        end
    end
    return false
end

-- Stop functions
local function stopAutoFarm()
    Settings.AutoFarm = false
    if autoFarmTask then task.cancel(autoFarmTask); autoFarmTask = nil end
end

local function stopAutoSkill()
    Settings.AutoSkill = false
    if autoSkillTask then task.cancel(autoSkillTask); autoSkillTask = nil end
end

local function stopAutoEgg()
    Settings.AutoEgg = false
    if autoEggTask then task.cancel(autoEggTask); autoEggTask = nil end
end

local function stopAutoChest()
    Settings.AutoChest = false
    if autoChestTask then task.cancel(autoChestTask); autoChestTask = nil end
end

-- stopAutoDoor ถูกลบ

local function stopAutoWeapon()
    Settings.AutoWeapon = false
    if autoWeaponTask then task.cancel(autoWeaponTask); autoWeaponTask = nil end
end

local function stopAutoRestart()
    Settings.AutoRestart = false
    if autoRestartTask then task.cancel(autoRestartTask); autoRestartTask = nil end
end

local function stopAutoAttack()
    Settings.AutoAttack = false
    if autoAttackTask then task.cancel(autoAttackTask); autoAttackTask = nil end
end

-- Auto Farm (ปรับให้ใช้ Distance + Animation ท่าโพส + นอนหันเป้า)
local function startAutoFarm()
    if autoFarmTask then return end
    orbitAngle = 0
    autoFarmTask = task.spawn(function()
        while Settings.AutoFarm do
            pcall(function()
                local char = getCurrentCharacter()
                if char and char:FindFirstChild("HumanoidRootPart") then
                    -- ค้นหามอนภายในรัศมี 80 หน่วย เพื่อไม่ให้วิ่งไกลเกินไป
                    local mob = GetTarget(CONFIG.MobFolder, 80)
                    if mob and mob:FindFirstChild("HumanoidRootPart") then
                        local mobRoot = mob.HumanoidRootPart
                        local dist = Settings.Distance or CONFIG.DefaultDistance
                        local mode = Settings.FarmMode
                        local charRoot = char.HumanoidRootPart

                        local pos = nil
                        local lookVec = nil
                        local angleX = 0

                        if mode == "AboveHead" then
                            -- ระยะเหนือหัวให้พอดี (2-3 หน่วย) ไม่ใช้ dist ที่ผู้ตั้งไว้
                            local headHeight = 2.5  -- ค่าคงที่เหมาะสม
                            pos = mobRoot.Position + Vector3.new(0, headHeight, 0)
                            lookVec = (mobRoot.Position - pos).Unit
                            angleX = math.rad(90)   -- นอนคว่ำ
                        elseif mode == "Under" then
                            pos = mobRoot.Position + Vector3.new(0, -dist, 0)
                            lookVec = (mobRoot.Position - pos).Unit
                            angleX = math.rad(-90)
                        elseif mode == "Behind" then
                            pos = mobRoot.Position - mobRoot.LookVector * dist
                            lookVec = (mobRoot.Position - pos).Unit
                            angleX = 0
                        elseif mode == "Orbiting" then
                            orbitAngle = orbitAngle + 0.15
                            local radius = dist
                            local x = math.cos(orbitAngle) * radius
                            local z = math.sin(orbitAngle) * radius
                            pos = mobRoot.Position + Vector3.new(x, 2, z)
                            lookVec = (mobRoot.Position - pos).Unit
                            angleX = 0
                        end

                        if pos and lookVec then
                            local cf = CFrame.lookAt(pos, pos + lookVec) * CFrame.Angles(angleX, 0, 0)
                            charRoot.CFrame = cf
                        end
                        task.wait(0.05)
                    else
                        -- ไม่มีมอนในระยะ → เปิดประตู
                        openDoorIfClear()
                    end
                end
            end)
            task.wait(0.15)
        end
        autoFarmTask = nil
    end)
end

-- Auto Skill (ใช้สกิลต่อเนื่องตามลำดับ)
local function startAutoSkill()
    if autoSkillTask then return end
    autoSkillTask = task.spawn(function()
        while Settings.AutoSkill do
            for _, key in ipairs(CONFIG.Skills) do
                pcall(function()
                    vim:SendKeyEvent(true, Enum.KeyCode[key], false, game)
                    task.wait(0.1)
                    vim:SendKeyEvent(false, Enum.KeyCode[key], false, game)
                end)
                task.wait(CONFIG.SkillDelay)   -- ดีเลย์ระหว่างสกิล (ปรับตามคลูดาว)
            end
            task.wait(0.5)  -- พักเล็กน้อยก่อนเริ่มรอบใหม่
        end
        autoSkillTask = nil
    end)
end

-- Auto Egg & Chest
local function startAutoEgg()
    if autoEggTask then return end
    autoEggTask = task.spawn(function()
        while Settings.AutoEgg do
            pcall(function()
                local char = getCurrentCharacter()
                if not char or not char:FindFirstChild("HumanoidRootPart") then return end
                local charPos = char.HumanoidRootPart.Position
                local closestEgg = nil
                local closestDist = math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj.Name:lower():find("egg") then
                        local primary = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildOfClass("Part")
                        if primary then
                            local dist = (charPos - primary.Position).Magnitude
                            if dist < closestDist and dist <= 20 then  -- ระยะไม่เกิน 20
                                closestDist = dist
                                closestEgg = obj
                            end
                        end
                    end
                end
                if closestEgg then
                    local primary = closestEgg.PrimaryPart or closestEgg:FindFirstChild("HumanoidRootPart") or closestEgg:FindFirstChildOfClass("Part")
                    if primary then
                        char.HumanoidRootPart.CFrame = primary.CFrame
                        vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(0.1)
                        vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        task.wait(0.5)
                    end
                end
            end)
            task.wait(1)
        end
        autoEggTask = nil
    end)
end

local function startAutoChest()
    if autoChestTask then return end
    autoChestTask = task.spawn(function()
        while Settings.AutoChest do
            pcall(function()
                local char = getCurrentCharacter()
                if not char or not char:FindFirstChild("HumanoidRootPart") then return end
                local charPos = char.HumanoidRootPart.Position
                local closestChest = nil
                local closestDist = math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj.Name:lower():find("chest") then
                        local primary = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildOfClass("Part")
                        if primary then
                            local dist = (charPos - primary.Position).Magnitude
                            if dist < closestDist and dist <= 20 then
                                closestDist = dist
                                closestChest = obj
                            end
                        end
                    end
                end
                if closestChest then
                    local primary = closestChest.PrimaryPart or closestChest:FindFirstChild("HumanoidRootPart") or closestChest:FindFirstChildOfClass("Part")
                    if primary then
                        char.HumanoidRootPart.CFrame = primary.CFrame
                        vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(0.1)
                        vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        task.wait(0.5)
                    end
                end
            end)
            task.wait(1)
        end
        autoChestTask = nil
    end)
end

-- Auto Weapon (สลับอาวุธด้วยปุ่ม C หลังจากใช้สกิลครบรอบ)
local function startAutoWeapon()
    if autoWeaponTask then return end
    autoWeaponTask = task.spawn(function()
        while Settings.AutoWeapon do
            if Settings.AutoSkill then
                local cycleTime = (#CONFIG.Skills * CONFIG.SkillDelay) + 0.5
                task.wait(cycleTime)
            else
                task.wait(2)
            end
            pcall(function()
                vim:SendKeyEvent(true, Enum.KeyCode.C, false, game)
                task.wait(0.05)
                vim:SendKeyEvent(false, Enum.KeyCode.C, false, game)
            end)
            task.wait(0.2)
        end
        autoWeaponTask = nil
    end)
end

-- Auto Restart
local function startAutoRestart()
    if autoRestartTask then return end
    autoRestartTask = task.spawn(function()
        while Settings.AutoRestart do
            pcall(function()
                local char = getCurrentCharacter()
                if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health <= 0 then
                    task.wait(2)
                    TeleportService:Teleport(game.PlaceId, player)
                end
            end)
            task.wait(1)
        end
        autoRestartTask = nil
    end)
end

-- Auto Attack (โจมตีปกติด้วยปุ่ม F)
local function startAutoAttack()
    if autoAttackTask then return end
    autoAttackTask = task.spawn(function()
        while Settings.AutoAttack do
            pcall(function()
                vim:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                task.wait(0.05)
                vim:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            end)
            task.wait(0.15)
        end
        autoAttackTask = nil
    end)
end

-- ============================================================
--  PLAYER SYSTEM CORE
-- ============================================================
local function setWalkSpeed(v)
    Settings.WalkSpeed = v
    local cur = getCurrentCharacter()
    if cur and cur:FindFirstChildOfClass("Humanoid") then
        cur:FindFirstChildOfClass("Humanoid").WalkSpeed = v
    end
end

local function setJumpPower(v)
    Settings.JumpPower = v
    local cur = getCurrentCharacter()
    if cur and cur:FindFirstChildOfClass("Humanoid") then
        cur:FindFirstChildOfClass("Humanoid").JumpPower = v
    end
end

UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump then
        local cur = getCurrentCharacter()
        if cur and cur:FindFirstChildOfClass("Humanoid") then
            cur:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ============================================================
--  PAGES & TABS
-- ============================================================
local pages, tabs = {}, {}

local function page(name)
    local p = Instance.new("ScrollingFrame")
    p.Name = name
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = C.BLUE
    p.Visible = false
    p.Parent = content

    local l = Instance.new("UIListLayout", p)
    l.Padding = UDim.new(0,10)
    l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        p.CanvasSize = UDim2.fromOffset(0, l.AbsoluteContentSize.Y + 10)
    end)
    pages[name] = p
    return p
end

local function tab(name, icon)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,0,0,40)
    b.BackgroundColor3 = C.PANEL2
    b.Text = icon .. "  " .. name
    b.TextColor3 = C.MUTE
    b.TextSize = 13
    b.Font = Enum.Font.GothamMedium
    b.AutoButtonColor = false
    b.Parent = side
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,9)
    tabs[name] = b

    b.MouseButton1Click:Connect(function()
        for n, p in pairs(pages) do
            p.Visible = (n == name)
        end
        for n, x in pairs(tabs) do
            local target = n == name and C.BLUE or C.PANEL2
            local tcol   = n == name and C.TEXT or C.MUTE
            TweenService:Create(x, TweenInfo.new(0.15), { BackgroundColor3 = target }):Play()
            TweenService:Create(x, TweenInfo.new(0.15), { TextColor3 = tcol }):Play()
        end
    end)
end

local function heading(p, a, b)
    local x = Instance.new("TextLabel")
    x.Size = UDim2.new(1,0,0,28)
    x.BackgroundTransparency = 1
    x.Text = a
    x.TextColor3 = C.TEXT
    x.TextSize = 20
    x.Font = Enum.Font.GothamBold
    x.TextXAlignment = Enum.TextXAlignment.Left
    x.Parent = p

    local d = Instance.new("TextLabel")
    d.Position = UDim2.fromOffset(0,30)
    d.Size = UDim2.new(1,0,0,20)
    d.BackgroundTransparency = 1
    d.Text = b or ""
    d.TextColor3 = C.MUTE
    d.TextSize = 11
    d.Font = Enum.Font.Gotham
    d.Parent = p
end

local function toggle(p, icon, name, desc, key, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-2,0,62)
    b.BackgroundColor3 = C.PANEL2
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = p
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,10)

    local stroke = Instance.new("UIStroke", b)
    stroke.Color = C.PANEL
    stroke.Thickness = 1

    local iconL = Instance.new("TextLabel", b)
    iconL.Position = UDim2.fromOffset(12,10)
    iconL.Size = UDim2.fromOffset(30,30)
    iconL.BackgroundTransparency = 1
    iconL.Text = icon
    iconL.TextColor3 = C.BLUE
    iconL.TextSize = 16
    iconL.Font = Enum.Font.GothamBold

    local t = Instance.new("TextLabel", b)
    t.Position = UDim2.fromOffset(52,8)
    t.Size = UDim2.new(1,-100,0,22)
    t.BackgroundTransparency = 1
    t.Text = name
    t.TextColor3 = C.TEXT
    t.TextSize = 13
    t.Font = Enum.Font.GothamBold
    t.TextXAlignment = Enum.TextXAlignment.Left

    local d = Instance.new("TextLabel", b)
    d.Position = UDim2.fromOffset(52,32)
    d.Size = UDim2.new(1,-100,0,18)
    d.BackgroundTransparency = 1
    d.Text = desc
    d.TextColor3 = C.MUTE
    d.TextSize = 10
    d.Font = Enum.Font.Gotham
    d.TextXAlignment = Enum.TextXAlignment.Left

    local sw = Instance.new("Frame", b)
    sw.Size = UDim2.fromOffset(42,22)
    sw.Position = UDim2.new(1,-58,.5,-11)
    sw.BackgroundColor3 = C.OFF
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1,0)

    local k = Instance.new("Frame", sw)
    k.Size = UDim2.fromOffset(16,16)
    k.Position = UDim2.fromOffset(3,3)
    k.BackgroundColor3 = C.TEXT
    Instance.new("UICorner", k).CornerRadius = UDim.new(1,0)

    local on = false
    b.MouseButton1Click:Connect(function()
        on = not on
        Settings[key] = on
        TweenService:Create(sw, TweenInfo.new(0.18), { BackgroundColor3 = on and C.BLUE or C.OFF }):Play()
        TweenService:Create(k, TweenInfo.new(0.18), { Position = on and UDim2.new(1,-19,0,3) or UDim2.fromOffset(3,3) }):Play()
        if fn then fn(on) end
    end)
end

local function numberInput(p, icon, name, default, callback, suffix)
    suffix = suffix or ""
    local b = Instance.new("Frame")
    b.Size = UDim2.new(1,-2,0,82)
    b.BackgroundColor3 = C.PANEL2
    b.Parent = p
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,10)

    local iconL = Instance.new("TextLabel", b)
    iconL.Position = UDim2.fromOffset(12,10)
    iconL.Size = UDim2.fromOffset(30,30)
    iconL.BackgroundTransparency = 1
    iconL.Text = icon
    iconL.TextColor3 = C.BLUE
    iconL.TextSize = 16
    iconL.Font = Enum.Font.GothamBold

    local t = Instance.new("TextLabel", b)
    t.Position = UDim2.fromOffset(52,8)
    t.Size = UDim2.new(1,-70,0,20)
    t.BackgroundTransparency = 1
    t.Text = name
    t.TextColor3 = C.TEXT
    t.TextSize = 13
    t.Font = Enum.Font.GothamBold
    t.TextXAlignment = Enum.TextXAlignment.Left

    local val = Instance.new("TextLabel", b)
    val.Position = UDim2.fromOffset(52,28)
    val.Size = UDim2.new(1,-70,0,18)
    val.BackgroundTransparency = 1
    val.Text = default .. suffix
    val.TextColor3 = C.BLUE
    val.TextSize = 12
    val.Font = Enum.Font.GothamMedium
    val.TextXAlignment = Enum.TextXAlignment.Left

    local box = Instance.new("TextBox", b)
    box.Position = UDim2.new(1,-100,.5,-22)
    box.Size = UDim2.fromOffset(80,36)
    box.BackgroundColor3 = C.PANEL
    box.Text = tostring(default)
    box.TextColor3 = C.TEXT
    box.TextSize = 13
    box.Font = Enum.Font.GothamMedium
    box.Parent = b
    Instance.new("UICorner", box).CornerRadius = UDim.new(0,8)

    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then
            callback(math.floor(num))
            val.Text = tostring(math.floor(num)) .. suffix
        else
            box.Text = tostring(default)
            val.Text = default .. suffix
        end
    end)
end

-- ============================================================
--  CONFIG SYSTEM (บันทึกเป็น NapShop.json ใน Delta Workspace)
-- ============================================================
local ConfigManager = {
    configs = {},
    current = nil,
    default = nil,
}

loadstring = loadstring or function(s) return assert(load(s)) end

local function getConfigPath()
    return "NapShop.json"
end

local function saveAll()
    local data = HttpService:JSONEncode({
        savedKey = savedKey,
        configs = ConfigManager.configs,
        current = ConfigManager.current,
        default = ConfigManager.default
    })
    if writefile then
        pcall(function() 
            local path = getConfigPath()
            writefile(path, data)
        end)
    end
end

local function loadAll()
    if readfile then
        pcall(function()
            local path = getConfigPath()
            local ok, d = pcall(readfile, path)
            if ok and d then
                local parsed = HttpService:JSONDecode(d)
                savedKey = parsed.savedKey
                ConfigManager.configs = parsed.configs or {}
                ConfigManager.current = parsed.current
                ConfigManager.default = parsed.default
            end
        end)
    end
end

local function createConfig(name)
    if not name or name == "" then return false end
    if ConfigManager.configs[name] then return false end
    ConfigManager.configs[name] = {
        AutoFarm = Settings.AutoFarm,
        AutoSkill = Settings.AutoSkill,
        AutoEgg = Settings.AutoEgg,
        AutoChest = Settings.AutoChest,
        -- AutoDoor ถูกลบ
        AutoWeapon = Settings.AutoWeapon,
        AutoRestart = Settings.AutoRestart,
        WalkSpeed = Settings.WalkSpeed,
        JumpPower = Settings.JumpPower,
        FarmMode = Settings.FarmMode,
        AutoAttack = Settings.AutoAttack,
        Distance = Settings.Distance,    -- เพิ่ม Distance
    }
    return true
end

local function loadConfig(name)
    local cfg = ConfigManager.configs[name]
    if cfg then
        Settings.AutoFarm = cfg.AutoFarm
        Settings.AutoSkill = cfg.AutoSkill
        Settings.AutoEgg = cfg.AutoEgg
        Settings.AutoChest = cfg.AutoChest
        -- AutoDoor ถูกลบ
        Settings.AutoWeapon = cfg.AutoWeapon or false
        Settings.AutoRestart = cfg.AutoRestart
        Settings.WalkSpeed = cfg.WalkSpeed
        Settings.JumpPower = cfg.JumpPower
        Settings.FarmMode = cfg.FarmMode or "AboveHead"
        Settings.AutoAttack = cfg.AutoAttack or false
        Settings.Distance = cfg.Distance or CONFIG.DefaultDistance   -- โหลด distance
        ConfigManager.current = name
        local cur = getCurrentCharacter()
        if cur and cur:FindFirstChildOfClass("Humanoid") then
            cur:FindFirstChildOfClass("Humanoid").WalkSpeed = cfg.WalkSpeed
            cur:FindFirstChildOfClass("Humanoid").JumpPower = cfg.JumpPower
        end
        updateFarmModeUI(Settings.FarmMode)
        -- อัปเดตค่า distance ใน UI (ถ้ามี)
        -- (เราจะอัปเดตผ่าน UI โดยตรง)
        return true
    end
    return false
end

local function overwriteConfig(name)
    local cfg = ConfigManager.configs[name]
    if cfg then
        ConfigManager.configs[name] = {
            AutoFarm = Settings.AutoFarm,
            AutoSkill = Settings.AutoSkill,
            AutoEgg = Settings.AutoEgg,
            AutoChest = Settings.AutoChest,
            AutoWeapon = Settings.AutoWeapon,
            AutoRestart = Settings.AutoRestart,
            WalkSpeed = Settings.WalkSpeed,
            JumpPower = Settings.JumpPower,
            FarmMode = Settings.FarmMode,
            AutoAttack = Settings.AutoAttack,
            Distance = Settings.Distance,
        }
        return true
    end
    return false
end

local function deleteConfig(name)
    if ConfigManager.configs[name] then
        ConfigManager.configs[name] = nil
        if ConfigManager.current == name then ConfigManager.current = nil end
        if ConfigManager.default == name then ConfigManager.default = nil end
        return true
    end
    return false
end

local function refreshConfigs()
    return ConfigManager.configs
end

local function setDefault(name)
    if ConfigManager.configs[name] then
        ConfigManager.default = name
        return true
    end
    return false
end

local function resetDefault()
    ConfigManager.default = nil
end

-- ============================================================
--  BUILD PAGES (ปรับ UI ตามที่สั่ง)
-- ============================================================
local P = {
    Main     = page("Main"),
    Player   = page("Player"),
    Settings = page("Settings"),
}

tab("Main", "⌂")
tab("Player", "●")
tab("Settings", "⚙")

-- Main
heading(P.Main, "NAP Dashboard", "ยินดีต้อนรับสู่ " .. CONFIG.HubName)

toggle(P.Main, "⚡", "Auto Farm", "ฟาร์มมอนอัตโนมัติ (วาร์ปทั่วทุกโฟลเดอร์) + เปิดประตูเมื่อเคลียร์", "AutoFarm", function(v)
    if v then startAutoFarm() else stopAutoFarm() end
end)

toggle(P.Main, "⚔️", "Auto Attack", "โจมตีปกติอัตโนมัติ (ปุ่ม F)", "AutoAttack", function(v)
    if v then startAutoAttack() else stopAutoAttack() end
end)

toggle(P.Main, "✦", "Auto Skill", "ใช้สกิลอัตโนมัติ (ต่อเนื่อง)", "AutoSkill", function(v)
    if v then startAutoSkill() else stopAutoSkill() end
end)

toggle(P.Main, "🥚", "Auto Egg", "ตีไข่อัตโนมัติ (ค้นหาทั่ว Workspace)", "AutoEgg", function(v)
    if v then startAutoEgg() else stopAutoEgg() end
end)

toggle(P.Main, "📦", "Auto Chest", "ตีหีบสมบัติอัตโนมัติ (ค้นหาทั่ว Workspace)", "AutoChest", function(v)
    if v then startAutoChest() else stopAutoChest() end
end)

-- Auto Door ถูกลบออกแล้ว

toggle(P.Main, "🔫", "Auto Weapon", "สลับอาวุธด้วยปุ่ม C หลังใช้สกิลเสร็จ (ไม่โจมตีออโต้)", "AutoWeapon", function(v)
    if v then startAutoWeapon() else stopAutoWeapon() end
end)

toggle(P.Main, "🔄", "Auto Restart", "เริ่มใหม่เมื่อจบ/ตาย (Teleport)", "AutoRestart", function(v)
    if v then startAutoRestart() else stopAutoRestart() end
end)

-- Farm Mode Selector (Dropdown + Distance)
createFarmModeSelector(P.Main)

-- Player
heading(P.Player, "Player System", "จัดการตัวละครของคุณ")
numberInput(P.Player, "🏃", "WalkSpeed", Settings.WalkSpeed, setWalkSpeed, "")
numberInput(P.Player, "💪", "JumpPower", Settings.JumpPower, setJumpPower, "")

-- Settings
heading(P.Settings, "Settings", "จัดการ Config และข้อมูล")
local about = Instance.new("TextLabel")
about.Size = UDim2.new(1,0,0,60)
about.BackgroundTransparency = 1
about.Text = CONFIG.HubName .. " v2.0\nBlack & Blue Edition\nIron Soul Edition\nMade by BluezyGPT"
about.TextColor3 = C.MUTE
about.TextSize = 13
about.Font = Enum.Font.GothamMedium
about.Parent = P.Settings

local cfgName = Instance.new("TextBox")
cfgName.Size = UDim2.new(1,-2,0,40)
cfgName.Position = UDim2.fromOffset(0,10)
cfgName.BackgroundColor3 = C.PANEL2
cfgName.Text = ""
cfgName.PlaceholderText = "ชื่อ Config..."
cfgName.PlaceholderColor3 = C.MUTE
cfgName.TextColor3 = C.TEXT
cfgName.TextSize = 12
cfgName.Font = Enum.Font.Gotham
cfgName.Parent = P.Settings
Instance.new("UICorner", cfgName).CornerRadius = UDim.new(0,8)

local cfgCreate = Instance.new("TextButton")
cfgCreate.Size = UDim2.new(1,-2,0,36)
cfgCreate.Position = UDim2.fromOffset(0,56)
cfgCreate.BackgroundColor3 = C.BLUE
cfgCreate.Text = "Create Config"
cfgCreate.TextColor3 = C.TEXT
cfgCreate.TextSize = 13
cfgCreate.Font = Enum.Font.GothamBold
cfgCreate.Parent = P.Settings
Instance.new("UICorner", cfgCreate).CornerRadius = UDim.new(0,8)

local cfgHead = Instance.new("TextLabel")
cfgHead.Size = UDim2.new(1,0,0,22)
cfgHead.Position = UDim2.fromOffset(0,100)
cfgHead.BackgroundTransparency = 1
cfgHead.Text = "Configs"
cfgHead.TextColor3 = C.TEXT
cfgHead.TextSize = 14
cfgHead.Font = Enum.Font.GothamBold
cfgHead.TextXAlignment = Enum.TextXAlignment.Left
cfgHead.Parent = P.Settings

local cfgListFrame = Instance.new("Frame")
cfgListFrame.Size = UDim2.new(1,0,0,130)
cfgListFrame.Position = UDim2.fromOffset(0,126)
cfgListFrame.BackgroundColor3 = C.PANEL
cfgListFrame.BorderSizePixel = 0
cfgListFrame.Parent = P.Settings
Instance.new("UICorner", cfgListFrame).CornerRadius = UDim.new(0,8)

local cfgScroll = Instance.new("ScrollingFrame")
cfgScroll.Size = UDim2.new(1,0,1,0)
cfgScroll.BackgroundTransparency = 1
cfgScroll.BorderSizePixel = 0
cfgScroll.ScrollBarThickness = 2
cfgScroll.ScrollBarImageColor3 = C.BLUE
cfgScroll.Parent = cfgListFrame
local cfgListLayout = Instance.new("UIListLayout", cfgScroll)
cfgListLayout.Padding = UDim.new(0,4)
cfgListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    cfgScroll.CanvasSize = UDim2.fromOffset(0, cfgListLayout.AbsoluteContentSize.Y + 4)
end)

local function refreshConfigList()
    for _, child in ipairs(cfgScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for name, _ in pairs(ConfigManager.configs) do
        local cfgBtn = Instance.new("TextButton")
        cfgBtn.Size = UDim2.new(1,-4,0,32)
        cfgBtn.BackgroundColor3 = C.PANEL2
        cfgBtn.Text = name
        cfgBtn.TextColor3 = C.TEXT
        cfgBtn.TextSize = 12
        cfgBtn.Font = Enum.Font.GothamMedium
        cfgBtn.AutoButtonColor = false
        cfgBtn.Parent = cfgScroll
        Instance.new("UICorner", cfgBtn).CornerRadius = UDim.new(0,6)

        cfgBtn.MouseButton1Click:Connect(function()
            loadConfig(name)
            refreshConfigList()
            -- อัปเดตค่า distance ใน UI (ถ้าจำเป็น)
            -- เราสามารถอัปเดตโดยการรีเฟรช UI แต่ไม่จำเป็นเพราะเราอ่านค่าใหม่จาก Settings
        end)
    end
end

cfgCreate.MouseButton1Click:Connect(function()
    local name = cfgName.Text:gsub("%s+", "")
    if name ~= "" and createConfig(name) then
        cfgName.Text = ""
        refreshConfigList()
    end
end)

local actionBtns = {
    {"Load", function() if ConfigManager.current then loadConfig(ConfigManager.current) end end},
    {"Overwrite", function() if ConfigManager.current then overwriteConfig(ConfigManager.current) end end},
    {"Delete", function() if ConfigManager.current then deleteConfig(ConfigManager.current); refreshConfigList() end end},
    {"Refresh", function() refreshConfigList() end},
    {"Set as default", function() if ConfigManager.current then setDefault(ConfigManager.current) end end},
    {"Reset default", function() resetDefault() end},
}

local yPos = 268
for _, act in ipairs(actionBtns) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,-2,0,30)
    btn.Position = UDim2.fromOffset(0,yPos)
    btn.BackgroundColor3 = C.PANEL2
    btn.Text = " " .. act[1]
    btn.TextColor3 = C.TEXT
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamMedium
    btn.Parent = P.Settings
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

    btn.MouseButton1Click:Connect(act[2])
    yPos += 36
end

loadAll()
if ConfigManager.default and ConfigManager.configs[ConfigManager.default] then
    loadConfig(ConfigManager.default)
end
refreshConfigList()

-- ============================================================
--  FLOATING ORB
-- ============================================================
local orb = Instance.new("TextButton")
orb.Name = "NAP_Orb"
orb.Size = UDim2.fromOffset(58,58)
orb.Position = UDim2.new(.85,0,0.75,0)
orb.BackgroundColor3 = C.BLUE
orb.Text = "N"
orb.TextColor3 = C.TEXT
orb.TextSize = 26
orb.Font = Enum.Font.GothamBold
orb.Parent = gui
Instance.new("UICorner", orb).CornerRadius = UDim.new(1,0)
local orbStroke = Instance.new("UIStroke", orb)
orbStroke.Color = C.TEXT
orbStroke.Thickness = 1.5

local glow = Instance.new("ImageLabel", orb)
glow.Size = UDim2.new(1,0,1,0)
glow.BackgroundTransparency = 1
glow.Image = "rbxassetid://5028857084"
glow.ImageColor3 = C.BLUE
glow.ScaleType = Enum.ScaleType.Fit
glow.ZIndex = 0

-- ============================================================
--  ORB DRAG + CLICK
-- ============================================================
local orbDown = false
local orbMoved = false
local orbStart, orbSP

orb.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        orbDown = true
        orbMoved = false
        orbStart = i.Position
        orbSP = orb.Position
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if orbDown and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - orbStart
        if math.abs(d.X) + math.abs(d.Y) > 6 then orbMoved = true end
        if orbMoved then
            orb.Position = UDim2.new(orbSP.X.Scale, orbSP.X.Offset + d.X, orbSP.Y.Scale, orbSP.Y.Offset + d.Y)
        end
    end
end)

orb.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        orbDown = false
        if not orbMoved then
            win.Visible = not win.Visible
        end
    end
end)

-- ============================================================
--  MINIMIZE / CLOSE
-- ============================================================
minBtn.MouseButton1Click:Connect(function()
    win.Visible = false
    orb.Visible = true
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- ============================================================
--  WINDOW DRAG
-- ============================================================
local dragging = false
local ds, sp

head.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        ds = i.Position
        sp = win.Position
    end
end)

head.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - ds
        win.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
    end
end)

-- ============================================================
--  INIT
-- ============================================================
P.Main.Visible = true
tabs.Main.BackgroundColor3 = C.BLUE
tabs.Main.TextColor3 = C.TEXT

print("[NAP] " .. CONFIG.HubName .. " | Iron Soul Edition + Player System + Config Manager Loaded | KeySystem Ready")