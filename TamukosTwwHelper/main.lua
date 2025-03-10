local _, L = ...;
local LSM = LibStub("LibSharedMedia-3.0")

THP = {};


local function CreateStyledText(parent, text, fontSize)
    local fontPath = LSM:Fetch("font", "Expressway") -- Use an LSM font
    local textFrame = parent:CreateFontString(nil, "OVERLAY")
    textFrame:SetFont(fontPath, fontSize, "OUTLINE")
    textFrame:SetText(text)
    return textFrame
end

local mainFrame = CreateFrame("Frame", "TamukoHelper", UIParent)
mainFrame:SetSize(300, 200)
mainFrame:SetPoint("CENTER")
mainFrame:SetMovable(true)
mainFrame:EnableMouse(true)
mainFrame:RegisterForDrag("LeftButton")
mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
mainFrame:SetScript("OnDragStop", mainFrame.StopMovingOrSizing)

local titleText = CreateStyledText(mainFrame, "Tamukos TWW Helper", 18)
titleText:SetPoint("TOP", 0, -15)
titleText:SetText("Tamukos TWW Tracker")

-- Create a progress bar with an icon
local myProgressBar = ProgressBar:Create(
    mainFrame, 200, 10,
    { r = 0, g = 1, b = 0, a = 1 }, -- Filled color (green)
    { r = 0.33, g = 0.33, b = 0.33, a = 1 }, -- Unfilled color (black)
    nil,
    nil
)

-- Position and update the progress bar
myProgressBar:SetPosition("TOP", titleText, "BOTTOM", 0, -4)
myProgressBar:UpdateProgress(70, "My Time", "55m")
myProgressBar:SetShown(true)