SCP427 = SCP427 or {}

function SCP427.DebugPrint(...)
    if (SCP427.Config.debug) then
        print("[SCP427]", ...)
    end
end

include("scp427/sh_config.lua")
include("scp427/sh_transform.lua")

if (SERVER) then
    AddCSLuaFile("scp427/sh_config.lua")
    AddCSLuaFile("scp427/sh_transform.lua")
    include("scp427/server/sv_transform.lua")
    include("scp427/server/sv_exposure.lua")
end
