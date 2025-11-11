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
        border = {
            frame = {0, 0, 0, 0.8},    -- Black border for frames
            title = {0, 0, 0, 0.8}     -- Black border for title
        },
        progress = {
            complete = {0, 1, 0, 1},   -- Green for completed
            incomplete = {1, 0, 0, 1}, -- Red for incomplete
            special = {0, 0.5, 1, 1},  -- Blue for special bars
            default = {0.3, 0.7, 0.9, 0.8}  -- Default progress bar color
        },
        -- Module-specific colors
        modules = {
            -- Timers
            beledars_shadow = {148/255, 130/255, 201/255, 0.8},  -- Purple
            theater_troupe = {11/255, 182/255, 205/255, 0.8},     -- Cyan
            -- Factions
            assembly_of_the_deeps = {0.8, 0.6, 0.2, 0.8},  -- Orange-Brown
            council_of_dornogal = {0.6, 0.7, 0.9, 0.8},    -- Light Blue
            hallowfall_arathi = {0.9, 0.8, 0.3, 0.8},      -- Yellow
            severed_threads = {0.6, 0.3, 0.8, 0.8},        -- Purple
            brann_bronzebeard = {0.8, 0.5, 0.3, 0.8},      -- Brown-Orange
            the_general = {0.7, 0.3, 0.3, 0.8},            -- Red
            the_vizier = {0.4, 0.6, 0.8, 0.8},             -- Blue
            the_weaver = {0.5, 0.7, 0.5, 0.8},             -- Green
            -- Delves
            current_zone = {0, 1, 0, 0.8},  -- Green
            other_zone = {1, 1, 0, 0.8},     -- Yellow
            -- Vault
            claimable = {1, 0.82, 0, 0.8},  -- Gold
            activity = {0.4, 0.7, 1.0, 0.8}, -- Blue
            -- Currency
            weathered = {0.180, 0.729, 0.125, 0.8},  -- Green
            carved = {0.537, 0.776, 0.078, 0.8},     -- Yellow-Green
            runed = {0.902, 0.557, 0.031, 0.8},      -- Orange
            gilded = {0.780, 0.122, 0.059, 0.8},     -- Red
            honor = {0.93, 0.67, 0.27, 0.8},         -- Gold
            conquest = {0.93, 0.67, 0.27, 0.8},      -- Gold
            valorstones = {0.67, 0.73, 0.80, 0.8},   -- Gray-Blue
            coffer_key = {0.79, 0.51, 0.26, 0.8},    -- Brown
            spark = {0.59, 0.37, 0.67, 0.8},         -- Purple
            fractured_spark = {0.44, 0.34, 0.74, 0.8}, -- Dark Purple
            resonance = {0.98, 0.58, 0.17, 0.8},     -- Orange
            kej = {0.88, 0.82, 0.69, 0.8},           -- Tan
            merit = {0.58, 0.72, 0.69, 0.8},         -- Teal
            acuity = {0.34, 0.59, 0.71, 0.8},        -- Blue
            shard = {0.58, 0.62, 0.77, 0.8},         -- Light Blue
            odd_glob_of_wax = {0.82, 0.45, 0.16, 0.8},  -- Orange-Brown
            radiant_remnant = {0.78, 0.69, 0.31, 0.8},  -- Yellow-Gold
            bloody_tokens = {0.48, 0.20, 0.22, 0.8},    -- Dark Red
            mark_of_honor = {0.67, 0.48, 0.14, 0.8},    -- Gold-Brown
            -- Weekly
            pvp_weekly = {0.627, 0.271, 0.812, 0.8},       -- Purple
            dungeon_weekly = {0.635, 0.404, 0.251, 0.8},   -- Brown
            worldsoul_weekly = {0.694, 0.188, 0.133, 0.8}, -- Red
            awakening_machine = {0.635, 0.404, 0.251, 0.8}, -- Brown
            spreading_the_light = {0.988, 0.953, 0.306, 0.8}, -- Yellow
            rollin_down = {0.043, 0.714, 0.804, 0.8},      -- Cyan
            archives = {0.0, 0.333, 0.557, 0.8},           -- Dark Blue
            delves = {0.043, 0.714, 0.804, 0.8},           -- Cyan
            -- Rares
            completed = {0.8, 0.8, 0, 0.8},      -- Yellow
            incomplete = {0.3, 0.8, 0.3, 0.8},   -- Green
            -- Character Stats
            versatility = {0.0, 0.8, 0.8, 0.8},  -- Cyan
            crit = {1.0, 0.4, 0.0, 0.8},         -- Orange
            haste = {1.0, 0.9, 0.0, 0.8},        -- Yellow
            mastery = {0.5, 1.0, 0.5, 0.8},      -- Green
            speed = {0.7, 0.5, 1.0, 0.8},        -- Purple
            leech = {1.0, 0.2, 0.2, 0.8},        -- Red
            avoidance = {0.5, 0.7, 1.0, 0.8},    -- Light Blue
            durability = {0.8, 0.8, 0.8, 0.8}    -- Gray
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
    if category == "modules" then
        -- Handle nested module colors
        if self.colors.modules[name] then
            return unpack(self.colors.modules[name])
        end
    elseif self.colors[category] and self.colors[category][name] then
        return unpack(self.colors[category][name])
    end
    return 1, 1, 1, 1  -- Default white
end

-- Helper function to get color as table
function THH.Config:GetColorTable(category, name)
    if category == "modules" then
        if self.colors.modules and self.colors.modules[name] then
            local c = self.colors.modules[name]
            if c and #c >= 3 then
                return {r = c[1], g = c[2], b = c[3], a = c[4] or 0.8}
            end
        end
    elseif self.colors[category] and self.colors[category][name] then
        local c = self.colors[category][name]
        if c and #c >= 3 then
            return {r = c[1], g = c[2], b = c[3], a = c[4] or 1}
        end
    end
    -- Fallback to default
    return {r = 0.3, g = 0.7, b = 0.9, a = 0.8}
end

-- Helper function to get font settings
function THH.Config:GetFont(sizeType)
    local size = self.fonts.size[sizeType] or self.fonts.size.normal
    return self.fonts.primary, size
end
