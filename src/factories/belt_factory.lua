-- belt_factory.lua 
-- factory to create belt (belt.lua) instances based on predefined templates
-- See: #belt-factory-srcfactoriesbelt_factorylua
belt_factory = {

-- --corners 
--   topleft_cw = {x=36,y=13,w=2,h=2}, 
--   topright_cw = {x=37,y=13,w=2,h=2},
--   bottomright_cw = {x=37,y=14,w=2,h=2},
--   bottomleft_cw = {x=36,y=14,w=2,h=2},
--   bottomleft_ccw = {x=33,y=14,w=2,h=2},
--   bottomright_ccw = {x=34,y=14,w=2,h=2},
--   topright_ccw = {x=34,y=13,w=2,h=2},
--   topleft_ccw = {x=33,y=13,w=2,h=2},
  
--  -- u_turns 
--   up2down_cw = {x=40,y=13,w=2,h=2},
--   down2up_cw = {x=40,y=14,w=2,h=2},
--   up2down_ccw = {x=43,y=13,w=2,h=2},
--   down2up_ccw = {x=43,y=14,w=2,h=2},
--   left2right_cw = {x=33,y=17,w=2,h=2},
--   right2left_cw = {x=34,y=17,w=2,h=2},
--   left2right_ccw = {x=38,y=13,w=2,h=2},
--   right2left_ccw = {x=37,y=13,w=2,h=2},
  
--   -- straights 
--   -- l = length
--   up = function(l) 
--     l = l or 11
--     return {x=33,y=0,w=1,h=l} 
--   end,
--   down = function(l) 
--     l = l or 11
--     return {x=34,y=0,w=1,h=l} 
--   end,
--   left = function(l) 
--     l = l or 14
--     return {x=33,y=11,w=l,h=1} 
--   end,
--   right = function(l) 
--     l = l or 14
--     return {x=33,y=12,w=l,h=1} 
--   end,
}
--  belt templates for levels
belt_factory[1] = {map_x=35,map_y=0,sx=16,sy=8,map_w=12,map_h=11,spawn_cells={{x=5,y=1}}}
belt_factory[2] = {map_x=48,map_y=0,sx=8,sy=8,map_w=14,map_h=4,spd=3,spawn_cells={{x=1,y=4},{x=9,y=1}}}

setmetatable(belt_factory,{
  __call=function(s,n,_l)
    local tmp = (_l and _l > 0) and s[n](_l) or s[n]
    local defaults = {map_x=35,map_y=0,sx=16,sy=8,map_w=12,map_h=11,spd=2,spawn_cells={}}
    for k,v in pairs(defaults)do 
      tmp[k]=tmp[k]or v 
    end
    return belt(tmp)
  end
})