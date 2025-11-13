local addonName, THH = ...

--[[
===============================================================================
STAT CALCULATIONS HELPER
===============================================================================
Helper functions for calculating character stats correctly, based on Blizzard's
PaperDollFrame.lua implementation patterns.

Provides proper stat calculation functions that handle:
- Combat rating to percentage conversions
- Special cases for different stats
- Timerunning and PvP stat rules
- Proper secondary stat bonus calculations

Based on Blizzard's PaperDollFrame.lua from wow-ui-source repository.

Author: Tamuko
Version: 1.0
===============================================================================
--]]

THH.StatCalculations = {}

-- Constants from Blizzard's implementation
local MAX_SPELL_SCHOOLS = 7

-- Helper function from Blizzard's PaperDollFrame.lua
-- For Legion Remix Timerunners, secondary stat bonuses all come from auras not actual stats
-- BonusCoeff is only from mastery, all other call sites should be 1
local function GetSecondaryBonus(rating, base, bonusCoeff)
    -- For Legion Remix Timerunners, secondary stat bonuses all come from auras not actual stats
    -- BonusCoeff is only from mastery, all other call sites where we don't use this
    -- PlayerGetTimerunningSeasonID() returns non-nil for timerunning characters
    if PlayerGetTimerunningSeasonID and PlayerGetTimerunningSeasonID() then
        return base
    end
    if not bonusCoeff then
        bonusCoeff = 1
    end
    return (GetCombatRatingBonus(rating) * bonusCoeff)
end

--[[
    Versatility Calculation
    Based on PaperDollFrame_SetVersatility()
--]]
function THH.StatCalculations:GetVersatility()
    local versatility = GetCombatRating(29) -- CR_VERSATILITY_DAMAGE_DONE
    local versatilityDamageBonus = GetCombatRatingBonus(29) + (GetVersatilityBonus and GetVersatilityBonus(29) or 0)
    local versatilityDamageTakenReduction = GetCombatRatingBonus(31) + (GetVersatilityBonus and GetVersatilityBonus(31) or 0) -- CR_VERSATILITY_DAMAGE_TAKEN
    
    return {
        rating = versatility,
        damageBonus = versatilityDamageBonus,
        damageTakenReduction = versatilityDamageTakenReduction,
        displayValue = versatilityDamageBonus,
        tooltip = string.format("Versatility: +%.2f%% damage, -%.2f%% damage taken (%s rating)", 
                               versatilityDamageBonus, versatilityDamageTakenReduction, BreakUpLargeNumbers(versatility))
    }
end

--[[
    Critical Strike Calculation
    Based on PaperDollFrame_SetCritChance()
--]]
function THH.StatCalculations:GetCriticalStrike()
    local rating = 9 -- CR_CRIT_MELEE (unified in modern WoW)
    local spellCrit, rangedCrit, meleeCrit
    local critChance
    
    -- Get different types of crit chance
    spellCrit = GetSpellCritChance() or 0    -- Spell crit (no school parameter in modern API)
    rangedCrit = GetRangedCritChance() or 0  -- Ranged crit
    meleeCrit = GetCritChance() or 0         -- Melee crit
    
    -- Use melee crit as the primary display value (most common)
    critChance = meleeCrit
    
    local extraCritChance = GetSecondaryBonus(rating, critChance)
    local extraCritRating = GetCombatRating(rating)
    
    return {
        rating = extraCritRating,
        percentage = critChance,
        bonus = extraCritChance,
        displayValue = critChance,
        spellCrit = spellCrit,
        rangedCrit = rangedCrit,
        meleeCrit = meleeCrit,
        tooltip = string.format("Critical Strike: %.2f%% (%s rating, +%.2f%% from rating)", 
                               critChance, BreakUpLargeNumbers(extraCritRating), extraCritChance)
    }
end

--[[
    Haste Calculation
    Based on PaperDollFrame_SetHaste()
--]]
function THH.StatCalculations:GetHaste()
    local haste = GetHaste()
    local rating = 18 -- CR_HASTE_MELEE
    local hasteRating = GetCombatRating(rating)
    local hasteBonus = GetSecondaryBonus(rating, haste)
    
    -- Check for negative haste in PvP
    local hasteFormatString = "%s"
    if haste < 0 and not (GetPVPGearStatRules and GetPVPGearStatRules()) then
        hasteFormatString = "|cffff2020%s|r" -- Red color for negative
    end
    
    local _, class = UnitClass("player")
    local classTooltip = _G["STAT_HASTE_" .. class .. "_TOOLTIP"] or "Increases attack, cast and movement speed."
    
    return {
        rating = hasteRating,
        percentage = haste,
        bonus = hasteBonus,
        displayValue = haste,
        formatString = hasteFormatString,
        tooltip = string.format("Haste: " .. hasteFormatString .. " (%s rating, +%.2f%% from rating)", 
                               string.format("%.2f%%", haste), BreakUpLargeNumbers(hasteRating), hasteBonus),
        classTooltip = classTooltip
    }
end

--[[
    Mastery Calculation
    Based on PaperDollFrame_SetMastery() and Mastery_OnEnter()
--]]
function THH.StatCalculations:GetMastery()
    local mastery, bonusCoeff = GetMasteryEffect()
    local masteryBonus = GetSecondaryBonus(26, mastery, bonusCoeff) -- CR_MASTERY
    local masteryRating = GetCombatRating(26)
    
    local primaryTalentTree = C_SpecializationInfo.GetSpecialization()
    local masterySpells = {}
    local hasValidSpec = false
    
    if primaryTalentTree then
        masterySpells = C_SpecializationInfo.GetSpecializationMasterySpells(primaryTalentTree)
        hasValidSpec = true
    end
    
    return {
        rating = masteryRating,
        mastery = mastery,
        bonusCoeff = bonusCoeff,
        bonus = masteryBonus,
        displayValue = mastery,
        masterySpells = masterySpells,
        hasValidSpec = hasValidSpec,
        tooltip = string.format("Mastery: %.2f%% (%s rating, +%.2f%% from rating)", 
                               mastery, BreakUpLargeNumbers(masteryRating), masteryBonus)
    }
end

--[[
    Speed Calculation
    Based on PaperDollFrame_SetSpeed()
--]]
function THH.StatCalculations:GetSpeed()
    local speed = GetSpeed()
    local speedRating = GetCombatRating(20) -- CR_SPEED
    local speedBonus = GetCombatRatingBonus(20)
    
    return {
        rating = speedRating,
        percentage = speed,
        bonus = speedBonus,
        displayValue = speed,
        tooltip = string.format("Speed: %.2f%% (%s rating, +%.2f%% from rating)", 
                               speed, BreakUpLargeNumbers(speedRating), speedBonus)
    }
end

--[[
    Leech (Lifesteal) Calculation
    Based on PaperDollFrame_SetLifesteal()
--]]
function THH.StatCalculations:GetLeech()
    local lifesteal = GetLifesteal()
    local rating = GetCombatRating(30) -- CR_LIFESTEAL
    local bonus = GetCombatRatingBonus(30)
    
    return {
        rating = rating,
        percentage = lifesteal,
        bonus = bonus,
        displayValue = lifesteal,
        tooltip = string.format("Leech: %.2f%% (%s rating, +%.2f%% from rating)", 
                               lifesteal, BreakUpLargeNumbers(rating), bonus)
    }
end

--[[
    Avoidance Calculation
    Based on PaperDollFrame_SetAvoidance()
--]]
function THH.StatCalculations:GetAvoidance()
    local avoidance = GetAvoidance()
    local rating = GetCombatRating(19) -- CR_AVOIDANCE
    local bonus = GetCombatRatingBonus(19)
    
    return {
        rating = rating,
        percentage = avoidance,
        bonus = bonus,
        displayValue = avoidance,
        tooltip = string.format("Avoidance: %.2f%% (%s rating, +%.2f%% from rating)", 
                               avoidance, BreakUpLargeNumbers(rating), bonus)
    }
end

--[[
    Stat calculation dispatcher
    Maps stat IDs to their appropriate calculation functions
--]]
local statCalculators = {
    [29] = function(self) return self:GetVersatility() end,     -- CR_VERSATILITY_DAMAGE_DONE
    [9] = function(self) return self:GetCriticalStrike() end,   -- CR_CRIT_MELEE
    [18] = function(self) return self:GetHaste() end,           -- CR_HASTE_MELEE
    [26] = function(self) return self:GetMastery() end,         -- CR_MASTERY
    [20] = function(self) return self:GetSpeed() end,           -- CR_SPEED
    [30] = function(self) return self:GetLeech() end,           -- CR_LIFESTEAL
    [19] = function(self) return self:GetAvoidance() end        -- CR_AVOIDANCE
}

--[[
    Generic stat calculation function
    Returns comprehensive stat information for any supported stat
--]]
function THH.StatCalculations:CalculateStat(statId)
    local calculator = statCalculators[statId]
    if calculator then
        return calculator(self)
    else
        -- Fallback to basic calculation for unsupported stats
        local rating = GetCombatRating(statId)
        local bonus = GetCombatRatingBonus(statId)
        return {
            rating = rating,
            percentage = bonus,
            bonus = bonus,
            displayValue = bonus,
            tooltip = string.format("Stat %d: %.2f%% (%s rating)", 
                                   statId, bonus, BreakUpLargeNumbers(rating))
        }
    end
end

--[[
    Format stat value for display
    Handles special formatting cases like negative values, percentages, etc.
--]]
function THH.StatCalculations:FormatStatValue(statData, precision)
    precision = precision or 2
    local value = statData.displayValue
    
    if statData.formatString then
        return string.format(statData.formatString, string.format("%." .. precision .. "f%%", value))
    else
        return string.format("%." .. precision .. "f%%", value)
    end
end

--[[
    Get color for stat value
    Returns appropriate color based on stat value and conditions
--]]
function THH.StatCalculations:GetStatColor(statData, baseColor)
    -- Check for negative values (like haste in PvP)
    if statData.displayValue < 0 and not (GetPVPGearStatRules and GetPVPGearStatRules()) then
        return {r = 1.0, g = 0.125, b = 0.125, a = 0.8} -- Red for negative
    end
    
    -- Use base color for normal values
    return baseColor
end