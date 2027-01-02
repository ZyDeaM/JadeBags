local T=JadeLedger.internal
local Q=JadeLedger.Search
local lower=strlower or string.lower
local terms,compiled={},{}
local function term(names,fn)
  for key in names:gmatch("[^,]+") do terms[key]=fn end
end
term("junk,basura",function(i) return i.quality==0 end)
term("gear,equipment,equipo",function(i) return (i.equip or "")~="" and i.equip~="INVTYPE_BAG" end)
term("pet,mascota",function(i) return i.itemID==T.Constants.BattlePetCageID end)
term("set,conjunto",function(i) return i.setName~=nil end)
term("upgrade,mejora",function(i) return i.upgrade or false end)
term("locked,bloqueado",function(i) return i.pinned or i.locked or false end)
term("usable,utilizable",function(i) return not i.unusable and (i.required or 0)<=UnitLevel("player") end)
term("quest,misión,mision",function(i) return i.quest or QUESTS_LABEL and i.kind==QUESTS_LABEL or false end)
for _,kind in ipairs({"boe","bop","bou","boa","soulbound"}) do
  local value=kind
  term(kind,function(i) return i.binding==value end)
end
term("new,nuevo",function(i) return i.fresh or false end)
for n=0,7 do
  local q=n
  local name=_G["ITEM_QUALITY"..n.."_DESC"]
  if name then terms[lower(name)]=function(i) return i.quality==q end end
end
function T.Search.GetKeywords() local out={} for k in pairs(terms) do out[k]=true end return out end
Q.GetKeywords=T.Search.GetKeywords
Q.Constants={KeywordGroupOrder={"quality","type","level"}}
-- Keep item facts on the owner's slot. Never save a rendered row (owner,
-- highlights, Pawn results and pin state belong to the current view).
local waiting,requested={},{}
local function itemFacts(v)
  local name,link,quality,level,req,kind,sub,stack,equip=GetItemInfo(v.itemLink or v.itemID)
  if (not kind or kind=="") and v.itemLink then
    name,link,quality,level,req,kind,sub,stack,equip=GetItemInfo(v.itemID)
  end
  if not kind or kind=="" then return false end
  v.kind,v.sub,v.equip=kind,sub,equip
  v.level,v.required=level,req
  v.quality=quality or v.quality
  if not v.itemLink or not v.itemLink:find("[",1,true) then v.name=name or v.name end
  return true
end
function Q.Capture(v,previous)
  local id=v.itemID
  if not id or v.kind or (v.itemLink and v.itemLink:find("battlepet:",1,true)) then return end
  if previous and previous.kind and previous.itemID==id and previous.itemLink==v.itemLink then
    v.kind,v.sub,v.equip=previous.kind,previous.sub,previous.equip
    v.level,v.required,v.quality=previous.level,previous.required,previous.quality or v.quality
    v.name=v.name or previous.name
    return
  end
  local batch=waiting[id]
  if not batch and (itemFacts(v) or requested[id]) then return end
  -- Several stacks may need the same ID. Weak keys let discarded scans and
  -- removed characters disappear without being retained by this queue.
  if not batch then
    batch={slots=setmetatable({},{__mode="k"}),delay=0,attempts=0}
    waiting[id]=batch
  end
  batch.slots[v]=true
  return true
end
function Q.ItemReceived(id)
  local batch=waiting[id]
  if batch then batch.delay=0 end
end
local loader
function Q.LoadPending(elapsed)
  if not next(waiting) then return end
  local changed,budget=false,5
  for id,batch in pairs(waiting) do
    batch.delay=batch.delay-elapsed
    if batch.delay<=0 and budget>0 then
      budget=budget-1
      local unresolved=false
      for v in pairs(batch.slots) do
        if v.kind or itemFacts(v) then batch.slots[v]=nil changed=true
        else unresolved=true end
      end
      if not unresolved or batch.attempts>=3 then
        waiting[id]=nil
        changed=true
      else
        if not requested[id] then
          requested[id]=true
          loader=loader or CreateFrame("GameTooltip","JadeLedger548ItemLoader",UIParent,"GameTooltipTemplate")
          loader:SetOwner(UIParent,"ANCHOR_NONE")
          loader:ClearLines()
          pcall(loader.SetHyperlink,loader,"item:"..id)
          loader:Hide()
        end
        batch.attempts=batch.attempts+1
        batch.delay=.5*batch.attempts
      end
    end
  end
  return changed
end
function Q.GetClassSubClass(i)
  -- Pet cages have a battlepet:species:level:quality:... link. GetItemInfo
  -- cannot resolve it, and two pets must never be merged into a stack.
  if i.itemLink and i.itemLink:find("battlepet:",1,true) then
    i.itemID=T.Constants.BattlePetCageID
    i.name=i.itemLink:match("%[(.-)%]") or i.name or tostring(i.itemID)
    local quality=i.itemLink:match("battlepet:%d+:%d+:(%d+)")
    i.quality=tonumber(quality) or i.quality
    i.stack=1
    return
  end
  if i.itemID then
    local name,link,q,level,req,kind,sub,stack,equip,tex,price=GetItemInfo(i.itemLink or i.itemID)
    i.name=name or i.name or (i.itemLink or ""):match("%[(.-)%]") or tostring(i.itemID)
    i.kind,i.sub,i.equip=kind or i.kind,sub or i.sub,equip or i.equip
    i.level,i.required,i.stack=level or i.level,req or i.required,stack or i.stack
    i.quality,i.iconTexture,i.price=q or i.quality,tex or i.iconTexture,price or i.price
    i.itemLink=i.itemLink or link
  end
end
function Q.GetBaseInfoFromList(items)
  local t={}
  for _,v in ipairs(items) do if v.itemID then t[#t+1]=Q.GetBaseInfo(v) end end
  return t
end
local fields={id="itemID",ilvl="level",nivel="level",lvl="level",q="quality",calidad="quality",
  count="itemCount",cantidad="itemCount",req="required",bag="bagID",bolsa="bagID",[""]="level"}
function T.Search.ApplyKeyword(text)
  text=lower(text)
  if terms[text] then return terms[text] end
  local key,op,value=text:match("^(%a*)%s*([:=<>]+)%s*(%d+)$")
  if fields[key] then
    local field,number=fields[key],tonumber(value)
    return function(i)
      local v=i[field]
      if not v then return false end
      if op==">=" then return v>=number elseif op=="<=" then return v<=number
      elseif op=="<" then return v<number elseif op==">" then return v>number end
      return v==number
    end
  end
  local attr,needle=text:match("^([%a]+):(.+)")
  local field=({tipo="kind",type="kind",name="name",nombre="name",sub="sub",set="setName",conjunto="setName",owner="owner",pj="owner",slot="equip"})[attr]
  if field then return function(i) return lower(i[field] or ""):find(needle,1,true)~=nil end end
  if attr=="tip" then
    return function(i)
      if not i.itemLink then return false end
      local lines=T.Utilities.DumpClassicTooltip(function(t) t:SetHyperlink(i.itemLink) end).lines
      for _,line in ipairs(lines) do if lower(line.leftText or ""):find(needle,1,true) then return true end end
      return false
    end
  end
  return function(i)
    if text=="" or tostring(i.itemID)==text then return true end
    local data=(i.name or "").." "..(i.kind or "").." "..(i.sub or "").." "..(i.owner or "")
    return lower(data):find(text,1,true)~=nil
  end
end
function Q.ClearCache() compiled={} end
local count=0
function Q.CheckItem(i,query)
  if not query or query=="" then return true end
  query=lower(query)
  if not i.name then Q.GetClassSubClass(i) end
  if not compiled[query] then
    if count>=100 then Q.ClearCache() count=0 end
    local safe=query:sub(1,120)
    local _,depth=safe:gsub("%(","")
    if depth>16 then return false end
    compiled[query]=T.Search.Compile(safe)
    count=count+1
  end
  return compiled[query](i)
end
