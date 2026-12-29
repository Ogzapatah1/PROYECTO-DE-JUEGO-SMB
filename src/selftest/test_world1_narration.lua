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

local function event(narrator,id)
    for _,candidate in ipairs(narrator.events) do
        if candidate.definition.id==id then return candidate end
    end
    error("Missing tutorial line "..id)
end

local function run(args)
    local c=Runner.checks("world1_narration")
    local preview=false
    for _,arg in ipairs(args or {}) do if arg=="--preview" then preview=true end end
    local context={player={x=64,y=256,width=32,height=32},enemies={},
        view={x=0,y=0,width=512,height=288}}
    Input.setTestMode(true)
    for _,stage in ipairs({"1.1","1.2","1.3","1.4"}) do
        love.load({"--level="..stage});Input.load()
        local narrator=state("narrator")
        c:truthy("stage has greeting and contextual guidance "..stage,#narrator.events>1)
        for _,line in ipairs(narrator.events) do
            local def=line.definition
            c:eq("calm text before mutation "..stage.."/"..def.id,def.color,nil)
            c:eq("no surprise shake before mutation "..stage.."/"..def.id,def.shake,nil)
            local trigger=def.trigger
            if trigger.type=="player_x" then
                c:truthy("position cue inside stage "..def.id,
                    trigger.x>=0 and trigger.x<state("map").width*32-64)
            end
        end
        love.update(0)
        c:eq("greeting waits briefly "..stage,narrator.active,nil)
        love.update(0.26)
        c:truthy("game starts greeting "..stage,narrator.active)
        c:truthy("greeting renders "..stage,pcall(love.draw))
        if preview then
            local png=require("src.display").getCanvas():newImageData():encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/Tests Results/narrator_"..stage:gsub("%.","_").."_preview.png","wb"))
            file:write(png:getString());file:close()
        end
    end

    local first=Narrator.forLevel("1.1")
    first:update(0,context);first:update(0.26,context)
    c:eq("movement taught first",first.active.definition.id,"welcome_and_move")
    first:update(2,context)
    c:eq("jump can arm without passing first steps",event(first,"learn_jump").status,"ready")
    c:eq("one caption at a time",first.active.definition.id,"welcome_and_move")
    first:update(1.21,context)
    c:eq("jump follows greeting while player waits",first.active.definition.id,"learn_jump")
    first:respawn();first:update(1,context)
    c:eq("delivered basics do not repeat on death",first.active,nil)

    local cherry=Narrator.forLevel("1.1")
    context.player={x=280,y=256,width=32,height=32}
    cherry:update(0,context)
    c:eq("walking below high cherry does not claim pickup",event(cherry,"first_cherry").status,nil)
    context.player.y=64
    cherry:update(0,context)
    c:eq("approaching first cherry explains C",cherry.active.definition.id,"first_cherry")

    local castle=Narrator.forLevel("1.4")
    context.player={x=64,y=256,width=32,height=32}
    context.enemies={{kind="mask_dude",x=3712,y=256,width=32,height=32}}
    castle:update(0,context);castle:update(0.26,context)
    c:eq("castle companion remains confident",castle.active.definition.id,"castle_companion")
    c:eq("offscreen boss is not announced",event(castle,"mask_dude_guidance").status,nil)
    context.view.x=3400
    castle:update(0,context)
    c:eq("castle boss arms practical guidance",event(castle,"mask_dude_guidance").status,"pending")
    castle:update(0.59,context)
    c:eq("boss guidance gives player time to look",castle.active.definition.id,"castle_companion")
    castle:update(0.02,context)
    c:eq("visible boss receives calm guidance",castle.active.definition.id,"mask_dude_guidance")

    love.load({"--level=1.1"});Input.load()
    love.update(0);love.update(0.26)
    local narrator=state("narrator")
    local before=narrator.active.age
    love.keypressed("tab");love.update(5)
    c:eq("pause freezes tutorial",narrator.active.age,before)
    love.keypressed("tab")
    love.keypressed("r")
    c:neq("R creates fresh tutorial",state("narrator"),narrator)
    c:eq("R lets player read greeting again",state("narrator").events[1].status,nil)
    love.load({"--level=1.1"});Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
