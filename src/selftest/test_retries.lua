local Runner=require("src.selftest.runner")
local Input=require("src/input")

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
    error("Missing state "..name)
end
local function fresh()
    love.load({"--level=1.1"})
    Input.setTestMode(true);Input.load()
    local hero=state("player")
    hero:collectCherry()
    for _=1,3 do hero:collectCherry() end
    hero.inventory:add("future_item")
end
local function die()
    local hero=state("player")
    hero.x,hero.y,hero.vx,hero.vy=64,400,0,0
    hero.world:update(hero,64,400)
    love.update(0)
end
local function screenshot(name)
    love.draw()
    local png=require("src.display").getCanvas():newImageData():encode("png")
    local file=assert(io.open(love.filesystem.getSource().."/Tests Results/"..name..".png","wb"))
    file:write(png:getString());file:close()
end

local function run(args)
    local c=Runner.checks("retries")
    local preview=false
    for _,arg in ipairs(args or {}) do if arg=="--preview" then preview=true end end
    fresh()
    c:eq("new run has three lives",state("lives"),3)
    c:eq("new run has two retries",state("retriesRemaining"),2)
    local deaths=0
    for attempt=1,3 do
        for lost=1,3 do
            die();deaths=deaths+1
            local hero=state("player")
            c:eq("life count attempt "..attempt.." death "..lost,state("lives"),3-lost)
            c:eq("cherries kept at death "..deaths,hero.inventory:count("cherry"),3)
            c:eq("other items kept at death "..deaths,hero.inventory:count("future_item"),1)
            c:eq("active power ends at death "..deaths,hero.rockPowerTime,0)
            if lost<3 then
                c:eq("ordinary death uses respawn countdown "..deaths,state("gameState"),"died")
                love.keypressed("r")
                c:eq("R cannot bypass death delay "..deaths,state("gameState"),"died")
                love.update(1.9)
                c:eq("no early respawn "..deaths,state("gameState"),"died")
                love.update(0.1)
                -- Floating point countdown boundaries should not depend on exact subtraction.
                love.update(0.001)
                c:eq("respawn keeps run playing "..deaths,state("gameState"),"playing")
                c:eq("respawn preserves stock "..deaths,state("player").inventory:count("cherry"),3)
                if attempt==2 and lost==1 then
                    local before=state("player")
                    love.keypressed("r")
                    c:truthy("normal R really recreates the stage",state("player")~=before)
                    c:eq("normal R keeps remaining lives",state("lives"),2)
                    c:eq("normal R keeps remaining retries",state("retriesRemaining"),1)
                    c:eq("normal R keeps cherries",state("player").inventory:count("cherry"),3)
                    c:eq("normal R keeps future items",state("player").inventory:count("future_item"),1)
                end
            elseif attempt<3 then
                c:eq("empty attempt waits for choice "..attempt,state("gameState"),"retry_wait")
                local before=state("player")
                love.update(20)
                c:eq("retry prompt has no automatic restart "..attempt,state("gameState"),"retry_wait")
                c:eq("retry prompt freezes player "..attempt,state("player"),before)
                for _,key in ipairs({"tab","a","c","z","x","s","f"}) do love.keypressed(key) end
                c:eq("other keys cannot exit retry prompt "..attempt,state("gameState"),"retry_wait")
                c:eq("A cannot consume inventory while waiting "..attempt,before.inventory:count("cherry"),3)
                local labels={}
                local original=love.graphics.printf
                love.graphics.printf=function(label,...) labels[label]=true;return original(label,...) end
                local ok,err=pcall(love.draw)
                love.graphics.printf=original
                c:truthy("retry screen renders "..attempt,ok,tostring(err))
                c:truthy("retry prompt asks press r for retry "..attempt,labels["press r for retry"])
                c:truthy("retry prompt offers q to quit "..attempt,labels["q to quit"])
                if preview and attempt==1 then screenshot("retry_prompt_preview") end
                love.keypressed("r","r",true)
                c:eq("held R repeat cannot spend retry "..attempt,state("gameState"),"retry_wait")
                love.keypressed("r")
                c:eq("R retries current stage "..attempt,state("gameState"),"playing")
                c:eq("retry grants three lives "..attempt,state("lives"),3)
                c:eq("retry decrements shared allowance "..attempt,state("retriesRemaining"),2-attempt)
                c:eq("retry keeps all stock "..attempt,state("player").inventory:count("cherry"),3)
                love.keypressed("r","r",true)
                c:eq("held R cannot spend extra retry "..attempt,state("retriesRemaining"),2-attempt)
                if attempt==1 then
                    -- Continue to 1.2 and also switch via the completion selector.
                    local hero=state("player")
                    hero.x,hero.y=state("map").width*32-64,100
                    hero.world:update(hero,hero.x,hero.y);love.update(0);love.keypressed("c")
                    c:eq("continue reaches next stage",state("currentStage"),2)
                    c:eq("retries shared across Continue",state("retriesRemaining"),1)
                    state("gameState","stage_finished");love.keypressed("s")
                    state("stageSelector").selected=1;love.keypressed("z")
                    c:eq("selection keeps retries",state("retriesRemaining"),1)
                    c:eq("selection keeps inventory",state("player").inventory:count("cherry"),3)
                end
            else
                c:eq("ninth death ends run",state("gameState"),"game_over")
            end
        end
    end
    c:eq("exactly nine lives available",deaths,9)
    c:eq("both retries have been spent",state("retriesRemaining"),0)
    local finalPlayer=state("player")
    c:eq("inventory retained during Game Over",finalPlayer.inventory:count("cherry"),3)
    love.draw()
    local image=require("src.display").getCanvas():newImageData()
    local whites,minX,maxX,minY,maxY=0,512,0,288,0
    for y=100,190 do for x=60,452 do
        local r,g,b=image:getPixel(x,y)
        if r>0.95 and g>0.95 and b>0.95 then
            whites=whites+1;minX=math.min(minX,x);maxX=math.max(maxX,x)
            minY=math.min(minY,y);maxY=math.max(maxY,y)
        end
    end end
    c:truthy("Game Over is white",whites>100)
    c:truthy("Game Over is large",maxX-minX>150 and maxY-minY>20)
    c:close("Game Over is centered",(minX+maxX)/2,255.5,10)
    if preview then screenshot("game_over_preview") end
    for _,key in ipairs({"r","q","s","tab","a","c"}) do love.keypressed(key) end
    c:eq("keys cannot bypass final display",state("gameState"),"game_over")
    love.update(2.9)
    c:eq("Game Over lasts three seconds",state("gameState"),"game_over")
    c:eq("inventory not cleared early",finalPlayer.inventory:count("cherry"),3)
    love.update(0.11)
    c:eq("Game Over returns to stage select",state("gameState"),"stage_select")
    c:eq("inventory cleared after final delay",finalPlayer.inventory:count("cherry"),0)
    c:eq("other items cleared after final delay",finalPlayer.inventory:count("future_item"),0)
    c:falsy("run no longer active",state("runActive"))
    state("stageSelector").selected=1;love.keypressed("z")
    c:eq("new run restores three lives",state("lives"),3)
    c:eq("new run restores two retries",state("retriesRemaining"),2)
    c:eq("new run inventory empty",state("player").inventory:count("cherry"),0)

    fresh();die();love.update(2.01);die();love.update(2.01);die()
    c:eq("quit test reaches retry choice",state("gameState"),"retry_wait")
    local quitPlayer=state("player")
    love.keypressed("q")
    c:eq("Q ends run through Game Over",state("gameState"),"game_over")
    c:eq("Q preserves inventory until final display ends",quitPlayer.inventory:count("cherry"),3)
    love.update(3.01)
    c:eq("Q returns to stage selector",state("gameState"),"stage_select")
    c:eq("Q clears inventory",quitPlayer.inventory:count("cherry"),0)
    love.load({"--level=1.1"})
    Input.setTestMode(false);Input.load()
    return c:summary()
end
return {run=run}
