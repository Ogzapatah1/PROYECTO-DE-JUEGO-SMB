local Runner=require("src.selftest.runner")
local Input=require("src/input")
local function state(name,replacement)
    for _,fn in ipairs({love.update,love.keypressed}) do
        for i=1,80 do
            local key,value=debug.getupvalue(fn,i)
            if not key then break end
            if key==name then
                if replacement~=nil then debug.setupvalue(fn,i,replacement) end
                return value
            end
        end
    end
    error("Missing state "..name)
end
local function place(x,y)
    local hero=state("player")
    hero.x,hero.y,hero.vx,hero.vy=x,y,0,0
    hero.world:update(hero,x,y)
end
local function run(args)
    local c=Runner.checks("narrative_slice")
    Input.setTestMode(true)
    for _,route in ipairs({"ignore","decline","rescue"}) do
        love.load({"--level=2.4"})
        state("lives",2)
        state("retriesRemaining",1)
        local inventory=state("player").inventory
        inventory:add("cherry")
        inventory:add("cherry")
        local boss=state("enemies")[1]
        boss:takeHit()
        boss:takeHit()
        love.update(3)
        place(state("castleEncounter").exit.x,256)
        love.update(0)
        love.update(1)
        c:eq(route.." enters actual story",state("gameState"),"narrative")
        for _=1,70 do
            local mode=state("storyMode")
            if not mode then break end
            mode:update(10)
            if mode.session.phase=="choice" then
                local skip=route=="ignore" and mode.session.sceneId=="chamber"
                    or route=="decline" and mode.session.sceneId=="revelation"
                if skip then love.keypressed("down") end
            end
            love.keypressed("space")
        end
        c:eq(route.." loads 3.1",state("currentStage"),9)
        c:eq(route.." resumes play",state("gameState"),"playing")
        c:eq(route.." carries lives",state("lives"),2)
        c:eq(route.." carries continues",state("retriesRemaining"),1)
        c:eq(route.." carries inventory object",state("player").inventory,inventory)
        c:eq(route.." keeps stored cherries",inventory:count("cherry"),2)
        local progress=state("narrativeProgress")
        c:eq(route.." updates destination",progress.currentLevel,"3.1")
        c:truthy(route.." resolves castle",progress.decisions.castleEncounterResolved)
        c:eq(route.." remembers listening",progress.decisions.listenedToCreature,route~="ignore")
        c:eq(route.." remembers rescue",progress.decisions.rescuedCastleBoss,route=="rescue")
        c:eq(route.." remembers thorn contact",progress.decisions.touchedMutationObject,route=="rescue")
        c:eq(route.." preserves vehicle eligibility",progress.unlockedFeatures.castleCompanion,route=="rescue")
        c:eq(route.." closes story mode",state("storyMode"),nil)
        c:eq(route.." clears preview result",state("previewResult"),nil)
        c:eq(route.." safe stage has no hazards",#state("hazards"),0)
        c:eq(route.." ordinary enemies only",#state("enemies"),7)
        c:eq(route.." fourteen authored cherries",#state("cherries"),14)
        c:eq(route.." mounts only after rescue",state("player").companion~=nil,route=="rescue")
        love.update(0)
        c:truthy(route.." stage renders",pcall(love.draw))
        if route=="rescue" then
            for _,arg in ipairs(args or {}) do
                if arg=="--preview" then
                    local f=assert(io.open(love.filesystem.getSource().."/Tests Results/level_3_1_opening.png","wb"))
                    f:write(require("src.display").getCanvas():newImageData():encode("png"):getString())
                    f:close()
                end
            end
        end
        love.keypressed("r")
        c:eq(route.." R preserves choices",state("narrativeProgress"),progress)
        c:eq(route.." R restores mount eligibility",state("player").companion~=nil,route=="rescue")
        place(64,351)
        love.update(0)
        love.update(2.01)
        c:eq(route.." death preserves choices",state("narrativeProgress"),progress)
        c:eq(route.." death preserves inventory",state("player").inventory,inventory)
        c:eq(route.." death restores correct mount",state("player").companion~=nil,route=="rescue")
        c:eq(route.." respawns on ground",state("player").y+state("player").height,288)
        love.keypressed("v")
        love.keypressed("escape")
        c:eq(route.." preview keeps actual choices",state("narrativeProgress"),progress)
        place(state("map").width*32-64,100)
        love.update(0)
        c:eq(route.." can finish on foot",state("gameState"),"stage_finished")
    end
    love.load({"--level=3.1"})
    c:falsy("direct launch starts without rescue",state("narrativeProgress").unlockedFeatures.castleCompanion)
    c:falsy("new run clears old choices",state("narrativeProgress").decisions.castleEncounterResolved)
    love.load({"--level=2.4"})
    local boss=state("enemies")[1]
    boss:takeHit()
    boss:takeHit()
    love.update(3)
    place(state("castleEncounter").exit.x,256)
    love.update(0)
    love.update(1)
    love.keypressed("escape")
    c:eq("cancel returns to 2.4 pursuit",state("currentStage"),8)
    c:eq("cancel resumes play",state("gameState"),"playing")
    c:falsy("cancel does not commit choices",state("narrativeProgress").decisions.castleEncounterResolved)
    love.update(0)
    c:eq("cancel returns outside fade trigger",state("gameState"),"playing")
    love.load({"--level=1.1"})
    Input.setTestMode(false)
    Input.load()
    return c:summary()
end
return {run=run}
