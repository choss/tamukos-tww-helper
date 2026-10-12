local addonName, TMH = ...

--[[
===============================================================================
FACTION PROGRESS MODULE
===============================================================================
Tracks reputation with major and minor factions in Midnight.
The tracked factions are listed in TMH.Data.Factions (data.lua):

Major Factions (Renown): Silvermoon Court, Amani Tribe, Hara'ti,
The Singularity, Zul'jarra's Forces (Season 2), Delves: Season 2,
Ritual Sites, Preyhunter's Journey

Minor Factions (Friendship): Captain Tokka (Season 2)

Uses APIs:
- C_MajorFactions.GetMajorFactionData() for renown factions
- C_GossipInfo.GetFriendshipReputation() for friendship factions
===============================================================================
--]]

local FactionModule = {
    name = "Factions",
    headerCreated = false,
    bars = {},
    
    -- Get faction data from TMH.Data
    factions = TMH.Data.Factions or {}
}

function FactionModule:Initialize()
    TMH:Print("Faction Progress Module initialized")
end

function FactionModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("factions", "Faction Progress")
        self.headerCreated = true
    end
    
    -- Register events
    TMH:RegisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED", function()
        self:Update()
    end)
    
    TMH:RegisterEvent("UPDATE_FACTION", function()
        self:Update()
    end)
    
    TMH:RegisterEvent("CHAT_MSG_COMBAT_FACTION_CHANGE", function()
        self:Update()
    end)
    
    -- Initial update
    self:Update()
end

function FactionModule:Disable()
    -- Remove all faction bars
    for barId, _ in pairs(self.bars) do
        TMH:RemoveProgressBar(barId)
    end
    self.bars = {}
    
    -- Remove module header
    if self.headerCreated then
        TMH:RemoveProgressBar("header_factions")
        self.headerCreated = false
    end
end

function FactionModule:GetMajorFactionInfo(factionID)
    local data = C_MajorFactions.GetMajorFactionData(factionID)
    if not data then return nil end
    
    -- Clean up name (remove a trailing " - extra text")
    local name = data.name or "Unknown"
    name = name:match("^(.-)%s+%-%s") or name

    local current = data.renownReputationEarned or 0
    local max = data.renownLevelThreshold or 1

    -- Max renown differs per faction, so ask the game instead of comparing to a fixed level
    local isMaxed = (max == 0) or C_MajorFactions.HasMaximumRenown(factionID)
    
    -- If at max renown and current is 0, set it to a non-zero value so bar shows full
    if isMaxed and current == 0 then
        current = max > 0 and max or 2500
    end
    
    -- Check if there are unclaimed renown rewards
    -- When you gain a renown level but haven't claimed the rewards yet, 
    -- renownReputationEarned will be at or exceed the threshold
    local hasRewards = false
    if not isMaxed and current >= max then
        hasRewards = true
    end
    
    return {
        name = name,
        renownLevel = data.renownLevel,
        current = current,
        max = max > 0 and max or 2500,
        isMaxed = isMaxed,
        hasRewards = hasRewards,
        type = "RENOWN"
    }
end

function FactionModule:GetMinorFactionInfo(factionID)
    local data = C_GossipInfo.GetFriendshipReputation(factionID)
    if not data or not data.friendshipFactionID or data.friendshipFactionID == 0 then 
        return nil 
    end
    
    -- Clean up name (remove a trailing " - extra text")
    local name = data.name or "Unknown"
    name = name:match("^(.-)%s+%-%s") or name
    
    -- Calculate current and max rep
    local current = data.standing - data.reactionThreshold
    local max = data.nextThreshold and (data.nextThreshold - data.reactionThreshold) or current
    local isMaxed = not data.nextThreshold or max <= 0

    return {
        name = name,
        reaction = data.reaction or "Unknown",
        current = current,
        max = max,
        isMaxed = isMaxed,
        type = "FRIEND"
    }
end

-- Abbreviate friendship reaction levels
local function AbbreviateFriendshipLevel(reaction)
    -- Handle "Level X" format (e.g., Brann's companion levels)
    if reaction:match("^Level %d+$") then
        local level = reaction:match("%d+")
        return "L" .. level
    end
    
    local abbrev = {
        ["Stranger"] = "Str",
        ["Acquaintance"] = "Acq",
        ["Buddy"] = "Bud",
        ["Friend"] = "Fri",
        ["Good Friend"] = "GFr",
        ["Best Friend"] = "BFr",
        ["True Friend"] = "TFr",
        ["Rank 1"] = "R1",
        ["Rank 2"] = "R2",
        ["Rank 3"] = "R3",
        ["Rank 4"] = "R4",
        ["Rank 5"] = "R5",
        ["Rank 6"] = "R6",
        ["Rank 7"] = "R7",
        ["Rank 8"] = "R8",
    }
    return abbrev[reaction] or reaction
end

function FactionModule:Update()
    if not TMH.db.modules.factions.enabled then return end
    
    local showPercent = TMH.db.modules.factions.showPercent
    local sortByType = TMH.db.modules.factions.sortByType
    
    -- Collect all faction bars that need updating
    local factionBars = {}
    local visibleBars = {}
    
    -- Process major factions
    for i, faction in ipairs(self.factions.major) do
        if TMH.db.modules.factions[tostring(faction.id)] ~= false then
            local info = self:GetMajorFactionInfo(faction.id)
            
            if info then
                local barId = "faction_" .. faction.id
                visibleBars[barId] = true
                
                -- Build sort key: manual sortOrder (if set) takes priority, then
                -- data.lua order grouped by type, or alphabetical across both types
                local sortKey
                if faction.sortOrder then
                    sortKey = string.format("0_%04d", faction.sortOrder)  -- Manual sort first (prefix 0)
                elseif sortByType then
                    sortKey = "1_" .. string.format("%02d", i)
                else
                    sortKey = "1_" .. info.name:lower()
                end
                
                -- Store faction data for sorting and creation
                table.insert(factionBars, {
                    barId = barId,
                    faction = faction,
                    info = info,
                    sortOrder = sortKey,
                    isMajor = true
                })
            end
        end
    end
    
    -- Process minor factions
    for i, faction in ipairs(self.factions.minor) do
        if TMH.db.modules.factions[tostring(faction.id)] ~= false then
            local info = self:GetMinorFactionInfo(faction.id)
            
            if info then
                local barId = "faction_" .. faction.id
                visibleBars[barId] = true
                
                -- Build sort key (see major factions above)
                local sortKey
                if faction.sortOrder then
                    sortKey = string.format("0_%04d", faction.sortOrder)  -- Manual sort first (prefix 0)
                elseif sortByType then
                    sortKey = "2_" .. string.format("%02d", i)
                else
                    sortKey = "1_" .. info.name:lower()
                end
                
                -- Store faction data for sorting and creation
                table.insert(factionBars, {
                    barId = barId,
                    faction = faction,
                    info = info,
                    sortOrder = sortKey,
                    isMajor = false
                })
            end
        end
    end
    
    -- Sort faction bars by sortOrder
    table.sort(factionBars, function(a, b)
        return a.sortOrder < b.sortOrder
    end)
    
    -- Now create/update bars in the correct order
    for _, data in ipairs(factionBars) do
        local bar = TMH:CreateProgressBar(data.barId, data.faction.name, data.faction.color)
        
        -- Ensure color is set (in case bar already existed)
        bar:SetBarColor(data.faction.color)
        
        if data.isMajor then
            -- Format progress text for major faction
            local progress
            if data.info.isMaxed then
                progress = "MAX"
            elseif showPercent then
                progress = math.floor(data.info.current / data.info.max * 100) .. "%"
            else
                progress = data.info.current .. "/" .. data.info.max
            end
            
            -- Add yellow question mark if there are unclaimed rewards
            local rewardIndicator = ""
            if data.info.hasRewards then
                rewardIndicator = " |cFFFFD700?|r"  -- Yellow question mark
            end
            
            local rightText = "R" .. data.info.renownLevel .. " (" .. progress .. ")" .. rewardIndicator
            
            -- Update bar (multiply by 100 for percentage)
            local progressValue = 100  -- Default to full for maxed factions
            if not data.info.isMaxed and data.info.max > 0 then
                progressValue = (data.info.current / data.info.max) * 100
            end
            
            bar:UpdateProgress(
                progressValue,
                data.info.name,
                rightText
            )
        else
            -- Format progress text for minor faction
            local progress
            if data.info.isMaxed then
                progress = "MAX"
            elseif showPercent then
                progress = math.floor(data.info.current / data.info.max * 100) .. "%"
            else
                progress = data.info.current .. "/" .. data.info.max
            end
            
            local rightText = AbbreviateFriendshipLevel(data.info.reaction) .. " (" .. progress .. ")"
            
            -- Update bar (multiply by 100 for percentage)
            local progressValue = 100  -- Default to full for maxed factions
            if not data.info.isMaxed and data.info.max > 0 then
                progressValue = (data.info.current / data.info.max) * 100
            end
            
            bar:UpdateProgress(
                progressValue,
                data.info.name,
                rightText
            )
        end
        
        -- Store sort order on the bar; RepositionAllBars sorts by it
        if bar.sortOrder ~= data.sortOrder then
            bar.sortOrder = data.sortOrder
            TMH.needsReposition = true
        end

        self.bars[data.barId] = true
    end
    
    -- Remove bars that should no longer be visible
    for barId, _ in pairs(self.bars) do
        if not visibleBars[barId] then
            TMH:RemoveProgressBar(barId)
            self.bars[barId] = nil
        end
    end
end

-- Register the module
TMH:RegisterModule("factions", FactionModule)

local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for FactionModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("factions", "Faction Progress", "Track reputation with Midnight factions", true)
    
    TMH.ConfigUI:RegisterModuleConfig("factions", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Faction Progress")
        TMH.ConfigUI.subcategories.factions = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Show percent
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.factions.showPercent",
                Settings.VarType.Boolean, "Show as Percentage", false,
                function() return TMH.db.modules.factions.showPercent end,
                function(value)
                    TMH.db.modules.factions.showPercent = value
                    if TMH.activeModules.factions then TMH.activeModules.factions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display progress as percentage instead of current/max")
        end
        
        -- Sort by type
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.factions.sortByType",
                Settings.VarType.Boolean, "Group by Type", false,
                function() return TMH.db.modules.factions.sortByType end,
                function(value)
                    TMH.db.modules.factions.sortByType = value
                    if TMH.activeModules.factions then TMH.activeModules.factions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show renown factions first, then friendships, in list order (off: alphabetical)")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Factions"))
        
        -- Generate major factions dynamically from data.lua
        if TMH.Data.Factions and TMH.Data.Factions.major then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Major Factions (Renown)"))
            for _, faction in ipairs(TMH.Data.Factions.major) do
                local factionId = tostring(faction.id)
                local setting = Settings.RegisterProxySetting(category,
                    "TamukosMidnightHelper.modules.factions." .. factionId,
                    Settings.VarType.Boolean, faction.name, true,
                    function() return TMH.db.modules.factions[factionId] ~= false end,
                    function(value)
                        TMH.db.modules.factions[factionId] = value
                        if TMH.activeModules.factions then TMH.activeModules.factions:Update() end
                    end
                )
                Settings.CreateCheckbox(category, setting, "Track " .. faction.name .. " renown")
            end
        end
        
        -- Generate minor factions dynamically from data.lua
        if TMH.Data.Factions and TMH.Data.Factions.minor then
            layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Minor Factions (Friendship)"))
            for _, faction in ipairs(TMH.Data.Factions.minor) do
                local factionId = tostring(faction.id)
                local setting = Settings.RegisterProxySetting(category, 
                    "TamukosMidnightHelper.modules.factions." .. factionId,
                    Settings.VarType.Boolean, faction.name, true,
                    function() return TMH.db.modules.factions[factionId] ~= false end,
                    function(value)
                        TMH.db.modules.factions[factionId] = value
                        if TMH.activeModules.factions then TMH.activeModules.factions:Update() end
                    end
                )
                Settings.CreateCheckbox(category, setting, "Track " .. faction.name .. " friendship")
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

