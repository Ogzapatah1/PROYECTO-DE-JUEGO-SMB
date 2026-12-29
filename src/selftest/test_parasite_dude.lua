local Runner = require("src.selftest.runner")
local Enemy = require("src.entities.enemy")
local Rock = require("src.entities.rock")
local Gameplay = require("src.gameplay")
local Input = require("src.input")
local Tilemap = require("src.tilemap")
local bump = require("lib.bump")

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

local function mutant()
    for _, enemy in ipairs(state("enemies")) do
        if enemy.kind=="parasite_dude" then return enemy end
    end
end

local function run(args)
    local c=Runner.checks("parasite_dude")
    local world=bump.newWorld(32)
    world:add({},0,288,2048,32)
    local enemy=Enemy.new(512,240,world,"parasite_dude")
    c:eq("five initial HP",enemy.health,5)
    c:eq("larger terrain body width",enemy.width,40)
    c:eq("larger terrain body height",enemy.height,48)
    c:eq("48px animation cells",enemy.anim.frameW,48)
    c:eq("walk strip has six frames",enemy.anim.anims.walk.image:getWidth(),288)
    c:eq("run strip has six frames",enemy.anim.anims.run.image:getWidth(),288)
    enemy:update(0.1,2000)
    c:eq("distant player uses walking",enemy.anim:getState(),"walk")
    enemy:update(0.1,enemy.x+96)
    c:eq("near player uses running",enemy.anim:getState(),"run")
    for _=1,240 do enemy:update(1/60,enemy.x+96) end
    c:close("chase stays grounded for four seconds",enemy.y,240,0.001)
    c:falsy("mutant never starts a boss hop",enemy.jumpFloor)
    c:eq("grounded chase has no upward velocity",enemy.vy,0)
    local contact=enemy:getContactBox()
    c:eq("contact box ignores outer art",contact.width,28)
    local x,y=enemy.x,enemy.y
    for hit=1,5 do
        local rock=Rock.new(enemy.x-64,enemy.y+24,1)
        rock:update(0.3,world)
        c:eq("rock reduces HP once "..hit,enemy.health,5-hit)
        c:truthy("rock stops at mutant "..hit,rock.finished)
        c:eq("hit does not displace X "..hit,enemy.x,x)
        c:eq("hit does not displace Y "..hit,enemy.y,y)
        if hit<5 then
            c:falsy("survives nonfatal hit "..hit,enemy.dead)
            c:eq("nonfatal hit feedback state "..hit,enemy.anim:getState(),"hit")
        end
    end
    c:truthy("fifth rock kills",enemy.dead)
    c:falsy("dead mutant removed from collision",world:hasItem(enemy))
    c:eq("dead mutant cannot hurt player",Gameplay.outcome(
        {x=x,y=y,width=32,height=32},{enemy},4096,350,{}),nil)
    enemy:update(0.55,x)
    c:truthy("same final fade interval as Mask Dude",enemy.deathRemaining>0 and enemy.deathRemaining<0.3)
    c:truthy("fade draws",pcall(function() enemy:draw() end))
    enemy:update(0.3,x)
    c:truthy("death finishes",enemy.finished)

    local cliffWorld=bump.newWorld(32)
    cliffWorld:add({},0,288,256,32)
    local cliff=Enemy.new(176,240,cliffWorld,"parasite_dude")
    cliff:update(4,512)
    c:truthy("larger mutant stops before cliff",cliff.x+cliff.width<=256.01)
    c:close("cliff does not trigger falling or jumping",cliff.y,240,0.01)

    love.load({"--level=2.1"})
    Input.setTestMode(true);Input.load()
    c:eq("2.1 registered as fifth stage",state("currentStage"),5)
    c:eq("direct launch starts play",state("gameState"),"playing")
    c:truthy("test stage has room for encounters",state("map").width*32>=1024)
    local expected,count,ordinary = nil,0,0
    for _, point in ipairs(Tilemap.getEnemySpawns(state("map"))) do
        count=count+1
        if point.kind=="parasite_dude" and not expected then expected=point end
        if point.kind~="parasite_dude" then ordinary=ordinary+1 end
    end
    local mapped=assert(mutant(),"Mapped mutant missing")
    c:eq("mutant preserves authored X",mapped.x,expected.x)
    c:eq("mutant preserves authored Y",mapped.y,expected.y)
    c:falsy("mutant waits for camera",mapped.activated)
    c:eq("all authored enemies are spawned",#state("enemies"),count)
    c:truthy("usual enemies remain for comparison",ordinary>=1)
    c:truthy("stage includes spikes",#state("hazards")>=4)
    c:eq("stage includes fire bar",#state("firebars"),1)
    c:truthy("stage includes moving deck",#state("movingPlatforms")>=1)
    c:truthy("cherries available",#state("cherries")>=1)
    love.update(0.5)
    c:eq("offscreen mutant stays at authored position",mapped.x,expected.x)
    local player=state("player")
    player.x,player.y=mapped.x-100,256
    player.world:update(player,player.x,player.y)
    love.update(0)
    c:truthy("camera entry activates mutant",mapped.activated)
    c:truthy("mixed-size encounter renders",pcall(love.draw))
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            local png=require("src.display").getCanvas():newImageData():encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/Tests Results/parasite_dude_preview.png","wb"))
            file:write(png:getString());file:close()
        end
    end
    mapped:takeHit()
    love.keypressed("tab");love.update(1)
    c:close("pause freezes mutant feedback",mapped.hitTime,0.28,0.001)
    love.keypressed("tab")
    for _=1,4 do mapped:takeHit() end
    player.x,player.y=64,256;player.world:update(player,64,256)
    love.update(0.85)
    local removed=true
    for _,candidate in ipairs(state("enemies")) do if candidate==mapped then removed=false end end
    c:truthy("dead mutant disappears from level",removed)
    love.keypressed("r")
    c:eq("reload restores five HP",mutant().health,5)
    c:eq("reload restores authored placement",mutant().x,expected.x)
    player=state("player")
    player.y=351;player.world:update(player,player.x,351)
    love.update(0);love.update(2.01)
    c:eq("death respawn restores mutant",mutant().health,5)
    love.load({})
    love.keypressed("down");love.keypressed("x")
    c:eq("selector second row opens 2.1",state("currentStage"),5)
    love.load({"--level=1.1"})
    Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
