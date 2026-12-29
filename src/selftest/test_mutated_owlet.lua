local Runner = require("src.selftest.runner")
local Enemy = require("src.entities.enemy")
local Narrator = require("src.narrator")
local Rock = require("src.entities.rock")
local Input = require("src.input")
local bump = require("lib.bump")

local function state(name)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for i=1,80 do
            local key,value=debug.getupvalue(callback,i)
            if not key then break end
            if key==name then return value end
        end
    end
    error("Missing state "..name)
end

local function run(args)
    local c=Runner.checks("mutated_owlet")
    local world=bump.newWorld(32)
    world:add({},0,288,4096,32)
    local ok,e=pcall(Enemy.new,512,240,world,"mutated_owlet")
    c:truthy("mutated Owlet is available",ok,tostring(e))
    if not ok then return c:summary() end
    c:eq("seven HP",e.health,7)
    c:eq("health bar capacity",e.maxHealth,7)
    c:eq("48px frames",e.anim.frameW,48)
    c:eq("six walk frames",e.anim.anims.walk.image:getWidth(),288)
    c:eq("six run frames",e.anim.anims.run.image:getWidth(),288)
    c:eq("four front-idle frames",e.anim.anims.idle.image:getWidth(),192)
    for _,phase in ipairs({"patrol","attack","charge","recovery"}) do
        local damageWorld=bump.newWorld(32)
        local owl=Enemy.new(256,240,damageWorld,"mutated_owlet")
        owl.behaviorState=phase
        local protected=phase=="attack" or phase=="charge"
        local rock=Rock.new(192,264,1)
        rock:update(0.3,damageWorld)
        c:eq("rock damage obeys phase "..phase,owl.health,protected and 7 or 6)
        c:truthy("rock consumed on contact "..phase,rock.finished)
        c:eq("hit feedback obeys phase "..phase,owl.hitTime>0,not protected)
        c:truthy("phase does not lose collider "..phase,damageWorld:hasItem(owl))
        if protected then
            owl.health=1
            c:eq("protected direct hit rejected "..phase,owl:takeHit(),false)
            c:eq("protected final HP preserved "..phase,owl.health,1)
            c:falsy("protected phase cannot die "..phase,owl.dead)
        end
    end
    local source=love.image.newImageData("art/imports/A_corrupted_owl_monster/A_corrupted_owl_monster-Idle.png")
    for _,spec in ipairs({{1,6,"Walk",true},{2,6,"Run",true},{3,4,"Idle",false}}) do
        local strip=love.image.newImageData("assets/sprites/enemies/Mutated Owlet/"..spec[3]..".png")
        local identical=true
        for f=0,spec[2]-1 do for y=0,47 do for x=0,47 do
            local sx=spec[4] and 47-x or x
            local r,g,b,a=source:getPixel(f*80+15+sx,spec[1]*80+16+y)
            local rr,gg,bb,aa=strip:getPixel(f*48+x,y)
            if r~=rr or g~=gg or b~=bb or a~=aa then identical=false end
        end end end
        c:truthy("lossless fixed crop and facing "..spec[3],identical)
        c:eq("native strip height "..spec[3],strip:getHeight(),48)
    end
    e:update(0.05,2000)
    c:eq("distant patrol",e.behaviorState,"patrol")
    c:eq("patrol walks",e.anim:getState(),"walk")
    e:update(0.05,e.x+210)
    c:eq("visible approach keeps beautiful walk",e.anim:getState(),"walk")
    c:eq("longer walking window remains vulnerable",e:takeHit(),true)
    c:eq("walking approach hit connects",e.health,6)
    e.health=7;e.hitTime=0
    e:update(0,e.x+200)
    c:eq("approach runs",e.anim:getState(),"run")
    e:update(0,e.x+170)
    c:eq("saved 170px retreat boundary keeps running",e.behaviorState,"attack")
    e:update(0,e.x+171)
    c:eq("beyond saved 170px boundary returns to walk",e.behaviorState,"patrol")
    c:eq("retreat walking is vulnerable again",e:takeHit(),true)
    e.health=7;e.hitTime=0
    e:update(0,e.x+96)
    c:eq("near approach stays in running phase",e.behaviorState,"attack")
    c:truthy("near approach displays warning",e.warningActive)
    c:eq("warning keeps pursuit movement",math.abs(e.vx),80)
    c:eq("warning uses run animation",e.anim:getState(),"run")
    local function renderWarning(time,phase)
        local g=love.graphics
        local canvas=g.newCanvas(128,112)
        local previous=g.getCanvas()
        g.push("all");g.setCanvas(canvas);g.origin();g.clear(0,0,0,0)
        g.translate(60-e.x-e.width/2,60-e.y)
        local oldState,oldActive,oldElapsed=e.behaviorState,e.warningActive,e.warningElapsed
        e.behaviorState=phase or "attack"
        e.warningActive=e.behaviorState=="attack"
        e.warningElapsed=time
        e:draw()
        e.behaviorState,e.warningActive,e.warningElapsed=oldState,oldActive,oldElapsed
        g.setCanvas(previous);g.pop()
        return canvas:newImageData()
    end
    local warning=renderWarning(0)
    local alternate=renderWarning(0.25)
    local bright=0
    for y=60,107 do for x=16,103 do
        local r,g,b,a=warning:getPixel(x,y)
        if a>0.1 and r>0.9 and g<0.8 and b<0.2 then bright=bright+1 end
    end end
    c:truthy("warning colors entire sprite orange",bright>500)
    c:truthy("warning alternates vivid colors",warning:getString()~=alternate:getString())
    c:truthy("recovery is not orange warning",warning:getString()~=renderWarning(3,"recovery"):getString())
    local markerR,markerG,markerB=warning:getPixel(60,36)
    c:truthy("warning has overhead exclamation mark",markerR>0.9 and markerG<0.8 and markerB<0.2)
    local redSegments=0
    for segment=0,6 do
        local r,g,b=warning:getPixel(35+segment*8,52)
        if r>0.9 and g<0.4 and b<0.4 then redSegments=redSegments+1 end
    end
    c:eq("seven red health segments stay colored during flash",redSegments,7)
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            local png=warning:encode("png")
            local f=assert(io.open(love.filesystem.getSource().."/Tests Results/mutated_owlet_warning_preview.png","wb"))
            f:write(png:getString());f:close()
        end
    end
    e.behaviorState="recovery"
    e:takeHit()
    local damaged=renderWarning(0)
    local r,g,b=damaged:getPixel(35+6*8,52)
    c:truthy("hit empties final health segment",r<0.4 and g<0.3 and b<0.3)
    e.health=e.maxHealth;e.hitTime=0;e.behaviorState="attack"
    e:update(0,e.x+75)
    c:eq("close running switches directly to charge",e.behaviorState,"charge")
    local facing=e.direction
    e:update(0,e.x-100)
    c:eq("charge cannot home",e.direction,facing)
    c:truthy("charge faster than pursuit",math.abs(e.vx)>100)
    c:eq("gentler charge speed",math.abs(e.vx),160)
    c:eq("charge reuses faster run strip",e.anim:getState(),"charge")
    local chargeX=e.x
    e:update(0.46,e.x-100)
    c:truthy("short charge travels at most 72px",math.abs(e.x-chargeX)<=72.01)
    c:eq("charge is bounded",e.behaviorState,"recovery")
    c:eq("recovery stops",e.vx,0)
    c:eq("recovery uses front idle",e.anim:getState(),"idle")
    c:eq("recovery front not mirrored",e.anim.direction,1)
    c:truthy("recovery stars draw",pcall(function() e:draw() end))
    e:update(2.8,e.x-100)
    c:eq("recovery remains for three seconds",e.behaviorState,"recovery")
    e:update(0.3,e.x-210)
    c:neq("recovery completes",e.behaviorState,"recovery")
    c:close("no jumping",e.y,240,0.01)
    c:eq("no hop ability",e.canHop,false)
    for _,fps in ipairs({30,60,120}) do
        local timed=Enemy.new(1024,240,world,"mutated_owlet")
        timed:update(0,1136)
        for _=1,math.ceil(fps*0.1) do timed:update(1/fps,1136) end
        c:eq("warning remains running, fps "..fps,timed.behaviorState,"attack")
        c:truthy("warning moves toward player, fps "..fps,timed.x>1024)
        c:truthy("warning signal visible while running, fps "..fps,timed.warningActive)
        timed:update(0,timed.x+75)
        c:eq("no stopped warning phase, fps "..fps,timed.behaviorState,"charge")
        for _=1,math.ceil(fps*0.3) do timed:update(1/fps,timed.x-100) end
        c:eq("short charge still committed, fps "..fps,timed.behaviorState,"charge")
        for _=1,math.ceil(fps*0.2) do timed:update(1/fps,timed.x-100) end
        c:eq("charge ends in recovery, fps "..fps,timed.behaviorState,"recovery")
        world:remove(timed)
    end
    local g=love.graphics
    local target=g.newCanvas(128,96)
    g.push("all");g.setCanvas(target);g.clear(0,0,0,0)
    local stars=require("src.effects.recovery_stars")
    stars.draw({x=40,y=40,width=40,behaviorTime=3})
    g.setCanvas()
    local starsFirst=target:newImageData():getString()
    g.setCanvas(target)
    g.clear(0,0,0,0)
    stars.draw({x=40,y=40,width=40,behaviorTime=2.5})
    g.setCanvas()
    c:neq("recovery stars move over time",target:newImageData():getString(),starsFirst)
    g.pop()
    e.behaviorState="patrol";e.direction=-1;e:takeHit();e:update(0,0)
    c:eq("front hit pose stays unmirrored",e.anim.direction,1)
    e.health=7
    for hit=1,7 do
        local rock=Rock.new(e.x-64,e.y+24,1)
        rock:update(0.3,world)
        c:eq("rock damage "..hit,e.health,7-hit)
        c:eq("survives until seventh hit "..hit,not not e.dead,hit==7)
    end
    c:falsy("dead enemy leaves collision world",world:hasItem(e))
    e:update(0.85,0)
    c:truthy("death disappears",e.finished)

    -- A committed rush must not turn at walls or walk into an unseen pit.
    for _,wall in ipairs({false,true}) do
        local w=bump.newWorld(32)
        w:add({},0,288,wall and 1024 or 320,32)
        if wall then w:add({},320,0,32,288) end
        local owl=Enemy.new(240,240,w,"mutated_owlet")
        owl:update(0.6,310)
        c:eq("obstacle ends charge in recovery "..tostring(wall),owl.behaviorState,"recovery")
        c:truthy("obstacle never passed "..tostring(wall),owl.x+owl.width<=320.01)
        c:close("obstacle keeps owl grounded "..tostring(wall),owl.y,240,0.01)
    end

    love.load({"--level=2.2"});Input.setTestMode(true);Input.load()
    c:eq("direct 2.2 launch",state("currentStage"),6)
    c:eq("2.2 starts playing",state("gameState"),"playing")
    local mutant,normal,lastNormal
    normal=0
    for _,enemy in ipairs(state("enemies")) do
        if enemy.kind=="mutated_owlet" and not mutant then mutant=enemy end
        if enemy.kind=="owlet_monster" then normal=normal+1;lastNormal=enemy.x end
    end
    c:truthy("mutant placed",mutant)
    c:truthy("row of ordinary Owlets",normal>=3)
    local preceding=false
    for _,enemy in ipairs(state("enemies")) do
        if enemy.kind=="owlet_monster" and enemy.spawnX<mutant.spawnX then preceding=true end
    end
    c:truthy("first mutant follows normal Owlets",preceding)
    local authoredX
    for _,point in ipairs(require("src/tilemap").getEnemySpawns(state("map"))) do
        if point.kind=="mutated_owlet" then authoredX=point.x;break end
    end
    c:eq("mutant preserves edited map placement",mutant.spawnX,authoredX)
    c:falsy("waits offscreen",mutant.activated)
    c:truthy("cherries available",#state("cherries")>=3)
    love.update(0.5)
    -- Isolate the mutant before teleporting near it: edited normal-Owlet
    -- placements must not kill the player during a narration timing check.
    for _,enemy in ipairs(state("enemies")) do if enemy~=mutant then enemy:defeat() end end
    local hero=state("player")
    hero.x,hero.y=mutant.x-200,256;hero.world:update(hero,hero.x,hero.y)
    love.update(0);love.update(0.45)
    c:truthy("visible mutant activates",mutant.activated)
    local narrator=state("narrator")
    c:eq("panic on appearance",narrator.active.definition.id,"owl_panic")
    c:truthy("panic red",narrator.active.definition.color[2]<0.4)
    c:eq("panic shakes",narrator.active.definition.shake,1)
    -- Reach the running warning through actual level updates, not a forced state.
    hero.x,hero.y=mutant.x-128,256;hero.world:update(hero,hero.x,hero.y)
    love.update(0)
    c:eq("real encounter runs toward charge",mutant.behaviorState,"attack")
    c:truthy("real encounter arms moving warning",mutant.warningActive)
    local approachX=mutant.x
    for _=1,12 do love.update(1/60) end
    c:eq("real warning retains running phase",mutant.behaviorState,"attack")
    c:truthy("real warning advances toward player",mutant.x<approachX)
    c:eq("player can observe warning safely",state("gameState"),"playing")
    love.draw()
    local image=require("src.display").getCanvas():newImageData()
    local camera=state("camera")
    local screenX=math.floor(mutant.x+mutant.width/2-camera.x+256)
    local screenY=math.floor(mutant.y-camera.y+144)-24
    local rr,gg,bb=image:getPixel(screenX,screenY)
    c:truthy("exclamation visible in actual level frame",rr>0.9 and gg<0.8 and bb<0.2)
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            local f=assert(io.open(love.filesystem.getSource().."/Tests Results/mutated_owlet_level_warning_preview.png","wb"))
            f:write(image:encode("png"):getString());f:close()
        end
    end
    hero.x=mutant.x-75;hero.world:update(hero,hero.x,hero.y)
    love.update(0)
    c:eq("real encounter directly charges when close",mutant.behaviorState,"charge")
    local timer=mutant.behaviorTime
    love.keypressed("tab");love.update(1)
    c:eq("pause freezes state timer",mutant.behaviorTime,timer)
    love.keypressed("tab")
    -- Visible recovery must preempt panic, never wait until the opportunity ends.
    mutant.behaviorState,mutant.behaviorTime="recovery",3
    love.update(0)
    c:eq("recovery hint on actual state",narrator.active.definition.id,"owl_recovery")
    c:eq("recovery wording",narrator.active.definition.text,"It's tired - shoot at it now!")
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            love.draw()
            local png=require("src.display").getCanvas():newImageData():encode("png")
            local f=assert(io.open(love.filesystem.getSource().."/Tests Results/mutated_owlet_recovery_preview.png","wb"))
            f:write(png:getString());f:close()
        end
    end
    love.update(2.5)
    c:eq("hint expires before recovery ends",narrator.active,nil)
    mutant.behaviorState,mutant.behaviorTime="recovery",3
    love.update(0)
    c:eq("hint does not repeat",narrator.active,nil)
    love.keypressed("r")
    c:eq("R stays in 2.2",state("currentStage"),6)
    c:eq("R resets narrator history",state("narrator").events[1].status,nil)
    local fresh
    for _,enemy in ipairs(state("enemies")) do if enemy.kind=="mutated_owlet" and not fresh then fresh=enemy end end
    c:eq("R restores HP",fresh.health,7)
    c:eq("R restores patrol",fresh.behaviorState,"patrol")
    hero=state("player")
    hero.y=351;hero.world:update(hero,hero.x,hero.y)
    love.update(0);love.update(2.01)
    local respawned
    for _,enemy in ipairs(state("enemies")) do if enemy.kind=="mutated_owlet" then respawned=enemy end end
    c:neq("death rebuilds Owlet",respawned,fresh)
    c:eq("death restores seven HP",respawned.health,7)
    c:eq("death clears cycle",respawned.behaviorState,"patrol")
    c:falsy("respawn waits for camera",respawned.activated)
    local context={player=hero,enemies={fresh},view={x=fresh.x-64,y=0,width=512,height=350}}
    local n=Narrator.forLevel("2.2")
    fresh.behaviorState="recovery";fresh.dead=true
    n:update(0,context)
    c:eq("dead enemy cannot trigger recovery",n.active,nil)
    fresh.dead=false;fresh.x=fresh.x+2000
    n:update(0,context)
    c:eq("offscreen recovery cannot trigger",n.active,nil)
    fresh.x=fresh.x-2000
    n:update(0,context)
    c:eq("visible living recovery triggers",n.active.definition.id,"owl_recovery")
    fresh.behaviorState="attack"
    n:update(0,context)
    c:eq("state advice clears when recovery ends",n.active,nil)
    love.load({"--level=1.1"});Input.setTestMode(false);Input.load()
    return c:summary()
end
return {run=run}
