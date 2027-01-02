-- Plain story data in, one destination request out. No graphics or keyboard dependencies.
local Progress=require("src.narrative.progress")
local Session={}
Session.__index=Session

local function validate(story,options)
    local visited,visiting={},{}
    local function visit(id)
        local scene=assert(story.scenes[id],"Missing scene "..tostring(id))
        assert(not visiting[id],"Circular path at "..id)
        if visited[id] then return end
        visiting[id]=true
        assert(type(scene.image)=="string" and scene.image~="" or
            (scene.image==false and options.allowPlaceholders),"Missing image in "..id)
        assert(type(scene.lines)=="table" and #scene.lines>0,"Missing lines in "..id)
        for _,line in ipairs(scene.lines) do
            assert(type(line.speaker)=="string" and line.speaker:match("%S")
                and type(line.text)=="string" and line.text:match("%S"),"Invalid line in "..id)
        end
        local exits=(scene.next and 1 or 0)+(scene.choices and 1 or 0)+(scene.finish and 1 or 0)
        assert(exits==1,"Expected one exit in "..id)
        if scene.choices then
            assert(#scene.choices==2,"Expected two options in "..id)
            for _,option in ipairs(scene.choices) do
                assert(type(option.text)=="string" and option.text:match("%S"),"Missing choice in "..id)
                assert(not option.effect or option.effect=="listen" or option.effect=="rescue",
                    "Unknown effect in "..id)
                visit(option.next)
            end
        elseif scene.next then visit(scene.next)
        else assert(scene.finish=="continue_to_3_1","Unknown destination in "..id) end
        visiting[id],visited[id]=nil,true
    end
    visit(story.start)
    for id in pairs(story.scenes) do assert(visited[id],"Unreachable scene "..id) end
end

function Session.new(story,progress,context,options)
    validate(story,options or {})
    assert(context.sourceLevelId==progress.currentLevel and context.bossEscaped
        and not progress.decisions.castleEncounterResolved,"Invalid encounter entry")
    progress.decisions.castleBossEscaped=true
    return setmetatable({story=story,context=context,progress=progress,
        sceneId=story.start,lineIndex=1,selected=1,phase="line"},Session)
end

function Session:scene()
    return self.story.scenes[self.sceneId]
end

function Session:command(action)
    if self.phase=="finished" then return end
    local scene=self:scene()
    if self.phase=="choice" then
        if action=="up" then self.selected=1
        elseif action=="down" then self.selected=2
        elseif action=="confirm" then
            local choice=scene.choices[self.selected]
            if choice.effect then Progress.apply(self.progress,choice.effect) end
            self.sceneId,self.lineIndex,self.selected,self.phase=choice.next,1,1,"line"
        end
    elseif action=="confirm" then
        if self.lineIndex<#scene.lines then self.lineIndex=self.lineIndex+1
        elseif scene.next then self.sceneId,self.lineIndex=scene.next,1
        elseif scene.choices then self.phase="choice"
        else
            Progress.apply(self.progress,"resolve")
            local d=self.progress.decisions
            self.phase="finished"
            self.result={encounterId=self.context.encounterId,nextLevelId="3.1",
                listened=d.listenedToCreature,rescued=d.rescuedCastleBoss,resolved=true}
        end
    end
end

function Session:takeResult()
    local result=self.result
    self.result=nil
    return result
end

return Session
