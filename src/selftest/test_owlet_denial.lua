local Runner=require("src.selftest.runner")
local Narrator=require("src.narrator")

local function run()
    local c=Runner.checks("owlet_denial")
    local narrator=Narrator.forLevel("2.2")
    local events={}
    for _,event in ipairs(narrator.events) do events[event.definition.id]=event end
    local dream,denial=events.owl_dream,events.owl_denial
    c:truthy("dream line authored",dream)
    c:truthy("denial line authored",denial)
    if not dream or not denial then return c:summary() end
    c:eq("dream wording preserved",dream.definition.text,"This must be a dream, everything is OK!")
    c:eq("denial wording preserved",denial.definition.text,"I didn't see that right, that just didn't happens")
    for _,event in ipairs({dream,denial}) do
        local def=event.definition
        c:truthy(def.id.." uses red",def.color[1]>0.9 and def.color[2]<0.4)
        c:truthy(def.id.." is bold",def.bold)
        c:eq(def.id.." trembles",def.shake,1)
    end
    local context={player={x=1000,y=256,width=32,height=32},
        view={x=900,y=0,width=512,height=352},
        enemies={{kind="mutated_owlet",spawnX=1174.5,x=1174.5,y=193,width=40,height=48}}}
    narrator:update(0,context);narrator:update(0.5,context);narrator:update(2.3,context)
    c:eq("earlier wave does not trigger dream",dream.status,nil)
    context.enemies[1].x=2100
    context.view.x=1850
    narrator:update(0,context)
    c:eq("earlier chasing mutant is not later wave",dream.status,nil)
    context.enemies[1]={kind="mutated_owlet",spawnX=2098.5,x=2098.5,y=210.5,width=40,height=48,dead=true}
    narrator:update(0,context)
    c:eq("dead late mutant does not trigger dream",dream.status,nil)
    context.enemies[1].dead=false
    narrator:update(0,context)
    c:eq("late wave arms dream",dream.status,"pending")
    narrator:update(0.45,context)
    c:eq("dream plays for late wave",narrator.active.definition.id,"owl_dream")
    narrator:update(4.1,context)
    c:eq("dream completes",dream.status,"done")
    context.player.x=2559
    narrator:update(0,context)
    c:eq("denial waits for wall section",denial.status,nil)
    context.player.x=2560
    narrator:update(0,context)
    c:eq("wall section plays denial",narrator.active.definition.id,"owl_denial")
    narrator:update(4.1,context)
    narrator:respawn();narrator:update(0,context)
    c:eq("delivered dream does not replay",dream.status,"done")
    c:eq("delivered denial does not replay",denial.status,"done")
    c:eq("R-style reload resets dream",Narrator.forLevel("2.2").events[3].status,nil)
    return c:summary()
end
return {run=run}
