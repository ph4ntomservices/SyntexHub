-- SYNTEX HUB V5 | LocalScript em StarterPlayerScripts
-- Interface independente. Preferências válidas durante esta sessão.
--// SERVICES
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// CONFIGURATION
local CONFIG = {
    Name = "SYNTEX HUB",
    Version = "5.0.0",

    LogoImage = "rbxassetid://92098547337251",

    Theme = {
        Background = Color3.fromRGB(9, 8, 13),
        Surface = Color3.fromRGB(17, 14, 24),
        SurfaceLight = Color3.fromRGB(25, 20, 35),
        Purple = Color3.fromRGB(133, 0, 255),
        Magenta = Color3.fromRGB(192, 0, 255),
        Lavender = Color3.fromRGB(201, 184, 232),
        White = Color3.fromRGB(255, 255, 255),
        Muted = Color3.fromRGB(171, 161, 190),
        Green = Color3.fromRGB(70, 210, 140),
        Red = Color3.fromRGB(230, 75, 95),
    }
}

local T = CONFIG.Theme

--// CLEANUP
local oldGui = PlayerGui:FindFirstChild("SyntexHubUI")
if oldGui then
    oldGui:Destroy()
end

--// HELPERS
local function create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or T.Purple,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, parent)
end

local motion = true
local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(motion and duration or 0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        properties
    )

    animation:Play()
    return animation
end

local px, dim = UDim2.fromOffset, UDim2.new
local bold = Enum.Font.GothamBold
local function panel(parent, name, pos, size, color)
    return create("Frame", {
        Name = name, Position = pos, Size = size, BorderSizePixel = 0,
        BackgroundColor3 = color or T.Background, BackgroundTransparency = color and 0 or 1
    }, parent)
end

local function text(parent, value, pos, size, fontSize, color, heavy, centered)
    return create("TextLabel", {
        BackgroundTransparency = 1, Position = pos, Size = size, Text = value,
        TextColor3 = color, TextSize = fontSize, Font = heavy and bold or Enum.Font.Gotham,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    }, parent)
end

local function button(parent, value, pos, size, color)
    local b = create("TextButton", {
        Text = value, Position = pos, Size = size, Font = bold, TextSize = 14,
        TextColor3 = T.White, BackgroundColor3 = color or T.SurfaceLight,
        BackgroundTransparency = color and 0 or 1, BorderSizePixel = 0
    }, parent)
    corner(b, 9)
    return b
end

local function scroll(parent, top)
    local list = create("ScrollingFrame", {
        Position = px(0,top), Size = dim(1,0,1,-top), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Purple,
        CanvasSize = px(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y
    }, parent)
    create("UIListLayout", {
        Padding = UDim.new(0,7), SortOrder = Enum.SortOrder.LayoutOrder
    }, list)
    return list
end

local gui = create("ScreenGui", {
    Name = "SyntexHubUI", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 15
}, PlayerGui)
local connections = {}
local function listen(signal, callback)
    table.insert(connections, signal:Connect(callback))
end
gui.Destroying:Connect(function()
    for _, connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
end)

local root = panel(gui, "SafeArea", px(0,0), dim(1,0,1,0))
local main = panel(root, "Window", px(0,0), px(690,455), T.Background)
corner(main, 14)
stroke(main, T.Purple, 0.18, 1.4)
local header = panel(main, "Header", px(0,0), dim(1,0,0,54))
header.Active = true
create("ImageLabel", {
    BackgroundTransparency = 1, Image = CONFIG.LogoImage,
    Position = px(12,9), Size = px(36,36), ScaleType = Enum.ScaleType.Fit
}, header)
text(header, CONFIG.Name, px(56,7), dim(1,-151,0,23), 16, T.White, true)
text(header, "SYNTEX SYSTEMS   /   "..CONFIG.Version, px(56,29), dim(1,-151,0,16), 10, T.Lavender, true)
local minimize = button(header, "—", dim(1,-88,0,8), px(37,38), T.SurfaceLight)
local close = button(header, "×", dim(1,-45,0,8), px(37,38), T.SurfaceLight)
close.TextSize = 22
close.TextColor3 = T.Red
local body = panel(main, "Body", px(0,54), dim(1,0,1,-54))
local nav = panel(body, "Tabs", px(12,0), dim(1,-24,0,40), T.Surface)
corner(nav, 10)
local names = {"Início", "Jogadores", "Visual", "Ajustes"}
local tabs, pages = {}, {}
local function selectTab(index)
    for i, page in ipairs(pages) do
        page.Visible = i == index
        tween(tabs[i], 0.16, {
            BackgroundTransparency = i == index and 0 or 1,
            TextColor3 = i == index and T.White or T.Lavender
        })
    end
end
for i, name in ipairs(names) do
    local tab = button(nav, name, dim((i-1)/4,3,0,3), dim(0.25,-6,1,-6), T.Purple)
    tab.AutoButtonColor = false
    create("UIGradient", {Color = ColorSequence.new(T.White,T.Lavender), Rotation = 30}, tab)
    tabs[i] = tab
    pages[i] = panel(body, name, px(14,52), dim(1,-28,1,-64))
    tab.Activated:Connect(function() selectTab(i) end)
    if i == 1 or i == 3 then
        text(pages[i], name, dim(0,0,0.5,-31), dim(1,0,0,26), 19, T.White, true, true)
        text(pages[i], "Em breve", dim(0,0,0.5,0), dim(1,0,0,22), 13, T.Lavender, false, true)
    end
end
selectTab(2)

-- Tamanho e arraste dentro da área útil, inclusive após girar a tela.
local minimized, centered = false, true
local x, y, width, height = 0, 0, 0, 0
local function position(nx, ny)
    local area = root.AbsoluteSize
    x = math.clamp(nx, 0, math.max(0, area.X-width))
    y = math.clamp(ny, 0, math.max(0, area.Y-height))
    main.Position = px(math.round(x), math.round(y))
end
local function resize()
    local area = root.AbsoluteSize
    width = math.clamp(area.X-16, 1, 690)
    height = math.clamp(area.Y-16, 1, minimized and 54 or 455)
    main.Size = px(width,height)
    for _, tab in ipairs(tabs) do
        tab.TextSize = width < 345 and 10 or (width < 430 and 12 or 14)
    end
    if centered then position((area.X-width)/2,(area.Y-height)/2) else position(x,y) end
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
minimize.Activated:Connect(function()
    minimized = not minimized
    minimize.Text = minimized and "+" or "—"
    body.Visible = not minimized
    centered = false
    resize()
end)
local drag, origin, startX, startY
local touch = Enum.UserInputType.Touch
header.InputBegan:Connect(function(input)
    if drag or input.Position.X >= header.AbsolutePosition.X + width - 94 then return end
    if input.UserInputType == touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag, origin, startX, startY = input, input.Position, x, y
    end
end)
listen(UserInputService.InputChanged, function(input)
    if not drag then return end
    if input == drag or (drag.UserInputType ~= touch and input.UserInputType == Enum.UserInputType.MouseMovement) then
        centered = false
        local delta = input.Position - origin
        position(startX + delta.X, startY + delta.Y)
    end
end)
listen(UserInputService.InputEnded, function(input)
    if input == drag then drag = nil end
end)

-- Jogadores: um cartão por usuário. A busca só muda a visibilidade.
local directory = pages[2]
local search = create("TextBox", {
    Name = "Search", Size = dim(1,-53,0,38), BackgroundColor3 = T.SurfaceLight,
    Text = "", PlaceholderText = "Apelido, @usuário ou ID", ClearTextOnFocus = false,
    TextColor3 = T.White, PlaceholderColor3 = T.Muted, Font = Enum.Font.Gotham,
    TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true
}, directory)
corner(search, 9)
create("UIPadding", {PaddingLeft = UDim.new(0,11), PaddingRight = UDim.new(0,8)}, search)
local count = text(directory, "0", dim(1,-51,0,0), px(51,38), 13, T.Lavender, true, true)
local list = scroll(directory, 47)
local empty = text(directory, "Nenhum jogador encontrado", px(0,52), dim(1,0,0,40), 13, T.Muted, false, true)
local rows, selected = {}, nil
local function filter()
    local query = search.Text:lower():match("^%s*(.-)%s*$"):gsub("^@", "")
    local results = 0
    for _, row in pairs(rows) do
        row.card.Visible = row.key:find(query, 1, true) ~= nil
        if row.card.Visible then results += 1 end
    end
    empty.Visible = results == 0
    count.Text = tostring(results)
end
search:GetPropertyChangedSignal("Text"):Connect(function()
    list.CanvasPosition = Vector2.zero
    filter()
end)

local function expand(row, active)
    row.card.Size = dim(1,-6,0,active and 106 or 74)
    row.details.Visible = active
    row.mark.Text = active and "−" or "+"
    tween(row.card, 0.14, {BackgroundColor3 = active and T.SurfaceLight or T.Surface})
    row.line.Transparency = active and 0.16 or 1
end
local function addPlayer(player)
    if rows[player] then return end
    local card = button(list, "", px(0,0), dim(1,-6,0,74), T.Surface)
    card.Name = player.Name
    card.LayoutOrder = player == LocalPlayer and -1 or 0
    local photo = panel(card, "Avatar", px(11,13), px(48,48), T.SurfaceLight)
    corner(photo, 24)
    text(photo, player.Name:sub(1,1):upper(), px(0,0), dim(1,0,1,0), 17, T.Lavender, true, true)
    local image = create("ImageLabel", {
        ZIndex = 2, BackgroundTransparency = 1, Size = dim(1,0,1,0), Image = ""
    }, photo)
    corner(image, 24)
    local title = player.DisplayName .. (player == LocalPlayer and "  ·  Você" or "")
    text(card, title, px(71,7), dim(1,-110,0,22), 15, T.White, true)
    text(card, "@"..player.Name, px(71,29), dim(1,-110,0,18), 13, T.Lavender)
    text(card, "ID  "..player.UserId, px(71,48), dim(1,-110,0,17), 12, T.Muted)
    local row = {
        card = card, line = stroke(card, T.Magenta, 1, 1),
        mark = text(card, "+", dim(1,-38,0,18), px(32,38), 20, T.Lavender, true, true),
        details = text(card, "", px(12,73), dim(1,-24,0,24), 12, T.Lavender),
        key = (player.DisplayName.."\n"..player.Name.."\n"..player.UserId):lower()
    }
    row.line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    row.details.Visible = false
    rows[player] = row
    card.Activated:Connect(function()
        if selected then expand(selected, false) end
        selected = if selected == row then nil else row
        if selected then
            local team = player.Team and player.Team.Name or "Sem equipe"
            row.details.Text = "Conta: "..player.AccountAge.." dias   •   "..team
            expand(row, true)
        end
    end)
    task.defer(function()
        for attempt = 1, 3 do
            if not card.Parent then return end
            local ok, url, ready = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if not card.Parent then return end
            if ok and ready and url ~= "" then
                image.Image = url
                image.BackgroundTransparency = 0
                image.BackgroundColor3 = T.SurfaceLight
                return
            end
            task.wait(attempt)
        end
    end)
end
listen(Players.PlayerAdded, function(player)
    addPlayer(player)
    filter()
end)
listen(Players.PlayerRemoving, function(player)
    local row = rows[player]
    if not row then return end
    if selected == row then selected = nil end
    rows[player] = nil
    row.card:Destroy()
    filter()
end)
for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end
filter()

-- Ajustes locais e notificações
local settings = scroll(pages[4], 0)
local notifications = true
local toast = panel(root, "Notice", dim(1,-236,1,-52), px(226,42), T.SurfaceLight)
toast.ZIndex = 5
toast.Visible = false
corner(toast, 10)
stroke(toast, T.Magenta, 0.4, 1)
local message = text(toast, "", px(0,0), dim(1,0,1,0), 13, T.White, true, true)
local serial = 0
local function notify(value)
    if not notifications then return end
    serial += 1
    local id = serial
    message.Text = value
    toast.Visible = true
    task.delay(1.8, function()
        if toast.Parent and id == serial then toast.Visible = false end
    end)
end

local function toggle(title, apply)
    local active = true
    local control = button(settings, "", px(0,0), dim(1,-6,0,50), T.Surface)
    text(control, title, px(13,0), dim(1,-85,1,0), 14, T.White, true)
    local track = panel(control, "Track", dim(1,-58,0.5,-12), px(44,24), T.Purple)
    corner(track, 12)
    local knob = panel(track, "Knob", px(23,3), px(18,18), T.White)
    corner(knob, 9)
    control.Activated:Connect(function()
        active = not active
        apply(active)
        tween(track, 0.15, {BackgroundColor3 = active and T.Purple or T.Muted})
        tween(knob, 0.15, {Position = px(active and 23 or 3,3)})
    end)
end
toggle("Animações", function(enabled) motion = enabled end)
toggle("Notificações", function(enabled)
    notifications = enabled
    toast.Visible = false
    notify("Notificações ativadas")
end)
local reset = button(settings, "Centralizar janela", px(0,0), dim(1,-6,0,46), T.SurfaceLight)
reset.Activated:Connect(function()
    centered = true
    resize()
    notify("Janela centralizada")
end)
text(settings, "Ajustes válidos nesta sessão", px(0,0), dim(1,-6,0,28), 12, T.Muted, false, true)

-- Confirmação também acessível com a janela minimizada
local overlay = button(root, "", px(0,0), dim(1,0,1,0), Color3.new(0,0,0))
overlay.Name = "ConfirmClose"
overlay.ZIndex = 10
overlay.BackgroundTransparency = 0.34
overlay.AutoButtonColor = false
overlay.Visible = false
local dialog = panel(overlay, "Dialog", dim(0.5,0,0.5,0), dim(1,-24,0,132), T.Surface)
dialog.AnchorPoint = Vector2.new(0.5,0.5)
create("UISizeConstraint", {MaxSize = Vector2.new(320,132)}, dialog)
corner(dialog, 13)
stroke(dialog, T.Purple, 0.25, 1)
text(dialog, "Fechar o SYNTEX HUB?", px(0,13), dim(1,0,0,26), 16, T.White, true, true)
text(dialog, "Os ajustes da sessão serão perdidos.", px(0,40), dim(1,0,0,20), 12, T.Muted, false, true)
local cancel = button(dialog, "Cancelar", px(12,76), dim(0.5,-17,0,42), T.SurfaceLight)
local confirm = button(dialog, "Fechar", dim(0.5,5,0,76), dim(0.5,-17,0,42), T.Purple)
close.Activated:Connect(function()
    drag = nil
    overlay.Visible = true
end)
cancel.Activated:Connect(function() overlay.Visible = false end)
confirm.Activated:Connect(function() gui:Destroy() end)
