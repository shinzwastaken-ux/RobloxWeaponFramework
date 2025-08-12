local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeaponEvents = ReplicatedStorage.Events.Weapons
local RequestClientWeaponConstruction = WeaponEvents:WaitForChild("WeaponConstructRemoteEvent")
local RequestClientWeaponDestruction = WeaponEvents:WaitForChild("WeaponDestructRemoteEvent")
local UpdateClientAmmoEvent = WeaponEvents:WaitForChild("UpdateAmmoURemoteEvent") --Unreliable event
local Utils = require(script.Parent.Parent.Utils)
local Bloom = require(script.Parent.Parent.WeaponModules.Utility.Bloom)

local WeaponConstructor = {}
WeaponConstructor.__index = WeaponConstructor
WeaponConstructor.ActiveWeapons = {}

function WeaponConstructor:WeaponTimer()
	task.spawn(function()
		while self.Timer > 0 and self.Data.Ammo > 0 do
			task.wait(1)
			self.Timer -= 1
		end

		if self.Timer <= 0 and WeaponConstructor.ActiveWeapons[self.PlayerId] == self then
			self:Destroy()
		end
	end)
end

function WeaponConstructor.Construct(Player, Name: string)
	local self = setmetatable({}, WeaponConstructor)
	local weaponData = require(Utils.FindWeaponData(Name))
	
	self.Name = Name
	self.Data = weaponData()  --Get a copy of the weapon data
	self.Weapon = require(Utils.FindWeaponModule(Name))
	self.Player = Player
	self.PlayerId = Player.UserId
	self.Timer = 13
	self.LastFired = 0
	self.Aiming = false
	WeaponConstructor.ActiveWeapons[self.PlayerId] = self
	RequestClientWeaponConstruction:FireClient(Player, Name, self.Data.Firemode, self.Data.Ammo, self.Data.FireRate)
	
	self:WeaponTimer()
	return self
end

function WeaponConstructor:Destroy()
	RequestClientWeaponDestruction:FireClient(self.Player)
	self.Data = nil
	self.Weapon = nil
	WeaponConstructor.ActiveWeapons[self.PlayerId] = nil	
	self.PlayerId = nil
	self.Player = nil
	self.Timer = nil
end

function WeaponConstructor:Fire(Player)
	--if self.Player ~= Player.UserId then return end
	-- Not running checks here because reduce ammo is called anyways
	
	local BloomAngle = 0
	if not self.Aiming then
		BloomAngle = self.Data.BloomHipfire
	else
		BloomAngle = self.Data.BloomADS
	end
	self.Weapon:Fire(self.Player, BloomAngle, self.Name, self.Data)
end

function WeaponConstructor:ReduceAmmo(Player)
	if WeaponConstructor.ActiveWeapons[Player.UserId] ~= self then return end
	Utils.RunPlayerAndDataChecks(Player, self.Weapon, self.Data)
	
	self.Data.Ammo -= 1
	UpdateClientAmmoEvent:FireClient(self.Player, self.Data.Ammo)
	if self.Data.Ammo <= 0 then
		self:Destroy()
	end
end


function WeaponConstructor:Aim(Player)
	if WeaponConstructor.ActiveWeapons[self.PlayerId] ~= self then return end
	Utils.RunPlayerAndDataChecks(Player, self.Weapon, self.Data)
	self.Aiming = not self.Aiming
end

return WeaponConstructor
