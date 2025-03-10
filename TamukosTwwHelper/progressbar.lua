local LSM = LibStub("LibSharedMedia-3.0")

-- ProgressBar "class"
ProgressBar = {}

-- Constructor
function ProgressBar:Create(parent, width, height, filledColor, unfilledColor, iconPath, iconSize)
    local self = setmetatable({}, { __index = ProgressBar })

    -- Create the StatusBar frame
    self.frame = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")
    self.frame:SetSize(width, height)

    -- Set the status bar texture (using LibSharedMedia)
    local texture = LSM:Fetch("statusbar", "UI-CastingBar-Spark") -- Default texture
    self.frame:SetStatusBarTexture(texture)
    self.frame:SetStatusBarColor(filledColor.r, filledColor.g, filledColor.b, filledColor.a)
    self.frame:SetMinMaxValues(0, 100)

    -- Background (unfilled part)
    self.background = self.frame:CreateTexture(nil, "BACKGROUND")
    self.background:SetAllPoints()
    self.background:SetTexture(texture) -- Same texture as the status bar
    self.background:SetVertexColor(unfilledColor.r, unfilledColor.g, unfilledColor.b, unfilledColor.a)
    
    -- Left-aligned text
    self.leftText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.leftText:SetFont(LSM:Fetch("font", "Expressway"), 11, "OUTLINE")
    self.leftText:SetPoint("BOTTOMLEFT", self.frame, "LEFT", 2, -3)

    -- Right-aligned text
    self.rightText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.rightText:SetFont(LSM:Fetch("font", "Expressway"), 11, "OUTLINE")
    self.rightText:SetPoint("BOTTOMRIGHT", self.frame, "RIGHT", -1, -3)

    self.frame:SetBackdrop({
        bgFile = nil,
        edgeFile =  LSM:Fetch("border", "Square Full White"), -- Border texture
        edgeSize = 2, -- Border thickness
    })
    self.frame:SetBackdropBorderColor(1,1,1,0)


    -- Create the border using LibSharedMedia
    local borderSize = 2 -- Thickness of the border
    local border = CreateFrame("Frame", nil, self.frame, "BackdropTemplate")
    border:SetPoint("TOPLEFT", self.frame, "TOPLEFT", -borderSize, borderSize)
    border:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", borderSize, -borderSize)
    border:SetBackdrop({
        bgFile = nil,
        edgeFile = LSM:Fetch("border", "Square Full White"), -- Fetch the square white border texture
        edgeSize = borderSize,
    })
    border:SetBackdropBorderColor(1, 1, 1, 1) -- White border
    

    -- Icon (if provided)
    if iconPath then
        self.icon = self.frame:CreateTexture(nil, "OVERLAY")
        self.icon:SetTexture(iconPath)
        self.icon:SetSize(iconSize, iconSize)
        self.icon:SetPoint("RIGHT", self.text, "LEFT", -5, 0) -- Position icon to the left of the text
    end
    return self
end

-- Method to update the progress bar
function ProgressBar:UpdateProgress(progress, leftText, rightText)
    progress = math.max(0, math.min(100, progress)) -- Clamp progress between 0 and 100
    self.frame:SetValue(progress) -- Update the status bar
    if leftText then
        self.leftText:SetText(leftText)
    end
    if rightText then
        self.rightText:SetText(rightText)
    end
end

-- Method to set the position of the progress bar
function ProgressBar:SetPosition(point, relativeTo, relativePoint, x, y)
    self.frame:SetPoint(point, relativeTo, relativePoint, x, y)
end

-- Method to show/hide the progress bar
function ProgressBar:SetShown(show)
    self.frame:SetShown(show)
end