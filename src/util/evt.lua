-- EVT - simple event system
-- See: #event-bus-srcutilevtlua
evt=class:extend({
  _l={}, -- listeners
  
  add=function(_ENV,obj)
    --if(not obj) return 
    if any(_l,is(obj)) then return end
    add(_l,obj)
  end,
  
  del=function(_ENV,obj)
    if(not obj)return
    del(_l,obj)
  end,
  
  emit=function(_ENV,ev,d)
    l("evt("..tostr(ev)..")")
    if(not ev or ev=="")return
    d = d or {}
    local fn = "on_"..tostr(ev)
    for v in all(_l) do
      if(v[fn]) v[fn](v,d)
    end
  end,
  
})