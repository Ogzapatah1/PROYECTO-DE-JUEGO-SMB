local Runner = require("src.selftest.runner")
local Enemy = require("src.entities.enemy")
local Brain = require("src.ai.owlet_monster")
local Tilemap = require("src.tilemap")
local bump = require("lib.bump")

local function gameValue(name)
    for index = 1, 64 do
        local key, value = debug.getupvalue(love.update, index)
        if key == name then return value end
        if not key then break end
    end
    error("love.update has no upvalue named " .. name)
end

local function findOwlet()
    for _, enemy in ipairs(gameValue("enemies")) do
        if enemy.kind == "owlet_monster" then return enemy end
    end
end

local function platformWorld()
    local world = bump.newWorld(32)
    world:add({}, 0, 132, 128, 32)
    return world
end

local function run()
    local c = Runner.checks("owlet")
    local state, direction, speed = Brain.decide("patrol", -1, 300, false, false)
    c:eq("Owlet patrols with distant player", state, "patrol")
    c:eq("Owlet patrol ignores left cliff", direction, -1)
    c:eq("Owlet patrol speed matches Dude", speed, 30)
    state, direction, speed = Brain.decide("patrol", -1, 100, false, false)
    c:eq("near player triggers attack", state, "attack")
    c:eq("attack faces player", direction, 1)
    c:eq("attack crosses gaps at normal speed", speed, 45)
    state = Brain.decide("attack", 1, 150, false, false)
    c:eq("attack retains detection hysteresis", state, "attack")
    state = Brain.decide("attack", 1, 200, false, false)
    c:eq("far player restores patrol", state, "patrol")

    local patrol = Enemy.new(0.5, 100, platformWorld(), "owlet_monster")
    local dude = Enemy.new(0.5, 100, platformWorld())
    patrol:update(1/60, 1000)
    c:eq("Owlet moves left at platform edge", patrol.direction, -1)
    c:eq("Owlet patrol uses walk animation", patrol.anim:getState(), "walk")
    for _ = 1, 180 do
        patrol:update(1/60, 1000)
        dude:update(1/60, 1000)
    end
    c:truthy("Owlet patrol walks off left platform", patrol.x < -32)
    c:truthy("Owlet patrol falls under gravity", patrol.y > 132)
    c:falsy("falling Owlet is not grounded", patrol.grounded)
    c:truthy("Dude still stays above its platform", dude.y < 101)
    c:eq("Dude remains the default type", dude.kind, "dude_monster")

    local chase = Enemy.new(95.5, 100, platformWorld(), "owlet_monster")
    chase:update(1/60, 200)
    c:eq("Owlet enters chase at right cliff", chase.behaviorState, "attack")
    c:close("Owlet chases across right edge", chase.x, 96.25, 0.01)
    c:eq("Owlet chase uses run animation", chase.anim:getState(), "run")
    for _ = 1, 120 do chase:update(1/60, 200) end
    c:truthy("chasing Owlet leaves right platform", chase.x > 128)
    c:truthy("chasing Owlet falls", chase.y > 132)
    local box = chase:getContactBox()
    c:eq("Owlet contact width matches Dude", box.width, 20)
    c:eq("Owlet contact height matches Dude", box.height, 24)

    local wallWorld = platformWorld()
    wallWorld:add({}, 32, 64, 32, 68)
    local wallOwlet = Enemy.new(64, 100, wallWorld, "owlet_monster")
    wallOwlet:update(1/60, 1000)
    c:close("solid wall still blocks Owlet", wallOwlet.x, 64, 0.01)
    c:eq("patrolling Owlet turns at wall", wallOwlet.direction, 1)

    local points = Tilemap.getEnemySpawns({ layers = { spawn = { objects = {
        { name = "owlet_monster_spawn", shape = "point", x = 10, y = 20 },
        { name = "dude_monster_spawn", shape = "point", x = 50, y = 60 },
        { name = "owlet_monster_spawn", shape = "rectangle", x = 70, y = 80 },
        { name = "player_spawn", shape = "point", x = 90, y = 100 },
    } } } })
    c:eq("typed lookup ignores other objects", #points, 2)
    c:eq("typed lookup preserves Owlet order", points[1].kind, "owlet_monster")
    c:eq("typed lookup preserves Dude order", points[2].kind, "dude_monster")
    c:eq("typed lookup preserves coordinates", points[1].x, 10)
    c:eq("no spawn layer creates no enemies", #Tilemap.getEnemySpawns({ layers = {} }), 0)

    love.keypressed("r")
    local owlet = findOwlet()
    c:truthy("Tiled Owlet point creates enemy", owlet)
    if not owlet then return c:summary() end
    local spawnX, spawnY = owlet.x, owlet.y
    local player = gameValue("player")
    owlet.x, owlet.y, owlet.vx, owlet.vy = player.x, player.y, 0, 0
    owlet.world:update(owlet, owlet.x, owlet.y)
    love.update(0)
    c:eq("Owlet contact uses shared death screen", gameValue("gameState"), "died")
    c:eq("Owlet contact costs one life", gameValue("lives"), 2)
    love.update(1.9)
    c:eq("contact does not drain extra lives", gameValue("lives"), 2)
    love.update(0.2)
    owlet = findOwlet()
    c:eq("Owlet death respawns player", gameValue("gameState"), "playing")
    c:truthy("respawn restores Owlet", owlet)
    c:eq("respawn restores Owlet X", owlet and owlet.x, spawnX)
    c:eq("respawn restores Owlet Y", owlet and owlet.y, spawnY)

    -- Falling offstage removes the physics item without taking a player life.
    local fallen = owlet
    local world = gameValue("world")
    fallen.x, fallen.y = 800, gameValue("map").height * 32 + 64
    world:update(fallen, fallen.x, fallen.y)
    local beforeCount = #gameValue("enemies")
    love.update(0)
    c:eq("fallen enemy removed from active list", #gameValue("enemies"), beforeCount - 1)
    c:falsy("fallen enemy removed from physics", world:hasItem(fallen))
    c:eq("enemy falling does not cost player life", gameValue("lives"), 2)
    love.keypressed("r")
    c:truthy("reload restores fallen Owlet", findOwlet())
    local ok, err = pcall(love.draw)
    c:truthy("mixed enemy types render", ok, tostring(err))
    return c:summary()
end

return { run = run }
