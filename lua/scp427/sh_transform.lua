hook.Add("Move", "SCP427_StageSpeed", function(ply, mv)
    local stage = ply:GetNW2Int("SCP427_Stage")
    if (stage == 0) then
        return
    end

    local multiplier = SCP427.Config.transform.stages[stage].speedMultiplier
    local speed = mv:GetMaxSpeed() * multiplier
	mv:SetMaxSpeed(speed)
	mv:SetMaxClientSpeed(speed)
    mv:SetForwardSpeed(mv:GetForwardSpeed() * multiplier)
    mv:SetSideSpeed(mv:GetSideSpeed() * multiplier)
end)

function SCP427.IsFleshBeast(ent)
    local finalStage = #SCP427.Config.transform.stages
    return ent:GetNW2Int("SCP427_Stage") == finalStage
end
