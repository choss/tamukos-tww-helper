-- Configuration file for visual settings
-- Fonts, colors, borders, and spacings

local addonName, THH = ...

THH.Config = {
    -- Font Settings
    fonts = {
        primary = "Expressway",  -- Main font used throughout addon
        size = {
            normal = 11,          -- Standard text size
            title = 14,           -- Main frame title
            moduleHeader = 14     -- Module section headers
        }
    },
    
    -- Color Settings
    colors = {
        text = {
            white = {1, 1, 1, 1},      -- Primary text color
            gray = {0.7, 0.7, 0.7, 1}, -- Secondary text
            gold = {1, 0.82, 0, 1}     -- Accent color (if needed)
        },
        background = {
            frame = {0, 0, 0, 0},                      -- Fully transparent
            bar = {0.333, 0.333, 0.333, 0.8}          -- Progress bar background (gray gradient)
        },
        progress = {
            complete = {0, 1, 0, 1},   -- Green for completed
            incomplete = {1, 0, 0, 1}, -- Red for incomplete
            special = {0, 0.5, 1, 1}   -- Blue for special bars
        }
    },
    
    -- Border Settings
    borders = {
        backdrop = {
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = {left = 4, right = 4, top = 4, bottom = 4}
        }
    },
    
    -- Spacing and Layout Settings
    spacing = {
        frame = {
            padding = 10,          -- Internal frame padding
            titleMargin = -8       -- Top margin for title
        },
        container = {
            topMargin = -32        -- Container top offset from frame
        },
        bars = {
            spacing = 2,           -- Space between progress bars
            width = 200,           -- Progress bar width
            height = 8,            -- Progress bar height (reduced for text prominence)
            textHeight = 5        -- Font height extending above bar
        },
        modules = {
            headerHeight = 26,     -- Module header height
            spacing = 8            -- Space between modules (if needed)
        }
    }
}

-- Helper function to get color as unpacked values
function THH.Config:GetColor(category, name)
    if self.colors[category] and self.colors[category][name] then
        return unpack(self.colors[category][name])
    end
    return 1, 1, 1, 1  -- Default white
end

-- Helper function to get font settings
function THH.Config:GetFont(sizeType)
    local size = self.fonts.size[sizeType] or self.fonts.size.normal
    return self.fonts.primary, size
end
