-- ============================================
-- 📱 LOCALSCRIPT CLICK TRACKER - يتابع LocalScripts
-- للهاتف: loadstring(game:HttpGet(""))()
-- ============================================

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

print("📱 LOCALSCRIPT CLICK TRACKER LOADING...")

-- 🔍 بيانات التتبع
local TRACKER_DATA = {
    LAST_BUTTON = nil,          -- آخر زر تم النقر عليه
    BUTTON_SCRIPTS = {},        -- LocalScripts المرتبطة بالأزرار
    ALL_LOCALSCRIPTS = {},      -- كل LocalScripts في اللعبة
    CLICK_HISTORY = {},         -- سجل النقرات
    ACTIVE_CONNECTIONS = {}     -- اتصالات التتبع النشطة
}

-- 🔥 جمع كل LocalScripts في اللعبة
function COLLECT_ALL_LOCALSCRIPTS()
    print("🔍 Collecting all LocalScripts...")
    
    TRACKER_DATA.ALL_LOCALSCRIPTS = {}
    
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("LocalScript") then
            local scriptData = {
                Name = obj.Name,
                Path = obj:GetFullName(),
                Parent = obj.Parent and obj.Parent.Name or "Unknown",
                ParentType = obj.Parent and obj.Parent.ClassName or "Unknown",
                Source = "N/A" -- سيتم استخراجه عند الحاجة
            }
            
            table.insert(TRACKER_DATA.ALL_LOCALSCRIPTS, scriptData)
        end
    end
    
    print("✅ Found " .. #TRACKER_DATA.ALL_LOCALSCRIPTS .. " LocalScripts")
    return TRACKER_DATA.ALL_LOCALSCRIPTS
end

-- 🔥 ربط الأزرار بـ LocalScripts
function CONNECT_BUTTONS_TO_SCRIPTS()
    print("🔗 Connecting buttons to LocalScripts...")
    
    -- تنظيف الاتصالات القديمة
    for _, conn in pairs(TRACKER_DATA.ACTIVE_CONNECTIONS) do
        conn:Disconnect()
    end
    TRACKER_DATA.ACTIVE_CONNECTIONS = {}
    TRACKER_DATA.BUTTON_SCRIPTS = {}
    
    -- البحث عن كل الأزرار
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            -- البحث عن LocalScripts داخل الزر
            local buttonScripts = {}
            
            for _, child in pairs(obj:GetDescendants()) do
                if child:IsA("LocalScript") then
                    local source = ""
                    pcall(function()
                        source = child.Source
                    end)
                    
                    local scriptData = {
                        Name = child.Name,
                        Path = child:GetFullName(),
                        Source = string.sub(source, 1, 500), -- أول 500 حرف فقط
                        FullSource = source,
                        ButtonName = obj.Name,
                        ButtonPath = obj:GetFullName()
                    }
                    
                    table.insert(buttonScripts, scriptData)
                    table.insert(TRACKER_DATA.BUTTON_SCRIPTS, scriptData)
                end
            end
            
            -- البحث عن LocalScripts في الـ Parent
            local parent = obj.Parent
            if parent then
                for _, sibling in pairs(parent:GetDescendants()) do
                    if sibling:IsA("LocalScript") and 
                       (sibling.Name:lower():find("click") or 
                        sibling.Name:lower():find("button") or
                        sibling.Name:lower():find(obj.Name:lower())) then
                        
                        local source = ""
                        pcall(function()
                            source = sibling.Source
                        end)
                        
                        local scriptData = {
                            Name = sibling.Name,
                            Path = sibling:GetFullName(),
                            Source = string.sub(source, 1, 500),
                            FullSource = source,
                            ButtonName = obj.Name,
                            ButtonPath = obj:GetFullName(),
                            Relationship = "Sibling"
                        }
                        
                        table.insert(buttonScripts, scriptData)
                        table.insert(TRACKER_DATA.BUTTON_SCRIPTS, scriptData)
                    end
                end
            end
            
            -- إذا وجدنا LocalScripts، ننشئ اتصال تتبع
            if #buttonScripts > 0 then
                local conn = obj.MouseButton1Click:Connect(function()
                    TRACK_BUTTON_CLICK(obj, buttonScripts)
                end)
                
                table.insert(TRACKER_DATA.ACTIVE_CONNECTIONS, conn)
                print("✅ Connected: " .. obj.Name .. " → " .. #buttonScripts .. " LocalScript(s)")
            end
        end
    end
    
    print("🔗 Connected " .. #TRACKER_DATA.ACTIVE_CONNECTIONS .. " buttons with LocalScripts")
    return TRACKER_DATA.BUTTON_SCRIPTS
end

-- 🔥 تتبع نقرات الأزرار
function TRACK_BUTTON_CLICK(button, buttonScripts)
    print("🎯 Button Clicked: " .. button.Name)
    
    local clickTime = os.date("%H:%M:%S")
    local clickData = {
        ButtonName = button.Name,
        ButtonPath = button:GetFullName(),
        Time = clickTime,
        Timestamp = tick(),
        LocalScripts = buttonScripts,
        TotalScripts = #buttonScripts
    }
    
    -- حفظ كآخر زر
    TRACKER_DATA.LAST_BUTTON = clickData
    
    -- إضافة للسجل
    table.insert(TRACKER_DATA.CLICK_HISTORY, clickData)
    
    -- الحفاظ على آخر 20 نقرات فقط
    if #TRACKER_DATA.CLICK_HISTORY > 20 then
        table.remove(TRACKER_DATA.CLICK_HISTORY, 1)
    end
    
    print("📝 Tracked " .. #buttonScripts .. " LocalScript(s) for this button")
    
    -- طباعة تفاصيل LocalScripts
    for i, script in ipairs(buttonScripts) do
        print("   📄 LocalScript " .. i .. ": " .. script.Name)
    end
    
    return clickData
end

-- 🔥 استخراج معلومات الزر الأخير
function GET_LAST_BUTTON_INFO()
    if not TRACKER_DATA.LAST_BUTTON then
        return nil
    end
    
    local info = {
        BasicInfo = {
            ButtonName = TRACKER_DATA.LAST_BUTTON.ButtonName,
            ButtonPath = TRACKER_DATA.LAST_BUTTON.ButtonPath,
            ClickTime = TRACKER_DATA.LAST_BUTTON.Time,
            TotalLocalScripts = TRACKER_DATA.LAST_BUTTON.TotalScripts
        },
        LocalScripts = {}
    }
    
    -- إضافة تفاصيل كل LocalScript
    for i, script in ipairs(TRACKER_DATA.LAST_BUTTON.LocalScripts) do
        table.insert(info.LocalScripts, {
            Index = i,
            Name = script.Name,
            Path = script.Path,
            SourcePreview = script.Source or "No source available",
            HasFullSource = script.FullSource and script.FullSource ~= "" and #script.FullSource > 0,
            ButtonRelation = script.Relationship or "Direct Child"
        })
    end
    
    return info
end

-- 🔥 إنشاء نص للنسخ
function CREATE_COPY_TEXT()
    local lastButton = GET_LAST_BUTTON_INFO()
    
    if not lastButton then
        return "⚠️ لم يتم النقر على أي زر بعد!\n\nاضغط على أي زر في اللعبة أولاً."
    end
    
    local text = ""
    text = text .. "🎯 ====== معلومات آخر زر تم النقر عليه ======\n\n"
    
    -- معلومات الزر الأساسية
    text = text .. "🔹 معلومات الزر:\n"
    text = text .. "   الاسم: " .. lastButton.BasicInfo.ButtonName .. "\n"
    text = text .. "   المسار: " .. lastButton.BasicInfo.ButtonPath .. "\n"
    text = text .. "   وقت النقر: " .. lastButton.BasicInfo.ClickTime .. "\n"
    text = text .. "   عدد LocalScripts: " .. lastButton.BasicInfo.TotalLocalScripts .. "\n\n"
    
    -- LocalScripts
    text = text .. "🔹 LocalScripts المرتبطة (" .. lastButton.BasicInfo.TotalLocalScripts .. "):\n"
    text = text .. string.rep("=", 50) .. "\n\n"
    
    for i, script in ipairs(lastButton.LocalScripts) do
        text = text .. "📄 LocalScript " .. i .. ":\n"
        text = text .. "   الاسم: " .. script.Name .. "\n"
        text = text .. "   المسار: " .. script.Path .. "\n"
        text = text .. "   العلاقة: " .. script.ButtonRelation .. "\n"
        
        if script.SourcePreview and script.SourcePreview ~= "N/A" then
            text = text .. "   ════════════════════════════════\n"
            text = text .. "   📝 الكود (مقتطف):\n"
            text = text .. "   " .. script.SourcePreview .. "\n"
            text = text .. "   ════════════════════════════════\n"
        else
            text = text .. "   📝 الكود: غير متوفر\n"
        end
        
        text = text .. "\n"
    end
    
    text = text .. "🎯 ====== نهاية التقرير ======\n"
    text = text .. "📱 تم إنشاءه بواسطة LocalScript Tracker\n"
    text = text .. "🕐 التاريخ: " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n"
    
    return text
end

-- 🔥 استخراج كود LocalScript كامل
function GET_FULL_LOCALSCRIPT_SOURCE(scriptIndex)
    local lastButton = GET_LAST_BUTTON_INFO()
    
    if not lastButton or not lastButton.LocalScripts[scriptIndex] then
        return nil
    end
    
    local scriptData = lastButton.LocalScripts[scriptIndex]
    
    -- البحث عن الـ LocalScript للحصول على الكود الكامل
    local scriptObject = game:GetService("HttpService"):JSONDecode('{"path":"' .. scriptData.Path .. '"}')
    
    -- محاولة استخراج الكود من الذاكرة
    for _, script in pairs(TRACKER_DATA.BUTTON_SCRIPTS) do
        if script.Path == scriptData.Path and script.FullSource then
            return {
                Name = script.Name,
                Path = script.Path,
                FullSource = script.FullSource,
                SourceLength = #script.FullSource
            }
        end
    end
    
    return nil
end

-- 🎨 إنشاء واجهة الهاتف
function CREATE_TRACKER_UI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "LocalScriptTrackerUI"
    gui.ResetOnSpawn = false
    gui.Parent = localPlayer:WaitForChild("PlayerGui")
    
    -- الإطار الرئيسي القابل للسحب
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0.95, 0, 0.9, 0)
    mainFrame.Position = UDim2.new(0.025, 0, 0.05, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = gui
    
    -- شريط العنوان
    local titleBar = Instance.new("TextButton")
    titleBar.Text = "📱 LOCALSCRIPT CLICK TRACKER - اسحب للتحريك"
    titleBar.Size = UDim2.new(1, 0, 0.07, 0)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    titleBar.TextColor3 = Color3.new(1, 1, 1)
    titleBar.Font = Enum.Font.GothamBlack
    titleBar.TextSize = 14
    titleBar.TextScaled = true
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame
    
    -- زر تحديث التتبع
    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Text = "🔄 تحديث التتبع"
    refreshBtn.Size = UDim2.new(0.48, 0, 0.07, 0)
    refreshBtn.Position = UDim2.new(0.01, 0, 0.08, 0)
    refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    refreshBtn.TextColor3 = Color3.new(1, 1, 1)
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.TextSize = 12
    refreshBtn.TextScaled = true
    refreshBtn.Parent = mainFrame
    
    -- زر نسخ المعلومات
    local copyBtn = Instance.new("TextButton")
    copyBtn.Text = "📋 نسخ معلومات الزر"
    copyBtn.Size = UDim2.new(0.48, 0, 0.07, 0)
    copyBtn.Position = UDim2.new(0.51, 0, 0.08, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
    copyBtn.TextColor3 = Color3.new(1, 1, 1)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 12
    copyBtn.TextScaled = true
    copyBtn.Parent = mainFrame
    
    -- معلومات آخر زر
    local infoFrame = Instance.new("Frame")
    infoFrame.Size = UDim2.new(0.98, 0, 0.15, 0)
    infoFrame.Position = UDim2.new(0.01, 0, 0.16, 0)
    infoFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    infoFrame.BackgroundTransparency = 0.2
    infoFrame.BorderSizePixel = 0
    infoFrame.Parent = mainFrame
    
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "InfoLabel"
    infoLabel.Text = "🔄 اضغط على أي زر في اللعبة..."
    infoLabel.Size = UDim2.new(0.96, 0, 0.9, 0)
    infoLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
    infoLabel.BackgroundTransparency = 1
    infoLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    infoLabel.Font = Enum.Font.GothamBold
    infoLabel.TextSize = 12
    infoLabel.TextWrapped = true
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.TextYAlignment = Enum.TextYAlignment.Top
    infoLabel.Parent = infoFrame
    
    -- منطقة LocalScripts
    local scriptsFrame = Instance.new("ScrollingFrame")
    scriptsFrame.Name = "ScriptsFrame"
    scriptsFrame.Size = UDim2.new(0.98, 0, 0.5, 0)
    scriptsFrame.Position = UDim2.new(0.01, 0, 0.32, 0)
    scriptsFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
    scriptsFrame.BackgroundTransparency = 0.1
    scriptsFrame.BorderSizePixel = 0
    scriptsFrame.ScrollBarThickness = 8
    scriptsFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 150)
    scriptsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scriptsFrame.Parent = mainFrame
    
    -- زر الإغلاق
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✕"
    closeBtn.Size = UDim2.new(0.08, 0, 0.07, 0)
    closeBtn.Position = UDim2.new(0.92, 0, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 16
    closeBtn.Parent = mainFrame
    
    -- تحديث معلومات الزر
    function UPDATE_BUTTON_INFO()
        local lastButton = GET_LAST_BUTTON_INFO()
        
        if not lastButton then
            infoLabel.Text = "🔄 اضغط على أي زر في اللعبة..."
            scriptsFrame:ClearAllChildren()
            return
        end
        
        -- تحديث معلومات الزر
        infoLabel.Text = string.format(
            "🎯 آخر زر: %s\n⏰ الوقت: %s\n📄 LocalScripts: %d",
            lastButton.BasicInfo.ButtonName,
            lastButton.BasicInfo.ClickTime,
            lastButton.BasicInfo.TotalLocalScripts
        )
        
        -- عرض LocalScripts
        scriptsFrame:ClearAllChildren()
        
        if #lastButton.LocalScripts == 0 then
            local noScripts = Instance.new("TextLabel")
            noScripts.Text = "⚠️ لا توجد LocalScripts مرتبطة بهذا الزر"
            noScripts.Size = UDim2.new(0.9, 0, 0.2, 0)
            noScripts.Position = UDim2.new(0.05, 0, 0.4, 0)
            noScripts.BackgroundTransparency = 1
            noScripts.TextColor3 = Color3.new(1, 1, 0)
            noScripts.Font = Enum.Font.GothamBold
            noScripts.TextSize = 14
            noScripts.TextWrapped = true
            noScripts.TextXAlignment = Enum.TextXAlignment.Center
            noScripts.Parent = scriptsFrame
            return
        end
        
        local yOffset = 5
        
        for i, script in ipairs(lastButton.LocalScripts) do
            -- إطار لكل LocalScript
            local scriptFrame = Instance.new("Frame")
            scriptFrame.Name = "Script_" .. i
            scriptFrame.Size = UDim2.new(0.96, 0, 0, 80)
            scriptFrame.Position = UDim2.new(0.02, 0, 0, yOffset)
            scriptFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            scriptFrame.BackgroundTransparency = 0.2
            scriptFrame.BorderSizePixel = 0
            scriptFrame.Parent = scriptsFrame
            
            -- اسم الـ LocalScript
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Text = "📄 " .. script.Name
            nameLabel.Size = UDim2.new(0.7, 0, 0.25, 0)
            nameLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.TextColor3 = Color3.new(1, 1, 1)
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 12
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.Parent = scriptFrame
            
            -- المسار
            local pathLabel = Instance.new("TextLabel")
            pathLabel.Text = "📍 " .. script.Path
            pathLabel.Size = UDim2.new(0.7, 0, 0.2, 0)
            pathLabel.Position = UDim2.new(0.02, 0, 0.3, 0)
            pathLabel.BackgroundTransparency = 1
            pathLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            pathLabel.Font = Enum.Font.Gotham
            pathLabel.TextSize = 9
            pathLabel.TextXAlignment = Enum.TextXAlignment.Left
            pathLabel.TextTruncate = Enum.TextTruncate.AtEnd
            pathLabel.Parent = scriptFrame
            
            -- العلاقة
            local relationLabel = Instance.new("TextLabel")
            relationLabel.Text = "🔗 " .. script.ButtonRelation
            relationLabel.Size = UDim2.new(0.7, 0, 0.2, 0)
            relationLabel.Position = UDim2.new(0.02, 0, 0.5, 0)
            relationLabel.BackgroundTransparency = 1
            relationLabel.TextColor3 = Color3.fromRGB(150, 150, 255)
            relationLabel.Font = Enum.Font.Gotham
            relationLabel.TextSize = 10
            relationLabel.TextXAlignment = Enum.TextXAlignment.Left
            relationLabel.Parent = scriptFrame
            
            -- زر نسخ الكود الكامل
            local copyScriptBtn = Instance.new("TextButton")
            copyScriptBtn.Name = "CopyScript_" .. i
            copyScriptBtn.Text = "📋 نسخ الكود"
            copyScriptBtn.Size = UDim2.new(0.25, 0, 0.4, 0)
            copyScriptBtn.Position = UDim2.new(0.72, 0, 0.3, 0)
            copyScriptBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
            copyScriptBtn.TextColor3 = Color3.new(1, 1, 1)
            copyScriptBtn.Font = Enum.Font.GothamBold
            copyScriptBtn.TextSize = 10
            copyScriptBtn.TextScaled = true
            copyScriptBtn.Parent = scriptFrame
            
            -- زر عرض مقتطف
            local previewBtn = Instance.new("TextButton")
            previewBtn.Text = "👁️ عرض"
            previewBtn.Size = UDim2.new(0.12, 0, 0.4, 0)
            previewBtn.Position = UDim2.new(0.86, 0, 0.3, 0)
            previewBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
            previewBtn.TextColor3 = Color3.new(1, 1, 1)
            previewBtn.Font = Enum.Font.GothamBold
            previewBtn.TextSize = 10
            previewBtn.TextScaled = true
            previewBtn.Parent = scriptFrame
            
            -- أحداث الأزرار
            copyScriptBtn.MouseButton1Click:Connect(function()
                local scriptSource = GET_FULL_LOCALSCRIPT_SOURCE(i)
                
                if scriptSource and scriptSource.FullSource then
                    local copyText = "📄 LocalScript: " .. scriptSource.Name .. "\n"
                    copyText = copyText .. "📍 Path: " .. scriptSource.Path .. "\n"
                    copyText = copyText .. string.rep("=", 50) .. "\n\n"
                    copyText = copyText .. scriptSource.FullSource .. "\n\n"
                    copyText = copyText .. string.rep("=", 50) .. "\n"
                    copyText = copyText .. "📏 الطول: " .. scriptSource.SourceLength .. " حرف"
                    
                    SHOW_COPY_WINDOW("LocalScript: " .. scriptSource.Name, copyText)
                else
                    copyScriptBtn.Text = "⚠️ لا يوجد كود"
                    task.wait(1)
                    copyScriptBtn.Text = "📋 نسخ الكود"
                end
            end)
            
            previewBtn.MouseButton1Click:Connect(function()
                if script.SourcePreview and script.SourcePreview ~= "N/A" then
                    SHOW_COPY_WINDOW("مقتطف: " .. script.Name, script.SourcePreview)
                else
                    previewBtn.Text = "⚠️ لا يوجد"
                    task.wait(1)
                    previewBtn.Text = "👁️ عرض"
                end
            end)
            
            yOffset = yOffset + 85
        end
    end
    
    -- نافذة النسخ
    function SHOW_COPY_WINDOW(title, text)
        local copyGui = Instance.new("ScreenGui")
        copyGui.Parent = localPlayer.PlayerGui
        
        local copyFrame = Instance.new("Frame")
        copyFrame.Size = UDim2.new(0.95, 0, 0.85, 0)
        copyFrame.Position = UDim2.new(0.025, 0, 0.075, 0)
        copyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
        copyFrame.Parent = copyGui
        
        local copyTitle = Instance.new("TextLabel")
        copyTitle.Text = "📋 " .. title
        copyTitle.Size = UDim2.new(0.9, 0, 0.06, 0)
        copyTitle.Position = UDim2.new(0.05, 0, 0.02, 0)
        copyTitle.BackgroundTransparency = 1
        copyTitle.TextColor3 = Color3.new(1, 1, 1)
        copyTitle.Font = Enum.Font.GothamBlack
        copyTitle.TextSize = 14
        copyTitle.TextXAlignment = Enum.TextXAlignment.Center
        copyTitle.Parent = copyFrame
        
        local copyBox = Instance.new("TextBox")
        copyBox.Text = text
        copyBox.Size = UDim2.new(0.9, 0, 0.8, 0)
        copyBox.Position = UDim2.new(0.05, 0, 0.1, 0)
        copyBox.MultiLine = true
        copyBox.TextWrapped = false
        copyBox.ClearTextOnFocus = false
        copyBox.BackgroundTransparency = 1
        copyBox.TextColor3 = Color3.new(0, 1, 0)
        copyBox.Font = Enum.Font.Code
        copyBox.TextSize = 11
        copyBox.TextXAlignment = Enum.TextXAlignment.Left
        copyBox.TextYAlignment = Enum.TextYAlignment.Top
        copyBox.Parent = copyFrame
        
        -- تحديد النص للنسخ
        copyBox:CaptureFocus()
        copyBox.SelectionStart = 1
        copyBox.CursorPosition = #text
        
        local closeBtn = Instance.new("TextButton")
        closeBtn.Text = "✓ TEXT SELECTED - COPY NOW"
        closeBtn.Size = UDim2.new(0.9, 0, 0.07, 0)
        closeBtn.Position = UDim2.new(0.05, 0, 0.93, 0)
        closeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        closeBtn.TextColor3 = Color3.new(1, 1, 1)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.Parent = copyFrame
        
        closeBtn.MouseButton1Click:Connect(function()
            copyGui:Destroy()
        end)
    end
    
    -- أحداث الأزرار
    refreshBtn.MouseButton1Click:Connect(function()
        refreshBtn.Text = "⏳ جاري التحديث..."
        refreshBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        
        task.spawn(function()
            COLLECT_ALL_LOCALSCRIPTS()
            CONNECT_BUTTONS_TO_SCRIPTS()
            UPDATE_BUTTON_INFO()
            
            refreshBtn.Text = "✅ تم التحديث"
            refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            
            task.wait(1)
            refreshBtn.Text = "🔄 تحديث التتبع"
            refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
        end)
    end)
    
    copyBtn.MouseButton1Click:Connect(function()
        local copyText = CREATE_COPY_TEXT()
        
        if copyText then
            SHOW_COPY_WINDOW("معلومات آخر زر", copyText)
            copyBtn.Text = "✅ تم إنشاء النص"
            
            task.wait(1)
            copyBtn.Text = "📋 نسخ معلومات الزر"
        else
            copyBtn.Text = "⚠️ لا يوجد زر"
            task.wait(1)
            copyBtn.Text = "📋 نسخ معلومات الزر"
        end
    end)
    
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
    
    -- تحديث تلقائي
    task.spawn(function()
        while gui and gui.Parent do
            UPDATE_BUTTON_INFO()
            wait(1)
        end
    end)
    
    -- التهيئة التلقائية
    task.spawn(function()
        wait(1)
        refreshBtn.Text = "⏳ التهيئة التلقائية..."
        COLLECT_ALL_LOCALSCRIPTS()
        CONNECT_BUTTONS_TO_SCRIPTS()
        UPDATE_BUTTON_INFO()
        refreshBtn.Text = "🔄 تحديث التتبع"
    end)
    
    return gui
end

-- ============================================
-- 🚀 التشغيل الفوري
-- ============================================

CREATE_TRACKER_UI()

print("\n" .. string.rep("📱", 60))
print("📱 LOCALSCRIPT CLICK TRACKER LOADED!")
print("🎯 Tracks LocalScripts from button clicks")
print("📱 Mobile Interface Ready")
print("✨ Features:")
print("   • Auto-tracks all button clicks")
print("   • Finds and displays connected LocalScripts")
print("   • Copy full LocalScript source code")
print("   • Draggable mobile interface")
print("   • Auto-updates when buttons are clicked")
print(string.rep("📱", 60))

print("\n🎯 How it works:")
print("   1. Click any button in the game")
print("   2. Tracker automatically finds connected LocalScripts")
print("   3. View and copy LocalScript source code")
print("   4. Copy full button information")

print("\n📝 Usage:")
print("   1. Click any button in the game")
print("   2. Click 📋 نسخ معلومات الزر for full report")
print("   3. Click 📋 نسخ الكود on any LocalScript")
print("   4. Copy text from the popup window")
