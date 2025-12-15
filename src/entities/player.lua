player = class:extend({
  -- position in grid coords
  gx=1, gy=1,
  lx=1, ly=1, -- last position in grid coords
  ssfx = {20,21,22}, -- step sound effects
  pls = 53,    -- player sprite  
  flipx=false, -- sprite flip if looking right
  
  pl_sprs = { [__dwn] = 53, [__up] = 55, [__lft] = 38, [__rgt] = 38 }, -- claw sprites down, up, left, right
  
  -- direction
  dx=1, -- negative=left, positive=right, zero means no movement
  dy=1, -- negative=up, positive=down, zero means no movement
  score=0,    -- overall toy count
  
  _dir = __dwn, -- current direction vector

  -- claw
  claw_sprs={ 
    { -- no toy
      [__dwn] = 18, [__up] = 19, [__lft] = 20, [__rgt] = 21 }, 
    {-- with toy
      [__dwn] = 75, [__up] = 76, [__lft] = 77, [__rgt] = 78 }, 
    { -- with toy - blinking
      [__dwn] = 91, [__up] = 92, [__lft] = 93, [__rgt] = 94 }  
  },
  claw_spr=18, -- current claw sprite
  claw_out=false,
  claw_timer=30, -- claw max time out

  --toy
  carried_toy=nil,
  prev_toy=nil,

  init = function(_ENV)
    class.init(_ENV)
    score,gx,gy,dx,dy,carried_toy=0,7,7,0,0,nil
  end,

  claw_pos = function(_ENV)
    local cx,cy = gx,gy
    if _dir == __lft or _dir == __rgt then -- side view
      cx += dx~=0 and dx or (flipx and 1 or -1)
    else if _dir == __up then -- looking up
      cy -= 1
    else
      cy += 1
    end end
    return cx, cy
  end,

  set_toy = function(_ENV, t) prev_toy,carried_toy,claw_out = carried_toy,t,true end,

  drop_toy = function(_ENV) 
    prev_toy,carried_toy = carried_toy
    prev_toy.gclr=0
    evt:emit("player_drop_toy", {source=_ENV,toy=prev_toy})
  end,

  toggle_claw = function(_ENV)
    claw_out = not claw_out
    sfx(claw_out and 10 or 11)
    if(claw_out) claw_count = claw_timer
    local cx,cy = claw_pos(_ENV)
  end,

  undo = function(_ENV) gx,gy=lx,ly end,

  update = function(_ENV)
    -- save last position
    lx,ly=gx,gy
    -- process
    inputs(_ENV)
    upd_spr(_ENV)
    upd_claw_and_toy(_ENV)
  end,

  inputs = function(_ENV)
    local _prev_dir = _dir 
    if(btnp(⬅️)) then dx,dy,_dir=-1,0,__lft
    else if(btnp(➡️)) then dx,dy,_dir=1,0,__rgt
    else if(btnp(⬆️)) then dx,dy,_dir=0,-1,__up
    else if(btnp(⬇️)) then dx,dy,_dir=0,1,__dwn
    else dx,dy=0,0
      end end end 
    end
    if(dx~=0 or dy~=0) sfx(rnd(ssfx)) -- footstep sound
    
    -- move player
    
    -- if player changes direction, keep position 
    -- gx+=(carried_toy and _prev_dir ~= _dir ) and 0 or dx
    -- gy+=(carried_toy and _prev_dir ~= _dir )and 0 or dy
    
    -- move in direction
    gx+=dx
    gy+=dy
    -- claw control
    -- puts out claw in the player direction
    if(btnp(❎)) toggle_claw(_ENV)
  end,

  upd_spr = function(_ENV)
    pls, flipx = pl_sprs[_dir or __dwn], _dir == __rgt
   end,

  upd_claw_and_toy = function(_ENV)
    if(claw_out) upd_claw_spr(_ENV)
    if(carried_toy) then
      -- update toy position to follow claw
      local cx,cy = claw_pos(_ENV)
      carried_toy.x = cx
      carried_toy.y = cy
      -- claw retracted, drop toy
      if(not claw_out)drop_toy(_ENV)   
    end
  end,

  -- update claw sprite based on direction 
  upd_claw_spr = function(_ENV)
    local _sprs = claw_sprs[1]
    -- claw sprite
    if(carried_toy) then
      _sprs = (flr(t()*10) % 5 == 0) and claw_sprs[3] or claw_sprs[2] -- claw with toy sprites
    end
    claw_spr=_sprs[_dir or __dwn]
  end,

  draw = function(_ENV)
    -- draw player
    spr(pls, gx*8, gy*8,1,1,flipx,false)
    -- draw claw
    if(claw_out) then
      local cx,cy = claw_pos(_ENV)
      spr(claw_spr, cx*8, cy*8,1,1,false,false)
      -- draw toy if any
      if(carried_toy) then 
        carried_toy.gclr=rnd({7,10,11,12})
        carried_toy:draw()
      end
    end
  end,

  draw_claw = function(_ENV) 
    if(claw_out) local cx,cy = claw_pos(_ENV) spr(claw_spr, cx*8, cy*8,1,1,false,false) 
  end
})