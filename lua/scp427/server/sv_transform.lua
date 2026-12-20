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
    local attacker = dmgInfo:GetAttacker()

    if (!IsValid(attacker) || (SCP427.IsFleshBeast(target) && SCP427.IsFleshBeast(attacker))) then
        return true
    end

    applyDamage(attacker, dmgInfo)
    applyResistance(target, dmgInfo)
end)

local function stripNPCWeapons(npc)
    for _, wep in ipairs(npc:GetWeapons()) do
        if (IsValid(wep)) then
            wep:Remove()
        end
    end
end

local function setFleshBeastDisposition(target, disposition)
    for _, ent in ents.Iterator() do
        if (ent:IsPlayer()) then
            continue
        end

        if (SCP427.IsFleshBeast(ent)) then
            ent:AddEntityRelationship(target, disposition, 99)
        end
    end
end

function SCP427.CheckExposure(target)
    local exposure = target.scp427Exposure
    local finalStage = #SCP427.Config.transform.stages

    local stage = 0
    for i = finalStage, 1, -1 do
        if (exposure >= SCP427.Config.transform.stages[i].threshold) then
            stage = i
            break
        end
    end

    if (stage <= target:GetNW2Int("SCP427_Stage")) then
        return
    end

    target:SetNW2Int("SCP427_Stage", stage)
    if (target:IsPlayer()) then
        target:ChatPrint(SCP427.Config.transform.stages[stage].message)
    end

    if (stage == finalStage) then
        if (target:IsPlayer()) then
            target:StripWeapons()
            target:SetModel(SCP427.Config.models.zombieModel)
            setFleshBeastDisposition(target, D_LI)
        else
            stripNPCWeapons(target)

            local pos = target:GetPos()
            local angle = target:GetAngles()

            local ent = ents.Create("npc_fastzombie")

            if (!IsValid(ent)) then
                return
            end

            ent:SetPos(pos)
            ent:SetAngles(angle)
            ent.scp427Exposure = exposure
            ent:SetNW2Int("SCP427_Stage", stage)
            target:Remove()
            ent:Spawn()
            ent:Activate()

            for _, ply in player.Iterator() do
                if (SCP427.IsFleshBeast(ply)) then
                    ent:AddEntityRelationship(ply, D_LI, 99)
                end
            end
        end
    end
end

local function resetExposure(ply)
    ply.scp427Exposure = 0
    ply:SetNW2Int("SCP427_Stage", 0)
    setFleshBeastDisposition(ply, D_HT)
end

hook.Add("PlayerSpawn", "SCP427_DeathReset", resetExposure)
