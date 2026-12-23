local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local UI_Parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if UI_Parent:FindFirstChild("NubProtegidoGUI") then UI_Parent.NubProtegidoGUI:Destroy() end
if UI_Parent:FindFirstChild("NubBienvenida") then UI_Parent.NubBienvenida:Destroy() end
getgenv().NubConfig = {Enabled=false,Cooldown=0.30,SampleBand=1.1,SampleCount=9,SeamTolerance=0.70,Directions=8,Salto=50,VelocidadImpulso=16}
local Connections = {}
if getgenv().NubCleanup then getgenv().NubCleanup() end
getgenv().NubCleanup = function() for _,c in ipairs(Connections) do c:Disconnect() end table.clear(Connections) end
local Character, Humanoid, RootPart
local LastJump = 0
local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Exclude
RayParams.IgnoreWater = true
local RayDirs = {}
for i = 0, getgenv().NubConfig.Directions - 1 do local angle=(i/getgenv().NubConfig.Directions)*math.pi*2 RayDirs[i+1]=Vector3.new(math.cos(angle),0,math.sin(angle)) end
local PINK=Color3.fromRGB(255,92,170)
local PURPLE=Color3.fromRGB(138,92,255)
local CYAN=Color3.fromRGB(80,210,255)
local WHITE=Color3.fromRGB(255,255,255)
local SOFT=Color3.fromRGB(190,184,220)
local DARK=Color3.fromRGB(17,14,30)

local function New(class, props, parent)
	local o=Instance.new(class)
	for k,v in pairs(props) do o[k]=v end
	o.Parent=parent
	return o
end
local function Tween(o, time, goal, style, dir, rep, rev, delayTime)
	local t=TweenService:Create(o,TweenInfo.new(time,style or Enum.EasingStyle.Quint,dir or Enum.EasingDirection.Out,rep or 0,rev or false,delayTime or 0),goal)
	t:Play()
	return t
end
local function Round(o, r) return New("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function Gradient(o, a, b, c, rot)
	return New("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,a),ColorSequenceKeypoint.new(0.5,b),ColorSequenceKeypoint.new(1,c)}),Rotation=rot or 0},o)
end
local function NeonBorder(o, thickness)
	local st=New("UIStroke",{Color=WHITE,Thickness=thickness,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o)
	local g=Gradient(st,PINK,PURPLE,CYAN)
	Tween(g,3,{Rotation=360},Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1)
end
local function Label(parent, text, size, pos, textSize, font, color)
	return New("TextLabel",{BackgroundTransparency=1,Text=text,Size=size,Position=pos,TextSize=textSize,Font=font or Enum.Font.GothamBold,TextColor3=color or WHITE},parent)
end
local function Bounce(btn)
	local sc=New("UIScale",{},btn)
	btn.MouseEnter:Connect(function() Tween(sc,0.2,{Scale=1.06},Enum.EasingStyle.Back) end)
	btn.MouseLeave:Connect(function() Tween(sc,0.2,{Scale=1}) end)
	btn.MouseButton1Down:Connect(function() Tween(sc,0.08,{Scale=0.93}) end)
	btn.MouseButton1Up:Connect(function() Tween(sc,0.25,{Scale=1},Enum.EasingStyle.Back) end)
end

local ScreenGui=New("ScreenGui",{Name="NubProtegidoGUI",ResetOnSpawn=false},UI_Parent)
local MainFrame=New("Frame",{Size=UDim2.new(0,240,0,142),Position=UDim2.new(0.5,-120,0.1,0),BackgroundColor3=DARK,BorderSizePixel=0,Active=true,Visible=false},ScreenGui)
Round(MainFrame,16) NeonBorder(MainFrame,2)
local MainScale=New("UIScale",{},MainFrame)

local TopBar=New("Frame",{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,Active=true},MainFrame)
local Title=Label(TopBar,"✦ WALLHOP",UDim2.new(1,-110,1,0),UDim2.new(0,14,0,0),14,Enum.Font.GothamBlack)
Title.TextXAlignment=Enum.TextXAlignment.Left
local TitleGradient=Gradient(Title,PINK,WHITE,CYAN)
TitleGradient.Offset=Vector2.new(-0.6,0)
Tween(TitleGradient,1.8,{Offset=Vector2.new(0.6,0)},Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true)

local function IconButton(parent, text, x, color)
	local b=New("TextButton",{Size=UDim2.new(0,26,0,26),Position=UDim2.new(1,x,0,5),BackgroundColor3=Color3.fromRGB(38,31,62),AutoButtonColor=false,Text=text,TextColor3=color or WHITE,Font=Enum.Font.GothamBold,TextSize=14},parent)
	Round(b,8) Bounce(b)
	return b
end
local SettingsBtn=IconButton(TopBar,"⚙",-94)
local MinBtn=IconButton(TopBar,"-",-64)
local CloseBtn=IconButton(TopBar,"X",-34,PINK)

local Content=New("Frame",{Size=UDim2.new(1,0,1,-36),Position=UDim2.new(0,0,0,36),BackgroundTransparency=1,ClipsDescendants=true},MainFrame)
local ToggleBtn=New("TextButton",{Size=UDim2.new(1,-24,0,56),Position=UDim2.new(0,12,0,6),BackgroundColor3=Color3.fromRGB(34,28,56),AutoButtonColor=false,Text=""},Content)
Round(ToggleBtn,14) Bounce(ToggleBtn)
local StateLabel=Label(ToggleBtn,"Desactivado",UDim2.new(1,-90,1,0),UDim2.new(0,16,0,0),15)
StateLabel.TextXAlignment=Enum.TextXAlignment.Left
local Track=New("Frame",{Size=UDim2.new(0,54,0,28),Position=UDim2.new(1,-66,0.5,-14),BackgroundColor3=Color3.fromRGB(75,65,105),BorderSizePixel=0},ToggleBtn)
Round(Track,14)
local Knob=New("Frame",{Size=UDim2.new(0,22,0,22),Position=UDim2.new(0,3,0,3),BackgroundColor3=WHITE,BorderSizePixel=0},Track)
Round(Knob,11)
local TikTokLabel=Label(Content,"TikTok: @nubprotegido01",UDim2.new(1,-24,0,24),UDim2.new(0,12,0,72),11,Enum.Font.GothamMedium,SOFT)

local ConfigFrame=New("Frame",{Size=UDim2.new(1,0,0,166),Position=UDim2.new(0,0,1,12),BackgroundColor3=DARK,BorderSizePixel=0,Active=true,Visible=false},MainFrame)
Round(ConfigFrame,16) NeonBorder(ConfigFrame,2)
local ConfigScale=New("UIScale",{Scale=0},ConfigFrame)
local ConfigTitle=Label(ConfigFrame,"⚙ Configuración",UDim2.new(1,-50,0,36),UDim2.new(0,14,0,0),13,Enum.Font.GothamBlack)
ConfigTitle.TextXAlignment=Enum.TextXAlignment.Left
local ConfigCloseBtn=IconButton(ConfigFrame,"X",-34,PINK)
local function CreateField(parent, yPos, labelText, defaultValue)
	local label=Label(parent,labelText,UDim2.new(1,-28,0,18),UDim2.new(0,14,0,yPos),12,Enum.Font.GothamMedium,SOFT)
	label.TextXAlignment=Enum.TextXAlignment.Left
	local box=New("TextBox",{Size=UDim2.new(1,-28,0,32),Position=UDim2.new(0,14,0,yPos+20),BackgroundColor3=Color3.fromRGB(34,28,56),TextColor3=WHITE,Font=Enum.Font.GothamBold,TextSize=14,Text=tostring(defaultValue),ClearTextOnFocus=false},parent)
	Round(box,10)
	local bs=New("UIStroke",{Color=PURPLE,Thickness=1,Transparency=0.6,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},box)
	box.Focused:Connect(function() Tween(bs,0.2,{Color=PINK,Transparency=0,Thickness=2}) end)
	box.FocusLost:Connect(function() Tween(bs,0.2,{Color=PURPLE,Transparency=0.6,Thickness=1}) end)
	return box
end
local SaltoBox=CreateField(ConfigFrame,40,"Salto",getgenv().NubConfig.Salto)
local ImpulsoBox=CreateField(ConfigFrame,102,"Velocidad del impulso",getgenv().NubConfig.VelocidadImpulso)
local function BindField(box, key)
	box:GetPropertyChangedSignal("Text"):Connect(function() local v=tonumber(box.Text) if v and getgenv().NubConfig then getgenv().NubConfig[key]=v end end)
	box.FocusLost:Connect(function() if getgenv().NubConfig then box.Text=tostring(getgenv().NubConfig[key]) end end)
end
BindField(SaltoBox,"Salto")
BindField(ImpulsoBox,"VelocidadImpulso")

local ConfigOpen=false
local function CloseConfig()
	ConfigOpen=false
	local t=Tween(ConfigScale,0.2,{Scale=0},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	t.Completed:Connect(function() if not ConfigOpen then ConfigFrame.Visible=false end end)
end
local function OpenConfig()
	ConfigOpen=true
	ConfigFrame.Visible=true
	Tween(ConfigScale,0.35,{Scale=1},Enum.EasingStyle.Back)
end
SettingsBtn.MouseButton1Click:Connect(function() if ConfigOpen then CloseConfig() else OpenConfig() end end)
ConfigCloseBtn.MouseButton1Click:Connect(CloseConfig)

local Dragging,DragInput,DragStart,StartPos
TopBar.InputBegan:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
		Dragging=true DragStart=input.Position StartPos=MainFrame.Position
		input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then Dragging=false end end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then DragInput=input end
end)
table.insert(Connections,UserInputService.InputChanged:Connect(function(input)
	if input==DragInput and Dragging then
		local d=input.Position-DragStart
		MainFrame.Position=UDim2.new(StartPos.X.Scale,StartPos.X.Offset+d.X,StartPos.Y.Scale,StartPos.Y.Offset+d.Y)
	end
end))

ToggleBtn.MouseButton1Click:Connect(function()
	local cfg=getgenv().NubConfig
	if not cfg then return end
	cfg.Enabled=not cfg.Enabled
	local on=cfg.Enabled
	StateLabel.Text=on and "Activado" or "Desactivado"
	Tween(Knob,0.35,{Position=on and UDim2.new(0,29,0,3) or UDim2.new(0,3,0,3)},Enum.EasingStyle.Back)
	Tween(Track,0.3,{BackgroundColor3=on and Color3.fromRGB(60,220,150) or Color3.fromRGB(75,65,105)})
	Tween(ToggleBtn,0.3,{BackgroundColor3=on and Color3.fromRGB(28,66,62) or Color3.fromRGB(34,28,56)})
end)

local Minimized=false
MinBtn.MouseButton1Click:Connect(function()
	Minimized=not Minimized
	MinBtn.Text=Minimized and "+" or "-"
	if Minimized and ConfigOpen then CloseConfig() end
	Tween(MainFrame,0.35,{Size=UDim2.new(0,240,0,Minimized and 36 or 142)})
end)
CloseBtn.MouseButton1Click:Connect(function()
	for _,c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
	table.clear(Connections)
	getgenv().NubConfig=nil
	Tween(MainScale,0.3,{Scale=0},Enum.EasingStyle.Back,Enum.EasingDirection.In).Completed:Wait()
	ScreenGui:Destroy()
end)

local function UpdateFilter() local t={} for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(t,p.Character) end end RayParams.FilterDescendantsInstances=t end
local function IsValidWall(r) if not r or not r.Instance or not r.Instance.CanCollide then return false end if math.abs(r.Normal.Y)>0.3 then return false end if r.Instance.Transparency>=0.9 or r.Instance.Name=="HumanoidRootPart" then return false end local m=r.Instance:FindFirstAncestorOfClass("Model") if m and m:FindFirstChildOfClass("Humanoid") then return false end return true end
local function GetFeetY() return RootPart.Position.Y-(RootPart.Size.Y*0.5)-(Humanoid.HipHeight or 2) end
-- alcance = borde del cuerpo en esa dirección, más un margen mínimo de contacto
local CONTACT_MARGIN=0.25
local function ContactReach(d)
	local cf,size=RootPart.CFrame,RootPart.Size
	return math.abs(d:Dot(cf.RightVector))*size.X*0.5+math.abs(d:Dot(cf.LookVector))*size.Z*0.5+CONTACT_MARGIN
end
local function CheckSeam()
	local cfg=getgenv().NubConfig if not cfg then return false end UpdateFilter() local o=RootPart.Position local fy=GetFeetY() local hb=cfg.SampleBand local n=cfg.SampleCount local st=(hb*2)/(n-1)
	local ord={} local md=Humanoid.MoveDirection if md.Magnitude>0.1 then table.insert(ord,Vector3.new(md.X,0,md.Z).Unit) end for _,d in ipairs(RayDirs) do table.insert(ord,d) end
	local touch=false for _,d in ipairs(ord) do if IsValidWall(Workspace:Raycast(Vector3.new(o.X,fy,o.Z),d*ContactReach(d),RayParams)) then touch=true break end end if not touch then return false end
	for _,d in ipairs(ord) do local pp,py=nil,nil for k=1,n do local y=fy-hb+st*(k-1) local rr=Workspace:Raycast(Vector3.new(o.X,y,o.Z),d*ContactReach(d),RayParams) if IsValidWall(rr) then if pp and rr.Instance~=pp then if math.abs((py+y)*0.5-fy)<=cfg.SeamTolerance then return true end end pp=rr.Instance py=y else pp,py=nil,nil end end end return false
end
local function TriggerAutoWallhop() local cfg=getgenv().NubConfig if cfg and cfg.Salto then Humanoid.UseJumpPower=true Humanoid.JumpPower=cfg.Salto end Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) Humanoid.Jump=true end
local function OnCharacter(ch) Character=ch Humanoid=ch:WaitForChild("Humanoid") RootPart=ch:WaitForChild("HumanoidRootPart") UpdateFilter() LastJump=0 end
table.insert(Connections,LocalPlayer.CharacterAdded:Connect(OnCharacter)) if LocalPlayer.Character then OnCharacter(LocalPlayer.Character) end
table.insert(Connections,RunService.RenderStepped:Connect(function() local cfg=getgenv().NubConfig if not cfg or not RootPart or not Humanoid or Humanoid.Health<=0 then return end if not cfg.Enabled then return end if os.clock()-LastJump<cfg.Cooldown then return end if Humanoid.FloorMaterial~=Enum.Material.Air then return end local s=Humanoid:GetState() if s==Enum.HumanoidStateType.Climbing or s==Enum.HumanoidStateType.Swimming then return end if CheckSeam() then LastJump=os.clock() TriggerAutoWallhop() end end))
-- PANTALLA DE BIENVENIDA
local Screen=New("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(8,6,18),BorderSizePixel=0,ClipsDescendants=true,Active=true},WelcomeGui)

local Shade=New("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=WHITE,BorderSizePixel=0},Screen)
local ShadeGradient=Gradient(Shade,Color3.fromRGB(50,15,80),Color3.fromRGB(15,10,35),Color3.fromRGB(5,4,12),90)
ShadeGradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.55),NumberSequenceKeypoint.new(0.5,0.4),NumberSequenceKeypoint.new(1,0.05)})

-- estrellas
for i=1,45 do
	local size=math.random(2,4)
	local star=New("Frame",{Size=UDim2.new(0,size,0,size),Position=UDim2.new(math.random(),0,math.random(),0),BackgroundColor3=WHITE,BackgroundTransparency=0.9,BorderSizePixel=0},Screen)
	Round(star,size)
	Tween(star,math.random(8,20)/10,{BackgroundTransparency=0.1},Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,math.random(0,20)/10)
end

-- anillos de neón girando
for i,diameter in ipairs({330,440,560}) do
	local ring=New("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,diameter,0,diameter),BackgroundTransparency=1},Screen)
	New("UICorner",{CornerRadius=UDim.new(1,0)},ring)
	local stroke=New("UIStroke",{Color=WHITE,Thickness=4-i,Transparency=0.15*i},ring)
	local g=Gradient(stroke,PINK,PURPLE,CYAN)
	g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.5,1),NumberSequenceKeypoint.new(1,0)})
	Tween(g,2+i,{Rotation=(i%2==0) and -360 or 360},Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1)
	Tween(ring,1.6+i*0.3,{Size=UDim2.new(0,diameter+22,0,diameter+22)},Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true)
end

-- pétalos cayendo
for i=1,32 do
	local size=math.random(6,14)
	local x=math.random()
	local petal=New("Frame",{Size=UDim2.new(0,size,0,math.floor(size*0.65)),Position=UDim2.new(x,0,-0.08,0),BackgroundColor3=Color3.fromRGB(255,math.random(150,200),math.random(200,230)),BackgroundTransparency=math.random(15,55)/100,BorderSizePixel=0,Rotation=math.random(0,180)},Screen)
	Round(petal,size)
	Tween(petal,math.random(50,100)/10,{Position=UDim2.new(x+math.random(-20,20)/100,0,1.08,0),Rotation=petal.Rotation+math.random(180,540)},Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1,false,math.random(0,40)/10)
end

local Center=New("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,380,0,240),BackgroundTransparency=1},Screen)
local camera=Workspace.CurrentCamera
if camera then
	local vp=camera.ViewportSize
	New("UIScale",{Scale=math.clamp(math.min(vp.X/400,vp.Y/280),0.6,1.4)},Center)
end

-- título letra por letra
local TITLE="NUB PROTEGIDO"
for i=1,#TITLE do
	local x=(i-1)*28+8
	local ch=Label(Center,TITLE:sub(i,i),UDim2.new(0,28,0,54),UDim2.new(0,x,0,-30),34,Enum.Font.GothamBlack)
	ch.TextTransparency=1
	ch.TextStrokeColor3=PURPLE
	Gradient(ch,WHITE,Color3.fromRGB(255,170,215),PINK,90)
	local d=0.3+i*0.06
	Tween(ch,0.6,{Position=UDim2.new(0,x,0,20),TextTransparency=0,TextStrokeTransparency=0.3},Enum.EasingStyle.Back,Enum.EasingDirection.Out,0,false,d)
end

local Line=New("Frame",{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,84),Size=UDim2.new(0,0,0,3),BackgroundColor3=WHITE,BorderSizePixel=0},Center)
Round(Line,2) Gradient(Line,PINK,PURPLE,CYAN)
Tween(Line,0.8,{Size=UDim2.new(0,300,0,3)},nil,nil,0,false,1.1)

local Sub=Label(Center,"Bienvenido al wallhop",UDim2.new(1,0,0,28),UDim2.new(0,0,0,96),18,Enum.Font.GothamMedium)
local Social=Label(Center,"TikTok: @nubprotegido01",UDim2.new(1,0,0,20),UDim2.new(0,0,0,124),13,Enum.Font.Gotham,SOFT)
Sub.TextTransparency=1 Social.TextTransparency=1
Tween(Sub,0.7,{TextTransparency=0},nil,nil,0,false,1.3)
Tween(Social,0.7,{TextTransparency=0},nil,nil,0,false,1.5)

local BarBack=New("Frame",{AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,182),Size=UDim2.new(0,220,0,8),BackgroundColor3=Color3.fromRGB(45,35,75),BorderSizePixel=0},Center)
Round(BarBack,4)
local BarFill=New("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=WHITE,BorderSizePixel=0},BarBack)
Round(BarFill,4) Gradient(BarFill,PINK,PURPLE,CYAN)

local EnterBtn=New("TextButton",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,188),Size=UDim2.new(0,220,0,52),BackgroundColor3=WHITE,AutoButtonColor=false,Text="",Visible=false},Center)
Round(EnterBtn,26)
Gradient(EnterBtn,PINK,PURPLE,Color3.fromRGB(70,150,255))
local Halo=New("UIStroke",{Color=PINK,Thickness=2,Transparency=0.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},EnterBtn)
local EnterText=Label(EnterBtn,"ENTRAR  ➜",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),18,Enum.Font.GothamBlack)
Bounce(EnterBtn)

Tween(BarFill,1.6,{Size=UDim2.new(1,0,1,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.InOut,0,false,0.8).Completed:Connect(function()
	BarBack.Visible=false
	EnterBtn.Size=UDim2.new(0,0,0,52)
	EnterBtn.Visible=true
	Tween(EnterBtn,0.5,{Size=UDim2.new(0,220,0,52)},Enum.EasingStyle.Back)
	Tween(Halo,1,{Thickness=9,Transparency=1},Enum.EasingStyle.Sine,Enum.EasingDirection.Out,-1)
end)

local Entering=false
EnterBtn.MouseButton1Click:Connect(function()
	if Entering then return end
	Entering=true
	EnterText.Text="Cargando..."
	task.wait(0.35)
	Tween(Screen,0.7,{Position=UDim2.new(0,0,-1,0)},Enum.EasingStyle.Quint,Enum.EasingDirection.InOut).Completed:Wait()
	WelcomeGui:Destroy()
	MainScale.Scale=0
	MainFrame.Visible=true
	Tween(MainScale,0.5,{Scale=1},Enum.EasingStyle.Back)
end)
