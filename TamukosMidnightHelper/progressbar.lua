local addonName, TMH = ...
local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

--[[
===============================================================================
PROGRESS BAR COMPONENT
===============================================================================
Enhanced progress bar component supporting multiple bars, custom colors,
text formatting, animations, and timer functionality.

Features:
- Multiple progress bars with unique IDs
- Custom colors and text formatting  
- Tooltip support with custom content
- Glow effects for alerts and notifications
- Transparent backgrounds with dark borders
- Timer-specific progress calculations
- LibSharedMedia integration with fallbacks
- Smooth animations and visual effects

Used by:
- Timer Module: Countdown progress and active states
- Bountiful Delves Module: Indicator-style bars (100%)
- Future modules: Faction progress, vault tracking

Author: Tamuko
Version: 1.0
===============================================================================
--]]

-- ProgressBar "class" (kept in the addon table; a global named ProgressBar
-- would collide with other addons)
local ProgressBar = {}
TMH.ProgressBar = ProgressBar

-- Constructor
function ProgressBar:Create(parent, width, height, filledColor, unfilledColor, iconPath, iconSize, options)
    local self = setmetatable({}, { __index = ProgressBar })

    options = options or {}
    
    -- Create the StatusBar frame (without BackdropTemplate to avoid black background)
    self.frame = CreateFrame("StatusBar", nil, parent)
    self.frame:SetSize(width, height)
    self.width = width
    self.height = height
    
    -- Store references
    self.parent = parent
    
    -- Get default colors from config or fallback
    local defaultFilled = filledColor
    if not defaultFilled or not defaultFilled.r then
        defaultFilled = TMH.Config:GetColorTable("progress", "default")
    end
    
    local defaultUnfilled = unfilledColor
    if not defaultUnfilled or not defaultUnfilled.r then
        defaultUnfilled = TMH.Config:GetColorTable("background", "bar")
    end
    
    self.filledColor = defaultFilled
    self.unfilledColor = defaultUnfilled
    self.originalFilledColor = {r = self.filledColor.r, g = self.filledColor.g, b = self.filledColor.b, a = self.filledColor.a}
    
    -- Border settings
    local borderSize = options.borderSize or 1
    
    -- Set the status bar texture
    local textureName = options.texture or "Blizzard"
    local texture = "Interface\\TargetingFrame\\UI-StatusBar" -- Default texture
    if LSM then
        texture = LSM:Fetch("statusbar", textureName, true) or texture
    end
    
    -- Background (unfilled part) - create a second status bar that is always 100% filled
    -- This shows the "unfilled" portion with the same texture effect
    self.backgroundBar = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")
    self.backgroundBar:SetSize(width, height)
    self.backgroundBar:SetStatusBarTexture(texture)
    self.backgroundBar:SetStatusBarColor(self.unfilledColor.r, self.unfilledColor.g, self.unfilledColor.b, self.unfilledColor.a)
    self.backgroundBar:SetMinMaxValues(0, 100)
    self.backgroundBar:SetValue(100)  -- Always 100% filled with gray
    
    -- Add border to background bar
    if borderSize > 0 then
        local bgBorder = self.backgroundBar:CreateTexture(nil, "BORDER")
        bgBorder:SetPoint("TOPLEFT", -borderSize, borderSize)
        bgBorder:SetPoint("BOTTOMRIGHT", borderSize, -borderSize)
        bgBorder:SetColorTexture(options.borderColor and options.borderColor.r or 0, 
                             options.borderColor and options.borderColor.g or 0, 
                             options.borderColor and options.borderColor.b or 0, 
                             options.borderColor and options.borderColor.a or 0.8)
    end
    
    -- Main progress bar (on top, with transparent background)
    self.frame:SetStatusBarTexture(texture)
    self.frame:SetStatusBarColor(self.filledColor.r, self.filledColor.g, self.filledColor.b, self.filledColor.a)
    self.frame:SetMinMaxValues(0, 100)
    -- Position main frame on top of background bar
    self.frame:SetPoint("TOPLEFT", self.backgroundBar, "TOPLEFT", 0, 0)
    -- Ensure main bar is above the background bar
    self.frame:SetFrameLevel(self.backgroundBar:GetFrameLevel() + 1)
    
    -- Try to find and hide any background textures
    for i = 1, self.frame:GetNumRegions() do
        local region = select(i, self.frame:GetRegions())
        if region and region:GetObjectType() == "Texture" then
            -- Check if this is NOT the status bar texture
            local statusBarTexture = self.frame:GetStatusBarTexture()
            if region ~= statusBarTexture then
                -- This might be a background texture, make it transparent
                region:SetColorTexture(0, 0, 0, 0)
            end
        end
    end
    
    -- Font settings
    local fontName = options.font or "Expressway"
    local fontSize = options.fontSize or 11
    local fontPath = "Fonts\\FRIZQT__.TTF" -- Default font
    if LSM then
        fontPath = LSM:Fetch("font", fontName, true) or fontPath
    end
    
    -- Left-aligned text
    self.leftText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.leftText:SetFont(fontPath, fontSize, "OUTLINE")
    self.leftText:SetPoint("BOTTOMLEFT", self.frame, "BOTTOMLEFT", 2, 2)
    self.leftText:SetJustifyH("LEFT")
    
    -- Right-aligned text  
    self.rightText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.rightText:SetFont(fontPath, fontSize, "OUTLINE")
    self.rightText:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -2, 2)
    self.rightText:SetJustifyH("RIGHT")

    -- Icon support
    if iconPath and iconPath ~= "" then
        self.icon = self.frame:CreateTexture(nil, "OVERLAY")
        if iconPath:match("^|A:") then
            -- Atlas texture
            local atlasName = iconPath:match("|A:([^:]+)")
            if atlasName then
                self.icon:SetAtlas(atlasName)
            end
        else
            self.icon:SetTexture(iconPath)
        end
        local size = iconSize or height
        self.icon:SetSize(size, size)
        self.icon:SetPoint("RIGHT", self.frame, "RIGHT", -(size + 4), 0)
        
        -- Adjust right text position to make room for icon
        self.rightText:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -(size + 6), 2)
    end
    
    -- Timer and animation support
    self.isActive = false
    self.duration = 0
    self.remaining = 0
    self.expirationTime = 0
    self.timerType = "countdown" -- "countdown", "progress", "static"
    
    -- Glow effect support
    self.glowFrame = nil
    self.isGlowing = false
    
    -- Tooltip support
    self.tooltipText = ""
    self.frame:SetScript("OnEnter", function(frame)
        if self.tooltipText and self.tooltipText ~= "" then
            GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")
            GameTooltip:SetText(self.tooltipText, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    self.frame:SetScript("OnLeave", function(frame)
        GameTooltip:Hide()
    end)
    
    return self
end

-- Method to update the progress bar
function ProgressBar:UpdateProgress(progress, leftText, rightText, color)
    if progress then
        progress = math.max(0, math.min(100, progress))
        self.frame:SetValue(progress)
        -- Background bar always stays at 100% to show the full gray texture
        -- The main bar on top will cover the "filled" portion
    end
    
    if leftText then
        self.leftText:SetText(leftText)
    end
    
    if rightText then
        self.rightText:SetText(rightText)
    end
    
    if color then
        self:SetBarColor(color)
    end
end

-- Method to update timer-based progress
function ProgressBar:UpdateTimer(duration, remaining, leftText, rightText, isActive)
    self.duration = duration or 0
    self.remaining = remaining or 0
    self.isActive = isActive or false
    self.expirationTime = GetTime() + self.remaining
    
    local progress = 0
    if self.duration > 0 then
        if self.isActive then
            -- Show progress during active period
            progress = ((self.duration - self.remaining) / self.duration) * 100
        else
            -- Show countdown to start
            progress = (self.remaining / self.duration) * 100
        end
    end
    
    self:UpdateProgress(progress, leftText, rightText)
end

-- Method to set bar color
function ProgressBar:SetBarColor(color)
    if color then
        self.filledColor = color
        local r = color.r or color[1] or 0
        local g = color.g or color[2] or 0
        local b = color.b or color[3] or 0
        local a = color.a or color[4] or 1
        
        self.frame:SetStatusBarColor(r, g, b, a)
    end
end

-- Method to reset to original color
function ProgressBar:ResetColor()
    self:SetBarColor(self.originalFilledColor)
end

-- Method to add glow effect
function ProgressBar:SetGlow(enabled)
    if enabled and not self.isGlowing then
        if not self.glowFrame then
            self.glowFrame = CreateFrame("Frame", nil, self.frame)
            self.glowFrame:SetPoint("TOPLEFT", self.frame, "TOPLEFT", -4, 4)
            self.glowFrame:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", 4, -4)
            
            local glow = self.glowFrame:CreateTexture(nil, "BACKGROUND")
            glow:SetAllPoints()
            glow:SetTexture("Interface\\Glues\\CharacterSelect\\Glowline.blp")
            glow:SetVertexColor(1, 1, 0, 0.8) -- Yellow glow
            glow:SetBlendMode("ADD")
        end
        
        self.glowFrame:Show()
        self.isGlowing = true
        
        -- Animate glow
        if not self.glowAnimation then
            self.glowAnimation = self.glowFrame:CreateAnimationGroup()
            local fadeOut = self.glowAnimation:CreateAnimation("Alpha")
            fadeOut:SetFromAlpha(0.8)
            fadeOut:SetToAlpha(0.2)
            fadeOut:SetDuration(1)
            fadeOut:SetOrder(1)
            
            local fadeIn = self.glowAnimation:CreateAnimation("Alpha")
            fadeIn:SetFromAlpha(0.2)
            fadeIn:SetToAlpha(0.8)
            fadeIn:SetDuration(1)
            fadeIn:SetOrder(2)
            
            self.glowAnimation:SetLooping("REPEAT")
        end
        
        self.glowAnimation:Play()
        
    elseif not enabled and self.isGlowing then
        if self.glowFrame then
            self.glowFrame:Hide()
        end
        if self.glowAnimation then
            self.glowAnimation:Stop()
        end
        self.isGlowing = false
    end
end

-- Method to set tooltip
function ProgressBar:SetTooltip(text)
    self.tooltipText = text or ""
end

-- Method to set the position of the progress bar
function ProgressBar:SetPosition(point, relativeTo, relativePoint, x, y)
    -- Position the background bar first
    if self.backgroundBar then
        self.backgroundBar:ClearAllPoints()
        self.backgroundBar:SetPoint(point, relativeTo, relativePoint, x, y)
    end
    -- Position the main frame on top of background bar
    self.frame:ClearAllPoints()
    if self.backgroundBar then
        self.frame:SetPoint("TOPLEFT", self.backgroundBar, "TOPLEFT", 0, 0)
    else
        self.frame:SetPoint(point, relativeTo, relativePoint, x, y)
    end
end

-- Method to show/hide the progress bar
function ProgressBar:SetShown(show)
    self.frame:SetShown(show)
end

-- Method to destroy the progress bar
function ProgressBar:Destroy()
    if self.glowAnimation then
        self.glowAnimation:Stop()
    end
    if self.glowFrame then
        self.glowFrame:Hide()
        self.glowFrame:SetParent(nil)
        self.glowFrame = nil
    end
    if self.backgroundBar then
        self.backgroundBar:Hide()
        self.backgroundBar:SetParent(nil)
        self.backgroundBar = nil
    end
    if self.frame then
        self.frame:Hide()
        self.frame:SetParent(nil)
        self.frame = nil
    end
end

-- Helper function to format time
function ProgressBar:FormatTime(seconds)
    if not seconds or seconds <= 0 then
        return "0s"
    end
    
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    
    if days > 0 then
        return string.format("%dd %dh", days, hours)
    elseif hours > 0 then
        return string.format("%dh %dm", hours, minutes)
    elseif minutes > 0 then
        return string.format("%dm %ds", minutes, secs)
    else
        return string.format("%ds", secs)
    end
end