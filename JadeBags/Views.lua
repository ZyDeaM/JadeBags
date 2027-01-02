local _,B=...
local A,Q=B.api,JadeLedger.Search
local L=B.L
local lower=strlower or string.lower
local function category(i)
  if i.empty then return L.emptyGroup,"end" end
  for _,rule in ipairs(B.cfg.rules) do
    if rule.enabled~=false and Q.CheckItem(i,rule.query) then return rule.name,"custom" end
  end
  if i.source=="currencies" then return B.labels.currencies,"main" end
  if i.itemID==6948 then return L.hearth,"main" end
  if i.quest then return L.quest,"main" end
  if i.quality==0 then return L.junk,"misc" end
  if i.equip=="INVTYPE_SHIELD" then return L.shields,"gear" end
  if i.setName then return L.sets,"gear" end
  local k,s=lower(i.kind or ""),lower(i.sub or "")
  if s=="potion" or s=="poción" or s=="pociones" then return L.potion,"main" end
  if s=="food & drink" or s=="comida y bebida" then return L.food,"main" end
  if i.equip and i.equip~="" and i.equip~="INVTYPE_BAG" then return i.kind or B.labels.equipped,"gear" end
  if k=="trade goods" or k=="tradeskill" or k=="comerciable" or k=="objetos comerciables" or k=="bienes comerciables" or k=="reagent" or k=="componente" then return L.reagent,"craft" end
  if k=="recipe" or k=="receta" or k=="gem" or k=="gema" then return i.kind,"craft" end
  if k=="miscellaneous" or k=="miscelánea" or k=="key" or k=="llave" then return i.kind,"misc" end
  return i.kind or L.other,"main"
end
local function pawnResult(v)
  if PawnIsReady and not PawnIsReady() then return end
  if type(PawnGetItemData)=="function" and type(PawnIsItemAnUpgrade)=="function" then
    local item=PawnGetItemData(v.itemLink)
    if item then return PawnIsItemAnUpgrade(item) end
    return
  end
  local fn=PawnShouldItemLinkHaveUpgradeArrowUnbudgeted or PawnShouldItemLinkHaveUpgradeArrow
  if fn then return fn(v.itemLink) end
  if PawnIsItemIDAnUpgrade then return PawnIsItemIDAnUpgrade(v.itemID) end
end
function B.PawnAvailable()
  return (PawnIsItemAnUpgrade and PawnGetItemData) or PawnShouldItemLinkHaveUpgradeArrowUnbudgeted
      or PawnShouldItemLinkHaveUpgradeArrow or PawnIsItemIDAnUpgrade
end
function B.PawnUpgrade(v)
  if not B.PawnAvailable() then return false end
  local ok,result=pcall(pawnResult,v)
  if not ok then return false end
  if type(result)=="table" then return result[1]~=nil end
  return result==true or type(result)=="number" and result>0
end
function B.Collect(unfiltered,scope)
  local sourceView=scope or B.source
  local query=not unfiltered and B.query or ""
  local found,empty,manual={},{},{}
  local physical=(sourceView=="bags" or sourceView=="bank") and not B.Grouped() and query==""
  local total,free=0,0
  local live=sourceView~="all" and B.IsLive()
  local player=A.GetCurrentCharacter()
  local upgrades={}
  local function add(v,owner,source,id,slot,label)
    local i={}
    i.loading=Q.Capture(v)
    for k,x in pairs(v) do i[k]=x end
    i.owner,i.source,i.bagID,i.slot,i.label=owner,source,id,slot,label
    i.live=live
    i.empty=not (i.itemID or i.iconTexture or i.name or i.itemLink)
    if i.empty and not (live or source=="bank" and B.source=="bank" or source=="bags" and B.source=="bags") then return end
    total=total+1
    if physical then manual[#manual+1]=i end
    if live then i.pinned=B.Locked(id,slot) end
    if source=="bags" and owner==player then i.fresh=JadeLedger.IsNew548(id,slot,i.itemID) end
    if i.empty then
      free=free+1
      if query=="" then empty[#empty+1]=i end
    else
      if not live and i.itemLink and i.iconTexture and (i.kind or i.loading) then
        i.name=i.itemLink:match("%[(.-)%]") or i.name or tostring(i.itemID)
      else
        Q.GetClassSubClass(i)
      end
      Q.Inspect(i,v)
      local c=source~="guild" and A.GetCharacter(owner)
      i.setName=c and c.sets and c.sets[i.itemID] or nil
      if owner==player and i.itemLink and (source=="bags" or source=="bank")
          and (i.equip or "")~="" and i.equip~="INVTYPE_BAG" then
        if upgrades[i.itemLink]==nil then upgrades[i.itemLink]=B.PawnUpgrade(i) end
        i.upgrade=upgrades[i.itemLink]
      end
      if Q.CheckItem(i,query) then found[#found+1]=i end
    end
  end
  local function character(owner,source)
    local c=A.GetCharacter(owner)
    if not c then return end
    if source=="currencies" then
      for i,v in ipairs(c.currencies) do add(v,owner,source,nil,i) end
    else
      local ids=source=="bags" and B.Constants.AllBagIndexes or source=="bank" and B.Constants.AllBankIndexes or {}
      for j,slots in ipairs(c[source] or {}) do
        for k,v in ipairs(slots) do add(v,owner,source,ids[j],k) end
      end
    end
  end
  local function guild(owner)
    local g=A.GetGuild(owner)
    if g then
      for j=1,8 do
        for k,v in ipairs((sourceView~="guild" or not B.guildTab or B.guildTab==j) and g.tabs[j] or {}) do add(v,owner,"guild",j,k,g.labels[j]) end
      end
    end
  end
  if sourceView=="all" then
    for _,owner in ipairs(A.GetAllCharacters()) do
      if A.GetCharacter(owner).details.show.inventory then
        for _,source in ipairs({"bags","bank","equipped","mail","void","auctions","currencies"}) do character(owner,source) end
      end
    end
    for _,owner in ipairs(A.GetAllGuilds()) do if A.GetGuild(owner).details.show.inventory then guild(owner) end end
  elseif B.source=="guild" then guild(B.guild)
  else character(B.character,B.source) end
  if not physical and not scope and B.cfg.mode~="manual" then
    B.Sorting.AddSortKeys(found)
    B.Sorting.OrderOneListOffline(found,B.cfg.mode)
  end
  local matched=#found
  if physical then return manual,total,free,matched end
  for _,v in ipairs(empty) do found[#found+1]=v end
  return found,total,free,matched
end
local measure=UIParent:CreateFontString(nil,"OVERLAY","GameFontNormal")
measure:Hide()
local function labelWidth(name)
  measure:SetText(name)
  return math.ceil(measure:GetStringWidth())+15
end
local sections={"custom","main","gear","craft","misc","end"}
local sectionTitles={gear=B.labels.equipped,craft=L.craft}
-- Pin the physical slot and, in categories, its position within its own group.
local function keepPins(group)
  local fixed,other={},{}
  for _,v in ipairs(group) do
    local n=type(v.pinned)=="number" and math.min(#group,math.max(1,v.pinned))
    if n and not fixed[n] then fixed[n]=v else other[#other+1]=v end
  end
  local pos=1
  for i=1,#group do
    if fixed[i] then group[i]=fixed[i] else group[i]=other[pos] pos=pos+1 end
  end
end
function B.Rows(items)
  local c=B.cfg
  local grouped=B.Grouped()
  local columns=B.Columns()
  local rows={}
  if not grouped then
    for i=1,#items,columns do
      local row={}
      for j=i,math.min(i+columns-1,#items) do row[#row+1]=items[j] end
      rows[#rows+1]=row
    end
    return rows
  end
  local buckets={}
  for _,v in ipairs(items) do
    local name,section
    if B.source=="all" then name=v.owner.."  /  "..B.labels[v.source] section="main"
    elseif B.source=="guild" then name=v.label or (L.tab.." "..v.bagID) section="main"
    else name,section=category(v)
      if name==L.other and v.loading then name=L.itemLoading end
    end
    local b=buckets[section] or {order={}}
    buckets[section]=b
    local key=":"..name
    if not b[key] then b.order[#b.order+1]=name b[key]={} end
    table.insert(b[key],v)
  end
  local rank={[L.shields]=-25,["Weapon"]=-35,["Arma"]=-35,[L.hearth]=-50,[L.potion]=-40,[L.food]=-30,[L.quest]=10,[L.junk]=20}
  for i,r in ipairs(c.rules) do rank[r.name]=i end
  for _,section in ipairs(sections) do
    local b=buckets[section]
    if b then
      local title=sectionTitles[section]
      local sectionKey="@"..section
      if title then rows[#rows+1]={section=title,key=sectionKey} end
      if not title or not c.collapsed[sectionKey] then
        table.sort(b.order,function(a,d)
          local x,y=rank[a] or 0,rank[d] or 0
          if x==y then return a<d end
          return x<y
        end)
        local row
        for _,name in ipairs(b.order) do
          local group=b[":"..name]
          if next(JADEBAGS_548_LOCKS) then keepPins(group) end
          local count=#group
          local isEmpty=section=="end"
          local compact=isEmpty and c.compress and not B.expandedEmpty
          local closed=not isEmpty and c.collapsed[name]
          local n=closed and 0 or compact and 1 or count
          local ideal=math.ceil(labelWidth((closed and "+ " or "")..name)/(c.icons+c.gap))
          local need=ideal
          if c.compact then need=math.min(need,math.max(n,1)) end
          local span=math.min(columns,math.max(n,need))
          if not row or row.used+span>columns or isEmpty or B.source=="all" or B.source=="guild" then
            row={header=name,heads={},used=0,divide=(section=="misc" or isEmpty) and true or false}
            rows[#rows+1]=row
          end
          local offset=row.used
          row.heads[#row.heads+1]={name=name,ideal=ideal,start=offset,span=span,empty=isEmpty,closed=closed,count=count}
          row.used=offset+span
          for j=1,n do
            if offset==columns then
              row={used=columns}
              rows[#rows+1]=row
              offset=0
            end
            local v=group[j]
            v.groupRank=j
            v.xSlot=offset
            v.bundle=compact and count or nil
            row[#row+1]=v
            offset=offset+1
          end
        end
      end
    end
  end
  -- Spend only unused columns on long labels. Never create an extra row.
  if c.compact then
    for _,row in ipairs(rows) do
      if row.heads and #row.heads>1 and row.used<columns then
        local spare=columns-row.used
        local shift=0
        local item=1
        for _,h in ipairs(row.heads) do
          local stop=h.start+h.span
          while row[item] and row[item].xSlot<stop do
            row[item].xSlot=row[item].xSlot+shift
            item=item+1
          end
          h.start=h.start+shift
          local grow=math.min(spare,math.max(0,h.ideal-h.span))
          h.span=h.span+grow
          spare,shift=spare-grow,shift+grow
        end
        row.used=row.used+shift
      end
    end
  end
  return rows
end
