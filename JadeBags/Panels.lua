local _,B=...
local U,L,W,A=B.UI,B.L,B.window,B.api
local p=CreateFrame("Frame","JadeBags548Side",UIParent)
-- Keep the entire panel above Settings, including its background.
p:SetFrameStrata("FULLSCREEN")
p:SetClampedToScreen(true)
p:EnableMouse(true)
p:EnableMouseWheel(true)
p:SetMovable(true)
p:RegisterForDrag("LeftButton")
p:SetScript("OnDragStart",function(self) if B.side~="owners" then self:StartMoving() end end)
p:SetScript("OnDragStop",function(self) if B.side~="owners" then self:StopMovingOrSizing() end end)
p:Hide()
U.panel(p)
table.insert(UISpecialFrames,"JadeBags548Side")
local title,close=U.caption(p,320)
local edit=U.edit(p,"JadeBags548SideQuery",L.search)
edit:SetPoint("TOPLEFT",16,-40)
edit:SetWidth(288)
local count=U.text(p,"GameFontDisableSmall","CENTER",228)
count:SetPoint("BOTTOM",0,10)
local offset,rows,buttons=0,{},{}
-- The character picker uses the inventory body. Search never changes the item query.
local rosterWidth,rosterRows=320,5
function B.RosterHeight(width)
  rosterWidth=width
  local space=math.floor(UIParent:GetHeight()/B.cfg.scale)-B.HeaderHeight()-140
  rosterRows=math.max(2,math.min(10,math.floor(space/30),math.max(4,#A.GetAllCharacters())))
  return 40+rosterRows*30+28
end
local function draw()
  local inline=B.side=="owners"
  local n=inline and rosterRows or math.min(13,math.max(5,#rows))
  local width=inline and rosterWidth or 320
  local pitch=inline and 30 or 24
  offset=math.max(0,math.min(offset,#rows-n))
  local inset=(B.side=="help" or B.side=="global") and 40 or 72
  if inline then inset=40 end
  p:SetSize(width,inset+n*pitch+(inline and 28 or 32))
  for i,b in ipairs(buttons) do
    local row=rows[i+offset]
    if row and i<=n then
      b.row=row
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT",16,-inset-(i-1)*pitch)
      b:SetSize(width-32,pitch)
      b.value:SetWidth(inline and math.floor(width*.39) or 94)
      b.label:SetWidth(inline and math.floor(width*.61)-56 or row[2] and 184 or 276)
      b.label:SetText(row[1])
      b.value:SetText(row[2] or "")
      b.label:SetTextColor(unpack(row[4] or {1,1,1}))
      if row[3] then b:Enable() else b:Disable() end
      if row[5] then b.selected:Show() else b.selected:Hide() end
      if inline and row[5] then b.check:Show() else b.check:Hide() end
      b:Show()
    else b.row=nil b:Hide() end
  end
  count:SetText(#rows==0 and L.noResult or #rows>n and (offset+1).."–"..(offset+n).." / "..#rows or
    inline and L.rosterHint or B.side=="currencies" and B.character==A.GetCurrentCharacter() and L.trackHint or B.side=="help" and L.helpNote or "")
end
local function scroll(_,d) offset=offset-d draw() end
p:SetScript("OnMouseWheel",scroll)
function B.ScrollRoster(delta) scroll(p,-delta) end
for i=1,13 do
  local b=U.hit(p,288,24,function(self) if self.row and self.row[3] then self.row[3]() end end,"JadeBags548SideRow"..i)
  b.label=U.text(b,"GameFontHighlight","LEFT",175)
  b.label:SetPoint("LEFT",6,0)
  b.value=U.text(b,"GameFontHighlightSmall","RIGHT",94)
  b.value:SetPoint("RIGHT",-4,0)
  b.selected=U.solid(b,"BACKGROUND",.33,.868,.707,.16)
  b.selected:SetAllPoints()
  b.check=U.glyph(b,9,14)
  b.check:SetPoint("LEFT",4,0)
  b.check:Hide()
  b:SetScript("OnEnter",function(self)
    local r=self.row
    if r and r.link then
      GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
      GameTooltip:SetHyperlink(r.link)
      GameTooltip:Show()
    end
  end)
  b:SetScript("OnLeave",function() GameTooltip:Hide() end)
  buttons[i]=b
end
for i,d in ipairs({1,-1}) do
  local b=U.hit(p,23,20,function() scroll(p,d*(B.side=="owners" and rosterRows or 9)) end)
  b:SetPoint("BOTTOM",i==1 and -130 or 130,5)
  U.glyph(b,i==1 and 2 or 1,14):SetPoint("CENTER")
  b:Hide()
  buttons[i].pager=b
end
local headingColor=U.colors.muted
local function add(label,value,action,color,selected)
  local r={label,value,action,color,selected}
  rows[#rows+1]=r
  return r
end
local function head(text) add(text,nil,nil,headingColor) end
local function match(value)
  local lower=strlower or string.lower
  return lower(value):find(lower(edit:GetText()),1,true)
end
local function players(guild)
  local list=guild and A.GetAllGuilds() or A.GetAllCharacters()
  for _,key in ipairs(list) do
    local id=key
    local d=(guild and A.GetGuild(id) or A.GetCharacter(id)).details
    if match(id) or d.realm and match(d.realm) then
      local col=(CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {})[d.class or d.className]
      local current=id==(guild and B.guild or B.character)
      local name=d.character or d.guild or id
      add(name,d.realm or d.realmNormalized,function()
        if guild then B.guild=id B.SetSource("guild")
        else B.SetSource("bags",id) end
      end,col and {col.r,col.g,col.b},current)
    end
  end
end
local function currency(v)
  local line=add(v.name,tostring(v.itemCount).."  |T"..v.iconTexture..":17:17|t",function()
    if not IsShiftKeyDown() or B.character~=A.GetCurrentCharacter() or not SetCurrencyBackpack then return end
    local i=v.listIndex
    if not i or GetCurrencyListLink(i)~=v.currencyLink then return end
    local name,header,_,_,watched=GetCurrencyListInfo(i)
    if header or name~=v.name then return end
    if not watched and GetBackpackCurrencyInfo(3) then B.Print(L.cap) return end
    SetCurrencyBackpack(i,watched and 0 or 1)
    JadeLedger.Refresh548()
  end)
  line.link=v.currencyLink
end
local function currencies()
  local list=A.GetCharacter(B.character).currencies
  local prev
  for _,v in ipairs(list) do
    if v.watched and v.iconTexture and match(v.name) then
      if not prev then head(L.watched) prev=true end
      currency(v)
    end
  end
  for _,v in ipairs(list) do
    if not v.watched and v.iconTexture and match(v.name) then
      local section=v.section or L.untracked
      if prev~=section then head(section) prev=section end
      currency(v)
    end
  end
end
local function results()
  local found=B.Collect(false,"all")
  local buckets={}
  for _,v in ipairs(found) do
    local key=v.owner.." / "..v.source
    local bucket=buckets[key]
    if not bucket then
      bucket={owner=v.owner,source=v.source,n=0}
      buckets[key]=bucket
      local function visit()
        if bucket.source=="guild" then B.guild=bucket.owner B.SetSource("guild")
        else B.SetSource(bucket.source,bucket.owner) end
        B.Filter()
      end
      bucket.row=add(v.owner,nil,visit)
    end
    bucket.n=bucket.n+(v.itemCount or 1)
    bucket.row[2]=B.labels[v.source].."  |cffe3ebf1"..bucket.n.."|r"
  end
end
local function help()
  local function example(q,desc)
    add(desc,q:gsub("|","||"),function() p:Hide() B.edit:SetText(q) B.edit:ClearFocus() end)
  end
  head(L.keywords)
  example("boe",L.tipBind)
  example("boa",L.tipAccount)
  example("soulbound",L.tipSoul)
  example("new",L.recent)
  example("junk",L.junkHelp)
  head(L.levels)
  example(">500",L.tipLevel)
  example("gear & >=463",L.tipGear)
  head(L.operators)
  example("boe & >450",L.tipCombine)
  example("boe | boa","BoE / BoA")
  example("!junk","!  "..L.junk)
end
local titles={owners=L.ownerPanel,guild=L.guild,global=L.global,currencies=B.labels.currencies,help=L.guide}
function B.RefreshSide()
  if not B.side then return end
  local palette=U.palette()
  headingColor=palette.muted or U.colors.muted
  local inline=B.side=="owners"
  if inline then
    p:ClearAllPoints()
    p:SetPoint("TOPLEFT",W,"TOPLEFT",0,-B.HeaderHeight())
    edit:SetWidth(rosterWidth-32)
  else
    U.inventory(p,U.isClassic(),1)
    U.heading(title,U.isClassic())
    edit:SetWidth(288)
  end
  U.control(edit,palette)
  for _,button in ipairs(buttons) do
    button.label:ClearAllPoints()
    button.label:SetPoint("LEFT",inline and 24 or 6,0)
    U.color(button.value,palette.muted or U.colors.muted)
    U.tint(button.check,palette.accent)
    U.tint(button.selected,palette.accent,.16)
    U.tint(button.hover,palette.accent,.10)
  end
  rows={}
  if B.side=="help" then help()
  elseif B.side=="global" then results()
  elseif B.side=="currencies" then currencies()
  else players(B.side=="guild") end
  title:SetText(titles[B.side])
  for i=1,2 do
    if #rows>(inline and rosterRows or 13) then buttons[i].pager:Show() else buttons[i].pager:Hide() end
  end
  draw()
end
edit:HookScript("OnTextChanged",function(self)
  if B.side and B.side~="help" and not self.reset then offset=0 B.RefreshSide() end
end)
edit:SetScript("OnEnterPressed",function(self)
  if B.side=="owners" and #rows==1 then rows[1][3]() else self:ClearFocus() end
end)
edit:SetScript("OnEscapePressed",function(self)
  if B.side=="owners" then p:Hide() else self:ClearFocus() end
end)
local switching
p:SetScript("OnHide",function()
  local inline=B.side=="owners"
  B.side=nil
  edit:ClearFocus()
  GameTooltip:Hide()
  if inline and not switching and W:IsShown() then B.Refresh() end
end)
function B.CloseSide(skipRefresh)
  switching=skipRefresh
  p:Hide()
  switching=nil
end
function B.PositionSide()
  if not B.side or B.side=="owners" then return end
  local scale=UIParent:GetEffectiveScale()
  local left=(W:GetLeft() or 0)*W:GetEffectiveScale()/scale
  local right=(W:GetRight() or 0)*W:GetEffectiveScale()/scale
  local screen=UIParent.GetWidth and UIParent:GetWidth() or 1920
  local gap=B.source=="guild" and 32 or 4
  local roomLeft,roomRight=left-gap,screen-right-4
  local settings=JadeBags548Settings
  if settings and settings:IsShown() and settings:GetLeft() and settings:GetRight() then
    local ratio=settings:GetEffectiveScale()/scale
    local x1,x2=settings:GetLeft()*ratio,settings:GetRight()*ratio
    if x1<left and x2>0 then roomLeft=roomLeft-x2 end
    if x2>right and x1<screen then roomRight=x1-right-4 end
  end
  p:ClearAllPoints()
  if roomLeft>=320 or roomRight<320 and left-gap>screen-right-4 then
    p:SetPoint("TOPRIGHT",W,"TOPLEFT",-gap,0)
  else p:SetPoint("TOPLEFT",W,"TOPRIGHT",4,0) end
end
function B.HasSideFilter()
  return B.side and edit:IsShown() and edit:GetText()~=""
end
function B.ClearSideFilter()
  edit.reset=true
  edit:SetText("")
  edit.reset=nil
  edit:ClearFocus()
  offset=0
end
function B.Side(mode)
  if B.side==mode then p:Hide() return end
  if mode=="owners" and StackSplitFrame and StackSplitFrame:IsShown() then return end
  B.CloseSide()
  local inline=mode=="owners"
  if inline then B.StopSort() end
  B.side=mode
  B.edit:ClearFocus()
  B.ClearSideFilter()
  p:ClearAllPoints()
  p:SetParent(inline and W or UIParent)
  p:SetFrameStrata(inline and "HIGH" or "FULLSCREEN")
  p:SetClampedToScreen(not inline)
  p:SetMovable(not inline)
  edit:ClearAllPoints()
  edit:SetPoint("TOPLEFT",16,inline and -8 or -40)
  edit.placeholder:SetText(inline and L.findOwner or L.search)
  if mode=="help" or mode=="global" then edit:Hide() else edit:Show() end
  if inline then
    p:SetBackdrop(nil)
    p.jadeSkin=nil
    title:Hide() close:Hide()
    B.Refresh()
  else
    title:Show() close:Show()
    B.PositionSide()
    B.RefreshSide()
  end
  p:Show()
  if inline then edit:SetFocus() elseif p.Raise then p:Raise() end
end
-- Only tabs that have actually been cached can be inspected.
local tabs={}
function B.GuildTabs()
  local g=B.side~="owners" and B.source=="guild" and B.guild and A.GetGuild(B.guild)
  local used=0
  if g then
    for i=0,8 do
      if i==0 or g.tabs[i] then
        local id=i
        local b=tabs[id]
        if not b then
          b=U.tool(W,id==0 and 14 or 12,function()
            B.guildTab=id>0 and id or nil
            B.page=1 B.Refresh()
          end,function() return id==0 and L.allTabs or A.GetGuild(B.guild).labels[id] end,nil,"JadeBags548GuildTab"..id)
          tabs[id]=b
        end
        if id>0 then
          local icon=g.icons and g.icons[id]
          if icon then
            b.icon:SetTexture(icon)
            b.icon:SetTexCoord(.06,.94,.06,.94)
            b.icon:SetVertexColor(1,1,1)
          else
            b.icon:SetTexture(U.path.."Toolbar")
            b.icon:SetTexCoord(12/16,13/16,0,1)
            U.tint(b.icon,U.colors.text)
          end
        end
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT",W,"TOPLEFT",-1,-27-used*24)
        b:SetAlpha((B.guildTab or 0)==id and 1 or .67)
        b:Show()
        used=used+1
      end
    end
  end
  for i,b in pairs(tabs) do if not g or i>0 and not g.tabs[i] then b:Hide() end end
end
