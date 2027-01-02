local _,B=...
local L=B.L
local worker=CreateFrame("Frame","JadeBags548Sort")
local task
local batchSize=4
local function capacity(id)
  local size=id==-1 and (NUM_BANKGENERIC_SLOTS or 28) or GetContainerNumSlots(id)
  if not size or size<=0 then return 0 end
  if id~=0 and id~=-1 then
    local _,family=GetContainerNumFreeSlots(id)
    if family~=0 then return 0 end
  end
  return size
end
local function snapshot(ids)
  local slots,sizes={},{}
  for _,id in ipairs(ids) do
    sizes[id]=capacity(id)
    for slot=1,sizes[id] do
      local pinned=B.Locked(id,slot)
      if not pinned then
        local tex,n,locked,q,_,_,link=GetContainerItemInfo(id,slot)
        if locked then return nil,L.locked end
        local itemID=GetContainerItemID(id,slot)
        local v
        if tex or itemID or link then
          link=link or GetContainerItemLink(id,slot)
          if not link or not n or n<1 then return nil,L.pending,id,slot end
          v={itemLink=link,itemCount=n,itemID=itemID,quality=q}
          JadeLedger.Search.GetClassSubClass(v)
          if not v.itemID or not v.stack then return nil,L.pending,id,slot end
        end
        slots[#slots+1]={bag=id,slot=slot,expected=v,planned=v,round=0}
      end
    end
  end
  return slots,sizes
end

-- Plan against private slot references. Expected contents only advance on dispatch.
local function plan(slots,mode)
  local rounds,partial,items={},{},{}
  local function queue(a,b)
    local n=math.max(a.round,b.round)+1
    a.round,b.round=n,n
    local row=rounds[n] or {}
    rounds[n]=row
    row[#row+1]={a,b,a.planned,b.planned}
  end
  local function changeCount(v,n)
    if n<=0 then return end
    local result={}
    for k,value in pairs(v) do result[k]=value end
    result.itemCount=n
    return result
  end
  for _,s in ipairs(slots) do
    local v=s.planned
    if v and v.stack>v.itemCount then
      local dst=partial[v.itemLink]
      if dst then
        local count=dst.planned.itemCount+v.itemCount
        dst.planned=changeCount(dst.planned,math.min(count,v.stack))
        s.planned=changeCount(v,count-v.stack)
        queue(s,dst)
        if count>=v.stack then partial[v.itemLink]=s.planned and s or nil end
      else partial[v.itemLink]=s end
    end
  end
  for _,s in ipairs(slots) do
    if s.planned then items[#items+1]=s.planned end
  end
  B.Sorting.AddSortKeys(items)
  B.Sorting.OrderOneListOffline(items,mode)

  -- Leave equivalent stacks in place. Match other slots to their destinations.
  local function key(v) return v and v.itemLink.."#"..v.itemCount or "-" end
  local destinations={}
  for i,s in ipairs(slots) do
    local target=key(items[i])
    if target~=key(s.planned) then
      local list=destinations[target] or {}
      destinations[target]=list
      list[#list+1]=s
      s.unplaced=true
    end
  end
  for _,s in ipairs(slots) do
    if s.unplaced then s.to=table.remove(destinations[key(s.planned)]) end
  end
  -- Rotate each cycle with two reversals. Pairs within a reversal are disjoint.
  local function reverse(cycle,first)
    local last=#cycle
    while first<last do
      local a,b=cycle[first],cycle[last]
      if key(a.planned)~=key(b.planned) then
        if not a.planned then a,b=b,a end
        a.planned,b.planned=b.planned,a.planned
        queue(a,b)
      end
      first,last=first+1,last-1
    end
  end
  for _,s in ipairs(slots) do
    if s.unplaced then
      local cycle,p={},s
      repeat
        cycle[#cycle+1]=p
        p.unplaced=nil
        p=p.to
      until p==s
      reverse(cycle,1)
      reverse(cycle,2)
    end
  end
  return rounds
end
function B.StopSort(reason)
  if not task then return end
  if reason then B.Print(reason) end
  task=nil
  if B.SortStatus then B.SortStatus(false) end
  B.SyncSlotGuards()
  worker:SetScript("OnUpdate",nil)
end
local function safe()
  return B.IsLive() and not InCombatLockdown() and not GetCursorInfo() and not SpellCanTargetItem()
end
local function check(s)
  if B.Locked(s.bag,s.slot) then return L.changed end
  local tex,n,locked,_,_,_,link=GetContainerItemInfo(s.bag,s.slot)
  if locked then return L.locked end
  local v=s.expected
  if v then
    if n~=v.itemCount or (link or GetContainerItemLink(s.bag,s.slot))~=v.itemLink then return L.changed end
  elseif tex or link or GetContainerItemID(s.bag,s.slot) then return L.changed end
end
local function dispatch(op)
  local a,b=op[1],op[2]
  PickupContainerItem(a.bag,a.slot)
  if GetCursorInfo()~="item" then return L.failed end
  PickupContainerItem(b.bag,b.slot)
  if GetCursorInfo()=="item" then PickupContainerItem(a.bag,a.slot) end
  if GetCursorInfo() then return L.cursor end
  a.expected,b.expected=op[3],op[4]
end
local function step(_,elapsed)
  local t=task
  if not safe() or B.source~=t.source or B.cfg~=t.profile or B.cfg.reverse~=t.reverse or B.cfg.mode~=t.mode then
    return B.StopSort(L.cancelled)
  end
  t.wait=t.wait+elapsed
  t.delay=t.delay-elapsed
  if t.delay>0 then return end
  t.delay=.025
  if not t.rounds then
    local slots,sizes,bag,slot=snapshot(t.ids)
    if not slots then
      if t.wait>3 then
        local reason=sizes
        if bag then reason=reason.." "..L.slot:format(bag,slot) end
        B.StopSort(reason)
      end
      return
    end
    t.slots,t.sizes=slots,sizes
    t.rounds=plan(slots,t.mode=="manual" and "type" or t.mode)
  else
    for _,id in ipairs(t.ids) do
      if capacity(id)~=t.sizes[id] then return B.StopSort(L.capacity) end
    end
    -- A server can acknowledge swaps out of order. Never replay an unconfirmed move.
    for _,s in ipairs(t.slots) do
      local err=check(s)
      if err then
        if t.wait>3 then B.StopSort(err) end
        return
      end
    end
  end
  local row=t.rounds[t.round]
  if not row then return B.StopSort(L.complete) end
  for i=1,batchSize do
    local op=row[t.index]
    if not safe() or task~=t then return B.StopSort(L.cancelled) end
    local err=check(op[1]) or check(op[2])
    if err then
      if t.wait>3 then B.StopSort(err) end
      return
    end
    err=dispatch(op)
    if err then return B.StopSort(err) end
    t.wait,t.delay=0,.04
    t.index=t.index+1
    if t.index>#row then
      t.round,t.index=t.round+1,1
      break
    end
  end
end
function B.StartSort()
  if task then return B.StopSort(L.cancelled) end
  if not safe() or B.api.IsBagEventPending() then return B.Print(L.unsafe) end
  task={source=B.source,profile=B.cfg,reverse=B.cfg.reverse,mode=B.cfg.mode,
    ids=B.source=="bank" and B.Constants.AllBankIndexes or B.Constants.AllBagIndexes,
    wait=0,delay=0,round=1,index=1}
  worker:SetScript("OnUpdate",step)
  if B.SortStatus then B.SortStatus(true) end
  B.SyncSlotGuards()
end
