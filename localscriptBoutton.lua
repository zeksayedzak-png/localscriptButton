-- ============================================
-- 📱 زرز 🎯 - زر آخر زر تضغط عليه
-- للهاتف: loadstring(game:HttpGet("رابط_هذا_الكود"))()
-- ============================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

print("🎯 زرز جاري التحميل...")

-- 🔧 المتغيرات الأساسية
local lastClickedButton = nil
local buttonHistory = {}
local activeConnections = {}

-- 🎨 إنشاء واجهة بسيطة
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "زرز_GUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- 📊 الإطار الرئيسي
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0.95, 0, 0.4, 0)
mainFrame.Position = UDim2.new(0.025, 0, 0.55, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- 🎯 العنوان
local title = Instance.new("TextLabel")
title.Text = "🎯 زرز - أخر زر"
title.Size = UDim2.new(1, 0, 0.12, 0)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextScaled = true
title.BorderSizePixel = 0
title.Parent = mainFrame

-- 📱 معلومات الزر
local infoBox = Instance.new("TextBox")
infoBox.Name = "InfoBox"
infoBox.Text = "🔄 اضغط على أي زر في اللعبة..."
infoBox.Size = UDim2.new(0.96, 0, 0.65, 0)
infoBox.Position = UDim2.new(0.02, 0, 0.14, 0)
infoBox.MultiLine = true
infoBox.TextWrapped = true
infoBox.ClearTextOnFocus = false
infoBox.BackgroundTransparency = 1
infoBox.TextColor3 = Color3.fromRGB(0, 255, 0)
infoBox.Font = Enum.Font.Code
infoBox.TextSize = 12
infoBox.TextXAlignment = Enum.TextXAlignment.Left
infoBox.TextYAlignment = Enum.TextYAlignment.Top
infoBox.Parent = mainFrame

-- 📋 زر نسخ
local copyBtn = Instance.new("TextButton")
copyBtn.Text = "📋 نسخ المعلومات"
copyBtn.Size = UDim2.new(0.96, 0, 0.1, 0)
copyBtn.Position = UDim2.new(0.02, 0, 0.8, 0)
copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 14
copyBtn.TextScaled = true
copyBtn.Parent = mainFrame

-- 🔄 زر تحديث
local refreshBtn = Instance.new("TextButton")
refreshBtn.Text = "🔄 تحديث الأزرار"
refreshBtn.Size = UDim2.new(0.96, 0, 0.1, 0)
refreshBtn.Position = UDim2.new(0.02, 0, 0.91, 0)
refreshBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 14
refreshBtn.TextScaled = true
refreshBtn.Parent = mainFrame

-- 🔍 دالة البحث عن السكريبتات
function findScripts(button)
    local foundScripts = {}
    
    -- 🔎 البحث في الزر نفسه
    for _, child in pairs(button:GetDescendants()) do
        if child:IsA("LocalScript") or child:IsA("Script") then
            local source = ""
            pcall(function()
                source = child.Source
            end)
            
            table.insert(foundScripts, {
                Type = child.ClassName,
                Name = child.Name,
                Path = child:GetFullName(),
                Source = string.sub(source, 1, 500)
            })
        end
    end
    
    -- 🔎 البحث في الـ Parent
    local parent = button.Parent
    if parent then
        for _, child in pairs(parent:GetDescendants()) do
            if (child:IsA("LocalScript") or child:IsA("Script")) and 
               child.Name:lower():find(button.Name:lower()) then
                local source = ""
                pcall(function()
                    source = child.Source
                end)
                
                table.insert(foundScripts, {
                    Type = child.ClassName,
                    Name = child.Name,
                    Path = child:GetFullName(),
                    Source = string.sub(source, 1, 500)
                })
            end
        end
    end
    
    -- 🔎 البحث عن Remotes
    for _, service in pairs({
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("ServerStorage")
    }) do
        pcall(function()
            for _, child in pairs(service:GetDescendants()) do
                if (child:IsA("RemoteEvent") or child:IsA("RemoteFunction")) and
                   child.Name:lower():find(button.Name:lower()) then
                    table.insert(foundScripts, {
                        Type = child.ClassName,
                        Name = child.Name,
                        Path = child:GetFullName(),
                        Source = "Remote - لا يوجد سورس"
                    })
                end
            end
        end)
    end
    
    return foundScripts
end

-- 🎯 دالة تحديث المعلومات
function updateButtonInfo(button)
    if not button then return end
    
    -- حفظ الزر الأخير
    lastClickedButton = button
    
    -- جمع المعلومات
    local buttonName = button.Name
    local buttonType = button.ClassName
    local buttonPath = button:GetFullName()
    local clickTime = os.date("%H:%M:%S")
    
    -- البحث عن السكريبتات
    local scripts = findScripts(button)
    
    -- بناء النص
    local infoText = ""
    infoText = infoText .. "🎯 ==== معلومات آخر زر ====\n\n"
    infoText = infoText .. "🔹 معلومات الزر:\n"
    infoText = infoText .. "   الاسم: " .. buttonName .. "\n"
    infoText = infoText .. "   النوع: " .. buttonType .. "\n"
    infoText = infoText .. "   المسار: " .. buttonPath .. "\n"
    infoText = infoText .. "   وقت النقر: " .. clickTime .. "\n\n"
    
    infoText = infoText .. "🔹 السكريبتات (" .. #scripts .. "):\n"
    infoText = infoText .. string.rep("═", 40) .. "\n\n"
    
    if #scripts == 0 then
        infoText = infoText .. "⚠️ لا توجد سكريبتات مرتبطة\n\n"
    else
        for i, script in ipairs(scripts) do
            infoText = infoText .. "📄 " .. script.Type .. " #" .. i .. ":\n"
            infoText = infoText .. "   الاسم: " .. script.Name .. "\n"
            infoText = infoText .. "   المسار: " .. script.Path .. "\n"
            
            if script.Source and script.Source ~= "" then
                infoText = infoText .. "   ═══════════\n"
                infoText = infoText .. "   📝 الكود:\n"
                infoText = infoText .. "   " .. script.Source .. "\n"
                infoText = infoText .. "   ═══════════\n"
            end
            
            infoText = infoText .. "\n"
        end
    end
    
    infoText = infoText .. "🎯 ==== نهاية التقرير ====\n"
    infoText = infoText .. "📱 تم التتبع بواسطة زرز\n"
    infoText = infoText .. "🕐 " .. os.date("%Y-%m-%d %H:%M:%S")
    
    -- تحديث الواجهة
    infoBox.Text = infoText
    
    -- طباعة في الكونسول
    print("\n🎯 زر جديد تم النقر عليه!")
    print("   الاسم: " .. buttonName)
    print("   النوع: " .. buttonType)
    print("   السكريبتات: " .. #scripts)
    
    return infoText
end

-- 🔗 دالة ربط كل الأزرار
function connectAllButtons()
    -- فصل الاتصالات القديمة
    for _, conn in pairs(activeConnections) do
        pcall(function() conn:Disconnect() end)
    end
    activeConnections = {}
    
    -- بحث عن كل أنواع الأزرار
    local buttonTypes = {
        "TextButton",
        "ImageButton",
        "TextLabel",
        "ImageLabel",
        "Frame",
        "ScrollingFrame",
        "TooltipButton",
        "PurchaseButton",
        "RobuxButton",
        "GamepassButton"
    }
    
    local totalButtons = 0
    
    -- البحث في كل الأماكن
    local searchLocations = {
        playerGui,
        game:GetService("StarterGui"),
        game:GetService("Workspace"),
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService")
    }
    
    for _, location in pairs(searchLocations) do
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                -- تحقق إذا كان من أنواع الأزرار
                local isButton = false
                for _, btnType in pairs(buttonTypes) do
                    if obj.ClassName == btnType then
                        isButton = true
                        break
                    end
                end
                
                if isButton then
                    -- محاولة ربط بـ MouseButton1Click
                    local success, conn = pcall(function()
                        return obj.MouseButton1Click:Connect(function()
                            updateButtonInfo(obj)
                        end)
                    end)
                    
                    if success and conn then
                        table.insert(activeConnections, conn)
                        totalButtons = totalButtons + 1
                    else
                        -- محاولة ربط بـ Activated
                        success, conn = pcall(function()
                            return obj.Activated:Connect(function()
                                updateButtonInfo(obj)
                            end)
                        end)
                        
                        if success and conn then
                            table.insert(activeConnections, conn)
                            totalButtons = totalButtons + 1
                        else
                            -- محاولة ربط بـ MouseButton1Down
                            success, conn = pcall(function()
                                return obj.MouseButton1Down:Connect(function()
                                    updateButtonInfo(obj)
                                end)
                            end)
                            
                            if success and conn then
                                table.insert(activeConnections, conn)
                                totalButtons = totalButtons + 1
                            end
                        end
                    end
                end
            end
        end)
    end
    
    print("✅ تم ربط " .. totalButtons .. " زر")
    infoBox.Text = "✅ جاهز! اضغط على أي زر\n\n🔄 تم ربط " .. totalButtons .. " زر"
end

-- 📋 دالة نسخ المعلومات
function copyToClipboard()
    if lastClickedButton then
        -- عرض نافذة النسخ
        local copyGui = Instance.new("ScreenGui")
        copyGui.Parent = playerGui
        
        local copyFrame = Instance.new("Frame")
        copyFrame.Size = UDim2.new(0.95, 0, 0.8, 0)
        copyFrame.Position = UDim2.new(0.025, 0, 0.1, 0)
        copyFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 30)
        copyFrame.Parent = copyGui
        
        local copyBox = Instance.new("TextBox")
        copyBox.Text = infoBox.Text
        copyBox.Size = UDim2.new(0.9, 0, 0.85, 0)
        copyBox.Position = UDim2.new(0.05, 0, 0.05, 0)
        copyBox.MultiLine = true
        copyBox.TextWrapped = true
        copyBox.ClearTextOnFocus = false
        copyBox.BackgroundTransparency = 0.5
        copyBox.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        copyBox.TextColor3 = Color3.fromRGB(0, 255, 0)
        copyBox.Font = Enum.Font.Code
        copyBox.TextSize = 12
        copyBox.TextXAlignment = Enum.TextXAlignment.Left
        copyBox.TextYAlignment = Enum.TextYAlignment.Top
        copyBox.Parent = copyFrame
        
        -- تحديد النص تلقائياً
        copyBox:CaptureFocus()
        copyBox.SelectionStart = 1
        copyBox.CursorPosition = #copyBox.Text
        
        -- زر الإغلاق
        local closeBtn = Instance.new("TextButton")
        closeBtn.Text = "✅ النص محدد - انسخ الآن (CTRL+C)"
        closeBtn.Size = UDim2.new(0.9, 0, 0.08, 0)
        closeBtn.Position = UDim2.new(0.05, 0, 0.92, 0)
        closeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        closeBtn.TextColor3 = Color3.new(1, 1, 1)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 14
        closeBtn.Parent = copyFrame
        
        closeBtn.MouseButton1Click:Connect(function()
            copyGui:Destroy()
            copyBtn.Text = "✅ تم النسخ!"
            task.wait(1)
            copyBtn.Text = "📋 نسخ المعلومات"
        end)
    else
        copyBtn.Text = "⚠️ اضغط على زر أولاً!"
        task.wait(1)
        copyBtn.Text = "📋 نسخ المعلومات"
    end
end

-- 🔄 أحداث الأزرار
copyBtn.MouseButton1Click:Connect(copyToClipboard)

refreshBtn.MouseButton1Click:Connect(function()
    refreshBtn.Text = "⏳ جاري البحث..."
    refreshBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
    
    task.spawn(function()
        connectAllButtons()
        
        refreshBtn.Text = "✅ تم التحديث"
        refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        
        task.wait(1)
        refreshBtn.Text = "🔄 تحديث الأزرار"
        refreshBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 150)
    end)
end)

-- 🚀 البدء التلقائي
task.spawn(function()
    wait(1)
    connectAllButtons()
    
    print("\n" .. string.rep("🎯", 40))
    print("🎯 زرز - جاهز للاستخدام!")
    print("📱 اضغط على أي زر في اللعبة")
    print("📋 ثم اضغط على 'نسخ المعلومات'")
    print(string.rep("🎯", 40))
    
    infoBox.Text = "✅ جاهز!\n\nاضغط على أي زر في اللعبة\nثم اضغط على 📋 نسخ المعلومات"
end)

-- رابط إضافي لأزرار الدخول
task.spawn(function()
    wait(3)
    
    -- البحث عن أزرار Gamepass
    for _, obj in pairs(game:GetDescendants()) do
        if obj.Name:lower():find("gamepass") or 
           obj.Name:lower():find("robux") or 
           obj.Name:lower():find("purchase") or
           obj.Name:lower():find("buy") then
           
           print("💰 وجدت زر شراء: " .. obj.Name)
        end
    end
end)
