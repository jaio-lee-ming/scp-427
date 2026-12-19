SCP427.Config = {
    debug = true,
    tickInterval = 1,

    light = {
        healthPerTick = 5,
        held = {
            range = 500,
            coneAngle = 90,
        },
        dropped = {
            range = 300,
        },
    },

    exposure = {
        gainPerTick = 1,
    },
    transform = {
        stages = {
            {
                threshold = 5,
                message = "You feel a warm kiss of light...",
                dmgMultiplier = 1,
                speedMultiplier = 1,
                resistanceMultiplier = 1,
            },
            {
                threshold = 20,
                message = "You feel strong...",
                dmgMultiplier = 1.5,
                speedMultiplier = 1.3,
                resistanceMultiplier = 0.8,
            },
            {
                threshold = 80,
                message = "You feel stronger than ever!",
                dmgMultiplier = 2,
                speedMultiplier = 1.5,
                resistanceMultiplier = 0.5,
            },
            {
                threshold = 100,
                message = "You thirst for flesh!!!",
                dmgMultiplier = 3,
                speedMultiplier = 2,
                resistanceMultiplier = 0.3,
            },
        },
    },
    models = {
        viewModel = "models/weapons/c_medkit.mdl",
        worldModel = "models/weapons/w_medkit.mdl",
        zombieModel = "models/zombie/classic.mdl",
    },
    sounds = {
        hum = "scp_427/scp_427_loop.mp3",
    },
}
