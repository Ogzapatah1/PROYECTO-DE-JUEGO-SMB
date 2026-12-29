local Runner=require("src.selftest.runner")
local Input=require("src.input")
local Narrator=require("src.narrator")
local Tilemap=require("src/tilemap")
local function state(name)
    for _,fn in ipairs({love.update,love.keypressed}) do
        for i=1,80 do local k,v=debug.getupvalue(fn,i);if not k then break end;if k==name then return v end end
    end
    error("Missing state "..name)
end
local function run(args)
    local c=Runner.checks("level_2_3")
    local ok,err=pcall(love.load,{"--level=2.3"})
    c:truthy("2.3 loads",ok,tostring(err))
    if not ok then return c:summary() end
    Input.setTestMode(true);Input.load()
    c:eq("2.3 is seventh stage",state("currentStage"),7)
    local map=state("map")
    c:truthy("shorter than 2.2",map.width<96)
    local points=Tilemap.getEnemySpawns(map)
    c:eq("exactly twelve normal enemies",#points,12)
    for i,enemy in ipairs(points) do
        local kind=((i-1)%6)<3 and "owlet_monster" or "dude_monster"
        c:eq("authored enemy order "..i,enemy.kind,kind)
        if i>1 then c:truthy("groups laid out left to right "..i,enemy.x>points[i-1].x) end
    end
    c:truthy("quiet stretch between cycles",points[7].x-points[6].x>=480)
    c:truthy("safe exit after final group",map.width*32-64-points[12].x>=192)
    c:truthy("opening cherries",#state("cherries")>=6)
    c:eq("no harmful hazards",#state("hazards"),0)
    c:eq("no procedural firebars",#state("firebars"),0)
    for _,enemy in ipairs(state("enemies")) do
        c:falsy("offscreen group waits "..enemy.spawnX,enemy.activated)
    end
    local before=state("enemies")[12].x
    love.update(0)
    love.update(0.5)
    c:eq("distant Dudes preserve quiet stretch",state("enemies")[12].x,before)
    local narrator=state("narrator")
    c:eq("only opening narrator line",#narrator.events,1)
    c:eq("opening delay",narrator.active,nil)
    love.update(0.2)
    c:eq("opening wording",narrator.active.definition.text,"Sorry, I honestly don't know what to say now...")
    c:falsy("no shaking",narrator.active.definition.shake)
    c:falsy("no panic red",narrator.active.definition.color)
    c:falsy("no bold panic",narrator.active.definition.bold)
    for _,arg in ipairs(args or {}) do if arg=="--preview" then
        love.draw()
        local f=assert(io.open(love.filesystem.getSource().."/Tests Results/level_2_3_opening_preview.png","wb"))
        f:write(require("src.display").getCanvas():newImageData():encode("png"):getString());f:close()
    end end
    local context={player=state("player"),enemies=state("enemies"),view={x=0,y=0,width=2560,height=352}}
    narrator:update(5,context)
    c:eq("opening expires into silence",narrator.active,nil)
    narrator:update(100,context)
    c:eq("no later captions or twist",narrator.active,nil)
    narrator:respawn();narrator:update(0,context)
    c:eq("death does not repeat apology",narrator.active,nil)
    local hero=state("player")
    hero.x,hero.y=points[1].x-100,256;hero.world:update(hero,hero.x,hero.y)
    love.update(0)
    c:truthy("visible group activates normally",state("enemies")[1].activated)
    c:truthy("level renders",pcall(love.draw))
    hero.y=351;hero.world:update(hero,hero.x,hero.y)
    love.update(0);love.update(2.01)
    c:eq("death keeps level",state("currentStage"),7)
    c:eq("death restores twelve enemies",#state("enemies"),12)
    love.keypressed("r")
    c:eq("R stays on 2.3",state("currentStage"),7)
    c:eq("R resets opening history",state("narrator").events[1].status,nil)
    love.load({"--level=1.1"});Input.setTestMode(false);Input.load()
    return c:summary()
end
return {run=run}
