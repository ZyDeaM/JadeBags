local _,B=...
local S,W,A=JadeLedger,B.window,B.api
local trigger=CreateFrame("Button","JadeBags548Toggle",UIParent)
local auto,delayedKeys,bagSession
-- Keep the Blizzard drag/drop path intact. Only redirect a normal open after it succeeds.
local function hookBag(button,id)
  if not button then return end
  button:HookScript("OnClick",function()
    if not B.cfg or not B.cfg.keys or InCombatLockdown() or IsModifiedClick() then return end
    if IsBagOpen(id) and not GetCursorInfo() then
      CloseBag(id)
      if W:IsShown() then
        -- CloseBag already played the native close sound.
        bagSession=nil
        W:Hide()
      else
        B.Show("bags",nil,"",true)
      end
    end
  end)
end
hookBag(MainMenuBarBackpackButton,0)
for id=1,4 do hookBag(_G["CharacterBag"..(id-1).."Slot"],id) end
local function bindings()
  if not B.cfg or not SetOverrideBindingClick or not ClearOverrideBindings then return end
  if InCombatLockdown() then delayedKeys=true return end
  delayedKeys=nil
  ClearOverrideBindings(trigger)
  if B.cfg.keys then
    for _,action in ipairs({"TOGGLEBACKPACK","OPENALLBAGS"}) do
      for _,key in ipairs({GetBindingKey(action)}) do
        SetOverrideBindingClick(trigger,false,key,"JadeBags548Toggle","LeftButton")
      end
    end
  end
end
function B.Show(source,owner,query,nativeOpen)
  if not A.IsReady() or not B.cfg then return end
  B.silent=true
  if B.source~=(source or "bags") or query~=nil then B.edit:SetText(query or "") end
  B.silent=false
  if not W:IsShown() then
    -- Pair sounds across view changes. Native buttons already play the opening sound.
    bagSession=(source or "bags")=="bags"
    if bagSession and not nativeOpen then PlaySound("igBackPackOpen") end
  end
  W:Show()
  B.SetSource(source or "bags",owner or A.GetCurrentCharacter())
end
function B.Toggle()
  -- A reload in combat leaves no prepared inventory yet. Let Blizzard
  -- handle this opening until the first PLAYER_REGEN_ENABLED.
  if not W:IsShown() and B.NeedNativeBags() and ToggleAllBags then return ToggleAllBags() end
  if W:IsShown() then W:Hide() else B.Show("bags",nil,"") end
end
trigger:SetScript("OnClick",B.Toggle)
trigger:RegisterForClicks("LeftButtonUp")
for _,event in ipairs({"MERCHANT_SHOW","MERCHANT_CLOSED","TRADE_SHOW","TRADE_CLOSED"}) do trigger:RegisterEvent(event) end
trigger:RegisterEvent("PLAYER_LOGIN")
trigger:RegisterEvent("UPDATE_BINDINGS")
trigger:RegisterEvent("PLAYER_REGEN_ENABLED")
trigger:RegisterEvent("PLAYER_REGEN_DISABLED")
trigger:RegisterEvent("BAG_UPDATE_COOLDOWN")
trigger:SetScript("OnEvent",function(_,e)
  if e=="PLAYER_LOGIN" then
    B.Profile()
    B.PrepareBags()
    B.character=A.GetCurrentCharacter()
    B.Position()
    bindings()
    if B.UI.elvBags() then B.Print(B.L.elvBags) end
  elseif e=="MERCHANT_SHOW" or e=="TRADE_SHOW" then
    S.CallbackRegistry:TriggerEvent("Open548",e=="MERCHANT_SHOW" and "merchant" or "trade")
  elseif e=="MERCHANT_CLOSED" or e=="TRADE_CLOSED" then
    S.CallbackRegistry:TriggerEvent("Close548",e=="MERCHANT_CLOSED" and "merchant" or "trade")
  elseif e=="UPDATE_BINDINGS" or e=="PLAYER_REGEN_ENABLED" and delayedKeys then bindings()
  elseif e=="PLAYER_REGEN_DISABLED" then B.StopSort()
  elseif e=="BAG_UPDATE_COOLDOWN" and B.IsLive() then B.UpdateCooldowns() end
end)
S.CallbackRegistry:RegisterCallback("Refresh548",B.Refresh)
S.CallbackRegistry:RegisterCallback("Open548",function(area)
  if not B.cfg or not B.cfg.auto or B.cfg.services[area]==false or W:IsShown() then return end
  if area=="bank" or area=="mail" or area=="guild" or area=="auctions" or area=="void" or area=="merchant" or area=="trade" then
    auto=area
    local nativeOpen=false
    for i=0,4 do
      if IsBagOpen(i) then
        nativeOpen=true
        if not InCombatLockdown() then CloseBag(i) end
      end
    end
    B.Show("bags",nil,"",nativeOpen)
  end
end)
S.CallbackRegistry:RegisterCallback("Close548",function(area)
  if auto==area then W:Hide() auto=nil else B.Refresh() end
end)
W:HookScript("OnHide",function(self)
  if self:IsShown() then return end -- Only the parent was hidden (Alt-Z).
  if bagSession then PlaySound("igBackPackClose") end
  bagSession,auto=nil,nil
end)
local function switch(source)
  if W:IsShown() and B.source==source then W:Hide() else B.Show(source,nil,"") end
end
B.CallbackRegistry:RegisterCallback("BankToggle",function() switch("bank") end)
B.CallbackRegistry:RegisterCallback("GuildToggle",function() switch("guild") end)
B.CallbackRegistry:RegisterCallback("CurrencyPanelToggle",function() switch("currencies") end)
B.CallbackRegistry:RegisterCallback("QuickSearch",function()
  if not W:IsShown() then B.Show("bags") end
  local search=B.side=="owners" and JadeBags548SideQuery or B.edit
  search:SetFocus()
  search:HighlightText()
end)
JadeBags.API.Toggle=B.Toggle
JadeBags.API.Open=B.Show
JadeBags.API.RequestItemButtonsRefresh=B.Refresh
B.ApplyBindings=bindings
function B.ResetPosition()
  B.cfg.left,B.cfg.top,B.cfg.x,B.cfg.y=nil,nil,nil,nil
  B.cfg.scale=1
  B.Position()
  B.Refresh()
end
SLASH_JADEBAGS5481="/jb"
SLASH_JADEBAGS5482="/jadebags"

SlashCmdList.JADEBAGS548=function()
  if B.cfg then B.Options(nil,true) end
end
BINDING_HEADER_JADEBAGS548="JadeBags"
BINDING_NAME_JADEBAGS548_TOGGLE=B.L.toggle

BINDING_NAME_JADEBAGS_BANK=B.labels.bank
BINDING_NAME_JADEBAGS_SEARCH=B.L.search


-- Keep only the angle so changing UI scale or the map size preserves position.
local mapButton
local function placeOnMap()
  if mapButton:GetParent()~=Minimap then return end
  local angle=math.rad(tonumber(B.cfg.mapAngle) or 220)
  local x,y=math.cos(angle),math.sin(angle)
  local shape=GetMinimapShape and GetMinimapShape() or "ROUND"
  if shape=="SQUARE" then
    local k=math.max(math.abs(x),math.abs(y))
    x,y=x/k,y/k
  end
  mapButton:ClearAllPoints()
  mapButton:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+5),y*(Minimap:GetHeight()/2+5))
end
local function setMapPressed(f,pressed)
  local inset=pressed and 0 or .035
  f.icon:SetTexCoord(inset,1-inset,inset,1-inset)
end
local function stopMapDrag(f)
  f.dragging=nil
  f:SetScript("OnUpdate",nil)
  setMapPressed(f,false)
end
local function dragMapButton()
  if mapButton:GetParent()~=Minimap then return stopMapDrag(mapButton) end
  local mx,my=Minimap:GetCenter()
  if not mx or not my then return end
  local x,y=GetCursorPosition()
  local scale=Minimap:GetEffectiveScale()
  x,y=x/scale-mx,y/scale-my
  if x*x+y*y<4 then return end
  B.cfg.mapAngle=math.deg(math.atan2(y,x))
  placeOnMap()
end
function B.UpdateMinimap()
  if not Minimap or not B.cfg or not B.cfg.minimap then
    if mapButton then mapButton:Hide() end
    return
  end
  if not mapButton then
    local f=CreateFrame("Button","JadeBags548MinimapButton",Minimap)
    mapButton=f
    f:SetSize(31,31)
    f:SetFrameStrata("MEDIUM")
    f:SetFrameLevel(math.max(8,Minimap:GetFrameLevel()+1))
    f:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local background=f:CreateTexture(nil,"BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20,20)
    background:SetPoint("TOPLEFT",7,-5)
    f.icon=B.UI.glyph(f,"Logo",17)
    f.icon:SetPoint("TOPLEFT",7,-6)
    -- The 5.4.8 tracking ring occupies only the upper left of its texture.
    local rim=f:CreateTexture(nil,"OVERLAY")
    rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    rim:SetSize(53,53)
    rim:SetPoint("TOPLEFT")
    setMapPressed(f,false)
    f:SetScript("OnMouseDown",function(self) setMapPressed(self,true) end)
    f:SetScript("OnMouseUp",function(self) setMapPressed(self,false) end)
    f:RegisterForClicks("LeftButtonUp","RightButtonUp")
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self)
      GameTooltip:Hide()
      if self:GetParent()~=Minimap then return end
      self.dragging=true
      self:SetScript("OnUpdate",dragMapButton)
    end)
    f:SetScript("OnDragStop",stopMapDrag)
    f:SetScript("OnHide",stopMapDrag)
    f:SetScript("OnClick",function(self,key)
      if self.dragging or GetCursorInfo() then return end
      GameTooltip:Hide()
      if key=="RightButton" then B.Options(nil,true) else B.Toggle() end
    end)
    B.UI.hint(f,"JadeBags",function()
      if f:GetParent()==Minimap then return B.L.mapHelp.."\n"..B.L.mapDrag end
      return B.L.mapHelp
    end)
    f:HookScript("OnLeave",function(self) setMapPressed(self,false) end)
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent",placeOnMap)
    Minimap:HookScript("OnSizeChanged",placeOnMap)
  end
  placeOnMap()
  mapButton:Show()
end
