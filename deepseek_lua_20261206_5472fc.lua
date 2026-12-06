-- ==========================================
-- PK SHOP HUB - LOADER
-- ==========================================
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/hdanhhub/hdanhhub/refs/heads/main/fixlagbyhdanh.lua"))()
end)

-- SERVICES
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

-- PLAYER
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui", 5)
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    HumanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
end)

-- LOAD UI
Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/hdanhhub/UI/refs/heads/main/ui_BananaHub_final.lua"))()

Window = Library:CreateWindow({
    Title = "PK Shop Hub",
    Desc = "- Blox Fruit | PvP & Auto Farm",
    Image = "rbxassetid://123613996022560"
})

-- Proxy
local function makeProxy(obj, callbackHolder)
    local proxy = {}
    setmetatable(proxy, {
        __index = function(_, k)
            if k == "OnChanged" then
                return function(_, fn) callbackHolder.extra = fn; return proxy end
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
                return function(_, list) if obj.GetNewList then pcall(obj.GetNewList, obj, list) end end
            end
            if k == "ClearText" then
                return function(_, v) if obj.ClearText then pcall(obj.ClearText, obj, v) end end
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

-- wrapTab
local function wrapTab(rawTab)
    local _currentSection = nil
    local _nextIsRight = false
    local function ensureSection()
        if not _currentSection then _currentSection = rawTab:AddLeftGroupbox(" ") end
    end
    local wrapped = {}
    function wrapped:AddSection(name)
        if _nextIsRight then _currentSection = rawTab:AddRightGroupbox(name or " "); _nextIsRight = false
        else _currentSection = rawTab:AddLeftGroupbox(name or " "); _nextIsRight = true end
        return _currentSection
    end
    function wrapped:AddToggle(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v) if origCb then pcall(origCb, v) end; if holder.extra then pcall(holder.extra, v) end end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil; setting.Description = nil
        local obj = _currentSection:AddToggle(id, setting)
        return makeProxy(obj, holder)
    end
    function wrapped:AddButton(setting, cb)
        ensureSection()
        if type(setting) == "table" then setting["Description"] = nil; setting.Description = nil end
        local proxy = _currentSection:AddButton(setting, cb)
        if proxy then return makeProxy(proxy, {}) end
    end
    function wrapped:AddDropdown(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v) if origCb then pcall(origCb, v) end; if holder.extra then pcall(holder.extra, v) end end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil; setting.Description = nil
        local obj = _currentSection:AddDropdown(id, setting)
        return makeProxy(obj, holder)
    end
    function wrapped:AddSlider(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v) if origCb then pcall(origCb, v) end; if holder.extra then pcall(holder.extra, v) end end
        setting["Callback"] = setting.Callback
        setting["Description"] = nil; setting.Description = nil
        local obj = _currentSection:AddSlider(setting)
        return makeProxy(obj, holder)
    end
    function wrapped:AddInput(id, setting)
        ensureSection()
        local holder = { extra = nil }
        local origCb = setting.Callback or setting["Callback"]
        setting.Callback = function(v) if origCb then pcall(origCb, v) end; if holder.extra then pcall(holder.extra, v) end end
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
        return makeProxy(_currentSection:AddLabel(text), {})
    end
    return wrapped
end

-- TABS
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

-- THEME
pcall(function()
    local DarkBg = Color3.fromRGB(22, 33, 62)
    local BoxBg = Color3.fromRGB(15, 23, 42)
    local Crimson = Color3.fromRGB(233, 69, 96)
    local CrimsonDark = Color3.fromRGB(180, 40, 65)
    local TextWhite = Color3.fromRGB(240, 244, 248)
    local TextSub = Color3.fromRGB(180, 190, 210)
    if Library.SetTheme then
        Library:SetTheme({
            Background = DarkBg, Accent = Crimson, PrimaryText = TextWhite,
            SecondaryText = TextSub, Divider = CrimsonDark, Header = BoxBg,
            Box = BoxBg, Button = Crimson, Hover = Color3.fromRGB(255, 85, 110),
            Toggle = Crimson, ToggleBackground = BoxBg, Dropdown = BoxBg,
            DropdownBackground = DarkBg, Scrollbar = Crimson, Outline = Crimson,
            Shadow = Color3.fromRGB(10, 14, 28),
        })
    end
end)

Library:Notify({
    Title = "PK Shop Hub",
    Description = "Đã tải thành công PK Shop Hub!\nSẵn sàng chiến đấu & cày cấp.",
    Duration = 4
})

-- Anti AFK
Player.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait()
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

-- ============================================================
-- PAYLOAD DECODER — dán base64 ở đây
-- ============================================================
local ENCRYPTED_PAYLOAD = [[PAYLOAD_HERE]]
local XOR_KEY = "PKSHOPHUB_2024_SECRET"

local function decodePayload(s, k)
    local b = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    s = s:gsub('[^'..b..'=]', '')
    local raw = (s:gsub('.', function(x)
        if x == '=' then return '' end
        local r, f = '', (b:find(x, 1, true) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i-1) > 0 and '1' or '0') end
        return r
    end):gsub('%d%d%d?%d?%d?%d?%d?%d?%d?', function(x)
        if #x ~= 8 then return '' end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i,i) == '1' and 2^(8-i) or 0) end
        return string.char(c)
    end))
    local out = {}
    for i = 1, #raw do
        out[#out+1] = string.char(bit32.bxor(raw:byte(i), k:byte((i-1)%#k+1)))
    end
    return table.concat(out)
end

local ok, err = pcall(function()
    local fn = loadstring(decodePayload(ENCRYPTED_PAYLOAD, XOR_KEY), "PKShopHubPayload")
    if fn then fn() else error("Decode failed") end
end)
if not ok then warn("[PK Shop Hub] Load error: " .. tostring(err)) end