local L = LibStub("AceLocale-3.0"):NewLocale("HelloWorld", "enUS", true)
if L then
    L["hello"] = function(name)
        return "Hi, " .. name .. "!"
    end
    L["zoneChanged"] = function(zone)
        return "You have changed the zone! You are now in " .. zone .. "!";
    end
    L["zoneChangedSub"] = function(zone, subzone)
        return "You have changed the zone! You are now in " .. subzone .. " of " .. zone .. "!";
    end

    L["welcomeHome"] = function(name)
        return "Welcome home, " .. name .. "!";
    end

    -- Character Central
    L["characterCentral"] = "Character Central"
    L["minimapTooltip"] = "Click to open the menu, drag to move"
    L["statusNote"] = "Characters appear here after they have logged in once with this addon"
    L["allCharacters"] = "All characters"
    L["noCharacters"] = "No characters found."
    L["noGuild"] = "No guild"
    L["neutral"] = "Neutral"
    L["unknownRealm"] = "Unknown realm"
    L["ruleset"] = "Ruleset"
    L["rulesetRoleplay"] = "Roleplay"
    L["name"] = "Name"
    L["level"] = "Level"
    L["class"] = "Class"
    L["classFilter"] = "Classes shown"
    L["race"] = "Race"
    L["raceFilter"] = "Races shown"
    L["faction"] = "Faction"
    L["realm"] = "Realm"
    L["guild"] = "Guild"
    L["gearScore"] = "Gear Score"
    L["xp"] = "XP"
    L["lastPlayed"] = "Last played"
    L["enableCharCentral"] = "Enable Character Central"
    L["enableCharCentralDesc"] = "Enables / disables the Character Central feature (minimap button and character overview)"
    L["font"] = "Font"
    L["fontDesc"] = "Font used in the Character Central window. Fonts registered with LibSharedMedia from SharedMedia addons are listed as well."
    L["fontDefault"] = "Default"
    L["fontSize"] = "Font size"
    L["fontSizeDesc"] = "Font size used in the Character Central window"
    L["deleteDesc"] = "Remove characters that were deleted in WoW from the Character Central. The character you are currently playing cannot be removed."
    L["character"] = "Character"
    L["deleteCharacter"] = "Delete character"
    L["deleteCharacterDesc"] = "Removes the selected character from the Character Central"
    L["thisCharacter"] = "this character"
    L["deleteConfirm"] = function(name)
        return "Remove " .. name .. " from the Character Central?"
    end
end
