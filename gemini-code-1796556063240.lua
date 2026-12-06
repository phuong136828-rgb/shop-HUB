-- ==========================================
-- PK HUB - BLOX FRUITS (FULL & COMPLETE)
-- ==========================================
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/hdanhhub/hdanhhub/refs/heads/main/fixlagbyhdanh.lua"))()
end)

-- ==========================================
-- SERVICES
-- ==========================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

-- PLAYER & CHARACTER
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui", 5)
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Cập nhật Character khi hồi sinh
Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    HumanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
end)

-- ==========================================
-- LOAD UI LIBRARY (PK HUB)
-- ==========================================
Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hdanhhub/UI/refs/heads/main/ui_BananaHub_final.lua"))()

Window = Library:CreateWindow({
    Title = "PK Hub",
    Desc = "- Blox Fruit | PvP & Auto Farm",
    Image = "rbxassetid://123613996022560"
})

-- ========================================================
-- HELPER: Proxy & WrapTab
-- ========================================================
local function makeProxy(obj, callbackHolder)
    local proxy = {}
    setmetatable(proxy, {
        __index = function(_, k)
            if k == "OnChanged" then
                return function(_, fn)
                    callbackHolder.extra = fn
                    return proxy
                end
            end
            if k == "SetStage" and obj.SetStage then
                return function(_, v) pcall(obj.SetStage, v) end
            end
            if k == "SetValue" then
                return function(_, v)
                    if obj.SetValue then
                        local ok = pcall(obj.SetValue, v)
                        if not ok then pcall(function() obj:SetValue(v) end) end
                    end
                end
            end
            if k == "GetValue" then
                return function(_)
                    if obj.GetValue then
                        local ok, val = pcall(obj.GetValue)
                        if ok then return val end
                        local ok2, val2 = pcall(function() return obj:GetValue() end)
                        return val2
                    end
                end
            end
            if k == "SetText" or k == "SetDesc" then
                return function(_, t)
                    if obj.SetText then pcall(obj.SetText, obj, t)
                    elseif obj.SetDesc then pcall(obj.SetDesc, obj, t) end
                end
            end
            if k == "GetNewList" then
                return function(_, list)
                    if obj.GetNewList then pcall(obj.GetNewList, obj, list) end
                end
            end
            if k == "ClearText" then
                return function(_, v)
                    if obj.ClearText then pcall(obj.ClearText, obj, v) end
                end
            end
            local v = rawget(obj, k) or (type(obj) == "table" and obj[k])
            if type(v) == "function" then
                return function(_, ...) return pcall(v, obj, ...) end
            end
            return v
        end
    })
    return proxy
end

local function wrapTab(rawTab)
    local _currentSection = nil
    local _nextIsRight = false

    local function ensureSection()
        if not _currentSection then
            _currentSection = rawTab:AddLeftGroupbox(" ")
        end
    end

    local wrapped = {}

    function wrapped:AddSection(name)
        if _nextIsRight then
            _currentSection = rawTab:AddRightGroupbox(name or " ")
            _nextIsRight = false
        else
            _currentSection = rawTab:AddLeftGroupbox(name or " ")
            _nextIsRight = true
        end
        return _currentSection
    end

    function wrapped:AddToggle(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v)
            if origCb then pcall(origCb, v) end
            if holder.extra then pcall(holder.extra, v) end
        end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil
        setting.Description = nil
        local obj = _currentSection:AddToggle(id, setting)
        return makeProxy(obj, holder)
    end

    function wrapped:AddButton(setting, cb)
        ensureSection()
        if type(setting) == "table" then
            setting["Description"] = nil
            setting.Description = nil
        end
        local proxy = _currentSection:AddButton(setting, cb)
        if proxy then
            return makeProxy(proxy, {})
        end
    end

    function wrapped:AddDropdown(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v)
            if origCb then pcall(origCb, v) end
            if holder.extra then pcall(holder.extra, v) end
        end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil
        setting.Description = nil
        local obj = _currentSection:AddDropdown(id, setting)
        return makeProxy(obj, holder)
    end

    function wrapped:AddSlider(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v)
            if origCb then pcall(origCb, v) end
            if holder.extra then pcall(holder.extra, v) end
        end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil
        setting.Description = nil
        local obj = _currentSection:AddSlider(setting)
        return makeProxy(obj, holder)
    end

    function wrapped:AddInput(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v)
            if origCb then pcall(origCb, v) end
            if holder.extra then pcall(holder.extra, v) end
        end
        setting["Callback"] = setting.Callback
        local obj = _currentSection:AddInput(id, setting)
        return makeProxy(obj, holder)
    end

    function wrapped:AddParagraph(setting)
        ensureSection()
        local title = setting.Title or setting["Title"] or ""
        local desc  = setting.Description or setting["Description"] or setting.Desc or ""
        local txt   = desc ~= "" and (title .. "\n" .. desc) or title
        local obj = _currentSection:AddLabel(txt)
        return makeProxy(obj, {})
    end

    function wrapped:AddLabel(text)
        ensureSection()
        local obj = _currentSection:AddLabel(text)
        return makeProxy(obj, {})
    end

    return wrapped
end

-- ==========================================
-- TẠO CÁC TABS (BAO GỒM TAB PK CHUYÊN DỤNG)
-- ==========================================
Tabs = {
    ["Info"]     = wrapTab(Window:AddTab("Thông Tin")),
    ["PK"]       = wrapTab(Window:AddTab("Chiến Đấu PK")),
    ["Main"]     = wrapTab(Window:AddTab("Cày Cấp")),
    ["Sea"]      = wrapTab(Window:AddTab("Sự Kiện Biển")),
    ["Item"]     = wrapTab(Window:AddTab("Vật Phẩm & Kiếm")),
    ["Stats"]    = wrapTab(Window:AddTab("Chỉ Số")),
    ["Player"]   = wrapTab(Window:AddTab("Người Chơi")),
    ["Teleport"] = wrapTab(Window:AddTab("Dịch Chuyển")),
    ["Visual"]   = wrapTab(Window:AddTab("ESP & Hiển Thị")),
    ["Fruit"]    = wrapTab(Window:AddTab("Trái Ác Quỷ")),
    ["Raid"]     = wrapTab(Window:AddTab("Đột Kích (Raid)")),
    ["Race"]     = wrapTab(Window:AddTab("Chủng Tộc V4")),
    ["Shop"]     = wrapTab(Window:AddTab("Cửa Hàng")),
    ["Misc"]     = wrapTab(Window:AddTab("Cài Đặt & Khác")),
}

-- ==========================================
-- THEME DARK NAVY (#16213e) & CRIMSON (#e94560)
-- ==========================================
pcall(function()
    local DarkBg      = Color3.fromRGB(22, 33, 62)    -- #16213e
    local BoxBg       = Color3.fromRGB(15, 23, 42)
    local Crimson     = Color3.fromRGB(233, 69, 96)   -- #e94560
    local CrimsonDark = Color3.fromRGB(180, 40, 65)
    local TextWhite   = Color3.fromRGB(240, 244, 248)
    local TextSub     = Color3.fromRGB(180, 190, 210)

    if Library.SetTheme then
        Library:SetTheme({
            Background         = DarkBg,
            Accent             = Crimson,
            PrimaryText        = TextWhite,
            SecondaryText      = TextSub,
            Divider            = CrimsonDark,
            Header             = BoxBg,
            Box                = BoxBg,
            Button             = Crimson,
            Hover              = Color3.fromRGB(255, 85, 110),
            Toggle             = Crimson,
            ToggleBackground   = BoxBg,
            Dropdown           = BoxBg,
            DropdownBackground = DarkBg,
            Scrollbar          = Crimson,
            Outline            = Crimson,
            Shadow             = Color3.fromRGB(10, 14, 28),
        })
    end

    task.spawn(function()
        task.wait(0.5)
        for _, gui in pairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                for _, desc in pairs(gui:GetDescendants()) do
                    if desc:IsA("Frame") or desc:IsA("ScrollingFrame") then
                        if desc.BackgroundTransparency < 1 then
                            desc.BackgroundColor3 = DarkBg
                        end
                    elseif desc:IsA("TextButton") then
                        desc.BackgroundColor3 = Crimson
                        desc.TextColor3 = TextWhite
                    elseif desc:IsA("TextLabel") then
                        desc.TextColor3 = TextWhite
                    elseif desc:IsA("UIStroke") then
                        desc.Color = Crimson
                    end
                end
            end
        end
    end)
end)

Library:Notify({
    Title = "PK Hub",
    Description = "Đã tải thành công PK Hub Full!\nSẵn sàng chiến đấu & cày cấp.",
    Duration = 4
})

-- Anti AFK
Player.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait()
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

-- ==========================================
-- BIẾN TOÀN CỤC & KIỂM TRA SEA
-- ==========================================
local PlaceId = game.PlaceId
Sea1 = (PlaceId == 2753915549)
Sea2 = (PlaceId == 4442272183)
Sea3 = (PlaceId == 7449423635)
if not (Sea1 or Sea2 or Sea3) then
    Sea1, Sea2, Sea3 = true, true, true
end

_G.Fast_Delay = 1e-9
Pos = CFrame.new(0, 30, 0)
ChooseWeapon = "Melee"
SelectWeapon = "Combat"
KillPercent = 20

-- ==========================================
-- HÀM HỖ TRỢ DI CHUYỂN & TẤN CÔNG
-- ==========================================
function Tween2(targetCF)
    if not targetCF or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = Player.Character.HumanoidRootPart
    local dist = (targetCF.Position - hrp.Position).Magnitude
    local speed = 350
    local info = TweenInfo.new(dist / speed, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(hrp, info, { CFrame = targetCF })
    tween:Play()
    if _G.StopTween2 then
        tween:Cancel()
    end
    _G.Clip2 = true
    task.wait(dist / speed)
    _G.Clip2 = false
end

function BKP(targetCF)
    if not targetCF or not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    Player.Character.HumanoidRootPart.CFrame = targetCF
    task.wait()
    Player.Character.HumanoidRootPart.CFrame = targetCF
end

function EquipTool(toolName)
    if not toolName then return end
    if Player.Backpack:FindFirstChild(toolName) then
        local tool = Player.Backpack:FindFirstChild(toolName)
        task.wait()
        if Player.Character and Player.Character:FindFirstChild("Humanoid") then
            Player.Character.Humanoid:EquipTool(tool)
        end
    end
end

function AutoHaki()
    if Player.Character and not Player.Character:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end
end

-- NoClip & BodyClip chống rơi
spawn(function()
    while task.wait() do
        pcall(function()
            if _G.AutoLevel or _G.AutoNear or _G.AutoBone or _G.AutoBoneNoQuest or _G.Cake or _G.AutoBoss or _G.AutoMaterial or _G.CastleRaid or _G.AutoPK or _G.AutoHuntBounty or _G.Clip2 then
                if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                    if not Player.Character.HumanoidRootPart:FindFirstChild("BodyClip") then
                        local bv = Instance.new("BodyVelocity")
                        bv.Name = "BodyClip"
                        bv.Parent = Player.Character.HumanoidRootPart
                        bv.MaxForce = Vector3.new(100000, 100000, 100000)
                        bv.Velocity = Vector3.new(0, 0, 0)
                    end
                    for _, part in pairs(Player.Character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            else
                if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character.HumanoidRootPart:FindFirstChild("BodyClip") then
                    Player.Character.HumanoidRootPart.BodyClip:Destroy()
                end
            end
        end)
    end
end)

-- Chống Stun khi PK / Farm
RunService.Stepped:Connect(function()
    pcall(function()
        if Player.Character and Player.Character:FindFirstChild("Stun") then
            Player.Character.Stun.Value = 0
        end
    end)
end)

-- Tắt hiệu ứng rung màn hình & hiệu ứng chết
task.defer(function()
    pcall(function()
        if ReplicatedStorage:FindFirstChild("Effect") and ReplicatedStorage.Effect:FindFirstChild("Container") and ReplicatedStorage.Effect.Container:FindFirstChild("Death") then
            local deathMod = require(ReplicatedStorage.Effect.Container.Death)
            local camShaker = require(ReplicatedStorage.Util.CameraShaker)
            if camShaker then camShaker:Stop() end
            if hookfunction then
                hookfunction(deathMod, function(...) return ... end)
            end
        end
    end)
end)

-- ==========================================
-- HỆ THỐNG TẤN CÔNG SIÊU TỐC (QUÁI + NGƯỜI CHƠI PK)
-- ==========================================
function AttackNoCoolDown(includePlayers)
    local char = Player.Character
    if not char then return end
    local tool = nil
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            tool = item
            break
        end
    end
    if not tool then return end

    local function isAlive(model)
        local hum = model and model:FindFirstChild("Humanoid")
        return hum and hum.Health > 0
    end

    local myPos = char:GetPivot().Position

    if tool:FindFirstChild("LeftClickRemote") then
        local targets = {}
        for _, v in ipairs(Workspace.Enemies:GetChildren()) do
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hrp and isAlive(v) and (hrp.Position - myPos).Magnitude <= 65 then
                table.insert(targets, v)
            end
        end
        if includePlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= Player and p.Character and isAlive(p.Character) then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and (hrp.Position - myPos).Magnitude <= 65 then
                        table.insert(targets, p.Character)
                    end
                end
            end
        end
        local counter = 1
        for _, target in ipairs(targets) do
            local dir = (target.HumanoidRootPart.Position - myPos).Unit
            pcall(function()
                tool.LeftClickRemote:FireServer(dir, counter)
            end)
            counter = counter + 1
        end
    else
        local hitList = {}
        local mainHead = nil
        for _, v in ipairs(Workspace.Enemies:GetChildren()) do
            if not v:GetAttribute("IsBoat") and isAlive(v) then
                local head = v:FindFirstChild("Head")
                if head and (myPos - head.Position).Magnitude <= 65 then
                    table.insert(hitList, { v, head })
                    mainHead = head
                end
            end
        end
        if includePlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= Player and p.Character and isAlive(p.Character) then
                    local head = p.Character:FindFirstChild("Head")
                    if head and (myPos - head.Position).Magnitude <= 65 then
                        table.insert(hitList, { p.Character, head })
                        mainHead = head
                    end
                end
            end
        end
        if not mainHead then return end
        pcall(function()
            local net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
            net:WaitForChild("RE/RegisterAttack"):FireServer(1e-9)
            net:WaitForChild("RE/RegisterHit"):FireServer(mainHead, hitList)
        end)
    end
end

-- ==========================================
-- HIỆU ỨNG TIA LỬA & ÂM THANH KHI ĐÁNH
-- ==========================================
local _fxEnabled = false
local _fxThread = nil
local _hitSounds = {
    "rbxassetid://5221806718",
    "rbxassetid://5221806728",
    "rbxassetid://341336274",
}

local function SpawnSparkFX(targetModel)
    pcall(function()
        if not targetModel or not targetModel.Parent then return end
        local hrp = targetModel:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local fx = Instance.new("Part")
        fx.Anchored = true
        fx.CanCollide = false
        fx.Size = Vector3.new(0.2, 0.2, 0.2)
        fx.Transparency = 1
        fx.Position = hrp.Position
        fx.Parent = Workspace

        local pe = Instance.new("ParticleEmitter")
        pe.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(233, 69, 96)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0)),
        })
        pe.LightEmission = 1
        pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
        pe.Speed = NumberRange.new(8, 20)
        pe.SpreadAngle = Vector2.new(180, 180)
        pe.Rate = 0
        pe.Lifetime = NumberRange.new(0.2, 0.5)
        pe.Parent = fx
        pe:Emit(25)
        game:GetService("Debris"):AddItem(fx, 0.6)
    end)
end

local function StartFXLoop()
    if _fxThread then pcall(function() task.cancel(_fxThread) end) end
    _fxThread = task.spawn(function()
        while _fxEnabled do
            pcall(function()
                if MonFarm and MonFarm ~= "" then
                    for _, mob in pairs(Workspace.Enemies:GetChildren()) do
                        if mob.Name == MonFarm and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                            SpawnSparkFX(mob)
                            break
                        end
                    end
                end
            end)
            task.wait(0.08)
        end
    end)
end

local function StopFXLoop()
    _fxEnabled = false
    if _fxThread then pcall(function() task.cancel(_fxThread) end) _fxThread = nil end
end

-- ==========================================
-- DỮ LIỆU CHECK LEVEL & BOSS
-- ==========================================
function CheckLevel()
    local lv = Player.Data.Level.Value
    if Sea1 then
        if lv <= 9 or SelectMonster == "Bandit" then
            Ms, NameQuest, QuestLv, NameMon = "Bandit", "BanditQuest1", 1, "Bandit"
            CFrameQ = CFrame.new(1060.93, 16.45, 1547.78)
            CFrameMon = CFrame.new(1038.55, 41.29, 1576.50)
        elseif lv <= 14 or SelectMonster == "Monkey" then
            Ms, NameQuest, QuestLv, NameMon = "Monkey", "JungleQuest", 1, "Monkey"
            CFrameQ = CFrame.new(-1601.65, 36.85, 153.38)
            CFrameMon = CFrame.new(-1448.14, 50.85, 63.60)
        elseif lv <= 29 or SelectMonster == "Gorilla" then
            Ms, NameQuest, QuestLv, NameMon = "Gorilla", "JungleQuest", 2, "Gorilla"
            CFrameQ = CFrame.new(-1601.65, 36.85, 153.38)
            CFrameMon = CFrame.new(-1142.64, 40.46, -515.39)
        elseif lv <= 39 or SelectMonster == "Pirate" then
            Ms, NameQuest, QuestLv, NameMon = "Pirate", "BuggyQuest1", 1, "Pirate"
            CFrameQ = CFrame.new(-1140.17, 4.75, 3827.40)
            CFrameMon = CFrame.new(-1201.08, 40.62, 3857.59)
        elseif lv <= 59 or SelectMonster == "Brute" then
            Ms, NameQuest, QuestLv, NameMon = "Brute", "BuggyQuest1", 2, "Brute"
            CFrameQ = CFrame.new(-1140.17, 4.75, 3827.40)
            CFrameMon = CFrame.new(-1387.53, 24.59, 4100.95)
        elseif lv <= 74 or SelectMonster == "Desert Bandit" then
            Ms, NameQuest, QuestLv, NameMon = "Desert Bandit", "DesertQuest", 1, "Desert Bandit"
            CFrameQ = CFrame.new(896.51, 6.43, 4390.14)
            CFrameMon = CFrame.new(984.99, 16.10, 4417.91)
        elseif lv <= 89 or SelectMonster == "Desert Officer" then
            Ms, NameQuest, QuestLv, NameMon = "Desert Officer", "DesertQuest", 2, "Desert Officer"
            CFrameQ = CFrame.new(896.51, 6.43, 4390.14)
            CFrameMon = CFrame.new(1547.15, 14.45, 4381.80)
        elseif lv <= 99 or SelectMonster == "Snow Bandit" then
            Ms, NameQuest, QuestLv, NameMon = "Snow Bandit", "SnowQuest", 1, "Snow Bandit"
            CFrameQ = CFrame.new(1386.80, 87.27, -1298.35)
            CFrameMon = CFrame.new(1356.30, 105.76, -1328.24)
        elseif lv <= 119 or SelectMonster == "Snowman" then
            Ms, NameQuest, QuestLv, NameMon = "Snowman", "SnowQuest", 2, "Snowman"
            CFrameQ = CFrame.new(1386.80, 87.27, -1298.35)
            CFrameMon = CFrame.new(1218.79, 138.01, -1488.02)
        elseif lv <= 149 or SelectMonster == "Chief Petty Officer" then
            Ms, NameQuest, QuestLv, NameMon = "Chief Petty Officer", "MarineQuest2", 1, "Chief Petty Officer"
            CFrameQ = CFrame.new(-5035.49, 28.67, 4324.18)
            CFrameMon = CFrame.new(-4931.15, 65.79, 4121.83)
        elseif lv <= 174 or SelectMonster == "Sky Bandit" then
            Ms, NameQuest, QuestLv, NameMon = "Sky Bandit", "SkyQuest", 1, "Sky Bandit"
            CFrameQ = CFrame.new(-4842.13, 717.69, -2623.04)
            CFrameMon = CFrame.new(-4955.64, 365.46, -2908.18)
        elseif lv <= 189 or SelectMonster == "Dark Master" then
            Ms, NameQuest, QuestLv, NameMon = "Dark Master", "SkyQuest", 2, "Dark Master"
            CFrameQ = CFrame.new(-4842.13, 717.69, -2623.04)
            CFrameMon = CFrame.new(-5148.16, 439.04, -2332.96)
        elseif lv <= 209 or SelectMonster == "Prisoner" then
            Ms, NameQuest, QuestLv, NameMon = "Prisoner", "PrisonerQuest", 1, "Prisoner"
            CFrameQ = CFrame.new(5310.60, 0.35, 474.94)
            CFrameMon = CFrame.new(4937.31, 0.33, 649.57)
        elseif lv <= 249 or SelectMonster == "Dangerous Prisoner" then
            Ms, NameQuest, QuestLv, NameMon = "Dangerous Prisoner", "PrisonerQuest", 2, "Dangerous Prisoner"
            CFrameQ = CFrame.new(5310.60, 0.35, 474.94)
            CFrameMon = CFrame.new(5099.66, 0.35, 1055.75)
        elseif lv <= 274 or SelectMonster == "Toga Warrior" then
            Ms, NameQuest, QuestLv, NameMon = "Toga Warrior", "ColosseumQuest", 1, "Toga Warrior"
            CFrameQ = CFrame.new(-1577.78, 7.41, -2984.48)
            CFrameMon = CFrame.new(-1872.51, 49.08, -2913.81)
        elseif lv <= 299 or SelectMonster == "Gladiator" then
            Ms, NameQuest, QuestLv, NameMon = "Gladiator", "ColosseumQuest", 2, "Gladiator"
            CFrameQ = CFrame.new(-1577.78, 7.41, -2984.48)
            CFrameMon = CFrame.new(-1521.37, 81.20, -3066.31)
        elseif lv <= 324 or SelectMonster == "Military Soldier" then
            Ms, NameQuest, QuestLv, NameMon = "Military Soldier", "MagmaQuest", 1, "Military Soldier"
            CFrameQ = CFrame.new(-5316.11, 12.26, 8517.00)
            CFrameMon = CFrame.new(-5369.00, 61.24, 8556.49)
        elseif lv <= 374 or SelectMonster == "Military Spy" then
            Ms, NameQuest, QuestLv, NameMon = "Military Spy", "MagmaQuest", 2, "Military Spy"
            CFrameQ = CFrame.new(-5316.11, 12.26, 8517.00)
            CFrameMon = CFrame.new(-5787.00, 75.82, 8651.69)
        elseif lv <= 399 or SelectMonster == "Fishman Warrior" then
            Ms, NameQuest, QuestLv, NameMon = "Fishman Warrior", "FishmanQuest", 1, "Fishman Warrior"
            CFrameQ = CFrame.new(61122.65, 18.49, 1569.39)
            CFrameMon = CFrame.new(60844.10, 98.46, 1298.39)
        elseif lv <= 449 or SelectMonster == "Fishman Commando" then
            Ms, NameQuest, QuestLv, NameMon = "Fishman Commando", "FishmanQuest", 2, "Fishman Commando"
            CFrameQ = CFrame.new(61122.65, 18.49, 1569.39)
            CFrameMon = CFrame.new(61738.39, 64.20, 1433.83)
        elseif lv <= 474 or SelectMonster == "God's Guard" then
            Ms, NameQuest, QuestLv, NameMon = "God's Guard", "SkyExp1Quest", 1, "God's Guard"
            CFrameQ = CFrame.new(-4721.86, 845.30, -1953.84)
            CFrameMon = CFrame.new(-4628.04, 866.92, -1931.23)
        elseif lv <= 524 or SelectMonster == "Shanda" then
            Ms, NameQuest, QuestLv, NameMon = "Shanda", "SkyExp1Quest", 2, "Shanda"
            CFrameQ = CFrame.new(-7863.15, 5545.51, -378.42)
            CFrameMon = CFrame.new(-7685.14, 5601.07, -441.38)
        elseif lv <= 549 or SelectMonster == "Royal Squad" then
            Ms, NameQuest, QuestLv, NameMon = "Royal Squad", "SkyExp2Quest", 1, "Royal Squad"
            CFrameQ = CFrame.new(-7903.38, 5635.98, -1410.92)
            CFrameMon = CFrame.new(-7654.25, 5637.10, -1407.75)
        elseif lv <= 624 or SelectMonster == "Royal Soldier" then
            Ms, NameQuest, QuestLv, NameMon = "Royal Soldier", "SkyExp2Quest", 2, "Royal Soldier"
            CFrameQ = CFrame.new(-7903.38, 5635.98, -1410.92)
            CFrameMon = CFrame.new(-7760.41, 5679.90, -1884.81)
        elseif lv <= 649 or SelectMonster == "Galley Pirate" then
            Ms, NameQuest, QuestLv, NameMon = "Galley Pirate", "FountainQuest", 1, "Galley Pirate"
            CFrameQ = CFrame.new(5258.27, 38.52, 4050.04)
            CFrameMon = CFrame.new(5557.16, 152.32, 3998.77)
        else
            Ms, NameQuest, QuestLv, NameMon = "Galley Captain", "FountainQuest", 2, "Galley Captain"
            CFrameQ = CFrame.new(5258.27, 38.52, 4050.04)
            CFrameMon = CFrame.new(5677.67, 92.78, 4966.63)
        end
    elseif Sea2 then
        if lv <= 724 then
            Ms, NameQuest, QuestLv, NameMon = "Raider", "Area1Quest", 1, "Raider"
            CFrameQ = CFrame.new(-427.72, 72.99, 1835.94)
            CFrameMon = CFrame.new(68.87, 93.63, 2429.67)
        elseif lv <= 774 then
            Ms, NameQuest, QuestLv, NameMon = "Mercenary", "Area1Quest", 2, "Mercenary"
            CFrameQ = CFrame.new(-427.72, 72.99, 1835.94)
            CFrameMon = CFrame.new(-864.85, 122.47, 1453.15)
        elseif lv <= 799 then
            Ms, NameQuest, QuestLv, NameMon = "Swan Pirate", "Area2Quest", 1, "Swan Pirate"
            CFrameQ = CFrame.new(635.61, 73.09, 917.81)
            CFrameMon = CFrame.new(1065.36, 137.64, 1324.37)
        elseif lv <= 874 then
            Ms, NameQuest, QuestLv, NameMon = "Factory Staff", "Area2Quest", 2, "Factory Staff"
            CFrameQ = CFrame.new(635.61, 73.09, 917.81)
            CFrameMon = CFrame.new(533.22, 128.46, 355.62)
        elseif lv <= 899 then
            Ms, NameQuest, QuestLv, NameMon = "Marine Lieutenant", "MarineQuest3", 1, "Marine Lieutenant"
            CFrameQ = CFrame.new(-2440.99, 73.04, -3217.70)
            CFrameMon = CFrame.new(-2489.26, 84.61, -3151.88)
        elseif lv <= 949 then
            Ms, NameQuest, QuestLv, NameMon = "Marine Captain", "MarineQuest3", 2, "Marine Captain"
            CFrameQ = CFrame.new(-2440.99, 73.04, -3217.70)
            CFrameMon = CFrame.new(-2335.20, 79.78, -3245.86)
        elseif lv <= 974 then
            Ms, NameQuest, QuestLv, NameMon = "Zombie", "ZombieQuest", 1, "Zombie"
            CFrameQ = CFrame.new(-5494.34, 48.50, -794.59)
            CFrameMon = CFrame.new(-5536.49, 101.08, -835.59)
        elseif lv <= 999 then
            Ms, NameQuest, QuestLv, NameMon = "Vampire", "ZombieQuest", 2, "Vampire"
            CFrameQ = CFrame.new(-5494.34, 48.50, -794.59)
            CFrameMon = CFrame.new(-5806.10, 16.72, -1164.43)
        elseif lv <= 1049 then
            Ms, NameQuest, QuestLv, NameMon = "Snow Trooper", "SnowMountainQuest", 1, "Snow Trooper"
            CFrameQ = CFrame.new(607.05, 401.44, -5370.55)
            CFrameMon = CFrame.new(535.21, 432.74, -5484.91)
        elseif lv <= 1099 then
            Ms, NameQuest, QuestLv, NameMon = "Winter Warrior", "SnowMountainQuest", 2, "Winter Warrior"
            CFrameQ = CFrame.new(607.05, 401.44, -5370.55)
            CFrameMon = CFrame.new(1234.44, 456.95, -5174.13)
        elseif lv <= 1124 then
            Ms, NameQuest, QuestLv, NameMon = "Lab Subordinate", "IceSideQuest", 1, "Lab Subordinate"
            CFrameQ = CFrame.new(-6061.84, 15.92, -4902.03)
            CFrameMon = CFrame.new(-5720.55, 63.30, -4784.61)
        elseif lv <= 1174 then
            Ms, NameQuest, QuestLv, NameMon = "Horned Warrior", "IceSideQuest", 2, "Horned Warrior"
            CFrameQ = CFrame.new(-6061.84, 15.92, -4902.03)
            CFrameMon = CFrame.new(-6292.75, 91.18, -5502.64)
        elseif lv <= 1199 then
            Ms, NameQuest, QuestLv, NameMon = "Magma Ninja", "FireSideQuest", 1, "Magma Ninja"
            CFrameQ = CFrame.new(-5429.04, 15.97, -5297.96)
            CFrameMon = CFrame.new(-5461.83, 130.36, -5836.47)
        elseif lv <= 1249 then
            Ms, NameQuest, QuestLv, NameMon = "Lava Pirate", "FireSideQuest", 2, "Lava Pirate"
            CFrameQ = CFrame.new(-5429.04, 15.97, -5297.96)
            CFrameMon = CFrame.new(-5251.18, 55.16, -4774.40)
        elseif lv <= 1274 then
            Ms, NameQuest, QuestLv, NameMon = "Ship Deckhand", "ShipQuest1", 1, "Ship Deckhand"
            CFrameQ = CFrame.new(1040.29, 125.08, 32911.03)
            CFrameMon = CFrame.new(921.12, 125.98, 33088.32)
        elseif lv <= 1299 then
            Ms, NameQuest, QuestLv, NameMon = "Ship Engineer", "ShipQuest1", 2, "Ship Engineer"
            CFrameQ = CFrame.new(1040.29, 125.08, 32911.03)
            CFrameMon = CFrame.new(886.28, 40.47, 32800.83)
        elseif lv <= 1324 then
            Ms, NameQuest, QuestLv, NameMon = "Ship Steward", "ShipQuest2", 1, "Ship Steward"
            CFrameQ = CFrame.new(971.42, 125.08, 33245.54)
            CFrameMon = CFrame.new(943.85, 129.58, 33444.36)
        elseif lv <= 1349 then
            Ms, NameQuest, QuestLv, NameMon = "Ship Officer", "ShipQuest2", 2, "Ship Officer"
            CFrameQ = CFrame.new(971.42, 125.08, 33245.54)
            CFrameMon = CFrame.new(955.38, 181.08, 33331.89)
        elseif lv <= 1374 then
            Ms, NameQuest, QuestLv, NameMon = "Arctic Warrior", "FrostQuest", 1, "Arctic Warrior"
            CFrameQ = CFrame.new(5668.13, 28.20, -6484.60)
            CFrameMon = CFrame.new(5935.45, 77.26, -6472.75)
        elseif lv <= 1424 then
            Ms, NameQuest, QuestLv, NameMon = "Snow Lurker", "FrostQuest", 2, "Snow Lurker"
            CFrameQ = CFrame.new(5668.13, 28.20, -6484.60)
            CFrameMon = CFrame.new(5628.48, 57.57, -6618.34)
        elseif lv <= 1449 then
            Ms, NameQuest, QuestLv, NameMon = "Sea Soldier", "ForgottenQuest", 1, "Sea Soldier"
            CFrameQ = CFrame.new(-3054.58, 236.87, -10147.79)
            CFrameMon = CFrame.new(-3185.01, 58.78, -9663.60)
        else
            Ms, NameQuest, QuestLv, NameMon = "Water Fighter", "ForgottenQuest", 2, "Water Fighter"
            CFrameQ = CFrame.new(-3054.58, 236.87, -10147.79)
            CFrameMon = CFrame.new(-3262.93, 298.69, -10552.52)
        end
    elseif Sea3 then
        if lv <= 1524 then
            Ms, NameQuest, QuestLv, NameMon = "Pirate Millionaire", "PiratePortQuest", 1, "Pirate Millionaire"
            CFrameQ = CFrame.new(-450.10, 107.68, 5950.72)
            CFrameMon = CFrame.new(-193.99, 56.12, 5755.78)
        elseif lv <= 1574 then
            Ms, NameQuest, QuestLv, NameMon = "Pistol Billionaire", "PiratePortQuest", 2, "Pistol Billionaire"
            CFrameQ = CFrame.new(-450.10, 107.68, 5950.72)
            CFrameMon = CFrame.new(-188.14, 84.49, 6337.04)
        elseif lv <= 1599 then
            Ms, NameQuest, QuestLv, NameMon = "Dragon Crew Warrior", "DragonCrewQuest", 1, "Dragon Crew Warrior"
            CFrameQ = CFrame.new(6735.11, 126.99, -711.09)
            CFrameMon = CFrame.new(6615.23, 50.84, -978.93)
        elseif lv <= 1624 then
            Ms, NameQuest, QuestLv, NameMon = "Dragon Crew Archer", "DragonCrewQuest", 2, "Dragon Crew Archer"
            CFrameQ = CFrame.new(6735.11, 126.99, -711.09)
            CFrameMon = CFrame.new(6818.58, 483.71, 512.72)
        elseif lv <= 1649 then
            Ms, NameQuest, QuestLv, NameMon = "Hydra Enforcer", "VenomCrewQuest", 1, "Hydra Enforcer"
            CFrameQ = CFrame.new(5446.87, 601.62, 749.45)
            CFrameMon = CFrame.new(4547.11, 1001.60, 334.19)
        elseif lv <= 1699 then
            Ms, NameQuest, QuestLv, NameMon = "Venomous Assailant", "VenomCrewQuest", 2, "Venomous Assailant"
            CFrameQ = CFrame.new(5446.87, 601.62, 749.45)
            CFrameMon = CFrame.new(4637.88, 1077.85, 882.41)
        elseif lv <= 1724 then
            Ms, NameQuest, QuestLv, NameMon = "Marine Commodore", "MarineTreeIsland", 1, "Marine Commodore"
            CFrameQ = CFrame.new(2179.98, 28.73, -6740.05)
            CFrameMon = CFrame.new(2198.00, 128.71, -7109.50)
        elseif lv <= 1774 then
            Ms, NameQuest, QuestLv, NameMon = "Marine Rear Admiral", "MarineTreeIsland", 2, "Marine Rear Admiral"
            CFrameQ = CFrame.new(2179.98, 28.73, -6740.05)
            CFrameMon = CFrame.new(3294.31, 385.41, -7048.63)
        elseif lv <= 1799 then
            Ms, NameQuest, QuestLv, NameMon = "Fishman Raider", "DeepForestIsland3", 1, "Fishman Raider"
            CFrameQ = CFrame.new(-10582.75, 331.78, -8757.66)
            CFrameMon = CFrame.new(-10553.26, 521.38, -8176.94)
        elseif lv <= 1824 then
            Ms, NameQuest, QuestLv, NameMon = "Fishman Captain", "DeepForestIsland3", 2, "Fishman Captain"
            CFrameQ = CFrame.new(-10583.09, 331.78, -8759.46)
            CFrameMon = CFrame.new(-10789.40, 427.18, -9131.44)
        elseif lv <= 1849 then
            Ms, NameQuest, QuestLv, NameMon = "Forest Pirate", "DeepForestIsland", 1, "Forest Pirate"
            CFrameQ = CFrame.new(-13232.66, 332.40, -7626.48)
            CFrameMon = CFrame.new(-13489.39, 400.30, -7770.25)
        elseif lv <= 1899 then
            Ms, NameQuest, QuestLv, NameMon = "Mythological Pirate", "DeepForestIsland", 2, "Mythological Pirate"
            CFrameQ = CFrame.new(-13232.66, 332.40, -7626.48)
            CFrameMon = CFrame.new(-13508.61, 582.46, -6985.30)
        elseif lv <= 1924 then
            Ms, NameQuest, QuestLv, NameMon = "Jungle Pirate", "DeepForestIsland2", 1, "Jungle Pirate"
            CFrameQ = CFrame.new(-12682.09, 390.88, -9902.12)
            CFrameMon = CFrame.new(-12267.10, 459.75, -10277.20)
        elseif lv <= 1974 then
            Ms, NameQuest, QuestLv, NameMon = "Musketeer Pirate", "DeepForestIsland2", 2, "Musketeer Pirate"
            CFrameQ = CFrame.new(-12682.09, 390.88, -9902.12)
            CFrameMon = CFrame.new(-13291.50, 520.47, -9904.63)
        elseif lv <= 1999 then
            Ms, NameQuest, QuestLv, NameMon = "Reborn Skeleton", "HauntedQuest1", 1, "Reborn Skeleton"
            CFrameQ = CFrame.new(-9480.80, 142.13, 5566.37)
            CFrameMon = CFrame.new(-8761.77, 183.43, 6168.33)
        elseif lv <= 2024 then
            Ms, NameQuest, QuestLv, NameMon = "Living Zombie", "HauntedQuest1", 2, "Living Zombie"
            CFrameQ = CFrame.new(-9480.80, 142.13, 5566.37)
            CFrameMon = CFrame.new(-10103.75, 238.56, 6179.75)
        elseif lv <= 2049 then
            Ms, NameQuest, QuestLv, NameMon = "Demonic Soul", "HauntedQuest2", 1, "Demonic Soul"
            CFrameQ = CFrame.new(-9516.99, 178.00, 6078.46)
            CFrameMon = CFrame.new(-9712.03, 204.69, 6193.32)
        elseif lv <= 2074 then
            Ms, NameQuest, QuestLv, NameMon = "Posessed Mummy", "HauntedQuest2", 2, "Posessed Mummy"
            CFrameQ = CFrame.new(-9516.99, 178.00, 6078.46)
            CFrameMon = CFrame.new(-9545.77, 69.61, 6339.56)
        elseif lv <= 2099 then
            Ms, NameQuest, QuestLv, NameMon = "Peanut Scout", "NutsIslandQuest", 1, "Peanut Scout"
            CFrameQ = CFrame.new(-2105.53, 37.24, -10195.50)
            CFrameMon = CFrame.new(-2150.58, 122.49, -10358.99)
        elseif lv <= 2124 then
            Ms, NameQuest, QuestLv, NameMon = "Peanut President", "NutsIslandQuest", 2, "Peanut President"
            CFrameQ = CFrame.new(-2105.53, 37.24, -10195.50)
            CFrameMon = CFrame.new(-2150.58, 122.49, -10358.99)
        elseif lv <= 2149 then
            Ms, NameQuest, QuestLv, NameMon = "Ice Cream Chef", "IceCreamIslandQuest", 1, "Ice Cream Chef"
            CFrameQ = CFrame.new(-819.37, 64.92, -10967.28)
            CFrameMon = CFrame.new(-789.94, 209.38, -11009.98)
        elseif lv <= 2199 then
            Ms, NameQuest, QuestLv, NameMon = "Ice Cream Commander", "IceCreamIslandQuest", 2, "Ice Cream Commander"
            CFrameQ = CFrame.new(-819.37, 64.92, -10967.28)
            CFrameMon = CFrame.new(-789.94, 209.38, -11009.98)
        elseif lv <= 2224 then
            Ms, NameQuest, QuestLv, NameMon = "Cookie Crafter", "CakeQuest1", 1, "Cookie Crafter"
            CFrameQ = CFrame.new(-2022.29, 36.92, -12030.97)
            CFrameMon = CFrame.new(-2321.71, 36.69, -12216.78)
        elseif lv <= 2249 then
            Ms, NameQuest, QuestLv, NameMon = "Cake Guard", "CakeQuest1", 2, "Cake Guard"
            CFrameQ = CFrame.new(-2022.29, 36.92, -12030.97)
            CFrameMon = CFrame.new(-1418.11, 36.67, -12255.73)
        elseif lv <= 2274 then
            Ms, NameQuest, QuestLv, NameMon = "Baking Staff", "CakeQuest2", 1, "Baking Staff"
            CFrameQ = CFrame.new(-1928.31, 37.72, -12840.62)
            CFrameMon = CFrame.new(-1980.43, 36.67, -12983.84)
        elseif lv <= 2299 then
            Ms, NameQuest, QuestLv, NameMon = "Head Baker", "CakeQuest2", 2, "Head Baker"
            CFrameQ = CFrame.new(-1928.31, 37.72, -12840.62)
            CFrameMon = CFrame.new(-2251.57, 52.27, -13033.39)
        elseif lv <= 2324 then
            Ms, NameQuest, QuestLv, NameMon = "Cocoa Warrior", "ChocQuest1", 1, "Cocoa Warrior"
            CFrameQ = CFrame.new(231.75, 23.90, -12200.29)
            CFrameMon = CFrame.new(167.97, 26.22, -12238.87)
        elseif lv <= 2349 then
            Ms, NameQuest, QuestLv, NameMon = "Chocolate Bar Battler", "ChocQuest1", 2, "Chocolate Bar Battler"
            CFrameQ = CFrame.new(231.75, 23.90, -12200.29)
            CFrameMon = CFrame.new(701.31, 25.58, -12708.21)
        elseif lv <= 2374 then
            Ms, NameQuest, QuestLv, NameMon = "Sweet Thief", "ChocQuest2", 1, "Sweet Thief"
            CFrameQ = CFrame.new(151.19, 23.89, -12774.61)
            CFrameMon = CFrame.new(-140.25, 25.58, -12652.31)
        elseif lv <= 2399 then
            Ms, NameQuest, QuestLv, NameMon = "Candy Rebel", "ChocQuest2", 2, "Candy Rebel"
            CFrameQ = CFrame.new(151.19, 23.89, -12774.61)
            CFrameMon = CFrame.new(47.92, 25.58, -13029.24)
        elseif lv <= 2424 then
            Ms, NameQuest, QuestLv, NameMon = "Candy Pirate", "CandyQuest1", 1, "Candy Pirate"
            CFrameQ = CFrame.new(-1149.32, 13.57, -14445.61)
            CFrameMon = CFrame.new(-1437.56, 17.14, -14385.69)
        elseif lv <= 2449 then
            Ms, NameQuest, QuestLv, NameMon = "Snow Demon", "CandyQuest1", 2, "Snow Demon"
            CFrameQ = CFrame.new(-1149.32, 13.57, -14445.61)
            CFrameMon = CFrame.new(-916.22, 17.14, -14638.81)
        elseif lv <= 2474 then
            Ms, NameQuest, QuestLv, NameMon = "Isle Outlaw", "TikiQuest1", 1, "Isle Outlaw"
            CFrameQ = CFrame.new(-16549.89, 55.68, -179.91)
            CFrameMon = CFrame.new(-16162.81, 11.68, -96.45)
        elseif lv <= 2499 then
            Ms, NameQuest, QuestLv, NameMon = "Island Boy", "TikiQuest1", 2, "Island Boy"
            CFrameQ = CFrame.new(-16549.89, 55.68, -179.91)
            CFrameMon = CFrame.new(-16357.31, 20.63, 1005.64)
        elseif lv <= 2524 then
            Ms, NameQuest, QuestLv, NameMon = "Sun-kissed Warrior", "TikiQuest2", 1, "Sun-kissed Warrior"
            CFrameQ = CFrame.new(-16541.02, 54.77, 1051.46)
            CFrameMon = CFrame.new(-16357.31, 20.63, 1005.64)
        elseif lv <= 2549 then
            Ms, NameQuest, QuestLv, NameMon = "Isle Champion", "TikiQuest2", 2, "Isle Champion"
            CFrameQ = CFrame.new(-16541.02, 54.77, 1051.46)
            CFrameMon = CFrame.new(-16848.94, 21.68, 1041.44)
        elseif lv <= 2574 then
            Ms, NameQuest, QuestLv, NameMon = "Serpent Hunter", "TikiQuest3", 1, "Serpent Hunter"
            CFrameQ = CFrame.new(-16665.19, 104.59, 1579.69)
            CFrameMon = CFrame.new(-16621.41, 121.40, 1290.68)
        else
            Ms, NameQuest, QuestLv, NameMon = "Skull Slayer", "TikiQuest3", 2, "Skull Slayer"
            CFrameQ = CFrame.new(-16665.19, 104.59, 1579.69)
            CFrameMon = CFrame.new(-16811.57, 84.62, 1542.23)
        end
    end
end

-- ==========================================
-- TAB 1: THÔNG TIN (INFO)
-- ==========================================
Tabs.Info:AddSection("PK Hub - Thông Tin Hệ Thống")
Tabs.Info:AddParagraph({
    Title = "PK Hub | Phiên Bản Hoàn Chỉnh",
    Description = "Tích hợp đầy đủ Auto Farm, Săn Bounty PK, Aimbot Skill, ESP, Raid, Race V4 và Auto Mua Vật Phẩm."
})
local execName = (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown Executor"
Tabs.Info:AddParagraph({
    Title = "Trình Thực Thi (Executor)",
    Description = tostring(execName)
})
Tabs.Info:AddButton({
    Title = "Sao Chép Link Discord",
    Callback = function()
        setclipboard("https://dsc.gg/nopermc")
        Library:Notify({ Title = "PK Hub", Description = "Đã sao chép link Discord!", Duration = 3 })
    end
})

-- ==========================================
-- TAB 2: CHIẾN ĐẤU PK (CHUYÊN DỤNG PVP / SĂN BOUNTY)
-- ==========================================
Tabs.PK:AddSection("Mục Tiêu & Săn Bounty")

local SelectedTargetPlayer = nil
local function GetPlayerList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then
            table.insert(list, p.Name)
        end
    end
    if #list == 0 then table.insert(list, "Không có người chơi khác") end
    return list
end

local DropdownPKPlayer = Tabs.PK:AddDropdown("DropdownPKPlayer", {
    Title = "Chọn Người Chơi Mục Tiêu",
    Values = GetPlayerList(),
    Multi = false,
    Default = 1
})
DropdownPKPlayer:OnChanged(function(val)
    SelectedTargetPlayer = val
end)

Tabs.PK:AddButton({
    Title = "Làm Mới Danh Sách Người Chơi",
    Callback = function()
        DropdownPKPlayer:GetNewList(GetPlayerList())
        Library:Notify({ Title = "PK Hub", Description = "Đã cập nhật danh sách người chơi!", Duration = 2 })
    end
})

Tabs.PK:AddToggle("ToggleAutoPKTarget", {
    Title = "Auto PK Mục Tiêu Đã Chọn",
    Default = false
}):OnChanged(function(v)
    _G.AutoPK = v
end)

Tabs.PK:AddToggle("ToggleAutoHuntBounty", {
    Title = "Auto Săn Bounty Toàn Server (Gần Nhất)",
    Default = false
}):OnChanged(function(v)
    _G.AutoHuntBounty = v
end)

Tabs.PK:AddToggle("ToggleSpectateTarget", {
    Title = "Theo Dõi (Spectate) Mục Tiêu",
    Default = false
}):OnChanged(function(v)
    _G.SpectateTarget = v
    if not v and Player.Character and Player.Character:FindFirstChild("Humanoid") then
        Workspace.CurrentCamera.CameraSubject = Player.Character.Humanoid
    end
end)

Tabs.PK:AddSection("Hỗ Trợ Giao Tranh (PvP Assist)")

Tabs.PK:AddToggle("ToggleAimbotSkill", {
    Title = "Aimbot Skill (Tự Khóa Mục Tiêu Khi Tung Chiêu)",
    Default = false
}):OnChanged(function(v)
    _G.AimbotSkill = v
end)

Tabs.PK:AddToggle("ToggleAutoSpamSkillPK", {
    Title = "Auto Combo Skill (Z - X - C - V) Khi Áp Sát",
    Default = false
}):OnChanged(function(v)
    _G.AutoSpamSkillPK = v
end)

Tabs.PK:AddToggle("ToggleAutoKenPK", {
    Title = "Auto Bật Haki Quan Sát (Ken)",
    Default = false
}):OnChanged(function(v)
    _G.AutoKen = v
end)

Tabs.PK:AddToggle("ToggleAutoRaceV3V4", {
    Title = "Auto Kích Hoạt Tộc V3 & V4 Khi PK",
    Default = false
}):OnChanged(function(v)
    _G.AutoRaceAbility = v
end)

local HitboxSizePK = 15
Tabs.PK:AddSlider("SliderHitboxPK", {
    Title = "Mở Rộng Hitbox Người Chơi",
    Default = 15,
    Min = 2,
    Max = 50,
    Rounding = 1,
    Callback = function(v)
        HitboxSizePK = v
    end
})

Tabs.PK:AddToggle("ToggleHitboxExpander", {
    Title = "Bật Hitbox Người Chơi (Đánh Trúng Dễ Hơn)",
    Default = false
}):OnChanged(function(v)
    _G.HitboxExpander = v
    if not v then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
                p.Character.HumanoidRootPart.Transparency = 1
            end
        end
    end
end)

Tabs.PK:AddToggle("ToggleSafeZoneEscape", {
    Title = "Tự Bay Lên Cao Né Đòn Khi Máu Dưới 25%",
    Default = false
}):OnChanged(function(v)
    _G.SafeEscapePK = v
end)

-- LOGIC XỬ LÝ PK & SĂN BOUNTY
local function GetNearestEnemyPlayer()
    local nearest = nil
    local shortest = math.huge
    local myHRP = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return nil end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
            local hum = p.Character.Humanoid
            local hasSafeZone = p.Character:FindFirstChild("ForceField")
            -- Kiểm tra khác phe (nếu là Hải Quân thì không đánh Hải Quân khác)
            local validTeam = not (Player.Team and p.Team and Player.Team.Name == "Marines" and p.Team.Name == "Marines")
            if hum.Health > 0 and not hasSafeZone and validTeam then
                local dist = (p.Character.HumanoidRootPart.Position - myHRP.Position).Magnitude
                if dist < shortest then
                    shortest = dist
                    nearest = p
                end
            end
        end
    end
    return nearest
end

spawn(function()
    while task.wait() do
        pcall(function()
            local targetPlayer = nil
            if _G.AutoPK and SelectedTargetPlayer then
                targetPlayer = Players:FindFirstChild(SelectedTargetPlayer)
            elseif _G.AutoHuntBounty then
                targetPlayer = GetNearestEnemyPlayer()
            end

            if _G.SpectateTarget and SelectedTargetPlayer then
                local sp = Players:FindFirstChild(SelectedTargetPlayer)
                if sp and sp.Character and sp.Character:FindFirstChild("Humanoid") then
                    Workspace.CurrentCamera.CameraSubject = sp.Character.Humanoid
                end
            end

            if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") and targetPlayer.Character:FindFirstChild("Humanoid") then
                local tHRP = targetPlayer.Character.HumanoidRootPart
                local tHum = targetPlayer.Character.Humanoid
                local myChar = Player.Character
                local myHum = myChar and myChar:FindFirstChild("Humanoid")
                local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

                if tHum.Health > 0 and myHum and myHRP then
                    -- Tự né đòn nếu máu thấp
                    if _G.SafeEscapePK and (myHum.Health / myHum.MaxHealth) < 0.25 then
                        BKP(tHRP.CFrame * CFrame.new(0, 120, 0))
                        return
                    end

                    -- Bật PvP nếu đang tắt
                    if Player.PlayerGui:FindFirstChild("Main") and Player.PlayerGui.Main:FindFirstChild("PvpDisabled") and Player.PlayerGui.Main.PvpDisabled.Visible then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("EnablePvp")
                    end

                    AutoHaki()
                    EquipTool(SelectWeapon)

                    local dist = (tHRP.Position - myHRP.Position).Magnitude
                    if dist > 60 then
                        Tween2(tHRP.CFrame * CFrame.new(0, 8, 5))
                    else
                        -- Đứng sau lưng mục tiêu và đánh liên tục
                        BKP(tHRP.CFrame * CFrame.new(0, 3, 4))
                        AttackNoCoolDown(true)
                        SpawnSparkFX(targetPlayer.Character)

                        if _G.AutoSpamSkillPK then
                            for _, key in ipairs({"Z", "X", "C", "V"}) do
                                VirtualInputManager:SendKeyEvent(true, key, false, game)
                                task.wait(0.03)
                                VirtualInputManager:SendKeyEvent(false, key, false, game)
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- Vòng lặp Hitbox Expander, Auto Ken & Tộc V3/V4
spawn(function()
    while task.wait(0.2) do
        pcall(function()
            if _G.HitboxExpander then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        p.Character.HumanoidRootPart.Size = Vector3.new(HitboxSizePK, HitboxSizePK, HitboxSizePK)
                        p.Character.HumanoidRootPart.Transparency = 0.7
                        p.Character.HumanoidRootPart.CanCollide = false
                    end
                end
            end
            if _G.AutoKen then
                if Player.Character and not Player.Character:FindFirstChild("Ken") then
                    ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
                end
            end
            if _G.AutoRaceAbility then
                ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
                if Player.Character and Player.Character:FindFirstChild("RaceTransformed") then
                    ReplicatedStorage.Remotes.CommE:FireServer("ActivateRaceV4")
                end
            end
        end)
    end
end)

-- Hook Aimbot Skill cho PK
spawn(function()
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(...)
        local method = getnamecallmethod()
        local args = {...}
        if tostring(method) == "FireServer" and tostring(args[1]) == "RemoteEvent" then
            if _G.AimbotSkill then
                local target = (SelectedTargetPlayer and Players:FindFirstChild(SelectedTargetPlayer)) or GetNearestEnemyPlayer()
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                    local aimPos = target.Character.HumanoidRootPart.Position
                    if typeof(args[2]) == "Vector3" then
                        args[2] = aimPos
                    elseif typeof(args[2]) == "CFrame" then
                        args[2] = CFrame.new(aimPos)
                    end
                    return oldNamecall(unpack(args))
                end
            end
        end
        return oldNamecall(...)
    end)
end)

-- ==========================================
-- TAB 3: CÀY CẤP (MAIN FARM)
-- ==========================================
Tabs.Main:AddSection("Chọn Vũ Khí & Cày Cấp")
local DropdownWeapon = Tabs.Main:AddDropdown("DropdownSelectWeapon", {
    Title = "Vũ Khí Sử Dụng",
    Values = { "Melee", "Sword", "Blox Fruit" },
    Multi = false,
    Default = 1
})
DropdownWeapon:OnChanged(function(val)
    ChooseWeapon = val
end)

task.spawn(function()
    while task.wait(0.3) do
        pcall(function()
            local sources = { Player.Backpack }
            if Player.Character then table.insert(sources, Player.Character) end
            for _, src in pairs(sources) do
                for _, t in pairs(src:GetChildren()) do
                    if t:IsA("Tool") and t.ToolTip == ChooseWeapon then
                        SelectWeapon = t.Name
                    end
                end
            end
        end)
    end
end)

Tabs.Main:AddToggle("ToggleLevel", {
    Title = "Auto Farm Level",
    Default = false
}):OnChanged(function(v)
    _G.AutoLevel = v
    if not v then StopFXLoop() end
end)

spawn(function()
    while task.wait() do
        if _G.AutoLevel then
            pcall(function()
                CheckLevel()
                if not Ms or not CFrameQ or not CFrameMon then return end

                local questVisible = false
                local questTitle = ""
                pcall(function()
                    questVisible = Player.PlayerGui.Main.Quest.Visible
                    if questVisible then
                        questTitle = Player.PlayerGui.Main.Quest.Container.QuestTitle.Title.Text
                    end
                end)

                if questVisible and questTitle ~= "" and not string.find(questTitle, NameMon) then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("AbandonQuest")
                    return
                end

                if not questVisible then
                    Tween2(CFrameQ)
                    if (CFrameQ.Position - Player.Character.HumanoidRootPart.Position).Magnitude <= 20 then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)
                        task.wait(0.3)
                    end
                    return
                end

                if Workspace.Enemies:FindFirstChild(Ms) then
                    for _, v in pairs(Workspace.Enemies:GetChildren()) do
                        if v.Name == Ms and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") and v.Humanoid.Health > 0 then
                            if not _fxEnabled then _fxEnabled = true; StartFXLoop() end
                            repeat
                                task.wait(_G.Fast_Delay)
                                AttackNoCoolDown(false)
                                AutoHaki()
                                EquipTool(SelectWeapon)
                                local mobCF = v.HumanoidRootPart.CFrame * Pos
                                if (mobCF.Position - Player.Character.HumanoidRootPart.Position).Magnitude > 5 then
                                    BKP(mobCF)
                                end
                                v.HumanoidRootPart.Size = Vector3.new(60, 60, 60)
                                v.HumanoidRootPart.CanCollide = false
                                MonFarm = v.Name
                            until not _G.AutoLevel or not v.Parent or v.Humanoid.Health <= 0 or not Player.PlayerGui.Main.Quest.Visible
                        end
                    end
                else
                    Tween2(CFrameMon)
                end
            end)
        end
    end
end)

Tabs.Main:AddSection("Chiến Đấu & Farm Phụ")

Tabs.Main:AddToggle("ToggleOneHit", {
    Title = "Đánh Nhanh + Giảm Máu Quái (25%)",
    Default = false
}):OnChanged(function(v)
    _G.OneHitKill = v
    if not v then StopFXLoop() end
end)

spawn(function()
    while task.wait(0.15) do
        if _G.OneHitKill then
            pcall(function()
                sethiddenproperty(Player, "SimulationRadius", math.huge)
                for _, mob in pairs(Workspace.Enemies:GetChildren()) do
                    local hum = mob:FindFirstChild("Humanoid")
                    if hum and hum.Health > hum.MaxHealth * 0.25 then
                        hum.Health = hum.MaxHealth * 0.25
                    end
                end
            end)
        end
    end
end)

Tabs.Main:AddToggle("ToggleMobAura", {
    Title = "Đánh Quái Xung Quanh (Aura)",
    Default = false
}):OnChanged(function(v)
    _G.AutoNear = v
end)

spawn(function()
    while task.wait() do
        if _G.AutoNear then
            pcall(function()
                for _, mob in pairs(Workspace.Enemies:GetChildren()) do
                    if mob:FindFirstChild("Humanoid") and mob:FindFirstChild("HumanoidRootPart") and mob.Humanoid.Health > 0 then
                        if (Player.Character.HumanoidRootPart.Position - mob.HumanoidRootPart.Position).Magnitude <= 1500 then
                            repeat
                                task.wait(_G.Fast_Delay)
                                AutoHaki()
                                EquipTool(SelectWeapon)
                                BKP(mob.HumanoidRootPart.CFrame * Pos)
                                mob.HumanoidRootPart.Size = Vector3.new(60, 60, 60)
                                mob.HumanoidRootPart.CanCollide = false
                                AttackNoCoolDown(false)
                            until not _G.AutoNear or not mob.Parent or mob.Humanoid.Health <= 0
                        end
                    end
                end
            end)
        end
    end
end)

Tabs.Main:AddToggle("ToggleAutoBone", {
    Title = "Auto Farm Xương (Sea 3)",
    Default = false
}):OnChanged(function(v)
    _G.AutoBone = v
end)

spawn(function()
    local bonePos = CFrame.new(-9515.75, 174.85, 6079.40)
    while task.wait() do
        if _G.AutoBone then
            pcall(function()
                local found = false
                for _, v in pairs(Workspace.Enemies:GetChildren()) do
                    if (v.Name == "Reborn Skeleton" or v.Name == "Living Zombie" or v.Name == "Demonic Soul" or v.Name == "Posessed Mummy") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        found = true
                        repeat
                            task.wait(_G.Fast_Delay)
                            AutoHaki()
                            EquipTool(SelectWeapon)
                            BKP(v.HumanoidRootPart.CFrame * Pos)
                            v.HumanoidRootPart.Size = Vector3.new(60, 60, 60)
                            AttackNoCoolDown(false)
                        until not _G.AutoBone or not v.Parent or v.Humanoid.Health <= 0
                    end
                end
                if not found then Tween2(bonePos) end
            end)
        end
    end
end)

Tabs.Main:AddToggle("ToggleAutoChest", {
    Title = "Auto Nhặt Rương (Chest Farm)",
    Default = false
}):OnChanged(function(v)
    _G.AutoCollectChest = v
end)

spawn(function()
    while task.wait(0.2) do
        if _G.AutoCollectChest then
            pcall(function()
                local chests = CollectionService:GetTagged("_ChestTagged")
                local nearest, minDist = nil, math.huge
                local myPos = Player.Character.HumanoidRootPart.Position
                for _, c in ipairs(chests) do
                    if not c:GetAttribute("IsDisabled") then
                        local d = (c:GetPivot().Position - myPos).Magnitude
                        if d < minDist then
                            minDist = d
                            nearest = c
                        end
                    end
                end
                if nearest then
                    Tween2(CFrame.new(nearest:GetPivot().Position))
                end
            end)
        end
    end
end)

-- ==========================================
-- TAB 4: SỰ KIỆN BIỂN (SEA EVENTS)
-- ==========================================
Tabs.Sea:AddSection("Sự Kiện Biển & Đảo")

Tabs.Sea:AddToggle("ToggleTerrorshark", {
    Title = "Auto Đánh Cá Mập (Terrorshark)",
    Default = false
}):OnChanged(function(v)
    _G.AutoTerrorshark = v
end)

Tabs.Sea:AddToggle("ToggleShark", {
    Title = "Auto Đánh Cá Thường & Piranha",
    Default = false
}):OnChanged(function(v)
    _G.AutoSeaMobs = v
end)

Tabs.Sea:AddToggle("ToggleTPKitsune", {
    Title = "Bay Đến Đảo Cáo (Kitsune Island)",
    Default = false
}):OnChanged(function(v)
    _G.TweenToKitsune = v
end)

Tabs.Sea:AddToggle("ToggleCollectAzure", {
    Title = "Auto Nhặt Linh Hồn (Azure Ember)",
    Default = false
}):OnChanged(function(v)
    _G.CollectAzure = v
end)

Tabs.Sea:AddButton({
    Title = "Đổi Linh Hồn Tại Tượng Cáo",
    Callback = function()
        ReplicatedStorage.Modules.Net["RF/KitsuneStatuePray"]:InvokeServer()
    end
})

Tabs.Sea:AddButton({
    Title = "Bay Lên Đỉnh Đảo Bí Ẩn (Mirage)",
    Callback = function()
        if Workspace.Map:FindFirstChild("MysticIsland") then
            for _, v in pairs(Workspace.Map.MysticIsland:GetDescendants()) do
                if v:IsA("MeshPart") and v.MeshId == "rbxassetid://6745037796" then
                    Tween2(v.CFrame * CFrame.new(0, 211.88, 0))
                    break
                end
            end
        else
            Library:Notify({ Title = "PK Hub", Description = "Không tìm thấy Đảo Bí Ẩn!", Duration = 3 })
        end
    end
})

Tabs.Sea:AddToggle("ToggleLockMoon", {
    Title = "Nhìn Trăng & Kích Hoạt Tộc (Tìm Bánh Răng)",
    Default = false
}):OnChanged(function(v)
    _G.AutoLockMoon = v
end)

spawn(function()
    while task.wait() do
        pcall(function()
            if _G.AutoLockMoon then
                local moonDir = Lighting:GetMoonDirection()
                local lookPos = Workspace.CurrentCamera.CFrame.p + moonDir * 100
                Workspace.CurrentCamera.CFrame = CFrame.lookAt(Workspace.CurrentCamera.CFrame.p, lookPos)
                ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
            end
            if _G.CollectAzure and Workspace:FindFirstChild("AttachedAzureEmber") then
                Tween2(Workspace.EmberTemplate.Part.CFrame)
            end
            if _G.AutoTerrorshark and Workspace.Enemies:FindFirstChild("Terrorshark") then
                local ts = Workspace.Enemies:FindFirstChild("Terrorshark")
                if ts:FindFirstChild("Humanoid") and ts.Humanoid.Health > 0 then
                    AutoHaki()
                    EquipTool(SelectWeapon)
                    BKP(ts.HumanoidRootPart.CFrame * Pos)
                    AttackNoCoolDown(false)
                end
            end
            if _G.AutoSeaMobs then
                for _, m in pairs(Workspace.Enemies:GetChildren()) do
                    if (m.Name == "Shark" or m.Name == "Piranha" or m.Name == "Fish Crew Member") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
                        AutoHaki()
                        EquipTool(SelectWeapon)
                        BKP(m.HumanoidRootPart.CFrame * Pos)
                        AttackNoCoolDown(false)
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 5: VẬT PHẨM & KIẾM (ITEMS)
-- ==========================================
Tabs.Item:AddSection("Lấy Kiếm & Súng Huyền Thoại")

Tabs.Item:AddToggle("ToggleAutoSaber", {
    Title = "Auto Lấy Kiếm Saber (Sea 1)",
    Default = false
}):OnChanged(function(v)
    _G.Auto_Saber = v
end)

Tabs.Item:AddToggle("ToggleAutoYama", {
    Title = "Auto Rút Kiếm Yama (Đủ 30 Elite)",
    Default = false
}):OnChanged(function(v)
    _G.AutoYama = v
end)

Tabs.Item:AddToggle("ToggleAutoTushita", {
    Title = "Auto Đánh Longma Lấy Tushita",
    Default = false
}):OnChanged(function(v)
    _G.AutoTushita = v
end)

Tabs.Item:AddToggle("ToggleAutoSkullGuitar", {
    Title = "Auto Làm Nhiệm Vụ Skull Guitar",
    Default = false
}):OnChanged(function(v)
    _G.Auto_SkullGuitar = v
end)

spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if _G.AutoYama then
                if ReplicatedStorage.Remotes.CommF_:InvokeServer("EliteHunter", "Progress") >= 30 then
                    fireclickdetector(Workspace.Map.Waterfall.SealedKatana.Handle.ClickDetector)
                end
            end
            if _G.AutoTushita then
                if Workspace.Enemies:FindFirstChild("Longma") then
                    local lm = Workspace.Enemies:FindFirstChild("Longma")
                    if lm:FindFirstChild("Humanoid") and lm.Humanoid.Health > 0 then
                        AutoHaki()
                        EquipTool(SelectWeapon)
                        BKP(lm.HumanoidRootPart.CFrame * Pos)
                        AttackNoCoolDown(false)
                    end
                else
                    Tween2(CFrame.new(-10238.87, 389.79, -9549.79))
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 6: CHỈ SỐ (STATS)
-- ==========================================
Tabs.Stats:AddSection("Tự Động Cộng Điểm Chỉ Số")

local StatPointAmount = 3
Tabs.Stats:AddSlider("SliderStatPoint", {
    Title = "Số Điểm Cộng Mỗi Lần",
    Default = 3,
    Min = 1,
    Max = 100,
    Rounding = 1,
    Callback = function(v)
        StatPointAmount = v
    end
})

local StatToggles = {
    { Name = "Cộng Melee (Cận Chiến)", Key = "Melee" },
    { Name = "Cộng Defense (Máu)", Key = "Defense" },
    { Name = "Cộng Sword (Kiếm)", Key = "Sword" },
    { Name = "Cộng Gun (Súng)", Key = "Gun" },
    { Name = "Cộng Blox Fruit (Trái Ác Quỷ)", Key = "Demon Fruit" },
}

for _, st in ipairs(StatToggles) do
    Tabs.Stats:AddToggle("Stat_" .. st.Key, {
        Title = st.Name,
        Default = false
    }):OnChanged(function(v)
        _G["AutoStat_" .. st.Key] = v
    end)
end

spawn(function()
    while task.wait(0.3) do
        pcall(function()
            if Player.Data.Points.Value > 0 then
                for _, st in ipairs(StatToggles) do
                    if _G["AutoStat_" .. st.Key] then
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", st.Key, StatPointAmount)
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 7: NGƯỜI CHƠI (PLAYER)
-- ==========================================
Tabs.Player:AddSection("Chỉ Số Nhân Vật & Di Chuyển")

local CustomSpeed = 16
local CustomJump = 50

Tabs.Player:AddSlider("SliderWalkSpeed", {
    Title = "Tốc Độ Chạy (WalkSpeed)",
    Default = 16,
    Min = 16,
    Max = 350,
    Rounding = 1,
    Callback = function(v)
        CustomSpeed = v
    end
})

Tabs.Player:AddToggle("ToggleSpeed", {
    Title = "Bật Tốc Độ Chạy",
    Default = false
}):OnChanged(function(v)
    _G.EnableSpeed = v
end)

Tabs.Player:AddSlider("SliderJumpPower", {
    Title = "Độ Cao Nhảy (JumpPower)",
    Default = 50,
    Min = 50,
    Max = 350,
    Rounding = 1,
    Callback = function(v)
        CustomJump = v
    end
})

Tabs.Player:AddToggle("ToggleInfEnergy", {
    Title = "Vô Hạn Năng Lượng (Infinite Energy)",
    Default = false
}):OnChanged(function(v)
    _G.InfEnergy = v
end)

Tabs.Player:AddToggle("ToggleNoClip", {
    Title = "Đi Xuyên Tường (NoClip)",
    Default = false
}):OnChanged(function(v)
    _G.Clip2 = v
end)

Tabs.Player:AddToggle("ToggleWalkOnWater", {
    Title = "Đi Trên Mặt Nước",
    Default = true
}):OnChanged(function(v)
    pcall(function()
        Workspace.Map["WaterBase-Plane"].Size = v and Vector3.new(1000, 112, 1000) or Vector3.new(1000, 80, 1000)
    end)
end)

spawn(function()
    while task.wait(0.1) do
        pcall(function()
            if Player.Character and Player.Character:FindFirstChild("Humanoid") then
                if _G.EnableSpeed then
                    Player.Character.Humanoid.WalkSpeed = CustomSpeed
                end
                Player.Character.Humanoid.JumpPower = CustomJump
            end
            if _G.InfEnergy and Player.Character and Player.Character:FindFirstChild("Energy") then
                Player.Character.Energy.Value = Player.Character.Energy.MaxValue
            end
        end)
    end
end)

-- ==========================================
-- TAB 8: DỊCH CHUYỂN (TELEPORT)
-- ==========================================
Tabs.Teleport:AddSection("Dịch Chuyển Giữa Các Sea")

Tabs.Teleport:AddButton({
    Title = "Dịch Chuyển Đến Sea 1",
    Callback = function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelMain")
    end
})
Tabs.Teleport:AddButton({
    Title = "Dịch Chuyển Đến Sea 2",
    Callback = function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelDressrosa")
    end
})
Tabs.Teleport:AddButton({
    Title = "Dịch Chuyển Đến Sea 3",
    Callback = function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelZou")
    end
})

Tabs.Teleport:AddSection("Dịch Chuyển Đảo Trong Sea Hiện Tại")

local IslandCoords = {
    ["Sea 1 - Đảo Khởi Đầu"] = CFrame.new(1071.28, 16.30, 1426.86),
    ["Sea 1 - Rừng (Jungle)"] = CFrame.new(-1612.79, 36.85, 149.12),
    ["Sea 1 - Đảo Tuyết"] = CFrame.new(1198.00, 27.00, -1211.73),
    ["Sea 1 - Tổng Bộ Hải Quân"] = CFrame.new(-4505.37, 20.68, 4260.55),
    ["Sea 1 - Đảo Trời (Upper)"] = CFrame.new(-7894.61, 5547.14, -380.29),
    ["Sea 1 - Đảo Người Cá"] = CFrame.new(61163.85, 11.67, 1819.78),
    ["Sea 2 - Quán Cà Phê (Cafe)"] = CFrame.new(-380.47, 77.22, 255.82),
    ["Sea 2 - Dinh Thự Swan"] = CFrame.new(2284.91, 15.15, 905.48),
    ["Sea 2 - Đảo Nóng Lạnh"] = CFrame.new(-6026.96, 14.74, -5071.96),
    ["Sea 2 - Con Tàu Ma"] = CFrame.new(923.21, 126.97, 32852.83),
    ["Sea 3 - Cảng Biển (Port Town)"] = CFrame.new(-290.73, 6.72, 5343.55),
    ["Sea 3 - Đảo Rùa (Floating Turtle)"] = CFrame.new(-13274.52, 531.82, -7579.22),
    ["Sea 3 - Lâu Đài Trên Biển"] = CFrame.new(-5075.50, 314.51, -3150.02),
    ["Sea 3 - Lâu Đài Ma Ám"] = CFrame.new(-9515.37, 164.00, 5786.06),
    ["Sea 3 - Đảo Bánh (Cake Island)"] = CFrame.new(-1884.77, 19.32, -11666.89),
    ["Sea 3 - Đảo Tiki (Tiki Outpost)"] = CFrame.new(-16224.00, 9.00, 439.00),
}

local IslandNames = {}
for k, _ in pairs(IslandCoords) do table.insert(IslandNames, k) end
table.sort(IslandNames)

local SelectedIsland = IslandNames[1]
local DropdownIsland = Tabs.Teleport:AddDropdown("DropdownIsland", {
    Title = "Chọn Đảo Muốn Bay Tới",
    Values = IslandNames,
    Multi = false,
    Default = 1
})
DropdownIsland:OnChanged(function(val)
    SelectedIsland = val
end)

Tabs.Teleport:AddButton({
    Title = "Bay Tới Đảo Đã Chọn",
    Callback = function()
        if SelectedIsland and IslandCoords[SelectedIsland] then
            Tween2(IslandCoords[SelectedIsland])
        end
    end
})

-- ==========================================
-- TAB 9: ESP & HIỂN THỊ (VISUAL)
-- ==========================================
Tabs.Visual:AddSection("Định Vị Xuyên Tường (ESP)")

Tabs.Visual:AddToggle("ToggleESPPlayer", {
    Title = "ESP Người Chơi (Tên + Khoảng Cách + Máu)",
    Default = false
}):OnChanged(function(v)
    ESPPlayer = v
end)

Tabs.Visual:AddToggle("ToggleESPFruit", {
    Title = "ESP Trái Ác Quỷ",
    Default = false
}):OnChanged(function(v)
    DevilFruitESP = v
end)

Tabs.Visual:AddToggle("ToggleESPChest", {
    Title = "ESP Rương Kho Báu",
    Default = false
}):OnChanged(function(v)
    ChestESP = v
end)

Tabs.Visual:AddToggle("ToggleESPIsland", {
    Title = "ESP Tên Đảo",
    Default = false
}):OnChanged(function(v)
    IslandESP = v
end)

local function CreateOrUpdateBillboard(parentObj, tagName, textStr, color3)
    if not parentObj then return end
    local bb = parentObj:FindFirstChild(tagName)
    if not bb then
        bb = Instance.new("BillboardGui")
        bb.Name = tagName
        bb.ExtentsOffset = Vector3.new(0, 2, 0)
        bb.Size = UDim2.new(0, 200, 0, 40)
        bb.Adornee = parentObj
        bb.AlwaysOnTop = true
        bb.Parent = parentObj

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextStrokeTransparency = 0.4
        lbl.Parent = bb
    end
    bb.Label.Text = textStr
    bb.Label.TextColor3 = color3
end

spawn(function()
    while task.wait(0.4) do
        pcall(function()
            local myHead = Player.Character and Player.Character:FindFirstChild("Head")
            if not myHead then return end

            -- ESP Player
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= Player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") then
                    local head = p.Character.Head
                    if ESPPlayer then
                        local dist = math.floor((myHead.Position - head.Position).Magnitude / 3)
                        local hp = math.floor((p.Character.Humanoid.Health / p.Character.Humanoid.MaxHealth) * 100)
                        local col = (p.Team == Player.Team) and Color3.fromRGB(0, 255, 127) or Color3.fromRGB(233, 69, 96)
                        CreateOrUpdateBillboard(head, "PK_ESP_Player", p.Name .. " [" .. dist .. "m]\nHP: " .. hp .. "%", col)
                    elseif head:FindFirstChild("PK_ESP_Player") then
                        head.PK_ESP_Player:Destroy()
                    end
                end
            end

            -- ESP Fruit & Chest
            for _, obj in ipairs(Workspace:GetChildren()) do
                if string.find(obj.Name, "Fruit") and obj:FindFirstChild("Handle") then
                    if DevilFruitESP then
                        local dist = math.floor((myHead.Position - obj.Handle.Position).Magnitude / 3)
                        CreateOrUpdateBillboard(obj.Handle, "PK_ESP_Fruit", obj.Name .. " [" .. dist .. "m]", Color3.fromRGB(255, 215, 0))
                    elseif obj.Handle:FindFirstChild("PK_ESP_Fruit") then
                        obj.Handle.PK_ESP_Fruit:Destroy()
                    end
                elseif string.find(obj.Name, "Chest") and obj:IsA("BasePart") then
                    if ChestESP then
                        local dist = math.floor((myHead.Position - obj.Position).Magnitude / 3)
                        CreateOrUpdateBillboard(obj, "PK_ESP_Chest", obj.Name .. " [" .. dist .. "m]", Color3.fromRGB(0, 220, 255))
                    elseif obj:FindFirstChild("PK_ESP_Chest") then
                        obj.PK_ESP_Chest:Destroy()
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 10: TRÁI ÁC QUỶ (FRUIT)
-- ==========================================
Tabs.Fruit:AddSection("Quản Lý Trái Ác Quỷ")

Tabs.Fruit:AddToggle("ToggleRandomFruit", {
    Title = "Auto Random Trái Ác Quỷ",
    Default = false
}):OnChanged(function(v)
    _G.AutoRandomFruit = v
end)

Tabs.Fruit:AddToggle("ToggleStoreFruit", {
    Title = "Auto Cất Trái Vào Kho (Store Fruit)",
    Default = false
}):OnChanged(function(v)
    _G.AutoStoreFruit = v
end)

Tabs.Fruit:AddToggle("ToggleBringFruit", {
    Title = "Auto Nhặt Trái Rơi Trên Map",
    Default = false
}):OnChanged(function(v)
    _G.TweenFruit = v
end)

spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if _G.AutoRandomFruit then
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
            end
            if _G.AutoStoreFruit then
                for _, item in ipairs(Player.Backpack:GetChildren()) do
                    if item:IsA("Tool") and string.find(item.Name, "Fruit") then
                        local fruitOriginalName = item:GetAttribute("OriginalName") or item.Name
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", fruitOriginalName, item)
                    end
                end
            end
            if _G.TweenFruit then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if string.find(obj.Name, "Fruit") and obj:FindFirstChild("Handle") then
                        Tween2(obj.Handle.CFrame)
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 11: ĐỘT KÍCH (RAID)
-- ==========================================
Tabs.Raid:AddSection("Auto Raid & Thức Tỉnh Trái")

local SelectedChip = "Flame"
local DropdownChip = Tabs.Raid:AddDropdown("DropdownChip", {
    Title = "Chọn Chip Raid",
    Values = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" },
    Multi = false,
    Default = 1
})
DropdownChip:OnChanged(function(val)
    SelectedChip = val
end)

Tabs.Raid:AddToggle("ToggleAutoBuyChip", {
    Title = "Auto Mua Chip Raid",
    Default = false
}):OnChanged(function(v)
    _G.AutoBuyChip = v
end)

Tabs.Raid:AddToggle("ToggleAutoRaid", {
    Title = "Auto Đánh Quái & Qua Đảo Raid",
    Default = false
}):OnChanged(function(v)
    _G.AutoRaid = v
end)

Tabs.Raid:AddToggle("ToggleAutoAwaken", {
    Title = "Auto Thức Tỉnh Chiêu (Awakening)",
    Default = false
}):OnChanged(function(v)
    _G.AutoAwaken = v
end)

spawn(function()
    while task.wait(0.3) do
        pcall(function()
            if _G.AutoBuyChip then
                if not Player.Backpack:FindFirstChild("Special Microchip") and not Player.Character:FindFirstChild("Special Microchip") then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("RaidsNpc", "Select", SelectedChip)
                end
            end
            if _G.AutoAwaken then
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Awakener", "Awaken")
            end
            if _G.AutoRaid then
                -- Kill Aura toàn bộ quái trong Raid
                for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
                    if mob:FindFirstChild("Humanoid") and mob:FindFirstChild("HumanoidRootPart") and mob.Humanoid.Health > 0 then
                        if (mob.HumanoidRootPart.Position - Player.Character.HumanoidRootPart.Position).Magnitude <= 1000 then
                            mob.Humanoid.Health = 0
                        end
                    end
                end
                -- Bay sang đảo tiếp theo
                local locs = Workspace._WorldOrigin.Locations
                for i = 5, 1, -1 do
                    local island = locs:FindFirstChild("Island " .. i)
                    if island then
                        Tween2(island.CFrame * CFrame.new(0, 70, 0))
                        break
                    end
                end
            end
        end)
    end
end)

-- ==========================================
-- TAB 12: CHỦNG TỘC V4 (RACE)
-- ==========================================
Tabs.Race:AddSection("Hỗ Trợ Up Tộc V4")

Tabs.Race:AddButton({
    Title = "Bay Đến Đền Thời Gian (Temple of Time)",
    Callback = function()
        Tween2(CFrame.new(28286.35, 14895.30, 102.62))
    end
})

Tabs.Race:AddButton({
    Title = "Bay Đến Đòn Bẩy (Lever)",
    Callback = function()
        Tween2(CFrame.new(28575.18, 14936.62, 72.31))
    end
})

Tabs.Race:AddToggle("ToggleAutoKillTrial", {
    Title = "Auto Đánh Người Chơi Trong Ải Thử Thách (Trial)",
    Default = false
}):OnChanged(function(v)
    _G.AutoKillTrial = v
end)

spawn(function()
    while task.wait() do
        if _G.AutoKillTrial then
            pcall(function()
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
                        if (p.Character.HumanoidRootPart.Position - Player.Character.HumanoidRootPart.Position).Magnitude <= 500 and p.Character.Humanoid.Health > 0 then
                            AutoHaki()
                            EquipTool(SelectWeapon)
                            BKP(p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 3))
                            AttackNoCoolDown(true)
                        end
                    end
                end
            end)
        end
    end
end)

-- ==========================================
-- TAB 13: CỬA HÀNG (SHOP)
-- ==========================================
Tabs.Shop:AddSection("Mua Võ Thuật & Kỹ Năng")

local ShopItems = {
    { Title = "Mua Geppo (Nhảy Không Trung)", Args = { "BuyHaki", "Geppo" } },
    { Title = "Mua Buso Haki (Haki Vũ Trang)", Args = { "BuyHaki", "Buso" } },
    { Title = "Mua Soru (Dịch Chuyển Tức Thời)", Args = { "BuyHaki", "Soru" } },
    { Title = "Mua Ken Haki (Haki Quan Sát)", Args = { "KenTalk", "Buy" } },
    { Title = "Mua Black Leg", Args = { "BuyBlackLeg" } },
    { Title = "Mua Electro", Args = { "BuyElectro" } },
    { Title = "Mua Fishman Karate", Args = { "BuyFishmanKarate" } },
    { Title = "Mua Dragon Claw", Args = { "BlackbeardReward", "DragonClaw", "2" } },
    { Title = "Mua Superhuman", Args = { "BuySuperhuman" } },
    { Title = "Mua Death Step", Args = { "BuyDeathStep" } },
    { Title = "Mua Sharkman Karate", Args = { "BuySharkmanKarate" } },
    { Title = "Mua Electric Claw", Args = { "BuyElectricClaw" } },
    { Title = "Mua Dragon Talon", Args = { "BuyDragonTalon" } },
    { Title = "Mua Godhuman", Args = { "BuyGodhuman" } },
    { Title = "Mua Sanguine Art", Args = { "BuySanguineArt" } },
    { Title = "Reset Chỉ Số (2,500 Fragments)", Args = { "BlackbeardReward", "Refund", "2" } },
    { Title = "Đổi Chủng Tộc Ngẫu Nhiên (3,000 Fragments)", Args = { "BlackbeardReward", "Reroll", "2" } },
}

for _, item in ipairs(ShopItems) do
    Tabs.Shop:AddButton({
        Title = item.Title,
        Callback = function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack(item.Args))
            Library:Notify({ Title = "PK Hub", Description = "Đã thực hiện: " .. item.Title, Duration = 2 })
        end
    })
end

-- ==========================================
-- TAB 14: CÀI ĐẶT & KHÁC (MISC)
-- ==========================================
Tabs.Misc:AddSection("Server & Tiện Ích")

function Hop()
    pcall(function()
        local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(servers.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, Player)
                break
            end
        end
    end)
end

Tabs.Misc:AddButton({
    Title = "Đổi Server (Server Hop)",
    Callback = function()
        Hop()
    end
})

Tabs.Misc:AddButton({
    Title = "Vào Lại Server Hiện Tại (Rejoin)",
    Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
    end
})

Tabs.Misc:AddButton({
    Title = "Chọn Phe Hải Tặc (Pirates)",
    Callback = function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
    end
})

Tabs.Misc:AddButton({
    Title = "Chọn Phe Hải Quân (Marines)",
    Callback = function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
    end
})

Tabs.Misc:AddButton({
    Title = "Mở Kho Trái Ác Quỷ (Inventory)",
    Callback = function()
        Player.PlayerGui.Main.FruitInventory.Visible = true
    end
})

Tabs.Misc:AddButton({
    Title = "Xóa Sương Mù & Tăng FPS (Anti-Lag)",
    Callback = function()
        Lighting.FogEnd = 9e9
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
        Library:Notify({ Title = "PK Hub", Description = "Đã tối ưu FPS & xóa sương mù!", Duration = 3 })
    end
})