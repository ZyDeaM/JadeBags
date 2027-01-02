local _,B=...
local L=B.L
local U={}
-- Keep content colours (quality, money, class) separate from controls.
local C={warm={.183,.168,.15},canvas={.101,.122,.141},panel={.135,.157,.177},field={.178,.206,.228},
  strong={.95,.96,.975},text={.82,.855,.877},muted={.62,.681,.723},
  jade={.33,.868,.707},active={.112,.254,.239},danger={1,.49,.49},ink={.024,.129,.11}}
U.colors=C
function U.tint(texture,color,alpha) texture:SetVertexColor(color[1],color[2],color[3],alpha or 1) end
function U.color(text,color) text:SetTextColor(unpack(color)) end
function U.back(f,color,alpha) f:SetBackdropColor(color[1],color[2],color[3],alpha or 1) end
function U.setEnabled(f,enabled)
  if enabled then f:Enable() f:SetAlpha(1) else f:Disable() f:SetAlpha(.42) end
end
B.UI=U
local path="Interface\\AddOns\\JadeBags\\Assets\\"
local white="Interface\\Buttons\\WHITE8X8"
U.path=path
-- Original 4 x 4 atlas. Each cell has its own transparent gutter.
local icons={SingleView=10,CategoriesView=14,Character=9,Chest=0,Guild=1,All_Characters=2,Sorting=3,Cog=4,[5]=5,[10]=6,Search=7,["?"]=8,Currency="Currency",Bags="Logo"}
local navArt={4,10,11,12,13,3,14,2}
function U.emblem(tex,id)
  local x,y=id%4,math.floor(id/4)
  tex:SetTexture(path.."Emblems")
  tex:SetTexCoord(x/4,(x+1)/4,y/4,(y+1)/4)
  tex:SetVertexColor(1,1,1)
end
function U.art(tex,key)
  local id=icons[key]
  if id=="Currency" or id=="Logo" then
    tex:SetTexture(path..id) tex:SetTexCoord(0,1,0,1)
    tex:SetVertexColor(1,1,1)
  else U.emblem(tex,id) end
end
function U.navArt(f,n)
  local t=f:CreateTexture(nil,"ARTWORK")
  U.emblem(t,navArt[n])
  t:SetSize(20,20)
  return t
end
local function paint(t,r,g,b,a)
  t:SetTexture(white)
  t:SetVertexColor(r,g,b,a or 1)
  return t
end
function U.solid(parent,layer,r,g,b,a)
  return paint(parent:CreateTexture(nil,layer or "BACKGROUND"),r,g,b,a)
end
function U.line(p,x,y,x2)
  local t=U.solid(p,"BORDER",.68,.73,.79,.14)
  t:SetPoint("TOPLEFT",x,y)
  t:SetPoint("TOPRIGHT",x2 or -x,y)
  t:SetHeight(1)
  return t
end
function U.glyph(p,id,size,layer)
  local t=p:CreateTexture(nil,layer or "ARTWORK")
  if type(id)=="number" then
    t:SetTexture(path.."Toolbar")
    t:SetTexCoord(id/16,(id+1)/16,0,1)
  else t:SetTexture(path..id) end
  t:SetSize(size,size)
  return t
end
function U.text(p,font,align,width)
  local t=p:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
  if not font or type(font)=="string" and font:find("GameFont") then
    if t.SetShadowOffset and font~="GameFontHighlightSmallOutline" then t:SetShadowOffset(0,0) end
    U.color(t,font and font:find("Disable") and C.muted or font and font:find("Normal") and C.strong or C.text)
  end
  t:SetJustifyH(align or "LEFT")
  if width then
    t:SetWidth(width)
    t:SetHeight(18)
    if t.SetWordWrap then t:SetWordWrap(false) end
  end
  return t
end
function U.at(p,caption,x,y,font,width)
  local t=U.text(p,font,"LEFT",width)
  t:SetPoint("TOPLEFT",x,y)
  t:SetText(caption)
  return t
end
local frameSkin={bgFile=white}
function U.panel(f,color)
  f:SetBackdrop(frameSkin)
  U.back(f,color or C.panel)
end
function U.shape(f,id,color,layer)
  local t=f:CreateTexture(nil,layer or "BACKGROUND")
  t:SetTexture(path..id)
  U.tint(t,color)
  return t
end
function U.navIcon(f,id)
  local t=U.shape(f,"Nav",C.muted,"ARTWORK")
  t:SetSize(16,16)
  t:SetTexCoord(id/8,(id+1)/8,0,1)
  return t
end
local classicSkin={
  bgFile=white,
  edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
  edgeSize=14,insets={left=3,right=3,top=3,bottom=3}
}
local elvSkin={bgFile=white,edgeFile=white,edgeSize=1}
local jade={body=C.canvas,bar=C.panel,field=C.field,accent=C.jade,selection=C.active}
local classicPalette={
  rim={.94,.76,.41},background={.136,.104,.089},divider={.96,.73,.39},band="Leather",socket="Socket",
  body={.092,.065,.047},bar={.154,.112,.084},field={.094,.077,.062},
  accent={1,.82,.32},selection={.325,.21,.085},text={.95,.885,.74},muted={.76,.68,.55},
  ink={.16,.083,.024},off={.35,.282,.217},menu={.164,.117,.084}
}
local silverPalette={
  rim={.81,.875,.95},background={.071,.078,.091},divider={.66,.72,.81},band="Steel",socket="SteelSocket",
  body={.062,.07,.083},bar={.135,.15,.17},field={.079,.092,.11},
  accent={.888,.943,1},selection={.236,.28,.332},text={.816,.845,.88},muted={.636,.695,.76},
  ink={.055,.07,.10},off={.275,.305,.345}
}
function U.isClassic()
  return B.cfg.skin=="classic" or B.cfg.skin=="silver"
end
local dark={body={.045,.045,.052},bar={.091,.091,.102},field={.143,.143,.158},accent={.82,.845,.9},selection={.22,.225,.25}}
local elv={body={.10,.10,.10},bar={.135,.135,.135},field={.067,.067,.067},edge={.29,.29,.29},accent={.42,.78,1},selection={.12,.23,.29}}
local function rgb(v,default)
  if type(v)~="table" then return default end
  local r,g,b=v[1] or v.r,v[2] or v.g,v[3] or v.b
  if type(r)~="number" or type(g)~="number" or type(b)~="number" then return default end
  return {r,g,b}
end
function U.elvBags()
  local E=type(ElvUI)=="table" and ElvUI[1]
  local private=type(E)=="table" and E.private
  local bags=type(private)=="table" and private.bags
  return type(bags)=="table" and bags.enable
end
function U.palette()
  local key=B.cfg and B.cfg.skin
  if key=="classic" then return classicPalette end
  if key=="silver" then return silverPalette end
  if key=="dark" then return dark end
  if key~="elvui" then return jade end
  local E=type(ElvUI)=="table" and ElvUI[1]
  if type(E)~="table" or type(E.media)~="table" then return elv end
  local m=E.media
  local data=type(E.db)=="table" and E.db.general or {}
  local bg=rgb(m.backdropcolor or data.backdropcolor,elv.body)
  local edge=rgb(m.bordercolor or data.bordercolor,elv.edge)
  local accent=rgb(m.rgbvaluecolor or data.valuecolor or E.myClassColor,elv.accent)
  -- Preserve the profile hue while keeping selected labels legible on dark panels.
  local light=.213*accent[1]+.715*accent[2]+.072*accent[3]
  if light<.56 then
    local lift=(.56-light)/(1-light)
    for i=1,3 do accent[i]=accent[i]+(1-accent[i])*lift end
  end
  local selection={}
  for i=1,3 do selection[i]=bg[i]*.78+accent[i]*.22 end
  return {body=bg,bar=rgb(m.backdropfadecolor or data.backdropfadecolor,elv.bar),field=elv.field,
    edge=edge,accent=accent,selection=selection,loaded=true,bags=U.elvBags()}
end
function U.control(f,palette)
  U.back(f,palette.field)
  if f.focusLine then U.tint(f.focusLine,palette.accent) end
  if f.arrow then U.tint(f.arrow,palette.accent) end
  if f.hover then U.tint(f.hover,palette.accent,.1) end
end
function U.inventory(f,classic,alpha)
  local key=B.cfg.skin
  local theme=U.palette()
  if f.jadeSkin~=key then
    f.jadeSkin=key f.jadeClassic=classic
    f:SetBackdrop(classic and classicSkin or key=="elvui" and elvSkin or frameSkin)
    if classic then f:SetBackdropBorderColor(theme.rim[1],theme.rim[2],theme.rim[3],1) end
  end
  if classic then U.back(f,theme.background,alpha)
  else
    U.back(f,theme.body,alpha)
    if theme.edge then f:SetBackdropBorderColor(theme.edge[1],theme.edge[2],theme.edge[3],1) end
  end
end
function U.bar(t,classic,alpha)
  if classic then t:SetTexture(path..U.palette().band) t:SetVertexColor(1,1,1,alpha)
  else t:SetTexture(white) U.tint(t,U.palette().bar,alpha) end
end
function U.heading(t,classic,sub)
  if classic then U.color(t,U.palette().accent)
  elseif B.cfg.skin=="elvui" and not sub then U.color(t,U.palette().accent)
  else U.color(t,sub and C.text or C.strong) end
end
function U.hint(f,title,desc)
  f:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    GameTooltip:SetText(type(title)=="function" and title() or title,unpack(C.strong))
    if desc then GameTooltip:AddLine(type(desc)=="function" and desc() or desc,.79,.84,.87,true) end
    GameTooltip:Show()
  end)
  f:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
function U.hit(parent,w,h,fn,name,kind)
  local f=CreateFrame(kind or "Button",name,parent)
  f:SetSize(w,h)
  f:RegisterForClicks("LeftButtonUp","RightButtonUp")
  f:SetScript("OnClick",fn)
  local glow=U.solid(f,"HIGHLIGHT",.83,.91,1,.08)
  glow:SetAllPoints()
  f.hover=glow
  return f
end
function U.tool(p,id,fn,title,desc,name)
  local f=U.hit(p,32,24,fn,name)
  local face=U.solid(f,"BACKGROUND",1,1,1,0)
  face:SetAllPoints()
  f.face=face
  if icons[id] then
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetSize(id=="Bags" and 28 or 20,id=="Bags" and 28 or 20)
    f.icon:SetPoint("CENTER")
    U.art(f.icon,id)
  else
    f.icon=U.glyph(f,id,18)
    f.icon:SetPoint("CENTER")
    U.tint(f.icon,C.text)
  end
  U.hint(f,title,desc)
  f:SetScript("OnMouseDown",function(self) U.tint(self.face,C.text,.15) end)
  f:SetScript("OnMouseUp",function(self) U.tint(self.face,C.text,0) end)
  f:HookScript("OnLeave",function(self) U.tint(self.face,C.text,0) end)
  return f
end
function U.edit(parent,name,hint)
  local f=CreateFrame("EditBox",name,parent)
  f:SetFontObject(GameFontHighlight)
  f:SetAutoFocus(false)
  f:SetMaxLetters(120)
  f:SetTextInsets(8,8,0,0)
  f:SetHeight(24)
  U.panel(f,C.field)
  local focus=U.solid(f,"BORDER",unpack(C.jade))
  focus:SetPoint("BOTTOMLEFT",0,0)
  focus:SetPoint("BOTTOMRIGHT",0,0)
  focus:SetHeight(2)
  focus:Hide()
  f.focusLine=focus
  local t=U.text(f,"GameFontDisableSmall")
  t:SetPoint("LEFT",8,0)
  t:SetText(hint)
  f.placeholder=t
  local function sync(self)
    if self:GetText()=="" and not self.focus then t:Show() else t:Hide() end
  end
  f:SetScript("OnEditFocusGained",function(self)
    self.focus=true sync(self)
    focus:Show()
  end)
  f:SetScript("OnEditFocusLost",function(self)
    self.focus=false sync(self)
    focus:Hide()
  end)
  f:SetScript("OnTextChanged",sync)
  f:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
  f:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
  return f
end
local primaryActions={}
function U.refreshActions(palette)
  for _,b in ipairs(primaryActions) do
    U.tint(b.face,palette.accent)
    U.color(b.label,palette.ink or C.ink)
  end
end
function U.action(p,caption,x,y,w,fn,style,name)
  local f=U.hit(p,w,32,fn,name)
  f:RegisterForClicks("LeftButtonUp")
  f:SetPoint("TOPLEFT",x,y)
  f.style=style or "quiet"
  local align=style=="left" and "LEFT" or style=="right" and "RIGHT" or "CENTER"
  f.label=U.text(f,"GameFontHighlight",align,w)
  f.label:SetPoint("CENTER")
  f.label:SetText(caption)
  if style=="primary" then
    primaryActions[#primaryActions+1]=f
    f.face=U.shape(f,"Action",C.jade)
    f.face:SetAllPoints()
    U.color(f.label,C.ink)
    f.hover:SetTexture(path.."Action")
    f.hover:SetVertexColor(1,1,1,.16)
    f:SetScript("OnMouseDown",function(self) U.tint(self.face,U.palette().accent,.7) end)
    local function restore(self) U.tint(self.face,U.palette().accent) end
    f:SetScript("OnMouseUp",restore)
    f:SetScript("OnLeave",restore)
  elseif style=="danger" then U.color(f.label,C.danger)
  else U.color(f.label,C.text) end
  return f
end

function U.caption(frame,width)
  local label=U.text(frame,"GameFontNormal","LEFT",width-56)
  label:SetPoint("TOPLEFT",16,-8)
  local close=U.tool(frame,5,function() frame:Hide() end,L.close)
  close:SetSize(24,24)
  close:SetPoint("TOPRIGHT",-8,-4)
  return label,close
end

-- Menus share a single set of rows. The click shield prevents accidental item use.
local menu=CreateFrame("Frame","JadeBags548Menu",UIParent)
menu:SetFrameStrata("FULLSCREEN_DIALOG")
menu:EnableMouse(true)
menu:EnableMouseWheel(true)
menu:SetClampedToScreen(true)
U.panel(menu,{.213,.24,.267})
menu:Hide()
local shield=CreateFrame("Button",nil,UIParent)
shield:SetFrameStrata("FULLSCREEN_DIALOG")
shield:SetFrameLevel(1)
menu:SetFrameLevel(10)
shield:SetAllPoints(UIParent)
shield:RegisterForClicks("LeftButtonDown","RightButtonDown")
shield:Hide()
function U.dismiss()
  menu:Hide()
  shield:Hide()
  menu.items=nil
end
shield:SetScript("OnClick",U.dismiss)
menu:SetScript("OnHide",function() shield:Hide() end)
table.insert(UISpecialFrames,"JadeBags548Menu")
local buttons={}
local maxRows=12
local function redraw()
  local palette=U.palette()
  local classic=U.isClassic()
  U.inventory(menu,classic,1)
  if not classic then U.back(menu,palette.menu or palette.bar) end
  local items=menu.items
  local n=math.min(maxRows,#items)
  menu:SetSize(menu.w,n*32+16)
  for i=1,math.max(n,#buttons) do
    local row=buttons[i]
    if i<=n then
      if not row then
        row=U.hit(menu,100,32,function(self,key)
          local handle=self.entry[2]
          U.dismiss()
          if handle then handle(key) end
        end,"JadeBags548Choice"..i)
        row:SetPoint("TOPLEFT",8,-8-(i-1)*32)
        row.active=U.solid(row,"BACKGROUND",1,1,1,0)
        row.active:SetAllPoints()
        row.label=U.text(row,"GameFontHighlight","LEFT",110)
        row.label:SetPoint("LEFT",21,0)
        row.check=U.glyph(row,9,14)
        row.check:SetPoint("LEFT",3,0)
        buttons[i]=row
      end
      local entry=items[i+menu.offset]
      row.entry=entry
      U.setEnabled(row,not entry.disabled)
      row:SetWidth(menu.w-16)
      row.label:SetWidth(menu.w-48)
      row.label:SetText(entry[1])
      U.tint(row.active,palette.selection,entry[3] and .85 or 0)
      U.tint(row.check,palette.accent)
      U.tint(row.hover,palette.accent,.13)
      U.color(row.label,entry[3] and palette.accent or palette.text or C.strong)
      if entry[3] then row.check:Show() else row.check:Hide() end
      row:Show()
    else row:Hide() end
  end
end
menu:SetScript("OnMouseWheel",function(_,delta)
  menu.offset=math.max(0,math.min(#menu.items-maxRows,menu.offset-delta))
  redraw()
end)
function U.refreshMenu()
  if menu:IsShown() and menu.items then redraw() end
end
function U.menu(anchor,items,right,width,up)
  GameTooltip:Hide()
  if #items==0 then return end
  menu.items,menu.offset,menu.w=items,0,width or 202
  menu:ClearAllPoints()
  local side=right and "RIGHT" or "LEFT"
  menu:SetPoint((up and "BOTTOM" or "TOP")..side,anchor,(up and "TOP" or "BOTTOM")..side,0,up and 3 or -3)
  redraw()
  shield:Show()
  menu:Show()
end
