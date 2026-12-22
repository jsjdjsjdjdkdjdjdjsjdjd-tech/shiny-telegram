-- Neutron Hub UI Library (original Roblox ModuleScript)
-- Place this ModuleScript in ReplicatedStorage as "Neutron".
-- This library builds a client UI only. It does not execute arbitrary Lua text.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local Neutron = {}
Neutron.__index = Neutron

local DEFAULT = {
    Name = "Neutron Hub",
    Subtitle = "Lua Hub  •  Workspace",
    Accent = Color3.fromRGB(177, 91, 255),
    Background = Color3.fromRGB(15, 11, 22),
    Panel = Color3.fromRGB(35, 25, 48),
    Card = Color3.fromRGB(48, 34, 64),
    Text = Color3.fromRGB(245, 239, 255),
    Muted = Color3.fromRGB(166, 147, 187),
    Blur = true,
    ShowInfoOnStart = true,
}

local function create(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 16)}, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or DEFAULT.Accent,
        Transparency = transparency or 0.35,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function pad(parent, top, right, bottom, left)
    create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
    }, parent)
end

local function tween(obj, duration, props)
    local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or DEFAULT.Text,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, (size or 14) + 8),
    }, parent)
end

local function button(parent, text, size, accent)
    local b = create("TextButton", {
        AutoButtonColor = false,
        Text = text,
        TextColor3 = DEFAULT.Text,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        BackgroundColor3 = accent and DEFAULT.Accent or Color3.fromRGB(59, 43, 76),
        Size = size or UDim2.fromOffset(42, 38),
    }, parent)
    corner(b, 13)
    stroke(b, DEFAULT.Accent, accent and 0.55 or 0.72, 1)
    b.MouseEnter:Connect(function() tween(b, 0.16, {BackgroundColor3 = accent and Color3.fromRGB(195, 119, 255) or Color3.fromRGB(77, 55, 98)}) end)
    b.MouseLeave:Connect(function() tween(b, 0.16, {BackgroundColor3 = accent and DEFAULT.Accent or Color3.fromRGB(59, 43, 76)}) end)
    return b
end

function Neutron:CreateWindow(settings)
    settings = settings or {}
    local cfg = table.clone(DEFAULT)
    for k, v in pairs(settings) do cfg[k] = v end
    DEFAULT.Accent = cfg.Accent
    DEFAULT.Background = cfg.Background
    DEFAULT.Panel = cfg.Panel
    DEFAULT.Card = cfg.Card
    DEFAULT.Text = cfg.Text
    DEFAULT.Muted = cfg.Muted

    local player = Players.LocalPlayer
    local gui = create("ScreenGui", {
        Name = "NeutronHubUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    }, player:WaitForChild("PlayerGui"))

    local blur
    if cfg.Blur then
        blur = Lighting:FindFirstChild("NeutronBlur") or create("BlurEffect", {Name = "NeutronBlur", Size = 0}, Lighting)
        tween(blur, 0.35, {Size = 18})
    end

    local shade = create("Frame", {
        Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = 0.48, BorderSizePixel = 0,
    }, gui)

    local root = create("Frame", {
        Name = "MainWindow", AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.51),
        Size = UDim2.new(0.88, 0, 0.84, 0), BackgroundColor3 = cfg.Background,
        BackgroundTransparency = 0.08, BorderSizePixel = 0,
    }, shade)
    corner(root, 28)
    local outerStroke = stroke(root, cfg.Accent, 0.08, 1.6)
    create("UIGradient", {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(24,16,34)), ColorSequenceKeypoint.new(0.52, cfg.Background), ColorSequenceKeypoint.new(1, Color3.fromRGB(39,22,54))}),
        Rotation = 25,
    }, root)

    local glow = create("Frame", {Name="GlowWash", Size=UDim2.fromScale(1,1), BackgroundColor3=cfg.Accent, BackgroundTransparency=0.93, BorderSizePixel=0, ZIndex=0}, root)
    corner(glow, 28)

    local header = create("Frame", {Name="Header", Size=UDim2.new(1,0,0,78), BackgroundColor3=Color3.fromRGB(18,13,25), BackgroundTransparency=0.08, BorderSizePixel=0}, root)
    corner(header, 26)
    local title = label(header, "◉  " .. cfg.Name, 23, cfg.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(28, 10); title.Size = UDim2.new(0.55,0,0,31)
    local subtitle = label(header, cfg.Subtitle, 12, cfg.Muted)
    subtitle.Position = UDim2.fromOffset(67, 42); subtitle.Size = UDim2.new(0.5,0,0,20)

    local close = button(header, "×", UDim2.fromOffset(44,42), false)
    close.Position = UDim2.new(1,-58,0,18)
    local minimize = button(header, "−", UDim2.fromOffset(44,42), false)
    minimize.Position = UDim2.new(1,-110,0,18)

    local sidebar = create("Frame", {Name="Sidebar", Position=UDim2.fromOffset(22,96), Size=UDim2.new(0,76,1,-120), BackgroundColor3=cfg.Panel, BackgroundTransparency=0.12, BorderSizePixel=0}, root)
    corner(sidebar, 25); stroke(sidebar, cfg.Accent, 0.75, 1)
    local sideLayout = create("UIListLayout", {Padding=UDim.new(0,12), HorizontalAlignment=Enum.HorizontalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, sidebar)
    pad(sidebar, 15, 8, 12, 8)

    local content = create("Frame", {Name="Content", Position=UDim2.new(0,112,0,96), Size=UDim2.new(1,-134,1,-120), BackgroundTransparency=1}, root)
    local pages, navButtons, tabs = {}, {}, {}
    local activePage

    local function makePage(name)
        local p = create("ScrollingFrame", {Name=name, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, ScrollBarImageColor3=cfg.Accent, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, Visible=false}, content)
        local list = create("UIListLayout", {Padding=UDim.new(0,13), SortOrder=Enum.SortOrder.LayoutOrder}, p)
        pad(p, 2, 4, 14, 2)
        pages[name] = p
        return p
    end

    local function showPage(name)
        for n,p in pairs(pages) do p.Visible = n == name end
        activePage = name
        for n,b in pairs(navButtons) do
            tween(b, 0.18, {BackgroundColor3 = n == name and cfg.Accent or Color3.fromRGB(49,35,64), TextColor3 = cfg.Text})
        end
    end

    local function addNav(name, icon)
        local b = button(sidebar, icon, UDim2.fromOffset(48,47), false)
        b.LayoutOrder = #navButtons + 1
        b.TextSize = 19
        navButtons[name] = b
        b.MouseButton1Click:Connect(function() showPage(name) end)
    end

    local home = makePage("الرئيسية")
    local library = makePage("المكتبة")
    local editor = makePage("المحرر")
    local info = makePage("معلومات")
    local settingsPage = makePage("الإعدادات")
    local tools = makePage("الأدوات")

    addNav("الرئيسية", "⌂")
    addNav("المحرر", "‹›")
    addNav("المكتبة", "☆")
    addNav("معلومات", "♙")
    addNav("الأدوات", "⚒")
    addNav("الإعدادات", "⚙")

    local search = create("TextBox", {PlaceholderText="ابحث عن سكربت...", Text="", ClearTextOnFocus=false, Font=Enum.Font.Gotham, TextSize=15, TextColor3=cfg.Text, PlaceholderColor3=cfg.Muted, BackgroundColor3=cfg.Panel, BackgroundTransparency=0.08, Size=UDim2.new(1,0,0,52), BorderSizePixel=0}, library)
    corner(search, 18); stroke(search, cfg.Accent, 0.7, 1); pad(search,0,18,0,18)
    local filters = create("Frame", {BackgroundColor3=cfg.Panel, BackgroundTransparency=0.1, Size=UDim2.new(1,0,0,48), BorderSizePixel=0}, library)
    corner(filters,16); pad(filters,5,8,5,8)
    local filterLayout = create("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,8), VerticalAlignment=Enum.VerticalAlignment.Center}, filters)
    local gridHolder = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y}, library)
    local grid = create("UIGridLayout", {CellSize=UDim2.new(1/3,-12,0,150), CellPadding=UDim2.fromOffset(12,12), SortOrder=Enum.SortOrder.LayoutOrder}, gridHolder)
    local cards = {}
    local currentFilter = "الكل"
    local function refreshCards()
        local query = string.lower(search.Text)
        for _,card in ipairs(cards) do
            local matchText = string.find(string.lower(card.Name .. " " .. card.Description), query, 1, true) ~= nil
            local matchFilter = currentFilter == "الكل" or (currentFilter == "مفضلتي" and card.Favorite) or (currentFilter == "عالمي" and card.Category == "عالمي")
            card.Frame.Visible = matchText and matchFilter
        end
    end
    for _,filterName in ipairs({"الكل","عالمي","مفضلتي"}) do
        local fb = button(filters, filterName, UDim2.fromOffset(105,35), filterName == "الكل")
        fb.MouseButton1Click:Connect(function() currentFilter=filterName; refreshCards() end)
    end
    search:GetPropertyChangedSignal("Text"):Connect(refreshCards)

    local function addSection(parent, text)
        local l = label(parent, text, 17, cfg.Text, Enum.Font.GothamBold)
        l.Size = UDim2.new(1,0,0,30)
        return l
    end
    local function addLabel(parent, text)
        local l = label(parent, text, 14, cfg.Muted)
        l.BackgroundColor3 = cfg.Panel; l.BackgroundTransparency = 0.15; l.Size = UDim2.new(1,0,0,43); l.TextWrapped=true
        corner(l,13); pad(l,0,14,0,14)
        return l
    end
    addSection(home, "مرحباً بك في Neutron Hub")
    addLabel(home, "مساحة عمل Lua بتصميم بنفسجي وضباب ناعم. اختَر قسماً من الشريط الجانبي للبدء.")
    local homeButtons = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,48)}, home)
    local homeLayout = create("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,10)}, homeButtons)
    local toLibrary = button(homeButtons, "فتح المكتبة  ☆", UDim2.fromOffset(160,42), true)
    local toEditor = button(homeButtons, "فتح المحرر  ‹›", UDim2.fromOffset(160,42), false)
    toLibrary.MouseButton1Click:Connect(function() showPage("المكتبة") end)
    toEditor.MouseButton1Click:Connect(function() showPage("المحرر") end)

    -- Editor workspace: file rail + editor panel + Run action.
    addSection(editor, "Workspace  /  محرر Lua")
    local editorRow = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,365)}, editor)
    local filePanel = create("Frame", {BackgroundColor3=cfg.Panel, BackgroundTransparency=0.1, Size=UDim2.new(0.31,-6,1,0), BorderSizePixel=0}, editorRow)
    corner(filePanel,18); stroke(filePanel,cfg.Accent,0.75,1); pad(filePanel,12,10,10,10)
    local fileTitle = label(filePanel,"FILES",12,cfg.Muted,Enum.Font.GothamBold); fileTitle.Size=UDim2.new(1,0,0,24)
    local fileName = label(filePanel,"▢  Untitled1.lua",14,cfg.Text); fileName.BackgroundColor3=Color3.fromRGB(73,50,91); fileName.BackgroundTransparency=0.1; fileName.Size=UDim2.new(1,0,0,42); corner(fileName,12); pad(fileName,0,8,0,8)
    local addFile = button(filePanel,"+ ملف جديد",UDim2.new(1,0,0,38),false); addFile.Position=UDim2.new(0,0,0,78)
    local editorPanel = create("Frame", {Position=UDim2.new(0.31,6,0,0), Size=UDim2.new(0.69,-6,1,0), BackgroundColor3=cfg.Panel, BackgroundTransparency=0.08, BorderSizePixel=0}, editorRow)
    corner(editorPanel,18); stroke(editorPanel,cfg.Accent,0.75,1); pad(editorPanel,12,12,12,12)
    local editorHead = create("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,38)}, editorPanel)
    local editorFile = label(editorHead,"Untitled1.lua",14,cfg.Text,Enum.Font.GothamMedium); editorFile.Size=UDim2.new(0.6,0,1,0)
    local runButton = button(editorHead,"▶  Run",UDim2.fromOffset(105,36),true); runButton.Position=UDim2.new(1,-105,0,0)
    local codeBox = create("TextBox", {Name="CodeEditor", Position=UDim2.new(0,0,0,44), Size=UDim2.new(1,0,1,-44), BackgroundColor3=Color3.fromRGB(26,19,35), BackgroundTransparency=0.08, TextColor3=cfg.Text, PlaceholderColor3=cfg.Muted, PlaceholderText="-- اكتب كود Lua هنا", Text="", ClearTextOnFocus=false, MultiLine=true, TextWrapped=false, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, Font=Enum.Font.Code, TextSize=15, BorderSizePixel=0}, editorPanel)
    corner(codeBox,13); pad(codeBox,12,12,12,12)
    local runCallback
    runButton.MouseButton1Click:Connect(function()
        if runCallback then runCallback(codeBox.Text) else warn("Neutron: SetRunCallback is not configured.") end
    end)
    addFile.MouseButton1Click:Connect(function() codeBox.Text=""; editorFile.Text="Untitled" .. tostring(math.random(2,99)) .. ".lua"; fileName.Text="▢  " .. editorFile.Text end)

    addSection(info, "معلومات اللاعب")
    local infoCard = create("Frame", {BackgroundColor3=cfg.Panel, BackgroundTransparency=0.08, Size=UDim2.new(1,0,0,170), BorderSizePixel=0}, info)
    corner(infoCard,18); stroke(infoCard,cfg.Accent,0.72,1); pad(infoCard,14,14,14,14)
    local avatar = create("ImageLabel", {BackgroundColor3=cfg.Card, Size=UDim2.fromOffset(92,92), Image="", BorderSizePixel=0}, infoCard); corner(avatar,46)
    local ok, image = pcall(function() return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
    if ok then avatar.Image=image end
    local playerInfo = label(infoCard,"",14,cfg.Text); playerInfo.Position=UDim2.fromOffset(110,4); playerInfo.Size=UDim2.new(1,-115,1,-8); playerInfo.TextYAlignment=Enum.TextYAlignment.Top
    playerInfo.Text="الاسم: "..player.Name.."\nاسم العرض: "..player.DisplayName.."\nالمعرّف: "..tostring(player.UserId).."\nمعرّف الخريطة: "..tostring(game.PlaceId)

    addSection(settingsPage, "إعدادات الواجهة")
    addLabel(settingsPage, "تغيير لون الواجهة: اختَر لوناً من الأزرار التالية.")
    local colorRow=create("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,48)},settingsPage)
    create("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,10)},colorRow)
    for _,item in ipairs({{"بنفسجي",Color3.fromRGB(177,91,255)},{"أحمر",Color3.fromRGB(230,55,75)},{"أزرق",Color3.fromRGB(65,135,255)},{"أخضر",Color3.fromRGB(65,190,135)}}) do
        local cb=button(colorRow,item[1],UDim2.fromOffset(90,40),false)
        cb.MouseButton1Click:Connect(function()
            cfg.Accent=item[2]; DEFAULT.Accent=item[2]
            outerStroke.Color=item[2]
            for _,b in pairs(navButtons) do if b.Name==activePage then b.BackgroundColor3=item[2] end end
            for _,obj in ipairs(gui:GetDescendants()) do
                if obj:IsA("UIStroke") then obj.Color=item[2] end
            end
            glow.BackgroundColor3=item[2]
        end)
    end
    local blurToggle=button(settingsPage,"تبديل الضباب",UDim2.fromOffset(150,42),false)
    blurToggle.MouseButton1Click:Connect(function()
        if blur then tween(blur,0.2,{Size=blur.Size>0 and 0 or 18}) end
    end)

    addSection(tools, "الأدوات")
    addLabel(tools, "أضف أزرارك وتبديلاتك من خلال API المكتبة في سكربت التشغيل.")

    local minimized=false
    minimize.MouseButton1Click:Connect(function()
        minimized=not minimized
        if minimized then tween(root,0.22,{Size=UDim2.new(0.88,0,0,78)}) else tween(root,0.22,{Size=UDim2.new(0.88,0,0.84,0)}) end
        sidebar.Visible=not minimized; content.Visible=not minimized
    end)
    close.MouseButton1Click:Connect(function()
        local confirm=create("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(330,155),BackgroundColor3=cfg.Panel,BorderSizePixel=0,ZIndex=20},root)
        corner(confirm,18); stroke(confirm,cfg.Accent,0.2,1.5); pad(confirm,14,14,14,14)
        local msg=label(confirm,"هل تريد إغلاق واجهة Neutron؟",15,cfg.Text,Enum.Font.GothamBold); msg.TextXAlignment=Enum.TextXAlignment.Center; msg.Size=UDim2.new(1,0,0,48); msg.ZIndex=21
        local yes=button(confirm,"نعم",UDim2.new(0.46,0,0,38),true); yes.Position=UDim2.new(0,0,1,-42); yes.ZIndex=21
        local no=button(confirm,"لا",UDim2.new(0.46,0,0,38),false); no.Position=UDim2.new(0.54,0,1,-42); no.ZIndex=21
        no.MouseButton1Click:Connect(function() confirm:Destroy() end)
        yes.MouseButton1Click:Connect(function() if blur then tween(blur,0.2,{Size=0}) end; gui:Destroy(); if blur then task.delay(0.25,function() if blur and blur.Parent then blur:Destroy() end end) end end)
    end)

    -- Animated accent border and soft pulse.
    task.spawn(function()
        local hue=0
        while gui.Parent do
            hue=(hue+0.004)%1
            local c=Color3.fromHSV(hue,0.52,1)
            outerStroke.Color=c
            task.wait(0.04)
        end
    end)

    local api = {}
    function api:CreateTab(name, icon)
        if pages[name] then showPage(name); return self end
        local page=makePage(name)
        addNav(name,icon or "◇")
        showPage(name)
        local tab={}
        function tab:CreateSection(text) return addSection(page,text) end
        function tab:CreateLabel(text) return addLabel(page,text) end
        function tab:CreateButton(options)
            options=options or {}; local b=button(page,options.Name or "Button",UDim2.new(1,0,0,43),false)
            b.MouseButton1Click:Connect(function() if options.Callback then options.Callback() end end); return b
        end
        function tab:CreateToggle(options)
            options=options or {}; local state=options.CurrentValue==true
            local b=button(page,(state and "●  " or "○  ")..(options.Name or "Toggle"),UDim2.new(1,0,0,43),false)
            b.MouseButton1Click:Connect(function() state=not state; b.Text=(state and "●  " or "○  ")..(options.Name or "Toggle"); if options.Callback then options.Callback(state) end end); return b
        end
        function tab:CreateInput(options)
            options=options or {}; local box=create("TextBox",{PlaceholderText=options.PlaceholderText or options.Placeholder or "اكتب هنا",Text="",ClearTextOnFocus=false,TextColor3=cfg.Text,PlaceholderColor3=cfg.Muted,Font=Enum.Font.Gotham,TextSize=14,BackgroundColor3=cfg.Panel,Size=UDim2.new(1,0,0,44),BorderSizePixel=0},page)
            corner(box,13); pad(box,0,12,0,12); box.FocusLost:Connect(function() if options.Callback then options.Callback(box.Text) end end); return box
        end
        return tab
    end
    function api:CreateScriptCard(options)
        options=options or {}
        local frame=create("Frame",{BackgroundColor3=cfg.Card,BackgroundTransparency=0.08,BorderSizePixel=0},gridHolder)
        corner(frame,19); stroke(frame,cfg.Accent,0.78,1)
        create("UIGradient",{Rotation=45,Color=ColorSequence.new(Color3.fromRGB(73,51,94),Color3.fromRGB(39,28,52))},frame)
        local name=label(frame,options.Name or "Script",17,cfg.Text,Enum.Font.GothamBold); name.Position=UDim2.fromOffset(14,10); name.Size=UDim2.new(1,-55,0,27)
        local desc=label(frame,options.Description or "Description",12,cfg.Muted); desc.Position=UDim2.fromOffset(14,38); desc.Size=UDim2.new(1,-24,0,30)
        local fav=button(frame,"☆",UDim2.fromOffset(35,34),false); fav.Position=UDim2.new(1,-46,0,8)
        local open=button(frame,options.ButtonText or "فتح",UDim2.new(1,-24,0,34),true); open.Position=UDim2.new(0,12,1,-45)
        local card={Name=options.Name or "Script",Description=options.Description or "",Category=options.Category or "عالمي",Favorite=false,Frame=frame}
        table.insert(cards,card)
        fav.MouseButton1Click:Connect(function() card.Favorite=not card.Favorite; fav.Text=card.Favorite and "★" or "☆"; refreshCards() end)
        open.MouseButton1Click:Connect(function() if options.Callback then options.Callback() end end)
        refreshCards()
        return card
    end
    function api:SetRunCallback(callback) runCallback=callback end
    function api:ShowPage(name) if pages[name] then showPage(name) end end
    function api:Destroy() if blur then tween(blur,0.2,{Size=0}) end; gui:Destroy() end

    showPage(cfg.ShowInfoOnStart and "معلومات" or "الرئيسية")
    return api
end

return setmetatable({}, Neutron)
