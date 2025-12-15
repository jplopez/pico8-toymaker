-- level_factory.lua
-- factory for level configurations to create level (level.lua) instances
level_factory = {}

-- level configurations
level_factory[1] = {
    belt_template = 1,
    zones = {
      {x=7, y=8, open=true},
    },
    lvl_time = 800, 
    toys_spr={48,49,50},
    spawn_expected_threshold = 1, 
    enable_time_bonus=true, 
    time_bonus=150,
  }
level_factory[2] = {
    belt_template = 1,
    zones = {
      {x=4, y=8, open=true},
      {x=11, y=8, open=true},
    },
    lvl_time = 800,
    toys_spr={48,49,50,51},
    spawn_expected_threshold = 2,
    win = 9,
    enable_time_bonus=true, 
    time_bonus=150,
  }
level_factory[3] = {
    _seq = {67,68,69},
    belt_template = 1,
    zones = {
      {x=4, y=8, open=true},
      {x=11, y=8, open=false},
    },
    lvl_time = 700,
    toys_spr={67,68,69,16,17,37},
    spawn_expected_threshold = 2,
    win = 9,
    time_bonus = 100,
    enable_time_bonus=true, 
    new_sequence = function(s,n,pool) return {67,68,69} end,    
  }
  level_factory[4] = {
    belt_template = 2,
    zones = {
      {x=4, y=10, open=true},
      {x=11, y=10, open=false},
    },
    lvl_time = 600,
    toys_spr={67,68,69,16,17,37},
    spawn_expected_threshold = 2,
    win = 9,
    time_bonus = 100,
    enable_time_bonus=true, 
    new_sequence = function(s,n,pool) return {67,68,69} end,    
    _zone_cnt = 0,
    _zone_frames = 600,
    update = function(s,scene)
      s._zone_cnt = (s._zone_cnt + 1) % s._zone_frames
      if s._zone_cnt == s._zone_frames / 2 or s._zone_cnt == 0 then
        for v in all(s.zones) do 
          v.open = not v.open 
          sfx(v.open and 16 or 17)
          delay(2)
        end
      end
    end,
  }
    level_factory[5] = {
    belt_template = 2,
    zones = {
      {x=4, y=10, open=true},
      {x=11, y=10, open=false},
    },
    lvl_time = 600,
    toys_spr={67,68,69,70,71,72},
    spawn_expected_threshold = 2,
    win = 9,
    time_bonus = 100,
    enable_time_bonus=true, 
    __seqs = { {67,68,69}, {70,71,72}, },
    new_sequence = function(s,n,pool) return rnd(s.__seqs) end,
    _zone_cnt = 0,
    _zone_frames = 400,
    update = function(s,scene)
      s._zone_cnt = (s._zone_cnt + 1) % s._zone_frames
      if s._zone_cnt == s._zone_frames / 2 or s._zone_cnt == 0 then
        for v in all(s.zones) do 
          v.open = not v.open 
          sfx(v.open and 16 or 17)
          delay(2)
        end
      end
    end,
  }