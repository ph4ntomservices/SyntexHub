-- SYNTEX HUB V7 | LocalScript em StarterPlayerScripts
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
    Version = "7.0.0",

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
local bold = Enum.Font.BuilderSansBold
local function panel(parent, name, pos, size, color)
    return create("Frame", {
        Name = name, Position = pos, Size = size, BorderSizePixel = 0,
        BackgroundColor3 = color or T.Background, BackgroundTransparency = color and 0 or 1
    }, parent)
end

local function text(parent, value, pos, size, fontSize, color, heavy, centered)
    return create("TextLabel", {
        BackgroundTransparency = 1, Position = pos, Size = size, Text = value,
        TextColor3 = color, TextSize = fontSize, Font = heavy and bold or Enum.Font.BuilderSans,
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
    b.AutoButtonColor = false
    local highlight = stroke(b,T.Lavender,1,1)
    highlight.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    b.MouseEnter:Connect(function()
        if motion then tween(highlight,0.14,{Transparency=0.53}) end
    end)
    b.MouseLeave:Connect(function() tween(highlight,0.15,{Transparency=1}) end)
    b.Activated:Connect(function()
        if not motion or not b.Parent then return end
        highlight.Transparency = 0.08
        highlight.Thickness = 2
        tween(highlight,0.38,{Transparency=1,Thickness=1})
        if b.Parent:IsA("Frame") and b.Parent.Name == "SafeArea" then return end
        local pulse = b:FindFirstChild("PressScale") or Instance.new("UIScale")
        pulse.Name = "PressScale"
        pulse.Scale = 0.975
        pulse.Parent = b
        tween(pulse,0.17,{Scale=1})

    end)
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
stroke(main, T.Purple, 0.42, 1)

-- Campo de luz da SYNTEX. Os pontos são reaproveitados durante toda a sessão.
local animated, economy = true, false
local rgb = Color3.fromRGB
local function spectrum(parent, a, b, c)
    return create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, a),
            ColorSequenceKeypoint.new(0.54, b),
            ColorSequenceKeypoint.new(1, c)
        }), Rotation = 24
    }, parent)
end
local field = panel(main, "Aurora", px(1,1), dim(1,-2,1,-2), T.White)
corner(field, 14)
local aurora = spectrum(field, rgb(13,11,22), rgb(44,16,72), rgb(14,10,25))
local dust = {}
for i = 1, 32 do
    local size = i%5 == 0 and 3 or 2
    local point = panel(field, "Particle", dim((i*0.618)%1,0,0.5,0), px(size,size),
        i%3 == 0 and T.Magenta or T.Lavender)
    point.BackgroundTransparency = 0.56 + (i%4)*0.1
    dust[i] = point
end
local header = panel(main, "Header", px(0,0), dim(1,0,0,54))
header.Active = true
-- As imagens são PNGs do próprio projeto, fixados no commit da V6.
local function repoImage(target,filename,onReady)
    local register = getcustomasset or getsynasset
    if not register or not writefile then return end
    task.spawn(function()
        local ok,id = pcall(function()
            local file = "Syntex7_"..filename
            if not isfile or not isfile(file) then
                local data = game:HttpGet("https://raw.githubusercontent.com/ph4ntomservices/SyntexHub/91def9197bc602580e6bccf1fe26063ff5bfa3c4/Arquivos%20Extras/"..filename)
                assert(data:sub(1,8) == "\137PNG\r\n\26\n")
                writefile(file,data)
            end
            return register(file)
        end)
        if not ok or not id or not target.Parent then return end
        target.Image = id
        for _=1,50 do
            if not target.Parent then return end
            if target.IsLoaded then onReady() return end
            task.wait(0.1)
        end
    end)
end
local brand = text(header,CONFIG.Name,px(11,5),px(114,43),15,T.White,true,true)
local wordmark = create("ImageLabel",{
    Name="Wordmark", Image=CONFIG.LogoImage,BackgroundTransparency=1,Visible=false,
    Position=px(10,2),Size=px(116,48),ScaleType=Enum.ScaleType.Fit
},header)
wordmark:GetPropertyChangedSignal("IsLoaded"):Connect(function()
    wordmark.Visible=wordmark.IsLoaded
    brand.Visible=not wordmark.IsLoaded
end)
repoImage(wordmark,"1795183774392.png",function()
    brand.Visible=false
    wordmark.Visible=true
end)
text(header,"V"..CONFIG.Version,px(134,6),dim(1,-226,0,42),12,T.Lavender,true)
local minimize = button(header, "—", dim(1,-88,0,8), px(37,38), T.SurfaceLight)
local close = button(header, "×", dim(1,-45,0,8), px(37,38), T.SurfaceLight)
close.TextSize = 22
close.TextColor3 = T.Red
local body = panel(main, "Body", px(0,54), dim(1,0,1,-54))

-- Navegação superior com indicador móvel
local nav = panel(body, "Tabs", px(12,0), dim(1,-24,0,42), T.Background)
nav.BackgroundTransparency = 0.22
corner(nav, 10)
local names = {"Início", "Jogadores", "Visual", "Tools", "Ajustes"}
local tabs, pages, captions, icons = {}, {}, {}, {}
-- Traços nativos, sem depender de fontes de símbolos.
local paths = {
    {{2,10,10,3,18,10},{4,9,4,17,8,17,8,12,12,12,12,17,16,17,16,9}},
    {{6,3,10,3,11,6,10,9,6,9,5,6,6,3},{2,17,3,13,8,12,13,13,14,17},{14,4,16,5,16,8,14,9},{16,12,18,14,18,17}},
    {{1,10,5,5,10,4,15,5,19,10,15,15,10,16,5,15,1,10},{8,8,12,8,12,12,8,12,8,8}},
    {{6,5,1,10,6,15},{14,5,19,10,14,15},{12,3,8,17}},
    {{2,5,18,5},{2,10,18,10},{2,15,18,15},{6,3,6,7},{14,8,14,12},{8,13,8,17}}
}
local function drawIcon(parent,index)
    local box = panel(parent,"Icon",dim(0.5,-10,0,2),px(20,20))
    for _,path in ipairs(paths[index]) do
        for j=1,#path-2,2 do
            local a,b,c,d=path[j],path[j+1],path[j+2],path[j+3]
            local line=panel(box,"Line",px((a+c)/2,(b+d)/2),px(math.sqrt((c-a)^2+(d-b)^2)+1,2),T.White)
            line.AnchorPoint=Vector2.new(0.5,0.5)
            line.Rotation=math.deg(math.atan2(d-b,c-a))
        end
    end
    return box
end
local indicator = panel(nav, "Active", px(3,3), dim(0.2,-6,1,-6), T.White)
corner(indicator, 8)
spectrum(indicator, rgb(90,12,182), T.Purple, rgb(151,0,203))

local function selectTab(index)
    tween(indicator,0.19,{Position=dim((index-1)/5,3,0,3)})
    for i, page in ipairs(pages) do
        page.Visible = i == index
        tween(captions[i],0.14,{TextColor3=i == index and T.White or T.Lavender})
        if i == index then
            icons[i].Rotation = motion and -16 or 0
            tween(icons[i],0.28,{Rotation=0})
            page.Position = px(14,motion and 63 or 54)
            tween(page,0.22,{Position=px(14,54)})
        end
    end
end
for i,name in ipairs(names) do
    local tab = button(nav,"",dim((i-1)/5,0,0,0),dim(0.2,0,1,0))
    tab.ZIndex = 2
    icons[i]=drawIcon(tab,i)
    captions[i]=text(tab,name,dim(0,0,0,21),dim(1,0,0,19),12,T.White,true,true)
    tabs[i] = tab
    pages[i] = panel(body,name,px(14,54),dim(1,-28,1,-66))
    tab.Activated:Connect(function() selectTab(i) end)
end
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
    width = math.clamp(area.X-16, 1, 726)
    height = math.clamp(area.Y-16, 1, minimized and 54 or 490)
    main.Size = px(width,height)
    for i,caption in ipairs(captions) do
        caption.TextSize = width < 400 and 11 or 13
        caption.Text = i==2 and width<375 and "Pessoas" or names[i]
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


-- Início: perfil, status do servidor e acesso à lista
local home = scroll(pages[1],0)
local function surface(parent,name,h)
    local card = panel(parent,name,px(0,0),dim(1,-6,0,h),T.Surface)
    card.BackgroundTransparency = 0.09
    corner(card,12)
    return card
end
local hero = surface(home,"Syntex",126)
hero.BackgroundColor3 = T.White
hero.BackgroundTransparency = 0
local shine = spectrum(hero,rgb(22,15,41),rgb(56,15,102),rgb(139,0,215))
-- Emblema X com duas faixas diagonais e trilhas paralelas
local emblem = panel(hero,"X",dim(1,-62,0.5,0),px(96,96))
emblem.AnchorPoint = Vector2.new(0.5,0.5)
for _,direction in ipairs({-1,1}) do
    for j=0,2 do
        local band = panel(emblem,"Beam",dim(0.5,(j-1)*9,0.5,0),px(j==1 and 8 or 2,94),T.White)
        band.AnchorPoint = Vector2.new(0.5,0.5)
        band.Rotation = direction*36
        band.BackgroundTransparency = j==1 and 0.14 or 0.6
        corner(band,4)
    end
end
text(hero,"SYNTEX SYSTEMS",px(16,17),dim(1,-121,0,18),11,T.Lavender,true)
text(hero,"SYNTEX HUB",px(15,37),dim(1,-118,0,38),24,T.White,true)
local art = create("ImageLabel",{
    Name="SyntexHub",Image="",Visible=false,BackgroundTransparency=1,
    Position=dim(1,-115,0,9),Size=px(108,108),ScaleType=Enum.ScaleType.Fit
},hero)
corner(art,14)
repoImage(art,"file_000000002774820e87bfd80f29e8e44e.png",function()
    emblem.Visible=false
    art.Visible=true
end)
local online = text(hero,"",px(17,82),dim(1,-121,0,23),13,T.White)
local profile = surface(home,"LocalProfile",76)
local portrait = create("ImageLabel", {
    BackgroundColor3=T.SurfaceLight,Position=px(12,12),Size=px(52,52),Image=""
},profile)
corner(portrait,26)
stroke(portrait,T.Magenta,0.3,1)
text(profile,LocalPlayer.DisplayName,px(76,11),dim(1,-88,0,23),16,T.White,true)
text(profile,"@"..LocalPlayer.Name.."   /   "..LocalPlayer.UserId,px(76,37),dim(1,-88,0,22),12,T.Lavender)
local shortcuts = panel(home,"Shortcuts",px(0,0),dim(1,-6,0,45))
local openPlayers = button(shortcuts,"Ver jogadores",px(0,0),dim(0.5,-4,1,0),T.Purple)
local openStyle = button(shortcuts,"Personalizar",dim(0.5,4,0,0),dim(0.5,-4,1,0),T.SurfaceLight)
openPlayers.Activated:Connect(function() selectTab(2) end)
openStyle.Activated:Connect(function() selectTab(3) end)
local server = surface(home,"Server",68)
text(server,"SERVIDOR",px(14,9),dim(1,-28,0,18),11,T.Lavender,true)
text(server,"Place ID  "..game.PlaceId.."    /    "..("Limite: "..Players.MaxPlayers),
    px(14,29),dim(1,-28,0,25),13,T.White)

-- Um relógio para toda a composição, sem atualizações quando minimizada.
local elapsed, pending = 0, 0
local function paint(t)
    aurora.Offset = Vector2.new(0.22*math.sin(t*0.42),0.13*math.cos(t*0.35))
    shine.Offset = Vector2.new(0.16*math.cos(t*0.63),0)
    if art.Visible then art.Position = dim(1,-115,0,9+3*math.sin(t*1.3)) end
    emblem.Rotation = 4*math.sin(t*0.82)
    for i,point in ipairs(dust) do
        local u = (i*0.618 + t*0.013)%1
        local v = 0.5 + 0.30*math.sin(u*6.28+t*0.51+i*0.38) + 0.12*math.sin(t*0.7+i)
        point.Position = dim(0.02+0.95*u,0,v,0)
    end
end
paint(0)
listen(game:GetService("RunService").Heartbeat,function(dt)
    if minimized or not animated or economy or not motion then return end
    pending += dt
    if pending < 1/24 then return end
    elapsed += math.min(pending,0.12)
    pending = 0
    paint(elapsed)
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
local alphabetical = true
local function sortRows()
    local ordered = {}
    for player in pairs(rows) do table.insert(ordered, player) end
    table.sort(ordered,function(a,b)
        if alphabetical then return a.Name:lower() < b.Name:lower() end
        return a.UserId < b.UserId
    end)
    for i,player in ipairs(ordered) do
        rows[player].card.LayoutOrder = player == LocalPlayer and -1 or i
    end
    online.Text = #ordered.." / "..Players.MaxPlayers.." online"
end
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
    row.mark.Rotation=motion and -60 or 0
    tween(row.mark,0.18,{Rotation=0})
    row.mark.Text = active and "−" or "+"
    tween(row.card, 0.14, {BackgroundColor3 = active and T.SurfaceLight or T.Surface})
    row.line.Transparency = active and 0.16 or 1
end
local function addPlayer(player)
    if rows[player] then return end
    local card = button(list, "", px(0,0), dim(1,-6,0,74), T.Surface)
    card.Name = player.Name
    card.BackgroundTransparency = 0.1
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
                if player == LocalPlayer then portrait.Image = url end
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
    sortRows()
    filter()
end)
listen(Players.PlayerRemoving, function(player)
    local row = rows[player]
    if not row then return end
    if selected == row then selected = nil end
    rows[player] = nil
    row.card:Destroy()
    sortRows()
    filter()
end)
for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end
sortRows()
filter()

-- Ajustes locais e notificações
local settings = scroll(pages[5], 0)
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
    toast.Position=dim(1,-236,1,-42)
    tween(toast,0.2,{Position=dim(1,-236,1,-52)})
    task.delay(1.8, function()
        if toast.Parent and id == serial then toast.Visible = false end
    end)
end


-- Seções recolhíveis e controles configuráveis nesta sessão
local visual = scroll(pages[3],0)
local function group(parent,title)
    local head = button(parent,"",px(0,0),dim(1,-6,0,40),T.SurfaceLight)
    text(head,title,px(12,0),dim(1,-56,1,0),13,T.Lavender,true)
    local sign = text(head,"−",dim(1,-36,0,0),px(30,40),18,T.White,true,true)
    local container = panel(parent,title,px(0,0),dim(1,0,0,0))
    container.AutomaticSize = Enum.AutomaticSize.Y
    create("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},container)
    head.Activated:Connect(function()
        container.Visible = not container.Visible
        sign.Text = container.Visible and "−" or "+"
    end)
    return container
end
local function toggle(parent,title,initial,apply)
    local active = initial
    local control = button(parent,"",px(0,0),dim(1,-6,0,48),T.Surface)
    control.Name = title
    text(control,title,px(13,0),dim(1,-85,1,0),14,T.White,true)
    local track = panel(control,"Track",dim(1,-58,0.5,-12),px(44,24),active and T.Purple or T.Muted)
    corner(track,12)
    local knob = panel(track,"Knob",px(active and 23 or 3,3),px(18,18),T.White)
    corner(knob,9)
    control.Activated:Connect(function()
        active = not active
        apply(active)
        tween(track,0.15,{BackgroundColor3=active and T.Purple or T.Muted})
        tween(knob,0.15,{Position=px(active and 23 or 3,3)})
    end)
end
local style = group(visual,"Fundo da SYNTEX")
toggle(style,"Fundo animado",true,function(on) animated = on end)
toggle(style,"Partículas",true,function(on)
    for _,point in ipairs(dust) do point.Visible = on end
end)
local palettes = {
    {"Violeta",rgb(56,15,102),rgb(139,0,215)},
    {"Magenta",rgb(80,9,97),T.Magenta},
    {"Lavanda",rgb(51,34,89),rgb(135,98,195)}
}
local palette = 1
local cycle = button(style,"Cor do fundo  ·  Violeta",px(0,0),dim(1,-6,0,46),T.Surface)
cycle.Activated:Connect(function()
    palette = palette % #palettes + 1
    local item = palettes[palette]
    cycle.Text = "Cor do fundo  ·  "..item[1]
    shine.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,rgb(22,15,41)),
        ColorSequenceKeypoint.new(0.54,item[2]),
        ColorSequenceKeypoint.new(1,item[3])
    })
    aurora.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,rgb(13,11,22)),
        ColorSequenceKeypoint.new(0.54,item[2]:Lerp(T.Background,0.46)),
        ColorSequenceKeypoint.new(1,rgb(14,10,25))
    })
end)
local effects = group(visual,"Movimento")
toggle(effects,"Animações",true,function(on) motion = on end)
toggle(effects,"Modo econômico",false,function(on)
    economy = on
    notify(on and "Fundo pausado" or "Modo econômico desligado")
end)
local hint = text(effects,"O modo econômico pausa o fundo. Desligar animações também remove as transições.",
    px(0,0),dim(1,-10,0,55),12,T.Lavender)
hint.TextWrapped = true
hint.TextTruncate = Enum.TextTruncate.None
local preferences = group(settings,"Preferências")
toggle(preferences,"Notificações",true,function(on)
    notifications = on
    toast.Visible = false
    notify("Notificações ativadas")
end)
toggle(preferences,"Ordenar por nome",true,function(on)
    alphabetical = on
    sortRows()
    notify(on and "Ordem alfabética" or "Ordem por ID")
end)
local reset = button(preferences, "Centralizar janela", px(0,0), dim(1,-6,0,46), T.SurfaceLight)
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
    dialog.Position=dim(0.5,0,0.5,14)
    tween(dialog,0.2,{Position=dim(0.5,0,0.5,0)})
end)
cancel.Activated:Connect(function() overlay.Visible = false end)
confirm.Activated:Connect(function() gui:Destroy() end)

-- Ferramentas locais. Restaura apenas os valores ainda controlados por esta sessão.
local toolsPage = scroll(pages[4],0)
local lighting = game:GetService("Lighting")
local changes = {}
local function setLocal(object,key,value)
    if not object then return end
    local record = changes[object] or {}
    changes[object] = record
    if not record[key] then record[key]={before=object[key]} end
    object[key]=value
    record[key].last=object[key]
end
local filterFX = create("ColorCorrectionEffect",{Name="Syntex7Filter",Enabled=false},lighting)
local filterIndex = 1
local filters = {
    {"Original",0,0},{"Vívido",0.32,0.10},{"Cinema",-0.22,0.17},{"Monocromático",-1,0.06}
}
local filterButton
local function restore()
    filterIndex=1
    filterFX.Enabled=false
    if filterButton and filterButton.Parent then filterButton.Text="Filtro  ·  Original" end
    for object,record in pairs(changes) do
        for key,entry in pairs(record) do
            pcall(function()
                if object[key]==entry.last then object[key]=entry.before end
            end)
        end
    end
    table.clear(changes)
end
gui.Destroying:Connect(function() restore() filterFX:Destroy() end)
local function action(parent,title,callback)
    local b=button(parent,title,px(0,0),dim(1,-6,0,44),T.Surface)
    b.Activated:Connect(function()
        local ok=pcall(callback,b)
        if not ok then notify("Indisponível nesta experiência") end
    end)
    return b
end
local refreshers={}
local function stepper(parent,title,read,write,step,low,high)
    local row=surface(parent,title,48)
    local value=text(row,"",px(12,0),dim(1,-106,1,0),13,T.White,true)
    local function refresh()
        local n=read()
        value.Text=title.."   "..(n and tostring(math.round(n*10)/10) or "—")
    end
    table.insert(refreshers,refresh)
    refresh()
    for i,sign in ipairs({-1,1}) do
        local key=button(row,sign==1 and "+" or "−",dim(1,-92+(i-1)*45,0,4),px(41,40),T.SurfaceLight)
        key.TextSize=19
        key.Activated:Connect(function()
            local n=read()
            if not n then notify("Aguarde a câmera") return end
            write(math.clamp(n+step*sign,low,high))
            refresh()
        end)
    end
end
local cameraGroup=group(toolsPage,"Câmera e ambiente")
action(cameraGroup,"Restaurar câmera e iluminação",function()
    restore()
    for _,refresh in ipairs(refreshers) do refresh() end
    notify("Ajustes restaurados")
end)
stepper(cameraGroup,"Campo de visão",function()
    return workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView
end,function(v) setLocal(workspace.CurrentCamera,"FieldOfView",v) end,5,30,120)
stepper(cameraGroup,"Zoom máximo",function() return LocalPlayer.CameraMaxZoomDistance end,
    function(v) setLocal(LocalPlayer,"CameraMaxZoomDistance",math.max(v,LocalPlayer.CameraMinZoomDistance)) end,10,1,400)
action(cameraGroup,"Alternar 1ª / 3ª pessoa",function()
    local first=LocalPlayer.CameraMode~=Enum.CameraMode.LockFirstPerson
    setLocal(LocalPlayer,"CameraMode",first and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic)
    notify(first and "Primeira pessoa" or "Câmera livre")
end)
stepper(cameraGroup,"Horário",function() return lighting.ClockTime end,
    function(v) setLocal(lighting,"ClockTime",v) end,1,0,23.9)
stepper(cameraGroup,"Exposição",function() return lighting.ExposureCompensation end,
    function(v) setLocal(lighting,"ExposureCompensation",v) end,0.2,-2,2)
stepper(cameraGroup,"Brilho",function() return lighting.Brightness end,
    function(v) setLocal(lighting,"Brightness",v) end,0.5,0,8)
action(cameraGroup,"Alternar sombras",function()
    setLocal(lighting,"GlobalShadows",not lighting.GlobalShadows)
    notify(lighting.GlobalShadows and "Sombras ativadas" or "Sombras desativadas")
end)

filterButton=action(cameraGroup,"Filtro  ·  Original",function(b)
    filterIndex=filterIndex%#filters+1
    local preset=filters[filterIndex]
    b.Text="Filtro  ·  "..preset[1]
    filterFX.Saturation=preset[2]
    filterFX.Contrast=preset[3]
    filterFX.Enabled=filterIndex~=1
end)
local statsGroup=group(toolsPage,"Desempenho e sessão")
local statsPanel=surface(statsGroup,"Monitor",85)
local metrics=text(statsPanel,"Medindo FPS…",px(12,6),dim(1,-20,0,23),14,T.White,true)
local coords=text(statsPanel,"",px(12,31),dim(1,-20,0,21),12,T.Lavender)
local duration=text(statsPanel,"",px(12,54),dim(1,-20,0,21),12,T.Muted)
local hud=panel(root,"HUD",px(6,6),px(184,29),T.Background)
hud.Visible=false
hud.BackgroundTransparency=0.14
corner(hud,8)
local hudText=text(hud,"Medindo…",px(0,0),dim(1,0,1,0),12,T.Lavender,true,true)
toggle(statsGroup,"Mostrar FPS e ping",false,function(on) hud.Visible=on end)
local function rootPart()
    local character=LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end
local function copy(value)
    if setclipboard and pcall(setclipboard,tostring(value)) then notify("Copiado") else notify("Cópia indisponível") end
end
action(statsGroup,"Copiar CFrame atual",function()
    local part=rootPart()
    if not part then notify("Aguarde o personagem") return end
    copy("CFrame.new("..tostring(part.CFrame)..")")
end)
action(statsGroup,"Copiar Place ID",function() copy(game.PlaceId) end)
action(statsGroup,"Copiar ID do servidor",function()
    if game.JobId=="" then notify("Servidor sem ID") return end
    copy(game.JobId)
end)
action(statsGroup,"Copiar ID do jogador selecionado",function()
    for player,row in pairs(rows) do
        if row==selected then copy(player.UserId) return end
    end
    notify("Abra um perfil em Jogadores")
end)
local clockGroup=group(toolsPage,"Cronômetro")
local watch=text(clockGroup,"00:00:00",px(0,0),dim(1,-6,0,42),22,T.Lavender,true,true)
local running,seconds,total,frames,span=false,0,0,0,0
local function formatTime(n)
    return string.format("%02d:%02d:%02d",math.floor(n/3600),math.floor(n/60)%60,math.floor(n)%60)
end
action(clockGroup,"Iniciar / pausar",function(b)
    running=not running
    b.Text=running and "Pausar" or "Continuar"
end)
action(clockGroup,"Zerar",function() seconds=0 watch.Text=formatTime(0) end)
listen(game:GetService("RunService").RenderStepped,function(dt)
    total+=dt
    if running then seconds+=dt end
    span+=dt
    frames+=1
    if span<0.5 then return end
    local fps=math.round(frames/span)
    span,frames=0,0
    if not hud.Visible and (minimized or not pages[4].Visible) then return end
    local ok,ping=pcall(function() return math.round(LocalPlayer:GetNetworkPing()*1000) end)
    metrics.Text=fps.." FPS    /    "..(ok and ping.." ms" or "— ms")
    hudText.Text=metrics.Text
    watch.Text=formatTime(seconds)
    duration.Text="Sessão SYNTEX   "..formatTime(total)
    local part=rootPart()
    coords.Text=part and string.format("X %.1f   Y %.1f   Z %.1f",part.Position.X,part.Position.Y,part.Position.Z) or "Aguardando personagem"
end)
listen(UserInputService.InputBegan,function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.RightControl and not overlay.Visible then
        minimized=not minimized
        minimize.Text=minimized and "+" or "—"
        body.Visible=not minimized
        centered=false
        resize()
    end
end)

selectTab(1)
