spawner = class:extend({

  spawned = {},
  pity = 0,
  pity_limit = 1,

  spawn = function(_ENV, pool, expected, x,y, ...)
    if not pool or #pool == 0 
      or not expected then return nil end

    local result = rnd(pool)
    if result == expected then
      pity = 0
    else
      pity = pity + 1
      if pity >= pity_limit then
        result = expected
        pity = 0
      end
    end
    add(spawned, result)
    return result
  
  end,

  
})