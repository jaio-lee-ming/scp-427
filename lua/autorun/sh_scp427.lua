SCP427 = SCP427 or {}

include("scp427/sh_config.lua")

if (SERVER) then
    AddCSLuaFile("scp427/sh_config.lua")
    include("scp427/server/sv_exposure.lua")
end

function SCP427.DebugPrint(...)
    if (SCP427.Config.debug) then
        print("[SCP427]", ...)
    end
end
