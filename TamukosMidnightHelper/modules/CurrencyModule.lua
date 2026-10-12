local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
CURRENCY TRACKING MODULE
===============================================================================
Tracks various currencies and items with three display modes:
1. Crests - Compact bar showing all crest types (Season 2 Mistcrests)
2. PvP - Compact bar showing Honor and Conquest
3. Individual - Separate bars for each tracked currency/item

Features:
- C_CurrencyInfo API integration
- GetItemCount for items
- Configurable tracking per currency/item
- Hide zero-count items option
- Show currency caps (percentage)
- Custom colors per currency

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local CurrencyModule = {}

-- Get currency database from TMH.Data
local CURRENCY_DATA = TMH.Data.Currency or {}

-- Format large numbers with abbreviations
local function FormatNumber(num)
    if num >= 1000000000 then
        return string.format("%.1fB", num / 1000000000)
    elseif num >= 1000000 then
        return string.format("%.1fM", num / 1000000)
    elseif num >= 10000 then
        return string.format("%.1fk", num / 1000)
    else
        return tostring(num)
    end
end

-- Tracked unless the player turned it off; data.lua "enabled" is the default
local function IsTracked(item)
    local configValue = TMH.db.modules.currency.tracked[tostring(item.id)]
    if configValue == nil then
        return item.enabled ~= false
    end
    return configValue
end

-- Items get their own prefix so an item ID can't collide with a currency ID
local function GetBarId(item)
    if item.type == "item" then
        return "currency_item" .. item.id
    end
    return "currency_" .. item.id
end

function CurrencyModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 2 -- Update every 2 seconds
    self.headerCreated = false
end

function CurrencyModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("currency", "Currencies")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for currency/item change events
    TMH:RegisterEvent("CHAT_MSG_CURRENCY", function() self:Update() end)
    TMH:RegisterEvent("CHAT_MSG_LOOT", function() self:Update() end)
    TMH:RegisterEvent("BAG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("CURRENCY_DISPLAY_UPDATE", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function CurrencyModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all bars
    for barId, _ in pairs(self.activeBars) do
        TMH:RemoveProgressBar(barId)
    end
    self.activeBars = {}
    
    -- Remove header
    if self.headerCreated then
        TMH:RemoveProgressBar("header_currency")
        self.headerCreated = false
    end
end

function CurrencyModule:Update()
    if not TMH.db.modules.currency.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    -- Update Crests compact bar (with nil check for custom addons)
    if CURRENCY_DATA.crests and TMH.db.modules.currency.crests and TMH.db.modules.currency.crests.enabled then
        self:UpdateCrestsBar()
    else
        self:RemoveBar("currency_crests")
    end
    
    -- Update PvP compact bar (with nil check for custom addons)
    if CURRENCY_DATA.pvp and TMH.db.modules.currency.pvp and TMH.db.modules.currency.pvp.enabled then
        self:UpdatePvPBar()
    else
        self:RemoveBar("currency_pvp")
    end
    
    -- Update individual currency/item bars
    self:UpdateIndividualBars()
end

function CurrencyModule:UpdateCrestsBar()
    local barId = "currency_crests"
    local data = CURRENCY_DATA.crests
    local info = ""
    local hasAny = false
    
    -- Build compact display: quantity / quantity / quantity / quantity
    for i, crest in ipairs(data.items) do
        local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(crest.id)
        if currencyInfo then
            local count = currencyInfo.quantity or 0
            if count > 0 then hasAny = true end
            
            -- Color code each crest amount
            local r, g, b = crest.color.r, crest.color.g, crest.color.b
            local colorCode = string.format("|cFF%02x%02x%02x", r * 255, g * 255, b * 255)
            info = info .. colorCode .. FormatNumber(count) .. "|r"
            
            if i < #data.items then
                info = info .. " / "
            end
        end
    end
    
    -- Hide if no crests and hideMissing is enabled
    if TMH.db.modules.currency.hideMissing and not hasAny then
        self:RemoveBar(barId)
        return
    end
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = TMH:CreateProgressBar(barId, data.name, {r = 0.5, g = 0.5, b = 0.5, a = 0.8}, CURRENCY_DATA.crests.sortOrder)
        self.activeBars[barId] = bar
    else
        bar.sortOrder = CURRENCY_DATA.crests.sortOrder
    end
    
    -- Update bar (no actual progress, just display)
    bar:UpdateProgress(100, data.name, info, {r = 0.5, g = 0.5, b = 0.5, a = 0.8})
end

function CurrencyModule:UpdatePvPBar()
    local barId = "currency_pvp"
    local data = CURRENCY_DATA.pvp
    local info = ""
    local hasAny = false
    
    -- Build compact display: Honor / Conquest
    for i, pvpCurrency in ipairs(data.items) do
        local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(pvpCurrency.id)
        if currencyInfo then
            local count = currencyInfo.quantity or 0
            if count > 0 then hasAny = true end
            
            -- Color code each amount
            local r, g, b = pvpCurrency.color.r, pvpCurrency.color.g, pvpCurrency.color.b
            local colorCode = string.format("|cFF%02x%02x%02x", r * 255, g * 255, b * 255)
            info = info .. colorCode .. FormatNumber(count) .. "|r"
            
            if i < #data.items then
                info = info .. " / "
            end
        end
    end
    
    -- Hide if no pvp currencies and hideMissing is enabled
    if TMH.db.modules.currency.hideMissing and not hasAny then
        self:RemoveBar(barId)
        return
    end
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = TMH:CreateProgressBar(barId, data.name, {r = 0.5, g = 0.5, b = 0.5, a = 0.8}, CURRENCY_DATA.pvp.sortOrder)
        self.activeBars[barId] = bar
    else
        bar.sortOrder = CURRENCY_DATA.pvp.sortOrder
    end
    
    -- Update bar (no actual progress, just display)
    bar:UpdateProgress(100, data.name, info, {r = 0.5, g = 0.5, b = 0.5, a = 0.8})
end

function CurrencyModule:UpdateIndividualBars()
    local trackedBars = {}
    local currencyList = {}
    
    -- Build list of enabled currencies with their data
    for _, item in ipairs(CURRENCY_DATA.individual) do
        local barId = GetBarId(item)
        if IsTracked(item) then
            local count = 0
            local maxCount = 0
            local percentText = ""
            
            -- Get count based on type
            if item.type == "currency" then
                local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(item.id)
                if currencyInfo then
                    count = currencyInfo.quantity or 0
                    maxCount = currencyInfo.maxQuantity or 0
                    
                    -- Show percentage if enabled and has a cap
                    if TMH.db.modules.currency.showCap and maxCount > 0 then
                        local percent = math.floor(count / maxCount * 100)
                        percentText = " (" .. percent .. "%)"
                    end
                end
            else -- item
                count = C_Item.GetItemCount(item.id, true, true, true) or 0
            end
            
            -- Skip if zero and hideMissing is enabled
            if not (TMH.db.modules.currency.hideMissing and count == 0) then
                table.insert(currencyList, {
                    barId = barId,
                    item = item,
                    count = count,
                    percentText = percentText,
                    sortOrder = item.sortOrder
                })
            else
                self:RemoveBar(barId)
            end
        else
            -- Remove bar if disabled
            self:RemoveBar(barId)
        end
    end
    
    -- Sort currencies: manual sortOrder first (ascending), then by name
    table.sort(currencyList, function(a, b)
        if a.sortOrder and b.sortOrder then
            return a.sortOrder < b.sortOrder
        elseif a.sortOrder then
            return true  -- Items with sortOrder come first
        elseif b.sortOrder then
            return false
        else
            return a.item.name < b.item.name  -- Default: alphabetical by name
        end
    end)
    
    -- Create/update bars in sorted order
    for i, data in ipairs(currencyList) do
        trackedBars[data.barId] = true
        
        -- Create or get bar; sortOrder keeps the sorted list order (after the compact bars)
        local sortOrder = 100 + i
        local bar = self.activeBars[data.barId]
        if not bar then
            bar = TMH:CreateProgressBar(data.barId, data.item.name, data.item.color, sortOrder)
            self.activeBars[data.barId] = bar
        elseif bar.sortOrder ~= sortOrder then
            bar.sortOrder = sortOrder
            TMH.needsReposition = true
        end
        
        -- Update bar
        local displayText = FormatNumber(data.count) .. data.percentText
        bar:UpdateProgress(100, data.item.name, displayText, data.item.color)
    end
    
    -- Remove any bars that are no longer tracked
    for barId, _ in pairs(self.activeBars) do
        if barId ~= "currency_crests" and barId ~= "currency_pvp" and not trackedBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function CurrencyModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function CurrencyModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeBars) do
        count = count + 1
    end
    return string.format("Tracking %d currencies/items", count)
end

-- Register the module with the main addon
TMH:RegisterModule("currency", CurrencyModule)

local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for CurrencyModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("currency", "Currency Tracking", "Track Midnight currencies and items", true)
    
    TMH.ConfigUI:RegisterModuleConfig("currency", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Currency Tracking")
        TMH.ConfigUI.subcategories.currency = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Hide missing
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.currency.hideMissing",
                Settings.VarType.Boolean, "Hide Zero-Count Items", false,
                function() return TMH.db.modules.currency.hideMissing end,
                function(value)
                    TMH.db.modules.currency.hideMissing = value
                    if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide currencies and items you don't have")
        end
        
        -- Show cap
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.currency.showCap",
                Settings.VarType.Boolean, "Show Cap Percentage", true,
                function() return TMH.db.modules.currency.showCap end,
                function(value)
                    TMH.db.modules.currency.showCap = value
                    if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display percentage when near currency cap")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Categories"))
        
        -- Crests
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.currency.crests.enabled",
                Settings.VarType.Boolean, "Upgrade Crests", true,
                function() return TMH.db.modules.currency.crests.enabled end,
                function(value)
                    TMH.db.modules.currency.crests.enabled = value
                    if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                end
            )
            local crestNames = {}
            for _, crest in ipairs((TMH.Data.Currency.crests or {}).items or {}) do
                table.insert(crestNames, crest.name)
            end
            Settings.CreateCheckbox(category, setting, "Track " .. table.concat(crestNames, "/") .. " Crests")
        end
        
        -- PvP
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.currency.pvp.enabled",
                Settings.VarType.Boolean, "PvP Currencies", false,
                function() return TMH.db.modules.currency.pvp.enabled end,
                function(value)
                    TMH.db.modules.currency.pvp.enabled = value
                    if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track Honor and Conquest points")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Individual Currencies"))
        
        -- Group currencies by category
        local categories = {}
        if TMH.Data.Currency and TMH.Data.Currency.individual then
            for _, currency in ipairs(TMH.Data.Currency.individual) do
                local cat = currency.category or "Other"
                if not categories[cat] then
                    categories[cat] = {}
                end
                table.insert(categories[cat], currency)
            end
        end
        
        -- Display Essential currencies first
        if categories["Essential"] then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Essential"))
            for _, currency in ipairs(categories["Essential"]) do
                local setting = Settings.RegisterProxySetting(category, 
                    "TamukosMidnightHelper.modules.currency.tracked." .. currency.id,
                    Settings.VarType.Boolean, currency.name, currency.enabled ~= false,
                    function() return IsTracked(currency) end,
                    function(value)
                        TMH.db.modules.currency.tracked[tostring(currency.id)] = value
                        if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                    end
                )
                Settings.CreateCheckbox(category, setting, "Track " .. currency.name)
            end
        end
        
        -- Display Optional currencies
        if categories["Optional"] then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Optional"))
            for _, currency in ipairs(categories["Optional"]) do
                local setting = Settings.RegisterProxySetting(category, 
                    "TamukosMidnightHelper.modules.currency.tracked." .. currency.id,
                    Settings.VarType.Boolean, currency.name, currency.enabled ~= false,
                    function() return IsTracked(currency) end,
                    function(value)
                        TMH.db.modules.currency.tracked[tostring(currency.id)] = value
                        if TMH.activeModules.currency then TMH.activeModules.currency:Update() end
                    end
                )
                Settings.CreateCheckbox(category, setting, "Track " .. currency.name)
            end
        end
    end)
end

-- Wait for ADDON_LOADED to ensure ConfigUI is available
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, addonName)
    if addonName == "TamukosMidnightHelper" then
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)

