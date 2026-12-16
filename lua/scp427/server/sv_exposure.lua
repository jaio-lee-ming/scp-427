local function healTarget(target)
    target:SetHealth(target:Health() + SCP427.Config.light.healthPerTick)
    SCP427.DebugPrint(target, "healed for", SCP427.Config.light.healthPerTick)
    -- add in decaying or maybe separate function for that
end

local function applyHeldLight(owner)
    healTarget(owner)

    local range = SCP427.Config.light.held.range
    local coneAngle = SCP427.Config.light.held.coneAngle
    local coneEdge = math.cos(math.rad(coneAngle / 2))

    local origin = owner:EyePos()
    local aim = owner:GetAimVector()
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

        -- Check if target is inside cone
        local directionToTarget = (target:EyePos() - origin):GetNormalized()
        if (aim:Dot(directionToTarget) < coneEdge) then
            continue
        end

        if (owner:Visible(target)) then
            healTarget(target)
        end
    end
end

local function healingTick()
    for _, locket in ipairs(ents.FindByClass("weapon_scp427")) do
        if (!locket:GetIsOpen()) then
            continue
        end

        local owner = locket:GetOwner()
        if (!IsValid(owner)) then -- dropped
            continue
        end

        if (!owner:Alive()) then
            continue
        end

        if (owner:GetActiveWeapon() == locket) then -- held
            applyHeldLight(owner)
        else -- holstered
            healTarget(owner)
        end
    end
end

timer.Create("SCP427_HealingTick", SCP427.Config.tickInterval, 0, healingTick)
