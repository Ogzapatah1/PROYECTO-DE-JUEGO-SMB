local Runner=require("src.selftest.runner")
local Input=require("src/input")

local function state(name,replacement)
    for _,callback in ipairs({love.update,love.keypressed}) do
        for index=1,64 do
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

local function run(args)
    local c=Runner.checks("pause")
    love.load({})
    love.keypressed("tab")
    c:falsy("selector does not pause",state("paused"))
    love.load({"--level=1.4"})
    local player=state("player")
    local platform=state("movingPlatforms")[1]
    local crusher=state("crushers")[1]
    local deck=state("crumblingPlatforms")[1]
    local enemy=state("enemies")[1]
    local bar=state("firebars")[1]
    crusher.state,crusher.timer="warning",0.2
    deck.state,deck.timer="cracking",0.4
    local cameraX=state("camera").x
    local enemyX=enemy.x
    love.draw()
    local before=require("src.display").getCanvas():newImageData()
    love.keypressed("tab")
    c:truthy("Tab pauses active gameplay",state("paused"))
    love.keypressed("tab","tab",true)
    c:truthy("held key repeats do not toggle pause",state("paused"))
    love.update(8)
    c:eq("player X freezes",player.x,64)
    c:eq("player Y freezes",player.y,256)
    c:eq("enemy freezes",enemy.x,enemyX)
    c:eq("moving platform freezes",platform.phase,0)
    c:eq("fire bar freezes",bar.angle,bar.initialAngle)
    c:eq("crusher warning timer freezes",crusher.timer,0.2)
    c:eq("crumbling countdown freezes",deck.timer,0.4)
    c:eq("lava animation freezes",state("castle").time,0)
    c:eq("camera freezes",state("camera").x,cameraX)
    c:eq("lives freeze",state("lives"),3)
    c:eq("stage stays the same",state("currentStage"),4)
    love.keypressed("r")
    c:eq("reload is ignored during pause",state("player"),player)
    c:truthy("paused screen renders",pcall(love.draw))
    local pausedImage=require("src.display").getCanvas():newImageData()
    local white,minX,maxX,minY,maxY=0,512,0,288,0
    for y=118,170 do
        for x=180,332 do
            local r,g,b=pausedImage:getPixel(x,y)
            if r>0.95 and g>0.95 and b>0.95 then
                white=white+1;minX=math.min(minX,x);maxX=math.max(maxX,x)
                minY=math.min(minY,y);maxY=math.max(maxY,y)
            end
        end
    end
    c:truthy("pause text is white",white>30)
    c:close("pause text is horizontally centered",(minX+maxX)/2,255.5,3)
    c:close("pause text is vertically centered",(minY+maxY)/2,143.5,6)
    for _,arg in ipairs(args or {}) do
        if arg=="--preview" then
            local png=pausedImage:encode("png")
            local file=assert(io.open(love.filesystem.getSource().."/Tests Results/pause_preview.png","wb"))
            file:write(png:getString());file:close()
        end
    end
    local originalKeyboard=love.keyboard.isDown
    local ok,err=pcall(function()
        love.keyboard.isDown=function(key) return key=="right" or key=="z" or key=="x" end
        love.keypressed("tab")
        c:falsy("second Tab resumes",state("paused"))
        c:eq("resume keeps the same player",state("player"),player)
        c:eq("resume does not reset position",player.x,64)
        love.draw()
        local resumed=require("src.display").getCanvas():newImageData()
        local changed=0
        for y=118,170 do
            for x=180,332 do
                local r,g,b=before:getPixel(x,y)
                local rr,gg,bb=resumed:getPixel(x,y)
                if r~=rr or g~=gg or b~=bb then changed=changed+1 end
            end
        end
        c:eq("resume erases pause overlay",changed,0)
        love.update(1/60)
        c:truthy("movement resumes",player.x>64)
        c:truthy("jump held during pause does not cause a jump",player.vy>=0)
        c:truthy("hazard countdown resumes",deck.timer<0.4)
    end)
    love.keyboard.isDown=originalKeyboard
    c:truthy("resume input checks run",ok,tostring(err))
    for _,status in ipairs({"died","game_over","stage_finished"}) do
        state("gameState",status)
        love.keypressed("tab")
        c:falsy("Tab ignores "..status,state("paused"))
    end
    state("gameState","playing")
    love.keypressed("tab")
    love.load({"--level=1.1"})
    c:falsy("fresh level clears pause",state("paused"))
    Input.setTestMode(false);Input.load()
    return c:summary()
end

return {run=run}
