toy = class:extend({
  s=1,
  x=1,y=1, -- position in grid coords
  w=1,h=1, -- size in grid coords
  gclr=0, -- glow color
  goff=1, -- glow offset

  _prtc_spd = 5, -- particle speed
  init = function(_ENV) class.init(_ENV) end,

  draw=function(_ENV)
    spr_glow(s,x*8,y*8,gclr,goff)
  end,
    
  -- animation when toy is successfully dropped on dropzone
  drop_at_zone = function(_ENV, i)
    local x0,y0= (x*8+4), (y*8)
    local x1,y1= 48, 112 -- start pos on sequence slots
    local offset=(i-1)*16 -- offset per slot
    local _vx,_vy = (x1+offset)-x0, y1-y0
    local _dist = sqrt(_vx*_vx + _vy*_vy)

    -- direction vector with some randomness
    -- same rnd value added to both x and y to keep general direction
    local _dirx, _diry = _vx/_dist * _prtc_spd, _vy/_dist * _prtc_spd
    
    -- tail width. The axis with smaller delta gets half width
    local twx,twy=2,2
    if(abs(_dirx)>abs(_diry)) then twy/=2 else twx/=2 end
    x0 = x0 + rnd(twx*2)-twx
    y0 = y0 + rnd(twy*2)-twy

    add_particles("line", 30,{
      x=x0, y=y0,        -- start position
      dx=_dirx, dy=_diry,-- direction vector
      age = _dist/5,     -- lifetime based on distance
    })
    sfx(6) -- particle moving sound
  end,

  fn_eval_drop = function(_ENV, seq)
    return function(zone) return zone.open and zone.x==x and zone.y==y and s == seq end
  end,

})