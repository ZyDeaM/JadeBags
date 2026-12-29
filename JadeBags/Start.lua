-- Interface 50400. Store the inventory model separately from the view state.
local _,ui=...
JadeBags={API={}}
JadeLedger={API={},Search={},internal={Search={},Utilities={},Tracking={}}}
ui.Sorting={}
local es=GetLocale():sub(1,2)=="es"
ui.Locales={
  ACCOUNT_GOLD_X=es and "Saldo de la cuenta%s" or "Account balance%s",
  FACTION_REALM_WIDE_GOLD_X=es and "Reino y facción%s" or "Realm and faction%s",
  REALM_X_X_X="%s  (%d)",
  HOLD_SHIFT_TO_SHOW_ACCOUNT_TOTAL=es and "Mayús para ver todos los reinos" or "Hold Shift for all realms"
}
local tags=es and {"Bolsas","Banco","Correo","Equipo","Vacío","Subastas"} or
                    {"Bags","Bank","Mail","Gear","Void storage","Auctions"}
local text={}
for i,k in ipairs({"BAGS","BANK","MAIL","EQUIPPED","VOID","AUCTIONS"}) do
  text[k.."_X"]=tags[i].." %d"
end
JadeLedger.internal.Locales=text
