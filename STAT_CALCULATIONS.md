# Enhanced Character Stats Calculations

## Overview
Added sophisticated stat calculation helper functions based on Blizzard's `PaperDollFrame.lua` implementation patterns. This provides more accurate stat calculations and enhanced tooltips for the Character Stats module.

## New Features

### StatCalculations.lua Module
A new helper module that provides accurate stat calculations following Blizzard's patterns:

#### Supported Stats:
- **Versatility** - Shows both damage bonus and damage taken reduction
- **Critical Strike** - Handles melee, ranged, and spell crit properly
- **Haste** - Includes class-specific tooltips and negative value handling
- **Mastery** - Shows mastery spells and specialization info
- **Speed** - Movement speed increases
- **Leech** - Life steal percentage  
- **Avoidance** - AoE damage reduction

#### Key Functions:
- `THH.StatCalculations:CalculateStat(statId)` - Main calculation dispatcher
- `THH.StatCalculations:FormatStatValue(statData, precision)` - Proper formatting
- `THH.StatCalculations:GetStatColor(statData, baseColor)` - Color handling for special cases

### Enhanced Character Stats Module
Updated the Character Stats module to use the new calculation system:

#### Improvements:
- **Accurate Calculations** - Uses Blizzard's exact formulas instead of simple API calls
- **Enhanced Tooltips** - Detailed breakdowns with additional information
- **Special Handling** - Proper handling of edge cases like negative haste in PvP
- **Timerunning Support** - Handles Timerunning characters where stats come from auras

#### Tooltip Features:
- **Versatility**: Shows separate damage bonus and damage taken reduction values
- **Critical Strike**: Displays melee, ranged, and spell crit if they differ
- **Haste**: Includes class-specific tooltip information
- **Mastery**: Lists mastery spells for the current specialization
- **All Stats**: Shows rating values and bonus calculations

## Technical Implementation

### Based on Blizzard Code
The implementation follows patterns from Blizzard's `PaperDollFrame.lua`:
- Uses `GetSecondaryBonus()` helper for proper bonus calculations
- Handles Timerunning characters with aura-based bonuses
- Accounts for PvP gear stat rules
- Proper school-based spell calculations

### API Compatibility
- Uses modern API functions where available
- Provides fallbacks for older API patterns
- Handles cases where certain APIs might not be available

### Performance Considerations
- Calculations are cached within the stat data structure
- Only recalculates when stats actually change
- Efficient tooltip generation with proper cleanup

## Usage

The enhanced system is automatically used by the Character Stats module. No configuration changes are needed - existing settings continue to work as before.

### For Developers
To use the stat calculations in other modules:

```lua
-- Get comprehensive stat data
local statData = THH.StatCalculations:CalculateStat(29) -- Versatility

-- Access calculated values
print("Versatility damage bonus:", statData.damageBonus)
print("Versatility damage reduction:", statData.damageTakenReduction)
print("Rating value:", statData.rating)

-- Format for display
local displayText = THH.StatCalculations:FormatStatValue(statData, 2)

-- Get appropriate color
local color = THH.StatCalculations:GetStatColor(statData, baseColor)
```

## Files Modified

### New Files:
- `modules/StatCalculations.lua` - Core stat calculation helper

### Modified Files:
- `modules/CharacterStatsModule.lua` - Updated to use new calculations and tooltips
- `TamukosTwwHelper.toc` - Added StatCalculations.lua to load order

## Benefits

1. **Accuracy** - Matches Blizzard's exact calculations
2. **Detail** - Rich tooltips with comprehensive information
3. **Compatibility** - Handles edge cases and special character types
4. **Maintainability** - Centralized calculation logic
5. **Extensibility** - Easy to add support for additional stats

The implementation provides a solid foundation for accurate character stat display that matches what players see in the default character panel, while offering enhanced information for power users.