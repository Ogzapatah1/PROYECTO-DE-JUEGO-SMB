-- Prototype script. Each scene can reuse a backdrop and change its crop or lighting.
return {
    start="pursuit",
    -- Crops are source pixels. Speakers may use either panel for a portrait.
    art={
        passage={"assets/story/castle/passage_chamber.png",0,0,1536,459},
        chamber={"assets/story/castle/passage_chamber.png",0,464,1536,560},
        wound={"assets/story/castle/thorn_relief.png",0,0,1536,511},
        removal={"assets/story/castle/thorn_removal.png",0,0,768,256,
            frames=8,columns=2,fps=2},
        relief={"assets/story/castle/thorn_relief.png",0,513,1536,511},
    },
    portraits={
        Pink={"assets/story/castle/passage_chamber.png",164,604,266,266},
        Creature={"assets/story/castle/passage_chamber.png",740,476,308,308},
        Guide="question",
    },
    ending={
        solo="You take the stairs alone.",
        rescue="The creature offers to carry you.",
    },
    scenes={
        pursuit={
            image="passage",
            lines={
                {speaker="Guide",text="Boss enemies shouldn't escape. Maybe it is leading us into a trap?"},
                {speaker="Pink",text="Look at the tracks. It's dragging one foot."},
            },
            next="chamber",
        },
        chamber={
            image="chamber",
            lines={
                {speaker="Pink",text="Go on, then. Why did you escape?"},
                {speaker="Creature",text="H...H...Help..."},
                {speaker="Guide",text="The creature lifts a claw. Very Slowly. Then it points to its chest twice."},
            },
            choices={
                {text="Lower your rock and listen.",effect="listen",next="revelation"},
                {text="Dont help the creature, and move past.",next="leave"},
            },
        },
        revelation={
            image="wound",
            lines={
                {speaker="Creature",text="It hurts, and it keeps growing. Every time I breathe."},
                {speaker="Guide",text="A thorn of black amber sticks out between the plates. A thread of shadow reaches for your hand."},
                {speaker="Creature",text="Pull it out. Please. Please. I can't take it anymore."},
                {speaker="Pink",text="The Darkness follows my fingers. What if it grows in me, too?"},
            },
            choices={
                {text="Take hold of the thorn and pull.",effect="rescue",next="contact"},
                {text="Draw your hand back.",next="decline"},
            },
        },
        contact={
            image="wound",
            lines={
                {speaker="Pink",text="Hold still. On three."},
                {speaker="Guide",image="removal",text="The thorn comes free. For the first time, you hear the creature take a full breath."},
            },
            next="relief",
        },
        relief={
            image="relief",
            lines={
                {speaker="Pink",text="There's a Dark line on my palm. It's moving."},
                {speaker="Creature",text="I see it too."},
                {speaker="Guide",text="It kneels by the doorway and dips one shoulder towards you."},
                {speaker="Creature",text="Come. I know a way across."},
            },
            finish="continue_to_3_1",
        },
        leave={
            image="passage",
            lines={
                {speaker="Pink",text="Stay back. I'm just passing through."},
                {speaker="Guide",text="You reach the far stair. You hear the creature lamenting in pain in the distance."},
            },
            finish="continue_to_3_1",
        },
        decline={
            image="chamber",
            lines={
                {speaker="Pink",text="I heard you. I'm scared of what it'll do to me."},
                {speaker="Guide",text="The creature folds its claws against its chest. It leaves you room to pass."},
            },
            finish="continue_to_3_1",
        },
    },
}
