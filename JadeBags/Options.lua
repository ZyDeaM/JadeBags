local _,B=...
local U,L,W=B.UI,B.L,B.window
local C=U.colors
local P=CreateFrame("Frame","JadeBags548Settings",UIParent)
local width,height=736,472
local right,col=280,248
P:SetFrameStrata("DIALOG")
P:SetSize(width,height)
P:SetClampedToScreen(true)
P:SetMovable(true)
P:EnableMouse(true)
P:RegisterForDrag("LeftButton")
P:SetScript("OnDragStart",function(f) f:StartMoving() end)
P:SetScript("OnDragStop",function(f) f:StopMovingOrSizing() B.PositionSide() end)
P:SetPoint("CENTER",UIParent,"CENTER",0,0)
U.panel(P)
P:Hide()
table.insert(UISpecialFrames,"JadeBags548Settings")
W:HookScript("OnHide",function() P:Hide() end)

local controls,labels,backgrounds={},{},{}
local function label(p,text,x,y,w,color,font,h,align)
  local t=U.text(p,font or "GameFontHighlight",align or "LEFT",w)
  t:SetPoint("TOPLEFT",x,-y)
  t:SetHeight(h or 24)
  t:SetText(text)
  U.color(t,color or C.text)
  labels[t]=color or C.text
  return t
end
local function note(p,text,x,y,w,h)
  local t=label(p,text,x,y,w or col,C.muted,"GameFontHighlightSmall",h or 24)
  if text=="" then labels[t]=nil end
  if h and h>24 and t.SetWordWrap then t:SetWordWrap(true) end
  return t
end
local function section(p,x,y,text,w)
  return label(p,text,x,y,w or col,C.strong)
end
local function selection(f)
  local bg=U.shape(f,"Action",C.active)
  bg:SetAllPoints()
  backgrounds[#backgrounds+1]=bg
  return bg
end
local rail=U.solid(P,"BACKGROUND",unpack(C.canvas))
rail:SetPoint("TOPLEFT",0,0)
rail:SetSize(160,height)
local leather=P:CreateTexture(nil,"BORDER")
leather:SetTexture(U.path.."Leather")
leather:SetPoint("TOPLEFT",5,-5)
leather:SetPoint("TOPRIGHT",-5,-5)
leather:SetHeight(46)
leather:Hide()
local brand=U.glyph(P,"Logo",32)
brand:SetPoint("TOPLEFT",12,-12)

label(P,"JadeBags",48,16,104,C.strong,"GameFontHighlightLarge")
local title=label(P,"",184,16,480,C.strong,"GameFontHighlightLarge")
local close=U.tool(P,5,function() P:Hide() end,L.close)
close:SetSize(32,32)
close:SetPoint("TOPRIGHT",-16,-16)
local currentProfile=label(P,"",16,400,128,C.text)
note(P,L.profile,16,376,128)
note(P,"v0.12.0",16,440,128)
local pages,nav,updates={},{},{}
local selected="general"
local titles={general=L.general,look=L.look,theme=L.theme,iconTab=L.iconTab,services=L.services,org=L.org,rulesTitle=L.groups,characters=L.ownerPanel}
local palette=U.palette()
local function update()
  palette=U.palette()
  local classic=U.isClassic()
  U.inventory(P,classic,1)
  if classic then U.bar(leather,true,1) leather:Show() else leather:Hide() U.back(P,palette.bar) end
  if rail.theme~=B.cfg.skin then
    local pad=classic and 5 or palette.edge and 1 or 0
    rail.theme=B.cfg.skin
    rail:ClearAllPoints()
    rail:SetPoint("TOPLEFT",pad,-pad)
    rail:SetSize(160-pad,height-2*pad)
  end
  U.tint(rail,palette.body,classic and .86 or 1)
  for _,f in ipairs(controls) do U.control(f,palette) end
  for _,bg in ipairs(backgrounds) do U.tint(bg,palette.selection) end
  for t,base in pairs(labels) do
    local color=base==C.strong and classic and palette.accent or base==C.muted and palette.muted or base==C.text and palette.text
    U.color(t,color or base)
  end
  U.refreshActions(palette)
  U.refreshMenu()
  local current=nav[selected]
  if current then
    U.color(current.label,palette.accent)
  end
  currentProfile:SetText(B.ProfileTitle())
  for _,fn in ipairs(updates) do fn() end
end
B.UpdateOptions=function() if P:IsShown() then update() end end
local function apply()
  B.bagFilter=nil B.expandedEmpty=nil
  B.Refresh() update()
end
local function selectPage(id)
  selected=pages[id] and id or "general"
  title:SetText(selected=="characters" and L.savedCharacters or titles[selected])
  for key,p in pairs(pages) do
    local btn=nav[key]
    local active=key==selected
    if active then p:Show() btn.bg:Show() else p:Hide() btn.bg:Hide() end
    btn.icon:SetAlpha(active and 1 or .82)
  end
  update()
end
for n,id in ipairs({"general","look","theme","iconTab","services","org","rulesTitle","characters"}) do
  local key=id
  local b=U.hit(P,144,32,function() selectPage(key) end,"JadeBags548Tab"..id)
  b:RegisterForClicks("LeftButtonUp")
  nav[key]=b
  b:SetPoint("TOPLEFT",8,-56-(n-1)*40)
  b.bg=selection(b)
  b.icon=U.navArt(b,n)
  b.icon:SetPoint("LEFT",6,0)
  b.label=label(b,titles[id],32,0,104,C.text,nil,32)
  local page=CreateFrame("Frame",nil,P)
  page:SetPoint("TOPLEFT",184,-64)
  page:SetSize(528,384)
  pages[key]=page
end

do
  local page,A=pages.characters,B.api
  local list=CreateFrame("Frame",nil,page)
  local ask=CreateFrame("Frame",nil,page)
  list:SetAllPoints()
  ask:SetAllPoints()
  local rows,limit,number={},7,1
  local key,record
  local function cancel()
    key,record=nil,nil
    ask:Hide()
  end
  page:SetScript("OnHide",cancel)
  P:HookScript("OnHide",cancel)
  note(list,L.removeInfo,0,0,528,40)
  local question=label(ask,"",0,8,528,C.strong,nil,48)
  note(ask,L.removeHint,0,56,528,40)
  U.action(ask,L.cancelRemove,0,-112,104,function() cancel() update() end,"primary","JadeBags548ForgetCancel")
  U.action(ask,L.deleteData,120,-112,120,function()
    local target=key
    local removed=A.RemoveCharacter(target,record)
    cancel()
    if removed then
      if B.character==target then B.SetSource("bags",A.GetCurrentCharacter())
      else B.Refresh() end
    end
    update()
  end,"danger","JadeBags548ForgetConfirm")
  for i=1,limit do
    local y=56+(i-1)*36
    local row={}
    rows[i]=row
    row.name=label(list,"",0,y,400,C.text,nil,32)
    row.current=label(list,L.currentCharacter,408,y,120,C.muted,nil,32,"CENTER")
    row.remove=U.action(list,L.removeShort,408,-y,120,function()
      if not row.key or row.key==A.GetCurrentCharacter() then return end
      key,record=row.key,A.GetCharacter(row.key)
      update()
    end,"danger","JadeBags548Forget"..i)
  end
  local count=note(list,"",0,340,192)
  local function turn(delta)
    number=number+delta
    update()
  end
  local prev=U.action(list,L.previous,208,-336,152,function() turn(-1) end,nil,"JadeBags548CharactersPrev")
  local nextPage=U.action(list,L.next,368,-336,160,function() turn(1) end,nil,"JadeBags548CharactersNext")
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel",function(_,delta) turn(delta>0 and -1 or 1) end)
  updates[#updates+1]=function()
    if selected~="characters" then cancel() return end
    local player=A.GetCurrentCharacter()
    if record and key~=player and A.GetCharacter(key)==record then
      question:SetText(L.removeAsk:format(key))
      list:Hide() ask:Show()
      return
    end
    cancel()
    list:Show()
    local keys=A.GetAllCharacters()
    local last=math.max(1,math.ceil(#keys/limit))
    number=math.max(1,math.min(number,last))
    for i,row in ipairs(rows) do
      local id=keys[(number-1)*limit+i]
      row.key=id
      row.name:SetText(id and JadeLedger.internal.CharacterLabel(id) or "")
      if id and id==player then row.current:Show() else row.current:Hide() end
      if id and id~=player then row.remove:Show() else row.remove:Hide() end
    end
    count:SetText(last>1 and number.." / "..last or "")
    if number>1 then prev:Show() else prev:Hide() end
    if number<last then nextPage:Show() else nextPage:Hide() end
  end
end

local function toggle(p,x,y,w,text,fn,id)
  local b=U.hit(p,w,32,fn,id)
  b:RegisterForClicks("LeftButtonUp")
  b:SetPoint("TOPLEFT",x,-y)
  b.label=label(b,text,0,0,w-40,C.text,nil,32)
  b.track=U.shape(b,"Switch",C.field,"ARTWORK")
  b.track:SetSize(32,16)
  b.track:SetPoint("RIGHT",0,0)
  b.thumb=U.shape(b,"Dot",C.strong,"OVERLAY")
  b.thumb:SetSize(12,12)
  function b:Sync(on)
    self.checked=not not on
    U.tint(self.track,on and palette.accent or palette.off or {.31,.36,.40})
    U.tint(self.thumb,on and (palette.ink or C.ink) or C.strong)
    self.thumb:ClearAllPoints()
    self.thumb:SetPoint("CENTER",self.track,"CENTER",on and 8 or -8,0)
  end
  return b
end
local function check(p,x,y,key,text,area)
  local function get()
    if area then return B.cfg.services[area]~=false end
    if key=="counts" then return JADELEDGER_548_CONFIG.tooltips end
    return B.cfg[key]
  end
  local b=toggle(p,x,y,col,text or L[key],function()
    if area then B.cfg.services[area]=not get()
    elseif key=="counts" then JADELEDGER_548_CONFIG.tooltips=not get()
    else B.cfg[key]=not get() end
    if key=="keys" then B.ApplyBindings() end
    if key=="minimap" then B.UpdateMinimap() end
    if key=="reverse" then B.StopSort() end
    apply()
  end,"JadeBags548Option"..key)
  updates[#updates+1]=function()
    b:Sync(get())
    U.setEnabled(b,not area or B.cfg.auto)
  end
  return b
end
local function step(p,x,y,key,low,high,inc,suffix,factor)
  local value=label(p,"",x+192,y,56,C.strong,nil,24,"RIGHT")
  label(p,L[key],x,y,192)
  local slider=U.hit(p,col,24,function() end,"JadeBags548Range"..key)
  slider:SetPoint("TOPLEFT",x,-y-24)
  slider.hover:Hide()
  local track=U.solid(slider,"BACKGROUND",.27,.31,.35)
  track:SetPoint("LEFT",8,0) track:SetSize(232,4)
  local bar=U.solid(slider,"BORDER",unpack(C.jade))
  bar:SetPoint("LEFT",8,0) bar:SetHeight(4)
  local knob=U.shape(slider,"Dot",C.strong,"ARTWORK")
  knob:SetSize(12,12)
  factor=factor or 1
  local function change(n)
    n=low+math.floor((n-low)/inc+.5)*inc
    n=math.min(high,math.max(low,n))
    if B.cfg[key]==n/factor then return end
    B.cfg[key]=n/factor
    if key=="scale" then B.Position() end
    B.Reflow()
    update()
  end
  local function drag()
    local dx=GetCursorPosition()/slider:GetEffectiveScale()-slider:GetLeft()-8
    change(low+dx*(high-low)/232)
  end
  slider:SetScript("OnMouseDown",function(self,k)
    if k=="LeftButton" then drag() self:SetScript("OnUpdate",drag) end
  end)
  local function stop(self) self:SetScript("OnUpdate",nil) end
  slider:SetScript("OnMouseUp",stop)
  slider:SetScript("OnHide",stop)
  slider:SetScript("OnEnter",function() knob:SetSize(16,16) end)
  slider:SetScript("OnLeave",function() knob:SetSize(12,12) end)
  slider:EnableMouseWheel(true)
  slider:SetScript("OnMouseWheel",function(_,d) change(B.cfg[key]*factor+(d>0 and inc or -inc)) end)
  updates[#updates+1]=function()
    local n=math.floor(B.cfg[key]*factor+.5)
    local dx=math.floor(232*math.min(1,math.max(0,(n-low)/(high-low)))+.5)
    value:SetText(n..(suffix or ""))
    knob:ClearAllPoints()
    knob:SetPoint("CENTER",slider,"LEFT",dx+8,0)
    bar:SetWidth(math.max(1,dx))
    U.tint(bar,palette.accent)
    U.tint(track,palette.off or {.27,.31,.35})
    U.tint(knob,palette.text or C.strong)
  end
end
local function field(p,x,y,id)
  local e=U.edit(p,id,"")
  controls[#controls+1]=e
  e:SetPoint("TOPLEFT",x,-y) e:SetSize(col,32)
  e:SetScript("OnHide",function(self) self:ClearFocus() end)
  return e
end
local function trim(e) return e:GetText():match("^%s*(.-)%s*$") end
local function selector(p,x,y,text,fn,id)
  label(p,text,x,y,col,C.muted)
  local b=U.hit(p,col,32,fn,id)
  b:RegisterForClicks("LeftButtonUp")
  b:SetPoint("TOPLEFT",x,-y-24)
  U.panel(b,C.field)
  b.label=label(b,"",8,0,col-40,C.strong,nil,32)
  local arrow=U.glyph(b,1,16)
  arrow:SetPoint("RIGHT",-8,0)
  b.arrow=arrow
  controls[#controls+1]=b
  return b
end
local function drop(p,x,y,key,text,options)
  local btn=selector(p,x,y,text,function(self)
    local items={}
    for _,op in ipairs(options) do
      local v=op[1]
      items[#items+1]={op[2],function()
        B.StopSort() B.cfg[key]=v B.page=1 apply()
      end,B.cfg[key]==v}
    end
    U.menu(self,items,false,col)
  end,"JadeBags548Option"..key)
  updates[#updates+1]=function()
    for _,op in ipairs(options) do if op[1]==B.cfg[key] then btn.label:SetText(op[2]) end end
  end
end

local general=pages.general
section(general,0,0,L.shortcuts)
check(general,0,32,"keys")
check(general,0,72,"lock")
check(general,0,112,"counts")
check(general,0,152,"currencies")
check(general,0,192,"minimap")
U.action(general,L.reset,0,-232,176,function() B.ResetPosition() update() end,"left")
section(general,0,272,L.search)
check(general,0,304,"showSaved")
U.action(general,L.guide,0,-344,160,function() if not W:IsShown() then B.Show("bags") end B.Side("help") end,"left")
section(general,right,0,L.profiles)
local function changeProfile(name)
  B.StopSort() B.Profile(name)
  B.Position() B.ApplyBindings()
  B.page=1 apply()
end
local profileButton=selector(general,right,32,L.profile,function(self)
  local names,items={},{}
  for k in pairs(JADEBAGS_548_CONFIG.profiles) do names[#names+1]=k end
  table.sort(names)
  for _,key in ipairs(names) do
    local id=key
    items[#items+1]={id=="Principal" and L.default or id,function() changeProfile(id) end,id==JADEBAGS_548_PROFILE}
  end
  U.menu(self,items,false,col)
end,"JadeBags548Optionprofile")
updates[#updates+1]=function() profileButton.label:SetText(B.ProfileTitle()) end
note(general,L.profileHint,right,96,col,40)
label(general,L.newName,right,160,col,C.muted)
local newName=field(general,right,184,"JadeBags548NewProfile")
newName:SetMaxLetters(32)
local profileStatus=note(general,"",right,272)
local function newProfile(copy)
  local name=trim(newName)
  U.color(profileStatus,C.danger)
  if name=="" then profileStatus:SetText(L.enter) newName:SetFocus() return end
  local list=JADEBAGS_548_CONFIG.profiles
  if list[name] or name==L.default then profileStatus:SetText(L.copyError) return end
  if copy then list[name]=CopyTable(B.cfg) end
  newName:SetText("") newName:ClearFocus()
  changeProfile(name)
  U.color(profileStatus,C.muted) profileStatus:SetText(L.saved)
end
newName:HookScript("OnTextChanged",function() profileStatus:SetText("") end)
newName:SetScript("OnEnterPressed",function() newProfile(false) end)
U.action(general,L.createProfile,right,-232,80,function() newProfile(false) end,"primary")
U.action(general,L.copy,right+88,-232,160,function() newProfile(true) end)

local look=pages.look
section(look,0,0,L.windows)
local views={{true,L.groups},{false,L.single}}
drop(look,0,32,"category",L.bagType,views)
drop(look,0,104,"bankCategory",L.bankCategory,views)
check(look,0,184,"compress")
check(look,0,224,"compact")
check(look,0,264,"strip")
check(look,0,304,"showFree")
section(look,right,0,L.sizing)
step(look,right,32,"columns",10,18,1)
step(look,right,96,"bankColumns",10,22,1)
step(look,right,160,"icons",30,46,1," px")
step(look,right,224,"gap",1,8,1," px")
step(look,right,288,"scale",70,130,5,"%",100)
U.action(look,L.resetLook,right,-352,col,function()
  for _,k in ipairs({"columns","icons","gap","scale","alpha","skin"}) do B.cfg[k]=B.defaults[k] end
  B.cfg.bankColumns=B.defaults.columns
  B.Position() apply()
end,"right")

local theme=pages.theme
section(theme,0,0,L.bagTheme)
drop(theme,0,32,"skin",L.theme,{{"jade",L.jade},{"dark",L.dark},{"classic",L.classic},{"silver",L.silver},{"elvui","ElvUI"}})
local elvStatus=note(theme,right,160,col,72)
step(theme,0,112,"alpha",65,100,5,"%")
check(theme,0,184,"quality")
check(theme,0,224,"junkTint")
section(theme,right,0,L.preview)
local sample=CreateFrame("Frame",nil,theme)
sample:SetPoint("TOPLEFT",right,-32) sample:SetSize(col,112)
U.panel(sample)
local samplePlate=U.solid(sample,"BORDER",1,1,1)
samplePlate:SetPoint("TOPLEFT",6,-6) samplePlate:SetPoint("TOPRIGHT",-6,-6) samplePlate:SetHeight(32)
local cap=U.text(sample,"GameFontHighlight","CENTER",216)
cap:SetPoint("TOP",0,-16)
local preview={}
for i,tex in ipairs({"INV_Misc_Rune_01","INV_Potion_54","INV_Misc_Food_15","INV_Sword_04","INV_Misc_Herb_19"}) do
  local icon=sample:CreateTexture(nil,"ARTWORK")
  icon:SetTexture("Interface\\Icons\\"..tex)
  icon:SetSize(38,38) icon:SetPoint("TOPLEFT",17+(i-1)*44,-49)
  icon:SetTexCoord(.08,.92,.08,.92)
  local trimTex=U.glyph(sample,"Trim",40,"OVERLAY")
  trimTex:SetPoint("CENTER",icon,"CENTER")
  preview[i]={rim=trimTex,icon=icon}
end
updates[#updates+1]=function()
  if selected~="theme" then return end
  cap:SetText(L.bags:format(UnitName("player")))
  local classic=U.isClassic()
  local info=palette
  elvStatus:SetText(B.cfg.skin=="elvui" and (info.bags and L.elvBags or info.loaded and L.elvActive or L.elvFallback) or "")
  U.inventory(sample,classic,B.cfg.alpha/100)
  U.bar(samplePlate,classic,B.cfg.alpha/100)
  U.heading(cap,classic)
  for i,v in ipairs(preview) do
    if B.cfg.quality and i>1 then local r,g,b=GetItemQualityColor(i) v.rim:SetVertexColor(r,g,b)
    else v.rim:SetVertexColor(.45,.5,.55) end
    if i==1 then v.icon:SetDesaturated(B.cfg.junkTint) end
  end
end

local icons=pages.iconTab
section(icons,0,0,L.iconsTitle)
for i,k in ipairs({"levels","boe","showQuest","showUpgrade","redGear"}) do check(icons,0,32+(i-1)*40,k) end
section(icons,right,0,L.recent)
check(icons,right,32,"showNew")
U.action(icons,L.mark,right,-72,col,JadeLedger.ClearNew548,"left")
drop(icons,0,240,"levelCorner",L.levelCorner,{{"TOPLEFT",L.tl},{"TOPRIGHT",L.tr},{"BOTTOMLEFT",L.bl},{"BOTTOMRIGHT",L.br}})
note(icons,L.diagonal,0,304,col,48)
local pawnStatus=note(icons,"",right,280,col,40)
local demo=CreateFrame("Frame",nil,icons)
demo:SetSize(88,88) demo:SetPoint("TOPLEFT",right+80,-152)
local art=demo:CreateTexture(nil,"ARTWORK")
art:SetAllPoints()
art:SetTexture("Interface\\Icons\\INV_Sword_04")
art:SetTexCoord(.08,.92,.08,.92)
local rim=U.glyph(demo,"Trim",96,"OVERLAY")
rim:SetPoint("CENTER")
local halo=U.glyph(demo,"NewGlow",112,"OVERLAY")
halo:SetPoint("CENTER")
local demoArrow=U.glyph(demo,"Upgrade",28,"OVERLAY")
local level=U.text(demo,"NumberFontNormal")
local bind=U.text(demo,"GameFontHighlightSmallOutline")
bind:SetPoint("BOTTOMLEFT",4,6)
updates[#updates+1]=function()
  if selected~="iconTab" then return end
  if B.cfg.quality then rim:SetVertexColor(.21,.52,1) else U.tint(rim,C.muted) end
  pawnStatus:SetText(B.cfg.showUpgrade and not B.PawnAvailable() and L.pawnMissing or "")
  B.PositionBadges(level,demoArrow,bind,B.cfg.levels,B.cfg.showUpgrade,B.cfg.boe)
  if B.cfg.showUpgrade then demoArrow:Show() else demoArrow:Hide() end
  level:SetText(B.cfg.levels and "496" or "")
  bind:SetText(B.cfg.boe and "BoE" or "")
  if B.cfg.showNew then halo:Show() else halo:Hide() end
end
local services=pages.services
section(services,0,0,L.shortcuts)
check(services,0,32,"auto")
note(services,L.autoHint,0,72,col,48)
section(services,right,0,L.openAt)
for i,area in ipairs({"bank","guild","mail","auctions","merchant","trade","void"}) do
  local k="service"..area:sub(1,1):upper()..area:sub(2)
  check(services,right,32+(i-1)*40,k,L[k],area)
end
local sorting=pages.org
section(sorting,0,0,L.display)
local modes={}
for _,id in ipairs(B.modes) do modes[#modes+1]={id,B.sortLabels[id]} end
drop(sorting,0,32,"mode",L.sortBy,modes)
check(sorting,0,104,"reverse")
section(sorting,right,0,L.ignored)
local locks=label(sorting,"",right,32,col)
note(sorting,L.sortingNote,right,64,col,56)
local confirmLocks=false
local release=U.action(sorting,L.clearLocks,right,-120,176,function()
  if confirmLocks then
    JADEBAGS_548_LOCKS={} confirmLocks=false B.StopSort() apply()
  else confirmLocks=true update() end
end,"danger")
updates[#updates+1]=function()
  if selected~="org" then confirmLocks=false return end
  local n=0
  for _,v in pairs(JADEBAGS_548_LOCKS) do if v then n=n+1 end end
  locks:SetText(n==0 and L.noPins or n==1 and L.onePin or L.nPins:format(n))
  release.label:SetText(confirmLocks and L.confirm or L.clearLocks)
  if n>0 then release:Show() else release:Hide() end
end
local direction=note(sorting,"",0,136,col,40)
note(sorting,L.moveHint,0,192,528,40)
local sortAction=U.action(sorting,L.sort,0,-256,168,function()
  P:Hide()
  if not W:IsShown() then B.Show("bags") end
  B.StartSort()
end,"primary","JadeBags548SortAction")
local sortHint=note(sorting,"",192,248,336,48)
local function updateSorting()
  if selected~="org" then return end
  local mode,reverse=B.cfg.mode,B.cfg.reverse
  local text=""
  if mode=="quality" then text=reverse and L.lowQuality or L.highQuality
  elseif mode=="item-level" then text=reverse and L.lowLevel or L.highLevel
  elseif mode=="manual" then text=L.byType
  elseif mode=="name" then text=reverse and "Z - A" or "A - Z" end
  direction:SetText(text)
  sortAction.label:SetText(B.IsSorting() and L.stop or L.sort)
  local canSort=not W:IsShown() or B.IsLive()
  U.setEnabled(sortAction,canSort)
  sortHint:SetText(not canSort and L.sortReadOnly or W:IsShown() and B.source=="bank" and L.sortBankHint or L.movingHint)
end

updates[#updates+1]=updateSorting
function B.RefreshSortOptions()
  if P:IsShown() and selected=="org" then updateSorting() end
end

local rules=pages.rulesTitle
local top,ruleIndex,confirm,profile=1,nil,false,nil
local entries={}
local enabled,loading=true,false
local rows=8
section(rules,0,0,L.orderRules,176)
local heading=section(rules,right,0,L.editRule)
local list=CreateFrame("Frame",nil,rules)
list:SetPoint("TOPLEFT",0,-32) list:SetSize(col,rows*32)
list:EnableMouseWheel(true)
local empty=note(list,L.noRules,0,40,col,32)
local name=field(rules,right,56,"JadeBags548RuleName")
name:SetMaxLetters(32)
local expr=field(rules,right,128,"JadeBags548RuleQuery")
label(rules,L.byName,right,32,col,C.muted)
label(rules,L.search,right,104,col,C.muted)
local matches=note(rules,"",right,168,144,32)
local status=note(rules,"",right,280,col,40)
local revert
local function feedback(message,color)
  status:SetText(message or "")
  U.color(status,color or C.muted)
  if revert then
    if message==L.unsaved then revert:Show() status:SetWidth(160) else revert:Hide() status:SetWidth(col) end
  end
end
local function changed()
  confirm=false
  local original=ruleIndex and B.cfg.rules[ruleIndex]
  local dirty
  if original then
    dirty=trim(name)~=original.name or trim(expr)~=original.query or enabled~=(original.enabled~=false)
  else
    dirty=trim(name)~="" or trim(expr)~=B.query or not enabled
  end
  feedback(dirty and L.unsaved or nil)
end
local function loadRule(index)
  GameTooltip:Hide()
  ruleIndex=index confirm=false
  local r=index and B.cfg.rules[index]
  loading=true
  enabled=not r or r.enabled~=false
  name:SetText(r and r.name or "")
  expr:SetText(r and r.query or B.query)
  loading=false
  feedback()
  update()
end
revert=U.action(rules,L.undoDraft,right+160,-280,88,function() loadRule(ruleIndex) end,"right","JadeBags548RuleRevert")
revert:Hide()
for i=1,rows do
  local index=i
  local b=U.hit(list,col,32,function() loadRule(top+index-1) end,"JadeBags548RuleRow"..i)
  b:SetPoint("TOPLEFT",0,-(i-1)*32)
  b.bg=selection(b)
  b.number=label(b,"",8,0,24,C.muted,"GameFontHighlightSmall",32)
  b.label=label(b,"",32,0,208,C.text,nil,32)
  b:SetScript("OnEnter",function(self)
    local current=B.cfg.rules[top+index-1]
    if not current then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText(current.name,unpack(C.strong))
    GameTooltip:AddLine((current.query:gsub("|","||")),.8,.84,.87,true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave",function() GameTooltip:Hide() end)
  b:SetScript("OnHide",function() if GameTooltip.IsOwned and GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
  b.off=label(b,L.inactive,184,0,56,C.muted,"GameFontHighlightSmall",32,"RIGHT")
  entries[i]=b
end
local function scroll(_,delta)
  GameTooltip:Hide()
  top=math.max(1,math.min(#B.cfg.rules-rows+1,top-delta)) update()
end
list:SetScript("OnMouseWheel",scroll)
local function move(d)
  GameTooltip:Hide()
  local t=B.cfg.rules
  if not ruleIndex or not t[ruleIndex+d] then return end
  t[ruleIndex],t[ruleIndex+d]=t[ruleIndex+d],t[ruleIndex]
  ruleIndex=ruleIndex+d
  top=math.max(1,math.min(math.max(top,ruleIndex-rows+1),ruleIndex))
  changed() apply()
end
local new=U.action(rules,L.new,192,0,56,function() loadRule() name:SetFocus() end,"right","JadeBags548RuleNew")
new:SetHeight(24)
local plus=U.navIcon(new,7)
plus:SetPoint("LEFT",0,0)
local up=U.action(rules,L.priority,0,-296,120,function() move(-1) end,nil,"JadeBags548RuleUp")
local down=U.action(rules,L.moveDown,128,-296,120,function() move(1) end,nil,"JadeBags548RuleDown")
for n,btn in ipairs({up,down}) do
  local arrow=U.glyph(btn,n==1 and 2 or 1,16)
  U.tint(arrow,C.muted)
  arrow:SetPoint("LEFT",8,0)
  btn.label:ClearAllPoints()
  btn.label:SetPoint("LEFT",32,0)
  btn.label:SetWidth(88)
  btn.label:SetJustifyH("LEFT")
end
local priority=note(rules,L.categoriesHint,0,344,col,40)
local active=toggle(rules,right,224,col,L.enabled,function()
  enabled=not enabled
  changed() update()
end,"JadeBags548RuleEnabled")
local previewRule=U.action(rules,L.preview,right+152,-168,96,function()
  P:Hide()
  if not W:IsShown() then B.Show("bags") elseif B.side=="owners" then B.CloseSide() end
  B.edit:SetText(trim(expr))
end,"right","JadeBags548RulePreview")
local function previewMatches()
  local query=trim(expr)
  U.setEnabled(previewRule,query~="")
  local count=B.CountMatches(query)
  matches:SetText(W:IsShown() and query~="" and (count==1 and L.oneMatch or L.matches:format(count)) or "")
end
B.RefreshRulePreview=function()
  if P:IsShown() and selected=="rulesTitle" then previewMatches() end
end
local function save()
  local key,query=trim(name),trim(expr)
  if key=="" then feedback(L.enter,C.danger) name:SetFocus() return end
  if query=="" then feedback(L.query,C.danger) expr:SetFocus() return end
  local t=B.cfg.rules
  for i,r in ipairs(t) do
    if i~=ruleIndex and r.name==key then feedback(L.copyError,C.danger) name:SetFocus() return end
  end
  if not ruleIndex then table.insert(t,1,{}) top=1 ruleIndex=1 end
  local r=t[ruleIndex]
  if r.name then B.cfg.collapsed[r.name]=nil end
  r.name,r.query,r.enabled=key,query,enabled
  B.cfg.collapsed[key]=nil
  B.cfg.category=true
  if B.source=="bank" then B.cfg.bankCategory=true end
  B.page=1 confirm=false
  name:ClearFocus() expr:ClearFocus()
  apply()
  feedback(L.saved)
end
name:SetScript("OnEnterPressed",function() expr:SetFocus() end)
name:SetScript("OnTabPressed",function() expr:SetFocus() end)
expr:SetScript("OnTabPressed",function() name:SetFocus() end)
expr:SetScript("OnEnterPressed",save)
U.action(rules,L.save,right+144,-352,104,save,"primary","JadeBags548RuleSave")
local remove=U.action(rules,L.removeShort,right,-352,96,function()
  if not ruleIndex then return end
  if not confirm then confirm=true feedback(L.confirmRemoval,C.danger) update() return end
  local gone=table.remove(B.cfg.rules,ruleIndex)
  B.cfg.collapsed[gone.name]=nil
  top=math.max(1,top-1)
  loadRule() apply()
end,"danger","JadeBags548RuleRemove")
local function onDraft(self)
  if loading then return end
  changed()
  remove.label:SetText(L.removeShort)
  if self==expr then previewMatches() end
end
name:HookScript("OnTextChanged",onDraft)
expr:HookScript("OnTextChanged",onDraft)
updates[#updates+1]=function()
  if profile~=B.cfg then
    profile=B.cfg top=1 ruleIndex=nil confirm=false enabled=true loading=true
    name:SetText("") expr:SetText(B.query)
    loading=false feedback()
  end
  if selected~="rulesTitle" then
    if confirm then changed() end
    confirm=false return
  end
  local t=B.cfg.rules
  if #t==0 then empty:Show() else empty:Hide() end
  for i,b in ipairs(entries) do
    local n=top+i-1
    local r=t[n]
    if r then
      b:Show()
      b.label:SetText(r.name)
      b.number:SetText(n)
      local muted=r.enabled==false
      b.label:SetWidth(muted and 144 or 208)
      if muted then b.off:Show() else b.off:Hide() end
      U.color(b.label,ruleIndex==n and palette.accent or muted and C.muted or C.text)
      U.color(b.number,ruleIndex==n and palette.accent or C.muted)
      if ruleIndex==n then b.bg:Show() else b.bg:Hide() end
    else b:Hide() end
  end
  priority:SetText(#t>rows and top.."–"..math.min(#t,top+rows-1).." / "..#t.."   "..L.scroll or L.categoriesHint)
  active:Sync(enabled)
  U.setEnabled(up,ruleIndex and ruleIndex>1)
  U.setEnabled(down,ruleIndex and ruleIndex<#t)
  if ruleIndex and t[ruleIndex] then
    remove:Show() heading:SetText(L.editRule)
  else remove:Hide() heading:SetText(L.newRule) end
  remove.label:SetText(confirm and L.confirm or L.removeShort)
  previewMatches()
end
P:HookScript("OnHide",function()
  if confirm then changed() end
  confirm=false confirmLocks=false
  name:ClearFocus() expr:ClearFocus() newName:ClearFocus()
  U.dismiss()
end)
function B.Options(id,standalone)
  if id=="help" then B.Side("help") return end
  if P:IsShown() and not id and not standalone then P:Hide() return end
  if not standalone and not W:IsShown() then B.Show("bags") end
  B.edit:ClearFocus()
  if not ruleIndex and trim(name)=="" and trim(expr)=="" then
    loading=true expr:SetText(B.query) loading=false
  end
  if UIParent.GetWidth then
    P:SetScale(math.min(1,(UIParent:GetWidth()-16)/width,(UIParent:GetHeight()-16)/height))
  end
  selectPage(id or selected)
  P:Show()
  B.PositionSide()
end
