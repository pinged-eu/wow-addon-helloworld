-- This file contains the options for the addon.

-- Define the options table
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
  }
}

-- Register the options with the addon
function HelloWorld:RegisterOptions()
  LibStub("AceConfig-3.0"):RegisterOptionsTable("HelloWorld", options)
  LibStub("AceConfigDialog-3.0"):AddToBlizOptions("HelloWorld", "Hello World")
end
