-- Edit dialogue here. R reloads this file together with the current stage.
-- Coordinates in triggers are WORLD pixels; see docs/NARRATOR.md for examples.
return {
    ["2.4"] = {
        {
            id="follow_escaped_mask",
            text="He escaped, follow him to finish him!",
            trigger={type="encounter_state",state="escaped"},
            duration=5,
        },
    },
    ["1.1"] = {
        {
            id = "welcome_and_move",
            text = "Hi! I'll show you around. Use Left/Right arrows to move.",
            trigger = {type = "level_start"},
            delay = 0.25,
            duration = 3.2,
        },
        {
            id = "learn_jump",
            text = "Press X to jump. Hold it longer to jump higher.",
            -- The first steps are right beside spawn: don't require the
            -- player to pass them before explaining how to jump.
            trigger = {type = "time", seconds = 2},
            duration = 4,
        },
        {
            id = "first_cherry",
            text = "That cherry gives you a rock attack. Press C to throw.",
            -- Near the cherry above the first staircase, not a promise
            -- that the player has already collected it.
            trigger = {type = "region", x = 264, y = 0, width = 112, height = 112},
            duration = 4.2,
            priority = 1,
        },
        {
            id = "learn_run",
            text = "Hold Z while moving to run. It helps with longer jumps.",
            trigger = {type = "player_x", x = 448},
            duration = 3.8,
        },
        {
            id = "first_spikes",
            text = "Mind those spikes ahead. Leave yourself room to jump.",
            trigger = {type = "player_x", x = 784},
            duration = 3.6,
        },
        {
            id = "first_level_confidence",
            text = "Nice work. You're finding your feet already.",
            trigger = {type = "player_x", x = 2240},
            duration = 3.2,
        },
    },
    ["1.2"] = {
        {
            id = "timing_welcome",
            text = "Good to see you! Watch the fire bars and look for an opening.",
            trigger = {type = "level_start"},
            delay = 0.25,
            duration = 4,
        },
        {
            id = "wooden_platform_hint",
            text = "This wooden platform will carry you...",
            trigger = {type = "player_x", x = 176},
            duration = 3.6,
        },
        {
            id = "watch_the_rhythm",
            text = "Watch the flames carefully. You don't need to rush every opening.",
            trigger = {type = "player_x", x = 1088},
            duration = 3.6,
        },
        {
            id = "rhythm_closure",
            text = "See? You found the rhythm. On we go.",
            trigger = {type = "player_x", x = 4800},
            duration = 3,
        },
    },
    ["1.3"] = {
        {
            id = "crusher_guidance",
            text = "You've got this. Bait the stone monsters so they drop, then cross as it rises.",
            trigger = {type = "level_start"},
            delay = 0.25,
            duration = 4.2,
        },
        {
            id = "crumbling_platform_hint",
            text = "Those cracked platforms won't hold for long. Keep moving.",
            trigger = {type = "player_x", x = 448},
            duration = 3.8,
        },
        {
            id = "take_the_lead",
            text = "I'll leave this stretch to you. Take your time.",
            trigger = {type = "player_x", x = 4352},
            duration = 3.2,
        },
    },
    ["1.4"] = {
        {
            id = "castle_companion",
            text = "A castle! Keep clear of the lava. I'll be right here.",
            trigger = {type = "level_start"},
            delay = 0.25,
            duration = 3.8,
        },
        {
            id = "stored_cherries_and_pause",
            text = "While one is powered, extra cherries are stored. press a to use them.",
            trigger = {type = "player_x", x = 112},
            duration = 4.6,
        },
        {
            id = "castle_confidence",
            text = "Steady. You've handled each of these before.",
            trigger = {type = "player_x", x = 1856},
            duration = 3.4,
        },
        {
            id = "mask_dude_guidance",
            text = "That one looks tougher...aim your rocks.",
            trigger = {type = "enemy_visible", kind = "mask_dude"},
            delay = 0.6,
            duration = 4.2,
            priority = 1,
        },
        {
            id = "world_one_closure",
            text = "Nice work. Let's see where the path takes us.",
            trigger = {type = "player_x", x = 3900},
            duration = 3.2,
        },
    },
    ["2.3"] = {
        {
            id="quiet_apology",
            text="Sorry, I honestly don't know what to say now...",
            trigger={type="level_start"},delay=0.6,duration=4.5,
        },
    },
    ["2.2"] = {
        {
            id="owl_panic", text="NO, NO, NO... This cannot happen again!",
            trigger={type="enemy_visible",kind="mutated_owlet"},
            delay=0.4,duration=2.2,priority=10,
            color={1,0.22,0.26},bold=true,shake=1,shake_duration=0.7,
        },
        {
            id="owl_recovery", text="It's tired - shoot at it now!",
            trigger={type="enemy_state",kind="mutated_owlet",state="recovery"},
            duration=2.4,priority=11,
            color={1,0.22,0.26},bold=true,shake=1,shake_duration=0.7,
        },
        {
            id="owl_dream", text="This must be a dream, everything is OK!",
            -- Later pair beneath the platform; original spawn prevents an
            -- earlier pursuing mutant from triggering this line.
            trigger={type="enemy_visible",kind="mutated_owlet",spawn_x_min=2000,spawn_x_max=2400},
            delay=0.4,duration=4,priority=12,
            color={1,0.22,0.26},bold=true,shake=1,shake_duration=0.7,
        },
        {
            id="owl_denial", text="I didn't see that right, that just didn't happens",
            -- Tall wall beside the two cherries, before the final spikes.
            trigger={type="player_x",x=2560},
            duration=4,priority=12,
            color={1,0.22,0.26},bold=true,shake=1,shake_duration=0.7,
        },
    },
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
