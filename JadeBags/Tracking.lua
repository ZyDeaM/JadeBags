local T=JadeLedger.internal
local S,api=JadeLedger,JadeLedger.API
local f=CreateFrame("Frame","JadeLedger548Events")
local current,me,db
local dirty,open={},{}
S.Open548=open
local remaining,retries=0,0
local function fire(...) T.CallbackRegistry:TriggerEvent(...) end
local function item(link,texture,count,quality,id,name,previous)
  if not link and not texture and not id and not name then return {} end
  id=id or tonumber((link or ""):match("item:(%d+)")) or ((link or ""):find("battlepet:",1,true) and 82800 or nil)
  if not id and not link and name then
    local _,cached=GetItemInfo(name)
    if cached then link=cached id=tonumber(cached:match("item:(%d+)")) end
  end
  local v={itemLink=link,itemID=id,itemCount=count or 1,iconTexture=texture,quality=quality,name=name}
  S.Search.Capture(v,previous)
  return v
end
local fresh,held={},nil
-- Match decreases with increases before flagging loot. A sort, split or drag
-- can move an existing stack without adding anything to the inventory.
local function trackNew(previous,result,ids,changes)
  local removed,gains={},{}
  if held then removed[held.id]=held end
  for index,id in ipairs(ids) do
    if changes[id] then
      local before,after=previous[index] or {},result[index]
      for slot=1,math.max(#before,#after) do
        local a,b=before[slot],after[slot]
        local old,new=a and a.itemID,b and b.itemID
        local n,m=a and a.itemCount or 0,b and b.itemCount or 0
        if old~=new or n~=m then
          local key=id..":"..slot
          if old and (old~=new or n>m) then
            local r=removed[old] or {id=old,count=0,marked=0}
            removed[old]=r
            r.count=r.count+(old==new and n-m or n)
            if old~=new and fresh[key]==old then r.marked=r.marked+1 end
          end
          if old~=new then fresh[key]=nil end
          if new and (old~=new or m>n) then
            gains[#gains+1]={key=key,id=new,count=old==new and m-n or m}
          end
        end
      end
    end
  end
  for _,g in ipairs(gains) do
    local r=removed[g.id]
    if not r or r.count<g.count or r.marked>0 then fresh[g.key]=g.id end
    if r then
      r.count=math.max(0,r.count-g.count)
      r.marked=math.max(0,r.marked-1)
    end
  end
  local kind,id=GetCursorInfo()
  held=kind=="item" and removed[id] or nil
end
local dirtyBinding
local function equipmentSets()
  local sets={}
  if not (GetNumEquipmentSets and GetEquipmentSetItemIDs) then return end
  for i=1,GetNumEquipmentSets() do
    local name=GetEquipmentSetInfo(i)
    if name then
      for _,id in pairs(GetEquipmentSetItemIDs(name) or {}) do
        if type(id)=="number" and id>0 then
          sets[id]=(sets[id] and sets[id].." " or "")..name
        end
      end
    end
  end
  me.sets=sets
end
local function scanContainers(source,ids)
  local previous=me[source]
  local result,changes={},{}
  for index,id in ipairs(ids) do
    local bag={}
    result[index]=bag
    local size=id==-1 and (NUM_BANKGENERIC_SLOTS or 28) or GetContainerNumSlots(id) or 0
    local old=previous[index]
    if not old or #old~=size then changes[id]=true end
    for slot=1,size do
      local tex,n,locked,q,readable,loot,link=GetContainerItemInfo(id,slot)
      link=link or GetContainerItemLink(id,slot)
      local v=item(link,tex,n,q,GetContainerItemID(id,slot),nil,old and old[slot])
      if tex and (not v.itemID or not v.itemLink) then dirty.retry=true end
      v.locked,v.hasLoot,v.readable=locked,loot,readable
      if v.itemID and GetContainerItemQuestInfo and source=="bags" then
        local isQuest,questID=GetContainerItemQuestInfo(id,slot)
        v.quest=isQuest or questID~=nil
      end
      local last=old and old[slot]
      if last and last.itemLink and last.itemLink==v.itemLink and not last.locked and not locked and not dirtyBinding then
        v.binding,v.actualLevel,v.restricted=last.binding,last.actualLevel,last.restricted
      end
      if not last or v.itemID~=last.itemID or v.itemLink~=last.itemLink or v.itemCount~=last.itemCount or v.locked~=last.locked then
        changes[id]=true
      end
      bag[slot]=v
    end
  end
  if source=="bags" and T.scanned and next(changes) then trackNew(previous,result,ids,changes) end
  me[source]=result
  me.updated[source]=time()
  return changes
end
function S.IsNew548(id,slot,itemID) return itemID and fresh[id..":"..slot]==itemID end
function S.MarkSeen548(id,slot,itemID)
  local key=id..":"..slot
  if not itemID or fresh[key]~=itemID then return false end
  fresh[key]=nil
  return true
end
function S.ClearNew548()
  fresh={}
  if held then held.marked=0 end
  fire("Refresh548")
end
local function equipment()
  local list={}
  for i=1,19 do
    local link=GetInventoryItemLink("player",i)
    list[i]=item(link,GetInventoryItemTexture("player",i),GetInventoryItemCount("player",i))
  end
  me.equipped={list}
  equipmentSets()
end
local function currencies()
  local list,section={},nil
  for i=1,GetCurrencyListSize() do
    local name,header,_,_,watched,amount,icon=GetCurrencyListInfo(i)
    if header then section=name end
    if name and not header then
      local link=GetCurrencyListLink(i)
      list[#list+1]={name=name,listIndex=i,section=section,watched=watched,iconTexture=icon,itemCount=amount or 0,currencyID=tonumber((link or ""):match("currency:(%d+)")),currencyLink=link}
    end
  end
  me.currencies=list
end
local function mailbox()
  local count,total=GetInboxNumItems()
  local list={}
  for i=1,count do
    local _,_,sender,_,_,_,days=GetInboxHeaderInfo(i)
    for slot=1,ATTACHMENTS_MAX_RECEIVE or 16 do
      local name,tex,n,q=GetInboxItem(i,slot)
      if name then
        local v=item(GetInboxItemLink(i,slot),tex,n,q,nil,name)
        v.sender=sender
        v.expires=days and time()+math.floor(days*86400)
        list[#list+1]=v
      end
    end
  end
  me.mail={list}
  me.partialMail=total and total>count
end
local function void()
  local list={}
  for i=1,80 do
    local id,tex=GetVoidItemInfo(i)
    list[i]=item(nil,tex,1,nil,id)
  end
  me.void={list}
end
local function auctions()
  local count,total=GetNumAuctionItems("owner")
  local list={}
  for i=1,count do
    local name,tex,n,q,_,_,_,_,_,_,_,_,_,_,_,sold=GetAuctionItemInfo("owner",i)
    if name and sold~=1 then list[#list+1]=item(GetAuctionItemLink("owner",i),tex,n,q,nil,name) end
  end
  me.auctions={list}
  me.partialAH=total and total>count
end
local function guildName()
  local name,_,_,realm=GetGuildInfo("player")
  local key=name and (name.."-"..((realm and realm~="") and realm or T.realm))
  if T.GuildCache.currentGuild~=key then
    T.GuildCache.currentGuild=key
    me.details.guild=key
    fire("GuildNameSet",key)
  end
  return key,name
end
local function guildMoney()
  local key,name=guildName()
  if not key or not GetGuildBankMoney then return end
  local value=GetGuildBankMoney()
  if value==nil then return end
  local g=db.Guilds[key] or {tabs={},labels={},updated={},details={guild=name,realmNormalized=T.realm,faction=me.details.faction,show={inventory=true}}}
  g.money=value
  db.Guilds[key]=g
end
local function guild()
  local key,name=guildName()
  if not key then return end
  local g=db.Guilds[key] or {tabs={},labels={},updated={},details={guild=name,realmNormalized=T.realm,faction=me.details.faction,show={inventory=true}}}
  db.Guilds[key]=g
  local tab=GetCurrentGuildBankTab()
  if not tab or tab<1 then return end
  for i=1,GetNumGuildBankTabs() do
    local title,icon,allowed=GetGuildBankTabInfo(i)
    g.icons=g.icons or {}
    g.icons[i]=allowed and icon or nil
    g.labels[i]=title
    if not allowed then
      g.tabs[i]=nil
    elseif i==tab then
      local items={}
      for slot=1,98 do
        local tex,count,locked=GetGuildBankItemInfo(i,slot)
        items[slot]=item(GetGuildBankItemLink(i,slot),tex,count)
        items[slot].locked=locked
      end
      g.tabs[i]=items
      g.updated[i]=time()
    end
  end
  T.Summarize("Guilds",key)
  fire("GuildCacheUpdate",key,{[tab]=true})
end
local scans={equipped=equipment,currencies=currencies,mail=mailbox,void=void,auctions=auctions,guild=guild}
local events={equipped="EquippedCacheUpdate",currencies="CurrencyCacheUpdate",mail="MailCacheUpdate",void="VoidCacheUpdate",auctions="AuctionCacheUpdate"}
local function flush()
  local pending=dirty
  dirty={}
  if open.guild and (pending.guildMoney or pending.guild) then guildMoney() end
  local changes={bags={},bank={},containerBags={bags=false,bank=false}}
  if pending.bags then
    changes.bags=scanContainers("bags",T.Constants.AllBagIndexes)
    T.scanned=true
  end
  if pending.bank and open.bank then changes.bank=scanContainers("bank",T.Constants.AllBankIndexes) end
  if pending.bags then dirtyBinding=nil end
  for _,kind in ipairs({"bags","bank"}) do
    changes.containerBags[kind]=next(changes[kind])~=nil
  end
  me.money=GetMoney()
  for kind,fn in pairs(scans) do
    if pending[kind] and (open[kind] or kind=="equipped" or kind=="currencies") then
      local ok=xpcall(fn,geterrorhandler())
      if not ok then pending[kind]=nil end
      if ok and kind~="guild" then me.updated[kind]=time() end
    end
  end
  if pending.bags or pending.bank or pending.mail or pending.void or pending.auctions or pending.equipped then T.Summarize("Characters",current) end
  T.BagCache.isUpdatePending=false
  T.GuildCache.isUpdatePending=false
  if pending.bags or pending.bank then fire("BagCacheUpdate",current,changes) end
  for kind,event in pairs(events) do if pending[kind] then fire(event,current) end end
  if dirty.retry and retries<4 then
    retries=retries+1
    dirty.bags=true
    dirty.bank=open.bank
    remaining=.4
  end
  dirty.retry=nil
  fire("Refresh548",pending)
end
function S.Refresh548()
  dirtyBinding=true
  dirty.bags=true
  dirty.bank=open.bank
  dirty.equipped=true
  dirty.currencies=true
  T.BagCache.isUpdatePending=true
end
local function login()
  local name=UnitName("player")
  T.realm=GetRealmName():gsub("%s+","")
  current=name.."-"..T.realm
  T.BagCache.currentCharacter=current
  JADELEDGER_548_CONFIG=JADELEDGER_548_CONFIG or {tooltips=true}
  db=JADELEDGER_548_DATA or {Version=2,Characters={},Guilds={},Warband={{bank={},money=0}}}
  JADELEDGER_548_DATA=db
  JADELEDGER_548_SUMMARIES={Version=5,Characters={},Guilds={}}
  me=db.Characters[current] or {bags={},bank={},equipped={},mail={},void={},auctions={},currencies={},bankTabs={},containerInfo={},updated={},details={show={inventory=true,gold=true}}}
  db.Characters[current]=me
  local d=me.details
  d.character,d.realmNormalized,d.realm=name,T.realm,GetRealmName()
  d.className,d.class=UnitClass("player")
  d.race,d.sex,d.faction=select(2,UnitRace("player")),UnitSex("player"),UnitFactionGroup("player")
  for key,c in pairs(db.Characters) do
    for _,mail in ipairs(c.mail or {}) do
      for i=#mail,1,-1 do
        if mail[i].expires and mail[i].expires<time() then table.remove(mail,i) end
      end
    end
    T.Summarize("Characters",key)
  end
  for key in pairs(db.Guilds) do T.Summarize("Guilds",key) end
  guildName()
  T.Tracking.isReady=true
  fire("Ready")
  S.Refresh548()
  flush()
end
local map={PLAYER_LEVEL_UP="bags",SKILL_LINES_CHANGED="bags",UPDATE_FACTION="bags",PLAYER_SPECIALIZATION_CHANGED="equipped",BAG_UPDATE="bags",BAG_UPDATE_DELAYED="bags",ITEM_LOCK_CHANGED="bags",PLAYERBANKSLOTS_CHANGED="bank",
 PLAYERBANKBAGSLOTS_CHANGED="bank",PLAYER_EQUIPMENT_CHANGED="equipped",UNIT_INVENTORY_CHANGED="equipped",
 EQUIPMENT_SETS_CHANGED="equipped",PLAYER_MONEY="money",CURRENCY_DISPLAY_UPDATE="currencies",GUILDBANKBAGSLOTS_CHANGED="guild",
 GUILDBANK_UPDATE_MONEY="guildMoney",GUILDBANK_UPDATE_TABS="info",MAIL_INBOX_UPDATE="mail",VOID_STORAGE_UPDATE="void",VOID_TRANSFER_DONE="void",
 AUCTION_OWNED_LIST_UPDATE="auctions",GET_ITEM_INFO_RECEIVED="info",PLAYER_GUILD_UPDATE="membership"}
local enter={BANKFRAME_OPENED="bank",GUILDBANKFRAME_OPENED="guild",MAIL_SHOW="mail",VOID_STORAGE_OPEN="void",AUCTION_HOUSE_SHOW="auctions"}
local leave={BANKFRAME_CLOSED="bank",GUILDBANKFRAME_CLOSED="guild",MAIL_CLOSED="mail",VOID_STORAGE_CLOSE="void",AUCTION_HOUSE_CLOSED="auctions"}
for _,eventsList in ipairs({map,enter,leave}) do for e in pairs(eventsList) do f:RegisterEvent(e) end end
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent",function(_,event,arg)
  if event=="PLAYER_LOGIN" then fresh,held={},nil T.scanned=nil login() return end
  if not me then return end
  if event=="PLAYER_LOGOUT" then if next(dirty) then flush() end return end
  if event=="UNIT_INVENTORY_CHANGED" and arg~="player" then return end
  if leave[event] then
    local area=leave[event]
    open[area]=nil
    dirty[area]=nil
    if area=="guild" then T.GuildCache.isUpdatePending=false end
    dirty.bags=true
    fire("Close548",area)
  elseif enter[event] then
    local area=enter[event]
    open[area]=true
    if area=="guild" then dirty.guildMoney=true end
    if area~="auctions" and area~="guild" and area~="mail" then dirty[area]=true end
    fire("Open548",area)
  elseif event=="PLAYER_GUILD_UPDATE" then guildName()
  elseif map[event]=="info" then
    if event=="GET_ITEM_INFO_RECEIVED" then S.Search.ItemReceived(arg) end
    if arg then dirty.info=true end
  else
    dirty[map[event]]=true
    if event=="PLAYER_EQUIPMENT_CHANGED" or event=="PLAYER_SPECIALIZATION_CHANGED" or event=="PLAYER_LEVEL_UP"
      or event=="SKILL_LINES_CHANGED" or event=="UPDATE_FACTION" then dirtyBinding=true dirty.bags=true end
    if map[event]=="bags" then
      retries=0
      dirty.bank=open.bank
    end
  end
  if dirty.bags or dirty.bank then T.BagCache.isUpdatePending=true end
  if dirty.guild then T.GuildCache.isUpdatePending=true end
end)
f:SetScript("OnUpdate",function(_,elapsed)
  if not me then return end
  if S.Search.LoadPending(elapsed) then dirty.info=true end
  if not next(dirty) then return end
  remaining=remaining-elapsed
  if remaining<=0 then
    remaining=.09
    if dirty.info then
      dirty.info=nil
      if not next(dirty) then fire("Refresh548",{info=true}) return end
      dirty.info=true
    end
    flush()
  end
end)
GameTooltip:HookScript("OnTooltipSetItem",function(tip)
  if not me or not JADELEDGER_548_CONFIG.tooltips then return end
  local _,link=tip:GetItem()
  if not link or not (link:find("item:%d+") or link:find("battlepet:%d+")) then return end
  local info=api.GetInventoryInfo(link)
  for _,v in ipairs(info.characters) do
    local parts={}
    for _,k in ipairs({"bags","bank","equipped","mail","void","auctions"}) do
      if v[k]>0 then parts[#parts+1]=T.Locales[k:upper().."_X"]:format(v[k]) end
    end
    tip:AddDoubleLine(T.CharacterLabel(v.name),table.concat(parts," / ").."  ("..v.total..")",.5,.9,.8,1,1,1)
  end
  for _,v in ipairs(info.guilds) do tip:AddDoubleLine(v.name,tostring(v.total),.4,.8,1,1,1,1) end
end)
