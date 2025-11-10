local addonName, addon = ...
local THH = TamukosTwwHelper

--[[
===============================================================================
CURRENCY TRACKING MODULE
===============================================================================
Tracks various currencies and items with three display modes:
1. Crests - Compact bar showing all 4 crest types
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
Version: 1.0
===============================================================================
--]]

local CurrencyModule = {}

-- Currency database with IDs, colors, and display info
local CURRENCY_DATA = {
    -- Crests (for compact bar) - Season 3 Harbinger Crests
    crests = {
        name = "Crests",
        items = {
            {id = 3284, name = "Weathered", color = THH.Config:GetColorTable("modules", "weathered")},
            {id = 3286, name = "Carved", color = THH.Config:GetColorTable("modules", "carved")},
            {id = 3288, name = "Runed", color = THH.Config:GetColorTable("modules", "runed")},
            {id = 3290, name = "Gilded", color = THH.Config:GetColorTable("modules", "gilded")}
        }
    },
    
    -- PvP Currencies (for compact bar)
    pvp = {
        name = "PvP",
        items = {
            {id = 1792, name = "Honor", color = THH.Config:GetColorTable("modules", "honor")},
            {id = 1602, name = "Conquest", color = THH.Config:GetColorTable("modules", "conquest")}
        }
    },
    
    -- Individual currencies/items
    individual = {
        {id = 3008, name = "Valorstones", type = "currency", color = THH.Config:GetColorTable("modules", "valorstones")},
        {id = 3028, name = "Restored Coffer Key", type = "currency", color = THH.Config:GetColorTable("modules", "coffer_key")},
        {id = 211296, name = "Spark of Omens", type = "item", color = THH.Config:GetColorTable("modules", "spark")},
        {id = 211297, name = "Fractured Spark of Omens", type = "item", color = THH.Config:GetColorTable("modules", "fractured_spark")},
        {id = 2815, name = "Resonance Crystals", type = "currency", color = THH.Config:GetColorTable("modules", "resonance"), enabled = false},
        {id = 3056, name = "Kej", type = "currency", color = THH.Config:GetColorTable("modules", "kej"), enabled = false},
        {id = 220769, name = "Algari Token of Merit", type = "item", color = THH.Config:GetColorTable("modules", "merit"), enabled = false},
        {id = 210814, name = "Artisan's Acuity", type = "item", color = THH.Config:GetColorTable("modules", "acuity"), enabled = false},
        {id = 229899, name = "Coffer Key Shard", type = "item", color = THH.Config:GetColorTable("modules", "shard"), enabled = false},
        {id = 212493, name = "Odd Glob of Wax", type = "item", color = {r = 0.82, g = 0.45, b = 0.16}, enabled = false},
        {id = 206350, name = "Radiant Remnant", type = "item", color = {r = 0.78, g = 0.69, b = 0.31}, enabled = false},
        {id = 2123, name = "Bloody Tokens", type = "currency", color = {r = 0.48, g = 0.20, b = 0.22}, enabled = false},
        {id = 137642, name = "Mark of Honor", type = "item", color = {r = 0.67, g = 0.48, b = 0.14}, enabled = false}
    }
}

function CurrencyModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 2 -- Update every 2 seconds
    self.headerCreated = false
end

function CurrencyModule:Enable()
    -- Create module header
    if not self.headerCreated then
        THH:CreateModuleHeader("currency", "Currencies")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for currency/item change events
    THH:RegisterEvent("CHAT_MSG_CURRENCY", function() self:Update() end)
    THH:RegisterEvent("CHAT_MSG_LOOT", function() self:Update() end)
    THH:RegisterEvent("BAG_UPDATE", function() self:Update() end)
    THH:RegisterEvent("CURRENCY_DISPLAY_UPDATE", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = THH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function CurrencyModule:Disable()
    if self.updateTimer then
        THH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all bars
    for barId, _ in pairs(self.activeBars) do
        THH:RemoveProgressBar(barId)
    end
    self.activeBars = {}
    
    -- Remove header
    if self.headerCreated then
        THH:RemoveProgressBar("header_currency")
        self.headerCreated = false
    end
end

function CurrencyModule:Update()
    if not THH.db.modules.currency.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    -- Update Crests compact bar
    if THH.db.modules.currency.crests.enabled then
        self:UpdateCrestsBar()
    else
        self:RemoveBar("currency_crests")
    end
    
    -- Update PvP compact bar
    if THH.db.modules.currency.pvp.enabled then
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
            info = info .. colorCode .. count .. "|r"
            
            if i < #data.items then
                info = info .. " / "
            end
        end
    end
    
    -- Hide if no crests and hideMissing is enabled
    if THH.db.modules.currency.hideMissing and not hasAny then
        self:RemoveBar(barId)
        return
    end
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = THH:CreateProgressBar(barId, data.name, {r = 0.5, g = 0.5, b = 0.5, a = 0.8})
        self.activeBars[barId] = bar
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
            info = info .. colorCode .. count .. "|r"
            
            if i < #data.items then
                info = info .. " / "
            end
        end
    end
    
    -- Hide if no pvp currencies and hideMissing is enabled
    if THH.db.modules.currency.hideMissing and not hasAny then
        self:RemoveBar(barId)
        return
    end
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = THH:CreateProgressBar(barId, data.name, {r = 0.5, g = 0.5, b = 0.5, a = 0.8})
        self.activeBars[barId] = bar
    end
    
    -- Update bar (no actual progress, just display)
    bar:UpdateProgress(100, data.name, info, {r = 0.5, g = 0.5, b = 0.5, a = 0.8})
end

function CurrencyModule:UpdateIndividualBars()
    local trackedBars = {}
    
    for _, item in ipairs(CURRENCY_DATA.individual) do
        -- Check if this item is enabled (default true unless explicitly false)
        local isEnabled = item.enabled ~= false
        if not isEnabled then
            isEnabled = THH.db.modules.currency.tracked[tostring(item.id)]
        end
        
        if isEnabled then
            local barId = "currency_" .. item.id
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
                    if THH.db.modules.currency.showCap and maxCount > 0 then
                        local percent = math.floor(count / maxCount * 100)
                        percentText = " (" .. percent .. "%)"
                    end
                end
            else -- item
                count = C_Item.GetItemCount(item.id, true, true, true) or 0
            end
            
            -- Hide if zero and hideMissing is enabled
            if THH.db.modules.currency.hideMissing and count == 0 then
                self:RemoveBar(barId)
            else
                trackedBars[barId] = true
                
                -- Create or get bar
                local bar = self.activeBars[barId]
                if not bar then
                    bar = THH:CreateProgressBar(barId, item.name, item.color)
                    self.activeBars[barId] = bar
                end
                
                -- Update bar
                local displayText = count .. percentText
                bar:UpdateProgress(100, item.name, displayText, item.color)
            end
        else
            -- Remove bar if disabled
            self:RemoveBar("currency_" .. item.id)
        end
    end
    
    -- Remove any bars that are no longer tracked
    for barId, _ in pairs(self.activeBars) do
        if barId:match("^currency_%d+") and not trackedBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function CurrencyModule:RemoveBar(barId)
    if self.activeBars[barId] then
        THH:RemoveProgressBar(barId)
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
THH:RegisterModule("currency", CurrencyModule)
