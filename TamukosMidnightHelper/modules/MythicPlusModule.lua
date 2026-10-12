local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
MYTHIC+ MODULE
===============================================================================
Tracks Mythic+ keystones from party, raid, and guild members.

Features:
- Displays player keystones with dungeon abbreviation and level (e.g., "AK+15")
- Class-colored player names
- Supports 3 keystone data sources with fallback priority:
  1. LibKeystone (provided by DBM/BigWigs)
  2. LibOpenRaid-1.0 (provided by Details)
  3. Native WoW API (player's own keystone only)
- Configurable tracking: own key, party, raid, guild
- Dungeon abbreviations for all current and past mythic+ dungeons

Libraries (optional, not included):
- LibKeystone: Provided by DBM or BigWigs
- LibOpenRaid-1.0: Provided by Details addon

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local MythicPlusModule = {}

-- Dungeon abbreviations by challenge map ID
-- Based on DBM's naming convention (max 6 characters)
-- See https://wago.tools/db2/MapChallengeMode for reference
local DUNGEON_NAMES = {
    -- The War Within (Season 1)
    [503] = "ARAK",    -- Ara-Kara, City of Echoes
    [505] = "DAWN",    -- The Dawnbreaker  
    [502] = "COT",     -- City of Threads
    [501] = "SV",      -- Stonevault
    [506] = "CM",      -- Cinderbrew Meadery
    [499] = "PRIORY",  -- Priory of the Sacred Flame
    [500] = "TR",      -- The Rookery
    [353] = "SOB",     -- Siege of Boralus (returning)
    
    -- Dragonflight
    [402] = "AA",      -- Algethar Academy
    [401] = "AV",      -- Azure Vault
    [405] = "BH",      -- Brackenhide Hollow
    [463] = "FALL",    -- Dawn of the Infinite: Galakrond's Fall
    [464] = "RISE",    -- Dawn of the Infinite: Murozond's Rise
    [406] = "HOI",     -- Halls of Infusion
    [404] = "NELT",    -- Neltharus
    [400] = "NO",      -- Nokhud Offensive
    [399] = "RLP",     -- Ruby Life Pools
    [403] = "ULD",     -- Uldaman: Legacy of Tyr
    [378] = "HOA",     -- Halls of Atonement
    [391] = "STREET",  -- Tazavesh: Streets of Wonder
    [392] = "GAMBIT",  -- Tazavesh: So'leah's Gambit
    
    -- Shadowlands
    [375] = "MOTS",    -- Mists of Tirna Scithe
    [376] = "NW",      -- Necrotic Wake
    
    -- Battle for Azeroth
    [244] = "AD",      -- Atal'Dazar
    [245] = "FH",      -- Freehold
    [251] = "UR",      -- Underrot
    [248] = "WM",      -- Waycrest Manor
    
    -- Legion
    [199] = "BRH",     -- Black Rook Hold
    [210] = "COS",     -- Court of Stars
    [198] = "DHT",     -- Darkheart Thicket
    [206] = "NL",      -- Neltharion's Lair
    [197] = "EOA",     -- Eye of Azshara
    [200] = "HOV",     -- Halls of Valor
    [207] = "VOTW",    -- Vault of the Wardens
    [208] = "MOS",     -- Maw of Souls
    [209] = "ARC",     -- The Arcway
    [227] = "LKARA",   -- Return to Karazhan: Lower
    [234] = "UKARA",   -- Return to Karazhan: Upper
    [233] = "COEN",    -- Cathedral of Eternal Night
    [239] = "SOTT",    -- Seat of the Triumvirate
    
    -- Warlords of Draenor
    [168] = "EB",      -- Everbloom
    
    -- Cataclysm
    [507] = "GB",      -- Grim Batol
    [456] = "TOTT",    -- Throne of the Tides
    [438] = "VP",      -- Vortex Pinnacle
    
    -- The War Within (Season 2+)
    [525] = "FLOOD",   -- Operation Floodgate
    [542] = "DOME",    -- Eco-Dome Alderani
}

function MythicPlusModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 2 -- Update every 2 seconds
    self.headerCreated = false
    self.keystoneData = {}
    self.guildRoster = {}
    self.dungeonNameCache = {} -- Cache for dungeon names/abbreviations
    
    -- Detect available libraries
    self.LibKeystone = _G.LibStub and _G.LibStub("LibKeystone", true)
    self.LibOpenRaid = _G.LibStub and _G.LibStub("LibOpenRaid-1.0", true)

    -- Debug: library detection
    if self.LibKeystone then
        TMH:Print("LibKeystone detected; guild/party requests enabled", false)
    else
        TMH:Print("LibKeystone not found; will only show keystones from LibOpenRaid/native", false)
    end
    if self.LibOpenRaid then
        TMH:Print("LibOpenRaid detected; listening for LRS addon messages", false)
    else
        TMH:Print("LibOpenRaid not found; skipping LRS requests", false)
    end
    
    -- Register for LibKeystone updates if available
    if self.LibKeystone and self.LibKeystone.Register then
        -- LibKeystone callback: function(keyLevel, keyMapID, playerRating, playerName, channel)
        self.LibKeystone.Register(self, function(keyLevel, keyMapID, playerRating, playerName, channel)
            -- Store keystone data from callback
            if not self.keystoneData then
                self.keystoneData = {}
            end
            
            -- Store the keystone info
            self.keystoneData[playerName] = {
                mapID = keyMapID,
                level = keyLevel,
                rating = playerRating,
                channel = channel
            }
            
            -- Update display when new keystone data is received
            self:Update()
        end)
    end
    
    -- Register for LibOpenRaid updates if available
    if self.LibOpenRaid then
        -- LibOpenRaid updates happen via CHAT_MSG_ADDON events
    end
end

function MythicPlusModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("mythicPlus", "Mythic+ Keystones")
        self.headerCreated = true
    end
    
    -- Populate guild roster for guild keystone tracking
    self:UpdateGuildRoster()
    
    self:Update()
    
    -- Register for events
    TMH:RegisterEvent("CHALLENGE_MODE_COMPLETED", function() self:Update() end)
    TMH:RegisterEvent("BAG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("GROUP_ROSTER_UPDATE", function() 
        self:RequestKeystoneData()
        self:Update() 
    end)
    TMH:RegisterEvent("GUILD_ROSTER_UPDATE", function() 
        self:UpdateGuildRoster()
    end)
    
    -- Register for LibOpenRaid addon messages if available
    if self.LibOpenRaid then
        TMH:RegisterEvent("CHAT_MSG_ADDON", function(event, prefix, message, channel, sender)
            if prefix == "LRS" then
                self:Update()
            end
        end)
    end
    
    -- Request initial keystone data
    self:RequestKeystoneData()
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function MythicPlusModule:Disable()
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
        TMH:RemoveProgressBar("header_mythicPlus")
        self.headerCreated = false
    end
end

function MythicPlusModule:UpdateGuildRoster()
    if not IsInGuild() then return end
    
    self.guildRoster = {}
    local numMembers = GetNumGuildMembers()
    for i = 1, numMembers do
        local name, _, _, _, _, _, _, _, online = GetGuildRosterInfo(i)
        if name then
            -- Store both full and short names (without realm) for matching
            local short = strsplit("-", name)
            self.guildRoster[name] = true
            self.guildRoster[short] = true
        end
    end
end

function MythicPlusModule:RequestKeystoneData()
    local config = TMH.db.modules.mythicPlus
    if not config.enabled then return end
    
    -- Request data from LibKeystone if available
    if self.LibKeystone and self.LibKeystone.Request then
        -- Request from party
        if config.party and (UnitInParty("player") or UnitInRaid("player")) then
            self.LibKeystone.Request("PARTY")
        end
        
        -- Request from guild
        if config.guild and IsInGuild() then
            TMH:Print("Requesting guild keystones via LibKeystone", false)
            self.LibKeystone.Request("GUILD")
        elseif config.guild and not IsInGuild() then
            TMH:Print("Guild keystone request skipped: not in a guild", false)
        end
    end
    
    -- Request data from LibOpenRaid if available
    if self.LibOpenRaid then
        -- Request own keystone data
        C_ChatInfo.SendAddonMessage("LRS", "update", "WHISPER", UnitName("player"))
        
        -- Request from party
        if config.party and UnitInParty("player") then
            self.LibOpenRaid.RequestKeystoneDataFromParty()
        end
        
        -- Request from raid
        if config.raid and UnitInRaid("player") then
            self.LibOpenRaid.RequestKeystoneDataFromRaid()
        end
        
        -- Request from guild
        if config.guild and IsInGuild() then
            TMH:Print("Requesting guild keystones via LibOpenRaid", false)
            self.LibOpenRaid.RequestKeystoneDataFromGuild()
        elseif config.guild and not IsInGuild() then
            TMH:Print("Guild keystone request skipped: not in a guild", false)
        end
    end
end

function MythicPlusModule:GetKeystoneData()
    local keystones = {}
    local config = TMH.db.modules.mythicPlus
    
    -- Step 1: LibKeystone (DBM/BigWigs) - use stored data from callbacks (highest priority)
    if self.LibKeystone and self.keystoneData then
        for playerName, data in pairs(self.keystoneData) do
            if data.mapID and data.level and data.level > 0 then
                local unitType = self:GetUnitType(playerName)
                if self:ShouldShowKeystone(unitType, config) then
                    -- Get class ID from unit if available
                    local classID = select(3, UnitClass(playerName))
                    keystones[playerName] = {
                        mapID = data.mapID,
                        level = data.level,
                        classID = classID,
                        unitType = unitType,
                        source = "LibKeystone"
                    }
                end
            end
        end
    end
    
    -- Step 2: LibOpenRaid (Details) - add data for players not already in keystones table
    if self.LibOpenRaid then
        local allKeys = self.LibOpenRaid.GetAllKeystonesInfo()
        if allKeys then
            for unit, data in pairs(allKeys) do
                if data.challengeMapID and data.level and data.level > 0 then
                    -- Normalize player name (remove realm)
                    local playerName = strsplit("-", unit)
                    
                    -- Only add if we don't already have data for this player
                    if not keystones[playerName] then
                        local unitType = self:GetUnitType(unit)
                        if self:ShouldShowKeystone(unitType, config) then
                            keystones[playerName] = {
                                mapID = data.challengeMapID,
                                level = data.level,
                                classID = data.classID,
                                unitType = unitType,
                                source = "LibOpenRaid"
                            }
                        end
                    end
                end
            end
        end
    end
    
    -- Step 3: Native API (player's own keystone only) - fallback if not already present
    if config.ownKey then
        local playerName = UnitName("player")
        if not keystones[playerName] then
            local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
            local level = C_MythicPlus.GetOwnedKeystoneLevel()
            
            if mapID and level then
                local _, _, classID = UnitClass("player")
                keystones[playerName] = {
                    mapID = mapID,
                    level = level,
                    classID = classID,
                    unitType = "player",
                    source = "Native API"
                }
            end
        end
    end
    
    return keystones
end

function MythicPlusModule:GetUnitType(unit)
    -- Strip realm from unit name for comparison
    local unitName = strsplit("-", unit)
    local playerName = UnitName("player")
    
    if unitName == playerName or unit == playerName then
        return "player"
    elseif UnitInRaid(unit) or UnitInRaid(unitName) then
        return "raid"
    elseif UnitInParty(unit) or UnitInParty(unitName) then
        return "party"
    elseif self.guildRoster[unit] or self.guildRoster[unitName] then
        return "guild"
    end
    
    return "unknown"
end

function MythicPlusModule:ShouldShowKeystone(unitType, config)
    if unitType == "player" and config.ownKey then return true end
    if unitType == "party" and config.party then return true end
    if unitType == "raid" and config.raid then return true end
    if unitType == "guild" and config.guild then return true end
    return false
end

function MythicPlusModule:Update()
    if not TMH.db.modules.mythicPlus.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    -- Get keystone data from available sources
    local keystones = self:GetKeystoneData()
    
    -- Track which bars should be visible
    local visibleBars = {}
    
    -- Create bars for each keystone
    for unit, data in pairs(keystones) do
        local barId = "key_" .. unit
        visibleBars[barId] = true
        
        local bar = self.activeBars[barId]
        if not bar then
            bar = TMH:CreateProgressBar(barId, "", {r = 0.2, g = 0.2, b = 0.2, a = 0.8})
            self.activeBars[barId] = bar
        end
        
        -- Color logic: guild entries use a guild-green tint so they don't appear black; others use class color when available
        local classColor
        if data.unitType == "guild" then
            classColor = {r = 0.1, g = 0.8, b = 0.2, a = 0.8}
        else
            classColor = {r = 0.2, g = 0.2, b = 0.2, a = 0.8}
            if data.classID then
                local _, className = GetClassInfo(data.classID)
                if className and C_ClassColor and C_ClassColor.GetClassColor(className) then
                    local color = C_ClassColor.GetClassColor(className)
                    classColor = {r = color.r, g = color.g, b = color.b, a = 0.8}
                end
            end
        end
        
        -- Build display text
        local unitName = strsplit("-", unit) -- Remove realm
        local dungeonAbbr = self:GetDungeonAbbreviation(data.mapID)
        local leftText = unitName
        local rightText = dungeonAbbr .. "+" .. data.level
        
        -- Color the player name by class
        local colorHex = string.format("%02x%02x%02x", classColor.r * 255, classColor.g * 255, classColor.b * 255)
        leftText = "|cFF" .. colorHex .. leftText .. "|r"
        
        -- Update bar
        bar:UpdateProgress(100, leftText, rightText, classColor)
    end
    
    -- Remove any bars that should no longer be visible
    for barId, _ in pairs(self.activeBars) do
        if not visibleBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function MythicPlusModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function MythicPlusModule:GetDungeonAbbreviation(mapID)
    -- Check cache first
    if self.dungeonNameCache[mapID] then
        return self.dungeonNameCache[mapID]
    end
    
    local abbr = nil
    
    -- Try to get from C_ChallengeMode API
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    if name then
        -- Create abbreviation from full name
        -- Take first letter of each word (excluding common words)
        local words = {}
        for word in string.gmatch(name, "%S+") do
            -- Skip common words
            local lower = string.lower(word)
            if lower ~= "the" and lower ~= "of" and lower ~= "and" then
                table.insert(words, word)
            end
        end
        
        if #words == 1 then
            -- Single word, take first 2-3 letters
            abbr = string.sub(words[1], 1, math.min(3, #words[1]))
        else
            -- Multiple words, take first letter of each
            abbr = ""
            for _, word in ipairs(words) do
                abbr = abbr .. string.sub(word, 1, 1)
            end
        end
        abbr = string.upper(abbr)
    end
    
    -- Fallback to hardcoded table if no API result or prefer known abbreviation
    if not abbr or DUNGEON_NAMES[mapID] then
        abbr = DUNGEON_NAMES[mapID] or "???"
    end
    
    -- Cache the result
    self.dungeonNameCache[mapID] = abbr
    return abbr
end

function MythicPlusModule:GetStatus()
    local count = 0
    local sources = {}
    
    for _, data in pairs(self.activeBars) do
        count = count + 1
    end
    
    -- Detect which libraries are active
    if self.LibKeystone then
        table.insert(sources, "LibKeystone")
    end
    if self.LibOpenRaid then
        table.insert(sources, "LibOpenRaid")
    end
    if #sources == 0 then
        table.insert(sources, "Native API")
    end
    
    local sourceText = table.concat(sources, " + ")
    return string.format("Tracking %d keystones (%s)", count, sourceText)
end

-- Register the module with the main addon
TMH:RegisterModule("mythicPlus", MythicPlusModule)


local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for MythicPlusModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("mythicPlus", "Mythic+ Keystones", "Track Mythic+ keystones", true)
    
    TMH.ConfigUI:RegisterModuleConfig("mythicPlus", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Mythic+ Keystones")
        TMH.ConfigUI.subcategories.mythicPlus = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Keystones"))
        
        -- Own key
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.mythicPlus.ownKey",
                Settings.VarType.Boolean, "Your Keystone", true,
                function() return TMH.db.modules.mythicPlus.ownKey end,
                function(value)
                    TMH.db.modules.mythicPlus.ownKey = value
                    if TMH.activeModules.mythicPlus then TMH.activeModules.mythicPlus:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show your own keystone")
        end
        
        -- Party
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.mythicPlus.party",
                Settings.VarType.Boolean, "Party Keystones", true,
                function() return TMH.db.modules.mythicPlus.party end,
                function(value)
                    TMH.db.modules.mythicPlus.party = value
                    if TMH.activeModules.mythicPlus then TMH.activeModules.mythicPlus:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show party member keystones")
        end
        
        -- Raid
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.mythicPlus.raid",
                Settings.VarType.Boolean, "Raid Keystones", false,
                function() return TMH.db.modules.mythicPlus.raid end,
                function(value)
                    TMH.db.modules.mythicPlus.raid = value
                    if TMH.activeModules.mythicPlus then TMH.activeModules.mythicPlus:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show raid member keystones")
        end
        
        -- Guild
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.mythicPlus.guild",
                Settings.VarType.Boolean, "Guild Keystones", false,
                function() return TMH.db.modules.mythicPlus.guild end,
                function(value)
                    TMH.db.modules.mythicPlus.guild = value
                    if TMH.activeModules.mythicPlus then TMH.activeModules.mythicPlus:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show guild member keystones")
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

