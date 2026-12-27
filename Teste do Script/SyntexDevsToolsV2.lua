-- SYNTEX DEVS TOOLS 2.1 | cliente local ou instalação na Command Bar do Studio em Edit.
local run=game:GetService("RunService")
local source=[==[
local studio=game:GetService("RunService"):IsStudio()
-- SYNTEX DEVS TOOLS V2 | LocalScript em StarterPlayerScripts
-- Interface independente. Preferências válidas durante esta sessão.
--// SERVICES
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// CONFIGURATION
local CONFIG = {
    Name = "SYNTEX DEVS TOOLS",
    Version = "2.1.0",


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
local oldGui = PlayerGui:FindFirstChild("SyntexDevsToolsUI")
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
    Name = "SyntexDevsToolsUI", ResetOnSpawn = false,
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

local badge=panel(header,"Dev",px(12,9),px(36,36),T.White)
corner(badge,10)
spectrum(badge,T.Purple,T.Magenta,T.Purple)
text(badge,"</>",px(0,0),dim(1,0,1,0),17,T.White,true,true)
local title=text(header,CONFIG.Name,px(56,7),dim(1,-148,0,22),15,T.White,true)
text(header,(studio and "STUDIO" or "LOCAL").."   /   V"..CONFIG.Version,px(56,28),dim(1,-148,0,18),11,T.Lavender,true)
local minimize = button(header, "—", dim(1,-88,0,8), px(37,38), T.SurfaceLight)
local close = button(header, "×", dim(1,-45,0,8), px(37,38), T.SurfaceLight)
close.TextSize = 22
close.TextColor3 = T.Red
local body = panel(main, "Body", px(0,54), dim(1,0,1,-54))

-- Navegação superior com indicador móvel
local nav = panel(body, "Tabs", px(12,0), dim(1,-24,0,42), T.Background)
nav.BackgroundTransparency = 0.22
corner(nav, 10)
local names={"Servidor","Info","Itens","Map/3D","Construir","Console","Arquivos"}
local icons,captions,pages,tabs={},{},{},{}
-- Lucide / Feather. Catálogo: github.com/Misharuz/lucide-roblox-reborn
local ids={"128053133902410","124055499830295","80294292000951","103231880818206","121261473448773","119664314241801","114857474261260"}
local function drawIcon(parent,index)
    local box=panel(parent,"Icon",dim(0.5,-10,0,2),px(20,20))
    local alt=text(box,tostring(index),px(0,0),dim(1,0,1,0),13,T.Lavender,true,true)
    local icon=create("ImageLabel",{Size=dim(1,0,1,0),BackgroundTransparency=1,
        Image="rbxthumb://type=Asset&id="..ids[index].."&w=420&h=420"},box)
    local function loaded() alt.Visible=not icon.IsLoaded end
    icon:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
    loaded()
    return box
end
local active=1
local refresh={}
local function tabPos(i)
    local compact=main.Size.X.Offset<550
    local columns=compact and 4 or 7
    return dim(((i-1)%columns)/columns,0,0,math.floor((i-1)/columns)*42)
end
local indicator = panel(nav, "Active", px(3,3), dim(1/7,-6,0,36), T.White)
corner(indicator, 8)
spectrum(indicator, rgb(90,12,182), T.Purple, rgb(151,0,203))

local function selectTab(index)
    active=index
    tween(indicator,0.19,{Position=tabPos(index)+px(3,3)})
    local top=main.Size.X.Offset<550 and 96 or 54
    for i, page in ipairs(pages) do
        page.Visible = i == index
        tween(captions[i],0.14,{TextColor3=i == index and T.White or T.Lavender})
        if i == index then
            icons[i].Rotation = motion and -16 or 0
            tween(icons[i],0.28,{Rotation=0})
            page.Position = px(14,motion and top+9 or top)
            tween(page,0.22,{Position=px(14,top)})
        end
    end
    if refresh[index] then refresh[index]() end
end
for i,name in ipairs(names) do
    local tab = button(nav,"",tabPos(i),dim(1/7,0,0,42))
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
    title.TextSize = width<330 and 12 or 15
    main.Size = px(width,height)
    if minimized then return position(x,y) end
    local cols=width<550 and 4 or 7
    local top=cols==4 and 96 or 54
    nav.Size=dim(1,-24,0,top-12)
    indicator.Size=dim(1/cols,-6,0,36)
    indicator.Position=tabPos(active)+px(3,3)
    for i,caption in ipairs(captions) do
        tabs[i].Position=tabPos(i)
        tabs[i].Size=dim(1/cols,0,0,42)
        pages[i].Position=px(14,top)
        pages[i].Size=dim(1,-28,1,-top-12)
        caption.TextSize = width < 580 and 11 or 13
        caption.Text = names[i]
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


-- Um relógio para toda a composição, sem atualizações quando minimizada.
local elapsed, pending = 0, 0
local function paint(t)
    aurora.Offset = Vector2.new(0.22*math.sin(t*0.42),0.13*math.cos(t*0.35))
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
text(dialog, "Fechar o SYNTEX DEVS TOOLS?", px(0,13), dim(1,0,0,26), 16, T.White, true, true)
text(dialog, "Encerrar as ferramentas?", px(0,40), dim(1,0,0,20), 12, T.Muted, false, true)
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


local Http=game:GetService("HttpService")
local bus=studio and game.ReplicatedStorage:WaitForChild("SyntexStudioV2",6) or nil
-- Apenas os arquivos JSON da própria ferramenta.
local base="SyntexDevsTools"
local disk=false
if not studio and makefolder and isfolder and writefile and readfile and listfiles then
    disk=pcall(function()
        for _,path in ipairs({base,base.."/Builds",base.."/Config"}) do
            if not isfolder(path) then makefolder(path) end
            assert(isfolder(path))
        end
    end)
end
local function allowed(key)
    return key=="Config/interface.json" or (#key<=48 and key:match("^Builds/[%w_%-]+%.json$")~=nil)
end
local function readLocal()
    local out={}
    if not disk then return out end
    local function read(key)
        if not allowed(key) then return end
        local ok,data=pcall(readfile,base.."/"..key)
        if ok and type(data)=="string" and #data<=60000 then out[key]=data end
    end
    read("Config/interface.json")
    local ok,entries=pcall(listfiles,base.."/Builds")
    if ok and type(entries)=="table" then
        for _,path in ipairs(entries) do
            local name=path:gsub("\\","/"):match("([^/]+)$")
            if name then read("Builds/"..name) end
        end
    end
    return out
end
local function writeLocal(key,raw)
    if not disk or not allowed(key) or #raw>60000 then return false end
    local path=base.."/"..key
    local ok=pcall(function()
        writefile(path,raw)
        assert(readfile(path)==raw)
    end)
    return ok
end
local views={}
for i,page in ipairs(pages) do views[i]=scroll(page,0) end
local function clear(view)
    for _,c in ipairs(view:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
end
local function label(view,value,color)
    local l=text(view,value,px(0,0),dim(1,-10,0,26),13,color or T.Lavender,true)
    l.TextWrapped=true
    l.TextTruncate=Enum.TextTruncate.None
    l.AutomaticSize=Enum.AutomaticSize.Y
    return l
end
local function action(view,value,cb)
    local b=button(view,value,px(0,0),dim(1,-8,0,42),T.SurfaceLight)
    b.TextWrapped=true
    b.Activated:Connect(cb)
    return b
end
local function input(view,hint,value,h)
    local b=create("TextBox",{Size=dim(1,-8,0,h or 42),Text=value or "",PlaceholderText=hint,
        Font=Enum.Font.Code,TextSize=13,ClearTextOnFocus=false,TextColor3=T.White,
        BackgroundColor3=T.Surface,MultiLine=h~=nil,TextWrapped=h~=nil,
        TextXAlignment=Enum.TextXAlignment.Left,ClipsDescendants=true},view)
    corner(b,8)
    create("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},b)
    return b
end
local function selectable(view,key,value)
    label(view,key)
    local box=input(view,"",tostring(value))
    box.Focused:Connect(function()
        if not studio and setclipboard and pcall(setclipboard,tostring(value)) then box.PlaceholderText="Copiado" end
        task.defer(function()
        if box.Parent then box.CursorPosition=#box.Text+1 box.SelectionStart=1 end
    end) end)
    box.FocusLost:Connect(function() box.Text=tostring(value) end)
end
local status=text(root,"",dim(0.5,0,1,-55),dim(0.92,0,0,44),14,T.White,true,true)
status.AnchorPoint=Vector2.new(0.5,0)
status.BackgroundColor3=T.Purple
status.BackgroundTransparency=0.06
status.TextWrapped=true
status.ZIndex=15
status.Visible=false
corner(status,10)
local revision=0
local function note(value)
    revision+=1
    local id=revision
    status.Text=tostring(value)
    status.Visible=true
    task.delay(3,function() if status.Parent and id==revision then status.Visible=false end end)
end
local function request(...)
    if not bus then return nil end
    local ok,result=pcall(bus.InvokeServer,bus,...)
    if ok then return result end
end

local server,info,items,map,build,console,files=table.unpack(views)
refresh[1]=function()
    clear(server)
    local players=Players:GetPlayers()
    label(server,("SERVIDOR    /    %d de %d jogadores"):format(#players,Players.MaxPlayers),T.White)
    selectable(server,"Game ID • universo",game.GameId)
    selectable(server,"Place ID • lugar",game.PlaceId)
    selectable(server,"Job ID • servidor",game.JobId~="" and game.JobId or "Teste local")
    label(server,"JOGADORES    /    toque no ID para selecionar")
    table.sort(players,function(a,b) return a.Name:lower()<b.Name:lower() end)
    for _,p in ipairs(players) do
        selectable(server,p.DisplayName.."  @"..p.Name.."  •  "..(p.Team and p.Team.Name or "Sem equipe"),p.UserId)
    end
end
local function playersChanged()
    task.defer(function() if gui.Parent and active==1 then refresh[1]() end end)
end
listen(Players.PlayerAdded,playersChanged)
listen(Players.PlayerRemoving,playersChanged)

local logs={}
local function redraw()
    clear(console)
    label(console,"ÚLTIMOS 100 EVENTOS   /   UTC")
    action(console,"Limpar painel local",function() table.clear(logs) redraw() end)
    for i=#logs,1,-1 do label(console,logs[i],T.White) end
end
local function log(line)
    table.insert(logs,line)
    if #logs>100 then table.remove(logs,1) end
    if active==6 then redraw() end
end
refresh[6]=redraw
if bus then
    logs=request("history") or {}
    listen(bus.Events.OnClientEvent,log)
else
    local function event(value)
        log(os.date("!%H:%M:%S").." UTC  "..value)
    end
    event("Modo local • eventos visíveis no cliente")
    listen(Players.PlayerAdded,function(p) event("Entrou: "..p.Name) end)
    listen(Players.PlayerRemoving,function(p) event("Saiu: "..p.Name) end)
    local function monitorCharacter(c)
        local h=c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid",5)
        if h and gui.Parent then listen(h.Died,function() event("Seu personagem morreu") end) end
    end
    local function monitorBag(bag)
        if not bag:IsA("Backpack") then return end
        local function change(t,verb)
            if not t:IsA("Tool") then return end
            event(verb..t.Name)
            if active==3 then task.defer(function() if gui.Parent and active==3 then refresh[3]() end end) end
        end
        listen(bag.ChildAdded,function(t) change(t,"Entrada na mochila: ") end)
        listen(bag.ChildRemoved,function(t) change(t,"Saída da mochila: ") end)
    end
    listen(LocalPlayer.CharacterAdded,monitorCharacter)
    listen(LocalPlayer.ChildAdded,monitorBag)
    if LocalPlayer.Character then task.spawn(monitorCharacter,LocalPlayer.Character) end
    local bag=LocalPlayer:FindFirstChildOfClass("Backpack")
    if bag then monitorBag(bag) end
end

refresh[3]=function()
    clear(items)
    label(items,"INVENTÁRIO   /   equipado e mochila")
    for _,parent in pairs({LocalPlayer.Character,LocalPlayer:FindFirstChildOfClass("Backpack")}) do
        for _,t in ipairs(parent:GetChildren()) do
            if t:IsA("Tool") then label(items,t.Name.." • "..parent.Name,T.White) end
        end
    end
    if not bus then
        action(items,"Atualizar inventário",refresh[3])
        label(items,"Modo local • somente ferramentas da sua mochila e do personagem.")
        return
    end
    action(items,"Atualizar inventário e catálogo",refresh[3])
    local list=request("list")
    if active~=3 then return end
    if not list or #list==0 then
        label(items,"Coloque Tools com nomes únicos em ServerStorage.SyntexTestItems. No Workspace, marque a Tool com o atributo booleano SyntexCollectible.")
        return
    end
    for _,entry in ipairs(list) do
        selectable(items,entry.name.." • origem do item",entry.path)
        local function give(op)
            note(request(op,entry.name) or "Sem resposta")
            if active==3 then refresh[3]() end
        end
        action(items,"Pegar • "..entry.name,function() give(entry.source) end)
        if entry.source=="catalog" then
            action(items,"Duplicar para teste",function() give("duplicate") end)
        end
    end
end

-- Seleção por raio. Os únicos objetos editáveis pertencem à pasta local da build.
local folder=Instance.new("Folder")
folder.Name="SyntexLocalBuild"
folder.Parent=workspace
local outline=create("Highlight",{FillTransparency=0.86,OutlineColor=T.Lavender,FillColor=T.Purple,Enabled=false},folder)
local selected,editing,pickMode
local step=1
local function choose(part)
    selected=part
    outline.Adornee=part
    outline.Enabled=part~=nil
    editing=part and part.Parent==folder and part or nil
end
gui.Destroying:Connect(function() folder:Destroy() end)
local function beginPick(mode)
    pickMode=mode
    main.Visible=false
    task.delay(15,function() if pickMode==mode then main.Visible=true pickMode=nil end end)
    note("Toque no mapa para selecionar. Toque no vazio para voltar.")
end
listen(UserInputService.InputBegan,function(inputEvent,processed)
    if not pickMode then return end
    local kind=inputEvent.UserInputType
    if kind==Enum.UserInputType.Escape then pickMode=nil main.Visible=true return end
    if kind~=Enum.UserInputType.Touch and kind~=Enum.UserInputType.MouseButton1 then return end
    local mode=pickMode
    pickMode=nil
    main.Visible=true
    status.Visible=false
    local cam=workspace.CurrentCamera
    if not cam then return end
    local pos=inputEvent.Position
    local ray=cam:ViewportPointToRay(pos.X,pos.Y)
    local hit=workspace:Raycast(ray.Origin,ray.Direction*1500)
    if hit and hit.Instance:IsA("BasePart") and not hit.Instance:IsA("Terrain") then
        if mode==5 and hit.Instance.Parent~=folder then note("Selecione um bloco da sua construção.") return end
        choose(hit.Instance)
    end
    selectTab(mode)
end)
local function cfString(cf)
    local values={cf:GetComponents()}
    for i,n in ipairs(values) do values[i]=string.format("%.9g",n) end
    return "CFrame.new("..table.concat(values,", ")..")"
end
refresh[4]=function()
    clear(map)
    action(map,"Selecionar bloco ou peça no mapa",function() beginPick(4) end)
    local part=selected
    if not part or not part.Parent then label(map,"Nenhuma peça selecionada.") return end
    selectable(map,"Caminho",part:GetFullName())
    selectable(map,"CFrame com rotação",cfString(part.CFrame))
    local fields={part:GetFullName(),cfString(part.CFrame)}
    for _,key in ipairs({"ClassName","Position","Orientation","Size","Material","Color","Transparency","Anchored","CanCollide","CanTouch","CanQuery","CastShadow","CollisionGroup","Reflectance","Massless","Shape","MeshId","TextureID"}) do
        local ok,value=pcall(function() return part[key] end)
        if ok then table.insert(fields,key.." = "..tostring(value)) end
    end
    for k,v in pairs(part:GetAttributes()) do table.insert(fields,"@"..k.." = "..tostring(v)) end
    selectable(map,"Resumo das propriedades",table.concat(fields," | "))
    for i=3,#fields do label(map,fields[i],T.White) end
    if studio then
    label(map,"SCRIPTS ANEXADOS • a presença não prova controle da peça")
    local attached={}
    for _,obj in ipairs(part:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then attached[obj:GetFullName()]=true end
    end
    local paths=request("attached",part) or {}
    if active~=4 or part~=selected then return end
    for _,path in ipairs(paths) do attached[path]=true end
    for path in pairs(attached) do selectable(map,"Localizar no Explorer do Studio",path) end
    if not next(attached) then label(map,"Nenhum script visível dentro desta peça.") end
    end
    action(map,"Atualizar propriedades",refresh[4])
    action(map,"Limpar seleção",function() choose(nil) refresh[4]() end)
end

local function blocks()
    local result={}
    for _,obj in ipairs(folder:GetChildren()) do
        if obj:IsA("Part") then table.insert(result,obj) end
    end
    return result
end
local function newBlock(cf,size,color)
    local part=create("Part",{Name="SyntexBlock",Anchored=true,CanCollide=false,CanTouch=false,
        CFrame=cf,Size=size,Color=color,Material=Enum.Material.SmoothPlastic},folder)
    choose(part)
    return part
end
local function edit(cb)
    if not editing or editing.Parent~=folder then note("Escolha um bloco da construção.") return end
    cb(editing)
    refresh[5]()
end
local function controls(name,cb)
    label(build,name)
    local row=panel(build,name,px(0,0),dim(1,-8,0,42))
    for i,axis in ipairs({"X","Y","Z"}) do
        for j,sign in ipairs({-1,1}) do
            local slot=(i-1)*2+j-1
            local b=button(row,axis..(sign<0 and "−" or "+"),dim(slot/6,0,0,0),dim(1/6,-3,1,0),T.SurfaceLight)
            b.TextColor3=({rgb(255,149,166),rgb(121,235,182),rgb(144,193,255)})[i]
            local direction=({Vector3.xAxis,Vector3.yAxis,Vector3.zAxis})[i]*sign
            b.Activated:Connect(function() edit(function(part) cb(part,direction) end) end)
        end
    end
end
refresh[5]=function()
    clear(build)
    label(build,"BUILD LOCAL   /   "..#blocks().." de 100 peças")
    action(build,"Adicionar bloco à frente da câmera",function()
        if #blocks()>=100 then note("Limite de 100 blocos") return end
        local cam=workspace.CurrentCamera
        if not cam then return end
        newBlock(CFrame.new(cam.CFrame.Position+cam.CFrame.LookVector*12),Vector3.new(4,2,4),T.Purple)
        refresh[5]()
    end)
    action(build,"Selecionar bloco da construção",function() beginPick(5) end)
    if editing and editing.Parent then
        label(build,"Posição  "..tostring(editing.Position).."   •   Tamanho  "..tostring(editing.Size))
        action(build,"Passo: "..step.." stud(s) • alterar",function()
            step=step==1 and 0.25 or (step==0.25 and 5 or 1)
            refresh[5]()
        end)
        controls("Mover",function(p,d) p.CFrame=p.CFrame+d*step end)
        controls("Girar • 15°",function(p,d) p.CFrame=p.CFrame*CFrame.fromAxisAngle(d,math.rad(15)) end)
        controls("Redimensionar",function(p,d)
            p.Size=(p.Size+d*step):Max(Vector3.one*0.25):Min(Vector3.one*128)
        end)
        action(build,"Alternar cor",function() edit(function(p)
            p.Color=p.Color==T.Purple and T.Magenta or (p.Color==T.Magenta and T.Lavender or T.Purple)
        end) end)
        action(build,"Duplicar bloco",function() edit(function(p)
            if #blocks()<100 then newBlock(p.CFrame+Vector3.new(0,p.Size.Y,0),p.Size,p.Color) end
        end) end)
        action(build,"Remover bloco selecionado",function() edit(function(p) choose(nil) p:Destroy() end) end)
    end
    action(build,"Salvar ou importar → Arquivos",function() selectTab(7) end)
end

local function serialize()
    local data={version=1,parts={}}
    for _,p in ipairs(blocks()) do
        table.insert(data.parts,{p.Size.X,p.Size.Y,p.Size.Z,p.Color.R,p.Color.G,p.Color.B,p.CFrame:GetComponents()})
    end
    return Http:JSONEncode(data)
end
local function decode(raw)
    assert(#raw<=60000)
    local data=Http:JSONDecode(raw)
    assert(data.version==1 and type(data.parts)=="table" and #data.parts>=1 and #data.parts<=100)
    for _,entry in ipairs(data.parts) do
        assert(type(entry)=="table" and #entry==18)
        for i=1,18 do
            local n=entry[i]
            assert(type(n)=="number" and math.abs(n)<1000000)
            if i<=3 then assert(n>=0.25 and n<=128)
            elseif i<=6 then assert(n>=0 and n<=1)
            elseif i>=10 then assert(math.abs(n)<=1.001) end
        end
        local cf=CFrame.new(table.unpack(entry,7,18))
        assert((cf.RightVector:Cross(cf.UpVector)+cf.LookVector).Magnitude<0.005)
        for _,vec in ipairs({cf.RightVector,cf.UpVector,cf.LookVector}) do assert(math.abs(vec.Magnitude-1)<0.005) end
    end
    return data.parts
end
local archive={}
local nameField,rawField
local function import(raw)
    local ok,parts=pcall(decode,raw)
    if not ok then note("JSON de construção inválido ou vazio.") return end
    if #blocks()+#parts>100 then note("A importação excede 100 blocos.") return end
    for _,v in ipairs(parts) do
        newBlock(CFrame.new(table.unpack(v,7,18)),Vector3.new(v[1],v[2],v[3]),Color3.new(v[4],v[5],v[6]))
    end
    selectTab(5)
    note(#parts.." blocos adicionados")
end
local function preferences()
    return Http:JSONEncode({motion=motion,animated=animated,step=step})
end
local function loadPreferences(raw)
    local ok,opt=pcall(Http.JSONDecode,Http,raw)
    if not ok or type(opt)~="table" or type(opt.motion)~="boolean" or type(opt.animated)~="boolean"
        or (opt.step~=1 and opt.step~=5 and opt.step~=0.25) then return note("Configuração inválida") end
    motion,animated,step=opt.motion,opt.animated,opt.step
    note("Configuração aplicada")
end
local function save(name,raw)
    if #raw>60000 then return note("Arquivo grande demais.") end
    archive[name]=raw
    if not studio and writeLocal(name,raw) then note("Salvo em "..base.."/"..name) return end
    local durable=request("save",name,raw)
    note(durable==true and "Salvo no DataStore de teste" or "Somente na sessão • exporte o JSON")
end
local pendingSave
refresh[7]=function()
    local oldName=nameField and nameField.Text or "MinhaBuild"
    local oldRaw=rawField and rawField.Text or ""
    clear(files)
    label(files,disk and "ARQUIVOS   /   SyntexDevsTools" or "ARQUIVOS   /   sessão e JSON portátil")
    nameField=input(files,"Nome da construção",oldName)
    action(files,"Salvar construção atual",function()
        local name=nameField.Text
        if not name:match("^[%w_%-]+$") or #name>36 then return note("Use até 36 letras sem acento, números, _ ou -") end
        if #blocks()==0 then return note("Adicione um bloco primeiro.") end
        local key="Builds/"..name..".json"
        if archive[key] and pendingSave~=key then pendingSave=key return note("Toque novamente para substituir") end
        pendingSave=nil
        save(key,serialize())
        refresh[7]()
    end)
    action(files,"Salvar preferências atuais",function() save("Config/interface.json",preferences()) refresh[7]() end)
    label(files,"EDITOR JSON   /   selecione o texto para copiar")
    rawField=input(files,"Cole aqui o JSON da construção",oldRaw,96)
    action(files,"Exportar construção para o editor",function() rawField.Text=serialize() end)
    action(files,"Importar JSON • adicionar à cena",function() import(rawField.Text) end)
    action(files,"Salvar JSON editado como construção",function()
        local name=nameField.Text
        if not name:match("^[%w_%-]+$") or #name>36 then return note("Nome inválido") end
        local raw=rawField.Text
        if not pcall(decode,raw) then return note("JSON inválido") end
        local key="Builds/"..name..".json"
        if archive[key] and pendingSave~=key then pendingSave=key return note("Toque novamente para substituir") end
        pendingSave=nil
        save(key,raw)
        refresh[7]()
    end)
    action(files,"Aplicar JSON de preferências",function() loadPreferences(rawField.Text) end)
    label(files,"BUILDS E CONFIG   /   abrir no editor")
    local keys={}
    for k in pairs(archive) do table.insert(keys,k) end
    table.sort(keys)
    for _,key in ipairs(keys) do
        action(files,key,function()
            rawField.Text=archive[key]
            nameField.Text=key:match("^Builds/(.+)%.json$") or nameField.Text
            files.CanvasPosition=Vector2.zero
        end)
    end
end
refresh[2]=function()
    clear(info)
    label(info,LocalPlayer.DisplayName.."   @"..LocalPlayer.Name.."   /   "..LocalPlayer.UserId,T.White)
    label(info,(studio and "Studio • " or "Cliente • ")..(bus and "servidor conectado" or (disk and "arquivos locais" or "sessão")).." • "..#blocks().." blocos locais")
    label(info,"Em Servidor e Map/3D, toque em um campo para selecionar o texto e copiar. Em Itens, confira sua mochila.")
    label(info,"Em Map/3D, selecione uma peça no mundo. Em Construir, edite apenas os blocos locais. Salve ou exporte em Arquivos antes de fechar.")
    if not bus then label(info,"O console acompanha entrada e saída de jogadores, sua morte e mudanças na mochila.") else label(info,"O Console registra entrada, saída, mortes, ferramentas equipadas, mochila, entregas e mudanças no primeiro nível do Workspace.") end
    action(info,"Animações: "..(motion and "ativas" or "desligadas"),function() motion=not motion refresh[2]() end)
    action(info,"Fundo: "..(animated and motion and "ativo" or "pausado"),function() animated=not animated refresh[2]() end)
    action(info,"Centralizar janela",function() centered=true resize() end)
end
selectTab(1)
task.spawn(function()
    local saved=studio and request("load") or readLocal()
    if type(saved)=="table" then
        for k,v in pairs(saved) do if not archive[k] then archive[k]=v end end
        if archive["Config/interface.json"] then loadPreferences(archive["Config/interface.json"]) end
        if active==7 then refresh[7]() end
    end
end)
]==]
if run:IsRunning() and run:IsClient() then
    assert(loadstring,"O cliente não permite compilar Luau.")
    local start,reason=loadstring(source)
    assert(start,reason)
    return start()
end
assert(run:IsStudio() and not run:IsRunning(),"Execute na Command Bar em modo de edição.")
local serverParent=game:GetService("ServerScriptService")
local clientParent=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local storage=game:GetService("ServerStorage")
local name="SyntexDevsToolsV2"
assert(not serverParent:FindFirstChild(name) and not clientParent:FindFirstChild(name),"V2 já instalada. Instalação interrompida para preservar seus scripts.")
local catalog=storage:FindFirstChild("SyntexTestItems")
assert(not catalog or catalog:IsA("Folder"),"Verifique ServerStorage.SyntexTestItems")
local server=Instance.new("Script")
local client=Instance.new("LocalScript")
server.Name=name
client.Name=name
server:SetAttribute("EnableTestStorage",false)
server.Source=[==[
-- SYNTEX DEVS TOOLS 2 | servidor exclusivo de teste no Studio
if not game:GetService("RunService"):IsStudio() then return end
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local catalog=game.ServerStorage:WaitForChild("SyntexTestItems")
local bus=Instance.new("RemoteFunction")
bus.Name="SyntexStudioV2"
local events=Instance.new("RemoteEvent")
events.Name="Events"
events.Parent=bus
local history,limited={},{}
local function log(message)
    local line=os.date("!%H:%M:%S").." UTC  "..message
    table.insert(history,line)
    if #history>100 then table.remove(history,1) end
    events:FireAllClients(line)
end
local function watch(p)
    log("Entrou: "..p.Name.." #"..p.UserId)
    local function character(c)
        local h=c:WaitForChild("Humanoid",8)
        if h then h.Died:Connect(function() log(p.Name.." morreu") end) end
        c.ChildAdded:Connect(function(t)
            if t:IsA("Tool") then log(p.Name.." equipou "..t.Name) end
        end)
    end
    local function bag(b)
        if not b:IsA("Backpack") then return end
        b.ChildAdded:Connect(function(t)
            if t:IsA("Tool") then log(p.Name.." • entrada na mochila: "..t.Name) end
        end)
    end
    p.ChildAdded:Connect(bag)
    for _,child in ipairs(p:GetChildren()) do bag(child) end
    p.CharacterAdded:Connect(character)
    if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(p) limited[p]=nil log("Saiu: "..p.Name) end)
for _,p in ipairs(Players:GetPlayers()) do watch(p) end
local function eligible(t)
    return t:IsA("Tool") and t.Archivable and
        (t.Parent==catalog or (t.Parent==workspace and t:GetAttribute("SyntexCollectible")==true))
end
local store
if script:GetAttribute("EnableTestStorage")==true then
    pcall(function() store=game:GetService("DataStoreService"):GetDataStore("SyntexStudioOnlyV2") end)
end
-- Mudanças no primeiro nível do mapa, sem percorrer a cena inteira.
workspace.ChildAdded:Connect(function(obj) log("Workspace + "..obj.Name.." ["..obj.ClassName.."]") end)
workspace.ChildRemoved:Connect(function(obj) log("Workspace − "..obj.Name.." ["..obj.ClassName.."]") end)
bus.OnServerInvoke=function(p,op,name,raw)
    if op=="attached" then
        local result={}
        if typeof(name)=="Instance" and name:IsA("BasePart") and name:IsDescendantOf(workspace) then
            for _,obj in ipairs(name:GetDescendants()) do
                if obj:IsA("LuaSourceContainer") then table.insert(result,obj:GetFullName()) end
            end
        end
        return result
    end
    if op=="load" or op=="save" then
        if not store then return false end
        local key="studio_"..p.UserId
        if op=="load" then
            local ok,data=pcall(function() return store:GetAsync(key) end)
            return ok and data or false
        end
        if type(name)~="string" or #name>50 or not (name=="Config/interface.json" or name:match("^Builds/[%w_%-]+%.json$"))
            or type(raw)~="string" or #raw>60000 then return false end
        local ok,result=pcall(function()
            return store:UpdateAsync(key,function(data)
                data=data or {}
                local count=0
                for _ in pairs(data) do count+=1 end
                if count>=30 and not data[name] then return nil end
                data[name]=raw
                return data
            end)
        end)
        return ok and result~=nil
    end
    if op=="history" then return history end
    if op=="list" then
        local result={}
        for _,folder in ipairs({catalog,workspace}) do
            for _,t in ipairs(folder:GetChildren()) do
                if eligible(t) then
                    table.insert(result,{name=t.Name,path=t:GetFullName(),source=folder==catalog and "catalog" or "world"})
                end
            end
        end
        return result
    end
    if op~="catalog" and op~="world" and op~="duplicate" then return "Operação inválida" end
    if typeof(name)~="string" then return "Nome inválido" end
    local folder=op=="world" and workspace or catalog
    local t=folder:FindFirstChild(name)
    local bag=p:FindFirstChildOfClass("Backpack")
    if not t or not eligible(t) or not bag then return "Item indisponível" end
    if (limited[p] or 0)>os.clock() then return "Aguarde um instante" end
    if #bag:GetChildren()>=40 then return "Limite de teste: 40" end
    local owned=bag:FindFirstChild(name) or (p.Character and p.Character:FindFirstChild(name))
    if op=="duplicate" then
        if not owned or not owned:IsA("Tool") then return "Pegue o item primeiro" end
    elseif owned then return "Já está no inventário" end
    limited[p]=os.clock()+0.45
    local clone=t:Clone()
    clone.Parent=bag
    log(p.Name..(op=="duplicate" and " duplicou " or " recebeu ")..t:GetFullName())
    return "Entregue: "..name
end
bus.Parent=RS
]==]
client.Source=source
if not catalog then
    catalog=Instance.new("Folder")
    catalog.Name="SyntexTestItems"
    local item=Instance.new("Tool")
    item.Name="SyntexSample"
    item.RequiresHandle=false
    item.CanBeDropped=false
    item.Parent=catalog
    catalog.Parent=storage
end
server.Parent=serverParent
client.Parent=clientParent
print("SYNTEX DEVS TOOLS V2 instalada. Inicie Play para testar.")
