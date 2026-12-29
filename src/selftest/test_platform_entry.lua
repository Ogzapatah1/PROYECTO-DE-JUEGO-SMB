local Runner=require("src.selftest.runner")
local Platform=require("src.obstacles.crumbling_platform")
local Player=require("src/entities/player")
local Input=require("src/input")
local bump=require("lib.bump")

local function run()
    local c=Runner.checks("platform_entry")
    Input.setTestMode(true)
    for _,hz in ipairs({30,60,120}) do
        for _,direction in ipairs({-1,1}) do
            for _,running in ipairs({false,true}) do
                Input.load()
                local world=bump.newWorld(32)
                world:add({},0,288,640,64)
                world:add({},832,288,256,64)
                local decks={}
                for _,x in ipairs({640,704,768}) do
                    decks[#decks+1]=Platform.new(x,288,{crumble_delay=0.9},world)
                end
                local hero=Player.new(direction==1 and 580 or 860,256,world)
                Input.force(direction==1 and "move_right" or "move_left",true)
                Input.force("run",running)
                local crossed=false
                for frame=1,hz*4 do
                    for _,deck in ipairs(decks) do deck:update(1/hz,hero,false) end
                    hero:update(1/hz)
                    Input.update()
                    if hero.y>256.05 then break end
                    if (direction==1 and hero.x>=832) or (direction==-1 and hero.x+32<=640) then
                        crossed=true; break
                    end
                end
                c:check(("entry %dHz dir%d run%s"):format(hz,direction,tostring(running)),crossed,
                    ("x=%.3f y=%.3f states=%s/%s/%s"):format(hero.x,hero.y,decks[1].state,decks[2].state,decks[3].state))
            end
        end
    end
    -- Repeat against the actual exported stage and main update order, not just
    -- isolated rectangles. Exercise entry from both ends at walk/run speeds.
    local function value(name)
        for index=1,64 do
            local key,current=debug.getupvalue(love.update,index)
            if not key then break end
            if key==name then return current end
        end
        error("Missing state "..name)
    end
    local originalKeyboard=love.keyboard.isDown
    Input.setTestMode(false)
    local ok,err=pcall(function()
        for _,hz in ipairs({30,60,120}) do
            for _,direction in ipairs({-1,1}) do
                for _,running in ipairs({false,true}) do
                    love.load({"--level=1.3"})
                    local hero=value("player")
                    hero.x,hero.y,hero.vx,hero.vy,hero.grounded=direction==1 and 580 or 860,256,0,0,true
                    hero.world:update(hero,hero.x,hero.y)
                    love.keyboard.isDown=function(key)
                        return key==(direction==1 and "right" or "left") or (running and key=="z")
                    end
                    local crossed=false
                    for _=1,hz*4 do
                        love.update(1/hz)
                        if value("gameState")~="playing" or hero.y>256.05 then break end
                        if (direction==1 and hero.x>=832) or (direction==-1 and hero.x+32<=640) then
                            crossed=true;break
                        end
                    end
                    c:check(("stage entry %dHz dir%d run%s"):format(hz,direction,tostring(running)),crossed,
                        ("x=%.3f y=%.3f state=%s"):format(hero.x,hero.y,value("gameState")))
                end
            end
        end
    end)
    love.keyboard.isDown=originalKeyboard
    if not ok then c:check("real stage entry checks run",false,tostring(err)) end
    Input.setTestMode(false)
    Input.load()
    love.load({"--level=1.1"})
    return c:summary()
end

return {run=run}
