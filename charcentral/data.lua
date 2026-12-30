--[[-----------------------------------------------------------------------------
    CharacterCentral: character data
    Records the current character into the account-wide database
    (HelloWorld.db.global.characters) and provides it to the UI.
-------------------------------------------------------------------------------]]

local CC = HelloWorld:NewModule("CharacterCentral", "AceEvent-3.0")
local L = LibStub("AceLocale-3.0"):GetLocale("HelloWorld")

-- Slots counted for the gear score (shirt and tabard are excluded).
local GEAR_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 }

-- Classic Era, TBC and Wrath still have the ranged/relic slot.
if pcall(GetInventorySlotInfo, "RangedSlot") then
  GEAR_SLOTS[#GEAR_SLOTS + 1] = 18
end

local GetItemInfoCompat = (C_Item and C_Item.GetItemInfo) or GetItemInfo

function CC:OnInitialize()
  -- The module is only enabled with the addon when the setting is on.
  self:SetEnabledState(HelloWorld.db.profile.enableCharCentral ~= false)
end

function CC:OnEnable()
  self:RegisterEvent("PLAYER_ENTERING_WORLD", "RequestUpdate")
  self:RegisterEvent("PLAYER_LOGOUT", "UpdateCurrentCharacter")
  self:RegisterEvent("PLAYER_GUILD_UPDATE", "OnGuildUpdate")
  self:RegisterEvent("GUILD_ROSTER_UPDATE", "RequestUpdate")
  self:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", "RequestUpdate")
  self:RegisterEvent("PLAYER_XP_UPDATE", "RequestUpdate")
  self:RegisterEvent("PLAYER_LEVEL_UP", "RequestUpdate")
  -- Only exists on newer clients, an unknown event raises an error elsewhere.
  pcall(self.RegisterEvent, self, "PLAYER_AVG_ITEM_LEVEL_UPDATE", "RequestUpdate")

  self:UpdateCurrentCharacter()
  self:ShowMinimapButton()

  -- Leaving a guild while the module was off raised no event, so check again
  -- once the guild data is ready.
  C_Timer.After(10, function()
    if self:IsEnabled() then
      self:OnGuildUpdate()
    end
  end)
end

function CC:OnDisable()
  self:HideMinimapButton()
  self:CloseWindows()
end

-- Equipment events arrive in bursts, so the update is debounced.
function CC:RequestUpdate()
  if self.updatePending then
    return
  end
  self.updatePending = true
  C_Timer.After(1, function()
    self.updatePending = false
    if self:IsEnabled() then
      self:UpdateCurrentCharacter()
    end
  end)
end

-- Gear score = average item level of the equipped gear. The second return
-- value is the overall item level (best owned item per slot), if available.
function CC:GetGearScore()
  if GetAverageItemLevel then
    local overall, equipped = GetAverageItemLevel()
    if equipped and equipped > 0 then
      return equipped, overall
    end
  end

  -- Fallback for clients without GetAverageItemLevel.
  local total, count = 0, 0
  for _, slot in ipairs(GEAR_SLOTS) do
    local link = GetInventoryItemLink("player", slot)
    if link then
      local _, _, _, itemLevel, _, _, _, _, equipLoc = GetItemInfoCompat(link)
      if not itemLevel then
        -- Item data is not cached yet, a partial average would be wrong.
        return nil
      end
      total = total + itemLevel
      count = count + 1
      -- A two-handed weapon counts for both weapon slots, unless an
      -- off-hand is equipped (Titan's Grip).
      if slot == 16 and equipLoc == "INVTYPE_2HWEAPON" and not GetInventoryItemLink("player", 17) then
        total = total + itemLevel
      end
    end
  end
  if count == 0 then
    -- Equipment is not loaded yet (login/logout); 0 would overwrite a good value.
    return nil
  end
  return total / #GEAR_SLOTS
end

-- Game rule record IDs reported by WoW Forever (verified in-game: 16 = Roleplay).
local rulesetNames = {
  [16] = "rulesetRoleplay",
}

-- WoW Forever has no realms, only rulesets.
function CC:GetRulesetID()
  if not (C_GameRules and C_GameRules.GetCurrentGameModeRecordID) then
    return nil
  end
  local ok, id = pcall(C_GameRules.GetCurrentGameModeRecordID)
  return ok and id or nil
end

function CC:GetRuleset()
  local id = self:GetRulesetID()
  if not id then
    return nil
  end
  local key = rulesetNames[id]
  return key and L[key] or (L["ruleset"] .. " " .. id)
end

-- Some clients (e.g. WoW Forever) return an empty realm name, so fall back
-- to the ruleset and finally to a fixed label.
function CC:GetRealm()
  local realm = GetRealmName()
  if not realm or realm == "" then
    realm = self:GetRuleset()
  end
  if not realm or realm == "" then
    realm = L["unknownRealm"]
  end
  return realm
end

-- Whether the player has reached the maximum level.
function CC:IsMaxLevel()
  if IsPlayerAtEffectiveMaxLevel then
    return IsPlayerAtEffectiveMaxLevel()
  end
  return GetMaxPlayerLevel and UnitLevel("player") >= GetMaxPlayerLevel()
end

-- Current and needed experience points of the level, nil when not available.
function CC:GetExperience()
  local xpMax = UnitXPMax("player")
  if self:IsMaxLevel() or not xpMax or xpMax <= 0 then
    return nil, nil
  end
  return UnitXP("player"), xpMax
end

-- WoW Forever returns the surname as second value of UnitName.
function CC:GetCharacterName()
  local name, surname = UnitName("player")
  if name and surname and surname ~= "" and (GetRealmName() or "") == "" then
    return name .. " " .. surname
  end
  return name
end

-- The key is stored, so it must not contain translated text.
function CC:GetCurrentKey()
  local realm = GetRealmName()
  if not realm or realm == "" then
    local id = self:GetRulesetID()
    realm = id and ("ruleset" .. id) or "unknown"
  end
  return self:GetCharacterName() .. "-" .. realm
end

-- Characters that can be removed in the options: all except the one currently
-- played, since it would be recorded again immediately. Returns { [key] = label }.
function CC:GetDeletableCharacters()
  local values, current = {}, self:GetCurrentKey()
  for key, rec in pairs(HelloWorld.db.global.characters) do
    if key ~= current then
      values[key] = rec.name .. " - " .. rec.realm
    end
  end
  return values
end

function CC:DeleteCharacter(key)
  if not key or key == self:GetCurrentKey() then
    return
  end
  HelloWorld.db.global.characters[key] = nil

  -- Rebuild an open window so tree and table do not show the removed character.
  if self.frame then
    self:CloseWindows()
    self:OpenWindow()
  end
end

function CC:UpdateCurrentCharacter()
  local name, realm = self:GetCharacterName(), self:GetRealm()
  if not name then
    return
  end

  local characters = HelloWorld.db.global.characters
  local key = self:GetCurrentKey()
  local rec = characters[key] or {}
  characters[key] = rec

  rec.name = name
  rec.realm = realm
  rec.faction = UnitFactionGroup("player") or rec.faction or "Neutral"
  rec.class = select(2, UnitClass("player"))
  rec.raceName, rec.race = UnitRace("player")
  rec.level = UnitLevel("player")
  -- A missing value (e.g. during logout) must not wipe the stored experience.
  local xp, xpMax = self:GetExperience()
  if xp then
    rec.xp, rec.xpMax = xp, xpMax
  elseif self:IsMaxLevel() then
    rec.xp, rec.xpMax = nil, nil
  end
  local equipped, overall = self:GetGearScore()
  if equipped then
    rec.gearScore, rec.gearScoreOverall = equipped, overall
    self.gearRetries = 0
  else
    self:RetryGearScore()
  end
  rec.lastPlayed = time()

  -- Guild data is not available right after login (and IsInGuild/GetGuildInfo
  -- can still be empty then), so a missing guild never clears the stored one
  -- here. Leaving a guild is handled in OnGuildUpdate.
  if IsInGuild() then
    local guild = self:GetGuildName()
    if guild then
      rec.guild = guild
      self.guildRetries = 0
    else
      self:RetryGuildLookup()
    end
  end
end

function CC:GetGuildName()
  local guild = GetGuildInfo("player")
  if guild then
    return guild
  end
  -- Retail: the guild is also a club that is available a bit earlier.
  if C_Club and C_Club.GetGuildClubId then
    local clubId = C_Club.GetGuildClubId()
    local info = clubId and C_Club.GetClubInfo(clubId)
    return info and info.name
  end
end

-- Item data of equipped items can still be missing right after login.
function CC:RetryGearScore()
  self.gearRetries = (self.gearRetries or 0) + 1
  if self.gearRetries > 15 then
    return
  end
  C_Timer.After(3, function()
    if self:IsEnabled() then
      self:UpdateCurrentCharacter()
    end
  end)
end

-- The guild name can show up several seconds after login, so try again a few times.
function CC:RetryGuildLookup()
  self.guildRetries = (self.guildRetries or 0) + 1
  if self.guildRetries > 5 then
    return
  end
  C_Timer.After(5, function()
    if self:IsEnabled() then
      self:UpdateCurrentCharacter()
    end
  end)
end

function CC:OnGuildUpdate()
  if not IsInGuild() then
    local rec = HelloWorld.db.global.characters[self:GetCurrentKey()]
    if rec then
      rec.guild = nil
    end
  end
  self:RequestUpdate()
end

-- Returns a sorted list of all character records, optionally filtered by
-- faction and/or realm (nil = no filter).
function CC:GetCharacters(faction, realm)
  local list = {}
  for _, rec in pairs(HelloWorld.db.global.characters) do
    if (not faction or rec.faction == faction) and (not realm or rec.realm == realm) then
      list[#list + 1] = rec
    end
  end
  table.sort(list, function(a, b)
    return a.name < b.name
  end)
  return list
end

-- Returns { [faction] = { [realm] = characterCount } } for the tree view.
function CC:GetTreeData()
  local tree = {}
  for _, rec in pairs(HelloWorld.db.global.characters) do
    tree[rec.faction] = tree[rec.faction] or {}
    tree[rec.faction][rec.realm] = (tree[rec.faction][rec.realm] or 0) + 1
  end
  return tree
end
