local _,B=...
local S=JadeLedger
B.Constants=S.Constants
JadeBags.Constants=B.Constants
B.CallbackRegistry=S.NewRegistry548()
JadeBags.CallbackRegistry=B.CallbackRegistry
B.api=S.API
B.source="bags"
B.page=1
B.query=""
B.sizes={10,12,14,16}
B.sources={"bags","bank","equipped","mail","void","auctions","currencies","guild","all"}
B.modes={"manual","type","quality","name","item-level"}
B.defaults={columns=12,mode="manual",minimap=true,mapAngle=220,category=true,reverse=false,skin="jade",scale=1,auto=true,keys=true,levels=true,
  icons=35,gap=3,alpha=96,strip=true,compress=true,currencies=true,showNew=true,quality=true,lock=false,boe=true,
  showFree=false,showSaved=true,compact=true,redGear=true,showUpgrade=true,showQuest=true,junkTint=false,levelCorner="TOPLEFT"}
function B.Print(msg) print("|cff74e2c1JadeBags|r  "..msg) end
function B.Cycle(t,current,step)
  for k,v in ipairs(t) do if v==current then return t[(k-1+(step or 1))%#t+1] end end
  return t[1]
end
function B.Profile(name)
  JADEBAGS_548_CONFIG=JADEBAGS_548_CONFIG or {profiles={}}
  JADEBAGS_548_LOCKS=JADEBAGS_548_LOCKS or {}
  JADEBAGS_548_PROFILE=name or JADEBAGS_548_PROFILE or "Principal"
  local profiles=JADEBAGS_548_CONFIG.profiles
  local cfg=profiles[JADEBAGS_548_PROFILE] or {rules={},collapsed={}}
  if cfg.skin=="Noche" or cfg.skin=="Clásico" then
    cfg.skin="jade"
    cfg.category=true
  end
  -- Upgrade old profiles on their first use, including inactive profiles.
  if not cfg.themeRevision then
    if cfg.skin=="dark" then cfg.skin="jade" end
    cfg.themeRevision=1
  end
  if cfg.levelRight~=nil then
    cfg.levelCorner=cfg.levelRight and "TOPRIGHT" or "TOPLEFT"
    cfg.levelRight=nil
  end
  cfg.saved=cfg.saved or {}
  cfg.services=cfg.services or {}
  if cfg.bankCategory==nil then cfg.bankCategory=cfg.category~=false end
  cfg.bankColumns=cfg.bankColumns or cfg.columns or B.defaults.columns
  for k,v in pairs(B.defaults) do if cfg[k]==nil then cfg[k]=v end end
  profiles[JADEBAGS_548_PROFILE]=cfg
  B.cfg=cfg
  if B.UpdateMinimap then B.UpdateMinimap() end
end
function B.Columns()
  if B.source=="bank" then return B.cfg.bankColumns end
  return B.cfg.columns
end
function B.CanToggleLayout()
  return B.side~="owners" and B.source~="guild" and B.source~="all"
end
function B.Grouped()
  if B.source=="guild" or B.source=="all" then return true end
  if B.source=="bank" then return B.cfg.bankCategory end
  return B.cfg.category
end
function B.ToggleLayout()
  if not B.CanToggleLayout() then return end
  local k=B.source=="bank" and "bankCategory" or "category"
  B.cfg[k]=not B.cfg[k]
  B.page=1
  B.Refresh()
  if B.UpdateOptions then B.UpdateOptions() end
end
function B.IsLive()
  return B.side~="owners" and B.character==B.api.GetCurrentCharacter() and (B.source=="bags" or (B.source=="bank" and S.Open548.bank)) or false
end
function B.Locked(bag,slot)
  return JADEBAGS_548_LOCKS[bag..":"..slot]
end
function B.Pin(bag,slot,rank)
  local k=bag..":"..slot
  if JADEBAGS_548_LOCKS[k] then JADEBAGS_548_LOCKS[k]=nil else JADEBAGS_548_LOCKS[k]=rank or true end
  B.Refresh()
  if B.UpdateOptions then B.UpdateOptions() end
end
function B.SetSource(source,character)
  B.StopSort()
  B.bagFilter=nil
  B.expandedEmpty=nil
  B.guildTab=nil
  if B.CloseSide then B.CloseSide(true) end
  B.source=source
  B.character=character or B.character or B.api.GetCurrentCharacter()
  if source=="guild" then
    B.guild=B.guild or B.api.GetCurrentGuild() or B.api.GetAllGuilds()[1]
  end
  B.page=1
  B.Refresh()
end
function B.ChangeOwner(step)
  if B.source=="guild" then
    B.guild=B.Cycle(B.api.GetAllGuilds(),B.guild,step)
    B.SetSource("guild")
  elseif B.source~="all" then
    B.SetSource(B.source,B.Cycle(B.api.GetAllCharacters(),B.character,step))
  end
end
function B.Rule(name,query)
  for i=#B.cfg.rules,1,-1 do if B.cfg.rules[i].name==name then table.remove(B.cfg.rules,i) end end
  if query and query~="" then
    table.insert(B.cfg.rules,1,{name=name,query=query:sub(1,120)})
    B.cfg.category=true
  end
  B.cfg.collapsed[name]=nil
  B.Refresh()
end
function B.Status()
  B.Print("5.4.8 · "..(B.api.IsReady() and B.L.active or B.L.waiting).." · "..#B.api.GetAllCharacters().." "..B.L.characters.." · "..B.ProfileTitle())
end
