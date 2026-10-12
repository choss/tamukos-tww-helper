local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
PROFESSIONS MODULE
===============================================================================
Tracks weekly profession activities and knowledge point opportunities in TWW.

Features:
- Tracks 11 professions (8 crafting + 3 gathering)
- 6 event types per profession: Chests, Crafting Orders, Darkmoon Faire, 
  Gathering Drops, Profession Quests, Treatises
- Quest completion tracking via C_QuestLog.IsQuestFlaggedCompleted
- Shows progress for multi-quest events (Chests: X/2, Drops: X/6)
- Hide completed events option
- Hide maxed professions option
- Per-profession ignore list
- Color-coded bars per event type
- Abbreviated profession names (AL, BS, EC, EG, HB, IS, JC, LW, MN, SK, TL)

Professions:
- Alchemy (171, skillID 2871)
- Blacksmithing (164, skillID 2872)
- Enchanting (333, skillID 2874)
- Engineering (202, skillID 2875)
- Herbalism (182, skillID 2877)
- Inscription (773, skillID 2878)
- Jewelcrafting (755, skillID 2879)
- Leatherworking (165, skillID 2880)
- Mining (186, skillID 2881)
- Skinning (393, skillID 2882)
- Tailoring (197, skillID 2883)

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local ProfessionsModule = {}

-- Profession database - build lookup from TMH.Data
local PROFESSIONS = {}
if TMH.Data.Professions then
    for _, prof in ipairs(TMH.Data.Professions) do
        PROFESSIONS[prof.skillLineID] = {
            name = prof.name:sub(1, 2):upper(),  -- First 2 letters abbreviated
            fullName = prof.name,
            skillID = prof.skillLineID,
            index = prof.id
        }
    end
end

-- Ordered list for consistent display
local PROFESSION_ORDER = {171, 164, 333, 202, 182, 773, 755, 165, 186, 393, 197}

-- Event types with quest data from TMH.Data
local EVENT_TYPES = {
    chest = {
        name = "Chests",
        showProgress = true,
        sortOrder = 3,
        color = {r = 0.776, g = 0.608, b = 0.427, a = 0.8},  -- Brown
        quests = {
            [171] = {required = 2, questIDs = {83253, 83255}},
            [164] = {required = 2, questIDs = {83256, 83257}},
            [333] = {required = 2, questIDs = {83258, 83259}},
            [202] = {required = 2, questIDs = {83260, 83261}},
            [773] = {required = 2, questIDs = {83262, 83264}},
            [755] = {required = 2, questIDs = {83265, 83266}},
            [165] = {required = 2, questIDs = {83267, 83268}},
            [197] = {required = 2, questIDs = {83269, 83270}}
        }
    },
    
    craftOrder = {
        name = "Crafting Orders",
        showProgress = false,
        sortOrder = 4,
        color = {r = 0.863, g = 0.361, b = 0.384, a = 0.8},  -- Red
        quests = {
            [171] = {required = 1, questIDs = {84133}},
            [164] = {required = 1, questIDs = {84127}},
            [202] = {required = 1, questIDs = {84128}},
            [773] = {required = 1, questIDs = {84129}},
            [755] = {required = 1, questIDs = {84130}},
            [165] = {required = 1, questIDs = {84131}},
            [197] = {required = 1, questIDs = {84132}}
        }
    },
    
    dmfQuest = {
        name = "Darkmoon Faire",
        showProgress = false,
        sortOrder = 5,
        color = {r = 0.682, g = 0.282, b = 0.788, a = 0.8},  -- Purple
        quests = {
            [171] = {required = 1, questIDs = {29506}},
            [164] = {required = 1, questIDs = {29508}},
            [333] = {required = 1, questIDs = {29510}},
            [202] = {required = 1, questIDs = {29511}},
            [182] = {required = 1, questIDs = {29514}},
            [773] = {required = 1, questIDs = {29515}},
            [755] = {required = 1, questIDs = {29516}},
            [165] = {required = 1, questIDs = {29517}},
            [186] = {required = 1, questIDs = {29518}},
            [393] = {required = 1, questIDs = {29519}},
            [197] = {required = 1, questIDs = {29520}}
        }
    },
    
    drops = {
        name = "Drops",
        showProgress = true,
        sortOrder = 6,
        color = {r = 0.349, g = 0.776, b = 0.710, a = 0.8},  -- Teal
        quests = {
            [333] = {required = 6, questIDs = {84290, 84291, 84292, 84293, 84294, 84295}},
            [182] = {required = 6, questIDs = {81416, 81417, 81418, 81419, 81420, 81421}},
            [186] = {required = 6, questIDs = {83050, 83051, 83052, 83053, 83054, 83049}},
            [393] = {required = 6, questIDs = {81459, 81460, 81461, 81462, 81463, 81464}}
        }
    },
    
    profQuest = {
        name = "Quests",
        showProgress = false,
        sortOrder = 5,
        color = {r = 0.349, g = 0.776, b = 0.710, a = 0.8},  -- Teal
        quests = {
            [333] = {required = 1, questIDs = {84084, 84085, 84086}},
            [182] = {required = 1, questIDs = {82970, 82958, 82965, 82916, 82962}},
            [186] = {required = 1, questIDs = {83104, 83105, 83103, 83106, 83102}},
            [393] = {required = 1, questIDs = {83097, 83098, 83100, 82992, 82993}}
        }
    },
    
    treatise = {
        name = "Treatises",
        showProgress = false,
        sortOrder = 7,
        color = {r = 0.988, g = 0.953, b = 0.306, a = 0.8},  -- Yellow
        quests = {
            [171] = {required = 1, questIDs = {83725}},
            [164] = {required = 1, questIDs = {83726}},
            [333] = {required = 1, questIDs = {83727}},
            [202] = {required = 1, questIDs = {83728}},
            [182] = {required = 1, questIDs = {83729}},
            [773] = {required = 1, questIDs = {83730}},
            [755] = {required = 1, questIDs = {83731}},
            [165] = {required = 1, questIDs = {83732}},
            [186] = {required = 1, questIDs = {83733}},
            [393] = {required = 1, questIDs = {83734}},
            [197] = {required = 1, questIDs = {83735}}
        }
    }
}

-- Ordered list of event types for consistent display
local EVENT_ORDER = {"chest", "craftOrder", "dmfQuest", "drops", "profQuest", "treatise"}

function ProfessionsModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
    self.playerProfessions = {}
end

function ProfessionsModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("professions", "Professions")
        self.headerCreated = true
    end
    
    -- Get player's professions
    self:UpdatePlayerProfessions()
    
    -- Defensive: Ensure ignoredProfessions table exists
    local profConfig = TMH.db.modules.professions
    if type(profConfig.ignoredProfessions) ~= "table" then
        profConfig.ignoredProfessions = {}
    end
    
    self:Update()
    
    -- Register for quest-related events
    TMH:RegisterEvent("QUEST_TURNED_IN", function() self:Update() end)
    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("SKILL_LINES_CHANGED", function() 
        self:UpdatePlayerProfessions()
        self:Update()
    end)
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function ProfessionsModule:Disable()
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
        TMH:RemoveProgressBar("header_professions")
        self.headerCreated = false
    end
end

function ProfessionsModule:UpdatePlayerProfessions()
    self.playerProfessions = {}
    
    -- Get player's professions using C_TradeSkillUI
    local prof1, prof2 = GetProfessions()
    
    if prof1 then
        local name, _, _, _, _, _, skillLine = GetProfessionInfo(prof1)
        if skillLine and PROFESSIONS[skillLine] then
            self.playerProfessions[skillLine] = {
                index = prof1,
                name = name,
                isMaxed = self:IsProfessionMaxed(skillLine)
            }
        end
    end
    
    if prof2 then
        local name, _, _, _, _, _, skillLine = GetProfessionInfo(prof2)
        if skillLine and PROFESSIONS[skillLine] then
            self.playerProfessions[skillLine] = {
                index = prof2,
                name = name,
                isMaxed = self:IsProfessionMaxed(skillLine)
            }
        end
    end
end

function ProfessionsModule:IsProfessionMaxed(skillLine)
    -- Check if profession has all specializations maxed
    -- This is a placeholder - would need C_Traits API to properly check specialization points
    -- For now, return false to show all professions
    return false
end

function ProfessionsModule:Update()
    if not TMH.db.modules.professions.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    -- Track which bars should be visible
    local visibleBars = {}
    
    -- Iterate through player's professions in order
    for _, skillLine in ipairs(PROFESSION_ORDER) do
        if self.playerProfessions[skillLine] then
            local profData = PROFESSIONS[skillLine]
            local profConfig = TMH.db.modules.professions
            
            -- Check if profession is ignored
            if not profConfig.ignoredProfessions[profData.index] then
                -- Skip if maxed and hideMax is enabled
                if not (profConfig.hideMax and self.playerProfessions[skillLine].isMaxed) then
                    -- Check each event type
                    for _, eventKey in ipairs(EVENT_ORDER) do
                        if profConfig[eventKey] then
                            local eventData = EVENT_TYPES[eventKey]
                            local questData = eventData.quests[skillLine]
                            
                            if questData then
                                -- Check quest completion
                                local completed = 0
                                for _, questID in ipairs(questData.questIDs) do
                                    if C_QuestLog.IsQuestFlaggedCompleted(questID) then
                                        completed = completed + 1
                                    end
                                end
                                
                                local isComplete = completed >= questData.required
                                
                                -- Skip if complete and hideComplete is enabled
                                if not (isComplete and profConfig.hideComplete) then
                                    -- Create bar
                                    local barId = "prof_" .. skillLine .. "_" .. eventKey
                                    visibleBars[barId] = true
                                    
                                    local bar = self.activeBars[barId]
                                    if not bar then
                                        bar = TMH:CreateProgressBar(barId, "", eventData.color)
                                        self.activeBars[barId] = bar
                                    end
                                    
                                    -- Build display text
                                    local leftText = profData.name .. " - " .. eventData.name
                                    local rightText = ""
                                    
                                    if eventData.showProgress then
                                        -- Show progress (X/Y)
                                        if isComplete then
                                            rightText = "|cFFaad371" .. completed .. "/" .. questData.required .. "|r"
                                        else
                                            rightText = completed .. "/" .. questData.required
                                        end
                                    elseif isComplete then
                                        rightText = "|cFFaad371✓|r"
                                    end
                                    
                                    -- Update bar
                                    bar:UpdateProgress(100, leftText, rightText, eventData.color)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- Remove any bars that should no longer be visible
    for barId, _ in pairs(self.activeBars) do
        if not visibleBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function ProfessionsModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function ProfessionsModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeBars) do
        count = count + 1
    end
    return string.format("Tracking %d profession activities", count)
end

-- Register the module with the main addon
TMH:RegisterModule("professions", ProfessionsModule)


local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for ProfessionsModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("professions", "Professions", "Track profession knowledge and weekly activities", true)
    
    TMH.ConfigUI:RegisterModuleConfig("professions", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Professions")
        TMH.ConfigUI.subcategories.professions = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Hide completed
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.hideComplete",
                Settings.VarType.Boolean, "Hide Completed", true,
                function() return TMH.db.modules.professions.hideComplete end,
                function(value)
                    TMH.db.modules.professions.hideComplete = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide completed profession activities")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
        
        -- Treatises
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.treatise",
                Settings.VarType.Boolean, "Treatises", true,
                function() return TMH.db.modules.professions.treatise end,
                function(value)
                    TMH.db.modules.professions.treatise = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track weekly craftable treatises")
        end
        
        -- Gathering drops
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.drops",
                Settings.VarType.Boolean, "Gathering Drops", true,
                function() return TMH.db.modules.professions.drops end,
                function(value)
                    TMH.db.modules.professions.drops = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track gathering profession drops (Enchanting, Herbalism, Mining, Skinning)")
        end
        
        -- Profession quests
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.profQuest",
                Settings.VarType.Boolean, "Profession Trainer Quests", true,
                function() return TMH.db.modules.professions.profQuest end,
                function(value)
                    TMH.db.modules.professions.profQuest = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track profession trainer quests")
        end
        
        -- Treasure chests
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.chest",
                Settings.VarType.Boolean, "Treasure Chests", true,
                function() return TMH.db.modules.professions.chest end,
                function(value)
                    TMH.db.modules.professions.chest = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track treasure chest discoveries")
        end
        
        -- Craft orders
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.craftOrder",
                Settings.VarType.Boolean, "Artisan's Consortium Weekly", true,
                function() return TMH.db.modules.professions.craftOrder end,
                function(value)
                    TMH.db.modules.professions.craftOrder = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track Artisan's Consortium weekly quest")
        end
        
        -- Darkmoon Faire quest
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.dmfQuest",
                Settings.VarType.Boolean, "Darkmoon Faire Quest", true,
                function() return TMH.db.modules.professions.dmfQuest end,
                function(value)
                    TMH.db.modules.professions.dmfQuest = value
                    if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track Darkmoon Faire profession quest")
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

