local Runner = require("src.selftest.runner")
local Tilemap = require("src.tilemap")

local function state(name, replacement)
    for _, callback in ipairs({ love.update, love.keypressed }) do
        for index = 1, 64 do
            local key, value = debug.getupvalue(callback, index)
            if not key then break end
            if key == name then
                if replacement ~= nil then debug.setupvalue(callback, index, replacement) end
                return value
            end
        end
    end
    error("Missing game state " .. name)
end

local function placePlayer(x, y)
    local player = state("player")
    player.x, player.y, player.vx, player.vy = x, y, 0, 0
    player.world:update(player, x, y)
end

local function finish()
    placePlayer(state("map").width * 32 - 64, 100)
    love.update(0)
end

local function run(args)
    local c = Runner.checks("levels")
    love.load({ "--level=1.1" })
    state("lives", 2)
    finish()
    c:eq("level 1.1 can finish", state("gameState"), "stage_finished")
    love.keypressed("c")
    c:eq("continue loads level 1.2", state("currentStage"), 2)
    if state("currentStage") ~= 2 then return c:summary() end
    c:eq("next level starts playing", state("gameState"), "playing")
    c:eq("continuing carries remaining lives", state("lives"), 2)
    local bars = state("firebars")
    c:truthy("level 1.2 has firebars", #bars > 0)
    local points = Tilemap.getFirebarSpawns(state("map"))
    c:eq("one firebar per Tiled point", #bars, #points)
    for index, point in ipairs(points) do
        c:eq("Tiled length " .. index, bars[index].length, point.properties.length)
        c:eq("Tiled speed " .. index, bars[index].speed, point.properties.speed)
        c:eq("Tiled direction " .. index, bars[index].direction, point.properties.direction)
    end
    local bar = bars[1]
    -- Touch the outermost ball rather than the solid pivot.
    local x, y = bar:getFireballPosition(bar.length)
    placePlayer(x - 16, y - 16)
    love.update(0)
    c:eq("fire contact opens death screen", state("gameState"), "died")
    c:eq("fire contact removes one life", state("lives"), 1)
    love.update(1.9)
    c:eq("death countdown remains two seconds", state("gameState"), "died")
    c:eq("waiting cannot remove extra lives", state("lives"), 1)
    love.update(0.2)
    c:eq("fire death returns to same level", state("currentStage"), 2)
    c:eq("fire death respawns", state("gameState"), "playing")
    c:close("firebar resets on respawn", bar.angle, bar.initialAngle, 0.001)
    x, y = bar:getFireballPosition(bar.length)
    placePlayer(x - 16, y - 16)
    love.update(0)
    c:eq("last-life fire contact offers retry", state("gameState"), "retry_wait")
    love.update(3.1)
    love.keypressed("r")
    c:eq("retry stays on level 1.2", state("currentStage"), 2)
    c:eq("retry grants three lives", state("lives"), 3)
    local spawnX, spawnY = Tilemap.getSpawn(state("map"), "player_spawn")
    c:eq("level 1.2 respawn X", state("player").x, spawnX)
    c:eq("level 1.2 respawn Y", state("player").y, spawnY)
    placePlayer(320, 256)
    love.update(0)
    local drawOk, err = pcall(love.draw)
    c:truthy("level 1.2 renders", drawOk, tostring(err))
    for _, arg in ipairs(args or {}) do
        if arg == "--preview" then
            local png = require("src.display").getCanvas():newImageData():encode("png")
            local file = assert(io.open(love.filesystem.getSource() .. "/Tests Results/level_1_2_preview.png", "wb"))
            file:write(png:getString())
            file:close()
        end
    end
    finish()
    love.keypressed("r")
    c:eq("replay keeps level 1.2", state("currentStage"), 2)
    c:eq("replay returns to play", state("gameState"), "playing")
    finish()
    love.keypressed("c")
    c:eq("continue loads level 1.3", state("currentStage"), 3)
    c:eq("level 1.3 starts playing", state("gameState"), "playing")
    c:eq("continuing into 1.3 carries lives", state("lives"), 3)
    finish()
    love.keypressed("c")
    c:eq("continue loads castle 1.4",state("currentStage"),4)
    c:eq("castle starts playing",state("gameState"),"playing")
    c:eq("continuing to castle carries lives",state("lives"),3)
    finish()
    love.keypressed("c")
    c:eq("continue from castle loads 2.1", state("currentStage"), 5)
    c:eq("2.1 starts playing", state("gameState"), "playing")
    c:eq("continuing into World 2 carries lives", state("lives"), 3)
    finish()
    love.keypressed("c")
    c:eq("continue from 2.1 loads 2.2",state("currentStage"),6)
    c:eq("2.2 starts playing",state("gameState"),"playing")
    c:eq("2.2 carries lives",state("lives"),3)
    finish()
    love.keypressed("c")
    c:eq("continue from 2.2 loads 2.3",state("currentStage"),7)
    c:eq("2.3 starts playing",state("gameState"),"playing")
    c:eq("2.3 carries lives",state("lives"),3)
    finish()
    love.keypressed("c")
    c:eq("continue from 2.3 loads castle 2.4",state("currentStage"),8)
    c:eq("castle starts playing",state("gameState"),"playing")
    local boss=state("enemies")[1]
    boss:takeHit()
    boss:takeHit()
    love.update(3)
    finish()
    love.update(1)
    c:eq("following castle escape starts story",state("gameState"),"narrative")
    for _=1,60 do
        local mode=state("storyMode")
        if not mode then break end
        mode:update(10)
        love.keypressed("space")
    end
    c:eq("castle story loads 3.1",state("currentStage"),9)
    finish()
    love.keypressed("c")
    c:eq("continue after final level reports end", state("gameState"), "no_more_stages")
    local function checkExitDelay(label)
        c:eq(label .. " countdown is three seconds", state("stateTimer"), 3)
        local originalQuit, calls = love.event.quit, 0
        love.event.quit = function() calls = calls + 1 end
        local ok, err = pcall(function()
            love.update(2.9)
            c:eq(label .. " does not quit early", calls, 0)
            love.update(0.2)
            c:eq(label .. " quits after three seconds", calls, 1)
        end)
        love.event.quit = originalQuit
        c:truthy(label .. " countdown runs", ok, tostring(err))
    end
    checkExitDelay("no-more-stages")
    love.keypressed("r")
    finish()
    love.keypressed("f")
    c:eq("quit still available", state("gameState"), "ending")
    checkExitDelay("quit")
    love.load({ "--level=1.2" })
    c:eq("direct level 1.2 launch", state("currentStage"), 2)
    for _, stage in ipairs({1, 2, 3, 4}) do
        love.load({ "--level=1." .. stage })
        state("lives", 1)
        finish()
        love.keypressed("s")
        c:eq("completed stage returns to selector " .. stage, state("gameState"), "stage_select")
        c:eq("selector highlights completed stage " .. stage, state("stageSelector").selected, stage)
        local oldPlayer = state("player")
        local oldX = oldPlayer.x
        love.update(1)
        c:eq("selector pauses completed world " .. stage, oldPlayer.x, oldX)
        c:truthy("returned selector renders " .. stage, pcall(love.draw))
        love.keypressed(stage == 1 and "right" or "left")
        love.keypressed("x")
        c:eq("selector starts other stage " .. stage, state("currentStage"), stage == 1 and 2 or stage-1)
        c:eq("selected stage starts playing " .. stage, state("gameState"), "playing")
        c:eq("selected stage preserves remaining lives " .. stage, state("lives"), 1)
        c:truthy("selected stage rebuilds player " .. stage, state("player") ~= oldPlayer)
    end
    love.load({ "--level=1.1" })
    c:eq("test restores level 1.1", state("currentStage"), 1)
    return c:summary()
end

return { run = run }
