local Runner=require("src.selftest.runner")
local Input=require("src/input")
local Loader=require("src.level_loader")
local Companion=require("src.entities.companion")
local Progress=require("src.narrative.progress")
local Tilemap=require("src/tilemap")

local function run()
    local c=Runner.checks("companion")
    local progress=Progress.new("3.1")
    c:eq("solo has no mount",Companion.forLevel("3.1",progress),nil)
    progress.unlockedFeatures.castleCompanion=true
    c:eq("mount limited to 3.1",Companion.forLevel("2.4",progress),nil)
    Input.setTestMode(true)
    local heights={}
    for _,mounted in ipairs({false,true}) do
        local level=Loader.load({path="assets/maps/level_3_1.lua"},{cellSize=32,cameraScale=1})
        local hero=level.player
        if mounted then hero:setCompanion(Companion.forLevel("3.1",progress)) end
        local feet=hero.y+hero.height
        c:eq("spawn feet aligned "..tostring(mounted),feet,288)
        local minimum=feet
        Input.load()
        Input.force("jump",true)
        for _=1,320 do
            hero:update(1/240)
            minimum=math.min(minimum,hero.y+hero.height)
            Input.update()
        end
        heights[#heights+1]=feet-minimum
        c:truthy("lands safely "..tostring(mounted),hero.grounded)
        c:truthy("draws rider and mount "..tostring(mounted),pcall(hero.draw,hero))
        -- Hold right and jump against the fork's wall using the actual map collision.
        hero.x,hero.y=320-hero.width-2,288-hero.height
        hero.vx,hero.vy,hero.grounded=0,0,true
        level.world:update(hero,hero.x,hero.y)
        Input.load()
        Input.force("jump",true)
        Input.force("move_right",true)
        Input.force("run",true)
        local upper=false
        for _=1,240 do
            hero:update(1/120)
            if hero.grounded and math.abs(hero.y+hero.height-192)<0.01 then upper=true end
            Input.update()
        end
        c:eq("upper fork requires mount "..tostring(mounted),upper,mounted)
        if not mounted then c:eq("solo travels under upper path",hero.y+hero.height,288) end
        local cherries=Tilemap.getCherrySpawns(level.map)
        local upperCherries,lowerCherries=0,0
        for _,point in ipairs(cherries) do
            if point.y<200 then upperCherries=upperCherries+1 else lowerCherries=lowerCherries+1 end
        end
        c:eq("upper route has eleven cherries",upperCherries,11)
        c:eq("lower route has three cherries",lowerCherries,3)
        local upperEnemies,lowerEnemies=0,0
        for _,point in ipairs(Tilemap.getEnemySpawns(level.map)) do
            if point.y<200 then upperEnemies=upperEnemies+1 else lowerEnemies=lowerEnemies+1 end
        end
        c:eq("upper route has one enemy",upperEnemies,1)
        c:eq("lower route has six enemies",lowerEnemies,6)
        -- A rider can still hit ordinary enemies standing on the same path.
        Input.load()
        hero.direction=1
        hero:collectCherry()
        local target=require("src/entities/enemy").new(hero.x+72,hero.y+hero.height-32,
            level.world,"dude_monster")
        Input.force("throw",true)
        local shot=hero:update(0.16)
        c:truthy("can throw while riding "..tostring(mounted),shot)
        if shot then
            local rock=require("src.entities.rock").new(shot.x,shot.y,shot.direction)
            rock:update(0.3,level.world)
            c:truthy("rock reaches same-path enemy "..tostring(mounted),target.dead)
        end
    end
    c:close("measured jump height is 25 percent higher",heights[2]/heights[1],1.25,0.01)
    Input.setTestMode(false)
    Input.load()
    return c:summary()
end
return {run=run}
