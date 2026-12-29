local Runner = require("src.selftest.runner")
local Crusher = require("src.obstacles.falling_crusher")
local bump = require("lib.bump")

local function run()
    local c = Runner.checks("crusher")
    local function create(properties)
        local world = bump.newWorld(32)
        world:add({}, 0, 288, 640, 32)
        return Crusher.new(132, 64, properties, world), world
    end
    local crusher, world = create()
    c:eq("point marks horizontal center", crusher.x + crusher.width / 2, 132)
    c:eq("point marks top edge", crusher.y, 64)
    local anchorBodyX = world:getRect(crusher)
    c:eq("center anchor offsets physics body", anchorBodyX, 100)
    local hero = { x = 110, y = 256, width = 32, height = 32 }
    crusher:update(1, {x=500,y=256,width=32,height=32})
    c:eq("distant player does not trigger", crusher.state, "idle")
    crusher:update(1, {x=110,y=0,width=32,height=32})
    c:eq("player above does not trigger", crusher.state, "idle")
    crusher:update(0, hero)
    c:eq("approaching below starts warning", crusher.state, "warning")
    c:eq("warning does not move crusher", crusher.y, 64)
    crusher:update(0.2, hero)
    c:eq("warning lasts before drop", crusher.state, "warning")
    crusher:update(0.3, hero)
    c:truthy("warning leads to falling", crusher.y > 64)
    crusher:update(0.3, hero)
    c:close("solid ground stops crusher", crusher.y, 224, 0.001)
    c:eq("impact pauses at floor", crusher.state, "landed")
    c:truthy("descending crusher damages player", crusher:touches(hero))
    crusher:update(0.9, hero)
    c:eq("crusher rises after pause", crusher.state, "rising")
    c:truthy("return is upward", crusher.y < 224)
    crusher:update(3, hero)
    c:eq("returns to waiting state", crusher.state, "idle")
    c:close("returns to original height", crusher.y, 64, 0.001)

    crusher, world = create({distance=250})
    crusher:update(0, hero)
    crusher:update(0.8, hero)
    c:close("terrain limits configured long drop", crusher.y, 224, 0.001)
    local _, bodyY = world:getRect(crusher)
    c:close("physics body follows crusher", bodyY, crusher.y, 0.001)
    crusher:reset()
    c:eq("reset clears cycle", crusher.state, "idle")
    c:eq("reset restores starting height", crusher.y, 64)
    local _, resetY = world:getRect(crusher)
    c:eq("reset moves physics body", resetY, 64)

    local short = Crusher.new(32, 0, {distance=32}, bump.newWorld(32))
    short:update(2)
    c:eq("no player leaves crusher waiting", short.state, "idle")
    short:update(0.5, {x=0,y=100,width=32,height=32})
    c:close("distance limits fall without terrain", short.y, 32, 0.001)

    local fast = Crusher.new(132, 0, {distance=256,fall_speed=1200,warning_delay=0.05})
    local middle = {x=110,y=130,width=32,height=32}
    fast:update(0.3, middle)
    c:truthy("fast fall cannot skip player between endpoints", fast:touches(middle))
    c:falsy("sweep does not hit player horizontally outside", fast:touches({x=200,y=130,width=32,height=32}))
    fast:update(0, middle)
    c:falsy("previous sweep is not reused next frame", fast:touches(middle))
    local a = create()
    local b = create()
    a:update(1, hero)
    for _=1,60 do b:update(1/60, hero) end
    c:close("cycle movement is frame-rate independent", a.y, b.y, 0.001)
    c:eq("cycle state is frame-rate independent", a.state, b.state)

    -- Regression: Tiled placements partially overlapping the mounting ceiling
    -- used to let bump depenetration send a downward attack UP or sideways.
    for _, placement in ipairs({{x=287.479,y=118.847},{x=1352.54,y=127.005}}) do
        local mountedWorld=bump.newWorld(32)
        local tileX=math.floor(placement.x/32)*32
        for column=-1,2 do mountedWorld:add({},tileX+column*32,96,32,32) end
        mountedWorld:add({},tileX-64,288,256,32)
        local mounted=Crusher.new(placement.x+32,placement.y,nil,mountedWorld)
        local below={x=placement.x+8,y=256,width=32,height=32}
        mounted:update(0.4,below)
        c:truthy("ceiling overlap still drops down",mounted.y>placement.y)
        c:close("ceiling overlap cannot move sideways",mounted.x,placement.x,0.001)
        local actualX,actualY=mountedWorld:getRect(mounted)
        c:close("mounted body keeps authored X",actualX,placement.x,0.001)
        c:close("mounted body matches drawn Y",actualY,mounted.y,0.001)
        mounted:update(0.3,below)
        c:close("mounted crusher still stops on floor",mounted.y,224,0.001)
        c:eq("mounted crusher pauses after downward impact",mounted.state,"landed")
        mounted:update(4,below)
        c:close("mounted crusher returns to authored height",mounted.y,placement.y,0.001)
        c:eq("mounted crusher re-arms after return",mounted.state,"idle")
    end
    c:truthy("draws idle stone artwork", pcall(function() crusher:draw() end))
    crusher:update(0, hero)
    c:truthy("draws warning artwork", pcall(function() crusher:draw() end))
    for _, properties in ipairs({{fall_speed=0},{rise_speed=-1},{distance="bad"},{warning_delay=0},{hold_delay=math.huge}}) do
        c:falsy("bad crusher property rejected", pcall(Crusher.new,0,0,properties))
    end
    return c:summary()
end

return { run = run }
