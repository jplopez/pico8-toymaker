# Toymaker - Developer Onboarding Guide

## Project Overview
Toymaker is a PICO-8 puzzle game where players operate a claw to collect toys from a conveyor belt in specific sequences. This document provides a comprehensive guide to the codebase structure, architecture, and key systems.

---

## Directory Structure

### Root Directory
```
toymaker.p8        # Main cartridge file
log.p8l           # Log output file
README.md         # This file
src/              # Source code directory
test/             # Test files
```

### `/src` - Source Code
Main source code organized by functionality:

- **`entities/`** - Game entities (player, toys, conveyor belt)
- **`factories/`** - Factory patterns for creating level and belt configurations
- **`scenes/`** - Game scenes and state management
- **`util/`** - Utility functions and common systems
- **`scenes.lua`** - Scene manager and base scene class

### `/src/entities` - Game Entities
Core game objects that represent interactive elements:

- **`belt.lua`** - Conveyor belt system that reads layout from PICO-8 map
- **`player.lua`** - Player character with claw mechanics
- **`toy.lua`** - Collectible toy objects with visual effects

### `/src/factories` - Factory Pattern
Factories provide templates and configuration for creating game objects:

- **`belt_factory.lua`** - Templates for belt layouts (corners, straights, u-turns, levels)
- **`level_factory.lua`** - Level configuration including spawn logic, scoring, and difficulty

### `/src/scenes` - Scene Management
Game states and level logic:

- **`level_scene.lua`** - Main gameplay scene with level logic, toy collection, and win conditions

### `/src/util` - Utility Libraries
Reusable helper functions and systems:

- **`evt.lua`** - Event bus system for decoupled communication
- **`lang.lua`** - String utilities, printing helpers, logging, and serialization
- **`linq.lua`** - LINQ-style functional programming for tables
- **`math.lua`** - Math helpers including interpolation and distance functions
- **`mouse.lua`** - Mouse input handling
- **`oop.lua`** - Object-oriented programming system using `_ENV` pattern
- **`particles.lua`** - Particle emission system with multiple animation styles
- **`sfx.lua`** - Sound effects utilities
- **`sort.lua`** - Sorting utilities with custom comparison functions
- **`timer.lua`** - Timer class for countdown and time tracking

---

## OOP Implementation

**File:** `src/util/oop.lua`

The codebase uses a custom OOP system based on metatables and the `_ENV` pattern. This system provides inheritance, instance creation, and integrated event handling while minimizing token usage in PICO-8's constrained environment.

### Purpose
- Create class hierarchies with inheritance
- Enable instance-based programming without verbose `self.` syntax
- Integrate event bus communication directly into objects
- Provide lifecycle methods (`init`, `update`, `draw`)

### Core Concepts

#### The `class` Object
The base `class` provides the foundation for all game objects:

```lua
class = setmetatable({
  extend = function(self, tbl) ... end,
  new = function(self, tbl) ... end,
  init = _noop,
  update = _noop,
  draw = _noop,
  event = function(self, ...) ... end,
  emit = function(self, ev, d) ... end,
}, { __index = _ENV })
```

#### Creating a Class
Use `class:extend()` to create a new class with default values and methods:

```lua
player = class:extend({
  x = 0,
  y = 0,
  speed = 2,
  
  init = function(_ENV)
    class.init(_ENV)
    -- Custom initialization
    event(_ENV, "player_move")  -- Register for events
  end,
  
  update = function(_ENV)
    if btn(0) then x -= speed end
    if btn(1) then x += speed end
  end,
  
  draw = function(_ENV)
    spr(1, x, y)
  end,
  
  on_player_move = function(_ENV, data)
    -- Handle player_move event
  end
})
```

#### Creating Instances
Classes are callable functions. Invoke them with optional initial values:

```lua
-- With initial values
p = player({ x = 64, y = 64 })

-- Without initial values (uses class defaults)
p = player()

-- Set properties after creation
p.speed = 3
```

#### The `_ENV` Pattern
Methods use `_ENV` as their first parameter instead of `self`. This pattern:
- Allows direct access to instance fields without prefixes
- Reduces token count significantly
- Makes code more readable in PICO-8's limited space

```lua
-- With _ENV (token-efficient)
update = function(_ENV)
  x += dx
  y += dy
  if x > 128 then x = 0 end
end

-- Traditional self (more tokens)
update = function(self)
  self.x = self.x + self.dx
  self.y = self.y + self.dy
  if self.x > 128 then self.x = 0 end
end
```

#### Inheritance
Classes inherit from their parent via metatables:

```lua
enemy = class:extend({
  hp = 10,
  damage = 1
})

boss = enemy:extend({
  hp = 50,
  damage = 5,
  
  update = function(_ENV)
    enemy.update(_ENV)  -- Call parent method
    -- Boss-specific logic
  end
})
```

### Event Integration

Objects have built-in methods for event communication:

#### Registering Event Handlers
```lua
event(obj, "event_name1", "event_name2", ...)
```
Automatically connects methods named `on_<event_name>` to the event bus.

```lua
init = function(_ENV)
  event(_ENV, "player_hit", "level_complete")
  -- Now on_player_hit() and on_level_complete() will be called
end

on_player_hit = function(_ENV, data)
  hp -= data.damage
end

on_level_complete = function(_ENV, data)
  score += data.bonus
end
```

#### Emitting Events
```lua
emit(obj, "event_name", { key = value })
```
Broadcasts an event through the event bus with the object as the source.

```lua
update = function(_ENV)
  if hp <= 0 then
    emit(_ENV, "player_died", { score = score })
  end
end
```

### API Reference

#### Methods

**`class:extend(tbl)`**
- Creates a new class inheriting from the calling class
- **Parameters:** `tbl` - table with fields and methods for the new class
- **Returns:** New class object (callable for instance creation)

**`class:new(tbl)`**
- Creates a new instance of the class
- **Parameters:** `tbl` - table with initial field values
- **Returns:** New instance with `init()` called

**`class.event(self, ...)`**
- Registers event handlers for the instance
- **Parameters:** Variable number of event name strings
- **Effect:** Connects `on_<event_name>` methods to event bus

**`class.emit(self, ev, d)`**
- Emits an event through the event bus
- **Parameters:** 
  - `ev` - event name string
  - `d` - data table to pass to handlers
- **Returns:** Data table (allows chaining)

#### Lifecycle Methods

**`init(_ENV)`**
- Called when instance is created
- Override to perform initialization logic

**`update(_ENV)`**
- Called each frame during game update
- Override to implement object behavior

**`draw(_ENV)`**
- Called each frame during rendering
- Override to implement visual representation

### Usage Examples

**Simple Game Object:**
```lua
coin = class:extend({
  x = 0, y = 0,
  collected = false,
  
  init = function(_ENV)
    class.init(_ENV)
    event(_ENV, "player_collision")
  end,
  
  update = function(_ENV)
    y += sin(t()) * 0.5  -- Bobbing animation
  end,
  
  draw = function(_ENV)
    if not collected then
      spr(10, x, y)
    end
  end,
  
  on_player_collision = function(_ENV, data)
    if not collected and data.x == x and data.y == y then
      collected = true
      emit(_ENV, "coin_collected", { value = 10 })
    end
  end
})

-- Create instances
c1 = coin({ x = 50, y = 30 })
c2 = coin({ x = 80, y = 40 })
```

**Complex Object with State:**
```lua
door = class:extend({
  x = 0, y = 0,
  locked = true,
  opening = false,
  frame = 0,
  
  init = function(_ENV)
    class.init(_ENV)
    event(_ENV, "key_collected")
  end,
  
  update = function(_ENV)
    if opening then
      frame += 1
      if frame >= 10 then
        emit(_ENV, "door_opened", { x = x, y = y })
        opening = false
      end
    end
  end,
  
  draw = function(_ENV)
    local spr_id = locked and 20 or (opening and 21 or 22)
    spr(spr_id, x, y)
  end,
  
  on_key_collected = function(_ENV, data)
    if locked then
      locked = false
      opening = true
    end
  end
})
```

---

## Utility Libraries

### Event Bus (`src/util/evt.lua`)

**Purpose:** Decoupled communication system allowing objects to emit and listen for events without direct references. Essential for maintaining clean architecture in game systems.

**Use Cases:**
- Player actions triggering UI updates
- Level events affecting multiple systems
- Achievement/scoring systems
- State transitions

#### Basic Usage

**Adding Event Listeners:**
```lua
evt:add("event_name", function(data)
  -- Handle event
  ldbg("Event received: " .. data.message)
end)
```

**Emitting Events:**
```lua
-- Method 1: Using emit
evt:emit("event_name", { message = "Hello!" })

-- Method 2: Shorthand (evt is callable)
evt("event_name", { message = "Hello!" })
```

**Removing Listeners:**
```lua
-- Remove specific handler
local handler = function(d) print(d.msg) end
evt:add("test", handler)
evt:del("test", handler)

-- Remove all handlers for an event
evt:del("test")

-- Clear all events
evt:clr()
```

#### Advanced Usage

**Checking for Listeners:**
```lua
if evt:has("level_complete") then
  -- Someone is listening for level_complete
  evt("level_complete", { score = 100 })
end
```

**Event with Multiple Handlers:**
```lua
-- Multiple systems can listen to the same event
evt:add("coin_collected", function(d)
  score += d.value
end)

evt:add("coin_collected", function(d)
  play_sound(sfx_coin)
end)

evt:add("coin_collected", function(d)
  particle_burst(d.x, d.y)
end)

-- All three handlers will be called
evt("coin_collected", { value = 10, x = 50, y = 30 })
```

**Common Events in Toymaker:**
- `player_get_toy` - Player picks up toy with claw
- `player_drop_toy` - Player drops toy
- `player_claw` - Claw extended/retracted
- `level_complete` - Level win condition met
- `particles_cleared` - All particles finished animating

#### API Reference

**Fields:**
- `debug` - Boolean, enables debug logging (default: false)

**Methods:**

**`evt:add(ev, fn)`**
- Add event listener
- **Parameters:**
  - `ev` - Event name (string)
  - `fn` - Handler function receiving data table
- **Returns:** None

**`evt:del(ev, fn)`**
- Remove event listener(s)
- **Parameters:**
  - `ev` - Event name (string)
  - `fn` - Handler function to remove (optional; if nil, removes all handlers for event)
- **Returns:** None

**`evt:emit(ev, d)`**
- Emit event to all registered handlers
- **Parameters:**
  - `ev` - Event name (string)
  - `d` - Data table to pass to handlers
- **Returns:** Data table (allows inspection of modified data)

**`evt:clr(ev)`**
- Clear event handlers
- **Parameters:**
  - `ev` - Event name (optional; if nil, clears all events)
- **Returns:** None

**`evt:has(ev)`**
- Check if event has registered handlers
- **Parameters:**
  - `ev` - Event name (string)
- **Returns:** Boolean (true if handlers exist)

**`evt(ev, d)` (Callable)**
- Shorthand for `evt:emit(ev, d)`
- **Parameters:** Same as `emit`
- **Returns:** Data table

---

### Timer (`src/util/timer.lua`)

**Purpose:** Countdown and elapsed time tracking with frame-accurate timing. Useful for level timers, cooldowns, and timed events.

**Use Cases:**
- Level countdown timers
- Cooldown periods for abilities
- Delayed event triggers
- Time-based scoring bonuses

#### Basic Usage

**Creating a Timer:**
```lua
level_timer = timer({
  duration = 600,  -- 10 seconds at 60fps
  on_complete = function(_ENV)
    emit(_ENV, "time_up")
  end
})

level_timer:start()
```

**Using the Timer:**
```lua
function _update()
  level_timer:update()
  
  -- Check time remaining
  if level_timer.time_left < 180 then  -- Less than 3 seconds
    -- Show warning
  end
end

function _draw()
  -- Display formatted time
  print(level_timer:tostr(true), 60, 10, 7)
end
```

#### Advanced Usage

**Countdown Timer:**
```lua
countdown = timer({ duration = 300 })
countdown:start()

-- In update loop
countdown:update()
if countdown.time_left == 0 then
  -- Timer expired
end
```

**Elapsed Time Tracker:**
```lua
stopwatch = timer({ duration = -1 })  -- Infinite duration
stopwatch:start()

-- Display elapsed time
print(stopwatch:tostr(false), 10, 10, 7)  -- MM:SS elapsed
```

**Multiple Timers:**
```lua
timers = {
  level = timer({ duration = 600 }),
  powerup = timer({ duration = 180 }),
  combo = timer({ duration = 120 })
}

-- Update all
for t in all(timers) do t:update() end
```

#### API Reference

**Fields:**
- `duration` - Total duration in frames (-1 for infinite)
- `elapsed` - Frames elapsed since start
- `time_left` - Frames remaining (duration - elapsed)
- `running` - Boolean, true if timer is active
- `on_complete` - Callback function executed when timer completes

**Methods:**

**`timer:start()`**
- Start or restart the timer
- Resets `elapsed` to 0 and sets `running` to true
- **Parameters:** None
- **Returns:** None

**`timer:stop()`**
- Stop the timer
- Sets `running` to false without resetting elapsed time
- **Parameters:** None
- **Returns:** None

**`timer:update()`**
- Update timer state (call once per frame)
- Increments `elapsed` if running
- Calls `on_complete` when duration reached
- **Parameters:** None
- **Returns:** None

**`timer:tostr(left)`**
- Format timer as MM:SS string
- **Parameters:**
  - `left` - Boolean, if true shows time remaining, if false shows elapsed
- **Returns:** String in format "MM:SS"

---

### Particles (`src/util/particles.lua`)

**Purpose:** Flexible particle emission system supporting multiple animation styles for visual effects like trails, explosions, and motion indicators.

**Use Cases:**
- Toy collection effects
- Button press feedback
- Motion trails for moving objects
- Explosions and impacts
- Score popups with particles

#### Basic Usage

**Line Particles (Comet Trail):**
```lua
-- Emit particles from point A to point B
emit_particles("line", {
  64, 64,        -- Start position (x1, y1)
  100, 100,      -- End position (x2, y2)
  15,            -- Number of particles
  4,             -- Initial speed
  0.5,           -- Final speed (slowdown)
  {8, 9, 10},    -- Colors (red, orange, yellow)
  3              -- Trail width
})
```

**Fireworks Particles (Explosion):**
```lua
-- Create explosion effect at position
emit_particles("fireworks", {
  64, 64,        -- Center position (x, y)
  0, -1,         -- Initial direction (dx, dy) - upward
  30,            -- Number of particles
  10,            -- Color
  0.5,           -- Particle radius
  0.03,          -- Gravity
  20,            -- Lifetime (frames)
  {9, 8, 2}      -- Color fade steps
})
```

**System Integration:**
```lua
function _update()
  update_particles()  -- Update all active particles
end

function _draw()
  cls()
  -- Draw game objects
  draw_particles()  -- Draw all particles on top
end
```

#### Advanced Usage

**Custom Particle Styles:**
```lua
-- Define a new particle style
__particle_styles["spiral"] = function(params)
  local x, y = params[1], params[2]
  local n = params[3] or 20
  local colors = params[4] or {7, 6, 5}
  
  for i = 1, n do
    local angle = (i / n) * 3.14159 * 2
    local p = spiral_particle({
      x = x, y = y,
      angle = angle,
      speed = 2,
      clr = colors[flr(rnd(#colors)) + 1]
    })
    add(__particles, p)
  end
end

-- Use custom style
emit_particles("spiral", {64, 64, 25, {12, 13, 14}})
```

**Particle Effect on Game Event:**
```lua
player = class:extend({
  -- ...
  
  on_coin_collected = function(_ENV, data)
    -- Emit particles at coin location
    emit_particles("fireworks", {
      data.x * 8 + 4, data.y * 8 + 4,
      0, -1, 20, 10, 0, 0.02, 15, {9, 10, 7}
    })
    
    -- Also emit trail to score counter
    emit_particles("line", {
      data.x * 8 + 4, data.y * 8 + 4,
      120, 10,
      10, 3, 0.5, {10, 9, 8}, 2
    })
  end
})
```

#### API Reference

**Particle Classes:**

**`travel_particle`** - Moves from start to end position with speed control

Fields:
- `x`, `y` - Current position
- `x1`, `y1` - Start position
- `x2`, `y2` - End position
- `dx`, `dy` - Velocity
- `dist` - Total distance to travel
- `traveled` - Distance traveled so far
- `spd_start`, `spd_end` - Speed at start and end
- `spd` - Current speed
- `life` - Maximum lifetime (frames)
- `age` - Current age (frames)
- `rad` - Particle radius
- `clr` - Particle color

Methods:
- `update()` - Update position and state
- `move(dx_new, dy_new, distance)` - Move particle by delta
- `clear()` - Remove if expired or reached destination
- `draw()` - Render particle

**`firework_particle`** - Particle with gravity and color fade

Fields:
- `x`, `y` - Current position
- `dx`, `dy` - Velocity
- `grv` - Gravity acceleration
- `rad` - Particle radius
- `clr` - Current color
- `life` - Maximum lifetime (frames)
- `age` - Current age (frames)
- `color_steps` - Array of colors for fading

Methods:
- `update()` - Update physics and color
- `draw()` - Render particle

**Global Functions:**

**`emit_particles(style, params)`**
- Emit particles using specified animation style
- **Parameters:**
  - `style` - Style name ("line", "fireworks", etc.)
  - `params` - Table/array of parameters (varies by style)
- **Returns:** None

**`update_particles()`**
- Update all active particles (call in `_update()`)
- **Parameters:** None
- **Returns:** None

**`draw_particles()`**
- Draw all active particles (call in `_draw()`)
- **Parameters:** None
- **Returns:** None

**Particle Styles:**

**"line"** - Parameters: `{x1, y1, x2, y2, n, spd_start, spd_end, colors, width}`
- Creates particles that travel from (x1,y1) to (x2,y2)
- Particles move fast for 80% of distance, then slow down

**"fireworks"** - Parameters: `{x, y, dx, dy, n, color, rad, grv, lifetime, color_steps}`
- Creates explosive burst of particles
- Affected by gravity
- Colors fade over lifetime

---

### Lang Utilities (`src/util/lang.lua`)

**Purpose:** Collection of string manipulation, printing, logging, and utility functions for development and gameplay features.

#### Logging System

**Purpose:** Debug output with levels and timestamps for development and troubleshooting.

**Basic Logging:**
```lua
-- Simple log
log("Game started")

-- Debug log (can be toggled off)
ldbg("Player position: " .. player.x .. "," .. player.y)

-- Warning log
lwarn("Low health: " .. hp)

-- Error log
lerr("Failed to load level: " .. level_num)
```

**Log Configuration:**
```lua
_log_fn = "log"          -- Output filename
_log_dbg = true          -- Enable/disable debug logs
_log_warn = true         -- Enable/disable warnings
_log_err = true          -- Enable/disable errors
```

**Structured Logging:**
```lua
-- Log with timestamp and level
l("Level complete", false, "INFO")
-- Output: "12.5      [INFO]   Level complete"

-- Serialize complex objects
local state = { level = 1, score = 100, hp = 10 }
log(serialize(state))
```

#### API Reference

**Logging Functions:**

**`log(txt, overwrite)`**
- Write text to log file
- **Parameters:**
  - `txt` - Text or table to log (tables are serialized)
  - `overwrite` - Boolean, if true overwrites log file
- **Returns:** None

**`l(txt, o, level)`**
- Log with timestamp and level prefix
- **Parameters:**
  - `txt` - Text to log
  - `o` - Boolean, overwrite flag
  - `level` - Level string (default: "INFO")
- **Returns:** None

**`ldbg(txt, o)`**
- Debug log (respects `_log_dbg` flag)
- **Parameters:**
  - `txt` - Debug message
  - `o` - Boolean, overwrite flag
- **Returns:** None

**`lwarn(txt, o)`**
- Warning log (respects `_log_warn` flag)
- **Parameters:**
  - `txt` - Warning message
  - `o` - Boolean, overwrite flag
- **Returns:** None

**`lerr(txt, o)`**
- Error log (respects `_log_err` flag)
- **Parameters:**
  - `txt` - Error message
  - `o` - Boolean, overwrite flag
- **Returns:** None

**Utility Functions:**

**`serialize(tbl, level)`**
- Convert table to formatted string representation
- **Parameters:**
  - `tbl` - Table to serialize
  - `level` - Indentation level (internal use)
- **Returns:** String representation

**`table_concat(array, separator)`**
- Concatenate array elements into string
- **Parameters:**
  - `array` - Array table
  - `separator` - Separator string (default: ",")
- **Returns:** Concatenated string

**`btwn(v, min, max)`**
- Check if value is between min and max (inclusive)
- **Parameters:**
  - `v` - Value to check
  - `min`, `max` - Range bounds
- **Returns:** Boolean

**`rep(str, n)`**
- Repeat string n times
- **Parameters:**
  - `str` - String to repeat
  - `n` - Number of repetitions
- **Returns:** Repeated string

**`replace(s, o, n)`**
- Replace substring in string
- **Parameters:**
  - `s` - Source string
  - `o` - Old substring to find
  - `n` - New substring to replace with
- **Returns:** Modified string

**`pad(s, l, c, left)`**
- Pad string to specified length
- **Parameters:**
  - `s` - String to pad
  - `l` - Target length
  - `c` - Padding character (default: space)
  - `left` - Boolean, pad on left side if true
- **Returns:** Padded string

**`trim(s)`**
- Remove leading and trailing whitespace
- **Parameters:**
  - `s` - String to trim
- **Returns:** Trimmed string

---

### LINQ Utilities (`src/util/linq.lua`)

**Purpose:** Functional programming utilities for working with tables, inspired by .NET LINQ. Provides common operations like filtering, searching, and transformation.

**Use Cases:**
- Filtering collections by criteria
- Finding specific objects in lists
- Transforming data collections
- Checking conditions across collections

#### Basic Usage

**Checking for Elements:**
```lua
local numbers = {1, 2, 3, 4, 5}

-- Check if any element matches
if any(numbers, function(n) return n > 3 end) then
  print("Has numbers > 3")
end

-- Check if any elements exist
if any(numbers) then
  print("List is not empty")
end
```

**Finding Elements:**
```lua
local enemies = {
  {x=10, y=20, hp=5},
  {x=30, y=40, hp=10},
  {x=50, y=60, hp=0}
}

-- Find first enemy at low health
local weak = first(enemies, function(e) return e.hp <= 5 end)

-- Get first element
local first_enemy = first(enemies)
```

**Iterating:**
```lua
-- Execute function for each element
each(coins, function(c)
  c.y += sin(t())  -- Animate all coins
end)

-- Call method on each object
each(enemies, "update")  -- Calls update() on each enemy
```

**Joining to String:**
```lua
local scores = {100, 250, 500}

-- Join with default separator
local text = join(scores)  -- "100,250,500"

-- Join with custom separator
local text = join(scores, nil, " | ")  -- "100 | 250 | 500"

-- Join with condition and transformation
local high_scores = join(scores,
  function(s) return s >= 200 end,  -- Only scores >= 200
  ", ",
  function(s) return "🏆" .. s end  -- Add trophy
)  -- "🏆250, 🏆500"
```

#### Advanced Usage

**Predicate Composition:**
```lua
-- Create reusable predicates
local is_near_player = fn_match_xy(player.x, player.y)
local is_alive = fn_prop_eq("hp", function(hp) return hp > 0 end)
local is_targetable = fn_and(is_near_player, is_alive)

-- Find targetable enemies
local target = first(enemies, is_targetable)
```

**Complex Filtering:**
```lua
local items = {
  {type="coin", x=10, y=20},
  {type="key", x=30, y=40},
  {type="coin", x=50, y=60}
}

-- Find all coins near player
local nearby_coins = {}
each(items, function(item)
  if item.type == "coin" and 
     abs(item.x - player.x) < 16 then
    add(nearby_coins, item)
  end
end)
```

#### API Reference

**Query Functions:**

**`any(t, p)`**
- Check if any element matches predicate
- **Parameters:**
  - `t` - Table to check
  - `p` - Predicate function (optional; if nil, checks if table is non-empty)
- **Returns:** Boolean

**`first(t, p)`**
- Get first element matching predicate
- **Parameters:**
  - `t` - Table to search
  - `p` - Predicate function (optional; if nil, returns first element)
- **Returns:** First matching element or nil

**`each(t, f)`**
- Execute function for each element
- **Parameters:**
  - `t` - Table to iterate
  - `f` - Function to call or method name string
- **Returns:** None

**`join(t, c, s, p)`**
- Join table elements into string
- **Parameters:**
  - `t` - Table to join
  - `c` - Condition function to filter elements (optional)
  - `s` - Separator string (default: ",")
  - `p` - Projection function to transform elements (optional)
- **Returns:** String

**Predicate Builders:**

**`fn_match_xy(fx, fy)`**
- Create predicate matching x,y coordinates
- **Parameters:**
  - `fx`, `fy` - Coordinates to match
- **Returns:** Predicate function

**`fn_prop_eq(prop, val)`**
- Create predicate matching property value
- **Parameters:**
  - `prop` - Property name
  - `val` - Value to match
- **Returns:** Predicate function

**`fn_and(p1, p2)`**
- Compose two predicates with AND logic
- **Parameters:**
  - `p1`, `p2` - Predicate functions
- **Returns:** Combined predicate function

---

## Factories

### Belt Factory (`src/factories/belt_factory.lua`)

**Purpose:** Creates belt (conveyor) instances based on predefined templates stored in the sprite map. Provides reusable belt patterns for corners, straights, u-turns, and complete level layouts.

**Use Cases:**
- Building level layouts from modular belt pieces
- Creating custom conveyor paths by combining templates
- Rapid level prototyping without manual map editing
- Consistent belt behavior across levels

#### Understanding Belt Templates

Belts are stored in the PICO-8 sprite map starting at position (16, 0). Each template defines:
- **Map position** (x, y) - Where in the sprite map the belt pattern is stored
- **Dimensions** (w, h) - Width and height in tiles
- **Screen position** (sx, sy) - Where to draw on screen (default: 8, 8)
- **Speed** (spd) - Belt movement speed in tiles per second (default: 2)

Belt tiles use sprite flags to indicate direction:
- Flag 1 (left): Belt moves left
- Flag 3 (right): Belt moves right
- Flag 7 (up): Belt moves up
- Flag 15 (down): Belt moves down

#### Basic Usage

**Prebuilt Templates:**
```lua
-- Corners (clockwise)
belt = belt_factory("topleft_cw")
belt = belt_factory("topright_cw")
belt = belt_factory("bottomright_cw")
belt = belt_factory("bottomleft_cw")

-- Corners (counter-clockwise)
belt = belt_factory("topleft_ccw")
belt = belt_factory("topright_ccw")
belt = belt_factory("bottomright_ccw")
belt = belt_factory("bottomleft_ccw")

-- U-turns (clockwise)
belt = belt_factory("up2down_cw")
belt = belt_factory("down2up_cw")
belt = belt_factory("left2right_cw")
belt = belt_factory("right2left_cw")

-- U-turns (counter-clockwise)
belt = belt_factory("up2down_ccw")
belt = belt_factory("down2up_ccw")
belt = belt_factory("left2right_ccw")
belt = belt_factory("right2left_ccw")
```

**Straight Lines with Custom Length:**
```lua
-- Vertical straights
belt = belt_factory("up", 5)    -- 5 tiles tall, moving up
belt = belt_factory("down", 8)  -- 8 tiles tall, moving down

-- Horizontal straights
belt = belt_factory("left", 10)   -- 10 tiles wide, moving left
belt = belt_factory("right", 12)  -- 12 tiles wide, moving right
```

**Level-Specific Templates:**
```lua
-- Use predefined level layouts
belt_lvl1 = belt_factory(1)  -- Belt for level 1
belt_lvl2 = belt_factory(2)  -- Belt for level 2
```

#### Advanced Usage

**Adding Custom Templates:**
```lua
-- Define a custom belt template
belt_factory["my_spiral"] = {
  x = 50,     -- Map X position
  y = 20,     -- Map Y position
  w = 6,      -- Width in tiles
  h = 6,      -- Height in tiles
  sx = 16,    -- Screen X (optional, default: 8)
  sy = 8,     -- Screen Y (optional, default: 8)
  spd = 3     -- Speed (optional, default: 2)
}

-- Use custom template
my_belt = belt_factory("my_spiral")
```

**Complex Level Construction:**
```lua
-- Build a level from multiple templates
function build_level_3()
  -- Start with main conveyor loop
  belt_factory[3] = {
    x = 35, y = 0,
    w = 12, h = 11,
    sx = 16, sy = 8,
    spd = 3  -- Faster belt for challenge
  }
  
  return belt_factory(3)
end

level_3_belt = build_level_3()
```

**Dynamic Template Selection:**
```lua
-- Choose template based on difficulty
function get_level_belt(level, difficulty)
  local speed = difficulty == "easy" and 1 or 
                difficulty == "normal" and 2 or 3
  
  belt_factory[level] = belt_factory[level] or {}
  belt_factory[level].spd = speed
  
  return belt_factory(level)
end
```

#### API Reference

**Template Structure:**

A belt template is a table with the following fields:

- `x` - (number) Map X coordinate of top-left tile
- `y` - (number) Map Y coordinate of top-left tile
- `w` - (number) Width in tiles
- `h` - (number) Height in tiles
- `sx` - (number, optional) Screen X draw position (default: 8)
- `sy` - (number, optional) Screen Y draw position (default: 8)
- `spd` - (number, optional) Belt speed in tiles/second (default: 2)

**Factory Function:**

**`belt_factory(name, length)`**
- Create belt instance from template
- **Parameters:**
  - `name` - Template name (string) or level number (number)
  - `length` - Length for straight belts (optional, only for "up", "down", "left", "right")
- **Returns:** Belt instance (see `src/entities/belt.lua`)

**Callable:** The factory can be called directly
```lua
belt = belt_factory("topleft_cw")
-- Equivalent to:
belt = belt_factory:__call("topleft_cw")
```

**Predefined Templates:**

**Corners (Clockwise):**
- `"topleft_cw"` - {x=36, y=13, w=2, h=2}
- `"topright_cw"` - {x=37, y=13, w=2, h=2}
- `"bottomright_cw"` - {x=37, y=14, w=2, h=2}
- `"bottomleft_cw"` - {x=36, y=14, w=2, h=2}

**Corners (Counter-Clockwise):**
- `"topleft_ccw"` - {x=33, y=13, w=2, h=2}
- `"topright_ccw"` - {x=34, y=13, w=2, h=2}
- `"bottomright_ccw"` - {x=34, y=14, w=2, h=2}
- `"bottomleft_ccw"` - {x=33, y=14, w=2, h=2}

**U-Turns (Clockwise):**
- `"up2down_cw"` - {x=40, y=13, w=2, h=2}
- `"down2up_cw"` - {x=40, y=14, w=2, h=2}
- `"left2right_cw"` - {x=33, y=17, w=2, h=2}
- `"right2left_cw"` - {x=34, y=17, w=2, h=2}

**U-Turns (Counter-Clockwise):**
- `"up2down_ccw"` - {x=43, y=13, w=2, h=2}
- `"down2up_ccw"` - {x=43, y=14, w=2, h=2}
- `"left2right_ccw"` - {x=38, y=13, w=2, h=2}
- `"right2left_ccw"` - {x=37, y=13, w=2, h=2}

**Straights (Functions):**
- `"up"` - function(l) - Vertical belt moving up
- `"down"` - function(l) - Vertical belt moving down
- `"left"` - function(l) - Horizontal belt moving left
- `"right"` - function(l) - Horizontal belt moving right

#### Creating Belt Patterns in Map Editor

1. Open PICO-8 sprite/map editor
2. Navigate to map position (16, 0) or later
3. Place belt sprites with appropriate direction flags
4. Create template definition in `belt_factory`
5. Test in-game with `belt_factory("your_template")`

**Tips:**
- Keep templates modular for reusability
- Use consistent speeds within a level
- Test belt flow with toy movement
- Document custom templates for team members

---

### Level Factory (`src/factories/level_factory.lua`)

**Purpose:** Manages level configuration including toy spawning logic, difficulty parameters, scoring systems, and win conditions. Provides flexible customization through method overriding.

**Use Cases:**
- Defining level progression and difficulty curves
- Custom toy spawn patterns and sequences
- Dynamic difficulty adjustment
- Score multipliers and bonus systems
- Level-specific mechanics

#### Basic Usage

**Getting Level Configuration:**
```lua
-- Get configuration for level 1
cfg = level_factory(1)

-- Access configuration
print("Level time: " .. cfg.lvl_time)
print("Max toys: " .. cfg.max_toys)
print("Win requirement: " .. cfg.win)
```

**Spawning Toys:**
```lua
-- Spawn toy at grid position (5, 3)
new_toy = cfg:spawn_toy(5, 3)

-- Spawn with custom sprite pool
new_toy = cfg:spawn_toy(5, 3, {48, 49, 50})

-- Spawn and add to existing list
cfg:spawn_toy(5, 3, nil, level_toys)
```

**Generating Sequences:**
```lua
-- Generate random sequence of 3 toys
seq = cfg:new_sequence(3)  -- e.g., {48, 51, 49}

-- Generate from custom pool
seq = cfg:new_sequence(4, {48, 49})  -- Only use sprites 48 and 49
```

**Updating Spawn Cooldown:**
```lua
function _update()
  cfg:update_spawn_cd()  -- Decrements spawn cooldown
  
  if cfg.spawn_cd == 0 then
    -- Ready to spawn new toy
  end
end
```

**Score Management:**
```lua
-- Update score multiplier
cfg:update_score_mult(true, false)  -- Toy collected, sequence not complete
cfg:update_score_mult(false, true)  -- Sequence complete

-- Get score bonus
bonus = cfg:get_score_bonus(true, false)  -- Returns score * multiplier
score += bonus

-- Get time bonus
time_bonus = cfg:get_time_bonus()
```

#### Advanced Usage

**Custom Level Configuration:**
```lua
level_factory[4] = {
  belt_template = 4,
  zones = {{x=5, y=2, open=true}, {x=10, y=2, open=true}},
  lvl_time = 900,  -- 15 seconds
  toys_spr = {48, 49, 50},
  max_toys = 7,
  win = 10,
  score_mult = 1.5,
  score_mult_step = 0.25,
  max_score_mult = 5,
  enable_mult_bonus_toy = true,
  enable_mult_bonus_seq = true,
  enable_time_bonus = true,
  time_bonus = 50
}
```

**Override Spawn Logic:**
```lua
level_factory[5] = {
  toys_spr = {48, 49, 50, 51, 52},
  spawn_toy_index = 0,  -- Track spawn order
  
  -- Override to spawn toys in sequential order
  spawn_toy = function(s, gx, gy, _seq, _toys)
    if s.spawn_cd > 0 then return nil end
    if _toys and #_toys >= s.max_toys then return nil end
    
    _seq = _seq or s.toys_spr
    
    -- Get next toy in sequence
    s.spawn_toy_index = (s.spawn_toy_index % #_seq) + 1
    local spr = _seq[s.spawn_toy_index]
    
    local new_toy = toy({s = spr, x = gx, y = gy})
    s._toy = toy(new_toy)
    
    if _toys then
      add(_toys, new_toy)
    else
      return new_toy
    end
  end
}
```

**Custom Sequence Generation:**
```lua
level_factory[6] = {
  -- Override to create pattern-based sequences
  new_sequence = function(s, n, pool)
    pool = pool or s.toys_spr
    n = n or 3
    
    -- Always start with first toy
    local seq = {pool[1]}
    
    -- Add remaining toys randomly
    while #seq < n do
      local next_toy = rnd(pool)
      if next_toy != seq[#seq] then  -- Don't repeat consecutively
        add(seq, next_toy)
      end
    end
    
    s._seq = seq
    return seq
  end
}
```

**Dynamic Difficulty:**
```lua
level_factory[7] = {
  difficulty_level = 1,
  
  update_spawn_cd = function(s)
    -- Increase spawn rate as player progresses
    local base_cd = s.lvl_time / (s.max_toys * 2)
    local difficulty_mod = 1 - (s.difficulty_level * 0.1)
    
    if s.spawn_cd > 0 then
      s.spawn_cd -= 1
    else
      s.spawn_cd = base_cd * difficulty_mod
      s.difficulty_level += 0.1  -- Gradually increase
    end
  end
}
```

#### API Reference

**Configuration Fields:**

All fields have default values and can be overridden:

- `belt_template` - (number) Belt template ID (default: level number)
- `zones` - (table) Array of dropzones `{x, y, open}` (default: {})
- `lvl_time` - (number) Level duration in frames (default: 600 = 10 seconds)
- `toys_spr` - (table) Available toy sprite IDs (default: {48,49,50,51,52})
- `max_toys` - (number) Maximum toys on belt at once (default: 5)
- `spawn_cd` - (number) Current spawn cooldown in frames (default: 0)
- `spawns_since_expected` - (number) Toys spawned since expected (default: 0)
- `spawn_expected_threshold` - (number) Force expected toy after N spawns (default: 2)
- `win` - (number) Number of sequences to complete (default: 6)
- `score_mult` - (number) Current score multiplier (default: 1)
- `score_mult_step` - (number) Multiplier increase amount (default: 0.5)
- `max_score_mult` - (number) Maximum multiplier cap (default: 3)
- `enable_mult_bonus_toy` - (boolean) Increase mult per toy (default: true)
- `enable_mult_bonus_seq` - (boolean) Increase mult per sequence (default: true)
- `time_bonus` - (number) Time bonus value (default: 0)
- `enable_time_bonus` - (boolean) Enable time bonuses (default: false)

**Methods:**

**`spawn_toy(s, gx, gy, _seq, _toys)`**
- Spawn a new toy at grid coordinates
- **Parameters:**
  - `s` - Self reference (_ENV)
  - `gx`, `gy` - Grid coordinates
  - `_seq` - Toy sprite pool (optional, defaults to `toys_spr`)
  - `_toys` - Toy list to add to (optional)
- **Returns:** New toy instance or nil (if cooldown active or max reached)
- **Side Effects:** Sets `_toy` to copy of spawned toy

**`update_spawn_cd(s)`**
- Update spawn cooldown timer
- **Parameters:**
  - `s` - Self reference (_ENV)
- **Returns:** None
- **Side Effects:** Decrements `spawn_cd`, resets when reaches 0

**`new_sequence(s, n, pool)`**
- Generate random toy sequence without duplicates
- **Parameters:**
  - `s` - Self reference (_ENV)
  - `n` - Sequence length (optional, random 1-3 if nil)
  - `pool` - Sprite pool (optional, defaults to `toys_spr`)
- **Returns:** Array of toy sprite IDs
- **Side Effects:** Sets `_seq` to generated sequence

**`update_score_mult(s, toy_collected, seq_completed)`**
- Increase score multiplier based on events
- **Parameters:**
  - `s` - Self reference (_ENV)
  - `toy_collected` - Boolean, toy was collected
  - `seq_completed` - Boolean, sequence was completed
- **Returns:** None
- **Side Effects:** Updates `score_mult` and `_score_mult` reason

**`get_score_bonus(s, toy_collected, seq_completed)`**
- Calculate score bonus
- **Parameters:**
  - `s` - Self reference (_ENV)
  - `toy_collected` - Boolean, toy was collected
  - `seq_completed` - Boolean, sequence was completed
- **Returns:** Number (bonus points)

**`get_time_bonus(s)`**
- Get time bonus if enabled
- **Parameters:**
  - `s` - Self reference (_ENV)
- **Returns:** Number (`time_bonus` if enabled, otherwise 0)

**Factory Function:**

**`level_factory(n)`**
- Get or create level configuration
- **Parameters:**
  - `n` - Level number
- **Returns:** Configuration table with methods and fields

#### Design Patterns

**Progressive Difficulty:**
```lua
for i = 1, 10 do
  level_factory[i] = {
    lvl_time = 600 - (i * 30),  -- Less time per level
    max_toys = 5 + flr(i / 2),  -- More toys as levels progress
    win = 6 + i,                 -- More sequences required
    score_mult_step = 0.5 + (i * 0.05),  -- Better multipliers later
  }
end
```

**Theme Levels:**
```lua
-- Easy level: few toy types, generous time
level_factory[1] = {
  toys_spr = {48, 49},  -- Only 2 types
  lvl_time = 900,       -- 15 seconds
  win = 4
}

-- Hard level: many toy types, tight time
level_factory[10] = {
  toys_spr = {48, 49, 50, 51, 52, 53},  -- 6 types
  lvl_time = 480,  -- 8 seconds
  win = 12
}
belt_lvl1 = belt_factory(1)         -- creates belt for level 1 based on default template
belt_lvl2 = belt_factory(2)         -- creates belt for level 2 based on default template
```

#### Adding Templates

Add an entry to `belt_factory` with the structure: `{x, y, w, h, [sx, sy], [spd]}`
- `(x, y)` are the top-left map position of the belt layout
- `(w, h)` are the width and height in tiles
- `(sx, sy)` optional, are the screen coordinates to draw the belt (default: 8, 8)
- `(spd)` optional, is the belt's speed in tiles per second (default: 2)

**Example:**
```lua
belt_factory["my_custom_belt"] = {x=50, y=20, w=4, h=4, sx=16, sy=8}
my_belt = belt_factory("my_custom_belt")
```

See `src/entities/belt.lua` for belt class details.

---

### Level Factory (`src/factories/level_factory.lua`)

Factory for level configurations providing methods for spawning toys, generating toy sequences, and managing score multipliers and bonuses.

#### Specs

These can be overridden in specific level configurations to add custom behavior to levels:

**Methods:**
- **`spawn_toy(gx,gy,_seq,_toys)`** - Spawns a new toy at grid coords (gx,gy) if `max_toys` not reached and `spawn_cd == 0`.
  - `_seq`: optional, pool of toy sprites to choose from (defaults to `cfg.toys_spr`). 
  - `_toys`: optional, list to add the spawned toy to. If not provided, the function returns the new toy.
  - **If a toy is spawned (success):**
      - If `_toys` is provided, the new toy is added to `_toys` and the function returns `nil`.
      - If `_toys` is NOT provided, the function returns the new toy.
  - **If a toy is NOT spawned (failure):** The function returns `nil` if:
      - Is on cooldown (`spawn_cd > 0`)
      - `max_toys` is reached (only when `_toys` is provided)
- **`update_spawn_cd()`** - Updates the spawn cooldown timer. Should be called in update method. Note: default implementation resets 'spawn_cd' based on 'lvl_time' and 'max_toys'.
- **`new_sequence(n,pool)`** - Returns a new toy (sprite numbers) sequence of length n without duplicates. 
  - `pool`: pool of toy sprites to choose from (defaults to `cfg.toys`).
- **`update_score_mult(toy_collected,seq_completed)`** - Update score multiplier based on toy collected and/or sequence completed.
- **`get_score_bonus(toy_collected,seq_completed)`** - Calculate score bonus 
  - `toy_collected` (bool) whether should consider toy collected 
  - `seq_completed` (bool) whether should consider sequence completed
- **`get_time_bonus()`** - Calculate time bonus based on config.

**Parameters** (default values in parentheses):
- **`belt_template`** (level number) - Template number for belt layout
- **`zones`** ({}) - List of zones in the level `{x, y, open}`
- **`lvl_time`** (60 seconds) - Level time in seconds
- **`toys_spr`** ({1,2,3,4,5}) - Available toy sprites in this level
- **`max_toys`** (5) - Max toys in level at once
- **`spawn_cd`** - Cooldown timer for spawning toys
- **`spawns_since_expected`** - Count of toys spawned since last expected in the sequence
- **`spawn_expected_threshold`** (2) - Max toys to spawn without expected toy before forcing it
- **`win`** (6) - Count of toys needed to win this level
- **`score_mult`** (1) - Score multiplier for this level
- **`score_mult_step`** (0.5) - Score multiplier increase per sequence completed
- **`max_score_mult`** (3) - Max score multiplier
- **`enable_mult_bonus_toy`** (true) - If true, increases score multiplier per toy collected
- **`enable_mult_bonus_seq`** (true) - If true, increases score multiplier per sequence completed
- **`time_bonus`** (0) - Time bonus
- **`enable_time_bonus`** (false) - If true, adds time bonus per toy collected

#### Usage

**Getting level configuration:**
```lua
local cfg = level_factory(1)               -- gets level 1 config
local new_toy = cfg.spawn_toy(gx,gy)       -- spawns a toy at grid coords (gx,gy)
local seq = cfg.new_sequence(3)            -- generates a new toy sequence of length 3
cfg.update_score_mult(true,false)          -- updates score multiplier for toy collected
local bonus = cfg.get_score_bonus(true,false) -- gets score bonus for toy collected
local time_bonus = cfg.get_time_bonus()    -- gets time bonus
```

#### Adding Level Configurations

Add an entry to `level_factory` with desired parameters and/or overridden methods.

**Example:** Adding a level config that spawns toys following the order of the available toy sprites (toys_spr):

```lua
level_factory[4] = {
  toys_spr={1,2,3,4,5},  -- available toy sprites in this level
  _toy = nil,            -- internal variable to track last spawned toy

  -- override spawn_toy to always spawn toys in the order of toys_spr
  spawn_toy = function(s,gx,gy,_seq,_toys)
    -- first, handle edge cases and clean inputs
    if(s.spawn_cd > 0) return nil
    _toys = _toys or {}
    if(#_toys >= s.max_toys) return nil
    _seq = _seq or s.toys_spr

    -- initialize last spawned toy
    s._toy = s._toy or _seq[1] 

    -- get next toy sprite in sequence
    local new_spr = (s._toy == _seq[#_seq]) and _seq[1] or s._toy + 1

    -- spawn toy
    local new_toy = toy({s=new_spr, x=gx, y=gy}) 

    -- store last spawned toy sprite number
    s._toy = new_spr

    -- add to toys list and return new toy
    add(_toys, new_toy)
    return new_toy
  end,
}
```

---

## API Reference

### `src/entities/belt.lua`

Conveyor belt system that reads layout from PICO-8 map.

#### Fields
- `on` - Boolean, belt running state
- `spd` - Belt speed (tiles per second), default: 2
- `t` - Internal tick counter
- `x0`, `y0` - Top-left screen position to draw belt, default: 8, 8
- `map_x`, `map_y` - Top-left map tile position
- `map_w`, `map_h` - Map region width and height in tiles

#### Methods
- `sprite_at(x, y)` - Get belt sprite at grid coords (1-indexed), returns -1 if no belt
- `dir_at(x, y)` - Get belt direction at grid coords, returns -1 if no belt
- `exists(gx, gy)` - Check if belt exists at grid coordinates
- `set(x, y, v)` - Set belt tile at grid coords
- `can_move()` - Returns true if belt can move toys this frame
- `update()` - Update belt tick counter
- `draw()` - Draw belt from map

---

### `src/entities/player.lua`

Player character with claw mechanics.

#### Fields
- `gx`, `gy` - Position in grid coords
- `lx`, `ly` - Last position in grid coords
- `pls` - Player sprite number, default: 53
- `flipx` - Sprite flip if looking right
- `dx`, `dy` - Direction (-1, 0, or 1)
- `score` - Player score
- `claw_spr` - Claw sprite number
- `claw_out` - Boolean, claw extended state
- `claw_count` - Claw timer countdown
- `claw_timer` - Claw max time out, default: 30
- `carried_toy` - Reference to toy being carried
- `prev_toy` - Reference to previously carried toy

#### Methods
- `xpos()` - Get x screen position
- `ypos()` - Get y screen position
- `claw_pos()` - Get claw grid position (cx, cy)
- `set_toy(t)` - Set carried toy and emit event
- `drop_toy()` - Drop carried toy and emit event
- `toggle_claw()` - Toggle claw extended/retracted state
- `undo()` - Revert to last position
- `update()` - Update player state (call each frame)
- `draw()` - Draw player and claw

---

### `src/entities/toy.lua`

Collectible toy objects with visual effects.

#### Fields
- `s` - Sprite number
- `x`, `y` - Position in grid coords
- `w`, `h` - Size in grid coords (default: 1, 1)
- `fr` - Frame rate for glow effect, default: 12
- `frt` - Frame timer
- `clr` - Glow color, default: 8

#### Methods
- `draw()` - Draw toy with glow effect
- `drop_at_zone(i)` - Animation when toy is successfully dropped on dropzone (slot i)

---

### `src/util/timer.lua`

Timer class for countdown and time tracking.

#### Fields
- `duration` - Total duration in frames
- `elapsed` - Frames elapsed
- `time_left` - Frames remaining
- `running` - Boolean, timer active state
- `on_complete` - Callback function when timer completes

#### Methods
- `start()` - Start/restart the timer
- `stop()` - Stop the timer
- `update()` - Update timer (call each frame)
- `tostr(left)` - Format timer as MM:SS (left=true for time remaining)

---

### `src/util/evt.lua`

Event bus system for decoupled communication.

#### Methods
- `add(ev, fn)` - Add event listener
- `del(ev, fn)` - Remove specific event listener
- `emit(ev, d)` - Emit event with data
- `clr(ev)` - Clear event listeners (all if ev is nil)
- `has(ev)` - Check if event has listeners

---

### `src/util/particles.lua`

Particle emission system with multiple animation styles.

#### Classes

**`travel_particle`** - Particle that travels from start to end position

##### Fields
- `x`, `y` - Current position
- `x1`, `y1` - Start position
- `x2`, `y2` - End position
- `dx`, `dy` - Velocity
- `dist` - Total distance
- `traveled` - Distance traveled
- `spd_start`, `spd_end` - Speed values
- `spd` - Current speed
- `life` - Lifetime in frames, default: 60
- `age` - Current age
- `rad` - Particle radius, default: 1
- `clr` - Particle color, default: 7

##### Methods
- `update()` - Update particle position and state
- `move(dx_new, dy_new, distance)` - Move particle
- `clear()` - Remove particle if expired or reached destination
- `draw()` - Draw particle

**`firework_particle`** - Particle with gravity and color fade

##### Fields
- `x`, `y` - Current position
- `dx`, `dy` - Velocity
- `grv` - Gravity value
- `rad` - Particle radius
- `clr` - Current color
- `life` - Lifetime in frames
- `age` - Current age
- `color_steps` - Array of colors for fading

##### Methods
- `update()` - Update particle physics and color
- `draw()` - Draw particle

#### Functions
- `emit_particles(style, params)` - Emit particles with specified style
- `update_particles()` - Update all particles (call in `_update()`)
- `draw_particles()` - Draw all particles (call in `_draw()`)

---


### `src/util/linq.lua`

LINQ-style functional programming for tables.

#### Functions
- `any(t, p)` - Check if any element matches predicate p
- `eq(t, p)` - Check if all elements match predicate p
- `where(t, p, r)` - Filter table by predicate
- `first(t, p)` - Get first element matching predicate
- `last(t, p)` - Get last element matching predicate
- `mapped(t, f, r)` - Map function f over table t
- `each(t, f)` - Execute function f for each element
- `count(t, p)` - Count elements matching predicate
- `join(t, c, s, p)` - Join table elements into string
- `swap(t, i, j, p)` - Swap two elements in table
- `tbl_eq(t1, t2)` - Deep equality comparison

#### Predicate Helpers
- `bool(v)` - Check if v is exactly true
- `btwn(v, a, b)` - Check if v is between a and b (inclusive)
- `is_mod(v, m)` - Check if v is multiple of m
- `negate(p)` - Negate predicate result
- `empty(s)` - Check if string is nil or empty
- `len_cmp(s, l, op)` - Compare string length using operator
- `contains(v, subs, neg)` - Check if string contains substring

#### String Helpers
- `id(v)` - Identity function
- `replace(s, o, n)` - Replace substring o with n in string s
- `pad(s, l, c, left)` - Pad string to length l
- `trim(s)` - Trim whitespace from string

---

### `src/util/lang.lua`

String utilities, printing helpers, logging, and serialization.

#### Printing Functions
- `printc(str, y, clr)` - Print centered
- `prints(str, x, y, clr)` - Print with shadow
- `printsc(str, y, c)` - Print shadow centered
- `printo(s, x, y, c, o)` - Print outlined
- `printoc(s, y, c, o)` - Print outlined centered

#### String Functions
- `rep(str, n)` - Repeat string n times
- `serialize(tbl, level)` - Serialize table to string
- `table_concat(array, separator)` - Concatenate array elements
- `tstr(tbl, sep)` - Table to string using unpack

#### Utility Functions
- `muted()` - Check if sound is muted
- `btwn(v, min, max)` - Check if value is between min and max
- `delay(n, callback, ...)` - Delay callback execution by 2^n-1 frames

#### Logging Functions
- `log(txt, overwrite)` - Basic log
- `l(txt, o, level)` - Log with timestamp and level
- `ldbg(txt, o)` - Debug log
- `lwarn(txt, o)` - Warning log
- `lerr(txt, o)` - Error log

#### Sprite Functions
- `spr_glow(n, x, y, clr, offset, flip_x, flip_y)` - Draw sprite with glow effect
- `dominant_color(id)` - Find dominant color of sprite

#### Screen Shake Functions
- `add_shake(p)` - Add screen shake effect
- `update_shake()` - Update screen shake

---

### `src/scenes.lua`

Scene manager and base scene class.

#### Classes

**`scene`** - Base scene class

##### Fields
- `name` - Scene name

##### Methods
- `update()` - Update scene logic (override in subclass)
- `draw()` - Draw scene (override in subclass)
- `unload()` - Cleanup when switching scenes (override in subclass)

#### Functions
- `switch_scene(new_scene)` - Switch to a different scene

---

### `src/scenes/level_scene.lua`

Main gameplay scene with level logic, toy collection, and win conditions.

#### Fields
- `name` - Scene name ("level")
- `state` - Scene state ("init", "seq_complete", "level_complete", "timeout")
- `on` - Boolean, level active state
- `lvl` - Current level number
- `blt` - Belt instance
- `toys` - List of toy instances in the level
- `seq` - Expected toy sequence (sprite numbers)
- `i` - Current index in expected sequence
- `ui_max_bars` - Max time bars in UI, default: 60
- `ui_toy_clr` - Color of toys in UI, default: 14
- `toy_cnt` - Count of toys collected in this level
- `seq_cnt` - Count of sequences completed in this level
- `cfg` - Level configuration

#### Methods
- `start()` - Start the level
- `stop()` - Stop the level
- `restart()` - Restart the level
- `load_next_level()` - Load next level
- `assess_dropzone(toy)` - Check if toy is in dropzone and matches sequence
- `check_win_condition()` - Check if level win condition is met
- `check_picked_toy()` - Check if player picked a toy with claw
- `spawn_toy()` - Spawn new toy on belt
- `move_toys()` - Move toys on belt
- `begin_sequence_complete()` - Execute when player completes sequence
- `end_sequence_complete()` - Execute after sequence complete animations
- `update()` - Update level state
- `draw()` - Draw level
- `draw_ui()` - Draw UI elements
- `draw_time_bar(n, offset)` - Draw time bar segment
- `draw_dropzones()` - Draw dropzones
- `draw_seq()` - Draw expected sequence

---

## Development Tips

### Adding a New Level
1. Add entry to `level_factory` in `src/factories/level_factory.lua`
2. Configure belt template, zones, timing, and difficulty parameters
3. Override methods like `spawn_toy()` or `new_sequence()` for custom behavior
4. Test spawn rates, sequences, and win conditions

### Creating Custom Belt Layouts
1. Design belt in PICO-8 map editor
2. Add template to `belt_factory` with map coordinates
3. Use directional flags (1=left, 3=right, 7=up, 15=down) for belt tiles
4. Test belt flow and toy movement

### Adding New Particle Effects
1. Define new style in `__particle_styles` table
2. Create particle emission function with parameters
3. Call `emit_particles("your_style", {...})` from game code
4. Adjust particle lifetime, colors, and physics

### Debugging
- Use `ldbg()` for debug logging
- Check `log.p8l` file for output
- Use `serialize(table)` to inspect complex objects
- Toggle `_log_dbg`, `_log_warn`, `_log_err` flags to filter logs

---

## Architecture Patterns

### Event-Driven Communication
Objects communicate through the event bus (`evt`) rather than direct references. This keeps code decoupled and maintainable.

### Factory Pattern
Factories (`belt_factory`, `level_factory`) provide configuration templates and construction logic, making it easy to add new levels and layouts.

### Scene Management
The scene system (`src/scenes.lua`) manages game states (intro, level, game over) with clean transitions and lifecycle methods.

### OOP with `_ENV`
The custom OOP system uses `_ENV` for instance access, reducing token count and improving readability in PICO-8's constrained environment.

---

## Token Optimization

PICO-8 has a strict token limit. The codebase uses several optimization techniques:

- Short function names (`l`, `ldbg`, `evt`, `btwn`)
- `_ENV` pattern instead of `self.`
- Inline if statements: `if(condition) statement`
- Chained if-else: `if(a)then x=1 else if(b)then x=2 end end`
- Shorthand operators: `+=`, `-=`, `*=`, `/=`
- Single-line function definitions where possible

---

## Testing

Tests are located in the `test/` directory. See `test/test_linq.p8` for an example test suite with visual UI.

To run tests:
1. Load `test/test_linq.p8` in PICO-8
2. Use arrow keys to select test suite
3. Press ❎ to run tests
4. Check log file for results

---

## Contributing

When adding new features:
1. Follow the `_ENV` OOP pattern for consistency
2. Use the event bus for inter-object communication
3. Add logging with `ldbg()` for debugging
4. Document public methods and fields
5. Test with different level configurations
6. Watch token count to stay within PICO-8 limits

---

*Last updated: 2025-11-30*
