local _, L = ...;
local LSM = LibStub("LibSharedMedia-3.0")

THP = {};


local function CreateStyledText(parent, text, fontSize)
    local fontPath = LSM:Fetch("font", "Expressway") -- Use an LSM font
    local textFrame = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    textFrame:SetFont(fontPath, fontSize, "OUTLINE")
    textFrame:SetText(text)
    return textFrame
end

local mainFrame = CreateFrame("Frame", "TamukoHelper", UIParent)
mainFrame:SetSize(200, 200)
mainFrame:SetPoint("CENTER")
mainFrame:SetMovable(true)
mainFrame:EnableMouse(true)
mainFrame:RegisterForDrag("LeftButton")
mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
mainFrame:SetScript("OnDragStop", mainFrame.StopMovingOrSizing)

local titleText = CreateStyledText(mainFrame, "Tamuko's Helper", 18)
titleText:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 0, 0)


local border = mainFrame:CreateTexture(nil, "BORDER")
border:SetPoint("TOPLEFT", -5, 5)
border:SetPoint("BOTTOMRIGHT", 5, -5)
border:SetColorTexture(1, 1, 1, 0.2) -- Semi-transparent white border

-- Create a progress bar with an icon
local myProgressBar = ProgressBar:Create(
    mainFrame, 200, 8,
    { r = 0, g = 1, b = 0, a = 1 }, -- Filled color (green)
    { r = 0.33, g = 0.33, b = 0.33, a = 1 }, -- Unfilled color (black)
    nil,
    nil
)

-- Position and update the progress bar
myProgressBar:SetPosition("TOPLEFT", titleText, "BOTTOMLEFT", 0, -4)
myProgressBar:UpdateProgress(70, "My Time", "55m")
myProgressBar:SetShown(true)