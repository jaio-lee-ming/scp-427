local healedColor = Color(0, 255, 0)
local blockedColor = Color(255, 0, 0)
local outsideConeColor = Color(255, 255, 0)
local coneColor = Color(0, 150, 255, 20)

local exposedEntities = {}

local function debugLine(startPos, endPos, color)
    if (!SCP427.Config.debug) then
        return
    end

    debugoverlay.Line(startPos, endPos, SCP427.Config.tickInterval, color, true)
end

local function debugSphere(position, radius, color)
    if (!SCP427.Config.debug) then
        return
    end

    debugoverlay.Sphere(position, radius, SCP427.Config.tickInterval, color, true)
end

local function debugConeEdge(origin, eyeAngles, axis, degrees, range)
    local edgeAngle = Angle(eyeAngles)
    edgeAngle:RotateAroundAxis(axis, degrees)

    debugLine(origin, origin + edgeAngle:Forward() * range, coneColor)
end

local function debugCone(owner, origin, range, coneAngle)
    if (!SCP427.Config.debug) then
        return
    end

    local eyeAngles = owner:EyeAngles()
    local halfAngle = coneAngle / 2

    debugConeEdge(origin, eyeAngles, eyeAngles:Up(), halfAngle, range)
    debugConeEdge(origin, eyeAngles, eyeAngles:Up(), -halfAngle, range)
    debugConeEdge(origin, eyeAngles, eyeAngles:Right(), halfAngle, range)
    debugConeEdge(origin, eyeAngles, eyeAngles:Right(), -halfAngle, range)
end

local function healTarget(target)
    target:SetHealth(target:Health() + SCP427.Config.light.healthPerTick)
    target.scp427LastHealed = CurTime()
    --SCP427.DebugPrint(target, "healed for", SCP427.Config.light.healthPerTick)

    target.scp427Exposure = (target.scp427Exposure or 0) + SCP427.Config.exposure.gainPerTick
    exposedEntities[target] = true
    --SCP427.DebugPrint(target, "exposed for", SCP427.Config.exposure.gainPerTick)
end

local function isInLineOfSight(origin, target, ignoreEnt)
    local trace = util.TraceLine({
        start = origin,
        endpos = target:EyePos(),
        filter = ignoreEnt,
        mask = MASK_BLOCKLOS,
    })

    SCP427.DebugPrint(target, "trace hit:", trace.Entity, "hit anything:", trace.Hit)
    return !trace.Hit
end

local function applyDroppedLight(locket)
    local origin = locket:WorldSpaceCenter()
    local radius = SCP427.Config.light.dropped.range
    debugSphere(origin, radius, coneColor)

    for _, target in ipairs(ents.FindInSphere(origin, radius)) do
        if (!target:IsPlayer() && !target:IsNPC()) then
            continue
        end

        if (target:Health() <= 0) then
            continue
        end

        if (isInLineOfSight(origin, target, locket)) then
            healTarget(target)
            SCP427.DebugPrint("apply dropped light")
            debugLine(origin, target:EyePos(), healedColor)
        else
            debugLine(origin, target:EyePos(), blockedColor)
        end
    end
end

local function applyHeldLight(owner)
    healTarget(owner)

    local range = SCP427.Config.light.held.range
    local coneAngle = SCP427.Config.light.held.coneAngle
    local coneEdge = math.cos(math.rad(coneAngle / 2))

    local origin = owner:EyePos()
    local aim = owner:GetAimVector()
    debugCone(owner, origin, range, coneAngle)

    for _, target in ipairs(ents.FindInSphere(origin, range)) do
        if (target == owner) then
            continue
        end

        if (!target:IsPlayer() && !target:IsNPC()) then
            continue
        end

        if (target:Health() <= 0) then
            continue
        end

        local targetEyes = target:EyePos()

        -- Check if target is inside cone
        local directionToTarget = (targetEyes - origin):GetNormalized()
        if (aim:Dot(directionToTarget) < coneEdge) then
            debugLine(origin, targetEyes, outsideConeColor)
            continue
        end

        if (!owner:Visible(target)) then
            debugLine(origin, targetEyes, blockedColor)
            continue
        end

        healTarget(target)
        debugLine(origin, targetEyes, healedColor)
    end
end

local function healingTick()
    for _, locket in ipairs(ents.FindByClass("weapon_scp427")) do
        if (!locket:GetIsOpen()) then
            continue
        end

        local owner = locket:GetOwner()
        if (!IsValid(owner)) then -- dropped
            applyDroppedLight(locket)
            continue
        end

        if (!owner:Alive()) then
            continue
        end

        if (owner:GetActiveWeapon() == locket) then -- held
            applyHeldLight(owner)
        else -- holstered
            healTarget(owner)
            debugSphere(owner:WorldSpaceCenter(), 20, healedColor)
        end
    end

    for ent in pairs(exposedEntities) do
        if (!IsValid(ent)) then
            exposedEntities[ent] = nil
            continue
        end

        if (ent.scp427LastHealed == CurTime()) then
            continue
        end

        ent.scp427Exposure = math.max(ent.scp427Exposure - SCP427.Config.exposure.decayPerTick, 0)
        --SCP427.DebugPrint(ent, "exposure decayed to", ent.scp427Exposure)

        if (ent.scp427Exposure == 0) then
            exposedEntities[ent] = nil
        end
    end
end

timer.Create("SCP427_HealingTick", SCP427.Config.tickInterval, 0, healingTick)
