sequence = class:extend({
  state = "init",
  x=0,y=0,
  w=16,h=16,
  sprs = {},  -- sprites for each slot
  idx = 0,    -- current index is last slot you collected (0 = none)
  __len=3,    -- length of sequence
  __fxqueue = {},
  
  init = function(_ENV)
    class.init(_ENV)
    evt:add(_ENV)
  end,

  on_toy_dropped_success = function(_ENV,data)
    if data.toy and data.slot 
        and data.slot == idx+1
        and data.toy.s == sprs[data.slot] then
      idx=mid(1,idx+1,__len)
      if idx == __len then
        state = "complete"
      else
        _flick_slot(_ENV,idx,10,true)
      end
    end
  end,

  on_toy_dropped_fail = function(_ENV,data) 
    for i=1,idx do
      _flick_slot(_ENV, i, 8,true)
    end
    idx=max(0,idx-1) 
  end,

  on_sequence_complete = function(_ENV,data)
    for i=1,#sprs do
      local _x1,_y1= x+w/4+(i-1)*w, y+h/4
      add_particles("fireworks",50, {x=_x1, y=_y1})
    end
    sfx(8)
    state="init"
    idx=0
  end,

  get = function(_ENV,i) return sprs[mid(1,i,__len)] end,

  _flick_slot = function(_ENV,slot_idx,clr,skip_toy)
    clr=clr or 11
    add(__fxqueue,
      flickr(2,15,_draw_slot,_ENV,slot_idx,true,clr,skip_toy))
  end,

  update = function(_ENV)
    if #__particles > 0 then return end
    if(state == "complete") on_sequence_complete(_ENV)
    each(__fxqueue, function(fx)
      fx:update()
      if(not fx:alive()) del(__fxqueue,fx)
    end)
  end,

  draw = function(_ENV) 
    for i=1,#sprs do _draw_slot(_ENV,i,i<=idx, 11, 
      (state=="complete") and (#__particles>0)) end 
    each(__fxqueue, "draw")
  end,

  _draw_slot = function(_ENV,slot_idx,on,clr,skip_toy)
    local _x1,_y1= x+2+(slot_idx-1)*w, y+2
    clr = clr or 11
    if(on) rect(_x1,_y1,_x1+11,_y1+11, clr)
    -- draw toy sprite inside slot
    if(not skip_toy) spr(sprs[slot_idx], _x1+2 , _y1+2 , 1,1,false,false)
  end,

})