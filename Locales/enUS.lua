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
    L["class"] = "Class"
    L["classFilter"] = "Classes shown"
    L["faction"] = "Faction"
    L["realm"] = "Realm"
    L["guild"] = "Guild"
    L["gearScore"] = "Gear Score"
    L["lastPlayed"] = "Last played"
end
