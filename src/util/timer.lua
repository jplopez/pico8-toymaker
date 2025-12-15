timer = class:extend({
  duration = 0,
  elapsed = 0,
  time_left = 0,
  running = false,
  on_complete = function(_ENV) end,

  init = function(_ENV) time_left = duration end,

  start = function(_ENV) elapsed,time_left,running = 0,duration,true end,

  stop = function(_ENV) running = false end,

  update = function(_ENV)
    if running then
      elapsed+=1
      time_left = duration - elapsed
      if elapsed >= duration then
        running = false
        on_complete(_ENV)
      end
    end
  end,

  -- timer to mm:ss format
  -- left: if true, shows time left, else shows elapsed time
  tostr = function(_ENV,left)
    local _t = left and time_left or elapsed
    _m = flr(_t/60)
    _s = _t%60
    return _m..":"..(_s<10 and "0" or "").._s
  end
})