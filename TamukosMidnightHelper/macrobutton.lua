local addonName, TMH = ...

--[[
===============================================================================
MACRO BUTTON - VISIBILITY TOGGLE
===============================================================================
Creates a small on-screen button that toggles the Midnight Helper frame.

Usage:
- Left-click to toggle visibility
- Shift + drag to move it (the position is saved)
- For an action bar button, make a macro with: /tmh toggle

===============================================================================
--]]

TMH.MacroButton = {}

function TMH.MacroButton:Create()
    if self.button then
        return self.button
    end

    -- Plain button; ActionButtonTemplate brings action bar behaviour this button doesn't use
    local button = CreateFrame("Button", "TamukosMidnightHelperMacroButton", UIParent)
    button:SetSize(36, 36)
    button:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -150, -10)
    button:SetMovable(true)
    button:SetClampedToScreen(true)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp")
    button:RegisterForDrag("LeftButton", "RightButton")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\Icons\\inv_misc_notepad_01")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.icon = icon

    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")

    button:SetScript("OnClick", function()
        if TMH.mainFrame then
            TMH:SetMainFrameVisibility(not TMH.mainFrame:IsShown())
        end
    end)

    -- Shift + drag to move
    button:SetScript("OnDragStart", function(self)
        if IsShiftKeyDown() and self:IsMovable() then
            self:StartMoving()
        end
    end)

    button:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        TMH.db.ui.macroButton = TMH.db.ui.macroButton or {}
        TMH.db.ui.macroButton.point = point
        TMH.db.ui.macroButton.x = x
        TMH.db.ui.macroButton.y = y
    end)

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Midnight Helper Toggle", 1, 1, 1)
        GameTooltip:AddLine("Left-click: Toggle frame", 0.9, 0.9, 0.9)
        GameTooltip:AddLine("Shift + drag: Move button", 0.9, 0.9, 0.9)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function()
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

-- Lock or unlock moving the button
function TMH.MacroButton:ToggleMove()
    if self.button then
        if self.button:IsMovable() then
            self.button:SetMovable(false)
            TMH:Print("Button locked", true)
        else
            self.button:SetMovable(true)
            TMH:Print("Button unlocked (Shift + drag to move)", true)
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
        if TMH.db and TMH.db.ui and TMH.db.ui.macroButton and TMH.db.ui.macroButton.enabled then
            TMH.MacroButton:Create()
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
