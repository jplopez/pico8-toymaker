-- lang.lua -- a small set of general utility functions

-- ============ print utils =============

-- print centered
function printc(str,y,clr)local x=(64-(#str*4)/2)return print(str,x,y,clr)end
-- print shadow
function prints(str,x,y,clr)print(str,x+1,y+1,7)return print(str,x,y,clr)end
-- print shadow centered
function printsc(str,y,c)return prints(str,(64-(#str*4)/2),y,c)end
-- print outlined
function printo(s,x,y,c,o) -- 34 tokens, 5.7 seconds
  color(o)
  ?'\-f'..s..'\^g\-h'..s..'\^g\|f'..s..'\^g\|h'..s,x,y
  return ?s,x,y,c
end
-- print outlined centered
function printoc(s,y,c,o)return printo(s,64-(#s*4)/2,y,c,o)end

-- print flashing text. Text is printed for ftime seconds every ftime*2 frames
-- s: string to print
-- x,y: position
-- ftime: flash time in frames (default: 2). 
-- clr: color (default: 7)
function printfl(s,x,y,ftime,clr)
  ftime = ftime or 2
  if(t()*10%(ftime*2) <= ftime) ?s,x,y,(clr or 7)
end


-- rich print: prints string with inline color and position codes
-- ^c : change color to n (0-15)
-- ^s : print sprite s (number)
function richprint(s,x,y,clr)
  color(clr or 7)
  local i=1
  local cx,cy=x,y
  while i<=#s do
    local c=sub(s,i,i)

    if c=='^' then -- code
      i+=1
      local n=sub(s,i,i)
      if n =='s' or n == 'c' then
        i+=1
        local sn=""
        while i<=#s do
          local ch=sub(s,i,i)
          if ch>='0' and ch<='9' then
            sn=sn..ch
            i+=1
          else
            break
          end
        end
        if n=='s' then
          spr(tonum(sn) or 0,cx,cy-2)
          cx+=8
        end
        if n=='c' then
          color(tonum(sn) or 7)
        end
      end
    else
      ?c,cx,cy
      cx+=4
    end
    i+=1
  end
end

-- ============ table utils =============

function serialize(tbl,level)
  if(tbl==nil)then return "" end
  level=level or 0
  local result={}
  local ind=rep(" ",2*level)

  for k,v in pairs(tbl)do
    local field=""
    if type(v)=="string"then field=tostr(k)..' : "'..v..'"'
    elseif type(v)=="function"then field=tostr(k)..' : "function"'
    elseif type(v)=="table"then field=tostr(k)..' :\n'..serialize(v,level+1)
    else field=tostr(k)..' : '..tostr(v) end 
    add(result,ind.."  "..field)
  end
  return ind..'{\n'..table_concat(result,"\n")..'\n'..ind..'}'
end

function table_concat(array,separator)
  if(array==nil or #array==0)return ""
  separator=separator or ","
  local result=""
  for i=1,#array do
    result=result..array[i]
    if(i<#array)result=result..separator
  end
  return result
end

function tblcopy(tbl)
  local c = {}
  if(tbl) for k,v in pairs(tbl) do c[k] = v end
  return c
end

-- =========== math utils =============

function btwn(v,min,max)return(v>=min and v<=max)end

-- ============== logging =================
_log_path="logs/"
_log_fn = "log"
_log_off=true

function log(txt,overwrite)
  if _log_off then return end
  if(type(txt)=="table")txt=serialize(txt)
  printh(txt,_log_path.._log_fn,overwrite)
end
function l(txt,o) log(pad(tostr(t()),10) ..txt,o) end

-- ============== sprites ================

function spr_glow(n,x,y,clr,offset,flip_x,flip_y)
  clr = clr or 0
  offset=offset or 1
  flip_x=flip_x or false
  flip_y=flip_y or false
  dclr = dominant_color(n)
  -- glow
  pal()
  pal(dclr,clr)
  spr(n,x-offset,y-offset,1,1,flip_x,flip_y)
  spr(n,x+offset,y+offset,1,1,flip_x,flip_y)
  spr(n,x-offset,y+offset,1,1,flip_x,flip_y)
  spr(n,x+offset,y-offset,1,1,flip_x,flip_y)
  pal()
  spr(n,x,y,1,1,flip_x,flip_y)
end

-- cache for dominant colors
__g_map = {}
-- find dominant color of sprite id
function dominant_color(id)
  if(__g_map[id])return __g_map[id]

  local sx = (id % 16) * 8
  local sy = flr(id/16) * 8
  local counts = {}
  local maxc, maxn = 0, 0

  for y=0,7 do
    for x=0,7 do
      local c = sget(sx+x, sy+y)
      if(c~=0) then --skip transparent
        counts[c] = (counts[c] or 0) + 1
        if counts[c] > maxn then
          maxn = counts[c]
          maxc = c
        end
      end
    end
  end

  __g_map[id] = maxc
  return maxc
end

-- draws a dialog box with a message.
-- flick: whether msg should flick (appear/disappear)
-- ftime: flicker time interval (default to 2)
function draw_dialog(msg,w,h,dclr,tclr,flick,ftime)
  if not msg then return end
  dclr=dclr or 3
  tclr=tclr or 7
  --ftime=ftime or 2
  w=w or 127
  h=h or 16
  local tx,dx1,dy1 = 64 - (#msg * 2) - 1, 64-(w/2), 54-(h/2)
  rectfill(dx1, dy1, dx1+w, dy1+h, dclr)
  if(flick) then
    printfl(msg, tx, dy1+(h/2)-2, ftime or 2, tclr)
  else 
    ?msg, tx, dy1+(h/2)-2, tclr
  end
end

-- =========== string utils ==============

function empty(s)return not s or s==""end

function rep(str, n)
  if (n<=0 or not str) return ""
  local r = ""
  for i=1,n do r=r..str end
  return r
end

-- pads string s to length l with character c (default: space)
-- left: if true, pads on the left side
function pad(s,l,c,left)
  s,c=tostr(s),c or" "
  if(#c==0 or l<1)return s
  while#s<l do s=left and c..s or s..c end
  return s
end

function muted()return(stat(48)-stat(49)==0)end