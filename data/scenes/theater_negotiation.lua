return {
    type = "negotiation",
    location = "flooded_theater",

    centralCharacters = {
        { character = "mara", scene = "flooded_theater", status = "On Stage" },
        { character = "vera", scene = "flooded_theater", status = "Watching Exit" },
        { character = "cass", scene = "back_office", status = "Separated" },
        { character = "iris", scene = "balcony", status = "Overwatch" },
        { character = "rune", scene = "docks", status = "Parallel Scene" },
    },

    tags = {
        "armed",
        "unstable",
    },

    stakes = {
        "expose_smuggler",
        "leave_without_bloodshed",
        "control_exit",
    },

    clocks = {
        { clock = "cover_blown", filled = 2 },
        { clock = "guards_arrive", filled = 1 },
        { clock = "ritual_completes", filled = 5 },
    },

    zones = {
        {
            zone = "balcony",
            characters = { "iris", "two_lookouts" },
        },
        {
            zone = "stage",
            characters = { "mara", "envoy" },
        },
        {
            zone = "flooded_aisle",
            characters = { "vera", "courier" },
        },
        {
            zone = "back_office",
            characters = { "cass", "locked_strongbox" },
        },
    },
}
