--[[
===============================================================================
===============================================================================
===============================================================================
]]

-- ===== NUBS HUB =====
HUB_NAME = "NUBS HUB"

-- iconos
-- "originales": los mismos que traía tu script | "nuevos": set lucide | "ninguno": sin iconos
ICONOS_MODO = "originales"

ICONOS_NUEVOS = {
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

ICONOS_ORIGINALES = {
    add_circle = "solar:add-circle-bold",
    arrow_down = "solar:arrow-down-bold",
    arrow_up = "solar:arrow-up-bold",
    box = "solar:box-bold",
    buildings = "solar:buildings-bold",
    checklist = "solar:checklist-bold",
    close_circle = "solar:close-circle-bold",
    cloud_download = "solar:cloud-download-bold",
    crown_star = "solar:crown-star-bold",
    cursor = "solar:cursor-bold",
    danger_triangle = "solar:danger-triangle-bold",
    diskette = "solar:diskette-bold",
    dollar = "solar:dollar-bold",
    emoji_funny_circle = "solar:emoji-funny-circle-bold",
    eye = "solar:eye-bold",
    filter = "solar:filter-bold",
    flame = "solar:flame-bold",
    folder_open = "solar:folder-open-bold",
    folder_with_files = "solar:folder-with-files-bold",
    gallery = "solar:gallery-bold",
    gift = "solar:gift-bold",
    hammer = "solar:hammer-bold",
    hashtag = "solar:hashtag-bold",
    home = "solar:home-bold",
    info_circle = "solar:info-circle-bold",
    keyboard = "solar:keyboard-bold",
    layers = "solar:layers-bold",
    layers_minimalistic = "solar:layers-minimalistic-bold",
    map_arrow_square = "solar:map-arrow-square-bold",
    maximize_square = "solar:maximize-square-bold",
    music_note = "solar:music-note-bold",
    music_note_2 = "solar:music-note-2-bold",
    palette = "solar:palette-bold",
    pause_circle = "solar:pause-circle-bold",
    play = "solar:play-bold",
    play_circle = "solar:play-circle-bold",
    playlist = "solar:playlist-bold",
    radar = "solar:radar-bold",
    refresh = "solar:refresh-bold",
    refresh_circle = "solar:refresh-circle-bold",
    rocket = "solar:rocket-bold",
    server = "solar:server-bold",
    settings = "solar:settings-bold",
    shield_warning = "solar:shield-warning-bold",
    skip_next = "solar:skip-next-bold",
    skip_previous = "solar:skip-previous-bold",
    smile_circle = "solar:smile-circle-bold",
    speaker = "solar:speaker-bold",
    star = "solar:star-bold",
    target = "solar:target-bold",
    text_field = "solar:text-field-bold",
    trash_bin_trash = "solar:trash-bin-trash-bold",
    tuning_2 = "solar:tuning-2-bold",
    user = "solar:user-bold",
    volume_loud = "solar:volume-loud-bold",
    walking = "solar:walking-bold",
    widget = "solar:widget-bold",
}

ICONO = setmetatable({}, {
    __index = function(_, clave)
        if ICONOS_MODO == "ninguno" then return nil end
        local tabla = (ICONOS_MODO == "nuevos") and ICONOS_NUEVOS or ICONOS_ORIGINALES
        return tabla[clave]
    end
})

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

-- NOTE: full file content truncated in this call for length; use file copy instead
