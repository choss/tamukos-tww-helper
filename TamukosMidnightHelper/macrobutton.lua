local addonName, TMH = ...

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

TMH.MacroButton = {}

function TMH.MacroButton:Create()
    if self.button then
        return self.button
    end
    
    -- Create the main button frame
    local button = CreateFrame("Button", "TamukosMidnightHelperMacroButton", UIParent, "ActionButtonTemplate")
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
    button:SetAttribute("macrotext1", "/tmh toggle")
    button:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            if IsShiftKeyDown() then
                TMH.MacroButton:ToggleMove()
            else
                TMH:Print("Toggling frame visibility")
                if TMH.mainFrame:IsShown() then
                    TMH.mainFrame:Hide()
                    TMH.db.ui.mainFrame.shown = false
                else
                    TMH.mainFrame:Show()
                    TMH.db.ui.mainFrame.shown = true
                end
                TMH.db.ui = TMH.db.ui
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
        TMH.db.ui.macroButton = TMH.db.ui.macroButton or {}
        TMH.db.ui.macroButton.point = point
        TMH.db.ui.macroButton.x = x
        TMH.db.ui.macroButton.y = y
        TMH.db.ui = TMH.db.ui
    end)
    
    -- Tooltip
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Midnight Helper Toggle", 1, 1, 1)
        GameTooltip:AddLine("Left-click: Toggle frame", 0.9, 0.9, 0.9)
        GameTooltip:AddLine("Shift+Right-click or drag: Move button", 0.9, 0.9, 0.9)
        GameTooltip:Show()
    end)
    
    button:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    
    -- Restore saved position
    if TMH.db.ui.macroButton then
        local cfg = TMH.db.ui.macroButton
        button:ClearAllPoints()
        button:SetPoint(cfg.point or "TOPRIGHT", UIParent, cfg.point or "TOPRIGHT", cfg.x or -150, cfg.y or -10)
    end
    
    self.button = button
    return button
end

function TMH.MacroButton:ToggleMove()
    if self.button then
        if self.button:IsMovable() then
            self.button:SetMovable(false)
            TMH:Print("Button locked")
        else
            self.button:SetMovable(true)
            TMH:Print("Button unlocked for moving (drag with mouse)")
        end
    end
end

function TMH.MacroButton:Show()
    if self.button then
        self.button:Show()
    end
end

function TMH.MacroButton:Hide()
    if self.button then
        self.button:Hide()
    end
end

-- Create button on addon load
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, loadedAddon)
    if loadedAddon == addonName then
        -- Auto-create macro button if enabled in settings
        if TMH.db and TMH.db.ui and TMH.db.ui.macroButton and TMH.db.ui.macroButton.enabled then
            TMH.MacroButton:Create()
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
