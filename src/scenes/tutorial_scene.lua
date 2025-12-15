tutorial_scene = scene:extend({
  name = "tutorial",
  pid = 1,              -- current page id  
  pages = {

    {
      title="controls",
      msg=  
        "◆ use the ^c12 arrow keys ^c7 to move^s38,◆ press ^c11 ❎ ^c7  to show/hide ^s21",
      celx=0, cely=16, sx=32, sy=60, celw=7, celh=5,
      draw = function(p) 
        map(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh)
        local px,py =  p.sx+24, p.sy+16
        spr(38, px, py,1,1,true) -- player side view
        spr(21, px+8, py) -- claw side view
        spr(67, px+16, py) -- toy
      end,
    },
    {
      title="collecting toys",
      msg="◆ toys appear in ^c12 conveyor belts ^c7,    ^s32  ^s33  ^s34  ^s35,◆ use ^s21  to pick them",
      celx=0, cely=16, sx=4, sy=60, celw=7, celh=5,
      draw = function(p) 
        map(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh)
        local px,py =  p.sx+24, p.sy+16
        spr(38, px+8, py,1,1,true) -- player side view
        spr(67, px+16, py) -- toy
        -- spr(21, px+16, py) -- claw side view

        map(p.celx, p.cely, 64+p.sx, p.sy, p.celw, p.celh)
        spr(38, px+72, py,1,1,true) -- player side view
        spr(67, px+80, py) -- toy
        local cspr = (flr(t()*10) % 5 == 0) and 94 or 21
        spr(cspr, px+80, py) -- claw with toy side view
      end,     
    },
    {
      title="dropping toys",
      msg="◆ move to an ^c12 open dropzone ^c7  ^s23  ,◆ press ^c11 ❎ ^c7  to drop the toy,◆ ^c10 avoid closed dropzones ^c7  ^s24",
      celx=0, cely=16, sx=4, sy=60, celw=7, celh=5,
      draw = function(p)  
        
        local cspr = (flr(t()*10) % 5 == 0) and 93 or 20
        map(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh)
        local px,py =  p.sx+24, p.sy+16
        spr(38, px+8, py,1,1) -- player side view
        spr(67, px, py) -- toy
        spr(cspr, px, py) -- claw with toy side view

        map(p.celx, p.cely, 64+p.sx, p.sy, p.celw, p.celh)
        spr(38, px+56, py,1,1) -- player side view
        spr(67, px+48, py) -- toy
      end,
    },
    {
      title="complete sequences",
      msg="◆ collect the toys ^c12 following,  ^c12 the sequence order ^c7,◆ ^c11 successful ^c7 drops will,  give you points and time",

      celx=5, cely=13, sx=32, sy=100, celw=6, celh=2,
      draw = function(p)  
        p:draw_slide(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh,68)     
        rect(p.sx+2, p.sy+2, p.sx+13, p.sy+13, 3)
        local c1 = (flr(t()*10) % 5 == 0) and 3 or 11
        rect(p.sx+18, p.sy+2, p.sx+29, p.sy+13, c1)

        -- p:draw_slide(p.celx, p.cely, p.sx+64, p.sy, p.celw, p.celh,1)
        -- rect(p.sx+66, p.sy+2, p.sx+77, p.sy+13, 3)
        -- local c2 = (flr(t()*10) % 5 == 0) and 8 or 9
        -- rect(p.sx+82, p.sy+2, p.sx+93, p.sy+13, c2)
      end,
      draw_slide = function(p,_cx,_cy,_sx,_sy,_w,_h,t)
        map(0, 16, _sx-4, _sy-40, 7, 5)
        spr(38, _sx+12, 76) -- player side view
        spr(t, _sx+4, 76) -- toy
        map(_cx, _cy, _sx, _sy, _w, _h)
        spr(67, _sx+4, _sy+4) -- toy 1
        spr(68, _sx+20, _sy+4) -- toy 2
        spr(69, _sx+36, _sy+4) -- toy
      end,
    },
    {
      title="complete sequences",
      msg="◆ collect the toys ^c12 following,  ^c12the sequence order ^c7 ,◆ ^c8 wrong ^c7drops rollback,  the sequence 1 slot",

      celx=5, cely=13, sx=32, sy=100, celw=6, celh=2,
      draw = function(p)  
        -- p:draw_slide(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh,68)     
        -- rect(p.sx+2, p.sy+2, p.sx+13, p.sy+13, 3)
        -- local c1 = (flr(t()*10) % 5 == 0) and 3 or 11
        -- rect(p.sx+18, p.sy+2, p.sx+29, p.sy+13, c1)

        p:draw_slide(p.celx, p.cely, p.sx, p.sy, p.celw, p.celh,1)
        rect(p.sx+2, p.sy+2, p.sx+13, p.sy+13, 3)
        local c2 = (flr(t()*10) % 5 == 0) and 8 or 9
        rect(p.sx+18, p.sy+2, p.sx+29, p.sy+13, c2)
      end,
      draw_slide = function(p,_cx,_cy,_sx,_sy,_w,_h,t)
        map(0, 16, _sx-4, _sy-40, 7, 5)
        spr(38, _sx+12, 76) -- player side view
        spr(t, _sx+4, 76) -- toy
        map(_cx, _cy, _sx, _sy, _w, _h)
        spr(67, _sx+4, _sy+4) -- toy 1
        spr(68, _sx+20, _sy+4) -- toy 2
        spr(69, _sx+36, _sy+4) -- toy
      end,
    },
  },

  init = function(_ENV) class.init(_ENV) pid=1 end,

  update = function(_ENV)
    -- left and rifht arrow keys to change page
    if(btnp(⬅️))sfx(14)pid = pid > 1 and pid - 1 or #pages
    if(btnp(➡️))sfx(14)pid = pid < #pages and pid + 1 or 1
    -- X and O return to intro_scene
    if(btnp(❎) or btnp(🅾️))sfx(1) switch_scene("intro")
  end,

  draw = function(_ENV)
    cls()
    local p = pages[pid]
    printoc("toy maker tutorial", 2, 8,11)
    draw_txt(_ENV, p.title, p.msg)
    p:draw()
    print("🅾️ to exit", 0, 118, 5)
    for i=1,#pages do
      circfill(64 + (i - (#pages + 1) / 2) * 8, 120, 2, i == pid and 7 or 5)
    end
  end,

  draw_txt = function(_ENV,title,msg)
    printc(title, 14, 10)
    local lines = split(msg, ",")
    for i=1,#lines do
      richprint(lines[i], 1, 24 + (i - 1) * 8)
      --print(lines[i], 1, 24 + (i - 1) * 6, 7)
    end
  end,
})


