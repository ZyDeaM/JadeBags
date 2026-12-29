local T=JadeLedger.internal
-- Bind state is specific to a physical copy. A generic item link can describe a different copy.
local Q=JadeLedger.Search
local binds={}
local function register(key,value)
  if key and key~="" then binds[key]=value end
end
register(ITEM_BIND_ON_EQUIP,"boe")
register(ITEM_BIND_ON_USE,"bou")
register(ITEM_BIND_ON_PICKUP,"bop")
register(ITEM_BIND_TO_ACCOUNT,"boa")
register(ITEM_BIND_TO_BNETACCOUNT,"boa")
register(ITEM_ACCOUNTBOUND,"boa")
register(ITEM_BNETACCOUNTBOUND,"boa")
register(ITEM_SOULBOUND,"soulbound")
local function levelPattern(fmt)
  local s=(fmt or "Item Level %d"):gsub("%%[12]%$d","%%d")
  s=s:gsub("([%(%)%.%+%-%?%[%]])","%%%1"):gsub("%%d","(%%d+)")
  return "^"..s
end
local level=levelPattern(ITEM_LEVEL)
local alt=levelPattern(ITEM_LEVEL_ALT or "Item Level %d (%d)")
function Q.ReadLines(lines)
  local state,ilvl
  for _,line in ipairs(lines) do
    local s=(line.leftText or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):match("^%s*(.-)%s*$")
    local bind=binds[s]
    if bind and (state~="soulbound" or bind=="soulbound") then state=bind end
    local first,second=s:match(alt)
    ilvl=tonumber(second or first or s:match(level) or "") or ilvl
  end
  return state or "none",ilvl
end
-- The client's requirement text covers proficiencies, class, race and reputation.
-- Ignore the item title, broken durability, socket effects and comparison text.
function Q.Restricted(lines)
  for n,line in ipairs(lines) do
    if n>1 then
      if line.redRight then return true end
      if line.redLeft then
        local s=(line.leftText or ""):gsub("|c%x%x%x%x%x%x%x%x",""):lower()
        if s:find("^requires ") or s:find("^requiere") or s:find("^necesitas ")
          or s:find("^classes:") or s:find("^clases:") or s:find("^races:") or s:find("^razas:") then return true end
        for _,key in ipairs({"ITEM_REQ_SKILL","ITEM_CLASSES_ALLOWED","ITEM_RACES_ALLOWED","ITEM_MIN_LEVEL"}) do
          local fmt=_G[key]
          local prefix=fmt and fmt:match("^([^%%]+)")
          if prefix and s:sub(1,#prefix)==prefix:lower() then return true end
        end
      end
    end
  end
  return false
end
function Q.Inspect(v,raw)
  if not v.itemID or not v.equip or v.equip=="" then return end
  local mine=v.owner==T.BagCache.currentCharacter
  if mine then v.unusable=(v.required or 0)>UnitLevel("player") end
  if (not raw.binding or raw.restricted==nil) and not v.locked and v.owner==T.BagCache.currentCharacter and v.itemLink then
    local kind,id,slot=v.source,v.bagID,v.slot
    local inventory
    if kind=="equipped" then
      inventory=slot
    elseif kind=="bags" or (kind=="bank" and JadeLedger.Open548.bank) then
      if id==-1 then inventory=BankButtonIDToInvSlotID(slot,false) end
    else return end
    local link
    if inventory then link=GetInventoryItemLink("player",inventory) else link=GetContainerItemLink(id,slot) end
    if link~=v.itemLink then return end
    local dump=T.Utilities.DumpClassicTooltip(function(t)
      if inventory then t:SetInventoryItem("player",inventory) else t:SetBagItem(id,slot) end
    end)
    if #dump.lines>1 then
      raw.binding,raw.actualLevel=Q.ReadLines(dump.lines)
      raw.restricted=Q.Restricted(dump.lines)
    end
  end
  if mine and raw.restricted then v.unusable=true end
  v.binding=raw.binding
  v.level=raw.actualLevel or v.level
end
