-- LocalScript: đặt trong StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local rng = Random.new()

local mauHienTai = Color3.new(1, 1, 1)
local tocDo, coBong, soLuong = 1, 1, 1
local dangBat = true
local bongTuyet = {}

local function taoGui(ten, thuTu)
	local g = Instance.new("ScreenGui")
	g.Name = ten
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = thuTu
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = playerGui
	return g
end

local guiTuyet = taoGui("ManTuyet", 1)
local guiMenu = taoGui("MenuTuyet", 10)

local nen = Instance.new("Frame")
nen.Size = UDim2.fromScale(1, 1)
nen.BackgroundColor3 = Color3.fromRGB(3, 6, 18)
nen.BackgroundTransparency = 0.45
nen.BorderSizePixel = 0
nen.Visible = false
nen.ZIndex = 0
nen.Parent = guiTuyet

local function boTron(f)
	Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
end

local function khung(cha, trongSuot, ds)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = mauHienTai
	f.BackgroundTransparency = trongSuot
	f.Parent = cha
	table.insert(ds, f)
	return f
end

-- Vẽ một đoạn thẳng (toạ độ theo tỉ lệ 0..1)
local function doan(cha, a, b, day, ds)
	local d = b - a
	local f = khung(cha, 0.05, ds)
	f.Position = UDim2.fromScale((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Size = UDim2.new(d.Magnitude, 0, 0, day)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	boTron(f)
end

local function huong(goc)
	return Vector2.new(math.cos(goc), math.sin(goc))
end

-- loai: "tinhthe" (bông 6 cánh), "cham" (hạt nhỏ), "mo" (đốm nhoè)
local function taoBong(loai)
	local goc = Instance.new("Frame")
	goc.AnchorPoint = Vector2.new(0.5, 0.5)
	goc.BackgroundTransparency = 1
	goc.Parent = guiTuyet

	local ds = {}
	local kich, nhanh

	if loai == "tinhthe" then
		kich, nhanh = rng:NextInteger(18, 42), rng:NextInteger(40, 70)
		local tam = Vector2.new(0.5, 0.5)
		local day = math.max(2, math.floor(kich / 14))
		for i = 0, 5 do
			local g = math.rad(i * 60)
			doan(goc, tam, tam + huong(g) * 0.5, day, ds)
			local giua = tam + huong(g) * 0.28
			doan(goc, giua, giua + huong(g + math.rad(45)) * 0.17, day, ds)
			doan(goc, giua, giua + huong(g - math.rad(45)) * 0.17, day, ds)
		end
	elseif loai == "cham" then
		kich, nhanh = rng:NextInteger(2, 8), rng:NextInteger(30, 60)
		local f = khung(goc, rng:NextNumber(0, 0.4), ds)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(1, 1)
		boTron(f)
	else
		kich, nhanh = rng:NextInteger(16, 34), rng:NextInteger(60, 100)
		for i, tl in ipairs({ 1, 0.75, 0.5 }) do
			local f = khung(goc, 0.9 - i * 0.12, ds)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromScale(tl, tl)
			boTron(f)
		end
	end

	table.insert(bongTuyet, {
		goc = goc, ds = ds, kich = kich, nhanh = nhanh,
		x = rng:NextNumber(), y = rng:NextNumber(),
		pha = rng:NextNumber(0, 6.28),
		xoay = loai == "tinhthe" and rng:NextNumber(-30, 30) or 0,
	})
end

local function taoTatCa()
	for _, b in ipairs(bongTuyet) do
		b.goc:Destroy()
	end
	table.clear(bongTuyet)
	for _ = 1, math.floor(18 * soLuong) do taoBong("tinhthe") end
	for _ = 1, math.floor(100 * soLuong) do taoBong("cham") end
	for _ = 1, math.floor(20 * soLuong) do taoBong("mo") end
end

taoTatCa()

RunService.RenderStepped:Connect(function(dt)
	if not dangBat then return end
	local man = guiTuyet.AbsoluteSize
	if man.Y == 0 then return end
	local t = os.clock()
	for _, b in ipairs(bongTuyet) do
		b.y += b.nhanh * tocDo * dt / man.Y
		if b.y > 1.05 then
			b.y = -0.05
			b.x = rng:NextNumber()
		end
		local lac = math.sin(t + b.pha) * 15
		b.goc.Position = UDim2.new(b.x, lac, b.y, 0)
		b.goc.Size = UDim2.fromOffset(b.kich * coBong, b.kich * coBong)
		b.goc.Rotation += b.xoay * dt
	end
end)

-- ===== MENU =====
local XAM = Color3.fromRGB(55, 60, 78)

local function nut(cha, chu, x, y, w, h, mau)
	local n = Instance.new("TextButton")
	n.Text = chu
	n.Position = UDim2.fromOffset(x, y)
	n.Size = UDim2.fromOffset(w, h)
	n.BackgroundColor3 = mau or XAM
	n.TextColor3 = Color3.new(1, 1, 1)
	n.Font = Enum.Font.GothamBold
	n.TextSize = 13
	n.Parent = cha
	Instance.new("UICorner", n).CornerRadius = UDim.new(0, 6)
	return n
end

local nutMo = nut(guiMenu, "❄", 10, 120, 40, 40)
nutMo.TextSize = 22

local menu = Instance.new("ScrollingFrame")
menu.Position = UDim2.fromOffset(60, 60)
menu.Size = UDim2.new(0, 220, 0.8, 0)
menu.CanvasSize = UDim2.fromOffset(0, 342)
menu.ScrollBarThickness = 4
menu.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
menu.Visible = false
menu.Parent = guiMenu
Instance.new("UICorner", menu)
local gioiHan = Instance.new("UISizeConstraint", menu)
gioiHan.MaxSize = Vector2.new(220, 342)

nutMo.Activated:Connect(function()
	menu.Visible = not menu.Visible
end)

local function doiMau(mau)
	mauHienTai = mau
	for _, b in ipairs(bongTuyet) do
		for _, f in ipairs(b.ds) do
			f.BackgroundColor3 = mau
		end
	end
end

local thanhTruot = {}

local function truot(ten, y, min, max, giaTri, mauThanh, khiDoi)
	local nhan = Instance.new("TextLabel")
	nhan.Position = UDim2.fromOffset(10, y)
	nhan.Size = UDim2.fromOffset(70, 18)
	nhan.BackgroundTransparency = 1
	nhan.TextColor3 = Color3.new(1, 1, 1)
	nhan.Font = Enum.Font.Gotham
	nhan.TextSize = 12
	nhan.TextXAlignment = Enum.TextXAlignment.Left
	nhan.Text = ten
	nhan.Parent = menu

	local ray = nut(menu, "", 80, y + 4, 128, 10, XAM)
	ray.AutoButtonColor = false
	local day = Instance.new("Frame")
	day.BackgroundColor3 = mauThanh
	day.BorderSizePixel = 0
	day.Parent = ray
	Instance.new("UICorner", day)

	local s = { ray = ray, khiDoi = khiDoi, min = min, max = max }
	function s.dat(v)
		day.Size = UDim2.fromScale((v - min) / (max - min), 1)
	end
	s.dat(giaTri)
	thanhTruot[ray] = s
	return s
end

local rgb = {}
local function mauTuThanh(i, v)
	local c = { mauHienTai.R, mauHienTai.G, mauHienTai.B }
	c[i] = v
	doiMau(Color3.new(c[1], c[2], c[3]))
end

local mauSan = {
	Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 200, 255),
	Color3.fromRGB(255, 140, 200), Color3.fromRGB(180, 120, 255),
	Color3.fromRGB(255, 215, 80), Color3.fromRGB(255, 80, 80),
	Color3.fromRGB(100, 255, 150), Color3.fromRGB(255, 150, 60),
}
for i, mau in ipairs(mauSan) do
	local n = nut(menu, "", 10 + ((i - 1) % 4) * 51, 10 + math.floor((i - 1) / 4) * 38, 44, 30, mau)
	n.Activated:Connect(function()
		doiMau(mau)
		rgb[1].dat(mau.R)
		rgb[2].dat(mau.G)
		rgb[3].dat(mau.B)
	end)
end

rgb[1] = truot("Đỏ", 90, 0, 1, 1, Color3.fromRGB(255, 80, 80), function(v) mauTuThanh(1, v) end)
rgb[2] = truot("Xanh lá", 112, 0, 1, 1, Color3.fromRGB(80, 220, 100), function(v) mauTuThanh(2, v) end)
rgb[3] = truot("Xanh dương", 134, 0, 1, 1, Color3.fromRGB(80, 140, 255), function(v) mauTuThanh(3, v) end)
truot("Tốc độ", 164, 0.2, 3, 1, Color3.new(1, 1, 1), function(v) tocDo = v end)
truot("Kích cỡ", 186, 0.5, 2, 1, Color3.new(1, 1, 1), function(v) coBong = v end)
local sl = truot("Số lượng", 208, 0.2, 2, 1, Color3.new(1, 1, 1), function(v) soLuong = v end)

local nutNen = nut(menu, "Nền đêm: TẮT", 10, 240, 198, 30)
nutNen.Activated:Connect(function()
	nen.Visible = not nen.Visible
	nutNen.Text = nen.Visible and "Nền đêm: BẬT" or "Nền đêm: TẮT"
end)

local nutBat = nut(menu, "Tuyết: BẬT", 10, 276, 198, 30)
nutBat.Activated:Connect(function()
	dangBat = not dangBat
	for _, b in ipairs(bongTuyet) do
		b.goc.Visible = dangBat
	end
	nutBat.Text = dangBat and "Tuyết: BẬT" or "Tuyết: TẮT"
end)

-- Kéo thanh trượt (chuột và cảm ứng)
local dangKeo

local function keo(input)
	local r = dangKeo.ray
	local p = math.clamp((input.Position.X - r.AbsolutePosition.X) / r.AbsoluteSize.X, 0, 1)
	local v = dangKeo.min + p * (dangKeo.max - dangKeo.min)
	dangKeo.dat(v)
	dangKeo.khiDoi(v)
end

local function laBam(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

for ray, s in pairs(thanhTruot) do
	ray.InputBegan:Connect(function(input)
		if laBam(input) then
			dangKeo = s
			menu.ScrollingEnabled = false
			keo(input)
		end
	end)
end

UIS.InputChanged:Connect(function(input)
	if dangKeo and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		keo(input)
	end
end)

UIS.InputEnded:Connect(function(input)
	if dangKeo and laBam(input) then
		if dangKeo == sl then
			taoTatCa()
			for _, b in ipairs(bongTuyet) do
				b.goc.Visible = dangBat
			end
		end
		dangKeo = nil
		menu.ScrollingEnabled = true
	end
end)
