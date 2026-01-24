local addonName, THH = ...

THH.AutoVisibility = THH.AutoVisibility or {}

-- Check if the current zone is in the tracked zones based on data.lua configuration
local function IsInTrackedZone()
    if not THH.Data or not THH.Data.AutoVisibilityZones then return false end
    
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return false end
    
    -- First check: Is current map ID directly in our tracked zone list?
    if THH.Data.AutoVisibilityZones.zoneIDs then
        for _, zoneID in ipairs(THH.Data.AutoVisibilityZones.zoneIDs) do
            if mapID == zoneID then
                return true
            end
        end
    end
    
    -- Second check: Walk up the parent chain to find root continent
    local info = C_Map.GetMapInfo(mapID)
    while info do
        -- Check if this map ID is a tracked continent
        if THH.Data.AutoVisibilityZones.continentIDs then
            for _, continentID in ipairs(THH.Data.AutoVisibilityZones.continentIDs) do
                if info.mapID == continentID then
                    return true
                end
            end
        end
        
        -- Check zone name against our list
        if info.name and THH.Data.AutoVisibilityZones.zoneNames and THH.Data.AutoVisibilityZones.zoneNames[info.name] then
            return true
        end
        
        -- Move up the hierarchy
        if info.parentMapID and info.parentMapID ~= 0 then
            info = C_Map.GetMapInfo(info.parentMapID)
        else
            break
        end
    end
    
    return false
end

function THH.AutoVisibility:Initialize()
    if self.frame then return end
    self.frame = CreateFrame("Frame")
    self.frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    self.frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    self.frame:RegisterEvent("ZONE_CHANGED")
    self.frame:RegisterEvent("ZONE_CHANGED_INDOORS")
    self.frame:RegisterEvent("PLAYER_UPDATE_RESTING")
    self.frame:SetScript("OnEvent", function()
        self:Evaluate()
    end)
    
    self:Evaluate()
end

function THH.AutoVisibility:Evaluate()
    local cfg = THH.db and THH.db.ui and THH.db.ui.autoVisibility
    if not cfg or not cfg.enabled then return end

    -- Start with show = true, then hide if we don't meet enabled conditions
    local shouldShow = true

    -- If "show in Khaz Algar" is enabled, hide when NOT in a tracked zone
    -- UNLESS "show outside tracked zones" is also enabled
    if cfg.showInKhazAlgar and not cfg.showOutsideTrackedZones then
        if not IsInTrackedZone() then
            shouldShow = false
        end
    end

    -- If "show in instances" is enabled, hide when NOT in an instance
    if cfg.showInInstances then
        local inInstance, instanceType = IsInInstance()
        if not inInstance or (instanceType ~= "party" and instanceType ~= "raid" and instanceType ~= "scenario") then
            shouldShow = false
        end
    end

    -- If "show when resting" is enabled, hide when NOT resting
    if cfg.showWhenResting then
        if not IsResting() then
            shouldShow = false
        end
    end

    if THH.SetMainFrameVisibility then
        THH:SetMainFrameVisibility(shouldShow)
    end
end

function THH.AutoVisibility:RegisterConfig(category, layout)
    if not category or not layout then return end
    
    -- Auto Visibility Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Auto Visibility"))
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.autoVisibility.enabled",
            Settings.VarType.Boolean, "Enable Auto Visibility", false,
            function() return THH.db.ui.autoVisibility.enabled end,
            function(value)
                THH.db.ui.autoVisibility.enabled = value
                _G["TamukosTwwHelper"].ui.autoVisibility = THH.db.ui.autoVisibility
                if THH.AutoVisibility and THH.AutoVisibility.Evaluate then THH.AutoVisibility:Evaluate() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Automatically show/hide based on context")
    end
    do
        local zoneName = (THH.Data and THH.Data.AutoVisibilityZones and THH.Data.AutoVisibilityZones.displayName) or "Tracked Zones"
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.autoVisibility.showInKhazAlgar",
            Settings.VarType.Boolean, "Show in " .. zoneName, false,
            function() return THH.db.ui.autoVisibility.showInKhazAlgar end,
            function(value)
                THH.db.ui.autoVisibility.showInKhazAlgar = value
                _G["TamukosTwwHelper"].ui.autoVisibility = THH.db.ui.autoVisibility
                if THH.AutoVisibility and THH.AutoVisibility.Evaluate then THH.AutoVisibility:Evaluate() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show the helper while in " .. zoneName)
    end
    do
        local zoneName = (THH.Data and THH.Data.AutoVisibilityZones and THH.Data.AutoVisibilityZones.displayName) or "Tracked Zones"
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.autoVisibility.showOutsideTrackedZones",
            Settings.VarType.Boolean, "Show Outside " .. zoneName, false,
            function() return THH.db.ui.autoVisibility.showOutsideTrackedZones end,
            function(value)
                THH.db.ui.autoVisibility.showOutsideTrackedZones = value
                _G["TamukosTwwHelper"].ui.autoVisibility = THH.db.ui.autoVisibility
                if THH.AutoVisibility and THH.AutoVisibility.Evaluate then THH.AutoVisibility:Evaluate() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Allow showing outside " .. zoneName .. " (bypass zone restriction)")
    end
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.autoVisibility.showInInstances",
            Settings.VarType.Boolean, "Show in Dungeons/Raids/Delves", false,
            function() return THH.db.ui.autoVisibility.showInInstances end,
            function(value)
                THH.db.ui.autoVisibility.showInInstances = value
                _G["TamukosTwwHelper"].ui.autoVisibility = THH.db.ui.autoVisibility
                if THH.AutoVisibility and THH.AutoVisibility.Evaluate then THH.AutoVisibility:Evaluate() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show while in party/raid/scenario instances (delves)")
    end
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.autoVisibility.showWhenResting",
            Settings.VarType.Boolean, "Show While Resting", false,
            function() return THH.db.ui.autoVisibility.showWhenResting end,
            function(value)
                THH.db.ui.autoVisibility.showWhenResting = value
                _G["TamukosTwwHelper"].ui.autoVisibility = THH.db.ui.autoVisibility
                if THH.AutoVisibility and THH.AutoVisibility.Evaluate then THH.AutoVisibility:Evaluate() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show when resting in a city or inn")
    end
end
