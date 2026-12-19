--[[
===============================================================================
===============================================================================
===============================================================================
]]

-- ===== NUBS HUB =====
HUB_NAME = "NUBS HUB"

-- iconos
ICONO = {
    add_circle = "circle-plus",
    arrow_down = "circle-arrow-down",
    arrow_up = "circle-arrow-up",
    box = "container",
    buildings = "castle",
    checklist = "clipboard-check",
    close_circle = "circle-x",
    cloud_download = "cloud-download",
    crown_star = "gem",
    cursor = "pointer",
    danger_triangle = "ghost",
    diskette = "hard-drive",
    dollar = "banknote",
    emoji_funny_circle = "party-popper",
    eye = "glasses",
    filter = "list-filter",
    flame = "zap",
    folder_open = "folder-tree",
    folder_with_files = "archive",
    gallery = "images",
    gift = "candy",
    hammer = "wrench",
    hashtag = "binary",
    home = "house",
    info_circle = "badge-info",
    keyboard = "command",
    layers = "boxes",
    layers_minimalistic = "blocks",
    map_arrow_square = "navigation",
    maximize_square = "expand",
    music_note = "headphones",
    music_note_2 = "disc-3",
    palette = "paintbrush",
    pause_circle = "circle-pause",
    play = "circle-play",
    play_circle = "play",
    playlist = "list-music",
    radar = "scan-eye",
    refresh = "refresh-ccw",
    refresh_circle = "repeat",
    rocket = "plane",
    server = "database",
    settings = "cog",
    shield_warning = "octagon-alert",
    skip_next = "chevrons-right",
    skip_previous = "chevrons-left",
    smile_circle = "drama",
    speaker = "audio-lines",
    star = "sparkles",
    target = "locate-fixed",
    text_field = "text-cursor-input",
    trash_bin_trash = "eraser",
    tuning_2 = "settings-2",
    user = "circle-user",
    volume_loud = "megaphone",
    walking = "person-standing",
    widget = "app-window",
}

Players = game:GetService("Players")
RunService = game:GetService("RunService")
UserInputService = game:GetService("UserInputService")
ReplicatedStorage = game:GetService("ReplicatedStorage")
TweenService = game:GetService("TweenService")
MarketplaceService = game:GetService("MarketplaceService")
HttpService = game:GetService("HttpService")
workspace = game:GetService("Workspace")
TeleportService = game:GetService("TeleportService")
SoundService = game:GetService("SoundService")

jugador = Players.LocalPlayer
while not jugador do task.wait() jugador = Players.LocalPlayer end

camara = workspace.CurrentCamera
raton = jugador:GetMouse()

FOVVisiblePreferencia = false
FOVRadio = 120
autoDisparoActivado = false
autoDisparoAgresivoActivado = false
autoDisparoObjetivoParte = "Cabeza"
silenciosoPunteriaManualActivado = false
silenciosoPunteriaFOVActivado = false
silenciosoPunteriaObjetivoParte = "Cabeza"
equipoRevisarActivado = true
ESPActivado = false
ESPColor = Color3.fromRGB(255, 255, 255)
ESPAjustes = { Glow = true }
BajaTodosActivado = false
hitboxActivado = false
hitboxInvisible = false
hitboxTamano = 4.5
hitboxNombre = "Cuerpo"
hitboxColor = Color3.fromRGB(255, 0, 0)
hitboxGrandeActivado = false
hitboxGrandeInvisible = false
hitboxGrandeTamano = 9
hitboxGrandeColor = Color3.fromRGB(0, 255, 255)
velocidadActivado = false
velocidadValor = 26
velocidadVariacion = true
velocidadVarActual = 0
velocidadVarTemporizador = 0
bajoActivado = false
bajoProfundidad = 45
bajoVelocidad = 40
bajoSueloY = nil
bajoConexion = nil
bajoEntradaArriba = false
bajoEntradaAbajo = false

animacionActualActiva = nil
misAnimacionesOriginales = nil
UiElementos = {}
NotificacionesActivado = false

Atajos = { ToggleUI = "RightControl", ToggleKillAll = "K", ToggleFly = "F" }

function notificar(title, text)
    warn("[" .. tostring(title) .. "] " .. tostring(text))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(title),
            Text = tostring(text),
            Duration = 8
        })
    end)
end

pantallaGui = Instance.new("ScreenGui")
pantallaGui.Name = "NubsHub_Overlays"
pantallaGui.ResetOnSpawn = false
pantallaGui.IgnoreGuiInset = true
pantallaGui.DisplayOrder = 999
pantallaGui.Parent = jugador:WaitForChild("PlayerGui")

ESPCarpeta = Instance.new("Folder")
ESPCarpeta.Name = "NubsESPFolder"
ESPCarpeta.Parent = pantallaGui

function crearArrastrable(guiObject, objectToMove, callback)
    local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
    local function isClickInput(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    guiObject.InputBegan:Connect(function(input)
        if not isClickInput(input) then return end
        local target = input.Target
        if target and target ~= guiObject then
            if target:IsA("GuiButton") or target:FindFirstAncestorOfClass("GuiButton") then return end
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

NotifContenedor = Instance.new("Frame")
NotifContenedor.Name = "NubsMinimalNotifs"
NotifContenedor.Size = UDim2.new(0, 300, 0.5, 0)
NotifContenedor.AnchorPoint = Vector2.new(1, 1)
NotifContenedor.Position = UDim2.new(1, -20, 1, -20)
NotifContenedor.BackgroundTransparency = 1
NotifContenedor.Parent = pantallaGui

disposicion = Instance.new("UIListLayout", NotifContenedor)
disposicion.VerticalAlignment = Enum.VerticalAlignment.Bottom
disposicion.HorizontalAlignment = Enum.HorizontalAlignment.Right
disposicion.SortOrder = Enum.SortOrder.LayoutOrder
disposicion.Padding = UDim.new(0, 8)

function mostrarInferiorMensaje(text)
    if not NotificacionesActivado then return end
end

_load = loadstring or load
_version = "1.6.68"
uiArchivoNombre = "NubsHub_UI_" .. _version .. ".lua"
tiempoArchivoNombre = "NubsHub_UI_" .. _version .. ".time"

if not _load then
    notificar(HUB_NAME, "Tu ejecutor no tiene loadstring/load.")
    return
end

UI_ESPEJOS = {
    "https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    "https://cdn.statically.io/gh/Footagesus/WindUI/main/main.lua",
    "https://github.com/Footagesus/WindUI/raw/main/main.lua",
}

function httpObtenerTexto(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 2000 then return res end

    local ok2, res2 = pcall(function() return game:HttpGet(url, true) end)
    if ok2 and type(res2) == "string" and #res2 > 2000 then return res2 end

    local okReq, reqRes = pcall(function()
        if syn and syn.request then
            return syn.request({ Url = url, Method = "GET" }).Body
        elseif http_request then
            return http_request({ Url = url, Method = "GET" }).Body
        elseif request then
            return request({ Url = url, Method = "GET" }).Body
        end
    end)
    if okReq and type(reqRes) == "string" and #reqRes > 2000 then return reqRes end

    return nil
end

function construirDesdeCodigo(code)
    if type(code) ~= "string" or #code < 2000 then return nil, "respuesta vacía" end
    if not string.find(code, "CreateWindow", 1, true) then return nil, "no parece ser WindUI" end
    local fn, err = _load(code)
    if not fn then return nil, "loadstring falló: " .. tostring(err) end
    local okRun, res = pcall(fn)
    if not okRun then return nil, "error al ejecutar: " .. tostring(res) end
    if type(res) ~= "table" then return nil, "la librería no devolvió tabla" end
    return res
end

cargado = false
erroresCarga = {}

if type(getgenv().WindUI) == "table" then
    WindUI = getgenv().WindUI
    cargado = true
end

if not cargado and isfile and readfile and isfile(uiArchivoNombre) then
    local okRead, code = pcall(readfile, uiArchivoNombre)
    if okRead and code then
        local lib, err = construirDesdeCodigo(code)
        if lib then
            WindUI = lib
            cargado = true
        else
            pcall(function() if delfile then delfile(uiArchivoNombre) end end)
            table.insert(erroresCarga, "cache roto -> " .. tostring(err))
        end
    end
end

if not cargado then
    for _, url in ipairs(UI_ESPEJOS) do
        if cargado then break end
        local code = httpObtenerTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiArchivoNombre, code)
                    pcall(writefile, tiempoArchivoNombre, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. " -> " .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. " -> sin respuesta")
        end
        task.wait(0.15)
    end
end

if not cargado then
    local api = httpObtenerTexto("https://api.github.com/repos/Footagesus/WindUI/releases/latest")
    local tag = api and api:match('"tag_name"%s*:%s*"([^"]+)"')
    if tag then
        local url = "https://github.com/Footagesus/WindUI/releases/download/" .. tag .. "/main.lua"
        local code = httpObtenerTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiArchivoNombre, code)
                    pcall(writefile, tiempoArchivoNombre, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. " -> " .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. " -> sin respuesta")
        end
    end
end

if not cargado or type(WindUI) ~= "table" then
    notificar(HUB_NAME, "No se pudo cargar la interfaz. Revisa conexión o ejecutor.")
    for _, e in ipairs(erroresCarga) do warn("[WindUI] " .. e) end
    return
end

-- ===== Fondos guardados (se cargan antes de crear la ventana) =====
FONDOS_FILE = "NubsHub_Fondos.json"
FondosGuardados = { Lista = {}, Seleccion = nil }

function fondoRef(id)
    return "rbxthumb://type=Asset&id=" .. tostring(id) .. "&w=420&h=420"
end

function cargarFondosGuardados()
    if not (isfile and readfile) then return end
    pcall(function()
        if not isfile(FONDOS_FILE) then return end
        local data = HttpService:JSONDecode(readfile(FONDOS_FILE))
        if type(data) ~= "table" then return end
        if type(data.Lista) == "table" then
            for _, f in ipairs(data.Lista) do
                if type(f) == "table" and type(f.Name) == "string" and tostring(f.ID):match("^%d+$") then
                    table.insert(FondosGuardados.Lista, { Name = f.Name, ID = tostring(f.ID) })
                end
            end
        end
        if type(data.Seleccion) == "string" then FondosGuardados.Seleccion = data.Seleccion end
    end)
end

function guardarFondos()
    if not writefile then return false end
    return (pcall(function()
        writefile(FONDOS_FILE, HttpService:JSONEncode(FondosGuardados))
    end))
end

cargarFondosGuardados()

INICIAL_FONDO_REF = nil
for _, f in ipairs(FondosGuardados.Lista) do
    if f.ID == FondosGuardados.Seleccion then INICIAL_FONDO_REF = fondoRef(f.ID) end
end

okWindow, Window = pcall(function()
    return WindUI:CreateWindow({
        Title = HUB_NAME,
        Author = "",
        Folder = "Nubs_WindUI",
        Acrylic = false,
        Transparent = false,
        NewElements = true,
        HideSearchBar = false,
        Background = INICIAL_FONDO_REF,
        BackgroundImageTransparency = 0.35,
        OpenButton = {
            Title = HUB_NAME,
            IconSize = 9,
            CornerRadius = UDim.new(1),
            StrokeThickness = 2,
            Enabled = true,
            Draggable = true,
            Scale = 0.82,
            Color = ColorSequence.new(Color3.fromHex("#110070"), Color3.fromHex("#300364"))
        },
        Topbar = { Height = 44, ButtonsType = "Default" }
    })
end)

if not okWindow or not Window then
    notificar(HUB_NAME, "Error creando la ventana: " .. tostring(Window))
    return
end

arcoirisActivado = true
arcoirisTono = 0
arcoirisEtiquetas = {}
arcoirisDegradados = {}
arcoirisUltimoEscanear = 0
arcoirisUltimoFull = 0
arcoirisAcum = 0
arcoirisGuis = {}

function arcoirisTieneTituloDentro(obj)
    for _, sub in ipairs(obj:GetDescendants()) do
        if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Text == HUB_NAME then
            return true
        end
    end
    return false
end

function arcoirisEscanear(completo)
    for label in pairs(arcoirisEtiquetas) do
        if not label.Parent then arcoirisEtiquetas[label] = nil end
    end
    for grad in pairs(arcoirisDegradados) do
        if not grad.Parent then arcoirisDegradados[grad] = nil end
    end

    -- Escaneo completo (caro) solo al inicio y cada 30 s; el resto solo mira las ScreenGui del hub.
    local raices = {}
    if completo or next(arcoirisGuis) == nil then
        local pg = jugador:FindFirstChild("PlayerGui")
        if pg then table.insert(raices, pg) end
        local okcg, cg = pcall(function() return game:GetService("CoreGui") end)
        if okcg and cg then table.insert(raices, cg) end
    else
        for gui in pairs(arcoirisGuis) do
            if gui.Parent then table.insert(raices, gui) else arcoirisGuis[gui] = nil end
        end
    end

    for _, root in ipairs(raices) do
        for _, d in ipairs(root:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Text == HUB_NAME then
                arcoirisEtiquetas[d] = true
                local gui = d:FindFirstAncestorOfClass("ScreenGui")
                if gui then arcoirisGuis[gui] = true end
            elseif d:IsA("UIGradient") then
                local parent = d.Parent
                if parent and arcoirisTieneTituloDentro(parent) then
                    arcoirisDegradados[d] = true
                end
            end
        end
    end
end

arcoirisEscanear(true)

RunService.RenderStepped:Connect(function(dt)
    if not arcoirisActivado then return end
    arcoirisAcum = arcoirisAcum + dt
    if arcoirisAcum < 1 / 30 then return end   -- 30 actualizaciones por segundo bastan para el color
    arcoirisTono = (arcoirisTono + arcoirisAcum * 0.35) % 1
    arcoirisAcum = 0

    local now = os.clock()
    if now - arcoirisUltimoEscanear > 4 then
        arcoirisUltimoEscanear = now
        local completo = now - arcoirisUltimoFull > 30
        if completo then arcoirisUltimoFull = now end
        arcoirisEscanear(completo)
    end

    local c1 = Color3.fromHSV(arcoirisTono, 1, 1)
    local c2 = Color3.fromHSV((arcoirisTono + 0.12) % 1, 1, 1)

    for label in pairs(arcoirisEtiquetas) do
        if label.Parent then label.TextColor3 = c1 end
    end
    for grad in pairs(arcoirisDegradados) do
        if grad.Parent then grad.Color = ColorSequence.new(c1, c2) end
    end
end)

PrincipalSeccion = Window:Section({ Title = "Funciones Principales", Icon = ICONO.star, Opened = true })
ExtraSeccion = Window:Section({ Title = "Configs & Extra", Icon = ICONO.widget, Opened = true })
InfoSeccion = Window:Section({ Title = "Info", Icon = ICONO.info_circle })

Pestanas = {
    Inicio = PrincipalSeccion:Tab({ Title = "Inicio", Icon = ICONO.home }),
    Aim = PrincipalSeccion:Tab({ Title = "Aimbot", Icon = ICONO.target }),
    Vis = PrincipalSeccion:Tab({ Title = "Visuales", Icon = ICONO.eye }),
    Farm = PrincipalSeccion:Tab({ Title = "AutoFarm", Icon = ICONO.dollar }),
    Fly = PrincipalSeccion:Tab({ Title = "Fly", Icon = ICONO.rocket }),
    Speed = PrincipalSeccion:Tab({ Title = "Speed", Icon = ICONO.walking }),
    Under = PrincipalSeccion:Tab({ Title = "Under Map", Icon = ICONO.layers_minimalistic }),
    Estructuras = PrincipalSeccion:Tab({ Title = "Estructuras", Icon = ICONO.buildings }),
    KillAll = PrincipalSeccion:Tab({ Title = "Kill All", Icon = ICONO.danger_triangle }),
    RachaFarm = PrincipalSeccion:Tab({ Title = "Racha Farm", Icon = ICONO.flame }),
    Animaciones = PrincipalSeccion:Tab({ Title = "Animaciones", Icon = ICONO.smile_circle }),
    Sonidos = ExtraSeccion:Tab({ Title = "Sonidos", Icon = ICONO.speaker }),
    Guardado = ExtraSeccion:Tab({ Title = "Guardado", Icon = ICONO.diskette }),
    Music = ExtraSeccion:Tab({ Title = "Música", Icon = ICONO.music_note_2 }),
    Fondos = ExtraSeccion:Tab({ Title = "Fondos", Icon = ICONO.gallery }),
    Emotes = ExtraSeccion:Tab({ Title = "Emotes", Icon = ICONO.emoji_funny_circle }),
    Items = ExtraSeccion:Tab({ Title = "Items", Icon = ICONO.crown_star }),
    Avisos = InfoSeccion:Tab({ Title = "Avisos", Icon = ICONO.shield_warning }),
    Update = InfoSeccion:Tab({ Title = "Update", Icon = ICONO.cloud_download })
}

COLORES_NEUTROS = {
    ["White"] = true,
    ["Medium stone grey"] = true,
    ["Medium Stone Grey"] = true,
    ["Really black"] = true,
    ["Really Black"] = true,
    ["Institutional white"] = true,
    ["Institutional White"] = true,
    ["Ghost grey"] = true,
    ["Ghost Grey"] = true,
}

function esColorVerde(c)
    if typeof(c) ~= "Color3" then return false end
    return c.G >= 0.55 and c.G > c.R and c.G > c.B and (c.G - c.R) >= 0.15 and (c.G - c.B) >= 0.15
end

function guiTieneVerde(obj)
    if not obj then return false end
    local okBg, bg = pcall(function() return obj.BackgroundColor3 end)
    if okBg and bg and esColorVerde(bg) then return true end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        local okT, tc = pcall(function() return obj.TextColor3 end)
        if okT and tc and esColorVerde(tc) then return true end
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        local okI, ic = pcall(function() return obj.ImageColor3 end)
        if okI and ic and esColorVerde(ic) then return true end
    end
    return false
end

function contenedorTieneVerde(container)
    if not container then return false end
    for _, desc in ipairs(container:GetDescendants()) do
        if desc:IsA("GuiObject") and guiTieneVerde(desc) then
            return true
        end
        if desc:IsA("Highlight") then
            if esColorVerde(desc.FillColor) or esColorVerde(desc.OutlineColor) then
                return true
            end
        end
        if desc:IsA("ParticleEmitter") then
            local ok, cs = pcall(function() return desc.Color end)
            if ok and cs then
                local c0 = cs.Keypoints and cs.Keypoints[1] and cs.Keypoints[1].Value
                if c0 and esColorVerde(c0) then return true end
            end
        end
        if desc:IsA("PointLight") or desc:IsA("SpotLight") then
            local ok, c = pcall(function() return desc.Color end)
            if ok and esColorVerde(c) then return true end
        end
        if desc:IsA("BillboardGui") then
            for _, sub in ipairs(desc:GetDescendants()) do
                if sub:IsA("GuiObject") and guiTieneVerde(sub) then return true end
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
    "IsAlly","Ally","AllyMarker","isAlly","is_ally","ally",
    "Teammate","isTeammate","is_teammate","IsTeammate",
    "Friendly","isFriendly","IsFriendly","is_friendly"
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
        if v1 == true or v1 == "true" or v1 == "Ally" or v1 == "ally" then
            resultado = true; break
        end
        if char then
            local v2 = char:GetAttribute(attrName)
            if v2 == true or v2 == "true" or v2 == "Ally" or v2 == "ally" then
                resultado = true; break
            end
        end
    end

    if not resultado then
        local myAttr = jugador:GetAttribute("Team") or jugador:GetAttribute("team")
        local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
        if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" and myAttr == otherAttr then
            resultado = true
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild("Head")
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, child in ipairs(hrp:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Highlight") then
                if esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if head and contenedorTieneVerde(head) then resultado = true end
        if not resultado and hrp and contenedorTieneVerde(hrp) then resultado = true end
    end

    marcaAliadoCache[targetPlayer] = { value = resultado, time = now }
    return resultado
end

function esEnemigo(targetPlayer)
    if not targetPlayer or targetPlayer == jugador then return false end

    if tieneMarcaAliado(targetPlayer) then return false end

    if not equipoRevisarActivado then return true end

    local myColorName = jugador.TeamColor and jugador.TeamColor.Name or "White"
    local otherColorName = targetPlayer.TeamColor and targetPlayer.TeamColor.Name or "White"
    local myColorNeutral = COLORES_NEUTROS[myColorName] == true
    local otherColorNeutral = COLORES_NEUTROS[otherColorName] == true
    if not myColorNeutral and not otherColorNeutral then
        if jugador.TeamColor == targetPlayer.TeamColor then
            return false
        else
            return true
        end
    end

    if jugador.Team ~= nil and targetPlayer.Team ~= nil then
        if jugador.Team == targetPlayer.Team then return false end
        return true
    end

    local myAttr = jugador:GetAttribute("Team") or jugador:GetAttribute("team")
    local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" then
        return myAttr ~= otherAttr
    end

    return true
end

function esCompaneroDeEquipo(targetPlayer)
    if not targetPlayer or targetPlayer == jugador then return true end

    local myColor = jugador.TeamColor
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

    if jugador.Team and targetPlayer.Team then
        return jugador.Team == targetPlayer.Team
    end

    local myAttr = jugador:GetAttribute("Team") or jugador:GetAttribute("team")
    local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if myAttr and otherAttr and myAttr ~= "" and otherAttr ~= "" then
        return myAttr == otherAttr
    end

    return false
end

function estaEnLobby()
    local char = jugador.Character
    if not char then return true end
    if char:FindFirstChildOfClass("ForceField") then return true end
    if jugador.Team then
        local tName = string.lower(jugador.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return true
        end
    end
    return false
end

function EsEnPartidaEstricto()
    local gui = jugador:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main") or gui

    local gameFrame = main:FindFirstChild("MainGameFrame")
    if not gameFrame or not gameFrame.Visible then return false end

    local score = gameFrame:FindFirstChild("IngameScore")
    local timer = score and score:FindFirstChild("Timer")
    if not timer then return false end
    if not (timer:IsA("TextLabel") or timer:IsA("TextButton") or timer:IsA("TextBox")) then
        return false
    end

    local txt = tostring(timer.Text or ""):gsub("%s", "")
    if txt == "" then return false end
    if string.find(txt, "-") then return false end
    if txt == "0:00" or txt == "00:00" or txt == "0:0" then return false end

    return txt:match("^%d+:%d%d$") ~= nil
end

function EsEnPartidaOCargando()
    local gui = jugador:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main") or gui
    local gameFrame = main:FindFirstChild("MainGameFrame")
    if not gameFrame or not gameFrame.Visible then return false end

    local gameAttr = jugador:GetAttribute("Game")
    if gameAttr == nil or gameAttr == "" then return false end

    return true
end

function esEnemigoValido(targetPlayer)
    if not targetPlayer or targetPlayer == jugador then return false end
    if not esEnemigo(targetPlayer) then return false end
    local char = targetPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if char:FindFirstChildOfClass("ForceField") then return false end
    if targetPlayer.Team then
        local tName = string.lower(targetPlayer.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return false
        end
    end
    return true
end

function esCuchillo(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Slash") or item:FindFirstChild("SlashStart") then return true end
    local nombre = string.lower(item.Name)
    if string.find(nombre, "knife") or string.find(nombre, "cuchillo") or string.find(nombre, "dagger") then return true end
    return false
end

function esPistola(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Throw", true) or item:FindFirstChild("KnifeClient", true) or item:FindFirstChild("KnifeServer", true) then return false end
    if esCuchillo(item) then return false end
    local nombre = string.lower(item.Name)
    local ignorar = {"combat", "fist", "wallet", "phone", "punch", "boombox", "radio", "knife", "blade", "cuchillo", "dagger", "kunai", "sword", "toy", "juguete", "pizza", "burger", "teddy", "balloon", "drink", "food", "delete"}
    for _, palabra in ipairs(ignorar) do if string.find(nombre, palabra) then return false end end
    return true
end

function obtenerPistola()
    local char = jugador.Character
    if not char then return nil end
    local backpack = jugador:FindFirstChildOfClass("Backpack")
    if char then for _, item in ipairs(char:GetChildren()) do if esPistola(item) then return item end end end
    if backpack then for _, item in ipairs(backpack:GetChildren()) do if esPistola(item) then return item end end end
    return nil
end

function estaRecargando(arma)
    if not arma or not arma:IsA("Tool") then return false end

    for _, name in ipairs({"Reloading", "IsReloading", "reloading", "isReloading", "Reload", "reload"}) do
        local v = arma:GetAttribute(name)
        if v == true or v == "true" then return true end
    end

    for _, child in ipairs(arma:GetChildren()) do
        if child:IsA("BoolValue") and child.Value == true then
            local n = string.lower(child.Name)
            if string.find(n, "reload") or string.find(n, "recarg") then
                return true
            end
        end
    end

    local char = jugador.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            local animId = track.Animation and track.Animation.AnimationId or ""
            if string.find(string.lower(animId), "reload") then
                return true
            end
        end
    end

    for _, s in ipairs(arma:GetDescendants()) do
        if s:IsA("Sound") and s.Playing then
            local n = string.lower(s.Name)
            if string.find(n, "reload") or string.find(n, "recarg") then
                return true
            end
        end
    end

    return false
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= jugador then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= jugador then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end)
Players.PlayerRemoving:Connect(function(p) invalidarMarcaAliado(p) end)
jugador.CharacterAdded:Connect(function() for p in pairs(marcaAliadoCache) do marcaAliadoCache[p] = nil end end)

ConexionGestor = {}
ConexionGestor.__index = ConexionGestor

function ConexionGestor.new() return setmetatable({ Items = {} }, ConexionGestor) end
function ConexionGestor:Add(task) self.Items[#self.Items + 1] = task; return task end
function ConexionGestor:Cleanup()
    for i = #self.Items, 1, -1 do
        local item = self.Items[i]
        self.Items[i] = nil
        local t = typeof(item)
        if t == "RBXScriptConnection" then pcall(function() item:Disconnect() end)
        elseif t == "Instance" then pcall(function() item:Destroy() end)
        elseif t == "function" then pcall(item) end
    end
end

-- ================= HITBOX (caja unica, estilo clasico) =================
hitboxCajas = setmetatable({}, { __mode = "k" })

function limpiarHitboxPersonaje(char)
    if not char then return end
    local caja = hitboxCajas[char]
    if caja then
        if caja.Parent then pcall(function() caja:Destroy() end) end
        hitboxCajas[char] = nil
    end
end

function limpiarHitboxes()
    for _, p in ipairs(Players:GetPlayers()) do
        limpiarHitboxPersonaje(p.Character)
    end
    table.clear(hitboxCajas)
end

function crearHitbox(char, size, inv, color, nombre)
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local caja = Instance.new("Part")
    caja.Name = nombre or "Cuerpo"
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

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = hrp
    weld.Part1 = caja
    weld.Parent = caja

    hitboxCajas[char] = caja
    return caja
end

task.spawn(function()
    while task.wait(0.2) do
        if not (hitboxActivado or hitboxGrandeActivado) then
            if next(hitboxCajas) then limpiarHitboxes() end
            continue
        end

        if not EsEnPartidaEstricto() then continue end

        local usarGrande = hitboxGrandeActivado
        local size = usarGrande and hitboxGrandeTamano or hitboxTamano
        local inv = usarGrande and hitboxGrandeInvisible or hitboxInvisible
        local col = usarGrande and hitboxGrandeColor or hitboxColor

        for _, p in ipairs(Players:GetPlayers()) do
            local c = p.Character
            if c then
                if p ~= jugador and esEnemigoValido(p) then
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
                    limpiarHitboxPersonaje(c)
                end
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    limpiarHitboxPersonaje(p.Character)
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterRemoving:Connect(function() limpiarHitboxPersonaje(p.Character) end)
end)

ZonaZonaConfig = {
    ["Right Platforms"] = {
        ["1v1"] = { ZoneName = "PadZone1", MainPad = "Pad1", AltPad = "Pad2" },
        ["2v2"] = { ZoneName = "PadZone2", MainPad = "Pad1", AltPad = "Pad2" },
        ["3v3"] = { ZoneName = "PadZone3", MainPad = "Pad1", AltPad = "Pad2" },
        ["4v4"] = { ZoneName = "PadZone4", MainPad = "Pad1", AltPad = "Pad2" }
    },
    ["Left Platforms"] = {
        ["1v1"] = { ZoneName = "PadZone5", MainPad = "Pad1", AltPad = "Pad2" },
        ["2v2"] = { ZoneName = "PadZone6", MainPad = "Pad1", AltPad = "Pad2" },
        ["3v3"] = { ZoneName = "PadZone7", MainPad = "Pad1", AltPad = "Pad2" },
        ["4v4"] = { ZoneName = "PadZone8", MainPad = "Pad1", AltPad = "Pad2" }
    }
}

AutoTeletransportePrincipalAlt = {}
AutoTeletransportePrincipalAlt.__index = AutoTeletransportePrincipalAlt

function AutoTeletransportePrincipalAlt.new()
    return setmetatable({
        Running = false, Connections = ConexionGestor.new(), Acc = 0, TickInterval = 0.5,
        ActiveRole = nil, DuelType = "1v1", PlatformRow = "Right Platforms",
        LastTeleport = 0, LastVote = 0, LastCancel = 0,
        TeleportCooldown = 0.5, VoteCooldown = 1, CancelCooldown = 1,
        VotedMap = nil, HighlightedPad = nil, PadColors = {}, ManualHold = false,
    }, AutoTeletransportePrincipalAlt)
end

function AutoTeletransportePrincipalAlt:GetActiveRole()
    if self.ActiveRole == "Main" then return "Main" end
    if self.ActiveRole == "Alt" then return "Alt" end
    return nil
end

function AutoTeletransportePrincipalAlt:GetRoot()
    local char = jugador.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function AutoTeletransportePrincipalAlt:GetHumanoid()
    local char = jugador.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function AutoTeletransportePrincipalAlt:Attr(name)
    local v = jugador:GetAttribute(name)
    if typeof(v) == "string" and v ~= "" then return v end
    return nil
end

function AutoTeletransportePrincipalAlt:Snapshot()
    local gameAttr = self:Attr("Game")
    local mapAttr = self:Attr("Map")
    local char = jugador.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local alive = hum ~= nil and hum.Health > 0 and root ~= nil
    return { Game = gameAttr, Map = mapAttr, InGame = gameAttr ~= nil, InMap = gameAttr ~= nil and mapAttr ~= nil, Alive = alive }
end

function AutoTeletransportePrincipalAlt:IsOnMatch()
    local s = self:Snapshot()
    return s and s.InGame == true and s.InMap ~= true and s.Alive
end

function AutoTeletransportePrincipalAlt:IsQueued() return self:Snapshot().InGame == true end

function AutoTeletransportePrincipalAlt:ResolvePad(role)
    local rowConfig = ZonaZonaConfig[self.PlatformRow] or ZonaZonaConfig["Right Platforms"]
    local cfg = rowConfig[self.DuelType] or rowConfig["1v1"]
    local padZones = workspace:FindFirstChild("PadZones")
    if not padZones then return nil end
    local zone = padZones:FindFirstChild(cfg.ZoneName)
    if not zone then return nil end
    local padName = (role == "Alt") and cfg.AltPad or cfg.MainPad
    local holder = zone:FindFirstChild(padName)
    if not holder then return nil end
    local pad = holder:FindFirstChild("Pad")
    if pad and pad:IsA("BasePart") then return pad end
    return nil
end

function AutoTeletransportePrincipalAlt:IsOnPad(pad)
    if not pad then return false end
    local root = self:GetRoot()
    if not root then return false end
    local rel = pad.CFrame:PointToObjectSpace(root.Position)
    local half = pad.Size / 2
    return math.abs(rel.X) <= half.X + 0.5 and math.abs(rel.Z) <= half.Z + 0.5 and rel.Y >= -(half.Y + 6) and rel.Y <= half.Y + 14
end

function AutoTeletransportePrincipalAlt:MarkPad(pad, isAlt)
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

function AutoTeletransportePrincipalAlt:UnmarkPad()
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

function AutoTeletransportePrincipalAlt:FindVoteRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RF/Voting/Vote")
    if r and r:IsA("RemoteFunction") then return r end
    return nil
end

function AutoTeletransportePrincipalAlt:FindVisibleMapVote()
    local pg = jugador:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mv = main and main:FindFirstChild("MapVoting")
    local holder = mv and mv:FindFirstChild("VotingHolder")
    if not holder then return nil end
    for _, b in ipairs(holder:GetChildren()) do
        if b:IsA("ImageButton") and b.Visible and b.Name ~= "" then return b.Name end
    end
    return nil
end

function AutoTeletransportePrincipalAlt:VoteMap()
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

function AutoTeletransportePrincipalAlt:FindSetStateRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RE/Match/SetStatePlr")
    if r and r:IsA("RemoteEvent") then return r end
    return nil
end

function AutoTeletransportePrincipalAlt:CancelQueue()
    local now = os.clock()
    if now - (self.LastCancel or 0) < self.CancelCooldown then return end
    local ev = self:FindSetStateRemote()
    if not ev then return end
    self.LastCancel = now
    pcall(function() ev:FireServer("REMOVE") end)
end

function AutoTeletransportePrincipalAlt:HideGameFrame()
    local pg = jugador:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mgf = main and main:FindFirstChild("MainGameFrame")
    if mgf and mgf:IsA("GuiObject") then pcall(function() mgf.Visible = false end) end
end

function AutoTeletransportePrincipalAlt:HoldCenter()
    local hum = self:GetHumanoid()
    local root = self:GetRoot()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end

function AutoTeletransportePrincipalAlt:Teleport(pad)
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

function AutoTeletransportePrincipalAlt:Process()
    if not self.Running then return end
    local s = self:Snapshot()
    if s.InGame then
        self:UnmarkPad(); self:HoldCenter(); self:VoteMap(); return
    end
    local role = self:GetActiveRole()
    if not role then self:UnmarkPad(); return end
    local pad = self:ResolvePad(role)
    self:MarkPad(pad, role == "Alt")
    if not pad then return end
    if self:IsOnPad(pad) then return end
    local now = os.clock()
    if not self.ManualHold and now - (self.LastTeleport or 0) < self.TeleportCooldown then return end
    self.LastTeleport = now
    self:Teleport(pad)
end

function AutoTeletransportePrincipalAlt:Kick() if self.Running then self:Process() end end

function AutoTeletransportePrincipalAlt:Start()
    if self.Running then return end
    self.Running = true
    self.Acc = 0; self.LastTeleport = 0; self.LastVote = 0; self.LastCancel = 0
    self.Connections:Add(jugador:GetAttributeChangedSignal("Game"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(jugador:GetAttributeChangedSignal("Map"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(jugador:GetAttributeChangedSignal("Team"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.Running then return end
        self.Acc = self.Acc + dt
        if self.Acc >= self.TickInterval then self.Acc = 0; self:Process() end
    end))
    self:Process()
end

function AutoTeletransportePrincipalAlt:Stop()
    if not self.Running then return end
    self.Running = false
    self.Connections:Cleanup()
    self.Connections = ConexionGestor.new()
    self:UnmarkPad()
    self.VotedMap = nil
end

AutoTeletransportePrincipalAltInstancia = AutoTeletransportePrincipalAlt.new()

MATARTODOS_MOVER_VELOCIDAD               = 30
MATARTODOS_ACERCAMIENTO_DISTANCIA        = 2.0
MATARTODOS_ACERCAMIENTO_TOLERANCIA       = 0.35
MATARTODOS_GOLPE_INTERVALO           = 0.3
MATARTODOS_SEGURO_SUELO_UMBRAL    = 3
MATARTODOS_PEGARSE_MAX_TIEMPO           = 1.8
MATARTODOS_PEGARSE_MAX_DISTANCIA       = 20
MATARTODOS_VACIO_PROTECCION          = 15
MATARTODOS_VIDA_ESTANCADO_TIEMPO        = 1.2
MATARTODOS_OBJETIVO_GRACIA_TIEMPO        = 1.2
MATARTODOS_INCLINACION_GRADOS            = 90
MATARTODOS_ALTURA_DESPLAZAMIENTO            = 1.9
MATARTODOS_OCULTAR_PROFUNDIDAD               = 4
MATARTODOS_OCULTAR_DURACION            = 0.5
MATARTODOS_CUCHILLO_RANGO_Y            = 6
MATARTODOS_PREDICCION_TIEMPO          = 0.08

MATARTODOS_TEMBLOR_AMPLITUD         = 0.8
MATARTODOS_TEMBLOR_CAMBIO_MIN        = 0.05
MATARTODOS_TEMBLOR_CAMBIO_MAX        = 0.12
MATARTODOS_TEMBLOR_SUAVIZADO_VELOCIDAD        = 25

MATARTODOS_SUBTERRANEO_PROFUNDIDAD        = 2.5
MATARTODOS_SUBTERRANEO_TOLERANCIA    = 1.5

MATARTODOS_DISPARADOR_RADIO           = 5.0
MATARTODOS_VALIDACION_TOLERANCIA     = 1.0
MATARTODOS_VALIDACION_CUADROS        = 3

MATARTODOS_MAX_OBJETIVO_DISTANCIA      = 400
MATARTODOS_MIRA_PRIORIDAD       = false
MATARTODOS_REQUERIR_CUCHILLO            = true
MATARTODOS_INSTANTANEO_MODO             = false

KillAll = {}
KillAll.__index = KillAll

function KillAll.new()
    return setmetatable({
        running = false,
        connections = ConexionGestor.new(),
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
    local char = jugador.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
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
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function KillAll:GetHumanoid(p)
    local char = p and p.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function KillAll:GetFloorY(targetRoot)
    local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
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
    params.FilterDescendantsInstances = { jugador.Character, targetRoot.Parent }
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
    return horizontal <= (MATARTODOS_ACERCAMIENTO_DISTANCIA + MATARTODOS_ACERCAMIENTO_TOLERANCIA) and vertical <= MATARTODOS_CUCHILLO_RANGO_Y
end

function KillAll:IsLockedTargetValid()
    local lp = self.lockedTargetPlayer
    if not lp then return false end
    if not lp.Parent then return false end
    if not esEnemigoValido(lp) then return false end
    local char = lp.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    if hum.Health <= 0 then return false end
    return root
end

function KillAll:GetPredictedPos(targetRoot)
    local vel = Vector3.zero
    if targetRoot:IsA("BasePart") then
        vel = targetRoot.AssemblyLinearVelocity
    end
    vel = Vector3.new(vel.X, 0, vel.Z)
    return targetRoot.Position + vel * MATARTODOS_PREDICCION_TIEMPO
end

function KillAll:GetClosestEnemy()
    local myRoot = self:GetRoot(jugador)
    if not myRoot then return nil end

    local lockedRoot = self:IsLockedTargetValid()
    if lockedRoot then
        if (lockedRoot.Position - myRoot.Position).Magnitude <= MATARTODOS_MAX_OBJETIVO_DISTANCIA then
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
        if other ~= jugador and esEnemigoValido(other) then
            local hum = self:GetHumanoid(other)
            local root = self:GetRoot(other)
            if root and hum and hum.Health > 0 then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist <= MATARTODOS_MAX_OBJETIVO_DISTANCIA then
                    if not bestDist or dist < bestDist then
                        best, bestDist, bestPlayer = root, dist, other
                    end
                    if MATARTODOS_MIRA_PRIORIDAD and cam then
                        local head = root.Parent and root.Parent:FindFirstChild("Head")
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

    if MATARTODOS_MIRA_PRIORIDAD and bestScreenPlayer and self.crossRoot then
        self.lockedTargetPlayer = bestScreenPlayer
        return self.crossRoot
    end

    if bestPlayer then
        self.lockedTargetPlayer = bestPlayer
    end

    return best
end

function KillAll:IsInMatch()
    return EsEnPartidaEstricto()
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
    local hum = self:GetHumanoid(jugador)
    if hum and hum.PlatformStand then
        pcall(function() hum.PlatformStand = false end)
    end
end

function KillAll:ReturnToSafePosition(myRoot)
    if not self.safePosition or not myRoot then return end
    local currentY = myRoot.Position.Y
    if currentY < (self.safePosition.Y - MATARTODOS_SEGURO_SUELO_UMBRAL) then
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
    return myRoot.Position.Y < (self.safePosition.Y - MATARTODOS_VACIO_PROTECCION)
end

function KillAll:HideBelowMap()
    local myRoot = self:GetRoot(jugador)
    if not myRoot then return end
    local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
    local hideY = baseY - MATARTODOS_OCULTAR_PROFUNDIDAD
    local currentX, currentZ = myRoot.Position.X, myRoot.Position.Z
    pcall(function()
        myRoot.CFrame = CFrame.new(currentX, hideY, currentZ)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    self.hiding = true
    self.hidingUntil = os.clock() + MATARTODOS_OCULTAR_DURACION
end

function KillAll:IsKnife(tool)
    if not (tool and tool:IsA("Tool")) then return false end
    if tool:FindFirstChild("fire") or tool:FindFirstChild("showBeam") then return false end
    return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
end

function KillAll:FindKnife()
    local char = jugador.Character
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if self:IsKnife(child) then return child, true end
        end
    end
    local backpack = jugador:FindFirstChildOfClass("Backpack")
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
    local hum = self:GetHumanoid(jugador)
    if not hum then return tool, equipped end
    pcall(function() hum:EquipTool(tool) end)
    self.equipAt = os.clock() + 0.3
    return tool, true
end

function KillAll:SwingKnife(dt)
    if os.clock() < (self.equipAt or 0) then return end

    self.swingAccumulator = self.swingAccumulator + dt
    if self.swingAccumulator < MATARTODOS_GOLPE_INTERVALO then return end
    self.swingAccumulator = 0

    local tool, equipped = self:FindKnife()
    if not tool then return end

    if not equipped then
        self:EquipKnife()
        return
    end

    pcall(function() tool:Activate() end)
    task.delay(0.06, function()
        pcall(function() if tool.Parent == jugador.Character then tool:Deactivate() end end)
    end)
end

function KillAll:UpdateJitter(dt)
    local now = os.clock()
    if now >= self.jitterNextSwitch then
        self.jitterSide = (math.random() < 0.5) and 1 or -1
        self.jitterNextSwitch = now + MATARTODOS_TEMBLOR_CAMBIO_MIN + math.random() * (MATARTODOS_TEMBLOR_CAMBIO_MAX - MATARTODOS_TEMBLOR_CAMBIO_MIN)
    end
    local targetOffset = self.jitterSide * MATARTODOS_TEMBLOR_AMPLITUD
    self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * MATARTODOS_TEMBLOR_SUAVIZADO_VELOCIDAD, 0, 1)
end

function KillAll:CheckServerValidation(myRoot)
    if self.killActivated then return true end
    if not self.lastSetCFrame then return false end
    local desiredPos = self.lastSetCFrame.Position
    local actualPos = myRoot.Position
    local diff = (actualPos - desiredPos).Magnitude

    if diff <= MATARTODOS_VALIDACION_TOLERANCIA then
        self.validFrames = self.validFrames + 1
        if self.validFrames >= MATARTODOS_VALIDACION_CUADROS then
            self.killActivated = true
            self.swingAccumulator = MATARTODOS_GOLPE_INTERVALO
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
    local targetY = floorY - MATARTODOS_SUBTERRANEO_PROFUNDIDAD
    if myRoot.Position.Y > targetY + MATARTODOS_SUBTERRANEO_TOLERANCIA then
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

    if hDist <= MATARTODOS_DISPARADOR_RADIO or MATARTODOS_INSTANTANEO_MODO then
        if not self.sticking then
            local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
            if dir.Magnitude < 0.05 then
                dir = Vector3.new(0, 0, 1)
            else
                dir = dir.Unit
            end

            local baseY = myPos.Y
            if MATARTODOS_INSTANTANEO_MODO then
                local floorY = self:GetPlatformFloorY(targetRoot)
                if floorY then baseY = floorY - MATARTODOS_ALTURA_DESPLAZAMIENTO end
            end

            local placePos = Vector3.new(targetPos.X + dir.X * MATARTODOS_ACERCAMIENTO_DISTANCIA, baseY, targetPos.Z + dir.Z * MATARTODOS_ACERCAMIENTO_DISTANCIA)
            local lookTarget = Vector3.new(targetPos.X, baseY, targetPos.Z)
            local targetCF = CFrame.lookAt(placePos, lookTarget)

            if MATARTODOS_INSTANTANEO_MODO then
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

            if MATARTODOS_INSTANTANEO_MODO or self:CheckServerValidation(myRoot) then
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
                if MATARTODOS_INSTANTANEO_MODO then
                    self.killActivated = true
                    self.swingAccumulator = MATARTODOS_GOLPE_INTERVALO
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

    local step = MATARTODOS_MOVER_VELOCIDAD * dt
    local travel = math.min(step, math.max(0, hDist - MATARTODOS_DISPARADOR_RADIO))

    local maxJitterByDistance = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
    local jitterFactor = math.clamp((hDist - MATARTODOS_DISPARADOR_RADIO) / 8, 0, 1)
    local desiredJitter = self.jitterCurrent * jitterFactor
    local actualJitter = math.clamp(desiredJitter, -maxJitterByDistance, maxJitterByDistance)

    local baseX = myPos.X + dir.X * travel
    local baseZ = myPos.Z + dir.Z * travel
    local newX = baseX + perp.X * actualJitter
    local newZ = baseZ + perp.Z * actualJitter

    local floorY = self:GetPlatformFloorY(targetRoot)
    local newY
    if floorY then
        newY = floorY - MATARTODOS_SUBTERRANEO_PROFUNDIDAD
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

    local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return false end

    local distHorizontal = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(targetRoot.Position.X, 0, targetRoot.Position.Z)).Magnitude
    if distHorizontal > MATARTODOS_PEGARSE_MAX_DISTANCIA then return false end

    return true
end

function KillAll:StickToTarget(myRoot, targetRoot)
    local targetPos = targetRoot.Position
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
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

    local x = targetPos.X + dir.X * MATARTODOS_ACERCAMIENTO_DISTANCIA
    local z = targetPos.Z + dir.Z * MATARTODOS_ACERCAMIENTO_DISTANCIA

    local inRange = self:IsInKnifeRange(myRoot, targetRoot)
    local y
    if inRange and not self.forceDescent then
        y = myPos.Y
    else
        y = self.targetFloor - MATARTODOS_ALTURA_DESPLAZAMIENTO
        if inRange then
            self.forceDescent = false
        end
    end

    pcall(function()
        myRoot.CFrame = CFrame.new(x, y, z) * CFrame.Angles(math.rad(MATARTODOS_INCLINACION_GRADOS), 0, 0)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CheckEnemyHealth(targetRoot)
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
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

    if (os.clock() - self.lastHealthChangeTime) >= MATARTODOS_VIDA_ESTANCADO_TIEMPO then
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

    local myRoot = self:GetRoot(jugador)
    if not myRoot then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        return
    end

    if MATARTODOS_REQUERIR_CUCHILLO then
        local knife, equipada = self:FindKnife()
        if not knife then
            local humNoKnife = self:GetHumanoid(jugador)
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
        local hum = self:GetHumanoid(jugador)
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
        local justLostTarget = (os.clock() - (self.lastTargetSeenTime or 0)) < MATARTODOS_OBJETIVO_GRACIA_TIEMPO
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
            local hum = self:GetHumanoid(jugador)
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
            self.swingAccumulator = MATARTODOS_GOLPE_INTERVALO
            self.inKnifeRangeNow = true
        elseif not inRange then
            self.inKnifeRangeNow = false
        end
    end

    self:SwingKnife(dt or 0)

    local hum = self:GetHumanoid(jugador)
    if hum and not hum.PlatformStand then
        pcall(function() hum.PlatformStand = true end)
    end

    if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - MATARTODOS_SEGURO_SUELO_UMBRAL) then
        self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
    end

    if not self.sticking and not MATARTODOS_INSTANTANEO_MODO then
        self:ForceUnderground(myRoot, target)
    end

    if self.sticking then
        local lostTarget  = (target ~= self.lastStickTarget)
        local timedOut    = (os.clock() - self.stickingStartTime) > MATARTODOS_PEGARSE_MAX_TIEMPO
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

    local myRoot = self:GetRoot(jugador)
    if myRoot then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { jugador.Character }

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

    self.connections:Add(jugador.CharacterAdded:Connect(function()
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

    local myRoot = self:GetRoot(jugador)
    if myRoot and self.safePosition then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    self.running = false
    self.connections:Cleanup()
    self.connections = ConexionGestor.new()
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

BajaTodosInstancia = KillAll.new()

-- ================= FLY =================
vueloActivado = false
vueloVelocidad = 55
vueloConexion = nil
vueloGuardadoColision = {}
vueloEntrada = { f = false, b = false, l = false, r = false, u = false, d = false }
vueloBotones = {}
bajoBotones = {}

VUELO_ACENTO = Color3.fromRGB(120, 40, 255)
BAJO_ACENTO = Color3.fromRGB(40, 120, 160)
VUELO_BOTON = 46
VUELO_ZONA = 8

vueloTactilGui = Instance.new("ScreenGui")
vueloTactilGui.Name = "NubsFlyControls"
vueloTactilGui.ResetOnSpawn = false
vueloTactilGui.DisplayOrder = 998
vueloTactilGui.Parent = jugador:WaitForChild("PlayerGui")

function reiniciarBotones(registro)
    for _, reset in ipairs(registro) do pcall(reset) end
end

function crearVueloPanel(ancho, alto, posicion, accent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(ancho, alto)
    frame.Position = posicion
    frame.BackgroundColor3 = Color3.fromRGB(17, 0, 60)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = vueloTactilGui
    local c = Instance.new("UICorner", frame)
    c.CornerRadius = UDim.new(0, 16)
    local s = Instance.new("UIStroke", frame)
    s.Color = accent
    s.Thickness = 1.5
    s.Transparency = 0.2
    crearArrastrable(frame, frame)

    local centro = Instance.new("Frame")
    centro.Name = "Centro"
    centro.Size = UDim2.fromOffset(26, 26)
    centro.AnchorPoint = Vector2.new(0.5, 0.5)
    centro.Position = UDim2.fromScale(0.5, 0.5)
    centro.BackgroundColor3 = accent
    centro.BackgroundTransparency = 0.55
    centro.BorderSizePixel = 0
    centro.ZIndex = 0
    centro.Parent = frame
    local cc = Instance.new("UICorner", centro)
    cc.CornerRadius = UDim.new(1, 0)

    return frame
end

function crearMantenerBoton(parent, simbolo, anchor, posicion, accent, registro, alPresionar, alSoltar)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(VUELO_BOTON, VUELO_BOTON)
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
    local c = Instance.new("UICorner", b)
    c.CornerRadius = UDim.new(0, 12)
    local borde = Instance.new("UIStroke", b)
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

vueloMoverMarco = crearVueloPanel(150, 150, UDim2.new(0, 16, 0.5, -75), VUELO_ACENTO)
crearMantenerBoton(vueloMoverMarco, "▲", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, VUELO_ZONA), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.f = true end, function() vueloEntrada.f = false end)
crearMantenerBoton(vueloMoverMarco, "◀", Vector2.new(0, 0.5), UDim2.new(0, VUELO_ZONA, 0.5, 0), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.l = true end, function() vueloEntrada.l = false end)
crearMantenerBoton(vueloMoverMarco, "▶", Vector2.new(1, 0.5), UDim2.new(1, -VUELO_ZONA, 0.5, 0), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.r = true end, function() vueloEntrada.r = false end)
crearMantenerBoton(vueloMoverMarco, "▼", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -VUELO_ZONA), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.b = true end, function() vueloEntrada.b = false end)

vueloVerticalMarco = crearVueloPanel(62, 150, UDim2.new(0, 174, 0.5, -75), VUELO_ACENTO)
crearMantenerBoton(vueloVerticalMarco, "⬆", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, VUELO_ZONA), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.u = true end, function() vueloEntrada.u = false end)
crearMantenerBoton(vueloVerticalMarco, "⬇", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -VUELO_ZONA), VUELO_ACENTO, vueloBotones,
    function() vueloEntrada.d = true end, function() vueloEntrada.d = false end)

bajoMarco = crearVueloPanel(62, 150, UDim2.new(0, 244, 0.5, -75), BAJO_ACENTO)
crearMantenerBoton(bajoMarco, "⬆", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, VUELO_ZONA), BAJO_ACENTO, bajoBotones,
    function() bajoEntradaArriba = true end, function() bajoEntradaArriba = false end)
crearMantenerBoton(bajoMarco, "⬇", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -VUELO_ZONA), BAJO_ACENTO, bajoBotones,
    function() bajoEntradaAbajo = true end, function() bajoEntradaAbajo = false end)

function vueloAjustarColisiones(state)
    local char = jugador.Character
    if not char then return end
    if state then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if vueloGuardadoColision[p] == nil then vueloGuardadoColision[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    else
        for p, v in pairs(vueloGuardadoColision) do
            if p.Parent then pcall(function() p.CanCollide = v end) end
        end
        table.clear(vueloGuardadoColision)
    end
end

jugador.CharacterAdded:Connect(function()
    table.clear(vueloGuardadoColision)
end)

function vueloDetener()
    if not vueloActivado then return end
    vueloActivado = false
    if vueloConexion then vueloConexion:Disconnect(); vueloConexion = nil end
    for k in pairs(vueloEntrada) do vueloEntrada[k] = false end
    reiniciarBotones(vueloBotones)
    vueloAjustarColisiones(false)
    if vueloMoverMarco then vueloMoverMarco.Visible = false end
    if vueloVerticalMarco then vueloVerticalMarco.Visible = false end
    local hum = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.PlatformStand = false end) end
end

function vueloIniciar()
    if vueloActivado then return end
    local char = jugador.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    vueloActivado = true
    for k in pairs(vueloEntrada) do vueloEntrada[k] = false end
    reiniciarBotones(vueloBotones)
    vueloAjustarColisiones(true)
    pcall(function() hum.PlatformStand = true end)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    vueloMoverMarco.Visible = true
    vueloVerticalMarco.Visible = true

    vueloConexion = RunService.RenderStepped:Connect(function(dt)
        if not vueloActivado then return end
        local c = jugador.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if not r or not h or h.Health <= 0 then vueloDetener() return end

        local cam = workspace.CurrentCamera
        local move = Vector3.zero

        if vueloEntrada.f or UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if vueloEntrada.b or UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if vueloEntrada.r or UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if vueloEntrada.l or UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end

        if not (vueloEntrada.f or vueloEntrada.b or vueloEntrada.l or vueloEntrada.r) then
            local stick = h.MoveDirection
            if stick.Magnitude > 0.05 then
                move += Vector3.new(stick.X, 0, stick.Z)
            end
        end

        if vueloEntrada.u or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if vueloEntrada.d or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

        if move.Magnitude > 0.05 then
            local mult = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and 2 or 1
            r.CFrame = r.CFrame + move.Unit * vueloVelocidad * mult * dt
        end

        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        if not h.PlatformStand then h.PlatformStand = true end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
end

jugador.CharacterAdded:Connect(function()
    if vueloActivado then
        task.spawn(function()
            task.wait(0.6)
            if vueloActivado then vueloIniciar() end
        end)
    end
end)

-- ================= SPEED (solo CFrame) =================
velocidadOriginalCaminar = setmetatable({}, { __mode = "k" })

function velocidadRestaurar(char)
    char = char or jugador.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local original = velocidadOriginalCaminar[char]
    if hum then pcall(function() hum.WalkSpeed = original or 16 end) end
    velocidadOriginalCaminar[char] = nil
end

RunService.Heartbeat:Connect(function(dt)
    if not velocidadActivado then return end

    local char = jugador.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end
    if vueloActivado or bajoActivado or hum.PlatformStand then return end

    if velocidadOriginalCaminar[char] == nil then velocidadOriginalCaminar[char] = hum.WalkSpeed end
    if hum.WalkSpeed ~= velocidadOriginalCaminar[char] then
        hum.WalkSpeed = velocidadOriginalCaminar[char]
    end

    local objetivo = velocidadValor
    if velocidadVariacion then
        velocidadVarTemporizador = velocidadVarTemporizador + dt
        if velocidadVarTemporizador >= 0.9 then
            velocidadVarTemporizador = 0
            velocidadVarActual = (math.random() * 2 - 1) * 1.5
        end
        objetivo = math.max(16, velocidadValor + velocidadVarActual)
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

jugador.CharacterAdded:Connect(function(char)
    velocidadOriginalCaminar[char] = nil
    velocidadVarActual = 0
    velocidadVarTemporizador = 0
end)

-- ================= UNDER MAP =================
bajoGuardadoColision = {}

function bajoAjustarColisiones(state)
    local char = jugador.Character
    if not char then return end
    if state then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if bajoGuardadoColision[p] == nil then bajoGuardadoColision[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    else
        for p, v in pairs(bajoGuardadoColision) do
            if p.Parent then pcall(function() p.CanCollide = v end) end
        end
        table.clear(bajoGuardadoColision)
    end
end

function bajoDetener()
    if not bajoActivado then return end
    bajoActivado = false
    bajoEntradaArriba = false
    bajoEntradaAbajo = false
    reiniciarBotones(bajoBotones)
    if bajoConexion then bajoConexion:Disconnect(); bajoConexion = nil end
    bajoAjustarColisiones(false)
    if bajoMarco then bajoMarco.Visible = false end
    bajoSueloY = nil
    local char = jugador.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.PlatformStand = false end) end
end

function bajoIniciar()
    if bajoActivado then return end
    local char = jugador.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    local res = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, -600, 0), params)
    bajoSueloY = res and res.Position.Y or (hrp.Position.Y - 6)

    bajoActivado = true
    bajoEntradaArriba = false
    bajoEntradaAbajo = false
    reiniciarBotones(bajoBotones)
    bajoAjustarColisiones(true)
    pcall(function() hum.PlatformStand = true end)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    if bajoMarco then bajoMarco.Visible = true end

    bajoConexion = RunService.Heartbeat:Connect(function(dt)
        if not bajoActivado then return end
        local c = jugador.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if not r or not h or h.Health <= 0 then bajoDetener() return end
        if not bajoSueloY then return end

        local paso = 0
        if bajoEntradaArriba then paso = paso - 35 * dt end
        if bajoEntradaAbajo then paso = paso + 35 * dt end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then paso = paso - 35 * dt end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then paso = paso + 35 * dt end
        if paso ~= 0 then
            bajoProfundidad = math.clamp(bajoProfundidad + paso, 2, 500)
        end

        local mover = h.MoveDirection
        local dx, dz = 0, 0
        if mover.Magnitude > 0.1 then
            dx = mover.X * bajoVelocidad * dt
            dz = mover.Z * bajoVelocidad * dt
        end

        local yObjetivo = bajoSueloY - bajoProfundidad
        pcall(function()
            r.CFrame = CFrame.new(r.Position.X + dx, yObjetivo, r.Position.Z + dz)
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
        end)
        if not h.PlatformStand then h.PlatformStand = true end
    end)
end

jugador.CharacterAdded:Connect(function()
    if bajoActivado then
        task.spawn(function()
            task.wait(0.8)
            if bajoActivado then
                local estaba = bajoActivado
                bajoActivado = false
                bajoIniciar()
                if not estaba then bajoDetener() end
            end
        end)
    end
end)

-- ================= ESTRUCTURAS =================
estructuraAutoActivado = false
estructuraManualActivado = false
estructuraRadio = 150
estructuraIncluirSuelos = false
estructuraIncluirTransparente = false
estructuraTactilAbajo = false
estructuraUltimoToque = 0
quitadasEstructuras = {}

quitadasCarpeta = Instance.new("Folder")
quitadasCarpeta.Name = "NubsRemovedStructures"
quitadasCarpeta.Parent = game:GetService("ReplicatedStorage")

function esEstructuraParte(part, myPos)
    if not part or not part:IsA("BasePart") then return false end
    if part:IsA("Terrain") then return false end
    if not part.Anchored then return false end
    if not part.CanCollide then return false end
    if part.Transparency >= 0.9 and not estructuraIncluirTransparente then return false end
    if part.Name == "HumanoidRootPart" then return false end
    if part:FindFirstChildWhichIsA("Humanoid") then return false end
    if part:FindFirstAncestor("PadZones") then return false end
    if part:FindFirstAncestor("SpawnablesClient") then return false end

    local myChar = jugador.Character
    if myChar and part:IsDescendantOf(myChar) then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then return false end
    end

    if part.Size.X * part.Size.Y * part.Size.Z < 0.4 then return false end

    if not estructuraIncluirSuelos then
        if part.Size.Y <= 2.5 and (part.Size.X * part.Size.Z) >= 300 then return false end
    end

    if myPos then
        if (part.Position - myPos).Magnitude > estructuraRadio then return false end
    end

    return true
end

function esParteEliminable(part)
    if not part or not part:IsA("BasePart") then return false end
    if part:IsA("Terrain") then return false end
    if part.Name == "HumanoidRootPart" then return false end
    if part:FindFirstChildWhichIsA("Humanoid") then return false end
    local myChar = jugador.Character
    if myChar and part:IsDescendantOf(myChar) then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c and part:IsDescendantOf(c) then return false end
    end
    if part:FindFirstAncestor("SpawnablesClient") then return false end
    if part.Size.X * part.Size.Y * part.Size.Z < 0.01 then return false end
    return true
end

esManualObjetivo = esParteEliminable

function quitarEstructura(part)
    local originalParent = part.Parent
    if not originalParent then return end
    quitadasEstructuras[part] = originalParent
    pcall(function() part.Parent = quitadasCarpeta end)
end

function destruirEstructurasAlrededor()
    local char = jugador.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return 0 end
    local myPos = hrp.Position
    local count = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        if esEstructuraParte(d, myPos) then
            quitarEstructura(d)
            count = count + 1
        end
    end
    return count
end

function restaurarEstructuras()
    for part, parent in pairs(quitadasEstructuras) do
        if part.Parent == quitadasCarpeta then
            pcall(function() part.Parent = parent end)
        end
    end
    table.clear(quitadasEstructuras)
end

function parteBajoElDedo(x, y)
    local ok, ray = pcall(function() return camara:ViewportPointToRay(x, y) end)
    if not ok or not ray then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { jugador.Character, quitadasCarpeta }
    params.IgnoreWater = true
    local resultado = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
    if resultado and resultado.Instance then return resultado.Instance end
    return nil
end

function destruirBajoElDedo(x, y)
    if not estructuraManualActivado then return end
    local part = parteBajoElDedo(x, y)
    if not part then return end
    if not esManualObjetivo(part) then return end
    quitarEstructura(part)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not estructuraManualActivado then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        estructuraTactilAbajo = true
        destruirBajoElDedo(input.Position.X, input.Position.Y)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not estructuraManualActivado or not estructuraTactilAbajo then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        local now = os.clock()
        if now - estructuraUltimoToque < 0.06 then return end
        estructuraUltimoToque = now
        destruirBajoElDedo(input.Position.X, input.Position.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        estructuraTactilAbajo = false
    end
end)

task.spawn(function()
    while task.wait(0.6) do
        if not estructuraAutoActivado then continue end
        if not jugador.Character then continue end
        pcall(destruirEstructurasAlrededor)
    end
end)

-- ================= MARTILLO DELETE (doble toque) =================
martilloHerramienta = nil
martilloPendiente = nil
martilloPendienteTiempo = 0
martilloResalte = nil
martilloUltimoAviso = 0
toqueInicio = nil
toqueInicioTiempo = 0

function martilloLimpiarMarca()
    if martilloResalte then
        pcall(function() martilloResalte:Destroy() end)
        martilloResalte = nil
    end
    martilloPendiente = nil
end

function martilloMarcar(part)
    martilloLimpiarMarca()
    martilloPendiente = part
    martilloPendienteTiempo = os.clock()
    local h = Instance.new("Highlight")
    h.Name = "NubsDeleteMark"
    h.FillColor = Color3.fromRGB(0, 255, 130)
    h.FillTransparency = 0.65
    h.OutlineColor = Color3.fromRGB(0, 255, 130)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = part
    h.Parent = ESPCarpeta
    martilloResalte = h
end

function martilloBorrar(part)
    if not part or not part:IsA("BasePart") then return false end
    if not esManualObjetivo(part) then return false end
    quitarEstructura(part)
    return true
end

function martilloBuscar(x, y)
    local ok, ray = pcall(function() return camara:ViewportPointToRay(x, y) end)
    if not ok or not ray then return nil end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = { jugador.Character, quitadasCarpeta }

    local origen = ray.Origin
    local direccion = ray.Direction

    for _ = 1, 5 do
        local resultado = workspace:Raycast(origen, direccion * 1200, params)
        if not resultado then return nil end
        local inst = resultado.Instance
        if esManualObjetivo(inst) then return inst end
        params.FilterDescendantsInstances = { jugador.Character, quitadasCarpeta, inst }
        origen = resultado.Position + direccion.Unit * 0.15
    end

    return nil
end

function martilloTocar(x, y)
    local char = jugador.Character
    if not char or not char:FindFirstChild("delete") then return end

    local parte = martilloBuscar(x, y)
    if not parte then
        local ahora = os.clock()
        if ahora - martilloUltimoAviso > 1.5 then
            martilloUltimoAviso = ahora
            notificar(HUB_NAME, "Ahí no hay nada que borrar.")
        end
        return
    end

    if martilloPendiente == parte and (os.clock() - martilloPendienteTiempo) <= 3 then
        martilloBorrar(parte)
        martilloLimpiarMarca()
    else
        martilloMarcar(parte)
    end
end

function martilloConstruir()
    local tool = Instance.new("Tool")
    tool.Name = "delete"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    tool.ToolTip = "Toca dos veces una pared para borrarla"

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.4, 0.4, 2.2)
    handle.Color = Color3.fromRGB(120, 120, 130)
    handle.Material = Enum.Material.Metal
    handle.CanCollide = false
    handle.CanTouch = false
    handle.CanQuery = false
    handle.Massless = true
    handle.Parent = tool

    local head = Instance.new("Part")
    head.Name = "Cabeza"
    head.Size = Vector3.new(1.1, 0.7, 0.65)
    head.Color = Color3.fromRGB(65, 65, 75)
    head.Material = Enum.Material.DiamondPlate
    head.CanCollide = false
    head.CanTouch = false
    head.CanQuery = false
    head.Massless = true
    head.CFrame = handle.CFrame * CFrame.new(0, 0, -1.05)
    head.Parent = tool

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = head
    weld.Parent = head

    tool.GripPos = Vector3.new(0, 0, -0.35)

    return tool
end

function darMartillo()
    local char = jugador.Character
    if char and char:FindFirstChild("delete") then return true end
    local bp = jugador:FindFirstChildOfClass("Backpack")
    if bp and bp:FindFirstChild("delete") then return true end
    if not bp then return false end
    local tool = martilloConstruir()
    tool.Parent = bp
    martilloHerramienta = tool
    return true
end

function quitarMartillo()
    martilloLimpiarMarca()
    local char = jugador.Character
    if char then
        local t = char:FindFirstChild("delete")
        if t then pcall(function() t:Destroy() end) end
    end
    local bp = jugador:FindFirstChildOfClass("Backpack")
    if bp then
        local t = bp:FindFirstChild("delete")
        if t then pcall(function() t:Destroy() end) end
    end
    martilloHerramienta = nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then return end
    toqueInicio = input.Position
    toqueInicioTiempo = os.clock()
end)

UserInputService.InputEnded:Connect(function(input)
    if not (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then return end
    if not toqueInicio then return end
    local duracion = os.clock() - toqueInicioTiempo
    local movido = (input.Position - toqueInicio).Magnitude
    toqueInicio = nil
    if duracion > 0.4 or movido > 18 then return end
    martilloTocar(input.Position.X, input.Position.Y)
end)

jugador.CharacterAdded:Connect(function()
    martilloLimpiarMarca()
end)

Pestanas.Inicio:Section({ Title = "Personalización", Icon = ICONO.palette })

UiElementos.TogRainbow = Pestanas.Inicio:Toggle({
    Title = "Título Arcoíris",
    Desc = "El nombre del hub cambia de color constantemente.",
    Value = true,
    Callback = function(v) arcoirisActivado = v end
})

Pestanas.Inicio:Section({ Title = "Perfil del Jugador", Icon = ICONO.user })

ejecutorNombre = "Desconocido"
pcall(function() ejecutorNombre = identifyexecutor and identifyexecutor() or "Desconocido" end)

Pestanas.Inicio:Paragraph({
    Title = "Usuario: " .. jugador.DisplayName,
    Desc = "Usuario: @" .. jugador.Name .. "\nID: " .. jugador.UserId .. "\nEdad de la cuenta: " .. jugador.AccountAge .. " días",
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. jugador.UserId .. "&w=420&h=420",
    ImageSize = 48
})

Pestanas.Inicio:Paragraph({ Title = "Sistema", Desc = "Ejecutor actual: " .. ejecutorNombre })

Pestanas.Inicio:Section({ Title = "Información del Servidor", Icon = ICONO.server })

juegoNombreTexto = "Desconocido"
pcall(function() juegoNombreTexto = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

Pestanas.Inicio:Paragraph({
    Title = "Juego Actual",
    Desc = juegoNombreTexto .. "\nPlace ID: " .. game.PlaceId,
    Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150",
    ImageSize = 48
})

task.wait()

task.wait()
Pestanas.Aim:Section({ Title = "Auto Shoot", Icon = ICONO.target })

UiElementos.TogAutoShoot = Pestanas.Aim:Toggle({
    Title = "Auto Shoot (Normal - Cabeza/Torso)",
    Desc = "Dispara automáticamente al torso o cabeza sin fallar.",
    Callback = function(Value)
        autoDisparoActivado = Value
        if not Value and not autoDisparoAgresivoActivado then getgenv().NubsTargetPart = nil end
    end
})

UiElementos.TogAutoShootAgr = Pestanas.Aim:Toggle({
    Title = "Auto Shoot (Agresivo - Hitbox Completa)",
    Desc = "Dispara a cualquier píxel visible del cuerpo del enemigo.",
    Callback = function(Value)
        autoDisparoAgresivoActivado = Value
        if not Value and not autoDisparoActivado then getgenv().NubsTargetPart = nil end
    end
})

UiElementos.DropAutoShootPart = Pestanas.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) autoDisparoObjetivoParte = Value end
})

equiparArmaActivado = false

UiElementos.TogEquipGun = Pestanas.Aim:Toggle({
    Title = "Equipar pistola",
    Desc = "Equipa rápidamente la pistola.",
    Value = false,
    Callback = function(Value)
        equiparArmaActivado = Value
    end
})

task.spawn(function()
    local gunRayParams = RaycastParams.new()
    gunRayParams.FilterType = Enum.RaycastFilterType.Exclude

    while task.wait(0.1) do
        if not equiparArmaActivado then continue end
        if not EsEnPartidaEstricto() then continue end

        local char = jugador.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        if hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not hrp then continue end
        local originPos = head and head.Position or hrp.Position

        local hayEnemigoVisible = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= jugador and esEnemigoValido(p) then
                local pChar = p.Character
                if pChar then
                    local targetPart = pChar:FindFirstChild("Head")
                        or pChar:FindFirstChild("UpperTorso")
                        or pChar:FindFirstChild("Torso")
                        or pChar:FindFirstChild("HumanoidRootPart")
                    if targetPart and targetPart:IsA("BasePart") then
                        gunRayParams.FilterDescendantsInstances = { char, pChar }
                        local result = workspace:Raycast(originPos, targetPart.Position - originPos, gunRayParams)
                        if not result and EsEnPartidaEstricto() then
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

        char = jugador.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        pistola = obtenerPistola()
        if not pistola then continue end

        if pistola.Parent ~= char then
            pcall(function() hum:EquipTool(pistola) end)
        end

        task.wait(0.35)

        char = jugador.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum then
            pcall(function() hum:UnequipTools() end)
        end

        task.wait(1.9)
    end
end)

Pestanas.Aim:Space()
Pestanas.Aim:Divider()
Pestanas.Aim:Space()

Pestanas.Aim:Section({ Title = "Silent Aim + Fov", Icon = ICONO.radar })

UiElementos.TogSilentAimManual = Pestanas.Aim:Toggle({
    Title = "Silent Aim",
    Desc = "Redirige las balas al enemigo.",
    Callback = function(Value)
        silenciosoPunteriaManualActivado = Value
        if not Value and not autoDisparoActivado and not autoDisparoAgresivoActivado then getgenv().NubsTargetPart = nil end
    end
})

UiElementos.DropSilentAimPart = Pestanas.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) silenciosoPunteriaObjetivoParte = Value end
})

UiElementos.TogSilentAimFOV = Pestanas.Aim:Toggle({
    Title = "Silent Aim (Con FOV)",
    Desc = "Igual que el Silent Aim, pero solo afecta a los enemigos dentro del círculo.",
    Callback = function(Value)
        silenciosoPunteriaFOVActivado = Value
        if not Value and not silenciosoPunteriaManualActivado and not autoDisparoActivado and not autoDisparoAgresivoActivado then getgenv().NubsTargetPart = nil end
    end
})

UiElementos.TogShowFOV = Pestanas.Aim:Toggle({
    Title = "Mostrar Círculo FOV",
    Desc = "Dibuja un círculo en pantalla.",
    Callback = function(Value) FOVVisiblePreferencia = Value end
})

UiElementos.SliFOVSize = Pestanas.Aim:Slider({
    Title = "Tamaño del FOV",
    Step = 1,
    Value = { Min = 10, Max = 800, Default = 120 },
    Callback = function(v) FOVRadio = v end
})

getgenv().NubsTargetPart = nil

viejoNamecall = nil
if hookmetamethod and getnamecallmethod and checkcaller then
    viejoNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and getgenv().NubsTargetPart then
            if method == "Raycast" and self == workspace then
                local target = getgenv().NubsTargetPart
                if target and target.Parent then
                    local origin, direction, p3 = ...
                    if typeof(direction) == "Vector3" and direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (origin - cameraOrigin).Magnitude >= 1 then
                            local newDir = (target.Position - origin).Unit * 5000
                            return viejoNamecall(self, origin, newDir, p3)
                        end
                    end
                else
                    getgenv().NubsTargetPart = nil
                end
            elseif self == workspace and typeof(method) == "string" and method:sub(1, 13) == "FindPartOnRay" then
                local target = getgenv().NubsTargetPart
                if target and target.Parent then
                    local ray, p2, p3, p4 = ...
                    if typeof(ray) == "Ray" and ray.Direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (ray.Origin - cameraOrigin).Magnitude >= 1 then
                            local newRay = Ray.new(ray.Origin, (target.Position - ray.Origin).Unit * 5000)
                            return viejoNamecall(self, newRay, p2, p3, p4)
                        end
                    end
                else
                    getgenv().NubsTargetPart = nil
                end
            end
        end
        return viejoNamecall(self, ...)
    end)
else
    warn("Hook de raycast no disponible en este entorno.")
end

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (autoDisparoActivado or autoDisparoAgresivoActivado) and not estaEnLobby() then
            local char = jugador.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local arma = char:FindFirstChildOfClass("Tool")
            if not arma or not arma:FindFirstChild("Handle") then
                getgenv().NubsTargetPart = nil
                continue
            end
            if esCuchillo(arma) or arma.Name == "delete" then
                getgenv().NubsTargetPart = nil
                continue
            end
            local closestTargetPart = nil
            local shortestDistance = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= jugador and esEnemigo(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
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
                        if autoDisparoAgresivoActivado then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        elseif autoDisparoObjetivoParte == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head and head:IsA("BasePart") then ProcesarParte(head) end
                        elseif autoDisparoObjetivoParte == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then ProcesarParte(part) end
                            end
                        elseif autoDisparoObjetivoParte == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().NubsTargetPart = closestTargetPart
                pcall(function()
                    arma:Activate()
                    task.delay(0.05, function()
                        if arma.Parent == char then arma:Deactivate() end
                    end)
                end)
                task.wait(0.2)
            else
                getgenv().NubsTargetPart = nil
            end
        end
    end
end)

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (silenciosoPunteriaManualActivado or silenciosoPunteriaFOVActivado) and not estaEnLobby() then
            local char = jugador.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local closestTargetPart = nil
            local shortestDistToCenter = math.huge
            local shortestDistanceFisica = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= jugador and esEnemigo(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        local partesAEscanear = {}
                        if silenciosoPunteriaObjetivoParte == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head then table.insert(partesAEscanear, head) end
                        elseif silenciosoPunteriaObjetivoParte == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then table.insert(partesAEscanear, part) end
                            end
                        elseif silenciosoPunteriaObjetivoParte == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then table.insert(partesAEscanear, part) end
                            end
                        end
                        params.FilterDescendantsInstances = { char, p.Character }
                        for _, part in ipairs(partesAEscanear) do
                            local distFisica = (part.Position - myPos).Magnitude
                            local pos2D, onScreen = camara:WorldToViewportPoint(part.Position)
                            local distToCenter = (Vector2.new(pos2D.X, pos2D.Y) - Vector2.new(camara.ViewportSize.X / 2, camara.ViewportSize.Y / 2)).Magnitude
                            local pasaFiltro = false
                            if silenciosoPunteriaFOVActivado then
                                if onScreen and distToCenter <= FOVRadio and distToCenter < shortestDistToCenter then pasaFiltro = true end
                            elseif silenciosoPunteriaManualActivado then
                                if distFisica < shortestDistanceFisica then pasaFiltro = true end
                            end
                            if pasaFiltro then
                                local raycastResult = workspace:Raycast(headPos, part.Position - headPos, params)
                                if not raycastResult then
                                    if silenciosoPunteriaFOVActivado then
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
                getgenv().NubsTargetPart = closestTargetPart
            else
                if not autoDisparoActivado and not autoDisparoAgresivoActivado then
                    getgenv().NubsTargetPart = nil
                end
            end
        end
    end
end)

-- ================= UI FLY =================
task.wait()
Pestanas.Fly:Section({ Title = "Vuelo", Icon = ICONO.rocket })

UiElementos.TogFly = Pestanas.Fly:Toggle({
    Title = "Activar Fly",
    Desc = "Te permite volar libremente. El fly ya atraviesa paredes por su cuenta.",
    Value = false,
    Callback = function(v)
        if v then vueloIniciar() else vueloDetener() end
    end
})

Pestanas.Fly:Keybind({
    Title = "Tecla Fly",
    Desc = "Tecla para activar/desactivar el Fly",
    Value = Atajos.ToggleFly,
    Callback = function(k) Atajos.ToggleFly = k end
})

Pestanas.Fly:Slider({
    Title = "Velocidad de vuelo",
    Desc = "Qué tan rápido te mueves",
    Step = 1,
    Value = { Min = 10, Max = 300, Default = 55 },
    Callback = function(v) vueloVelocidad = v end
})

Pestanas.Fly:Space()
Pestanas.Fly:Paragraph({ Title = "Controles", Desc = "Panel izquierdo: adelante / atrás / lados\nPanel derecho: subir / bajar\nLos botones se iluminan al mantenerlos\nTambién sirve WASD + Espacio/Shift con teclado\nAlt = x2 de velocidad\nArrastra desde el centro del panel para moverlo" })

Pestanas.Fly:Paragraph({ Title = "Sobre el Noclip", Desc = "Se quitó del menú. El fly ya desactiva las colisiones mientras vuela y las devuelve al aterrizar, así que no hace falta aparte." })

-- ================= UI SPEED =================
task.wait()
Pestanas.Speed:Section({ Title = "Speed", Icon = ICONO.walking })

UiElementos.TogSpeed = Pestanas.Speed:Toggle({
    Title = "Activar Speed",
    Desc = "Modo CFrame: pasitos extra sin tocar tu WalkSpeed.",
    Value = false,
    Callback = function(v)
        velocidadActivado = v
        if not v then velocidadRestaurar() end
    end
})

Pestanas.Speed:Slider({
    Title = "Velocidad",
    Desc = "22-30 es lo recomendado",
    Step = 1,
    Value = { Min = 16, Max = 60, Default = 26 },
    Callback = function(v) velocidadValor = v end
})

Pestanas.Speed:Toggle({
    Title = "Variación aleatoria",
    Desc = "La velocidad oscila ±1.5 para que no sea un número fijo.",
    Value = true,
    Callback = function(v)
        velocidadVariacion = v
        velocidadVarActual = 0
    end
})

Pestanas.Speed:Button({
    Title = "Restaurar velocidad",
    Desc = "Devuelve la velocidad original.",
    Icon = ICONO.refresh_circle,
    Variant = "Danger",
    Callback = function()
        velocidadRestaurar()
        notificar(HUB_NAME, "Velocidad restaurada.")
    end
})

Pestanas.Speed:Space()
Pestanas.Speed:Paragraph({ Title = "Nota", Desc = "Solo queda el modo CFrame, que es el que no te baneó. Si el juego te corrige, baja a 22." })

-- ================= UI UNDER MAP =================
task.wait()
Pestanas.Under:Section({ Title = "Under Map", Icon = ICONO.layers_minimalistic })

UiElementos.TogUnder = Pestanas.Under:Toggle({
    Title = "Activar Under Map",
    Desc = "Te deja flotando debajo del mapa. Con los botones ⬆/⬇ subes y bajas.",
    Value = false,
    Callback = function(v)
        if v then bajoIniciar() else bajoDetener() end
    end
})

Pestanas.Under:Slider({
    Title = "Profundidad",
    Desc = "Studs por debajo del suelo",
    Step = 5,
    Value = { Min = 2, Max = 500, Default = 45 },
    Callback = function(v) bajoProfundidad = v end
})

Pestanas.Under:Slider({
    Title = "Velocidad de movimiento",
    Step = 2,
    Value = { Min = 5, Max = 200, Default = 40 },
    Callback = function(v) bajoVelocidad = v end
})

Pestanas.Under:Button({
    Title = "Bajar 10 studs",
    Icon = ICONO.arrow_down,
    Variant = "Secondary",
    Callback = function()
        bajoProfundidad = math.clamp(bajoProfundidad + 10, 2, 500)
    end
})

Pestanas.Under:Button({
    Title = "Subir 10 studs",
    Icon = ICONO.arrow_up,
    Variant = "Secondary",
    Callback = function()
        bajoProfundidad = math.clamp(bajoProfundidad - 10, 2, 500)
    end
})

Pestanas.Under:Button({
    Title = "Desactivar y volver",
    Icon = ICONO.refresh_circle,
    Variant = "Danger",
    Callback = function()
        bajoDetener()
        notificar(HUB_NAME, "Under Map desactivado.")
    end
})

Pestanas.Under:Space()
Pestanas.Under:Paragraph({ Title = "Cómo funciona", Desc = "Al activarlo te coloca bajo el mapa a la profundidad elegida.\nPanel azul de la izquierda: ⬆ subir / ⬇ bajar.\nTambién sirve Espacio (subir) y Shift (bajar).\nTe mueves con WASD.\nSi mueres se recoloca solo." })

-- ================= UI ESTRUCTURAS =================
task.wait()
Pestanas.Estructuras:Section({ Title = "Martillo delete", Icon = ICONO.hammer })

Pestanas.Estructuras:Button({
    Title = "Dar martillo delete",
    Desc = "Aparece en tu mochila. Toca una pared, se marca en verde, y con un segundo toque se borra.",
    Icon = ICONO.hammer,
    Variant = "Primary",
    Callback = function()
        if darMartillo() then
            notificar(HUB_NAME, "Martillo añadido a la mochila.")
        else
            notificar(HUB_NAME, "No se encontró la mochila. Reaparece e intenta de nuevo.")
        end
    end
})

Pestanas.Estructuras:Button({
    Title = "Quitar martillo delete",
    Desc = "Lo borra de la mochila.",
    Icon = ICONO.trash_bin_trash,
    Variant = "Danger",
    Callback = function()
        quitarMartillo()
        notificar(HUB_NAME, "Martillo quitado.")
    end
})

Pestanas.Estructuras:Paragraph({ Title = "Cómo se usa", Desc = "1. Pulsa Dar martillo delete.\n2. Equípalо desde la mochila.\n3. Toca la pared (se pone verde).\n4. Toca otra vez la misma y desaparece.\nSolo toques cortos, arrastrar la cámara ya no borra nada." })

Pestanas.Estructuras:Section({ Title = "Modo manual (tocar sin ítem)", Icon = ICONO.cursor })

Pestanas.Estructuras:Toggle({
    Title = "Destruir tocando",
    Desc = "Alternativa sin martillo: activa y toca la pantalla.",
    Value = false,
    Callback = function(v) estructuraManualActivado = v end
})

Pestanas.Estructuras:Section({ Title = "Automático (por radio)", Icon = ICONO.radar })

Pestanas.Estructuras:Button({
    Title = "Destruir alrededor",
    Desc = "Borra todo lo que esté en el radio, de una vez.",
    Icon = ICONO.hammer,
    Variant = "Primary",
    Callback = function()
        local n = destruirEstructurasAlrededor()
        notificar(HUB_NAME, "Estructuras eliminadas: " .. tostring(n))
    end
})

Pestanas.Estructuras:Toggle({
    Title = "Auto destruir cerca",
    Desc = "Va borrando estructuras constantemente mientras te mueves.",
    Value = false,
    Callback = function(v) estructuraAutoActivado = v end
})

Pestanas.Estructuras:Slider({
    Title = "Radio de destrucción",
    Step = 10,
    Value = { Min = 30, Max = 600, Default = 150 },
    Callback = function(v) estructuraRadio = v end
})

Pestanas.Estructuras:Toggle({
    Title = "Incluir suelos",
    Desc = "También borra el piso (ojo, puedes caer).",
    Value = false,
    Callback = function(v) estructuraIncluirSuelos = v end
})

Pestanas.Estructuras:Toggle({
    Title = "Incluir objetos invisibles",
    Desc = "Borra paredes invisibles o con transparencia.",
    Value = false,
    Callback = function(v) estructuraIncluirTransparente = v end
})

Pestanas.Estructuras:Space()
Pestanas.Estructuras:Button({
    Title = "Restaurar estructuras",
    Desc = "Devuelve todo lo que eliminaste.",
    Icon = ICONO.refresh_circle,
    Variant = "Danger",
    Callback = function()
        restaurarEstructuras()
        notificar(HUB_NAME, "Estructuras restauradas.")
    end
})

-- ================= UI KILL ALL =================
task.wait()
Pestanas.KillAll:Section({ Title = "Kill All", Icon = ICONO.danger_triangle })

UiElementos.TogKillAll = Pestanas.KillAll:Toggle({
    Title = "Kill All",
    Desc = "Fase beta",
    Value = false,
    Callback = function(Value)
        BajaTodosActivado = Value
        if Value then
            BajaTodosInstancia:Start()
        else
            BajaTodosInstancia:Stop()
        end
    end
})

Pestanas.KillAll:Keybind({
    Title = "Tecla Kill All",
    Desc = "Tecla para activar/desactivar Kill All",
    Value = Atajos.ToggleKillAll,
    Callback = function(k)
        Atajos.ToggleKillAll = k
    end
})

Pestanas.KillAll:Slider({
    Title = "Vibración",
    Desc = "Vibración corta mientras se acerca (0 = sin vibración)",
    Step = 0.05,
    Value = { Min = 0.0, Max = 3.0, Default = 0.8 },
    Callback = function(v) MATARTODOS_TEMBLOR_AMPLITUD = v end
})

Pestanas.KillAll:Slider({
    Title = "Radio de Activación",
    Desc = "Distancia en la que se pega al enemigo",
    Step = 0.5,
    Value = { Min = 2.75, Max = 9.0, Default = 5.0 },
    Callback = function(v) MATARTODOS_DISPARADOR_RADIO = v end
})

Pestanas.KillAll:Slider({
    Title = "Distancia máxima de objetivo",
    Desc = "Hasta dónde busca enemigos",
    Step = 10,
    Value = { Min = 50, Max = 2000, Default = 400 },
    Callback = function(v) MATARTODOS_MAX_OBJETIVO_DISTANCIA = v end
})

Pestanas.KillAll:Slider({
    Title = "Velocidad de recorrido",
    Desc = "Qué tan rápido viaja al enemigo (bajar = más seguro contra ban)",
    Step = 1,
    Value = { Min = 15, Max = 80, Default = 30 },
    Callback = function(v) MATARTODOS_MOVER_VELOCIDAD = v end
})

Pestanas.KillAll:Slider({
    Title = "Velocidad de corte",
    Desc = "Intervalo entre cuchillazos (menor = más rápido)",
    Step = 0.05,
    Value = { Min = 0.15, Max = 0.8, Default = 0.3 },
    Callback = function(v) MATARTODOS_GOLPE_INTERVALO = v end
})

Pestanas.KillAll:Toggle({
    Title = "Priorizar mira",
    Desc = "Ataca primero al que tengas apuntando.",
    Value = false,
    Callback = function(v) MATARTODOS_MIRA_PRIORIDAD = v end
})

Pestanas.KillAll:Toggle({
    Title = "Solo con cuchillo",
    Desc = "Equipa el cuchillo solo y no ataca si no tienes ninguno.",
    Value = true,
    Callback = function(v) MATARTODOS_REQUERIR_CUCHILLO = v end
})

Pestanas.KillAll:Toggle({
    Title = "Modo instantáneo",
    Desc = "Se pega al enemigo sin recorrer el mapa. Más rápido pero es lo que más banea.",
    Value = false,
    Callback = function(v) MATARTODOS_INSTANTANEO_MODO = v end
})

Pestanas.KillAll:Space()
Pestanas.KillAll:Divider()
Pestanas.KillAll:Space()
Pestanas.KillAll:Section({ Title = "Hitbox Normal (caja)", Icon = ICONO.box })

Pestanas.KillAll:Toggle({
    Title = "Activar Hitbox",
    Desc = "Pone una caja invisible pegada al enemigo. No deforma el cuerpo ni le agranda la cabeza.",
    Value = false,
    Callback = function(Value)
        hitboxActivado = Value
        if not Value then limpiarHitboxes() end
    end
})

Pestanas.KillAll:Toggle({
    Title = "Caja invisible",
    Desc = "Apágalo si quieres ver la caja para calibrar el tamaño.",
    Value = false,
    Callback = function(Value) hitboxInvisible = Value end
})

Pestanas.KillAll:Slider({
    Title = "Tamaño de la caja",
    Desc = "4.5 va bien. Más grande = más fácil pero más cantoso.",
    Step = 0.5,
    Value = { Min = 2, Max = 12, Default = 4.5 },
    Callback = function(v) hitboxTamano = v end
})

Pestanas.KillAll:Colorpicker({
    Title = "Color de la caja",
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(c) hitboxColor = c end
})

Pestanas.KillAll:Dropdown({
    Title = "Nombre del hitbox",
    Desc = "Head te da headshots siempre. Cuerpo es lo más neutro.",
    Values = { "Cuerpo", "Head", "UpperTorso", "HumanoidRootPart" },
    Value = "Cuerpo",
    Callback = function(v) hitboxNombre = v end
})

Pestanas.KillAll:Space()
Pestanas.KillAll:Divider()
Pestanas.KillAll:Space()
Pestanas.KillAll:Section({ Title = "Hitbox Gigante (misma caja)", Icon = ICONO.maximize_square })

Pestanas.KillAll:Toggle({
    Title = "Activar Hitbox Gigante",
    Desc = "Misma caja pero enorme. Si está activa, manda sobre la normal.",
    Value = false,
    Callback = function(Value)
        hitboxGrandeActivado = Value
        if not Value then limpiarHitboxes() end
    end
})

Pestanas.KillAll:Toggle({
    Title = "Caja gigante invisible",
    Value = false,
    Callback = function(Value) hitboxGrandeInvisible = Value end
})

Pestanas.KillAll:Slider({
    Title = "Tamaño gigante",
    Step = 1,
    Value = { Min = 4, Max = 25, Default = 9 },
    Callback = function(v) hitboxGrandeTamano = v end
})

Pestanas.KillAll:Colorpicker({
    Title = "Color de la caja gigante",
    Default = Color3.fromRGB(0, 255, 255),
    Callback = function(c) hitboxGrandeColor = c end
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode[Atajos.ToggleKillAll] then
        BajaTodosActivado = not BajaTodosActivado
        if UiElementos.TogKillAll then
            pcall(function() UiElementos.TogKillAll:Set(BajaTodosActivado) end)
        end
        if BajaTodosActivado then
            BajaTodosInstancia:Start()
        else
            BajaTodosInstancia:Stop()
        end
    end

    if input.KeyCode == Enum.KeyCode[Atajos.ToggleFly] then
        if vueloActivado then vueloDetener() else vueloIniciar() end
        if UiElementos.TogFly then
            pcall(function() UiElementos.TogFly:Set(vueloActivado) end)
        end
    end
end)

task.wait()
Pestanas.RachaFarm:Section({ Title = "Auto Teleport Main/Alt", Icon = ICONO.map_arrow_square })

autoTpPrincipalInterruptor, autoTpAltInterruptor = nil, nil

autoTpPrincipalInterruptor = Pestanas.RachaFarm:Toggle({
    Title = "Auto Teleport (Main)",
    Desc = "Te teletransporta a la plataforma Main. Se desactiva si activás Alt.",
    Value = false,
    Callback = function(value)
        if value then
            AutoTeletransportePrincipalAltInstancia.ActiveRole = "Main"
            if autoTpAltInterruptor then pcall(function() autoTpAltInterruptor:Set(false) end) end
            AutoTeletransportePrincipalAltInstancia:Stop()
            AutoTeletransportePrincipalAltInstancia:Start()
        else
            if AutoTeletransportePrincipalAltInstancia.ActiveRole == "Main" then
                AutoTeletransportePrincipalAltInstancia.ActiveRole = nil
                AutoTeletransportePrincipalAltInstancia:Stop()
            end
        end
    end
})

autoTpAltInterruptor = Pestanas.RachaFarm:Toggle({
    Title = "Auto Teleport (Alt)",
    Desc = "Te teletransporta a la plataforma Alt. Se desactiva si activás Main.",
    Value = false,
    Callback = function(value)
        if value then
            AutoTeletransportePrincipalAltInstancia.ActiveRole = "Alt"
            if autoTpPrincipalInterruptor then pcall(function() autoTpPrincipalInterruptor:Set(false) end) end
            AutoTeletransportePrincipalAltInstancia:Stop()
            AutoTeletransportePrincipalAltInstancia:Start()
        else
            if AutoTeletransportePrincipalAltInstancia.ActiveRole == "Alt" then
                AutoTeletransportePrincipalAltInstancia.ActiveRole = nil
                AutoTeletransportePrincipalAltInstancia:Stop()
            end
        end
    end
})

Pestanas.RachaFarm:Dropdown({
    Title = "Tipo de Duelo",
    Values = { "1v1", "2v2", "3v3", "4v4" },
    Value = "1v1",
    Callback = function(value)
        if ZonaZonaConfig["Right Platforms"][value] then AutoTeletransportePrincipalAltInstancia.DuelType = value
        else AutoTeletransportePrincipalAltInstancia.DuelType = "1v1" end
        AutoTeletransportePrincipalAltInstancia:Kick()
    end
})

Pestanas.RachaFarm:Dropdown({
    Title = "Fila de Plataformas",
    Values = { "Right Platforms", "Left Platforms" },
    Value = "Right Platforms",
    Callback = function(value)
        if ZonaZonaConfig[value] then AutoTeletransportePrincipalAltInstancia.PlatformRow = value
        else AutoTeletransportePrincipalAltInstancia.PlatformRow = "Right Platforms" end
        AutoTeletransportePrincipalAltInstancia:Kick()
    end
})

task.wait()
Pestanas.Vis:Section({ Title = "Configuración de ESP", Icon = ICONO.eye })

UiElementos.TogEsp = Pestanas.Vis:Toggle({
    Title = "ESP Jugadores",
    Callback = function(s) ESPActivado = s end
})

UiElementos.ColEsp = Pestanas.Vis:Colorpicker({
    Title = "Color del ESP",
    Default = Color3.fromRGB(255, 255, 255),
    Callback = function(c) ESPColor = c end
})

Pestanas.Vis:Space()
Pestanas.Vis:Divider()
Pestanas.Vis:Space()
Pestanas.Vis:Section({ Title = "Filtros de ESP", Icon = ICONO.filter })

UiElementos.TogEspGl = Pestanas.Vis:Toggle({
    Title = "Mostrar Resplandor",
    Value = true,
    Callback = function(s) ESPAjustes.Glow = s end
})

activoEsPs = {}
MAX_ESP_DISTANCIA = 1500

servidorMuertosPersonajes = setmetatable({}, { __mode = "k" })

function limpiarESP(targetPlayer)
    if activoEsPs[targetPlayer] then
        if activoEsPs[targetPlayer].Highlight then activoEsPs[targetPlayer].Highlight:Destroy() end
        activoEsPs[targetPlayer] = nil
    end
end

function VigilarServidorMuerte(char)
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end

        if hum.Health <= 0 then
            servidorMuertosPersonajes[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then limpiarESP(p) end
            return
        end

        hum.Died:Connect(function()
            servidorMuertosPersonajes[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then limpiarESP(p) end
        end)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= jugador then
        if p.Character then VigilarServidorMuerte(p.Character) end
        p.CharacterAdded:Connect(function(c) VigilarServidorMuerte(c) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= jugador then
        if p.Character then VigilarServidorMuerte(p.Character) end
        p.CharacterAdded:Connect(function(c) VigilarServidorMuerte(c) end)
    end
end)

task.spawn(function()
    while task.wait(0.2) do
        if ESPActivado and EsEnPartidaEstricto() then
            local myChar = jugador.Character
            local myHead = myChar and myChar:FindFirstChild("Head")
            local myPos = myHead and myHead.Position
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= jugador then
                    local char = p.Character
                    local serverConfirmedDead = char and servidorMuertosPersonajes[char] == true
                    if char and not serverConfirmedDead and char:FindFirstChild("Head") and esEnemigo(p) then
                        local targetHead = char.Head
                        local dist = myPos and (targetHead.Position - myPos).Magnitude or 0
                        if dist <= MAX_ESP_DISTANCIA then
                            if activoEsPs[p] and activoEsPs[p].Char ~= char then limpiarESP(p) end
                            if not activoEsPs[p] then
                                local highlight = Instance.new("Highlight")
                                highlight.Name = p.Name .. "_Glow"
                                highlight.FillTransparency = 1
                                highlight.OutlineTransparency = 0
                                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                highlight.Adornee = char
                                highlight.Parent = ESPCarpeta
                                activoEsPs[p] = { Highlight = highlight, Char = char }
                            end
                            local espObj = activoEsPs[p]
                            if espObj.Highlight.Enabled ~= ESPAjustes.Glow then espObj.Highlight.Enabled = ESPAjustes.Glow end
                            if espObj.Highlight.OutlineColor ~= ESPColor then espObj.Highlight.OutlineColor = ESPColor end
                        else
                            limpiarESP(p)
                        end
                    else
                        limpiarESP(p)
                    end
                end
            end
        else
            for _, p in pairs(Players:GetPlayers()) do limpiarESP(p) end
        end
    end
end)

FovCirculo = nil
if Drawing then
    FovCirculo = Drawing.new("Circle")
    FovCirculo.Position = Vector2.new(camara.ViewportSize.X / 2, camara.ViewportSize.Y / 2)
    FovCirculo.Radius = FOVRadio
    FovCirculo.Filled = false
    FovCirculo.Color = Color3.fromRGB(255, 255, 255)
    FovCirculo.Visible = false
    FovCirculo.Thickness = 1
end

RunService.RenderStepped:Connect(function()
    if FOVVisiblePreferencia and FovCirculo then
        FovCirculo.Position = Vector2.new(camara.ViewportSize.X / 2, camara.ViewportSize.Y / 2)
        FovCirculo.Radius = FOVRadio
        FovCirculo.Visible = true
        if silenciosoPunteriaFOVActivado and getgenv().NubsTargetPart then
            FovCirculo.Color = Color3.fromRGB(0, 255, 0)
        else
            FovCirculo.Color = Color3.fromRGB(255, 255, 255)
        end
    elseif FovCirculo then
        FovCirculo.Visible = false
    end
end)

Players.PlayerRemoving:Connect(function(p)
    limpiarESP(p)
end)

task.wait()
Pestanas.Farm:Section({ Title = "Farmeo de Evento", Icon = ICONO.gift })

getgenv().AutoEventFarm = false
Red = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
RemotoFarm = Red and Red:FindFirstChild("RE/Events/CollectEventSpawnable")

Pestanas.Farm:Toggle({
    Title = "Auto Farmear Evento",
    Callback = function(s)
        getgenv().AutoEventFarm = s
        if s then
            task.spawn(function()
                while getgenv().AutoEventFarm do
                    pcall(function()
                        if RemotoFarm then RemotoFarm:FireServer()
                        else
                            Red = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
                            RemotoFarm = Red and Red:FindFirstChild("RE/Events/CollectEventSpawnable")
                        end
                    end)
                    local char = jugador.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local container = workspace:FindFirstChild("SpawnablesClient")
                        if container then
                            for _, obj in ipairs(container:GetChildren()) do
                                if not getgenv().AutoEventFarm then break end
                                local touchPart = obj:FindFirstChild("Touch")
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

animacionDatos = {
    ["Old School"] = { Walk = 10921244891, Run = 10921240218, Jump = 10921242013, Fall = 10921241244, SwimIdle = 10921244018, Swim = 10921243048, Idle = 10921230744, Idle2 = 10921232093, Climb = 10921229866 },
    ["Adidas Sports"] = { Walk = 18537392113, Run = 18537384940, Jump = 18537380791, Fall = 18537367238, SwimIdle = 18537387180, Swim = 18537389531, Idle = 18537376492, Idle2 = 18537371272, Climb = 18537363391 },
    ["Adidas Community"] = { Walk = 122150855457006, Run = 82598234841035, Jump = 75290611992385, Fall = 98600215928904, SwimIdle = 109346520324160, Swim = 133308483266208, Idle = 122257458498464, Idle2 = 102357151005774, Climb = 88763136693023 },
    ["Adidas Aura"] = { Walk = 83842218823011, Run = 118320322718866, Jump = 109996626521204, Fall = 95603166884636, SwimIdle = 94922130551805, Swim = 134530128383903, Idle = 110211186840347, Idle2 = 114191137265065, Climb = 97824616490448 },
    ["Wicked Popular"] = { Walk = 92072849924640, Run = 72301599441680, Jump = 104325245285198, Fall = 121152442762481, Idle = 118832222982049, Idle2 = 76049494037641, SwimIdle = 113199415118199, Swim = 99384245425157, Climb = 131326830509784 },
    ["Elder"] = { Walk = 10921111375, Run = 10921104374, Jump = 10921107367, Fall = 10921105765, SwimIdle = 10921110146, Swim = 10921108971, Idle = 10921101664, Idle2 = 10921102574, Climb = 10921100400 },
    ["Zombie"] = { Walk = 10921355261, Run = 616163682, Jump = 10921351278, Fall = 10921350320, SwimIdle = 10921353442, Swim = 10921352344, Idle = 10921344533, Idle2 = 10921345304, Climb = 10921343576 },
    ["Mage"] = { Walk = 10921152678, Run = 10921148209, Jump = 10921149743, Fall = 10921148939, SwimIdle = 10921121151661, Swim = 10921150788, Idle = 10921144709, Idle2 = 10921145797, Climb = 10921143404 },
    ["Catwalk Glam"] = { Walk = 109168724482748, Run = 81024476153754, Jump = 116936326516985, Fall = 92294537340807, SwimIdle = 98854111361360, Swim = 134591743181628, Idle = 133806214992291, Idle2 = 94970088341563, Climb = 119377220967554 },
    ["Astronaut"] = { Walk = 10921046031, Run = 10921039308, Jump = 10921042494, Fall = 10921040576, SwimIdle = 10921045006, Swim = 10921044000, Idle = 10921034824, Idle2 = 10921036806, Climb = 10921032124 },
    ['Wicked "Dancing Through Life"'] = { Walk = 73718308412641, Run = 135515454877967, Jump = 78508480717326, Fall = 78147885297412, SwimIdle = 129183123083281, Swim = 110657013921774, Idle = 92849173543269, Idle2 = 132238900951109, Climb = 129447497744818 },
    ["Werewolf"] = { Walk = 10921342074, Run = 10921336997, Fall = 10921337907, SwimIdle = 10921341319, Swim = 10921340419, Idle = 10921330408, Idle2 = 10921321367, Climb = 10921329322 },
    ["Superhero"] = { Walk = 10921298616, Run = 10921291831, Jump = 10921294559, Fall = 10921293373, SwimIdle = 10921297391, Swim = 10921295495, Idle = 10921288909, Idle2 = 10921290167, Climb = 10921286811 },
    ["Toy"] = { Walk = 10921312010, Run = 10921306285, Jump = 10921308158, Fall = 10921307372, SwimIdle = 10921310341, Swim = 10921309319, Idle = 10921301576, Climb = 10921300839 },
    ["No Boundaries"] = { Walk = 18747074203, Run = 18747070484, Jump = 18747069148, Fall = 18747062535, SwimIdle = 18747071682, Swim = 18747073181, Idle = 18747067405, Idle2 = 18747063918, Climb = 18747060903 },
    ["NFL"] = { Walk = 110358958299415, Run = 117333533048078, Jump = 119846112151352, Fall = 129773241321032, SwimIdle = 79090109939093, Swim = 132697394189921, Idle = 92080889861410, Idle2 = 74451233229259, Climb = 134630013742019 },
    ["Amazon Unboxed"] = { Walk = 90478085024465, Run = 134824450619865, Jump = 121454505477205, Fall = 94788218468396, SwimIdle = 129126268464847, Swim = 105962919001086, Idle = 98281136301627, Climb = 121145883950231 },
    ["Vampire"] = { Walk = 10921326949, Run = 10921320299, Jump = 10921322186, Fall = 10921321317, SwimIdle = 10921325443, Swim = 10921324408, Idle = 10921315373, Climb = 10921314188 },
    ["Ninja"] = { Walk = 656121766, Run = 656118852, Jump = 656117878, Fall = 656115606, SwimIdle = 656121397, Swim = 656119721, Idle = 656117400, Idle2 = 656118341, Climb = 656114359 },
    ["Robot"] = { Walk = 616095330, Run = 616091570, Jump = 616090535, Fall = 616087089, SwimIdle = 616094091, Swim = 616092998, Idle = 616088211, Idle2 = 616089559, Climb = 616086039 },
    ["Levitation"] = { Walk = 616013216, Run = 616010382, Jump = 616008936, Fall = 616005863, SwimIdle = 616012453, Swim = 616011509, Idle = 616006778, Idle2 = 616008087, Climb = 616003713 },
    ["Stylish"] = { Walk = 616146177, Run = 616140816, Jump = 616139451, Fall = 616134815, SwimIdle = 616144772, Swim = 616143378, Idle = 616136790, Idle2 = 616138447, Climb = 616133594 },
    ["Bubbly"] = { Walk = 910034870, Run = 910025107, Jump = 910016857, Fall = 910001910, SwimIdle = 910030921, Swim = 910028158, Idle = 910004836, Idle2 = 910009958, Climb = 909997997 },
    ["Cartoon"] = { Walk = 742640026, Run = 742638842, Jump = 742637942, Fall = 742637151, SwimIdle = 742639812, Swim = 742639220, Idle = 742637544, Idle2 = 742638445, Climb = 742636889 }
}

function limpiarTodosAnimaciones()
    local char = jugador.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    end
    task.wait(0.1)
end

function aplicarPersonalizadoAnims(customData)
    if not customData then return end
    local char = jugador.Character
    if not char then return end
    limpiarTodosAnimaciones()
    local animate = char:FindFirstChild("Animate")
    if not animate then return end

    if not misAnimacionesOriginales then
        local function getAnim(folderName, animName)
            local folder = animate:FindFirstChild(folderName)
            if folder then
                local anim = folder:FindFirstChild(animName)
                if anim and anim:IsA("Animation") then
                    local idStr = anim.AnimationId:match("%d+")
                    if idStr then return tonumber(idStr) end
                end
            end
            return nil
        end
        misAnimacionesOriginales = {
            Idle = getAnim("idle", "Animation1") or 507766666,
            Idle2 = getAnim("idle", "Animation2") or 507766951,
            Walk = getAnim("walk", "WalkAnim") or 507777826,
            Run = getAnim("run", "RunAnim") or 507767714,
            Jump = getAnim("jump", "JumpAnim") or 507765000,
            Climb = getAnim("climb", "ClimbAnim") or 507765644,
            Fall = getAnim("fall", "FallAnim") or 507767968,
            Swim = getAnim("swim", "Swim") or 507784897,
            SwimIdle = getAnim("swimidle", "SwimIdle") or 507785072
        }
    end

    animate.Disabled = true
    task.wait(0.1)

    local function updateAnimation(folderName, animName, animId)
        if not animId then return end
        local folder = animate:FindFirstChild(folderName)
        if folder then
            local anim = folder:FindFirstChild(animName)
            if anim and anim:IsA("Animation") then
                anim.AnimationId = "rbxassetid://" .. tostring(animId)
            end
        end
    end

    updateAnimation("idle", "Animation1", customData.Idle)
    updateAnimation("idle", "Animation2", customData.Idle2 or customData.Idle)
    updateAnimation("walk", "WalkAnim", customData.Walk)
    updateAnimation("run", "RunAnim", customData.Run)
    updateAnimation("jump", "JumpAnim", customData.Jump)
    updateAnimation("climb", "ClimbAnim", customData.Climb)
    updateAnimation("fall", "FallAnim", customData.Fall)
    updateAnimation("swim", "Swim", customData.Swim)
    updateAnimation("swimidle", "SwimIdle", customData.SwimIdle or customData.Swim)

    task.wait(0.1)
    animate.Disabled = false

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Landed)
        task.wait(0.05)
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

task.spawn(function()
    while task.wait(0.2) do
        local char = jugador.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then continue end
        if hum.Health <= 0 then continue end
        if hum.MoveDirection.Magnitude >= 0.1 then continue end

        local animate = char:FindFirstChild("Animate")
        if not animate then continue end

        local walkIds = {}
        local walkFolder = animate:FindFirstChild("walk")
        local runFolder = animate:FindFirstChild("run")
        if walkFolder then
            for _, anim in ipairs(walkFolder:GetChildren()) do
                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end
        if runFolder then
            for _, anim in ipairs(runFolder:GetChildren()) do
                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end

        if #walkIds == 0 then continue end

        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.Animation and table.find(walkIds, track.Animation.AnimationId) then
                    track:Stop(0)
                end
            end
        end
    end
end)

jugador.CharacterAdded:Connect(function()
    if animacionActualActiva then
        task.spawn(function()
            task.wait(0.8)
            aplicarPersonalizadoAnims(animacionActualActiva)
        end)
    end
end)

animLista = {"Ninguno"}
for name, _ in pairs(animacionDatos) do table.insert(animLista, name) end
table.sort(animLista)

task.wait()
Pestanas.Animaciones:Section({Title = "Paquetes Completos", Icon = ICONO.folder_with_files})

seleccionadoPaqueteCompleto = "Ninguno"
Pestanas.Animaciones:Dropdown({ Title = "Elegir Paquete", Values = animLista, Value = "Ninguno", Callback = function(Value) seleccionadoPaqueteCompleto = Value end })

Pestanas.Animaciones:Button({
    Title = "Aplicar Paquete Completo",
    Callback = function()
        if seleccionadoPaqueteCompleto == "Ninguno" then return end
        task.spawn(function()
            animacionActualActiva = animacionDatos[seleccionadoPaqueteCompleto]
            aplicarPersonalizadoAnims(animacionActualActiva)
        end)
    end
})

Pestanas.Animaciones:Button({
    Title = "Restaurar Default",
    Callback = function()
        task.spawn(function()
            local defaultAnims = misAnimacionesOriginales or {
                Idle = 507766666, Idle2 = 507766951, Walk = 507777826, Run = 507767714,
                Jump = 507765000, Climb = 507765644, Fall = 507767968, Swim = 507784897, SwimIdle = 507785072
            }
            animacionActualActiva = nil
            aplicarPersonalizadoAnims(defaultAnims)
        end)
    end
})

Pestanas.Animaciones:Space()
Pestanas.Animaciones:Divider()
Pestanas.Animaciones:Space()
Pestanas.Animaciones:Section({Title = "Mezclador de Animaciones", Icon = ICONO.layers})

mezclaPartes = { Idle = "Ninguno", Walk = "Ninguno", Run = "Ninguno", Jump = "Ninguno", Fall = "Ninguno", Climb = "Ninguno", Swim = "Ninguno" }

Pestanas.Animaciones:Dropdown({Title = "Reposo", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Idle = Value end})
Pestanas.Animaciones:Dropdown({Title = "Caminar", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Walk = Value end})
Pestanas.Animaciones:Dropdown({Title = "Correr", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Run = Value end})
Pestanas.Animaciones:Dropdown({Title = "Saltar", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Jump = Value end})
Pestanas.Animaciones:Dropdown({Title = "Caer", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Fall = Value end})
Pestanas.Animaciones:Dropdown({Title = "Escalar", Values = animLista, Value = "Ninguno", Callback = function(Value) mezclaPartes.Climb = Value end})

Pestanas.Animaciones:Button({
    Title = "Combinar y Aplicar",
    Callback = function()
        task.spawn(function()
            local customMix = {}
            if mezclaPartes.Idle ~= "Ninguno" then
                customMix.Idle = animacionDatos[mezclaPartes.Idle].Idle
                customMix.Idle2 = animacionDatos[mezclaPartes.Idle].Idle2
            end
            if mezclaPartes.Walk ~= "Ninguno" then customMix.Walk = animacionDatos[mezclaPartes.Walk].Walk end
            if mezclaPartes.Run ~= "Ninguno" then customMix.Run = animacionDatos[mezclaPartes.Run].Run end
            if mezclaPartes.Jump ~= "Ninguno" then customMix.Jump = animacionDatos[mezclaPartes.Jump].Jump end
            if mezclaPartes.Fall ~= "Ninguno" then customMix.Fall = animacionDatos[mezclaPartes.Fall].Fall end
            if mezclaPartes.Climb ~= "Ninguno" then customMix.Climb = animacionDatos[mezclaPartes.Climb].Climb end
            local hasValues = false
            for _, v in pairs(customMix) do if v then hasValues = true break end end
            if hasValues then
                animacionActualActiva = customMix
                aplicarPersonalizadoAnims(animacionActualActiva)
            end
        end)
    end
})

BajaSonidoActivado = false
RecargaDisparoActivado = false
SeleccionadoBajaSonido = "Onichaaan"
BajaSonidoVolumen = 1

BajaSonidos = {
    { Name = "Onichaaan",       Id = "114361503583259" },
    { Name = "Omagaaa",         Id = "4496966777" },
    { Name = "korummm",         Id = "119896940405402" },
    { Name = "FAAAH XD",        Id = "92076037937225" },
    { Name = "Campana meme",    Id = "107378927201728" },
    { Name = "Enrique",         Id = "100688006999379" },
    { Name = "Magia de anime",  Id = "109296938403067" },
    { Name = "Risa anime",      Id = "93739527256723" },
    { Name = "Gemido",          Id = "94981264286350" },
    { Name = "Magic 2",         Id = "100507897550384" },
    { Name = "OwO",             Id = "71942674274967" },
    { Name = "SEMPAI >.<",      Id = "115498703521334" },
    { Name = "Ahhh:3",          Id = "83559496188823" },
    { Name = "ñyaa >//~//<",    Id = "78798011197804" },
}

BajaSonidoJugador = Instance.new("Sound")
BajaSonidoJugador.Name = "NubsKillSound"
BajaSonidoJugador.Volume = 1
BajaSonidoJugador.Looped = false
BajaSonidoJugador.Parent = SoundService

DisparoRecargaOpciones = {
    ["Revolver + Recarga"]     = { Shoot = "680140087",       Reload = "138084889" },
    ["Magia de Anime"]         = { Shoot = "109296938403067", Reload = nil },
    ["Láser + Recarga láser"]  = { Shoot = "4400449399",      Reload = "129456040607483" },
}
SeleccionadoDisparoRecarga = "Revolver + Recarga"

DISPARO_SONIDO_MAX_DURACION = 1.5
disparoSonidoFicha = 0
ultimoDisparoSonidoTiempo = 0
DISPARO_SONIDO_MIN_INTERVALO = 0.05

DisparoSonidoJugador = Instance.new("Sound")
DisparoSonidoJugador.Name = "NubsShootSound"
DisparoSonidoJugador.Volume = 1
DisparoSonidoJugador.Looped = false
DisparoSonidoJugador.Parent = SoundService

RecargaSonidoJugador = Instance.new("Sound")
RecargaSonidoJugador.Name = "NubsReloadSound"
RecargaSonidoJugador.Volume = 1
RecargaSonidoJugador.Looped = false
RecargaSonidoJugador.Parent = SoundService

function ReproducirDisparoSonido()
    if not RecargaDisparoActivado then return end
    local cfg = DisparoRecargaOpciones[SeleccionadoDisparoRecarga]
    if not cfg or not cfg.Shoot then return end
    local now = tick()
    if now - ultimoDisparoSonidoTiempo < DISPARO_SONIDO_MIN_INTERVALO then return end
    ultimoDisparoSonidoTiempo = now
    disparoSonidoFicha = disparoSonidoFicha + 1
    local myToken = disparoSonidoFicha
    DisparoSonidoJugador:Stop()
    DisparoSonidoJugador.SoundId = "rbxassetid://" .. cfg.Shoot
    DisparoSonidoJugador.Volume = BajaSonidoVolumen
    DisparoSonidoJugador:Play()
    task.delay(DISPARO_SONIDO_MAX_DURACION, function()
        if disparoSonidoFicha == myToken and DisparoSonidoJugador.Playing then
            DisparoSonidoJugador:Stop()
        end
    end)
end

function ReproducirRecargaSonido()
    if not RecargaDisparoActivado then return end
    local cfg = DisparoRecargaOpciones[SeleccionadoDisparoRecarga]
    if not cfg or not cfg.Reload then return end
    RecargaSonidoJugador:Stop()
    RecargaSonidoJugador.SoundId = "rbxassetid://" .. cfg.Reload
    RecargaSonidoJugador.Volume = BajaSonidoVolumen
    RecargaSonidoJugador:Play()
end

DISPARO_SONIDO_PALABRAS = {
    "fire","shoot","shot","gun","burst","shotgun","gunshot","muzzle","rifle","pistol","shooting","firing"
}

function esDisparoSonido(s)
    if not s:IsA("Sound") then return false end
    local n = string.lower(s.Name)
    for _, kw in ipairs(DISPARO_SONIDO_PALABRAS) do
        if string.find(n, kw, 1, true) then return true end
    end
    return false
end

function EnlazarDisparoSonido(s)
    if not s:IsA("Sound") then return end
    if not esDisparoSonido(s) then return end
    if s:GetAttribute("NubsFireHooked") then return end
    s:SetAttribute("NubsFireHooked", true)
    s.Played:Connect(function()
        if not RecargaDisparoActivado then return end
        local char = jugador.Character
        if not char then return end
        if s:IsDescendantOf(char) or s:IsDescendantOf(jugador:FindFirstChildOfClass("Backpack") or char) then
            ReproducirDisparoSonido()
        end
    end)
end

function EnlazarDisparoAlHerramienta(tool)
    if not tool or not tool:IsA("Tool") then return end
    for _, d in ipairs(tool:GetDescendants()) do EnlazarDisparoSonido(d) end
    if not tool:GetAttribute("NubsToolHooked") then
        tool:SetAttribute("NubsToolHooked", true)
        tool.DescendantAdded:Connect(EnlazarDisparoSonido)
    end
end

function EnlazarDisparoAlRaiz(root)
    if not root then return end
    for _, child in ipairs(root:GetChildren()) do
        if child:IsA("Tool") then EnlazarDisparoAlHerramienta(child) end
    end
    root.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then EnlazarDisparoAlHerramienta(child) end
    end)
end

task.spawn(function()
    local lastReloadState = false
    while task.wait(0.05) do
        if not RecargaDisparoActivado then lastReloadState = false continue end
        local char = jugador.Character
        if not char then lastReloadState = false continue end
        local arma = char:FindFirstChildOfClass("Tool")
        if not arma or esCuchillo(arma) or arma.Name == "delete" then lastReloadState = false continue end
        local recargando = estaRecargando(arma)
        if recargando and not lastReloadState then ReproducirRecargaSonido() end
        lastReloadState = recargando
    end
end)

function ObtenerBajaSonidoIdPorNombre(soundName)
    for _, s in ipairs(BajaSonidos) do
        if s.Name == soundName then return s.Id end
    end
    return BajaSonidos[1].Id
end

function ReproducirBajaSonido()
    if not BajaSonidoActivado then return end
    BajaSonidoJugador:Stop()
    BajaSonidoJugador.SoundId = "rbxassetid://" .. ObtenerBajaSonidoIdPorNombre(SeleccionadoBajaSonido)
    BajaSonidoJugador.Volume = BajaSonidoVolumen
    BajaSonidoJugador:Play()
end

ultimoBajaSonidoTiempo = 0
BAJA_SONIDO_ENFRIAMIENTO = 0.08
function IntentarReproducirBajaSonido()
    if not BajaSonidoActivado then return end
    local now = tick()
    if now - ultimoBajaSonidoTiempo < BAJA_SONIDO_ENFRIAMIENTO then return end
    ultimoBajaSonidoTiempo = now
    ReproducirBajaSonido()
end

BAJA_ESTADISTICA_NOMBRES = { kos = true, kills = true, kill = true, ko = true, killed = true, eliminations = true, kills_count = true }

function EnlazarEstadisticaValor(stat)
    if not stat then return end
    if not (stat:IsA("IntValue") or stat:IsA("NumberValue")) then return end
    if not BAJA_ESTADISTICA_NOMBRES[string.lower(stat.Name)] then return end
    if stat:GetAttribute("NubsKOHooked") then return end
    stat:SetAttribute("NubsKOHooked", true)
    local lastVal = stat.Value
    stat:GetPropertyChangedSignal("Value"):Connect(function()
        if stat.Value > lastVal then IntentarReproducirBajaSonido() end
        lastVal = stat.Value
    end)
end

function EnlazarEstadisticasContenedor(container)
    if not container then return end
    for _, stat in ipairs(container:GetChildren()) do EnlazarEstadisticaValor(stat) end
    container.ChildAdded:Connect(EnlazarEstadisticaValor)
end

BAJA_ATRIBUTO_NOMBRES = {"KOs","Kills","kos","kills","KO","killed","Eliminations"}
for _, attrName in ipairs(BAJA_ATRIBUTO_NOMBRES) do
    local lastVal = tonumber(jugador:GetAttribute(attrName))
    jugador:GetAttributeChangedSignal(attrName):Connect(function()
        local newVal = tonumber(jugador:GetAttribute(attrName))
        if newVal ~= nil and lastVal ~= nil and newVal > lastVal then IntentarReproducirBajaSonido() end
        lastVal = newVal
    end)
end

if jugador:FindFirstChild("leaderstats") then EnlazarEstadisticasContenedor(jugador:FindFirstChild("leaderstats")) end
for _, containerName in ipairs({"Stats","stats","PlayerStats"}) do
    local cont = jugador:FindFirstChild(containerName)
    if cont then EnlazarEstadisticasContenedor(cont) end
end
jugador.ChildAdded:Connect(function(child)
    if child.Name == "leaderstats" then EnlazarEstadisticasContenedor(child) end
    for _, containerName in ipairs({"Stats","stats","PlayerStats"}) do
        if child.Name == containerName then EnlazarEstadisticasContenedor(child) end
    end
end)

function EnlazarBajaAlPersonaje(targetPlayer, character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    humanoid.Died:Connect(function()
        if not BajaSonidoActivado then return end
        local tag = humanoid:FindFirstChild("creator")
        if tag and tag.Value == jugador then IntentarReproducirBajaSonido() end
    end)
end

function EnlazarBajaJugador(targetPlayer)
    if targetPlayer == jugador then return end
    if targetPlayer.Character then task.spawn(EnlazarBajaAlPersonaje, targetPlayer, targetPlayer.Character) end
    targetPlayer.CharacterAdded:Connect(function(c) EnlazarBajaAlPersonaje(targetPlayer, c) end)
end

for _, p in ipairs(Players:GetPlayers()) do EnlazarBajaJugador(p) end
Players.PlayerAdded:Connect(EnlazarBajaJugador)

OriginalArmaVolumenes = {}
EnlazadosArmaSonidos = setmetatable({}, { __mode = "k" })

function SilencioPropioSonido(s)
    if not s:IsA("Sound") then return end
    if s.Name == "NubsKillSound" or s.Name == "WindUI_MusicPlayer" or s.Name == "NubsShootSound" or s.Name == "NubsReloadSound" then return end
    if OriginalArmaVolumenes[s] == nil and s.Volume > 0 then OriginalArmaVolumenes[s] = s.Volume end
    if RecargaDisparoActivado then s.Volume = 0 end
    if not EnlazadosArmaSonidos[s] then
        EnlazadosArmaSonidos[s] = true
        s:GetPropertyChangedSignal("Volume"):Connect(function()
            if RecargaDisparoActivado and s.Volume ~= 0 then
                OriginalArmaVolumenes[s] = s.Volume
                s.Volume = 0
            end
        end)
        s.Played:Connect(function()
            if RecargaDisparoActivado then s.Volume = 0 end
        end)
    end
end

function EnlazarPropioRaiz(root)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do SilencioPropioSonido(d) end
    root.DescendantAdded:Connect(SilencioPropioSonido)
end

function AplicarSilencioEstado(state)
    if state then
        for s in pairs(OriginalArmaVolumenes) do
            if s.Parent then s.Volume = 0 end
        end
        if jugador.Character then
            for _, d in ipairs(jugador.Character:GetDescendants()) do SilencioPropioSonido(d) end
        end
        local backpack = jugador:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, d in ipairs(backpack:GetDescendants()) do SilencioPropioSonido(d) end
        end
    else
        for s, v in pairs(OriginalArmaVolumenes) do
            if s.Parent then s.Volume = v end
        end
    end
end

if jugador.Character then
    EnlazarPropioRaiz(jugador.Character)
    EnlazarDisparoAlRaiz(jugador.Character)
end
if jugador:FindFirstChildOfClass("Backpack") then
    EnlazarPropioRaiz(jugador:FindFirstChildOfClass("Backpack"))
    EnlazarDisparoAlRaiz(jugador:FindFirstChildOfClass("Backpack"))
end
jugador.CharacterAdded:Connect(function(c)
    EnlazarPropioRaiz(c)
    EnlazarDisparoAlRaiz(c)
    local bp = jugador:WaitForChild("Backpack", 5)
    if bp then
        EnlazarPropioRaiz(bp)
        EnlazarDisparoAlRaiz(bp)
    end
    task.wait(2)
    if RecargaDisparoActivado then AplicarSilencioEstado(true) end
end)

task.wait()
Pestanas.Sonidos:Section({ Title = "Sonido de Muerte", Icon = ICONO.speaker })

Pestanas.Sonidos:Toggle({
    Title = "Sonido de Kill",
    Value = false,
    Callback = function(v)
        BajaSonidoActivado = v
        if not v then BajaSonidoJugador:Stop() end
    end
})

BajaSonidoDropdownValores = {}
for _, s in ipairs(BajaSonidos) do table.insert(BajaSonidoDropdownValores, s.Name) end

Pestanas.Sonidos:Dropdown({
    Title = "Sonido de muerte",
    Values = BajaSonidoDropdownValores,
    Value = "Onichaaan",
    Callback = function(selected) SeleccionadoBajaSonido = selected end
})

Pestanas.Sonidos:Section({ Title = "Disparo y Recarga", Icon = ICONO.target })

Pestanas.Sonidos:Toggle({
    Title = "Recarga + disparo",
    Value = false,
    Callback = function(v)
        RecargaDisparoActivado = v
        if not v then
            DisparoSonidoJugador:Stop()
            RecargaSonidoJugador:Stop()
        end
        AplicarSilencioEstado(v)
    end
})

Pestanas.Sonidos:Dropdown({
    Title = "Sonido de disparo",
    Values = { "Revolver + Recarga", "Magia de Anime", "Láser + Recarga láser" },
    Value = "Revolver + Recarga",
    Callback = function(selected) SeleccionadoDisparoRecarga = selected end
})

Pestanas.Sonidos:Slider({
    Title = "Volumen",
    Step = 0.1,
    Value = { Min = 1, Max = 3, Default = 1 },
    Callback = function(v)
        BajaSonidoVolumen = v
        BajaSonidoJugador.Volume = v
        DisparoSonidoJugador.Volume = v
        RecargaSonidoJugador.Volume = v
    end
})

MusicaJugador = Instance.new("Sound")
MusicaJugador.Name = "WindUI_MusicPlayer"
MusicaJugador.Looped = false
MusicaJugador.Volume = 0.5
MusicaJugador.Parent = SoundService

CancionLista = {
    { Name = "Victor Mendivil - Alaska", Id = "129835555921519" },
    { Name = "Omar Camacho x Victor Mendivil - 4x4", Id = "129861625737089" },
    { Name = "Victor Mendivil - Mix corridos", Id = "116204807677377" },
    { Name = "Canción 1", Id = "84944985070181" },
    { Name = "Canción 2", Id = "87570666848900" },
    { Name = "Canción 3", Id = "82746224492420" },
    { Name = "Canción 4", Id = "71393805905055" },
    { Name = "Canción 5", Id = "75688616622595" },
    { Name = "Canción 6", Id = "135609653444873" },
    { Name = "Canción 7", Id = "93699644879957" },
    { Name = "Canción 8", Id = "110398343528156" },
    { Name = "Canción 9", Id = "138863509657081" },
    { Name = "Canción 10", Id = "115440201770223" },
    { Name = "Canción 11", Id = "128048502331483" },
    { Name = "Canción 12", Id = "135321902579514" },
    { Name = "Canción 13", Id = "131465489873214" },
    { Name = "Canción 14", Id = "130850443327857" },
    { Name = "Canción 15", Id = "114251283092101" },
    { Name = "Canción 16", Id = "137921614306810" },
    { Name = "Canción 17", Id = "112256301054180" },
    { Name = "Canción 18", Id = "129335784233871" },
    { Name = "Canción 19", Id = "131138140699293" },
    { Name = "Canción 20", Id = "120415531440122" },
    { Name = "Canción 21", Id = "137764607472068" },
    { Name = "Canción 22", Id = "119132225751169" },
    { Name = "Canción 23", Id = "127975941338012" },
    { Name = "Canción 24", Id = "133658229381534" },
    { Name = "Canción 25", Id = "128763351154831" },
    { Name = "Canción 26", Id = "115207942641835" },
    { Name = "Canción 27", Id = "130517938320271" },
    { Name = "Canción 28", Id = "118214732302865" },
    { Name = "Canción 29", Id = "134920185761923" },
    { Name = "Canción 30", Id = "126641208732290" },
}

ActualIndice = 1
AleatorioAl = false
AhoraSonandoParrafo = nil

function OpcionEtiqueta(song) return song.Name .. " (" .. song.Id .. ")" end

function ActualizacionAhoraSonando()
    local song = CancionLista[ActualIndice]
    if song and AhoraSonandoParrafo then
        pcall(function() AhoraSonandoParrafo:SetTitle(song.Name) end)
        AhoraSonandoParrafo:SetDesc(("%s • ID: %s • %s"):format(song.Name, song.Id, MusicaJugador.Playing and "Reproduciendo" or "Pausado"))
    end
end

musicaCargarFicha = 0

function formatoTiempo(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end

function CargarCancion(index)
    local song = CancionLista[index]
    if not song then return end
    ActualIndice = index
    musicaCargarFicha = musicaCargarFicha + 1
    local token = musicaCargarFicha

    MusicaJugador:Stop()
    MusicaJugador.SoundId = "rbxassetid://" .. song.Id
    ActualizacionAhoraSonando()

    local started = false
    local function tryPlay()
        if started or token ~= musicaCargarFicha then return end
        started = true
        pcall(function() MusicaJugador:Play() end)
        if not MusicaJugador.Playing then
            notificar(HUB_NAME, "No se pudo reproducir: " .. song.Name)
        end
        ActualizacionAhoraSonando()
    end

    local function esValida()
        return MusicaJugador.IsLoaded or MusicaJugador.TimeLength > 0
    end

    if esValida() then
        tryPlay()
    else
        local conn
        conn = MusicaJugador.Loaded:Connect(function()
            if conn then conn:Disconnect() end
            tryPlay()
        end)
        task.delay(12, function()
            if conn then conn:Disconnect() end
            if token ~= musicaCargarFicha then return end
            if esValida() then tryPlay()
            else notificar(HUB_NAME, "ID inválido o privado: " .. song.Id) end
        end)
    end
end

function ReproducirCancion()
    if MusicaJugador.SoundId == "" then
        CargarCancion(ActualIndice)
    elseif MusicaJugador.IsLoaded or MusicaJugador.TimeLength > 0 then
        if not MusicaJugador.Playing then MusicaJugador:Resume() end
        ActualizacionAhoraSonando()
    else
        CargarCancion(ActualIndice)
    end
end

function PausarCancion()
    if MusicaJugador.Playing then MusicaJugador:Pause() end
    ActualizacionAhoraSonando()
end

function DetenerCancion()
    MusicaJugador:Stop()
    MusicaJugador.SoundId = ""
    ActualizacionAhoraSonando()
end

function SiguienteCancion()
    local nextIndex
    if AleatorioAl then nextIndex = math.random(1, #CancionLista)
    else
        nextIndex = ActualIndice + 1
        if nextIndex > #CancionLista then nextIndex = 1 end
    end
    CargarCancion(nextIndex)
end

function AnteriorCancion()
    local prevIndex
    if AleatorioAl then prevIndex = math.random(1, #CancionLista)
    else
        prevIndex = ActualIndice - 1
        if prevIndex < 1 then prevIndex = #CancionLista end
    end
    CargarCancion(prevIndex)
end

MusicaJugador.Ended:Connect(function() SiguienteCancion() end)

task.spawn(function()
    while task.wait(0.5) do
        if not AhoraSonandoParrafo then continue end
        local song = CancionLista[ActualIndice]
        if not song then continue end
        if MusicaJugador.Playing then
            AhoraSonandoParrafo:SetDesc(("%s • %s / %s"):format(song.Name, formatoTiempo(MusicaJugador.TimePosition), formatoTiempo(MusicaJugador.TimeLength)))
        end
    end
end)

task.wait()
Pestanas.Music:Section({ Title = "Ahora suena", Icon = ICONO.music_note })
AhoraSonandoParrafo = Pestanas.Music:Paragraph({ Title = "Sin canción seleccionada", Desc = "Presiona Reproducir para comenzar", Icon = ICONO.music_note_2 })

Pestanas.Music:Section({ Title = "Controles", Icon = ICONO.tuning_2 })
Pestanas.Music:Button({ Title = "Anterior", Desc = "Retrocede a la canción previa", Icon = ICONO.skip_previous, Variant = "Secondary", Callback = function() AnteriorCancion() end })
Pestanas.Music:Button({ Title = "Siguiente", Desc = "Avanza a la siguiente canción", Icon = ICONO.skip_next, Variant = "Secondary", Callback = function() SiguienteCancion() end })
Pestanas.Music:Button({ Title = "Reproducir", Desc = "Inicia o reanuda la canción actual", Icon = ICONO.play_circle, Variant = "Primary", Callback = function() ReproducirCancion() end })
Pestanas.Music:Button({ Title = "Pausar", Desc = "Pausa la reproducción sin perder el avance", Icon = ICONO.pause_circle, Variant = "Secondary", Callback = function() PausarCancion() end })
Pestanas.Music:Button({ Title = "Detener", Desc = "Corta la música por completo", Icon = ICONO.close_circle, Variant = "Danger", Callback = function() DetenerCancion() end })

Pestanas.Music:Section({ Title = "Mantenimiento", Icon = ICONO.checklist })

Pestanas.Music:Button({
    Title = "Verificar lista",
    Desc = "Prueba todas las canciones y borra las que estén muertas o privadas.",
    Icon = ICONO.checklist,
    Variant = "Secondary",
    Callback = function()
        task.spawn(function()
            notificar(HUB_NAME, "Verificando lista, espera...")
            local muertas = 0
            for i = #CancionLista, 1, -1 do
                local song = CancionLista[i]
                local probe = Instance.new("Sound")
                probe.SoundId = "rbxassetid://" .. song.Id
                probe.Parent = SoundService
                pcall(function() probe.Loaded:Wait(4) end)
                if not (probe.IsLoaded or probe.TimeLength > 0) then
                    table.remove(CancionLista, i)
                    muertas = muertas + 1
                end
                probe:Destroy()
                task.wait(0.05)
            end
            if ActualIndice > #CancionLista then ActualIndice = 1 end
            RefrescarDropdownOpciones()
            notificar(HUB_NAME, ("Listo. Canciones eliminadas: %d. Quedan: %d"):format(muertas, #CancionLista))
        end)
    end
})

Pestanas.Music:Button({
    Title = "Quitar canción actual",
    Desc = "Borra de la lista la canción seleccionada.",
    Icon = ICONO.trash_bin_trash,
    Variant = "Danger",
    Callback = function()
        if #CancionLista <= 1 then return end
        local nombre = CancionLista[ActualIndice] and CancionLista[ActualIndice].Name or "?"
        table.remove(CancionLista, ActualIndice)
        if ActualIndice > #CancionLista then ActualIndice = 1 end
        RefrescarDropdownOpciones()
        notificar(HUB_NAME, "Quitada: " .. nombre)
    end
})

Pestanas.Music:Section({ Title = "Seleccionar música", Icon = ICONO.playlist })
CancionDropdown = Pestanas.Music:Dropdown({
    Title = "Canción",
    Desc = "Elige una canción de la lista para reproducirla",
    Icon = ICONO.music_note,
    Values = (function()
        local options = {}
        for _, song in ipairs(CancionLista) do table.insert(options, OpcionEtiqueta(song)) end
        return options
    end)(),
    Callback = function(selected)
        for i, song in ipairs(CancionLista) do
            if selected == OpcionEtiqueta(song) then CargarCancion(i); break end
        end
    end,
})

Pestanas.Music:Section({ Title = "Preferencias de reproducción", Icon = ICONO.settings })
Pestanas.Music:Toggle({ Title = "Reproducción aleatoria", Desc = "Elige una canción al azar cada vez que avanza", Value = false, Callback = function(state) AleatorioAl = state end })
Pestanas.Music:Toggle({ Title = "Repetir canción", Desc = "Vuelve a reproducir la misma canción al terminar", Value = false, Callback = function(state) MusicaJugador.Looped = state end })
Pestanas.Music:Slider({ Title = "Volumen", Desc = "Ajusta qué tan fuerte suena la música", Icon = ICONO.volume_loud, Value = { Min = 0, Max = 100, Default = 50 }, Callback = function(value) MusicaJugador.Volume = value / 100 end })

Pestanas.Music:Section({ Title = "IDs de música", Icon = ICONO.playlist })
NewName, NewId = "", ""
Pestanas.Music:Input({ Title = "Nombre de la canción", Icon = ICONO.text_field, Placeholder = "Ej: Mi canción", Callback = function(value) NewName = value end })
Pestanas.Music:Input({ Title = "ID de Roblox (rbxassetid)", Icon = ICONO.hashtag, Placeholder = "Ej: 1234567890", Callback = function(value) NewId = value end })

function RefrescarDropdownOpciones()
    local options = {}
    for _, song in ipairs(CancionLista) do table.insert(options, OpcionEtiqueta(song)) end
    if CancionDropdown and CancionDropdown.Refresh then CancionDropdown:Refresh(options) end
end

function interpretarAudioId(text)
    if not text then return nil end
    local id = tostring(text):match("(%d+)")
    if id and #id >= 6 then return id end
    return nil
end

Pestanas.Music:Button({
    Title = "Probar ID",
    Desc = "Reproduce el ID escrito arriba sin guardarlo en la lista.",
    Icon = ICONO.play,
    Variant = "Secondary",
    Callback = function()
        local id = interpretarAudioId(NewId)
        if not id then notificar(HUB_NAME, "ID inválido. Pega el número o el link completo.") return end
        table.insert(CancionLista, { Name = "Prueba " .. id, Id = id })
        RefrescarDropdownOpciones()
        CargarCancion(#CancionLista)
    end,
})

Pestanas.Music:Button({
    Title = "Añadir canción",
    Desc = "Guarda el nombre e ID escritos arriba en la lista. Acepta link completo.",
    Icon = ICONO.add_circle,
    Variant = "Primary",
    Callback = function()
        local id = interpretarAudioId(NewId)
        if NewName == "" then notificar(HUB_NAME, "Escribe un nombre.") return end
        if not id then notificar(HUB_NAME, "ID inválido. Pega el número o el link completo.") return end
        for _, song in ipairs(CancionLista) do
            if song.Id == id then notificar(HUB_NAME, "Esa canción ya está en la lista.") return end
        end
        table.insert(CancionLista, { Name = NewName, Id = id })
        RefrescarDropdownOpciones()
        notificar(HUB_NAME, "Añadida: " .. NewName)
    end,
})

NINGUNO_FONDO = { Name = "Ninguno", ID = nil, Reference = "" }
ListaFondos = {}
FondosPorNombre = {}
FondosPorId = {}
SeleccionadoFondo = NINGUNO_FONDO
FondoAplicadoId = nil
SeleccionadoTema = "Dark"
FONDOS_POR_PAGINA = 40
FONDOS_MAXIMO = 5000
ARCHIVO_LISTA_FONDOS = "NubsHub_Fondos.txt"
PaginaFondos = 1
FiltroFondos = ""

function reconstruirFondos()
    ListaFondos = { NINGUNO_FONDO }
    FondosPorNombre = {}
    FondosPorId = {}
    for _, f in ipairs(FondosGuardados.Lista) do
        table.insert(ListaFondos, { Name = f.Name, ID = f.ID, Reference = fondoRef(f.ID) })
        FondosPorNombre[f.Name] = true
        FondosPorId[f.ID] = true
    end
end

function fondosFiltrados()
    local res = {}
    local q = FiltroFondos:lower()
    for i = 2, #ListaFondos do
        local f = ListaFondos[i]
        if q == "" or f.Name:lower():find(q, 1, true) or f.ID:find(q, 1, true) then
            res[#res + 1] = f
        end
    end
    return res
end

function totalPaginasFondos()
    return math.max(1, math.ceil(#fondosFiltrados() / FONDOS_POR_PAGINA))
end

function nombresFondos()
    local n = { NINGUNO_FONDO.Name }
    local lista = fondosFiltrados()
    local desde = (PaginaFondos - 1) * FONDOS_POR_PAGINA + 1
    for i = desde, math.min(desde + FONDOS_POR_PAGINA - 1, #lista) do
        n[#n + 1] = lista[i].Name
    end
    return n
end

reconstruirFondos()
for _, f in ipairs(ListaFondos) do
    if f.ID and f.ID == FondosGuardados.Seleccion then SeleccionadoFondo = f; FondoAplicadoId = f.ID end
end
-- si el fondo guardado no está en la primera página, arrancamos en la suya
if SeleccionadoFondo.ID then
    for i, f in ipairs(fondosFiltrados()) do
        if f.ID == SeleccionadoFondo.ID then PaginaFondos = math.ceil(i / FONDOS_POR_PAGINA) break end
    end
end

FondoDropdown = Pestanas.Fondos:Dropdown({
    Title = "Fondo",
    Desc = "Se muestran de 40 en 40. Usa buscar y las flechas para moverte.",
    Values = nombresFondos(),
    Value = SeleccionadoFondo.Name,
    Callback = function(Value)
        for _, fondo in ipairs(ListaFondos) do
            if fondo.Name == Value then SeleccionadoFondo = fondo; break end
        end
    end,
})

ParrafoPaginaFondos = nil
function textoPaginaFondos()
    return ("Página %d de %d  |  %d fondos"):format(PaginaFondos, totalPaginasFondos(), #fondosFiltrados())
end

function refrescarDropdownFondos()
    if PaginaFondos > totalPaginasFondos() then PaginaFondos = totalPaginasFondos() end
    if FondoDropdown and FondoDropdown.Refresh then
        pcall(function() FondoDropdown:Refresh(nombresFondos()) end)
    end
    if ParrafoPaginaFondos then
        pcall(function() ParrafoPaginaFondos:SetDesc(textoPaginaFondos()) end)
    end
end

function esFondoDelHub(imagen)
    if not imagen or imagen == "" then return false end
    if FondoAplicadoId and imagen:find(FondoAplicadoId, 1, true) then return true end
    for _, f in ipairs(ListaFondos) do
        if f.ID and imagen:find(f.ID, 1, true) then return true end
    end
    return false
end

function BuscarFondo()
    local possibleRoots = { game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui") }
    for _, root in ipairs(possibleRoots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("ImageLabel") and esFondoDelHub(obj.Image) then
                    return obj
                end
            end
        end
    end
    return nil
end

function CorregirFondoCapa(Background)
    Background.ZIndex = 0
    Background.Active = false
    local Parent = Background.Parent
    if Parent then
        for _, obj in ipairs(Parent:GetDescendants()) do
            if obj:IsA("GuiObject") and obj ~= Background then
                if obj.ZIndex <= Background.ZIndex then obj.ZIndex = Background.ZIndex + 1 end
            end
        end
    end
end

function AplicarSeleccionadoFondo()
    local quitar = (SeleccionadoFondo == NINGUNO_FONDO) or not SeleccionadoFondo.ID
    local Background = BuscarFondo()
    if Background then
        Background.Image = quitar and "" or SeleccionadoFondo.Reference
        if not quitar then CorregirFondoCapa(Background) end
        FondoAplicadoId = (not quitar) and SeleccionadoFondo.ID or FondoAplicadoId
        FondosGuardados.Seleccion = (not quitar) and SeleccionadoFondo.ID or nil
        guardarFondos()
        return true
    end
    if quitar then
        FondosGuardados.Seleccion = nil
        guardarFondos()
        return true
    end
    -- No hay ImageLabel todavía (ventana creada sin fondo): intento la API de la librería.
    local ok = pcall(function() Window:SetBackgroundImage(SeleccionadoFondo.Reference) end)
    if ok then
        FondoAplicadoId = SeleccionadoFondo.ID
        FondosGuardados.Seleccion = SeleccionadoFondo.ID
        guardarFondos()
        return true
    end
    return false
end

ParrafoPaginaFondos = Pestanas.Fondos:Paragraph({ Title = "Lista", Desc = textoPaginaFondos() })

Pestanas.Fondos:Input({
    Title = "Buscar",
    Desc = "Por nombre o por ID",
    Placeholder = "escribe y pulsa enter",
    Callback = function(v)
        FiltroFondos = tostring(v or "")
        PaginaFondos = 1
        refrescarDropdownFondos()
    end
})

Pestanas.Fondos:Button({
    Title = "Página anterior",
    Icon = ICONO.skip_previous,
    Callback = function()
        PaginaFondos = PaginaFondos - 1
        if PaginaFondos < 1 then PaginaFondos = totalPaginasFondos() end
        refrescarDropdownFondos()
    end
})

Pestanas.Fondos:Button({
    Title = "Página siguiente",
    Icon = ICONO.skip_next,
    Callback = function()
        PaginaFondos = PaginaFondos + 1
        if PaginaFondos > totalPaginasFondos() then PaginaFondos = 1 end
        refrescarDropdownFondos()
    end
})

Pestanas.Fondos:Button({
    Title = "Aplicar",
    Callback = function()
        if not AplicarSeleccionadoFondo() then
            notificar(HUB_NAME, "No se pudo aplicar. Guarda y vuelve a ejecutar el script.")
        end
    end
})

Pestanas.Fondos:Button({
    Title = "Fondo al azar",
    Desc = "Aplica uno cualquiera de toda tu lista",
    Callback = function()
        if #ListaFondos < 2 then notificar(HUB_NAME, "Todavía no tienes fondos.") return end
        SeleccionadoFondo = ListaFondos[math.random(2, #ListaFondos)]
        AplicarSeleccionadoFondo()
        notificar(HUB_NAME, "Fondo: " .. SeleccionadoFondo.Name)
    end
})

Pestanas.Fondos:Button({
    Title = "Borrar el seleccionado",
    Icon = ICONO.trash_bin_trash,
    Callback = function()
        if not SeleccionadoFondo.ID then notificar(HUB_NAME, "Elige un fondo primero.") return end
        for i, f in ipairs(FondosGuardados.Lista) do
            if f.ID == SeleccionadoFondo.ID then table.remove(FondosGuardados.Lista, i) break end
        end
        if FondosGuardados.Seleccion == SeleccionadoFondo.ID then FondosGuardados.Seleccion = nil end
        SeleccionadoFondo = NINGUNO_FONDO
        reconstruirFondos()
        refrescarDropdownFondos()
        guardarFondos()
    end
})

Pestanas.Fondos:Section({ Title = "Meter fondos", Icon = ICONO.add_circle })

-- Acepta ids sueltos, o "nombre,id" una por línea. Sirve para pegar cientos de golpe.
function importarFondos(texto)
    local nuevos, repetidos, malos = 0, 0, 0
    for linea in (texto .. "\n"):gmatch("([^\r\n]*)[\r\n]") do
        local nombre, resto = linea:match("^%s*([^,;%d][^,;]-)%s*[,;]%s*(.+)$")
        local ids = {}
        for id in (resto or linea):gmatch("%d+") do ids[#ids + 1] = id end
        for _, id in ipairs(ids) do
            if #FondosGuardados.Lista >= FONDOS_MAXIMO then
                return nuevos, repetidos, malos, true
            end
            if #id < 5 or #id > 20 then
                malos = malos + 1
            elseif FondosPorId[id] then
                repetidos = repetidos + 1
            else
                local nom = (nombre and #ids == 1) and nombre or ("Fondo " .. (#FondosGuardados.Lista + 1))
                if FondosPorNombre[nom] then nom = nom .. " " .. id:sub(-4) end
                FondosPorNombre[nom] = true
                FondosPorId[id] = true
                table.insert(FondosGuardados.Lista, { Name = nom, ID = id })
                nuevos = nuevos + 1
            end
        end
    end
    return nuevos, repetidos, malos, false
end

function terminarImportacion(nuevos, repetidos, malos, lleno)
    reconstruirFondos()
    refrescarDropdownFondos()
    local guardado = guardarFondos()
    notificar(HUB_NAME, ("Nuevos %d | repetidos %d | malos %d%s%s"):format(
        nuevos, repetidos, malos, lleno and " | lista llena" or "", guardado and "" or " | no se pudo guardar"))
end

TextoFondosPegado = ""
Pestanas.Fondos:Input({
    Title = "Pegar IDs",
    Desc = "Uno o muchos, separados por coma, espacio o salto de línea",
    Placeholder = "123456789, Mi fondo,987654321",
    Callback = function(v) TextoFondosPegado = tostring(v or "") end
})

Pestanas.Fondos:Button({
    Title = "Añadir lo pegado",
    Variant = "Primary",
    Callback = function()
        if TextoFondosPegado == "" then notificar(HUB_NAME, "No has pegado nada.") return end
        terminarImportacion(importarFondos(TextoFondosPegado))
    end
})

Pestanas.Fondos:Button({
    Title = "Cargar desde " .. ARCHIVO_LISTA_FONDOS,
    Desc = "Pon el archivo en la carpeta workspace de tu ejecutor",
    Callback = function()
        if not (isfile and readfile) or not isfile(ARCHIVO_LISTA_FONDOS) then
            notificar(HUB_NAME, "No encuentro " .. ARCHIVO_LISTA_FONDOS)
            return
        end
        local ok, texto = pcall(readfile, ARCHIVO_LISTA_FONDOS)
        if not ok then notificar(HUB_NAME, "No se pudo leer el archivo.") return end
        terminarImportacion(importarFondos(texto))
    end
})

LinkListaFondos = ""
Pestanas.Fondos:Input({
    Title = "Link de una lista",
    Desc = "Texto plano con los mismos formatos de arriba",
    Placeholder = "https://...",
    Callback = function(v) LinkListaFondos = tostring(v or "") end
})

Pestanas.Fondos:Button({
    Title = "Cargar desde el link",
    Callback = function()
        if not LinkListaFondos:match("^https?://") then notificar(HUB_NAME, "Link no válido.") return end
        local texto = httpObtenerTexto(LinkListaFondos)
        if not texto or texto == "" then notificar(HUB_NAME, "No se pudo descargar la lista.") return end
        terminarImportacion(importarFondos(texto))
    end
})

Pestanas.Fondos:Section({ Title = "Tema de la Interfaz", Icon = ICONO.palette })

HUB_TEMAS = {
    { Name = "Nubs Neon",    Accent = "#a855f7", Dialog = "#12081f", Outline = "#c084fc", Text = "#f5ebff", Placeholder = "#8b6fb0", Background = "#0b0614", Button = "#3b1d63", Icon = "#d8b4fe" },
    { Name = "Nubs Ocean",   Accent = "#0ea5e9", Dialog = "#07131f", Outline = "#38bdf8", Text = "#e8f6ff", Placeholder = "#6b8fa8", Background = "#040c14", Button = "#0c3a5c", Icon = "#7dd3fc" },
    { Name = "Nubs Blood",   Accent = "#dc2626", Dialog = "#1a0808", Outline = "#ef4444", Text = "#ffecec", Placeholder = "#a86b6b", Background = "#100404", Button = "#5c1212", Icon = "#fca5a5" },
    { Name = "Nubs Emerald", Accent = "#10b981", Dialog = "#07170f", Outline = "#34d399", Text = "#e8fff4", Placeholder = "#6ba88a", Background = "#040e09", Button = "#0b4a32", Icon = "#6ee7b7" },
    { Name = "Nubs Sunset",  Accent = "#f97316", Dialog = "#1c0f06", Outline = "#fb923c", Text = "#fff3e8", Placeholder = "#b08560", Background = "#120a04", Button = "#6b3410", Icon = "#fdba74" },
    { Name = "Nubs Pink",    Accent = "#ec4899", Dialog = "#1c0816", Outline = "#f472b6", Text = "#ffeaf5", Placeholder = "#b06b92", Background = "#12040e", Button = "#68173f", Icon = "#f9a8d4" },
    { Name = "Nubs Gold",    Accent = "#eab308", Dialog = "#191506", Outline = "#facc15", Text = "#fffbe8", Placeholder = "#a89a5a", Background = "#100d03", Button = "#5c4a0a", Icon = "#fde047" },
    { Name = "Nubs Ice",     Accent = "#67e8f9", Dialog = "#0a1619", Outline = "#a5f3fc", Text = "#effdff", Placeholder = "#6fa0a8", Background = "#050e10", Button = "#134e5a", Icon = "#cffafe" },
    { Name = "Nubs Toxic",   Accent = "#84cc16", Dialog = "#0f1706", Outline = "#a3e635", Text = "#f4ffe0", Placeholder = "#85a85a", Background = "#091003", Button = "#35520b", Icon = "#bef264" },
    { Name = "Nubs Mono",    Accent = "#e5e5e5", Dialog = "#141414", Outline = "#ffffff", Text = "#ffffff", Placeholder = "#8a8a8a", Background = "#0a0a0a", Button = "#3a3a3a", Icon = "#d4d4d4" },
}

TemaNombres = { "Dark" }
for _, t in ipairs(HUB_TEMAS) do
    local ok = pcall(function()
        WindUI:AddTheme({
            Name = t.Name,
            Accent = Color3.fromHex(t.Accent),
            Dialog = Color3.fromHex(t.Dialog),
            Outline = Color3.fromHex(t.Outline),
            Text = Color3.fromHex(t.Text),
            Placeholder = Color3.fromHex(t.Placeholder),
            Background = Color3.fromHex(t.Background),
            Button = Color3.fromHex(t.Button),
            Icon = Color3.fromHex(t.Icon),
        })
    end)
    if ok then table.insert(TemaNombres, t.Name) end
end

Pestanas.Fondos:Dropdown({
    Title = "Seleccionar Tema",
    Desc = "Cambia el tema de color de la interfaz",
    Icon = ICONO.palette,
    Values = TemaNombres,
    Value = "Dark",
    Callback = function(Value)
        SeleccionadoTema = Value
        pcall(function() WindUI:SetTheme(Value) end)
    end
})

Pestanas.Fondos:Space()
Pestanas.Fondos:Paragraph({ Title = "Nota", Desc = "Si un fondo sale en blanco o negro, el asset es privado o no es una imagen. Prueba con otro ID." })

EmoteLista = {
    { Name = "Wave", Id = "507770239", Loop = false },
    { Name = "Point", Id = "507770453", Loop = false },
    { Name = "Cheer", Id = "507770677", Loop = false },
    { Name = "Laugh", Id = "507770818", Loop = false },
    { Name = "Dance 1", Id = "507771019", Loop = true },
    { Name = "Dance 1 (B)", Id = "507771955", Loop = true },
    { Name = "Dance 1 (C)", Id = "507772104", Loop = true },
    { Name = "Dance 2", Id = "507776043", Loop = true },
    { Name = "Dance 2 (B)", Id = "507776720", Loop = true },
    { Name = "Dance 2 (C)", Id = "507776879", Loop = true },
    { Name = "Dance 3", Id = "507777268", Loop = true },
    { Name = "Dance 3 (B)", Id = "507777451", Loop = true },
    { Name = "Dance 3 (C)", Id = "507777623", Loop = true },
    { Name = "Hype Dance", Id = "3695333486", Loop = true },
    { Name = "Monkey", Id = "3333499508", Loop = true },
    { Name = "Around Town", Id = "3303391864", Loop = true },
    { Name = "Dorky", Id = "4212455378", Loop = true },
    { Name = "Line Dance", Id = "4049037604", Loop = true },
    { Name = "Side to Side", Id = "3333136415", Loop = true },
    { Name = "Baby Dance", Id = "4265725525", Loop = true },
    { Name = "Robot Dance", Id = "3338025566", Loop = true },
    { Name = "Celebrate", Id = "3994127840", Loop = true },
}

MayorPrioridad = (Enum.AnimationPriority.Action4 and Enum.AnimationPriority.Action4) or Enum.AnimationPriority.Action
ActualEmotePista = nil
SeleccionadoEmoteId = nil
SeleccionadoEmoteBucle = true
MovimientoConexiones = {}

function DetenerEmote()
    local humanoid = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.Animation and track.Animation.AnimationId ~= "" then track:Stop(0) end
        end
    end
    ActualEmotePista = nil
end

function LimpiarMovimientoConexiones()
    for _, conn in ipairs(MovimientoConexiones) do conn:Disconnect() end
    MovimientoConexiones = {}
end

function VincularMovimientoDeteccion(humanoid)
    LimpiarMovimientoConexiones()
    table.insert(MovimientoConexiones, humanoid.Running:Connect(function(speed)
        if speed > 0.1 and ActualEmotePista then DetenerEmote() end
    end))
    table.insert(MovimientoConexiones, humanoid.Jumping:Connect(function()
        if ActualEmotePista then DetenerEmote() end
    end))
    table.insert(MovimientoConexiones, humanoid.StateChanged:Connect(function(_, newState)
        if not ActualEmotePista then return end
        if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Swimming or newState == Enum.HumanoidStateType.Climbing then
            DetenerEmote()
        end
    end))
end

function ObtenerHumanoide()
    local character = jugador.Character
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

function AlPersonajeAgregado(character)
    ActualEmotePista = nil
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then VincularMovimientoDeteccion(humanoid) end
end

if jugador.Character then AlPersonajeAgregado(jugador.Character) end
jugador.CharacterAdded:Connect(AlPersonajeAgregado)

function ReproducirEmote(id, loop)
    local humanoid = ObtenerHumanoide()
    if not humanoid then return end
    if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return end
    DetenerEmote()
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then animator = Instance.new("Animator"); animator.Parent = humanoid end
    local animation = Instance.new("Animation")
    animation.AnimationId = "rbxassetid://" .. id
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    if ok and track then
        track.Priority = MayorPrioridad
        track.Looped = loop
        ActualEmotePista = track
        track:Play(0, 1, 1)
    end
end

function EmoteEtiqueta(emote) return emote.Name .. " (" .. emote.Id .. ")" end

task.wait()
Pestanas.Emotes:Section({ Title = "Emotes disponibles", Icon = ICONO.emoji_funny_circle })

EmoteDropdown = Pestanas.Emotes:Dropdown({
    Title = "Emote",
    Desc = "Elige un emote para tu personaje (requiere avatar R15)",
    Icon = ICONO.playlist,
    Values = (function()
        local options = {}
        for _, emote in ipairs(EmoteLista) do table.insert(options, EmoteEtiqueta(emote)) end
        return options
    end)(),
    Callback = function(selected)
        for _, emote in ipairs(EmoteLista) do
            if selected == EmoteEtiqueta(emote) then
                SeleccionadoEmoteId = emote.Id
                SeleccionadoEmoteBucle = emote.Loop
                break
            end
        end
    end,
})

Pestanas.Emotes:Section({ Title = "Controles", Icon = ICONO.tuning_2 })

Pestanas.Emotes:Button({ Title = "Reproducir emote", Desc = "Reproduce el emote seleccionado en tu personaje", Icon = ICONO.play_circle, Variant = "Primary", Callback = function()
    if SeleccionadoEmoteId then ReproducirEmote(SeleccionadoEmoteId, SeleccionadoEmoteBucle) end
end })
Pestanas.Emotes:Button({ Title = "Detener emote", Desc = "Detiene el emote actual", Icon = ICONO.close_circle, Variant = "Danger", Callback = function() DetenerEmote() end })

Pestanas.Emotes:Section({ Title = "IDs de emotes", Icon = ICONO.playlist })
NewEmoteName, NewEmoteId = "", ""
NuevoEmoteBucle = true
Pestanas.Emotes:Input({ Title = "Nombre del emote", Icon = ICONO.text_field, Placeholder = "Ej: Mi emote", Callback = function(value) NewEmoteName = value end })
Pestanas.Emotes:Input({ Title = "ID de Roblox (rbxassetid)", Icon = ICONO.hashtag, Placeholder = "Ej: 1234567890", Callback = function(value) NewEmoteId = value end })
Pestanas.Emotes:Toggle({ Title = "Repetir en bucle", Desc = "Actívalo solo si el emote es un baile hecho para loopearse", Value = true, Callback = function(state) NuevoEmoteBucle = state end })

function RefrescarEmoteDropdown()
    local options = {}
    for _, emote in ipairs(EmoteLista) do table.insert(options, EmoteEtiqueta(emote)) end
    if EmoteDropdown and EmoteDropdown.Refresh then EmoteDropdown:Refresh(options) end
end

Pestanas.Emotes:Button({
    Title = "Añadir emote",
    Desc = "Guarda el nombre, ID y loop en la lista",
    Icon = ICONO.add_circle,
    Variant = "Primary",
    Callback = function()
        if NewEmoteName ~= "" and NewEmoteId ~= "" then
            for _, emote in ipairs(EmoteLista) do if emote.Id == NewEmoteId then return end end
            table.insert(EmoteLista, { Name = NewEmoteName, Id = NewEmoteId, Loop = NuevoEmoteBucle })
            RefrescarEmoteDropdown()
        end
    end,
})

KORBLOX_ASSETS = {
    ["Left Leg"] = {
        id = "rbxassetid://139607673", targetBodyPart = "LeftUpperLeg",
        partsToHide = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = "rbxassetid://87998522263554",
        offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0),
    },
    ["Right Leg"] = {
        id = "rbxassetid://139607718", targetBodyPart = "RightUpperLeg",
        partsToHide = {"RightUpperLeg", "RightLowerLeg", "RightFoot"},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = "rbxassetid://135315310485417",
        offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0),
    }
}

KorbloxActivado = false
korbloxGuardadoTransparencia = {}

function adjuntarKorbloxMalla(itemName, config)
    local character = jugador.Character
    if not character then return false end
    local targetPart = character:WaitForChild(config.targetBodyPart, 2)
    if not targetPart then return false end

    local oldAsset = character:FindFirstChild("Korblox_" .. itemName:gsub("%s+", ""))
    if oldAsset then oldAsset:Destroy() end

    for _, partName in ipairs(config.partsToHide) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA("BasePart") then
            if korbloxGuardadoTransparencia[partName] == nil then
                korbloxGuardadoTransparencia[partName] = limb.Transparency
            end
            limb.Transparency = 1
        end
    end

    local success, objects = pcall(function() return game:GetObjects(config.id) end)
    if not success or not objects or #objects == 0 then return false end
    local assetModel = objects[1]
    assetModel.Name = "Korblox_" .. itemName:gsub("%s+", "")
    local mainMesh = assetModel:IsA("BasePart") and assetModel or assetModel:FindFirstChildWhichIsA("BasePart", true)
    if not mainMesh then return false end
    mainMesh.Size = mainMesh.Size * config.scale
    mainMesh.CanCollide = false
    mainMesh.CFrame = targetPart.CFrame * config.offset
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = targetPart
    weld.Part1 = mainMesh
    weld.Parent = mainMesh
    assetModel.Parent = character

    if config.audio then
        local sound = Instance.new("Sound")
        sound.SoundId = config.audio
        sound.Volume = 0.5
        sound.Parent = mainMesh
        sound:Play()
        game:GetService("Debris"):AddItem(sound, 3)
    end
    return true
end

function aplicarKorblox()
    if not KorbloxActivado then return end
    local config = KORBLOX_ASSETS["Right Leg"]
    local ok = adjuntarKorbloxMalla("Right Leg", config)
    if not ok then
        task.wait(0.2)
        adjuntarKorbloxMalla("Right Leg", config)
    end
end

function quitarKorblox()
    local character = jugador.Character
    if not character then return end
    local assetName = "Korblox_RightLeg"
    local asset = character:FindFirstChild(assetName)
    if asset then pcall(function() asset:Destroy() end) end
    for partName, orig in pairs(korbloxGuardadoTransparencia) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA("BasePart") then pcall(function() limb.Transparency = orig end) end
    end
    korbloxGuardadoTransparencia = {}
end

HEADLESS_ASSET_ID = 134082579
HeadlessActivado = false
insertadoHeadlessAccesorio = nil

function ajustarHeadlessTransparencia(enabled)
    local character = jugador.Character
    if not character then return end

    local head = character:FindFirstChild("Head")
    if head then
        head.Transparency = enabled and 1 or 0
        local faceDecal = head:FindFirstChildOfClass("Decal")
        if faceDecal then
            faceDecal.Transparency = enabled and 1 or 0
        end
    end
end

function ajustarHeadless(enabled)
    local character = jugador.Character
    if not character then return end

    if enabled then
        character:WaitForChild("Head", 2)
        ajustarHeadlessTransparencia(true)

        if insertadoHeadlessAccesorio and insertadoHeadlessAccesorio.Parent ~= character then
            insertadoHeadlessAccesorio = nil
        end
        if insertadoHeadlessAccesorio then return end

        local success, result = pcall(function()
            return game:GetObjects("rbxassetid://" .. tostring(HEADLESS_ASSET_ID))
        end)

        if success and result and #result > 0 then
            local rootModel = result[1]
            local model = nil
            if rootModel:IsA("Accessory") then
                model = rootModel
            else
                for _, descendant in ipairs(rootModel:GetDescendants()) do
                    if descendant:IsA("Accessory") then
                        model = descendant
                        break
                    end
                end
                model = model or (rootModel:IsA("Model") and rootModel or nil)
            end

            if model then
                if model:IsA("Accessory") then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    local addSuccess = humanoid and pcall(function()
                        humanoid:AddAccessory(model)
                    end)
                    if not addSuccess then
                        model.Parent = character
                    end
                else
                    model.Parent = character
                end
                insertadoHeadlessAccesorio = model
            end
        else
            warn("[Headless] Failed to load headless asset: " .. tostring(result))
        end
    else
        ajustarHeadlessTransparencia(false)
        if insertadoHeadlessAccesorio then
            insertadoHeadlessAccesorio:Destroy()
            insertadoHeadlessAccesorio = nil
        end
    end
end

jugador.CharacterAdded:Connect(function(character)
    korbloxGuardadoTransparencia = {}
    insertadoHeadlessAccesorio = nil

    if KorbloxActivado then
        task.spawn(function()
            task.wait(0.1)
            aplicarKorblox()
        end)
    end
    if HeadlessActivado then
        task.spawn(function()
            task.wait(0.1)
            ajustarHeadless(true)
        end)
    end
end)

task.wait()
Pestanas.Items:Section({ Title = "Items", Icon = ICONO.crown_star })

Pestanas.Items:Toggle({
    Title = "Aplicar Headless",
    Desc = "Headless visual",
    Value = false,
    Callback = function(v)
        HeadlessActivado = v
        if v then
            ajustarHeadless(true)
        else
            ajustarHeadless(false)
        end
    end
})

Pestanas.Items:Toggle({
    Title = "Aplicar Korblox",
    Desc = "Korblox visual",
    Value = false,
    Callback = function(v)
        KorbloxActivado = v
        if v then aplicarKorblox() else quitarKorblox() end
    end
})

task.wait()
Pestanas.Avisos:Section({ Title = "Aviso", Icon = ICONO.shield_warning })
Pestanas.Avisos:Paragraph({ Title = "El kill all sigue en fase beta, no es recomendable en sv público.", Desc = "" })
Pestanas.Avisos:Paragraph({ Title = "Si te sale ban usando kill all: apaga el modo instantáneo y baja la velocidad de recorrido a 20.", Desc = "" })

Pestanas.Avisos:Section({ Title = "Teclas", Icon = ICONO.keyboard })

Pestanas.Avisos:Keybind({
    Title = "Tecla para abrir UI",
    Value = Atajos.ToggleUI,
    Callback = function(k)
        Atajos.ToggleUI = k
        pcall(function() Window:SetToggleKey(Enum.KeyCode[k]) end)
    end
})

Pestanas.Avisos:Button({
    Title = "Resetear Tecla UI",
    Desc = "Restablece esta tecla a su valor predeterminado.",
    Callback = function()
        Atajos.ToggleUI = "RightControl"
        pcall(function() Window:SetToggleKey(Enum.KeyCode.RightControl) end)
    end
})

task.wait()
Pestanas.Guardado:Section({ Title = "Gestor de Configs", Icon = ICONO.diskette })

configCarpeta = "NubsHub_Configs_WindUI"
if isfolder and not isfolder(configCarpeta) then pcall(function() makefolder(configCarpeta) end) end

disponiblesConfigs = { "Ninguna" }
seleccionadoConfig = "Ninguna"
personalizadoConfigNombre = ""

configDropdown = Pestanas.Guardado:Dropdown({
    Title = "Seleccionar Configuración",
    Values = disponiblesConfigs,
    Value = "Ninguna",
    Callback = function(Value) seleccionadoConfig = Value end
})

function refrescarConfigs()
    local list = {}
    if listfiles then
        pcall(function()
            for _, file in ipairs(listfiles(configCarpeta)) do
                if file:match("%.json$") then
                    local name = file:match("([^/\\]+)%.json$")
                    if name then table.insert(list, name) end
                end
            end
        end)
    end
    if #list == 0 then table.insert(list, "Ninguna") end
    pcall(function()
        configDropdown:Refresh(list)
        if seleccionadoConfig == "Ninguna" or not table.find(list, seleccionadoConfig) then
            configDropdown:Select(list[1])
            seleccionadoConfig = list[1]
        end
    end)
end

Pestanas.Guardado:Button({ Title = "Actualizar Lista", Icon = ICONO.refresh, Variant = "Secondary", Callback = function() refrescarConfigs(); notificar(HUB_NAME, "Lista actualizada.") end })
Pestanas.Guardado:Input({ Title = "Nombre para Guardar", Placeholder = "Ej: Config 1, Config 2...", Icon = ICONO.text_field, Callback = function(Text) personalizadoConfigNombre = Text end })

borrarConfirmarPendiente = false
borrarConfirmarTiempo = 0

Pestanas.Guardado:Button({
    Title = "Eliminar todos los guardados",
    Desc = "Borra TODAS las configuraciones guardadas permanentemente.",
    Icon = ICONO.trash_bin_trash,
    Variant = "Danger",
    Callback = function()
        local now = os.clock()
        if borrarConfirmarPendiente and (now - borrarConfirmarTiempo) < 4 then
            borrarConfirmarPendiente = false
            if listfiles then
                pcall(function()
                    for _, file in ipairs(listfiles(configCarpeta)) do
                        if file:match("%.json$") then
                            pcall(function() delfile(file) end)
                        end
                    end
                end)
            end
            refrescarConfigs()
            notificar(HUB_NAME, "Configuraciones eliminadas.")
        else
            borrarConfirmarPendiente = true
            borrarConfirmarTiempo = now
            notificar(HUB_NAME, "¿Seguro? Presiona de nuevo para confirmar.")
        end
    end
})

function seguroCargarInterruptor(element, val)
    if not element or val == nil then return end
    pcall(function() element:Set(val) end)
end

Pestanas.Guardado:Button({
    Title = "Guardar Configuración",
    Icon = ICONO.diskette,
    Variant = "Primary",
    Callback = function()
        local finalName = personalizadoConfigNombre:gsub("[^%w%s%-]", "")
        if finalName == "" then finalName = seleccionadoConfig end
        if finalName == "" or finalName == "Ninguna" then
            notificar(HUB_NAME, "Escribe un nombre para guardar.")
            return
        end
        local path = configCarpeta .. "/" .. finalName .. ".json"
        local configData = {
            ConfigName = finalName,
            Toggles = {
                ["Auto Shoot"] = autoDisparoActivado,
                ["Auto Shoot Agresivo"] = autoDisparoAgresivoActivado,
                ["Equipar pistola"] = equiparArmaActivado,
                ["Silent Aim (Manual)"] = silenciosoPunteriaManualActivado,
                ["Silent Aim (FOV)"] = silenciosoPunteriaFOVActivado,
                ["Mostrar Círculo FOV"] = FOVVisiblePreferencia,
                ["ESP Jugadores"] = ESPActivado,
                ["ESP Glow"] = ESPAjustes.Glow,
                ["Kill All"] = BajaTodosActivado,
                ["Hitbox Activar"] = hitboxActivado,
                ["Hitbox Invisible"] = hitboxInvisible,
                ["Hitbox Grande"] = hitboxGrandeActivado,
                ["Hitbox Grande Invisible"] = hitboxGrandeInvisible,
                ["Team Check"] = equipoRevisarActivado,
                ["Headless"] = HeadlessActivado,
                ["Korblox"] = KorbloxActivado,
                ["Fly"] = vueloActivado,
                ["Speed"] = velocidadActivado,
                ["Speed Variacion"] = velocidadVariacion,
                ["Under Map"] = bajoActivado,
                ["Título Arcoíris"] = arcoirisActivado,
                ["KillAll Instant"] = MATARTODOS_INSTANTANEO_MODO,
                ["KillAll Solo Cuchillo"] = MATARTODOS_REQUERIR_CUCHILLO,
                ["KillAll Priorizar Mira"] = MATARTODOS_MIRA_PRIORIDAD,
                ["Destruir tocando"] = estructuraManualActivado
            },
            Sliders = {
                ["Tamaño del FOV"] = FOVRadio,
                ["Tamaño de Hitbox"] = hitboxTamano,
                ["Tamaño Hitbox Grande"] = hitboxGrandeTamano,
                ["Volumen Kill Sound"] = BajaSonidoVolumen,
                ["Velocidad Fly"] = vueloVelocidad,
                ["Velocidad Speed"] = velocidadValor,
                ["Under Profundidad"] = bajoProfundidad,
                ["Under Velocidad"] = bajoVelocidad,
                ["KillAll Distancia Max"] = MATARTODOS_MAX_OBJETIVO_DISTANCIA,
                ["KillAll Swing"] = MATARTODOS_GOLPE_INTERVALO,
                ["KillAll Recorrido"] = MATARTODOS_MOVER_VELOCIDAD
            },
            Colors = {
                ["Color de Hitbox"] = {R = hitboxColor.R, G = hitboxColor.G, B = hitboxColor.B},
                ["Color de Hitbox Grande"] = {R = hitboxGrandeColor.R, G = hitboxGrandeColor.G, B = hitboxGrandeColor.B},
                ["Color del ESP"] = {R = ESPColor.R, G = ESPColor.G, B = ESPColor.B}
            },
            Extras = {
                ["Parte Silent Aim"] = silenciosoPunteriaObjetivoParte,
                ["Nombre Hitbox"] = hitboxNombre,
                ["Fondo"] = SeleccionadoFondo.Name,
                ["Tema"] = SeleccionadoTema
            }
        }
        if writefile then
            local sEncode, encodedData = pcall(function() return HttpService:JSONEncode(configData) end)
            if sEncode then
                pcall(function() writefile(path, encodedData) end)
                notificar(HUB_NAME, "Guardado como: " .. finalName)
                refrescarConfigs()
                pcall(function() configDropdown:Select(finalName) end)
            else
                notificar(HUB_NAME, "Error interno al procesar los datos.")
            end
        else
            notificar(HUB_NAME, "Tu ejecutor no soporta guardar archivos.")
        end
    end
})

Pestanas.Guardado:Button({
    Title = "Cargar Configuración",
    Icon = ICONO.folder_open,
    Variant = "Primary",
    Callback = function()
        if seleccionadoConfig == "Ninguna" or seleccionadoConfig == "" then
            notificar(HUB_NAME, "No hay ninguna configuración seleccionada.")
            return
        end
        local path = configCarpeta .. "/" .. seleccionadoConfig .. ".json"
        if isfile and isfile(path) then
            local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
            if success and type(decoded) == "table" then
                if decoded.Toggles then
                    if decoded.Toggles["Auto Shoot"] ~= nil then autoDisparoActivado = decoded.Toggles["Auto Shoot"] seguroCargarInterruptor(UiElementos.TogAutoShoot, autoDisparoActivado) end
                    if decoded.Toggles["Auto Shoot Agresivo"] ~= nil then autoDisparoAgresivoActivado = decoded.Toggles["Auto Shoot Agresivo"] seguroCargarInterruptor(UiElementos.TogAutoShootAgr, autoDisparoAgresivoActivado) end
                    if decoded.Toggles["Equipar pistola"] ~= nil then equiparArmaActivado = decoded.Toggles["Equipar pistola"] seguroCargarInterruptor(UiElementos.TogEquipGun, equiparArmaActivado) end
                    if decoded.Toggles["Silent Aim (Manual)"] ~= nil then silenciosoPunteriaManualActivado = decoded.Toggles["Silent Aim (Manual)"] seguroCargarInterruptor(UiElementos.TogSilentAimManual, silenciosoPunteriaManualActivado) end
                    if decoded.Toggles["Silent Aim (FOV)"] ~= nil then silenciosoPunteriaFOVActivado = decoded.Toggles["Silent Aim (FOV)"] seguroCargarInterruptor(UiElementos.TogSilentAimFOV, silenciosoPunteriaFOVActivado) end
                    if decoded.Toggles["Mostrar Círculo FOV"] ~= nil then FOVVisiblePreferencia = decoded.Toggles["Mostrar Círculo FOV"] seguroCargarInterruptor(UiElementos.TogShowFOV, FOVVisiblePreferencia) end
                    if decoded.Toggles["ESP Jugadores"] ~= nil then ESPActivado = decoded.Toggles["ESP Jugadores"] seguroCargarInterruptor(UiElementos.TogEsp, ESPActivado) end
                    if decoded.Toggles["ESP Glow"] ~= nil then ESPAjustes.Glow = decoded.Toggles["ESP Glow"] seguroCargarInterruptor(UiElementos.TogEspGl, ESPAjustes.Glow) end
                    if decoded.Toggles["Kill All"] ~= nil then
                        BajaTodosActivado = decoded.Toggles["Kill All"]
                        seguroCargarInterruptor(UiElementos.TogKillAll, BajaTodosActivado)
                    end
                    if decoded.Toggles["Hitbox Activar"] ~= nil then hitboxActivado = decoded.Toggles["Hitbox Activar"] end
                    if decoded.Toggles["Hitbox Invisible"] ~= nil then hitboxInvisible = decoded.Toggles["Hitbox Invisible"] end
                    if decoded.Toggles["Hitbox Grande"] ~= nil then hitboxGrandeActivado = decoded.Toggles["Hitbox Grande"] end
                    if decoded.Toggles["Hitbox Grande Invisible"] ~= nil then hitboxGrandeInvisible = decoded.Toggles["Hitbox Grande Invisible"] end
                    if decoded.Toggles["Team Check"] ~= nil then equipoRevisarActivado = decoded.Toggles["Team Check"] end
                    if decoded.Toggles["Headless"] ~= nil then
                        HeadlessActivado = decoded.Toggles["Headless"]
                        if HeadlessActivado then ajustarHeadless(true) else ajustarHeadless(false) end
                    end
                    if decoded.Toggles["Korblox"] ~= nil then
                        KorbloxActivado = decoded.Toggles["Korblox"]
                        if KorbloxActivado then aplicarKorblox() else quitarKorblox() end
                    end
                    if decoded.Toggles["Título Arcoíris"] ~= nil then
                        arcoirisActivado = decoded.Toggles["Título Arcoíris"]
                        seguroCargarInterruptor(UiElementos.TogRainbow, arcoirisActivado)
                    end
                    if decoded.Toggles["KillAll Instant"] ~= nil then MATARTODOS_INSTANTANEO_MODO = decoded.Toggles["KillAll Instant"] end
                    if decoded.Toggles["KillAll Solo Cuchillo"] ~= nil then MATARTODOS_REQUERIR_CUCHILLO = decoded.Toggles["KillAll Solo Cuchillo"] end
                    if decoded.Toggles["KillAll Priorizar Mira"] ~= nil then MATARTODOS_MIRA_PRIORIDAD = decoded.Toggles["KillAll Priorizar Mira"] end
                    if decoded.Toggles["Destruir tocando"] ~= nil then
                        estructuraManualActivado = decoded.Toggles["Destruir tocando"]
                    end
                    if decoded.Toggles["Fly"] ~= nil then
                        if decoded.Toggles["Fly"] then vueloIniciar() else vueloDetener() end
                        seguroCargarInterruptor(UiElementos.TogFly, decoded.Toggles["Fly"])
                    end
                    if decoded.Toggles["Speed"] ~= nil then
                        velocidadActivado = decoded.Toggles["Speed"]
                        seguroCargarInterruptor(UiElementos.TogSpeed, velocidadActivado)
                        if not velocidadActivado then velocidadRestaurar() end
                    end
                    if decoded.Toggles["Speed Variacion"] ~= nil then velocidadVariacion = decoded.Toggles["Speed Variacion"] end
                    if decoded.Toggles["Under Map"] ~= nil then
                        if decoded.Toggles["Under Map"] then bajoIniciar() else bajoDetener() end
                        seguroCargarInterruptor(UiElementos.TogUnder, decoded.Toggles["Under Map"])
                    end
                end
                if decoded.Sliders then
                    if decoded.Sliders["Tamaño del FOV"] ~= nil then FOVRadio = decoded.Sliders["Tamaño del FOV"] seguroCargarInterruptor(UiElementos.SliFOVSize, FOVRadio) end
                    if decoded.Sliders["Tamaño de Hitbox"] ~= nil then hitboxTamano = decoded.Sliders["Tamaño de Hitbox"] end
                    if decoded.Sliders["Tamaño Hitbox Grande"] ~= nil then hitboxGrandeTamano = decoded.Sliders["Tamaño Hitbox Grande"] end
                    if decoded.Sliders["Volumen Kill Sound"] ~= nil then
                        BajaSonidoVolumen = decoded.Sliders["Volumen Kill Sound"]
                        BajaSonidoJugador.Volume = BajaSonidoVolumen
                        DisparoSonidoJugador.Volume = BajaSonidoVolumen
                        RecargaSonidoJugador.Volume = BajaSonidoVolumen
                    end
                    if decoded.Sliders["Velocidad Fly"] ~= nil then vueloVelocidad = decoded.Sliders["Velocidad Fly"] end
                    if decoded.Sliders["Velocidad Speed"] ~= nil then velocidadValor = decoded.Sliders["Velocidad Speed"] end
                    if decoded.Sliders["Under Profundidad"] ~= nil then bajoProfundidad = decoded.Sliders["Under Profundidad"] end
                    if decoded.Sliders["Under Velocidad"] ~= nil then bajoVelocidad = decoded.Sliders["Under Velocidad"] end
                    if decoded.Sliders["KillAll Distancia Max"] ~= nil then MATARTODOS_MAX_OBJETIVO_DISTANCIA = decoded.Sliders["KillAll Distancia Max"] end
                    if decoded.Sliders["KillAll Swing"] ~= nil then MATARTODOS_GOLPE_INTERVALO = decoded.Sliders["KillAll Swing"] end
                    if decoded.Sliders["KillAll Recorrido"] ~= nil then MATARTODOS_MOVER_VELOCIDAD = decoded.Sliders["KillAll Recorrido"] end
                end
                if decoded.Colors then
                    if decoded.Colors["Color de Hitbox"] then
                        hitboxColor = Color3.new(decoded.Colors["Color de Hitbox"].R, decoded.Colors["Color de Hitbox"].G, decoded.Colors["Color de Hitbox"].B)
                    end
                    if decoded.Colors["Color de Hitbox Grande"] then
                        hitboxGrandeColor = Color3.new(decoded.Colors["Color de Hitbox Grande"].R, decoded.Colors["Color de Hitbox Grande"].G, decoded.Colors["Color de Hitbox Grande"].B)
                    end
                    if decoded.Colors["Color del ESP"] then
                        local cEsp = Color3.new(decoded.Colors["Color del ESP"].R, decoded.Colors["Color del ESP"].G, decoded.Colors["Color del ESP"].B)
                        ESPColor = cEsp
                        seguroCargarInterruptor(UiElementos.ColEsp, cEsp)
                    end
                end
                if decoded.Extras then
                    if decoded.Extras["Parte Silent Aim"] then
                        silenciosoPunteriaObjetivoParte = decoded.Extras["Parte Silent Aim"]
                        if UiElementos.DropSilentAimPart then pcall(function() UiElementos.DropSilentAimPart:Select(silenciosoPunteriaObjetivoParte) end) end
                    end
                    if decoded.Extras["Nombre Hitbox"] then hitboxNombre = decoded.Extras["Nombre Hitbox"] end
                    if decoded.Extras["Fondo"] then
                        for _, fondo in ipairs(ListaFondos) do
                            if fondo.Name == decoded.Extras["Fondo"] then
                                SeleccionadoFondo = fondo
                                break
                            end
                        end
                        AplicarSeleccionadoFondo()
                    end
                    if decoded.Extras["Tema"] then
                        SeleccionadoTema = decoded.Extras["Tema"]
                        pcall(function() WindUI:SetTheme(SeleccionadoTema) end)
                    end
                end
                notificar(HUB_NAME, "'" .. seleccionadoConfig .. "' cargada con éxito.")
            else
                notificar(HUB_NAME, "Error al leer el archivo.")
            end
        else
            notificar(HUB_NAME, "La configuración no existe.")
        end
    end
})

task.spawn(function()
    task.wait(1)
    refrescarConfigs()
end)

fechaActualizacion = "22/11/2026"
cosasAgregadas = { "Descarga de la interfaz con 5 espejos y reintento automático", "Botones del fly más grandes, separados y con brillo al pulsarlos", "Punto central en los paneles para arrastrarlos sin tocar botones" }
cosasArregladas = { "El panel del fly ya no se mueve solo cuando mantienes un botón", "Botones ya no se quedan trabados si sueltas fuera del botón", "Eliminado el Noclip, era el que daba ban" }

function construirActualizacionTexto()
    local lineas = {}
    if #cosasAgregadas > 0 then
        table.insert(lineas, "<font color='#00ff80'><b>Nuevo:</b></font>")
        for _, texto in ipairs(cosasAgregadas) do table.insert(lineas, "<font color='#00ff80'>+ " .. texto .. "</font>") end
        if #cosasArregladas > 0 then table.insert(lineas, "") end
    end
    if #cosasArregladas > 0 then
        table.insert(lineas, "<font color='#f1c40f'><b>Arreglos:</b></font>")
        for _, texto in ipairs(cosasArregladas) do table.insert(lineas, "<font color='#f1c40f'>~ " .. texto .. "</font>") end
    end
    return table.concat(lineas, "\n")
end

task.wait()
Pestanas.Update:Section({ Title = "Actualizaciones", Icon = ICONO.cloud_download })

actualizacionPara = Pestanas.Update:Paragraph({
    Title = "Última actualización: " .. fechaActualizacion,
    Desc = construirActualizacionTexto()
})

notificar(HUB_NAME, "Cargado correctamente.")