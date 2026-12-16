SCP427.Config = {
    debug = true,
    sightRange = 500,

    -- add a decay per tick when it is off?
    healingLight = {
        tickInterval = 1,
        healthPerTick = 20,
        exposurePerTick = 10,
        sound = "scp_427/scp_427_loop.mp3",
    },

    models = {
        viewModel = "models/weapons/c_medkit.mdl",
        worldModel = "models/weapons/w_medkit.mdl",
    },
}