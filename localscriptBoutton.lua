-- ============================================
-- 📱 UNIVERSAL CLICK TRACKER - لكل أنواع الأزرار
-- ============================================

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

print("📱 UNIVERSAL CLICK TRACKER LOADING...")

-- 🔍 أنواع الأزرار المدعومة
local BUTTON_TYPES = {
    "TextButton",
    "ImageButton",
    "TextLabel",              -- أحياناً تستخدم كأزرار
    "ImageLabel",             -- أحياناً تستخدم كأزرار
    "TooltipButton",          -- أزرار Robux/Gamepass
    "PurchaseButton",
    "RobuxButton",
    "GamepassButton",
    "Frame",                  -- ممكن يكون زر
    "ScrollingFrame",         -- ممكن يكون زر
    "GuiButton",
    "GuiBase2d"               -- كل أنواع الـ GUI
}

-- 🔍 بيانات التتبع الموسعة
local TRACKER_DATA = {
    BUTTON_SCRIPTS = {},
    ALL_LOCALSCRIPTS = {},
    CLICK_HISTORY = {},
    ACTIVE_CONNECTIONS = {},
    
    -- إحصاءات
    STATS = {
        TotalButtons = 0,
        RobuxButtons = 0,
        GamepassButtons = 0,
        PurchaseButtons = 0,
        OtherButtons = 0
    }
}

-- 🔥 دالة محسنة للبحث عن LocalScripts
function FIND_LOCALSCRIPTS_FOR_OBJECT(obj, searchDepth)
    searchDepth = searchDepth or 3  -- عمق البحث الافتراضي
    
    local foundScripts = {}
    
    -- البحث داخل الكائن نفسه
    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("LocalScript") then
            local success, source = pcall(function()
                return child.Source
            end)
            
            table.insert(foundScripts, {
                Name = child.Name,
                Path = child:GetFullName(),
                Source = success and string.sub(source, 1, 1000) or "N/A",
                FullSource = success and source or nil,
                Location = "Inside Object",
                ButtonName = obj.Name,
                ButtonType = obj.ClassName
            })
        end
    end
    
    -- البحث في الآباء (حتى عمق معين)
    local parent = obj.Parent
    local depth = 0
    
    while parent and depth < searchDepth do
        for _, sibling in pairs(parent:GetDescendants()) do
            if sibling:IsA("LocalScript") then
                -- تحقق إذا كان السكريبت مرتبطاً بالزر
                local isRelated = false
                local scriptName = sibling.Name:lower()
                local buttonName = obj.Name:lower()
                
                -- تحقق من العلاقة بالأسماء
                if scriptName:find(buttonName) or 
                   scriptName:find("click") or 
                   scriptName:find("button") or
                   scriptName:find("purchase") or
                   scriptName:find("buy") or
                   scriptName:find("robux") or
                   scriptName:find("gamepass") then
                    isRelated = true
                end
                
                if isRelated then
                    local success, source = pcall(function()
                        return sibling.Source
                    end)
                    
                    table.insert(foundScripts, {
                        Name = sibling.Name,
                        Path = sibling:GetFullName(),
                        Source = success and string.sub(source, 1, 1000) or "N/A",
                        FullSource = success and source or nil,
                        Location = "Parent Level " .. (depth + 1),
                        ButtonName = obj.Name,
                        ButtonType = obj.ClassName,
                        Relationship = "Name Relation"
                    })
                end
            end
        end
        
        parent = parent.Parent
        depth = depth + 1
    end
    
    -- البحث في الخدمات المشتركة
    local function searchInServices()
        local services = {
            game:GetService("ReplicatedStorage"),
            game:GetService("ServerScriptService"),
            game:GetService("StarterPlayer"),
            game:GetService("StarterGui")
        }
        
        for _, service in pairs(services) do
            if service then
                for _, script in pairs(service:GetDescendants()) do
                    if script:IsA("LocalScript") then
                        local scriptName = script.Name:lower()
                        local buttonName = obj.Name:lower()
                        
                        -- تحقق من العلاقة
                        if scriptName:find(buttonName) then
                            local success, source = pcall(function()
                                return script.Source
                            end)
                            
                            table.insert(foundScripts, {
                                Name = script.Name,
                                Path = script:GetFullName(),
                                Source = success and string.sub(source, 1, 1000) or "N/A",
                                FullSource = success and source or nil,
                                Location = "Service: " .. service.Name,
                                ButtonName = obj.Name,
                                ButtonType = obj.ClassName,
                                Relationship = "Service Script"
                            })
                        end
                    end
                end
            end
        end
    end
    
    searchInServices()
    
    return foundScripts
end

-- 🔥 ربط كل أنواع الأزرار
function CONNECT_ALL_BUTTONS()
    print("🔗 Connecting to ALL button types...")
    
    -- تنظيف الاتصالات القديمة
    for _, conn in pairs(TRACKER_DATA.ACTIVE_CONNECTIONS) do
        pcall(function() conn:Disconnect() end)
    end
    TRACKER_DATA.ACTIVE_CONNECTIONS = {}
    TRACKER_DATA.BUTTON_SCRIPTS = {}
    
    -- إعادة تعيين الإحصائيات
    TRACKER_DATA.STATS = {
        TotalButtons = 0,
        RobuxButtons = 0,
        GamepassButtons = 0,
        PurchaseButtons = 0,
        OtherButtons = 0
    }
    
    -- جمع كل كائنات الـ GUI
    local allGuiObjects = {}
    
    -- البحث في كل الأماكن
    local searchLocations = {
        game:GetService("Workspace"),
        game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"),
        game:GetService("StarterGui"),
        game:GetService("CoreGui"),
        game:GetService("Lighting"),
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("ServerStorage")
    }
    
    for _, location in pairs(searchLocations) do
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                -- جمع كل كائنات GUI
                if obj:IsA("GuiBase2d") or 
                   obj:IsA("TextButton") or 
                   obj:IsA("ImageButton") or
                   obj:IsA("TooltipButton") or
                   obj:IsA("Frame") or
                   obj:IsA("ScrollingFrame") then
                    table.insert(allGuiObjects, obj)
                end
            end
        end)
    end
    
    print("🔍 Found " .. #allGuiObjects .. " GUI objects")
    
    -- ربط الأزرار
    for _, obj in pairs(allGuiObjects) do
        local success, conn = pcall(function()
            -- محاولة ربط بـ MouseButton1Click
            local connection = obj.MouseButton1Click:Connect(function()
                TRACK_BUTTON_CLICK(obj)
            end)
            return connection
        end)
        
        if not success then
            -- محاولة ربط بـ Activated (للأزرار الخاصة)
            success, conn = pcall(function()
                if obj:IsA("TooltipButton") or obj.Activated then
                    local connection = obj.Activated:Connect(function()
                        TRACK_BUTTON_CLICK(obj)
                    end)
                    return connection
                end
            end)
        end
        
        if not success then
            -- محاولة ربط بـ MouseButton1Down
            success, conn = pcall(function()
                local connection = obj.MouseButton1Down:Connect(function()
                    TRACK_BUTTON_CLICK(obj)
                end)
                return connection
            end)
        end
        
        if success and conn then
            TRACKER_DATA.STATS.TotalButtons = TRACKER_DATA.STATS.TotalButtons + 1
            
            -- تصنيف الأزرار
            local objName = obj.Name:lower()
            local className = obj.ClassName
            
            if objName:find("robux") or className == "RobuxButton" then
                TRACKER_DATA.STATS.RobuxButtons = TRACKER_DATA.STATS.RobuxButtons + 1
            elseif objName:find("gamepass") or className == "GamepassButton" then
                TRACKER_DATA.STATS.GamepassButtons = TRACKER_DATA.STATS.GamepassButtons + 1
            elseif objName:find("purchase") or objName:find("buy") or className == "PurchaseButton" then
                TRACKER_DATA.STATS.PurchaseButtons = TRACKER_DATA.STATS.PurchaseButtons + 1
            else
                TRACKER_DATA.STATS.OtherButtons = TRACKER_DATA.STATS.OtherButtons + 1
            end
            
            table.insert(TRACKER_DATA.ACTIVE_CONNECTIONS, conn)
        end
    end
    
    print("✅ Connected " .. TRACKER_DATA.STATS.TotalButtons .. " buttons total")
    print("   • Robux Buttons: " .. TRACKER_DATA.STATS.RobuxButtons)
    print("   • Gamepass Buttons: " .. TRACKER_DATA.STATS.GamepassButtons)
    print("   • Purchase Buttons: " .. TRACKER_DATA.STATS.PurchaseButtons)
    print("   • Other Buttons: " .. TRACKER_DATA.STATS.OtherButtons)
end

-- 🔥 تتبع النقرات المحسنة
function TRACK_BUTTON_CLICK(button)
    local buttonName = button.Name
    local buttonType = button.ClassName
    local buttonPath = button:GetFullName()
    local clickTime = os.date("%H:%M:%S")
    
    print("\n🎯 BUTTON CLICKED!")
    print("   Name: " .. buttonName)
    print("   Type: " .. buttonType)
    print("   Path: " .. buttonPath)
    print("   Time: " .. clickTime)
    
    -- البحث عن LocalScripts
    local buttonScripts = FIND_LOCALSCRIPTS_FOR_OBJECT(button, 4)
    
    -- إنشاء بيانات النقرة
    local clickData = {
        ButtonName = buttonName,
        ButtonType = buttonType,
        ButtonPath = buttonPath,
        ButtonInstance = button,
        Time = clickTime,
        Timestamp = tick(),
        LocalScripts = buttonScripts,
        TotalScripts = #buttonScripts,
        IsPurchaseButton = buttonName:lower():find("robux") or 
                          buttonName:lower():find("gamepass") or 
                          buttonName:lower():find("purchase") or
                          buttonName:lower():find("buy") or
                          buttonType:find("Purchase") or
                          buttonType:find("Robux") or
                          buttonType:find("Gamepass")
    }
    
    -- حفظ كآخر زر
    TRACKER_DATA.LAST_BUTTON = clickData
    
    -- إضافة للسجل
    table.insert(TRACKER_DATA.CLICK_HISTORY, clickData)
    
    -- طباعة التفاصيل
    if #buttonScripts > 0 then
        print("📄 Found " .. #buttonScripts .. " related LocalScript(s):")
        for i, script in ipairs(buttonScripts) do
            print("   " .. i .. ". " .. script.Name .. " (" .. script.Location .. ")")
        end
    else
        print("⚠️ No LocalScripts found for this button")
        
        -- محاولة البحث بشكل أعمق
        print("🔍 Performing deep search...")
        local deepScripts = FIND_LOCALSCRIPTS_FOR_OBJECT(button, 6)
        if #deepScripts > 0 then
            print("✅ Found " .. #deepScripts .. " scripts in deep search")
            clickData.LocalScripts = deepScripts
            clickData.TotalScripts = #deepScripts
        end
    end
    
    -- إذا كان زر شراء، ابحث عن RemoteEvents/RemoteFunctions
    if clickData.IsPurchaseButton then
        SEARCH_FOR_PURCHASE_REMOTES(button)
    end
    
    return clickData
end

-- 🔥 البحث عن Remotes خاصة بالشراء
function SEARCH_FOR_PURCHASE_REMOTES(button)
    print("💰 Searching for purchase-related Remotes...")
    
    local foundRemotes = {}
    
    -- البحث في كل الأماكن
    local searchLocations = {
        game:GetService("ReplicatedStorage"),
        game:GetService("ServerScriptService"),
        game:GetService("Workspace"),
        button.Parent
    }
    
    local buttonNameLower = button.Name:lower()
    
    for _, location in pairs(searchLocations) do
        pcall(function()
            for _, obj in pairs(location:GetDescendants()) do
                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    local remoteName = obj.Name:lower()
                    
                    -- تحقق إذا كان الـ Remote مرتبطاً بالزر
                    if remoteName:find(buttonNameLower) or
                       remoteName:find("purchase") or
                       remoteName:find("buy") or
                       remoteName:find("robux") or
                       remoteName:find("gamepass") then
                        
                        table.insert(foundRemotes, {
                            Name = obj.Name,
                            Type = obj.ClassName,
                            Path = obj:GetFullName(),
                            Location = location.Name
                        })
                    end
                end
            end
        end)
    end
    
    if #foundRemotes > 0 then
        print("🔗 Found " .. #foundRemotes .. " purchase-related Remotes:")
        for _, remote in ipairs(foundRemotes) do
            print("   • " .. remote.Name .. " (" .. remote.Type .. ")")
        end
    end
    
    return foundRemotes
end

-- 🔥 الحصول على معلومات الزر الأخير
function GET_LAST_BUTTON_INFO()
    if not TRACKER_DATA.LAST_BUTTON then
        return nil
    end
    
    local info = {
        BasicInfo = {
            ButtonName = TRACKER_DATA.LAST_BUTTON.ButtonName,
            ButtonType = TRACKER_DATA.LAST_BUTTON.ButtonType,
            ButtonPath = TRACKER_DATA.LAST_BUTTON.ButtonPath,
            ClickTime = TRACKER_DATA.LAST_BUTTON.Time,
            IsPurchaseButton = TRACKER_DATA.LAST_BUTTON.IsPurchaseButton,
            TotalLocalScripts = TRACKER_DATA.LAST_BUTTON.TotalScripts
        },
        LocalScripts = {},
        Remotes = SEARCH_FOR_PURCHASE_REMOTES(TRACKER_DATA.LAST_BUTTON.ButtonInstance or {})
    }
    
    -- إضافة LocalScripts
    for i, script in ipairs(TRACKER_DATA.LAST_BUTTON.LocalScripts) do
        table.insert(info.LocalScripts, {
            Index = i,
            Name = script.Name,
            Path = script.Path,
            Location = script.Location,
            SourcePreview = script.Source or "No source available",
            HasFullSource = script.FullSource and script.FullSource ~= "" and #script.FullSource > 0,
            ButtonRelation = script.Relationship or "Auto-detected"
        })
    end
    
    return info
end

-- 🔥 إنشاء واجهة محسنة
function CREATE_ADVANCED_UI()
    -- (نفس كود الـ UI السابق مع تعديلات بسيطة)
    -- ... سأضع الجزء المهم فقط
    
    local function UPDATE_UI_WITH_ADVANCED_INFO()
        local lastButton = GET_LAST_BUTTON_INFO()
        
        if not lastButton then
            return "🔄 اضغط على أي زر في اللعبة..."
        end
    
        local text = string.format(
            "🎯 آخر زر: %s\n" ..
            "📁 النوع: %s\n" ..
            "⏰ الوقت: %s\n" ..
            "💰 نوع الشراء: %s\n" ..
            "📄 LocalScripts: %d\n" ..
            "🔗 Remotes: %d",
            lastButton.BasicInfo.ButtonName,
            lastButton.BasicInfo.ButtonType,
            lastButton.BasicInfo.ClickTime,
            lastButton.BasicInfo.IsPurchaseButton and "✅ YES" or "❌ NO",
            lastButton.BasicInfo.TotalLocalScripts,
            #lastButton.Remotes
        )
        
        return text
    end
end

-- ============================================
-- 🚀 التشغيل الفوري
-- ============================================

-- تهيئة النظام
task.spawn(function()
    wait(1)
    print("\n" .. string.rep("📱", 60))
    print("📱 UNIVERSAL BUTTON TRACKER LOADED!")
    print("🎯 Now tracking ALL button types including:")
    print("   • Robux Purchase Buttons")
    print("   • Gamepass Purchase Buttons")
    print("   • TooltipButton")
    print("   • PurchaseButton")
    print("   • All GUI objects")
    print(string.rep("📱", 60))
    
    -- ربط الأزرار
    CONNECT_ALL_BUTTONS()
    
    -- إنشاء واجهة المستخدم
    CREATE_TRACKER_UI()  -- استخدم نفس UI مع تعديلات
    
    print("\n✅ System Ready! Click any button in the game...")
    print("💰 Special detection for Robux/Gamepass buttons enabled")
end)
