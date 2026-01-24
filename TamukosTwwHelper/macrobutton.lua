local addonName, THH = ...

--[[
===============================================================================
MACRO BUTTON - VISIBILITY TOGGLE
===============================================================================
Creates a draggable button that toggles TWW Helper frame visibility.
Can be dragged to action bars or kept on screen as a quick-access toggle.

Usage:
- Click the button or drag it to an action bar
- Left-click to toggle visibility
- Shift+Right-click to move it (or use the move slider in settings)

===============================================================================
--]]

THH.MacroButton = {}

function THH.MacroButton:Create()
    if self.button then
        return self.button
    end
    
    -- Create the main button frame
    local button = CreateFrame("Button", "TamukosTwwHelperMacroButton", UIParent, "ActionButtonTemplate")
    button:SetSize(36, 36)
    button:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -150, -10)
    button:SetMovable(true)
    button:EnableMouse(true)
    button:RegisterForDrag("LeftButton", "RightButton")
    
    -- Set up the button icon
    local icon = button:CreateTexture(nil, "BACKGROUND")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\Icons\\inv_misc_notepad_01")
    button.icon = icon
    
    -- Add a border/highlight
    button:SetNormalTexture("Interface\\Buttons\\UI-Slot-Background")
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    
    -- Make it look like an action button
    button:GetNormalTexture():SetVertexColor(1, 1, 1, 0.5)
    button:GetHighlightTexture():SetBlendMode("ADD")
    
    -- Add a count/timer display (for future features)
    button:SetAttribute("macrotext1", "/twwh toggle")
    button:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            if IsShiftKeyDown() then
                THH.MacroButton:ToggleMove()
            else
                THH:Print("Toggling frame visibility")
                if THH.mainFrame:IsShown() then
                    THH.mainFrame:Hide()
                    THH.db.ui.mainFrame.shown = false
                else
                    THH.mainFrame:Show()
                    THH.db.ui.mainFrame.shown = true
                end
                _G["TamukosTwwHelper"].ui = THH.db.ui
            end
        end
    end)
    
    -- Drag handlers for moving
    button:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() then
            self:StartMoving()
        end
    end)
    
    button:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- Save button position
        local point, _, relativePoint, x, y = self:GetPoint()
        THH.db.ui.macroButton = THH.db.ui.macroButton or {}
        THH.db.ui.macroButton.point = point
        THH.db.ui.macroButton.x = x
        THH.db.ui.macroButton.y = y
        _G["TamukosTwwHelper"].ui = THH.db.ui
    end)
    
    -- Tooltip
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("TWW Helper Toggle", 1, 1, 1)
        GameTooltip:AddLine("Left-click: Toggle frame", 0.9, 0.9, 0.9)
        GameTooltip:AddLine("Shift+Right-click or drag: Move button", 0.9, 0.9, 0.9)
        GameTooltip:Show()
    end)
    
    button:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    
    -- Restore saved position
    if THH.db.ui.macroButton then
        local cfg = THH.db.ui.macroButton
        button:ClearAllPoints()
        button:SetPoint(cfg.point or "TOPRIGHT", UIParent, cfg.point or "TOPRIGHT", cfg.x or -150, cfg.y or -10)
    end
    
    self.button = button
    return button
end

function THH.MacroButton:ToggleMove()
    if self.button then
        if self.button:IsMovable() then
            self.button:SetMovable(false)
            THH:Print("Button locked")
        else
            self.button:SetMovable(true)
            THH:Print("Button unlocked for moving (drag with mouse)")
        end
    end
end

function THH.MacroButton:Show()
    if self.button then
        self.button:Show()
    end
end

function THH.MacroButton:Hide()
    if self.button then
        self.button:Hide()
    end
end

-- Create button on addon load
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, loadedAddon)
    if loadedAddon == addonName then
        -- Small delay to ensure main frame exists
        C_Timer.After(0.5, function()
            if THH and THH.db and THH.db.ui and THH.db.ui.macroButton then
                -- Only create if enabled (defaults to true)
                if THH.db.ui.macroButton.enabled ~= false then
                    THH.MacroButton:Create()
                    THH.MacroButton:Show()
                end
            end
        end)
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
