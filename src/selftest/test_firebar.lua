local Runner = require("src.selftest.runner")

local function run()
    local c = Runner.checks("firebar")
    local ok, Firebar = pcall(require, "src.obstacles.firebar")
    c:truthy("procedural Firebar module loads", ok, tostring(Firebar))
    if not ok then return c:summary() end
    local bar = Firebar.new(100, 100)
    c:eq("default length counts fireballs", bar.length, 6)
    c:eq("default rotation speed", bar.speed, 60)
    c:eq("default direction", bar.direction, "clockwise")
    local x, y = bar:getFireballPosition(1)
    c:close("first ball sits beyond pivot", x, 124, 0.01)
    c:close("initial ball Y", y, 100, 0.01)
    local custom = Firebar.new(100, 100, { length = 3, speed = 90, direction = "clockwise" })
    custom:update(1)
    x, y = custom:getFireballPosition(1)
    c:close("clockwise quarter turn X", x, 100, 0.01)
    c:close("clockwise quarter turn Y", y, 124, 0.01)
    local reverse = Firebar.new(100, 100, { length = 2, speed = 90, direction = "counterclockwise" })
    reverse:update(1)
    x, y = reverse:getFireballPosition(1)
    c:close("counterclockwise quarter turn Y", y, 76, 0.01)
    local split = Firebar.new(100, 100, { speed = 90 })
    for _ = 1, 60 do split:update(1/60) end
    c:close("rotation independent of frame rate", split.angle, custom.angle, 0.0001)
    local still = Firebar.new(100, 100, { length = 1, speed = 0 })
    local player = { x = 122, y = 98, width = 4, height = 4 }
    c:truthy("fireball center is harmful", still:touches(player))
    player.x, player.y = 130, 98
    c:falsy("tangent at forgiving radius is safe", still:touches(player))
    player.x, player.y = 130, 106
    c:falsy("outside circle corner is safe", still:touches(player))
    player.x, player.y = 85, 85
    c:falsy("pivot alone does not cause damage", still:touches(player))
    -- The fireball crosses this point between its start and end positions.
    local swept = Firebar.new(100, 100, { length = 1, speed = 90 })
    swept:update(1)
    c:truthy("rotation sweep cannot skip player", swept:touches({ x = 116, y = 116, width = 2, height = 2 }))
    swept:reset()
    c:close("reset restores initial angle", swept.angle, 0, 0.001)
    c:falsy("reset clears previous sweep", swept:touches({ x = 116, y = 116, width = 2, height = 2 }))
    for _, properties in ipairs({ {length = 0}, {length = 2.5}, {speed = -1}, {direction = "wrong"} }) do
        c:falsy("invalid Tiled value rejected", pcall(Firebar.new, 0, 0, properties))
    end
    local world = require("lib.bump").newWorld(32)
    local solid = Firebar.new(100, 100, {}, world)
    local bx, by, bw, bh = world:getRect(solid.pivot)
    c:eq("pivot box X", bx, 84)
    c:eq("pivot box Y", by, 84)
    c:eq("pivot box width", bw, 32)
    c:eq("pivot box height", bh, 32)
    local drawOk, drawError = pcall(function() solid:draw() end)
    c:truthy("firebar renders without image assets", drawOk, tostring(drawError))
    return c:summary()
end

return { run = run }
