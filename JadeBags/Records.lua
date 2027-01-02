local ledger=JadeLedger
local state=ledger.internal
local api=ledger.API
local function keys(map)
  local list={}
  for k in pairs(map) do list[#list+1]=k end
  table.sort(list)
  return list
end
function api.IsReady() return state.Tracking.isReady end
function api.IsBagEventPending() return state.BagCache.isUpdatePending end
function api.GetCurrentCharacter() return state.BagCache.currentCharacter end
function api.GetCurrentGuild() return state.GuildCache.currentGuild end
function api.GetCharacter(k) return JADELEDGER_548_DATA.Characters[k] end
function api.GetGuild(k) return JADELEDGER_548_DATA.Guilds[k] end
function api.GetAllCharacters() return keys(JADELEDGER_548_DATA.Characters) end
function api.RemoveCharacter(key,expected)
  local active=api.GetCurrentCharacter()
  if not api.IsReady() or not active or key==active or not expected or api.GetCharacter(key)~=expected then
    return false
  end
  JADELEDGER_548_SUMMARIES.Characters[key]=nil
  JADELEDGER_548_DATA.Characters[key]=nil
  return true
end
function api.GetAllGuilds() return keys(JADELEDGER_548_DATA.Guilds) end
function api.GetCurrencyInfo(id) return state.Tracking.GetCurrencyTooltipData(id) end
function api.GetInventoryInfo(link,realm,faction)
  if type(link)~="string" then return {characters={},guilds={}} end
  local key=link:match("battlepet:%d+") or link:match("item:%d+")
  if not key then return {characters={},guilds={}} end
  return state.ItemSummaries:GetTooltipInfo(key,realm,faction)
end
function api.GetInventoryInfoByItemID(id)
  return api.GetInventoryInfo("item:"..id)
end
JadeBags.API.GetInventoryInfo=api.GetInventoryInfo
function ledger.Search.GetBaseInfo(entry)
  local copy={}
  for k,v in pairs(entry) do copy[k]=v end
  ledger.Search.GetClassSubClass(copy)
  return copy
end
