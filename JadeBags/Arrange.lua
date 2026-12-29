local _,app=...
local rank=app.Sorting
local function kind(item)
  return (item.kind or "").."\t"..(item.sub or "").."\t"..(item.equip or "")
end
function rank.AddSortKeys(batch)
  for n,v in ipairs(batch) do v.position=n end
end
function rank.OrderOneListOffline(batch,order)
  local reverse=app.cfg.reverse
  local by={}
  for _,v in ipairs(batch) do
    local title=v.name or ""
    local primary
    local priority=v.itemID==6948 and 0 or 1
    if order=="quality" then
      -- Sort strictly by rarity, including the Hearthstone. Unknowns stay last.
      priority=0
      if v.quality and v.quality>=0 then primary=-v.quality
      elseif reverse then primary=-math.huge
      else primary=math.huge end
    elseif order=="item-level" then primary=-(v.level or 0)
    elseif order=="name" then primary=title
    else primary=kind(v) end
    by[v]={priority,primary,kind(v),title,v.itemLink or "",-(v.itemCount or 0)}
  end
  table.sort(batch,function(x,y)
    local a,b=by[x],by[y]
    for i=1,#a do
      if a[i]~=b[i] then
        if reverse then return b[i]<a[i] end
        return a[i]<b[i]
      end
    end
    return x.position<y.position
  end)
  return batch
end
