-- This file contains the options for the addon.

local L = LibStub("AceLocale-3.0"):GetLocale("HelloWorld")

-- Define the options table
local selectedCharacter -- key of the character chosen for deletion
local options = {
  type = "group",
  name = "Hello World Options",
  desc = "Options for the Hello World addon",
  args = {
    enableZoneMessages = {
      name = "Enable Zone Messages",
      desc = "Enables / disables the zone messages",
      type = "toggle",
      set = function(info, val)
        HelloWorld.db.profile.enableZoneMessage = val
      end,
      get = function(info)
        return HelloWorld.db.profile.enableZoneMessage
      end
    },
    showGP = {
      name = "Show GP on Item Tooltips",
      desc = "Enables / disables the EPGP Gear Points (GP) line shown on item tooltips",
      type = "toggle",
      set = function(info, val)
        HelloWorld.db.profile.showGP = val
      end,
      get = function(info)
        return HelloWorld.db.profile.showGP
      end
    },
    enableCharCentral = {
      name = L["enableCharCentral"],
      desc = L["enableCharCentralDesc"],
      type = "toggle",
      set = function(info, val)
        HelloWorld.db.profile.enableCharCentral = val
        local module = HelloWorld:GetModule("CharacterCentral")
        if val then
          module:Enable()
        else
          module:Disable()
        end
      end,
      get = function(info)
        return HelloWorld.db.profile.enableCharCentral
      end
    },
    charCentral = {
      name = L["characterCentral"],
      type = "group",
      inline = true,
      order = 100,
      disabled = function()
        return not HelloWorld.db.profile.enableCharCentral
      end,
      args = {
        font = {
          name = L["font"],
          desc = L["fontDesc"],
          type = "select",
          order = 0,
          values = function()
            return HelloWorld:GetModule("CharacterCentral"):GetFontList()
          end,
          set = function(info, val)
            HelloWorld.db.profile.charCentral.font = val
            HelloWorld:GetModule("CharacterCentral"):RefreshWindows()
          end,
          get = function(info)
            return HelloWorld.db.profile.charCentral.font
          end,
        },
        fontSize = {
          name = L["fontSize"],
          desc = L["fontSizeDesc"],
          type = "range",
          order = 0.5,
          min = 8,
          max = 24,
          step = 1,
          set = function(info, val)
            HelloWorld.db.profile.charCentral.fontSize = val
            HelloWorld:GetModule("CharacterCentral"):RefreshWindows()
          end,
          get = function(info)
            return HelloWorld.db.profile.charCentral.fontSize
          end,
        },
        deleteDesc = {
          name = L["deleteDesc"],
          type = "description",
          order = 1,
        },
        deleteSelect = {
          name = L["character"],
          type = "select",
          order = 2,
          values = function()
            return HelloWorld:GetModule("CharacterCentral"):GetDeletableCharacters()
          end,
          set = function(info, val)
            selectedCharacter = val
          end,
          get = function(info)
            return selectedCharacter
          end,
        },
        deleteButton = {
          name = L["deleteCharacter"],
          desc = L["deleteCharacterDesc"],
          type = "execute",
          order = 3,
          disabled = function()
            return selectedCharacter == nil or not HelloWorld.db.profile.enableCharCentral
          end,
          confirm = function()
            local rec = HelloWorld.db.global.characters[selectedCharacter]
            return L["deleteConfirm"](rec and (rec.name .. " - " .. rec.realm) or L["thisCharacter"])
          end,
          func = function()
            HelloWorld:GetModule("CharacterCentral"):DeleteCharacter(selectedCharacter)
            selectedCharacter = nil
            LibStub("AceConfigRegistry-3.0"):NotifyChange("HelloWorld")
          end,
        },
      },
    },
  }
}

-- Register the options with the addon
function HelloWorld:RegisterOptions()
  LibStub("AceConfig-3.0"):RegisterOptionsTable("HelloWorld", options)
  LibStub("AceConfigDialog-3.0"):AddToBlizOptions("HelloWorld", "Hello World")
end
