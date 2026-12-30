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
    L["level"] = "Stufe"
    L["class"] = "Klasse"
    L["classFilter"] = "Angezeigte Klassen"
    L["race"] = "Rasse"
    L["raceFilter"] = "Angezeigte Rassen"
    L["faction"] = "Fraktion"
    L["realm"] = "Server"
    L["guild"] = "Gilde"
    L["gearScore"] = "Gearscore"
    L["xp"] = "Erfahrung"
    L["lastPlayed"] = "Zuletzt gespielt"
    L["enableCharCentral"] = "Charakterzentrale aktivieren"
    L["enableCharCentralDesc"] = "Aktiviert / deaktiviert die Charakterzentrale (Minimap-Button und Charakterübersicht)"
    L["deleteDesc"] = "Entfernt in WoW gelöschte Charaktere aus der Charakterzentrale. Der aktuell gespielte Charakter kann nicht entfernt werden."
    L["font"] = "Schriftart"
    L["fontDesc"] = "Schriftart im Fenster der Charakterzentrale. Über LibSharedMedia registrierte Schriften aus SharedMedia-Addons werden ebenfalls angeboten."
    L["fontDefault"] = "Standard"
    L["fontSize"] = "Schriftgröße"
    L["fontSizeDesc"] = "Schriftgröße im Fenster der Charakterzentrale"
    L["character"] = "Charakter"
    L["deleteCharacter"] = "Charakter löschen"
    L["deleteCharacterDesc"] = "Entfernt den ausgewählten Charakter aus der Charakterzentrale"
    L["thisCharacter"] = "diesen Charakter"
    L["deleteConfirm"] = function(name)
        return name .. " aus der Charakterzentrale entfernen?"
    end
end
