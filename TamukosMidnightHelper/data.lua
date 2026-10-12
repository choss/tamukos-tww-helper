local addonName, TMH = ...

-- Data configuration file for Tamuko's Midnight Helper
-- Contains all databases, quest IDs, currency IDs, and tracking configurations
-- Modules should reference this data instead of maintaining their own copies

TMH.Data = {}

-- ============================================================================
-- ZONE DATA
-- ============================================================================
-- Map IDs and zone names for content tracking
-- Used for auto-visibility and zone detection
-- Configure these for the expansion/content you want to track
TMH.Data.AutoVisibilityZones = {
    -- Display name for the tracked zones (used in UI)
    displayName = "Khaz Algar",
    -- Root continent map IDs to track
    continentIDs = {
        2274, -- Khaz Algar (root continent)
    },
    -- Specific zone map IDs to track
    zoneIDs = {
        2248, -- Isle of Dorn
        2214, -- The Ringing Deeps
        2215, -- Hallowfall
        2213, -- Azj-Kahet
        2339, -- Dornogal (city)
        2369, -- Earthcrawl Mines
        -- Add more zone IDs as needed
    },
    -- Zone names to match (fallback if map ID check doesn't work)
    zoneNames = {
        ["Khaz Algar"] = true,
        ["Isle of Dorn"] = true,
        ["The Ringing Deeps"] = true,
        ["Hallowfall"] = true,
        ["Azj-Kahet"] = true,
        ["Dornogal"] = true,
        ["Earthcrawl Mines"] = true,
        -- Add more zone names as needed
    }
}

-- ============================================================================
-- SLASH COMMANDS
-- ============================================================================
-- Configure slash commands for the addon
-- These are the commands you type in chat to control the addon
TMH.Data.SlashCommands = {
    -- Main addon commands
    main = {
        "/tmh",           -- Primary short command
        "/tamukosmidnight",  -- Secondary full name command
    },
    -- Settings/config commands
    config = {
        "/tmhconfig",      -- Direct config command
        "/tmh config",     -- Alternative config command
    }
}

-- ============================================================================
-- TIMER DATA
-- ============================================================================
TMH.Data.Timers = {
    ["beledarShadow"] = {
        name = {
            enUS = "Beledar's Shadow",
            deDE = "Beledars Schatten",
            esES = "Sombra de Beledar",
            esMX = "Sombra de Beledar",
            frFR = "Ombre de Beledar",
            itIT = "Ombra di Beledar",
            ptBR = "Sombra de Beledar",
            ruRU = "Тень Беледара",
            koKR = "벨레다르의 그림자",
            zhCN = "贝莱达尔之影",
            zhTW = "貝萊達爾暗影"
        },
        questID = {81763},
        questRequired = 1,
        interval = 10800,  -- 3 hours
        duration = 1800,   -- 30 minutes active
        alertTime = 900,   -- 15 minutes before start
        -- Region-specific epoch times (server time when event starts)
        epoch = {
            [1] = 1725735600, -- North America
            [2] = 1725753600, -- Korea
            [3] = 1725728400, -- Europe
            [4] = 1725750000, -- Taiwan
            [5] = 1725753600  -- China
        }
    },
    ["theaterTroupe"] = {
        name = {
            enUS = "Theater Troupe",
            deDE = "Theatertruppe",
            esES = "Compañía de teatro",
            esMX = "Compañía de teatro",
            frFR = "Troupe de théâtre",
            itIT = "Compagnia teatrale",
            ptBR = "Trupe de Teatro",
            ruRU = "Театральная труппа",
            koKR = "극단",
            zhCN = "剧团",
            zhTW = "劇團"
        },
        questID = {83240},
        questRequired = 1,
        interval = 3600,   -- 1 hour
        duration = 600,    -- 10 minutes active
        alertTime = 300,   -- 5 minutes before start
        epoch = {
            [1] = 1725735600, -- North America
            [2] = 1725753600, -- Korea
            [3] = 1725728400, -- Europe
            [4] = 1725750000, -- Taiwan
            [5] = 1725753600  -- China
        }
    }
}

-- ============================================================================
-- DELVES DATA
-- ============================================================================
TMH.Data.Delves = {
    {name = "The Dread Pit", delveID = 7788, zone = 2, x = 74.2, y = 37.3},
    {name = "Earthcrawl Mines", delveID = 7787, zone = 1, x = 38.6, y = 74.0},
    {name = "Fungal Folly", delveID = 7779, zone = 1, x = 52.03, y = 65.77},
    {name = "Kriegval's Rest", delveID = 7781, zone = 1, x = 62.19, y = 42.7},
    {name = "Mycomancer Cavern", delveID = 7780, zone = 3, x = 71.3, y = 31.2},
    {name = "Nightfall Sanctum", delveID = 7785, zone = 3, x = 34.32, y = 47.43},
    {name = "The Sinkhole", delveID = 7783, zone = 3, x = 50.6, y = 53.3},
    {name = "Skittering Breach", delveID = 7789, zone = 3, x = 65.48, y = 61.74},
    {name = "The Spiral Weave", delveID = 7790, zone = 4, x = 45.0, y = 19.0},
    {name = "Tak-Rethan Abyss", delveID = 7784, zone = 4, x = 55.0, y = 73.92},
    {name = "The Underkeep", delveID = 7786, zone = 4, x = 51.85, y = 88.3},
    {name = "The Waterworks", delveID = 7782, zone = 2, x = 46.42, y = 48.71},
    {name = "Excavation Site 9", delveID = 8181, zone = 2, x = 79.0, y = 96.7},
    {name = "Sidestreet Sluice", delveID = 8246, zone = 5, x = 35.2, y = 52.6},
    {name = "Archival Assault", delveID = 8273, zone = 6, x = 55.0, y = 48.0}
}

-- Zone mapping: zone number => {name, zoneID, abbr}
TMH.Data.DelveZones = {
    [1] = {name = "Isle of Dorn", zoneID = 2248, abbr = "IoD"},
    [2] = {name = "The Ringing Deeps", zoneID = 2214, abbr = "Deeps"},
    [3] = {name = "Hallowfall", zoneID = 2215, abbr = "HFall"},
    [4] = {name = "Azj-Kahet", zoneID = 2255, abbr = "AK"},
    [5] = {name = "Undermine", zoneID = 2346, abbr = "UM"},
    [6] = {name = "K'aresh", zoneID = 2371, abbr = "K'aresh"}
}

-- ============================================================================
-- FACTION DATA
-- ============================================================================
TMH.Data.Factions = {
    major = {
        {id = 2594, name = "Assembly of the Deeps", color = TMH.Config:GetColorTable("modules", "assembly_of_the_deeps")},
        {id = 2590, name = "Council of Dornogal", color = TMH.Config:GetColorTable("modules", "council_of_dornogal")},
        {id = 2570, name = "Hallowfall Arathi", color = TMH.Config:GetColorTable("modules", "hallowfall_arathi")},
        {id = 2600, name = "Severed Threads", color = TMH.Config:GetColorTable("modules", "severed_threads")}
    },
    minor = {
        {id = 2640, name = "Brann Bronzebeard", color = TMH.Config:GetColorTable("modules", "brann_bronzebeard")},
        {id = 2605, name = "The General", color = TMH.Config:GetColorTable("modules", "the_general")},
        {id = 2607, name = "The Vizier", color = TMH.Config:GetColorTable("modules", "the_vizier")},
        {id = 2601, name = "The Weaver", color = TMH.Config:GetColorTable("modules", "the_weaver")}
    }
}

-- ============================================================================
-- CURRENCY DATA
-- ============================================================================
TMH.Data.Currency = {
    -- Crests (for compact bar) - Season 3 Harbinger Crests
    crests = {
        name = "Crests",
        items = {
            {id = 3284, name = "Weathered", color = TMH.Config:GetColorTable("modules", "weathered")},
            {id = 3286, name = "Carved", color = TMH.Config:GetColorTable("modules", "carved")},
            {id = 3288, name = "Runed", color = TMH.Config:GetColorTable("modules", "runed")},
            {id = 3290, name = "Gilded", color = TMH.Config:GetColorTable("modules", "gilded")}
        },
        sortOrder = 1
    },
    
    -- PvP Currencies (for compact bar)
    pvp = {
        name = "PvP",
        items = {
            {id = 1792, name = "Honor", color = TMH.Config:GetColorTable("modules", "honor")},
            {id = 1602, name = "Conquest", color = TMH.Config:GetColorTable("modules", "conquest")}
        },
        sortOrder = 2
    },
    
    -- Individual currencies/items
    individual = {
        -- Essential Currencies (Enabled by default)
        {id = 3008, name = "Valorstones", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "valorstones"), enabled = true, sortOrder = 3},
        {id = 3028, name = "Restored Coffer Key", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "coffer_key"), enabled = true},
        {id = 211296, name = "Spark of Omens", type = "item", category = "Essential", color = TMH.Config:GetColorTable("modules", "spark"), enabled = true},
        {id = 211297, name = "Fractured Spark of Omens", type = "item", category = "Essential", color = TMH.Config:GetColorTable("modules", "fractured_spark"), enabled = true},
        
        -- Optional Currencies
        {id = 2815, name = "Resonance Crystals", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "resonance"), enabled = false},
        {id = 3056, name = "Kej", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "kej"), enabled = false},
        {id = 220769, name = "Algari Token of Merit", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "merit"), enabled = false},
        {id = 210814, name = "Artisan's Acuity", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "acuity"), enabled = false},
        {id = 229899, name = "Coffer Key Shard", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "shard"), enabled = false},
        {id = 212493, name = "Odd Glob of Wax", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "odd_glob_of_wax"), enabled = false},
        {id = 206350, name = "Radiant Remnant", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "radiant_remnant"), enabled = false},
        {id = 2123, name = "Bloody Tokens", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "bloody_tokens"), enabled = false},
        {id = 137642, name = "Mark of Honor", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "mark_of_honor"), enabled = false}
    }
}

-- ============================================================================
-- WEEKLY QUESTS DATA
-- ============================================================================
TMH.Data.WeeklyQuests = {
    spreadLight = {
        name = "Spreading The Light",
        questIDs = {76586},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "spreading_the_light")
    },
    
    awakenMachine = {
        name = "Awaken the Machine",
        questIDs = {83333},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "awakening_machine")
    },
    
    worldSoul = {
        name = "Worldsoul Weekly",
        questIDs = {82452},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = {r = 0.043, g = 0.714, b = 0.804, a = 0.8}
    },
    
    theaterTroupe = {
        name = "Theater Troupe",
        questIDs = {83240},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "delves")
    },
    
    specialAssignment = {
        name = "Special Assignment",
        questIDs = {82355},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "archives")
    },
    
    adventureCache = {
        name = "Adventurer's Cache",
        questIDs = {84736, 84737, 84738, 84739},
        required = 4,
        showProgress = true,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "pvp_weekly")
    },
    
    rollinDeep = {
        name = "Rollin' Down in the Deeps",
        questIDs = {82946},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "rollin_down")
    },
    
    underworldOperative = {
        name = "Underworld Operative",
        questIDs = {80670, 80671, 80672},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "archives")
    },
    
    weeklyDungeon = {
        name = "Weekly Dungeon",
        questIDs = {83443, 83457, 83458, 83459, 83460},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "dungeon_weekly")
    },
    
    worldBoss = {
        name = "World Boss",
        questIDs = {82653, 81653, 81630, 81624},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = TMH.Config:GetColorTable("modules", "severed_threads"),
        bossNames = {
            [82653] = "Aggregation of Horrors",
            [81653] = "Shurrai",
            [81630] = "Orta",
            [81624] = "Kordac"
        }
    },
    
    fishingDerby = {
        name = "Hallowfall Fishing Derby",
        questIDs = {83529, 83530, 83531, 83532, 82778},
        required = 1,
        showProgress = false,
        isWeekend = true,
        color = TMH.Config:GetColorTable("modules", "worldsoul_weekly")
    }
}

-- ============================================================================
-- PROFESSIONS DATA
-- ============================================================================
TMH.Data.Professions = {
    {
        id = 1,
        name = "Alchemy",
        skillLineID = 171,
        activities = {
            chest = {questIDs = {83840}},
            craftOrder = {questIDs = {84133}},
            dmfQuest = {questIDs = {29506}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222551}
        }
    },
    {
        id = 2,
        name = "Blacksmithing",
        skillLineID = 164,
        activities = {
            chest = {questIDs = {83848}},
            craftOrder = {questIDs = {84127}},
            dmfQuest = {questIDs = {29508}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222552}
        }
    },
    {
        id = 3,
        name = "Enchanting",
        skillLineID = 333,
        activities = {
            chest = {questIDs = {83859}},
            craftOrder = {questIDs = {84084}},
            dmfQuest = {questIDs = {29510}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222553}
        }
    },
    {
        id = 4,
        name = "Engineering",
        skillLineID = 202,
        activities = {
            chest = {questIDs = {83866}},
            craftOrder = {questIDs = {84128}},
            dmfQuest = {questIDs = {29511}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222554}
        }
    },
    {
        id = 5,
        name = "Herbalism",
        skillLineID = 182,
        activities = {
            chest = {questIDs = {83874}},
            craftOrder = {questIDs = {}},
            dmfQuest = {questIDs = {29514}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222555}
        }
    },
    {
        id = 6,
        name = "Inscription",
        skillLineID = 773,
        activities = {
            chest = {questIDs = {83882}},
            craftOrder = {questIDs = {84129}},
            dmfQuest = {questIDs = {29515}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222556}
        }
    },
    {
        id = 7,
        name = "Jewelcrafting",
        skillLineID = 755,
        activities = {
            chest = {questIDs = {83890}},
            craftOrder = {questIDs = {84130}},
            dmfQuest = {questIDs = {29516}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222557}
        }
    },
    {
        id = 8,
        name = "Leatherworking",
        skillLineID = 165,
        activities = {
            chest = {questIDs = {83898}},
            craftOrder = {questIDs = {84131}},
            dmfQuest = {questIDs = {29517}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222558}
        }
    },
    {
        id = 9,
        name = "Mining",
        skillLineID = 186,
        activities = {
            chest = {questIDs = {83906}},
            craftOrder = {questIDs = {}},
            dmfQuest = {questIDs = {29518}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222559}
        }
    },
    {
        id = 10,
        name = "Skinning",
        skillLineID = 393,
        activities = {
            chest = {questIDs = {83914}},
            craftOrder = {questIDs = {}},
            dmfQuest = {questIDs = {29519}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222560}
        }
    },
    {
        id = 11,
        name = "Tailoring",
        skillLineID = 197,
        activities = {
            chest = {questIDs = {83922}},
            craftOrder = {questIDs = {84132}},
            dmfQuest = {questIDs = {29520}},
            drops = {enabled = true},
            profQuest = {questIDs = {}},
            treatise = {itemID = 222561}
        }
    }
}

-- ============================================================================
-- RARES DATA
-- ============================================================================
TMH.Data.Rares = {
    -- Azj-Kahet (zone 1, mapID 2255)
    {name = "Cha-tak", npcID = 216042, questID = 81704, zone = 1, x = 42.8, y = 21.9},
    {name = "Deepcrawler Tx'kesh", npcID = 222624, questID = 82077, zone = 1, x = 60.4, y = 55.6},
    {name = "Enduring Gutterface", npcID = 216045, questID = 81707, zone = 1, x = 71.6, y = 87.6},
    {name = "Monstrous Lasharoth", npcID = 216044, questID = 81706, zone = 1, x = 33.8, y = 74.8},
    {name = "Abyssal Devourer", npcID = 216046, questID = 81708, zone = 1, x = 64.2, y = 39.4},
    {name = "Ik'ik the Nimble", npcID = 216047, questID = 81709, zone = 1, x = 72.4, y = 44.2},
    {name = "Chitinous Goliath", npcID = 216048, questID = 81710, zone = 1, x = 57.8, y = 24.6},
    {name = "Webspeaker Grik'ik", npcID = 216049, questID = 81711, zone = 1, x = 48.2, y = 59.8},
    {name = "The Oozeguzzler", npcID = 216050, questID = 81712, zone = 1, x = 68.6, y = 51.2},
    {name = "Skitterling Exterminator", npcID = 216051, questID = 81713, zone = 1, x = 35.4, y = 62.8},
    {name = "Umbral Weaver", npcID = 216052, questID = 81714, zone = 1, x = 59.2, y = 78.4},
    {name = "Abyssal Ravager", npcID = 216053, questID = 81715, zone = 1, x = 46.8, y = 36.2},
    {name = "Dreadful Harvester", npcID = 216054, questID = 81716, zone = 1, x = 52.6, y = 67.8},
    {name = "Maddening Mutant", npcID = 216055, questID = 81717, zone = 1, x = 61.4, y = 42.6},
    
    -- Hallowfall (zone 2, mapID 2215)
    {name = "Croakit", npcID = 214757, questID = 81653, zone = 2, x = 48.8, y = 26.4},
    {name = "Deathtide", npcID = 221753, questID = 81880, zone = 2, x = 56.2, y = 68.8},
    {name = "Grimslice", npcID = 221551, questID = 81761, zone = 2, x = 64.4, y = 45.2},
    {name = "Horror of the Shallows", npcID = 221668, questID = 81836, zone = 2, x = 32.6, y = 54.8},
    {name = "Lytfang the Lost", npcID = 221534, questID = 81756, zone = 2, x = 41.2, y = 71.6},
    {name = "Murkspike", npcID = 221179, questID = 81701, zone = 2, x = 58.8, y = 38.4},
    {name = "Moth'ethk", npcID = 206514, questID = 82557, zone = 2, x = 66.4, y = 59.2},
    {name = "Radiant Glowmoth", npcID = 207802, questID = 81791, zone = 2, x = 52.6, y = 48.8},
    {name = "Sir Alastair Purefire", npcID = 218458, questID = 81853, zone = 2, x = 44.8, y = 35.6},
    {name = "Spreading the Light", npcID = 218452, questID = 81849, zone = 2, x = 38.4, y = 42.2},
    {name = "Toadstomper", npcID = 221786, questID = 81881, zone = 2, x = 61.2, y = 52.8},
    {name = "Deathpetal", npcID = 221690, questID = 81843, zone = 2, x = 49.6, y = 64.4},
    {name = "Aetherius", npcID = 207803, questID = 81792, zone = 2, x = 55.8, y = 41.6},
    {name = "Finclaw Bloodtide", npcID = 221648, questID = 81835, zone = 2, x = 36.2, y = 58.4},
    {name = "Beledar's Spawn", npcID = 207802, questID = 81763, zone = 2, x = 53.4, y = 31.8},
    
    -- Isle of Dorn (zone 3, mapID 2248)
    {name = "Bloodmaw", npcID = 218268, questID = 81893, zone = 3, x = 48.6, y = 68.2},
    {name = "Clawbreaker", npcID = 218269, questID = 81894, zone = 3, x = 62.4, y = 45.8},
    {name = "Deepflayer Broodmother", npcID = 218270, questID = 81895, zone = 3, x = 57.2, y = 82.4},
    {name = "Escaped Cutthroat", npcID = 218271, questID = 81896, zone = 3, x = 38.8, y = 54.6},
    {name = "Flamewrath", npcID = 218272, questID = 81897, zone = 3, x = 66.2, y = 38.8},
    {name = "Hungering Shimmerfin", npcID = 218273, questID = 81898, zone = 3, x = 52.4, y = 62.6},
    {name = "Kronolith, Might of the Mountain", npcID = 218274, questID = 81899, zone = 3, x = 44.6, y = 76.4},
    {name = "Plaguehart", npcID = 218275, questID = 81900, zone = 3, x = 71.8, y = 48.2},
    {name = "Rustfang", npcID = 218276, questID = 81901, zone = 3, x = 36.4, y = 42.8},
    {name = "Springbubble", npcID = 218277, questID = 81902, zone = 3, x = 59.6, y = 51.4},
    {name = "Sunscorched Behemoth", npcID = 218278, questID = 81903, zone = 3, x = 48.2, y = 35.6},
    {name = "Tempest Lord Incarnus", npcID = 218279, questID = 81904, zone = 3, x = 54.8, y = 72.8},
    {name = "Thornbite", npcID = 218280, questID = 81905, zone = 3, x = 41.2, y = 58.6},
    {name = "Troglofang", npcID = 218281, questID = 81906, zone = 3, x = 67.4, y = 62.2},
    {name = "Warphorn", npcID = 218282, questID = 81907, zone = 3, x = 33.6, y = 68.4},
    
    -- Ringing Deeps (zone 4, mapID 2214)
    {name = "Automaton Machinist", npcID = 218283, questID = 81908, zone = 4, x = 48.4, y = 32.6},
    {name = "Candlelit Lashrat", npcID = 218284, questID = 81909, zone = 4, x = 62.8, y = 58.4},
    {name = "Deeps-Keeper Girm", npcID = 218285, questID = 81910, zone = 4, x = 54.6, y = 71.2},
    {name = "Kelpmire", npcID = 218286, questID = 81911, zone = 4, x = 41.2, y = 46.8},
    {name = "Rampaging Blight", npcID = 218287, questID = 81912, zone = 4, x = 68.4, y = 39.6},
    {name = "Spore-infused Shalewing", npcID = 218288, questID = 81913, zone = 4, x = 36.8, y = 64.2},
    {name = "Terror of the Forge", npcID = 218289, questID = 81914, zone = 4, x = 57.2, y = 48.8},
    {name = "The Ringing Death", npcID = 218290, questID = 81915, zone = 4, x = 44.6, y = 82.4},
    {name = "Charmonger", npcID = 218291, questID = 81916, zone = 4, x = 71.8, y = 54.6},
    {name = "Coalesced Monstrosity", npcID = 218292, questID = 81917, zone = 4, x = 33.4, y = 38.2},
    {name = "Disturbed Earthgorger", npcID = 218293, questID = 81918, zone = 4, x = 66.2, y = 68.8},
    {name = "Deepflayer Nest-Guardian", npcID = 218294, questID = 81919, zone = 4, x = 52.8, y = 42.4},
    {name = "King Splash", npcID = 218295, questID = 81920, zone = 4, x = 38.6, y = 76.6},
    {name = "Lurker of the Deeps", npcID = 218296, questID = 81921, zone = 4, x = 61.4, y = 35.8},
    {name = "Torq", npcID = 218297, questID = 81922, zone = 4, x = 46.2, y = 59.2},
    {name = "Zilthara", npcID = 218298, questID = 81923, zone = 4, x = 58.8, y = 81.6}
}

TMH.Data.RareZones = {
    [1] = {name = "Azj-Kahet", zoneID = 2255},
    [2] = {name = "Hallowfall", zoneID = 2215},
    [3] = {name = "Isle of Dorn", zoneID = 2248},
    [4] = {name = "The Ringing Deeps", zoneID = 2214}
}

-- ============================================================================
-- CHARACTER STATS DATA
-- ============================================================================
TMH.Data.CharacterStats = {
    primary = {
        {id = 29, key = "versatility", name = "Versatility", enabled = true, sortOrder = 1},  -- CR_VERSATILITY_DAMAGE_DONE
        {id = 9, key = "crit", name = "Crit", enabled = true, sortOrder = 2},                 -- CR_CRIT_MELEE (unified in modern WoW)
        {id = 18, key = "haste", name = "Haste", enabled = true, sortOrder = 3},              -- CR_HASTE_MELEE
        {id = 26, key = "mastery", name = "Mastery", enabled = true, sortOrder = 4}           -- CR_MASTERY
    },
    secondary = {
        {id = 20, key = "speed", name = "Speed", enabled = true, sortOrder = 5},              -- CR_SPEED
        {id = 30, key = "leech", name = "Leech", enabled = true, sortOrder = 6},              -- CR_LIFESTEAL
        {id = 19, key = "avoidance", name = "Avoidance", enabled = true, sortOrder = 7}       -- CR_AVOIDANCE
    },
    equipment = {
        {key = "durability", name = "Durability", enabled = true, sortOrder = 8}
    }
}
