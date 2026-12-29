-- Swept queries stop a fast rock at the FIRST enemy/obstacle, even across a
-- long frame. Rocks are not world colliders, so enemies never stand on them.
local Rock = {}
Rock.__index = Rock
local image
function Rock.new(x, y, direction)
    if not image then image=love.graphics.newImage("assets/sprites/Rock2.png") end
    return setmetatable({x=x,y=y,width=16,height=16,vx=direction*320,life=2,finished=false},Rock)
end
function Rock.filter(_, other)
    if other.isPlayer or (other.isEnemy and other.dead) then return nil end
    return "touch"
end
function Rock:update(dt, world)
    if self.finished then return end
    local step = math.min(dt, self.life)
    local goalX = self.x + self.vx*step
    local hits, count = world:project(self,self.x,self.y,16,16,goalX,self.y,Rock.filter)
    if count > 0 then
        self.x, self.y = hits[1].touch.x, hits[1].touch.y
        if hits[1].other.isEnemy then hits[1].other:takeHit() end
        self.finished = true
    else self.x=goalX end
    self.life = math.max(0,self.life-dt)
    if self.life == 0 then self.finished=true end
end
function Rock:draw() love.graphics.draw(image,math.floor(self.x),math.floor(self.y)) end
return Rock
