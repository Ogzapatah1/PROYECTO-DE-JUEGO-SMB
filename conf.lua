-- conf.lua
-- Love2D reads this file automatically BEFORE main.lua even starts.
-- This is where we configure the window, not in code.

function love.conf(t)
    local Display = require("src.display")
    t.window.title  = "Platformer SMB"    -- title bar text
    t.window.width  = Display.WIDTH * Display.SCALE   -- 1280px window
    t.window.height = Display.HEIGHT * Display.SCALE -- 720px window
    t.window.vsync  = 1                   -- lock to monitor refresh rate
    t.console       = true                -- attach stdout console on Windows

    -- Disable modules we don't need.
    -- We use bump.lua for collision, NOT Love2D's built-in Box2D physics.
    t.modules.physics  = false
    t.modules.joystick = false
end
