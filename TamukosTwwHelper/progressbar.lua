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

-- ProgressBar "class"
ProgressBar = {}

-- Constructor
function ProgressBar:Create(parent, width, height, filledColor, unfilledColor, iconPath, iconSize, options)
    local self = setmetatable({}, { __index = ProgressBar })

    options = options or {}
    
    -- Create the StatusBar frame
    self.frame = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")
    self.frame:SetSize(width, height)
    self.width = width
    self.height = height
    
    -- Store references
    self.parent = parent
    self.filledColor = filledColor or {r = 0.3, g = 0.7, b = 0.9, a = 0.8}
    self.unfilledColor = unfilledColor or {r = 0.33, g = 0.33, b = 0.33, a = 0.8}
    self.originalFilledColor = {r = self.filledColor.r, g = self.filledColor.g, b = self.filledColor.b, a = self.filledColor.a}
    
    -- Border
    local borderSize = options.borderSize or 1
    if borderSize > 0 then
        local border = self.frame:CreateTexture(nil, "BORDER")
        border:SetPoint("TOPLEFT", -borderSize, borderSize)
        border:SetPoint("BOTTOMRIGHT", borderSize, -borderSize)
        border:SetColorTexture(options.borderColor and options.borderColor.r or 0, 
                             options.borderColor and options.borderColor.g or 0, 
                             options.borderColor and options.borderColor.b or 0, 
                             options.borderColor and options.borderColor.a or 0.8)
    end
    
    -- Set the status bar texture
    local textureName = options.texture or "Melli"
    local texture = "Interface\\TargetingFrame\\UI-StatusBar" -- Default texture
    if LSM then
        texture = LSM:Fetch("statusbar", textureName, true) or texture
    end
    self.frame:SetStatusBarTexture(texture)
    self.frame:SetStatusBarColor(self.filledColor.r, self.filledColor.g, self.filledColor.b, self.filledColor.a)
    self.frame:SetMinMaxValues(0, 100)

    -- Background (unfilled part)
    self.background = self.frame:CreateTexture(nil, "BACKGROUND")
    self.background:SetAllPoints()
    self.background:SetTexture(texture)
    self.background:SetVertexColor(self.unfilledColor.r, self.unfilledColor.g, self.unfilledColor.b, self.unfilledColor.a)
    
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
    self.leftText:SetPoint("LEFT", self.frame, "LEFT", 2, 0)
    self.leftText:SetJustifyH("LEFT")
    
    -- Right-aligned text  
    self.rightText = self.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    self.rightText:SetFont(fontPath, fontSize, "OUTLINE")
    self.rightText:SetPoint("RIGHT", self.frame, "RIGHT", -2, 0)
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
        self.rightText:SetPoint("RIGHT", self.frame, "RIGHT", -(size + 6), 0)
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
    self.frame:ClearAllPoints()
    self.frame:SetPoint(point, relativeTo, relativePoint, x, y)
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