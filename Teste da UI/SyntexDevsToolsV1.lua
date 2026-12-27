-- SYNTEX DEVS TOOLS V1 | LocalScript em StarterPlayerScripts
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
    Version = "1.0.0",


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
text(header,"PRÉVIA   /   V"..CONFIG.Version,px(56,28),dim(1,-148,0,18),11,T.Lavender,true)
local minimize = button(header, "—", dim(1,-88,0,8), px(37,38), T.SurfaceLight)
local close = button(header, "×", dim(1,-45,0,8), px(37,38), T.SurfaceLight)
close.TextSize = 22
close.TextColor3 = T.Red
local body = panel(main, "Body", px(0,54), dim(1,0,1,-54))

-- Navegação superior com indicador móvel
local nav = panel(body, "Tabs", px(12,0), dim(1,-24,0,42), T.Background)
nav.BackgroundTransparency = 0.22
corner(nav, 10)
local names = {"Explorer", "Dados", "CFrame", "Console", "Ajustes"}
local tabs, pages, captions, icons = {}, {}, {}, {}
-- Traços nativos, sem depender de fontes de símbolos.
local paths = {
    {{2,10,10,3,18,10},{4,9,4,17,8,17,8,12,12,12,12,17,16,17,16,9}},
    {{2,3,18,3,18,17,2,17,2,3},{2,7,18,7},{7,7,7,17}},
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
    title.TextSize = width<330 and 12 or 15
    main.Size = px(width,height)
    for i,caption in ipairs(captions) do
        caption.TextSize = width < 400 and 10 or 13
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
local previewPart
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
    if previewPart and pages[1].Visible then previewPart.CFrame=CFrame.Angles(0,elapsed*0.45,0) end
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
text(dialog, "Encerrar a prévia visual?", px(0,40), dim(1,0,0,20), 12, T.Muted, false, true)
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

-- O modelo de demonstração vive somente na ViewportFrame.
local function card(parent,name,pos,size)
    local frame=panel(parent,name,pos,size,T.Surface)
    corner(frame,12)
    stroke(frame,T.Lavender,0.87,1)
    return frame
end
local function heading(parent,value)
    return text(parent,value,px(14,8),dim(1,-26,0,25),12,T.Lavender,true)
end
local explorer=scroll(pages[1],0)
local grid=panel(explorer,"Layout",px(0,0),dim(1,-8,0,294))
local tree=card(grid,"Tree",px(0,0),px(240,290))
local preview=card(grid,"Preview",px(250,0),px(300,290))
local function arrange()
    local wide=width>=560
    grid.Size=dim(1,-8,0,wide and 296 or 598)
    tree.Size=wide and dim(0.43,-5,0,290) or dim(1,0,0,290)
    preview.Position=wide and dim(0.43,5,0,0) or px(0,300)
    preview.Size=wide and dim(0.57,-5,0,290) or dim(1,0,0,290)
end
main:GetPropertyChangedSignal("Size"):Connect(arrange)
arrange()
heading(tree,"EXPLORER    /    EXEMPLO")
text(tree,"Workspace",px(16,41),dim(1,-30,0,26),15,T.White,true)
text(tree,"  ›   Protótipo",px(18,70),dim(1,-30,0,26),14,T.Lavender)
local rows={}
local samples={
    {"Núcleo","Block",Vector3.new(3,3,3),rgb(154,68,255),"0, 4, 0"},
    {"Órbita","Ball",Vector3.new(3,3,3),rgb(240,85,222),"6, 4, 2"},
    {"Pilar","Cylinder",Vector3.new(4,2,2),rgb(125,170,255),"3, 2, 1"},
    {"Base","Block",Vector3.new(5,0.6,4),rgb(182,152,233),"0, 0, 0"}
}
local objectName=heading(preview,"")
local viewport=create("ViewportFrame",{
    Position=px(10,40),Size=dim(1,-20,0,187),BackgroundColor3=rgb(13,10,24),
    BorderSizePixel=0,Ambient=rgb(140,116,176),LightColor=rgb(255,235,255),
    LightDirection=Vector3.new(-1,-1,-0.4)
},preview)
corner(viewport,9)
local camera=create("Camera",{FieldOfView=40,CFrame=CFrame.lookAt(Vector3.new(6,5,8),Vector3.zero)},viewport)
viewport.CurrentCamera=camera
previewPart=create("Part",{Anchored=true,Material=Enum.Material.SmoothPlastic},viewport)
local more=button(preview,"Ver propriedades",dim(0,10,1,-53),dim(1,-20,0,42),T.Purple)
more.Activated:Connect(function() selectTab(2) end)
local function line(parent,key)
    local entry=card(parent,key,px(0,0),dim(1,-8,0,45))
    text(entry,key,px(12,0),dim(0.40,-12,1,0),13,T.Muted)
    return text(entry,"",dim(0.4,0,0,0),dim(0.6,-10,1,0),13,T.White,true)
end
local function section(index,title)
    local list=scroll(pages[index],0)
    text(list,title,px(0,0),dim(1,-8,0,28),12,T.Lavender,true)
    return list
end
local data=section(2,"PROPRIEDADES    /    EXEMPLO")
local values={}
for i,key in ipairs({"Nome","Classe","Forma","Tamanho","Posição","Material","Ancorado"}) do
    values[i]=line(data,key)
end
local cf=section(3,"CFRAME    /    EXEMPLO")
local target=line(cf,"Objeto")
local positionText=line(cf,"Posição")
local rotation=line(cf,"Rotação")
rotation.Text="0°, 0°, 0°"
local code=card(cf,"Luau",px(0,0),dim(1,-8,0,86))
heading(code,"LUAU")
local snippet=text(code,"",px(14,35),dim(1,-22,0,36),14,T.Lavender)
snippet.Font=Enum.Font.Code
local function choose(index)
    local item=samples[index]
    for i,row in ipairs(rows) do
        tween(row,0.15,{BackgroundTransparency=i==index and 0 or 1})
    end
    previewPart.Shape=Enum.PartType[item[2]]
    previewPart.Size=item[3]
    previewPart.Color=item[4]
    objectName.Text="PRÉVIA 3D    /    "..item[1]
    local fields={item[1],"Part",item[2],tostring(item[3]),item[5],"SmoothPlastic","Sim"}
    for i,value in ipairs(fields) do values[i].Text=value end
    target.Text=item[1]
    positionText.Text=item[5]
    snippet.Text="CFrame.new("..item[5]..")"
end
for i,item in ipairs(samples) do
    local row=button(tree,"",px(24,99+(i-1)*45),dim(1,-34,0,41),rgb(62,29,101))
    rows[i]=row
    local dot=panel(row,"Color",dim(0,13,0.5,-5),px(10,10),item[4])
    corner(dot,3)
    text(row,item[1],px(34,0),dim(1,-45,1,0),14,T.White,true)
    row.Activated:Connect(function() choose(i) end)
end
choose(1)
local console=section(4,"CONSOLE    /    MENSAGENS DE EXEMPLO")
for i,entry in ipairs({"INFO    Cena de demonstração","OK      4 objetos de exemplo","AVISO   Prévia sem execução"}) do
    local label=text(console,entry,px(0,0),dim(1,-8,0,36),13,({T.Lavender,T.Green,rgb(248,195,110)})[i])
    label.Font=Enum.Font.Code
end
local settings=section(5,"AJUSTES    /    APARÊNCIA")
local function switch(name,apply)
    local on=true
    local control=button(settings,"",px(0,0),dim(1,-8,0,51),T.Surface)
    text(control,name,px(14,0),dim(1,-86,1,0),14,T.White,true)
    local track=panel(control,"Track",dim(1,-60,0.5,-12),px(46,24),T.Purple)
    corner(track,12)
    local knob=panel(track,"Knob",px(25,3),px(18,18),T.White)
    corner(knob,9)
    control.Activated:Connect(function()
        on=not on
        apply(on)
        tween(track,0.15,{BackgroundColor3=on and T.Purple or T.Muted})
        tween(knob,0.15,{Position=px(on and 25 or 3,3)})
    end)
end
switch("Animações",function(on) motion=on end)
switch("Partículas",function(on)
    for _,point in ipairs(dust) do point.Visible=on end
end)
local reset=button(settings,"Centralizar janela",px(0,0),dim(1,-8,0,45),T.SurfaceLight)
reset.Activated:Connect(function() centered=true resize() end)
selectTab(1)
