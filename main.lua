-- main.lua
-- Wires together the game modules and LÖVE callbacks.
-- It also owns the current game flow: lives, respawn, game over,
-- stage finish, and enemy spawning. Entity movement stays in src/entities/.

--UPPERCASE in the comments indicate main sections (REQUIRE, LOAD, etc)
-- ─── REQUIRE MODULES ─────────────────────────────────────────────────────────
-- in the folder src we will put all our modules.
-- "require" runs the target file once, caches it, and returns
-- whatever that file returned (usually a table of functions).

local Input     = require("src/input")
local Animation = require("src/animation")
local Enemy     = require("src/entities/enemy")
local Tilemap   = require("src/tilemap")
local Gameplay  = require("src/gameplay")
local Display   = require("src.display")
local Hud       = require("src.hud")
local LevelLoader = require("src.level_loader")
local CastleEncounter = require("src.castle_encounter")
local NarrativeMode = require("src.narrative.mode")
local NarrativeProgress = require("src.narrative.progress")
local Companion = require("src.entities.companion")
local StageSelect = require("src.stage_select")
local Cherry = require("src.entities.cherry")
local Rock = require("src.entities.rock")
local Music = require("src.audio.music")
local Narrator = require("src.narrator")
local music = Music.new(require("src.audio.config"))
local runningTests = false

-- Future modules will be uncommented as we build them:
-- local SceneManager = require("src/scene_manager")


-- ─── CONFIG ───────────────────────────────────────────────────────────────────
-- All in one place so it's easy to change.

local STAGES = {
    { name = "1.1", path = "assets/maps/level_1_1.lua" },
    { name = "1.2", path = "assets/maps/level_1_2.lua" },
    { name = "1.3", path = "assets/maps/level_1_3.lua" },
    { name = "1.4", path = "assets/maps/level_1_4.lua", isCastle = true },
    { name = "2.1", path = "assets/maps/level_2_1.lua" },
    { name = "2.2", path = "assets/maps/level_2_2.lua" },
    { name = "2.3", path = "assets/maps/level_2_3.lua" },
    { name = "2.4", path = "assets/maps/level_2_4.lua", isCastle = true },
    { name = "3.1", path = "assets/maps/level_3_1.lua" },
}
local CAMERA_SCALE        = 1        -- pixel-art zoom
local BUMP_CELL          = 32       -- bump world cell size (matches tile size)
local PIT_Y               = 350      -- y position threshold for falling into pit
local INITIAL_LIVES       = 3        -- starting lives
local INITIAL_RETRIES     = 2        -- shared across the whole run
local DEATH_DELAY         = 2.0      -- seconds to show "YOU DIED!" screen
local GAMEOVER_DELAY      = 3.0      -- seconds to show "GAME OVER!" screen
local STAGE_FINISH_DELAY  = 3.0      -- seconds to show ending / no more stages screen


-- ─── GLOBALS (initialized in love.load) ───────────────────────────────────────
local map
local world
local player
local camera
local enemies = {}
local hazards = {}
local firebars = {}
local movingPlatforms = {}
local crushers = {}
local crumblingPlatforms = {}
local castle
local castleEncounter
local stageSelector
local storyMode
-- The host consumes the preview outcome separately from the live run.
local previewResult
local narrativeProgress
local narrator

local lives        = INITIAL_LIVES
local retriesRemaining = INITIAL_RETRIES
local runActive = false
local currentStage = 1
local gameState    = "playing"   -- also stage_select, died, retry_wait, game_over, stage_finished, no_more_stages, ending
local stateTimer   = 0
local paused       = false
local cherries, rocks = {}, {}
local demoMode = false
local DEMO_STAGE = {name="Rock practice",path="assets/maps/powerup_demo.lua"}

local function stageDefinition()
    return demoMode and DEMO_STAGE or STAGES[currentStage]
end

local function resetPickups()
    cherries, rocks = {}, {}
    for _, point in ipairs(Tilemap.getCherrySpawns(map)) do
        cherries[#cherries+1] = Cherry.new(point.x,point.y)
    end
end

local function showStageSelector(endRun)
    if endRun then
        if player then player:resetPowerups() end
        map,world,player,camera=nil,nil,nil,nil
        enemies,hazards,firebars,movingPlatforms={},{},{},{}
        crushers,crumblingPlatforms,cherries,rocks={},{},{},{}
        castle=nil
        castleEncounter=nil
        narrator=nil
        runActive=false
        narrativeProgress=nil
        lives,retriesRemaining=INITIAL_LIVES,INITIAL_RETRIES
    end
    demoMode=false
    stageSelector=StageSelect.new(STAGES)
    stageSelector.selected=currentStage
    gameState,stateTimer,paused="stage_select",0,false
    Input.load()
    if not runningTests then music:start("stage_select") end
end


local function spawnEnemies()
    for _, e in ipairs(enemies) do
        if world and world:hasItem(e) then world:remove(e) end
    end
    enemies = {}

    for _, point in ipairs(Tilemap.getEnemySpawns(map)) do
        local enemy = Enemy.new(point.x, point.y, world, point.kind)
        -- Owlets must not walk off their platforms before the encounter is seen.
        enemy.activated = not map.properties.activate_enemies_on_view
            and point.kind ~= "owlet_monster" and not enemy.isBoss
        enemies[#enemies + 1] = enemy
    end
    castleEncounter=CastleEncounter.new(map,enemies)
end

-- ─── RESPAWN PLAYER ───────────────────────────────────────────────────────────
local function respawnPlayer()
    if castle then castle:reset() end
    for _, platform in ipairs(movingPlatforms) do platform:reset() end
    for _, platform in ipairs(crumblingPlatforms) do platform:reset() end
    for _, crusher in ipairs(crushers) do crusher:reset() end
    local spawnX, spawnY = Tilemap.getSpawn(map, "player_spawn")
    if not spawnX then
        spawnX, spawnY = map.width * map.tilewidth / 2, map.tileheight * 4
    end
    player.x = spawnX
    player.y = spawnY - (player.height-32)
    player.vx = 0
    player.vy = 0
    player.grounded = true
    player.anim:setState("idle")
    player:resetPowerups(true)
    world:update(player, player.x, player.y)

    spawnEnemies()
    resetPickups()
    for _, bar in ipairs(firebars) do bar:reset() end
    if narrator then narrator:respawn() end
end


-- ─── LOAD GAME ───────────────────────────────────────────────────────────────
-- All one-time initialization. Extracted so the test runner can pcall() it
-- and capture the exact error if it fails.

local function loadGame(stageIndex, startingLives, keepInventory, storyProgress)
    previewResult=nil
    if not runActive then
        retriesRemaining=INITIAL_RETRIES
        narrativeProgress=NarrativeProgress.new(nil)
        runActive=true
    end
    local carried = keepInventory and player and {
        inventory=player.inventory,
    }
    currentStage = stageIndex or currentStage
    local stage = assert(stageDefinition(), "Unknown level index")
    -- CRITICAL for pixel art: prevents blurring when we scale up.
    -- "nearest" keeps each pixel as a sharp square instead of interpolating.
    love.graphics.setDefaultFilter("nearest", "nearest")
    Display.load()

    -- Boot the input system (seeds its internal state tables)
    Input.load()

    local level = LevelLoader.load(stage, {cellSize=BUMP_CELL, cameraScale=CAMERA_SCALE})
    map, world = level.map, level.world
    hazards, castle = level.hazards, level.castle
    firebars, movingPlatforms = level.firebars, level.movingPlatforms
    crushers, crumblingPlatforms = level.crushers, level.crumblingPlatforms
    player, camera = level.player, level.camera
    player:setCompanion(Companion.forLevel(stage.name,storyProgress or narrativeProgress))
    camera:update(0,player.x+player.width/2,player.y+player.height/2)
    if carried then
        player.inventory = carried.inventory
    end

    -- Reset lives, stage, and state
    lives = startingLives or INITIAL_LIVES
    gameState = "playing"
    paused = false
    stateTimer = 0

    -- Spawn each enemy type placed in Tiled.
    spawnEnemies()
    resetPickups()
    narrator = Narrator.forLevel(stage.name)
    narrativeProgress.currentLevel=stage.name
    if not runningTests then music:start(StageSelect.isCastle(stage) and "castle" or "level") end
end


-- ─── TEST DISPATCHER ─────────────────────────────────────────────────────────
-- --test=input,animation,player,tilemap,bump,camera,full,enemy,gameplay,contact | --selftest (=full) | standalone

local function parseArgs(args)
    local req = {}
    for _, a in ipairs(args or {}) do
        -- --test=<name> or --test (implies full)
        local v = a:match("^%-%-test=?(.+)") or a:match("^%-%-selftest=?(.+)")
        if a == "--test" or a == "--selftest" then
            req[#req+1] = "full"
        elseif v and v ~= "" then
            for name in v:gmatch("[^,]+") do
                req[#req+1] = name
            end
        end
    end
    return req
end

local function runTestByName(name, args)
    local Runner = require("src.selftest.runner")
    local mod    = "src.selftest.test_" .. name
    local okMod, testMod = pcall(require, mod)
    if not okMod then
        return Runner.run(name, function()
            local c = Runner.checks(name)
            c:check("module loads", false, "cannot require " .. mod .. " : " .. tostring(testMod))
            return c:summary()
        end)
    end
    return Runner.run(name, function() return testMod.run(args) end)
end

local function runAllTests(requests, args)
    if #requests == 0 then return 0 end
    print(("[DISPATCHER] Tests requested: %s"):format(table.concat(requests, ", ")))
    local worst = 0
    for _, name in ipairs(requests) do
        local code = runTestByName(name, args)
        if code ~= 0 then worst = code end
    end
    return worst
end


-- ─── LOVE.LOAD ───────────────────────────────────────────────────────────────
-- In --test / --selftest mode, init is wrapped so a load error is
-- written to a report file and the process exits 1 (not silently blank).
-- Ordinary launches open the selector; --level bypasses it for direct testing.

function love.load(args)
    storyMode=nil
    previewResult=nil
    narrativeProgress=nil
    runActive=false
    lives,retriesRemaining=INITIAL_LIVES,INITIAL_RETRIES
    demoMode = false
    for _, argument in ipairs(args or {}) do
        if argument == "--export-editor-previews" then
            require("tools.export_editor_previews").run()
            love.event.quit(0)
            return
        end
    end
    local requests = parseArgs(args)
    local startStage
    for _, arg in ipairs(args or {}) do
        if arg == "--powerup-demo" then demoMode, startStage = true, 1 end
        local name = arg:match("^%-%-level=(.+)$")
        if name then
            local found
            for index, stage in ipairs(STAGES) do
                if stage.name == name then startStage, found = index, true; break end
            end
            assert(found, "Unknown level: " .. name)
        end
    end
    if #requests > 0 then
        runningTests = true
        music:stop()
        local ok, err = pcall(loadGame, startStage or 1)
        if not ok then
            local Runner = require("src.selftest.runner")
            Runner.run("load", function()
                local c = Runner.checks("load")
                c:check("loadGame succeeds", false, tostring(err) .. "\n" .. debug.traceback("", 2))
                return c:summary()
            end)
            runningTests = false
            love.event.quit(1)
            return
        end
        local exitCode = runAllTests(requests, args)
        runningTests = false
        love.event.quit(exitCode)
        return
    end

    if startStage then
        loadGame(startStage)
    else
        love.graphics.setDefaultFilter("nearest", "nearest")
        Display.load()
        Input.load()
        map, world, player, camera = nil, nil, nil, nil
        enemies, hazards, firebars, movingPlatforms = {}, {}, {}, {}
        crushers, crumblingPlatforms = {}, {}
        cherries, rocks = {}, {}
        castle = nil
        narrator = nil
        stageSelector = StageSelect.new(STAGES)
        gameState, stateTimer = "stage_select", 0
        paused = false
    end
    if not runningTests and not startStage then music:start("stage_select") end
end

function love.quit()
    music:stop()
end


-- ─── LOVE.UPDATE ─────────────────────────────────────────────────────────────
-- Runs every frame. dt = seconds since the last frame.
-- ALWAYS multiply movement/velocity by dt to stay frame-rate independent.

function love.update(dt)
    if storyMode then storyMode:update(dt); return end
    if gameState=="castle_fade" then
        stateTimer=stateTimer+dt
        if stateTimer>=0.95 then
            storyMode=NarrativeMode.open(castleEncounter:context(),"stage_finished")
            gameState="narrative"
            if not runningTests then music:stop() end
            Input.update()
        end
        return
    end
    if paused or gameState == "stage_select" then return end
    Input.update()    -- must be FIRST — all other systems read from input

    if gameState == "playing" then
        if castleEncounter and castleEncounter.boss.escaping and not castleEncounter.completed then
            if castleEncounter:update(dt) then
                narrator:update(0,{encounter=castleEncounter})
                Input.update()
            end
            camera:update(dt,castleEncounter.boss.x+16,castleEncounter.boss.y+16)
            return
        end
        local jumping = Input.isPressed("jump")
        local riding
        for _, platform in ipairs(movingPlatforms) do
            if platform:supports(player, jumping) then riding = platform; break end
        end
        for _, platform in ipairs(movingPlatforms) do
            platform:update(dt, platform == riding and player or nil, jumping)
        end
        for _, platform in ipairs(crumblingPlatforms) do platform:update(dt, player, jumping) end
        local shot = player:update(dt)
        if shot then rocks[#rocks+1] = Rock.new(shot.x,shot.y,shot.direction) end
        for _, cherry in ipairs(cherries) do cherry:update(dt, player) end
        for _, crusher in ipairs(crushers) do crusher:update(dt, player) end

        -- Use this frame's view so entering an encounter activates it immediately.
        camera:update(dt, player.x + player.width / 2, player.y + player.height / 2)
        local halfView = Display.WIDTH / (2 * camera.scale)

        -- Each enemy decides whether to patrol or pursue the player.
        for _, enemy in ipairs(enemies) do
            if enemy.dead or enemy.activated
                or (enemy.x + enemy.width > camera.x - halfView
                    and enemy.x < camera.x + halfView) then
                -- Latch once: an encountered Owlet still walks off cliffs,
                -- including if it later leaves the camera view.
                enemy.activated = true
                enemy:update(dt, player.x)
            end
        end

        -- Owlets can walk off platforms. Remove fallen enemies from physics;
        -- respawn or map reload recreates them from their original Tiled points.
        for index = #enemies, 1, -1 do
            local enemy = enemies[index]
            if enemy.finished or enemy.y > map.height * map.tileheight + enemy.height then
                if world:hasItem(enemy) then world:remove(enemy) end
                table.remove(enemies, index)
            end
        end

        -- Update map animations (animated tiles, etc.)
        map:update(dt)
        if castle then castle:update(dt) end
        for _, bar in ipairs(firebars) do bar:update(dt) end

        -- Resolve shots before harmful contact; defeated enemies cannot hurt Pink.
        for index=#rocks,1,-1 do
            rocks[index]:update(dt,world)
            if rocks[index].finished then table.remove(rocks,index) end
        end
        for index=#cherries,1,-1 do
            if cherries[index].finished then table.remove(cherries,index) end
        end

        -- The second rock starts retreat before contact or ordinary level completion.
        if castleEncounter and castleEncounter.boss.escaping and not castleEncounter.completed then
            rocks={}
            return
        end

        -- Stage finish wins if the player reaches the exit and an enemy together.
        -- Enemy contact and falling into a pit share the same death transition.
        local _, _, mapW, _ = Tilemap.getBounds(map)
        if castleEncounter and castleEncounter:followed(player,mapW) then
            gameState,stateTimer="castle_fade",0
            rocks={}
            return
        end
        local outcome = Gameplay.outcome(player, enemies, mapW, PIT_Y, hazards)
        if outcome=="finish" and castleEncounter then outcome=nil end
        if outcome == "finish" then
            gameState = "stage_finished"
            stateTimer = 0
        elseif outcome == "death" then
            player:resetPowerups(true)
            rocks = {}
            gameState, lives, stateTimer = Gameplay.loseLife(
                gameState, lives, stateTimer, DEATH_DELAY, GAMEOVER_DELAY,retriesRemaining)
        end
        if gameState=="playing" and narrator then
            narrator:update(dt, {
                player=player, enemies=enemies,encounter=castleEncounter,
                view={x=camera.x-halfView, y=camera.y-Display.HEIGHT/(2*camera.scale),
                    width=Display.WIDTH/camera.scale, height=Display.HEIGHT/camera.scale},
            })
        end

    elseif gameState == "died" or gameState == "game_over" then
        local shouldRespawn
        gameState, lives, stateTimer, shouldRespawn = Gameplay.advanceDeath(
            gameState, lives, stateTimer, dt, INITIAL_LIVES)
        if gameState=="stage_select" then showStageSelector(true)
        elseif shouldRespawn then respawnPlayer() end

    elseif gameState == "no_more_stages" then
        stateTimer = stateTimer - dt
        if stateTimer <= 0 then
            love.event.quit()
        end

    elseif gameState == "ending" then
        stateTimer = stateTimer - dt
        if stateTimer <= 0 then
            love.event.quit()
        end
    end
end


-- ─── LOVE.KEYPRESSED ─────────────────────────────────────────────────────────
-- R reloads/repeats without restoring the run budget; at retry_wait it spends
-- one retry for three lives. Q at that prompt ends the run via Game Over.
-- C/F continue/quit and S returns to stage selection on stage clear.

local function previewStory()
    previewResult=nil
    storyMode=NarrativeMode.preview(gameState)
    gameState="narrative"
    if not runningTests then music:stop() end
end

function love.keypressed(key, scancode, isrepeat)
    local k = key:lower()
    if gameState=="castle_fade" then
        if k=="r" and not isrepeat then loadGame(currentStage,lives,true) end
        return
    end
    if storyMode then
        local close,reloaded=storyMode:keypressed(k,isrepeat)
        if reloaded then storyMode=reloaded end
        if close then
            local result=storyMode:takeResult()
            if not storyMode.isPreview and result then
                local destination
                for index,stage in ipairs(STAGES) do
                    if stage.name==result.nextLevelId then destination=index; break end
                end
                assert(destination,"Unknown story destination: "..tostring(result.nextLevelId))
                local decisions=storyMode.session.progress
                loadGame(destination,lives,true,decisions)
                narrativeProgress=decisions
                narrativeProgress.currentLevel=stageDefinition().name
            elseif not storyMode.isPreview then
                -- Cancelling the encounter returns outside the opening to allow another attempt.
                gameState="playing"
                player.x,player.y=castleEncounter.exit.x-96,castleEncounter.exit.y
                player.vx,player.vy=0,0
                world:update(player,player.x,player.y)
                camera:update(0,player.x+player.width/2,player.y+player.height/2)
            else
                previewResult=result
                gameState=storyMode.returnState
            end
            storyMode=nil
            Input.update()
            if not runningTests then
                local track="stage_select"
                if gameState=="playing" then
                    track=StageSelect.isCastle(stageDefinition()) and "castle" or "level"
                end
                music:start(track)
            end
        end
        return
    end
    if gameState=="game_over" then return end
    if gameState=="retry_wait" then
        if not isrepeat and k=="r" and retriesRemaining>0 then
            retriesRemaining=retriesRemaining-1
            loadGame(currentStage,INITIAL_LIVES,true)
        elseif not isrepeat and k=="q" then
            gameState,stateTimer="game_over",GAMEOVER_DELAY
        end
        return
    end
    if gameState=="died" then return end
    if gameState=="playing" and castleEncounter and castleEncounter.boss.escaping
        and not castleEncounter.completed
        and k~="r" then return end
    if k == "tab" then
        if gameState == "playing" and not isrepeat then
            paused = not paused
            -- Absorb action keys held/pressed during pause so resuming cannot
            -- create an unintended jump. Movement continues on the next frame.
            if not paused then Input.update() end
        end
        return
    end
    if paused then
        if k == "a" and not isrepeat then player:activateStoredCherry() end
        return
    end
    if gameState=="playing" and k=="v" and not isrepeat then
        previewStory()
        return
    end
    if k == "a" and gameState == "playing" then
        if not isrepeat then player:activateStoredCherry() end
        return
    end
    if gameState == "stage_select" then
        local selected = stageSelector:keypressed(k)
        if selected=="story" then
            if not isrepeat then previewStory() end
            return
        end
        if selected then
            loadGame(selected, runActive and lives or INITIAL_LIVES, runActive)
            -- Seed held keys so confirming with X does not trigger a jump
            -- on the first gameplay frame. Z may still be held to run.
            Input.update()
        end
        return
    end
    if k == "r" then
        if isrepeat then return end
        if gameState == "stage_finished" then
            print("[GAME] Repeating level...")
        else
            print("[GAME] Reloading level from disk...")
        end
        loadGame(currentStage,lives,true)
    elseif gameState == "stage_finished" then
        if k == "c" then
            if not demoMode and STAGES[currentStage + 1] then
                loadGame(currentStage + 1, lives, true)
            else
                gameState = "no_more_stages"
                stateTimer = STAGE_FINISH_DELAY
            end
        elseif k == "s" then
            showStageSelector(false)
        elseif k == "f" then
            gameState = "ending"
            stateTimer = STAGE_FINISH_DELAY
        end
    end
end


-- ─── LOVE.DRAW ───────────────────────────────────────────────────────────────
-- Runs every frame after update. Drawing only — no logic here.

local function drawGame()
    if storyMode then return storyMode:draw() end
    if gameState == "stage_select" then
        stageSelector:draw()
        return
    end
    -- STI draw(tx, ty, sx): world point (wx, wy) -> screen ((wx + tx) * sx, (wy + ty) * sy).
    -- We want camera center (camera.x, camera.y) at screen center.
    -- So tx = screenW/2/scale - camera.x
    local tx = Display.WIDTH / (2 * camera.scale) - camera.x
    local ty = Display.HEIGHT / (2 * camera.scale) - camera.y

    -- Draw map
    if castle then
        love.graphics.push("all")
        love.graphics.translate(Display.WIDTH/2,Display.HEIGHT/2)
        love.graphics.scale(camera.scale)
        love.graphics.translate(-camera.x,-camera.y)
        castle:drawBackground()
        love.graphics.pop()
    end
    map:draw(tx, ty, camera.scale)

    -- Draw player & enemies with SAME transform
    love.graphics.push()
    love.graphics.translate(Display.WIDTH / 2, Display.HEIGHT / 2)
    love.graphics.scale(camera.scale)
    love.graphics.translate(-camera.x, -camera.y)
    if castle then castle:drawGround();castle:drawLava() end
    if castleEncounter then castleEncounter:draw() end
    for _, bar in ipairs(firebars) do bar:draw() end
    for _, platform in ipairs(movingPlatforms) do platform:draw() end
    for _, platform in ipairs(crumblingPlatforms) do platform:draw() end
    for _, crusher in ipairs(crushers) do crusher:draw() end
    for _, cherry in ipairs(cherries) do cherry:draw() end
    for _, rock in ipairs(rocks) do rock:draw() end
    player:draw()
    for _, enemy in ipairs(enemies) do
        enemy:draw()
    end
    love.graphics.pop()

    Hud.draw({
        stageName = stageDefinition().name,
        lives = lives,
        continues = retriesRemaining,
        rockPowerTime = player.rockPowerTime,
        cameraX = camera.x,
        cameraY = camera.y,
    })

    if gameState=="playing" and not paused and narrator then narrator:draw() end

    -- Overlay screens (Death / Game Over / Stage Clear / Ending)
    local screenW = Display.WIDTH
    local screenH = Display.HEIGHT
    local font    = love.graphics.getFont()

    if gameState == "died" then
        love.graphics.setColor(0, 0, 0, 0.75)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        love.graphics.setColor(1, 0.3, 0.3, 1)
        local t1 = "YOU DIED!"
        love.graphics.print(t1, math.floor((screenW - font:getWidth(t1)) / 2), math.floor(screenH / 2 - 30))

        love.graphics.setColor(1, 1, 1, 1)
        local t2 = ("You have %d %s left"):format(lives, lives == 1 and "life" or "lives")
        love.graphics.print(t2, math.floor((screenW - font:getWidth(t2)) / 2), math.floor(screenH / 2))

        local t3 = ("Restarting stage in %d..."):format(math.ceil(stateTimer))
        love.graphics.setColor(0.8, 0.8, 0.8, 1)
        love.graphics.print(t3, math.floor((screenW - font:getWidth(t3)) / 2), math.floor(screenH / 2 + 30))
        love.graphics.setColor(1, 1, 1, 1)

    elseif gameState == "retry_wait" then
        love.graphics.setColor(0,0,0,0.88)
        love.graphics.rectangle("fill",0,0,screenW,screenH)
        love.graphics.setColor(1,1,1,1)
        local heading="Out of lives"
        love.graphics.print(heading,math.floor((screenW-font:getWidth(heading)*2)/2),screenH/2-66,0,2,2)
        love.graphics.printf(("Retries remaining: %d"):format(retriesRemaining),0,screenH/2-12,screenW,"center")
        love.graphics.printf("press r for retry",0,screenH/2+13,screenW,"center")
        love.graphics.printf("q to quit",0,screenH/2+36,screenW,"center")
    elseif gameState == "game_over" then
        love.graphics.setColor(0, 0, 0, 0.88)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        love.graphics.setColor(1, 1, 1, 1)
        local t1,scale = "Game Over",3
        love.graphics.print(t1,math.floor((screenW-font:getWidth(t1)*scale)/2),
            math.floor((screenH-font:getHeight()*scale)/2),0,scale,scale)
        love.graphics.setColor(1, 1, 1, 1)

    elseif gameState == "stage_finished" then
        love.graphics.setColor(0, 0, 0, 0.82)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        love.graphics.setColor(1, 0.85, 0.2, 1)
        local t1 = ("Stage %s complete!"):format(stageDefinition().name)
        love.graphics.print(t1, math.floor((screenW - font:getWidth(t1)) / 2), math.floor(screenH / 2 - 20))

        love.graphics.setColor(1, 1, 1, 1)
        local t2 = "C: Continue    R: Repeat level    F: Quit"
        love.graphics.print(t2, math.floor((screenW - font:getWidth(t2)) / 2), math.floor(screenH / 2 + 15))
        local t3 = "S: Stage selector"
        love.graphics.print(t3, math.floor((screenW - font:getWidth(t3)) / 2), math.floor(screenH / 2 + 40))

    elseif gameState == "no_more_stages" then
        love.graphics.setColor(0, 0, 0, 0.88)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        love.graphics.setColor(1, 0.85, 0.2, 1)
        local t1 = "Sorry, no more Stages available!"
        love.graphics.print(t1, math.floor((screenW - font:getWidth(t1)) / 2), math.floor(screenH / 2 - 20))

        love.graphics.setColor(0.8, 0.8, 0.8, 1)
        local t2 = ("Stopping game in %d..."):format(math.ceil(stateTimer))
        love.graphics.print(t2, math.floor((screenW - font:getWidth(t2)) / 2), math.floor(screenH / 2 + 15))
        love.graphics.setColor(1, 1, 1, 1)

    elseif gameState == "ending" then
        love.graphics.setColor(0, 0, 0, 0.88)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        love.graphics.setColor(0.3, 0.8, 1, 1)
        local t1 = "Ending..."
        love.graphics.print(t1, math.floor((screenW - font:getWidth(t1)) / 2), math.floor(screenH / 2 - 20))

        love.graphics.setColor(0.8, 0.8, 0.8, 1)
        local t2 = ("Stopping game in %d..."):format(math.ceil(stateTimer))
        love.graphics.print(t2, math.floor((screenW - font:getWidth(t2)) / 2), math.floor(screenH / 2 + 15))
        love.graphics.setColor(1, 1, 1, 1)
    end
end

function love.draw()
    Display.render(function()
        drawGame()
        if gameState=="castle_fade" then
            local g=love.graphics
            g.push("all")
            g.setColor(0,0,0,math.min(1,stateTimer/0.8))
            g.rectangle("fill",0,0,Display.WIDTH,Display.HEIGHT)
            g.pop()
        end
        if paused then
            local g = love.graphics
            local label, scale = "PAUSED", 2
            local width, height = g.getFont():getWidth(label)*scale, g.getFont():getHeight()*scale
            local x, y = math.floor((Display.WIDTH-width)/2), math.floor((Display.HEIGHT-height)/2)
            g.push("all")
            g.setColor(0,0,0,0.75)
            g.rectangle("fill",x-10,y-6,width+20,height+12)
            g.setColor(1,1,1,1)
            g.print(label,x,y,0,scale,scale)
            -- Inventory sits below the existing centered pause label.
            g.setColor(0,0,0,0.88)
            g.rectangle("fill",120,183,272,92)
            g.setColor(1,1,1,1)
            g.printf("INVENTORY",120,190,272,"center")
            Cherry.drawIcon(184,199)
            g.print(("Cherries: %d"):format(player.inventory:count("cherry")),220,209)
            local instruction = player.inventory:count("cherry")>0 and "A: use cherry (30s rock power)" or "No stored cherries"
            g.printf(instruction,120,229,272,"center")
            g.printf("Tab: resume",120,251,272,"center")
            g.pop()
        end
    end)
end
