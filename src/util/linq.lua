function each(t,f) -- void
  if(t and f) then
    for v in all(t)do 
      if(type(f)=="function")f(v)
      if(type(f)=="string" and v[f])v[f](v)
    end 
  end
end

function any(t,p) -- bool
  if not p then return#t>0 end 
  local r = false
  for v in all(t)do 
    r = p(v) or r
  end
  return r
end

function every(t,p) -- bool
  if not p then return#t>0 end 
  for v in all(t)do 
    if (not p(v)) return false 
  end
  return true 
end

function first(t,p) -- value
  if(not t or #t==0)return nil
  if(not p)return t[1]
  for v in all(t)do if (p(v))return v end 
end


-- joins table elements into a string
function join(t,c,s,p) -- table
  s=s or","
  local r,f="",true
  for v in all(t)do
    if not c or c(v) then
      if not f then r=r..s end
      r=r..(p and p(v)or tostr(v))
      f=false
    end
  end
  return r
end

-- ============ predicate utils ============

function prop_is(val,p) return function(v) return v[p] and v[p]==val end end
function is(val,f) return function(v) return (val == (f and v[f] or v)) end end
function is_at(fx,fy) return function(v) return v.x==fx and v.y==fy end end
function fn_and(p1,p2) return function(v) return p1(v) and p2(v) end end