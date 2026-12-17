SWEP.PrintName = "SCP-427"
SWEP.Author = "Endless"
SWEP.Contact = "Endless@jaioleeming.com"
SWEP.Purpose = "SCP-427 is a small, spherical, ornately carved locket made of a polished silver material."
SWEP.Instructions = "Left-click: Open/Close locket\nRight-click: Drop locket"
SWEP.Category = "SCPs"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.ViewModel = SCP427.Config.models.viewModel
SWEP.WorldModel = SCP427.Config.models.worldModel
SWEP.UseHands = true
SWEP.Slot = 1
SWEP.HoldType = "slam"
SWEP.DrawAmmo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"
SWEP.Primary.Automatic = false

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Automatic = false

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", "IsOpen")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    self:SetIsOpen(!self:GetIsOpen())
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

    local owner = self:GetOwner()
    owner:SetAnimation(PLAYER_ATTACK1)

    if (SERVER) then
        if (self:GetIsOpen()) then
            owner:ChatPrint("Locket Opened")
        else
            owner:ChatPrint("Locket Closed")
        end
    end
end

function SWEP:SecondaryAttack()
    if (CLIENT) then
        return
    end

    local owner = self:GetOwner()
    if (IsValid(owner)) then
        owner:DropWeapon(self)
    end
end
