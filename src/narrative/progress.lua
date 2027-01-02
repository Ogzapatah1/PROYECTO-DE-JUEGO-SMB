-- Decisions belong to one run. Scene selection and physics live elsewhere.
local Progress={}

function Progress.new(levelId)
    return {
        currentLevel=levelId,
        decisions={
            castleBossEscaped=false, listenedToCreature=false,
            rescuedCastleBoss=false, castleEncounterResolved=false,
            touchedMutationObject=false,
        },
        unlockedFeatures={castleCompanion=false},
    }
end

function Progress.apply(progress,effect)
    local d=progress.decisions
    assert(d.castleBossEscaped and not d.castleEncounterResolved,"Encounter is not open")
    if effect=="listen" then
        d.listenedToCreature=true
    elseif effect=="rescue" then
        assert(d.listenedToCreature,"Listen before attempting rescue")
        d.rescuedCastleBoss=true
        d.touchedMutationObject=true
        progress.unlockedFeatures.castleCompanion=true
    elseif effect=="resolve" then
        d.castleEncounterResolved=true
    else
        error("Unknown narrative effect "..tostring(effect))
    end
end

return Progress
