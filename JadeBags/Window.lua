local _,B=...
local A,U,L=B.api,B.UI,B.L
local W=CreateFrame("Frame","JadeBags548Window",UIParent)
B.window=W
B.InitSlots(W)
W:SetFrameStrata("HIGH")
W:SetClampedToScreen(true)
W:SetMovable(true)
W:EnableMouse(true)
W:EnableMouseWheel(true)
W:RegisterForDrag("LeftButton")
W:SetScript("OnDragStart",function(self)
  if not B.cfg.lock then self:StartMoving() end
end)
W:SetScript("OnDragStop",function(self)
  self:StopMovingOrSizing()
  B.cfg.left,B.cfg.top=self:GetLeft(),self:GetTop()
  B.Position()
end)
W:Hide()
table.insert(UISpecialFrames,"JadeBags548Window")
U.panel(W)
local C=U.colors
local plate=U.solid(W,"BACKGROUND",unpack(C.panel))
plate:SetPoint("TOPLEFT",0,0)
plate:SetPoint("TOPRIGHT",0,0)
plate:SetHeight(32)
local bottom=U.solid(W,"BACKGROUND",unpack(C.panel))
bottom:SetPoint("BOTTOMLEFT",0,0)
bottom:SetPoint("BOTTOMRIGHT",0,0)
bottom:SetHeight(32)
local notice=U.text(W,"GameFontDisable","CENTER")
local headPool={}
local current,layouts,all,shown,total,free,matched,width
local function heading(x,y,w,entry)
  shown=shown+1
  local h=headPool[shown]
  if not h then
    h=U.hit(W,20,18,function(self)
      local key=self.entry.key or self.entry.name
      if self.entry.empty then B.expandedEmpty=not B.expandedEmpty
      else B.cfg.collapsed[key]=not B.cfg.collapsed[key] or nil end
      B.Refresh()
    end)
    h.label=U.text(h,"GameFontNormal","LEFT",20)
    h.label:SetPoint("LEFT",1,0)
    h.arrow=U.glyph(h,1,15)
    h.arrow:SetPoint("LEFT",0,0)
    U.tint(h.arrow,C.muted)
    h.line=U.line(h,0,3)
    h:SetScript("OnEnter",function(self)
      if self.entry.count then
        GameTooltip:SetOwner(self,"ANCHOR_TOP")
        GameTooltip:SetText(self.entry.name.." ("..self.entry.count..")")
        GameTooltip:Show()
      end
    end)
    h:SetScript("OnLeave",function() GameTooltip:Hide() end)
    headPool[shown]=h
  end
  if U.isClassic() then U.tint(h.line,U.palette().divider,.48) else h.line:SetVertexColor(.68,.73,.79,.14) end
  h.entry=entry
  h:ClearAllPoints()
  h:SetPoint("TOPLEFT",x,y)
  h:SetWidth(w)
  h.label:ClearAllPoints()
  h.label:SetPoint("LEFT",entry.section and 19 or 1,0)
  h.label:SetWidth(math.max(10,w-(entry.section and 22 or 3)))
  local closed=entry.closed or (entry.key and B.cfg.collapsed[entry.key])
  if entry.section then
    h.line:Show()
    h.arrow:SetTexCoord(closed and 4/16 or 1/16,closed and 5/16 or 2/16,0,1)
    h.arrow:Show()
    U.heading(h.label,U.isClassic())
    if U.isClassic() then U.tint(h.arrow,U.palette().accent) else U.tint(h.arrow,C.muted) end
    h.label:SetText(entry.section)
  else
    h.arrow:Hide()
    if entry.divide then h.line:Show() else h.line:Hide() end
    U.heading(h.label,U.isClassic(),true)
    h.label:SetText((closed and "+ " or "")..entry.name)
  end
  h:Show()
end
function B.Position()
  local c=B.cfg
  W:SetScale(c.scale)
  W:ClearAllPoints()
  if c.left and c.top then W:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",c.left,c.top)
  elseif c.x and c.y then W:SetPoint("TOP",UIParent,"BOTTOMLEFT",c.x,c.y+170)
  else W:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-42,-135) end
end
-- The leather band starts below the Classic frame and needs space for both rules.
function B.HeaderHeight()
  return U.isClassic() and 39 or 32
end
local function paginate(rows)
  local c=B.cfg
  local pitch=c.icons+c.gap
  width=32+pitch*B.Columns()-c.gap
  local contentTop=B.HeaderHeight()+40
  local limit=math.min(640,math.max(150,math.floor(UIParent:GetHeight()/c.scale)-163-contentTop))
  layouts={{height=0}}
  local p=layouts[1]
  for i,r in ipairs(rows) do
    local head=r.section and 27 or r.heads and (r.divide and 28 or 19) or 0
    local height=head+(#r>0 and pitch or 0)
    local after=r.section and rows[i+1] and not rows[i+1].section and 21+pitch or 0
    if #p>0 and p.height+height+after>limit then
      p={height=0}
      layouts[#layouts+1]=p
    end
    r.y=-contentTop-p.height-(r.divide and 7 or 0)
    r.itemY=-contentTop-p.height-head
    p[#p+1]=r
    p.height=p.height+height
  end
  B.pages=#layouts
  B.page=math.min(B.page,B.pages)
end
-- This preview reuses the current, unfiltered snapshot, without fetching items.
function B.CountMatches(q)
  local n=0
  if all and q~="" then
    for _,v in ipairs(all) do
      if not v.empty and JadeLedger.Search.CheckItem(v,q) then n=n+1 end
    end
  end
  return n
end
local function shade()
  matched=0
  local query=B.query
  local filter=B.bagFilter
  local search=query~="" or filter~=nil
  for _,v in ipairs(all) do
    local ok=(not filter or v.bagID==filter) and (query=="" or not v.empty and JadeLedger.Search.CheckItem(v,query))
    v.dim=search and not ok
    if ok and not v.empty then matched=matched+1 end
  end
  B.matched=matched
end
local function render()
  local c=B.cfg
  local p=layouts[B.page]
  current=p
  shown=0
  local pitch=c.icons+c.gap
  local height=B.HeaderHeight()+80+math.max(39,p.height)+(B.pages>1 and 21 or 0)
  local choosing=B.side=="owners"
  if choosing then height=B.HeaderHeight()+B.RosterHeight(width)+32 end
  W:SetSize(width,height)
  local classic=U.isClassic()
  U.inventory(W,classic,c.alpha/100)
  for _,bar in ipairs({plate,bottom}) do
    if bar.jadeSkin~=c.skin then
      bar.jadeSkin=c.skin
      local inset=classic and 5 or B.cfg.skin=="elvui" and 1 or 0
      bar:ClearAllPoints()
      local top=bar==plate and "TOP" or "BOTTOM"
      local dy=bar==plate and -inset or inset
      bar:SetPoint(top.."LEFT",inset,dy)
      bar:SetPoint(top.."RIGHT",-inset,dy)
      bar:SetHeight((bar==plate and B.HeaderHeight() or 32)-inset)
      if bar==plate then
        notice:ClearAllPoints()
        notice:SetPoint("TOP",0,-B.HeaderHeight()-48)
      end
    end
    U.bar(bar,classic,c.alpha/100)
  end
  U.heading(B.titleLabel,classic)
  U.back(B.edit,U.palette().field)
  notice:SetText(not choosing and #all==0 and L.noData or "")
  B.StartSlots()
  local index=0
  for _,row in ipairs(choosing and {} or p) do
    if row.section then heading(16,row.y-6,width-32,row) end
    for i,v in ipairs(row.heads or {}) do
      v.divide=row.divide and i==1
      local span=i==#row.heads and B.Columns()-v.start or v.span
      heading(16+v.start*pitch,row.y,span*pitch-c.gap,v)
    end
    for col,v in ipairs(row) do
      index=index+1
      B.Place(index,v,16+(v.xSlot or col-1)*pitch,row.itemY)
    end
  end
  for i=shown+1,#headPool do headPool[i]:Hide() end
  B.EndSlots()
  B.UpdateBar(total,free,matched,width)
  if B.RefreshSide then B.RefreshSide() end
  if B.RefreshRulePreview then B.RefreshRulePreview() end
end
function B.Reflow()
  if not current or not all then return end
  if StackSplitFrame and StackSplitFrame:IsShown() then B.defer=true return end
  paginate(B.Rows(all))
  render()
end
function B.Turn(delta)
  if B.side=="owners" then B.ScrollRoster(delta) return end
  if not current then return end
  local page=math.max(1,math.min(B.pages,B.page+delta))
  if page~=B.page then B.page=page render() end
end
W:SetScript("OnMouseWheel",function(_,delta) B.Turn(delta>0 and -1 or 1) end)
function B.Filter(jump)
  if not all or not W:IsShown() then return end
  shade()
  if jump and matched>0 and B.pages>1 then
    for n=1,B.pages do
      local page=(B.page+n-1)%B.pages+1
      for _,row in ipairs(layouts[page]) do
        for _,v in ipairs(row) do
          if not v.dim and not v.empty then B.page=page render() return end
        end
      end
    end
  end
  B.Dim()
  B.UpdateMatches(total,free,matched)
end
function B.Refresh(pending)
  if not W:IsShown() or not B.cfg or not B.character then return end
  if B.source=="guild" and not B.guild then B.guild=A.GetCurrentGuild() end
  if not A.GetCharacter(B.character) then B.character=A.GetCurrentCharacter() end
  if StackSplitFrame and StackSplitFrame:IsShown() then B.defer=true return end
  B.defer=nil
  if pending and current and B.source~="all" and not pending[B.source] and not pending.equipped and not pending.info then
    B.UpdateBar(total,free,matched,width)
    return
  end
  if B.bagFilter and (not B.cfg.strip or B.source~="bags" or #(A.GetCharacter(B.character).bags[B.bagFilter+1] or {})==0) then
    B.bagFilter=nil
  end
  all,total,free=B.Collect(true)
  paginate(B.Rows(all))
  shade()
  render()
end
W:SetScript("OnHide",function()
  B.StopSort()
  U.dismiss()
  B.edit:ClearFocus()
  if B.CloseSide then B.CloseSide(true) end
  current,layouts,all=nil,nil,nil
end)
W:SetScript("OnUpdate",function()
  B.SyncAlt()
  if B.defer and not StackSplitFrame:IsShown() then B.Refresh() end
end)
