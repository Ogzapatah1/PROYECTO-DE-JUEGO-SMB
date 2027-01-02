local Runner=require("src.selftest.runner")
local Input=require("src/input")
local Rock=require("src.entities.rock")
local function state(name)
    for _,fn in ipairs({love.update,love.keypressed}) do
        for i=1,80 do
            local key,value=debug.getupvalue(fn,i)
            if not key then break end
            if key==name then return value end
        end
    end
    error("Missing state "..name)
end

local function run(args)
    local c=Runner.checks("castle_escape")
    Input.setTestMode(true)
    love.load({"--level=2.4"})
    Input.load()
    c:eq("2.4 registered as eighth stage",state("currentStage"),8)
    c:truthy("castle art active",state("castle"))
    c:eq("one focused boss encounter",#state("enemies"),1)
    c:eq("safe arena has no hazards",#state("hazards"),0)
    c:eq("three cherries before fight",#state("cherries"),3)
    local function place(hero,x,y)
        hero.x,hero.y=x,y
        state("world"):update(hero,x,y)
    end
    local function shoot(boss)
        table.insert(state("rocks"),Rock.new(boss.x-24,boss.y+8,1))
    end
    local function snapshot(name)
        love.draw()
        for _,arg in ipairs(args or {}) do
            if arg=="--preview" then
                local file=assert(io.open(love.filesystem.getSource().."/Tests Results/"..name..".png","wb"))
                file:write(require("src.display").getCanvas():newImageData():encode("png"):getString())
                file:close()
            end
        end
    end
    local boss=state("enemies")[1]
    local hero=state("player")
    c:eq("starts with five health",boss.health,5)
    c:eq("only this boss escapes at three",boss.escapeHealth,3)
    place(hero,544,256)
    love.update(0)
    hero:collectCherry()
    snapshot("level_2_4_arena")
    shoot(boss)
    love.update(0.1)
    c:eq("first actual rock leaves four health",boss.health,4)
    c:falsy("first rock keeps fight active",boss.escaping)
    shoot(boss)
    shoot(boss)
    love.update(0.1)
    c:eq("second rock leaves exactly three health",boss.health,3)
    c:truthy("second rock starts escape",boss.escaping)
    c:falsy("escape is alive",boss.dead)
    c:falsy("escape removes harmful collider",state("world"):hasItem(boss))
    c:falsy("further hits rejected",boss:takeHit())
    c:eq("extra shot cannot lower health",boss.health,3)
    c:eq("shots cleared on escape",#state("rocks"),0)
    local x,y,power=hero.x,hero.y,hero.rockPowerTime
    love.keypressed("tab")
    love.keypressed("v")
    c:falsy("escape cannot pause mid-retreat",state("paused"))
    c:eq("escape keeps platformer mode",state("gameState"),"playing")
    local start=boss.x
    love.update(0.5)
    c:truthy("boss retreats right",boss.x>start)
    c:eq("player waits during escape",hero.x,x)
    c:eq("player height frozen",hero.y,y)
    c:eq("power timer frozen during escape",hero.rockPowerTime,power)
    snapshot("level_2_4_escape")
    love.update(3)
    c:eq("escape returns to gameplay",state("gameState"),"playing")
    c:truthy("escape completed",state("castleEncounter").completed)
    c:eq("boss reaches authored opening",boss.x,state("castleEncounter").exit.x)
    c:eq("boss fades away",boss.escapeAlpha,0)
    c:eq("escaped boss keeps three health",boss.health,3)
    c:eq("narrator urges pursuit",state("narrator").active.definition.text,
        "He escaped, follow him to finish him!")
    Input.force("move_right",true)
    love.update(0.1)
    Input.force("move_right",false)
    c:truthy("player can move after escape",hero.x>x)
    snapshot("level_2_4_follow")
    c:eq("story waits for pursuit",state("storyMode"),nil)
    place(hero,state("castleEncounter").exit.x-24,256)
    love.update(0)
    c:eq("opening triggers fade",state("gameState"),"castle_fade")
    local fadeX=hero.x
    love.keypressed("tab")
    love.keypressed("v")
    love.update(0.4)
    c:eq("player frozen during fade",hero.x,fadeX)
    c:falsy("fade cannot be paused",state("paused"))
    c:eq("story waits until black",state("storyMode"),nil)
    snapshot("level_2_4_fade")
    love.update(0.42)
    love.draw()
    local black=require("src.display").getCanvas():newImageData()
    local red,green,blue=black:getPixel(256,144)
    c:eq("fade reaches full black",red+green+blue,0)
    love.update(0.14)
    c:eq("story starts automatically",state("gameState"),"narrative")
    local mode=state("storyMode")
    c:eq("story receives actual hit count",mode.session.context.successfulHits,2)
    c:truthy("story receives escaped boss",mode.session.context.bossEscaped)
    c:eq("story receives source level",mode.session.context.sourceLevelId,"2.4")
    c:falsy("automatic story is not a preview",mode.isPreview)
    local context=mode.session.context
    love.keypressed("r")
    c:eq("story reload keeps real encounter",state("storyMode").session.context,context)
    for _=1,60 do
        mode=state("storyMode")
        if not mode then break end
        mode:update(10)
        love.keypressed("space")
    end
    c:eq("rescue story resumes platformer",state("gameState"),"playing")
    c:eq("rescue story loads 3.1",state("currentStage"),9)
    c:truthy("actual story keeps rescue decision",state("narrativeProgress").decisions.rescuedCastleBoss)
    love.load({"--level=2.4"})
    love.keypressed("r")
    c:eq("R replays test",state("gameState"),"playing")
    c:eq("R restores five health",state("enemies")[1].health,5)
    c:falsy("R clears retreat",state("enemies")[1].escaping)
    state("enemies")[1]:takeHit()
    state("enemies")[1]:takeHit()
    love.update(0.1)
    love.keypressed("r")
    c:eq("R also works during retreat",state("enemies")[1].health,5)
    boss=state("enemies")[1]
    boss:takeHit()
    hero=state("player")
    place(hero,64,351)
    love.update(0)
    c:eq("ordinary death still works",state("gameState"),"died")
    love.update(2.01)
    c:eq("death resets boss health",state("enemies")[1].health,5)
    c:eq("death restores escape threshold",state("enemies")[1].escapeHealth,3)
    c:falsy("death resets encounter",state("castleEncounter").elapsed)
    hero=state("player")
    place(hero,state("map").width*32-64,256)
    love.update(0)
    c:eq("walking past cannot finish fight",state("gameState"),"playing")
    boss=state("enemies")[1]
    boss:takeHit()
    boss:takeHit()
    love.update(3)
    love.update(0)
    c:eq("stage end also triggers fade after escape",state("gameState"),"castle_fade")
    love.keypressed("r")
    c:eq("R cancels fade and resets fight",state("enemies")[1].health,5)
    c:eq("R clears fade state",state("gameState"),"playing")
    love.load({"--level=1.4"})
    boss=nil
    for _,enemy in ipairs(state("enemies")) do
        if enemy.kind=="mask_dude" then boss=enemy end
    end
    c:truthy("1.4 boss still exists",boss)
    c:eq("1.4 has no escape policy",boss.escapeHealth,nil)
    for _=1,5 do boss:takeHit() end
    c:truthy("1.4 still dies after five hits",boss.dead)
    love.load({"--level=1.1"})
    Input.setTestMode(false)
    Input.load()
    return c:summary()
end
return {run=run}
