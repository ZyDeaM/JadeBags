local _,B=...
local A,U=B.api,B.UI
local W=B.window
local money=CreateFrame("Frame","JadeBags548Money",W)
money:EnableMouse(true)
local goldY
money:SetHeight(28)
local amount=U.text(money,"GameFontHighlight","RIGHT")
amount:SetPoint("RIGHT",-5,0)
money.amount=amount
local tip=CreateFrame("GameTooltip","JadeBags548MoneyTooltip",UIParent,"GameTooltipTemplate")
tip:SetFrameStrata("TOOLTIP")
tip:SetClampedToScreen(true)
tip:EnableMouse(false)
tip:Hide()
local function balance(key)
  if key==A.GetCurrentCharacter() then return GetMoney() end
  local c=A.GetCharacter(key)
  return c and c.money or 0
end
local format="%s|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:1:0|t  %d|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:1:0|t  %d|TInterface\\MoneyFrame\\UI-CopperIcon:12:12:1:0|t"
local function coins(copper)
  copper=math.floor(copper or 0)
  local g=math.floor(copper/10000)
  return format:format(BreakUpLargeNumbers and BreakUpLargeNumbers(g) or g,math.floor(copper/100)%100,copper%100)
end
local function summary(account)
  local target=A.GetCharacter(B.character)
  local d=target.details
  local rows,realms,total={},{},0
  for _,key in ipairs(A.GetAllCharacters()) do
    local info=A.GetCharacter(key).details
    local realm=info.realmNormalized
    if (not info.show or info.show.gold~=false) and (account or (realm==d.realmNormalized and d.faction==info.faction)) then
      local value=balance(key)
      total=total+value
      if account then
        if not realms[realm] then
          realms[realm]={name=info.realm or realm,count=0,value=0}
          rows[#rows+1]=realms[realm]
        end
        local row=realms[realm]
        row.value=row.value+value
        row.count=row.count+1
      else
        local colors=CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS or {}
        rows[#rows+1]={name=info.character or key,value=value,color=colors[info.class] or colors[info.className],selected=key==B.character}
      end
    end
  end
  table.sort(rows,function(a,b)
    if a.selected~=b.selected then return a.selected end
    if a.value==b.value then return a.name<b.name end
    return a.value>b.value
  end)
  return total,rows
end
local hovering
local function draw()
  if not hovering or not money:IsShown() or not W:IsShown() then return end
  local account=B.source=="all" or IsShiftKeyDown()
  tip:ClearLines()
  if B.source=="guild" then
    local g=B.guild and A.GetGuild(B.guild)
    if not g or g.money==nil then tip:Hide() return end
    tip:AddDoubleLine(g.details.guild or B.guild,coins(g.money),1,.82,.25,1,1,1)
  else
    local total,rows=summary(account)
    local title=account and B.Locales.ACCOUNT_GOLD_X or B.Locales.FACTION_REALM_WIDE_GOLD_X
    tip:AddDoubleLine(title:format(""),coins(total),1,.82,.28,1,1,1)
    if not account then
      local d=A.GetCharacter(B.character).details
      tip:AddLine((d.realm or d.realmNormalized).."  ·  "..(_G[(d.faction or ""):upper()] or d.faction or ""),.8,.78,.7)
    end
    tip:AddLine(" ")
    for _,row in ipairs(rows) do
      local color=row.color or {r=.9,g=.86,b=.78}
      local name=row.count and B.Locales.REALM_X_X_X:format(row.name,row.count) or row.name
      tip:AddDoubleLine(name,coins(row.value),color.r,color.g,color.b,1,1,1)
    end
    if not account then
      tip:AddLine(" ")
      tip:AddLine(B.Locales.HOLD_SHIFT_TO_SHOW_ACCOUNT_TOTAL,.47,.88,.55)
    end
  end
  tip:Show()
end
local function leave()
  hovering=false
  money:UnregisterEvent("MODIFIER_STATE_CHANGED")
  tip:Hide()
end
money:SetScript("OnEnter",function(self)
  hovering=true
  self:RegisterEvent("MODIFIER_STATE_CHANGED")
  tip:SetOwner(self,"ANCHOR_NONE")
  tip:ClearAllPoints()
  tip:SetPoint("BOTTOMRIGHT",self,"TOPRIGHT",0,4)
  draw()
end)
money:SetScript("OnLeave",leave)
money:SetScript("OnHide",leave)
W:HookScript("OnHide",leave)
function B.UpdateGold()
  if not B.character or not W:IsShown() then return end
  local value
  if B.source=="guild" then
    local g=B.guild and A.GetGuild(B.guild)
    value=g and g.money
  elseif B.source=="all" then value=summary(true)
  else value=balance(B.character) end
  if value==nil then money:Hide() return end
  local y=U.isClassic() and 5 or 1
  if y~=goldY then
    goldY=y
    money:ClearAllPoints()
    money:SetPoint("BOTTOMRIGHT",-6,y)
  end
  amount:SetText(coins(value))
  -- The same hit rectangle covers all three coin textures and their gaps.
  money:SetWidth(math.max(104,math.ceil(amount:GetStringWidth())+13))
  money:Show()
  draw()
end
money:RegisterEvent("PLAYER_MONEY")
money:SetScript("OnEvent",function(self,event,key)
  if event=="PLAYER_MONEY" then B.UpdateGold()
  elseif key=="LSHIFT" or key=="RSHIFT" then draw() end
end)
