-- Define a no-op function if not already defined
_noop = _noop or function() end

class = setmetatable({
  extend = function(self, tbl)
    tbl = tbl or {} tbl.__index = tbl
    return setmetatable(tbl, {
      __index = self,
      __call = function(_, ...)return tbl:new(...) end
    })
  end,
  new = function(self, tbl) tbl =setmetatable(tbl or {}, self)if tbl.init then tbl:init() end return tbl end,
  init = _noop, --function(self) evt:add(self) end,
  update = _noop,
  draw = _noop,

}, { __index = _ENV })