local WeaponConstructor = require(script.Parent.Constructor.WeaponConstructor)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayRequestedEvent = ReplicatedStorage.Events.Weapons.RequestRaycast
local AimRequestedEvent = ReplicatedStorage.Events.Weapons.RequestAimToggle
local players = game:GetService("Players")

local FireCooldowns = {}

local function weaponFireHandle(Player, weapon, shot)
	local LocalRaycastHitHumanoid = shot.hitHumanoid
	local origin = shot.origin
	local direction = shot.direction

	local CharacterAimPart = Player.Character and Player.Character:FindFirstChild("CharacterAimPart")

	local now = os.clock()
	local minDelay = 60 / weapon.Data.FireRate

	-- Anti-spam check
	if FireCooldowns[Player.UserId] and now - FireCooldowns[Player.UserId] < minDelay then
		warn(Player.Name .. " tried to fire too quickly!")
		return
	end

	weapon:ReduceAmmo(Player)
	FireCooldowns[Player.UserId] = now	
	if CharacterAimPart then
		CharacterAimPart.CFrame = CFrame.new(origin, origin + direction)
	end
	weapon:Fire(Player)
end

players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		WeaponConstructor.Construct(player, "AK-74")
		
		--For player look vector. NEVER TRUST CLIENT
		local part = Instance.new("Part")
		part.Name = "CharacterAimPart"
		part.Size = Vector3.new(0.1, 0.1, 0.1)
		part.Transparency = 1
		part.Parent = character
		part.CanCollide = false
		part.Anchored = true
		
		
	end)
end)

AimRequestedEvent.OnServerEvent:Connect(function(Player)
	local weapon = WeaponConstructor.ActiveWeapons[Player.UserId]
	if not weapon then
		warn(Player.Name .. "Tried aiming without weapon")
		return
	end
	weapon:Aim(Player)
end)


RayRequestedEvent.OnServerEvent:Connect(function(Player, shots)
	local weapon = WeaponConstructor.ActiveWeapons[Player.UserId]
	if not weapon then
		warn(Player.Name .. " tried to fire without a weapon")
		return
	end
	if not shots[1] or typeof(shots[1]) ~= "table" then
		-- Single shot
		weaponFireHandle(Player, weapon, shots)
		
	else
		-- Batch of shots
		for _, shot in ipairs(shots) do
			weaponFireHandle(Player, weapon, shot)
		end
	end
end)

