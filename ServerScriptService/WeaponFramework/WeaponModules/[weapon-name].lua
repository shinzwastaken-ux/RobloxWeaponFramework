local RaycastService = require(script.Parent.Parent.Raycasting.RaycastService)
local WeaponBloom = require(script.Parent.Utility.Bloom)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShowTracersEvent = ReplicatedStorage.Events.Weapons.ShowTracerURemoteEvent

local Module = {}
Module.__index = Module

function Module.new(CustomSettings)
	local self = setmetatable({}, Module)

	return self	
end

function Module:Fire(Player, BloomAngle: number, Name: string, WeaponData)
	local character = Player.Character
	if not character then return end

	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid or humanoid.Health <= 0 then return end

	local aimPart: BasePart = character:FindFirstChild("CharacterAimPart")	
	if not aimPart then return end	

	local origin = head.Position
	local direction = WeaponBloom.ApplyBloom(BloomAngle, aimPart)
	
	
	RaycastService:Fire(Player, Name, WeaponData, origin, direction)
	--ShowTracersEvent:FireClient(Player, direction)
end

return Module
