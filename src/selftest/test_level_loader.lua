-- Real-map construction and lifecycle guards for the level-loader extraction.
local Runner = require("src.selftest.runner")
local Tilemap = require("src/tilemap")
local Display = require("src.display")
local Input = require("src.input")

local stages = {
    {name="1.1", path="assets/maps/level_1_1.lua"},
    {name="1.2", path="assets/maps/level_1_2.lua"},
    {name="1.3", path="assets/maps/level_1_3.lua"},
    {name="1.4", path="assets/maps/level_1_4.lua", isCastle=true},
    {name="2.1", path="assets/maps/level_2_1.lua"},
    {name="practice", path="assets/maps/powerup_demo.lua"},
}
local options = {cellSize=32, cameraScale=1}

local function state(name)
    for _, callback in ipairs({love.update,love.keypressed}) do
        for index=1,80 do
            local key,value=debug.getupvalue(callback,index)
            if not key then break end
            if key==name then return value end
        end
    end
    error("Missing main state "..name)
end

local function contains(list, item)
    for _,value in ipairs(list) do if value==item then return true end end
    return false
end

local function frames(c, capture)
    for _,stage in ipairs(stages) do
        love.load({stage.name=="practice" and "--powerup-demo" or "--level="..stage.name})
        Input.load()
        love.draw() -- No update: deterministic map, camera and animation state.
        local image=Display.getCanvas():newImageData()
        local path="Tests Results/level_loader_baseline_"..stage.name:gsub("%.","_")..".png"
        if capture then
            assert(not love.filesystem.getInfo("src/level_loader.lua"),
                "Capture only before extracting level construction")
            local png=image:encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/"..path,"wb"))
            file:write(png:getString());file:close()
            c:truthy("captured pre-loader frame "..stage.name,love.filesystem.getInfo(path))
        else
            local ok,expected=pcall(love.image.newImageData,path)
            c:truthy("pre-loader frame exists "..stage.name,ok,tostring(expected))
            if ok then
                c:truthy("same stage render after extraction "..stage.name,
                    image:getString()==expected:getString(),"pixel-for-pixel accepted frame")
            end
        end
    end
end

local function run(args)
    local c=Runner.checks("level_loader")
    local capture=false
    for _,arg in ipairs(args or {}) do
        if arg=="--capture-level-baseline" then capture=true end
    end
    Input.setTestMode(true)
    frames(c,capture)
    local loaded,Loader=pcall(require,"src.level_loader")
    c:truthy("level construction is an independent module",loaded,tostring(Loader))
    if loaded then
        for _,stage in ipairs(stages) do
            local level=Loader.load(stage,options)
            local raw=assert(love.filesystem.load(stage.path))()
            c:eq("authored map width "..stage.name,level.map.width,raw.width)
            c:eq("authored map height "..stage.name,level.map.height,raw.height)
            local x,y=Tilemap.getSpawn(level.map,"player_spawn")
            c:eq("authored player X "..stage.name,level.player.x,x)
            c:eq("authored player Y "..stage.name,level.player.y,y)
            c:truthy("player registered for collision "..stage.name,level.world:hasItem(level.player))
            c:eq("player uses returned world "..stage.name,level.player.world,level.world)
            c:eq("camera bounds width "..stage.name,level.camera.worldW,raw.width*raw.tilewidth)
            c:eq("camera bounds height "..stage.name,level.camera.worldH,raw.height*raw.tileheight)
            c:eq("fire bars from current map "..stage.name,#level.firebars,#Tilemap.getFirebarSpawns(level.map))
            c:eq("moving decks from current map "..stage.name,#level.movingPlatforms,#Tilemap.getMovingPlatformSpawns(level.map))
            c:eq("crushers from current map "..stage.name,#level.crushers,#Tilemap.getCrusherSpawns(level.map))
            c:eq("crumbling decks from current map "..stage.name,#level.crumblingPlatforms,#Tilemap.getCrumblingPlatformSpawns(level.map))
            for index,bar in ipairs(level.firebars) do
                c:truthy("fire pivot is solid "..stage.name.."/"..index,level.world:hasItem(bar.pivot))
                c:truthy("fire bar participates in damage "..stage.name.."/"..index,contains(level.hazards,bar))
            end
            for _,collection in ipairs({"movingPlatforms","crushers","crumblingPlatforms"}) do
                for index,object in ipairs(level[collection]) do
                    c:eq("world wiring "..stage.name.."/"..collection..index,object.world,level.world)
                    c:truthy("collider registered "..stage.name.."/"..collection..index,level.world:hasItem(object))
                    if collection=="crushers" then
                        c:truthy("crusher participates in damage "..stage.name..index,contains(level.hazards,object))
                    end
                end
            end
            local lavaCount=0
            if level.map.properties.theme=="castle" then
                c:truthy("castle background and lava constructed",level.castle)
                lavaCount=#level.castle.lava
                for index,pool in ipairs(level.castle.lava) do
                    c:truthy("lava participates in damage "..index,contains(level.hazards,pool))
                end
            else
                c:eq("ordinary map does not become a castle "..stage.name,level.castle,nil)
            end
            c:eq("all hazards preserved "..stage.name,#level.hazards,
                #Tilemap.getHazards(level.map)+#level.firebars+#level.crushers+lavaCount)
        end

        local first=Loader.load(stages[5],options)
        local second=Loader.load(stages[5],options)
        for _,key in ipairs({"map","world","player","camera","hazards","firebars",
            "movingPlatforms","crushers","crumblingPlatforms"}) do
            c:neq("reload gets fresh "..key,second[key],first[key])
        end
        c:falsy("first player never added to second world",second.world:hasItem(first.player))
        local configured=Loader.load(stages[1],{cellSize=64,cameraScale=2})
        c:eq("uses supplied collision cell size",configured.world.cellSize,64)
        c:eq("uses supplied camera scale",configured.camera.scale,2)

        -- Simulate a map without a spawn using a scoped reader substitution;
        -- leave real terrain/resources intact and restore the reader on errors.
        local originalSpawn=Tilemap.getSpawn
        Tilemap.getSpawn=function() return nil end
        local ok,fallback=pcall(Loader.load,stages[1],options)
        Tilemap.getSpawn=originalSpawn
        c:truthy("missing spawn still loads",ok,tostring(fallback))
        if ok then
            c:eq("fallback X preserves world midpoint",fallback.player.x,fallback.map.width*fallback.map.tilewidth/2)
            c:eq("fallback Y preserves four-tile height",fallback.player.y,fallback.map.tileheight*4)
        end

        love.load({"--level=1.1"});Input.load()
        love.update(0);love.update(0.26)
        local world,narrator=state("world"),state("narrator")
        local hero=state("player")
        hero:collectCherry();hero:collectCherry()
        local inventory=hero.inventory
        hero.y=400;world:update(hero,hero.x,hero.y)
        love.update(0)
        c:eq("ordinary death begins normal countdown",state("gameState"),"died")
        love.update(2.01)
        c:eq("respawn keeps original world",state("world"),world)
        c:eq("respawn keeps narrator history instance",state("narrator"),narrator)
        c:eq("delivered greeting not replayed on death",narrator.events[1].status,"done")
        c:eq("respawn preserves stored inventory object",state("player").inventory,inventory)
        c:eq("respawn preserves stored cherry",inventory:count("cherry"),1)
        c:eq("respawn ends active power",state("player").rockPowerTime,0)
        c:eq("death costs exactly one life",state("lives"),2)
        c:eq("death does not spend continue",state("retriesRemaining"),2)
        love.keypressed("r")
        c:neq("R builds new world",state("world"),world)
        c:neq("R builds fresh narrator",state("narrator"),narrator)
        c:eq("R resets greeting trigger",state("narrator").events[1].status,nil)
        c:eq("R preserves inventory object",state("player").inventory,inventory)
        c:eq("R does not refill lives",state("lives"),2)
        c:eq("R does not spend continue",state("retriesRemaining"),2)
    end
    love.load({"--level=1.1"})
    Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
