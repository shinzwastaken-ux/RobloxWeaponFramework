local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage:WaitForChild("Events")
local Weapons = Events:WaitForChild("Weapons")
local WeaponConstructEvent = Weapons:WaitForChild("WeaponConstructRemoteEvent")
local WeaponDestructEvent = Weapons:WaitForChild("WeaponDestructRemoteEvent")
local UpdateAmmo = Weapons:WaitForChild("UpdateAmmoURemoteEvent")


local Managers = ReplicatedStorage:WaitForChild("Managers")
local Weaponmanager = require(Managers:WaitForChild("WeaponManager"))

local UserInputService = game:GetService("UserInputService")

local player = game.Players.LocalPlayer
local playerMouse = player:GetMouse()

playerMouse.Icon = "rbxassetid://9947313248"

WeaponConstructEvent.OnClientEvent:Connect(function(Name, Firemode, Ammo, FireRate)
	local weapon = Weaponmanager:Initialize(Name, Firemode, FireRate, Ammo)
	local conn = UpdateAmmo.OnClientEvent:Connect(function(Ammo)
		if Ammo == 0 then
			weapon:Destroy()
		else
			weapon:UpdateAmmoFromServer(Ammo)
		end
	end)
	task.delay(13, function()
		conn:Disconnect()
	end)
	
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			weapon:StopFiring()
		end
	end)
	UserInputService.InputBegan:Connect(function(input, isTexting)
		if isTexting then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then	
			weapon:Fire()
			
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			weapon:Aim(true)
			UserInputService.MouseIconEnabled = false
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					weapon:Aim(false)
					UserInputService.MouseIconEnabled = true
				end
			end)
		end
	end)
	
	WeaponDestructEvent.OnClientEvent:Connect(function()
		weapon:Destroy()
	end)
end)

