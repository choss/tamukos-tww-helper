local addonName, TMH = ...
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

--[[
===============================================================================
TAMUKO'S TWW HELPER - CORE FRAMEWORK
===============================================================================    frame:SetBackdrop({
        bgFile = TMH.Config.borders.backdrop.bgFile,
        edgeFile = TMH.Config.borders.backdrop.edgeFile,
        tile = TMH.Config.borders.backdrop.tile,
        tileSize = 0,
        edgeSize = 1,
        insets = {left = 0, right = 0, top = 0, bottom = 0}
    })
    frame:SetBackdropColor(TMH.Config:GetColor("background", "frame")) -- Fully transparent background
    frame:SetBackdropBorderColor(0, 0, 0, 0.8) -- Black border
    
    -- Title with WeakAura-style font and bigger top margin
    local title = self:CreateStyledText(frame, "Midnight Helper", 18, "TOPLEFT", frame, "TOPLEFT", 5, TMH.Config.spacing.frame.titleMargin)
    title:SetTextColor(TMH.Config:GetColor("text", "white")) -- White title text
    
    -- Container for progress bars with proper padding (adjusted for bigger title margin)
    local container = CreateFrame("Frame", nil, frame)
    container:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, TMH.Config.spacing.container.topMargin)
    container:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -5, 5)=============
Main addon framework providing module management, event system, and UI
components for tracking The War Within content.

Core Features:
- Module registration and lifecycle managemen    self.bars[id] = nil
    
    -- No need to reposition - bars are positioned dynamically when created
end

-- Slash commandsvent system (replacing Ace3 dependencies)
- Progress bar management with positioning
- Timer system with repeating timers
- Saved variables with per-character storage
- Debug commands and testing utilities

Modules Supported:
- Timer Module: Beledar's Shadow, Theater Troupe events
- Bountiful Delves Module: Zone-based delve tracking
- Faction Progress Module: Reputation tracking (planned)
- Great Vault Module: Weekly progress tracking (planned)

Author: Tamuko
Version: 1.0
Interface: 11.0.5+ (TWW)
===============================================================================
--]]

-- Create main addon table with simple event system
local TMH = select(2, ...)
if not TMH then
    TMH = {}
end

-- Make it globally accessible
TamukosMidnightHelper = TMH

-- SavedVariables name (must match TOC file)
local SAVED_VARS_NAME = "TamukosMidnightHelperDB"

TMH.events = TMH.events or {}
TMH.timers = TMH.timers or {}
TMH.db = TMH.db or {}
TMH.modules = TMH.modules or {}
TMH.moduleOrder = TMH.moduleOrder or {}  -- Ordered list of module names
TMH.activeModules = TMH.activeModules or {}
TMH.bars = TMH.bars or {}
TMH.barOrder = TMH.barOrder or {}  -- Ordered list of bar IDs
TMH.barCount = TMH.barCount or 0

-- Simple event system
function TMH:RegisterEvent(event, callback)
    if not self.events[event] then
        self.events[event] = {}
        self.frame:RegisterEvent(event)
    end
    if callback then
        table.insert(self.events[event], callback)
    end
end

function TMH:UnregisterEvent(event)
    if self.events[event] then
        self.frame:UnregisterEvent(event)
        self.events[event] = nil
    end
end

-- Simple timer system  
function TMH:ScheduleRepeatingTimer(callback, interval)
    local timer = {
        callback = callback,
        interval = interval,
        lastRun = GetTime()
    }
    table.insert(self.timers, timer)
    return timer
end

function TMH:CancelTimer(timer)
    for i, t in ipairs(self.timers) do
        if t == timer then
            table.remove(self.timers, i)
            break
        end
    end
end

-- Print function
function TMH:Print(msg, force)
    if force or (self.db and self.db.debug) then
        print("|cFF00BFFF[Midnight Helper]|r " .. msg)
    end
end

-- Addon constants
local ADDON_VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version") or "Development"
local API_VERSION = GetBuildInfo()

-- Module system
TMH.modules = {}
TMH.activeModules = {}

-- Deep merge helper function
local function DeepMerge(target, source)
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = {}
            end
            DeepMerge(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

-- Initialization
function TMH:Initialize()
    -- Create event frame
    self.frame = CreateFrame("Frame", "TamukosMidnightHelperEventFrame")
    self.frame:SetScript("OnEvent", function(frame, event, ...)
        self:OnEvent(event, ...)
    end)
    
    -- Create context menu frame
    self.ContextMenu = CreateFrame("Frame", "TamukosMidnightHelperContextMenu", UIParent, "UIDropDownMenuTemplate")
    
    self:Print("Tamuko's Midnight Helper v" .. ADDON_VERSION .. " loaded for WoW " .. API_VERSION, true)
end

function TMH:OnEvent(event, ...)
    -- Handle events
    if event == "ADDON_LOADED" then
        local loadedAddonName = ...
        if loadedAddonName == addonName then
            self:OnAddonLoaded()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        self:OnPlayerEnteringWorld()
    elseif event == "QUEST_COMPLETE" then
        self:OnQuestComplete(event, ...)
    elseif event == "QUEST_LOG_UPDATE" then
        self:OnQuestLogUpdate()
    end
    
    -- Call registered callbacks
    if self.events[event] then
        for _, callback in ipairs(self.events[event]) do
            callback(event, ...)
        end
    end
end

function TMH:OnAddonLoaded()
    self:UnregisterEvent("ADDON_LOADED")
    
    -- Initialize saved variables (must happen after ADDON_LOADED)
    _G[SAVED_VARS_NAME] = _G[SAVED_VARS_NAME] or {}
    local savedVars = _G[SAVED_VARS_NAME]
    
    -- Deep merge default settings with saved variables
    DeepMerge(savedVars, TMH.Defaults)
    self.db = savedVars
    
    -- Create main UI frame
    self:CreateMainFrame()

    -- Initialize auto visibility
    if self.AutoVisibility and self.AutoVisibility.Initialize then
        self.AutoVisibility:Initialize()
    end
    
    -- Initialize configuration UI
    if self.ConfigUI and self.ConfigUI.Initialize then
        self.ConfigUI:Initialize()
    end
    
    -- Initialize modules
    self:InitializeModules()
end

function TMH:OnPlayerEnteringWorld()
    -- Update all active modules
    for name, module in pairs(self.activeModules) do
        if type(module.Update) == "function" then
            module:Update()
        end
    end
end

function TMH:OnQuestComplete(event, questID)
    -- Notify modules about quest completion
    for name, module in pairs(self.activeModules) do
        if type(module.OnQuestComplete) == "function" then
            module:OnQuestComplete(event, questID)
        end
    end
end

function TMH:OnQuestLogUpdate()
    -- Notify modules about quest log updates
    for name, module in pairs(self.activeModules) do
        if type(module.OnQuestUpdate) == "function" then
            module:OnQuestUpdate()
        end
    end
end

-- Timer update function
function TMH:UpdateTimers()
    local currentTime = GetTime()
    for i = #self.timers, 1, -1 do
        local timer = self.timers[i]
        if currentTime - timer.lastRun >= timer.interval then
            timer.callback()
            timer.lastRun = currentTime
        end
    end
end

-- Main UI Frame
function TMH:CreateMainFrame()
    if self.mainFrame then return end
    
    local frame = CreateFrame("Frame", "TamukosMidnightHelperFrame", UIParent, "BackdropTemplate")
    frame:SetSize(220, 30)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        -- Save position
        local point, _, relativePoint, x, y = frame:GetPoint()
        self.db.ui.mainFrame.point = point
        self.db.ui.mainFrame.x = x
        self.db.ui.mainFrame.y = y
        -- (db is the SavedVariables table itself)
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            local menu = {
                {
                    text = frame:IsShown() and "Hide Frame" or "Show Frame",
                    notCheckable = true,
                    func = function()
                        if TMH.SetMainFrameVisibility then
                            TMH:SetMainFrameVisibility(not frame:IsShown())
                        end
                    end
                },
                {
                    text = "Cancel",
                    notCheckable = true,
                }
            }
            
            -- Initialize dropdown menu
            local dropdown = CreateFrame("Frame", "TamukosMidnightHelperDropdown", UIParent, "UIDropDownMenuTemplate")
            UIDropDownMenu_Initialize(dropdown, function(self, level)
                for _, item in ipairs(menu) do
                    UIDropDownMenu_AddButton(item, level)
                end
            end, "MENU")
            
            ToggleDropDownMenu(1, nil, dropdown, self, 0, 0)
        end
    end)
    
    -- Tooltip for frame
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Left-drag to move | Right-click to toggle")
        GameTooltip:Show()
    end)
    
    frame:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    
    frame:SetFrameStrata("MEDIUM")
    frame:SetFrameLevel(1)
    
    -- Set position from saved variables
    local ui = self.db.ui.mainFrame
    frame:SetPoint(ui.point or "CENTER", UIParent, ui.point or "CENTER", ui.x or 0, ui.y or 0)
    
    -- Backdrop - no border on main frame
    frame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = nil,
        tile = false,
        tileSize = 0,
        edgeSize = 0,
        insets = {left = 0, right = 0, top = 0, bottom = 0}
    })
    frame:SetBackdropColor(0, 0, 0, 0) -- Fully transparent background
    
    -- Title frame with border
    local titleFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    titleFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    titleFrame:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    titleFrame:SetHeight(32)
    titleFrame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        tile = false,
        tileSize = 0,
        edgeSize = 1,
        insets = {left = 0, right = 0, top = 0, bottom = 0}
    })
    titleFrame:SetBackdropColor(0, 0, 0, 0) -- Transparent background
    titleFrame:SetBackdropBorderColor(TMH.Config:GetColor("border", "title")) -- Black border
    
    -- Title with WeakAura-style font and bigger top margin
    local title = self:CreateStyledText(titleFrame, "Midnight Helper", 18, "TOPLEFT", titleFrame, "TOPLEFT", 5, -8)
    title:SetTextColor(1, 1, 1, 1) -- White title text
    
    -- Make title frame non-interactive so it doesn't block mouse events
    titleFrame:EnableMouse(false)
    
    -- Container for progress bars with proper padding (adjusted for bigger title margin)
    local container = CreateFrame("Frame", nil, frame)
    container:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, -32)
    container:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -5, 5)
    container:EnableMouse(false)  -- Don't intercept mouse events
    
    self.mainFrame = frame
    self.barContainer = container
    self.bars = {}
    self.barOrder = {}
    self.barCount = 0
    
    if not self.db.ui.mainFrame.shown then
        frame:Hide()
    end
end

function TMH:SetMainFrameVisibility(show)
    if not self.mainFrame then return end
    if show then
        self.mainFrame:Show()
        self.db.ui.mainFrame.shown = true
    else
        self.mainFrame:Hide()
        self.db.ui.mainFrame.shown = false
    end
    -- (db is the SavedVariables table itself)
end

-- Utility function for styled text
function TMH:CreateStyledText(parent, text, fontSize, ...)
    local fontName, defaultSize = TMH.Config:GetFont("normal")
    local fontPath = "Fonts\\FRIZQT__.TTF" -- Default WoW font
    if LSM then
        fontPath = LSM:Fetch("font", fontName, true) or fontPath
    end
    
    local textFrame = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    textFrame:SetFont(fontPath, fontSize or defaultSize, "OUTLINE")
    textFrame:SetText(text)
    
    if ... then
        textFrame:SetPoint(...)
    end
    
    return textFrame
end

-- Module management
function TMH:RegisterModule(name, moduleTable)
    if self.modules[name] then
        self:Print("Warning: Module '" .. name .. "' already registered")
        return
    end
    
    self.modules[name] = moduleTable
    table.insert(self.moduleOrder, name)  -- Track registration order
    moduleTable.name = name
    moduleTable.addon = self
    
    -- Set up module with default methods if not provided
    if not moduleTable.Initialize then
        moduleTable.Initialize = function() end
    end
    if not moduleTable.Update then
        moduleTable.Update = function() end
    end
    if not moduleTable.Enable then
        moduleTable.Enable = function() end
    end
    if not moduleTable.Disable then
        moduleTable.Disable = function() end
    end
end

function TMH:InitializeModules()
    -- Initialize modules in the order they were registered
    for _, name in ipairs(self.moduleOrder) do
        local module = self.modules[name]
        if module and self.db.modules[name] and self.db.modules[name].enabled then
            self:EnableModule(name)
        end
    end
end

function TMH:EnableModule(name)
    local module = self.modules[name]
    if not module then return end
    
    if self.activeModules[name] then return end
    
    if type(module.Initialize) == "function" then
        module:Initialize()
    end
    if type(module.Enable) == "function" then
        module:Enable()
    end
    self.activeModules[name] = module
    self:Print("Enabled module: " .. name)
end

function TMH:DisableModule(name)
    local module = self.activeModules[name]
    if not module then return end
    
    if type(module.Disable) == "function" then
        module:Disable()
    end
    self.activeModules[name] = nil
    self:Print("Disabled module: " .. name)
end

-- Bar management for modules
function TMH:CalculateNextYOffset()
    -- Calculate the next Y position by summing up heights of all existing bars/headers in order
    local totalOffset = 0
    
    -- Use the ordered list to calculate positions
    for _, id in ipairs(self.barOrder) do
        local item = self.bars[id]
        if item then
            if item.isHeader then
                totalOffset = totalOffset + TMH.Config.spacing.modules.headerHeight + TMH.Config.spacing.bars.spacing
            else
                -- Bar height + text height extending above + spacing between bars
                local barTotalHeight = TMH.Config.spacing.bars.height + TMH.Config.spacing.bars.textHeight
                totalOffset = totalOffset + barTotalHeight + TMH.Config.spacing.bars.spacing
            end
        end
    end
    
    return -totalOffset
end

function TMH:CreateModuleHeader(moduleName, displayName)
    local headerId = "header_" .. moduleName
    
    -- Check if header already exists
    if self.bars[headerId] then
        return self.bars[headerId]
    end
    
    -- Create a frame for the header
    local header = CreateFrame("Frame", nil, self.barContainer)
    header:SetSize(TMH.Config.spacing.bars.width, TMH.Config.spacing.modules.headerHeight)
    
    -- Position the header
    local yOffset = self:CalculateNextYOffset()
    header:SetPoint("TOPLEFT", self.barContainer, "TOPLEFT", 0, yOffset)
    
    -- Header text
    local fontName, fontSize = TMH.Config:GetFont("moduleHeader")
    local fontPath = "Fonts\\FRIZQT__.TTF"
    if LSM then
        fontPath = LSM:Fetch("font", fontName, true) or fontPath
    end
    
    local headerText = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    headerText:SetFont(fontPath, fontSize, "OUTLINE")
    headerText:SetPoint("LEFT", header, "LEFT", 0, 0)
    headerText:SetText(displayName or moduleName)
    headerText:SetTextColor(TMH.Config:GetColor("text", "white"))
    headerText:SetJustifyH("LEFT")
    
    -- Store the header and track order
    self.bars[headerId] = {
        frame = header,
        isHeader = true
    }
    table.insert(self.barOrder, headerId)
    
    return header
end

function TMH:CreateProgressBar(id, name, color, sortOrder)
    -- If bar already exists, update its color and sortOrder
    if self.bars[id] then
        if color then
            self.bars[id]:SetBarColor(color)
        end
        if sortOrder ~= nil then
            self.bars[id].sortOrder = sortOrder
        end
        return self.bars[id]
    end
    
    local fontName, fontSize = TMH.Config:GetFont("normal")
    local bgR, bgG, bgB, bgA = TMH.Config:GetColor("background", "bar")
    
    local bar = ProgressBar:Create(
        self.barContainer,
        TMH.Config.spacing.bars.width,
        TMH.Config.spacing.bars.height,
        color or TMH.Config:GetColorTable("progress", "default"),
        {r = bgR, g = bgG, b = bgB, a = bgA},  -- Unfilled color from config
        nil, nil,
        {
            texture = "Blizzard",  -- Use a commonly available texture
            borderSize = 1,
            borderColor = TMH.Config:GetColorTable("border", "frame"),  -- Black border from theme
            font = fontName,
            fontSize = fontSize
        }
    )
    
    -- Position the bar - will be repositioned by RepositionAllBars later
    local yOffset = self:CalculateNextYOffset()
    bar:SetPosition("TOPLEFT", self.barContainer, "TOPLEFT", 0, yOffset)
    bar:UpdateProgress(0, name or "Unknown", "")
    
    -- Store sortOrder if provided
    bar.sortOrder = sortOrder
    
    self.bars[id] = bar
    table.insert(self.barOrder, id)
    
    -- Mark that repositioning is needed (will happen after all updates)
    self.needsReposition = true
    
    return bar
end

function TMH:RemoveProgressBar(id)
    if not self.bars[id] then return end
    
    local barOrHeader = self.bars[id]
    
    -- Handle both progress bars and headers
    if barOrHeader.isHeader then
        if barOrHeader.frame then
            barOrHeader.frame:Hide()
            barOrHeader.frame:SetParent(nil)
            barOrHeader.frame = nil
        end
    else
        -- Use Destroy method for proper cleanup of progress bars
        if barOrHeader.Destroy then
            barOrHeader:Destroy()
        elseif barOrHeader.frame then
            barOrHeader.frame:Hide()
            barOrHeader.frame:SetParent(nil)
            barOrHeader.frame = nil
        end
    end
    
    self.bars[id] = nil
    
    -- Remove from order list
    for i, barId in ipairs(self.barOrder) do
        if barId == id then
            table.remove(self.barOrder, i)
            break
        end
    end
    
    -- Reposition all remaining bars to fill the gap
    self:RepositionAllBars()
end

function TMH:RepositionAllBars()
    -- Sort barOrder to ensure deterministic positioning
    -- This ensures bars appear in the same order on first login and after reloads
    table.sort(self.barOrder, function(a, b)
        -- Extract module name from ID
        -- Headers: "header_modulename"
        -- Bars: "modulename_something"
        local aIsHeader = a:match("^header_")
        local bIsHeader = b:match("^header_")
        
        local aModule, aRest
        local bModule, bRest
        
        if aIsHeader then
            aModule = a:match("^header_(.+)$")
            aRest = "0_header"  -- Headers sort before bars within module
        else
            aModule = a:match("^([^_]+)_") or a
            aRest = a
        end
        
        if bIsHeader then
            bModule = b:match("^header_(.+)$")
            bRest = "0_header"
        else
            bModule = b:match("^([^_]+)_") or b
            bRest = b
        end
        
        -- Define module ordering and mapping
        -- Some modules use different names for headers vs bars
        -- TODO: Make module order user-configurable (drag-and-drop or manual order definition)
        --       This would allow users to customize which modules appear first/last
        --       Could be stored in SavedVariables as TMH.db.ui.moduleOrder override
        local moduleMapping = {
            activities = "activities",  -- header_activities
            timer = "activities",       -- timer_* bars
            delves = "delves",          -- header_delves
            delve = "delves",           -- delve_* bars
            factions = "factions",      -- header_factions
            faction = "factions",       -- faction_* bars
            vault = "vault",            -- header_vault and vault_* bars
            currency = "currency",      -- header_currency and currency_* bars
            weekly = "weekly",          -- header_weekly and weekly_* bars
            professions = "professions", -- header_professions
            prof = "professions",       -- prof_* bars
            mythicPlus = "mythicPlus",  -- header_mythicPlus
            key = "mythicPlus",         -- key_* bars
            rares = "rares",            -- header_rares
            rare = "rares",             -- rare_* bars
            characterstats = "characterstats", -- header_characterstats
            stat = "characterstats",    -- stat_* bars
        }
        
        local moduleOrder = {
            activities = 1,
            delves = 2,
            factions = 3,
            vault = 4,
            currency = 5,
            weekly = 6,
            professions = 7,
            mythicPlus = 8,
            rares = 9,
            characterstats = 10,
        }
        
        -- Map extracted module names to canonical names
        aModule = moduleMapping[aModule] or aModule
        bModule = moduleMapping[bModule] or bModule
        
        local aOrder = moduleOrder[aModule] or 99
        local bOrder = moduleOrder[bModule] or 99
        
        -- First sort by module order
        if aOrder ~= bOrder then
            return aOrder < bOrder
        end
        
        -- Within same module, headers always come first
        if aIsHeader and not bIsHeader then
            return true
        elseif not aIsHeader and bIsHeader then
            return false
        end
        
        -- Both are bars (or both headers), check for sortOrder
        local aBar = self.bars[a]
        local bBar = self.bars[b]
        
        if aBar and bBar and not aIsHeader and not bIsHeader then
            local aSortOrder = aBar.sortOrder
            local bSortOrder = bBar.sortOrder
            
            -- If both have sortOrder, compare them
            if aSortOrder and bSortOrder then
                return aSortOrder < bSortOrder
            elseif aSortOrder then
                return true  -- Items with sortOrder come first
            elseif bSortOrder then
                return false
            end
        end
        
        -- Fall back to ID-based sorting (header comes first "0_header")
        return aRest < bRest
    end)
    
    local yOffset = 0
    
    for _, id in ipairs(self.barOrder) do
        local item = self.bars[id]
        if item then
            if item.isHeader then
                -- Reposition header
                item.frame:ClearAllPoints()
                item.frame:SetPoint("TOPLEFT", self.barContainer, "TOPLEFT", 0, -yOffset)
                yOffset = yOffset + TMH.Config.spacing.modules.headerHeight + TMH.Config.spacing.bars.spacing
            else
                -- Reposition bar
                item:SetPosition("TOPLEFT", self.barContainer, "TOPLEFT", 0, -yOffset)
                local barTotalHeight = TMH.Config.spacing.bars.height + TMH.Config.spacing.bars.textHeight
                yOffset = yOffset + barTotalHeight + TMH.Config.spacing.bars.spacing
            end
        end
    end
end

-- Commands (read from data.lua for easy configuration)
if TMH.Data and TMH.Data.SlashCommands and TMH.Data.SlashCommands.main then
    for i, cmd in ipairs(TMH.Data.SlashCommands.main) do
        _G["SLASH_TAMUKOSMIDNIGHT" .. i] = cmd
    end
else
    -- Fallback if data.lua not loaded
    SLASH_TAMUKOSMIDNIGHT1 = "/tmh"
    SLASH_TAMUKOSMIDNIGHT2 = "/tamukosmidnight"
end
SlashCmdList["TAMUKOSMIDNIGHT"] = function(msg)
    local cmd = string.lower(msg or "")
    
    if cmd == "toggle" then
        if TMH.SetMainFrameVisibility then
            TMH:SetMainFrameVisibility(not TMH.mainFrame:IsShown())
        end
    elseif cmd == "reset" then
        TMH.mainFrame:ClearAllPoints()
        TMH.mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        TMH.db.ui.mainFrame.point = "CENTER"
        TMH.db.ui.mainFrame.x = 0
        TMH.db.ui.mainFrame.y = 0
        -- (db is the SavedVariables table itself)
        TMH:Print("Frame position reset to center")
    elseif cmd == "debug" then
        TMH:Print("=== DEBUG INFO ===")
        local activeCount = 0
        for _ in pairs(TMH.activeModules) do activeCount = activeCount + 1 end
        TMH:Print("Active modules: " .. activeCount)
        TMH:Print("Activities enabled: " .. (TMH.db.modules.activities.enabled and "Yes" or "No"))
        TMH:Print("Server time: " .. GetServerTime())
        TMH:Print("Active bars: " .. TMH.barCount)
        for name, module in pairs(TMH.activeModules) do
            TMH:Print("  - " .. name .. " module loaded")
        end
    elseif cmd == "test" then
        TMH:Print("Testing timer calculations...")
        -- Force update the activities module
        if TMH.activeModules.activities then
            TMH.activeModules.activities:Update()
            TMH:Print("Activities module updated")
        else
            TMH:Print("Activities module not found!")
        end
    elseif cmd == "delves" then
        TMH:Print("=== DELVES DEBUG ===")
        if TMH.activeModules.delves then
            TMH.activeModules.delves:DebugDelves()
            TMH:Print(TMH.activeModules.delves:GetStatus())
        else
            TMH:Print("Delves module not loaded!")
        end
    elseif cmd == "keys" or cmd == "mythicplus" or cmd == "mplus" then
        TMH:Print("=== MYTHIC+ KEYSTONE DEBUG ===")
        if TMH.activeModules.mythicPlus then
            TMH:Print(TMH.activeModules.mythicPlus:GetStatus())
        else
            TMH:Print("Mythic+ module not loaded!")
        end
    elseif cmd == "waypoint" and TMH.activeModules.delves then
        TMH.activeModules.delves:ClearWaypoints()
    elseif cmd == "config" then
        if TMH.ConfigUI and TMH.ConfigUI.OpenSettings then
            TMH.ConfigUI:OpenSettings()
        else
            TMH:Print("Config UI not loaded!")
        end
    else
        TMH:Print("Commands:", true)
        TMH:Print("  /tmh toggle - Hide/show frame", true)
        TMH:Print("  /tmh reset - Reset position", true)
        TMH:Print("  /tmh debug - Show debug info", true)
        TMH:Print("  /tmh test - Test timer update", true)
        TMH:Print("  /tmh delves - Debug delve status", true)
        TMH:Print("  /tmh keys - Check Mythic+ keystone library status", true)
        TMH:Print("  /tmh waypoint - Clear waypoint", true)
        TMH:Print("  /tmh config - Open config panel", true)
    end
end

-- Create update frame for timers and repositioning
local updateFrame = CreateFrame("Frame")
updateFrame:SetScript("OnUpdate", function()
    TMH:UpdateTimers()
    
    -- Check if repositioning is needed and do it once per frame
    if TMH.needsReposition then
        TMH:RepositionAllBars()
        TMH.needsReposition = false
    end
end)

-- Initialize addon when loaded
TMH:Initialize()
TMH:RegisterEvent("ADDON_LOADED")