local WeaponBloom = {} 

function WeaponBloom.ApplyBloom(BloomAngle, aimPart)
	local spreadAngle = math.rad(BloomAngle)
	local cf = aimPart.CFrame

	local right = cf.RightVector
	local up = cf.UpVector
	local forward = cf.LookVector

	local randomX = (math.random() - 0.5) * 2 * spreadAngle
	local randomY = (math.random() - 0.5) * 2 * spreadAngle

	local direction = forward + right * math.tan(randomX) + up * math.tan(randomY)
	return direction.Unit -- normalize the result
end

return WeaponBloom