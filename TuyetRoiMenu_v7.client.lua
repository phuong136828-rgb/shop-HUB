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


-- ===== TÍNH NĂNG THÊM: cầu vồng, gió, đẩy tuyết =====
menu.CanvasSize = UDim2.fromOffset(0, 416)
gioiHan.MaxSize = Vector2.new(220, 416)

local gio, cauVong, dayTuyet = 0, false, true

local thanhGio = truot("Gió", 312, -150, 150, 0, Color3.fromRGB(150, 220, 255), function(v) gio = v end)
thanhGio.ray.InputBegan:Connect(function(input)
	if laBam(input) then
		dangKeo = thanhGio
		menu.ScrollingEnabled = false
		keo(input)
	end
end)

local nutCauVong = nut(menu, "Cầu vồng: TẮT", 10, 340, 198, 30)
nutCauVong.Activated:Connect(function()
	cauVong = not cauVong
	nutCauVong.Text = cauVong and "Cầu vồng: BẬT" or "Cầu vồng: TẮT"
	if not cauVong then
		doiMau(mauHienTai)
	end
end)

local nutDay = nut(menu, "Đẩy tuyết: BẬT", 10, 376, 198, 30)
nutDay.Activated:Connect(function()
	dayTuyet = not dayTuyet
	nutDay.Text = dayTuyet and "Đẩy tuyết: BẬT" or "Đẩy tuyết: TẮT"
end)

RunService.RenderStepped:Connect(function(dt)
	if not dangBat then return end
	local man = guiTuyet.AbsoluteSize
	if man.X == 0 or man.Y == 0 then return end
	local chuot = UIS:GetMouseLocation()
	local t = os.clock()

	for i, b in ipairs(bongTuyet) do
		b.x = (b.x + gio * dt / man.X) % 1

		if dayTuyet then
			local lech = Vector2.new(b.x * man.X, b.y * man.Y) - chuot
			local xa = lech.Magnitude
			if xa < 100 and xa > 1 then
				local luc = lech.Unit * (100 - xa) * 6 * dt
				b.x += luc.X / man.X
				b.y += luc.Y / man.Y
			end
		end

		if cauVong then
			local mau = Color3.fromHSV((t * 0.1 + i / 40) % 1, 0.55, 1)
			for _, f in ipairs(b.ds) do
				f.BackgroundColor3 = mau
			end
		end
	end
end)


-- ===== CUSTOM SKY =====
-- Dán ID ảnh (Image ID) vào đây, hoặc nhập trong menu
local ID_ANH = ""

local Lighting = game:GetService("Lighting")

menu.CanvasSize = UDim2.fromOffset(0, 488)
gioiHan.MaxSize = Vector2.new(220, 488)

local oID = Instance.new("TextBox")
oID.Position = UDim2.fromOffset(10, 416)
oID.Size = UDim2.fromOffset(198, 26)
oID.PlaceholderText = "Nhập Image ID"
oID.Text = ID_ANH
oID.ClearTextOnFocus = false
oID.Font = Enum.Font.Gotham
oID.TextSize = 13
oID.Parent = menu

local nutTroi = nut(menu, "Trời ảnh: TẮT", 10, 448, 198, 30)
local troiMoi
local troiCu = {}

nutTroi.Activated:Connect(function()
	if troiMoi then
		troiMoi:Destroy()
		troiMoi = nil
		for _, s in ipairs(troiCu) do
			s.Parent = Lighting
		end
		table.clear(troiCu)
		nutTroi.Text = "Trời ảnh: TẮT"
		return
	end

	local so = string.match(oID.Text, "%d+")
	if not so then
		oID.Text = ""
		oID.PlaceholderText = "Chưa có ID ảnh!"
		return
	end

	for _, s in ipairs(Lighting:GetChildren()) do
		if s:IsA("Sky") then
			table.insert(troiCu, s)
			s.Parent = nil
		end
	end

	local anh = "rbxassetid://" .. so
	troiMoi = Instance.new("Sky")
	troiMoi.SkyboxFt = anh
	troiMoi.SkyboxBk = anh
	troiMoi.SkyboxLf = anh
	troiMoi.SkyboxRt = anh
	troiMoi.Parent = Lighting
	nutTroi.Text = "Trời ảnh: BẬT"
end)


-- ===== BÃO TUYẾT + SAO BĂNG =====
local TweenService = game:GetService("TweenService")

menu.CanvasSize = UDim2.fromOffset(0, 560)
gioiHan.MaxSize = Vector2.new(220, 560)

local bao, saoBang = false, false

local nutBao = nut(menu, "Bão tuyết: TẮT", 10, 484, 198, 30)
nutBao.Activated:Connect(function()
	bao = not bao
	nutBao.Text = bao and "Bão tuyết: BẬT" or "Bão tuyết: TẮT"
end)

local nutSao = nut(menu, "Sao băng: TẮT", 10, 520, 198, 30)
nutSao.Activated:Connect(function()
	saoBang = not saoBang
	nutSao.Text = saoBang and "Sao băng: BẬT" or "Sao băng: TẮT"
end)

RunService.RenderStepped:Connect(function(dt)
	if not (bao and dangBat) then return end
	local man = guiTuyet.AbsoluteSize
	if man.X == 0 or man.Y == 0 then return end
	for _, b in ipairs(bongTuyet) do
		b.y += b.nhanh * 2 * tocDo * dt / man.Y
		b.x = (b.x + b.nhanh * 4 * dt / man.X) % 1
	end
end)

local function phongSao()
	local sao = Instance.new("Frame")
	sao.AnchorPoint = Vector2.new(0.5, 0.5)
	sao.Size = UDim2.fromOffset(140, 3)
	sao.Position = UDim2.fromScale(rng:NextNumber(0.1, 0.7), rng:NextNumber(0, 0.35))
	sao.Rotation = 30
	sao.BorderSizePixel = 0
	sao.BackgroundColor3 = mauHienTai
	sao.Parent = guiTuyet

	local mo = Instance.new("UIGradient", sao)
	mo.Transparency = NumberSequence.new(1, 0) -- đuôi mờ, đầu sáng

	local bay = TweenService:Create(sao, TweenInfo.new(0.8, Enum.EasingStyle.Linear), {
		Position = sao.Position + UDim2.fromOffset(433, 250),
		BackgroundTransparency = 1,
	})
	bay.Completed:Connect(function()
		sao:Destroy()
	end)
	bay:Play()
end

task.spawn(function()
	while true do
		task.wait(rng:NextNumber(1, 3))
		if saoBang then
			phongSao()
		end
	end
end)


-- ===== ẢNH TRÊN TRỜI (vẽ bằng ô màu, không cần ID) =====
local DU_LIEU = "01bbc8c703adc3ce02bbc8c7017d8c79016d6a600174756b016d6a6001bfbea201dae1db03d8d7c801c6c9bf01bbc8c701c6c9bf01bbc8c702adc3ce01bbc8c701c6c9bf04d2d4cb02c6c9bf02d2d4cb01c6c9bf02d2d4cb02bbc8c702c4d3d501c6c9bf01adc3ce02bbc8c702c6c9bf05d2d4cb01d8d7c801b8b69c0192937a02c4c1a901c7c6a701cbc7b401c6c4b301c7c6a701c6c4b306c7c6a701c4c1a903c7c6a701bfbea203b8b69c04b0b39302b8b69c02bfbea202c4c1a903d2d4cb01e7eae102eef0e703e7eae101e6e7d801e7eae101e6e7d801e7eae101bbc8c702adc3ce01bbc8c701c4d3d501bbc8c7017a7f720174756b026d6a60017d8c7901d2d4cb01d8d7c801d2d4cb01d8d7c801d2d4cb01c6c9bf02bbc8c701adc3ce01bbc8c702c6c9bf05d2d4cb01c6c9bf01d2d4cb01bbc8c701c4d3d501d2d4cb01c4d3d502bbc8c701c4d3d505bbc8c702c6c9bf02d3d1ba01c6c9bf03d2d4cb01b8b69c017d8c7902c4c1a901cbc7b401c6c4b302c7c6a702c6c4b309c7c6a702bfbea201b8b69c05b0b39302b8b69c02bfbea201c4c1a901c6c4b302d2d4cb01d3d1ba01e7eae102eef0e703e7eae101e6e7d801e7eae101e6e7d801e4e4d801c4d3d501bbc8c702adc3ce02c4d3d5017a7f720274756b026d6a600191a99f01d2d4cb01d8d7c802d2d4cb01d8d7c801d2d4cb02bbc8c702c6c9bf01bbc8c701c6c9bf01d2d4cb03c6c9bf04bbc8c703c4d3d501c6c9bf01c4d3d506bbc8c701c6c9bf01d3d1ba01c6c9bf03d2d4cb01d8d7c801c6c4b3017d8c7902c4c1a902cbc7b40ec7c6a701bfbea201b8b69c04b0b39303b8b69c03bfbea201c6c4b301d8d7c802d2d4cb01e6e7d802eef0e704e7eae101e6e7d802e4e4d803c4d3d501bbc8c701c4d3d501adc3ce026d6a600174756b026d6a600174756b01bbc8c704d2d4cb01d8d7c801d2d4cb05bbc8c702c6c9bf01d2d4cb05bbc8c702c4d3d508bbc8c701adc3ce01bbc8c701d8d7c803c6c9bf01d2d4cb01d8d7c801c6c4b3017d8c7902c4c1a910c7c6a701bfbea203b8b69c02b0b39303b8b69c01bfbea201c4c1a901bfbea201c6c4b303d8d7c801e6e7d802eef0e703e7eae102e6e7d802e4e4d802c4d3d501d2d4cb02c4d3d501bbc8c70374756b036d6a6001b8b69c06d2d4cb02bbc8c701adc3ce04bbc8c701c6c9bf0dbbc8c702c4d3d502adc3ce03d2d4cb02c6c9bf01d2d4cb01c6c9bf017d8c7901bfbea201c4c1a901d2c5ac02d2cbae0dc7c6a701bfbea203b8b69c02b0b39302b8b69c01bfbea203c4c1a901cccab702d8d7c801d2d4cb01e6e7d802eef0e703e7eae103e6e7d801e4e4d806c4d3d5017d8c790174756b046d6a600191a99f01dae1db05d2d4cb03bbc8c701adc3ce08bbc8c703adc3ce03bbc8c701adc3ce01bbc8c701adc3ce01bbc8c701c4d3d501adc3ce01bbc8c702d2d4cb01d3d1ba02bbc8c702c6c9bf017d8c7901bfbea201c4c1a904d2cbae0dc7c6a701bfbea203b8b69c01b0b39302b8b69c01bfbea202c4c1a901bfbea201d0cbb801d8d7c802d2d4cb01e4e4d802eef0e705e7eae102e4e4d802c4d3d502dae1db02c4d3d50192937a0174756b046d6a600192937a06d2d4cb0dbbc8c702adc3ce04bbc8c701adc3ce02bbc8c702c4d3d502dae1db01d2d4cb01d8d7c801c6c9bf03bbc8c7017d8c7901bfbea201c6c4b303d2cbae01d2c5ac03c7c6a702d2c5ac08c7c6a701bfbea203b8b69c01b0b39302b8b69c01bfbea203c4c1a901d3d1ba01dddac801d8d7c801d3d1ba01e4e4d803eef0e704e7eae102e4e4d801c4d3d503dae1db01c4d3d501b8b69c0192937a056d6a600174756b01c6c9bf01dae1db03d2d4cb01c4d3d509bbc8c702adc3ce04bbc8c702adc3ce01bbc8c704adc3ce01c4d3d503dae1db04c4d3d502bbc8c7017d8c7901b8b69c01c6c4b303d2cbae04d2c5ac03d2cbae02d2c5ac05c7c6a701bfbea206b8b69c01bfbea203c4c1a901d3d1ba01dddac801d8d7c801d3d1ba01e4e4d801eef0e705e7eae102e6e7d801e4e4d805dae1db0191a99f0474756b026d6a60015d524a01b0b39301dae1db03d2d4cb03bbc8c702c4d3d507bbc8c701c6c9bf04d2d4cb01c6c9bf05bbc8c702c4d3d501dae1db01c4d3d501adc3ce03c4d3d501adc3ce01c4d3d5017d8c7901b8b69c06d2cbae01d2c5ac05d2cbae02d2c5ac05c7c6a701bfbea205b8b69c04c4c1a901d3d1ba01dddac801d8d7c801d3d1ba01dae1db02eef0e704e7eae101e6e7d802e4e4d801adc3ce03dae1db01c4d3d50192937a017a7f72016d6a600174756b017d8c79026d6a60015d524a0192937a01dae1db01d8d7c802d2d4cb02bbc8c702c4d3d501bbc8c701c6c9bf01bbc8c701c6c9bf03bbc8c701c6c9bf05d2d4cb01c6c9bf05bbc8c703c4d3d501adc3ce01c4d3d502dae1db01c4d3d501adc3ce01c4d3d50192937a01b0b3930bd2cbae04d2c5ac04c7c6a701bfbea205b8b69c04c4c1a901d8d7c801dddac801d8d7c801d3d1ba01dddac801eef0e706e7eae102e4e4d802adc3ce01dae1db01e7eae101bbc8c7017a7f720174756b016d6a600274756b026d6a60015d524a017d8c7901d8d7c801b8b69c01dddac801d8d7c801d2d4cb01bbc8c702c4d3d501d2d4cb01d8d7c804d2d4cb02c6c9bf05d2d4cb01d3d1ba01c6c9bf04bbc8c701dae1db01e7eae101dae1db04c4d3d501adc3ce01c4d3d501dae1db0191a99f01b0b39301ccd1b20dd2cbae02d2c5ac03c7c6a701bfbea204b8b69c01bfbea203c4c1a901c6c4b303d8d7c801d3d1ba01d8d7c801eef0e703e7eae102e6e7d803e4e4d801c4d3d501adc3ce01c4d3d502dae1db017a7f72016d6a600274756b046d6a60017d8c7901e4e4d80191a99f01c6c4b301e4e4d801d8d7c802c4d3d501dae1db01e4e4d801d8d7c807d2d4cb02d3d1ba02d2d4cb01d3d1ba01c6c9bf04bbc8c701dae1db01eef0e702e7eae105c4d3d501dae1db0191a99f01b0b39301ccd1b20fd2cbae02d2c5ac01c7c6a702bfbea203b8b69c01bfbea201c4c1a901c6c4b301c4c1a901c6c4b302d8d7c801d2d4cb01d3d1ba01d8d7c801eef0e703e7eae102e6e7d803e4e4d801c4d3d50191a99f03adc3ce017d8c79016d6a600274756b046d6a60017a7f7201dae1db017d8c790192937a01e7eae101e4e4d801dae1db01c4d3d502e7eae101dddac801d8d7c803d2d4cb01d8d7c803d2d4cb01c6c9bf02d2d4cb03c6c9bf02bbc8c701c6c9bf01d2d4cb02eef0e702e7eae103dae1db01d2d4cb01dae1db0191a99f01aba88101d0cbb801d2cbae02ccd1b20dd2cbae01d2c5ac01c7c6a702bfbea202b8b69c02bfbea203c4c1a901c6c4b302d8d7c801d2d4cb01d0cbb801d8d7c801eef0e703e7eae105e4e4d802adc3ce01c4d3d501dae1db01c4d3d5017a7f72026d6a600174756b046d6a60017a7f720191a99f016d6a600174756b01c6c9bf01e7eae102dae1db02e7eae101dddac801d8d7c802d2d4cb03d8d7c802d2d4cb01d3d1ba02d2d4cb01bbc8c702d2d4cb03bbc8c701d2d4cb03eef0e702e7eae104dae1db0191a99f0192937a01d3d1ba04ccd1b20dd2cbae02c7c6a701bfbea202b8b69c02bfbea203c4c1a901cbc7b402d8d7c801d2d4cb01d0cbb801d2d4cb02e7eae102e6e7d804e4e4d801dae1db03adc3ce01c4d3d501bbc8c7017a7f72026d6a600174756b026d6a600174756b016d6a600191a99f0174756b026d6a6001bbc8c701e7eae101dae1db02eef0e701e7eae101dae1db01d8d7c802d2d4cb04d8d7c803d2d4cb01c6c9bf01bbc8c702d2d4cb01c6c9bf02bbc8c701c6c9bf01e7eae103eef0e701e7eae103dae1db01e7eae101c4c1a90192937a01d3d1ba01ccd1b201d3d1ba01ccd1b201d3d1ba01ccd1b20dd2cbae01c7c6a704bfbea201c4c1a901c6c4b302c4c1a901cbc7b402d8d7c801d3d1ba01c6c9bf01d3d1ba04e7eae105e4e4d804adc3ce017a7f72036d6a600474756b016d6a600191a99f017d8c79016d6a60017a7f7201bbc8c701c4d3d503eef0e701e7eae101e4e4d801d8d7c802d2d4cb01dddac801d8d7c801dddac801dae1db09d2d4cb02c6c9bf01dae1db03eef0e702e7eae102dae1db01e7eae101bbc8c70192937a01d3d1ba01d2cbae02ccd1b201d3d1ba01dbd5ba01d7cbb703d2cbae02ccd1b201d2cbae01ccd1b205d2cbae01c7c6a704bfbea201c4c1a902c6c4b301c4c1a901cecab701dddac801d8d7c801d3d1ba01cccab701d3d1ba02e7eae103e6e7d804e4e4d802adc3ce01c4d3d50191a99f017a7f720174756b016d6a600374756b027a7f720274756b017a7f720174756b017a7f72017d8c7901adc3ce01dae1db01eef0e701e7eae102e4e4d801d8d7c802d2d4cb01dae1db01dddac801dae1db02dddac801dae1db06d2d4cb01dae1db01d2d4cb01c6c9bf01dae1db01eef0e702e7eae105dae1db01bbc8c70192937a01d3d1ba01d2cbae01d3d1ba01dbd5ba01d3d1ba01ccd1b202d2cbae01d3d1ba01dbd5ba05ccd1b205d2cbae01c7c6a703bfbea201c4c1a902c6c4b301c4c1a901d0cbb802d8d7c801d3d1ba02d0cbb802e7eae103e6e7d804e4e4d80291a99f01adc3ce01c4d3d5017a7f720174756b0a7a7f720174756b027a7f720191a99f02adc3ce01bbc8c701c4d3d501bbc8c701d2d4cb01d8d7c802dae1db02e4e4d802d2d4cb02dae1db01e4e4d801dae1db02d2d4cb01d8d7c802d2d4cb01dae1db01eef0e703e7eae101dae1db01e7eae101e4e4d801e6e7d801d2d4cb0192937a02ccd1b201c4c1a901aba8810592937a01b8b69c01d2cbae01dbd5ba04ccd1b204d2cbae01c7c6a703bfbea201c4c1a902c6c4b301c4c1a901d3d1ba01dddac802d3d1ba02d0cbb801e6e7d803e7eae101e6e7d804e4e4d801adc3ce0191a99f01adc3ce01dae1db01bbc8c7017a7f72047d8c79057a7f72017d8c790174756b017a7f720174756b0191a99f01adc3ce01c4d3d502dae1db01bbc8c701adc3ce01e4e4d801dae1db01e4e4d801d2d4cb04adc3ce01bbc8c701adc3ce01bbc8c702dae1db03d2d4cb01e7eae103eef0e703e7eae102e4e4d801d2d4cb0192937a01cccab701b0b393016d6a60015d524a056d6a60015d524a016d6a600192937a01c7c6a701dbd5ba01d2cbae03ccd1b202d2cbae01c7c6a702bfbea201c4c1a903c6c4b301c4c1a901d3d1ba01dddac803d3d1ba01d0cbb801e4e4d802e7eae102e6e7d803e4e4d801dae1db01adc3ce01c4d3d502dae1db01b8b69c057d8c79097a7f72017d8c7903adc3ce02dae1db02adc3ce02dae1db0291a99f01adc3ce01c4d3d502adc3ce01c4d3d502adc3ce03dae1db01d2d4cb01e7eae105eef0e701e7eae103e4e4d8027a7f72024b3a34015d524a026d6a60065d524a016d6a6001b8b69c01dbd5ba03ccd1b202d2cbae02c7c6a701bfbea201c4c1a904c6c4b301d8d7c801dddac801d8d7c801d3d1ba01d0cbb801cecab701e4e4d802e7eae102e6e7d804e4e4d802c4d3d501e7eae101dae1db0191a99f017d8c790292937a037d8c79037a7f720274756b017a7f72017d8c79017a7f720174756b01adc3ce02c4d3d501adc3ce02c4d3d507adc3ce01bbc8c701c4d3d502dae1db02adc3ce0291a99f02adc3ce01dae1db05eef0e701e6e7d801e7eae101b0b393016d6a60015d524a05382925044b3a34045d524a01b0b39301dbd5ba02ccd1b203d2cbae01c4c1a901bfbea201c4c1a904c6c4b301d8d7c801dddac801d8d7c801d3d1ba01d0cbb801cbc7b401e4e4d802e7eae102e6e7d803e4e4d801dae1db04eef0e70191a99f0392937a047d8c79027a7f720374756b017d8c79017a7f72016d6a600192937a04c4d3d503adc3ce0191a99f06adc3ce01c4d3d501dae1db01c4d3d501adc3ce0191a99f017d8c790191a99f017d8c790191a99f01adc3ce05eef0e701c6c4b3015d524a026d6a60015d524a014b3a34025d524a016d6a60015d524a024b3a3401382925014b3a34025d524a014b3a34015d524a01bfbea201dbd5ba01ccd1b203d2cbae01c7c6a702c4c1a904c6c4b302dddac801d8d7c801d3d1ba01d0cbb801c6c4b301dddac801eef0e701e7eae102e6e7d804e4e4d803eef0e701dae1db0192937a017d8c790292937a017d8c79047a7f720474756b017a7f72017d8c790274756b0291a99f05c4d3d508adc3ce03c4d3d502adc3ce0291a99f03adc3ce03eef0e701dae1db016d6a60014b3a34016d6a600174756b025d524a014b3a34026d6a60015d524a084b3a34016d6a6001d3d1ba04d2cbae01c7c6a701c4c1a901c7c6a703c6c4b301cbc7b402dddac801d8d7c801d3d1ba01d0cbb801c6c4b301dddac801eef0e703e6e7d803e4e4d801dae1db03dae1db01adc3ce017d8c790392937a027d8c79027a7f720174756b017a7f720274756b017a7f72027d8c790174756b016d6a600192937a017d8c790191a99f01adc3ce02bbc8c703c4d3d501adc3ce0291a99f01adc3ce0291a99f04adc3ce01c4d3d502adc3ce04dae1db02adc3ce017d8c7901382925014b3a34015d524a026d6a60024b3a34016d6a60015d524a034b3a3401382925034b3a34015d524a014b3a340138292501aba88101dbd5ba03d2cbae01c7c6a701bfbea201c4c1a903c6c4b301cbc7b402dddac801d8d7c801d3d1ba01d0cbb801c4c1a901dddac801e7eae102e6e7d805e4e4d802e7eae101eef0e701adc3ce017d8c790192937a027d8c79017a7f72017d8c79027a7f72017d8c790374756b017a7f72027d8c79017a7f72016d6a60017a7f720274756b01adc3ce01c4d3d501bbc8c701c4d3d502bbc8c70191a99f057d8c790191a99f02adc3ce03c4d3d501adc3ce01c4d3d501e7eae102eef0e702adc3ce015d524a03382925025d524a01845750035d524a034b3a3402382925054b3a34015d524a01dbd5ba03d2cbae01c7c6a701c4c1a901c7c6a703c6c4b301cecab702dddac801d8d7c801d3d1ba01cecab701c4c1a901d3d1ba03e7eae105e4e4d802dae1db01eef0e701dae1db0191a99f037d8c79037a7f72017d8c7901adc3ce0191a99f0274756b047a7f720174756b016d6a600174756b016d6a60017d8c7902adc3ce0191a99f0292937a017a7f720174756b017a7f720274756b017d8c790191a99f02adc3ce03c4d3d501adc3ce01c4d3d501e7eae103eef0e701adc3ce014b3a3403382925014b3a34018457500292786701845750015d524a024b3a34023829250125171404382925024b3a3401b8b69c01dbd5ba02d2cbae03c7c6a701c6c4b301cbc7b401c6c4b301cccab702dddac801d8d7c801d3d1ba01cccab701c4c1a901d3d1ba02e7eae103e6e7d803e4e4d801dbd5ba01e4e0b801d2cbae01d8d7c801bbc8c70192937a037a7f720174756b027a7f7202adc3ce017d8c790174756b027a7f720274756b026d6a600174756b016d6a60017d8c7901c4d3d50191a99f0174756b0192937a017a7f72016d6a600192937a047d8c790193a86101d3c1820192937a017d8c790191a99f03adc3ce01c4d3d503dae1db01adc3ce023829250125171401382925014b3a340184575002ba7e6f0192786701845750015d524a014b3a34033829250125171403382925024b3a340192937a01e4e0b802d2cbae03c7c6a702cbc7b401c7c6a701d3d1ba02dddac801d8d7c801d3d1ba01cecab701c4c1a901d3d1ba03e7eae102e6e7d803e4e4d804e6d57301d3c1820192937a017d8c79027a7f720192937a0193a861037d8c79017a7f72016d6a600374756b056d6a600192937a01c4d3d501adc3ce017a7f72017d8c790174756b017d8c790193a861017d8c79027a7f720174756b0192937a01aba881037a7f720192937a01b0c08f01c7c6a702d8d7c801d2d4cb01dae1db0192937a01251714013829250125171401382925015d524a0192786701ba7e6f01bf957401ba7e6f01927867015d524a014b3a34033829250125171403382925024b3a340174756b01dbd5ba02d2cbae03c7c6a702cbc7b401c6c4b301d3d1ba01e4e4d801dddac801d8d7c801d3d1ba01cccab701c4c1a901d0cbb801e7eae101e6e7d801e7eae101e6e7d804e4e4d801b0c08f01aba88101d3c18202e6d57301b0b393017d8c79017a7f720174756b02aba8810293a861017d8c79017a7f720174756b016d6a600174756b017a7f72056d6a60017d8c7901adc3ce0292937a037a7f720192937a027d8c790292937a01b0c08f01aba881016d6a600174756b017a7f720192937a01aba88101b0c08f02e4e0b801ccd1b201e4e0b80192937a03251714013829250184575001ba7e6f01bf957401c4a47d01bf957401ba7e6f01845750015d524a033829250225171403382925014b3a34016d6a6001dbd5ba01d3d1ba01d2cbae01d2c5ac01c7c6a701c6c4b302cbc7b401c6c4b301d8d7c801e4e4d801dddac801dbd5ba01d3d1ba01cecab701c4c1a901cccab704e6e7d804e4e4d801b0b39301aba88101b0b39303e6d5730192937a027a7f720192937a0193a861037d8c79027a7f72026d6a600174756b036d6a600174756b016d6a60017a7f7201aba8810193a8610192937a017a7f72016d6a600174756b01aba881017d8c79017a7f7204aba881027a7f720493a86101c7c6a701bfbea20191a99f01b0b39301aba88103251714014b3a340192786701ba7e6f04bf957401927867015d524a0238292503251714043829250174756b01dbd5ba02d3d1ba01d2cbae01c7c6a704cbc7b401dbd5ba02dddac801dbd5ba01d7cbb701cecab701c4c1a901cccab705e6e7d803e4e4d801aba88103b0c08f01d3c18201e6d57301d3c18201cfb6810293a861047d8c790174756b0292937a017a7f72066d6a6001aba8810192937a0174756b017a7f72026d6a600174756b017a7f72016d6a600174756b027a7f72017d8c790192937a027d8c790493a86101aba8810391a99f017d8c790225171401382925015d524a028457500192786702bf95740192786702845750014b3a34013829250425171403382925017a7f7201dbd5ba01ccd1b201d3d1ba01d2cbae01c7c6a701cbc7b401d2cbae02cbc7b401dbd5ba02dddac801dbd5ba01d7cbb701cbc7b401c6c4b301cbc7b405e6e7d803e4e4d801e6d57301b0c08f0292937a02aba88102d3c1820293a8610192937a017d8c79017a7f720274756b027d8c790192937a017d8c79017a7f720174756b036d6a600192937a027a7f720174756b016d6a60019278670192937a027a7f72027d8c790192937a0193a8610192937a027d8c790292937a017d8c790192937a0291a99f01b8b69c01b0c08f016d6a6002251714015d524a01845750029278670184575002ba7e6f0292786701845750015d524a0138292505251714023829250174756b02dbd5ba01d7cbb701d2cbae01d2c5ac03d2cbae01cbc7b403dddac801dbd5ba01d7cbb701cecab701d2c5ac01cbc7b401e4e4d803e6e7d804e4e4d801aba8810192937a0291a99f027d8c790192937a0293a861017d8c790192937a01b0b3930192937a017a7f72017d8c7901b0b393017d8c79016d6a600292937a017a7f72036d6a600174756b037d8c790293a861037d8c790292937a017d8c79017a7f720192937a0193a8610592937a01bfbea201ccd1b201edeac001ccd1b2016d6a600125171401382925025d524a01382925014b3a340192786702ba7e6f0192786701845750014b3a3401382925014b3a340525171402382925016d6a6003dbd5ba06d2cbae01dddac801e4e4d801dddac801d8d7c802d7cbb701d2c5ac01cbc7b401e4e4d802e6e7d805e4e4d80191a99f01b0c08f0391a99f0192937a047d8c790292937a02b0b393017d8c790191a99f0192937a017a7f7201aba8810192937a017a7f72036d6a60027d8c790192937a057d8c79027a7f72027d8c790493a86103aba88101b0c08f01b0b39301c4c1a902ccd1b2015d524a01251714014b3a34048457500192786702bf957401ba7e6f0292786702845750015d524a0425171402382925016d6a6003dbd5ba05d2cbae01d0cbb801dddac801e4e4d801dddac801d8d7c801d3d1ba01d7cbb701d2c5ac01c6c4b301e4e4d801e6e7d806e4e4d803b0c08f0191a99f03aba88101b0c08f01aba881037d8c790392937a017d8c79017a7f72027d8c79017a7f72017d8c790193a861017d8c790174756b027d8c7901b8b69c01bfbea201aba881027d8c790192937a01aba8810292937a0193a86102aba88101d4a96601d3c18201e3c37601e6d57301e3c37605e6d573014b3a3401251714015d524a03ba7e6f03bf957401c4a47d06bf9574018457500325171401382925014b3a34015d524a01d2cbae02dbd5ba05d2cbae01d3d1ba01e6e7d801e4e4d802dddac802d7cbb701d2c5ac01c4c1a901e4e4d802e6e7d805e4e4d802b0c08f01bfbea20291a99f01aba88102b0c08f01c7c6a701b0c08f01aba8810192937a017a7f720192937a017d8c79017a7f720174756b017d8c79037a7f72017d8c79017a7f72027d8c7901aba88101b8b69c01b0c08f01b0b39302aba88101e3c37603e6d57303e3c3760ae6d573014b3a34013829250184575001c4a47d04bf957401c4a47d01bfbea206c4a47d01bf9574015d524a0225171402382925016d6a6001c4c1a902dbd5ba01d7cbb701d2c5ac02d2cbae01d0cbb801d3d1ba02e4e4d801dddac801dbd5ba02d7cbb701d2c5ac01c4c1a901dddac803e6e7d804e4e4d801b0b39302bfbea202b0b39303aba88102b0c08f01d3c18202aba8810193a8610192937a047d8c79017a7f720192937a01aba8810193a86101aba88101b0c08f01d3c18202e3c37603e6d57301d4a96603e6d57301e3c3760ce6d573015d524a013829250192786703c4a47d02bf957401cfb68101bfbea201c4a47d01bf957405c4a47d01845750014b3a3403382925016d6a6001d2cbae02dbd5ba01d7cbb704d2cbae01d3d1ba02e4e4d801dddac801dbd5ba01d7cbb701d2cbae01d2c5ac01c4c1a901dddac801e7eae101e4e4d801e6e7d804e4e4d801d3c18204e6d57301d3c18201aba88102d3c18201cfb68101e3c37602d3c18201d4a96601bf957401d4a96601e3c37601d3c18201cfb68101d3c18201d4a96601e3c37604e6d57302d4a96602e6d57302d4a96610e6d57301845750012517140192786702c4a47d04bf957401ba7e6f01c4a47d02bf957404c4a47d019278670238292501251714014b3a34017a7f7203dbd5ba01d7cbb704d2cbae01dbd5ba02e6e7d801dddac801d8d7c802d7cbb701d2c5ac01c4c1a901d8d7c801e7eae102e6e7d804e4e4d81ee6d57301e3c37611e6d57301d4a966012517140192786702c4a47d02bf957401ba7e6f019278670284575003bf957403c4a47d019278670225171401382925014b3a340192937a04dbd5ba03d2cbae01d7cbb701dddac802e6e7d802dddac801dbd5ba01d7cbb701d2c5ac01c4c1a901dddac801e7eae103e6e7d803e4e4d801e3c37605e6d57303e3c37608e6d57301e3c37601e6d57301d4a96601e6d57302e3c37604e6d57301e3c37602d4a96601e6d57301e3c37611e6d573013829250184575001bf957401c4a47d01bf957401cfb68101bf957402ba7e6f01bf957406c4a47d018457500225171401382925014b3a340192937a01e4e0b803dbd5ba02d2cbae02d7cbb701dddac801e6e7d801e4e4d802dddac801dbd5ba01d7cbb701d2c5ac01c4c1a901d8d7c801e6e7d801e4e4d801e6e7d804e4e4d801d4a96605e6d57301e3c37608d4a96604e6d57303d4a96603e6d57301e3c37609d4a96601e6d57302e3c37605e6d57302e3c37604e6d57301845750015d524a01bf957402c4a47d01cfb68101c4a47d03ba7e6f01c4a47d02bf957403c4a47d014b3a340225171401382925014b3a34015d524a01d2c5ac01e4e0b802dbd5ba02d2cbae02d7cbb701dddac802e6e7d801e4e4d801dddac801dbd5ba01d2cbae01d2c5ac01c7c6a701d3d1ba03e6e7d804e4e4d801d4a96607e6d5730ad4a96601e6d57313d4a96601e3c3760ae6d57301d4a96601742e3301ba7e6f01c4a47d01bf957401ba7e6f01bf957401c4a47d01be586101b249510292786701ba7e6f02bf9574019278670325171401382925014b3a3401382925016d6a6003dbd5ba01d7cbb701d2cbae01d7cbb701dbd5ba01dddac803e6e7d801dddac801dbd5ba01d2cbae01d2c5ac01c7c6a701d3d1ba03e6e7d804e4e4d801ba7e6f03e3c37605e6d5731ed4a96601e3c37601d4a96601e6d57302d4a96601e3c37605e6d5730292786704ba7e6f02bf957401b2495101ba7e6f01bf957402ba7e6f01bf9574015d524a01251714013829250125171403382925014b3a340192937a01e4e0b801dbd5ba01d7cbb701d2cbae01d7cbb701dbd5ba01dddac801e6e7d803dddac801dbd5ba01d2cbae01d2c5ac01c7c6a701d0cbb801e6e7d801e4e4d801e6e7d804e4e4d80192937a01d3c18202cfb68101c4a47d03d4a96601aba88101cfb6811bd4a96602e6d57306d4a96605e6d57301e3c37601d4a96601bf95740192786701ba7e6f01bf95740192786701c4a47d02ba7e6f04927867015d524a032517140238292501251714014b3a34015d524a01bfbea201dbd5ba02d2cbae01dbd5ba01d7cbb701edeac001e6e7d802dbd5ba01dddac801d7cbb702d2c5ac01c4c1a901cecab705e6e7d802e4e4d80193a86102b0c08f01d3c18203b0c08f01aba88101b0b39302aba8810193a86101d4a96601c4a47d1dd4a96608e6d57302e3c37602ba7e6f01bf957401ba7e6f01c4a47d01ba7e6f01c4a47d01ba7e6f03927867015d524a03251714023829250125171401382925014b3a340192937a01e4e0b802d2cbae02dbd5ba01edeac001e4e0b801d7cbb702dbd5ba01d2cbae02d2c5ac01bfbea201d2c5ac05e6e7d802e4e4d80174756b0191a99f01aba88107b0c08f0393a86102aba8810193a86119d4a96601e6d57301d4a9660ae6d57301bf957401ba7e6f01bf957401ba7e6f01c4a47d01ba7e6f02bf957403845750014b3a340525171402382925014b3a340192786701d2c5ac02d7cbb701e4e0b801dbd5ba02e4e0b801d2c5ac03d7cbb702d2c5ac01bfbea201d2c5ac01e4e4d804e6e7d802e4e4d8016d6a60017d8c790191a99f01b0c08f0193a86102b0c08f017d8c7903b0c08f0293a86101aba8810293a86102aba88118d4a96601e3c37601d4a96609e6d57301c4a47d0192786701bf957401ba7e6f03bf957401ba7e6f038457500625171402382925015d524a0192786701b8b69c01d2cbae01d7cbb701dbd5ba01d2cbae01edeac001e4e0b802d2c5ac01d2cbae01dbd5ba02d2c5ac01bfbea201d2c5ac02e4e4d803e6e7d802e4e4d8017a7f7201b0c08f0191a99f02b0c08f01aba8810192937a017d8c790193a86101b0c08f0393a86101b0c08f0893a86105d4a96601ba7e6f02d4a96601be58610bd4a96601e6d57302d4a96608e6d57301bf957401ba7e6f01bf957401ba7e6f01bf957402c4a47d01ba7e6f02845750014b3a340625171401382925014b3a34015d524a0184575001c4a47d01d2c5ac01d2cbae01dbd5ba01d2cbae01e4e0b801dbd5ba01d2c5ac01d3c18201d2c5ac01d7cbb702d2c5ac01bfbea201c4c1a903e4e4d801e6e7d803e4e4d80174756b03b0c08f0293a861027d8c791093a86101d4a9660193a86101d4a96601ba7e6f02d4a96601ba7e6f06d4a96601e3c37603d4a9660193a86103d4a96603e6d57301edeac001e4e0b803e6d57301bf957403ba7e6f02bf957401c4a47d01bf957402845750014b3a340725171401382925015d524a0192786701d7cbb703e4e0b801d2cbae01e4e0b801d7cbb701d2c5ac01d3c18201d2c5ac01d2cbae02d2c5ac02c4c1a907e4e4d80174756b017d8c7902b0c08f0293a861017d8c791493a86102ba7e6f06d4a96601cfb68101d4a96601bf957401c4a47d0293a86102aba88101c4a47d01aba88101c7c6a705edeac001d2cbae01c4a47d06bf957401c4a47d01bf957402845750014b3a3402251714013829250425171401382925015d524a0192786701e4e0b804edeac001e4e0b801d2c5ac02d3c18201d2c5ac01d2cbae02d2c5ac01c4c1a901bfbea201dddac801e6e7d805e4e4d8037d8c790c93a861017d8c79019278671293a86102d4a9660293a86101b0c08f01d8d7c801c6c9bf01b8b69c01b0c08f01bfbea201edeac001eef0e701edeac001d3c18201cfb68101ba7e6f03c4a47d02bf957401c4a47d03bf957401c4a47d0192786701845750014b3a3401251714033829250125171402382925014b3a34015d524a0192786702e4e0b803edeac001e4e0b801d2c5ac02d3c18204d2c5ac02bfbea201dddac801e6e7d805e4e4d80192937a0191a99f01b0c08f0193a86101aba8811c93a86101aba88101c4a47d01bfbea201cfb68101bfbea201d2c5ac01d2d4cb01bbc8c701b0b39301b0c08f02c7c6a701ccd1b201e4e0b801c4a47d02be58610292363d01bf957402c4a47d05bf957401bfbea201ba7e6f01927867015d524a06382925024b3a34015d524a0192937a01d2c5ac01d7cbb704dbd5ba01d2c5ac03cfb68103d2c5ac02bfbea201d8d7c806e4e4d80191a99f0192937a03b0c08f0193a86101aba8810a93a861029278670593a86101aba8810393a861027d8c7901aba881017d8c790293a86101ba7e6f0192937a01ba7e6f01927867017d8c79017a7f720174756b0292937a0174756b02ba7e6f03be586101b249510192363d0170252b01742e3301ba7e6f04c4a47d01bf957401c4a47d01bfbea201bf9574019278670184575001382925012517140138292502251714024b3a3401382925014b3a3401aba88102d2c5ac04d7cbb701d2c5ac03cfb68103d2c5ac01c4c1a901bfbea201d8d7c806e4e4d801b8b69c017d8c7902b0c08f01aba8810c93a8610392937a0174756b016d6a60017a7f72017d8c790192937a026d6a600b5d524a036d6a600174756b0192786706be586102b24951018032380170252b0194424806c4a47d01b8b69c02bf95740192786701382925012517140238292501251714033829250184575001c4a47d04d2c5ac03d7cbb701d3c18203cfb68103d2c5ac01bfbea201dbd5ba06e4e4d801c4c1a9017d8c7901b0c08f01b8b69c0291a99f0193a861017d8c790191a99f0193a861059278670192937a017a7f720174756b026d6a60055d524a046d6a60049278670392937a04aba88101b0b39301c4a47d05be586103b2495101944248018032380170252b0180323801bf957405c4a47d01b8b69c02c4a47d01ba7e6f014b3a34033829250125171401382925014b3a34018457500192786701cfb68105d2c5ac02d7cbb701d2c5ac03cfb68101bfbea201d2c5ac01c4c1a901bfbea201d3d1ba04e4e4d801e6e7d801e4e4d801c6c9bf016d6a60027a7f720174756b046d6a60025d524a046d6a600374756b049278670792937a04aba88105b0b39303b8b69c06be586103b249510194424803742e3301bf957402c4a47d02cfb68104c4a47d01bf957401742e33054b3a340184575001ba7e6f01bf957409d2c5ac03cfb68102d2c5ac01c4c1a901bfbea201d3d1ba06e6e7d801e6e7d80192937a016d6a600274756b017a7f72039278670f92937a06aba88102b0b39302b8b69c02bfbea201c4c1a901c6c4b301c4c1a901c6c4b301bf957405be586104b249510192363d01742e330180323801742e3301ba7e6f04cfb68101b8b69c01ba7e6f0184575002ba7e6f015d524a01845750025d524a014b3a34015d524a0192786701bf957401c4a47d01d7cbb708d2c5ac01cfb68102c4a47d01bfbea202c4c1a901bfbea201d0cbb801e7eae105e6e7d801eef0e701c4c1a90d92937a06aba88104b0b39306b8b69c02bfbea201c4c1a902c6c4b302cbc7b401c6c4b301c4c1a903be586101b2495102be586104b249510192363d0380323801cfb68101d2c5ac02cfb68101c4a47d01b8b69c018457500166262b0184575002621f2301742e3301845750014b3a34015d524a016d6a600184575001c4a47d01cfb68101d7cbb701d2c5ac01cfb68101c4a47d05d2c5ac01cfb68102c4a47d01b8b69c01bfbea201c4c1a901bfbea201d0cbb801e7eae101e6e7d801e7eae102e6e7d801e4e4d801eef0e701c6c4b309aba88105b0b3930fb8b69c02bfbea203c4c1a901c6c4b301c4c1a901c6c4b301c4a47d01be586101b2495101be586102b2495101be586104b249510192363d018032380170252b01ba7e6f03d2c5ac01bfbea202c4a47d01803238018457500166262b015a181c0249141701382925014b3a34026d6a600184575001bf957401cfb68102d3c18201c4a47d01ba7e6f01cfb68104d2c5ac01cfb68102c4a47d01cfb68101bfbea201d2c5ac01bfbea201cecab701e7eae103e6e7d801e4e4d801e6e7d801eef0e701d3d1ba0cb0b39305b8b69c01b0b39302b8b69c01b0b39308b8b69c02bfbea203c4c1a901c6c4b301c4c1a901c6c4b301ba7e6f01be586102b2495101be586102b249510192363d0294424801b249510194424801742e330192786701d2c5ac02d7cbb701d2c5ac01cfb68101b8b69c01927867015d524a018032380170252b01621f23015a181c01621f2301382925014b3a34026d6a60015d524a018457500194424801b2495102be586101b2495101ba7e6f01cfb68103d2c5ac01cfb68102c4a47d01cfb68101bfbea201d2c5ac01bfbea201d2c5ac01e6e7d801e7eae101e6e7d801e4e4d801e6e7d801e7eae101eef0e701d8d7c801b0b39302b8b69c09b0b39305b8b69c03b0b39309b8b69c02bfbea202c4c1a903c6c4b301cbc7b401ba7e6f02b249510192363d01be586102b24951019442480292363d03b2495101c4a47d01bfbea204cfb68101bf9574014b3a340266262b0180323801742e33015a181c01621f23014b3a34015d524a016d6a60025d524a018457500192363d019442480192363d0594424801b2495101be586101ba7e6f01bf957401c4a47d01b8b69c01c4c1a901d2c5ac01bfbea201d2c5ac01e7eae105e6e7d801eef0e701dddac801b0b39302b8b69c09b0b39305b8b69c01b0b39305b8b69c06bfbea201c4c1a901c6c4b301c7c6a701cbc7b401cccab701cbc7b401cccab701d2c5ac01be58610394424802b249510192363d019442480292363d0194424801b249510194424801ba7e6f01cfb68102d2c5ac01c4a47d01cfb68101845750014b3a34015d524a015a181c01742e330180323801742e33024b3a34015d524a026d6a6001845750019278670184575005b249510494424801be586101bf957401c4a47d01b8b69c01c4c1a903d2c5ac06e6e7d801eef0e701e4e4d801b0b39301b8b69c07b0b3930ab8b69c07bfbea201c4c1a902bfbea202c4c1a902c6c4b301cbc7b401c6c4b301cccab701bfbea201be586101b249510392363d01b249510492363d0194424801b249510192363d0194424801ba7e6f01b0b39302b8b69c01ba7e6f0170252b0166262b01742e33015a181c01621f2302742e3301621f23014b3a34015d524a016d6a600174756b015d524a0284575003be586101b2495102be586103b2495101be586101ba7e6f01c4a47d01b8b69c01c4c1a901d2c5ac01c4c1a901d2c5ac05e6e7d801e4e4d801eef0e701e4e4d80bb8b69c02bfbea201b8b69c0fbfbea206c4c1a901c6c4b301b8b69c01be586102b249510292363d01b249510192363d028032380192363d01b24951019442480392363d019278670192937a01c4a47d0192786701621f2301742e330170252b01621f23015a181c0166262b0170252b024b3a34025d524a0174756b016d6a60015d524a0184575001b2495105be586103b2495102be586101c4a47d02bfbea201d2c5ac01c7c6a701d2c5ac06e6e7d801eef0e701e6e7d805bfbea206b8b69c02bfbea204b8b69c0ebfbea201c4c1a903c6c4b301d3d1ba01c4c1a902be586102b249510192363d019442480192363d018032380192363d02b249510292363d019442480292363d0184575001aba881018457500170252b0166262b028032380166262b01621f230166262b024b3a34025d524a016d6a600174756b025d524a0184575003be586106b2495101be586101bf957402bfbea201d2c5ac02c4c1a901e4e4d805e6e7d801eef0e701e7eae101c4c1a902bfbea211b8b69c03bfbea201c4c1a902c7c6a701cbc7b401ccd1b201d0cbb801d3d1ba01dbd5ba01d8d7c803dddac801e4e4d801d8d7c805b249510192363d018032380170252b0192363d01b249510392363d029442480192363d01845750017a7f72018457500180323801742e330170252b028032380170252b01742e330166262b024b3a34025d524a016d6a6001845750015d524a0284575008b2495101be586101bf957402bfbea202d2c5ac01c4c1a901e4e4d801e7eae102e6e7d801e7eae101e6e7d801eef0e701e7eae101bfbea20cb8b69c02bfbea201c4c1a901c6c4b301cbc7b401cecab701d0cbb801d3d1ba03dbd5ba01d8d7c80bdddac801d3d1ba01944248018032380194424802b249510192363d018032380192363d0170252b0292363d025a181c0180323801b249510192363d0192937a017a7f72029278670180323801621f230170252b0380323801742e330166262b014b3a34035d524a016d6a6001845750015d524a0184575008b2495101be586101ba7e6f01cfb68101c4c1a902d2c5ac01c4c1a901e4e4d802e6e7d803e7eae102eef0e701d3d1ba01cbc7b402cccab702d0cbb803d3d1ba02dbd5ba01d8d7c80bdddac802dbd5ba01dddac801dbd5ba01d8d7c808dddac801d3d1ba019442480192363d018032380192363d01b249510194424801b2495101be58610192363d01742e330194424801803238015a181c01621f230294424803845750028032380270252b018032380192363d0194424801742e3301621f23024b3a34035d524a0384575002b2495103be586103b2495101be586101ba7e6f01cfb68101c4c1a902d2c5ac01bfbea201dddac801e7eae101e6e7d803e7eae105eef0e701e7eae102e6e7d803e4e4d804dddac801d8d7c803dddac803d8d7c807dbd5ba02d8d7c806dddac801e4e4d801c4c1a901be586102b24951019442480192363d018032380192363d0194424801b24951019442480292363d01621f23015a181c0180323801b249510392363d0170252b0280323801621f2301742e330192363d01944248018032380170252b0166262b014b3a34025d524a014b3a34025d524a0284575002b2495102be586103b2495102be586101c4a47d01c4c1a902d2c5ac01c4c1a901dddac801e7eae101e6e7d803e7eae104eef0e701e7eae101e6e7d803e4e4d804dddac804d8d7c802dddac805d8d7c803dbd5ba01d8d7c801dbd5ba03d8d7c801dddac804d8d7c801dddac801ba7e6f019442480180323801742e330292363d0170252b02621f230170252b0292363d019442480170252b015a181c0170252b02b249510192363d019442480192363d018032380192363d0270252b0380323801742e3301621f23024b3a34025d524a024b3a34015d524a0284575001b2495103be586102b2495102be586101c4a47d03d2c5ac01c4c1a901d8d7c801e7eae104e6e7d804eef0e701e7eae102e4e4d805dddac80bd8d7c801d3d1ba05dbd5ba02d8d7c801dbd5ba04d8d7c801dddac801d7cbb701b249510166262b018032380192363d02b249510192363d019442480180323802621f23018032380194424801742e33015a181c01621f230194424801b249510392363d0380323801621f230280323801742e330170252b01621f23015a181c034b3a34015d524a014b3a34015d524a018457500394424802be586103b2495101be586101ba7e6f04d2c5ac01d8d7c801e7eae101e6e7d801e7eae101e6e7d801e7eae104eef0e701e7eae102e4e4d804dddac802d8d7c801dbd5ba04d8d7c804dbd5ba03d3d1ba01dbd5ba01d3d1ba02dbd5ba02d3d1ba02dbd5ba03d3d1ba01dddac801bfbea201742e3304b24951019442480392363d018032380170252b01742e330194424801803238025a181c0192363d01b249510492363d01742e330192363d0270252b028032380170252b0166262b015a181c01491417014b3a3401382925035d524a018457500394424801b2495101be586103b2495101be586101ba7e6f04d2c5ac01dddac805e7eae104eef0e701e7eae101e4e4d803dddac804d8d7c802d3d1ba01dbd5ba02d8d7c812d3d1ba01dddac801b0b3930194424804b2495101944248048032380270252b0292363d025a181c01803238029442480192363d058032380170252b01621f230170252b02621f23015a181c01491417024b3a3401382925014b3a34015d524a028457500394424802be58610194424802b2495101be586101cfb68101d2cbae02d2c5ac01d8d7c805e7eae104eef0e701e7eae101e4e4d803dddac803d8d7c801dbd5ba01d3d1ba03dbd5ba11d3d1ba01d0cbb801d3d1ba01d7cbb701ba7e6f0192363d039442480192363d02b249510292363d018032380270252b018032380192363d025a181c018032380192363d019442480292363d0180323802742e3301621f2301491417015a181c03621f23025a181c01491417015d524a014b3a3401382925014b3a34015d524a018457500192363d019442480192363d01b2495101be58610194424802b2495101be586101bf957401d7cbb702d2c5ac01dbd5ba05e7eae104eef0e701e6e7d801e4e4d802dddac803d8d7c80ad3d1ba01d0cbb802d3d1ba01d0cbb802d3d1ba02d0cbb805d3d1ba01d0cbb801d8d7c801ba7e6f02803238029442480392363d03b24951019442480192363d01742e33018032380192363d01621f23015a181c018032380492363d0180323801621f230149141701742e33015a181c01491417025a181c01621f23025a181c0149141701621f23015d524a014b3a3401382925014b3a34015d524a01742e33028032380194424801be586101b249510194424801b2495102be586101d2c5ac01d7cbb701d2c5ac01d7cbb705e7eae102eef0e701e7eae101eef0e701e6e7d801e4e4d802dddac802d8d7c808d3d1ba05d0cbb801cecab702cccab702cecab701d0cbb807d3d1ba019278670192363d0194424801742e330492363d018032380194424803b249510192363d028032380170252b015a181c018032380392363d0180323801621f2302491417015a181c01742e33015a181c01491417045a181c02621f2301742e33015d524a014b3a3401382925015d524a01742e330180323802742e330194424801b249510194424802b2495101be586101c4a47d01d7cbb701d2c5ac01d7cbb705e7eae104e7eae101e6e7d801e4e4d802dddac801d8d7c807d3d1ba03d0cbb804cecab705cccab702d0cbb805d3d1ba01cecab7018457500294424802742e330392363d01742e330270252b01742e330280323801742e33018032380170252b015a181c01742e33018032380192363d01803238015a181c02491417015a181c014914170270252b015a181c01491417035a181c01621f2301742e330266262b015d524a024b3a34015d524a01742e330266262b01621f2301b249510294424801b2495101be586101ba7e6f01d2c5ac02d7cbb705e7eae103e7eae101e6e7d801e4e4d802dddac802d8d7c803d3d1ba02d0cbb802d3d1ba01d0cbb803cecab703cccab701cecab701cccab704cecab702d0cbb804d3d1ba01d0cbb8018457500292363d01742e330170252b01742e33018032380292363d01742e330170252b03621f230170252b01742e330170252b01621f230170252b01742e3301803238015a181c03491417035a181c01742e330166262b015a181c01491417015a181c01621f23015a181c0166262b01742e3301621f230166262b045d524a0266262b014914170494424802be586101c4a47d02d7cbb705e7eae104e6e7d801e4e4d801dddac802d8d7c801d2d4cb03d3d1ba02d0cbb801d7cbb704d0cbb804cccab702cecab703cccab701cecab706d3d1ba01d8d7c8018457500280323802742e3301621f230170252b018032380192363d039442480180323801742e330270252b02621f230270252b015a181c03491417025a181c01621f23015a181c01621f2301742e3301621f23015a181c01491417025a181c01621f2301742e3302621f230266262b01742e330266262b015a181c014914170194424801b249510294424801b2495101be586101ba7e6f02d7cbb701e6e7d803e7eae101eef0e704e6e7d801e4e4d802dddac801d8d7c801d2d4cb02d3d1ba02d0cbb801d7cbb703d0cbb802cecab701cccab701cbc7b401cccab703cecab703cccab701cecab706d3d1ba01dddac80192786701742e330180323802742e3302621f230266262b0170252b03621f23015a181c03491417025a181c04491417035a181c02621f23015a181c0170252b01742e3301621f23015a181c01491417015a181c01621f2301742e330170252b02621f23025a181c02621f23024914170194424801b249510394424802be586101d2c5ac01dbd5ba01e6e7d804e7eae101e7eae103e6e7d801e4e4d801dddac802d8d7c802d3d1ba01cecab701cccab705d0cbb801cecab703cbc7b402cccab701cbc7b403cccab702cecab703d0cbb801cecab702d0cbb801dddac801ba7e6f01742e330180323802742e330166262b01621f23015a181c01621f23025a181c024914170325171405491417035a181c02621f23015a181c03621f2301742e330170252b01621f23015a181c01491417015a181c0166262b01742e330166262b055a181c024914170180323801b249510394424802be586101bf957401dbd5ba01e6e7d804e7eae103e6e7d802e4e4d801dddac801d8d7c801d2d4cb01d3d1ba01d0cbb801cccab701cecab704d0cbb801cecab708cbc7b403cccab701cecab703d0cbb801cecab702d0cbb801dddac801b8b69c01742e330180323802742e330166262b01621f23025a181c03621f23014914170325171404491417015a181c05621f23015a181c01621f230166262b01621f230166262b0180323802621f23015a181c01491417015a181c02742e33045a181c034914170180323801be58610394424801b2495102be586101d2c5ac01e6e7d804e7eae102e6e7d803e4e4d802d8d7c801d3d1ba01d0cbb801cecab701cbc7b405cecab707cbc7b403cccab701cecab701d0cbb801cccab701cecab701d0cbb802cecab702d0cbb802d7cbb70184575003742e330166262b02621f23015a181c01491417015a181c01621f23014914170125171406491417015a181c01621f230170252b05621f230266262b01621f2302742e3302621f23015a181c01491417015a181c0180323801621f2301491417015a181c044914170180323801be586101b249510294424801b2495102be586101c4a47d01e6e7d803e7eae101eef0e701e4e4d801e6e7d802e4e4d801dddac802d8d7c801d3d1ba01d0cbb801cccab701cbc7b401cecab701d0cbb802cecab708cbc7b401cccab704cecab704cccab702cecab701d7cbb701cbc7b401dbd5ba01b8b69c018032380566262b01621f23014914170425171405491417025a181c01621f230270252b05621f230170252b02621f230180323801742e3301621f23015a181c024914170166262b01742e3304491417012517140149141701742e3302b24951019442480192363d0194424802be586101ba7e6f01dddac803e7eae101eef0e704e4e4d801dddac801d8d7c801d2d4cb01d0cbb802cccab705cecab70acbc7b401cecab701d0cbb801cecab701d0cbb801cecab704cbc7b403d7cbb701d2c5ac01be586101742e330166262b01742e330366262b014914170225171403491417035a181c01491417015a181c01621f230166262b0270252b06621f230170252b01621f230170252b018032380170252b025a181c0249141701742e330166262b0549141701742e3302b2495101944248018032380194424803be586101d2c5ac01eef0e703e7eae104e4e4d801dddac801d8d7c801d2d4cb01d0cbb803cccab703cecab70ccbc7b401cecab701cccab706cbc7b402d7cbb701d8d7c801be586102b24951019278670180323801742e330166262b01491417012517140138292502621f23025a181c02621f23035a181c01621f230166262b0170252b01742e330170252b0266262b03621f230270252b01621f230170252b018032380166262b025a181c01491417015a181c018032380166262b0449141701742e3301b2495101be5861019442480280323803be586101bf957401eef0e703e7eae104e4e4d801dddac801d8d7c801d2d4cb01d0cbb803cccab702d0cbb801cecab704cbc7b401c6c4b307cbc7b403cccab703cbc7b401cccab701d0cbb801cbc7b401cecab701d8d7c801bf95740192363d01ba7e6f01cecab701bfbea201c4c1a901b8b69c0174756b0192937a01aba8810366262b015a181c01621f230166262b02621f23015a181c01621f230166262b0170252b02742e330270252b02621f230166262b0370252b01621f2301742e330180323801621f23025a181c0149141701621f230180323802491417012517140149141701742e3301b2495101be586101b24951019442480180323801b2495103be586101dddac801eef0e702e7eae104e4e4d801dddac801d8d7c801d3d1ba01d0cbb801cccab703cbc7b401cecab70ecbc7b401cecab701cccab701cecab701cbc7b402cccab701cecab701d0cbb801d7cbb702dbd5ba01b8b69c01c6c4b301d0cbb801c7c6a701dddac801eef0e702edeac001e4e4d801742e330266262b02621f230266262b03621f230166262b0170252b03742e330270252b0266262b01621f230470252b018032380192363d01621f23015a181c024914170166262b01742e33024914170125171401742e330194424801be586101b2495101944248018032380194424803be586101d2c5ac01eef0e702e7eae104e4e4d801dddac801d8d7c801d3d1ba01d0cbb802cccab702cecab702cbc7b401cecab70ccbc7b401cccab701cecab702cbc7b401cccab702cecab702d0cbb801d7cbb701d3d1ba01cbc7b401c4c1a901dbd5ba01bfbea201c7c6a701dbd5ba01d2cbae01eef0e701e7eae1018032380266262b01621f230566262b01621f230166262b0170252b03742e330570252b0166262b0470252b0192363d0180323801621f23015a181c0249141701742e3301621f23022517140166262b0194424803b2495101742e330194424803be586101ba7e6f01e7eae101eef0e701e7eae104e4e4d801dddac801d8d7c801d2d4cb01d3d1ba03cecab702cccab707cbc7b401c6c4b301cbc7b404c6c4b305cbc7b404cecab703d0cbb801c4c1a901bfbea201d3d1ba02bfbea202d3d1ba01eef0e701dddac8015d524a0166262b01742e330666262b01621f230166262b0270252b03742e330270252b01742e330170252b0166262b0170252b01742e330270252b01742e33019442480180323801621f23015a181c01491417015a181c01742e33014914170125171401621f230194424803b24951018032380194424804be586101dbd5ba01eef0e701e7eae104e4e4d801dddac801d8d7c801d2d4cb01d3d1ba02d0cbb802cccab701cecab705cbc7b408c6c4b305cbc7b403cecab701d0cbb801d3d1ba01cecab701cbc7b404c4c1a901b8b69c01ccd1b201c7c6a701d2cbae01e4e0b8018457500166262b01742e330366262b0170252b0266262b02621f230270252b01742e330180323802742e330170252b02742e330670252b01803238019442480180323801621f23015a181c0149141701621f230166262b01251714014914170194424801b249510194424801b249510280323804be586101c4a47d01eef0e701e7eae103e4e4d802dddac802d8d7c801d3d1ba01d0cbb801cccab704cbc7b401c6c4b302cbc7b404c6c4b301c4c1a904c6c4b302cbc7b402c6c4b302cbc7b401cecab702d0cbb802cccab701bfbea201c4c1a901bfbea201b0b39302b8b69c01c4c1a901bfbea201c7c6a701e7eae1018457500166262b01742e330666262b02621f230270252b01742e330380323804742e330670252b01803238019442480180323801621f23015a181c0149141701621f23024914170180323801b249510194424801b24951019442480180323804be586101ba7e6f01e6e7d801eef0e704e4e4d801dddac801d8d7c801d2d4cb01d0cbb801cccab715c6c4b302cbc7b403cecab701cccab701c6c4b302b8b69c01b0b39303b8b69c01c4c1a901b8b69c01bfbea201dddac8019278670166262b01742e330366262b01742e330366262b01621f230166262b0170252b01742e330480323804742e330470252b0166262b0170252b01803238019442480180323801621f230249141701621f230149141701742e330494424801742e3305be586101d7cbb701eef0e704e4e4d801dddac802d8d7c802d0cbb801cccab701cbc7b409c6c4b301c4c1a909c6c4b305cbc7b401cecab701c4c1a901b8b69c01bfbea201b8b69c01c4c1a905bfbea201c6c9bf018457500166262b01742e330766262b02621f230270252b0480323802742e330280323801742e330570252b01742e33018032380194424801742e3301621f23034914170166262b0494424801742e3301b2495103be586101ba7e6f01e4e4d801eef0e703e4e4d802dddac802d8d7c801d3d1ba01d0cbb801cccab702cbc7b408c6c4b302c4c1a908c6c4b304cbc7b401cecab701cccab701bfbea201b8b69c01bfbea201c4c1a901c6c4b303bfbea201b8b69c01b0b39301cccab7019278670166262b01742e330366262b0170252b0166262b0270252b0166262b01621f230270252b01742e330580323801742e330280323801742e330570252b01742e330192363d0194424801742e3301621f2302491417015a181c038032380194424801742e3301b2495104be586101dddac801eef0e702e4e4d803dddac802d8d7c801d3d1ba01d0cbb801cccab702cbc7b403c6c4b301c4c1a910c6c4b302cbc7b402cecab702b8b69c01bfbea201c4c1a902bfbea201b8b69c01bfbea201b8b69c01b0b39301cccab7019278670166262b01742e330366262b0470252b0266262b0270252b01742e330980323801742e330570252b018032380294424801742e3301621f23024914170166262b02742e330180323801742e330194424801be586101b24951018457500194424801d2c5ac01eef0e7"

menu.CanvasSize = UDim2.fromOffset(0, 596)
gioiHan.MaxSize = Vector2.new(220, 596)

local tam = Instance.new("Part")
tam.Name = "AnhTrenTroi"
tam.Size = Vector3.new(300, 300, 1)
tam.Transparency = 1
tam.Anchored = true
tam.CanCollide = false
tam.CanQuery = false
tam.CanTouch = false
tam.CastShadow = false

local mat = Instance.new("SurfaceGui")
mat.Face = Enum.NormalId.Back
mat.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
mat.CanvasSize = Vector2.new(960, 960)
mat.LightInfluence = 0
mat.MaxDistance = 5000
mat.Parent = tam

local x, y = 0, 0
for n, r, g, b in string.gmatch(DU_LIEU, "(%x%x)(%x%x)(%x%x)(%x%x)") do
	local dai = tonumber(n, 16)
	local o = Instance.new("Frame")
	o.BorderSizePixel = 0
	o.Position = UDim2.fromOffset(x * 10, y * 10)
	o.Size = UDim2.fromOffset(dai * 10, 10)
	o.BackgroundColor3 = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
	o.Parent = mat
	x += dai
	if x >= 96 then
		x = 0
		y += 1
	end
end
tam.Parent = workspace

RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	if camera then
		tam.Position = camera.CFrame.Position + Vector3.new(0, 160, -400)
	end
end)

local nutAnh = nut(menu, "Ảnh trên trời: BẬT", 10, 556, 198, 30)
nutAnh.Activated:Connect(function()
	mat.Enabled = not mat.Enabled
	nutAnh.Text = mat.Enabled and "Ảnh trên trời: BẬT" or "Ảnh trên trời: TẮT"
end)


-- ===== HIỆN FPS (góc trên bên phải) =====
local nhanFPS = Instance.new("TextLabel")
nhanFPS.AnchorPoint = Vector2.new(1, 0)
nhanFPS.Position = UDim2.new(1, -10, 0, 60)
nhanFPS.Size = UDim2.fromOffset(90, 28)
nhanFPS.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
nhanFPS.BackgroundTransparency = 0.35
nhanFPS.Font = Enum.Font.GothamBold
nhanFPS.TextSize = 16
nhanFPS.TextColor3 = Color3.new(1, 1, 1)
nhanFPS.Text = "FPS: ..."
nhanFPS.Parent = guiMenu
Instance.new("UICorner", nhanFPS)

local soKhung, moc = 0, os.clock()

RunService.RenderStepped:Connect(function()
	soKhung += 1
	local troi = os.clock() - moc
	if troi < 0.5 then return end

	local fps = math.floor(soKhung / troi + 0.5)
	soKhung, moc = 0, os.clock()
	nhanFPS.Text = "FPS: " .. fps

	if fps >= 50 then
		nhanFPS.TextColor3 = Color3.fromRGB(80, 255, 100)  -- xanh: cao
	elseif fps >= 30 then
		nhanFPS.TextColor3 = Color3.fromRGB(255, 220, 50)  -- vàng: giữ giữ
	else
		nhanFPS.TextColor3 = Color3.fromRGB(255, 70, 70)   -- đỏ: thấp
	end
end)


-- ===== SIÊU FIX LAG (tắt lại được) =====
menu.CanvasSize = UDim2.fromOffset(0, 632)
gioiHan.MaxSize = Vector2.new(220, 632)

local fixLag = false
local luu = {}      -- nhớ giá trị cũ để khôi phục
local ketNoi

local function dat(obj, thuocTinh, giaTri)
	pcall(function()
		table.insert(luu, { obj, thuocTinh, obj[thuocTinh] })
		obj[thuocTinh] = giaTri
	end)
end

local function toiUu(v)
	if v == tam then return end
	if v:IsA("BasePart") and not v:IsA("Terrain") then
		dat(v, "Material", Enum.Material.SmoothPlastic)
		dat(v, "Reflectance", 0)
		dat(v, "CastShadow", false)
	elseif v:IsA("Decal") then
		-- giữ mặt nhân vật
		if v.Name ~= "face" then dat(v, "Transparency", 1) end
	elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
		or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles")
		or v:IsA("PostEffect") then
		dat(v, "Enabled", false)
	end
end

local nutLag = nut(menu, "Siêu fix lag: TẮT", 10, 592, 198, 30, Color3.fromRGB(40, 130, 70))

nutLag.Activated:Connect(function()
	fixLag = not fixLag
	nutLag.Text = fixLag and "Siêu fix lag: BẬT" or "Siêu fix lag: TẮT"

	if fixLag then
		dat(Lighting, "GlobalShadows", false)
		dat(workspace.Terrain, "WaterWaveSize", 0)
		dat(workspace.Terrain, "WaterReflectance", 0)
		dat(mat, "Enabled", false)
		for _, v in ipairs(Lighting:GetDescendants()) do toiUu(v) end
		for _, v in ipairs(workspace:GetDescendants()) do toiUu(v) end
		ketNoi = workspace.DescendantAdded:Connect(toiUu)

		-- giảm tuyết
		soLuong = 0.3
		sl.dat(soLuong)
		taoTatCa()
	else
		if ketNoi then ketNoi:Disconnect() end
		for i = #luu, 1, -1 do
			local m = luu[i]
			pcall(function() m[1][m[2]] = m[3] end)
		end
		table.clear(luu)

		soLuong = 1
		sl.dat(soLuong)
		taoTatCa()
	end

	for _, b in ipairs(bongTuyet) do
		b.goc.Visible = dangBat
	end
	nutAnh.Text = mat.Enabled and "Ảnh trên trời: BẬT" or "Ảnh trên trời: TẮT"
end)
