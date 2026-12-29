local L = LibStub("AceLocale-3.0"):NewLocale("HelloWorld", "deDE")
if L then
    L["hello"] = function(name)
        return "Hallo, " .. name .. "!";
    end

    L["zoneChanged"] = function(zone)
        return "Du hast die Zone geändert! Du bist jetzt in " .. zone .. "!";
    end

    L["zoneChangedSub"] = function(zone, subzone)
        return "Du hast die Zone geändert! Du bist jetzt in " .. subzone .. " innerhalb von " .. zone .. "!";
    end

    L["welcomeHome"] = function(name)
        return "Willkommen zu Hause, " .. name .. "!";
    end

    -- Character Central
    L["characterCentral"] = "Charakterzentrale"
    L["minimapTooltip"] = "Klicken für das Menü, ziehen zum Verschieben"
    L["statusNote"] = "Charaktere erscheinen hier, nachdem sie einmal mit diesem Addon eingeloggt waren"
    L["allCharacters"] = "Alle Charaktere"
    L["noCharacters"] = "Keine Charaktere gefunden."
    L["noGuild"] = "Keine Gilde"
    L["neutral"] = "Neutral"
    L["unknownRealm"] = "Unbekannter Server"
    L["ruleset"] = "Regelwerk"
    L["rulesetRoleplay"] = "Rollenspiel"
    L["name"] = "Name"
    L["class"] = "Klasse"
    L["classFilter"] = "Angezeigte Klassen"
    L["faction"] = "Fraktion"
    L["realm"] = "Server"
    L["guild"] = "Gilde"
    L["gearScore"] = "Gearscore"
    L["lastPlayed"] = "Zuletzt gespielt"
end
