local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
BOUNTIFUL DELVES MODULE
===============================================================================
Tracks bountiful delves across the Midnight zones with waypoint support.

Delves are read from the game for every zone in TMH.Data.DelveZones
(C_AreaPoiInfo.GetDelvesForMap), the same source the world map uses, so names,
positions and new delves never need to be maintained by hand.

Features:
- Detects bountiful delves (POI atlas "delves-bountiful")
- Zone-based filtering and color coding
- Optional coordinates and automatic waypoints
- Standard Blizzard waypoint integration (Ctrl + Left Click)

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local BountifulDelvesModule = {}

local DELVE_ZONES = TMH.Data.DelveZones or {}
local BOUNTIFUL_ATLAS = "delves-bountiful"
local UPDATE_INTERVAL = 5

function BountifulDelvesModule:Initialize()
    self.activeDelves = {}
    self.headerCreated = false
    self.autoWaypointSet = {}   -- [poiID] = true once an automatic waypoint was placed
end

function BountifulDelvesModule:Enable()
    if not self.headerCreated then
        TMH:CreateModuleHeader("delves", "Bountiful Delves")
        self.headerCreated = true
    end

    TMH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)
    TMH:RegisterEvent("PLAYER_ENTERING_WORLD", function() self:Update() end)
    TMH:RegisterEvent("AREA_POIS_UPDATED", function() self:Update() end)

    self:Update()
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, UPDATE_INTERVAL)
end

function BountifulDelvesModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end

    for poiID in pairs(self.activeDelves) do
        TMH:RemoveProgressBar("delve_" .. poiID)
    end
    self.activeDelves = {}

    if self.headerCreated then
        TMH:RemoveProgressBar("header_delves")
        self.headerCreated = false
    end
end

-- Every delve in the tracked zones: {poiID, zone, info, isBountiful}
-- A delve can show up on more than one map; the first zone in data.lua wins,
-- except that the player's current zone is always preferred.
function BountifulDelvesModule:ScanDelves(currentMap)
    local delves = {}
    for _, zone in ipairs(DELVE_ZONES) do
        for _, poiID in ipairs(C_AreaPoiInfo.GetDelvesForMap(zone.zoneID) or {}) do
            local info = C_AreaPoiInfo.GetAreaPOIInfo(zone.zoneID, poiID)
            if info then
                local existing = delves[poiID]
                if not existing or (zone.zoneID == currentMap and existing.zone.zoneID ~= currentMap) then
                    delves[poiID] = {
                        poiID = poiID,
                        zone = zone,
                        info = info,
                        isBountiful = info.atlasName == BOUNTIFUL_ATLAS,
                    }
                end
            end
        end
    end
    return delves
end

function BountifulDelvesModule:Update()
    local config = TMH.db.modules.delves
    if not config.enabled then
        return
    end

    local currentMap = C_Map.GetBestMapForUnit("player")
    local bountifulDelves = {}

    for poiID, delve in pairs(self:ScanDelves(currentMap)) do
        if delve.isBountiful then
            delve.isInCurrentZone = (currentMap == delve.zone.zoneID)
            if delve.isInCurrentZone or not config.currentZoneOnly then
                bountifulDelves[poiID] = delve
            end
        end
    end

    self:UpdateDisplay(bountifulDelves, config)

    if config.autoWaypoints then
        self:AutoWaypoint(bountifulDelves)
    end
end

function BountifulDelvesModule:UpdateDisplay(bountifulDelves, config)
    -- Remove delves that are no longer bountiful (or filtered out)
    for poiID in pairs(self.activeDelves) do
        if not bountifulDelves[poiID] then
            TMH:RemoveProgressBar("delve_" .. poiID)
            self.activeDelves[poiID] = nil
        end
    end

    for poiID, delve in pairs(bountifulDelves) do
        local name = delve.info.name or ("Delve " .. poiID)
        local color = delve.isInCurrentZone and
                      TMH.Config:GetColorTable("modules", "current_zone") or
                      TMH.Config:GetColorTable("modules", "other_zone")

        local bar = self.activeDelves[poiID]
        if not bar then
            bar = TMH:CreateProgressBar("delve_" .. poiID, name, color)
            self.activeDelves[poiID] = bar
            bar.frame:EnableMouse(true)
        end

        local statusText = delve.isInCurrentZone and "Current Zone" or delve.zone.abbr
        local x, y = self:GetCoordinates(delve)
        if config.showCoordinates and x then
            statusText = string.format("%s %.0f, %.0f", statusText, x, y)
        end

        -- Progress is always 100% for bountiful delves (just an indicator)
        bar:UpdateProgress(100, name, statusText, color)

        bar.frame:SetScript("OnEnter", function(frame)
            GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
            GameTooltip:SetText(name, 1, 1, 1)
            if x then
                GameTooltip:AddLine(string.format("%s (%.1f, %.1f)", delve.zone.name, x, y), nil, nil, nil, true)
            else
                GameTooltip:AddLine(delve.zone.name, nil, nil, nil, true)
            end
            if delve.info.description and delve.info.description ~= "" then
                GameTooltip:AddLine(delve.info.description, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:AddLine(" ", 1, 1, 1)
            GameTooltip:AddLine("Ctrl + Left Click to set waypoint", 0.5, 0.5, 0.5)
            GameTooltip:Show()
        end)
        bar.frame:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        bar.frame:SetScript("OnMouseUp", function(_, button)
            if button == "LeftButton" and IsControlKeyDown() then
                BountifulDelvesModule:SetWaypoint(delve)
            end
        end)
    end
end

-- Map coordinates in percent (0-100), or nil when the POI has no position
function BountifulDelvesModule:GetCoordinates(delve)
    local pos = delve.info.position
    if not pos then return nil end
    local x, y = pos:GetXY()
    return x * 100, y * 100
end

-- Place one waypoint per newly found bountiful delve in the player's zone,
-- without replacing a waypoint the player set themselves
function BountifulDelvesModule:AutoWaypoint(bountifulDelves)
    if C_Map.HasUserWaypoint() then return end
    for poiID, delve in pairs(bountifulDelves) do
        if delve.isInCurrentZone and not self.autoWaypointSet[poiID] then
            self.autoWaypointSet[poiID] = true
            self:SetWaypoint(delve)
            return
        end
    end
end

function BountifulDelvesModule:SetWaypoint(delve)
    local pos = delve.info.position
    local mapID = delve.zone.zoneID
    if not pos or not C_Map.CanSetUserWaypointOnMap(mapID) then
        TMH:Print("Can't set a waypoint for this delve", true)
        return
    end

    C_Map.SetUserWaypoint(UiMapPoint.CreateFromVector2D(mapID, pos))
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    local x, y = pos:GetXY()
    TMH:Print(string.format("Waypoint set for %s at %.1f, %.1f", delve.info.name or "delve", x * 100, y * 100), true)
end

function BountifulDelvesModule:ClearWaypoints()
    C_Map.ClearUserWaypoint()
    TMH:Print("Waypoint cleared", true)
end

function BountifulDelvesModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeDelves) do
        count = count + 1
    end
    return string.format("Tracking %d bountiful delve(s)", count)
end

-- Debug function to list all delves and their status
function BountifulDelvesModule:DebugDelves()
    local currentMap = C_Map.GetBestMapForUnit("player")
    local count = 0
    for poiID, delve in pairs(self:ScanDelves(currentMap)) do
        count = count + 1
        local status = delve.isBountiful and "BOUNTIFUL" or ("Normal (" .. (delve.info.atlasName or "no atlas") .. ")")
        TMH:Print(string.format("%s - %s (POI %d): %s", delve.zone.abbr, delve.info.name or "?", poiID, status), true)
    end
    if count == 0 then
        TMH:Print("No delves found in the tracked zones", true)
    end
end

-- Register the module with the main addon
TMH:RegisterModule("delves", BountifulDelvesModule)

local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for BountifulDelvesModule")
        return
    end

    TMH.ConfigUI:RegisterModuleCheckbox("delves", "Bountiful Delves", "Track bountiful delves across all Midnight zones", true)

    TMH.ConfigUI:RegisterModuleConfig("delves", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Bountiful Delves")
        TMH.ConfigUI.subcategories.delves = category

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))

        -- Show coordinates
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.showCoordinates",
                Settings.VarType.Boolean, "Show Coordinates", true,
                function() return TMH.db.modules.delves.showCoordinates end,
                function(value)
                    TMH.db.modules.delves.showCoordinates = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display coordinates on delve bars")
        end

        -- Current zone only
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.currentZoneOnly",
                Settings.VarType.Boolean, "Current Zone Only", false,
                function() return TMH.db.modules.delves.currentZoneOnly end,
                function(value)
                    TMH.db.modules.delves.currentZoneOnly = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Only show delves in your current zone")
        end

        -- Auto waypoints
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.autoWaypoints",
                Settings.VarType.Boolean, "Auto Waypoints", false,
                function() return TMH.db.modules.delves.autoWaypoints end,
                function(value)
                    TMH.db.modules.delves.autoWaypoints = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Set a waypoint to a bountiful delve in your current zone (never replaces your own waypoint)")
        end
    end)
end

-- Wait for ADDON_LOADED to ensure ConfigUI is available
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, loadedAddon)
    if loadedAddon == "TamukosMidnightHelper" then
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)
