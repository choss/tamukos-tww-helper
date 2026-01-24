local addonName, THH = ...
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

--[[
===============================================================================
TAMUKO'S TWW HELPER - CORE FRAMEWORK
===============================================================================    frame:SetBackdrop({
        bgFile = THH.Config.borders.backdrop.bgFile,
        edgeFile = THH.Config.borders.backdrop.edgeFile,
        tile = THH.Config.borders.backdrop.tile,
        tileSize = 0,
        edgeSize = 1,
        insets = {left = 0, right = 0, top = 0, bottom = 0}
    })
    frame:SetBackdropColor(THH.Config:GetColor("background", "frame")) -- Fully transparent background
    frame:SetBackdropBorderColor(0, 0, 0, 0.8) -- Black border
    
    -- Title with WeakAura-style font and bigger top margin
    local title = self:CreateStyledText(frame, "TWW Helper", 18, "TOPLEFT", frame, "TOPLEFT", 5, THH.Config.spacing.frame.titleMargin)
    title:SetTextColor(THH.Config:GetColor("text", "white")) -- White title text
    
    -- Container for progress bars with proper padding (adjusted for bigger title margin)
    local container = CreateFrame("Frame", nil, frame)
    container:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, THH.Config.spacing.container.topMargin)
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
local THH = select(2, ...)
if not THH then
    THH = {}
end

-- Make it globally accessible
TamukosTwwHelper = THH

-- SavedVariables name (must match TOC file)
local SAVED_VARS_NAME = "TamukosTwwHelper"

THH.events = THH.events or {}
THH.timers = THH.timers or {}
THH.db = THH.db or {}
THH.modules = THH.modules or {}
THH.moduleOrder = THH.moduleOrder or {}  -- Ordered list of module names
THH.activeModules = THH.activeModules or {}
THH.bars = THH.bars or {}
THH.barOrder = THH.barOrder or {}  -- Ordered list of bar IDs
THH.barCount = THH.barCount or 0

-- Simple event system
function THH:RegisterEvent(event, callback)
    if not self.events[event] then
        self.events[event] = {}
        self.frame:RegisterEvent(event)
    end
    if callback then
        table.insert(self.events[event], callback)
    end
end

function THH:UnregisterEvent(event)
    if self.events[event] then
        self.frame:UnregisterEvent(event)
        self.events[event] = nil
    end
end

-- Simple timer system  
function THH:ScheduleRepeatingTimer(callback, interval)
    local timer = {
        callback = callback,
        interval = interval,
        lastRun = GetTime()
    }
    table.insert(self.timers, timer)
    return timer
end

function THH:CancelTimer(timer)
    for i, t in ipairs(self.timers) do
        if t == timer then
            table.remove(self.timers, i)
            break
        end
    end
end

-- Print function
function THH:Print(msg, force)
    if force or (self.db and self.db.debug) then
        print("|cFF00BFFF[TWW Helper]|r " .. msg)
    end
end

-- Addon constants
local ADDON_VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version") or "Development"
local API_VERSION = GetBuildInfo()

-- Module system
THH.modules = {}
THH.activeModules = {}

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
function THH:Initialize()
    -- Create event frame
    self.frame = CreateFrame("Frame", "TamukosTwwHelperEventFrame")
    self.frame:SetScript("OnEvent", function(frame, event, ...)
        self:OnEvent(event, ...)
    end)
    
    -- Create context menu frame
    self.ContextMenu = CreateFrame("Frame", "TamukosTwwHelperContextMenu", UIParent, "UIDropDownMenuTemplate")
    
    self:Print("Tamuko's TWW Helper v" .. ADDON_VERSION .. " loaded for WoW " .. API_VERSION, true)
end

function THH:OnEvent(event, ...)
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

function THH:OnAddonLoaded()
    self:UnregisterEvent("ADDON_LOADED")
    
    -- Initialize saved variables (must happen after ADDON_LOADED)
    _G[SAVED_VARS_NAME] = _G[SAVED_VARS_NAME] or {}
    local savedVars = _G[SAVED_VARS_NAME]
    
    -- Deep merge default settings with saved variables
    DeepMerge(savedVars, THH.Defaults)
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

function THH:OnPlayerEnteringWorld()
    -- Update all active modules
    for name, module in pairs(self.activeModules) do
        if type(module.Update) == "function" then
            module:Update()
        end
    end
end

function THH:OnQuestComplete(event, questID)
    -- Notify modules about quest completion
    for name, module in pairs(self.activeModules) do
        if type(module.OnQuestComplete) == "function" then
            module:OnQuestComplete(event, questID)
        end
    end
end

function THH:OnQuestLogUpdate()
    -- Notify modules about quest log updates
    for name, module in pairs(self.activeModules) do
        if type(module.OnQuestUpdate) == "function" then
            module:OnQuestUpdate()
        end
    end
end

-- Timer update function
function THH:UpdateTimers()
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
function THH:CreateMainFrame()
    if self.mainFrame then return end
    
    local frame = CreateFrame("Frame", "TamukosTwwHelperFrame", UIParent, "BackdropTemplate")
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
        _G[SAVED_VARS_NAME].ui = self.db.ui
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            local menu = {
                {
                    text = frame:IsShown() and "Hide Frame" or "Show Frame",
                    notCheckable = true,
                    func = function()
                        if THH.SetMainFrameVisibility then
                            THH:SetMainFrameVisibility(not frame:IsShown())
                        end
                    end
                },
                {
                    text = "Cancel",
                    notCheckable = true,
                }
            }
            
            -- Initialize dropdown menu
            local dropdown = CreateFrame("Frame", "TamukosTwwHelperDropdown", UIParent, "UIDropDownMenuTemplate")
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
    titleFrame:SetBackdropBorderColor(THH.Config:GetColor("border", "title")) -- Black border
    
    -- Title with WeakAura-style font and bigger top margin
    local title = self:CreateStyledText(titleFrame, "TWW Helper", 18, "TOPLEFT", titleFrame, "TOPLEFT", 5, -8)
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

function THH:SetMainFrameVisibility(show)
    if not self.mainFrame then return end
    if show then
        self.mainFrame:Show()
        self.db.ui.mainFrame.shown = true
    else
        self.mainFrame:Hide()
        self.db.ui.mainFrame.shown = false
    end
    _G[SAVED_VARS_NAME].ui = self.db.ui
end

-- Utility function for styled text
function THH:CreateStyledText(parent, text, fontSize, ...)
    local fontName, defaultSize = THH.Config:GetFont("normal")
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
function THH:RegisterModule(name, moduleTable)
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

function THH:InitializeModules()
    -- Initialize modules in the order they were registered
    for _, name in ipairs(self.moduleOrder) do
        local module = self.modules[name]
        if module and self.db.modules[name] and self.db.modules[name].enabled then
            self:EnableModule(name)
        end
    end
end

function THH:EnableModule(name)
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

function THH:DisableModule(name)
    local module = self.activeModules[name]
    if not module then return end
    
    if type(module.Disable) == "function" then
        module:Disable()
    end
    self.activeModules[name] = nil
    self:Print("Disabled module: " .. name)
end

-- Bar management for modules
function THH:CalculateNextYOffset()
    -- Calculate the next Y position by summing up heights of all existing bars/headers in order
    local totalOffset = 0
    
    -- Use the ordered list to calculate positions
    for _, id in ipairs(self.barOrder) do
        local item = self.bars[id]
        if item then
            if item.isHeader then
                totalOffset = totalOffset + THH.Config.spacing.modules.headerHeight + THH.Config.spacing.bars.spacing
            else
                -- Bar height + text height extending above + spacing between bars
                local barTotalHeight = THH.Config.spacing.bars.height + THH.Config.spacing.bars.textHeight
                totalOffset = totalOffset + barTotalHeight + THH.Config.spacing.bars.spacing
            end
        end
    end
    
    return -totalOffset
end

function THH:CreateModuleHeader(moduleName, displayName)
    local headerId = "header_" .. moduleName
    
    -- Check if header already exists
    if self.bars[headerId] then
        return self.bars[headerId]
    end
    
    -- Create a frame for the header
    local header = CreateFrame("Frame", nil, self.barContainer)
    header:SetSize(THH.Config.spacing.bars.width, THH.Config.spacing.modules.headerHeight)
    
    -- Position the header
    local yOffset = self:CalculateNextYOffset()
    header:SetPoint("TOPLEFT", self.barContainer, "TOPLEFT", 0, yOffset)
    
    -- Header text
    local fontName, fontSize = THH.Config:GetFont("moduleHeader")
    local fontPath = "Fonts\\FRIZQT__.TTF"
    if LSM then
        fontPath = LSM:Fetch("font", fontName, true) or fontPath
    end
    
    local headerText = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    headerText:SetFont(fontPath, fontSize, "OUTLINE")
    headerText:SetPoint("LEFT", header, "LEFT", 0, 0)
    headerText:SetText(displayName or moduleName)
    headerText:SetTextColor(THH.Config:GetColor("text", "white"))
    headerText:SetJustifyH("LEFT")
    
    -- Store the header and track order
    self.bars[headerId] = {
        frame = header,
        isHeader = true
    }
    table.insert(self.barOrder, headerId)
    
    return header
end

function THH:CreateProgressBar(id, name, color, sortOrder)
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
    
    local fontName, fontSize = THH.Config:GetFont("normal")
    local bgR, bgG, bgB, bgA = THH.Config:GetColor("background", "bar")
    
    local bar = ProgressBar:Create(
        self.barContainer,
        THH.Config.spacing.bars.width,
        THH.Config.spacing.bars.height,
        color or THH.Config:GetColorTable("progress", "default"),
        {r = bgR, g = bgG, b = bgB, a = bgA},  -- Unfilled color from config
        nil, nil,
        {
            texture = "Blizzard",  -- Use a commonly available texture
            borderSize = 1,
            borderColor = THH.Config:GetColorTable("border", "frame"),  -- Black border from theme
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

function THH:RemoveProgressBar(id)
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

function THH:RepositionAllBars()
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
        --       Could be stored in SavedVariables as THH.db.ui.moduleOrder override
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
                yOffset = yOffset + THH.Config.spacing.modules.headerHeight + THH.Config.spacing.bars.spacing
            else
                -- Reposition bar
                item:SetPosition("TOPLEFT", self.barContainer, "TOPLEFT", 0, -yOffset)
                local barTotalHeight = THH.Config.spacing.bars.height + THH.Config.spacing.bars.textHeight
                yOffset = yOffset + barTotalHeight + THH.Config.spacing.bars.spacing
            end
        end
    end
end

-- Commands (read from data.lua for easy configuration)
if THH.Data and THH.Data.SlashCommands and THH.Data.SlashCommands.main then
    for i, cmd in ipairs(THH.Data.SlashCommands.main) do
        _G["SLASH_TAMUKOWWH" .. i] = cmd
    end
else
    -- Fallback if data.lua not loaded
    SLASH_TAMUKOWWH1 = "/twwh"
    SLASH_TAMUKOWWH2 = "/tamukoshelper"
end
SlashCmdList["TAMUKOWWH"] = function(msg)
    local cmd = string.lower(msg or "")
    
    if cmd == "toggle" then
        if THH.SetMainFrameVisibility then
            THH:SetMainFrameVisibility(not THH.mainFrame:IsShown())
        end
    elseif cmd == "reset" then
        THH.mainFrame:ClearAllPoints()
        THH.mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        THH.db.ui.mainFrame.point = "CENTER"
        THH.db.ui.mainFrame.x = 0
        THH.db.ui.mainFrame.y = 0
        _G[SAVED_VARS_NAME].ui = THH.db.ui
        THH:Print("Frame position reset to center")
    elseif cmd == "debug" then
        THH:Print("=== DEBUG INFO ===")
        local activeCount = 0
        for _ in pairs(THH.activeModules) do activeCount = activeCount + 1 end
        THH:Print("Active modules: " .. activeCount)
        THH:Print("Activities enabled: " .. (THH.db.modules.activities.enabled and "Yes" or "No"))
        THH:Print("Server time: " .. GetServerTime())
        THH:Print("Active bars: " .. THH.barCount)
        for name, module in pairs(THH.activeModules) do
            THH:Print("  - " .. name .. " module loaded")
        end
    elseif cmd == "test" then
        THH:Print("Testing timer calculations...")
        -- Force update the activities module
        if THH.activeModules.activities then
            THH.activeModules.activities:Update()
            THH:Print("Activities module updated")
        else
            THH:Print("Activities module not found!")
        end
    elseif cmd == "delves" then
        THH:Print("=== DELVES DEBUG ===")
        if THH.activeModules.delves then
            THH.activeModules.delves:DebugDelves()
            THH:Print(THH.activeModules.delves:GetStatus())
        else
            THH:Print("Delves module not loaded!")
        end
    elseif cmd == "keys" or cmd == "mythicplus" or cmd == "mplus" then
        THH:Print("=== MYTHIC+ KEYSTONE DEBUG ===")
        if THH.activeModules.mythicPlus then
            THH:Print(THH.activeModules.mythicPlus:GetStatus())
        else
            THH:Print("Mythic+ module not loaded!")
        end
    elseif cmd == "waypoint" and THH.activeModules.delves then
        THH.activeModules.delves:ClearWaypoints()
    elseif cmd == "config" then
        if THH.ConfigUI and THH.ConfigUI.OpenSettings then
            THH.ConfigUI:OpenSettings()
        else
            THH:Print("Config UI not loaded!")
        end
    else
        THH:Print("Commands:", true)
        THH:Print("  /twwh toggle - Hide/show frame", true)
        THH:Print("  /twwh reset - Reset position", true)
        THH:Print("  /twwh debug - Show debug info", true)
        THH:Print("  /twwh test - Test timer update", true)
        THH:Print("  /twwh delves - Debug delve status", true)
        THH:Print("  /twwh keys - Check Mythic+ keystone library status", true)
        THH:Print("  /twwh waypoint - Clear waypoint", true)
        THH:Print("  /twwh config - Open config panel", true)
    end
end

-- Create update frame for timers and repositioning
local updateFrame = CreateFrame("Frame")
updateFrame:SetScript("OnUpdate", function()
    THH:UpdateTimers()
    
    -- Check if repositioning is needed and do it once per frame
    if THH.needsReposition then
        THH:RepositionAllBars()
        THH.needsReposition = false
    end
end)

-- Initialize addon when loaded
THH:Initialize()
THH:RegisterEvent("ADDON_LOADED")