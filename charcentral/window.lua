--[[-----------------------------------------------------------------------------
    CharacterCentral: window
    Tree (faction > realm) on the left, character table on the right and a
    small detail window for a single character.
-------------------------------------------------------------------------------]]

local CC = HelloWorld:GetModule("CharacterCentral")
local L = LibStub("AceLocale-3.0"):GetLocale("HelloWorld")
local AceGUI = LibStub("AceGUI-3.0")

local SEP = "\001" -- path separator used by AceGUI TreeGroup

-- Table columns; widths are relative and add up to just below 1.
local COLUMNS = {
  { key = "name", label = "name", width = 0.17 },
  { key = "faction", label = "faction", width = 0.11 },
  { key = "realm", label = "realm", width = 0.19 },
  { key = "guild", label = "guild", width = 0.19 },
  { key = "gearScore", label = "gearScore", width = 0.12 },
  { key = "lastPlayed", label = "lastPlayed", width = 0.20 },
}

local sortKey, sortAscending = "name", true

local function FactionText(faction)
  if faction == "Alliance" then
    return FACTION_ALLIANCE or faction
  elseif faction == "Horde" then
    return FACTION_HORDE or faction
  end
  return L["neutral"]
end

local function CellText(rec, key)
  if key == "faction" then
    return FactionText(rec.faction)
  elseif key == "guild" then
    return rec.guild or "-"
  elseif key == "gearScore" then
    return rec.gearScore and string.format("%.1f", rec.gearScore) or "-"
  elseif key == "lastPlayed" then
    return rec.lastPlayed and date("%Y-%m-%d %H:%M", rec.lastPlayed) or "-"
  end
  return rec[key] or "-"
end

local function SortValue(rec, key)
  local value = rec[key]
  if type(value) == "string" then
    return value:lower()
  end
  return value or (key == "guild" and "" or 0)
end

local function SortCharacters(list)
  table.sort(list, function(a, b)
    local va, vb = SortValue(a, sortKey), SortValue(b, sortKey)
    if va == vb then
      return a.name < b.name
    end
    if sortAscending then
      return va < vb
    end
    return va > vb
  end)
end

function CC:CloseWindows()
  if self.detailFrame then
    AceGUI:Release(self.detailFrame)
    self.detailFrame = nil
  end
  if self.frame then
    AceGUI:Release(self.frame)
    self.frame = nil
    self.tree = nil
  end
end

function CC:OpenDetail(rec)
  if self.detailFrame then
    AceGUI:Release(self.detailFrame)
  end

  local frame = AceGUI:Create("Frame")
  frame:SetTitle(rec.name)
  frame:SetStatusText("")
  frame:SetWidth(320)
  frame:SetHeight(220)
  frame:SetLayout("List")
  frame:SetCallback("OnClose", function(widget)
    AceGUI:Release(widget)
    self.detailFrame = nil
  end)

  local name = rec.name
  local color = rec.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[rec.class]
  if color then
    name = color:WrapTextInColorCode(name)
  end

  local lines = {
    { L["name"], name },
    { L["guild"], rec.guild or L["noGuild"] },
    { L["gearScore"], CellText(rec, "gearScore") },
  }
  for _, line in ipairs(lines) do
    local label = AceGUI:Create("Label")
    label:SetFullWidth(true)
    label:SetFontObject(GameFontHighlightLarge)
    label:SetText(line[1] .. ": " .. line[2])
    frame:AddChild(label)
  end

  self.detailFrame = frame
end

function CC:ShowCharacterTable(container, faction, realm)
  container:ReleaseChildren()

  local scroll = AceGUI:Create("ScrollFrame")
  scroll:SetLayout("List")
  container:AddChild(scroll)

  local header = AceGUI:Create("SimpleGroup")
  header:SetFullWidth(true)
  header:SetLayout("Flow")
  scroll:AddChild(header)
  for _, column in ipairs(COLUMNS) do
    local cell = AceGUI:Create("InteractiveLabel")
    cell:SetRelativeWidth(column.width)
    local text = "|cffffd100" .. L[column.label] .. "|r"
    if column.key == sortKey then
      text = text .. (sortAscending and " ^" or " v")
    end
    cell:SetText(text)
    cell:SetCallback("OnClick", function()
      if sortKey == column.key then
        sortAscending = not sortAscending
      else
        sortKey, sortAscending = column.key, true
      end
      self:ShowCharacterTable(container, faction, realm)
    end)
    header:AddChild(cell)
  end

  local list = self:GetCharacters(faction, realm)
  SortCharacters(list)

  if #list == 0 then
    local empty = AceGUI:Create("Label")
    empty:SetFullWidth(true)
    empty:SetText(L["noCharacters"])
    scroll:AddChild(empty)
    return
  end

  for _, rec in ipairs(list) do
    local row = AceGUI:Create("SimpleGroup")
    row:SetFullWidth(true)
    row:SetLayout("Flow")
    scroll:AddChild(row)
    for _, column in ipairs(COLUMNS) do
      local cell = AceGUI:Create("InteractiveLabel")
      cell:SetRelativeWidth(column.width)
      cell:SetText(CellText(rec, column.key))
      cell:SetCallback("OnClick", function()
        self:OpenDetail(rec)
      end)
      row:AddChild(cell)
    end
  end
end

local function BuildTree(treeData)
  local tree = { { value = "all", text = L["allCharacters"] } }

  local factions = {}
  for faction in pairs(treeData) do
    factions[#factions + 1] = faction
  end
  table.sort(factions)

  for _, faction in ipairs(factions) do
    local realms = {}
    for realm in pairs(treeData[faction]) do
      realms[#realms + 1] = realm
    end
    table.sort(realms)

    local children = {}
    for _, realm in ipairs(realms) do
      children[#children + 1] = {
        value = realm,
        text = string.format("%s (%d)", realm, treeData[faction][realm]),
      }
    end
    tree[#tree + 1] = { value = faction, text = FactionText(faction), children = children }
  end
  return tree
end

function CC:OpenWindow()
  if self.frame then
    return
  end

  local frame = AceGUI:Create("Frame")
  frame:SetTitle(L["characterCentral"])
  frame:SetStatusText(L["statusNote"])
  frame:SetWidth(820)
  frame:SetHeight(500)
  frame:SetLayout("Fill")
  frame:SetCallback("OnClose", function()
    self:CloseWindows()
  end)

  local tree = AceGUI:Create("TreeGroup")
  tree:SetLayout("Fill")
  tree:SetTree(BuildTree(self:GetTreeData()))
  tree:SetCallback("OnGroupSelected", function(widget, _, group)
    local faction, realm = strsplit(SEP, group)
    if faction == "all" then
      faction = nil
    end
    self:ShowCharacterTable(widget, faction, realm)
  end)
  frame:AddChild(tree)
  tree:SelectByValue("all")

  self.frame = frame
  self.tree = tree
end

function CC:ToggleWindow()
  if self.frame then
    self:CloseWindows()
  else
    self:OpenWindow()
  end
end
