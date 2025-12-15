level = class:extend({

  belt_template = 1,                      -- belt template for this level
  zones = {},                             -- zones in this level {x,y,open}
  lvl_time = 600,                         -- seconds
  toys_spr={48,49,50,51,52},              -- available toy sprites in this level
  max_toys = 5,                           -- max toys in level at once                
  spawn_cd = 0,                           -- cooldown timer for spawning toys
  spawns_since_expected = 0,              -- count of toys spawned since last expected in the sequence
  spawn_expected_threshold=2,             -- max toys to spawn without expected toy before forcing it
  win = 6,                                -- count of toys needed to win this level
  time_bonus = 50,                        -- time bonus
  enable_time_bonus = false,              -- whether collected toys adds time to the level timer
  prompt_msg = "press ❎ to start level", -- prompt message when near toy
  toy_score = 1,
  seq_score = 5,

  _seq = {},        -- last generated toy sequence
  _toy = nil,       -- last spawned toy

  init = function(_ENV,opts)
    class.init(_ENV,opts)
  end,

  spawn_toy = function(_ENV,gx,gy,_seq,_toys)
    if(spawn_cd > 0) return nil
    if(_toys and #_toys >= max_toys) return nil

    _seq = _seq or toys_spr
    local new_toy = toy({s=rnd(_seq), x=gx, y=gy})
    _toy = toy(new_toy) -- store copy of last spawned toy
    if _toys then 
      add(_toys, new_toy)
    else 
      return new_toy
    end
  end,

  update_spawn_cd = function(_ENV)
    if(spawn_cd > 0) then
      spawn_cd -= 1
    else
      spawn_cd = lvl_time / (max_toys * 2)  -- reset spawn cooldown
    end
  end,

  new_sequence = function(_ENV,n,pool)
    n = n or flr(rnd(2) + 1)
    pool = pool or toys_spr
    local seq = {}
    while(#seq < n) do
      local nt = rnd(pool)
      -- prevents duplicates
      if(not any(seq, 
          function(v) return v==nt end)) do
        add(seq, nt)
      end
    end
    _seq = seq -- store copy of last generated sequence
    return seq
  end,

  get_time_bonus = function(_ENV)
    return enable_time_bonus and time_bonus or 0
  end,
  
  update = function(_ENV,scene) end,         
  draw = function(_ENV,scene) end, 
})