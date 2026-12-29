-- Edit dialogue here. R reloads this file together with the current stage.
-- Coordinates in triggers are WORLD pixels; see docs/NARRATOR.md for examples.
return {
    ["2.1"] = {
        {
            id = "getting_used_to_world",
            text = "Well, it seems that you are getting used to this world...",
            trigger = {type = "level_start"},
            delay = 0.65,
            duration = 4.5,
        },
        {
            id = "unexpected_mutant",
            text = "Wait... that wasn't supposed to be here!",
            trigger = {type = "enemy_visible", kind = "parasite_dude", spawn_x_max = 2400},
            delay = 0.8, -- Give the player time to notice the creature first.
            duration = 5,
            color = {1, 0.22, 0.26},
            bold = true,
            shake = 1, -- Logical pixels, text only; the camera never shakes.
            shake_duration = 0.7,
            priority = 10,
        },
        {
            id = "second_mutant_wave",
            text = "There is something seriously wrong here...",
            -- Wave 2 is the pair placed beyond world X2400. Match their
            -- original spawn positions so chasing wave 1 cannot trigger this.
            trigger = {type = "enemy_visible", kind = "parasite_dude", spawn_x_min = 2400},
            delay = 0.8,
            duration = 5,
            color = {1, 0.22, 0.26},
            bold = true,
            shake = 1,
            shake_duration = 0.7,
            priority = 10,
        },
    },
}
