local _,B=...
local U,L=B.UI,B.L
local W,slots,active
local capacity,waiting={},false
local updateGuard
local function valid(f)
  local v=f.data
  if not v or not v.live or not B.IsLive() or B.source~=v.source then return false end
  return GetContainerItemID(v.bagID,v.slot)==v.itemID and
    (not v.itemLink or v.itemLink==GetContainerItemLink(v.bagID,v.slot))
end
local function newGlow(f)
  local v=f.data
  if not B.cfg.showNew or not v.fresh or v.dim or not JadeLedger.MarkSeen548 then
    if f.newGlow then f.newGlow:Hide() end
    return
  end
  if not f.newGlow then
    f.newGlow=f:CreateTexture(nil,"ARTWORK",nil,1)
    f.newGlow:SetTexture(U.path.."NewGlow")
  end
  local pad=math.floor(f.size/10+.5)
  if f.glowPad~=pad then
    f.glowPad=pad
    f.newGlow:ClearAllPoints()
    f.newGlow:SetPoint("TOPLEFT",-pad,pad)
    f.newGlow:SetPoint("BOTTOMRIGHT",pad,-pad)
  end
  f.newGlow:Show()
end
-- FrameXML's 5.4.8 OnEnter writes a shared newItemTexture global. Build
-- the tooltip directly so an addon refresh never writes that global.
local function bagTip(f,v,motion)
  if motion and C_NewItems and C_NewItems.RemoveNewItem then
    C_NewItems.RemoveNewItem(v.bagID,v.slot)
  end
  local _,cost,species,level,quality,hp,power,speed,name=GameTooltip:SetBagItem(v.bagID,v.slot)
  if species and species>0 then
    BattlePetToolTip_Show(species,level,quality,hp,power,speed,name)
    return
  elseif BattlePetTooltip then BattlePetTooltip:Hide() end
  local repair=InRepairMode() and cost and cost>0
  if repair then
    GameTooltip:AddLine(REPAIR_COST,"",1,1,1)
    SetTooltipMoney(GameTooltip,cost)
  end
  if IsModifiedClick("DRESSUP") and f.hasItem then ShowInspectCursor()
  elseif not repair and MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab==1 then
    ShowContainerSellCursor(v.bagID,v.slot)
  elseif f.readable then ShowInspectCursor()
  else ResetCursor() end
end
local function tooltip(f,motion)
  local v=f.data
  if not v then return end
  local right=f:GetRight()
  GameTooltip:SetOwner(f,right and right>=GetScreenWidth()/2 and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
  if v.bundle then
    GameTooltip:SetText(v.bundle.." "..L.stacked)
    GameTooltip:AddLine(L.expand,1,.8,.3)
    GameTooltip:Show()
    return
  end
  if v.live and not valid(f) then updateGuard(f) GameTooltip:Hide() return end
  -- Only a real pointer entry acknowledges loot, never a tooltip refresh.
  if motion and v.live and v.source=="bags" and v.fresh and JadeLedger.MarkSeen548
      and JadeLedger.MarkSeen548(v.bagID,v.slot,v.itemID) then
    v.fresh=false
    newGlow(f)
    if B.RefreshRulePreview then B.RefreshRulePreview() end
    local q=B.query:lower()
    if q:find("new",1,true) or q:find("nuevo",1,true) then B.Filter() end
  end
  if v.live then
    if v.bagID==-1 then GameTooltip:SetInventoryItem("player",BankButtonIDToInvSlotID(v.slot,false))
    else bagTip(f,v,motion) end
  elseif v.itemLink then GameTooltip:SetHyperlink(v.itemLink)
  elseif v.currencyLink then GameTooltip:SetHyperlink(v.currencyLink)
  else GameTooltip:SetText(v.name or L.empty,1,1,1) end
  if v.setName then GameTooltip:AddLine(v.setName,.4,1,.5) end
  if v.currencyID then JadeLedger.Tooltips.AddCurrencyLines(GameTooltip,v.currencyID) end
  if v.live then
    local hint=f.pendingUse and (GetLocale():sub(1,2)=="es" and "Disponible al salir de combate" or "Available after combat") or (v.pinned and L.unpin or L.pin)
    GameTooltip:AddLine(L.slot:format(v.bagID,v.slot).." · "..hint,.45,.85,.78)
  else
    GameTooltip:AddLine(v.owner.." · "..B.labels[v.source].." · "..L.read,.55,.85,.92)
    if v.expires then GameTooltip:AddLine(L.expires.." "..date("%d/%m %H:%M",v.expires),1,.7,.2) end
    if v.sender then GameTooltip:AddLine(v.sender,1,.8,.4) end
  end
  GameTooltip:Show()
end
-- A separate button handles addon-only clicks. Never forward a click or a drag
-- through Lua to Blizzard's item handlers: that taints the protected use path.
local function guardClick(self)
  local f=self:GetParent()
  local v=f.data
  if not v then return end
  if B.IsSorting() then B.StopSort() return end
  if v.bundle then
    B.expandedEmpty=true
    B.Refresh()
  elseif IsAltKeyDown() and not GetCursorInfo() and valid(f) then
    B.StopSort()
    B.Pin(v.bagID,v.slot,v.groupRank)
  end
end
local function enter(self,motion) tooltip(self,motion~=false) end
local function guardEnter(self,motion)
  local f=self:GetParent()
  if not IsAltKeyDown() then updateGuard(f) end
  enter(f,motion)
end
local function guardLeave() GameTooltip:Hide() ResetCursor() end
-- A right-click on a bag item can sell or transfer it while a service is open.
local function canUsePin(f)
  local v=f.data
  if not v or not v.pinned or v.source~="bags" or v.empty or v.bundle then return false end
  if IsAltKeyDown() or GetCursorInfo() or IsModifiedClick() or SpellCanTargetItem() then return false end
  if JadeLedger.Open548.bank or JadeLedger.Open548.guild or JadeLedger.Open548.void then return false end
  if MerchantFrame and MerchantFrame:IsShown() or TradeFrame and TradeFrame:IsShown()
    or MailFrame and MailFrame:IsShown() or AuctionFrame and AuctionFrame:IsShown() then return false end
  return valid(f)
end
local function block() end
local function pinnedUse(f)
  -- A sibling keeps the same physical bag and slot as the native button.
  -- Leave the XML OnClick intact. Only a hardware right-click reaches it.
  local u=CreateFrame("Button",f:GetName().."Use",f.holder,"ContainerFrameItemButtonTemplate")
  u:SetID(f:GetID())
  u:SetAllPoints(f)
  u:SetFrameLevel(f:GetFrameLevel()+2)
  u:SetAlpha(0)
  u:HookScript("OnHide",function() if GameTooltip.IsOwned and GameTooltip:IsOwned(f) then GameTooltip:Hide() end end)
  u:RegisterForClicks("RightButtonUp")
  u:SetScript("OnDragStart",block)
  u:SetScript("OnReceiveDrag",block)
  u:SetScript("OnEnter",function(_,motion) enter(f,motion) end)
  u:SetScript("OnLeave",guardLeave)
  u:SetScript("OnMouseDown",function(self,key)
    B.StopSort()
    if key=="RightButton" and canUsePin(f) then self:RegisterForClicks("RightButtonUp")
    else self:RegisterForClicks() end
  end)
  u:SetScript("OnMouseUp",function(self)
    if not canUsePin(f) then self:RegisterForClicks() end
  end)
  return u
end
updateGuard=function(f)
  local v=f.data
  if not v or not v.live then return end
  if f.placeholder then return end
  f.pendingUse=nil
  local blocked=B.IsSorting() or v.bundle or IsAltKeyDown() or not valid(f)
  if not blocked and v.pinned and v.source=="bags" and not v.empty then
    if not f.pinUse and not InCombatLockdown() then f.pinUse=pinnedUse(f) end
    if f.pinUse then f.pinUse:Show() else waiting=true f.pendingUse=true end
  elseif f.pinUse then f.pinUse:Hide() end
  if blocked or v.pinned then
    if not f.guard then
      local guard=CreateFrame("Button",nil,f)
      f.guard=guard
      guard:SetAllPoints()
      guard:RegisterForClicks("LeftButtonUp","RightButtonUp")
      guard:RegisterForDrag("LeftButton")
      guard:SetScript("OnDragStart",block)
      guard:SetScript("OnReceiveDrag",block)
      guard:SetScript("OnClick",guardClick)
      guard:SetScript("OnEnter",guardEnter)
      guard:SetScript("OnLeave",guardLeave)
    end
    f:Disable()
    f.guard:Show()
  elseif f.guard and f.guard:IsShown() then
    f.guard:Hide()
    f:Enable()
  end
end
-- While items are being moved, a click cancels the sort on the guard.
-- Once idle, the original button has no addon mouse-down or pre-click code.
function B.SyncSlotGuards()
  if W and W:IsShown() then
    for _,f in pairs(active) do updateGuard(f) end
  end
end
-- Some clients lose the Alt key-up event during a task switch. Poll only
-- the modifier bit while open. Reconcile native buttons on transitions.
local lastAlt=false
function B.SyncAlt()
  local down=not not IsAltKeyDown()
  if down==lastAlt then return end
  lastAlt=down
  B.SyncSlotGuards()
end
-- Keep only the most recent local failure. The tooltip owner is a hint,
-- not proof of the item that triggered the event. Never retry an action.
local function recordBlock(event,action)
  if not JADEBAGS_548_CONFIG then return end
  local info={event=event,action=action,combat=not not InCombatLockdown(),
    sorting=B.IsSorting(),source=B.source,taint={}}
  JADEBAGS_548_CONFIG.lastBlock=info
  if W:IsShown() then
    local focus=GetMouseFocus and GetMouseFocus()
    for _,f in pairs(active) do
      if f.data and f.data.live and (focus==f or (f.pinUse and focus==f.pinUse)
          or GameTooltip:IsOwned(f)) then
        local v=f.data
        info.hover={bag=v.bagID,slot=v.slot,id=v.itemID,pinned=not not v.pinned,valid=valid(f),
          prepared=not not f.prepared,pinButton=focus~=nil and focus==f.pinUse}
        break
      end
    end
  end
  if issecurevariable then
    for _,key in ipairs({"IsModifiedClick","ContainerFrameItemButton_OnClick",
        "MerchantFrame_ResetRefundItem","MerchantFrame","UseContainerItem","GetContainerItemInfo"}) do
      local secure,owner=issecurevariable(key)
      if not secure then info.taint[key]=owner or "unknown" end
    end
  end
end
function B.InitSlots(window)
  W=window
  slots,active={},{}
  -- Block stale targets immediately, including the gap before the cache refresh.
  for _,event in ipairs({"MODIFIER_STATE_CHANGED","BAG_UPDATE","PLAYERBANKSLOTS_CHANGED","BANKFRAME_CLOSED","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED"}) do
    W:RegisterEvent(event)
  end
  W:RegisterEvent("ADDON_ACTION_FORBIDDEN")
  W:RegisterEvent("ADDON_ACTION_BLOCKED")
  W:HookScript("OnEvent",function(_,event,arg,action)
    if event=="ADDON_ACTION_FORBIDDEN" or event=="ADDON_ACTION_BLOCKED" then
      if arg=="JadeBags" then recordBlock(event,action) end
      return
    end
    if event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_ENABLED" then
      local retry=waiting
      B.PrepareBags()
      if retry and not waiting then B.Refresh() end
      return
    elseif event=="BAG_UPDATE" and arg and arg>=0 and arg<=4 and B.cfg and
        GetContainerNumSlots(arg)>(capacity[arg] or 0) then
      B.PrepareBags(arg)
    end
    if not W:IsShown() then return end
    if event=="MODIFIER_STATE_CHANGED" then
      if arg=="LALT" or arg=="RALT" then
        lastAlt=not not IsAltKeyDown()
      else return end
    end
    for _,f in pairs(active) do
      if event~="BAG_UPDATE" or arg==nil or f.data.bagID==arg then updateGuard(f) end
    end
  end)
end
local function makeSlot(key,v,parent)
  local holder=CreateFrame("Frame",nil,parent or W)
  local name="JadeBags548"..key
  local live=v.live
  local template="ItemButtonTemplate"
  if live then
    template=v.bagID==-1 and "BankItemButtonGenericTemplate" or "ContainerFrameItemButtonTemplate"
  end
  local f=CreateFrame("Button",name,holder,template)
  if live then
    holder:SetID(v.bagID)
    f:SetID(v.slot)
  end
  f:ClearAllPoints()
  f:SetPoint("CENTER")
  f.holder=holder
  -- Keep Blizzard's native click, split, drag and cooldown code only.
  local normal=_G[name.."NormalTexture"]
  if normal then normal:Hide() normal:SetTexture(nil) end
  local pushed=f:GetPushedTexture()
  if pushed then pushed:Hide() pushed:SetTexture(nil) end
  local highlight=f:GetHighlightTexture()
  if highlight then highlight:Hide() highlight:SetTexture(nil) end
  local icon=_G[name.."IconTexture"]
  f.art=icon
  icon:ClearAllPoints()
  icon:SetPoint("TOPLEFT",2,-2)
  icon:SetPoint("BOTTOMRIGHT",-2,2)
  icon:SetTexCoord(.08,.92,.08,.92)
  f.well=f:CreateTexture(nil,"BACKGROUND")
  f.well:SetTexture(U.path.."Well")
  f.well:SetAllPoints()
  f.rim=f:CreateTexture(nil,"ARTWORK")
  f.rim:SetTexture(U.path.."Trim")
  f.rim:SetAllPoints()
  f.warning=f:CreateTexture(nil,"OVERLAY",nil,-6)
  f.warning:SetTexture("Interface\\Buttons\\WHITE8X8")
  f.warning:SetVertexColor(.95,.03,.025,.2)
  f.warning:SetAllPoints(icon)
  f.warning:Hide()
  local count=_G[name.."Count"]
  f.stackLabel=count
  count:ClearAllPoints()
  count:SetPoint("BOTTOMRIGHT",-3,2)
  count:SetFontObject(NumberFontNormal)
  f.level=U.text(f,"NumberFontNormalSmall")
  f.level:SetPoint("TOPLEFT",3,-2)
  f.bind=U.text(f,"GameFontHighlightSmallOutline")
  f.bind:SetPoint("BOTTOMLEFT",3,3)
  f.mark=U.text(f,"NumberFontNormalSmall")
  f.mark:SetPoint("TOPRIGHT",-3,-2)
  f.arrow=U.glyph(f,"Upgrade",16,"OVERLAY")
  f.arrow:Hide()
  f.lock=U.glyph(f,8,13,"OVERLAY")
  f.lock:SetPoint("TOPRIGHT",-2,-2)
  U.emblem(f.lock,15)
  local glow=U.solid(f,"HIGHLIGHT",1,.92,.6,.22)
  glow:SetPoint("TOPLEFT",1,-1)
  glow:SetPoint("BOTTOMRIGHT",-1,1)
  -- Keep the dimmer over stack counts, binding labels and the cooldown sweep.
  f.shade=CreateFrame("Frame",nil,f)
  f.shade:SetAllPoints()
  f.shade:SetFrameLevel(f:GetFrameLevel()+3)
  local veil=U.solid(f.shade,"OVERLAY",0,0,0,.76)
  veil:SetAllPoints()
  f.shade:Hide()
  f:SetScript("OnEnter",enter)
  f.UpdateTooltip=function(self) tooltip(self,false) end
  if live then
    if v.bagID~=-1 then _G[name.."NewItemTexture"]:Hide() end
    _G[name.."IconQuestTexture"]:Hide()
  else
    f:SetScript("OnLeave",function() GameTooltip:Hide() end)
    f:SetScript("OnClick",function(self)
      if self.data and self.data.bundle then B.expandedEmpty=true B.Refresh() return end
      if self.data and self.data.itemLink then HandleModifiedItemClick(self.data.itemLink) end
    end)
  end
  return f
end

local function liveKey(bag,slot)
  if bag==-1 then return "Bank"..slot end
  return bag==0 and "Live"..slot or "Live"..bag.."_"..slot
end

-- Initialize the actual XML buttons, including empty slots, before combat.
-- Keep them visible for a frame off-screen without opening the bag window.
local staging,queue
local function attach(f)
  f.holder:Hide()
  f.holder:ClearAllPoints()
  f.holder:SetParent(W)
  if f.pinUse then f.pinUse:Hide() end
  f.prepared=true
end
local function finishPrep(self)
  if not self.drawn then self.drawn=true return end
  self:SetScript("OnUpdate",nil)
  for _,f in ipairs(queue) do
    if not f.prepared then attach(f) end
  end
  queue=nil
  self:Hide()
end
function B.PrepareBags(only)
  if not B.cfg or not JADEBAGS_548_LOCKS then return end
  if InCombatLockdown() then waiting=true return end
  if not only then waiting=false end
  for bag=only or 0,only or 4 do
    local count=GetContainerNumSlots(bag) or 0
    for slot=(capacity[bag] or 0)+1,count do
      local key=liveKey(bag,slot)
      if not slots[key] then
        if not staging then
          staging=CreateFrame("Frame",nil,UIParent)
          staging:SetSize(36,36)
          staging:SetPoint("TOPLEFT",UIParent,"TOPRIGHT",64,0)
        end
        if not queue then
          queue={}
          staging:Show()
          staging:SetScript("OnUpdate",finishPrep)
        end
        staging.drawn=nil
        local f=makeSlot(key,{live=true,bagID=bag,slot=slot},staging)
        f.holder:SetSize(36,36)
        f.holder:SetPoint("CENTER")
        f:SetSize(36,36)
        if B.Locked(bag,slot) then f.pinUse=pinnedUse(f) end
        slots[key]=f
        queue[#queue+1]=f
      end
    end
    capacity[bag]=math.max(capacity[bag] or 0,count)
  end
end
function B.NeedNativeBags()
  return InCombatLockdown() and (capacity[0] or 0)==0
end
local function cooldown(f,v)
  if not v.live or f.placeholder then return end
  local cd=_G[f:GetName().."Cooldown"]
  if v.bagID>=0 and v.itemID then
    local start,duration,enable=GetContainerItemCooldown(v.bagID,v.slot)
    CooldownFrame_SetTimer(cd,start or 0,duration or 0,enable or 0)
  else cd:Hide() end
end
function B.UpdateCooldowns()
  if W:IsShown() then
    for _,f in pairs(active) do cooldown(f,f.data) end
  end
end
function B.Dim()
  for _,f in pairs(active) do
    if (f.shade:IsShown() and true or false)~=(f.data.dim and true or false) then
      if f.data.dim then f.shade:Show() else f.shade:Hide() end
      newGlow(f)
    end
  end
end
function B.StartSlots()
  lastAlt=not not IsAltKeyDown()
  for _,f in pairs(active) do f.used=false end
end
function B.EndSlots()
  for k,f in pairs(active) do
    if not f.used then
      f.holder:Hide()
      f.data=nil
      active[k]=nil
    end
  end
  B.Dim()
end
local mirror={TOPLEFT="BOTTOMRIGHT",TOPRIGHT="BOTTOMLEFT",BOTTOMLEFT="TOPRIGHT",BOTTOMRIGHT="TOPLEFT"}
local function anchor(region,pos)
  region:ClearAllPoints()
  region:SetPoint(pos,pos:find("LEFT") and 3 or -3,pos:find("TOP") and -2 or 2)
end
function B.PositionBadges(level,arrow,bind,showLevel,upgrade,showBind,count,lock,quest)
  local corner=B.cfg.levelCorner
  if not mirror[corner] then corner="TOPLEFT" end
  local opposite=mirror[corner]
  anchor(level,corner) anchor(arrow,opposite)
  local used={}
  if showLevel then used[corner]=true end
  if upgrade then used[opposite]=true end
  local function reserve(region,a,b,c,d)
    local pos=not used[a] and a or not used[b] and b or not used[c] and c or not used[d] and d
    if not pos then region:Hide() return end
    used[pos]=true anchor(region,pos) region:Show()
  end
  if count then reserve(count,"BOTTOMRIGHT","TOPRIGHT","BOTTOMLEFT","TOPLEFT") end
  if lock then reserve(lock,"TOPRIGHT","TOPLEFT","BOTTOMRIGHT","BOTTOMLEFT") end
  if showBind then reserve(bind,"BOTTOMLEFT","TOPLEFT","BOTTOMRIGHT","TOPRIGHT") end
  if quest then reserve(quest,"TOPRIGHT","TOPLEFT","BOTTOMLEFT","BOTTOMRIGHT") end
end
function B.Place(index,v,x,y)
  -- A native button keeps its physical address across sorting and pagination.
  local k
  if not v.live then k="Saved"..index
  else k=liveKey(v.bagID,v.slot) end
  local f=slots[k]
  if not f and v.live and InCombatLockdown() then
    -- Never manufacture a live click target during lockdown. A new slot
    -- is read-only until the first refresh after combat.
    waiting=true
    k="Pending"..k
    f=slots[k] or makeSlot(k,{live=false})
    f.placeholder,f.pendingUse=true,true
    f:RegisterForClicks()
    f:SetScript("OnClick",nil)
  elseif not f then
    f=makeSlot(k,v)
  elseif staging and f.holder:GetParent()==staging then
    attach(f)
  end
  local c=B.cfg
  local old=f.data
  slots[k],active[k],f.used,f.data=f,f,true,v
  if f.x~=x or f.y~=y then
    f.holder:ClearAllPoints()
    f.holder:SetPoint("TOPLEFT",x,y)
    f.x,f.y=x,y
  end
  if f.size~=c.icons then
    f.holder:SetSize(c.icons,c.icons)
    f:SetSize(c.icons,c.icons)
    f.size=c.icons
  end
  if not v.live and (not old or old.bagID~=v.bagID or old.slot~=v.slot) then
    f.holder:SetID(v.bagID or 0)
    f:SetID(v.slot)
  end
  f.hasItem=not v.empty
  f.readable=v.readable
  if not old or old.iconTexture~=v.iconTexture then SetItemButtonTexture(f,v.iconTexture) end
  if not old or old.itemCount~=v.itemCount or old.bundle~=v.bundle then SetItemButtonCount(f,v.bundle or v.itemCount or 0) end
  local grey=v.locked or (c.junkTint and v.quality==0) or false
  if f.grey~=grey then SetItemButtonDesaturated(f,grey) f.grey=grey end
  if v.empty then
    f.rim:Hide()
  else
    local r,g,b=.39,.44,.49
    if c.quality and v.quality and v.quality>=2 and v.quality<=7 then r,g,b=GetItemQualityColor(v.quality) end
    f.rim:SetVertexColor(r,g,b)
    f.rim:Show()
  end
  if v.pinned then f.lock:Show() else f.lock:Hide() end
  local upgrade=c.showUpgrade and v.upgrade
  if upgrade then f.arrow:Show() else f.arrow:Hide() end
  local showLevel=c.levels and v.equip and v.equip~="" and v.level
  local showBind=c.boe and (v.binding=="boe" or v.binding=="boa")
  local showCount=(v.bundle or v.itemCount or 0)>1
  local mark=c.showQuest and v.quest and not v.pinned
  local flags=(showLevel and 1 or 0)+(upgrade and 2 or 0)+(showBind and 4 or 0)+
    (showCount and 8 or 0)+(v.pinned and 16 or 0)+(mark and 32 or 0)
  if f.corner~=c.levelCorner or f.badges~=flags then
    f.corner,f.badges=c.levelCorner,flags
    B.PositionBadges(f.level,f.arrow,f.bind,showLevel,upgrade,showBind,
      showCount and f.stackLabel,v.pinned and f.lock,mark and f.mark)
  end
  if c.redGear and v.unusable and not v.empty then
    f.art:SetVertexColor(1,.34,.34)
    f.warning:Show()
  else f.art:SetVertexColor(1,1,1) f.warning:Hide() end
  if f.skin~=c.skin then
    f.skin=c.skin
    if c.skin=="dark" then f.well:SetVertexColor(.65,.57,.56)
    elseif c.skin=="elvui" then f.well:SetVertexColor(.74,.63,.55)
    else f.well:SetVertexColor(1,1,1) end
    f.well:SetTexture(U.path..(U.isClassic() and U.palette().socket or "Well"))
  end
  f.mark:SetText(mark and "|cffffd040!|r" or "")
  newGlow(f)
  f.level:SetText(c.levels and v.equip and v.equip~="" and v.level or "")
  f.bind:SetText(c.boe and (v.binding=="boe" and "BoE" or v.binding=="boa" and "BoA") or "")
  if not old or old.itemLink~=v.itemLink or old.slot~=v.slot or old.bagID~=v.bagID then cooldown(f,v) end
  if v.live then updateGuard(f) end
  if not old then f.holder:Show() f:Show() end
end
