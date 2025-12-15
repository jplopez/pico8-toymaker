belt = class:extend({
  on=false,
  spd=2, -- belt speed (tiles per second)
  t=0,
  spawn_cells = {}, -- cached spawn cells
  _offset=32, -- sprite offset for belt tiles
  sx=8, sy=8, -- top-left screen position to draw belt
  -- map region for current level (x, y, width, height in tiles)
  map_x=0, map_y=10, map_w=14, map_h=11,
  
  init = function(_ENV) class.init(_ENV) end,
  
  -- Get belt sprite at grid coords (1-indexed)
  -- returns -1 if no belt
  sprite_at = function(_ENV, x, y)
    if(x<1 or x>__w or y<1 or y>__h) return -1
    local mx,my = map_x + x - (sx/8), map_y + y - (sy/8)
    local sprite = mget(mx, my)
    return btwn(sprite,_offset,_offset + 3) and sprite or -1
  end,
  
  -- Get belt direction at grid coords (1-indexed)
  -- belt directions are set in the first 4 flags of the sprite
  -- left = 1, right = (3) 1 + 2, up = (7) 1 + 2 + 4, down = (15) 1 + 2 + 4 + 8
  -- returns -1 if no belt
  dir_at = function(_ENV, x, y)
    local sprite = sprite_at(_ENV, x, y)
    if(sprite<0) return -1
    local dir = fget(sprite)
    return btwn(dir,__lft,__dwn) and dir or -1
  end,

  -- Check if belt exists at grid coordinates
  exists = function(_ENV, gx, gy) return sprite_at(_ENV, gx, gy)~=-1 end,

  -- Set belt tile at grid coords
  set = function(_ENV, x, y, v)
    if(x<1 or x>map_w or y<1 or y>map_h) return
    if(v<-1 or v>4) return
    local sprite = (v >= 0) and (v + _offset) or 0
    mset(map_x + x - 1, map_y + y - 1, sprite)
  end,

  can_move = function(_ENV) return on and t==0 end,
  update = function(_ENV) t = (t==0) and flr(30/spd) or t-1 end,
  draw = function(_ENV) map(map_x, map_y, sx, sy, map_w, map_h) end,
})
