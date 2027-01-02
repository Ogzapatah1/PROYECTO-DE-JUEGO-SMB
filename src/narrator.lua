-- Screen-space captions driven by per-level data, independent of enemy AI.
local Display = require("src.display")
local Narrator = {}
Narrator.__index = Narrator
local fonts = {}

function Narrator.new(entries)
    local self = setmetatable({events={}, elapsed=0}, Narrator)
    local ids = {}
    for _, definition in ipairs(entries or {}) do
        assert(definition.id and not ids[definition.id], "Narrator IDs must be unique")
        assert(type(definition.text)=="string" and definition.trigger, "Narrator needs text and trigger")
        local kind = definition.trigger.type
        assert(kind=="level_start" or kind=="enemy_visible" or kind=="enemy_state" or kind=="player_x"
            or kind=="region" or kind=="time" or kind=="encounter_state", "Unknown narrator trigger: "..tostring(kind))
        assert((definition.delay or 0)>=0 and (definition.duration or 4)>0,
            "Narrator delay/duration must be nonnegative/positive")
        ids[definition.id] = true
        self.events[#self.events+1] = {definition=definition}
    end
    return self
end

function Narrator.forLevel(name)
    -- Deliberately bypass require's cache: dialogue edits take effect with R.
    local levels = assert(love.filesystem.load("src/narration/levels.lua"))()
    return Narrator.new(levels[name])
end

local function overlaps(a, b)
    return a.x < b.x+b.width and a.x+a.width > b.x
        and a.y < b.y+b.height and a.y+a.height > b.y
end

function Narrator:matches(trigger, context)
    if trigger.type=="encounter_state" then
        return context.encounter and context.encounter.state==trigger.state
    end
    if trigger.type=="level_start" then return true end
    if trigger.type=="time" then return self.elapsed >= trigger.seconds end
    if trigger.type=="player_x" then return context.player.x >= trigger.x end
    if trigger.type=="region" then return overlaps(context.player, trigger) end
    if trigger.type=="enemy_visible" or trigger.type=="enemy_state" then
        if not context.view then return false end
        for _, enemy in ipairs(context.enemies or {}) do
            local spawnX = enemy.spawnX or enemy.x
            local inEncounter = (not trigger.spawn_x_min or spawnX>=trigger.spawn_x_min)
                and (not trigger.spawn_x_max or spawnX<trigger.spawn_x_max)
            if inEncounter and enemy.kind==trigger.kind and not enemy.dead and not enemy.finished
                and (trigger.type~="enemy_state" or enemy.behaviorState==trigger.state) then
                -- Use the drawn frame, not activation's horizontal-only latch.
                local w = enemy.anim and enemy.anim.frameW or enemy.width
                local h = enemy.anim and enemy.anim.frameH or enemy.height
                local frame = {x=enemy.x+enemy.width/2-w/2,
                    y=enemy.y+enemy.height/2+(enemy.drawOffsetY or 0)-h/2,
                    width=w,height=h}
                if overlaps(frame,context.view) then return true end
            end
        end
    end
    return false
end

function Narrator:update(dt, context)
    self.elapsed = self.elapsed + dt
    if self.active then
        self.active.age = self.active.age + dt
        local trigger=self.active.definition.trigger
        if self.active.age >= (self.active.definition.duration or 4)
            or (trigger.type=="enemy_state" and not self:matches(trigger,context)) then
            self.active.status = "done"
            self.active = nil
        end
    end
    for _, event in ipairs(self.events) do
        if event.status=="pending" then
            event.remaining = math.max(0,event.remaining-dt)
            if event.remaining==0 then event.status="ready" end
        elseif not event.status and self:matches(event.definition.trigger,context) then
            event.remaining = event.definition.delay or 0
            event.status = event.remaining>0 and "pending" or "ready"
        end
    end
    local candidate
    for _, event in ipairs(self.events) do
        -- State advice must not be queued until after its opportunity passed.
        if event.status=="ready" and event.definition.trigger.type=="enemy_state"
            and not self:matches(event.definition.trigger,context) then event.status=nil end
        if event.status=="ready" and (not candidate
            or (event.definition.priority or 0)>(candidate.definition.priority or 0)) then
            candidate = event
        end
    end
    if candidate and (not self.active
        or (candidate.definition.priority or 0)>(self.active.definition.priority or 0)) then
        if self.active then self.active.status="done" end
        candidate.status,candidate.age = "shown",0
        self.active = candidate
    end
end

-- Death does not repeat already delivered lines. An undelivered encounter line
-- can arm again when the respawned enemy is actually encountered.
function Narrator:respawn()
    if self.active then self.active.status="done" end
    self.active = nil
    for _, event in ipairs(self.events) do
        if event.status=="pending" or event.status=="ready" then
            event.status = event.definition.trigger.type=="level_start" and "done" or nil
        end
    end
end

function Narrator:getShake()
    if not self.active then return 0,0 end
    local def,age = self.active.definition,self.active.age
    local duration = def.shake_duration or 0.7
    if age>=duration or duration<=0 then return 0,0 end
    local amount = (def.shake or 0)*(1-age/duration)
    return math.floor(math.sin(age*49)*amount+0.5),
        math.floor(math.cos(age*61)*amount+0.5)
end

function Narrator:draw()
    if not self.active then return end
    local g,def = love.graphics,self.active.definition
    local size = def.font_size or 14
    if not fonts[size] then
        fonts[size]=g.newFont(size)
        fonts[size]:setFilter("nearest","nearest")
    end
    local font = fonts[size]
    local width = Display.WIDTH-64
    local _,lines = font:getWrap(def.text,width-1)
    local height = #lines*font:getHeight()*font:getLineHeight()
    local x,y = 32,math.floor(Display.HEIGHT-(def.bottom or 14)-height)
    local shakeX,shakeY = self:getShake()
    local color = def.color or {1,1,1}
    g.push("all")
    g.setFont(font)
    g.setColor(0.16,0.09,0.06,0.62)
    g.rectangle("fill",x-12,y-8,width+24,height+16)
    g.setColor(color[1],color[2],color[3],1)
    g.printf(def.text,x+shakeX,y+shakeY,width,"center")
    if def.bold then g.printf(def.text,x+shakeX+1,y+shakeY,width,"center") end
    g.pop()
end

return Narrator
