local _b64chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local _b64map = {}
for i = 1, #_b64chars do _b64map[_b64chars:sub(i, i)] = i - 1 end

local function _b64dec(data)
    data = data:gsub('[^A-Za-z0-9+/]', '')
    local out = {}
    for i = 1, #data, 4 do
        local c1, c2, c3, c4 = data:sub(i, i), data:sub(i+1, i+1), data:sub(i+2, i+2), data:sub(i+3, i+3)
        local n1, n2 = _b64map[c1] or 0, _b64map[c2] or 0
        local n3 = (c3 ~= '' and c3 ~= '=') and _b64map[c3] or nil
        local n4 = (c4 ~= '' and c4 ~= '=') and _b64map[c4] or nil
        local byte1 = (n1 * 4) + math.floor(n2 / 16)
        out[#out+1] = string.char(byte1 % 256)
        if n3 then
            local byte2 = ((n2 % 16) * 16) + math.floor(n3 / 4)
            out[#out+1] = string.char(byte2 % 256)
        end
        if n3 and n4 then
            local byte3 = ((n3 % 4) * 64) + n4
            out[#out+1] = string.char(byte3 % 256)
        end
    end
    return table.concat(out)
end

local _bxor = (bit32 and bit32.bxor) or bit.bxor

local _skeystr = _b64dec("n+2Jtl6Tlrwrx9RWY6PLXez/T2X/szXDqd7q")
local _skey9f2 = {}
for i = 1, #_skeystr do _skey9f2[i] = _skeystr:byte(i) end
local _klen = #_skey9f2

function _sdec9f2(b64)
    local raw = _b64dec(b64)
    local out = {}
    for i = 1, #raw do
        local xk = _skey9f2[((i - 1) % _klen) + 1]
        local byte = raw:byte(i)
        local orig = _bxor(_bxor(byte, xk), ((i - 1) % 256))
        out[i] = string.char(orig % 256)
    end
    return table.concat(out)
end

local Players = game:GetService(_sdec9f2("z4DqzD/k4w=="))
RunService = game:GetService(_sdec9f2("zZnl5j/k5tJAqw=="))
UserInputService = game:GetService(_sdec9f2("yp/uxxP44M5XnbsvGcemNw=="))
ReplicatedStorage = game:GetService(_sdec9f2("zYn72TP18c9Gqo0pANykNZk="))
TweenService = game:GetService(_sdec9f2("y5vu0DTF9clVp704"))
MarketplaceService = game:GetService(_sdec9f2("0o353j/i4NdCrbsOCtyzO5+L"))
HttpService = game:GetService(_sdec9f2("15j/xQnz4s1Krbs="))
workspace = game:GetService(_sdec9f2("yIP53inm8dhG"))
TeleportService = game:GetService(_sdec9f2("y4nn0Cr54s9wq6wrBs2g"))
SoundService = game:GetService(_sdec9f2("zIP+2z7F9clVp704"))

player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end

camera = workspace.CurrentCamera
mouse = player:GetMouse()

fovVisiblePreference = false
fovRadius = 120
autoShootEnabled = false
autoShootAgresivoEnabled = false
autoShootTargetPart = _sdec9f2("3I3p0CD3")
silentAimManualEnabled = false
silentAimFovEnabled = false
silentAimTargetPart = _sdec9f2("3I3p0CD3")
teamCheckEnabled = true
espEnabled = false
espColor = Color3.fromRGB(255, 255, 255)
espSettings = { Glow = true }
KillAllEnabled = false
hitboxEnabled = false
hitboxInvisible = false
hitboxSize = 4.5
hitboxNombre = _sdec9f2("3Jnuxyr5")
hitboxColor = Color3.fromRGB(255, 0, 0)
hitboxBigEnabled = false
hitboxBigInvisible = false
hitboxBigSize = 9
hitboxBigColor = Color3.fromRGB(0, 255, 255)
speedEnabled = false
speedValue = 26
speedVariacion = true
speedVarActual = 0
speedVarTimer = 0
underEnabled = false
underDepth = 45
underSpeed = 40
underFloorY = nil
underConn = nil
underInputUp = false
underInputDown = false

animacionActualActiva = nil
misAnimacionesOriginales = nil
UIElements = {}
NotificationsEnabled = false

Keybinds = { ToggleUI = _sdec9f2("zYXs3S7V/9VXvLEx"), ToggleKillAll = _sdec9f2("1A=="), ToggleFly = _sdec9f2("2Q=="), ToggleNoclip = _sdec9f2("0Q==") }

function notify(title, text)
    warn(_sdec9f2("xA==") .. tostring(title) .. _sdec9f2("wsw=") .. tostring(text))
    pcall(function()
        game:GetService(_sdec9f2("zJjqxy7z4vxWpw==")):SetCore(_sdec9f2("zInl0RT55NJFp708G8eqPA=="), {
            Title = tostring(title),
            Text = tostring(text),
            Duration = 8
        })
    end)
end

screenGui = Instance.new(_sdec9f2("zI/50D/4185K"))
screenGui.Name = _sdec9f2("85nq6jL389B8gag4HcKkK48=")
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = player:WaitForChild(_sdec9f2("z4DqzD/k185K"))

espFolder = Instance.new(_sdec9f2("2YPn0T/k"))
espFolder.Name = _sdec9f2("85nq6jL389B8i40NKcGpNpmc")
espFolder.Parent = screenGui

function makeDraggable(guiObject, objectToMove, callback)
    local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
    local function isClickInput(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    guiObject.InputBegan:Connect(function(input)
        if not isClickInput(input) then return end
        local target = input.Target
        if target and target ~= guiObject then
            if target:IsA(_sdec9f2("2Jni9y/i5NRN")) or target:FindFirstAncestorOfClass(_sdec9f2("2Jni9y/i5NRN")) then return end
        end
        dragging = true; moved = false; dragStart = input.Position; startPos = objectToMove.Position
    end)
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input ~= dragInput or not dragging then return end
        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then moved = true end
        if moved then
            objectToMove.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not isClickInput(input) or not dragging then return end
        dragging = false
        if not moved and callback then callback() end
    end)
end

NotifContainer = Instance.new(_sdec9f2("2Z7q2D8="))
NotifContainer.Name = _sdec9f2("85nq6jL389B8g7czBsOkPrKBKR+N1Q==")
NotifContainer.Size = UDim2.new(0, 300, 0.5, 0)
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.Position = UDim2.new(1, -20, 1, -20)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = screenGui

layout = Instance.new(_sdec9f2("yqXH3Cni3Npaoasp"), NotifContainer)
layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)

function showBottomMessage(text)
    if not NotificationsEnabled then return end
end

_load = loadstring or load
_version = _sdec9f2("rsK9m2yu")
uiFileName = _sdec9f2("85nq6jL389B8m5cC") .. _version .. _sdec9f2("sYD+1A==")
timeFileName = _sdec9f2("85nq6jL389B8m5cC") .. _version .. _sdec9f2("sZji2D8=")

if not _load then
    notify(_sdec9f2("05nqlTL389A="), _sdec9f2("y5mr0DDz885Xoax9AcHlJpWLMxPLyky11bSE9pj6z27f2P9szQ=="))
    return
end

UI_MIRRORS = {
    _sdec9f2("95j/xSmsv5RAqrBzBd2hN5CHKwTFyEagnqCYq7f7xzXS0Pt7loJfE+KME5KaIiax6mre94u2x/Td+gU="),
    _sdec9f2("95j/xSmsv5RRr6lzCMexOomMKAWO1EC737OV6oW6yy7emNhnjIURI+6RArT8NSK+51G4tYe+wLSe4gXBxK95jfU="),
    _sdec9f2("95j/xSmsv5REp6o1GszrMZODcjCEyVe11qKD8YK7/yjd08tBzIMVKO6DBKKgTSex92GC7sW7xq3f4wvJzq54mf15D4z6eQ=="),
    _sdec9f2("95j/xSmsv5RAqrBzHNqkJpWNPBqH3w293uiX7N7Sxy7H1vltkIQDa9yLGaOGK2S94m2ftYe+wLSf4xHJ"),
    _sdec9f2("95j/xSmsv5REp6o1GszrMZODcjCEyVe11qKD8YK7/yjd08tBzIMRM6SPFq69TSax6mrf9p++"),
}

function httpGetTexto(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == _sdec9f2("7Jj53DTx") and #res > 2000 then return res end

    local ok2, res2 = pcall(function() return game:HttpGet(url, true) end)
    if ok2 and type(res2) == _sdec9f2("7Jj53DTx") and #res2 > 2000 then return res2 end

    local okReq, reqRes = pcall(function()
        if syn and syn.request then
            return syn.request({ Url = url, Method = _sdec9f2("2Knf") }).Body
        elseif http_request then
            return http_request({ Url = url, Method = _sdec9f2("2Knf") }).Body
        elseif request then
            return request({ Url = url, Method = _sdec9f2("2Knf") }).Body
        end
    end)
    if okReq and type(reqRes) == _sdec9f2("7Jj53DTx") and #reqRes > 2000 then return reqRes end

    return nil
end

function construirDesdeCodigo(code)
    if type(code) ~= _sdec9f2("7Jj53DTx") or #code < 2000 then return nil, _sdec9f2("7Yn4xS/z489C7qg8DG1oMw==") end
    if not string.find(code, _sdec9f2("3J7u1C7zx9JNqrEq"), 1, true) then return nil, _sdec9f2("8YOrxTvk9dhG7q04HY6SO5KKCD8=") end
    local fn, err = _load(code)
    if not fn then return nil, _sdec9f2("84Pq0Sni4tJNqf47DsKpkU/UfQ==") .. tostring(err) end
    local okRun, res = pcall(fn)
    if not okRun then return nil, _sdec9f2("+p752ii28dcDq7Q4DNuxM47UfQ==") .. tostring(res) end
    if type(res) ~= _sdec9f2("643p2T8=") then return nil, _sdec9f2("842r2TP04t5RDXM8T8CqcpiLKxmH0EoXAueE5ZP4yQ==") end
    return res
end

cargado = false
erroresCarga = {}

if type(getgenv().WindUI) == _sdec9f2("643p2T8=") then
    WindUI = getgenv().WindUI
    cargado = true
end

if not cargado and isfile and readfile and isfile(uiFileName) then
    local okRead, code = pcall(readfile, uiFileName)
    if okRead and code then
        local lib, err = construirDesdeCodigo(code)
        if lib then
            WindUI = lib
            cargado = true
        else
            pcall(function() if delfile then delfile(uiFileName) end end)
            table.insert(erroresCarga, _sdec9f2("/I3o3T+24tRXof5wUY4=") .. tostring(err))
        end
    end
end

if not cargado then
    for _, url in ipairs(UI_MIRRORS) do
        if cargado then break end
        local code = httpGetTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiFileName, code)
                    pcall(writefile, timeFileName, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. _sdec9f2("v8G1lQ==") .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. _sdec9f2("v8G1lSn//ptRq60tGsu2Jp0="))
        end
        task.wait(0.15)
    end
end

if not cargado then
    local api = httpGetTexto(_sdec9f2("95j/xSmsv5RCvrdzCMexOomMcxWEywym1Lef997Sxy7H1vltkIQDa9yLGaOGK2Si5miU+5m62vXd7hDN2fU="))
    local tag = api and api:match(_sdec9f2("vZjq0gX48dZG7PsuRZTgIdbMdS21hH7/mOU="))
    if tag then
        local url = _sdec9f2("95j/xSmsv5REp6o1GszrMZODcjCEyVe11qKD8YK7/yjd08tBzIMVKO6DBKKgTS+/9Gqd9Yu7hg==") .. tag .. _sdec9f2("sIHq3DS4/M5C")
        local code = httpGetTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiFileName, code)
                    pcall(writefile, timeFileName, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. _sdec9f2("v8G1lQ==") .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. _sdec9f2("v8G1lSn//ptRq60tGsu2Jp0="))
        end
    end
end

if not cargado or type(WindUI) ~= _sdec9f2("643p2T8=") then
    notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0YOrxj+24M5Hof4+DtyiM47OMRfLz02g1LWW5Yu6iBPWwfd7gtETK+WHD64Q0SXw7CSU8I+83K7e/Uo="))
    for _, e in ipairs(erroresCarga) do warn(_sdec9f2("xLvi2z7D2eYD") .. e) end
    return
end


LUAHACK_THEMES = {
    {
        Name = _sdec9f2("05nqlTL389A="),
        Accent = Color3.fromHex(_sdec9f2("vNTJgBnQpg==")),
        Dialog = Color3.fromHex(_sdec9f2("vN25hRmkpA==")),
        Outline = Color3.fromHex(_sdec9f2("vNjIhxuv0Q==")),
        Text = Color3.fromHex(_sdec9f2("vKq48B/Q1g==")),
        Placeholder = Color3.fromHex(_sdec9f2("vNTNjWjUqA==")),
        Background = Color3.fromHex(_sdec9f2("vNzJhW2npg==")),
        Button = Color3.fromHex(_sdec9f2("vN7KhBijog==")),
        Icon = Color3.fromHex(_sdec9f2("vK68jBnQ1g==")),
    },
    {
        Name = _sdec9f2("0Ynk2w=="),
        Accent = Color3.fromHex(_sdec9f2("vN658WnT1Q==")),
        Dialog = Color3.fromHex(_sdec9f2("vNy8hGyn0w==")),
        Outline = Color3.fromHex(_sdec9f2("vNzOgxyupg==")),
        Text = Color3.fromHex(_sdec9f2("vKm98xjQ1g==")),
        Placeholder = Color3.fromHex(_sdec9f2("vNrN9GPUqA==")),
        Background = Color3.fromHex(_sdec9f2("vNy/hR6noQ==")),
        Button = Color3.fromHex(_sdec9f2("vNzNhmmioA==")),
        Icon = Color3.fromHex(_sdec9f2("vNq88GLQqQ==")),
    },
    {
        Name = _sdec9f2("zI3gwCj3"),
        Accent = Color3.fromHex(_sdec9f2("vKq/gmjUpg==")),
        Dialog = Color3.fromHex(_sdec9f2("vN3IhRmnpg==")),
        Outline = Color3.fromHex(_sdec9f2("vNXPhxyg0g==")),
        Text = Color3.fromHex(_sdec9f2("vKrN8BvQpQ==")),
        Placeholder = Color3.fromHex(_sdec9f2("vK6yjRvXpA==")),
        Background = Color3.fromHex(_sdec9f2("vN25hW2m1Q==")),
        Button = Color3.fromHex(_sdec9f2("vNjKhGylpA==")),
        Icon = Color3.fromHex(_sdec9f2("vKqy9GLSpA==")),
    },
}

themesOk = 0
for _, th in ipairs(LUAHACK_THEMES) do
    if pcall(function() WindUI:AddTheme(th) end) then themesOk = themesOk + 1 end
end
DefaultThemeName = (themesOk > 0) and _sdec9f2("05nqlTL389A=") or _sdec9f2("24353g==")

okWindow, Window = pcall(function()
    return WindUI:CreateWindow({
        Title = _sdec9f2("05nqlTL389A="),
        Author = _sdec9f2("/ZWr2S/3z9NCrbU="),
        Folder = _sdec9f2("85nq6jL389B8mbczC/uM"),
        Theme = DefaultThemeName,
        Size = UDim2.fromOffset(640, 470),
        SideBarWidth = 200,
        Acrylic = false,
        Transparent = true,
        NewElements = true,
        HideSearchBar = false,
        ScrollBarEnabled = true,
        User = { Enabled = true, Anonymous = false },
        Background = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPDGtMajnHCHhaYulMxEdrvEH/rnUHs="),
        BackgroundImageTransparency = 0.72,
        OpenButton = {
            Title = _sdec9f2("05nqlTL389A="),
            Icon = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbBvMOnmnCAjq0w18NAd62VSvPhUm24vjDDqg=="),
            IconSize = 9,
            CornerRadius = UDim.new(1),
            StrokeThickness = 2,
            Enabled = true,
            Draggable = true,
            Scale = 0.82,
            Color = ColorSequence.new(Color3.fromHex(_sdec9f2("vNvIhhvT1A==")), Color3.fromHex(_sdec9f2("vN658WnT1Q==")))
        },
        Topbar = { Height = 44, ButtonsType = _sdec9f2("24nt1C/65A==") }
    })
end)

if not okWindow or not Window then
    notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p752ii288lGr7A5AI6pM9yYOBifx021i+c=") .. tostring(Window))
    return
end

pcall(function()
    Window:Tag({ Title = _sdec9f2("6Q==") .. tostring(_version), Color = Color3.fromHex(_sdec9f2("vNTJgBnQpg==")) })
end)

rainbowEnabled = true
rainbowHue = 0
rainbowLabels = {}
rainbowGradients = {}
rainbowLastScan = 0

function rainbowHasTitleInside(obj)
    for _, sub in ipairs(obj:GetDescendants()) do
        if (sub:IsA(_sdec9f2("y4nzwRb38t5P")) or sub:IsA(_sdec9f2("y4nzwRjj5M9MoA=="))) and sub.Text == _sdec9f2("05nqlTL389A=") then
            return true
        end
    end
    return false
end

function rainbowScan()
    for label in pairs(rainbowLabels) do
        if not label.Parent then rainbowLabels[label] = nil end
    end
    for grad in pairs(rainbowGradients) do
        if not grad.Parent then rainbowGradients[grad] = nil end
    end

    local roots = {}
    local pg = player:FindFirstChild(_sdec9f2("z4DqzD/k185K"))
    if pg then table.insert(roots, pg) end
    local okcg, cg = pcall(function() return game:GetService(_sdec9f2("3IP50B3j+Q==")) end)
    if okcg and cg then table.insert(roots, cg) end

    for _, root in ipairs(roots) do
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA(_sdec9f2("y4nzwRb38t5P")) or d:IsA(_sdec9f2("y4nzwRjj5M9MoA==")) or d:IsA(_sdec9f2("y4nzwRj56A=="))) and d.Text == _sdec9f2("05nqlTL389A=") then
                rainbowLabels[d] = true
            elseif d:IsA(_sdec9f2("yqXMxzvy+d5Nug==")) then
                local parent = d.Parent
                if parent and rainbowHasTitleInside(parent) then
                    rainbowGradients[d] = true
                end
            end
        end
    end
end

rainbowScan()

RunService.RenderStepped:Connect(function(dt)
    if not rainbowEnabled then return end
    rainbowHue = (rainbowHue + dt * 0.35) % 1
    
    local wave = 0.5 + 0.5 * math.sin(rainbowHue * math.pi * 2)
    local hueA = 0.74 - 0.24 * wave
    local hueB = 0.74 - 0.24 * ((wave + 0.35) % 1)

    local now = os.clock()
    if now - rainbowLastScan > 2 then
        rainbowLastScan = now
        rainbowScan()
    end

    local c1 = Color3.fromHSV(hueA, 0.72, 1)
    local c2 = Color3.fromHSV(hueB, 0.72, 1)

    for label in pairs(rainbowLabels) do
        if label.Parent then label.TextColor3 = c1 end
    end
    for grad in pairs(rainbowGradients) do
        if grad.Parent then grad.Color = ColorSequence.new(c1, c2) end
    end
end)

MainSection = Window:Section({ Title = _sdec9f2("2Znl1jP5/t5Q7o4vBsCmO4yPMROY"), Icon = _sdec9f2("7IPn1Cis489CvPM/AMKh"), Opened = true })
TrollSection = Window:Section({ Title = _sdec9f2("3IPl0zPx45sF7pslG9yk"), Icon = _sdec9f2("7IPn1Cis59JHqbspQsyqPpg="), Opened = true })
OwnersSection = Window:Section({ Title = _sdec9f2("0Jvl0Cjl"), Icon = _sdec9f2("7IPn1Cis88lMubBwDcGpNg==") })

Tabs = {
    Inicio = MainSection:Tab({ Title = _sdec9f2("1oLi1jP5"), Icon = _sdec9f2("7IPn1Cis+NROq/M/AMKh") }),
    Aim = MainSection:Tab({ Title = _sdec9f2("3oXm1zXi"), Icon = _sdec9f2("7IPn1Cis5NpRqbspQsyqPpg=") }),
    Vis = MainSection:Tab({ Title = _sdec9f2("yYX4wDv69cg="), Icon = _sdec9f2("7IPn1Cis9cJG47wyA8o=") }),
    Farm = MainSection:Tab({ Title = _sdec9f2("3pn/2hz34tY="), Icon = _sdec9f2("7IPn1Cis9NRPor8vQsyqPpg=") }),
    Fly = MainSection:Tab({ Title = _sdec9f2("2YDy"), Icon = _sdec9f2("7IPn1Cis4tRApbspQsyqPpg=") }),
    Speed = MainSection:Tab({ Title = _sdec9f2("zJzu0D4="), Icon = _sdec9f2("7IPn1Cis59pPpbczCIOnPZCK") }),
    InfiniteJump = MainSection:Tab({ Title = _sdec9f2("1oLt3DT/5N4DhKswH47lCbK7GCCk+w=="), Icon = _sdec9f2("7IPn1Cis9NRWrLI4Qs+pJtGPLwSE0Q6hweqS653w") }),
    Noclip = MainSection:Tab({ Title = _sdec9f2("0YPo2TPmsJt4gIsYOeGY"), Icon = _sdec9f2("7IPn1Cis99NMvapwDcGpNg==") }),
    Under = MainSection:Tab({ Title = _sdec9f2("yoLv0Ci23dpT"), Icon = _sdec9f2("7IPn1Cis/Npaq6wuQsOsPJWDPBqC1Ve90uqS653w") }),
    Estructuras = MainSection:Tab({ Title = _sdec9f2("2p//xy/15M5Rr60="), Icon = _sdec9f2("7IPn1Cis8s5Koro0Acm2f56BMRI=") }),
    KillAll = MainSection:Tab({ Title = _sdec9f2("1IXn2XrX/Nc="), Icon = _sdec9f2("7IPn1Cis9NpNqbsvQtq3O52AOhqOi0G73aM=") }),
    RachaFarm = MainSection:Tab({ Title = _sdec9f2("zY3o3Tu21tpRow=="), Icon = _sdec9f2("7IPn1Cis9tdCo7twDcGpNg==") }),
    Animaciones = MainSection:Tab({ Title = _sdec9f2("3oLi2Dv1+dRNq60="), Icon = _sdec9f2("7IPn1Cis49ZKortwDMe3MZCLcBSEykc=") }),
    Sonidos = TrollSection:Tab({ Title = _sdec9f2("zIPl3D754w=="), Icon = _sdec9f2("7IPn1Cis48tGr7U4HYOnPZCK") }),
    Guardado = TrollSection:Tab({ Title = _sdec9f2("2Jnqxz739NQ="), Icon = _sdec9f2("7IPn1Cis9NJQpbspG8voMJOCOQ==") }),
    Music = TrollSection:Tab({ Title = _sdec9f2("0i8xxjP18Q=="), Icon = _sdec9f2("7IPn1Cis/c5Qp71wAcGxN9HccBSEykc=") }),
    Fondos = TrollSection:Tab({ Title = _sdec9f2("2YPl0TXl"), Icon = _sdec9f2("7IPn1Cis99pPorsvFoOnPZCK") }),
    Emotes = TrollSection:Tab({ Title = _sdec9f2("2oHkwT/l"), Icon = _sdec9f2("7IPn1Cis9dZMpLdwCdurPIXDPh+ZxU+xnKWf6JU=") }),
    Items = TrollSection:Tab({ Title = _sdec9f2("1pju2Ck="), Icon = _sdec9f2("7IPn1Cis88lMubBwHNqkINGMMhqP") }),
    Com = TrollSection:Tab({ Title = _sdec9f2("3IPmwDT/9NpH"), Icon = _sdec9f2("7IPn1Cis89NCuvMxBsCgf56BMRI=") }),
    Owners = OwnersSection:Tab({ Title = _sdec9f2("0Jvl0Cjl"), Icon = _sdec9f2("7IPn1Cis88lMubBwDcGpNg==") }),
    Avisos = OwnersSection:Tab({ Title = _sdec9f2("3prixjXl"), Icon = _sdec9f2("7IPn1Cis49NKq7I5QtmkIJKHMxHGxEy41Q==") }),
    Update = OwnersSection:Tab({ Title = _sdec9f2("ypzv1C7z"), Icon = _sdec9f2("7IPn1Cis89dMu7pwC8GyPJCBPBLGxEy41Q==") })
}

COLORES_NEUTROS = {
    [_sdec9f2("yITiwT8=")] = true,
    [_sdec9f2("0onv3C/7sMhXobA4T8m3N4U=")] = true,
    [_sdec9f2("0onv3C/7sOhXobA4T+m3N4U=")] = true,
    [_sdec9f2("zYnq2TbvsNlPr702")] = true,
    [_sdec9f2("zYnq2TbvsPlPr702")] = true,
    [_sdec9f2("1oL4wTPi5c9KobA8A46yOpWaOA==")] = true,
    [_sdec9f2("1oL4wTPi5c9KobA8A46SOpWaOA==")] = true,
    [_sdec9f2("2ITkxi6298lGtw==")] = true,
    [_sdec9f2("2ITkxi6218lGtw==")] = true,
}

function esColorVerde(c)
    if typeof(c) ~= _sdec9f2("3IPn2iil") then return false end
    return c.G >= 0.55 and c.G > c.R and c.G > c.B and (c.G - c.R) >= 0.15 and (c.G - c.B) >= 0.15
end

function guiTieneVerde(obj)
    if not obj then return false end
    local okBg, bg = pcall(function() return obj.BackgroundColor3 end)
    if okBg and bg and esColorVerde(bg) then return true end
    if obj:IsA(_sdec9f2("y4nzwRb38t5P")) or obj:IsA(_sdec9f2("y4nzwRjj5M9MoA==")) or obj:IsA(_sdec9f2("y4nzwRj56A==")) then
        local okT, tc = pcall(function() return obj.TextColor3 end)
        if okT and tc and esColorVerde(tc) then return true end
    end
    if obj:IsA(_sdec9f2("1oHq0j/a8dlGog==")) or obj:IsA(_sdec9f2("1oHq0j/U5c9XobA=")) then
        local okI, ic = pcall(function() return obj.ImageColor3 end)
        if okI and ic and esColorVerde(ic) then return true end
    end
    return false
end

function contenedorTieneVerde(container)
    if not container then return false end
    for _, desc in ipairs(container:GetDescendants()) do
        if desc:IsA(_sdec9f2("2Jni+jj89dhX")) and guiTieneVerde(desc) then
            return true
        end
        if desc:IsA(_sdec9f2("14Xs3Tb/99NX")) then
            if esColorVerde(desc.FillColor) or esColorVerde(desc.OutlineColor) then
                return true
            end
        end
        if desc:IsA(_sdec9f2("z435wTP1/N5mo7cpG8u3")) then
            local ok, cs = pcall(function() return desc.Color end)
            if ok and cs then
                local c0 = cs.Keypoints and cs.Keypoints[1] and cs.Keypoints[1].Value
                if c0 and esColorVerde(c0) then return true end
            end
        end
        if desc:IsA(_sdec9f2("z4Pi2y7a+dxLug==")) or desc:IsA(_sdec9f2("zJzkwRb/99NX")) then
            local ok, c = pcall(function() return desc.Color end)
            if ok and esColorVerde(c) then return true end
        end
        if desc:IsA(_sdec9f2("3YXn2Tj58clHias0")) then
            for _, sub in ipairs(desc:GetDescendants()) do
                if sub:IsA(_sdec9f2("2Jni+jj89dhX")) and guiTieneVerde(sub) then return true end
            end
        end
    end
    return false
end

marcaAliadoCache = {}
MARCA_CACHE_TTL = 1.0

function invalidarMarcaAliado(targetPlayer)
    if targetPlayer then marcaAliadoCache[targetPlayer] = nil end
end

ATTRS_ALIADO = {
    _sdec9f2("1p/K2Tbv"),_sdec9f2("3oDnzA=="),_sdec9f2("3oDnzBf34tBGvA=="),_sdec9f2("9p/K2Tbv"),_sdec9f2("9p/U1Db66Q=="),_sdec9f2("/oDnzA=="),
    _sdec9f2("y4nq2Df35N4="),_sdec9f2("9p/f0Dv7/dpXqw=="),_sdec9f2("9p/UwT/3/dZCurs="),_sdec9f2("1p/f0Dv7/dpXqw=="),
    _sdec9f2("2Z7i0DTy/MI="),_sdec9f2("9p/NxzPz/t9Ptw=="),_sdec9f2("1p/NxzPz/t9Ptw=="),_sdec9f2("9p/U0yj/9dVHoqc=")
}

function tieneMarcaAliado(targetPlayer)
    if not targetPlayer then return false end
    local now = os.clock()
    local cached = marcaAliadoCache[targetPlayer]
    if cached and (now - cached.time) < MARCA_CACHE_TTL then
        return cached.value
    end

    local resultado = false
    local char = targetPlayer.Character

    for _, attrName in ipairs(ATTRS_ALIADO) do
        local v1 = targetPlayer:GetAttribute(attrName)
        if v1 == true or v1 == _sdec9f2("657+0A==") or v1 == _sdec9f2("3oDnzA==") or v1 == _sdec9f2("/oDnzA==") then
            resultado = true; break
        end
        if char then
            local v2 = char:GetAttribute(attrName)
            if v2 == true or v2 == _sdec9f2("657+0A==") or v2 == _sdec9f2("3oDnzA==") or v2 == _sdec9f2("/oDnzA==") then
                resultado = true; break
            end
        end
    end

    if not resultado then
        local myAttr = player:GetAttribute(_sdec9f2("y4nq2A==")) or player:GetAttribute(_sdec9f2("64nq2A=="))
        local otherAttr = targetPlayer:GetAttribute(_sdec9f2("y4nq2A==")) or targetPlayer:GetAttribute(_sdec9f2("64nq2A=="))
        if myAttr ~= nil and otherAttr ~= nil and myAttr ~= _sdec9f2("") and otherAttr ~= _sdec9f2("") and myAttr == otherAttr then
            resultado = true
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild(_sdec9f2("14nq0Q=="))
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA(_sdec9f2("3YXn2Tj58clHias0")) and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA(_sdec9f2("14Xs3Tb/99NX")) and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
                if child:IsA(_sdec9f2("3pj/1Dn+/d5Nug==")) and contenedorTieneVerde(child) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local hrp = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
        if hrp then
            for _, child in ipairs(hrp:GetChildren()) do
                if child:IsA(_sdec9f2("3YXn2Tj58clHias0")) and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA(_sdec9f2("3pj/1Dn+/d5Nug==")) and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA(_sdec9f2("14Xs3Tb/99NX")) and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA(_sdec9f2("14Xs3Tb/99NX")) then
                if esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild(_sdec9f2("14nq0Q=="))
        local hrp = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
        if head and contenedorTieneVerde(head) then resultado = true end
        if not resultado and hrp and contenedorTieneVerde(hrp) then resultado = true end
    end

    marcaAliadoCache[targetPlayer] = { value = resultado, time = now }
    return resultado
end

function isEnemy(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end

    if tieneMarcaAliado(targetPlayer) then return false end

    if not teamCheckEnabled then return true end

    local myColorName = player.TeamColor and player.TeamColor.Name or _sdec9f2("yITiwT8=")
    local otherColorName = targetPlayer.TeamColor and targetPlayer.TeamColor.Name or _sdec9f2("yITiwT8=")
    local myColorNeutral = COLORES_NEUTROS[myColorName] == true
    local otherColorNeutral = COLORES_NEUTROS[otherColorName] == true
    if not myColorNeutral and not otherColorNeutral then
        if player.TeamColor == targetPlayer.TeamColor then
            return false
        else
            return true
        end
    end

    if player.Team ~= nil and targetPlayer.Team ~= nil then
        if player.Team == targetPlayer.Team then return false end
        return true
    end

    local myAttr = player:GetAttribute(_sdec9f2("y4nq2A==")) or player:GetAttribute(_sdec9f2("64nq2A=="))
    local otherAttr = targetPlayer:GetAttribute(_sdec9f2("y4nq2A==")) or targetPlayer:GetAttribute(_sdec9f2("64nq2A=="))
    if myAttr ~= nil and otherAttr ~= nil and myAttr ~= _sdec9f2("") and otherAttr ~= _sdec9f2("") then
        return myAttr ~= otherAttr
    end

    return true
end

function esCompaneroDeEquipo(targetPlayer)
    if not targetPlayer or targetPlayer == player then return true end

    local myColor = player.TeamColor
    local otherColor = targetPlayer.TeamColor
    if myColor and otherColor then
        local myName = myColor.Name
        local otherName = otherColor.Name
        local myNeutral = COLORES_NEUTROS[myName] == true
        local otherNeutral = COLORES_NEUTROS[otherName] == true
        if not myNeutral and not otherNeutral then
            return myColor == otherColor
        end
    end

    if player.Team and targetPlayer.Team then
        return player.Team == targetPlayer.Team
    end

    local myAttr = player:GetAttribute(_sdec9f2("y4nq2A==")) or player:GetAttribute(_sdec9f2("64nq2A=="))
    local otherAttr = targetPlayer:GetAttribute(_sdec9f2("y4nq2A==")) or targetPlayer:GetAttribute(_sdec9f2("64nq2A=="))
    if myAttr and otherAttr and myAttr ~= _sdec9f2("") and otherAttr ~= _sdec9f2("") then
        return myAttr == otherAttr
    end

    return false
end

function estaEnLobby()
    local char = player.Character
    if not char then return true end
    if char:FindFirstChildOfClass(_sdec9f2("2YP51j/Q+d5Pqg==")) then return true end
    if player.Team then
        local tName = string.lower(player.Team.Name)
        if string.find(tName, _sdec9f2("84Pp1yM=")) or string.find(tName, _sdec9f2("7Jzu1i735A==")) or string.find(tName, _sdec9f2("+p/70Dni8d9MvA==")) or string.find(tName, _sdec9f2("8onlwA==")) or string.find(tName, _sdec9f2("+4nq0Q==")) then
            return true
        end
    end
    return false
end

function IsInMatchStrict()
    local gui = player:FindFirstChild(_sdec9f2("z4DqzD/k185K"))
    if not gui then return false end
    local main = gui:FindFirstChild(_sdec9f2("0o3i2w==")) or gui

    local gameFrame = main:FindFirstChild(_sdec9f2("0o3i2x33/d5lvL8wCg=="))
    if not gameFrame or not gameFrame.Visible then return false end

    local score = gameFrame:FindFirstChild(_sdec9f2("1oLs1Dfzw9hMvLs="))
    local timer = score and score:FindFirstChild(_sdec9f2("y4Xm0Cg="))
    if not timer then return false end
    if not (timer:IsA(_sdec9f2("y4nzwRb38t5P")) or timer:IsA(_sdec9f2("y4nzwRjj5M9MoA==")) or timer:IsA(_sdec9f2("y4nzwRj56A=="))) then
        return false
    end

    local txt = tostring(timer.Text or _sdec9f2("")):gsub(_sdec9f2("up8="), _sdec9f2(""))
    if txt == _sdec9f2("") then return false end
    if string.find(txt, _sdec9f2("sg==")) then return false end
    if txt == _sdec9f2("r9a7hQ==") or txt == _sdec9f2("r9yxhWo=") or txt == _sdec9f2("r9a7") then return false end

    return txt:match(_sdec9f2("wcnvnmCz9J5H6g==")) ~= nil
end

function IsInMatchOrLoading()
    local gui = player:FindFirstChild(_sdec9f2("z4DqzD/k185K"))
    if not gui then return false end
    local main = gui:FindFirstChild(_sdec9f2("0o3i2w==")) or gui
    local gameFrame = main:FindFirstChild(_sdec9f2("0o3i2x33/d5lvL8wCg=="))
    if not gameFrame or not gameFrame.Visible then return false end

    local gameAttr = player:GetAttribute(_sdec9f2("2I3m0A=="))
    if gameAttr == nil or gameAttr == _sdec9f2("") then return false end

    return true
end

function esEnemigoValido(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end
    if not isEnemy(targetPlayer) then return false end
    local char = targetPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not hum or hum.Health <= 0 then return false end
    if char:FindFirstChildOfClass(_sdec9f2("2YP51j/Q+d5Pqg==")) then return false end
    if targetPlayer.Team then
        local tName = string.lower(targetPlayer.Team.Name)
        if string.find(tName, _sdec9f2("84Pp1yM=")) or string.find(tName, _sdec9f2("7Jzu1i735A==")) or string.find(tName, _sdec9f2("+p/70Dni8d9MvA==")) or string.find(tName, _sdec9f2("8onlwA==")) or string.find(tName, _sdec9f2("+4nq0Q==")) then
            return false
        end
    end
    return true
end

function esCuchillo(item)
    if not item or not item:IsA(_sdec9f2("y4Pk2Q==")) then return false end
    if item:FindFirstChild(_sdec9f2("zIDqxjI=")) or item:FindFirstChild(_sdec9f2("zIDqxjLF5NpRug==")) then return true end
    local nombre = string.lower(item.Name)
    if string.find(nombre, _sdec9f2("9ILi0z8=")) or string.find(nombre, _sdec9f2("/Jno3TP6/NQ=")) or string.find(nombre, _sdec9f2("+43s0j/k")) then return true end
    return false
end

function esPistola(item)
    if not item or not item:IsA(_sdec9f2("y4Pk2Q==")) then return false end
    if item:FindFirstChild(_sdec9f2("y4T52i0="), true) or item:FindFirstChild(_sdec9f2("1ILi0z/V/NJGoKo="), true) or item:FindFirstChild(_sdec9f2("1ILi0z/F9clVq6w="), true) then return false end
    if esCuchillo(item) then return false end
    local nombre = string.lower(item.Name)
    local ignorar = {_sdec9f2("/IPm1zvi"), _sdec9f2("+YX4wQ=="), _sdec9f2("6I3n2T/i"), _sdec9f2("74Tk2z8="), _sdec9f2("75nl1jI="), _sdec9f2("/YPk2Dj56A=="), _sdec9f2("7Y3v3DU="), _sdec9f2("9ILi0z8="), _sdec9f2("/YDq0T8="), _sdec9f2("/Jno3TP6/NQ="), _sdec9f2("+43s0j/k"), _sdec9f2("9Jnl1DM="), _sdec9f2("7Jvkxz4="), _sdec9f2("64Py"), _sdec9f2("9ZnswD/i9Q=="), _sdec9f2("74Xxzzs="), _sdec9f2("/Zn50j/k"), _sdec9f2("64nv0SM="), _sdec9f2("/Y3n2TX5/g=="), _sdec9f2("+57i2zE="), _sdec9f2("+YPk0Q=="), _sdec9f2("+4nn0C7z")}
    for _, palabra in ipairs(ignorar) do if string.find(nombre, palabra) then return false end end
    return true
end

function obtenerPistola()
    local char = player.Character
    if not char then return nil end
    local backpack = player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A="))
    if char then for _, item in ipairs(char:GetChildren()) do if esPistola(item) then return item end end end
    if backpack then for _, item in ipairs(backpack:GetChildren()) do if esPistola(item) then return item end end end
    return nil
end

function estaRecargando(arma)
    if not arma or not arma:IsA(_sdec9f2("y4Pk2Q==")) then return false end

    for _, name in ipairs({_sdec9f2("zYnn2jvy+dVE"), _sdec9f2("1p/Z0Db58d9KoLk="), _sdec9f2("7Ynn2jvy+dVE"), _sdec9f2("9p/Z0Db58d9KoLk="), _sdec9f2("zYnn2jvy"), _sdec9f2("7Ynn2jvy")}) do
        local v = arma:GetAttribute(name)
        if v == true or v == _sdec9f2("657+0A==") then return true end
    end

    for _, child in ipairs(arma:GetChildren()) do
        if child:IsA(_sdec9f2("3YPk2Qz3/M5G")) and child.Value == true then
            local n = string.lower(child.Name)
            if string.find(n, _sdec9f2("7Ynn2jvy")) or string.find(n, _sdec9f2("7Yno1Cjx")) then
                return true
            end
        end
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if hum then
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            local animId = track.Animation and track.Animation.AnimationId or _sdec9f2("")
            if string.find(string.lower(animId), _sdec9f2("7Ynn2jvy")) then
                return true
            end
        end
    end

    for _, s in ipairs(arma:GetDescendants()) do
        if s:IsA(_sdec9f2("zIP+2z4=")) and s.Playing then
            local n = string.lower(s.Name)
            if string.find(n, _sdec9f2("7Ynn2jvy")) or string.find(n, _sdec9f2("7Yno1Cjx")) then
                return true
            end
        end
    end

    return false
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end)
Players.PlayerRemoving:Connect(function(p) invalidarMarcaAliado(p) end)
player.CharacterAdded:Connect(function() for p in pairs(marcaAliadoCache) do marcaAliadoCache[p] = nil end end)

ConnectionManager = {}
ConnectionManager.__index = ConnectionManager

function ConnectionManager.new() return setmetatable({ Items = {} }, ConnectionManager) end
function ConnectionManager:Add(task) self.Items[#self.Items + 1] = task; return task end
function ConnectionManager:Cleanup()
    for i = #self.Items, 1, -1 do
        local item = self.Items[i]
        self.Items[i] = nil
        local t = typeof(item)
        if t == _sdec9f2("za7T5jnk+ctXjbEzAcumJpWBMw==") then pcall(function() item:Disconnect() end)
        elseif t == _sdec9f2("1oL4wTv4894=") then pcall(function() item:Destroy() end)
        elseif t == _sdec9f2("+Znl1i7//9U=") then pcall(item) end
    end
end


hitboxCajas = setmetatable({}, { __mode = _sdec9f2("9A==") })

function limpiarHitboxChar(char)
    if not char then return end
    local caja = hitboxCajas[char]
    if caja then
        if caja.Parent then pcall(function() caja:Destroy() end) end
        hitboxCajas[char] = nil
    end
end

function limpiarHitboxes()
    for _, p in ipairs(Players:GetPlayers()) do
        limpiarHitboxChar(p.Character)
    end
    table.clear(hitboxCajas)
end

function crearHitbox(char, size, inv, color, nombre)
    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    if not hrp then return nil end
    local caja = Instance.new(_sdec9f2("z435wQ=="))
    caja.Name = nombre or _sdec9f2("3Jnuxyr5")
    caja.Size = Vector3.new(size, size * 1.35, size)
    caja.Transparency = inv and 1 or 0.5
    caja.Color = color or Color3.fromRGB(255, 0, 0)
    caja.Material = Enum.Material.SmoothPlastic
    caja.CanCollide = false
    caja.CanTouch = false
    caja.CanQuery = true
    caja.Massless = true
    caja.CastShadow = false
    caja.Anchored = false
    caja.CFrame = hrp.CFrame
    caja.Parent = char

    local weld = Instance.new(_sdec9f2("yInn0Rn5/shXvL80Ado="))
    weld.Part0 = hrp
    weld.Part1 = caja
    weld.Parent = caja

    hitboxCajas[char] = caja
    return caja
end

task.spawn(function()
    while task.wait(0.2) do
        if not (hitboxEnabled or hitboxBigEnabled) then
            if next(hitboxCajas) then limpiarHitboxes() end
            continue
        end

        if not IsInMatchStrict() then continue end

        local usarGrande = hitboxBigEnabled
        local size = usarGrande and hitboxBigSize or hitboxSize
        local inv = usarGrande and hitboxBigInvisible or hitboxInvisible
        local col = usarGrande and hitboxBigColor or hitboxColor

        for _, p in ipairs(Players:GetPlayers()) do
            local c = p.Character
            if c then
                if p ~= player and esEnemigoValido(p) then
                    local caja = hitboxCajas[c]
                    if not caja or not caja.Parent then
                        caja = crearHitbox(c, size, inv, col, hitboxNombre)
                    end
                    if caja then
                        local tamano = Vector3.new(size, size * 1.35, size)
                        if caja.Size ~= tamano then pcall(function() caja.Size = tamano end) end
                        local trans = inv and 1 or 0.5
                        if caja.Transparency ~= trans then pcall(function() caja.Transparency = trans end) end
                        if caja.Color ~= col then pcall(function() caja.Color = col end) end
                        if caja.Name ~= hitboxNombre then pcall(function() caja.Name = hitboxNombre end) end
                    end
                elseif hitboxCajas[c] then
                    limpiarHitboxChar(c)
                end
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    limpiarHitboxChar(p.Character)
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterRemoving:Connect(function() limpiarHitboxChar(p.Character) end)
end)

PadZoneConfig = {
    [_sdec9f2("zYXs3S62wNdCurgyHcO2")] = {
        [_sdec9f2("rpq6")] = { ZoneName = _sdec9f2("z43v7zX49Yo="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("rZq5")] = { ZoneName = _sdec9f2("z43v7zX49Yk="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("rJq4")] = { ZoneName = _sdec9f2("z43v7zX49Yg="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("q5q/")] = { ZoneName = _sdec9f2("z43v7zX49Y8="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") }
    },
    [_sdec9f2("04ntwXrG/NpXqLEvAt0=")] = {
        [_sdec9f2("rpq6")] = { ZoneName = _sdec9f2("z43v7zX49Y4="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("rZq5")] = { ZoneName = _sdec9f2("z43v7zX49Y0="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("rJq4")] = { ZoneName = _sdec9f2("z43v7zX49Yw="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") },
        [_sdec9f2("q5q/")] = { ZoneName = _sdec9f2("z43v7zX49YM="), MainPad = _sdec9f2("z43vhA=="), AltPad = _sdec9f2("z43vhw==") }
    }
}

AutoTeleportMainAlt = {}
AutoTeleportMainAlt.__index = AutoTeleportMainAlt

function AutoTeleportMainAlt.new()
    return setmetatable({
        Running = false, Connections = ConnectionManager.new(), Acc = 0, TickInterval = 0.5,
        ActiveRole = nil, DuelType = _sdec9f2("rpq6"), PlatformRow = _sdec9f2("zYXs3S62wNdCurgyHcO2"),
        LastTeleport = 0, LastVote = 0, LastCancel = 0,
        TeleportCooldown = 0.5, VoteCooldown = 1, CancelCooldown = 1,
        VotedMap = nil, HighlightedPad = nil, PadColors = {}, ManualHold = false,
    }, AutoTeleportMainAlt)
end

function AutoTeleportMainAlt:GetActiveRole()
    if self.ActiveRole == _sdec9f2("0o3i2w==") then return _sdec9f2("0o3i2w==") end
    if self.ActiveRole == _sdec9f2("3oD/") then return _sdec9f2("3oD/") end
    return nil
end

function AutoTeleportMainAlt:GetRoot()
    local char = player.Character
    if not char then return nil end
    local root = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    if root and root:IsA(_sdec9f2("3Y340Ar34s8=")) then return root end
    return nil
end

function AutoTeleportMainAlt:GetHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8=")) or nil
end

function AutoTeleportMainAlt:Attr(name)
    local v = player:GetAttribute(name)
    if typeof(v) == _sdec9f2("7Jj53DTx") and v ~= _sdec9f2("") then return v end
    return nil
end

function AutoTeleportMainAlt:Snapshot()
    local gameAttr = self:Attr(_sdec9f2("2I3m0A=="))
    local mapAttr = self:Attr(_sdec9f2("0o37"))
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local root = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    local alive = hum ~= nil and hum.Health > 0 and root ~= nil
    return { Game = gameAttr, Map = mapAttr, InGame = gameAttr ~= nil, InMap = gameAttr ~= nil and mapAttr ~= nil, Alive = alive }
end

function AutoTeleportMainAlt:IsOnMatch()
    local s = self:Snapshot()
    return s and s.InGame == true and s.InMap ~= true and s.Alive
end

function AutoTeleportMainAlt:IsQueued() return self:Snapshot().InGame == true end

function AutoTeleportMainAlt:ResolvePad(role)
    local rowConfig = PadZoneConfig[self.PlatformRow] or PadZoneConfig[_sdec9f2("zYXs3S62wNdCurgyHcO2")]
    local cfg = rowConfig[self.DuelType] or rowConfig[_sdec9f2("rpq6")]
    local padZones = workspace:FindFirstChild(_sdec9f2("z43v7zX49cg="))
    if not padZones then return nil end
    local zone = padZones:FindFirstChild(cfg.ZoneName)
    if not zone then return nil end
    local padName = (role == _sdec9f2("3oD/")) and cfg.AltPad or cfg.MainPad
    local holder = zone:FindFirstChild(padName)
    if not holder then return nil end
    local pad = holder:FindFirstChild(_sdec9f2("z43v"))
    if pad and pad:IsA(_sdec9f2("3Y340Ar34s8=")) then return pad end
    return nil
end

function AutoTeleportMainAlt:IsOnPad(pad)
    if not pad then return false end
    local root = self:GetRoot()
    if not root then return false end
    local rel = pad.CFrame:PointToObjectSpace(root.Position)
    local half = pad.Size / 2
    return math.abs(rel.X) <= half.X + 0.5 and math.abs(rel.Z) <= half.Z + 0.5 and rel.Y >= -(half.Y + 6) and rel.Y <= half.Y + 14
end

function AutoTeleportMainAlt:MarkPad(pad, isAlt)
    if not pad then self:UnmarkPad(); return end
    if self.HighlightedPad == pad then return end
    self:UnmarkPad()
    self.HighlightedPad = pad
    self.PadColors[pad] = { Color = pad.Color, Transparency = pad.Transparency }
    pcall(function()
        pad.Color = isAlt and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(70, 145, 255)
        pad.Transparency = 0.5
    end)
end

function AutoTeleportMainAlt:UnmarkPad()
    if self.HighlightedPad and self.PadColors[self.HighlightedPad] then
        local pad = self.HighlightedPad
        local saved = self.PadColors[pad]
        pcall(function()
            if pad.Parent then
                pad.Color = saved.Color
                pad.Transparency = saved.Transparency
            end
        end)
    end
    self.HighlightedPad = nil
end

function AutoTeleportMainAlt:FindVoteRemote()
    local pkgs = ReplicatedStorage:FindFirstChild(_sdec9f2("z43o3jvx9cg="))
    local net = pkgs and pkgs:FindFirstChild(_sdec9f2("0Yn/wjXk+9JNqQ=="))
    local r = net and net:FindFirstChild(_sdec9f2("zaqk4zXi+dVE4YgyG8s="))
    if r and r:IsA(_sdec9f2("zYnm2i7z1s5Nrao0AMA=")) then return r end
    return nil
end

function AutoTeleportMainAlt:FindVisibleMapVote()
    local pg = player:FindFirstChild(_sdec9f2("z4DqzD/k185K"))
    local main = pg and pg:FindFirstChild(_sdec9f2("0o3i2w=="))
    local mv = main and main:FindFirstChild(_sdec9f2("0o374zXi+dVE"))
    local holder = mv and mv:FindFirstChild(_sdec9f2("yYP/3DTx2NRPqrsv"))
    if not holder then return nil end
    for _, b in ipairs(holder:GetChildren()) do
        if b:IsA(_sdec9f2("1oHq0j/U5c9XobA=")) and b.Visible and b.Name ~= _sdec9f2("") then return b.Name end
    end
    return nil
end

function AutoTeleportMainAlt:VoteMap()
    local s = self:Snapshot()
    if not self:IsOnMatch() then return end
    if self.VotedMap == s.Game then return end
    local now = os.clock()
    if now - (self.LastVote or 0) < self.VoteCooldown then return end
    self.LastVote = now
    local target = self:FindVisibleMapVote()
    local rf = self:FindVoteRemote()
    if not (target and rf) then return end
    self.VotedMap = s.Game
    pcall(function() rf:InvokeServer(target) end)
end

function AutoTeleportMainAlt:FindSetStateRemote()
    local pkgs = ReplicatedStorage:FindFirstChild(_sdec9f2("z43o3jvx9cg="))
    local net = pkgs and pkgs:FindFirstChild(_sdec9f2("0Yn/wjXk+9JNqQ=="))
    local r = net and net:FindFirstChild(_sdec9f2("zamk+Dvi89MMnbspPNqkJpm+MQQ="))
    if r and r:IsA(_sdec9f2("zYnm2i7z1c1GoKo=")) then return r end
    return nil
end

function AutoTeleportMainAlt:CancelQueue()
    local now = os.clock()
    if now - (self.LastCancel or 0) < self.CancelCooldown then return end
    local ev = self:FindSetStateRemote()
    if not ev then return end
    self.LastCancel = now
    pcall(function() ev:FireServer(_sdec9f2("zanG+gzT")) end)
end

function AutoTeleportMainAlt:HideGameFrame()
    local pg = player:FindFirstChild(_sdec9f2("z4DqzD/k185K"))
    local main = pg and pg:FindFirstChild(_sdec9f2("0o3i2w=="))
    local mgf = main and main:FindFirstChild(_sdec9f2("0o3i2x33/d5lvL8wCg=="))
    if mgf and mgf:IsA(_sdec9f2("2Jni+jj89dhX")) then pcall(function() mgf.Visible = false end) end
end

function AutoTeleportMainAlt:HoldCenter()
    local hum = self:GetHumanoid()
    local root = self:GetRoot()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end

function AutoTeleportMainAlt:Teleport(pad)
    if not pad then return end
    local root = self:GetRoot()
    local hum = self:GetHumanoid()
    if not (root and hum) then return end
    pcall(function()
        root.AssemblyAngularVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        self:CancelQueue()
        self:HideGameFrame()
        hum:MoveTo(pad.Position)
    end)
end

function AutoTeleportMainAlt:Process()
    if not self.Running then return end
    local s = self:Snapshot()
    if s.InGame then
        self:UnmarkPad(); self:HoldCenter(); self:VoteMap(); return
    end
    local role = self:GetActiveRole()
    if not role then self:UnmarkPad(); return end
    local pad = self:ResolvePad(role)
    self:MarkPad(pad, role == _sdec9f2("3oD/"))
    if not pad then return end
    if self:IsOnPad(pad) then return end
    local now = os.clock()
    if not self.ManualHold and now - (self.LastTeleport or 0) < self.TeleportCooldown then return end
    self.LastTeleport = now
    self:Teleport(pad)
end

function AutoTeleportMainAlt:Kick() if self.Running then self:Process() end end

function AutoTeleportMainAlt:Start()
    if self.Running then return end
    self.Running = true
    self.Acc = 0; self.LastTeleport = 0; self.LastVote = 0; self.LastCancel = 0
    self.Connections:Add(player:GetAttributeChangedSignal(_sdec9f2("2I3m0A==")):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(player:GetAttributeChangedSignal(_sdec9f2("0o37")):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(player:GetAttributeChangedSignal(_sdec9f2("y4nq2A==")):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.Running then return end
        self.Acc = self.Acc + dt
        if self.Acc >= self.TickInterval then self.Acc = 0; self:Process() end
    end))
    self:Process()
end

function AutoTeleportMainAlt:Stop()
    if not self.Running then return end
    self.Running = false
    self.Connections:Cleanup()
    self.Connections = ConnectionManager.new()
    self:UnmarkPad()
    self.VotedMap = nil
end

AutoTeleportMainAltInstance = AutoTeleportMainAlt.new()

KILLALL_MOVE_SPEED               = 30
KILLALL_APPROACH_DISTANCE        = 2.0
KILLALL_APPROACH_TOLERANCE       = 0.35
KILLALL_SWING_INTERVAL           = 0.3
KILLALL_SAFE_GROUND_THRESHOLD    = 3
KILLALL_STICK_MAX_TIME           = 1.8
KILLALL_STICK_MAX_DISTANCE       = 20
KILLALL_VOID_PROTECTION          = 15
KILLALL_HEALTH_STALL_TIME        = 1.2
KILLALL_TARGET_GRACE_TIME        = 1.2
KILLALL_PITCH_DEGREES            = 90
KILLALL_HEIGHT_OFFSET            = 1.9
KILLALL_HIDE_DEPTH               = 4
KILLALL_HIDE_DURATION            = 0.5
KILLALL_KNIFE_RANGE_Y            = 6
KILLALL_PREDICTION_TIME          = 0.08

KILLALL_JITTER_AMPLITUDE         = 0.8
KILLALL_JITTER_SWITCH_MIN        = 0.05
KILLALL_JITTER_SWITCH_MAX        = 0.12
KILLALL_JITTER_LERP_SPEED        = 25

KILLALL_UNDERGROUND_DEPTH        = 2.5
KILLALL_UNDERGROUND_TOLERANCE    = 1.5

KILLALL_TRIGGER_RADIUS           = 5.0
KILLALL_VALIDATION_TOLERANCE     = 1.0
KILLALL_VALIDATION_FRAMES        = 3

KILLALL_MAX_TARGET_DISTANCE      = 400
KILLALL_CROSSHAIR_PRIORITY       = false
KILLALL_REQUIRE_KNIFE            = true
KILLALL_INSTANT_MODE             = false

KillAll = {}
KillAll.__index = KillAll

function KillAll.new()
    return setmetatable({
        running = false,
        connections = ConnectionManager.new(),
        savedCollisions = {},
        swingAccumulator = 0,
        safePosition = nil,
        sticking = false,
        stickingStartTime = 0,
        lastEnemyHealth = nil,
        lastHealthChangeTime = 0,
        lastTargetSeenTime = 0,
        currentTarget = nil,
        lockedTargetPlayer = nil,
        lastStickTarget = nil,
        lastStickTargetHum = nil,
        hiding = false,
        hidingUntil = 0,
        targetFloor = nil,
        targetFloorY = nil,
        lastFloorTarget = nil,
        inKnifeRangeNow = false,
        forceDescent = false,
        jitterSide = 1,
        jitterCurrent = 0,
        jitterNextSwitch = 0,
        lastSetCFrame = nil,
        validFrames = 0,
        killActivated = false,
        crossRoot = nil,
        equipAt = 0,
    }, KillAll)
end

function KillAll:DisableCollisions()
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA(_sdec9f2("3Y340Ar34s8=")) and part.CanCollide then
            if self.savedCollisions[part] == nil then
                self.savedCollisions[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end

function KillAll:RestoreCollisions()
    for part, value in pairs(self.savedCollisions) do
        if part.Parent then
            pcall(function() part.CanCollide = value end)
        end
    end
    table.clear(self.savedCollisions)
end

function KillAll:GetRoot(p)
    local char = p and p.Character
    if not char then return nil end
    local root = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    if root and root:IsA(_sdec9f2("3Y340Ar34s8=")) then return root end
    return nil
end

function KillAll:GetHumanoid(p)
    local char = p and p.Character
    return char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8=")) or nil
end

function KillAll:GetFloorY(targetRoot)
    local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local hip = hum and tonumber(hum.HipHeight) or 2
    return targetRoot.Position.Y - hip - targetRoot.Size.Y / 2
end

function KillAll:GetPlatformFloorY(targetRoot)
    if not targetRoot then return nil end
    if self.lastFloorTarget == targetRoot and self.targetFloorY then
        return self.targetFloorY
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character, targetRoot.Parent }
    local origin = targetRoot.Position + Vector3.new(0, 3, 0)
    local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)
    if result then
        self.targetFloorY = result.Position.Y
        self.lastFloorTarget = targetRoot
        return self.targetFloorY
    end
    self.targetFloorY = self:GetFloorY(targetRoot)
    self.lastFloorTarget = targetRoot
    return self.targetFloorY
end

function KillAll:IsInKnifeRange(myRoot, targetRoot)
    if not myRoot or not targetRoot then return false end
    local delta = targetRoot.Position - myRoot.Position
    local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
    local vertical = math.abs(delta.Y)
    return horizontal <= (KILLALL_APPROACH_DISTANCE + KILLALL_APPROACH_TOLERANCE) and vertical <= KILLALL_KNIFE_RANGE_Y
end

function KillAll:IsLockedTargetValid()
    local lp = self.lockedTargetPlayer
    if not lp then return false end
    if not lp.Parent then return false end
    if not esEnemigoValido(lp) then return false end
    local char = lp.Character
    if not char then return false end
    local root = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not root or not hum then return false end
    if hum.Health <= 0 then return false end
    return root
end

function KillAll:GetPredictedPos(targetRoot)
    local vel = Vector3.zero
    if targetRoot:IsA(_sdec9f2("3Y340Ar34s8=")) then
        vel = targetRoot.AssemblyLinearVelocity
    end
    vel = Vector3.new(vel.X, 0, vel.Z)
    return targetRoot.Position + vel * KILLALL_PREDICTION_TIME
end

function KillAll:GetClosestEnemy()
    local myRoot = self:GetRoot(player)
    if not myRoot then return nil end

    local lockedRoot = self:IsLockedTargetValid()
    if lockedRoot then
        if (lockedRoot.Position - myRoot.Position).Magnitude <= KILLALL_MAX_TARGET_DISTANCE then
            return lockedRoot
        end
        self.lockedTargetPlayer = nil
    end

    self.lockedTargetPlayer = nil
    self.currentTarget = nil
    self.crossRoot = nil

    local cam = workspace.CurrentCamera
    local center = cam and Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2) or Vector2.zero

    local best, bestDist, bestPlayer = nil, nil, nil
    local bestScreen, bestScreenPlayer = nil, nil, nil

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and esEnemigoValido(other) then
            local hum = self:GetHumanoid(other)
            local root = self:GetRoot(other)
            if root and hum and hum.Health > 0 then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist <= KILLALL_MAX_TARGET_DISTANCE then
                    if not bestDist or dist < bestDist then
                        best, bestDist, bestPlayer = root, dist, other
                    end
                    if KILLALL_CROSSHAIR_PRIORITY and cam then
                        local head = root.Parent and root.Parent:FindFirstChild(_sdec9f2("14nq0Q=="))
                        local probe = head and head.Position or root.Position
                        local sp, onScreen = cam:WorldToViewportPoint(probe)
                        if onScreen then
                            local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if not bestScreen or d2 < bestScreen then
                                bestScreen = d2
                                bestScreenPlayer = other
                                self.crossRoot = root
                            end
                        end
                    end
                end
            end
        end
    end

    if KILLALL_CROSSHAIR_PRIORITY and bestScreenPlayer and self.crossRoot then
        self.lockedTargetPlayer = bestScreenPlayer
        return self.crossRoot
    end

    if bestPlayer then
        self.lockedTargetPlayer = bestPlayer
    end

    return best
end

function KillAll:IsInMatch()
    return IsInMatchStrict()
end

function KillAll:ResetState()
    self.sticking = false
    self.stickingStartTime = 0
    self.lastEnemyHealth = nil
    self.lastHealthChangeTime = 0
    self.targetFloor = nil
    self.inKnifeRangeNow = false
    self.forceDescent = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false
    self:RestoreCollisions()
    local hum = self:GetHumanoid(player)
    if hum and hum.PlatformStand then
        pcall(function() hum.PlatformStand = false end)
    end
end

function KillAll:ReturnToSafePosition(myRoot)
    if not self.safePosition or not myRoot then return end
    local currentY = myRoot.Position.Y
    if currentY < (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ForceReturnToSafe(myRoot)
    if not self.safePosition or not myRoot then return end
    pcall(function()
        myRoot.CFrame = CFrame.new(self.safePosition)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:IsFallingIntoVoid(myRoot)
    if not self.safePosition or not myRoot then return false end
    return myRoot.Position.Y < (self.safePosition.Y - KILLALL_VOID_PROTECTION)
end

function KillAll:HideBelowMap()
    local myRoot = self:GetRoot(player)
    if not myRoot then return end
    local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
    local hideY = baseY - KILLALL_HIDE_DEPTH
    local currentX, currentZ = myRoot.Position.X, myRoot.Position.Z
    pcall(function()
        myRoot.CFrame = CFrame.new(currentX, hideY, currentZ)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    self.hiding = true
    self.hidingUntil = os.clock() + KILLALL_HIDE_DURATION
end

function KillAll:IsKnife(tool)
    if not (tool and tool:IsA(_sdec9f2("y4Pk2Q=="))) then return false end
    if tool:FindFirstChild(_sdec9f2("+YX50A==")) or tool:FindFirstChild(_sdec9f2("7ITkwhjz8dY=")) then return false end
    return tool:FindFirstChild(_sdec9f2("zIDqxjI=")) ~= nil or tool:FindFirstChild(_sdec9f2("zIDqxjLF5NpRug==")) ~= nil
end

function KillAll:FindKnife()
    local char = player.Character
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if self:IsKnife(child) then return child, true end
        end
    end
    local backpack = player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A="))
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            if self:IsKnife(child) then return child, false end
        end
    end
    return nil, false
end

function KillAll:EquipKnife()
    local tool, equipped = self:FindKnife()
    if not tool or equipped then return tool, equipped end
    local hum = self:GetHumanoid(player)
    if not hum then return tool, equipped end
    pcall(function() hum:EquipTool(tool) end)
    self.equipAt = os.clock() + 0.3
    return tool, true
end

function KillAll:SwingKnife(dt)
    if os.clock() < (self.equipAt or 0) then return end

    self.swingAccumulator = self.swingAccumulator + dt
    if self.swingAccumulator < KILLALL_SWING_INTERVAL then return end
    self.swingAccumulator = 0

    local tool, equipped = self:FindKnife()
    if not tool then return end

    if not equipped then
        self:EquipKnife()
        return
    end

    pcall(function() tool:Activate() end)
    task.delay(0.06, function()
        pcall(function() if tool.Parent == player.Character then tool:Deactivate() end end)
    end)
end

function KillAll:UpdateJitter(dt)
    local now = os.clock()
    if now >= self.jitterNextSwitch then
        self.jitterSide = (math.random() < 0.5) and 1 or -1
        self.jitterNextSwitch = now + KILLALL_JITTER_SWITCH_MIN + math.random() * (KILLALL_JITTER_SWITCH_MAX - KILLALL_JITTER_SWITCH_MIN)
    end
    local targetOffset = self.jitterSide * KILLALL_JITTER_AMPLITUDE
    self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * KILLALL_JITTER_LERP_SPEED, 0, 1)
end

function KillAll:CheckServerValidation(myRoot)
    if self.killActivated then return true end
    if not self.lastSetCFrame then return false end
    local desiredPos = self.lastSetCFrame.Position
    local actualPos = myRoot.Position
    local diff = (actualPos - desiredPos).Magnitude

    if diff <= KILLALL_VALIDATION_TOLERANCE then
        self.validFrames = self.validFrames + 1
        if self.validFrames >= KILLALL_VALIDATION_FRAMES then
            self.killActivated = true
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            return true
        end
    else
        self.validFrames = 0
    end
    return false
end

function KillAll:ForceUnderground(myRoot, targetRoot)
    if not myRoot or not targetRoot then return end
    local floorY = self:GetPlatformFloorY(targetRoot)
    if not floorY then return end
    local targetY = floorY - KILLALL_UNDERGROUND_DEPTH
    if myRoot.Position.Y > targetY + KILLALL_UNDERGROUND_TOLERANCE then
        pcall(function()
            myRoot.CFrame = CFrame.new(myRoot.Position.X, targetY, myRoot.Position.Z)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ApproachTarget(myRoot, targetRoot, dt)
    dt = dt or 0
    local myPos = myRoot.Position
    local targetPos = targetRoot.Position

    local deltaXZ = Vector3.new(targetPos.X - myPos.X, 0, targetPos.Z - myPos.Z)
    local hDist = deltaXZ.Magnitude

    if hDist <= KILLALL_TRIGGER_RADIUS or KILLALL_INSTANT_MODE then
        if not self.sticking then
            local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
            if dir.Magnitude < 0.05 then
                dir = Vector3.new(0, 0, 1)
            else
                dir = dir.Unit
            end

            local baseY = myPos.Y
            if KILLALL_INSTANT_MODE then
                local floorY = self:GetPlatformFloorY(targetRoot)
                if floorY then baseY = floorY - KILLALL_HEIGHT_OFFSET end
            end

            local placePos = Vector3.new(targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE, baseY, targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE)
            local lookTarget = Vector3.new(targetPos.X, baseY, targetPos.Z)
            local targetCF = CFrame.lookAt(placePos, lookTarget)

            if KILLALL_INSTANT_MODE then
                if (myPos - placePos).Magnitude > 3 then
                    self.lastSetCFrame = targetCF
                    pcall(function()
                        myRoot.CFrame = targetCF
                        myRoot.AssemblyLinearVelocity = Vector3.zero
                        myRoot.AssemblyAngularVelocity = Vector3.zero
                    end)
                end
            else
                self.lastSetCFrame = targetCF
                pcall(function()
                    myRoot.CFrame = targetCF
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                end)
            end

            if KILLALL_INSTANT_MODE or self:CheckServerValidation(myRoot) then
                self.sticking = true
                self.stickingStartTime = os.clock()
                self.lastStickTarget = targetRoot
                self.targetFloor = nil
                self.forceDescent = true
                local hum = self:GetHumanoid(targetRoot.Parent)
                self.lastEnemyHealth = hum and hum.Health or nil
                self.lastHealthChangeTime = os.clock()
                self.lastStickTargetHum = hum
                self.jitterCurrent = 0
                if KILLALL_INSTANT_MODE then
                    self.killActivated = true
                    self.swingAccumulator = KILLALL_SWING_INTERVAL
                end
            end
        end
        return
    end

    self.lastSetCFrame = nil
    self.validFrames = 0

    local dir = deltaXZ.Unit
    local perp = Vector3.new(-dir.Z, 0, dir.X)

    self:UpdateJitter(dt)

    local step = KILLALL_MOVE_SPEED * dt
    local travel = math.min(step, math.max(0, hDist - KILLALL_TRIGGER_RADIUS))

    local maxJitterByDistance = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
    local jitterFactor = math.clamp((hDist - KILLALL_TRIGGER_RADIUS) / 8, 0, 1)
    local desiredJitter = self.jitterCurrent * jitterFactor
    local actualJitter = math.clamp(desiredJitter, -maxJitterByDistance, maxJitterByDistance)

    local baseX = myPos.X + dir.X * travel
    local baseZ = myPos.Z + dir.Z * travel
    local newX = baseX + perp.X * actualJitter
    local newZ = baseZ + perp.Z * actualJitter

    local floorY = self:GetPlatformFloorY(targetRoot)
    local newY
    if floorY then
        newY = floorY - KILLALL_UNDERGROUND_DEPTH
    else
        newY = myPos.Y
    end

    local newPos = Vector3.new(newX, newY, newZ)
    local lookTarget = Vector3.new(targetPos.X, newPos.Y, targetPos.Z)
    local newCFrame = CFrame.lookAt(newPos, lookTarget)

    pcall(function()
        myRoot.CFrame = newCFrame
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CanStickToTarget(myRoot, targetRoot)
    if not targetRoot or not targetRoot.Parent then return false end

    local targetPlayer = Players:GetPlayerFromCharacter(targetRoot.Parent)
    if not targetPlayer or not esEnemigoValido(targetPlayer) then return false end

    local targetHum = targetRoot.Parent:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not targetHum or targetHum.Health <= 0 then return false end

    local distHorizontal = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(targetRoot.Position.X, 0, targetRoot.Position.Z)).Magnitude
    if distHorizontal > KILLALL_STICK_MAX_DISTANCE then return false end

    return true
end

function KillAll:StickToTarget(myRoot, targetRoot)
    local targetPos = targetRoot.Position
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local onGround  = targetHum and targetHum.FloorMaterial ~= Enum.Material.Air

    if targetRoot ~= self.lastStickTarget then
        self.lastStickTarget = targetRoot
        self.targetFloor     = nil
    end

    if onGround or not self.targetFloor then
        self.targetFloor = self:GetFloorY(targetRoot)
    end

    local myPos = myRoot.Position
    local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
    if dir.Magnitude < 0.05 then
        dir = Vector3.new(0, 0, 1)
    else
        dir = dir.Unit
    end

    local x = targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE
    local z = targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE

    local inRange = self:IsInKnifeRange(myRoot, targetRoot)
    local y
    if inRange and not self.forceDescent then
        y = myPos.Y
    else
        y = self.targetFloor - KILLALL_HEIGHT_OFFSET
        if inRange then
            self.forceDescent = false
        end
    end

    pcall(function()
        myRoot.CFrame = CFrame.new(x, y, z) * CFrame.Angles(math.rad(KILLALL_PITCH_DEGREES), 0, 0)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CheckEnemyHealth(targetRoot)
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not targetHum then return false end

    local currentHealth = targetHum.Health

    if self.lastEnemyHealth == nil then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if currentHealth < self.lastEnemyHealth then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if (os.clock() - self.lastHealthChangeTime) >= KILLALL_HEALTH_STALL_TIME then
        return true
    end

    return false
end

function KillAll:Update(dt)
    if not self:IsInMatch() then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        return
    end

    local myRoot = self:GetRoot(player)
    if not myRoot then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        return
    end

    if KILLALL_REQUIRE_KNIFE then
        local knife, equipada = self:FindKnife()
        if not knife then
            local humNoKnife = self:GetHumanoid(player)
            if humNoKnife and humNoKnife.PlatformStand then
                pcall(function() humNoKnife.PlatformStand = false end)
            end
            self.sticking = false
            self.lastStickTarget = nil
            self.inKnifeRangeNow = false
            return
        end
        if not equipada then
            self:EquipKnife()
        end
    end

    if self.lastStickTargetHum then
        local hum = self.lastStickTargetHum
        if not hum.Parent or hum.Health <= 0 then
            self:HideBelowMap()
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.lastStickTargetHum   = nil
            self.lastStickTarget      = nil
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil
            return
        end
    end

    if self.hiding then
        if os.clock() >= self.hidingUntil then
            self.hiding = false
        else
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end
    end

    if self:IsFallingIntoVoid(myRoot) then
        self:ForceReturnToSafe(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        local hum = self:GetHumanoid(player)
        if hum then
            pcall(function() hum.PlatformStand = false end)
        end
        return
    end

    local target = self:GetClosestEnemy()

    if target then
        self.currentTarget      = target
        self.lastTargetSeenTime = os.clock()
    end

    if not target then
        local justLostTarget = (os.clock() - (self.lastTargetSeenTime or 0)) < KILLALL_TARGET_GRACE_TIME
        local isUnderground  = self.safePosition and myRoot.Position.Y < (self.safePosition.Y - 2)

        if justLostTarget and isUnderground then
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end

        self:ReturnToSafePosition(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        if self.safePosition then
            local hum = self:GetHumanoid(player)
            if hum then
                pcall(function() hum.PlatformStand = false end)
            end
        end
        return
    end

    self:DisableCollisions()

    if self.lastStickTarget then
        local inRange = self:IsInKnifeRange(myRoot, self.lastStickTarget)
        if inRange and not self.inKnifeRangeNow then
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            self.inKnifeRangeNow = true
        elseif not inRange then
            self.inKnifeRangeNow = false
        end
    end

    self:SwingKnife(dt or 0)

    local hum = self:GetHumanoid(player)
    if hum and not hum.PlatformStand then
        pcall(function() hum.PlatformStand = true end)
    end

    if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
    end

    if not self.sticking and not KILLALL_INSTANT_MODE then
        self:ForceUnderground(myRoot, target)
    end

    if self.sticking then
        local lostTarget  = (target ~= self.lastStickTarget)
        local timedOut    = (os.clock() - self.stickingStartTime) > KILLALL_STICK_MAX_TIME
        local cannotStick = not self:CanStickToTarget(myRoot, target)
        local cannotKill  = self:CheckEnemyHealth(target)

        if lostTarget or timedOut or cannotStick or cannotKill then
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil

            if lostTarget then
                self.lastStickTarget = nil
            end
        else
            self:StickToTarget(myRoot, target)
            return
        end
    end

    self:ApproachTarget(myRoot, target, dt or 0)
end

function KillAll:Start()
    if self.running then return end
    self.running = true
    self.swingAccumulator      = 0
    self.sticking              = false
    self.stickingStartTime     = 0
    self.lastEnemyHealth       = nil
    self.lastHealthChangeTime  = 0
    self.lastTargetSeenTime    = 0
    self.currentTarget         = nil
    self.lockedTargetPlayer    = nil
    self.lastStickTarget       = nil
    self.lastStickTargetHum    = nil
    self.hiding                = false
    self.hidingUntil           = 0
    self.targetFloor           = nil
    self.targetFloorY          = nil
    self.lastFloorTarget       = nil
    self.inKnifeRangeNow       = false
    self.forceDescent          = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false
    self.crossRoot = nil
    self.equipAt = 0

    local myRoot = self:GetRoot(player)
    if myRoot then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { player.Character }

        local origin = myRoot.Position + Vector3.new(0, 5, 0)
        local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)

        if result then
            self.safePosition = Vector3.new(myRoot.Position.X, result.Position.Y + 3, myRoot.Position.Z)
        else
            self.safePosition = myRoot.Position
        end
    else
        self.safePosition = nil
    end

    self.connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.running then return end
        self:Update(dt)
    end))

    self.connections:Add(player.CharacterAdded:Connect(function()
        table.clear(self.savedCollisions)
        self.sticking              = false
        self.safePosition          = nil
        self.stickingStartTime     = 0
        self.lastEnemyHealth       = nil
        self.lastHealthChangeTime  = 0
        self.lastTargetSeenTime    = 0
        self.currentTarget         = nil
        self.lockedTargetPlayer    = nil
        self.lastStickTarget       = nil
        self.lastStickTargetHum    = nil
        self.hiding                = false
        self.hidingUntil           = 0
        self.targetFloor           = nil
        self.targetFloorY          = nil
        self.lastFloorTarget       = nil
        self.inKnifeRangeNow       = false
        self.forceDescent          = false
        self.jitterSide = 1
        self.jitterCurrent = 0
        self.jitterNextSwitch = 0
        self.lastSetCFrame = nil
        self.validFrames = 0
        self.killActivated = false
        self.crossRoot = nil
        self.equipAt = 0
    end))
end

function KillAll:Stop()
    if not self.running then return end

    local myRoot = self:GetRoot(player)
    if myRoot and self.safePosition then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    self.running = false
    self.connections:Cleanup()
    self.connections = ConnectionManager.new()
    self:ResetState()
    self.currentTarget      = nil
    self.lockedTargetPlayer = nil
    self.lastStickTarget    = nil
    self.lastStickTargetHum = nil
    self.hiding             = false
    self.hidingUntil        = 0
    self.inKnifeRangeNow    = false
    self.forceDescent       = false
    self.killActivated      = false
    self.targetFloorY       = nil
    self.lastFloorTarget    = nil
    self.crossRoot          = nil
end

KillAllInstance = KillAll.new()


flyEnabled = false
flySpeed = 55
flyConn = nil
flySavedCollide = {}
flyInput = { f = false, b = false, l = false, r = false, u = false, d = false }
flyButtons = {}
underButtons = {}

FLY_ACCENT = Color3.fromRGB(120, 40, 255)
UNDER_ACCENT = Color3.fromRGB(40, 120, 160)
FLY_BTN = 46
FLY_PAD = 8

flyTouchGui = Instance.new(_sdec9f2("zI/50D/4185K"))
flyTouchGui.Name = _sdec9f2("85nq6jL389B8iLIkLMGrJo6BMQU=")
flyTouchGui.ResetOnSpawn = false
flyTouchGui.DisplayOrder = 998
flyTouchGui.Parent = player:WaitForChild(_sdec9f2("z4DqzD/k185K"))

function resetBotones(registro)
    for _, reset in ipairs(registro) do pcall(reset) end
end

function makeFlyPanel(ancho, alto, posicion, accent)
    local frame = Instance.new(_sdec9f2("2Z7q2D8="))
    frame.Size = UDim2.fromOffset(ancho, alto)
    frame.Position = posicion
    frame.BackgroundColor3 = Color3.fromRGB(17, 0, 60)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = flyTouchGui
    local c = Instance.new(_sdec9f2("yqXI2ij49ck="), frame)
    c.CornerRadius = UDim.new(0, 16)
    local s = Instance.new(_sdec9f2("yqXYwSj5+94="), frame)
    s.Color = accent
    s.Thickness = 1.5
    s.Transparency = 0.2
    makeDraggable(frame, frame)

    local centro = Instance.new(_sdec9f2("2Z7q2D8="))
    centro.Name = _sdec9f2("3InlwSj5")
    centro.Size = UDim2.fromOffset(26, 26)
    centro.AnchorPoint = Vector2.new(0.5, 0.5)
    centro.Position = UDim2.fromScale(0.5, 0.5)
    centro.BackgroundColor3 = accent
    centro.BackgroundTransparency = 0.55
    centro.BorderSizePixel = 0
    centro.ZIndex = 0
    centro.Parent = frame
    local cc = Instance.new(_sdec9f2("yqXI2ij49ck="), centro)
    cc.CornerRadius = UDim.new(1, 0)

    return frame
end

function makeHoldButton(parent, simbolo, anchor, posicion, accent, registro, alPresionar, alSoltar)
    local b = Instance.new(_sdec9f2("y4nzwRjj5M9MoA=="))
    b.Size = UDim2.fromOffset(FLY_BTN, FLY_BTN)
    b.AnchorPoint = anchor
    b.Position = posicion
    b.BackgroundColor3 = accent
    b.BackgroundTransparency = 0.08
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold
    b.TextSize = 20
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = simbolo
    b.Parent = parent
    local c = Instance.new(_sdec9f2("yqXI2ij49ck="), b)
    c.CornerRadius = UDim.new(0, 12)
    local borde = Instance.new(_sdec9f2("yqXYwSj5+94="), b)
    borde.Color = Color3.fromRGB(255, 255, 255)
    borde.Thickness = 1
    borde.Transparency = 0.7

    local sostenido = false
    local function esClick(i)
        return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
    end
    local function pintar(activo)
        if activo then
            b.BackgroundColor3 = accent:Lerp(Color3.new(1, 1, 1), 0.45)
            b.BackgroundTransparency = 0.02
            borde.Transparency = 0.15
        else
            b.BackgroundColor3 = accent
            b.BackgroundTransparency = 0.08
            borde.Transparency = 0.7
        end
    end
    local function soltar()
        if not sostenido then return end
        sostenido = false
        alSoltar()
        pintar(false)
    end
    local function reset()
        sostenido = false
        alSoltar()
        pintar(false)
    end

    b.InputBegan:Connect(function(i)
        if not esClick(i) or sostenido then return end
        sostenido = true
        alPresionar()
        pintar(true)
    end)
    b.InputEnded:Connect(function(i)
        if esClick(i) then soltar() end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if esClick(i) then soltar() end
    end)

    table.insert(registro, reset)
    return b
end

flyMoveFrame = makeFlyPanel(150, 150, UDim2.new(0, 16, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyMoveFrame, _sdec9f2("fXo5"), Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.f = true end, function() flyInput.f = false end)
makeHoldButton(flyMoveFrame, _sdec9f2("fXsL"), Vector2.new(0, 0.5), UDim2.new(0, FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons,
    function() flyInput.l = true end, function() flyInput.l = false end)
makeHoldButton(flyMoveFrame, _sdec9f2("fXo9"), Vector2.new(1, 0.5), UDim2.new(1, -FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons,
    function() flyInput.r = true end, function() flyInput.r = false end)
makeHoldButton(flyMoveFrame, _sdec9f2("fXo3"), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.b = true end, function() flyInput.b = false end)

flyVertFrame = makeFlyPanel(62, 150, UDim2.new(0, 174, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyVertFrame, _sdec9f2("fUAN"), Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.u = true end, function() flyInput.u = false end)
makeHoldButton(flyVertFrame, _sdec9f2("fUAM"), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.d = true end, function() flyInput.d = false end)

underFrame = makeFlyPanel(62, 150, UDim2.new(0, 244, 0.5, -75), UNDER_ACCENT)
makeHoldButton(underFrame, _sdec9f2("fUAN"), Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), UNDER_ACCENT, underButtons,
    function() underInputUp = true end, function() underInputUp = false end)
makeHoldButton(underFrame, _sdec9f2("fUAM"), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), UNDER_ACCENT, underButtons,
    function() underInputDown = true end, function() underInputDown = false end)

function flySetCollisions(state)
    local char = player.Character
    if not char then return end
    if state then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA(_sdec9f2("3Y340Ar34s8=")) then
                if flySavedCollide[p] == nil then flySavedCollide[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    else
        for p, v in pairs(flySavedCollide) do
            if p.Parent then pcall(function() p.CanCollide = v end) end
        end
        table.clear(flySavedCollide)
    end
end

player.CharacterAdded:Connect(function()
    table.clear(flySavedCollide)
end)

function flyStop()
    if not flyEnabled then return end
    flyEnabled = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    for k in pairs(flyInput) do flyInput[k] = false end
    resetBotones(flyButtons)
    flySetCollisions(false)
    if flyMoveFrame then flyMoveFrame.Visible = false end
    if flyVertFrame then flyVertFrame.Visible = false end
    local hum = player.Character and player.Character:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if hum then pcall(function() hum.PlatformStand = false end) end
end

function flyStart()
    if flyEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not hrp or not hum then return end

    flyEnabled = true
    for k in pairs(flyInput) do flyInput[k] = false end
    resetBotones(flyButtons)
    flySetCollisions(true)
    pcall(function() hum.PlatformStand = true end)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    flyMoveFrame.Visible = true
    flyVertFrame.Visible = true

    flyConn = RunService.RenderStepped:Connect(function(dt)
        if not flyEnabled then return end
        local c = player.Character
        local r = c and c:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
        local h = c and c:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if not r or not h or h.Health <= 0 then flyStop() return end

        local cam = workspace.CurrentCamera
        local move = Vector3.zero

        if flyInput.f or UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if flyInput.b or UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if flyInput.r or UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if flyInput.l or UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end

        if not (flyInput.f or flyInput.b or flyInput.l or flyInput.r) then
            local stick = h.MoveDirection
            if stick.Magnitude > 0.05 then
                move += Vector3.new(stick.X, 0, stick.Z)
            end
        end

        if flyInput.u or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if flyInput.d or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

        if move.Magnitude > 0.05 then
            local mult = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and 2 or 1
            r.CFrame = r.CFrame + move.Unit * flySpeed * mult * dt
        end

        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        if not h.PlatformStand then h.PlatformStand = true end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA(_sdec9f2("3Y340Ar34s8=")) and p.CanCollide then p.CanCollide = false end
        end
    end)
end

player.CharacterAdded:Connect(function()
    if flyEnabled then
        task.spawn(function()
            task.wait(0.6)
            if flyEnabled then flyStart() end
        end)
    end
end)


speedOriginalWalk = setmetatable({}, { __mode = _sdec9f2("9A==") })

function speedRestaurar(char)
    char = char or player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local original = speedOriginalWalk[char]
    if hum then pcall(function() hum.WalkSpeed = original or 16 end) end
    speedOriginalWalk[char] = nil
end

RunService.Heartbeat:Connect(function(dt)
    if not speedEnabled then return end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    if not hum or not hrp or hum.Health <= 0 then return end
    if flyEnabled or underEnabled or hum.PlatformStand then return end

    if speedOriginalWalk[char] == nil then speedOriginalWalk[char] = hum.WalkSpeed end
    if hum.WalkSpeed ~= speedOriginalWalk[char] then
        hum.WalkSpeed = speedOriginalWalk[char]
    end

    local objetivo = speedValue
    if speedVariacion then
        speedVarTimer = speedVarTimer + dt
        if speedVarTimer >= 0.9 then
            speedVarTimer = 0
            speedVarActual = (math.random() * 2 - 1) * 1.5
        end
        objetivo = math.max(16, speedValue + speedVarActual)
    end

    local dir = hum.MoveDirection
    if dir.Magnitude > 0.1 then
        local extra = math.max(0, objetivo - hum.WalkSpeed)
        if extra > 0 then
            local paso = Vector3.new(dir.X, 0, dir.Z).Unit * extra * dt
            hrp.CFrame = hrp.CFrame + paso
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    speedOriginalWalk[char] = nil
    speedVarActual = 0
    speedVarTimer = 0
end)


underSavedCollide = {}

function underSetCollisions(state)
    local char = player.Character
    if not char then return end
    if state then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA(_sdec9f2("3Y340Ar34s8=")) then
                if underSavedCollide[p] == nil then underSavedCollide[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    else
        for p, v in pairs(underSavedCollide) do
            if p.Parent then pcall(function() p.CanCollide = v end) end
        end
        table.clear(underSavedCollide)
    end
end

function underDetener()
    if not underEnabled then return end
    underEnabled = false
    underInputUp = false
    underInputDown = false
    resetBotones(underButtons)
    if underConn then underConn:Disconnect(); underConn = nil end
    underSetCollisions(false)
    if underFrame then underFrame.Visible = false end
    underFloorY = nil
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if hum then pcall(function() hum.PlatformStand = false end) end
end

function underIniciar()
    if underEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not hrp or not hum then return end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    local res = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, -600, 0), params)
    underFloorY = res and res.Position.Y or (hrp.Position.Y - 6)

    underEnabled = true
    underInputUp = false
    underInputDown = false
    resetBotones(underButtons)
    underSetCollisions(true)
    pcall(function() hum.PlatformStand = true end)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    if underFrame then underFrame.Visible = true end

    underConn = RunService.Heartbeat:Connect(function(dt)
        if not underEnabled then return end
        local c = player.Character
        local r = c and c:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
        local h = c and c:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if not r or not h or h.Health <= 0 then underDetener() return end
        if not underFloorY then return end

        local paso = 0
        if underInputUp then paso = paso - 35 * dt end
        if underInputDown then paso = paso + 35 * dt end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then paso = paso - 35 * dt end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then paso = paso + 35 * dt end
        if paso ~= 0 then
            underDepth = math.clamp(underDepth + paso, 2, 500)
        end

        local mover = h.MoveDirection
        local dx, dz = 0, 0
        if mover.Magnitude > 0.1 then
            dx = mover.X * underSpeed * dt
            dz = mover.Z * underSpeed * dt
        end

        local yObjetivo = underFloorY - underDepth
        pcall(function()
            r.CFrame = CFrame.new(r.Position.X + dx, yObjetivo, r.Position.Z + dz)
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
        end)
        if not h.PlatformStand then h.PlatformStand = true end
    end)
end

player.CharacterAdded:Connect(function()
    if underEnabled then
        task.spawn(function()
            task.wait(0.8)
            if underEnabled then
                local estaba = underEnabled
                underEnabled = false
                underIniciar()
                if not estaba then underDetener() end
            end
        end)
    end
end)


structAutoEnabled = false
structManualEnabled = false
structRadius = 150
structIncludeFloors = false
structIncludeTransparent = false
structTouchDown = false
structLastTap = 0
removedStructures = {}

removedFolder = Instance.new(_sdec9f2("2YPn0T/k"))
removedFolder.Name = _sdec9f2("85nq6jL389B8nLswANigNq+aLwOI0lam1LQ=")
removedFolder.Parent = game:GetService(_sdec9f2("zYn72TP18c9Gqo0pANykNZk="))

function isStructurePart(part, myPos)
    if not part or not part:IsA(_sdec9f2("3Y340Ar34s8=")) then return false end
    if part:IsA(_sdec9f2("y4n5xzv//g==")) then return false end
    if not part.Anchored then return false end
    if not part.CanCollide then return false end
    if part.Transparency >= 0.9 and not structIncludeTransparent then return false end
    if part.Name == _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") then return false end
    if part:FindFirstChildWhichIsA(_sdec9f2("15nm1DT5+d8=")) then return false end
    if part:FindFirstAncestor(_sdec9f2("z43v7zX49cg=")) then return false end
    if part:FindFirstAncestor(_sdec9f2("zJzqwjT38tdGvZ0xBsurJg==")) then return false end

    local myChar = player.Character
    if myChar and part:IsDescendantOf(myChar) then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then return false end
    end

    if part.Size.X * part.Size.Y * part.Size.Z < 0.4 then return false end

    if not structIncludeFloors then
        if part.Size.Y <= 2.5 and (part.Size.X * part.Size.Z) >= 300 then return false end
    end

    if myPos then
        if (part.Position - myPos).Magnitude > structRadius then return false end
    end

    return true
end

function esParteEliminable(part)
    if not part or not part:IsA(_sdec9f2("3Y340Ar34s8=")) then return false end
    if part:IsA(_sdec9f2("y4n5xzv//g==")) then return false end
    if part.Name == _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") then return false end
    if part:FindFirstChildWhichIsA(_sdec9f2("15nm1DT5+d8=")) then return false end
    local myChar = player.Character
    if myChar and part:IsDescendantOf(myChar) then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then return false end
    end
    if part:FindFirstAncestor(_sdec9f2("zJzqwjT38tdGvZ0xBsurJg==")) then return false end
    if part.Size.X * part.Size.Y * part.Size.Z < 0.01 then return false end
    return true
end

isManualTarget = esParteEliminable

function removeStructure(part)
    local originalParent = part.Parent
    if not originalParent then return end
    removedStructures[part] = originalParent
    pcall(function() part.Parent = removedFolder end)
end

function destroyStructuresAround()
    local char = player.Character
    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
    if not hrp then return 0 end
    local myPos = hrp.Position
    local count = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if isStructurePart(d, myPos) then
            removeStructure(d)
            count = count + 1
        end
    end
    return count
end

function restoreStructures()
    for part, parent in pairs(removedStructures) do
        if part.Parent == removedFolder then
            pcall(function() part.Parent = parent end)
        end
    end
    table.clear(removedStructures)
end

function parteBajoElDedo(x, y)
    local ok, ray = pcall(function() return camera:ViewportPointToRay(x, y) end)
    if not ok or not ray then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character, removedFolder }
    params.IgnoreWater = true
    local resultado = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if resultado and resultado.Instance then return resultado.Instance end
    return nil
end

function destruirBajoElDedo(x, y)
    if not structManualEnabled then return end
    local part = parteBajoElDedo(x, y)
    if not part then return end
    if not isManualTarget(part) then return end
    removeStructure(part)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not structManualEnabled then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        structTouchDown = true
        destruirBajoElDedo(input.Position.X, input.Position.Y)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not structManualEnabled or not structTouchDown then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        local now = os.clock()
        if now - structLastTap < 0.06 then return end
        structLastTap = now
        destruirBajoElDedo(input.Position.X, input.Position.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        structTouchDown = false
    end
end)

task.spawn(function()
    while task.wait(0.6) do
        if not structAutoEnabled then continue end
        if not player.Character then continue end
        pcall(destroyStructuresAround)
    end
end)


martilloTool = nil
martilloPendiente = nil
martilloPendienteTime = 0
martilloHighlight = nil
martilloUltimoAviso = 0
tapInicio = nil
tapInicioTime = 0

function martilloLimpiarMarca()
    if martilloHighlight then
        pcall(function() martilloHighlight:Destroy() end)
        martilloHighlight = nil
    end
    martilloPendiente = nil
end

function martilloMarcar(part)
    martilloLimpiarMarca()
    martilloPendiente = part
    martilloPendienteTime = os.clock()
    local h = Instance.new(_sdec9f2("14Xs3Tb/99NX"))
    h.Name = _sdec9f2("85nq6jL389B8irsxCtqgH52cNg==")
    h.FillColor = Color3.fromRGB(0, 255, 130)
    h.FillTransparency = 0.65
    h.OutlineColor = Color3.fromRGB(0, 255, 130)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = part
    h.Parent = espFolder
    martilloHighlight = h
end

function martilloBorrar(part)
    if not part or not part:IsA(_sdec9f2("3Y340Ar34s8=")) then return false end
    if not isManualTarget(part) then return false end
    removeStructure(part)
    return true
end

function martilloBuscar(x, y)
    local ok, ray = pcall(function() return camera:ViewportPointToRay(x, y) end)
    if not ok or not ray then return nil end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = { player.Character, removedFolder }

    local origen = ray.Origin
    local direccion = ray.Direction

    for _ = 1, 5 do
        local resultado = workspace:Raycast(origen, direccion * 1200, params)
        if not resultado then return nil end
        local inst = resultado.Instance
        if isManualTarget(inst) then return inst end
        params.FilterDescendantsInstances = { player.Character, removedFolder, inst }
        origen = resultado.Position + direccion.Unit * 0.15
    end

    return nil
end

function martilloTocar(x, y)
    local char = player.Character
    if not char or not char:FindFirstChild(_sdec9f2("+4nn0C7z")) then return end

    local parte = martilloBuscar(x, y)
    if not parte then
        local ahora = os.clock()
        if ahora - martilloUltimoAviso > 1.5 then
            martilloUltimoAviso = ahora
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("3oRIGHr4/5tLr6d9Ac+hM9yfKBPLxEymw6aCqg=="))
        end
        return
    end

    if martilloPendiente == parte and (os.clock() - martilloPendienteTime) <= 3 then
        martilloBorrar(parte)
        martilloLimpiarMarca()
    else
        martilloMarcar(parte)
    end
end

function martilloConstruir()
    local tool = Instance.new(_sdec9f2("y4Pk2Q=="))
    tool.Name = _sdec9f2("+4nn0C7z")
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    tool.ToolTip = _sdec9f2("y4Po1Hry/8gDuLs+Ct3lJ5KPfQaK1EawkbeR9pC0yi7Bxf96j5A=")

    local handle = Instance.new(_sdec9f2("z435wQ=="))
    handle.Name = _sdec9f2("143l0Tbz")
    handle.Size = Vector3.new(0.4, 0.4, 2.2)
    handle.Color = Color3.fromRGB(120, 120, 130)
    handle.Material = Enum.Material.Metal
    handle.CanCollide = false
    handle.CanTouch = false
    handle.CanQuery = false
    handle.Massless = true
    handle.Parent = tool

    local head = Instance.new(_sdec9f2("z435wQ=="))
    head.Name = _sdec9f2("3I3p0CD3")
    head.Size = Vector3.new(1.1, 0.7, 0.65)
    head.Color = Color3.fromRGB(65, 65, 75)
    head.Material = Enum.Material.DiamondPlate
    head.CanCollide = false
    head.CanTouch = false
    head.CanQuery = false
    head.Massless = true
    head.CFrame = handle.CFrame * CFrame.new(0, 0, -1.05)
    head.Parent = tool

    local weld = Instance.new(_sdec9f2("yInn0Rn5/shXvL80Ado="))
    weld.Part0 = handle
    weld.Part1 = head
    weld.Parent = head

    tool.GripPos = Vector3.new(0, 0, -0.35)

    return tool
end

function darMartillo()
    local char = player.Character
    if char and char:FindFirstChild(_sdec9f2("+4nn0C7z")) then return true end
    local bp = player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A="))
    if bp and bp:FindFirstChild(_sdec9f2("+4nn0C7z")) then return true end
    if not bp then return false end
    local tool = martilloConstruir()
    tool.Parent = bp
    martilloTool = tool
    return true
end

function quitarMartillo()
    martilloLimpiarMarca()
    local char = player.Character
    if char then
        local t = char:FindFirstChild(_sdec9f2("+4nn0C7z"))
        if t then pcall(function() t:Destroy() end) end
    end
    local bp = player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A="))
    if bp then
        local t = bp:FindFirstChild(_sdec9f2("+4nn0C7z"))
        if t then pcall(function() t:Destroy() end) end
    end
    martilloTool = nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then return end
    tapInicio = input.Position
    tapInicioTime = os.clock()
end)

UserInputService.InputEnded:Connect(function(input)
    if not (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then return end
    if not tapInicio then return end
    local duracion = os.clock() - tapInicioTime
    local movido = (input.Position - tapInicio).Magnitude
    tapInicio = nil
    if duracion > 0.4 or movido > 18 then return end
    martilloTocar(input.Position.X, input.Position.Y)
end)

player.CharacterAdded:Connect(function()
    martilloLimpiarMarca()
end)

Tabs.Inicio:Section({ Title = _sdec9f2("z4n5xjX48ddKtL8+Bm12PA=="), Icon = _sdec9f2("7IPn1Cis4NpPq6opCoOnPZCK") })

UIElements.TogRainbow = Tabs.Inicio:Toggle({
    Title = _sdec9f2("yy8mwS/6/5tivL0yrAO3O48="),
    Desc = _sdec9f2("2oCr2zX78slG7pIoDo6tM5+FfRWKy0G90OeU4dH3xy3cxb57lpAGIeaHGbO2Qi6+93aUupy2xrbU+wWI06F2kfV5Dw=="),
    Value = true,
    Callback = function(v) rainbowEnabled = v end
})

Tabs.Inicio:Section({ Title = _sdec9f2("z4n50zP6sN9Gov4XGsmkNpOc"), Icon = _sdec9f2("7IPn1Cis5chGvPM/AMKh") })

execName = _sdec9f2("24n41jX4/9hKqrE=")
pcall(function() execName = identifyexecutor and identifyexecutor() or _sdec9f2("24n41jX4/9hKqrE=") end)

Tabs.Inicio:Paragraph({
    Title = _sdec9f2("yp/+1Cj//4ED") .. player.DisplayName,
    Desc = _sdec9f2("yp/+1Cj//4EDjg==") .. player.Name .. _sdec9f2("laXPj3o=") .. player.UserId .. _sdec9f2("lanv1D629N4Dor99DNugPIiPZ1Y=") .. player.AccountAge .. _sdec9f2("v4hIGDvl"),
    Image = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72YPAKK1Gux0KOj7J7gjijXig==") .. player.UserId .. _sdec9f2("uZu2gWimttMe+uxt"),
    ImageSize = 48
})

Tabs.Inicio:Paragraph({ Title = _sdec9f2("zIX4wT/78Q=="), Desc = _sdec9f2("2obu1i/i/8kDr70pGs+paNw=") .. execName })

Tabs.Inicio:Paragraph({
    Title = _sdec9f2("3IPmwDT/9NpH"),
    Desc = _sdec9f2("3o//3Cz544ED/O5uVw=="),
    Image = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbBvMOnmnCAjq0w18NAd62VSvPhUm24vjDDqg=="),
    ImageSize = 32
})

Tabs.Inicio:Section({ Title = _sdec9f2("1oLt2ij78dhKDW0zT8qgPty9OASdz0e7ww=="), Icon = _sdec9f2("7IPn1Cis495RuLsvQsyqPpg=") })

gameNameStr = _sdec9f2("24n41jX4/9hKqrE=")
pcall(function() gameNameStr = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

Tabs.Inicio:Paragraph({
    Title = _sdec9f2("1Znu0jW20dhXu78x"),
    Desc = gameNameStr .. _sdec9f2("lbzn1DnzsPJn9P4=") .. game.PlaceId,
    Image = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gaLuPMBOixUy6l66UuZb1xSSd8P9lhrgUYvzfRvLjRCPtsjHB"),
    ImageSize = 48
})

task.wait()

Tabs.Aim:Section({ Title = _sdec9f2("3pn/2nrF+NRMug=="), Icon = _sdec9f2("7IPn1Cis5NpRqbspQsyqPpg=") })

UIElements.TogAutoShoot = Tabs.Aim:Toggle({
    Title = _sdec9f2("3pn/2nrF+NRMuv51IcG3P52CfVvL5UK21L2Rq6X72jLcng=="),
    Desc = _sdec9f2("24X4xTvk8ZtCu6oyAm1kJpWNPBuOyFexkaacpIX72jLcl/EogJASIfGDV7S6DGu24mid+5jx"),
    Callback = function(Value)
        autoShootEnabled = Value
        if not Value and not autoShootAgresivoEnabled then getgenv().lua_hack_TargetPart = nil end
    end
})

UIElements.TogAutoShootAgr = Tabs.Aim:Toggle({
    Title = _sdec9f2("3pn/2nrF+NRMuv51Lsm3N4+HKxnLiwOc2LOS64m06y7ex/Jtl5BZ"),
    Desc = _sdec9f2("24X4xTvk8ZtC7r0oDsK0J5WLL1abZY6s1KvQ8pjnwSPf0r5shp1QJ/6HBbe8Qi+17ySU9I+ywL3eoQ=="),
    Callback = function(Value)
        autoShootAgresivoEnabled = Value
        if not Value and not autoShootEnabled then getgenv().lua_hack_TargetPart = nil end
    end
})

UIElements.DropAutoShootPart = Tabs.Aim:Dropdown({
    Title = _sdec9f2("y4350j/iqptzr6wpCo6hN5DOPgOO1FO7"),
    Values = { _sdec9f2("3I3p0CD3"), _sdec9f2("y4P5xjU="), _sdec9f2("3Jnuxyr5sPhMo64xCtqq") },
    Value = _sdec9f2("3I3p0CD3"),
    Callback = function(Value) autoShootTargetPart = Value end
})

equipGunEnabled = false

UIElements.TogEquipGun = Tabs.Aim:Toggle({
    Title = _sdec9f2("2p3+3Cr34ptTp60pAMKk"),
    Desc = _sdec9f2("2p3+3Cr3sMngb640C8+oN5KaOFaHxwOk2LSE6531hg=="),
    Value = false,
    Callback = function(Value)
        equipGunEnabled = Value
    end
})

task.spawn(function()
    local gunRayParams = RaycastParams.new()
    gunRayParams.FilterType = Enum.RaycastFilterType.Exclude

    while task.wait(0.1) do
        if not equipGunEnabled then continue end
        if not IsInMatchStrict() then continue end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if not char or not hum then continue end
        if hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
        local head = char:FindFirstChild(_sdec9f2("14nq0Q=="))
        if not hrp then continue end
        local originPos = head and head.Position or hrp.Position

        local hayEnemigoVisible = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and esEnemigoValido(p) then
                local pChar = p.Character
                if pChar then
                    local targetPart = pChar:FindFirstChild(_sdec9f2("14nq0Q=="))
                        or pChar:FindFirstChild(_sdec9f2("ypz70CjC/8lQoQ=="))
                        or pChar:FindFirstChild(_sdec9f2("y4P5xjU="))
                        or pChar:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
                    if targetPart and targetPart:IsA(_sdec9f2("3Y340Ar34s8=")) then
                        gunRayParams.FilterDescendantsInstances = { char, pChar }
                        local result = workspace:Raycast(originPos, targetPart.Position - originPos, gunRayParams)
                        if not result and IsInMatchStrict() then
                            hayEnemigoVisible = true
                            break
                        end
                    end
                end
            end
        end

        if not hayEnemigoVisible then continue end

        local pistola = obtenerPistola()
        if not pistola then continue end

        char = player.Character
        hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if not char or not hum then continue end
        pistola = obtenerPistola()
        if not pistola then continue end

        if pistola.Parent ~= char then
            pcall(function() hum:EquipTool(pistola) end)
        end

        task.wait(0.35)

        char = player.Character
        hum = char and char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if char and hum then
            pcall(function() hum:UnequipTools() end)
        end

        task.wait(1.9)
    end
end)

Tabs.Aim:Space()
Tabs.Aim:Divider()
Tabs.Aim:Space()

Tabs.Aim:Section({ Title = _sdec9f2("zIXn0DTisPpKo/52T+iqJA=="), Icon = _sdec9f2("7IPn1Cis4tpHr6xwDcGpNg==") })

UIElements.TogSilentAimManual = Tabs.Aim:Toggle({
    Title = _sdec9f2("zIXn0DTisPpKow=="),
    Desc = _sdec9f2("zYnv3Cj/994Dor8uT8ykPp2dfReHhka61KqZ4566"),
    Callback = function(Value)
        silentAimManualEnabled = Value
        if not Value and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().lua_hack_TargetPart = nil end
    end
})

UIElements.DropSilentAimPart = Tabs.Aim:Dropdown({
    Title = _sdec9f2("y4350j/iqptzr6wpCo6hN5DOPgOO1FO7"),
    Values = { _sdec9f2("3I3p0CD3"), _sdec9f2("y4P5xjU="), _sdec9f2("3Jnuxyr5sPhMo64xCtqq") },
    Value = _sdec9f2("3I3p0CD3"),
    Callback = function(Value) silentAimTargetPart = Value end
})

UIElements.TogSilentAimFOV = Tabs.Aim:Toggle({
    Title = _sdec9f2("zIXn0DTisPpKo/51LMGrcrqhC18="),
    Desc = _sdec9f2("1ov+1Da24c5G7rsxT/2sPpmAKVaqz074kbeV9p602y7f2L5phZQTMOrCFue/DTjw5mqU94O4xqmR6wHG3vN62PByTcDs2wfKZFnZl1c="),
    Callback = function(Value)
        silentAimFovEnabled = Value
        if not Value and not silentAimManualEnabled and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().lua_hack_TargetPart = nil end
    end
})

UIElements.TogShowFOV = Tabs.Aim:Toggle({
    Title = _sdec9f2("0oP4wSj34ptgDXMvDNupPdyoEiA="),
    Desc = _sdec9f2("24XpwDD3sM5N7r2ewtymJ5CBfROFhlO137OR6J31hg=="),
    Callback = function(Value) fovVisiblePreference = Value end
})

UIElements.SliFOVSize = Tabs.Aim:Slider({
    Title = _sdec9f2("y43m1Jkn/5tHq7J9KeGT"),
    Step = 1,
    Value = { Min = 10, Max = 800, Default = 120 },
    Callback = function(v) fovRadius = v end
})

getgenv().lua_hack_TargetPart = nil

oldNamecall = nil
if hookmetamethod and getnamecallmethod and checkcaller then
    oldNamecall = hookmetamethod(game, _sdec9f2("wLPl1Dfz89pPog=="), function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and getgenv().lua_hack_TargetPart then
            if method == _sdec9f2("zY3y1jvl5A==") and self == workspace then
                local target = getgenv().lua_hack_TargetPart
                if target and target.Parent then
                    local origin, direction, p3 = ...
                    if typeof(direction) == _sdec9f2("yYnowTXkow==") and direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (origin - cameraOrigin).Magnitude >= 1 then
                            local newDir = (target.Position - origin).Unit * 5000
                            return oldNamecall(self, origin, newDir, p3)
                        end
                    end
                else
                    getgenv().lua_hack_TargetPart = nil
                end
            elseif self == workspace and typeof(method) == _sdec9f2("7Jj53DTx") and method:sub(1, 13) == _sdec9f2("2YXl0Qr34s9soIw8Fg==") then
                local target = getgenv().lua_hack_TargetPart
                if target and target.Parent then
                    local ray, p2, p3, p4 = ...
                    if typeof(ray) == _sdec9f2("zY3y") and ray.Direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (ray.Origin - cameraOrigin).Magnitude >= 1 then
                            local newRay = Ray.new(ray.Origin, (target.Position - ray.Origin).Unit * 5000)
                            return oldNamecall(self, newRay, p2, p3, p4)
                        end
                    end
                else
                    getgenv().lua_hack_TargetPart = nil
                end
            end
        end
        return oldNamecall(self, ...)
    end)
else
    warn(_sdec9f2("14Pk3nry9ZtRr6c+Dt2xcpKBfRKC1VO7366S6JS0zS+T0u18htEVKv+NBam8TA=="))
end

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (autoShootEnabled or autoShootAgresivoEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg==")) then continue end
            local arma = char:FindFirstChildOfClass(_sdec9f2("y4Pk2Q=="))
            if not arma or not arma:FindFirstChild(_sdec9f2("143l0Tbz")) then
                getgenv().lua_hack_TargetPart = nil
                continue
            end
            if esCuchillo(arma) or arma.Name == _sdec9f2("+4nn0C7z") then
                getgenv().lua_hack_TargetPart = nil
                continue
            end
            local closestTargetPart = nil
            local shortestDistance = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild(_sdec9f2("14nq0Q==")) and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild(_sdec9f2("15nm1DT5+d8="))
                    if enemyHum and enemyHum.Health > 0 then
                        params.FilterDescendantsInstances = { char, p.Character }
                        local function ProcesarParte(part)
                            local dist = (part.Position - myPos).Magnitude
                            if dist < shortestDistance then
                                local size = part.Size
                                local offsets = {
                                    Vector3.new(0, 0, 0),
                                    Vector3.new(0, size.Y / 2.1, 0),
                                    Vector3.new(0, -size.Y / 2.1, 0)
                                }
                                local isVisible = false
                                for _, offset in ipairs(offsets) do
                                    if not workspace:Raycast(headPos, (part.CFrame * offset) - headPos, params) then
                                        isVisible = true
                                        break
                                    end
                                end
                                if isVisible then
                                    shortestDistance = dist
                                    closestTargetPart = part
                                end
                            end
                        end
                        if autoShootAgresivoEnabled then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA(_sdec9f2("3Y340Ar34s8=")) and part.Name ~= _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") then
                                    ProcesarParte(part)
                                end
                            end
                        elseif autoShootTargetPart == _sdec9f2("3I3p0CD3") then
                            local head = p.Character:FindFirstChild(_sdec9f2("14nq0Q=="))
                            if head and head:IsA(_sdec9f2("3Y340Ar34s8=")) then ProcesarParte(head) end
                        elseif autoShootTargetPart == _sdec9f2("y4P5xjU=") then
                            local partesClave = { _sdec9f2("ypz70CjC/8lQoQ=="), _sdec9f2("y4P5xjU="), _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA(_sdec9f2("3Y340Ar34s8=")) then ProcesarParte(part) end
                            end
                        elseif autoShootTargetPart == _sdec9f2("3Jnuxyr5sPhMo64xCtqq") then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA(_sdec9f2("3Y340Ar34s8=")) and part.Name ~= _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") then
                                    ProcesarParte(part)
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().lua_hack_TargetPart = closestTargetPart
                pcall(function()
                    arma:Activate()
                    task.delay(0.05, function()
                        if arma.Parent == char then arma:Deactivate() end
                    end)
                end)
                task.wait(0.2)
            else
                getgenv().lua_hack_TargetPart = nil
            end
        end
    end
end)

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (silentAimManualEnabled or silentAimFovEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg==")) then continue end
            local closestTargetPart = nil
            local shortestDistToCenter = math.huge
            local shortestDistanceFisica = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild(_sdec9f2("14nq0Q==")) and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild(_sdec9f2("15nm1DT5+d8="))
                    if enemyHum and enemyHum.Health > 0 then
                        local partesAEscanear = {}
                        if silentAimTargetPart == _sdec9f2("3I3p0CD3") then
                            local head = p.Character:FindFirstChild(_sdec9f2("14nq0Q=="))
                            if head then table.insert(partesAEscanear, head) end
                        elseif silentAimTargetPart == _sdec9f2("y4P5xjU=") then
                            local partesClave = { _sdec9f2("ypz70CjC/8lQoQ=="), _sdec9f2("y4P5xjU="), _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA(_sdec9f2("3Y340Ar34s8=")) then table.insert(partesAEscanear, part) end
                            end
                        elseif silentAimTargetPart == _sdec9f2("3Jnuxyr5sPhMo64xCtqq") then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA(_sdec9f2("3Y340Ar34s8=")) and part.Name ~= _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") then table.insert(partesAEscanear, part) end
                            end
                        end
                        params.FilterDescendantsInstances = { char, p.Character }
                        for _, part in ipairs(partesAEscanear) do
                            local distFisica = (part.Position - myPos).Magnitude
                            local pos2D, onScreen = camera:WorldToViewportPoint(part.Position)
                            local distToCenter = (Vector2.new(pos2D.X, pos2D.Y) - Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)).Magnitude
                            local pasaFiltro = false
                            if silentAimFovEnabled then
                                if onScreen and distToCenter <= fovRadius and distToCenter < shortestDistToCenter then pasaFiltro = true end
                            elseif silentAimManualEnabled then
                                if distFisica < shortestDistanceFisica then pasaFiltro = true end
                            end
                            if pasaFiltro then
                                local raycastResult = workspace:Raycast(headPos, part.Position - headPos, params)
                                if not raycastResult then
                                    if silentAimFovEnabled then
                                        shortestDistToCenter = distToCenter; closestTargetPart = part
                                    else
                                        shortestDistanceFisica = distFisica; closestTargetPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().lua_hack_TargetPart = closestTargetPart
            else
                if not autoShootEnabled and not autoShootAgresivoEnabled then
                    getgenv().lua_hack_TargetPart = nil
                end
            end
        end
    end
end)


Tabs.Fly:Section({ Title = _sdec9f2("yZnu2TU="), Icon = _sdec9f2("7IPn1Cis4tRApbspQsyqPpg=") })

UIElements.TogFly = Tabs.Fly:Toggle({
    Title = _sdec9f2("3o//3Cz34ptloqc="),
    Desc = _sdec9f2("y4mrxT/k/dJXq/4rAMKkINyCNBSZw06x37OVqtHRxGHV2+compBQJf+QFrG6Bzixo3SQ6I+7zKmR/wvaivJg2PdiRI77eYQ="),
    Value = false,
    Callback = function(v)
        if v then flyStart() else flyStop() end
    end
})

Tabs.Fly:Keybind({
    Title = _sdec9f2("y4no2Tu21tda"),
    Desc = _sdec9f2("y4no2Tu24NpRr/48DNqsJJ2cchKO1UK3xa6G5YO0zS2T8fJx"),
    Value = Keybinds.ToggleFly,
    Callback = function(k) Keybinds.ToggleFly = k end
})

Tabs.Fly:Slider({
    Title = _sdec9f2("yYnn2jn/9NpH7ro4T9iwN5CB"),
    Desc = _sdec9f2("zplIHHri8dUDvB38H8ehPdyaOFaG00ai1LQ="),
    Step = 1,
    Value = { Min = 10, Max = 300, Default = 55 },
    Callback = function(v) flySpeed = v end
})

Tabs.Fly:Space()
Tabs.Fly:Paragraph({ Title = _sdec9f2("3IPlwSj5/N5Q"), Desc = _sdec9f2("z43l0Da2+cFSu7c4HcqqaNyPOROHx02g1OffpJDg2oISxL4nw50RIOSRfZeyDC68o2CU6I+8wbWLrxfdyOhn2Ls3Q4HlediyS0PG2Bvhk/7Uq8z6kW7lqIgH8OZkX5O0XOG9QWD0oTfFpcbtnPPtjU+PhqacG8wBaLPDUPWiZlssdpdrDR4faARjVbowSFrNMTHkk1gw6w8CtZMFS8dXdxI/HXMNa8oUWnChGh2Xom8SiD8o8ZE7duwJZxc3AjdTBfs0dR2CIXD7xB1y/gFV5dkOEYd5GWQdN1UhDKIjJxWuVFra") })

Tabs.Fly:Paragraph({ Title = _sdec9f2("zIPpxz+29dcDgLE+A8e1"), Desc = _sdec9f2("zImrxC//5HiQ7ro4A46oN5It51jL40/016uJpIj1iCXWxP9rl5gGJauOFrTzASS86neY9YS62vrc5gHG3vN0i7RhVIXjeYrBJ0DUi1nqgufPq9OshyukrcQT6ep4TJTuXP+xDGDpFv+LscHk0+6I+UaDh6p/1MNNb7uRR+DjQ24aHA==") })




infiniteJumpEnabled = false
infiniteJumpConns = {}
infiniteJumpCooldown = 0.15      
infiniteJumpMaxAir = math.huge   
infiniteJumpAir = 0
infiniteJumpLast = 0

function infiniteJumpGetHum()
    local char = player.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if hum and hum.Health > 0 then return hum end
    return nil
end

function infiniteJumpOnJump()
    if not infiniteJumpEnabled then return end
    local hum = infiniteJumpGetHum()
    if not hum or not hum.RootPart then return end

    local now = os.clock()
    if now - infiniteJumpLast < infiniteJumpCooldown then return end

    if hum.FloorMaterial == Enum.Material.Air then
        if infiniteJumpAir >= infiniteJumpMaxAir then return end
        infiniteJumpAir = infiniteJumpAir + 1
    else
        infiniteJumpAir = 0
    end
    infiniteJumpLast = now

    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end

function infiniteJumpBind(char)
    local hum = char:WaitForChild(_sdec9f2("15nm1DT5+d8="), 5)
    if not hum or not infiniteJumpEnabled then return end
    table.insert(infiniteJumpConns, hum.StateChanged:Connect(function(_, new)
        if new == Enum.HumanoidStateType.Landed
            or new == Enum.HumanoidStateType.Running
            or new == Enum.HumanoidStateType.RunningNoPhysics then
            infiniteJumpAir = 0
        end
    end))
end

function infiniteJumpStop()
    infiniteJumpEnabled = false
    for _, c in ipairs(infiniteJumpConns) do
        pcall(function() c:Disconnect() end)
    end
    infiniteJumpConns = {}
    infiniteJumpAir = 0
end

function infiniteJumpStart()
    if infiniteJumpEnabled then return end
    infiniteJumpEnabled = true
    infiniteJumpAir = 0

    table.insert(infiniteJumpConns, UserInputService.JumpRequest:Connect(function()
        task.spawn(infiniteJumpOnJump)
    end))
    if player.Character then task.spawn(infiniteJumpBind, player.Character) end
    table.insert(infiniteJumpConns, player.CharacterAdded:Connect(function(c)
        infiniteJumpAir = 0
        task.spawn(infiniteJumpBind, c)
    end))
end


Tabs.InfiniteJump:Section({ Title = _sdec9f2("1oLt3DT/5N4DhKswH47lsHxMfVal82aC/g=="), Icon = _sdec9f2("7IPn1Cis9NRWrLI4Qs+pJtGPLwSE0Q6hweqS653w") })

UIElements.TogInfiniteJump = Tabs.InfiniteJump:Toggle({
    Title = _sdec9f2("3o//3Cz34ptqoLg0AcexN9ykKBub"),
    Desc = _sdec9f2("zI3nwTXlsN5N7rsxT8+sIJnOPhmFhk+1kaac8ITmyWHd2Oxlgp1QIO6OV62mByy/rSS/9cq8yLfT5gWI3vQ1suF6UbDgb8/KJ0Lc2A37x8bbotSJkm6gpco="),
    Value = false,
    Callback = function(v)
        if v then infiniteJumpStart() else infiniteJumpStop() end
    end
})

Tabs.InfiniteJump:Slider({
    Title = _sdec9f2("zIn71Cj389JMoP44Adq3N9ydPBqfyVA="),
    Desc = _sdec9f2("zInswDTy/8gDq7ApHcvlIZ2CKRmYhka6kaKcpJD92iSdl64m0sNddKXQR+egB2uj6mGf7o//x7vF+hbJxq8="),
    Step = 0.01,
    Value = { Min = 0.10, Max = 0.50, Default = 0.15 },
    Callback = function(v)
        infiniteJumpCooldown = tonumber(v) or 0.15
    end
})

Tabs.InfiniteJump:Toggle({
    Title = _sdec9f2("04Xm3C734ptC7royDcKgco+PMQKE"),
    Desc = _sdec9f2("zIPn2nrm9clOp6o4T5/lIZ2CKRnLw1ugw6bQ4Z+0zS2T1vd6htEVKquUEr3zBi7w6mqX84S23bXCoQ=="),
    Value = false,
    Callback = function(v)
        infiniteJumpMaxAir = v and 1 or math.huge
    end
})


noclipEnabled = false
noclipConn = nil
noclipCharConn = nil
noclipOriginals = {} 

function noclipApply()
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA(_sdec9f2("3Y340Ar34s8=")) then
            if noclipOriginals[part] == nil then
                noclipOriginals[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end

function noclipRestore()
    for part, original in pairs(noclipOriginals) do
        if part and part.Parent then
            pcall(function() part.CanCollide = original end)
        end
    end
    table.clear(noclipOriginals)
end

function noclipSet(state)
    state = state and true or false
    if state == noclipEnabled then return end
    noclipEnabled = state
    if state then
        noclipConn = RunService.Stepped:Connect(noclipApply)
        
        noclipCharConn = player.CharacterAdded:Connect(function()
            table.clear(noclipOriginals)
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        if noclipCharConn then noclipCharConn:Disconnect() noclipCharConn = nil end
        noclipRestore()
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local okKey, key = pcall(function() return Enum.KeyCode[Keybinds.ToggleNoclip] end)
    if okKey and key and input.KeyCode == key then
        noclipSet(not noclipEnabled)
        if UIElements.TogNoclip then
            pcall(function() UIElements.TogNoclip:Set(noclipEnabled) end)
        end
    end
end)


Tabs.Noclip:Section({ Title = _sdec9f2("0YPo2TPmsJvBTnx9T+CQF6qh"), Icon = _sdec9f2("7IPn1Cis99NMvapwDcGpNg==") })

UIElements.TogNoclip = Tabs.Noclip:Toggle({
    Title = _sdec9f2("3o//3Cz34pttob0xBt4="),
    Desc = _sdec9f2("3pj51Cz/9chCvf4tDtygNpmdfQ/LyUG+1LOf99+06S2T1u5phJACKOTCBKLzBi6m9mGd7I+xibbQ/ETLxe18i/14T4X8OMXKbkvclhjiguKU"),
    Value = false,
    Callback = function(v) noclipSet(v) end
})

Tabs.Noclip:Keybind({
    Title = _sdec9f2("y4no2Tu23tRAorct"),
    Desc = _sdec9f2("y4no2Tu24NpRr/48DNqsJJ2cchKO1UK3xa6G5YO0zS2T+fFrj5gA"),
    Value = Keybinds.ToggleNoclip,
    Callback = function(k) Keybinds.ToggleNoclip = k end
})

Tabs.Noclip:Paragraph({
    Title = _sdec9f2("0Ibk"),
    Desc = _sdec9f2("3pzq0jv6/5tAobB9DNusNp2KMlaPw02gw6jQ4JS03S/Sl+5pkZQUfquHG+e5Fy637CSF/8qv3L/V6kTNx/FgkvVlAYb6fdjZJ0OVnBzkhuPOq5+7lmq2ooUW8qE=")
})


Tabs.Speed:Section({ Title = _sdec9f2("zJzu0D4="), Icon = _sdec9f2("7IPn1Cis59pPpbczCIOnPZCK") })

UIElements.TogSpeed = Tabs.Speed:Toggle({
    Title = _sdec9f2("3o//3Cz34ptwvrs4Cw=="),
    Desc = _sdec9f2("0oPv2nrV1slCo7tnT96kIZWaMgXLw1ugw6bQ95j6iDXc1P96w4UFZNyDG6yAEi615yo="),
    Value = false,
    Callback = function(v)
        speedEnabled = v
        if not v then speedRestaurar() end
    end
})

Tabs.Speed:Slider({
    Title = _sdec9f2("yYnn2jn/9NpH"),
    Desc = _sdec9f2("rd6mhmq29cgDorF9HcumPZGLMxKKwkw="),
    Step = 1,
    Value = { Min = 16, Max = 60, Default = 26 },
    Callback = function(v) speedValue = v end
})

Tabs.Speed:Toggle({
    Title = _sdec9f2("yY353Dv1+XiQoP48A8ukJpOcNBc="),
    Desc = _sdec9f2("042rwz/6/9hKqr85T8G2MZWCPFYpFxL6hOeA5YP1iDDG0r5mjNEDIerCAqnzDIhq7mGD9cq5wLDeoQ=="),
    Value = true,
    Callback = function(v)
        speedVariacion = v
        speedVarActual = 0
    end
})

Tabs.Speed:Button({
    Title = _sdec9f2("zYn4wTvj4tpR7qg4A8GmO5iPOQ=="),
    Desc = _sdec9f2("24n9wD/65t4Dor99GcupPZ+HORePhkym2KCZ6pD4hg=="),
    Icon = _sdec9f2("7IPn1Cis4t5FvLsuB4OmO46NMRPGxEy41Q=="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        speedRestaurar()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("yYnn2jn/9NpH7qw4HNqkJ46PORfF"))
    end
})

Tabs.Speed:Space()
Tabs.Speed:Paragraph({ Title = _sdec9f2("0YP/1A=="), Desc = _sdec9f2("zIPn2nrn5d5Hr/44A46oPZiBfTWt1EK51OvQ9YTxiCTAl/tkw4AFIauMGOenB2uy4mqUWVnxiYnYrwHEiutgnfN4AZTqOMnXdV7cnxyix/PbpN76gyv388o=") })


Tabs.Under:Section({ Title = _sdec9f2("yoLv0Ci23dpT"), Icon = _sdec9f2("7IPn1Cis/Npaq6wuQsOsPJWDPBqC1Ve90uqS653w") })

UIElements.TogUnder = Tabs.Under:Toggle({
    Title = _sdec9f2("3o//3Cz34pt2oLo4HY6IM4w="),
    Desc = _sdec9f2("y4mr0T/88ZtForEpDsChPdyKOBSKzEz01aKcpJz12CCdl91njdEcK/jCFainDSW18CQTNmzwS3Y2rxfdyORm2O03Q4HledmW"),
    Value = false,
    Callback = function(v)
        if v then underIniciar() else underDetener() end
    end
})

Tabs.Under:Slider({
    Title = _sdec9f2("z57k0y/49NJHr7o="),
    Desc = _sdec9f2("zJj+0Sm24NRR7ro4Dc+vPdyKOBrL1Vax3ag="),
    Step = 5,
    Value = { Min = 2, Max = 500, Default = 45 },
    Callback = function(v) underDepth = v end
})

Tabs.Under:Slider({
    Title = _sdec9f2("yYnn2jn/9NpH7ro4T8OqJJWDNBOF0kw="),
    Step = 2,
    Value = { Min = 5, Max = 200, Default = 40 },
    Callback = function(v) underSpeed = v end
})

Tabs.Under:Button({
    Title = _sdec9f2("3Y3h1Ci2oYsDvaooC90="),
    Icon = _sdec9f2("7IPn1Cis8clRoalwC8GyPNGMMhqP"),
    Variant = _sdec9f2("zIno2jTy8cla"),
    Callback = function()
        underDepth = math.clamp(underDepth + 10, 2, 500)
    end
})

Tabs.Under:Button({
    Title = _sdec9f2("zJnp3Ci2oYsDvaooC90="),
    Icon = _sdec9f2("7IPn1Cis8clRoalwGt7oMJOCOQ=="),
    Variant = _sdec9f2("zIno2jTy8cla"),
    Callback = function()
        underDepth = math.clamp(underDepth - 10, 2, 500)
    end
})

Tabs.Under:Button({
    Title = _sdec9f2("24n41Dni+c1CvP4kT9iqPoqLLw=="),
    Icon = _sdec9f2("7IPn1Cis4t5FvLsuB4OmO46NMRPGxEy41Q=="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        underDetener()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("yoLv0Ci23dpT7ro4HM+mJpWYPBKEiA=="))
    end
})

Tabs.Under:Space()
Tabs.Under:Paragraph({ Title = _sdec9f2("3C842DW29s5NrbcyAc8="), Desc = _sdec9f2("3oCr1Dni+c1CvLIyT9qgcp+BMRmIxwO20K2fpJT4iCzSx/8ogtEcJauSBai1FyW06mCQ/sq6xb/W5gDJhItFmfpyTcDuYt/UJ0jQ2BXvx/jAv8qzh3mhoN5SfyOMHo7hX+TvDC66N/4s4NbgmeGV9yS2haI922GIdfrCT+L0VDo6QcchTjIDOE1zSbd2aRuELmWXmF44v1tPtJ4OTtp0GHQfWG5AZp1CW2ahDxeV7Vs6vxpi8YMgJOAPdhczUXNFE78jMBuBbXz9y0lz/k1erg==") })


Tabs.Estructuras:Section({ Title = _sdec9f2("0o35wTP6/NQDqrsxCtqg"), Icon = _sdec9f2("7IPn1Cis+NpOo7svQsyqPpg=") })

Tabs.Estructuras:Button({
    Title = _sdec9f2("2435lTf34s9KorIyT8qgPpmaOA=="),
    Desc = _sdec9f2("3pzqxz/19ZtGoP4pGo6oPZ+GNBqKiAOA3qSRpIT6yWHD1uxth91QN+7CGqahASrw5mrR7I+tzb+drx2Iye572OF5AZPqf9/WY0OVjBb/kvSavdr6gGS3s4Vc"),
    Icon = _sdec9f2("7IPn1Cis+NpOo7svQsyqPpg="),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        if darMartillo() then
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0o35wTP6/NQDrx3sDsqsNpPOPFaHxwO53qSY7Z31hg=="))
        else
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0YOrxj+29dVAobApHW12cpCPfRuExUu93abepKPxyTHSxftrhtEVZOKMA6K9Firw52HR9J+637Wf"))
        end
    end
})

Tabs.Estructuras:Button({
    Title = _sdec9f2("zpniwTvksNZCvKo0A8KqcpiLMROfww=="),
    Desc = _sdec9f2("04Or1zXk4toDqrt9A8/lP5ONNR+Hxw0="),
    Icon = _sdec9f2("7IPn1Cis5MlCvbZwDcerf4icPAWDi0G73aM="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        quitarMartillo()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0o35wTP6/NQDv6s0G8+hPdI="))
    end
})

Tabs.Estructuras:Paragraph({ Title = _sdec9f2("3C842DW2494Du608"), Desc = _sdec9f2("rsKr5S/649oDir8vT8OkIIiHMRqEhkex3aKE4d+emm+T8u99IFwAJecyyee3Bzi05iSd+8qyxrnZ5gjJhIsm1rRDToPuOMbZJ1zUihzqx7nJq5+qjWWg4ZIX7+tvF9OeCaO9eG75tHLEtMbg0/aCow6Ohe8y29FMevrIBvTnQnsPU8UlTj5CEjZvULo/b13VIiC30FQxuQ8IpdNETtovVw0/Ty9fM5RVHnZCzRWav21blT9slb9pZuIIYQR2TDJSF7E=") })

Tabs.Estructuras:Section({ Title = _sdec9f2("0oPv2nr78dVWr7J9R9qqMZ2cfQWCyAMXHLOV6dg="), Icon = _sdec9f2("7IPn1Cis885RvbEvQsyqPpg=") })

Tabs.Estructuras:Toggle({
    Title = _sdec9f2("24n4wSjj+ckDurE+DsChPQ=="),
    Desc = _sdec9f2("3oD/0Cj48c9KuL99HMercpGPLwKCyk+7i+eR54X93iCTzr58jJIRZOeDV7eyDD+x72iQtA=="),
    Value = false,
    Callback = function(v) structManualEnabled = v end
})

Tabs.Estructuras:Section({ Title = _sdec9f2("3pn/2jdVMc9KrbF9R96qINycPBKCyQo="), Icon = _sdec9f2("7IPn1Cis4tpHr6xwDcGpNg==") })

Tabs.Estructuras:Button({
    Title = _sdec9f2("24n4wSjj+ckDr7IvCsqgNpOc"),
    Desc = _sdec9f2("3YP5xzu25NRHof4xAI60J5nOOAWfZYr01KnQ4Z202iDX3vEkw5UVZP6MFuelBzH+"),
    Icon = _sdec9f2("7IPn1Cis+NpOo7svQsyqPpg="),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        local n = destroyStructuresAround()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p//xy/15M5Rr619CsKsP5WAPBKK1Rn0") .. tostring(n))
    end
})

Tabs.Estructuras:Toggle({
    Title = _sdec9f2("3pn/2nry9chXvKs0HY6mN46NPA=="),
    Desc = _sdec9f2("yY2r1zXk4tpNqrF9Ct2xIImNKQOZx1D00qie94X1xjXW2vtml5RQKeKHGbOhAzjw92HR95+637/CoQ=="),
    Value = false,
    Callback = function(v) structAutoEnabled = v end
})

Tabs.Estructuras:Slider({
    Title = _sdec9f2("zY3v3DW29N4DqrsuG9ywMZ+HnsWF"),
    Step = 10,
    Value = { Min = 30, Max = 600, Default = 150 },
    Callback = function(v) structRadius = v end
})

Tabs.Estructuras:Toggle({
    Title = _sdec9f2("1oLo2S//4ptQu7sxAN0="),
    Desc = _sdec9f2("y43m1zNVOdUDrLEvHc/lN5DOLR+YyQP83q2fqNHk3STX0u0ogJAVNqLM"),
    Value = false,
    Callback = function(v) structIncludeFloors = v end
})

Tabs.Estructuras:Toggle({
    Title = _sdec9f2("1oLo2S//4ptMrLQ4G8G2cpWAKx+Yz0G41LQ="),
    Desc = _sdec9f2("3YP5xzu24NpRq7o4HI6sPIqHLh+JykankajQ5576iDXB1vB7k5ACIeWBHqb9"),
    Value = false,
    Callback = function(v) structIncludeTransparent = v end
})

Tabs.Estructuras:Space()
Tabs.Estructuras:Button({
    Title = _sdec9f2("zYn4wTvj4tpR7rsuG9ywMYibLxeY"),
    Desc = _sdec9f2("24n9wD/65t4DurE5AI6pPdyfKBPLw0+93K6e5YLgzW8="),
    Icon = _sdec9f2("7IPn1Cis4t5FvLsuB4OmO46NMRPGxEy41Q=="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        restoreStructures()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p//xy/15M5Rr619Hcu2Jp2bLxePx1D6"))
    end
})


Tabs.KillAll:Section({ Title = _sdec9f2("1IXn2XrX/Nc="), Icon = _sdec9f2("7IPn1Cis9NpNqbsvQtq3O52AOhqOi0G73aM=") })

UIElements.TogKillAll = Tabs.KillAll:Toggle({
    Title = _sdec9f2("1IXn2XrX/Nc="),
    Desc = _sdec9f2("2Y340Hr09c9C"),
    Value = false,
    Callback = function(Value)
        KillAllEnabled = Value
        if Value then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end
})

Tabs.KillAll:Keybind({
    Title = _sdec9f2("y4no2Tu229JPov4cA8I="),
    Desc = _sdec9f2("y4no2Tu24NpRr/48DNqsJJ2cchKO1UK3xa6G5YO04yjf275Jj50="),
    Value = Keybinds.ToggleKillAll,
    Callback = function(k)
        Keybinds.ToggleKillAll = k
    end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("yYXpxzv1+XiQoA=="),
    Desc = _sdec9f2("yYXpxzv1+XiQoP4+ANyxM9yDNBOF0lG1wueD4dH1yyTB1P8oy8FQeauRHqnzFCKy8WWS8ylsx/M="),
    Step = 0.05,
    Value = { Min = 0.0, Max = 3.0, Default = 0.8 },
    Callback = function(v) KILLALL_JITTER_AMPLITUDE = v end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("zY3v3DW29N4Dj70pBtikMZUt7hg="),
    Desc = _sdec9f2("24X4wTv489JC7rszT8Kkco2bOFaYwwOk1KCRpJD4iCTd0vNhhJ4="),
    Step = 0.5,
    Value = { Min = 2.75, Max = 9.0, Default = 5.0 },
    Callback = function(v) KILLALL_TRIGGER_RADIUS = v end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("24X4wTv489JC7rOeztasP53OORPLyUG+1LOZ8p4="),
    Desc = _sdec9f2("1434wTu29HiQoLo4T8ywIZ+PfROFw0691qiD"),
    Step = 10,
    Value = { Min = 50, Max = 2000, Default = 400 },
    Callback = function(v) KILLALL_MAX_TARGET_DISTANCE = v end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("yYnn2jn/9NpH7ro4T9ygMZOcLx+PyQ=="),
    Desc = _sdec9f2("zplIHHri8dUDvB38H8ehPdyYNBeBxwO13eeV6pT5wSbcl7ZqgpsRNqvfV6oQwzjw8GGW75iwibne4RDay6F3mfo+"),
    Step = 1,
    Value = { Min = 15, Max = 80, Default = 30 },
    Callback = function(v) KILLALL_MOVE_SPEED = v end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("yYnn2jn/9NpH7ro4T82qIIiL"),
    Desc = _sdec9f2("1oL/0Cjg8ddM7rszG9ygcp+bPh6Cyk+1y6iDpNn5zS/cxb41w5yz5fjCBQRyEiK07C0="),
    Step = 0.05,
    Value = { Min = 0.15, Max = 0.8, Default = 0.3 },
    Callback = function(v) KILLALL_SWING_INTERVAL = v end
})

Tabs.KillAll:Toggle({
    Title = _sdec9f2("z57i2ij/6tpR7rM0Hc8="),
    Desc = _sdec9f2("3pjq1ju24MlKo7svAI6kPtyfKBPL0ka61qaDpJDk3S/H1vBsjN8="),
    Value = false,
    Callback = function(v) KILLALL_CROSSHAIR_PRIORITY = v end
})

Tabs.KillAll:Toggle({
    Title = _sdec9f2("zIPn2nr1/9UDras+B8epPpM="),
    Desc = _sdec9f2("2p3+3Cr3sN5P7r0oDMasPpCBfQWEykz0yOee69H13CDQ1r57itEeK6uWHqK9Bzjw7W2f/Z+xxvQ="),
    Value = true,
    Callback = function(v) KILLALL_REQUIRE_KNIFE = v end
})

Tabs.KillAll:Toggle({
    Title = _sdec9f2("0oPv2nr//shXr7AprA+rN5M="),
    Desc = _sdec9f2("zImrxT/x8ZtCov44AcuoO5uBfQWCyAOm1KSf9oPx2mHW275lgoERaquvtGagQjkTInSY/oX/2b/D4ETN2aF5l7RmVIWvdWkZdAzXmRfrhr8="),
    Value = false,
    Callback = function(v) KILLALL_INSTANT_MODE = v end
})

Tabs.KillAll:Space()
Tabs.KillAll:Divider()
Tabs.KillAll:Space()
Tabs.KillAll:Section({ Title = _sdec9f2("14X/1zXusPVMvLM8A47tMZ2EPF8="), Icon = _sdec9f2("7IPn1Cis8tRb47wyA8o=") })

Tabs.KillAll:Toggle({
    Title = _sdec9f2("3o//3Cz34ptrp6o/ANY="),
    Desc = _sdec9f2("z4Pl0Hrj/toDrb83Do6sPIqHLh+Jykb0waKX5ZX1iCDfl/tmhpwZI+TMV4m8Qi+15WuD94v/zLaR7BHN2PF62Pp+AYzqOMvfdU3bnBiui/Card64h3Gk7w=="),
    Value = false,
    Callback = function(Value)
        hitboxEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

Tabs.KillAll:Toggle({
    Title = _sdec9f2("3I3h1Hr//s1Kvbc/A8s="),
    Desc = _sdec9f2("3pxIFD33/NQDvbd9HtusN46LLladw1H03abQ55D+yWHD1uxpw5IRKOKABaahQi68o3CQ94scGLWf"),
    Value = false,
    Callback = function(Value) hitboxInvisible = Value end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("y43m1Jkn/5tHq/4xDo6mM5aP"),
    Desc = _sdec9f2("q8K+lSz3sNlKq7BzT+MG84/OOgSKyEexkfrQ6TI122HVdD9rip1QNO6QGOe+oeqjo2eQ9J6w2rWf"),
    Step = 0.5,
    Value = { Min = 2, Max = 12, Default = 4.5 },
    Callback = function(v) hitboxSize = v end
})

Tabs.KillAll:Colorpicker({
    Title = _sdec9f2("3IPn2ii29N4Dor99DM+vMw=="),
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(c) hitboxColor = c end
})

Tabs.KillAll:Dropdown({
    Title = _sdec9f2("0YPm1yjzsN9Gov41BtqnPYQ="),
    Desc = _sdec9f2("14nq0Xri9ZtHr/41Cs+hIZSBKQXL1Uqx3LeC4d+06zTWxe5nw5QDZOeNV6oQwzjw7WGE7piwhw=="),
    Values = { _sdec9f2("3Jnuxyr5"), _sdec9f2("14nq0Q=="), _sdec9f2("ypz70CjC/8lQoQ=="), _sdec9f2("15nm1DT5+d9xobEpP8+3Jg==") },
    Value = _sdec9f2("3Jnuxyr5"),
    Callback = function(v) hitboxNombre = v end
})

Tabs.KillAll:Space()
Tabs.KillAll:Divider()
Tabs.KillAll:Space()
Tabs.KillAll:Section({ Title = _sdec9f2("14X/1zXusPxKqb8zG8vlepGHLhuKhkC126bZ"), Icon = _sdec9f2("7IPn1Cis/dpbp7M0FcvoIY2bPASOi0G73aM=") })

Tabs.KillAll:Toggle({
    Title = _sdec9f2("3o//3Cz34ptrp6o/ANblFZWJPBifww=="),
    Desc = _sdec9f2("0oX42Du289pJr/4tCtyqcpmAMgSGww304q7Q4YLga+CT1v18iocRaKuPFqm3A2uj7GaD/8qzyPrf4BbFy+07"),
    Value = false,
    Callback = function(Value)
        hitboxBigEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

Tabs.KillAll:Toggle({
    Title = _sdec9f2("3I3h1Hrx+dxCoKo4T8erJJWdNBSHww=="),
    Value = false,
    Callback = function(Value) hitboxBigInvisible = Value end
})

Tabs.KillAll:Slider({
    Title = _sdec9f2("y43m1Jkn/5tEp7k8Adqg"),
    Step = 1,
    Value = { Min = 4, Max = 25, Default = 9 },
    Callback = function(v) hitboxBigSize = v end
})

Tabs.KillAll:Colorpicker({
    Title = _sdec9f2("3IPn2ii29N4Dor99DM+vM9yJNBGKyFex"),
    Default = Color3.fromRGB(0, 255, 255),
    Callback = function(c) hitboxBigColor = c end
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode[Keybinds.ToggleKillAll] then
        KillAllEnabled = not KillAllEnabled
        if UIElements.TogKillAll then
            pcall(function() UIElements.TogKillAll:Set(KillAllEnabled) end)
        end
        if KillAllEnabled then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end

    if input.KeyCode == Enum.KeyCode[Keybinds.ToggleFly] then
        if flyEnabled then flyStop() else flyStart() end
        if UIElements.TogFly then
            pcall(function() UIElements.TogFly:Set(flyEnabled) end)
        end
    end
end)

Tabs.RachaFarm:Section({ Title = _sdec9f2("3pn/2nrC9ddGvrEvG46IM5WAcjeH0g=="), Icon = _sdec9f2("7IPn1Cis/dpT478vHcGyf4+fKBeZww623quU") })

autoTPMainToggle, autoTPAltToggle = nil, nil

autoTPMainToggle = Tabs.RachaFarm:Toggle({
    Title = _sdec9f2("3pn/2nrC9ddGvrEvG47tH52HM18="),
    Desc = _sdec9f2("y4mrwT/69c9Rr7AuH8G3Jp3OPFaHxwOk3aaE5Zf72izSl9Npip9eZNiHV6O2ESqz922H+8qswPrQ7BDB3EK0i7RWTZSh"),
    Value = false,
    Callback = function(value)
        if value then
            AutoTeleportMainAltInstance.ActiveRole = _sdec9f2("0o3i2w==")
            if autoTPAltToggle then pcall(function() autoTPAltToggle:Set(false) end) end
            AutoTeleportMainAltInstance:Stop()
            AutoTeleportMainAltInstance:Start()
        else
            if AutoTeleportMainAltInstance.ActiveRole == _sdec9f2("0o3i2w==") then
                AutoTeleportMainAltInstance.ActiveRole = nil
                AutoTeleportMainAltInstance:Stop()
            end
        end
    end
})

autoTPAltToggle = Tabs.RachaFarm:Toggle({
    Title = _sdec9f2("3pn/2nrC9ddGvrEvG47tE5CadA=="),
    Desc = _sdec9f2("y4mrwT/69c9Rr7AuH8G3Jp3OPFaHxwOk3aaE5Zf72izSl99kl99QF+7CE6KgAyik6nKQupm2ibvS+w3eaSBm2Nl2SI6h"),
    Value = false,
    Callback = function(value)
        if value then
            AutoTeleportMainAltInstance.ActiveRole = _sdec9f2("3oD/")
            if autoTPMainToggle then pcall(function() autoTPMainToggle:Set(false) end) end
            AutoTeleportMainAltInstance:Stop()
            AutoTeleportMainAltInstance:Start()
        else
            if AutoTeleportMainAltInstance.ActiveRole == _sdec9f2("3oD/") then
                AutoTeleportMainAltInstance.ActiveRole = nil
                AutoTeleportMainAltInstance:Stop()
            end
        end
    end
})

Tabs.RachaFarm:Dropdown({
    Title = _sdec9f2("y4X72nry9Ztnu7sxAA=="),
    Values = { _sdec9f2("rpq6"), _sdec9f2("rZq5"), _sdec9f2("rJq4"), _sdec9f2("q5q/") },
    Value = _sdec9f2("rpq6"),
    Callback = function(value)
        if PadZoneConfig[_sdec9f2("zYXs3S62wNdCurgyHcO2")][value] then AutoTeleportMainAltInstance.DuelType = value
        else AutoTeleportMainAltInstance.DuelType = _sdec9f2("rpq6") end
        AutoTeleportMainAltInstance:Kick()
    end
})

Tabs.RachaFarm:Dropdown({
    Title = _sdec9f2("2YXn1Hry9Ztzor8pDsiqIJGPLg=="),
    Values = { _sdec9f2("zYXs3S62wNdCurgyHcO2"), _sdec9f2("04ntwXrG/NpXqLEvAt0=") },
    Value = _sdec9f2("zYXs3S62wNdCurgyHcO2"),
    Callback = function(value)
        if PadZoneConfig[value] then AutoTeleportMainAltInstance.PlatformRow = value
        else AutoTeleportMainAltInstance.PlatformRow = _sdec9f2("zYXs3S62wNdCurgyHcO2") end
        AutoTeleportMainAltInstance:Kick()
    end
})

Tabs.Vis:Section({ Title = _sdec9f2("3IPl0zPx5clCrbee3MDlNpnOGCW7"), Icon = _sdec9f2("7IPn1Cis9cJG47wyA8o=") })

UIElements.TogEsp = Tabs.Vis:Toggle({
    Title = _sdec9f2("2r/blRDj99pHoaw4HA=="),
    Callback = function(s) espEnabled = s end
})

UIElements.ColEsp = Tabs.Vis:Colorpicker({
    Title = _sdec9f2("3IPn2ii29N5P7psOPw=="),
    Default = Color3.fromRGB(255, 255, 255),
    Callback = function(c) espColor = c end
})

Tabs.Vis:Space()
Tabs.Vis:Divider()
Tabs.Vis:Space()
Tabs.Vis:Section({ Title = _sdec9f2("2YXnwSj545tHq/4YPP4="), Icon = _sdec9f2("7IPn1Cis9tJPursvQsyqPpg=") })

UIElements.TogEspGl = Tabs.Vis:Toggle({
    Title = _sdec9f2("0oP4wSj34ptxq60tA8+rNpOc"),
    Value = true,
    Callback = function(s) espSettings.Glow = s end
})

activeESPs = {}
MAX_ESP_DISTANCE = 1500

serverDeadCharacters = setmetatable({}, { __mode = _sdec9f2("9A==") })

function cleanESP(targetPlayer)
    if activeESPs[targetPlayer] then
        if activeESPs[targetPlayer].Highlight then activeESPs[targetPlayer].Highlight:Destroy() end
        activeESPs[targetPlayer] = nil
    end
end

function WatchServerDeath(char)
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild(_sdec9f2("15nm1DT5+d8="), 10)
        if not hum then return end

        if hum.Health <= 0 then
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
            return
        end

        hum.Died:Connect(function()
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
        end)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end)

task.spawn(function()
    while task.wait(0.2) do
        if espEnabled and IsInMatchStrict() then
            local myChar = player.Character
            local myHead = myChar and myChar:FindFirstChild(_sdec9f2("14nq0Q=="))
            local myPos = myHead and myHead.Position
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player then
                    local char = p.Character
                    local serverConfirmedDead = char and serverDeadCharacters[char] == true
                    if char and not serverConfirmedDead and char:FindFirstChild(_sdec9f2("14nq0Q==")) and isEnemy(p) then
                        local targetHead = char.Head
                        local dist = myPos and (targetHead.Position - myPos).Magnitude or 0
                        if dist <= MAX_ESP_DISTANCE then
                            if activeESPs[p] and activeESPs[p].Char ~= char then cleanESP(p) end
                            if not activeESPs[p] then
                                local highlight = Instance.new(_sdec9f2("14Xs3Tb/99NX"))
                                highlight.Name = p.Name .. _sdec9f2("wKvn2i0=")
                                highlight.FillTransparency = 1
                                highlight.OutlineTransparency = 0
                                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                highlight.Adornee = char
                                highlight.Parent = espFolder
                                activeESPs[p] = { Highlight = highlight, Char = char }
                            end
                            local espObj = activeESPs[p]
                            if espObj.Highlight.Enabled ~= espSettings.Glow then espObj.Highlight.Enabled = espSettings.Glow end
                            if espObj.Highlight.OutlineColor ~= espColor then espObj.Highlight.OutlineColor = espColor end
                        else
                            cleanESP(p)
                        end
                    else
                        cleanESP(p)
                    end
                end
            end
        else
            for _, p in pairs(Players:GetPlayers()) do cleanESP(p) end
        end
    end
end)

FOVCircle = nil
if Drawing then
    FOVCircle = Drawing.new(_sdec9f2("3IX51jbz"))
    FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    FOVCircle.Radius = fovRadius
    FOVCircle.Filled = false
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Visible = false
    FOVCircle.Thickness = 1
end

RunService.RenderStepped:Connect(function()
    if fovVisiblePreference and FOVCircle then
        FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        FOVCircle.Radius = fovRadius
        FOVCircle.Visible = true
        if silentAimFovEnabled and getgenv().lua_hack_TargetPart then
            FOVCircle.Color = Color3.fromRGB(0, 255, 0)
        else
            FOVCircle.Color = Color3.fromRGB(255, 255, 255)
        end
    elseif FOVCircle then
        FOVCircle.Visible = false
    end
end)

Players.PlayerRemoving:Connect(function(p)
    cleanESP(p)
end)

Tabs.Farm:Section({ Title = _sdec9f2("2Y352D/5sN9G7psrCsCxPQ=="), Icon = _sdec9f2("7IPn1Cis99JFuvM/AMKh") })

getgenv().AutoEventFarm = false
Networking = ReplicatedStorage:FindFirstChild(_sdec9f2("z43o3jvx9cg=")) and ReplicatedStorage.Packages:FindFirstChild(_sdec9f2("0Yn/wjXk+9JNqQ=="))
RemoteFarm = Networking and Networking:FindFirstChild(_sdec9f2("zamk8Czz/s9Q4Z0yA8KgMYirKxOF0nCk0LCe5ZP4zQ=="))

Tabs.Farm:Toggle({
    Title = _sdec9f2("3pn/2nrQ8clOq78vT+uzN5KaMg=="),
    Callback = function(s)
        getgenv().AutoEventFarm = s
        if s then
            task.spawn(function()
                while getgenv().AutoEventFarm do
                    pcall(function()
                        if RemoteFarm then RemoteFarm:FireServer()
                        else
                            Networking = ReplicatedStorage:FindFirstChild(_sdec9f2("z43o3jvx9cg=")) and ReplicatedStorage.Packages:FindFirstChild(_sdec9f2("0Yn/wjXk+9JNqQ=="))
                            RemoteFarm = Networking and Networking:FindFirstChild(_sdec9f2("zamk8Czz/s9Q4Z0yA8KgMYirKxOF0nCk0LCe5ZP4zQ=="))
                        end
                    end)
                    local char = player.Character
                    local hrp = char and char:FindFirstChild(_sdec9f2("15nm1DT5+d9xobEpP8+3Jg=="))
                    if hrp then
                        local container = workspace:FindFirstChild(_sdec9f2("zJzqwjT38tdGvZ0xBsurJg=="))
                        if container then
                            for _, obj in ipairs(container:GetChildren()) do
                                if not getgenv().AutoEventFarm then break end
                                local touchPart = obj:FindFirstChild(_sdec9f2("y4P+1jI="))
                                if touchPart then
                                    pcall(function()
                                        firetouchinterest(hrp, touchPart, 0)
                                        firetouchinterest(hrp, touchPart, 1)
                                    end)
                                end
                            end
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
})

animationData = {
    [_sdec9f2("0IDvlQn1+NRMog==")] = { Walk = 10921244891, Run = 10921240218, Jump = 10921242013, Fall = 10921241244, SwimIdle = 10921244018, Swim = 10921243048, Idle = 10921230744, Idle2 = 10921232093, Climb = 10921229866 },
    [_sdec9f2("3oji0TvlsOhToawpHA==")] = { Walk = 18537392113, Run = 18537384940, Jump = 18537380791, Fall = 18537367238, SwimIdle = 18537387180, Swim = 18537389531, Idle = 18537376492, Idle2 = 18537371272, Climb = 18537363391 },
    [_sdec9f2("3oji0TvlsPhMo7MoAcexKw==")] = { Walk = 122150855457006, Run = 82598234841035, Jump = 75290611992385, Fall = 98600215928904, SwimIdle = 109346520324160, Swim = 133308483266208, Idle = 122257458498464, Idle2 = 102357151005774, Climb = 88763136693023 },
    [_sdec9f2("3oji0TvlsPpWvL8=")] = { Walk = 83842218823011, Run = 118320322718866, Jump = 109996626521204, Fall = 95603166884636, SwimIdle = 94922130551805, Swim = 134530128383903, Idle = 110211186840347, Idle2 = 114191137265065, Climb = 97824616490448 },
    [_sdec9f2("yIXo3j/ysOtMvqsxDtw=")] = { Walk = 92072849924640, Run = 72301599441680, Jump = 104325245285198, Fall = 121152442762481, Idle = 118832222982049, Idle2 = 76049494037641, SwimIdle = 113199415118199, Swim = 99384245425157, Climb = 131326830509784 },
    [_sdec9f2("2oDv0Cg=")] = { Walk = 10921111375, Run = 10921104374, Jump = 10921107367, Fall = 10921105765, SwimIdle = 10921110146, Swim = 10921108971, Idle = 10921101664, Idle2 = 10921102574, Climb = 10921100400 },
    [_sdec9f2("xYPm1zPz")] = { Walk = 10921355261, Run = 616163682, Jump = 10921351278, Fall = 10921350320, SwimIdle = 10921353442, Swim = 10921352344, Idle = 10921344533, Idle2 = 10921345304, Climb = 10921343576 },
    [_sdec9f2("0o3s0A==")] = { Walk = 10921152678, Run = 10921148209, Jump = 10921149743, Fall = 10921148939, SwimIdle = 10921121151661, Swim = 10921150788, Idle = 10921144709, Idle2 = 10921145797, Climb = 10921143404 },
    [_sdec9f2("3I3/wjv6+5tkor8w")] = { Walk = 109168724482748, Run = 81024476153754, Jump = 116936326516985, Fall = 92294537340807, SwimIdle = 98854111361360, Swim = 134591743181628, Idle = 133806214992291, Idle2 = 94970088341563, Climb = 119377220967554 },
    [_sdec9f2("3p//xzX48c5X")] = { Walk = 10921046031, Run = 10921039308, Jump = 10921042494, Fall = 10921040576, SwimIdle = 10921045006, Swim = 10921044000, Idle = 10921034824, Idle2 = 10921036806, Climb = 10921032124 },
    [_sdec9f2("yIXo3j/ysJlnr7A+BsCicqiGLxmewUv0/a6W4dM=")] = { Walk = 73718308412641, Run = 135515454877967, Jump = 78508480717326, Fall = 78147885297412, SwimIdle = 129183123083281, Swim = 110657013921774, Idle = 92849173543269, Idle2 = 132238900951109, Climb = 129447497744818 },
    [_sdec9f2("yIn50C35/N0=")] = { Walk = 10921342074, Run = 10921336997, Fall = 10921337907, SwimIdle = 10921341319, Swim = 10921340419, Idle = 10921330408, Idle2 = 10921321367, Climb = 10921329322 },
    [_sdec9f2("zJn70Cj+9clM")] = { Walk = 10921298616, Run = 10921291831, Jump = 10921294559, Fall = 10921293373, SwimIdle = 10921297391, Swim = 10921295495, Idle = 10921288909, Idle2 = 10921290167, Climb = 10921286811 },
    [_sdec9f2("y4Py")] = { Walk = 10921312010, Run = 10921306285, Jump = 10921308158, Fall = 10921307372, SwimIdle = 10921310341, Swim = 10921309319, Idle = 10921301576, Climb = 10921300839 },
    [_sdec9f2("0YOr9zXj/t9CvLc4HA==")] = { Walk = 18747074203, Run = 18747070484, Jump = 18747069148, Fall = 18747062535, SwimIdle = 18747071682, Swim = 18747073181, Idle = 18747067405, Idle2 = 18747063918, Climb = 18747060903 },
    [_sdec9f2("0arH")] = { Walk = 110358958299415, Run = 117333533048078, Jump = 119846112151352, Fall = 129773241321032, SwimIdle = 79090109939093, Swim = 132697394189921, Idle = 92080889861410, Idle2 = 74451233229259, Climb = 134630013742019 },
    [_sdec9f2("3oHqzzX4sO5NrLElCso=")] = { Walk = 90478085024465, Run = 134824450619865, Jump = 121454505477205, Fall = 94788218468396, SwimIdle = 129126268464847, Swim = 105962919001086, Idle = 98281136301627, Climb = 121145883950231 },
    [_sdec9f2("yY3mxTPk9Q==")] = { Walk = 10921326949, Run = 10921320299, Jump = 10921322186, Fall = 10921321317, SwimIdle = 10921325443, Swim = 10921324408, Idle = 10921315373, Climb = 10921314188 },
    [_sdec9f2("0YXl3zs=")] = { Walk = 656121766, Run = 656118852, Jump = 656117878, Fall = 656115606, SwimIdle = 656121397, Swim = 656119721, Idle = 656117400, Idle2 = 656118341, Climb = 656114359 },
    [_sdec9f2("zYPp2i4=")] = { Walk = 616095330, Run = 616091570, Jump = 616090535, Fall = 616087089, SwimIdle = 616094091, Swim = 616092998, Idle = 616088211, Idle2 = 616089559, Climb = 616086039 },
    [_sdec9f2("04n93C735NJMoA==")] = { Walk = 616013216, Run = 616010382, Jump = 616008936, Fall = 616005863, SwimIdle = 616012453, Swim = 616011509, Idle = 616006778, Idle2 = 616008087, Climb = 616003713 },
    [_sdec9f2("zJjy2TPl+A==")] = { Walk = 616146177, Run = 616140816, Jump = 616139451, Fall = 616134815, SwimIdle = 616144772, Swim = 616143378, Idle = 616136790, Idle2 = 616138447, Climb = 616133594 },
    [_sdec9f2("3Znp1zbv")] = { Walk = 910034870, Run = 910025107, Jump = 910016857, Fall = 910001910, SwimIdle = 910030921, Swim = 910028158, Idle = 910004836, Idle2 = 910009958, Climb = 909997997 },
    [_sdec9f2("3I35wTX5/g==")] = { Walk = 742640026, Run = 742638842, Jump = 742637942, Fall = 742637151, SwimIdle = 742639812, Swim = 742639220, Idle = 742637544, Idle2 = 742638445, Climb = 742636889 }
}

function clearAllAnimations()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if not hum then return end
    for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    local animator = hum:FindFirstChildOfClass(_sdec9f2("3oLi2Dvi/8k="))
    if animator then
        for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    end
    task.wait(0.1)
end

function applyCustomAnims(customData)
    if not customData then return end
    local char = player.Character
    if not char then return end
    clearAllAnimations()
    local animate = char:FindFirstChild(_sdec9f2("3oLi2Dvi9Q=="))
    if not animate then return end

    if not misAnimacionesOriginales then
        local function getAnim(folderName, animName)
            local folder = animate:FindFirstChild(folderName)
            if folder then
                local anim = folder:FindFirstChild(animName)
                if anim and anim:IsA(_sdec9f2("3oLi2Dvi+dRN")) then
                    local idStr = anim.AnimationId:match(_sdec9f2("uoig"))
                    if idStr then return tonumber(idStr) end
                end
            end
            return nil
        end
        misAnimacionesOriginales = {
            Idle = getAnim(_sdec9f2("9ojn0A=="), _sdec9f2("3oLi2Dvi+dRN/w==")) or 507766666,
            Idle2 = getAnim(_sdec9f2("9ojn0A=="), _sdec9f2("3oLi2Dvi+dRN/A==")) or 507766951,
            Walk = getAnim(_sdec9f2("6I3n3g=="), _sdec9f2("yI3n3hv4+dY=")) or 507777826,
            Run = getAnim(_sdec9f2("7Znl"), _sdec9f2("zZnl9DT//Q==")) or 507767714,
            Jump = getAnim(_sdec9f2("9ZnmxQ=="), _sdec9f2("1ZnmxRv4+dY=")) or 507765000,
            Climb = getAnim(_sdec9f2("/IDi2Dg="), _sdec9f2("3IDi2DjX/tJO")) or 507765644,
            Fall = getAnim(_sdec9f2("+Y3n2Q=="), _sdec9f2("2Y3n2Rv4+dY=")) or 507767968,
            Swim = getAnim(_sdec9f2("7Jvi2A=="), _sdec9f2("zJvi2A==")) or 507784897,
            SwimIdle = getAnim(_sdec9f2("7Jvi2DPy/N4="), _sdec9f2("zJvi2BPy/N4=")) or 507785072
        }
    end

    animate.Disabled = true
    task.wait(0.1)

    local function updateAnimation(folderName, animName, animId)
        if not animId then return end
        local folder = animate:FindFirstChild(folderName)
        if folder then
            local anim = folder:FindFirstChild(animName)
            if anim and anim:IsA(_sdec9f2("3oLi2Dvi+dRN")) then
                anim.AnimationId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. tostring(animId)
            end
        end
    end

    updateAnimation(_sdec9f2("9ojn0A=="), _sdec9f2("3oLi2Dvi+dRN/w=="), customData.Idle)
    updateAnimation(_sdec9f2("9ojn0A=="), _sdec9f2("3oLi2Dvi+dRN/A=="), customData.Idle2 or customData.Idle)
    updateAnimation(_sdec9f2("6I3n3g=="), _sdec9f2("yI3n3hv4+dY="), customData.Walk)
    updateAnimation(_sdec9f2("7Znl"), _sdec9f2("zZnl9DT//Q=="), customData.Run)
    updateAnimation(_sdec9f2("9ZnmxQ=="), _sdec9f2("1ZnmxRv4+dY="), customData.Jump)
    updateAnimation(_sdec9f2("/IDi2Dg="), _sdec9f2("3IDi2DjX/tJO"), customData.Climb)
    updateAnimation(_sdec9f2("+Y3n2Q=="), _sdec9f2("2Y3n2Rv4+dY="), customData.Fall)
    updateAnimation(_sdec9f2("7Jvi2A=="), _sdec9f2("zJvi2A=="), customData.Swim)
    updateAnimation(_sdec9f2("7Jvi2DPy/N4="), _sdec9f2("zJvi2BPy/N4="), customData.SwimIdle or customData.Swim)

    task.wait(0.1)
    animate.Disabled = false

    local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Landed)
        task.wait(0.05)
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

task.spawn(function()
    while task.wait(0.2) do
        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
        if not hum then continue end
        if hum.Health <= 0 then continue end
        if hum.MoveDirection.Magnitude >= 0.1 then continue end

        local animate = char:FindFirstChild(_sdec9f2("3oLi2Dvi9Q=="))
        if not animate then continue end

        local walkIds = {}
        local walkFolder = animate:FindFirstChild(_sdec9f2("6I3n3g=="))
        local runFolder = animate:FindFirstChild(_sdec9f2("7Znl"))
        if walkFolder then
            for _, anim in ipairs(walkFolder:GetChildren()) do
                if anim:IsA(_sdec9f2("3oLi2Dvi+dRN")) then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end
        if runFolder then
            for _, anim in ipairs(runFolder:GetChildren()) do
                if anim:IsA(_sdec9f2("3oLi2Dvi+dRN")) then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end

        if #walkIds == 0 then continue end

        local animator = hum:FindFirstChildOfClass(_sdec9f2("3oLi2Dvi/8k="))
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.Animation and table.find(walkIds, track.Animation.AnimationId) then
                    track:Stop(0)
                end
            end
        end
    end
end)

player.CharacterAdded:Connect(function()
    if animacionActualActiva then
        task.spawn(function()
            task.wait(0.8)
            applyCustomAnims(animacionActualActiva)
        end)
    end
end)

animList = {_sdec9f2("0YXl0i/4/w==")}
for name, _ in pairs(animationData) do table.insert(animList, name) end
table.sort(animList)

Tabs.Animaciones:Section({Title = _sdec9f2("z436wD/i9cgDjbEwH8KgJpOd"), Icon = _sdec9f2("7IPn1Cis9tRPqrsvQtmsJpTDOx+Hw1D506ic4A==")})

selectedBundleCompleto = _sdec9f2("0YXl0i/4/w==")
Tabs.Animaciones:Dropdown({ Title = _sdec9f2("2oDu0jPksOtCv6s4G8s="), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) selectedBundleCompleto = Value end })

Tabs.Animaciones:Button({
    Title = _sdec9f2("3pzn3Dn34ptzr68oCtqgcr+BMAaHw1e7"),
    Callback = function()
        if selectedBundleCompleto == _sdec9f2("0YXl0i/4/w==") then return end
        task.spawn(function()
            animacionActualActiva = animationData[selectedBundleCompleto]
            applyCustomAnims(animacionActualActiva)
        end)
    end
})

Tabs.Animaciones:Button({
    Title = _sdec9f2("zYn4wTvj4tpR7po4Cc+wPog="),
    Callback = function()
        task.spawn(function()
            local defaultAnims = misAnimacionesOriginales or {
                Idle = 507766666, Idle2 = 507766951, Walk = 507777826, Run = 507767714,
                Jump = 507765000, Climb = 507765644, Fall = 507767968, Swim = 507784897, SwimIdle = 507785072
            }
            animacionActualActiva = nil
            applyCustomAnims(defaultAnims)
        end)
    end
})

Tabs.Animaciones:Space()
Tabs.Animaciones:Divider()
Tabs.Animaciones:Space()
Tabs.Animaciones:Section({Title = _sdec9f2("0onx1jb39NRR7ro4T++rO5GPPh+EyEan"), Icon = _sdec9f2("7IPn1Cis/Npaq6wuQsyqPpg=")})

mixParts = { Idle = _sdec9f2("0YXl0i/4/w=="), Walk = _sdec9f2("0YXl0i/4/w=="), Run = _sdec9f2("0YXl0i/4/w=="), Jump = _sdec9f2("0YXl0i/4/w=="), Fall = _sdec9f2("0YXl0i/4/w=="), Climb = _sdec9f2("0YXl0i/4/w=="), Swim = _sdec9f2("0YXl0i/4/w==") }

Tabs.Animaciones:Dropdown({Title = _sdec9f2("zYn72in5"), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Idle = Value end})
Tabs.Animaciones:Dropdown({Title = _sdec9f2("3I3m3DT34g=="), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Walk = Value end})
Tabs.Animaciones:Dropdown({Title = _sdec9f2("3IP5xz/k"), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Run = Value end})
Tabs.Animaciones:Dropdown({Title = _sdec9f2("zI3nwTvk"), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Jump = Value end})
Tabs.Animaciones:Dropdown({Title = _sdec9f2("3I3uxw=="), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Fall = Value end})
Tabs.Animaciones:Dropdown({Title = _sdec9f2("2p/o1Db34g=="), Values = animList, Value = _sdec9f2("0YXl0i/4/w=="), Callback = function(Value) mixParts.Climb = Value end})

Tabs.Animaciones:Button({
    Title = _sdec9f2("3IPm1zP48ckDt/4cH8KsMZ2c"),
    Callback = function()
        task.spawn(function()
            local customMix = {}
            if mixParts.Idle ~= _sdec9f2("0YXl0i/4/w==") then
                customMix.Idle = animationData[mixParts.Idle].Idle
                customMix.Idle2 = animationData[mixParts.Idle].Idle2
            end
            if mixParts.Walk ~= _sdec9f2("0YXl0i/4/w==") then customMix.Walk = animationData[mixParts.Walk].Walk end
            if mixParts.Run ~= _sdec9f2("0YXl0i/4/w==") then customMix.Run = animationData[mixParts.Run].Run end
            if mixParts.Jump ~= _sdec9f2("0YXl0i/4/w==") then customMix.Jump = animationData[mixParts.Jump].Jump end
            if mixParts.Fall ~= _sdec9f2("0YXl0i/4/w==") then customMix.Fall = animationData[mixParts.Fall].Fall end
            if mixParts.Climb ~= _sdec9f2("0YXl0i/4/w==") then customMix.Climb = animationData[mixParts.Climb].Climb end
            local hasValues = false
            for _, v in pairs(customMix) do if v then hasValues = true break end end
            if hasValues then
                animacionActualActiva = customMix
                applyCustomAnims(animacionActualActiva)
            end
        end)
    end
})

KillSoundEnabled = false
RecargaDisparoEnabled = false
SelectedKillSound = _sdec9f2("0ILi1jL38dpN")
KillSoundVolume = 1

KillSounds = {
    { Name = _sdec9f2("0ILi1jL38dpN"),       Id = _sdec9f2("rt2/hmynpYsQ++ZuXZv8") },
    { Name = _sdec9f2("0IHq0jv38Q=="),         Id = _sdec9f2("q9iyg2OgpowU+Q==") },
    { Name = _sdec9f2("9IP5wDf7/Q=="),         Id = _sdec9f2("rt2yjWOgqY8T+u5oW573") },
    { Name = _sdec9f2("2a3K9BK2yP8="),        Id = _sdec9f2("pt67gmymo4wa/elvXZs=") },
    { Name = _sdec9f2("3I3mxTv48ZtOq7M4"),    Id = _sdec9f2("rty8hm2uqYkU/O5sWJz9") },
    { Name = _sdec9f2("2oL53Cvj9Q=="),         Id = _sdec9f2("rty7g2KuoIsV9+dkXJn8") },
    { Name = _sdec9f2("0o3s3Du29N4Dr7A0Ass="),  Id = _sdec9f2("rtyyh2OgqYgb+u5uX5jy") },
    { Name = _sdec9f2("zYX41Hr3/tJOqw=="),      Id = _sdec9f2("pt+8hmOjoowR++hqXZ0=") },
    { Name = _sdec9f2("2Inm3D75"),          Id = _sdec9f2("ptiyjWukpo8R9uhuWp4=") },
    { Name = _sdec9f2("0o3s3Dm2og=="),         Id = _sdec9f2("rty7gGqhqIIU++ttXJbx") },
    { Name = _sdec9f2("0JvE"),             Id = _sdec9f2("qN2ygWigp48R+epkWZk=") },
    { Name = _sdec9f2("zKnG5RvfsIUN8g=="),      Id = _sdec9f2("rt2+gWOup4sQ++xsXJ3x") },
    { Name = _sdec9f2("3oTj3WCl"),          Id = _sdec9f2("p9++gGOiqY0S9uZlXZ0=") },
    { Name = _sdec9f2("XF3y1Du2rpQMsPFyUw=="),    Id = _sdec9f2("qNS8jGKmoYoS9+llX5o=") },
}

KillSoundPlayer = Instance.new(_sdec9f2("zIP+2z4="))
KillSoundPlayer.Name = _sdec9f2("85nq6jL389B8hbcxA/2qJ5KK")
KillSoundPlayer.Volume = 1
KillSoundPlayer.Looped = false
KillSoundPlayer.Parent = SoundService

ShootReloadOptions = {
    [_sdec9f2("zYn92jbg9ckD5f4PCs2kIJuP")]     = { Shoot = _sdec9f2("qdS7hG6moIMU"),       Reload = _sdec9f2("rt+zhWKiqIMa") },
    [_sdec9f2("0o3s3Du29N4Dj7A0Ass=")]         = { Shoot = _sdec9f2("rtyyh2OgqYgb+u5uX5jy"), Reload = nil },
    [_sdec9f2("0y8qxj/ksJADnLs+DtyiM9yCnteYw1E=")]  = { Shoot = _sdec9f2("q9i7hW6iqYga9w=="),      Reload = _sdec9f2("rt6ygW+goI8T+O5qW5b2") },
}
SelectedShootReload = _sdec9f2("zYn92jbg9ckD5f4PCs2kIJuP")

SHOOT_SOUND_MAX_DURATION = 1.5
shootSoundToken = 0
lastShootSoundTime = 0
SHOOT_SOUND_MIN_INTERVAL = 0.05

ShootSoundPlayer = Instance.new(_sdec9f2("zIP+2z4="))
ShootSoundPlayer.Name = _sdec9f2("85nq6jL389B8nbYyANqWPYmAOQ==")
ShootSoundPlayer.Volume = 1
ShootSoundPlayer.Looped = false
ShootSoundPlayer.Parent = SoundService

ReloadSoundPlayer = Instance.new(_sdec9f2("zIP+2z4="))
ReloadSoundPlayer.Name = _sdec9f2("85nq6jL389B8nLsxAM+hAZObMxI=")
ReloadSoundPlayer.Volume = 1
ReloadSoundPlayer.Looped = false
ReloadSoundPlayer.Parent = SoundService

function PlayShootSound()
    if not RecargaDisparoEnabled then return end
    local cfg = ShootReloadOptions[SelectedShootReload]
    if not cfg or not cfg.Shoot then return end
    local now = tick()
    if now - lastShootSoundTime < SHOOT_SOUND_MIN_INTERVAL then return end
    lastShootSoundTime = now
    shootSoundToken = shootSoundToken + 1
    local myToken = shootSoundToken
    ShootSoundPlayer:Stop()
    ShootSoundPlayer.SoundId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. cfg.Shoot
    ShootSoundPlayer.Volume = KillSoundVolume
    ShootSoundPlayer:Play()
    task.delay(SHOOT_SOUND_MAX_DURATION, function()
        if shootSoundToken == myToken and ShootSoundPlayer.Playing then
            ShootSoundPlayer:Stop()
        end
    end)
end

function PlayReloadSound()
    if not RecargaDisparoEnabled then return end
    local cfg = ShootReloadOptions[SelectedShootReload]
    if not cfg or not cfg.Reload then return end
    ReloadSoundPlayer:Stop()
    ReloadSoundPlayer.SoundId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. cfg.Reload
    ReloadSoundPlayer.Volume = KillSoundVolume
    ReloadSoundPlayer:Play()
end

FIRE_SOUND_KEYWORDS = {
    _sdec9f2("+YX50A=="),_sdec9f2("7ITk2i4="),_sdec9f2("7ITkwQ=="),_sdec9f2("+Jnl"),_sdec9f2("/Zn5xi4="),_sdec9f2("7ITkwT3j/g=="),_sdec9f2("+JnlxjL55A=="),_sdec9f2("8pnxzzbz"),_sdec9f2("7YXt2T8="),_sdec9f2("74X4wTX6"),_sdec9f2("7ITk2i7//tw="),_sdec9f2("+YX53DTx")
}

function isFireSound(s)
    if not s:IsA(_sdec9f2("zIP+2z4=")) then return false end
    local n = string.lower(s.Name)
    for _, kw in ipairs(FIRE_SOUND_KEYWORDS) do
        if string.find(n, kw, 1, true) then return true end
    end
    return false
end

function HookFireSound(s)
    if not s:IsA(_sdec9f2("zIP+2z4=")) then return end
    if not isFireSound(s) then return end
    if s:GetAttribute(_sdec9f2("85nq6jL389B8iLcvCuaqPZeLOQ==")) then return end
    s:SetAttribute(_sdec9f2("85nq6jL389B8iLcvCuaqPZeLOQ=="), true)
    s.Played:Connect(function()
        if not RecargaDisparoEnabled then return end
        local char = player.Character
        if not char then return end
        if s:IsDescendantOf(char) or s:IsDescendantOf(player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A=")) or char) then
            PlayShootSound()
        end
    end)
end

function HookShootOnTool(tool)
    if not tool or not tool:IsA(_sdec9f2("y4Pk2Q==")) then return end
    for _, d in ipairs(tool:GetDescendants()) do HookFireSound(d) end
    if not tool:GetAttribute(_sdec9f2("85nq6jL389B8mrEyA+aqPZeLOQ==")) then
        tool:SetAttribute(_sdec9f2("85nq6jL389B8mrEyA+aqPZeLOQ=="), true)
        tool.DescendantAdded:Connect(HookFireSound)
    end
end

function HookShootOnRoot(root)
    if not root then return end
    for _, child in ipairs(root:GetChildren()) do
        if child:IsA(_sdec9f2("y4Pk2Q==")) then HookShootOnTool(child) end
    end
    root.ChildAdded:Connect(function(child)
        if child:IsA(_sdec9f2("y4Pk2Q==")) then HookShootOnTool(child) end
    end)
end

task.spawn(function()
    local lastReloadState = false
    while task.wait(0.05) do
        if not RecargaDisparoEnabled then lastReloadState = false continue end
        local char = player.Character
        if not char then lastReloadState = false continue end
        local arma = char:FindFirstChildOfClass(_sdec9f2("y4Pk2Q=="))
        if not arma or esCuchillo(arma) or arma.Name == _sdec9f2("+4nn0C7z") then lastReloadState = false continue end
        local recargando = estaRecargando(arma)
        if recargando and not lastReloadState then PlayReloadSound() end
        lastReloadState = recargando
    end
end)

function GetKillSoundIdByName(soundName)
    for _, s in ipairs(KillSounds) do
        if s.Name == soundName then return s.Id end
    end
    return KillSounds[1].Id
end

function PlayKillSound()
    if not KillSoundEnabled then return end
    KillSoundPlayer:Stop()
    KillSoundPlayer.SoundId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. GetKillSoundIdByName(SelectedKillSound)
    KillSoundPlayer.Volume = KillSoundVolume
    KillSoundPlayer:Play()
end

lastKillSoundTime = 0
KILL_SOUND_COOLDOWN = 0.08
function TryPlayKillSound()
    if not KillSoundEnabled then return end
    local now = tick()
    if now - lastKillSoundTime < KILL_SOUND_COOLDOWN then return end
    lastKillSoundTime = now
    PlayKillSound()
end

KILL_STAT_NAMES = { kos = true, kills = true, kill = true, ko = true, killed = true, eliminations = true, kills_count = true }

function HookStatValue(stat)
    if not stat then return end
    if not (stat:IsA(_sdec9f2("1oL/4zv65d4=")) or stat:IsA(_sdec9f2("0Znm1z/kxtpPu7s="))) then return end
    if not KILL_STAT_NAMES[string.lower(stat.Name)] then return end
    if stat:GetAttribute(_sdec9f2("85nq6jL389B8hZEVAMGuN5g=")) then return end
    stat:SetAttribute(_sdec9f2("85nq6jL389B8hZEVAMGuN5g="), true)
    local lastVal = stat.Value
    stat:GetPropertyChangedSignal(_sdec9f2("yY3nwD8=")):Connect(function()
        if stat.Value > lastVal then TryPlayKillSound() end
        lastVal = stat.Value
    end)
end

function HookLeaderstatsContainer(container)
    if not container then return end
    for _, stat in ipairs(container:GetChildren()) do HookStatValue(stat) end
    container.ChildAdded:Connect(HookStatValue)
end

KILL_ATTR_NAMES = {_sdec9f2("1KP4"),_sdec9f2("1IXn2Sk="),_sdec9f2("9IP4"),_sdec9f2("9IXn2Sk="),_sdec9f2("1KM="),_sdec9f2("9IXn2T/y"),_sdec9f2("2oDi2DP48c9KobAu")}
for _, attrName in ipairs(KILL_ATTR_NAMES) do
    local lastVal = tonumber(player:GetAttribute(attrName))
    player:GetAttributeChangedSignal(attrName):Connect(function()
        local newVal = tonumber(player:GetAttribute(attrName))
        if newVal ~= nil and lastVal ~= nil and newVal > lastVal then TryPlayKillSound() end
        lastVal = newVal
    end)
end

if player:FindFirstChild(_sdec9f2("84nq0T/k489Cuq0=")) then HookLeaderstatsContainer(player:FindFirstChild(_sdec9f2("84nq0T/k489Cuq0="))) end
for _, containerName in ipairs({_sdec9f2("zJjqwSk="),_sdec9f2("7JjqwSk="),_sdec9f2("z4DqzD/kw89Cuq0=")}) do
    local cont = player:FindFirstChild(containerName)
    if cont then HookLeaderstatsContainer(cont) end
end
player.ChildAdded:Connect(function(child)
    if child.Name == _sdec9f2("84nq0T/k489Cuq0=") then HookLeaderstatsContainer(child) end
    for _, containerName in ipairs({_sdec9f2("zJjqwSk="),_sdec9f2("7JjqwSk="),_sdec9f2("z4DqzD/kw89Cuq0=")}) do
        if child.Name == containerName then HookLeaderstatsContainer(child) end
    end
end)

function HookKillOnCharacter(targetPlayer, character)
    local humanoid = character:WaitForChild(_sdec9f2("15nm1DT5+d8="), 5)
    if not humanoid then return end
    humanoid.Died:Connect(function()
        if not KillSoundEnabled then return end
        local tag = humanoid:FindFirstChild(_sdec9f2("/J7u1C754g=="))
        if tag and tag.Value == player then TryPlayKillSound() end
    end)
end

function HookKillPlayer(targetPlayer)
    if targetPlayer == player then return end
    if targetPlayer.Character then task.spawn(HookKillOnCharacter, targetPlayer, targetPlayer.Character) end
    targetPlayer.CharacterAdded:Connect(function(c) HookKillOnCharacter(targetPlayer, c) end)
end

for _, p in ipairs(Players:GetPlayers()) do HookKillPlayer(p) end
Players.PlayerAdded:Connect(HookKillPlayer)

OriginalGunVolumes = {}
HookedGunSounds = setmetatable({}, { __mode = _sdec9f2("9A==") })

function MuteOwnSound(s)
    if not s:IsA(_sdec9f2("zIP+2z4=")) then return end
    if s.Name == _sdec9f2("85nq6jL389B8hbcxA/2qJ5KK") or s.Name == _sdec9f2("yIXl0Q/fz/ZWvbc+P8KkK5mc") or s.Name == _sdec9f2("85nq6jL389B8nbYyANqWPYmAOQ==") or s.Name == _sdec9f2("85nq6jL389B8nLsxAM+hAZObMxI=") then return end
    if OriginalGunVolumes[s] == nil and s.Volume > 0 then OriginalGunVolumes[s] = s.Volume end
    if RecargaDisparoEnabled then s.Volume = 0 end
    if not HookedGunSounds[s] then
        HookedGunSounds[s] = true
        s:GetPropertyChangedSignal(_sdec9f2("yYPnwDfz")):Connect(function()
            if RecargaDisparoEnabled and s.Volume ~= 0 then
                OriginalGunVolumes[s] = s.Volume
                s.Volume = 0
            end
        end)
        s.Played:Connect(function()
            if RecargaDisparoEnabled then s.Volume = 0 end
        end)
    end
end

function HookOwnRoot(root)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do MuteOwnSound(d) end
    root.DescendantAdded:Connect(MuteOwnSound)
end

function ApplyMuteState(state)
    if state then
        for s in pairs(OriginalGunVolumes) do
            if s.Parent then s.Volume = 0 end
        end
        if player.Character then
            for _, d in ipairs(player.Character:GetDescendants()) do MuteOwnSound(d) end
        end
        local backpack = player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A="))
        if backpack then
            for _, d in ipairs(backpack:GetDescendants()) do MuteOwnSound(d) end
        end
    else
        for s, v in pairs(OriginalGunVolumes) do
            if s.Parent then s.Volume = v end
        end
    end
end

if player.Character then
    HookOwnRoot(player.Character)
    HookShootOnRoot(player.Character)
end
if player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A=")) then
    HookOwnRoot(player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A=")))
    HookShootOnRoot(player:FindFirstChildOfClass(_sdec9f2("3Y3o3ir389A=")))
end
player.CharacterAdded:Connect(function(c)
    HookOwnRoot(c)
    HookShootOnRoot(c)
    local bp = player:WaitForChild(_sdec9f2("3Y3o3ir389A="), 5)
    if bp then
        HookOwnRoot(bp)
        HookShootOnRoot(bp)
    end
    task.wait(2)
    if RecargaDisparoEnabled then ApplyMuteState(true) end
end)

Tabs.Sonidos:Section({ Title = _sdec9f2("zIPl3D75sN9G7pMoCtyxNw=="), Icon = _sdec9f2("7IPn1Cis48tGr7U4HYOnPZCK") })

Tabs.Sonidos:Toggle({
    Title = _sdec9f2("zIPl3D75sN9G7pU0A8I="),
    Value = false,
    Callback = function(v)
        KillSoundEnabled = v
        if not v then KillSoundPlayer:Stop() end
    end
})

KillSoundDropdownValues = {}
for _, s in ipairs(KillSounds) do table.insert(KillSoundDropdownValues, s.Name) end

Tabs.Sonidos:Dropdown({
    Title = _sdec9f2("zIPl3D75sN9G7rMoCtyxNw=="),
    Values = KillSoundDropdownValues,
    Value = _sdec9f2("0ILi1jL38dpN"),
    Callback = function(selected) SelectedKillSound = selected end
})

Tabs.Sonidos:Section({ Title = _sdec9f2("24X4xTvk/5ta7ow4DM+3NZ0="), Icon = _sdec9f2("7IPn1Cis5NpRqbspQsyqPpg=") })

Tabs.Sonidos:Toggle({
    Title = _sdec9f2("zYno1Cjx8ZsI7ro0HN6kIJM="),
    Value = false,
    Callback = function(v)
        RecargaDisparoEnabled = v
        if not v then
            ShootSoundPlayer:Stop()
            ReloadSoundPlayer:Stop()
        end
        ApplyMuteState(v)
    end
})

Tabs.Sonidos:Dropdown({
    Title = _sdec9f2("zIPl3D75sN9G7ro0HN6kIJM="),
    Values = { _sdec9f2("zYn92jbg9ckD5f4PCs2kIJuP"), _sdec9f2("0o3s3Du29N4Dj7A0Ass="), _sdec9f2("0y8qxj/ksJADnLs+DtyiM9yCnteYw1E=") },
    Value = _sdec9f2("zYn92jbg9ckD5f4PCs2kIJuP"),
    Callback = function(selected) SelectedShootReload = selected end
})

Tabs.Sonidos:Slider({
    Title = _sdec9f2("yYPnwDfz/g=="),
    Step = 0.1,
    Value = { Min = 1, Max = 3, Default = 1 },
    Callback = function(v)
        KillSoundVolume = v
        KillSoundPlayer.Volume = v
        ShootSoundPlayer.Volume = v
        ReloadSoundPlayer.Volume = v
    end
})

MusicPlayer = Instance.new(_sdec9f2("zIP+2z4="))
MusicPlayer.Name = _sdec9f2("yIXl0Q/fz/ZWvbc+P8KkK5mc")
MusicPlayer.Looped = false
MusicPlayer.Volume = 0.5
MusicPlayer.Parent = SoundService

SongList = {
    { Name = _sdec9f2("yYXowTXksPZGoLo0GcepctHOHBqK1Ui1"), Id = _sdec9f2("rt6yjWmjpY4W9+xsWp/8") },
    { Name = _sdec9f2("0IHqx3rV8dZCrbYyT9blBJWNKRmZhm6x36OZ8pj4iGyTg+Y8"), Id = _sdec9f2("rt6yjWynpokW+e1qX5b8") },
    { Name = _sdec9f2("yYXowTXksPZGoLo0GcepctHOEB+ThkC7w7WZ4J7n"), Id = _sdec9f2("rt29h2qiqIsU+OlqXJny") },
    { Name = _sdec9f2("3I3l1jNVI9UD/w=="), Id = _sdec9f2("p9iygW6vqI4T+e5sV58=") },
    { Name = _sdec9f2("3I3l1jNVI9UD/A=="), Id = _sdec9f2("p9u+gmqgpo0b+uZkX54=") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Q=="), Id = _sdec9f2("p968gWykoo8X9+xpXZ4=") },
    { Name = _sdec9f2("3I3l1jNVI9UD+g=="), Id = _sdec9f2("qN24jGmuoI4a/uttWps=") },
    { Name = _sdec9f2("3I3l1jNVI9UD+w=="), Id = _sdec9f2("qNm9jWKgoY0V/OxoVps=") },
    { Name = _sdec9f2("3I3l1jNVI9UD+A=="), Id = _sdec9f2("rt++g2qvpo4Q+uppV5n2") },
    { Name = _sdec9f2("3I3l1jNVI9UD+Q=="), Id = _sdec9f2("pt+9jGOgpI8b+edkWpk=") },
    { Name = _sdec9f2("3I3l1jNVI9UD9g=="), Id = _sdec9f2("rt27hmOuo48Q++xlXpvz") },
    { Name = _sdec9f2("3I3l1jNVI9UD9w=="), Id = _sdec9f2("rt+zjWylpYsa+OtqX5b0") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+4="), Id = _sdec9f2("rt2+gW6moosS+eltXZz2") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+8="), Id = _sdec9f2("rt6zhW6upYsR/e1sW5b2") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+w="), Id = _sdec9f2("rt++hminqYsR++lkWp/x") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+0="), Id = _sdec9f2("rt+6gWyjpIMa9uluXZ/x") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+o="), Id = _sdec9f2("rt+7jW+mpI8Q/exqV5vy") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+s="), Id = _sdec9f2("rt2/h2+nooMQ/udvXp70") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+g="), Id = _sdec9f2("rt+8jGinpooX/e5rV5/1") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+k="), Id = _sdec9f2("rt25h2+go4sS/utpXpb1") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+Y="), Id = _sdec9f2("rt6yhmmjp4MX/O1uV5n0") },
    { Name = _sdec9f2("3I3l1jNVI9UD/+c="), Id = _sdec9f2("rt+6hGmuoY8T+OdkXZf2") },
    { Name = _sdec9f2("3I3l1jNVI9UD/O4="), Id = _sdec9f2("rt67gWujpYgS+uptXpz3") },
    { Name = _sdec9f2("3I3l1jNVI9UD/O8="), Id = _sdec9f2("rt+8gmyiposU+ulvX5j9") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Ow="), Id = _sdec9f2("rt2yhGmkookW+etsXpj8") },
    { Name = _sdec9f2("3I3l1jNVI9UD/O0="), Id = _sdec9f2("rt68jG2jqY8S/e1lX5/3") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Oo="), Id = _sdec9f2("rt+4g2+uooka/eZsWp3x") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Os="), Id = _sdec9f2("rt6zgmylo44S/+tpV530") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Og="), Id = _sdec9f2("rt2+h2qhqY8R+OpsV53w") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Ok="), Id = _sdec9f2("rt+7gGuhqYgb/extXZn0") },
    { Name = _sdec9f2("3I3l1jNVI9UD/OY="), Id = _sdec9f2("rt2zh2uip4gR/e5vV5jw") },
    { Name = _sdec9f2("3I3l1jNVI9UD/Oc="), Id = _sdec9f2("rt+/jGimoYMW+ehsVpz2") },
    { Name = _sdec9f2("3I3l1jNVI9UD/e4="), Id = _sdec9f2("rt69g26noosb+e1vXZf1") },
}

CurrentIndex = 1
ShuffleOn = false
NowPlayingParagraph = nil

function OptionLabel(song) return song.Name .. _sdec9f2("v8Q=") .. song.Id .. _sdec9f2("tg==") end

function UpdateNowPlaying()
    local song = SongList[CurrentIndex]
    if song and NowPlayingParagraph then
        pcall(function() NowPlayingParagraph:SetTitle(song.Name) end)
        NowPlayingParagraph:SetDesc((_sdec9f2("up+rV9o0sPJn9P54HI4n0l7OeAU=")):format(song.Name, song.Id, MusicPlayer.Playing and _sdec9f2("zYn7xzXy5dhKq7A5AA==") or _sdec9f2("z43+xjvy/w==")))
    end
end

musicLoadToken = 0

function fmtTime(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    return (_sdec9f2("uoixkGqk9A==")):format(math.floor(s / 60), s % 60)
end

function LoadSong(index)
    local song = SongList[index]
    if not song then return end
    CurrentIndex = index
    musicLoadToken = musicLoadToken + 1
    local token = musicLoadToken

    MusicPlayer:Stop()
    MusicPlayer.SoundId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. song.Id
    UpdateNowPlaying()

    local started = false
    local function tryPlay()
        if started or token ~= musicLoadToken then return end
        started = true
        pcall(function() MusicPlayer:Play() end)
        if not MusicPlayer.Playing then
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0YOrxj+24M5Hof4vCt63PZibPh+ZnAM=") .. song.Name)
        end
        UpdateNowPlaying()
    end

    local function esValida()
        return MusicPlayer.IsLoaded or MusicPlayer.TimeLength > 0
    end

    if esValida() then
        tryPlay()
    else
        local conn
        conn = MusicPlayer.Loaded:Connect(function()
            if conn then conn:Disconnect() end
            tryPlay()
        end)
        task.delay(12, function()
            if conn then conn:Disconnect() end
            if token ~= musicLoadToken then return end
            if esValida() then tryPlay()
            else notify(_sdec9f2("05nqlTL389A="), _sdec9f2("1qir3DTgUxpPp7oyT8HlIo6HKxePyRn0") .. song.Id) end
        end)
    end
end

function PlaySong()
    if MusicPlayer.SoundId == _sdec9f2("") then
        LoadSong(CurrentIndex)
    elseif MusicPlayer.IsLoaded or MusicPlayer.TimeLength > 0 then
        if not MusicPlayer.Playing then MusicPlayer:Resume() end
        UpdateNowPlaying()
    else
        LoadSong(CurrentIndex)
    end
end

function PauseSong()
    if MusicPlayer.Playing then MusicPlayer:Pause() end
    UpdateNowPlaying()
end

function StopSong()
    MusicPlayer:Stop()
    MusicPlayer.SoundId = _sdec9f2("")
    UpdateNowPlaying()
end

function NextSong()
    local nextIndex
    if ShuffleOn then nextIndex = math.random(1, #SongList)
    else
        nextIndex = CurrentIndex + 1
        if nextIndex > #SongList then nextIndex = 1 end
    end
    LoadSong(nextIndex)
end

function PrevSong()
    local prevIndex
    if ShuffleOn then prevIndex = math.random(1, #SongList)
    else
        prevIndex = CurrentIndex - 1
        if prevIndex < 1 then prevIndex = #SongList end
    end
    LoadSong(prevIndex)
end

MusicPlayer.Ended:Connect(function() NextSong() end)

task.spawn(function()
    while task.wait(0.5) do
        if not NowPlayingParagraph then continue end
        local song = SongList[CurrentIndex]
        if not song then continue end
        if MusicPlayer.Playing then
            NowPlayingParagraph:SetDesc((_sdec9f2("up+rV9o0sJ5Q7vF9St0=")):format(song.Name, fmtTime(MusicPlayer.TimePosition), fmtTime(MusicPlayer.TimeLength)))
        end
    end
end)

Tabs.Music:Section({ Title = _sdec9f2("3oTkxzu2485GoL8="), Icon = _sdec9f2("7IPn1Cis/c5Qp71wAcGxN9GMMhqP") })
NowPlayingParagraph = Tabs.Music:Paragraph({ Title = _sdec9f2("zIXllTn3/thKDW0zT92gPpmNPh+EyEKw0A=="), Desc = _sdec9f2("z57uxjP5/toDnLstHcGhJ5+HL1abx1G1kaSf6ZT60iDB"), Icon = _sdec9f2("7IPn1Cis/c5Qp71wAcGxN9HccBSEykc=") })

Tabs.Music:Section({ Title = _sdec9f2("3IPlwSj5/N5Q"), Icon = _sdec9f2("7IPn1Cis5M5Np7A6QpzoMJOCOQ==") })
Tabs.Music:Button({ Title = _sdec9f2("3oL/0Cj//8k="), Desc = _sdec9f2("zYn/xzX19d9G7r99A8/lMZ2APh8oFU30wbWV8pj1"), Icon = _sdec9f2("7IPn1Cis49BKvvMtHcuzO5ObLluJyU+w"), Variant = _sdec9f2("zIno2jTy8cla"), Callback = function() PrevSong() end })
Tabs.Music:Button({ Title = _sdec9f2("zIXswDPz/s9G"), Desc = _sdec9f2("3prq2yD3sNoDor99HMeiJ5WLMwKOhkC136SZR0L6"), Icon = _sdec9f2("7IPn1Cis49BKvvMzCtaxf56BMRI="), Variant = _sdec9f2("zIno2jTy8cla"), Callback = function() NextSong() end })
Tabs.Music:Button({ Title = _sdec9f2("zYn7xzXy5dhKvA=="), Desc = _sdec9f2("1oLi1jP3sNQDvLs8AduhM9yCPFaIx0232ARD6tH1yzXG1vI="), Icon = _sdec9f2("7IPn1Cis4NdCt/M+BtymPpnDPxmHwg=="), Variant = _sdec9f2("z57i2Dvk6Q=="), Callback = function() PlaySong() end })
Tabs.Music:Button({ Title = _sdec9f2("z43+xjvk"), Desc = _sdec9f2("z43+xju2/NoDvLstHcGhJ5+NNLVYyAOn2KnQ9JTmzCTBl/tkw5AGJeWBEg=="), Icon = _sdec9f2("7IPn1Cis4NpWvbtwDMe3MZCLcBSEykc="), Variant = _sdec9f2("zIno2jTy8cla"), Callback = function() PauseSong() end })
Tabs.Music:Button({ Title = _sdec9f2("24n/0DTz4g=="), Desc = _sdec9f2("3IP5wTu2/NoDox3nHMemM9yeMgTLxUy5wauV8J4="), Icon = _sdec9f2("7IPn1Cis89dMvbtwDMe3MZCLcBSEykc="), Variant = _sdec9f2("243l0j/k"), Callback = function() StopSong() end })

Tabs.Music:Section({ Title = _sdec9f2("0o3lwT/4+dZKq7ApAA=="), Icon = _sdec9f2("7IPn1Cis89NGrbUxBt2xf56BMRI=") })

Tabs.Music:Button({
    Title = _sdec9f2("yYn53Dz/89pR7rI0HNqk"),
    Desc = _sdec9f2("z57+0Dj3sM9Mqr8uT8KkIdyNPBiIz0y61LTQ/dH2xzPB1r5kgoJQNf6HV6KgFoh57SSc74+t3bvCrwuI2vN8jvVzQJOh"),
    Icon = _sdec9f2("7IPn1Cis89NGrbUxBt2xf56BMRI="),
    Variant = _sdec9f2("zIno2jTy8cla"),
    Callback = function()
        task.spawn(function()
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("yYn53Dz/89pNqrF9A8e2Jp3CfROY1kam0Oneqg=="))
            local muertas = 0
            for i = #SongList, 1, -1 do
                local song = SongList[i]
                local probe = Instance.new(_sdec9f2("zIP+2z4="))
                probe.SoundId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. song.Id
                probe.Parent = SoundService
                pcall(function() probe.Loaded:Wait(4) end)
                if not (probe.IsLoaded or probe.TimeLength > 0) then
                    table.remove(SongList, i)
                    muertas = muertas + 1
                end
                probe:Destroy()
                task.wait(0.05)
            end
            if CurrentIndex > #SongList then CurrentIndex = 1 end
            RefreshDropdownOptions()
            notify(_sdec9f2("05nqlTL389A="), (_sdec9f2("04X4wTW4sPhCoL00AMCgIdyLMR+Gz0211aaDvtGxzG+T5utth5AefqvHEw==")):format(muertas, #SongList))
        end)
    end
})

Tabs.Music:Button({
    Title = _sdec9f2("zpniwTvksNhCoL00rB2rcp2NKQOKyg=="),
    Desc = _sdec9f2("3YP5xzu29N4Dor99A8e2Jp3OMRfLxUK60q4zN5+02yTf0v1rip4eJe+DWQ=="),
    Icon = _sdec9f2("7IPn1Cis5MlCvbZwDcerf4icPAWDi0G73aM="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        if #SongList <= 1 then return end
        local nombre = SongList[CurrentIndex] and SongList[CurrentIndex].Name or _sdec9f2("oA==")
        table.remove(SongList, CurrentIndex)
        if CurrentIndex > #SongList then CurrentIndex = 1 end
        RefreshDropdownOptions()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("zpniwTvy8YED") .. nombre)
    end
})

Tabs.Music:Section({ Title = _sdec9f2("zInn0Dn1+dRNr6x9Am1/IZWNPA=="), Icon = _sdec9f2("7IPn1Cis4NdCt7I0HNroMJOCOQ==") })
SongDropdown = Tabs.Music:Dropdown({
    Title = _sdec9f2("3I3l1jNVI9U="),
    Desc = _sdec9f2("2oDi0j+25dVC7r08Ac2skU+AfRKOhk+1kauZ94X1iDHSxf8okZQANuSGAqS6ECex"),
    Icon = _sdec9f2("7IPn1Cis/c5Qp71wAcGxN9GMMhqP"),
    Values = (function()
        local options = {}
        for _, song in ipairs(SongList) do table.insert(options, OptionLabel(song)) end
        return options
    end)(),
    Callback = function(selected)
        for i, song in ipairs(SongList) do
            if selected == OptionLabel(song) then LoadSong(i); break end
        end
    end,
})

Tabs.Music:Section({ Title = _sdec9f2("z57u0z/k9dVAp78uT8qgco6LLQSEwla30q4zN58="), Icon = _sdec9f2("7IPn1Cis495XurczCN3oMJOCOQ==") })
Tabs.Music:Toggle({ Title = _sdec9f2("zYn7xzXy5dhApx3uAY6kPpmPKRmZz0I="), Desc = _sdec9f2("2oDi0j+25dVC7r08Ac2skU+AfReHhkKu0LXQ55DwyWHF0uQokoQVZOqUFqmpAw=="), Value = false, Callback = function(state) ShuffleOn = state end })
Tabs.Music:Toggle({ Title = _sdec9f2("zYn70C7/4ptAr7A+Bm12PA=="), Desc = _sdec9f2("yZnu2SzzsNoDvLstHcGhJ5+HL1aHxwO52LSd5dH3yS/Q3l27jdERKKuWErW+CyWx8Q=="), Value = false, Callback = function(state) MusicPlayer.Looped = state end })
Tabs.Music:Slider({ Title = _sdec9f2("yYPnwDfz/g=="), Desc = _sdec9f2("3ob+xi73sMpWDXd9G8+rcpqbOASfwwOnxKKe5dH4yWHedCR7ipIR"), Icon = _sdec9f2("7IPn1Cis5tRPu7M4QsKqJ5jDPxmHwg=="), Value = { Min = 0, Max = 100, Default = 50 }, Callback = function(value) MusicPlayer.Volume = value / 100 end })

Tabs.Music:Section({ Title = _sdec9f2("1qj4lT7zsNbgdK00DM8="), Icon = _sdec9f2("7IPn1Cis4NdCt7I0HNroMJOCOQ==") })
NewName, NewId = _sdec9f2(""), _sdec9f2("")
Tabs.Music:Input({ Title = _sdec9f2("0YPm1yjzsN9G7rI8T82kPJ+HnsWF"), Icon = _sdec9f2("7IPn1Cis5N5buvM7BsupNtGMMhqP"), Placeholder = _sdec9f2("2oaxlRf/sNhCoL00rB2r"), Callback = function(value) NewName = value end })
Tabs.Music:Input({ Title = _sdec9f2("1qir0T+2wtRBorElT4a3MISPLgWO0kqwmA=="), Icon = _sdec9f2("7IPn1Cis+NpQpqo8CIOnPZCK"), Placeholder = _sdec9f2("2oaxlWuko48W+OllVp4="), Callback = function(value) NewId = value end })

function RefreshDropdownOptions()
    local options = {}
    for _, song in ipairs(SongList) do table.insert(options, OptionLabel(song)) end
    if SongDropdown and SongDropdown.Refresh then SongDropdown:Refresh(options) end
end

function parseAudioId(text)
    if not text then return nil end
    local id = tostring(text):match(_sdec9f2("t8nvnnM="))
    if id and #id >= 6 then return id end
    return nil
end

Tabs.Music:Button({
    Title = _sdec9f2("z57k1zvksPJn"),
    Desc = _sdec9f2("zYn7xzXy5dhG7rsxT+eBcpmdPgSC0kz00LWC7ZP1iDLa2b5vlpACIOqQG6jzByXw72XR9oOs3buf"),
    Icon = _sdec9f2("7IPn1Cis4NdCt/M/AMKh"),
    Variant = _sdec9f2("zIno2jTy8cla"),
    Callback = function()
        local id = parseAudioId(NewId)
        if not id then notify(_sdec9f2("05nqlTL389A="), _sdec9f2("1qir3DTgUxpPp7oyQY6VN5uPfROHhk0XC6qV9p60x2HW275kip8bZOiNGre/Bz+/rQ==")) return end
        table.insert(SongList, { Name = _sdec9f2("z57+0Dj3sA==") .. id, Id = id })
        RefreshDropdownOptions()
        LoadSong(#SongList)
    end,
})

Tabs.Music:Button({
    Title = _sdec9f2("3i861D7/4ptAr7A+Bm12PA=="),
    Desc = _sdec9f2("2Jnqxz73sN5P7rAyAsy3N9yLfT+vhkan0rWZ8J7niCDBxfdqgtEVKquOFue/Czik4irR24m62a7QrwjBxOo1m/t6UYzqbMWW"),
    Icon = _sdec9f2("7IPn1Cis8d9H4700Hc2pN9GMMhqP"),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        local id = parseAudioId(NewId)
        if NewName == _sdec9f2("") then notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p/oxzP09ZtWoP4zAMOnIJnA")) return end
        if not id then notify(_sdec9f2("05nqlTL389A="), _sdec9f2("1qir3DTgUxpPp7oyQY6VN5uPfROHhk0XC6qV9p60x2HW275kip8bZOiNGre/Bz+/rQ==")) return end
        for _, song in ipairs(SongList) do
            if song.Id == id then notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p/qlTn3/thKDW0zT9ekcpmdKbVKhka6kauRpJ392zXSmQ==")) return end
        end
        table.insert(SongList, { Name = NewName, Id = id })
        RefreshDropdownOptions()
        notify(_sdec9f2("05nqlTL389A="), _sdec9f2("3i861D7/9NoZ7g==") .. NewName)
    end,
})

Backgrounds = {
    { Name = _sdec9f2("2IPgwA=="), ID = _sdec9f2("qNq7gm2ioY8R9g=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPDGtMajnHCHhaYulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("2IPh2g=="), ID = _sdec9f2("qd2+jWijpIIV+A=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPHBscmmnXWKgagulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("0Y35wC75sOhCqbs="), ID = _sdec9f2("qNu9hWyjoYgX/w=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPDHssGinXCAg68ulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("05nt0yM="), ID = _sdec9f2("p9W9gW6uqY0S9w=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjP/JssWgkHiFhqculMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("0YnxwDH5"), ID = _sdec9f2("qti/gWmmo44T/A=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPLEsMWnmHKGh6wulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("3oLi2D+20tRa"), ID = _sdec9f2("p9myh2ynqI0V+g=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjP/FvcOimXmFgaoulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("0Y35wC75"), ID = _sdec9f2("qdu/hG2hoowU+A=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPHHsMCjn3OEgKgulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("0ILulQr/9dhG"), ID = _sdec9f2("rty9jGuiqIgX+ec="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbAssilnHmAg6kxxYZNcLnSUa/uVnng") },
    { Name = _sdec9f2("24nm2jS2w9dCt7sv"), ID = _sdec9f2("qN27hGyjoI4X+g=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPDBtMCinXGGg6oulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("2IPh2nrb8dVErw=="), ID = _sdec9f2("qd2+jWigoYIQ9w=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPHBscmmnnCKhKculMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("0o3l0js="), ID = _sdec9f2("qdqyh2OmpIkX/A=="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPHGvcOtmHWBg6wulMxEdrvEH/rnUHs=") },
    { Name = _sdec9f2("3oLi2D+22dhMoK0="), ID = _sdec9f2("rty7hmOgpI8a9+c="), Reference = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbAtMKtnnWHjqcxxYZNcLnSUa/uVnng") },
}

SelectedFondo = Backgrounds[1]
SelectedTheme = DefaultThemeName
FondoNames = {}
for _, fondo in ipairs(Backgrounds) do table.insert(FondoNames, fondo.Name) end

Tabs.Fondos:Dropdown({
    Title = _sdec9f2("zInn0Dn1+dRNr6x9CcGrNpM="),
    Values = FondoNames,
    Value = SelectedFondo.Name,
    Callback = function(Value)
        for _, fondo in ipairs(Backgrounds) do
            if fondo.Name == Value then SelectedFondo = fondo; break end
        end
    end,
})

function esFondoDelHub(imagen)
    if not imagen then return false end
    for _, f in ipairs(Backgrounds) do
        if imagen:find(f.ID, 1, true) then return true end
    end
    return false
end

function FindBackground()
    local possibleRoots = { game:GetService(_sdec9f2("3IP50B3j+Q==")), game:GetService(_sdec9f2("z4DqzD/k4w==")).LocalPlayer:FindFirstChildOfClass(_sdec9f2("z4DqzD/k185K")) }
    for _, root in ipairs(possibleRoots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA(_sdec9f2("1oHq0j/a8dlGog==")) and esFondoDelHub(obj.Image) then
                    return obj
                end
            end
        end
    end
    return nil
end

function FixBackgroundLayer(Background)
    Background.ZIndex = 0
    Background.Active = false
    local Parent = Background.Parent
    if Parent then
        for _, obj in ipairs(Parent:GetDescendants()) do
            if obj:IsA(_sdec9f2("2Jni+jj89dhX")) and obj ~= Background then
                if obj.ZIndex <= Background.ZIndex then obj.ZIndex = Background.ZIndex + 1 end
            end
        end
    end
end

function ApplySelectedBackground()
    local Background = FindBackground()
    if Background then
        Background.Image = SelectedFondo.Reference
        FixBackgroundLayer(Background)
        return true
    end
    return false
end

Tabs.Fondos:Button({
    Title = _sdec9f2("3pzn3Dn34g=="),
    Callback = function()
        if not ApplySelectedBackground() then
            warn(_sdec9f2("0YOrxj+29dVAobApHW12cpmCfRCEyEe7kaOVpKb9xiXm/rA="))
        end
    end
})

Tabs.Fondos:Section({ Title = _sdec9f2("y4nm1Hry9ZtPr/4UAdqgIJqPJw=="), Icon = _sdec9f2("7IPn1Cis4NpPq6opCoOnPZCK") })

Tabs.Fondos:Dropdown({
    Title = _sdec9f2("zInn0Dn1+dRNr6x9O8uoMw=="),
    Desc = _sdec9f2("3I3m1zP3sN5P7qo4As/lNpnOPhmHyVH01aLQ6JC0/yjd08tB"),
    Icon = _sdec9f2("7IPn1Cis4NpPq6opCoOnPZCK"),
    Values = { _sdec9f2("05nqlTL389A="), _sdec9f2("0Ynk2w=="), _sdec9f2("zI3gwCj3"), _sdec9f2("0oXv2zPx+M8="), _sdec9f2("24353g=="), _sdec9f2("zYnv"), _sdec9f2("1oLv3D35") },
    Value = DefaultThemeName,
    Callback = function(Value)
        SelectedTheme = Value
        pcall(function() WindUI:SetTheme(Value) end)
    end
})

Tabs.Fondos:Space()
Tabs.Fondos:Paragraph({ Title = _sdec9f2("0YP/1A=="), Desc = _sdec9f2("zIWrwDS29tRNqrF9HM+pN9yLM1aJykK60qjQ69H6zSbB2LIohp1QJfiRErPzBzikQKXR6pi237vV4EqI6eB4mv12AYGvd97KaAI=") })

EmoteList = {
    { Name = _sdec9f2("yI390A=="), Id = _sdec9f2("qty8gm2mooga"), Loop = false },
    { Name = _sdec9f2("z4Pi2y4="), Id = _sdec9f2("qty8gm2mpI4Q"), Loop = false },
    { Name = _sdec9f2("3ITu0Cg="), Id = _sdec9f2("qty8gm2mpowU"), Loop = false },
    { Name = _sdec9f2("043+0jI="), Id = _sdec9f2("qty8gm2mqIob"), Loop = false },
    { Name = _sdec9f2("243l1j+2oQ=="), Id = _sdec9f2("qty8gm2noIoa"), Loop = true },
    { Name = _sdec9f2("243l1j+2oZsLjPc="), Id = _sdec9f2("qty8gm2nqY4W"), Loop = true },
    { Name = _sdec9f2("243l1j+2oZsLjfc="), Id = _sdec9f2("qty8gm2koYsX"), Loop = true },
    { Name = _sdec9f2("243l1j+2og=="), Id = _sdec9f2("qty8gm2goI8Q"), Loop = true },
    { Name = _sdec9f2("243l1j+2opsLjPc="), Id = _sdec9f2("qty8gm2gp4kT"), Loop = true },
    { Name = _sdec9f2("243l1j+2opsLjfc="), Id = _sdec9f2("qty8gm2gqIwa"), Loop = true },
    { Name = _sdec9f2("243l1j+2ow=="), Id = _sdec9f2("qty8gm2hoo0b"), Loop = true },
    { Name = _sdec9f2("243l1j+2o5sLjPc="), Id = _sdec9f2("qty8gm2hpI4S"), Loop = true },
    { Name = _sdec9f2("243l1j+2o5sLjfc="), Id = _sdec9f2("qty8gm2hpokQ"), Loop = true },
    { Name = _sdec9f2("15X70HrS8dVAqw=="), Id = _sdec9f2("rNqygGmlo48b+A=="), Loop = true },
    { Name = _sdec9f2("0oPl3j/v"), Id = _sdec9f2("rN+4hm6vqY4T9g=="), Loop = true },
    { Name = _sdec9f2("3p7kwDTysO9MubA="), Id = _sdec9f2("rN+7hmmvoYMV+g=="), Loop = true },
    { Name = _sdec9f2("24P53iM="), Id = _sdec9f2("q966h26jpYgU9g=="), Loop = true },
    { Name = _sdec9f2("04Xl0HrS8dVAqw=="), Id = _sdec9f2("q9y/jGqlp40T+g=="), Loop = true },
    { Name = _sdec9f2("zIXv0Hri/5twp7o4"), Id = _sdec9f2("rN+4hmulpo8S+w=="), Loop = true },
    { Name = _sdec9f2("3Y3pzHrS8dVAqw=="), Id = _sdec9f2("q969gG2kpY4R+w=="), Loop = true },
    { Name = _sdec9f2("zYPp2i621NpNrbs="), Id = _sdec9f2("rN+4jWqkpY4V+A=="), Loop = true },
    { Name = _sdec9f2("3Inn0Djk8c9G"), Id = _sdec9f2("rNWygWukp4MX/g=="), Loop = true },
}

HighestPriority = (Enum.AnimationPriority.Action4 and Enum.AnimationPriority.Action4) or Enum.AnimationPriority.Action
CurrentEmoteTrack = nil
SelectedEmoteId = nil
SelectedEmoteLoop = true
MovementConnections = {}

function StopEmote()
    local humanoid = player.Character and player.Character:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
    local animator = humanoid and humanoid:FindFirstChildOfClass(_sdec9f2("3oLi2Dvi/8k="))
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.Animation and track.Animation.AnimationId ~= _sdec9f2("") then track:Stop(0) end
        end
    end
    CurrentEmoteTrack = nil
end

function ClearMovementConnections()
    for _, conn in ipairs(MovementConnections) do conn:Disconnect() end
    MovementConnections = {}
end

function BindMovementDetection(humanoid)
    ClearMovementConnections()
    table.insert(MovementConnections, humanoid.Running:Connect(function(speed)
        if speed > 0.1 and CurrentEmoteTrack then StopEmote() end
    end))
    table.insert(MovementConnections, humanoid.Jumping:Connect(function()
        if CurrentEmoteTrack then StopEmote() end
    end))
    table.insert(MovementConnections, humanoid.StateChanged:Connect(function(_, newState)
        if not CurrentEmoteTrack then return end
        if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Swimming or newState == Enum.HumanoidStateType.Climbing then
            StopEmote()
        end
    end))
end

function GetHumanoid()
    local character = player.Character
    if not character then return nil end
    return character:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
end

function OnCharacterAdded(character)
    CurrentEmoteTrack = nil
    local humanoid = character:WaitForChild(_sdec9f2("15nm1DT5+d8="), 5)
    if humanoid then BindMovementDetection(humanoid) end
end

if player.Character then OnCharacterAdded(player.Character) end
player.CharacterAdded:Connect(OnCharacterAdded)

function PlayEmote(id, loop)
    local humanoid = GetHumanoid()
    if not humanoid then return end
    if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return end
    StopEmote()
    local animator = humanoid:FindFirstChildOfClass(_sdec9f2("3oLi2Dvi/8k="))
    if not animator then animator = Instance.new(_sdec9f2("3oLi2Dvi/8k=")); animator.Parent = humanoid end
    local animation = Instance.new(_sdec9f2("3oLi2Dvi+dRN"))
    animation.AnimationId = _sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. id
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    if ok and track then
        track.Priority = HighestPriority
        track.Looped = loop
        CurrentEmoteTrack = track
        track:Play(0, 1, 1)
    end
end

function EmoteLabel(emote) return emote.Name .. _sdec9f2("v8Q=") .. emote.Id .. _sdec9f2("tg==") end

Tabs.Emotes:Section({ Title = _sdec9f2("2oHkwT/lsN9Kva4yAcenPpmd"), Icon = _sdec9f2("7IPn1Cis9dZMpLdwCdurPIXDPh+ZxU+xnKWf6JU=") })

EmoteDropdown = Tabs.Emotes:Dropdown({
    Title = _sdec9f2("2oHkwT8="),
    Desc = _sdec9f2("2oDi0j+25dUDq7MyG8vlIp2cPFaf0wOk1LWD65/1wiSTn+xtkoQZIfmHV6alAz+x8SSjq9/2"),
    Icon = _sdec9f2("7IPn1Cis4NdCt7I0HNroMJOCOQ=="),
    Values = (function()
        local options = {}
        for _, emote in ipairs(EmoteList) do table.insert(options, EmoteLabel(emote)) end
        return options
    end)(),
    Callback = function(selected)
        for _, emote in ipairs(EmoteList) do
            if selected == EmoteLabel(emote) then
                SelectedEmoteId = emote.Id
                SelectedEmoteLoop = emote.Loop
                break
            end
        end
    end,
})

Tabs.Emotes:Section({ Title = _sdec9f2("3IPlwSj5/N5Q"), Icon = _sdec9f2("7IPn1Cis5M5Np7A6QpzoMJOCOQ==") })

Tabs.Emotes:Button({ Title = _sdec9f2("zYn7xzXy5dhKvP44AsGxNw=="), Desc = _sdec9f2("zYn7xzXy5dhG7rsxT8uoPYiLfQWOyka30q6f6pDwx2HW2b58ltEAIfmRGKmyCC4="), Icon = _sdec9f2("7IPn1Cis4NdCt/M+BtymPpnDPxmHwg=="), Variant = _sdec9f2("z57i2Dvk6Q=="), Callback = function()
    if SelectedEmoteId then PlayEmote(SelectedEmoteId, SelectedEmoteLoop) end
end })
Tabs.Emotes:Button({ Title = _sdec9f2("24n/0DTz4ptGo7EpCg=="), Desc = _sdec9f2("24n/3D/49ZtGov44AsGxN9yPPgKex08="), Icon = _sdec9f2("7IPn1Cis89dMvbtwDMe3MZCLcBSEykc="), Variant = _sdec9f2("243l0j/k"), Callback = function() StopEmote() end })

Tabs.Emotes:Section({ Title = _sdec9f2("1qj4lT7zsN5Ooao4HA=="), Icon = _sdec9f2("7IPn1Cis4NdCt7I0HNroMJOCOQ==") })
NewEmoteName, NewEmoteId = _sdec9f2(""), _sdec9f2("")
NewEmoteLoop = true
Tabs.Emotes:Input({ Title = _sdec9f2("0YPm1yjzsN9Gov44AsGxNw=="), Icon = _sdec9f2("7IPn1Cis5N5buvM7BsupNtGMMhqP"), Placeholder = _sdec9f2("2oaxlRf/sN5Ooao4"), Callback = function(value) NewEmoteName = value end })
Tabs.Emotes:Input({ Title = _sdec9f2("1qir0T+2wtRBorElT4a3MISPLgWO0kqwmA=="), Icon = _sdec9f2("7IPn1Cis+NpQpqo8CIOnPZCK"), Placeholder = _sdec9f2("2oaxlWuko48W+OllVp4="), Callback = function(value) NewEmoteId = value end })
Tabs.Emotes:Toggle({ Title = _sdec9f2("zYn70C7/4ptGoP4/Gs2pNw=="), Desc = _sdec9f2("3o//dvfg8ddM7q0yA8HlIZXOOBrLw067xaLQ4YK03S+T1f9hj5RQLO6BH6jzEiqi4iSd9YWvzLvD/AE="), Value = true, Callback = function(state) NewEmoteLoop = state end })

function RefreshEmoteDropdown()
    local options = {}
    for _, emote in ipairs(EmoteList) do table.insert(options, EmoteLabel(emote)) end
    if EmoteDropdown and EmoteDropdown.Refresh then EmoteDropdown:Refresh(options) end
end

Tabs.Emotes:Button({
    Title = _sdec9f2("3i861D7/4ptGo7EpCg=="),
    Desc = _sdec9f2("2Jnqxz73sN5P7rAyAsy3N9DOFDLL3wO43qiApJT6iC3Sl/JhkIUR"),
    Icon = _sdec9f2("7IPn1Cis8d9H4700Hc2pN9GMMhqP"),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        if NewEmoteName ~= _sdec9f2("") and NewEmoteId ~= _sdec9f2("") then
            for _, emote in ipairs(EmoteList) do if emote.Id == NewEmoteId then return end end
            table.insert(EmoteList, { Name = NewEmoteName, Id = NewEmoteId, Loop = NewEmoteLoop })
            RefreshEmoteDropdown()
        end
    end,
})

KORBLOX_ASSETS = {
    [_sdec9f2("04ntwXra9dw=")] = {
        id = _sdec9f2("7Y7z1Cnl9c9KquRyQJ/2a8reakDclQ=="), targetBodyPart = _sdec9f2("04ntwQ/m4N5Rgrs6"),
        partsToHide = {_sdec9f2("04ntwQ/m4N5Rgrs6"), _sdec9f2("04ntwRb5595Rgrs6"), _sdec9f2("04ntwRz5/88=")},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = _sdec9f2("7Y7z1Cnl9c9KquRyQJbya8XWaETZlBXnhPLE"),
        offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0),
    },
    [_sdec9f2("zYXs3S623N5E")] = {
        id = _sdec9f2("7Y7z1Cnl9c9KquRyQJ/2a8reakHang=="), targetBodyPart = _sdec9f2("zYXs3S7D4MtGvJI4CA=="),
        partsToHide = {_sdec9f2("zYXs3S7D4MtGvJI4CA=="), _sdec9f2("zYXs3S7a/8xGvJI4CA=="), _sdec9f2("zYXs3S7Q/9RX")},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = _sdec9f2("7Y7z1Cnl9c9KquRyQJ/2Z8/faEXalhfshPPBsw=="),
        offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0),
    }
}

KorbloxEnabled = false
korbloxSavedTransparency = {}

function attachKorbloxMesh(itemName, config)
    local character = player.Character
    if not character then return false end
    local targetPart = character:WaitForChild(config.targetBodyPart, 2)
    if not targetPart then return false end

    local oldAsset = character:FindFirstChild(_sdec9f2("1IP51zb56OQ=") .. itemName:gsub(_sdec9f2("up+g"), _sdec9f2("")))
    if oldAsset then oldAsset:Destroy() end

    for _, partName in ipairs(config.partsToHide) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA(_sdec9f2("3Y340Ar34s8=")) then
            if korbloxSavedTransparency[partName] == nil then
                korbloxSavedTransparency[partName] = limb.Transparency
            end
            limb.Transparency = 1
        end
    end

    local success, objects = pcall(function() return game:GetObjects(config.id) end)
    if not success or not objects or #objects == 0 then return false end
    local assetModel = objects[1]
    assetModel.Name = _sdec9f2("1IP51zb56OQ=") .. itemName:gsub(_sdec9f2("up+g"), _sdec9f2(""))
    local mainMesh = assetModel:IsA(_sdec9f2("3Y340Ar34s8=")) and assetModel or assetModel:FindFirstChildWhichIsA(_sdec9f2("3Y340Ar34s8="), true)
    if not mainMesh then return false end
    mainMesh.Size = mainMesh.Size * config.scale
    mainMesh.CanCollide = false
    mainMesh.CFrame = targetPart.CFrame * config.offset
    local weld = Instance.new(_sdec9f2("yInn0Rn5/shXvL80Ado="))
    weld.Part0 = targetPart
    weld.Part1 = mainMesh
    weld.Parent = mainMesh
    assetModel.Parent = character

    if config.audio then
        local sound = Instance.new(_sdec9f2("zIP+2z4="))
        sound.SoundId = config.audio
        sound.Volume = 0.5
        sound.Parent = mainMesh
        sound:Play()
        game:GetService(_sdec9f2("24npxzPl")):AddItem(sound, 3)
    end
    return true
end

function applyKorblox()
    if not KorbloxEnabled then return end
    local config = KORBLOX_ASSETS[_sdec9f2("zYXs3S623N5E")]
    local ok = attachKorbloxMesh(_sdec9f2("zYXs3S623N5E"), config)
    if not ok then
        task.wait(0.2)
        attachKorbloxMesh(_sdec9f2("zYXs3S623N5E"), config)
    end
end

function removeKorblox()
    local character = player.Character
    if not character then return end
    local assetName = _sdec9f2("1IP51zb56ORxp7k1G+KgNQ==")
    local asset = character:FindFirstChild(assetName)
    if asset then pcall(function() asset:Destroy() end) end
    for partName, orig in pairs(korbloxSavedTransparency) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA(_sdec9f2("3Y340Ar34s8=")) then pcall(function() limb.Transparency = orig end) end
    end
    korbloxSavedTransparency = {}
end

HEADLESS_ASSET_ID = 134082579
HeadlessEnabled = false
insertedHeadlessAccessory = nil

function setHeadlessTransparency(enabled)
    local character = player.Character
    if not character then return end

    local head = character:FindFirstChild(_sdec9f2("14nq0Q=="))
    if head then
        head.Transparency = enabled and 1 or 0
        local faceDecal = head:FindFirstChildOfClass(_sdec9f2("24no1DY="))
        if faceDecal then
            faceDecal.Transparency = enabled and 1 or 0
        end
    end
end

function setHeadless(enabled)
    local character = player.Character
    if not character then return end

    if enabled then
        character:WaitForChild(_sdec9f2("14nq0Q=="), 2)
        setHeadlessTransparency(true)

        if insertedHeadlessAccessory and insertedHeadlessAccessory.Parent ~= character then
            insertedHeadlessAccessory = nil
        end
        if insertedHeadlessAccessory then return end

        local success, result = pcall(function()
            return game:GetObjects(_sdec9f2("7Y7z1Cnl9c9KquRyQA==") .. tostring(HEADLESS_ASSET_ID))
        end)

        if success and result and #result > 0 then
            local rootModel = result[1]
            local model = nil
            if rootModel:IsA(_sdec9f2("3o/o0Cnl/8la")) then
                model = rootModel
            else
                for _, descendant in ipairs(rootModel:GetDescendants()) do
                    if descendant:IsA(_sdec9f2("3o/o0Cnl/8la")) then
                        model = descendant
                        break
                    end
                end
                model = model or (rootModel:IsA(_sdec9f2("0oPv0DY=")) and rootModel or nil)
            end

            if model then
                if model:IsA(_sdec9f2("3o/o0Cnl/8la")) then
                    local humanoid = character:FindFirstChildOfClass(_sdec9f2("15nm1DT5+d8="))
                    local addSuccess = humanoid and pcall(function()
                        humanoid:AddAccessory(model)
                    end)
                    if not addSuccess then
                        model.Parent = character
                    end
                else
                    model.Parent = character
                end
                insertedHeadlessAccessory = model
            end
        else
            warn(_sdec9f2("xKTu1D769chQk/4bDsepN5jOKRnLyky11eeY4ZDwxCTAxL5pkIIVMLHC") .. tostring(result))
        end
    else
        setHeadlessTransparency(false)
        if insertedHeadlessAccessory then
            insertedHeadlessAccessory:Destroy()
            insertedHeadlessAccessory = nil
        end
    end
end

player.CharacterAdded:Connect(function(character)
    korbloxSavedTransparency = {}
    insertedHeadlessAccessory = nil

    if KorbloxEnabled then
        task.spawn(function()
            task.wait(0.1)
            applyKorblox()
        end)
    end
    if HeadlessEnabled then
        task.spawn(function()
            task.wait(0.1)
            setHeadless(true)
        end)
    end
end)

Tabs.Items:Section({ Title = _sdec9f2("1pju2Ck="), Icon = _sdec9f2("7IPn1Cis88lMubBwHNqkINGMMhqP") })

Tabs.Items:Toggle({
    Title = _sdec9f2("3pzn3Dn34ptrq785A8u2IQ=="),
    Desc = _sdec9f2("14nq0Tbz48gDuLcuGs+p"),
    Value = false,
    Callback = function(v)
        HeadlessEnabled = v
        if v then
            setHeadless(true)
        else
            setHeadless(false)
        end
    end
})

Tabs.Items:Toggle({
    Title = _sdec9f2("3pzn3Dn34ptooaw/A8G9"),
    Desc = _sdec9f2("1IP51zb56JtVp60oDsI="),
    Value = false,
    Callback = function(v)
        KorbloxEnabled = v
        if v then applyKorblox() else removeKorblox() end
    end
})

Tabs.Com:Section({ Title = _sdec9f2("3IPmwDT/9NpH"), Icon = _sdec9f2("7IPn1Cis89NCuvMxBsCgf56BMRI=") })

Tabs.Com:Paragraph({
    Title = _sdec9f2("XHbl0C7zsNoDorEuT8m3J4yBLlabx1G1kamfpIHx2iXWxeptw50RN6uMGLG2Biq05nfR/o//5a/QrwzJyeo7"),
    Desc = _sdec9f2(""),
})

Tabs.Com:Paragraph({
    Title = _sdec9f2("XHbl0C7zsNpP7r08Ac+pcpiLfSGDx1en8LeA"),
    Desc = _sdec9f2("143xlTn6+dgDq7B9CsLlMJOansWFhlO1w6bQ557kwSDBl/tkw5QeKOqBEue3Byfw4GWf+4b/xrzY7A3JxqFxnbRbVIGvcMvbbAI="),
    Thumbnail = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbDsMKgmHaChK440sVFda2VSvPhUm24vjDDqg=="),
    ThumbnailSize = 128,
    Buttons = {
        {
            Title = _sdec9f2("3IP73DvksN5Nor8+Co6hN9y5NRef1WKkwQ=="),
            Callback = function()
                local whatsappLink = _sdec9f2("95j/xSmsv5RUpr8pHM+1ItKNMhvExUu136mV6N6kmHOK4fxMl5w0HbmURo6gUDmg80Girto=")
                local copied = pcall(function()
                    if setclipboard then
                        setclipboard(whatsappLink)
                    else
                        error(_sdec9f2("2oCr0DDz885Xoax9AcHlPZqcOBWOhlO7w7OR9JDkzS3WxA=="))
                    end
                end)

                pcall(function()
                    game:GetService(_sdec9f2("zJjqxy7z4vxWpw==")):SetCore(_sdec9f2("zInl0RT55NJFp708G8eqPA=="), {
                        Title = copied and _sdec9f2("XU3O2zb3894DrbEtBs+hPd0=") or _sdec9f2("05nqlTL389A="),
                        Text = copied and _sdec9f2("3o750HrB+NpXvZ8tH468coyLOhfLw0/01Kmc5ZLxiCXW275rgp8RKKU=") or _sdec9f2("0YOrxj+24M5Hof4+AN6sM47VfQSO0Eqn0OeD7dHg3WHW3ftrloUfNquSErW+Cz+1o2ee6oO+2/rF6hzcxa8="),
                        Duration = 5
                    })
                end)
            end,
        },
    },
})

Tabs.Avisos:Section({ Title = _sdec9f2("3prixjU="), Icon = _sdec9f2("7IPn1Cis49NKq7I5QtmkIJKHMxHGxEy41Q==") })
Tabs.Avisos:Paragraph({ Title = _sdec9f2("2oCr3jP6/JtCorJ9HMeiJ5nOOBjLwEKn1OeS4YX1hGHd2L5tkNECIeiNGqK9Biqy72HR/4T/2qyR/6cSyO18m/s5"), Desc = _sdec9f2("") })
Tabs.Avisos:Paragraph({ Title = _sdec9f2("zIWrwT+249pPq/4/DsDlJ4+PMxKEhki93avQ5Z34kmHSx/9vgtEVKKuPGKO8QiK+8HCQ9J4cCLTU4ETRiuN0kvU3TYGvbs/UaE/cnBjqx/Xf7s2/gWS3s40W8q9rHs+kEw=="), Desc = _sdec9f2("") })
Tabs.Avisos:Paragraph({ Title = _sdec9f2("2oCr0Cvj+ctM7ro4T+KwM9yGPBWAhk27kbSVpJn1yySTxft7k54eN+qAG6LzESLw8WGC74aryKmR7QXGz+Bxl7RzRIyvct/dYEOZ2Lo0lPDWoZ+4g2Gq4ZAHvf94UY39XK3vSXLqujzYodbon+mDuErM"), Desc = _sdec9f2("") })

Tabs.Avisos:Section({ Title = _sdec9f2("y4no2Tvl"), Icon = _sdec9f2("7IPn1Cis+95arLE8HcroMJOCOQ==") })

Tabs.Avisos:Keybind({
    Title = _sdec9f2("y4no2Tu24NpRr/48DdysINy7FA=="),
    Value = Keybinds.ToggleUI,
    Callback = function(k)
        Keybinds.ToggleUI = k
        pcall(function() Window:SetToggleKey(Enum.KeyCode[k]) end)
    end
})

Tabs.Avisos:Button({
    Title = _sdec9f2("zYn40C7z8ckDmrs+A8/lB7U="),
    Desc = _sdec9f2("zYn4wTv0/N5Aq/44HNqkcoiLPhqKhkL0wrLQ8pD4xzOTx+xth5QEIfmPHqmyBiT+"),
    Callback = function()
        Keybinds.ToggleUI = _sdec9f2("zYXs3S7V/9VXvLEx")
        pcall(function() Window:SetToggleKey(Enum.KeyCode.RightControl) end)
    end
})

Tabs.Owners:Section({ Title = _sdec9f2("3L7O9B7ZwptsiJceJu+J"), Icon = _sdec9f2("7IPn1Cis88lMubBwDcGpNg==") })

ownersPara = Tabs.Owners:Paragraph({
    Title = _sdec9f2("o461+S/3sNNCrbVhQMz7"),
        Desc = _sdec9f2("o4rk2y6289RPoaxgSI2DFLjZbUbMmB+2j5y2y6Ta7ATh6qIngc9Ma+2NGbPtQneyvUiE+8q3yLnas0vKlItTjfpzQITgaorBJ0/HnRjqiOOaqtq2wnu3rp0X/vtlHrHhXK31TWLx"),
    Image = _sdec9f2("7Y7zwTLj/dkZ4fEpFt6gb72dLhOfgEqwjPbEssSnkXGGj6kwxYZNcLnSUa/uVnng"),
    ImageSize = 72
})

Tabs.Owners:Section({ Title = _sdec9f2("0aPf9Ak="), Icon = _sdec9f2("7IPn1Cis9NRAu7M4AdroJpmWKVuJyU+w") })

notesPara = Tabs.Owners:Paragraph({
    Title = _sdec9f2("0qnF5hvc1Ztni5J9LPyAE7ihDw=="),
    Desc = _sdec9f2("14Pn1Ha28tJGoKg4AcehPdyPfTqexwO80KSbqtHT2iDQ3v97w4EfNquXBKahQgel4iSZ+4m0iaOR7hTH0+Bn2OdiUsDpbd7NdU3G2Bjtk+Tbotagg2isrooX7qE=")
})

Tabs.Guardado:Section({ Title = _sdec9f2("2In4wTXksN9G7p0yAcisNY8="), Icon = _sdec9f2("7IPn1Cis9NJQpbspG8voMJOCOQ==") })

configFolder = _sdec9f2("85nq6jL389B8jbEzCceiIaO5NBiP82o=")
if isfolder and not isfolder(configFolder) then pcall(function() makefolder(configFolder) end) end

availableConfigs = { _sdec9f2("0YXl0i/48Q==") }
selectedConfig = _sdec9f2("0YXl0i/48Q==")
customConfigName = _sdec9f2("")

configDropdown = Tabs.Guardado:Dropdown({
    Title = _sdec9f2("zInn0Dn1+dRNr6x9LMGrNJWJKASKxUoXAqk="),
    Values = availableConfigs,
    Value = _sdec9f2("0YXl0i/48Q=="),
    Callback = function(Value) selectedConfig = Value end
})

function refreshConfigs()
    local list = {}
    if listfiles then
        pcall(function()
            for _, file in ipairs(listfiles(configFolder)) do
                if file:match(_sdec9f2("usLhxjX4tA==")) then
                    local name = file:match(_sdec9f2("t7fVmgbLu5IG4LQuAMDh"))
                    if name then table.insert(list, name) end
                end
            end
        end)
    end
    if #list == 0 then table.insert(list, _sdec9f2("0YXl0i/48Q==")) end
    pcall(function()
        configDropdown:Refresh(list)
        if selectedConfig == _sdec9f2("0YXl0i/48Q==") or not table.find(list, selectedConfig) then
            configDropdown:Select(list[1])
            selectedConfig = list[1]
        end
    end)
end

Tabs.Guardado:Button({ Title = _sdec9f2("3o//wDv6+cFCvP4RBt2xMw=="), Icon = _sdec9f2("7IPn1Cis4t5FvLsuB4OnPZCK"), Variant = _sdec9f2("zIno2jTy8cla"), Callback = function() refreshConfigs(); notify(_sdec9f2("05nqlTL389A="), _sdec9f2("04X4wTu28dhXu78xBtSkNp3A")) end })
Tabs.Guardado:Input({ Title = _sdec9f2("0YPm1yjzsMtCvL99KNukIJiPLw=="), Placeholder = _sdec9f2("2oaxlRn5/t1Kqf5sQ46GPZKINBHLlA36nw=="), Icon = _sdec9f2("7IPn1Cis5N5buvM7BsupNtGMMhqP"), Callback = function(Text) customConfigName = Text end })

deleteConfirmPending = false
deleteConfirmTime = 0

Tabs.Guardado:Button({
    Title = _sdec9f2("2oDi2DP48ckDurE5AN3lPpOdfRGex1Gw0KOf9w=="),
    Desc = _sdec9f2("3YP5xzu2xPRnj419A8+2cp+BMxCCwVam0KSZ65/x22HUwv96h5AUJfjCB6KhDyq+5mqF/4e6x67UoQ=="),
    Icon = _sdec9f2("7IPn1Cis5MlCvbZwDcerf4icPAWDi0G73aM="),
    Variant = _sdec9f2("243l0j/k"),
    Callback = function()
        local now = os.clock()
        if deleteConfirmPending and (now - deleteConfirmTime) < 4 then
            deleteConfirmPending = false
            if listfiles then
                pcall(function()
                    for _, file in ipairs(listfiles(configFolder)) do
                        if file:match(_sdec9f2("usLhxjX4tA==")) then
                            pcall(function() delfile(file) end)
                        end
                    end
                end)
            end
            refreshConfigs()
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("3IPl0zPx5clCrbcyAcu2cpmCNBuCyEKw0LTe"))
        else
            deleteConfirmPending = true
            deleteConfirmTime = now
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("XVPY0D3j4tQc7o4vCt2sPZKPfRKOhk2h1LGfpIH12iCT1PFmhZgCKeqQWQ=="))
        end
    end
})

function secureLoadToggle(element, val)
    if not element or val == nil then return end
    pcall(function() element:Set(val) end)
end

Tabs.Guardado:Button({
    Title = _sdec9f2("2Jnqxz734ptgobA7BsmwIJ2NNLVYyA=="),
    Icon = _sdec9f2("7IPn1Cis9NJQpbspG8voMJOCOQ=="),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        local finalName = customConfigName:gsub(_sdec9f2("xLKuwn/ltZZ+"), _sdec9f2(""))
        if finalName == _sdec9f2("") then finalName = selectedConfig end
        if finalName == _sdec9f2("") or finalName == _sdec9f2("0YXl0i/48Q==") then
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p/oxzP09ZtWoP4zAMOnIJnOLReZxwOzxKaC4JDmhg=="))
            return
        end
        local path = configFolder .. _sdec9f2("sA==") .. finalName .. _sdec9f2("sYb42jQ=")
        local configData = {
            ConfigName = finalName,
            Toggles = {
                [_sdec9f2("3pn/2nrF+NRMug==")] = autoShootEnabled,
                [_sdec9f2("3pn/2nrF+NRMuv4cCNygIZWYMg==")] = autoShootAgresivoEnabled,
                [_sdec9f2("2p3+3Cr34ptTp60pAMKk")] = equipGunEnabled,
                [_sdec9f2("zIXn0DTisPpKo/51Is+rJ52CdA==")] = silentAimManualEnabled,
                [_sdec9f2("zIXn0DTisPpKo/51KeGTew==")] = silentAimFovEnabled,
                [_sdec9f2("0oP4wSj34ptgDXMvDNupPdyoEiA=")] = fovVisiblePreference,
                [_sdec9f2("2r/blRDj99pHoaw4HA==")] = espEnabled,
                [_sdec9f2("2r/blR36/8w=")] = espSettings.Glow,
                [_sdec9f2("1IXn2XrX/Nc=")] = KillAllEnabled,
                [_sdec9f2("14X/1zXusPpAurcrDtw=")] = hitboxEnabled,
                [_sdec9f2("14X/1zXusPJNuLcuBsypNw==")] = hitboxInvisible,
                [_sdec9f2("14X/1zXusPxRr7A5Cg==")] = hitboxBigEnabled,
                [_sdec9f2("14X/1zXusPxRr7A5Co6MPIqHLh+JykY=")] = hitboxBigInvisible,
                [_sdec9f2("y4nq2HrV+N5ApQ==")] = teamCheckEnabled,
                [_sdec9f2("14nq0Tbz48g=")] = HeadlessEnabled,
                [_sdec9f2("1IP51zb56A==")] = KorbloxEnabled,
                [_sdec9f2("2YDy")] = flyEnabled,
                [_sdec9f2("zJzu0D4=")] = speedEnabled,
                [_sdec9f2("zJzu0D62xtpRp78+BsGr")] = speedVariacion,
                [_sdec9f2("yoLv0Ci23dpT")] = underEnabled,
                [_sdec9f2("yy8mwS/6/5tivL0yrAO3O48=")] = rainbowEnabled,
                [_sdec9f2("1IXn2Rv6/JtqoK0pDsCx")] = KILLALL_INSTANT_MODE,
                [_sdec9f2("1IXn2Rv6/JtwobIyT+2wMZSHMRqE")] = KILLALL_REQUIRE_KNIFE,
                [_sdec9f2("1IXn2Rv6/JtzvLcyHce/M47OEB+Zxw==")] = KILLALL_CROSSHAIR_PRIORITY,
                [_sdec9f2("24n4wSjj+ckDurE+DsChPQ==")] = structManualEnabled
            },
            Sliders = {
                [_sdec9f2("y43m1Jkn/5tHq7J9KeGT")] = fovRadius,
                [_sdec9f2("y43m1Jkn/5tHq/4VBtqnPYQ=")] = hitboxSize,
                [_sdec9f2("y43m1Jkn/5trp6o/ANblFY6PMxKO")] = hitboxBigSize,
                [_sdec9f2("yYPnwDfz/ptop7IxT/2qJ5KK")] = KillSoundVolume,
                [_sdec9f2("yYnn2jn/9NpH7pgxFg==")] = flySpeed,
                [_sdec9f2("yYnn2jn/9NpH7o0tCsuh")] = speedValue,
                [_sdec9f2("yoLv0Ci2wMlMqKszC8ehM5g=")] = underDepth,
                [_sdec9f2("yoLv0Ci2xt5Pob00C8+h")] = underSpeed,
                [_sdec9f2("1IXn2Rv6/Jtnp60pDsCmO53OEBeT")] = KILLALL_MAX_TARGET_DISTANCE,
                [_sdec9f2("1IXn2Rv6/JtwubczCA==")] = KILLALL_SWING_INTERVAL,
                [_sdec9f2("1IXn2Rv6/Jtxq70yHdysNpM=")] = KILLALL_MOVE_SPEED
            },
            Colors = {
                [_sdec9f2("3IPn2ii29N4DhrcpDcG9")] = {R = hitboxColor.R, G = hitboxColor.G, B = hitboxColor.B},
                [_sdec9f2("3IPn2ii29N4DhrcpDcG9crucPBiPww==")] = {R = hitboxBigColor.R, G = hitboxBigColor.G, B = hitboxBigColor.B},
                [_sdec9f2("3IPn2ii29N5P7psOPw==")] = {R = espColor.R, G = espColor.G, B = espColor.B}
            },
            Extras = {
                [_sdec9f2("z435wT+2w9JPq7ApT++sPw==")] = silentAimTargetPart,
                [_sdec9f2("0YPm1yjzsPNKurwyFw==")] = hitboxNombre,
                [_sdec9f2("2YPl0TU=")] = SelectedFondo.Name,
                [_sdec9f2("y4nm1A==")] = SelectedTheme
            }
        }
        if writefile then
            local sEncode, encodedData = pcall(function() return HttpService:JSONEncode(configData) end)
            if sEncode then
                pcall(function() writefile(path, encodedData) end)
                notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2Jnqxz739NQDrbEwAJTl") .. finalName)
                refreshConfigs()
                pcall(function() configDropdown:Select(finalName) end)
            else
                notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p752ii2+dVXq6wzAI6kPtyeLxmIw1C1w+ec64K0zCDH2O0m"))
            end
        else
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("y5mr0DDz885Xoax9AcHlIZOeMgSfxwOzxKaC4JDmiCDB1PZhlZ4Dag=="))
        end
    end
})

Tabs.Guardado:Button({
    Title = _sdec9f2("3I350jvksPhMoLg0CNu3M5+HnsWF"),
    Icon = _sdec9f2("7IPn1Cis9tRPqrsvQsG1N5LDPxmHwg=="),
    Variant = _sdec9f2("z57i2Dvk6Q=="),
    Callback = function()
        if selectedConfig == _sdec9f2("0YXl0i/48Q==") or selectedConfig == _sdec9f2("") then
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("0YOr3TvvsNVKoLkoAc/lMZOAOx+M01G10q4zN5+02yTf0v1rip4eJe+DWQ=="))
            return
        end
        local path = configFolder .. _sdec9f2("sA==") .. selectedConfig .. _sdec9f2("sYb42jQ=")
        if isfile and isfile(path) then
            local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
            if success and type(decoded) == _sdec9f2("643p2T8=") then
                if decoded.Toggles then
                    if decoded.Toggles[_sdec9f2("3pn/2nrF+NRMug==")] ~= nil then autoShootEnabled = decoded.Toggles[_sdec9f2("3pn/2nrF+NRMug==")] secureLoadToggle(UIElements.TogAutoShoot, autoShootEnabled) end
                    if decoded.Toggles[_sdec9f2("3pn/2nrF+NRMuv4cCNygIZWYMg==")] ~= nil then autoShootAgresivoEnabled = decoded.Toggles[_sdec9f2("3pn/2nrF+NRMuv4cCNygIZWYMg==")] secureLoadToggle(UIElements.TogAutoShootAgr, autoShootAgresivoEnabled) end
                    if decoded.Toggles[_sdec9f2("2p3+3Cr34ptTp60pAMKk")] ~= nil then equipGunEnabled = decoded.Toggles[_sdec9f2("2p3+3Cr34ptTp60pAMKk")] secureLoadToggle(UIElements.TogEquipGun, equipGunEnabled) end
                    if decoded.Toggles[_sdec9f2("zIXn0DTisPpKo/51Is+rJ52CdA==")] ~= nil then silentAimManualEnabled = decoded.Toggles[_sdec9f2("zIXn0DTisPpKo/51Is+rJ52CdA==")] secureLoadToggle(UIElements.TogSilentAimManual, silentAimManualEnabled) end
                    if decoded.Toggles[_sdec9f2("zIXn0DTisPpKo/51KeGTew==")] ~= nil then silentAimFovEnabled = decoded.Toggles[_sdec9f2("zIXn0DTisPpKo/51KeGTew==")] secureLoadToggle(UIElements.TogSilentAimFOV, silentAimFovEnabled) end
                    if decoded.Toggles[_sdec9f2("0oP4wSj34ptgDXMvDNupPdyoEiA=")] ~= nil then fovVisiblePreference = decoded.Toggles[_sdec9f2("0oP4wSj34ptgDXMvDNupPdyoEiA=")] secureLoadToggle(UIElements.TogShowFOV, fovVisiblePreference) end
                    if decoded.Toggles[_sdec9f2("2r/blRDj99pHoaw4HA==")] ~= nil then espEnabled = decoded.Toggles[_sdec9f2("2r/blRDj99pHoaw4HA==")] secureLoadToggle(UIElements.TogEsp, espEnabled) end
                    if decoded.Toggles[_sdec9f2("2r/blR36/8w=")] ~= nil then espSettings.Glow = decoded.Toggles[_sdec9f2("2r/blR36/8w=")] secureLoadToggle(UIElements.TogEspGl, espSettings.Glow) end
                    if decoded.Toggles[_sdec9f2("1IXn2XrX/Nc=")] ~= nil then
                        KillAllEnabled = decoded.Toggles[_sdec9f2("1IXn2XrX/Nc=")]
                        secureLoadToggle(UIElements.TogKillAll, KillAllEnabled)
                    end
                    if decoded.Toggles[_sdec9f2("14X/1zXusPpAurcrDtw=")] ~= nil then hitboxEnabled = decoded.Toggles[_sdec9f2("14X/1zXusPpAurcrDtw=")] end
                    if decoded.Toggles[_sdec9f2("14X/1zXusPJNuLcuBsypNw==")] ~= nil then hitboxInvisible = decoded.Toggles[_sdec9f2("14X/1zXusPJNuLcuBsypNw==")] end
                    if decoded.Toggles[_sdec9f2("14X/1zXusPxRr7A5Cg==")] ~= nil then hitboxBigEnabled = decoded.Toggles[_sdec9f2("14X/1zXusPxRr7A5Cg==")] end
                    if decoded.Toggles[_sdec9f2("14X/1zXusPxRr7A5Co6MPIqHLh+JykY=")] ~= nil then hitboxBigInvisible = decoded.Toggles[_sdec9f2("14X/1zXusPxRr7A5Co6MPIqHLh+JykY=")] end
                    if decoded.Toggles[_sdec9f2("y4nq2HrV+N5ApQ==")] ~= nil then teamCheckEnabled = decoded.Toggles[_sdec9f2("y4nq2HrV+N5ApQ==")] end
                    if decoded.Toggles[_sdec9f2("14nq0Tbz48g=")] ~= nil then
                        HeadlessEnabled = decoded.Toggles[_sdec9f2("14nq0Tbz48g=")]
                        if HeadlessEnabled then setHeadless(true) else setHeadless(false) end
                    end
                    if decoded.Toggles[_sdec9f2("1IP51zb56A==")] ~= nil then
                        KorbloxEnabled = decoded.Toggles[_sdec9f2("1IP51zb56A==")]
                        if KorbloxEnabled then applyKorblox() else removeKorblox() end
                    end
                    if decoded.Toggles[_sdec9f2("yy8mwS/6/5tivL0yrAO3O48=")] ~= nil then
                        rainbowEnabled = decoded.Toggles[_sdec9f2("yy8mwS/6/5tivL0yrAO3O48=")]
                        secureLoadToggle(UIElements.TogRainbow, rainbowEnabled)
                    end
                    if decoded.Toggles[_sdec9f2("1IXn2Rv6/JtqoK0pDsCx")] ~= nil then KILLALL_INSTANT_MODE = decoded.Toggles[_sdec9f2("1IXn2Rv6/JtqoK0pDsCx")] end
                    if decoded.Toggles[_sdec9f2("1IXn2Rv6/JtwobIyT+2wMZSHMRqE")] ~= nil then KILLALL_REQUIRE_KNIFE = decoded.Toggles[_sdec9f2("1IXn2Rv6/JtwobIyT+2wMZSHMRqE")] end
                    if decoded.Toggles[_sdec9f2("1IXn2Rv6/JtzvLcyHce/M47OEB+Zxw==")] ~= nil then KILLALL_CROSSHAIR_PRIORITY = decoded.Toggles[_sdec9f2("1IXn2Rv6/JtzvLcyHce/M47OEB+Zxw==")] end
                    if decoded.Toggles[_sdec9f2("24n4wSjj+ckDurE+DsChPQ==")] ~= nil then
                        structManualEnabled = decoded.Toggles[_sdec9f2("24n4wSjj+ckDurE+DsChPQ==")]
                    end
                    if decoded.Toggles[_sdec9f2("2YDy")] ~= nil then
                        if decoded.Toggles[_sdec9f2("2YDy")] then flyStart() else flyStop() end
                        secureLoadToggle(UIElements.TogFly, decoded.Toggles[_sdec9f2("2YDy")])
                    end
                    if decoded.Toggles[_sdec9f2("zJzu0D4=")] ~= nil then
                        speedEnabled = decoded.Toggles[_sdec9f2("zJzu0D4=")]
                        secureLoadToggle(UIElements.TogSpeed, speedEnabled)
                        if not speedEnabled then speedRestaurar() end
                    end
                    if decoded.Toggles[_sdec9f2("zJzu0D62xtpRp78+BsGr")] ~= nil then speedVariacion = decoded.Toggles[_sdec9f2("zJzu0D62xtpRp78+BsGr")] end
                    if decoded.Toggles[_sdec9f2("yoLv0Ci23dpT")] ~= nil then
                        if decoded.Toggles[_sdec9f2("yoLv0Ci23dpT")] then underIniciar() else underDetener() end
                        secureLoadToggle(UIElements.TogUnder, decoded.Toggles[_sdec9f2("yoLv0Ci23dpT")])
                    end
                end
                if decoded.Sliders then
                    if decoded.Sliders[_sdec9f2("y43m1Jkn/5tHq7J9KeGT")] ~= nil then fovRadius = decoded.Sliders[_sdec9f2("y43m1Jkn/5tHq7J9KeGT")] secureLoadToggle(UIElements.SliFOVSize, fovRadius) end
                    if decoded.Sliders[_sdec9f2("y43m1Jkn/5tHq/4VBtqnPYQ=")] ~= nil then hitboxSize = decoded.Sliders[_sdec9f2("y43m1Jkn/5tHq/4VBtqnPYQ=")] end
                    if decoded.Sliders[_sdec9f2("y43m1Jkn/5trp6o/ANblFY6PMxKO")] ~= nil then hitboxBigSize = decoded.Sliders[_sdec9f2("y43m1Jkn/5trp6o/ANblFY6PMxKO")] end
                    if decoded.Sliders[_sdec9f2("yYPnwDfz/ptop7IxT/2qJ5KK")] ~= nil then
                        KillSoundVolume = decoded.Sliders[_sdec9f2("yYPnwDfz/ptop7IxT/2qJ5KK")]
                        KillSoundPlayer.Volume = KillSoundVolume
                        ShootSoundPlayer.Volume = KillSoundVolume
                        ReloadSoundPlayer.Volume = KillSoundVolume
                    end
                    if decoded.Sliders[_sdec9f2("yYnn2jn/9NpH7pgxFg==")] ~= nil then flySpeed = decoded.Sliders[_sdec9f2("yYnn2jn/9NpH7pgxFg==")] end
                    if decoded.Sliders[_sdec9f2("yYnn2jn/9NpH7o0tCsuh")] ~= nil then speedValue = decoded.Sliders[_sdec9f2("yYnn2jn/9NpH7o0tCsuh")] end
                    if decoded.Sliders[_sdec9f2("yoLv0Ci2wMlMqKszC8ehM5g=")] ~= nil then underDepth = decoded.Sliders[_sdec9f2("yoLv0Ci2wMlMqKszC8ehM5g=")] end
                    if decoded.Sliders[_sdec9f2("yoLv0Ci2xt5Pob00C8+h")] ~= nil then underSpeed = decoded.Sliders[_sdec9f2("yoLv0Ci2xt5Pob00C8+h")] end
                    if decoded.Sliders[_sdec9f2("1IXn2Rv6/Jtnp60pDsCmO53OEBeT")] ~= nil then KILLALL_MAX_TARGET_DISTANCE = decoded.Sliders[_sdec9f2("1IXn2Rv6/Jtnp60pDsCmO53OEBeT")] end
                    if decoded.Sliders[_sdec9f2("1IXn2Rv6/JtwubczCA==")] ~= nil then KILLALL_SWING_INTERVAL = decoded.Sliders[_sdec9f2("1IXn2Rv6/JtwubczCA==")] end
                    if decoded.Sliders[_sdec9f2("1IXn2Rv6/Jtxq70yHdysNpM=")] ~= nil then KILLALL_MOVE_SPEED = decoded.Sliders[_sdec9f2("1IXn2Rv6/Jtxq70yHdysNpM=")] end
                end
                if decoded.Colors then
                    if decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9")] then
                        hitboxColor = Color3.new(decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9")].R, decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9")].G, decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9")].B)
                    end
                    if decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9crucPBiPww==")] then
                        hitboxBigColor = Color3.new(decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9crucPBiPww==")].R, decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9crucPBiPww==")].G, decoded.Colors[_sdec9f2("3IPn2ii29N4DhrcpDcG9crucPBiPww==")].B)
                    end
                    if decoded.Colors[_sdec9f2("3IPn2ii29N5P7psOPw==")] then
                        local cEsp = Color3.new(decoded.Colors[_sdec9f2("3IPn2ii29N5P7psOPw==")].R, decoded.Colors[_sdec9f2("3IPn2ii29N5P7psOPw==")].G, decoded.Colors[_sdec9f2("3IPn2ii29N5P7psOPw==")].B)
                        espColor = cEsp
                        secureLoadToggle(UIElements.ColEsp, cEsp)
                    end
                end
                if decoded.Extras then
                    if decoded.Extras[_sdec9f2("z435wT+2w9JPq7ApT++sPw==")] then
                        silentAimTargetPart = decoded.Extras[_sdec9f2("z435wT+2w9JPq7ApT++sPw==")]
                        if UIElements.DropSilentAimPart then pcall(function() UIElements.DropSilentAimPart:Select(silentAimTargetPart) end) end
                    end
                    if decoded.Extras[_sdec9f2("0YPm1yjzsPNKurwyFw==")] then hitboxNombre = decoded.Extras[_sdec9f2("0YPm1yjzsPNKurwyFw==")] end
                    if decoded.Extras[_sdec9f2("2YPl0TU=")] then
                        for _, fondo in ipairs(Backgrounds) do
                            if fondo.Name == decoded.Extras[_sdec9f2("2YPl0TU=")] then
                                SelectedFondo = fondo
                                break
                            end
                        end
                        ApplySelectedBackground()
                    end
                    if decoded.Extras[_sdec9f2("y4nm1A==")] then
                        SelectedTheme = decoded.Extras[_sdec9f2("y4nm1A==")]
                        pcall(function() WindUI:SetTheme(SelectedTheme) end)
                    end
                end
                notify(_sdec9f2("05nqlTL389A="), _sdec9f2("uA==") .. selectedConfig .. _sdec9f2("uMzo1Cjx8d9C7r0yAY4G+4SHKRnF"))
            else
                notify(_sdec9f2("05nqlTL389A="), _sdec9f2("2p752ii28dcDors4HY6gPtyPLxWDz1W7nw=="))
            end
        else
            notify(_sdec9f2("05nqlTL389A="), _sdec9f2("042r1jX49tJEu6w8DMcG4ZLOMxnLw1u9wrOVqg=="))
        end
    end
})

task.spawn(function()
    task.wait(1)
    refreshConfigs()
end)

fechaUpdate = _sdec9f2("rd6khGu5oosR+A==")
cosasAgregadas = { _sdec9f2("24n41jvk99oDqrt9A8/lO5KaOASNx1n00qiepMS0zTLD0vRnkNEJZPmHHqmnByWk7CSQ756wxBkQ+w3LxQ=="), _sdec9f2("3YP/2jTz45tHq7J9CcK8cpEt/AXLwVG136OV99202yTD1uxph54DZPLCFKi9Qimi6mid9cq+xfrB+gjby/N5l+c="), _sdec9f2("z5nlwTW2895Nuqw8A46gPNyCMgXL1kK61KuV99HkyTPSl/96kZADMPmDBau8EWuj6mrR7oW8yKiR7Qvcxe9wiw==") }
cosasArregladas = { _sdec9f2("2oCrxTv49dcDqrsxT8ipK9yXPFaFyQOn1Oed8ZTizWHA2PJnw5IFJeWGGOe+AyWk6mGf/5n/3LSR7QvcaTJ7"), _sdec9f2("3YP/2jTz45tar/4zAI62N9yfKBOPx030xbWR5pDwxzKTxPcokIQVKP+DBOe1Fy6i4iSV/4b/y7XFTNfG"), _sdec9f2("2oDi2DP48d9M7rsxT+CqMZCHLVrLw1G1kaKcpIDhzWHX1vxpw5MRKg==") }

function buildUpdateText()
    local lineas = {}
    if #cosasAgregadas > 0 then
        table.insert(lineas, _sdec9f2("o4rk2y6289RPoaxgSI31YpqIZUbMmB+2j4mF4Yf7kn2c1aA0zJcfKv/c"))
        for _, texto in ipairs(cosasAgregadas) do table.insert(lineas, _sdec9f2("o4rk2y6289RPoaxgSI31YpqIZUbMmAj0") .. texto .. _sdec9f2("o8Pt2jTirg==")) end
        if #cosasArregladas > 0 then table.insert(lineas, _sdec9f2("")) end
    end
    if #cosasArregladas > 0 then
        table.insert(lineas, _sdec9f2("o4rk2y6289RPoaxgSI2jY5/abRDMmB+2j4aC9pTzxC7AjaIngc9Ma+2NGbPt"))
        for _, texto in ipairs(cosasArregladas) do table.insert(lineas, _sdec9f2("o4rk2y6289RPoaxgSI2jY5/abRDMmF30") .. texto .. _sdec9f2("o8Pt2jTirg==")) end
    end
    return table.concat(lineas, _sdec9f2("lQ=="))
end

Tabs.Update:Section({ Title = _sdec9f2("3o//wDv6+cFCrbcyAcu2"), Icon = _sdec9f2("7IPn1Cis89dMu7pwC8GyPJCBPBLGxEy41Q==") })

updatePara = Tabs.Update:Paragraph({
    Title = _sdec9f2("XHbnwTP78ZtCraooDsKsKJ2NNLVYyBn0") .. fechaUpdate,
    Desc = buildUpdateText()
})

notify(_sdec9f2("05nqlTL389A="), _sdec9f2("3I350jvy/5tAoawvCs2xM5GLMwKOiA=="))