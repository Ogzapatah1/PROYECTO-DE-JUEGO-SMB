-- Same patrol/chase rules as Dude Monster, but no cliff awareness.
local Dude = require("src.ai.dude_monster")
local Behavior = { MAX_SPEED = Dude.MAX_SPEED, avoidsCliffs = false }

function Behavior.decide(state, direction, playerDx)
    -- Always allow movement in either direction, including over a gap.
    -- Solid walls are still handled by the shared enemy physics.
    return Dude.decide(state, direction, playerDx, true, true)
end

return Behavior
