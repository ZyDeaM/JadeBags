-- Recursive descent, lowest precedence first. Blank or incomplete terms
-- never run Lua supplied by the player.
local engine=JadeLedger.internal.Search
local function combine(left,right,choice)
  if choice then return function(v) return left(v) or right(v) end end
  return function(v) return left(v) and right(v) end
end
local function never() return false end
function engine.Compile(s)
  if #s>120 then return never end
  local pos,bad=1,false
  local function peek()
    pos=s:find("%S",pos) or #s+1
    return s:sub(pos,pos)
  end
  local expression
  local function atom(level)
    local negate=false
    while peek()=="!" do pos=pos+1 negate=not negate end
    local fn
    if peek()=="(" then
      if level>15 then bad=true return never end
      pos=pos+1
      fn=expression(level+1)
      if peek()~=")" then bad=true return never end
      pos=pos+1
    else
      local endAt=s:find("[()&|]",pos) or #s+1
      local term=s:sub(pos,endAt-1):gsub("%s+$","")
      if term=="" then bad=true return never end
      pos=endAt
      term=term:gsub("^#",""):gsub("^(%a*)%s*([<>:=]+)%s*","%1%2")
      local a,b=term:match("^(%d+)%s*%-%s*(%d+)$")
      if a then
        a,b=tonumber(a),tonumber(b)
        fn=function(v) return v.level and v.level>=a and v.level<=b end
      else fn=engine.ApplyKeyword(term) end
    end
    if negate then return function(v) return not fn(v) end end
    return fn
  end
  local function intersection(level)
    local match=atom(level)
    while not bad and peek()=="&" do
      pos=pos+1
      match=combine(match,atom(level),false)
    end
    return match
  end
  expression=function(level)
    local match=intersection(level)
    while not bad and peek()=="|" do
      pos=pos+1
      match=combine(match,intersection(level),true)
    end
    return match
  end
  local match=expression(0)
  if bad or peek()~="" then return never end
  return match
end
