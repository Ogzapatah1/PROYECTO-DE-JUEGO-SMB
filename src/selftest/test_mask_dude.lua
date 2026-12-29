local Runner=require("src.selftest.runner")
local Enemy=require("src/entities/enemy")
local Rock=require("src.entities.rock")
local Mask=require("src.ai.mask_dude")
local bump=require("lib.bump")
local Input=require("src/input")
local Gameplay=require("src/gameplay")

local function state(name,replacement)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for index=1,80 do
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
local function arena(width,x)
    local world=bump.newWorld(32)
    world:add({},0,128,width,32)
    local enemy=Enemy.new(x or 64,96,world,"mask_dude")
    enemy:update(1/120,enemy.x+96)
    enemy.jumpCooldown=2
    return world,enemy
end
local function boss()
    for _,enemy in ipairs(state("enemies")) do if enemy.kind=="mask_dude" then return enemy end end
    error("Castle boss missing")
end

local function run(args)
    local c=Runner.checks("mask_dude")
    local world,enemy=arena(2048,64)
    c:eq("boss uses original 32px size",enemy.width,32)
    c:eq("boss starts with five hits",enemy.health,5)
    c:eq("boss starts on floor",enemy.grounded,true)
    c:truthy("continuous ground permits safe hop",Mask.canJump(enemy,1))
    local earlyJump=false
    for _=1,114 do
        enemy:update(1/60,enemy.x+96)
        if enemy.jumpFloor then earlyJump=true end
    end
    c:falsy("no jump before 2 seconds",earlyJump)
    local jumped,rose,fell,landed=false,false,false,false
    for _=1,65 do
        enemy:update(1/60,enemy.x+96)
        if enemy.jumpFloor then jumped=true end
        if enemy.vy<0 then rose=true end
        if jumped and enemy.vy>0 then fell=true end
        if jumped and enemy.grounded then landed=true end
    end
    c:truthy("chase hops at about 2 seconds",jumped)
    c:truthy("hop rises",rose)
    c:truthy("hop falls",fell)
    c:truthy("hop lands on original platform",landed)
    c:close("landing stays at original floor",enemy.y,96,0.01)
    c:truthy("no double jump before next cooldown",enemy.jumpCooldown>1)
    local _,patrol=arena(2048,200)
    patrol:update(4,10000)
    c:eq("distant player leaves normal patrol",patrol.behaviorState,"patrol")
    c:eq("patrol does not spend jump timer",patrol.jumpCooldown,2)
    c:eq("patrol does not jump",patrol.jumpFloor,nil)

    local gapWorld=bump.newWorld(32)
    gapWorld:add({},0,128,128,32);gapWorld:add({},160,128,160,32)
    local edge=Enemy.new(80,96,gapWorld,"mask_dude")
    edge:update(1/120,160);edge.jumpCooldown=0
    c:falsy("safe-ground planner rejects a gap",Mask.canJump(edge,1))
    edge:update(10,160)
    c:truthy("chase stops at cliff even across a long frame",edge.x+30<=128.01)
    c:close("edge guard keeps boss on floor",edge.y,96,0.01)
    c:falsy("edge guard never starts unsafe hop",edge.jumpFloor)
    local narrowWorld,narrow=arena(32,0)
    narrow.jumpCooldown=0;narrow:update(4,64)
    c:close("tiny platform does not cause a fall",narrow.y,96,0.01)
    c:truthy("tiny platform never walks off",narrow.x>=-2.01 and narrow.x<=2.01)
    local ceilingWorld,ceiling=arena(640,64)
    ceilingWorld:add({},0,48,640,32)
    c:falsy("low ceiling rejects jump",Mask.canJump(ceiling,1))
    local unstableWorld=bump.newWorld(32)
    unstableWorld:add({isCrumblingPlatform=true},0,128,256,16)
    local unstable=Enemy.new(64,96,unstableWorld,"mask_dude")
    unstable.grounded=true
    c:falsy("crumbling decks are not safe hop supports",Mask.canJump(unstable,1))

    local hitWorld,target=arena(640,200)
    local startX,startY=target.x,target.y
    for hit=1,5 do
        local rock=Rock.new(target.x-64,target.y+10,1)
        rock:update(0.3,hitWorld)
        c:eq("rock "..hit.." reduces HP once",target.health,5-hit)
        c:truthy("rock "..hit.." disappears on impact",rock.finished)
        c:eq("rock "..hit.." does not knock boss horizontally",target.x,startX)
        c:eq("rock "..hit.." does not knock boss vertically",target.y,startY)
        if hit<5 then
            c:falsy("boss survives hit "..hit,target.dead)
            c:eq("nonfatal hit plays hit strip "..hit,target.anim:getState(),"hit")
            c:truthy("boss remains in collision world "..hit,hitWorld:hasItem(target))
            c:eq("living boss still hurts on contact "..hit,Gameplay.outcome(
                {x=target.x,y=target.y,width=32,height=32},{target},640,350,{}),"death")
        end
    end
    c:truthy("fifth rock defeats boss",target.dead)
    c:falsy("defeated boss leaves physics",hitWorld:hasItem(target))
    c:eq("defeated boss stops contact damage",Gameplay.outcome(
        {x=target.x,y=target.y,width=32,height=32},{target},640,350,{}),nil)
    target:update(0.55,0)
    c:truthy("boss has a final fade interval",target.deathRemaining>0 and target.deathRemaining<0.3)
    c:truthy("final pose renders during fade",pcall(function() target:draw() end))
    target:update(0.3,0)
    c:truthy("final hit and fade complete",target.finished)
    local _,normal=arena(640,64)
    local dude=Enemy.new(300,96,normal.world,"dude_monster")
    dude:takeHit();c:truthy("ordinary Dude still takes one hit",dude.dead)

    love.load({"--level=1.4"})
    Input.setTestMode(true);Input.load()
    local mapped=boss()
    c:eq("castle boss loads from actual Tiled export",mapped.health,5)
    c:eq("castle boss near end at X3712",mapped.x,3712)
    c:eq("castle image anchor converts to Y256",mapped.y,256)
    c:falsy("boss waits before camera encounter",mapped.activated)
    love.update(2)
    c:eq("waiting boss keeps its intended position",mapped.x,3712)
    local player=state("player")
    player.x,player.y=3580,256;player.world:update(player,3580,256)
    love.update(0)
    c:truthy("boss activates on camera entry",mapped.activated)
    c:truthy("five segment health display renders",pcall(love.draw))
    local rendered=require("src.display").getCanvas():newImageData()
    local screenX,screenY=state("camera"):worldToScreen(mapped.x,mapped.y)
    local segments,wasRed=0,false
    for x=math.floor(screenX)-6,math.floor(screenX)+38 do
        local r,g,b=rendered:getPixel(x,math.floor(screenY)-8)
        local red=r>0.9 and g<0.4 and b<0.4
        if red and not wasRed then segments=segments+1 end
        wasRed=red
    end
    c:eq("rendered image contains five distinct health bars",segments,5)
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            local png=require("src.display").getCanvas():newImageData():encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/Tests Results/mask_boss_preview.png","wb"))
            file:write(png:getString());file:close()
        end
    end
    mapped:takeHit()
    local timer=mapped.jumpCooldown
    local hitTime=mapped.hitTime
    love.keypressed("tab");love.update(5)
    c:eq("pause freezes boss jump cooldown",mapped.jumpCooldown,timer)
    c:eq("pause freezes boss hit animation timer",mapped.hitTime,hitTime)
    love.keypressed("tab")
    player.y=351;player.world:update(player,player.x,351);love.update(0);love.update(2.01)
    c:eq("respawn restores boss health",boss().health,5)
    c:eq("respawn restores boss placement",boss().x,3712)
    boss():takeHit();love.keypressed("r")
    c:eq("reload restores boss health",boss().health,5)
    local aliveBoss=boss()
    player=state("player")
    player.x,player.y=4032,128;player.world:update(player,4032,128)
    love.update(0)
    c:eq("exit completes castle without killing boss",state("gameState"),"stage_finished")
    c:falsy("boss can remain alive at completion",aliveBoss.dead)
    c:eq("boss remains full strength at completion",aliveBoss.health,5)
    love.load({"--level=1.1"})
    Input.setTestMode(false);Input.load()
    return c:summary()
end
return {run=run}
