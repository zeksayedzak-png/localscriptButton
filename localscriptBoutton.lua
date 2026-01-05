-- ============================================
-- 📱 زرز 🎯 - تتبع أي زر في اللعبة بس
-- ============================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

print("🎯 زرز جاري التحميل...")

-- 🔧 المتغيرات
local lastClickedButton = nil
local trackedButtons = {}
local buttonConnections = {}

-- 🎯 دالة تتبع أي زر
function trackButton(button)
    if not button or trackedButtons[button] then return end
    
    trackedButtons[button] = true
    
    local function onClick()
        lastClickedButton = button
        analyzeButton(button)
    end
    
    -- محاولة ربط كل أنواع الأحداث
    local connections = {}
    
    -- MouseButton1Click
    local success, conn = pcall(function()
        return button.MouseButton1Click:Connect(onClick)
    end)
    if success then table.insert(connections, conn) end
    
    -- Activated
    success, conn = pcall(function()
        return button.Activated:Connect(onClick)
    end)
    if success then table.insert(connections, conn) end
    
    -- MouseButton1Down
    success, conn = pcall(function()
        return button.MouseButton1Down:Connect(onClick)
    end)
    if success then table.insert(connections, conn) end
    
    -- MouseButton1Up
    success, conn = pcall(function()
        return button.MouseButton1Up:Connect(onClick)
    end)
    if success then table.insert(connections, conn) end
    
    -- TouchTap
    success, conn = pcall(function()
        return button.TouchTap:Connect(onClick)
    end)
    if success then table.insert(connections, conn) end
    
    buttonConnections[button] = connections
end

-- 🔍 دالة تحليل الزر
function analyzeButton(button)
    if not button then return end
    
    print("\n" .. string.rep("🎯", 40))
    print("🎯 زر تم النقر عليه!")
    print("📝 الاسم: " .. button.Name)
    print("📁 النوع: " .. button.ClassName)
    print("📍 المسار: " .. button:GetFullName())
    print(string.rep("🎯", 40))
    
    -- البحث عن LocalScripts داخل الزر
    local localScripts = {}
    for _, child in pairs(button:GetDescendants()) do
        if child:IsA("LocalScript") then
            local source = ""
            pcall(function() source = child.Source end)
            
            table.insert(localScripts, {
                Name = child.Name,
                Path = child:GetFullName(),
                SourcePreview = string.sub(source, 1, 200)
            })
        end
    end
    
    -- البحث في الـ Parent
    local parentScripts = {}
    local parent = button.Parent
    if parent then
        for _, child in pairs(parent:GetDescendants()) do
            if child:IsA("LocalScript") and child.Name:find(button.Name) then
                local source = ""
                pcall(function() source = child.Source end)
                
                table.insert(parentScripts, {
                    Name = child.Name,
                    Path = child:GetFullName(),
                    Relationship = "Parent Script",
                    SourcePreview = string.sub(source, 1, 200)
                })
            end
        end
    end
    
    -- البحث عن Remotes
    local remotesFound = {}
    for _, service in pairs({
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService")
    }) do
        pcall(function()
            for _, child in pairs(service:GetDescendants()) do
                if (child:IsA("RemoteEvent") or child:IsA("RemoteFunction")) and
                   child.Name:find(button.Name) then
                    table.insert(remotesFound, {
                        Type = child.ClassName,
                        Name = child.Name,
                        Path = child:GetFullName()
                    })
                end
            end
        end)
    end
    
    -- عرض النتائج
    print("\n📊 النتائج:")
    print("📄 LocalScripts داخل الزر: " .. #localScripts)
    print("📄 LocalScripts في الـ Parent: " .. #parentScripts)
    print("🔗 Remotes مرتبطة: " .. #remotesFound)
    
    -- عرض تفاصيل LocalScripts
    if #localScripts > 0 then
        print("\n📝 LocalScripts داخل الزر:")
        for i, script in ipairs(localScripts) do
            print("  " .. i .. ". " .. script.Name)
            if script.SourcePreview and script.SourcePreview ~= "" then
                print("     📜: " .. script.SourcePreview)
            end
        end
    end
    
    -- عرض تفاصيل Remotes
    if #remotesFound > 0 then
        print("\n🔗 Remotes مرتبطة:")
        for i, remote in ipairs(remotesFound) do
            print("  " .. i .. ". " .. remote.Type .. ": " .. remote.Name)
        end
    end
    
    -- إنشاء نص للمساعدة في النسخ
    local infoText = "🎯 === معلومات الزر ===\n"
    infoText = infoText .. "الاسم: " .. button.Name .. "\n"
    infoText = infoText .. "النوع: " .. button.ClassName .. "\n"
    infoText = infoText .. "المسار: " .. button:GetFullName() .. "\n"
    infoText = infoText .. "الوقت: " .. os.date("%H:%M:%S") .. "\n\n"
    
    infoText = infoText .. "📄 LocalScripts داخل الزر (" .. #localScripts .. "):\n"
    for i, script in ipairs(localScripts) do
        infoText = infoText .. i .. ". " .. script.Name .. "\n"
        infoText = infoText .. "   المسار: " .. script.Path .. "\n"
        if script.SourcePreview and script.SourcePreview ~= "" then
            infoText = infoText .. "   الكود: " .. script.SourcePreview .. "\n"
        end
        infoText = infoText .. "\n"
    end
    
    infoText = infoText .. "🔗 Remotes مرتبطة (" .. #remotesFound .. "):\n"
    for i, remote in ipairs(remotesFound) do
        infoText = infoText .. i .. ". " .. remote.Type .. ": " .. remote.Name .. "\n"
        infoText = infoText .. "   المسار: " .. remote.Path .. "\n\n"
    end
    
    -- عرض في TextBox لو وجد
    if scriptInfoBox then
        scriptInfoBox.Text = infoText
    else
        -- إنشاء واجهة بسيطة لعرض المعلومات
        createInfoGUI(infoText)
    end
end

-- 🎨 دالة إنشاء واجهة عرض المعلومات
function createInfoGUI(infoText)
    local gui = Instance.new("ScreenGui")
    gui.Name = "زرز_معلومات"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0.8, 0)
    frame.Position = UDim2.new(0.05, 0, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    
    local title = Instance.new("TextLabel")
    title.Text = "🎯 معلومات الزر"
    title.Size = UDim2.new(1, 0, 0.08, 0)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.Parent = frame
    
    scriptInfoBox = Instance.new("TextBox")
    scriptInfoBox.Text = infoText
    scriptInfoBox.Size = UDim2.new(0.96, 0, 0.85, 0)
    scriptInfoBox.Position = UDim2.new(0.02, 0, 0.1, 0)
    scriptInfoBox.MultiLine = true
    scriptInfoBox.TextWrapped = false
    scriptInfoBox.ClearTextOnFocus = false
    scriptInfoBox.BackgroundTransparency = 1
    scriptInfoBox.TextColor3 = Color3.fromRGB(0, 255, 0)
    scriptInfoBox.Font = Enum.Font.Code
    scriptInfoBox.TextSize = 11
    scriptInfoBox.TextXAlignment = Enum.TextXAlignment.Left
    scriptInfoBox.TextYAlignment = Enum.TextYAlignment.Top
    scriptInfoBox.Parent = frame
    
    -- تحديد النص تلقائياً للنسخ
    scriptInfoBox:CaptureFocus()
    scriptInfoBox.SelectionStart = 1
    scriptInfoBox.CursorPosition = #infoText
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✅ انسخ النص (CTRL+C)"
    closeBtn.Size = UDim2.new(0.96, 0, 0.06, 0)
    closeBtn.Position = UDim2.new(0.02, 0, 0.96, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = frame
    
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        scriptInfoBox = nil
    end)
    
    return gui
end

-- 🔍 دالة البحث عن الأزرار وتتبعها
function scanAndTrackButtons()
    print("🔍 جاري البحث عن الأزرار...")
    
    -- أنواع الأزرار للبحث عنها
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
        "GamepassButton",
        "GuiButton"
    }
    
    local foundCount = 0
    
    -- البحث في أماكن مختلفة
    local locations = {
        playerGui,
        game:GetService("Workspace"),
        game:GetService("StarterGui"),
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService")
    }
    
    for _, location in pairs(locations) do
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                -- التحقق إذا كان من أنواع الأزرار
                for _, btnType in pairs(buttonTypes) do
                    if obj.ClassName == btnType then
                        -- تجاهل أزرار السكريبت نفسه
                        if not obj:IsDescendantOf(script.Parent) then
                            trackButton(obj)
                            foundCount = foundCount + 1
                            break
                        end
                    end
                end
            end
        end)
    end
    
    print("✅ تم تتبع " .. foundCount .. " زر في اللعبة")
    
    -- مراقبة الأزرار الجديدة
    game.DescendantAdded:Connect(function(obj)
        wait(0.1)
        for _, btnType in pairs(buttonTypes) do
            if obj.ClassName == btnType then
                if not obj:IsDescendantOf(script.Parent) then
                    trackButton(obj)
                end
                break
            end
        end
    end)
end

-- 🎨 إنشاء زر مساعد في الشاشة
function createHelperButton()
    local gui = Instance.new("ScreenGui")
    gui.Name = "زرز_مساعد"
    gui.ResetOnSpawn = false
    gui.Parent = playerGui
    
    local btn = Instance.new("TextButton")
    btn.Text = "🎯 زرز"
    btn.Size = UDim2.new(0, 60, 0, 60)
    btn.Position = UDim2.new(1, -70, 0.5, -30)
    btn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBlack
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.Parent = gui
    
    btn.MouseButton1Click:Connect(function()
        if lastClickedButton then
            analyzeButton(lastClickedButton)
        else
            print("⚠️ اضغط على أي زر في اللعبة أولاً!")
        end
    end)
    
    return btn
end

-- 🚀 بدء التشغيل
task.spawn(function()
    wait(1)
    
    print("\n" .. string.rep("🎯", 40))
    print("🎯 زرز - جاهز للعمل!")
    print("📱 اضغط على أي زر في اللعبة")
    print("🎯 ثم اضغط على زر 'زرز' في الشاشة")
    print(string.rep("🎯", 40))
    
    -- تتبع الأزرار
    scanAndTrackButtons()
    
    -- إنشاء زر المساعد
    createHelperButton()
    
    -- رسالة تذكير
    wait(3)
    print("\n💡 تلميحة:")
    print("1. اضغط على أي زر في اللعبة")
    print("2. اضغط على زر 🎯 زرز في الشاشة")
    print("3. انسخ المعلومات من النافذة")
end)
