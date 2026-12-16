SCP427 = SCP427 or {}

if (SERVER) then
    AddCSLuaFile("scp427/sh_config.lua")
    -- include server files
end

include("scp427/sh_config.lua")

function SCP427.DebugPrint(...)
    if (SCP427.Config.debug) then
        print("[SCP427]", ...)
    end
end
