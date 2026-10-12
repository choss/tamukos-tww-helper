-- Configuration file for visual settings
-- Fonts, colors, borders, and spacings

local addonName, TMH = ...

TMH.Config = {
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
            title = {0, 0, 0, 0}     -- Black border for title
        },
        progress = {
            complete = {0, 1, 0, 1},   -- Green for completed
            incomplete = {1, 0, 0, 1}, -- Red for incomplete
            special = {0, 0.5, 1, 1},  -- Blue for special bars
            default = {0.3, 0.7, 0.9, 0.8}  -- Default progress bar color
        },
        -- Module-specific colors
        modules = {
            -- Event timers (keys match TMH.Data.Timers, camelCase -> snake_case)
            soiree = {0.95, 0.75, 0.30, 0.8},          -- Gold
            stormarion = {0.45, 0.55, 0.95, 0.8},      -- Storm Blue
            abundance = {0.40, 0.80, 0.35, 0.8},       -- Green
            legends = {0.30, 0.75, 0.60, 0.8},         -- Teal
            void_assaults = {0.55, 0.30, 0.85, 0.8},   -- Void Purple
            curse_surge = {0.35, 0.80, 0.30, 0.8},     -- Venom Green
            nymrissa = {0.20, 0.60, 0.85, 0.8},        -- Sea Blue
            other_event = {0.60, 0.60, 0.60, 0.8},     -- Gray
            -- Factions
            silvermoon_court = {0.85, 0.20, 0.25, 0.8},  -- Crimson
            amani_tribe = {0.35, 0.70, 0.30, 0.8},       -- Jungle Green
            harati = {0.30, 0.75, 0.65, 0.8},            -- Teal
            singularity = {0.55, 0.30, 0.85, 0.8},       -- Void Purple
            zuljarra = {0.40, 0.80, 0.30, 0.8},          -- Venom Green
            delves_season = {0.043, 0.714, 0.804, 0.8},  -- Cyan
            ritual_sites = {0.70, 0.35, 0.65, 0.8},      -- Magenta
            preyhunter = {0.70, 0.25, 0.20, 0.8},        -- Blood Red
            captain_tokka = {0.85, 0.60, 0.30, 0.8},     -- Orange
            -- Delves
            current_zone = {0, 1, 0, 0.8},  -- Green
            other_zone = {1, 1, 0, 0.8},     -- Yellow
            -- Vault
            claimable = {1, 0.82, 0, 0.8},  -- Gold
            activity = {0.4, 0.7, 1.0, 0.8}, -- Blue
            -- Crests (item quality colors)
            crest_adventurer = {0.62, 0.62, 0.62, 0.8},  -- Gray
            crest_veteran = {0.12, 1.0, 0.0, 0.8},       -- Green
            crest_champion = {0.0, 0.44, 0.87, 0.8},     -- Blue
            crest_hero = {0.64, 0.21, 0.93, 0.8},        -- Purple
            crest_myth = {1.0, 0.50, 0.0, 0.8},          -- Orange
            -- Currency
            honor = {0.93, 0.67, 0.27, 0.8},         -- Gold
            conquest = {0.93, 0.67, 0.27, 0.8},      -- Gold
            coffer_key = {0.79, 0.51, 0.26, 0.8},    -- Brown
            shard = {0.58, 0.62, 0.77, 0.8},         -- Light Blue
            voidlight_marl = {0.55, 0.40, 0.85, 0.8}, -- Purple
            manaflux = {0.40, 0.80, 0.35, 0.8},      -- Venom Green
            spark = {0.59, 0.37, 0.67, 0.8},         -- Purple
            undercoin = {0.70, 0.60, 0.35, 0.8},     -- Bronze
            mana_crystals = {0.35, 0.70, 0.95, 0.8}, -- Arcane Blue
            dundun = {0.85, 0.55, 0.30, 0.8},        -- Orange
            voidcore = {0.45, 0.25, 0.70, 0.8},      -- Dark Purple
            corrosive_coin = {0.50, 0.75, 0.25, 0.8}, -- Acid Green
            accolade = {0.80, 0.70, 0.40, 0.8},      -- Tan
            anguish = {0.60, 0.20, 0.30, 0.8},       -- Dark Red
            insignia = {0.50, 0.45, 0.70, 0.8},      -- Dusk
            arcana = {0.40, 0.60, 0.95, 0.8},        -- Blue
            void_sample = {0.55, 0.30, 0.85, 0.8},   -- Purple
            pearls = {0.85, 0.85, 0.95, 0.8},        -- Pearl
            illusionary_coin = {0.75, 0.55, 0.90, 0.8}, -- Lilac
            party_favor = {0.95, 0.60, 0.75, 0.8},   -- Pink
            bloody_tokens = {0.48, 0.20, 0.22, 0.8},    -- Dark Red
            mark_of_honor = {0.67, 0.48, 0.14, 0.8},    -- Gold-Brown
            -- Weekly
            unity_weekly = {0.95, 0.80, 0.35, 0.8},        -- Gold
            pvp_weekly = {0.627, 0.271, 0.812, 0.8},       -- Purple
            dungeon_weekly = {0.635, 0.404, 0.251, 0.8},   -- Brown
            world_boss = {0.694, 0.188, 0.133, 0.8},       -- Red
            coiled_isle = {0.35, 0.80, 0.30, 0.8},         -- Venom Green
            void_assault = {0.55, 0.30, 0.85, 0.8},        -- Void Purple
            prey = {0.70, 0.25, 0.20, 0.8},                -- Blood Red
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
function TMH.Config:GetColor(category, name)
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
function TMH.Config:GetColorTable(category, name)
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
function TMH.Config:GetFont(sizeType)
    local size = self.fonts.size[sizeType] or self.fonts.size.normal
    return self.fonts.primary, size
end
