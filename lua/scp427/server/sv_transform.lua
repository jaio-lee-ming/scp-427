local function applyDamage(attacker, dmgInfo)
    if (!IsValid(attacker)) then
        return
    end

    local stage = attacker:GetNW2Int("SCP427_Stage")
    if (stage == 0) then
        return
    end

    if (!dmgInfo:IsDamageType(DMG_SLASH) && !dmgInfo:IsDamageType(DMG_CLUB)) then
        return
    end

    dmgInfo:ScaleDamage(SCP427.Config.transform.stages[stage].dmgMultiplier)
end

local function applyResistance(target, dmgInfo)
    if (!IsValid(target)) then
        return
    end

    local stage = target:GetNW2Int("SCP427_Stage")
    if (stage == 0) then
        return
    end

    if (dmgInfo:IsDamageType(DMG_POISON) || dmgInfo:IsDamageType(DMG_RADIATION)) then
        dmgInfo:ScaleDamage(SCP427.Config.transform.stages[stage].resistanceMultiplier)
    end
end

hook.Add("EntityTakeDamage", "SCP427_StageDamage", function(target, dmgInfo)
    applyDamage(dmgInfo:GetAttacker(), dmgInfo)
    applyResistance(target, dmgInfo)
end)

local function stripNPCWeapons(npc)
    for _, wep in ipairs(npc:GetWeapons()) do
        if (IsValid(wep)) then
            wep:Remove()
        end
    end
end

function SCP427.CheckExposure(target)
    local exposure = target.scp427Exposure

    local stage = 0
    for i = #SCP427.Config.transform.stages, 1, -1 do
        if (exposure >= SCP427.Config.transform.stages[i].threshold) then
            stage = i
            break
        end
    end

    if (stage == target:GetNW2Int("SCP427_Stage")) then
        return
    end

    target:SetNW2Int("SCP427_Stage", stage)
    if (target:IsPlayer()) then
        target:ChatPrint(SCP427.Config.transform.stages[stage].message)
    end

    if (stage == #SCP427.Config.transform.stages) then
        target:SetModel(SCP427.Config.models.zombieModel)
        if (target:IsPlayer()) then
            target:StripWeapons()
        else
            stripNPCWeapons(target)
        end
        -- set aggro, give SCP-427 swep
    elseif (stage == 3) then
        if (!target:IsPlayer()) then
            -- do same but for NPC logic (check blood as well)
        end
    elseif (stage == 2) then
        if (!target:IsPlayer()) then
            -- do same but for NPC logic (check blood as well)
        end
    end
end

local function resetExposure(ply)
    ply.scp427Exposure = 0
    ply:SetNW2Int("SCP427_Stage", 0)
end

hook.Add("PlayerSpawn", "SCP427_DeathReset", resetExposure)
