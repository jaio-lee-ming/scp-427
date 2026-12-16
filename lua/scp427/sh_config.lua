SCP427.Config = {
    debug = true,
    tickInterval = 1,

    -- add a decay per tick when it is off?
    light = {
        healthPerTick = 20,
        exposurePerTick = 10,
        held = {
            range = 500,
            coneAngle = 90,
        },
        dropped = {
            range = 300,
            coneAngle = 180,
        },
    },

    exposure = {
        -- future use
    },
    transform = {
        -- future use
    },
    models = {
        viewModel = "models/weapons/c_medkit.mdl",
        worldModel = "models/weapons/w_medkit.mdl",
    },
    sounds = {
        hum = "scp_427/scp_427_loop.mp3",
    },
}