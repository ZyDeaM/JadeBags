local _,B=...
local W,A,U,L=B.window,B.api,B.UI,B.L
local function selectLocation(source)
  if source=="guild" then B.guild=A.GetCurrentGuild() or A.GetAllGuilds()[1] end
  B.SetSource(source,B.character)
end
local function flip(key)
  return {L[key],function()
    B.cfg[key]=not B.cfg[key]
    if key=="strip" then B.bagFilter=nil end
    B.Refresh()
    if B.UpdateOptions then B.UpdateOptions() end
  end,B.cfg[key]}
end
local function nextView()
  return B.Grouped() and L.single or L.groups
end
local function layoutRow()
  return {nextView(),B.ToggleLayout,disabled=not B.CanToggleLayout()}
end
local function hasFilters()
  return B.query~="" or B.bagFilter~=nil or B.guildTab~=nil or B.HasSideFilter()
end
local function clearFilters()
  if not hasFilters() then return end
  if B.HasSideFilter() then B.ClearSideFilter() end
  if B.query~="" or B.bagFilter or B.guildTab then B.page=1 end
  B.bagFilter,B.guildTab=nil,nil
  -- Refresh once, after both search boxes and the slot filters agree.
  local silent=B.silent
  B.silent=true
  B.edit:SetText("")
  B.edit:ClearFocus()
  B.silent=silent
  B.Refresh()
end
local function quick(f)
  local rows={layoutRow(),flip("strip"),flip("showFree"),flip("levels"),flip("redGear"),flip("showUpgrade"),
    {L.mark,JadeLedger.ClearNew548},{L.refresh,JadeLedger.Refresh548},{L.settings,function() B.Options("look") end}}
  U.menu(f,rows,true,260)
end
local function locations(f,key)
  if key=="RightButton" then
    B.ToggleLayout()
    return
  end
  local rows={{L.clearFilters,clearFilters,disabled=not hasFilters()},flip("strip"),layoutRow()}
  for _,source in ipairs(B.sources) do
    local id=source
    rows[#rows+1]={B.labels[id],function() selectLocation(id) end,B.source==id}
  end
  U.menu(f,rows,false,238)
end
local function owners()
  B.Side("owners")
end
local function order(f)
  local rows={{L.groups,B.ToggleLayout,B.Grouped(),disabled=not B.CanToggleLayout()}}
  for _,mode in ipairs(B.modes) do
    local id=mode
    rows[#rows+1]={B.sortLabels[id],function() B.StopSort() B.cfg.mode=id B.page=1 B.Refresh() B.UpdateOptions() end,B.cfg.mode==id}
  end
  rows[#rows+1]={L.reverse,function() B.StopSort() B.cfg.reverse=not B.cfg.reverse B.Refresh() B.UpdateOptions() end,B.cfg.reverse}
  rows[#rows+1]={L.mark,JadeLedger.ClearNew548}
  U.menu(f,rows,true)
end
B.OrderMenu=order
local title=U.text(W,"GameFontNormal","CENTER",180)
B.titleLabel=title
local bags=U.tool(W,"Bags",locations,L.location,function() return (B.freeText or "").."\n"..L.modes end,"JadeBags548Locations")
local destinations={}
local function markDestination(id,button)
  button.indicator=U.solid(button,"OVERLAY",1,1,1)
  button.indicator:SetSize(22,2)
  button.indicator:SetPoint("BOTTOM",0,-1)
  button.indicator:Hide()
  destinations[id]=button
  return button
end
local function destination(id,art,name)
  markDestination(id,U.tool(W,art,function(_,key)
    if id=="bags" then
      B.SetSource("bags",A.GetCurrentCharacter())
    elseif id=="guild" and key=="RightButton" then
      B.Side("guild")
    elseif B.source~=id or id=="guild" and not B.guild then
      selectLocation(id)
    else B.CloseSide() end
  end,id=="bags" and L.myBags or B.labels[id],id=="guild" and L.guildHint or nil,name))
end
destination("bags","Character","JadeBags548Bags")
destination("bank","Chest","JadeBags548Bank")
destination("guild","Guild","JadeBags548Guild")
local owner=markDestination("owners",U.tool(W,"All_Characters",owners,L.ownerPanel,nil,"JadeBags548Owner"))
local close=U.tool(W,5,function() W:Hide() end,L.close)
local gear=U.tool(W,"Cog",function(f,key) if key=="RightButton" then quick(f) else B.Options() end end,L.settings,L.quick,"JadeBags548Gear")
local sorting=false
function B.IsSorting() return sorting end
local broom=U.tool(W,"Sorting",function(self,key)
  if key=="RightButton" or not B.IsLive() then order(self) else B.StartSort() end
end,function() return sorting and L.stop or B.IsLive() and L.sort or L.order end,
function() return B.IsLive() and L.sortHelp or L.order end,"JadeBags548SortMenu")
local view=U.tool(W,"SingleView",function(self)
  B.ToggleLayout()
  if GameTooltip:IsOwned(self) then self:GetScript("OnEnter")(self) end
end,function() return L.switchView:format(nextView()) end,nil,"JadeBags548View")
function B.SortStatus(active)
  if active==sorting then return end
  sorting=active
  if B.RefreshSortOptions then B.RefreshSortOptions() end
  broom.icon:SetVertexColor(1,1,1)
  if active then broom.icon:SetTexture(U.path.."Toolbar") broom.icon:SetTexCoord(11/16,12/16,0,1)
  else U.art(broom.icon,"Sorting") end
end
local syncSearch
local edit=U.edit(W,"JadeBags548Query",L.searchHint)
B.edit=edit
edit:SetTextInsets(23,21,0,0)
edit.placeholder:ClearAllPoints()
edit.placeholder:SetPoint("LEFT",23,0)
local loupe=U.glyph(edit,0,15)
loupe:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
loupe:SetTexCoord(0,1,0,1)
U.tint(loupe,U.colors.muted)
loupe:SetPoint("LEFT",5,0)
local clear=U.hit(edit,19,20,function() edit:SetText("") edit:ClearFocus() end)
clear:SetPoint("RIGHT",-2,0)
U.glyph(clear,5,13):SetPoint("CENTER")
clear:Hide()
edit:HookScript("OnTextChanged",function(self)
  B.query=self:GetText()
  if B.query~="" then clear:Show() else clear:Hide() end
  if syncSearch and B.cfg then syncSearch() end
  if not B.silent then
    B.Filter()
    if B.side=="global" then B.RefreshSide() end
  end
end)
edit:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
edit:SetScript("OnEnterPressed",function(self) self:ClearFocus() B.Filter(true) end)
local function run(q)
  edit:SetText(q)
  edit:ClearFocus()
end
local function bookmarks(f)
  local rows={}
  local saved=B.cfg.saved
  local q=B.query
  if q~="" then
    rows[1]={L.favorite,function()
      for i=#saved,1,-1 do if saved[i]==q then table.remove(saved,i) end end
      table.insert(saved,1,q)
      if #saved>10 then table.remove(saved) end
      syncSearch()
    end}
  end
  for i,v in ipairs(saved) do
    local index,query=i,v
    rows[#rows+1]={query,function(key)
      if key=="RightButton" then table.remove(saved,index) syncSearch() else run(query) end
    end,query==q}
  end
  if #rows==0 then rows[1]={L.noQuery} end
  U.menu(f,rows,true,248)
end
local star=U.tool(W,10,bookmarks,L.bookmarks,L.favHint,"JadeBags548Saved")
local search=U.tool(W,"Search",function()
  if B.query~="" then B.Side("global") end
end,L.global,nil,"JadeBags548Global")
local help=U.tool(W,"?",function() B.Side("help") end,L.guide,nil,"JadeBags548Help")
local leftButtons={bags,destinations.bags,destinations.bank,destinations.guild,owner}
local rightButtons={close,gear,broom,view}
local searchButtons={help,search,star}
-- Equal hit areas and spacing. The cog and broom fill more of their atlas cells.
gear.icon:SetSize(18,18)
broom.icon:SetSize(18,18)
local lastStar,lastHeight,lastStep
local step=32
local function align(buttons,side,offset,step,y)
  for i,button in ipairs(buttons) do
    button:SetWidth(math.abs(step))
    button:ClearAllPoints()
    button:SetPoint(side,offset+(i-1)*step,y)
  end
end
syncSearch=function()
  local height=B.HeaderHeight()
  local show=B.side~="owners" and B.cfg.showSaved and (B.query~="" or #B.cfg.saved>0)
  local searchY=-height-8
  if lastHeight~=height or lastStep~=step then
    lastStep=step
    local classic=U.isClassic()
    local center=(height+(classic and 5 or 0))/2
    local size=classic and 26 or 28
    bags.icon:SetSize(size,size)
    align(leftButtons,"TOPLEFT",8,step,12-center)
    align(rightButtons,"TOPRIGHT",-8,-step,12-center)
    align(searchButtons,"TOPRIGHT",-16,-32,searchY)
    title:ClearAllPoints()
    title:SetPoint("TOP",(#leftButtons-#rightButtons)*step/2,9-center)
  end
  if lastStar~=show or lastHeight~=height then
    if show then star:Show() else star:Hide() end
    edit:ClearAllPoints()
    edit:SetPoint("TOPLEFT",16,searchY)
    edit:SetPoint("TOPRIGHT",show and -120 or -88,searchY)
    lastStar,lastHeight=show,height
  end
  if B.query=="" then
    search:Disable() search.icon:SetDesaturated(true) search:SetAlpha(.62)
  else
    search:Enable() search.icon:SetDesaturated(false) search:SetAlpha(1)
  end
  if B.side=="global" and B.query=="" then B.CloseSide() end
end
local freeLabel=U.text(W,"GameFontHighlightSmall","CENTER",112)
freeLabel:SetPoint("BOTTOM",0,8)
local strip={}
for id=0,4 do
  local bag=id
  local f=U.hit(W,34,34,function(self,key)
    if GetCursorInfo() then
      if CursorHasItem() and not InCombatLockdown() then
        B.StopSort()
        if bag==0 then PutItemInBackpack() else PutItemInBag(self:GetID()) end
      end
      return
    end
    if key=="RightButton" then quick(bags) return end
    if not self.equipped then return end
    if B.bagFilter==bag then B.bagFilter=nil else B.bagFilter=bag end
    B.Filter()
    for key,b in pairs(strip) do
      U.tint(b.trim,B.bagFilter==key and U.palette().accent or U.colors.muted)
      b:SetAlpha((not B.bagFilter or B.bagFilter==key) and 1 or .34)
    end
  end,"JadeBags548Bag"..id,"CheckButton")
  if id>0 then
    f:SetID(ContainerIDToInventoryID(id))
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",BagSlotButton_OnDrag)
    f:SetScript("OnReceiveDrag",BagSlotButton_OnClick)
  else
    f:SetScript("OnReceiveDrag",BackpackButton_OnClick)
  end
  f:HookScript("OnMouseDown",function() B.StopSort() end)
  f:SetPoint("BOTTOMLEFT",W,"TOPLEFT",id*36,2)
  f.texture=f:CreateTexture(nil,"ARTWORK")
  f.texture:SetPoint("TOPLEFT",2,-2)
  f.texture:SetPoint("BOTTOMRIGHT",-2,2)
  f.texture:SetTexCoord(.08,.92,.08,.92)
  f.trim=U.glyph(f,"Trim",34,"OVERLAY")
  f.trim:SetPoint("CENTER")
  f.count=U.text(f,"NumberFontNormalSmall","RIGHT")
  f.count:SetPoint("BOTTOMRIGHT",-3,3)
  f:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    if bag>0 and self.equipped then GameTooltip:SetInventoryItem("player",self:GetID())
    else GameTooltip:SetText(bag==0 and (GetBagName(0) or B.labels.bags) or L.bagSlot:format(bag)) end
    GameTooltip:AddLine(bag==0 and L.filter or self.equipped and L.changeBag or L.equipBag,.75,.88,.85,true)
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave",function() GameTooltip:Hide() end)
  strip[id]=f
  f:Hide()
end
local currency=U.tool(W,"Currency",function()
  B.Side("currencies")
end,B.labels.currencies,nil,"JadeBags548Currencies")
currency.icon:SetSize(22,22)
local lastFooterY
local tracked={}
for i=1,3 do
  local f=U.hit(W,32,24,function() B.Side("currencies") end,"JadeBags548Token"..i)
  f.label=U.text(f,"GameFontHighlightSmall","CENTER")
  f.label:SetPoint("CENTER")
  f:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    if self.tokenID and GameTooltip.SetCurrencyByID then GameTooltip:SetCurrencyByID(self.tokenID)
    else GameTooltip:SetText(self.tokenName) end
    if self.tokenID then JadeLedger.Tooltips.AddCurrencyLines(GameTooltip,self.tokenID) end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave",function() GameTooltip:Hide() end)
  f:Hide()
  tracked[i]=f
end
local page=U.text(W,"GameFontNormalSmall","CENTER",66)
page:SetPoint("BOTTOM",0,32)
local prev=U.hit(W,24,20,function() B.Turn(-1) end)
prev:SetPoint("BOTTOM",-41,31)
U.glyph(prev,3,14):SetPoint("CENTER")
local nextPage=U.hit(W,24,20,function() B.Turn(1) end)
nextPage:SetPoint("BOTTOM",41,31)
U.glyph(nextPage,4,14):SetPoint("CENTER")
function B.UpdateBar(total,free,matched,width)
  if B.RefreshSortOptions then B.RefreshSortOptions() end
  local me=A.GetCharacter(B.character)
  local name=me.details.character
  local loc=B.source
  local caption=B.labels[loc]
  if loc=="bags" then caption=L.bags:format(name)
  elseif loc=="bank" then caption=L.bank:format(name)
  elseif loc=="guild" then caption=caption.." · "..(B.guild or L.noGuild)
  elseif loc=="all" then caption=L.all
  else caption=name.." · "..caption end
  local choosing=B.side=="owners"
  local selected=loc
  if choosing or loc=="bags" and B.character~=A.GetCurrentCharacter() then selected="owners" end
  if choosing then
    caption=L.ownerPanel
    edit:Hide() search:Hide() help:Hide()
  else
    edit:Show() search:Show() help:Show()
  end
  step=width<408 and 26 or 32
  syncSearch()
  U.art(view.icon,B.Grouped() and "SingleView" or "CategoriesView")
  U.setEnabled(view,not choosing and B.CanToggleLayout())
  U.setEnabled(broom,not choosing)
  local palette=U.palette()
  for id,button in pairs(destinations) do
    local active=selected==id
    button.icon:SetAlpha(active and 1 or .74)
    U.tint(button.indicator,palette.accent)
    if active then button.indicator:Show() else button.indicator:Hide() end
  end
  U.tint(edit.focusLine,palette.accent)
  B.GuildTabs()
  local available=width-28-(#leftButtons+#rightButtons)*step
  title:SetWidth(math.max(32,available))
  title:SetText(caption)
  if title.IsTruncated and title:IsTruncated() then title:SetText(choosing and L.ownerPanel or B.labels[loc]) end
  local showStrip=not choosing and B.cfg.strip and loc=="bags" and B.IsLive()
  if W.SetClampRectInsets then W:SetClampRectInsets(0,0,showStrip and 38 or 0,0) end
  for id=0,4 do
    local f=strip[id]
    local bag=me.bags[id+1]
    if showStrip then
      f.equipped=bag and #bag>0
      local tex=id>0 and GetInventoryItemTexture("player",ContainerIDToInventoryID(id))
      f.texture:SetTexture(tex or (id==0 and "Interface\\Buttons\\Button-Backpack-Up" or U.path.."Well"))
      U.tint(f.trim,B.bagFilter==id and palette.accent or U.colors.muted)
      f.count:SetText(f.equipped and #bag or "+")
      f:SetAlpha((not B.bagFilter or B.bagFilter==id) and 1 or .34)
      f:Show()
    else f:Hide() end
  end
  if not choosing and B.pages>1 then
    page:SetText(B.page.." / "..B.pages)
    page:Show() prev:Show() nextPage:Show()
  else page:Hide() prev:Hide() nextPage:Hide() end
  local footerY=U.isClassic() and 7 or 4
  if lastFooterY~=footerY then
    lastFooterY=footerY
    currency:ClearAllPoints()
    currency:SetPoint("BOTTOMLEFT",8,footerY)
    freeLabel:ClearAllPoints()
    freeLabel:SetPoint("BOTTOM",0,footerY+4)
  end
  B.UpdateGold()
  local showTokens=B.cfg.currencies and B.character==A.GetCurrentCharacter() and loc=="bags"
  local offset=44
  for index,f in ipairs(tracked) do
    local name,n,icon,id
    if showTokens then name,n,icon,id=GetBackpackCurrencyInfo(index) end
    local w
    if name and icon and n then
      f.label:SetText(n.." |T"..icon..":14:14|t")
      w=math.ceil(f.label:GetStringWidth())+10
    end
    if w and offset+w<=width/2-56 then
      f.tokenID,f.tokenName=id,name
      f:SetWidth(w)
      f:ClearAllPoints()
      f:SetPoint("BOTTOMLEFT",offset,footerY)
      f:Show()
      offset=offset+w
    else f:Hide() end
  end
  B.UpdateMatches(total,free,matched)
end
function B.UpdateMatches(total,free,matched)
  local loc=B.source
  local me=A.GetCharacter(B.character)
  local text=""
  if B.side=="owners" then text=""
  elseif B.query~="" or B.bagFilter then text=matched==1 and L.oneMatch or L.matches:format(matched)
  elseif not B.IsLive() then
    text=L.read
    if loc=="mail" and me.partialMail or loc=="auctions" and me.partialAH then text=L.partial end
  elseif B.cfg.showFree then text=L.free:format(free,total) end
  freeLabel:SetText(text)
  B.freeText=L.free:format(free,total)
end
