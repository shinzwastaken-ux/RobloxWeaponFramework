local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage:WaitForChild("Events")
local Weapons = Events:WaitForChild("Weapons")
local RequestRay = Weapons:WaitForChild("RequestRaycast")
local Managers = ReplicatedStorage:WaitForChild("Managers")
local ViewmodelManager = require(Managers:WaitForChild("ViewmodelManager"))
local UpdateAmmo = Weapons:WaitForChild("UpdateAmmoURemoteEvent")
local RequestAimToggle = Weapons:WaitForChild("RequestAimToggle")
local WeaponEffects = require(Managers:WaitForChild("WeaponEffects"))

local FIRERATE_NEEDED_FOR_SHOTQUEUE = 610

local Player = game.Players.LocalPlayer 

local WeaponManager = {}
WeaponManager.__index = WeaponManager

local shotQueue = {}
local flushInterval = 0.07

-- Flush task
local function insertShotQueue(firerate, shotData)
	if firerate > FIRERATE_NEEDED_FOR_SHOTQUEUE then
		table.insert(shotQueue, shotData)
	else
		RequestRay:FireServer(shotData)
	end
end

task.spawn(function()
	while true do
		task.wait(flushInterval)
		if #shotQueue > 0 then
			RequestRay:FireServer(shotQueue) -- one send for all shots
			table.clear(shotQueue)
		end
	end
end)


function WeaponManager:startTimer()
	task.spawn(function()
		while self.Timer > 0 and self.Ammo > 0 do
			task.wait(1)
			self.Timer -= 1
			if not self.Viewmodel then return end
			self.Viewmodel:Update(self.Ammo, self.Timer)
		end
	end)
end

function WeaponManager:Initialize(Name: string, Firemode: string, FireRate: number, Ammo: number)
	local self = setmetatable({}, WeaponManager)
	self.Firemode = Firemode
	self.FireRate = FireRate
	self.Ammo = Ammo
	--self.Class = Class
	self.Firing = false
	self.Timer = 13
	self.Viewmodel = ViewmodelManager.New(Name, self.Ammo, self.Timer)
	self:startTimer()
	return self
end

function WeaponManager:Aim(TakeAim: boolean)
	if not self.Viewmodel then return end
	self.Viewmodel:ToggleAiming(TakeAim)
	RequestAimToggle:FireServer()
end

function WeaponManager:SimulateShot()
	local Camera = workspace.CurrentCamera
	local origin = Camera.CFrame.Position
	local direction = Camera.CFrame.LookVector
	local RayParams = RaycastParams.new()
	RayParams.FilterType = Enum.RaycastFilterType.Exclude
	RayParams.FilterDescendantsInstances = { Player.Character, self.Viewmodel.Model }
	
	local rayResult = workspace:Raycast(origin, direction * 350, RayParams)
	local hitHumanoid = false
	if not rayResult then return end
	local HitPart = rayResult.Instance
	local Humanoid = HitPart.Parent:FindFirstChildOfClass("Humanoid")
	if Humanoid then
		--HITMARKER STUFF HERE
	end
	local shotData = {
		origin = origin,
		direction = direction
	}
	insertShotQueue(self.FireRate, shotData)
end

function WeaponManager:StopFiring()
	self.Firing = false
	
end

function WeaponManager:ShootOnce()
	if self.Ammo <= 0 then
		self:StopFiring()
		return false
	end


	self:SimulateShot()
	WeaponEffects.ShowMuzzleFlash(self.Viewmodel.MuzzlePart)

	if self.Ammo <= 0 then
		
		self:StopFiring()
		return false	
	end
	return true
end

function WeaponManager:Fire()
	if self.Firing then return end
	
	if self.Firemode == "Auto" then
		self.Firing = true
		task.spawn(function()
			while self.Firing do
				if not self:ShootOnce() then break end
				task.wait(60 / self.FireRate)
			end
		end)
	elseif self.Firemode == "Semi" then
		self:ShootOnce()
	elseif self.Firemode == "Pump" then
		self:ShootOnce()
	end
end

function WeaponManager:Destroy()
	self:StopFiring()
	self:Aim(false)
	self.Ammo = nil
	self.Timer = 0
	self.FireRate = nil
	self.Viewmodel:Destroy()
	self.Viewmodel = nil
end

function WeaponManager:UpdateAmmoFromServer(Ammo)
	if not self.Viewmodel or not self.Ammo then return end
	self.Ammo = Ammo
	self.Viewmodel:Update(self.Ammo, self.Timer)
end

return WeaponManager
