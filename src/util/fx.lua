-->8
-- time

-- delays execution of callback by 2^n-1 frames.
-- can be a number between 1 and 9
function delay(n,callback,...)print("\^"..mid(1,n,9)) if(callback) then callback(...) end end

-->8
-- shake

function add_shake(p)
  local a=rnd(1)
  __shkx,_shky=p*cos(a),p*sin(a)
end

function update_shake()
  if abs(__shkx)+abs(__shky)<0.5 then
    __shkx,__shky=0,0
  end
  __shkx*=-0.7-rnd(2)
  __shky*=-0.7-rnd(2)
end

-->8
-- flicker

-- Returns a flicker object with update/draw methods
-- Usage:
--     flicker = flickr(30, 60, function() spr(1, 64, 64) end)
-- In the game loop:
--     function _draw()
--       cls()
--       if flicker:alive() then
--         flicker:draw()
--       end
--     end
function flickr(fr, dur, draw_fn, ...)
  if(not fr or not draw_fn)return
  local args = {...}
  return {
    elapsed = 0,
    _dur = dur or -1,
    
    update = function(self)
      self.elapsed += 1
      if(self._dur > 0) self._dur -= 1
      return self:alive()
    end,
    
    alive = function(self) return self._dur != 0 end,

    draw = function(self)
      if(not self:alive()) return false -- finished
      if self.elapsed % (fr * 2) < fr then
        draw_fn(unpack(args))
      end
    end,
  }
end

-->8
-- animations

function move(x1,y1,x2,y2,frames,trail_fn,draw_fn,callback,...)
  frames = max(0,frames or 1)
  local args = {...}
  return {
    x=x1,
    y=y1,
    elapsed=0,
    dur = frames,
    keep_alive=false,
    alive=function(self)return self.keep_alive or (self.elapsed < self.dur) end,
    update=function(self)
      -- call callback if done and clamp elapsed
      -- to prevent update after finish
      self.elapsed=min(self.elapsed+1,self.dur)
      if self.elapsed == self.dur and callback then 
        callback(unpack(args)) 
      end
      -- update position
      if trail_fn then
        local t=mid(0.0,self.elapsed/self.dur,1.0)
        local nx,ny=trail_fn(t, self.x, self.y, x2,y2,unpack(args))
        self.x,self.y=nx,ny
      end
      return self:alive()
    end,
    draw=function(self)
      if(draw_fn and self:alive()) draw_fn(self.x,self.y,x2,y2,unpack(args))
    end,
  }
end

function anim(type,frames,x1,y1,x2,y2,callback)
  local frame, anim_fn=0, anim_types[type] or anim_types["linear"]
  return function()
    frame+=1
    local t,final=mid(0.0,frame/frames,1.0), (frame>=frames)
    local x,y = anim_fn(t,x1,y1,x2,y2)
    if(final and callback)callback()
    return x, y, final
  end
end

anim_types = {
  linear = function(t,x1,y1,x2,y2) return x1 + (x2 - x1) * t, y1 + (y2 - y1) * t end,
  ease_in = function(t,x1,y1,x2,y2) return x1 + (x2 - x1) * (t*t), y1 + (y2 - y1) * (t*t) end,
  ease_out = function(t,x1,y1,x2,y2) return x1 + (x2 - x1) * (1 - (1 - t)*(1 - t)), y1 + (y2 - y1) * (1 - (1 - t)*(1 - t)) end,
  -- ease_in_out = function(t,x1,y1,x2,y2)
  --   if t < 0.5 then
  --     return x1 + (x2 - x1) * (2 * t * t), y1 + (y2 - y1) * (2 * t * t)
  --   else
  --     return x1 + (x2 - x1) * (1 - (-2 * t + 2) * (-2 * t + 2) / 2), y1 + (y2 - y1) * (1 - (-2 * t + 2) * (-2 * t + 2) / 2)
  --   end
  -- end
}

