local Runner = require("src.selftest.runner")
local Tilemap = require("src.tilemap")
local Input = require("src/input")

local function state(name, replacement)
    for _, callback in ipairs({love.update,love.keypressed}) do
        for index=1,64 do
            local key,value=debug.getupvalue(callback,index)
            if not key then break end
            if key==name then
                if replacement~=nil then debug.setupvalue(callback,index,replacement) end
                return value
            end
        end
    end
    error("Missing main state " .. name)
end

local function place(x,y)
    local hero=state("player")
    hero.x,hero.y,hero.vx,hero.vy,hero.grounded=x,y,0,0,true
    hero.world:update(hero,x,y)
    return hero
end

local function run(args)
    local c=Runner.checks("level_1_3")
    love.load({"--level=1.3"})
    Input.setTestMode(true)
    Input.load()
    c:eq("direct launch selects 1.3",state("currentStage"),3)
    local map=state("map")
    c:eq("camera follows edited level width",state("camera").worldW,map.width*map.tilewidth)
    c:eq("simple level is 11 tiles tall",map.height,11)
    c:eq("all edited Tiled crushers loaded",#state("crushers"),#Tilemap.getCrusherSpawns(map))
    c:eq("all edited Tiled decks loaded",#state("crumblingPlatforms"),#Tilemap.getCrumblingPlatformSpawns(map))
    -- Test mechanics on a stable exported fixture; user level design may change
    -- freely without requiring its gaps, tuning or hazards to match this test.
    local function loadFixture()
        local stages=state("STAGES")
        local originalPath=stages[3].path
        stages[3].path="src/selftest/fixtures/new_hazards.lua"
        local ok,err=pcall(love.load,{"--level=1.3"})
        stages[3].path=originalPath
        if not ok then error(err) end
    end
    loadFixture()
    map=state("map")
    c:truthy("shared spike palette present",map.layers.obstacles)
    for _, ts in ipairs(map.tilesets) do c:falsy("runtime tileset embedded "..ts.name,ts.filename) end
    local points=Tilemap.getCrusherSpawns(map)
    table.sort(points,function(a,b) return a.x<b.x end) -- STI draw order can follow Y, not placement order.
    c:eq("template warning override resolves",points[1].properties.warning_delay,0.45)
    c:eq("template supplies fall speed",points[1].properties.fall_speed,420)
    local decks=Tilemap.getCrumblingPlatformSpawns(map)
    table.sort(decks,function(a,b) return a.x<b.x end)
    local firstDeckPoint=decks[1]
    c:eq("deck instance override resolves",firstDeckPoint.properties.crumble_delay,0.9)
    c:eq("deck template return delay resolves",decks[1].properties.respawn_delay,3)
    for _, obj in ipairs(map.layers.hazards.objects) do
        c:falsy("runtime hazard template detached "..obj.id,obj.template)
    end

    -- Shared readers also honor hidden points/layers and layer placement.
    local layer={type="objectgroup",x=10,y=20,objects={
        {name="falling_crusher",shape="point",x=3,y=4,properties={distance=96}},
        {name="falling_crusher",shape="point",x=0,y=0,visible=false},
        {name="crumbling_platform",shape="point",x=30,y=40},
    }}
    local fake={layers={layer}}
    local p=Tilemap.getCrusherSpawns(fake)
    c:eq("hidden crusher point ignored",#p,1)
    c:eq("crusher layer X is applied",p[1].x,13)
    c:eq("crusher layer Y is applied",p[1].y,24)
    c:eq("crumbling point reader works in another map",#Tilemap.getCrumblingPlatformSpawns(fake),1)
    layer.visible=false
    c:eq("hidden hazard layer ignored",#Tilemap.getCrusherSpawns(fake),0)

    local crusher=state("crushers")[1]
    place(crusher.x+12,256)
    for _=1,180 do
        love.update(1/120)
        if state("gameState")~="playing" then break end
    end
    c:eq("crusher triggers common death screen",state("gameState"),"died")
    c:eq("crusher removes exactly one life",state("lives"),2)
    love.update(1.9)
    c:eq("crusher uses two-second recovery",state("gameState"),"died")
    c:eq("waiting does not remove more lives",state("lives"),2)
    love.update(0.11)
    c:eq("crusher death returns to same level",state("currentStage"),3)
    c:eq("crusher resets to waiting on respawn",crusher.state,"idle")
    c:eq("crusher respawn restores height",crusher.y,crusher.startY)

    local deck=state("crumblingPlatforms")[1]
    for _,platform in ipairs(state("crumblingPlatforms")) do if platform.x<deck.x then deck=platform end end
    place(deck.x+8,deck.y-32)
    for _=1,180 do
        love.update(1/120)
        if state("gameState")~="playing" then break end
    end
    c:eq("crumbling deck over gap causes pit death",state("gameState"),"died")
    c:eq("pit after collapse removes one life",state("lives"),1)
    c:eq("collapsed deck is gone",deck.state,"gone")
    love.update(2.01)
    c:eq("respawn restores crumbling deck",deck.state,"ready")
    c:truthy("respawn restores deck collision",state("world"):hasItem(deck))

    place(crusher.x+12,256)
    for _=1,180 do
        love.update(1/120)
        if state("gameState")~="playing" then break end
    end
    c:eq("last life offers retry",state("gameState"),"retry_wait")
    love.update(3.01)
    love.keypressed("r")
    c:eq("retry grants three lives in 1.3",state("lives"),3)
    c:eq("retry keeps level 1.3",state("currentStage"),3)

    -- Exercise input and the finish boundary without prescribing a route through
    -- the user's editable layout (its width/encounters can change in Tiled).
    loadFixture()
    Input.load()
    Input.setTestMode(false)
    local originalKeyboard=love.keyboard.isDown
    love.keyboard.isDown=function(key)
        return key=="right" or key=="z"
    end
    local startX=state("player").x
    for _=1,30 do love.update(1/120) end
    love.keyboard.isDown=originalKeyboard
    c:truthy("real run input moves player",state("player").x>startX+40)
    Input.setTestMode(true)
    Input.load()
    place(map.width*map.tilewidth-70,100)
    love.update(0)
    c:eq("expanded level does not finish early",state("gameState"),"playing")
    place(map.width*map.tilewidth-64,100)
    love.update(0)
    c:eq("completion follows edited right edge",state("gameState"),"stage_finished")
    love.keypressed("r")
    c:eq("repeat stays in 1.3",state("currentStage"),3)
    c:eq("repeat rebuilds edited hazards",#state("crushers"),#Tilemap.getCrusherSpawns(state("map")))

    for _, arg in ipairs(args or {}) do
        if arg=="--preview" then
            local g=love.graphics
            local current=state("map")
            local previewW,previewH=current.width*current.tilewidth,current.height*current.tileheight
            local canvas=g.newCanvas(previewW,previewH)
            current:resize(previewW,previewH)
            g.push("all")
            g.setCanvas(canvas)
            g.clear(0.14,0.13,0.22,1)
            current:draw(0,0,1,1)
            for _, hazard in ipairs(state("crushers")) do hazard:draw() end
            for _, platform in ipairs(state("crumblingPlatforms")) do platform:draw() end
            state("player"):draw()
            g.setColor(1,1,1,1)
            g.print("1.3  |  Crusher practice",192,176)
            g.print("Crumbling bridge",640,240)
            g.print("Combined challenge",1248,176)
            g.print("Exit",previewW-108,240)
            g.pop()
            local png=canvas:newImageData():encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/Tests Results/level_1_3_preview.png","wb"))
            file:write(png:getString());file:close()
            current:resize(512,288)
        end
    end
    Input.setTestMode(false)
    Input.load()
    love.load({"--level=1.1"})
    return c:summary()
end

return {run=run}
