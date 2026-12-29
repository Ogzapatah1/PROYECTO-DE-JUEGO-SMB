local Runner=require("src.selftest.runner")
local Narrator=require("src.narrator")
local Input=require("src.input")

local function state(name)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for index=1,80 do
            local key,value=debug.getupvalue(callback,index)
            if not key then break end
            if key==name then return value end
        end
    end
    error("Missing main state "..name)
end

local function screenshot(name)
    love.draw()
    local png=require("src.display").getCanvas():newImageData():encode("png")
    local file=assert(io.open(love.filesystem.getSource().."/Tests Results/"..name..".png","wb"))
    file:write(png:getString());file:close()
end

local function run(args)
    local c=Runner.checks("narrator")
    local context={player={x=0,y=0,width=32,height=32},enemies={},
        view={x=0,y=0,width=512,height=288}}
    local narrator=Narrator.forLevel("2.1")
    c:eq("level 2.1 has three authored lines",#narrator.events,3)
    c:eq("unconfigured levels have no unexpected text",#Narrator.forLevel("9.9").events,0)
    narrator:update(0,context)
    c:eq("intro waits for its delay",narrator.active,nil)
    narrator:update(0.64,context)
    c:eq("intro does not appear early",narrator.active,nil)
    narrator:update(0.02,context)
    c:eq("intro appears",narrator.active.definition.id,"getting_used_to_world")
    narrator:update(4.6,context)
    c:eq("intro expires",narrator.active,nil)
    local enemy={kind="parasite_dude",x=600,y=100,width=40,height=48,activated=true}
    context.enemies={enemy}
    narrator:update(1,context)
    c:eq("offscreen activated mutant does not trigger",narrator.events[2].status,nil)
    enemy.x,enemy.y=400,400
    narrator:update(1,context)
    c:eq("mutant vertically outside view does not trigger",narrator.events[2].status,nil)
    enemy.y=100;enemy.dead=true
    narrator:update(1,context)
    c:eq("dead creature does not trigger",narrator.events[2].status,nil)
    enemy.dead=false
    narrator:update(0,context)
    c:eq("visible mutant arms warning",narrator.events[2].status,"pending")
    narrator:update(0.79,context)
    c:eq("player sees creature before warning",narrator.active,nil)
    narrator:update(0.02,context)
    c:eq("warning appears after delay",narrator.active.definition.id,"unexpected_mutant")
    c:truthy("warning is bold",narrator.active.definition.bold)
    c:truthy("warning is red",narrator.active.definition.color[1]>0.9
        and narrator.active.definition.color[2]<0.4)
    local dx,dy=narrator:getShake()
    c:truthy("shake is at most one logical pixel",math.abs(dx)<=1 and math.abs(dy)<=1)
    narrator:update(0.71,context)
    dx,dy=narrator:getShake()
    c:eq("horizontal shake settles",dx,0)
    c:eq("vertical shake settles",dy,0)
    narrator:update(5,context)
    c:eq("warning expires",narrator.active,nil)
    context.enemies[#context.enemies+1]={kind="parasite_dude",x=300,y=120,width=40,height=48}
    narrator:update(2,context)
    c:eq("later mutants do not repeat surprise",narrator.active,nil)
    narrator:respawn();narrator:update(2,context)
    c:eq("ordinary respawn does not replay delivered lines",narrator.active,nil)

    c:eq("first wave cannot arm second warning",narrator.events[3].status,nil)
    -- Even if the first creature chases into the later area, its spawn is
    -- still in wave 1. Visibility alone must not misidentify it as wave 2.
    enemy.spawnX=1837;enemy.x=2500
    context.enemies={enemy};context.view.x=2400
    narrator:update(0,context)
    c:eq("chasing first-wave mutant is not wave two",narrator.events[3].status,nil)
    local second={kind="parasite_dude",spawnX=2594,x=2594,y=100,width=40,height=48}
    context.enemies={enemy,second}
    narrator:update(0,context)
    c:eq("visible second-wave creature arms new line",narrator.events[3].status,"pending")
    narrator:update(0.79,context)
    c:eq("second warning keeps the reveal delay",narrator.active,nil)
    narrator:update(0.02,context)
    c:eq("second wave displays requested wording",narrator.active.definition.text,
        "There is something seriously wrong here...")
    c:truthy("second warning uses red bold styling",narrator.active.definition.bold
        and narrator.active.definition.color[1]==1 and narrator.active.definition.color[2]<0.4)
    c:eq("second warning uses same shake strength",narrator.active.definition.shake,1)
    narrator:update(5.1,context)
    context.enemies[#context.enemies+1]={kind="parasite_dude",spawnX=2633,x=2633,y=100,width=40,height=48}
    narrator:update(1,context)
    c:eq("second creature in wave does not repeat line",narrator.active,nil)
    enemy.x=400;context.enemies={enemy};context.view.x=0

    local interrupted=Narrator.forLevel("2.1")
    interrupted:update(0,context);interrupted:update(0.81,context)
    c:eq("warning overrides intro if encountered early",interrupted.active.definition.id,"unexpected_mutant")
    local pending=Narrator.forLevel("2.1")
    pending:update(0,context);pending:respawn()
    c:eq("death cancels unseen warning timer",pending.events[2].status,nil)
    pending:update(0,context);pending:update(0.81,context)
    c:eq("warning can trigger on next encounter if never delivered",pending.active.definition.id,"unexpected_mutant")

    for _,trigger in ipairs({{type="player_x",x=100},
        {type="region",x=100,y=0,width=64,height=64},{type="time",seconds=2}}) do
        local custom=Narrator.new({{id="custom",text="A new line",trigger=trigger,duration=1}})
        local customContext={player={x=0,y=0,width=32,height=32}}
        custom:update(0,customContext)
        c:eq("custom trigger initially waits: "..trigger.type,custom.active,nil)
        customContext.player.x=110
        custom:update(2,customContext)
        c:eq("custom trigger fires: "..trigger.type,custom.active.definition.id,"custom")
    end

    love.load({"--level=2.1"});Input.setTestMode(true);Input.load()
    local live=state("narrator")
    love.update(0);love.update(0.66)
    c:eq("game update delivers intro",live.active.definition.id,"getting_used_to_world")
    c:truthy("intro draws",pcall(love.draw))
    local preview=false
    for _,arg in ipairs(args or {}) do if arg=="--preview" then preview=true end end
    if preview then screenshot("narrator_intro_preview") end
    local beforeAge,beforeElapsed=live.active.age,live.elapsed
    love.keypressed("tab");love.update(8)
    c:eq("pause freezes caption lifetime",live.active.age,beforeAge)
    c:eq("pause freezes all narration timers",live.elapsed,beforeElapsed)
    love.keypressed("tab")
    local mapped
    for _,candidate in ipairs(state("enemies")) do
        if candidate.kind=="parasite_dude" then mapped=candidate;break end
    end
    local player=state("player")
    player.x,player.y=mapped.x-100,256
    player.world:update(player,player.x,player.y)
    love.update(0)
    c:eq("actual viewport arms warning",live.events[2].status,"pending")
    -- Advance only the narrator for the render fixture, avoiding physics
    -- teleport artifacts and dependence on the user's latest encounter tuning.
    live:update(0.81,{player=player,enemies={mapped},view=context.view})
    c:eq("live warning supersedes intro",live.active.definition.id,"unexpected_mutant")
    c:truthy("red warning draws",pcall(love.draw))
    local image=require("src.display").getCanvas():newImageData()
    local red=0
    for y=224,287 do for x=20,491 do
        local r,g,b=image:getPixel(x,y)
        if r>0.9 and g<0.4 and b<0.4 then red=red+1 end
    end end
    c:truthy("render includes visible red warning text",red>100)
    if preview then screenshot("narrator_warning_preview") end
    local oldNarrator=live
    love.keypressed("r")
    c:neq("R reload resets narrator instance",state("narrator"),oldNarrator)
    c:eq("R reload allows first encounter again",state("narrator").events[2].status,nil)
    love.load({"--level=1.1"})
    c:eq("changing stage replaces warnings with tutorial",state("narrator").events[1].definition.id,"welcome_and_move")
    Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
