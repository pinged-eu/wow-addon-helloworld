-- This file contains the options for the addon.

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
      name = "Enable Character Central",
      desc = "Enables / disables the Character Central feature (minimap button and character overview)",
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
      name = "Character Central",
      type = "group",
      inline = true,
      order = 100,
      disabled = function()
        return not HelloWorld.db.profile.enableCharCentral
      end,
      args = {
        deleteDesc = {
          name = "Remove characters that were deleted in WoW from the Character Central. The character you are currently playing cannot be removed.",
          type = "description",
          order = 1,
        },
        deleteSelect = {
          name = "Character",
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
          name = "Delete character",
          desc = "Removes the selected character from the Character Central",
          type = "execute",
          order = 3,
          disabled = function()
            return selectedCharacter == nil
          end,
          confirm = function()
            local rec = HelloWorld.db.global.characters[selectedCharacter]
            return "Remove " .. (rec and (rec.name .. " - " .. rec.realm) or "this character") .. " from the Character Central?"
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
