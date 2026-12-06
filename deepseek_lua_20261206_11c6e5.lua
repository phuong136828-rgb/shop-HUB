if not game:IsLoaded() then game.Loaded:Wait() end 
repeat task.wait() until game.Players.LocalPlayer
if getgenv().PKHubUnload then pcall(getgenv().PKHubUnload) end

local Players,RS,UIS,TS,Li=game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("TweenService"),game:GetService("Lighting")
local lp=Players.LocalPlayer
local C,V2,U,F=Color3.fromRGB,Vector2.new,UDim2.new,UDim2.fromOffset
local W,GB,GBL=Color3.new(1,1,1),Enum.Font.GothamBold,Enum.Font.GothamBlack
local function N(c,p,t) local o=Instance.new(c,p) for k,v in pairs(t or {}) do o[k]=v end return o end
local function Rd(o,r) N("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
local conns,acc,alive,listening={}, {},true,false
local function on(sig,fn) local c=sig:Connect(fn) conns[#conns+1]=c return c end

-- ===== CÀI ĐẶT =====
local S={Aim=false,Hold=true,ShowFov=true,Wall=true,Team=false,Head=true,Speed=30,Fov=150,
    Esp=false,EsBox=true,EsSk=true,EsHp=true,EsHl=false,EsName=true,EsInfo=true,Trace=true,TraceTop=false,Fruit=false,
    Pred=20,Sticky=true,Near=false,MouseMode=false,Run=false,RunCF=false,RunSpeed=60,Jump=false,JumpPow=120,Boost=getgenv().Boost~=false,Key=Enum.KeyCode.RightShift}
local unload,runBoost

-- ===== ẢNH NHÚNG: nền (banner) + ảnh đại diện (logo) =====
-- [BẠN HÃY COPY 2 BIẾN B64BG VÀ B64AV TỪ FILE GỐC CỦA BẠN VÀO ĐÂY]
-- Ví dụ:
-- local B64BG=[[ ... ]]
-- local B64AV=[[ ... ]]

local function dec(d)
    local r pcall(function() r=(crypt and (crypt.base64decode or (crypt.base64 and crypt.base64.decode))) or base64_decode or (base64 and base64.decode) if r then r=r(d) end end)
    if type(r)=="string" and #r>1000 then return r end
    local ch,lk,o="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",{},{} for i=1,64 do lk[ch:sub(i,i)]=i-1 end
    d=d:gsub("[^%w%+/]","") for i=1,#d,4 do
        local a,b,c,e=lk[d:sub(i,i)],lk[d:sub(i+1,i+1)],lk[d:sub(i+2,i+2)],lk[d:sub(i+3,i+3)] local v=a*262144+(b or 0)*4096+(c or 0)*64+(e or 0)
        o[#o+1]=string.char(math.floor(v/65536)%256)..(c and string.char(math.floor(v/256)%256) or "")..(e and string.char(v%256) or "")
        if #o%2000==0 then task.wait() end
    end return table.concat(o)
end

local function asset(name,b64)
    local ok,r=pcall(function() local f=name..".jpg" if not(isfile and isfile(f)) then writefile(f,dec(b64)) end return getcustomasset(f) end)
    return ok and r or nil
end
local aBG,aAV=asset("pkshop_bg_v1",B64BG),asset("pkshop_av_v1",B64AV)

-- ===== GUI GỐC =====
local g=N("ScreenGui",nil,{ResetOnSpawn=false,DisplayOrder=999999,IgnoreGuiInset=true,Name="PKShopHub",ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
pcall(function() g.Parent=gethui and gethui() or game.CoreGui end) if not g.Parent then g.Parent=lp.PlayerGui end

local circ=N("Frame",g,{AnchorPoint=V2(.5,.5),BackgroundTransparency=1,Size=F(300,300),Visible=false,ZIndex=2}) Rd(circ,9999)
local cs=N("UIStroke",circ,{Thickness=1.5,Color=W})

local main=N("CanvasGroup",g,{AnchorPoint=V2(.5,0),Size=F(470,360),Position=U(0,255,.5,-180),BackgroundColor3=C(12,12,14),BorderSizePixel=0,Active=true,ZIndex=10,ClipsDescendants=true,GroupTransparency=1,Visible=false}) Rd(main,16)
acc[#acc+1]=N("UIStroke",main,{Thickness=1.8})
local mscale=N("UIScale",main,{Scale=.85})
local bgi=N("ImageLabel",main,{Size=U(1,0,1,0),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Crop,ZIndex=0,ImageTransparency=.05,Image=aBG or ""})

-- Hiệu ứng hiện / ẩn menu
local menuOpen=false
local function show(v)
    menuOpen=v
    if v then
        main.Visible=true
        TS:Create(mscale,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
        TS:Create(main,TweenInfo.new(.35),{GroupTransparency=0}):Play()
    else
        TS:Create(mscale,TweenInfo.new(.22),{Scale=.88}):Play()
        TS:Create(main,TweenInfo.new(.22),{GroupTransparency=1}):Play()
        task.delay(.25,function() if not menuOpen then main.Visible=false end end)
    end
end

local head=N("Frame",main,{Size=U(1,0,0,40),BackgroundColor3=C(8,8,10),BackgroundTransparency=.2,BorderSizePixel=0})
local line=N("Frame",head,{Position=U(0,0,1,-2),Size=U(1,0,0,2),BorderSizePixel=0}) acc[#acc+1]=line
local av=N("ImageLabel",head,{Position=U(0,8,.5,-15),Size=F(30,30),BackgroundColor3=C(20,20,24),Image=aAV or "",ScaleType=Enum.ScaleType.Crop}) Rd(av,15) acc[#acc+1]=N("UIStroke",av,{Thickness=1.5})
local ttl=N("TextLabel",head,{Position=U(0,46,0,0),Size=U(0,200,1,0),BackgroundTransparency=1,Font=GBL,TextSize=16,Text="PK SHOP HUB",TextColor3=W,TextXAlignment=Enum.TextXAlignment.Left}) acc[#acc+1]=ttl
N("TextLabel",head,{Position=U(0,158,0,0),Size=U(0,120,1,0),BackgroundTransparency=1,Font=GB,TextSize=11,Text="Blox Fruits",TextColor3=C(140,140,155),TextXAlignment=Enum.TextXAlignment.Left})

local function HBtn(txt,x,col) local b=N("TextButton",head,{AnchorPoint=V2(1,.5),Position=U(1,x,.5,0),Size=F(24,24),BackgroundColor3=col,Text=txt,TextColor3=W,Font=GB,TextSize=14,AutoButtonColor=false}) Rd(b,12) return b end
local bClose,bMin=HBtn("X",-8,C(150,40,40)),HBtn("-",-38,C(55,48,26))
local side=N("ScrollingFrame",main,{Position=U(0,0,0,40),Size=U(0,112,1,-40),BackgroundColor3=C(8,8,10),BackgroundTransparency=.3,BorderSizePixel=0,ScrollBarThickness=2,CanvasSize=U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y})
N("UIListLayout",side,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder}) 
N("UIPadding",side,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local content=N("Frame",main,{Position=U(0,112,0,40),Size=U(1,-112,1,-40),BackgroundTransparency=1})

local fb=N("ImageButton",g,{Size=F(44,44),Position=U(1,-58,0,58),BackgroundColor3=C(12,12,14),Image=aAV or "",ScaleType=Enum.ScaleType.Crop,AutoButtonColor=false,ZIndex=11}) Rd(fb,22) acc[#acc+1]=N("UIStroke",fb,{Thickness=2})
if not aAV then N("TextLabel",fb,{Size=U(1,0,1,0),BackgroundTransparency=1,Text="PK",Font=GBL,TextSize=14,TextColor3=W}) end
fb.MouseButton1Click:Connect(function() show(not menuOpen) end)

-- Kéo cửa sổ
local drag,ds,dp
on(head.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag,ds,dp=true,i.Position,main.Position i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then drag=false end end) end end)
on(UIS.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-ds main.Position=U(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y) end end)
local collapsed=false
bMin.MouseButton1Click:Connect(function() collapsed=not collapsed side.Visible,content.Visible=not collapsed,not collapsed main.Size=collapsed and F(470,40) or F(470,360) end)
bClose.MouseButton1Click:Connect(function() show(false) end)

-- ===== THÀNH PHẦN MENU =====
local pages,tabs,ord={}, {},0
local function nx() ord+=1 return ord end
local function selectTab(n) for k,p in pairs(pages) do local a=(k==n) p.Visible=a tabs[k].BackgroundColor3=a and C(58,46,16) or C(12,12,14) tabs[k].TextColor3=a and C(255,215,90) or C(160,152,130) end end
local function Tab(n)
    local b=N("TextButton",side,{LayoutOrder=nx(),Size=U(1,0,0,28),BackgroundColor3=C(12,12,14),BackgroundTransparency=.15,BorderSizePixel=0,Text=n,Font=GB,TextSize=13,TextColor3=C(160,152,130),AutoButtonColor=false}) Rd(b,10)
    local p=N("ScrollingFrame",content,{Size=U(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false})
    N("UIListLayout",p,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder}) 
    N("UIPadding",p,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,10),PaddingBottom=UDim.new(0,8)})
    pages[n],tabs[n]=p,b b.MouseButton1Click:Connect(function() selectTab(n) end) return p
end
local function Row(pg,h) local r=N("Frame",pg,{LayoutOrder=nx(),Size=U(1,0,0,h),BackgroundColor3=C(14,14,16),BackgroundTransparency=.2,BorderSizePixel=0}) Rd(r,10) return r end
local function Lb(p,t,x,w) return N("TextLabel",p,{Position=U(0,x,0,0),Size=U(0,w,1,0),BackgroundTransparency=1,Text=t,Font=GB,TextSize=13,TextColor3=W,TextXAlignment=Enum.TextXAlignment.Left}) end
local function Sec(pg,t) N("TextLabel",pg,{LayoutOrder=nx(),Size=U(1,0,0,20),BackgroundTransparency=1,Text=t,Font=GBL,TextSize=12,TextColor3=C(255,200,0),TextXAlignment=Enum.TextXAlignment.Left}) end
local function Toggle(pg,name,key,cb)
    local r=Row(pg,32) Lb(r,name,10,230)
    local sw=N("TextButton",r,{AnchorPoint=V2(1,.5),Position=U(1,-10,.5,0),Size=F(40,20),Text="",AutoButtonColor=false}) Rd(sw,10)
    local kn=N("Frame",sw,{AnchorPoint=V2(.5,.5),Size=F(16,16),BackgroundColor3=W,BorderSizePixel=0}) Rd(kn,8)
    local function ref(anim) local v=S[key] local t=TweenInfo.new(anim and .15 or 0)
        TS:Create(sw,t,{BackgroundColor3=v and C(212,165,40) or C(55,55,62)}):Play() TS:Create(kn,t,{Position=v and U(1,-10,.5,0) or U(0,10,.5,0)}):Play() end
    ref(false)
    sw.MouseButton1Click:Connect(function() S[key]=not S[key] ref(true) if cb then cb(S[key]) end end)
end
local function Slider(pg,name,key,mn,mx,sfx)
    local r=Row(pg,48) local lb=Lb(r,"",10,260) lb.Size=U(0,260,0,26)
    local bar=N("Frame",r,{Position=U(0,10,0,30),Size=U(1,-20,0,10),BackgroundColor3=C(40,40,46),BorderSizePixel=0}) Rd(bar,5)
    local fill=N("Frame",bar,{Size=U((S[key]-mn)/(mx-mn),0,1,0),BackgroundColor3=C(255,200,0),BorderSizePixel=0}) Rd(fill,5)
    local function txt() lb.Text=name..": "..S[key]..(sfx or "") end txt()
    local function set(x) local a=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1) S[key]=math.floor(mn+(mx-mn)*a+.5) fill.Size=U(a,0,1,0) txt() end
    local d=false
    bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=true set(i.Position.X) end end)
    on(UIS.InputChanged,function(i) if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then set(i.Position.X) end end)
    on(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end
local function Button(pg,text,cb,col)
    local b=N("TextButton",pg,{LayoutOrder=nx(),Size=U(1,0,0,32),BackgroundColor3=col or C(48,40,16),Text=text,Font=GB,TextSize=13,TextColor3=W,AutoButtonColor=true}) Rd(b,10)
    b.MouseButton1Click:Connect(function() cb(b) end) return b
end
local function Keybind(pg,name)
    local r=Row(pg,32) Lb(r,name,10,200)
    local b=N("TextButton",r,{AnchorPoint=V2(1,.5),Position=U(1,-10,.5,0),Size=F(120,22),BackgroundColor3=C(48,40,16),Text=S.Key.Name,Font=GB,TextSize=12,TextColor3=W,AutoButtonColor=false}) Rd(b,6)
    b.MouseButton1Click:Connect(function()
        if listening then return end listening=true b.Text="Nhấn một phím..."
        local c c=UIS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Keyboard then S.Key=i.KeyCode b.Text=i.KeyCode.Name listening=false c:Disconnect() end end)
    end)
end

-- ===== NỘI DUNG CÁC TAB =====
local tA,tE,tP,tS=Tab("Aimbot"),Tab("ESP"),Tab("Người chơi"),Tab("Cài đặt")
Sec(tA,"AIMBOT")
Toggle(tA,"Bật Aimbot","Aim") Toggle(tA,"Giữ chuột phải mới nhắm","Hold") Toggle(tA,"Hiện vòng FOV","ShowFov")
Toggle(tA,"Không nhắm xuyên tường","Wall") Toggle(tA,"Bỏ qua đồng đội","Team") Toggle(tA,"Nhắm vào đầu","Head")
Toggle(tA,"Khóa chặt mục tiêu","Sticky") Toggle(tA,"Ưu tiên người gần nhân vật","Near") Toggle(tA,"Nhắm bằng chuột (trúng cả skill)","MouseMode")
Slider(tA,"Tốc độ aimbot","Speed",1,100) Slider(tA,"Dự đoán chuyển động","Pred",0,100,"%") Slider(tA,"Kích thước vòng FOV","Fov",30,500)
Sec(tE,"ESP NGƯỜI CHƠI")
Toggle(tE,"Bật ESP người chơi","Esp") Toggle(tE,"Hộp (box)","EsBox") Toggle(tE,"Skeleton (xương)","EsSk") Toggle(tE,"Thanh máu","EsHp")
Toggle(tE,"Tên + khoảng cách","EsName") Toggle(tE,"Máu + trang bị + vũ khí","EsInfo") Toggle(tE,"Viền sáng xuyên tường","EsHl")
Toggle(tE,"Dây chỉ tới người chơi","Trace")
Button(tE,"Vị trí dây: Dưới màn hình",function(b) S.TraceTop=not S.TraceTop b.Text="Vị trí dây: "..(S.TraceTop and "Trên màn hình" or "Dưới màn hình") end)
Sec(tE,"ESP TRÁI ÁC QUỶ") Toggle(tE,"Bật ESP trái","Fruit")
Sec(tP,"CHẠY NHANH") Toggle(tP,"Bật chạy nhanh","Run") Toggle(tP,"Chạy kiểu CFrame (mạnh hơn)","RunCF") Slider(tP,"Tốc độ chạy","RunSpeed",1,100)
Sec(tP,"NHẢY CAO") Toggle(tP,"Bật nhảy cao","Jump") Slider(tP,"Sức nhảy","JumpPow",50,300)
Sec(tS,"MENU") Keybind(tS,"Phím ẩn/hiện menu")
Sec(tS,"HIỆU NĂNG") Toggle(tS,"Giảm đồ họa (fix lag)","Boost",function(v) if v then runBoost(0) end end)
Button(tS,"Gỡ hub (tắt toàn bộ)",function() unload() end,C(120,36,36))
N("TextLabel",tS,{LayoutOrder=nx(),Size=U(1,0,0,18),BackgroundTransparency=1,Font=GB,TextSize=11,TextColor3=C(140,140,155),Text="PK SHOP | UY TÍN - CHẤT LƯỢNG - NHANH CHÓNG"})
selectTab("Aimbot") task.delay(.2,function() show(true) end)
on(UIS.InputBegan,function(i,gp) if not gp and not listening and i.KeyCode==S.Key then show(not menuOpen) end end)

-- ===== AIMBOT =====
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true
local locked=nil
local function visible(cam,pt,ch)
    local ign,o={lp.Character,ch},cam.CFrame.Position
    for _=1,6 do
        rp.FilterDescendantsInstances=ign
        local r=workspace:Raycast(o,pt.Position-o,rp)
        if not r then return true end
        local h=r.Instance
        if h.CanCollide==false or h.Transparency>.8 then ign[#ign+1]=h else return false end
    end
    return false
end
local function score(cam,p,m,limit)
    if S.Team and p.Team and p.Team==lp.Team then return end
    local ch=p.Character local hm=ch and ch:FindFirstChildOfClass("Humanoid") local pt=ch and ch:FindFirstChild(S.Head and "Head" or "HumanoidRootPart")
    if not(pt and hm and hm.Health>0) then return end
    local sp,vis=cam:WorldToViewportPoint(pt.Position) if not vis then return end
    local d=(V2(sp.X,sp.Y)-m).Magnitude if d>limit then return end
    if S.Wall and not visible(cam,pt,ch) then return end
    local sc=d
    if S.Near then local r=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if r then sc=(pt.Position-r.Position).Magnitude end end
    return sc,pt
end
local function pick(cam,m)
    if S.Sticky and locked and locked.Parent then local sc,pt=score(cam,locked,m,S.Fov*1.25) if sc then return locked,pt end end
    local best,bp,bpt=math.huge,nil,nil
    for _,p in ipairs(Players:GetPlayers()) do if p~=lp then local sc,pt=score(cam,p,m,S.Fov) if sc and sc<best then best,bp,bpt=sc,p,pt end end end
    locked=bp return bp,bpt
end

-- ===== ESP: box + skeleton + máu + vũ khí + dây =====
local PX,FE={}, {}
local function kill(t,k) local e=t[k] if e then if e.hl then e.hl:Destroy() end if e.bb then e.bb:Destroy() end t[k]=nil end end
local function mkLine() return N("Frame",g,{AnchorPoint=V2(.5,.5),BorderSizePixel=0,BackgroundColor3=W,ZIndex=3,Visible=false}) end
local function seg(l,a,b,th) local d=b-a l.Size=F(d.Magnitude,th) l.Position=F((a.X+b.X)/2,(a.Y+b.Y)/2) l.Rotation=math.deg(math.atan2(d.Y,d.X)) l.Visible=true end
local function killP(p) local e=PX[p] if not e then return end
    for _,o in ipairs({e.box,e.hpbg,e.hpf,e.tr,e.hl}) do pcall(function() o:Destroy() end) end
    for _,l in ipairs(e.sk) do pcall(function() l:Destroy() end) end PX[p]=nil end
local function mkP(ch)
    local box=N("Frame",g,{BackgroundTransparency=1,BorderSizePixel=0,Visible=false,ZIndex=3})
    local stroke=N("UIStroke",box,{Thickness=1.5,Color=C(255,70,70)})
    local tl=N("TextLabel",box,{AnchorPoint=V2(.5,1),Position=U(.5,0,0,-3),Size=F(240,16),BackgroundTransparency=1,Font=GB,TextSize=12,TextColor3=W,TextStrokeTransparency=0,TextYAlignment=Enum.TextYAlignment.Bottom})
    local bl=N("TextLabel",box,{AnchorPoint=V2(.5,0),Position=U(.5,0,1,3),Size=F(240,64),BackgroundTransparency=1,Font=GB,TextSize=11,TextColor3=C(255,230,140),TextStrokeTransparency=0,TextYAlignment=Enum.TextYAlignment.Top})
    local sk={} for i=1,14 do sk[i]=mkLine() end
    local tr=mkLine() tr.BackgroundColor3=C(255,70,70)
    return {ch=ch,box=box,stroke=stroke,tl=tl,bl=bl,sk=sk,tr=tr,
        hpbg=N("Frame",g,{BackgroundColor3=C(10,10,10),BorderSizePixel=0,Visible=false,ZIndex=3}),
        hpf=N("Frame",g,{BorderSizePixel=0,Visible=false,ZIndex=4}),
        hl=N("Highlight",ch,{Adornee=ch,FillColor=C(255,60,60),FillTransparency=.6,OutlineColor=W,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,Enabled=false})}
end
local B15={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
local B6={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local function tag(parent,w,h,off,col)
    local bb=N("BillboardGui",parent,{Adornee=parent,AlwaysOnTop=true,Size=F(w,h),StudsOffset=Vector3.new(0,off,0)})
    local tx=N("TextLabel",bb,{Size=U(1,0,1,0),BackgroundTransparency=1,Font=GB,TextSize=12,TextColor3=col,TextStrokeTransparency=0,TextYAlignment=Enum.TextYAlignment.Bottom})
    return bb,tx
end
local function info(p,ch)
    local t={} local d=p:FindFirstChild("Data")
    if d then
        local lv,fr,rc=d:FindFirstChild("Level"),d:FindFirstChild("Fruit"),d:FindFirstChild("Race")
        local s="" if lv then s="Lv "..tostring(lv.Value) end
        if rc and tostring(rc.Value)~="" then s=s..(s~="" and " | " or "")..tostring(rc.Value) end
        if s~="" then t[#t+1]=s end
        if fr and tostring(fr.Value)~="" then t[#t+1]="Trái: "..tostring(fr.Value) end
    end
    local tool=ch:FindFirstChildOfClass("Tool") if tool then t[#t+1]="Vũ khí: "..tool.Name end
    return table.concat(t,"\n")
end
local function updText()
    local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    for p,e in pairs(PX) do
        local hm,hrp=e.ch:FindFirstChildOfClass("Humanoid"),e.ch:FindFirstChild("HumanoidRootPart")
        if hm and hrp then
            e.tl.Text=p.Name.." ["..(root and math.floor((hrp.Position-root.Position).Magnitude) or 0).."m]"
            local ok,s=pcall(info,p,e.ch)
            e.bl.Text="HP "..math.floor(hm.Health).."/"..math.floor(hm.MaxHealth)..((ok and s~="") and ("\n"..s) or "")
        end
    end
end
local function updFruit()
    local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if S.Fruit then for _,v in ipairs(workspace:GetChildren()) do
        if v.Name:find("Fruit") then local h=v:FindFirstChild("Handle") if h then
            local e=FE[v]
            if not e then
                local hl=N("Highlight",v,{Adornee=v,FillColor=C(255,200,0),FillTransparency=.5,OutlineColor=W,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
                local bb,tx=tag(h,170,40,2,C(255,220,60))
                e={hl=hl,bb=bb,tx=tx} FE[v]=e
            end
            e.tx.Text=v.Name.."\n["..(root and math.floor((h.Position-root.Position).Magnitude) or 0).."m]"
        end end
    end end
    for v in pairs(FE) do if not S.Fruit or v.Parent~=workspace then kill(FE,v) end end
end
task.spawn(function() while alive and task.wait(.3) do pcall(updText) pcall(updFruit) end end)

local function drawESP()
    for _,e in pairs(PX) do e.box.Visible,e.hpbg.Visible,e.hpf.Visible,e.tr.Visible=false,false,false,false for _,l in ipairs(e.sk) do l.Visible=false end end
    if not S.Esp then for p in pairs(PX) do killP(p) end return end
    local cam=workspace.CurrentCamera local vs=cam.ViewportSize local o=V2(vs.X/2,S.TraceTop and 0 or vs.Y)
    for _,p in ipairs(Players:GetPlayers()) do if p~=lp then
        local ch=p.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") local hm=ch and ch:FindFirstChildOfClass("Humanoid")
        if hrp and hm and hm.Health>0 then
            local e=PX[p] if e and e.ch~=ch then killP(p) e=nil end
            if not e then e=mkP(ch) PX[p]=e end
            e.hl.Enabled=S.EsHl
            local pos=hrp.Position
            local t,b=cam:WorldToViewportPoint(pos+Vector3.new(0,3,0)),cam:WorldToViewportPoint(pos-Vector3.new(0,3.2,0))
            if t.Z>0 and b.Z>0 then
                local h=math.abs(b.Y-t.Y) local w=h*.55 local x,y=t.X-w/2,math.min(t.Y,b.Y)
                e.box.Position,e.box.Size,e.box.Visible=F(x,y),F(w,h),true
                e.stroke.Enabled,e.tl.Visible,e.bl.Visible=S.EsBox,S.EsName,S.EsInfo
                if S.EsHp then
                    local pc=math.clamp(hm.Health/math.max(hm.MaxHealth,1),0,1)
                    e.hpbg.Position,e.hpbg.Size,e.hpbg.Visible=F(x-7,y),F(5,h),true
                    e.hpf.Position,e.hpf.Size,e.hpf.BackgroundColor3,e.hpf.Visible=F(x-6,y+h*(1-pc)),F(3,h*pc),C(255*(1-pc),255*pc,40),true
                end
                if S.EsSk then
                    local bones=ch:FindFirstChild("UpperTorso") and B15 or B6
                    for i,pr in ipairs(bones) do
                        local a,c=ch:FindFirstChild(pr[1]),ch:FindFirstChild(pr[2])
                        if a and c then
                            local pa,pb=cam:WorldToViewportPoint(a.Position),cam:WorldToViewportPoint(c.Position)
                            if pa.Z>0 and pb.Z>0 then seg(e.sk[i],V2(pa.X,pa.Y),V2(pb.X,pb.Y),1.5) end
                        end
                    end
                end
            end
            if S.Trace then
                local c=cam:WorldToViewportPoint(pos) local tt=V2(c.X,c.Y)
                if c.Z<0 then tt=o-(tt-o) end
                seg(e.tr,o,tt,1.5)
            end
        else killP(p) end
    end end
    for p in pairs(PX) do if not p.Parent then killP(p) end end
end

pcall(function() RS:UnbindFromRenderStep("PKShopAim") end)
RS:BindToRenderStep("PKShopAim",Enum.RenderPriority.Camera.Value+1