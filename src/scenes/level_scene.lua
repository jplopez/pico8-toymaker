level_scene = scene:extend({
-->8
-- scene settings
  name = "level",

  state = "init",       -- init, seq_complete, level_complete, timeout
  on=false,             -- level on/off
  lvl=1,                -- current level number
  blt=nil,              -- belt instance   
  toys={},              -- list of toys in the level [toy instances]

  _seq = nil,            -- current sequence object
  --UI
  ui_max_bars=60,       -- max time bars in UI
  ui_toy_clr=14,        -- color of toys in this level
  fx_queue = {},        -- a queue of effects to draw in this level
  -- counters
  toy_cnt = 0,          -- count of toys collected in this level
  seq_cnt = 0,          -- count of sequences completed in this level
  
  cfg = nil,            -- level configuration [level instance]

  _evt_added = false,   -- whether event listeners have been added
  _timer = nil,         -- level timer

  _enable_prompt=false, -- whether to show prompt
  _prompt = nil,        -- current prompt fx
  _exiting = false,     -- whether the scene is exiting

  _drop_hint = true,

-->8
-- init  
  init = function(_ENV)
    l("level_scene init")
    class.init(_ENV)
    if not pl then pl = player() end
    pl:init()
    -- init level variables
    state = "init"
    toys = {}
    toy_cnt = 0
    seq_cnt = 0
    _seq = sequence({x=40, y=104})
    
    -- level config
    --cfg = level_factory(lvl)
    cfg = level(level_factory[lvl or 1])
    -- belt template
    local btemp = cfg and cfg.belt_template or lvl
    blt = belt_factory(btemp)
    -- timer to trigger event when level time is up
    _timer = timer:new{duration=cfg.lvl_time,
      on_complete=function(self) 
        on_level_timer_complete(_ENV)
      end
    }
    _sliding, _slide_fn = false, nil
  end,

-->8
-- life cycle

  start=function(_ENV)
    l("starting level "..lvl)
    on,blt.on,toy_cnt,seq_cnt=true,true,0,0
    _seq.sprs=cfg:new_sequence(3)
    _seq.idx=0
    _timer:start()
    enable_prompt(_ENV, false)
  end,

  stop=function(_ENV)
    l("stopping level "..lvl)
    on,blt.on=false,false
    _timer:stop()
  end,

  restart = function(_ENV) init(_ENV)start(_ENV) end,

  load_next_level=function(_ENV)
    blt.on=false
    _timer:stop()
    -- if exiting, wait for particles to clear  
    if _exiting then 
      if(#__particles == 0 and #fx_queue == 0) then
        sfx(8)
        stop(_ENV)
        lvl+=1
        _exiting = false
        -- call init to reload scene
        init(_ENV)
      end
    else  -- if not exiting, begin fade out 
      delay(3)
      local fade_fn = move(0, 0, 128, 128,60,
        function(t,x1,y1,x2,y2) --trail fn
          return anim_types["ease_out"](t,x1,y1,x2,y2)
        end,        
        function(x1,y1) -- draw fn: rect 127 height, left to right
          rectfill(0,0,x1,128,0) 
          draw_dialog("level complete!",127,12,1,
            rnd({8,9,10,11,12}),true,3)
        end
      )
      add(fx_queue, fade_fn)
      _exiting = true
    end
  end,

-->8
-- events

  on_player_drop_toy = function(_ENV, data)
    local t = data.toy
    -- if toy is dropped at belt, 
    -- and cell doesn't have a toy 
    -- add to belt
    if blt:exists(t.x,t.y) then
      if any(toys, is_at(t.x, t.y)) then 
        pl:set_toy(t) -- restore toy to player
        sfx(9)
      else 
        add(toys, t)
        sfx(1)
      end
      return
    end
    -- dropzone -> check if correct
    local drop_evt = "toy_dropped_fail"
    if t.s == _seq:get(_seq.idx+1) then
      local pred = fn_and(
        is(true, "open"),
        is_at(t.x, t.y)
      )
      -- find matching dropzone
      drop_evt = any(cfg.zones, pred) 
      and "toy_dropped_success" or "toy_dropped_fail"
    end
    evt:emit(drop_evt, {level=_ENV, toy=t, slot=_seq.idx+1})
  end,

  -- update score multiplier and updates player score accordingly
  on_toy_dropped_success=function(_ENV, data)
    local t = data.toy
    add_particles("fireworks",20, {x=t.x*8+4, y=t.y*8})
    sfx(5)
    t:drop_at_zone(_seq.idx+1)
    toy_cnt+=1
    pl.score+=cfg.toy_score

  end,

  -- sequence is reset to 1, and no score bonus
  on_toy_dropped_fail=function(_ENV, data)
    sfx(9)
    add_shake(0.3)
  end,

  on_level_timer_complete=function (_ENV)
    if(not on) return
    state = is_level_complete(_ENV) and "level_complete" or "timeout"
    sfx(16)
  end,
  
-->8
-- update

  update = function(_ENV)
    -- always call this
    cfg:update(state)
    update_particles()
    _seq:update()
    state = _seq.state == "complete" and "seq_complete" or state

    each(fx_queue, 
    function(fx) 
      if fx:alive() then fx:update() 
      else del(fx_queue, fx) end 
    end) 

    --if not stated, wait for pressing X to start level
    if(not on) then 
      enable_prompt(_ENV, true, cfg.prompt_msg)
      if(btnp(❎)) start(_ENV)
      return 
    end

    -- check winning conditions
    -- done before checking state to allow for any last updates
    if(is_level_complete(_ENV)) state="level_complete"

    if state == "level_complete" then 
      load_next_level(_ENV) 
    end

    if state == "init" then
      cfg:update_spawn_cd()
      -- timer update
      _timer:update()
      -- level not started or ended
      if(not _timer.running) return

      -- update entities
      blt:update()
      pl:update()
    
      -- check player bounds
      if(pl.gx<1 or pl.gx>__w or pl.gy<1 or pl.gy>__h) or
        (blt:exists(pl.gx, pl.gy)) then
        pl:undo()
      end
      check_picked_toy(_ENV)
      upd_toys(_ENV)

      -- hint during first two toys
      -- if player is carrying the next expected toy
      _drop_hint =  toy_cnt <= 1 
        and pl.carried_toy
        and pl.carried_toy.s == _seq:get(_seq.idx+1) 
    end

    if state == "seq_complete" and #__particles == 0 then 
      l("seq complete")
      pl.score+=cfg.seq_score
      _timer:start() -- restart level timer
      _seq.sprs=cfg:new_sequence(3)
      _seq.idx=0
      _seq.state="init"
      state="init"
    end

    if state == "timeout" then 
      if(btnp(❎)) then restart(_ENV)state = "init" end
    end
  end,

  is_level_complete=function(_ENV)return (toy_cnt>=cfg.win and #__particles == 0) end,

-->8
-- toys
  -- check if player picked a toy with claw
  check_picked_toy=function(_ENV)
    if(pl.carried_toy) return -- already carrying toy
    if(pl.claw_out) then
      local cx, cy = pl:claw_pos()
      local ctoy = nil
      for t in all(toys) do 
        if(cx==t.x and cy==t.y) then
          -- collected toy
          pl:set_toy(t)
          ctoy = t
          break -- exit on first catch
        end
      end
      -- remove collected toy from level
      if(ctoy) then 
        del(toys, ctoy)
        sfx(0)
      end
    end
  end,

  -- update toys: spawn new toys and move existing ones
  upd_toys = function(_ENV)
    -- toys: ui color and move
    ui_toy_clr=14 
    if(toy_cnt>=cfg.win) ui_toy_clr=11
    if(toy_cnt>cfg.win/4) ui_toy_clr=10
    spawn_toy(_ENV)
    move_toys(_ENV)
  end,

  spawn_toy=function(_ENV)
    local scell = rnd(blt.spawn_cells) -- spawn cell
    local new_toy = cfg:spawn_toy(scell.x, scell.y, _seq.sprs)  
    
    -- spawn if not already on belt and not already spawned
    if new_toy then
      -- check if spawned toy matches expected sequence
      -- this is to force spawning expected toy if too many non-expected have spawned
      -- counter and threshold are in level config
      if(new_toy.s == _seq:get(_seq.idx+1)) then
        cfg.spawns_since_expected = 0
      else
        cfg.spawns_since_expected += 1
      end
      if(cfg.spawns_since_expected >= cfg.spawn_expected_threshold) then
        -- force spawn expected toy
        new_toy.s = _seq:get(_seq.idx+1)
        cfg.spawns_since_expected = 0
      end
      add(toys, new_toy)
    end
  end,

  move_toys=function(_ENV)
    if(not blt:can_move()) return
    -- move toys on belt
    local delt = {} -- temporary list of toys to delete

    for i=1,#toys do
      local t = toys[i]
      local b = blt:dir_at(t.x,t.y)
      if(b==__lft) then t.x-=1
      elseif(b==__rgt) then t.x+=1
      elseif(b==__up) then t.y-=1
      elseif(b==__dwn) then t.y+=1 end
      -- remove toy if out of bounds
      if(t.x<1 or t.x>__w or t.y<1 or t.y>__h) then
        add(delt, t)
      end
    end
    for t in all(delt) do
      del(toys, t)
    end
  end,

-->8
-- draw

  draw = function(_ENV)
    
    draw_ui(_ENV)
    blt:draw()
    -- dropzones
    draw_dropzones(_ENV)
    pl:draw()
    
    cfg:draw(state)
    
    -- level not started
    if not on then
      if _prompt then _prompt:draw() end
      return
    end

    -- if by state
    if state == "timeout" then
      if(#__particles == 0) then 
        draw_dialog("time's up! press ❎ to restart",127,18,15,8)
      end

    -- else if state == "level_complete" then
    -- nothing to draw, fade handled in update
    else if state == "init" or state == "seq_complete" then
      _seq:draw()
      for t in all(toys) do t:draw() end
    end end 
     
    -- particles and fx at the end to overlay on top of everything
    draw_particles()
    each(fx_queue, "draw")
  end,

  enable_prompt=function(_ENV, enable, msg, _dy)
    _enable_prompt=enable
    if _enable_prompt and not _prompt then 
      _prompt = move(0,58,127,58,20,                -- start and end pos and speed
      function(t,x1,y1,x2,y2)                       -- easing function for movement
        return anim_types["ease_out"](t,x1,y1,x2,y2)
      end,
      function(dx,dy)                             -- draw function
        draw_dialog(msg, dx, _dy or 12,3,7,true,3) 
      end)   
      -- we want to keep drawing until level is on
      _prompt.keep_alive = true  
      add(fx_queue, _prompt)  
    end 
    if not _enable_prompt then
      del(fx_queue, _prompt) 
    end
  end,

  draw_ui = function(_ENV)
    -- background
    map(0,0,0,0,16,16)
    -- bottom HUD
    _x=9
    _y=98

    printo("level "..lvl, _x, _y, 14,2)
    _x+=4
    printo("toys",_x,_y+8,12,1)
    _x = printo(toy_cnt,_x+2,_y+14,ui_toy_clr,1)
    printo("/"..cfg.win,_x,_y+14,12,1)

    printoc("sequence", _y, 14,2)

    _x=96
    printo("score", _x, _y, 14,2)
    printo(pad(pl.score,4,"0",true), _x+2, _y+8, 12,1)
    
    --printoc("max score: "..pad("0",4,"0",true), 1, 9,2)

    local filled_bars = ui_max_bars - flr((_timer.elapsed/_timer.duration)*ui_max_bars)
    local offset = (filled_bars<ui_max_bars/4) and 2 or 0
    for i=1,ui_max_bars do
      if(i<=filled_bars) draw_time_bar(_ENV,i,offset) else draw_time_bar(_ENV,i,4)
    end

  end,

  draw_time_bar=function(_ENV,n,offset)
    offset=offset or 0
    _x= 2 + n*2
    _y= 127-7

    sspr(offset + 48,8,2,7,_x,_y)
  end,

  -- dropzones
  draw_dropzones=function(_ENV)
    for z in all(cfg.zones) do 
      spr((z.open) and 23 or 24 ,z.x*8,z.y*8)
      -- flickr open dropzone if player carrying toy
      if(z.open and pl.carried_toy) then
        if (t()*10)%10 < 5 then
          spr(7 ,z.x*8,z.y*8)
        end
        if _drop_hint and (t()*10)%6 < 3 then
          printo("◀drop here", (z.x+1)*8+1, z.y*8+2, 11,3)
        end
      end
     end
  end,

})