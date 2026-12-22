-- NEUTRON UI Library | Original Roblox ModuleScript
-- Place in ReplicatedStorage as ModuleScript named Neutron.
-- Use from a LocalScript in a Roblox experience you own or are authorized to develop.
-- This is a UI library only: script cards and editor callbacks are supplied by your game.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Neutron = {}
local C = {
    bg = Color3.fromRGB(20, 15, 27), panel = Color3.fromRGB(39, 29, 51),
    panel2 = Color3.fromRGB(53, 39, 69), accent = Color3.fromRGB(177, 103, 255),
    accent2 = Color3.fromRGB(119, 65, 194), text = Color3.fromRGB(248, 242, 255),
    muted = Color3.fromRGB(174, 151, 196), line = Color3.fromRGB(103, 77, 128)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 14)}, parent)
end
local function outline(parent, color, thickness, transparency)
    return make("UIStroke", {Color = color or C.line, Thickness = thickness or 1, Transparency = transparency or 0.15}, parent)
end
local function tween(obj, duration, props)
    local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play(); return t
end
local function label(parent, text, size, color, bold)
    return make("TextLabel", {BackgroundTransparency = 1, Text = text or "", TextColor3 = color or C.text,
        TextSize = size or 14, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 24)}, parent)
end
local function button(parent, text, size, position)
    local b = make("TextButton", {Text = text, TextColor3 = C.text, TextSize = 14, Font = Enum.Font.GothamSemibold,
        BackgroundColor3 = C.panel2, BorderSizePixel = 0, Size = size, Position = position, AutoButtonColor = false}, parent)
    round(b, 12); outline(b, C.line, 1, 0.35)
    b.MouseEnter:Connect(function() tween(b, .14, {BackgroundColor3 = C.accent2}) end)
    b.MouseLeave:Connect(function() tween(b, .14, {BackgroundColor3 = C.panel2}) end)
    return b
end

function Neutron:CreateWindow(config)
    config = config or {}
    local player = Players.LocalPlayer
    assert(player, "Neutron must be required from a LocalScript")
    local gui = make("ScreenGui", {Name = "NeutronInterface", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, player:WaitForChild("PlayerGui"))
    local main = make("Frame", {Name = "Main", AnchorPoint = Vector2.new(.5,.5), Position = UDim2.fromScale(.5,.5),
        Size = UDim2.new(.88, 0, .82, 0), BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true}, gui)
    main.Size = UDim2.fromOffset(940, 590)
    round(main, 24); local mainStroke = outline(main, C.accent, 1.6, .08)

    local bg = make("ImageLabel", {Name = "PurpleGlow", BackgroundTransparency = 1, Size = UDim2.fromScale(1,1),
        Image = "rbxassetid://90390662535933", ImageTransparency = .88, ScaleType = Enum.ScaleType.Crop, ZIndex = 0}, main)
    local bgIds = config.BackgroundIds or {"90390662535933", "74495119875093"}
    task.spawn(function()
        local i = 1
        while gui.Parent do
            bg.Image = "rbxassetid://" .. tostring(bgIds[i])
            i = i % #bgIds + 1
            task.wait(7)
        end
    end)

    local header = make("Frame", {BackgroundColor3 = C.bg, BackgroundTransparency = .12, Size = UDim2.new(1,0,0,78), ZIndex = 2}, main)
    local logo = label(header, "👻", 31, C.accent, true); logo.Position = UDim2.fromOffset(25,14); logo.Size = UDim2.fromOffset(54,48)
    local title = label(header, config.Name or "Neutron", 23, C.text, true); title.Position = UDim2.fromOffset(91,12); title.Size = UDim2.fromOffset(250,32)
    local subtitle = label(header, config.Subtitle or "Lua Hub  •  Workspace", 12, C.muted, false); subtitle.Position = UDim2.fromOffset(93,43); subtitle.Size = UDim2.fromOffset(260,22)
    local minimize = button(header, "—", UDim2.fromOffset(42,40), UDim2.new(1,-105,0,19))
    local close = button(header, "×", UDim2.fromOffset(42,40), UDim2.new(1,-55,0,19))

    local sidebar = make("Frame", {Name="Sidebar", BackgroundColor3=C.panel, BackgroundTransparency=.12,
        Position=UDim2.fromOffset(18,91), Size=UDim2.new(0,66,1,-110), BorderSizePixel=0, ZIndex=2}, main)
    round(sidebar, 25); outline(sidebar, C.line, 1, .4)
    local content = make("Frame", {Name="Content", BackgroundTransparency=1, Position=UDim2.fromOffset(100,91),
        Size=UDim2.new(1,-118,1,-110), ZIndex=2}, main)

    local pages, navs, active = {}, {}, nil
    local window = {Tabs = {}, Accent = C.accent, Gui = gui}
    local function setAccent(color)
        window.Accent = color; C.accent = color; mainStroke.Color = color
        for _, n in ipairs(navs) do if n.page == active then n.btn.TextColor3 = color end end
        for _, p in ipairs(content:GetDescendants()) do
            if p:IsA("UIStroke") and p.Name == "AccentStroke" then p.Color = color end
        end
    end
    local function select(tab)
        active = tab.Page
        for _, n in ipairs(navs) do
            n.page.Visible = n.page == tab.Page
            n.btn.BackgroundColor3 = n.page == tab.Page and C.panel2 or C.panel
            n.btn.TextColor3 = n.page == tab.Page and C.accent or C.muted
        end
    end
    local function newPage(name, icon)
        local page = make("ScrollingFrame", {Name=name, BackgroundTransparency=1, BorderSizePixel=0, Size=UDim2.fromScale(1,1),
            Visible=false, ScrollBarThickness=3, ScrollBarImageColor3=C.accent, AutomaticCanvasSize=Enum.AutomaticSize.Y,
            CanvasSize=UDim2.new(), ZIndex=3}, content)
        make("UIPadding", {PaddingTop=UDim.new(0,4), PaddingLeft=UDim.new(0,5), PaddingRight=UDim.new(0,8), PaddingBottom=UDim.new(0,10)}, page)
        local layout = make("UIListLayout", {Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder}, page)
        local nav = button(sidebar, icon, UDim2.fromOffset(48,48), UDim2.new(0,9,0,12 + #navs*61))
        nav.TextSize = 20
        local tab = {Name=name, Page=page, Button=nav}
        table.insert(navs,{btn=nav,page=page}); table.insert(window.Tabs,tab)
        nav.MouseButton1Click:Connect(function() select(tab) end)
        return tab, page
    end
    local function card(parent, height)
        local f = make("Frame", {BackgroundColor3=C.panel, BackgroundTransparency=.04, BorderSizePixel=0,
            Size=UDim2.new(1,-4,0,height), ZIndex=4}, parent)
        round(f,16); local s=outline(f,C.line,1,.35); s.Name="AccentStroke"
        return f
    end

    -- Home / script browser, inspired by the supplied card layout.
    local homeTab, homePage = newPage("المكتبة", "☆")
    local searchCard = card(homePage, 58)
    local search = make("TextBox", {Text="", PlaceholderText="ابحث عن سكربت...", PlaceholderColor3=C.muted,
        TextColor3=C.text, TextSize=15, Font=Enum.Font.Gotham, ClearTextOnFocus=false,
        BackgroundColor3=C.panel2, BorderSizePixel=0, Position=UDim2.fromOffset(12,9), Size=UDim2.new(1,-24,0,40),
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=5}, searchCard)
    round(search,18); make("UIPadding",{PaddingLeft=UDim.new(0,15),PaddingRight=UDim.new(0,12)},search)
    local filterRow = card(homePage, 48)
    local categories = {"الكل", "عالمي", "مفضلتي"}
    local selectedCategory = "الكل"
    local categoryButtons = {}
    for i, name in ipairs(categories) do
        local b = button(filterRow,name,UDim2.fromOffset(105,32),UDim2.fromOffset(12+(i-1)*115,8))
        categoryButtons[name]=b
        b.MouseButton1Click:Connect(function()
            selectedCategory=name
            for n,btn in pairs(categoryButtons) do btn.BackgroundColor3=n==name and C.accent2 or C.panel2 end
            for _,item in ipairs(homePage:GetChildren()) do
                if item:GetAttribute("NeutronScriptCard") then
                    local matchText = string.lower(item:GetAttribute("SearchText") or "")
                    local matchSearch = string.find(matchText,string.lower(search.Text),1,true) ~= nil
                    local matchFav = name ~= "مفضلتي" or item:GetAttribute("Favorite") == true
                    local matchCat = name ~= "عالمي" or item:GetAttribute("Category") == "عالمي"
                    item.Visible = matchSearch and matchFav and matchCat
                end
            end
        end)
    end
    local cardsHolder = make("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y, ZIndex=4}, homePage)
    local grid = make("UIGridLayout", {CellSize=UDim2.new(.32,-8,0,150), CellPadding=UDim2.new(.02,0,0,12), SortOrder=Enum.SortOrder.LayoutOrder}, cardsHolder)
    local function refreshCards()
        for _, item in ipairs(cardsHolder:GetChildren()) do
            if item:GetAttribute("NeutronScriptCard") then
                local matchText=string.find(string.lower(item:GetAttribute("SearchText") or ""),string.lower(search.Text),1,true)~=nil
                local matchFav=selectedCategory~="مفضلتي" or item:GetAttribute("Favorite")==true
                local matchCat=selectedCategory~="عالمي" or item:GetAttribute("Category")=="عالمي"
                item.Visible=matchText and matchFav and matchCat
            end
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(refreshCards)

    function window:CreateScriptCard(settings)
        settings=settings or {}
        local f=make("Frame",{BackgroundColor3=C.panel2,BackgroundTransparency=.08,BorderSizePixel=0,Size=UDim2.new(1,0,0,150),ZIndex=5},cardsHolder)
        f:SetAttribute("NeutronScriptCard",true); f:SetAttribute("SearchText",(settings.Name or "Script").." "..(settings.Description or "")); f:SetAttribute("Category",settings.Category or "عالمي"); f:SetAttribute("Favorite",false)
        round(f,18); outline(f,C.line,1,.25)
        local stripes=make("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ClipsDescendants=true,ZIndex=5},f); round(stripes,18)
        for i=0,8 do
            make("Frame",{BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=.94,BorderSizePixel=0,
                Size=UDim2.new(0,25,1.7,0),Position=UDim2.new(0,i*43-20,0,-30),Rotation=135,ZIndex=5},stripes)
        end
        local name=label(f,settings.Name or "Script",17,C.text,true); name.Position=UDim2.fromOffset(15,12); name.Size=UDim2.new(1,-58,0,28); name.ZIndex=6
        local desc=label(f,settings.Description or "وصف السكربت",12,C.muted,false); desc.Position=UDim2.fromOffset(16,40); desc.Size=UDim2.new(1,-25,0,25); desc.ZIndex=6
        local fav=button(f,"☆",UDim2.fromOffset(35,35),UDim2.new(1,-45,0,9)); fav.ZIndex=7
        fav.MouseButton1Click:Connect(function()
            local v=not f:GetAttribute("Favorite"); f:SetAttribute("Favorite",v); fav.Text=v and "★" or "☆"; refreshCards()
        end)
        local open=button(f,settings.ButtonText or "فتح",UDim2.new(1,-24,0,34),UDim2.new(0,12,1,-43)); open.ZIndex=7
        open.MouseButton1Click:Connect(function() if settings.Callback then task.spawn(settings.Callback) end end)
        refreshCards(); return f
    end

    -- Editor page matching the first reference image.
    local editorTab, editorPage = newPage("المحرر", "‹›")
    local fileBar=card(editorPage,58)
    local fileName=label(fileBar,"▢  Untitled.lua",15,C.text,true); fileName.Position=UDim2.fromOffset(15,8); fileName.Size=UDim2.new(1,-180,0,40)
    local runButton=button(fileBar,"▶  تشغيل",UDim2.fromOffset(112,38),UDim2.new(1,-125,0,10))
    local editorCard=card(editorPage,360)
    local editor=make("TextBox",{Text="-- اكتب كود Lua هنا\nprint('Neutron')",PlaceholderText="اكتب كود Lua...",ClearTextOnFocus=false,
        MultiLine=true,TextWrapped=false,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
        TextColor3=C.text,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Code,BackgroundColor3=Color3.fromRGB(29,22,39),
        BorderSizePixel=0,Position=UDim2.fromOffset(12,12),Size=UDim2.new(1,-24,1,-24),ZIndex=5},editorCard)
    round(editor,12); make("UIPadding",{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,10)},editor)
    local outputCard=card(editorPage,70)
    local output=label(outputCard,"الحالة: جاهز",13,C.muted,false); output.Position=UDim2.fromOffset(14,8); output.Size=UDim2.new(1,-28,1,-16)
    runButton.MouseButton1Click:Connect(function()
        output.Text="الحالة: تم الضغط على تشغيل. اربط التنفيذ من RunCallback."
        if config.RunCallback then
            local ok,err=pcall(config.RunCallback,editor.Text)
            output.Text=ok and "الحالة: اكتمل التنفيذ." or ("خطأ: "..tostring(err))
        end
    end)
    function window:SetEditorText(text) editor.Text=tostring(text or "") end
    function window:GetEditorText() return editor.Text end
    function window:SetRunCallback(callback) config.RunCallback=callback end

    -- Information page is selected by default.
    local infoTab, infoPage = newPage("معلومات", "⌂")
    local profile=card(infoPage,160)
    local avatar=make("ImageLabel",{BackgroundColor3=C.panel2,BorderSizePixel=0,Position=UDim2.fromOffset(18,24),Size=UDim2.fromOffset(105,105),ZIndex=5},profile)
    round(avatar,55)
    task.spawn(function()
        local ok,url=pcall(function() return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
        if ok then avatar.Image=url end
    end)
    local details=label(profile,"الاسم: "..player.Name.."\nاسم العرض: "..player.DisplayName.."\nمعرّف اللاعب: "..player.UserId.."\nمعرّف الخريطة: "..game.PlaceId,14,C.text,false)
    details.Position=UDim2.fromOffset(145,20); details.Size=UDim2.new(1,-160,0,120); details.TextYAlignment=Enum.TextYAlignment.Top; details.TextWrapped=true
    local about=card(infoPage,78)
    local aboutText=label(about,"NEUTRON  •  واجهة Lua متعددة الصفحات\nمحرر، مكتبة سكربتات، بحث ومفضلة",13,C.muted,false)
    aboutText.Position=UDim2.fromOffset(16,8); aboutText.Size=UDim2.new(1,-32,1,-16)

    -- Settings page.
    local settingsTab, settingsPage = newPage("الإعدادات", "⚙")
    local settingCard=card(settingsPage,130)
    local settingTitle=label(settingCard,"لون الواجهة",15,C.text,true); settingTitle.Position=UDim2.fromOffset(15,8)
    local colorBox=make("TextBox",{Text="#B167FF",PlaceholderText="#RRGGBB",TextColor3=C.text,TextSize=14,Font=Enum.Font.Gotham,
        BackgroundColor3=C.panel2,BorderSizePixel=0,Position=UDim2.fromOffset(14,48),Size=UDim2.new(1,-150,0,40),ClearTextOnFocus=false,ZIndex=5},settingCard)
    round(colorBox,10)
    local apply=button(settingCard,"تطبيق",UDim2.fromOffset(105,40),UDim2.new(1,-119,0,48))
    apply.MouseButton1Click:Connect(function()
        local raw=colorBox.Text:gsub("#","")
        if #raw==6 then local r,g,b=tonumber(raw:sub(1,2),16),tonumber(raw:sub(3,4),16),tonumber(raw:sub(5,6),16)
            if r and g and b then setAccent(Color3.fromRGB(r,g,b)) end
        end
    end)

    -- Basic tab API retained for custom pages.
    function window:CreateTab(name, icon)
        local tab,page=newPage(name,icon or "•")
        local api={}
        local function add(height)
            local f=card(page,height); return f
        end
        function api:CreateSection(text)
            local l=label(page,text,15,C.accent,true); l.Size=UDim2.new(1,-4,0,30); return l
        end
        function api:CreateLabel(text)
            local f=add(42); local l=label(f,text,13,C.text,false); l.Position=UDim2.fromOffset(12,5); l.Size=UDim2.new(1,-24,1,-10)
            return {Set=function(_,v) l.Text=tostring(v) end}
        end
        function api:CreateButton(s)
            s=s or {}; local f=add(48); local b=button(f,s.Name or "زر",UDim2.new(1,-20,0,34),UDim2.fromOffset(10,7))
            b.MouseButton1Click:Connect(function() if s.Callback then task.spawn(s.Callback) end end); return b
        end
        function api:CreateToggle(s)
            s=s or {}; local state=s.CurrentValue==true; local f=add(48); local b=button(f,(s.Name or "تبديل")..(state and "  ✓" or "  ○"),UDim2.new(1,-20,0,34),UDim2.fromOffset(10,7))
            b.MouseButton1Click:Connect(function() state=not state; b.Text=(s.Name or "تبديل")..(state and "  ✓" or "  ○"); if s.Callback then s.Callback(state) end end)
            return {Set=function(_,v) state=v==true; b.Text=(s.Name or "تبديل")..(state and "  ✓" or "  ○") end}
        end
        function api:CreateInput(s)
            s=s or {}; local f=add(50); local box=make("TextBox",{Text=s.CurrentValue or "",PlaceholderText=s.PlaceholderText or "اكتب هنا",ClearTextOnFocus=false,
                TextColor3=C.text,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Gotham,BackgroundColor3=C.panel2,BorderSizePixel=0,
                Position=UDim2.fromOffset(10,8),Size=UDim2.new(1,-20,0,34),ZIndex=5},f); round(box,9)
            box.FocusLost:Connect(function() if s.Callback then s.Callback(box.Text) end end); return box
        end
        return api
    end

    -- Header controls and confirmation dialog.
    local minimized=false
    minimize.MouseButton1Click:Connect(function()
        minimized=not minimized
        sidebar.Visible=not minimized; content.Visible=not minimized
        tween(main,.22,{Size=minimized and UDim2.fromOffset(940,78) or UDim2.fromOffset(940,590)})
        minimize.Text=minimized and "+" or "—"
    end)
    close.MouseButton1Click:Connect(function()
        if main:FindFirstChild("CloseOverlay") then return end
        local overlay=make("Frame",{Name="CloseOverlay",BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.28,Size=UDim2.fromScale(1,1),ZIndex=20},main)
        local dialog=make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(310,145),BackgroundColor3=C.panel,BorderSizePixel=0,ZIndex=21},overlay)
        round(dialog,18); outline(dialog,C.accent,1.5)
        local q=label(dialog,"هل تريد إغلاق الواجهة؟",16,C.text,true); q.Position=UDim2.fromOffset(18,15); q.Size=UDim2.new(1,-36,0,42); q.TextXAlignment=Enum.TextXAlignment.Center
        local yes=button(dialog,"نعم",UDim2.fromOffset(120,38),UDim2.new(0,22,1,-52)); local no=button(dialog,"لا",UDim2.fromOffset(120,38),UDim2.new(1,-142,1,-52))
        yes.MouseButton1Click:Connect(function() gui:Destroy() end); no.MouseButton1Click:Connect(function() overlay:Destroy() end)
    end)

    -- Smooth animated purple outline.
    task.spawn(function()
        local h=0
        while gui.Parent do h=(h+.0025)%1; mainStroke.Color=Color3.fromHSV(.73+h*.12,.52,.98); task.wait(.045) end
    end)
    -- Drag window from header.
    local dragging, dragStart, startPos=false,nil,nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=input.Position; startPos=main.Position end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local d=input.Position-dragStart
            main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)

    select(infoTab)
    return window
end
return Neutron
