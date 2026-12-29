local Runner=require("src.selftest.runner")
local Tilemap=require("src.tilemap")
local Gameplay=require("src.gameplay")
local Input=require("src/input")

local function state(name,replacement)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for index=1,64 do
            local key,value=debug.getupvalue(callback,index)
            if not key then break end
            if key==name then
                if replacement~=nil then debug.setupvalue(callback,index,replacement) end
                return value
            end
        end
    end
    error("Missing main state "..name)
end

local function place(x,y)
    local hero=state("player")
    hero.x,hero.y,hero.vx,hero.vy,hero.grounded=x,y,0,0,true
    hero.world:update(hero,x,y)
    return hero
end

local function run(args)
    local c=Runner.checks("castle")
    love.load({"--level=1.4"})
    Input.setTestMode(true);Input.load()
    local map=state("map")
    local castle=state("castle")
    c:eq("castle registered as fourth level",state("currentStage"),4)
    c:eq("castle theme survives Tiled export",map.properties.theme,"castle")
    c:eq("castle width",map.width,128)
    c:eq("castle fits current map height",map.height,11)
    c:truthy("procedural castle created",castle)
    c:truthy("brick geometry loaded",#castle.tiles>0)
    c:eq("three lava gaps",#castle.lava,3)
    -- Encounter counts are editable level design. Both enemy kinds are checked
    -- below; exact loader counts belong to the stable export-fixture tests.
    c:truthy("castle contains mapped enemies",#state("enemies")>=2)
    c:truthy("castle contains painted spikes",#Tilemap.getHazards(map)>0)
    c:truthy("castle contains fire bars",#state("firebars")>0)
    c:eq("moving platform included",#state("movingPlatforms"),1)
    c:eq("two falling crushers",#state("crushers"),2)
    c:eq("five crumbling decks",#state("crumblingPlatforms"),5)
    local enemyKinds={}
    for _,enemy in ipairs(state("enemies")) do enemyKinds[enemy.kind]=true end
    c:truthy("Dude behavior reused",enemyKinds.dude_monster)
    c:truthy("Owlet behavior reused",enemyKinds.owlet_monster)
    for _,ts in ipairs(map.tilesets) do c:falsy("tileset embedded "..ts.name,ts.filename) end
    for _,obj in ipairs(map.layers.hazards.objects) do c:falsy("template detached "..obj.id,obj.template) end
    local first=castle.lava[1]
    for _,pool in ipairs(castle.lava) do
        c:eq("lava surface is visible damage boundary",pool.y,320)
        c:eq("lava contact removes a life",Gameplay.outcome(
            {x=pool.x+8,y=pool.y-16,width=32,height=32},{},4096,350,{pool}),"death")
        c:eq("jumping above lava is safe",Gameplay.outcome(
            {x=pool.x+8,y=pool.y-33,width=32,height=32},{},4096,350,{pool}),nil)
    end
    c:eq("safe starting position",Gameplay.outcome(state("player"),state("enemies"),4096,350,state("hazards")),nil)
    place(first.x+12,first.y-16)
    love.update(0)
    c:eq("actual lava opens death screen",state("gameState"),"died")
    c:eq("actual lava costs one life",state("lives"),2)
    love.update(2.01)
    c:eq("lava death respawns in castle",state("currentStage"),4)
    c:eq("castle respawn resumes play",state("gameState"),"playing")
    c:eq("lava animation resets with respawn",castle.time,0)
    c:eq("moving deck resets with respawn",state("movingPlatforms")[1].phase,0)
    c:eq("crusher resets with respawn",state("crushers")[1].state,"idle")
    state("lives",1)
    place(first.x+12,first.y-16);love.update(0)
    c:eq("last life in lava offers retry",state("gameState"),"retry_wait")
    love.update(3.01)
    love.keypressed("r")
    c:eq("castle retry grants lives",state("lives"),3)
    c:eq("castle retry keeps level",state("currentStage"),4)

    local function preview(name,x,y)
        place(x,y)
        state("camera"):update(0,x+16,y+16)
        c:truthy("castle scene renders "..name,pcall(love.draw))
        for _,arg in ipairs(args or {}) do
            if arg=="--preview" then
                local png=require("src.display").getCanvas():newImageData():encode("png")
                local file=assert(io.open(love.filesystem.getSource().."/Tests Results/castle_"..name.."_preview.png","wb"))
                file:write(png:getString());file:close()
            end
        end
    end
    preview("bridge",580,256)
    preview("stepping_stones",2580,256)
    -- Pixel checks: the procedural lava/brickwork must reach the final frame.
    local image=require("src.display").getCanvas():newImageData()
    local sx,sy=state("camera"):worldToScreen(2640,330)
    local r,g,b=image:getPixel(math.floor(sx),math.floor(sy))
    c:truthy("lava renders red",r>0.6 and g<0.35 and b<0.1)
    local bx,by=state("camera"):worldToScreen(2580,80)
    local br,bg,bb=image:getPixel(math.floor(bx),math.floor(by))
    c:truthy("castle ceiling renders grey bricks",br>0.1 and math.abs(br-bg)<0.1 and bb>0.1)

    place(4096-64,192);love.update(0)
    c:eq("castle completion works",state("gameState"),"stage_finished")
    love.keypressed("s")
    c:eq("castle can return to selector",state("gameState"),"stage_select")
    c:eq("return highlights castle card",state("stageSelector").selected,4)
    love.keypressed("x")
    c:eq("castle can restart from red card",state("currentStage"),4)
    love.keypressed("r")
    c:eq("castle repeat restores lives",state("lives"),3)
    love.load({"--level=1.1"})
    c:eq("castle theme clears on ordinary level",state("castle"),nil)
    Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
