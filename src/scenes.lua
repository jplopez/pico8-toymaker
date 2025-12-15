-- Scene base class
scene = class:extend({
  name = "",
  update = _noop,
  draw = _noop,
  unload = _noop,
})

function switch_scene(new_scene)
  new_scene = new_scene or "intro"
  if(not __scenes[new_scene]) return
  if __cur_scene and __scenes[__cur_scene] then
    __scenes[__cur_scene]:unload()
  end
  __cur_scene = new_scene
  l("switch_scene: "..new_scene)
  __scenes[new_scene]:init()
end

intro_scene = scene:extend({
  name = "intro",
  init = function(_ENV) end,
  update = function(_ENV)
    if(btnp(❎)) pl=player() switch_scene("level") return
    if(btnp(🅾️)) switch_scene("tutorial") return
  end,
  draw = function(_ENV)
    map(16,0,0,0,16,16) -- background
    print("press ❎ to start", 30, 110, 7) 
    print("press 🅾️ for tutorial", 20, 120, 7)
  end,
})