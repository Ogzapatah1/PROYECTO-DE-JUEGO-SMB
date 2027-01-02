-- Stage-local retreat. Ordinary Mask Dudes keep their five-hit fight.
local Tilemap=require("src.tilemap")
local Encounter={}
Encounter.__index=Encounter

function Encounter.new(map,enemies)
    if not map.properties.escape_health then return nil end
    local exit=assert(Tilemap.getSpawns(map,"boss_escape")[1],"Castle needs a boss_escape point")
    local boss=assert(enemies[1],"Castle needs a boss")
    assert(#enemies==1 and boss.kind=="mask_dude","Escape test needs one Mask Dude")
    local health=map.properties.escape_health
    assert(health>0 and health<boss.maxHealth,"Invalid escape health")
    boss.escapeHealth=health
    return setmetatable({boss=boss,exit=exit,completed=false,state="fight"},Encounter)
end

function Encounter:update(dt)
    local boss=self.boss
    if not self.elapsed then
        self.elapsed=0
        self.startX,self.startY=boss.x,boss.y
        self.travelTime=math.max(0.65,math.abs(self.exit.x-boss.x)/240)
        boss.direction=self.exit.x>=boss.x and 1 or -1
        boss.anim:setDirection(boss.direction)
        boss.anim:setState("run")
    end
    self.elapsed=self.elapsed+dt
    local travel=math.min(1,self.elapsed/self.travelTime)
    boss.x=self.startX+(self.exit.x-self.startX)*travel
    boss.y=self.startY+(self.exit.y-self.startY)*math.min(1,self.elapsed/0.25)
    boss.anim:update(dt)
    boss.escapeAlpha=1-math.min(1,math.max(0,self.elapsed-self.travelTime)/0.35)
    self.completed=self.elapsed>=self.travelTime+0.35
    if self.completed then self.state="escaped" end
    boss.finished=self.completed
    return self.completed
end

function Encounter:followed(player,mapWidth)
    local atOpening=player.x+player.width>=self.exit.x and player.x<=self.exit.x+48
        and player.y+player.height>self.exit.y-32 and player.y<self.exit.y+32
    return self.completed and (atOpening or player.x>=mapWidth-64)
end

function Encounter:context()
    return {storyId="castle_encounter",encounterId="castle_2_4",sourceLevelId="2.4",
        bossKind=self.boss.kind,successfulHits=self.boss.maxHealth-self.boss.health,
        bossEscaped=self.completed}
end

function Encounter:draw()
    local g=love.graphics
    g.push("all")
    g.setColor(0.24,0.21,0.28)
    g.rectangle("fill",self.exit.x-20,self.exit.y-36,72,68,24,24)
    g.setColor(0.025,0.015,0.035)
    g.rectangle("fill",self.exit.x-14,self.exit.y-30,60,62,22,22)
    g.pop()
end

return Encounter
