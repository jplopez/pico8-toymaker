-- Global particle pool
__particles = {}

-->8
-- classes
prtc = class:extend({
  x=0, y=0,
  dx=0, dy=0,
  age=15,      -- lifetime in frames
  clr=7,       -- color
  rad=1,       -- radius
  grv=0,      -- gravity
  alive=true, 

  init = function(_ENV)
    class.init(_ENV)
    age=15
    alive=true
  end,

  update = function(_ENV)
    if (not alive) return
    pre_update(_ENV)
    x += dx
    y += dy
    dy += grv
    age -= 1
    alive = age > 0
    post_update(_ENV)
  end,

  pre_update = function(_ENV) end,
  post_update = function(_ENV) end,

  draw = function(_ENV)if(alive)circfill(x,y,rad,clr)end,
})

fwk_prtc = prtc:extend({
  c1=0, c2=0, c3=0,
  clrs = {12,13,1},

  init = function(_ENV)
    prtc.init(_ENV)
    age=15
    alive=true
    dx,dy,rad,grv,clr=rnd(2)-1,rnd(2)-1,0,0.02,10
    c1,c2,c3 = flr(age*0.75),flr(age*0.5),flr(age*0.25)
  end,

  post_update = function(_ENV) 
     clr=age<c3 and clrs[3] or age<c2 and clrs[2] or age<c1 and clrs[1] or clr
  end,
})

-->8
-- prefabs

__prtc_types = {
  fireworks = fwk_prtc,
  line = function(tbl)
    local params = {
      dx =tbl.dx + (rnd(2)-1),
      dy =tbl.dy + (rnd(2)-1),
      age = tbl.age or 30,
      clr = tbl.clr or rnd({7, 6, 5}),
      rad = tbl.rad or rnd(1),
    }
    local twx,twy=4,4
    if(abs(tbl.dx)>abs(tbl.dy)) then twy/=2 else twx/=2 end
    params.x = tbl.x + rnd(twx*2)-twx
    params.y = tbl.y + rnd(twy*2)-twy
    --l(serialize(params))
    return prtc:new(params)
  end,
}

-->8 
-- controls

function add_particles(type, n, params)
  if(n<=0 or not type)return
  local p_class = __prtc_types[type]
  if(not p_class)return
  for i=1,n do 
    local tbl = {}
    if params then
      for k,v in pairs(params) do tbl[k] = v end
    end
    add(__particles, p_class(tbl)) 
  end
end

-- Update all particles
function update_particles()
  for p in all(__particles) do
    p:update()
    if(not p.alive)del(__particles, p)
  end
end

-- Draw all particles
function draw_particles() for p in all(__particles) do p:draw() end end