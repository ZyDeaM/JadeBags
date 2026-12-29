local T=JadeLedger.internal
local S = JadeLedger
T.Constants = {IsClassic=true,IsMists=true,IsRetail=false,IsForever=false,
  IsLegacyAH=true,CharacterBankTabsActive=false,BankTabsAsBags=false,WarbandBankActive=false,
  AllBagIndexes={0,1,2,3,4},AllBankIndexes={-1,5,6,7,8,9,10,11},AllWarbandIndexes={},
  BagSlotsCount=4,BankBagSlotsCount=7,MaxBagSize=36,MaxGuildBankTabItemSlots=98,
  BattlePetCageID=82800, EquippedInventorySlotOffset=1, AccountBoundTooltipLines={},
  AccountBoundTooltipLinesNotBound={}}
S.Constants = T.Constants
function T.NewRegistry()
  local reg, events = {}, {}
  function reg:RegisterCallback(name, fn, owner)
    events[name] = events[name] or {}
    if owner then self:UnregisterCallback(name,owner) end
    table.insert(events[name], {fn,owner})
  end
  function reg:UnregisterCallback(name,owner)
    local list = events[name] or {}
    for i=#list,1,-1 do
      if list[i][2]==owner or list[i][1]==owner then table.remove(list,i) end
    end
  end
  function reg:TriggerEvent(name,...)
    local args,n={...},select("#",...)
    local copy={}
    for i,v in ipairs(events[name] or {}) do copy[i]=v end
    for _,v in ipairs(copy) do
      xpcall(function()
        if v[2] then v[1](v[2],unpack(args,1,n)) else v[1](unpack(args,1,n)) end
      end,geterrorhandler())
    end
  end
  return reg
end
S.NewRegistry548=T.NewRegistry
T.CallbackRegistry=T.NewRegistry()
S.CallbackRegistry=T.CallbackRegistry
local U=T.Utilities
function U.GetItemKey(link)
  local species=link:match("battlepet:(%d+)")
  if species then return "battlepet:"..species end
  return "item:"..assert(link:match("item:(%d+)"))
end
function U.GetItemKeyByItemID(id) return "item:"..id end
function U.GetConnectedRealms() return {T.realm or GetRealmName()} end
function U.IsEquipment(link)
  local slot=select(9,GetItemInfo(link))
  return slot and slot~="" and slot~="INVTYPE_BAG" or false
end
function U.GetCharacterIcon() return "Interface\\Icons\\INV_Shirt_01" end
function U.GetGuildIcon() return "Interface\\Icons\\INV_Misc_TabardPVP_02" end
local scanner
local function isRed(font)
  if not font or not font.GetTextColor or not font:GetText() or font:GetText()=="" then return false end
  local r,g,b=font:GetTextColor()
  return r and r>.78 and g<.32 and b<.32
end
function U.DumpClassicTooltip(setter)
  scanner=scanner or CreateFrame("GameTooltip","JadeLedger548Scan",UIParent,"GameTooltipTemplate")
  scanner:SetOwner(UIParent,"ANCHOR_NONE")
  scanner:ClearLines()
  setter(scanner)
  local lines={}
  for i=1,scanner:NumLines() do
    local left,right=_G["JadeLedger548ScanTextLeft"..i],_G["JadeLedger548ScanTextRight"..i]
    lines[i]={leftText=left and left:GetText(),rightText=right and right:GetText(),
      redLeft=isRed(left),redRight=right and right:IsShown() and isRed(right)}
  end
  scanner:Hide()
  return {lines=lines}
end
S.Utilities=U
S.Search.DumpClassicTooltip=U.DumpClassicTooltip
T.BagCache={isUpdatePending=true}
T.GuildCache={isUpdatePending=false}
T.ItemSummaries={}
S.Tooltips={}
function T.Tracking.GetCurrencyTooltipData(id,realm,faction)
  local result={characters={}}
  for key,c in pairs(JADELEDGER_548_DATA.Characters) do
    if (not realm or c.details.realmNormalized==T.realm) and (not faction or c.details.faction==UnitFactionGroup("player")) then
      for _,v in ipairs(c.currencies) do
        if v.currencyID==id then table.insert(result.characters,{character=key,count=v.itemCount}) end
      end
    end
  end
  return result
end
function T.CharacterLabel(key)
  local c=JADELEDGER_548_DATA.Characters[key]
  local d=c and c.details
  if not d or not d.character or d.character=="" or key:sub(1,#d.character)~=d.character then return key end
  local colors=CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {}
  local color=colors[d.class] or colors[d.className] or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[d.class])
  if not color then return key end
  local function channel(n) return math.max(0,math.min(255,math.floor(n*255+.5))) end
  return ("|cff%02x%02x%02x%s|r%s"):format(channel(color.r),channel(color.g),channel(color.b),d.character,key:sub(#d.character+1))
end
function S.Tooltips.AddCurrencyLines(tip,id)
  for _,v in ipairs(T.Tracking.GetCurrencyTooltipData(id).characters) do
    tip:AddDoubleLine(T.CharacterLabel(v.character),tostring(v.count),.6,.9,1,1,1,1)
  end
end
function T.ItemSummaries:GetTooltipInfo(key,realm,faction)
  local result={characters={},guilds={},warband={0}}
  for _,mode in ipairs({"Characters","Guilds"}) do
    for name,entity in pairs(JADELEDGER_548_DATA[mode]) do
      local d=entity.details
      local counts=JADELEDGER_548_SUMMARIES[mode][name]
      local info=counts and counts[key]
      if info and d.show.inventory and (not realm or d.realmNormalized==T.realm) and
        (not faction or d.faction==UnitFactionGroup("player")) then
        local row={name=name,character=d.character,guild=d.guild,realmNormalized=d.realmNormalized,
          className=d.className,race=d.race,sex=d.sex,bags=0,bank=0,mail=0,equipped=0,void=0,auctions=0}
        for k,v in pairs(info) do row[k]=v end
        table.insert(mode=="Characters" and result.characters or result.guilds,row)
      end
    end
  end
  return result
end
function T.Summarize(mode,key)
  local entity=JADELEDGER_548_DATA[mode][key]
  local summary={}
  for _,source in ipairs({"bags","bank","mail","equipped","void","auctions","tabs"}) do
    for _,bag in pairs(entity[source] or {}) do
      for _,v in ipairs(bag) do
        if v.itemID then
          local id=v.itemLink and v.itemLink:match("battlepet:%d+") or U.GetItemKeyByItemID(v.itemID)
          local row=summary[id] or {total=0}
          row[source]=(row[source] or 0)+(v.itemCount or 1)
          row.total=row.total+(v.itemCount or 1)
          summary[id]=row
        end
      end
    end
  end
  JADELEDGER_548_SUMMARIES[mode][key]=summary
end
