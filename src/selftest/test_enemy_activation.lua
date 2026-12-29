-- Reproduce Owlets disappearing while the player is still at the start.
local Runner = require("src.selftest.runner")

local function gameValue(name)
    for index = 1, 64 do
        local key, value = debug.getupvalue(love.update, index)
        if key == name then return value end
        if not key then break end
    end
    error("Missing game state: " .. name)
end

local function run()
    local c = Runner.checks("enemy_activation")
    love.keypressed("r")
    local camera = gameValue("camera")
    local player = gameValue("player")
    camera:update(0, player.x + 16, player.y + 16)
    local rightEdge = camera.x + require("src.display").WIDTH / (2 * camera.scale)
    local waiting = {}
    for _, enemy in ipairs(gameValue("enemies")) do
        if enemy.kind == "owlet_monster" and enemy.x > rightEdge then
            waiting[#waiting + 1] = { enemy = enemy, x = enemy.x, y = enemy.y }
        end
    end
    c:truthy("level has offscreen Owlet encounters", #waiting > 0)
    for _ = 1, 600 do
        love.update(1/60)
    end
    for index, saved in ipairs(waiting) do
        local enemy = saved.enemy
        c:truthy("offscreen Owlet " .. index .. " still exists", enemy.world:hasItem(enemy))
        c:close("offscreen Owlet " .. index .. " waits at spawn X", enemy.x, saved.x, 0.01)
        c:close("offscreen Owlet " .. index .. " waits at spawn Y", enemy.y, saved.y, 0.01)
    end

    -- Enter the encounter's viewport. It must start moving, then keep its
    -- cliff-blind movement even after the player walks away again.
    if #waiting > 0 then
        local enemy = waiting[1].enemy
        local _, _, mapW = require("src.tilemap").getBounds(gameValue("map"))
        if enemy.world:hasItem(enemy) then
            player.x, player.y, player.vx, player.vy = enemy.x - 160, 100, 0, 0
            player.world:update(player, player.x, player.y)
            local before = enemy.x
            love.update(1/60)
            c:truthy("visible Owlet begins moving", enemy.x ~= before)
            local spawnX, spawnY = require("src.tilemap").getSpawn(gameValue("map"), "player_spawn")
            player.x, player.y, player.vx, player.vy = spawnX, spawnY, 0, 0
            player.world:update(player, player.x, player.y)
            before = enemy.x
            love.update(1/60)
            c:truthy("activated Owlet keeps moving offscreen", enemy.x ~= before)
            c:truthy("encounter was inside map", before < mapW)
        end
    end
    love.keypressed("r")
    return c:summary()
end

return { run = run }
