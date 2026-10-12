local addonName, TMH = ...

-- Data configuration file for Tamuko's Midnight Helper
-- Contains all databases, quest IDs, currency IDs, and tracking configurations
-- Modules should reference this data instead of maintaining their own copies
--
-- Midnight (12.1) Season 2. IDs were checked against the game's own data tables
-- (build 12.1.0.69933 via wago.tools: UiMap, MapChallengeMode, CurrencyTypes,
-- Faction, AreaPOI, QuestLabel, QuestV2CliTask, Vignette) and cross-checked with
-- other maintained addons (SavedInstances, WeeklyRewards, Midnight-Routine,
-- HandyNotes: Midnight). Entries confirmed by only one source say so in a comment.

TMH.Data = {}

-- ============================================================================
-- ZONE DATA
-- ============================================================================
-- Map IDs and zone names for content tracking
-- Used for auto-visibility and zone detection
TMH.Data.AutoVisibilityZones = {
    -- Display name for the tracked zones (used in UI)
    displayName = "Quel'Thalas",
    -- Root continent map IDs to track
    continentIDs = {
        2537, -- Quel'Thalas (Midnight continent)
    },
    -- Specific zone map IDs to track
    zoneIDs = {
        2395, -- Eversong Woods
        2393, -- Silvermoon City
        2437, -- Zul'Aman
        2536, -- Atal'Aman
        2413, -- Harandar
        2405, -- Voidstorm
        2444, -- Slayer's Rise
        2599, -- Val
        2600, -- Naigtal
        2424, -- Isle of Quel'Danas
        2541, -- Arcantina
        2512, -- The Coiled Isle (Season 2)
        2509, -- Vaults of Atal'Utek (Season 2)
    },
    -- Zone names to match (fallback if map ID check doesn't work)
    zoneNames = {
        ["Quel'Thalas"] = true,
        ["Eversong Woods"] = true,
        ["Silvermoon City"] = true,
        ["Zul'Aman"] = true,
        ["Harandar"] = true,
        ["Voidstorm"] = true,
        ["Isle of Quel'Danas"] = true,
        ["The Coiled Isle"] = true,
    }
}

-- ============================================================================
-- SLASH COMMANDS
-- ============================================================================
-- Configure slash commands for the addon (no spaces: WoW slash commands are one word)
TMH.Data.SlashCommands = {
    main = {
        "/tmh",              -- Primary short command
        "/tamukosmidnight",  -- Secondary full name command
    },
    config = {
        "/tmhconfig",        -- Direct config command (/tmh config works too)
    }
}

-- ============================================================================
-- EVENT TIMERS
-- ============================================================================
-- Start and end times come from the game's event scheduler (C_EventScheduler),
-- the same data as the map's Events list, so no per-region epochs are needed.
-- These entries group the scheduler's map POIs into named events and give each
-- a setting toggle and color. Events not listed here still show under "Other".
TMH.Data.Timers = {
    soiree = {
        name = "Saltheril's Soiree",
        poiIDs = {8600},
        sortOrder = 1,
    },
    stormarion = {
        name = "Stormarion Assault",
        poiIDs = {8419, 8421, 8422},
        sortOrder = 2,
    },
    abundance = {
        name = "Abundance",
        poiIDs = {8415, 8416, 8417, 8418, 8525, 8526, 8527, 8528, 8671, 8672, 8675, 8676},
        sortOrder = 3,
    },
    legends = {
        name = "Legends of the Haranir",
        poiIDs = {8423, 8463},
        sortOrder = 4,
    },
    voidAssaults = {
        name = "Void Assaults",
        poiIDs = {8697, 8698},
        sortOrder = 5,
    },
    curseSurge = {
        name = "Curse Surge",      -- Season 2, The Coiled Isle
        poiIDs = {8936, 8937, 8938, 8939, 8940},
        sortOrder = 6,
    },
    nymrissa = {
        name = "Lair: Nymrissa Wavecaller",   -- Season 2, The Coiled Isle
        poiIDs = {8896},
        sortOrder = 7,
    },
}

-- ============================================================================
-- DELVES DATA
-- ============================================================================
-- Delves are read from the game per zone (C_AreaPoiInfo.GetDelvesForMap), so new
-- delves appear automatically. List the zones to scan with a short label.
TMH.Data.DelveZones = {
    [1] = {name = "Eversong Woods", zoneID = 2395, abbr = "EW"},
    [2] = {name = "Silvermoon City", zoneID = 2393, abbr = "SMC"},
    [3] = {name = "Zul'Aman", zoneID = 2437, abbr = "ZA"},
    [4] = {name = "Harandar", zoneID = 2413, abbr = "Har"},
    [5] = {name = "Voidstorm", zoneID = 2405, abbr = "VS"},
    [6] = {name = "Isle of Quel'Danas", zoneID = 2424, abbr = "IQD"},
    [7] = {name = "The Coiled Isle", zoneID = 2512, abbr = "Coil"},
    [8] = {name = "Vaults of Atal'Utek", zoneID = 2509, abbr = "Vaults"},
}

-- ============================================================================
-- FACTION DATA
-- ============================================================================
-- major: renown factions (C_MajorFactions), minor: friendship factions
TMH.Data.Factions = {
    major = {
        {id = 2710, name = "Silvermoon Court", color = TMH.Config:GetColorTable("modules", "silvermoon_court")},
        {id = 2696, name = "Amani Tribe", color = TMH.Config:GetColorTable("modules", "amani_tribe")},
        {id = 2704, name = "Hara'ti", color = TMH.Config:GetColorTable("modules", "harati")},
        {id = 2699, name = "The Singularity", color = TMH.Config:GetColorTable("modules", "singularity")},
        {id = 2772, name = "Zul'jarra's Forces", color = TMH.Config:GetColorTable("modules", "zuljarra")},          -- Season 2
        {id = 2796, name = "Delves: Season 2", color = TMH.Config:GetColorTable("modules", "delves_season")},
        {id = 2792, name = "Ritual Sites", color = TMH.Config:GetColorTable("modules", "ritual_sites")},
        {id = 2808, name = "Preyhunter's Journey", color = TMH.Config:GetColorTable("modules", "preyhunter")},
    },
    minor = {
        {id = 2773, name = "Captain Tokka", color = TMH.Config:GetColorTable("modules", "captain_tokka")},          -- Season 2
    }
}

-- ============================================================================
-- CURRENCY DATA
-- ============================================================================
TMH.Data.Currency = {
    -- Crests (compact bar) - Season 2 Mistcrests
    crests = {
        name = "Crests",
        items = {
            {id = 3442, name = "Adventurer", color = TMH.Config:GetColorTable("modules", "crest_adventurer")},
            {id = 3443, name = "Veteran", color = TMH.Config:GetColorTable("modules", "crest_veteran")},
            {id = 3444, name = "Champion", color = TMH.Config:GetColorTable("modules", "crest_champion")},
            {id = 3445, name = "Hero", color = TMH.Config:GetColorTable("modules", "crest_hero")},
            {id = 3446, name = "Myth", color = TMH.Config:GetColorTable("modules", "crest_myth")}
        },
        sortOrder = 1
    },

    -- PvP Currencies (compact bar)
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
        -- Essential (enabled by default)
        {id = 3028, name = "Restored Coffer Key", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "coffer_key"), enabled = true, sortOrder = 3},
        {id = 3310, name = "Coffer Key Shards", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "shard"), enabled = true},
        {id = 3316, name = "Voidlight Marl", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "voidlight_marl"), enabled = true},
        {id = 3465, name = "Venomblight Manaflux", type = "currency", category = "Essential", color = TMH.Config:GetColorTable("modules", "manaflux"), enabled = true},  -- Season 2
        {id = 274476, name = "Spark of Tides", type = "item", category = "Essential", color = TMH.Config:GetColorTable("modules", "spark"), enabled = true},          -- Season 2 crafting spark

        -- Optional
        {id = 2803, name = "Undercoin", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "undercoin"), enabled = false},
        {id = 3356, name = "Untainted Mana-Crystals", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "mana_crystals"), enabled = false},
        {id = 3376, name = "Shard of Dundun", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "dundun"), enabled = false},
        {id = 3418, name = "Nebulous Voidcore", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "voidcore"), enabled = false},
        {id = 3448, name = "Corrosive Coin", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "corrosive_coin"), enabled = false},  -- Season 2
        {id = 273000, name = "Corrosive Soul", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "corrosive_coin"), enabled = false},     -- Season 2
        {id = 3405, name = "Field Accolade", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "accolade"), enabled = false},
        {id = 3392, name = "Remnant of Anguish", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "anguish"), enabled = false},
        {id = 3319, name = "Twilight's Blade Insignia", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "insignia"), enabled = false},
        {id = 3379, name = "Brimming Arcana", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "arcana"), enabled = false},
        {id = 3377, name = "Unalloyed Abundance", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "abundance"), enabled = false},
        {id = 3400, name = "Uncontaminated Void Sample", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "void_sample"), enabled = false},
        {id = 3373, name = "Angler Pearls", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "pearls"), enabled = false},
        {id = 3393, name = "Illusionary Coin", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "illusionary_coin"), enabled = false},
        {id = 3352, name = "Party Favor", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "party_favor"), enabled = false},
        {id = 2123, name = "Bloody Tokens", type = "currency", category = "Optional", color = TMH.Config:GetColorTable("modules", "bloody_tokens"), enabled = false},
        {id = 137642, name = "Mark of Honor", type = "item", category = "Optional", color = TMH.Config:GetColorTable("modules", "mark_of_honor"), enabled = false}
    }
}

-- ============================================================================
-- WEEKLY QUESTS DATA
-- ============================================================================
-- questIDs: any of these counts; required: how many must be done (showProgress shows X/Y)
TMH.Data.WeeklyQuests = {
    -- "Midnight: <activity>" weekly quest (Unity Against the Void). The game offers
    -- one of these per week; QuestLabel 6072 in the game data lists all of them.
    unity = {
        name = "Midnight Weekly",
        questIDs = {93766, 93767, 93769, 93889, 93890, 93891, 93892, 93909, 93910, 93911, 93912, 93913, 94457, 95842, 95843, 96727, 98232},
        required = 1,
        showProgress = false,
        sortOrder = 1,
        color = TMH.Config:GetColorTable("modules", "unity_weekly"),
        questNames = {
            [93766] = "World Quests", [93767] = "Arcantina", [93769] = "Housing",
            [93889] = "Saltheril's Soiree", [93890] = "Abundance", [93891] = "Legends of the Haranir",
            [93892] = "Stormarion Assault", [93909] = "Delves", [93910] = "Prey", [93911] = "Dungeons",
            [93912] = "Raid", [93913] = "World Boss", [94457] = "Battlegrounds", [95842] = "Void Assaults",
            [95843] = "Ritual Sites", [96727] = "Offworld Showdowns", [98232] = "Vaults of Atal'Utek",
        },
    },

    -- Weekly dungeon quest (QuestLabel 4887); 98220 = Altar of Fangs (Season 2)
    weeklyDungeon = {
        name = "Weekly Dungeon",
        questIDs = {93751, 93752, 93753, 93754, 93755, 93756, 93757, 93758, 98220},
        required = 1,
        showProgress = false,
        sortOrder = 2,
        color = TMH.Config:GetColorTable("modules", "dungeon_weekly"),
    },

    specialAssignment = {
        name = "Special Assignments",
        questIDs = {91390, 91796, 92063, 92139, 92145, 93013, 93244, 93438,
                    95918, 95921, 95922},  -- last three: Season 2 (The Coiled Isle)
        required = 2,
        showProgress = true,
        sortOrder = 3,
        color = TMH.Config:GetColorTable("modules", "archives"),
    },

    worldBoss = {
        name = "World Boss",
        questIDs = {92560, 92123, 92034, 92636},
        required = 1,
        showProgress = false,
        sortOrder = 4,
        color = TMH.Config:GetColorTable("modules", "world_boss"),
        bossNames = {
            [92560] = "Lu'ashal",
            [92123] = "Cragpine",
            [92034] = "Thorm'belan",
            [92636] = "Predaxas",
        }
    },

    nymrissa = {
        name = "Lair: Nymrissa Wavecaller",   -- Season 2 world boss
        questIDs = {97128},
        required = 1,
        showProgress = false,
        sortOrder = 5,
        color = TMH.Config:GetColorTable("modules", "world_boss"),
    },

    purgingVaults = {
        name = "Purging the Vaults",          -- Season 2, Vaults of Atal'Utek
        questIDs = {95520},
        required = 1,
        showProgress = false,
        sortOrder = 6,
        color = TMH.Config:GetColorTable("modules", "coiled_isle"),
    },

    turnBackSurge = {
        name = "Turn Back the Surge",         -- Season 2, Curse Surges
        questIDs = {96995},
        required = 1,
        showProgress = false,
        sortOrder = 7,
        color = TMH.Config:GetColorTable("modules", "coiled_isle"),
    },

    trailingXalatath = {
        name = "Trailing Xal'atath",          -- Season 2
        questIDs = {98172},
        required = 1,
        showProgress = false,
        sortOrder = 8,
        color = TMH.Config:GetColorTable("modules", "coiled_isle"),
    },

    voidShowdown = {
        name = "Void Invasion Showdown",      -- Season 2, Val / Naigtal
        questIDs = {96713, 96714, 96717, 96718},
        required = 1,
        showProgress = false,
        sortOrder = 9,
        color = TMH.Config:GetColorTable("modules", "void_assault"),
    },

    voidAssaults = {
        name = "Void Assaults",
        questIDs = {94385, 94386},            -- Eversong Woods / Zul'Aman
        required = 1,
        showProgress = false,
        sortOrder = 10,
        color = TMH.Config:GetColorTable("modules", "void_assault"),
    },

    soiree = {
        name = "Saltheril's Soiree",
        questIDs = {91966},
        required = 1,
        showProgress = false,
        sortOrder = 11,
        color = TMH.Config:GetColorTable("modules", "soiree"),
    },

    favorOfTheCourt = {
        name = "Favor of the Court",
        questIDs = {89289},
        required = 1,
        showProgress = false,
        sortOrder = 12,
        color = TMH.Config:GetColorTable("modules", "silvermoon_court"),
    },

    fortifyRunestones = {
        name = "Fortify the Runestones",
        questIDs = {90573, 90574, 90575, 90576},
        required = 1,
        showProgress = false,
        sortOrder = 13,
        color = TMH.Config:GetColorTable("modules", "silvermoon_court"),
    },

    abundance = {
        name = "Abundant Offerings",
        questIDs = {89507},
        required = 1,
        showProgress = false,
        sortOrder = 14,
        color = TMH.Config:GetColorTable("modules", "abundance"),
    },

    nightmarishTask = {
        name = "A Nightmarish Task",          -- 3 Nightmare Prey hunts
        questIDs = {94446},
        required = 1,
        showProgress = false,
        sortOrder = 15,
        color = TMH.Config:GetColorTable("modules", "prey"),
    },

    pvpTraining = {
        name = "Early Morning Training",      -- PvP weekly
        questIDs = {94835},
        required = 1,
        showProgress = false,
        sortOrder = 16,
        color = TMH.Config:GetColorTable("modules", "pvp_weekly"),
    },

    pvpSomethingDifferent = {
        name = "Something Different",         -- PvP brawl weekly
        questIDs = {47148},
        required = 1,
        showProgress = false,
        sortOrder = 17,
        color = TMH.Config:GetColorTable("modules", "pvp_weekly"),
    },
}

-- ============================================================================
-- PROFESSIONS DATA
-- ============================================================================
-- Weekly knowledge sources per profession. skillLineID is the base profession
-- (what GetProfessionInfo returns). Each activity:
--   type     = setting group it belongs to (treatise, weekly, drops, dmf)
--   label    = text on the bar
--   questIDs = hidden "done" quests, required = how many of them count as done
-- Treatise and weekly quests: SavedInstances + Midnight-Routine.
-- Crafting drops: WeeklyRewards + Midnight-Routine.
-- Gathering/disenchanting counts: Midnight-Routine only (single source).
TMH.Data.Professions = {
    {
        id = 1, name = "Alchemy", abbr = "AL", skillLineID = 171,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95127}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93690}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93528, 93529}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29506}, required = 1},
        }
    },
    {
        id = 2, name = "Blacksmithing", abbr = "BS", skillLineID = 164,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95128}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93691}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93530, 93531}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29508}, required = 1},
        }
    },
    {
        id = 3, name = "Enchanting", abbr = "EN", skillLineID = 333,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95129}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93697, 93698, 93699}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93532, 93533}, required = 2},
            {type = "drops", label = "Disenchanting", questIDs = {95048, 95049, 95050, 95051, 95052}, required = 5},  -- single source
            {type = "drops", label = "Disenchant Bonus", questIDs = {95053}, required = 1},                          -- single source
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29510}, required = 1},
        }
    },
    {
        id = 4, name = "Engineering", abbr = "EG", skillLineID = 202,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95138}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93692}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93534, 93535}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29511}, required = 1},
        }
    },
    {
        id = 5, name = "Herbalism", abbr = "HB", skillLineID = 182,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95130}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93700, 93701, 93702, 93703, 93704}, required = 1},
            {type = "drops", label = "Gathering", questIDs = {81425, 81426, 81427, 81428, 81429}, required = 5},  -- single source
            {type = "drops", label = "Gathering Bonus", questIDs = {81430}, required = 1},                        -- single source
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29514}, required = 1},
        }
    },
    {
        id = 6, name = "Inscription", abbr = "IS", skillLineID = 773,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95131}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93693}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93536, 93537}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29515}, required = 1},
        }
    },
    {
        id = 7, name = "Jewelcrafting", abbr = "JC", skillLineID = 755,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95133}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93694}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93538, 93539}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29516}, required = 1},
        }
    },
    {
        id = 8, name = "Leatherworking", abbr = "LW", skillLineID = 165,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95134}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93695}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93540, 93541}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29517}, required = 1},
        }
    },
    {
        id = 9, name = "Mining", abbr = "MN", skillLineID = 186,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95135}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93705, 93706, 93707, 93708, 93709}, required = 1},
            {type = "drops", label = "Gathering", questIDs = {88673, 88674, 88675, 88676, 88677}, required = 5},  -- single source
            {type = "drops", label = "Gathering Bonus", questIDs = {88678}, required = 1},                        -- single source
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29518}, required = 1},
        }
    },
    {
        id = 10, name = "Skinning", abbr = "SK", skillLineID = 393,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95136}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93710, 93711, 93712, 93713, 93714}, required = 1},
            {type = "drops", label = "Gathering", questIDs = {88534, 88549, 88536, 88537, 88530}, required = 5},  -- single source
            {type = "drops", label = "Gathering Bonus", questIDs = {88529}, required = 1},                        -- single source
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29519}, required = 1},
        }
    },
    {
        id = 11, name = "Tailoring", abbr = "TL", skillLineID = 197,
        activities = {
            {type = "treatise", label = "Treatise", questIDs = {95137}, required = 1},
            {type = "weekly", label = "Weekly Quest", questIDs = {93696}, required = 1},
            {type = "drops", label = "Drops", questIDs = {93542, 93543}, required = 2},
            {type = "dmf", label = "Darkmoon Faire", questIDs = {29520}, required = 1},
        }
    }
}

-- ============================================================================
-- MYTHIC+ DUNGEON ABBREVIATIONS
-- ============================================================================
-- Challenge map IDs (MapChallengeMode). The module falls back to building an
-- abbreviation from the dungeon name for anything not listed here.
TMH.Data.DungeonAbbreviations = {
    -- Midnight
    [557] = "WRS",     -- Windrunner Spire
    [558] = "MT",      -- Magisters' Terrace
    [559] = "NPX",     -- Nexus-Point Xenas
    [560] = "MC",      -- Maisara Caverns
    [584] = "BV",      -- The Blinding Vale
    [585] = "VSA",     -- Voidscar Arena
    [586] = "DON",     -- Den of Nalorakk
    [587] = "MR",      -- Murder Row
    [588] = "AOF",     -- Altar of Fangs (Season 2)
    -- Returning dungeons (Midnight versions have their own challenge map IDs)
    [583] = "SEAT",    -- Seat of the Triumvirate
    [556] = "POS",     -- Pit of Saron
    [161] = "SR",      -- Skyreach
    [402] = "AA",      -- Algeth'ar Academy
    -- The War Within
    [499] = "PRIORY",  -- Priory of the Sacred Flame
    [500] = "ROOK",    -- The Rookery
    [501] = "SV",      -- The Stonevault
    [502] = "COT",     -- City of Threads
    [503] = "ARAK",    -- Ara-Kara, City of Echoes
    [504] = "DFC",     -- Darkflame Cleft
    [505] = "DAWN",    -- The Dawnbreaker
    [506] = "BREW",    -- Cinderbrew Meadery
    [525] = "FLOOD",   -- Operation: Floodgate
    [542] = "EDA",     -- Eco-Dome Al'dani
}

-- ============================================================================
-- RARES DATA
-- ============================================================================
-- Rares: NPC, kill-tracking quest and the weekly reputation quest, with map coordinates.
-- Source: HandyNotes: Midnight Treasures and Rares (kemayo, 2026-10-03), names and tracking
-- quests cross-checked against the client Vignette table (build 12.1.0.69933).
-- weeklyQuestID = the once-per-week reputation reward; nil where the rare has none.
TMH.Data.Rares = {
    -- Eversong Woods (2395)
    {name = "Bad Zed", npcID = 250841, questID = 92404, weeklyQuestID = 94690, zone = 1, x = 49.0, y = 87.8},
    {name = "Banuran", npcID = 250826, questID = 92403, weeklyQuestID = 94692, zone = 1, x = 56.4, y = 77.6},
    {name = "Bloated Snapdragon", npcID = 250582, questID = 92366, weeklyQuestID = 94685, zone = 1, x = 36.6, y = 64.1},
    {name = "Coralfang", npcID = 250683, questID = 92389, weeklyQuestID = 94687, zone = 1, x = 36.3, y = 36.4},
    {name = "Cre'van", npcID = 250719, questID = 92391, weeklyQuestID = 94686, zone = 1, x = 63.0, y = 48.8},
    {name = "Dame Bloodshed", npcID = 255348, questID = 93561, weeklyQuestID = 94696, zone = 1, x = 45.9, y = 39.0},
    {name = "Duskburn", npcID = 255302, questID = 93550, weeklyQuestID = 94694, zone = 1, x = 42.4, y = 69.1},
    {name = "Harried Hawkstrider", npcID = 246633, questID = 91315, weeklyQuestID = 94682, zone = 1, x = 44.8, y = 78.5},
    {name = "Lady Liminus", npcID = 250754, questID = 92393, weeklyQuestID = 94688, zone = 1, x = 36.6, y = 77.2},
    {name = "Lost Guardian", npcID = 250806, questID = 92399, weeklyQuestID = 94693, zone = 1, x = 59.1, y = 79.2},
    {name = "Malfunctioning Construct", npcID = 255329, questID = 93555, weeklyQuestID = 94695, zone = 1, x = 51.7, y = 46.0},
    {name = "Overfester Hydra", npcID = 240129, questID = 92392, weeklyQuestID = 94684, zone = 1, x = 54.7, y = 60.2},
    {name = "Terrinor", npcID = 250876, questID = 92409, weeklyQuestID = 94689, zone = 1, x = 40.4, y = 85.3},
    {name = "Warden of Weeds", npcID = 246332, questID = 91280, weeklyQuestID = 94681, zone = 1, x = 51.4, y = 75.0},
    {name = "Waverly", npcID = 250780, questID = 92395, weeklyQuestID = 94691, zone = 1, x = 34.8, y = 21.0},
    -- Zul'Aman (2437)
    {name = "Ash'an the Empowered", npcID = 245692, questID = 91073, weeklyQuestID = 94710, zone = 2, x = 45.3, y = 41.7},
    {name = "Depthborn Eelamental", npcID = 242027, questID = 89573, weeklyQuestID = 94708, zone = 2, x = 47.7, y = 20.5},
    {name = "Elder Oaktalon", npcID = 242026, questID = 89572, weeklyQuestID = 94707, zone = 2, x = 33.7, y = 89.0},
    {name = "Lightwood Borer", npcID = 242028, questID = 89575, weeklyQuestID = 94699, zone = 2, x = 28.8, y = 24.5},
    {name = "Mrrlokk", npcID = 245975, questID = 91174, weeklyQuestID = 94700, zone = 2, x = 50.9, y = 65.2},
    {name = "Necrohexxer Raz'ka", npcID = 242023, questID = 89569, weeklyQuestID = 94683, zone = 2, x = 34.4, y = 33.0},
    {name = "Oophaga", npcID = 242032, questID = 89579, weeklyQuestID = 94703, zone = 2, x = 46.5, y = 51.3},
    {name = "Skullcrusher Harak", npcID = 242025, questID = 89571, weeklyQuestID = 94698, zone = 2, x = 51.8, y = 72.9},
    {name = "Spinefrill", npcID = 242031, questID = 89578, weeklyQuestID = 94702, zone = 2, x = 30.6, y = 44.6},
    {name = "The Decaying Diamondback", npcID = 245691, questID = 91072, weeklyQuestID = 94709, zone = 2, x = 46.4, y = 43.4},
    {name = "The Devouring Invader", npcID = 242035, questID = 89583, weeklyQuestID = 94706, zone = 2, x = 39.6, y = 21.0},
    {name = "The Snapping Scourge", npcID = 242024, questID = 89570, weeklyQuestID = 94697, zone = 2, x = 51.9, y = 18.8},
    {name = "Tiny Vermin", npcID = 242033, questID = 89580, weeklyQuestID = 94704, zone = 2, x = 47.8, y = 34.4},
    {name = "Voidtouched Crustacean", npcID = 242034, questID = 89581, weeklyQuestID = 94705, zone = 2, x = 21.5, y = 70.5},
    -- Atal'Aman (2536)
    {name = "Poacher Rav'ik", npcID = 247976, questID = 91634, weeklyQuestID = 94701, zone = 3, x = 82.0, y = 22.0},
    -- Harandar (2413)
    {name = "Ahl'ua'huhi", npcID = 250347, questID = 92193, weeklyQuestID = 94725, zone = 4, x = 39.7, y = 60.7},
    {name = "Annulus the Worldshaker", npcID = 250358, questID = 92194, weeklyQuestID = nil, zone = 4, x = 44.5, y = 16.1},
    {name = "Chironex", npcID = 249844, questID = 92137, weeklyQuestID = 94713, zone = 4, x = 68.0, y = 40.3},
    {name = "Chlorokyll", npcID = 249997, questID = 92161, weeklyQuestID = 94717, zone = 4, x = 64.9, y = 48.1},
    {name = "Dracaena", npcID = 250231, questID = 92176, weeklyQuestID = 94721, zone = 4, x = 40.6, y = 43.0},
    {name = "Ha'kalawe", npcID = 249849, questID = 92142, weeklyQuestID = 94714, zone = 4, x = 67.7, y = 62.3},
    {name = "Mindrot", npcID = 250226, questID = 92172, weeklyQuestID = 94720, zone = 4, x = 46.4, y = 32.8},
    {name = "Oro'ohna", npcID = 250317, questID = 92190, weeklyQuestID = 94723, zone = 4, x = 28.1, y = 81.8},
    {name = "Pterrock", npcID = 250321, questID = 92191, weeklyQuestID = 94724, zone = 4, x = 27.2, y = 70.2},
    {name = "Queen Lashtongue", npcID = 249962, questID = 92154, weeklyQuestID = 94716, zone = 4, x = 59.9, y = 46.8},
    {name = "Rhazul", npcID = 248741, questID = 91832, weeklyQuestID = 94712, zone = 4, x = 51.2, y = 45.3},
    {name = "Serrasa", npcID = 250180, questID = 92170, weeklyQuestID = 94719, zone = 4, x = 56.8, y = 34.2},
    {name = "Stumpy", npcID = 250086, questID = 92168, weeklyQuestID = 94718, zone = 4, x = 65.7, y = 32.8},
    {name = "Tallcap the Truthspreader", npcID = 249902, questID = 92148, weeklyQuestID = 94715, zone = 4, x = 72.6, y = 69.3},
    {name = "Treetop", npcID = 250246, questID = 92183, weeklyQuestID = 94722, zone = 4, x = 36.6, y = 75.2},
    -- Voidstorm (2405)
    {name = "Abysslick", npcID = 248700, questID = 94462, weeklyQuestID = 94750, zone = 5, x = 28.1, y = 65.9},
    {name = "Aeonelle Blackstar", npcID = 256924, questID = 93944, weeklyQuestID = 94751, zone = 5, x = 39.2, y = 63.9},
    {name = "Bane of the Vilebloods", npcID = 256923, questID = 93946, weeklyQuestID = 94732, zone = 5, x = 47.0, y = 80.6},
    {name = "Bilemaw the Gluttonous", npcID = 256770, questID = 93884, weeklyQuestID = 94752, zone = 5, x = 35.5, y = 50.2},
    {name = "Blackcore", npcID = 248823, questID = 94463, weeklyQuestID = 94753, zone = 5, x = 24.7, y = 67.9},
    {name = "Far'thana the Mad", npcID = 256821, questID = 93896, weeklyQuestID = 94755, zone = 5, x = 53.9, y = 62.7},
    {name = "Lotus Darkblossom", npcID = 256925, questID = 93947, weeklyQuestID = 94758, zone = 5, x = 37.9, y = 71.8},
    {name = "Nightbrood", npcID = 245044, questID = 91051, weeklyQuestID = 94759, zone = 5, x = 40.1, y = 41.2},
    {name = "Nullspiral", npcID = 248068, questID = 94460, weeklyQuestID = 94760, zone = 5, x = 29.8, y = 68.0},
    {name = "Queen o' War", npcID = 256926, questID = 93934, weeklyQuestID = 94761, zone = 5, x = 55.7, y = 79.5},
    {name = "Ravengerus", npcID = 256808, questID = 93895, weeklyQuestID = 94763, zone = 5, x = 48.8, y = 53.2},
    {name = "Screammaxa the Matriarch", npcID = 256922, questID = 93966, weeklyQuestID = 94731, zone = 5, x = 43.7, y = 51.5},
    {name = "Sundereth the Caller", npcID = 244272, questID = 90805, weeklyQuestID = 94728, zone = 5, x = 29.5, y = 50.1},
    {name = "Territorial Voidscythe", npcID = 238498, questID = 91050, weeklyQuestID = 94729, zone = 5, x = 34.0, y = 82.2},
    {name = "The Many-Broken", npcID = 248459, questID = 94458, weeklyQuestID = 94764, zone = 5, x = 28.8, y = 70.2},
    {name = "Tremora", npcID = 241443, questID = 91048, weeklyQuestID = 94730, zone = 5, x = 36.3, y = 83.7},
    {name = "Voidseer Orivane", npcID = 248791, questID = 94459, weeklyQuestID = 94765, zone = 5, x = 30.1, y = 69.2},
    -- Slayer's Rise (2444)
    {name = "Eruundi", npcID = 245182, questID = 91047, weeklyQuestID = 94754, zone = 6, x = 41.3, y = 89.8},
    {name = "Gar'chak Skullcleave", npcID = 257231, questID = 94461, weeklyQuestID = 94756, zone = 6, x = 69.7, y = 77.3},
    {name = "Hardin Steellock", npcID = 257199, questID = 94461, weeklyQuestID = 94757, zone = 6, x = 28.5, y = 56.8},
    {name = "Rakshur the Bonegrinder", npcID = 257027, questID = 93953, weeklyQuestID = 94762, zone = 6, x = 46.4, y = 40.9},
    -- Val (2599)
    {name = "Atomus", npcID = 262421, questID = 95940, weeklyQuestID = nil, zone = 7, x = 37.0, y = 76.0},
    {name = "Glacial Broodmother", npcID = 261716, questID = 95559, weeklyQuestID = nil, zone = 7, x = 67.1, y = 41.8},
    {name = "Krilkan", npcID = 264866, questID = 96372, weeklyQuestID = nil, zone = 7, x = 44.0, y = 58.4},
    {name = "Mercilus", npcID = 264865, questID = 96371, weeklyQuestID = nil, zone = 7, x = 49.0, y = 78.0},
    {name = "Nelgothar", npcID = 264869, questID = 96374, weeklyQuestID = nil, zone = 7, x = 33.0, y = 57.0},
    {name = "Opprimius", npcID = 264868, questID = 96373, weeklyQuestID = nil, zone = 7, x = 33.0, y = 42.0},
    {name = "Shadowguard Destroyer", npcID = 265269, questID = 96465, weeklyQuestID = nil, zone = 7, x = 11.0, y = 17.0},
    {name = "Sleet-Rune", npcID = 261965, questID = 95939, weeklyQuestID = nil, zone = 7, x = 54.0, y = 67.0},
    {name = "The Horror Below", npcID = 264870, questID = 96375, weeklyQuestID = nil, zone = 7, x = 23.0, y = 41.0},
    {name = "Xirah", npcID = 264864, questID = 96370, weeklyQuestID = nil, zone = 7, x = 28.0, y = 73.0},
    -- Naigtal (2600)
    {name = "Auredar's Chassis", npcID = 264569, questID = 96316, weeklyQuestID = nil, zone = 8, x = 29.2, y = 63.9},
    {name = "Broxion", npcID = 263950, questID = 96206, weeklyQuestID = nil, zone = 8, x = 45.1, y = 55.5},
    {name = "Indomitable Mk XII", npcID = 264571, questID = 96317, weeklyQuestID = nil, zone = 8, x = 54.6, y = 43.0},
    {name = "Interminable Uarn", npcID = 263947, questID = 96205, weeklyQuestID = nil, zone = 8, x = 39.5, y = 61.0},
    {name = "Lomelith", npcID = 263955, questID = 96208, weeklyQuestID = nil, zone = 8, x = 68.5, y = 62.3},
    {name = "Slaipaan", npcID = 264576, questID = 96320, weeklyQuestID = nil, zone = 8, x = 55.2, y = 62.0},
    {name = "Swalewing Matriarch", npcID = 263954, questID = 96207, weeklyQuestID = nil, zone = 8, x = 77.8, y = 38.4},
    {name = "Voidwarped Sporebat", npcID = 265698, questID = 96566, weeklyQuestID = nil, zone = 8, x = 50.6, y = 47.9},
    {name = "Warbringer Thal'kuur", npcID = 267422, questID = 97014, weeklyQuestID = nil, zone = 8, x = 29.8, y = 19.3},
    {name = "Warp Agent Xi'grivr", npcID = 264574, questID = 96319, weeklyQuestID = nil, zone = 8, x = 70.3, y = 76.3},
    -- Isle of Quel'Danas (2424)
    {name = "Dripping Shadow", npcID = 239864, questID = 95010, weeklyQuestID = nil, zone = 9, x = 37.1, y = 38.3},
    {name = "Tarhu the Ransacker", npcID = 252465, questID = 95011, weeklyQuestID = nil, zone = 9, x = 55.7, y = 29.1},
    -- The Coiled Isle (2512)
    {name = "Big Mon", npcID = 256631, questID = 93829, weeklyQuestID = 98353, zone = 10, x = 70.0, y = 63.4},
    {name = "Coin-Eye Skully", npcID = 257906, questID = 94619, weeklyQuestID = 98352, zone = 10, x = 57.3, y = 66.1},
    {name = "Destra", npcID = 261142, questID = 95452, weeklyQuestID = 98355, zone = 10, x = 52.0, y = 32.3},
    {name = "Farthik the Plunderer", npcID = 264854, questID = 96491, weeklyQuestID = 98344, zone = 10, x = 53.8, y = 72.0},
    {name = "Garsecg", npcID = 258916, questID = 94856, weeklyQuestID = 98350, zone = 10, x = 69.5, y = 44.8},
    {name = "Hisstara", npcID = 265262, questID = 96464, weeklyQuestID = 98348, zone = 10, x = 43.9, y = 50.9},
    {name = "Kari'zah the Forgotten", npcID = 268090, questID = 97122, weeklyQuestID = 98346, zone = 10, x = 24.9, y = 73.5},
    {name = "Lockjaw", npcID = 265237, questID = 96456, weeklyQuestID = 98347, zone = 10, x = 31.6, y = 56.8},
    {name = "Looming Mutagenitor", npcID = 255088, questID = 93718, weeklyQuestID = 96966, zone = 10, x = 26.6, y = 64.9},
    {name = "Malformed Leviathan", npcID = 255087, questID = 93673, weeklyQuestID = 96970, zone = 10, x = 47.0, y = 62.2},
    {name = "Siltmouth", npcID = 268049, questID = 97112, weeklyQuestID = 98345, zone = 10, x = 50.0, y = 69.1},
    {name = "Ss'akrithos", npcID = 258254, questID = 93715, weeklyQuestID = 96968, zone = 10, x = 71.3, y = 31.4},
    {name = "Sss'alik", npcID = 261109, questID = 95447, weeklyQuestID = 98354, zone = 10, x = 57.3, y = 40.5},
    {name = "Vassti", npcID = 257863, questID = 93676, weeklyQuestID = 96967, zone = 10, x = 46.2, y = 27.2},
    {name = "Venom Lancer Ori'kassi", npcID = 255927, questID = 93722, weeklyQuestID = 96969, zone = 10, x = 67.2, y = 77.5},
}

TMH.Data.RareZones = {
    [1] = {name = "Eversong Woods", zoneID = 2395},
    [2] = {name = "Zul'Aman", zoneID = 2437},
    [3] = {name = "Atal'Aman", zoneID = 2536},
    [4] = {name = "Harandar", zoneID = 2413},
    [5] = {name = "Voidstorm", zoneID = 2405},
    [6] = {name = "Slayer's Rise", zoneID = 2444},
    [7] = {name = "Val", zoneID = 2599},
    [8] = {name = "Naigtal", zoneID = 2600},
    [9] = {name = "Isle of Quel'Danas", zoneID = 2424},
    [10] = {name = "The Coiled Isle", zoneID = 2512},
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
