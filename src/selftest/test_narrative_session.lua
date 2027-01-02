local Runner=require("src.selftest.runner")
local function run()
    local c=Runner.checks("narrative_session")
    local Progress=require("src.narrative.progress")
    local Session=require("src.narrative.session")
    local story=require("src.narrative.stories.castle_encounter")
    local facts={sourceLevelId="2.4",bossKind="mask_dude",successfulHits=2,
        encounterId="castle_2_4",bossEscaped=true}
    for _,path in ipairs({{2},{1,2},{1,1}}) do
        local p=Progress.new("2.4")
        local s=Session.new(story,p,facts)
        c:eq("castle facts arrive",s.context.successfulHits,2)
        c:falsy("fresh run starts solo",p.unlockedFeatures.castleCompanion)
        local choices=0
        for i=1,30 do
            if s.phase=="choice" then
                choices=choices+1
                if path[choices]==2 then s:command("down") end
                c:falsy("highlight cannot rescue",p.decisions.rescuedCastleBoss)
            end
            s:command("confirm")
            if s.phase=="finished" then break end
        end
        c:eq("expected prompts",choices,#path)
        s:command("confirm")
        local result=s:takeResult()
        c:eq("return request",result.nextLevelId,"3.1")
        c:eq("listened",result.listened,path[1]==1)
        c:eq("helped",result.rescued,path[2]==1)
        c:eq("contact",p.decisions.touchedMutationObject,path[2]==1)
        c:eq("companion",p.unlockedFeatures.castleCompanion,path[2]==1)
        c:truthy("resolved",p.decisions.castleEncounterResolved)
        c:eq("preview never commits destination",p.currentLevel,"2.4")
        c:eq("single delivery",s:takeResult(),nil)
    end
    local invalid=Progress.new("2.4")
    c:falsy("reject rescue before listening",pcall(Progress.apply,invalid,"rescue"))
    c:falsy("reject unknown effect",pcall(Progress.apply,invalid,"cheat"))
    c:falsy("no partial grant",invalid.unlockedFeatures.castleCompanion)
    local fixture={start="a",scenes={a={image=false,lines={{speaker="Guide",text="Hello."}},next="b"},
        b={image=false,lines={{speaker="Guide",text="Goodbye."}},finish="continue_to_3_1"}}}
    local function make() return Session.new(fixture,Progress.new("2.4"),facts,{allowPlaceholders=true}) end
    local demo=make()
    demo:command("confirm")
    c:eq("another story uses same engine",demo.sceneId,"b")
    fixture.scenes.a.next="missing"
    c:falsy("invalid scene rejected",pcall(make))
    fixture.scenes.a.next="a"
    c:falsy("cycle rejected",pcall(make))
    fixture.scenes.a.next="b"
    c:falsy("placeholder requires explicit option",pcall(Session.new,fixture,Progress.new("2.4"),facts))
    return c:summary()
end
return {run=run}
